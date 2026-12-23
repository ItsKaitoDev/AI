--!strict
-- Columns of falling characters on every side.
-- Each panel is an invisible part with text on it. The text stays still on the
-- panel and the panel falls, which is far cheaper than redrawing text every frame.

local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Parent.Config)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local CodeRain = {}

local PIXELS = 16 -- per stud
local PANEL_HEIGHT = 32
local TOP = 104 -- panels start with their middle here...
local CYCLE = 120 -- ...and fall this far before starting again, below the floor
local CENTER_Z = -10 -- the camera works in front of and behind the hero, so center on that

local GLYPHS = string.split("0123456789ABCDEFXZ0101$#%*+-=/?!:;[]{}|^~", "")
table.insert(GLYPHS, "&lt;")
table.insert(GLYPHS, "&gt;")
table.insert(GLYPHS, "&amp;")

type Faller = { rotation: CFrame, x: number, z: number, speed: number, offset: number }
type Column = { label: TextLabel, rows: number, glow: number }

local random = Random.new(29)
local folder: Folder? = nil
local parts: { BasePart } = {}
local fallers: { Faller } = {}
local frames: { CFrame } = {}
local columns: { Column } = {}
local lastSwap = -1

-- One character per line, dim at the top, brightening to a white-hot head.
local function write(rows: number, glow: number): string
	local lines = table.create(rows)
	for row = 1, rows do
		local a = (row / rows) ^ 1.5 * glow
		local r, g, b = 0, 20 + 235 * a, 8 + 102 * a
		if row == rows then
			r, g, b = 200 * glow, 255 * glow, 220 * glow
		elseif random:NextNumber() < 0.12 then
			g, b = g * 0.45, b * 0.45
		end
		lines[row] = string.format('<font color="rgb(%d,%d,%d)">%s</font>', r, g, b, GLYPHS[random:NextInteger(1, #GLYPHS)])
	end
	return table.concat(lines, "\n")
end

local function addFaller(part: BasePart, angle: number, radius: number, speed: number, offset: number)
	local x, z = math.sin(angle) * radius, CENTER_Z + math.cos(angle) * radius
	table.insert(parts, part)
	table.insert(fallers, {
		-- The part's front face, which carries the text, looks at the middle.
		rotation = CFrame.lookAt(Vector3.new(x, 0, z), Vector3.new(0, 0, CENTER_Z)).Rotation,
		x = x,
		z = z,
		speed = speed,
		offset = offset,
	})
end

local function addPanel(parent: Instance, angle: number, radius: number, width: number, count: number, glow: number, speed: number, offset: number)
	local part = Make.part("Rain", Vector3.new(width, PANEL_HEIGHT, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS
	gui.LightInfluence = 0
	gui.Brightness = Config.Look.RainBrightness
	gui.Parent = part

	local slot = width * PIXELS / count
	for index = 1, count do
		local size = random:NextInteger(15, math.floor(math.min(slot, 32)))
		local most = math.floor(PANEL_HEIGHT * PIXELS / (size * 1.2))
		local rows = random:NextInteger(math.floor(most * 0.4), most)
		local columnGlow = glow * random:NextNumber(0.35, 1)

		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromOffset((index - 1) * slot, random:NextNumber() * (most - rows) * size * 1.2)
		label.Size = UDim2.fromOffset(slot, rows * size * 1.2)
		label.Font = Enum.Font.Code
		label.TextSize = size
		label.TextYAlignment = Enum.TextYAlignment.Top
		label.TextColor3 = Color3.new(1, 1, 1) -- each character carries its own color
		label.RichText = true
		label.Text = write(rows, columnGlow)
		label.Parent = gui
		table.insert(columns, { label = label, rows = rows, glow = columnGlow })
	end
	part.Parent = parent
	addFaller(part, angle, radius, speed, offset)
end

function CodeRain.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "CodeRain"
	folder = created

	-- The far ring is dimmer, so the near one stands out.
	local far = Config.VFX.Atmosphere.FarRain
	local rings = if low
		then { { lanes = 26, radius = 47, width = 8, columns = 3, glow = 1, copies = 3 }, { lanes = 16, radius = 72, width = 15, columns = 5, glow = far, copies = 2 } }
		else { { lanes = 36, radius = 47, width = 7.5, columns = 4, glow = 1, copies = 3 }, { lanes = 28, radius = 72, width = 13, columns = 6, glow = far, copies = 2 } }
	for _, ring in rings do
		for lane = 1, ring.lanes do
			local angle = (lane + random:NextNumber(-0.2, 0.2)) / ring.lanes * math.pi * 2
			local radius = ring.radius + random:NextNumber(0, 14)
			local speed = random:NextNumber(Config.Look.RainSlowest, Config.Look.RainFastest)
			local offset = random:NextNumber(0, CYCLE)
			for copy = 0, ring.copies - 1 do
				addPanel(created, angle, radius, ring.width, ring.columns, ring.glow, speed, offset + copy * CYCLE / ring.copies)
			end
		end
	end

	-- Small drifting dashes, and thin fixed lines running floor to ceiling.
	for _ = 1, if low then 24 else 60 do
		local dash = Make.part("Dash", Vector3.new(random:NextNumber(0.3, 1.1), 0.16, 0.05), Config.Look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.3, 0.8)), Enum.Material.Neon)
		dash.Parent = created
		addFaller(dash, random:NextNumber(0, math.pi * 2), random:NextNumber(41, 58), random:NextNumber(1, 5), random:NextNumber(0, CYCLE))
	end
	for index = 1, 16 do
		local angle = (index + random:NextNumber(-0.3, 0.3)) / 16 * math.pi * 2
		local radius = random:NextNumber(45, 65)
		local line = Make.part("Wire", Vector3.new(0.07, 110, 0.07), Config.Look.FloorLine:Lerp(Color3.new(0, 0, 0), 0.55), Enum.Material.Neon)
		line.CFrame = Stage.origin() * CFrame.new(math.sin(angle) * radius, 55, CENTER_Z + math.cos(angle) * radius)
		line.Parent = created
	end
end

function CodeRain.open(ctx: any)
	CodeRain.prepare(ctx.low)
	lastSwap = -1;
	(folder :: Folder).Parent = ctx.folder
end

function CodeRain.update(ctx: any, t: number)
	local base = Config.SetOrigin
	for index, faller in fallers do
		local y = TOP - (faller.offset + faller.speed * t) % CYCLE
		frames[index] = CFrame.new(base.X + faller.x, base.Y + y, base.Z + faller.z) * faller.rotation
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

	-- A few columns change their characters each moment, so the code feels alive.
	local tick = math.floor(t * 12)
	if tick ~= lastSwap and not ctx.low then
		lastSwap = tick
		for _ = 1, 3 do
			local column = columns[random:NextInteger(1, #columns)]
			column.label.Text = write(column.rows, column.glow)
		end
	end
end

function CodeRain.close() end

return CodeRain
