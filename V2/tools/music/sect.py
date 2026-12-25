import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from judge import *;bpm=float(sys.argv[2]);bars=int(sys.argv[3]);x,r=sf.read(sys.argv[1],always_2d=True,dtype='float32');bl=240/bpm
TT=[T[0],T[1],T[2],T[4],T[5],T[6]];print('bars      CE   CU   PC   PQ  | orch  midi metal drums tribal noise')
tot=[]
for b in range(0,bars,8):
    q=rate((x,r),b*bl,(b+8)*bl);c=clap((x,r),TT,b*bl,(b+8)*bl);tot.append(list(q.values()));print(f'{b:3d}-{b+8:3d} ',' '.join(f'{v:4.1f}' for v in q.values()),' | ',' '.join(f'{v:5.2f}' for v in c.values()),flush=True)
print('mean     ',' '.join(f'{v:4.2f}' for v in np.mean(tot,0)))
