--!strict
-- Your avatar's copy. For now it only walks; pass 5 adds the animations.

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Stage = require(script.Parent.Parent.Stage)

local Hero = {}

function Hero.open(_ctx: any) end

function Hero.update(ctx: any, t: number)
	local walk = ctx.heroWalk * Ease.span(t, Config.Beats.Army, Config.Beats.Pose)
	Stage.place(ctx.hero, CFrame.new(0, 0, walk))
end

function Hero.close() end

return Hero
