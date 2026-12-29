-- What a specialty makes, by crafting table (the most used first) and by level (pages of the specialties, through SkillInfoCard)
-- Data: Recipes.json, Items.json
local p = {}

local Utils = require('Module:Utils')
local IconUtils = require('Module:IconUtils')
local Lang = Utils.WikiLang

function p.Section(Skill)
	local RecipesData = mw.loadData( "Module:RecipeData" )
	local ItemsData = mw.loadData( "Module:ItemData" )
	local Tables, TableOrder = {}, {}
	for RecipeName, RecipeData in pairs(RecipesData.recipes) do
		local SName, SLevel = string.match(RecipeData.RequiredSkill or '', '^(.-),(%d+)$')
		if SName == Skill.Name.English then
			local TableName = RecipeData.CraftingTable or '?'
			local T = Tables[TableName]
			if T == nil then T = { Count = 0, Products = {} } Tables[TableName] = T table.insert(TableOrder, TableName) end
			T.Count = T.Count + 1
			local Level = tonumber(SLevel) or 0
			for ProductName, ProductData in pairs(RecipeData.Products) do
				if ProductData.Type == 'ITEM' then
					local Known = T.Products[ProductName]
					if Known == nil or Level < Known.Level then T.Products[ProductName] = { ID = ProductData.ID, Level = Level } end
				end
			end
		end
	end
	if #TableOrder == 0 then return '' end
	table.sort(TableOrder, function(a, b) if Tables[a].Count ~= Tables[b].Count then return Tables[a].Count > Tables[b].Count end return a < b end)
	local Out = {}
	for _, TableName in ipairs(TableOrder) do
		local T = Tables[TableName]
		local TableItem = ItemsData.items[TableName]
		local Header = '[[' .. TableName .. ']]'
		if TableItem then Header = IconUtils.main{ name = TableItem.Name[Lang], id = TableItem.ID, size = 32, style = 2, link = TableItem.Name[Lang] } end
		table.insert(Out, '<h4>' .. Header .. ' (' .. T.Count .. ')</h4>')
		local ByLevel, Levels = {}, {}
		for ProductName, Info in pairs(T.Products) do
			if ByLevel[Info.Level] == nil then ByLevel[Info.Level] = {} table.insert(Levels, Info.Level) end
			table.insert(ByLevel[Info.Level], { Name = ProductName, ID = Info.ID })
		end
		table.sort(Levels)
		for _, Level in ipairs(Levels) do
			local Items = ByLevel[Level]
			table.sort(Items, function(a, b) return a.Name < b.Name end)
			table.insert(Out, '<div><b>' .. Utils.Translate("Level") .. ' ' .. Level .. '</b><br>')
			for _, It in ipairs(Items) do
				local Entry = ItemsData.items[It.Name]
				local Label = It.Name
				if Entry then Label = Entry.Name[Lang] end
				table.insert(Out, '<span style="display: inline-block;">' .. IconUtils.main{ name = Label, id = It.ID, size = 48, style = 6, link = Label, border = 'yellow' } .. '</span>')
			end
			table.insert(Out, '</div>')
		end
	end
	return table.concat(Out)
end

return p
