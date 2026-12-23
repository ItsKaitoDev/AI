--!strict
-- CHARGE and PULL: glowing hands, then crackling tendrils that arc from the
-- hero's hand to the targets, each trailing a line down to the floor.

local Bolt = require(script.Parent.Parent.Bolt)
local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Make = require(script.Parent.Parent.Make)
local Rigs = require(script.Parent.Rigs)
local Stage = require(script.Parent.Parent.Stage)

local Tendrils = {}

local beats = Config.Beats
local RISE = { 3, 1.8, 2.6, 4, 2.4 } -- different arc heights, so they fan out

type Tendril = { core: any, crackle: any, halo: any?, leash: any }

local folder: Folder? = nil
local tendrils: { Tendril } = {}
local palms: { any } = {}
local lamp: Part

function Tendrils.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Tendrils"
	folder = created
	local look = Config.Look
	local segments = if low then 8 else 14
	for index = 1, Config.Targets.Most do
		tendrils[index] = {
			core = Bolt.new(created, segments, 0.12, look.Hot, 0),
			crackle = Bolt.new(created, segments, 0.045, look.Green, 0),
			halo = if low then nil else Bolt.new(created, segments, 0.42, look.Green, 0.82),
			leash = Bolt.new(created, 3, 0.09, look.Green, 0.1),
		}
	end
	palms = { Flare.new(created), Flare.new(created) }
	lamp = Make.part("PalmLight", Vector3.new(0.05, 0.05, 0.05), look.Green)
	lamp.Transparency = 1
	local glow = Instance.new("PointLight")
	glow.Color = look.KeyLight
	glow.Brightness = 3
	glow.Range = 9
	glow.Shadows = false
	glow.Parent = lamp
	lamp.Parent = created
end

function Tendrils.open(ctx: any)
	Tendrils.prepare(ctx.low);
	(folder :: Folder).Parent = ctx.folder
end

local function hideAll()
	for _, tendril in tendrils do
		tendril.core:hide()
		tendril.crackle:hide()
		tendril.leash:hide()
		if tendril.halo then
			tendril.halo:hide()
		end
	end
	for _, palm in palms do
		palm:hide()
	end
end

function Tendrils.update(ctx: any, t: number)
	local gone = beats.Collapse + 0.3
	local active = t >= beats.Charge and t < gone
	Stage.show(folder :: Folder, active)
	if not active then
		hideAll()
		return
	end

	-- Hands: build up through CHARGE, flash on the throw, then settle
	local right, left = Stage.hands(ctx.hero)
	local charge = Ease.span(t, beats.Charge, beats.Pull)
	local throw = 1 - Ease.span(t, beats.Pull, beats.Pull + 0.35)
	local fade = 1 - Ease.span(t, beats.Collapse, gone)
	local size = (if t < beats.Pull then charge else 0.6 + throw) * fade
	palms[1]:set(right, 3.4 * size, 1.5 * size)
	palms[2]:set(left, if t < beats.Pull then 3 * size else 0, 1.3 * size)
	lamp.CFrame = CFrame.new(right)

	local hand = right - Config.SetOrigin
	for index, tendril in tendrils do
		local rig = ctx.rigs[index]
		local feet = rig and Rigs.position(index, t)
		if feet then
			local chest = feet.Position + Vector3.new(0, 3.2 * rig.scale, 0)
			local leave = beats.Pull + 0.03 + index * 0.02
			local reach = Ease.outCubic(Ease.span(t, leave, leave + 0.3))
			local shape = {
				from = hand,
				to = chest,
				rise = RISE[(index - 1) % #RISE + 1],
				reach = reach,
				jitter = 0.45,
				seed = index,
				thickness = fade,
			}
			tendril.core:draw(shape, t)
			if tendril.halo then
				tendril.halo:draw(shape, t)
			end
			shape.jitter = 1.5
			shape.seed = index + 20
			tendril.crackle:draw(shape, t)

			local home = Stage.home(index).Position
			tendril.leash:draw({
				from = home,
				to = feet.Position + Vector3.new(0, 0.6, 0),
				rise = 0,
				reach = if feet.Position.Y > 0.2 then 1 else 0,
				jitter = 0.08,
				seed = index + 40,
				thickness = fade,
			}, t)
		end
	end
end

function Tendrils.close()
	hideAll()
end

return Tendrils
