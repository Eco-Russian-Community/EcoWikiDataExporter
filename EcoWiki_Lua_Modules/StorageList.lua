-- Tables of the storages (page Storage): {{#invoke:StorageList|main|General}}, and the same with Stockpiles, Clothing, Food and Garbage
-- Data: the Parameters of WorldObjects.json, Items.json
local p = {}

local ListUtils = require('Module:ListUtils')

local WorldObjects = assert(mw.loadData('Module:WorldObjectData').WorldObjects, 'Error: WorldObjectData.WorldObjects')
local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')

-- What a storage holds, from the names that the game gives to its restrictions
local Holds = { FoodStorageRestriction = 'food', SiloRestriction = 'seeds, crops, fertilizer' }

-- Table where a storage is shown. Nothing for the vehicles, the flower pots and the traps, which have pages of their own
local function KindOf(Parameters)
	if not Parameters.StorageSlots or Parameters.VehicleType then return nil end
	local Has = {}
	for Restriction in Parameters.StorageRestrictions:gmatch('[^,]+') do Has[Restriction] = true end
	if Parameters.WasteRetention then return 'Garbage' end
	if Has.StockpileStackRestriction then return 'Stockpiles' end
	if Has.ClothItemRestriction then return 'Clothing' end
	if Has.FoodStorageRestriction or Has.SiloRestriction then return 'Food' end
	if Has.SeedRestriction or Has.PaintItemRestriction or Has.SalvageableItemRestriction or Has.WeightRestriction then return nil end
	return 'General'
end

-- "×2" is twice the usual stack size, "up to 10" is the most a slot can hold
local function StackCell(Parameters)
	if Parameters.StackMultiplier then return '×' .. Parameters.StackMultiplier end
	if Parameters.StackLimit then return 'up to ' .. Parameters.StackLimit end
	return 'normal'
end

-- Columns that only one table has: their titles, and what they show
local SpecialColumns = {
	Food = { Titles = { 'Holds', 'Food keeps', 'Power' }, Cells = function(Parameters)
		local Kept = {}
		for Restriction in Parameters.StorageRestrictions:gmatch('[^,]+') do table.insert(Kept, Holds[Restriction]) end
		return { table.concat(Kept, ', '), '×' .. Parameters.ShelfLifeMultiplier, Parameters.PowerConsumption and Parameters.PowerConsumption .. ' W' or '—' }
	end },
	Garbage = { Titles = { 'Pollution reduced' }, Cells = function(Parameters)
		return { math.floor((1 - Parameters.WasteRetention) * 100 + 0.5) .. '%' }
	end },
}

function p.main(frame)
	local Kind = frame.args[1]
	local Storages = {}
	for Name, Data in pairs(WorldObjects) do
		if KindOf(Data.Parameters) == Kind then table.insert(Storages, { Name = Name, Slots = tonumber(Data.Parameters.StorageSlots), Parameters = Data.Parameters }) end
	end
	assert(#Storages > 0, 'Error: no storage of the kind "' .. tostring(Kind) .. '"')
	table.sort(Storages, function(a, b)
		if a.Slots ~= b.Slots then return a.Slots < b.Slots end
		return a.Name < b.Name
	end)

	local Special = SpecialColumns[Kind]
	local WikiText = '<table class="table table-striped table-bordered sortable" style="width:auto"><tr class="table-dark"><th>Storage</th><th>Slots</th><th>Stack size</th>'
	if Special then WikiText = WikiText .. '<th>' .. table.concat(Special.Titles, '</th><th>') .. '</th>' end
	WikiText = WikiText .. '</tr>'
	for _, Storage in ipairs(Storages) do
		local Cells = { ListUtils.NameWithIcon(Storage.Name, Items[Storage.Name].ID), Storage.Slots, StackCell(Storage.Parameters) }
		if Special then for _, Cell in ipairs(Special.Cells(Storage.Parameters)) do table.insert(Cells, Cell) end end
		WikiText = WikiText .. '<tr><td>' .. table.concat(Cells, '</td><td>') .. '</td></tr>'
	end
	return WikiText .. '</table>'
end

return p
