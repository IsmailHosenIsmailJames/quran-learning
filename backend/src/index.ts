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
    ],
    exposeHeaders: ['Content-Range', 'Accept-Ranges', 'ETag', 'Content-Length'],
    maxAge: 86400,
  })
);

// Healthcheck & Service Info
app.get('/', (c) => {
  return c.json({
    service: 'Al-Bayan Quran Learning Audio, Curriculum & Scholar Studio Service',
    version: '2.0.0',
    status: 'online',
    runtime: 'Cloudflare Workers (Edge)',
    r2_storage: 'APAC (Standard)',
    d1_database: 'quran-learning-db (Active)',
    cdn_base_url: c.env.CDN_BASE_URL,
    studio_url: '/studio',
    timestamp: new Date().toISOString(),
  });
});

app.get('/health', (c) => c.text('OK', 200));

// Built-in Web Scholar & Hafiz Studio
app.route('/studio', studioRouter);

// API v1 Routes
app.route('/api/v1/auth', authRouter);
app.route('/api/v1/manifest', manifestRouter);
app.route('/api/v1/audio', audioRouter);
app.route('/api/v1/reciters', recitersRouter);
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
