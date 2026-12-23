--!strict
-- Remembers the original value of every property the scene changes.
-- If the game itself changes one mid-scene (a day/night script, for example),
-- the game's newer value is what gets restored.

type Record = { instance: any, property: string, original: any, applied: any }

local Snapshot = {}
Snapshot.__index = Snapshot

function Snapshot.new()
	return setmetatable({
		order = {} :: { Record },
		lookup = {} :: { [any]: { [string]: Record } },
	}, Snapshot)
end

local function apply(record: Record, value: any)
	record.instance[record.property] = value
	-- Read it back: Roblox may round what we wrote.
	record.applied = record.instance[record.property]
end

function Snapshot.set(self: any, instance: any, property: string, value: any)
	local properties = self.lookup[instance]
	if not properties then
		properties = {}
		self.lookup[instance] = properties
	end

	local record: Record = properties[property]
	local current = instance[property]
	if not record then
		record = { instance = instance, property = property, original = current, applied = current }
		properties[property] = record
		table.insert(self.order, record)
	elseif current ~= record.applied then
		record.original = current
	end
	apply(record, value)
end

-- Call every frame: re-applies anything the game changed underneath us.
function Snapshot.hold(self: any)
	for _, record in self.order do
		local current = record.instance[record.property]
		if current ~= record.applied then
			local wanted = record.applied
			record.original = current
			apply(record, wanted)
		end
	end
end

function Snapshot.restore(self: any)
	for index = #self.order, 1, -1 do
		local record = self.order[index]
		pcall(function()
			if record.instance[record.property] == record.applied then
				record.instance[record.property] = record.original
			end
		end)
	end
	table.clear(self.order)
	table.clear(self.lookup)
end

return Snapshot
