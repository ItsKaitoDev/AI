--!strict
-- HACK: the floating keyboard and three angular holographic screens.

local Config = require(script.Parent.Parent.Config)
local Draw = require(script.Parent.Parent.Draw)
local Glitch = require(script.Parent.Parent.Glitch)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local Terminals = {}

local PIXELS = 200 -- per stud; high, because the camera ends up very close
local KEY_ROWS, KEY_COLUMNS = 4, 11
local random = Random.new(3)

type Panel = { part: Part, canvas: Draw.Canvas }
type Key = { part: BasePart, home: CFrame }

local folder: Folder? = nil
local main: Panel, list: Panel, channels: Panel
local keyboard: Part
local keys: { Key } = {}
local enter: Key
local glitch: any

local linkedLine: TextLabel, prompt: TextLabel, readout: TextLabel, ready: TextLabel
local cursor: Frame
local boundRows: { TextLabel } = {}
local bars: { Frame } = {}

local idle = Color3.fromRGB(0, 48, 24) -- a key at rest
local green, dim, hot = Config.Look.Green, Config.Look.Green:Lerp(Color3.new(0, 0, 0), 0.55), Config.Look.Hot

local function makePanel(parent: Instance, name: string, width: number, height: number, title: string): Panel
	local part = Make.part(name, Vector3.new(width, height, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- the side facing the hero
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS
	gui.LightInfluence = 0
	gui.Brightness = 1.8
	gui.Parent = part
	part.Parent = parent

	local w, h = width * PIXELS, height * PIXELS
	local canvas = { parent = gui, width = w, height = h }
	Draw.box(canvas, 12, 12, w - 24, h - 24, Color3.fromRGB(0, 10, 5), 0.06)
	-- Outline with cut corners
	Draw.outline(canvas, { 34, 4, w - 110, 4, w - 5, 100, w - 5, h - 4, 84, h - 4, 5, h - 90, 5, 42, 34, 4 }, 6, green)
	Draw.line(canvas, 8, 78, w - 34, 78, 3, green)
	Draw.text(canvas, 40, 18, title, 40, green)
	for i = 0, 5 do
		local x = w - 270 + i * 26
		Draw.line(canvas, x, 60, x + 18, 26, 12, green)
	end
	return { part = part, canvas = canvas }
end

local function buildMain(parent: Instance)
	main = makePanel(parent, "MainScreen", 6, 2.7, "01 // LOCAL  :  OPERATOR")
	local c = main.canvas
	local w = c.width
	Draw.text(c, 60, 98, "~ NEURAL LINK  /  REMOTE", 52, green)
	linkedLine = Draw.text(c, 60, 168, "", 52, hot)
	Draw.line(c, 10, 240, w - 10, 240, 2, dim)
	prompt = Draw.text(c, 60, 256, ">", 96, hot)
	cursor = Draw.box(c, 0, 268, 40, 84, hot)

	for i = 0, 3 do
		Draw.line(c, 24, 110 + i * 62, 24, 144 + i * 62, 6, green)
	end
	for i = 0, 48 do
		Draw.line(c, 62 + i * 22, 384, 62 + i * 22, if i % 5 == 0 then 416 else 406, 3, green)
	end
	for i = 0, 3 do
		Draw.line(c, 62 + i * 275, 434, 300 + i * 275, 434, 4, green)
	end
	Draw.line(c, 70, 460, w - 10, 460, 2, dim)
	for i = 0, 15 do
		Draw.line(c, w - 44, 130 + i * 19, w - 18, 130 + i * 19, 3, dim)
	end
	local x = 340
	for _ = 1, 34 do
		local width = random:NextInteger(2, 9)
		Draw.box(c, x, 476, width, 34, dim)
		x += width + random:NextInteger(3, 9)
	end
	ready = Draw.text(c, 100, 474, "READY", 32, green)
	readout = Draw.text(c, w - 190, 474, "", 32, green)
end

local function buildSides(parent: Instance)
	list = makePanel(parent, "RigList", 3.6, 2, "02 // RIGS")
	for index = 1, Config.Targets.Most do
		boundRows[index] = Draw.text(list.canvas, 50, 90 + (index - 1) * 52, string.format("RIG_%02d  //  BOUND", index), 42, green)
	end
	channels = makePanel(parent, "Channels", 2.4, 2, "03 // CHANNELS")
	for index = 1, 12 do
		local bar = Draw.box(channels.canvas, 40 + (index - 1) * 33, 350, 22, 200, green)
		bar.AnchorPoint = Vector2.new(0, 1)
		bars[index] = bar
	end
end

local function buildKeyboard(parent: Instance)
	keyboard = Make.part("Keyboard", Vector3.new(3, 0.08, 1.2), Color3.fromRGB(0, 235, 130), Enum.Material.Neon)
	local glow = Instance.new("PointLight")
	glow.Color = green
	glow.Brightness = 1.5
	glow.Range = 7
	glow.Shadows = false
	glow.Parent = keyboard
	keyboard.Parent = parent

	local tray = Make.part("Tray", Vector3.new(2.7, 0.03, 0.94), Color3.fromRGB(0, 10, 5))
	tray.Parent = parent
	table.insert(keys, { part = tray, home = CFrame.new(0, 0.05, 0) })
	local function key(x: number, z: number, width: number): Key
		local part = Make.part("Key", Vector3.new(width, 0.05, 0.16), idle, Enum.Material.Neon)
		part.Parent = parent
		local made = { part = part, home = CFrame.new(x, 0.09, z) }
		table.insert(keys, made)
		return made
	end
	for row = 1, KEY_ROWS do
		for column = 1, KEY_COLUMNS do
			key(-1.2 + (column - 1) * 0.21, -0.33 + (row - 1) * 0.22, 0.15)
		end
	end
	enter = key(1.18, 0, 0.26) -- the hero's right-hand side
end

function Terminals.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Terminals"
	folder = created
	buildMain(created)
	buildSides(created)
	buildKeyboard(created)
	glitch = Glitch.new(created, if low then 14 else 34, 3)
end

function Terminals.open(ctx: any)
	Terminals.prepare(ctx.low)
	linkedLine.Text = string.format("OK   %02d/%02d   LINKED", #ctx.rigs, #ctx.rigs)
	local origin = Stage.origin()
	local s = ctx.headY / 4.5
	local function at(x: number, y: number, z: number, yaw: number): CFrame
		return origin * CFrame.new(x * s, y * s, z * s) * CFrame.Angles(0, math.rad(yaw), 0)
	end
	main.part.CFrame = at(-3.1, 3.4, -5.1, -8)
	list.part.CFrame = at(-10.3, 3.1, -6.6, 35)
	channels.part.CFrame = at(2, 2.2, -4, -25) * CFrame.Angles(math.rad(-30), 0, 0)
	keyboard.CFrame = at(0, 2.6, -1.9, 0) * CFrame.Angles(math.rad(12), 0, 0)
	for _, key in keys do
		key.part.CFrame = keyboard.CFrame * key.home
	end
end

local function setText(label: TextLabel, text: string)
	if label.Text ~= text then
		label.Text = text
	end
end

local pressed: Key? = nil

local function press(key: Key?)
	if key == pressed then
		return
	end
	if pressed then
		pressed.part.Color = idle
		pressed.part.CFrame = keyboard.CFrame * pressed.home
	end
	pressed = key
	if key then
		key.part.Color = hot
		key.part.CFrame = keyboard.CFrame * key.home * CFrame.new(0, -0.025, 0)
	end
end

-- How much of `word` has been typed. Also returns the time since the latest letter.
local function typed(word: string, start: number, step: number, t: number): (string, number)
	local count = math.clamp(math.floor((t - start) / step) + 1, 0, #word)
	return string.sub(word, 1, count), t - (start + (count - 1) * step)
end

function Terminals.update(_ctx: any, t: number)
	local shown = t < Config.Beats.Dive
	Stage.show(folder :: Folder, shown)
	if not shown then
		glitch:hide()
		return
	end

	-- The first word is typed and entered, the reply appears, then the second.
	local typing = Config.Typing
	local second = t >= typing.LinkedAt
	local word, start, step = typing.First, typing.FirstAt, typing.FirstStep
	if second then
		word, start, step = typing.Second, typing.SecondAt, typing.SecondStep
	end
	local text, sinceKey = typed(word, start, step, t)
	setText(prompt, "> " .. text)
	linkedLine.Visible = second
	cursor.Position = UDim2.fromScale((74 + prompt.TextBounds.X) / main.canvas.width, cursor.Position.Y.Scale)
	-- Solid while typing, a slow blink while waiting.
	cursor.Visible = sinceKey < 0.25 or math.floor(t * 4) % 2 == 0
	setText(ready, if t >= typing.EnterAt then "SEND" else "READY")
	setText(readout, string.format("%05.2f", (t * 31.7) % 100))

	for index, row in boundRows do
		row.Visible = index <= Stage.count() and t >= typing.BoundAt + (index - 1) * typing.BoundStep
	end
	local beat = math.floor(t * 10)
	for index, bar in bars do
		local level = 0.5 + 0.5 * math.noise(index * 0.7, beat * 0.35, 4) * 1.6
		bar.Size = UDim2.fromScale(bar.Size.X.Scale, math.clamp(level, 0.08, 1) * 0.6)
	end

	-- Light the key being pressed
	if t >= typing.EnterAt then
		press(enter)
	elseif #text > 0 and sinceKey < step * 0.7 then
		press(keys[2 + (string.byte(text, #text) * 7 + #text * 5) % (KEY_ROWS * KEY_COLUMNS)])
	else
		press(nil)
	end

	-- The screens tear into view, and again as Enter is hit.
	local strength = math.max(1 - t / 0.75, if t >= typing.EnterAt then 0.7 else 0)
	glitch:draw(main.part.CFrame * CFrame.new(0, 0, 0.3), Vector3.new(8, 3.4, 1.5), strength, t)
end

function Terminals.close()
	press(nil)
	glitch:hide()
end

return Terminals
