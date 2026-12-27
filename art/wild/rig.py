"""Rest pivots and species-specific secondary motion over the shared paw solve."""
def guardian_joints():
    joint('Pelvis','Root',(0,.85,H),.36)
    joint('Spine','Root',(0,-.8,H),.48)
    joint('Head','Spine',(0,faceY+.165,N-.239),.36)
    for i in range(3):
        joint('Brush'+str(i+1),'Pelvis' if i==0 else 'Brush'+str(i),tail[i if deer else 2*i][:3])
    for s in (-1,1):
        lr=side(s)
        joint('Ear'+lr,'Head',pt(s*.348,.09,.137))
        joint('Eye'+lr,'Head',eyeOrigins[s],.12)
        joint('Lid'+lr,'Head',eyeOrigins[s],.1)
        if griff:
            joint('Wing'+lr,'Spine',(s*.339,-.65,1.959))
            joint('Fan'+lr,'Wing'+lr,(s*1.239,-.363,2.777))
        for rear in [False,True]:
            k=('Rear' if rear else 'Fore')+lr
            a,b,c=leg(s,rear)
            joint(k,'Pelvis' if rear else 'Spine',a)
            joint('Shin'+k,k,b)
            joint('Paw'+k,'Shin'+k,c,.15)

def accent(clip,u,lift,crouch,nod,tilt,yaw,flap,curl,wag):
    p=tau*u
    if deer:
        # Keep the heavy crown steady. Wind up, bow, then toss it high.
        nod*=.68;tilt*=.39;flap*=.46;wag+=13*sin(3*p)
        if clip==ABILITY:
            nod=26*pulse(u,.25,.24)-21*pulse(u,.58,.29)
            lift*=.43
    elif cat:
        curl+=4*sin(p-.71);wag+=10*sin(p)
        if clip in ('Walk','Run','Follow'):crouch+=.081;nod+=5
        if clip==ABILITY:
            crouch=.37*half(u);lift=0;nod=16*half(u)
            yaw=-21*sin(p)*half(u);curl=24*half(u)
    else:
        if clip==ABILITY:lift=.84*pulse(u,.62,.38)
        if clip=='Excited':lift*=1.33
    return lift,crouch,nod,tilt,yaw,flap,curl,wag

def extras(clip,u,setpose,blink):
    p=tau*u
    for s in (-1,1):
        lr=side(s)
        setpose('Lid'+lr,offset=(s*.12*blink,-.205*blink,0))
        if griff:
            fast=clip in ('Run','Excited','Follow')
            beat=sin(p) if fast else .21*sin(p)
            fold=18 if fast else 5
            fan=sin(p-.77)*(18 if fast else 4)
            if clip=='Sleep':
                fold=48;beat=1.42+.04*sin(p);fan=5
            if clip==ABILITY or clip in ('Hatch','Evolve'):
                beat=1.69*sin(p*2-.5)*half(u)
                fan=31*sin(p*2-1.29)*half(u)
                fold+=16*pulse(u,.176,.175)
            setpose('Wing'+lr,(0,s*beat*22,s*fold))
            setpose('Fan'+lr,(0,s*fan,s*.33*fold))
exec((LIB/'rig.py').read_text())
