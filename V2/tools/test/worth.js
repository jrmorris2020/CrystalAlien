// What does every fighting unit give back for its price? node worth.js <rules> <matches per map> "<change>" [skill 2] [maps 0,1,2,3,4]
// Two equal commanders on every map. Printed for each type: how many a side makes, damage done in dollars for every dollar spent
// (a hit on something costs its owner the same share of its price as of its health), how many were lost and how long those lived.
// NW=4 workers. The change is code, for example "ccXU.UG={max:2,cost:900,maxHealth:250};"
const { fork } = require('child_process');
if (process.argv[2] === 'w') {
  const { Sim } = require('./sim.js');
  const play = j => {
    const s = new Sim({ level: 41 + j.m, team: 'good', diff: 1, seed: j.seed, dir: j.dir, before: `ccNextSeed=${j.seed * 7717 + 101};ccSk.both=true;ccSk.map=${j.m};ccSk.sup=true;ccSk.lv=${j.lv};ccSk.lv2=${j.lv};${j.ch}` });
    const L = s.level, A = {}, seen = new Map(), of = k => A[k] = A[k] || { n: 0, did: 0, lost: 0, life: 0 };
    // every shot that lands is told to us: lasers when they are fired, rockets when they arrive
    s.run('(function(tell){var W=Weapon;Weapon=function(p,by,type,x,y,x2,y2,at){W.apply(this,arguments);var me=this;if(type=="rocket"){var hit=this.collision;this.collision=function(){var h=at.health;hit.call(me);if(at.health<h)tell(by,at)}}else tell(by,at)}})')((by, at) => { if (at && at.stats) of(by.type.slice(0, 2)).did += 25 / at.stats.maxHealth * at.stats.cost; });
    for (let t = 0; t < 1380 * 25 && s.tick(23); t += 23) {
      for (const u of L.units) if (u.active && !u.stats.pickup && !seen.has(u.ccId)) { seen.set(u.ccId, [u, L.count]); const a = of(u.type.slice(0, 2)); a.n++; a.cost = u.stats.cost; }
      for (const [id, [u, t0]] of seen) if (!u.active) { seen.delete(id); const a = of(u.type.slice(0, 2)); a.lost++; a.life += (L.count - t0) / 1380; }
      if (!L.active) break;
    }
    const hq = q => L.buildings.some(b => b.active && b.stats.isHQ && b.team === q), g = hq('good'), e = hq('evil');
    return { A, min: L.count / 1380, win: g && !e ? 1 : e && !g ? 0 : .5 };
  };
  process.on('message', j => { let r; try { r = play(j); } catch (e) { r = { err: e.stack.slice(0, 300) }; } process.send(r); });
  process.send('up');
} else {
  const [dir, n, ch = '', lv = 2, maps = '0,1,2,3,4'] = process.argv.slice(2), J = [], R = [];
  for (let q = 0; q < +n; q++) for (const m of maps.split(',')) J.push({ dir, m: +m, seed: 900 + q, lv: +lv, ch });
  let live = +(process.env.NW || 4);
  for (let w = live; w--;) { const c = fork(__filename, ['w']); c.on('message', r => { if (r !== 'up') R.push(r); if (J.length) c.send(J.shift()); else { c.kill(); if (!--live) done(); } }); }
  function done() {
    const bad = R.filter(r => r.err), ok = R.filter(r => !r.err), T = {};
    if (bad.length) console.log(bad.length + ' errors, the first:', bad[0].err);
    for (const r of ok) for (const k in r.A) { const a = T[k] = T[k] || { n: 0, did: 0, lost: 0, life: 0 }; for (const q of ['n', 'did', 'lost', 'life']) a[q] += r.A[k][q]; a.cost = a.cost || r.A[k].cost; }
    console.log(ok.length, 'matches, astronauts win', ok.reduce((a, r) => a + r.win, 0) + ', median', ok.map(r => r.min).sort((a, b) => a - b)[ok.length >> 1].toFixed(1), 'minutes');
    const back = k => T[k].did / Math.max(1, T[k].n) / (T[k].cost || 1);
    for (const k of Object.keys(T).filter(k => k[0] === 'U').sort((a, b) => back(b) - back(a))) { const a = T[k]; console.log(k, (a.n / ok.length / 2).toFixed(1).padStart(5), 'a side at $' + a.cost, '| back for a dollar', back(k).toFixed(2), '| lost', Math.round(100 * a.lost / a.n) + '%, after', (a.life / Math.max(1, a.lost)).toFixed(1), 'minutes'); }
    process.exit(0);
  }
}
