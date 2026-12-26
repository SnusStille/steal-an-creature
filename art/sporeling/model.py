"""Bloomwake • Sporeling Frog. Blender 4.3. See README for the build command.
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
OUT=ROOT/'assets/sporeling'
TEMP=ROOT/'build/frog'
for p in (TEMP,OUT/'previews',OUT/'clips'):p.mkdir(exist_ok=True,parents=True)
NAME="SporelingFrog"
CODE="Sporeling"
RIG_NAME="Dew"
LIB=Path(__file__).parents[1]/'bushfox'
exec((LIB.parent/'geometry.py').read_text())
def side(s):return '.L' if s>0 else '.R'
def fit(p):return p
moss=['0E3524','235D31','54932B','8FC841']
jade=['0D5340','0F9871','53E0B0']
cream=['859547','DAE78A','F9FFBC']
def bodytone(t,a,p,i,j):
    if p.z<.53:return ramp(cream,p.z/.55)
    return ramp(['17452A','35682C','5B9632','76AE2E'],(p.z-.53)/1.67)*(.96+.085*sin(a*5))
sweep('Barrel',[(0,-1.38,1.21,.2,.26),(0,-1.05,1.21,1,.74),(0,-.71,1.19,1.18,.97),
    (0,-.27,1.23,1.24,1.1),(0,.21,1.25,1.27,1.08),(0,.62,1.21,1.2,1.01),
    (0,1.04,1.11,1.09,.87),(0,1.43,1.03,.82,.59),(0,1.68,1.04,.45,.37),(0,1.77,1.06,.08,.08)],
    22,bodytone,lambda t,a,p,*_:two('Spine','Pelvis',(p.y+.15)*.98),normal=Y)
# A single continuous mouth line follows the slope of the snout.
profile=[(0,-.64,.52,.33,.31),(0,-.77,.71,.83,.62),(0,-.87,.92,1.11,.81),
 (0,-.93,1.19,1.33,.945),(0,-.935,1.325,1.39,.995),(0,-.94,1.365,1.39,1),
 (0,-.94,1.395,1.393,1.005),(0,-.93,1.431,1.399,1.005),(0,-.9,1.51,1.39,.98),
 (0,-.81,1.73,1.32,.90),(0,-.66,1.92,1.23,.85),(0,-.57,2.119,1.12,.74),
 (0,-.47,2.28,.97,.65),(0,-.43,2.436,.66,.55),(0,-.36,2.498,.231,.22)]
def muzzle(v,i,a):
    v.z+=(.126*cos(4*(a+pi/2))+.021)*clamp(-sin(a))*max(0,1-abs(6-i)/4)
    if 2<=i<=9:v.z+=.123*abs(cos(a))**5
    return v
def mask(t,a,p,i,j):
    if i<5:return ramp(cream,.15+i*.16)
    if i in (5,6) and sin(a)<.1:return '353719'
    return ramp(['86AE36','629331','376424','477F25','6FA839'],(i-6)/8)
sweep('Mask',profile,32,mask,'Head',normal=Z,deform=muzzle)
sweep('Bib',[(0,-.66,.15,.3,.28),(0,-.62,.31,.81,.62),(0,-.66,.51,.938,.63),
 (0,-.74,.79,1,.64),(0,-.798,1.07,1.1,.64)],16,cream,'Throat',normal=Z)
for s in (-1,1):
    lr=side(s)
    eye='Eye'+lr
    # Brow ridge rises over each eye and tapers back into the skull.
    brow=[(.77,-1.15,1.46,.31,.23),(.78,-1.07,1.70,.57,.53),(.79,-1.02,1.97,.575,.59),
     (.805,-.973,2.218,.524,.546),(.815,-.95,2.416,.388,.411),(.808,-.863,2.527,.19,.272),(.8,-.81,2.552,.085,.081)]
    sweep('Hood',[(x*s,y,z,w,d) for x,y,z,w,d in brow],16,['386022','42732B','75AC33','7DA93B'],'Head',normal=Z)
    c=V((s*.798,-1.502,1.957))
    ex=V((.936,s*.35,0)).normalized()
    ey=V((s*.35,-.936,0)).normalized()
    def face(x,z,d):return c+ex*x*1.065+ey*(d*.96)-ey*(.065*z)+Z*z*1.12
    rows=[]
    for rad,depth in [(1.26,-.24),(1.19,-.102),(1.135,-.028),(1.07,.009),(1.018,.027),(.82,-.034),(.49,-.07),(.01,-.083)]:
        rows.append([face(rad*.447*cos(a),rad*.464*sin(a)+s*.045*cos(a),depth+.067*max(sin(a),0)) for a in [tau*j/24 for j in range(24)]])
    strip('Hood',rows,['2D5928','41712A','78A92F','173419','457126'],'Head','coat',False,False)
    rows=[]
    for radius,depth,dx,dz in [(1.04,-.026,0,0),(1,.052,0,0),(.96,.075,0,0),(.937,.088,0,0),(.872,.125,-.018,.01),
          (.849,.138,-.018,.012),(.826,.143,-.019,.012),(.66,.177,-.027,.023),(.558,.196,-.03,.038),(.533,.206,-.03,.04),
          (.395,.225,-.033,.042),(.019,.249,-.04,.044)]:
        rows.append([face(s*dx+.445*radius*cos(a),dz+.468*radius*sin(a)+.044*s*radius*cos(a),depth) for a in [j*tau/32 for j in range(32)]])
    def gaze(t,a,p,i,j):
        if i<=2:return '132119'
        if i<5:return ramp(['E6FA99','FEFFCE','859348'],(p.z-1.6)/.75)
        if i==5:return '0C4939'
        if i<9:return ramp(['75FFCC','1CE1B1','0C9B89','064D45','061E24'],(p.z-1.57)/.76)*(.98+.068*sin(j*5.4))
        return '07171B' if i<11 else '030C12'
    strip('Leaflight',rows,gaze,eye,'eye',True,False)
    for x,z,d,r in [(-.095,.177,.23,.087),(-.012,.094,.253,.022),(.134,-.217,.174,.029)]:
        speck('Glint',face(x-s*.02,z,d),(r,r*.75,r),eye,'FCFFF9',10)
    stroke('Closed lid',[face(u,.04-1.42*u*u,-.132) for u in (-.32,-.17,0,.17,.32)],.032,'Lid'+lr,'29431E',Z)
    speck('Nostril',(s*.216,-1.819,1.686),(.063,.042,.044),'Head','344B1B')
    # Folded femur, shank and long rear foot, with each digit spread independently.
    def foot(key,x,y,size,back):
        b='Digits'+key
        sweep('Palm',[(s*x,y,.022,.2*size,.24*size),(s*x,y,.096,.305*size,.319*size),
          (s*x,y,.175,.273*size,.252*size),(s*x,y+.034,.26,.128*size,.13*size)],10,['156649','408E3B','628F32'],b,normal=Z)
        for k in range(-1,3 if back else 2):
            angle=(k-(.5 if back else 0))*.59+(.79 if back else .24)
            v=V((s*sin(angle),-cos(angle),0))
            base=V((s*x,y,0))+v*.13
            tip=base+v*size*(.56 if k==0 or k==1 else .462)
            sweep('Toe',[(*(base+Z*.137),.102,.089),(*(base+v*.19+Z*.125),.112,.105),
             (*(tip-v*.131+Z*.084),.072,.061),(*(tip+Z*.073),.114,.073),(*(tip+v*.067+Z*.07),.073,.046)],
             8,['316736','478C37','23A874','80DB95'],b,Z,normal=v)
    rear='Rear'+lr
    sweep('Haunch',[(s*1.173,.55,.323,.34,.45),(s*1.25,.586,.545,.515,.68),
        (s*1.252,.68,.886,.594,.795),(s*1.17,.774,1.2,.573,.734),(s*1.103,.844,1.469,.423,.542),
        (s*1.036,.92,1.616,.231,.332),(s*1,.9,1.657,.074,.11)],14,moss,rear,normal=Z)
    sweep('Shank',[(s*1.35,.067,.629,.21,.23),(s*1.494,.327,.51,.345,.328),(s*1.49,.86,.349,.32,.298),
        (s*1.39,1.329,.268,.261,.23),(s*1.272,1.526,.201,.16,.13)],10,['34662B','487531','254828'],'Shin'+rear,normal=Y)
    sweep('Heel',[(s*1.31,1.54,.22,.094,.084),(s*1.495,1.328,.19,.229,.147),
        (s*1.646,.91,.172,.181,.14),(s*1.62,.477,.139,.151,.117)],10,moss,'Digits'+rear,normal=-Y)
    foot(rear,1.6,.374,1.16,True)
    front='Fore'+lr
    sweep('Shoulder',[(s*.89,-.59,1.201,.223,.254),(s*1.03,-.575,1.015,.377,.369),(s*1.195,-.604,.782,.36,.326),
       (s*1.24,-.727,.62,.307,.293),(s*1.126,-.973,.421,.306,.273),(s*1.074,-1.23,.255,.19,.173),
       (s*1.088,-1.336,.168,.132,.118)],12,['316322','508A32','618F34','337735'],
       lambda t,a,p,i,j:two(front,'Shin'+front,(i-1.7)*.4),normal=V((0,-.36,-1)))
    foot(front,1.077,-1.41,1.02,False)
    for j,(x,y,z,r) in enumerate([(1.78,.505,1.012,.119),(1.735,.774,1.166,.16),(1.78,.916,.864,.08),
        (1.608,.254,1.197,.084),(1.683,.169,.904,.098),(1.314,-.276,1.18,.083),(1.24,.19,1.567,.092)]):
        speck('Dapple',(s*x,y,z),(r*.3,r,r),rear if j<5 else 'Spine',('A3D540','94DA46','5CEDA1')[j%3],7)
# Fluted umbrella mycelium. Each cap has pleated radial gills and separate wet facets.
def fungi(x,y,z,scale,dx,dy,bone,main=False):
    base=V((x,y,z))
    lean=V((dx,dy,0))
    def point(t):return base+(Z*t+lean*clamp(t)**1.25)*scale
    sweep('Stipe',[(*point(t),scale*r,scale*r) for t,r in [(0,.255),(.19,.178),(.418,.139),(.582,.193),(.68,.259)]],
       10,['5C8E26','AACE50','A8F089','78FFD6'],bone,normal=Z)
    n=24 if main else 12
    tilt=V((dx*.595,dy*.595,1)).normalized()
    v=tilt.cross(X).normalized()
    u=v.cross(tilt)
    c=point(.645)
    def dome(a,r,h):return c+(tilt*h+(u*cos(a)+v*sin(a))*r*(1+.035*sin(a*5)))*scale
    rows=[]
    for rad,h in [(.133,.022),(.443,-.052),(.706,-.012),(.778,.045),(.692,.202),(.478,.354),(.211,.423),(.023,.452)]:
        rows.append([dome(tau*j/n,rad,h) for j in range(n)])
    def cap(t,a,p,i,j):
        return ['27FCE4','14DABC','00A192','006455','007D75','06AB8E','14D2AE','5AFAC7'][i]
    strip('Cap',rows,cap,bone,'coat')
    for j in range(16 if main else 6):
        a=j*tau/(16 if main else 6)
        start=dome(a,.19,-.002)
        end=dome(a,.675,-.032)
        sweep('Lamella',[(*start,.012*scale,.011*scale),(*mix(start,end,.68)-tilt*.027*scale,.049*scale,.014*scale),
            (*end,.011*scale,.009*scale)],4,['1FFFE1','8FFFF0'],bone,tilt.cross(end-start).normalized(),finish='shine')
    if scale>.39:
        for j in range(5):
            a=1.26*j+.21
            r=.098*scale
            speck('Pearl',dome(a,.492,.342),(r,r,.048*scale),bone,'75FFD9',6)
fungi(0,-.68,2.28,1.294,-.044,.18,'Crown',True)
fungi(.046,1.067,1.931,.936,.12,.721,'Spire')
for s in (-1,1):
    fungi(s*.826,.19,1.884,.756 if s<0 else .645,s*.659,.12,'Cap'+side(s))
    fungi(s*.923,.855,1.646,.393,.794*s,.56,'Pelvis')
    fungi(s*1.044,-.42,1.687,.317,.803*s,-.41,'Head')
    fungi(s*1.343,.541,1.333,.329,.64*s,.21,'Rear'+side(s))
    fungi(s*.516,-.472,2.251,.285,.667*s,-.54,'Head')
    for j in range(4):
        speck('Phosphor' if j==2 else 'Dapple',(s*(.78+.088*j),1.242-.091*j,1.569-.065*j),(.083,.068,.07),'Pelvis','A7EE53',6)
# Riding the spine from the cap into the lumbar fold
for s in (-1,1):
    for k in range(5):
        a=k*.13
        p=V((s*(.25+.13*sin(k*1.6)),1.28+.092*k,1.715-.12*k))
        speck("Dapple",p,(.125,.089,.113),"Pelvis",("6B9E30","97BF39","99DC46","59C681","6FAE36")[k],8)
    for k in range(3):
        q=V((s*(1.217+.043*k),-1.355+.088*k,1.633-.042*k))
        speck("Dew",q,(.056,.059,.049),"Head","CBED76",6)
    lock("Brow",[(s*.282,-1.46,2.117),(s*.514,-1.456,2.697),(s*1.221,-1.335,2.322)],.106,.102,"Head",["477421","81B638","5F8F2B"],Y,7)
fungi(.0,1.269,1.527,.403,-.2,1.284,"Pelvis")
# Uneven water-lily crown and a spray of little yellow stars on one haunch.
for s in (-1,1):
    leaf([(s*.8,.7,1.58),(s*1.41,.84,1.67),(s*1.69,1.05,1.32)],.18,'Rear'+side(s),0,Y)
    leaf([(s*.91,.72,1.52),(s*1.55,.65,1.79),(s*1.728,.42,1.28)],.163,'Rear'+side(s),1,Y)
    starflower((s*1.49,.769,1.497),(s*.53,0,.79),.175,'Rear'+side(s))
# Brilliant dew and interrupted rings pick up the bioluminescent gills.
for i in range(11):
    a=tau*i/11
    r=.045+.014*cos(3*a)
    speck("Pearl",(.871*cos(a)-.024,.871*sin(a)-.451,3.406-.14*sin(a)),(r,r,r*.75),'Crown','99FFDB',6)
exec((LIB/'finish.py').read_text())
