local p = {}

local Utils = require('Module:Utils')
local IconUtils = require('Module:IconUtils')
local RecyclingUtils = require('Module:RecyclingUtils')
local Lang = Utils.WikiLang

local RecipesData = mw.loadData('Module:RecipeData')

function p.ItemCraft(ItemName)
    local Recipes = ""
    for RecipeName,RecipeData in pairs(RecipesData.recipes) do
        for ProductName,ProductData in pairs(RecipeData.Products) do
            if ProductName == ItemName and ProductData.Type == "ITEM" then
                if (Recipes == "") then Recipes = Recipes .. RecipeName else Recipes = Recipes .. "," .. RecipeName end
            end
        end
    end
    -- recycling machines that give the item
    return RecyclingUtils.AddMachines(Recipes, function(Machine)
        for _, Output in ipairs(Machine.Outputs) do if Output.Item == ItemName then return true end end
        return false
    end)
end

function p.TagIngredient(TagName)
    local Recipes = ""
    for RecipeName,RecipeData in pairs(RecipesData.recipes) do
        for IngredientName,IngredientData in pairs(RecipeData.Ingredients) do
            if IngredientName == TagName and IngredientData.Type == "TAG" then
                if (Recipes == "") then Recipes = Recipes .. RecipeName else Recipes = Recipes .. "," .. RecipeName end
            end
        end
    end
    return Recipes
end

function p.TagsIngredient(TagsList)
    local Recipes = ""
	for Count, TagName in pairs(TagsList) do
		local RecipeList = p.TagIngredient(TagName)
		if (Recipes == "") then Recipes = Recipes .. RecipeList else Recipes = Recipes .. "," .. RecipeList end
	end
	
	Recipes = Utils.CheckList(Recipes)
	
    return Recipes
end

function p.ItemIngredient(ItemName)
    local Recipes = ""
    for RecipeName,RecipeData in pairs(RecipesData.recipes) do
        for IngredientName,IngredientData in pairs(RecipeData.Ingredients) do
            if IngredientName == ItemName and IngredientData.Type == "ITEM" then
                if (Recipes == "") then Recipes = Recipes .. RecipeName else Recipes = Recipes .. "," .. RecipeName end
            end
        end
    end
    -- recycling machines that take the item, or use it as a catalyst
    return RecyclingUtils.AddMachines(Recipes, function(Machine)
        if Machine.Input == ItemName then return true end
        for _, Output in ipairs(Machine.Outputs) do if Output.Catalyst == ItemName then return true end end
        return false
    end)
end

function p.CraftTable(RecipeList)
    local CraftTable = ""

    if (RecipeList ~= "") then
        CraftTable = CraftTable .. '<table class="table table-striped table-bordered sortable"><tr class="table-dark">';
        CraftTable = CraftTable .. '<th>' .. Utils.Translate("Crafting Table") .. '</th><th class="unsortable">' .. Utils.Translate("Products") .. '</th><th class="unsortable"><span title="Waste left by one craft, as a share of a block (see the Recycling page)" style="border-bottom:1px dotted; cursor:help">' .. Utils.Translate("Garbages") .. '</span></th><th class="unsortable">' .. Utils.Translate("Ingredients") .. '</th><th data-sort-type="mm:ss">' .. Utils.Translate("Craft time") .. '</th><th>' .. Utils.Translate("Labor") .. '</th><th>' .. Utils.Translate("Skill Requirements") .. '</th><th>' .. Utils.Translate("Experience") .. '</th></tr>';
        local TagString = Utils.Translate("{0} Tag");
        local ItemsData = mw.loadData('Module:ItemData')
        
        for RecipeName in string.gmatch(RecipeList, "([^,]+)") do
            local MachineName = RecipeName:match('^Machine:(.+)$')
            if MachineName then CraftTable = CraftTable .. RecyclingUtils.MachineRow(MachineName, ItemsData) else
            local CraftTableRow = "";
            local RecipeData = RecipesData.recipes[RecipeName];
            local CraftTableData = ItemsData.items[RecipeData.CraftingTable]
            CraftTableRow = "<td>" .. IconUtils.main{ name = CraftTableData.Name[Lang], id = CraftTableData.ID, size = 48, style = 2, link = CraftTableData.Name[Lang] } .. "</td>";
            
            local RecipeProducts = "";
            for ProductName,ProductData in pairs(RecipeData.Products) do
            	local Item = ItemsData.items[ProductName]
                local ItemBorder
            	if ProductData.IsStatic == true then ItemBorder = 'yellow' else ItemBorder = 'green' end
                RecipeProducts = RecipeProducts .. '<span style="display: inline-block;">' .. IconUtils.main{ name = Item.Name[Lang], id = Item.ID, size = 48, style = 5, link = Item.Name[Lang], border = ItemBorder, count = ProductData.Quantity } .. '</span>';
            end
            CraftTableRow = CraftTableRow .. "<td>" .. RecipeProducts .. "</td>";
            
            -- Garbages
            local RecipeGarbages = "";
            if (RecipeData.Garbages == nil) then RecipeGarbages = Utils.Translate("None"); else
            	for GarbageName,GarbageData in pairs(RecipeData.Garbages) do
            		local GarbageName = GarbageData.Name;
            		-- a material is shown as the item it is sorted into, as in the game: Trash as Garbage, Stone Rubble as Crushed Mixed Rock
            		local Material = RecyclingUtils.materials[GarbageName]
            		if Material then GarbageName = Material.Item end
            		local GarbageItem = ItemsData.items[GarbageName];
            		RecipeGarbages = RecipeGarbages .. '<span style="display: inline-block;">' .. IconUtils.main{ name = GarbageItem.Name[Lang], id = GarbageData.ID, size = 48, style = 5, link = GarbageItem.Name[Lang], border = 'yellow', count = GarbageData.Quantity .. '%' } .. '</span>';
            	end
            end
            CraftTableRow = CraftTableRow .. "<td>" .. RecipeGarbages .. "</td>"; 

            local RecipeIngredients = "";
            local TagsData = mw.loadData('Module:TagData');
            for IngredientName,IngredientData in pairs(RecipeData.Ingredients) do
                local ItemBorder
                if IngredientData.IsStatic == true then ItemBorder = 'yellow' else ItemBorder = 'green' end
            	if (IngredientData['Type'] == "TAG") then local Tag = TagsData.tags[IngredientName]; local TagLink = Utils.VSTranslate(TagString,Tag.Name[Lang]); RecipeIngredients = RecipeIngredients .. '<span style="display: inline-block;">' .. IconUtils.main{ name = Tag.Name[Lang], id = Tag.ID, size = 48, style = 5, link = TagLink, border = ItemBorder, count = IngredientData.Quantity } .. '</span>'; 
            	else  local Item = ItemsData.items[IngredientName]; RecipeIngredients = RecipeIngredients .. '<span style="display: inline-block;">' .. IconUtils.main{ name = Item.Name[Lang], id = Item.ID, size = 48, style = 5, link = Item.Name[Lang], border = ItemBorder, count = IngredientData.Quantity } .. '</span>';
            	end
            	
            end
            if (RecipeData.RequiresBlueprint == true ) then RecipeIngredients = RecipeIngredients .. '<span style="display: inline-block;">' .. IconUtils.main{ name = "Blueprint", id = "BlueprintItem", size = 48, style = 6, link = "Marketplace"} .. '</span>'; end
            CraftTableRow = CraftTableRow .. "<td>" .. RecipeIngredients .. "</td>";
            local CraftTime = tonumber(RecipeData.CraftTime)
			CraftTableRow = CraftTableRow .. "<td><span>" .. p.CraftTime(CraftTime) .. "</span></td>";
			CraftTableRow = CraftTableRow .. "<td><span>" .. RecipeData.LaborInCalories .. "</span></td>";

			CraftTableRow = CraftTableRow .. "<td>" .. p.RecipeRequiredSkill(RecipeData.RequiredSkill) .. "</td>";
			CraftTableRow = CraftTableRow .. "<td><span>" .. RecipeData.Experience .. "</span></td>";

            CraftTable = CraftTable .. "<tr>" ..CraftTableRow .. "</tr>";
            end
        end
        CraftTable = CraftTable .. "</table>";  
    end
    return CraftTable
end

function p.CraftTime(TimeInSeconds)
    local CraftTime = "";
    local Minutes = 0;
    local Seconds = 0;
    if (TimeInSeconds >= 60) then Minutes = math.floor(TimeInSeconds / 60); Seconds = TimeInSeconds - Minutes * 60; else Seconds = TimeInSeconds; end
    if (Minutes <10) then CraftTime = "0" .. Minutes .. ":" else CraftTime = Minutes .. ":" end
    if (Seconds < 10) then CraftTime = CraftTime .. "0" end
    CraftTime = "00:" .. CraftTime .. Seconds;
    return CraftTime
end

function p.RecipeRequiredSkill(SkillDataString)
	local SkillCell = ""
	local SkillData = Utils.StringListToArray(SkillDataString)
	local StringCount = 1
	local SkillsData = mw.loadData('Module:SkillData')
	
	local SkillName = SkillData[1]
	local SkillLevel = SkillData[2]

	if ((SkillName == "") or (SkillName == "nil")) then SkillName = 'None' end
	if (SkillName == "None") then SkillCell = IconUtils.main{ name = Utils.Translate("None"), id = 'NoSkillLabor', size = 48, style = 2 } else SkillCell = IconUtils.main{ name = SkillsData.skills[SkillName].Name[Lang], id = SkillsData.skills[SkillName].SkillID, size = 48, style = 2, link = SkillsData.skills[SkillName].Name[Lang]} .. " " .. SkillLevel end
	
	return SkillCell
end

function p.CraftingTableRecipes(ItemName)
    local Recipes = ""
    for RecipeName,RecipeData in pairs(RecipesData.recipes) do
            if RecipeData.CraftingTable == ItemName then
                if (Recipes == "") then Recipes = Recipes .. RecipeName else Recipes = Recipes .. "," .. RecipeName end
            end
    end
           
    return Recipes
end

return p