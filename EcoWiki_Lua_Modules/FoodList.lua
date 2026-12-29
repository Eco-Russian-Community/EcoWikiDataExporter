-- List of the foods, one tab for each specialty (page List of Foods): {{#invoke:FoodList|main}}
-- One table only with the start of the name of its tab: {{#invoke:FoodList|main|harvested}}
-- Table of the specialties that make food (page Food): {{#invoke:FoodList|Stations}}
-- Data: Food.json, Items.json, Recipes.json, Skills.json
local p = {}

local Utils = require('Module:Utils')
local ListUtils = require('Module:ListUtils')
local Lang = Utils.WikiLang

-- Where a food is made, by specialty: { { Skill, Level (the lowest), Tables }, ... } sorted by specialty
local function MadeBySkill(ItemName)
	local BySkill, List = {}, {}
	for _, Made in ipairs(ListUtils.MadeBy(ItemName)) do
		if Made.Skill then
			local Entry = BySkill[Made.Skill]
			if not Entry then
				Entry = { Skill = Made.Skill, Level = Made.Level, Tables = {}, Seen = {} }
				BySkill[Made.Skill] = Entry
				table.insert(List, Entry)
			end
			Entry.Level = math.min(Entry.Level, Made.Level)
			if Made.Table and Made.Table ~= 'nil' and not Entry.Seen[Made.Table] then
				Entry.Seen[Made.Table] = true
				table.insert(Entry.Tables, Made.Table)
			end
		end
	end
	for _, Entry in ipairs(List) do table.sort(Entry.Tables) end
	table.sort(List, function(A, B) return A.Skill < B.Skill end)
	return List
end

local function Links(Names)
	local List = {}
	for _, Name in ipairs(Names) do table.insert(List, '[[' .. Name .. ']]') end
	return table.concat(List, ', ')
end

-- Tabs of the list (Harvested, then each specialty that makes at least two foods: starting specialties first, then by tier and name)
-- and the foods that each specialty makes. The seeds are edible but made to be planted, so they are left out.
local function FoodSources()
	local Foods = mw.loadData( "Module:FoodData" ).foods
	local Skills = mw.loadData( "Module:SkillData" ).skills
	local BySkill = {}
	for _, FoodName in ipairs(ListUtils.SortedKeys(Foods)) do
		if not ListUtils.ItemTags(FoodName)['Seeds'] then
			for _, Made in ipairs(MadeBySkill(FoodName)) do
				BySkill[Made.Skill] = BySkill[Made.Skill] or {}
				table.insert(BySkill[Made.Skill], { Name = FoodName, Level = Made.Level, Tables = Made.Tables })
			end
		end
	end
	local Tabs = {}
	for Skill, List in pairs(BySkill) do
		if #List >= 2 then table.insert(Tabs, Skill) end
	end
	local function Start(Skill) return (Skills[Skill] and Skills[Skill].PlayerDefaultSkill == true) and 0 or 1 end
	local function Tier(Skill) return tonumber(Skills[Skill] and Skills[Skill].Tier) or 99 end
	table.sort(Tabs, function(A, B)
		if Start(A) ~= Start(B) then return Start(A) < Start(B) end
		if Tier(A) ~= Tier(B) then return Tier(A) < Tier(B) end
		return A < B
	end)
	table.insert(Tabs, 1, 'Harvested')
	return Tabs, BySkill
end

local function IsHarvested(FoodName)
	local Tags = ListUtils.ItemTags(FoodName)
	return Tags['Crop'] == true or Tags['Harvestable'] == true
end

function p.main(frame)
	local FoodList = mw.loadData( "Module:FoodData" ).foods
	local ItemData = mw.loadData( "Module:ItemData" ).items
	local Part = ListUtils.ListPart(frame)
	local Tabs, BySkill = FoodSources()

	-- 259200 seconds -> "3 days"
	local function ShelfLife(Seconds)
		local Hours = (tonumber(Seconds) or 0) / 3600
		if Hours > 0 and Hours % 24 == 0 then return (Hours / 24) .. (Hours == 24 and ' day' or ' days') end
		return math.floor(Hours * 10 + 0.5) / 10 .. ' h'
	end

	-- the foods of a tab: harvested from plants, or made by a specialty (with its tables), by name
	local function TabFoods(Tab)
		local List = {}
		if Tab == 'Harvested' then
			for _, FoodName in ipairs(ListUtils.SortedKeys(FoodList)) do
				if IsHarvested(FoodName) then table.insert(List, { Name = FoodName }) end
			end
		else
			for _, Entry in ipairs(BySkill[Tab] or {}) do table.insert(List, Entry) end
		end
		table.sort(List, function(A, B) return A.Name < B.Name end)
		return List
	end

	-- where else a harvested food is made (e.g. Heart Of Palm at the Fiber Scutching Station)
	local function AlsoMade(FoodName)
		local List = {}
		for _, Made in ipairs(MadeBySkill(FoodName)) do
			table.insert(List, Links(Made.Tables) .. ' <small>([[' .. Made.Skill .. ']])</small>')
		end
		return #List > 0 and table.concat(List, '<br>') or '—'
	end

	local function FoodTable(Tab)
		local Harvest = (Tab == 'Harvested')
		local WikiText = '<table class="table table-striped table-bordered sortable">'
		WikiText = WikiText .. '<tr class="table-dark"><th>' .. Utils.Translate("Food") .. '</th>'
		if not Harvest then WikiText = WikiText .. '<th class="unsortable">Made At</th>' end
		WikiText = WikiText .. '<th>' .. Utils.Translate("Calories") .. '</th><th>' .. Utils.Translate("Carbs") .. '</th><th>' .. Utils.Translate("Protein") .. '</th>'
		WikiText = WikiText .. '<th>' .. Utils.Translate("Fat") .. '</th><th>' .. Utils.Translate("Vitamins") .. '</th>'
		WikiText = WikiText .. '<th><abbr title="Carbs + protein + fat + vitamins">Total</abbr></th><th>' .. Utils.Translate("Shelf Life") .. '</th>'
		if Harvest then WikiText = WikiText .. '<th class="unsortable">Also Made At</th>' end
		WikiText = WikiText .. '</tr>'
		for _, Entry in ipairs(TabFoods(Tab)) do
			local Food = FoodList[Entry.Name]
			local Item = ItemData[Entry.Name]
			local Name = Item and Item.Name[Lang] or Entry.Name
			local Total = Food.Carbs + Food.Protein + Food.Fat + Food.Vitamins
			local TableRow = '<tr>'
			TableRow = TableRow .. '<td data-sort-value="' .. Name .. '">' .. (Item and ListUtils.NameWithIcon(Name, Item.ID) or ('[[' .. Entry.Name .. ']]')) .. '</td>'
			if not Harvest then TableRow = TableRow .. '<td>' .. Links(Entry.Tables) .. '</td>' end
			TableRow = TableRow .. '<td>' .. Food.Calories .. '</td>'
			TableRow = TableRow .. '<td>' .. Food.Carbs .. '</td>'
			TableRow = TableRow .. '<td>' .. Food.Protein .. '</td>'
			TableRow = TableRow .. '<td>' .. Food.Fat .. '</td>'
			TableRow = TableRow .. '<td>' .. Food.Vitamins .. '</td>'
			TableRow = TableRow .. '<td><b>' .. Total .. '</b></td>'
			TableRow = TableRow .. '<td data-sort-value="' .. Food.ShelfLife .. '">' .. ShelfLife(Food.ShelfLife) .. '</td>'
			if Harvest then TableRow = TableRow .. '<td>' .. AlsoMade(Entry.Name) .. '</td>' end
			WikiText = WikiText .. TableRow .. '</tr>'
		end
		return WikiText .. '</table>'
	end

	-- one table only, from the start of its tab name: {{FoodListDetails|harvested}}, {{FoodListDetails|baking}}...
	for _, Tab in ipairs(Tabs) do
		if Part ~= '' and mw.ustring.lower(Tab):find('^' .. Part) then return FoodTable(Tab) end
	end
	-- otherwise all of them, one tab each
	local Content = ''
	for _, Tab in ipairs(Tabs) do
		Content = Content .. '|-|' .. Tab .. '=\n' .. FoodTable(Tab) .. '\n'
	end
	return (frame or mw.getCurrentFrame()):extensionTag{ name = 'tabber', content = Content }
end

-- The specialties that make food (page Food): their tables, how many foods and the levels.
-- Then the specialties that make a single food, which have no tab of their own
function p.Stations()
	local Tabs, BySkill = FoodSources()
	local Rows = { '{| class="wikitable"', '! Specialty !! Tables !! Foods !! Levels' }
	local function Summary(List)
		local Tables, Seen, Min, Max = {}, {}, nil, nil
		for _, Entry in ipairs(List) do
			Min = math.min(Min or Entry.Level, Entry.Level)
			Max = math.max(Max or Entry.Level, Entry.Level)
			for _, Table in ipairs(Entry.Tables) do
				if not Seen[Table] then Seen[Table] = true table.insert(Tables, Table) end
			end
		end
		table.sort(Tables)
		return Tables, Min, Max
	end
	for _, Skill in ipairs(Tabs) do
		if Skill ~= 'Harvested' then
			local Tables, Min, Max = Summary(BySkill[Skill])
			table.insert(Rows, '|-\n| [[' .. Skill .. ']] || ' .. Links(Tables) .. ' || ' .. #BySkill[Skill] .. ' || ' .. (Min == Max and Min or ListUtils.Span(Min, Max)))
		end
	end
	table.insert(Rows, '|}')
	local Single = {}
	for _, Skill in ipairs(ListUtils.SortedKeys(BySkill)) do
		if #BySkill[Skill] == 1 then
			local Entry = BySkill[Skill][1]
			table.insert(Single, '[[' .. Entry.Name .. ']] at the ' .. Links(Entry.Tables) .. ' ([[' .. Skill .. ']] ' .. Entry.Level .. ')')
		end
	end
	local WikiText = table.concat(Rows, '\n')
	if #Single > 0 then
		WikiText = WikiText .. '\nAlso made by a specialty that makes no other food: ' .. mw.text.listToText(Single) .. '.'
	end
	return WikiText
end

return p
