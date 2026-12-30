// The twin of an online match (play/twin.js): is it the same after turns were taken back and played again as without that, and
// does the desktop's build play the same match as the phone's?
//   node twin.js <game.bin of the phone> [<game.bin of the desktop>] [--maps 0,1,2,3,4] [--seeds 2] [--turns 9000]
const world=require('./world.js'),bot=require('./orders.js');
const arg=(k,d)=>{const i=process.argv.indexOf('--'+k);return i<0?d:process.argv[i+1]},bins=process.argv.slice(2).filter((a,i,l)=>!a.startsWith('--')&&!(l[i-1]||'').startsWith('--'));
const maps=arg('maps','0,1,2,3,4').split(',').map(Number),seeds=+arg('seeds',2),N=+arg('turns',9000);
// everything that can be reached from the level, as a list of names and values. The order of an object's members does not count: a deleted one
// comes back at the end. Members are only ever deleted where nothing loops over them, or where they are numbers and so stay in order
function walk(T){const out=[],seen=new Map(),st=[[T.L,'L'],[T.R.ccSeed,'seed'],[T.R.ccSk,'ccSk']];while(st.length){const [o,p]=st.pop();if(o===null||typeof o!=='object'){if(typeof o!=='function')out.push(p+'='+(typeof o==='number'&&o!==o?'NaN':String(o)));continue}
  if(seen.has(o)){out.push(p+'->'+seen.get(o));continue}seen.set(o,seen.size);if(o===T.R)continue;const ks=Object.keys(o).sort();if(Array.isArray(o))out.push(p+'#'+o.length);for(const k of ks)st.push([o[k],p+'.'+k])}return out}
function diff(a,b){const n=Math.max(a.length,b.length),r=[];for(let i=0;i<n&&r.length<6;i++)if(a[i]!==b[i])r.push(a[i]+'  |  '+b[i]);return r}
const plain=x=>x.replace(/->\d+$/,'->'); // between two builds only the values count, not how often something was met before
let bad=0;const copy=q=>q.map(o=>({...o,u:o.u.slice()}));
for(const map of maps)for(let seed=1;seed<=seeds;seed++){
  const P=bins.map(b=>world(b)),W=P.map(p=>new p.Twin({map,sup:true,seed:seed*7919})),A=W[0],B=new P[0].Twin({map,sup:true,seed:seed*7919}),all=[...W,B];
  // money enough to build everything
  for(const T of all){T.L.cash=T.L.cashOppo=60000}
  const g=bot(A,'good',seed*3+1),e=bot(A,'evil',seed*5+2),log=[];let s=seed*991+map,back=0,again=0,ms=0,msU=0,worst=0;const rnd=n=>{s=s*48271%2147483647;return s%n},kinds={},types=new Set();
  let i=0,fail='';for(;i<N&&A.L.active&&!fail;i++){const q=[...g(),...e()];log.push(q);A.step(copy(q));for(let k=1;k<W.length;k++)W[k].step(copy(q));for(const u of A.L.units)types.add(u.type.slice(0,2));for(const u of A.L.buildings)types.add(u.type.slice(0,2));for(const o of q)kinds[o.k]=1;
    // B: usually without the other side's orders at first, as when they come late
    const late=rnd(3)>0;B.step(copy(late?q.filter(o=>o.s==='good'):q));
    if(rnd(6)===0||i===N-1||!A.L.active){const n=Math.min(B.t,1+rnd(rnd(8)===0?60:12)),to=B.t-n;let t=performance.now();const first=Math.max(0,to);
      // everything from the first turn that was played wrong
      let w=first;for(let j=B.known||0;j<B.t;j++)if(log[j].some(o=>o.s==='evil')){w=Math.min(w,j);break}
      if(!B.back(w)){fail='cannot go back to '+w+' from '+B.t;break}msU+=performance.now()-t;t=performance.now();while(B.t<=i){B.step(copy(log[B.t]));again++}const d=performance.now()-t;ms+=d;if(d>worst)worst=d;B.known=B.t;back++;
      if(A.sum()!==B.sum())fail='sums differ at turn '+i;if(!fail&&(i%7===0||i===N-1)){const d=diff(walk(A),walk(B));if(d.length)fail='states differ at turn '+i+'\n   '+d.join('\n   ')}}
    else if(B.known===undefined)B.known=0;
    for(let k=1;k<W.length;k++)if(i%50===0&&W[k].sum()!==A.sum())fail='build '+k+' differs at turn '+i}
  if(!fail)for(let k=1;k<W.length;k++){const u=new Set(walk(W[k]).map(plain)),d=walk(A).map(plain).filter(x=>!u.has(x)&&!/view(Width|Height)|\.(hud|control|camera|construction)\./.test(x)).slice(0,6);if(d.length)fail='build '+k+' ends differently\n   '+d.join('\n   ')}
  if(fail)bad++;console.log((fail?'FAIL ':'ok   ')+'map '+(map+1)+' seed '+seed+' turns '+i+(A.L.active?'':' won by '+(A.L.victory?'good':'evil'))+' taken back '+back+'x, '+again+' turns again, '+(ms/Math.max(1,again)).toFixed(3)+' ms a turn, undo '+(msU/Math.max(1,again)).toFixed(3)+', worst '+worst.toFixed(1)+' ms, kinds '+Object.keys(kinds).length+' types '+[...types].sort().join(' ')+(fail?'\n   '+fail:''))}
console.log(bad?bad+' failed':'all the same');process.exit(bad?1:0);
