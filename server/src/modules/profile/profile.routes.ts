import { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { eq } from 'drizzle-orm';
import { db } from '../../db/index.js';
import { profiles } from '../../db/schema.js';

function calculateTDEE(gender: string, age: number, heightCm: number, weightKg: number, activityLevel: string): number {
  // Mifflin-St Jeor equation
  let bmr: number;
  if (gender === 'male') {
    bmr = 10 * weightKg + 6.25 * heightCm - 5 * age + 5;
  } else {
    bmr = 10 * weightKg + 6.25 * heightCm - 5 * age - 161;
  }

  const multipliers: Record<string, number> = {
    sedentary: 1.2,
    lightly_active: 1.375,
    moderately_active: 1.55,
    very_active: 1.725,
    athlete: 1.9,
  };

  return Math.round(bmr * (multipliers[activityLevel] || 1.55));
}

function calculateMacroTargets(tdee: number, goal: string, weightKg: number) {
  let calorieTarget = tdee;
  if (goal === 'lose_weight') calorieTarget = Math.round(tdee * 0.8); // 20% deficit
  if (goal === 'build_muscle') calorieTarget = Math.round(tdee * 1.1); // 10% surplus

  // Protein: 1.6-2.2g/kg for fitness, 1.2g/kg for general
  const proteinPerKg = ['build_muscle', 'lose_weight'].includes(goal) ? 2.0 : 1.2;
  const proteinG = Math.round(weightKg * proteinPerKg);
  const proteinCals = proteinG * 4;

  // Fat: 25-30% of calories
  const fatCals = Math.round(calorieTarget * 0.27);
  const fatG = Math.round(fatCals / 9);

  // Carbs: remaining calories
  const carbCals = calorieTarget - proteinCals - fatCals;
  const carbG = Math.round(carbCals / 4);

  return { calorieTarget, proteinTargetG: proteinG, carbTargetG: carbG, fatTargetG: fatG };
}

const onboardingSchema = z.object({
  // Section 1: Goals
  primaryGoal: z.enum(['eat_healthier', 'lose_weight', 'build_muscle', 'manage_condition']),
  secondaryGoals: z.array(z.string()).default([]),

  // Section 2: Personal info
  gender: z.string(),
  age: z.number().min(13).max(120),
  heightCm: z.number().min(50).max(300),
  weightKg: z.number().min(20).max(500),
  activityLevel: z.enum(['sedentary', 'lightly_active', 'moderately_active', 'very_active', 'athlete']),

  // Section 3: Dietary
  dietaryPreferences: z.array(z.string()).default([]),
  dislikedFoods: z.array(z.string()).default([]),

  // Section 4: Allergies
  allergies: z.array(z.object({
    name: z.string(),
    severity: z.enum(['strict', 'avoid']),
  })).default([]),

  // Section 5: Medical
  medicalConditions: z.array(z.string()).default([]),
  medications: z.string().optional(),
  providerGuidelines: z.string().optional(),
  hasEatingDisorderHistory: z.boolean().default(false),

  // Section 6: Fitness
  fitnessObjective: z.enum(['lose_fat', 'build_muscle', 'recomp', 'performance', 'maintain']).optional(),
  targetWeightKg: z.number().optional(),
  trainingTypes: z.array(z.string()).default([]),
  trainingHoursPerWeek: z.number().optional(),

  // Section 7: Lifestyle
  mealStructure: z.string().optional(),
  cookingSkill: z.string().optional(),
  cookingTimeMinutes: z.number().optional(),
  budgetPreference: z.string().optional(),
  kitchenEquipment: z.array(z.string()).default([]),

  // Section 8: Current habits
  waterIntakeMl: z.number().optional(),
  snackingPattern: z.string().optional(),
  planStyle: z.string().optional(),
  typicalBreakfast: z.string().optional(),
  typicalLunch: z.string().optional(),
  typicalDinner: z.string().optional(),
});

export default async function profileRoutes(fastify: FastifyInstance) {
  // Get profile
  fastify.get('/profile', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const [profile] = await db.select().from(profiles)
      .where(eq(profiles.userId, request.user!.sub)).limit(1);

    if (!profile) {
      return reply.status(404).send({ error: 'Profile not found' });
    }

    return reply.send(profile);
  });

  // Submit onboarding
  fastify.post('/profile/onboarding', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const body = onboardingSchema.parse(request.body);
    const userId = request.user!.sub;

    // Calculate TDEE and macros
    const tdee = calculateTDEE(body.gender, body.age, body.heightCm, body.weightKg, body.activityLevel);
    const macros = calculateMacroTargets(tdee, body.primaryGoal, body.weightKg);

    const [profile] = await db.update(profiles)
      .set({
        ...body,
        tdeeCalculated: tdee,
        ...macros,
        onboardingCompleted: true,
        updatedAt: new Date(),
      })
      .where(eq(profiles.userId, userId))
      .returning();

    return reply.send(profile);
  });

  // Update profile
  fastify.put('/profile', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const userId = request.user!.sub;
    const updates = request.body as Record<string, unknown>;

    // Recalculate TDEE/macros if relevant fields change
    if (updates.gender || updates.age || updates.heightCm || updates.weightKg || updates.activityLevel) {
      const [current] = await db.select().from(profiles).where(eq(profiles.userId, userId)).limit(1);
      if (current) {
        const gender = (updates.gender as string) || current.gender || 'female';
        const age = (updates.age as number) || current.age || 30;
        const heightCm = (updates.heightCm as number) || current.heightCm || 170;
        const weightKg = (updates.weightKg as number) || current.weightKg || 70;
        const activityLevel = (updates.activityLevel as string) || current.activityLevel || 'moderately_active';

        const tdee = calculateTDEE(gender, age, heightCm, weightKg, activityLevel);
        const macros = calculateMacroTargets(tdee, current.primaryGoal || 'eat_healthier', weightKg);
        Object.assign(updates, { tdeeCalculated: tdee, ...macros });
      }
    }

    const [profile] = await db.update(profiles)
      .set({ ...updates, updatedAt: new Date() })
      .where(eq(profiles.userId, userId))
      .returning();

    return reply.send(profile);
  });
}
