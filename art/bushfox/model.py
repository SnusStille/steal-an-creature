"""Bloomwake • Mossy Bushfox. Blender 4.3. See README for the build command.
Coordinates: X transverse, -Y towards the snout, Z up. All paint is authored here.
"""
import bpy, bmesh, sys, os, math, random, json, struct
from math import sin, cos, pi, tau, radians, atan2, sqrt
from pathlib import Path
from mathutils import Vector as V, Matrix, Euler
import numpy as np
from PIL import Image, ImageDraw
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(Path(__file__).parent))
OUT=ROOT/'assets/bushfox'
TEMP=ROOT/'build/fox'
for p in (TEMP,OUT/'previews',OUT/'clips'):p.mkdir(exist_ok=True,parents=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
random.seed(31)
rng=random.Random(31)
noise=np.random.default_rng(26)
X,Y,Z=V((1,0,0)),V((0,1,0)),V((0,0,1))
def mix(a,b,t):return a*(1-t)+b*t
def clamp(t):return max(0,min(1,t))
def rgb(hexcode):
    if not isinstance(hexcode,str):return hexcode
    return np.array(tuple(bytes.fromhex(hexcode)),float)
def ramp(colors,t):
    t=clamp(t)*(len(colors)-1)
    i=min(len(colors)-2,int(t))
    return mix(rgb(colors[i]),rgb(colors[i+1]),t-i)
def two(a,b,t):
    t=clamp(t)
    return {a:1-t,b:t}
# Each sweep owns a continuous strip of the UV atlas with 5 px bleed.
verts=[]; faces=[]; uv=[]; weights=[]; patches=[]; cols=[]; components=[]
def strip(tag,rows,colors,bone,finish='coat',smooth=False,cap=True):
    n=len(rows[0]); m=len(rows)
    start=len(verts)
    idx=len(patches)
    grid=[]
    for i,ring in enumerate(rows):
        line=[]
        for j,p in enumerate(ring):
            t=i/(m-1); a=j*tau/n
            col=rgb(colors(t,a,p,i,j) if callable(colors) else ramp(colors,t))
            if finish in ('coat','leaf','moss'):col=col*rng.uniform(.964,1.033)
            line.append(col)
            verts.append(tuple(p))
            cols.append(col)
            w=bone(t,a,p,i,j) if callable(bone) else bone
            weights.append({w:1} if isinstance(w,str) else w)
        grid.append(line+[line[0]])
    def f(*pairs):
        faces.append(tuple(start+i*n+j%n for i,j in pairs))
        uv.append((idx,[(j/n,i/(m-1)) for i,j in pairs],smooth))
    for i in range(m-1):
        for j in range(n):
            f((i,j),(i,j+1),(i+1,j+1),(i+1,j))
    if cap:
        for i in (0,m-1):
            # caps are small end sections
            for j in range(1,n-1):f((i,0),(i,j+1),(i,j)) if i==0 else f((i,0),(i,j),(i,j+1))
    patches.append((tag,grid,finish))
    components.append((tag,start,len(verts)))
def sweep(tag,profile,n,color,bone,axis=X,normal=None,finish='coat',smooth=False,deform=None):
    centers=[V(p[:3]) for p in profile]
    rows=[]
    for i,(p,c) in enumerate(zip(profile,centers)):
        z=(V(normal) if normal is not None else centers[min(i+1,len(centers)-1)]-centers[max(0,i-1)]).normalized()
        y=z.cross(axis).normalized()
        x=y.cross(z).normalized()
        row=[]
        for j in range(n):
            a=tau*j/n
            v=c+x*(p[3]*cos(a))+y*(p[4]*sin(a))
            row.append(deform(v,i,a) if deform else v)
        rows.append(row)
    strip(tag,rows,color,bone,finish,smooth)
def lock(tag,path,w,h,bone,palette,axis=X,n=6,material='coat',smooth=False):
    a,b,c=map(V,path)
    curve=[]
    for t,r in [(0,.18),(.31,.91),(.58,1),(.84,.5),(1,.015)]:
        p=a*(1-t)**2+b*2*t*(1-t)+c*t*t
        curve.append((*p,w*r,h*r))
    sweep(tag,curve,n,palette,bone,axis,finish=material,smooth=smooth)
def leaf(path,w,bone,tone=0,axis=X,tag="Leaf"):
    a,b,c=map(V,path)
    shades=[['224227','557C22','A1C531'],['4C671B','93B923','C9DD42'],['113D2C','286132','688D27'],['192F22','375932','668138']][tone]
    curve=[]
    for t,r in [(0,.035),(.34,.88),(.58,1),(1,.012)]:
        p=a*(1-t)**2+b*2*t*(1-t)+c*t*t
        curve.append((*p,w*r,w*.31*r))
    def dye(t,angle,p,i,j):
        return ramp(shades,t)*[.85,1.12,.96,.93][j]
    sweep(tag,curve,4,dye,bone,axis,finish='leaf')
def speck(tag,c,r,b,color,n=8):
    c=V(c)
    prof=[(*(c+Z*r[2]*sin(a)),r[0]*max(.01,cos(a)),r[1]*max(.01,cos(a))) for a in [-1.57,-.72,0,.72,1.57]]
    sweep(tag,prof,n,[color,color],b,finish='shine',smooth=True)
def stroke(tag,points,w,b,clr,axis=Y):
    curve=[(*p,w*r,w*r) for p,r in zip(points,[.18]+[1]*(len(points)-2)+[.18])]
    sweep(tag,curve,5,[clr,clr],b,axis,finish='ink',smooth=True)
russet=['612D20','B9572C','E48241']
ivory=['B98A58','EEC793','FFF1C7']
fern=['233F24','51762A','9AC638']
dark='291820'
def side(s):return '.L' if s>0 else '.R'
# Torso with defined shoulder blade and tucked waist.
def trunk(t,a,p,i,j):
    return two('Spine','Pelvis',(p.y+.15)*1.3)
def flank(t,a,p,i,j):
    if p.z<.92:return ramp(ivory,(p.z-.5)*2)
    return ramp(['743623','BC5731','DF7837','B35021'],(p.z-.76)/1.07)
sweep('Barrel',[(0,-1.28,1.32,.08,.08),(0,-1.13,1.31,.39,.45),(0,-.84,1.27,.55,.63),
 (0,-.49,1.2,.56,.63),(0,-.19,1.17,.49,.53),(0,.2,1.19,.47,.45),(0,.48,1.18,.52,.52),
 (0,.81,1.2,.575,.568),(0,1.03,1.21,.52,.46),(0,1.26,1.23,.29,.28),(0,1.32,1.25,.04,.05)],14,flank,trunk,normal=Y)
sweep('Neck',[(0,-.78,1.05,.33,.41),(0,-.79,1.39,.51,.5),(0,-.89,1.69,.49,.45),(0,-1,2.11,.38,.37)],
      12,russet,lambda t,*_:two('Spine','Head',t*t),normal=Z)
# Digitigrade fore and hind chains with articulated hocks, pasterns and toe pads.
for s in (-1,1):
    for back in (False,True):
        k=('Rear' if back else 'Fore')+side(s)
        x=s*(.39 if back else .36)
        if back:
            prof=[(x, .81,1.64,.12,.17),(x,.77,1.43,.30,.38),(x,.72,1.19,.35,.42),
             (x,.58,.91,.314,.345),(x,.55,.77,.24,.25),(x,.78,.62,.18,.21),
             (x,.99,.47,.153,.178),(x,.995,.36,.127,.148),(x,.925,.18,.135,.15),(x,.90,.09,.13,.115)]
            y=.89
        else:
            prof=[(x,-.74,1.63,.105,.15),(x,-.774,1.40,.232,.27),(x,-.74,1.22,.257,.293),
             (x,-.66,.974,.201,.247),(x,-.60,.79,.181,.195),(x,-.68,.64,.148,.168),
             (x,-.77,.455,.14,.145),(x,-.80,.325,.125,.129),(x,-.81,.20,.135,.138),(x,-.85,.10,.131,.13)]
            y=-.85
        def skin(t,a,p,i,j):
            if i<2:return two('Pelvis' if back else 'Spine',k,.4+.5*i)
            if i<6:return two(k,'Shin'+k,(i-3)*.53)
            return two('Shin'+k,'Paw'+k,(i-7)*.64)
        def leg(t,a,p,i,j):
            return ramp(['36222A','542F2B','813D26','C45D2D','DD7935','A24927'],(p.z-.26+.052*sin(a*3))/1.28)
        sweep('Haunch' if back else 'Shoulder',prof,10,leg,skin,normal=-Z)
        paw='Paw'+k
        sweep('Foot',[(x,y-.05,.024,.178,.204),(x,y-.054,.068,.207,.235),(x,y-.05,.162,.213,.231),
           (x,y-.036,.242,.152,.174),(x,y,.294,.102,.107)],10,['301E23','49302E','60362C'],paw,normal=Z)
        for j in (-1,0,1):
            tx=x+j*.132; ty=y-.219+abs(j)*.032
            sweep('Toe',[(tx,ty,.018,.072,.089),(tx,ty,.062,.083,.115),(tx,ty,.152,.079,.106),
                (tx,ty+.028,.194,.06,.085),(tx,ty+.058,.213,.017,.024)],7,['2D1C21','442829','684032'],paw)
        for j in range(3):
            off=.96 if back else -.71
            z0=1.42 if back else 1.01
            leaf([(x+s*(.165 if back else .052),off-.16+j*.07,z0),(x+s*(.387 if back else .205),off-.23+j*.122,z0-.14),
                (x+s*((.334 if back else .204)+j*.017),off-(.35 if back else .271)+j*.147,z0-.45+.06*abs(j-1))],.106,k,j%2,Y)
# Chest ruff
sweep('Bib',[(0,-1.02,.62,.055,.05),(0,-1.08,.94,.278,.235),(0,-1.06,1.29,.43,.383),
    (0,-1.01,1.59,.48,.39),(0,-.98,1.91,.37,.31)],12,ivory,'Spine',normal=Z)
for s in (-1,1):
    for j in range(3):
        x=.07+.129*j
        lock('Ruff',[(s*x,-1.22,1.72),(s*(x+.06),-1.55+j*.06,1.29),
            (s*(x+.023),-1.37+.063*j,.81+.142*j)],.149,.112,'Spine',ivory)
    for j in range(5):
        a=.76+j*.5
        v=V((s*sin(a),-cos(a),0))
        c=V((0,-.87,1.62))
        leaf([c+v*.19+Z*.22,c+v*.64,c+v*.685-Z*(.58-.076*j)],.19,'Spine',j%3,v.cross(Z),'Mantle')
        leaf([c+v*.22+Z*.28,c+v*.7+Z*.06,c+v*.80-Z*(.27-.04*j)],.148,'Spine',1-j%2,v.cross(Z),'Mantle')
lock('Keel',[(0,-1.26,1.78),(0,-1.58,1.35),(0,-1.43,.976)],.22,.095,'Spine',ivory)
# Broad faceted face; dark frontal blaze transitions to cream cheek markings
def headpaint(t,a,p,i,j):
    z=p.z
    if z<2.13+.106*(abs(p.x)**1.35) and p.y<-.50:
        return ramp(['D09859','F8DCAA','FFEAC8'],(z-1.74)*2.65)
    c=ramp(['803420','D2662E','DE793B','A34A22'],(z-1.90)/1.20)
    if p.y<-1.29:c=mix(c,rgb('8F3C20'),.47*clamp(1-abs(p.x)*3.1))
    return c
sweep('Mask',[(0,-1.16,1.762,.19,.3),(0,-1.12,1.826,.48,.496),(0,-1.104,1.949,.75,.66),
 (0,-1.08,2.105,.897,.727),(0,-1.067,2.244,.934,.751),(0,-1.058,2.427,.895,.732),
 (0,-1.057,2.633,.84,.674),(0,-1.038,2.815,.716,.577),(0,-1.02,2.972,.573,.433),
 (0,-1,3.073,.364,.30),(0,-1,3.126,.083,.094)],22,headpaint,'Head',normal=Z)
for s in (-1,1):
    for j in range(3):
        lock('Cheek',[(s*.31,-1.33,2.04+j*.04),(s*.704,-1.42,1.878+.126*j),
            (s*(.87+.12*j),-1.134,1.93+.16*j)],.162,.14,'Head',ivory,Z)
    for j in range(3):
        leaf([(s*.67,-1,2.38-j*.19),(s*.91,-1.02,2.46-j*.197),
              (s*(1.145-.014*j),-1.11,2.51-.255*j)],.125,'Head',j%2,Z)
    # ears: inset folded lozenges nestled into the flared outer rim
    ear='Ear'+side(s)
    e=[(.499,-.933,2.541,.269,.236),(.62,-.947,2.771,.405,.261),
       (.779,-.935,3.045,.379,.218),(.914,-.90,3.375,.279,.164),
       (1.004,-.849,3.65,.145,.096),(1.095,-.768,3.926,.011,.014)]
    def earpaint(t,a,p,i,j):
        return ramp(['80391C','B9612A','B3592B','612F20','372225'],t)*(.90+.1*cos(2*a))
    sweep('Pinna',[(s*x,y,z,w,h) for x,y,z,w,h in e],12,earpaint,ear,normal=Z)
    sweep('Concha',[(s*x,y,z,w,h) for x,y,z,w,h in [
        (.629,-1.123,2.713,.127,.093),(.715,-1.143,2.936,.281,.079),
        (.84,-1.104,3.138,.231,.07),(.966,-1.021,3.426,.137,.04),(1.05,-.926,3.689,.005,.009)]],
        10,['FFF0C3','EAC290','A56643','542827'],ear,normal=Z)
    for j in range(2):
        lock('Ear down',[(s*.655,-1.132,2.74),(s*(.75+j*.096),-1.274,2.886),
             (s*(.759+j*.20),-1.185,3.224-j*.136)],.103,.054,ear,['DEB081','FFF0C8','FFECC3'])
    for j in range(2):
        leaf([(s*.994,-.847,3.637),(s*(1.08-.12*j),-.872,3.805),
            (s*(1.265-.332*j),-.963,3.914+.115*j)],.093,ear,1-j)
    leaf([(s*.476,-1.035,3.035),(s*.58,-1.134,3.173),(s*.534,-1.143,3.42)],.09,ear,0)
    # Eyes. Curved layered limbal ring, sclera, iris striations, eyelid and glints.
    eye='Eye'+side(s)
    c=V((s*.399,-1.675,2.414))
    ex=V((.898,s*.44,0)); ey=V((s*.44,-.898,0))
    def face(x,z,d):return c+ex*x+ey*d+Z*z
    # Inset cream orbital planes
    rows=[]
    for r in [1.035,1,.902,.62,.24,.01]:
        rows.append([face(r*.375*cos(a),.068+r*(.395*sin(a)+s*.049*cos(a)),
                         -.064+.106*(1-r*r)-(.043 if r>1 else 0)) for a in [tau*j/20 for j in range(20)]])
    strip('Hood',rows,['E9A465','FFE4AC','FFDE9B'],'Head','coat',False,False)
    # Continuous convex cap: lashes, sclera, limbal border, striated iris and pupil.
    rows=[]
    layers=[(.319,.30,.008,0,.026,.008),(.31,.294,.012,0,.049,.044),
        (.284,.268,0,0,.041,.067),(.28,.261,-.005,0,.038,.071),
        (.226,.238,-.009,-.024,.012,.102),(.219,.232,-.009,-.024,.012,.105),
        (.201,.211,-.008,-.024,.009,.118),(.165,.192,.013,-.024,.004,.161),
        (.157,.181,.017,-.024,.004,.167),(.142,.167,.017,-.024,0,.176),
        (.005,.005,.024,-.034,0,.198)]
    for rx,rz,dz,dx,tilt,depth in layers:
        rows.append([face(s*dx+rx*cos(a),dz+rz*sin(a)+s*tilt*cos(a),depth-.018*(sin(a)**2)) for a in [tau*j/28 for j in range(28)]])
    def gaze(t,a,p,i,j):
        if i<3:return '26171B' if i==0 else '180F10'
        if i==3 or i==4:return ramp(['F6E2BC','FDFAF3','916A46'],(p.z-2.16)/.49)
        if i==5:return '242918'
        if i<8:return ramp(['CDDF0F','9DB81C','42611B','223F1C','101F19'],(p.z-2.151)/.445)*(.955+.086*sin(j*9.128))
        return '1A1F18' if i==8 else '0D1016'
    strip('Leaflight',rows,gaze,eye,'eye',True,False)
    for x,z,d,r in [(-.041,.132,.16,.051),(.018,.075,.187,.024),(.084,-.156,.136,.011)]:
        speck('Glint',face(x-s*.033,z,d),(r,r*.56,r),eye,'FFFFFF')
    lock('Lash',[face(s*.194,.156,.016),face(s*.269,.166,.024),face(s*.404,.18,-.034)],
        .041,.022,eye,['281514','1D1313'],Z)
    stroke('Closed lid',[face(u,.066-1.04*u*u,-.121) for u in (-.24,-.14,0,.14,.24)],.026,'Lid'+side(s),'271613',Z)
    lock('Brow',[face(-s*.141,.31,.014),face(s*.008,.413,-.062),
        face(s*.202,.419,-.098)],.049,.029,'Head',['61782A','98BC25','CEDD50'],Z)
# Muzzle: shared bridge, taper to a rounded triangular nose
sweep('Muzzle',[(0,-1.403,2.034,.39,.256),(0,-1.652,2.02,.43,.211),
       (0,-1.828,2.01,.322,.174),(0,-1.99,2.002,.216,.128),(0,-2.047,2.012,.112,.071)],
      16,lambda t,a,p,*_: ramp(['D3A06B','FFE2AE','FFECCA'],t) if p.z<2.095 else ramp(russet,t),'Head',normal=-Y)
sweep('Truffle',[(0,-2.045,2.011,.027,.02),(0,-2.056,2.047,.082,.057),(0,-2.053,2.113,.138,.081),
       (0,-2.024,2.152,.11,.06),(0,-2.011,2.17,.056,.031)],10,['21131B','3F2526','684038'],'Head',normal=Z,finish='ink')
for s in (-1,1):
    stroke('Smile',[(0,-2.059,1.974),(s*.08,-2.039,1.942),(s*.178,-1.991,1.946),(s*.247,-1.927,1.979),(s*.278,-1.886,2.013)],.013,'Head','4A2523',Z)
stroke('Philtrum',[(0,-2.066,2.058),(0,-2.061,2.002),(0,-2.059,1.971)],.011,'Head',dark,X)
# The brush: an upward curl with layered, individually cut moss scales
tail=[(0,.944,1.235,.117,.127),(0,1.296,1.323,.239,.226),(.028,1.612,1.397,.364,.349),
 (.068,1.987,1.486,.657,.601),(.08,2.312,1.712,.887,.84),
 (.111,2.539,2.111,1.043,1.024),(.115,2.523,2.529,1.002,.96),
 (.074,2.389,2.882,.899,.866),(.034,2.174,3.161,.532,.477),(.008,1.827,3.366,.169,.154),
 (0,1.627,3.394,.014,.021)]
def tailbone(t,a,p,i,j):
    return two('Brush1','Brush2',(i-1)/3) if i<4 else two('Brush2','Brush3',(i-4)/3)
sweep('Brush',tail,14,lambda t,a,p,*_:ramp(['564721','435921','1C3A20','274826','566E1A','8DA91A'],t)*(.92+.08*cos(4*a)),tailbone,finish='moss')
def tpoint(k,a,r):
    c=V(tail[k][:3]); path=V(tail[k+1][:3])-V(tail[k-1][:3])
    return c+X*(cos(a)*tail[k][3]*r)+path.normalized().cross(X)*(sin(a)*tail[k][4]*r)
for k,num in [(2,6),(3,7),(4,9),(5,10)]:
    for j in range(num):
        a=(j+.37*k)*tau/num
        col=rng.choice(([2,0,0,1] if k in (3,7,8) else [0,2,3,3,0]))
        v0=tpoint(k,a,.76); v1=tpoint(k+1,a,1.15)
        tip=tpoint(k+1,a+.18,1.16)+(v1-v0).normalized()*rng.uniform(.077,.195)

        axis=(tpoint(k,a+.1,1)-tpoint(k,a-.1,1)).normalized()
        leaf([v0,v1,tip],rng.uniform(.21,.32) if k>2 else .165,tailbone(0,0,0,k+1,0),col,axis,'Brush scale')
# A second, downward whorl flows across the upper surface like scales.
for tier,(z0,z1,r,r2,count) in enumerate([(3.52,2.795,.278,.964,10),(3.25,2.373,.677,1.169,13),(2.81,1.798,.89,1.19,14),(2.272,1.36,.98,.962,12)]):
    for j in range(count):
        a=(j+.38*tier)*tau/count
        radial=V((cos(a),sin(a),0))
        left=Z.cross(radial)
        lean=(rng.random()-.5)*.51
        start=V((.097,2.44,z0))+radial*r*.84
        end=V((.105,2.481,z1+rng.uniform(-.135,.098)))+radial*r2+left*lean
        mid=mix(start,end,.55)+radial*.187+Z*.144
        tone=rng.choice(([0,1,1,0] if tier==0 else [0,2,2,3,1] if tier==1 else [0,3,3,2,3]))
        leaf([start,mid,end],rng.uniform(.215,.32),tailbone(0,0,0,7-tier*.61,0),tone,left,'Brush fringe')

for j in range(7):
    a=tau*j/7
    radial=V((cos(a),sin(a),0))
    c=V((.098,2.52,3.319))
    leaf([c+radial*.07,c+Z*.19+radial*.41,c+radial*.752+Z*rng.uniform(-.06,.28)],.191,'Brush3',j%3,Z.cross(radial),'Brush crest')
# moss patches break up the coat and leaf edges
# Seat each cushion on the underlying surface instead of scattering unattached details.
from mathutils.bvhtree import BVHTree
def pin(c,normal,bone):
    tags={'Head':['Mask'],'Pelvis':['Haunch','Barrel'],'Spine':['Shoulder','Barrel'],'Brush3':['Brush','Brush fringe']}[bone]
    if bone not in trees:
        ids=set(i for tag,a,b in components if tag in tags for i in range(a,b))
        trees[bone]=BVHTree.FromPolygons(verts,[f for f in faces if f[0] in ids])
    pos,n,_,_=trees[bone].ray_cast(c+normal*.42,-normal,.82)
    if pos is None:return None,normal
    return pos,(normal+n*.48).normalized()
trees={}
def moss(c,axis,length,width,up,bone,num):
    up=V(up).normalized()
    x=V(axis).normalized();y=up.cross(x).normalized()
    x=y.cross(up)
    for i in range(num):
        a=i*2.399
        r=sqrt(i/num)
        o=V(c)+x*(r*length*cos(a))+y*(r*width*sin(a))+up*(.043*(1-r*r)+rng.uniform(-.02,.02))
        o,dirn=pin(o,up,bone)
        if o is None:continue
        w=length*rng.uniform(.25,.49)
        rows=[]
        for v,z in [(.93,-.063),(1,.008),(.61,.033),(.07,.048)]:
            rows.append([o+(x*w*cos(j*tau/6)+y*w*.84*sin(j*tau/6))*v*rng.uniform(.86,1.14)+dirn*z for j in range(6)])
        strip('Lichen',rows,['38501C','637A1E','879A1A','A7BC2D'],bone,'moss')
moss((0,-1.157,3.043),X,.425,.312,(0,-.28,1),'Head',13)
for s in (-1,1):
    leaf([(0,-1.14,3.08),(s*.249,-1.45,3.131),(s*.363,-1.545,2.976)],.105,'Head',1)
    leaf([(s*.268,-1.138,3.078),(s*.505,-1.309,2.992),(s*.69,-1.403,2.808)],.115,'Head',0,X+Z*s)
    moss((s*.38,.741,1.566),Y,.45,.273,(s*.59,0,1),'Pelvis',14)
    moss((s*.522,-.64,1.48),Y,.253,.176,(s,0,.36),'Spine',9)
    moss(tpoint(6,0 if s==1 else pi,1.115),Y,.279,.193,(s,0,.42),'Brush3',6)
moss((0,2.531,3.394),X,.314,.28,Z,'Brush3',9)
leaf([(0,-1.059,3.114),(-.066,-1.568,3.162),(.045,-1.656,2.705)],.19,'Head',0)
# Anatomical proportion pass: slightly longer pasterns and an athletic loin.
def fit(p):
    x,y,z=p
    return (x,y*1.04,z+.176*clamp(z/.97))
verts=[fit(v) for v in verts]
exec((Path(__file__).parent/'finish.py').read_text())
