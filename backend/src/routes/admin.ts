import { Hono } from 'hono';
import { Env } from '../types';
import { DbRepository } from '../db/queries';

export const adminRouter = new Hono<{ Bindings: Env }>();

// GET /api/v1/admin/verify?email=...
adminRouter.get('/verify', async (c) => {
  const email = c.req.query('email');
  if (!email) {
    return c.json({ isAdmin: false, error: 'Email parameter required' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const user = await db.getAdminUser(email);

  return c.json({
    isAdmin: Boolean(user && user.isActive),
    user: user
      ? {
          email: user.email,
          name: user.name,
          role: user.role,
        }
      : null,
  });
});

// GET /api/v1/admin/lesson-audit/:trackId/:lessonId
adminRouter.get('/lesson-audit/:trackId/:lessonId', async (c) => {
  const { trackId, lessonId } = c.req.param();
  const reciterId = c.req.query('reciterId') || 'default';

  const db = new DbRepository(c.env.DB);
  const manifest = await db.getManifestForLesson(trackId, lessonId, reciterId);

  const items = Object.values(manifest);
  const recordedCount = items.length;
  const totalDurationMs = items.reduce((acc, curr) => acc + (curr.durationMs || 0), 0);

  return c.json({
    success: true,
    trackId,
    lessonId,
    reciterId,
    recordedCount,
    totalDurationSeconds: Math.round(totalDurationMs / 1000),
    items,
  });
});

// POST /api/v1/admin/users (Add a new Qari or Admin)
adminRouter.post('/users', async (c) => {
  const requesterEmail = c.req.header('x-requester-email') || '';
  const db = new DbRepository(c.env.DB);

  const isMasterAdmin = await db.isAdmin(requesterEmail);
  if (!isMasterAdmin) {
    return c.json({ success: false, error: 'Unauthorized. Only active admins can add users.' }, 403);
  }

  const body = await c.req.json<{ email: string; name?: string; role?: 'admin' | 'qari' | 'reviewer' }>();
  if (!body.email) {
    return c.json({ success: false, error: 'User email is required' }, 400);
  }

  const id = `user_${Date.now()}`;
  const now = Date.now();
  const role = body.role || 'qari';

  await c.env.DB.prepare(
    `INSERT INTO admins (id, email, name, role, is_active, created_at)
     VALUES (?, ?, ?, ?, 1, ?)
     ON CONFLICT(email) DO UPDATE SET role = excluded.role, is_active = 1`
  )
    .bind(id, body.email.trim().toLowerCase(), body.name || '', role, now)
    .run();

  return c.json({
    success: true,
    message: `User ${body.email} successfully registered with role ${role}.`,
  });
});
