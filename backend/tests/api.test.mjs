import test from 'node:test';
import assert from 'node:assert/strict';
import vm from 'node:vm';
import { DatabaseSync } from 'node:sqlite';
import app from '../dist/index.js';
import { hashPasscode } from '../dist/auth.test.mjs';

function createD1Shim(sqlite) {
  return {
    prepare(sql) {
      let bound = [];
      const stmt = {
        bind(...args) {
          bound = args.map((v) => (v === undefined ? null : v));
          return stmt;
        },
        async run() {
          const info = sqlite.prepare(sql).run(...bound);
          return {
            success: true,
            meta: {
              changes: Number(info.changes ?? 0),
              last_row_id: Number(info.lastInsertRowid ?? 0),
            },
          };
        },
        async first(col) {
          const row = sqlite.prepare(sql).get(...bound);
          if (!row) return null;
          return col ? row[col] : { ...row };
        },
        async all() {
          const rows = sqlite.prepare(sql).all(...bound);
          return {
            success: true,
            results: rows.map((r) => ({ ...r })),
          };
        },
      };
      return stmt;
    },
  };
}

function createR2Shim() {
  const store = new Map();
  return {
    store,
    async put(key, value, opts = {}) {
      let buf;
      if (value instanceof ArrayBuffer) {
        buf = new Uint8Array(value);
      } else if (ArrayBuffer.isView(value)) {
        buf = new Uint8Array(value.buffer, value.byteOffset, value.byteLength);
      } else {
        buf = new TextEncoder().encode(String(value));
      }
      store.set(key, {
        body: buf,
        size: buf.byteLength,
        httpEtag: `"etag-${key}-${buf.byteLength}"`,
        httpMetadata: opts.httpMetadata || {},
        customMetadata: opts.customMetadata || {},
      });
      return { key, size: buf.byteLength };
    },
    async head(key) {
      const obj = store.get(key);
      if (!obj) return null;
      return {
        size: obj.size,
        httpEtag: obj.httpEtag,
        writeHttpMetadata(h) {
          if (obj.httpMetadata.contentType) h.set('content-type', obj.httpMetadata.contentType);
        },
      };
    },
    async get(key, opts = {}) {
      const obj = store.get(key);
      if (!obj) return null;
      const rangeHeader = opts.range?.get?.('range');
      if (rangeHeader && rangeHeader.startsWith('bytes=')) {
        const [startStr, endStr] = rangeHeader.replace('bytes=', '').split('-');
        const start = parseInt(startStr, 10) || 0;
        const end = endStr ? parseInt(endStr, 10) : obj.size - 1;
        const slice = obj.body.slice(start, end + 1);
        return {
          body: slice,
          size: obj.size,
          httpEtag: obj.httpEtag,
          range: { offset: start, length: slice.byteLength },
          writeHttpMetadata(h) {
            if (obj.httpMetadata.contentType) h.set('content-type', obj.httpMetadata.contentType);
          },
        };
      }
      return {
        body: obj.body,
        size: obj.size,
        httpEtag: obj.httpEtag,
        writeHttpMetadata(h) {
          if (obj.httpMetadata.contentType) h.set('content-type', obj.httpMetadata.contentType);
        },
      };
    },
    async delete(key) {
      store.delete(key);
    },
  };
}

async function setupTestEnv() {
  const sqlite = new DatabaseSync(':memory:');
  const DB = createD1Shim(sqlite);
  const AUDIO_BUCKET = createR2Shim();
  const env = {
    DB,
    AUDIO_BUCKET,
    CDN_BASE_URL: 'https://pub-test.r2.dev',
    ENVIRONMENT: 'test',
    FIREBASE_PROJECT_ID: 'alquranwithaudio',
    GOOGLE_OAUTH_CLIENT_IDS: 'test-google-client-id.apps.googleusercontent.com',
    WEB_APP_URL: 'https://al-bayan-quran.albayan-quran.workers.dev',
  };

  // Bootstrap schema through DbRepository via initTables SQL equivalent:
  // Login can't run before admins table exists, so seed schema via a bootstrap admin or direct SQL:
  sqlite.exec(`
    CREATE TABLE IF NOT EXISTS tracks (track_id TEXT PRIMARY KEY, title_bn TEXT NOT NULL, title_en TEXT NOT NULL, description_bn TEXT, description_en TEXT, level TEXT DEFAULT 'beginner', icon_key TEXT, order_index INTEGER DEFAULT 10, is_active INTEGER DEFAULT 1, is_bundled INTEGER DEFAULT 0, created_by TEXT, created_at INTEGER, updated_at INTEGER);
    CREATE TABLE IF NOT EXISTS lessons (id TEXT PRIMARY KEY, track_id TEXT NOT NULL, lesson_id TEXT NOT NULL, order_index INTEGER NOT NULL, title_bn TEXT NOT NULL, title_en TEXT NOT NULL, subtitle_bn TEXT, subtitle_en TEXT, rule_summary_bn TEXT, rule_summary_en TEXT, detailed_guide_bn TEXT, scholar_notes_bn TEXT, lesson_type TEXT DEFAULT 'alphabet_grid', grid_columns INTEGER DEFAULT 4, intro_audio_url TEXT, intro_audio_key TEXT, status TEXT DEFAULT 'published', is_custom INTEGER DEFAULT 1, created_by TEXT, reviewed_by TEXT, created_at INTEGER, updated_at INTEGER);
    CREATE TABLE IF NOT EXISTS lesson_custom_items (id TEXT PRIMARY KEY, track_id TEXT NOT NULL, lesson_id TEXT NOT NULL, item_id TEXT NOT NULL, arabic_indopak TEXT NOT NULL, arabic_uthmani TEXT NOT NULL, transliteration_bn TEXT NOT NULL, transliteration_en TEXT, tajweed_tag TEXT DEFAULT 'none', vowel_category TEXT, breakdown_components_json TEXT, forms_json TEXT, tajweed_explanation_bn TEXT, makhraj_zone_key TEXT, makhraj_title_bn TEXT, makhraj_title_en TEXT, makhraj_guide_bn TEXT, makhraj_guide_en TEXT, hint_bn TEXT, display_order INTEGER DEFAULT 999, status TEXT DEFAULT 'published', is_deleted INTEGER DEFAULT 0, created_by TEXT, created_at INTEGER, updated_at INTEGER);
    CREATE TABLE IF NOT EXISTS audio_entries (id TEXT PRIMARY KEY, track_id TEXT NOT NULL, lesson_id TEXT NOT NULL, item_id TEXT NOT NULL, reciter_id TEXT NOT NULL DEFAULT 'default', storage_key TEXT NOT NULL, url TEXT NOT NULL, version INTEGER DEFAULT 1, duration_ms INTEGER DEFAULT 0, file_bytes INTEGER DEFAULT 0, content_type TEXT DEFAULT 'audio/mp4', status TEXT DEFAULT 'published', uploaded_by TEXT, reviewed_by TEXT, review_notes TEXT, waveform_json TEXT, created_at INTEGER, updated_at INTEGER);
    CREATE TABLE IF NOT EXISTS reciters (id TEXT PRIMARY KEY, name TEXT NOT NULL, name_en TEXT, title TEXT, style TEXT DEFAULT 'teacher', qiraat TEXT DEFAULT 'Hafs an Asim', bio TEXT, qualification TEXT, avatar_url TEXT, owner_email TEXT, owner_uid TEXT, visibility TEXT DEFAULT 'private', join_code TEXT, language TEXT DEFAULT 'bn', country TEXT, gender TEXT, sample_audio_url TEXT, storage_bytes_used INTEGER DEFAULT 0, is_active INTEGER DEFAULT 1, is_default INTEGER DEFAULT 0, created_at INTEGER, updated_at INTEGER);
    CREATE TABLE IF NOT EXISTS reciter_lesson_publications (id TEXT PRIMARY KEY, reciter_id TEXT NOT NULL, track_id TEXT NOT NULL, lesson_id TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'private', item_count INTEGER DEFAULT 0, required_item_count INTEGER DEFAULT 0, needs_recheck INTEGER DEFAULT 0, submitted_at INTEGER, reviewed_by TEXT, reviewed_at INTEGER, review_notes TEXT, updated_at INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS content_reports (id TEXT PRIMARY KEY, reciter_id TEXT NOT NULL, track_id TEXT, lesson_id TEXT, item_id TEXT, reason TEXT NOT NULL, details TEXT, reporter_hint TEXT, status TEXT DEFAULT 'open', reviewed_by TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS admins (id TEXT PRIMARY KEY, email TEXT UNIQUE NOT NULL, name TEXT, role TEXT DEFAULT 'qari', passcode_hash TEXT, qualification TEXT, linked_reciter_id TEXT DEFAULT 'default', is_active INTEGER DEFAULT 1, created_at INTEGER, updated_at INTEGER);
    CREATE TABLE IF NOT EXISTS tajweed_rules (id TEXT PRIMARY KEY, category TEXT NOT NULL, title_bn TEXT NOT NULL, title_en TEXT NOT NULL, arabic_letters TEXT, summary_bn TEXT NOT NULL, summary_en TEXT, detailed_guide_bn TEXT, examples_json TEXT, related_lesson_id TEXT, color_hex TEXT, order_index INTEGER DEFAULT 100, audio_url TEXT, updated_by TEXT, updated_at INTEGER);
    CREATE TABLE IF NOT EXISTS auth_sessions (token_hash TEXT PRIMARY KEY, admin_id TEXT NOT NULL, email TEXT NOT NULL, role TEXT NOT NULL, expires_at INTEGER NOT NULL, created_at INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS scholar_applications (id TEXT PRIMARY KEY, email TEXT NOT NULL, name TEXT NOT NULL, qualification TEXT, phone TEXT, bio TEXT, requested_role TEXT DEFAULT 'qari', status TEXT DEFAULT 'pending', reviewed_by TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS learner_progress (learner_id TEXT PRIMARY KEY, progress_json TEXT NOT NULL, streak_days INTEGER DEFAULT 0, total_xp INTEGER DEFAULT 0, last_practice_date TEXT, sync_key_hash TEXT, updated_at INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS audit_logs (id TEXT PRIMARY KEY, actor_email TEXT NOT NULL, actor_role TEXT NOT NULL, action TEXT NOT NULL, target_type TEXT NOT NULL, target_id TEXT NOT NULL, details_json TEXT, created_at INTEGER NOT NULL);
  `);

  const adminPassHash = await hashPasscode('AdminTest123');
  const qariPassHash = await hashPasscode('QariTest123');
  const now = Date.now();
  sqlite.prepare(`INSERT INTO reciters (id, name, style, visibility, is_active, is_default, created_at) VALUES ('default', 'Default Qari', 'teacher', 'public_verified', 1, 1, ?)`).run(now);
  sqlite.prepare(`INSERT INTO admins (id, email, name, role, passcode_hash, linked_reciter_id, is_active, created_at) VALUES ('admin_1', 'admin@example.com', 'Master Admin', 'admin', ?, 'default', 1, ?)`).run(adminPassHash, now);
  sqlite.prepare(`INSERT INTO admins (id, email, name, role, passcode_hash, linked_reciter_id, is_active, created_at) VALUES ('qari_1', 'qari@example.com', 'Ustad Qari', 'qari', ?, 'default', 1, ?)`).run(qariPassHash, now);

  return { env, sqlite, AUDIO_BUCKET };
}

function req(env, path, init = {}) {
  return app.fetch(new Request(`https://worker.test${path}`, init), env);
}

test('Healthcheck, /studio HTML, Makhraj #16 fix, and Tajweed rules endpoints work', async () => {
  const { env } = await setupTestEnv();

  const health = await req(env, '/health');
  assert.equal(health.status, 200);
  assert.equal(await health.text(), 'OK');

  const landingHtml = await req(env, '/', {
    headers: { Accept: 'text/html' },
  });
  assert.equal(landingHtml.status, 200);
  assert.match(landingHtml.headers.get('content-type') || '', /text\/html/);
  const landingBody = await landingHtml.text();
  assert.match(landingBody, /আল-বায়ান/);
  assert.match(landingBody, /\/studio/);
  assert.match(landingBody, /https:\/\/al-bayan-quran\.albayan-quran\.workers\.dev/);
  const landingScript = landingBody.match(/<script>([\s\S]*?)<\/script>/);
  assert.ok(landingScript);
  new vm.Script(landingScript[1]);

  const landingJson = await req(env, '/', {
    headers: { Accept: 'application/json' },
  });
  assert.equal(landingJson.status, 200);
  const landingData = await landingJson.json();
  assert.equal(landingData.status, 'online');
  assert.equal(landingData.studio_url, '/studio');
  assert.equal(landingData.web_app_url, 'https://al-bayan-quran.albayan-quran.workers.dev');

  const statusRes = await req(env, '/api/v1/status');
  assert.equal(statusRes.status, 200);
  const statusData = await statusRes.json();
  assert.equal(statusData.status, 'online');
  assert.equal(statusData.web_app_url, 'https://al-bayan-quran.albayan-quran.workers.dev');

  const studio = await req(env, '/studio');
  assert.equal(studio.status, 200);
  const html = await studio.text();
  assert.match(html, /Al-Bayan/);
  assert.match(html, /#F7F3EA/);
  assert.match(html, /#0F5A45/);
  assert.match(html, /data-theme/);
  assert.match(html, /actionModal/);
  assert.match(html, /itemSearch/);
  assert.doesNotMatch(html, /prompt\(/);
  assert.doesNotMatch(html, /confirm\(/);
  assert.doesNotMatch(html, /md\.ismailhosen/);
  const studioScript = html.match(/<script>([\s\S]*?)<\/script>/);
  assert.ok(studioScript);
  new vm.Script(studioScript[1]);

  const makhrajRes = await req(env, '/api/v1/curriculum/makhraj-presets');
  assert.equal(makhrajRes.status, 200);
  const makhrajJson = await makhrajRes.json();
  assert.equal(makhrajJson.count, 17);
  const m2 = makhrajJson.presets.find((p) => p.id === 2);
  const m4 = makhrajJson.presets.find((p) => p.id === 4);
  const m7 = makhrajJson.presets.find((p) => p.id === 7);
  const m8 = makhrajJson.presets.find((p) => p.id === 8);
  const m13 = makhrajJson.presets.find((p) => p.id === 13);
  const m14 = makhrajJson.presets.find((p) => p.id === 14);
  const m16 = makhrajJson.presets.find((p) => p.id === 16);
  assert.match(m2.titleBn, /হলকের শুরু/);
  assert.match(m4.titleBn, /হলকের শেষ/);
  assert.match(m4.guideBn, /খ \(خ\)/);
  assert.doesNotMatch(m4.guideBn, /খা \(خ\)/);
  assert.match(m7.guideBn, /জীম \(ج\)/);
  assert.match(m8.guideBn, /দ্বোয়াদ \(ض\)/);
  assert.match(m13.guideBn, /ছোয়াদ \(ص\)/);
  assert.match(m14.guideBn, /যোয়া \(ظ\)/);
  assert.equal(m16.letters, 'ب, م, و');

  const tajweedRes = await req(env, '/api/v1/curriculum/tajweed-rules');
  assert.equal(tajweedRes.status, 200);
  const tajweedJson = await tajweedRes.json();
  assert.ok(tajweedJson.count >= 12);
  assert.doesNotMatch(JSON.stringify(tajweedJson.rules), /খা \(خ\)/);

  // Unauthenticated verify must not expose staff profile details
  const verifyAnon = await req(env, '/api/v1/admin/verify?email=admin@example.com');
  assert.equal(verifyAnon.status, 200);
  const verifyAnonJson = await verifyAnon.json();
  assert.equal(verifyAnonJson.isAdmin, true);
  assert.equal(verifyAnonJson.user, undefined);
});

test('Auth login, invalid passcode rejection, and strict RBAC enforcement', async () => {
  const { env } = await setupTestEnv();

  // Unauthenticated curriculum write must fail with 401
  const unauthPost = await req(env, '/api/v1/curriculum/noorani/noorani_l01/items', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ arabicIndopak: 'ق', transliterationBn: 'ক্বফ' }),
  });
  assert.equal(unauthPost.status, 401);

  // Wrong passcode fails with 401
  const badLogin = await req(env, '/api/v1/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'admin@example.com', passcode: 'wrong' }),
  });
  assert.equal(badLogin.status, 401);

  // Valid Qari login
  const qariLogin = await req(env, '/api/v1/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'qari@example.com', passcode: 'QariTest123' }),
  });
  assert.equal(qariLogin.status, 200);
  const { token: qariToken } = await qariLogin.json();
  assert.ok(qariToken);

  // Qari CANNOT access Admin-only /api/v1/admin/users
  const qariUsersRes = await req(env, '/api/v1/admin/users', {
    headers: { Authorization: `Bearer ${qariToken}` },
  });
  assert.equal(qariUsersRes.status, 403);

  // Admin login CAN access /api/v1/admin/users
  const adminLogin = await req(env, '/api/v1/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'admin@example.com', passcode: 'AdminTest123' }),
  });
  assert.equal(adminLogin.status, 200);
  const { token: adminToken } = await adminLogin.json();
  const adminUsersRes = await req(env, '/api/v1/admin/users', {
    headers: { Authorization: `Bearer ${adminToken}` },
  });
  assert.equal(adminUsersRes.status, 200);
  const usersBody = await adminUsersRes.json();
  assert.equal(usersBody.users.length, 2);
});

test('Audio upload versioning, Byte-Range stream, summary endpoint, QA review, and delete', async () => {
  const { env, AUDIO_BUCKET } = await setupTestEnv();

  const loginRes = await req(env, '/api/v1/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'admin@example.com', passcode: 'AdminTest123' }),
  });
  const { token } = await loginRes.json();

  // Upload v1 (published)
  const payload1 = new Uint8Array([1, 2, 3, 4, 5, 6, 7, 8]);
  const up1 = await req(env, '/api/v1/audio/upload', {
    method: 'PUT',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'audio/mp4',
      'x-track-id': 'noorani',
      'x-lesson-id': 'noorani_l01',
      'x-item-id': 'noorani_l01_i01',
      'x-duration-ms': '1350',
    },
    body: payload1,
  });
  assert.equal(up1.status, 201);
  const up1Json = await up1.json();
  assert.equal(up1Json.entry.version, 1);
  assert.match(up1Json.entry.storageKey, /_v1\.m4a$/);

  // Byte-Range 206 stream
  const streamRes = await req(env, `/api/v1/audio/stream/${up1Json.entry.storageKey}`, {
    headers: { Range: 'bytes=0-3' },
  });
  assert.equal(streamRes.status, 206);
  assert.equal(streamRes.headers.get('content-range'), 'bytes 0-3/8');

  // Upload v2 for review (pending_review) -> old R2 v1 should be cleaned
  const payload2 = new Uint8Array([9, 10, 11, 12]);
  const up2 = await req(env, '/api/v1/audio/upload', {
    method: 'PUT',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'audio/mp4',
      'x-track-id': 'noorani',
      'x-lesson-id': 'noorani_l01',
      'x-item-id': 'noorani_l01_i02',
      'x-duration-ms': '900',
      'x-submit-review': 'true',
    },
    body: payload2,
  });
  assert.equal(up2.status, 201);

  // Track summary returns 1 published + 1 pending
  const sumRes = await req(env, '/api/v1/manifest/noorani/summary');
  assert.equal(sumRes.status, 200);
  const sumJson = await sumRes.json();
  assert.equal(sumJson.lessons.noorani_l01.publishedCount, 1);
  assert.equal(sumJson.lessons.noorani_l01.pendingCount, 1);

  // Approve pending audio via QA route
  const qaRes = await req(env, '/api/v1/audio/noorani/noorani_l01/noorani_l01_i02/status', {
    method: 'PATCH',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ status: 'published', reviewNotes: 'MashaAllah crystal clear' }),
  });
  assert.equal(qaRes.status, 200);
  const qaJson = await qaRes.json();
  assert.equal(qaJson.entry.status, 'published');

  // Delete entry removes both D1 & R2
  const delKey = up1Json.entry.storageKey;
  assert.ok(AUDIO_BUCKET.store.has(delKey));
  const delRes = await req(env, '/api/v1/audio/noorani/noorani_l01/noorani_l01_i01', {
    method: 'DELETE',
    headers: { Authorization: `Bearer ${token}` },
  });
  assert.equal(delRes.status, 200);
  assert.ok(!AUDIO_BUCKET.store.has(delKey));
});

test('Track, Lesson, Bulk Items CMS and Learner Progress sync work end-to-end', async () => {
  const { env } = await setupTestEnv();
  const loginRes = await req(env, '/api/v1/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'admin@example.com', passcode: 'AdminTest123' }),
  });
  const { token } = await loginRes.json();

  // Create track
  const trackRes = await req(env, '/api/v1/curriculum/tracks', {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ trackId: 'ampara', titleBn: 'আমপারা মশক', titleEn: 'Ampara Practice' }),
  });
  assert.equal(trackRes.status, 201);

  // Create lesson with initial items
  const lessonRes = await req(env, '/api/v1/curriculum/ampara/lessons', {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({
      lessonId: 'ampara_l01',
      titleBn: 'সূরা আন-নাবা মশক',
      lessonType: 'surah_recitation',
      items: [
        { arabicIndopak: 'عَمَّ يَتَسَاءَلُونَ', transliterationBn: 'আম্মা ইয়াতাসা-আলূন', tajweedTag: 'wajib_ghunnah' },
      ],
    }),
  });
  assert.equal(lessonRes.status, 201);
  const lessonJson = await lessonRes.json();
  assert.equal(lessonJson.items.length, 1);

  // Learner progress sync requires X-Learner-Key or staff auth
  const unauthPutProg = await req(env, '/api/v1/progress/student_test_01', {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ streakDays: 5, totalXp: 180, progress: {} }),
  });
  assert.equal(unauthPutProg.status, 401);

  const learnerKey = 'secret_learner_sync_key_123456';
  const putProg = await req(env, '/api/v1/progress/student_test_01', {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json', 'X-Learner-Key': learnerKey },
    body: JSON.stringify({ streakDays: 5, totalXp: 180, progress: { noorani_l01: { stars: 3 } } }),
  });
  assert.equal(putProg.status, 200);

  const wrongKeyGet = await req(env, '/api/v1/progress/student_test_01', {
    headers: { 'X-Learner-Key': 'wrong_learner_sync_key_999999' },
  });
  assert.equal(wrongKeyGet.status, 403);

  const getProg = await req(env, '/api/v1/progress/student_test_01', {
    headers: { 'X-Learner-Key': learnerKey },
  });
  assert.equal(getProg.status, 200);
  const progJson = await getProg.json();
  assert.equal(progJson.streakDays, 5);
  assert.equal(progJson.totalXp, 180);
});

test('Login rate-limiting triggers 429 after repeated failed attempts', async () => {
  const { env } = await setupTestEnv();
  const ipHeaders = {
    'Content-Type': 'application/json',
    'CF-Connecting-IP': '198.51.100.77',
  };

  for (let i = 0; i < 15; i++) {
    const res = await req(env, '/api/v1/auth/login', {
      method: 'POST',
      headers: ipHeaders,
      body: JSON.stringify({ email: 'ratelimit@example.com', passcode: 'badpass' }),
    });
    assert.equal(res.status, 401);
  }

  const throttled = await req(env, '/api/v1/auth/login', {
    method: 'POST',
    headers: ipHeaders,
    body: JSON.stringify({ email: 'ratelimit@example.com', passcode: 'badpass' }),
  });
  assert.equal(throttled.status, 429);
  assert.ok(throttled.headers.get('retry-after'));
});

function toBase64Url(input) {
  const buf = typeof input === 'string' ? Buffer.from(input, 'utf8') : Buffer.from(input);
  return buf.toString('base64').replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

async function createSignedGoogleJwt(claims) {
  const keyPair = await crypto.subtle.generateKey(
    {
      name: 'RSASSA-PKCS1-v1_5',
      modulusLength: 2048,
      publicExponent: new Uint8Array([1, 0, 1]),
      hash: 'SHA-256',
    },
    true,
    ['sign', 'verify']
  );
  const publicJwk = await crypto.subtle.exportKey('jwk', keyPair.publicKey);
  const kid = `test-kid-${crypto.randomUUID().slice(0, 6)}`;
  const header = toBase64Url(JSON.stringify({ alg: 'RS256', typ: 'JWT', kid }));
  const payload = toBase64Url(JSON.stringify(claims));
  const signingInput = new TextEncoder().encode(`${header}.${payload}`);
  const signature = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', keyPair.privateKey, signingInput);
  const jwt = `${header}.${payload}.${toBase64Url(signature)}`;
  return { jwt, jwk: { ...publicJwk, kid, alg: 'RS256', use: 'sig' } };
}

test('Global Teacher self-onboarding, join code privacy, full-lesson public verification, and UGC reports', async () => {
  const { env } = await setupTestEnv();
  const { jwt, jwk } = await createSignedGoogleJwt({
    iss: 'https://accounts.google.com',
    aud: 'test-google-client-id.apps.googleusercontent.com',
    sub: 'google-uid-teacher-1',
    email: 'ustad.global@gmail.com',
    email_verified: true,
    name: 'Ustad Tariq',
    exp: Math.floor(Date.now() / 1000) + 3600,
  });

  const origFetch = globalThis.fetch;
  globalThis.fetch = async (url, opts) => {
    if (String(url).startsWith('https://www.googleapis.com/oauth2/v3/certs')) {
      return new Response(JSON.stringify({ keys: [jwk] }), {
        status: 200,
        headers: { 'content-type': 'application/json', 'cache-control': 'max-age=3600' },
      });
    }
    return origFetch(url, opts);
  };

  try {
    // 1. Google Sign-In provisions private teacher with join code
    const authRes = await req(env, '/api/v1/auth/teacher-google', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ idToken: jwt }),
    });
    assert.equal(authRes.status, 200);
    const authData = await authRes.json();
    assert.equal(authData.user.role, 'teacher');
    assert.equal(authData.reciter.visibility, 'private');
    assert.match(authData.reciter.joinCode, /^USTAD-/);

    const teacherToken = authData.token;
    const teacherReciterId = authData.reciter.id;
    const initialJoinCode = authData.reciter.joinCode;

    // 2. Teacher CANNOT upload to 'default' or non-builtin items, and CANNOT edit curriculum
    const hijackRes = await req(env, '/api/v1/audio/upload', {
      method: 'PUT',
      headers: {
        Authorization: `Bearer ${teacherToken}`,
        'Content-Type': 'audio/mp4',
        'x-track-id': 'noorani',
        'x-lesson-id': 'noorani_l01',
        'x-item-id': 'noorani_l01_i01',
        'x-reciter-id': 'default',
      },
      body: new Uint8Array([1, 2, 3]),
    });
    assert.equal(hijackRes.status, 403);

    const nonBuiltinRes = await req(env, '/api/v1/audio/upload', {
      method: 'PUT',
      headers: {
        Authorization: `Bearer ${teacherToken}`,
        'Content-Type': 'audio/mp4',
        'x-track-id': 'ampara',
        'x-lesson-id': 'ampara_l01',
        'x-item-id': 'ampara_i01',
      },
      body: new Uint8Array([1, 2, 3]),
    });
    assert.equal(nonBuiltinRes.status, 403);

    const curriculumEditRes = await req(env, '/api/v1/curriculum/noorani/noorani_l01/items', {
      method: 'POST',
      headers: { Authorization: `Bearer ${teacherToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ arabicIndopak: 'ق', transliterationBn: 'ক্বফ' }),
    });
    assert.equal(curriculumEditRes.status, 403);

    // 3. Upload 1 item (noorani_l01_i01) to teacher's own workspace -> partial lesson cannot be submitted public
    const upOne = await req(env, '/api/v1/audio/upload', {
      method: 'PUT',
      headers: {
        Authorization: `Bearer ${teacherToken}`,
        'Content-Type': 'audio/mp4',
        'x-track-id': 'noorani',
        'x-lesson-id': 'noorani_l01',
        'x-item-id': 'noorani_l01_i01',
      },
      body: new Uint8Array([10, 20, 30, 40]),
    });
    assert.equal(upOne.status, 201);

    const partialSubmit = await req(env, '/api/v1/teacher/lessons/noorani/noorani_l01/submit-public', {
      method: 'POST',
      headers: { Authorization: `Bearer ${teacherToken}` },
    });
    assert.equal(partialSubmit.status, 400);
    const partialJson = await partialSubmit.json();
    assert.equal(partialJson.missingCount, 28);

    // 4. Private manifest privacy: anonymous blocked (403), student with joinCode allowed (200)
    const anonMan = await req(env, `/api/v1/manifest/noorani/noorani_l01?reciterId=${teacherReciterId}`);
    assert.equal(anonMan.status, 403);

    const joinRes = await req(env, `/api/v1/reciters/join/${initialJoinCode}`);
    assert.equal(joinRes.status, 200);
    const joinData = await joinRes.json();
    assert.equal(joinData.reciter.id, teacherReciterId);

    const studentMan = await req(
      env,
      `/api/v1/manifest/noorani/noorani_l01?reciterId=${teacherReciterId}&joinCode=${initialJoinCode}`
    );
    assert.equal(studentMan.status, 200);
    const studentManJson = await studentMan.json();
    assert.ok(studentManJson.entries.noorani_l01_i01);

    // Rotate join code invalidates old code
    const rotRes = await req(env, '/api/v1/teacher/rotate-join-code', {
      method: 'POST',
      headers: { Authorization: `Bearer ${teacherToken}` },
    });
    assert.equal(rotRes.status, 200);
    const { joinCode: newJoinCode } = await rotRes.json();
    assert.notEqual(newJoinCode, initialJoinCode);

    const oldCodeMan = await req(
      env,
      `/api/v1/manifest/noorani/noorani_l01?reciterId=${teacherReciterId}&joinCode=${initialJoinCode}`
    );
    assert.equal(oldCodeMan.status, 403);

    // 5. Complete all 29 items of noorani_l01 & submit for public verification
    for (let i = 2; i <= 29; i++) {
      const itemId = `noorani_l01_i${String(i).padStart(2, '0')}`;
      const res = await req(env, '/api/v1/audio/upload', {
        method: 'PUT',
        headers: {
          Authorization: `Bearer ${teacherToken}`,
          'Content-Type': 'audio/mp4',
          'x-track-id': 'noorani',
          'x-lesson-id': 'noorani_l01',
          'x-item-id': itemId,
        },
        body: new Uint8Array([1, 2, 3, i]),
      });
      assert.equal(res.status, 201);
    }

    const fullSubmit = await req(env, '/api/v1/teacher/lessons/noorani/noorani_l01/submit-public', {
      method: 'POST',
      headers: { Authorization: `Bearer ${teacherToken}` },
    });
    assert.equal(fullSubmit.status, 200);

    // Before approval, teacher is NOT in public directory
    const pubBefore = await req(env, '/api/v1/reciters?lessonId=noorani_l01');
    const pubBeforeJson = await pubBefore.json();
    assert.ok(!pubBeforeJson.reciters.some((r) => r.id === teacherReciterId));

    // 6. Admin approves the lesson submission
    const adminLogin = await req(env, '/api/v1/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'admin@example.com', passcode: 'AdminTest123' }),
    });
    const { token: adminToken } = await adminLogin.json();

    const pendingPubs = await req(env, '/api/v1/admin/publications/pending', {
      headers: { Authorization: `Bearer ${adminToken}` },
    });
    assert.equal(pendingPubs.status, 200);
    const pendingPubsJson = await pendingPubs.json();
    assert.equal(pendingPubsJson.publications.length, 1);
    assert.ok(pendingPubsJson.publications[0].sampleClips.length > 0);

    const approveRes = await req(
      env,
      `/api/v1/admin/publications/${teacherReciterId}/noorani/noorani_l01/review`,
      {
        method: 'POST',
        headers: { Authorization: `Bearer ${adminToken}`, 'Content-Type': 'application/json' },
        body: JSON.stringify({ decision: 'approved' }),
      }
    );
    assert.equal(approveRes.status, 200);

    // Now teacher appears in public directory for noorani_l01 WITHOUT joinCode or ownerEmail
    const pubAfter = await req(env, '/api/v1/reciters?lessonId=noorani_l01');
    const pubAfterJson = await pubAfter.json();
    const foundPublic = pubAfterJson.reciters.find((r) => r.id === teacherReciterId);
    assert.ok(foundPublic);
    assert.equal(foundPublic.joinCode, undefined);
    assert.equal(foundPublic.ownerEmail, undefined);
    assert.equal(foundPublic.approvedLessonCount, 1);

    // Lesson noorani_l01 manifest is now publicly accessible without joinCode; noorani_l02 still 403
    const publicMan = await req(env, `/api/v1/manifest/noorani/noorani_l01?reciterId=${teacherReciterId}`);
    assert.equal(publicMan.status, 200);
    const privateL2Man = await req(env, `/api/v1/manifest/noorani/noorani_l02?reciterId=${teacherReciterId}`);
    assert.equal(privateL2Man.status, 403);

    // 7. UGC Report & Admin Suspension removes teacher from public directory
    const repRes = await req(env, '/api/v1/reciters/reports', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        reciterId: teacherReciterId,
        trackId: 'noorani',
        lessonId: 'noorani_l01',
        itemId: 'noorani_l01_i01',
        reason: 'Incorrect pronunciation',
      }),
    });
    assert.equal(repRes.status, 201);
    const { report } = await repRes.json();

    const resolveRes = await req(env, `/api/v1/admin/reports/${report.id}`, {
      method: 'PATCH',
      headers: { Authorization: `Bearer ${adminToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ status: 'action_taken', suspendReciter: true }),
    });
    assert.equal(resolveRes.status, 200);

    const pubAfterSuspend = await req(env, '/api/v1/reciters');
    const pubAfterSuspendJson = await pubAfterSuspend.json();
    assert.ok(!pubAfterSuspendJson.reciters.some((r) => r.id === teacherReciterId));

    const manAfterSuspend = await req(env, `/api/v1/manifest/noorani/noorani_l01?reciterId=${teacherReciterId}`);
    assert.equal(manAfterSuspend.status, 404);
  } finally {
    globalThis.fetch = origFetch;
  }
});
