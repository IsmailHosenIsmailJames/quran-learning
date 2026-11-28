import { Hono } from 'hono';
import { AppVariables, Env } from '../types';

export const studioRouter = new Hono<{ Bindings: Env; Variables: AppVariables }>();

const STUDIO_HTML = `<!DOCTYPE html>
<html lang="bn">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>Al-Bayan হাফেজ ও আলেম স্টুডিও | Quran Learning CMS</title>
<link rel="icon" type="image/png" href="/app-icon.png" />
<link rel="apple-touch-icon" href="/app-icon.png" />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Amiri:wght@400;700&family=Noto+Sans+Bengali:wght@400;600;700;800&display=swap" />
<style>
:root{
  --bg:#F7F3EA;--card:#FFFDF8;--recessed:#EFE9DC;--ink:#1B2420;--muted:#5B655F;--line:#E2DACB;
  --pri:#0F5A45;--pri-hover:#0B4736;--pri-soft:#E3EFEA;--gold:#A67C2E;--gold-soft:#F6EEDF;
  --red:#B42318;--red-soft:#FDECEC;--wave-bg:#14201B;
  --shadow:0 3px 14px rgba(15,90,69,.06);--header-bg:linear-gradient(135deg,#0F5A45,#0A3F30);
}
[data-theme="dark"]{
  --bg:#0E1512;--card:#151F1B;--recessed:#1C2923;--ink:#EDE7DA;--muted:#A2B0A7;--line:#26362F;
  --pri:#2EA885;--pri-hover:#258F71;--pri-soft:#163329;--gold:#D4AF37;--gold-soft:#2A2416;
  --red:#F87171;--red-soft:#3B1618;--wave-bg:#09100D;
  --shadow:0 4px 18px rgba(0,0,0,.35);--header-bg:linear-gradient(135deg,#0B3D2E,#07281E);
}
*{box-sizing:border-box}
html,body{margin:0;padding:0;max-width:100%;overflow-x:hidden;font-family:'Noto Sans Bengali',system-ui,-apple-system,sans-serif;background:var(--bg);color:var(--ink)}
.ar{font-family:'Amiri','Noto Naskh Arabic',serif;direction:rtl;unicode-bidi:bidi-override}
a{color:inherit;text-decoration:none}
header{background:var(--header-bg);color:#FFFDF8;padding:13px 20px;display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;box-shadow:0 2px 12px rgba(0,0,0,.15)}
.brand{display:flex;align-items:center;gap:10px;min-width:0}
.brand-mark{width:38px;height:38px;border-radius:11px;background:rgba(255,255,255,.14);border:1px solid rgba(212,175,55,.45);display:grid;place-items:center;font-size:20px;flex-shrink:0;overflow:hidden}
.brand h1{margin:0;font-size:17px;font-weight:800;line-height:1.25}
.brand small{opacity:.85;display:block;font-size:11.5px}
.badge{display:inline-flex;align-items:center;gap:5px;padding:3px 9px;border-radius:999px;font-size:11px;font-weight:700;white-space:nowrap}
.b-ok{background:var(--pri-soft);color:var(--pri)}
.b-miss{background:var(--red-soft);color:var(--red)}
.b-pend{background:var(--gold-soft);color:var(--gold)}
.b-role{background:rgba(255,255,255,.18);color:#FFFDF8;border:1px solid rgba(255,255,255,.2)}
.wrap{max-width:1240px;margin:0 auto;padding:18px}
.card{background:var(--card);border:1px solid var(--line);border-radius:18px;padding:18px;box-shadow:var(--shadow);margin-bottom:16px}
.tabs{display:flex;gap:8px;flex-wrap:wrap;margin-bottom:16px}
.tab{border:1px solid var(--line);background:var(--card);padding:9px 14px;min-height:40px;border-radius:12px;font-weight:700;cursor:pointer;font-size:13px;color:var(--ink)}
.tab.active{background:var(--pri);color:#FFFDF8;border-color:var(--pri)}
.grid{display:grid;gap:14px}
.g2{grid-template-columns:repeat(2,minmax(0,1fr))}
.g3{grid-template-columns:repeat(3,minmax(0,1fr))}
label{display:block;font-size:12px;font-weight:700;margin-bottom:4px;color:var(--muted)}
input,select,textarea{width:100%;padding:9px 11px;min-height:40px;border:1px solid var(--line);border-radius:10px;font:inherit;font-size:13px;background:var(--card);color:var(--ink)}
input:focus,select:focus,textarea:focus{outline:2px solid var(--pri);border-color:transparent}
button,.btn-link{font:inherit;cursor:pointer;border:none;border-radius:10px;padding:9px 14px;min-height:40px;font-weight:700;font-size:13px;display:inline-flex;align-items:center;justify-content:center;gap:6px;transition:opacity .15s,background .15s}
.btn-p{background:var(--pri);color:#FFFDF8}.btn-p:hover{background:var(--pri-hover)}
.btn-g{background:var(--recessed);color:var(--ink);border:1px solid var(--line)}
.btn-r{background:var(--red);color:#FFFDF8}
.btn-a{background:var(--gold);color:#FFFDF8}
.btn-hdr{background:rgba(255,255,255,.14);color:#FFFDF8;border:1px solid rgba(255,255,255,.22)}
.btn-hdr:hover{background:rgba(255,255,255,.22)}
button:disabled{opacity:.48;cursor:not-allowed}
.row{display:flex;gap:8px;align-items:center;flex-wrap:wrap}
.pill-row{display:flex;gap:6px;flex-wrap:wrap}
.pill{border:1px solid var(--line);background:var(--recessed);color:var(--ink);padding:5px 11px;min-height:32px;border-radius:999px;font-size:12px;font-weight:700;cursor:pointer}
.pill.active{background:var(--pri);color:#FFFDF8;border-color:var(--pri)}
.items-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(122px,1fr));gap:10px;max-height:540px;overflow:auto;padding-right:2px}
.item-card{border:1px solid var(--line);border-radius:14px;padding:10px;cursor:pointer;transition:.15s;background:var(--card);position:relative}
.item-card:hover{border-color:var(--pri);transform:translateY(-1px)}
.item-card.sel{border:2px solid var(--pri);background:var(--pri-soft)}
.ar-big{font-size:34px;text-align:center;line-height:1.45;color:var(--pri)}
.diacritics{display:flex;gap:5px;flex-wrap:wrap;margin:6px 0}
.d-btn{padding:4px 9px;min-height:32px;background:var(--pri-soft);border:1px solid var(--line);border-radius:8px;font-size:18px;font-family:'Amiri',serif;color:var(--pri)}
canvas{width:100%;height:68px;background:var(--wave-bg);border-radius:12px;display:block;border:1px solid var(--line)}
.dropzone{border:2px dashed var(--line);border-radius:12px;padding:14px;text-align:center;font-size:12px;color:var(--muted);cursor:pointer;background:var(--recessed)}
.dropzone.drag{border-color:var(--pri);background:var(--pri-soft)}
.cov-box{background:var(--recessed);border:1px solid var(--line);border-radius:14px;padding:12px 14px;margin-top:12px}
.cov-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}
.cov-head{display:flex;justify-content:space-between;font-size:12px;font-weight:700;margin-bottom:5px;gap:6px}
.bar-bg{height:8px;border-radius:999px;background:var(--card);border:1px solid var(--line);overflow:hidden}
.bar-fill{height:100%;background:linear-gradient(90deg,var(--pri),var(--gold));width:0%;transition:width .25s ease}
.kbd-bar{display:flex;gap:10px;flex-wrap:wrap;font-size:11.5px;color:var(--muted);margin-top:10px;padding-top:10px;border-top:1px solid var(--line)}
.kbd{display:inline-block;padding:1px 6px;border-radius:5px;border:1px solid var(--line);background:var(--recessed);font-family:ui-monospace,monospace;font-size:11px;color:var(--ink)}
.table-wrap{width:100%;overflow-x:auto}
table{width:100%;border-collapse:collapse;font-size:13px;min-width:540px}
th,td{padding:9px 10px;border-bottom:1px solid var(--line);text-align:left}
.custom-row{display:flex;justify-content:space-between;align-items:center;gap:10px;padding:8px 10px;border:1px solid var(--line);border-radius:12px;background:var(--recessed);margin-bottom:8px;flex-wrap:wrap}
.hidden{display:none!important}
.modal-backdrop{position:fixed;inset:0;background:rgba(0,0,0,.52);display:flex;align-items:center;justify-content:center;z-index:90;padding:16px}
.toast{position:fixed;bottom:18px;right:18px;background:#1B2420;color:#FFFDF8;padding:10px 16px;border-radius:12px;font-size:13px;z-index:99;box-shadow:0 6px 20px rgba(0,0,0,.3);border:1px solid rgba(255,255,255,.15)}
@media (max-width:760px){
  .wrap{padding:12px}
  .g2,.g3,.cov-grid{grid-template-columns:1fr}
  header{padding:12px 14px}
}
</style>
</head>
<body>
<header>
  <div class="brand">
    <a href="/" class="brand-mark" title="হোম পেজ"><img src="/app-icon.png" alt="Al-Bayan Logo" style="width:100%;height:100%;object-fit:cover;display:block" /></a>
    <div>
      <h1>Al-Bayan হাফেজ ও আলেম স্টুডিও</h1>
      <small>Noorani, Nadiatul &amp; Tajweed Audio + Curriculum Portal</small>
    </div>
  </div>
  <div class="row">
    <a href="/" class="btn-link btn-hdr">🏠 হোম</a>
    <button id="themeBtn" type="button" class="btn-hdr" onclick="toggleTheme()">🌙 ডার্ক</button>
    <div id="userBar" class="row hidden">
      <span class="badge b-role" id="userBadge"></span>
      <button type="button" class="btn-hdr" onclick="openPassModal()">পাসকোড</button>
      <button type="button" class="btn-r" onclick="logout()">লগআউট</button>
    </div>
  </div>
</header>

<div class="wrap">
  <!-- Auth View -->
  <div id="authView" class="grid g2">
    <div class="card">
      <h2 style="margin-top:0">ক্বারী / আলেম লগইন (Staff Sign In)</h2>
      <p style="font-size:13px;color:var(--muted)">অডিও রেকর্ড, পাঠ যোগ ও তাজবীদ যাচাই করতে অনুমোদিত ইমেইল ও পাসকোড দিন।</p>
      <div class="grid" style="gap:10px">
        <div><label>ইমেইল / আইডি</label><input id="loginEmail" placeholder="qari@example.com" /></div>
        <div><label>পাসকোড (Access Code)</label><input id="loginPass" type="password" placeholder="••••••" /></div>
        <button type="button" class="btn-p" onclick="login()">স্টুডিওতে প্রবেশ করুন</button>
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
        <button type="button" class="btn-a" onclick="submitApplication()">আবেদন জমা দিন</button>
      </div>
    </div>
  </div>

  <!-- Studio App -->
  <div id="studioView" class="hidden">
    <div id="statsRow" class="grid g3" style="margin-bottom:14px"></div>
    <div class="tabs">
      <button type="button" class="tab active" onclick="switchTab('audio',this)">🎙️ অডিও স্টুডিও</button>
      <button type="button" class="tab" onclick="switchTab('builder',this)">📚 পাঠ ও শব্দ নির্মাতা</button>
      <button type="button" class="tab" onclick="switchTab('review',this)">✅ যাচাইকরণ (QA)</button>
      <button type="button" class="tab" onclick="switchTab('staff',this)">👥 ক্বারী ও আলেম</button>
    </div>

    <!-- TAB 1: Audio Studio -->
    <div id="tab-audio" class="tab-panel">
      <div class="card">
        <div class="grid g3">
          <div><label>কারিকুলাম ট্র্যাক</label><select id="selTrack" onchange="onTrackChange()"></select></div>
          <div><label>অধ্যায় / পাঠ</label><select id="selLesson" onchange="onLessonChange()"></select></div>
          <div><label>ক্বারী প্রোফাইল (Reciter)</label><select id="selReciter" onchange="onTrackChange()"></select></div>
        </div>

        <div class="cov-box">
          <div class="cov-grid">
            <div>
              <div class="cov-head"><span>ট্র্যাক কভারেজ</span><span id="trackCovTxt">লোড হচ্ছে...</span></div>
              <div class="bar-bg"><div class="bar-fill" id="trackCovBar"></div></div>
            </div>
            <div>
              <div class="cov-head"><span>বর্তমান পাঠ কভারেজ</span><span id="lessonCoverage">লোড হচ্ছে...</span></div>
              <div class="bar-bg"><div class="bar-fill" id="lessonCovBar"></div></div>
            </div>
          </div>
        </div>

        <div class="row" style="margin-top:12px;justify-content:space-between">
          <div class="pill-row">
            <button type="button" class="pill active" id="fltAll" onclick="setFilter('all')">সকল</button>
            <button type="button" class="pill" id="fltMissing" onclick="setFilter('missing')">মিসিং</button>
            <button type="button" class="pill" id="fltRecorded" onclick="setFilter('recorded')">রেকর্ডেড</button>
            <button type="button" class="pill" id="fltPending" onclick="setFilter('pending')">রিভিউ</button>
          </div>
          <div class="row">
            <div class="pill-row">
              <button type="button" class="pill active" id="scrIndopak" onclick="setScript('indopak')">ইন্দোপাক</button>
              <button type="button" class="pill" id="scrUthmani" onclick="setScript('uthmani')">উসমানী</button>
            </div>
            <label style="display:inline-flex;align-items:center;gap:6px;margin:0;cursor:pointer">
              <input type="checkbox" id="chkAutoNext" checked style="width:auto;min-height:auto" /> স্বয়ংক্রিয় পরবর্তী
            </label>
            <button type="button" class="btn-g" onclick="selectIntroItem()">📢 পাঠ পরিচিতি</button>
          </div>
        </div>
      </div>

      <div class="grid g2">
        <div class="card">
          <div class="row" style="justify-content:space-between;margin-bottom:10px">
            <h3 style="margin:0">আইটেম তালিকা</h3>
            <span id="itemsShownCount" class="badge b-ok">0</span>
          </div>
          <input id="itemSearch" placeholder="খুঁজুন (আরবি, বাংলা বা ID)..." oninput="renderItemsGrid()" style="margin-bottom:10px" />
          <div id="itemsGrid" class="items-grid"></div>
        </div>
        <div class="card" id="recorderPanel">
          <h3 style="margin-top:0">রেকর্ডিং ও আপলোড কনসোল</h3>
          <div id="activeItemBox" style="background:var(--recessed);border:1px solid var(--line);border-radius:14px;padding:14px;margin-bottom:12px">
            <div style="font-size:12px;color:var(--muted);text-align:center" id="activeItemId">একটি আইটেম নির্বাচন করুন</div>
            <div class="ar-big" id="activeItemAr">بِسْمِ اللّٰهِ</div>
            <div style="text-align:center;font-weight:800;font-size:16px" id="activeItemBn">-</div>
            <div style="text-align:center;font-size:12px;color:var(--muted);margin-top:4px" id="activeItemHint"></div>
            <div id="liveAudioBox" class="row" style="justify-content:center;margin-top:8px"></div>
          </div>

          <canvas id="waveCanvas" width="480" height="68"></canvas>
          <div class="row" style="margin:12px 0">
            <button type="button" id="btnRec" class="btn-r" onclick="toggleRecord()">🎙️ রেকর্ড শুরু</button>
            <button type="button" id="btnPlayTake" class="btn-g" onclick="playTake()" disabled>▶ টেক শুনুন</button>
            <span id="recTimer" style="font-weight:700;font-size:13px">00:00</span>
          </div>

          <div class="dropzone" id="dropZone" onclick="document.getElementById('fileInput').click()">
            অথবা অডিও ফাইল (.m4a, .mp3, .wav, .webm) এখানে টেনে আনুন বা ক্লিক করুন
            <input id="fileInput" type="file" accept="audio/*" class="hidden" onchange="onFilePicked(this.files[0])" />
          </div>

          <div class="row" style="margin-top:12px;justify-content:space-between">
            <label style="display:inline-flex;align-items:center;gap:6px;margin:0;cursor:pointer">
              <input type="checkbox" id="chkReview" style="width:auto;min-height:auto" /> QA রিভিউয়ের জন্য পাঠান
            </label>
            <div class="row">
              <button type="button" id="btnDelAudio" class="btn-r hidden" onclick="deleteCurrentAudio()">মুছুন</button>
              <button type="button" id="btnUpload" class="btn-p" onclick="uploadTake()" disabled>☁️ আপলোড ও পাবলিশ</button>
            </div>
          </div>

          <div class="kbd-bar">
            <span><span class="kbd">Space</span> রেকর্ড/থামান</span>
            <span><span class="kbd">P</span> শুনুন</span>
            <span><span class="kbd">Enter</span> আপলোড</span>
            <span><span class="kbd">←</span> <span class="kbd">→</span> পূর্ববর্তী/পরবর্তী</span>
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
            <button type="button" class="btn-p" onclick="saveLessonMeta()">পাঠ সংরক্ষণ করুন</button>
          </div>
          <hr style="border:none;border-top:1px solid var(--line);margin:16px 0" />
          <h4 style="margin:0 0 8px">দ্রুত নতুন ট্র্যাক যোগ (Track)</h4>
          <div class="grid g2">
            <input id="ntId" placeholder="track_id (e.g. ampara)" />
            <input id="ntBn" placeholder="বাংলা নাম (যেমন: আমপারা তাজবীদ)" />
          </div>
          <button type="button" class="btn-a" style="margin-top:8px" onclick="createTrack()">নতুন ট্র্যাক তৈরি</button>
        </div>

        <div class="card">
          <h3 style="margin-top:0">পাঠে নতুন হরফ / শব্দ ও মাখরাজ যোগ বা সম্পাদনা</h3>
          <input type="hidden" id="iEditItemId" value="" />
          <div class="grid" style="gap:9px">
            <div class="grid g2">
              <div><label>ট্র্যাক</label><input id="iTrackId" value="noorani" /></div>
              <div><label>পাঠ ID *</label><input id="iLessonId" value="noorani_l01" /></div>
            </div>
            <div class="grid g2">
              <div>
                <label>আরবি টেক্সট (ইন্দোপাক) *</label>
                <input id="iAr" class="ar" style="font-size:24px" placeholder="بَ" />
              </div>
              <div>
                <label>আরবি টেক্সট (উসমানী · ঐচ্ছিক)</label>
                <input id="iArUth" class="ar" style="font-size:24px" placeholder="بَ" />
              </div>
            </div>
            <div class="diacritics" id="diacriticBar"></div>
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
                <option value="madd">মদ্দ (madd)</option>
                <option value="ikhfa">ইখফা</option>
                <option value="idgham">ইদগাম</option>
                <option value="iqlab">ইক্বলাব</option>
                <option value="meem_sakin">মীম সাকিন</option>
                <option value="raa_rule">র-এর নিয়ম</option>
              </select></div>
              <div><label>মাখরাজ প্রিসেট (১-১৭)</label><select id="iMakhraj"></select></div>
            </div>
            <div><label>শিক্ষার্থীদের জন্য টিপস / ব্যাখ্যা</label><input id="iHint" placeholder="উচ্চারণের নিয়ম..." /></div>
            <div class="row">
              <button type="button" id="btnSaveItem" class="btn-p" onclick="saveSingleItem()">শব্দ ও মাখরাজ যোগ করুন</button>
              <button type="button" id="btnCancelItemEdit" class="btn-g hidden" onclick="cancelItemEdit()">সম্পাদনা বাতিল</button>
            </div>
          </div>
          <hr style="border:none;border-top:1px solid var(--line);margin:16px 0" />
          <h4 style="margin:0 0 6px">বাল্ক ইমপোর্ট (প্রতি লাইনে: আরবি | বাংলা উচ্চারণ | তাজবীদ | টিপস)</h4>
          <textarea id="bulkLines" rows="3" placeholder="كِتَابٌ | কিতাবুন | none | স্পষ্ট উচ্চারণ&#10;إِنَّ | ইন্না | wajib_ghunnah | নূনে ওয়াজিব গুন্নাহ"></textarea>
          <button type="button" class="btn-a" style="margin-top:8px" onclick="bulkImportItems()">বাল্ক ইমপোর্ট করুন</button>
        </div>
      </div>

      <div class="card">
        <div class="row" style="justify-content:space-between;margin-bottom:10px">
          <h3 style="margin:0">বর্তমান পাঠের কাস্টম আইটেম</h3>
          <span id="customItemsCount" class="badge b-pend">0</span>
        </div>
        <div id="customItemsList"><small style="color:var(--muted)">কোনো কাস্টম আইটেম নেই।</small></div>
      </div>
    </div>

    <!-- TAB 3: QA Review Queue -->
    <div id="tab-review" class="tab-panel hidden">
      <div class="card">
        <div class="row" style="justify-content:space-between;margin-bottom:10px">
          <h3 style="margin:0">পাবলিক শিক্ষক ও পাঠ যাচাইকরণ (Public Lesson Submissions)</h3>
          <button type="button" class="btn-g" onclick="loadPending()">রিফ্রেশ</button>
        </div>
        <div id="pubReviewList">লোড হচ্ছে...</div>
      </div>
      <div class="card">
        <div class="row" style="justify-content:space-between;margin-bottom:10px">
          <h3 style="margin:0">আলেম যাচাইকরণ কিউ (Pending Review Audio)</h3>
          <button type="button" class="btn-g" onclick="loadPending()">রিফ্রেশ</button>
        </div>
        <div id="pendingList">লোড হচ্ছে...</div>
      </div>
      <div class="card">
        <div class="row" style="justify-content:space-between;margin-bottom:10px">
          <h3 style="margin:0">রিপোর্টকৃত অডিও (Content Reports)</h3>
          <button type="button" class="btn-g" onclick="loadPending()">রিফ্রেশ</button>
        </div>
        <div id="reportsList">লোড হচ্ছে...</div>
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
            <button type="button" class="btn-p" onclick="saveReciter()">নতুন ক্বারী প্রোফাইল যোগ</button>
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
            <button type="button" class="btn-p" onclick="saveStaffUser()">স্টাফ যোগ / আপডেট</button>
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
<div id="passModal" class="modal-backdrop hidden" onclick="if(event.target===this) closePassModal()">
  <div class="card" style="width:380px;max-width:94vw;margin:0">
    <h3 style="margin-top:0">পাসকোড পরিবর্তন</h3>
    <div class="grid" style="gap:8px">
      <input id="curPass" type="password" placeholder="বর্তমান পাসকোড" />
      <input id="newPass" type="password" placeholder="নতুন পাসকোড (কমপক্ষে ৬ অক্ষর)" />
      <div class="row" style="justify-content:flex-end">
        <button type="button" class="btn-g" onclick="closePassModal()">বাতিল</button>
        <button type="button" class="btn-p" onclick="changePasscode()">সংরক্ষণ</button>
      </div>
    </div>
  </div>
</div>

<!-- Reusable Action / Confirmation Modal -->
<div id="actionModal" class="modal-backdrop hidden" onclick="if(event.target===this) closeActionModal(null)">
  <div class="card" style="width:420px;max-width:94vw;margin:0">
    <h3 id="actionModalTitle" style="margin-top:0">নিশ্চিত করুন</h3>
    <p id="actionModalDesc" style="font-size:13px;color:var(--muted);margin-top:0"></p>
    <div id="actionModalInputWrap" class="hidden" style="margin-bottom:12px">
      <input id="actionModalInput" />
    </div>
    <div class="row" style="justify-content:flex-end">
      <button type="button" class="btn-g" onclick="closeActionModal(null)">বাতিল</button>
      <button type="button" id="actionModalConfirmBtn" class="btn-p" onclick="confirmActionModal()">নিশ্চিত</button>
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
    {lessonId:'noorani_l05',order:5,titleBn:'৫. মদ্দ ও লীন (মদ্দের হরফ, খাড়া হরকত ও লীন)'},
    {lessonId:'noorani_l06',order:6,titleBn:'৬. জযম (সুকূন) ও ক্বলক্বলাহ'},
    {lessonId:'noorani_l07',order:7,titleBn:'৭. তাশদীদ, ওয়াজিব গুন্নাহ ও আল্লাহ শব্দ'},
    {lessonId:'noorani_l08',order:8,titleBn:'৮. মদ্দের ১০ প্রকার ও হরুফে মুকাত্তাআত'},
    {lessonId:'noorani_l09',order:9,titleBn:'৯. নূন সাকিন ও তানবীন (৪ প্রকার)'},
    {lessonId:'noorani_l10',order:10,titleBn:'১০. মীম সাকিনের বিবরণ (৩ প্রকার)'},
    {lessonId:'noorani_l11',order:11,titleBn:'১১. ‘র’ (ر) পড়ার নিয়ম ও ইমালাহ'},
    {lessonId:'noorani_l12',order:12,titleBn:'১২. ওয়াকফ (থামার নিয়ম), সংকেত ও রসমুল খত'},
    {lessonId:'noorani_l13',order:13,titleBn:'১৩. সালাতের সম্পূর্ণ দু’আসমূহ (১১টি)'},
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
    {lessonId:'nadiatul_l10',order:10,titleBn:'১০. মদ্দের হরফ, খাড়া হরকত ও লীনের হরফ'},
    {lessonId:'nadiatul_l11',order:11,titleBn:'১১. জযম, মদ্দ ও আলিফ-লাম (ক্বামারিয়্যাহ) মশক'},
    {lessonId:'nadiatul_l12',order:12,titleBn:'১২. তাশদীদ ও ওয়াজিব গুন্নাহ মশক'},
    {lessonId:'nadiatul_l13',order:13,titleBn:'১৩. তাশদীদযুক্ত কুরআনী শব্দ ও বাক্য মশক'},
    {lessonId:'nadiatul_l14',order:14,titleBn:'১৪. নূন সাকিন ও তানবীন — ইযহার, ইখফা, ইদগাম ও ইক্বলাব'},
    {lessonId:'nadiatul_l15',order:15,titleBn:'১৫. ‘র’ এবং আল্লাহ শব্দের ‘লাম’ পুর-বারীক নিয়ম'},
    {lessonId:'nadiatul_l16',order:16,titleBn:'১৬. মদ্দের বিস্তারিত নিয়ম ও হরুফে মুকাত্তাআত'},
    {lessonId:'nadiatul_l17',order:17,titleBn:'১৭. রসমুল খত ও বিশেষ কুরআনী উচ্চারণ (পৃষ্ঠা ২১)'},
    {lessonId:'nadiatul_l18',order:18,titleBn:'১৮. পূর্ণ কুরআন তিলাওয়াত, ওয়াকফ ও কুরআনী দু’আ মশক'}
  ]},
  {trackId:'tajweed_pro',titleBn:'তাজবীদ ও তিলাওয়াত মাস্টারি',lessons:Array.from({length:5},(_,i)=>({lessonId:'tajweed_pro_l'+String(i+1).padStart(2,'0'),order:i+1,titleBn:'তাজবীদ পাঠ '+(i+1)}))}
];
const DIACRITICS = ['َ','ِ','ُ','ً','ٍ','ٌ','ْ','ّ','ٰ','ٓ','ٱ'];
let token = localStorage.getItem('qb_token') || '';
let me = null, tracks = [], bundledCatalogMap = {}, trackSummaryMap = {};
let currentItems = [], currentCustomItems = [], currentManifest = {}, selectedItem = null;
let activeFilter = 'all', activeScript = 'indopak';
let makhrajPresets = [], reciters = [];
let mediaRec = null, chunks = [], takeBlob = null, takeDurationMs = 0, recStart = 0, recTick = null;
let audioCtx = null, analyser = null, animId = null, previewAudio = new Audio(), previewObjectUrl = null;
let actionResolver = null;

function esc(s){return String(s??'').replace(/[&<>"']/g,m=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[m]))}
function toast(msg, err){
  const t = document.getElementById('toast');
  t.textContent = msg;
  t.style.background = err ? '#991b1b' : '#0F5A45';
  t.classList.remove('hidden');
  clearTimeout(window._toastTimer);
  window._toastTimer = setTimeout(()=>t.classList.add('hidden'), 3200);
}
function applyTheme(t){
  document.documentElement.setAttribute('data-theme', t);
  const btn = document.getElementById('themeBtn');
  if(btn) btn.textContent = t === 'dark' ? '☀️ লাইট' : '🌙 ডার্ক';
}
function toggleTheme(){
  const next = document.documentElement.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
  localStorage.setItem('qb_theme', next);
  applyTheme(next);
}
applyTheme(localStorage.getItem('qb_theme') || 'light');

async function api(path, opts={}){
  const headers = Object.assign({}, opts.headers||{});
  if(token) headers['Authorization'] = 'Bearer ' + token;
  if(opts.json){headers['Content-Type']='application/json'; opts.body=JSON.stringify(opts.json);}
  const res = await fetch(API + path, Object.assign({}, opts, {headers}));
  const data = await res.json().catch(()=>({}));
  if(!res.ok) throw new Error(data.error || ('HTTP '+res.status));
  return data;
}

function openActionModal({title, desc, inputPlaceholder, inputValue, inputType, confirmLabel, danger}){
  document.getElementById('actionModalTitle').textContent = title || 'নিশ্চিত করুন';
  document.getElementById('actionModalDesc').textContent = desc || '';
  const wrap = document.getElementById('actionModalInputWrap');
  const inp = document.getElementById('actionModalInput');
  if(inputPlaceholder !== undefined){
    wrap.classList.remove('hidden');
    inp.type = inputType || 'text';
    inp.placeholder = inputPlaceholder;
    inp.value = inputValue || '';
  } else {
    wrap.classList.add('hidden');
    inp.value = '';
  }
  const cBtn = document.getElementById('actionModalConfirmBtn');
  cBtn.textContent = confirmLabel || 'নিশ্চিত';
  cBtn.className = danger ? 'btn-r' : 'btn-p';
  document.getElementById('actionModal').classList.remove('hidden');
  if(inputPlaceholder !== undefined) setTimeout(()=>inp.focus(), 40);
  return new Promise(res => { actionResolver = res; });
}
function closeActionModal(val){
  document.getElementById('actionModal').classList.add('hidden');
  if(actionResolver){ const r = actionResolver; actionResolver = null; r(val); }
}
function confirmActionModal(){
  const wrap = document.getElementById('actionModalInputWrap');
  const val = wrap.classList.contains('hidden') ? true : document.getElementById('actionModalInput').value;
  closeActionModal(val);
}

function switchTab(id, btn){
  document.querySelectorAll('.tab-panel').forEach(p=>p.classList.add('hidden'));
  document.querySelectorAll('.tab').forEach(b=>b.classList.remove('active'));
  document.getElementById('tab-'+id).classList.remove('hidden');
  btn.classList.add('active');
  if(id==='review') loadPending();
  if(id==='staff') loadStaffAndLogs();
}

function setFilter(f){
  activeFilter = f;
  ['All','Missing','Recorded','Pending'].forEach(k=>{
    const el = document.getElementById('flt'+k);
    if(el) el.classList.toggle('active', k.toLowerCase()===f);
  });
  renderItemsGrid();
}

function setScript(s){
  activeScript = s;
  document.getElementById('scrIndopak').classList.toggle('active', s==='indopak');
  document.getElementById('scrUthmani').classList.toggle('active', s==='uthmani');
  renderItemsGrid();
  if(selectedItem) updateActiveItemDisplay();
}

function itemArabicText(it){
  if(!it) return '';
  if(activeScript==='uthmani' && it.arabicUthmani) return it.arabicUthmani;
  return it.arabicIndopak || it.arabicUthmani || '';
}

function getFilteredItems(){
  const q = (document.getElementById('itemSearch')?.value || '').trim().toLowerCase();
  return currentItems.filter(it=>{
    const m = currentManifest[it.itemId];
    if(activeFilter==='missing' && m) return false;
    if(activeFilter==='recorded' && !m) return false;
    if(activeFilter==='pending' && (!m || m.status!=='pending_review')) return false;
    if(q){
      const hay = ((it.arabicIndopak||'')+' '+(it.arabicUthmani||'')+' '+(it.transliterationBn||'')+' '+(it.transliterationEn||'')+' '+(it.itemId||'')).toLowerCase();
      if(!hay.includes(q)) return false;
    }
    return true;
  });
}

function navigateItem(delta){
  const list = getFilteredItems();
  if(list.length===0) return;
  const idx = selectedItem ? list.findIndex(x=>x.itemId===selectedItem.itemId) : -1;
  const nextIdx = idx < 0 ? 0 : Math.max(0, Math.min(list.length-1, idx + delta));
  selectItem(list[nextIdx]);
}

async function init(){
  document.getElementById('diacriticBar').innerHTML = DIACRITICS.map(d=>'<button type="button" class="d-btn" onclick="insertDiacritic(\\''+d+'\\')">'+d+'</button>').join('');
  const dz = document.getElementById('dropZone');
  dz.ondragover = e => {e.preventDefault(); dz.classList.add('drag')};
  dz.ondragleave = () => dz.classList.remove('drag');
  dz.ondrop = e => {e.preventDefault(); dz.classList.remove('drag'); if(e.dataTransfer.files[0]) onFilePicked(e.dataTransfer.files[0]);};

  document.addEventListener('keydown', e => {
    if(e.key==='Escape'){
      if(!document.getElementById('actionModal').classList.contains('hidden')) closeActionModal(null);
      if(!document.getElementById('passModal').classList.contains('hidden')) closePassModal();
      return;
    }
    if(document.getElementById('studioView').classList.contains('hidden')) return;
    if(document.getElementById('tab-audio').classList.contains('hidden')) return;
    if(!document.getElementById('actionModal').classList.contains('hidden')) return;
    if(!document.getElementById('passModal').classList.contains('hidden')) return;
    const ae = document.activeElement;
    if(ae && (['INPUT','TEXTAREA','SELECT'].includes(ae.tagName) || ae.isContentEditable)) return;

    if(e.code==='Space'){ e.preventDefault(); toggleRecord(); }
    else if(e.key==='Enter'){ const btn=document.getElementById('btnUpload'); if(btn && !btn.disabled){ e.preventDefault(); uploadTake(); } }
    else if(e.key==='p' || e.key==='P'){ const btn=document.getElementById('btnPlayTake'); if(btn && !btn.disabled){ e.preventDefault(); playTake(); } }
    else if(e.key==='ArrowLeft'){ e.preventDefault(); navigateItem(-1); }
    else if(e.key==='ArrowRight'){ e.preventDefault(); navigateItem(1); }
  });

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
  await Promise.all([loadStats(), loadReciters()]);
  await loadTracksAndPresets();
}
async function loadStats(){
  try{
    const s = await api('/api/v1/admin/stats');
    document.getElementById('statsRow').innerHTML = [
      ['মোট প্রকাশিত অডিও', s.publishedAudioCount],
      ['রিভিউ অপেক্ষমাণ', s.pendingAudioCount],
      ['কাস্টম শব্দ / পাঠ', s.customItemsCount + ' / ' + s.customLessonsCount],
    ].map(([k,v])=>'<div class="card" style="margin:0;padding:12px"><div style="font-size:12px;color:var(--muted)">'+k+'</div><div style="font-size:22px;font-weight:800;color:var(--pri)">'+v+'</div></div>').join('');
    document.getElementById('logsList').innerHTML = (s.recentLogs||[]).map(l=>'<div style="font-size:12px;padding:5px 0;border-bottom:1px solid var(--line)"><b>'+esc(l.action)+'</b> • '+esc(l.targetId)+' <span style="color:var(--muted)">('+esc(l.actorEmail)+')</span></div>').join('');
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
  const r = await api('/api/v1/reciters/all').catch(()=>api('/api/v1/reciters'));
  reciters = r.reciters || [];
  document.getElementById('selReciter').innerHTML = reciters.map(x=>'<option value="'+esc(x.id)+'">'+esc(x.name)+'</option>').join('');
  document.getElementById('recitersList').innerHTML = reciters.map(x=>'<div class="row" style="justify-content:space-between;padding:6px 0;border-bottom:1px solid var(--line)"><div><b>'+esc(x.name)+'</b> <small style="color:var(--muted)">('+esc(x.id)+' • '+x.recordingCount+' অডিও • '+esc(x.visibility||'public_verified')+')</small></div></div>').join('');
}

function updateTrackCoverageUI(trackId, lessons){
  let totalItems = 0, totalPub = 0, totalPend = 0;
  for(const l of lessons){
    const count = (bundledCatalogMap[trackId+':'+l.lessonId]||[]).length;
    totalItems += count;
    const sum = trackSummaryMap[l.lessonId];
    if(sum){
      totalPub += Number(sum.publishedCount||0);
      totalPend += Number(sum.pendingCount||0);
    }
  }
  const pct = totalItems > 0 ? Math.min(100, Math.round((totalPub / totalItems) * 100)) : 0;
  document.getElementById('trackCovTxt').textContent = totalPub + ' / ' + totalItems + ' (' + pct + '%)' + (totalPend ? ' • ' + totalPend + ' রিভিউ' : '');
  document.getElementById('trackCovBar').style.width = pct + '%';
}

async function onTrackChange(){
  const trackId = document.getElementById('selTrack').value;
  const reciterId = document.getElementById('selReciter').value || 'default';
  document.getElementById('bTrackId').value = trackId;
  document.getElementById('iTrackId').value = trackId;
  const bt = tracks.find(t=>t.trackId===trackId);
  const [dyn, sumRes] = await Promise.all([
    api('/api/v1/curriculum/'+encodeURIComponent(trackId)+'/lessons?includeDrafts=true').catch(()=>({lessons:[]})),
    api('/api/v1/manifest/'+encodeURIComponent(trackId)+'/summary?reciterId='+encodeURIComponent(reciterId)).catch(()=>({lessons:{}}))
  ]);
  trackSummaryMap = sumRes.lessons || {};
  const lMap = new Map((bt?.lessons||[]).map(l=>[l.lessonId, l]));
  for(const l of (dyn.lessons||[])) lMap.set(l.lessonId, l);
  const lessons = Array.from(lMap.values()).sort((a,b)=>(a.order||a.orderIndex||0)-(b.order||b.orderIndex||0));
  const prevLesson = document.getElementById('selLesson').value;
  document.getElementById('selLesson').innerHTML = lessons.map(l=>{
    const total = (bundledCatalogMap[trackId+':'+l.lessonId]||[]).length;
    const pub = Number(trackSummaryMap[l.lessonId]?.publishedCount || 0);
    const ratio = total > 0 ? ' ['+pub+'/'+total+']' : (pub > 0 ? ' ['+pub+']' : '');
    return '<option value="'+esc(l.lessonId)+'">পাঠ '+String(l.order||l.orderIndex||'')+': '+esc(l.titleBn)+ratio+'</option>';
  }).join('');
  if(prevLesson && lessons.some(l=>l.lessonId===prevLesson)){
    document.getElementById('selLesson').value = prevLesson;
  }
  updateTrackCoverageUI(trackId, lessons);
  await onLessonChange();
}

async function refreshTrackSummary(){
  const trackId = document.getElementById('selTrack').value;
  const reciterId = document.getElementById('selReciter').value || 'default';
  const sumRes = await api('/api/v1/manifest/'+encodeURIComponent(trackId)+'/summary?reciterId='+encodeURIComponent(reciterId)).catch(()=>({lessons:{}}));
  trackSummaryMap = sumRes.lessons || {};
  const sel = document.getElementById('selLesson');
  const currentLessonId = sel.value;
  const bt = tracks.find(t=>t.trackId===trackId);
  const lessons = bt?.lessons || [];
  for(const opt of sel.options){
    const lid = opt.value;
    const total = (bundledCatalogMap[trackId+':'+lid]||[]).length;
    const pub = Number(trackSummaryMap[lid]?.publishedCount || 0);
    const baseText = opt.textContent.replace(/ \\[[0-9/]+\\]$/, '');
    const ratio = total > 0 ? ' ['+pub+'/'+total+']' : (pub > 0 ? ' ['+pub+']' : '');
    opt.textContent = baseText + ratio;
  }
  if(currentLessonId) sel.value = currentLessonId;
  updateTrackCoverageUI(trackId, lessons);
}

async function onLessonChange(){
  const trackId = document.getElementById('selTrack').value;
  const lessonId = document.getElementById('selLesson').value;
  const reciterId = document.getElementById('selReciter').value || 'default';
  if(!lessonId) return;
  document.getElementById('iLessonId').value = lessonId;
  cancelItemEdit();
  const [itemsRes, manRes] = await Promise.all([
    api('/api/v1/curriculum/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'/items').catch(()=>({items:[]})),
    api('/api/v1/manifest/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'?reciterId='+encodeURIComponent(reciterId)+'&includePending=true').catch(()=>({entries:{}})),
  ]);
  currentManifest = manRes.entries || {};
  if(manRes.introAudio) currentManifest['__lesson_intro__'] = manRes.introAudio;
  currentCustomItems = itemsRes.items || [];
  const customMap = new Map();
  for(const bi of (bundledCatalogMap[trackId+':'+lessonId]||[])) customMap.set(bi.itemId, bi);
  for(const ci of currentCustomItems) customMap.set(ci.itemId, ci);
  for(const [k] of Object.entries(currentManifest)){
    if(k!=='__lesson_intro__' && !customMap.has(k)){
      customMap.set(k,{itemId:k,arabicIndopak:k,arabicUthmani:k,transliterationBn:'(ম্যানিফেস্ট আইটেম)',displayOrder:999});
    }
  }
  currentItems = Array.from(customMap.values()).sort((a,b)=>(a.displayOrder||0)-(b.displayOrder||0));
  const recCount = currentItems.filter(i => {
    const m = currentManifest[i.itemId];
    return m && m.status === 'published';
  }).length;
  const pendCount = currentItems.filter(i => {
    const m = currentManifest[i.itemId];
    return m && m.status === 'pending_review';
  }).length;
  const totalCount = currentItems.length;
  const lPct = totalCount > 0 ? Math.min(100, Math.round((recCount / totalCount) * 100)) : 0;
  document.getElementById('lessonCoverage').textContent = recCount + ' / ' + totalCount + ' (' + lPct + '%)' + (pendCount ? ' • ' + pendCount + ' রিভিউ' : '');
  document.getElementById('lessonCovBar').style.width = lPct + '%';
  renderItemsGrid();
  renderCustomItemsList();
  if(selectedItem){
    const same = currentItems.find(x=>x.itemId===selectedItem.itemId);
    if(same){ selectItem(same); return; }
  }
  if(currentItems.length>0) selectItem(currentItems[0]); else selectIntroItem();
}

function renderCustomItemsList(){
  const box = document.getElementById('customItemsList');
  document.getElementById('customItemsCount').textContent = String(currentCustomItems.length);
  if(currentCustomItems.length===0){
    box.innerHTML = '<small style="color:var(--muted)">এই পাঠে কোনো কাস্টম আইটেম নেই। উপরের ফর্ম থেকে নতুন আইটেম যোগ করুন।</small>';
    return;
  }
  box.innerHTML = currentCustomItems.map(it=>
    '<div class="custom-row">'+
      '<div class="row" style="gap:12px">'+
        '<span class="ar" style="font-size:26px;color:var(--pri)">'+esc(it.arabicIndopak)+'</span>'+
        '<div><b>'+esc(it.transliterationBn)+'</b> <small style="color:var(--muted)">('+esc(it.itemId)+' • '+esc(it.tajweedTag||'none')+')</small><br><small style="color:var(--muted)">'+esc(it.hintBn||'')+'</small></div>'+
      '</div>'+
      '<div class="row">'+
        '<button type="button" class="btn-g" onclick="editCustomItem(\\''+esc(it.itemId)+'\\')">সম্পাদনা</button>'+
        '<button type="button" class="btn-r" onclick="deleteCustomItem(\\''+esc(it.itemId)+'\\')">মুছুন</button>'+
      '</div>'+
    '</div>'
  ).join('');
}

function editCustomItem(itemId){
  const it = currentCustomItems.find(x=>x.itemId===itemId);
  if(!it) return;
  document.getElementById('iEditItemId').value = it.itemId;
  document.getElementById('iTrackId').value = it.trackId || document.getElementById('selTrack').value;
  document.getElementById('iLessonId').value = it.lessonId || document.getElementById('selLesson').value;
  document.getElementById('iAr').value = it.arabicIndopak || '';
  document.getElementById('iArUth').value = it.arabicUthmani || '';
  document.getElementById('iBn').value = it.transliterationBn || '';
  document.getElementById('iEn').value = it.transliterationEn || '';
  document.getElementById('iTag').value = it.tajweedTag || 'none';
  document.getElementById('iHint').value = it.hintBn || '';
  document.getElementById('btnSaveItem').textContent = 'আইটেম আপডেট করুন ('+it.itemId+')';
  document.getElementById('btnCancelItemEdit').classList.remove('hidden');
  document.getElementById('iAr').focus();
}

function cancelItemEdit(){
  document.getElementById('iEditItemId').value = '';
  document.getElementById('btnSaveItem').textContent = 'শব্দ ও মাখরাজ যোগ করুন';
  document.getElementById('btnCancelItemEdit').classList.add('hidden');
}

async function deleteCustomItem(itemId){
  const ok = await openActionModal({
    title:'কাস্টম আইটেম মুছবেন?',
    desc:'আইটেম "'+itemId+'" স্থায়ীভাবে মুছে ফেলা হবে।',
    confirmLabel:'হ্যাঁ, মুছুন',
    danger:true
  });
  if(!ok) return;
  try{
    const trackId = document.getElementById('selTrack').value;
    const lessonId = document.getElementById('selLesson').value;
    await api('/api/v1/curriculum/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'/items/'+encodeURIComponent(itemId),{method:'DELETE'});
    toast('আইটেম মুছে ফেলা হয়েছে');
    await onLessonChange();
    loadStats();
  }catch(e){ toast(e.message, true); }
}

function renderItemsGrid(){
  const list = getFilteredItems();
  document.getElementById('itemsShownCount').textContent = list.length + ' / ' + currentItems.length;
  if(list.length===0){
    document.getElementById('itemsGrid').innerHTML = '<div style="grid-column:1/-1;color:var(--muted);font-size:13px">এই ফিল্টারে কোনো আইটেম পাওয়া যায়নি। ফিল্টার পরিবর্তন করুন বা পাঠ ও শব্দ নির্মাতা ট্যাব থেকে নতুন আইটেম যোগ করুন।</div>';
    return;
  }
  document.getElementById('itemsGrid').innerHTML = list.map(it=>{
    const m = currentManifest[it.itemId];
    const st = m ? (m.status==='pending_review' ? '<span class="badge b-pend">রিভিউ</span>' : '<span class="badge b-ok">v'+m.version+'</span>') : '<span class="badge b-miss">নেই</span>';
    const selCls = selectedItem && selectedItem.itemId===it.itemId ? ' sel' : '';
    return '<div class="item-card'+selCls+'" onclick="selectItemById(\\''+esc(it.itemId)+'\\')">'+st+'<div class="ar-big">'+esc(itemArabicText(it))+'</div><div style="text-align:center;font-weight:700;font-size:12px">'+esc(it.transliterationBn)+'</div><div style="text-align:center;font-size:10px;color:var(--muted)">'+esc(it.itemId)+'</div></div>';
  }).join('');
}
function selectItemById(id){const it=currentItems.find(x=>x.itemId===id); if(it) selectItem(it);}
function selectIntroItem(){
  selectItem({itemId:'__lesson_intro__',arabicIndopak:'اَلْمُقَدِّمَة',arabicUthmani:'ٱلْمُقَدِّمَة',transliterationBn:'পাঠ পরিচিতি ও ওস্তাদের নির্দেশনা',hintBn:'শিক্ষার্থীরা পাঠ শুরুর আগে এই ভয়েস গাইড শুনবে'});
}
function updateActiveItemDisplay(){
  const it = selectedItem;
  if(!it) return;
  document.getElementById('activeItemId').textContent = it.itemId;
  document.getElementById('activeItemAr').textContent = itemArabicText(it);
  document.getElementById('activeItemBn').textContent = it.transliterationBn;
  document.getElementById('activeItemHint').textContent = it.hintBn || it.makhrajTitleBn || '';
}
function selectItem(it){
  selectedItem = it;
  updateActiveItemDisplay();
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
      takeDurationMs = Math.max(200, Date.now() - recStart);
      takeBlob = new Blob(chunks, {type: mediaRec.mimeType || 'audio/webm'});
      stream.getTracks().forEach(t=>t.stop());
      if(audioCtx){ try{ audioCtx.close(); }catch{} audioCtx = null; }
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
  if(!analyser) return;
  const c = document.getElementById('waveCanvas'), ctx = c.getContext('2d');
  const buf = new Uint8Array(analyser.frequencyBinCount);
  const bg = getComputedStyle(document.documentElement).getPropertyValue('--wave-bg').trim() || '#14201B';
  const barCol = getComputedStyle(document.documentElement).getPropertyValue('--pri').trim() || '#2EA885';
  const loop = () => {
    if(!analyser) return;
    analyser.getByteFrequencyData(buf);
    ctx.fillStyle = bg; ctx.fillRect(0,0,c.width,c.height);
    const w = c.width / buf.length;
    for(let i=0;i<buf.length;i++){
      const h = (buf[i]/255)*c.height;
      ctx.fillStyle = barCol; ctx.fillRect(i*w, c.height-h, Math.max(1,w-2), h);
    }
    animId = requestAnimationFrame(loop);
  };
  loop();
}
function clearPreviewUrl(){
  if(previewObjectUrl){
    try{ URL.revokeObjectURL(previewObjectUrl); }catch{}
    previewObjectUrl = null;
  }
}
function playTake(){
  if(!takeBlob) return;
  previewAudio.pause();
  clearPreviewUrl();
  previewObjectUrl = URL.createObjectURL(takeBlob);
  previewAudio.src = previewObjectUrl;
  previewAudio.onended = () => clearPreviewUrl();
  previewAudio.play().catch(()=>{});
}
function onFilePicked(file){
  if(!file) return;
  takeBlob = file;
  takeDurationMs = 1500;
  document.getElementById('btnPlayTake').disabled = false;
  document.getElementById('btnUpload').disabled = false;
  const metaUrl = URL.createObjectURL(file);
  const probe = new Audio();
  probe.preload = 'metadata';
  probe.onloadedmetadata = () => {
    if(Number.isFinite(probe.duration) && probe.duration > 0){
      takeDurationMs = Math.round(probe.duration * 1000);
    }
    URL.revokeObjectURL(metaUrl);
    toast('ফাইল প্রস্তুত: '+file.name+' ('+(takeDurationMs/1000).toFixed(1)+'s)');
  };
  probe.onerror = () => {
    URL.revokeObjectURL(metaUrl);
    toast('ফাইল প্রস্তুত: '+file.name);
  };
  probe.src = metaUrl;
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
    previewAudio.pause();
    clearPreviewUrl();
    takeBlob = null;
    document.getElementById('btnPlayTake').disabled = true;
    await onLessonChange();
    await refreshTrackSummary();
    if(document.getElementById('chkAutoNext').checked){
      const next = currentItems.find(i=>!currentManifest[i.itemId] && i.itemId!==selectedItem.itemId);
      if(next) selectItem(next);
    }
    loadStats();
  }catch(e){ toast(e.message,true); btn.disabled=false; }
}
async function deleteCurrentAudio(){
  if(!selectedItem) return;
  const ok = await openActionModal({
    title:'অডিও মুছে ফেলবেন?',
    desc:'"'+selectedItem.itemId+'" এর বর্তমান রেকর্ডিং R2 ও D1 থেকে মুছে ফেলা হবে।',
    confirmLabel:'হ্যাঁ, মুছুন',
    danger:true
  });
  if(!ok) return;
  try{
    const trackId=document.getElementById('selTrack').value, lessonId=document.getElementById('selLesson').value, reciterId=document.getElementById('selReciter').value;
    await api('/api/v1/audio/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'/'+encodeURIComponent(selectedItem.itemId)+'?reciterId='+encodeURIComponent(reciterId),{method:'DELETE'});
    toast('অডিও মুছে ফেলা হয়েছে');
    await onLessonChange();
    await refreshTrackSummary();
    loadStats();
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
    const trackId = document.getElementById('iTrackId').value.trim();
    const lessonId = document.getElementById('iLessonId').value.trim();
    const editId = document.getElementById('iEditItemId').value.trim();
    const mId = Number(document.getElementById('iMakhraj').value);
    const mp = makhrajPresets.find(p=>p.id===mId);
    const payload = {
      arabicIndopak:document.getElementById('iAr').value.trim(),
      arabicUthmani:document.getElementById('iArUth').value.trim()||undefined,
      transliterationBn:document.getElementById('iBn').value.trim(),
      transliterationEn:document.getElementById('iEn').value.trim(),
      tajweedTag:document.getElementById('iTag').value,
      hintBn:document.getElementById('iHint').value.trim()||undefined,
      makhrajZoneKey:mp?.zoneKey, makhrajTitleBn:mp?.titleBn, makhrajGuideBn:mp?.guideBn,
    };
    if(editId){
      await api('/api/v1/curriculum/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'/items/'+encodeURIComponent(editId),{method:'PUT',json:payload});
      toast('আইটেম আপডেট হয়েছে');
      cancelItemEdit();
    } else {
      await api('/api/v1/curriculum/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'/items',{method:'POST',json:payload});
      toast('শব্দ ও মাখরাজ সংরক্ষিত হয়েছে');
    }
    document.getElementById('iAr').value='';
    document.getElementById('iArUth').value='';
    document.getElementById('iBn').value='';
    document.getElementById('iEn').value='';
    document.getElementById('iHint').value='';
    onLessonChange();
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
    const [r, pubRes, repRes] = await Promise.all([
      api('/api/v1/audio/pending'),
      api('/api/v1/admin/publications/pending').catch(()=>({publications:[]})),
      api('/api/v1/admin/reports').catch(()=>({reports:[]}))
    ]);
    const pubs = pubRes.publications || [];
    document.getElementById('pubReviewList').innerHTML = pubs.length===0
      ? '<div style="color:var(--muted)">কোনো পাবলিক পাঠ যাচাইয়ের জন্য অপেক্ষমাণ নেই।</div>'
      : pubs.map(p=>{
          const clips = (p.sampleClips||[]).map(c=>'<div class="row" style="margin:4px 0"><small style="min-width:95px">'+esc(c.itemId)+'</small><audio controls src="'+esc(c.url)+'" style="height:30px"></audio></div>').join('');
          return '<div class="custom-row" style="display:block;padding:12px">'+
            '<div class="row" style="justify-content:space-between">'+
              '<div><b>'+esc(p.reciterName||p.reciterId)+'</b> <small style="color:var(--muted)">('+esc(p.reciterQualification||'')+' • '+esc(p.reciterLanguage||'bn')+')</small><br><small>'+esc(p.trackId)+' / '+esc(p.lessonId)+' ('+p.itemCount+'/'+p.requiredItemCount+')'+(p.needsRecheck?' • পুনঃযাচাই':'')+'</small></div>'+
              '<div class="row"><button type="button" class="btn-p" onclick="reviewPublication(\\''+esc(p.reciterId)+'\\',\\''+esc(p.trackId)+'\\',\\''+esc(p.lessonId)+'\\',\\'approved\\')">অনুমোদন</button><button type="button" class="btn-r" onclick="reviewPublication(\\''+esc(p.reciterId)+'\\',\\''+esc(p.trackId)+'\\',\\''+esc(p.lessonId)+'\\',\\'rejected\\')">ফেরত পাঠান</button></div>'+
            '</div>'+
            (clips ? '<div style="margin-top:8px">'+clips+'</div>' : '')+
          '</div>';
        }).join('');

    const items = r.items||[];
    document.getElementById('pendingList').innerHTML = items.length===0 ? '<div style="color:var(--muted)">কোনো অডিও রিভিউয়ের জন্য অপেক্ষমাণ নেই।</div>' :
      '<div class="table-wrap"><table><thead><tr><th>আইটেম</th><th>ক্বারী</th><th>শুনুন</th><th>সিদ্ধান্ত</th></tr></thead><tbody>'+
      items.map(it=>'<tr><td><b>'+esc(it.itemId)+'</b><br><small>'+esc(it.trackId)+'/'+esc(it.lessonId)+'</small></td><td>'+esc(it.uploadedBy||it.reciterId)+'</td><td><audio controls src="'+esc(it.url)+'" style="height:32px"></audio></td><td class="row"><button type="button" class="btn-p" onclick="reviewAudio(\\''+esc(it.trackId)+'\\',\\''+esc(it.lessonId)+'\\',\\''+esc(it.itemId)+'\\',\\''+esc(it.reciterId)+'\\',\\'published\\')">প্রকাশ</button><button type="button" class="btn-r" onclick="reviewAudio(\\''+esc(it.trackId)+'\\',\\''+esc(it.lessonId)+'\\',\\''+esc(it.itemId)+'\\',\\''+esc(it.reciterId)+'\\',\\'rejected\\')">বাতিল</button></td></tr>').join('')+'</tbody></table></div>';

    const reps = (repRes.reports || []).filter(x=>x.status==='open');
    document.getElementById('reportsList').innerHTML = reps.length===0
      ? '<div style="color:var(--muted)">কোনো পেন্ডিং রিপোর্ট নেই।</div>'
      : reps.map(rp=>'<div class="custom-row"><div><b>'+esc(rp.reciterName||rp.reciterId)+'</b> — '+esc(rp.reason)+'<br><small style="color:var(--muted)">'+esc(rp.lessonId||'')+' '+esc(rp.itemId||'')+' • '+esc(rp.details||'')+'</small></div><div class="row"><button type="button" class="btn-g" onclick="resolveReport(\\''+esc(rp.id)+'\\',\\'dismissed\\',false)">খারিজ</button><button type="button" class="btn-r" onclick="resolveReport(\\''+esc(rp.id)+'\\',\\'action_taken\\',true)">সাসপেন্ড</button></div></div>').join('');
  }catch(e){ document.getElementById('pendingList').innerHTML = '<div style="color:var(--red)">'+esc(e.message)+'</div>'; }
}
async function reviewPublication(recId, trackId, lessonId, decision){
  let reviewNotes = '';
  if(decision==='rejected'){
    const entered = await openActionModal({
      title:'সংশোধনের নির্দেশ দিন',
      desc:'শিক্ষকের জন্য মন্তব্য লিখুন:',
      inputPlaceholder:'যেমন: তাজবীদ ও মাখরাজ আরও স্পষ্ট করুন...',
      confirmLabel:'ফেরত পাঠান',
      danger:true
    });
    if(entered === null) return;
    reviewNotes = entered;
  }
  try{
    await api('/api/v1/admin/publications/'+encodeURIComponent(recId)+'/'+encodeURIComponent(trackId)+'/'+encodeURIComponent(lessonId)+'/review',{method:'POST',json:{decision,reviewNotes}});
    toast('যাচাইকরণ আপডেট সম্পন্ন'); loadPending(); loadReciters(); loadStats();
  }catch(e){ toast(e.message,true); }
}
async function resolveReport(id, status, suspendReciter){
  if(suspendReciter){
    const ok = await openActionModal({title:'শিক্ষক সাসপেন্ড করবেন?',desc:'এই শিক্ষকের সব পাবলিক পাঠ ও অডিও অস্থায়ীভাবে বন্ধ হয়ে যাবে।',confirmLabel:'সাসপেন্ড করুন',danger:true});
    if(!ok) return;
  }
  try{
    await api('/api/v1/admin/reports/'+encodeURIComponent(id),{method:'PATCH',json:{status,suspendReciter}});
    toast('রিপোর্ট সমাধান হয়েছে'); loadPending(); loadReciters();
  }catch(e){ toast(e.message,true); }
}
async function reviewAudio(t,l,i,rec,status){
  let notes = '';
  if(status==='rejected'){
    const entered = await openActionModal({
      title:'অডিও বাতিল করুন',
      desc:'ক্বারীর জন্য বাতিলের কারণ লিখুন:',
      inputPlaceholder:'যেমন: মদ্দের টান কম হয়েছে...',
      confirmLabel:'বাতিল করুন',
      danger:true
    });
    if(entered === null) return;
    notes = entered;
  }
  try{
    await api('/api/v1/audio/'+encodeURIComponent(t)+'/'+encodeURIComponent(l)+'/'+encodeURIComponent(i)+'/status',{method:'PATCH',json:{reciterId:rec,status,reviewNotes:notes}});
    toast('আপডেট সম্পন্ন'); loadPending(); loadStats(); refreshTrackSummary();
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
    document.getElementById('appsList').innerHTML = (r.applications||[]).filter(a=>a.status==='pending').map(a=>'<div class="row" style="justify-content:space-between;padding:6px 0;border-bottom:1px solid var(--line)"><div><b>'+esc(a.name)+'</b> ('+esc(a.email)+')<br><small>'+esc(a.qualification||'')+'</small></div><div class="row"><button type="button" class="btn-p" onclick="reviewApp(\\''+esc(a.id)+'\\',true)">অনুমোদন</button><button type="button" class="btn-r" onclick="reviewApp(\\''+esc(a.id)+'\\',false)">বাতিল</button></div></div>').join('') || '<small style="color:var(--muted)">কোনো পেন্ডিং আবেদন নেই</small>';
  }catch{ document.getElementById('staffList').innerHTML = '<small style="color:var(--muted)">স্টাফ তালিকা দেখতে Admin অনুমতি প্রয়োজন।</small>'; }
}
async function saveStaffUser(){
  try{
    await api('/api/v1/admin/users',{method:'POST',json:{email:document.getElementById('uEmail').value.trim(),name:document.getElementById('uName').value.trim(),role:document.getElementById('uRole').value,passcode:document.getElementById('uPass').value,qualification:document.getElementById('uQual').value.trim()}});
    toast('স্টাফ সংরক্ষিত হয়েছে'); loadStaffAndLogs();
  }catch(e){ toast(e.message,true); }
}
async function reviewApp(id, approve){
  let passcode = '';
  if(approve){
    const entered = await openActionModal({
      title:'আবেদন অনুমোদন করুন',
      desc:'নতুন ক্বারী/আলেমের জন্য স্টুডিও পাসকোড দিন (কমপক্ষে ৬ অক্ষর):',
      inputPlaceholder:'পাসকোড লিখুন...',
      inputType:'password',
      confirmLabel:'অনুমোদন দিন'
    });
    if(entered === null) return;
    passcode = entered;
  } else {
    const ok = await openActionModal({
      title:'আবেদন বাতিল করবেন?',
      desc:'এই আবেদনটি প্রত্যাখ্যান হিসেবে সংরক্ষিত হবে।',
      confirmLabel:'বাতিল করুন',
      danger:true
    });
    if(!ok) return;
  }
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
