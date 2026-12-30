"""The two games these sources make: the phone's and the desktop's. Every number that differs between them stands here, once.
They are about the screen and the hands. Nothing that decides a match may look at them (edits.py checks that): a phone and a
desktop play the same match by the same rules."""
import re,os,glob,hashlib
class Target:
    def __init__(s,name,**k):
        s.name=name;s.__dict__.update(k)
        s.OX=(s.W-600)//2          # the original's own screens are 600 wide: how far in they stand
        s.VX=s.HX+int(150*s.S)     # the map begins where the side panel ends
        s.VW=s.W-s.VX              # and takes the rest of the stage
        s.MID=s.VX+s.VW//2         # its middle
        s.CCOX=(s.W-866)//2        # the added screens are laid out for the phone's stage; this moves them
        s.DBX=s.MID-112            # the four keys of the debug mode, and its line of text
        s.DBT=s.VX+2
    def tok(s,t):
        """the @NAMES@ in the .as files"""
        return re.sub(r'@([A-Z]+)@',lambda m:str(getattr(s,m[1])).lower() if m[1]=='PC' else str(getattr(s,m[1])),t)
PHONE=Target('phone',PC=False,OUT='V2/mobile/CrystAlien.swf',
    W=866,HX=46,S=1.2,             # the stage's width (its height is 400), where the side panel starts, and how much larger it is drawn
    ICONS=3.75,                    # build icons on show in each column
    SNAP=190,                      # how far a building in hand may jump to where it fits: a finger is not that exact
    HOVER='(TOUCHING || CCLINGER) && this.MC.hitTest(PX,PY,true)',AT='{x:PX,y:PY}',   # what the pointer is on
    BAR=(1.5,-150),                # the bar at the foot of the title: how much wider, and how far moved
    LINKX=-54,LINKC=58,            # MISSIONS on that bar: the word and its arrow
    MISX=60,MISW=746,              # the list of missions: its panel,
    COLX=84,COLW=236,              # its first column and the way to the next,
    CELLT=102,CELLM=212,CELLW=228, # and in each cell the best time, the medal and how far a touch counts
    UPY=-58,DBM=244)               # the lines of news over the map: how much higher, and where with the debug mode's keys
PC=Target('pc',PC=True,OUT='V2/mobile/src/pc.swf',
    W=712,HX=0,S=1,ICONS=6,SNAP=0,HOVER='this.MC.hitTest(_root._xmouse,_root._ymouse,true)',AT='{x:_root._xmouse,y:_root._ymouse}',
    BAR=(1.386,-115),LINKX=-47,LINKC=66,MISX=87,MISW=692,COLX=108,COLW=220,CELLT=92,CELLM=200,CELLW=213,UPY=0,DBM=293)
def rules():
    """a name for everything that can decide a match, the same for both games. Two players meet online only when theirs agree"""
    H=os.path.dirname(os.path.abspath(__file__));f=glob.glob(H+'/*.as')+glob.glob(H+'/pc/*.as')+glob.glob(H+'/../play/*.js')+[H+'/'+n for n in('edits.py','build.py','target.py','map4.py','map5.py')]
    return hashlib.sha256(b''.join(open(x,'rb').read() for x in sorted(f) if os.path.basename(x) not in('main.js','sw.js','sets.js'))).hexdigest()[:8]
