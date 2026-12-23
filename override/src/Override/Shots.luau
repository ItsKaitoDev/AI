--!strict
-- The camera, as keyframes measured from the reference stills.
--
-- Each key is { time, X, Y, Z, yaw, pitch, FOV, roll }.
-- The hero stands at 0,0,0 facing -Z; +X is the hero's right; Y is height above
-- the floor. Yaw 0 looks the way the hero faces, 90 looks to the hero's left and
-- 180 looks back at the hero. Positive pitch looks up.
-- The camera glides smoothly through the keys, then cuts to the next shot.

local Config = require(script.Parent.Config)

export type Key = { number }
export type Shot = {
	name: string,
	start: number,
	flow: boolean?, -- true: already moving at the cut, instead of easing in and out
	keys: { Key },
}

local Shots = {}

-- Circles the camera past the targets, keeping the one being hit in frame.
local function takeoverKeys(targets: number): { Key }
	local keys = {}
	local first, last = Config.Beats.Takeover, Config.Beats.Charge
	for step = 0, 4 do
		local t = first + (last - first) * step / 4
		-- Half a step after a target is hit, it is the one in the middle of the frame.
		local hit = (t - first) / Config.TakeoverLength * targets - 0.5
		local angle = (hit - (targets - 1) / 2) * Config.Targets.SpacingDegrees
		local around = math.rad(angle - 13.6)
		table.insert(keys, { t, math.sin(around) * 17.5, 3, -math.cos(around) * 17.5, -33 - angle, -4, 50, 0 })
	end
	return keys
end

-- headY is the height of this avatar's head, so tall and short avatars both frame well.
function Shots.build(headY: number, heroWalk: number, targets: number): { Shot }
	local beats = Config.Beats
	local s = headY / 4.5
	local skull = Config.Skull.Center

	-- For shots framed on the hero: scale the camera's position with the avatar.
	local function scaled(keys: { Key }): { Key }
		for _, key in keys do
			key[2] *= s
			key[3] *= s
			key[4] *= s
		end
		return keys
	end
	local function towardSkull(t: number, y: number, z: number, fov: number): Key
		return { t, 0, y, z, 0, math.deg(math.atan2(skull.Y - y, z - skull.Z)), fov, 0 }
	end

	return {
		{
			name = "HACK",
			start = beats.Hack,
			keys = scaled({
				{ 0.0, 6.0, 4.9, 1.0, 80, -10, 50, 0 },
				{ 0.4, 5.5, 5.0, 0.7, 77, -12, 50, 0 },
				{ 1.1, 2.8, 5.5, 0.0, 62, -28, 50, 0 },
				{ 1.7, 0.4, 5.2, -1.3, 40, -18, 50, 0 },
				{ 2.3, -2.7, 3.5, -2.4, 25, -1, 50, 0 },
				{ 2.5, -2.9, 3.4, -2.9, 22, 0, 50, 0 },
			}),
		},
		{
			name = "DIVE",
			start = beats.Dive,
			flow = true,
			keys = {
				{ 2.5, 0.5, 14, -1.2, -4, -68, 60, 0 },
				{ 2.75, 0.6, 7, -1.2, -14, -28, 66, 0 },
				{ 2.9, 0.6, 4.8, -1.2, -16, -17, 70, 0 },
			},
		},
		{
			name = "TRACES",
			start = beats.Traces,
			flow = true,
			keys = {
				{ 2.9, 0.6, 4.8, -1.2, -16, -17, 70, 0 },
				{ 3.1, 0.6, 4.0, -1.8, -15.5, -14, 72, 0 },
				{ 3.8, -0.8, 1.75, -11, 4.3, -13.5, 80, 4.8 },
				{ 4.4, -2.5, 1.2, -16, 14, -3, 84, 2 },
			},
		},
		{
			name = "TAKEOVER",
			start = beats.Takeover,
			flow = true,
			keys = takeoverKeys(targets),
		},
		{
			name = "CHARGE",
			start = beats.Charge,
			keys = scaled({
				{ 5.2, 7.2, 1.4, -5.0, 124.5, 8, 45, 0 },
				{ 5.6, 6.8, 1.5, -4.7, 124, 8, 45, 0 },
			}),
		},
		{
			name = "PULL",
			start = beats.Pull,
			keys = scaled({
				{ 5.6, 6.8, 1.5, -4.7, 124, 8, 45, 0 },
				{ 5.8, 6.7, 1.6, -4.0, 116, 9, 46, 0 },
				{ 6.2, 7.4, 1.9, 1.2, 60, 12, 55, 0 },
				{ 6.6, 7.7, 2.0, 2.4, 54, 13, 56, 0 },
			}),
		},
		{
			name = "COLLAPSE",
			start = beats.Collapse,
			flow = true,
			keys = scaled({
				{ 6.6, 2.1, 4.7, 9.0, 0, 11, 60, 0 },
				{ 7.2, 1.7, 4.5, 8.0, 0, 13, 60, 0 },
				{ 7.6, -0.3, 4.2, 6.9, 0, 14.5, 60, 0 },
			}),
		},
		{
			name = "SKULL FORMS",
			start = beats.SkullForms,
			flow = true,
			keys = scaled({
				{ 7.6, -0.3, 4.2, 6.9, 0, 14.5, 60, 0 },
				{ 7.8, -1.0, 4.1, 6.4, 0, 15, 60, 0 },
				{ 8.4, -1.7, 4.1, 6.2, 0, 14.5, 60, 0 },
			}),
		},
		{
			name = "SKULL AWAKENS",
			start = beats.SkullAwakens,
			keys = {
				towardSkull(8.4, 4.5, -1.5, 62),
				towardSkull(9.4, 5, -3.2, 60),
				towardSkull(10.4, 6, -7, 57),
			},
		},
		{
			name = "SNAP",
			start = beats.Snap,
			keys = scaled({
				{ 10.4, 0.45, 4.2, -4.8, -173.5, -2.5, 45, 0 },
				{ 10.9, 0.4, 4.2, -4.3, -173.5, -2.5, 45, 0 },
			}),
		},
		{
			name = "EXPLOSION",
			start = beats.Explosion,
			flow = true,
			keys = scaled({
				{ 10.9, 2.5, 1.0, 8.2, 0, 24, 64, 0 },
				{ 11.1, 2.7, 1.0, 9.3, 0, 24, 70, 0 },
				{ 11.7, 2.9, 1.0, 10.6, 0, 23, 72, 0 },
			}),
		},
		{
			name = "ARMY",
			start = beats.Army,
			keys = {
				{ 11.7, -1.3, 3 * s, heroWalk - 10.6, -173, 0, 50, 0 },
				{ 13.7, -1.3, 3 * s, heroWalk - 9.2, -173, 0, 50, 0 },
			},
		},
		{
			name = "POSE",
			start = beats.Pose,
			keys = {
				{ 13.7, -2.6, 1, heroWalk - 11.4, -167, 8.6, 50, 0 },
				{ 14.1, -2.8, 1, heroWalk - 11.2, -166, 8.6, 50, 0 },
				{ 15.3, -3.9, 1.1, heroWalk - 10.5, -160, 8.6, 50, 0 },
			},
		},
		{
			name = "SHUTOFF",
			start = beats.Shutoff,
			keys = {
				{ 15.3, -5.6, 3.7 * s, heroWalk - 3.0, -115, 0, 50, 0 },
				{ 15.6, -5.4, 3.7 * s, heroWalk - 2.9, -115, 0, 50, 0 },
			},
		},
	}
end

function Shots.find(shots: { Shot }, t: number): Shot
	local current = shots[1]
	for _, shot in shots do
		if t >= shot.start then
			current = shot
		end
	end
	return current
end

-- Smooth curve through column `column` of the keys.
local function follow(shot: Shot, t: number, column: number): number
	local keys = shot.keys
	local last = #keys
	t = math.clamp(t, keys[1][1], keys[last][1])
	local i = 1
	while i < last - 1 and t > keys[i + 1][1] do
		i += 1
	end

	local function slope(index: number): number
		if (index == 1 or index == last) and not shot.flow then
			return 0
		end
		local a = keys[math.max(index - 1, 1)]
		local b = keys[math.min(index + 1, last)]
		return (b[column] - a[column]) / (b[1] - a[1])
	end

	local a, b = keys[i], keys[i + 1]
	local length = b[1] - a[1]
	local u = (t - a[1]) / length
	local u2, u3 = u * u, u * u * u
	return (2 * u3 - 3 * u2 + 1) * a[column]
		+ (u3 - 2 * u2 + u) * length * slope(i)
		+ (3 * u2 - 2 * u3) * b[column]
		+ (u3 - u2) * length * slope(i + 1)
end

function Shots.sample(shot: Shot, t: number): (CFrame, number)
	local position = Vector3.new(follow(shot, t, 2), follow(shot, t, 3), follow(shot, t, 4))
	local view = CFrame.new(position)
		* CFrame.Angles(0, math.rad(follow(shot, t, 5)), 0)
		* CFrame.Angles(math.rad(follow(shot, t, 6)), 0, 0)
		* CFrame.Angles(0, 0, math.rad(follow(shot, t, 8)))
	return view, follow(shot, t, 7)
end

-- Shake is worked out from the clock alone, so it looks the same at any frame rate.
function Shots.shake(t: number): CFrame
	local amount = 0
	for _, impact in Config.Impacts do
		local age = t - impact.Time
		if age >= 0 then
			amount += impact.Strength * math.exp(-age * impact.Fade)
		end
	end
	if amount < 0.005 then
		return CFrame.identity
	end
	local function noise(seed: number): number
		return math.noise(t * 14, seed) * amount
	end
	return CFrame.new(noise(1.5) * 0.5, noise(2.5) * 0.5, 0)
		* CFrame.Angles(noise(3.5) * 0.05, noise(4.5) * 0.05, noise(5.5) * 0.06)
end

return Shots
