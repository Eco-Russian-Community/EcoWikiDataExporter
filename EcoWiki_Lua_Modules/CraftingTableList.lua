-- Crafting tables, one tab for each tier of the room they need (page Crafting): {{#invoke:CraftingTableList|main}}
-- Data: Tags.json, Items.json, and the Parameters of WorldObjects.json
local p = {}

local Utils = require('Module:Utils')
local ListUtils = require('Module:ListUtils')
local Lang = Utils.WikiLang

local Tags = assert(mw.loadData('Module:TagData').tags, 'Error: TagData.tags')
local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')
local WorldObjects = assert(mw.loadData('Module:WorldObjectData').WorldObjects, 'Error: WorldObjectData.WorldObjects')

-- Upgrade modules that are not made for one specialty, with their short names
local ShortNames = { ['Basic Upgrade'] = 'Basic', ['Advanced Upgrade'] = 'Advanced', ['Modern Upgrade'] = 'Modern' }

-- "Mechanical, 80 W" or "Burnable Fuel, 10 W"
local function PowerCell(Parameters)
	local Watts = Parameters.PowerConsumption or Parameters.FuelConsumption
	if not Watts then return '<td data-sort-value="0">—</td>' end
	local Source = Parameters.PowerConsumption and Parameters.PowerType:gsub(' Power$', '') or Parameters.FuelTags
	local Text = Utils.Translate(Source) .. ', ' .. Watts .. ' W'
	-- a Modern module makes a mechanical table electric, except the tables with IgnorePowerModules
	local HasModern = (Parameters.PluginModules or ''):find('Modern Upgrade')
	if Source == 'Mechanical' and HasModern and not Parameters.IgnorePowerModules then
		Text = Text .. '<br><small>' .. Utils.Translate('electric with a Modern module') .. '</small>'
	end
	return '<td data-sort-value="' .. Watts .. '">' .. Text .. '</td>'
end

-- "Basic, Advanced, Modern", then the modules of a specialty with their icons
local function ModulesCell(Parameters)
	if not Parameters.PluginModules then return '<td>—</td>' end
	local General, Lines = {}, {}
	for ModuleName in Parameters.PluginModules:gmatch('[^,]+') do
		if ShortNames[ModuleName] then
			table.insert(General, Utils.Translate(ShortNames[ModuleName]))
		else
			table.insert(Lines, ListUtils.ItemWithIcon(ModuleName))
		end
	end
	if #General > 0 then table.insert(Lines, 1, table.concat(General, ', ')) end
	return '<td>' .. table.concat(Lines, '<br>') .. '</td>'
end

local function TableRow(ItemName, Parameters)
	local Item = Items[ItemName]
	return '<tr><td data-sort-value="' .. Item.Name[Lang] .. '">' .. ListUtils.NameWithIcon(Item.Name[Lang], Item.ID) .. '</td>'
		.. '<td>' .. (Parameters.RoomMaterialTier or '—') .. '</td>'
		.. '<td>' .. (Parameters.RoomVolume or '—') .. '</td>'
		.. PowerCell(Parameters) .. ModulesCell(Parameters) .. '</tr>'
end

function p.main(frame)
	local ItemNames = ListUtils.FromJson(assert(Tags['Crafting Table'], 'Error: the tag "Crafting Table" is missing in TagData').Items)
	table.sort(ItemNames)

	-- the tiers are rounded up: the tables that need a tier of 0.8 or 1 are in the tab "Tier 1"
	local RowsOfTier = {}
	for _, ItemName in ipairs(ItemNames) do
		local Parameters = assert(WorldObjects[ItemName], 'Error: "' .. ItemName .. '" is missing in WorldObjectData').Parameters
		local Tier = math.ceil(tonumber(Parameters.RoomMaterialTier or 0))
		RowsOfTier[Tier] = (RowsOfTier[Tier] or '') .. TableRow(ItemName, Parameters)
	end
	local Tiers = ListUtils.SortedKeys(RowsOfTier)
	assert(#Tiers > 1, 'Error: no table has a RoomMaterialTier in WorldObjectData')

	local Header = '<tr class="table-dark">'
	for _, Title in ipairs({ 'Crafting Table', 'Room Tier', 'Room Volume', 'Power', 'Modules' }) do
		Header = Header .. '<th>' .. Utils.Translate(Title) .. '</th>'
	end
	Header = Header .. '</tr>'

	local Tabs = ''
	for _, Tier in ipairs(Tiers) do
		local Title = Tier == 0 and Utils.Translate('No tier') or Utils.Translate('Tier') .. ' ' .. Tier
		Tabs = Tabs .. '|-|' .. Title .. '=\n<table class="table table-striped table-bordered sortable" style="width:auto">' .. Header .. RowsOfTier[Tier] .. '</table>\n'
	end
	return frame:extensionTag{ name = 'tabber', content = Tabs }
end

return p
