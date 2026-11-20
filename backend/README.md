# 🌐 Al-Bayan Quran Learning - Cloudflare Backend (Edge API & Audio Engine)

This backend runs on **Cloudflare Workers** with **Hono**, **Cloudflare R2** for zero-egress audio storage, and **Cloudflare D1** for edge-distributed SQL metadata.

---

## ⚡ Active Production Infrastructure

- **Edge API Base URL:** `https://quran-learning-backend.albayan-quran.workers.dev`
- **Cloudflare R2 Bucket:** `quran-audio-r2` (Location: `APAC`, Standard Storage Class)
- **Public Audio CDN Domain:** `https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev`
- **Cloudflare D1 Database:** `quran-learning-db` (`091bbb7b-fa4e-4651-a547-6cb6b00a6d8c`)
- **Primary Admin:** `md.ismailhosenismailjames@gmail.com`

---

## 🚀 API Endpoints

### 1. System & Health
- `GET /` - Service status, database info, and timestamp
- `GET /health` - Health check (returns `OK`)

### 2. Audio Streaming & Uploads
- `PUT /api/v1/audio/upload` - Direct streaming upload from Flutter app to Cloudflare R2 bucket with automatic D1 manifest registration.
  - Headers required:
    - `x-track-id`: e.g. `noorani`
    - `x-lesson-id`: e.g. `noorani_01`
    - `x-item-id`: e.g. `noorani_01_i01`
    - `x-uploaded-by`: verified admin or Qari email
    - `x-duration-ms`: audio length in milliseconds
    - `content-type`: `audio/mp4` or `audio/mpeg`
  - Body: raw binary audio bytes (`.m4a` / `.mp3`).
- `GET /api/v1/audio/stream/:storageKey{.+}` - Global Edge streaming proxy supporting **HTTP 206 Partial Content (Byte-Range requests)** for gapless audio seeking in `just_audio`.

### 3. Curriculum & Audio Manifest
- `GET /api/v1/manifest/:trackId/:lessonId` - Returns complete audio manifest for a lesson (supports `ETag` and `If-None-Match` caching).
- `GET /api/v1/manifest/:trackId/:lessonId/:itemId` - Returns individual item audio metadata.

### 4. Reciters & Admins
- `GET /api/v1/reciters` - Lists all available authenticated Qaris and teacher styles.
- `GET /api/v1/admin/verify?email=...` - Validates if a user has Qari/Admin recording privileges.
- `GET /api/v1/admin/lesson-audit/:trackId/:lessonId` - Lesson coverage audit (recorded count, total audio duration).
- `POST /api/v1/admin/users` - Add a new verified Qari or Admin.

---

## 🛠️ Local Development & Deployment

```bash
# In backend directory
npm install

# Run local development server with offline simulated R2 & D1
npm run dev

# Deploy to Cloudflare Workers edge
npm run deploy
```
