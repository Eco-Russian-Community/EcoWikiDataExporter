-- List of the plants, one tab for each kind (page Plants): {{#invoke:PlantList|main}}
-- One table only with the start of the name of its tab: {{#invoke:PlantList|main|fruits}}
-- Data: Plants.json, Items.json
local p = {}

local Utils = require('Module:Utils')
local ListUtils = require('Module:ListUtils')
local Lang = Utils.WikiLang

function p.main(frame)
	local PlantList = mw.loadData( "Module:PlantData" ).plants
	local Part = ListUtils.ListPart(frame)
	local Tabs = { 'Grains & vegetables', 'Fruits', 'Greens', 'Industrial crops', 'Grasses', 'Fiber plants', 'Flowers', 'Mushrooms', 'Water plants' }

	-- "1,3,15" -> 1, 3, 15 (a value of the exported data holding several numbers)
	local function Numbers(Value)
		local List = {}
		for Number in tostring(Value or ''):gmatch('[^,]+') do table.insert(List, tonumber(Number)) end
		return unpack(List)
	end

	-- 15.000001 -> 15
	local function Round(Value)
		return math.floor(Value * 10 + 0.5) / 10
	end

	-- What harvesting gives (ResourceList, "min,max,chance %"), most certain first, then by name
	local function Resources(PlantData)
		local List = {}
		for Item, Value in pairs(PlantData.ResourceList or {}) do
			local Min, Max, Chance = Numbers(Value)
			table.insert(List, { Item = Item, Min = Min, Max = Max, Chance = Chance or 100 })
		end
		table.sort(List, function(A, B)
			if A.Chance ~= B.Chance then return A.Chance > B.Chance end
			return A.Item < B.Item
		end)
		return List
	end

	-- Tab of a plant: water plants, then by the tags of the items it gives (Module:ItemData):
	-- mushrooms (also by name, for those that give plant fibers), flowers (an item tagged Petals), grains and
	-- vegetables, fruits, greens; plants that give plant fibers are grasses if they regrow, otherwise fiber plants
	local function TabOf(PlantName, PlantData)
		if PlantData.WaterPlant == true or PlantData.WaterPlant == 'True' then return 'Water plants' end
		local Gives = Resources(PlantData)
		local First = Gives[1] and ListUtils.ItemTags(Gives[1].Item) or {}
		if First['Fungus'] or PlantName:find('Mushroom') or PlantName:find('Lichen') then return 'Mushrooms' end
		for _, Res in ipairs(Gives) do
			if ListUtils.ItemTags(Res.Item)['Petals'] then return 'Flowers' end
		end
		if First['Grain'] or First['Vegetable'] then return 'Grains & vegetables' end
		if First['Fruit'] then return 'Fruits' end
		if First['Greens'] then return 'Greens' end
		if Gives[1] and Gives[1].Item == 'Plant Fibers' then
			return (tonumber(PlantData.PostHarvestingGrowth) or 0) > 0 and 'Grasses' or 'Fiber plants'
		end
		return 'Industrial crops'
	end

	-- soil layer at which growth is halved (ResourceConstraints, "half speed,max"), 0.15 -> 15 (percent)
	local function SoilNeed(PlantData, Layer)
		local Half = Numbers((PlantData.ResourceConstraints or {})[Layer])
		if not Half then return '—' end
		return Round(Half * 100)
	end

	local function PlantTable(Tab)
		local WikiText = '<table class="table table-striped table-bordered sortable">'
		WikiText = WikiText .. '<tr class="table-dark">'
		WikiText = WikiText .. '<th rowspan="2">Plant</th>'
		WikiText = WikiText .. '<th rowspan="2">Harvest Gives</th>'
		WikiText = WikiText .. '<th rowspan="2">Maturity Age<br>(Hours)</th>'
		WikiText = WikiText .. '<th rowspan="2">After Harvest</th>'
		WikiText = WikiText .. '<th colspan="3">Soil Needs (%)</th>'
		WikiText = WikiText .. '<th colspan="2">Temperature (<sup>o</sup>C)</th>'
		WikiText = WikiText .. '<th colspan="2">Moisture (%)</th>'
		WikiText = WikiText .. '<th colspan="2">Salt Water (%)</th>'
		WikiText = WikiText .. '<th colspan="2">Pollution (%)</th>'
		WikiText = WikiText .. '</tr><tr class="table-dark">'
		WikiText = WikiText .. '<th><abbr title="Nitrogen">N</abbr></th><th><abbr title="Phosphorus">P</abbr></th><th><abbr title="Potassium">K</abbr></th>'
		WikiText = WikiText .. '<th>Ideal</th><th>Extreme</th><th>Ideal</th><th>Extreme</th><th>Ideal</th><th>Extreme</th><th>Min</th><th>Max</th>'
		WikiText = WikiText .. '</tr>'

		for _, PlantName in ipairs(ListUtils.SortedKeys(PlantList)) do
			local PlantData = PlantList[PlantName]
			if TabOf(PlantName, PlantData) == Tab then
				local Gives = {}
				for _, Res in ipairs(Resources(PlantData)) do
					local Count = Res.Min == Res.Max and Res.Max or ListUtils.Span(Res.Min, Res.Max)
					local Text = ListUtils.ItemWithIcon(Res.Item, Count)
					if Res.Chance < 100 then Text = Text .. ' (' .. Round(Res.Chance) .. ' %)' end
					table.insert(Gives, Text)
				end
				-- growth the plant restarts from after harvest (0: it dies), and growth at which it can be harvested again
				local Regrowth = tonumber(PlantData.PostHarvestingGrowth)
				local Pickable = tonumber(PlantData.PickableAtPercent)
				local After = '—'
				if Regrowth then
					if Regrowth > 0 then
						After = 'Regrows from ' .. Round(Regrowth) .. ' %'
						if Pickable and Pickable > 0 then
							After = After .. ',<br>harvestable at ' .. Round(Pickable) .. ' %'
						end
					else
						After = 'Dies'
					end
				end
				local TableRow = '<tr>'
				TableRow = TableRow .. '<td data-sort-value="' .. PlantData.Name[Lang] .. '">' .. ListUtils.NameWithIcon(PlantData.Name[Lang], PlantData.ID) .. '</td>'
				TableRow = TableRow .. '<td>' .. (#Gives > 0 and table.concat(Gives, '<br>') or '—') .. '</td>'
				TableRow = TableRow .. '<td>' .. PlantData.MaturityAgeDays * 24 .. '</td>'
				TableRow = TableRow .. '<td>' .. After .. '</td>'
				TableRow = TableRow .. '<td>' .. SoilNeed(PlantData, 'Nitrogen') .. '</td>'
				TableRow = TableRow .. '<td>' .. SoilNeed(PlantData, 'Phosphorus') .. '</td>'
				TableRow = TableRow .. '<td>' .. SoilNeed(PlantData, 'Potassium') .. '</td>'
				TableRow = TableRow .. '<td>' .. ListUtils.Span(PlantData.IdealTemperatureRangeMin, PlantData.IdealTemperatureRangeMax) .. '</td>'
				TableRow = TableRow .. '<td>' .. ListUtils.Span(PlantData.ExtremeTemperatureRangeMin, PlantData.ExtremeTemperatureRangeMax) .. '</td>'
				TableRow = TableRow .. '<td>' .. ListUtils.Span(PlantData.IdealMoistureRangeMin, PlantData.IdealMoistureRangeMax) .. '</td>'
				TableRow = TableRow .. '<td>' .. ListUtils.Span(PlantData.ExtremeMoistureRangeMin, PlantData.ExtremeMoistureRangeMax) .. '</td>'
				TableRow = TableRow .. '<td>' .. ListUtils.Span(PlantData.IdealWaterRangeMin, PlantData.IdealWaterRangeMax) .. '</td>'
				TableRow = TableRow .. '<td>' .. ListUtils.Span(PlantData.ExtremeWaterRangeMin, PlantData.ExtremeWaterRangeMax) .. '</td>'
				TableRow = TableRow .. '<td>' .. PlantData.PollutionMin .. '</td>'
				TableRow = TableRow .. '<td>' .. PlantData.PollutionMax .. '</td>'
				TableRow = TableRow .. '</tr>'
				WikiText = WikiText .. TableRow
			end
		end
		return WikiText .. '</table>'
	end

	-- one table only, from the start of its tab name: {{PlantList|fruits}}, {{PlantList|water}}...
	for _, Tab in ipairs(Tabs) do
		if Part ~= '' and mw.ustring.lower(Tab):find('^' .. Part) then return PlantTable(Tab) end
	end
	-- otherwise all of them, one tab each
	local Content = ''
	for _, Tab in ipairs(Tabs) do
		Content = Content .. '|-|' .. Tab .. '=\n' .. PlantTable(Tab) .. '\n'
	end
	return (frame or mw.getCurrentFrame()):extensionTag{ name = 'tabber', content = Content }
end

return p
