-- Recycling: the machines and the materials of the waste, for RecipeUtils and InfoCardUtils
-- Data: GarbageMaterials.json, and the Parameters of WorldObjects.json
local p = {}

local Utils = require('Module:Utils')
local IconUtils = require('Module:IconUtils')
local Lang = Utils.WikiLang

local GarbageData = mw.loadData('Module:GarbageMaterialData')
local WorldObjects = assert(mw.loadData('Module:WorldObjectData').WorldObjects, 'Error: WorldObjectData.WorldObjects')

-- Materials by name: the Item they are sorted into, their Catalyst, and the Residue that their lost part becomes
p.materials = assert(GarbageData.materials, 'Error: GarbageMaterialData.materials')

-- Part of the materials of an ingredient that becomes waste in a recipe
p.CraftWasteRatio = assert(GarbageData.CraftGarbageRatio, 'Error: GarbageMaterialData.CraftGarbageRatio')

-- What a sorter gives. Residual is true for the item that collects what the machine loses
local function OutputsOf(MaterialNames)
	local Outputs = {}
	for _, MaterialName in ipairs(Utils.StringListToArray(MaterialNames)) do
		local Material = assert(p.materials[MaterialName], 'Error: SortingTargets of WorldObjectData')
		local Catalyst = Material.Catalyst
		if Catalyst == '' then Catalyst = nil end
		table.insert(Outputs, { Item = Material.Item, ID = Material.ItemID, Catalyst = Catalyst, Residual = Material.IsResidualSink })
	end
	return Outputs
end

-- Machines by name. The Recycler and the Tool Bench have no Input: they take any item that can be salvaged
p.machines = {}
for Name, WorldObject in pairs(WorldObjects) do
	local Parameters = WorldObject.Parameters
	if Parameters.SortingInput then
		p.machines[Name] = {
			Input = Parameters.SortingInput,
			Outputs = OutputsOf(Parameters.SortingTargets),
			Efficiency = Parameters.SortingEfficiency,
			Skill = Parameters.ProcessSkill,
		}
	elseif Parameters.RecyclingEfficiency then
		p.machines[Name] = { Outputs = { { Item = 'Mixed Garbage' } }, Efficiency = Parameters.RecyclingEfficiency }
	end
end

-- The recycling machines work continuously and have no recipe. They are listed among the recipes of an item as "Machine:<name>":
-- this adds to a comma separated list of recipes each machine whose Test(Machine) is true
function p.AddMachines(Recipes, Test)
    for MachineName, Machine in pairs(p.machines) do
        if Test(Machine) then
            if (Recipes == "") then Recipes = 'Machine:' .. MachineName else Recipes = Recipes .. ',Machine:' .. MachineName end
        end
    end
    return Recipes
end

-- Icon and link of an item for the machine rows (plain link if the item is not in the data)
-- ItemID gives the right icon for Chemical Waste: the game has two items with this name
local function MachineItem(ItemName, ItemsData, ItemID)
    local Item = ItemsData.items[ItemName]
    if not Item then return '[[' .. ItemName .. ']]' end
    return '<span style="display: inline-block;">' .. IconUtils.main{ name = Item.Name[Lang], id = ItemID or Item.ID, size = 48, style = 6, link = Item.Name[Lang] } .. '</span>'
end

-- Row of a recycling machine in a recipe table (same columns as a recipe)
function p.MachineRow(MachineName, ItemsData)
    local Machine = p.machines[MachineName]
    local Table = ItemsData.items[MachineName]
    local Row = '<td>' .. (Table and IconUtils.main{ name = Table.Name[Lang], id = Table.ID, size = 48, style = 2, link = Table.Name[Lang] } or '[[' .. MachineName .. ']]')
    Row = Row .. '<br><small>' .. Utils.Translate("Efficiency") .. ': ' .. (Machine.Efficiency * 100) .. ' %</small></td>'
    local Products, Residues, Catalysts, Seen = '', '', '', {}
    for _, Output in ipairs(Machine.Outputs) do
        if Output.Residual then Residues = Residues .. MachineItem(Output.Item, ItemsData, Output.ID) else Products = Products .. MachineItem(Output.Item, ItemsData, Output.ID) end
        if Output.Catalyst and not Seen[Output.Catalyst] then
            Seen[Output.Catalyst] = true
            Catalysts = Catalysts .. MachineItem(Output.Catalyst, ItemsData)
        end
    end
    Row = Row .. '<td>' .. Products .. '</td>'
    Row = Row .. '<td>' .. (Residues ~= '' and Residues or Utils.Translate("None")) .. '</td>'
    local Input = Machine.Input and MachineItem(Machine.Input, ItemsData) or Utils.Translate("Any item that can be salvaged")
    if Catalysts ~= '' then Input = Input .. '<br><small>' .. Utils.Translate("Catalysts") .. ':</small><br>' .. Catalysts end
    Row = Row .. '<td>' .. Input .. '</td>'
    Row = Row .. '<td>' .. Utils.Translate("Continuous") .. '</td><td>—</td>'
    Row = Row .. '<td>' .. (Machine.Skill and ('[[' .. Machine.Skill .. ']]') or '—') .. '</td><td>—</td>'
    return '<tr>' .. Row .. '</tr>'
end

return p
