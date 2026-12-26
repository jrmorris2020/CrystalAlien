// One match: a simulated person with a way of playing (j.T, see tricks.js) against the computer.
// j: dir (rules made by ../gen.py), m (map 0 to 3), side, lv (the computer's skill, 1 to 3), seed, sup (superweapon), cap (minutes), ch (changes to the rules)
const fs=require('fs');const {Sim}=require('../sim.js');const BOT=require('./bot.js');
// the PC version knows no scouts, Reapers or drillers
exports.isPC=dir=>!fs.readFileSync(dir+'/DoAction_28.as','utf8').includes('function ccXPay');
exports.open=j=>new Sim({level:41+j.m,team:j.side,diff:1,seed:j.seed,dir:j.dir,before:`ccNextSeed=${j.seed*7717+101};ccSk.both=true;ccSk.map=${j.m};ccSk.sup=${j.sup!==false};ccSk.lv=${j.lv};ccSk.lv2=2;${j.ch||''}`});
exports.start=(s,j)=>s.run(BOT)(Object.assign({},j.T,{side:j.side}));
exports.play=j=>{const foe=j.side==='good'?'evil':'good',s=exports.open(j),L=s.level,D=exports.start(s,j),lost={good:0,evil:0},seen=new Map(),end=23*60*(j.cap||30);
 for(let t=0;t<end&&s.tick(23);t+=23){for(const l of [L.units,L.buildings])for(const u of l)if(u.active&&!u.stats.pickup)seen.set(u.ccId,u);
  for(const [id,u] of seen)if(!u.active){seen.delete(id);lost[u.team]+=u.stats.cost||0}if(!L.active)break}
 const hq=q=>L.buildings.some(x=>x.active&&x.type==='BA_'+q&&x.team===q);
 return {m:j.m,side:j.side,lv:j.lv,win:hq(j.side)&&!hq(foe)?1:hq(foe)&&!hq(j.side)?0:.5,min:L.count/1380,own:lost[j.side],his:lost[foe],taken:D.taken,drops:D.drops||0}};
// many matches on all processor cores: jobs in, results out in any order, each with its job's k
exports.many=(jobs,done)=>{const {fork}=require('child_process'),n=Math.max(1,require('os').cpus().length),R=[];let live=n;for(let q=0;q<n;q++){const w=fork(__filename,['w']);w.on('message',x=>{if(x!=='up')R.push(x);if(jobs.length)w.send(jobs.shift());else{w.send(null);if(!--live)done(R)}})}};
// the same for a search, which makes new jobs out of the results: pool().run(job) gives a promise
exports.pool=()=>{const {fork}=require('child_process'),W=[],wait=[],cb=new Map();let id=0;const feed=()=>{for(const w of W)if(w.free&&wait.length){w.free=false;w.send(wait.shift())}};
 for(let q=0;q<Math.max(1,require('os').cpus().length);q++){const w=fork(__filename,['w']);w.free=false;w.on('message',r=>{w.free=true;if(r!=='up'){const c=cb.get(r.id);cb.delete(r.id);c(r)}feed()});W.push(w)}
 return {run:j=>new Promise(ok=>{j.id=++id;cb.set(j.id,ok);wait.push(j);feed()}),end:()=>W.forEach(w=>w.send(null))}};
// code that gives the computer its own plan, taste and habits, and leaves the simulated person's as they are
exports.computer=(G,pc)=>`cbLvH={};for(var q in cbLv[2])cbLvH[q]=cbLv[2][q];(function(P){for(var k in P){cbLv[2][k]=P[k];if(!/^(wave0|early|raid|waveGap)$/.test(k))cbLv[3][k]=P[k]}})(${JSON.stringify(G.P||{})});`+(G.plan?`var _nb=cbBrainNew;cbBrainNew=function(L,s,l,f){var B=_nb(L,s,l,f);if(s===L.parent.oppo&&l>1)B.plan=95;return B};${pc?'cbPlans':'cbPlansX'}[95]=${JSON.stringify(G.plan)};${pc?'':`cbTaste[95]=${JSON.stringify(G.taste||{UF:10,UA:8,UE:6,UG:6,UR:9,UC:6,UP:7})};`}`:'');
if(process.argv[2]==='w'){process.on('message',j=>{if(!j)process.exit(0);let r;try{r=exports.play(j)}catch(e){r={err:e.stack.split('\n').slice(0,3).join(' ')}}r.k=j.k;r.id=j.id;process.send(r)});process.send('up')}
