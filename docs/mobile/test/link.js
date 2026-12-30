/* Online: between the connection (net.js), the screens (src/online.as) and the match (roll.js).
   P.net has one listener of each kind. Two parts of the game want to hear from it, so this file takes all three and hands on:
     messages whose k is in LOBBY   to the screens, as P.calls.cc('net','msg',o)
     every other message, and fast  to the match, which says P.link.on('msg',f), P.link.on('fast',f), and null to stop
     state                          to both: P.link.on('state',f), and P.calls.cc('net','state',state,detail)
   A message for the match that comes before the match listens is kept for it: the other player's game may start a moment earlier.
   The screens speak to the page through P.host.ccNet, at the end of this file. */
(function(){
'use strict';
const P=window.Player,N=P.net,LOBBY=['hello','set','ready','start','again','bye'],ears={},cc=(...a)=>P.calls.cc?P.calls.cc('net',...a):undefined;
let kept=[];
// a moment later, in the same order: some of this happens while the game is calling (ccNet), and called back from there it would start
// over with the click it is at
const soon=f=>{Promise.resolve().then(f).catch(e=>{P.fail('online',e)})};
N.on('state',(s,d)=>soon(()=>{if(s==='opening'||s==='joining')kept=[];stay();
 // the match's own copy of the scripts is made ready now, while nobody is playing: it takes a moment (twin.js)
 if(s==='open'&&P.twinLoad)setTimeout(P.twinLoad,400);
 if(ears.state)ears.state(s,d);cc('state',s,d)}));
// the lobby is silent during a match, so whatever is still kept when it speaks belongs to an older one
N.on('msg',o=>soon(()=>{if(o&&LOBBY.includes(o.k)){kept=[];cc('msg',o)}else{kept.push(o);pour()}}));
N.on('fast',o=>{if(ears.fast)ears.fast(o)});
function pour(){while(kept.length&&ears.msg)ears.msg(kept.shift())}
P.link={LOBBY,on(what,f){ears[what]=f;if(what==='msg'&&f)soon(pour)}};

// ---- a worse line, to try things out on a real phone: ?net=relay,delay:200,jitter:50,loss:0.1 ----
{const m=/[?&]net=([^&]*)/.exec(location.search);if(m)for(const x of decodeURIComponent(m[1]).split(',')){const [k,v]=x.split(':');if(['relay','delay','jitter','loss'].includes(k))N.test[k]=v===undefined?true:+v}}

// ---- the link that joins: the page's address with #123456 or ?join=123456 behind it. With #h123456 the page comes back to wait there ----
let wanted='';
const look=()=>{const m=/^#(h?\d{6})$/.exec(location.hash)||/[?&]join=(\d{6})(?:&|$)/.exec(location.search);if(!m)return false;wanted=m[1];try{history.replaceState(null,'',location.pathname)}catch(e){}return true};
// a friend may open it on the other kind of device. The page says in OTHER who is better off with the other version, and where that is
if(look()){const o=window.OTHER;if(o&&window.matchMedia&&matchMedia(o.on).matches)location.replace(o.at+'#'+wanted)}
addEventListener('hashchange',()=>{if(look())cc('want')});
// ---- the newest version of the page. A phone starts with what it has kept and fetches a new version meanwhile (sw.js): wait until that is
// there, or the page would come back as old as it was. What it was asked for comes along ----
const back=code=>{if(/^h?\d{6}$/.test(code))try{history.replaceState(null,'',location.pathname+'#'+code)}catch(e){}location.reload()};
async function renew(code){const s=navigator.serviceWorker;try{const r=s&&await s.getRegistration();if(r){await r.update();const w=r.installing||r.waiting;
  if(w)await new Promise(ok=>{const f=()=>{if(w.state==='activated'||w.state==='redundant')ok()};w.addEventListener('statechange',f);f();setTimeout(ok,120000)})}}catch(e){}back(code)}
P.link.fresh=()=>back(wanted);
const link=()=>location.origin+location.pathname+'#'+N.code,touch='ontouchstart'in window&&navigator.maxTouchPoints>0;
function share(){const u=link(),copy=()=>{const c=navigator.clipboard;return c&&c.writeText?c.writeText(u):Promise.reject()},show=()=>{window.prompt('Send this link to the other player',u)};
 if(touch&&navigator.share)navigator.share({url:u}).catch(e=>{if(!e||e.name!=='AbortError')copy().then(()=>cc('copied')).catch(show)});else copy().then(()=>cc('copied')).catch(show)}

// ---- typing the code on a computer ----
addEventListener('keydown',e=>{if(e.ctrlKey||e.altKey||e.metaKey)return;const k=/^\d$/.test(e.key)?e.key:e.key==='Backspace'||e.key==='Delete'?'del':e.key==='Enter'?'join':'';if(k&&cc('key',k))e.preventDefault()});

// ---- the screen stays on while somebody waits or plays, where the browser can do that. It forgets when the page is left ----
let lock=null;
function stay(){const want=N.state&&N.state!=='closed'&&!document.hidden,w=navigator.wakeLock;if(!w||!want||lock&&!lock.released)return;w.request('screen').then(l=>{lock=l}).catch(()=>{})}
document.addEventListener('visibilitychange',stay);

// ---- what the screens may ask for: flash.external.ExternalInterface.call("ccNet", what, ...) ----
const DO={can:()=>N.can()?1:0,rules:()=>P.rules||'',made:()=>P.made||0,host:c=>{N.host(c)},join:(c,patient)=>{N.join(c,!!patient)},close:()=>{N.close()},send:o=>N.send(o)?1:0,
 code:()=>N.code,rtt:()=>N.rtt,via:()=>N.via,wanted:()=>{const c=wanted;wanted='';return c},
 // 2: the phone's own sheet for sending things, 1: only copying
 share,canshare:()=>touch&&navigator.share?2:1,reload:c=>{renew(c)}};
P.host.ccNet=(what,...a)=>DO[what]?DO[what](...a):undefined;
})();
