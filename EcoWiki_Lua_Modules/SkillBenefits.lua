-- What each level of a specialty improves: labor, calories, damage... (pages of the specialties, through SkillInfoCard)
-- Data: the Benefits of Skills.json
local p = {}

local Utils = require('Module:Utils')
local ListUtils = require('Module:ListUtils')
local Lang = Utils.WikiLang

local Items = assert(mw.loadData('Module:ItemData').items, 'Error: ItemData.items')

-- In the game, all the tools have a damage bonus, even the hoes and the shovels. It is only shown for these specialties
local ShowDamage = { ['Hunting'] = true, ['Logging'] = true }

-- A benefit for more items than this has no icons, for example the harvest yield
local MaxIcons = 35

-- "Repair cost", then the icons of the items
local function TitleCell(Benefit)
	local Title = mw.getContentLanguage():ucfirst(Benefit.Name[Lang])
	local ItemNames = ListUtils.FromJson(Benefit.Items)
	if #ItemNames == 0 or #ItemNames > MaxIcons then return Title end

	local Icons = ''
	for _, ItemName in ipairs(ItemNames) do
		local Item = assert(Items[ItemName], 'Error: Benefits of SkillData')
		local Name = Item.Name[Lang]
		Icons = Icons .. '[[File:' .. Item.ID .. '_Icon.png|32px|link=' .. Name .. '|' .. Name .. ']]'
	end
	return Title .. '<div style="display:flex; flex-wrap:wrap; gap:3px">' .. Icons .. '</div>'
end

-- "5%" is shown as "−5%" for a cost and "+5%" for a gain, "125cal" as "+125 cal", and "0cal" as a dash
local function ValueCell(Benefit, Value)
	if Value:find('^0%a') then return '—' end
	local Text = Value:gsub('(%d)(%a)', '%1 %2')
	if Benefit.Increases then return '+' .. Text end
	return '−' .. Text
end

local function HeaderRow(MaxLevel)
	local WikiText = '<tr><th style="text-align:left">' .. Utils.Translate('Level') .. '</th>'
	for Level = 1, MaxLevel do WikiText = WikiText .. '<th>' .. Level .. '</th>' end
	return WikiText .. '</tr>'
end

local function BenefitRow(Benefit)
	local WikiText = '<tr><td style="text-align:left">' .. TitleCell(Benefit) .. '</td>'
	for _, Value in ipairs(ListUtils.FromJson(Benefit.Values)) do
		WikiText = WikiText .. '<td>' .. ValueCell(Benefit, Value) .. '</td>'
	end
	return WikiText .. '</tr>'
end

-- Box on the right of the page. The text is empty if the levels improve nothing (professions)
function p.Box(Skill)
	local Rows = ''
	for _, Benefit in ipairs(ListUtils.FromJson(Skill.Benefits)) do
		if Benefit.Name.English ~= 'damage' or ShowDamage[Skill.Name.English] then Rows = Rows .. BenefitRow(Benefit) end
	end
	if Rows == '' then return '' end

	return '<div style="float:right; clear:right; width:640px; max-width:100%; overflow-x:auto; margin:0 0 1em 1.5em">'
		.. '<h3 style="margin-top:0; font-size:1.15em; font-weight:bold">' .. Utils.Translate('Skill Benefits') .. '</h3>'
		.. Utils.Translate('Total at each level, compared with a player who has not learned the specialty.')
		.. '<table class="wikitable" style="width:100%; margin:0.3em 0 0; text-align:center">' .. HeaderRow(Skill.MaxLevel) .. Rows .. '</table></div>'
end

return p
