import { Hono } from 'hono';
import { DbRepository } from '../db/queries';
import { AppVariables, Env } from '../types';

export const progressRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

function isValidLearnerId(id: string): boolean {
  return /^[a-zA-Z0-9._:@-]{4,120}$/.test(id);
}

// GET /api/v1/progress/:learnerId
progressRouter.get('/:learnerId', async (c) => {
  const { learnerId } = c.req.param();
  if (!isValidLearnerId(learnerId)) {
    return c.json({ success: false, error: 'Invalid learnerId format.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const data = await db.getLearnerProgress(learnerId);
  if (!data) {
    return c.json({ success: true, found: false, progress: null });
  }

  let parsed: any = {};
  try {
    parsed = JSON.parse(data.progressJson);
  } catch {
    parsed = {};
  }

  return c.json({
    success: true,
    found: true,
    learnerId: data.learnerId,
    streakDays: data.streakDays,
    totalXp: data.totalXp,
    lastPracticeDate: data.lastPracticeDate,
    updatedAt: data.updatedAt,
    progress: parsed,
  });
});

// PUT /api/v1/progress/:learnerId
progressRouter.put('/:learnerId', async (c) => {
  const { learnerId } = c.req.param();
  if (!isValidLearnerId(learnerId)) {
    return c.json({ success: false, error: 'Invalid learnerId format.' }, 400);
  }

  const rawText = await c.req.text();
  if (rawText.length > 100 * 1024) {
    return c.json({ success: false, error: 'Progress payload exceeds 100KB limit.' }, 413);
  }

  let body: {
    progress?: unknown;
    streakDays?: number;
    totalXp?: number;
    lastPracticeDate?: string;
  };
  try {
    body = JSON.parse(rawText);
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const updatedAt = await db.saveLearnerProgress({
    learnerId,
    progressJson: JSON.stringify(body.progress ?? {}),
    streakDays: Number(body.streakDays ?? 0),
    totalXp: Number(body.totalXp ?? 0),
    lastPracticeDate: body.lastPracticeDate,
  });

  return c.json({
    success: true,
    learnerId,
    updatedAt,
  });
});
