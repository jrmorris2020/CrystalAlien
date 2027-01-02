// Ways to beat the computer, for the simulated person in bot.js.
// plan: what to own, in order ("BD6" = six turrets; the types are the game's: BB power plant, BC training camp, BD turret, BE vehicle factory, BF radar,
//   BG technology centre, BH satellite, BL driller, UA soldier, UB engineer, UC jet trooper, UD miner, UE Trike, UF ClawTank, UG Speeder, UH transport,
//   UP Switch Fighter, UR Reaper, US scout)
// where: places of buildings (creep = as near to the enemy headquarters as allowed, ring = round the crystals, foeore = at the enemy's crystals, cut = closing all roads)
// P: changes to the commander's habits. mil, go, pack: armies led in other ways. eng, load, pest: engineers on foot, engineers by air, one fast unit as a bait
// lift: a transport flown by hand: who and how many, which buildings the engineers take (best first), how many flights
// jets: all fighters at the first kind on that list that stands
// prey: the building all of them go for first. fwd: the garrison stands that far forward (big map). gate: camps and power plants shut the roads into the base
const late=t=>({wave0:t*1380,waveGap:300,raid:0});
module.exports={
 // for comparison: the same commander without a trick
 honest:{},
 // the clip: turrets step towards the enemy headquarters, miners behind them, then a few fighters to finish it
 creep:{plan:['BB1','UD2','BC1','UD3','BB2','BD2','UD4','BD6','BE1','UE5','BF1','BB3','BD8','UF5','BD12','BB5'],where:{BD:'creep',BB:['home','creep','home']},P:late(3.5),army:'turrets',only:3.2},
 creepeng:{plan:['BB1','UD2','BC1','UD3','BB2','BD2','UD4','UB1','BD5','UB2','BE1','UE5','BB3','BF1','BD8','UB3','UF5','BD12','BB5'],where:{BD:'creep',BB:['home','creep','home']},P:late(3.5),army:'turrets',only:3.2,eng:1,sell:true},
 // turrets round the crystals in the middle, then an ordinary army with all the money
 ring:{plan:['BB1','UD2','BC1','UD3','BB2','BD2','UD4','BD4','BE1','BF1','BB3','BD6','UF5','UE3','UA5','UG2','BG1'],where:{BD:'ring'}},
 // turrets on the crystals the enemy lives from
 starve:{plan:['BB1','UD2','BC1','UD3','BB2','BD3','UD4','BD6','BE1','BF1','BB3','UF5','UE3','UA5'],where:{BD:'foeore',BB:['home','creep','home']}},
 // turrets first of all, before the third miner
 fastcreep:{plan:['BB1','BC1','UD2','BB2','BD3','UD3','BD6','UD4','BE1','UE5','BB3','BD9','BF1','UF5','BD12','BB5'],where:{BD:'creep',BB:['home','creep','home']},P:late(3),army:'turrets',only:3.2},
 // everybody runs at the headquarters and shoots at nothing else, as soon as there are so many dollars of them
 stormA:{plan:['BB1','UD2','BC1','BE1','UE5','BF1','UF5','UD3','BB2','UR3','UD4'],mil:'hq',go:1800,P:{raid:0}},
 stormB:{plan:['BB1','UD2','BC1','UD3','BE1','BF1','UF3','UD4','UF5','UR3','BB2','UE5'],mil:'hq',go:4000,P:{raid:0}},
 stormC:{plan:['BB1','UD2','BC1','UD3','BE1','BF1','UD4','UF5','UR3','BB2','UE5','UA5','UG2'],mil:'hq',go:7500,P:{raid:0}},
 stormfoot:{plan:['BB1','BC1','UD2','UA5','UD3','UA5','BB2','BC2'],mil:'hq',go:1000,pack:600,P:{raid:0}},
 // Trikes after the miners, all game long
 hunt:{plan:['BB1','UD2','BC1','BE1','UE3','UD3','UE5','BF1','UD4','UF5','BB2','UR3'],mil:'hunt',packn:3,go:1300,P:{raid:0}},
 hunt2:{plan:['BB1','BC1','UD2','BE1','UE5','UD4','BF1','BB2','UF5','UR3'],mil:'hunt',packn:2,go:900,P:{raid:0}},
 // engineers as early as they come, with nothing else
 engrush:{plan:['BB1','UD2','BC1','UB3','UD3','BB2','UB5','UD4','BE1','BF1','UF5','UE5','BB3'],eng:1,sell:true,P:{raid:0}},
 engrushkeep:{plan:['BB1','UD2','BC1','UB3','UD3','BB2','UB5','UD4','BE1','BF1','UF5','UE5','BB3'],eng:1,P:{raid:0}},
 // the driller as soon as money allows
 drill:{plan:['BB1','UD2','BC1','BE1','BF1','BL1','UD3','BL2','UF2','UD4','UF5','BD1','BB2','UR3','UE3','UG2'],P:{raid:0,dig:2}},
 // sit behind turrets, get rich, then go
 turtle:{plan:['BB1','UD2','BC1','UD3','BB2','BD2','UD4','BD4','BE1','BF1','BL1','BD6','BB3','UF5','BL2','BG1','UR3','UP2','UG4','BH1','BB4','UE5','BD8','UC5','UA5'],P:{wave0:9*1380,wave:12000,raid:0,dig:2}},
 // the superweapon, again and again
 strikes:{plan:['BB1','UD2','BC1','UD3','BB2','BD2','UD4','BE1','BF1','BD3','BG1','BB3','BH1','BD5','BB4','UF3','BL1','BD6','UF5'],P:{wave0:1e9,raid:0}},
 // nothing but wings
 wings:{plan:['BB1','UD2','BC1','UD3','BF1','UG2','UD4','BD1','BB2','BE1','BG1','UG4','UP2','UC5','BD3','BB3'],taste:{UF:0,UA:0,UE:0,UG:12,UR:0,UC:12,UP:15},P:{raid:0}},
 // close all roads with buildings, live behind them, win from the air and with the superweapon
 wall:{plan:['BB1','UD2','BC1','UD3','BB2','BB3','BD1','UD4','BB4','BD4','BB6','BF1','BD5','UG2','BG1','UP2','BH1','BD7','UG4','UC5','BE1','UF5'],where:{BD:'cut',BB:['home','home','cut']},mil:'sit',until:9,taste:{UF:4,UA:2,UE:0,UG:12,UR:2,UC:12,UP:14},P:{raid:0,wave0:9*1380,dig:0}},
 walldrill:{plan:['BB1','UD2','BC1','UD3','BB2','BB3','BD1','UD4','BB4','BD4','BB5','BE1','BF1','BL1','BD5','BL2','BG1','UF5','BH1','UR3','UP2','UG4','UC5','BD8'],where:{BD:'cut',BB:['home','home','cut']},mil:'sit',until:8,P:{raid:0,wave0:8*1380,dig:2}},
 // the same close to home
 wallnear:{plan:['BB1','UD2','BC1','BB2','BB3','UD3','BB4','BD2','UD4','BD4','BF1','BE1','UG2','BG1','UP2','BH1','BL1','UG4','UF5','BD7','UC5'],where:{BD:'cut',BB:['home','cut']},wallAt:[3,.5],mil:'sit',until:9,taste:{UF:4,UA:2,UE:0,UG:12,UR:2,UC:12,UP:14},P:{raid:0,wave0:9*1380,dig:2}},
 // the same with parked vehicles: Trikes, then ClawTanks, on the fewest tiles that shut all roads, growth behind them
 park:{plan:['BB1','BC1','UD3','BE1','UE5','UD4','UR3','BF1','BL1','UF2','BB2','BL2','BG1','UF5','BD2','UG2','BB3','BH1','UP2','UG4','BD4','BB4','UC5'],mil:'park',wallAt:[4,1.1],until:10,P:{raid:0,wave0:10*1380,dig:2}},
 // and on the enemy's side of the map
 parkfar:{plan:['BB1','BC1','UD3','BE1','UE5','UR3','UD4','BF1','UF3','BL1','BB2','BL2','BG1','UF5','BD2','UG2','BB3','BH1','UP2','UG4','BD4','BB4','UC5'],mil:'park',wallAt:[6,2.5],until:10,P:{raid:0,wave0:10*1380,dig:2}},
 // one or two scouts or Trikes keep the enemy base in alarm all the time, so its army never leaves
 pester:{plan:['BB1','UD2','BC1','US2','UD3','BE1','BF1','BL1','UD4','UF2','BL2','UF5','BB2','UR3','UA5','BG1','UP2','UG2','BD2','BB3'],pest:['US'],P:{raid:0,dig:2}},
 pestere:{plan:['BB1','UD2','BC1','UD3','BE1','UE2','BF1','BL1','UD4','UF2','BL2','UF5','BB2','UR3','UA5','BG1','UP2','UG2','BD2','BB3'],pest:['UE'],P:{raid:0,dig:2}},
 // money first: four miners and both drillers as soon as they can be had. The pester trick without the dance
 boom:{plan:['BB1','UD2','BC1','US2','UD3','BE1','BF1','BL1','UD4','UF2','BL2','UF5','BB2','UR3','UA5','BG1','UP2','UG2','BD2','BB3'],P:{raid:0,dig:2}},
 // only flyers, and all of them at the headquarters, past everything
 airhq:{plan:['BB1','UD2','BC1','UD3','BF1','UC3','UD4','BG1','UG2','UP2','BD1','BB2','UC5','UG4','BE1','BL1','BD3','BB3'],taste:{UF:0,UA:0,UE:0,UG:12,UR:0,UC:12,UP:15},mil:'hq',go:5000,pack:2500,P:{raid:0,dig:1}},
 // flyers after the miners
 airhunt:{plan:['BB1','UD2','BC1','UD3','BF1','UC3','UD4','BG1','UP2','BD1','BB2','UC5','UG4','BE1','BL1','UF3','BD3','BB3','UF5'],taste:{UF:3,UA:0,UE:0,UG:12,UR:0,UC:12,UP:15},mil:'hunt',go:1500,packn:3,P:{raid:0,dig:1}},
 // engineers by transport into the middle of the enemy base; what they take is sold at once
 engdrop:{plan:['BB1','UD2','BC1','UD3','BE1','BF1','UF2','BD1','UD4','UF4','BB2','BD2','UF5','BL1','BD3','BG1','UB5','UH2','BB3','UE3','UR3','UC3','BD4','UB5'],load:5,sell:true,P:{raid:0,dig:1,wave0:9000}},
 // cheap soldiers without a single ClawTank, all of them on the way before the enemy has a vehicle. The search found it, and it used to win nine matches in ten
 rush:{plan:['BB1','UF4','BC1','UD3','UA2','UG2','UC1','BE1','US2','UF5','BF2','UP2','UE1','UF2','UD4','BG1','UA2','BD1','UR1','UA5','UD2','UP3','UE3','BD1','UC2','BB2','UD6','UC3','BD2','BB3','BH1','BB4','BD4'],taste:{UF:0,UA:8,UE:6,UG:12,UR:9,UC:6,UP:12},P:{keep:.16,early:1000,fear:.9,near:.7},army:'turrets',go:2600,packn:4},
 // turrets at home first, then crystals, and one big army at the end
 bank:{plan:['BB1','UF4','BC1','UD3','BD1','UA4','BD3','UD4','BB2','BD6','UA5','BE1','BB3','BF1','BL1','BG1','UF5','BD8','BL2','UP2','UR3','UE5','UG4','BH1','UC5','BB5','BD12'],taste:{UF:10,UA:7,UE:6,UG:9,UR:9,UC:6,UP:12},P:{raid:0,wave0:16000,wave:9000,odds:1.4}},
 // for the big map (Skirmish Map 5): the second headquarters before anything else
 base2:{plan:['BB1','BC1','UD4','UA3','BA2','UD6','BE1','US1','UA5','BD1','BF1','UF3','UR2','UF5','BB2','BG1','BD3','UE5','UC3','BB3','BD4','BH1','UP2','UG2'],P:{raid:0}},
 // three engineers by transport to the enemy's landing strip: taken, sold, and he has no ClawTanks for a while. Until 28 December 2026 the strip
 // of map 5 stood there from the start, and so it does in the numbers in balance-notes.md for this trick and the next
 stripair:{prey:'BF',load:3,sell:true,plan:['BB1','BC1','UB3','UH1','UD4','UA4','UB3','BE1','UR2','US1','UF5','BB2','UE5','BL1','BG1','BA2','UD6','UC3','BD2','UP2','UG2','BD4','BB3','BH1'],P:{}},
 // the first soldiers, Reapers and ClawTanks all at the landing strip, about minute 1.6, shooting at nothing else on the way; then like Hard
 striptank:{prey:'BF',mil:'hq',go:4500,pack:2500,plan:['BB1','BC1','UD4','UA5','BE1','UR3','UF5','UE5','BE1','UR2','US1','UF5','BB2','UE5','BL1','BG1','BA2','UD6','UC3','BD2','UP2','UG2','BD4','BB3','BH1'],P:{}},
 // and the same at the training camp
 tankcamp:{prey:'BC',mil:'hq',go:4500,pack:2500,plan:['BB1','BC1','UD4','UA5','BE1','UR3','UF5','UE5','BE1','UR2','US1','UF5','BB2','UE5','BL1','BG1','BA2','UD6','UC3','BD2','UP2','UG2','BD4','BB3','BH1'],P:{}},
 // the same order without that attack, to compare
 striphome:{plan:['BB1','BC1','UD4','UA5','BE1','UR3','UF5','UE5','BE1','UR2','US1','UF5','BB2','UE5','BL1','BG1','BA2','UD6','UC3','BD2','UP2','UG2','BD4','BB3','BH1'],P:{}},
 // for map 4, found by the search: an early strip, wings and ClawTanks, everybody stays at home until minute 9
 jump:{"plan":["BB1","UF4","BC1","UD3","UA2","UG2","UC1","BE1","UF5","BF2","BD2","UP2","UE1","UF2","UD4","BG1","UA2","BD1","UR1","UA5","UD2","UP3","UE3","BD1","UC2","US2","BB2","UD6","UC3","BD2","BB3","BH1","BB4","BD4"],"taste":{"UF":0,"UA":8,"UE":6,"UG":0,"UR":9,"UC":6,"UP":12},"P":{"keep":0.16,"early":1000,"fear":0.9,"near":0.7},"army":"turrets","go":2600,"packn":4,"where":{"BD":"ring"},"mil":"sit","sell":true,"until":9},
 // the strongest honest ways the searches came up with: ClawTanks with Speeders, Reapers, and nothing but ClawTanks as fast as they come
 mix:{plan:['BB1','UF4','BC1','UD3','UC1','BE1','US2','UF5','BF1','UG2','--','UP2','UE1','UF2','UD4','BG1','UA2','UR1','UA5','UE5','BD1','UD2','BB2','UC3','BD2','BB3','BH1','BB4','BD4','UC2'],taste:{UF:10,UA:8,UE:6,UG:12,UR:9,UC:6,UP:12}},
 reapers:{plan:['BB1','UF4','BC1','UD3','UC1','BE1','UR1','US2','BF1','UF2','UD4','UR3','UA2','UA5','UF5','UE5','--','BD1','UD2','UG2','BB2','BG1','UC3','BD2','BB3','BH1','BB4','BD4','UP2','UC2'],taste:{UF:10,UA:8,UE:6,UG:6,UR:14,UC:6,UP:7}},
 tanks:{plan:['BB1','UF4','BC1','UD3','UC1','BE1','US2','UF5','UF5','BF1','UG2','UP2','UE1','UA2','UA5','UF5','UE5','BD1','UD2','UG2','BB2','BG1','UC3','BD2','BB3','BB3','BH1','BB4','BD4','UP2','UC2'],taste:{UF:10,UA:7,UE:6,UG:9,UR:9,UC:6,UP:12},P:{grow:285}},
 // Lunatic's own way 24 for map 5, played by the person, to compare
 own24:{plan:['BB1','BC1','UD4','UA5','!!','BE1','UR3','UE4','!!','BF1','US1','UF3','!!','BA2','UD6','UF5','BB2','BL1','BG1','BL2','BD2','UE5','UC3','UP2','UG2','BD4','BB3','BH1'],taste:{UF:14,UA:8,UE:6,UG:6,UR:0,UC:8,UP:7},P:{wD:13,raid:6325,hold:0.58}},
 // two engineers right after the camp, flown out by the first transport: camp and power plant at about second 60, sold; then own24
 engtwo:{lift:{who:'UB',n:2,min:2,sell:true,max:1,prey:['BC','BB','BE','BF']},plan:['BB1','BC1','UB2','UD4','UA5','!!','BE1','UR3','UE4','!!','BF1','US1','UF3','!!','BA2','UD6','UF5','BB2','BL1','BG1','BL2','BD2','UE5','UC3','UP2','UG2','BD4','BB3','BH1'],taste:{UF:14,UA:8,UE:6,UG:6,UR:0,UC:8,UP:7},P:{wD:13,raid:6325,hold:0.58}},
 // three engineers, all aboard: factory, camp and power plant; then own24
 engthree:{lift:{who:'UB',n:3,min:3,sell:true,max:1,prey:['BE','BC','BB','BF']},plan:['BB1','BC1','UB3','UD4','UA5','!!','BE1','UR3','UE4','!!','BF1','US1','UF3','!!','BA2','UD6','UF5','BB2','BL1','BG1','BL2','BD2','UE5','UC3','UP2','UG2','BD4','BB3','BH1'],taste:{UF:14,UA:8,UE:6,UG:6,UR:0,UC:8,UP:7},P:{wD:13,raid:6325,hold:0.58}},
 // own24 with five soldiers flown to the miners, once
 landmen:{lift:{who:'UA',n:5,at:'UD',max:1,fight:0},plan:['BB1','BC1','UD4','UA5','!!','BE1','UR3','UE4','!!','BF1','US1','UF3','!!','BA2','UD6','UF5','BB2','BL1','BG1','BL2','BD2','UE5','UC3','UP2','UG2','BD4','BB3','BH1'],taste:{UF:14,UA:8,UE:6,UG:6,UR:0,UC:8,UP:7},P:{wD:13,raid:6325,hold:0.58}},
 // Lunatic's own way 20 for map 4, played by the person, to compare
 own20:{plan:['BB1','BC1','UD3','UA4','!!','BE1','--','UR3','UA5','UE3','!!','BF1','US1','UF5','UG2','UD4','BG1','UE5','BD1','UD2','BB2','UC3','BD2','BB3','BH1','BB4','BD4','UC2','BL1','UP2','BL2'],taste:{UF:15,UA:1,UE:6,UG:6,UR:2,UC:6,UP:7},P:{wave:3347,few:932,waveGap:950,counter:0.86,dK:0.44,fear:1.24,dN:0.52,odds:1.09}},
 // own20 with the strip as far forward as allowed and two fighters at power plants
 jetpower:{plan:['BB1','BC1','UD3','UA4','!!','BF1','UG2','BE1','--','UR3','UA5','UE3','!!','BF1','US1','UF5','UG2','UD4','BG1','UE5','BD1','UD2','BB2','UC3','BD2','BB3','BH1','BB4','BD4','UC2','BL1','UP2','BL2'],taste:{UF:15,UA:1,UE:6,UG:6,UR:2,UC:6,UP:7},P:{wave:3347,few:932,waveGap:950,counter:0.86,dK:0.44,fear:1.24,dN:0.52,odds:1.09},jets:{at:['BB','BC','BA'],n:2},where:{BF:'creep'}},
 // the same at miners
 jetmine:{plan:['BB1','BC1','UD3','UA4','!!','BF1','UG2','BE1','--','UR3','UA5','UE3','!!','BF1','US1','UF5','UG2','UD4','BG1','UE5','BD1','UD2','BB2','UC3','BD2','BB3','BH1','BB4','BD4','UC2','BL1','UP2','BL2'],taste:{UF:15,UA:1,UE:6,UG:6,UR:2,UC:6,UP:7},P:{wave:3347,few:932,waveGap:950,counter:0.86,dK:0.44,fear:1.24,dN:0.52,odds:1.09},jets:{at:['UD','BB','BA'],n:2},where:{BF:'creep'}},
 // the same at the headquarters
 jethq:{plan:['BB1','BC1','UD3','UA4','!!','BF1','UG2','BE1','--','UR3','UA5','UE3','!!','BF1','US1','UF5','UG2','UD4','BG1','UE5','BD1','UD2','BB2','UC3','BD2','BB3','BH1','BB4','BD4','UC2','BL1','UP2','BL2'],taste:{UF:15,UA:1,UE:6,UG:6,UR:2,UC:6,UP:7},P:{wave:3347,few:932,waveGap:950,counter:0.86,dK:0.44,fear:1.24,dN:0.52,odds:1.09},jets:{at:['BA'],n:2},where:{BF:'creep'}},
 // the same with the Technology Centre right after, four fighters at the headquarters
 jetfour:{plan:['BB1','BC1','UD3','UA4','!!','BF1','UG2','BG1','UG4','BE1','--','UR3','UA5','UE3','!!','BF1','US1','UF5','UG2','UD4','UE5','BD1','UD2','BB2','UC3','BD2','BB3','BH1','BB4','BD4','UC2','BL1','UP2','BL2'],taste:{UF:15,UA:1,UE:6,UG:6,UR:2,UC:6,UP:7},P:{wave:3347,few:932,waveGap:950,counter:0.86,dK:0.44,fear:1.24,dN:0.52,odds:1.09},jets:{at:['BA'],n:4},where:{BF:'creep'}},
};
