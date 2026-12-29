-- Tables of the upgrade modules (page Modules): {{#invoke:UpgradeModuleList|main}} for the ones of the specialties, {{#invoke:UpgradeModuleList|General}} for the others
-- Data: UpgradeModules.json, the PluginModules of WorldObjects.json, Items.json, Recipes.json
local p = {}

local ListUtils = require('Module:ListUtils')

local Modules = assert(mw.loadData('Module:UpgradeModuleData').modules, 'Error: UpgradeModuleData.modules')
local WorldObjects = assert(mw.loadData('Module:WorldObjectData').WorldObjects, 'Error: WorldObjectData.WorldObjects')
local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')

-- Crafting tables where each module fits: { ['Baking Upgrade'] = { '[[Bakery Oven]]' }, ... }. The old modules that no table accepts are not in it
local function TablesOfModules()
	local Tables = {}
	for _, TableName in ipairs(ListUtils.SortedKeys(WorldObjects)) do
		for ModuleName in (WorldObjects[TableName].Parameters.PluginModules or ''):gmatch('[^,]+') do
			Tables[ModuleName] = Tables[ModuleName] or {}
			table.insert(Tables[ModuleName], '[[' .. TableName .. ']]')
		end
	end
	assert(next(Tables), 'Error: no PluginModules in WorldObjectData')
	return Tables
end

-- "Ingredients −10%, Labor −5%, Crafting time ×0.75", one per line
local function EffectCell(Changes)
	local Lines = {}
	local function Less(Share) return '−' .. math.floor(-Share * 100 + 0.5) .. '%' end
	if Changes.ResourceCost then table.insert(Lines, 'Ingredients ' .. Less(Changes.ResourceCost)) end
	if Changes.LaborCost then table.insert(Lines, 'Labor ' .. Less(Changes.LaborCost)) end
	if Changes.CraftTime then table.insert(Lines, 'Crafting time ×' .. Changes.CraftTime) end
	return table.concat(Lines, '<br>')
end

function p.main()
	local Tables = TablesOfModules()
	local WikiText = '<table class="table table-striped table-bordered sortable"><tr class="table-dark"><th>Module</th><th>Improves the recipes of</th><th>Made at</th><th>Effect</th><th>Fits in</th></tr>'
	for _, Name in ipairs(ListUtils.SortedKeys(Modules)) do
		local Module = Modules[Name]
		if Module.Skill ~= '' and Tables[Name] then
			local Cells = { ListUtils.NameWithIcon(Name, Items[Name].ID), '[[' .. Module.Skill .. ']]', ListUtils.MadeAt(Name), EffectCell(Module.Changes), table.concat(Tables[Name], ', ') }
			WikiText = WikiText .. '<tr><td>' .. table.concat(Cells, '</td><td>') .. '</td></tr>'
		end
	end
	return WikiText .. '</table>'
end

function p.General()
	local Tables = TablesOfModules()
	local Names = {}
	for Name, Module in pairs(Modules) do
		if Module.Skill == '' and Tables[Name] then table.insert(Names, Name) end
	end
	-- the slowest first: Basic, Advanced, Modern
	table.sort(Names, function(a, b) return tonumber(Modules[a].Changes.CraftTime) > tonumber(Modules[b].Changes.CraftTime) end)

	local WikiText = '<table class="table table-striped table-bordered" style="width:auto"><tr class="table-dark"><th>Module</th><th>Made at</th><th>Effect</th><th>Room tier needed</th></tr>'
	for _, Name in ipairs(Names) do
		local Cells = { ListUtils.NameWithIcon(Name, Items[Name].ID), ListUtils.MadeAt(Name), EffectCell(Modules[Name].Changes), '+' .. Modules[Name].RoomTierIncrease }
		WikiText = WikiText .. '<tr><td>' .. table.concat(Cells, '</td><td>') .. '</td></tr>'
	end
	return WikiText .. '</table>'
end

return p
