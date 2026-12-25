"""The new pictures at two dots a point, straight from the large renders, finished like the one-dot ones: same colours, black edge."""
import sys,io,json,zipfile,struct,zlib,os,numpy as np,cv2,importlib.util
from PIL import Image
T='/tmp/go2';OUT=sys.argv[1];ROOT=__import__('os').path.abspath(__file__).rsplit('/V2/',1)[0]
sp=importlib.util.spec_from_file_location('art',ROOT+'/V1/mobile/src/art.py');A=importlib.util.module_from_spec(sp);sp.loader.exec_module(A)
def two(path,contrast=1.2,sat=1.08,gain=1.0,unsharp=.75):
    a=np.array(Image.open(path+'.png').convert('RGBA')).astype(np.float32)/255;H,W=a.shape[:2];h,w=H//2,W//2
    al=a[...,3:4];pre=a[...,:3]*al;box=lambda v,k: v.reshape(v.shape[0]//k,k,v.shape[1]//k,k,-1).mean((1,3))
    A2=box(al,2)[...,0];c=box(pre,2)/np.maximum(A2[...,None],1e-4);m=(A2>.02).astype(np.float32);bl=cv2.GaussianBlur(c*m[...,None],(0,0),2.0)/np.maximum(cv2.GaussianBlur(m,(0,0),2.0)[...,None],1e-3);c=c+unsharp*(c-bl)
    g=c@np.array([.299,.587,.114],np.float32);c=g[...,None]+(c-g[...,None])*sat;c=np.clip((c-.5)*contrast+.5,0,1)*gain
    # the figure with a soft edge, over the same figure grown by one point in black
    M=np.clip((A2-.30)/.40,0,1);big=(al[...,0]>.5).astype(np.uint8);k=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(9,9));E=box(cv2.dilate(big,k)[...,None].astype(np.float32),2)[...,0]
    E=np.maximum(cv2.GaussianBlur(E,(0,0),.6),M);o=np.dstack([c*M[...,None],E]);return np.clip(o,0,1)*255   # colours multiplied by their share of the opacity
def put(Z,B,key,p,cell):
    a=p[...,3]>6;ys,xs=np.flatnonzero(a.any(1)),np.flatnonzero(a.any(0));x0,y0=max(0,int(xs[0])//2-1),max(0,int(ys[0])//2-1);x1,y1=min(cell,int(xs[-1])//2+2),min(cell,int(ys[-1])//2+2)
    p=p[y0*2:y1*2,x0*2:x1*2].copy();p[...,3]=np.rint(p[...,3]/17)*17;p[...,:3]=np.minimum(p[...,:3],p[...,3:]);t,q=A.jpeg(p,82);B[key]=[x0,y0,x1-x0,y1-y0,int(t==35)];Z.writestr(key+'.jpg',q)
if __name__=='__main__':
    Z=zipfile.ZipFile(OUT,'w',zipfile.ZIP_STORED);B={}
    for n in('scout','skitter'):
        for p,nm in((0,'straight'),(1,'left'),(2,'right')):
            for k in range(16): put(Z,B,f'{n}_{nm}_{k}',two(f'{T}/{n}_{p}_{k}'),100)
    for k in range(16): put(Z,B,f'ravager_{k}',two(f'{T}/ravager_()_{k}'),120)
    for k in range(6): put(Z,B,f'leech_{k}',two(f'{T}/leech_{k}'),220)
    N=ROOT+'/V2/mobile/src/new/'
    for k in('US_good','US_evil','UR_evil','BL_evil'):
        f=N+f'mug_{k}@2.png'
        if os.path.exists(f): o=np.array(Image.open(f).convert('RGBA')).astype(np.float32);o[...,:3]*=o[...,3:]/255;t,q=A.jpeg(o,90);B['mug_'+k]=[0,0,50,30,int(t==35)];Z.writestr(f'mug_{k}.jpg',q)
    Z.writestr('box.json',json.dumps(B));Z.close();print(len(B),'pictures',round(os.path.getsize(OUT)/1e3),'KB')
