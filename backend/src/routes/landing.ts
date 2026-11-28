import { Env } from '../types';

export function buildStatusPayload(env: Env) {
  return {
    service: 'Al-Bayan Quran Learning Audio, Curriculum & Scholar Studio Service',
    version: '2.1.0',
    status: 'online',
    runtime: 'Cloudflare Workers (Edge)',
    r2_storage: 'APAC (Standard)',
    d1_database: 'quran-learning-db (Active)',
    cdn_base_url: env.CDN_BASE_URL,
    web_app_url: env.WEB_APP_URL || 'https://al-bayan-quran.albayan-quran.workers.dev',
    studio_url: '/studio',
    timestamp: new Date().toISOString(),
  };
}

export function renderLandingHtml(env: Env): string {
  const cdnUrl = env.CDN_BASE_URL || 'https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev';
  const webAppUrl = env.WEB_APP_URL || 'https://al-bayan-quran.albayan-quran.workers.dev';
  return `<!DOCTYPE html>
<html lang="bn">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>আল-বায়ান কুরআন শিক্ষা ও তাজবীদ প্ল্যাটফর্ম | Al-Bayan Edge</title>
<link rel="icon" type="image/png" href="/app-icon.png" />
<link rel="apple-touch-icon" href="/app-icon.png" />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Amiri:wght@400;700&family=Noto+Sans+Bengali:wght@400;600;700;800&display=swap" />
<style>
:root{
  --bg:#F7F3EA;--card:#FFFDF8;--recessed:#EFE9DC;--ink:#1B2420;--muted:#5B655F;--line:#E2DACB;
  --pri:#0F5A45;--pri-hover:#0B4736;--pri-soft:#E3EFEA;--gold:#A67C2E;--gold-soft:#F6EEDF;
  --shadow:0 4px 18px rgba(15,90,69,.06);--header-bg:linear-gradient(135deg,#0F5A45,#0A3F30);
}
[data-theme="dark"]{
  --bg:#0E1512;--card:#151F1B;--recessed:#1C2923;--ink:#EDE7DA;--muted:#A2B0A7;--line:#26362F;
  --pri:#2EA885;--pri-hover:#258F71;--pri-soft:#163329;--gold:#D4AF37;--gold-soft:#2A2416;
  --shadow:0 4px 20px rgba(0,0,0,.35);--header-bg:linear-gradient(135deg,#0B3D2E,#07281E);
}
*{box-sizing:border-box}
html,body{margin:0;padding:0;max-width:100%;overflow-x:hidden;font-family:'Noto Sans Bengali',system-ui,-apple-system,sans-serif;background:var(--bg);color:var(--ink);line-height:1.6}
.ar{font-family:'Amiri','Noto Naskh Arabic',serif;direction:rtl;unicode-bidi:bidi-override}
a{color:inherit;text-decoration:none}
.topbar{background:var(--header-bg);color:#FFFDF8;border-bottom:1px solid rgba(255,255,255,.1)}
.topbar-inner{max-width:1120px;margin:0 auto;padding:14px 18px;display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap}
.brand{display:flex;align-items:center;gap:11px;min-width:0}
.brand-mark{width:40px;height:40px;border-radius:12px;background:rgba(255,255,255,.14);border:1px solid rgba(212,175,55,.45);display:grid;place-items:center;font-size:20px;flex-shrink:0;overflow:hidden}
.brand-title{font-size:17px;font-weight:800;line-height:1.2}
.brand-sub{font-size:12px;opacity:.85}
.nav-actions{display:flex;align-items:center;gap:8px;flex-wrap:wrap}
.btn{display:inline-flex;align-items:center;justify-content:center;gap:7px;padding:10px 16px;min-height:40px;border-radius:11px;font:inherit;font-size:13.5px;font-weight:700;cursor:pointer;border:1px solid transparent;transition:background .15s,border-color .15s,transform .15s}
.btn-pri{background:var(--pri);color:#fff}
.btn-pri:hover{background:var(--pri-hover)}
.btn-gold{background:#A67C2E;color:#FFFDF8}
.btn-gold:hover{background:#8E6822}
.btn-outline{background:var(--card);color:var(--ink);border-color:var(--line)}
.btn-outline:hover{border-color:var(--pri)}
.btn-ghost-hdr{background:rgba(255,255,255,.14);color:#FFFDF8;border:1px solid rgba(255,255,255,.22)}
.btn-ghost-hdr:hover{background:rgba(255,255,255,.22)}
.wrap{max-width:1120px;margin:0 auto;padding:22px 18px 40px}
.hero{background:var(--card);border:1px solid var(--line);border-radius:22px;padding:28px 24px;box-shadow:var(--shadow);position:relative;overflow:hidden;margin-bottom:20px}
.hero-bismillah{font-size:26px;color:var(--gold);margin-bottom:8px;font-weight:700}
.status-pill{display:inline-flex;align-items:center;gap:7px;background:var(--pri-soft);color:var(--pri);border:1px solid rgba(15,90,69,.22);padding:4px 12px;border-radius:999px;font-size:12px;font-weight:700;margin-bottom:10px}
.dot{width:8px;height:8px;border-radius:50%;background:#16A34A;display:inline-block}
.hero h1{margin:0 0 8px;font-size:clamp(22px,3.2vw,31px);line-height:1.25;font-weight:800}
.hero p{margin:0 0 18px;color:var(--muted);max-width:700px;font-size:14.5px}
.hero-cta{display:flex;gap:10px;flex-wrap:wrap}
.metrics-grid{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:12px;margin-bottom:20px}
.metric-card{background:var(--card);border:1px solid var(--line);border-radius:16px;padding:16px;box-shadow:var(--shadow)}
.metric-lbl{font-size:12px;color:var(--muted);font-weight:700}
.metric-val{font-size:24px;font-weight:800;color:var(--pri);margin:4px 0 2px;line-height:1.2}
.metric-sub{font-size:12px;color:var(--muted)}
.card{background:var(--card);border:1px solid var(--line);border-radius:18px;padding:18px;box-shadow:var(--shadow);margin-bottom:18px}
.card h2{margin:0 0 6px;font-size:17px;font-weight:800}
.cov-row{margin-top:12px}
.cov-head{display:flex;justify-content:space-between;font-size:13px;font-weight:700;margin-bottom:6px;gap:8px}
.bar-bg{height:10px;border-radius:999px;background:var(--recessed);overflow:hidden;border:1px solid var(--line)}
.bar-fill{height:100%;background:linear-gradient(90deg,var(--pri),var(--gold));width:0%;transition:width .35s ease}
.api-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:10px;margin-top:12px}
.api-card{display:block;background:var(--recessed);border:1px solid var(--line);border-radius:14px;padding:13px 14px;transition:border-color .15s,transform .15s}
.api-card:hover{border-color:var(--pri);transform:translateY(-1px)}
.api-method{display:inline-block;font-size:11px;font-weight:800;padding:2px 7px;border-radius:6px;background:var(--pri-soft);color:var(--pri);margin-bottom:5px}
.api-path{font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:12.5px;font-weight:700;word-break:break-all}
.api-desc{font-size:12px;color:var(--muted);margin-top:3px}
footer{max-width:1120px;margin:0 auto;padding:0 18px 28px;color:var(--muted);font-size:12px;display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px}
@media (max-width:900px){
  .metrics-grid{grid-template-columns:repeat(2,minmax(0,1fr))}
}
@media (max-width:520px){
  .metrics-grid{grid-template-columns:1fr}
  .hero{padding:20px 16px}
}
</style>
</head>
<body>
<header class="topbar">
  <div class="topbar-inner">
    <a href="/" class="brand">
      <div class="brand-mark"><img src="/app-icon.png" alt="Al-Bayan Logo" style="width:100%;height:100%;object-fit:cover;display:block" /></div>
      <div>
        <div class="brand-title">আল-বায়ান (Al-Bayan)</div>
        <div class="brand-sub">Cloudflare Edge Audio &amp; Curriculum Platform</div>
      </div>
    </a>
    <div class="nav-actions">
      <a href="${webAppUrl}" target="_blank" rel="noopener" class="btn btn-pri">📖 ওয়েব অ্যাপ</a>
      <a href="/studio" class="btn btn-gold">🎙️ হাফেজ স্টুডিও</a>
      <button id="themeBtn" class="btn btn-ghost-hdr" type="button" onclick="toggleTheme()" aria-label="থিম পরিবর্তন">🌙 ডার্ক</button>
    </div>
  </div>
</header>

<main class="wrap">
  <section class="hero">
    <div class="status-pill"><span class="dot"></span> Cloudflare Workers Edge · অনলাইন (v2.1.0)</div>
    <div class="ar hero-bismillah">بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ</div>
    <h1>আল-বায়ান কুরআন শিক্ষা ও তাজবীদ প্ল্যাটফর্ম</h1>
    <p>নূরানী ও নাদিয়াতুল কায়দার বিশুদ্ধ মাখরাজ, তাজবীদ এবং ক্বারীদের কণ্ঠস্বর সংরক্ষণের জন্য দ্রুতগতির Cloudflare Workers, D1 এবং R2 এজ প্ল্যাটফর্ম।</p>
    <div class="hero-cta">
      <a href="${webAppUrl}" target="_blank" rel="noopener" class="btn btn-pri">📖 ওয়েব অ্যাপে কুরআন শিখুন</a>
      <a href="/studio" class="btn btn-gold">🎙️ হাফেজ ও আলেম স্টুডিও খুলুন</a>
      <a href="/api/v1/status" class="btn btn-outline">⚙️ API স্ট্যাটাস JSON</a>
    </div>
  </section>

  <section class="metrics-grid" aria-label="প্ল্যাটফর্ম পরিসংখ্যান">
    <div class="metric-card">
      <div class="metric-lbl">সক্রিয় কারিকুলাম ট্র্যাক</div>
      <div class="metric-val" id="mTracks">...</div>
      <div class="metric-sub" id="mTracksSub">নূরানী, নাদিয়াতুল ও তাজবীদ</div>
    </div>
    <div class="metric-card">
      <div class="metric-lbl">মোট পাঠ ও অনুশীলন আইটেম</div>
      <div class="metric-val" id="mCatalog">...</div>
      <div class="metric-sub" id="mCatalogSub">R2 বান্ডেল ক্যাটালগ</div>
    </div>
    <div class="metric-card">
      <div class="metric-lbl">অনুমোদিত ক্বারী প্রোফাইল</div>
      <div class="metric-val" id="mReciters">...</div>
      <div class="metric-sub" id="mRecitersSub">D1 রেকর্ডার ডিরেক্টরি</div>
    </div>
    <div class="metric-card">
      <div class="metric-lbl">প্রকাশিত অডিও রেকর্ডিং</div>
      <div class="metric-val" id="mAudio">...</div>
      <div class="metric-sub" id="mAudioSub">HTTP 206 রেঞ্জ স্ট্রিমিং</div>
    </div>
  </section>

  <section class="card">
    <h2>নূরানী ও নাদিয়াতুল অডিও কভারেজ</h2>
    <div style="font-size:13px;color:var(--muted)">রিয়েল-টাইম D1 ম্যানিফেস্ট ও R2 বান্ডেল ক্যাটালগ থেকে সংগৃহীত অগ্রগতি</div>
    <div class="cov-row">
      <div class="cov-head"><span>নূরানী কায়দা (১৪ পাঠ)</span><span id="covNooraniTxt">লোড হচ্ছে...</span></div>
      <div class="bar-bg"><div class="bar-fill" id="covNooraniBar"></div></div>
    </div>
    <div class="cov-row">
      <div class="cov-head"><span>নাদিয়াতুল কায়দা (১৮ পাঠ)</span><span id="covNadiatulTxt">লোড হচ্ছে...</span></div>
      <div class="bar-bg"><div class="bar-fill" id="covNadiatulBar"></div></div>
    </div>
  </section>

  <section class="card">
    <h2>পাবলিক এজ API ডিরেক্টরি</h2>
    <div style="font-size:13px;color:var(--muted)">অ্যাপ ও স্টুডিও ক্লায়েন্টদের জন্য উন্মুক্ত কনফিগারেশন, কারিকুলাম ও অডিও ম্যানিফেস্ট এন্ডপয়েন্ট</div>
    <div class="api-grid">
      <a class="api-card" href="/health"><span class="api-method">GET</span><div class="api-path">/health</div><div class="api-desc">সার্ভিস হেলথচেক ও আপটাইম</div></a>
      <a class="api-card" href="/api/v1/status"><span class="api-method">GET</span><div class="api-path">/api/v1/status</div><div class="api-desc">সার্ভার ও স্টোরেজ মেটাডাটা JSON</div></a>
      <a class="api-card" href="/api/v1/curriculum/tracks"><span class="api-method">GET</span><div class="api-path">/api/v1/curriculum/tracks</div><div class="api-desc">সক্রিয় কারিকুলাম ট্র্যাকসমূহ</div></a>
      <a class="api-card" href="/api/v1/curriculum/bundled-catalog"><span class="api-method">GET</span><div class="api-path">/api/v1/curriculum/bundled-catalog</div><div class="api-desc">৩২ পাঠের সম্পূর্ণ আইটেম ক্যাটালগ</div></a>
      <a class="api-card" href="/api/v1/curriculum/makhraj-presets"><span class="api-method">GET</span><div class="api-path">/api/v1/curriculum/makhraj-presets</div><div class="api-desc">১৭টি বিশুদ্ধ মাখরাজ ও উচ্চারণ গাইড</div></a>
      <a class="api-card" href="/api/v1/curriculum/tajweed-rules"><span class="api-method">GET</span><div class="api-path">/api/v1/curriculum/tajweed-rules</div><div class="api-desc">তাজবীদ নিয়ম ও উদাহরণ এনসাইক্লোপিডিয়া</div></a>
      <a class="api-card" href="/api/v1/reciters"><span class="api-method">GET</span><div class="api-path">/api/v1/reciters</div><div class="api-desc">অনুমোদিত ক্বারী ও রেকর্ডিং সংখ্যা</div></a>
      <a class="api-card" href="${webAppUrl}" target="_blank" rel="noopener"><span class="api-method">WEB APP</span><div class="api-path">${webAppUrl}</div><div class="api-desc">নূরানী ও নাদিয়াতুল কায়দা ইন্টারঅ্যাক্টিভ লার্নিং ওয়েব অ্যাপ</div></a>
      <a class="api-card" href="/studio"><span class="api-method">WEB</span><div class="api-path">/studio</div><div class="api-desc">হাফেজ ভয়েস রেকর্ডিং ও আলেম CMS পোর্টাল</div></a>
    </div>
  </section>
</main>

<footer>
  <span>Al-Bayan Quran Learning · R2 CDN: ${cdnUrl}</span>
  <span>Cloudflare Workers + D1 + R2</span>
</footer>

<script>
function applyTheme(t){
  document.documentElement.setAttribute('data-theme', t);
  var btn = document.getElementById('themeBtn');
  if(btn) btn.textContent = t === 'dark' ? '☀️ লাইট' : '🌙 ডার্ক';
}
function toggleTheme(){
  var next = document.documentElement.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
  localStorage.setItem('qb_theme', next);
  applyTheme(next);
}
applyTheme(localStorage.getItem('qb_theme') || 'light');

async function loadOverview(){
  try{
    var results = await Promise.all([
      fetch('/api/v1/curriculum/tracks').then(function(r){return r.json();}).catch(function(){return {};}),
      fetch('/api/v1/curriculum/bundled-catalog').then(function(r){return r.json();}).catch(function(){return {};}),
      fetch('/api/v1/reciters').then(function(r){return r.json();}).catch(function(){return {};}),
      fetch('/api/v1/manifest/noorani/summary').then(function(r){return r.json();}).catch(function(){return {};}),
      fetch('/api/v1/manifest/nadiatul/summary').then(function(r){return r.json();}).catch(function(){return {};})
    ]);
    var tracks = results[0].tracks || [];
    var catTracks = (results[1].catalog && results[1].catalog.tracks) || [];
    var reciters = results[2].reciters || [];
    var noorSum = results[3].lessons || {};
    var nadSum = results[4].lessons || {};

    var totalLessons = 0, totalItems = 0, noorItems = 0, nadItems = 0;
    for(var i=0;i<catTracks.length;i++){
      var ct = catTracks[i];
      var ls = ct.lessons || [];
      totalLessons += ls.length;
      for(var j=0;j<ls.length;j++){
        var c = (ls[j].items || []).length;
        totalItems += c;
        if(ct.trackId === 'noorani') noorItems += c;
        if(ct.trackId === 'nadiatul') nadItems += c;
      }
    }
    function sumPub(obj){
      var vals = Object.values(obj || {}), s = 0;
      for(var k=0;k<vals.length;k++) s += Number(vals[k].publishedCount || 0);
      return s;
    }
    var noorPub = sumPub(noorSum), nadPub = sumPub(nadSum);
    var recPub = 0;
    for(var r=0;r<reciters.length;r++) recPub += Number(reciters[r].recordingCount || 0);
    var totalPub = Math.max(recPub, noorPub + nadPub);

    document.getElementById('mTracks').textContent = String(tracks.length);
    document.getElementById('mCatalog').textContent = totalLessons + ' পাঠ';
    document.getElementById('mCatalogSub').textContent = 'মোট ' + totalItems + ' টি আইটেম';
    document.getElementById('mReciters').textContent = String(reciters.length);
    document.getElementById('mAudio').textContent = String(totalPub);

    var noorPct = noorItems ? Math.min(100, Math.round((noorPub / noorItems) * 100)) : 0;
    var nadPct = nadItems ? Math.min(100, Math.round((nadPub / nadItems) * 100)) : 0;
    document.getElementById('covNooraniTxt').textContent = noorPub + ' / ' + noorItems + ' (' + noorPct + '%)';
    document.getElementById('covNooraniBar').style.width = noorPct + '%';
    document.getElementById('covNadiatulTxt').textContent = nadPub + ' / ' + nadItems + ' (' + nadPct + '%)';
    document.getElementById('covNadiatulBar').style.width = nadPct + '%';
  }catch(e){}
}
loadOverview();
</script>
</body>
</html>`;
}
