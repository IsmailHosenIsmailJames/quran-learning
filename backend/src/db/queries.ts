import { AudioEntry, Reciter, AdminUser } from '../types';

export class DbRepository {
  constructor(private db: D1Database) {}

  async getManifestForLesson(
    trackId: string,
    lessonId: string,
    reciterId: string = 'default'
  ): Promise<Record<string, AudioEntry>> {
    const query = `
      SELECT * FROM audio_entries
      WHERE track_id = ? AND lesson_id = ? AND reciter_id = ? AND status = 'published'
      ORDER BY item_id ASC
    `;
    const res = await this.db.prepare(query).bind(trackId, lessonId, reciterId).all();

    const result: Record<string, AudioEntry> = {};
    for (const row of res.results as any[]) {
      result[row.item_id] = {
        id: row.id,
        trackId: row.track_id,
        lessonId: row.lesson_id,
        itemId: row.item_id,
        reciterId: row.reciter_id,
        storageKey: row.storage_key,
        url: row.url,
        version: row.version,
        durationMs: row.duration_ms,
        fileBytes: row.file_bytes,
        status: row.status,
        uploadedBy: row.uploaded_by,
        reviewedBy: row.reviewed_by,
        createdAt: row.created_at,
        updatedAt: row.updated_at,
      };
    }
    return result;
  }

  async getAudioEntry(
    lessonId: string,
    itemId: string,
    reciterId: string = 'default'
  ): Promise<AudioEntry | null> {
    const query = `
      SELECT * FROM audio_entries
      WHERE lesson_id = ? AND item_id = ? AND reciter_id = ?
      LIMIT 1
    `;
    const row = await this.db.prepare(query).bind(lessonId, itemId, reciterId).first<any>();
    if (!row) return null;

    return {
      id: row.id,
      trackId: row.track_id,
      lessonId: row.lesson_id,
      itemId: row.item_id,
      reciterId: row.reciter_id,
      storageKey: row.storage_key,
      url: row.url,
      version: row.version,
      durationMs: row.duration_ms,
      fileBytes: row.file_bytes,
      status: row.status,
      uploadedBy: row.uploaded_by,
      reviewedBy: row.reviewed_by,
      createdAt: row.created_at,
      updatedAt: row.updated_at,
    };
  }

  async upsertAudioEntry(entry: {
    trackId: string;
    lessonId: string;
    itemId: string;
    reciterId: string;
    storageKey: string;
    url: string;
    durationMs: number;
    fileBytes: number;
    status: 'draft' | 'pending_review' | 'published';
    uploadedBy: string;
  }): Promise<AudioEntry> {
    const existing = await this.getAudioEntry(entry.lessonId, entry.itemId, entry.reciterId);
    const version = existing ? existing.version + 1 : 1;
    const now = Date.now();
    const id = `${entry.trackId}:${entry.lessonId}:${entry.itemId}:${entry.reciterId}`;

    const sql = `
      INSERT INTO audio_entries (
        id, track_id, lesson_id, item_id, reciter_id, storage_key,
        url, version, duration_ms, file_bytes, status, uploaded_by,
        created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        storage_key = excluded.storage_key,
        url = excluded.url,
        version = excluded.version,
        duration_ms = excluded.duration_ms,
        file_bytes = excluded.file_bytes,
        status = excluded.status,
        uploaded_by = excluded.uploaded_by,
        updated_at = excluded.updated_at
    `;

    await this.db
      .prepare(sql)
      .bind(
        id,
        entry.trackId,
        entry.lessonId,
        entry.itemId,
        entry.reciterId,
        entry.storageKey,
        entry.url,
        version,
        entry.durationMs,
        entry.fileBytes,
        entry.status,
        entry.uploadedBy,
        existing ? existing.createdAt : now,
        now
      )
      .run();

    return {
      id,
      trackId: entry.trackId,
      lessonId: entry.lessonId,
      itemId: entry.itemId,
      reciterId: entry.reciterId,
      storageKey: entry.storageKey,
      url: entry.url,
      version,
      durationMs: entry.durationMs,
      fileBytes: entry.fileBytes,
      status: entry.status,
      uploadedBy: entry.uploadedBy,
      createdAt: existing ? existing.createdAt : now,
      updatedAt: now,
    };
  }

  async listReciters(): Promise<Reciter[]> {
    const res = await this.db
      .prepare('SELECT * FROM reciters WHERE is_active = 1 ORDER BY created_at ASC')
      .all<any>();

    return (res.results || []).map((row) => ({
      id: row.id,
      name: row.name,
      style: row.style,
      bio: row.bio,
      avatarUrl: row.avatar_url,
      isActive: Boolean(row.is_active),
      createdAt: row.created_at,
    }));
  }

  async isAdmin(email: string): Promise<boolean> {
    if (!email || !email.trim()) return false;
    const sanitized = email.trim().toLowerCase();
    const row = await this.db
      .prepare('SELECT role, is_active FROM admins WHERE LOWER(email) = ? AND is_active = 1')
      .bind(sanitized)
      .first<{ role: string; is_active: number }>();

    return Boolean(row && (row.role === 'admin' || row.role === 'qari'));
  }

  async getAdminUser(email: string): Promise<AdminUser | null> {
    if (!email || !email.trim()) return null;
    const row = await this.db
      .prepare('SELECT * FROM admins WHERE LOWER(email) = ? AND is_active = 1')
      .bind(email.trim().toLowerCase())
      .first<any>();

    if (!row) return null;
    return {
      id: row.id,
      email: row.email,
      name: row.name,
      role: row.role,
      isActive: Boolean(row.is_active),
      createdAt: row.created_at,
    };
  }
}
