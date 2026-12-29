-- Talents of a specialty, by level, with what each one changes in numbers (pages of the specialties, through SkillInfoCard)
-- Data: Talents.json, Items.json, Tags.json
local p = {}

local Utils = require('Module:Utils')
local ListUtils = require('Module:ListUtils')
local Lang = Utils.WikiLang

local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')
local Tags = assert(mw.loadData('Module:TagData').tags, 'Error: TagData.tags')

-- Link to an item or a crafting table
local function ItemLink(ItemName)
	local Item = assert(Items[ItemName], 'Error: Bonuses of TalentData')
	return '[[' .. Item.Name[Lang] .. ']]'
end

-- What gets the bonus: "[[Mortar]], [[Cement]]". The text is empty if it is the whole specialty
local function ScopeOf(Bonus)
	local Names = {}
	for _, ItemName in ipairs(ListUtils.FromJson(Bonus.Items)) do table.insert(Names, ItemLink(ItemName)) end
	for _, TableName in ipairs(ListUtils.FromJson(Bonus.Tables)) do table.insert(Names, ItemLink(TableName)) end
	for _, TagName in ipairs(ListUtils.FromJson(Bonus.Tags)) do table.insert(Names, Tags[TagName].Name[Lang]) end
	return table.concat(Names, ', ')
end

-- "Craft time −30%", or "Ingredients −5% / −10% / −15% / −20% / −25%" for a talent with several levels
local function EffectOf(Bonus)
	local Values = table.concat(ListUtils.FromJson(Bonus.Values), ' / '):gsub('-', '−') -- "-5%" with a true minus sign
	if not Bonus.Name then return Values end -- the description of the talent says what it is
	return mw.getContentLanguage():ucfirst(Bonus.Name[Lang]) .. ' ' .. Values
end

-- One line for each group of items, with all its bonuses: { "[[Mortar]], [[Cement]]: Craft time −40%, Ingredients −15%" }
-- What the talent unlocks comes first, on a line of its own: { "Unlocks: [[Fuse]]", "Craft time −25%" }
local function BonusLines(Talent)
	local Lines, Scopes, EffectsOf = {}, {}, {}
	for _, Bonus in ipairs(ListUtils.FromJson(Talent.Bonuses)) do
		local Scope = ScopeOf(Bonus)
		if #ListUtils.FromJson(Bonus.Values) == 0 then
			table.insert(Lines, Bonus.Name[Lang] .. ': ' .. Scope) -- a talent that unlocks a recipe
		elseif EffectsOf[Scope] then
			table.insert(EffectsOf[Scope], EffectOf(Bonus))
		else
			EffectsOf[Scope] = { EffectOf(Bonus) }
			table.insert(Scopes, Scope)
		end
	end

	for _, Scope in ipairs(Scopes) do
		local Line = table.concat(EffectsOf[Scope], ', ')
		if Scope ~= '' then Line = Scope .. ': ' .. Line end
		table.insert(Lines, Line)
	end
	return Lines
end

function p.Section(Skill)
	local TalentList = mw.loadData( "Module:TalentData" ).talents
	local ByLevel, Levels = {}, {}
	for Tname, Tdata in pairs(TalentList) do
		if Tdata.Skill == Skill.Name.English then
			local Level = tonumber(Tdata.Level) or 0
			if ByLevel[Level] == nil then ByLevel[Level] = {} table.insert(Levels, Level) end
			table.insert(ByLevel[Level], Tdata)
		end
	end
	if #Levels == 0 then return Utils.Translate("None") end
	table.sort(Levels)
	local Out = {}
	for _, Level in ipairs(Levels) do
		local List = ByLevel[Level]
		table.sort(List, function(a, b) return a.Name.English < b.Name.English end)
		table.insert(Out, '<h4>' .. Utils.Translate("Level") .. ' ' .. Level .. '</h4>')
		table.insert(Out, '<div class="container-fluid" id="icon-grid"><div class="row row-cols-1 row-cols-sm-1 row-cols-md-2 row-cols-lg-2 g-4 py-4">')
		for _, Tdata in ipairs(List) do
			local Name = Tdata.Name[Lang]
			if Name == nil or Name == '' then Name = Tdata.Name.English end
			Name = mw.ustring.match(Name, '^(.-)%s*:') or Name -- "Extra Effort: Carpentry" -> "Extra Effort"
			local Description = Tdata.Description[Lang]
			if Description == nil or Description == '' then Description = Tdata.Description.English end
			local IconName = Tdata.ID
			if (Utils.checkImage(IconName .. '_Icon.png') ~= "True") then IconName = 'NoItem' end
			local Extra = ''
			if (tonumber(Tdata.MaxTalentLevel) or 1) > 1 then Extra = '<br><small>' .. Utils.Translate("Max level") .. ': ' .. Tdata.MaxTalentLevel .. '</small>' end
			local Details = BonusLines(Tdata)
			if #Details > 0 then Extra = '<br><small>' .. table.concat(Details, '<br>') .. '</small>' .. Extra end
			table.insert(Out, '<div class="col d-flex align-items-start">[[file:' .. IconName .. '_Icon.png|64px|link=|class=IconGrid]]')
			table.insert(Out, '<div><h5 class="fw-bold mb-0 fs-4 text-body-emphasis">' .. Name .. Utils.Stars(Tdata.StarCost or 0) .. '</h5><p>' .. Description .. Extra .. '</p></div></div>')
		end
		table.insert(Out, '</div></div>')
	end
	return table.concat(Out)
end

return p
