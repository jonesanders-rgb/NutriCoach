import { FastifyInstance } from 'fastify';
import { z } from 'zod';
import argon2 from 'argon2';
import crypto from 'crypto';
import { eq } from 'drizzle-orm';
import { db } from '../../db/index.js';
import { users, refreshTokens, profiles } from '../../db/schema.js';
import { generateAccessToken, generateRefreshToken, verifyToken } from '../../plugins/auth.js';

const registerSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8).max(128),
  displayName: z.string().min(1).max(100).optional(),
});

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string(),
});

const refreshSchema = z.object({
  refreshToken: z.string(),
});

export default async function authRoutes(fastify: FastifyInstance) {
  // Register
  fastify.post('/auth/register', async (request, reply) => {
    const body = registerSchema.parse(request.body);

    // Check if user exists
    const existing = await db.select({ id: users.id }).from(users).where(eq(users.email, body.email.toLowerCase())).limit(1);
    if (existing.length > 0) {
      return reply.status(409).send({ error: 'Email already registered' });
    }

    const passwordHash = await argon2.hash(body.password, {
      type: argon2.argon2id,
      memoryCost: 65536,
      timeCost: 3,
      parallelism: 4,
    });

    const [user] = await db.insert(users).values({
      email: body.email.toLowerCase(),
      passwordHash,
    }).returning({ id: users.id, email: users.email });

    // Create empty profile
    await db.insert(profiles).values({
      userId: user.id,
      displayName: body.displayName || null,
    });

    const accessToken = await generateAccessToken(user.id, user.email);
    const refreshTokenValue = await generateRefreshToken(user.id, user.email);

    // Store hashed refresh token
    const tokenHash = crypto.createHash('sha256').update(refreshTokenValue).digest('hex');
    await db.insert(refreshTokens).values({
      userId: user.id,
      tokenHash,
      expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
    });

    return reply.status(201).send({
      user: { id: user.id, email: user.email },
      accessToken,
      refreshToken: refreshTokenValue,
    });
  });

  // Login
  fastify.post('/auth/login', async (request, reply) => {
    const body = loginSchema.parse(request.body);

    const [user] = await db.select().from(users).where(eq(users.email, body.email.toLowerCase())).limit(1);
    if (!user) {
      return reply.status(401).send({ error: 'Invalid email or password' });
    }

    const valid = await argon2.verify(user.passwordHash, body.password);
    if (!valid) {
      return reply.status(401).send({ error: 'Invalid email or password' });
    }

    const accessToken = await generateAccessToken(user.id, user.email);
    const refreshTokenValue = await generateRefreshToken(user.id, user.email);

    const tokenHash = crypto.createHash('sha256').update(refreshTokenValue).digest('hex');
    await db.insert(refreshTokens).values({
      userId: user.id,
      tokenHash,
      expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
    });

    // Get profile for onboarding status
    const [profile] = await db.select().from(profiles).where(eq(profiles.userId, user.id)).limit(1);

    return reply.send({
      user: { id: user.id, email: user.email },
      accessToken,
      refreshToken: refreshTokenValue,
      onboardingCompleted: profile?.onboardingCompleted ?? false,
    });
  });

  // Refresh token
  fastify.post('/auth/refresh', async (request, reply) => {
    const body = refreshSchema.parse(request.body);

    let payload;
    try {
      payload = await verifyToken(body.refreshToken);
    } catch {
      return reply.status(401).send({ error: 'Invalid refresh token' });
    }

    const tokenHash = crypto.createHash('sha256').update(body.refreshToken).digest('hex');
    const [stored] = await db.select().from(refreshTokens)
      .where(eq(refreshTokens.tokenHash, tokenHash)).limit(1);

    if (!stored || stored.expiresAt < new Date()) {
      return reply.status(401).send({ error: 'Refresh token expired or revoked' });
    }

    // Rotate: delete old, create new
    await db.delete(refreshTokens).where(eq(refreshTokens.tokenHash, tokenHash));

    const accessToken = await generateAccessToken(payload.sub, payload.email);
    const newRefreshToken = await generateRefreshToken(payload.sub, payload.email);
    const newHash = crypto.createHash('sha256').update(newRefreshToken).digest('hex');

    await db.insert(refreshTokens).values({
      userId: payload.sub,
      tokenHash: newHash,
      expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
    });

    return reply.send({ accessToken, refreshToken: newRefreshToken });
  });

  // Logout
  fastify.post('/auth/logout', { preHandler: [fastify.authenticate] }, async (request, reply) => {
    const body = refreshSchema.parse(request.body);
    const tokenHash = crypto.createHash('sha256').update(body.refreshToken).digest('hex');
    await db.delete(refreshTokens).where(eq(refreshTokens.tokenHash, tokenHash));
    return reply.send({ success: true });
  });
}
