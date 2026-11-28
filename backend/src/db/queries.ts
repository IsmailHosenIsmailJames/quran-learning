import {
  AdminUser,
  AudioEntry,
  AuditLogEntry,
  ContentReport,
  CreateCustomLessonItemInput,
  CreateLessonInput,
  CustomLessonItem,
  DynamicLesson,
  DynamicTrack,
  LessonManifestSummary,
  LessonPublicationStatus,
  Reciter,
  ReciterApprovedLesson,
  ReciterLessonPublication,
  ReciterRecordedLesson,
  ReciterVisibility,
  ScholarApplication,
  StaffRole,
} from '../types';
import { AUTHENTIC_TAJWEED_RULES, TajweedRule } from '../data/tajweedRules';
import { BUILTIN_LESSONS } from '../data/builtinCurriculum';

export class DbRepository {
  private static schemaReady = new WeakMap<D1Database, Promise<void>>();

  static ensureSchemaOnce(db: D1Database): Promise<void> {
    let pending = DbRepository.schemaReady.get(db);
    if (!pending) {
      pending = new DbRepository(db).initTables().catch((err) => {
        DbRepository.schemaReady.delete(db);
        throw err;
      });
      DbRepository.schemaReady.set(db, pending);
    }
    return pending;
  }

  constructor(private db: D1Database) {}

  async initTables(): Promise<void> {
    const createStatements = [
      `CREATE TABLE IF NOT EXISTS tracks (
        track_id TEXT PRIMARY KEY,
        title_bn TEXT NOT NULL,
        title_en TEXT NOT NULL,
        description_bn TEXT,
        description_en TEXT,
        level TEXT DEFAULT 'beginner',
        icon_key TEXT,
        order_index INTEGER DEFAULT 10,
        is_active INTEGER DEFAULT 1,
        is_bundled INTEGER DEFAULT 0,
        created_by TEXT,
        created_at INTEGER,
        updated_at INTEGER
      );`,
      `CREATE TABLE IF NOT EXISTS lessons (
        id TEXT PRIMARY KEY,
        track_id TEXT NOT NULL,
        lesson_id TEXT NOT NULL,
        order_index INTEGER NOT NULL,
        title_bn TEXT NOT NULL,
        title_en TEXT NOT NULL,
        subtitle_bn TEXT,
        subtitle_en TEXT,
        rule_summary_bn TEXT,
        rule_summary_en TEXT,
        detailed_guide_bn TEXT,
        scholar_notes_bn TEXT,
        lesson_type TEXT DEFAULT 'alphabet_grid',
        grid_columns INTEGER DEFAULT 4,
        intro_audio_url TEXT,
        intro_audio_key TEXT,
        status TEXT DEFAULT 'published',
        is_custom INTEGER DEFAULT 1,
        created_by TEXT,
        reviewed_by TEXT,
        created_at INTEGER,
        updated_at INTEGER
      );`,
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
        vowel_category TEXT,
        breakdown_components_json TEXT,
        forms_json TEXT,
        tajweed_explanation_bn TEXT,
        makhraj_zone_key TEXT,
        makhraj_title_bn TEXT,
        makhraj_title_en TEXT,
        makhraj_guide_bn TEXT,
        makhraj_guide_en TEXT,
        hint_bn TEXT,
        display_order INTEGER DEFAULT 999,
        status TEXT DEFAULT 'published',
        is_deleted INTEGER DEFAULT 0,
        created_by TEXT,
        created_at INTEGER,
        updated_at INTEGER
      );`,
      `CREATE TABLE IF NOT EXISTS audio_entries (
        id TEXT PRIMARY KEY,
        track_id TEXT NOT NULL,
        lesson_id TEXT NOT NULL,
        item_id TEXT NOT NULL,
        reciter_id TEXT NOT NULL DEFAULT 'default',
        storage_key TEXT NOT NULL,
        url TEXT NOT NULL,
        version INTEGER DEFAULT 1,
        duration_ms INTEGER DEFAULT 0,
        file_bytes INTEGER DEFAULT 0,
        content_type TEXT DEFAULT 'audio/mp4',
        status TEXT DEFAULT 'published',
        uploaded_by TEXT,
        reviewed_by TEXT,
        review_notes TEXT,
        waveform_json TEXT,
        created_at INTEGER,
        updated_at INTEGER
      );`,
      `CREATE TABLE IF NOT EXISTS reciters (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        name_en TEXT,
        title TEXT,
        style TEXT DEFAULT 'teacher',
        qiraat TEXT DEFAULT 'Hafs an Asim',
        bio TEXT,
        qualification TEXT,
        avatar_url TEXT,
        owner_email TEXT,
        owner_uid TEXT,
        visibility TEXT DEFAULT 'private',
        join_code TEXT,
        language TEXT DEFAULT 'bn',
        country TEXT,
        gender TEXT,
        sample_audio_url TEXT,
        storage_bytes_used INTEGER DEFAULT 0,
        is_active INTEGER DEFAULT 1,
        is_default INTEGER DEFAULT 0,
        created_at INTEGER,
        updated_at INTEGER
      );`,
      `CREATE TABLE IF NOT EXISTS reciter_lesson_publications (
        id TEXT PRIMARY KEY,
        reciter_id TEXT NOT NULL,
        track_id TEXT NOT NULL,
        lesson_id TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'private',
        item_count INTEGER DEFAULT 0,
        required_item_count INTEGER DEFAULT 0,
        needs_recheck INTEGER DEFAULT 0,
        submitted_at INTEGER,
        reviewed_by TEXT,
        reviewed_at INTEGER,
        review_notes TEXT,
        updated_at INTEGER NOT NULL
      );`,
      `CREATE TABLE IF NOT EXISTS content_reports (
        id TEXT PRIMARY KEY,
        reciter_id TEXT NOT NULL,
        track_id TEXT,
        lesson_id TEXT,
        item_id TEXT,
        reason TEXT NOT NULL,
        details TEXT,
        reporter_hint TEXT,
        status TEXT DEFAULT 'open',
        reviewed_by TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );`,
      `CREATE TABLE IF NOT EXISTS admins (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        name TEXT,
        role TEXT DEFAULT 'qari',
        passcode_hash TEXT,
        qualification TEXT,
        linked_reciter_id TEXT DEFAULT 'default',
        is_active INTEGER DEFAULT 1,
        created_at INTEGER,
        updated_at INTEGER
      );`,
      `CREATE TABLE IF NOT EXISTS tajweed_rules (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        title_bn TEXT NOT NULL,
        title_en TEXT NOT NULL,
        arabic_letters TEXT,
        summary_bn TEXT NOT NULL,
        summary_en TEXT,
        detailed_guide_bn TEXT,
        examples_json TEXT,
        related_lesson_id TEXT,
        color_hex TEXT,
        order_index INTEGER DEFAULT 100,
        audio_url TEXT,
        updated_by TEXT,
        updated_at INTEGER
      );`,
      `CREATE TABLE IF NOT EXISTS auth_sessions (
        token_hash TEXT PRIMARY KEY,
        admin_id TEXT NOT NULL,
        email TEXT NOT NULL,
        role TEXT NOT NULL,
        expires_at INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      );`,
      `CREATE TABLE IF NOT EXISTS scholar_applications (
        id TEXT PRIMARY KEY,
        email TEXT NOT NULL,
        name TEXT NOT NULL,
        qualification TEXT,
        phone TEXT,
        bio TEXT,
        requested_role TEXT DEFAULT 'qari',
        status TEXT DEFAULT 'pending',
        reviewed_by TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );`,
      `CREATE TABLE IF NOT EXISTS learner_progress (
        learner_id TEXT PRIMARY KEY,
        progress_json TEXT NOT NULL,
        streak_days INTEGER DEFAULT 0,
        total_xp INTEGER DEFAULT 0,
        last_practice_date TEXT,
        sync_key_hash TEXT,
        updated_at INTEGER NOT NULL
      );`,
      `CREATE TABLE IF NOT EXISTS audit_logs (
        id TEXT PRIMARY KEY,
        actor_email TEXT NOT NULL,
        actor_role TEXT NOT NULL,
        action TEXT NOT NULL,
        target_type TEXT NOT NULL,
        target_id TEXT NOT NULL,
        details_json TEXT,
        created_at INTEGER NOT NULL
      );`,
      `CREATE TABLE IF NOT EXISTS app_config (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      );`,
    ];

    for (const sql of createStatements) {
      try {
        await this.db.prepare(sql).run();
      } catch (e) {
        console.warn('initTables statement warning:', e);
      }
    }

    const alterStatements = [
      `ALTER TABLE admins ADD COLUMN passcode_hash TEXT;`,
      `ALTER TABLE admins ADD COLUMN qualification TEXT;`,
      `ALTER TABLE admins ADD COLUMN linked_reciter_id TEXT DEFAULT 'default';`,
      `ALTER TABLE admins ADD COLUMN updated_at INTEGER;`,
      `ALTER TABLE reciters ADD COLUMN name_en TEXT;`,
      `ALTER TABLE reciters ADD COLUMN title TEXT;`,
      `ALTER TABLE reciters ADD COLUMN qiraat TEXT DEFAULT 'Hafs an Asim';`,
      `ALTER TABLE reciters ADD COLUMN qualification TEXT;`,
      `ALTER TABLE reciters ADD COLUMN is_default INTEGER DEFAULT 0;`,
      `ALTER TABLE reciters ADD COLUMN owner_email TEXT;`,
      `ALTER TABLE reciters ADD COLUMN owner_uid TEXT;`,
      `ALTER TABLE reciters ADD COLUMN visibility TEXT DEFAULT 'private';`,
      `ALTER TABLE reciters ADD COLUMN join_code TEXT;`,
      `ALTER TABLE reciters ADD COLUMN language TEXT DEFAULT 'bn';`,
      `ALTER TABLE reciters ADD COLUMN country TEXT;`,
      `ALTER TABLE reciters ADD COLUMN gender TEXT;`,
      `ALTER TABLE reciters ADD COLUMN sample_audio_url TEXT;`,
      `ALTER TABLE reciters ADD COLUMN storage_bytes_used INTEGER DEFAULT 0;`,
      `ALTER TABLE reciters ADD COLUMN updated_at INTEGER;`,
      `ALTER TABLE audio_entries ADD COLUMN content_type TEXT DEFAULT 'audio/mp4';`,
      `ALTER TABLE audio_entries ADD COLUMN review_notes TEXT;`,
      `ALTER TABLE audio_entries ADD COLUMN waveform_json TEXT;`,
      `ALTER TABLE lesson_custom_items ADD COLUMN vowel_category TEXT;`,
      `ALTER TABLE lesson_custom_items ADD COLUMN breakdown_components_json TEXT;`,
      `ALTER TABLE lesson_custom_items ADD COLUMN forms_json TEXT;`,
      `ALTER TABLE lesson_custom_items ADD COLUMN tajweed_explanation_bn TEXT;`,
      `ALTER TABLE lesson_custom_items ADD COLUMN status TEXT DEFAULT 'published';`,
      `ALTER TABLE lesson_custom_items ADD COLUMN is_deleted INTEGER DEFAULT 0;`,
      `ALTER TABLE learner_progress ADD COLUMN sync_key_hash TEXT;`,
    ];

    for (const sql of alterStatements) {
      try {
        await this.db.prepare(sql).run();
      } catch {
        // Column already exists on production table
      }
    }

    const indexStatements = [
      `CREATE INDEX IF NOT EXISTS idx_lessons_track_order ON lessons(track_id, order_index);`,
      `CREATE INDEX IF NOT EXISTS idx_lesson_custom_items_lookup ON lesson_custom_items(track_id, lesson_id);`,
      `CREATE INDEX IF NOT EXISTS idx_audio_entries_lookup ON audio_entries(track_id, lesson_id, reciter_id);`,
      `CREATE INDEX IF NOT EXISTS idx_audio_entries_status ON audio_entries(status);`,
      `CREATE INDEX IF NOT EXISTS idx_reciters_visibility ON reciters(visibility, is_active);`,
      `CREATE INDEX IF NOT EXISTS idx_reciters_join_code ON reciters(join_code);`,
      `CREATE INDEX IF NOT EXISTS idx_pub_reciter_status ON reciter_lesson_publications(reciter_id, status);`,
      `CREATE INDEX IF NOT EXISTS idx_pub_lesson_status ON reciter_lesson_publications(track_id, lesson_id, status);`,
      `CREATE INDEX IF NOT EXISTS idx_reports_status ON content_reports(status, created_at);`,
      `CREATE INDEX IF NOT EXISTS idx_auth_sessions_email ON auth_sessions(email);`,
    ];

    for (const sql of indexStatements) {
      try {
        await this.db.prepare(sql).run();
      } catch (e) {
        console.warn('initTables index warning:', e);
      }
    }

    try {
      await this.db
        .prepare(
          `UPDATE reciters SET visibility = 'public_verified', is_default = 1 WHERE id = 'default' AND (visibility IS NULL OR visibility = 'private')`
        )
        .run();
    } catch {
      // Ignore if reciters table has no default row yet
    }
  }

  // ─── Audio & Manifests ──────────────────────────────────────────────────────

  private mapAudioRow(row: any): AudioEntry {
    return {
      id: row.id,
      trackId: row.track_id,
      lessonId: row.lesson_id,
      itemId: row.item_id,
      reciterId: row.reciter_id || 'default',
      storageKey: row.storage_key,
      url: row.url,
      version: Number(row.version ?? 1),
      durationMs: Number(row.duration_ms ?? 0),
      fileBytes: Number(row.file_bytes ?? 0),
      contentType: row.content_type || 'audio/mp4',
      status: row.status || 'published',
      uploadedBy: row.uploaded_by || undefined,
      reviewedBy: row.reviewed_by || undefined,
      reviewNotes: row.review_notes || undefined,
      waveformJson: row.waveform_json || undefined,
      createdAt: Number(row.created_at ?? 0),
      updatedAt: Number(row.updated_at ?? 0),
    };
  }

  async getManifestForLesson(
    trackId: string,
    lessonId: string,
    reciterId: string = 'default',
    includePending: boolean = false
  ): Promise<Record<string, AudioEntry>> {
    const query = includePending
      ? `SELECT * FROM audio_entries
         WHERE track_id = ? AND lesson_id = ? AND reciter_id = ?
           AND status IN ('published', 'pending_review', 'draft')
         ORDER BY item_id ASC`
      : `SELECT * FROM audio_entries
         WHERE track_id = ? AND lesson_id = ? AND reciter_id = ? AND status = 'published'
         ORDER BY item_id ASC`;

    const res = await this.db.prepare(query).bind(trackId, lessonId, reciterId).all<any>();
    const result: Record<string, AudioEntry> = {};
    for (const row of res.results || []) {
      result[row.item_id] = this.mapAudioRow(row);
    }
    return result;
  }

  async getTrackManifestSummary(
    trackId: string,
    reciterId: string = 'default'
  ): Promise<Record<string, LessonManifestSummary>> {
    const res = await this.db
      .prepare(
        `SELECT
           lesson_id,
           SUM(CASE WHEN status = 'published' AND item_id != '__lesson_intro__' THEN 1 ELSE 0 END) AS published_count,
           SUM(CASE WHEN status = 'pending_review' AND item_id != '__lesson_intro__' THEN 1 ELSE 0 END) AS pending_count,
           COALESCE(SUM(CASE WHEN status = 'published' THEN duration_ms ELSE 0 END), 0) AS total_duration_ms
         FROM audio_entries
         WHERE track_id = ? AND reciter_id = ?
         GROUP BY lesson_id`
      )
      .bind(trackId, reciterId)
      .all<any>();

    const summary: Record<string, LessonManifestSummary> = {};
    for (const row of res.results || []) {
      summary[row.lesson_id] = {
        lessonId: row.lesson_id,
        publishedCount: Number(row.published_count ?? 0),
        pendingCount: Number(row.pending_count ?? 0),
        totalDurationMs: Number(row.total_duration_ms ?? 0),
      };
    }
    return summary;
  }

  async getAudioEntry(
    trackId: string,
    lessonId: string,
    itemId: string,
    reciterId: string = 'default'
  ): Promise<AudioEntry | null> {
    const row = await this.db
      .prepare(
        `SELECT * FROM audio_entries
         WHERE track_id = ? AND lesson_id = ? AND item_id = ? AND reciter_id = ?
         LIMIT 1`
      )
      .bind(trackId, lessonId, itemId, reciterId)
      .first<any>();

    return row ? this.mapAudioRow(row) : null;
  }

  async upsertAudioEntry(entry: {
    trackId: string;
    lessonId: string;
    itemId: string;
    reciterId: string;
    storageKey: string;
    url: string;
    version: number;
    durationMs: number;
    fileBytes: number;
    contentType?: string;
    status: 'draft' | 'pending_review' | 'published';
    uploadedBy: string;
  }): Promise<AudioEntry> {
    const existing = await this.getAudioEntry(
      entry.trackId,
      entry.lessonId,
      entry.itemId,
      entry.reciterId
    );
    const now = Date.now();
    const id = `${entry.trackId}:${entry.lessonId}:${entry.itemId}:${entry.reciterId}`;

    const sql = `
      INSERT INTO audio_entries (
        id, track_id, lesson_id, item_id, reciter_id, storage_key,
        url, version, duration_ms, file_bytes, content_type, status,
        uploaded_by, created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        storage_key = excluded.storage_key,
        url = excluded.url,
        version = excluded.version,
        duration_ms = excluded.duration_ms,
        file_bytes = excluded.file_bytes,
        content_type = excluded.content_type,
        status = excluded.status,
        uploaded_by = excluded.uploaded_by,
        reviewed_by = NULL,
        review_notes = NULL,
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
        entry.version,
        entry.durationMs,
        entry.fileBytes,
        entry.contentType || 'audio/mp4',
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
      version: entry.version,
      durationMs: entry.durationMs,
      fileBytes: entry.fileBytes,
      contentType: entry.contentType || 'audio/mp4',
      status: entry.status,
      uploadedBy: entry.uploadedBy,
      createdAt: existing ? existing.createdAt : now,
      updatedAt: now,
    };
  }

  async listPendingAudio(limit: number = 100): Promise<AudioEntry[]> {
    const res = await this.db
      .prepare(
        `SELECT * FROM audio_entries
         WHERE status = 'pending_review'
         ORDER BY updated_at DESC
         LIMIT ?`
      )
      .bind(limit)
      .all<any>();
    return (res.results || []).map((row) => this.mapAudioRow(row));
  }

  async updateAudioStatus(
    trackId: string,
    lessonId: string,
    itemId: string,
    reciterId: string,
    status: 'published' | 'rejected' | 'archived',
    reviewedBy: string,
    reviewNotes?: string
  ): Promise<AudioEntry | null> {
    const now = Date.now();
    await this.db
      .prepare(
        `UPDATE audio_entries
         SET status = ?, reviewed_by = ?, review_notes = ?, updated_at = ?
         WHERE track_id = ? AND lesson_id = ? AND item_id = ? AND reciter_id = ?`
      )
      .bind(status, reviewedBy, reviewNotes || null, now, trackId, lessonId, itemId, reciterId)
      .run();

    return this.getAudioEntry(trackId, lessonId, itemId, reciterId);
  }

  async deleteAudioEntry(
    trackId: string,
    lessonId: string,
    itemId: string,
    reciterId: string
  ): Promise<boolean> {
    const res = await this.db
      .prepare(
        `DELETE FROM audio_entries
         WHERE track_id = ? AND lesson_id = ? AND item_id = ? AND reciter_id = ?`
      )
      .bind(trackId, lessonId, itemId, reciterId)
      .run();
    return Boolean((res.meta?.changes ?? 0) > 0);
  }

  // ─── Reciters & Teacher Multi-Tenancy ───────────────────────────────────────

  private mapReciterRow(row: any, options?: { omitPrivate?: boolean }): Reciter {
    const isDefault = Boolean(row.is_default || row.id === 'default');
    const visibility: ReciterVisibility = isDefault
      ? 'public_verified'
      : ((row.visibility as ReciterVisibility) || (row.owner_email ? 'private' : 'public_verified'));
    const omitPrivate = Boolean(options?.omitPrivate);

    return {
      id: row.id,
      name: row.name,
      nameEn: row.name_en || undefined,
      title: row.title || undefined,
      style: row.style || 'teacher',
      qiraat: row.qiraat || 'Hafs an Asim',
      bio: row.bio || undefined,
      qualification: row.qualification || undefined,
      avatarUrl: row.avatar_url || undefined,
      ownerEmail: omitPrivate ? undefined : row.owner_email || undefined,
      visibility,
      joinCode: omitPrivate ? undefined : row.join_code || undefined,
      language: row.language || 'bn',
      country: row.country || undefined,
      gender: row.gender || undefined,
      sampleAudioUrl: row.sample_audio_url || undefined,
      isActive: Boolean(row.is_active),
      isDefault,
      recordingCount: row.recording_count !== undefined ? Number(row.recording_count ?? 0) : undefined,
      approvedLessonCount:
        row.approved_lesson_count !== undefined ? Number(row.approved_lesson_count ?? 0) : undefined,
      storageBytesUsed:
        row.storage_bytes_used !== undefined ? Number(row.storage_bytes_used ?? 0) : undefined,
      createdAt: Number(row.created_at ?? 0),
      updatedAt: row.updated_at ? Number(row.updated_at) : undefined,
    };
  }

  async generateUniqueJoinCode(): Promise<string> {
    const alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
    for (let attempt = 0; attempt < 15; attempt++) {
      const bytes = new Uint8Array(4);
      crypto.getRandomValues(bytes);
      let suffix = '';
      for (let i = 0; i < bytes.length; i++) {
        suffix += alphabet[bytes[i] % alphabet.length];
      }
      const candidate = `USTAD-${suffix}`;
      const existing = await this.db
        .prepare('SELECT id FROM reciters WHERE UPPER(join_code) = ? LIMIT 1')
        .bind(candidate)
        .first<{ id: string }>();
      if (!existing) return candidate;
    }
    return `USTAD-${crypto.randomUUID().slice(0, 6).toUpperCase()}`;
  }

  async listReciters(includeInactive: boolean = false): Promise<Reciter[]> {
    const sql = includeInactive
      ? `SELECT r.*, COUNT(DISTINCT a.id) AS recording_count,
                COUNT(DISTINCT CASE WHEN p.status = 'approved' THEN p.id END) AS approved_lesson_count
         FROM reciters r
         LEFT JOIN audio_entries a ON a.reciter_id = r.id AND a.status = 'published'
         LEFT JOIN reciter_lesson_publications p ON p.reciter_id = r.id
         GROUP BY r.id
         ORDER BY r.is_default DESC, r.created_at ASC`
      : `SELECT r.*, COUNT(DISTINCT a.id) AS recording_count,
                COUNT(DISTINCT CASE WHEN p.status = 'approved' THEN p.id END) AS approved_lesson_count
         FROM reciters r
         LEFT JOIN audio_entries a ON a.reciter_id = r.id AND a.status = 'published'
         LEFT JOIN reciter_lesson_publications p ON p.reciter_id = r.id
         WHERE r.is_active = 1
         GROUP BY r.id
         ORDER BY r.is_default DESC, r.created_at ASC`;

    const res = await this.db.prepare(sql).all<any>();
    return (res.results || []).map((row) => this.mapReciterRow(row));
  }

  async listPublicReciters(filters?: {
    query?: string;
    trackId?: string;
    lessonId?: string;
    language?: string;
  }): Promise<Reciter[]> {
    const res = await this.db
      .prepare(
        `SELECT r.*,
                COUNT(DISTINCT CASE WHEN a.status = 'published' THEN a.id END) AS recording_count,
                MIN(CASE WHEN a.status = 'published' THEN a.url END) AS fallback_sample_url
         FROM reciters r
         LEFT JOIN audio_entries a ON a.reciter_id = r.id
         WHERE r.is_active = 1
           AND (
             r.is_default = 1
             OR r.id = 'default'
             OR r.visibility = 'public_verified'
           )
         GROUP BY r.id
         ORDER BY r.is_default DESC, recording_count DESC, r.created_at ASC`
      )
      .all<any>();

    const pubRes = await this.db
      .prepare(
        `SELECT reciter_id, track_id, lesson_id, item_count
         FROM reciter_lesson_publications
         WHERE status = 'approved'`
      )
      .all<any>();

    const approvedByReciter = new Map<string, ReciterApprovedLesson[]>();
    for (const p of pubRes.results || []) {
      const list = approvedByReciter.get(p.reciter_id) || [];
      list.push({
        trackId: p.track_id,
        lessonId: p.lesson_id,
        itemCount: Number(p.item_count ?? 0),
      });
      approvedByReciter.set(p.reciter_id, list);
    }

    const q = (filters?.query || '').trim().toLowerCase();
    const filterTrack = (filters?.trackId || '').trim();
    const filterLesson = (filters?.lessonId || '').trim();
    const filterLang = (filters?.language || '').trim().toLowerCase();

    const mapped: Reciter[] = [];
    for (const row of res.results || []) {
      const reciter = this.mapReciterRow(row, { omitPrivate: true });
      const approvedLessons = approvedByReciter.get(reciter.id) || [];
      reciter.approvedLessons = approvedLessons;
      reciter.approvedLessonCount = approvedLessons.length;
      if (!reciter.sampleAudioUrl && row.fallback_sample_url) {
        reciter.sampleAudioUrl = row.fallback_sample_url;
      }

      if (filterLang && (reciter.language || 'bn').toLowerCase() !== filterLang && !reciter.isDefault) {
        continue;
      }

      if (filterLesson && !reciter.isDefault) {
        const hasLesson = approvedLessons.some(
          (l) => l.lessonId === filterLesson && (!filterTrack || l.trackId === filterTrack)
        );
        if (!hasLesson) continue;
      } else if (filterTrack && !reciter.isDefault) {
        const hasTrack = approvedLessons.some((l) => l.trackId === filterTrack);
        if (!hasTrack) continue;
      }

      if (q) {
        const hay = [
          reciter.name,
          reciter.nameEn || '',
          reciter.title || '',
          reciter.qualification || '',
          reciter.country || '',
          reciter.bio || '',
        ]
          .join(' ')
          .toLowerCase();
        if (!hay.includes(q)) continue;
      }

      mapped.push(reciter);
    }

    return mapped;
  }

  async getReciterById(id: string): Promise<Reciter | null> {
    const row = await this.db
      .prepare('SELECT * FROM reciters WHERE id = ? LIMIT 1')
      .bind(id)
      .first<any>();
    return row ? this.mapReciterRow(row) : null;
  }

  async getReciterByJoinCode(code: string): Promise<Reciter | null> {
    const clean = code.trim().toUpperCase();
    if (!clean) return null;
    const row = await this.db
      .prepare(
        `SELECT r.*, COUNT(DISTINCT a.id) AS recording_count
         FROM reciters r
         LEFT JOIN audio_entries a ON a.reciter_id = r.id AND a.status = 'published'
         WHERE UPPER(r.join_code) = ? AND r.is_active = 1 AND COALESCE(r.visibility, 'private') != 'suspended'
         GROUP BY r.id
         LIMIT 1`
      )
      .bind(clean)
      .first<any>();
    if (!row) return null;
    const reciter = this.mapReciterRow(row);
    // Strip ownerEmail for public join resolution while keeping joinCode + recordedLessons
    reciter.ownerEmail = undefined;
    reciter.recordedLessons = await this.getReciterRecordedLessons(reciter.id, true);
    return reciter;
  }

  async upsertReciter(input: {
    id?: string;
    name: string;
    nameEn?: string;
    title?: string;
    style?: string;
    qiraat?: string;
    bio?: string;
    qualification?: string;
    avatarUrl?: string;
    ownerEmail?: string;
    ownerUid?: string;
    visibility?: ReciterVisibility;
    joinCode?: string;
    language?: string;
    country?: string;
    gender?: string;
    isDefault?: boolean;
  }): Promise<Reciter> {
    const now = Date.now();
    const id =
      input.id && input.id.trim().length > 0
        ? input.id.trim().toLowerCase().replace(/[^a-z0-9_-]/g, '_')
        : `qari_${now}_${crypto.randomUUID().slice(0, 4)}`;

    if (input.isDefault) {
      await this.db.prepare('UPDATE reciters SET is_default = 0').run();
    }

    const existing = await this.getReciterById(id);
    const joinCode =
      input.joinCode ||
      existing?.joinCode ||
      (id === 'default' ? null : await this.generateUniqueJoinCode());
    const visibility: ReciterVisibility =
      input.isDefault || id === 'default'
        ? 'public_verified'
        : input.visibility || existing?.visibility || 'public_verified';

    await this.db
      .prepare(
        `INSERT INTO reciters (
           id, name, name_en, title, style, qiraat, bio, qualification, avatar_url,
           owner_email, owner_uid, visibility, join_code, language, country, gender,
           is_active, is_default, created_at, updated_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?, ?)
         ON CONFLICT(id) DO UPDATE SET
           name = excluded.name,
           name_en = excluded.name_en,
           title = excluded.title,
           style = excluded.style,
           qiraat = excluded.qiraat,
           bio = excluded.bio,
           qualification = excluded.qualification,
           avatar_url = excluded.avatar_url,
           owner_email = COALESCE(excluded.owner_email, reciters.owner_email),
           owner_uid = COALESCE(excluded.owner_uid, reciters.owner_uid),
           visibility = excluded.visibility,
           join_code = COALESCE(reciters.join_code, excluded.join_code),
           language = COALESCE(excluded.language, reciters.language),
           country = COALESCE(excluded.country, reciters.country),
           gender = COALESCE(excluded.gender, reciters.gender),
           is_active = 1,
           is_default = excluded.is_default,
           updated_at = excluded.updated_at`
      )
      .bind(
        id,
        input.name.trim(),
        input.nameEn || null,
        input.title || null,
        input.style || 'teacher',
        input.qiraat || 'Hafs an Asim',
        input.bio || null,
        input.qualification || null,
        input.avatarUrl || null,
        input.ownerEmail || null,
        input.ownerUid || null,
        visibility,
        joinCode,
        input.language || 'bn',
        input.country || null,
        input.gender || null,
        input.isDefault ? 1 : 0,
        existing?.createdAt || now,
        now
      )
      .run();

    const saved = await this.getReciterById(id);
    return saved!;
  }

  async updateReciterProfile(
    reciterId: string,
    patch: {
      name?: string;
      nameEn?: string;
      title?: string;
      style?: string;
      qiraat?: string;
      bio?: string;
      qualification?: string;
      language?: string;
      country?: string;
      gender?: string;
      avatarUrl?: string;
    }
  ): Promise<Reciter | null> {
    const existing = await this.getReciterById(reciterId);
    if (!existing) return null;
    const now = Date.now();
    const updatedName =
      patch.name !== undefined ? patch.name.trim() || existing.name : existing.name;
    const updatedNameEn =
      patch.nameEn !== undefined
        ? patch.nameEn.trim() || null
        : patch.name !== undefined
          ? updatedName
          : existing.nameEn || null;

    await this.db
      .prepare(
        `UPDATE reciters
         SET name = ?, name_en = ?, title = ?, style = ?, qiraat = ?,
             bio = ?, qualification = ?, language = ?, country = ?, gender = ?,
             avatar_url = ?, updated_at = ?
         WHERE id = ?`
      )
      .bind(
        updatedName,
        updatedNameEn,
        patch.title !== undefined ? patch.title.trim() || null : existing.title || null,
        patch.style !== undefined ? patch.style.trim() || existing.style : existing.style,
        patch.qiraat !== undefined ? patch.qiraat.trim() || 'Hafs an Asim' : existing.qiraat || 'Hafs an Asim',
        patch.bio !== undefined ? patch.bio.trim() || null : existing.bio || null,
        patch.qualification !== undefined ? patch.qualification.trim() || null : existing.qualification || null,
        patch.language !== undefined ? patch.language.trim() || 'bn' : existing.language || 'bn',
        patch.country !== undefined ? patch.country.trim() || null : existing.country || null,
        patch.gender !== undefined ? patch.gender.trim() || null : existing.gender || null,
        patch.avatarUrl !== undefined ? patch.avatarUrl.trim() || null : existing.avatarUrl || null,
        now,
        reciterId
      )
      .run();

    if (patch.name !== undefined && patch.name.trim().length > 0) {
      await this.db
        .prepare('UPDATE admins SET name = ?, updated_at = ? WHERE linked_reciter_id = ?')
        .bind(updatedName, now, reciterId)
        .run();
    }

    return this.getReciterById(reciterId);
  }

  deriveReadableNameFromEmail(email: string): string {
    const localPart = email.trim().toLowerCase().split('@')[0] || '';
    const cleaned = localPart.replace(/\d+$/g, '').replace(/[._+-]+/g, ' ').trim();
    if (!cleaned) {
      return localPart || 'Teacher';
    }
    return cleaned
      .split(/\s+/)
      .filter(Boolean)
      .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
      .join(' ');
  }

  async rotateReciterJoinCode(reciterId: string): Promise<string | null> {
    const existing = await this.getReciterById(reciterId);
    if (!existing || existing.isDefault) return null;
    const nextCode = await this.generateUniqueJoinCode();
    await this.db
      .prepare('UPDATE reciters SET join_code = ?, updated_at = ? WHERE id = ?')
      .bind(nextCode, Date.now(), reciterId)
      .run();
    return nextCode;
  }

  async findOrProvisionGoogleTeacher(input: {
    email: string;
    uid?: string;
    name?: string;
    avatarUrl?: string;
  }): Promise<{ user: AdminUser; reciter: Reciter; isNewProfile: boolean }> {
    const email = input.email.trim().toLowerCase();
    const fallbackName = (input.name || '').trim() || this.deriveReadableNameFromEmail(email);
    const existingAny = await this.db
      .prepare('SELECT * FROM admins WHERE LOWER(email) = ? LIMIT 1')
      .bind(email)
      .first<any>();

    if (existingAny) {
      if (!existingAny.is_active) {
        throw new Error('This teacher account has been deactivated by an administrator.');
      }
      const user = this.mapAdminRow(existingAny);
      let reciter = user.linkedReciterId ? await this.getReciterById(user.linkedReciterId) : null;
      let isNewProfile = false;
      if (!reciter) {
        const displayName = input.name?.trim() || user.name || fallbackName;
        const joinCode = await this.generateUniqueJoinCode();
        reciter = await this.upsertReciter({
          id: `teacher_${crypto.randomUUID().replace(/-/g, '').slice(0, 10)}`,
          name: displayName,
          nameEn: displayName,
          style: 'teacher',
          avatarUrl: input.avatarUrl,
          ownerEmail: email,
          ownerUid: input.uid,
          visibility: 'private',
          joinCode,
        });
        await this.db
          .prepare('UPDATE admins SET linked_reciter_id = ?, name = COALESCE(NULLIF(name, \'\'), ?), updated_at = ? WHERE id = ?')
          .bind(reciter.id, displayName, Date.now(), user.id)
          .run();
        user.linkedReciterId = reciter.id;
        if (!user.name) user.name = displayName;
        isNewProfile = true;
      } else {
        if ((!user.name || !user.name.trim()) && input.name?.trim()) {
          await this.db
            .prepare('UPDATE admins SET name = ?, updated_at = ? WHERE id = ?')
            .bind(input.name.trim(), Date.now(), user.id)
            .run();
          user.name = input.name.trim();
        }
        if (!reciter.joinCode && !reciter.isDefault) {
          const nextCode = await this.rotateReciterJoinCode(reciter.id);
          if (nextCode) reciter.joinCode = nextCode;
        }
      }
      return { user, reciter, isNewProfile };
    }

    const displayName = fallbackName;
    const joinCode = await this.generateUniqueJoinCode();
    const reciterId = `teacher_${crypto.randomUUID().replace(/-/g, '').slice(0, 10)}`;
    const reciter = await this.upsertReciter({
      id: reciterId,
      name: displayName,
      nameEn: displayName,
      style: 'teacher',
      avatarUrl: input.avatarUrl,
      ownerEmail: email,
      ownerUid: input.uid,
      visibility: 'private',
      joinCode,
      language: 'bn',
    });

    const user = await this.upsertAdminUser({
      email,
      name: displayName,
      role: 'teacher',
      linkedReciterId: reciter.id,
    });

    return { user, reciter, isNewProfile: true };
  }

  async getReciterStorageBytes(reciterId: string): Promise<number> {
    const row = await this.db
      .prepare('SELECT COALESCE(SUM(file_bytes), 0) AS total_bytes FROM audio_entries WHERE reciter_id = ?')
      .bind(reciterId)
      .first<{ total_bytes: number }>();
    return Number(row?.total_bytes ?? 0);
  }

  async getReciterRecordedLessons(
    reciterId: string,
    onlyWithRecordings: boolean = false
  ): Promise<ReciterRecordedLesson[]> {
    const [countsRes, pubsRes] = await Promise.all([
      this.db
        .prepare(
          `SELECT track_id, lesson_id, COUNT(*) AS item_count
           FROM audio_entries
           WHERE reciter_id = ? AND status = 'published' AND item_id != '__lesson_intro__'
           GROUP BY track_id, lesson_id`
        )
        .bind(reciterId)
        .all<any>(),
      this.db
        .prepare(
          `SELECT track_id, lesson_id, status, review_notes
           FROM reciter_lesson_publications
           WHERE reciter_id = ?`
        )
        .bind(reciterId)
        .all<any>(),
    ]);

    const countMap = new Map<string, number>();
    for (const row of countsRes.results || []) {
      countMap.set(`${row.track_id}:${row.lesson_id}`, Number(row.item_count ?? 0));
    }

    const pubMap = new Map<string, { status: LessonPublicationStatus; reviewNotes?: string }>();
    for (const row of pubsRes.results || []) {
      pubMap.set(`${row.track_id}:${row.lesson_id}`, {
        status: (row.status || 'private') as LessonPublicationStatus,
        reviewNotes: row.review_notes || undefined,
      });
    }

    const list: ReciterRecordedLesson[] = [];
    for (const [key, spec] of Object.entries(BUILTIN_LESSONS)) {
      const itemCount = countMap.get(key) ?? 0;
      const pub = pubMap.get(key);
      if (onlyWithRecordings && itemCount === 0 && !pub) continue;
      list.push({
        trackId: spec.trackId,
        lessonId: spec.lessonId,
        itemCount,
        requiredItemCount: spec.totalItems,
        status: pub?.status ?? 'private',
        reviewNotes: pub?.reviewNotes,
      });
    }
    return list;
  }

  async getLessonPublishedItemIds(
    reciterId: string,
    trackId: string,
    lessonId: string
  ): Promise<string[]> {
    const res = await this.db
      .prepare(
        `SELECT item_id FROM audio_entries
         WHERE reciter_id = ? AND track_id = ? AND lesson_id = ?
           AND status = 'published' AND item_id != '__lesson_intro__'`
      )
      .bind(reciterId, trackId, lessonId)
      .all<{ item_id: string }>();
    return (res.results || []).map((r) => r.item_id);
  }

  async isLessonApprovedForPublic(
    reciterId: string,
    trackId: string,
    lessonId: string
  ): Promise<boolean> {
    if (reciterId === 'default') return true;
    const row = await this.db
      .prepare(
        `SELECT status FROM reciter_lesson_publications
         WHERE reciter_id = ? AND track_id = ? AND lesson_id = ?
         LIMIT 1`
      )
      .bind(reciterId, trackId, lessonId)
      .first<{ status: string }>();
    return row?.status === 'approved';
  }

  async getApprovedLessonIdsForReciter(reciterId: string, trackId: string): Promise<string[]> {
    const res = await this.db
      .prepare(
        `SELECT lesson_id FROM reciter_lesson_publications
         WHERE reciter_id = ? AND track_id = ? AND status = 'approved'`
      )
      .bind(reciterId, trackId)
      .all<{ lesson_id: string }>();
    return (res.results || []).map((r) => r.lesson_id);
  }

  async submitLessonPublication(input: {
    reciterId: string;
    trackId: string;
    lessonId: string;
    itemCount: number;
    requiredItemCount: number;
  }): Promise<ReciterLessonPublication> {
    const now = Date.now();
    const id = `${input.reciterId}:${input.trackId}:${input.lessonId}`;
    await this.db
      .prepare(
        `INSERT INTO reciter_lesson_publications (
           id, reciter_id, track_id, lesson_id, status, item_count, required_item_count,
           needs_recheck, submitted_at, review_notes, updated_at
         ) VALUES (?, ?, ?, ?, 'pending_review', ?, ?, 0, ?, NULL, ?)
         ON CONFLICT(id) DO UPDATE SET
           status = 'pending_review',
           item_count = excluded.item_count,
           required_item_count = excluded.required_item_count,
           needs_recheck = 0,
           submitted_at = excluded.submitted_at,
           review_notes = NULL,
           updated_at = excluded.updated_at`
      )
      .bind(
        id,
        input.reciterId,
        input.trackId,
        input.lessonId,
        input.itemCount,
        input.requiredItemCount,
        now,
        now
      )
      .run();

    await this.recomputeReciterVisibility(input.reciterId);

    return {
      id,
      reciterId: input.reciterId,
      trackId: input.trackId,
      lessonId: input.lessonId,
      status: 'pending_review',
      itemCount: input.itemCount,
      requiredItemCount: input.requiredItemCount,
      needsRecheck: false,
      submittedAt: now,
      updatedAt: now,
    };
  }

  async markPublicationNeedsRecheck(
    reciterId: string,
    trackId: string,
    lessonId: string
  ): Promise<void> {
    const id = `${reciterId}:${trackId}:${lessonId}`;
    await this.db
      .prepare(
        `UPDATE reciter_lesson_publications
         SET needs_recheck = 1, updated_at = ?
         WHERE id = ? AND status = 'approved'`
      )
      .bind(Date.now(), id)
      .run();
  }

  async handleTeacherAudioDeleted(
    reciterId: string,
    trackId: string,
    lessonId: string,
    requiredItemCount: number
  ): Promise<void> {
    const id = `${reciterId}:${trackId}:${lessonId}`;
    const remainingIds = await this.getLessonPublishedItemIds(reciterId, trackId, lessonId);
    if (remainingIds.length < requiredItemCount) {
      await this.db
        .prepare(
          `UPDATE reciter_lesson_publications
           SET item_count = ?, status = CASE WHEN status IN ('approved', 'pending_review') THEN 'private' ELSE status END,
               needs_recheck = 0, updated_at = ?
           WHERE id = ?`
        )
        .bind(remainingIds.length, Date.now(), id)
        .run();
      await this.recomputeReciterVisibility(reciterId);
    }
  }

  async recomputeReciterVisibility(reciterId: string): Promise<ReciterVisibility> {
    const reciter = await this.getReciterById(reciterId);
    if (!reciter) return 'private';
    if (reciter.isDefault) return 'public_verified';
    if (reciter.visibility === 'suspended') return 'suspended';

    const counts = await this.db
      .prepare(
        `SELECT
           SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) AS approved_count,
           SUM(CASE WHEN status = 'pending_review' THEN 1 ELSE 0 END) AS pending_count
         FROM reciter_lesson_publications
         WHERE reciter_id = ?`
      )
      .bind(reciterId)
      .first<{ approved_count: number | null; pending_count: number | null }>();

    const nextVisibility: ReciterVisibility =
      (counts?.approved_count ?? 0) > 0
        ? 'public_verified'
        : (counts?.pending_count ?? 0) > 0
        ? 'pending_public'
        : 'private';

    await this.db
      .prepare('UPDATE reciters SET visibility = ?, updated_at = ? WHERE id = ?')
      .bind(nextVisibility, Date.now(), reciterId)
      .run();

    return nextVisibility;
  }

  async listPendingLessonPublications(): Promise<ReciterLessonPublication[]> {
    const res = await this.db
      .prepare(
        `SELECT p.*, r.name AS reciter_name, r.title AS reciter_title,
                r.qualification AS reciter_qualification, r.language AS reciter_language,
                r.country AS reciter_country, r.bio AS reciter_bio
         FROM reciter_lesson_publications p
         JOIN reciters r ON r.id = p.reciter_id
         WHERE p.status = 'pending_review' OR p.needs_recheck = 1
         ORDER BY p.submitted_at DESC, p.updated_at DESC
         LIMIT 50`
      )
      .all<any>();

    const results: ReciterLessonPublication[] = [];
    for (const row of res.results || []) {
      const clipsRes = await this.db
        .prepare(
          `SELECT item_id, url, duration_ms
           FROM audio_entries
           WHERE reciter_id = ? AND track_id = ? AND lesson_id = ?
             AND status = 'published' AND item_id != '__lesson_intro__'
           ORDER BY updated_at DESC
           LIMIT 6`
        )
        .bind(row.reciter_id, row.track_id, row.lesson_id)
        .all<any>();

      results.push({
        id: row.id,
        reciterId: row.reciter_id,
        reciterName: row.reciter_name || undefined,
        reciterTitle: row.reciter_title || undefined,
        reciterQualification: row.reciter_qualification || undefined,
        reciterLanguage: row.reciter_language || undefined,
        reciterCountry: row.reciter_country || undefined,
        reciterBio: row.reciter_bio || undefined,
        trackId: row.track_id,
        lessonId: row.lesson_id,
        status: row.status as LessonPublicationStatus,
        itemCount: Number(row.item_count ?? 0),
        requiredItemCount: Number(row.required_item_count ?? 0),
        needsRecheck: Boolean(row.needs_recheck),
        submittedAt: row.submitted_at ? Number(row.submitted_at) : undefined,
        reviewedBy: row.reviewed_by || undefined,
        reviewedAt: row.reviewed_at ? Number(row.reviewed_at) : undefined,
        reviewNotes: row.review_notes || undefined,
        updatedAt: Number(row.updated_at ?? 0),
        sampleClips: (clipsRes.results || []).map((c) => ({
          itemId: c.item_id,
          url: c.url,
          durationMs: Number(c.duration_ms ?? 0),
        })),
      });
    }
    return results;
  }

  async reviewLessonPublication(input: {
    reciterId: string;
    trackId: string;
    lessonId: string;
    decision: 'approved' | 'rejected' | 'suspended';
    reviewedBy: string;
    reviewNotes?: string;
  }): Promise<ReciterLessonPublication | null> {
    const id = `${input.reciterId}:${input.trackId}:${input.lessonId}`;
    const now = Date.now();
    const res = await this.db
      .prepare(
        `UPDATE reciter_lesson_publications
         SET status = ?, needs_recheck = 0, reviewed_by = ?, reviewed_at = ?, review_notes = ?, updated_at = ?
         WHERE id = ?`
      )
      .bind(
        input.decision,
        input.reviewedBy,
        now,
        input.reviewNotes || null,
        now,
        id
      )
      .run();

    if ((res.meta?.changes ?? 0) === 0) return null;

    if (input.decision === 'approved') {
      // Ensure sample_audio_url is populated for directory voice preview
      const reciter = await this.getReciterById(input.reciterId);
      if (reciter && !reciter.sampleAudioUrl) {
        const sample = await this.db
          .prepare(
            `SELECT url FROM audio_entries
             WHERE reciter_id = ? AND track_id = ? AND lesson_id = ? AND status = 'published'
             ORDER BY item_id ASC LIMIT 1`
          )
          .bind(input.reciterId, input.trackId, input.lessonId)
          .first<{ url: string }>();
        if (sample?.url) {
          await this.db
            .prepare('UPDATE reciters SET sample_audio_url = ? WHERE id = ?')
            .bind(sample.url, input.reciterId)
            .run();
        }
      }
    }

    await this.recomputeReciterVisibility(input.reciterId);

    const row = await this.db
      .prepare('SELECT * FROM reciter_lesson_publications WHERE id = ? LIMIT 1')
      .bind(id)
      .first<any>();
    if (!row) return null;

    return {
      id: row.id,
      reciterId: row.reciter_id,
      trackId: row.track_id,
      lessonId: row.lesson_id,
      status: row.status as LessonPublicationStatus,
      itemCount: Number(row.item_count ?? 0),
      requiredItemCount: Number(row.required_item_count ?? 0),
      needsRecheck: Boolean(row.needs_recheck),
      submittedAt: row.submitted_at ? Number(row.submitted_at) : undefined,
      reviewedBy: row.reviewed_by || undefined,
      reviewedAt: row.reviewed_at ? Number(row.reviewed_at) : undefined,
      reviewNotes: row.review_notes || undefined,
      updatedAt: Number(row.updated_at ?? 0),
    };
  }

  async suspendReciter(reciterId: string, reviewedBy: string, reason?: string): Promise<boolean> {
    if (reciterId === 'default') return false;
    const now = Date.now();
    const res = await this.db
      .prepare(`UPDATE reciters SET visibility = 'suspended', updated_at = ? WHERE id = ?`)
      .bind(now, reciterId)
      .run();
    await this.db
      .prepare(
        `UPDATE reciter_lesson_publications
         SET status = 'suspended', reviewed_by = ?, reviewed_at = ?, review_notes = COALESCE(?, review_notes), updated_at = ?
         WHERE reciter_id = ? AND status IN ('approved', 'pending_review')`
      )
      .bind(reviewedBy, now, reason || null, now, reciterId)
      .run();
    return Boolean((res.meta?.changes ?? 0) > 0);
  }

  async createContentReport(input: {
    reciterId: string;
    trackId?: string;
    lessonId?: string;
    itemId?: string;
    reason: string;
    details?: string;
    reporterHint?: string;
  }): Promise<ContentReport> {
    const now = Date.now();
    const id = `rep_${now}_${crypto.randomUUID().slice(0, 6)}`;
    await this.db
      .prepare(
        `INSERT INTO content_reports (
           id, reciter_id, track_id, lesson_id, item_id, reason, details, reporter_hint, status, created_at, updated_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'open', ?, ?)`
      )
      .bind(
        id,
        input.reciterId,
        input.trackId || null,
        input.lessonId || null,
        input.itemId || null,
        input.reason.trim(),
        input.details?.trim() || null,
        input.reporterHint || null,
        now,
        now
      )
      .run();

    return {
      id,
      reciterId: input.reciterId,
      trackId: input.trackId,
      lessonId: input.lessonId,
      itemId: input.itemId,
      reason: input.reason.trim(),
      details: input.details?.trim(),
      reporterHint: input.reporterHint,
      status: 'open',
      createdAt: now,
      updatedAt: now,
    };
  }

  async listContentReports(statusFilter?: string): Promise<ContentReport[]> {
    const sql = statusFilter
      ? `SELECT cr.*, r.name AS reciter_name
         FROM content_reports cr
         LEFT JOIN reciters r ON r.id = cr.reciter_id
         WHERE cr.status = ?
         ORDER BY cr.created_at DESC LIMIT 100`
      : `SELECT cr.*, r.name AS reciter_name
         FROM content_reports cr
         LEFT JOIN reciters r ON r.id = cr.reciter_id
         ORDER BY CASE WHEN cr.status = 'open' THEN 0 ELSE 1 END, cr.created_at DESC LIMIT 100`;
    const res = statusFilter
      ? await this.db.prepare(sql).bind(statusFilter).all<any>()
      : await this.db.prepare(sql).all<any>();

    return (res.results || []).map((row) => ({
      id: row.id,
      reciterId: row.reciter_id,
      reciterName: row.reciter_name || undefined,
      trackId: row.track_id || undefined,
      lessonId: row.lesson_id || undefined,
      itemId: row.item_id || undefined,
      reason: row.reason,
      details: row.details || undefined,
      reporterHint: row.reporter_hint || undefined,
      status: (row.status || 'open') as 'open' | 'dismissed' | 'action_taken',
      reviewedBy: row.reviewed_by || undefined,
      createdAt: Number(row.created_at),
      updatedAt: Number(row.updated_at),
    }));
  }

  async resolveContentReport(
    reportId: string,
    status: 'dismissed' | 'action_taken',
    reviewedBy: string
  ): Promise<ContentReport | null> {
    const now = Date.now();
    const res = await this.db
      .prepare(
        `UPDATE content_reports SET status = ?, reviewed_by = ?, updated_at = ? WHERE id = ?`
      )
      .bind(status, reviewedBy, now, reportId)
      .run();
    if ((res.meta?.changes ?? 0) === 0) return null;
    const row = await this.db
      .prepare('SELECT * FROM content_reports WHERE id = ? LIMIT 1')
      .bind(reportId)
      .first<any>();
    if (!row) return null;
    return {
      id: row.id,
      reciterId: row.reciter_id,
      trackId: row.track_id || undefined,
      lessonId: row.lesson_id || undefined,
      itemId: row.item_id || undefined,
      reason: row.reason,
      details: row.details || undefined,
      status: row.status,
      reviewedBy: row.reviewed_by || undefined,
      createdAt: Number(row.created_at),
      updatedAt: Number(row.updated_at),
    };
  }

  async deactivateReciter(id: string): Promise<boolean> {
    if (id === 'default') return false;
    const res = await this.db
      .prepare('UPDATE reciters SET is_active = 0, updated_at = ? WHERE id = ?')
      .bind(Date.now(), id)
      .run();
    return Boolean((res.meta?.changes ?? 0) > 0);
  }

  // ─── Staff, Auth Sessions & Applications ───────────────────────────────────

  private mapAdminRow(row: any): AdminUser {
    return {
      id: row.id,
      email: row.email,
      name: row.name || undefined,
      role: (row.role || 'qari') as StaffRole,
      qualification: row.qualification || undefined,
      linkedReciterId: row.linked_reciter_id || 'default',
      hasPasscode: Boolean(row.passcode_hash),
      isActive: Boolean(row.is_active),
      createdAt: Number(row.created_at ?? 0),
      updatedAt: row.updated_at ? Number(row.updated_at) : undefined,
    };
  }

  async hasRole(email: string, roles: StaffRole[]): Promise<boolean> {
    if (!email || !email.trim()) return false;
    const row = await this.db
      .prepare('SELECT role, is_active FROM admins WHERE LOWER(email) = ? AND is_active = 1')
      .bind(email.trim().toLowerCase())
      .first<{ role: string; is_active: number }>();

    return Boolean(row && roles.includes(row.role as StaffRole));
  }

  async isAdmin(email: string): Promise<boolean> {
    return this.hasRole(email, ['admin']);
  }

  async getAdminUserWithHash(
    email: string
  ): Promise<{ user: AdminUser; passcodeHash: string | null } | null> {
    if (!email || !email.trim()) return null;
    const row = await this.db
      .prepare('SELECT * FROM admins WHERE LOWER(email) = ? AND is_active = 1 LIMIT 1')
      .bind(email.trim().toLowerCase())
      .first<any>();

    if (!row) return null;
    return {
      user: this.mapAdminRow(row),
      passcodeHash: row.passcode_hash || null,
    };
  }

  async getAdminUser(email: string): Promise<AdminUser | null> {
    const found = await this.getAdminUserWithHash(email);
    return found ? found.user : null;
  }

  async listAdminUsers(): Promise<AdminUser[]> {
    const res = await this.db
      .prepare('SELECT * FROM admins ORDER BY is_active DESC, created_at ASC')
      .all<any>();
    return (res.results || []).map((row) => this.mapAdminRow(row));
  }

  async upsertAdminUser(input: {
    email: string;
    name?: string;
    role: StaffRole;
    passcodeHash?: string;
    qualification?: string;
    linkedReciterId?: string;
  }): Promise<AdminUser> {
    const now = Date.now();
    const email = input.email.trim().toLowerCase();
    const existing = await this.db
      .prepare('SELECT id, passcode_hash FROM admins WHERE LOWER(email) = ? LIMIT 1')
      .bind(email)
      .first<{ id: string; passcode_hash: string | null }>();

    const id = existing?.id || `user_${now}_${crypto.randomUUID().slice(0, 4)}`;
    const passcodeHash = input.passcodeHash ?? existing?.passcode_hash ?? null;

    await this.db
      .prepare(
        `INSERT INTO admins (
           id, email, name, role, passcode_hash, qualification,
           linked_reciter_id, is_active, created_at, updated_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?, ?)
         ON CONFLICT(email) DO UPDATE SET
           name = COALESCE(NULLIF(excluded.name, ''), admins.name),
           role = excluded.role,
           passcode_hash = COALESCE(excluded.passcode_hash, admins.passcode_hash),
           qualification = COALESCE(excluded.qualification, admins.qualification),
           linked_reciter_id = COALESCE(excluded.linked_reciter_id, admins.linked_reciter_id),
           is_active = 1,
           updated_at = excluded.updated_at`
      )
      .bind(
        id,
        email,
        input.name || '',
        input.role,
        passcodeHash,
        input.qualification || null,
        input.linkedReciterId || 'default',
        now,
        now
      )
      .run();

    const updated = await this.getAdminUser(email);
    return updated!;
  }

  async updatePasscodeHash(email: string, passcodeHash: string): Promise<void> {
    await this.db
      .prepare('UPDATE admins SET passcode_hash = ?, updated_at = ? WHERE LOWER(email) = ?')
      .bind(passcodeHash, Date.now(), email.trim().toLowerCase())
      .run();
  }

  async deactivateAdminUser(idOrEmail: string): Promise<boolean> {
    const target = idOrEmail.trim().toLowerCase();
    const userRow = await this.db
      .prepare('SELECT id, email FROM admins WHERE id = ? OR LOWER(email) = ? LIMIT 1')
      .bind(idOrEmail.trim(), target)
      .first<{ id: string; email: string }>();

    if (!userRow) return false;
    await this.db
      .prepare('UPDATE admins SET is_active = 0, updated_at = ? WHERE id = ?')
      .bind(Date.now(), userRow.id)
      .run();
    await this.db
      .prepare('DELETE FROM auth_sessions WHERE LOWER(email) = ?')
      .bind(userRow.email.toLowerCase())
      .run();
    return true;
  }

  async createSession(tokenHash: string, user: AdminUser, ttlMs: number): Promise<number> {
    const now = Date.now();
    const expiresAt = now + ttlMs;
    await this.db
      .prepare(
        `INSERT INTO auth_sessions (token_hash, admin_id, email, role, expires_at, created_at)
         VALUES (?, ?, ?, ?, ?, ?)`
      )
      .bind(tokenHash, user.id, user.email.toLowerCase(), user.role, expiresAt, now)
      .run();
    return expiresAt;
  }

  async getSessionUser(tokenHash: string): Promise<AdminUser | null> {
    const now = Date.now();
    const row = await this.db
      .prepare(
        `SELECT a.* FROM auth_sessions s
         JOIN admins a ON a.id = s.admin_id
         WHERE s.token_hash = ? AND s.expires_at > ? AND a.is_active = 1
         LIMIT 1`
      )
      .bind(tokenHash, now)
      .first<any>();

    return row ? this.mapAdminRow(row) : null;
  }

  async deleteSession(tokenHash: string): Promise<void> {
    await this.db
      .prepare('DELETE FROM auth_sessions WHERE token_hash = ?')
      .bind(tokenHash)
      .run();
  }

  async createScholarApplication(input: {
    email: string;
    name: string;
    qualification?: string;
    phone?: string;
    bio?: string;
    requestedRole?: 'qari' | 'scholar';
  }): Promise<ScholarApplication> {
    const now = Date.now();
    const id = `app_${now}_${crypto.randomUUID().slice(0, 6)}`;
    const role = input.requestedRole === 'scholar' ? 'scholar' : 'qari';

    await this.db
      .prepare(
        `INSERT INTO scholar_applications (
           id, email, name, qualification, phone, bio, requested_role, status, created_at, updated_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, 'pending', ?, ?)`
      )
      .bind(
        id,
        input.email.trim().toLowerCase(),
        input.name.trim(),
        input.qualification || null,
        input.phone || null,
        input.bio || null,
        role,
        now,
        now
      )
      .run();

    return {
      id,
      email: input.email.trim().toLowerCase(),
      name: input.name.trim(),
      qualification: input.qualification,
      phone: input.phone,
      bio: input.bio,
      requestedRole: role,
      status: 'pending',
      createdAt: now,
      updatedAt: now,
    };
  }

  async listScholarApplications(): Promise<ScholarApplication[]> {
    const res = await this.db
      .prepare('SELECT * FROM scholar_applications ORDER BY created_at DESC LIMIT 100')
      .all<any>();
    return (res.results || []).map((row) => ({
      id: row.id,
      email: row.email,
      name: row.name,
      qualification: row.qualification || undefined,
      phone: row.phone || undefined,
      bio: row.bio || undefined,
      requestedRole: (row.requested_role || 'qari') as 'qari' | 'scholar',
      status: row.status as 'pending' | 'approved' | 'rejected',
      reviewedBy: row.reviewed_by || undefined,
      createdAt: Number(row.created_at),
      updatedAt: Number(row.updated_at),
    }));
  }

  async getScholarApplicationById(id: string): Promise<ScholarApplication | null> {
    const row = await this.db
      .prepare('SELECT * FROM scholar_applications WHERE id = ? LIMIT 1')
      .bind(id)
      .first<any>();
    if (!row) return null;
    return {
      id: row.id,
      email: row.email,
      name: row.name,
      qualification: row.qualification || undefined,
      phone: row.phone || undefined,
      bio: row.bio || undefined,
      requestedRole: (row.requested_role || 'qari') as 'qari' | 'scholar',
      status: row.status as 'pending' | 'approved' | 'rejected',
      reviewedBy: row.reviewed_by || undefined,
      createdAt: Number(row.created_at),
      updatedAt: Number(row.updated_at),
    };
  }

  async updateScholarApplicationStatus(
    id: string,
    status: 'approved' | 'rejected',
    reviewedBy: string
  ): Promise<void> {
    await this.db
      .prepare(
        `UPDATE scholar_applications
         SET status = ?, reviewed_by = ?, updated_at = ?
         WHERE id = ?`
      )
      .bind(status, reviewedBy, Date.now(), id)
      .run();
  }

  // ─── Tracks & Lessons CMS ──────────────────────────────────────────────────

  async listTracks(): Promise<DynamicTrack[]> {
    const res = await this.db
      .prepare('SELECT * FROM tracks WHERE is_active = 1 ORDER BY order_index ASC, created_at ASC')
      .all<any>();
    return (res.results || []).map((row) => ({
      trackId: row.track_id,
      titleBn: row.title_bn,
      titleEn: row.title_en,
      descriptionBn: row.description_bn || undefined,
      descriptionEn: row.description_en || undefined,
      level: row.level || 'beginner',
      iconKey: row.icon_key || undefined,
      orderIndex: Number(row.order_index ?? 10),
      isActive: Boolean(row.is_active),
      isBundled: Boolean(row.is_bundled),
      createdBy: row.created_by || undefined,
      createdAt: Number(row.created_at ?? 0),
      updatedAt: Number(row.updated_at ?? 0),
    }));
  }

  async upsertTrack(input: {
    trackId: string;
    titleBn: string;
    titleEn?: string;
    descriptionBn?: string;
    descriptionEn?: string;
    level?: string;
    iconKey?: string;
    orderIndex?: number;
    isBundled?: boolean;
    createdBy?: string;
  }): Promise<DynamicTrack> {
    const now = Date.now();
    const trackId = input.trackId.trim().toLowerCase().replace(/[^a-z0-9_-]/g, '_');
    await this.db
      .prepare(
        `INSERT INTO tracks (
           track_id, title_bn, title_en, description_bn, description_en,
           level, icon_key, order_index, is_active, is_bundled,
           created_by, created_at, updated_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?, ?, ?)
         ON CONFLICT(track_id) DO UPDATE SET
           title_bn = excluded.title_bn,
           title_en = excluded.title_en,
           description_bn = excluded.description_bn,
           description_en = excluded.description_en,
           level = excluded.level,
           icon_key = excluded.icon_key,
           order_index = excluded.order_index,
           is_active = 1,
           updated_at = excluded.updated_at`
      )
      .bind(
        trackId,
        input.titleBn.trim(),
        (input.titleEn || input.titleBn).trim(),
        input.descriptionBn || null,
        input.descriptionEn || null,
        input.level || 'beginner',
        input.iconKey || 'book',
        input.orderIndex ?? 10,
        input.isBundled ? 1 : 0,
        input.createdBy || 'scholar',
        now,
        now
      )
      .run();

    const tracks = await this.listTracks();
    return tracks.find((t) => t.trackId === trackId)!;
  }

  async deactivateTrack(trackId: string): Promise<boolean> {
    if (trackId === 'noorani') return false;
    const res = await this.db
      .prepare('UPDATE tracks SET is_active = 0, updated_at = ? WHERE track_id = ?')
      .bind(Date.now(), trackId)
      .run();
    return Boolean((res.meta?.changes ?? 0) > 0);
  }

  private mapLessonRow(row: any): DynamicLesson {
    return {
      id: row.id,
      trackId: row.track_id,
      lessonId: row.lesson_id,
      orderIndex: Number(row.order_index ?? 1),
      titleBn: row.title_bn,
      titleEn: row.title_en,
      subtitleBn: row.subtitle_bn || undefined,
      subtitleEn: row.subtitle_en || undefined,
      ruleSummaryBn: row.rule_summary_bn || undefined,
      ruleSummaryEn: row.rule_summary_en || undefined,
      detailedGuideBn: row.detailed_guide_bn || undefined,
      scholarNotesBn: row.scholar_notes_bn || undefined,
      lessonType: row.lesson_type || 'alphabet_grid',
      gridColumns: Number(row.grid_columns ?? 4),
      introAudioUrl: row.intro_audio_url || undefined,
      introAudioKey: row.intro_audio_key || undefined,
      status: row.status || 'published',
      isCustom: Boolean(row.is_custom),
      createdBy: row.created_by || undefined,
      reviewedBy: row.reviewed_by || undefined,
      createdAt: Number(row.created_at ?? 0),
      updatedAt: Number(row.updated_at ?? 0),
    };
  }

  async listLessonsForTrack(
    trackId: string,
    includeDrafts: boolean = false
  ): Promise<DynamicLesson[]> {
    const sql = includeDrafts
      ? 'SELECT * FROM lessons WHERE track_id = ? ORDER BY order_index ASC, created_at ASC'
      : `SELECT * FROM lessons WHERE track_id = ? AND status = 'published' ORDER BY order_index ASC, created_at ASC`;

    const res = await this.db.prepare(sql).bind(trackId).all<any>();
    return (res.results || []).map((row) => this.mapLessonRow(row));
  }

  async getLesson(trackId: string, lessonId: string): Promise<DynamicLesson | null> {
    const row = await this.db
      .prepare('SELECT * FROM lessons WHERE track_id = ? AND lesson_id = ? LIMIT 1')
      .bind(trackId, lessonId)
      .first<any>();
    return row ? this.mapLessonRow(row) : null;
  }

  async upsertLesson(input: CreateLessonInput): Promise<DynamicLesson> {
    const now = Date.now();
    const lessonId =
      input.lessonId && input.lessonId.trim().length > 0
        ? input.lessonId.trim()
        : `${input.trackId}_custom_${now}_${crypto.randomUUID().slice(0, 4)}`;
    const id = `${input.trackId}:${lessonId}`;

    let orderIndex = input.orderIndex;
    if (orderIndex === undefined || orderIndex === null) {
      const maxRow = await this.db
        .prepare('SELECT MAX(order_index) as max_ord FROM lessons WHERE track_id = ?')
        .bind(input.trackId)
        .first<{ max_ord: number | null }>();
      orderIndex = (maxRow?.max_ord ?? 20) + 1;
    }

    await this.db
      .prepare(
        `INSERT INTO lessons (
           id, track_id, lesson_id, order_index, title_bn, title_en,
           subtitle_bn, subtitle_en, rule_summary_bn, rule_summary_en,
           detailed_guide_bn, scholar_notes_bn, lesson_type, grid_columns,
           status, is_custom, created_by, created_at, updated_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON CONFLICT(id) DO UPDATE SET
           order_index = excluded.order_index,
           title_bn = excluded.title_bn,
           title_en = excluded.title_en,
           subtitle_bn = excluded.subtitle_bn,
           subtitle_en = excluded.subtitle_en,
           rule_summary_bn = excluded.rule_summary_bn,
           rule_summary_en = excluded.rule_summary_en,
           detailed_guide_bn = excluded.detailed_guide_bn,
           scholar_notes_bn = excluded.scholar_notes_bn,
           lesson_type = excluded.lesson_type,
           grid_columns = excluded.grid_columns,
           status = excluded.status,
           updated_at = excluded.updated_at`
      )
      .bind(
        id,
        input.trackId,
        lessonId,
        orderIndex,
        input.titleBn.trim(),
        (input.titleEn || input.titleBn).trim(),
        input.subtitleBn || null,
        input.subtitleEn || null,
        input.ruleSummaryBn || null,
        input.ruleSummaryEn || null,
        input.detailedGuideBn || null,
        input.scholarNotesBn || null,
        input.lessonType || 'alphabet_grid',
        input.gridColumns ?? 4,
        input.status || 'published',
        input.isCustom === false ? 0 : 1,
        input.createdBy || 'scholar',
        now,
        now
      )
      .run();

    const saved = await this.getLesson(input.trackId, lessonId);
    return saved!;
  }

  async updateLessonIntroAudio(
    trackId: string,
    lessonId: string,
    audioUrl: string,
    storageKey: string
  ): Promise<void> {
    await this.db
      .prepare(
        `UPDATE lessons
         SET intro_audio_url = ?, intro_audio_key = ?, updated_at = ?
         WHERE track_id = ? AND lesson_id = ?`
      )
      .bind(audioUrl, storageKey, Date.now(), trackId, lessonId)
      .run();
  }

  async deleteLesson(trackId: string, lessonId: string): Promise<boolean> {
    const res = await this.db
      .prepare('DELETE FROM lessons WHERE track_id = ? AND lesson_id = ?')
      .bind(trackId, lessonId)
      .run();
    return Boolean((res.meta?.changes ?? 0) > 0);
  }

  // ─── Lesson Custom Items ───────────────────────────────────────────────────

  private mapCustomItemRow(row: any): CustomLessonItem {
    let breakdownComponents: string[] | undefined;
    if (row.breakdown_components_json) {
      try {
        breakdownComponents = JSON.parse(row.breakdown_components_json);
      } catch {
        breakdownComponents = undefined;
      }
    }

    let forms: any;
    if (row.forms_json) {
      try {
        forms = JSON.parse(row.forms_json);
      } catch {
        forms = undefined;
      }
    }

    return {
      id: row.id,
      trackId: row.track_id,
      lessonId: row.lesson_id,
      itemId: row.item_id,
      arabicIndopak: row.arabic_indopak,
      arabicUthmani: row.arabic_uthmani,
      transliterationBn: row.transliteration_bn,
      transliterationEn: row.transliteration_en || undefined,
      tajweedTag: row.tajweed_tag || 'none',
      vowelCategory: row.vowel_category || undefined,
      breakdownComponents,
      forms,
      tajweedExplanationBn: row.tajweed_explanation_bn || undefined,
      makhrajZoneKey: row.makhraj_zone_key || undefined,
      makhrajTitleBn: row.makhraj_title_bn || undefined,
      makhrajTitleEn: row.makhraj_title_en || undefined,
      makhrajGuideBn: row.makhraj_guide_bn || undefined,
      makhrajGuideEn: row.makhraj_guide_en || undefined,
      hintBn: row.hint_bn || undefined,
      displayOrder: Number(row.display_order ?? 999),
      status: (row.status || 'published') as 'published' | 'pending_review' | 'draft',
      isDeleted: Boolean(row.is_deleted),
      createdBy: row.created_by || undefined,
      createdAt: Number(row.created_at ?? 0),
      updatedAt: Number(row.updated_at ?? 0),
    };
  }

  async getCustomLessonItems(trackId: string, lessonId: string): Promise<CustomLessonItem[]> {
    try {
      const res = await this.db
        .prepare(
          `SELECT * FROM lesson_custom_items
           WHERE track_id = ? AND lesson_id = ? AND COALESCE(is_deleted, 0) = 0
           ORDER BY display_order ASC, created_at ASC`
        )
        .bind(trackId, lessonId)
        .all<any>();

      return (res.results || []).map((row) => this.mapCustomItemRow(row));
    } catch {
      await this.initTables();
      return [];
    }
  }

  async getAllCustomLessonItems(trackId: string): Promise<Record<string, CustomLessonItem[]>> {
    try {
      const res = await this.db
        .prepare(
          `SELECT * FROM lesson_custom_items
           WHERE track_id = ? AND COALESCE(is_deleted, 0) = 0
           ORDER BY lesson_id ASC, display_order ASC, created_at ASC`
        )
        .bind(trackId)
        .all<any>();

      const grouped: Record<string, CustomLessonItem[]> = {};
      for (const row of res.results || []) {
        const item = this.mapCustomItemRow(row);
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
    const itemId =
      input.itemId && input.itemId.trim().length > 0
        ? input.itemId.trim()
        : `custom_${now}_${crypto.randomUUID().slice(0, 6)}`;
    const id = `${input.trackId}:${input.lessonId}:${itemId}`;

    let displayOrder = input.displayOrder;
    if (displayOrder === undefined || displayOrder === null) {
      const maxOrderRow = await this.db
        .prepare(
          'SELECT MAX(display_order) as max_order FROM lesson_custom_items WHERE track_id = ? AND lesson_id = ?'
        )
        .bind(input.trackId, input.lessonId)
        .first<{ max_order: number | null }>();
      displayOrder = (maxOrderRow?.max_order ?? 900) + 1;
    }

    const arabicUthmani =
      input.arabicUthmani && input.arabicUthmani.trim().length > 0
        ? input.arabicUthmani.trim()
        : input.arabicIndopak.trim();

    const breakdownJson = input.breakdownComponents
      ? JSON.stringify(input.breakdownComponents)
      : null;
    const formsJson = input.forms ? JSON.stringify(input.forms) : null;

    const sql = `
      INSERT INTO lesson_custom_items (
        id, track_id, lesson_id, item_id, arabic_indopak, arabic_uthmani,
        transliteration_bn, transliteration_en, tajweed_tag, vowel_category,
        breakdown_components_json, forms_json, tajweed_explanation_bn,
        makhraj_zone_key, makhraj_title_bn, makhraj_title_en,
        makhraj_guide_bn, makhraj_guide_en, hint_bn, display_order,
        status, is_deleted, created_by, created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        arabic_indopak = excluded.arabic_indopak,
        arabic_uthmani = excluded.arabic_uthmani,
        transliteration_bn = excluded.transliteration_bn,
        transliteration_en = excluded.transliteration_en,
        tajweed_tag = excluded.tajweed_tag,
        vowel_category = excluded.vowel_category,
        breakdown_components_json = excluded.breakdown_components_json,
        forms_json = excluded.forms_json,
        tajweed_explanation_bn = excluded.tajweed_explanation_bn,
        makhraj_zone_key = excluded.makhraj_zone_key,
        makhraj_title_bn = excluded.makhraj_title_bn,
        makhraj_title_en = excluded.makhraj_title_en,
        makhraj_guide_bn = excluded.makhraj_guide_bn,
        makhraj_guide_en = excluded.makhraj_guide_en,
        hint_bn = excluded.hint_bn,
        display_order = excluded.display_order,
        status = excluded.status,
        is_deleted = 0,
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
        input.vowelCategory || null,
        breakdownJson,
        formsJson,
        input.tajweedExplanationBn || null,
        input.makhrajZoneKey || null,
        input.makhrajTitleBn || null,
        input.makhrajTitleEn || null,
        input.makhrajGuideBn || null,
        input.makhrajGuideEn || null,
        input.hintBn || null,
        displayOrder,
        input.status || 'published',
        input.createdBy || 'qari',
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
      vowelCategory: input.vowelCategory,
      breakdownComponents: input.breakdownComponents,
      forms: input.forms,
      tajweedExplanationBn: input.tajweedExplanationBn,
      makhrajZoneKey: input.makhrajZoneKey,
      makhrajTitleBn: input.makhrajTitleBn,
      makhrajTitleEn: input.makhrajTitleEn,
      makhrajGuideBn: input.makhrajGuideBn,
      makhrajGuideEn: input.makhrajGuideEn,
      hintBn: input.hintBn,
      displayOrder,
      status: input.status || 'published',
      isDeleted: false,
      createdBy: input.createdBy || 'qari',
      createdAt: now,
      updatedAt: now,
    };
  }

  async bulkUpsertCustomLessonItems(
    trackId: string,
    lessonId: string,
    items: Omit<CreateCustomLessonItemInput, 'trackId' | 'lessonId'>[],
    createdBy: string
  ): Promise<CustomLessonItem[]> {
    const saved: CustomLessonItem[] = [];
    for (let idx = 0; idx < items.length; idx++) {
      const item = items[idx];
      const res = await this.upsertCustomLessonItem({
        ...item,
        trackId,
        lessonId,
        displayOrder: item.displayOrder ?? 100 + idx,
        createdBy,
      });
      saved.push(res);
    }
    return saved;
  }

  async reorderCustomLessonItems(
    trackId: string,
    lessonId: string,
    orderedItemIds: string[]
  ): Promise<void> {
    const now = Date.now();
    for (let i = 0; i < orderedItemIds.length; i++) {
      await this.db
        .prepare(
          `UPDATE lesson_custom_items
           SET display_order = ?, updated_at = ?
           WHERE track_id = ? AND lesson_id = ? AND item_id = ?`
        )
        .bind(i + 1, now, trackId, lessonId, orderedItemIds[i])
        .run();
    }
  }

  async deleteCustomLessonItem(
    trackId: string,
    lessonId: string,
    itemId: string
  ): Promise<boolean> {
    const id = `${trackId}:${lessonId}:${itemId}`;
    const res = await this.db
      .prepare(
        'DELETE FROM lesson_custom_items WHERE id = ? OR (track_id = ? AND lesson_id = ? AND item_id = ?)'
      )
      .bind(id, trackId, lessonId, itemId)
      .run();

    return Boolean((res.meta?.changes ?? 0) > 0);
  }

  // ─── Tajweed Rules Encyclopedia ────────────────────────────────────────────

  async listTajweedRules(): Promise<TajweedRule[]> {
    const map = new Map<string, TajweedRule>();
    for (const rule of AUTHENTIC_TAJWEED_RULES) {
      map.set(rule.id, rule);
    }

    try {
      const res = await this.db
        .prepare('SELECT * FROM tajweed_rules ORDER BY order_index ASC')
        .all<any>();

      for (const row of res.results || []) {
        let examples = [];
        if (row.examples_json) {
          try {
            examples = JSON.parse(row.examples_json);
          } catch {
            examples = [];
          }
        }
        map.set(row.id, {
          id: row.id,
          category: row.category,
          titleBn: row.title_bn,
          titleEn: row.title_en,
          arabicLetters: row.arabic_letters || '',
          summaryBn: row.summary_bn,
          summaryEn: row.summary_en || '',
          detailedGuideBn: row.detailed_guide_bn || row.summary_bn,
          examples,
          relatedLessonId: row.related_lesson_id || undefined,
          colorHex: row.color_hex || '#0F766E',
          orderIndex: Number(row.order_index ?? 100),
          audioUrl: row.audio_url || undefined,
        });
      }
    } catch {
      // Fallback safely to authentic bundled Tajweed rules
    }

    return Array.from(map.values()).sort((a, b) => a.orderIndex - b.orderIndex);
  }

  async upsertTajweedRule(rule: TajweedRule & { updatedBy?: string }): Promise<TajweedRule> {
    const now = Date.now();
    await this.db
      .prepare(
        `INSERT INTO tajweed_rules (
           id, category, title_bn, title_en, arabic_letters, summary_bn, summary_en,
           detailed_guide_bn, examples_json, related_lesson_id, color_hex,
           order_index, audio_url, updated_by, updated_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON CONFLICT(id) DO UPDATE SET
           category = excluded.category,
           title_bn = excluded.title_bn,
           title_en = excluded.title_en,
           arabic_letters = excluded.arabic_letters,
           summary_bn = excluded.summary_bn,
           summary_en = excluded.summary_en,
           detailed_guide_bn = excluded.detailed_guide_bn,
           examples_json = excluded.examples_json,
           related_lesson_id = excluded.related_lesson_id,
           color_hex = excluded.color_hex,
           order_index = excluded.order_index,
           audio_url = excluded.audio_url,
           updated_by = excluded.updated_by,
           updated_at = excluded.updated_at`
      )
      .bind(
        rule.id,
        rule.category,
        rule.titleBn,
        rule.titleEn || rule.titleBn,
        rule.arabicLetters || '',
        rule.summaryBn,
        rule.summaryEn || '',
        rule.detailedGuideBn || rule.summaryBn,
        JSON.stringify(rule.examples || []),
        rule.relatedLessonId || null,
        rule.colorHex || '#0F766E',
        rule.orderIndex ?? 100,
        rule.audioUrl || null,
        rule.updatedBy || 'scholar',
        now
      )
      .run();

    return rule;
  }

  // ─── Learner Cloud Progress Sync ───────────────────────────────────────────

  async getLearnerProgress(learnerId: string): Promise<{
    learnerId: string;
    progressJson: string;
    streakDays: number;
    totalXp: number;
    lastPracticeDate?: string;
    syncKeyHash?: string;
    updatedAt: number;
  } | null> {
    const row = await this.db
      .prepare('SELECT * FROM learner_progress WHERE learner_id = ? LIMIT 1')
      .bind(learnerId)
      .first<any>();
    if (!row) return null;
    return {
      learnerId: row.learner_id,
      progressJson: row.progress_json,
      streakDays: Number(row.streak_days ?? 0),
      totalXp: Number(row.total_xp ?? 0),
      lastPracticeDate: row.last_practice_date || undefined,
      syncKeyHash: row.sync_key_hash || undefined,
      updatedAt: Number(row.updated_at ?? 0),
    };
  }

  async saveLearnerProgress(input: {
    learnerId: string;
    progressJson: string;
    streakDays: number;
    totalXp: number;
    lastPracticeDate?: string;
    syncKeyHash?: string;
  }): Promise<number> {
    const now = Date.now();
    await this.db
      .prepare(
        `INSERT INTO learner_progress (
           learner_id, progress_json, streak_days, total_xp, last_practice_date, sync_key_hash, updated_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?)
         ON CONFLICT(learner_id) DO UPDATE SET
           progress_json = excluded.progress_json,
           streak_days = excluded.streak_days,
           total_xp = excluded.total_xp,
           last_practice_date = excluded.last_practice_date,
           sync_key_hash = COALESCE(learner_progress.sync_key_hash, excluded.sync_key_hash),
           updated_at = excluded.updated_at`
      )
      .bind(
        input.learnerId,
        input.progressJson,
        input.streakDays,
        input.totalXp,
        input.lastPracticeDate || null,
        input.syncKeyHash || null,
        now
      )
      .run();
    return now;
  }

  // ─── Audit Logs & Dashboard Stats ──────────────────────────────────────────

  async logAudit(entry: {
    actorEmail: string;
    actorRole: string;
    action: string;
    targetType: string;
    targetId: string;
    details?: Record<string, unknown>;
  }): Promise<void> {
    const id = `log_${Date.now()}_${crypto.randomUUID().slice(0, 6)}`;
    try {
      await this.db
        .prepare(
          `INSERT INTO audit_logs (
             id, actor_email, actor_role, action, target_type, target_id, details_json, created_at
           ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`
        )
        .bind(
          id,
          entry.actorEmail,
          entry.actorRole,
          entry.action,
          entry.targetType,
          entry.targetId,
          entry.details ? JSON.stringify(entry.details) : null,
          Date.now()
        )
        .run();
    } catch (e) {
      console.warn('audit_logs write warning:', e);
    }
  }

  async getAdminStats(): Promise<{
    tracksCount: number;
    customLessonsCount: number;
    customItemsCount: number;
    publishedAudioCount: number;
    pendingAudioCount: number;
    recitersCount: number;
    activeStaffCount: number;
    pendingApplicationsCount: number;
    recentLogs: AuditLogEntry[];
  }> {
    const [
      tracksRow,
      lessonsRow,
      itemsRow,
      publishedRow,
      pendingRow,
      recitersRow,
      staffRow,
      appsRow,
      logsRes,
    ] = await Promise.all([
      this.db.prepare('SELECT COUNT(*) as c FROM tracks WHERE is_active = 1').first<{ c: number }>(),
      this.db.prepare('SELECT COUNT(*) as c FROM lessons').first<{ c: number }>(),
      this.db
        .prepare('SELECT COUNT(*) as c FROM lesson_custom_items WHERE COALESCE(is_deleted, 0) = 0')
        .first<{ c: number }>(),
      this.db
        .prepare("SELECT COUNT(*) as c FROM audio_entries WHERE status = 'published'")
        .first<{ c: number }>(),
      this.db
        .prepare("SELECT COUNT(*) as c FROM audio_entries WHERE status = 'pending_review'")
        .first<{ c: number }>(),
      this.db.prepare('SELECT COUNT(*) as c FROM reciters WHERE is_active = 1').first<{ c: number }>(),
      this.db.prepare('SELECT COUNT(*) as c FROM admins WHERE is_active = 1').first<{ c: number }>(),
      this.db
        .prepare("SELECT COUNT(*) as c FROM scholar_applications WHERE status = 'pending'")
        .first<{ c: number }>(),
      this.db.prepare('SELECT * FROM audit_logs ORDER BY created_at DESC LIMIT 20').all<any>(),
    ]);

    return {
      tracksCount: Number(tracksRow?.c ?? 0),
      customLessonsCount: Number(lessonsRow?.c ?? 0),
      customItemsCount: Number(itemsRow?.c ?? 0),
      publishedAudioCount: Number(publishedRow?.c ?? 0),
      pendingAudioCount: Number(pendingRow?.c ?? 0),
      recitersCount: Number(recitersRow?.c ?? 0),
      activeStaffCount: Number(staffRow?.c ?? 0),
      pendingApplicationsCount: Number(appsRow?.c ?? 0),
      recentLogs: (logsRes.results || []).map((r) => ({
        id: r.id,
        actorEmail: r.actor_email,
        actorRole: r.actor_role,
        action: r.action,
        targetType: r.target_type,
        targetId: r.target_id,
        detailsJson: r.details_json || undefined,
        createdAt: Number(r.created_at),
      })),
    };
  }
}
