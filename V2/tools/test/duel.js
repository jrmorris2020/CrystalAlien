// A whole online match between two real pages, through the lobby and a broker of our own:
//   node duel.js <phone's folder> <desktop's folder> [phone|desk][:kind] [phone|desk][:kind] [seconds]
// Kinds as in players.js: chromium, webkit, firefox or the path of a browser. Two clumsy players (orders.js) give the orders where the
// hands' orders come in. While it runs the screen is compared with the twin behind it, and at the end both twins with each other.
//   MAP=0..4  SEED=7  NET=relay,delay:100,jitter:40,loss:0.1  the line     SHOTS=/tmp/x  pictures, every EVERY=10 seconds
//   WAIT=2500 turns before the players attack    FAST=4  the clock runs so many times faster (the line does not)    LOOK=1  the camera goes
//   where shots are fired    QUIET=1  only the result    SOUNDS=1  which sounds there were, and how often
//   MASH=1  both screens are also tapped at random all the time, the build menu, the map and the buttons: nothing of that may reach the
//   twins other than by orders
const fs=require('fs'),mk=require('./broker'),open=require('./players'),[,,PACK,DESK,A='phone',B='phone',SECS='60']=process.argv,E=process.env,SH=E.SHOTS;
let bad=0;const say=(ok,...t)=>{if(!ok)bad++;console.log(ok?'ok  ':'BAD ',...t);return ok},wait=ms=>new Promise(r=>setTimeout(r,ms));
const BOT=fs.readFileSync(__dirname+'/orders.js','utf8').replace('module.exports=','window.orders=');
// what runs in the page: plays, watches the clock, and compares the level on the screen with the twin
const PAGE=function(seed,wait,fast,look,mash,desk){const P=Player,W=window.W={bad:[],frames:0,ms:0,most:0,turns:0,e:{},said:0,lines:[]},R=P.root;let bot=null,T=null;
 if(fast>1){P.rate*=fast;P.now=()=>performance.now()*fast}
 let r=seed*(desk?31:17)+5,held=false;const rnd=n=>{r=r*48271%2147483647;return r%n},cc=(...a)=>P.calls.cc&&P.calls.cc(...a);W.taps=0;
 const tap=()=>{if(R.ccScreen){R.ccClose();return}const [w,h]=P.size,a=rnd(12),side=rnd(3)===0,x=side?rnd(desk?146:190):rnd(w),y=rnd(h);W.taps++;if(a<5){P.pointer('move',x,y);P.pointer('down',x,y);held=true}else if(a<9){P.pointer('move',x,y);if(held)P.pointer('up',x,y);held=false}else if(a<11&&desk){if(a===9)cc('right');else{const k=[82,83,71,72,69,65,68,90,46,49,50,32,9][rnd(13)];cc('key',k,String.fromCharCode(k).toLowerCase())}}else if(!desk)cc('two',rnd(60)-30,rnd(60)-30,1+(rnd(21)-10)/100,x,y);else cc('wheel',rnd(5)-2)};
 const f=P.frame;P.frame=function(){const L=R.panel&&R.panel.game&&R.panel.game.level,X=P.roll;
  if(L&&X&&L.active){if(T!==X){T=X;bot=null}if(!bot)bot=orders({peek:g=>X.T.peek(g),get t(){return X.t}},X.me,seed+(X.me==='good'?0:500),{wait});if(!W.stop&&X.t!==W.at){W.at=X.t;for(const o of bot())L.ccQ.push(o)}}
  if(mash&&L&&X&&L.active&&W.frames%2===0)tap();
  const a=performance.now();f.call(P);const d=performance.now()-a;W.frames++;W.ms+=d;W.most=Math.max(W.most,d);
  if(L&&X&&L.ccS&&W.frames%23===0)check(L,X.T.L);
  if(look&&L&&X&&L.active&&W.frames%46===0&&L.weapons.length){const w=L.weapons[0];L.camera.focus={posX:w.targetX||w.posX,posY:w.targetY||w.posY}}};
 W.snd={};const hear=()=>{const x=R.panel&&R.panel.sfx;if(x&&!x.heard){x.heard=true;const p=x.play;x.play=function(n){W.snd[n]=(W.snd[n]||0)+1;return p.apply(this,arguments)}}};hear();
 const err=s=>{if(W.bad.length<12)W.bad.push('turn '+R.panel.game.level.count+': '+s)};
 function check(L,S){const side=L.parent.team;if(L.ccS!==S||L.count!==S.count)return err('counts '+L.count+' '+S.count);
  for(const k of ['units','buildings']){const s=S[k].filter(o=>o.active),d=L[k].filter(o=>o.active);if(s.length!==d.length)err(k+' '+d.length+' instead of '+s.length);
   for(const o of s){const m=L.ccAll[o.ccId];if(!m||!m.active){err(o.type+' '+o.ccId+' is missing');continue}if(m.type!==o.type||m.team!==o.team||m.health!==o.health||m.angle!==o.angle&&!(o.angle!==o.angle))err(o.type+' '+[m.type,m.team,m.health,m.angle]+' instead of '+[o.type,o.team,o.health,o.angle]);
    if(m.friend!==(o.team===side))err('friend '+o.type);if(!m.MC||m.MC.$gone)err(o.type+' has no clip');if(k==='buildings'&&(m.posX!==o.posX||m.posY!==o.posY||m.stats.topLeftX!==o.stats.topLeftX||m.stats.topLeftY!==o.stats.topLeftY))err(o.type+' stands at '+[m.posX,m.posY]+' instead of '+[o.posX,o.posY]);if(k==='units'&&(Math.abs(m.posX-(m.ccJx||0)-o.posX)>.01||Math.abs(m.posY-(m.ccJy||0)-o.posY)>.01))err(o.type+' stands at '+[m.posX,m.posY]+' instead of '+[o.posX,o.posY])}}
  const V=S.ccEye[side].seen,H=L.arena.shroud.tiles;let n=0,late=0;for(let x=0;x<=L.arena.cols+1;x++)for(let y=0;y<=L.arena.rows+1;y++){if(H[x]&&H[x][y]&&!(V[x]&&V[x][y]))n++;if(!(H[x]&&H[x][y])&&V[x]&&V[x][y])late++}W.late=Math.max(W.late||0,late);W.extra=n;
  if(L.ccTraps.length!==S.ccTraps.length)err('traps '+L.ccTraps.length+' '+S.ccTraps.length);
  const Y=S.ccYd[side],C=L.construction;if(!C.ccGo&&!C.buildingSite){const b=C.constructingBuilding?C.constructingBuilding.type:'',u=C.constructingUnit?C.constructingUnit.type:'';if(b!==Y.b||u!==Y.u)err('yard '+b+','+u+' instead of '+Y.b+','+Y.u);if(Y.b&&C.constructingBuilding.progress!==Y.bp)err('progress');if(C.qB.length!==Y.qb.length||C.qU.length!==Y.qu.length)err('queue')}}
 const fail=P.fail;P.fail=(w,e)=>{err(w+' '+(e&&e.stack||e));return fail(w,e)};
 const N=P.net,quick=N.fast;W.bytes=0;N.fast=function(o){W.bytes+=JSON.stringify(o).length;return quick.call(N,o)}};
(async()=>{const b=await mk(),H=await open({page:'/index.html',pack:PACK,desk:DESK}),T0=Date.now(),net=E.NET?'net='+E.NET:'';
 const start=async w=>{const [page,...k]=w.split(':'),p=await H.open(k.join(':')||'chromium',net,page==='desk');p.name=w;p.desk=page==='desk';await p.ev(u=>{Object.assign(Player.net.test,{brokers:[u],stun:[]})},b.url);
  if(!await p.until(()=>document.querySelector('#cover').className==='ready',60000))throw Error('the game did not load');await p.ev(()=>{document.querySelector('#cover').click()});
  if(!await p.until(()=>Player.root.ccMode==='splash',30000))throw Error('no title');await p.ev(s=>{(0,eval)(s)},BOT);await p.ev(PAGE,+E.SEED||7,+E.WAIT||2500,+E.FAST||1,+E.LOOK||0,+E.MASH||0,p.desk);
  p.show=(f,...a)=>p.ev((f,a)=>{(0,eval)('('+f+')')(Player.root,...a);Player.flush();Player.dirty=true},String(f),a);return p};
 const p=await start(A),q=await start(B);
 await p.show((r,m)=>{r.ccSkScreen('good');r.ccSk.map=m;r.ccSk.sup=true;r.ccOnScreen();r.ccOnHost()},+E.MAP||0);await p.until(()=>Player.net.state==='waiting');const code=await p.ev(()=>Player.net.code);
 await q.show(r=>{r.ccSkScreen('good');r.ccOnScreen();r.ccOnJoin()});await q.show((r,c)=>{r.ccOn.code=c;r.ccOnDial(false)},code);
 say(await p.until(()=>Player.net.state==='open'&&Player.root.ccOn.here)&&await q.until(()=>Player.net.state==='open'&&Player.root.ccOn.here&&Player.root.ccScreen==='onroom'),'both are in the room, over '+await p.ev(()=>Player.net.via));
 await p.show(r=>r.ccOnReady());await q.show(r=>r.ccOnReady());
 if(!say(await p.until(()=>Player.root.ccMode==='battle'&&!!Player.roll)&&await q.until(()=>Player.root.ccMode==='battle'&&!!Player.roll),'the match has begun',(Date.now()-T0)/1000|0,'s'))process.exitCode=1;
 const look=x=>x.ev(()=>{const X=Player.roll,L=Player.root.panel.game&&Player.root.panel.game.level,W=window.W;return {t:X&&X.t,known:X&&X.known,good:X&&X.good,end:X&&X.end,healed:X&&X.healed,stat:X&&X.stat,lead:X&&+X.lead.toFixed(2),active:L&&L.active,screen:Player.root.ccScreen,n:L?[L.units.filter(u=>u.active).length,L.buildings.filter(u=>u.active).length,Math.round(L.cash)]:0,W:{bad:W.bad,frames:W.frames,avg:+(W.ms/W.frames).toFixed(2),most:Math.round(W.most),late:W.late,extra:W.extra,bytes:W.bytes},notice:Player.root.ccOnN&&!Player.root.ccOnN.$gone&&Player.root.ccOnN.message,state:Player.net.state,rtt:Player.net.rtt}});
 const t1=Date.now(),every=(+E.EVERY||10)*1000;let n=0,at=Date.now(),a,c;
 while(Date.now()-t1<SECS*1000){await wait(500);if(Date.now()-at>every){at=Date.now();n++;if(SH){fs.mkdirSync(SH,{recursive:true});await p.shot(SH+'/'+String(n).padStart(2,'0')+'-a');await q.shot(SH+'/'+String(n).padStart(2,'0')+'-b')}
   a=await look(p);c=await look(q);if(!E.QUIET)console.log('    ',((Date.now()-t1)/1000|0)+' s',JSON.stringify(a),'\n      ',JSON.stringify(c));if(a.screen==='debrief'||c.screen==='debrief')break}}
 a=await look(p);c=await look(q);const s=(Date.now()-t1)/1000;
 for(const [x,k] of [[p,a],[q,c]]){say(!k.W.bad.length,x.name+': screen and twin agree',k.W.bad.join('\n       '));say(!(x.logs||[]).some(l=>/ERR|error/i.test(l)),x.name+': no errors',(x.logs||[]).filter(l=>/ERR|error/i.test(l)).slice(0,3).join('\n'))}
 say(a.good>0&&c.good>0&&!a.healed&&!c.healed,'the twins agree up to turn',a.good,c.good,'of',a.t,c.t,(a.t/s).toFixed(1)+' turns a second'+(E.FAST?' at '+E.FAST+' times the speed':''),JSON.stringify(a.stat),JSON.stringify(c.stat));
 console.log('     a frame takes',a.W.avg,c.W.avg,'ms, at most',a.W.most,c.W.most,' bytes a second',Math.round(a.W.bytes/s),Math.round(c.W.bytes/s),' screens',a.screen,c.screen);
 if(E.SOUNDS)for(const x of [p,q])console.log('    ',x.name,JSON.stringify(await x.ev(()=>Object.fromEntries(Object.entries(W.snd).sort((a,b)=>b[1]-a[1])))).replace(/"/g,''));
 if(E.KEEP){console.log('kept open');return}
 b.close();await H.close();console.log(bad?bad+' BAD':'all well');process.exit(bad?1:0)})().catch(e=>{console.log('BAD ',e.stack||e);process.exit(1)});
