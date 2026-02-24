import { pgTable, uuid, text, varchar, timestamp, boolean, integer, real, jsonb, pgEnum, index, uniqueIndex } from 'drizzle-orm/pg-core';

// Enums
export const goalTypeEnum = pgEnum('goal_type', ['eat_healthier', 'lose_weight', 'build_muscle', 'manage_condition']);
export const activityLevelEnum = pgEnum('activity_level', ['sedentary', 'lightly_active', 'moderately_active', 'very_active', 'athlete']);
export const mealTypeEnum = pgEnum('meal_type', ['breakfast', 'lunch', 'dinner', 'snack']);
export const foodSourceEnum = pgEnum('food_source', ['text', 'barcode', 'photo', 'manual']);
export const syncStatusEnum = pgEnum('sync_status', ['synced', 'pending', 'conflict']);
export const suggestionTypeEnum = pgEnum('suggestion_type', ['encouragement', 'warning', 'tip', 'insight', 'adjustment']);
export const suggestionPriorityEnum = pgEnum('suggestion_priority', ['low', 'medium', 'high']);
export const planStatusEnum = pgEnum('plan_status', ['generating', 'active', 'completed', 'archived']);
export const fitnessObjectiveEnum = pgEnum('fitness_objective', ['lose_fat', 'build_muscle', 'recomp', 'performance', 'maintain']);

// Users table
export const users = pgTable('users', {
  id: uuid('id').defaultRandom().primaryKey(),
  email: varchar('email', { length: 255 }).notNull().unique(),
  passwordHash: text('password_hash').notNull(),
  emailVerified: boolean('email_verified').default(false),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  updatedAt: timestamp('updated_at').defaultNow().notNull(),
});

// Profiles table
export const profiles = pgTable('profiles', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').references(() => users.id, { onDelete: 'cascade' }).notNull().unique(),
  displayName: varchar('display_name', { length: 100 }),
  gender: varchar('gender', { length: 20 }),
  age: integer('age'),
  heightCm: real('height_cm'),
  weightKg: real('weight_kg'),
  activityLevel: activityLevelEnum('activity_level'),
  primaryGoal: goalTypeEnum('primary_goal'),
  secondaryGoals: jsonb('secondary_goals').$type<string[]>().default([]),
  dietaryPreferences: jsonb('dietary_preferences').$type<string[]>().default([]),
  dislikedFoods: jsonb('disliked_foods').$type<string[]>().default([]),
  allergies: jsonb('allergies').$type<{ name: string; severity: 'strict' | 'avoid' }[]>().default([]),
  medicalConditions: jsonb('medical_conditions').$type<string[]>().default([]),
  medications: text('medications'),
  providerGuidelines: text('provider_guidelines'),
  hasEatingDisorderHistory: boolean('has_eating_disorder_history').default(false),
  fitnessObjective: fitnessObjectiveEnum('fitness_objective'),
  targetWeightKg: real('target_weight_kg'),
  trainingTypes: jsonb('training_types').$type<string[]>().default([]),
  trainingHoursPerWeek: real('training_hours_per_week'),
  mealStructure: varchar('meal_structure', { length: 50 }),
  cookingSkill: varchar('cooking_skill', { length: 20 }),
  cookingTimeMinutes: integer('cooking_time_minutes'),
  budgetPreference: varchar('budget_preference', { length: 20 }),
  kitchenEquipment: jsonb('kitchen_equipment').$type<string[]>().default([]),
  waterIntakeMl: integer('water_intake_ml'),
  snackingPattern: varchar('snacking_pattern', { length: 50 }),
  planStyle: varchar('plan_style', { length: 30 }),
  typicalBreakfast: text('typical_breakfast'),
  typicalLunch: text('typical_lunch'),
  typicalDinner: text('typical_dinner'),
  tdeeCalculated: integer('tdee_calculated'),
  calorieTarget: integer('calorie_target'),
  proteinTargetG: integer('protein_target_g'),
  carbTargetG: integer('carb_target_g'),
  fatTargetG: integer('fat_target_g'),
  onboardingCompleted: boolean('onboarding_completed').default(false),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  updatedAt: timestamp('updated_at').defaultNow().notNull(),
});

// Food entries
export const foodEntries = pgTable('food_entries', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').references(() => users.id, { onDelete: 'cascade' }).notNull(),
  mealId: uuid('meal_id').references(() => meals.id),
  name: varchar('name', { length: 255 }).notNull(),
  brand: varchar('brand', { length: 255 }),
  servingSize: real('serving_size'),
  servingUnit: varchar('serving_unit', { length: 50 }),
  quantity: real('quantity').default(1),
  calories: real('calories'),
  proteinG: real('protein_g'),
  carbsG: real('carbs_g'),
  fatG: real('fat_g'),
  fiberG: real('fiber_g'),
  sugarG: real('sugar_g'),
  sodiumMg: real('sodium_mg'),
  micronutrients: jsonb('micronutrients').$type<Record<string, number>>(),
  source: foodSourceEnum('source').notNull(),
  barcode: varchar('barcode', { length: 50 }),
  photoUrl: text('photo_url'),
  userConfirmed: boolean('user_confirmed').default(false),
  syncStatus: syncStatusEnum('sync_status').default('pending'),
  loggedAt: timestamp('logged_at').defaultNow().notNull(),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  updatedAt: timestamp('updated_at').defaultNow().notNull(),
}, (table) => [
  index('food_entries_user_id_idx').on(table.userId),
  index('food_entries_logged_at_idx').on(table.loggedAt),
]);

// Meals
export const meals = pgTable('meals', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').references(() => users.id, { onDelete: 'cascade' }).notNull(),
  dailyLogId: uuid('daily_log_id').references(() => dailyLogs.id),
  mealType: mealTypeEnum('meal_type').notNull(),
  name: varchar('name', { length: 255 }),
  loggedAt: timestamp('logged_at').defaultNow().notNull(),
  createdAt: timestamp('created_at').defaultNow().notNull(),
});

// Daily logs
export const dailyLogs = pgTable('daily_logs', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').references(() => users.id, { onDelete: 'cascade' }).notNull(),
  date: varchar('date', { length: 10 }).notNull(), // YYYY-MM-DD
  totalCalories: real('total_calories').default(0),
  totalProteinG: real('total_protein_g').default(0),
  totalCarbsG: real('total_carbs_g').default(0),
  totalFatG: real('total_fat_g').default(0),
  totalFiberG: real('total_fiber_g').default(0),
  waterMl: integer('water_ml').default(0),
  adherenceScore: real('adherence_score'),
  notes: text('notes'),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  updatedAt: timestamp('updated_at').defaultNow().notNull(),
}, (table) => [
  uniqueIndex('daily_logs_user_date_idx').on(table.userId, table.date),
]);

// Nutrition plans
export const nutritionPlans = pgTable('nutrition_plans', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').references(() => users.id, { onDelete: 'cascade' }).notNull(),
  name: varchar('name', { length: 255 }),
  status: planStatusEnum('status').default('generating'),
  startDate: varchar('start_date', { length: 10 }),
  endDate: varchar('end_date', { length: 10 }),
  dailyCalorieTarget: integer('daily_calorie_target'),
  dailyProteinG: integer('daily_protein_g'),
  dailyCarbsG: integer('daily_carbs_g'),
  dailyFatG: integer('daily_fat_g'),
  planData: jsonb('plan_data'), // Full plan JSON from Claude
  groceryList: jsonb('grocery_list').$type<{ item: string; quantity: string; category: string }[]>(),
  insights: jsonb('insights').$type<string[]>(),
  jobId: varchar('job_id', { length: 100 }),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  updatedAt: timestamp('updated_at').defaultNow().notNull(),
});

// Planned meals within a plan
export const plannedMeals = pgTable('planned_meals', {
  id: uuid('id').defaultRandom().primaryKey(),
  planId: uuid('plan_id').references(() => nutritionPlans.id, { onDelete: 'cascade' }).notNull(),
  dayNumber: integer('day_number').notNull(), // 1-7
  mealType: mealTypeEnum('meal_type').notNull(),
  name: varchar('name', { length: 255 }).notNull(),
  description: text('description'),
  recipe: jsonb('recipe').$type<{ ingredients: { name: string; amount: string }[]; instructions: string[] }>(),
  calories: real('calories'),
  proteinG: real('protein_g'),
  carbsG: real('carbs_g'),
  fatG: real('fat_g'),
  prepTimeMinutes: integer('prep_time_minutes'),
  swapped: boolean('swapped').default(false),
  originalMealId: uuid('original_meal_id'),
  createdAt: timestamp('created_at').defaultNow().notNull(),
});

// Suggestions
export const suggestions = pgTable('suggestions', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').references(() => users.id, { onDelete: 'cascade' }).notNull(),
  type: suggestionTypeEnum('type').notNull(),
  priority: suggestionPriorityEnum('priority').default('medium'),
  title: varchar('title', { length: 255 }).notNull(),
  message: text('message').notNull(),
  actionUrl: text('action_url'),
  read: boolean('read').default(false),
  dismissed: boolean('dismissed').default(false),
  actedOn: boolean('acted_on').default(false),
  expiresAt: timestamp('expires_at'),
  createdAt: timestamp('created_at').defaultNow().notNull(),
});

// Food database (cached)
export const foodDatabase = pgTable('food_database', {
  id: uuid('id').defaultRandom().primaryKey(),
  fdcId: varchar('fdc_id', { length: 50 }),
  barcode: varchar('barcode', { length: 50 }),
  name: varchar('name', { length: 500 }).notNull(),
  brand: varchar('brand', { length: 255 }),
  servingSize: real('serving_size'),
  servingUnit: varchar('serving_unit', { length: 50 }),
  calories: real('calories'),
  proteinG: real('protein_g'),
  carbsG: real('carbs_g'),
  fatG: real('fat_g'),
  fiberG: real('fiber_g'),
  sugarG: real('sugar_g'),
  sodiumMg: real('sodium_mg'),
  micronutrients: jsonb('micronutrients').$type<Record<string, number>>(),
  source: varchar('source', { length: 50 }).notNull(), // 'usda' | 'openfoodfacts'
  lastVerified: timestamp('last_verified'),
  createdAt: timestamp('created_at').defaultNow().notNull(),
}, (table) => [
  index('food_database_name_idx').on(table.name),
  index('food_database_barcode_idx').on(table.barcode),
]);

// Refresh tokens
export const refreshTokens = pgTable('refresh_tokens', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').references(() => users.id, { onDelete: 'cascade' }).notNull(),
  tokenHash: text('token_hash').notNull(),
  deviceInfo: varchar('device_info', { length: 255 }),
  expiresAt: timestamp('expires_at').notNull(),
  createdAt: timestamp('created_at').defaultNow().notNull(),
});

// Sync cursors
export const syncCursors = pgTable('sync_cursors', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').references(() => users.id, { onDelete: 'cascade' }).notNull(),
  deviceId: varchar('device_id', { length: 100 }).notNull(),
  lastSyncedAt: timestamp('last_synced_at').notNull(),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  updatedAt: timestamp('updated_at').defaultNow().notNull(),
}, (table) => [
  uniqueIndex('sync_cursors_user_device_idx').on(table.userId, table.deviceId),
]);

// Coaching conversations
export const coachingConversations = pgTable('coaching_conversations', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').references(() => users.id, { onDelete: 'cascade' }).notNull(),
  role: varchar('role', { length: 20 }).notNull(), // 'user' | 'assistant'
  content: text('content').notNull(),
  tokenCount: integer('token_count'),
  createdAt: timestamp('created_at').defaultNow().notNull(),
});
