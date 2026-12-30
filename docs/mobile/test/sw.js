// Keeps the game on the phone, so that it starts without a connection. src/web.py writes a new number into V with every build,
// which makes phones fetch the new files.
const V='mobiletest-b2607dfee6',CORE=['./','index.html','player.js','script.js','stage.js','sets.js','net.js','link.js','twin.js','roll.js','main.js','game.bin','retro.bin','manifest.webmanifest','icon-180.png','../../site/bg.jpg','../../site/tap.png','../../site/turn.png'];
const old=async()=>(await caches.keys()).filter(k=>k.startsWith('mobiletest-')&&k!==V),any={ignoreSearch:true};
self.addEventListener('install',e=>e.waitUntil((async()=>{const c=await caches.open(V),get=l=>c.addAll(l.map(u=>new Request(u,{cache:'reload'})));await get(CORE);
 // the upscaled pictures are large: a new version brings them along only when this phone had them before
 for(const k of await old())if(await(await caches.open(k)).match('fine.bin',any)){await get(['fine.bin']).catch(()=>{});break}
 await self.skipWaiting()})()));
self.addEventListener('activate',e=>e.waitUntil((async()=>{for(const k of await old())await caches.delete(k);await self.clients.claim()})()));
// what is kept comes first, unless the page asks for pictures afresh because the kept ones did not fit
self.addEventListener('fetch',e=>{const q=e.request,u=new URL(q.url);if(q.method!=='GET'||u.origin!==location.origin)return;
 e.respondWith((async()=>{const c=await caches.open(V),h=q.cache==='reload'&&/\.bin$/.test(u.pathname)?null:await c.match(q,any);if(h)return h;
  const r=await fetch(q);if(r.ok&&r.status===200){const k=r.clone();c.delete(q,any).then(()=>c.put(q,k)).catch(()=>{})}return r})())});
