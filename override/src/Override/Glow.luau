--!strict
-- A soft round glow: hot in the middle, green around it, fading to nothing.
-- Built from nested circles, or from one picture if Config.Images.SoftGlow is set.

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)

local Glow = {}
Glow.__index = Glow

local MANY, FEW = 18, 12 -- circles in a fine glow and in a simple one
local PEAK = 0.96 -- how solid the very middle gets
local FALLOFF = 2.6 -- higher keeps the light closer to the middle
local HOT_REACH = 0.42 -- the white-green middle, as a share of the whole

local function fillGui(gui: Instance, hot: boolean, fine: boolean): { { item: any, base: number } }
	local made = {}
	local image = Config.Images.SoftGlow
	if image ~= "" then
		local picture = Instance.new("ImageLabel")
		picture.BackgroundTransparency = 1
		picture.Size = UDim2.fromScale(1, 1)
		picture.Image = image
		picture.ImageColor3 = if hot then Config.Look.Hot else Config.Look.Green
		picture.Parent = gui
		return { { item = picture, base = 0 } }
	end
	-- Each circle adds just enough light that together they follow one smooth curve,
	-- so no single edge shows.
	local count = if fine then MANY else FEW
	local peak = if hot then PEAK else PEAK * 0.6
	local reached = 0
	for index = 1, count do
		local across = 1 - (index - 1) / count
		local wanted = peak * (1 - across + 0.5 / count) ^ FALLOFF
		local solid = (wanted - reached) / (1 - reached)
		reached = wanted
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.5)
		frame.Size = UDim2.fromScale(across, across)
		frame.BorderSizePixel = 0
		local heat = if hot then math.clamp((HOT_REACH - across) / HOT_REACH, 0, 1) else 0
		frame.BackgroundColor3 = Config.Look.Green:Lerp(Config.Look.Hot, heat)
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(1, 0)
		round.Parent = frame
		frame.Parent = gui
		made[index] = { item = frame, base = 1 - solid }
	end
	return made
end

local function create(parent: Instance, gui: any, flat: boolean, hot: boolean, fine: boolean)
	local part = Make.part("Glow", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	gui.LightInfluence = 0
	gui.Brightness = 2
	gui.Enabled = false
	gui.Parent = part
	part.Parent = parent
	return setmetatable({ part = part, gui = gui, flat = flat, layers = fillGui(gui, hot, fine), strength = -1 }, Glow)
end

-- Always faces the camera. fine uses more circles: best for big glows.
function Glow.point(parent: Instance, hot: boolean, fine: boolean)
	return create(parent, Instance.new("BillboardGui"), false, hot, fine)
end

-- Lies on the floor
function Glow.floor(parent: Instance, hot: boolean, fine: boolean)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(256, 256)
	return create(parent, gui, true, hot, fine)
end

-- size is in studs, strength is 0 to 1. tall makes an oval.
function Glow.set(self: any, position: Vector3, size: number, strength: number, tall: number?)
	local shown = size > 0.05 and strength > 0.02
	if self.gui.Enabled ~= shown then
		self.gui.Enabled = shown
	end
	if not shown then
		return
	end
	self.part.CFrame = CFrame.new(position)
	if self.flat then
		self.part.Size = Vector3.new(size, 0.05, tall or size)
	else
		self.gui.Size = UDim2.fromScale(size, tall or size)
	end
	local step = math.floor(math.min(strength, 1) * 25 + 0.5) / 25
	if step ~= self.strength then
		self.strength = step
		for _, layer in self.layers do
			local clear = 1 - (1 - layer.base) * step
			if layer.item:IsA("ImageLabel") then
				layer.item.ImageTransparency = clear
			else
				layer.item.BackgroundTransparency = clear
			end
		end
	end
end

function Glow.hide(self: any)
	if self.gui.Enabled then
		self.gui.Enabled = false
	end
end

return Glow
