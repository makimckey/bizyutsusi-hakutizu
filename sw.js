/* 美術史白地図 service worker: keeps every file on the phone so the app opens offline */
const CACHE='bj-3cb1b3b695';
const FILES=['./','index.html','manifest.webmanifest','d3.min.js','topojson-client.min.js','world-110m.json','world.json','japan-pref.json','fonts/ShipporiMincho-ExtraBold.woff2','fonts/ZenKakuGothicNew-Regular.woff2','fonts/ZenKakuGothicNew-Medium.woff2','fonts/ZenKakuGothicNew-Bold.woff2','icons/icon-192.png','icons/icon-512.png','icons/icon-maskable-512.png','icons/apple-touch-icon.png','icons/favicon-32.png'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(CACHE).then(c=>c.addAll(FILES.map(f=>new Request(f,{cache:'reload'})))))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k.startsWith('bj-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim()))});
self.addEventListener('message',e=>{if(e.data==='skipWaiting')self.skipWaiting()});
self.addEventListener('fetch',e=>{
  const r=e.request;
  if(r.method!=='GET'||new URL(r.url).origin!==location.origin)return;
  if(r.mode==='navigate'){e.respondWith(caches.match('index.html').then(h=>h||fetch(r)).catch(()=>fetch(r)));return}
  e.respondWith(caches.match(r,{ignoreSearch:true}).then(h=>h||fetch(r)));
});
