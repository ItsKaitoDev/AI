--!strict
-- Tiny specks floating close to the camera, for a sense of depth.
-- They hang still in the room while the camera moves past them.

local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Parent.Config)
local Make = require(script.Parent.Parent.Make)

local Motes = {}

local BOX = 15 -- studs: specks leaving one side of this box come back on the other
local NEAREST = 3

type Mote = { home: Vector3, drift: Vector3, spin: number }

local folder: Folder? = nil
local parts: { BasePart } = {}
local motes: { Mote } = {}
local frames: { CFrame } = {}
local away = CFrame.new(Config.SetOrigin - Vector3.new(0, 40, 0))

function Motes.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Motes"
	folder = created
	local random = Random.new(61)
	for index = 1, if low then 10 else 34 do
		local size = Config.VFX.Atmosphere.Motes * random:NextNumber(0.35, 1)
		local color = Config.Look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.1, 0.65))
		local part = Make.part("Mote", Vector3.new(size * random:NextNumber(1, 2.5), size, size), color, Enum.Material.Neon)
		part.CFrame = away
		part.Parent = created
		parts[index] = part
		motes[index] = {
			home = Vector3.new(random:NextNumber(0, BOX), random:NextNumber(0, BOX), random:NextNumber(0, BOX)),
			drift = Vector3.new(random:NextNumber(-0.3, 0.3), random:NextNumber(-0.7, 0.25), random:NextNumber(-0.3, 0.3)),
			spin = random:NextNumber(-2, 2),
		}
	end
end

function Motes.open(ctx: any)
	Motes.prepare(ctx.low);
	(folder :: Folder).Parent = ctx.folder
end

function Motes.update(ctx: any, t: number)
	local eye = ctx.camera.Position
	local function wrap(home: number, camera: number): number
		return (home - camera) % BOX - BOX / 2
	end
	for index, mote in motes do
		local spot = mote.home + mote.drift * t
		local offset = Vector3.new(wrap(spot.X, eye.X), wrap(spot.Y, eye.Y), wrap(spot.Z, eye.Z))
		frames[index] = if offset.Magnitude < NEAREST then away else CFrame.new(eye + offset) * CFrame.Angles(0, 0, mote.spin * t)
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

function Motes.close() end

return Motes
