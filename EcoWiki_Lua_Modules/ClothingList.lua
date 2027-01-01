-- List of the clothes, one tab for each part of the body (page Clothing): {{#invoke:ClothingList|main}}
-- Data: Clothing.json, Items.json
local p = {}

local Utils = require('Module:Utils')
local Lang = Utils.WikiLang

-- tabs, in this order; a slot that is not listed here gets a tab after them
local SlotOrder = { 'Head', 'Face', 'Shirt', 'Hands', 'Back', 'Waist', 'Pants', 'Shoes' }

-- bonuses, in this order; a bonus that is not listed here is shown under its own name
local BonusOrder = { 'MaxCarryWeight', 'BackpackSlots', 'CarriedSlots', 'MovementSpeed', 'JumpHeight', 'CalorieRate', 'DetectionRange' }
local BonusText = {
	MaxCarryWeight = { Label = 'Carry weight', Factor = 1 / 1000, Unit = ' kg' },
	BackpackSlots = { Label = 'Backpack slots' },
	CarriedSlots = { Label = 'Carried slots' },
	MovementSpeed = { Label = 'Movement speed' },
	JumpHeight = { Label = 'Jump height' },
	CalorieRate = { Label = 'Calories used', Factor = 100, Unit = ' %' },
	DetectionRange = { Label = 'Getting close to animals' },
}

local function Signed(Value)
	local Rounded = math.floor(math.abs(Value) * 1000 + 0.5) / 1000
	return (Value < 0 and '−' or '+') .. Rounded
end

local function Bonuses(FlatStats)
	local List, Done = {}, {}
	local function Add(Stat)
		local Value = tonumber(FlatStats[Stat])
		Done[Stat] = true
		if not Value or Value == 0 then return end
		local Text = BonusText[Stat] or { Label = Stat }
		table.insert(List, Utils.Translate(Text.Label) .. ' ' .. Signed(Value * (Text.Factor or 1)) .. (Text.Unit or ''))
	end
	for _, Stat in ipairs(BonusOrder) do
		if FlatStats[Stat] then Add(Stat) end
	end
	local Others = {}
	for Stat in pairs(FlatStats) do
		if not Done[Stat] then table.insert(Others, Stat) end
	end
	table.sort(Others)
	for _, Stat in ipairs(Others) do Add(Stat) end
	return table.concat(List, '<br>')
end

function p.main()
	local ClothingList = mw.loadData('Module:ClothingData').clothing
	local ItemData = mw.loadData('Module:ItemData')

	local Slots = {}
	for ItemName, Clothing in pairs(ClothingList) do
		if Clothing.Hidden == false and ItemData.items[ItemName] then
			Slots[Clothing.AvatarSlot] = Slots[Clothing.AvatarSlot] or {}
			table.insert(Slots[Clothing.AvatarSlot], ItemName)
		end
	end

	local Order, Known = {}, {}
	for _, Slot in ipairs(SlotOrder) do
		Known[Slot] = true
		if Slots[Slot] then table.insert(Order, Slot) end
	end
	local Others = {}
	for Slot in pairs(Slots) do
		if not Known[Slot] then table.insert(Others, Slot) end
	end
	table.sort(Others)
	for _, Slot in ipairs(Others) do table.insert(Order, Slot) end

	local Tabs = ''
	for _, Slot in ipairs(Order) do
		table.sort(Slots[Slot])
		-- clothes with a bonus come first
		local WithBonus, WithoutBonus = '', ''
		for _, ItemName in ipairs(Slots[Slot]) do
			local Item = ItemData.items[ItemName]
			local Name = Item.Name[Lang]
			local Text = Bonuses(ClothingList[ItemName].FlatStats)
			local Row = '<tr><td data-sort-value="' .. Name .. '"><span style="white-space:nowrap">[[File:' .. Item.ID .. '_Icon.png|48px|link=' .. Name .. ']] [[' .. Name .. ']]</span></td><td>' .. (Text ~= '' and Text or '—') .. '</td></tr>'
			if Text ~= '' then
				WithBonus = WithBonus .. Row
			else
				WithoutBonus = WithoutBonus .. Row
			end
		end
		Tabs = Tabs .. '|-|' .. Utils.Translate(Slot) .. '=\n<table class="table table-striped table-bordered sortable" style="width:auto"><tr class="table-dark"><th>' .. Utils.Translate('Clothing') .. '</th><th>' .. Utils.Translate('Bonuses') .. '</th></tr>' .. WithBonus .. WithoutBonus .. '</table>\n'
	end
	return mw.getCurrentFrame():extensionTag{ name = 'tabber', content = Tabs }
end

return p