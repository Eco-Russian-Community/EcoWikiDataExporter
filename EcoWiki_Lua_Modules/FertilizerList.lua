-- Table of the fertilizers (page Fertilizer Tag): {{#invoke:FertilizerList|main}}, and the fillers with {{#invoke:FertilizerList|main|fillers}}
-- Data: Fertilizers.json, Items.json, Recipes.json, Tags.json
local p = {}

local ListUtils = require('Module:ListUtils')

function p.main(frame)
	local Fertilizers = mw.loadData( "Module:FertilizerData" ).fertilizers
	local Recipes = mw.loadData( "Module:RecipeData" ).recipes
	local Items = mw.loadData( "Module:ItemData" ).items
	local Tags = mw.loadData( "Module:TagData" ).tags
	local Fillers = (ListUtils.ListPart(frame) == 'fillers')
	local Rows = { '{| class="wikitable sortable"', '! Name !! Skill level !! Nitrogen !! Phosphorus !! Potassium !! Ingredients' }
	for _, Name in ipairs(ListUtils.SortedKeys(Fertilizers)) do
		if (ListUtils.ItemTags(Name)['Fertilizer Filler'] == true) == Fillers then
			local Fertilizer = Fertilizers[Name]
			-- the recipe of the lowest level
			local Best
			for _, Made in ipairs(ListUtils.MadeBy(Name)) do
				if not Best or Made.Level < Best.Level then Best = Made end
			end
			local Ingredients = {}
			if Best then
				local Recipe = Recipes[Best.Recipe]
				for _, Key in ipairs(ListUtils.SortedKeys(Recipe.Ingredients or {})) do
					local Ingredient = Recipe.Ingredients[Key]
					if Ingredient.Type == 'TAG' then
						local Page = Ingredient.Name .. ' Tag'
						local Tag = Tags[Ingredient.Name]
						local Icon = Tag and ('[[File:' .. Tag.ID .. '_Icon.png|24px|link=' .. Page .. ']] ') or ''
						table.insert(Ingredients, '<span style="white-space:nowrap">' .. Ingredient.Quantity .. ' ' .. Icon .. '[[' .. Page .. '|' .. Ingredient.Name .. ']] (any)</span>')
					else
						table.insert(Ingredients, ListUtils.ItemWithIcon(Ingredient.Name, Ingredient.Quantity))
					end
				end
			end
			local Item = Items[Name]
			table.insert(Rows, '|-\n| ' .. (Item and ListUtils.NameWithIcon(Name, Item.ID) or '[[' .. Name .. ']]') .. ' || ' .. (Best and Best.Level or '—') .. ' || ' .. Fertilizer.Nitrogen .. ' || '
				.. Fertilizer.Phosphorus .. ' || ' .. Fertilizer.Potassium .. ' || ' .. (#Ingredients > 0 and table.concat(Ingredients, '<br>') or '—'))
		end
	end
	table.insert(Rows, '|}')
	return table.concat(Rows, '\n')
end

return p
