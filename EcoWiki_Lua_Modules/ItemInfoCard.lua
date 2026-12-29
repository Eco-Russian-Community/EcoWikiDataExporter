local p = {}

local Utils = require('Module:Utils')
local RecipeUtils = require('Module:RecipeUtils')
local IconUtils = require('Module:IconUtils')
local InfoCardUtils = require('Module:InfoCardUtils')

local Lang = Utils.WikiLang
local Debug = Utils.WikiDebug

function p.main(frame)
	local DebugStart = os.clock()
	local PageName = frame.args[1]
	local ItemName
	if (Lang == 'English') then ItemName = PageName else ItemName = Utils.ItemSearch(PageName) end
	local ItemData = mw.loadData( "Module:ItemData" )
    local Item = ItemData.items[ItemName]
	if not Item then return '<div class="alert alert-warning">"' .. PageName .. '" is not in the current game data.</div>' end
	local ItemTypes = Utils.DecodeItemTypes(Item['Types'])
	local WikiText =''
	local DebugText =''
	
	WikiText =  WikiText ..'__NOTOC__'
	DebugText =  DebugText ..'Page name get test: ' .. PageName ..'</br>'
	DebugText =  DebugText ..'Item name get test: ' .. ItemName ..'</br>'
	
	WikiText =  WikiText .. '<div class="row gy-4 gx-5"><div class="col-md-6">'
	
	WikiText =  WikiText .. '</div>'
	WikiText =  WikiText ..'<div class="col-md-6"><div class="card border-primary"><div class="card-body">'
    WikiText =  WikiText ..'<h2 class="card-title fs-40">' .. IconUtils.main{name = Item.Name[Lang], id = Item.ID , size = 48, style = 1} .. '  ' .. Item.Name[Lang] .. '</h2>'
	WikiText =  WikiText ..'<p class="col-lg-10 card-text">' .. Item.Description[Lang] .. '</p>'
	
	WikiText =  WikiText ..'</div></div></div></div>'

	WikiText = WikiText .. InfoCardUtils.ItemDetailsModule(Item)

	if (ItemTypes['Food'] == true) then WikiText =  WikiText .. InfoCardUtils.FoodDetailsModule(ItemName) end
	if (ItemTypes['Clothing'] == true) then WikiText =  WikiText .. InfoCardUtils.ClothingDetailsModule(ItemName) end

	local SalvageCost = InfoCardUtils.SalvageCost(Item)
	if (SalvageCost ~= "None") then
		WikiText =  WikiText .. '<h3>' .. Utils.Translate("When Recycled") .. ':</h3>';
		WikiText =  WikiText .. SalvageCost;
	end

	local RecipeItemCraft = RecipeUtils.ItemCraft(ItemName)
	if (RecipeItemCraft ~= "") then
		WikiText =  WikiText .. '<h3>' .. Utils.Translate("Crafted At") .. ':</h3>';
		WikiText =  WikiText .. RecipeUtils.CraftTable(RecipeItemCraft);
	end
	
	local RecipeItemIngredient = RecipeUtils.ItemIngredient(ItemName)
	if (RecipeItemIngredient ~= "") then
		WikiText =  WikiText .. '<h3>' .. Utils.Translate("Used in") .. ':</h3>';
		WikiText =  WikiText .. RecipeUtils.CraftTable(RecipeItemIngredient)
	end
	
	local ItemTagList = Utils.ItemTags(Item.Tags);
	if (ItemTagList ~= "") then
		WikiText =  WikiText .. '<h3>' .. Utils.Translate("Tags Applying to") .. ':</h3>';
		WikiText =  WikiText .. ItemTagList
	end
	
	local RecipeTagsIngredient = RecipeUtils.TagsIngredient(Item.Tags)
	if (RecipeTagsIngredient ~= "") then
		WikiText =  WikiText .. '<h3>Used as Tag item in:</h3>';
		WikiText =  WikiText .. RecipeUtils.CraftTable(RecipeTagsIngredient)
	end
	
	if (ItemTypes['WorldObject'] == true) then WikiText =  WikiText .. InfoCardUtils.WorldObjectModule(ItemName) end
	
	WikiText =  WikiText .. '<h3>How to use the icon:</h3>'
	WikiText =  WikiText .. '<p>The icon of ' .. Item.Name[Lang] .. ' can be used on any sign that has a text component, including on [[Vehicles]]:</br>'
	WikiText =  WikiText .. 'Icon with background: <icon name="' .. Item.ID .. '"></br>'
	WikiText =  WikiText .. 'Icon without background: <icon name="' .. Item.ID .. '" type="nobg"></p>'

	if (Lang ~= 'English') then WikiText =  WikiText .. '[[en:' .. Item.Name.English .. ']]' end
	if (Lang ~= 'Russian') then WikiText =  WikiText .. '[[ru:' .. Item.Name.Russian .. ']]' end
	if (Lang ~= 'German') then WikiText =  WikiText .. '[[de:' .. Item.Name.German .. ']]' end
	if (Lang ~= 'French') then WikiText =  WikiText .. '[[fr:' .. Item.Name.French .. ']]' end
	if (Lang ~= 'Japanese') then WikiText =  WikiText .. '[[ja:' .. Item.Name.Japanese .. ']]' end
	
	if (Item.Hidden == true) then WikiText =  Utils.Mbox("info", Utils.Translate("This item is hidden"), "primary", "black") .. WikiText end

	local descriptionpage = Item.Name[Lang] .. " - " .. Item.Description[Lang]
	WikiText =  WikiText .. frame:callParserFunction{ name = '#description2', args = { descriptionpage }}
	
	local DebugEnd = os.clock()
	DebugText =  DebugText ..'Time run: ' .. DebugEnd - DebugStart ..'</br>'
	if (Debug == true) then WikiText =  WikiText .. '<div class="lua-debug-info">' .. DebugText .. '</div>' end
	
	return WikiText
end

return p