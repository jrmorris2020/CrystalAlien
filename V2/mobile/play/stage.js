/* Stage: clips and their timelines, drawing, sound, and the built-in classes the scripts use. */
(function(){
'use strict';
const P=window.Player,{u16,s16,u32,str,Bits,tags,defs,pics,exportsBy,mul,inv,dom,num,text,canvas,fail,G,H,plain,now,blit}=P;
const BIAS=16384,ONE=[1,1,1,1,0,0,0,0],PLAIN=[1,0,0,1,0,0],tw=v=>Math.trunc(v*20)/20;

// ---- timelines, read when a clip is first used ----
function filters(r){const o=[];let n=r.b8();while(n--){const t=r.b8();if(t===0){const c=r.rgba(),x=r.fx(),y=r.fx(),a=r.fx(),d=r.fx(),s=r.b16()/256,f=r.b8();o.push({t:'glow',c,x,y,a,d,s,inner:!!(f&128),knock:!!(f&64),hide:!(f&32),q:f&31})}
  else if(t===1){const x=r.fx(),y=r.fx();o.push({t:'blur',x,y,q:r.b8()>>3})}
  else if(t===2){const c=r.rgba(),x=r.fx(),y=r.fx(),s=r.b16()/256,f=r.b8();o.push({t:'glow',c,x,y,a:0,d:0,s,inner:!!(f&128),knock:!!(f&64),hide:false,q:f&31})}
  else if(t===6){const m=[],v=new DataView(P.B.buffer,P.B.byteOffset);r.al();for(let i=0;i<20;i++,r.p+=4)m.push(v.getFloat32(r.p,true));o.push({t:'matrix',m})}else throw Error('filter '+t)}
 return o.filter(f=>f.t==='matrix'||f.q>0&&(f.t==='blur'?f.x>1||f.y>1:f.s>0))}
function placement(c,p){const B=P.B,o={k:'p',mv:false},f=B[p];let g=0,r;if(c===70){g=B[p+1];o.d=u16(p+2);r=new Bits(p+4)}else{o.d=u16(p+1);r=new Bits(p+3)}
 o.mv=!!(f&1);if(f&2)o.id=r.b16();if(f&4)o.m=r.mat();if(f&8)o.cx=r.cx(true);if(f&16)o.r=r.b16();if(f&32){r.al();const s=str(r.p);o.n=s[0];r.p=s[1]}if(f&64)o.cd=r.b16();
 if(g&1)o.f=filters(r);if(g&2)r.b8();if(g&4)r.b8();if(g&32)o.v=!!r.b8();if(g&64)r.rgba();
 if(f&128){r.al();let q=r.p+6;o.ev=[];for(;;){const e=u32(q);q+=4;if(!e)break;const l=u32(q);q+=4;o.ev.push({e,p:q,l});q+=l}}
 return o}
function soundTag(p){const B=P.B,o={k:'s',id:u16(p)},f=B[p+2];p+=3;o.stop=!!(f&32);o.once=!!(f&16);if(f&1){o.from=u32(p);p+=4}if(f&2){o.to=u32(p);p+=4}if(f&4){o.loops=u16(p);p+=2}if(f&8){let n=B[p++];o.env=[];while(n--){o.env.push([u32(p),(u16(p+4)+u16(p+6))/65536]);p+=8}}return o}
function timeline(d){if(d.tl)return d.tl;const F=[[]],L=Object.create(null);for(const [c,p,l] of tags(d.p,d.p+d.l)){const f=F[F.length-1];if(c===1)F.push([]);else if(c===26||c===70)f.push(placement(c,p));else if(c===28)f.push({k:'r',d:u16(p)});else if(c===5)f.push({k:'r',d:u16(p+2)});else if(c===12)f.push({k:'a',p,l});else if(c===15)f.push(soundTag(p));else if(c===43)L[str(p)[0]]=F.length;else if(c===4)fail('timeline','old placement')}
 if(F.length>d.n)F.length=Math.max(1,d.n);return d.tl={F,L,n:d.n}}

// ---- what is on the stage ----
let serial=0;
class Node{constructor(){this.$p=null;this.$n='';this.$d=0;this.$m=[1,0,0,1,0,0];this.$cx=null;this.$v=true;this.$cd=0;this.$f=null;this.$r=0;this.$id=0;this.$by=false;this.$own=false;this.$gone=false;this.$mask=null;this.$masks=null}
 $path(){return this.$p?this.$p.$path()+'.'+this.$n:'_level0'}
 $apply(p){if(this.$own)return;if(p.m){this.$m=p.m.slice();this.$srk=null}if(p.cx)this.$cx=p.cx;if(p.r!==undefined)this.$r=p.r;if(p.f)this.$f=p.f;if(p.v!==undefined)this.$v=p.v}
 $world(){let m=this.$m;for(let p=this.$p;p;p=p.$p)m=mul(p.$m,m);return m}
 $leave(){this.$gone=true;if(this.$cache){giveBack(this.$cache.c);this.$cache=null}if(this.$mask){this.$mask.$masks=null;this.$mask=null}if(this.$masks){this.$masks.$mask=null;this.$masks=null}}}
Node.prototype.$node=true;
class Shape extends Node{constructor(id){super();this.$id=id}}
class Morph extends Node{constructor(id){super();this.$id=id}}
class Words extends Node{constructor(id){super();this.$id=id}}
class Picture extends Node{constructor(b,smooth){super();this.$b=b;this.$sm=smooth}}
// what scripts can see and move
class Thing extends Node{
 get _x(){return this.$m[4]}set _x(v){v=num(v);if(v===v){this.$own=true;this.$m[4]=tw(v)}}
 get _y(){return this.$m[5]}set _y(v){v=num(v);if(v===v){this.$own=true;this.$m[5]=tw(v)}}
 $sr(){if(this.$srk)return this.$srk;const [a,b,c,d]=this.$m,r=Math.atan2(b,a);return this.$srk={x:Math.hypot(a,b),y:Math.hypot(c,d),r,k:Math.atan2(-c,d)-r}}
 $turn(){const s=this.$srk,m=this.$m,q=s.r+s.k;m[0]=Math.cos(s.r)*s.x;m[1]=Math.sin(s.r)*s.x;m[2]=-Math.sin(q)*s.y;m[3]=Math.cos(q)*s.y;this.$own=true}
 get _xscale(){return this.$sr().x*100}set _xscale(v){v=num(v);if(v===v){this.$sr().x=v/100;this.$turn()}}
 get _yscale(){return this.$sr().y*100}set _yscale(v){v=num(v);if(v===v){this.$sr().y=v/100;this.$turn()}}
 get _rotation(){return this.$sr().r*180/Math.PI}set _rotation(v){v=num(v);if(v===v){v%=360;if(v>180)v-=360;else if(v<-180)v+=360;this.$sr().r=v*Math.PI/180;this.$turn()}}
 get _alpha(){return this.$cx?this.$cx[3]*100:100}set _alpha(v){v=num(v);if(v===v){const c=(this.$cx||ONE).slice();c[3]=Math.trunc(v*2.56)/256;this.$cx=c;this.$own=true}}
 get _visible(){return this.$v}set _visible(v){v=num(v);if(v===v)this.$v=v!==0}
 get _width(){const b=box(this,this.$m);return b?tw(b[2]-b[0]):0}set _width(v){v=num(v);const b=box(this,PLAIN);if(v===v&&b&&b[2]>b[0]){this.$sr().x=v/(b[2]-b[0]);this.$turn()}}
 get _height(){const b=box(this,this.$m);return b?tw(b[3]-b[1]):0}set _height(v){v=num(v);const b=box(this,PLAIN);if(v===v&&b&&b[3]>b[1]){this.$sr().y=v/(b[3]-b[1]);this.$turn()}}
 get _parent(){return this.$p||undefined}get _name(){return this.$n}set _name(v){this.$n=text(v)}get _root(){return P.root}
 get _xmouse(){return tw(this.$at(P.mx,P.my)[0])}get _ymouse(){return tw(this.$at(P.mx,P.my)[1])}
 $at(x,y){const m=inv(this.$world())||PLAIN;return [m[0]*x+m[2]*y+m[4],m[1]*x+m[3]*y+m[5]]}
 get filters(){return this.$fo||[]}set filters(l){this.$fo=l;this.$own=true;this.$f=(Array.isArray(l)?l:[]).filter(f=>f&&f.$filter).map(f=>f.$filter()).filter(f=>f.q>0&&(f.t==='blur'?f.x>1||f.y>1:f.s>0))}
 get _target(){return '/'+this.$path().split('.').slice(1).join('/')}
 // scripts go on holding clips that are gone; nothing may happen to those any more
 swapDepths(t){const p=this.$p;if(!p||this.$gone)return;if(t&&t.$node){if(t.$p===p&&t!==this&&!t.$gone){const d=this.$d;this.$d=t.$d;t.$d=d;p.$c.sort((a,b)=>a.$d-b.$d)}return}
  const d=(num(t)|0)+BIAS;if(d===this.$d||num(t)!==num(t))return;const o=p.$c.find(c=>c.$d===d);if(o)o.$d=this.$d;p.$c.splice(p.$c.indexOf(this),1);this.$d=d;insert(p.$c,this);if(o){p.$c.splice(p.$c.indexOf(o),1);insert(p.$c,o)}this.$by=false}
 getDepth(){return this.$d-BIAS}
 localToGlobal(o){if(o==null)return;const m=this.$world(),x=num(o.x),y=num(o.y);o.x=tw(m[0]*x+m[2]*y+m[4]);o.y=tw(m[1]*x+m[3]*y+m[5])}
 globalToLocal(o){if(o==null)return;const q=this.$at(num(o.x),num(o.y));o.x=tw(q[0]);o.y=tw(q[1])}
}
const insert=(l,n)=>{let i=l.length;while(i>0&&l[i-1].$d>n.$d)i--;l.splice(i,0,n)};
class Clip extends Thing{constructor(d){super();this.$def=d;this.$c=[];this.$fr=0;this.$play=true;this.$began=false;this.$g=null;this.$ev=null}
 get _currentframe(){return this.$fr}get _totalframes(){return this.$def?this.$def.n:1}get _framesloaded(){return this.$def?this.$def.n:1}
 // children are plain members of their clip, so that scripts find them by name
 $add(n){n.$p=this;insert(this.$c,n);if(n.$n)this.$name(n)}
 $name(n){const o=this[n.$n];if(o===undefined||o&&o.$node&&o.$p===this&&o.$n===n.$n&&(o===n||o.$d>n.$d))if(!(n.$n in Clip.prototype))this[n.$n]=n}
 $drop(n){const i=this.$c.indexOf(n);if(i<0)return;this.$c.splice(i,1);end(n);if(n.$n&&this[n.$n]===n){delete this[n.$n];const o=this.$c.find(c=>c.$n===n.$n);if(o)this[n.$n]=o}}
 $child(d){for(const c of this.$c)if(c.$d===d)return c;return null}
 // one step along the timeline
 $step(){const n=this.$def?this.$def.n:1;if(this.$fr<n)this.$fr++;else if(n<=1){this.$play=false;return}else return this.$jump(1);this.$do(true,true)}
 $do(show,sound){if(!this.$def)return;const F=timeline(this.$def).F[this.$fr-1];if(!F)return;for(const t of F){if(t.k==='a')later(this,P.script(t.p,t.l));else if(t.k==='s'){if(sound)startSound(t,this)}else if(show){if(t.k==='p')this.$place(t);else{const c=this.$child(t.d);if(c)this.$drop(c)}}}}
 $place(t,frame){const c=this.$child(t.d);if(t.id===undefined){if(c)c.$apply(t);return}if(t.mv){if(c){const k=defs[t.id];if(k){if(c instanceof Shape&&isShape(k)||c instanceof Morph&&(k.c===46||k.c===84)||c instanceof Words&&(k.c===11||k.c===33))c.$id=t.id}c.$apply(t);c.$pf=frame||this.$fr;return}if(!frame)return}else if(c)return;
  const n=create(t.id);if(!n)return;n.$d=t.d;n.$by=true;n.$pf=frame||this.$fr;n.$apply(t);if(t.n)n.$n=t.n;if(t.cd)n.$cd=t.cd;if(t.ev&&n.$clip)n.$ev=t.ev;start(n,this);if(n.$clip)n.$run()}
 $jump(f){const from=this.$fr,back=f<=from,T=timeline(this.$def),last=Math.min(f,this.$def.n),cmds=new Map();let k=0;if(back)this.$fr=0;
  while(this.$fr<last){this.$fr++;for(const t of T.F[this.$fr-1]||[]){if(t.k==='p'){const o=cmds.get(t.d);if(o){const q=o.t,add=t.id!==undefined;o.t=Object.assign({},q,{d:t.d});for(const x of ['m','cx','r','f','v'])if(t[x]!==undefined)o.t[x]=t[x];if(add){o.t.id=t.id;o.t.mv=t.mv;o.f=this.$fr}}else cmds.set(t.d,{t,f:this.$fr,i:k++})}
    else if(t.k==='r'){cmds.delete(t.d);if(!back){const c=this.$child(t.d);if(c){const now=this.$fr;this.$fr=from;this.$drop(c);this.$fr=now}}}}}
  if(back)for(const c of this.$c.slice())if(!this.$stays(c,cmds.get(c.$d)))this.$drop(c);
  const L=[...cmds.values()].sort((a,b)=>a.i-b.i),go=q=>{const c=this.$child(q.t.d),t=q.t;if(c&&(back||t.id===undefined))c.$apply(t);else if(c||t.id!==undefined)this.$place(c?t:Object.assign({},t,{mv:false}),q.f)};
  for(const q of L)if(q.f<f)go(q);if(last===f)this.$do(false,f!==from);for(const q of L)if(q.f>=f)go(q)}
 $stays(c,q){if(c.$d>=BIAS&&!(c instanceof Morph))return true;if(!q)return false;if(!c.$by&&c.$d<BIAS)return false;const t=q.t,same=(a,b)=>a.every((v,i)=>v===b[i]);if(t.r!==undefined&&t.r!==c.$r)return false;if(c instanceof Clip)return true;if(t.id!==undefined&&t.id!==c.$id||t.cd!==undefined&&t.cd!==c.$cd)return false;
  return !(c instanceof Shape||c instanceof Morph||c instanceof Words)||(t.cx===undefined||c.$cx!==null&&same(t.cx,c.$cx))&&(t.m===undefined||same(t.m,c.$m))}
 $run(){if(this.$gone)return;const load=!this.$began;this.$began=true;if(this.$ev)for(const e of this.$ev)if(e.e&(load?1:2))later(this,P.script(e.p,e.l));if(!load&&typeof this.onEnterFrame==='function')later(this,T=>T.onEnterFrame&&T.onEnterFrame());if(this.$play)this.$step()}
 $goto(f,go){if(this.$gone)return;this.$play=!!go;f=Math.max(1,f);if(f!==this.$fr&&this.$def)this.$jump(f)}
 $where(v){if(typeof v==='number')return Number.isInteger(v)?v:-1;const s=text(v),L=this.$def?timeline(this.$def).L:{};if(/^\d+$/.test(s))return +s;if(L[s]!==undefined)return L[s];const l=s.toLowerCase();for(const k in L)if(k.toLowerCase()===l)return L[k];return -1}
 gotoAndStop(v){const f=this.$where(v);if(f>0)this.$goto(f,false)}gotoAndPlay(v){const f=this.$where(v);if(f>0)this.$goto(f,true)}
 play(){this.$play=true}stop(){this.$play=false}nextFrame(){if(this.$fr<this._totalframes)this.$goto(this.$fr+1,false)}prevFrame(){if(this.$fr>1)this.$goto(this.$fr-1,false)}
 attachMovie(id,name,depth,init){const d=(num(depth)|0)+BIAS,n=d<0?null:create(exportsBy[text(id)]);if(!n)return undefined;n.$n=text(name);return this.$put(n,d,init)}
 createEmptyMovieClip(name,depth){const n=new Clip(null);n.$n=text(name);n.$fr=1;return this.$put(n,(num(depth)|0)+BIAS)}
 $put(n,d,init){if(this.$gone)return undefined;const o=this.$child(d);if(o)this.$drop(o);n.$d=d;start(n,this);if(n.$clip)n.$run();if(init!=null&&typeof init==='object')for(const k of P.keys(init).reverse())n[k]=init[k];return n}
 removeMovieClip(){if(this.$p&&this.$d>=BIAS)this.$p.$drop(this)}
 getNextHighestDepth(){const l=this.$c[this.$c.length-1];return l&&l.$d>=BIAS?l.$d-BIAS+1:0}
 getInstanceAtDepth(d){const c=this.$child((num(d)|0)+BIAS);return c?c instanceof Thing?c:this:undefined}
 attachBitmap(b,depth,snap,smooth){if(!(b instanceof BitmapData)||this.$gone)return;const d=(num(depth)|0)+BIAS,o=this.$child(d);if(o)this.$drop(o);const n=new Picture(b,!!smooth);n.$d=d;this.$add(n)}
 setMask(m){if(this.$mask){this.$mask.$masks=null;this.$mask=null}if(m&&m.$node){if(m.$masks)m.$masks.$mask=null;m.$masks=this;this.$mask=m}}
 hitTest(x,y,exact){if(arguments.length>1){x=num(x);y=num(y);if(exact)return touches(this,x,y);const b=box(this,this.$world());return !!b&&x>=b[0]&&x<b[2]&&y>=b[1]&&y<b[3]}
  if(!x||!x.$node)return false;const a=box(this,this.$world()),b=box(x,x.$world());return !!a&&!!b&&a[0]<=b[2]&&b[0]<=a[2]&&a[1]<=b[3]&&b[1]<=a[3]}
 // drawing by script
 $pen(){return this.$g||(this.$g={o:[],b:null,x:0,y:0,f:null,l:null})}
 clear(){this.$g=null}
 beginFill(c,a){const g=this.$pen();this.endFill();c=num(c)|0;g.f={f:{t:'rgb',c:[c>>16&255,c>>8&255,c&255,Math.round((a===undefined?100:Math.max(0,Math.min(100,num(a))))*2.55)]},path:new Path2D(),v:++serial};g.f.path.moveTo(g.x,g.y);g.o.push(g.f)}
 beginBitmapFill(b,m,rep){const g=this.$pen();this.endFill();if(!(b instanceof BitmapData))return;g.f={f:{t:'bmp',b,m:m?m.$m():PLAIN,rep:rep===undefined||!!rep},path:new Path2D(),v:++serial};g.f.path.moveTo(g.x,g.y);g.o.push(g.f)}
 endFill(){if(this.$g&&this.$g.f){this.$g.f.path.closePath();this.$g.f=null}}
 lineStyle(w,c,a){const g=this.$pen();if(w===undefined){g.l=null;return}c=num(c)|0;g.l={s:{w:Math.max(0,num(w)),c:[c>>16&255,c>>8&255,c&255,Math.round((a===undefined?100:num(a))*2.55)],cap:0,join:0},path:new Path2D(),v:++serial};g.l.path.moveTo(g.x,g.y);g.o.push(g.l)}
 $grow(x,y){const g=this.$g,w=g.l?g.l.s.w/2:0;if(!g.b)g.b=[x-w,y-w,x+w,y+w];else{g.b[0]=Math.min(g.b[0],x-w);g.b[1]=Math.min(g.b[1],y-w);g.b[2]=Math.max(g.b[2],x+w);g.b[3]=Math.max(g.b[3],y+w)}g.v=++serial}
 moveTo(x,y){const g=this.$pen();g.x=num(x);g.y=num(y);if(g.f)g.f.path.moveTo(g.x,g.y);if(g.l)g.l.path.moveTo(g.x,g.y)}
 lineTo(x,y){const g=this.$pen();this.$grow(g.x,g.y);g.x=num(x);g.y=num(y);this.$grow(g.x,g.y);if(g.f)g.f.path.lineTo(g.x,g.y);if(g.l)g.l.path.lineTo(g.x,g.y)}
 curveTo(a,b,x,y){const g=this.$pen();this.$grow(g.x,g.y);g.x=num(x);g.y=num(y);this.$grow(num(a),num(b));this.$grow(g.x,g.y);if(g.f)g.f.path.quadraticCurveTo(num(a),num(b),g.x,g.y);if(g.l)g.l.path.quadraticCurveTo(num(a),num(b),g.x,g.y)}
}
Clip.prototype.$clip=true;
class Button extends Thing{constructor(d){super();this.$def=d;this.$c=[];this.$st=0;if(!d.bt){const B=P.B;d.bt=[];d.ba=[];const off=u16(d.p+3);let p=d.p+5;while(B[p]){const f=B[p],r=new Bits(p+5),o={st:f&15,id:u16(p+1),d:u16(p+3),m:r.mat()};o.cx=r.cx(true);if(f&16)o.f=filters(r);if(f&32)r.b8();r.al();p=r.p;d.bt.push(o)}
   if(off){p=d.p+3+off;for(;;){const n=u16(p),f=u16(p+2);d.ba.push({f,p:p+4,l:(n?p+n:d.p+d.l)-p-4});if(!n)break;p+=n}}}}
 $state(s){if(this.$st===s)return;this.$st=s;const want=this.$def.bt.filter(o=>o.st&s),keep=[];for(const c of this.$c)if(want.includes(c.$bt))keep.push(c);else end(c);this.$c=keep;for(const o of want)if(!keep.some(c=>c.$bt===o)){const n=create(o.id);if(!n)continue;n.$bt=o;n.$d=o.d;n.$apply(o);n.$p=this;insert(this.$c,n);if(n.$clip){start(n,this,true);n.$run()}}}
 $do(bit){for(const a of this.$def.ba)if(a.f&bit)later(this.$p,P.script(a.p,a.l))}
 $hit(x,y,m){for(const o of this.$def.bt)if(o.st&8){const n=create(o.id);if(n){n.$m=o.m;if(n.$clip)n.$do(true,false);if(touchesAt(n,x,y,mul(m,o.m)))return true}}return false}}
class Field extends Thing{constructor(d,id){super();this.$id=id;this.$def=d;this.$e=P.editDef(id);this.$t=this.$e.text;this.$col=this.$e.c;this.$lay=null;this.$sat=false}
 get text(){return this.$t}set text(v){this.$set(text(v))}get htmlText(){return this.$t}set htmlText(v){this.$set(plain(text(v)))}
 get textColor(){const c=this.$col;return c[0]<<16|c[1]<<8|c[2]}set textColor(v){v=num(v)|0;this.$col=[v>>16&255,v>>8&255,v&255,this.$col[3]]}
 get textWidth(){return this.$layout().w}get textHeight(){return this.$layout().h}
 $set(t){if(t!==this.$t){this.$t=t;this.$lay=null}}
 $layout(){return this.$lay||(this.$lay=P.layout(this.$e,this.$t))}
 // the field shows a variable of the clip around it
 $follow(){const v=this.$e.v;if(!v||!this.$p)return;let o=this.$p,n=v;const i=Math.max(v.lastIndexOf('.'),v.lastIndexOf(':'),v.lastIndexOf('/'));if(i>=0){o=H.path(o,v.slice(0,i));n=v.slice(i+1)}if(o==null)return;const x=o[n];if(x===undefined){if(!this.$sat&&this.$t)o[n]=this.$t}else this.$set(this.$e.html?plain(text(x)):text(x));this.$sat=true}}
const isShape=d=>d.c===2||d.c===22||d.c===32||d.c===83;
function create(id){const d=defs[id];if(!d)return null;if(d.c===39){const n=new Clip(d);n.$id=id;return n}if(isShape(d))return new Shape(id);if(d.c===37)return new Field(d,id);if(d.c===34){const n=new Button(d);n.$id=id;return n}if(d.c===46||d.c===84)return new Morph(id);if(d.c===11||d.c===33)return new Words(id);return null}
const all=[];let named=0; // every clip, oldest first
function start(n,p,inside){if(!inside){if(n instanceof Thing&&!n.$n)n.$n='instance'+ ++named;p.$add(n)}if(n.$clip)all.push(n);if(n instanceof Field)n.$follow();if(n instanceof Button)n.$state(1)}
function end(n){n.$leave();if(n.$c)for(const c of n.$c)end(c)}

// ---- the queue: scripts of a frame run after all clips have moved on ----
const queue=[];const later=(c,f)=>queue.push(c,f);
function flush(){for(let i=0;i<queue.length;i+=2){const c=queue[i],f=queue[i+1];if(c.$gone)continue;try{f(c)}catch(e){fail('script',e)}if(i>20000){fail('queue','does not end');break}}queue.length=0}
P.frame=()=>{for(let i=all.length-1;i>=0;i--){const c=all[i];if(!c.$gone)c.$run()}flush();let j=0;for(let i=0;i<all.length;i++)if(!all[i].$gone)all[j++]=all[i];all.length=j;P.dirty=true;rest();settle()};
P.flush=flush;P.clips=all;

// ---- sizes and touching ----
const grow=(b,x0,y0,x1,y1)=>b?(b[0]=Math.min(b[0],x0),b[1]=Math.min(b[1],y0),b[2]=Math.max(b[2],x1),b[3]=Math.max(b[3],y1),b):[x0,y0,x1,y1];
function rect(b,m,x0,y0,x1,y1){const a=m[0]*x0,c=m[0]*x1,d=m[2]*y0,e=m[2]*y1,f=m[1]*x0,g=m[1]*x1,h=m[3]*y0,i=m[3]*y1;return grow(b,Math.min(a,c)+Math.min(d,e)+m[4],Math.min(f,g)+Math.min(h,i)+m[5],Math.max(a,c)+Math.max(d,e)+m[4],Math.max(f,g)+Math.max(h,i)+m[5])}
function box(n,m,b=null){if(n instanceof Shape){const s=P.shape(n.$id).b;return s[1]>s[0]||s[3]>s[2]?rect(b,m,s[0],s[2],s[1],s[3]):b}if(n instanceof Morph){const s=P.morph(n.$id,n.$r).b;return rect(b,m,s[0],s[2],s[1],s[3])}if(n instanceof Field){const e=n.$e.b;return rect(b,m,e[0],e[2],e[1],e[3])}
 if(n instanceof Words){const w=P.staticText(n.$id).b;return rect(b,m,w[0],w[2],w[1],w[3])}if(n instanceof Picture)return rect(b,m,0,0,n.$b.width,n.$b.height);if(n.$g&&n.$g.b)b=rect(b,m,n.$g.b[0],n.$g.b[1],n.$g.b[2],n.$g.b[3]);for(const c of n.$c)b=box(c,mul(m,c.$m),b);return b}
const probe=canvas(1,1).getContext('2d');
const inLayer=(l,x,y)=>{if(l.rect)return x>=l.rect[0]&&x<l.rect[2]&&y>=l.rect[1]&&y<l.rect[3];if(l.f)return probe.isPointInPath(l.path,x,y,'evenodd');probe.lineWidth=Math.max(1,l.s.w);return probe.isPointInStroke(l.path,x,y)};
function touchesAt(n,x,y,m){const i=inv(m);if(!i)return false;const X=i[0]*x+i[2]*y+i[4],Y=i[1]*x+i[3]*y+i[5];
 if(n instanceof Shape||n instanceof Morph){const s=n instanceof Shape?P.shape(n.$id):P.morph(n.$id,n.$r);return X>=s.b[0]&&X<=s.b[1]&&Y>=s.b[2]&&Y<=s.b[3]&&s.o.some(l=>inLayer(l,X,Y))}
 if(n instanceof Field){const e=n.$e.b;return X>=e[0]&&X<e[1]&&Y>=e[2]&&Y<e[3]}if(n instanceof Words){const e=P.staticText(n.$id).b;return X>=e[0]&&X<e[1]&&Y>=e[2]&&Y<e[3]}if(n instanceof Picture)return X>=0&&Y>=0&&X<n.$b.width&&Y<n.$b.height;
 if(n.$g&&n.$g.o.some(l=>inLayer(l,X,Y)))return true;let cut=0;for(const c of n.$c){if(c.$d<=cut)continue;if(c.$cd){if(!touchesAt(c,x,y,mul(m,c.$m)))cut=c.$cd;continue}if(!c.$masks&&(!c.$mask||touches(c.$mask,x,y))&&touchesAt(c,x,y,mul(m,c.$m)))return true}return false}
const touches=(n,x,y)=>touchesAt(n,x,y,n.$world());

// ---- drawing ----
const join=(p,n)=>[p[0]*n[0],p[1]*n[1],p[2]*n[2],p[3]*n[3],n[4]*p[0]+p[4],n[5]*p[1]+p[5],n[6]*p[2]+p[6],n[7]*p[3]+p[7]];
const tinted=k=>k[0]!==1||k[1]!==1||k[2]!==1||k[4]||k[5]||k[6];
const cl=v=>v<0?0:v>255?255:v;
function css(c,k){const a=c[3]/255*k[3]+k[7]/255;return tinted(k)?'rgba('+Math.round(cl(c[0]*k[0]+k[4]))+','+Math.round(cl(c[1]*k[1]+k[5]))+','+Math.round(cl(c[2]*k[2]+k[6]))+','+a+')':'rgba('+c[0]+','+c[1]+','+c[2]+','+a+')'}
const setm=(C,m)=>C.setTransform(m[0],m[1],m[2],m[3],m[4],m[5]);
// The game changes colours in one way only: everything goes some way towards one colour. That colour over the picture does it.
function towards(k){const m=k[0],u=1-m,a=k[4],b=k[5],c=k[6];if(k[1]!==m||k[2]!==m||u<0||u>1||a<0||b<0||c<0)return null;if(u<.004)return a>254&&b>254&&c>254?'#fff':null;const hi=Math.max(a,b,c)/u;return hi>262?null:'rgba('+Math.min(255,Math.round(a/u))+','+Math.min(255,Math.round(b/u))+','+Math.min(255,Math.round(c/u))+','+u+')'}
// a picture in other colours, on a borrowed canvas
function dyed(w,h,k,draw){const c=lend(Math.ceil(w),Math.ceil(h)),x=c.getContext('2d'),t=towards(k);draw(x);if(t){x.globalCompositeOperation='source-atop';x.fillStyle=t;x.fillRect(0,0,c.width,c.height);return c}
 const d=x.getImageData(0,0,Math.ceil(w),Math.ceil(h)),q=d.data;for(let i=0;i<q.length;i+=4)if(q[i+3]){q[i]=q[i]*k[0]+k[4];q[i+1]=q[i+1]*k[1]+k[5];q[i+2]=q[i+2]*k[2]+k[6]}x.putImageData(d,0,0);return c}
function off(C,m,x0,y0,x1,y1){const b=rect(null,m,x0,y0,x1,y1);return b[2]<=0||b[3]<=0||b[0]>=C.canvas.width||b[1]>=C.canvas.height}
function gradientFill(C,f,k){if(f.t==='lin'){const g=C.createLinearGradient(-819.2,0,819.2,0);for(const [o,c] of f.st)g.addColorStop(Math.min(1,o),css(c,k));return g}
 // beyond its edge a round one may start over (2) or turn back (1)
 const n=f.spread?2:1,g=C.createRadialGradient(819.2*(f.fo||0),0,0,0,0,819.2*n);for(let i=0;i<n;i++){const back=i&&f.spread===1;for(const [o,c] of back?[...f.st].reverse():f.st)g.addColorStop(Math.min(1,(i+(back?1-o:o))/n),css(c,k))}return g}
// upright rectangles, and frames of upright lines, end on whole dots of the screen: two side by side leave no line between them
function whole(m,x0,y0,x1,y1){const a=Math.round(m[0]*x0+m[4]),b=Math.round(m[3]*y0+m[5]),c=Math.round(m[0]*x1+m[4]),d=Math.round(m[3]*y1+m[5]);return [Math.min(a,c),Math.min(b,d),Math.abs(c-a)||1,Math.abs(d-b)||1]}
// a picture inside an outline, side by side as often as it takes. Large upright ones, like the ground, end on whole dots of the screen
// too: otherwise Safari lets the black behind them show as a thin line where two meet
function tiled(C,path,m,M,w,h,rep,smooth,k,one){C.save();setm(C,m);C.clip(path,'evenodd');const up=rep&&!M[1]&&!M[2]&&M[0]*w>=64&&M[3]*h>=64;if(up)C.setTransform(1,0,0,1,0,0);else setm(C,M);C.imageSmoothingEnabled=smooth;C.globalAlpha=Math.max(0,Math.min(1,k[3]+k[7]/255));
 if(!rep)one(0,0,w,h);else{const i=inv(M);if(i){const b=rect(null,i,0,0,C.canvas.width,C.canvas.height),x1=Math.ceil(b[2]/w),y1=Math.ceil(b[3]/h);for(let y=Math.floor(b[1]/h);y<y1;y++)for(let x=Math.floor(b[0]/w);x<x1;x++)if(!off(C,M,x*w,y*h,x*w+w,y*h+h))one(...(up?whole(M,x*w,y*h,x*w+w,y*h+h):[x*w,y*h,w,h]))}}C.restore()}
function layer(C,l,m,k){
 if(l.s){const s=l.s,sc=Math.sqrt(Math.abs(m[0]*m[3]-m[1]*m[2]))||1;setm(C,m);C.lineWidth=Math.max(s.w,1/sc);C.lineCap=s.cap===1?'butt':s.cap===2?'square':'round';C.lineJoin=s.join===1?'bevel':s.join===2?'miter':'round';if(s.lim)C.miterLimit=s.lim;C.strokeStyle=s.c?css(s.c,k):s.f.t==='rgb'?css(s.f.c,k):s.f.st?css(s.f.st[0][1],k):'#000';C.stroke(l.path);return}
 const f=l.f;if(f.t==='rgb'){C.fillStyle=css(f.c,k);if(l.rect&&!m[1]&&!m[2]){const q=l.rect;C.setTransform(1,0,0,1,0,0);C.fillRect(...whole(m,q[0],q[1],q[2],q[3]))}
  else if(l.up&&!m[1]&&!m[2]){const key=m.join();if(l.at!==key){l.at=key;l.on=P.snapped(l.l,m)}C.setTransform(1,0,0,1,0,0);C.fill(l.on,'evenodd')}else{setm(C,m);C.fill(l.path,'evenodd')}return}
 if(l.im===undefined){l.im=inv(f.m);if(l.im){l.gp=new Path2D();l.gp.addPath(l.path,dom(l.im))}}if(!l.im)return;
 if(f.t==='pic'){const p=pics[f.id];if(!p)return P.fail('missing picture',f.id);const q=now(p),soft=f.smooth&&q===p;if(!q.s.ready()){P.missing++;return}
  if(l.src===undefined){l.src=null;if(l.rect&&!f.m[1]&&!f.m[2]){const u0=(l.rect[0]-f.m[4])/f.m[0],u1=(l.rect[2]-f.m[4])/f.m[0],v0=(l.rect[1]-f.m[5])/f.m[3],v1=(l.rect[3]-f.m[5])/f.m[3],a=Math.min(u0,u1),b=Math.max(u0,u1),c=Math.min(v0,v1),d=Math.max(v0,v1);if(a>-1.01&&c>-1.01&&b<p.w+1.01&&d<p.h+1.01){const x=Math.max(0,a),y=Math.max(0,c);l.src=[x,y,Math.min(p.w,b)-x,Math.min(p.h,d)-y]}}}
  const M=mul(m,f.m);if(l.src){const [u,v,w,h]=l.src;if(off(C,M,u,v,u+w,v+h))return;C.imageSmoothingEnabled=soft;C.globalAlpha=Math.max(0,Math.min(1,k[3]+k[7]/255));let to;const flat=p.full&&!M[1]&&!M[2]&&M[0]>0&&M[3]>0;if(flat){C.setTransform(1,0,0,1,0,0);to=whole(M,u,v,u+w,v+h)}else{setm(C,M);to=[u,v,w,h]}
   if(!tinted(k))blit(C,p,u,v,w,h,...to);else{const t=flat&&C.globalAlpha===1&&towards(k);if(t){blit(C,p,u,v,w,h,...to);C.fillStyle=t;C.fillRect(...to)}else{const d=dyed(w,h,k,x=>{x.imageSmoothingEnabled=q===p;blit(x,p,u,v,w,h,0,0,w,h);x.imageSmoothingEnabled=true});C.drawImage(d,0,0,w,h,...to);giveBack(d)}}C.globalAlpha=1;return}
  const c=tinted(k)?dyed(p.w,p.h,k,x=>{x.imageSmoothingEnabled=q===p;blit(x,p,0,0,p.w,p.h,0,0,p.w,p.h);x.imageSmoothingEnabled=true}):null;tiled(C,l.path,m,M,p.w,p.h,f.rep,soft,k,(...to)=>c?C.drawImage(c,0,0,p.w,p.h,...to):blit(C,p,0,0,p.w,p.h,...to));giveBack(c);return}
 if(f.t==='bmp'){if(!f.b.$dead)tiled(C,l.path,m,mul(m,f.m),f.b.width,f.b.height,f.rep,false,k,(...to)=>f.b.$draw(C,...to));return}
 setm(C,mul(m,f.m));C.fillStyle=gradientFill(C,f,k);C.fill(l.gp,'evenodd')}
function outline(n,m,o){ // everything a mask covers, as one path
 if(!n.$v&&!n.$masks)return;const add=(p,q)=>o.addPath(p,dom(q));if(n instanceof Shape||n instanceof Morph){for(const l of (n instanceof Shape?P.shape(n.$id):P.morph(n.$id,n.$r)).o)if(l.f)add(l.path,m);return}
 const r=(x0,y0,x1,y1)=>{const p=new Path2D();p.rect(x0,y0,x1-x0,y1-y0);add(p,m)};if(n instanceof Picture)return r(0,0,n.$b.width,n.$b.height);if(n instanceof Field){for(const [p,x,y] of n.$layout().run)add(p,mul(m,[n.$lay.z,0,0,n.$lay.z,x,y]));return}if(n instanceof Words){const w=P.staticText(n.$id),q=mul(m,w.m);for(const [p,x,y,z] of w.run)add(p,mul(q,[z,0,0,z,x,y]));return}
 if(n.$g)for(const l of n.$g.o)if(l.f)add(l.path,m);for(const c of n.$c)outline(c,mul(m,c.$m),o)}
function cutTo(C,n,m){const o=new Path2D();outline(n,m,o);C.setTransform(1,0,0,1,0,0);C.clip(o)}
function paint(C,n,M,K){if(!n.$v||n.$masks||n===P.apart)return;const k=n.$cx?join(K,n.$cx):K;if(k[3]+k[7]/255<=.002)return;const m=mul(M,n.$m),cut=n.$mask;if(cut){C.save();cutTo(C,cut,mul(P.view,cut.$world()))}if(n.$f&&n.$f.length&&P.fx!==false)filtered(C,n,m,k);else inside(C,n,m,k);if(cut)C.restore()}
function inside(C,n,m,k){
 if(n instanceof Shape){const s=P.shape(n.$id);if(off(C,m,s.b[0],s.b[2],s.b[1],s.b[3]))return;for(const l of s.o)layer(C,l,m,k);return}
 if(n instanceof Morph){for(const l of P.morph(n.$id,n.$r).o)layer(C,l,m,k);return}
 if(n instanceof Picture){if(n.$b.$dead||off(C,m,0,0,n.$b.width,n.$b.height))return;C.imageSmoothingEnabled=n.$sm;C.globalAlpha=Math.max(0,Math.min(1,k[3]));if(!m[1]&&!m[2]&&m[0]>0&&m[3]>0){C.setTransform(1,0,0,1,0,0);n.$b.$draw(C,...whole(m,0,0,n.$b.width,n.$b.height))}else{setm(C,m);n.$b.$draw(C,0,0,n.$b.width,n.$b.height)}C.globalAlpha=1;return}
 if(n instanceof Field){n.$follow();if(!n.$t)return;const L=n.$layout(),z=L.z,e=n.$e.b,x=[0,0,0,0,0,0];if(off(C,m,e[0],e[2],e[1],e[3]))return;const over=L.w>e[1]-e[0]-3||L.h>e[3]-e[2]+z;if(over){C.save();setm(C,m);C.beginPath();C.rect(e[0],e[2],e[1]-e[0],e[3]-e[2]);C.clip()}C.fillStyle=css(n.$col,k);for(const [p,gx,gy] of L.run){C.setTransform(m[0]*z,m[1]*z,m[2]*z,m[3]*z,m[0]*gx+m[2]*gy+m[4],m[1]*gx+m[3]*gy+m[5]);C.fill(p)}if(over)C.restore();return}
 if(n instanceof Words){const w=P.staticText(n.$id),q=mul(m,w.m);for(const [p,x,y,z,c] of w.run){C.fillStyle=css(c,k);setm(C,mul(q,[z,0,0,z,x,y]));C.fill(p)}return}
 if(n.$g)for(const l of n.$g.o)layer(C,l,m,k);
 const cuts=[];for(const c of n.$c){while(cuts.length&&c.$d>cuts[cuts.length-1]){cuts.pop();C.restore()}if(c.$cd){C.save();cutTo(C,c,mul(m,c.$m));cuts.push(c.$cd)}else paint(C,c,m,k)}while(cuts.pop()!==undefined)C.restore()}

// ---- filters, worked out on a copy and kept until what is under them changes ----
const mix=(h,v)=>(Math.imul(h,31)+(typeof v==='number'?Math.round(v*4096):v?1:0))|0,mixs=(h,s)=>{for(let i=0;i<s.length;i++)h=(Math.imul(h,31)+s.charCodeAt(i))|0;return h};
function look(n,h){if(!n.$v)return mix(h,7);h=mix(h,n.$id+n.$d*.01);h=mix(h,n.$r);if(n instanceof Field){n.$follow();h=mixs(h,n.$t);for(const v of n.$col)h=mix(h,v)}if(n instanceof Picture)h=mix(h,n.$b.$ver);if(n.$g)h=mix(h,n.$g.v||n.$g.o.length);if(n.$c)for(const c of n.$c){for(const v of c.$m)h=mix(h,v);if(c.$cx)for(const v of c.$cx)h=mix(h,v);if(c.$f)h=mix(h,c.$f.length*3+(c.$f[0]?c.$f[0].x||0:0));h=look(c,h)}return h}
// canvases for filters are used again and again: a phone gives their memory back late
const spare=[];let idle=0;
function lend(w,h){let b=-1;for(let i=0;i<spare.length;i++){const c=spare[i];if(c.width>=w&&c.height>=h&&c.width*c.height<w*h*4+65536&&(b<0||c.width*c.height<spare[b].width*spare[b].height))b=i}if(b>=0)idle-=spare[b].width*spare[b].height;const c=b<0?canvas((w+63)&~63,(h+63)&~63):spare.splice(b,1)[0],x=c.getContext('2d');x.setTransform(1,0,0,1,0,0);x.globalAlpha=1;x.globalCompositeOperation='source-over';x.imageSmoothingEnabled=true;x.clearRect(0,0,c.width,c.height);return c}
function giveBack(c){if(!c)return;spare.push(c);idle+=c.width*c.height;while(spare.length>16||idle>5e6){const o=spare.shift();idle-=o.width*o.height;o.width=o.height=0}}
// The canvas does the work itself: reading dots back from the graphics chip would take longer than everything else together.
// A picture on its way through the filters is {c: canvas, w,h: how much of it is used, sx,sy: screen dots behind each of its dots}.
const copy=(x,o)=>x.drawImage(o.c,0,0,o.w,o.h,0,0,o.w,o.h);
// rx and ry times smaller, by halves, because one big step would lose most of the dots
function smaller(o,rx,ry,keep){let {c,w,h}=o,own=!keep;const sx=o.sx*rx,sy=o.sy*ry;while(rx>1.001||ry>1.001||!own){const a=Math.min(2,rx),b=Math.min(2,ry),W=Math.ceil(w/a),H=Math.ceil(h/b),t=lend(W,H);t.getContext('2d').drawImage(c,0,0,w,h,0,0,w/a,h/b);if(own)giveBack(c);own=true;c=t;w=W;h=H;rx/=a;ry/=b}return {c,w,h,sx,sy}}
// a blur: three dots wide on the smaller picture, by laying it over itself one dot to either side
const beside=W=>W<=1?0:Math.min(1/3,(W*W-1)/24);
function soften(o,f,s){o=smaller(o,Math.max(1,f.x*s/3/o.sx),Math.max(1,f.y*s/3/o.sy));
 for(let p=0;p<Math.min(3,f.q);p++)for(const [dx,dy,e] of [[1,0,beside(f.x*s/o.sx)],[0,1,beside(f.y*s/o.sy)]]){if(e<.01)continue;const t=lend(o.w,o.h),x=t.getContext('2d');x.globalCompositeOperation='lighter';for(let i=-1;i<2;i++){x.globalAlpha=i?e:1-2*e;x.drawImage(o.c,0,0,o.w,o.h,i*dx,i*dy,o.w,o.h)}giveBack(o.c);o.c=t}return o}
// a glow or shadow: the outline in white, blurred, made stronger, coloured, and laid behind the picture or on top of it
function glow(o,f,s){let g=smaller(o,Math.max(1,f.x*s/3/o.sx),Math.max(1,f.y*s/3/o.sy),true);const fill=(c,how)=>{const x=g.c.getContext('2d');x.globalAlpha=1;x.globalCompositeOperation=how;x.fillStyle=c;x.fillRect(0,0,g.c.width,g.c.height)};
 fill('#fff',f.inner?'source-out':'source-in');g=soften(g,f,s);
 if(f.s!==1){const t=lend(g.w,g.h),x=t.getContext('2d');x.globalCompositeOperation='lighter';for(let v=f.s;v>.004;v--){x.globalAlpha=Math.min(1,v);copy(x,g)}giveBack(g.c);g.c=t}
 fill('rgba('+f.c[0]+','+f.c[1]+','+f.c[2]+','+f.c[3]/255+')','source-in');
 const t=lend(o.w,o.h),x=t.getContext('2d'),lay=()=>{x.setTransform(g.sx/o.sx,0,0,g.sy/o.sy,Math.cos(f.a)*f.d*s/o.sx||0,Math.sin(f.a)*f.d*s/o.sy||0);copy(x,g);x.setTransform(1,0,0,1,0,0)};
 if(f.inner){copy(x,o);x.globalCompositeOperation=f.knock||f.hide?'source-in':'source-atop';lay()}else{lay();if(f.knock)x.globalCompositeOperation='destination-out';if(f.knock||!f.hide)copy(x,o)}
 giveBack(o.c);giveBack(g.c);o.c=t;return o}
// Mixing the colours with each other is the one thing a canvas cannot do by itself. Whole numbers handed over one by one: written
// any other way, Safari takes four to ten times as long for the same sums.
function blend(q,n,a0,a1,a2,a4,b0,b1,b2,b4,c0,c1,c2,c4){const M=Math.imul;for(let i=0;i<n;i+=4){const r=q[i],g=q[i+1],b=q[i+2];q[i]=M(a0,r)+M(a1,g)+M(a2,b)+a4>>12;q[i+1]=M(b0,r)+M(b1,g)+M(b2,b)+b4>>12;q[i+2]=M(c0,r)+M(c1,g)+M(c2,b)+c4>>12}}
function recolour(o,m){const x=o.c.getContext('2d'),d=x.getImageData(0,0,o.w,o.h),k=i=>Math.round(m[i]*4096)|0,e=i=>Math.round(m[i]*4096)+2048|0;blend(d.data,d.data.length|0,k(0),k(1),k(2),e(4),k(5),k(6),k(7),e(9),k(10),k(11),k(12),e(14));x.putImageData(d,0,0);return o}
const through=(o,l,s)=>{for(const f of l)o=f.t==='blur'?soften(o,f,s):f.t==='matrix'?recolour(o,f.m):glow(o,f,s);return o};
function filtered(C,n,m,k){const s=P.fs;if(n.$f.every(f=>f.t==='blur'&&f.x<1.5&&f.y<1.5))return inside(C,n,m,k);
 const b=box(n,m);if(!b)return;let ex=2,ey=2;for(const f of n.$f)if(f.t!=='matrix'){ex+=f.x*s*Math.min(3,f.q)/2+Math.abs(f.d||0)*s;ey+=f.y*s*Math.min(3,f.q)/2+Math.abs(f.d||0)*s}
 let x0=Math.floor(b[0]-ex),y0=Math.floor(b[1]-ey),x1=Math.ceil(b[2]+ex),y1=Math.ceil(b[3]+ey);const W=C.canvas.width,Hh=C.canvas.height;if(x1<=0||y1<=0||x0>=W||y0>=Hh)return;
 // only the part near the screen is worked out
 x0=Math.max(x0,-Math.ceil(ex));y0=Math.max(y0,-Math.ceil(ey));x1=Math.min(x1,W+Math.ceil(ex));y1=Math.min(y1,Hh+Math.ceil(ey));
 // what gets blurred anyway is drawn with fewer dots, but with at least half the game's own; new colours for a whole screen with the game's own
 let px=1,py=1;for(const f of n.$f)if(f.t==='blur'){px=Math.max(px,f.x*s/3);py=Math.max(py,f.y*s/3)}const q=Math.max(1,2*s);px=Math.min(q,px);py=Math.min(q,py);
 if(n.$f.some(f=>f.t==='matrix')){const z=Math.min(s,Math.sqrt((x1-x0)*(y1-y0)/4e5));px=Math.max(px,z);py=Math.max(py,z)}
 const w=Math.max(1,Math.ceil((x1-x0)/px)),t=Math.max(1,Math.ceil((y1-y0)/py));
 let h=look(n,17);for(let i=0;i<4;i++)h=mix(h,m[i]);h=mix(h,Math.round((m[4]-x0)*4));h=mix(h,Math.round((m[5]-y0)*4));for(const f of n.$f){for(const q of f.t==='matrix'?f.m:[f.x,f.y,f.s||0,f.d||0,f.q,...(f.c||[])])h=mix(h,q)}
 let c=n.$cache;if(!c||c.key!==h||c.w0!==w||c.t0!==t){const was=P.missing;if(c)giveBack(c.c);const o={c:lend(w,t),w,h:t,sx:px,sy:py},v=P.view,a=[1/px,0,0,1/py,-x0/px,-y0/py];P.view=mul(a,v);P.fs=s/Math.sqrt(px*py);inside(o.c.getContext('2d'),n,mul(a,m),ONE);P.view=v;P.fs=s;
  c=n.$cache=through(o,n.$f,s);c.key=P.missing>was?NaN:h;c.w0=w;c.t0=t;P.filtered=(P.filtered||0)+1;if(P.watch)P.watch(n,w,t)}
 C.setTransform(c.sx,0,0,c.sy,x0,y0);C.globalAlpha=Math.max(0,Math.min(1,k[3]+k[7]/255));C.imageSmoothingEnabled=true;const d=tinted(k)?dyed(c.w,c.h,k,x=>copy(x,c)):null;C.drawImage(d||c.c,0,0,c.w,c.h,0,0,c.w,c.h);giveBack(d);C.globalAlpha=1}
P.fs=1; // how much larger than the game's own dots everything is drawn; filters grow with it
P.apart=null; // a clip the page draws by itself, on a canvas of its own: the desktop's pointer, which cannot wait for the next picture
P.lone=(C,n,M)=>{const v=P.view,s=P.fs;P.view=mul(M,inv(n.$world())||PLAIN);P.fs=M[0];inside(C,n,M,n.$cx||ONE);P.view=v;P.fs=s};
P.draw=()=>{const C=P.C;P.missing=0;P.fs=P.view[0];C.setTransform(1,0,0,1,0,0);C.globalAlpha=1;C.fillStyle='#000';C.fillRect(0,0,C.canvas.width,C.canvas.height);paint(C,P.root,P.view,ONE);P.dirty=false;return P.missing};
Object.assign(P,{box,touches,paint,Clip,Button,Field,Shape,create,timeline,ONE});

// ---- sound ----
const snd=[];P.snd=snd;let AC=null;const playing=new Set();
P.audio=()=>{if(!AC){const A=window.AudioContext||window.webkitAudioContext;if(!A)return null;AC=new A();P.AC=AC}return AC};
function buffer(s){if(s.b||s.wait)return;s.wait=true;const done=b=>{s.b=b;s.wait=false;const w=s.w||[];s.w=null;for(const f of w)f()};try{const r=AC.decodeAudioData(s.d.slice(0),done,e=>{s.wait=false;fail('sound',e)});if(r&&r.catch)r.catch(()=>{})}catch(e){fail('sound',e)}}
const loud=c=>{let v=1;for(;c;c=c.$p)if(c.$vol!==undefined)v*=c.$vol/100;return Math.max(0,v)};
function startSound(t,clip){const s=snd[t.id];if(!s||!AC)return;if(t.stop){for(const p of [...playing])if(p.id===t.id)quiet(p);return}
 // an online match goes on out of sight (roll.js); what is short would all be heard at once afterwards
 if(P.paused&&s.n/s.rate<6)return;if(t.once)for(const p of playing)if(p.id===t.id)return;const p={id:t.id,clip,dead:false};playing.add(p);
 const go=()=>{if(p.dead)return;const b=s.b,g=p.g=AC.createGain(),q=p.q=AC.createBufferSource(),now=AC.currentTime;q.buffer=b;
  // the sample counts come from the game file; what an MP3 decoder adds in front is left out
  const skip=Math.max(0,s.seek)/s.rate,len=Math.min(b.duration-skip,s.n/s.rate),n=t.loops||1,from=skip+(t.from||0)/44100,to=t.to?skip+t.to/44100:skip+len;g.gain.value=loud(clip);let out=g;
  if(t.env&&t.env.length){const e=AC.createGain();e.gain.setValueAtTime(t.env[0][1],now);for(const [at,v] of t.env)e.gain.linearRampToValueAtTime(v,now+at/44100);q.connect(e);e.connect(g)}else q.connect(g);g.connect(AC.destination);
  q.onended=()=>quiet(p);if(n>1){q.loop=true;q.loopStart=skip;q.loopEnd=to;q.start(now,from);if(n<30000)q.stop(now+(to-from)+(n-1)*(to-skip))}else q.start(now,from,Math.max(.01,to-from))};
 if(s.b)go();else{(s.w=s.w||[]).push(go);buffer(s)}}
function quiet(p){p.dead=true;playing.delete(p);const s=snd[p.id];if(s.b&&s.n/s.rate>6&&![...playing].some(o=>o.id===p.id))s.b=null; // long music is unpacked again when it is needed
 if(p.q){p.q.onended=null;try{p.q.stop()}catch(e){}try{p.q.disconnect();p.g.disconnect()}catch(e){}}}
const volumes=()=>{for(const p of playing)if(p.g)p.g.gain.value=loud(p.clip)};
H.silence=()=>{for(const p of [...playing])quiet(p)};P.playing=playing;P.prepareSounds=max=>{if(AC)for(const s of snd)if(s&&s.n/s.rate<max)buffer(s)};

// ---- the scripts' own classes ----
// Flash's own sort, so that equal entries end up in the same order everywhere
Object.defineProperty(Array.prototype,'sortOn',{enumerable:false,configurable:true,writable:true,value:function(field,opt){const e=this,desc=opt&2?-1:1,nm=opt&16;
 const cmp=(a,b)=>{let x=a==null?undefined:a[field],y=b==null?undefined:b[field],r;if(nm&&typeof x==='number'&&typeof y==='number')r=x<y?-1:x>y?1:0;else{x=text(x);y=text(y);if(opt&1){x=x.toLowerCase();y=y.toLowerCase()}r=x<y?-1:x>y?1:0}return r*desc};
 const st=[[0,e.length-1]];while(st.length){const [low,high]=st.pop();if(low>=high)continue;const pv=e[low];let l=low+1,r=high,t;for(;;){while(l<r){if(cmp(pv,e[l])<=0)break;l++}while(r>low){if(cmp(pv,e[r])>0)break;r--}if(l>=r)break;t=e[l];e[l]=e[r];e[r]=t}t=e[low];e[low]=e[r];e[r]=t;st.push([r+1,high]);if(r>0)st.push([low,r-1])}return e}});
Object.assign(Array,{CASEINSENSITIVE:1,DESCENDING:2,UNIQUESORT:4,RETURNINDEXEDARRAY:8,NUMERIC:16});
const PROPS=['_x','_y','_xscale','_yscale','_currentframe','_totalframes','_alpha','_visible','_width','_height','_rotation','_target','_framesloaded','_name','_droptarget','_url','_highquality','_focusrect','_soundbuftime','_quality','_xmouse','_ymouse'];
H.prop=function(T,o,i,v){const c=o&&o.$node?o:o===''||o===undefined?T:H.path(T,text(o)),k=PROPS[num(i)|0];if(c==null||!k)return;if(arguments.length>3)c[k]=v;else return c[k]};
const rgbOf=v=>[v>>16&255,v>>8&255,v&255];
class BitmapData{constructor(w,h,clear,color){this.$w=Math.max(1,num(w)|0);this.$h=Math.max(1,num(h)|0);this.$clear=clear===undefined||!!clear;this.$ver=++serial;const c=color===undefined?0xFFFFFFFF:num(color)>>>0;this.$back=this.$clear?c:(c|0xFF000000)>>>0}
 static loadBitmap(n){const id=exportsBy[text(n)],p=pics[id];if(!p)return undefined;const b=new BitmapData(p.w,p.h,true,0);b.$pic=p;now(p).s.ready();return b}
 get width(){return this.$w}get height(){return this.$h}get rectangle(){return new Rectangle(0,0,this.$w,this.$h)}
 $ctx(){if(!this.$x){const c=canvas(this.$w,this.$h);this.$x=c.getContext('2d');if(this.$pic){const p=this.$pic;this.$pic=null;now(p).s.then(()=>{this.$x.globalCompositeOperation='destination-over';this.$x.imageSmoothingEnabled=false;blit(this.$x,p,0,0,p.w,p.h,0,0,p.w,p.h);this.$x.globalCompositeOperation='source-over';P.dirty=true})}else this.$fill(this.$back,0,0,this.$w,this.$h)}return this.$x}
 $fill(c,x,y,w,h){const X=this.$x,a=this.$clear?(c>>>24)/255:1,[r,g,b]=rgbOf(c);X.setTransform(1,0,0,1,0,0);if(a<1)X.clearRect(x,y,w,h);if(a>0){X.fillStyle='rgba('+r+','+g+','+b+','+a+')';X.fillRect(x,y,w,h)}}
 $draw(C,x,y,w,h){const p=this.$pic;if(p&&!this.$x){if(now(p).s.ready())blit(C,p,0,0,p.w,p.h,x,y,w,h);else P.missing++}else C.drawImage(this.$ctx().canvas,x,y,w,h)}
 fillRect(r,c){if(!r||this.$dead)return;this.$ctx();this.$fill(num(c)>>>0,num(r.x)|0,num(r.y)|0,num(r.width)|0,num(r.height)|0);this.$ver=++serial}
 copyPixels(s,r,p,am,ap,merge){if(!(s instanceof BitmapData)||!r||!p||this.$dead||s.$dead)return;const X=this.$ctx(),x=num(r.x)|0,y=num(r.y)|0,w=num(r.width)|0,h=num(r.height)|0,u=num(p.x)|0,v=num(p.y)|0;const q=s.$pic&&!s.$x?s.$pic:null,go=()=>{X.setTransform(1,0,0,1,0,0);X.imageSmoothingEnabled=false;if(this.$clear&&s.$clear&&!merge)X.clearRect(u,v,w,h);if(q)blit(X,q,x,y,w,h,u,v,w,h);else X.drawImage(s.$ctx().canvas,x,y,w,h,u,v,w,h);this.$ver=++serial;P.dirty=true};if(q)now(q).s.then(go);else go()}
 applyFilter(s,r,p,f){if(!(s instanceof BitmapData)||!f||!f.$filter)return;const S=s.$ctx().canvas,w=S.width,h=S.height,c=lend(w,h);c.getContext('2d').drawImage(S,0,0);const o=through({c,w,h,sx:1,sy:1},[f.$filter()],1),X=this.$ctx();X.setTransform(1,0,0,1,num(p&&p.x)|0,num(p&&p.y)|0);X.clearRect(0,0,w,h);X.transform(o.sx,0,0,o.sy,0,0);X.imageSmoothingEnabled=true;copy(X,o);giveBack(o.c);this.$ver=++serial}
 draw(o,m){const X=this.$ctx(),M=m&&m.$m?m.$m():PLAIN;if(o instanceof BitmapData){setm(X,M);o.$draw(X,0,0,o.width,o.height)}else if(o&&o.$node){const v=P.view,q=P.fs;P.fs=1;P.view=mul(M,inv(o.$world())||PLAIN);inside(X,o,M,ONE);P.view=v;P.fs=q}this.$ver=++serial}
 dispose(){this.$dead=true;if(this.$x){this.$x.canvas.width=this.$x.canvas.height=0;this.$x=null}this.$w=this.$h=-1}}
function Rectangle(x,y,w,h){this.x=x;this.y=y;this.width=w;this.height=h}
function Point(x,y){this.x=x===undefined?0:x;this.y=y===undefined?0:y}
class Matrix{constructor(a,b,c,d,x,y){this.a=a===undefined?1:a;this.b=b||0;this.c=c||0;this.d=d===undefined?1:d;this.tx=x||0;this.ty=y||0}
 $m(){return [num(this.a),num(this.b),num(this.c),num(this.d),num(this.tx),num(this.ty)]}$to(m){[this.a,this.b,this.c,this.d,this.tx,this.ty]=m}
 translate(x,y){this.tx+=num(x);this.ty+=num(y)}scale(x,y){this.$to(mul([num(x),0,0,num(y),0,0],this.$m()))}rotate(r){const c=Math.cos(num(r)),s=Math.sin(num(r));this.$to(mul([c,s,-s,c,0,0],this.$m()))}identity(){this.$to(PLAIN)}}
const or=(v,d)=>v===undefined?d:num(v),col=(c,a)=>[...rgbOf(or(c,0xFF0000)|0),Math.max(0,Math.min(1,or(a,1)))*255];
class GlowFilter{constructor(c,a,x,y,s,q,inner,knock){this.color=c;this.alpha=a;this.blurX=x;this.blurY=y;this.strength=s;this.quality=q;this.inner=inner;this.knockout=knock}
 $filter(){return {t:'glow',c:col(this.color,this.alpha),x:or(this.blurX,6),y:or(this.blurY,6),a:0,d:0,s:or(this.strength,2),q:or(this.quality,1)|0,inner:!!this.inner,knock:!!this.knockout,hide:false}}}
class BlurFilter{constructor(x,y,q){this.blurX=x;this.blurY=y;this.quality=q}$filter(){return {t:'blur',x:or(this.blurX,4),y:or(this.blurY,4),q:or(this.quality,1)|0}}}
class Color{constructor(c){this.$to=c}setTransform(o){const t=this.$to;if(!t||!t.$node||!o)return;const c=(t.$cx||ONE).slice();['r','g','b','a'].forEach((n,i)=>{if(o[n+'a']!==undefined)c[i]=num(o[n+'a'])/100;if(o[n+'b']!==undefined)c[4+i]=num(o[n+'b'])});t.$cx=c;t.$own=true}
 setRGB(v){const t=this.$to;if(t&&t.$node){t.$cx=[0,0,0,t.$cx?t.$cx[3]:1,...rgbOf(num(v)|0),0];t.$own=true}}
 getTransform(){const c=this.$to&&this.$to.$cx||ONE;return {ra:c[0]*100,ga:c[1]*100,ba:c[2]*100,aa:c[3]*100,rb:c[4],gb:c[5],bb:c[6],ab:c[7]}}getRGB(){const c=this.$to&&this.$to.$cx||ONE;return c[4]<<16|c[5]<<8|c[6]}}
class Sound{constructor(c){this.$to=c&&c.$node?c:P.root}setVolume(v){this.$to.$vol=num(v)||0;volumes()}getVolume(){return this.$to.$vol===undefined?100:this.$to.$vol}stop(){for(const p of [...playing])for(let c=p.clip;c;c=c.$p)if(c===this.$to){quiet(p);break}}}
class XML{constructor(s){this.childNodes=[];if(s!==undefined)this.parseXML(s)}get firstChild(){return this.childNodes[0]||null}
 parseXML(s){const D=new DOMParser().parseFromString(text(s),'text/xml'),one=n=>{const o={nodeType:n.nodeType===1?1:3,nodeName:n.nodeType===1?n.nodeName:null,nodeValue:n.nodeType===1?null:n.nodeValue,attributes:{},childNodes:[],get firstChild(){return this.childNodes[0]||null}};if(n.attributes)for(const a of n.attributes)o.attributes[a.name]=a.value;for(const c of n.childNodes)if(c.nodeType===1||c.nodeType===3||c.nodeType===4)o.childNodes.push(one(c));return o};this.childNodes=[];for(const c of D.childNodes)if(c.nodeType===1)this.childNodes.push(one(c))}}
const keysDown=new Set(),listeners=[];P.keysDown=keysDown;P.listeners=listeners;
const saved={};class Shared{constructor(n){this.$n=n;let d={};try{d=JSON.parse(localStorage.getItem('cac:'+n))||{}}catch(e){}this.data=d}flush(){try{localStorage.setItem('cac:'+this.$n,JSON.stringify(this.data))}catch(e){return false}return true}clear(){this.data={};this.flush()}}
P.save=()=>{for(const n in saved)saved[n].flush()};
P.calls={};P.host={};P.size=[866,400];P.mouse=true;
const timers=new Map();
Object.assign(G,{Math,Array,Object,Date,Number:v=>num(v),String:function(v){return arguments.length?text(v):''},Boolean:v=>!!v,Function,NaN,Infinity,
 Key:{isDown:c=>keysDown.has(num(c)),addListener(){},SHIFT:16,CONTROL:17,SPACE:32,ESCAPE:27,ENTER:13,LEFT:37,UP:38,RIGHT:39,DOWN:40},Mouse:{show(){P.mouse=true},hide(){P.mouse=false},addListener(o){if(!listeners.includes(o))listeners.push(o)},removeListener(o){const i=listeners.indexOf(o);if(i>=0)listeners.splice(i,1)}},
 Stage:{get width(){return P.size[0]},get height(){return P.size[1]},get displayState(){return P.host.full&&P.host.full()?'fullScreen':'normal'},set displayState(v){if(P.host.full)P.host.full(v==='fullScreen')}},Sound,Color,XML,flash:{display:{BitmapData},geom:{Matrix,Point,Rectangle},filters:{GlowFilter,BlurFilter},external:{ExternalInterface:{available:true,addCallback(n,o,f){P.calls[n]=(...a)=>{const r=f.apply(o,a);flush();P.dirty=true;return r};return true},call:(n,...a)=>P.host[n]&&P.host[n](...a)}}},
 SharedObject:{getLocal:n=>saved[n=text(n)]||(saved[n]=new Shared(n))},ContextMenu:class{constructor(){this.customItems=[];this.builtInItems={}}hideBuiltInItems(){}},ContextMenuItem:class{constructor(c,f){this.caption=c;this.onSelect=f}},
 ASnative:(a,b)=>a===800&&b===2?c=>keysDown.has(num(c)):()=>undefined,getTimer:()=>P.time(),random:n=>H.rnd(n),int:H.int,parseInt:(s,r)=>parseInt(text(s),r),parseFloat:s=>parseFloat(text(s)),isNaN:v=>Number.isNaN(num(v)),isFinite:v=>Number.isFinite(num(v)),trace(){},fscommand(){},getURL:(u,t)=>P.url(text(u),t),getUrl:(u,t)=>P.url(text(u),t),updateAfterEvent(){P.dirty=true},
 setInterval(f,a,...r){const o=typeof f==='object'?f:null,ms=o?r.shift():a;const id=window.setInterval(()=>{if(P.paused)return;const g=o?o[a]:f;try{if(typeof g==='function')g.apply(o||P.root,r)}catch(e){fail('timer',e)}flush();P.dirty=true},Math.max(10,num(ms)));timers.set(id,1);return id},clearInterval(id){clearInterval(id);timers.delete(id)}});
for(const n in G)P.builtin[n]=1;
P.url=(u,t)=>{if(/^https?:/i.test(u))window.open(u,'_blank','noopener')};
const born=performance.now();let held=0;P.time=()=>Math.floor(performance.now()-born-held);P.hold=ms=>{held+=ms};

// ---- the finger or mouse ----
P.mx=P.my=0;let over=null,down=null;
const EV=['onPress','onRelease','onReleaseOutside','onRollOver','onRollOut','onDragOver','onDragOut'];
const live=n=>n instanceof Button?n.enabled!==false:n.$clip&&n!==P.root&&n.enabled!==false&&EV.some(e=>typeof n[e]==='function');
function pick(n,x,y,m){if(!n.$v||n.$masks||n.$mask&&!touches(n.$mask,x,y))return null;if(live(n)){if(n instanceof Button?n.$hit(x,y,m):touchesAt(n,x,y,m))return n;if(n instanceof Button)return null}
 if(!n.$clip)return null;const cuts=[];let ok=true;const order=n.$c.map(c=>{if(cuts.length&&c.$d>cuts[0]){cuts.length=0;ok=true}if(c.$cd){cuts[0]=c.$cd;ok=touchesAt(c,x,y,mul(m,c.$m));return null}return ok?c:null});for(let i=order.length-1;i>=0;i--){const c=order[i];if(c){const r=pick(c,x,y,mul(m,c.$m));if(r)return r}}return null}
function tell(n,ev,bit){if(!n||n.$gone)return;if(n instanceof Button)n.$do(bit);if(typeof n[ev]==='function')later(n,T=>typeof T[ev]==='function'&&T[ev]())}
const cast=ev=>{const n=queue.length;for(let i=all.length-1;i>=0;i--){const c=all[i];if(!c.$gone&&typeof c[ev]==='function')later(c,T=>T[ev]())}for(const o of listeners)if(typeof o[ev]==='function')later(P.root,()=>o[ev]());return queue.length>n};
// The game looks at the finger once a turn, and on a busy phone a tap can be over sooner: then its end waits for the turn
let fresh=false,late=null;
function settle(){fresh=false;if(late){const l=late,x=P.mx,y=P.my;late=null;P.pointer('up',l[0],l[1]);if(P.mx!==x||P.my!==y)P.pointer('move',x,y)}}
P.pointer=(type,x,y)=>{if(type==='up'&&fresh){late=[x,y];return}if(type==='down'){settle();fresh=true}P.mx=tw(x);P.my=tw(y);const hit=pick(P.root,P.mx,P.my,P.root.$m);
 // a move alone changes nothing on the screen, unless a script or a button answers to it
 let some=cast(type==='move'?'onMouseMove':type==='down'?'onMouseDown':'onMouseUp')||type!=='move'||hit!==over;flush();
 if(down){if(hit===down&&over!==down){tell(down,'onDragOver',32);if(down instanceof Button)down.$state(4)}else if(hit!==down&&over===down){tell(down,'onDragOut',16);if(down instanceof Button)down.$state(2)}}
 else if(hit!==over){if(over&&!over.$gone){tell(over,'onRollOut',2);if(over instanceof Button)over.$state(1)}if(hit){tell(hit,'onRollOver',1);if(hit instanceof Button)hit.$state(2)}}
 over=hit;if(type==='down'&&hit){down=hit;tell(hit,'onPress',4);if(hit instanceof Button)hit.$state(4)}
 if(type==='up'&&down){const d=down;down=null;if(!d.$gone){if(hit===d){tell(d,'onRelease',8);if(d instanceof Button)d.$state(2)}else{tell(d,'onReleaseOutside',64);if(d instanceof Button)d.$state(1)}}if(hit&&hit!==d&&!hit.$gone){tell(hit,'onRollOver',1);if(hit instanceof Button)hit.$state(2)}}
 flush();if(some)P.dirty=true};
// is there something under the pointer that takes a click?
P.hot=()=>!!over&&!over.$gone&&over.useHandCursor!==false;
// a second finger has come: whatever the first one held is let go without counting
P.drop=()=>{const d=down;down=over=null;fresh=false;late=null;if(d&&!d.$gone){tell(d,'onReleaseOutside',64);if(d instanceof Button)d.$state(1)}cast('onMouseUp');flush();P.dirty=true};
P.wheel=d=>{for(const o of listeners)if(typeof o.onMouseWheel==='function')later(P.root,()=>o.onMouseWheel(d));flush();P.dirty=true};
// The game asks once a turn which keys are down, so one that is let go stays down until it has asked: a short tap counts, and Shift
// still belongs to the click it was held for
const going=new Set();function rest(){for(const c of going)keysDown.delete(c);going.clear()}
P.key=(c,on)=>{if(on){keysDown.add(c);going.delete(c)}else if(keysDown.has(c))going.add(c)};
P.keysUp=()=>{keysDown.clear();going.clear()};
// buttons that answer to a key (the menus' Enter, Space and arrows)
const KC={1:37,2:39,3:36,4:35,5:45,6:46,8:8,13:13,14:38,15:40,16:33,17:34,18:9,19:27};
P.press=code=>{const go=n=>{if(!n.$v)return false;if(n instanceof Button)for(const a of n.$def.ba){const k=a.f>>9;if(k&&(KC[k]||k)===code){later(n.$p,P.script(a.p,a.l));return true}}if(n.$clip)for(let i=n.$c.length-1;i>=0;i--)if(go(n.$c[i]))return true;return false};go(P.root);flush();P.dirty=true};

// ---- start ----
let fineSheets=[],retroSheets=[];
P.boot=(buf)=>{const [js,at]=P.readPack(buf);P.setTags(P.inflate(new Uint8Array(buf,at+js.tags[0],js.tags[1]),js.tags[2]));for(const [c,p,l] of tags(0,P.B.length))if(c===2||c===22||c===32||c===83||c===46||c===84||c===34||c===37||c===11||c===33||c===48||c===75)defs[u16(p)]={c,p,l};else if(c===39)defs[u16(p)]={c,p:p+4,l:l-4,n:u16(p+2)};
 Object.assign(exportsBy,js.exp);P.addPack(js,buf,at);if(js.fine)fineSheets=P.addPack(js.fine,null,0,'fine');if(js.retro)retroSheets=P.addRetro(js.retro);if(js.size)P.size=js.size;for(const i in js.snd){const [o,l,rate,n,seek]=js.snd[i];snd[i]={d:buf.slice(at+o,at+o+l),rate,n,seek}}P.rate=js.rate;
 let n=1;for(const [c] of tags(0,P.B.length))if(c===1)n++;const root=P.root=H.root=new Clip({c:39,p:0,l:P.B.length,n:n-1});all.push(root);P.view=PLAIN;return root};
P.more=(set,buf)=>{const [js,at]=P.readPack(buf);P.fillPack(set==='retro'?retroSheets:fineSheets,js,buf,at)};
})();
