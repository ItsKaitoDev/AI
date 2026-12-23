--!strict
-- Measures how smoothly the scene ran and prints it in the Output window.

local Config = require(script.Parent.Config)

local FrameRate = {}
FrameRate.__index = FrameRate

local WINDOW = 0.5 -- seconds averaged for "slowest"

function FrameRate.new()
	return setmetatable({ first = nil, windowStart = 0, frames = 0, total = 0, last = 0, slowest = math.huge, slowestAt = 0 }, FrameRate)
end

function FrameRate.frame(self: any, now: number, t: number)
	if not self.first then
		self.first, self.windowStart = now, now
		return
	end
	self.last = now
	self.total += 1
	self.frames += 1
	local length = now - self.windowStart
	if length >= WINDOW then
		local rate = self.frames / length
		if rate < self.slowest then
			self.slowest, self.slowestAt = rate, t
		end
		self.windowStart, self.frames = now, 0
	end
end

function FrameRate.report(self: any, low: boolean)
	if not Config.Debug.ShowReadout or self.total < 30 then
		return
	end
	print(
		string.format(
			"[Override] %s quality: average %d FPS, slowest %d FPS near %.1f seconds",
			if low then "Low" else "High",
			math.round(self.total / (self.last - self.first)),
			math.round(self.slowest),
			self.slowestAt
		)
	)
end

return FrameRate
