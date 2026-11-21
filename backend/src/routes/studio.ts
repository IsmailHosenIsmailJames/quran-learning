import { Hono } from 'hono';
import { AppVariables, Env } from '../types';

export const studioRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

const STUDIO_HTML = `<!DOCTYPE html>
<html lang="bn">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>Al-Bayan হাফেজ ও আলেম স্টুডিও | Quran Learning CMS</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Amiri:wght@400;700&family=Noto+Sans+Bengali:wght@400;600;700&display=swap">
<style>
:root{--bg:#f4f7f6;--card:#ffffff;--ink:#0f172a;--muted:#64748b;--line:#e2e8f0;--pri:#0f766e;--pri2:#059669;--gold:#d97706;--red:#dc2626}
*{box-sizing:border-box}
body{margin:0;font-family:'Noto Sans Bengali',system-ui,-apple-system,sans-serif;background:var(--bg);color:var(--ink)}
.ar{font-family:'Amiri','Noto Naskh Arabic',serif;direction:rtl;unicode-bidi:bidi-override}
header{background:linear-gradient(135deg,#0f766e,#065f46);color:#fff;padding:14px 20px;display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;box-shadow:0 2px 10px rgba(0,0,0,.12)}
.brand{display:flex;align-items:center;gap:10px}
.brand h1{margin:0;font-size:18px}
.brand small{opacity:.85;display:block;font-size:12px}
.badge{display:inline-flex;align-items:center;gap:5px;padding:3px 9px;border-radius:999px;font-size:11px;font-weight:700}
.b-ok{background:#dcfce7;color:#166534}.b-miss{background:#fee2e2;color:#991b1b}.b-pend{background:#fef3c7;color:#92400e}.b-role{background:rgba(255,255,255,.18);color:#fff}
.wrap{max-width:1200px;margin:0 auto;padding:18px}
.card{background:var(--card);border:1px solid var(--line);border-radius:16px;padding:18px;box-shadow:0 1px 3px rgba(0,0,0,.04);margin-bottom:16px}
.tabs{display:flex;gap:8px;flex-wrap:wrap;margin-bottom:16px}
.tab{border:1px solid var(--line);background:#fff;padding:9px 14px;border-radius:12px;font-weight:700;cursor:pointer;font-size:13px;color:var(--ink)}
.tab.active{background:var(--pri);color:#fff;border-color:var(--pri)}
.grid{display:grid;gap:14px}.g2{grid-template-columns:repeat(auto-fit,minmax(280px,1fr))}.g3{grid-template-columns:repeat(auto-fit,minmax(210px,1fr))}
label{display:block;font-size:12px;font-weight:700;margin-bottom:4px;color:#334155}
input,select,textarea{width:100%;padding:9px 11px;border:1px solid #cbd5e1;border-radius:10px;font:inherit;font-size:13px;background:#fff}
button{font:inherit;cursor:pointer;border:none;border-radius:10px;padding:9px 14px;font-weight:700;font-size:13px;display:inline-flex;align-items:center;justify-content:center;gap:6px}
.btn-p{background:var(--pri);color:#fff}.btn-p:hover{background:#0d655e}
.btn-g{background:#f1f5f9;color:var(--ink)}.btn-r{background:var(--red);color:#fff}.btn-a{background:var(--gold);color:#fff}
button:disabled{opacity:.5;cursor:not-allowed}
.row{display:flex;gap:8px;align-items:center;flex-wrap:wrap}
.item-card{border:1px solid var(--line);border-radius:14px;padding:12px;cursor:pointer;transition:.15s;background:#fff;position:relative}
.item-card:hover{border-color:var(--pri);transform:translateY(-1px)}
.item-card.sel{border:2px solid var(--pri);background:#f0fdfa}
.ar-big{font-size:34px;text-align:center;line-height:1.4;color:var(--pri)}
.diacritics{display:flex;gap:5px;flex-wrap:wrap;margin:6px 0}
.d-btn{padding:4px 9px;background:#f0fdfa;border:1px solid #99f6e4;border-radius:8px;font-size:18px;font-family:'Amiri',serif;color:var(--pri)}
canvas{width:100%;height:64px;background:#0f172a;border-radius:10px;display:block}
.dropzone{border:2px dashed #94a3b8;border-radius:12px;padding:14px;text-align:center;font-size:12px;color:var(--muted);cursor:pointer}
.dropzone.drag{border-color:var(--pri);background:#f0fdfa}
.hidden{display:none!important}
.toast{position:fixed;bottom:18px;right:18px;background:#0f172a;color:#fff;padding:10px 16px;border-radius:12px;font-size:13px;z-index:99;box-shadow:0 6px 20px rgba(0,0,0,.25)}
table{width:100%;border-collapse:collapse;font-size:13px}
th,td{padding:9px 10px;border-bottom:1px solid var(--line);text-align:left}
</style>
</head>
<body>
<header>
  <div class="brand">
    <div style="font-size:26px">📖</div>
    <div>
      <h1>Al-Bayan হাফেজ ও আলেম স্টুডিও</h1>
      <small>Noorani, Nadiatul & Tajweed Audio + Curriculum Portal</small>
    </div>
  </div>
  <div id="userBar" class="row hidden">
    <span class="badge b-role" id="userBadge"></span>
    <button class="btn-g" onclick="openPassModal()">পাসকোড</button>
    <button class="btn-r" onclick="logout()">লগআউট</button>
  </div>
</header>

<div class="wrap">
  <!-- Auth View -->
  <div id="authView" class="grid g2">
    <div class="card">
      <h2 style="margin-top:0">ক্বারী / আলেম লগইন (Staff Sign In)</h2>
      <p style="font-size:13px;color:var(--muted)">অডিও রেকর্ড, পাঠ যোগ ও তাজবীদ যাচাই করতে অনুমোদিত ইমেইল ও পাসকোড দিন।</p>
      <div class="grid" style="gap:10px">
        <div><label>ইমেইল / আইডি</label><input id="loginEmail" placeholder="md.ismailhosenismailjames@gmail.com" /></div>
        <div><label>পাসকোড (Access Code)</label><input id="loginPass" type="password" placeholder="••••••" /></div>
        <button class="btn-p" onclick="login()">স্টুডিওতে প্রবেশ করুন</button>
      </div>
    </div>
    <div class="card">
      <h2 style="margin-top:0">নতুন হাফেজ / আলেম আবেদন</h2>
      <p style="font-size:13px;color:var(--muted)">কুরআন শিক্ষা ও তাজবীদ পাঠে অবদান রাখতে আবেদন করুন।</p>
      <div class="grid" style="gap:9px">
        <div><label>পূর্ণ নাম *</label><input id="appName" placeholder="হাফেজ মাওলানা..." /></div>
        <div><label>ইমেইল *</label><input id="appEmail" type="email" placeholder="scholar@example.com" /></div>
        <div class="grid g2">
          <div><label>যোগ্যতা (Sanad / Madrasa)</label><input id="appQual" placeholder="দাওরায়ে হাদিস / হাফেজ" /></div>
          <div><label>ভূমিকা</label><select id="appRole"><option value="qari">হাফেজ / ক্বারী</option><option value="scholar">আলেম / সম্পাদক</option></select></div>
        </div>
        <div><label>পরিচিতি (Bio)</label><textarea id="appBio" rows="2"></textarea></div>
        <button class="btn-a" onclick="submitApplication()">আবেদন জমা দিন</button>
      </div>
    </div>
  </div>

  <!-- Studio App -->
  <div id="studioView" class="hidden">
    <div id="statsRow" class="grid g3" style="margin-bottom:14px"></div>
    <div class="tabs">
      <button class="tab active" onclick="switchTab('audio',this)">🎙️ অডিও স্টুডিও</button>
      <button class="tab" onclick="switchTab('builder',this)">📚 পাঠ ও শব্দ নির্মাতা</button>
      <button class="tab" onclick="switchTab('review',this)">✅ যাচাইকরণ (QA)</button>
      <button class="tab" onclick="switchTab('staff',this)">👥 ক্বারী ও আলেম</button>
    </div>

    <!-- TAB 1: Audio Studio -->
    <div id="tab-audio" class="tab-panel">
      <div class="card">
        <div class="grid g3">
          <div><label>কারিকুলাম ট্র্যাক</label><select id="selTrack" onchange="onTrackChange()"></select></div>
          <div><label>অধ্যায় / পাঠ</label><select id="selLesson" onchange="onLessonChange()"></select></div>
          <div><label>ক্বারী প্রোফাইল (Reciter)</label><select id="selReciter" onchange="onLessonChange()"></select></div>
        </div>
        <div class="row" style="margin-top:12px;justify-content:space-between">
          <div class="row">
            <span id="lessonCoverage" class="badge b-pend">লোড হচ্ছে...</span>
            <label style="display:inline-flex;align-items:center;gap:6px;margin:0;cursor:pointer">
              <input type="checkbox" id="chkMissing" onchange="renderItemsGrid()" style="width:auto" /> শুধু মিসিং অডিও দেখান
            </label>
            <label style="display:inline-flex;align-items:center;gap:6px;margin:0;cursor:pointer">
              <input type="checkbox" id="chkAutoNext" checked style="width:auto" /> আপলোডের পর স্বয়ংক্রিয় পরবর্তী মিসিং
            </label>
          </div>
          <button class="btn-g" onclick="selectIntroItem()">📢 পাঠ পরিচিতি ভয়েস (__lesson_intro__)</button>
        </div>
      </div>

      <div class="grid g2">
        <div class="card">
          <h3 style="margin-top:0">আইটেম তালিকা</h3>
          <div id="itemsGrid" class="grid g3" style="max-height:540px;overflow:auto"></div>
        </div>
        <div class="card" id="recorderPanel">
          <h3 style="margin-top:0">রেকর্ডিং ও আপলোড কনসোল</h3>
          <div id="activeItemBox" style="background:#f8fafc;border-radius:12px;padding:12px;margin-bottom:12px">
            <div style="font-size:12px;color:var(--muted)" id="activeItemId">একটি আইটেম নির্বাচন করুন</div>
            <div class="ar-big" id="activeItemAr">بِسْمِ اللّٰهِ</div>
            <div style="text-align:center;font-weight:700" id="activeItemBn">-</div>
            <div style="text-align:center;font-size:12px;color:var(--muted);margin-top:4px" id="activeItemHint"></div>
            <div id="liveAudioBox" class="row" style="justify-content:center;margin-top:8px"></div>
          </div>

          <canvas id="waveCanvas" width="480" height="64"></canvas>
          <div class="row" style="margin:12px 0">
            <button id="btnRec" class="btn-r" onclick="toggleRecord()">🎙️ রেকর্ড শুরু</button>
            <button id="btnPlayTake" class="btn-g" onclick="playTake()" disabled>▶ টেক শুনুন</button>
            <span id="recTimer" style="font-weight:700;font-size:13px">00:00</span>
          </div>

          <div class="dropzone" id="dropZone" onclick="document.getElementById('fileInput').click()">
            অথবা অডিও ফাইল (.m4a, .mp3, .wav, .webm) এখানে টেনে আনুন বা ক্লিক করুন
            <input id="fileInput" type="file" accept="audio/*" class="hidden" onchange="onFilePicked(this.files[0])" />
          </div>

          <div class="row" style="margin-top:12px;justify-content:space-between">
            <label style="display:inline-flex;align-items:center;gap:6px;margin:0">
              <input type="checkbox" id="chkReview" style="width:auto" /> QA রিভিউয়ের জন্য পাঠান
            </label>
            <div class="row">
              <button id="btnDelAudio" class="btn-r hidden" onclick="deleteCurrentAudio()">মুছুন</button>
              <button id="btnUpload" class="btn-p" onclick="uploadTake()" disabled>☁️ আপলোড ও পাবলিশ</button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- TAB 2: Lesson & Item Builder -->
    <div id="tab-builder" class="tab-panel hidden">
      <div class="grid g2">
        <div class="card">
          <h3 style="margin-top:0">নতুন ট্র্যাক / পাঠ তৈরি বা সম্পাদনা</h3>
          <div class="grid" style="gap:9px">
            <div class="grid g2">
              <div><label>ট্র্যাক ID *</label><input id="bTrackId" value="noorani" /></div>
              <div><label>পাঠ ID (খালি রাখলে অটো)</label><input id="bLessonId" placeholder="যেমন: noorani_custom_14" /></div>
            </div>
            <div class="grid g2">
              <div><label>পাঠের বাংলা নাম *</label><input id="bTitleBn" placeholder="নতুন তাজবীদ অনুশীলন" /></div>
              <div><label>English Title</label><input id="bTitleEn" placeholder="New Tajweed Practice" /></div>
            </div>
            <div class="grid g2">
              <div><label>ধরন (Lesson Type)</label><select id="bType">
                <option value="alphabet_grid">alphabet_grid (একক হরফ)</option>
                <option value="vowel_drill">vowel_drill (হারাকাত/তানভীন)</option>
                <option value="similar_sounds_comparison">similar_sounds_comparison</option>
                <option value="compound_deconstruction">compound_deconstruction</option>
                <option value="madd_leen_meter">madd_leen_meter</option>
                <option value="qalqalah_bounce">qalqalah_bounce</option>
                <option value="tashdid_rhythm">tashdid_rhythm</option>
                <option value="advanced_madd">advanced_madd</option>
                <option value="nun_sakin_rules">nun_sakin_rules</option>
                <option value="meem_sakin_rules">meem_sakin_rules</option>
                <option value="raa_rules">raa_rules</option>
                <option value="waqf_simulator">waqf_simulator</option>
                <option value="surah_recitation">surah_recitation</option>
              </select></div>
              <div><label>ক্রম (Order)</label><input id="bOrder" type="number" value="14" /></div>
            </div>
            <div><label>সংক্ষিপ্ত নিয়ম (Rule Summary)</label><textarea id="bRuleBn" rows="2"></textarea></div>
            <div><label>আলেমদের বিস্তারিত ব্যাখ্যা (Detailed Guide)</label><textarea id="bGuideBn" rows="3"></textarea></div>
            <button class="btn-p" onclick="saveLessonMeta()">পাঠ সংরক্ষণ করুন</button>
          </div>
          <hr style="border:none;border-top:1px solid var(--line);margin:16px 0" />
          <h4 style="margin:0 0 8px">দ্রুত নতুন ট্র্যাক যোগ (Track)</h4>
          <div class="grid g2">
            <input id="ntId" placeholder="track_id (e.g. ampara)" />
            <input id="ntBn" placeholder="বাংলা নাম (যেমন: আমপারা তাজবীদ)" />
          </div>
          <button class="btn-a" style="margin-top:8px" onclick="createTrack()">নতুন ট্র্যাক তৈরি</button>
        </div>

        <div class="card">
          <h3 style="margin-top:0">পাঠে নতুন হরফ / শব্দ ও মাখরাজ যোগ</h3>
          <div class="grid" style="gap:9px">
            <div class="grid g2">
              <div><label>ট্র্যাক</label><input id="iTrackId" value="noorani" /></div>
              <div><label>পাঠ ID *</label><input id="iLessonId" value="noorani_l01" /></div>
            </div>
            <div>
              <label>আরবি টেক্সট (ইন্দোপাক) *</label>
              <input id="iAr" class="ar" style="font-size:24px" placeholder="بَ" />
              <div class="diacritics" id="diacriticBar"></div>
            </div>
            <div class="grid g2">
              <div><label>বাংলা উচ্চারণ *</label><input id="iBn" placeholder="বা" /></div>
              <div><label>English Transliteration</label><input id="iEn" placeholder="Ba" /></div>
            </div>
            <div class="grid g2">
              <div><label>তাজবীদ ট্যাগ</label><select id="iTag">
                <option value="none">সাধারণ (none)</option>
                <option value="heavy">মোটা হরফ (heavy)</option>
                <option value="qalqalah">ক্বলক্বলাহ (qalqalah)</option>
                <option value="ghunnah">গুন্নাহ (ghunnah)</option>
                <option value="wajib_ghunnah">ওয়াজিব গুন্নাহ</option>
                <option value="madd">মাদ্দ (madd)</option>
                <option value="ikhfa">ইখফা</option>
                <option value="idgham">ইদগাম</option>
                <option value="iqlab">ইক্বলাব</option>
                <option value="meem_sakin">মীম সাকিন</option>
                <option value="raa_rule">র-এর নিয়ম</option>
              </select></div>
              <div><label>মাখরাজ প্রিসেট (১-১৭)</label><select id="iMakhraj"></select></div>
            </div>
            <div><label>শিক্ষার্থীদের জন্য টিপস / ব্যাখ্যা</label><input id="iHint" placeholder="উচ্চারণের নিয়ম..." /></div>
            <button class="btn-p" onclick="saveSingleItem()">শব্দ ও মাখরাজ যোগ করুন</button>
          </div>
          <hr style="border:none;border-top:1px solid var(--line);margin:16px 0" />
          <h4 style="margin:0 0 6px">বাল্ক ইমপোর্ট (প্রতি লাইনে: আরবি | বাংলা উচ্চারণ | তাজবীদ | টিপস)</h4>
          <textarea id="bulkLines" rows="3" placeholder="كِتَابٌ | কিতাবুন | none | স্পষ্ট উচ্চারণ&#10;إِنَّ | ইন্না | wajib_ghunnah | নূনে ওয়াজিব গুন্নাহ"></textarea>
          <button class="btn-a" style="margin-top:8px" onclick="bulkImportItems()">বাল্ক ইমপোর্ট করুন</button>
        </div>
      </div>
    </div>

    <!-- TAB 3: QA Review Queue -->
    <div id="tab-review" class="tab-panel hidden">
      <div class="card">
        <div class="row" style="justify-content:space-between;margin-bottom:10px">
          <h3 style="margin:0">আলেম যাচাইকরণ কিউ (Pending Review Audio)</h3>
          <button class="btn-g" onclick="loadPending()">রিফ্রেশ</button>
        </div>
        <div id="pendingList">লোড হচ্ছে...</div>
      </div>
    </div>

    <!-- TAB 4: Reciters & Scholars -->
    <div id="tab-staff" class="tab-panel hidden">
      <div class="grid g2">
        <div class="card">
          <h3 style="margin-top:0">ক্বারী তালিকা ও প্রোফাইল যোগ</h3>
          <div id="recitersList" style="margin-bottom:12px"></div>
          <div class="grid" style="gap:8px">
            <div class="grid g2"><input id="rName" placeholder="ক্বারীর নাম *" /><input id="rQual" placeholder="সনদ / মাদরাসা" /></div>
            <div class="grid g2"><input id="rQiraat" value="Hafs an Asim" /><input id="rBio" placeholder="সংক্ষিপ্ত পরিচিতি" /></div>
            <button class="btn-p" onclick="saveReciter()">নতুন ক্বারী প্রোফাইল যোগ</button>
          </div>
        </div>
        <div class="card">
          <h3 style="margin-top:0">অনুমোদিত আলেম ও ক্বারী (Admin Only)</h3>
          <div id="staffList" style="margin-bottom:12px"></div>
          <div class="grid" style="gap:8px">
            <div class="grid g2"><input id="uEmail" placeholder="ইমেইল *" /><input id="uName" placeholder="নাম" /></div>
            <div class="grid g3">
              <select id="uRole"><option value="qari">qari</option><option value="scholar">scholar</option><option value="reviewer">reviewer</option><option value="admin">admin</option></select>
              <input id="uPass" type="password" placeholder="পাসকোড (৬+ অক্ষর)" />
              <input id="uQual" placeholder="যোগ্যতা" />
            </div>
            <button class="btn-p" onclick="saveStaffUser()">স্টাফ যোগ / আপডেট</button>
          </div>
          <h4 style="margin:16px 0 6px">আবেদন তালিকা (Applications)</h4>
          <div id="appsList"></div>
        </div>
      </div>
      <div class="card">
        <h3 style="margin-top:0">সাম্প্রতিক অডিট লগ</h3>
        <div id="logsList"></div>
      </div>
    </div>
  </div>
</div>

<!-- Change Passcode Modal -->
<div id="passModal" class="hidden" style="position:fixed;inset:0;background:rgba(0,0,0,.45);display:flex;align-items:center;justify-content:center;z-index:80">
  <div class="card" style="width:360px;max-width:92vw">
    <h3 style="margin-top:0">পাসকোড পরিবর্তন</h3>
    <div class="grid" style="gap:8px">
      <input id="curPass" type="password" placeholder="বর্তমান পাসকোড" />
      <input id="newPass" type="password" placeholder="নতুন পাসকোড (কমপক্ষে ৬ অক্ষর)" />
      <div class="row" style="justify-content:flex-end">
        <button class="btn-g" onclick="closePassModal()">বাতিল</button>
        <button class="btn-p" onclick="changePasscode()">সংরক্ষণ</button>
      </div>
    </div>
  </div>
</div>

<div id="toast" class="toast hidden"></div>

<script>
const API = '';
const BUNDLED_TRACKS = [
  {trackId:'noorani',titleBn:'নূরানী কায়দা',lessons:[
    {lessonId:'noorani_l01',order:1,titleBn:'১. হরফে মুফরাদাত (একক হরফ ২৯টি ও ১৭ মাখরাজ)'},
    {lessonId:'noorani_l02',order:2,titleBn:'২. হরকত (যবর, যের, পেশ) ও শব্দ মশক'},
    {lessonId:'noorani_l03',order:3,titleBn:'৩. মাখরাজের অনুশীলন ও উচ্চারণের পার্থক্য'},
    {lessonId:'noorani_l04',order:4,titleBn:'৪. মুরাক্কাব (যুক্তাক্ষর ও হরফের মাথা)'},
    {lessonId:'noorani_l05',order:5,titleBn:'৫. মাদ ও লীন (মাদের হরফ, খাড়া হরকত ও লীন)'},
    {lessonId:'noorani_l06',order:6,titleBn:'৬. জযম (সুকূন) ও ক্বলক্বলাহ'},
    {lessonId:'noorani_l07',order:7,titleBn:'৭. তাশদীদ, ওয়াজিব গুন্নাহ ও আল্লাহ শব্দ'},
    {lessonId:'noorani_l08',order:8,titleBn:'৮. মাদ্দের ১০ প্রকার ও হরুফে মুকাত্তাআত'},
    {lessonId:'noorani_l09',order:9,titleBn:'৯. নূন সাকিন ও তানবীন (৪ প্রকার)'},
    {lessonId:'noorani_l10',order:10,titleBn:'১০. মীম সাকিনের বিবরণ (৩ প্রকার)'},
    {lessonId:'noorani_l11',order:11,titleBn:'১১. ‘র’ (ر) পড়ার নিয়ম ও ইমালাহ'},
    {lessonId:'noorani_l12',order:12,titleBn:'১২. ওয়াকফ (থামার নিয়ম), সংকেত ও রসমুল খত'},
    {lessonId:'noorani_l13',order:13,titleBn:'১৩. সালাতের সম্পূর্ণ দু\'আসমূহ (১১টি)'},
    {lessonId:'noorani_l14',order:14,titleBn:'১৪. ১১টি সূরা (তাজবীদসহ সম্পূর্ণ তিলাওয়াত)'}
  ]},
  {trackId:'nadiatul',titleBn:'নাদিয়াতুল কায়দা',lessons:[
    {lessonId:'nadiatul_l01',order:1,titleBn:'১. ফসল ১: হরফে তাহাজ্জী (একক হরফ ৩০টি)'},
    {lessonId:'nadiatul_l02',order:2,titleBn:'২. ফসল ২: অর্ধ-হরফ ও হরফের মাথা পরিচয়'},
    {lessonId:'nadiatul_l03',order:3,titleBn:'৩. ফসল ৩: দুই হরফের মুরাক্কাব (যুক্ত রূপ)'},
    {lessonId:'nadiatul_l04',order:4,titleBn:'৪. তিন ও বহু হরফের মুরাক্কাব শব্দ'},
    {lessonId:'nadiatul_l05',order:5,titleBn:'৫. ফসল ৪: হরকত — যবর, যের ও পেশ (৩০টি হরফ)'},
    {lessonId:'nadiatul_l06',order:6,titleBn:'৬. হরকত দিয়ে শব্দ গঠনের মশক (৩০টি শব্দ)'},
    {lessonId:'nadiatul_l07',order:7,titleBn:'৭. তানবীন — দুই যবর, দুই যের ও দুই পেশ'},
    {lessonId:'nadiatul_l08',order:8,titleBn:'৮. ফসল ৫: হরকত ও তানবীন মিশ্রিত শব্দের মশক'},
    {lessonId:'nadiatul_l09',order:9,titleBn:'৯. জযম (সুকূন) ও ক্বলক্বলাহ মশক'},
    {lessonId:'nadiatul_l10',order:10,titleBn:'১০. মাদের হরফ, খাড়া হরকত ও লীনের হরফ'},
    {lessonId:'nadiatul_l11',order:11,titleBn:'১১. জযম, মাদ ও আলিফ-লাম (ক্বামারিয়্যাহ) মশক'},
    {lessonId:'nadiatul_l12',order:12,titleBn:'১২. তাশদীদ ও ওয়াজিব গুন্নাহ মশক'},
    {lessonId:'nadiatul_l13',order:13,titleBn:'১৩. তাশদীদযুক্ত কুরআনী শব্দ ও বাক্য মশক'},
    {lessonId:'nadiatul_l14',order:14,titleBn:'১৪. নূন সাকিন ও তানবীন — ইযহার, ইখফা, ইদগাম ও ইক্বলাব'},
    {lessonId:'nadiatul_l15',order:15,titleBn:'১৫. ‘র’ এবং আল্লাহ শব্দের ‘লাম’ পুর-বারীক নিয়ম'},
    {lessonId:'nadiatul_l16',order:16,titleBn:'১৬. মাদ্দের বিস্তারিত নিয়ম ও হরুফে মুকাত্তাআত'},
    {lessonId:'nadiatul_l17',order:17,titleBn:'১৭. রসমুল খত ও বিশেষ কুরআনী উচ্চারণ (পৃষ্ঠা ২১)'},
    {lessonId:'nadiatul_l18',order:18,titleBn:'১৮. পূর্ণ কুরআন তিলাওয়াত, ওয়াকফ ও কুরআনী দু\'আ মশক'}
  ]},
  {trackId:'tajweed_pro',titleBn:'তাজবীদ ও তিলাওয়াত মাস্টারি',lessons:Array.from({length:5},(_,i)=>({lessonId:'tajweed_pro_l'+String(i+1).padStart(2,'0'),order:i+1,titleBn:'তাজবীদ পাঠ '+(i+1)}))}
];
const DIACRITICS = ['َ','ِ','ُ','ً','ٍ','ٌ','ْ','ّ','ٰ','ٓ','ٱ'];
let token = localStorage.getItem('qb_token') || '';
let me = null, tracks = [], bundledCatalogMap = {}, currentItems = [], currentManifest = {}, selectedItem = null;
let makhrajPresets = [], reciters = [];
let mediaRec = null, chunks = [], takeBlob = null, takeDurationMs = 0, recStart = 0, recTick = null;
let audioCtx = null, analyser = null, animId = null, previewAudio = new Audio();

function esc(s){return String(s??'').replace(/[&<>"']/g,m=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[m]))}
function toast(msg, err){const t=document.getElementById('toast');t.textContent=msg;t.style.background=err?'#991b1b':'#0f172a';t.classList.remove('hidden');setTimeout(()=>t.classList.add('hidden'),3200)}
async function api(path, opts={}){
  const headers = Object.assign({}, opts.headers||{});
  if(token) headers['Authorization'] = 'Bearer ' + token;
  if(opts.json){headers['Content-Type']='application/json'; opts.body=JSON.stringify(opts.json);}
  const res = await fetch(API + path, Object.assign({}, opts, {headers}));
  const data = await res.json().catch(()=>({}));
  if(!res.ok) throw new Error(data.error || ('HTTP '+res.status));
  return data;
}
function switchTab(id, btn){
  document.querySelectorAll('.tab-panel').forEach(p=>p.classList.add('hidden'));
  document.querySelectorAll('.tab').forEach(b=>b.classList.remove('active'));
  document.getElementById('tab-'+id).classList.remove('hidden');
  btn.classList.add('active');
  if(id==='review') loadPending();
  if(id==='staff') loadStaffAndLogs();
}
async function init(){
  document.getElementById('diacriticBar').innerHTML = DIACRITICS.map(d=>'<button type="button" class="d-btn" onclick="insertDiacritic(\\''+d+'\\')">'+d+'</button>').join('');
  const dz = document.getElementById('dropZone');
  dz.ondragover = e => {e.preventDefault(); dz.classList.add('drag')};
  dz.ondragleave = () => dz.classList.remove('drag');
  dz.ondrop = e => {e.preventDefault(); dz.classList.remove('drag'); if(e.dataTransfer.files[0]) onFilePicked(e.dataTransfer.files[0]);};
  if(token){
    try{ const r = await api('/api/v1/auth/me'); me = r.user; showStudio(); }
    catch{ localStorage.removeItem('qb_token'); token=''; }
  }
}
function insertDiacritic(ch){
  const el = document.getElementById('iAr');
  const pos = el.selectionStart || el.value.length;
  el.value = el.value.slice(0,pos) + ch + el.value.slice(pos);
  el.focus();
}
async function login(){
  try{
    const email = document.getElementById('loginEmail').value.trim();
    const passcode = document.getElementById('loginPass').value;
    const r = await api('/api/v1/auth/login',{method:'POST',json:{email,passcode}});
    token = r.token; me = r.user; localStorage.setItem('qb_token', token);
    showStudio(); toast('স্বাগতম, ' + (me.name||me.email));
  }catch(e){ toast(e.message, true); }
}
async function logout(){
  try{ await api('/api/v1/auth/logout',{method:'POST'}); }catch{}
  token=''; me=null; localStorage.removeItem('qb_token');
  document.getElementById('studioView').classList.add('hidden');
  document.getElementById('userBar').classList.add('hidden');
  document.getElementById('authView').classList.remove('hidden');
}
async function submitApplication(){
  try{
    await api('/api/v1/auth/register-request',{method:'POST',json:{
      name:document.getElementById('appName').value,
      email:document.getElementById('appEmail').value,
      qualification:document.getElementById('appQual').value,
      requestedRole:document.getElementById('appRole').value,
      bio:document.getElementById('appBio').value,
    }});
    toast('আবেদন সফলভাবে জমা হয়েছে!');
  }catch(e){ toast(e.message, true); }
}
async function showStudio(){
  document.getElementById('authView').classList.add('hidden');
  document.getElementById('studioView').classList.remove('hidden');
  document.getElementById('userBar').classList.remove('hidden');
  document.getElementById('userBadge').textContent = (me.name||me.email) + ' • ' + me.role.toUpperCase();
  await Promise.all([loadStats(), loadTracksAndPresets(), loadReciters()]);
}
async function loadStats(){
  try{
    const s = await api('/api/v1/admin/stats');
    document.getElementById('statsRow').innerHTML = [
      ['মোট প্রকাশিত অডিও', s.publishedAudioCount],
      ['রিভিউ অপেক্ষমাণ', s.pendingAudioCount],
      ['কাস্টম শব্দ / পাঠ', s.customItemsCount + ' / ' + s.customLessonsCount],
    ].map(([k,v])=>'<div class="card" style="margin:0;padding:12px"><div style="font-size:12px;color:var(--muted)">'+k+'</div><div style="font-size:22px;font-weight:700;color:var(--pri)">'+v+'</div></div>').join('');
    document.getElementById('logsList').innerHTML = (s.recentLogs||[]).map(l=>'<div style="font-size:12px;padding:4px 0;border-bottom:1px solid var(--line)"><b>'+esc(l.action)+'</b> • '+esc(l.targetId)+' <span style="color:var(--muted)">('+esc(l.actorEmail)+')</span></div>').join('');
  }catch{}
}
async function loadTracksAndPresets(){
  const [tr, mp, bc] = await Promise.all([
    api('/api/v1/curriculum/tracks'),
    api('/api/v1/curriculum/makhraj-presets'),
    api('/api/v1/curriculum/bundled-catalog').catch(()=>({catalog:{tracks:[]}}))
  ]);
  makhrajPresets = mp.presets || [];
  document.getElementById('iMakhraj').innerHTML = '<option value="0">প্রযোজ্য নয়</option>' + makhrajPresets.map(p=>'<option value="'+p.id+'">'+esc(p.titleBn)+' ('+esc(p.letters)+')</option>').join('');
  const map = new Map(BUNDLED_TRACKS.map(t=>[t.trackId, Object.assign({}, t)]));
  bundledCatalogMap = {};
  for(const ct of (bc.catalog?.tracks||[])){
    map.set(ct.trackId, {trackId:ct.trackId,titleBn:ct.titleBn,lessons:(ct.lessons||[]).map(l=>({lessonId:l.lessonId,order:l.order,titleBn:l.titleBn}))});
    for(const l of (ct.lessons||[])) bundledCatalogMap[ct.trackId+':'+l.lessonId] = l.items || [];
  }
  for(const t of (tr.tracks||[])) if(!map.has(t.trackId)) map.set(t.trackId,{trackId:t.trackId,titleBn:t.titleBn,lessons:[]});
  tracks = Array.from(map.values());
  document.getElementById('selTrack').innerHTML = tracks.map(t=>'<option value="'+esc(t.trackId)+'">'+esc(t.titleBn)+'</option>').join('');
  await onTrackChange();
}
async function loadReciters(){
  const r = await api('/api/v1/reciters');
  reciters = r.reciters || [];
  document.getElementById('selReciter').innerHTML = reciters.map(x=>'<option value="'+esc(x.id)+'">'+esc(x.name)+'</option>').join('');
  document.getElementById('recitersList').innerHTML = reciters.map(x=>'<div class="row" style="justify-content:space-between;padding:6px 0;border-bottom:1px solid var(--line)"><div><b>'+esc(x.name)+'</b> <small style="color:var(--muted)">('+esc(x.id)+' • '+x.recordingCount+' অডিও)</small></div></div>').join('');
}
async function onTrackChange(){
  const trackId = document.getElementById('selTrack').value;
  document.getElementById('bTrackId').value = trackId;
  document.getElementById('iTrackId').value = trackId;
  const bt = tracks.find(t=>t.trackId===trackId);
  const dyn = await api('/api/v1/curriculum/'+encodeURIComponent(trackId)+'/lessons?includeDrafts=true').catch(()=>({lessons:[]}));
  const lMap = new Map((bt?.lessons||[]).map(l=>[l.lessonId, l]));
  for(const l of (dyn.lessons||[])) lMap.set(l.lessonId, l);
  const lessons = Array.from(lMap.values()).sort((a,b)=>(a.order||a.orderIndex||0)-(b.order||b.orderIndex||0));
  document.getElementById('selLesson').innerHTML = lessons.map(l=>'<option value="'+esc(l.lessonId)+'">পাঠ '+String(l.order||l.orderIndex||'')+': '+esc(l.titleBn)+'</option>').join('');
  await onLessonChange();
}
async function onLessonChange(){
  const trackId = document.getElementById('selTrack').value;
  const lessonId = document.getElementById('selLesson').value;
  const reciterId = document.getElementById('selReciter').value || 'default';
  if(!lessonId) return;
  document.getElementById('iLessonId').value = lessonId;
  const [itemsRes, manRes] = await Promise.all([
    api('/api/v1/curriculum/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'/items').catch(()=>({items:[]})),
    api('/api/v1/manifest/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'?reciterId='+encodeURIComponent(reciterId)+'&includePending=true').catch(()=>({entries:{}})),
  ]);
  currentManifest = manRes.entries || {};
  if(manRes.introAudio) currentManifest['__lesson_intro__'] = manRes.introAudio;
  const customMap = new Map();
  for(const bi of (bundledCatalogMap[trackId+':'+lessonId]||[])) customMap.set(bi.itemId, bi);
  for(const ci of (itemsRes.items||[])) customMap.set(ci.itemId, ci);
  for(const [k,v] of Object.entries(currentManifest)){
    if(k!=='__lesson_intro__' && !customMap.has(k)){
      customMap.set(k,{itemId:k,arabicIndopak:k,transliterationBn:'(ম্যানিফেস্ট আইটেম)',displayOrder:999});
    }
  }
  currentItems = Array.from(customMap.values()).sort((a,b)=>(a.displayOrder||0)-(b.displayOrder||0));
  const pubCount = Object.keys(currentManifest).filter(k=>k!=='__lesson_intro__').length;
  document.getElementById('lessonCoverage').textContent = 'রেকর্ডেড: ' + pubCount + ' • কাস্টম শব্দ: ' + (itemsRes.items||[]).length;
  renderItemsGrid();
  if(currentItems.length>0) selectItem(currentItems[0]); else selectIntroItem();
}
function renderItemsGrid(){
  const onlyMissing = document.getElementById('chkMissing').checked;
  const list = onlyMissing ? currentItems.filter(i=>!currentManifest[i.itemId]) : currentItems;
  if(list.length===0){
    document.getElementById('itemsGrid').innerHTML = '<div style="grid-column:1/-1;color:var(--muted);font-size:13px">এই পাঠে প্রদর্শনের মতো কাস্টম আইটেম নেই। ডানদিকে কাস্টম শব্দ যোগ করুন অথবা যেকোনো itemId সরাসরি রেকর্ড করতে নিচে "পাঠ পরিচিতি" বা মোবাইল অ্যাপ থেকে শব্দ যোগ করুন।</div>';
    return;
  }
  document.getElementById('itemsGrid').innerHTML = list.map(it=>{
    const m = currentManifest[it.itemId];
    const st = m ? (m.status==='pending_review' ? '<span class="badge b-pend">রিভিউ</span>' : '<span class="badge b-ok">v'+m.version+'</span>') : '<span class="badge b-miss">নেই</span>';
    const selCls = selectedItem && selectedItem.itemId===it.itemId ? ' sel' : '';
    return '<div class="item-card'+selCls+'" onclick="selectItemById(\\''+esc(it.itemId)+'\\')">'+st+'<div class="ar-big">'+esc(it.arabicIndopak)+'</div><div style="text-align:center;font-weight:700;font-size:12px">'+esc(it.transliterationBn)+'</div><div style="text-align:center;font-size:10px;color:var(--muted)">'+esc(it.itemId)+'</div></div>';
  }).join('');
}
function selectItemById(id){const it=currentItems.find(x=>x.itemId===id); if(it) selectItem(it);}
function selectIntroItem(){
  selectItem({itemId:'__lesson_intro__',arabicIndopak:'اَلْمُقَدِّمَة',transliterationBn:'পাঠ পরিচিতি ও ওস্তাদের নির্দেশনা',hintBn:'শিক্ষার্থীরা পাঠ শুরুর আগে এই ভয়েস গাইড শুনবে'});
}
function selectItem(it){
  selectedItem = it;
  document.getElementById('activeItemId').textContent = it.itemId;
  document.getElementById('activeItemAr').textContent = it.arabicIndopak;
  document.getElementById('activeItemBn').textContent = it.transliterationBn;
  document.getElementById('activeItemHint').textContent = it.hintBn || it.makhrajTitleBn || '';
  const m = currentManifest[it.itemId];
  const liveBox = document.getElementById('liveAudioBox');
  const delBtn = document.getElementById('btnDelAudio');
  if(m){
    liveBox.innerHTML = '<audio controls src="'+esc(m.url)+'" style="height:34px;max-width:100%"></audio>';
    delBtn.classList.remove('hidden');
  } else {
    liveBox.innerHTML = '<span class="badge b-miss">এখনো কোনো অডিও নেই</span>';
    delBtn.classList.add('hidden');
  }
  renderItemsGrid();
}
function pickMime(){
  for(const m of ['audio/mp4','audio/webm;codecs=opus','audio/webm','audio/ogg']){
    if(window.MediaRecorder && MediaRecorder.isTypeSupported(m)) return m;
  }
  return '';
}
async function toggleRecord(){
  if(mediaRec && mediaRec.state==='recording'){
    mediaRec.stop();
    clearInterval(recTick); cancelAnimationFrame(animId);
    document.getElementById('btnRec').textContent='🎙️ রেকর্ড শুরু';
    return;
  }
  try{
    const stream = await navigator.mediaDevices.getUserMedia({audio:true});
    const mime = pickMime();
    mediaRec = mime ? new MediaRecorder(stream,{mimeType:mime}) : new MediaRecorder(stream);
    chunks = []; takeBlob = null;
    recStart = Date.now();
    mediaRec.ondataavailable = e => {if(e.data.size>0) chunks.push(e.data);};
    mediaRec.onstop = () => {
      takeDurationMs = Date.now() - recStart;
      takeBlob = new Blob(chunks, {type: mediaRec.mimeType || 'audio/webm'});
      stream.getTracks().forEach(t=>t.stop());
      document.getElementById('btnPlayTake').disabled = false;
      document.getElementById('btnUpload').disabled = false;
      toast('রেকর্ড সম্পন্ন ('+(takeDurationMs/1000).toFixed(1)+'s)');
    };
    audioCtx = new (window.AudioContext||window.webkitAudioContext)();
    const src = audioCtx.createMediaStreamSource(stream);
    analyser = audioCtx.createAnalyser(); analyser.fftSize=64; src.connect(analyser);
    drawWave();
    mediaRec.start();
    document.getElementById('btnRec').textContent='⏹ রেকর্ডিং থামান';
    recTick = setInterval(()=>{
      const s = Math.floor((Date.now()-recStart)/1000);
      document.getElementById('recTimer').textContent = '00:'+String(s).padStart(2,'0');
    },250);
  }catch(e){ toast('মাইক্রোফোন চালু করা যায়নি: '+e.message, true); }
}
function drawWave(){
  const c = document.getElementById('waveCanvas'), ctx = c.getContext('2d');
  const buf = new Uint8Array(analyser.frequencyBinCount);
  const loop = () => {
    analyser.getByteFrequencyData(buf);
    ctx.fillStyle='#0f172a'; ctx.fillRect(0,0,c.width,c.height);
    const w = c.width / buf.length;
    for(let i=0;i<buf.length;i++){
      const h = (buf[i]/255)*c.height;
      ctx.fillStyle='#14b8a6'; ctx.fillRect(i*w, c.height-h, w-2, h);
    }
    animId = requestAnimationFrame(loop);
  };
  loop();
}
function playTake(){
  if(!takeBlob) return;
  previewAudio.src = URL.createObjectURL(takeBlob);
  previewAudio.play();
}
function onFilePicked(file){
  if(!file) return;
  takeBlob = file; takeDurationMs = 1500;
  document.getElementById('btnPlayTake').disabled = false;
  document.getElementById('btnUpload').disabled = false;
  toast('ফাইল প্রস্তুত: '+file.name);
}
async function uploadTake(){
  if(!takeBlob || !selectedItem) return;
  const trackId = document.getElementById('selTrack').value;
  const lessonId = document.getElementById('selLesson').value;
  const reciterId = document.getElementById('selReciter').value || 'default';
  const submitReview = document.getElementById('chkReview').checked;
  const btn = document.getElementById('btnUpload'); btn.disabled=true;
  try{
    const res = await fetch('/api/v1/audio/upload',{
      method:'PUT',
      headers:{
        'Authorization':'Bearer '+token,
        'Content-Type': takeBlob.type || 'audio/mp4',
        'x-track-id':trackId,
        'x-lesson-id':lessonId,
        'x-item-id':selectedItem.itemId,
        'x-reciter-id':reciterId,
        'x-duration-ms':String(Math.round(takeDurationMs)),
        'x-submit-review': submitReview ? 'true' : 'false'
      },
      body: takeBlob
    });
    const data = await res.json();
    if(!res.ok) throw new Error(data.error||'Upload failed');
    toast('আপলোড সফল! v'+data.entry.version);
    takeBlob=null; document.getElementById('btnPlayTake').disabled=true;
    await onLessonChange();
    if(document.getElementById('chkAutoNext').checked){
      const next = currentItems.find(i=>!currentManifest[i.itemId] && i.itemId!==selectedItem.itemId);
      if(next) selectItem(next);
    }
    loadStats();
  }catch(e){ toast(e.message,true); btn.disabled=false; }
}
async function deleteCurrentAudio(){
  if(!selectedItem || !confirm('অডিও মুছে ফেলবেন?')) return;
  try{
    const trackId=document.getElementById('selTrack').value, lessonId=document.getElementById('selLesson').value, reciterId=document.getElementById('selReciter').value;
    await api('/api/v1/audio/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'/'+encodeURIComponent(selectedItem.itemId)+'?reciterId='+encodeURIComponent(reciterId),{method:'DELETE'});
    toast('অডিও মুছে ফেলা হয়েছে'); await onLessonChange();
  }catch(e){ toast(e.message,true); }
}
async function saveLessonMeta(){
  try{
    const trackId = document.getElementById('bTrackId').value.trim();
    const res = await api('/api/v1/curriculum/'+encodeURIComponent(trackId)+'/lessons',{method:'POST',json:{
      lessonId: document.getElementById('bLessonId').value.trim() || undefined,
      titleBn: document.getElementById('bTitleBn').value.trim(),
      titleEn: document.getElementById('bTitleEn').value.trim(),
      lessonType: document.getElementById('bType').value,
      orderIndex: Number(document.getElementById('bOrder').value)||14,
      ruleSummaryBn: document.getElementById('bRuleBn').value.trim(),
      detailedGuideBn: document.getElementById('bGuideBn').value.trim(),
    }});
    toast('পাঠ সংরক্ষিত হয়েছে: '+res.lesson.lessonId);
    document.getElementById('iLessonId').value = res.lesson.lessonId;
    onTrackChange();
  }catch(e){ toast(e.message,true); }
}
async function createTrack(){
  try{
    await api('/api/v1/curriculum/tracks',{method:'POST',json:{trackId:document.getElementById('ntId').value.trim(),titleBn:document.getElementById('ntBn').value.trim()}});
    toast('নতুন ট্র্যাক তৈরি হয়েছে'); loadTracksAndPresets();
  }catch(e){ toast(e.message,true); }
}
async function saveSingleItem(){
  try{
    const trackId=document.getElementById('iTrackId').value.trim(), lessonId=document.getElementById('iLessonId').value.trim();
    const mId = Number(document.getElementById('iMakhraj').value);
    const mp = makhrajPresets.find(p=>p.id===mId);
    await api('/api/v1/curriculum/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'/items',{method:'POST',json:{
      arabicIndopak:document.getElementById('iAr').value.trim(),
      transliterationBn:document.getElementById('iBn').value.trim(),
      transliterationEn:document.getElementById('iEn').value.trim(),
      tajweedTag:document.getElementById('iTag').value,
      hintBn:document.getElementById('iHint').value.trim()||undefined,
      makhrajZoneKey:mp?.zoneKey, makhrajTitleBn:mp?.titleBn, makhrajGuideBn:mp?.guideBn,
    }});
    toast('শব্দ ও মাখরাজ সংরক্ষিত হয়েছে'); onLessonChange();
  }catch(e){ toast(e.message,true); }
}
async function bulkImportItems(){
  try{
    const trackId=document.getElementById('iTrackId').value.trim(), lessonId=document.getElementById('iLessonId').value.trim();
    const rows = document.getElementById('bulkLines').value.split('\\n').map(l=>l.trim()).filter(Boolean).map(line=>{
      const [arabicIndopak, transliterationBn, tajweedTag, hintBn] = line.split('|').map(x=>x.trim());
      return {arabicIndopak, transliterationBn, tajweedTag:tajweedTag||'none', hintBn};
    });
    const r = await api('/api/v1/curriculum/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'/items/bulk',{method:'POST',json:{items:rows}});
    toast(r.count+'টি শব্দ যোগ করা হয়েছে'); document.getElementById('bulkLines').value=''; onLessonChange();
  }catch(e){ toast(e.message,true); }
}
async function loadPending(){
  try{
    const r = await api('/api/v1/audio/pending');
    const items = r.items||[];
    document.getElementById('pendingList').innerHTML = items.length===0 ? '<div style="color:var(--muted)">কোনো অডিও রিভিউয়ের জন্য অপেক্ষমাণ নেই।</div>' :
      '<table><thead><tr><th>আইটেম</th><th>ক্বারী</th><th>শুনুন</th><th>সিদ্ধান্ত</th></tr></thead><tbody>'+
      items.map(it=>'<tr><td><b>'+esc(it.itemId)+'</b><br><small>'+esc(it.trackId)+'/'+esc(it.lessonId)+'</small></td><td>'+esc(it.uploadedBy||it.reciterId)+'</td><td><audio controls src="'+esc(it.url)+'" style="height:32px"></audio></td><td class="row"><button class="btn-p" onclick="reviewAudio(\\''+esc(it.trackId)+'\\',\\''+esc(it.lessonId)+'\\',\\''+esc(it.itemId)+'\\',\\''+esc(it.reciterId)+'\\',\\'published\\')">প্রকাশ</button><button class="btn-r" onclick="reviewAudio(\\''+esc(it.trackId)+'\\',\\''+esc(it.lessonId)+'\\',\\''+esc(it.itemId)+'\\',\\''+esc(it.reciterId)+'\\',\\'rejected\\')">বাতিল</button></td></tr>').join('')+'</tbody></table>';
  }catch(e){ document.getElementById('pendingList').innerHTML = '<div style="color:var(--red)">'+esc(e.message)+'</div>'; }
}
async function reviewAudio(t,l,i,rec,status){
  const notes = status==='rejected' ? (prompt('বাতিলের কারণ লিখুন:')||'') : '';
  try{
    await api('/api/v1/audio/'+encodeURIComponent(t)+'/'+encodeURIComponent(l)+'/'+encodeURIComponent(i)+'/status',{method:'PATCH',json:{reciterId:rec,status,reviewNotes:notes}});
    toast('আপডেট সম্পন্ন'); loadPending(); loadStats();
  }catch(e){ toast(e.message,true); }
}
async function saveReciter(){
  try{
    await api('/api/v1/reciters',{method:'POST',json:{name:document.getElementById('rName').value.trim(),qualification:document.getElementById('rQual').value.trim(),qiraat:document.getElementById('rQiraat').value.trim(),bio:document.getElementById('rBio').value.trim()}});
    toast('ক্বারী প্রোফাইল তৈরি হয়েছে'); loadReciters();
  }catch(e){ toast(e.message,true); }
}
async function loadStaffAndLogs(){
  loadStats();
  try{
    const r = await api('/api/v1/admin/users');
    document.getElementById('staffList').innerHTML = (r.users||[]).map(u=>'<div class="row" style="justify-content:space-between;padding:5px 0;border-bottom:1px solid var(--line)"><div><b>'+esc(u.name||u.email)+'</b> <small>('+esc(u.email)+')</small></div><span class="badge '+(u.isActive?'b-ok':'b-miss')+'">'+esc(u.role)+'</span></div>').join('');
    document.getElementById('appsList').innerHTML = (r.applications||[]).filter(a=>a.status==='pending').map(a=>'<div class="row" style="justify-content:space-between;padding:6px 0;border-bottom:1px solid var(--line)"><div><b>'+esc(a.name)+'</b> ('+esc(a.email)+')<br><small>'+esc(a.qualification||'')+'</small></div><div class="row"><button class="btn-p" onclick="reviewApp(\\''+esc(a.id)+'\\',true)">অনুমোদন</button><button class="btn-r" onclick="reviewApp(\\''+esc(a.id)+'\\',false)">বাতিল</button></div></div>').join('') || '<small style="color:var(--muted)">কোনো পেন্ডিং আবেদন নেই</small>';
  }catch{ document.getElementById('staffList').innerHTML = '<small style="color:var(--muted)">স্টাফ তালিকা দেখতে Admin অনুমতি প্রয়োজন।</small>'; }
}
async function saveStaffUser(){
  try{
    await api('/api/v1/admin/users',{method:'POST',json:{email:document.getElementById('uEmail').value.trim(),name:document.getElementById('uName').value.trim(),role:document.getElementById('uRole').value,passcode:document.getElementById('uPass').value,qualification:document.getElementById('uQual').value.trim()}});
    toast('স্টাফ সংরক্ষিত হয়েছে'); loadStaffAndLogs();
  }catch(e){ toast(e.message,true); }
}
async function reviewApp(id, approve){
  const passcode = approve ? (prompt('নতুন ক্বারীর পাসকোড নির্ধারণ করুন (৬+ অক্ষর):')||'') : '';
  try{
    await api('/api/v1/admin/applications/'+encodeURIComponent(id)+'/review',{method:'POST',json:{approve,passcode,createReciter:approve}});
    toast('আবেদন প্রক্রিয়াকরণ সম্পন্ন'); loadStaffAndLogs(); loadReciters();
  }catch(e){ toast(e.message,true); }
}
function openPassModal(){document.getElementById('passModal').classList.remove('hidden')}
function closePassModal(){document.getElementById('passModal').classList.add('hidden')}
async function changePasscode(){
  try{
    await api('/api/v1/auth/change-passcode',{method:'POST',json:{currentPasscode:document.getElementById('curPass').value,newPasscode:document.getElementById('newPass').value}});
    toast('পাসকোড আপডেট হয়েছে'); closePassModal();
  }catch(e){ toast(e.message,true); }
}
init();
</script>
</body>
</html>`;

// GET /studio
studioRouter.get('/', (c) => {
  return c.html(STUDIO_HTML);
});
