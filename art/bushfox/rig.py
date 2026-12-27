"""Rest pose, two-link leg solves, stylized action curves and export samples."""
arm=bpy.data.armatures.new(CODE+' • motion')
rig=bpy.data.objects.new(RIG_NAME,arm)
sc.collection.objects.link(rig)
select(rig)
bpy.ops.object.mode_set(mode='EDIT')
parents={}
joints={}
def joint(key,parent,p,length=.23):
    q=arm.edit_bones.new(key)
    joints[key]=V(fit(p))
    q.head=joints[key]
    q.tail=q.head+Y*length
    if parent:q.parent=arm.edit_bones[parent]
    parents[key]=parent
joint('Root',None,(0,0,0),.34)
if CODE!='Bushfox':
    guardian_joints()
else:
    joint('Pelvis','Root',(0,.78,1.26),.36)
    joint('Spine','Root',(0,-.66,1.31),.48)
    joint('Head','Spine',(0,-.961,1.854),.36)
    joint('Brush1','Pelvis',(0,1.05,1.27),.46)
    joint('Brush2','Brush1',(0,1.89,1.47),.41)
    joint('Brush3','Brush2',(0,2.4,2.19),.29)
    for sign in (-1,1):
        lr=side(sign)
        joint('Ear'+lr,'Head',(.584*sign,-.924,2.705))
        joint('Eye'+lr,'Head',(.397*sign,-1.675,2.413),.12)
        joint('Lid'+lr,'Head',(.396*sign,-1.604,2.413),.1)
        for rear in [False,True]:
            k=('Rear' if rear else 'Fore')+lr
            x=sign*(.39 if rear else .36)
            joint(k,'Pelvis' if rear else 'Spine',(x,.77 if rear else -.748,1.34),.22)
            joint('Shin'+k,k,(x,.535 if rear else -.582,.798))
            joint('Paw'+k,'Shin'+k,(x,.925 if rear else -.81,.20),.15)
bpy.ops.object.mode_set(mode='OBJECT')
arm.display_type='STICK'
rig.show_in_front=False
groups={name:fox.vertex_groups.new(name=name) for name in joints}
for i,slot in enumerate(weights):
    assert abs(sum(slot.values())-1)<1e-5
    for name,value in slot.items():
        if value>.0001:groups[name].add([i],value,'REPLACE')
skin=fox.modifiers.new(RIG_NAME+' • linear skin','ARMATURE')
skin.object=rig
fox.parent=rig
rig.animation_data_create()
sc.render.fps=30
if CODE=='Bushfox':ABILITY='Fleet'
clips={'Idle':108,'Walk':30,'Run':18,'Sleep':120,'Excited':42,'Follow':24,ABILITY:42,'Capture':36,'Hatch':48,'Evolve':72}
actions={}
def half(t):return .5-.5*cos(tau*clamp(t))
def pulse(t,center,r):return half((t-center+r)/(2*r))
def motion(clip,u):
    p=tau*u
    gait=clip in ('Walk','Run','Follow')
    run=clip=='Run'
    nap=clip=='Sleep'
    joy=clip=='Excited'
    ability=clip==ABILITY
    hatch=clip=='Hatch'
    evolve=clip=='Evolve'
    surprise=clip=='Capture'
    lift=0; crouch=0; nod=0; tilt=0; yaw=0; flap=0; curl=0; wag=0
    breath=.021*sin(p)
    spring=.034*sin(2*p)
    blink=pulse(u,.72,.041) if clip=='Idle' else 0
    if nap:
        blink=1
        crouch=.512
        nod=29+2*sin(p);tilt=-13;yaw=31
        curl=-14;wag=23;flap=39
    elif gait:
        breath=spring*(1.71 if run else 1)
        nod=(4 if run else 2)*sin(2*p-.3)
        yaw=(4 if clip=='Follow' else 1.7)*sin(p)
        tilt=(5 if clip=='Follow' else 1)*sin(p+.2)
        crouch=(.107 if run else .074)+.013*sin(p)
        flap=(28 if run else 8)+6*sin(p*2)
        curl=-9 if run else 3*sin(p)
    elif joy or hatch or evolve or ability:
        if joy:
            lift=.40*max(0,sin(p*2-.5))**2
            crouch=.128*max(0,-sin(p*2-.5))
            tilt=8*sin(p);nod=-13*lift
            wag=14*sin(p*3);flap=11*sin(2*p)
        if hatch:
            lift=.46*pulse(u,.48,.21)
            crouch=.335*pulse(u,.21,.21)+.154*pulse(u,.71,.12)
            blink=pulse(u,.21,.135)
            tilt=14*pulse(u,.806,.176)
            nod=crouch*52-27*lift;flap=55*crouch
        if evolve:
            lift=.58*half(u);yaw=12*sin(p);nod=-26*half(u)
            flap=-8*half(u);wag=17*sin(2*p)
            blink=pulse(u,.31,.069);curl=10*sin(p)
        if ability:
            crouch=.215*pulse(u,.236,.235);lift=.318*pulse(u,.54,.24)
            nod=crouch*54-lift*26;flap=42*pulse(u,.55,.37);curl=-11*half(u)
    elif surprise:
        yaw=-31*sin(p)*half(u);nod=-10*half(u);tilt=14*sin(p*2)*half(u)
        flap=14*sin(p);blink=pulse(u,.474,.092)
        crouch=.146*half(u)
    else:
        tilt=8*pulse(u,.35,.259)-2*sin(p)
        nod=3*pulse(u,.55,.09)+2*pulse(u,.66,.067)
        wag=6*sin(2*p-.4)
        yaw=10*sin(p)+2.6*sin(2*p);nod-=4*sin(2*p)
    if CODE!='Bushfox':
        lift,crouch,nod,tilt,yaw,flap,curl,wag=accent(clip,u,lift,crouch,nod,tilt,yaw,flap,curl,wag)
    mov={}
    def setpose(name,angles=(0,0,0),offset=(0,0,0)):
        e=Euler(tuple(radians(a) for a in angles),'XYZ')
        mov[name]=(V(offset),e.to_quaternion())
    setpose('Root',offset=(0,0,lift-crouch))
    setpose('Spine',offset=(0,-breath*.45,breath))
    setpose('Pelvis',offset=(0,0,breath*.38))
    setpose('Head',(nod,tilt,yaw),(0,-.1 if nap else 0,-.11 if nap else 0))
    setpose('Brush1',(curl+2*sin(p),0,3*sin(p)+wag*.4))
    setpose('Brush2',(2.1*sin(p-.5),3*sin(p),2.6*sin(p-.38)+wag*.24))
    setpose('Brush3',(1.5*sin(p-.85),3*sin(p-.4),2*sin(p-.7)+.22*wag+1.6*sin(2*p-1.08)))
    for sign in (-1,1):
        lr=side(sign)
        twitch=13*pulse(u,.22 if sign>0 else .58,.082) if clip in ('Idle','Sleep') else 2.45*sin(2*p-sign*.35) if gait else 0
        setpose('Ear'+lr,(-.69*flap-twitch,sign*(.58*flap+twitch),sign*flap*.25))
        setpose('Eye'+lr,offset=(-sign*.13*blink,.293*blink,.016*blink))
        setpose('Lid'+lr,offset=(sign*.093*blink,-.198*blink,.016*blink))
        for rear in [False,True]:
            k=('Rear' if rear else 'Fore')+lr
            A=joints[k];B=joints['Shin'+k];D=joints['Paw'+k]
            # Solve in the sagittal plane, holding planted paws at ground height.
            body=mov[parents[k]][0]
            target=V((0,0,crouch))-body
            pad=0
            if gait:
                phase=p+(pi if sign>0 else 0)+(pi if rear else 0)
                if run:phase=p+sign*.44+(pi if rear else 0)
                stride=(.52 if run else .32)
                target.y+=stride*cos(phase)
                target.z+=(.24 if run else .146)*max(0,sin(phase))
                pad=10*sin(phase)*max(0,sin(phase))
            else:
                target.y+=(-.31 if not rear else .19)*crouch
                target.y+=(.54 if rear else -.54)*lift
                target.z+=(.42 if not rear else .2)*lift
                pad=32*lift
            v=D+target-A
            a=(B-A).length;b=(D-B).length
            d=min(a+b-.00001,max(abs(a-b)+.0001,v.length))
            ang=atan2(v.z,v.y)
            q=ang+(1 if not rear else -1)*math.acos(max(-1,min(1,(a*a+d*d-b*b)/(2*a*d))))
            r=atan2(d*sin(ang)-a*sin(q),d*cos(ang)-a*cos(q))
            upper=math.degrees(q-atan2(B.z-A.z,B.y-A.y))
            lower=math.degrees(r-atan2(D.z-B.z,D.y-B.y))
            slide=v-v.normalized()*d
            setpose(k,(upper,0,0),slide)
            setpose('Shin'+k,(lower-upper,0,0))
            setpose('Paw'+k,(pad-lower,0,0))
    if CODE!='Bushfox':extras(clip,u,setpose,blink)
    return mov
for name,length in clips.items():
    action=actions[name]=bpy.data.actions.new(name)
    rig.animation_data.action=action
    action.use_fake_user=True
    for frame in range(0,length+1,2):
        for key,(t,q) in motion(name,frame/length).items():
            pb=rig.pose.bones[key]
            pb.rotation_mode='QUATERNION'
            pb.location=t
            pb.rotation_quaternion=q
            pb.keyframe_insert('location',frame=1+frame,group=key)
            pb.keyframe_insert('rotation_quaternion',frame=1+frame,group=key)
    for fc in action.fcurves:
        for k in fc.keyframe_points:k.interpolation='LINEAR'
def choose(key,frame=0):
    rig.animation_data.action=actions[key]
    sc.frame_start=1; sc.frame_end=clips[key]+1
    sc.frame_set(frame+1)
    bpy.context.view_layer.update()
choose('Idle')
