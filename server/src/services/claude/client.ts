import Anthropic from '@anthropic-ai/sdk';
import { config } from '../../config/index.js';

// Two-model approach:
// - Sonnet for fast parsing (food NLP, photo analysis, real-time feedback)
// - Opus for quality generation (meal plans, complex coaching)
export const FAST_MODEL = 'claude-sonnet-4-5-20250514';
export const QUALITY_MODEL = 'claude-opus-4-6-20250605';

let anthropicClient: Anthropic | null = null;

export function getAnthropicClient(): Anthropic {
  if (!anthropicClient) {
    anthropicClient = new Anthropic({
      apiKey: config.ANTHROPIC_API_KEY,
    });
  }
  return anthropicClient;
}

export interface CoachingContext {
  profile: {
    displayName: string | null;
    gender: string | null;
    age: number | null;
    heightCm: number | null;
    weightKg: number | null;
    activityLevel: string | null;
    primaryGoal: string | null;
    dietaryPreferences: string[];
    allergies: { name: string; severity: 'strict' | 'avoid' }[];
    medicalConditions: string[];
    hasEatingDisorderHistory: boolean;
    fitnessObjective: string | null;
    mealStructure: string | null;
    cookingSkill: string | null;
    cookingTimeMinutes: number | null;
    budgetPreference: string | null;
  };
  targets: {
    calories: number;
    proteinG: number;
    carbsG: number;
    fatG: number;
  };
  todayIntake: {
    calories: number;
    proteinG: number;
    carbsG: number;
    fatG: number;
    fiberG: number;
    mealsLogged: number;
  };
  remaining: {
    calories: number;
    proteinG: number;
    carbsG: number;
    fatG: number;
  };
  weeklyAdherence: number; // 0-100
  activePlanSummary: string | null;
}

export function formatContextForPrompt(ctx: CoachingContext): string {
  const lines: string[] = [];

  lines.push('## User Profile');
  if (ctx.profile.displayName) lines.push(`Name: ${ctx.profile.displayName}`);
  if (ctx.profile.gender) lines.push(`Gender: ${ctx.profile.gender}`);
  if (ctx.profile.age) lines.push(`Age: ${ctx.profile.age}`);
  if (ctx.profile.heightCm && ctx.profile.weightKg) {
    lines.push(`Height: ${ctx.profile.heightCm}cm, Weight: ${ctx.profile.weightKg}kg`);
  }
  if (ctx.profile.activityLevel) lines.push(`Activity: ${ctx.profile.activityLevel}`);
  if (ctx.profile.primaryGoal) lines.push(`Primary Goal: ${ctx.profile.primaryGoal}`);
  if (ctx.profile.fitnessObjective) lines.push(`Fitness Objective: ${ctx.profile.fitnessObjective}`);

  if (ctx.profile.dietaryPreferences.length > 0) {
    lines.push(`Dietary Preferences: ${ctx.profile.dietaryPreferences.join(', ')}`);
  }
  if (ctx.profile.allergies.length > 0) {
    const strict = ctx.profile.allergies.filter(a => a.severity === 'strict').map(a => a.name);
    const avoid = ctx.profile.allergies.filter(a => a.severity === 'avoid').map(a => a.name);
    if (strict.length) lines.push(`STRICT ALLERGIES (never include): ${strict.join(', ')}`);
    if (avoid.length) lines.push(`Intolerances (avoid): ${avoid.join(', ')}`);
  }
  if (ctx.profile.medicalConditions.length > 0) {
    lines.push(`Medical Conditions: ${ctx.profile.medicalConditions.join(', ')}`);
  }
  if (ctx.profile.hasEatingDisorderHistory) {
    lines.push(`⚠️ EATING DISORDER HISTORY: Use body-neutral language. Focus on nourishment and energy, NOT calories, weight, or restriction. Never use deficit/surplus language.`);
  }

  lines.push('');
  lines.push('## Daily Targets');
  lines.push(`Calories: ${ctx.targets.calories} kcal`);
  lines.push(`Protein: ${ctx.targets.proteinG}g | Carbs: ${ctx.targets.carbsG}g | Fat: ${ctx.targets.fatG}g`);

  lines.push('');
  lines.push("## Today's Intake So Far");
  lines.push(`Calories: ${ctx.todayIntake.calories}/${ctx.targets.calories} kcal (${Math.round(ctx.todayIntake.calories / ctx.targets.calories * 100)}%)`);
  lines.push(`Protein: ${ctx.todayIntake.proteinG}/${ctx.targets.proteinG}g | Carbs: ${ctx.todayIntake.carbsG}/${ctx.targets.carbsG}g | Fat: ${ctx.todayIntake.fatG}/${ctx.targets.fatG}g`);
  lines.push(`Meals logged today: ${ctx.todayIntake.mealsLogged}`);

  lines.push('');
  lines.push('## Remaining Budget');
  lines.push(`Calories: ${ctx.remaining.calories} kcal`);
  lines.push(`Protein: ${ctx.remaining.proteinG}g | Carbs: ${ctx.remaining.carbsG}g | Fat: ${ctx.remaining.fatG}g`);

  lines.push('');
  lines.push(`## 7-Day Adherence: ${ctx.weeklyAdherence}%`);

  if (ctx.activePlanSummary) {
    lines.push('');
    lines.push(`## Active Plan: ${ctx.activePlanSummary}`);
  }

  return lines.join('\n');
}
