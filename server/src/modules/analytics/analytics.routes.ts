import { FastifyInstance } from 'fastify';
import { eq, and, gte, lte, desc } from 'drizzle-orm';
import { db } from '../../db/index.js';
import { dailyLogs, profiles } from '../../db/schema.js';

export default async function analyticsRoutes(fastify: FastifyInstance) {
  // Get daily summary
  fastify.get('/analytics/daily', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const { date } = request.query as { date?: string };
    const userId = request.user!.sub;
    const dateStr = date || new Date().toISOString().split('T')[0];

    const [log] = await db.select().from(dailyLogs)
      .where(and(eq(dailyLogs.userId, userId), eq(dailyLogs.date, dateStr))).limit(1);

    const [profile] = await db.select().from(profiles)
      .where(eq(profiles.userId, userId)).limit(1);

    return reply.send({
      date: dateStr,
      actual: log || { totalCalories: 0, totalProteinG: 0, totalCarbsG: 0, totalFatG: 0 },
      targets: profile ? {
        calories: profile.calorieTarget,
        proteinG: profile.proteinTargetG,
        carbsG: profile.carbTargetG,
        fatG: profile.fatTargetG,
      } : null,
    });
  });

  // Get weekly summary
  fastify.get('/analytics/weekly', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const userId = request.user!.sub;
    const now = new Date();
    const weekAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);
    const weekAgoStr = weekAgo.toISOString().split('T')[0];
    const nowStr = now.toISOString().split('T')[0];

    const logs = await db.select().from(dailyLogs)
      .where(and(
        eq(dailyLogs.userId, userId),
        gte(dailyLogs.date, weekAgoStr),
        lte(dailyLogs.date, nowStr),
      ))
      .orderBy(dailyLogs.date);

    return reply.send({ days: logs });
  });

  // Get trends (30 days)
  fastify.get('/analytics/trends', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const userId = request.user!.sub;
    const now = new Date();
    const monthAgo = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000);
    const monthAgoStr = monthAgo.toISOString().split('T')[0];
    const nowStr = now.toISOString().split('T')[0];

    const logs = await db.select().from(dailyLogs)
      .where(and(
        eq(dailyLogs.userId, userId),
        gte(dailyLogs.date, monthAgoStr),
        lte(dailyLogs.date, nowStr),
      ))
      .orderBy(dailyLogs.date);

    // Calculate averages
    const totalDays = logs.length || 1;
    const avgCalories = logs.reduce((sum, l) => sum + (l.totalCalories || 0), 0) / totalDays;
    const avgProtein = logs.reduce((sum, l) => sum + (l.totalProteinG || 0), 0) / totalDays;
    const avgCarbs = logs.reduce((sum, l) => sum + (l.totalCarbsG || 0), 0) / totalDays;
    const avgFat = logs.reduce((sum, l) => sum + (l.totalFatG || 0), 0) / totalDays;

    return reply.send({
      days: logs,
      averages: {
        calories: Math.round(avgCalories),
        proteinG: Math.round(avgProtein),
        carbsG: Math.round(avgCarbs),
        fatG: Math.round(avgFat),
      },
      daysLogged: logs.length,
    });
  });

  // Adherence score
  fastify.get('/analytics/adherence', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const userId = request.user!.sub;
    const now = new Date();
    const weekAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);

    const [profile] = await db.select().from(profiles)
      .where(eq(profiles.userId, userId)).limit(1);

    const logs = await db.select().from(dailyLogs)
      .where(and(
        eq(dailyLogs.userId, userId),
        gte(dailyLogs.date, weekAgo.toISOString().split('T')[0]),
      ))
      .orderBy(dailyLogs.date);

    if (!profile || logs.length === 0) {
      return reply.send({ adherenceScore: 0, daysLogged: 0, totalDays: 7 });
    }

    // Score based on how close to targets
    let totalScore = 0;
    for (const log of logs) {
      const calDiff = Math.abs((log.totalCalories || 0) - (profile.calorieTarget || 2000));
      const calScore = Math.max(0, 100 - (calDiff / (profile.calorieTarget || 2000)) * 100);
      totalScore += calScore;
    }

    return reply.send({
      adherenceScore: Math.round(totalScore / logs.length),
      daysLogged: logs.length,
      totalDays: 7,
    });
  });
}
