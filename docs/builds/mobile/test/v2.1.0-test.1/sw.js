// Each playtest owns a separate cache, including its copy of the shared art.
const PREFIX = 'cac.v2.1.0-test.1.';
const CACHE = PREFIX + '92dacb0584';
const CORE = ['./', 'index.html', 'player.js', 'script.js', 'stage.js', 'main.js',
  'game.bin', 'manifest.webmanifest', 'icon-180.png', 'icon-192.png', 'icon-512.png',
  '../../../../site/bg.jpg', '../../../../site/tap.png', '../../../../site/turn.png'];
const assets = new Set([...CORE, 'fine.bin'].map(path => new URL(path, self.location).href));
self.addEventListener('install', event => event.waitUntil((async () => {
  const cache = await caches.open(CACHE);
  await cache.addAll(CORE.map(url => new Request(url, { cache: 'reload' })));
  await self.skipWaiting();
})()));
self.addEventListener('activate', event => event.waitUntil((async () => {
  const stale = (await caches.keys()).filter(key => key.startsWith(PREFIX) && key !== CACHE);
  await Promise.all(stale.map(key => caches.delete(key)));
  await self.clients.claim();
})()));
self.addEventListener('fetch', event => {
  const url = new URL(event.request.url);
  url.search = '';
  if (event.request.method !== 'GET' || !assets.has(url.href)) return;
  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const hit = await cache.match(url.href);
    if (hit) return hit;
    const response = await fetch(event.request);
    if (response.status === 200) {
      try { await cache.put(url.href, response.clone()); } catch (_) { /* Storage full. */ }
    }
    return response;
  })());
});
