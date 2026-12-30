/* The page around the game: loading, size, fingers, sound, sleep and saving. */
(function(){
'use strict';
const P=window.Player,W=866,H=400,$=s=>document.querySelector(s),cv=$('#game'),cover=$('#cover'),note=$('#note');
const keep=(k,v)=>{try{if(v===undefined)return localStorage.getItem(k);v===null?localStorage.removeItem(k):localStorage.setItem(k,v)}catch(e){return null}};
// a page that went away in the middle of a game ran out of memory: from then on it draws with fewer dots
const crashed=keep('mobile:on')==='1';if(crashed)keep('mobile:light','1');keep('mobile:on',null);
const light=keep('mobile:light')==='1';
let left=0,top=0,scale=1,on=false,mode='',stall=0,upright=false;

function layout(){const w=innerWidth,h=innerHeight,d=Math.min(light?1.5:2,window.devicePixelRatio||1);scale=Math.min(w/W,h/H);const cw=Math.round(W*scale*d),ch=Math.round(H*scale*d);
 if(cv.width!==cw||cv.height!==ch){cv.width=cw;cv.height=ch}const sw=cw/d,sh=ch/d;left=(w-sw)/2;top=(h-sh)/2;cv.style.cssText='width:'+sw+'px;height:'+sh+'px;left:'+left+'px;top:'+top+'px';P.C=cv.getContext('2d',{alpha:false});P.view=[cw/W,0,0,ch/H,0,0];P.dirty=true;
 // held upright there is a sign to turn the phone; the game waits behind it
 const u=h>w&&w<=600;if(u&&!upright&&on&&P.calls.cc)P.calls.cc('pause');upright=u}
addEventListener('resize',()=>{layout();draw()});addEventListener('orientationchange',()=>setTimeout(()=>{layout();draw()},300));

// ---- loading ----
async function load(url,show,fresh){const r=await fetch(url,fresh?{cache:'reload'}:{});if(!r.ok)throw Error(url+' '+r.status);const all=+r.headers.get('x-size')||SIZE[url.split('?')[0]]||0;if(!r.body||!r.body.getReader)return r.arrayBuffer();
 const g=r.body.getReader(),parts=[];let n=0;for(;;){const {done,value}=await g.read();if(done)break;parts.push(value);n+=value.length;if(all)show(Math.min(1,n/all))}const o=new Uint8Array(n);let p=0;for(const x of parts){o.set(x,p);p+=x.length}return o.buffer}
const SIZE={'game.bin':/*GAME*/6554809,'fine.bin':/*FINE*/10110108,'retro.bin':/*RETRO*/0},bar=s=>f=>{$(s+' i').style.width=Math.round(f*100)+'%'};
let quiet=0;const say=t=>{const e=$('#say');e.textContent=t;e.style.display='block';clearTimeout(quiet);quiet=setTimeout(()=>{e.style.display='none'},7000)};
// ---- the three sets of pictures. Two of them load when they are first switched on, and the game waits for them ----
const NAME={fine:'upscaled',retro:'16-bit'},have={}; // have: 1 loaded, 2 on its way out
let asking=false,set='';
const wants=()=>{try{for(let i=0;i<localStorage.length;i++){const k=localStorage.key(i);if(k.startsWith('cac:')){const d=JSON.parse(localStorage.getItem(k));if(d&&d.cc&&(d.cc.px||d.cc.hd))return d.cc.px?'retro':'fine'}}}catch(e){}return ''};
// the game says which one it shows: 0 the original's, 1 the upscaled ones, 2 the 16-bit ones
P.host.ccArt=k=>{set=['','fine','retro'][k]||'';if(set&&have[set]!==1){P.recall(set);have[set]=0}P.dirty=true;clean()};
// only one of the two stays in memory
function clean(){const o=set==='fine'?'retro':'fine';if(!set||have[set]!==1||!have[o])return;have[o]=2;if(P.shed(o))have[o]=0;else setTimeout(clean,3000)}
async function getSet(s,show){if(have[s]===1||asking)return;asking=true;const url=s+'.bin?'+P.packs[s].id;
 try{try{P.more(s,await load(url,show))}catch(e){P.more(s,await load(url,show,true))}have[s]=1;clean()} // the second try goes past everything the phone has kept
 catch(e){P.fail('pictures: '+s,e);const r=P.root;if(r&&r.CC){r.ccArtLost();P.flush();say(/another version/.test(e)?'There is a new version of the game. Close it and open it again to get the '+NAME[s]+' pictures.':(navigator.onLine===false?'No connection: the ':'The ')+NAME[s]+' pictures could not be loaded, so you see the original ones.')}}
 P.want=false;P.dirty=true;asking=false}
(async()=>{layout();try{const b=await load('game.bin',bar('#bar'));P.boot(b);const w=wants();if(w)await getSet(w,bar('#bar'));
  // the pictures the first screens need, so that nothing pops up late
  layout();cover.className='ready';
  note.textContent=crashed?'The game stopped by itself last time. It now draws with less memory.':navigator.standalone||matchMedia('(display-mode: standalone)').matches?'':/iPhone|iPod/.test(navigator.userAgent)?'For full screen: Share, then Add to Home Screen':''}
 catch(e){P.fail('start',e);$('#bar').style.display='none';note.style.display='block';note.textContent=navigator.onLine===false?'No connection. Try again when you are online.':'The game could not be loaded here. The file for FlashArch works without a browser.'}})();

// ---- sound: iPhones only let it start with a tap, and mute it with the ringer unless something plays as media ----
let hum=null;
function wake(){const a=P.audio();if(a&&a.state!=='running'&&a.resume)a.resume().catch(()=>{});
 if(!hum){const n=16000,b=new Uint8Array(44+n),v=new DataView(b.buffer),t=(p,s)=>{for(let i=0;i<s.length;i++)b[p+i]=s.charCodeAt(i)};t(0,'RIFF');v.setUint32(4,36+n,true);t(8,'WAVEfmt ');v.setUint32(16,16,true);v.setUint16(20,1,true);v.setUint16(22,1,true);v.setUint32(24,8000,true);v.setUint32(28,8000,true);v.setUint16(32,1,true);v.setUint16(34,8,true);t(36,'data');v.setUint32(40,n,true);b.fill(128,44);
  hum=document.createElement('audio');hum.setAttribute('playsinline','');hum.loop=true;hum.src=URL.createObjectURL(new Blob([b],{type:'audio/wav'}))}
 if(hum.paused){const r=hum.play();if(r&&r.catch)r.catch(()=>{})}}

// ---- clock ----
let last=0,acc=0;
function draw(){if(!on)return;const m=P.draw();if(P.want&&!asking){const s=P.want;P.want=false;if(s===set){$('#wait').style.display='flex';getSet(s,bar('#bar2')).then(()=>{$('#wait').style.display='none'})}}return m}
function loop(t){requestAnimationFrame(loop);if(!on||P.paused){last=t;return}const d=Math.min(250,t-last);last=t;acc+=d;const step=1000/P.rate;let n=0;
 if(asking){acc=0;return}
 while(acc>=step){acc-=step;if(!stall&&n<2){P.frame();n++}}
 // a picture that is still being unpacked holds the clock for a moment, so nothing is ever missing
 if(P.dirty||stall){const m=draw();stall=m?stall||t:0;if(stall&&t-stall>2500)stall=0}}
function begin(){if(on||cover.className!=='ready')return;wake();cover.style.display='none';keep('mobile:on','1');on=true;P.frame();P.root.gotoAndPlay(P.root._totalframes);P.flush();P.prepareSounds(6);last=performance.now();requestAnimationFrame(loop);if(navigator.storage&&navigator.storage.persist)navigator.storage.persist().catch(()=>{});if(navigator.wakeLock)navigator.wakeLock.request('screen').catch(()=>{})}
cover.addEventListener('click',begin);

// ---- when the game is left and entered again ----
function sleep(){if(!on||P.paused)return;if(P.calls.cc)P.calls.cc('pause');P.draw();P.paused=true;P.save();keep('mobile:on',null);if(P.AC&&P.AC.suspend)P.AC.suspend().catch(()=>{});if(hum)hum.pause()}
function back(){if(!on||!P.paused)return;P.paused=false;keep('mobile:on','1');wake();P.dirty=true}
document.addEventListener('visibilitychange',()=>document.hidden?sleep():back());addEventListener('pagehide',sleep);addEventListener('pageshow',back);

// ---- fingers ----
P.host.ccMode=m=>{mode=m};
const cc=(...a)=>P.calls.cc&&P.calls.cc(...a),at=t=>({x:(t.clientX-left)/scale,y:(t.clientY-top)/scale});
let one=null,two=null,tied=false; // one: the finger that plays; two: a pair that moves the map; tied: wait until all are up
const pair=l=>{const a=at(l[0]),b=at(l[1]);return {x:(a.x+b.x)/2,y:(a.y+b.y)/2,d:Math.max(30,Math.hypot(a.x-b.x,a.y-b.y))}};
function letGo(){ // a second finger has come: the first one's tap or drag does not count
 P.root.ccS={m:'none'};P.drop();cc('cancel');P.dirty=true}
function touch(e){if(!on)return;e.preventDefault();if(upright&&e.type==='touchstart')return;const l=Array.from(e.touches),n=l.length,ch=Array.from(e.changedTouches);
 if(e.type==='touchstart'){if(n===1&&!tied){one=l[0].identifier;const p=at(l[0]);P.pointer('move',p.x,p.y);P.pointer('down',p.x,p.y)}
  else if(n===2&&mode==='battle'&&!two){if(one!==null)letGo();one=null;tied=true;const c=pair(l);two={s:c,c,moved:false,zoom:false}}else if(n>2){two=null}return}
 if(e.type==='touchmove'){if(two&&n>=2){two.n=pair(l);if(!two.wait){two.wait=true;requestAnimationFrame(pan)}}else if(one!==null)for(const t of ch)if(t.identifier===one){const p=at(t);P.pointer('move',p.x,p.y)}return}
 wake();if(one!==null)for(const t of ch)if(t.identifier===one){one=null;const p=at(t);if(e.type==='touchcancel')letGo();else{P.pointer('move',p.x,p.y);P.pointer('up',p.x,p.y);code(p)}}
 if(n<2)two=null;if(!n)tied=false}
function pan(){const g=two;if(!g)return;g.wait=false;const c=g.n;if(!g.moved){if(Math.hypot(c.x-g.s.x,c.y-g.s.y)<=6&&Math.abs(c.d-g.s.d)<=12)return;g.moved=true;g.c=c;return}
 if(!g.zoom&&Math.abs(c.d/g.s.d-1)>.12){g.zoom=true;g.c.d=c.d}let s=g.zoom?c.d/g.c.d:1;if(Math.abs(s-1)<.004)s=1;cc('two',c.x-g.c.x,c.y-g.c.y,s,c.x,c.y);g.c={x:c.x,y:c.y,d:s===1?g.c.d:c.d}}
for(const t of ['touchstart','touchmove','touchend','touchcancel'])document.addEventListener(t,touch,{passive:false});
for(const t of ['gesturestart','gesturechange','dblclick','contextmenu'])document.addEventListener(t,e=>e.preventDefault(),{passive:false});
// the box for an access code on the title: a phone needs a real text field for its keyboard
function code(p){if(mode!=='splash'||P.root.ccScreen||p.x<326||p.x>488||p.y<350||p.y>396)return;const s=prompt('Access code');if(s)cc('code',s.trim().toLowerCase())}
// a mouse works too, for trying it on a computer
if(!('ontouchstart'in window)||navigator.maxTouchPoints===0){let held=false;addEventListener('mousedown',e=>{if(!on||e.button)return;wake();held=true;const p=at(e);P.pointer('move',p.x,p.y);P.pointer('down',p.x,p.y)});addEventListener('mousemove',e=>{if(!on)return;const p=at(e);P.pointer('move',p.x,p.y)});addEventListener('mouseup',e=>{if(!on||!held)return;held=false;const p=at(e);P.pointer('up',p.x,p.y);code(p)});
 addEventListener('wheel',e=>{if(!on||mode!=='battle')return;e.preventDefault();const p=at(e);if(e.ctrlKey)cc('two',0,0,Math.exp(-e.deltaY/200),p.x,p.y);else cc('two',-e.deltaX,-e.deltaY,1,p.x,p.y)},{passive:false})}

if('serviceWorker'in navigator&&(location.protocol==='https:'||location.hostname==='localhost'))navigator.serviceWorker.register('sw.js',{updateViaCache:'none'}).catch(()=>{});
P.light=light;
})();
