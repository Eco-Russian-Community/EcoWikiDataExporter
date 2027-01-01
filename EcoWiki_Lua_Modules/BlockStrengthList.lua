-- Tables of the page Structural Integrity: {{#invoke:BlockStrengthList|Materials}} and {{#invoke:BlockStrengthList|Rocks}}
-- Data: Items.json (BlockStrength), Tags.json
local p = {}

local ListUtils = require('Module:ListUtils')

local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')
local Tags = assert(mw.loadData('Module:TagData').tags, 'Error: TagData.tags')

-- These materials are shown with one link to their tag, for example "Lumber" for Lumber, Hardwood Lumber and Softwood Lumber
local MaterialTags = { 'Hewn Log', 'Mortared Stone', 'Lumber', 'Ashlar Stone', 'Composite Lumber' }

-- Visible items of a tag that have a BlockStrength
local function BlocksWithTag(TagName)
	local Tag = assert(Tags[TagName], 'Error: the tag "' .. TagName .. '" is missing in TagData')
	local Names = {}
	for _, ItemName in ipairs(ListUtils.FromJson(Tag.Items)) do
		if Items[ItemName] and Items[ItemName].BlockStrength and not Items[ItemName].Hidden then table.insert(Names, ItemName) end
	end
	assert(#Names > 0, 'Error: no item of the tag "' .. TagName .. '" has a BlockStrength in ItemData')
	return Names
end

-- The blocks that have the same tier and the same values share a row, the weakest first
local function RowsOf(BlockNames)
	local Rows, RowOf = {}, {}
	for _, Name in ipairs(BlockNames) do
		local Strength = Items[Name].BlockStrength
		local Key = table.concat({ Items[Name].Tier, Strength.CantileverStrength, Strength.LoadCapacity, Strength.BlockWeight }, '|')
		if not RowOf[Key] then
			RowOf[Key] = { Tier = Items[Name].Tier, Support = Strength.CantileverStrength, Load = Strength.LoadCapacity, Weight = Strength.BlockWeight, Names = {} }
			table.insert(Rows, RowOf[Key])
		end
		table.insert(RowOf[Key].Names, Name)
	end
	table.sort(Rows, function(a, b)
		if a.Tier ~= b.Tier then return a.Tier < b.Tier end
		if a.Support ~= b.Support then return a.Support < b.Support end
		return a.Load < b.Load
	end)
	return Rows
end

-- Links of a row: the items of a material tag are replaced by one link to the tag
local function Links(Names)
	local Texts, Seen = {}, {}
	for _, Name in ipairs(Names) do
		local Link = '[[' .. Name .. ']]'
		for _, TagName in ipairs(MaterialTags) do
			if ListUtils.ItemTags(Name)[TagName] then Link = '[[' .. TagName .. ' Tag|' .. TagName .. ']]' end
		end
		if not Seen[Link] then table.insert(Texts, Link) end
		Seen[Link] = true
	end
	return table.concat(Texts, ', ')
end

-- Building materials. The blocks without a tier (roads, curtains) are left out
function p.Materials()
	local Names = {}
	for _, Name in ipairs(BlocksWithTag('Constructable')) do
		if Items[Name].Tier > 0 then table.insert(Names, Name) end
	end

	local WikiText = '<table class="table table-striped table-bordered sortable"><tr class="table-dark"><th>Material</th><th>Room tier</th><th>Horizontal support<br>(blocks held over empty space)</th>'
		.. '<th>Widest floor<br>between two walls</th><th>Supported weight<br>(blocks stacked on it)</th><th>Own weight</th></tr>'
	for _, Row in ipairs(RowsOf(Names)) do
		-- On each side, the block next to the wall holds as many blocks as its horizontal support
		local WidestFloor = 2 * (Row.Support + 1)
		WikiText = WikiText .. '<tr><td>' .. table.concat({ Links(Row.Names), Row.Tier, Row.Support, WidestFloor, Row.Load, Row.Weight }, '</td><td>') .. '</td></tr>'
	end
	return WikiText .. '</table>'
end

-- Rocks, for the mines. A ceiling is held from both sides, so it can be twice as wide as the horizontal support
function p.Rocks()
	local WikiText = '<table class="table table-striped table-bordered"><tr class="table-dark"><th>Rock</th><th>Horizontal support</th><th>Widest ceiling</th></tr>'
	for _, Row in ipairs(RowsOf(BlocksWithTag('Rock'))) do
		WikiText = WikiText .. '<tr><td>' .. table.concat({ Links(Row.Names), Row.Support, 2 * Row.Support .. ' blocks' }, '</td><td>') .. '</td></tr>'
	end
	return WikiText .. '</table>'
end

return p
