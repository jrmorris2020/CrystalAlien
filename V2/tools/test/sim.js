// Runs the game's own level logic without drawing anything. Same scripts, same rules, about 100x real time.
const fs=require('fs'),path=require('path'),vm=require('vm'),{transform}=require('./transpile.js');
const ORIG=process.env.SIM_ORIG||path.resolve(__dirname,'../../mobile/src/out/game/scripts/frame_201');
const RUNTIME=`
var $g=function(o,k){return o===undefined||o===null?undefined:o[k]};
var $s=function(o,k,v){if(o!==undefined&&o!==null&&typeof o==='object'||typeof o==='function')o[k]=v;return v};
var $bin=function(a,op,b){switch(op){case '+':return a+b;case '-':return a-b;case '*':return a*b;case '/':return a/b;case '%':return a%b;case '|':return a|b;case '&':return a&b;case '^':return a^b;case '<<':return a<<b;case '>>':return a>>b;case '>>>':return a>>>b}throw new Error('op '+op)};
var $o=function(o,k,op,v){var r=$bin($g(o,k),op,v);$s(o,k,r);return r};
var $pre=function(o,k,d){var r=Number($g(o,k))+d;$s(o,k,r);return r};
var $post=function(o,k,d){var r=Number($g(o,k));$s(o,k,r+d);return r};
var $mf=function(o,k){if(o===undefined||o===null)return undefined;var f=o[k];return typeof f==='function'?f:undefined};
var $m0=function(o,k){var f=$mf(o,k);return f&&f.call(o)},$m1=function(o,k,a){var f=$mf(o,k);return f&&f.call(o,a)},$m2=function(o,k,a,b){var f=$mf(o,k);return f&&f.call(o,a,b)},$m3=function(o,k,a,b,c){var f=$mf(o,k);return f&&f.call(o,a,b,c)},$m4=function(o,k,a,b,c,d){var f=$mf(o,k);return f&&f.call(o,a,b,c,d)},$m5=function(o,k,a,b,c,d,e){var f=$mf(o,k);return f&&f.call(o,a,b,c,d,e)};
var $m=function(o,k,...r){var f=$mf(o,k);return f&&f.apply(o,r)};
var $f=function(f,...r){return typeof f==='function'?f(...r):undefined};
var $n=function(f){if(typeof f!=='function')return undefined;var a=Array.prototype.slice.call(arguments,1);return new f(...a)};
var $d=function(o,k){if(o===undefined||o===null)return false;return delete o[k]};
var $keys=function(o){if(o===undefined||o===null||typeof o!=='object')return [];var r=[],i;if(Array.isArray(o)){for(i=o.length-1;i>=0;i--)if(i in o)r.push(String(i));return r}var k=Object.keys(o);for(i=k.length-1;i>=0;i--)r.push(k[i]);return r};
// Flash's own unstable quicksort, so ties fall the same way
Object.defineProperty(Array.prototype,'sortOn',{enumerable:false,configurable:true,writable:true,value:function(field,opt){var e=this,desc=(opt&2)?-1:1,num=opt&16;
 var cmp=function(a,b){var x=$g(a,field),y=$g(b,field),r;if(num&&typeof x==='number'&&typeof y==='number')r=x<y?-1:x>y?1:x===y?0:0;else{x=String(x);y=String(y);r=x<y?-1:x>y?1:0}return r*desc};
 if(e.length<2)return e;var st=[[0,e.length-1]];while(st.length){var q=st.pop(),low=q[0],high=q[1];if(low>=high)continue;var pv=e[low],l=low+1,r=high,t;
 for(;;){while(l<r){if(cmp(pv,e[l])<=0)break;l++}while(r>low){if(cmp(pv,e[r])>0)break;r--}if(l>=r)break;t=e[l];e[l]=e[r];e[r]=t}
 t=e[low];e[low]=e[r];e[r]=t;st.push([r+1,high]);if(r>0)st.push([low,r-1])}return e}});
Array.CASEINSENSITIVE=1;Array.DESCENDING=2;Array.UNIQUESORT=4;Array.RETURNINDEXEDARRAY=8;Array.NUMERIC=16;
var ccHD=false,ccSet=1;var $rs=12345;var random=function(n){n=Math.floor(Number(n));if(!(n>0))return 0;$rs=($rs*16807)%2147483647;return $rs%n};
var $mr=function(){$rs=($rs*16807)%2147483647;return $rs/2147483647};
var int=function(x){return x|0};
function MC(n,p){this._name=n;this._parent=p;this._x=0;this._y=0;this._visible=true;this._alpha=100;this._currentframe=1;this.$d=1}
MC.prototype={attachMovie:function(s,n,d){var m=new MC(n,this);this[n]=m;return m},createEmptyMovieClip:function(n,d){var m=new MC(n,this);this[n]=m;return m},
 removeMovieClip:function(){if(this._parent&&this._parent[this._name]===this)delete this._parent[this._name]},getNextHighestDepth:function(){return this.$d++},getInstanceAtDepth:function(){return undefined},
 swapDepths:function(){},gotoAndStop:function(f){this._currentframe=f},gotoAndPlay:function(){},play:function(){},stop:function(){},setMask:function(){},hitTest:function(){return false}};
var Key={isDown:function(){return false}},Mouse={hide:function(){},show:function(){},addListener:function(){}},Selection={},ASnative=function(){return function(){return false}};
var $T=function(){};$T.prototype={scale:function(){},translate:function(){},rotate:function(){},draw:function(){},fillRect:function(){},applyFilter:function(){},copyPixels:function(){},dispose:function(){}};$T.loadBitmap=function(){return new $T()};
var flash={geom:{Matrix:$T,Rectangle:$T,Point:$T},display:{BitmapData:$T},filters:{GlowFilter:$T,BlurFilter:$T,ColorMatrixFilter:$T},external:{ExternalInterface:{addCallback:function(){},call:function(){}}}};
var Color=function(){this.setTransform=function(){}};var Sound=function(){this.setVolume=function(){}};
var _root=new MC('_root'),_level0=_root,_xmouse=0,_ymouse=0,updateAfterEvent=function(){},getTimer=function(){return 0},setInterval=function(){},clearInterval=function(){},fscommand=function(){},Stage={},ContextMenu=function(){this.customItems=[];this.hideBuiltInItems=function(){}},ContextMenuItem=function(){},XML=function(){this.parseXML=function(){}},LoadVars=function(){},getUrl=function(){};
var SCREENX=866,SCREENY=400,SCREENX2=433,SCREENY2=200,BUILDMODE=false,TESTMODE=false,CHEATMODE=false,MOUSEDOWN=false,MOUSESCROLL=0,VERSION='sim',VID='0',_quality='';
var SharedObject={getLocal:function(){return {data:{},flush:function(){}}}};var SO=SharedObject.getLocal();
`;
class Sim{
  constructor(o){
    this.o=o=Object.assign({level:10,team:'good',diff:1,seed:1,dir:null,cheats:{},cc:{},before:''},o);
    this.api=Sim.program(o.dir)(o,console);
    this.level=this.api.level();
  }
  static program(dir){
    const k=dir||'orig';Sim.cache=Sim.cache||{};if(Sim.cache[k])return Sim.cache[k];
    const {implicit}=require('./transpile.js');implicit.clear();
    const parts=Sim.load(dir),decl=new Set();for(const [,c] of parts)for(const m of c.matchAll(/^(?:function|var) (\w+)/gm))decl.add(m[1]);
    const code=`(function($o_,console){${RUNTIME}
     var ${[...implicit].filter(x=>!decl.has(x)&&!/^(SCREENX2?|SCREENY2?|BUILDMODE|TESTMODE|CHEATMODE|MOUSEDOWN|MOUSESCROLL|VERSION|SO|dialogue|panel|game)$/.test(x)).join(',')||'$none'};
     var panel,game,$result,$events=[],$snd,$over;
     ${parts.map(p=>p[1]).join('\n;\n')}
     ;$rs=($o_.seed*7919+13)%2147483647;
     dialogue=function(){return ""};$snd=function(w){if($o_.sounds)$events.push([game&&game.level?game.level.count:0,w])};$over=function(w){$result=w===undefined?false:w};
     panel={MC:new MC('panel',_root),sfx:{play:function(w){$snd(w)},mute:function(){},handle:function(){}},level:$o_.level-1,cheatCashup:false,cheatBuildspeed:false,cheatFirepower:false,cheatShields:false,cheatShroud:false,cheatsEnabled:function(){return false},state:"hidden",gameOver:function(w){$over(w)}};
     for(var k in $o_.cheats)panel[k]=$o_.cheats[k];_root.panel=panel;
     if(typeof CC==='undefined')CC={};CC.diff=$o_.diff;CC.queue=true;CC.rally=true;CC.speed=0;for(var k in $o_.cc)CC[k]=$o_.cc[k];
     ccDebrief=function(g){$result=true};
     var $ev=function(s){return eval(s)};
     if($o_.before)$ev($o_.before);
     game=new Game(panel,$o_.team,$o_.level-1);panel.game=game;if(!game.level.camera)game.level.init();
     return {ev:$ev,level:function(){return game.level},result:function(){return $result},events:$events,tick:function(n){for(var i=0;i<n;i++){if($result!==undefined)return false;game.level.handle()}return true}};
    })`;
    if(process.env.SIM_DUMP)fs.writeFileSync(process.env.SIM_DUMP,code);
    return Sim.cache[k]=vm.runInThisContext(code,{filename:'game.js'});
  }
  static load(dir){
    const names=fs.readdirSync(ORIG).filter(f=>/^DoAction_\d+\.as$/.test(f)).sort((a,b)=>+a.match(/\d+/)[0]-+b.match(/\d+/)[0]);const out=[];
    for(const n of names){
      if(n==='DoAction_2.as'||n==='DoAction_25.as'||n==='DoAction_27.as')continue; // network scores, sound clip, menus
      const p=dir&&fs.existsSync(path.join(dir,n))?path.join(dir,n):path.join(ORIG,n);let s=fs.readFileSync(p,'utf8');
      if(n==='DoAction_28.as'){const i=s.indexOf('function GotoLEGO');s=i>0?s.slice(0,i):''} // keep added functions, drop start-up code
      out.push([n,transform(s,n).replace(/Math\.random\?\.\(\)|Math\?\.random\?\.\(\)/g,'$mr()')]);}
    return out;
  }
  run(code){return this.api.ev(code)}
  tick(n=1){return this.api.tick(n)}
  get result(){return this.api.result()}
  get done(){return this.api.result()!==undefined||!this.level.active}
}
module.exports={Sim};
if(require.main===module){
  const s=new Sim({level:+(process.argv[2]||10),team:process.argv[3]||'good',seed:+(process.argv[4]||1),dir:process.argv[5]||null});
  const t=Date.now(),N=+(process.argv[6]||5000);let i=0;for(;i<N&&s.tick(100);i+=100);
  const L=s.level,cnt=a=>{const r={};for(const u of a)if(u.active)r[u.type]=(r[u.type]||0)+1;return JSON.stringify(r)};
  console.log('ticks',L.count,'ms',Date.now()-t,'active',L.active,'victory',L.victory,'cash',L.cash,L.cashOppo,'\nunits',cnt(L.units),'\nblds',cnt(L.buildings));
}
