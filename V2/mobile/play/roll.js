/* Rollback: keeps the twins (twin.js) of two players together over a line that takes its time.
   Nobody waits for the other's orders. A device plays on as if the other one had given none, and when some come late it takes the twin
   back to the turn they belong to and plays on from there in the same picture. An order of one's own takes effect two turns after it was
   given, which nobody notices because the screen answers at once, and by then it has often arrived over there.
   Nothing but orders goes over the line, with the turns they belong to; both devices put them through the same check. Every second both
   compare a sum of their twins. This file knows nothing of the screen: src/roll.as asks it once per picture what has happened. */
(function(){
'use strict';
const P=window.Player,RATE=23/1000, // turns a millisecond
 DELAY=2,   // so many turns after it was given an order is carried out
 AHEAD=23,  // so many turns a device plays without having heard of the other one's orders; then it waits
 CHECK=23,  // the sums are compared every so many turns
 KEEP=AHEAD+DELAY+8;

// ---- orders, as both sides accept them ----
const KINDS={move:'uxy',attack:'ug',use:'ug',home:'u',mine:'uxy',deploy:'g',sell:'g',repair:'g',main:'g',rally:'nxy',place:'nxy',strike:'xy',build:'nq',scrap:'n',unbuild:'n'},own=Object.prototype.hasOwnProperty;
const id=v=>Number.isInteger(v)&&v>0&&v<1e7,spot=v=>typeof v==='number'&&v===v&&Math.abs(v)<1e5;
function clean(o,names){if(!o||typeof o!=='object'||typeof o.k!=='string'||!own.call(KINDS,o.k))return null;const r={k:o.k};
 for(const f of KINDS[o.k])if(f==='u'){if(!Array.isArray(o.u))return null;r.u=o.u.filter(id).slice(0,200);if(!r.u.length)return null}
  else if(f==='g'){if(!id(o.g))return null;r.g=o.g}
  else if(f==='x'||f==='y'){if(!spot(o[f]))return null;r[f]=(o.k==='place'?Math.round(o[f]):Math.round(o[f]*20)/20)+0}
  else if(f==='n'){if(typeof o.n!=='string'||!(o.k==='rally'&&o.n==='*')&&!own.call(names,o.n))return null;r.n=o.n}
  else if(f==='q'&&o.q)r.q=1;
 return r}
// the scripts look at every field of an order, whatever its kind
const whole=(o,s)=>({k:o.k,s,u:o.u?o.u.slice():[],g:o.g||0,x:o.x||0,y:o.y||0,n:o.n||'',q:!!o.q});

class Roll{
 // o: map, sup, seed, side: what was agreed; fast(packet): sends what may get lost; now(): milliseconds
 constructor(o){this.o=o;this.me=o.side;this.you=o.side==='good'?'evil':'good';this.T=this.fresh();this.names=this.T.L.construction.shortcuts;
  this.t=0;            // the turn I am at
  this.q={good:[],evil:[]}; // orders by turn
  this.known=DELAY;    // the other one's orders for all turns before this one have come
  this.ack=DELAY;      // and mine have arrived there up to this one
  this.dirty=Infinity; // the first turn that was played without an order that belongs to it
  this.peer={t:0,at:o.now(),l:0,n:0};this.raw=this.lead=0;this.n=this.skipped=0;this.dry=0;
  this.sums=new Map();this.theirs=new Map();this.good=0;this.healed=0;this.heal=0;this.apart=false;
  this.end=-1;         // the turn the match ended in
  this.shown=[];this.out=[];this.jumps={};this.id=o.seed%1000003;this.stat={again:0,deep:0,packets:0,skips:0,extra:0,stalls:0}}
 fresh(){const o=this.o;return new P.Twin({map:o.map,sup:o.sup,seed:o.seed,keep:KEEP})}
 get L(){return this.T.L}
 // an order of the player at this device; false when it makes no sense
 give(o){const c=clean(o,this.names);if(!c||this.over)return false;const t=this.t+DELAY,l=this.q[this.me][t]||(this.q[this.me][t]=[]);if(l.length>=60)return false;l.push(c);return true}
 // everything up to here is final on both sides
 get sure(){return Math.min(this.known,this.T.t)}
 get over(){return this.end>=0&&this.end<this.sure}
 // ---- what comes from the other device ----
 hear(p){if(!p||typeof p!=='object'||p.m!==this.id||!Array.isArray(p.o))return;const {t,f,a,b}=p;if(![t,f,a,b].every(v=>Number.isInteger(v)&&v>=0&&v<1e7)||f>t+DELAY||t>this.t+3000)return;this.stat.packets++;
  if(a>this.ack&&a<=this.t+DELAY)this.ack=a;
  if(t>=this.peer.t){this.peer.t=t;this.peer.at=this.o.now();if(Number.isFinite(p.l))this.peer.l=p.l;this.peer.n++}
  if(Array.isArray(p.c)&&p.c.length===2&&p.c.every(Number.isInteger)&&p.c[0]>this.good)this.theirs.set(p.c[0],p.c[1]);
  if(f<=this.known||b>this.known)return;
  for(const e of p.o){if(!Array.isArray(e)||!Number.isInteger(e[0])||e[0]<this.known||e[0]>=f||!Array.isArray(e[1]))continue;const l=[];for(const o of e[1].slice(0,60)){const c=clean(o,this.names);if(c)l.push(c)}if(l.length){this.q[this.you][e[0]]=l;if(e[0]<this.dirty)this.dirty=e[0]}}
  this.known=f}
 // ---- and what goes there: all orders it has not confirmed, my turn, what I know, the newest sum that is final, how far ahead I seem to be ----
 say(){this.o.fast(this.word())}
 word(){const f=this.t+DELAY,Q=this.q[this.me],o=[];let to=f,n=0;for(let t=this.ack;t<f;t++)if(Q[t]){n+=JSON.stringify(Q[t]).length;if(n>3000&&o.length){to=t;break}o.push([t,Q[t]])}
  // the turns before f are closed: give() only adds to turn f and later ones
  const p={m:this.id,t:this.t,f:to,a:this.known,b:this.ack,o,l:Math.round(this.raw*100)/100},k=Math.floor(this.sure/CHECK)*CHECK;if(k&&this.sums.has(k)&&!this.heal)p.c=[k,this.sums.get(k)];return p}
 // only right after back(): what is known and what is played have to belong together
 compare(){const T=this.theirs;for(const [k,v] of T){if(k>this.sure||!this.sums.has(k)||this.heal)continue;T.delete(k);if(k<=this.good)continue;if(this.sums.get(k)===v){this.good=k;for(const s of [...this.sums.keys()])if(s<k)this.sums.delete(s);continue}
   // Not the same match any more. That must not happen; should some browser have made a slip, a twin played anew from the first turn is right again
   if(++this.healed>2){this.apart=true;return}P.fail('online',Error('the twins differ at turn '+k));this.heal=this.T.t;this.T=this.fresh();this.sums.clear();this.dirty=Infinity;this.end=-1;T.clear();return}}
 // ---- turns ----
 play(quiet){const T=this.T,t=T.t,g=this.q.good[t],e=this.q.evil[t],q=[];if(g)for(const o of g)q.push(whole(o,'good'));if(e)for(const o of e)q.push(whole(o,'evil'));const was=T.L.active,ev=T.step(q);if(was&&!T.L.active)this.end=t;if(!quiet)this.note(t,ev);if(T.t%CHECK===0)this.sums.set(T.t,T.sum())}
 // What is seen and heard is shown once. When a turn is played again, what comes out of it a second time is known by its name; what is new
 // is shown late, if it is not too late for that; and what should not have been cannot be taken back
 note(t,ev){for(const e of ev){const kind=e[0];if(kind==='say'&&e[1]!==this.me)continue;const key=kind==='shot'||kind==='noise'||kind==='gift'?kind+e[1]+(kind==='noise'?e[2].slice(0,-1):''):kind==='say'?kind+e[2]+e[3]:kind+Math.round(e[1]/50)+','+Math.round(e[2]/50);
   let old=null;for(const s of this.shown)if(!s.ok&&s.key===key&&Math.abs(s.t-t)<=8&&(!old||Math.abs(s.t-t)<Math.abs(old.t-t)))old=s;
   if(old){old.t=t;old.ok=true;continue}this.shown.push({key,t,ok:true});if(this.t-t<10)this.out.push(e)}}
 // What was played without an order that has come by now is taken back and played again. jumps: how far units stand from where they were shown
 back(){const w=this.dirty;this.dirty=Infinity;const T=this.T,n=T.t;if(w>=n)return;const was=new Map();for(const u of T.L.units)was.set(u.ccId,[u,u.posX,u.posY]);for(const s of this.shown)if(s.t>=w)s.ok=false;if(this.end>=w)this.end=-1;
  if(!T.back(w)){this.healed++;this.heal=n;this.T=this.fresh();this.sums.clear();this.end=-1;return}
  this.stat.deep=Math.max(this.stat.deep,n-w);while(T.t<n){this.play();this.stat.again++}
  for(const u of T.L.units){const o=was.get(u.ccId);if(!o||o[0]!==u||u.posX<0||o[1]<0)continue;const x=o[1]-u.posX,y=o[2]-u.posY;if((x||y)&&Math.abs(x)+Math.abs(y)<400)this.jumps[u.ccId]=[x,y]}}
 // Once per picture, 23 times a second. How many turns to play: one, or none now and then on the side that is ahead, or more on the side that is behind.
 // Each side measures how far it is ahead of what it hears; the way there and back is in both numbers, so half their difference is the truth
 tick(){const now=this.o.now(),p=this.peer;this.n++;this.out=[];this.jumps={};
  if(this.apart)return {n:0,e:this.out,s:'apart'};
  if(this.heal){const till=now+25;while(this.T.t<Math.min(this.heal,this.known)&&this.o.now()<till)this.play(true);if(this.T.t<Math.min(this.heal,this.known)){this.say();return {n:0,e:this.out,s:'heal'}}this.heal=0;this.dirty=Infinity;while(this.T.t<this.t)this.play(true)}
  this.back();this.compare();
  this.raw+=(this.t-(p.t+Math.min(1000,now-p.at)*RATE)-this.raw)*.15;const lead=(this.raw-p.l)/2;this.lead=lead;let n=1;const since=this.n-this.skipped;
  // a turn costs next to nothing beside a picture, so it is mostly the one behind who makes up for it: a slow phone does not slow the match down
  if(p.n>3){if(lead>.75){if(since>=(lead>9?2:lead>5?6:16)){n=0;this.stat.skips++;this.skipped=this.n}}else if(lead<-.75&&since>=(lead<-2.5?1:lead<-1.5?2:8)){n=lead<-6?Math.min(6,1+Math.ceil(-lead/4)):2;this.stat.extra++;this.skipped=this.n}}
  if(this.over)n=0;
  const till=now+30;let k=0;for(;k<n&&this.t-this.known<AHEAD-DELAY;k++){this.play();this.t++;if(k&&this.o.now()>till){k++;break}}
  const stuck=n>0&&!k&&!this.over;if(stuck){this.dry++;this.stat.stalls++}else if(k)this.dry=0;
  if(this.shown.length>40){const old=this.t-60;this.shown=this.shown.filter(s=>s.t>old)}
  // over the detour half as often, unless there is something to say
  if(!this.o.sparse||!this.o.sparse()||this.n%2||this.q[this.me][this.t+DELAY-1])this.say();
  return {n:k,e:this.out,s:this.over?'over':this.dry>28?'wait':''}}
}
P.Roll=Roll;P.cleanOrder=clean;P.now=()=>performance.now();

// ---- what the scripts ask for: flash.external.ExternalInterface.call("ccRoll", what, ...) ----
//   start {map, side, sup, seed}   give order: 1 when it will be carried out   tick: {n, e: what happened, s: '', wait, heal, over or why it
//   ended, L: the twin's level, j: units that jumped}   gave: I give up   stop
let R=null,why='',told=false;
const hear=o=>{if(!R||!o||o.m!==R.id)return;if(o.k==='gave')why=why||'beat';else if(o.k==='end')R.hear(o.p)};
const news=(s,d)=>{if(s==='closed'&&!why)why=d==='lost'?'lost':'left'};
// A page out of sight gets no pictures, but the match goes on in it as long as the browser lets it, with the clock of a worker because
// a page's own then runs once a second at best. A phone stops everything after a moment; the other side waits for it
let beat=null,then=0;
const ticker=f=>{let i=0,w=null,u='';const plain=()=>{if(!i)i=setInterval(f,40)};try{u=URL.createObjectURL(new Blob(['setInterval(()=>postMessage(0),40)'],{type:'text/javascript'}));w=new Worker(u);w.onmessage=f;w.onerror=plain}catch(e){plain()}return ()=>{clearInterval(i);if(w)w.terminate();if(u)URL.revokeObjectURL(u)}};
function dark(){const want=!!R&&document.hidden;if(want===!!beat)return;if(!want){beat();beat=null;return}then=performance.now();
 beat=ticker(()=>{if(!R||!P.paused)return;const now=performance.now(),step=1000/P.rate;let n=Math.min(40,Math.floor((now-then)/step));then=n<40?then+n*step:now;while(n-->0&&R)P.frame()})}
document.addEventListener('visibilitychange',dark);
const DO={
 start(c){DO.stop();why='';told=false;const N=P.net,K=P.link;try{R=new Roll({map:c.map,sup:!!c.sup,seed:c.seed,side:c.side,fast:o=>N.fast(o),now:()=>P.now(),sparse:()=>N.via==='relay'})}catch(e){P.fail('online',e);why='apart';return 0}
  K.on('fast',o=>{if(R)R.hear(o)});K.on('msg',hear);K.on('state',news);if(N.state==='closed')news('closed',N.detail);P.roll=R;dark();return 1},
 give:o=>R&&R.give(o)?1:0,
 tick(){if(!R)return {n:0,e:[],s:why||'lost',j:{}};let r;try{r=R.tick()}catch(e){P.fail('online',e);r={n:0,e:[],s:'apart'}}r.L=R.T.L;r.j=R.jumps;
  if(r.s==='over'){if(!told){told=true;P.net.send({k:'end',m:R.id,p:R.word()})}}else if(why)r.s=why;return r},
 gave(){if(R)P.net.send({k:'gave',m:R.id})},
 stop(){if(!R)return;R=P.roll=null;dark();const K=P.link;K.on('fast',null);K.on('msg',null);K.on('state',null)}};
P.host.ccRoll=(what,...a)=>DO[what]?DO[what](...a):undefined;
})();
