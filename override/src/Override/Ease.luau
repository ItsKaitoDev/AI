--!strict
local Ease = {}

-- 0 before `from`, 1 after `to`, straight line in between.
function Ease.span(t: number, from: number, to: number): number
	return math.clamp((t - from) / (to - from), 0, 1)
end

function Ease.mix(a: any, b: any, u: number): any
	return a + (b - a) * u
end

function Ease.inOut(u: number): number
	return u * u * (3 - 2 * u)
end

function Ease.inQuad(u: number): number
	return u * u
end

function Ease.outCubic(u: number): number
	return 1 - (1 - u) ^ 3
end

-- Quick rise over `attack` seconds, then a slow fade over `fade` seconds
function Ease.pulse(age: number, attack: number, fade: number): number
	if age <= 0 or age >= attack + fade then
		return 0
	elseif age < attack then
		return Ease.outCubic(age / attack)
	end
	return (1 - (age - attack) / fade) ^ 2
end

return Ease
