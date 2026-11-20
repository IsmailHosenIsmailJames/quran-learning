# 📖 Al-Bayan Quran Learning & Tajweed Suite (Monorepo)

An authentic, modern Quranic Arabic Learning Platform (Noorani & Nadiatul Qaida) powered by **Flutter** for cross-platform clients, **Hafiz Voice Recording Studio**, and a high-performance **Cloudflare Workers & R2** serverless backend.

---

## 🏛️ Monorepo Architecture

```
quran_learning/
├── backend/                   # Cloudflare Workers Edge API (Hono + TypeScript)
│   ├── src/                   # R2 audio streaming, D1 database repository & manifest CMS
│   └── wrangler.jsonc         # Cloudflare bindings (R2 bucket & D1 database)
├── quran_learning_app/        # Flutter Mobile Application
│   ├── lib/                   # Clean Architecture with BLoC/Cubit
│   ├── assets/qaida/          # 13 authentic Noorani Qaida lessons JSON
│   └── assets/fonts/Quran/    # Indopak Nastaleeq & QPC Hafs Uthmani typography
└── package.json               # Root workspace scripts & tooling
```

---

## ⚡ Cloudflare Backend

- **Runtime:** Cloudflare Workers (V8 Isolates, <15ms latency globally)
- **Framework:** [Hono](https://hono.dev/) + TypeScript
- **Audio Storage:** Cloudflare R2 (`quran-audio-r2`) with **\$0 egress bandwidth fees**
- **Public Audio CDN:** High-speed edge CDN with full HTTP 206 Byte-Range streaming support
- **Database:** Cloudflare D1 (`quran-learning-db`) serverless SQLite for manifests, reciters, and Qari roles

---

## 📱 Mobile App (Flutter)

- **Pedagogy:** Authentic 50-page Bangladeshi Noorani Qaida curriculum (Lessons 1-13)
- **Gamification:** Star ratings, quiz mastery system, and Tajweed discrimination drills
- **Hafiz / Qari Studio:** Real-time audio recording studio for certified Qaris to record crystal-clear pronunciations item-by-item and sync directly to Cloudflare R2
- **Audio Engine:** `just_audio` with gapless playback, speed control, loop counters, and offline Hive CE caching

---

## 🛠️ Quick Start

```bash
# Install dependencies
npm run app:analyze     # Flutter static analysis
npm run app:test        # Curriculum integrity unit tests
npm run backend:dev     # Local Cloudflare Worker & simulated R2/D1 server
```

---

## 📄 License

Proprietary / All rights reserved.
