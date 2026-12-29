local p = {}
local Utils = require('Module:Utils')
local IconUtils = require('Module:IconUtils')
local InfoCardUtils = require('Module:InfoCardUtils')
local Lang = Utils.WikiLang
local Debug = Utils.WikiDebug

function p.main(frame)
	local DebugStart = os.clock()
	local PageName = frame.args[1]
	local AnimalName
	if (Lang == 'English') then AnimalName = PageName else AnimalName = Utils.AnimalSearch(PageName) end
	local AnimalData = mw.loadData( "Module:AnimalData" )
    local Animal = AnimalData.animals[AnimalName]
	if not Animal then return '<div class="alert alert-warning">"' .. PageName .. '" is not in the current game data.</div>' end
	local WikiText =''
	local DebugText =''
	
	WikiText =  WikiText ..'__NOTOC__'
	DebugText =  DebugText ..'page name get test: ' .. PageName ..'</br>'
	DebugText =  DebugText ..'Animal name get test: ' .. AnimalName ..'</br>'
	
	WikiText =  WikiText .. '<div class="row gy-4 gx-5"><div class="col-md-6">'
	local GalleryImagesList = AnimalName .. "_Animal.jpg|" .. AnimalName .."\n" .. AnimalName .. "_Animal.jpg"
	WikiText =  WikiText .. frame:callParserFunction{ name = '#tag:gallery', args = { mode = 'slideshow', widths = '100%', ''.. GalleryImagesList .. '' , showthumbnails = 'true'} }
	WikiText =  WikiText .. '</div>'
	WikiText =  WikiText ..'<div class="col-md-6"><div class="card border-primary"><div class="card-body">'
    WikiText =  WikiText ..'<h2 class="card-title fs-40">' .. IconUtils.main{name = Animal.Name[Lang], id = Animal.ID , size = 48, style = 1} .. '  ' .. Animal.Name[Lang] .. '</h2>'
	-- the fish and the jellyfish have no description in the game: it is "None" in Animals.json
	local Description = ''
	if (Animal.Description and Animal.Description.English ~= 'None') then Description = Animal.Description[Lang] end
	WikiText =  WikiText ..'<p class="col-lg-10 card-text">' .. Description .. '</p>'
	WikiText =  WikiText .. '<table class="table table-striped table-bordered w-80"><tr class="thead-dark">';
	WikiText =  WikiText .. '<th>' .. Utils.Translate("Name") .. '</th><th>' .. Utils.Translate("Value") .. '</th>'
	
	WikiText =  WikiText .. '</table>'
	WikiText =  WikiText ..'</div></div></div></div>'
	
	---Food
	local FoodSourceList = InfoCardUtils.FoodSourceList(Animal.Food)
	if (FoodSourceList ~= '' ) then 
		WikiText = WikiText .. '<h3>' .. Utils.Translate("Food") .. '</h3>'
		WikiText = WikiText .. FoodSourceList
	end

	if (Lang ~= 'English') then WikiText =  WikiText .. '[[en:' .. Animal.Name.English .. ']]' end
	if (Lang ~= 'Russian') then WikiText =  WikiText .. '[[ru:' .. Animal.Name.Russian .. ']]' end
	if (Lang ~= 'German') then WikiText =  WikiText .. '[[de:' .. Animal.Name.German .. ']]' end
	if (Lang ~= 'French') then WikiText =  WikiText .. '[[fr:' .. Animal.Name.French .. ']]' end
	if (Lang ~= 'Japanese') then WikiText =  WikiText .. '[[ja:' .. Animal.Name.Japanese .. ']]' end

	local descriptionpage = Animal.Name[Lang] .. " - " .. Description
	if (Description ~= '') then WikiText =  WikiText .. frame:callParserFunction{ name = '#description2', args = { descriptionpage }} end

	---WikiText =  WikiText .. Utils.checkImage(AnimalName .. '_Animal.jpg')
	
	local DebugEnd = os.clock()
	DebugText =  DebugText ..'Time run: ' .. DebugEnd - DebugStart ..'</br>'
	if (Debug == true) then WikiText =  WikiText .. '<div class="lua-debug-info">' .. DebugText .. '</div>' end
	
	return WikiText
end

return p