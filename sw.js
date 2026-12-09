const V='lza-v6';
// Cache lain yang jangan ikut dihapus saat versi naik:
// dongeng-v1 = PDF & sampul (dibuat index.html), lza-cdn = pustaka & font dari CDN
const CDN='lza-cdn-v1';
const KEEP=['dongeng-v1',CDN];
const SHELL=['./','index.html','config.js','manifest.webmanifest','banner.jpg','icon-192.png','icon-512.png','icon-maskable-512.png','apple-touch-icon.png','favicon.png'];
// Pustaka dari CDN (versinya terkunci di URL, jadi aman disimpan lama)
const CDN_HOSTS=['cdn.jsdelivr.net','cdnjs.cloudflare.com','fonts.googleapis.com','fonts.gstatic.com'];
const CDN_PRE=[
  'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.45.4/dist/umd/supabase.min.js',
  'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.min.js',
  'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.worker.min.js'
];

self.addEventListener('install',e=>{
  e.waitUntil(Promise.all([
    caches.open(V).then(c=>c.addAll(SHELL)),
    caches.open(CDN).then(c=>Promise.all(CDN_PRE.map(u=>c.add(new Request(u,{mode:'cors'})).catch(()=>{}))))
  ]));
  self.skipWaiting();
});
self.addEventListener('activate',e=>{
  e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V&&!KEEP.includes(x)).map(x=>caches.delete(x)))));
  self.clients.claim();
});
self.addEventListener('fetch',e=>{
  if(e.request.method!=='GET')return;
  const u=new URL(e.request.url);
  // CDN: ambil dari cache dulu (cepat & bisa offline), kalau belum ada baru dari internet
  if(CDN_HOSTS.includes(u.hostname)){
    e.respondWith(caches.open(CDN).then(async c=>{
      const hit=await c.match(e.request);if(hit)return hit;
      const r=await fetch(e.request);
      if(r.ok||r.type==='opaque')c.put(e.request,r.clone());
      return r;
    }));
    return;
  }
  if(u.origin!==location.origin)return; // Supabase dll: tidak di-cache di sini
  // File aplikasi: internet dulu (selalu terbaru), cadangan dari cache kalau offline
  e.respondWith(fetch(e.request).then(r=>{
    if(r.ok){const c=r.clone();caches.open(V).then(x=>x.put(e.request,c))}
    return r;
  }).catch(()=>caches.match(e.request,{ignoreSearch:true}).then(r=>r||(e.request.mode==='navigate'?caches.match('index.html'):Response.error()))));
});
