// Ways to play for a Lunatic that gets nothing for free: one map at a time, against Hard and the tricks. Phone version.
// node lunatic.js <rules> <map 0..4> <minutes> <out.json> [start.json]    search: changes plans, tastes and habits at random, keeps what wins
// node lunatic.js check <rules> <matches> [maps, 2,3,4] [tricks, honest]    how the ways in the rules (fair in ccMaps) do in fresh matches
// NW=3 workers, SEED=1 another search, OPP=found.json has to beat these too, WAYS=6,7 starts from these of cbPlansX, CAP=14 minutes a match,
// CHECK=48 fresh matches for each of the five best, TRICKS=turtle,boom the tricks to play against, LV=2 checks Hard instead
const fs = require('fs'), { fork } = require('child_process'), E = process.env;
if (process.argv[2] === 'w') {
  process.argv[2] = '-'; // play.js would answer as a worker too
  const play = require('./play.js');
  process.on('message', j => {
    let r;
    try {
      const s = play.open(j), L = s.level, foe = j.side === 'good' ? 'evil' : 'good', seen = new Map(), lost = { good: 0, evil: 0 };
      const plan = L.ccB[foe].plan;
      play.start(s, j);
      for (let t = 0; t < 1380 * j.cap && s.tick(23); t += 23) {
        for (const l of [L.units, L.buildings]) for (const u of l) if (u.active && !u.stats.pickup) seen.set(u.ccId, u);
        for (const [id, u] of seen) if (!u.active) { seen.delete(id); lost[u.team] += u.stats.cost || 0; }
        if (!L.active) break;
      }
      // seen from Lunatic: 1 it won, 0 it lost
      const hq = q => L.buildings.some(b => b.active && b.stats.isHQ && b.team === q), a = hq(foe), b = hq(j.side);
      r = { m: j.m, side: foe, plan, win: a && !b ? 1 : b && !a ? 0 : .5, min: L.count / 1380, own: lost[foe], his: lost[j.side] };
    } catch (e) { r = { err: e.stack.split('\n').slice(0, 3).join(' ') }; }
    r.id = j.id; process.send(r);
  });
  process.send('up');
} else {
  const TR = require('./tricks.js'), W = [], wait = [], cb = new Map(); let id = 0;
  const feed = () => { for (const w of W) if (w.free && wait.length) { w.free = false; w.send(wait.shift()); } };
  for (let q = 0; q < +(E.NW || 3); q++) { const w = fork(__filename, ['w']); w.free = false; w.on('message', r => { w.free = true; if (r !== 'up') { const c = cb.get(r.id); cb.delete(r.id); c(r); } feed(); }); W.push(w); }
  const run = j => new Promise(ok => { j.id = ++id; cb.set(j.id, r => ok(Object.assign(r, { name: j.name }))); wait.push(j); feed(); });
  const pc = l => l.length ? Math.round(100 * l.reduce((a, r) => a + r.win, 0) / l.length) + '% of ' + l.length : '-';
  (process.argv[2] === 'check' ? check(...process.argv.slice(3)) : search(...process.argv.slice(2))).then(() => process.exit(0));

  async function check(dir, n, maps = '2,3,4', tricks = 'honest') {
    for (const [m, l] of await Promise.all(maps.split(',').map(async m => [+m, await Promise.all(tricks.split(',').flatMap(name => [...Array(+n)].map((_, k) =>
      run({ dir, m: +m, name, T: TR[name], side: k & 1 ? 'evil' : 'good', lv: +(E.LV || 3), seed: 700000 + 1000 * +(E.SEED || 1) + k, cap: +(E.CAP || 30) }))))]))) {
      const e = l.find(r => r.err); if (e) { console.log('ERROR', e.err); continue; }
      const mins = l.map(r => r.min).sort((a, b) => a - b), by = {}; for (const r of l) for (const k of ['way ' + r.plan, r.name]) (by[k] = by[k] || []).push(r);
      console.log(`map ${m + 1}: wins ${pc(l)}; as astronauts ${pc(l.filter(r => r.side === 'good'))}, as aliens ${pc(l.filter(r => r.side === 'evil'))}; undecided ${l.filter(r => r.win === .5).length}; half of them last ${mins[l.length >> 2].toFixed(1)} to ${mins[l.length * 3 >> 2].toFixed(1)} minutes\n   ` + Object.entries(by).map(([k, v]) => k + ' ' + pc(v)).join(', '));
    }
  }

  async function search(dir, mapS, mins, out, first) {
    const m = +mapS, CAP = +(E.CAP || 14), BIG = m === 4;
    // chance, repeatable
    let z = +(E.SEED || 1) * 7919 + 13; const R = () => { z = (z * 48271) % 2147483647; return z / 2147483647; };
    const pick = l => l[Math.floor(R() * l.length)], cl = (v, a, b) => Math.max(a, Math.min(b, v)), copy = x => JSON.parse(JSON.stringify(x));
    const src = fs.readFileSync(dir + '/DoAction_28.as', 'utf8'), list = n => { let i = src.indexOf('\n' + n + ' = [') + n.length + 4, d = 0, j = i; for (; ; j++) { if (src[j] === '[') d++; if (src[j] === ']' && !--d) break; } return eval(src.slice(i, j + 1)); };
    const PL = list('cbPlansX'), TA = list('cbTaste'), WAYS = E.WAYS ? E.WAYS.split(',').map(Number) : list('ccMaps')[m].ways;
    // what a plan may hold, and how many of each; more bases, more miners and fewer fighters on the big map
    const TY = (BIG ? ['BA'] : []).concat(['BB', 'BC', 'BD', 'BE', 'BF', 'BG', 'BH', 'UA', 'UC', 'UD', 'UE', 'UF', 'UG', 'BL', 'UP', 'UR', 'US']);
    const MAX = { BA: 3, UD: BIG ? 8 : 4, US: 2, BL: 2, UP: 2, UR: 3, UA: 5, UC: 5, UE: 5, UF: 5, UG: BIG ? 2 : 4 };
    // habits, see cbLv: from, to, whole numbers only
    const HABIT = {
      wave0: [2000, 12000, 1], waveGap: [300, 3000, 1], wave: [1500, 8000, 1], grow: [0, 4000, 1], raid: [0, 9000, 1], early: [0, 6000, 1], watch: [8, 20, 1], few: [400, 3000, 1],
      keep: [0, .3], odds: [.7, 2], back: [.2, .9], hold: [.3, 1.1], siege: [.8, 1.8], fear: [.7, 2], counter: [0, 2], dI: [10, 30, 1], dR: [4, 14, 1], dN: [.3, .8], dK: [.2, .8], wH: [4, 20, 1], wD: [4, 20, 1], wK: [2, 12, 1]
    };
    if (BIG) Object.assign(HABIT, { drop: [0, 12000, 1], dropGap: [1500, 6000, 1] });
    const BASE = Object.assign(eval('(' + src.slice(src.indexOf('cbLv = [')).match(/\{eco:9[^}]*\}/)[0] + ')'), { drop: 0, dropGap: 3000 });
    // "--" and "!!" once at most, a power plant first
    const fix = T => {
      let mark = 0, two = 0; T.plan = T.plan.filter(x => x === '--' ? !mark++ : x === '!!' ? !two++ : TY.includes(x.slice(0, 2)));
      if (T.plan[0] !== 'BB1') { T.plan = T.plan.filter(x => x !== 'BB1'); T.plan.unshift('BB1'); }
      // the big map: the landing strip is there from the start, but a lost one has to come back
      if (BIG && !T.plan.some(x => x.slice(0, 2) === 'BF')) T.plan.splice(T.plan.findIndex(x => x.slice(0, 2) === 'BE') + 1 || 3, 0, 'BF1');
      T.taste = T.taste || {}; T.P = T.P || {}; if (T.P.drop && T.P.drop < 2500) T.P.drop = 0; if (T.P.drop && !T.P.dropGap) T.P.dropGap = 3000; return T;
    };
    function plan(p) {
      const k = R(), early = R() < .6 ? Math.min(p.length - 1, 16) : p.length - 1, i = 1 + Math.floor(R() * early);
      if (k < .25) { const t = pick(TY); let n = 0; for (const x of p.slice(0, i)) if (x.slice(0, 2) === t) n = Math.max(n, +x.slice(2)); p.splice(i, 0, t + Math.min(MAX[t] || 20, n + 1 + Math.floor(R() * 2))); }
      else if (k < .42 && p.length > 9) p.splice(i, 1);
      else if (k < .75) { const [x] = p.splice(i, 1); p.splice(1 + Math.floor(R() * Math.min(p.length, i + 8)), 0, x); }
      else if (k < .82) { p = p.filter(x => x !== '--'); if (R() < .8) p.splice(3 + Math.floor(R() * 12), 0, '--'); }
      else if (k < .87) { p = p.filter(x => x !== '!!'); if (R() < .7) p.splice(3 + Math.floor(R() * 6), 0, '!!'); }
      else if (p[i][0] !== '-' && p[i][0] !== '!') p[i] = p[i].slice(0, 2) + cl(+p[i].slice(2) + (R() < .5 ? -1 : 1), 1, MAX[p[i].slice(0, 2)] || 12);
      return p;
    }
    function habit(U) { const q = pick(Object.keys(HABIT)), [a, b, whole] = HABIT[q], old = U.P[q] === undefined ? BASE[q] : U.P[q]; const v = R() < .3 ? a + R() * (b - a) : cl((old || a + .3 * (b - a)) * (.65 + R() * .7), a, b); U.P[q] = whole ? Math.round(v) : Math.round(v * 100) / 100; }
    function change(T) { const U = copy(T); let n = 1 + Math.floor(R() * 3); while (n--) { const k = R(); if (k < .5) U.plan = plan(U.plan); else if (k < .82) habit(U); else U.taste[pick(Object.keys(U.taste))] = Math.floor(R() * 16); } return fix(U); }
    function cross(A, B) { const T = copy(A); if (R() < .5) { const c = 1 + Math.floor(R() * Math.min(T.plan.length, B.plan.length)); T.plan = T.plan.slice(0, c).concat(B.plan.slice(c)); } if (R() < .4) T.taste = copy(B.taste); for (const k in B.P) if (R() < .4) T.P[k] = B.P[k]; return fix(T); }
    // opponents: Hard itself most of the time, then the tricks, then what an earlier search found
    const extra = E.OPP ? JSON.parse(fs.readFileSync(E.OPP)).map((x, i) => ['x' + i, x.T || x]) : [];
    const tricks = (E.TRICKS || 'turtle,boom,strikes,creep,reapers,pester,stormC,hunt').split(',').filter(k => TR[k]).map(k => [k, TR[k]]);
    const who = k => { const q = k % 8; if (q < (extra.length ? 4 : 6)) return ['honest', TR.honest]; if (extra.length && q < 7) return extra[Math.floor(k / 8 * 3 + q) % extra.length]; return tricks[Math.floor(k / 8) * 2 % tricks.length + (q & 1)] || tricks[0]; };
    const code = T => `ccMaps[${m}].fair=[95];cbPlansX[95]=${JSON.stringify(T.plan)};cbTaste[95]=${JSON.stringify(T.taste)};cbOwn[95]=${JSON.stringify(T.P)};cbHabits();`;
    // a win counts, a quick one a little more; a loss is better late
    const worth = r => { const e = .1 * (r.his - r.own) / (r.his + r.own + 1); return r.win === 1 ? 1 + .1 * (1 - Math.min(r.min, 20) / 20) + e : r.win === .5 ? .45 + 1.5 * e : .12 * Math.min(r.min, 20) / 20 + e; };
    const make = T => ({ T, s: 0, l: [] }), mean = I => I.s / I.l.length, sure = (I, k) => mean(I) - k / Math.sqrt(I.l.length);
    let told = 0, played = 0, made = 0, said = Date.now();
    async function test(I, n, shift = 0) {
      const js = []; for (let i = 0; i < n; i++) { const k = I.l.length + i, [name, T] = who(k); js.push({ dir, m, name, T, side: (k ^ (k >> 3)) & 1 ? 'evil' : 'good', lv: 3, seed: 100000 + 1000 * +(E.SEED || 1) + shift + k, cap: CAP, ch: code(I.T) }); }
      for (const r of await Promise.all(js.map(run))) { played++; if (r.err) { if (!told++) console.log('ERROR', r.err); I.s -= 1; r.win = 0; } else I.s += worth(r); I.l.push(r); }
      return I;
    }
    const show = I => `${pc(I.l)} (Hard ${pc(I.l.filter(r => r.name === 'honest'))}; as astronauts ${pc(I.l.filter(r => r.side === 'good'))}, aliens ${pc(I.l.filter(r => r.side === 'evil'))})`;
    const t0 = Date.now(), stop = t0 + mins * 60000;
    let P = await Promise.all((first ? JSON.parse(fs.readFileSync(first)).map(x => x.T || x) : WAYS.map(i => ({ plan: PL[i].slice(), taste: copy(TA[i]), P: {} }))).map(fix).map(T => test(make(T), 16)));
    for (const I of P) console.log('start', show(I), I.T.plan.slice(0, 14).join(' '));
    const choose = () => { let b = null; for (let i = 0; i < 3; i++) { const c = pick(P); if (!b || sure(c, .25) > sure(b, .25)) b = c; } return b.T; };
    const work = async () => {
      while (Date.now() < stop) {
        P.sort((a, b) => sure(b, .4) - sure(a, .4));
        const top = P.slice(0, 4).sort((a, b) => a.l.length - b.l.length)[0];
        if (top.l.length < 128 && R() < .4) { await test(top, 16); continue; }
        const I = await test(make(R() < .35 ? change(cross(choose(), choose())) : change(choose())), 8); made++;
        if (mean(I) < mean(P[P.length - 1]) - .12) continue;
        await test(I, 8);
        if (mean(I) < mean(P[P.length - 1]) - .04 && P.length >= 14) continue;
        P.push(I); P.sort((a, b) => sure(b, .4) - sure(a, .4)); P.length = Math.min(P.length, 14);
        if (Date.now() - said > 60000) { said = Date.now(); console.log(((said - t0) / 60000).toFixed(1) + ' min, tried ' + made + ', matches ' + played + ', best: ' + P.slice(0, 3).map(show).join(' / ')); }
      }
    };
    await Promise.all([work(), work(), work()]);
    console.log('tried', made, 'matches', played);
    const best = await Promise.all(P.slice(0, 5).map(async I => [I, await test(make(I.T), +(E.CHECK || 48), 500000)]));
    for (const [I, V] of best) console.log('best', show(I), '| fresh', show(V) + '\n  ', I.T.plan.join(' ') + '\n  ', JSON.stringify(I.T.taste).replace(/"/g, ''), JSON.stringify(I.T.P).replace(/"/g, ''));
    fs.writeFileSync(out, JSON.stringify(best.map(([I, V]) => ({ T: I.T, w: V.l.reduce((a, r) => a + r.win, 0) / V.l.length }))));
    console.log(((Date.now() - t0) / 60000).toFixed(1) + ' min');
  }
}
