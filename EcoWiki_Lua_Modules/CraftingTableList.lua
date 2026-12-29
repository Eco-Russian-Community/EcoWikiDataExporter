-- Crafting tables, one tab for each tier of the room they need (page Crafting Table Tag, through TagInfoCard)
-- Data: the Parameters of WorldObjects.json, Items.json
local p = {}

local Utils = require('Module:Utils')
local ListUtils = require('Module:ListUtils')
local Lang = Utils.WikiLang

local WorldObjects = assert(mw.loadData('Module:WorldObjectData').WorldObjects, 'Error: WorldObjectData.WorldObjects')
local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')

-- Upgrade modules that are not made for one specialty, with their short names
local ShortNames = { ['Basic Upgrade'] = 'Basic', ['Advanced Upgrade'] = 'Advanced', ['Modern Upgrade'] = 'Modern' }

local function PowerCell(Parameters)
	local Power, PowerSort = '—', 0
	if Parameters.PowerConsumption then
		-- "Mechanical Power" is shown as "Mechanical, 100 W"
		Power, PowerSort = Parameters.PowerType:gsub(' Power$', '') .. ', ' .. Parameters.PowerConsumption .. ' W', Parameters.PowerConsumption
	elseif Parameters.FuelTags then
		Power = 'Burns fuel'
	end
	return '<td data-sort-value="' .. PowerSort .. '">' .. Power .. '</td>'
end

-- "Basic, Advanced, Modern", then the modules of a specialty with their icons
local function ModulesCell(Parameters)
	if not Parameters.PluginModules then return '<td>None</td>' end
	local General, Specialty, CanRaisePower = {}, '', false
	for ModuleName in Parameters.PluginModules:gmatch('[^,]+') do
		if ShortNames[ModuleName] then
			table.insert(General, ShortNames[ModuleName])
			if ModuleName ~= 'Basic Upgrade' then CanRaisePower = true end
		else
			Specialty = Specialty .. '<br>' .. ListUtils.ItemWithIcon(ModuleName)
		end
	end
	local Modules = table.concat(General, ', ') .. Specialty
	if Parameters.IgnorePowerModules and CanRaisePower then Modules = Modules .. '<br><small>power unchanged</small>' end
	return '<td>' .. Modules .. '</td>'
end

local function TableRow(ItemName, Parameters)
	local Item = Items[ItemName]
	local WikiText = '<tr><td data-sort-value="' .. Item.Name[Lang] .. '">' .. ListUtils.NameWithIcon(Item.Name[Lang], Item.ID) .. '</td>'
	WikiText = WikiText .. '<td>' .. (Parameters.RoomMaterialTier or '—') .. '</td>'
	WikiText = WikiText .. '<td>' .. (Parameters.RoomVolume or '—') .. '</td>'
	return WikiText .. PowerCell(Parameters) .. ModulesCell(Parameters) .. '</tr>'
end

-- ItemNames: the crafting tables, in alphabetical order
function p.Tabs(ItemNames, frame)
	-- the tiers are rounded up: the tables that need a tier of 0.8 or 1 are in the tab "Tier 1"
	local Lowest, Rows = {}, {}
	for _, ItemName in ipairs(ItemNames) do
		local Parameters = assert(WorldObjects[ItemName], 'Error: "' .. ItemName .. '" is missing in WorldObjectData').Parameters
		local RoomTier = tonumber(Parameters.RoomMaterialTier or 0)
		local Tab = math.ceil(RoomTier)
		Lowest[Tab] = math.min(Lowest[Tab] or RoomTier, RoomTier)
		Rows[Tab] = (Rows[Tab] or '') .. TableRow(ItemName, Parameters)
	end

	local Tabs = ''
	for _, Tab in ipairs(ListUtils.SortedKeys(Rows)) do
		local Title, Text = 'Tier ' .. Tab, 'Room tier ' .. Lowest[Tab] .. ' or more'
		if Tab == 0 then Title, Text = 'No tier', 'No minimum room tier' end
		Tabs = Tabs .. '|-|' .. Title .. '=\n<p>' .. Text .. '</p><table class="table table-striped table-bordered sortable" style="width:auto">'
		Tabs = Tabs .. '<tr class="table-dark"><th>Table</th><th>Room Tier</th><th>Room Volume</th><th>Power</th><th>Modules</th></tr>' .. Rows[Tab] .. '</table>\n'
	end

	return '<p>The Basic, Advanced and Modern [[Modules|upgrade modules]] raise the room tier a table needs. Specialty modules do not raise it.</p>'
		.. frame:extensionTag{ name = 'tabber', content = Tabs }
		.. '<p><small>Room tier is the minimum average tier of the room\'s materials and room volume its minimum size in blocks. The Frugal Workspace talent lowers the tier a table needs and Lavish Workspace raises it (claimed workstations only).</small></p>'
end

return p
