// is everything that is in the battle also on the screen, and nothing else? Lost buildings nobody has looked at again count as there,
// and enemies in dim ground may not be drawn. Five matches between two computers, looked at every 250 turns
module.exports=async h=>{const {w,ev,cc}=h;await w(2500);let bad=0,looks=0;
for(const [side,map,lv,lv2,seed,total] of [['good',0,2,2,777,9000],['evil',1,3,2,778,9000],['good',2,2,3,779,9000],['evil',3,3,3,780,9000],['good',4,2,3,781,16000]]){await cc('sk',side,map,lv,lv2,seed);await h.until(s=>s.mode==='battle'&&+s.level===41+map);await cc('freeze',true);
 for(let t=0;t<total;t+=250){const r=await cc('ticks',250);const o=await ev(()=>{P.frame();P.draw();const L=P.root.panel.game.level,A=L.arena.MC,o=[];
   for(const [n,l] of [['unit',L.units],['building',L.buildings],['weapon',L.weapons]]){const there=A.$c.filter(c=>c.$n&&c.$n.startsWith(n==='weapon'?'weapon':n+'_')),want=l.filter(u=>u&&u.active!==false&&u.MC).map(u=>u.MC);if(n==='building'&&L.ccFog)for(const g of L.ccFog[P.root.panel.game.team].gh)if(g.MC)want.push(g.MC);const lost=want.filter(m=>!A.$c.includes(m)).length,extra=there.filter(c=>!want.includes(c)).length;if(lost||extra)o.push(n+' lost '+lost+' extra '+extra)}
   if(L.ccFog&&L.active&&!L.arena.shroud.all)for(const u of L.units.concat(L.buildings))if(u.active&&u.MC._visible&&!P.root.ccSpot(L,P.root.panel.game.team,u))o.push(u.type+' shown in the dark');
   const dead=A.$c.filter(c=>c.$gone).length;if(dead)o.push('dead clips '+dead);for(let i=1;i<A.$c.length;i++)if(A.$c[i].$d<A.$c[i-1].$d){o.push('out of order');break}if(L.arena.shroud&&L.arena.shroud.MC&&!A.$c.includes(L.arena.shroud.MC))o.push('no fog');return o.join(', ')+(L.active?'':' over')});looks++;
  if(o.replace(' over','')){bad++;if(bad<9)console.log(side,'map',map+1,'turn',t+250,o)}if(/over$/.test(o)||/over/.test(r))break}
 console.log('map',map+1,'clips',await ev(()=>P.clips.length),'errors',await ev(()=>P.errors.length))}
console.log(looks+' looks, '+bad+' with something wrong')}
