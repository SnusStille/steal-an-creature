"""Rest pose, two-link leg solves, stylized action curves and export samples."""
arm=bpy.data.armatures.new('Sporeling • motion')
rig=bpy.data.objects.new('Dew',arm)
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
joint('Pelvis','Root',(0,.82,1.14))
joint('Spine','Root',(0,-.17,1.26))
joint('Head','Spine',(0,-.65,1.32))
joint('Throat','Spine',(0,-.72,.81))
joint('Crown','Head',(0,-.68,2.29))
joint('Spire','Pelvis',(0,1.01,1.94))
for s in (-1,1):
    lr=side(s)
    joint('Cap'+lr,'Spine',(s*.826,.19,1.884))
    joint('Eye'+lr,'Head',(s*.798,-1.502,1.957))
    joint('Lid'+lr,'Head',(s*.798,-1.42,1.92))
    for back in (False,True):
        k=('Rear' if back else 'Fore')+lr
        joint(k,'Pelvis' if back else 'Spine',(s*1.04,.89 if back else -.58,1.22 if back else 1.16))
        joint('Shin'+k,k,(s*1.24,.148 if back else -.67,.66))
        joint('Digits'+k,'Shin'+k,(s*1.3,1.46 if back else -1.32,.201))
bpy.ops.object.mode_set(mode='OBJECT')
arm.display_type='STICK'
rig.show_in_front=False
groups={name:fox.vertex_groups.new(name=name) for name in joints}
for i,slot in enumerate(weights):
    assert abs(sum(slot.values())-1)<1e-5
    for name,value in slot.items():
        if value>.0001:groups[name].add([i],value,'REPLACE')
skin=fox.modifiers.new('Dew • linear skin','ARMATURE')
skin.object=rig
fox.parent=rig
rig.animation_data_create()
sc.render.fps=30
clips={'Idle':108,'Walk':30,'Run':22,'Sleep':120,'Excited':42,'Follow':26,'Shell':42,'Capture':36,'Hatch':48,'Evolve':72}
actions={}
def half(t):return .5-.5*cos(tau*clamp(t))
def pulse(t,center,r):return half((t-center+r)/(2*r))
def motion(clip,u):
    p=tau*u
    gait=clip in ('Walk','Follow','Run')
    swim=clip=='Walk'
    asleep=clip=='Sleep'
    launch=0.
    load=0.
    blink=0.
    pitch=0.
    tilt=0.
    scan=0.
    breath=.031*sin(p)
    spring=sin(p-.5)*3
    if gait:
        h={'Walk':.132,'Follow':.45,'Run':.81}[clip]
        flight=clamp((u-.17)/.62)
        launch=h*4*flight*(1-flight)
        load=.105*(pulse(u,.12,.12)+pulse(u,.84,.114))
        pitch=-8*sin(tau*(flight))*(h+.2)
        spring+=14*sin(p)*h-7*h*pulse(u,.87,.10)
        tilt=3.12*sin(p) if swim else 0
    elif asleep:
        load=.133+.011*sin(2*p)
        pitch=7+sin(p)
        blink=1
        tilt=4
    elif clip=='Idle':
        scan=6*sin(p)
        tilt=5*pulse(u,.25,.215)
        spring+=3.8*sin(2*p-.47)
        blink=pulse(u,.65,.062)
        pitch=-3.3*sin(2*p)
    elif clip=='Excited':
        launch=.53*max(0,sin(p*2))**2
        load=.094*max(0,-sin(p*2))
        tilt=8*sin(p)
        pitch=-7*launch
        spring=11*sin(2*p)
    elif clip=='Capture':
        load=.11*half(u)
        scan=19*half(u)*sin(p)
        blink=pulse(u,.57,.11)
    elif clip=='Shell':
        load=.14*half(u)
        pitch=8*half(u)
        blink=pulse(u,.45,.17)
        spring=13*half(u)
    elif clip=='Hatch':
        launch=.62*pulse(u,.48,.251)
        load=.109*(pulse(u,.194,.185)+pulse(u,.78,.143))
        blink=pulse(u,.185,.16)
        tilt=9*pulse(u,.85,.146)
    else:
        launch=.57*half(u)
        pitch=-13*half(u)
        scan=13*sin(p)
        spring=16*sin(p*2)
    mov={}
    def pose(key,rot=(0,0,0),d=(0,0,0)):
        mov[key]=(V(d),Euler(tuple(map(radians,rot)),'XYZ').to_quaternion())
    pose('Root',d=(0,0,launch-load))
    pose('Pelvis',d=(0,0,.4*breath))
    pose('Spine',d=(0,0,breath))
    pose('Throat',d=(0,-.045*sin(2*p)-(.061*pulse(u,.33,.13) if clip=='Idle' else 0)-(.12*half(u) if clip=='Shell' else 0),0))
    pose('Head',(pitch,tilt,scan))
    pose('Crown',(spring,3*sin(p),0))
    pose('Spire',(-spring*.8+2.6*sin(2*p-.68),4*sin(p+.2),0))
    for s in (-1,1):
        lr=side(s)
        pose('Cap'+lr,(spring*.82+sin(p-s*.5)*3,-s*spring*.69,s*2*sin(2*p-.25)))
        pose('Eye'+lr,d=(-s*.24*blink,.43*blink,0))
        pose('Lid'+lr,d=(s*.105*blink,-.267*blink,0))
        for rear in (False,True):
            k=('Rear' if rear else 'Fore')+lr
            A,B,D=joints[k],joints['Shin'+k],joints['Digits'+k]
            target=V((0,0,load))-mov[parents[k]][0]
            target.y+=launch*(.52 if rear else -.37)
            target.z+=launch*(-.44 if rear else .11)
            if gait:
                target.y+=.13*sin(p)
                target.z+=.08*max(0,sin(s*p)) if swim else 0
            v=D+target-A
            v.x=0.
            a=math.hypot((B-A).y,(B-A).z)
            b=math.hypot((D-B).y,(D-B).z)
            d=min(a+b-.00001,max(abs(a-b)+.0001,v.length))
            ang=atan2(v.z,v.y)
            q=ang+(-1 if rear else 1)*math.acos(max(-1,min(1,(a*a+d*d-b*b)/(2*a*d))))
            r=atan2(d*sin(ang)-a*sin(q),d*cos(ang)-a*cos(q))
            upper=math.degrees(q-atan2(B.z-A.z,B.y-A.y))
            lower=math.degrees(r-atan2(D.z-B.z,D.y-B.y))
            def wrap(x):return (x+180)%360-180
            pose(k,(wrap(upper),0,0),v-v.normalized()*d)
            pose('Shin'+k,(wrap(lower-upper),0,0))
            pose('Digits'+k,(wrap(-lower+launch*18),0,0))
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
