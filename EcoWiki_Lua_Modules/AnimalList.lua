-- List of the animals (page Animals): {{#invoke:AnimalList|main}}
-- One table only with {{#invoke:AnimalList|main|land}} or {{#invoke:AnimalList|main|fish}}
-- Data: Animals.json, Items.json, Recipes.json
local p = {}

local Utils = require('Module:Utils')
local ListUtils = require('Module:ListUtils')
local Lang = Utils.WikiLang

-- Title above each table (not a page heading, so it stays out of the table of contents)
local function TableTitle(Text)
	return '<div style="font-size:1.25em;font-weight:600;margin:1em 0 .4em">' .. Text .. '</div>'
end

function p.main(frame)
	local AnimalList = mw.loadData( "Module:AnimalData" ).animals
	local Recipes = mw.loadData( "Module:RecipeData" ).recipes
	local Part = ListUtils.ListPart(frame)

	-- the recipes that butcher a carcass or clean a fish (Module:RecipeData)
	local Cuts = {}
	for _, Key in ipairs(ListUtils.SortedKeys(Recipes)) do
		if Key:find('^Butcher%u') or Key:find('^Clean%u') then table.insert(Cuts, Key) end
	end

	-- Items given when the animal is killed or caught (ResourceList, "min,max,chance %"), what these recipes make
	-- of them, and whether they are cleaned (only the animals caught by fishing are)
	local function Drops(Animal)
		local Given, Made, Cleaned = {}, {}, false
		local ResourceList = assert(Animal.ResourceList, 'Error: ResourceList is missing in AnimalData')
		for _, ItemName in ipairs(ListUtils.SortedKeys(ResourceList)) do
			local Min, Max = ResourceList[ItemName]:match('^([^,]+),([^,]+)')
			local Tags = ListUtils.ItemTags(ItemName)
			table.insert(Given, ListUtils.ItemWithIcon(ItemName, Min == Max and Max or ListUtils.Span(Min, Max)))
			for _, Key in ipairs(Cuts) do
				local Recipe = Recipes[Key]
				local Takes = false
				for _, Ingredient in pairs(Recipe.Ingredients or {}) do
					if (Ingredient.Type == 'ITEM' and Ingredient.Name == ItemName) or (Ingredient.Type == 'TAG' and Tags[Ingredient.Name]) then Takes = true end
				end
				if Takes then
					Cleaned = Cleaned or Key:find('^Clean') ~= nil
					for _, ProductName in ipairs(ListUtils.SortedKeys(Recipe.Products)) do
						table.insert(Made, ListUtils.ItemWithIcon(ProductName, Recipe.Products[ProductName].Quantity))
					end
				end
			end
		end
		return Given, Made, Cleaned
	end

	-- One table, for the land animals or for the animals caught by fishing
	local function AnimalTable(Fish)
		local WikiText = '<table class="table table-striped table-bordered sortable">'
		WikiText = WikiText .. '<tr class="table-dark">'
		WikiText = WikiText .. '<th>' .. Utils.Translate("Animal") .. '</th>'
		if Fish then
			WikiText = WikiText .. '<th>When Caught</th><th>Cleaned Into</th>'
		else
			WikiText = WikiText .. '<th>When Killed</th><th>Butchered Into</th>'
		end
		WikiText = WikiText .. '<th>Health</th>'
		WikiText = WikiText .. '<th>Maturity Age<br>(Days)</th>'
		WikiText = WikiText .. '<th>Calories</th>'
		WikiText = WikiText .. '<th>CO2<br>(t/day)</th>'
		WikiText = WikiText .. '<th>Eats</th>'
		WikiText = WikiText .. '</tr>'

		for _, AnimalName in ipairs(ListUtils.SortedKeys(AnimalList)) do
			local Animal = AnimalList[AnimalName]
			local Given, Made, Cleaned = Drops(Animal)
			if Cleaned == Fish then
				local Food = {}
				for FoodName in Animal.FoodSources:gmatch('[^,]+') do table.insert(Food, '[[' .. mw.text.trim(FoodName) .. ']]') end
				local TableRow = '<tr>'
				TableRow = TableRow .. '<td data-sort-value="' .. Animal.Name[Lang] .. '">' .. ListUtils.NameWithIcon(Animal.Name[Lang], Animal.ID) .. '</td>'
				TableRow = TableRow .. '<td>' .. (#Given > 0 and table.concat(Given, '<br>') or '—') .. '</td>'
				TableRow = TableRow .. '<td>' .. (#Made > 0 and table.concat(Made, '<br>') or '—') .. '</td>'
				TableRow = TableRow .. '<td>' .. Animal.Health .. '</td>'
				TableRow = TableRow .. '<td>' .. Animal.MaturityAgeDays .. '</td>'
				TableRow = TableRow .. '<td>' .. Animal.Calories .. '</td>'
				TableRow = TableRow .. '<td>' .. Animal.CO2TonsPerDay .. '</td>'
				TableRow = TableRow .. '<td style="min-width:14em">' .. (#Food > 0 and table.concat(Food, ', ') or '—') .. '</td>'
				TableRow = TableRow .. '</tr>'
				WikiText = WikiText .. TableRow
			end
		end
		return WikiText .. '</table>'
	end

	if Part == 'land' then return AnimalTable(false) end
	if Part == 'fish' then return AnimalTable(true) end
	return TableTitle('Land animals') .. AnimalTable(false) .. TableTitle('Fish and other animals caught by fishing') .. AnimalTable(true)
end

return p
