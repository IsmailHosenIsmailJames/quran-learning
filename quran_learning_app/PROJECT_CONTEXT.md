# 📖 Quran Learning & Tajweed Suite (Standalone Project Context)

> **For the Next AI Agent:**
> Welcome! This repository is a decoupled, hyper-focused Flutter app dedicated exclusively to **Quranic Arabic Learning (Noorani & Nadiatul Qaida)**, complete with interactive lesson views, quiz mastery system, and a **Hafiz / Qari Voice Recording Studio**.
> 
> Because this is separated from the main monolithic Quran app (`al_quran_v3`), you can develop, test, and iterate on features at lightning speed with clean context and zero cognitive overhead.

---

## 🌟 1. Project Overview & Core Goals
1. **Interactive Pedagogical Experience:** Teach Arabic letters, Harakat, Tanween, Sukun, Tashdid, Madd, Qalqalah, Nun/Meem Sakin, and Waqf according to the authentic 50-page Bangladeshi Noorani Qaida curriculum.
2. **Mastery-Driven Gamification:** Tapping & listening is for audio exploration; lesson completion and stars are earned strictly through quizzes.
3. **Hafiz / Qari Studio Engine:** An integrated continuous-recording workflow allowing certified Qaris to record authentic crystal-clear pronunciation item-by-item and sync it live to the cloud.

---

## 🏛️ 2. Architecture & File Structure

This project follows **Clean Architecture** with BLoC/Cubit state management:

```
lib/
├── firebase_options.dart            # Firebase initialization options (project: alquranwithaudio)
├── main.dart                        # Entrypoint with Hive CE, Firebase, and GetIt DI
└── src/
    ├── core/
    │   ├── di/                      # Dependency Injection (Injectable + GetIt)
    │   │   ├── injection.dart
    │   │   └── injection.config.dart
    │   ├── services/
    │   │   └── standalone_qaida_host_bridge.dart # Zero-coupling host bridge
    │   └── theme/
    │       └── app_theme.dart       # Modern Islamic Emerald/Teal Theme (Light & Dark)
    └── features/
        └── qaida/
            ├── domain/              # Entities, Repositories, Use Cases & Host Adapter
            │   ├── adapters/qaida_host_bridge.dart
            │   ├── entities/
            │   │   ├── qaida_track.dart           # Track metadata (Noorani, Nadiatul)
            │   │   ├── qaida_lesson.dart          # Lesson metadata & items list
            │   │   ├── qaida_item.dart            # Letter/word entity with glyphs & Tajweed
            │   │   ├── makhraj_info.dart          # Vocal articulation points (Makhraj 1-17)
            │   │   ├── qaida_audio_entry.dart     # Remote audio metadata
            │   │   └── qaida_lesson_progress.dart # Local progress, stars, completion
            │   ├── repositories/
            │   │   ├── i_qaida_repository.dart
            │   │   └── i_qaida_admin_repository.dart
            │   └── usecases/                      # Modular domain business logic
            ├── data/                # Data Sources, Repositories & Audio Engine
            │   ├── datasources/
            │   │   ├── qaida_curriculum_local_ds.dart # Reads assets/qaida JSON files
            │   │   ├── qaida_progress_hive_ds.dart    # Hive CE storage for student progress
            │   │   ├── qaida_audio_cache_ds.dart      # JustAudio cache manager
            │   │   ├── qaida_manifest_remote_ds.dart  # Firebase Realtime Database sync
            │   │   └── storage/                       # Audio uploader interfaces
            │   ├── services/
            │   │   └── qaida_audio_engine.dart        # Gapless audio playback & speed control
            │   └── repositories/
            │       ├── qaida_repository_impl.dart
            │       └── qaida_admin_repository_impl.dart
            └── presentation/        # Cubits, Screens, and Interactive Views
                ├── cubit/
                │   ├── qaida_home_cubit.dart          # Track selection & progress summary
                │   ├── qaida_lesson_cubit.dart        # Lesson item playback, filter, loop
                │   ├── qaida_admin_cubit.dart         # Recording studio & audio upload
                │   └── qaida_quiz_cubit.dart          # Interactive sound-to-letter quiz
                ├── screens/
                │   ├── qaida_home_screen.dart         # Track selector & 13 Noorani cards
                │   ├── qaida_lesson_screen.dart       # Adaptive router to lesson widgets
                │   ├── qaida_quiz_screen.dart         # Audio quiz with stars
                │   └── qaida_admin_dashboard_screen.dart # Hafiz recording studio overview
                └── widgets/                           # Dedicated lesson interactive components
                    ├── alphabet_grid_view.dart        # Lesson 01: Huruf al-Mufradat (29 letters)
                    ├── compound_deconstruction_view.dart # Lesson 02: Murakkabat (Isolated, Init, Med, Fin)
                    ├── vowel_drill_view.dart          # Lesson 03: Harakat (Zabar, Zer, Pesh)
                    ├── similar_sounds_lesson_view.dart# Lesson 04: Similar sounding letters (ت/ط, ذ/ز/ظ)
                    ├── madd_leen_meter_lesson_view.dart# Lesson 05: Madd (1 Alif) & Huruf al-Leen
                    ├── qalqalah_bounce_view.dart      # Lesson 06: Sukun (Jazm) & 5 Qalqalah letters
                    ├── tashdid_lesson_view.dart       # Lesson 07: Tashdid & Ghunnah
                    ├── advanced_madd_lesson_view.dart # Lesson 08: 3-Alif & 4-Alif Madd rules
                    ├── nun_sakin_lesson_view.dart     # Lesson 09: Izhar, Idgham, Iqlab, Ikhfa
                    ├── meem_sakin_lesson_view.dart    # Lesson 10: Meem Sakin 3 rules
                    ├── raa_rules_lesson_view.dart     # Lesson 11: Raa Pur & Bareek
                    ├── waqf_simulator_view.dart       # Lesson 12: Stopping rules & symbols
                    ├── surah_recitation_view.dart     # Lesson 13: Surah Fatihah & 5 Juz Amma Surahs
                    ├── qaida_item_tile.dart           # High-performance letter card
                    ├── qaida_playback_bar.dart        # Floating auto-play, speed, loop controller
                    ├── makhraj_detail_sheet.dart      # Bottom sheet showing articulation point
                    └── admin_audio_upload_sheet.dart  # Hafiz audio recorder & cloud sync
```

---

## 📚 3. Authentic Noorani Qaida Curriculum Map (13 Lessons)

All 13 lessons strictly follow the authentic 50-page Bangladeshi Noorani Qaida:

| Lesson # | Lesson ID | Title (Bangla) | Pedagogical Focus | Custom Widget View |
|:---:|:---:|:---|:---|:---|
| **01** | `noorani_01` | হরফে মুফরাদাত (একক হরফ ২৯টি) | 29 standalone letters, Makhraj 1-17, 7 Heavy letters | `AlphabetGridView` |
| **02** | `noorani_02` | হরফে মুরাক্কাবাত (যুক্ত হরফ) | Connected letter forms (শুরু, মধ্য, শেষ) & deconstruction | `CompoundDeconstructionView` |
| **03** | `noorani_03` | হরকত ও তানভীন (যবর, যের, পেশ) | Short vowels, Tanween, quick pronunciation (টান ছাড়া) | `VowelDrillView` |
| **04** | `noorani_04` | কাছাকাছি উচ্চারণের হরফ | Discriminating tricky pairs (ت/ط, ذ/ز/ظ, س/ص, ح/ه) | `SimilarSoundsLessonView` |
| **05** | `noorani_05` | মদ্দের হরফ ও লীন | 1-Alif Madd letters (Alif, Waw, Yaa) & 2 Leen letters | `MaddLeenMeterLessonView` |
| **06** | `noorani_06` | সুকূন (জযম) ও ক্বলক্বলাহ | Resting letters, 5 Qalqalah bouncing letters (ق ط ب ج د) | `QalqalahBounceView` |
| **07** | `noorani_07` | তাশদীদের মশক ও গুন্নাহ | Double emphasis, Wajib Ghunnah on Noon & Meem Mushaddad | `TashdidLessonView` |
| **08** | `noorani_08` | মাদ্দে মুত্তাছিল ও মুনফাছিল | 3-Alif & 4-Alif prolonged stretches | `AdvancedMaddLessonView` |
| **09** | `noorani_09` | নূন সাকিন ও তানভীন | ইযহার (স্পষ্ট), ইদগাম (মিলিয়ে), ইক্বলাব (মীম রূপ), ইখফা (লুকিয়ে) | `NunSakinLessonView` |
| **10** | `noorani_10` | মীম সাকিনের নিয়ম | ইদগামে শাফাবী, ইখফায়ে শাফাবী, ইযহারে শাফাবী | `MeemSakinLessonView` |
| **11** | `noorani_11` | র (ر) হরফ পড়ার নিয়ম | র-এর পুর (মোটা) ও বারীক (চিকন) নিয়ম | `RaaRulesLessonView` |
| **12** | `noorani_12` | ওয়াক্বফ ও রসমুল খত | বিরতি ও চিহ্নের নিয়ম (م, ط, ج, ز, ص, لا), গোল তা ও খাড়া যবর | `WaqfSimulatorView` |
| **13** | `noorani_13` | সূরা ফাতিহা ও শেষ ৫টি সূরা | সূরা ফাতিহা, ফীল, কুরাইশ, ইখলাস, ফালাক্ব ও নাস সম্পূর্ণ মশক | `SurahRecitationView` |

---

## 🎙️ 4. Hafiz & Qari Voice Recording Studio

The app contains an integrated recording and mastering suite for Qaris:
1. **Activation:** Tap the microphone icon in the app bar of `QaidaLessonScreen` or access via `QaidaAdminDashboardScreen`.
2. **Audio Status Indicators:**
   - 🟢 **Green badge:** Recorded and uploaded audio exists.
   - 🔴 **Red badge:** Missing audio, ready for recording.
3. **Recording Pipeline:**
   - Uses `package:record` to capture high-clarity 16-bit mono 44.1kHz AAC/M4A audio.
   - Built-in live playback test to allow the Qari to review clarity before uploading.
   - Fast continuous mode: automatically advances to the next item upon completion so the Qari can record an entire lesson in minutes.
4. **Cloud Manifest Sync:**
   - Stored in Firebase Realtime Database at `/qaida/audio_manifest/{trackId}/{lessonId}/{itemId}`.
   - Uses `QaidaManifestRemoteDataSource` with real-time stream listener (`watchManifest`).
   - Cached locally via `QaidaAudioCacheDataSource` so repeated listening is instant and offline-ready.

---

## ⚡ 5. Cloudflare & Backend Infrastructure

The project operates as a monorepo with the backend hosted on **Cloudflare Workers (Hono + TypeScript)**, **Cloudflare R2** for zero-egress audio storage, and **Cloudflare D1** for edge-distributed SQL metadata:

- **Cloudflare Worker API:** `https://quran-learning-backend.albayan-quran.workers.dev`
- **Cloudflare R2 Storage Bucket:** `quran-audio-r2` (APAC region, zero egress bandwidth costs)
- **Public Audio CDN Domain:** `https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev`
- **Cloudflare D1 Database:** `quran-learning-db` (`091bbb7b-fa4e-4651-a547-6cb6b00a6d8c`)
- **Backend Directory:** `/backend`
- **Client Audio Uploader:** `CloudflareR2AudioUploader` (`lib/src/features/qaida/data/datasources/storage/cloudflare_r2_audio_uploader.dart`)
- **Manifest Synchronization:** `QaidaManifestRemoteDataSource` directly fetches from the Cloudflare edge manifest endpoint with automatic Hive CE offline caching and Firebase fallback.

- **Dual App Separation & Play Store Publishing:**
  - This app is completely decoupled and published independently from the main Quran app (`al_quran_v3`).
  - **Android Application ID:** `com.ismail_hosen_james.quran_learning` (al_quran_v3 uses `com.ismail_hosen_james.al_bayan_quran`). Both apps can be installed side-by-side on any Android device without collision.
  - **iOS Bundle Identifier:** `com.ismailhosenjames.quranLearning`
  - **Firebase Project:** `alquranwithaudio`
    - Android App ID: `1:562324718404:android:4acecf63f1036ef869cd11`
    - iOS App ID: `1:562324718404:ios:00646df62d79d1b569cd11`
    - Active config in `android/app/google-services.json`, `firebase.json`, and `lib/firebase_options.dart`.

---

## 🎨 6. UI/UX Rules & Guidelines

1. **Pedagogical Terminology:**
   - **ALWAYS** use authentic traditional Bangla terminology: **"মশক"**, **"অনুশীলন"**, **"উচ্চারণ"**, **"বানান"**, **"মাখরাজ"**, **"হারাকাত"**.
   - **NEVER** use foreign or mechanical terms like **"ড্রিল"**.
2. **Card Spacing & Descenders:**
   - In `qaida_item_tile.dart`, always maintain `childAspectRatio: 0.82` (or greater height) with `FittedBox` on the Arabic text and adequate separation so descenders (e.g. `ع`, `غ`, `ج`, `ح`, `خ`) never collide with the Bengali pronunciation.
   - The info button is omitted from the tile face to prevent clutter; Makhraj details are accessed via long-press.
3. **Fonts:**
   - Indopak script uses `assets/fonts/Quran/Indopak Nastaleeq font.ttf` (`fontFamily: "IndopakNastaleeq"`).
   - Uthmani script uses `assets/fonts/Quran/QPC Hafs font.ttf` (`fontFamily: "QPC_Hafs"`).

---

## 🧪 7. Verification & Testing

- **Run Static Analysis:**
  ```bash
  flutter analyze
  ```
- **Run Curriculum Integrity Unit Tests:**
  ```bash
  flutter test
  ```
  *(Verifies all 13 lesson JSON files and tracks_index.json)*
- **Run Code Generation (if modifying Freezed/Injectable models):**
  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```

---

## 🚀 8. Roadmap & Next Ideas to Build

1. **Gamification & Star Streaks:**
   - Daily recitation streaks.
   - Unlockable badges for Tajweed mastery (e.g. "কলকলাহ মাস্টার", "মাখরাজ বিশারদ").
2. **Live Audio Waveform Visualizer:**
   - Visual pitch/amplitude comparison between the Qari's reference audio and the student's recorded attempt.
3. **AI Speech Recognition / Tajweed Scorer:**
   - On-device or cloud-based model to evaluate Makhraj correctness and elongation (Madd count).
4. **Interactive Letter Tracing:**
   - Canvas-based finger tracing for beginners to practice writing Arabic letter forms.
