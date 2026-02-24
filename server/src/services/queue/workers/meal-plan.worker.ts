import { eq } from 'drizzle-orm';
import { db } from '../../../db/index.js';
import { nutritionPlans, plannedMeals } from '../../../db/schema.js';
import { getAnthropicClient, QUALITY_MODEL, formatContextForPrompt } from '../../claude/client.js';
import { buildCoachingContext } from '../../claude/context-builder.js';
import { buildMealPlanPrompt } from '../../claude/prompts/meal-plan.js';
import { NUTRITION_COACH_SYSTEM_PROMPT } from '../../claude/prompts/system.js';

interface MealPlanJob {
  planId: string;
  userId: string;
}

export async function processMealPlanJob(job: MealPlanJob): Promise<void> {
  const { planId, userId } = job;

  try {
    // Build context
    const context = await buildCoachingContext(userId);
    const contextStr = formatContextForPrompt(context);
    const prompt = buildMealPlanPrompt(contextStr);

    // Call Claude Opus for quality meal plan
    const client = getAnthropicClient();
    const response = await client.messages.create({
      model: QUALITY_MODEL,
      max_tokens: 8192,
      system: NUTRITION_COACH_SYSTEM_PROMPT,
      messages: [{ role: 'user', content: prompt }],
    });

    // Extract text response
    const textBlock = response.content.find((block: { type: string }) => block.type === 'text');
    if (!textBlock || textBlock.type !== 'text') {
      throw new Error('No text response from Claude');
    }

    // Parse the JSON response
    const planData = JSON.parse(textBlock.text);

    // Save planned meals
    if (planData.days) {
      for (const day of planData.days) {
        for (const meal of day.meals) {
          await db.insert(plannedMeals).values({
            planId,
            dayNumber: day.dayNumber,
            mealType: meal.mealType,
            name: meal.name,
            description: meal.description,
            recipe: meal.recipe,
            calories: meal.calories,
            proteinG: meal.proteinG,
            carbsG: meal.carbsG,
            fatG: meal.fatG,
            prepTimeMinutes: meal.prepTimeMinutes,
          });
        }
      }
    }

    // Update plan status
    const startDate = new Date().toISOString().split('T')[0];
    const endDate = new Date(Date.now() + 6 * 24 * 60 * 60 * 1000).toISOString().split('T')[0];

    await db.update(nutritionPlans).set({
      status: 'active',
      startDate,
      endDate,
      planData,
      groceryList: planData.groceryList || [],
      insights: planData.insights || [],
      updatedAt: new Date(),
    }).where(eq(nutritionPlans.id, planId));

  } catch (error) {
    // Mark plan as failed
    await db.update(nutritionPlans).set({
      status: 'archived',
      planData: { error: String(error) },
      updatedAt: new Date(),
    }).where(eq(nutritionPlans.id, planId));
    throw error;
  }
}
