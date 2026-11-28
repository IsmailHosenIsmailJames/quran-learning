import { Hono } from 'hono';
import { getBuiltinLessonSpec } from '../data/builtinCurriculum';
import { DbRepository } from '../db/queries';
import { requireRole } from '../middleware/auth';
import { AppVariables, Env } from '../types';

export const teacherRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

const PRIVATE_TEACHER_QUOTA_BYTES = 75 * 1024 * 1024;
const VERIFIED_TEACHER_QUOTA_BYTES = 200 * 1024 * 1024;

// GET /api/v1/teacher/me
teacherRouter.get('/me', requireRole('teacher', 'qari', 'scholar', 'admin'), async (c) => {
  const authUser = c.get('authUser')!;
  const db = new DbRepository(c.env.DB);
  const reciterId = authUser.linkedReciterId || 'default';
  const reciter = await db.getReciterById(reciterId);

  if (!reciter) {
    return c.json({ success: false, error: 'Linked teacher profile not found.' }, 404);
  }

  const [lessons, storageBytesUsed] = await Promise.all([
    db.getReciterRecordedLessons(reciter.id, false),
    db.getReciterStorageBytes(reciter.id),
  ]);

  const storageQuotaBytes =
    reciter.visibility === 'public_verified'
      ? VERIFIED_TEACHER_QUOTA_BYTES
      : PRIVATE_TEACHER_QUOTA_BYTES;

  return c.json({
    success: true,
    user: authUser,
    reciter: {
      ...reciter,
      storageBytesUsed,
      recordedLessons: lessons,
    },
    storageQuotaBytes,
    lessons,
  });
});

// PUT /api/v1/teacher/profile
teacherRouter.put('/profile', requireRole('teacher', 'qari', 'scholar', 'admin'), async (c) => {
  const authUser = c.get('authUser')!;
  const reciterId = authUser.linkedReciterId;
  if (!reciterId) {
    return c.json({ success: false, error: 'No reciter profile linked to this account.' }, 400);
  }

  let body: {
    name?: string;
    nameEn?: string;
    title?: string;
    style?: string;
    qiraat?: string;
    bio?: string;
    qualification?: string;
    language?: string;
    country?: string;
    gender?: string;
    avatarUrl?: string;
  };
  try {
    body = await c.req.json();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  if (body.name !== undefined && body.name.trim().length < 2) {
    return c.json({ success: false, error: 'Display name must be at least 2 characters.' }, 400);
  }

  const normalizedPatch = {
    ...body,
    ...(body.name !== undefined && body.nameEn === undefined
      ? { nameEn: body.name.trim() }
      : {}),
  };

  const db = new DbRepository(c.env.DB);
  const updated = await db.updateReciterProfile(reciterId, normalizedPatch);
  if (!updated) {
    return c.json({ success: false, error: 'Teacher profile not found.' }, 404);
  }

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'update_teacher_profile',
    targetType: 'reciter',
    targetId: reciterId,
  });

  return c.json({
    success: true,
    reciter: updated,
  });
});

// POST /api/v1/teacher/rotate-join-code
teacherRouter.post(
  '/rotate-join-code',
  requireRole('teacher', 'qari', 'scholar', 'admin'),
  async (c) => {
    const authUser = c.get('authUser')!;
    const reciterId = authUser.linkedReciterId;
    if (!reciterId || reciterId === 'default') {
      return c.json(
        { success: false, error: 'Default official profile does not use a private join code.' },
        400
      );
    }

    const db = new DbRepository(c.env.DB);
    const nextCode = await db.rotateReciterJoinCode(reciterId);
    if (!nextCode) {
      return c.json({ success: false, error: 'Teacher profile not found.' }, 404);
    }

    await db.logAudit({
      actorEmail: authUser.email,
      actorRole: authUser.role,
      action: 'rotate_join_code',
      targetType: 'reciter',
      targetId: reciterId,
    });

    return c.json({
      success: true,
      joinCode: nextCode,
    });
  }
);

// POST /api/v1/teacher/lessons/:trackId/:lessonId/submit-public
teacherRouter.post(
  '/lessons/:trackId/:lessonId/submit-public',
  requireRole('teacher', 'qari', 'scholar', 'admin'),
  async (c) => {
    const authUser = c.get('authUser')!;
    const { trackId, lessonId } = c.req.param();
    const reciterId = authUser.linkedReciterId;

    if (!reciterId || reciterId === 'default') {
      return c.json(
        { success: false, error: 'Official default recordings are already public.' },
        400
      );
    }

    const spec = getBuiltinLessonSpec(trackId, lessonId);
    if (!spec) {
      return c.json(
        {
          success: false,
          error: 'Only built-in Noorani and Nadiatul Qaida lessons can be submitted for public listing.',
        },
        400
      );
    }

    const db = new DbRepository(c.env.DB);
    const reciter = await db.getReciterById(reciterId);
    if (!reciter || !reciter.isActive) {
      return c.json({ success: false, error: 'Teacher profile not found.' }, 404);
    }
    if (reciter.visibility === 'suspended') {
      return c.json({ success: false, error: 'Suspended accounts cannot submit public lessons.' }, 403);
    }

    const publishedIds = new Set(await db.getLessonPublishedItemIds(reciterId, trackId, lessonId));
    const missingItemIds = spec.itemIds.filter((id) => !publishedIds.has(id));

    if (missingItemIds.length > 0) {
      return c.json(
        {
          success: false,
          error: `Complete all ${spec.totalItems} items in this lesson before submitting (${missingItemIds.length} remaining).`,
          uploadedCount: spec.totalItems - missingItemIds.length,
          requiredCount: spec.totalItems,
          missingCount: missingItemIds.length,
          missingItemIds: missingItemIds.slice(0, 15),
        },
        400
      );
    }

    const publication = await db.submitLessonPublication({
      reciterId,
      trackId,
      lessonId,
      itemCount: spec.totalItems,
      requiredItemCount: spec.totalItems,
    });

    await db.logAudit({
      actorEmail: authUser.email,
      actorRole: authUser.role,
      action: 'submit_lesson_public',
      targetType: 'reciter_lesson_publication',
      targetId: publication.id,
    });

    return c.json({
      success: true,
      message: 'Lesson submitted for Scholar verification!',
      publication,
    });
  }
);
