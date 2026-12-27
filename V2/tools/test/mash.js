// Random taps on the keys of the debug mode, free placing and long runs in between, 160 steps: any errors, and does everything still
// belong to the right side?  SEED=3 node browser.js /tmp/t mash.js      MIS=10: in that mission instead of a skirmish
module.exports=async h=>{const {w,cc,ev,f}=h;const SEED=+(process.env.SEED||1),MIS=+(process.env.MIS||0);await w(2500);await cc('code','beeblebrox');
if(MIS)await h.mission(MIS,2);else{await cc('sk',SEED%2?'good':'evil',SEED%4,SEED%4,undefined,SEED+50);await h.until(s=>s.mode==='battle')}await w(500);await cc('freeze',true);
const out=await ev(async([seed,mis])=>{let r=seed*7919+13;const R=n=>{r=(r*16807)%2147483647;return r%n};const G=()=>P.root.panel.game,log=[],cnt={};let made=0,swaps=0,t0=performance.now(),turns=0,ends=0;const bad=new Set();
 const check=m=>{const g=G(),L=g.level;const b=(c,t)=>{if(!c)bad.add(m+': '+t)};b(g.team!==g.oppo,'team');for(const u of L.units)if(u.active){b(u.friend===(u.team===g.team),'friend '+u.type);b(isFinite(u.posX)&&isFinite(u.posY),'pos '+u.type);b(!!u.ccC===!!(L.ccB[u.team]&&L.ccB[u.team].yard)||mis,'ccC '+u.type);if(!u.friend)b(u.hal,'hal '+u.type)}for(const u of L.buildings)if(u.active)b(u.friend===(u.team===g.team),'friend '+u.type);
  b(isFinite(L.cash)&&isFinite(L.cashOppo),'cash');b(!L.ccB[g.team],'brain on my side');if(!mis){b(L.ccB[g.oppo],'no brain');b(L.ccEye[g.team].seen&&L.ccEye[g.oppo].seen,'eyes');b(L.ccB[g.oppo].s===g.oppo,'brain side')}b(g.hud.MC._currentframe===(g.team==='good'?1:2),'panel frame');
  const C=L.construction;for(const o of [C.constructingBuilding,C.constructingUnit])if(o){b(o.type.slice(3)===g.team||mis,'builds for '+o.type);b(o.progress>=0&&o.progress<=o.constructionTime,'progress')}};
 const tap=(x,y)=>{P.root.PX=x;P.root.PY=y;const c=G().level.control;c.ccDown(x,y);c.ccUp(x,y)};
 for(let k=0;k<160&&performance.now()-t0<45000;k++){const L=G().level;if(!L.active){ends++;{log.push('over at '+L.count+' '+(L.victory?'won':'lost')+' as '+G().team);if(mis)break;G().currentLevel--;G().levelUp();continue}}
  const a=R(10);cnt[a]=(cnt[a]||0)+1;try{
  if(a<2){tap(574,372);swaps++}else if(a===2)tap(518,372);
  else if(a<6){if(!L.ccStop)tap(518,372);L.handle();const C=G().level.construction,l=C.ccAct.filter(o=>o.active);const o=l[R(l.length)];if(o&&P.root.ccDbLift(C,o)){const z=L.arena;const s=C.buildingSite;const x=1+R(z.cols),y=1+R(z.rows);s.tilePos.x=x;s.tilePos.y=y;s.valid=s.fits(L,G().team,x,y);if(s.breakGround()){made++}else s.destroy();delete C.buildingSite}L.handle()}
  else if(a===6){const C=L.construction,l=C.ccAct;if(l.length&&!L.ccStop){C.ccPress(l[R(l.length)])}}
  else{if(L.ccStop)tap(518,372);const n=20+R(400);for(let i=0;i<n&&G().level.active;i++){G().level.handle();turns++}}
  G().hud.handle();for(let i=0;i<2;i++)G().level.active&&G().level.handle();check('after '+a)}catch(e){bad.add('EXC '+a+' '+e.message+' '+(e.stack||'').split('\n')[1])}
  if(k%8===0)await new Promise(r=>setTimeout(r))}
 const L=G().level;return JSON.stringify({made,swaps,turns,ends,cnt,bad:[...bad].slice(0,12),log:log.slice(0,5),units:L.units.length,blds:L.buildings.length,ms:Math.round(performance.now()-t0)})},[SEED,MIS]);console.log('seed',SEED,'mission',MIS,out)};
