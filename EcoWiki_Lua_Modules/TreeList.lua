-- List of the trees (page Trees): {{#invoke:TreeList|main}}
-- Data: Trees.json, Biomes.json, Items.json
local p = {}

local Utils = require('Module:Utils')
local ListUtils = require('Module:ListUtils')
local Lang = Utils.WikiLang

-- Land biomes whose temperature and moisture ranges overlap (more than touch) the ideal ranges of a species
local function IdealBiomes(Species)
	local Biomes = mw.loadData( "Module:BiomeData" ).biomes
	local List = {}
	for BiomeName, Biome in pairs(Biomes) do
		local Ocean = Biome.IsOcean == true or Biome.IsOcean == 'True' or BiomeName:find('Coast') or BiomeName:find('Ocean')
		if not Ocean
			and tonumber(Biome.TemperatureRangeMin) < tonumber(Species.IdealTemperatureRangeMax)
			and tonumber(Species.IdealTemperatureRangeMin) < tonumber(Biome.TemperatureRangeMax)
			and tonumber(Biome.MoistureRangeMin) < tonumber(Species.IdealMoistureRangeMax)
			and tonumber(Species.IdealMoistureRangeMin) < tonumber(Biome.MoistureRangeMax) then
			table.insert(List, BiomeName)
		end
	end
	table.sort(List)
	for i, BiomeName in ipairs(List) do
		List[i] = '[[' .. BiomeName .. '|' .. (BiomeName:gsub(' Biome$', '')) .. ']]'
	end
	return table.concat(List, '<br>')
end

function p.main()
	local TreeList = mw.loadData( "Module:TreeData" ).trees

	local WikiText = '<table class="table table-striped table-bordered sortable">'
	WikiText = WikiText .. '<tr class="table-dark">'
	WikiText = WikiText .. '<th rowspan="2">' .. Utils.Translate("Tree") .. '</th>'
	WikiText = WikiText .. '<th rowspan="2">Grows best in</th>'
	WikiText = WikiText .. '<th rowspan="2">Growth Time<br>(Days)</th>'
	WikiText = WikiText .. '<th rowspan="2">Max Yield</th>'
	WikiText = WikiText .. '<th rowspan="2">Max Yield<br>per Day</th>'
	WikiText = WikiText .. '<th rowspan="2">From Debris</th>'
	WikiText = WikiText .. '<th rowspan="2">Health</th>'
	WikiText = WikiText .. '<th colspan="2">Temperature (<sup>o</sup>C)</th>'
	WikiText = WikiText .. '<th colspan="2">Moisture (%)</th>'
	WikiText = WikiText .. '<th colspan="2">Salt Water (%)</th>'
	WikiText = WikiText .. '<th colspan="2">Pollution (%)</th>'
	WikiText = WikiText .. '<th rowspan="2">CO2<br>(t/day)</th>'
	WikiText = WikiText .. '</tr><tr class="table-dark">'
	WikiText = WikiText .. '<th>Ideal</th><th>Extreme</th><th>Ideal</th><th>Extreme</th><th>Ideal</th><th>Extreme</th><th>Min</th><th>Max</th>'
	WikiText = WikiText .. '</tr>'

	for _, TreeName in ipairs(ListUtils.SortedKeys(TreeList)) do
		local TreeData = TreeList[TreeName]
		local Days = tonumber(TreeData.MaturityAgeDays)
		-- a tree gives one kind of logs: "Birch Log": "0,75,100" in Trees.json is 0 to 75 logs with a 100 % chance
		local LogName = ListUtils.SortedKeys(TreeData.ResourceList)[1]
		local MaxLogs = assert(TreeData.ResourceList[LogName]:match('^.+,(.+),.+$'), 'Error: ResourceList of TreeData')
		local TableRow = '<tr>'
		TableRow = TableRow .. '<td data-sort-value="' .. TreeData.Name[Lang] .. '">' .. ListUtils.NameWithIcon(TreeData.Name[Lang], TreeData.ID) .. '</td>'
		TableRow = TableRow .. '<td>' .. IdealBiomes(TreeData) .. '</td>'
		-- trees that take more than 10 days never regrow (Old Growth Redwood)
		if Days > 10 then
			TableRow = TableRow .. '<td>' .. Utils.Translate("None") .. '</td>'
		else
			TableRow = TableRow .. '<td>' .. Days .. '</td>'
		end
		TableRow = TableRow .. '<td data-sort-value="' .. MaxLogs .. '">' .. ListUtils.ItemWithIcon(LogName, MaxLogs) .. '</td>'
		if Days <= 10 then
			TableRow = TableRow .. '<td>' .. math.floor(MaxLogs / Days * 10 + 0.5) / 10 .. '</td>'
		else
			TableRow = TableRow .. '<td>—</td>'
		end
		local Debris = {}
		for _, ItemName in ipairs(ListUtils.SortedKeys(TreeData.DebrisResourceList)) do
			if ItemName ~= 'Wood Pulp' then table.insert(Debris, ListUtils.ItemWithIcon(ItemName)) end
		end
		TableRow = TableRow .. '<td>' .. (#Debris > 0 and table.concat(Debris, '<br>') or '—') .. '</td>'
		TableRow = TableRow .. '<td>' .. (TreeData.TreeHealth or '—') .. '</td>'
		TableRow = TableRow .. '<td>' .. ListUtils.Span(TreeData.IdealTemperatureRangeMin, TreeData.IdealTemperatureRangeMax) .. '</td>'
		TableRow = TableRow .. '<td>' .. ListUtils.Span(TreeData.ExtremeTemperatureRangeMin, TreeData.ExtremeTemperatureRangeMax) .. '</td>'
		TableRow = TableRow .. '<td>' .. ListUtils.Span(TreeData.IdealMoistureRangeMin, TreeData.IdealMoistureRangeMax) .. '</td>'
		TableRow = TableRow .. '<td>' .. ListUtils.Span(TreeData.ExtremeMoistureRangeMin, TreeData.ExtremeMoistureRangeMax) .. '</td>'
		TableRow = TableRow .. '<td>' .. ListUtils.Span(TreeData.IdealWaterRangeMin, TreeData.IdealWaterRangeMax) .. '</td>'
		TableRow = TableRow .. '<td>' .. ListUtils.Span(TreeData.ExtremeWaterRangeMin, TreeData.ExtremeWaterRangeMax) .. '</td>'
		TableRow = TableRow .. '<td>' .. TreeData.PollutionMin .. '</td>'
		TableRow = TableRow .. '<td>' .. TreeData.PollutionMax .. '</td>'
		TableRow = TableRow .. '<td>' .. TreeData.CO2TonsPerDay .. '</td>'
		TableRow = TableRow .. '</tr>'
		WikiText = WikiText .. TableRow
	end
	return WikiText .. '</table>'
end

return p
