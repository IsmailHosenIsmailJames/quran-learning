import { Hono } from 'hono';
import { DbRepository } from '../db/queries';
import { requireRole } from '../middleware/auth';
import { AppVariables, Env } from '../types';

export const recitersRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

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

// GET /api/v1/reciters
recitersRouter.get('/', async (c) => {
  const db = new DbRepository(c.env.DB);
  const reciters = await db.listReciters(false);

  return c.json({
    success: true,
    total: reciters.length,
    reciters,
  });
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
