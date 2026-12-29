-- Table of the fuels (page Power): {{#invoke:FuelList|main}}
-- The functions ByEnergy and Duration are also used by LightList and VehicleList
-- Data: Fuels.json, Items.json, Tags.json
local p = {}

local ListUtils = require('Module:ListUtils')

local Fuels = assert(mw.loadData('Module:FuelData').fuels, 'Error: FuelData.fuels')
local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')
local Tags = assert(mw.loadData('Module:TagData').tags, 'Error: TagData.tags')

-- Kinds of fuel: an object burns the items that have one of these tags
local FuelTags = { 'Burnable Fuel', 'Liquid Fuel', 'Fat', 'Torch' }

-- 80000 is shown as 80,000
local function Number(Value)
	return mw.getContentLanguage():formatNum(tonumber(Value))
end

-- Fuels that have a tag, the ones with the most energy first: { { Name = 'Peat', Energy = 80000 }, ... }. The energy is in joules
function p.ByEnergy(TagName)
	local Tag = assert(Tags[TagName], 'Error: the tag "' .. tostring(TagName) .. '" is missing in TagData')
	local List = {}
	for _, ItemName in ipairs(ListUtils.FromJson(Tag.Items)) do
		if Fuels[ItemName] and not Items[ItemName].Hidden then table.insert(List, { Name = ItemName, Energy = tonumber(Fuels[ItemName].Power) }) end
	end
	table.sort(List, function(a, b)
		if a.Energy ~= b.Energy then return a.Energy > b.Energy end
		return a.Name < b.Name
	end)
	return List
end

-- Time that an energy (in joules) lasts at this consumption (in watts): "33 min", "5 h 33 min", "4.6 days"
function p.Duration(Energy, Watts)
	local Minutes = math.floor(Energy / Watts / 60 + 0.5)
	if Minutes < 60 then return Minutes .. ' min' end
	if Minutes < 48 * 60 then return math.floor(Minutes / 60) .. ' h ' .. Minutes % 60 .. ' min' end
	return math.floor(Minutes / 60 / 24 * 10 + 0.5) / 10 .. ' days'
end

-- The fuels that have the same energy, weight and stack size share a row
function p.main()
	local Rows, RowOf = {}, {}
	for _, TagName in ipairs(FuelTags) do
		for _, Fuel in ipairs(p.ByEnergy(TagName)) do
			local Item = Items[Fuel.Name]
			local Key = table.concat({ TagName, Fuel.Energy, Item.Weight, Item.MaxStackSize }, '|')
			if not RowOf[Key] then
				RowOf[Key] = { Tag = TagName, Energy = Fuel.Energy, Weight = Item.Weight, Stack = Item.MaxStackSize, Names = {} }
				table.insert(Rows, RowOf[Key])
			end
			table.insert(RowOf[Key].Names, '[[' .. Fuel.Name .. ']]')
		end
	end

	local WikiText = '<table class="table table-striped table-bordered sortable"><tr class="table-dark"><th>Fuel</th><th>Type</th><th>Energy (J)</th><th>Weight (kg)</th><th>Stack size</th><th>Energy of a stack (J)</th></tr>'
	for _, Row in ipairs(Rows) do
		local Cells = { table.concat(Row.Names, ', '), '[[' .. Row.Tag .. ' Tag|' .. Row.Tag .. ']]', Number(Row.Energy), Row.Weight / 1000, Row.Stack, Number(Row.Energy * Row.Stack) }
		WikiText = WikiText .. '<tr><td>' .. table.concat(Cells, '</td><td>') .. '</td></tr>'
	end
	return WikiText .. '</table>'
end

return p
