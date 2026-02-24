CREATE TYPE "public"."activity_level" AS ENUM('sedentary', 'lightly_active', 'moderately_active', 'very_active', 'athlete');--> statement-breakpoint
CREATE TYPE "public"."fitness_objective" AS ENUM('lose_fat', 'build_muscle', 'recomp', 'performance', 'maintain');--> statement-breakpoint
CREATE TYPE "public"."food_source" AS ENUM('text', 'barcode', 'photo', 'manual');--> statement-breakpoint
CREATE TYPE "public"."goal_type" AS ENUM('eat_healthier', 'lose_weight', 'build_muscle', 'manage_condition');--> statement-breakpoint
CREATE TYPE "public"."meal_type" AS ENUM('breakfast', 'lunch', 'dinner', 'snack');--> statement-breakpoint
CREATE TYPE "public"."plan_status" AS ENUM('generating', 'active', 'completed', 'archived');--> statement-breakpoint
CREATE TYPE "public"."suggestion_priority" AS ENUM('low', 'medium', 'high');--> statement-breakpoint
CREATE TYPE "public"."suggestion_type" AS ENUM('encouragement', 'warning', 'tip', 'insight', 'adjustment');--> statement-breakpoint
CREATE TYPE "public"."sync_status" AS ENUM('synced', 'pending', 'conflict');--> statement-breakpoint
CREATE TABLE "coaching_conversations" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"role" varchar(20) NOT NULL,
	"content" text NOT NULL,
	"token_count" integer,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "daily_logs" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"date" varchar(10) NOT NULL,
	"total_calories" real DEFAULT 0,
	"total_protein_g" real DEFAULT 0,
	"total_carbs_g" real DEFAULT 0,
	"total_fat_g" real DEFAULT 0,
	"total_fiber_g" real DEFAULT 0,
	"water_ml" integer DEFAULT 0,
	"adherence_score" real,
	"notes" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "food_database" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"fdc_id" varchar(50),
	"barcode" varchar(50),
	"name" varchar(500) NOT NULL,
	"brand" varchar(255),
	"serving_size" real,
	"serving_unit" varchar(50),
	"calories" real,
	"protein_g" real,
	"carbs_g" real,
	"fat_g" real,
	"fiber_g" real,
	"sugar_g" real,
	"sodium_mg" real,
	"micronutrients" jsonb,
	"source" varchar(50) NOT NULL,
	"last_verified" timestamp,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "food_entries" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"meal_id" uuid,
	"name" varchar(255) NOT NULL,
	"brand" varchar(255),
	"serving_size" real,
	"serving_unit" varchar(50),
	"quantity" real DEFAULT 1,
	"calories" real,
	"protein_g" real,
	"carbs_g" real,
	"fat_g" real,
	"fiber_g" real,
	"sugar_g" real,
	"sodium_mg" real,
	"micronutrients" jsonb,
	"source" "food_source" NOT NULL,
	"barcode" varchar(50),
	"photo_url" text,
	"user_confirmed" boolean DEFAULT false,
	"sync_status" "sync_status" DEFAULT 'pending',
	"logged_at" timestamp DEFAULT now() NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "meals" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"daily_log_id" uuid,
	"meal_type" "meal_type" NOT NULL,
	"name" varchar(255),
	"logged_at" timestamp DEFAULT now() NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "nutrition_plans" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"name" varchar(255),
	"status" "plan_status" DEFAULT 'generating',
	"start_date" varchar(10),
	"end_date" varchar(10),
	"daily_calorie_target" integer,
	"daily_protein_g" integer,
	"daily_carbs_g" integer,
	"daily_fat_g" integer,
	"plan_data" jsonb,
	"grocery_list" jsonb,
	"insights" jsonb,
	"job_id" varchar(100),
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "planned_meals" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"plan_id" uuid NOT NULL,
	"day_number" integer NOT NULL,
	"meal_type" "meal_type" NOT NULL,
	"name" varchar(255) NOT NULL,
	"description" text,
	"recipe" jsonb,
	"calories" real,
	"protein_g" real,
	"carbs_g" real,
	"fat_g" real,
	"prep_time_minutes" integer,
	"swapped" boolean DEFAULT false,
	"original_meal_id" uuid,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "profiles" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"display_name" varchar(100),
	"gender" varchar(20),
	"age" integer,
	"height_cm" real,
	"weight_kg" real,
	"activity_level" "activity_level",
	"primary_goal" "goal_type",
	"secondary_goals" jsonb DEFAULT '[]'::jsonb,
	"dietary_preferences" jsonb DEFAULT '[]'::jsonb,
	"disliked_foods" jsonb DEFAULT '[]'::jsonb,
	"allergies" jsonb DEFAULT '[]'::jsonb,
	"medical_conditions" jsonb DEFAULT '[]'::jsonb,
	"medications" text,
	"provider_guidelines" text,
	"has_eating_disorder_history" boolean DEFAULT false,
	"fitness_objective" "fitness_objective",
	"target_weight_kg" real,
	"training_types" jsonb DEFAULT '[]'::jsonb,
	"training_hours_per_week" real,
	"meal_structure" varchar(50),
	"cooking_skill" varchar(20),
	"cooking_time_minutes" integer,
	"budget_preference" varchar(20),
	"kitchen_equipment" jsonb DEFAULT '[]'::jsonb,
	"water_intake_ml" integer,
	"snacking_pattern" varchar(50),
	"plan_style" varchar(30),
	"typical_breakfast" text,
	"typical_lunch" text,
	"typical_dinner" text,
	"tdee_calculated" integer,
	"calorie_target" integer,
	"protein_target_g" integer,
	"carb_target_g" integer,
	"fat_target_g" integer,
	"onboarding_completed" boolean DEFAULT false,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "profiles_user_id_unique" UNIQUE("user_id")
);
--> statement-breakpoint
CREATE TABLE "refresh_tokens" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"token_hash" text NOT NULL,
	"device_info" varchar(255),
	"expires_at" timestamp NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "suggestions" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"type" "suggestion_type" NOT NULL,
	"priority" "suggestion_priority" DEFAULT 'medium',
	"title" varchar(255) NOT NULL,
	"message" text NOT NULL,
	"action_url" text,
	"read" boolean DEFAULT false,
	"dismissed" boolean DEFAULT false,
	"acted_on" boolean DEFAULT false,
	"expires_at" timestamp,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "sync_cursors" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"device_id" varchar(100) NOT NULL,
	"last_synced_at" timestamp NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "users" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"email" varchar(255) NOT NULL,
	"password_hash" text NOT NULL,
	"email_verified" boolean DEFAULT false,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "users_email_unique" UNIQUE("email")
);
--> statement-breakpoint
ALTER TABLE "coaching_conversations" ADD CONSTRAINT "coaching_conversations_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "daily_logs" ADD CONSTRAINT "daily_logs_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "food_entries" ADD CONSTRAINT "food_entries_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "food_entries" ADD CONSTRAINT "food_entries_meal_id_meals_id_fk" FOREIGN KEY ("meal_id") REFERENCES "public"."meals"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "meals" ADD CONSTRAINT "meals_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "meals" ADD CONSTRAINT "meals_daily_log_id_daily_logs_id_fk" FOREIGN KEY ("daily_log_id") REFERENCES "public"."daily_logs"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "nutrition_plans" ADD CONSTRAINT "nutrition_plans_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "planned_meals" ADD CONSTRAINT "planned_meals_plan_id_nutrition_plans_id_fk" FOREIGN KEY ("plan_id") REFERENCES "public"."nutrition_plans"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "profiles" ADD CONSTRAINT "profiles_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "refresh_tokens" ADD CONSTRAINT "refresh_tokens_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "suggestions" ADD CONSTRAINT "suggestions_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sync_cursors" ADD CONSTRAINT "sync_cursors_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE UNIQUE INDEX "daily_logs_user_date_idx" ON "daily_logs" USING btree ("user_id","date");--> statement-breakpoint
CREATE INDEX "food_database_name_idx" ON "food_database" USING btree ("name");--> statement-breakpoint
CREATE INDEX "food_database_barcode_idx" ON "food_database" USING btree ("barcode");--> statement-breakpoint
CREATE INDEX "food_entries_user_id_idx" ON "food_entries" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "food_entries_logged_at_idx" ON "food_entries" USING btree ("logged_at");--> statement-breakpoint
CREATE UNIQUE INDEX "sync_cursors_user_device_idx" ON "sync_cursors" USING btree ("user_id","device_id");