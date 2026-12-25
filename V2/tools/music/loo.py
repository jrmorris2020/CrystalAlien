"""What each instrument does for a section: the ratings without it and with it 3 dB louder."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import importlib;from judge import *;from band import hall,limit,eq,MT,SR,pb
name,sec,stf,LV=sys.argv[1],[int(v) for v in sys.argv[2].split('-')],sys.argv[3],float(sys.argv[4]);S=importlib.import_module(name).S;ST=np.load(stf,allow_pickle=True).item()
a,b=(int(S.t(v*S.bb)*SR) for v in sec);a0=max(0,a-int(1.6*SR));H=hall();D={}
for k in S.P:
    x=ST[k][a0:b].astype(np.float32)
    if np.abs(x).max()<2e-3: continue
    w=x*10**(S.P[k].k.get('send',-12)/20);w=np.stack([ss.fftconvolve(w[:,c],H[:,c])[:b-a0] for c in(0,1)],1);w=eq(('hp',140),(320,-2.5,.8))(w.T.astype(np.float32),SR).T;D[k]=(x+w)[a-a0:]
def score(P):
    x=sum(D[k]*10**(P.get(k,0)/20) for k in D);x=pb.Pedalboard([pb.HighpassFilter(28),pb.Compressor(-16,1.6,30,220)])(x.T.astype(np.float32),SR).T;x=eq(('ls',110,.3),(300,-1.2,.7),('hs',6500,3.0))(x.T.astype(np.float32),SR).T
    y=limit(x*10**((LV-MT.integrated_loudness(x))/20),.89).astype(np.float32);q=rate((y,SR));c=clap((y,SR),T[:2]);return q['PQ']+.7*q['CE']+.5*q['CU']+3*(c[T[0]]-c[T[1]]),q
s0,q0=score({});print('as is',round(s0,2),q0)
R=[]
for k in D: u,qu=score({k:-60});v,qv=score({k:3});R.append((u-s0,v-s0,k,qu));
for r in sorted(R,key=lambda r:-r[0]): print(f'{r[2]:15s} without {r[0]:+.2f}  +3 dB {r[1]:+.2f}  {r[3]}')
