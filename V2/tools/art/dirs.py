import sys,os;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
from swfart import *
U=dict((l,fr) for l,fr in frames(X['unit']) if l)
def tree(i,d=0):
    t,q=L[AT[i]]
    if t!=39: return f'shape{i}'
    F=frames(i);return f'sprite{i}[{len(F)}]'+('('+','.join(sorted({tree(c[0],d+1) for l,f in F[:1] for c in f.values() if c[0] in AT}))+')' if d<4 else '')
def allframes(k,part='unit'):
    """pictures of every heading of a unit: list of (image, x, y)"""
    e=[v for v in U[k].values() if v[2]==part][0];c=e[0];F=frames(c);o=[]
    if len(F)>=16: return [draw(pics(c,0,0,g)) for g in range(len(F))]
    for l,f in F[:1]:
        for d,(cc,m,n) in sorted(f.items()):
            if cc in AT and L[AT[cc]][0]==39:
                G=frames(cc)
                if len(G)>4:
                    M=mat(m)
                    for g in range(len(G)): o.append(draw(pics(cc,(M[4]/20 if M else 0),(M[5]/20 if M else 0),g)))
                    return o
    return o
if __name__=='__main__':
    for k in('UA_good','UE_good','UF_good','UF_evil','UQ_evil'):
        c={v[2]:v[0] for v in U[k].values()}['unit'];print(k,tree(c)[:300])
    o=Image.new('RGB',(1560,900),(176,96,56));y=0
    for k in('UF_good','UE_good','UF_evil','UA_good'):
        fr=[f for f in allframes(k) if f[0] is not None];x=0;h=0;print(k,len(fr))
        for im,_,_ in fr[::max(1,len(fr)//8)][:8]:
            bb=im.getbbox();
            if not bb: continue
            im=im.crop(bb);im=im.resize((im.width*3,im.height*3),0)
            if x+im.width>1560: break
            o.paste(im,(x,y),im);x+=im.width+10;h=max(h,im.height)
        y+=h+10
    o.crop((0,0,1560,min(900,y))).save('/tmp/s.png')
