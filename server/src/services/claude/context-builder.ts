import { eq, and, gte } from 'drizzle-orm';
import { db } from '../../db/index.js';
import { profiles, dailyLogs, foodEntries, nutritionPlans } from '../../db/schema.js';
import { CoachingContext } from './client.js';

export async function buildCoachingContext(userId: string): Promise<CoachingContext> {
  const [profile] = await db.select().from(profiles)
    .where(eq(profiles.userId, userId)).limit(1);

  if (!profile) {
    throw new Error('Profile not found');
  }

  const today = new Date().toISOString().split('T')[0];
  const [todayLog] = await db.select().from(dailyLogs)
    .where(and(eq(dailyLogs.userId, userId), eq(dailyLogs.date, today))).limit(1);

  // Count today's meals
  const todayStart = new Date(today + 'T00:00:00Z');
  const todayEntries = await db.select().from(foodEntries)
    .where(and(
      eq(foodEntries.userId, userId),
      gte(foodEntries.loggedAt, todayStart),
    ));

  // 7-day adherence
  const weekAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString().split('T')[0];
  const weekLogs = await db.select().from(dailyLogs)
    .where(and(
      eq(dailyLogs.userId, userId),
      gte(dailyLogs.date, weekAgo),
    ));

  let adherence = 0;
  if (weekLogs.length > 0 && profile.calorieTarget) {
    let totalScore = 0;
    for (const log of weekLogs) {
      const diff = Math.abs((log.totalCalories || 0) - profile.calorieTarget);
      totalScore += Math.max(0, 100 - (diff / profile.calorieTarget) * 100);
    }
    adherence = Math.round(totalScore / weekLogs.length);
  }

  // Active plan
  const [activePlan] = await db.select().from(nutritionPlans)
    .where(and(eq(nutritionPlans.userId, userId), eq(nutritionPlans.status, 'active'))).limit(1);

  const targets = {
    calories: profile.calorieTarget || 2000,
    proteinG: profile.proteinTargetG || 150,
    carbsG: profile.carbTargetG || 250,
    fatG: profile.fatTargetG || 67,
  };

  const intake = {
    calories: todayLog?.totalCalories || 0,
    proteinG: todayLog?.totalProteinG || 0,
    carbsG: todayLog?.totalCarbsG || 0,
    fatG: todayLog?.totalFatG || 0,
    fiberG: todayLog?.totalFiberG || 0,
    mealsLogged: todayEntries.length,
  };

  return {
    profile: {
      displayName: profile.displayName,
      gender: profile.gender,
      age: profile.age,
      heightCm: profile.heightCm,
      weightKg: profile.weightKg,
      activityLevel: profile.activityLevel,
      primaryGoal: profile.primaryGoal,
      dietaryPreferences: (profile.dietaryPreferences as string[]) || [],
      allergies: (profile.allergies as { name: string; severity: 'strict' | 'avoid' }[]) || [],
      medicalConditions: (profile.medicalConditions as string[]) || [],
      hasEatingDisorderHistory: profile.hasEatingDisorderHistory || false,
      fitnessObjective: profile.fitnessObjective,
      mealStructure: profile.mealStructure,
      cookingSkill: profile.cookingSkill,
      cookingTimeMinutes: profile.cookingTimeMinutes,
      budgetPreference: profile.budgetPreference,
    },
    targets,
    todayIntake: intake,
    remaining: {
      calories: Math.max(0, targets.calories - intake.calories),
      proteinG: Math.max(0, targets.proteinG - intake.proteinG),
      carbsG: Math.max(0, targets.carbsG - intake.carbsG),
      fatG: Math.max(0, targets.fatG - intake.fatG),
    },
    weeklyAdherence: adherence,
    activePlanSummary: activePlan ? activePlan.name : null,
  };
}
