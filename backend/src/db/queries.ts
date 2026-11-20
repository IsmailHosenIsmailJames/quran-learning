import { AudioEntry, Reciter, AdminUser, CustomLessonItem, CreateCustomLessonItemInput } from '../types';

export class DbRepository {
  constructor(private db: D1Database) {}

  async initTables(): Promise<void> {
    const statements = [
      `CREATE TABLE IF NOT EXISTS lesson_custom_items (
        id TEXT PRIMARY KEY,
        track_id TEXT NOT NULL,
        lesson_id TEXT NOT NULL,
        item_id TEXT NOT NULL,
        arabic_indopak TEXT NOT NULL,
        arabic_uthmani TEXT NOT NULL,
        transliteration_bn TEXT NOT NULL,
        transliteration_en TEXT,
        tajweed_tag TEXT DEFAULT 'none',
        makhraj_zone_key TEXT,
        makhraj_title_bn TEXT,
        makhraj_title_en TEXT,
        makhraj_guide_bn TEXT,
        makhraj_guide_en TEXT,
        hint_bn TEXT,
        display_order INTEGER DEFAULT 999,
        created_by TEXT,
        created_at INTEGER,
        updated_at INTEGER
      );`,
      `CREATE INDEX IF NOT EXISTS idx_lesson_custom_items_lookup 
       ON lesson_custom_items(track_id, lesson_id);`,
      `CREATE TABLE IF NOT EXISTS audio_entries (
        id TEXT PRIMARY KEY,
        track_id TEXT NOT NULL,
        lesson_id TEXT NOT NULL,
        item_id TEXT NOT NULL,
        reciter_id TEXT NOT NULL,
        storage_key TEXT NOT NULL,
        url TEXT NOT NULL,
        version INTEGER DEFAULT 1,
        duration_ms INTEGER DEFAULT 0,
        file_bytes INTEGER DEFAULT 0,
        status TEXT DEFAULT 'published',
        uploaded_by TEXT,
        reviewed_by TEXT,
        created_at INTEGER,
        updated_at INTEGER
      );`,
      `CREATE INDEX IF NOT EXISTS idx_audio_entries_lookup 
       ON audio_entries(track_id, lesson_id, reciter_id);`,
      `CREATE TABLE IF NOT EXISTS reciters (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        style TEXT NOT NULL,
        bio TEXT,
        avatar_url TEXT,
        is_active INTEGER DEFAULT 1,
        created_at INTEGER
      );`,
      `CREATE TABLE IF NOT EXISTS admins (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        name TEXT,
        role TEXT DEFAULT 'qari',
        is_active INTEGER DEFAULT 1,
        created_at INTEGER
      );`
    ];

    for (const sql of statements) {
      try {
        await this.db.prepare(sql).run();
      } catch (e) {
        console.warn('initTables warning:', e);
      }
    }
  }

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

  async getCustomLessonItems(trackId: string, lessonId: string): Promise<CustomLessonItem[]> {
    try {
      const res = await this.db
        .prepare(
          'SELECT * FROM lesson_custom_items WHERE track_id = ? AND lesson_id = ? ORDER BY display_order ASC, created_at ASC'
        )
        .bind(trackId, lessonId)
        .all<any>();

      return (res.results || []).map((row) => ({
        id: row.id,
        trackId: row.track_id,
        lessonId: row.lesson_id,
        itemId: row.item_id,
        arabicIndopak: row.arabic_indopak,
        arabicUthmani: row.arabic_uthmani,
        transliterationBn: row.transliteration_bn,
        transliterationEn: row.transliteration_en,
        tajweedTag: row.tajweed_tag || 'none',
        makhrajZoneKey: row.makhraj_zone_key,
        makhrajTitleBn: row.makhraj_title_bn,
        makhrajTitleEn: row.makhraj_title_en,
        makhrajGuideBn: row.makhraj_guide_bn,
        makhrajGuideEn: row.makhraj_guide_en,
        hintBn: row.hint_bn,
        displayOrder: row.display_order,
        createdBy: row.created_by,
        createdAt: row.created_at,
        updatedAt: row.updated_at,
      }));
    } catch {
      await this.initTables();
      return [];
    }
  }

  async getAllCustomLessonItems(trackId: string): Promise<Record<string, CustomLessonItem[]>> {
    try {
      const res = await this.db
        .prepare(
          'SELECT * FROM lesson_custom_items WHERE track_id = ? ORDER BY lesson_id ASC, display_order ASC, created_at ASC'
        )
        .bind(trackId)
        .all<any>();

      const grouped: Record<string, CustomLessonItem[]> = {};
      for (const row of (res.results || [])) {
        const item: CustomLessonItem = {
          id: row.id,
          trackId: row.track_id,
          lessonId: row.lesson_id,
          itemId: row.item_id,
          arabicIndopak: row.arabic_indopak,
          arabicUthmani: row.arabic_uthmani,
          transliterationBn: row.transliteration_bn,
          transliterationEn: row.transliteration_en,
          tajweedTag: row.tajweed_tag || 'none',
          makhrajZoneKey: row.makhraj_zone_key,
          makhrajTitleBn: row.makhraj_title_bn,
          makhrajTitleEn: row.makhraj_title_en,
          makhrajGuideBn: row.makhraj_guide_bn,
          makhrajGuideEn: row.makhraj_guide_en,
          hintBn: row.hint_bn,
          displayOrder: row.display_order,
          createdBy: row.created_by,
          createdAt: row.created_at,
          updatedAt: row.updated_at,
        };
        if (!grouped[item.lessonId]) {
          grouped[item.lessonId] = [];
        }
        grouped[item.lessonId].push(item);
      }
      return grouped;
    } catch {
      await this.initTables();
      return {};
    }
  }

  async upsertCustomLessonItem(input: CreateCustomLessonItemInput): Promise<CustomLessonItem> {
    const now = Date.now();
    // Auto generate itemId if not provided (e.g. custom_1712345678)
    const itemId = input.itemId && input.itemId.trim().length > 0
      ? input.itemId.trim()
      : `custom_${Date.now()}_${Math.random().toString(36).substring(2, 6)}`;
    const id = `${input.trackId}:${input.lessonId}:${itemId}`;

    // Auto calculate display order if not provided
    let displayOrder = input.displayOrder;
    if (displayOrder === undefined || displayOrder === null) {
      const maxOrderRow = await this.db
        .prepare('SELECT MAX(display_order) as max_order FROM lesson_custom_items WHERE track_id = ? AND lesson_id = ?')
        .bind(input.trackId, input.lessonId)
        .first<{ max_order: number | null }>();
      displayOrder = (maxOrderRow?.max_order ?? 900) + 1;
    }

    const arabicUthmani = input.arabicUthmani && input.arabicUthmani.trim().length > 0
      ? input.arabicUthmani.trim()
      : input.arabicIndopak.trim();

    const sql = `
      INSERT INTO lesson_custom_items (
        id, track_id, lesson_id, item_id, arabic_indopak, arabic_uthmani,
        transliteration_bn, transliteration_en, tajweed_tag,
        makhraj_zone_key, makhraj_title_bn, makhraj_title_en,
        makhraj_guide_bn, makhraj_guide_en, hint_bn, display_order,
        created_by, created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        arabic_indopak = excluded.arabic_indopak,
        arabic_uthmani = excluded.arabic_uthmani,
        transliteration_bn = excluded.transliteration_bn,
        transliteration_en = excluded.transliteration_en,
        tajweed_tag = excluded.tajweed_tag,
        makhraj_zone_key = excluded.makhraj_zone_key,
        makhraj_title_bn = excluded.makhraj_title_bn,
        makhraj_title_en = excluded.makhraj_title_en,
        makhraj_guide_bn = excluded.makhraj_guide_bn,
        makhraj_guide_en = excluded.makhraj_guide_en,
        hint_bn = excluded.hint_bn,
        display_order = excluded.display_order,
        updated_at = excluded.updated_at
    `;

    await this.db
      .prepare(sql)
      .bind(
        id,
        input.trackId,
        input.lessonId,
        itemId,
        input.arabicIndopak.trim(),
        arabicUthmani,
        input.transliterationBn.trim(),
        input.transliterationEn || null,
        input.tajweedTag || 'none',
        input.makhrajZoneKey || null,
        input.makhrajTitleBn || null,
        input.makhrajTitleEn || null,
        input.makhrajGuideBn || null,
        input.makhrajGuideEn || null,
        input.hintBn || null,
        displayOrder,
        input.createdBy || 'anonymous_qari',
        now,
        now
      )
      .run();

    return {
      id,
      trackId: input.trackId,
      lessonId: input.lessonId,
      itemId,
      arabicIndopak: input.arabicIndopak.trim(),
      arabicUthmani,
      transliterationBn: input.transliterationBn.trim(),
      transliterationEn: input.transliterationEn,
      tajweedTag: input.tajweedTag || 'none',
      makhrajZoneKey: input.makhrajZoneKey,
      makhrajTitleBn: input.makhrajTitleBn,
      makhrajTitleEn: input.makhrajTitleEn,
      makhrajGuideBn: input.makhrajGuideBn,
      makhrajGuideEn: input.makhrajGuideEn,
      hintBn: input.hintBn,
      displayOrder,
      createdBy: input.createdBy || 'anonymous_qari',
      createdAt: now,
      updatedAt: now,
    };
  }

  async deleteCustomLessonItem(trackId: string, lessonId: string, itemId: string): Promise<boolean> {
    const id = `${trackId}:${lessonId}:${itemId}`;
    const res = await this.db
      .prepare('DELETE FROM lesson_custom_items WHERE id = ? OR (track_id = ? AND lesson_id = ? AND item_id = ?)')
      .bind(id, trackId, lessonId, itemId)
      .run();

    return Boolean(res.meta.changes > 0);
  }
}
