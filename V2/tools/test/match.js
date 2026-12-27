// whole matches in the browser player against the simulator
module.exports=async h=>{const {w,cc}=h;await w(2500);const {Sim}=require('./sim.js');const HK=require('fs').readFileSync(__dirname+'/../../mobile/src/hooks.as','utf8').match(/function ccHookSum[\s\S]*?\n}\n/)[0];
for(const [side,map,lv,lv2,seed,step,total] of (process.env.X||'good,0,2,2,777,500,9000;evil,1,2,1,778,500,9000').split(';').map(q=>q.split(',').map((v,i)=>i?+v:v))){
 await cc('sk',side,map,lv,lv2,seed);await h.until(s=>s.mode==='battle'&&+s.level===41+map);await cc('freeze',true);const start=await cc('sum');
 const s=new Sim({level:41+map,team:side,seed:3,dir:process.env.SIMDIR||'/tmp/sim',before:`ccNextSeed=${seed};ccSk.both=true;ccSk.map=${map};ccSk.lv=${lv};ccSk.lv2=${lv2}`});s.run(HK+';globalThis.HS=ccHookSum');const sum=()=>s.run('HS(game.level)');const c=+start.split(' ')[0];s.tick(c);let bad=sum()!==start;if(bad)console.log('start differs',start,'|',sum());
 let t=0,ms=[];while(t<total&&!bad){const r=await cc('ticks',step);t+=step;for(let q=0;q<step&&s.level.active;q++)s.tick(1);const [a,m]=r.split(' ms=');ms.push(+m/step);if(a!==sum()){bad=true;console.log('DIFFERENT after',t,'\n real',a,'\n sim ',sum())}if(!s.level.active)break}
 console.log(side,'map',map+1,'skills',lv,lv2,bad?'MISMATCH':'equal for '+(c+t)+' turns','| ms a turn:',ms.map(x=>x.toFixed(2)).join(' '))}}
