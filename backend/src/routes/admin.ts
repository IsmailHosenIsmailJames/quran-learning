import { Hono } from 'hono';
import { DbRepository } from '../db/queries';
import { hashPasscode, optionalAuth, requireRole } from '../middleware/auth';
import { AppVariables, Env, StaffRole } from '../types';

export const adminRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

// GET /api/v1/admin/verify?email=...
adminRouter.get('/verify', optionalAuth, async (c) => {
  const email = c.req.query('email');
  if (!email) {
    return c.json({ isAdmin: false, error: 'Email parameter required' }, 400);
  }

  const normalizedEmail = email.trim().toLowerCase();
  const db = new DbRepository(c.env.DB);
  const user = await db.getAdminUser(normalizedEmail);
  const authUser = c.get('authUser');
  const canViewProfile = Boolean(
    authUser &&
      (authUser.role === 'admin' || authUser.email.toLowerCase() === normalizedEmail)
  );

  return c.json({
    isAdmin: Boolean(user && user.isActive),
    ...(canViewProfile && user
      ? {
          user: {
            email: user.email,
            name: user.name,
            role: user.role,
            qualification: user.qualification,
            linkedReciterId: user.linkedReciterId,
          },
        }
      : {}),
  });
});

// GET /api/v1/admin/stats
adminRouter.get('/stats', requireRole('admin', 'scholar', 'qari', 'reviewer'), async (c) => {
  const db = new DbRepository(c.env.DB);
  const stats = await db.getAdminStats();
  return c.json({
    success: true,
    ...stats,
  });
});

// GET /api/v1/admin/lesson-audit/:trackId/:lessonId
adminRouter.get('/lesson-audit/:trackId/:lessonId', async (c) => {
  const { trackId, lessonId } = c.req.param();
  const reciterId = c.req.query('reciterId') || 'default';

  const db = new DbRepository(c.env.DB);
  const publishedManifest = await db.getManifestForLesson(trackId, lessonId, reciterId, false);
  const allManifest = await db.getManifestForLesson(trackId, lessonId, reciterId, true);

  const items = Object.values(publishedManifest).filter((i) => i.itemId !== '__lesson_intro__');
  const pendingCount = Object.values(allManifest).filter(
    (i) => i.status === 'pending_review'
  ).length;
  const totalDurationMs = items.reduce((acc, curr) => acc + (curr.durationMs || 0), 0);

  return c.json({
    success: true,
    trackId,
    lessonId,
    reciterId,
    recordedCount: items.length,
    pendingCount,
    totalDurationSeconds: Math.round(totalDurationMs / 1000),
    items,
  });
});

// GET /api/v1/admin/users (Admin only)
adminRouter.get('/users', requireRole('admin'), async (c) => {
  const db = new DbRepository(c.env.DB);
  const [users, applications] = await Promise.all([
    db.listAdminUsers(),
    db.listScholarApplications(),
  ]);
  return c.json({
    success: true,
    users,
    applications,
  });
});

// POST /api/v1/admin/users (Admin only: add/update Qari, Scholar, Reviewer, or Admin)
adminRouter.post('/users', requireRole('admin'), async (c) => {
  const authUser = c.get('authUser')!;
  let body: {
    email?: string;
    name?: string;
    role?: StaffRole;
    passcode?: string;
    qualification?: string;
    linkedReciterId?: string;
  };
  try {
    body = await c.req.json();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  const email = (body.email || '').trim().toLowerCase();
  if (!email) {
    return c.json({ success: false, error: 'User email is required' }, 400);
  }

  const role: StaffRole =
    body.role && ['admin', 'scholar', 'qari', 'reviewer'].includes(body.role)
      ? body.role
      : 'qari';

  let passcodeHash: string | undefined;
  if (body.passcode && body.passcode.trim().length > 0) {
    if (body.passcode.trim().length < 6) {
      return c.json({ success: false, error: 'Passcode must be at least 6 characters.' }, 400);
    }
    passcodeHash = await hashPasscode(body.passcode.trim());
  }

  const db = new DbRepository(c.env.DB);
  const user = await db.upsertAdminUser({
    email,
    name: body.name,
    role,
    passcodeHash,
    qualification: body.qualification,
    linkedReciterId: body.linkedReciterId,
  });

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'upsert_staff_user',
    targetType: 'admin_user',
    targetId: user.email,
    details: { role },
  });

  return c.json({
    success: true,
    message: `User ${user.email} saved with role ${role}.`,
    user,
  });
});

// DELETE /api/v1/admin/users/:id (Admin only: deactivate user)
adminRouter.delete('/users/:id', requireRole('admin'), async (c) => {
  const authUser = c.get('authUser')!;
  const { id } = c.req.param();

  if (id === authUser.id || id.toLowerCase() === authUser.email.toLowerCase()) {
    return c.json({ success: false, error: 'Cannot deactivate your own account.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const deactivated = await db.deactivateAdminUser(id);
  if (!deactivated) {
    return c.json({ success: false, error: 'User not found.' }, 404);
  }

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'deactivate_staff_user',
    targetType: 'admin_user',
    targetId: id,
  });

  return c.json({ success: true, message: 'User deactivated and sessions revoked.' });
});

// POST /api/v1/admin/applications/:id/review (Admin only)
adminRouter.post('/applications/:id/review', requireRole('admin'), async (c) => {
  const authUser = c.get('authUser')!;
  const { id } = c.req.param();
  let body: {
    approve?: boolean;
    role?: StaffRole;
    passcode?: string;
    createReciter?: boolean;
  };
  try {
    body = await c.req.json();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const app = await db.getScholarApplicationById(id);
  if (!app) {
    return c.json({ success: false, error: 'Application not found.' }, 404);
  }

  if (!body.approve) {
    await db.updateScholarApplicationStatus(id, 'rejected', authUser.email);
    await db.logAudit({
      actorEmail: authUser.email,
      actorRole: authUser.role,
      action: 'reject_scholar_application',
      targetType: 'scholar_application',
      targetId: id,
    });
    return c.json({ success: true, message: 'Application rejected.' });
  }

  let linkedReciterId = 'default';
  if (body.createReciter) {
    const reciter = await db.upsertReciter({
      name: app.name,
      style: app.requestedRole === 'scholar' ? 'scholar' : 'teacher',
      qualification: app.qualification,
      bio: app.bio,
    });
    linkedReciterId = reciter.id;
  }

  const passcode = (body.passcode || '').trim();
  const passcodeHash = passcode.length >= 6 ? await hashPasscode(passcode) : undefined;
  const role: StaffRole = body.role || app.requestedRole;

  const newUser = await db.upsertAdminUser({
    email: app.email,
    name: app.name,
    role,
    passcodeHash,
    qualification: app.qualification,
    linkedReciterId,
  });

  await db.updateScholarApplicationStatus(id, 'approved', authUser.email);
  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'approve_scholar_application',
    targetType: 'scholar_application',
    targetId: id,
    details: { email: app.email, role, linkedReciterId },
  });

  return c.json({
    success: true,
    message: `Approved ${app.name} as ${role}.`,
    user: newUser,
  });
});
