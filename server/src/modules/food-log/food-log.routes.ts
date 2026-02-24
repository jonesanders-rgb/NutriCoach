import { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { eq, and, desc, sql, gte, lte } from 'drizzle-orm';
import { db } from '../../db/index.js';
import { foodEntries, meals, dailyLogs, foodDatabase } from '../../db/schema.js';

const createFoodEntrySchema = z.object({
  name: z.string(),
  brand: z.string().optional(),
  servingSize: z.number().optional(),
  servingUnit: z.string().optional(),
  quantity: z.number().default(1),
  calories: z.number().optional(),
  proteinG: z.number().optional(),
  carbsG: z.number().optional(),
  fatG: z.number().optional(),
  fiberG: z.number().optional(),
  sugarG: z.number().optional(),
  sodiumMg: z.number().optional(),
  micronutrients: z.record(z.number()).optional(),
  source: z.enum(['text', 'barcode', 'photo', 'manual']),
  barcode: z.string().optional(),
  photoUrl: z.string().optional(),
  mealType: z.enum(['breakfast', 'lunch', 'dinner', 'snack']).optional(),
  loggedAt: z.string().optional(),
});

const parseTextSchema = z.object({
  text: z.string().min(1),
  mealType: z.enum(['breakfast', 'lunch', 'dinner', 'snack']).optional(),
});

export default async function foodLogRoutes(fastify: FastifyInstance) {
  // Parse natural language food input
  fastify.post('/food-log/parse', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const body = parseTextSchema.parse(request.body);
    // Claude will parse in the AI integration module
    // For now, return a structured placeholder
    return reply.send({
      items: [{
        name: body.text,
        quantity: 1,
        servingSize: 100,
        servingUnit: 'g',
        calories: 0,
        proteinG: 0,
        carbsG: 0,
        fatG: 0,
        source: 'text',
        needsConfirmation: true,
      }],
    });
  });

  // Photo analysis
  fastify.post('/food-log/photo', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    // Photo upload + Claude Vision analysis
    return reply.send({ items: [], message: 'Photo analysis will be implemented with Claude Vision' });
  });

  // Barcode lookup
  fastify.get('/food-log/barcode/:code', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { code } = request.params as { code: string };

    // Check local cache first
    const [cached] = await db.select().from(foodDatabase)
      .where(eq(foodDatabase.barcode, code)).limit(1);

    if (cached) {
      return reply.send(cached);
    }

    // Fetch from OpenFoodFacts
    try {
      const response = await fetch(`https://world.openfoodfacts.org/api/v2/product/${code}.json`);
      const data = await response.json() as any;

      if (data.status === 1 && data.product) {
        const product = data.product;
        const nutriments = product.nutriments || {};

        const foodItem = {
          barcode: code,
          name: product.product_name || 'Unknown Product',
          brand: product.brands || null,
          servingSize: nutriments.serving_size ? parseFloat(nutriments.serving_size) : 100,
          servingUnit: 'g',
          calories: nutriments['energy-kcal_100g'] || null,
          proteinG: nutriments.proteins_100g || null,
          carbsG: nutriments.carbohydrates_100g || null,
          fatG: nutriments.fat_100g || null,
          fiberG: nutriments.fiber_100g || null,
          sugarG: nutriments.sugars_100g || null,
          sodiumMg: nutriments.sodium_100g ? nutriments.sodium_100g * 1000 : null,
          source: 'openfoodfacts' as const,
        };

        // Cache it
        await db.insert(foodDatabase).values(foodItem).onConflictDoNothing();

        return reply.send(foodItem);
      }

      return reply.status(404).send({ error: 'Product not found' });
    } catch (error) {
      return reply.status(502).send({ error: 'Failed to fetch from OpenFoodFacts' });
    }
  });

  // Search food database
  fastify.get('/food-log/search', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { q, limit = '20' } = request.query as { q?: string; limit?: string };

    if (!q || q.length < 2) {
      return reply.status(400).send({ error: 'Query must be at least 2 characters' });
    }

    const results = await db.select().from(foodDatabase)
      .where(sql`${foodDatabase.name} ILIKE ${'%' + q + '%'}`)
      .limit(parseInt(limit))
      .orderBy(foodDatabase.name);

    return reply.send(results);
  });

  // Create food entry
  fastify.post('/food-log/entries', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const body = createFoodEntrySchema.parse(request.body);
    const userId = request.user!.sub;
    const loggedAt = body.loggedAt ? new Date(body.loggedAt) : new Date();
    const dateStr = loggedAt.toISOString().split('T')[0];

    // Get or create meal
    let mealId: string | undefined;
    if (body.mealType) {
      const [meal] = await db.insert(meals).values({
        userId,
        mealType: body.mealType,
        loggedAt,
      }).returning({ id: meals.id });
      mealId = meal.id;
    }

    // Create food entry
    const [entry] = await db.insert(foodEntries).values({
      userId,
      mealId,
      name: body.name,
      brand: body.brand,
      servingSize: body.servingSize,
      servingUnit: body.servingUnit,
      quantity: body.quantity,
      calories: body.calories,
      proteinG: body.proteinG,
      carbsG: body.carbsG,
      fatG: body.fatG,
      fiberG: body.fiberG,
      sugarG: body.sugarG,
      sodiumMg: body.sodiumMg,
      micronutrients: body.micronutrients,
      source: body.source,
      barcode: body.barcode,
      photoUrl: body.photoUrl,
      loggedAt,
    }).returning();

    // Update or create daily log
    const existingLog = await db.select().from(dailyLogs)
      .where(and(eq(dailyLogs.userId, userId), eq(dailyLogs.date, dateStr))).limit(1);

    if (existingLog.length > 0) {
      await db.update(dailyLogs).set({
        totalCalories: sql`${dailyLogs.totalCalories} + ${body.calories || 0}`,
        totalProteinG: sql`${dailyLogs.totalProteinG} + ${body.proteinG || 0}`,
        totalCarbsG: sql`${dailyLogs.totalCarbsG} + ${body.carbsG || 0}`,
        totalFatG: sql`${dailyLogs.totalFatG} + ${body.fatG || 0}`,
        totalFiberG: sql`${dailyLogs.totalFiberG} + ${body.fiberG || 0}`,
        updatedAt: new Date(),
      }).where(eq(dailyLogs.id, existingLog[0].id));
    } else {
      await db.insert(dailyLogs).values({
        userId,
        date: dateStr,
        totalCalories: body.calories || 0,
        totalProteinG: body.proteinG || 0,
        totalCarbsG: body.carbsG || 0,
        totalFatG: body.fatG || 0,
        totalFiberG: body.fiberG || 0,
      });
    }

    return reply.status(201).send(entry);
  });

  // Get entries for a date
  fastify.get('/food-log/entries', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { date } = request.query as { date?: string };
    const userId = request.user!.sub;

    const dateStr = date || new Date().toISOString().split('T')[0];
    const startOfDay = new Date(dateStr + 'T00:00:00Z');
    const endOfDay = new Date(dateStr + 'T23:59:59Z');

    const entries = await db.select().from(foodEntries)
      .where(and(
        eq(foodEntries.userId, userId),
        gte(foodEntries.loggedAt, startOfDay),
        lte(foodEntries.loggedAt, endOfDay),
      ))
      .orderBy(desc(foodEntries.loggedAt));

    return reply.send(entries);
  });

  // Delete entry
  fastify.delete('/food-log/entries/:id', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { id } = request.params as { id: string };
    const userId = request.user!.sub;

    await db.delete(foodEntries).where(and(
      eq(foodEntries.id, id),
      eq(foodEntries.userId, userId),
    ));

    return reply.send({ success: true });
  });
}
