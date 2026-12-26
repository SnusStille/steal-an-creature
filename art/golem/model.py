"""Bloomwake • Bark Golem. Blender 4.3. See README for the build command.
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
OUT=ROOT/'assets/golem'
TEMP=ROOT/'build/golem'
for p in (TEMP,OUT/'previews',OUT/'clips'):p.mkdir(exist_ok=True,parents=True)
NAME="BarkGolem"
CODE="Golem"
RIG_NAME="Heartwood"
LIB=Path(__file__).parents[1]/'bushfox'
exec((LIB.parent/'geometry.py').read_text())
def side(s):return '.L' if s>0 else '.R'
def fit(p):return p
# The core is cut from a single tree. Separate splints split away from it at
# the joints. Hard slate fingers and rounded foliage break up the vertical grain.
wood=['341F20','75402B','AA613A','C0824B','E1A964']
bark=['321B20','592F29','844733','A66035','BD8348']
stone=['1B1D2D','373246','524957','716878','90808A']
moss=['16351A','3E681F','77A62B','A9D334']
def timber(tag,profile,bone,colors=wood,n=13,wave=.057,direction=Z,power=1):
    phase=rng.random()*tau
    def shape(p,i,a):
        c=V(profile[i][:3])
        q=p-c
        if power!=1:
            for k in (0,1):
                r=profile[i][k+3]
                q[k]=math.copysign(r*(abs(q[k])/r)**power,q[k])
        p=c+q*(1+wave*(sin(5*a+phase+.62*i)+.48*cos(3*a+phase)))
        p.z+=wave*min(.83,profile[i][3]*2)*sin(7*a+.28*i+phase)
        return p
    def paint(t,a,p,i,j):
        return ramp(colors,.13+.75*t)*(.95+.094*sin(7*a+phase+t)+.06*sin(3*a+t))
    sweep(tag,profile,n,paint,bone,normal=direction,deform=shape)
def chunk(pos,r,bone,color=stone,n=8,tag='Basalt'):
    x,y,z=pos
    w,d,h=r
    timber(tag,[(x,y,z-h,w*.53,d*.58),(x-.03,y,z-h*.6,w*.95,d*.94),
      (x,y,z+.23*h,w,d),(x+.04,y,z+.83*h,w*.8,d*.68),(x+.03,y,z+h,w*.38,d*.33)],
      bone,color,n,.044,power=.74)
def cushion(c,rx,ry,h,bone,count,tone=0):
    x,y,z=c
    def dye(t,a,p,i,j):return ramp(moss,t*.92+.04)*(.96+.1*cos(5*a-.24*i))
    def vary(p,i,a):
        p.z+=.039*sin(8*a+i*.55)+.019*cos(3*a)
        return p
    sweep('Lichen',[(x,y,z-.076,.78*rx,.78*ry),(x,y,z,rx,ry),
        (x,y,z+h*.63,.86*rx,.86*ry),(x,y,z+h*.9,.52*rx,.52*ry),(x,y,z+h,.19*rx,.19*ry)],16,dye,bone,finish='moss',deform=vary)
    for k in range(count):
        a=tau*k/count
        v=V((cos(a),sin(a),0))
        w=Z.cross(v)
        q=V(c)+V((rx*v.x,ry*v.y,0))
        dy=rng.uniform(-.041,.055)
        leaf([q-v*.18+Z*(h*.54),q+v*.056+Z*.09,q+v*.072-Z*(.083+dy+.09*(k%3))],
             (.117+.037*rng.random())*(rx+.6),bone,[0,1,tone,0,2][k%5],w)
def sprout(c,tip,bone,scale=1):
    p=V(c);end=V(tip)
    sweep("Twig",[(*p,.055*scale,.05*scale),(*mix(p,end,.5),.041*scale,.04*scale),(*end,.012,.014)],6,bark,bone)
    for s in (-1,1):
        a=mix(p,end,.35 if s<0 else .6)
        b=a+V((.15*s,-.035,.243))*scale
        q=a+V((s*.37,.04,.32 if s<0 else .45))*scale
        leaf([a,b,q],.13*scale,bone,1 if s>0 else 0,V((.77,0,-s*.67)))
def gem(c,w,h,depth,bone,color,tag="Seed jewel",n=4):
    x,y,z=c
    sweep(tag,[(x,y+depth*.46,z,w*.76,h*.81),(x,y,z,w,h),
         (x,y-depth*.64,z,w*.73,h*.74),(x,y-depth,z,w*.07,h*.06)],n,color,bone,normal=-Y,finish="shine")
def line(points,width,bone,col,tag="Bark fissure"):
    stroke(tag,points,width,bone,col)
# Trunk, root belt and heart rune
timber("Pelvis",[(0,.06,1.05,.44,.33),(0,.08,1.24,.65,.49),(0,.07,1.53,.67,.5),(0,.02,1.71,.48,.42)],"Pelvis",bark)
timber("Barrel",[(0,0,1.36,.51,.42),(0,0,1.75,.65,.49),(0,0,2.1,.81,.61),(0,0,2.53,.88,.57),(0,0,2.78,.74,.5),(0,0,2.94,.39,.39)],"Spine",wood,19)
for k in range(13):
    a=tau*k/13
    v=V((cos(a),sin(a),0))
    if v.y<-.74:continue
    q=V((v.x*.68,v.y*.46,1.67))
    lock("Split bark",[q-Z*.5+v*.041,q+v*.098,q+Z*.41-v*.11],.19,.084,"Pelvis",bark,Z.cross(v),7)
gem((0,-.596,2.16),.48,.67,.08,"Spine",bark,"Bezel")
gem((0,-.662,2.16),.403,.548,.055,"Spine",["351E18","3C2018"],"Bezel")
gem((0,-.702,2.16),.315,.443,.042,"Core",['418623','B9FF38','EDFF8F'],"Rune")
gem((0,-.742,2.16),.207,.3,.04,"Core",bark,"Bezel")
gem((0,-.78,2.16),.125,.19,.075,"Core",['579321','A4F32A','F6FF9E'],"Rune")
for s in [-1,1]:
    for v in [-1,1]:
        pts=[(s*.29,-.605,2.17+v*.267),(s*.446,-.5,2.17+v*.345),(s*.606,-.354,2.22+v*.506)]
        line(pts,.083,"Spine","422522")
        line([(x,y-.041,z) for x,y,z in pts],.052,"Spine","B8F943","Rune")
    for j in range(4):
        a=.49+j*.36
        q=V((s*.71*cos(a),.58*sin(a),2.27))
        lock("Shoulder",[q+Z*.51,q+V((.19*s,.081,.013)),q-Z*.69],.143,.107,"Spine",wood,Y,7)
# Heartwood face has a softly squared outline and bevelled sockets.
timber("Mask",[(0,-.017,2.83,.48,.41),(0,-.078,2.94,.727,.611),
   (0,-.079,3.126,.815,.633),(0,-.033,3.47,.796,.605),
   (0,0,3.86,.763,.584),(0,0,4.049,.77,.57),(0,0,4.131,.637,.532)],"Head",wood,25,.024,power=.64)
for s in [-1,1]:
    lr=side(s)
    for j in range(8):
        a=-.77+j*.36
        v=V((s*cos(a),sin(a),0))
        q=V((s*.765*cos(a),.61*sin(a),3.493))
        lock("Bark sliver",[q+Z*(.48+.071*(j%3)),q+v*.166,q-Z*(.64-.075*(j%3))+v*.114],.175,.105,"Head",wood if j%2 else bark,Z.cross(v),6)
    x=s*.316
    # Deep honey-coloured rims and dark inset sockets frame a little leaf flame.
    gem((x,-.638,3.458),.225,.279,.055,"Head",['4F261B','9C582C','EDA968'],"Hood",7)
    gem((x,-.697,3.458),.204,.248,.041,"Head",['2A151A','142620','135820'],"Hood",7)
    gem((x,-.744,3.446),.105,.161,.064,"Eye"+lr,['2CA823','86F728','D9FF64'],"Rune",7)
    gem((x-.017,-.805,3.497),.045,.067,.015,"Eye"+lr,['FFFFAD','FFFFDB'],"Glint")
    for j in range(2):
        px=x+s*(.11+j*.061)
        speck("Freckle",(px,-.692+j*.023,3.197+j*.039),(.029,.022,.021),"Head","FFD17F",6)
    for j in range(3):
        q=V((s*(.147+j*.159),-.598+j*.031,3.897))
        lock("Brow",[q+Z*.17,q-Y*.113,q-Z*(.256-.061*j)],.123,.067,"Head",wood,X,6)
    line([(s*.583,-.55,3.08),(s*.599,-.588,3.26),(s*.587,-.547,3.503),(s*.628,-.49,3.867)],.016,"Head","66311B")
    for j in range(3):
        q=V((s*(.621+j*.048),-.501+.077*j,3.06-.039*j))
        line([q,q+V((.033*s,-.042,.174)),q+V((-.021*s,-.011,.324)),q+V((0,0,.515))],.012,"Head","512918")
    timber("Bough",[(s*.556,.039,3.629,.164,.155),(s*.846,.093,3.842,.133,.122),
     (s*.952,.116,4.087+.061*s,.086,.091),(s*1.04,.095,4.24+.061*s,.046,.054)],"Head",bark,8,.029)
    a=V((s*.882,.112,3.914))
    leaf([a,a+V((s*.188,.024,.148)),a+V((s*.373,.022,.12))],.106,"Head",0,Z)
    leaf([(s*.718,.01,3.263),(s*.962,-.036,3.423),(s*1.065,.047,3.647)],.122,"Head",0,Z)
    sprout((s*.336,.15,4.034),(s*.415,.095,4.403+.072*s),"Crown"+lr,.73+.105*s)
line([(-.235,-.694,3.137),(-.176,-.704,3.082),(0,-.714,3.044),(.15,-.704,3.081),(.235,-.695,3.151)],.026,"Head","29171A","Smile")
line([(-.143,-.705,3.044),(0,-.713,3.014),(.159,-.704,3.04)],.017,"Head","EFB775")
cushion((0,0,4.023),.749,.609,.211,"Head",22)
starflower((-.471,-.468,4.132),(-.26,-.81,.61),.155,"Head")
# Offset the stepping stones inside their root boots. Each foot and each
# group of fingers has its own attachment pivot.
for s in [-1,1]:
    lr=side(s)
    thigh,shin,foot=['Thigh'+lr,'Shin'+lr,'Foot'+lr]
    arm,fore,hand=['Arm'+lr,'Fore'+lr,'Hand'+lr]
    timber('Hip',[(s*.55,0,.532,.298,.301),(s*.573,-.12,.919,.326,.355),
        (s*.42,.056,1.47,.399,.374),(s*.328,.082,1.625,.242,.24)],thigh,bark,11)
    timber('Shin',[(s*.618,.053,.132,.376,.366),(s*.591,.067,.441,.36,.33),
        (s*.56,-.11,.85,.29,.315),(s*.51,-.103,1.014,.21,.23)],shin,wood,12)
    chunk((s*.605,-.31,.805),(.282,.176,.3),shin)
    chunk((s*.849,-.033,.472),(.163,.237,.258),shin)
    timber("Boot",[(s*.621,-.135,.025,.34,.448),(s*.632,-.106,.151,.428,.52),(s*.601,-.076,.374,.363,.454),
       (s*.577,.011,.526,.266,.273)],foot,bark,12,.02,power=.7)
    for j in range(-1,2):
        chunk((s*(.603+.232*j),-.523+.065*abs(j),.192),(.153,.218,.173),foot,stone,7)
    cushion((s*.63,-.007,.472),.354,.339,.151,shin,10)
    timber("Bicep",[(s*1.338,-.059,1.654,.221,.232),(s*1.231,-.053,1.938,.359,.376),
     (s*1.105,0,2.35,.372,.38),(s*.87,.01,2.54,.339,.348)],arm,bark,11)
    chunk((s*.977,.024,2.46),(.497,.554,.417),arm,wood,11,"Shoulder")
    cushion((s*1.015,0,2.688),.531,.562,.211,arm,16)
    sprout((s*1.24,.13,2.73),(s*1.434,.164,2.962),"Bud"+lr,.683)
    for k in range(4):
        a=k*1.57-.4
        v=V((s*cos(a),sin(a),0))
        q=V((1.12*s,-.01,2.31))+v*.29
        lock("Bark sliver",[q+Z*.434,q+v*.27,q+V((.26*s,.03,-.378))],.175,.158,arm,wood,Z.cross(v))
    timber("Gauntlet",[(s*1.54,-.205,1.086,.375,.385),(s*1.527,-.156,1.361,.479,.493),
       (s*1.49,-.103,1.76,.428,.466),(s*1.274,-.06,2.038,.251,.281)],fore,wood,13,power=.76)
    for k in range(7):
        a=k*tau/7-.05
        q=V((s*(1.55+.33*cos(a)),-.162+.372*sin(a),1.423))
        chunk(q,(.211,.192,.33+.052*(k%3)),fore,stone if k in (0,1,5,6) else bark,7)
    cushion((s*1.403,-.108,1.831),.407,.39,.169,fore,11)
    chunk((s*1.542,-.21,1.079),(.409,.45,.355),hand,bark,9,'Palm')
    for j in range(-1,2):
        chunk((s*(1.548+.258*j),-.422+.032*j*j,.902+.068*j*j),(.189,.261,.242),hand,stone,8,"Knuckle")
    chunk((s*1.239,-.414,1.149),(.173,.186,.244),"Thumb"+lr,stone)
    for j in range(3):
        q=V((s*(1.243+.133*j),-.467,1.81))
        leaf([q+Z*.13,q-Y*.12,q-Y*.197-Z*(.217-.04*j)],.078,fore,j%2)
    if s>0:starflower((1.219,-.396,2.775),(.4,-.79,.641),.127,arm)
exec((LIB/'finish.py').read_text())
