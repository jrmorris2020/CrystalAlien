"""Bigger buttons for the phone, drawn to match the side panel: silver frame, orange plate, white signs with a black edge.
Every picture is drawn large once and brought down to one and two dots a point. usage: hud.py <out folder>"""
import sys,math,numpy as np,cv2,cairocffi as C
from PIL import Image
import os;HERE=os.path.dirname(os.path.abspath(__file__));ROOT=HERE.rsplit('/V2/',1)[0];sys.path.insert(0,HERE)
OUT=sys.argv[1] if len(sys.argv)>1 else ROOT+'/V2/mobile/src/new';Q=16
ORANGE=(238/255,120/255,0);GREEN=(122/255,180/255,20/255);SIDE={'good':ORANGE,'evil':GREEN}
def surf(w,h): s=C.ImageSurface(C.FORMAT_ARGB32,round(w*Q),round(h*Q));c=C.Context(s);c.scale(Q,Q);return s,c
def arr(s): a=np.frombuffer(s.get_data(),np.uint8).reshape(s.get_height(),s.get_width(),4).astype(np.float32);return a[...,[2,1,0,3]].copy()   # premultiplied
def down(a,k): h,w=a.shape[0]//k*k,a.shape[1]//k*k;return a[:h,:w].reshape(h//k,k,w//k,k,4).mean((1,3))
def plain(a): f=np.maximum(a[...,3:],1e-3)/255;o=a.copy();o[...,:3]=np.clip(a[...,:3]/f,0,255);return np.rint(o).clip(0,255).astype(np.uint8)
def rr(c,x,y,w,h,r):
    c.new_sub_path();c.arc(x+w-r,y+r,r,-math.pi/2,0);c.arc(x+w-r,y+h-r,r,0,math.pi/2);c.arc(x+r,y+h-r,r,math.pi/2,math.pi);c.arc(x+r,y+r,r,math.pi,1.5*math.pi);c.close_path()
def cut(c,x,y,w,h,k):
    """a plate with its corners cut off, like the frame round the radar"""
    c.move_to(x+k,y);c.line_to(x+w-k,y);c.line_to(x+w,y+k);c.line_to(x+w,y+h-k);c.line_to(x+w-k,y+h);c.line_to(x+k,y+h);c.line_to(x,y+h-k);c.line_to(x,y+k);c.close_path()
def key(c,x,y,w,h,k=4,plate=ORANGE):
    cut(c,x,y,w,h,k);c.set_source_rgb(0,0,0);c.fill()
    g=C.LinearGradient(0,y,0,y+h)
    for p,v in((0,.98),(.18,.80),(.55,.62),(.9,.44),(1,.34)): g.add_color_stop_rgb(p,v,v,v)
    cut(c,x+1,y+1,w-2,h-2,k-.4);c.set_source(g);c.fill()
    cut(c,x+3,y+3,w-6,h-6,k-1.2);c.set_source_rgb(0,0,0);c.fill()
    g=C.LinearGradient(0,y+4,0,y+h-4)
    for p,m in((0,1.12),(.45,1.0),(1,.80)): g.add_color_stop_rgb(p,*[min(1,v*m+(m-1)*.25*(m>1)) for v in plate])
    cut(c,x+4,y+4,w-8,h-8,k-1.6);c.set_source(g);c.fill()
def sign(c,path,edge=1.05,shade=True):
    """a white sign: soft shadow, black edge, white body with a light grey foot"""
    if shade:
        for i in range(5): c.save();c.translate(.9,1.3);path(c);c.set_source_rgba(0,0,0,.09);c.set_line_width(2*edge+1.8-i*.4);c.set_line_join(C.LINE_JOIN_ROUND);c.stroke_preserve();c.fill();c.restore()
    path(c);c.set_source_rgb(0,0,0);c.set_line_width(2*edge);c.set_line_join(C.LINE_JOIN_ROUND);c.stroke_preserve();c.set_source_rgb(1,1,1);c.fill()
def dollar(x,y,h):
    """the S of the original's sign with its bar, h high, centred on x,y"""
    def p(c):
        c.save();c.translate(x,y);k=h/24;c.scale(k,k)
        # two bends drawn as one thick band
        s=C.RecordingSurface(C.CONTENT_COLOR_ALPHA,None)
        pts=[];r=5.0;w=4.3
        def band(rad):
            o=[]
            for a in np.linspace(-18,-270,26): o.append((math.cos(math.radians(a))*rad*1.18,-4.7+math.sin(math.radians(a))*rad))
            return o
        top=[(math.cos(math.radians(a))*5.9,-4.6+math.sin(math.radians(a))*4.5) for a in np.linspace(-15,-270,30)];bot=[(math.cos(math.radians(a))*5.9,4.4+math.sin(math.radians(a))*4.5) for a in np.linspace(-90,165,30)]
        L=top+bot;P=np.array(L);T=np.gradient(P,axis=0);N=np.stack([-T[:,1],T[:,0]],1);N/=np.linalg.norm(N,axis=1)[:,None];A=P+N*w/2;B=P-N*w/2
        c.move_to(*A[0]);[c.line_to(*q) for q in A[1:]];[c.line_to(*q) for q in B[::-1]];c.close_path()
        
        for y0,y1 in((-12,-6),(6,12)): c.new_sub_path();c.move_to(-1.7,y0);c.line_to(-1.7,y1);c.line_to(1.7,y1);c.line_to(1.7,y0);c.close_path()
        c.restore()
    return p
def wrench(x,y,L,a):
    """an open-ended spanner of length L"""
    def p(c):
        c.save();c.translate(x,y);c.rotate(math.radians(a));k=L/36;c.scale(k,k);R=6.9;g=2.9
        def jaw(s):
            # head: a disc with a slot cut into it, pointing outwards
            o=[];x0=s*11.4;t0=math.degrees(math.asin(g/R))
            for t in np.linspace(t0,180-22,22): o.append((x0+s*math.cos(math.radians(t))*R,math.sin(math.radians(t))*R))
            return o,x0
        a1,x1=jaw(1);a2,x2=jaw(-1);h=2.9
        up=[(q[0],q[1]) for q in a1];lo=[(q[0],-q[1]) for q in a1]
        c.move_to(x1+1.2,g);[c.line_to(*q) for q in up];c.line_to(a1[-1][0]-1.5,h)
        l2=[(q[0],q[1]) for q in a2]
        c.line_to(l2[-1][0]+1.5,h);[c.line_to(*q) for q in l2[::-1]];c.line_to(x2-1.2,g);c.line_to(x2-.2,0);c.line_to(x2-1.2,-g)
        [c.line_to(q[0],-q[1]) for q in l2];c.line_to(l2[-1][0]+1.5,-h);c.line_to(a1[-1][0]-1.5,-h);[c.line_to(*q) for q in lo[::-1]];c.line_to(x1+1.2,-g);c.line_to(x1+.2,0);c.close_path();c.restore()
    return p
def cross(x,y,r,w):
    def p(c):
        c.save();c.translate(x,y);c.rotate(math.pi/4);h=w/2;c.move_to(-h,-r);c.line_to(h,-r);c.line_to(h,-h);c.line_to(r,-h);c.line_to(r,h);c.line_to(h,h);c.line_to(h,r);c.line_to(-h,r);c.line_to(-h,h);c.line_to(-r,h);c.line_to(-r,-h);c.line_to(-h,-h);c.close_path();c.restore()
    return p
def bars(x,y,w,h,g):
    def p(c): c.rectangle(x-g/2-w,y-h/2,w,h);c.new_sub_path();c.rectangle(x+g/2,y-h/2,w,h)
    return p
def word(c,s,x,y,size):
    c.select_font_face('DejaVu Sans Condensed',C.FONT_SLANT_NORMAL,C.FONT_WEIGHT_BOLD);c.set_font_size(size);e=c.text_extents(s);c.move_to(x-e[2]/2-e[0],y);c.text_path(s);c.set_source_rgb(0,0,0);c.set_line_width(2.4);c.set_line_join(C.LINE_JOIN_ROUND);c.stroke_preserve();c.set_source_rgb(1,1,1);c.fill()
def save(name,s,back=None):
    a=arr(s)
    for k,n in((Q,''),(Q//2,'@2')):
        o=down(a,k)
        if back is not None: b=back[n];o=np.dstack([o[...,:3]+b*(1-o[...,3:]/255),np.full(o.shape[:2],255,np.float32)])
        Image.fromarray(plain(o)).save(f'{OUT}/{name}{n}.png')
def panel(side):
    """the top of the side panel, 150 x 29: money on the left, two big keys on the right"""
    from swfart import bitmap
    import zipfile,io,struct
    one=bitmap(4511)[0][...,:3].astype(np.float32);z=zipfile.ZipFile(ROOT+'/original/hd.zip');q=z.read('4511.jpg');n=struct.unpack('<I',q[:4])[0];two=np.array(Image.open(io.BytesIO(q[4:4+n])).convert('RGB')).astype(np.float32)
    def bare(p,k):
        # the brushed metal without the old bar: every row takes its shade from the untouched strip at the left edge and the right one
        o=p[:29*k,:150*k].copy();L=p[:29*k,1*k:3*k].mean(1,keepdims=True)
        for y in range(29*k):
            v=(one[min(28,y//k),1:3].mean()+one[min(28,y//k),147:149].mean())/2
            row=p[(300*k)+(y%(2*k)),4*k:6*k].mean() if False else None
        return o
    B={}
    for k,n in((1,''),(2,'@2')):
        p=(one if k==1 else two);m=p[:29*k,:150*k].copy()
        # light and dark rows of the metal, 2 points apart, over a slope from light at the rim to darker in the middle
        x=np.arange(150*k)/k;yy=np.arange(29*k)/k;edge=np.minimum(x,149.5-x);base=226-74*np.clip(edge/16,0,1)**.8;tone=base[None]*np.ones((29*k,1));tone*=(1+.018*np.where((yy.astype(int)%2)==0,1,-1))[:,None];tone*=(1-.10*np.clip((yy-20)/9,0,1))[:,None]
        o=np.repeat(tone[...,None],3,2);o[:1*k]=m[:1*k];keep=np.zeros((29*k,150*k),bool);keep[:, :1*k]=True;keep[:, 149*k:]=True;keep[27*k:, 33*k:116*k]=True;o[keep]=m[keep];B[n]=np.clip(o,0,255)
    s,c=surf(150,29)
    # the money's bar
    c.move_to(4,3.5);c.line_to(63,3.5);c.line_to(63,25.5);c.line_to(14,25.5);c.line_to(4,12);c.close_path()
    for i in range(5): c.save();c.translate(0,1.2);c.set_source_rgba(0,0,0,.08);c.set_line_width(5-i);c.set_line_join(C.LINE_JOIN_ROUND);c.stroke_preserve();c.restore()
    c.set_source_rgb(0,0,0);c.set_line_width(2);c.stroke_preserve();c.set_source_rgb(*SIDE[side]);c.fill()
    for x in(65,107.5):
        c.save();cut(c,x,1.6,41,27,4.5);c.set_source_rgba(0,0,0,.35);c.fill();c.restore();key(c,x,.6,41,27,4.5,SIDE[side])
    sign(c,dollar(85.5,14.1,21.5));sign(c,wrench(128,14.1,33,-32));save('hud_top_'+side,s,B)
def buttons(side):
    s,c=surf(56,52);cut(c,3,4,51,46,6);c.set_source_rgba(0,0,0,.35);c.fill();key(c,2,2,51,46,6,SIDE[side]);sign(c,bars(27.5,25,6.4,20,6.6),1.2);save('hud_pause_'+side,s)
    s,c=surf(66,60);cut(c,8,4,51,46,6);c.set_source_rgba(0,0,0,.35);c.fill();key(c,7,2,51,46,6,SIDE[side]);sign(c,cross(32.5,23.5,12.6,7.0),1.2);word(c,'DESELECT',32.5,56.5,10.4);save('hud_clear_'+side,s)
    # a lit key: what lies over sell or repair while it is in use
    s,c=surf(41,27)
    for i in range(6): cut(c,2.6+i*.55,2.6+i*.55,35.8-i*1.1,21.8-i*1.1,3.6-i*.2);c.set_source_rgba(1,1,.6,.55-.085*i);c.set_line_width(1.3);c.stroke()
    cut(c,1.3,1.3,38.4,24.4,4.1);c.set_source_rgba(1,1,.45,1);c.set_line_width(2.6);c.stroke();save('hud_lit',s)
def turned(c,x,y,a,k,pts):
    """a closed outline, turned by a degrees and drawn k times as large round x,y"""
    c.save();c.translate(x,y);c.rotate(math.radians(a));c.scale(k,k);c.move_to(*pts[0]);[c.line_to(*q) for q in pts[1:]];c.close_path();c.restore()
def arrow(x,y,s,a=0):
    return lambda c: turned(c,x,y,a,s,[(12,0),(1,-10),(1,-4.2),(-11,-4.2),(-11,4.2),(1,4.2),(1,10)])
def wand(x,y):
    def star(c,x,y,r):
        c.new_sub_path();[c.line_to(x+math.cos(math.radians(i*45-90))*(r if i%2==0 else r*.36),y+math.sin(math.radians(i*45-90))*(r if i%2==0 else r*.36)) for i in range(8)];c.close_path()
    def p(c):
        turned(c,x,y,-45,1,[(-16,-2.3),(6,-2.3),(6,2.3),(-16,2.3)]);star(c,x+8.2,y-8.2,8.4);star(c,x-6.5,y-8.5,4.6);star(c,x+9,y+6.5,4.2)
    return p
def swap(x,y):
    """two arrows that chase each other round a ring"""
    def p(c):
        for a in(0,180):
            c.save();c.translate(x,y);c.rotate(math.radians(a));t0,t1=math.radians(196),math.radians(318)
            c.new_sub_path();c.arc(0,0,13.2,t0,t1);h=lambda r,t:(math.cos(t)*r,math.sin(t)*r)
            c.line_to(*h(17.6,t1));c.line_to(*h(10.6,t1+.78));c.line_to(*h(4.6,t1));c.line_to(*h(8.6,t1));c.arc_negative(0,0,8.6,t1,t0);c.close_path();c.restore()
    return p
def bin_(x,y):
    def p(c):
        c.new_sub_path();c.move_to(x-9.4,y-6.2);c.line_to(x+9.4,y-6.2);c.line_to(x+7.6,y+13);c.line_to(x-7.6,y+13);c.close_path()
        c.new_sub_path();c.move_to(x-12,y-11.6);c.line_to(x-4.2,y-11.6);c.line_to(x-3,y-14.6);c.line_to(x+3,y-14.6);c.line_to(x+4.2,y-11.6);c.line_to(x+12,y-11.6);c.line_to(x+12,y-8);c.line_to(x-12,y-8);c.close_path()
    return p
def slots(c,x,y):
    for d in(-4.2,0,4.2): c.move_to(x+d,y-2.6);c.line_to(x+d*.86,y+9.4)
    c.set_source_rgb(0,0,0);c.set_line_width(1.7);c.set_line_cap(C.LINE_CAP_ROUND);c.stroke()
def trooper(x,y,k):
    """head and shoulders"""
    def p(c):
        c.save();c.translate(x,y);c.scale(k,k);c.new_sub_path();c.arc(0,-6.4,4.7,0,2*math.pi);c.close_path()
        c.new_sub_path();c.move_to(-8.2,9);c.line_to(-8.2,4.4);c.curve_to(-8.2,.8,-5.8,-.2,-3.6,-.2);c.line_to(3.6,-.2);c.curve_to(5.8,-.2,8.2,.8,8.2,4.4);c.line_to(8.2,9);c.close_path();c.restore()
    return p
def army(side):
    """the key that selects the army: three of them, the front one over the others"""
    s,c=surf(66,60);cut(c,8,4,51,46,6);c.set_source_rgba(0,0,0,.35);c.fill();key(c,7,2,51,46,6,SIDE[side])
    for x in(22.2,42.8): sign(c,trooper(x,23.4,.92),1.2)
    sign(c,trooper(32.5,26.4,1.16),1.2);word(c,'ARMY',32.5,56.5,10.4);save('hud_army_'+side,s)
def lit(name,w,h,k):
    """what lies over a key while it is in use"""
    s,c=surf(w,h)
    for i in range(7): cut(c,3+i*.6,3+i*.6,w-6-i*1.2,h-6-i*1.2,k-1.2-i*.2);c.set_source_rgba(1,1,.6,.55-.075*i);c.set_line_width(1.4);c.stroke()
    cut(c,1.4,1.4,w-2.8,h-2.8,k);c.set_source_rgba(1,1,.45,1);c.set_line_width(2.8);c.stroke();save(name,s)
def more(side):
    """the four keys of the debug mode, and the bin for a building nobody wants"""
    for n,p in(('prev',arrow(27.5,25,1.05,180)),('wand',wand(27,25.6)),('swap',swap(27.5,25)),('next',arrow(27.5,25,1.05))):
        s,c=surf(56,52);cut(c,3,4,51,46,6);c.set_source_rgba(0,0,0,.35);c.fill();key(c,2,2,51,46,6,SIDE[side]);sign(c,p,1.2);save(f'hud_{n}_{side}',s)
    s,c=surf(66,60);cut(c,8,4,51,46,6);c.set_source_rgba(0,0,0,.35);c.fill();key(c,7,2,51,46,6,SIDE[side]);sign(c,bin_(32.5,25.6),1.2);slots(c,32.5,25.6);word(c,'REFUND',32.5,56.5,10.4);save('hud_bin_'+side,s)
def slider():
    """a groove 180 wide, its orange filling as one column, and the knob"""
    s,c=surf(184,18);g=C.LinearGradient(0,2,0,16)
    for p,v in((0,.42),(.4,.72),(1,.95)): g.add_color_stop_rgb(p,v,v,v)
    rr(c,1,3,182,12,6);c.set_source_rgb(0,0,0);c.fill();rr(c,2,4,180,10,5);c.set_source(g);c.fill();rr(c,4,6,176,6,3);c.set_source_rgb(.10,.10,.11);c.fill();save('hud_groove',s)
    s,c=surf(4,6);g=C.LinearGradient(0,0,0,6)
    for p,m in((0,1.25),(.5,1),(1,.7)): g.add_color_stop_rgb(p,*[min(1,v*m) for v in ORANGE])
    c.rectangle(0,0,4,6);c.set_source(g);c.fill();save('hud_fill',s)
    s,c=surf(26,30);cut(c,3,3,22,26,5);c.set_source_rgba(0,0,0,.35);c.fill();key(c,1.5,1,22,26,5);save('hud_knob',s)
def pad():
    """a blank key, for the digits of an online match's code"""
    s,c=surf(92,58);cut(c,3,4,88,53,8);c.set_source_rgba(0,0,0,.35);c.fill();key(c,2,2,88,53,8);save('hud_pad',s)
if __name__=='__main__':
    if '--more' not in sys.argv:
        for k in SIDE: panel(k);buttons(k)
        slider();pad()
    for k in SIDE: more(k);army(k)
    lit('hud_key',51,46,6)
    o=Image.new('RGB',(2060,470),(176,96,56));y=6
    for k in SIDE:
        x=6
        for n,z in(('hud_top_'+k+'@2',2.5),('hud_pause_'+k,4),('hud_clear_'+k,4),('hud_prev_'+k,3),('hud_wand_'+k,3),('hud_swap_'+k,3),('hud_next_'+k,3),('hud_bin_'+k,3)): i=Image.open(f'{OUT}/{n}.png').convert('RGBA');i=i.resize((int(i.width*z),int(i.height*z)),0);o.paste(i,(x,y),i);x+=i.width+10
        y+=235
    o.save('/tmp/hudart.png')
