import { Hono } from 'hono';
import { DbRepository } from '../db/queries';
import { optionalAuth } from '../middleware/auth';
import { AppVariables, Env } from '../types';

export const manifestRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

async function canAccessReciterLesson(opts: {
  db: DbRepository;
  reciterId: string;
  trackId: string;
  lessonId?: string;
  joinCode?: string;
  authUser?: { role: string; linkedReciterId?: string };
}): Promise<{ allowed: boolean; isPrivateScope: boolean; statusCode?: 403 | 404; reason?: string }> {
  if (opts.reciterId === 'default') {
    return { allowed: true, isPrivateScope: false };
  }

  const reciter = await opts.db.getReciterById(opts.reciterId);
  if (!reciter || !reciter.isActive || reciter.visibility === 'suspended') {
    return { allowed: false, isPrivateScope: true, statusCode: 404, reason: 'Teacher audio not found.' };
  }

  const isStaffOrOwner = Boolean(
    opts.authUser &&
      (['admin', 'scholar', 'reviewer'].includes(opts.authUser.role) ||
        opts.authUser.linkedReciterId === opts.reciterId)
  );
  if (isStaffOrOwner) {
    return { allowed: true, isPrivateScope: true };
  }

  const cleanJoinCode = (opts.joinCode || '').trim().toUpperCase();
  if (cleanJoinCode && reciter.joinCode && reciter.joinCode.toUpperCase() === cleanJoinCode) {
    return { allowed: true, isPrivateScope: true };
  }

  if (reciter.visibility === 'public_verified') {
    if (!opts.lessonId) {
      return { allowed: true, isPrivateScope: false };
    }
    const approved = await opts.db.isLessonApprovedForPublic(
      opts.reciterId,
      opts.trackId,
      opts.lessonId
    );
    if (approved) {
      return { allowed: true, isPrivateScope: false };
    }
  }

  return {
    allowed: false,
    isPrivateScope: true,
    statusCode: 403,
    reason: 'This teacher lesson is private. Join with the teacher code to listen.',
  };
}

// GET /api/v1/manifest/:trackId/summary
// MUST be registered before /:trackId/:lessonId so "summary" is not treated as :lessonId
manifestRouter.get('/:trackId/summary', optionalAuth, async (c) => {
  const { trackId } = c.req.param();
  const reciterId = c.req.query('reciterId') || 'default';
  const joinCode = c.req.query('joinCode') || c.req.header('x-join-code');
  const authUser = c.get('authUser');

  const db = new DbRepository(c.env.DB);
  const access = await canAccessReciterLesson({
    db,
    reciterId,
    trackId,
    joinCode,
    authUser,
  });
  if (!access.allowed) {
    return c.json({ success: false, error: access.reason }, access.statusCode || 403);
  }

  let summary = await db.getTrackManifestSummary(trackId, reciterId);
  if (!access.isPrivateScope && reciterId !== 'default') {
    const approvedIds = new Set(await db.getApprovedLessonIdsForReciter(reciterId, trackId));
    summary = Object.fromEntries(
      Object.entries(summary).filter(([lessonId]) => approvedIds.has(lessonId))
    );
  }

  return c.json(
    {
      success: true,
      trackId,
      reciterId,
      lessons: summary,
    },
    200,
    {
      'Cache-Control': access.isPrivateScope
        ? 'private, max-age=30'
        : 'public, max-age=30, stale-while-revalidate=120',
    }
  );
});

// GET /api/v1/manifest/:trackId/:lessonId
manifestRouter.get('/:trackId/:lessonId', optionalAuth, async (c) => {
  const { trackId, lessonId } = c.req.param();
  const reciterId = c.req.query('reciterId') || 'default';
  const joinCode = c.req.query('joinCode') || c.req.header('x-join-code');
  const authUser = c.get('authUser');
  const includePending = Boolean(authUser && c.req.query('includePending') === 'true');

  const db = new DbRepository(c.env.DB);
  const access = await canAccessReciterLesson({
    db,
    reciterId,
    trackId,
    lessonId,
    joinCode,
    authUser,
  });
  if (!access.allowed) {
    return c.json({ success: false, error: access.reason }, access.statusCode || 403);
  }

  const fullManifest = await db.getManifestForLesson(
    trackId,
    lessonId,
    reciterId,
    includePending
  );

  const introAudio = fullManifest['__lesson_intro__'] || null;
  const entries = { ...fullManifest };
  delete entries['__lesson_intro__'];

  const keys = Object.keys(entries).sort();
  const signature = [
    ...keys.map((k) => `${k}:${entries[k].version}:${entries[k].status}:${entries[k].updatedAt}`),
    introAudio ? `intro:${introAudio.version}:${introAudio.updatedAt}` : '',
  ].join('|');
  const etag = `W/"${keys.length}-${hashString(signature)}"`;

  const ifNoneMatch = c.req.header('if-none-match');
  if (ifNoneMatch === etag) {
    return c.body(null, 304);
  }

  return c.json(
    {
      success: true,
      trackId,
      lessonId,
      reciterId,
      totalItems: keys.length,
      introAudio,
      entries,
    },
    200,
    {
      ETag: etag,
      'Cache-Control':
        includePending || access.isPrivateScope
          ? 'private, no-cache'
          : 'public, max-age=60, stale-while-revalidate=300',
    }
  );
});

// GET /api/v1/manifest/:trackId/:lessonId/:itemId
manifestRouter.get('/:trackId/:lessonId/:itemId', optionalAuth, async (c) => {
  const { trackId, lessonId, itemId } = c.req.param();
  const reciterId = c.req.query('reciterId') || 'default';
  const joinCode = c.req.query('joinCode') || c.req.header('x-join-code');
  const authUser = c.get('authUser');

  const db = new DbRepository(c.env.DB);
  const access = await canAccessReciterLesson({
    db,
    reciterId,
    trackId,
    lessonId,
    joinCode,
    authUser,
  });
  if (!access.allowed) {
    return c.json({ success: false, error: access.reason }, access.statusCode || 403);
  }

  const entry = await db.getAudioEntry(trackId, lessonId, itemId, reciterId);

  if (!entry) {
    return c.json(
      {
        success: false,
        error: 'Audio entry not found',
      },
      404
    );
  }

  return c.json({
    success: true,
    entry,
  });
});

function hashString(str: string): string {
  let hash = 0;
  for (let i = 0; i < str.length; i++) {
    hash = (hash << 5) - hash + str.charCodeAt(i);
    hash |= 0;
  }
  return Math.abs(hash).toString(36);
}
