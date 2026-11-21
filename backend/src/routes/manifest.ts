import { Hono } from 'hono';
import { DbRepository } from '../db/queries';
import { optionalAuth } from '../middleware/auth';
import { AppVariables, Env } from '../types';

export const manifestRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

// GET /api/v1/manifest/:trackId/summary
// MUST be registered before /:trackId/:lessonId so "summary" is not treated as :lessonId
manifestRouter.get('/:trackId/summary', async (c) => {
  const { trackId } = c.req.param();
  const reciterId = c.req.query('reciterId') || 'default';

  const db = new DbRepository(c.env.DB);
  const summary = await db.getTrackManifestSummary(trackId, reciterId);

  return c.json(
    {
      success: true,
      trackId,
      reciterId,
      lessons: summary,
    },
    200,
    {
      'Cache-Control': 'public, max-age=30, stale-while-revalidate=120',
    }
  );
});

// GET /api/v1/manifest/:trackId/:lessonId
manifestRouter.get('/:trackId/:lessonId', optionalAuth, async (c) => {
  const { trackId, lessonId } = c.req.param();
  const reciterId = c.req.query('reciterId') || 'default';
  const authUser = c.get('authUser');
  const includePending = Boolean(authUser && c.req.query('includePending') === 'true');

  const db = new DbRepository(c.env.DB);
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
      'Cache-Control': includePending
        ? 'private, no-cache'
        : 'public, max-age=60, stale-while-revalidate=300',
    }
  );
});

// GET /api/v1/manifest/:trackId/:lessonId/:itemId
manifestRouter.get('/:trackId/:lessonId/:itemId', async (c) => {
  const { trackId, lessonId, itemId } = c.req.param();
  const reciterId = c.req.query('reciterId') || 'default';

  const db = new DbRepository(c.env.DB);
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
