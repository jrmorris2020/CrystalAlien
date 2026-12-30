// Hands in an online match: node yard.js <phone's folder> <desktop's folder>. On both pages at once a player builds from the menu, puts
// the building down, makes soldiers, sends them, sells and repairs, only with the pointer. After each step it is looked up in the twin
// (did the order arrive, how many turns did it take) and on the screen (what does the player see and hear in the meantime).
//   NET=delay:100  the line    A=desk B=phone  which page plays the astronauts and the aliens    SHOTS=/tmp/x
const fs=require('fs'),mk=require('./broker'),open=require('./players'),[,,PACK,DESK]=process.argv,E=process.env,SH=E.SHOTS;if(SH)fs.mkdirSync(SH,{recursive:true});
let bad=0;const say=(ok,...t)=>{if(!ok)bad++;console.log(ok?'ok  ':'BAD ',...t);return ok},wait=ms=>new Promise(r=>setTimeout(r,ms));
const PAGE=()=>{const P=Player,R=P.root,g=()=>R.panel.game,L=()=>g().level,U=window.U={heard:[],
  // places on the stage
  icon(t){const o=L().construction.ccAct.find(o=>o.type===t);if(!o)return null;const p={x:30,y:17};o.MC.localToGlobal(p);return [p.x,p.y]},
  map(x,y){const p={x,y:y/2};L().arena.MC.localToGlobal(p);return [p.x,p.y]},look(x,y){L().camera.focus={posX:x,posY:y}},
  down(x,y){P.pointer('move',x,y);P.pointer('down',x,y)},move(x,y){P.pointer('move',x,y)},up(x,y){P.pointer('move',x,y);P.pointer('up',x,y)},
  me:()=>g().team,S:()=>P.roll.T.L,Y:()=>P.roll.T.L.ccYd[g().team],mine:(l,t)=>P.roll.T.L[l].filter(o=>o.active&&o.team===g().team&&(!t||o.type.startsWith(t))),
  // a free tile for a building, from the base outwards, in view
  spot(t){const Q=P.roll.T;return Q.peek((r,s)=>{const h=s.buildings.find(b=>b.stats.isHQ&&b.team===g().team);for(let d=2;d<9;d++)for(let i=-d;i<=d;i++)for(let j=-d;j<=d;j++){if(Math.max(Math.abs(i),Math.abs(j))!==d)continue;const x=h.tilePos.x+i,y=h.tilePos.y+j;if(r.ccCanPlace(s,g().team,t,x,y))return [x,y,(x-.5)*96,(y-.5)*96]}return null})}};
 const p=R.panel.sfx.play;R.panel.sfx.play=function(n){U.heard.push([L().ccN,n]);return p.apply(this,arguments)};
 window.E=[];const f=P.fail;P.fail=(w,e)=>{window.E.push(w+' '+(e&&e.stack||e));return f(w,e)}};
(async()=>{const b=await mk(),H=await open({page:'/index.html',pack:PACK,desk:DESK}),net=E.NET?'net='+E.NET:'';
 const start=async(desk,name)=>{const p=await H.open('chromium',net,desk);p.name=name;p.desk=desk;await p.ev(u=>{Object.assign(Player.net.test,{brokers:[u],stun:[]})},b.url);await p.until(()=>document.querySelector('#cover').className==='ready',60000);await p.ev(()=>{document.querySelector('#cover').click()});await p.until(()=>Player.root.ccMode==='splash',30000);
  p.show=(f,...a)=>p.ev((f,a)=>{(0,eval)('('+f+')')(Player.root,...a);Player.flush();Player.dirty=true},String(f),a);
  p.press=async(at,ms=120)=>{await p.ev(a=>U.down(...a),at);await wait(ms);await p.ev(a=>U.up(...a),at)};p.pic=async n=>{if(SH)await p.shot(SH+'/'+name+'-'+n)};
  // how many pictures until it is so in the twin
  p.takes=async(f,ms,...a)=>{const t=await p.ev(()=>Player.roll.t),ok=await p.until(f,ms||4000,...a);return ok?await p.ev(()=>Player.roll.t)-t:-1};return p};
 const p=await start(E.A==='desk','astronauts'),q=await start((E.B||'desk')==='desk','aliens');
 await p.show(r=>{r.ccSkScreen('good');r.ccSk.map=0;r.ccSk.sup=true;r.ccOnScreen();r.ccOnHost()});await p.until(()=>Player.net.state==='waiting');const code=await p.ev(()=>Player.net.code);
 await q.show(r=>{r.ccSkScreen('good');r.ccOnScreen();r.ccOnJoin()});await q.show((r,c)=>{r.ccOn.code=c;r.ccOnDial(false)},code);await p.until(()=>Player.root.ccOn.here);await q.until(()=>Player.root.ccScreen==='onroom');
 await p.show(r=>r.ccOnReady());await q.show(r=>r.ccOnReady());for(const x of [p,q]){await x.until(()=>Player.root.ccMode==='battle'&&!!Player.roll&&Player.roll.t>10);await x.ev(PAGE)}
 // everything else goes at its own pace, building is made quick on both sides in the same turn
 const n=40+await p.ev(()=>Player.roll.t);for(const x of [p,q])await x.ev(n=>{const X=Player.roll.T,f=X.R.ccTwinTurn;X.R.ccTwinTurn=function(L,q){if(L.count===n){const s=L.construction.shortcuts;for(const k in s)if(!s[k].superweapon)s[k].constructionTime=Math.min(s[k].constructionTime,46);L.cash=L.cashOppo=60000}return f.call(this,L,q)}},n);
 await wait(2500);
 const play=async x=>{const N=x.name+' ('+(x.desk?'desktop':'phone')+'):',me=await x.ev(()=>U.me()),T=t=>t+'_'+me,build=async(t,label)=>{
   let at=await x.ev(t=>U.icon(t),T(t));if(!at)return say(false,N,'no icon for '+T(t));await x.press(at);let k=await x.takes(t=>U.Y().b===t,4000,T(t));if(!say(k>=0,N,label+': in the works after '+k+' turns'))return false;
   await x.until(()=>U.Y().bDone,9000);await wait(300);const s=await x.ev(t=>{const s=U.spot(t);if(s)U.look(s[2],s[3]);return s},T(t));if(!s)return say(false,N,'no room');await wait(300);
   // the finished one is picked up: on the phone it is dragged from the menu, with the mouse it takes two clicks
   at=await x.ev(t=>U.icon(t),T(t));const to=await x.ev(s=>U.map(s[2],s[3]),s);
   if(x.desk){await x.press(at);await wait(150);say(await x.ev(()=>!!U&&!!Player.root.panel.game.level.construction.buildingSite),N,'in hand');await x.ev(a=>U.move(...a),to);await wait(300);await x.pic('hand-'+t);await x.press(to)}
   else{await x.ev(a=>U.down(...a),at);await wait(120);for(let i=1;i<=8;i++){await x.ev(a=>U.move(...a),[at[0]+(to[0]-at[0])*i/8,at[1]+(to[1]-at[1])*i/8]);await wait(30)}await wait(250);say(await x.ev(()=>!!Player.root.panel.game.level.construction.buildingSite),N,'in hand');await x.pic('hand-'+t);if(E.CHECK)console.log('    ',await x.ev(t=>{const X=Player.roll,D=Player.root.panel.game.level,R=Player.root,me=X.me,o=[];const c=D.construction.buildingSite;const a=[];for(let i=1;i<=D.arena.cols;i++)for(let j=1;j<=D.arena.rows;j++){const d=R.ccCanPlace(D,me,t,i,j),s=X.T.peek((r,L)=>r.ccCanPlace(L,me,t,i,j));if(!!d!==!!s)a.push([i,j,!!d,!!s])}
     const U1=R.cfUsed(D),f=v=>v===undefined?'-':v===true?'T':v===false?'F':typeof v==='object'?v.type+(v.active?'':'!'):String(v),row=(U,j)=>{let s='';for(let i=1;i<=8;i++)s+=f(U[i][j])+' ';return s};const r=[];for(let j=17;j<=24;j++)r.push(j+' D '+row(U1,j)+'   S '+X.T.peek((q,L)=>row(q.cfUsed(L),j)));
     return 'site '+JSON.stringify([c&&c.tilePos,c&&c.valid])+' differ '+JSON.stringify(a.slice(0,20))+'\n'+r.join('\n')},T(t)));await x.ev(a=>U.up(...a),to)}
   const gone=await x.ev(()=>{const c=Player.root.panel.game.level.construction;return !c.buildingSite});k=await x.takes(t=>U.mine('buildings',t).length>0,4000,T(t));say(k>=0&&gone,N,label+': stands after '+k+' turns');if(k<0)console.log('    ',await x.ev(([t,s])=>{const X=Player.roll,o=X.q[X.me].map((l,i)=>[i,l]).filter(a=>a&&a[1].some(o=>o.k==='place'));const l=o.length?o[o.length-1][1].find(o=>o.k==='place'):{};return JSON.stringify([X.t,o,'twin',X.T.peek((R,L)=>R.ccCanPlace(L,X.me,t,l.x,l.y)),'wanted',s,X.T.peek((R,L)=>R.ccCanPlace(L,X.me,t,s[0],s[1])),U.heard.slice(-6)])},[T(t),s]));const c=await x.ev(()=>{const c=Player.root.panel.game.level.construction;return [c.constructingBuilding&&c.constructingBuilding.type,U.Y().b]});say(!c[0]&&!c[1],N,'and is out of the menu',c.join());await x.pic('built-'+t);return true};
  await build('BB','power plant');await build('BC','barracks');
  let at=await x.ev(t=>U.icon(t),T('UA'));say(!!at,N,'soldiers can be made');if(at){await x.press(at);await wait(200);await x.press(at);await wait(200);await x.press(at);const k=await x.takes(()=>U.mine('units','UA').length>1,9000);say(k>=0,N,'and more than one comes, one after the other ('+k+' turns)')}
  // select one, send it: a tap on the phone, the right button on the desktop
  await wait(900);const pos=await x.ev(()=>{const u=U.mine('units','UA').pop();U.look(u.posX,u.posY);return [u.posX,u.posY]});await wait(200);await x.press(await x.ev(a=>U.map(a[0],a[1]-20),pos));await wait(250);
  const u=await x.ev(()=>{const l=Player.root.panel.game.level.control.selected;return l.length===1&&l[0].type.startsWith('UA')?l[0].ccId:0});say(u,N,'a soldier is selected');await x.pic('selected');
  const from=await x.ev(id=>{const u=U.S().ccAll[id];return u?[u.posX,u.posY]:[0,0]},u),go=await x.ev(a=>U.map(a[0]+150,a[1]+260),pos);if(x.desk)await x.ev(a=>{U.move(...a);Player.calls.cc('right')},go);else await x.press(go);const k=await x.takes((id,a)=>{const u=U.S().ccAll[id];return u&&Math.hypot(u.posX-a[0],u.posY-a[1])>30},4000,u,from);
  const h=await x.ev(()=>U.heard.filter(a=>/comply/.test(a[1])).length);say(k>=0&&h===1,N,'and has walked thirty points after '+k+' turns; he answered '+h+' time');
  // repair and sell
  const bb=await x.ev(()=>{const b=U.mine('buildings','BB')[0];U.look(b.posX,b.posY);return [b.ccId,b.posX,b.posY]});await wait(300);
  const cash=await x.ev(()=>Player.root.panel.game.level.cash);
  if(x.desk)await x.ev(()=>{Player.calls.cc('key',83,'s')});else{const m=await x.ev(()=>{const f=n=>{for(const c of n.$c||[]){if(c._name==='sell'&&c._visible)return c;const r=f(c);if(r)return r}},c=f(Player.root);if(!c)return null;const p={x:c._width/2,y:c._height/2};c.localToGlobal(p);return [p.x,p.y]});if(m)await x.press(m);else await x.press([146,14])}
  await wait(200);await x.pic('sell');await x.press(await x.ev(a=>U.map(a[1],a[2]),bb));const j=await x.takes(id=>!U.S().ccAll[id]||!U.S().ccAll[id].active,3000,bb[0]);say(j>=0,N,'the power plant is sold after '+j+' turns, $'+cash+' and then $'+await x.ev(()=>Player.root.panel.game.level.cash));
  say(!(await x.ev(()=>E)).length,N,'no errors',(await x.ev(()=>E))[0]||'');console.log('    ',N,'heard',await x.ev(()=>[...new Set(U.heard.map(a=>a[1]).filter(n=>!/cashup/.test(n)))].join(' ')))};
 await Promise.all([play(p),play(q)]);const a=await p.ev(()=>[Player.roll.good,Player.roll.t,Player.roll.healed]),c=await q.ev(()=>[Player.roll.good,Player.roll.t,Player.roll.healed]);say(a[0]>a[1]-80&&c[0]>c[1]-80&&!a[2]&&!c[2],'the twins agree',a.join(),c.join());
 await H.close();b.close();console.log(bad?bad+' BAD':'all well');process.exit(bad?1:0)})().catch(e=>{console.log('BAD ',e.stack||e);process.exit(1)});
