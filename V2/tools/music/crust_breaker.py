"""Crust Breaker: E minor with the F of the hive in it, 132 beats a minute, 96 bars."""
from band import *
S=Song('Crust Breaker',132,96,seed=11)
STR=[('hp',70),(350,-1.5,.8),(3000,1.5,.7)]
co=S.part('Celli Spic',2,(0,1,2,3,4,5),lufs=-21.5,pan=.32,send=-12,eq=[('hp',55),(300,-1.5,.8),(2600,3,.8)],comp=(-24,2,8,120))
vo=S.part('Violas Spic',1,(0,1,2,3,4,5),lufs=-23.5,pan=.12,send=-11,eq=[('hp',140),(2800,2.5,.8)])
bo=S.part('Basses Spic',3,(0,1,2,3,4,5),lufs=-22.5,pan=.4,send=-13,eq=[('hp',34),(90,1.5,.8),(1800,3,.8)])
no=S.part('Violins Spic',0,(0,1,2,3,4,5),lufs=-21.5,pan=-.38,send=-11,eq=[('hp',190),(3500,1.5,.8)])
vs=S.part('Violins Sus',4,lufs=-22.5,pan=-.3,send=-10,eq=[('hp',180),(2800,1.5,.8)],width=1.2)
as_=S.part('Violas Sus',5,lufs=-25,pan=.1,send=-10,eq=[('hp',120)])
cs=S.part('Celli Sus',6,lufs=-23.5,pan=.3,send=-11,eq=[('hp',50),(1800,2,.8)])
bs=S.part('Basses Sus',7,lufs=-23.5,pan=.38,send=-13,eq=[('hp',32)])
vt=S.part('Violins Trem',8,lufs=-24,pan=-.32,send=-10,eq=[('hp',200),(4200,2,.8)])
at=S.part('Violas Trem',9,lufs=-26,pan=.1,send=-10,eq=[('hp',130)])
ct=S.part('Celli Trem',10,lufs=-25,pan=.3,send=-11,eq=[('hp',50)])
ho=S.part('Horns',16,(0,1,2),lufs=-19.0,pan=-.22,send=-9.5,eq=[('hp',90),(320,-2,.9),(1500,2.5,.8)],comp=(-24,2,15,150))
hs=S.part('Horns Stac',17,(0,3,4),lufs=-22,pan=-.2,send=-9.5,eq=[('hp',90),(1500,2,.8)])
tb=S.part('Trombones',18,(0,1,2),lufs=-20.0,pan=.2,send=-11,eq=[('hp',60),(300,-1.5,.9),(2200,2.5,.8)],comp=(-24,2,12,150))
bt=S.part('Trombones Stac',19,(0,3,4),lufs=-21,pan=.2,send=-11,eq=[('hp',55),(2200,3,.8)])
tu=S.part('Tuba',20,lufs=-23,pan=.24,send=-12,eq=[('hp',34)])
tp=S.part('Trumpets',22,(0,1,2),lufs=-19.5,pan=.06,send=-10,eq=[('hp',170),(2600,1.5,.8)],comp=(-24,2,10,150))
ts=S.part('Trumpets Stac',23,(0,3,4),lufs=-22.5,pan=.06,send=-10,eq=[('hp',170)])
gp=S.part('Power',24,lufs=-19.5,pan=0,send=-24,eq=[('hp',85),(420,-2,.9),(2600,1.5,.8)],width=1.15)
gc=S.part('Chug',25,(0,1),lufs=-18.5,pan=0,send=-26,eq=[('hp',80),(130,2,1),(420,-2,.9)],width=1.15)
gl=S.part('Lead',26,lufs=-21.5,pan=-.12,send=-12,eq=[('hp',200),(2400,1.5,.8)])
ba=S.part('Bass',33,(0,1),lufs=-19.5,pan=0,send=-32,eq=[('hp',34),(85,2,1),(300,-2,.9)],comp=(-26,4,10,90))
kit=S.part('Kit',0,drum=True,lufs=-15.5,send=-19,eq=[('hp',30)],comp=(-14,2.5,18,90))
war=S.part('War',1,drum=True,lufs=-17.0,send=-12,eq=[('hp',28),(70,1.5,.9),(300,-2,.8)])
met=S.part('Metal',2,drum=True,lufs=-25,send=-9,pan=.35,eq=[('hp',180)])
cym=S.part('Cymbals',3,drum=True,lufs=-20.5,send=-12,eq=[('hp',90)])
hiv=S.part('Hive Perc',4,drum=True,lufs=-21.5,send=-12,pan=-.12)
dc=S.part('Didge Calls',5,drum=True,lufs=-23,send=-10,pan=.45,eq=[('hp',45)])
mk=S.part('Mars Kit',8,drum=True,lufs=-23,send=-12,eq=[('hp',30)])
fx=S.part('Mars FX',9,drum=True,lufs=-26,send=-11,pan=-.4)
ti=S.part('Timpani',47,(0,),lufs=-20.5,send=-11,pan=-.1,eq=[('hp',45)])
tr=S.part('Timp Roll',47,(1,),lufs=-23,send=-11,pan=-.1,eq=[('hp',45)])
dr=S.part('Drone',48,lufs=-24,send=-14,eq=[('hp',28)])
hz=S.part('Haze',49,lufs=-29,send=-12,pan=-.2)
be=S.part('Bell',50,lufs=-26,send=-8,pan=.5)
wi=S.part('Wind',51,lufs=-33,send=-16)
dg=S.part('Didge',64,(0,1),lufs=-22.5,send=-13,pan=-.18,eq=[('hp',45),(700,2.5,.8)])
gs=S.part('Glass',65,lufs=-31,send=-8,pan=.3)
ps=S.part('Psaltery',66,lufs=-25.5,send=-8,pan=-.3,eq=[('hp',300),(3500,-2,.8)])
ka=S.part('Kalimba',67,lufs=-23.5,send=-12,pan=.4)
mb=S.part('Mbira',68,lufs=-22.5,send=-12,pan=-.42)
B=lambda b: b*4
# ------------------------------------------------ harmony: low string figure, accents on 1 4 7 10 13 15 of the sixteen
OST=dict(Em=('E2','E3 G3 F#3 E3 B2 D3'),Em2=('E2','E3 B3 A3 G3 F#3 D3'),C=('C2','E3 G3 E3 C3 G2 B2'),Am=('A2','A3 C4 B3 A3 E3 G3'),B=('B2','B3 D#4 C4 B3 F#3 A3'),G=('G2','G3 B3 A3 G3 D3 F#3'),F=('F2','F3 A3 G3 F3 C3 E3'),B7=('B2','B3 D#4 A3 F#3 D#3 B2'),D=('D2','D3 F#3 E3 D3 A2 C3'),Fe=('F2','F3 A3 G3 E3 C3 D#3'))
AC=(0,3,6,9,12,14);LOW={'E2':'E1','C2':'C2','A2':'A1','B2':'B1','G2':'G1','F2':'F1','D2':'D2'}
def ost(bar,ch,v=104,violas=1,basses=1,soft=62):
    f,a=OST[ch];a=a.split()
    for i in range(16):
        ac=i in AC;p=m(a[AC.index(i)]) if ac else m(f);co.n(B(bar)+i/4,.2,p,v+(6 if i in(0,6,12) else 0) if ac else soft+(i%2)*4)
        if violas: vo.n(B(bar)+i/4,.2,p+12 if ac else m(f)+(24 if m(f)<43 else 12)+(7 if f in('E2','C2') and i%2 else 0),v-6 if ac else soft-6)
    if basses:
        for i in((0,6,12) if basses==1 else AC): bo.n(B(bar)+i/4,.35,LOW[f],v)
PR=['Em','C','Am','B','Em','G','F','B7']
TH="E4:1.5 G4:.5 B4:2 | C5:1.5 B4:.5 G4:2 | A4:1.5 B4:.5 C5:1 E5:1 | D#5:2 B4:2 | E4:1.5 G4:.5 B4:2 | D5:1.5 C5:.5 B4:1 G4:1 | A4:1.5 C5:.5 F5:1 E5:1 | D#5:1 F#5:1 B4:2"
HA="B3:1.5 E4:.5 G4:2 | E4:1.5 G4:.5 E4:2 | E4:1.5 G4:.5 A4:1 C5:1 | F#4:2 D#4:2 | B3:1.5 E4:.5 G4:2 | B4:1.5 A4:.5 G4:1 D4:1 | F4:1.5 A4:.5 C5:1 C5:1 | B4:1 D#5:1 F#4:2"
T2="E5:1.5 D5:.5 C5:1 A4:1 | B4:1.5 C5:.5 D#5:1 F#5:1 | G5:2 F#5:1 E5:1 | E5:1.5 G5:.5 E5:1 C5:1 | A4:1 C5:1 F5:2 | A5:1.5 G5:.5 F5:1 C5:1 | B4:1 E5:1 F#5:2 | D#5:1 F#5:1 B5:2"
H2="C5:1.5 B4:.5 A4:1 E4:1 | F#4:1.5 A4:.5 B4:1 D#5:1 | B4:2 A4:1 G4:1 | C5:1.5 E5:.5 C5:1 G4:1 | F4:1 A4:1 C5:2 | F5:1.5 E5:.5 C5:1 A4:1 | F#4:1 B4:1 E5:2 | B4:1 D#5:1 F#5:2"
P2=['Am','B','Em','C','F','F','B','B7']
RT={'Em':'E','C':'C','Am':'A','B':'B','G':'G','F':'F','B7':'B','D':'D'}
# ------------------------------------------------ 0-8: under the crust
dr.n(0,33,28,100);dr.n(0,33,40,60);dr.exp(0,[(0,.05),(6,.55),(24,.8),(32,.5),(40,.25)]);wi.n(0,40,60,100);wi.exp(0,[(0,.3),(8,1),(28,.8),(40,.0)])
dg.seq(1,"-:2 E2:1.5 E2:.5 | E2:3 -:1 | E2:1.5 E2:.5 E2:1 E2:1 | E2:4 | E2:1.5 E2:.5 E2:1 E2:1 | F2:3 E2:1 | E2:2 E2:.5 E2:.5 E2:1",96,leg=.93)
for b,k,v in((1,36,70),(3,36,88),(3.5,38,58),(5,36,96),(5.5,38,70),(6,40,72),(7,36,104),(7.5,38,96),(7.75,38,90)): met.n(B(b),2,k,v)
for b,v in((0,104),(2,86),(2.875,64),(4,110),(5,84),(5.875,70),(6,104),(6.75,84),(6.875,92),(7,112)): war.n(B(b),1.5,36,v)
war.grid(4,45,"......o.....o.o.",80).grid(5,45,"......o...o.o.o.",80).grid(6,45,"..o..o..x..x..x.",84).grid(7,45,"x..x..x.x.x.x.xx",88).grid(6,41,"....x.......x...",86).grid(7,41,"X...x...X...x...",92)
war.n(0,2,35,122);cym.n(0,8,55,100);met.n(0,3,41,92);s1=S.part('Horn solo',16,(0,),lufs=-24,pan=-.35,send=-3,eq=[('hp',110),(320,-2,.9)]);s1.seq(2,'E3:1.5 G3:.5 B3:2 | C4:1.5 B3:.5 G3:2 | A3:1.5 B3:.5 C4:2 | B3:4',80,leg=1.0);s1.exp(2,[(0,.6),(6,.9),(10,.9),(15.5,.3)])
bs.seq(4,"E1:8 F1:4 D#1:4",84,up=0);cs.seq(4,"E2:8 F2:4 D#2:4",84);bs.exp(4,[(0,.1),(6,.7),(12,.8),(16,1)]);cs.exp(4,[(0,.05),(6,.5),(12,.7),(16,1)])
hz.n(B(2),24,52,90);hz.exp(2,[(0,0),(8,.8),(20,.9),(26,0)])
tr.n(B(7),3.9,40,100);tr.exp(7,[(0,.12),(3.9,1)]);cym.n(B(8)-3.72*132/60,14,52,104);be.seq(2,"E4:4 -:4 | -:4 B3:4 | F4:4",80,up=-24)
fx.n(B(3)+2,4,72,80);fx.n(B(6),4,75,84)
# ------------------------------------------------ 8-16: the machine starts
for i,c in enumerate(('Em','Em2','Em','Fe','Em','Em2','F','B7')): ost(8+i,c,100+i,violas=i>=4,basses=1 if i<4 else 2,soft=58+i)
cym.n(B(8),6,56,108);war.n(B(8),2,36,122)
for b in range(8,16):
    war.grid(b,36,"X.....x.....x..." if b%2==0 else "X.....x...x.x...",104).grid(b,41,"...x.....x......" if b<12 else "...x..o..x....x.",92).grid(b,45,"......x.....x.x." if b<12 else "......x.o...x.xx",90)
    if b>=12: war.grid(b,38,"....o..o....o..o",84,gh=66)
    met.grid(b,36 if b%2==0 else 38,"............x..." if b<12 else "....x.......x...",82)
ti.seq(12,"E2:1.5 E2:1.5 B2:1 | E2:1.5 E2:1.5 E2:1 | F2:1.5 F2:1.5 F2:1 | B2:1 B2:.5 B2:.5 B2:.5 B2:.5 B2:.5 B2:.5",98,leg=.9)
ho.seq(10,"-:2 B2:2 | C3:3 B2:1",78,all=1);ho.seq(12,"-:1 B2:1 E3:2 | G3:3 F#3:1 | F3:4 | D#3:2 F#3:2",86,all=1);ho.exp(10,[(0,.5),(4,.85),(8,.55),(12,.8),(16,.7),(20,.9),(23.8,1)])
dr.n(B(8),32,28,90);dr.exp(8,[(8.1,.3),(20,.3),(32,.1)])
no.grid(15,'B4',"............xxxx",84).grid(14,'C5',"......x..x..x.x.",78)
cym.n(B(16)-1.33*2.2,10,51,96);war.grid(15,43,"........x.x.xxxx",108)
# ------------------------------------------------ 16-32: the march
for r in(0,1):
    b0=16+8*r
    for i,c in enumerate(PR): ost(b0+i,c,96+6*r,violas=1,basses=1+r,soft=60+4*r)
    ho.seq(b0,TH,92+12*r,up=-12,all=1,leg=1.01)
    for i,(c,up,lo) in enumerate((('E2','B3+E4','E2'),('C2','C4+E4','C2'),('A2','C4+E4','A2'),('B2','B3+D#4','B1'),('E2','B3+E4','E2'),('G2','B3+D4','G1'),('F2','A3+C4','F1'),('B2','A3+D#4','B1'))):
        as_.seq(b0+i,up+':4',78+8*r,leg=1.02)
        if r: tu.seq(b0+i,lo+':3.6',96)
    for b in range(b0,b0+8):
        k=(b-b0)%4
        war.grid(b,36,("X.....x.x......." if k%2==0 else "X..x..x.....x...") if not r else ("X..x..x.X..x...." if k%2==0 else "X..x..x.X...x.x."),104+6*r)
        war.grid(b,41,"....x.......x..." if k<3 else "....x...x.x.x.xx",96+4*r).grid(b,45,"..o...o...o...oo",80,gh=60+8*r)
        kit.grid(b,38,"....x..o.o..x..o" if not r else "....X..o.o..X.oo",(74 if not r else 96),gh=36+8*r)
        met.grid(b,38,"....x.......x...",(60 if not r else 84))
    ti.seq(b0,"E2:3 B2:1 | C3:3 G2:1 | A2:3 E2:1 | B2:2 B2:1 B2:1 | E2:3 B2:1 | G2:3 D2:1 | F2:3 C3:1 | B2:1 B2:1 B2:.5 B2:.5 B2:.5 B2:.5",88+10*r,leg=.9)
cym.n(B(16),6,49,104);cym.n(B(24),6,57,112);cym.n(B(28),5,49,92);cym.n(B(24)-1.33*2.2,10,51,100);kit.n(B(24),3,49,96)
tb.seq(24,HA,96,up=-12,all=1,leg=.98)
vt.seq(24,"G5:2 F#5:2 | E5:4 | C5:2 E5:2 | F#5:4 | G5:2 F#5:2 | D5:2 G5:2 | A5:4 | A5:2 F#5:2",88);vt.exp(24,[(0,.5),(8,.8),(16,.65),(28,1),(32,1)])
def arp(b,ch,v,hi=0):
    A=dict(Em='B4 E5 G5 E5 B4 E5 G5 B5',C='C5 E5 G5 E5 C5 E5 G5 C6',Am='C5 E5 A5 E5 C5 E5 A5 C6',B='B4 D#5 F#5 D#5 B4 D#5 F#5 B5',G='B4 D5 G5 D5 B4 D5 G5 B5',F='C5 F5 A5 F5 C5 F5 A5 C6',B7='B4 D#5 A5 F#5 D#5 F#5 A5 B5',D='A4 D5 F#5 D5 A4 D5 F#5 A5')[ch].split()
    for i,p in enumerate(A): no.n(B(b)+i/2,.3,p,v+(12 if i in(0,3,6) else 0))
for i,c in enumerate(PR): arp(24+i,c,78)
for b in(18,22): ts.seq(b,"-:3 E4+A4:.25. E4+A4:.25. E4+A4:.5.",84) if b==18 else None
kit.grid(31,41,"........x.x.x...",108).grid(31,45,"............xxxx",104).grid(31,36,"x...x...x...x...",96)
cym.n(B(32)-3.72*132/60,14,52,112);tr.n(B(31),3.9,47,100);tr.exp(31,[(0,.2),(3.9,1)])
# ------------------------------------------------ 32-48: iron
def chug(b,txt,root='E2',v=112):
    for i,c in enumerate(txt):
        if c in 'xXo': gc.n(B(b)+i/4,.24,root,{'x':v,'X':124,'o':94}[c]);ba.n(B(b)+i/4,.23,m(root)-12 if m(root)-12>=28 else root,{'x':104,'X':118,'o':92}[c])
def pw(b,txt,v=116):
    """beat:root:length"""
    for w in txt.split(): a,r,l=w.split(':');gp.n(B(b)+float(a),float(l)*.97,r,v);ba.n(B(b)+float(a),float(l)*.95,(m(r)-12) if m(r)-12>=28 else r,112)
RIFF=(("X..x..x.x..x..x.",''),("X..x..x.........",'2:G2:1 3:F2:1'),("X..x..x.x..x..x.",''),("X..x............",'1:G2:.75 1.75:A2:.75 2.5:A#2:.5 3:B2:1'))
RIF2=(("X..x..x.x..x..x.",''),("X..x..x.........",'2:G2:1 3:F2:1'),("",'0:C3:1.5 1.5:D3:.5 2:C3:1 3:B2:1'),("",'0:F2:1.5 1.5:G2:.5 2:F2:1 3:D#3:1'))
for b in range(32,48):
    k=b-32;t,p=(RIFF if k<8 or k in(12,13,14) else RIF2)[k%4] if k!=15 else ("",'0:B2:1.5 1.5:C3:.5 2:B2:1 3:A2:.5 3.5:B2:.5')
    chug(b,t)
    if p: pw(b,p)
    if t: gp.n(B(b),.6,'E2',118)
    half=k<8
    if half: kit.grid(b,36,"X..x..x....x..x.",112).grid(b,38,"........X.....o.",112,gh=50).grid(b,46,"x...x...x...x...",88)
    else: kit.grid(b,36,"X..x..x.x..x..x.",112).grid(b,38,"....X..o.o..X...",114,gh=44).grid(b,53 if k<12 else 46,"x...x...x...x...",92)
    war.grid(b,36,"X.......x......." if half else "X.....x...x.....",104).grid(b,41,"......x.....x.x." if half else "...x.....x....x.",92)
    if k%4==0: kit.n(B(b),3,49 if k%8 else 57,112)
    met.grid(b,40,"........x......." if half else "....x.......x...",86)
kit.grid(39,41,"............x.x.",110).grid(39,45,"..........x.....",108).grid(39,47,"........x.......",106)
kit.grid(47,38,"x.xx.xx.xxxxxxxx",100).grid(47,41,"............X.X.",116)
for b in(33,37,41,45): bt.seq(b,"-:2 G2+B2+G3:.5. -:.5 F2+C3+F3:.5. -:.5",116);hs.seq(b,"-:2 B3+D4:.5. -:.5 A3+C4:.5. -:.5",112);ts.seq(b,"-:2 G4+B4:.5. -:.5 F4+A4:.5. -:.5",112)
for b in(35,): bt.seq(b,"-:1 G2+G3:.5. -:.25 A2+A3:.5. -:.25 A#2+A#3:.5. B2+B3:.5. -:.5",116)
tp.seq(38,"-:2 B4:.5 B4:.25 B4:.25 E5:1",100,all=1);tp.seq(39,"F5:1.5 E5:.5 D#5:2",104,all=1)
tp.seq(40,"E5:3 -:.5 B4:.25 B4:.25 | E5:1.5 F5:.5 G5:1 F5:1 | E5:1.5 D5:.5 E5:1 D#5:1 | C5:2 D#5:2 | E5:2.5 -:.5 B4:.5 B4:.25 E5:.25 | G5:1.5 A5:.5 G5:1 F5:1 | E5:4 | F#5:1.5 G5:.5 F#5:1 A5:1",106,all=1,leg=.97)
ho.seq(40,"E4:3 -:1 | B3:1.5 C4:.5 D4:1 C4:1 | G3:1.5 F#3:.5 G3:1 F#3:1 | A3:2 B3:2 | B3:3 -:1 | D4:1.5 E4:.5 D4:1 C4:1 | B3:4 | D#4:1.5 E4:.5 D#4:1 F#4:1",100,all=1,leg=.97)
for i,b in enumerate(range(40,48)): co.grid(b,('E2','E2','C2','F2','E2','E2','E2','B2')[i],"X.xX.xX.X.xX.xX.",96);vo.grid(b,('E4','G4','E4','C4','E4','G4','E4','D#4')[i],"X.xX.xX.X.xX.xX.",90)
vt.seq(44,"B5:4 | D6:2 C6:2 | B5:4 | A5:4",92);vt.exp(44,[(0,.4),(8,.8),(15.8,1)])
# ------------------------------------------------ 48-64: inside the hive
for b in range(32,40):
    k=b-32;c='Em' if k%4 in(0,2) else None
    if c: ost(b,'Em' if k<4 else 'Em2',90,violas=1,basses=0,soft=56)
    else:
        co.seq(b,"E3!:.75 E3:.75 E3:.5 G3!:1 F3!:1" if k%4==1 else "E3!:1 G3!:.75 A3!:.75 A#3!:.5 B3!:1",100,leg=.5);vo.seq(b,"E4!:.75 E4:.75 E4:.5 G4!:1 F4!:1" if k%4==1 else "E4!:1 G4!:.75 A4!:.75 A#4!:.5 B4!:1",96,leg=.5)
for r in(32,36): tb.seq(r,"E2+E3:3.5 -:.5 | E2+E3:1.8 -:.2 G2+G3:1 F2+F3:1 | E2+E3:3.5 -:.5 | E2+E3:1 G2+G3:.75 A2+A3:.75 A#2+A#3:.5 B2+B3:1",94,all=0,leg=.95)
vt.seq(34,"B4:4 | B4:2 C5:2 | E5:4 | D5:2 C5:2 | B5:4 | C6:2 B5:2",84);vt.exp(34,[(0,.15),(12,.6),(23.8,1)])
cym.n(B(48),8,55,110);war.n(B(48),2,36,124);dr.n(B(48),66,28,96);dr.exp(48,[(0,.4),(6,.8),(56,.75),(66,.4)]);hz.n(B(48),60,52,90);hz.exp(48,[(0,0),(12,.8),(40,.9),(60,.3)]);wi.n(B(48),60,60,80);wi.exp(48,[(0,.0),(8,.6),(50,.5),(60,0)])
for b in range(49,64):
    k=(b-49)%4;dg.seq(b,("E2:1.5 E2:.75 E2:.75 E2:1","E2:.75 E2:.75 E2:.5 E2:2","E2:1.5 E2:.75 F2:.75 E2:1","E2:.5 E2:.5 E2:1 F2:1 E2:1")[k],98,leg=.9)
MB=("E4 B3 E4 F4 B3 E4 G4 B3 F4 E4 B3 D#4 E4 B3 F4 D#4","E4 B3 E4 G#4 B3 E4 A4 B3 G#4 F4 B3 E4 F4 B3 E4 D#4")
for b in range(50,64):
    for i,p in enumerate(MB[b%2].split()):
        if b<52 and i%3 and i%2: continue
        mb.n(B(b)+i/4,.6,p,96 if i in AC else 62)
    if b>=52: ka.seq(b,"E3:.75 B3:.75 F3:.5 E3:.75 B3:.75 D#3:.5" if b%2==0 else "E3:.75 C4:.75 B3:.5 F3:.75 E3:.75 B2:.5",88)
    hiv.grid(b,36,"X..x..x.x..x..x." if b>=52 else "X.....x.....x...",96).grid(b,39,"..o..o..o.o..o.o",72,gh=60).grid(b,46,"....x.......x..x" if b>=54 else "................",88).grid(b,54,"x.o.x.o.x.o.x.o." if b>=56 else "................",70,gh=46)
    if b%2==0: war.n(B(b),2,36,108);war.n(B(b)+2.5,1,43,82)
ps.seq(52,"E5:3 F5:1 | D#5:4 | E5:1.5 F5:.5 G#5:2 | F5:2 E5:2 | B5:3 C6:1 | A#5:2 B5:2 | A5:1 G#5:1 F5:1 E5:1 | D#5:2 F5:2 | -:4 | -:2 B5:1 C6:1 | -:4 | -:1 F5:1 A5:1 B5:1",96,leg=1.05);ps.exp(52,[(0,.6),(12,.9),(16,.7),(28,.9),(47.8,1)])
c2=S.part('Celli Theme',6,lufs=-21,pan=.22,send=-9,eq=[('hp',90),(1800,2.5,.8)]);v2=S.part('Violas Theme',5,lufs=-23.5,pan=-.1,send=-9,eq=[('hp',130),(2200,2,.8)])
for q in(c2,v2): q.seq(56,"E3:1.5 G3:.5 B3:2 | C4:1.5 B3:.5 G3:2 | A3:1.5 B3:.5 C4:1 F4:1 | D#4:2 B3:2 | E3:1.5 G3:.5 B3:2 | C4:1.5 B3:.5 C4:1 E4:1 | F4:1.5 E4:.5 C4:1 A3:1 | B3:2 D#4:2",98,leg=1.02);q.exp(56,[(0,.5),(8,.75),(12,.6),(24,.9),(32,1)])
gs.seq(49,"E5+B5:10 F5+C6:6 E5+B5:8 F5+C6:8 E5+B5:8 C5+E5:8 F5+C6:4 B4+D#5:4",80,leg=1.05);gs.exp(49,[(0,0),(5,.9),(20,.6),(40,1),(58,1)])
for b,k in((51,60),(55,62),(59,61),(62,63)): hiv.n(B(b)+2,4,k,74)
for b,k in((50,60),(53,61),(54.5,62),(57,64),(60,60),(60.5,60),(61,61),(63,66)): dc.n(B(b)+1,4,k,96)
be.seq(49,"F4:4 -:4 -:4 B3:4 -:4 E4:4 -:4 -:4 F4:4 -:4 B3:4 -:4 E4:4 F4:4",84,up=-24);fx.n(B(52)+2,3,63,80);fx.n(B(56),3,65,84);fx.n(B(60)+2,3,64,80)
cs.seq(56,"E2:4 F2:4 E2:4 D#2:4 E2:4 G2:4 F2:4 D#2:4",92);cs.exp(56,[(0,.2),(12,.55),(24,.8),(32,1)]);bs.seq(56,"E1:8 E1:4 D#1:4 E1:8 F1:4 D#1:4",92);bs.exp(56,[(0,.2),(12,.6),(32,1)])
vt.seq(60,"B4+E5:4 C5+F5:4 D5+G5:4 D#5+A5:4",84);vt.exp(60,[(0,.1),(15.8,.85)]);ti.seq(60,"E2:4 | E2:3 E2:1 | F2:3 F2:1 | B2:1 B2:1 B2:.5 B2:.5 B2:.5 B2:.5",92,leg=.9);war.grid(62,45,"......x.....x.x.",84).grid(63,45,"x..x..x.x.x.xxxx",96)
# ------------------------------------------------ 64-72: climbing out
UP=(('E1','E2+B2','G3','B3+E4','G4+B4+E5'),('F1','F2+C3','A3','C4+F4','A4+C5+F5'),('F#1','F#2+C3','A3','C4+F#4','A4+C5+F#5'),('G1','G2+D3','B3','D4+G4','B4+D5+G5'),('A1','A2+E3','C4','E4+A4','C5+E5+A5'),('A#1','A#2+E3','C#4','E4+G4','C#5+E5+A#5'),('B1','B2+F#3','D#4','F#4+B4','D#5+F#5+B5'),('B1','B2+F#3','D#4','F#4+A4','D#5+A5+B5'))
for i,(lo,c,a,h,v) in enumerate(UP):
    d=4 if i<7 else 1.9
    bs.seq(64+i,f'{lo}:{d}',100,leg=1.0);ct.seq(64+i,f'{c}+{a}:{d}',96);at.seq(64+i,f'{h}:{d}',94);vt.seq(64+i,f'{v}:{d}',98)
    ho.seq(64+i,(f"{h.split('+')[0]}:{d}"),84+5*i,all=1,leg=.98)
    if i>=3: tb.seq(64+i,f"{c.split('+')[0]}:{d}",88+5*i,all=1,leg=.96);tu.seq(64+i,f"{lo}:{d}",96+3*i)
    if i>=4: tp.seq(64+i,(f"-:2 {v.split('+')[1]}:.5 {v.split('+')[1]}:.5 {v.split('+')[2]}:1" if i<7 else f"{v.split('+')[2]}:1.9"),92+4*i,all=1,leg=.95)
for p,a in((bs,.45),(ct,.25),(at,.25),(vt,.25)): p.exp(64,[(0,a),(12,.55),(24,.85),(29.5,1)])
ho.exp(64,[(0,.4),(12,.7),(29.5,1)]);ho.exp(72,[(0,1)]);tb.exp(64,[(12,.5),(29.5,1)]);tb.exp(72,[(0,1)]);vt.exp(72,[(0,.9)]);bs.exp(72,[(0,1)])
for b in range(64,72):
    k=b-64;e="xxxxxxxxxxxxxxxx" if k<7 else "xxxxxxxx........"
    if k>=2:
        for i,c in enumerate(e):
            if c=='x': kit.n(B(b)+i/4,.2,38 if i%2 else 40,int(np.interp(k*16+i,[32,120],[26,112]))+(10 if i%4==0 else 0))
    kit.grid(b,36,("X...x...x...x..." if k<4 else "X.x.x.x.x.x.x.x.") if k<7 else "X.x.x.x.........",100)
    war.grid(b,36,("X.......x......." if k<4 else "X...x...X...x...") if k<7 else "X...X...........",106).grid(b,41,("..x.x...x.x.x..." if k<4 else "x.xxx.xxx.xxx.xx") if k<7 else "x.xxx.xx........",90+3*k)
    met.grid(b,36 if k%2==0 else 38,("x.......x......." if k<4 else "x...x...x...x...") if k<7 else "x...x...........",90)
    mk.grid(b,36,("x.......x......." if k<4 else "x...x...x...x...") if k<7 else "x...x...........",96)
tr.n(B(70),6,47,110);tr.exp(70,[(0,.2),(5.9,1)]);cym.n(B(72)-3.72*132/60,16,52,120);war.n(B(72)-4.78*132/60,14,54,116);fx.n(B(71)+2,3,74,100)
# ------------------------------------------------ 72-88: breakthrough
CH=[*PR,*P2]
def run(b,ch,v=92):
    R=dict(Em='E5 F#5 G5 A5 B5 A5 G5 F#5 E5 G5 F#5 E5 D#5 E5 F#5 G5',C='E5 F#5 G5 E5 C5 E5 G5 A5 B5 A5 G5 F#5 G5 E5 F#5 G5',Am='A5 G5 F#5 E5 C5 D5 E5 F#5 A5 B5 C6 B5 A5 G5 F#5 E5',B='D#5 E5 F#5 D#5 B4 C5 D#5 E5 F#5 G5 A5 G5 F#5 E5 D#5 C5',G='B5 A5 G5 F#5 G5 A5 B5 G5 D5 E5 F#5 G5 B5 A5 G5 D5',F='F5 G5 A5 F5 C5 D5 E5 F5 A5 B5 C6 B5 A5 G5 F5 E5',B7='D#5 F#5 A5 F#5 D#5 F#5 A5 B5 A5 F#5 D#5 C5 B4 D#5 F#5 A5')[ch].split()
    for i,p in enumerate(R): no.n(B(b)+i/4,.2,p,v+(14 if i%4==0 else 4 if i%2==0 else -8))
tp.seq(72,TH,108,all=1,leg=1.0);ho.seq(72,TH,108,up=-12,all=1,leg=1.0);tb.seq(72,HA,106,up=-12,all=1,leg=.98)
vs.seq(72,TH,100,up=0,leg=1.03);tp.seq(80,T2,112,all=1,leg=1.0);ho.seq(80,T2,110,up=-12,all=1,leg=1.0);tb.seq(80,H2,110,up=-12,all=1,leg=.98);gl.seq(80,T2,112,up=0,leg=1.0);vs.seq(80,T2,104,up=0,leg=1.03)
VO=dict(Em='B3+G4',C='C4+G4',Am='C4+A4',B='D#4+F#4',G='B3+G4',F='A3+F4',B7='D#4+A4')
for i,c in enumerate(CH):
    b=72+i;r=RT[c];run(b,c,88 if i<8 else 94);as_.seq(b,VO[c]+':4',98,leg=1.02)
    lo={'E':'E2','C':'C2','A':'A1','B':'B1','G':'G1','F':'F1','D':'D2'}[r];cs.seq(b,{'E':'E2','C':'C2','A':'A2','B':'B2','G':'G2','F':'F2','D':'D3'}[r]+':4',104);tu.seq(b,lo+':3.7',110);bo.grid(b,LOW[OST[c][0]],"X..x..x.x..x..x.",104)
    g={'E':'E2','C':'C3','A':'A2','B':'B2','G':'G2','F':'F2','D':'D3'}[r]
    if i<8: gp.n(B(b),3.9,g,118);[ba.n(B(b)+j/2,.42,(m(g)-12) if m(g)-12>=28 else g,112 if j%4==0 else 98) for j in range(8)]
    else:
        for a,l in((0,1.5),(1.5,.5),(2,1),(3,1)): gp.n(B(b)+a,l*.96,g,118)
        for j in range(16): ba.n(B(b)+j/4,.22,(m(g)-12) if m(g)-12>=28 else g,112 if j%4==0 else 94)
    fill=i in(7,15)
    if i<8: kit.grid(b,36,"X.x.x.x.X.x.x.x." if i%2==0 else "X.x.x.xxX.x.x.xx",112)
    else: kit.grid(b,36,"XxxxxxxxXxxxxxxx" if i%4>1 else "X.xxX.xxX.xxX.xx",106)
    kit.grid(b,38,"....X..o....X..o" if not fill else "....X.x.X.XxXXXX",118,gh=44).grid(b,49 if i%2 else 57,"x...x...x...x..." if i>=8 else "x...............",96).grid(b,51,"....x...x...x..." if i<8 else "................",92)
    if fill: kit.grid(b,47,"........x.......",112).grid(b,45,"..........x.....",112).grid(b,41,"............x.x.",116)
    war.grid(b,36,"X.....x.X.....x.",112).grid(b,41,"....X.......X...",108).grid(b,43,"..x...x...x...xx",88);met.grid(b,40 if i%2 else 36,"....x.......x...",96)
ti.seq(72,"E2:1.5 E2:.5 B2:2 | C3:1.5 C3:.5 G2:2 | A2:1.5 A2:.5 E2:2 | B2:1 B2:1 B2:1 B2:.5 B2:.5 | E2:1.5 E2:.5 B2:2 | G2:1.5 G2:.5 D3:2 | F2:1.5 F2:.5 C3:2 | B2:1 B2:1 B2:.5 B2:.5 B2:.5 B2:.5 | A2:1.5 A2:.5 E2:2 | B2:1.5 B2:.5 F#2:2 | E2:1.5 E2:.5 B2:2 | C3:1.5 C3:.5 G2:2 | F2:1.5 F2:.5 C3:2 | F2:1.5 F2:.5 F2:2 | B2:1.5 B2:.5 B2:2 | B2:.5 B2:.5 B2:.5 B2:.5 B2:.5 B2:.5 B2:.5 B2:.5",112,leg=.9)
cym.n(B(72),8,55,120);cym.n(B(72),6,49,124);cym.n(B(80),6,57,120);cym.n(B(76),5,57,108);cym.n(B(84),5,49,112);cym.n(B(80)-1.33*2.2,10,51,110);cym.n(B(88)-3.72*132/60,16,52,120)
# ------------------------------------------------ 88-96: dust settles
for p,x,v,u in((tp,'E4',116,1),(ho,'E3+B3',112,1),(tb,'E2+B2+E3',112,1)): p.seq(88,x+':2.5',v,all=u,leg=.9)
ho.exp(88,[(0,1),(3,.7)]);gp.n(B(88),5,'E2',120);ba.n(B(88),5,28,120);tu.n(B(88),3,28,112);kit.n(B(88),3,57,118);kit.n(B(88),1,36,124);war.n(B(88),3,36,126);cym.n(B(88),9,55,118);cym.n(B(88),6,49,120);ti.n(B(88),3,'E2',118);bo.n(B(88),.6,'E1',120);co.n(B(88),.3,'E2',120);vo.n(B(88),.3,'E3',116);no.n(B(88),.3,'E5',112)
dr.n(B(88),33,28,100);dr.n(B(88),33,40,60);dr.exp(88,[(0,.6),(8,.85),(24,.6),(31,.3),(33,.05)]);wi.n(B(88),34,60,90);wi.exp(88,[(0,0),(8,.9),(24,.9),(33,.3)]);hz.n(B(89),26,52,90);hz.exp(89,[(0,0),(8,.8),(20,.6),(26,0)])
cs.exp(72,[(0,1)]);cs.seq(88,"E2:8 F2:8 E2:12",92);cs.exp(88,[(0,.9),(8,.5),(14,.6),(24,.35),(28,0)]);bs.seq(88,"E1:8 F1:8 E1:12",92);bs.exp(88,[(0,.9),(8,.5),(14,.6),(24,.35),(28,0)])
ho.seq(90,"B2:1.5 E3:.5 G3:4 F3:2 E3:6",74,all=1);ho.exp(90,[(0,.5),(2,.75),(6,.6),(13,.1)])
war.n(B(90),2,36,90);war.n(B(92),2,36,78);war.n(B(94),2,36,64);war.grid(91,45,"............o.o.",80).grid(93,45,"............o...",80);met.n(B(91),3,36,84);met.n(B(93),3,36,66);met.n(B(93)+2,3,38,52)
dg.seq(90,"-:4 | E2:3 -:1 | E2:1.5 E2:.5 E2:2 | F2:3 E2:1 | E2:4",84,leg=.93);be.seq(90,"-:2 F4:4 -:6 E4:4 -:4 B3:4",74,up=-24)
# ------------------------------------------------ the balance, group by group: [(bar, dB)]
BR=['Horns','Horns Stac','Trombones Stac','Tuba','Trumpets','Trumpets Stac'];HI=['Violins Spic','Violins Sus','Violins Trem'];LO=['Celli Spic','Violas Spic','Basses Spic']
def auto(names,pts):
    for k in names: S.P[k].k['gain']=pts
auto(['Trombones'],[(0,0),(31.9,0),(32,1),(39.9,1),(40,0),(71.9,0),(72,-.5),(79.9,-.5),(80,1.5),(96,2.5)]);auto(BR,[(0,0),(31.9,0),(32,1),(39.9,1),(40,0),(71.9,0),(72,3.2),(96,3.2)]);auto(['Violins Spic'],[(0,0),(71.9,0),(72,-2.6),(79.9,-2.6),(80,-1.5),(96,-1.2)]);auto(['Violins Sus'],[(0,0),(96,0)])
auto(['War','Timpani'],[(0,0),(47.9,0),(48,2.5),(55.5,2.5),(56,3.5),(63.9,3.5),(64,0),(71.9,0),(72,-4),(79.9,-4),(80,-3),(87.9,-3),(88,0),(96,0)])
auto(LO,[(0,0),(31.9,0),(32,1.5),(39.9,1.5),(40,2.5),(47.9,2.5),(48,0),(96,0)]);auto(['Violas Spic'],[(0,0),(31.9,0),(32,2),(39.9,2),(40,5.5),(47.9,5.5),(48,0),(96,0)]);auto(['Power','Chug'],[(0,.8),(39.9,.8),(40,-1),(71.9,-1),(72,-.5),(96,-.5)]);auto(['Bass'],[(0,.6),(39.9,.6),(40,-1.2),(96,-1.2)]);auto(['Kit'],[(0,0),(31.9,0),(32,1.8),(39.9,1.8),(40,0),(96,0)])
auto(['Celli Theme','Violas Theme'],[(0,6.5),(96,6.5)]);auto(['Hive Perc'],[(0,2.5),(55.5,2.5),(56.5,-3.5),(96,-3.5)]);auto(['Didge'],[(0,0),(47.9,0),(48,-3.5),(55.5,-3.5),(56.5,-3),(63.9,-3),(64,0),(96,0)]);auto(['Didge Calls'],[(0,0),(96,0)]);auto(['Kalimba'],[(0,1.8),(56,1.8),(57,1),(96,1)]);auto(['Glass'],[(0,-3.5),(96,-3.5)]);auto(['Psaltery'],[(0,0),(56,0),(57,-1),(96,-1)]);auto(['Mbira'],[(0,-2.5),(96,-2.5)]);auto(['Haze'],[(0,0),(47,0),(48,-2.5),(96,-2.5)])
auto(['Drone','Wind','Bell'],[(0,-3.5),(8,-3),(47,-3),(48,0),(64,0),(88,-2),(96,-3.5)]);auto(['Metal'],[(0,2.5),(8,2.5),(9,0),(96,0)])
if __name__=='__main__':
    import time;t=time.time();O=os.environ.get('OUT','/tmp/s1');ST={} if 'stems' in sys.argv else None;x=mix(S,stems=ST,quiet=True);y=master(x,-12.0,tilt=[('ls',110,.3),(300,-1.2,.7),('hs',6500,3.0)]);sf.write(O+'.wav',y,SR,subtype='PCM_16')
    if ST is not None: np.save(O+'_stems.npy',{k:v.astype(np.float16) for k,v in ST.items()},allow_pickle=True)
    print(round(len(y)/SR,1),'s, made in',round(time.time()-t),'s; loudness',round(MT.integrated_loudness(y),2),'peak',round(float(np.abs(y).max()),3))
