-- All motion is a function of server time and immutable bind transforms. A
-- streamed-in pane joins the same wave, even on a late joining client.
local C=require(game:GetService("ReplicatedStorage").Bloom.Catalog)
local sound=require(script.Parent.AudioMix)
local CS=game:GetService("CollectionService")
local nodes=workspace.Bloomwake.Nodes
local pieces,alarms,burners={},{},{}
local dirty=true
local function watch(tag,cache,attach)
	local function register(p)
		if not cache[p] then cache[p]=attach(p) dirty=true end
	end
	CS:GetInstanceAddedSignal(tag):Connect(register)
	CS:GetInstanceRemovedSignal(tag):Connect(function(p) cache[p]=nil end)
	for _,p in CS:GetTagged(tag) do register(p) end
end
local function spark(p)
	local burst=Instance.new("ParticleEmitter")
	burst.Enabled=false
	burst.Texture="rbxasset://textures/particles/sparkles_main.dds"
	burst.Color=ColorSequence.new(Color3.fromHex("FFFCC0"),Color3.fromHex("FF8D37"))
	burst.LightEmission=1
	burst.Lifetime=NumberRange.new(.2,.8)
	burst.Speed=NumberRange.new(10,26)
	burst.SpreadAngle=Vector2.new(180,180)
	burst.Acceleration=Vector3.new(0,-29,0)
	burst.Parent=p
	return burst
end
watch("Breakaway",pieces,function(p)
	local loc=p.Position
	local h=(loc.X*13.39+loc.Y*9.817+loc.Z*6.71)%1
	local kind=p:GetAttribute("Motion")
	return {base=p.CFrame,opacity=p.Transparency,kind=kind,i=p:GetAttribute("Sector"),
		side=p:GetAttribute("Slide"),crack=p:GetAttribute("Damage"),seed=h,
		sign=if loc.X<0 then -1 else 1}
end)
watch("Beacon",alarms,function(p) return p:FindFirstChild("Pulse") end)
watch("Furnace",burners,function(p) return true end)
local hits,burst,smoke={},{},{}
for i=1,7 do
	local gate=nodes["Door"..i]
	burst[i]=spark(gate)
	local dust=Instance.new("ParticleEmitter")
	dust.Enabled=false
	dust.Texture="rbxasset://textures/particles/smoke_main.dds"
	dust.Lifetime=NumberRange.new(1.7,3)
	dust.Color=ColorSequence.new(Color3.fromHex("F4C890"),Color3.fromHex("556584"))
	dust.Size=NumberSequence.new(4,23)
	dust.Transparency=NumberSequence.new(.35,1)
	dust.Speed=NumberRange.new(6,23)
	dust.SpreadAngle=Vector2.new(96,96)
	dust.Parent=gate
	smoke[i]=dust
end
local lastPhase,lastSec,stage,lastFire
local paused=false
local function ease(t) t=math.clamp(t,0,1) return t*t*(3-2*t) end
return function(t,pos,p,left,phase)
	local reduced=p.reduced
	local sec=math.ceil(left)
	if sec~=lastSec then
		lastSec=sec
		if left>0 and (sec==30 or sec==20 or sec<=10) then sound.play("Alarm",nil,if sec<=10 then 1.64 else .86) end
		if left>0 and (not lastFire or t-lastFire>4) then
			lastFire=t
			for base in burners do
				if (base.Position-pos).Magnitude<21 then sound.play("Fire",base,.45) break end
			end
		end
	end
	if phase~=lastPhase then
		if phase=="Collapse" then stage=0 sound.play("Collapse",nil,.52)
		elseif phase=="Rebuilding" then sound.play("Rebuild",nil,.78) end
		lastPhase=phase
		dirty=true
	end
	local falling=left<=0
	local rising=phase=="Rebuilding"
	if falling and not rising then
		local wave=math.min(7,math.floor(-left/C.round.fall*9)+1)
		if wave~=stage then
			stage=wave
			if not reduced then smoke[wave]:Emit(38) burst[wave]:Emit(65) end
			sound.play(if wave%2==1 then "Explosion" else "Debris",nodes["Door"..wave],.58)
		end
	end
	for base in burners do
		local fire=base:FindFirstChild("Fuel")
		local soot=base:FindFirstChild("Soot")
		if fire then fire.Enabled=not reduced and not rising end
		if soot then soot.Enabled=not reduced and not rising end
	end
	for _,lamp in alarms do
		lamp.Brightness=if reduced then 1.4 elseif left<=30 and not rising then 3+2*math.cos(5*t) else 1.35
	end
	local gates={}
	for i=1,7 do
		local gate=nodes["Door"..i]
		local impact=gate:GetAttribute("Impact") or 0
		local hp=gate:GetAttribute("Health") or C.durability[i]
		local age=t-impact
		gates[i]={hp=hp,age=age}
		if hits[i]~=impact then
			dirty=true hits[i]=impact
			if impact>0 and age<.6 then
				if not reduced then burst[i]:Emit(if hp==0 then 55 else 14) end
				sound.play(if hp==0 then "Break" elseif hp<=C.durability[i]*.45 then "Crack" else "Impact",gate,.82)
				if hp==0 and not reduced then smoke[i]:Emit(16) end
			end
		end
		if age<1 then dirty=true end
	end
	if not dirty and left>10 and paused==reduced then return end
	paused=reduced
	dirty=false
	for part,a in pieces do
		local cf,alpha=a.base,a.opacity
		local gate=gates[a.i]
		if a.side then
			if a.crack and gate.hp<=(1-a.crack*.24)*C.durability[a.i] then alpha=0 end
			if gate.hp<=0 then
				local u=if reduced then 1 else ease(gate.age/.63)
				cf*=CFrame.new(15*a.side*u,-3*u*u,0)*CFrame.Angles(0,0,-a.side*.2*u)
				alpha=math.max(alpha,u)
			elseif not reduced and gate.age<.26 then
				cf+=Vector3.new(0,0,-math.sin(math.clamp(gate.age/.26,0,1)*math.pi)*.56)
			end
		end
		if falling then
			local step=(a.i-1)*.095+a.seed*.11
			local u=if rising then 1-ease(((-left-C.round.fall)/C.round.rise-(.58-step))/.37)
				else ease((-left/C.round.fall-step)/.29)
			if not reduced then
				local drop=math.max(0,cf.Position.Y-1)
				local x=(if a.kind=="Window" then 15 elseif a.kind=="Roof" then -5 else 6)
				cf=(cf+Vector3.new(a.sign*x*u, -drop*u*u, math.sin(a.seed*31)*9*u))
					*CFrame.Angles((a.seed-.5)*1.8*u,0,a.sign*(.32+a.seed*1.1)*u)
			else alpha=math.max(alpha,.8*u) end
		elseif left<=10 and not reduced then
			cf+=Vector3.new(.23*math.sin(13*t+a.seed*7),-.4*a.seed,0)*math.clamp(1-left/10,0,1)
		end
		part.CFrame=cf
		part.Transparency=alpha
	end
end
