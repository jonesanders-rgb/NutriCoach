import { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { eq, and, gt } from 'drizzle-orm';
import { db } from '../../db/index.js';
import { foodEntries, syncCursors } from '../../db/schema.js';

const pushSchema = z.object({
  deviceId: z.string(),
  entries: z.array(z.object({
    clientId: z.string(),
    name: z.string(),
    calories: z.number().optional(),
    proteinG: z.number().optional(),
    carbsG: z.number().optional(),
    fatG: z.number().optional(),
    source: z.enum(['text', 'barcode', 'photo', 'manual']),
    loggedAt: z.string(),
  })),
});

export default async function syncRoutes(fastify: FastifyInstance) {
  // Push changes from client
  fastify.post('/sync/push', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const body = pushSchema.parse(request.body);
    const userId = request.user!.sub;
    const results: any[] = [];

    for (const entry of body.entries) {
      const [created] = await db.insert(foodEntries).values({
        userId,
        name: entry.name,
        calories: entry.calories,
        proteinG: entry.proteinG,
        carbsG: entry.carbsG,
        fatG: entry.fatG,
        source: entry.source,
        loggedAt: new Date(entry.loggedAt),
        syncStatus: 'synced',
      }).returning();
      results.push({ clientId: entry.clientId, serverId: created.id });
    }

    // Update sync cursor
    const now = new Date();
    await db.insert(syncCursors).values({
      userId,
      deviceId: body.deviceId,
      lastSyncedAt: now,
    }).onConflictDoNothing();

    await db.update(syncCursors).set({
      lastSyncedAt: now,
      updatedAt: now,
    }).where(and(
      eq(syncCursors.userId, userId),
      eq(syncCursors.deviceId, body.deviceId),
    ));

    return reply.send({ synced: results, serverTimestamp: now.toISOString() });
  });

  // Pull changes from server
  fastify.get('/sync/pull', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { deviceId, since } = request.query as { deviceId: string; since?: string };
    const userId = request.user!.sub;

    const sinceDate = since ? new Date(since) : new Date(0);

    const entries = await db.select().from(foodEntries)
      .where(and(
        eq(foodEntries.userId, userId),
        gt(foodEntries.updatedAt, sinceDate),
      ));

    return reply.send({
      entries,
      serverTimestamp: new Date().toISOString(),
    });
  });
}
