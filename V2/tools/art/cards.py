import sys,os;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
from swfart import *
from dirs import U,allframes
from PIL import ImageDraw,ImageFont,ImageFilter
G=Image.open(HERE+'/ref/ground.png').convert('RGBA')
def ground(w,h,ox,oy):
    o=Image.new('RGBA',(w,h))
    for y in range(-oy,h,500):
        for x in range(-ox,w,500): o.paste(G,(x,y))
    return o
def half(p): a=np.array(p);a[...,3]=a[...,3]//2;return Image.fromarray(a)
def old(im,k,d,x,y):
    """an original unit at heading d (0 away, 8 towards us), its feet about at x,y"""
    for part in('shadow','unit'):
        p,ox,oy=allframes(k,part)[d]
        if p is None: continue
        if part=='unit': ref=(ox,oy,p)
    u=ref[2].getbbox();cx=ref[0]+(u[0]+u[2])//2;cy=ref[1]+u[3]
    for part in('shadow','unit'):
        p,ox,oy=allframes(k,part)[d]
        if p is not None: im.alpha_composite(half(p) if part=='shadow' else p,(max(0,x-cx+ox),max(0,y-cy+oy)))
def new(im,n,x,y,shadow=True):
    a=Image.open(f'{HERE}/ref/{n}.png');s=Image.open(f'{HERE}/ref/{n}_s.png');b=a.getbbox();dx,dy=x-(b[0]+b[2])//2,y-b[3]
    for p in((s,a) if shadow else (a,)):
        q=Image.new('RGBA',im.size);q.paste(p,(dx,dy));im.alpha_composite(q)
def base(im,x,y,k=1567,scale=1.0):
    p,ox,oy=draw(pics(k));p=p.resize((int(p.width*scale),int(p.height*scale)),1);im.alpha_composite(p,(x-p.width//2,y-p.height//2))
F=lambda s: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',s)
def card(scene,name,sub,fn,z=4):
    w,h=scene.size;o=scene.convert('RGB').resize((w*z,h*z),0);d=ImageDraw.Draw(o);pad=14
    m=scene.convert('RGB');X0,Y0=w*z-w-pad,h*z-h-pad;d.rectangle((X0-3,Y0-3,X0+w+2,Y0+h+2),fill=(20,20,22));o.paste(m,(X0,Y0));d.text((X0+4,Y0-20),'ACTUAL SIZE (1X)',font=F(12),fill=(255,255,255),stroke_width=2,stroke_fill=(0,0,0))
    d.text((pad,pad-2),name,font=F(30),fill=(255,255,255),stroke_width=3,stroke_fill=(0,0,0));d.text((pad,pad+36),sub,font=F(15),fill=(255,214,120) ,stroke_width=2,stroke_fill=(0,0,0));o.save(fn);return o
if __name__=='__main__':
    O=HERE+'/out/';os.makedirs(O,exist_ok=True)
    s=ground(240,146,20,10);old(s,'UE_good',7,196,62);new(s,'quake',86,122);old(s,'UA_good',7,150,60);old(s,'UA_good',7,166,76);card(s,'QUAKE RIG','HUMAN VEHICLE',O+'1_quake_rig.png')
    s=ground(240,146,250,140);old(s,'UE_evil',7,196,62);new(s,'maw',88,120);old(s,'UA_evil',7,146,52);old(s,'UA_evil',7,164,70);card(s,'TUNNEL MAW','ALIEN VEHICLE',O+'2_tunnel_maw.png')
    s=ground(190,116,40,190);old(s,'UF_good',6,136,68);new(s,'path',46,90);old(s,'UA_good',6,80,96);card(s,'PATHFINDER','HUMAN SOLDIER',O+'3_pathfinder.png',5)
    s=ground(190,116,140,330);old(s,'UA_evil',7,30,66);old(s,'UA_evil',7,44,84);new(s,'brute',78,100);old(s,'UE_evil',6,140,56);card(s,'HIVE BRUTE','ALIEN SOLDIER',O+'4_hive_brute.png',5)
    s=ground(270,180,250,20);base(s,116,118,1567,1.05);new(s,'bay',112,150);old(s,'UE_good',10,110,120);old(s,'UA_good',8,202,80);old(s,'UB_good',7,220,92);card(s,'REPAIR BAY','HUMAN BUILDING',O+'5_repair_bay.png')
    s=ground(270,180,0,60);base(s,112,120,1571,1.05);new(s,'spire',108,150);old(s,'UA_evil',7,190,84);old(s,'UA_evil',6,208,96);old(s,'UE_evil',8,220,56)
    card(s,'SHIELD SPIRE','ALIEN BUILDING',O+'6_shield_spire.png')
    fs=sorted(f for f in os.listdir(O) if f[0].isdigit());w=700;o=Image.new('RGB',(w*3,900));
    for i,f in enumerate(fs): a=Image.open(O+f);a=a.resize((w-8,int(a.height*(w-8)/a.width)),1);o.paste(a,((i%3)*w,(i//3)*440))
    o.save('/tmp/s.png')
