-- Tables of the vehicles (page Vehicles): {{#invoke:VehicleList|main|Carts}}, and the same with Boats, Motor vehicles and Elevators
-- Data: the Parameters of WorldObjects.json, Items.json, Recipes.json, Fuels.json and Tags.json through FuelList
local p = {}

local ListUtils = require('Module:ListUtils')
local FuelList = require('Module:FuelList')

local WorldObjects = assert(mw.loadData('Module:WorldObjectData').WorldObjects, 'Error: WorldObjectData.WorldObjects')
local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')

local function KindOf(Parameters)
	if Parameters.VehicleType == 'Boat' then return 'Boats' end
	if Parameters.VehicleType == 'Elevator' then return 'Elevators' end
	if Parameters.VehicleType == 'Land' then return Parameters.FuelTags and 'Motor vehicles' or 'Carts' end
end

local function StorageCell(Parameters)
	if not Parameters.StorageSlots then return '—' end
	local Text = Parameters.StorageSlots .. ' slots'
	if Parameters.StorageMaxWeight then Text = Text .. '<br>' .. mw.getContentLanguage():formatNum(Parameters.StorageMaxWeight / 1000) .. ' kg' end
	return Text
end

-- "Burnable Fuel, 150 J/s", then how long the best fuel lasts
local function FuelCell(Parameters)
	if not Parameters.FuelTags then return '—' end
	local Best = FuelList.ByEnergy(Parameters.FuelTags)[1]
	return '[[' .. Parameters.FuelTags .. ' Tag|' .. Parameters.FuelTags .. ']]<br>' .. Parameters.FuelConsumption .. ' J/s<br><small>1 ' .. Best.Name .. ' ≈ ' .. FuelList.Duration(Best.Energy, Parameters.FuelConsumption) .. '</small>'
end

local function ModulesCell(Parameters)
	if not Parameters.VehicleModules then return '—' end
	return '[[' .. Parameters.VehicleModules:gsub(',', ']]<br>[[') .. ']]'
end

-- "2 Iron Wheel,1 Lubricant" and "Mechanics,2"
local function PartsCell(Parameters)
	if not Parameters.Parts then return '—' end
	local Lines = {}
	for Quantity, ItemName in Parameters.Parts:gmatch('(%d+) ([^,]+)') do table.insert(Lines, Quantity .. ' [[' .. ItemName .. ']]') end
	for Skill, Level in Parameters.PartsSkills:gmatch('([^;]+),(%d+)') do table.insert(Lines, '<small>replaced with [[' .. Skill .. ']] ' .. Level .. '</small>') end
	return table.concat(Lines, '<br>')
end

function p.main(frame)
	local Kind = frame.args[1]
	local Vehicles = {}
	for Name, Data in pairs(WorldObjects) do
		if KindOf(Data.Parameters) == Kind then table.insert(Vehicles, Name) end
	end
	assert(#Vehicles > 0, 'Error: no vehicle of the kind "' .. tostring(Kind) .. '"')
	table.sort(Vehicles)

	local WikiText = '<table class="table table-striped table-bordered sortable"><tr class="table-dark"><th>Vehicle</th><th>Speed</th><th>Seats</th><th>Storage</th>'
		.. '<th>Fuel</th><th>Modules</th><th>Wear parts</th><th>Made at</th></tr>'
	for _, Name in ipairs(Vehicles) do
		local Parameters = WorldObjects[Name].Parameters
		local Cells = { ListUtils.NameWithIcon(Name, Items[Name].ID), Parameters.VehicleSpeed or '—', Parameters.MountSeats or '—', StorageCell(Parameters),
			FuelCell(Parameters), ModulesCell(Parameters), PartsCell(Parameters), ListUtils.MadeAt(Name) }
		WikiText = WikiText .. '<tr><td>' .. table.concat(Cells, '</td><td>') .. '</td></tr>'
	end
	return WikiText .. '</table>'
end

return p
