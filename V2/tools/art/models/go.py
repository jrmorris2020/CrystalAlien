import sys,os,time;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE);REF=os.path.dirname(HERE)+'/ref/'
from kit import *;import models,post
from PIL import Image
S=dict(quake=(130,100,(12,4,15),-42),maw=(130,100,(18,0,14),-52),path=(64,52,(10,-2,12),-48),brute=(76,60,(10,2,15),-55),bay=(196,150,(12,4,20),-16),spire=(180,150,(16,6,34),0))
for n in sys.argv[1:]:
    t=time.time();w,h,c,rz=S[n];reset();root(rz).scale=[dict(brute=.86).get(n,1)]*3;getattr(models,n)();shot(f'/tmp/r_{n}',w,h,center=c,ss=6,samples=32);o,q=post.sprite(f'/tmp/r_{n}',ss=6,contrast=1.2,sat=1.08,gain=1.0,unsharp=.7);o.save(fREF+'{n}.png');q.save(fREF+'{n}_s.png')
    j=post.join(o,q);bb=j.getbbox();ob=o.getbbox();z=6 if w<80 else 5;bg=Image.new('RGBA',j.size,(176,96,56,255));bg.alpha_composite(j);big=bg.resize((w*z,h*z),0)
    r=Image.open(f'/tmp/r_{n}.png');g=Image.new('RGBA',r.size,(176,96,56,255));g.alpha_composite(r);g=g.resize((w*z,h*z),1);O=Image.new('RGB',(w*z*2+w+8,h*z),(176,96,56));O.paste(big.convert('RGB'),(0,0));O.paste(g.convert('RGB'),(w*z+4,0));O.paste(bg.convert('RGB'),(w*z*2+8,4));O.save(f'/tmp/v_{n}.png');print(n,'sprite',ob[2]-ob[0],'x',ob[3]-ob[1],round(time.time()-t,1),'s')
