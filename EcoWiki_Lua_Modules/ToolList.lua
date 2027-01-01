-- Tables of the tools (page Tools). One table for each kind of tool, with its ToolType: {{#invoke:ToolList|main|Axe}}
-- The two other tables of the page: {{#invoke:ToolList|RepairMaterials}} and {{#invoke:ToolList|MiningHits}}
-- Data: Tools.json, Items.json, Recipes.json
local p = {}

local ListUtils = require('Module:ListUtils')

local ToolData = mw.loadData('Module:ToolData')
local Tools = assert(ToolData.tools, 'Error: ToolData.tools')
local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')

-- Column that only some kinds of tools have: its title, and what it shows
local function Damage(Tool) return Tool.Damage end
local SpecialColumns = {
	Axe = { Title = 'Damage per hit', Text = Damage },
	Pickaxe = { Title = 'Damage per hit', Text = Damage },
	Shovel = { Title = 'Blocks per stack', Text = function(Tool) return Tool.MaxTake end },
	Hammer = { Title = 'Fill modes', Text = function(Tool) return (Tool.Parameters.FillModes:gsub(',', ', ')) end },
	Bow = { Title = 'Damage<br>Arrow speed', Text = function(Tool) return Tool.Damage .. '<br>' .. Tool.Parameters.ArrowSpeed end },
	Drill = { Title = 'Depth (blocks)<br>Speed', Text = function(Tool) return Tool.Parameters.DrillDepth .. '<br>×' .. Tool.Parameters.DrillSpeed end },
}

-- Names of the tools of a kind that players can have, from the lowest tier to the highest
local function ToolsOfType(ToolType)
	local Names = {}
	for Name, Tool in pairs(Tools) do
		if Tool.ToolType == ToolType and not Tool.Hidden and not Tool.DevTool then table.insert(Names, Name) end
	end
	assert(#Names > 0, 'Error: no tool of the type "' .. tostring(ToolType) .. '" in ToolData')
	table.sort(Names, function(a, b)
		if Tools[a].Tier ~= Tools[b].Tier then return tonumber(Tools[a].Tier) < tonumber(Tools[b].Tier) end
		return a < b
	end)
	return Names
end

-- "Whetstone, Polishing Paste (Blacksmith)". Anyone can repair a tool that needs Self Improvement at level 0
local function RepairCell(Tool)
	local Materials = {}
	for _, ItemName in ipairs(ListUtils.FromJson(Tool.RepairItems)) do table.insert(Materials, '[[' .. ItemName .. ']]') end
	if #Materials == 0 then return '—' end
	local Skill, Level = Tool.RepairSkill:match('^(.+),(%d+)$') -- "Blacksmith,0"
	local SkillText = ''
	if Level and tonumber(Level) > 0 then
		SkillText = ' <small>([[' .. Skill .. ']] ' .. Level .. ')</small>'
	elseif Skill and Skill ~= 'Self Improvement' then
		SkillText = ' <small>([[' .. Skill .. ']])</small>'
	end
	return table.concat(Materials, ', ') .. SkillText
end

function p.main(frame)
	local Special = SpecialColumns[frame.args[1]]
	local Rows = {}
	for _, Name in ipairs(ToolsOfType(frame.args[1])) do
		local Tool = Tools[Name]
		local Cells = { ListUtils.NameWithIcon(Name, Items[Name].ID), Tool.Tier, Tool.CaloriesBurn, Tool.MaxDurability }
		if Special then table.insert(Cells, Special.Text(Tool)) end
		table.insert(Cells, ListUtils.MadeAt(Name))
		table.insert(Cells, RepairCell(Tool))
		table.insert(Rows, '<tr><td>' .. table.concat(Cells, '</td><td>') .. '</td></tr>')
	end
	return '<table class="table table-striped table-bordered sortable"><tr class="table-dark"><th>Tool</th><th>Tier</th><th>Calories</th><th>Durability</th>'
		.. (Special and '<th>' .. Special.Title .. '</th>' or '') .. '<th>Made at</th><th>Repair</th></tr>' .. table.concat(Rows) .. '</table>'
end

-- Share of its maximum durability that a tool loses at each repair, for each material
function p.RepairMaterials()
	local Materials = assert(ToolData.repairMaterials, 'Error: ToolData.repairMaterials')
	local Names = ListUtils.SortedKeys(Materials)
	table.sort(Names, function(a, b)
		if Materials[a] ~= Materials[b] then return tonumber(Materials[a]) > tonumber(Materials[b]) end
		return a < b
	end)
	local Rows = {}
	for _, Name in ipairs(Names) do
		table.insert(Rows, '<tr><td>' .. ListUtils.ItemWithIcon(Name) .. '</td><td>' .. Materials[Name] * 100 .. '%</td></tr>')
	end
	return '<table class="table table-striped table-bordered sortable" style="width:auto"><tr class="table-dark"><th>Repair material</th><th>Max durability lost per repair</th></tr>'
		.. table.concat(Rows) .. '</table>'
end

-- Number of hits to mine a block, for each hardness and each pickaxe
function p.MiningHits()
	local BlocksOfHardness = {}
	local Hardness = assert(ToolData.blockHardness, 'Error: ToolData.blockHardness')
	for _, BlockName in ipairs(ListUtils.SortedKeys(Hardness)) do
		local Value = tonumber(Hardness[BlockName])
		BlocksOfHardness[Value] = BlocksOfHardness[Value] or {}
		table.insert(BlocksOfHardness[Value], '[[' .. BlockName .. ']]')
	end

	local Pickaxes = ToolsOfType('Pickaxe')
	local WikiText = '<table class="table table-striped table-bordered" style="width:auto"><tr class="table-dark"><th>Hardness</th><th>Blocks</th>'
	for _, Name in ipairs(Pickaxes) do WikiText = WikiText .. '<th>' .. Name .. '</th>' end
	WikiText = WikiText .. '</tr>'
	for _, Value in ipairs(ListUtils.SortedKeys(BlocksOfHardness)) do
		WikiText = WikiText .. '<tr><td>' .. Value .. '</td><td>' .. table.concat(BlocksOfHardness[Value], ', ') .. '</td>'
		for _, Name in ipairs(Pickaxes) do WikiText = WikiText .. '<td>' .. math.ceil(Value / Tools[Name].Damage) .. '</td>' end
		WikiText = WikiText .. '</tr>'
	end
	return WikiText .. '</table>'
end

return p
