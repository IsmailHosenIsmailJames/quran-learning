#!/usr/bin/env node
/**
 * Compiles the 32 authentic Noorani (14) + Nadiatul (18) lesson JSON files from
 * quran_learning_app/assets/qaida/ into backend/dist/bundled_catalog.json
 * and optionally uploads it to Cloudflare R2 (_studio/bundled_catalog.json).
 */
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const backendDir = path.resolve(__dirname, '..');
const qaidaAssetsDir = path.resolve(backendDir, '../quran_learning_app/assets/qaida');
const distDir = path.join(backendDir, 'dist');
const outPath = path.join(distDir, 'bundled_catalog.json');

const tracksIndexPath = path.join(qaidaAssetsDir, 'tracks_index.json');
if (!fs.existsSync(tracksIndexPath)) {
  console.error(`Missing tracks_index.json at ${tracksIndexPath}`);
  process.exit(1);
}

const tracksIndex = JSON.parse(fs.readFileSync(tracksIndexPath, 'utf8'));
const compiledTracks = [];
let totalLessons = 0;
let totalItems = 0;

for (const trackMeta of tracksIndex) {
  const trackId = trackMeta.trackId;
  const lessons = [];

  for (const fileName of trackMeta.lessonFileNames || []) {
    const lessonPath = path.join(qaidaAssetsDir, trackId, fileName);
    if (!fs.existsSync(lessonPath)) {
      console.error(`Missing lesson file: ${lessonPath}`);
      process.exit(1);
    }

    const lessonJson = JSON.parse(fs.readFileSync(lessonPath, 'utf8'));
    const rawItems = Array.isArray(lessonJson.items) ? lessonJson.items : [];
    const items = rawItems.map((it, idx) => ({
      itemId: it.itemId,
      arabicIndopak: it.arabicIndopak || it.arabicUthmani || '',
      arabicUthmani: it.arabicUthmani || it.arabicIndopak || '',
      transliterationBn: it.transliterationBn || '',
      transliterationEn: it.transliterationEn || undefined,
      tajweedTag: it.tajweedTag || 'none',
      hintBn: it.hintBn || undefined,
      makhrajTitleBn: it.makhraj?.titleBn || it.makhrajTitleBn || undefined,
      displayOrder: typeof it.displayOrder === 'number' ? it.displayOrder : idx + 1,
    }));

    totalLessons += 1;
    totalItems += items.length;

    lessons.push({
      lessonId: lessonJson.lessonId,
      order: lessonJson.order ?? lessons.length + 1,
      titleBn: lessonJson.titleBn,
      titleEn: lessonJson.titleEn || lessonJson.titleBn,
      items,
    });
  }

  lessons.sort((a, b) => (a.order || 0) - (b.order || 0));

  compiledTracks.push({
    trackId,
    titleBn: trackMeta.titleBn,
    titleEn: trackMeta.titleEn || trackMeta.titleBn,
    totalLessons: lessons.length,
    lessons,
  });
}

const catalog = {
  generatedAt: new Date().toISOString(),
  tracks: compiledTracks,
};

fs.mkdirSync(distDir, { recursive: true });
fs.writeFileSync(outPath, JSON.stringify(catalog), 'utf8');

console.log(
  `Built ${outPath}: ${compiledTracks.length} tracks, ${totalLessons} lessons, ${totalItems} items.`
);

if (process.argv.includes('--upload')) {
  console.log('Uploading _studio/bundled_catalog.json to Cloudflare R2 (quran-audio-r2)...');
  const wranglerArgs = [
    'wrangler',
    'r2',
    'object',
    'put',
    'quran-audio-r2/_studio/bundled_catalog.json',
    '--file',
    outPath,
    '--content-type',
    'application/json',
  ];
  // Wrangler v4 requires --remote; Wrangler v3 writes remote by default and rejects --remote
  let wranglerVersion = '';
  try {
    wranglerVersion = execFileSync('npx', ['wrangler', '--version'], {
      cwd: backendDir,
      encoding: 'utf8',
    }).trim();
  } catch {}
  const majorMatch = wranglerVersion.match(/(\d+)\./);
  if (majorMatch && Number(majorMatch[1]) >= 4) {
    wranglerArgs.push('--remote');
  }
  execFileSync('npx', wranglerArgs, { cwd: backendDir, stdio: 'inherit' });
  console.log('Uploaded _studio/bundled_catalog.json to R2 successfully.');
}
