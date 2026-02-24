import { FastifyInstance } from 'fastify';
import { eq, and, desc } from 'drizzle-orm';
import { db } from '../../db/index.js';
import { suggestions } from '../../db/schema.js';

export default async function suggestionsRoutes(fastify: FastifyInstance) {
  // Get suggestions
  fastify.get('/suggestions', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const userId = request.user!.sub;

    const userSuggestions = await db.select().from(suggestions)
      .where(and(
        eq(suggestions.userId, userId),
        eq(suggestions.dismissed, false),
      ))
      .orderBy(desc(suggestions.createdAt))
      .limit(20);

    return reply.send(userSuggestions);
  });

  // SSE stream for real-time suggestions
  fastify.get('/suggestions/stream', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    reply.raw.writeHead(200, {
      'Content-Type': 'text/event-stream',
      'Cache-Control': 'no-cache',
      'Connection': 'keep-alive',
    });

    reply.raw.write('data: {"type":"connected"}\n\n');

    // Keep-alive
    const keepAlive = setInterval(() => {
      reply.raw.write(':keepalive\n\n');
    }, 30000);

    request.raw.on('close', () => {
      clearInterval(keepAlive);
    });
  });

  // Mark suggestion as read
  fastify.put('/suggestions/:id/read', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { id } = request.params as { id: string };
    await db.update(suggestions).set({ read: true }).where(eq(suggestions.id, id));
    return reply.send({ success: true });
  });

  // Dismiss suggestion
  fastify.put('/suggestions/:id/dismiss', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { id } = request.params as { id: string };
    await db.update(suggestions).set({ dismissed: true }).where(eq(suggestions.id, id));
    return reply.send({ success: true });
  });

  // Mark suggestion as acted on
  fastify.put('/suggestions/:id/acted', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { id } = request.params as { id: string };
    await db.update(suggestions).set({ actedOn: true }).where(eq(suggestions.id, id));
    return reply.send({ success: true });
  });
}
