--!strict
-- STAND-INS. Gray blocks that show where and when things happen.
-- Later passes replace these one at a time with the real effects.
-- Everything is worked out from the clock, so any moment can be jumped to.

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local Blocking = {}

local beats = Config.Beats

local props: { [string]: any }? = nil

local function block(name: string, size: Vector3, shade: number): Part
	return Make.part(name, size, Color3.fromRGB(shade, shade, shade))
end

local function build(): { [string]: any }
	local built: { [string]: any } = {
		skull = block("Skull", Vector3.new(22, 30, 10), 200),
		leftEye = block("LeftEye", Vector3.new(5, 5, 1), 30),
		rightEye = block("RightEye", Vector3.new(5, 5, 1), 30),
		blast = block("Blast", Vector3.one, 235),
	}
	built.blast.Shape = Enum.PartType.Ball
	built.blast.Transparency = 0.35
	return built
end

function Blocking.open(_ctx: any)
	props = props or build()
end

function Blocking.update(ctx: any, t: number)
	local p = props
	if not p then
		return
	end
	local origin = Stage.origin()

	-- Skull: grows downward from its top, then swells just before the cut
	local skullShown = t >= beats.SkullForms and t < beats.Explosion
	Stage.show(p.skull, skullShown)
	if skullShown then
		local swell = 1 + 0.12 * Ease.inOut(Ease.span(t, beats.SkullSwell, beats.Snap))
		local height = Config.Skull.Height * swell
		local formed = math.max(Ease.span(t, beats.SkullForms, beats.SkullAwakens - 0.05), 0.02)
		local top = Config.Skull.Center.Y + height / 2
		p.skull.Size = Vector3.new(22 * swell, height * formed, 10 * swell)
		p.skull.CFrame = origin * CFrame.new(Config.Skull.Center.X, top - height * formed / 2, Config.Skull.Center.Z)
		for side, eye in { [-1] = p.leftEye, [1] = p.rightEye } do
			eye.CFrame = origin * CFrame.new(Config.Skull.Center + Vector3.new(side * 5 * swell, 2, 5 * swell + 0.2))
		end
	end
	local eyesOpen = skullShown and t >= beats.SkullAwakens
	Stage.show(p.leftEye, eyesOpen)
	Stage.show(p.rightEye, eyesOpen)

	-- Explosion
	local exploding = t >= beats.Explosion and t < beats.Army
	Stage.show(p.blast, exploding)
	if exploding then
		local size = 10 + 58 * Ease.outCubic(Ease.span(t, beats.Explosion, beats.Explosion + 0.4))
		p.blast.Size = Vector3.one * size
		p.blast.CFrame = origin * CFrame.new(Config.Skull.Center)
	end

	-- Hero walks toward the camera during ARMY
	local walk = ctx.heroWalk * Ease.span(t, beats.Army, beats.Pose)
	Stage.place(ctx.hero, CFrame.new(0, 0, walk))
end

function Blocking.close() end

return Blocking
