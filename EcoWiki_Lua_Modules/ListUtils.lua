-- Functions shared by the lists: animals, foods, plants, trees, fertilizers, crafting tables
local p = {}

local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')

-- Icon and linked name, on one line (the icons are named <ID>_Icon.png)
function p.NameWithIcon(Name, ID)
	return '<span style="white-space:nowrap">[[File:' .. ID .. '_Icon.png|32px|link=' .. Name .. ']] [[' .. Name .. ']]</span>'
end

-- Count, icon and linked name of an item (plain link if the item is unknown)
function p.ItemWithIcon(ItemName, Count)
	local Item = Items[ItemName]
	local Prefix = Count and (Count .. ' ') or ''
	if not Item then return Prefix .. '[[' .. ItemName .. ']]' end
	return '<span style="white-space:nowrap">' .. Prefix .. '[[File:' .. Item.ID .. '_Icon.png|24px|link=' .. ItemName .. ']] [[' .. ItemName .. ']]</span>'
end

-- "min–max"
function p.Span(Min, Max)
	return Min .. '–' .. Max
end

-- Keys of a data table, sorted
function p.SortedKeys(Data)
	local Keys = {}
	for Key in pairs(Data) do table.insert(Keys, Key) end
	table.sort(Keys)
	return Keys
end

-- Ordinary list, which starts at 1, from a list of a JSON file, which starts at 0
function p.FromJson(JsonList)
	assert(JsonList, 'Error: a list is missing in the JSON data')
	local List, Position = {}, 0
	while JsonList[Position] ~= nil do
		table.insert(List, JsonList[Position])
		Position = Position + 1
	end
	return List
end

-- Tags of an item, as a set
function p.ItemTags(ItemName)
	local Tags = {}
	if Items[ItemName] then
		for _, Tag in ipairs(p.FromJson(Items[ItemName].Tags)) do Tags[Tag] = true end
	end
	return Tags
end

-- Part of a list to show, from the first argument of the module call or of the template ('' = all)
function p.ListPart(frame)
	local Part = frame.args[1] or ''
	if Part == '' and frame:getParent() then Part = frame:getParent().args[1] or '' end
	return mw.ustring.lower(mw.text.trim(Part))
end

-- Recipes that make an item: { { Recipe = 'ButcherElk', Table = 'Butchery Table', Skill = 'Butchery', Level = 1 }, ... }
-- Skill is nil and Level is 0 for a recipe without specialty
local MadeByList
function p.MadeBy(ItemName)
	if not MadeByList then
		MadeByList = {}
		for RecipeName, Recipe in pairs(mw.loadData('Module:RecipeData').recipes) do
			local Skill, Level = Recipe.RequiredSkill:match('^(.+),%s*(%d+)$') -- "Advanced Cooking,4"
			if Skill == 'nil' then Skill = nil end
			for ProductName in pairs(Recipe.Products) do
				MadeByList[ProductName] = MadeByList[ProductName] or {}
				table.insert(MadeByList[ProductName], { Recipe = RecipeName, Table = Recipe.CraftingTable, Skill = Skill, Level = Skill and tonumber(Level) or 0 })
			end
		end
	end
	return MadeByList[ItemName] or {}
end

-- Where an item is made: "Wainwright Table (Basic Engineering 1)". One line for each table, and "—" if there is no recipe
function p.MadeAt(ItemName)
	local Places = {}
	for _, Made in ipairs(p.MadeBy(ItemName)) do
		local Place = '[[' .. Made.Table .. ']]'
		if Made.Skill then Place = Place .. ' <small>([[' .. Made.Skill .. ']] ' .. Made.Level .. ')</small>' end
		Places[Place] = true
	end
	if not next(Places) then return '—' end
	return table.concat(p.SortedKeys(Places), '<br>')
end

return p
