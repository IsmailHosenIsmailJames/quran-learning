import { Hono } from 'hono';
import { Env } from '../types';
import { DbRepository } from '../db/queries';

export const audioRouter = new Hono<{ Bindings: Env }>();

// PUT /api/v1/audio/upload
// Direct streaming upload to R2 and auto-registration into D1
audioRouter.put('/upload', async (c) => {
  const trackId = c.req.header('x-track-id') || c.req.query('trackId');
  const lessonId = c.req.header('x-lesson-id') || c.req.query('lessonId');
  const itemId = c.req.header('x-item-id') || c.req.query('itemId');
  const reciterId = c.req.header('x-reciter-id') || c.req.query('reciterId') || 'default';
  const uploadedBy = c.req.header('x-uploaded-by') || c.req.query('uploadedBy') || 'anonymous_qari';
  const durationMsStr = c.req.header('x-duration-ms') || c.req.query('durationMs') || '0';
  const durationMs = parseInt(durationMsStr, 10) || 0;

  if (!trackId || !lessonId || !itemId) {
    return c.json(
      {
        success: false,
        error: 'Missing required parameters: trackId, lessonId, and itemId are mandatory.',
      },
      400
    );
  }

  const db = new DbRepository(c.env.DB);

  // Verify admin / qari authorization
  const isAuthorized = await db.isAdmin(uploadedBy);
  if (!isAuthorized) {
    return c.json(
      {
        success: false,
        error: `User "${uploadedBy}" is not authorized as a Qari or Admin.`,
      },
      403
    );
  }

  const contentType = c.req.header('content-type') || 'audio/mp4';
  const ext = contentType.includes('mpeg') ? 'mp3' : 'm4a';
  const storageKey = `tracks/${trackId}/lessons/${lessonId}/${itemId}_${reciterId}.${ext}`;

  if (!c.req.raw.body) {
    return c.json(
      {
        success: false,
        error: 'No audio body payload provided.',
      },
      400
    );
  }

  // Stream directly into Cloudflare R2 bucket
  const r2Object = await c.env.AUDIO_BUCKET.put(storageKey, c.req.raw.body, {
    httpMetadata: {
      contentType,
      cacheControl: 'public, max-age=31536000, immutable',
    },
    customMetadata: {
      trackId,
      lessonId,
      itemId,
      reciterId,
      uploadedBy,
    },
  });

  const fileBytes = r2Object?.size || 0;
  const cdnBase = c.env.CDN_BASE_URL.replace(/\/+$/, '');
  const publicUrl = `${cdnBase}/${storageKey}`;

  // Upsert record into D1 database
  const entry = await db.upsertAudioEntry({
    trackId,
    lessonId,
    itemId,
    reciterId,
    storageKey,
    url: publicUrl,
    durationMs,
    fileBytes,
    status: 'published',
    uploadedBy,
  });

  return c.json(
    {
      success: true,
      message: 'Audio recorded and published successfully.',
      entry,
    },
    201
  );
});

// GET /api/v1/audio/stream/*
// Edge streaming proxy with full HTTP 206 Range support for just_audio
audioRouter.get('/stream/:key{.+}', async (c) => {
  const key = c.req.param('key');
  const rangeHeader = c.req.header('range');

  let r2Object: R2ObjectBody | R2Object | null = null;

  if (rangeHeader) {
    r2Object = await c.env.AUDIO_BUCKET.get(key, {
      range: c.req.raw.headers,
    });
  } else {
    r2Object = await c.env.AUDIO_BUCKET.get(key);
  }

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
    return new Response('body' in r2Object ? (r2Object.body as any) : null, {
      status: 206,
      headers,
    });
  }

  headers.set('content-length', r2Object.size.toString());
  return new Response('body' in r2Object ? (r2Object.body as any) : null, {
    status: 200,
    headers,
  });
});
