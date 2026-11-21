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

## 📚 3. Authentic Noorani & Nadiatul Qaida Curriculum Maps

### A. Noorani Qaida (14 Lessons — `Bangla-Noorani-Qaida-Latest.pdf`, pp. 5–54)

| Lesson # | Lesson ID | Title (Bangla) | Pedagogical Focus | Custom Widget View |
|:---:|:---:|:---|:---|:---|
| **01** | `noorani_l01` | হরফে মুফরাদাত (একক হরফ ২৯টি ও ১৭ মাখরাজ) | 29 standalone letters, 17 Makharij, 7 Heavy letters | `AlphabetGridView` |
| **02** | `noorani_l02` | হরকত (যবর, যের, পেশ) ও শব্দ মশক | Fathah, Kasrah, Dammah & vowel word drills | `VowelDrillView` |
| **03** | `noorani_l03` | মাখরাজের অনুশীলন ও উচ্চারণের পার্থক্য | Articulation drills & similar-sounding letter pairs | `SimilarSoundsLessonView` |
| **04** | `noorani_l04` | মুরাক্কাব (যুক্তাক্ষর ও হরফের মাথা) | Connected shapes, deconstruction & compound words | `CompoundDeconstructionView` |
| **05** | `noorani_l05` | মাদ ও লীন (মাদের হরফ, খাড়া হরকত ও লীন) | 1-Alif Madd, Khara Harakat, Leen & Tanween intro | `MaddLeenMeterLessonView` |
| **06** | `noorani_l06` | জযম (সুকূন) ও ক্বলক্বলাহ | Resting letters, 5 Qalqalah letters (ق ط ب ج د) | `QalqalahBounceView` |
| **07** | `noorani_l07` | তাশদীদ, ওয়াজিব গুন্নাহ ও আল্লাহ শব্দ | Tashdid rhythm, Wajib Ghunnah & Lam of Allah | `TashdidLessonView` |
| **08** | `noorani_l08` | মাদ্দের ১০ প্রকার ও হরুফে মুকাত্তাআত | All 10 Madd types & 14 Huruf al-Muqatta'at | `AdvancedMaddLessonView` |
| **09** | `noorani_l09` | নূন সাকিন ও তানবীন (৪ প্রকার) | Izhar, Idgham (Ma'al & Bila Ghunnah), Iqlab, Ikhfa | `NunSakinLessonView` |
| **10** | `noorani_l10` | মীম সাকিনের বিবরণ (৩ প্রকার) | Idgham-e-Shafawi, Ikhfa-e-Shafawi, Izhar-e-Shafawi | `MeemSakinLessonView` |
| **11** | `noorani_l11` | ‘র’ (ر) পড়ার নিয়ম ও ইমালাহ | Raa Pur/Bareeq cases, Waqf on Raa & Imalah | `RaaRulesLessonView` |
| **12** | `noorani_l12` | ওয়াকফ (থামার নিয়ম), সংকেত ও রসমুল খত | Waqf pauses, symbols (م ط ج ز ص لا), Sakta & Rasmul Khat | `WaqfSimulatorView` |
| **13** | `noorani_l13` | সালাতের সম্পূর্ণ দু'আসমূহ (১১টি) | Complete Salah Adhkar & Duas (Sana to Dua-e-Qunoot) | `SurahRecitationView` |
| **14** | `noorani_l14` | ১১টি সূরা (তাজবীদসহ সম্পূর্ণ তিলাওয়াত) | Al-Fatihah, Ayatul Kursi (key ayahs) & last 10 Surahs (56 ayahs) | `SurahRecitationView` |

### B. Nadiatul Qaida (18 Lessons — `Nadiatul-quran-kayda.pdf`, pp. 1–24)

| Lesson # | Lesson ID | Title (Bangla) | Custom Widget View |
|:---:|:---:|:---|:---|
| **01** | `nadiatul_l01` | ফসল ১: হরফে তাহাজ্জী (একক হরফ ৩০টি) | `AlphabetGridView` |
| **02** | `nadiatul_l02` | ফসল ২: অর্ধ-হরফ ও হরফের মাথা পরিচয় | `CompoundDeconstructionView` |
| **03** | `nadiatul_l03` | ফসল ৩: দুই হরফের মুরাক্কাব (যুক্ত রূপ) | `CompoundDeconstructionView` |
| **04** | `nadiatul_l04` | তিন ও বহু হরফের মুরাক্কাব শব্দ | `CompoundDeconstructionView` |
| **05** | `nadiatul_l05` | ফসল ৪: হরকত — যবর, যের ও পেশ (৩০টি হরফ) | `VowelDrillView` |
| **06** | `nadiatul_l06` | হরকত দিয়ে শব্দ গঠনের মশক (৩০টি শব্দ) | `VowelDrillView` |
| **07** | `nadiatul_l07` | তানবীন — দুই যবর, দুই যের ও দুই পেশ | `VowelDrillView` |
| **08** | `nadiatul_l08` | ফসল ৫: হরকত ও তানবীন মিশ্রিত শব্দের মশক | `VowelDrillView` |
| **09** | `nadiatul_l09` | জযম (সুকূন) ও ক্বলক্বলাহ মশক | `QalqalahBounceView` |
| **10** | `nadiatul_l10` | মাদের হরফ, খাড়া হরকত ও লীনের হরফ | `MaddLeenMeterLessonView` |
| **11** | `nadiatul_l11` | জযম, মাদ ও আলিফ-লাম (ক্বামারিয়্যাহ) মশক | `QalqalahBounceView` |
| **12** | `nadiatul_l12` | তাশদীদ ও ওয়াজিব গুন্নাহ মশক | `TashdidLessonView` |
| **13** | `nadiatul_l13` | তাশদীদযুক্ত কুরআনী শব্দ ও বাক্য মশক | `TashdidLessonView` |
| **14** | `nadiatul_l14` | নূন সাকিন ও তানবীন — ইযহার, ইখফা, ইদগাম ও ইক্বলাব | `NunSakinLessonView` |
| **15** | `nadiatul_l15` | ‘র’ এবং আল্লাহ শব্দের ‘লাম’ পুর-বারীক নিয়ম | `RaaRulesLessonView` |
| **16** | `nadiatul_l16` | মাদ্দের বিস্তারিত নিয়ম ও হরুফে মুকাত্তাআত | `AdvancedMaddLessonView` |
| **17** | `nadiatul_l17` | রসমুল খত ও বিশেষ কুরআনী উচ্চারণ (পৃষ্ঠা ২১) | `WaqfSimulatorView` |
| **18** | `nadiatul_l18` | পূর্ণ কুরআন তিলাওয়াত, ওয়াকফ ও কুরআনী দু'আ মশক | `SurahRecitationView` |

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
- **Run Curriculum Integrity & Unit Tests:**
  ```bash
  flutter test
  ```
  *(Verifies all 14 Noorani + 18 Nadiatul lesson JSON files, `tracks_index.json`, font hygiene, and `qaida_script_helper.dart`)*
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
