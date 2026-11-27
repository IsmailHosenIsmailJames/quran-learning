import { Hono } from 'hono';
import { DbRepository } from '../db/queries';
import { optionalAuth, sha256Hex, timingSafeEqualStr } from '../middleware/auth';
import { AppVariables, Env } from '../types';

export const progressRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

function isValidLearnerId(id: string): boolean {
  return /^[a-zA-Z0-9._:@-]{4,120}$/.test(id);
}

// GET /api/v1/progress/:learnerId
progressRouter.get('/:learnerId', optionalAuth, async (c) => {
  const { learnerId } = c.req.param();
  if (!isValidLearnerId(learnerId)) {
    return c.json({ success: false, error: 'Invalid learnerId format.' }, 400);
  }

  const authUser = c.get('authUser');
  const isAuthorizedStaff = Boolean(
    authUser &&
      (authUser.role === 'admin' || authUser.email.toLowerCase() === learnerId.toLowerCase())
  );
  const learnerKey = (c.req.header('x-learner-key') || '').trim();

  if (!isAuthorizedStaff && learnerKey.length < 16) {
    return c.json(
      { success: false, error: 'Authentication or X-Learner-Key header (min 16 chars) required.' },
      401
    );
  }

  const db = new DbRepository(c.env.DB);
  const data = await db.getLearnerProgress(learnerId);
  if (!data) {
    return c.json({ success: true, found: false, progress: null });
  }

  if (!isAuthorizedStaff) {
    if (!data.syncKeyHash) {
      return c.json({ success: false, error: 'Forbidden for unlinked legacy learner record.' }, 403);
    }
    const providedHash = await sha256Hex(learnerKey);
    if (!timingSafeEqualStr(data.syncKeyHash, providedHash)) {
      return c.json({ success: false, error: 'Invalid learner sync key.' }, 403);
    }
  }

  let parsed: unknown = {};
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
progressRouter.put('/:learnerId', optionalAuth, async (c) => {
  const { learnerId } = c.req.param();
  if (!isValidLearnerId(learnerId)) {
    return c.json({ success: false, error: 'Invalid learnerId format.' }, 400);
  }

  const authUser = c.get('authUser');
  const isAuthorizedStaff = Boolean(
    authUser &&
      (authUser.role === 'admin' || authUser.email.toLowerCase() === learnerId.toLowerCase())
  );
  const learnerKey = (c.req.header('x-learner-key') || '').trim();

  if (!isAuthorizedStaff && learnerKey.length < 16) {
    return c.json(
      { success: false, error: 'Authentication or X-Learner-Key header (min 16 chars) required.' },
      401
    );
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
  let keyHash: string | undefined;
  if (learnerKey.length >= 16) {
    keyHash = await sha256Hex(learnerKey);
  }

  if (!isAuthorizedStaff) {
    const existing = await db.getLearnerProgress(learnerId);
    if (existing?.syncKeyHash && (!keyHash || !timingSafeEqualStr(existing.syncKeyHash, keyHash))) {
      return c.json({ success: false, error: 'Invalid learner sync key.' }, 403);
    }
  }

  const updatedAt = await db.saveLearnerProgress({
    learnerId,
    progressJson: JSON.stringify(body.progress ?? {}),
    streakDays: Number(body.streakDays ?? 0),
    totalXp: Number(body.totalXp ?? 0),
    lastPracticeDate: body.lastPracticeDate,
    syncKeyHash: keyHash,
  });

  return c.json({
    success: true,
    learnerId,
    updatedAt,
  });
});
