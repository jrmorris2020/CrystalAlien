// Two players over a bad line, in virtual time: play/roll.js with play/twin.js and the wires of fakenet.js.
//   node roll.js <game.bin of one> [<game.bin of the other>] [--maps 0,4] [--seeds 1] [--turns 6000] [--delay 60] [--jitter 30] [--loss 0.05] [--trouble]
const world=require('./world.js'),bot=require('./orders.js'),fake=require('./fakenet.js');
const arg=(k,d)=>{const i=process.argv.indexOf('--'+k);return i<0?d:process.argv[i+1]},has=k=>process.argv.includes('--'+k),bins=process.argv.slice(2).filter((a,i,l)=>!a.startsWith('--')&&!((l[i-1]||'').startsWith('--')&&l[i-1]!=='--trouble'));
const maps=arg('maps','0').split(',').map(Number),seeds=+arg('seeds',1),N=+arg('turns',6000),line={delay:+arg('delay',60),jitter:+arg('jitter',30),loss:+arg('loss',.05)};let bad=0;
for(const map of maps)for(let seed=1;seed<=seeds;seed++){
  const net=fake({...line,seed:seed+map*10,relay:70}),PA=world(bins[0]),PB=world(bins[1]||bins[0]),cfg={map,sup:true,seed:seed*7919};
  const mk=(P,side,end)=>{const r=new P.Roll({...cfg,side,fast:o=>end.fast(o),now:net.now,sparse:()=>end.via==='relay'});end.on('fast',o=>r.hear(o));r.L.cash=r.L.cashOppo=60000;return r};
  const a=mk(PA,'good',net.a),b=mk(PB,'evil',net.b),one=bot({get t(){return a.T.t},peek:f=>a.T.peek(f)},'good',seed*3+1),two=bot({get t(){return b.T.t},peek:f=>b.T.peek(f)},'evil',seed*5+2);
  let s=seed*77+map;const rnd=n=>{s=s*48271%2147483647;return s%n},TURN=1000/23;let ta=net.now(),tb=net.now()+rnd(700),ms=0,ticks=0,worst=0,seen={a:0,b:0},wait={a:0,b:0},fail='',gone=0,late=0;
  const step=(r,g,k)=>{for(const o of g())r.give(o);const t=performance.now();const q=r.tick();const d=performance.now()-t;ms+=d;ticks++;if(d>worst)worst=d;seen[k]+=q.e.length;if(q.s==='wait')wait[k]++;if(q.s==='apart')fail='apart';return q};
  let ra={},rb={};while(Math.min(a.t,b.t)<N&&!fail&&!(a.over&&b.over)){const t=Math.min(ta,tb);net.tick(Math.max(0,t-net.now()));if(ta<=tb){ra=step(a,one,'a');ta+=TURN*(.9+rnd(200)/1000)}else{rb=step(b,two,'b');tb+=TURN*(.9+rnd(200)/1000)}
    // a phone that is put away for a while, a way that dies, a slow device
    if(has('trouble')){const at=a.t;if(at>800&&!gone){gone=1;net.sleep(net.b,true);tb+=9000}else if(gone===1&&tb<=net.now()+TURN){gone=2;net.sleep(net.b,false)}else if(at>2000&&gone===2){gone=3;net.cut('direct')}else if(at>3000&&gone===3){gone=4;net.cut('')}else if(at>3500&&gone===4)tb+=TURN*.35}
    if(net.now()>N*200+60000){fail='too slow: '+a.t+' and '+b.t+' turns';break}}
  // let both hear the last orders, then compare with a match played straight through
  for(let i=0;i<200&&!fail;i++){net.tick(TURN);for(const r of [a,b]){r.back();r.compare();r.say()}}
  const sure=Math.min(a.sure,b.sure),C=new PA.Twin(cfg);C.L.cash=C.L.cashOppo=60000;const whole=(o,s)=>({u:[],g:0,x:0,y:0,n:'',q:false,...o,s,u:(o.u||[]).slice()});let okA=0;
  while(C.t<sure)C.step([...(a.q.good[C.t]||[]).map(o=>whole(o,'good')),...(b.q.evil[C.t]||[]).map(o=>whole(o,'evil'))]);
  if(!fail){for(const r of [a,b]){r.T.back(Math.max(sure,r.T.t-30));if(r.T.t<sure||!r.T.back(sure))fail='cannot compare at '+sure+' from '+r.T.t;else if(r.T.sum()!==C.sum())fail='not the match that was ordered, at turn '+sure}if(a.healed||b.healed)fail='healed '+a.healed+' '+b.healed}
  const st=net.stats();if(fail)bad++;console.log((fail?'FAIL ':'ok   ')+'map '+(map+1)+' seed '+seed+': '+a.t+' and '+b.t+' turns in '+(net.now()/1000).toFixed(0)+' s ('+(a.t/net.now()*1000).toFixed(1)+' a second), ends '+a.end+' '+b.end+', sums agreed up to '+a.good+' '+b.good+', deepest '+a.stat.deep+' '+b.stat.deep+', again '+a.stat.again+' '+b.stat.again+', skips '+a.stat.skips+' '+b.stat.skips+', extra '+a.stat.extra+' '+b.stat.extra+', stalls '+a.stat.stalls+' '+b.stat.stalls+', lead '+a.lead.toFixed(1)+' '+b.lead.toFixed(1)+', shown '+seen.a+' '+seen.b+', '+(ms/ticks).toFixed(2)+' ms a tick, worst '+worst.toFixed(0)+', bytes a second '+Math.round((st.a.letters)/net.now()*1000)+(fail?'\n   '+fail:''))}
console.log(bad?bad+' failed':'all the same');process.exit(bad?1:0);
