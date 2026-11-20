import { Hono } from 'hono';
import { Env } from '../types';
import { DbRepository } from '../db/queries';

export const manifestRouter = new Hono<{ Bindings: Env }>();

// GET /api/v1/manifest/:trackId/:lessonId
manifestRouter.get('/:trackId/:lessonId', async (c) => {
  const { trackId, lessonId } = c.req.param();
  const reciterId = c.req.query('reciterId') || 'default';

  const db = new DbRepository(c.env.DB);
  const manifest = await db.getManifestForLesson(trackId, lessonId, reciterId);

  // Generate ETag based on item versions and count
  const keys = Object.keys(manifest).sort();
  const signature = keys.map((k) => `${k}:${manifest[k].version}:${manifest[k].updatedAt}`).join('|');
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
      entries: manifest,
    },
    200,
    {
      'ETag': etag,
      'Cache-Control': 'public, max-age=60, stale-while-revalidate=300',
    }
  );
});

// GET /api/v1/manifest/:trackId/:lessonId/:itemId
manifestRouter.get('/:trackId/:lessonId/:itemId', async (c) => {
  const { lessonId, itemId } = c.req.param();
  const reciterId = c.req.query('reciterId') || 'default';

  const db = new DbRepository(c.env.DB);
  const entry = await db.getAudioEntry(lessonId, itemId, reciterId);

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
