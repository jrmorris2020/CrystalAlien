// Odd ways to play a skirmish, as a simulated person against the computer. The person is the computer's own commander at Hard,
// with its plan, its building places, its army and its engineers replaced by what the trick says.
const BOT=`(function(T,RND){
 var _r=12345+(T.rs||0);RND=function(){_r=(_r*48271)%2147483647;return _r/2147483647};var side=T.side,foe=side==='good'?'evil':'good',D={eng:{},sold:0,taken:0,log:[]};
 var _spot=cbSpotNew,_want=cbWant,_mil=cbMil,_wing=cbWing,_run=cbBrainRun,_ore=cbOre,_mend=cbMend;
 var tile=function(v){return Math.ceil(v/96)};
 function base(){var B=game.level.ccB[side],P={},k;var src=typeof cbLvH!=='undefined'?cbLvH:cbLv[2];for(k in src)P[k]=src[k];for(k in (T.P||{}))P[k]=T.P[k];cbLv[1.5]=P;B.lv=1.5;B.how=1.5;var pl=T.plan;if(pl){cbPlans[90]=pl;if(typeof cbPlansX!=='undefined'){cbPlansX[90]=pl;cbTaste[90]=T.taste||cbTaste[0]}B.plan=90}if(T.taste)B.taste=T.taste}
 function seen(B,x,y){return !B.seen||B.sat||B.seen[x]&&B.seen[x][y]}
 function mid(b){return {x:(b.stats.dockX/96),y:(b.stats.dockY/96)}}
 function guns(L,s,x,y,r){var n=0;for(var i=0;i<L.buildings.length;i++){var b=L.buildings[i];if(b.active&&b.team===s&&b.stats.weapon&&Math.hypot(b.posX-x,b.posY-y)<r)n++}return n}
 // every place where this building may go, with what it is worth
 function best(L,B,type,f){var k=type.substr(0,2),F=ccFoot[k],a=L.arena,b=null,s=-1e9;for(var x=1;x<=a.cols;x++)for(var y=1;y<=a.rows;y++){if(!seen(B,x,y))continue;var v=f((x+F[0]+F[2]/2)*96-96,(y+F[1]+F[3]/2)*96-96,x,y);if(v<=s)continue;if(!ccCanPlace(L,side,type,x,y))continue;s=v;b={x:x,y:y,s:v}}return b}
 var W={ // where things go
  creep:function(L,B,type){var h=L.findBuilding('BA_'+foe,foe);if(!h)return null;var tx=h.posX,ty=h.posY;return best(L,B,type,function(px,py,x,y){var g=guns(L,foe,px,py,330),e=Math.hypot(px-tx,py-ty),f=B.df.d[tile(px)]&&B.df.d[tile(px)][tile(py)]||B.df.d[x]&&(B.df.d[x][y]||B.df.d[x][y+1]);if(!f)return -1e8;return -Math.abs(Math.max(e,f*70)-(T.stop||250))-g*(T.fear===undefined?60:T.fear)})},
  ring:function(L,B,type){var l=L.arena.baitList,A=L.arena.baits;return best(L,B,type,function(px,py){var v=0;for(var i=0;i<l.length;i++){var o=l[i];if(!(A[o.x][o.y]>0))continue;var ox=(o.x-.5)*96,oy=(o.y-.5)*96;if(Math.hypot(ox-px,oy-py)<280){var c=guns(L,side,ox,oy,280);v+=c===0?1:c===1?.25:0}}var d=B.dh.d[tile(px)]?B.dh.d[tile(px)][tile(py)]||60:60,e=B.df.d[tile(px)]?B.df.d[tile(px)][tile(py)]||60:60;return v-(T.lean||0)*(e-d)*.2})},
  foeore:function(L,B,type){var l=L.arena.baitList,A=L.arena.baits;return best(L,B,type,function(px,py){var v=0;for(var i=0;i<l.length;i++){var o=l[i];if(!(A[o.x][o.y]>0))continue;var ox=(o.x-.5)*96,oy=(o.y-.5)*96;if(Math.hypot(ox-px,oy-py)<280){var e=B.df.d[o.x][o.y]||60;v+=Math.max(0,20-e)*(guns(L,side,ox,oy,280)?.2:1)}}return v})},
  // close every road between the two headquarters with as few tiles as possible
  cut:function(L,B,type){var C=D.cut;if(!C||C.t<L.count-600){C=D.cut={t:L.count,l:mincut(L,B)}}var f=ccFoot[type.substr(0,2)],l=C.l.filter(function(p){return !L.arena.tiles[p.x][p.y]||!L.arena.tiles[p.x][p.y].isBuilding});if(!l.length)return W.creep(L,B,type);
   var r=best(L,B,type,function(px,py,x,y){var n=0,d=99;for(var i=0;i<l.length;i++){var p=l[i];if(p.x>=x+f[0]&&p.x<x+f[0]+f[2]&&p.y>=y+f[1]&&p.y<y+f[1]+f[3])n++;d=Math.min(d,Math.max(Math.abs(p.x-x),Math.abs(p.y-y)))}return n*20-d});return r},
  home:null};
 // the fewest tiles that close all roads: flow through tiles, those we may build on (or park on) count one, all others cannot be closed
 function mincut(L,B,park){var a=L.arena,w=a.cols+2,N=w*(a.rows+2),A=B.dh.d,F=B.df.d,id=function(x,y){return x+y*w};var cap=new Array(N),use=new Array(N);var k=T.wallAt||[5,.8];
  for(var x=1;x<=a.cols;x++)for(var y=1;y<=a.rows;y++){var t=a.tiles[x][y];if(t===true||!A[x][y]||!F[x][y]&&F[x][y]!==1){cap[id(x,y)]=0;continue}cap[id(x,y)]=A[x][y]>=k[0]&&A[x][y]<=F[x][y]*k[1]&&(park||!a.baits[x][y])&&!(t&&t.isBuilding&&t.team!==side)?1:99}
  // node 2i = in, 2i+1 = out; flow kept per edge in a map
  var fl=new Map(),key=function(u,v){return u*N*4+v};var S=2*id(B.hx,B.hy)+1,E=2*id(B.ex,B.ey);cap[id(B.hx,B.hy)]=99;cap[id(B.ex,B.ey)]=99;var nb=[-1,1,-w,w,-w-1,-w+1,w-1,w+1];
  function res(u,v){var f=fl.get(key(u,v))||0,g=fl.get(key(v,u))||0;var c=0;if((u>>1)===(v>>1)&&u%2===0&&v===u+1)c=cap[u>>1];else if(u%2===1&&v%2===0)c=99;return c-f+g}
  function bfs(){var pr=new Map([[S,-1]]),q=[S];for(var h=0;h<q.length;h++){var u=q[h],i=u>>1,o=[];if(u%2){o.push(u-1);for(var z of nb)if(cap[i+z])o.push(2*(i+z))}else{o.push(u+1);for(z of nb)if(cap[i+z])o.push(2*(i+z)+1)}for(var v of o)if(!pr.has(v)&&res(u,v)>0){pr.set(v,u);if(v===E)return pr;q.push(v)}}return {none:pr}}
  for(var n=0;n<60;n++){var p=bfs();if(p.none){var o=[];for(var x2=1;x2<=a.cols;x2++)for(var y2=1;y2<=a.rows;y2++){var i2=id(x2,y2);if(cap[i2]===1&&p.none.has(2*i2)&&!p.none.has(2*i2+1))o.push({x:x2,y:y2})}return o}var v2=E;while(v2!==S){var u2=p.get(v2);fl.set(key(u2,v2),(fl.get(key(u2,v2))||0)+1);v2=u2}}return []}
 // the garrison stands on the road to the enemy where our own ground ends (T.fwd of the border), so that buildings can go there
 function ahead(L,B){if(!D.fw){var A=L.ccD0[side].d,F=L.ccD0[foe].d,b=null,s=-1e9;for(var x=2;x<40;x++)for(var y=2;y<40;y++){if(L.arena.tiles[x][y]!==false||!A[x][y]||!F[x][y]||A[x][y]>F[x][y]*T.fwd||L.arena.baits[x][y])continue;var v=-(A[x][y]+F[x][y])*.5-F[x][y];if(v>s){s=v;b={x:x,y:y}}}D.fw=b||{x:B.hx,y:B.hy}}B.fx=D.fw.x;B.fy=D.fw.y}
 function gate(L,B){var A=L.ccD0[side].d,F=L.ccD0[foe].d;if(!D.gate||L.count-D.gt>200){D.gt=L.count;var k=T.wallAt;T.wallAt=T.gateAt||[7,.7];D.gate=mincut(L,B).filter(function(p){return !(L.arena.tiles[p.x][p.y]&&L.arena.tiles[p.x][p.y].isBuilding)});T.wallAt=k}
  var l=D.gate;D.gl=l.length;if(!l.length||l.length>25)return;var c=l[0];if(!D.gp||L.count-D.gpt>1400||!l.some(function(p){return Math.abs(p.x-D.gp.x)<5})){D.gp=c;D.gpt=L.count}B.fx=D.gp.x;B.fy=D.gp.y}
 function gatespot(L,B,type){var f=ccFoot[type.substr(0,2)],l=D.gate||[];if(!l.length)return null;return best(L,B,type,function(px,py,x,y){var n=0,d=99;for(var i=0;i<l.length;i++){var p=l[i];if(p.x>=x+f[0]&&p.x<x+f[0]+f[2]&&p.y>=y+f[1]&&p.y<y+f[1]+f[3])n++;d=Math.min(d,Math.max(Math.abs(p.x-x),Math.abs(p.y-y)))}return n?n*20:-1e10})}
 cbSpotNew=function(L,B,type){var k0=type.substr(0,2);if(B.s===side&&T.gate&&(k0==='BB'&&ccHas(L,side,'BB')||k0==='BC'&&ccHas(L,side,'BC'))){D.gt=-999;gate(L,B);var gp=gatespot(L,B,type);D.gtry=(D.gtry||0)+1;if(gp)D.gset=(D.gset||0)+1;if(gp&&gp.s>0)return {n:type,i:0,x:gp.x,y:gp.y,s:1,done:true,ax:B.hx,ay:B.hy,r:9,hx:B.hx,hy:B.hy};return {n:type,i:0,x:0,y:0,s:-9999,done:true,ax:B.hx,ay:B.hy,r:9,hx:B.hx,hy:B.hy}}
  if(B.s!==side||!T.where)return _spot(L,B,type);var w=T.where[type.substr(0,2)];if(!w||w==='home')return _spot(L,B,type);if(typeof w==='object'){var n=0;for(var i=0;i<L.buildings.length;i++)if(L.buildings[i].active&&L.buildings[i].type===type)n++;w=w[Math.min(n,w.length-1)]}if(w==='home')return _spot(L,B,type);var p=W[w](L,B,type);return {n:type,i:0,x:p?p.x:0,y:p?p.y:0,s:p?1:-9999,done:true,ax:B.hx,ay:B.hy,r:9}};
 var _next=cbNextUnit;cbNextUnit=function(L,B,P,C){return B.s===side&&T.only&&!(L.count>(T.only===true?1e9:T.only*1380))?'':_next(L,B,P,C)};
 function engineers(L,B){for(var i=0;i<L.units.length;i++){var u=L.units[i];if(!u.active||u.team!==side||u.type.substr(0,2)!=='UB')continue;var g=D.eng[u.ccId]?L.ccAll[D.eng[u.ccId]]:null;if(g&&g.active&&g.team===foe&&((u.nav.path&&u.nav.path.length>1)||u.nav.npath||L.count%60))continue;
   var b=null,s=-1e9;for(var j=0;j<L.buildings.length;j++){var e=L.buildings[j];if(!e.active||e.team!==foe||e.stats.isHQ&&!T.hq||!cbSees(L,B,e))continue;var taken=0;for(var q in D.eng)if(D.eng[q]===e.ccId&&+q!==u.ccId&&L.ccAll[q]&&L.ccAll[q].active)taken++;var v=e.stats.cost/200-Math.hypot(e.posX-u.posX,e.posY-u.posY)/96*2-taken*30-guns(L,foe,e.posX,e.posY,330)*8;if(v>s){s=v;b=e}}
   if(b){D.eng[u.ccId]=b.ccId;ccOrder(L,side,'use',{u:[u.ccId],g:b.ccId,x:0,y:0})}else if(!(L.count%200)){var p=cbDescend(B.df,u.tilePos.x,u.tilePos.y,6);if(p)cbGo(B,u,p.x,p.y)}}
  for(j=0;j<L.buildings.length;j++){e=L.buildings[j];if(e.active&&e.team===side&&e.type.substr(3)===foe&&!e.trT){e.trT=1;D.taken++;if(T.sell)ccOrder(L,side,'sell',{g:e.ccId,u:[]})}}}
 // engineers by air: load a transport at home, land it where the enemy's buildings stand close together, take them all
 function drop(L,B){var i,j,u,hs=[],eb=[];for(i=0;i<L.units.length;i++){u=L.units[i];if(!u.active||u.team!==side)continue;var k=u.type.substr(0,2);if(k==='UH')hs.push(u);else if(k==='UB'&&!(u.posX<0))eb.push(u)}
  var fb=[],arm=[];for(i=0;i<L.buildings.length;i++){var b=L.buildings[i];if(b.active&&b.team===foe){if(b.stats.weapon)arm.push(b,b);else if(!b.stats.isHQ&&(!T.prey||b.type.substr(0,2)===T.prey||!L.buildings.some(function(z){return z.active&&z.type===T.prey+'_'+foe&&z.team===foe})))fb.push(b)}}for(i=0;i<L.units.length;i++){u=L.units[i];if(u.active&&u.team===foe&&u.stats.weapon&&u.stats.weapon!=='laser')arm.push(u)}
  // on the ground over there: each takes the best building close by
  var home=[];for(i=0;i<eb.length;i++){u=eb[i];if(!u.dropped){home.push(u);continue}var g=u.dT?L.ccAll[u.dT]:null;if(g&&g.active&&g.team===foe&&L.count%40>11)continue;var best=null,bs=-1e9;for(j=0;j<fb.length;j++){var t=0;for(var q=0;q<eb.length;q++)if(eb[q]!==u&&eb[q].dT===fb[j].ccId)t++;var v=fb[j].stats.cost/400-Math.hypot(fb[j].stats.dockX-u.posX,fb[j].stats.dockY-u.posY)/96*2-t*20;if(v>bs){bs=v;best=fb[j]}}if(best){u.dT=best.ccId;ccOrder(L,side,'use',{u:[u.ccId],g:best.ccId,x:0,y:0})}}
  for(i=0;i<hs.length;i++){u=hs[i];var n=u.stats.contents.length;if(u.dP===undefined)u.dP=0;
   if(u.dP===0){var walking=0;for(j=0;j<home.length;j++){var e=home[j];if(e.dH===u.ccId)walking++}for(j=0;j<home.length&&n+walking<T.load;j++){e=home[j];if(e.dH&&L.ccAll[e.dH]&&L.ccAll[e.dH].active)continue;e.dH=u.ccId;walking++}for(j=0;j<home.length;j++){e=home[j];if(e.dH===u.ccId&&e.target!==u&&!(e.dW>L.count)){e.dW=L.count+30;if(u.nav.landerPerc===100)ccOrder(L,side,'use',{u:[e.ccId],g:u.ccId,x:0,y:0});else if(!(e.nav.path&&e.nav.path.length>1))cbGo(B,e,u.tilePos.x,u.tilePos.y+1)}}
    if(n>=T.load||n>=3&&!home.length&&L.count>(u.dT0||(u.dT0=L.count+700))){
     // where most of it stands together, away from guns
     var bx=0,by=0;bs=-1e9;for(var x=2;x<L.arena.cols;x++)for(var y=3;y<L.arena.rows;y++){if(L.arena.tiles[x][y]||!B.df.d[x][y])continue;var px=(x-.5)*96,py=(y-.5)*96;v=0;for(j=0;j<fb.length;j++){var d=Math.hypot(fb[j].stats.dockX-px,fb[j].stats.dockY-py);if(d<330)v+=fb[j].stats.cost/500*(1-d/500)+1}for(j=0;j<arm.length;j++)if(Math.hypot(arm[j].posX-px,arm[j].posY-py)<330)v-=2;if(v>bs){bs=v;bx=x;by=y}}
     if(bs>2){u.dP=1;u.dX=bx;u.dY=by;u.dS=L.count;cbGo(B,u,bx,by)}else if(!(L.count%200)){var p=cbDescend(B.df,B.hx,B.hy,12);}}}
   else if(u.dP===1){if(Math.abs(u.tilePos.x-u.dX)<=1&&Math.abs(u.tilePos.y-u.dY)<=1){if(u.nav.landerPerc===100){for(j=0;j<u.stats.contents.length;j++)u.stats.contents[j].dropped=1;ccOrder(L,side,'deploy',{g:u.ccId,u:[]});u.dP=2;u.dS=L.count;D.drops=(D.drops||0)+1}}else if(!(u.nav.path&&u.nav.path.length>1)&&!u.nav.npath&&L.count-u.dS>40){u.dS=L.count;cbGo(B,u,u.dX,u.dY)}}
   else if(L.count-u.dS>30){u.dP=0;u.dT0=0;cbGo(B,u,B.hx,B.hy+2)}}
  for(j=0;j<L.buildings.length;j++){b=L.buildings[j];if(b.active&&b.team===side&&b.type.substr(3)===foe&&!b.trT){b.trT=1;D.taken++;if(T.sell)ccOrder(L,side,'sell',{g:b.ccId,u:[]})}}}
 // ---- armies led in other ways: M.hq storms the headquarters and looks at nothing else, M.hunt goes for miners, M.sit stays at home
 function mine(L){var o=[];for(var i=0;i<L.units.length;i++){var u=L.units[i];if(u.active&&u.team===side&&u.stats.weapon&&!u.stats.boomerang&&u.type.substr(0,2)!=='US')o.push(u)}return o}
 function worth(l){var n=0;for(var i=0;i<l.length;i++)n+=l[i].stats.cost*l[i].health/l[i].stats.maxHealth;return n}
 function gather(L,B,us){cbPost(L,B,us,B.fx,B.fy,3)}
 var M={
  hq:function(L,B,P){var us=mine(L),h=L.findBuilding((T.prey||'BA')+'_'+foe,foe),V=cbLook(L,B),alarm=cbIntruders(L,B,V);if(h)D.had=1;if(!h&&T.prey&&!D.had){if(us.length){if(alarm.length)cbEngage(L,B,P,us,alarm,false);else if(!(B.n%5))gather(L,B,us)}return}if(!h&&T.prey){for(var z=0;z<us.length;z++)us[z].trG=0;D.pre=D.pre||L.count;T.mil=null;return}if(!h)return;
   // go when there is enough; those made later go in packs too
   var home=[],out=[];for(var i=0;i<us.length;i++)(us[i].trG?out:home).push(us[i]);
   if(worth(home)>=(D.went?(T.pack||T.go*.6):T.go)||D.went&&home.length>=(T.packn||4)){for(i=0;i<home.length;i++)home[i].trG=1;out=out.concat(home);home=[];if(!D.went){D.went=L.count}}
   if(home.length){if(alarm.length)cbEngage(L,B,P,home,alarm,false);else if(!(B.n%5))gather(L,B,home)}
   for(i=0;i<out.length;i++){var u=out[i],d=Math.hypot(u.posX-h.posX,u.posY-h.posY);if(T.fight&&d>u.stats.weaponRange){var near=cbNear(V.foes,u.posX,u.posY,u.stats.weaponRange+40);if(near.length){cbEngage(L,B,P,[u],near,h,B.df);continue}}
    if(d<u.stats.weaponRange-10){if(u.target!==h)cbHit(B,u,h);continue}
    if(u.ccWaitT>L.count&&!(u.nav.stuck>2))continue;u.ccWaitT=L.count+45;if(u.stats.flying){cbGo(B,u,tile(h.posX),tile(h.posY));continue}
    var f=B.df.d[u.tilePos.x][u.tilePos.y];if(f>9){var p=cbDescend(B.df,u.tilePos.x,u.tilePos.y,7);cbGo(B,u,p.x,p.y)}else cbHit(B,u,h)}},
  hunt:function(L,B,P){var us=mine(L),V=cbLook(L,B),alarm=cbIntruders(L,B,V);if(!us.length)return;var home=[],out=[];for(var i=0;i<us.length;i++)(us[i].trG?out:home).push(us[i]);
   if(home.length>=(T.packn||3)||worth(home)>=T.go){for(i=0;i<home.length;i++)home[i].trG=1;out=out.concat(home);home=[]}
   if(home.length){if(alarm.length)cbEngage(L,B,P,home,alarm,false);else if(!(B.n%5))gather(L,B,home)}
   if(!out.length)return;var c=cbCentre(out),b=null,s=-1e9;for(i=0;i<L.units.length;i++){var e=L.units[i];if(!e.active||e.team!==foe||!e.stats.miner||!cbSees(L,B,e))continue;var v=-Math.hypot(e.posX-c.x,e.posY-c.y)/96-guns(L,foe,e.posX,e.posY,320)*6;if(e.ccId===D.prey)v+=4;if(v>s){s=v;b=e}}
   if(!b){for(i=0;i<L.buildings.length;i++){e=L.buildings[i];if(e.active&&e.team===foe&&e.type.substr(0,2)==='BB'&&cbSees(L,B,e)){v=-Math.hypot(e.posX-c.x,e.posY-c.y)/96-guns(L,foe,e.posX,e.posY,320)*6;if(v>s){s=v;b=e}}}}
   D.prey=b?b.ccId:0;var o=b?null:cbFoeOre(L,B);for(i=0;i<out.length;i++){var u=out[i];if(b){var d=Math.hypot(u.posX-b.posX,u.posY-b.posY);if(d<u.stats.weaponRange-10){if(u.target!==b)cbHit(B,u,b)}else if(!(u.ccWaitT>L.count)||u.nav.stuck>2){u.ccWaitT=L.count+30;cbApproach(L,B,u,b,false)}}else if(o&&(!(u.ccWaitT>L.count)||u.nav.stuck>2)){u.ccWaitT=L.count+60;cbGo(B,u,o.x,o.y)}}},
  // vehicles stand on the fewest tiles that shut all roads and never leave them; whoever falls is replaced
  park:function(L,B,P){var us=mine(L),V=cbLook(L,B),alarm=cbIntruders(L,B,V),C=D.pk,i,j,u;if(!C||C.t<L.count-900){var l=mincut(L,B,true);C=D.pk={t:L.count,l:l.length?l:C?C.l:[]};D.pkn=C.l.length}
   var car=[],rest=[];for(i=0;i<us.length;i++){u=us[i];(u.stats.flying||u.type.substr(0,2)==='UA'||u.type.substr(0,2)==='UC'?rest:car).push(u)}
   for(j=0;j<C.l.length;j++){var p=C.l[j],b=-1,bd=1e9;for(i=0;i<car.length;i++){var d=Math.hypot(car[i].tilePos.x-p.x,car[i].tilePos.y-p.y);if(d<bd){bd=d;b=i}}if(b<0)break;u=car.splice(b,1)[0];if(bd>0&&(!(u.ccWaitT>L.count)||u.nav.stuck>2)){u.ccWaitT=L.count+45;cbGo(B,u,p.x,p.y)}else if(!bd)D.pked=(D.pked||0)+1}
   rest=rest.concat(car);if(!rest.length)return;if(alarm.length)cbEngage(L,B,P,rest,alarm,false);else if(!(B.n%5))gather(L,B,rest)},
  sit:function(L,B,P){var us=mine(L),V=cbLook(L,B),alarm=cbIntruders(L,B,V);if(!us.length)return;if(alarm.length)cbEngage(L,B,P,us,alarm,false);else if(!(B.n%5))gather(L,B,us)}};
 // a few fast units dance round the enemy base, never close enough to be shot, so that it always feels attacked
 function pest(L,B){var hb=[],i,j;for(i=0;i<L.buildings.length;i++){var b=L.buildings[i];if(b.active&&b.team===foe)hb.push(b)}var arm=[];for(i=0;i<L.units.length;i++){var u=L.units[i];if(u.active&&u.team===foe&&u.stats.weapon)arm.push(u)}for(i=0;i<hb.length;i++)if(hb[i].stats.weapon)arm.push(hb[i]);
  var near=function(l,x,y){var d=1e9;for(var q=0;q<l.length;q++)d=Math.min(d,Math.hypot(l[q].posX-x,l[q].posY-y));return d};
  for(i=0;i<L.units.length;i++){u=L.units[i];if(!u.active||u.team!==side||T.pest.indexOf(u.type.substr(0,2))<0)continue;u.ccPost=1;var danger=near(arm,u.posX,u.posY)<370,there=near(hb,u.posX,u.posY)<500;if((u.nav.path&&u.nav.path.length>1||u.nav.npath)&&!(danger&&!(u.pT>L.count))&&!(u.nav.stuck>2))continue;if(there&&!danger&&!(u.pT<L.count-60))continue;
   var bs=-1e9,bx=0,by=0;for(j=0;j<60;j++){var x=1+Math.floor(RND()*L.arena.cols),y=1+Math.floor(RND()*L.arena.rows);if(!B.df.d[x][y]||L.arena.tiles[x][y])continue;var px=(x-.5)*96,py=(y-.5)*96,h=near(hb,px,py),a=near(arm,px,py);var v=-Math.abs(h-470)-(a<430?(430-a)*4:0)-Math.hypot(px-u.posX,py-u.posY)*.3;if(v>bs){bs=v;bx=x;by=y}}if(bx){u.pT=L.count+40;cbGo(B,u,bx,by)}}}
 cbMil=function(L,B,P){if(B.s===side&&T.pest)pest(L,B);if(B.s!==side||!T.mil)return _mil(L,B,P);var V;M[T.mil](L,B,P);if(T.scout!==0){V=cbLook(L,B);if(V.eyes&&V.eyes.length)cbScouts(L,B,P,V)}if(T.until&&L.count>T.until*1380){T.mil=null;cbMil=_mil===cbMil?_mil:cbMil}};
 // the whole army stands under the front turrets
 function under(L,B){var f=null,d=1e9;for(var i=0;i<L.buildings.length;i++){var b=L.buildings[i];if(b.active&&b.team===side&&b.stats.weapon){var e=B.df.d[tile(b.stats.dockX)]?B.df.d[tile(b.stats.dockX)][tile(b.stats.dockY)]||99:99;if(e<d){d=e;f=b}}}if(f){B.fx=tile(f.stats.dockX);B.fy=tile(f.stats.dockY)}}

 // ==== transports flown by hand (T.lift), fighters all at one target (T.jets) ====
 // T.lift: who UB engineers or UA soldiers, n how many aboard, prey types of building worth taking, best first ('val' = dearest close together), sell, max flights,
 // from: not before this turn, need: a building of theirs that has to stand first, wave: take off when the first army is on its way, last: turn of the last flight
 function hyp(a,b,x,y){return Math.hypot(a-x,b-y)}
 function flat(L,B,x,y){return x>=1&&y>=2&&x<=L.arena.cols&&y<=L.arena.rows&&L.arena.tiles[x][y]===false}
 function bpos(b){return {x:b.stats.dockX,y:b.stats.dockY-96}} // the door side of the building
 function doorWorth(t){var C=T.lift,k=t.substr(0,2);if(!C.prey||C.prey==='val')return {BE:20,BC:9,BB:9,BF:11,BG:20,BH:15,BL:26,BA:0,BD:4}[k]||0;var i=C.prey.indexOf(k);return i<0?(C.rest?2:0):24-6*i}
 function lift(L,B){var C=T.lift,i,j,u,hs=[],out=[],home=[],ene=[],arm=[],k,b,n;D.fl=D.fl||0;
  for(i=0;i<L.units.length;i++){u=L.units[i];if(!u.active||u.stats.pickup)continue;k=u.type.substr(0,2);if(u.team===side){if(k==='UH')hs.push(u);else if(k===C.who&&!(u.posX<0)){if(u.l7===2)out.push(u);else home.push(u)}}else if(u.stats.weapon)arm.push(u)}
  for(i=0;i<L.buildings.length;i++){b=L.buildings[i];if(!b.active)continue;if(b.team===foe){ene.push(b);if(b.stats.weapon)arm.push(b,b)}else if(b.type.substr(3)===foe&&!b.trT){b.trT=1;D.taken++;k=b.type.substr(0,2);D.tk=D.tk||{};D.tk[k]=(D.tk[k]||0)+1;D.ev&&D.ev(L.count,'TOOK '+k);if(C.sell&&!(C.keep&&C.keep.indexOf(k)>=0))ccOrder(L,side,'sell',{g:b.ccId,u:[]})}}
  if(C.who==='UB')engout(L,out,ene,arm);else menout(L,B,out,arm,hs);
  var may=D.fl<(C.max||99)&&L.count<(C.last||1e9);
  // the flights are over: engineers are not bought again, the rest of the list goes on
  if(!may&&!D.noub&&C.who==='UB'){D.noub=1;var P0=typeof cbPlansX!=='undefined'?cbPlansX:cbPlans;P0[90]=P0[90].filter(function(z){return z.substr(0,2)!=='UB'})}
  // soldiers who fly are kept out of the army
  if(may&&C.who==='UA'){n=0;for(i=0;i<hs.length;i++)if(!hs[i].l7p)n+=C.n-hs[i].stats.contents.length;for(i=0;i<home.length;i++){if(home[i].l7===1)n--}for(i=0;i<home.length&&n>0;i++){u=home[i];if(u.l7||u.ccG)continue;u.l7=1;u.ccPost=1;n--}}
  if(!may)for(i=0;i<home.length;i++)if(home[i].l7===1){home[i].l7=0;home[i].ccPost=0}
  for(i=0;i<hs.length;i++){u=hs[i];n=u.stats.contents.length;
   if(!u.l7p){if(!may&&!n)continue;var go=home.filter(function(e){return C.who==='UB'?!e.l7h||e.l7h===u.ccId||!L.ccAll[e.l7h]:e.l7===1&&(!e.l7h||e.l7h===u.ccId||!L.ccAll[e.l7h])}).slice(0,C.n-n);
    // wait beside the camp's door
    var camp=L.findBuilding('BC_'+side,side);if(camp&&n<C.n&&!(u.l7w>L.count)){var cx=camp.stats.dockPos.x,cy=camp.stats.dockPos.y;if(Math.abs(u.tilePos.x-cx)>1||Math.abs(u.tilePos.y-cy)>1||!u.l7s){var q=[[1,0],[-1,0],[1,1],[-1,1],[0,1],[1,-1],[-1,-1]],g=null;for(j=0;j<q.length;j++)if(flat(L,B,cx+q[j][0],cy+q[j][1])){g=q[j];break}if(g){u.l7s=1;u.l7w=L.count+90;ccOrder(L,side,'move',{u:[u.ccId],g:0,x:(cx+g[0]-.5)*96,y:(cy+g[1]-.5)*96})}}}
    for(j=0;j<go.length;j++){var e=go[j];e.l7h=u.ccId;if(e.target!==u&&u.nav.landerPerc===100&&!(e.l7t>L.count)){e.l7t=L.count+24;ccOrder(L,side,'use',{u:[e.ccId],g:u.ccId,x:0,y:0})}}
    if(n&&!u.l7a)u.l7a=L.count;if(!n)u.l7a=0;
    var full=n>=C.n||n>=(C.min||2)&&!go.length&&L.count-u.l7a>(C.wait||160);
    var okt=L.count>=(C.from||0)&&(!C.need||ene.some(function(z){return z.type.substr(0,2)===C.need})||D.fl>0&&!C.always);
    if(C.wave&&D.fl===0){okt=false;for(j=0;j<B.g.length;j++){var G=B.g[j];if(G.k==='main'){var us=[];for(var z=0;z<L.units.length;z++)if(L.units[z].active&&L.units[z].ccG===G.id&&L.units[z].team===side)us.push(L.units[z]);if(us.length){var c=cbCentre(us);if(hyp(c.x,c.y,(B.ex-.5)*96,(B.ey-.5)*96)<(C.wave===true?1500:C.wave))okt=true}}}if(L.count>(C.waveMax||9000))okt=true}
    if(full&&okt){var p=comeDown(L,B,ene,arm,u,n);if(p){u.l7p=1;u.l7x=p.x;u.l7y=p.y;u.l7S=L.count;D.fl++;D.ev&&D.ev(L.count,'TAKE-OFF with '+n+' to '+p.x+','+p.y+' for '+p.w);fly(L,B,u,arm)}}}
   else if(u.l7p===1){ // on the way
    if(u.l7v&&Math.abs(u.tilePos.x-u.l7v.x)<=2&&Math.abs(u.tilePos.y-u.l7v.y)<=2)u.l7v=null,ccOrder(L,side,'move',{u:[u.ccId],g:0,x:(u.l7x-.5)*96,y:(u.l7y-.5)*96});
    if(!u.l7v&&!(u.l7r>L.count)&&hyp(u.tilePos.x,u.tilePos.y,u.l7x,u.l7y)<9&&hyp(u.tilePos.x,u.tilePos.y,u.l7x,u.l7y)>2){u.l7r=L.count+60;p=comeDown(L,B,ene,arm,u,n);if(p&&(p.x!==u.l7x||p.y!==u.l7y)){u.l7x=p.x;u.l7y=p.y;ccOrder(L,side,'move',{u:[u.ccId],g:0,x:(p.x-.5)*96,y:(p.y-.5)*96})}}
    if(!u.l7v&&Math.abs(u.tilePos.x-u.l7x)<=1&&Math.abs(u.tilePos.y-u.l7y)<=1){if(u.nav.landerPerc===100){for(j=0;j<u.stats.contents.length;j++){u.stats.contents[j].l7=2;u.stats.contents[j].l7b=0;u.stats.contents[j].l7h=u.ccId}ccOrder(L,side,'deploy',{g:u.ccId,u:[]});D.drops=(D.drops||0)+1;if(!D.at)D.at=L.count;D.ev&&D.ev(L.count,'LANDED at '+u.tilePos.x+','+u.tilePos.y);u.l7p=2;u.l7S=L.count;u.l7n=u.stats.contents.length}else if(L.count-u.l7S>900||L.arena.tiles[u.tilePos.x][u.tilePos.y]&&L.count%60<12){p=comeDown(L,B,ene,arm,u,n);if(p){u.l7S=L.count;u.l7x=p.x;u.l7y=p.y;ccOrder(L,side,'move',{u:[u.ccId],g:0,x:(p.x-.5)*96,y:(p.y-.5)*96})}}}
    else if(!(u.nav.path&&u.nav.path.length>1)&&!u.nav.npath&&L.count%36<12)ccOrder(L,side,'move',{u:[u.ccId],g:0,x:((u.l7v?u.l7v.x:u.l7x)-.5)*96,y:((u.l7v?u.l7v.y:u.l7y)-.5)*96})}
   else if(u.l7p===2){if(C.who==='UA'&&C.on){ferry(L,B,u,out,arm,ene)}else if(L.count-u.l7S>26){u.l7p=0;u.l7s=0;u.l7w=0;ccOrder(L,side,'move',{u:[u.ccId],g:0,x:(B.hx-.5)*96,y:(B.hy+1.5)*96})}}}
  if(hs.length<(D.hs||0)){D.shot=(D.shot||0)+(D.hs-hs.length);D.ev&&D.ev(L.count,'TRANSPORT LOST')}D.hs=hs.length}
 // round their fighters, if the straight way passes over any that can shoot at it
 function fly(L,B,u,arm){var g=arm.filter(function(a){return a.stats.weapon!=='laser'}),V={foes:g},e={posX:(u.l7x-.5)*96,posY:(u.l7y-.5)*96};var p=cbVia(L,V,{x:u.posX,y:u.posY,tx:u.tilePos.x,ty:u.tilePos.y},e);u.l7v=p.x===u.tilePos.x&&p.y===u.tilePos.y?null:p;var t=u.l7v||{x:u.l7x,y:u.l7y};ccOrder(L,side,'move',{u:[u.ccId],g:0,x:(t.x-.5)*96,y:(t.y-.5)*96})}
 // where to land: engineers want as many good doors as there are of them within a few steps, soldiers want miners in reach, and nobody wants guns there
 function comeDown(L,B,ene,arm,u,n){var C=T.lift,b=null,s=-1e9,x,y,i,j;var tg=[];if(C.who==='UB'){for(i=0;i<ene.length;i++){var v=ene[i].stats.isHQ?0:doorWorth(ene[i].type);if(v)tg.push({b:ene[i],v:v,p:bpos(ene[i])})}}else tg=soft(L,ene);if(!tg.length)return null;
  for(x=2;x<L.arena.cols;x++)for(y=3;y<L.arena.rows;y++){if(!flat(L,B,x,y)||!B.df.d[x][y])continue;var px=(x-.5)*96,py=(y-.5)*96,l=[];for(i=0;i<tg.length;i++){var d=hyp(tg[i].p.x,tg[i].p.y,px,py);if(d<(C.who==='UB'?420:260))l.push({w:tg[i].v*(1-d/(C.who==='UB'?520:900)),k:tg[i].b.type.substr(0,2)})}if(!l.length)continue;l.sort(function(a,c){return c.w-a.w});var v=0,nm='';for(i=0;i<l.length&&i<(C.who==='UB'?n:3);i++){v+=l[i].w;nm+=l[i].k+' '}
   for(j=0;j<arm.length;j++){var q=hyp(arm[j].posX,arm[j].posY,px,py),r=arm[j].stats.weaponRange+(arm[j].isBuilding?20:(arm[j].stats.speed||0)*(C.care||14));if(q<r)v-=(C.fear===undefined?3:C.fear)*(1.4-q/r)}if(v>s){s=v;b={x:x,y:y,s:v,w:nm}}}return b&&(C.force||s>0)?b:null}
 // engineers on the ground over there: each to the best door near him
 function engout(L,out,ene,arm){for(var i=0;i<out.length;i++){var u=out[i],g=u.l7b?L.ccAll[u.l7b]:null;if(g&&g.active&&g.team===foe&&L.count-u.l7o<140)continue;var b=null,s=-1e9;for(var j=0;j<ene.length;j++){var e=ene[j];if(e.stats.isHQ)continue;var v=(doorWorth(e.type)||1)-hyp(bpos(e).x,bpos(e).y,u.posX,u.posY)/96*4;for(var q=0;q<out.length;q++)if(out[q]!==u&&out[q].l7b===e.ccId)v-=60;if(v>s){s=v;b=e}}if(b){u.l7b=b.ccId;u.l7o=L.count;ccOrder(L,side,'use',{u:[u.ccId],g:b.ccId,x:0,y:0})}}}
 function soft(L,ene){var C=T.lift,o=[],i;if(C.at==='UD')for(i=0;i<L.units.length;i++){var e=L.units[i];if(e.active&&e.team===foe&&e.stats.miner){var hb=1;o.push({b:e,v:10+(1-e.health/1500)*4,p:{x:e.ccBox?(e.ccBox.x-.5)*96:e.posX,y:e.ccBox?(e.ccBox.y-.5)*96:e.posY}})}}
  if(!o.length)for(i=0;i<ene.length;i++)if((C.at==='UD'?['BB']:[C.at]).indexOf(ene[i].type.substr(0,2))>=0)o.push({b:ene[i],v:10,p:bpos(ene[i])});if(!o.length)for(i=0;i<ene.length;i++)if(!ene[i].stats.weapon)o.push({b:ene[i],v:5,p:bpos(ene[i])});return o}
 // soldiers on the ground: all at one miner (the hurt one first), then the next
 function menout(L,B,out,arm,hs){if(!out.length)return;var C=T.lift,grp={},i,k;for(i=0;i<out.length;i++){k=out[i].l7h||0;(grp[k]=grp[k]||[]).push(out[i])}
  for(k in grp){var us=grp[k],c=cbCentre(us),t=hs.filter(function(z){return z.ccId===+k})[0];if(t&&t.l7p===3)continue;var b=null,s=-1e9;var ene=L.buildings.filter(function(z){return z.active&&z.team===foe}),l=soft(L,ene);for(i=0;i<l.length;i++){var d=hyp(l[i].b.posX,l[i].b.posY,c.x,c.y),v=-d/96-(l[i].b.health/l[i].b.stats.maxHealth)*2;if(v>s){s=v;b=l[i].b}}
   var near=arm.filter(function(a){return !a.isBuilding&&hyp(a.posX,a.posY,c.x,c.y)<(a.stats.weaponRange||200)+80&&!cbAir(a)});
   for(i=0;i<us.length;i++){var u=us[i];if(u.l7o>L.count)continue;var g=b;if(near.length&&C.fight!==0){var bn=null,bd=1e9;for(var j=0;j<near.length;j++){d=hyp(near[j].posX,near[j].posY,u.posX,u.posY);if(d<bd){bd=d;bn=near[j]}}g=bn}if(g&&u.target!==g){u.l7o=L.count+30;ccOrder(L,side,'attack',{u:[u.ccId],g:g.ccId,x:0,y:0})}}}}
 // the transport waits beside its soldiers and takes them on before a stronger enemy is there; then the next place
 function ferry(L,B,u,out,arm,ene){var us=out.filter(function(z){return z.l7h===u.ccId}),n=u.stats.contents.length;if(!us.length&&!n){u.l7p=0;u.l7s=0;u.l7w=0;ccOrder(L,side,'move',{u:[u.ccId],g:0,x:(B.hx-.5)*96,y:(B.hy+1.5)*96});return}
  var near=cbNear(arm,u.posX,u.posY,600).filter(function(a){return !cbAir(a)}),l=soft(L,ene).filter(function(z){return hyp(z.b.posX,z.b.posY,u.posX,u.posY)<700});var flee=near.length&&cbStrength(near,us)>cbStrength(us,near)*(T.lift.brave||.8)||!l.length&&L.count-u.l7S>120||u.l7b1;
  if(flee){u.l7b1=u.l7b1||L.count;for(var i=0;i<us.length;i++)if(!(us[i].l7t>L.count)&&us[i].target!==u){us[i].l7t=L.count+24;ccOrder(L,side,'use',{u:[us[i].ccId],g:u.ccId,x:0,y:0})}if(n&&(!us.length||L.count-u.l7b1>170)){var p=comeDown(L,B,ene,arm,u,n);if(p){for(i=0;i<us.length;i++)us[i].l7h=0;u.l7b1=0;u.l7p=1;u.l7x=p.x;u.l7y=p.y;u.l7S=L.count;D.ev&&D.ev(L.count,'FLY ON with '+n+' to '+p.x+','+p.y);fly(L,B,u,arm)}else if(L.count-u.l7b1>400){u.l7b1=0}}}}
 // fighters: all of them at the first kind on the list that stands, the weakest one of it. n: how many go together, care: turrets and rockets keep them away
 cbWing=function(L,B,P){if(B.s!==side||!T.jets)return _wing(L,B,P);var C=T.jets,l=[],i,e,k;for(i=0;i<L.units.length;i++){e=L.units[i];if(e.active&&e.team===side&&e.stats.boomerang)l.push(e)}var r=l.filter(function(u){return !u.target&&u.weaponPayload>=u.stats.maxWeaponPayload&&u.stats.home.active});
  if(r.length&&r.length>=Math.min(l.length,C.n||4)&&l.length>=(C.first||1)){var b=null;for(k=0;k<C.at.length&&!b;k++){var s=-1e9,O=C.at[k].charAt(0)==='U'?L.units:L.buildings;for(i=0;i<O.length;i++){e=O[i];if(!e.active||e.team!==foe||e.type.substr(0,2)!==C.at[k])continue;var g=0;for(var q=0;q<L.units.length;q++){var a=L.units[q];if(a.active&&a.team===foe&&a.stats.weapon&&a.stats.weapon!=='laser'&&hyp(a.posX,a.posY,e.posX,e.posY)<420)g+=a.stats.cost/1200}for(q=0;q<L.buildings.length;q++){a=L.buildings[q];if(a.active&&a.team===foe&&a.stats.weapon&&hyp(a.posX,a.posY,e.posX,e.posY)<420)g+=1.5}if(C.care&&g>C.care*r.length)continue;var v=-e.health-g*400-hyp(e.posX,e.posY,r[0].posX,r[0].posY)*.15;if(e.stats.miner&&e.ccId===D.jet)v+=600;if(v>s){s=v;b=e}}}
   if(b){D.jet=b.ccId;D.sort=(D.sort||0)+1;D.ev&&D.ev(L.count,r.length+' FIGHTERS AT '+b.type.substr(0,2)+' '+Math.round(b.health));for(i=0;i<r.length;i++)cbHit(B,r[i],b)}}
  if(typeof cbStrikeThink==='function')cbStrikeThink(L,B,P,cbLook(L,B))};
 cbBrainRun=function(L,B){if(B.s!==side)return _run(L,B);if(!D.on){D.on=1;base()}if(T.turn)T.turn(L,B,D);if(B.n%12===5){if(T.eng!==undefined)engineers(L,B);if(T.load)drop(L,B);if(T.lift)lift(L,B);if(T.army==='turrets')under(L,B);if(T.gate)gate(L,B);if(T.fwd&&(!T.fwdT||L.count<T.fwdT*1380))ahead(L,B)}return _run(L,B)};
 return D})`;
module.exports=BOT;
