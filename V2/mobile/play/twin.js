/* The twin: a match between two people, played without pictures. The game's own scripts run here a second time, in a world of
   their own, with nothing but the rules in it (ccTwo, src/twin.as). It is the same on both devices, turn for turn and bit for bit,
   and every turn can be taken back: the scripts are compiled so that each change first notes the old value (script.js), and
   what a turn has noted is put back from the end to the beginning. What the player sees only follows the twin (src/roll.as). */
(function(){
'use strict';
const P=window.Player,{G,H,num,text,tags}=P,own=Object.prototype.hasOwnProperty;

// ---- what a turn has changed ----
const GONE={},LEN={},ALL={};let S=null; // S: the notes of the turn that is being played, null outside of one
function put(o,k,v){const s=S,n=s.n++;s.o[n]=o;s.k[n]=k;s.v[n]=v}
function log(o,k,v){if(S===null||typeof o!=='object'&&typeof o!=='function')return;
 if(Array.isArray(o)){if(k==='length'){put(o,ALL,o.slice());return}if(v===undefined&&!own.call(o,k)){if(+k>=o.length&&Number.isInteger(+k))put(o,LEN,o.length);else put(o,k,GONE);return}}else if(v===undefined&&!own.call(o,k))v=GONE;
 put(o,k,v)}
function mut(o,k,a){if(o==null)return;const f=o[k];if(typeof f!=='function')return;
 if(S!==null&&Array.isArray(o)){const n=o.length;if(k==='push')put(o,LEN,n);else if(k==='pop'){if(n)put(o,n-1,o[n-1])}else put(o,ALL,o.slice())}return f.apply(o,a)}
function undo(s){const O=s.o,K=s.k,V=s.v;for(let i=s.n-1;i>=0;i--){const o=O[i],k=K[i],v=V[i];if(v===GONE)delete o[k];else if(k===LEN)o.length=v;else if(k===ALL){const n=v.length;o.length=n;for(let j=0;j<n;j++)if(j in v)o[j]=v[j];else delete o[j]}else o[k]=v}s.n=0}

// ---- sums that come out the same in every browser: sine and the like are left to the browser by the language, plain arithmetic is not ----
const PH=1.5707963267341256,PL=6.077100506506192e-11,IP=.6366197723675814;
const ks=(x,y)=>{const z=x*x,v=z*x,r=.00833333333332249+z*(-.0001984126982985795+z*(27557313707070068e-22+z*(-25050760253406863e-24+z*158969099521155e-24)));return x-(z*(.5*y-v*r)-y-v*-.16666666666666632)};
const kc=(x,y)=>{const z=x*x,r=z*(.0416666666666666+z*(-.001388888888887411+z*(2480158728947673e-20+z*(-27557314351390663e-23+z*(2087572321298175e-24+z*-11359647557788195e-27))))),h=.5*z,w=1-h;return w+(1-w-h+(z*r-x*y))};
function turn(x,q){if(!(x>-1e6&&x<1e6))return NaN;const n=Math.floor(x*IP+.5),a=x-n*PH,w=n*PL,b=a-w,y=a-b-w,k=(n+q)%4,m=k<0?k+4:k;return m===0?ks(b,y):m===1?kc(b,y):m===2?-ks(b,y):-kc(b,y)}
const AH=[.4636476090008061,.7853981633974483,.982793723247329,1.5707963267948966],AL=[22698777452961687e-33,3061616997868383e-32,13903311031230998e-33,6123233995736766e-32],AT=[.3333333333333293,-.19999999999876483,.14285714272503466,-.11111110405462356,.09090887133436507,-.0769187620504483,.06661073137387531,-.058335701337905735,.049768779946159324,-.036531572744216916,.016285820115365782];
function atan(x){const s=x<0;let a=s?-x:x,i=-1;if(a!==a)return a;if(a>1e19)return s?-AH[3]:AH[3];if(a>=.4375){if(a<1.1875){if(a<.6875){i=0;a=(2*a-1)/(2+a)}else{i=1;a=(a-1)/(a+1)}}else if(a<2.4375){i=2;a=(a-1.5)/(1+1.5*a)}else{i=3;a=-1/a}}
 const z=a*a,w=z*z,p=z*(AT[0]+w*(AT[2]+w*(AT[4]+w*(AT[6]+w*(AT[8]+w*AT[10]))))),q=w*(AT[1]+w*(AT[3]+w*(AT[5]+w*(AT[7]+w*AT[9]))));const r=i<0?a-a*(p+q):AH[i]-(a*(p+q)-AL[i]-a);return s?-r:r}
const PI=Math.PI,atan2=(y,x)=>{y=num(y);x=num(x);if(x!==x||y!==y)return NaN;if(x===0)return y===0?0:y>0?PI/2:-PI/2;const a=atan(Math.abs(y/x)),r=x>0?a:PI-(a-12246467991473532e-32);return y<0?-r:r};

// ---- a world for one match ----
let rs=1; // the dice for what does not matter to the match: which of three sounds, how an explosion lies. Set anew for every turn, so that a turn that is played again sounds the same
const dice=()=>{rs=rs*16807%2147483647;return rs/2147483647},nul=()=>{};
const sums={};for(const k of Object.getOwnPropertyNames(Math))sums[k]=Math[k];
Object.assign(sums,{sin:x=>turn(num(x),0),cos:x=>turn(num(x),1),tan:x=>turn(num(x),0)/turn(num(x),1),atan:x=>atan(num(x)),atan2,round:x=>{x=num(x);const f=Math.floor(x);return x-f>=.5?f+1:f},random:dice});
for(const k of ['asin','acos','exp','log','pow'])sums[k]=()=>{throw Error('Math.'+k+' in the twin')};
let parts=null;
// the frame that holds the classes: the one with the most script in it
function load(){if(parts)return parts;let f=[],best=[],most=0,n=0;const end=()=>{if(n>most){most=n;best=f}f=[];n=0};for(const [c,p,l] of tags(0,P.B.length))if(c===12){f.push([p,l]);n+=l}else if(c===1)end();end();return parts=best.map(([p,l])=>P.noted(p,l))}
P.twinLoad=load;
class Shared{constructor(){this.data={}}flush(){return true}clear(){this.data={}}}
class Twin{
 constructor(o){ // o: map, sup, seed
  this.o=o;this.t=0;this.at=0;this.ring=[];this.keep=o.keep||90;this.notes=[];this.ev=null;
  const R=this.R={stop:nul,play:nul,nextFrame:nul,prevFrame:nul,gotoAndStop:nul,gotoAndPlay:nul,$goto:nul},g=Object.assign(Object.create(null),G);
  Object.assign(g,{Math:sums,random:n=>h.rnd(n),getTimer:()=>0,setInterval:()=>0,clearInterval:nul,updateAfterEvent:nul,getURL:nul,getUrl:nul,fscommand:nul,ASnative:()=>nul,
   Key:{isDown:()=>false,addListener:nul,SHIFT:16,CONTROL:17,SPACE:32,ESCAPE:27,ENTER:13,LEFT:37,UP:38,RIGHT:39,DOWN:40},Mouse:{show:nul,hide:nul,addListener:nul,removeListener:nul},Stage:{width:P.size[0],height:P.size[1]},
   Sound:class{setVolume(){}getVolume(){return 0}stop(){}},Color:class{setTransform(){}setRGB(){}},XML:class{constructor(){this.childNodes=[]}load(){}parseXML(){}},LoadVars:undefined,SharedObject:{getLocal:()=>new Shared()},
   flash:{external:{ExternalInterface:{available:false,addCallback:nul,call:nul}}}});g._global=g;
  // names are looked up as in script.js, but in this world
  const path=(T,n)=>{let o=T;if(n[0]==='/'){o=R;n=n.slice(1)}for(const k of n.split(/[.:/]/)){if(!k)continue;if(o==null)return;o=k==='_root'||k==='_level0'?R:k==='..'?o._parent:k==='this'?o:o[k]!==undefined?o[k]:o===T?g[k]:undefined}return o};
  const find=(T,n)=>{n=text(n);if(/[.:/]/.test(n))return path(T,n);const v=T[n];return v!==undefined?v:g[n]};
  const set=(T,n,v)=>{n=text(n);const i=Math.max(n.lastIndexOf('.'),n.lastIndexOf(':')),o=i<0?T:path(T,n.slice(0,i)),k=n.slice(i+1);if(o!=null){log(o,k,o[k]);o[k]=v}};
  const h=Object.assign({},H,{G:g,root:R,find,path,put:set,log,mut,prop:nul,silence:nul,url:nul,time:()=>0,rnd:n=>{n=num(n)|0;return n>0?Math.floor(dice()*n):0},
   callf:(T,k,a)=>{const f=find(T,k);if(typeof f==='function')return f.apply(T,a)},callm:(o,k,a)=>{if(o==null)return;if(own.call(P.moves,k))return mut(o,k,a);const f=k===undefined||k===''?o:o[k];if(typeof f==='function')return f.apply(o,a)}});
  S=null;rs=1;for(const f of load())f(h)(R);
  R.dialogue=()=>'';R.ccNote=(...a)=>{if(this.ev)this.ev.push(a)};
  this.L=R.ccTwinNew(o.map,o.sup,o.seed)}
 // one turn. q: the orders for it, good's before evil's. What there is to see and hear is returned: [[kind, ...], ...]
 step(q){const t=this.t,s=this.ring[t%this.keep]||(this.ring[t%this.keep]={o:[],k:[],v:[],n:0,t:-1}),ev=this.ev=[];s.n=0;s.t=t;S=s;rs=1+(this.o.seed%99991*(t+17)*31+t)%2147483646;
  try{this.R.ccTwinTurn(this.L,q)}finally{S=null;this.ev=null}this.t=t+1;return ev}
 // back to the beginning of turn t; false when that is too long ago
 back(t){if(t<0||this.t-t>this.keep)return false;while(this.t>t){const s=this.ring[(this.t-1)%this.keep];if(!s||s.t!==this.t-1)return false;undo(s);s.t=-1;this.t--}return true}
 // asks the match something: f(world, level) may use any of the game's functions, and whatever they change in passing is put back
 peek(f){const was=S,s=ASK;s.n=0;S=s;try{return f(this.R,this.L)}finally{undo(s);S=was}}
 // a number that two devices compare: the same only if the matches are the same
 sum(){let a=0x811c9dc5|0,b=0x1b873593|0;F64[0]=0;const add=x=>{x=typeof x==='number'?x:x?1:0;F64[0]=x===x?x+0:1234.5;a=Math.imul(a^I32[0],16777619);b=Math.imul(b^I32[1],1540483477);a^=b>>>13;b=b+a|0};const L=this.L;
  for(const l of [L.units,L.buildings])for(const o of l){add(o.ccId);add(o.posX);add(o.posY);add(o.angle);add(o.health);add(o.count);add(o.cargo);add(o.weaponCharge)}
  add(L.weapons.length);add(L.cash);add(L.cashOppo);add(this.R.ccSeed);add(L.count);add(L.active);return (a^b)>>>0}
 get cost(){const s=this.ring[(this.t-1)%this.keep];return s?s.n:0}
}
const ASK={o:[],k:[],v:[],n:0},F64=new Float64Array(1),I32=new Int32Array(F64.buffer);
P.Twin=Twin;P.sums=sums;
})();
