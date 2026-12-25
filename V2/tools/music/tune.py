"""Finds the balance between groups of instruments that both listening models like best, within a few dB of the hand-made mix."""
import sys,json,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import importlib;from judge import *;from band import hall,limit,eq,MT,SR,pb
name,sec,out=sys.argv[1],[int(v) for v in sys.argv[2].split('-')],sys.argv[3];sg=importlib.import_module(name);S=sg.S;ST=np.load(sys.argv[4],allow_pickle=True).item()
G=dict(brass=['Horns','Horns Stac','Trombones','Trombones Stac','Tuba','Trumpets','Trumpets Stac','Horn solo'],high=['Violins Spic','Violins Sus','Violins Trem'],low=['Celli Spic','Violas Spic','Basses Spic','Violas Sus','Celli Sus','Basses Sus','Violas Trem','Celli Trem','Celli Theme','Violas Theme'],guitar=['Power','Chug','Lead'],bass=['Bass'],kit=['Kit'],war=['War','Mars Kit','Timpani','Timp Roll'],metal=['Metal','Cymbals'],hive=['Hive Perc','Didge','Didge Calls','Kalimba','Mbira'],air=['Glass','Psaltery','Bell','Wind','Haze','Drone','Mars FX'])
if sec[0]>=48 and sec[1]<=64: G=dict(theme=['Celli Theme','Violas Theme'],lowstr=['Basses Sus','Celli Sus'],trem=['Violins Trem'],perc=['Hive Perc'],didge=['Didge','Didge Calls'],mbira=['Mbira'],kalimba=['Kalimba'],glass=['Glass'],psalt=['Psaltery'],bell=['Bell','Mars FX'],pad=['Haze','Wind'],drone=['Drone'],war=['War','Timpani'])
a,b=(int(S.t(v*S.bb)*SR) for v in sec);pre=int(1.6*SR);a0=max(0,a-pre);H=hall();D={};Wt={}
for g,L in G.items():
    d=np.zeros((b-a0,2));w=np.zeros((b-a0,2))
    for k in L:
        if k in ST: x=ST[k][a0:b].astype(np.float32);d+=x;w+=x*10**(S.P[k].k.get('send',-12)/20)
    if np.abs(d).max()<1e-3: continue
    w=np.stack([ss.fftconvolve(w[:,c],H[:,c])[:b-a0] for c in(0,1)],1);w=eq(('hp',140),(320,-2.5,.8))(w.T.astype(np.float32),SR).T;D[g]=d[a-a0:];Wt[g]=w[a-a0:]
def render(P):
    x=sum((D[g]+Wt[g]*10**(P.get('hall',0)/20))*10**(P.get(g,0)/20) for g in D);x=pb.Pedalboard([pb.HighpassFilter(28),pb.Compressor(-16,1.6,30,220)])(x.T.astype(np.float32),SR).T
    x=eq(('ls',110,.5+P.get('sub',0)),(300,-1.2+P.get('mud',0),.7),(3000,P.get('bite',0),.6),('hs',6500,1+P.get('shine',0)))(x.T.astype(np.float32),SR).T
    x=x*10**((LV-MT.integrated_loudness(x))/20);return limit(x,.89)
LV=float(sys.argv[5]) if len(sys.argv)>5 else -11.5
N=0
def score(P):
    global N;N+=1;y=render(P).astype(np.float32);q=rate((y,SR));c=clap((y,SR),T[:2]);s=q['PQ']+.7*q['CE']+.5*q['CU']+3*(c[T[0]]-c[T[1]])-.012*sum(v*v for v in P.values());return s,q,c
P={k:0. for k in [*D,'hall','sub','mud','bite','shine']};best=score(P);first=best;print(sec,'start',round(best[0],3),best[1],flush=True)
for step in(2.0,1.0):
    for k in list(P):
        for d in(step,-step):
            moved=False
            while abs(P[k]+d)<=8:
                Q={**P,k:P[k]+d};s=score(Q)
                if s[0]>best[0]+.012: best=s;P=Q;moved=True
                else: break
            if moved: break
    print(sec,step,round(best[0],3),{k:v for k,v in P.items() if v},best[1],N,flush=True)
json.dump(dict(sec=sec,P=P,start=first[:2],end=best[:2]),open(out,'w'));sf.write(out.replace('.json','.wav'),render(P),SR)
