import { Hono } from 'hono';
import { AUTHENTIC_17_MAKHRAJ_PRESETS } from '../data/makhrajPresets';
import { TajweedRule, TajweedRuleExample } from '../data/tajweedRules';
import { DbRepository } from '../db/queries';
import { optionalAuth, requireRole } from '../middleware/auth';
import {
  AppVariables,
  CreateCustomLessonItemInput,
  CreateLessonInput,
  CustomLessonItem,
  Env,
} from '../types';

export const curriculumRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

interface TajweedRuleBody {
  id?: string;
  category?: string;
  titleBn?: string;
  titleEn?: string;
  arabicLetters?: string;
  summaryBn?: string;
  summaryEn?: string;
  detailedGuideBn?: string;
  examples?: TajweedRuleExample[];
  relatedLessonId?: string;
  colorHex?: string;
  orderIndex?: number;
  audioUrl?: string;
}

interface TrackBody {
  trackId?: string;
  titleBn?: string;
  titleEn?: string;
  descriptionBn?: string;
  descriptionEn?: string;
  level?: string;
  iconKey?: string;
  orderIndex?: number;
}

interface LessonBody extends Partial<CreateLessonInput> {
  items?: Array<Omit<CreateCustomLessonItemInput, 'trackId' | 'lessonId'>>;
}

type CustomItemBody = Partial<CreateCustomLessonItemInput>;

// GET /api/v1/curriculum/makhraj-presets
curriculumRouter.get('/makhraj-presets', (c) => {
  return c.json({
    success: true,
    count: AUTHENTIC_17_MAKHRAJ_PRESETS.length,
    presets: AUTHENTIC_17_MAKHRAJ_PRESETS,
  });
});

// GET /api/v1/curriculum/bundled-catalog
curriculumRouter.get('/bundled-catalog', async (c) => {
  try {
    const obj = await c.env.AUDIO_BUCKET.get('_studio/bundled_catalog.json');
    if (obj) {
      const json = await obj.json();
      return c.json(
        { success: true, catalog: json },
        200,
        { 'Cache-Control': 'public, max-age=300' }
      );
    }
  } catch (e) {
    console.warn('bundled-catalog read warning:', e);
  }
  return c.json({ success: true, catalog: { tracks: [] } });
});

// GET /api/v1/curriculum/tajweed-rules
curriculumRouter.get('/tajweed-rules', async (c) => {
  const db = new DbRepository(c.env.DB);
  const rules = await db.listTajweedRules();
  return c.json({
    success: true,
    count: rules.length,
    rules,
  });
});

// POST /api/v1/curriculum/tajweed-rules
curriculumRouter.post('/tajweed-rules', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  let body: TajweedRuleBody;
  try {
    body = await c.req.json<TajweedRuleBody>();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  if (!body.id || !body.titleBn || !body.summaryBn) {
    return c.json({ success: false, error: 'id, titleBn, and summaryBn are required.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const rulePayload: TajweedRule & { updatedBy?: string } = {
    id: body.id,
    category: body.category || 'general',
    titleBn: body.titleBn,
    titleEn: body.titleEn || body.titleBn,
    arabicLetters: body.arabicLetters || '',
    summaryBn: body.summaryBn,
    summaryEn: body.summaryEn || '',
    detailedGuideBn: body.detailedGuideBn || body.summaryBn,
    examples: body.examples || [],
    relatedLessonId: body.relatedLessonId,
    colorHex: body.colorHex || '#0F5A45',
    orderIndex: body.orderIndex ?? 100,
    audioUrl: body.audioUrl,
    updatedBy: authUser.email,
  };
  const saved = await db.upsertTajweedRule(rulePayload);
  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'upsert_tajweed_rule',
    targetType: 'tajweed_rule',
    targetId: saved.id,
  });

  return c.json({ success: true, rule: saved }, 201);
});

// PUT /api/v1/curriculum/tajweed-rules/:id
curriculumRouter.put('/tajweed-rules/:id', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  const { id } = c.req.param();
  let body: TajweedRuleBody;
  try {
    body = await c.req.json<TajweedRuleBody>();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  if (!body.titleBn || !body.summaryBn) {
    return c.json({ success: false, error: 'titleBn and summaryBn are required.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const rulePayload: TajweedRule & { updatedBy?: string } = {
    id,
    category: body.category || 'general',
    titleBn: body.titleBn,
    titleEn: body.titleEn || body.titleBn,
    arabicLetters: body.arabicLetters || '',
    summaryBn: body.summaryBn,
    summaryEn: body.summaryEn || '',
    detailedGuideBn: body.detailedGuideBn || body.summaryBn,
    examples: body.examples || [],
    relatedLessonId: body.relatedLessonId,
    colorHex: body.colorHex || '#0F5A45',
    orderIndex: body.orderIndex ?? 100,
    audioUrl: body.audioUrl,
    updatedBy: authUser.email,
  };
  const saved = await db.upsertTajweedRule(rulePayload);
  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'update_tajweed_rule',
    targetType: 'tajweed_rule',
    targetId: id,
  });

  return c.json({ success: true, rule: saved });
});

// POST /api/v1/curriculum/init-tables (Admin only)
curriculumRouter.post('/init-tables', requireRole('admin'), async (c) => {
  const db = new DbRepository(c.env.DB);
  await db.initTables();
  return c.json({
    success: true,
    message: 'Curriculum & D1 database tables initialized successfully',
  });
});

// ─── Tracks ──────────────────────────────────────────────────────────────────

// GET /api/v1/curriculum/tracks
curriculumRouter.get('/tracks', async (c) => {
  const db = new DbRepository(c.env.DB);
  const tracks = await db.listTracks();
  return c.json({
    success: true,
    count: tracks.length,
    tracks,
  });
});

// POST /api/v1/curriculum/tracks
curriculumRouter.post('/tracks', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  let body: TrackBody;
  try {
    body = await c.req.json<TrackBody>();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  if (!body.trackId || !body.titleBn) {
    return c.json({ success: false, error: 'trackId and titleBn are required.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const track = await db.upsertTrack({
    trackId: body.trackId,
    titleBn: body.titleBn,
    titleEn: body.titleEn,
    descriptionBn: body.descriptionBn,
    descriptionEn: body.descriptionEn,
    level: body.level,
    iconKey: body.iconKey,
    orderIndex: body.orderIndex,
    createdBy: authUser.email,
  });

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'create_track',
    targetType: 'track',
    targetId: track.trackId,
  });

  return c.json({ success: true, track }, 201);
});

// PUT /api/v1/curriculum/tracks/:trackId
curriculumRouter.put('/tracks/:trackId', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  const { trackId } = c.req.param();
  let body: TrackBody;
  try {
    body = await c.req.json<TrackBody>();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  if (!body.titleBn) {
    return c.json({ success: false, error: 'titleBn is required.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const track = await db.upsertTrack({
    trackId,
    titleBn: body.titleBn,
    titleEn: body.titleEn,
    descriptionBn: body.descriptionBn,
    descriptionEn: body.descriptionEn,
    level: body.level,
    iconKey: body.iconKey,
    orderIndex: body.orderIndex,
    createdBy: authUser.email,
  });

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'update_track',
    targetType: 'track',
    targetId: track.trackId,
  });

  return c.json({ success: true, track });
});

// DELETE /api/v1/curriculum/tracks/:trackId
curriculumRouter.delete('/tracks/:trackId', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  const { trackId } = c.req.param();
  const db = new DbRepository(c.env.DB);
  const ok = await db.deactivateTrack(trackId);
  if (!ok) {
    return c.json({ success: false, error: 'Track not found or cannot be deleted.' }, 400);
  }
  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'delete_track',
    targetType: 'track',
    targetId: trackId,
  });
  return c.json({ success: true, message: `Track ${trackId} deactivated.` });
});

// ─── Lessons ─────────────────────────────────────────────────────────────────

// GET /api/v1/curriculum/:trackId/lessons
curriculumRouter.get('/:trackId/lessons', optionalAuth, async (c) => {
  const { trackId } = c.req.param();
  const authUser = c.get('authUser');
  const includeDrafts = Boolean(authUser && c.req.query('includeDrafts') === 'true');

  const db = new DbRepository(c.env.DB);
  const lessons = await db.listLessonsForTrack(trackId, includeDrafts);
  return c.json({
    success: true,
    trackId,
    count: lessons.length,
    lessons,
  });
});

// POST /api/v1/curriculum/:trackId/lessons
curriculumRouter.post('/:trackId/lessons', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  const { trackId } = c.req.param();
  let body: LessonBody;
  try {
    body = await c.req.json<LessonBody>();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  if (!body.titleBn) {
    return c.json({ success: false, error: 'titleBn is required.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const input: CreateLessonInput = {
    trackId,
    lessonId: body.lessonId,
    orderIndex: body.orderIndex,
    titleBn: body.titleBn,
    titleEn: body.titleEn,
    subtitleBn: body.subtitleBn,
    subtitleEn: body.subtitleEn,
    ruleSummaryBn: body.ruleSummaryBn,
    ruleSummaryEn: body.ruleSummaryEn,
    detailedGuideBn: body.detailedGuideBn,
    scholarNotesBn: body.scholarNotesBn,
    lessonType: body.lessonType || 'alphabet_grid',
    gridColumns: body.gridColumns ?? 4,
    status: body.status || 'published',
    isCustom: body.isCustom ?? true,
    createdBy: authUser.email,
  };

  const lesson = await db.upsertLesson(input);
  let createdItems: CustomLessonItem[] = [];
  if (Array.isArray(body.items) && body.items.length > 0) {
    createdItems = await db.bulkUpsertCustomLessonItems(
      trackId,
      lesson.lessonId,
      body.items,
      authUser.email
    );
  }

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'create_lesson',
    targetType: 'lesson',
    targetId: lesson.id,
    details: { initialItemCount: createdItems.length },
  });

  return c.json({ success: true, lesson, items: createdItems }, 201);
});

// PUT /api/v1/curriculum/:trackId/lessons/:lessonId
curriculumRouter.put('/:trackId/lessons/:lessonId', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  const { trackId, lessonId } = c.req.param();
  let body: LessonBody;
  try {
    body = await c.req.json<LessonBody>();
  } catch {
    return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
  }

  if (!body.titleBn) {
    return c.json({ success: false, error: 'titleBn is required.' }, 400);
  }

  const db = new DbRepository(c.env.DB);
  const lesson = await db.upsertLesson({
    trackId,
    lessonId,
    orderIndex: body.orderIndex,
    titleBn: body.titleBn,
    titleEn: body.titleEn,
    subtitleBn: body.subtitleBn,
    subtitleEn: body.subtitleEn,
    ruleSummaryBn: body.ruleSummaryBn,
    ruleSummaryEn: body.ruleSummaryEn,
    detailedGuideBn: body.detailedGuideBn,
    scholarNotesBn: body.scholarNotesBn,
    lessonType: body.lessonType || 'alphabet_grid',
    gridColumns: body.gridColumns ?? 4,
    status: body.status || 'published',
    isCustom: body.isCustom ?? true,
    createdBy: authUser.email,
  });

  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'update_lesson',
    targetType: 'lesson',
    targetId: lesson.id,
  });

  return c.json({ success: true, lesson });
});

// DELETE /api/v1/curriculum/:trackId/lessons/:lessonId
curriculumRouter.delete('/:trackId/lessons/:lessonId', requireRole('admin', 'scholar'), async (c) => {
  const authUser = c.get('authUser')!;
  const { trackId, lessonId } = c.req.param();
  const db = new DbRepository(c.env.DB);
  const deleted = await db.deleteLesson(trackId, lessonId);
  if (!deleted) {
    return c.json({ success: false, error: 'Lesson not found.' }, 404);
  }
  await db.logAudit({
    actorEmail: authUser.email,
    actorRole: authUser.role,
    action: 'delete_lesson',
    targetType: 'lesson',
    targetId: `${trackId}:${lessonId}`,
  });
  return c.json({ success: true, message: `Lesson ${lessonId} deleted.` });
});

// ─── Custom Lesson Items ─────────────────────────────────────────────────────

// GET /api/v1/curriculum/:trackId/all-items
curriculumRouter.get('/:trackId/all-items', async (c) => {
  const { trackId } = c.req.param();
  const db = new DbRepository(c.env.DB);
  const itemsByLesson = await db.getAllCustomLessonItems(trackId);

  let totalCount = 0;
  for (const list of Object.values(itemsByLesson)) {
    totalCount += list.length;
  }

  return c.json({
    success: true,
    trackId,
    totalCount,
    itemsByLesson,
  });
});

// GET /api/v1/curriculum/:trackId/:lessonId/items
curriculumRouter.get('/:trackId/:lessonId/items', async (c) => {
  const { trackId, lessonId } = c.req.param();
  const db = new DbRepository(c.env.DB);
  const items = await db.getCustomLessonItems(trackId, lessonId);

  return c.json({
    success: true,
    trackId,
    lessonId,
    count: items.length,
    items,
  });
});

// POST /api/v1/curriculum/:trackId/:lessonId/items/bulk
curriculumRouter.post(
  '/:trackId/:lessonId/items/bulk',
  requireRole('admin', 'scholar', 'qari'),
  async (c) => {
    const authUser = c.get('authUser')!;
    const { trackId, lessonId } = c.req.param();
    let body: { items?: CustomItemBody[] };
    try {
      body = await c.req.json<{ items?: CustomItemBody[] }>();
    } catch {
      return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
    }

    if (!Array.isArray(body.items) || body.items.length === 0) {
      return c.json({ success: false, error: 'items array must not be empty.' }, 400);
    }

    const validItems: Array<Omit<CreateCustomLessonItemInput, 'trackId' | 'lessonId'>> = body.items
      .filter((i): i is CustomItemBody & { arabicIndopak: string; transliterationBn: string } =>
        Boolean(i && i.arabicIndopak && i.transliterationBn)
      )
      .map((i) => ({
        itemId: i.itemId,
        arabicIndopak: i.arabicIndopak,
        arabicUthmani: i.arabicUthmani,
        transliterationBn: i.transliterationBn,
        transliterationEn: i.transliterationEn,
        tajweedTag: i.tajweedTag,
        vowelCategory: i.vowelCategory,
        breakdownComponents: i.breakdownComponents,
        forms: i.forms,
        tajweedExplanationBn: i.tajweedExplanationBn,
        makhrajZoneKey: i.makhrajZoneKey,
        makhrajTitleBn: i.makhrajTitleBn,
        makhrajTitleEn: i.makhrajTitleEn,
        makhrajGuideBn: i.makhrajGuideBn,
        makhrajGuideEn: i.makhrajGuideEn,
        hintBn: i.hintBn,
        displayOrder: i.displayOrder,
        status: i.status,
      }));
    if (validItems.length === 0) {
      return c.json(
        { success: false, error: 'Each item requires arabicIndopak and transliterationBn.' },
        400
      );
    }

    const db = new DbRepository(c.env.DB);
    const saved = await db.bulkUpsertCustomLessonItems(
      trackId,
      lessonId,
      validItems,
      authUser.email
    );

    await db.logAudit({
      actorEmail: authUser.email,
      actorRole: authUser.role,
      action: 'bulk_upsert_items',
      targetType: 'lesson',
      targetId: `${trackId}:${lessonId}`,
      details: { count: saved.length },
    });

    return c.json({ success: true, count: saved.length, items: saved }, 201);
  }
);

// PUT /api/v1/curriculum/:trackId/:lessonId/items/reorder
curriculumRouter.put(
  '/:trackId/:lessonId/items/reorder',
  requireRole('admin', 'scholar', 'qari'),
  async (c) => {
    const authUser = c.get('authUser')!;
    const { trackId, lessonId } = c.req.param();
    let body: { orderedItemIds?: string[] };
    try {
      body = await c.req.json();
    } catch {
      return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
    }

    if (!Array.isArray(body.orderedItemIds) || body.orderedItemIds.length === 0) {
      return c.json({ success: false, error: 'orderedItemIds array is required.' }, 400);
    }

    const db = new DbRepository(c.env.DB);
    await db.reorderCustomLessonItems(trackId, lessonId, body.orderedItemIds);
    await db.logAudit({
      actorEmail: authUser.email,
      actorRole: authUser.role,
      action: 'reorder_items',
      targetType: 'lesson',
      targetId: `${trackId}:${lessonId}`,
      details: { count: body.orderedItemIds.length },
    });
    return c.json({ success: true, message: 'Item order updated.' });
  }
);

// POST /api/v1/curriculum/:trackId/:lessonId/items
curriculumRouter.post(
  '/:trackId/:lessonId/items',
  requireRole('admin', 'scholar', 'qari'),
  async (c) => {
    const authUser = c.get('authUser')!;
    const { trackId, lessonId } = c.req.param();
    const db = new DbRepository(c.env.DB);

    let body: CustomItemBody;
    try {
      body = await c.req.json<CustomItemBody>();
    } catch {
      return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
    }

    if (!body.arabicIndopak || !body.transliterationBn) {
      return c.json(
        {
          success: false,
          error: 'arabicIndopak and transliterationBn are required fields.',
        },
        400
      );
    }

    const input: CreateCustomLessonItemInput = {
      trackId,
      lessonId,
      itemId: body.itemId,
      arabicIndopak: body.arabicIndopak,
      arabicUthmani: body.arabicUthmani || body.arabicIndopak,
      transliterationBn: body.transliterationBn,
      transliterationEn: body.transliterationEn || body.transliterationBn,
      tajweedTag: body.tajweedTag || 'none',
      vowelCategory: body.vowelCategory,
      breakdownComponents: body.breakdownComponents,
      forms: body.forms,
      tajweedExplanationBn: body.tajweedExplanationBn,
      makhrajZoneKey: body.makhrajZoneKey,
      makhrajTitleBn: body.makhrajTitleBn,
      makhrajTitleEn: body.makhrajTitleEn,
      makhrajGuideBn: body.makhrajGuideBn,
      makhrajGuideEn: body.makhrajGuideEn,
      hintBn: body.hintBn,
      displayOrder: body.displayOrder,
      status: body.status || 'published',
      createdBy: authUser.email,
    };

    const item = await db.upsertCustomLessonItem(input);
    await db.logAudit({
      actorEmail: authUser.email,
      actorRole: authUser.role,
      action: 'upsert_item',
      targetType: 'lesson_item',
      targetId: item.id,
    });

    return c.json(
      {
        success: true,
        message: 'Custom lesson item saved successfully',
        item,
      },
      201
    );
  }
);

// PUT /api/v1/curriculum/:trackId/:lessonId/items/:itemId
curriculumRouter.put(
  '/:trackId/:lessonId/items/:itemId',
  requireRole('admin', 'scholar', 'qari'),
  async (c) => {
    const authUser = c.get('authUser')!;
    const { trackId, lessonId, itemId } = c.req.param();
    const db = new DbRepository(c.env.DB);

    let body: CustomItemBody;
    try {
      body = await c.req.json<CustomItemBody>();
    } catch {
      return c.json({ success: false, error: 'Invalid JSON payload' }, 400);
    }

    if (!body.arabicIndopak || !body.transliterationBn) {
      return c.json(
        {
          success: false,
          error: 'arabicIndopak and transliterationBn are required fields.',
        },
        400
      );
    }

    const item = await db.upsertCustomLessonItem({
      trackId,
      lessonId,
      itemId,
      arabicIndopak: body.arabicIndopak,
      arabicUthmani: body.arabicUthmani || body.arabicIndopak,
      transliterationBn: body.transliterationBn,
      transliterationEn: body.transliterationEn || body.transliterationBn,
      tajweedTag: body.tajweedTag || 'none',
      vowelCategory: body.vowelCategory,
      breakdownComponents: body.breakdownComponents,
      forms: body.forms,
      tajweedExplanationBn: body.tajweedExplanationBn,
      makhrajZoneKey: body.makhrajZoneKey,
      makhrajTitleBn: body.makhrajTitleBn,
      makhrajTitleEn: body.makhrajTitleEn,
      makhrajGuideBn: body.makhrajGuideBn,
      makhrajGuideEn: body.makhrajGuideEn,
      hintBn: body.hintBn,
      displayOrder: body.displayOrder,
      status: body.status || 'published',
      createdBy: authUser.email,
    });

    await db.logAudit({
      actorEmail: authUser.email,
      actorRole: authUser.role,
      action: 'update_item',
      targetType: 'lesson_item',
      targetId: item.id,
    });

    return c.json({
      success: true,
      message: 'Custom lesson item updated successfully',
      item,
    });
  }
);

// DELETE /api/v1/curriculum/:trackId/:lessonId/items/:itemId
curriculumRouter.delete(
  '/:trackId/:lessonId/items/:itemId',
  requireRole('admin', 'scholar', 'qari'),
  async (c) => {
    const authUser = c.get('authUser')!;
    const { trackId, lessonId, itemId } = c.req.param();
    const db = new DbRepository(c.env.DB);

    const deleted = await db.deleteCustomLessonItem(trackId, lessonId, itemId);
    if (!deleted) {
      return c.json({ success: false, error: 'Item not found or already deleted' }, 404);
    }

    await db.logAudit({
      actorEmail: authUser.email,
      actorRole: authUser.role,
      action: 'delete_item',
      targetType: 'lesson_item',
      targetId: `${trackId}:${lessonId}:${itemId}`,
    });

    return c.json({
      success: true,
      message: `Item ${itemId} deleted successfully`,
    });
  }
);
