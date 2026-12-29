local p = {}

local Utils = require('Module:Utils')
local IconUtils = require('Module:IconUtils')
local InfoCardUtils = require('Module:InfoCardUtils')

local Lang = Utils.WikiLang
local Debug = Utils.WikiDebug

function p.main(frame)
	local DebugStart = os.clock()
	local PageName = frame.args[1]
	local TreeName
	if (Lang == 'English') then TreeName = PageName else TreeName = Utils.TreeSearch(PageName) end
	local TreeData = mw.loadData( "Module:TreeData" )
    local Tree = TreeData.trees[TreeName]
	if not Tree then return '<div class="alert alert-warning">"' .. PageName .. '" is not in the current game data.</div>' end
	local WikiText =''
	local DebugText =''
	
	WikiText =  WikiText ..'__NOTOC__'
	DebugText =  DebugText ..'Page name get test: ' .. PageName ..'</br>'
	DebugText =  DebugText ..'Tree name get test: ' .. TreeName ..'</br>'
	



	
	if (Lang ~= 'English') then WikiText =  WikiText .. '[[en:' .. Tree.Name.English .. ']]' end
	if (Lang ~= 'Russian') then WikiText =  WikiText .. '[[ru:' .. Tree.Name.Russian .. ']]' end
	if (Lang ~= 'German') then WikiText =  WikiText .. '[[de:' .. Tree.Name.German .. ']]' end
	if (Lang ~= 'French') then WikiText =  WikiText .. '[[fr:' .. Tree.Name.French .. ']]' end
	if (Lang ~= 'Japanese') then WikiText =  WikiText .. '[[ja:' .. Tree.Name.Japanese .. ']]' end
	
	local descriptionpage = Tree.Name[Lang] .. " - it is Tree."
	WikiText =  WikiText .. frame:callParserFunction{ name = '#description2', args = { descriptionpage }}
	WikiText =  WikiText .. frame:callParserFunction{ name = '#setmainimage', args = { TreeName .. "_Tree.jpg" }}
	
	local DebugEnd = os.clock()
	DebugText =  DebugText ..'Time run: ' .. DebugEnd - DebugStart ..'</br>'
	if (Debug == true) then WikiText =  WikiText .. '<div class="lua-debug-info">' .. DebugText .. '</div>' end
	
	return WikiText
end

return p
