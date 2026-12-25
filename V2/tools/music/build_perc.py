# ---- drum kit from its separate microphones, made heavier ----
import pedalboard as pb
K='virtuosity_drums/Samples/';CUT=HERE+'/cut/';FX=CUT+'fx'
def peq(*b): return ss.butter(1,20,'hp',fs=SR,output='sos') if not b else b
def eqs(x,bands):
    """bands: ('hp',Hz) ('lp',Hz) or (Hz, dB, Q)"""
    P=[]
    for b in bands: P.append(pb.HighpassFilter(b[1]) if b[0]=='hp' else pb.LowpassFilter(b[1]) if b[0]=='lp' else pb.PeakFilter(b[0],b[1],b[2]))
    return pb.Pedalboard(P)(x.T.astype(np.float32),SR).T if x.ndim==2 else pb.Pedalboard(P)(x.astype(np.float32),SR)
def squash(x,th=-28,ratio=6,a=6,r=90): y=pb.Pedalboard([pb.Compressor(th,ratio,a,r)])(x.T.astype(np.float32),SR).T;return y
def sat(x,d=1.6): return np.tanh(x*d)/np.tanh(d)
def mic(m,what,stroke,vl,rr):
    for f in (f'{K}{m}/{what}/{m}_{what}_{stroke}_vl{vl}_rr{rr}.flac',f'{K}{m}/{what}/{m}_{what}_{stroke}_vl{vl}.flac'):
        if os.path.exists(LIB+f): return load(f,mono=False)
    raise FileNotFoundError(f)
def stroke(what,st,vl,rr,mics):
    """mics: {name:(gain, eq bands, squash?)}"""
    o=None
    for m,(g,e,s) in mics.items():
        x=mic(m,what,st,vl,rr);x=eqs(x,e) if e else x;x=squash(x/np.abs(x).max()*.9) if s else x/np.abs(x).max()*.9
        o=x*g if o is None else (lambda n: o[:n]+x[:n]*g)(min(len(o),len(x)))
    return o
KM=dict(kickmic=(1.0,[('hp',32),(62,5,.9),(330,-8,1.1),(3600,8,.9),('lp',11000)],0),oh=(.28,[('hp',180)],0),room=(.42,[(80,2,1),(450,-4,1)],1))
SM_=dict(snaremic=(1.0,[('hp',90),(205,4,1),(620,-4,1.4),(4800,5,.8)],0),oh=(.38,[('hp',220),(7000,3,.7)],0),room=(.55,[('hp',90),(500,-3,1)],1))
TM=dict(mid=(1.0,[('hp',50),(95,5,.9),(420,-6,1.1),(3800,5,.9)],0),oh=(.35,[('hp',150)],0),room=(.5,[],1))
HM=dict(oh=(1.0,[('hp',320),(600,-3,1)],0),snaremic=(.25,[('hp',600)],0));CM=dict(oh=(1.0,[('hp',240),(480,-3,1)],0),room=(.35,[('hp',250)],1))
def kitz(Z,key,x,most,vel=(0,127),name=None,peak=.95,excl=None,gain=0,root=None,pan=0,r=.6,db=-46,rate=32000,mono=0):
    x=tail(trim(x,most=most,fade=.25),db=db);x=x.mean(1) if mono else x;x=ss.resample_poly(x,rate//100,SR//100,axis=0) if rate!=SR else x;x=norm(x,peak);z=dict(s=F.sample(name or f'k{key}',x,rate,root or key),key=(key,key),vel=vel,root=root or key,r=r,gain=gain,pan=pan)
    if excl: z['excl']=excl
    Z.append(z)
Z=[]
for key,rr in((36,1),(35,2)):
    for vl,v,p in((2,(0,60),.55),(3,(61,102),.8),(4,(103,127),.97)): kitz(Z,key,sat(stroke('kick','snon' if vl<4 else 'snoff',vl,rr,KM),1.8),.75,v,f'Kick {key} {vl}',p)
for key,st,rr in((38,'center',1),(40,'center',2),(39,'rimshot',1)):
    LV=((3,(0,45),.35),(6,(46,95),.7),(9,(96,127),.97)) if st=='center' else ((6,(0,95),.7),(12,(96,127),.97))
    for vl,v,p in LV: kitz(Z,key,sat(stroke('snare',st,vl,rr,SM_),1.7),.9,v,f'Snare {key} {vl}',p,rate=SR)
kitz(Z,37,stroke('snare','crossstick',12,1,SM_),.5,name='Side stick')
def rate(x,semi):
    """plays a sound higher (+) or lower (-) by so many semitones"""
    return ss.resample_poly(x,1000,int(round(1000*2**(semi/12))),axis=0) if semi else x
for key,w,rr,se in((41,'ltom',1,-4.4),(43,'ltom',2,-1.4),(45,'ltom',3,1.6),(47,'htom',1,-3.5),(48,'htom',2,-.5),(50,'htom',3,2)):
    for vl,v,p in((2,(0,88),.75),(4,(89,127),.97)):
        try: x=stroke(w,'center',vl,rr,TM)
        except FileNotFoundError: x=stroke(w,'center',vl*2,rr,TM)
        kitz(Z,key,sat(rate(x,se),1.5),1.6,v,f'Tom {key} {vl}',p)
for key,st,rr,ex in((42,'closed',1,1),(44,'closed',2,1),(54,'34',1,1),(56,'half',1,1),(46,'open',1,1)):
    for vl,v,p in((2,(0,78),.42),(3 if st=='open' else 4,(79,127),.8)):
        try: x=stroke('hh',st,vl,rr,HM)
        except FileNotFoundError: x=stroke('hh',st,vl*3,rr,HM)
        kitz(Z,key,x,1.8 if st in('open','half') else .4,v,f'Hat {key} {vl}',p,ex,r=.1,rate=SR)
for key,w,st,vl,rr,L in((49,'crash','crash',3,1,3.2),(57,'crash','crash',3,2,3.2),(55,'crash','sizzle',3,1,3.2),(51,'ride','ride',3,1,2.0),(53,'ride','bell',3,1,1.8)):
    try: x=stroke(w,st,vl,rr,CM)
    except FileNotFoundError: x=stroke(w,st,9,rr,CM)
    kitz(Z,key,x,L,name=f'Cym {key}',peak=.85,r=1.2,rate=SR)
F.preset('Rig Kit',128,0,[(F.inst('Rig Kit',Z),{})]);print('kit',round(time.time()-T0),'s',flush=True)
# ---- war drums: concert bass drum, frame drums, toms tuned down, each with a hit cut from the game under it ----
M=C+'Membranophones/Struck Membranophones/';P1=V+'VSCO 1 Percussion/'
def add(*p):
    n=max(len(x) for x,_ in p);o=np.zeros((n,2),np.float32)
    for x,g in p:
        k=int(np.argmax(np.abs(x).max(1)>.08*np.abs(x).max()));x=x[max(0,k-90):];o[:len(x)]+=x/np.abs(x).max()*g
    return o
hit=lambda n: load(f'{CUT}hit{n:02d}.flac',mono=False)
Z=[]
for key,a,b,h in((36,M+'Bass Drum 2/bassdrum_hit_ff.wav',P1+'drums/bass/bdrum3_fff_1.wav',4),(35,M+'Bass Drum 2/bassdrum_hit_f.wav',P1+'drums/bass/bdrum_fff_1.wav',5)):
    kitz(Z,key,rate(sat(eqs(add((load(a,mono=False),1),(load(b,mono=False),.7),(hit(h),.5)),[(55,4,.8),(260,-4,1),(2600,3,.8)]),1.5),-.6),2.4,(80,127),f'War {key}');kitz(Z,key,rate(load(M+f'Bass Drum 2/bassdrum_hit_mf{1 if key==36 else 2}.wav',mono=False),-.55),2.0,(0,79),f'War {key} soft',.6)
for key,w,rr,se,h in((41,'ltom',1,7,16),(43,'ltom',2,5,17),(45,'htom',1,6,18),(47,'htom',2,4,19)):
    for vl,v,p in((4,(76,127),.97),(3,(0,75),.6)):
        try: x=stroke(w,'offcenter',vl,rr,TM)
        except FileNotFoundError: x=stroke(w,'offcenter',vl*2,rr,TM)
        kitz(Z,key,sat(eqs(add((rate(x,-se),1),(hit(h),.42 if vl==4 else .15)),[(85,3,.8),(340,-4,1),(3000,3,.8)]),1.5),1.9,v,f'Deep {key} {vl}',p)
for key,f in((38,'HDrumL_Hit_v3_rr1'),(40,'HDrumL_Hit_v3_rr2'),(48,'HDrumS_Hit_v3_rr1'),(50,'HDrumS_Hit_v3_rr2'),(37,'HDrumL_HitMuted_v3_rr1'),(39,'HDrumS_HitMuted_v3_rr1')): kitz(Z,key,load(M+f'Frame Drum/{f}_Sum.wav',mono=False),1.5,name=f'Frame {key}',peak=.92)
for key,rr in((42,1),(44,2)): kitz(Z,key,stroke('ltom','crossstick',10,rr,TM),.5,name=f'Rim {key}',peak=.8)
for key,f in((52,'bdrum_roll_short_1'),(53,'bdrum_roll1')): kitz(Z,key,load(P1+f'drums/bass/{f}.wav',mono=False),3.4,name=f'Roll {key}',peak=.9)
kitz(Z,54,load(M+'Bass Drum 2/bassdrum_cresc_med.wav',mono=False),5,name='Drum swell',peak=.95)
F.preset('War Drums',128,1,[(F.inst('War Drums',Z),{})])
# ---- metal, cymbals, hive percussion ----
I_=C+'Idiophones/Struck Idiophones/';Z=[]
for key,f in((36,'Anvil/Anvil_Hit1_v3_rr1_Mid'),(38,'Anvil/Anvil_Hit2_v3_rr1_Mid'),(40,'Anvil/Anvil_Hit3_v3_rr1_Mid'),(37,'Anvil/Anvil_Hit1_v2_rr1_Mid'),(39,'Anvil/Anvil_Hit2_v2_rr1_Mid'),(41,'Brake Drum/BrakeDrum1_Hammer_v3_rr1_Mid'),(43,'Brake Drum/BrakeDrum2_Hammer3_v3_rr1_Mid'),(42,'Brake Drum/BrakeDrum1_Hammer_v2_rr1_Mid'),(44,'Brake Drum/BrakeDrum2_Hammer3_v2_rr1_Mid'),(45,'Brake Drum/BrakeDrum1_Susp_v3_rr1_Mid'),(47,'Brake Drum/BrakeDrum1_Bowed_rr2_Mid'),(48,'Ratchet/Ratchet1_Fast_rr1_Mid'),(50,'Ratchet/Ratchet1_Crank_rr1_Mid')): kitz(Z,key,load(I_+f+'.wav',mono=False),2.6,name=f'Metal {key}',peak=.9)
for key,i in((60,40),(61,19),(62,11),(63,25)): kitz(Z,key,load(FX+f'{i}.flac',mono=False),1.6,name=f'Game metal {i}',peak=.85,rate=22050,mono=1)
F.preset('Metal Works',128,2,[(F.inst('Metal Works',Z),{})]);Z=[]
for key,f,L in((49,'Clash Cymbals 1/cymbal_crash1_ff2',3.4),(57,'Clash Cymbals 1/cymbal_crash1_ff3',3.4),(50,'Suspended Cymbal 1/susCymb1_cresc_1.5s',4),(51,'Suspended Cymbal 1/susCymb1_cresc_2s',5),(52,'Suspended Cymbal 1/susCymb1_cresc_4s',6),(59,'Suspended Cymbal 1/susCymb1_hit_fff1',3.5),(60,'Suspended Cymbal 1/susCymb1_bow_13',4),(61,'Suspended Cymbal 1/susCymb1_scrape_1',3),(55,'Gong 1/gong_fff',5),(56,'Gong 1/gong_2_f',4),(58,'Gong 1/gong_scrape_mf',4)): kitz(Z,key,eqs(load(I_+f+'.wav',mono=False),[('hp',60 if 'Gong' in f else 250)]),L,name=f'Cymbal {key}',peak=.9,r=1.5,rate=SR if 'Gong' not in f else 32000)
F.preset('Cymbals and Gongs',128,3,[(F.inst('Cymbals and Gongs',Z),{})]);Z=[]
for d in range(4):
    for t in(1,2): kitz(Z,36+d*2+t-1,load(P1+f'varWood/log_drum/slitdrum{d}_ff_{t}.wav',mono=False),1.1,name=f'Slit {d}{t}',peak=.9)
for d in range(1,6): kitz(Z,44+d,load(M+f'Darbuka/Darbuka_{d}_hit_vl2_rr1.wav',mono=False),1.0,name=f'Darbuka {d}',peak=.9)
for key,f in((50,'Slit Drum/LogDrumLo_MedM_v3_rr1_Sum'),(51,'Slit Drum/LogDrumHi_MedM_v3_rr1_Sum'),(54,'Shaker, Large/LShaker_Shake1D_rr2_Mid'),(55,'Shaker, Large/LShaker_Shake1U_rr1_Mid'),(56,'Shaker, Large/LShaker_Hit_rr1_Mid'),(60,'Flexatone/flexatone1'),(61,'Flexatone/flexatone_fast'),(62,'Flexatone/flexatone_extralong'),(63,'Flexatone/flexatone_slap1')): kitz(Z,key,load(I_+f+'.wav',mono=False),3 if key>=60 else 1.2,name=f'Hive {key}',peak=.9)
for key,f in((65,'vibraslap'),(66,'guiro'),(67,'belltree'),(68,'cabasa')):
    g=sorted(glob.glob(LIB+K+f'perc/close/{f}/*.flac'))
    if g: kitz(Z,key,load(g[-1],mono=False),3,name=f,peak=.85)
F.preset('Hive Percussion',128,4,[(F.inst('Hive Percussion',Z),{})])
# ---- timpani, tuned by ear of the machine ----
Z=[];ZR=[];tn={}
tn={1:41.46,2:46.81,3:49.48,4:52.41,5:54.59};TR=24000
print('timpani at',{d:round(float(v),2) for d,v in tn.items()});r=ranges([int(round(v)) for v in tn.values()],6,7)
for d,p in tn.items():
    n=int(round(p))
    for v,vel in((2,(0,70)),(3,(71,100)),(4,(101,127))):
        g=sorted(glob.glob(LIB+V+f'Percussion/Timpani/Timpani{d}_Hit_v{v}_rr*'))or sorted(glob.glob(LIB+V+f'Percussion/Timpani/Timpani{d}_Hit_v3_rr*'))
        x=norm(tail(trim(load(g[0],TR,mono=False),TR,most=2.4,fade=.4),TR),{2:.45,3:.7,4:.97}[v]);Z.append(dict(s=F.sample(f'Timp {d} {v}',x,TR,n),key=r[n],vel=vel,root=n,tune=-(p-n)*100,r=.5))
    g=sorted(glob.glob(LIB+V+f'Percussion/Timpani/Rolls/Timpani{d}_Roll_v[45]*'));x=trim(load(g[-1],TR,mono=False),TR,most=6);x,lp,q=loop(x,TR,a=1.4,b=min(2.9,len(x)/TR-.2),fade=.5);s_=np.abs(np.fft.rfft(x.mean(1)*np.hanning(len(x)),1<<18));f_=np.fft.rfftfreq(1<<18,1/TR);m_=np.flatnonzero((f_>librosa.midi_to_hz(p-1.6))&(f_<librosa.midi_to_hz(p+1.6)));pr=float(librosa.hz_to_midi(f_[m_[np.argmax(np.convolve(s_,np.ones(9),'same')[m_])]]));print('roll',d,round(p,2),round(pr,2));ZR.append(dict(s=F.sample(f'Timp roll {d}',norm(x,.8),TR,n,0,lp),key=r[n],root=n,tune=-(pr-n)*100,a=.05,r=.4))
F.preset('Timpani',0,47,[(F.inst('Timpani',Z),{})]);F.preset('Timpani Roll',1,47,[(F.inst('Timpani Roll',ZR),{})])
# ---- hive voices ----
def down(x,lp,rate):
    """lower rate; the loop is moved to whole samples and the sound stretched by that hair"""
    if lp:
        w=(lp[1]-lp[0])*rate/SR;k=max(1,round(w));f=k/w*rate/SR
    else: f=rate/SR
    m=int(len(x)*f);t=np.arange(m)/f;sos=ss.butter(8,rate*.46,'lp',fs=SR,output='sos');y=ss.sosfiltfilt(sos,x) if rate<SR else x;y=np.interp(t,np.arange(len(x)),y)
    if lp: a=int(round(lp[0]*f));lp=(a,a+k)
    return y,lp
def tone(x,g,sp=1.3):
    k=int(np.argmax(np.abs(x)>.2*np.abs(x).max()));y=x[k+int(.03*SR):k+int(.93*SR)];s=np.abs(np.fft.rfft(y*np.hanning(len(y)),1<<18));f=np.fft.rfftfreq(1<<18,1/SR);m=np.flatnonzero((f>librosa.midi_to_hz(g-sp))&(f<librosa.midi_to_hz(g+sp)));j=m[np.argmax(s[m])]
    return float(librosa.hz_to_midi(f[j])),float(s[j]/s.max())
def one(name,prog,L,env,bank=0):
    """L: (path or sound, seconds, loop from or None, note guess, span)"""
    Z=[];R=[]
    for f,most,lp0,g,sp in L:
        x=load(f) if isinstance(f,str) else f;x=trim(x,most=most+.5 if lp0 else most);p,w=tone(x,g,sp)
        if w<.3: continue   # a note whose own tone is lost under neighbours that ring along
        R.append((p,x,most,lp0))
    ns=ranges([int(round(p)) for p,*_ in R],12,12)
    for p,x,most,lp0 in R:
        n=int(round(p));lp=None
        if lp0: x,lp,q=loop(x,a=lp0,b=min(most,len(x)/SR-.15),fade=.4)
        x=x*min(.09/max(rms(x),1e-5),.95/np.abs(x).max());x,lp=down(x,lp,32000);Z.append(dict(s=F.sample(f'{name[:12]} {n}',x,32000,n,0,lp),key=ns[n],root=n,tune=-(p-n)*100,**env))
    F.preset(name,bank,prog,[(F.inst(name,Z),{})]);print(name,sorted(round(float(p),1) for p,*_ in R),flush=True)
one('Didgeridoo',64,[(C+'Aerophones/Lip Aerophones/Didgeridoo/Didgeridoo1_Sus8_Main.wav',5,1.2,38,3)],dict(a=.04,r=.25));one('Didgeridoo Growl',64,[(C+'Aerophones/Lip Aerophones/Didgeridoo/Didgeridoo1_Sus2_Main.wav',5,1.2,38,3)],dict(a=.04,r=.25),1)
Z=[]
for k,f in enumerate(('Bark1_Main_rr3','BarkDown2_Main','Short1_Main_rr2','Tap1_Main_rr16','Phrase1_Main','Phrase3_Main','Phrase5_Main','Phrase6_Main','Phrase8_Main')): kitz(Z,60+k,load(C+f'Aerophones/Lip Aerophones/Didgeridoo/Didgeridoo1_{f}.wav',mono=False),4,name='Didge '+f[:8],peak=.9,mono=1)
F.preset('Didgeridoo Calls',128,5,[(F.inst('Didgeridoo Calls',Z),{})])
def named(d,pat,every=1): return [(f[len(LIB):],note(os.path.basename(f),2)) for f in sorted(glob.glob(LIB+d+'/**/*.wav',recursive=True)) if re.search(pat,os.path.basename(f))][::every]
g=named(C+'Idiophones/Friction Idiophones/Wine Glasses/Sustains/Slow',r'[A-G]#?\d',2) or named(C+'Idiophones/Friction Idiophones/Wine Glasses/Sustains',r'[A-G]#?\d',2);print('glasses',[(os.path.basename(f),n) for f,n in g][:3]);one('Wine Glasses',65,[(f,4,1.4,n,1.3) for f,n in g[:6]],dict(a=.3,r=.9))
g=named(C+'Chordophones/Zithers/Psaltery, Bowed and Plucked/LongBow',r'LongBow');one('Bowed Psaltery',66,[(f,3.0,1.2,n,1.3) for f,n in g],dict(a=.12,r=.7))
g=named(C+'Idiophones/Plucked Idiophones/Kalimba, Tanzania',r'pluck',3);one('Kalimba',67,[(f,1.8,None,n,1.3) for f,n in g],dict(a=.001,r=.6))
g=named(C+'Idiophones/Plucked Idiophones/Mbira Mavembe (Gandanga), Zimbabwe, Low G',r'Normal',3);one('Mbira',68,[(f,1.8,None,n,1.3) for f,n in g],dict(a=.001,r=.6))
g=named(C+'Idiophones/Struck Idiophones/Hand Chimes',r'sus',3);one('Hand Chimes',69,[(f,2.4,None,n,1.3) for f,n in g],dict(a=.001,r=1.2))
# ---- cut straight from the game ----
Z=[]
for key,h in((36,4),(35,5),(38,6),(40,7),(41,16),(43,17),(45,18),(47,19),(48,8),(50,9),(42,0),(46,1),(44,20),(49,21),(51,12),(52,13),(53,14),(54,15),(55,22),(56,23)): kitz(Z,key,hit(h),1.6,name=f'Mars hit {h}',peak=.95,rate=22050,mono=1)
F.preset('Mars War Kit',128,8,[(F.inst('Mars War Kit',Z),{})]);Z=[]
for f,n,r in(('hold_8_bass',28,(0,29)),('hold_5_bass',31,(30,34)),('hold_7_bass',37,(35,127))):
    x=load(CUT+f+'.flac');x,lp,q=loop(x,a=.9,b=3.2,fade=.7);pd=tone(x,n,.9)[0];print('drone',n,round(pd,2));x,lp=down(norm(x,.85),lp,22050);Z.append(dict(s=F.sample('Mars '+f,x,22050,n,0,lp),key=r,root=n,a=.35,r=.9,tune=-(pd-n)*100))
F.preset('Mars Drone',0,48,[(F.inst('Mars Drone',Z),{})]);Z=[]
for f,n,r in(('hold_9_other',55,(0,58)),('hold_7_other',62,(59,127))):
    x=load(CUT+f+'.flac');x,lp,q=loop(x,a=1.0,b=3.2,fade=.8);x,lp=down(norm(x,.8),lp,22050);Z.append(dict(s=F.sample('Mars '+f,x,22050,n,0,lp),key=r,root=n,a=.8,r=1.4))
F.preset('Mars Haze',0,49,[(F.inst('Mars Haze',Z),{})]);one('Crystal Bell',50,[(FX+'18.flac',1.0,None,39,3)],dict(a=.001,r=.6))
x=load(FX+'46.flac');x,lp,q=loop(x,a=3,b=14,fade=1.5);x,lp=down(norm(x,.7),lp,22050);F.preset('Mars Wind',0,51,[(F.inst('Mars Wind',[dict(s=F.sample('Mars wind',x,22050,60,0,lp),key=(0,127),root=60,a=1,r=2)]),{})]);Z=[]
for k,i in enumerate((11,44,26,27,28,29,30,45,20,31)): kitz(Z,60+k,load(FX+f'{i}.flac',mono=False),4,name=f'Game sound {i}',peak=.9,rate=22050,mono=1)
for k,(a,b) in enumerate(((13.55,1.6),(15.1,2.0),(17.3,1.6),(4.0,2.2))): y=load(CUT+'movie.flac',mono=False);kitz(Z,72+k,y[int(a*SR):int((a+b)*SR)],3,name=f'Movie sweep {k}',peak=.9,rate=22050,mono=1)
F.preset('Mars Effects',128,9,[(F.inst('Mars Effects',Z),{})]);print('percussion, hive and game',round(time.time()-T0),'s',flush=True)
