"""Rest pose, two-link leg solves, stylized action curves and export samples."""
arm=bpy.data.armatures.new('Heartwood • motion')
rig=bpy.data.objects.new('Heartwood',arm)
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
joint('Root',None,(0,0,0))
joint("Pelvis","Root",(0,0,1.35))
joint("Spine","Pelvis",(0,0,1.51))
joint("Core","Spine",(0,-.64,2.16))
joint("Head","Spine",(0,0,2.87))
for s in (-1,1):
    lr=side(s)
    joint("Crown"+lr,"Head",(s*.336,.15,4.034))
    joint("Eye"+lr,"Head",(s*.316,-.721,3.46))
    joint("Arm"+lr,"Spine",(s*.894,0,2.497))
    joint("Bud"+lr,"Arm"+lr,(s*1.24,.13,2.73))
    joint("Fore"+lr,"Arm"+lr,(s*1.329,-.078,1.923))
    joint("Hand"+lr,"Fore"+lr,(s*1.508,-.159,1.211))
    joint("Thumb"+lr,"Hand"+lr,(s*1.367,-.33,1.204))
    joint("Thigh"+lr,"Pelvis",(s*.46,.038,1.432))
    joint("Shin"+lr,"Thigh"+lr,(s*.562,-.164,.832))
    joint("Foot"+lr,"Shin"+lr,(s*.605,.059,.287))
bpy.ops.object.mode_set(mode='OBJECT')
arm.display_type='STICK'
rig.show_in_front=False
groups={name:fox.vertex_groups.new(name=name) for name in joints}
for i,slot in enumerate(weights):
    assert abs(sum(slot.values())-1)<1e-5
    for name,value in slot.items():
        if value>.0001:groups[name].add([i],value,'REPLACE')
skin=fox.modifiers.new('Heartwood • linear skin','ARMATURE')
skin.object=rig
fox.parent=rig
rig.animation_data_create()
sc.render.fps=30
clips={'Idle':108,'Walk':34,'Run':24,'Sleep':120,'Excited':42,'Follow':26,'Bloom':60,'Capture':36,'Hatch':48,'Evolve':72}
actions={}
def half(t):return .5-.5*cos(tau*clamp(t))
def pulse(t,center,r):return half((t-center+r)/(2*r))
def motion(clip,u):
    p=tau*u
    gait=clip in ('Walk','Follow','Run')
    k={"Walk":.28,"Follow":.39,"Run":.47}.get(clip,0)
    stride=k*sin(p)
    sway=.063*sin(p+.77) if gait else 0
    lift=0
    crouch=(.08+.088*cos(2*p)) if gait else 0
    tuck=0
    pitch=-1.52*sin(p)
    glance=6.9*sin(p) if clip=="Idle" else -stride*9
    blink=pulse(u,.72,.041)
    wave=0
    bloom=0
    breath=.021*sin(p)
    if clip=="Sleep":
        crouch=.424+.022*sin(2*p)
        tuck=23
        pitch=19+2*sin(2*p)
        blink=1
    elif clip=="Excited":
        lift=.241*max(0,sin(2*p))**2
        wave=22+55*max(0,sin(2*p))
        crouch=.133*max(0,-sin(2*p))
        pitch=-9*sin(2*p)
    elif clip=="Capture":
        crouch=.314*half(u)
        pitch=24*half(u)
        tuck=16*half(u)
        blink=pulse(u,.56,.117)
    elif clip=="Bloom":
        bloom=half(u)
        wave=81*bloom
        breath+=.062*bloom
        pitch-=16*bloom
    elif clip in ("Hatch","Evolve"):
        lift=(.43 if clip=="Hatch" else .23)*pulse(u,.48,.35)
        crouch=.21*(pulse(u,.14,.133)+pulse(u,.86,.137))
        wave=67*half(u)
        blink=pulse(u,.175,.1)
        pitch=15*cos(p)*half(u)
        glance+=13*sin(p)
    mov={}
    def pose(key,rot=(0,0,0),d=(0,0,0)):
        mov[key]=(V(d),Euler(tuple(map(radians,rot)),'XYZ').to_quaternion())
    pose("Root",d=(sway,0,lift-crouch))
    pose("Pelvis")
    pose("Spine",(tuck+15*k,-sway*50,-17*stride),(0,0,breath))
    pose("Core",d=(0,-.012*(1+sin(p*2))-.127*bloom,0))
    pose("Head",(pitch-k*9,2.7*sin(p),glance))
    for s in (-1,1):
        lr=side(s)
        pose("Crown"+lr,(7*sin(p*2+.45),s*9*sin(p-.65)-s*16*bloom,0))
        pose("Eye"+lr,d=(0,.149*blink,0))
        pose("Arm"+lr,(s*stride*71-12-tuck-wave*.45,-s*(2+wave*.58+1.9*sin(p+.52)),s*(.98*sin(p)+wave*.11)))
        pose("Bud"+lr,(9*sin(p-.67),s*4*sin(2*p),0))
        pose("Fore"+lr,(-2.6*sin(p-.44)-16*k-.56*wave,-s*3*sin(p),0))
        pose("Hand"+lr,(4*sin(p-.7)-.16*wave,0,s*.13*wave))
        pose("Thumb"+lr,(0,-s*12*sin(p),0))
        # Two-link sagittal solve keeps each boot level through the plant.
        A,B,D=[joints[name+lr] for name in ("Thigh","Shin","Foot")]
        step=max(0,s*cos(p))
        goal=D-A+V((0,-s*stride,crouch+k*.59*step**1.8-lift*.15))
        goal.x=0.
        a,b=[math.hypot(v.y,v.z) for v in (B-A,D-B)]
        d=min(a+b-.00001,max(abs(a-b)+.0001,goal.length))
        angle=atan2(goal.z,goal.y)
        q=angle-math.acos(max(-1,min(1,(a*a+d*d-b*b)/(2*a*d))))
        r=atan2(d*sin(angle)-a*sin(q),d*cos(angle)-a*cos(q))
        thigh=math.degrees(q-atan2(B.z-A.z,B.y-A.y))
        shin=math.degrees(r-atan2(D.z-B.z,D.y-B.y))
        def wrap(x):return (x+180)%360-180
        pose("Thigh"+lr,(wrap(thigh),0,0),goal-goal.normalized()*d)
        pose("Shin"+lr,(wrap(shin-thigh),0,0))
        pose("Foot"+lr,(wrap(-shin+12*k*step),0,0))
    assert len(mov)==len(joints)==25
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
