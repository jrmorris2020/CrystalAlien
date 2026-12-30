// Keeps the game on the phone, so that it starts without a connection. src/web.py writes a new number into V with every build,
// which makes phones fetch the new files.
const V='mobile-cb6723b9a8',CORE=['./','index.html','player.js','script.js','stage.js','net.js','link.js','main.js','game.bin','manifest.webmanifest','icon-180.png','../../site/bg.jpg','../../site/tap.png','../../site/turn.png'];
self.addEventListener('install',e=>e.waitUntil(caches.open(V).then(c=>c.addAll(CORE.map(u=>new Request(u,{cache:'reload'})))).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x.startsWith('mobile-')&&x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{const u=new URL(e.request.url);if(e.request.method!=='GET'||u.origin!==location.origin)return;
 e.respondWith(caches.open(V).then(c=>c.match(e.request,{ignoreSearch:true}).then(h=>h||fetch(e.request).then(r=>{if(r.ok&&r.status===200)c.put(e.request,r.clone());return r}))))});
