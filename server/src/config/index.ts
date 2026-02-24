import { z } from 'zod';

const envSchema = z.object({
  DATABASE_URL: z.string().default('postgresql://nutricoach:nutricoach@localhost:5432/nutricoach'),
  REDIS_URL: z.string().default('redis://localhost:6379'),
  ANTHROPIC_API_KEY: z.string().default('sk-ant-placeholder'),
  JWT_PRIVATE_KEY: z.string().default('dev-private-key'),
  JWT_PUBLIC_KEY: z.string().default('dev-public-key'),
  PORT: z.coerce.number().default(3000),
  NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
});

export const config = envSchema.parse(process.env);
export type Config = z.infer<typeof envSchema>;
