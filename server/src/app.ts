import Fastify from 'fastify';
import cors from '@fastify/cors';
import rateLimit from '@fastify/rate-limit';
import { config } from './config/index.js';
import authPlugin from './plugins/auth.js';
import authRoutes from './modules/auth/auth.routes.js';
import profileRoutes from './modules/profile/profile.routes.js';
import foodLogRoutes from './modules/food-log/food-log.routes.js';
import mealPlanRoutes from './modules/meal-plans/meal-plan.routes.js';
import suggestionsRoutes from './modules/suggestions/suggestions.routes.js';
import analyticsRoutes from './modules/analytics/analytics.routes.js';
import syncRoutes from './modules/sync/sync.routes.js';

const app = Fastify({
  logger: {
    level: config.NODE_ENV === 'production' ? 'info' : 'debug',
  },
});

// Plugins
await app.register(cors, { origin: true });
await app.register(rateLimit, { max: 100, timeWindow: '1 minute' });
await app.register(authPlugin);

// Error handler for Zod validation
app.setErrorHandler((error: Error & { statusCode?: number }, _request, reply) => {
  if (error.name === 'ZodError') {
    return reply.status(400).send({
      error: 'Validation error',
      details: JSON.parse(error.message),
    });
  }
  app.log.error(error);
  return reply.status(error.statusCode ?? 500).send({
    error: error.message || 'Internal server error',
  });
});

// Routes
await app.register(authRoutes);
await app.register(profileRoutes);
await app.register(foodLogRoutes);
await app.register(mealPlanRoutes);
await app.register(suggestionsRoutes);
await app.register(analyticsRoutes);
await app.register(syncRoutes);

// Health check
app.get('/health', async () => ({ status: 'ok', timestamp: new Date().toISOString() }));

// Start server
try {
  await app.listen({ port: config.PORT, host: '0.0.0.0' });
  app.log.info(`NutriCoach server running on port ${config.PORT}`);
} catch (err) {
  app.log.error(err);
  process.exit(1);
}

export default app;
