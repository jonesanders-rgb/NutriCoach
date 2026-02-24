import { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { eq, desc } from 'drizzle-orm';
import { db } from '../../db/index.js';
import { nutritionPlans, plannedMeals, profiles } from '../../db/schema.js';

export default async function mealPlanRoutes(fastify: FastifyInstance) {
  // Generate meal plan (async)
  fastify.post('/meal-plans/generate', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const userId = request.user!.sub;

    const [profile] = await db.select().from(profiles)
      .where(eq(profiles.userId, userId)).limit(1);

    if (!profile || !profile.onboardingCompleted) {
      return reply.status(400).send({ error: 'Please complete onboarding first' });
    }

    // Create plan record with 'generating' status
    const [plan] = await db.insert(nutritionPlans).values({
      userId,
      name: `Weekly Plan - ${new Date().toLocaleDateString()}`,
      status: 'generating',
      dailyCalorieTarget: profile.calorieTarget,
      dailyProteinG: profile.proteinTargetG,
      dailyCarbsG: profile.carbTargetG,
      dailyFatG: profile.fatTargetG,
    }).returning();

    // In production, this would enqueue a BullMQ job
    // For now, return the plan ID for polling
    return reply.status(202).send({
      planId: plan.id,
      status: 'generating',
      message: 'Your meal plan is being generated. Poll GET /meal-plans/:id for status.',
    });
  });

  // Get plan status / details
  fastify.get('/meal-plans/:id', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { id } = request.params as { id: string };
    const userId = request.user!.sub;

    const [plan] = await db.select().from(nutritionPlans)
      .where(eq(nutritionPlans.id, id)).limit(1);

    if (!plan || plan.userId !== userId) {
      return reply.status(404).send({ error: 'Plan not found' });
    }

    let planMeals: any[] = [];
    if (plan.status === 'active') {
      planMeals = await db.select().from(plannedMeals)
        .where(eq(plannedMeals.planId, id))
        .orderBy(plannedMeals.dayNumber, plannedMeals.mealType);
    }

    return reply.send({ ...plan, meals: planMeals });
  });

  // List user's plans
  fastify.get('/meal-plans', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const userId = request.user!.sub;

    const plans = await db.select().from(nutritionPlans)
      .where(eq(nutritionPlans.userId, userId))
      .orderBy(desc(nutritionPlans.createdAt));

    return reply.send(plans);
  });

  // Swap a meal in a plan
  fastify.post('/meal-plans/:planId/meals/:mealId/swap', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { planId, mealId } = request.params as { planId: string; mealId: string };
    // In production, this would call Claude to generate an alternative meal
    return reply.send({ message: 'Meal swap will be implemented with Claude integration', planId, mealId });
  });
}
