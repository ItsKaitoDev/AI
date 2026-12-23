--!strict
-- The moment of every key press in HACK, shared by the hands and the click sounds.

local Config = require(script.Parent.Config)

local typing = Config.Typing
local times: { number } = {}
for at = 0.05, typing.FirstAt - 0.1, 0.11 do
	table.insert(times, at) -- fingers already busy before the first word shows
end
for index = 1, #typing.First do
	table.insert(times, typing.FirstAt + (index - 1) * typing.FirstStep)
end
for index = 1, #typing.Second do
	table.insert(times, typing.SecondAt + (index - 1) * typing.SecondStep)
end
table.insert(times, typing.EnterAt)

return times
