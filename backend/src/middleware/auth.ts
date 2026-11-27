import { Context, Next } from 'hono';
import { DbRepository } from '../db/queries';
import { AdminUser, AppVariables, Env, StaffRole } from '../types';

const encoder = new TextEncoder();

let cachedJwks: {
  keys: Array<JsonWebKey & { kid?: string }>;
  expiresAt: number;
} | null = null;

async function getFirebaseJwks(kid: string): Promise<(JsonWebKey & { kid?: string }) | undefined> {
  const now = Date.now();
  if (cachedJwks && now < cachedJwks.expiresAt) {
    const hit = cachedJwks.keys.find((k) => k.kid === kid);
    if (hit) return hit;
  }

  const jwksRes = await fetch(
    'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com'
  );
  if (!jwksRes.ok) return undefined;

  const cacheControl = jwksRes.headers.get('cache-control') || '';
  const maxAgeMatch = cacheControl.match(/max-age=(\d+)/i);
  const maxAgeSec = maxAgeMatch ? Math.max(60, parseInt(maxAgeMatch[1], 10)) : 3600;

  const jwks = (await jwksRes.json()) as { keys?: Array<JsonWebKey & { kid?: string }> };
  const keys = jwks.keys || [];
  cachedJwks = {
    keys,
    expiresAt: now + maxAgeSec * 1000,
  };
  return keys.find((k) => k.kid === kid);
}

export function toHex(bytes: Uint8Array): string {
  return Array.from(bytes)
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

export function fromHex(hex: string): Uint8Array {
  const clean = hex.trim();
  const out = new Uint8Array(clean.length / 2);
  for (let i = 0; i < out.length; i++) {
    out[i] = parseInt(clean.slice(i * 2, i * 2 + 2), 16);
  }
  return out;
}

export function timingSafeEqualStr(a: string, b: string): boolean {
  const bytesA = encoder.encode(a);
  const bytesB = encoder.encode(b);
  if (bytesA.length !== bytesB.length) return false;
  let diff = 0;
  for (let i = 0; i < bytesA.length; i++) {
    diff |= bytesA[i] ^ bytesB[i];
  }
  return diff === 0;
}

export async function sha256Hex(value: string): Promise<string> {
  const digest = await crypto.subtle.digest('SHA-256', encoder.encode(value));
  return toHex(new Uint8Array(digest));
}

export function generateSessionToken(): string {
  const bytes = new Uint8Array(32);
  crypto.getRandomValues(bytes);
  let binary = '';
  for (let i = 0; i < bytes.length; i++) {
    binary += String.fromCharCode(bytes[i]);
  }
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

export async function hashPasscode(passcode: string): Promise<string> {
  const salt = new Uint8Array(16);
  crypto.getRandomValues(salt);
  const keyMaterial = await crypto.subtle.importKey(
    'raw',
    encoder.encode(passcode),
    'PBKDF2',
    false,
    ['deriveBits']
  );
  const derived = await crypto.subtle.deriveBits(
    {
      name: 'PBKDF2',
      salt,
      iterations: 100000,
      hash: 'SHA-256',
    },
    keyMaterial,
    256
  );
  return `pbkdf2_sha256$${toHex(salt)}$${toHex(new Uint8Array(derived))}`;
}

export async function verifyPasscode(passcode: string, storedHash: string): Promise<boolean> {
  if (!storedHash || !passcode) return false;
  const parts = storedHash.split('$');
  if (parts.length !== 3 || parts[0] !== 'pbkdf2_sha256') return false;

  const salt = fromHex(parts[1]);
  const expectedHex = parts[2];

  const keyMaterial = await crypto.subtle.importKey(
    'raw',
    encoder.encode(passcode),
    'PBKDF2',
    false,
    ['deriveBits']
  );
  const derived = await crypto.subtle.deriveBits(
    {
      name: 'PBKDF2',
      salt: salt as BufferSource,
      iterations: 100000,
      hash: 'SHA-256',
    },
    keyMaterial,
    256
  );
  const actualHex = toHex(new Uint8Array(derived));
  return timingSafeEqualStr(actualHex, expectedHex);
}

function decodeBase64Url(input: string): Uint8Array {
  const normalized = input.replace(/-/g, '+').replace(/_/g, '/');
  const padded = normalized + '='.repeat((4 - (normalized.length % 4)) % 4);
  const binary = atob(padded);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes;
}

export async function verifyFirebaseIdToken(
  token: string,
  projectId: string
): Promise<{ email: string; uid: string; name?: string } | null> {
  try {
    const segments = token.split('.');
    if (segments.length !== 3) return null;

    const header = JSON.parse(new TextDecoder().decode(decodeBase64Url(segments[0])));
    const payload = JSON.parse(new TextDecoder().decode(decodeBase64Url(segments[1])));

    if (header.alg !== 'RS256' || !header.kid) return null;

    const nowSec = Math.floor(Date.now() / 1000);
    if (payload.aud !== projectId) return null;
    if (payload.iss !== `https://securetoken.google.com/${projectId}`) return null;
    if (typeof payload.exp !== 'number' || payload.exp <= nowSec) return null;
    if (typeof payload.sub !== 'string' || !payload.sub) return null;
    if (typeof payload.email !== 'string' || !payload.email) return null;

    const jwk = await getFirebaseJwks(header.kid);
    if (!jwk) return null;

    const cryptoKey = await crypto.subtle.importKey(
      'jwk',
      jwk,
      { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
      false,
      ['verify']
    );

    const signatureBytes = decodeBase64Url(segments[2]);
    const signedInput = encoder.encode(`${segments[0]}.${segments[1]}`);
    const isValid = await crypto.subtle.verify(
      'RSASSA-PKCS1-v1_5',
      cryptoKey,
      signatureBytes as BufferSource,
      signedInput
    );
    if (!isValid) return null;

    return {
      email: payload.email.toLowerCase(),
      uid: payload.sub,
      name: typeof payload.name === 'string' ? payload.name : undefined,
    };
  } catch {
    return null;
  }
}

export async function resolveAuthUser(
  c: Context<{ Bindings: Env; Variables: AppVariables }>
): Promise<AdminUser | null> {
  const authHeader = c.req.header('authorization') || '';
  const match = authHeader.match(/^Bearer\s+(.+)$/i);
  if (!match) return null;

  const token = match[1].trim();
  if (!token) return null;

  const db = new DbRepository(c.env.DB);
  const tokenHash = await sha256Hex(token);
  const sessionUser = await db.getSessionUser(tokenHash);
  if (sessionUser) {
    return sessionUser;
  }

  // Try Firebase ID token if token is a JWT
  if (token.split('.').length === 3) {
    const projectId = c.env.FIREBASE_PROJECT_ID || 'alquranwithaudio';
    const verified = await verifyFirebaseIdToken(token, projectId);
    if (verified) {
      return await db.getAdminUser(verified.email);
    }
  }

  return null;
}

export function requireRole(...allowedRoles: StaffRole[]) {
  return async (
    c: Context<{ Bindings: Env; Variables: AppVariables }>,
    next: Next
  ) => {
    const user = await resolveAuthUser(c);
    if (!user) {
      return c.json(
        {
          success: false,
          error: 'Authentication required. Please sign in as an authorized Qari, Scholar, or Admin.',
        },
        401
      );
    }

    if (!allowedRoles.includes(user.role)) {
      return c.json(
        {
          success: false,
          error: `Insufficient permissions. Required role: ${allowedRoles.join(' or ')}.`,
        },
        403
      );
    }

    c.set('authUser', user);
    await next();
  };
}

export async function optionalAuth(
  c: Context<{ Bindings: Env; Variables: AppVariables }>,
  next: Next
) {
  const user = await resolveAuthUser(c);
  if (user) {
    c.set('authUser', user);
  }
  await next();
}
