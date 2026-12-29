local p = {}

local Utils = require('Module:Utils')
local IconUtils = require('Module:IconUtils')
local ListUtils = require('Module:ListUtils')
local Lang = Utils.WikiLang
local Debug = Utils.WikiDebug

function p.WorldObjectModule(ItemName)
    local WorldObjectData = mw.loadData( "Module:WorldObjectData" )
    local WorldObject = WorldObjectData.WorldObjects[ItemName]
    local WikiText = ''

	local WorldObjectComponents = Utils.DecodeWorldObjectComponents(WorldObject['Components'])

    if WorldObjectComponents["Crafting"] == true then WikiText = WikiText .. p.CraftingComponentModule(ItemName) end
    if WorldObjectComponents["ForSale"] == true then WikiText = WikiText .. p.ForSaleComponentModule(ItemName) end
    if WorldObjectComponents["Housing"] == true then WikiText = WikiText .. p.HousingComponentModule(ItemName) end
    if WorldObjectComponents["Bed"] == true then WikiText = WikiText .. p.BedComponentModule(ItemName) end
    if WorldObjectComponents["Mint"] == true then WikiText = WikiText .. p.MintComponentModule(ItemName) end
    
	
    return WikiText
end

function p.CraftingComponentModule(ItemName)
    local WikiText = ''
    local RecipeUtils = require('Module:RecipeUtils')
    local CraftingTableRecipes = RecipeUtils.CraftingTableRecipes(ItemName)
	if (CraftingTableRecipes ~= "") then
		WikiText = WikiText .. '<h3>' .. Utils.Translate("Crafting") .. '</h3>'
		WikiText =  WikiText .. RecipeUtils.CraftTable(CraftingTableRecipes);
	end
	
    return WikiText
end

function p.ForSaleComponentModule(ItemName)
    local WikiText = ''
    WikiText = WikiText .. '<h3>For Sale</h3>'
    return WikiText
end

function p.HousingComponentModule(ItemName)
    local WikiText = ''
    return WikiText
end

function p.BedComponentModule(ItemName)
    local WikiText = ''
    WikiText = WikiText .. '<h3>' .. Utils.Translate("Bed") .. '</h3>'
    return WikiText
end

function p.MintComponentModule(ItemName)
    local WikiText = ''
    WikiText = WikiText .. '<h3>' .. Utils.Translate("Mint") .. '</h3>'
    return WikiText
end

function p.ItemDetailsModule(Item)
	local WikiText = ''
	local CarriedText = ''
	if (Item.Carried == true) then CarriedText = "Hands" else CarriedText = "Backpack" end
	WikiText = WikiText .. '<div class="row gy-2 gx-4">'
	WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Weight") .. ': ' .. Utils.Weight(Item.Weight) .. '</div>'
	WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Tier") .. ': ' .. Item.Tier .. '</div>'
	WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Carried") .. ': ' .. CarriedText .. '</div>'
	WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Stack Size") .. ': ' .. Item.MaxStackSize .. '</div>'
	WikiText = WikiText .. '</div>'

	return WikiText
end

function p.FoodDetailsModule(ItemName)
    local WikiText = ''
    local FoodData = mw.loadData( "Module:FoodData" )
    local FoodItem = FoodData.foods[ItemName]
	WikiText = WikiText .. '<div class="row gy-2 gx-4">'
    WikiText = WikiText .. '<div class="col-auto"><h3>' .. Utils.Translate("Food") .. '</h3></div>'
    WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Calories") .. ': ' .. FoodItem.Calories .. '</div>'
    WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Protein") .. ': ' .. FoodItem.Protein .. '</div>'
    WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Carbs") .. ': ' .. FoodItem.Carbs .. '</div>'
    WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Fat") .. ': ' .. FoodItem.Fat .. '</div>'
    WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Vitamins") .. ': ' .. FoodItem.Vitamins .. '</div>'
    WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Shelf Life") .. ': ' .. Utils.FoodsShelfLife(FoodItem.ShelfLife) .. '</div>'
	WikiText = WikiText .. '</div>'

    return WikiText
end

function p.ClothingDetailsModule(ItemName)
	local WikiText = ''
	local ClothingData = mw.loadData( "Module:ClothingData" )
    local ClothingItem = ClothingData.clothing[ItemName]
	local ClothingAvatarCreaterAccess = ''
	local ClothingBonuses = ''
	if (ClothingItem.StartClothing == true) then  ClothingAvatarCreaterAccess =  Utils.Translate("Yes") else ClothingAvatarCreaterAccess =  Utils.Translate("No") end
	
	for Bname,Bdata in pairs(ClothingItem.FlatStats) do
		ClothingBonuses = ClothingBonuses .. Bname .. ': ' .. Bdata .. ';  '
    end

	WikiText = WikiText .. '<div class="row gy-2 gx-4">'
	WikiText = WikiText .. '<div class="col-auto"><h3>' .. Utils.Translate("Clothing") .. '</h3></div>'
	WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Avatar Slot") .. ': ' .. ClothingItem.AvatarSlot .. '</div>'
	WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Access in the avatar creator") .. ': ' .. ClothingAvatarCreaterAccess .. '</div>'
	WikiText = WikiText .. '<div class="col-auto">' .. Utils.Translate("Bonuses") .. ': ' .. ClothingBonuses .. '</div>'
	WikiText = WikiText .. '</div>'
    
    return WikiText
end	

function p.FoodListDetails()
	local WikiText = ''
	local TableHeader = ''
    local FoodData = mw.loadData( "Module:FoodData" )
    local FoodList = FoodData.foods
    
    -- Create the header of the table
	TableHeader = '<table class="table table-striped table-bordered sortable"><tr class="table-dark">' 
	TableHeader = TableHeader .. '<th>Food</th>'
	TableHeader = TableHeader .. '<th>Carbs</th>'
	TableHeader = TableHeader .. '<th>Protein</th>'
	TableHeader = TableHeader .. '<th>Fat</th>'
	TableHeader = TableHeader .. '<th>Vitamins</th>'
	TableHeader = TableHeader .. '<th>Nutrition</th>'
	TableHeader = TableHeader .. '<th>Shelf Life</th>'
	TableHeader = TableHeader .. '<th>Calories</th>'
	TableHeader = TableHeader .. '<th>Density</th>'
	TableHeader = TableHeader .. '<th>SP value</th>'
	
	WikiText = TableHeader
    
    for FoodName,FoodData in pairs(FoodList) do
		local TableRow = ''
		local Nutrition = FoodData.Carbs + FoodData.Protein + FoodData.Fat + FoodData.Vitamins
		local Calories = FoodData.Calories
		local Density = (Nutrition / Calories) * 100
		local ShelfLife = Utils.FoodsShelfLife(FoodData.ShelfLife)
		local SP = Nutrition * Calories
		
    	TableRow = TableRow .. '<tr>'
    	TableRow = TableRow .. '<td>[[' .. FoodName .. ']] </td>'
    	TableRow = TableRow .. '<td>' .. FoodData.Carbs .. ' </td>'
    	TableRow = TableRow .. '<td>' .. FoodData.Protein .. ' </td>'
    	TableRow = TableRow .. '<td>' .. FoodData.Fat .. ' </td>'
    	TableRow = TableRow .. '<td>' .. FoodData.Vitamins .. ' </td>'
    	TableRow = TableRow .. '<td>' .. Nutrition .. ' </td>'
    	TableRow = TableRow .. '<td>' .. ShelfLife .. ' </td>'
    	TableRow = TableRow .. '<td>' .. Calories .. ' </td>'
    	TableRow = TableRow .. '<td>' .. Density .. ' </td>'
    	TableRow = TableRow .. '<td>' .. SP .. ' </td>'
    	TableRow = TableRow .. '</tr>'
    	
    	WikiText = WikiText .. TableRow
    end
    
    WikiText = WikiText .. ' </table>'
    
    return WikiText
end

function p.PlantList()
	local WikiText = ''
	local TableHeader = ''
    local PlantData = mw.loadData( "Module:PlantData" )
    local PlantList = PlantData.plants
    
    -- Create the header of the table
	TableHeader = '<table class="table table-striped table-bordered sortable"><tr class="table-dark">'
	TableHeader = TableHeader .. '<tr class="table-dark">'
	TableHeader = TableHeader .. '<th rowspan="2">Plant</th>'
	TableHeader = TableHeader .. '<th rowspan="2">Habitat</th>'
	TableHeader = TableHeader .. '<th rowspan="2">Maturity Age<br>(Hours)</th>'
	TableHeader = TableHeader .. '<th colspan="4">Temperature (<sup>o</sup>C)</th>'
	TableHeader = TableHeader .. '<th colspan="4">Moisture (%)</th>'
	TableHeader = TableHeader .. '<th colspan="4">Water (%)</th>'
	TableHeader = TableHeader .. '<th colspan="2">Pollution (%)</th>'
	TableHeader = TableHeader .. '</tr>'
	
	TableHeader = TableHeader .. '<tr class="table-dark">'
	TableHeader = TableHeader .. '<th>Extreme<br>Min</th>'
	TableHeader = TableHeader .. '<th>Ideal<br>Min</th>'
	TableHeader = TableHeader .. '<th>Ideal<br>Max</th>'
	TableHeader = TableHeader .. '<th>Extreme<br>Max</th>'
	TableHeader = TableHeader .. '<th>Extreme<br>Min</th>'
	TableHeader = TableHeader .. '<th>Ideal<br>Min</th>'
	TableHeader = TableHeader .. '<th>Ideal<br>Max</th>'
	TableHeader = TableHeader .. '<th>Extreme<br>Max</th>'
	TableHeader = TableHeader .. '<th>Extreme<br>Min</th>'
	TableHeader = TableHeader .. '<th>Ideal<br>Min</th>'
	TableHeader = TableHeader .. '<th>Ideal<br>Max</th>'
	TableHeader = TableHeader .. '<th>Extreme<br>Max</th>'
	TableHeader = TableHeader .. '<th>Min</th>'
	TableHeader = TableHeader .. '<th>Max</th>'
	TableHeader = TableHeader .. '</tr>'
	
	WikiText = TableHeader
    
    for PlantName,PlantData in pairs(PlantList) do
		local TableRow = ''
		local Habitat = ''
		if (PlantData.WaterPlant == true) then Habitat = 'Water' else Habitat = 'Land' end
		
    	TableRow = TableRow .. '<tr>'
    	TableRow = TableRow .. '<td>[[' .. PlantData.Name[Lang] .. ']] </td>'
     	TableRow = TableRow .. '<td>' .. Habitat .. ' </td>'
     	TableRow = TableRow .. '<td>' .. PlantData.MaturityAgeDays * 24 .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.ExtremeTemperatureRangeMin .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.IdealTemperatureRangeMin .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.IdealTemperatureRangeMax .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.ExtremeTemperatureRangeMax .. ' </td>'
 
     	TableRow = TableRow .. '<td>' .. PlantData.ExtremeMoistureRangeMin .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.IdealMoistureRangeMin .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.IdealMoistureRangeMax .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.ExtremeMoistureRangeMax .. ' </td>'
    	
    	TableRow = TableRow .. '<td>' .. PlantData.ExtremeWaterRangeMin .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.IdealWaterRangeMin .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.IdealWaterRangeMax .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.ExtremeWaterRangeMax .. ' </td>'

    	TableRow = TableRow .. '<td>' .. PlantData.PollutionDensityMin .. ' </td>'
    	TableRow = TableRow .. '<td>' .. PlantData.PollutionDensityMax .. ' </td>'
    	TableRow = TableRow .. '</tr>'
    	
    	WikiText = WikiText .. TableRow
    end 
    
    return WikiText
end

function p.TreeList()
	local WikiText = ''
	local TableHeader = ''
    local TreeData = mw.loadData( "Module:TreeData" )
    local TreeList = TreeData.trees

    -- Create the header of the table
	TableHeader = '<table class="table table-striped table-bordered sortable"><tr class="table-dark">'
    TableHeader = TableHeader .. '<tr class="table-dark">'
	TableHeader = TableHeader .. '<th>' .. Utils.Translate("Tree") ..'</th>'
	TableHeader = TableHeader .. '<th>Growth Time</th>'
	TableHeader = TableHeader .. '<th>Max Yield</th>'
	TableHeader = TableHeader .. '<th>Yield Per Day</th>'
	TableHeader = TableHeader .. '<th>CO2</th>'
	TableHeader = TableHeader .. '</tr>'
    
    WikiText = TableHeader
    
    for TreeName,TreeData in pairs(TreeList) do
		local TableRow = ''
    
    	TableRow = TableRow .. '<tr>'
    	TableRow = TableRow .. '<td>[[' .. TreeData.Name[Lang] .. ']] </td>'
    	if tonumber(TreeData.MaturityAgeDays) > 10 then TableRow = TableRow .. '<td>' .. Utils.Translate("None") ..' </td>' else TableRow = TableRow .. '<td>' .. TreeData.MaturityAgeDays .. ' </td>' end
    	TableRow = TableRow .. '<td>' .. TreeData.ResourceMax .. ' </td>'
    	if tonumber(TreeData.MaturityAgeDays) > 10 then TableRow = TableRow .. '<td>' .. Utils.Translate("None") ..' </td>' else TableRow = TableRow .. '<td>' .. TreeData.ResourceMax / TreeData.MaturityAgeDays .. ' </td>' end
    	TableRow = TableRow .. '<td>' .. TreeData.CO2TonsPerDay .. ' </td>'
    	TableRow = TableRow .. '</tr>'
    
    	WikiText = WikiText .. TableRow
    end
    
    return WikiText
end

function p.FoodSourceList(AnimalFood)
    local WikiText = ''


	
	return WikiText
end

function p.SalvageCost(Item)
    local WikiText = 'None'
	local SCText = ''
	local SCCount = 0
	local SC = Item.SalvageCost
	local ItemsData = mw.loadData( "Module:ItemData" )
	-- what each material is sorted into, what its lost share becomes, the Recycler's efficiency and the share
	-- of an ingredient's salvage value that becomes recipe waste (Module:RecyclingUtils)
	local Recycling = require('Module:RecyclingUtils')
	local Materials = Recycling.materials
	local Efficiency = Recycling.machines['Recycler'].Efficiency
	local Gives, GiveOrder, Waste, Residues = {}, {}, {}, {}
	local function Add(Name, Amount)
		if not Gives[Name] then Gives[Name] = 0 table.insert(GiveOrder, Name) end
		Gives[Name] = Gives[Name] + Amount
	end
	local function Num(x) return (string.format('%.3g', x)) end
	
	for _, name in ipairs(ListUtils.SortedKeys(SC)) do
		local amount = SC[name]
		SCCount = SCCount + 1
		-- a material is shown as the item it is sorted into, as in the game (e.g. Trash as Garbage)
		local Material = Materials[name]
		local SCName = Material and Material.Item or name
		local SCItem = ItemsData.items[SCName]
		if SCItem then
			SCText = SCText .. '<span style="display: inline-block;">' .. IconUtils.main{ name = SCItem.Name[Lang], id = Material and Material.ItemID or SCItem.ID, size = 48, style = 5, link = SCItem.Name[Lang], border = 'yellow', count = amount } .. '</span>'
		else
			SCText = SCText .. '<span style="display: inline-block;">' .. name .. ' ×' .. amount .. '</span>'
		end
		local Amount = tonumber(amount) or 0
		if Material and Material.Residue then
			Add(SCName, Amount * Efficiency)
			table.insert(Residues, { Material.Residue, Amount * (1 - Efficiency) })
		else
			Add(SCName, Amount)
		end
		if Recycling.CraftWasteRatio then
			table.insert(Waste, Num(Amount * Recycling.CraftWasteRatio * 100) .. ' % of a block of [[' .. SCName .. ']]')
		end
	end
	
	-- the residues (lost shares) after the recovered materials
	for _, Residue in ipairs(Residues) do Add(Residue[1], Residue[2]) end
	
	if (SCCount > 0) then
		WikiText = SCText
		if Lang == 'English' then
			local GiveList = {}
			for _, Name in ipairs(GiveOrder) do table.insert(GiveList, Num(Gives[Name]) .. ' [[' .. Name .. ']]') end
			WikiText = WikiText .. '<p><small>The amounts are in blocks. In a [[Recycler]], one item becomes garbage with ' .. mw.text.listToText(GiveList)
				.. ', which still has to be sorted (see [[Waste Management|recycling]]).'
			if #Waste > 0 then
				WikiText = WikiText .. ' Used in a recipe, one item adds ' .. mw.text.listToText(Waste) .. ' to the waste of the recipe (see [[Waste Management|crafting waste]]).'
			end
			WikiText = WikiText .. '</small></p>'
		end
	end
	
	return WikiText
end

return p