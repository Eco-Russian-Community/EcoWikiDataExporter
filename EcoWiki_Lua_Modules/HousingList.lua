-- Table of the furniture of a room category (page Housing): {{#invoke:HousingList|main|Bedroom}}
-- One type of object can be left out, when it has a table of its own: {{#invoke:HousingList|main|Outdoor|Lights}}
-- Data: the Parameters of WorldObjects.json, Items.json
local p = {}

local Utils = require('Module:Utils')
local IconUtils = require('Module:IconUtils')
local Lang = Utils.WikiLang

-- Objects grouped by type (the type that has the best object first), then by points
function p.main(frame)
	local Category, TypeLeftOut = frame.args[1], frame.args[2]
	local WorldObjects = mw.loadData('Module:WorldObjectData').WorldObjects
	local Items = mw.loadData('Module:ItemData').items
	local Rows, TypeBest = {}, {}
	for Name, Data in pairs(WorldObjects) do
		local P = Data.Parameters
		if P and P.RoomCategory == Category and (P.TypeForRoomLimit or '') ~= TypeLeftOut then
			local Value = tonumber(P.HomeBaseValue) or 0
			local Type = P.TypeForRoomLimit or ''
			table.insert(Rows, { Name = Name, Value = Value, Type = Type, Dim = P.DiminishingReturnMultiplier or '' })
			if TypeBest[Type] == nil or Value > TypeBest[Type] then TypeBest[Type] = Value end
		end
	end
	assert(#Rows > 0, 'Error: no object in the room category "' .. tostring(Category) .. '"')
	table.sort(Rows, function(a, b)
		if a.Type ~= b.Type then
			if TypeBest[a.Type] ~= TypeBest[b.Type] then return TypeBest[a.Type] > TypeBest[b.Type] end
			return a.Type < b.Type
		end
		if a.Value ~= b.Value then return a.Value > b.Value end
		return a.Name < b.Name
	end)
	local Out = { '<table class="table table-striped table-bordered sortable"><tr class="table-dark"><th>' .. Utils.Translate("Object") .. '</th><th>' .. Utils.Translate("Type") .. '</th><th>' .. Utils.Translate("Housing points") .. '</th><th>' .. Utils.Translate("Diminishing return") .. '</th></tr>' }
	for _, Row in ipairs(Rows) do
		local Item = Items[Row.Name]
		local Cell = '[[' .. Row.Name .. ']]'
		if Item then Cell = IconUtils.main{ name = Item.Name[Lang], id = Item.ID, size = 32, style = 2, link = Item.Name[Lang] } end
		table.insert(Out, '<tr><td>' .. Cell .. '</td><td>' .. Row.Type .. '</td><td>' .. Row.Value .. '</td><td>' .. Row.Dim .. '</td></tr>')
	end
	table.insert(Out, '</table>')
	return table.concat(Out)
end

return p