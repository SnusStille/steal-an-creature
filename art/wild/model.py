"""Canopy • three Emerald Forest guardians. Axis convention -Y forward, Z up."""
import bpy, bmesh, sys, os, math, random, json, struct
from math import sin, cos, pi, tau, radians, atan2, sqrt
from pathlib import Path
from mathutils import Vector as V, Matrix, Euler
import numpy as np
from PIL import Image, ImageDraw
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(Path(__file__).parent))
CODE=os.environ['SPECIES']
griff,deer,cat=[CODE==key for key in ('Griffin','Antler','Stalker')]
NAME,RIG_NAME,ABILITY,H,N,base,fur,light,shade={
 'Griffin':('FloraGriffin','Pinion','Gust',1.64,2.95,'78401F','A15B25','F2C871','49271F'),
 'Antler':('AncientAntler','Arbor','Bloom',2.07,3.54,'603622','89522C','CE9052','352121'),
 'Stalker':('EmeraldStalker','Onyx','Shell',1.59,2.58,'102E25','204733','577334','061D1E')
}[CODE]
OUT=ROOT/'assets'/CODE.lower()
TEMP=ROOT/'build'/CODE.lower()
for p in (TEMP,OUT/'previews',OUT/'clips'):p.mkdir(exist_ok=True,parents=True)
LIB=Path(__file__).parents[1]/'bushfox'
exec((LIB.parent/'geometry.py').read_text())
def side(s):return '.L' if s>0 else '.R'
def fit(p):return p
ivory=['B98B52','FFF3C2','FFFCED']
jades=['053D32','008958','3EF8A3']
night=['041F1E','135232','59962E']
rune='37FFEA'
def shard(a,b,c,r,bone,axis=X,tag='Crystal'):
    a,b,c=map(V,[a,b,c])
    def facets(t,angle,p,i,j):
        return ramp(['004B35','00946A','0CF68D','ADFF99'],t)*[.75,1.05,.72,1.22,.95,1.32][j]
    sweep(tag,[(*pt,w*r,w*r*.75) for pt,w in [(a,.49),(mix(a,b,.58),1),(b,.84),(mix(b,c,.55),.48),(c,.012)]],6,facets,bone,axis,finish='eye')
def gem(p,r,bone='Spine',axis=X):
    c=V(p)
    sweep('Jewel',[(*(c+Z*r*h),r*w,r*w*.48) for h,w in ((-1,.015),(0,.64),(.49,.39),(1,.015))],
          5,['00644D','00E197','B6FFBC'],bone,axis,finish='eye')
def mark(pts,bone,r=.034,axis=X):
    stroke('Rune',pts,r,bone,rune,axis)
def plume(pts,w,b,pal,axis=X,h=.48):
    lock('Plume',pts,w,w*h,b,pal,axis,n=5,material='leaf')
# Deep breast, tucked abdomen, raised shoulder blades and rounded haunch.
def coat(t,a,p,i,j):
    return ramp([shade,base,fur,light],.48-.32*sin(a)+.045*cos(3*a))
waist=.38 if deer else .45
sweep('Flank',[(0,y,H+h,w,d) for y,h,w,d in [
 (-1.48,.08,.08,.14),(-1.35,.055,.44,.47),(-1.04,0,.62,.68),(-.74,0,.66,.72),
 (-.42,.02,.61,.65),(0,.035,.56,.58),(.4,.1,waist,waist+.04),(.78,.045,.52,.56),
 (1.12,.025,.59,.63),(1.36,.06,.47,.51),(1.56,.095,.15,.22)]],
  16,coat,lambda t,*_:two('Spine','Pelvis',(t-.36)*3.1),normal=Y)
faceY=-1.54 if not cat else -1.72
sweep('Ruff',[(0,-.96,H-.29,.46,.39),(0,-1,H,.652,.65),(0,-1.1,H+.37,.625,.606),
 (0,-1.24,(H+N)/2+.13,.53,.53),(0,faceY+.17,N-.24,.41,.42),(0,faceY,N,.36,.33)],
 14,[base,fur,'F8DF99' if griff else base],lambda t,*_:two('Spine','Head',(t-.63)*2.5),normal=Z)
def leg(s,rear):
    x=s*(.39 if deer else .45)
    return [(x,1.03 if rear else -.95,H+.15),
        (x,.63 if rear else -.72,H*.55),(x,1.14 if rear else -1.07,.22)]
for s in (-1,1):
    for rear in [False,True]:
        (x,y,z),(_,k,h),(_,f,a)=leg(s,rear)
        b=('Rear' if rear else 'Fore')+side(s)
        shin='Shin'+b; foot='Paw'+b
        w=.30 if deer else .37 if griff else .39
        d=w*(1.34 if rear else 1.14)
        # Hind hock and foreleg have opposite bends.
        def bind(t,angle,p,i,j):
            if i<2:return two('Pelvis' if rear else 'Spine',b,.52+i*.4)
            if i<7:return two(b,shin,(i-4.3)*.65)
            return two(shin,foot,(i-8.3)*.5)
        sweep('Haunch' if rear else 'Shoulder',[(x,cy,cz,w*rw,d*rd) for cy,cz,rw,rd in [
          (y,z+.37,.28,.35),(y,z+.22,.78,.85),(y,z-.04,1,1),((y+k)*.5,(z+h)*.5+.09,.96,.96),
          (k,h+.16,.79,.69),(k,h,.68,.59),(mix(k,f,.58),mix(h,a,.42),.59,.48),
          (f+(.065 if rear else 0),mix(h,a,.66),.51,.45),(f,a+.11,.41 if deer else .59,.39 if deer else .51),
          (f,a,.49 if deer else .62,.43 if deer else .54),(f,a-.098,.33,.32)]],
          11,[fur,base,fur,base,shade],bind,normal=-Z)
        if deer:
            for j in [-1,1]:
                sweep('Hoof',[(x+.085*j,f-.09,.02,.092,.218),(x+.086*j,f-.086,.084,.093,.21),
                 (x+.072*j,f,.229,.074,.133),(x+.055*j,f,.27,.059,.095)],8,['051E21','103D33','122624'],foot)
            mark([(x+s*.131,f-.07,.18),(x+s*.14,f-.031,.23),(x+s*.142,f+.05,.19)],foot,.024)
        else:
            sweep('Pad',[(x,f-.1,.02,.238,.266),(x,f-.1,.086,.28,.312),
                (x,f-.076,.21,.272,.29),(x,f,.33,.16,.17)],10,[shade,base,shade],foot)
            for j in [-1,0,1]:
                tx=x+j*.19; ty=f-.33+abs(j)*.047
                sweep('Toe',[(tx,ty,.018,.096,.134),(tx,ty,.094,.125,.165),(tx,ty+.023,.2,.11,.14),
                      (tx,ty+.076,.248,.055,.086)],8,[shade,base,fur],foot)
                shard((tx,ty-.08,.155),(tx,ty-.179,.132),(tx+j*.025,ty-.238,.019),.064,foot)
        if not griff:
            # Painted chevrons follow the knee and the outside of the shin.
            sign=1 if rear else -1
            mark([(x+s*w*.79,y-.25,z+.18),(x+s*w*1.012,y,z+.055),
                  (x+s*w*.961,(y+k)*.5,z-.21),(x+s*w*.77,k+.14,h+.19)],b,.047)
            mark([(x+s*w*.59,mix(k,f,.5),mix(h,a,.4)),(x+s*w*.547,f,mix(h,a,.64)),
                 (x+s*w*.48,f-.129,a+.124),(x+s*w*.21,f-.209,a+.043)],shin,.033)
        for j in range(3 if not deer else 1):
            t=.23+j*.15
            yy=mix(k,f,t); zz=mix(h,a,t)
            leaf([(x+s*.08,yy,zz-.07),(x+s*.179,yy+.17,zz+.05),(x+s*(.25+j*.04),yy+.34,zz+.27-j*.057)],
                 .105,shin,[2,0,1 if griff else 3][j],Y)
# Silhouette of the breast: arcing layers with a narrow center line.
for s in (-1,1):
    for row in range(3):
        for j in range(4):
            t=j/3
            x=s*(.07+.39*t)
            z=N-.18-.27*row-.10*t
            y=faceY+.05-.16*(1-t)+.3*t
            if cat:z+=.045*row
            b='Head' if row==0 else 'Spine'
            pal=ivory if griff and t<.69 else [night,['0B3224','316332','71972D'],['223E20','6D9219','BCD630']][(j+row)%3]
            plume([(x*.69,y+.24,z),(x*1.14,y-.21,z-.26),(s*(.18+t*.69),y+.21*t-.12,z-.62+.21*t)],.19,b,pal)
    for j in range(6):
        t=j/5
        z=N-.08-t*(N-H-.23)
        plume([(s*.15,faceY+.27+t*.42,z),(s*.45,faceY+.6+t*.47,z+.16),
            (s*(.68+.12*sin(j)),faceY+1.08+t*.63,z+.09*cos(j))],.205,'Head' if j<2 else 'Spine',night if j%2==0 else ['1D4323','547322','91AF38'],Z)
    for j in range(5):
        y=.34+j*.22
        leaf([(s*.13,y,H+.46),(s*.37,y+.197,H+.65),(s*.57,y+.38,H+.36)],.152,'Pelvis',j%3,X)
# Overlapping contour feathers break up the bib and lead into the pendant.
for s in (-1,1):
    for j in range(5):
        t=j/4
        x=s*(.038+.44*t)
        b='Spine'
        plume([(x,faceY+.094,N-.53),(x*1.17,faceY-.292+.264*t,N-1.024),
               (x*1.28,faceY+.048+.169*t,H-.489+.415*t)],.19 if griff else .163,b,
               ivory if griff else (night if t>.26 else [shade,base,fur]),X,.81)
        if griff:
            plume([(x,faceY,N-.213),(x,faceY-.304+.252*t,N-.61),
              (x*1.193,faceY-.176+.227*t,N-1.026+.192*t)],.163,b,ivory,X,.82)
    for rear in [False,True]:
        (x,y,z),(_,k,h),(_,f,a)=leg(s,rear)
        b=('Rear' if rear else 'Fore')+side(s)
        if griff:
            for j in range(7):
                t=j/6
                yy=y-.317+t*.644
                leaf([(x*.8,yy,z+.213),(x+s*.469,yy,z+.178),(x+s*(.417-.116*abs(t-.46)),yy+.092,z-.25-.157*sin(5*t))],
                   .142,b,[1,0,2,1,0,2,0][j],Y)
            for j in range(4):
                t=j/3
                plume([(x+s*.149,k-.145+t*.336,h+.328),(x+s*.283,k-.146+t*.417,h+.175),
                     (x+s*.291,k-.141+t*.52,h-.165+.105*t)],.093,b,[base,fur,'E1A845'],Y)
        else:
            mark([(x+s*.056,f-.151,a+.124),(x+s*.075,f-(.176 if deer else .241),a+.273),
                (x+s*.147,mix(f,k,.18)-.168,a+.379)],'Shin'+b,.035,Y)
            for j in range(3):
                plume([(x+s*.21,y+.094,z+.109),(x+s*.331,y+.209,z+.045-j*.058),
                      (x+s*.39,y+.575-j*.052,z+.176-j*.196)],.126,b,night if cat else [base,fur,light],Z)
# Heads. Painted planes surround overlapping almond-shaped eye shells.
def pt(x,y,z):return V((x,faceY+y,N+z))
head='Head'
fw=.57 if deer else .7 if griff else .663
sweep('Crown',[(*pt(0,y,z),fw*w,d) for z,y,w,d in [
 (-.55,-.12,.18,.213),(-.46,-.09,.62,.45),(-.28,-.058,.93,.612),
 (-.076,0,1,.668),(.18,.022,.976,.63),(.4,.055,.77,.516),(.53,.091,.5,.38),(.61,.13,.14,.123)]],
  16,(['B98956','FFE9AE','FFFFEA','FFF4D8'] if griff else [light,fur,base,fur] if deer else ['456631','1C412A','0F3225','325537']),head)
if griff:
    sweep('Truffle',[(*pt(0,y,z),w,d) for y,z,w,d in [(-.45,-.185,.25,.148),(-.63,-.165,.252,.18),
      (-.8,-.165,.206,.15),(-.969,-.23,.118,.123),(-1.013,-.367,.07,.092),(-1.01,-.456,.01,.01)]],
      10,['EA7514','FFDE27','FFB314','9F4817'],head)
    sweep('Chin',[(*pt(0,y,z),w,d) for y,z,w,d in [(-.42,-.33,.205,.135),(-.61,-.341,.209,.081),(-.914,-.337,.057,.044)]],9,['AD5611','F9990E'],head)
else:
    snout=1.08 if deer else .88
    sweep('Muzzle',[(*pt(0,y,z),w,d) for y,z,w,d in [(-.31,-.173,.44,.302),(-.563,-.195,.375,.264),
      (-snout+.122,-.259,.26,.208),(-snout,-.265,.183,.127)]],12,[base,fur,'CAA060' if deer else '527034'],head)
    sweep('Truffle',[(*pt(0,-snout,z),w,d) for z,w,d in [(-.32,.031,.061),(-.235,.143,.105),(-.173,.154,.073),(-.14,.087,.058)]],
      8,['071317','132324','425049'],head)
    for s in (-1,1):
        stroke('Smile',[pt(0,-snout-.054,-.307),pt(.05*s,-snout-.042,-.344),pt(.143*s,-snout-.009,-.36),pt(.215*s,-snout+.066,-.318)],.014,head,'161314',Z)
eyeOrigins={}
for s in (-1,1):
    lr=side(s)
    n=V((s*.60,-.80,.05)).normalized(); horiz=Z.cross(n).normalized()
    c=pt(fw*s*.571,-.49,.025)
    eyeOrigins[s]=c
    def eye(x,z,d):return c+horiz*s*x+n*d+Z*(z+x*.38)
    ew=.219 if deer else .248
    eh=.102 if deer else .186 if griff else .145
    def almond(tag,w,h,depth,tint,b,slant=True,taper=.24):
        rows=[]
        for r,v in [(1,-.034),(.93,-.001),(.71,.03),(.35,.052),(.011,.059)]:
            row=[]
            for j in range(16):
                a=tau*j/16*s
                x=r*w*cos(a)
                z=r*h*sin(a)*(1-taper*abs(cos(a)))
                row.append(eye(x,z-(0 if slant else x*.38),depth+v))
            rows.append(row)
        strip(tag,rows,tint,b,'eye',True)
    almond('Mask',ew*1.196,eh*1.38,.066,['0C101A','0B1E19'], 'Eye'+lr)
    almond('Leaflight',ew,eh,.091,(['FEFFBD','DFE799','58C13B','006F4B'] if griff else ['008279','10F5DE','8EFFF0']),'Eye'+lr)
    if not deer:
        almond('Mask',.101 if griff else .036,eh*.85,.133,['112C20','020A10'],'Eye'+lr,False,.45)
    speck('Glint',eye(-.045,.066 if not deer else .015,.187 if not deer else .136),(.038,)*3,'Eye'+lr,'FDFFF0')
    stroke('Closed lid',[eye(-ew,-.03,-.12),eye(-.06,-.07,-.09),eye(.075,-.07,-.09),eye(ew,.015,-.099)],.027,'Lid'+lr,'061E1A',Y)
    plume([eye(-ew-.028,eh*.64,.075),eye(.02,eh*1.28,.116),eye(ew+.198,eh*1.41,.03)],
          .078,head,['4D2B18','241A19','462513'] if griff else [shade,base,shade],Z,.91)
    for j in range(4):
        t=j/3
        plume([pt(s*.28,-.18,.182-.12*j),pt(s*.667,-.29,.19-.143*j),pt(s*(.87+.116*sin(j)),.054,.347-.274*j)],
        .167,head,ivory if griff else night if j%2==0 else [shade,fur,light],Z,.74)
    if not griff:
        mark([pt(s*.219,-.623,-.145),pt(s*.423,-.543,-.238),pt(s*.537,-.431,-.189),pt(s*.66,-.32,-.286)],head,.029,Y)
    ear='Ear'+lr
    if deer or cat:
        tip=pt(s*(1.145 if deer else .925),.248,.57 if deer else .895)
        mid=pt(s*.671,.01,.399)
        root=pt(s*.348,.09,.137)
        plume([root,mid,tip],.226,ear,[base,shade,'163321'],Z,.646)
        plume([root-Y*.105,mid-Y*.182,mix(tip,mid,.26)-Y*.081],.13,ear,['0A302A','37C875','9AC63E'] if deer else ['01594B','03BD95','2CE7A9'],Z)
    else:
        for j in range(4):
            plume([pt(.135*s,.042,.32),pt(s*(.304+.1*j),-.035,.667-.066*j),
               pt(s*(.504+.151*j),.28,.959-.139*j)],.149,ear,ivory if j<2 else night)
    for j in range(3):
        leaf([pt(s*.087,.02,.43),pt(s*(.159+j*.093),-.399,.72-j*.06),pt(s*(.19+j*.159),-.419,.889-j*.2)],.124,head,[1,0,2][j])
gem(pt(0,-.601,.327),.238,head)
gem((0,faceY-.317,N-.848),.286)
# A forked antler canopy grows out from the skull. Leaflets sit at branch nodes.
for s in (-1,1):
    def a(x,y,z):return pt(s*x,y+(x-.4)*.303+.149*sin(5*x),z)
    if deer:
        limbs=[
          [( .31,0,.33,.164),(.574,.066,.826,.151),(1.04,.02,1.08,.126),(1.488,.13,1.062,.129),(1.892,.1,1.32,.096),(2.123,.164,1.75,.026)],
          [(1.334,.104,1.065,.104),(1.342,.111,1.47,.079),(1.537,.162,1.85,.042)],
          [(.662,.05,.865,.11),(.642,.135,1.307,.09),(.395,.08,1.657,.065),(.46,.104,2.053,.023)],
          [(1.85,.12,1.326,.075),(2.201,.104,1.23,.056),(2.463,.13,1.362,.011)],
          [(.625,.125,1.26,.072),(.916,.251,1.53,.042),(.96,.192,1.762,.012)]]
        for j,limb in enumerate(limbs):
            sweep('Cedar',[(*a(x,y,z),w,w) for x,y,z,w in limb],8,['382619','84502B','D79246'],head,Y)
            x,y,z,_=limb[-1]
            shard(a(x,y,z-.122),a(x+.05,y,z+.155),a(x+.075,y,z+.422+(j%2)*.14),.137 if j<3 else .095,head)
            for x,y,z,w in limb[1:]:
                v=rng.uniform(-.26,.19)
                leaf([a(x,y,z-.049),a(x+.107,y-.064,z+.161),a(x+.252+v,y-.14,z+.245-v*.63)],.095,head,j%3,X)
    if cat:
        sweep('Crystal',[(*a(x,y,z),w,w*.857) for x,y,z,w in [
          (.238,-.269,.433,.159),(.418,-.216,.79,.224),(.484,.078,1.137,.188),(.508,.49,1.29,.147),
          (.58,.895,1.382,.098),(.674,1.259,1.624,.006)]],7,
          lambda t,ang,p,i,j:ramp(['014032','00BC70','26F397','BBFF8E'],t)*[.64,1.02,.92,1.26,.78,1.24,.84][j],head)
        mark([a(.35,-.416,.563),a(.523,-.388,.82),a(.618,-.039,1.171),a(.625,.428,1.363),a(.658,.834,1.429),a(.674,1.259,1.622)],head,.019)
    if griff:
        # Primary feathers form an ascending fan. Two rows of coverts mask the wrist.
        def w(x,y,z):return V((s*x,y,z))
        root='Wing'+side(s);fan='Fan'+side(s)
        for j in range(10):
            t=j/9
            p=w(1.12+.27*t,-.174+.51*t,3.195-.906*t)
            tip=w(3.12+.366*sin(pi*t)-.983*t*t,.61+1.013*t,4.647-2.959*t)
            mid=mix(p,tip,.58)-Z*(.27-.42*t)
            plume([p,mid,tip],.274,fan,[['053C2D','008344','83D04B'],night,['195423','649F14','D4F332']][j%3],Z)
            for k in range(2):
                end=mix(p,tip,.733-k*.233)-Y*(.184+k*.126)
                start=mix(p,w(.693,-.461,2.52),.327)-Y*(.149*k)
                plume([start,mix(start,end,.626)-Z*.084-Y*.099,end],.218,fan if k==0 else root,night if k else ['09482F','158930','76BB20'],Z)
        sweep('Spar',[(*w(x,y,z),r,r) for x,y,z,r in [
          (.339,-.65,1.959,.158),(.865,-.48,2.238,.211),(1.205,-.489,2.575,.163),
          (1.335,-.491,3.064,.139),(1.765,-.34,3.267,.128),(2.175,-.112,3.772,.034)]],
          8,['3A261F','996439','543720','BD8648'],root,Y)
        gem(w(1.317,-.655,2.909),.233,root)
        for j in range(6):
            t=j/5
            leaf([w(.45,-.75,2.14),w(.77+.24*t,-.93,2.22-.33*t),w(1.115,-.586,2.395-.892*t)],.15,root,j%3,Z)
if deer:
    tail=[(0,1.28,H+.12,.173),(0,1.61,H+.23,.305),(0,1.937,H+.258,.24),(0,2.237,H+.04,.033)]
else:
    tail=[(0,1.286,H+.112,.163),(-.057,1.601,H+.09,.166),(-.216,1.927,H-.184,.147),
          (-.414,2.273,H-.221,.124),(-.681,2.493,H-.075,.107),(-.93,2.63,H+.317,.103),(-1.082,2.631,H+.73,.074)]
def tailbone(i):return 'Brush'+str(min(3,i+1 if deer else i//2+1))
sweep('Whip',[(*p,r,r) for *p,r in tail],9,night if deer else [base,fur,shade,base],lambda t,a,p,i,j:tailbone(i))
tip=V(tail[-1][:3])
for j in range(9):
    u=tau*j/9
    v=V((cos(u),0,sin(u))) if deer else V((cos(u),sin(u),0))
    fwd=V((0,.48,-.17)) if deer else V((-.2,0,.574))
    plume([tip-fwd*.963,tip+v*.296,tip+fwd*(.63+.27*sin(j*4))+v*.266],.127,'Brush3',night if j%2 else jades if not griff else ['264629','548215','BBD945'],v.cross(fwd))
if cat:
    for s in (-1,0,1):
        shard(tip+X*s*.025,tip+V((s*.19-.135,0,.39)),tip+V((s*.338-.25,0,.94-abs(s)*.229)),.158,'Brush3')
if deer or cat:
    for s in (-1,1):
        for j in range(3):
            y=-.548+j*.535
            x=s*[.603,.567,.465][j]
            b='Spine' if j==0 else 'Pelvis' if j==2 else two('Spine','Pelvis',.48)
            mark([(x,y-.128,H+.084),(x+s*.031,y+.027,H-.063),(x,y+.158,H+.094),
                (x*.859,y+.046,H+.312),(x,y-.128,H+.084)],b,.036)
        for j in range(3):
            y=faceY-.208+j*.055
            z=N-.434-j*.27
            mark([(s*.043,y-.127,z-.134),(s*.302,y-.132,z+.061),(s*.335,y-.048,z+.217)],'Spine',.04,Y)
exec((LIB/'finish.py').read_text())
