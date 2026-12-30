/* The desktop's page around the game: size, loading, old saves, clock, pointer, mouse, keys, full screen, sound and sleep.
   The player itself (player.js, script.js, stage.js) is the phone's. What the game does with a click or a key stands in
   ../mobile/src/pc/control.as and hands.as. */
(function(){
'use strict';
const P=window.Player,$=s=>document.querySelector(s),cv=$('#game'),hand=$('#hand'),cover=$('#cover'),note=$('#note');
const cc=(...a)=>P.calls.cc&&P.calls.cc(...a),SAVE='cac:legocrystalien';
let W=712,H=400,left=0,top=0,scale=1,on=false,mode='',stall=0;

// ---- size: as large as the window allows, black bars beside it if its shape is another ----
function layout(){const w=innerWidth,h=innerHeight,d=Math.min(2,window.devicePixelRatio||1);scale=Math.min(w/W,h/H);const cw=Math.max(1,Math.round(W*scale*d)),ch=Math.max(1,Math.round(H*scale*d)),sw=cw/d,sh=ch/d;
 if(cv.width!==cw||cv.height!==ch){cv.width=cw;cv.height=ch}left=(w-sw)/2;top=(h-sh)/2;cv.style.cssText='width:'+sw+'px;height:'+sh+'px;left:'+left+'px;top:'+top+'px';P.C=cv.getContext('2d',{alpha:false});P.view=[cw/W,0,0,ch/H,0,0];P.dirty=true}
addEventListener('resize',()=>{layout();draw();follow()});

// ---- loading ----
async function load(name,show){const [url,size]=FILES[name],r=await fetch(url);if(!r.ok)throw Error(url+' '+r.status);if(!r.body||!r.body.getReader)return r.arrayBuffer();
 const g=r.body.getReader(),parts=[];let n=0;for(;;){const {done,value}=await g.read();if(done)break;parts.push(value);n+=value.length;show(Math.min(1,n/size))}const o=new Uint8Array(n);let p=0;for(const x of parts){o.set(x,p);p+=x.length}return o.buffer}
const bar=s=>f=>{$(s+' i').style.width=Math.round(f*100)+'%'};
const have={};let asking=false;
// 0: the original's pictures, 1: the upscaled ones, 2: 16-bit. The last two are files of their own, fetched when first switched on
P.host.ccArt=k=>{P.retro=k===2;P.dirty=true;return 1};
async function getSet(set,show){if(have[set]||asking)return;asking=true;try{const b=await load(set,show);P.more(set,b);have[set]=true;P.dirty=true}catch(e){P.fail('pictures: '+set,e);P.retro=false;const r=P.root;if(r&&r.CC){r.ccArtLost();P.flush()}P.want=false;P.dirty=true}asking=false}
const saved=()=>{try{return JSON.parse(localStorage.getItem(SAVE))||null}catch(e){return null}};
(async()=>{layout();try{take();const b=await load('game',bar('#cover'));P.boot(b);[W,H]=P.size;layout();const c=(saved()||{}).cc||{},set=c.px?'retro':c.hd?'fine':'';if(set)await getSet(set,bar('#cover'));cover.className='ready'}
 catch(e){P.fail('start',e);$('#cover .bar').style.display='none';note.textContent=navigator.onLine===false?'No connection. Try again when you are online.':'The game could not be loaded. Reload the page to try again.'}})();

// ---- the save of the version before this one, which ran in Ruffle at the same address: taken over once ----
function sol(s){ // Flash's own file: a head, then name after name with its value
 const b=Uint8Array.from(atob(s),c=>c.charCodeAt(0)),v=new DataView(b.buffer);let p=16;
 const word=()=>{p+=2;return v.getUint16(p-2)},long=()=>{p+=4;return v.getUint32(p-4)},str=n=>{p+=n;return new TextDecoder().decode(b.subarray(p-n,p))};
 const all=o=>{for(;;){const k=str(word());if(b[p]===9){p++;return o}o[k]=value()}};
 const value=()=>{const t=b[p++];if(t===0){p+=8;return v.getFloat64(p-8)}if(t===1)return !!b[p++];if(t===2)return str(word());if(t===3)return all({});if(t===5||t===6)return null;if(t===8){p+=4;return all([])}if(t===10){const a=[];for(let n=long();n>0;n--)a.push(value());return a}if(t===12)return str(long());throw Error('kind '+t+' in the old save')};
 if(b[1]!==0xBF||b[6]!==84||b[7]!==67)throw Error('not a save');str(word());if(long())throw Error('a newer kind of save');const d={};while(p<b.length){const k=str(word());d[k]=value();p++}return d}
function take(){try{if(localStorage.getItem('pc:old'))return;
  // Ruffle keeps it under the game's address; another copy of the site may have left one as well
  const own=location.hostname+location.pathname.replace(/[^/]*$/,'')+'game.swf/legocrystalien';let k=localStorage.getItem(own)?own:null;for(let i=0;!k&&i<localStorage.length;i++)if(/\/pc\/game\.swf\/legocrystalien$/.test(localStorage.key(i)))k=localStorage.key(i);
  if(k){const o=sol(localStorage.getItem(k)),n=saved();localStorage.setItem(SAVE,JSON.stringify(n&&n.cc&&o.cc?both(n,o):o))}localStorage.setItem('pc:old','1')}catch(e){P.fail('old save',e)}}
// there is a newer save already, the phone version's on this computer: its options stay, and what was reached in either of them counts
function both(n,o){const a=n.cc,b=o.cc,least=(x,y)=>Math.min(x,y),most=(x,y)=>Math.max(x,y),merge=(k,f)=>{const x=a[k]||(a[k]={}),y=b[k]||{};for(const i in y)x[i]=x[i]?f(x[i],y[i]):y[i]};
 merge('open',x=>x);merge('best',least);merge('medal',most);a.scores=(a.scores||[]).concat(b.scores||[]).sort((x,y)=>y.score-x.score).slice(0,15);
 if(b.sk){if(!a.sk)a.sk=b.sk;else{const r=a.sk.rec||(a.sk.rec={});for(const i in b.sk.rec||{})if(!r[i])r[i]=b.sk.rec[i]}}
 for(const i in o)if(i!=='cc')n[i]=typeof o[i]==='number'?Math.max(n[i]||0,o[i]):n[i]||o[i];return n}

// ---- clock ----
let last=0,acc=0;
function draw(){if(!on)return 0;dress();const m=P.draw();if(P.want){const set=P.want;$('#wait').style.display='flex';P.want=false;getSet(set,bar('#wait')).then(()=>{$('#wait').style.display='none'})}return m}
function loop(t){requestAnimationFrame(loop);if(P.paused){last=t;return}const d=Math.min(250,t-last);last=t;acc+=d;const step=1000/P.rate;let n=0;
 if(asking){acc=0;return}
 while(acc>=step){acc-=step;if(!stall&&n<2){P.frame();n++}}
 if(n)hot();
 // a picture that is still being unpacked holds the clock for a moment, so nothing is ever missing
 if(P.dirty||stall){const m=draw();stall=m?stall||t:0;if(stall&&t-stall>2500)stall=0}}
function begin(e){if(on||cover.className!=='ready')return;wake();cover.style.display='none';on=true;P.frame();P.root.gotoAndPlay(P.root._totalframes);P.flush();P.prepareSounds(6);last=performance.now();requestAnimationFrame(loop);if(e&&e.clientX)move(e)}
cover.addEventListener('click',begin);

// ---- sound starts with the first click; a window out of sight rests, and goes on where it was ----
function wake(){const a=P.audio();if(a&&a.state!=='running'&&a.resume)a.resume().catch(()=>{})}
function sleep(){if(!on||P.paused)return;P.paused=true;letGo();P.save();if(P.AC&&P.AC.suspend)P.AC.suspend().catch(()=>{})}
function back(){if(!on||!P.paused)return;P.paused=false;wake();P.dirty=true}
document.addEventListener('visibilitychange',()=>document.hidden?sleep():back());addEventListener('pagehide',()=>{if(on)P.save()});

// ---- the pointer: in a battle the game's own, on a small canvas that follows the mouse at once and not with the next picture ----
let x=0,y=0,px=0,py=0,shown=false;
function dress(){const p=P.root.panel,g=mode==='battle'&&p&&p.game&&p.game.level,c=g&&g.control?g.control.cursorMC:null;P.apart=c&&!c.$gone?c:null;const v=!!P.apart&&c._visible;if(v!==shown){shown=v;hand.style.display=v?'block':'none'}if(!v)return;
 const k=P.view[0],b=P.box(c,[k,0,0,k,0,0]);if(!b)return;const d=k/scale,x0=Math.floor(b[0])-2,y0=Math.floor(b[1])-2,w=Math.ceil(b[2])+2-x0,h=Math.ceil(b[3])+2-y0;
 if(hand.width!==w||hand.height!==h){hand.width=w;hand.height=h;hand.style.width=w/d+'px';hand.style.height=h/d+'px'}const C=hand.getContext('2d'),was=P.missing;C.setTransform(1,0,0,1,0,0);C.clearRect(0,0,w,h);P.missing=0;P.lone(C,c,[k,0,0,k,-x0,-y0]);if(P.missing)P.dirty=true;P.missing=was;px=x0/d;py=y0/d;follow()}
function follow(){if(shown)hand.style.transform='translate('+(left+Math.max(0,Math.min(W-6,x))*scale+px)+'px,'+(top+Math.max(0,Math.min(H-6,y))*scale+py)+'px)'}
let cur='';function hot(){const c=mode==='battle'?'none':P.hot()?'pointer':'default';if(c!==cur)document.body.style.cursor=cur=c}
P.host.ccMode=m=>{mode=m;hot()};

// ---- mouse: left picks, right gives orders, the middle button lets go, the wheel zooms or scrolls the icons ----
let held=false;
const at=e=>{x=(e.clientX-left)/scale;y=(e.clientY-top)/scale;P.key(16,e.shiftKey);P.key(17,e.ctrlKey||e.metaKey)};
function move(e){if(!on)return;at(e);if(held&&!(e.buttons&1))up();P.pointer('move',x,y);follow();hot()}
function up(){held=false;P.pointer('up',x,y);hot()}
function letGo(){if(held)up();P.keysUp();cc('out',0,0)}
addEventListener('mousedown',e=>{if(!on)return;e.preventDefault();window.focus();wake();at(e);P.pointer('move',x,y);follow();
 if(e.button===0){held=true;P.pointer('down',x,y)}else if(e.button===1)P.key(4,true);else if(e.button===2)cc('right')});
addEventListener('mousemove',move);
addEventListener('mouseup',e=>{if(!on)return;at(e);if(e.button===0&&held)up();else if(e.button===1)P.key(4,false)});
addEventListener('wheel',e=>{e.preventDefault();if(!on)return;at(e);P.pointer('move',x,y);
 // one notch is 100 or 120 points, or three lines; two fingers on a touchpad send many small steps, and pinching comes with Ctrl
 const n=-e.deltaY/(e.ctrlKey&&Math.abs(e.deltaY)<50?11:e.deltaMode===1?3:e.deltaMode===2?1:100);if(n)cc('wheel',Math.max(-3,Math.min(3,n)))},{passive:false});
for(const t of ['contextmenu','dragstart','selectstart','gesturestart','gesturechange','auxclick'])addEventListener(t,e=>e.preventDefault(),{passive:false});
// out of the window the map goes on scrolling that way for a moment; when another window takes over it stands still
const side=(at,size)=>at<3?-1:at>size-4?1:0;
document.addEventListener('mouseleave',e=>{if(on)cc('out',side(e.clientX,innerWidth),side(e.clientY,innerHeight))});
addEventListener('blur',()=>{if(on)letGo()});

// ---- keys: which one is down (P.key), one press of it for the game (cc), and for buttons that answer to a key (P.press) ----
const FIX={59:186,61:187,171:187,173:189}; // Firefox has numbers of its own for these
const code=e=>FIX[e.keyCode]||(e.keyCode&&e.keyCode!==229?e.keyCode:/^(Key|Digit)(.)$/.test(e.code)?RegExp.$2.charCodeAt(0):0);
addEventListener('keydown',e=>{const k=code(e);if(!on){if(k===13||k===32)begin();return}
 // the browser keeps its own: F keys, and what is pressed together with Ctrl, Alt or Cmd
 if(k>111&&k<124||k!==16&&k!==17&&(e.ctrlKey||e.altKey||e.metaKey))return;e.preventDefault();wake();if(e.repeat&&mode!=='splash')return;P.key(k,true);
 if(!cc('key',k,e.key.length===1?e.key:'')&&mode!=='battle'&&!e.repeat)P.press(k)});
addEventListener('keyup',e=>P.key(code(e),false));

// ---- full screen: the F key, the button in the options and the original's code word ----
const doc=document,full=()=>!!(doc.fullscreenElement||doc.webkitFullscreenElement);
P.host.full=want=>{if(want===undefined||want===full())return full();const r=doc.documentElement,p=want?(r.requestFullscreen||r.webkitRequestFullscreen||(()=>{})).call(r,{navigationUI:'hide'}):(doc.exitFullscreen||doc.webkitExitFullscreen||(()=>{})).call(doc);if(p&&p.catch)p.catch(()=>{});return want};
P.host.ccFull=()=>{P.host.full(!full())};
for(const t of ['fullscreenchange','webkitfullscreenchange'])doc.addEventListener(t,()=>{const f=full(),k=navigator.keyboard;
 // Escape belongs to the game there too, where the browser allows it: holding it down leaves full screen
 if(k&&k.lock){if(f)k.lock(['Escape']).catch(()=>{});else k.unlock()}cc('full',f)});
})();
