// Offline copy: core files up front, the Ruffle engine this phone picks is kept on first use.
const V='cac-1',CORE=['./','index.html','game.swf','dialogue.xml','ruffle/ruffle.js','bg.jpg','start.png','turn.png','icon-180.png','manifest.webmanifest'];
self.addEventListener('install',e=>e.waitUntil(caches.open(V).then(c=>c.addAll(CORE)).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{const u=new URL(e.request.url);if(e.request.method!=='GET'||u.origin!==location.origin)return;
e.respondWith(caches.open(V).then(c=>c.match(e.request,{ignoreSearch:true}).then(h=>h||fetch(e.request).then(r=>{if(r.ok&&r.status===200)c.put(e.request,r.clone());return r}))))});
