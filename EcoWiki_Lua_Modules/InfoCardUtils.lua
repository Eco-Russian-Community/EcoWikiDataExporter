local p = {}

local Utils = require('Module:Utils')
local IconUtils = require('Module:IconUtils')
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
    local TagData = mw.loadData( "Module:TagData" )
    local ItemData = mw.loadData( "Module:ItemData" )
    local CurrencyTag = assert(TagData.tags["Currency"], "Error: TagData.tags.Currency")
    local CurrencyItemList = assert(CurrencyTag.Items, "Error: TagData.tags.Currency.Items")
    local Items = assert(ItemData.items, "Error: ItemData.items")

    WikiText = WikiText .. '<h3>' .. Utils.Translate("Mint") .. '</h3>'
    WikiText = WikiText .. '<div class="row">'

    for Count, IName in pairs(CurrencyItemList) do
        local Item = assert(Items[IName], "Error: item '" .. IName .. "' not found in ItemData")
        if Item.Hidden ~= true then
            local ItemName = Item.Name[Lang]
            WikiText = WikiText .. '<div class="col-lg-3">'
            WikiText = WikiText .. IconUtils.main{ name = ItemName, id = Item.ID, size = 128, style = 4, link = ItemName }
            WikiText = WikiText .. '</div>\n'
        end
    end

    WikiText = WikiText .. '</div>'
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
	
	for name, amount in pairs(SC) do
    	SCCount = SCCount + 1
		local SCItem = ItemsData.items[name]
		SCText = SCText .. '<span style="display: inline-block;">' .. IconUtils.main{ name = SCItem.Name[Lang], id = SCItem.ID, size = 48, style = 5, link = SCItem.Name[Lang], border = 'yellow', count = amount } .. '</span>'
	end
	if (SCCount > 0) then WikiText = SCText end

	return WikiText
end

return p