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
    body.role && ['admin', 'scholar', 'qari', 'reviewer', 'teacher'].includes(body.role)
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

// GET /api/v1/admin/publications/pending (Pending public teacher lesson submissions)
adminRouter.get(
  '/publications/pending',
  requireRole('admin', 'scholar', 'reviewer'),
  async (c) => {
    const db = new DbRepository(c.env.DB);
    const publications = await db.listPendingLessonPublications();
    return c.json({
      success: true,
      count: publications.length,
      publications,
    });
  }
);

// POST /api/v1/admin/publications/:reciterId/:trackId/:lessonId/review
adminRouter.post(
  '/publications/:reciterId/:trackId/:lessonId/review',
  requireRole('admin', 'scholar', 'reviewer'),
  async (c) => {
    const authUser = c.get('authUser')!;
    const { reciterId, trackId, lessonId } = c.req.param();
    let body: { decision?: 'approved' | 'rejected' | 'suspended'; reviewNotes?: string };
    try {
      body = await c.req.json();
    } catch {
      return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
    }

    const decision = body.decision;
    if (!decision || !['approved', 'rejected', 'suspended'].includes(decision)) {
      return c.json(
        { success: false, error: 'Decision must be approved, rejected, or suspended.' },
        400
      );
    }

    const db = new DbRepository(c.env.DB);
    const updated = await db.reviewLessonPublication({
      reciterId,
      trackId,
      lessonId,
      decision,
      reviewedBy: authUser.email,
      reviewNotes: body.reviewNotes,
    });

    if (!updated) {
      return c.json({ success: false, error: 'Lesson submission not found.' }, 404);
    }

    await db.logAudit({
      actorEmail: authUser.email,
      actorRole: authUser.role,
      action: `publication_${decision}`,
      targetType: 'reciter_lesson_publication',
      targetId: updated.id,
      details: { reviewNotes: body.reviewNotes },
    });

    return c.json({
      success: true,
      message: `Lesson submission marked as ${decision}.`,
      publication: updated,
    });
  }
);

// POST /api/v1/admin/reciters/:reciterId/suspend
adminRouter.post('/reciters/:reciterId/suspend', requireRole('admin'), async (c) => {
  const authUser = c.get('authUser')!;
  const { reciterId } = c.req.param();
  if (reciterId === 'default') {
    return c.json({ success: false, error: 'Default reciter cannot be suspended.' }, 400);
  }

  let body: { reason?: string } = {};
  try {
    body = await c.req.json();
  } catch {
    // optional body
  }

  const db = new DbRepository(c.env.DB);
  const ok = await db.suspendReciter(reciterId, authUser.email, body.reason);
  if (!ok) {
    return c.json({ success: false, error: 'Reciter not found.' }, 404);
  }

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'suspend_reciter',
    targetType: 'reciter',
    targetId: reciterId,
    details: { reason: body.reason },
  });

  return c.json({ success: true, message: `Reciter ${reciterId} suspended.` });
});

// GET /api/v1/admin/reports
adminRouter.get('/reports', requireRole('admin', 'scholar', 'reviewer'), async (c) => {
  const db = new DbRepository(c.env.DB);
  const reports = await db.listContentReports(c.req.query('status'));
  return c.json({
    success: true,
    count: reports.length,
    reports,
  });
});

// PATCH /api/v1/admin/reports/:id
adminRouter.patch('/reports/:id', requireRole('admin', 'scholar', 'reviewer'), async (c) => {
  const authUser = c.get('authUser')!;
  const { id } = c.req.param();
  let body: { status?: 'dismissed' | 'action_taken'; suspendReciter?: boolean };
  try {
    body = await c.req.json();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  const status = body.status;
  if (!status || !['dismissed', 'action_taken'].includes(status)) {
    return c.json({ success: false, error: 'Status must be dismissed or action_taken.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const resolved = await db.resolveContentReport(id, status, authUser.email);
  if (!resolved) {
    return c.json({ success: false, error: 'Report not found.' }, 404);
  }

  if (status === 'action_taken' && body.suspendReciter && resolved.reciterId !== 'default') {
    await db.suspendReciter(resolved.reciterId, authUser.email, `Report ${id}: ${resolved.reason}`);
  }

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: `report_${status}`,
    targetType: 'content_report',
    targetId: id,
  });

  return c.json({ success: true, report: resolved });
});
