import { Hono } from 'hono';
import { Env } from '../types';
import { DbRepository } from '../db/queries';

export const recitersRouter = new Hono<{ Bindings: Env }>();

// GET /api/v1/reciters
recitersRouter.get('/', async (c) => {
  const db = new DbRepository(c.env.DB);
  const reciters = await db.listReciters();

  return c.json({
    success: true,
    total: reciters.length,
    reciters,
  });
});
