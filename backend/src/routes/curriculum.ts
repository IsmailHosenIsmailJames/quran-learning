import { Hono } from 'hono';
import { Env, CreateCustomLessonItemInput } from '../types';
import { DbRepository } from '../db/queries';
import { AUTHENTIC_17_MAKHRAJ_PRESETS } from '../data/makhrajPresets';

export const curriculumRouter = new Hono<{ Bindings: Env }>();

// GET /api/v1/curriculum/makhraj-presets
// Returns the authentic 17 Makhraj points with Bengali guidelines and zones
curriculumRouter.get('/makhraj-presets', (c) => {
  return c.json({
    success: true,
    count: AUTHENTIC_17_MAKHRAJ_PRESETS.length,
    presets: AUTHENTIC_17_MAKHRAJ_PRESETS,
  });
});

// POST /api/v1/curriculum/init-tables
// Ensures all D1 tables and indices exist
curriculumRouter.post('/init-tables', async (c) => {
  const db = new DbRepository(c.env.DB);
  await db.initTables();
  return c.json({ success: true, message: 'Curriculum & D1 database tables initialized successfully' });
});

// GET /api/v1/curriculum/:trackId/all-items
// Lists all custom vocabulary grouped by lessonId for a track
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
// Lists all custom vocabulary/letters added for a specific lesson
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

// POST /api/v1/curriculum/:trackId/:lessonId/items
// Creates or updates a custom vocabulary/letter with Makhraj info
curriculumRouter.post('/:trackId/:lessonId/items', async (c) => {
  const { trackId, lessonId } = c.req.param();
  const db = new DbRepository(c.env.DB);

  let body: any;
  try {
    body = await c.req.json();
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

  const requester = c.req.header('x-user-email') || body.createdBy || 'anonymous_qari';

  const input: CreateCustomLessonItemInput = {
    trackId,
    lessonId,
    itemId: body.itemId,
    arabicIndopak: body.arabicIndopak,
    arabicUthmani: body.arabicUthmani || body.arabicIndopak,
    transliterationBn: body.transliterationBn,
    transliterationEn: body.transliterationEn || body.transliterationBn,
    tajweedTag: body.tajweedTag || 'none',
    makhrajZoneKey: body.makhrajZoneKey,
    makhrajTitleBn: body.makhrajTitleBn,
    makhrajTitleEn: body.makhrajTitleEn,
    makhrajGuideBn: body.makhrajGuideBn,
    makhrajGuideEn: body.makhrajGuideEn,
    hintBn: body.hintBn,
    displayOrder: body.displayOrder,
    createdBy: requester,
  };

  const item = await db.upsertCustomLessonItem(input);

  return c.json(
    {
      success: true,
      message: 'Custom lesson item saved successfully',
      item,
    },
    201
  );
});

// PUT /api/v1/curriculum/:trackId/:lessonId/items/:itemId
// Updates an existing custom vocabulary/letter item
curriculumRouter.put('/:trackId/:lessonId/items/:itemId', async (c) => {
  const { trackId, lessonId, itemId } = c.req.param();
  const db = new DbRepository(c.env.DB);

  let body: any;
  try {
    body = await c.req.json();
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

  const requester = c.req.header('x-user-email') || body.createdBy || 'anonymous_qari';

  const input: CreateCustomLessonItemInput = {
    trackId,
    lessonId,
    itemId,
    arabicIndopak: body.arabicIndopak,
    arabicUthmani: body.arabicUthmani || body.arabicIndopak,
    transliterationBn: body.transliterationBn,
    transliterationEn: body.transliterationEn || body.transliterationBn,
    tajweedTag: body.tajweedTag || 'none',
    makhrajZoneKey: body.makhrajZoneKey,
    makhrajTitleBn: body.makhrajTitleBn,
    makhrajTitleEn: body.makhrajTitleEn,
    makhrajGuideBn: body.makhrajGuideBn,
    makhrajGuideEn: body.makhrajGuideEn,
    hintBn: body.hintBn,
    displayOrder: body.displayOrder,
    createdBy: requester,
  };

  const item = await db.upsertCustomLessonItem(input);

  return c.json({
    success: true,
    message: 'Custom lesson item updated successfully',
    item,
  });
});

// DELETE /api/v1/curriculum/:trackId/:lessonId/items/:itemId
// Removes a custom vocabulary item
curriculumRouter.delete('/:trackId/:lessonId/items/:itemId', async (c) => {
  const { trackId, lessonId, itemId } = c.req.param();
  const db = new DbRepository(c.env.DB);

  const deleted = await db.deleteCustomLessonItem(trackId, lessonId, itemId);
  if (!deleted) {
    return c.json({ success: false, error: 'Item not found or already deleted' }, 404);
  }

  return c.json({
    success: true,
    message: `Item ${itemId} deleted successfully`,
  });
});
