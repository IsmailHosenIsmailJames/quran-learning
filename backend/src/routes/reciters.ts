import { Hono } from 'hono';
import { DbRepository } from '../db/queries';
import { requireRole } from '../middleware/auth';
import { AppVariables, Env } from '../types';

export const recitersRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

const joinRateStore = new Map<string, { count: number; resetAt: number }>();

function checkSimpleRateLimit(
  bucket: string,
  ip: string | undefined,
  maxRequests: number,
  windowMs: number
): boolean {
  const key = `${ip || 'local'}:${bucket}`;
  const now = Date.now();
  if (joinRateStore.size > 1000) {
    for (const [k, v] of joinRateStore.entries()) {
      if (now >= v.resetAt) joinRateStore.delete(k);
    }
  }
  const entry = joinRateStore.get(key);
  if (!entry || now >= entry.resetAt) {
    joinRateStore.set(key, { count: 1, resetAt: now + windowMs });
    return true;
  }
  if (entry.count >= maxRequests) return false;
  entry.count += 1;
  return true;
}

interface ReciterPayload {
  id?: string;
  name?: string;
  nameEn?: string;
  title?: string;
  style?: string;
  qiraat?: string;
  bio?: string;
  qualification?: string;
  avatarUrl?: string;
  isDefault?: boolean;
}

// GET /api/v1/reciters (Public searchable directory: default + public_verified only)
recitersRouter.get('/', async (c) => {
  const db = new DbRepository(c.env.DB);
  const reciters = await db.listPublicReciters({
    query: c.req.query('q'),
    trackId: c.req.query('trackId'),
    lessonId: c.req.query('lessonId'),
    language: c.req.query('language'),
  });

  return c.json({
    success: true,
    total: reciters.length,
    reciters,
  });
});

// GET /api/v1/reciters/all (Staff/Admin list for Studio)
recitersRouter.get('/all', requireRole('admin', 'scholar', 'reviewer', 'qari'), async (c) => {
  const db = new DbRepository(c.env.DB);
  const reciters = await db.listReciters(false);
  return c.json({
    success: true,
    total: reciters.length,
    reciters,
  });
});

// GET /api/v1/reciters/join/:code (Zero-login student lookup by Teacher Join Code)
recitersRouter.get('/join/:code', async (c) => {
  const allowed = checkSimpleRateLimit(
    'join',
    c.req.header('cf-connecting-ip'),
    25,
    15 * 60 * 1000
  );
  if (!allowed) {
    return c.json(
      { success: false, error: 'Too many code lookup attempts. Please try again shortly.' },
      429
    );
  }

  const code = (c.req.param('code') || '').trim();
  if (!code || code.length < 4) {
    return c.json({ success: false, error: 'Invalid teacher code.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const reciter = await db.getReciterByJoinCode(code);
  if (!reciter) {
    return c.json({ success: false, error: 'No active teacher found with this code.' }, 404);
  }

  return c.json({
    success: true,
    reciter,
  });
});

// POST /api/v1/reciters/reports (Public UGC content report)
recitersRouter.post('/reports', async (c) => {
  const allowed = checkSimpleRateLimit(
    'report',
    c.req.header('cf-connecting-ip'),
    10,
    60 * 60 * 1000
  );
  if (!allowed) {
    return c.json(
      { success: false, error: 'Too many reports submitted. Please try again later.' },
      429
    );
  }

  let body: {
    reciterId?: string;
    trackId?: string;
    lessonId?: string;
    itemId?: string;
    reason?: string;
    details?: string;
  };
  try {
    body = await c.req.json();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  const reciterId = (body.reciterId || '').trim();
  const reason = (body.reason || '').trim();
  if (!reciterId || !reason) {
    return c.json({ success: false, error: 'reciterId and reason are required.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const reciter = await db.getReciterById(reciterId);
  if (!reciter) {
    return c.json({ success: false, error: 'Teacher not found.' }, 404);
  }

  const report = await db.createContentReport({
    reciterId,
    trackId: body.trackId?.trim(),
    lessonId: body.lessonId?.trim(),
    itemId: body.itemId?.trim(),
    reason: reason.slice(0, 120),
    details: body.details?.slice(0, 600),
    reporterHint: c.req.header('cf-connecting-ip') || 'anonymous',
  });

  return c.json(
    {
      success: true,
      message: 'Thank you. Your report has been submitted for review.',
      report,
    },
    201
  );
});

// POST /api/v1/reciters
recitersRouter.post('/', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  let body: ReciterPayload;
  try {
    body = await c.req.json<ReciterPayload>();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  if (!body.name) {
    return c.json({ success: false, error: 'Reciter name is required.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const reciter = await db.upsertReciter({
    id: body.id,
    name: body.name,
    nameEn: body.nameEn,
    title: body.title,
    style: body.style || 'teacher',
    qiraat: body.qiraat || 'Hafs an Asim',
    bio: body.bio,
    qualification: body.qualification,
    avatarUrl: body.avatarUrl,
    isDefault: Boolean(body.isDefault),
  });

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'upsert_reciter',
    targetType: 'reciter',
    targetId: reciter.id,
  });

  return c.json({ success: true, reciter }, 201);
});

// PUT /api/v1/reciters/:id
recitersRouter.put('/:id', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  const { id } = c.req.param();
  let body: ReciterPayload;
  try {
    body = await c.req.json<ReciterPayload>();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  if (!body.name) {
    return c.json({ success: false, error: 'Reciter name is required.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const reciter = await db.upsertReciter({
    id,
    name: body.name,
    nameEn: body.nameEn,
    title: body.title,
    style: body.style || 'teacher',
    qiraat: body.qiraat || 'Hafs an Asim',
    bio: body.bio,
    qualification: body.qualification,
    avatarUrl: body.avatarUrl,
    isDefault: Boolean(body.isDefault),
  });

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'update_reciter',
    targetType: 'reciter',
    targetId: reciter.id,
  });

  return c.json({ success: true, reciter });
});

// DELETE /api/v1/reciters/:id
recitersRouter.delete('/:id', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  const { id } = c.req.param();
  if (id === 'default') {
    return c.json({ success: false, error: 'Default reciter cannot be deleted.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const deactivated = await db.deactivateReciter(id);
  if (!deactivated) {
    return c.json({ success: false, error: 'Reciter not found.' }, 404);
  }

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'deactivate_reciter',
    targetType: 'reciter',
    targetId: id,
  });

  return c.json({ success: true, message: `Reciter ${id} deactivated.` });
});
