-- Tables of the lights (page Housing): {{#invoke:LightList|main|Lighting}} for the indoor lights, {{#invoke:LightList|main|Outdoor}} for the outdoor ones
-- Data: the Parameters of WorldObjects.json, Items.json, Fuels.json and Tags.json through FuelList
local p = {}

local Utils = require('Module:Utils')
local ListUtils = require('Module:ListUtils')
local FuelList = require('Module:FuelList')
local Lang = Utils.WikiLang

local WorldObjects = assert(mw.loadData('Module:WorldObjectData').WorldObjects, 'Error: WorldObjectData.WorldObjects')
local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')

local FuelsShown = 3 -- a brazier burns more than 20 fuels: only the ones with the most energy are shown

-- Cells "Runs on", "One item lasts", "Fuel capacity" and "Full light lasts", with one line for each fuel
local function FuelCells(Parameters)
	local Watts = tonumber(Parameters.FuelConsumption)
	local Names, OneItem, Capacity, Full = {}, {}, {}, {}
	local Fuels = FuelList.ByEnergy(Parameters.FuelTags)
	for Position, Fuel in ipairs(Fuels) do
		if Position > FuelsShown then
			table.insert(Names, '[[' .. Parameters.FuelTags .. ' Tag|other fuels]]')
			break
		end
		local MaxItems = Parameters.FuelSlots * Items[Fuel.Name].MaxStackSize
		table.insert(Names, '[[' .. Fuel.Name .. ']]')
		table.insert(OneItem, FuelList.Duration(Fuel.Energy, Watts))
		table.insert(Capacity, MaxItems)
		table.insert(Full, FuelList.Duration(Fuel.Energy * MaxItems, Watts))
	end
	return { table.concat(Names, '<br>'), Watts .. ' W', table.concat(OneItem, '<br>'), table.concat(Capacity, '<br>'), table.concat(Full, '<br>') }
end

local function PowerCells(Parameters)
	if Parameters.FuelTags then return FuelCells(Parameters) end
	-- "Electric Power" has its own part in the page Power
	if Parameters.PowerType then return { '[[Power#' .. Parameters.PowerType .. '|' .. Parameters.PowerType .. ']]', Parameters.PowerConsumption .. ' W', '—', '—', '—' } end
	return { '—', '—', '—', '—', '—' }
end

function p.main(frame)
	local Category = frame.args[1]
	local Lights = {}
	for Name, Data in pairs(WorldObjects) do
		if Data.Parameters.RoomCategory == Category and Data.Parameters.TypeForRoomLimit == 'Lights' then
			table.insert(Lights, { Name = Name, Points = tonumber(Data.Parameters.HomeBaseValue), Parameters = Data.Parameters })
		end
	end
	assert(#Lights > 0, 'Error: no light in the room category "' .. tostring(Category) .. '"')
	table.sort(Lights, function(a, b)
		if a.Points ~= b.Points then return a.Points > b.Points end
		return a.Name < b.Name
	end)

	-- nowrap: each duration stays on the line of its fuel
	local WikiText = '<table class="table table-striped table-bordered sortable" style="white-space:nowrap"><tr class="table-dark"><th>Light</th><th>Housing points</th><th>Diminishing return</th>'
		.. '<th>Runs on</th><th>Consumption</th><th>One item lasts</th><th>Fuel capacity</th><th>Full light lasts</th></tr>'
	for _, Light in ipairs(Lights) do
		local Item = Items[Light.Name]
		local Cells = { ListUtils.NameWithIcon(Item.Name[Lang], Item.ID), Light.Points, Light.Parameters.DiminishingReturnMultiplier }
		for _, Cell in ipairs(PowerCells(Light.Parameters)) do table.insert(Cells, Cell) end
		WikiText = WikiText .. '<tr><td>' .. table.concat(Cells, '</td><td>') .. '</td></tr>'
	end
	return WikiText .. '</table>'
end

return p
