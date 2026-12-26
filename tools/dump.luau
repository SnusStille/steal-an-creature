local r = require("@lune/roblox")
local fs = require("@lune/fs")
local game = r.deserializePlace(fs.readFile("StealACreature.rbxl"))
local parts = {}
for _, p in game.Workspace:GetDescendants() do
	if p:IsA("BasePart") and p.Transparency < 1 then
		local c = p.Color
		local shape = if p.ClassName == "Part" then p.Shape.Name else p.ClassName
		table.insert(
			parts,
			{
				p.Name,
				shape,
				{ p.CFrame:GetComponents() },
				{ p.Size.X, p.Size.Y, p.Size.Z },
				{ c.R, c.G, c.B },
				p.Material.Name,
                p.Transparency,
                p:GetAttribute("Motion") or "",
			}
		)
	end
end
fs.writeFile("build/parts.json", require("@lune/serde").encode("json", parts))
print("Visible geometry:", #parts)
