--!strict
-- CHARGE and PULL: glowing hands, then crackling tendrils that arc from the
-- hero's hand to the targets, each trailing a line down to the floor.

local Bolt = require(script.Parent.Parent.Bolt)
local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Glow = require(script.Parent.Parent.Glow)
local Make = require(script.Parent.Parent.Make)
local Rigs = require(script.Parent.Rigs)
local Stage = require(script.Parent.Parent.Stage)

local Tendrils = {}

local beats = Config.Beats
local vfx = Config.VFX.Tendrils
-- Different heights and side swings, so they fan out and never look copied
local RISE = { 4.6, 1.4, 3, 6, 2 }
local BOW = { -4, 2, 0, -1.5, 4.5 }

type Tendril = { core: any, crackle: any, halo: any?, leash: any }

local folder: Folder? = nil
local tendrils: { Tendril } = {}
local palms: { any } = {}
local lamp: Part
local lampLight: PointLight
local handGlows: { any } = {}
local footGlow: any
local footSpot: any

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
			core = Bolt.new(created, segments, vfx.CoreWidth, look.Hot, 0),
			crackle = Bolt.new(created, segments, 0.04, look.Green, 0.15, not low),
			halo = if low then nil else Bolt.new(created, segments, vfx.GlowWidth, look.Green, 0.72),
			leash = Bolt.new(created, 3, 0.09, look.Green, 0.1),
		}
	end
	handGlows = { Glow.point(created, true, not low), Glow.point(created, true, not low) }
	footGlow = Glow.floor(created, false, not low)
	footSpot = Glow.point(created, true, not low)
	palms = { Flare.new(created), Flare.new(created) }
	lamp = Make.part("PalmLight", Vector3.new(0.05, 0.05, 0.05), look.Green)
	lamp.Transparency = 1
	local glow = Instance.new("PointLight")
	glow.Color = look.KeyLight
	glow.Brightness = 3
	glow.Range = 9
	glow.Shadows = false
	glow.Parent = lamp
	lampLight = glow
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
	for _, item in { palms[1], palms[2], handGlows[1], handGlows[2], footGlow, footSpot } do
		item:hide()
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

	local origin = Stage.origin()
	-- Hands: build up through CHARGE, flash on the throw, then settle
	local right, left = Stage.hands(ctx.hero)
	local charge = Ease.inOut(Ease.span(t, beats.Charge, beats.Pull))
	local throw = Ease.pulse(t - beats.Pull + 0.03, 0.06, 0.45)
	local fade = (1 - Ease.span(t, beats.Collapse, gone)) ^ 2
	local flicker = 1 - vfx.Flicker * (0.5 + math.noise(t * 11, 4.2))
	local size = (if t < beats.Pull then charge else 0.5 + throw) * fade * flicker
	local other = if t < beats.Pull then size else throw * 0.5
	palms[1]:set(right, 5 * size, 0.45 * size)
	palms[2]:set(left, 4 * other, 0.35 * other)
	handGlows[1]:set(right, vfx.HandGlow * (0.5 + 0.5 * size), size)
	handGlows[2]:set(left, vfx.HandGlow * 0.8 * (0.5 + 0.5 * other), other)
	lampLight.Brightness = 1 + 2.2 * size

	-- Power pools under the hero's feet and runs out along the lines.
	local pool = math.min(0.35 + 0.65 * charge, 1) * Ease.span(t, beats.Charge, beats.Charge + 0.12) * fade
	footGlow:set(origin * Vector3.new(0, 0.15, -0.8), vfx.FootGlow * (0.8 + 0.2 * charge + 0.25 * throw), pool * 0.9)
	footSpot:set(origin * Vector3.new(0, 0.35, -2.2), 4.5 * (1 + throw * 0.5), pool * flicker)
	lamp.CFrame = CFrame.new(right)

	local hand = right - Config.SetOrigin
	for index, tendril in tendrils do
		local rig = ctx.rigs[index]
		local feet = rig and Rigs.position(index, t)
		if feet then
			local chest = feet.Position + Vector3.new(0, 3.2 * rig.scale, 0)
			local leave = beats.Pull + 0.03 + index * 0.02
			local reach = Ease.outCubic(Ease.span(t, leave, leave + 0.3))
			-- Each one flickers on its own, and is thickest as it leaps out.
			local own = 1 - vfx.Flicker * (0.5 + math.noise(t * 9, index * 5.7))
			local power = own * fade * (1 + 0.7 * throw)
			local shape: any = {
				from = hand,
				to = chest,
				rise = RISE[(index - 1) % #RISE + 1],
				reach = reach,
				bow = BOW[(index - 1) % #BOW + 1],
				jitter = vfx.Crackle,
				flow = vfx.Waves,
				seed = index,
				thickness = power,
			}
			tendril.core:draw(shape, t)
			if tendril.halo then
				tendril.halo:draw(shape, t)
			end
			-- The crackle clings to the same path, a little looser and covered in spikes.
			shape.jitter = vfx.Crackle * 2.2
			shape.spike = vfx.Spikes
			tendril.crackle:draw(shape, t)

			local home = Stage.home(index).Position
			tendril.leash:draw({
				from = home,
				to = feet.Position + Vector3.new(0, 0.6, 0),
				rise = 0,
				reach = Ease.span(feet.Position.Y, 0.1, 0.8),
				jitter = 0.08,
				seed = index + 40,
				thickness = own * fade,
			}, t)
		end
	end
end

function Tendrils.close()
	hideAll()
end

return Tendrils
