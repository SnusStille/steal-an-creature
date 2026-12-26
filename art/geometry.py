"""Common profile sweeps, UV strips, vertex paint and weight authorship."""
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

# The little woodland stars share the warm yellow of the rescue station.
# The shallow cups face out from the coat, each petal follows a separate arc.
def starflower(center,normal,radius,bone):
    c=V(center); n=V(normal).normalized()
    x=n.cross(Z if abs(n.z)<.87 else X).normalized()
    y=n.cross(x)
    for i in range(5):
        a=i*tau/5+.45
        u=x*cos(a)+y*sin(a)
        lock("Petal",[c-n*.022,c+u*(radius*.63)+n*(radius*.38),c+u*radius+n*(radius*.14)],
          radius*.36,radius*.095,bone,["FF9020","FFF294","FFFFEB"],u.cross(n),5)
    speck('Pollen',c+n*radius*.14,(radius*.316,)*3,bone,'FFBB27',7)
