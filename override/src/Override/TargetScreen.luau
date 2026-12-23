--!strict
-- What a target sees while held: Config.TargetMessage typed across a dimmed screen.
-- Everything fades or drifts slowly, so nothing flashes.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Config = require(script.Parent.Config)
local Ease = require(script.Parent.Ease)

local TargetScreen = {}

local STEP_NAME = "OverrideTargetScreen"
local FADE = 0.3
local TYPE_TIME = 0.9
local DOT_TIME = 0.45 -- seconds between the dots at the end of the message
local DIM = 0.35 -- how see-through the dark layer is

local gui: ScreenGui? = nil
local shade: Frame
local label: TextLabel
local lines: { Frame } = {}
local scraps: { { frame: Frame, x: number, speed: number } } = {}
local showing = false
local random = Random.new(41)

local function box(name: string, color: Color3, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

local function build(): ScreenGui
	local green = Config.Look.Green
	local created = Instance.new("ScreenGui")
	created.Name = "OverrideTargetScreen"
	created.ResetOnSpawn = false
	created.DisplayOrder = 1000
	created.ScreenInsets = Enum.ScreenInsets.None

	shade = box("Shade", Color3.fromRGB(0, 8, 4), created)
	shade.Size = UDim2.fromScale(1, 1)
	for index = 1, 16 do
		local scrap = box("Scrap", green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.5, 0.85)), created)
		scrap.Size = UDim2.fromScale(random:NextNumber(0.02, 0.12), random:NextNumber(0.003, 0.014))
		-- Above and below the message, never behind it
		local y = if index % 2 == 0 then random:NextNumber(0.05, 0.36) else random:NextNumber(0.64, 0.95)
		scrap.Position = UDim2.fromScale(0, y)
		scraps[index] = { frame = scrap, x = random:NextNumber(0, 1.2), speed = random:NextNumber(-0.05, 0.05) }
	end
	for index, y in { 0.42, 0.58 } do
		local line = box("Line", green, created)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromScale(0.5, y)
		lines[index] = line
	end

	label = Instance.new("TextLabel")
	label.Name = "Message"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.86, 0.1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Code
	label.TextColor3 = Config.Look.Hot
	label.TextScaled = true -- fits phones as well as big monitors
	label.Text = Config.TargetMessage
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 56
	limit.Parent = label
	label.Parent = created
	return created
end

local function update(age: number)
	local shown = Ease.span(age, 0, FADE)
	shade.BackgroundTransparency = 1 - (1 - DIM) * shown
	for _, line in lines do
		line.Size = UDim2.new(0.8 * Ease.outCubic(shown), 0, 0, 2)
	end
	for _, scrap in scraps do
		scrap.frame.BackgroundTransparency = 1 - 0.7 * shown
		scrap.frame.Position = UDim2.fromScale((scrap.x + age * scrap.speed) % 1.2 - 0.1, scrap.frame.Position.Y.Scale)
	end

	-- Type the message, then keep adding the dots at the end one by one.
	-- Hidden letters still take up room, so the text never shifts.
	local text = Config.TargetMessage
	local length = #text
	local dots = string.match(text, "[%s%.]*$") or ""
	local words = length - #dots
	if age < TYPE_TIME or #dots == 0 then
		label.MaxVisibleGraphemes = math.floor(words * Ease.span(age, 0.1, TYPE_TIME))
	else
		local _, count = string.gsub(dots, "%.", "")
		local lit = math.floor((age - TYPE_TIME) / DOT_TIME) % (count + 1)
		label.MaxVisibleGraphemes = words + math.floor(#dots * lit / math.max(count, 1) + 0.5)
	end
end

function TargetScreen.show()
	if showing then
		return
	end
	showing = true
	local screen = gui or build()
	gui = screen
	update(0)
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local startedAt = os.clock()
	RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Last.Value, function()
		update(os.clock() - startedAt)
	end)
end

function TargetScreen.hide()
	if not showing then
		return
	end
	showing = false
	RunService:UnbindFromRenderStep(STEP_NAME)
	if gui then
		gui.Parent = nil
	end
end

return TargetScreen
