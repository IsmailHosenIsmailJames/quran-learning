import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { logger } from 'hono/logger';
import { AppVariables, Env } from './types';
import { authRouter } from './routes/auth';
import { manifestRouter } from './routes/manifest';
import { audioRouter } from './routes/audio';
import { recitersRouter } from './routes/reciters';
import { adminRouter } from './routes/admin';
import { curriculumRouter } from './routes/curriculum';
import { progressRouter } from './routes/progress';
import { studioRouter } from './routes/studio';
import { teacherRouter } from './routes/teacher';
import { buildStatusPayload, renderLandingHtml } from './routes/landing';
import { DbRepository } from './db/queries';
import { decodeAppIconBytes } from './data/appIcon';

const app = new Hono<{ Bindings: Env; Variables: AppVariables }>();

// Global Middlewares
app.use('*', logger());
app.use(
  '*',
  cors({
    origin: '*',
    allowMethods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowHeaders: [
      'Content-Type',
      'Authorization',
      'Range',
      'If-None-Match',
      'x-track-id',
      'x-lesson-id',
      'x-item-id',
      'x-reciter-id',
      'x-uploaded-by',
      'x-duration-ms',
      'x-requester-email',
      'x-user-email',
      'x-submit-review',
      'x-content-type',
      'x-join-code',
      'X-Learner-Key',
    ],
    exposeHeaders: ['Content-Range', 'Accept-Ranges', 'ETag', 'Content-Length'],
    maxAge: 86400,
  })
);

// Auto-migrate D1 schema once per isolate cold start
app.use('/api/*', async (c, next) => {
  if (c.env?.DB) {
    await DbRepository.ensureSchemaOnce(c.env.DB);
  }
  await next();
});
app.use('/studio*', async (c, next) => {
  if (c.env?.DB) {
    await DbRepository.ensureSchemaOnce(c.env.DB);
  }
  await next();
});

// Healthcheck & Service Info
app.get('/api/v1/status', (c) => c.json(buildStatusPayload(c.env)));

app.get('/', (c) => {
  const accept = c.req.header('accept') || '';
  if (
    c.req.query('format') === 'json' ||
    (accept.includes('application/json') && !accept.includes('text/html'))
  ) {
    return c.json(buildStatusPayload(c.env));
  }
  return c.html(renderLandingHtml(c.env));
});

app.get('/health', (c) => c.text('OK', 200));

const sendAppIcon = () =>
  new Response(decodeAppIconBytes(), {
    status: 200,
    headers: {
      'Content-Type': 'image/png',
      'Cache-Control': 'public, max-age=86400',
    },
  });
app.get('/app-icon.png', () => sendAppIcon());
app.get('/favicon.ico', () => sendAppIcon());

// Built-in Web Scholar & Hafiz Studio
app.route('/studio', studioRouter);

// API v1 Routes
app.route('/api/v1/auth', authRouter);
app.route('/api/v1/manifest', manifestRouter);
app.route('/api/v1/audio', audioRouter);
app.route('/api/v1/reciters', recitersRouter);
app.route('/api/v1/teacher', teacherRouter);
app.route('/api/v1/admin', adminRouter);
app.route('/api/v1/curriculum', curriculumRouter);
app.route('/api/v1/progress', progressRouter);

// 404 Handler
app.notFound((c) => {
  return c.json(
    {
      success: false,
      error: 'Not Found',
      path: c.req.path,
    },
    404
  );
});

// Error Handler
app.onError((err, c) => {
  console.error('Unhandled Application Error:', err);
  return c.json(
    {
      success: false,
      error: err.message || 'Internal Server Error',
    },
    500
  );
});

export default app;
