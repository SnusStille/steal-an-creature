local RS = game:GetService("ReplicatedStorage")
local ids = require(RS.Bloom.Audio)
local round = require(RS.Bloom.Catalog).round
local M = {}
local pool, tracks = {}, {}
local level, volume = 0.75, 0.5
local fallback = {
	Buckling = "action_get_up.mp3",
	GlassFall = "impact_water.mp3",
	GroundHit = "impact_water.mp3",
	Steam = "impact_water.mp3",
	Ignite = "action_falling.mp3",
	Tread = "action_jump.mp3",
	Plate = "action_get_up.mp3",
	Impact = "action_jump.mp3",
	Crack = "action_get_up.mp3",
	Break = "impact_water.mp3",
	Explosion = "impact_water.mp3",
	Collapse = "action_falling.mp3",
	Debris = "action_jump.mp3",
	Punch = "action_jump.mp3",
	Fire = "action_falling.mp3",
}
local cursor = 0
local last = {}
local function source(name)
	if ids[name] then
		return "rbxassetid://" .. ids[name]
	end
	return "rbxasset://sounds/" .. (fallback[name] or "electronicpingshort.wav")
end
function M.play(name, at, pitch, gain)
	if level <= 0 then
		return
	end
	local t = os.clock()
	if last[name] and t - last[name] < 0.045 then
		return
	end
	last[name] = t
	cursor = cursor % 12 + 1
	local snd = pool[cursor]
	if not snd or not snd.Parent then
		snd = Instance.new("Sound")
		snd.RollOffMaxDistance = 145
		snd.RollOffMinDistance = 14
		pool[cursor] = snd
	else
		snd:Stop()
	end
	snd.SoundId = source(name)
	snd.PlaybackSpeed = if ids[name] then 1 else pitch or 1
	snd.Volume = level * (gain or (if name == "Tap" then 0.15 else 0.48))
	snd.Parent = at or game:GetService("SoundService")
	snd:Play()
end
function M.tick(p, t, pos, left, phase)
	local nextLevel = if p.sound then (p.fx or 75) / 100 else 0
	if nextLevel == 0 and level ~= 0 then
		for _, snd in pool do
			snd:Stop()
		end
	end
	level = nextLevel
	volume = (p.music or 50) / 100
	local weight = math.clamp((round.warn - left) / math.max(1, round.warn - round.critical), 0, 1)
	local lab = pos.Z < -80
	for _, key in { "Plaza", "Explore", "Danger", "Restore" } do
		if not ids[key] then
			continue
		end
		local track = tracks[key]
		if not track then
			track = Instance.new("Sound")
			track.SoundId = source(key)
			track.Volume = 0
			track.Looped = true
			track.Parent = game:GetService("SoundService")
			track:Play()
			tracks[key] = track
		end
		if track.IsLoaded and track.TimeLength > 0 then
			local offset = t % track.TimeLength
			if math.abs(track.TimePosition - offset) > 0.4 then
				track.TimePosition = offset
			end
		end
		local share = if left <= 0
			then (if key == "Restore" and phase == "Rebuilding" then 1 else 0)
			elseif key == "Danger" then weight
			elseif key == (if lab then "Explore" else "Plaza") then 1 - weight
			else 0
		track.Volume += (share * volume * 0.62 - track.Volume) * 0.16
	end
end
return M
