import { Context, Hono } from 'hono';
import { getBuiltinLessonSpec, isBuiltinCurriculumItem } from '../data/builtinCurriculum';
import { DbRepository } from '../db/queries';
import { requireRole } from '../middleware/auth';
import { AppVariables, Env } from '../types';

export const audioRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

const PRIVATE_TEACHER_QUOTA_BYTES = 75 * 1024 * 1024;
const VERIFIED_TEACHER_QUOTA_BYTES = 200 * 1024 * 1024;

const ALLOWED_EXTENSIONS: Record<string, string> = {
  'audio/mp4': 'm4a',
  'audio/m4a': 'm4a',
  'audio/x-m4a': 'm4a',
  'audio/aac': 'aac',
  'audio/mpeg': 'mp3',
  'audio/mp3': 'mp3',
  'audio/wav': 'wav',
  'audio/x-wav': 'wav',
  'audio/ogg': 'ogg',
  'audio/webm': 'webm',
};

function resolveExtension(contentType: string): string | null {
  const base = contentType.split(';')[0].trim().toLowerCase();
  return ALLOWED_EXTENSIONS[base] || null;
}

// GET /api/v1/audio/pending (Scholar / Admin QA review queue)
audioRouter.get('/pending', requireRole('admin', 'scholar', 'reviewer'), async (c) => {
  const db = new DbRepository(c.env.DB);
  const items = await db.listPendingAudio();
  return c.json({
    success: true,
    count: items.length,
    items,
  });
});

// PUT /api/v1/audio/upload
audioRouter.put('/upload', requireRole('admin', 'scholar', 'qari', 'teacher'), async (c) => {
  const authUser = c.get('authUser')!;
  const trackId = (c.req.header('x-track-id') || c.req.query('trackId') || '').trim();
  const lessonId = (c.req.header('x-lesson-id') || c.req.query('lessonId') || '').trim();
  const itemId = (c.req.header('x-item-id') || c.req.query('itemId') || '').trim();
  const requestedReciterId = (c.req.header('x-reciter-id') || c.req.query('reciterId') || '').trim();
  const isTeacherRole = authUser.role === 'teacher';
  const isScopedQari =
    authUser.role === 'qari' &&
    Boolean(authUser.linkedReciterId && authUser.linkedReciterId !== 'default');

  if (isTeacherRole || isScopedQari) {
    if (!authUser.linkedReciterId) {
      return c.json({ success: false, error: 'Teacher reciter profile is not linked.' }, 403);
    }
    if (requestedReciterId && requestedReciterId !== authUser.linkedReciterId) {
      return c.json(
        { success: false, error: 'You can only upload audio for your own teacher profile.' },
        403
      );
    }
  }

  const reciterId =
    isTeacherRole || isScopedQari
      ? authUser.linkedReciterId!
      : requestedReciterId || authUser.linkedReciterId || 'default';
  const durationMs = parseInt(
    c.req.header('x-duration-ms') || c.req.query('durationMs') || '0',
    10
  ) || 0;
  const submitForReview =
    !isTeacherRole && (c.req.header('x-submit-review') || '').toLowerCase() === 'true';

  if (!trackId || !lessonId || !itemId) {
    return c.json(
      {
        success: false,
        error: 'Missing required parameters: trackId, lessonId, and itemId are mandatory.',
      },
      400
    );
  }

  if (isTeacherRole && !isBuiltinCurriculumItem(trackId, lessonId, itemId)) {
    return c.json(
      {
        success: false,
        error: 'Teachers can only record audio for built-in Noorani and Nadiatul curriculum items.',
      },
      403
    );
  }

  const rawContentType = (
    c.req.header('x-content-type') ||
    c.req.header('content-type') ||
    'audio/mp4'
  ).trim();
  const ext = resolveExtension(rawContentType);
  if (!ext) {
    return c.json(
      {
        success: false,
        error: `Unsupported audio content-type: "${rawContentType}". Allowed: m4a, mp3, wav, ogg, aac, webm.`,
      },
      415
    );
  }

  const isLongClip = itemId === '__lesson_intro__' || lessonId.includes('l13') || lessonId.includes('l14') || lessonId.includes('l17') || lessonId.includes('l18') || lessonId.includes('l05');
  const maxBytes = (isLongClip ? 10 : 5) * 1024 * 1024;
  const declaredLen = parseInt(c.req.header('content-length') || '0', 10);
  if (declaredLen > maxBytes) {
    return c.json(
      {
        success: false,
        error: `Audio file exceeds maximum size limit (${isLongClip ? '10MB' : '5MB'}).`,
      },
      413
    );
  }

  const arrayBuffer = await c.req.arrayBuffer();
  if (!arrayBuffer || arrayBuffer.byteLength === 0) {
    return c.json({ success: false, error: 'No audio body payload provided.' }, 400);
  }
  if (arrayBuffer.byteLength > maxBytes) {
    return c.json(
      {
        success: false,
        error: `Audio file exceeds maximum size limit (${isLongClip ? '10MB' : '5MB'}).`,
      },
      413
    );
  }

  const db = new DbRepository(c.env.DB);
  const existingReciter = await db.getReciterById(reciterId);
  if ((isTeacherRole || isScopedQari) && !existingReciter) {
    return c.json({ success: false, error: 'Linked reciter profile not found.' }, 403);
  }
  if (existingReciter?.visibility === 'suspended') {
    return c.json({ success: false, error: 'Suspended accounts cannot upload audio.' }, 403);
  }
  const effectiveReciterId = existingReciter ? reciterId : 'default';

  const existing = await db.getAudioEntry(trackId, lessonId, itemId, effectiveReciterId);
  if (isTeacherRole) {
    const usedBytes = await db.getReciterStorageBytes(effectiveReciterId);
    const quota =
      existingReciter?.visibility === 'public_verified'
        ? VERIFIED_TEACHER_QUOTA_BYTES
        : PRIVATE_TEACHER_QUOTA_BYTES;
    const deltaBytes = arrayBuffer.byteLength - (existing?.fileBytes ?? 0);
    if (usedBytes + deltaBytes > quota) {
      return c.json(
        {
          success: false,
          error: `Teacher storage quota exceeded (${Math.round(quota / (1024 * 1024))} MB max).`,
        },
        413
      );
    }
  }
  const nextVersion = (existing?.version ?? 0) + 1;
  const storageKey = `tracks/${trackId}/lessons/${lessonId}/${itemId}_${effectiveReciterId}_v${nextVersion}.${ext}`;

  const cleanContentType = rawContentType.split(';')[0].trim();
  const r2Object = await c.env.AUDIO_BUCKET.put(storageKey, arrayBuffer, {
    httpMetadata: {
      contentType: cleanContentType,
      cacheControl: 'public, max-age=31536000, immutable',
    },
    customMetadata: {
      trackId,
      lessonId,
      itemId,
      reciterId: effectiveReciterId,
      uploadedBy: authUser.email,
      version: String(nextVersion),
    },
  });

  // Remove old versioned R2 object if one existed
  if (
    existing?.storageKey &&
    existing.storageKey !== storageKey &&
    /_v\d+\./.test(existing.storageKey)
  ) {
    try {
      await c.env.AUDIO_BUCKET.delete(existing.storageKey);
    } catch (e) {
      console.warn('Old R2 version cleanup warning:', e);
    }
  }

  const fileBytes = r2Object?.size || arrayBuffer.byteLength;
  const cdnBase = c.env.CDN_BASE_URL.replace(/\/+$/, '');
  const publicUrl = `${cdnBase}/${storageKey}`;
  const status = submitForReview ? 'pending_review' : 'published';

  const entry = await db.upsertAudioEntry({
    trackId,
    lessonId,
    itemId,
    reciterId: effectiveReciterId,
    storageKey,
    url: publicUrl,
    version: nextVersion,
    durationMs,
    fileBytes,
    contentType: cleanContentType,
    status,
    uploadedBy: authUser.email,
  });

  if (itemId === '__lesson_intro__' && status === 'published') {
    await db.updateLessonIntroAudio(trackId, lessonId, publicUrl, storageKey);
  }

  if (isTeacherRole && status === 'published') {
    await db.markPublicationNeedsRecheck(effectiveReciterId, trackId, lessonId);
  }

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'upload_audio',
    targetType: 'audio_entry',
    targetId: entry.id,
    details: { version: nextVersion, status, fileBytes },
  });

  return c.json(
    {
      success: true,
      message:
        status === 'pending_review'
          ? 'Audio uploaded and queued for Scholar review.'
          : 'Audio recorded and published successfully.',
      entry,
    },
    201
  );
});

// PATCH /api/v1/audio/:trackId/:lessonId/:itemId/status (Scholar/Admin QA approve/reject)
audioRouter.patch(
  '/:trackId/:lessonId/:itemId/status',
  requireRole('admin', 'scholar', 'reviewer'),
  async (c) => {
    const authUser = c.get('authUser')!;
    const { trackId, lessonId, itemId } = c.req.param();

    let body: {
      reciterId?: string;
      status?: 'published' | 'rejected' | 'archived';
      reviewNotes?: string;
    };
    try {
      body = await c.req.json();
    } catch {
      return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
    }

    const status = body.status;
    if (!status || !['published', 'rejected', 'archived'].includes(status)) {
      return c.json(
        { success: false, error: 'Status must be published, rejected, or archived.' },
        400
      );
    }

    const reciterId = (body.reciterId || 'default').trim();
    const db = new DbRepository(c.env.DB);
    const updated = await db.updateAudioStatus(
      trackId,
      lessonId,
      itemId,
      reciterId,
      status,
      authUser.email,
      body.reviewNotes
    );

    if (!updated) {
      return c.json({ success: false, error: 'Audio entry not found.' }, 404);
    }

    if (itemId === '__lesson_intro__' && status === 'published') {
      await db.updateLessonIntroAudio(trackId, lessonId, updated.url, updated.storageKey);
    }

    await db.logAudit({
      actorEmail: authUser.email,
      actorRole: authUser.role,
      action: `audio_${status}`,
      targetType: 'audio_entry',
      targetId: updated.id,
      details: { reviewNotes: body.reviewNotes },
    });

    return c.json({
      success: true,
      message: `Audio status updated to ${status}.`,
      entry: updated,
    });
  }
);

// DELETE /api/v1/audio/:trackId/:lessonId/:itemId
audioRouter.delete('/:trackId/:lessonId/:itemId', requireRole('admin', 'scholar', 'qari', 'teacher'), async (c) => {
  const authUser = c.get('authUser')!;
  const { trackId, lessonId, itemId } = c.req.param();
  const isTeacherRole = authUser.role === 'teacher';
  const requestedReciterId = (c.req.query('reciterId') || '').trim();
  const reciterId = isTeacherRole
    ? authUser.linkedReciterId || 'default'
    : requestedReciterId || 'default';

  if (isTeacherRole && requestedReciterId && requestedReciterId !== authUser.linkedReciterId) {
    return c.json({ success: false, error: 'Teachers can only delete their own recordings.' }, 403);
  }

  const db = new DbRepository(c.env.DB);
  const existing = await db.getAudioEntry(trackId, lessonId, itemId, reciterId);
  if (!existing) {
    return c.json({ success: false, error: 'Audio entry not found.' }, 404);
  }

  if (
    (authUser.role === 'qari' || authUser.role === 'teacher') &&
    existing.uploadedBy?.toLowerCase() !== authUser.email.toLowerCase() &&
    existing.reciterId !== authUser.linkedReciterId
  ) {
    return c.json(
      { success: false, error: 'Teachers can only delete their own recordings.' },
      403
    );
  }

  try {
    await c.env.AUDIO_BUCKET.delete(existing.storageKey);
  } catch (e) {
    console.warn('R2 delete warning:', e);
  }

  await db.deleteAudioEntry(trackId, lessonId, itemId, reciterId);
  if (isTeacherRole) {
    const spec = getBuiltinLessonSpec(trackId, lessonId);
    if (spec) {
      await db.handleTeacherAudioDeleted(reciterId, trackId, lessonId, spec.totalItems);
    }
  }
  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'delete_audio',
    targetType: 'audio_entry',
    targetId: existing.id,
  });

  return c.json({ success: true, message: 'Audio deleted successfully.' });
});

async function handleStream(
  c: Context<{ Bindings: Env; Variables: AppVariables }>,
  headOnly: boolean
): Promise<Response> {
  const key = c.req.param('key');
  if (!key) {
    return c.text('Audio key is required', 400);
  }
  const rangeHeader = c.req.header('range');

  if (headOnly) {
    const headObj = await c.env.AUDIO_BUCKET.head(key);
    if (!headObj) {
      return c.text('Audio object not found', 404);
    }
    const headers = new Headers();
    headObj.writeHttpMetadata(headers);
    headers.set('etag', headObj.httpEtag);
    headers.set('accept-ranges', 'bytes');
    headers.set('content-length', headObj.size.toString());
    headers.set('cache-control', 'public, max-age=31536000, immutable');
    return new Response(null, { status: 200, headers });
  }

  const r2Object = rangeHeader
    ? await c.env.AUDIO_BUCKET.get(key, { range: c.req.raw.headers })
    : await c.env.AUDIO_BUCKET.get(key);

  if (!r2Object) {
    return c.text('Audio object not found', 404);
  }

  const headers = new Headers();
  r2Object.writeHttpMetadata(headers);
  headers.set('etag', r2Object.httpEtag);
  headers.set('accept-ranges', 'bytes');
  headers.set('cache-control', 'public, max-age=31536000, immutable');

  if ('range' in r2Object && r2Object.range) {
    const range = r2Object.range as { offset: number; length: number };
    const end = range.offset + range.length - 1;
    headers.set('content-range', `bytes ${range.offset}-${end}/${r2Object.size}`);
    headers.set('content-length', range.length.toString());
    return new Response('body' in r2Object ? (r2Object.body as BodyInit) : null, {
      status: 206,
      headers,
    });
  }

  headers.set('content-length', r2Object.size.toString());
  return new Response('body' in r2Object ? (r2Object.body as BodyInit) : null, {
    status: 200,
    headers,
  });
}

// HEAD & GET /api/v1/audio/stream/*
audioRouter.on('HEAD', '/stream/:key{.+}', (c) => handleStream(c, true));
audioRouter.get('/stream/:key{.+}', (c) => handleStream(c, false));
