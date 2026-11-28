import { Hono } from 'hono';
import { DbRepository } from '../db/queries';
import {
  generateSessionToken,
  hashPasscode,
  requireRole,
  sha256Hex,
  verifyFirebaseIdToken,
  verifyGoogleIdToken,
  verifyPasscode,
} from '../middleware/auth';
import { AppVariables, Env } from '../types';

export const authRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

const THIRTY_DAYS_MS = 30 * 24 * 60 * 60 * 1000;
const LOGIN_WINDOW_MS = 15 * 60 * 1000;
const LOGIN_MAX_FAILURES = 15;
const REGISTER_WINDOW_MS = 60 * 60 * 1000;
const REGISTER_MAX_REQUESTS = 5;

const rateLimitStore = new Map<string, { count: number; resetAt: number }>();

function getRateLimitKey(ip: string | undefined, bucket: string): string {
  return `${ip || 'local'}:${bucket}`;
}

function checkRateLimit(key: string, maxCount: number): { allowed: boolean; retryAfterSec: number } {
  const now = Date.now();
  const entry = rateLimitStore.get(key);
  if (!entry || now >= entry.resetAt) {
    return { allowed: true, retryAfterSec: 0 };
  }
  if (entry.count >= maxCount) {
    return { allowed: false, retryAfterSec: Math.max(1, Math.ceil((entry.resetAt - now) / 1000)) };
  }
  return { allowed: true, retryAfterSec: 0 };
}

function recordRateLimitHit(key: string, windowMs: number): void {
  const now = Date.now();
  if (rateLimitStore.size > 1000) {
    for (const [k, v] of rateLimitStore.entries()) {
      if (now >= v.resetAt) rateLimitStore.delete(k);
    }
  }
  const existing = rateLimitStore.get(key);
  if (!existing || now >= existing.resetAt) {
    rateLimitStore.set(key, { count: 1, resetAt: now + windowMs });
  } else {
    existing.count += 1;
  }
}

// POST /api/v1/auth/login
authRouter.post('/login', async (c) => {
  let body: { email?: string; passcode?: string };
  try {
    body = await c.req.json();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  const email = (body.email || '').trim().toLowerCase();
  const passcode = body.passcode || '';
  if (!email || !passcode) {
    return c.json({ success: false, error: 'Email and passcode are required.' }, 400);
  }

  const rlKey = getRateLimitKey(c.req.header('cf-connecting-ip'), `login:${email}`);
  const rl = checkRateLimit(rlKey, LOGIN_MAX_FAILURES);
  if (!rl.allowed) {
    c.header('Retry-After', String(rl.retryAfterSec));
    return c.json(
      { success: false, error: 'Too many failed sign-in attempts. Please try again later.' },
      429
    );
  }

  const db = new DbRepository(c.env.DB);
  const found = await db.getAdminUserWithHash(email);
  if (!found || !found.user.isActive) {
    recordRateLimitHit(rlKey, LOGIN_WINDOW_MS);
    return c.json({ success: false, error: 'Invalid email or inactive account.' }, 401);
  }

  if (!found.passcodeHash) {
    recordRateLimitHit(rlKey, LOGIN_WINDOW_MS);
    return c.json(
      {
        success: false,
        error: 'Passcode sign-in is not configured for this account. Please sign in with Firebase or contact an Admin.',
      },
      401
    );
  }

  const valid = await verifyPasscode(passcode, found.passcodeHash);
  if (!valid) {
    recordRateLimitHit(rlKey, LOGIN_WINDOW_MS);
    return c.json({ success: false, error: 'Incorrect passcode.' }, 401);
  }

  rateLimitStore.delete(rlKey);

  const token = generateSessionToken();
  const tokenHash = await sha256Hex(token);
  const expiresAt = await db.createSession(tokenHash, found.user, THIRTY_DAYS_MS);
  const reciter = found.user.linkedReciterId
    ? await db.getReciterById(found.user.linkedReciterId)
    : null;

  return c.json({
    success: true,
    token,
    expiresAt,
    user: found.user,
    reciter,
  });
});

// POST /api/v1/auth/firebase
authRouter.post('/firebase', async (c) => {
  let body: { idToken?: string };
  try {
    body = await c.req.json();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  const idToken = (body.idToken || '').trim();
  if (!idToken) {
    return c.json({ success: false, error: 'Firebase idToken is required.' }, 400);
  }

  const projectId = c.env.FIREBASE_PROJECT_ID || 'alquranwithaudio';
  const verified = await verifyFirebaseIdToken(idToken, projectId);
  if (!verified) {
    return c.json({ success: false, error: 'Invalid or expired Firebase ID token.' }, 401);
  }

  const db = new DbRepository(c.env.DB);
  const user = await db.getAdminUser(verified.email);
  if (!user || !user.isActive) {
    return c.json(
      {
        success: false,
        error: `Account "${verified.email}" is not registered as an authorized Qari or Scholar.`,
      },
      403
    );
  }

  const token = generateSessionToken();
  const tokenHash = await sha256Hex(token);
  const expiresAt = await db.createSession(tokenHash, user, THIRTY_DAYS_MS);
  const reciter = user.linkedReciterId ? await db.getReciterById(user.linkedReciterId) : null;

  return c.json({
    success: true,
    token,
    expiresAt,
    user,
    reciter,
  });
});

// POST /api/v1/auth/teacher-google (Global Teacher self-onboarding via Google Sign-In)
authRouter.post('/teacher-google', async (c) => {
  const rlKey = getRateLimitKey(c.req.header('cf-connecting-ip'), 'teacher-google');
  const rl = checkRateLimit(rlKey, 20);
  if (!rl.allowed) {
    c.header('Retry-After', String(rl.retryAfterSec));
    return c.json(
      { success: false, error: 'Too many sign-in attempts. Please try again later.' },
      429
    );
  }
  recordRateLimitHit(rlKey, LOGIN_WINDOW_MS);

  let body: { idToken?: string; displayName?: string; avatarUrl?: string };
  try {
    body = await c.req.json();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  const idToken = (body.idToken || '').trim();
  if (!idToken) {
    return c.json({ success: false, error: 'Google idToken is required.' }, 400);
  }

  const allowedAudiences = (c.env.GOOGLE_OAUTH_CLIENT_IDS || '')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);

  let verified: { email: string; uid: string; name?: string; picture?: string } | null =
    await verifyGoogleIdToken(idToken, allowedAudiences);

  if (!verified) {
    const projectId = c.env.FIREBASE_PROJECT_ID || 'alquranwithaudio';
    const fbVerified = await verifyFirebaseIdToken(idToken, projectId);
    if (fbVerified) {
      verified = fbVerified;
    }
  }

  if (!verified) {
    return c.json({ success: false, error: 'Invalid or expired Google ID token.' }, 401);
  }

  const db = new DbRepository(c.env.DB);
  let provisioned;
  try {
    provisioned = await db.findOrProvisionGoogleTeacher({
      email: verified.email,
      uid: verified.uid,
      name: body.displayName?.trim() || verified.name,
      avatarUrl: body.avatarUrl?.trim() || verified.picture,
    });
  } catch (e: any) {
    return c.json({ success: false, error: e?.message || 'Account unavailable.' }, 403);
  }

  if (provisioned.reciter.visibility === 'suspended') {
    return c.json(
      {
        success: false,
        error: 'This teacher profile has been suspended by an administrator.',
      },
      403
    );
  }

  const token = generateSessionToken();
  const tokenHash = await sha256Hex(token);
  const expiresAt = await db.createSession(tokenHash, provisioned.user, THIRTY_DAYS_MS);

  return c.json({
    success: true,
    token,
    expiresAt,
    user: provisioned.user,
    reciter: provisioned.reciter,
    isNewProfile: provisioned.isNewProfile,
  });
});

// GET /api/v1/auth/me
authRouter.get('/me', requireRole('admin', 'scholar', 'qari', 'reviewer', 'teacher'), async (c) => {
  const user = c.get('authUser')!;
  const db = new DbRepository(c.env.DB);
  const reciter = user.linkedReciterId ? await db.getReciterById(user.linkedReciterId) : null;
  return c.json({
    success: true,
    user,
    reciter,
  });
});

// POST /api/v1/auth/logout
authRouter.post('/logout', requireRole('admin', 'scholar', 'qari', 'reviewer', 'teacher'), async (c) => {
  const authHeader = c.req.header('authorization') || '';
  const token = authHeader.replace(/^Bearer\s+/i, '').trim();
  if (token) {
    const db = new DbRepository(c.env.DB);
    await db.deleteSession(await sha256Hex(token));
  }
  return c.json({ success: true, message: 'Signed out successfully.' });
});

// POST /api/v1/auth/change-passcode
authRouter.post('/change-passcode', requireRole('admin', 'scholar', 'qari', 'reviewer', 'teacher'), async (c) => {
  const user = c.get('authUser')!;
  let body: { currentPasscode?: string; newPasscode?: string };
  try {
    body = await c.req.json();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  const newPasscode = (body.newPasscode || '').trim();
  if (newPasscode.length < 6) {
    return c.json({ success: false, error: 'New passcode must be at least 6 characters.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const found = await db.getAdminUserWithHash(user.email);
  if (found?.passcodeHash) {
    const currentValid = await verifyPasscode(body.currentPasscode || '', found.passcodeHash);
    if (!currentValid) {
      return c.json({ success: false, error: 'Current passcode is incorrect.' }, 401);
    }
  }

  const newHash = await hashPasscode(newPasscode);
  await db.updatePasscodeHash(user.email, newHash);
  await db.logAudit({
    actorEmail: user.email,
    actorRole: user.role,
    action: 'change_passcode',
    targetType: 'admin_user',
    targetId: user.email,
  });

  return c.json({ success: true, message: 'Passcode updated successfully.' });
});

// POST /api/v1/auth/register-request
authRouter.post('/register-request', async (c) => {
  const rlKey = getRateLimitKey(c.req.header('cf-connecting-ip'), 'register-request');
  const rl = checkRateLimit(rlKey, REGISTER_MAX_REQUESTS);
  if (!rl.allowed) {
    c.header('Retry-After', String(rl.retryAfterSec));
    return c.json(
      { success: false, error: 'Too many applications submitted. Please try again later.' },
      429
    );
  }
  recordRateLimitHit(rlKey, REGISTER_WINDOW_MS);

  let body: {
    email?: string;
    name?: string;
    qualification?: string;
    phone?: string;
    bio?: string;
    requestedRole?: 'qari' | 'scholar';
  };
  try {
    body = await c.req.json();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  const email = (body.email || '').trim().toLowerCase();
  const name = (body.name || '').trim();
  if (!email || !email.includes('@') || !name) {
    return c.json({ success: false, error: 'Valid email and full name are required.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const existing = await db.getAdminUser(email);
  if (existing && existing.isActive) {
    return c.json(
      { success: false, error: 'This email is already registered as active staff.' },
      409
    );
  }

  const application = await db.createScholarApplication({
    email,
    name,
    qualification: body.qualification?.trim(),
    phone: body.phone?.trim(),
    bio: body.bio?.trim(),
    requestedRole: body.requestedRole === 'scholar' ? 'scholar' : 'qari',
  });

  return c.json(
    {
      success: true,
      message: 'Application submitted! An administrator will review and activate your studio access.',
      application,
    },
    201
  );
});
