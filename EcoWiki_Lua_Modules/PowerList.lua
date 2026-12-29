-- Tables of the objects that need power (page Power): {{#invoke:PowerList|main|Mechanical Power}} and {{#invoke:PowerList|main|Electric Power}}
-- Objects that burn fuel, by type of fuel: {{#invoke:PowerList|FuelUsers}}
-- Data: the Parameters of WorldObjects.json, Items.json
local p = {}

local ListUtils = require('Module:ListUtils')

local WorldObjects = assert(mw.loadData('Module:WorldObjectData').WorldObjects, 'Error: WorldObjectData.WorldObjects')
local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')

-- Objects in groups. KeyOf gives the group of an object from its Parameters, or nil to leave it out
local function Groups(KeyOf)
	local Names = {}
	for _, Name in ipairs(ListUtils.SortedKeys(WorldObjects)) do
		local Key = KeyOf(WorldObjects[Name].Parameters)
		if Key and not Items[Name].Hidden then
			Names[Key] = Names[Key] or {}
			table.insert(Names[Key], '[[' .. Name .. ']]')
		end
	end
	return Names
end

-- One row for each group. Label gives the text of its first cell
local function GroupTable(FirstTitle, SecondTitle, Names, Label)
	local WikiText = '<table class="table table-striped table-bordered"><tr class="table-dark"><th>' .. FirstTitle .. '</th><th>' .. SecondTitle .. '</th></tr>'
	for _, Key in ipairs(ListUtils.SortedKeys(Names)) do
		WikiText = WikiText .. '<tr><td style="white-space:nowrap">' .. Label(Key) .. '</td><td>' .. table.concat(Names[Key], ', ') .. '</td></tr>'
	end
	return WikiText .. '</table>'
end

function p.main(frame)
	local PowerType = frame.args[1]
	local Names = Groups(function(Parameters)
		if Parameters.PowerType == PowerType and Parameters.PowerConsumption then return tonumber(Parameters.PowerConsumption) end
	end)
	assert(next(Names), 'Error: no object uses the power "' .. tostring(PowerType) .. '"')
	return GroupTable('Power needed', 'Objects', Names, function(Watts) return mw.getContentLanguage():formatNum(Watts) .. ' W' end)
end

function p.FuelUsers()
	local Names = Groups(function(Parameters) return Parameters.FuelTags end)
	return GroupTable('Type of fuel', 'Used by', Names, function(TagName) return '[[' .. TagName .. ' Tag|' .. TagName .. ']]' end)
end

return p
