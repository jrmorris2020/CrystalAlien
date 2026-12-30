// One half of an online match over the real internet, with the services the game really uses. One machine, or two with one half each:
//   node line.js <phone's folder> <desktop's folder> host|guest phone|desk[:kind] <code of six digits> [seconds]
// Kinds as in players.js. NET=relay: only the detour    SEED=7  WAIT=2500 as in duel.js    SHOTS=/tmp/x  pictures at the end
//   PATIENCE=240  seconds to wait for the other half
//   BROKER=ws://...  another broker and no STUN, to try this file itself without a network
// Says how soon the two met and over what, how long an answer takes on every way, and whether both twins stayed the same.
const fs=require('fs'),open=require('./players'),[,,PACK,DESK,ROLE='host',KIND='phone',CODE='000000',SECS='60']=process.argv,E=process.env,host=ROLE==='host',J=JSON.stringify;
let bad=0;const T0=Date.now(),say=(ok,...t)=>{if(!ok)bad++;console.log(ok?'ok  ':'BAD ',((Date.now()-T0)/1000).toFixed(1)+' s',...t);return ok},wait=ms=>new Promise(r=>setTimeout(r,ms));
const BOT=fs.readFileSync(__dirname+'/orders.js','utf8').replace('module.exports=','window.orders=');
const PAGE=function(seed,wait){const P=Player,W=window.W={bad:[],frames:0,ms:0,most:0,log:[],bytes:0},R=P.root,t0=performance.now();let bot=null,T=null;
 const f=P.frame;P.frame=function(){const L=R.panel&&R.panel.game&&R.panel.game.level,X=P.roll;if(L&&X&&L.active){if(T!==X){T=X;bot=null}if(!bot)bot=orders({peek:g=>X.T.peek(g),get t(){return X.t}},X.me,seed+(X.me==='good'?0:500),{wait});if(X.t!==W.at){W.at=X.t;for(const o of bot())L.ccQ.push(o)}}
  const a=performance.now();f.call(P);const d=performance.now()-a;W.frames++;W.ms+=d;W.most=Math.max(W.most,d)};
 const fail=P.fail;P.fail=(w,e)=>{W.bad.push(w+' '+(e&&e.stack||e));return fail(w,e)};
 // what comes up and goes down, with the time
 let old='';setInterval(()=>{const i=P.net.info(),s=[i.state,i.phase||'',...(i.brokers||[]),...(i.ways||[]).map(w=>(w.used?'*':'')+w.name+(w.url?' '+w.url.replace(/^wss:\/\/|:.*$/g,''):''))].join(' ');if(s!==old){old=s;W.log.push(((performance.now()-t0)/1000).toFixed(1)+' '+s)}},100)};
(async()=>{const H=await open({page:'/index.html',pack:PACK,desk:DESK}),[page,...k]=KIND.split(':'),p=await H.open(k.join(':')||'chromium',E.NET?'net='+E.NET:'',page==='desk');
 if(E.BROKER)await p.ev(u=>{Object.assign(Player.net.test,{brokers:[u],stun:[]})},E.BROKER);
 if(!await p.until(()=>document.querySelector('#cover').className==='ready',90000))throw Error('the game did not load');await p.ev(()=>{document.querySelector('#cover').click()});
 if(!await p.until(()=>Player.root.ccMode==='splash',30000))throw Error('no title');await p.ev(s=>{(0,eval)(s)},BOT);await p.ev(PAGE,+E.SEED||7,+E.WAIT||2500);
 const show=(f,...a)=>p.ev((f,a)=>{(0,eval)('('+f+')')(Player.root,...a);Player.flush();Player.dirty=true},String(f),a),log=async()=>console.log('     '+(await p.ev(()=>W.log.splice(0))).join('\n     '));
 console.log('     ',await p.ev(()=>navigator.userAgent),' rules',await p.ev(()=>Player.rules));
 if(host){await show((r,c)=>{const N=Player.net,h=N.host;N.host=()=>{N.host=h;h(c)};r.ccSkScreen('good');r.ccSk.sup=true;r.ccOnScreen();r.ccOnHost()},CODE);say(await p.until(()=>Player.net.state==='waiting',30000),'waits under',CODE)}
 else{await show(r=>{r.ccSkScreen('good');r.ccOnScreen();r.ccOnJoin()});await show((r,c)=>{r.ccOn.code=c;r.ccOnDial(true)},CODE)}
 // the other machine may be ready a good while later
 if(!say(await p.until(()=>Player.net.state==='open'&&Player.root.ccOn.here&&Player.root.ccScreen==="onroom",(+E.PATIENCE||240)*1000),'both are in the room')){await log();process.exit(1)}
 await wait(6000);await log();console.log('     ways:',J(await p.ev(()=>Player.net.info().ways)));await show(r=>r.ccOnReady());
 if(!say(await p.until(()=>Player.root.ccMode==='battle'&&!!Player.roll,60000),'the match has begun')){await log();process.exit(1)}
 const look=()=>p.ev(()=>{const X=Player.roll,N=Player.net;return {t:X&&X.t,good:X&&X.good,healed:X&&X.healed,stat:X&&X.stat,lead:X&&+X.lead.toFixed(2),screen:Player.root.ccScreen,state:N.state,via:N.via,rtt:N.rtt,ms:+(W.ms/W.frames).toFixed(2),most:Math.round(W.most)}});
 const t1=Date.now();let a,rtts=[];for(let at=0;Date.now()-t1<SECS*1000;){await wait(500);a=await look();if(a.rtt)rtts.push(a.rtt);if(a.screen==='debrief'||a.state==='closed')break;if(Date.now()-at>10000){at=Date.now();console.log('     ',((at-t1)/1000|0)+' s',J(a))}}
 a=await look();const s=(Date.now()-t1)/1000;rtts.sort((x,y)=>x-y);await log();
 say(a.good>0&&!a.healed,'the twins agree up to turn',a.good,'of',a.t,(a.t/s).toFixed(1)+' turns a second',J(a.stat));
 console.log('      an answer takes',rtts[rtts.length>>1],'ms, at best',rtts[0],', at worst',rtts[rtts.length-1],' over',a.via,' a frame takes',a.ms,'ms, at most',a.most,' ended as',a.screen||a.state);
 const e=await p.ev(()=>W.bad);say(!e.length,'no errors',e.slice(0,3).join('\n'));if(E.SHOTS){fs.mkdirSync(E.SHOTS,{recursive:true});await p.shot(E.SHOTS+'/'+ROLE)}
 // the other half may still be looking at its numbers
 await wait(3000);await H.close();console.log(bad?bad+' BAD':'all well');process.exit(bad?1:0)})().catch(e=>{console.log('BAD ',e.stack||e);process.exit(1)});
