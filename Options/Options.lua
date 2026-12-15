local _, ns = ...

local WINDOW_NAME = "oUF_ManiaOptionsFrame"

local LIST_WIDTH = 199
local LIST_HEIGHT = 690

local LIST_SPACING = 2
local LIST_HEADER_HEIGHT = 30
local LIST_GROUP_GAP = 8

local PAGE_GAP = 6
local PAGE_WIDTH = 640

local ROW_HEIGHT = 34
local ANCHOR_ROW_HEIGHT = 68
local ROW_SPACING = 0
local SECTION_GAP = 10
local PAGE_BOTTOM = 6
local BANNER_HEIGHT = 44
local BANNER_TEXT_X = 26
local BANNER_DISABLED_ALPHA = 0.4
local MARK_GAP = 4
local ROW_BUTTON_INSET = 14

local SHARED_COLOR = { 0.4, 0.6, 1 }
local OWN_COLOR = { 1, 0.82, 0 }
local LABEL_INSET = 12
local ROW_LABEL_INSET = 22
local CONTROL_COLUMN = 280
local DROPDOWN_OFFSET = 32

local BUTTON_HEIGHT = 22
local HEADER_BUTTON_X = -14
local HEADER_BUTTON_Y = -18
local TAG_BUTTON_WIDTH = 30

local OFFSET_MIN, OFFSET_MAX = -200, 200
local POSITION_MIN, POSITION_MAX = -1000, 1000
local SIZE_MIN, SIZE_MAX = 0, 64

local SLIDER_WIDTH = 230
local SLIDER_INPUT_OFFSET = 25
local TAG_INPUT_OFFSET = 8
local TAG_BUTTON_OFFSET = 8
local TAG_INPUT_WIDTH = SLIDER_WIDTH + SLIDER_INPUT_OFFSET - TAG_INPUT_OFFSET - TAG_BUTTON_OFFSET
local TAG_BUTTON_RIGHT = CONTROL_COLUMN + SLIDER_WIDTH + SLIDER_INPUT_OFFSET + TAG_BUTTON_WIDTH

local RELOAD_POPUP = "OUF_MANIA_RELOAD"
local DELETE_POPUP = "OUF_MANIA_DELETE"
local DEFAULTS_POPUP = "OUF_MANIA_DEFAULTS"

local FRAME_FIELDS = {
	"enabled", "width", "height", "showPower", "posX", "posY",
	"spacing", "growth", "showPlayer", "healerPower", "hideFriendlyNPCPower",
}

local ALL_KEY = ns.ALL_KEY

local UNIT_LABELS = {
	player = "Player",
	target = "Target",
	targettarget = "Target of target",
	focus = "Focus",
	pet = "Pet",
	party = "Party",
	boss = "Boss",
}

local UNITS = { { key = ALL_KEY, label = "Shared" } }

for _, key in ipairs(ns.UNIT_KEYS) do
	UNITS[#UNITS + 1] = { key = key, label = UNIT_LABELS[key] }
end

local CUSTOM_TEXT_SECTION = "customtext"

local DISPEL_ROWS = {
	{ key = "dispelTint", label = "Tint health bar" },
	{ key = "dispelIcon", label = "Center icon" },
	{ key = "dispelGlow", label = "Outer glow" },
	{ key = "dispelBorder", label = "Recolor border" },
}

local STATUS_SECTION = "status"

local ELEMENTS = {
	{ key = "healthbar", label = "Health bar", section = "Bar", noShow = true, noOffset = true },
	{ key = "powerbar", label = "Power bar", section = "Bar", bar = true, noShow = true, noOffset = true },
	{ key = CUSTOM_TEXT_SECTION, label = "Text" },
	{ key = ns.PREDICTION_SECTION, label = "Health prediction" },
	{ key = "portrait", label = "Portrait", noOffset = true, noAnchor = true, noSize = true },
	{ key = "castbar", label = "Cast bar", section = "Bar", noSize = true, noWidth = true },
	{ key = ns.AURA_SECTION, label = "Auras" },
	{ key = ns.CLASS_SLOT, label = "Class resource", section = "Bar", bar = true },
	{ key = ns.POWER_SLOT, label = "Additional power", section = "Bar", bar = true },
	{ key = "resting", label = "Resting icon" },
	{ key = "combat", label = "Combat icon" },
	{ key = "leader", label = "Leader icon" },
	{ key = "assistant", label = "Assistant icon" },
	{ key = "raidrole", label = "Main tank and assist", tile = "Main tank" },
	{ key = "grouprole", label = "Group role icon" },
	{ key = "raidtarget", label = "Raid target marker" },
	{ key = "readycheck", label = "Ready check icon", tile = "Ready check" },
	{ key = "resurrect", label = "Resurrect icon" },
	{ key = "summon", label = "Summon icon" },
	{ key = "phase", label = "Phasing icon" },
	{ key = "quest", label = "Quest icon" },
	{ key = "pvp", label = "PvP icon" },
	{ key = "pvpclass", label = "PvP classification", tile = "PvP rank" },
	{ key = "group", label = "Raid group tab" },
	{ key = "header", label = "Header bar", sizeLabel = "Height" },
	{ key = "threat", label = "Threat glow", sizeLabel = "Glow size", noOffset = true },
	{ key = ns.DISPEL_SECTION, label = "Dispel highlight", noShow = true, noOffset = true },
	{ key = STATUS_SECTION, label = "Status icons" },
}

local STATUS_GRID = {
	keys = {
		"resting", "combat", "leader", "assistant", "raidrole", "grouprole", "readycheck",
		"resurrect", "summon", "phase", "quest", "pvp", "pvpclass",
	},
	columns = 4,
	tileHeight = 44,
	gap = 8,
	inset = 12,
}

ns.ELEMENT_CHILDREN[STATUS_SECTION] = STATUS_GRID.keys

local SHARED_PAGES = {
	[CUSTOM_TEXT_SECTION] = true,
	[ns.PREDICTION_SECTION] = true,
	[STATUS_SECTION] = true,
	portrait = true,
	threat = true,
}

local function HasSharedPage(key)
	return SHARED_PAGES[key] or ns:HasElementColorMode(key) or ns:HasElementBackground(key) or ns:HasElementLayout(key)
end

local LIST_GROUPS = {
	{ label = "General", keys = { "frame", CUSTOM_TEXT_SECTION, "portrait", "header", "group" } },
	{ label = "Bars", keys = { "healthbar", ns.PREDICTION_SECTION, "powerbar", ns.POWER_SLOT, ns.CLASS_SLOT, "castbar", "swingtimer" } },
	{ label = "Indicators", keys = { ns.AURA_SECTION, ns.DISPEL_SECTION, "threat", STATUS_SECTION, "raidtarget" } },
}

if C_SwingTimer then
	for index, info in ipairs(ELEMENTS) do
		if info.key == ns.POWER_SLOT then
			table.insert(ELEMENTS, index + 1, { key = "swingtimer", label = "Swing timer", section = "Bar", bar = true })
			break
		end
	end
end

local ADD_BUTTON_WIDTH = 60

local EMPTY = {}

local SWING_BARS = {
	{ key = "swingtimerMainHand", label = "Main hand" },
	{ key = "swingtimerOffHand", label = "Off hand" },
	{ key = "swingtimerRanged", label = "Ranged" },
}

local SWING_GROWTH_OPTIONS = {
	{ value = "DOWN", label = "Down" },
	{ value = "UP", label = "Up" },
}

local ICON_SIDES = { "LEFT", "RIGHT" }
local SHIELD_SIDES = { "LEFT", "CENTER", "RIGHT" }

local GROWTH_OPTIONS = {
	{ value = "DOWN", label = "Down" },
	{ value = "UP", label = "Up" },
	{ value = "RIGHT", label = "Right" },
	{ value = "LEFT", label = "Left" },
}

local SPACING_MIN, SPACING_MAX = 0, 60
local ICON_SIZE_MIN, ICON_SIZE_MAX = 8, 32
local ALPHA_PERCENT_MAX = 100

local SIZE_ROWS = {
	{ label = "Frame width", field = "width", min = 40, max = 400 },
	{ label = "Frame height", field = "height", min = 16, max = 100 },
}

local window
local unitTabs
local content
local list
local listScroll
local listScrollBar
local header
local previewButton
local defaultsButton
local selectedElement
local selectedKey
local listHeaders = {}
local collapsedGroups = {}
local currentPage
local marksPending
local pages = {}
local buttons = {}
local unitIndex = 1
local refreshing
local RefreshListLabels
local OpenShared
local ReflowBody
local UpdateScrollBar

local function PreviewTarget()
	local unit = UNITS[unitIndex]

	if unit.key == ALL_KEY and not selectedElement then
		return
	end

	if selectedElement then
		if ns:HasPreviewArt(selectedElement.key) then
			return unit.key, selectedElement.key
		end

		return
	end

	return unit.key
end

local function PreviewMode()
	local unit, element = PreviewTarget()

	if not unit then
		return nil
	elseif element then
		return "element", unit, element
	elseif ns:HasGroupPreview(unit) then
		return "group", unit
	end

	return "unit", unit
end

local function IsPreviewing(mode, unit, element)
	if mode == "element" then
		return ns:IsPreviewSet(unit, element)
	elseif mode == "group" then
		return ns:IsGroupPreviewed(unit)
	elseif mode == "unit" then
		return ns:IsWholeUnitPreviewed(unit)
	end

	return false
end

local function RefreshPreviewButton()
	local mode, unit, element = PreviewMode()

	local previewing = IsPreviewing(mode, unit, element)

	previewButton:SetShown(mode ~= nil)
	previewButton:SetSelected(previewing)

	if previewing then
		previewButton.tooltip = "Stop preview"
	elseif mode == "element" then
		previewButton.tooltip = "Preview"
	elseif mode == "group" then
		previewButton.tooltip = "Preview group"
	else
		previewButton.tooltip = "Preview all"
	end

	ns:AlignButtons({ previewButton, defaultsButton }, "TOPRIGHT", HEADER_BUTTON_X, HEADER_BUTTON_Y)
end

local function TogglePreview()
	local mode, unit, element = PreviewMode()
	local wanted = not IsPreviewing(mode, unit, element)

	if mode == "element" then
		ns:SetPreviewSet(unit, element, wanted)
	elseif mode == "group" then
		ns:SetGroupPreviewed(unit, wanted)
		ns:SetWholeUnitPreviewed(unit, wanted)
	elseif mode == "unit" then
		ns:SetWholeUnitPreviewed(unit, wanted)
	end

	RefreshPreviewButton()
end

local function RefreshPage(page)
	refreshing = true

	for _, Refresh in ipairs(page.content.refreshers) do
		Refresh()
	end

	refreshing = false
end

function ns:RefreshOptionsWindow()
	for _, page in next, pages do
		if page.built then
			RefreshPage(page)
		end
	end

	RefreshListLabels()
end

local function CreateBody(parent)
	local body = CreateFrame("Frame", nil, parent)

	body.refreshers = {}
	body.controls = {}
	body.contentHeight = 0
	body.root = parent.marks and (parent.root or parent) or nil
	body.marks = {}
	body.fields = {}
	body.cards = {}

	return body
end

local function RefreshRows(body)
	for _, Refresh in ipairs(body.refreshers) do
		Refresh()
	end
end

local function ResyncPage(unit, section)
	local page = pages[unit .. "/" .. section]

	if page and page.built then
		page.content:Resync()
	end
end

local function ResyncPages(section)
	for _, info in ipairs(UNITS) do
		ResyncPage(info.key, section)
	end
end

local function RegisterControl(body, row, control)
	for index = #body.controls, 1, -1 do
		if body.controls[index].row == row then
			body.controls[index].control = control
			return row
		end
	end
end

local function TagRows(body, from, IsEnabled)
	for index = from, #body.controls do
		body.controls[index].IsEnabled = IsEnabled
	end
end

local function TagShownRows(body, from, IsShown)
	for index = from, #body.controls do
		body.controls[index].IsShown = IsShown
	end
end

local function TagRestrictedRows(body, from)
	for index = from, #body.controls do
		body.controls[index].restricted = true
	end
end

local function PlaceRow(body, row, previous, height)
	height = height or row:GetHeight()

	if previous then
		body.contentHeight = body.contentHeight + ROW_SPACING
	end

	body.contentHeight = body.contentHeight + height
	ns:SetHeight(row, height)
	ns:SetPoint(row, "LEFT", body, "LEFT", 0, 0)
	ns:SetPoint(row, "RIGHT", body, "RIGHT", 0, 0)

	if previous then
		ns:SetPoint(row, "TOP", previous, "BOTTOM", 0, -ROW_SPACING)
	else
		ns:SetPoint(row, "TOP", body, "TOP", 0, 0)
	end

	return row
end

local function CreateRow(body, previous, label, height)
	local row = PlaceRow(body, CreateFrame("Frame", nil, body), previous, height or ROW_HEIGHT)

	body.controls[#body.controls + 1] = { row = row }

	if label then
		local text = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		text:SetPoint("LEFT", row, "LEFT", ROW_LABEL_INSET, 0)
		text:SetPoint("RIGHT", row, "LEFT", CONTROL_COLUMN - 8, 0)
		text:SetJustifyH("LEFT")
		text:SetWordWrap(false)
		text:SetText(label)
		row.Label = text
	end

	return row
end

local function ShowMarks()
	marksPending = false

	local page = currentPage

	if not page then
		return
	end

	local root = page.content
	local differs

	for _, card in ipairs(root.cards) do
		card.canReset, card.canShare = false, false
	end

	for _, Mark in ipairs(root.marks) do
		Mark()
	end

	for _, card in ipairs(root.cards) do
		if card.whole and card.whole.Own(root.unit) then
			card.canReset = card.canReset or card.whole.Reset ~= nil
			card.canShare = card.canShare or card.whole.Share ~= nil
		end

		card.CopyButton:SetShown(card.CanCopy())
		card.ResetButton:SetShown(card.canReset)
		card.ShareButton:SetShown(card.canShare)
		card:SetButtons(card.buttons)
		differs = differs or card.canShare
	end

	if page.banner then
		page.banner.Dot:SetColorTexture(unpack(differs and OWN_COLOR or SHARED_COLOR))
		page.banner.Chip:SetShown(differs)
		page.banner.ShareButton:SetEnabled(differs)
		page.banner.ShareButton.Icon:SetAlpha(differs and 1 or BANNER_DISABLED_ALPHA)
		page.banner.Text:SetText(differs and "Some settings differ from" or "Uses Shared settings.")
	end

	RefreshListLabels()
end

local function QueueMarks()
	if not marksPending then
		marksPending = true
		C_Timer.After(0, ShowMarks)
	end
end

hooksecurefunc(ns, "StoreNested", QueueMarks)

local function AfterReset()
	ns:RefreshOptionsWindow()
	QueueMarks()
end

local function ResetFields(unit, fields)
	ns:ResetToDefaults(unit, fields)
	AfterReset()
end

local function ShareFields(unit, fields)
	ns:ClearOverrides(unit, fields)
	AfterReset()
end

local function CreateUndoButton(parent, color, tooltip, onClick)
	return ns:CreateIconButton(parent, ns.ICON_UNDO, onClick, tooltip, unpack(color))
end

local function CopyTargets(root)
	local options = {}

	for _, unit in ipairs(ns.UNIT_KEYS) do
		if unit ~= root.unit and ns:HasElement(unit, root.section) then
			options[#options + 1] = { value = unit, label = UNIT_LABELS[unit] }
		end
	end

	return options
end

local function CopyButtonText(count)
	return count == 1 and "Copy to 1 unit" or string.format("Copy to %d units", count)
end

local function AddSection(body, title, noCopy, whole)
	local root = body.root or body
	local card = ns:CreateSectionCard(body, title, function()
		ReflowBody(body)
	end)

	card.fields = {}
	card.whole = whole
	card.CopyButton = ns:CreateIconButton(card.Header, ns.ICON_COPY, function(button)
		ns:ShowChecklistPopup(button, "Copy " .. title .. " to", "Layout and own look settings", CopyTargets(root), CopyButtonText, function(units)
			ns:CopySection(root.unit, units, card.fields)

			if whole then
				for _, unit in ipairs(units) do
					whole.Copy(root.unit, unit)
				end
			end

			AfterReset()
		end)
	end, "Copy to other units")
	card.copyable = not noCopy and root.unit ~= ALL_KEY

	function card.CanCopy()
		return card.copyable and (#card.fields > 0 or whole ~= nil) and #CopyTargets(root) > 0
	end
	card.ResetButton = CreateUndoButton(card.Header, OWN_COLOR, "Reset this section to defaults", function()
		if whole and whole.Reset then
			whole.Reset(root.unit)
		end

		ResetFields(root.unit, card.fields)
	end)
	card.ShareButton = CreateUndoButton(card.Header, SHARED_COLOR, "Use Shared settings for this section", function()
		if whole and whole.Share then
			whole.Share(root.unit)
		end

		ShareFields(root.unit, card.fields)
	end)
	card.buttons = { card.CopyButton, card.ResetButton, card.ShareButton }

	body.card = card
	root.cards[#root.cards + 1] = card
	body.controls[#body.controls + 1] = { card = card }
end

local function FieldState(unit, field)
	local group, element = field[1], field[2]
	local own = ns:ReadNested(unit, group, element) ~= nil

	if unit == ALL_KEY then
		return own and OWN_COLOR or nil, own, false
	end

	local overridden = ns:IsOverridden(unit, group, element)

	if own or overridden then
		return OWN_COLOR, own, overridden
	elseif ns:IsSharedGroup(group) then
		return SHARED_COLOR, false, false
	end

	return nil, false, false
end

local function Track(body, row, unit, group, element, otherGroup)
	local root = body.root or body
	local card = body.card
	local fields = { { group, element } }
	local dot = ns:CreateDot(row, unpack(OWN_COLOR))
	local reset = CreateUndoButton(row, OWN_COLOR, "Reset to default", function()
		ResetFields(unit, fields)
	end)
	local share = CreateUndoButton(row, SHARED_COLOR, "Use the Shared setting", function()
		ShareFields(unit, fields)
	end)
	local buttons = { reset, share }
	local badge

	local function OverrideUnits()
		local units = {}

		for _, other in ipairs(ns.UNIT_KEYS) do
			for _, field in ipairs(fields) do
				if ns:IsOverridden(other, field[1], field[2]) then
					units[#units + 1] = other
					break
				end
			end
		end

		return units
	end

	if unit == ALL_KEY then
		badge = ns:CreateChip(row, "0", function(self)
			local items = {}

			for _, other in ipairs(OverrideUnits()) do
				items[#items + 1] = { text = "Reset " .. UNIT_LABELS[other], func = function()
					ShareFields(other, fields)
				end }
			end

			items[#items + 1] = { text = "Reset all", func = function()
				for _, other in ipairs(OverrideUnits()) do
					ns:ClearOverrides(other, fields)
				end

				AfterReset()
			end }

			ns:ShowMenu(self, items)
		end, unpack(OWN_COLOR))
		badge:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText("Units with their own value")

			for _, other in ipairs(OverrideUnits()) do
				GameTooltip:AddLine(UNIT_LABELS[other], 1, 1, 1)
			end

			GameTooltip:Show()
		end)
		badge:SetScript("OnLeave", GameTooltip_Hide)
		buttons[3] = badge
	end

	if otherGroup then
		fields[2] = { otherGroup, element }
	end

	dot:SetPoint("RIGHT", row.Label, "LEFT", -MARK_GAP, 0)

	for _, field in ipairs(fields) do
		root.fields[#root.fields + 1] = field

		if card then
			card.fields[#card.fields + 1] = field
		end
	end

	root.marks[#root.marks + 1] = function()
		local color, canReset, canShare = FieldState(unit, fields[1])
		local otherColor, otherReset, otherShare

		if fields[2] then
			otherColor, otherReset, otherShare = FieldState(unit, fields[2])
			color = (color == OWN_COLOR or otherColor == OWN_COLOR) and OWN_COLOR or color or otherColor
			canReset, canShare = canReset or otherReset, canShare or otherShare
		end

		dot:SetShown(color ~= nil)

		if color then
			dot:SetColorTexture(unpack(color))
		end

		reset:SetShown(canReset)
		share:SetShown(canShare)

		if badge then
			local count = #OverrideUnits()

			badge:SetText(tostring(count))
			badge:SetShown(count > 0)
		end

		ns:AlignButtons(buttons, "RIGHT", -ROW_BUTTON_INSET, 0)

		if card then
			card.canReset = card.canReset or canReset
			card.canShare = card.canShare or canShare
		end
	end

	return row
end

local function AddControlRow(body, previous, label, offset, CreateControl, Refresh)
	local row = CreateRow(body, previous, label)
	local control = CreateControl(row)

	control:SetPoint("LEFT", row, "LEFT", CONTROL_COLUMN + offset, 0)

	body.refreshers[#body.refreshers + 1] = function()
		Refresh(control)
	end

	return RegisterControl(body, row, control)
end

local function AddSliderRow(body, previous, label, minValue, maxValue, GetValue, SetValue)
	return AddControlRow(body, previous, label, 0, function(row)
		local slider = ns:CreateSlider(row, minValue, maxValue, 1, GetValue, function(value)
			if not refreshing then
				SetValue(value)
			end
		end)

		slider:SetWidth(SLIDER_WIDTH)

		return slider
	end, function(slider)
		slider:SetValue(GetValue())
	end)
end

local function AddToggleRow(body, previous, label, GetValue, SetValue)
	return AddControlRow(body, previous, label, 0, function(row)
		return ns:CreateToggle(row, "", GetValue, SetValue)
	end, function(toggle)
		toggle:SetValue(GetValue())
	end)
end

local function AddDropdownRow(body, previous, label, options, GetValue, SetValue)
	return AddControlRow(body, previous, label, DROPDOWN_OFFSET, function(row)
		return ns:CreateDropdown(row, options, GetValue, SetValue)
	end, function(dropdown)
		dropdown:GenerateMenu()
	end)
end

local function AddColorRow(body, previous, label, GetValue, SetValue, commitOnOkay)
	return AddControlRow(body, previous, label, 0, function(row)
		return ns:CreateColorSwatch(row, GetValue, SetValue, nil, commitOnOkay)
	end, function(swatch)
		swatch:Refresh()
	end)
end

local function AddShownRow(body, previous, label, storageUnit, key, OnChanged)
	return Track(body, AddToggleRow(body, previous, label, function()
		return ns:IsElementShown(storageUnit, key)
	end, function(value)
		ns:SetElementShown(storageUnit, key, value)

		if OnChanged then
			OnChanged()
		end
	end), storageUnit, "elements", key)
end

local function AddElementColorRow(body, previous, label, storageUnit, key)
	return Track(body, AddColorRow(body, previous, label, function()
		return ns:GetElementColor(storageUnit, key)
	end, function(r, g, b)
		ns:SetElementColor(storageUnit, key, r, g, b)
	end), storageUnit, "colors", key)
end

local function AddSizeRow(body, previous, label, minValue, maxValue, storageUnit, key)
	return Track(body, AddSliderRow(body, previous, label, minValue, maxValue, function()
		return ns:GetElementSize(storageUnit, key)
	end, function(value)
		ns:SetElementSize(storageUnit, key, value)
	end), storageUnit, "sizes", key)
end

local function AddOpacityRow(body, previous, label, GetAlpha, SetAlpha)
	return AddSliderRow(body, previous, label, 0, ALPHA_PERCENT_MAX, function()
		return Round(GetAlpha() * ALPHA_PERCENT_MAX)
	end, function(value)
		SetAlpha(value / ALPHA_PERCENT_MAX)
	end)
end

local function AddElementOpacityRow(body, previous, label, storageUnit, key)
	return Track(body, AddOpacityRow(body, previous, label, function()
		return ns:GetElementAlpha(storageUnit, key)
	end, function(value)
		ns:SetElementAlpha(storageUnit, key, value)
	end), storageUnit, "alphas", key)
end

local function AddTagEditRow(body, previous, label, title, GetValue, SetValue)
	return AddControlRow(body, previous, label, TAG_INPUT_OFFSET, function(row)
		local editBox = ns:CreateEditBox(row, GetValue, SetValue)
		editBox:SetWidth(TAG_INPUT_WIDTH)

		local button = ns:CreateButton(row, "...", function()
			ns:OpenTagEditor(title, GetValue, SetValue)
		end)
		button:SetSize(TAG_BUTTON_WIDTH, BUTTON_HEIGHT)
		button:SetPoint("LEFT", editBox, "RIGHT", TAG_BUTTON_OFFSET, 0)

		return editBox
	end, function(editBox)
		editBox:Refresh()
	end)
end

local function AddAxisRows(body, previous, label, minValue, maxValue, GetValue, SetValue, unit, group, key)
	local row = previous

	for index, axis in ipairs({ "x", "y" }) do
		row = AddSliderRow(body, row, label .. " " .. axis:upper(), minValue, maxValue, function()
			return select(index, GetValue())
		end, function(value)
			SetValue(axis, value)
		end)

		if group then
			Track(body, row, unit, group, key)
		end
	end

	return row
end

local function AddAnchorRow(body, previous, label, minValue, maxValue, GetValue, SetValue, points)
	local row = CreateRow(body, previous, label, ANCHOR_ROW_HEIGHT)
	local picker = ns:CreateAnchorPicker(row, GetValue, SetValue, minValue, maxValue, points)

	picker:SetPoint("LEFT", row, "LEFT", CONTROL_COLUMN, 0)

	body.refreshers[#body.refreshers + 1] = function()
		picker:Refresh()
	end

	return RegisterControl(body, row, picker)
end

local function AddMediaRow(body, previous, label, mediaType, GetValue, SetValue)
	return AddControlRow(body, previous, label, DROPDOWN_OFFSET, function(row)
		return ns:CreateMediaDropdown(row, mediaType, GetValue, SetValue)
	end, function(dropdown)
		dropdown:GenerateMenu()
	end)
end

local function AddFontRows(body, row, storageUnit, key, prefix)
	local function Label(noun)
		return ((prefix .. noun):gsub("^%l", string.upper))
	end

	local minSize, maxSize = ns:GetFontSizeRange()

	row = Track(body, AddMediaRow(body, row, Label("font"), "font", function()
		return ns:GetTextFont(storageUnit, key)
	end, function(name)
		ns:SetTextFont(storageUnit, key, name)
	end), storageUnit, "fonts", key)

	if storageUnit ~= ALL_KEY then
		row = Track(body, AddSliderRow(body, row, Label("font size"), minSize, maxSize, function()
			return ns:GetTextFontSize(storageUnit, key)
		end, function(value)
			ns:SetTextFontSize(storageUnit, key, value)
		end), storageUnit, "fontSizes", key)
	end

	row = Track(body, AddDropdownRow(body, row, Label("outline"), ns:GetFontOutlines(), function()
		return ns:GetTextOutline(storageUnit, key)
	end, function(value)
		ns:SetTextOutline(storageUnit, key, value)
	end), storageUnit, "outlines", key)

	row = Track(body, AddToggleRow(body, row, Label("shadow"), function()
		return ns:HasTextShadow(storageUnit, key)
	end, function(value)
		ns:SetTextShadow(storageUnit, key, value)
	end), storageUnit, "shadows", key)

	return Track(body, AddToggleRow(body, row, Label("smooth text"), function()
		return ns:IsTextSmooth(storageUnit, key)
	end, function(value)
		ns:SetTextSmooth(storageUnit, key, value)
	end), storageUnit, "smoothTexts", key)
end

local function BuildGeneralPage(body)
	AddSection(body, "Bars")

	local row = AddMediaRow(body, nil, "Bar texture", "statusbar", function()
		return ns.db.texture or ns.Defaults.texture
	end, function(name)
		ns.db.texture = name
		ns:ApplyMedia()
	end)

	AddSliderRow(body, row, "Inner shade size", ns.SHADE_SIZE_MIN, ns.SHADE_SIZE_MAX, function()
		return ns:GetShadeSize()
	end, function(value)
		ns:SetShadeSize(value)
	end)

	AddSection(body, "Tags")

	AddSliderRow(body, nil, "Icon tag size", ICON_SIZE_MIN, ICON_SIZE_MAX, function()
		return ns:GetIconTagSize()
	end, function(value)
		ns:SetIconTagSize(value)
	end)

	ReflowBody(body)
end

local function BuildFramePage(body, unit)
	AddSection(body, "Frame")

	local row = AddToggleRow(body, nil, "Enable this frame", function()
		return ns:IsUnitEnabled(unit)
	end, function(value)
		ns:SetUnitEnabled(unit, value)
		StaticPopup_Show(RELOAD_POPUP)
	end)

	for index, size in ipairs(SIZE_ROWS) do
		row = AddSliderRow(body, row, size.label, size.min, size.max, function()
			return math.floor(select(index, ns:GetUnitSizes(unit)) + 0.5)
		end, function(value)
			ns:SetUnitSize(unit, size.field, value)
		end)
	end

	if ns:HasUnitSpacing(unit) then
		row = AddSliderRow(body, row, "Gap between units", SPACING_MIN, SPACING_MAX, function()
			return ns:GetUnitSpacing(unit)
		end, function(value)
			ns:SetUnitSpacing(unit, value)
		end)
	end

	if unit == "party" then
		row = AddDropdownRow(body, row, "Growth", GROWTH_OPTIONS, function()
			return ns:GetPartyGrowth()
		end, function(growth)
			ns:SetPartyGrowth(growth)
		end)

		AddToggleRow(body, row, "Show the player", function()
			return ns:IsPartyPlayerShown()
		end, function(value)
			ns:SetPartyPlayerShown(value)
		end)
	end

	AddSection(body, "Position", true)

	AddAxisRows(body, nil, "Position", POSITION_MIN, POSITION_MAX, function()
		return ns:GetUnitOffset(unit)
	end, function(axis, value)
		ns:SetUnitOffset(unit, axis, value)
	end)

	ReflowBody(body)
end

local function SetRowEnabled(entry, enabled)
	local labelColor = enabled and NORMAL_FONT_COLOR or GRAY_FONT_COLOR
	local control = entry.control
	local isEditBox = control.IsObjectType and control:IsObjectType("EditBox")
	local controlColor = (enabled and isEditBox) and HIGHLIGHT_FONT_COLOR or labelColor

	if control.SetEnabled then
		control:SetEnabled(enabled)
	end

	if control.SetTextColor then
		control:SetTextColor(controlColor:GetRGB())
	end

	entry.row.Label:SetTextColor(labelColor:GetRGB())
end

local function ApplyRowState(entry)
	SetRowEnabled(entry, not entry.locked and (not entry.IsEnabled or entry.IsEnabled()))
end

local function AnchorOptions(element)
	local options = {}

	for _, point in ipairs(ns:GetAnchorPoints(element)) do
		options[#options + 1] = { value = point, label = point }
	end

	return options
end

local function AddSideRows(body, row, storageUnit, key, sides, matchLabel, IsShown)
	local from = #body.controls + 1

	row = AddShownRow(body, row, matchLabel, storageUnit, key .. "Match", function()
		ns:DeferMethod(ns, "UpdatePixelGeometry")
		ReflowBody(body)
	end)

	TagRows(body, from, IsShown)

	from = #body.controls + 1

	row = AddSizeRow(body, row, "Size", ICON_SIZE_MIN, SIZE_MAX, storageUnit, key)

	TagRows(body, from, function()
		return IsShown() and not ns:IsElementShown(storageUnit, key .. "Match")
	end)

	from = #body.controls + 1

	row = AddAnchorRow(body, row, "Anchor", OFFSET_MIN, OFFSET_MAX, function()
		local x, y = ns:GetElementOffset(storageUnit, key)
		return ns:GetElementAnchor(storageUnit, key), x, y
	end, function(point, x, y)
		ns:SetElementAnchor(storageUnit, key, point)
		ns:SetElementOffset(storageUnit, key, "x", x)
		ns:SetElementOffset(storageUnit, key, "y", y)
		ReflowBody(body)
	end, sides)

	Track(body, row, storageUnit, "anchors", key, "offsets")

	local gapFrom = #body.controls + 1

	row = AddSizeRow(body, row, "Gap", SPACING_MIN, SPACING_MAX, storageUnit, key .. "Gap")

	TagShownRows(body, gapFrom, function()
		return ns:GetElementAnchor(storageUnit, key) ~= "CENTER"
	end)

	TagRows(body, from, IsShown)

	return row
end

local function AddCastbarIconRows(body, row, storageUnit, key, noun, sides)
	local function IsShown()
		return ns:IsElementShown(storageUnit, key)
	end

	row = AddToggleRow(body, row, "Show " .. noun, IsShown, function(value)
		ns:SetElementShown(storageUnit, key, value)
		ReflowBody(body)
	end)

	return AddSideRows(body, row, storageUnit, key, sides, "Match " .. noun .. " to cast bar height", IsShown)
end

local SHOW_ROWS = {
	powerbar = function(body, row, unit)
		row = AddToggleRow(body, row, "Show", function()
			return ns:IsUnitPowerShown(unit)
		end, function(value)
			ns:SetUnitPowerEnabled(unit, value)
		end)

		row = AddToggleRow(body, row, "Only on healers", function()
			return ns:IsHealerPowerOnly(unit)
		end, function(value)
			ns:SetHealerPowerOnly(unit, value)
		end)

		return AddToggleRow(body, row, "Hide on friendly NPCs", function()
			return ns:IsHidingFriendlyNPCPower(unit)
		end, function(value)
			ns:SetHideFriendlyNPCPower(unit, value)
		end)
	end,
}

local MAIN_ROWS = {
	castbar = function(body, row, unit, key, shared)
		local function IsBoxed()
			local placement = ns:GetElementPlacement(unit, key)
			return placement == ns.PLACEMENT_OUTSIDE or placement == ns.PLACEMENT_FREE
		end

		if shared then
			row = AddToggleRow(body, row, "Show spark", function()
				return ns:IsSparkShown()
			end, function(value)
				ns:SetSparkShown(value)
				ReflowBody(body)
			end)

			local sparkFrom = #body.controls + 1

			row = AddDropdownRow(body, row, "Spark style", ns:GetSparkStyles(), function()
				return ns:GetSparkStyle()
			end, function(value)
				ns:SetSparkStyle(value)
			end)

			TagRows(body, sparkFrom, function()
				return ns:IsSparkShown()
			end)
		else
			row = AddSizeRow(body, row, "Height", SIZE_MIN, SIZE_MAX, unit, "castbar")

			local widthMatchFrom = #body.controls + 1

			row = AddShownRow(body, row, "Match cast bar to frame width", unit, "castbarWidthMatch", function()
				ns:DeferMethod(ns, "UpdatePixelGeometry")
				ReflowBody(body)
			end)

			local widthFrom = #body.controls + 1

			row = AddSizeRow(body, row, "Width", 20, 400, unit, "castbarWidth")

			TagShownRows(body, widthMatchFrom, IsBoxed)

			TagRows(body, widthFrom, function()
				return not ns:IsElementShown(unit, "castbarWidthMatch")
			end)

			if unit == "player" then
				row = AddShownRow(body, row, "Show latency", unit, "castbarLatency")
			end
		end

		return row
	end,
}

local DETAIL_ROWS = {
	portrait = function(body, row, unit, key, shared)
		local function IsShown()
			return ns:IsElementShown(unit, key)
		end

		AddSection(body, "Portrait")

		local from = #body.controls + 1

		row = AddDropdownRow(body, row, "Style", ns:GetPortraitStyles(), function()
			return ns:GetPortraitStyle(unit)
		end, function(value)
			ns:SetPortraitStyle(unit, value)
			ReflowBody(body)
		end)

		Track(body, row, unit, "modes", "portrait")

		if shared then
			return row
		end

		TagRows(body, from, IsShown)

		from = #body.controls + 1

		row = AddShownRow(body, row, "Mirror portrait", unit, "portraitMirror")

		TagRows(body, from, function()
			return IsShown() and ns:GetPortraitStyle(unit) == "portrait"
		end)

		return AddSideRows(body, row, unit, key, ICON_SIDES, "Match portrait to frame height", IsShown)
	end,
	castbar = function(body, row, unit, key, shared)
		if not shared then
			AddSection(body, "Icon")
			row = AddCastbarIconRows(body, row, unit, "castbarIcon", "icon", ICON_SIDES)
		end

		AddSection(body, "Shield")

		if not shared then
			row = AddCastbarIconRows(body, row, unit, "castbarShield", "shield", SHIELD_SIDES)
		else
			row = AddDropdownRow(body, row, "Shield style", ns:GetShieldStyles(), function()
				return ns:GetShieldStyle()
			end, function(value)
				ns:SetShieldStyle(value)
			end)
		end

		AddSection(body, "Spell name")
		row = AddFontRows(body, row, unit, "castbarText", "")

		if not shared then
			row = AddSliderRow(body, row, "Max width (0 = unlimited)", 0, 300, function()
				return ns:GetElementWidth(unit, "castbarText")
			end, function(value)
				ns:SetElementWidth(unit, "castbarText", value)
			end)

			Track(body, row, unit, "widths", "castbarText")
		end

		AddSection(body, "Cast time")
		return AddFontRows(body, row, unit, "castbarTime", "")
	end,
	swingtimer = function(body, row, unit, _, shared)
		if not shared then
			AddSection(body, "Swing timer")
			row = AddShownRow(body, row, "Only show in combat", unit, "swingtimerCombat")
			row = AddShownRow(body, row, "Show timer", unit, "swingtimerTime")

			for _, entry in ipairs(SWING_BARS) do
				row = AddShownRow(body, row, "Show " .. entry.label:lower() .. " bar", unit, entry.key)
			end

			local growFrom = #body.controls + 1

			row = AddDropdownRow(body, row, "Grow direction", SWING_GROWTH_OPTIONS, function()
				return ns:IsElementShown(unit, "swingtimerUp") and "UP" or "DOWN"
			end, function(value)
				ns:SetElementShown(unit, "swingtimerUp", value == "UP")
			end)

			Track(body, row, unit, "elements", "swingtimerUp")

			TagRows(body, growFrom, function()
				return ns:GetElementPlacement(unit, "swingtimer") == ns.PLACEMENT_FREE
			end)

			row = AddShownRow(body, row, "Separate bars", unit, "swingtimerSeparate", function()
				ReflowBody(body)
			end)

			local gapFrom = #body.controls + 1

			row = AddSizeRow(body, row, "Gap between bars", SPACING_MIN, SPACING_MAX, unit, "swingtimerGap")

			TagRows(body, gapFrom, function()
				return ns:IsElementShown(unit, "swingtimerSeparate")
			end)
		end

		AddSection(body, "Timer text")
		row = AddFontRows(body, row, unit, "swingtimerTime", "")

		AddSection(body, "Bar colors")

		for _, entry in ipairs(SWING_BARS) do
			row = AddElementColorRow(body, row, entry.label .. " color", unit, entry.key)
		end

		return row
	end,
	threat = function(body, row, unit, key, shared)
		AddSection(body, "Color")

		row = AddDropdownRow(body, row, "Color", ns:GetThreatColorModes(), function()
			return ns:GetThreatColorMode(unit)
		end, function(value)
			ns:SetElementColorMode(unit, key, value)
		end)

		Track(body, row, unit, "modes", key)

		row = AddElementColorRow(body, row, "Custom color", unit, key)
		row = AddElementOpacityRow(body, row, "Opacity", unit, key)

		if shared then
			return row
		end

		return AddShownRow(body, row, "Color border", unit, "threatBorder")
	end,
	[ns.DISPEL_SECTION] = function(body, row, unit, _, shared)
		if shared then
			return row
		end

		AddSection(body, "Highlights")

		for _, entry in ipairs(DISPEL_ROWS) do
			row = AddShownRow(body, row, entry.label, unit, entry.key)
		end

		return row
	end,
}

local ICON_STYLE_ROWS = {
	quest = { ns.GetQuestIconStyles, ns.GetQuestIconStyle, ns.SetQuestIconStyle },
	grouprole = { ns.GetRoleIconStyles, ns.GetRoleIconStyle, ns.SetRoleIconStyle },
	pvp = { ns.GetPvPIconStyles, ns.GetPvPIconStyle, ns.SetPvPIconStyle },
}

local COLOR_ROWS = {
	healthbar = function(body, row, unit, _, shared)
		if shared then
			return row
		end

		return AddShownRow(body, row, "Color by dispellable debuff", unit, "healthbarDispel")
	end,
	powerbar = function(body, row, unit, _, shared)
		if not shared then
			row = AddShownRow(body, row, "Show cost prediction", unit, "powerbarCost")
		end

		row = AddElementColorRow(body, row, "Cost prediction color", unit, "powerbarCost")

		return AddElementOpacityRow(body, row, "Cost prediction opacity", unit, "powerbarCost")
	end,
	castbar = function(body, row, unit)
		return AddElementColorRow(body, row, "Not interruptible color", unit, "castbarUninterruptible")
	end,
}

local function AddExtraRows(builders, body, row, unit, key, shared)
	local AddRows = builders[key]
	return AddRows and AddRows(body, row, unit, key, shared) or row
end

local function BuildElementPage(body, unit, info)
	local shared = unit == ALL_KEY
	local key = info.key
	local iconStyle = ICON_STYLE_ROWS[key]
	local row

	local function IsDetached()
		return ns:GetElementPlacement(unit, key) == ns.PLACEMENT_FREE
	end

	local function IsAttached()
		local placement = ns:GetElementPlacement(unit, key)
		return placement == ns.PLACEMENT_OUTSIDE or placement == ns.PLACEMENT_ABOVE
	end

	local function IsStacked()
		return not IsDetached()
	end

	local function NotInSpot()
		return not info.InSpot()
	end

	if not shared then
		AddSection(body, info.section or "General")

		if not info.noShow then
			row = AddShownRow(body, nil, "Show", unit, key, function()
				ReflowBody(body)
			end)
		elseif SHOW_ROWS[key] then
			row = SHOW_ROWS[key](body, nil, unit)
		end

		if info.tag then
			row = AddTagEditRow(body, row, "Tag", info.label, function()
				return ns:GetElementTag(unit, key)
			end, function(text)
				ns:SetElementTag(unit, key, text)
			end)

			Track(body, row, unit, "tags", key)
		end

		if info.InSpot then
			local note = CreateRow(body, row, "")

			note.Label:SetPoint("RIGHT", note, "RIGHT", -ROW_LABEL_INSET, 0)
			note.Label:SetFontObject("GameFontHighlight")
			note.Label:SetJustifyH("LEFT")
			TagShownRows(body, #body.controls, info.InSpot)
			body.refreshers[#body.refreshers + 1] = function()
				note.Label:SetText(('In spot "%s" - position comes from the spot'):format(info.InSpot() or ""))
			end
			row = note
		end

		local spotFrom = #body.controls + 1

		if ns:HasElementAttach(key) then
			row = AddDropdownRow(body, row, "Attach to", ns:GetElementAttachments(), function()
				return ns:GetElementAttach(unit, key)
			end, function(value)
				ns:SetElementAttach(unit, key, value)
			end)

			Track(body, row, unit, "attachments", key)
		end

		if not info.noSize and ns:HasElementSize(key) then
			local label = info.sizeLabel or (info.bar and "Height" or "Size")

			row = AddSizeRow(body, row, label, ns.Defaults.elements[key].size.min or SIZE_MIN, SIZE_MAX, unit, key)
		end

		if info.InSpot then
			TagShownRows(body, spotFrom, NotInSpot)
		end

		if ns:HasElementWidth(key) then
			row = AddSliderRow(body, row, "Max width (0 = unlimited)", 0, 300, function()
				return ns:GetElementWidth(unit, key)
			end, function(value)
				ns:SetElementWidth(unit, key, value)
			end)

			Track(body, row, unit, "widths", key)
		end

		if ns:HasElementLevel(key) then
			local minLevel, maxLevel = ns:GetElementLevelRange()

			row = AddSliderRow(body, row, "Frame level", minLevel, maxLevel, function()
				return ns:GetElementLevel(unit, key)
			end, function(value)
				ns:SetElementLevel(unit, key, value)
			end)

			Track(body, row, unit, "levels", key)
		end

		row = AddExtraRows(MAIN_ROWS, body, row, unit, key, shared)

		local positionFrom = #body.controls + 1

		AddSection(body, "Position", true)

		local hasAnchor = ns:HasElementAnchor(key) and not info.noAnchor
		local anchorGrid = hasAnchor and not info.tag and not info.noOffset

		if hasAnchor and not anchorGrid then
			row = AddDropdownRow(body, row, info.tag and "Alignment" or "Anchor", AnchorOptions(key), function()
				return ns:GetElementAnchor(unit, key)
			end, function(point)
				ns:SetElementAnchor(unit, key, point)
			end)

			Track(body, row, unit, "anchors", key)
		end

		if ns:HasElementPlacement(key) then
			row = AddDropdownRow(body, row, "Placement", ns:GetPlacements(key), function()
				return ns:GetElementPlacement(unit, key)
			end, function(placement)
				ns:SetElementPlacement(unit, key, placement)
				ReflowBody(body)
			end)

			Track(body, row, unit, "placements", key)
		end

		if ns:HasFreePlacement(key) then
			local from = #body.controls + 1

			row = AddDropdownRow(body, row, "Anchor frame", ns:GetAnchorFrames(), function()
				return ns:GetElementAnchorFrame(unit, key)
			end, function(value)
				ns:SetElementAnchorFrame(unit, key, value)
			end)

			Track(body, row, unit, "anchorFrames", key)
			TagRows(body, from, IsDetached)

			from = #body.controls + 1

			if not info.noWidth then
				row = AddSizeRow(body, row, "Width", 40, 400, unit, key .. "Width")
			end

			row = AddAnchorRow(body, row, "Anchor", POSITION_MIN, POSITION_MAX, function()
				local x, y = ns:GetElementPosition(unit, key)
				return ns:GetElementPositionPoint(unit, key), x, y
			end, function(point, x, y)
				ns:SetElementPositionPoint(unit, key, point)
				ns:SetElementPosition(unit, key, "x", x)
				ns:SetElementPosition(unit, key, "y", y)
			end)

			Track(body, row, unit, "positions", key)
			TagRows(body, from, IsDetached)
		end

		local offsetFrom = #body.controls + 1

		if anchorGrid then
			row = AddAnchorRow(body, row, "Anchor", OFFSET_MIN, OFFSET_MAX, function()
				local x, y = ns:GetElementOffset(unit, key)
				return ns:GetElementAnchor(unit, key), x, y
			end, function(point, x, y)
				ns:SetElementAnchor(unit, key, point)
				ns:SetElementOffset(unit, key, "x", x)
				ns:SetElementOffset(unit, key, "y", y)
			end)

			Track(body, row, unit, "anchors", key, "offsets")
		elseif not info.noOffset then
			row = AddAxisRows(body, row, "Offset", OFFSET_MIN, OFFSET_MAX, function()
				return ns:GetElementOffset(unit, key)
			end, function(axis, value)
				ns:SetElementOffset(unit, key, axis, value)
			end, unit, "offsets", key)
		end

		if ns:HasElementPlacement(key) then
			TagShownRows(body, offsetFrom, IsAttached)
		end

		if info.InSpot then
			TagShownRows(body, positionFrom, NotInSpot)
		end

		if ns:HasElementPixelSnap(key) then
			local from = #body.controls + 1

			row = AddToggleRow(body, row, "Snap frame width to fit the bars", function()
				return ns:IsElementPixelSnapped(unit, key)
			end, function(value)
				ns:SetElementPixelSnapped(unit, key, value)
			end)

			Track(body, row, unit, "pixels", key)

			TagShownRows(body, from, IsStacked)
		end
	end

	if shared and MAIN_ROWS[key] then
		AddSection(body, info.section or "General")
		row = AddExtraRows(MAIN_ROWS, body, row, unit, key, shared)
	end

	row = AddExtraRows(DETAIL_ROWS, body, row, unit, key, shared)

	AddSection(body, "Style")

	if ns:HasElementLayout(key) then
		row = AddDropdownRow(body, row, "Style", ns:GetElementLayouts(), function()
			return ns:GetElementLayout(unit, key)
		end, function(value)
			ns:SetElementLayout(unit, key, value)
		end)

		Track(body, row, unit, "layouts", key)
	end

	if iconStyle and shared then
		row = AddDropdownRow(body, row, "Icon style", iconStyle[1](ns), function()
			return iconStyle[2](ns)
		end, function(value)
			iconStyle[3](ns, value)
		end)
	end

	if ns:HasElementColorMode(key) then
		AddSection(body, "Color")

		row = AddDropdownRow(body, row, "Color", ns:GetBarColorModes(), function()
			return ns:GetElementColorMode(unit, key)
		end, function(value)
			ns:SetElementColorMode(unit, key, value)
		end)

		Track(body, row, unit, "modes", key)

		row = AddElementColorRow(body, row, "Custom color", unit, key)

		row = AddExtraRows(COLOR_ROWS, body, row, unit, key, shared)
	end

	if ns:HasElementBackground(key) then
		AddSection(body, "Background")

		row = AddDropdownRow(body, row, "Background", ns:GetBackgroundModes(), function()
			return ns:GetElementBackgroundMode(unit, key)
		end, function(value)
			ns:SetElementBackgroundMode(unit, key, value)
		end)

		Track(body, row, unit, "bgModes", key)

		row = AddColorRow(body, row, "Background color", function()
			return ns:GetElementBackgroundColor(unit, key)
		end, function(r, g, b)
			ns:SetElementBackgroundColor(unit, key, r, g, b)
		end)

		Track(body, row, unit, "bgColors", key)

		row = AddOpacityRow(body, row, "Background opacity", function()
			return ns:GetElementBackgroundAlpha(unit, key)
		end, function(value)
			ns:SetElementBackgroundAlpha(unit, key, value)
		end)

		Track(body, row, unit, "bgAlphas", key)
	end

	if info.tag then
		AddSection(body, "Font")
		AddFontRows(body, row, unit, key, "")
	end

	ReflowBody(body)
end

local PREDICTION_SECTION = ns.PREDICTION_SECTION

local PREDICTION_DESCRIPTION = "Incoming healing and absorbs are drawn inside the health bar. An "
	.. "amount that does not fit is marked at the bar's edge rather than drawn past it."

local PREDICTION_LABELS = {
	healingPlayer = "Your incoming heals",
	healingOther = "Other incoming heals",
	damageAbsorb = "Damage absorbs",
	healAbsorb = "Heal absorbs",
	tempLoss = "Max health loss",
}

local function AddDescriptionRow(body, previous, text)
	local description = ns:CreateDescription(body, PAGE_WIDTH - LABEL_INSET, text)
	local row = CreateRow(body, previous, nil, description:GetHeight())

	description:SetParent(row)
	description:SetPoint("TOPLEFT", row, "TOPLEFT", LABEL_INSET, 0)

	return row
end

local function BuildPredictionPage(body, unit)
	local row = AddDescriptionRow(body, nil, PREDICTION_DESCRIPTION)

	for _, element in ipairs(ns.PREDICTION_ELEMENTS) do
		AddSection(body, PREDICTION_LABELS[element])

		if unit ~= ALL_KEY then
			row = AddShownRow(body, row, "Show", unit, element)
		end

		row = AddElementColorRow(body, row, "Color", unit, element)
		row = AddElementOpacityRow(body, row, "Opacity", unit, element)
	end

	ReflowBody(body)
end

local function CustomTextEntries()
	local entries = {
		{ key = "name", label = "Name text", locked = true },
		{ key = "health", label = "Health text", locked = true },
	}

	for _, entry in ipairs(ns:GetCustomTexts()) do
		entries[#entries + 1] = { key = entry.key, label = entry.label }
	end

	return entries
end

local function CustomTextLabel(key)
	for _, entry in ipairs(CustomTextEntries()) do
		if entry.key == key then
			return entry.label
		end
	end
end

local function GateMouseWheel(scroll)
	local OnMouseWheel = scroll:GetScript("OnMouseWheel")

	scroll:SetScript("OnMouseWheel", function(self, value)
		if self.scrollable then
			OnMouseWheel(self, value)
		end
	end)
end

local function FitBody(body)
	body:SetHeight(body.contentHeight)

	if body.container then
		UpdateScrollBar(body.container.scroll, body.container.scrollBar, body)
	elseif body.OnFit then
		body.OnFit()
	end
end

local function CloseSection(card, top, height)
	card:SetShown(height > 0)

	if height == 0 then
		return top - SECTION_GAP
	end

	card:SetBodyHeight(height)

	return top + card:GetHeight()
end

function ReflowBody(body)
	local y, card, top, height = 0, nil, 0, 0
	local shown, anchor, offset

	for _, entry in ipairs(body.controls) do
		if entry.card then
			if card then
				y = CloseSection(card, top, height)
			end

			card, height = entry.card, 0
			top = y > 0 and y + SECTION_GAP or (body.container or body.pageTop) and card.outset or 0
			card:ClearAllPoints()
			ns:SetPoint(card, "TOPLEFT", body, "TOPLEFT", card.outset, -top)
			ns:SetPoint(card, "TOPRIGHT", body, "TOPRIGHT", -card.outset, -top)
		else
			shown = not entry.IsShown or entry.IsShown()

			if card then
				anchor, offset = card.Body, height
				height = shown and math.max(height, 1) or height
				shown = shown and not card:IsCollapsed()
			else
				anchor, offset = body, y
			end

			entry.row:SetShown(shown)

			if shown then
				offset = offset > 1 and offset + ROW_SPACING or 0
				entry.row:ClearAllPoints()
				ns:SetPoint(entry.row, "TOPLEFT", anchor, "TOPLEFT", 0, -offset)
				ns:SetPoint(entry.row, "TOPRIGHT", anchor, "TOPRIGHT", 0, -offset)
				offset = offset + entry.row:GetHeight()

				if card then
					height = offset
				else
					y = offset
				end
			end

			if entry.IsEnabled and entry.control then
				ApplyRowState(entry)
			end
		end
	end

	if card then
		y = CloseSection(card, top, height)
	end

	body.contentHeight = y > 0 and y + PAGE_BOTTOM or 0
	FitBody(body)
end

function UpdateScrollBar(scroll, scrollBar, content)
	local viewport = scroll:GetHeight()
	local overflow = content:GetHeight() - viewport

	if overflow <= 1 then
		content:SetHeight(viewport)
		scroll:SetVerticalScroll(0)
		overflow = 0
	end

	scroll.scrollable = overflow > 0
	scrollBar:SetShown(scroll.scrollable)
end

local function BuildCustomTextPage(body, unit)
	body.selectedTextKey = body.selectedTextKey or "name"
	body.fieldsByKey = body.fieldsByKey or {}

	local function ForgetFields(key)
		if body.fieldsByKey[key] then
			body.fieldsByKey[key]:Hide()
			body.fieldsByKey[key] = nil
		end
	end

	local function ShowFields()
		local key = body.selectedTextKey
		local fields = body.fieldsByKey[key]

		if not fields then
			fields = CreateBody(body)
			fields:SetPoint("TOPLEFT", body.strip, "BOTTOMLEFT", 0, -PAGE_GAP)
			fields:SetPoint("RIGHT", body, "RIGHT", 0, 0)

			BuildElementPage(fields, unit, { key = key, label = CustomTextLabel(key), tag = true })
			fields:SetHeight(fields.contentHeight)

			body.fieldsByKey[key] = fields
		end

		for otherKey, other in next, body.fieldsByKey do
			other:SetShown(otherKey == key)
		end

		body.fields = fields
		RefreshPage({ content = fields })

		body.contentHeight = body.strip:GetHeight() + PAGE_GAP + fields.contentHeight
		FitBody(body)
	end

	function body:Resync()
		for key in next, body.fieldsByKey do
			if not CustomTextLabel(key) then
				ForgetFields(key)
			end
		end

		if not CustomTextLabel(body.selectedTextKey) then
			body.selectedTextKey = "name"
		end

		body.strip:SetEntries(CustomTextEntries(), body.selectedTextKey)
		ShowFields()
	end

	local function SelectText(key)
		body.selectedTextKey = key
		body.strip:SetEntries(CustomTextEntries(), key)
		ShowFields()
	end

	local function CreateText(label)
		local key = ns:AddCustomTextElement(label)

		body.selectedTextKey = key
		body.strip:SetEntries(CustomTextEntries(), key)
		ShowFields()
	end

	local function RenameText(key, label)
		ns:RenameCustomTextElement(key, label)
		body.strip:SetEntries(CustomTextEntries(), body.selectedTextKey)
		ForgetFields(key)

		if body.selectedTextKey == key then
			ShowFields()
		end
	end

	local function DoDeleteText(key)
		if body.selectedTextKey == key then
			local entries = CustomTextEntries()

			for index, entry in ipairs(entries) do
				if entry.key == key then
					body.selectedTextKey = entries[index - 1] and entries[index - 1].key or "name"
					break
				end
			end
		end

		ns:RemoveCustomTextElement(key)
		ForgetFields(key)
		body.strip:SetEntries(CustomTextEntries(), body.selectedTextKey)
		ShowFields()
	end

	local function DeleteText(key)
		StaticPopup_Show(DELETE_POPUP, CustomTextLabel(key), nil, function()
			DoDeleteText(key)
		end)
	end

	body.strip = ns:CreateEditableTabStrip(body, PAGE_WIDTH, SelectText, CreateText, RenameText, DeleteText)
	body.strip:SetPoint("TOPLEFT", body, "TOPLEFT", 0, 0)

	body.refreshers[1] = function()
		RefreshRows(body.fields)
	end

	body.strip:SetEntries(CustomTextEntries(), body.selectedTextKey)
	ShowFields()
end

local SPOTS_DESCRIPTION = "Icons in a spot share one position. Only the first active icon is shown."

local SPOT_ROW = {
	height = 42,
	nameY = 4,
	nameWidth = 150,
	buttonGap = 8,
	positionWidth = 80,
}

local function ElementLabel(key)
	for _, info in ipairs(ELEMENTS) do
		if info.key == key then
			return info.label
		end
	end

	return key
end

local function SpotLabel(key)
	for _, entry in ipairs(ns:GetPriorityGroups()) do
		if entry.key == key then
			return entry.label
		end
	end
end

local function SpotMembers(unit, key)
	local members = {}

	for _, element in ipairs(ns:GetPriorityMembers(unit, key)) do
		if unit == ALL_KEY or ns:HasElement(unit, element) then
			members[#members + 1] = element
		end
	end

	return members
end

local function ResyncStatusPages()
	ResyncPages(STATUS_SECTION)
end

local SPOTS_WHOLE = {
	Own = function(unit)
		return ns:HasOwnPriorityMembers(unit)
	end,
	Share = function(unit)
		ns:ClearPriorityMembers(unit)
		ResyncStatusPages()
	end,
	Copy = function(fromUnit, toUnit)
		ns:CopyPriorityMembers(fromUnit, toUnit)
		ResyncStatusPages()
	end,
}

local function BuildStatusPage(body, unit)
	local shared = unit == ALL_KEY
	local keys = {}
	local tiles, settings, spotFrames = {}, {}, {}
	local grid = CreateBody(body)
	local tileRow, spotsRow, newRow, tile, getValue, setValue

	for _, key in ipairs(STATUS_GRID.keys) do
		if shared or ns:HasElement(unit, key) then
			keys[#keys + 1] = key
		end
	end

	grid.pageTop = true
	grid:SetPoint("TOPLEFT", body, "TOPLEFT", 0, 0)
	grid:SetPoint("RIGHT", body, "RIGHT", 0, 0)

	local function TileLabel(key)
		for _, element in ipairs(ELEMENTS) do
			if element.key == key then
				return element.tile or (element.label:gsub(" icon$", ""))
			end
		end
	end

	local function SpotOf(key)
		local spot = ns:GetPriorityGroupOf(unit, key)

		return spot, spot and tIndexOf(SpotMembers(unit, spot), key)
	end

	local function Layout()
		local selected = settings[body.selectedKey]
		local spot, index

		for _, other in pairs(settings) do
			other:SetShown(other == selected)
		end

		for key, button in pairs(tiles) do
			spot, index = SpotOf(key)
			button:SetSelected(key == body.selectedKey)
			button:SetSubText(spot and ("%s #%d"):format(SpotLabel(spot), index) or nil)
		end

		body.contentHeight = grid.contentHeight + (selected and selected.contentHeight + SECTION_GAP - PAGE_BOTTOM or 0)
		FitBody(body)
	end

	local function Select(key)
		local info

		body.selectedKey = key

		if not settings[key] then
			if tiles[key] then
				for _, element in ipairs(ELEMENTS) do
					if element.key == key then
						info = CopyTable(element)
						info.section = TileLabel(key)
					end
				end

				info.InSpot = function()
					local spot = SpotOf(key)
					return spot and SpotLabel(spot)
				end
			else
				info = { key = key, section = SpotLabel(key), noShow = true }
			end

			settings[key] = CreateBody(body)
			settings[key]:SetPoint("TOPLEFT", grid, "BOTTOMLEFT", 0, PAGE_BOTTOM - SECTION_GAP)
			settings[key]:SetPoint("RIGHT", body, "RIGHT", 0, 0)
			settings[key].titleCard = #body.cards + 1
			BuildElementPage(settings[key], unit, info)
			settings[key].titleCard = body.cards[settings[key].titleCard]
			settings[key].OnFit = Layout
		end

		RefreshRows(settings[key])
		ReflowBody(settings[key])

		if currentPage and currentPage.content == body then
			ShowMarks()
		end
	end

	local function MemberMenu(slot, spot, element)
		ns:ShowMenu(slot, {
			{ text = "Move earlier", func = function()
				ns:MovePriorityMember(unit, spot, element, -1)
				ResyncStatusPages()
			end },
			{ text = "Move later", func = function()
				ns:MovePriorityMember(unit, spot, element, 1)
				ResyncStatusPages()
			end },
			{ text = "Remove", func = function()
				ns:RemovePriorityMember(unit, spot, element)
				ResyncStatusPages()
			end },
		})
	end

	local function AddMenu(button, spot)
		local items = {}

		for _, element in ipairs(ns:GetPriorityCandidates(unit)) do
			items[#items + 1] = { text = ElementLabel(element), func = function()
				ns:AddPriorityMember(unit, spot, element)
				ResyncStatusPages()
			end }
		end

		if items[1] then
			ns:ShowMenu(button, items)
		end
	end

	local function SpotFrame(index)
		local frame = spotFrames[index]

		if frame then
			return frame
		end

		frame = CreateFrame("Frame", nil, spotsRow)
		frame:SetHeight(SPOT_ROW.height)
		frame:SetPoint("TOPLEFT", spotsRow, "TOPLEFT", 0, -(index - 1) * SPOT_ROW.height)
		frame:SetPoint("RIGHT", spotsRow, "RIGHT", 0, 0)

		if shared then
			frame.Name = ns:CreateEditBox(frame, function()
				return SpotLabel(frame.key) or ""
			end, function(text)
				if text ~= "" then
					ns:RenamePriorityGroup(frame.key, text)
				end

				ResyncStatusPages()
			end)
			frame.Name:SetSize(SPOT_ROW.nameWidth, BUTTON_HEIGHT)
		else
			frame.Name = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		end

		frame.Name:SetPoint("TOPLEFT", frame, "TOPLEFT", ROW_LABEL_INSET, -SPOT_ROW.nameY)

		frame.Info = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		frame.Info:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", ROW_LABEL_INSET, SPOT_ROW.nameY)

		frame.Sequence = ns:CreateIconSequence(frame, function(slot, element)
			MemberMenu(slot, frame.key, element)
		end)
		frame.Sequence:SetPoint("LEFT", frame, "LEFT", CONTROL_COLUMN, 0)

		frame.Add = ns:CreatePlusButton(frame, function(button)
			AddMenu(button, frame.key)
		end)
		frame.Add:SetPoint("LEFT", frame.Sequence, "RIGHT", SPOT_ROW.buttonGap, 0)

		if shared then
			frame.Remove = ns:CreateMinusButton(frame, function()
				StaticPopup_Show(DELETE_POPUP, SpotLabel(frame.key), nil, function()
					ns:RemovePriorityGroup(frame.key)
					ResyncStatusPages()
				end)
			end)
			frame.Remove:SetPoint("RIGHT", frame, "LEFT", TAG_BUTTON_RIGHT, 0)
		else
			frame.Position = ns:CreateButton(frame, "Position", function()
				Select(frame.key)
			end)
			frame.Position:SetSize(SPOT_ROW.positionWidth, BUTTON_HEIGHT)
			frame.Position:SetPoint("RIGHT", frame, "LEFT", TAG_BUTTON_RIGHT, 0)
		end

		spotFrames[index] = frame

		return frame
	end

	local function LayoutSpots()
		local spots = ns:GetPriorityGroups()
		local frame, members, entries, x, y

		for index, entry in ipairs(spots) do
			frame = SpotFrame(index)
			frame.key = entry.key
			members = SpotMembers(unit, entry.key)
			entries = {}

			for _, element in ipairs(members) do
				entries[#entries + 1] = { key = element, SetIcon = function(texture)
					ns:SetIndicatorIcon(texture, element)
				end }
			end

			if shared then
				frame.Name:Refresh()
				frame.Info:SetText(#members == 1 and "1 icon" or #members .. " icons")
			else
				x, y = ns:GetElementOffset(unit, entry.key)
				frame.Name:SetText(entry.label)
				frame.Info:SetText(("%s %d, %d - %dpx"):format(ns:GetElementAnchor(unit, entry.key), x, y, ns:GetElementSize(unit, entry.key)))
			end

			frame.Sequence:SetEntries(entries)
			frame:Show()
		end

		for index = #spots + 1, #spotFrames do
			spotFrames[index]:Hide()
		end

		spotsRow:SetHeight(math.max(1, #spots * SPOT_ROW.height))
	end

	AddSection(grid, "Shown icons", true)
	tileRow = CreateRow(grid, nil, nil, math.ceil(#keys / STATUS_GRID.columns) * (STATUS_GRID.tileHeight + STATUS_GRID.gap))

	for index, key in ipairs(keys) do
		if not shared then
			getValue = function()
				return ns:IsElementShown(unit, key)
			end
			setValue = function(value)
				ns:SetElementShown(unit, key, value)

				if settings[key] then
					RefreshRows(settings[key])
					ReflowBody(settings[key])
				end
			end
		end

		tile = ns:CreateIconTile(tileRow, TileLabel(key), function()
			Select(key)
		end, getValue, setValue)
		tile:SetHeight(STATUS_GRID.tileHeight)
		tile.column = (index - 1) % STATUS_GRID.columns
		tile.row = math.floor((index - 1) / STATUS_GRID.columns)
		ns:SetIndicatorIcon(tile.Icon, key)
		tiles[key] = tile
	end

	tileRow:SetScript("OnSizeChanged", function(_, width)
		local tileWidth = (width - 2 * STATUS_GRID.inset - (STATUS_GRID.columns - 1) * STATUS_GRID.gap) / STATUS_GRID.columns

		for _, button in pairs(tiles) do
			button:SetWidth(tileWidth)
			button:SetPoint("TOPLEFT", tileRow, "TOPLEFT", STATUS_GRID.inset + button.column * (tileWidth + STATUS_GRID.gap),
				-button.row * (STATUS_GRID.tileHeight + STATUS_GRID.gap))
		end
	end)

	AddSection(grid, "Shared spots", false, SPOTS_WHOLE)
	AddDescriptionRow(grid, nil, SPOTS_DESCRIPTION)
	spotsRow = CreateRow(grid, nil, nil, 1)

	if shared then
		newRow = CreateRow(grid, nil, nil, ROW_HEIGHT)
		ns:CreateButton(newRow, "New spot", function()
			ns:AddPriorityGroup(("Spot %d"):format(#ns:GetPriorityGroups() + 1))
			ResyncStatusPages()
		end):SetPoint("LEFT", newRow, "LEFT", ROW_LABEL_INSET, 0)
	end

	grid.OnFit = Layout

	function body:Resync()
		if not tiles[body.selectedKey] and not SpotLabel(body.selectedKey) then
			body.selectedKey = keys[1]
		end

		for key, other in pairs(settings) do
			if SpotLabel(key) then
				other.titleCard.Title:SetText(SpotLabel(key))
			end
		end

		LayoutSpots()
		ReflowBody(grid)
		Select(body.selectedKey)
	end

	hooksecurefunc(ns, "StoreGeometry", function()
		if body:IsVisible() then
			LayoutSpots()
		end
	end)

	body.refreshers[#body.refreshers + 1] = function()
		for _, button in pairs(tiles) do
			button:Refresh()
		end

		LayoutSpots()

		if settings[body.selectedKey] then
			RefreshRows(settings[body.selectedKey])
		end
	end

	LayoutSpots()
	ReflowBody(grid)
	Select(body.selectedKey or keys[1])
end

local AURA_SECTION = ns.AURA_SECTION
local AURA_FRAME = ""
local AURA_LOCKED_NOTICE = "Some settings are locked while aura information is restricted, "
	.. "such as in combat or encounters."

local function ResyncAuraPages()
	ResyncPages(AURA_SECTION)
end

local function AddButtonRow(body, previous, label, options, GetValue, SetValue, CreateButton)
	local button

	local row = AddControlRow(body, previous, label, DROPDOWN_OFFSET, function(controlRow)
		local dropdown = ns:CreateDropdown(controlRow, options, GetValue, SetValue)

		button = CreateButton(controlRow)
		button:SetPoint("LEFT", dropdown.IncrementButton, "RIGHT", TAG_BUTTON_OFFSET, 0)

		return dropdown
	end, function(dropdown)
		dropdown:GenerateMenu()
	end)

	return row
end

local function BuildAuraFields(fields, unit, key, Reflow, Rebuild)
	local function Get(field)
		return function()
			return ns:GetAuraValue(unit, key, field)
		end
	end

	local function Set(field, reflow)
		return function(value)
			ns:SetAuraValue(unit, key, field, value)

			if reflow then
				Reflow()
			end
		end
	end

	local function IsHarmful()
		return ns:GetAuraValue(unit, key, "type") == "HARMFUL"
	end

	local function IsHelpful()
		return not IsHarmful()
	end

	local function IsPlayer()
		return unit == "player"
	end

	local function IsDetached()
		return IsPlayer() and ns:GetAuraValue(unit, key, "detached")
	end

	local function IsAttached()
		return not IsDetached()
	end

	local function Candidates()
		local options = {}

		for _, info in ipairs(ns.AURA_FILTERS) do
			if not ns:GetAuraFilter(unit, key, info.token) then
				options[#options + 1] = { value = info.token, label = info.label }
			end
		end

		return options
	end

	local function AttachOptions()
		local options = { { value = AURA_FRAME, label = "Frame" } }

		for _, entry in ipairs(ns:GetAuraAttachCandidates(unit, key)) do
			options[#options + 1] = { value = entry.key, label = entry.label }
		end

		return options
	end

	AddSection(fields, "General", true)

	local row = AddToggleRow(fields, nil, "Show", Get("shown"), Set("shown"))
	local from

	TagRestrictedRows(fields, 1)

	AddSection(fields, "Filter", true)
	local filterText

	local function UpdateFilterText()
		filterText:SetText(ns:GetAuraFilterString(unit, key))
	end

	from = #fields.controls + 1
	row = AddDropdownRow(fields, row, "Type", ns.AURA_TYPES, Get("type"), function(value)
		ns:SetAuraValue(unit, key, "type", value)
		UpdateFilterText()
		Reflow()
	end)
	TagRestrictedRows(fields, from)

	for _, info in ipairs(ns.AURA_FILTERS) do
		if ns:GetAuraFilter(unit, key, info.token) then
			row = AddButtonRow(fields, row, info.label, ns.AURA_FILTER_MODES, function()
				return ns:GetAuraFilter(unit, key, info.token)
			end, function(mode)
				ns:SetAuraFilter(unit, key, info.token, mode)
				UpdateFilterText()
			end, function(controlRow)
				return ns:CreateMinusButton(controlRow, function()
					ns:SetAuraFilter(unit, key, info.token, nil)
					Rebuild()
				end)
			end)
		end
	end

	fields.pendingFilter = (Candidates()[1] or EMPTY).value

	if fields.pendingFilter then
		row = AddButtonRow(fields, row, "Add filter", Candidates, function()
			return fields.pendingFilter
		end, function(token)
			fields.pendingFilter = token
		end, function(controlRow)
			return ns:CreatePlusButton(controlRow, function()
				if fields.pendingFilter then
					ns:SetAuraFilter(unit, key, fields.pendingFilter, "only")
					Rebuild()
				end
			end)
		end)
	end

	row = CreateRow(fields, row, "Resulting filter")
	filterText = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	filterText:SetPoint("LEFT", row, "LEFT", CONTROL_COLUMN, 0)
	UpdateFilterText()
	RegisterControl(fields, row, filterText)

	from = #fields.controls + 1

	row = AddToggleRow(fields, row, "Only show my debuffs on enemy NPCs", Get("hideOthers"), Set("hideOthers"))
	row = AddToggleRow(fields, row, "Only show dispellable by me", Get("onlyDispellable"), Set("onlyDispellable"))

	TagShownRows(fields, from, IsHarmful)

	AddSection(fields, "Layout", true)

	from = #fields.controls + 1
	row = AddToggleRow(fields, row, "Detached", Get("detached"), Set("detached", true))
	TagShownRows(fields, from, IsPlayer)

	from = #fields.controls + 1
	row = AddDropdownRow(fields, row, "Attach to", AttachOptions, function()
		return ns:GetAuraAttach(unit, key) or AURA_FRAME
	end, function(parentKey)
		ns:SetAuraAttach(unit, key, parentKey ~= AURA_FRAME and parentKey or nil)
	end)
	TagShownRows(fields, from, IsAttached)

	from = #fields.controls + 1
	row = AddAnchorRow(fields, row, "Anchor", OFFSET_MIN, OFFSET_MAX, function()
		return ns:GetAuraValue(unit, key, "point"), ns:GetAuraValue(unit, key, "x"), ns:GetAuraValue(unit, key, "y")
	end, function(point, x, y)
		ns:SetAuraValue(unit, key, "point", point)
		ns:SetAuraValue(unit, key, "x", x)
		ns:SetAuraValue(unit, key, "y", y)
	end)
	TagShownRows(fields, from, IsAttached)

	from = #fields.controls + 1
	row = AddAnchorRow(fields, row, "Anchor", POSITION_MIN, POSITION_MAX, function()
		return ns:GetAuraValue(unit, key, "point"), ns:GetAuraValue(unit, key, "posX"), ns:GetAuraValue(unit, key, "posY")
	end, function(point, x, y)
		ns:SetAuraValue(unit, key, "point", point)
		ns:SetAuraValue(unit, key, "posX", x)
		ns:SetAuraValue(unit, key, "posY", y)
	end)
	TagShownRows(fields, from, IsDetached)

	row = AddDropdownRow(fields, row, "Direction", ns.AURA_AXES, Get("vertical"), Set("vertical"))
	from = #fields.controls + 1
	row = AddSliderRow(fields, row, "Icon size", ICON_SIZE_MIN, SIZE_MAX, Get("size"), Set("size"))
	TagRestrictedRows(fields, from)
	row = AddSliderRow(fields, row, "Max icons", 1, 40, Get("max"), Set("max"))
	row = AddSliderRow(fields, row, "Icons per row", 1, 40, Get("perRow"), Set("perRow"))
	row = AddSliderRow(fields, row, "Spacing", 0, 20, Get("spacing"), Set("spacing"))
	row = AddSliderRow(fields, row, "Row spacing", 0, 20, Get("rowSpacing"), Set("rowSpacing"))
	row = AddDropdownRow(fields, row, "Sort by", ns.AURA_SORTS, Get("sort"), Set("sort"))
	row = AddDropdownRow(fields, row, "Sort direction", ns.AURA_DIRECTIONS, Get("reverse"), Set("reverse"))

	AddSection(fields, "Icon", true)
	local iconFrom = #fields.controls + 1
	row = AddToggleRow(fields, row, "Cooldown spiral", Get("cooldown"), Set("cooldown", true))

	from = #fields.controls + 1
	row = AddDropdownRow(fields, row, "Cooldown edge", ns.AURA_EDGES, Get("edge"), Set("edge", true))
	TagShownRows(fields, from, Get("cooldown"))

	from = #fields.controls + 1
	row = AddColorRow(fields, row, "Cooldown edge color", function()
		return unpack(ns:GetAuraValue(unit, key, "edgeColor"))
	end, function(r, g, b)
		ns:SetAuraValue(unit, key, "edgeColor", { r, g, b })
	end, true)
	TagShownRows(fields, from, function()
		local edge = ns:GetAuraValue(unit, key, "edge")
		return ns:GetAuraValue(unit, key, "cooldown") and edge ~= "off" and edge ~= "default"
	end)
	row = AddDropdownRow(fields, row, "Duration bar", ns.AURA_BARS, Get("bar"), Set("bar", true))

	local function HasBar()
		return ns:GetAuraValue(unit, key, "bar") ~= "off"
	end

	from = #fields.controls + 1
	row = AddSliderRow(fields, row, "Duration bar height", 1, 10, Get("barHeight"), Set("barHeight"))
	row = AddDropdownRow(fields, row, "Duration bar color", ns.AURA_BAR_COLORS, Get("barColorMode"), Set("barColorMode", true))
	TagShownRows(fields, from, HasBar)

	from = #fields.controls + 1
	row = AddColorRow(fields, row, "Duration bar custom color", function()
		return unpack(ns:GetAuraValue(unit, key, "barColor"))
	end, function(r, g, b)
		ns:SetAuraValue(unit, key, "barColor", { r, g, b })
	end, true)
	TagShownRows(fields, from, function()
		return HasBar() and ns:GetAuraValue(unit, key, "barColorMode") == "custom"
	end)
	row = AddToggleRow(fields, row, "Pandemic highlight", Get("pandemic"), Set("pandemic"))

	from = #fields.controls + 1
	row = AddToggleRow(fields, row, "Debuff type border", Get("border"), Set("border"))
	row = AddToggleRow(fields, row, "Debuff type icon", Get("dispelIcon"), Set("dispelIcon"))
	TagShownRows(fields, from, IsHarmful)

	from = #fields.controls + 1
	row = AddToggleRow(fields, row, "Stealable border", Get("stealable"), Set("stealable"))
	TagShownRows(fields, from, IsHelpful)

	row = AddToggleRow(fields, row, "Show tooltip", Get("tooltip"), Set("tooltip"))

	if unit == "player" then
		row = AddToggleRow(fields, row, "Cancel on right-click", Get("cancel"), Set("cancel"))
	end

	row = AddToggleRow(fields, row, "Show stacks", Get("count"), Set("count"))
	row = AddToggleRow(fields, row, "Show duration", Get("duration"), Set("duration"))
	AddToggleRow(fields, row, "Use Blizzard countdown text", Get("countdown"), Set("countdown"))
	TagRestrictedRows(fields, iconFrom)
end

local function BuildAurasPage(body, unit)
	local storageUnit = unit
	local Layout, ShowFields

	body.fieldsByKey = {}

	local function Entries()
		return ns:GetAuraGroups(unit)
	end

	local function LockRows(section)
		local secret = ns:AreAurasSecret()
		local entry

		for index = 1, #section.controls do
			entry = section.controls[index]

			if entry.control then
				entry.locked = secret and entry.restricted
				ApplyRowState(entry)
			end
		end
	end

	local function ForgetFields()
		for key, fields in next, body.fieldsByKey do
			fields:Hide()
			body.fieldsByKey[key] = nil
		end

		body.fields = nil
	end

	local function Reflow()
		if body.fields then
			ReflowBody(body.fields)
			LockRows(body.fields)
		end

		Layout()
	end

	local function Rebuild()
		ForgetFields()
		ShowFields()
	end

	function Layout()
		local fieldsHeight = body.fields and (body.fields.contentHeight + PAGE_GAP) or 0
		local secret = ns:AreAurasSecret()
		local noticeHeight = secret and (body.notice:GetStringHeight() + PAGE_GAP) or 0

		body.notice:SetShown(secret)
		body.strip:ClearAllPoints()
		body.strip:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -noticeHeight)

		body.footer:ClearAllPoints()
		body.footer:SetPoint("TOPLEFT", body.fields or body.strip, "BOTTOMLEFT", 0, -PAGE_GAP)
		body.footer:SetPoint("RIGHT", body, "RIGHT", 0, 0)

		body.contentHeight = noticeHeight + body.strip:GetHeight()
			+ PAGE_GAP + fieldsHeight + body.footer:GetHeight()
		FitBody(body)
	end

	function ShowFields()
		local key = body.selectedGroupKey
		local fields = key and body.fieldsByKey[key]

		if key and not fields then
			fields = CreateBody(body)
			fields:SetPoint("TOPLEFT", body.strip, "BOTTOMLEFT", 0, -PAGE_GAP)
			fields:SetPoint("RIGHT", body, "RIGHT", 0, 0)

			BuildAuraFields(fields, unit, key, Reflow, Rebuild)
			body.fieldsByKey[key] = fields
		end

		for otherKey, other in next, body.fieldsByKey do
			other:SetShown(otherKey == key)
		end

		body.fields = fields

		if fields then
			RefreshPage({ content = fields })
		end

		Reflow()
	end

	local function SelectGroup(key)
		body.selectedGroupKey = key
		body.strip:SetEntries(Entries(), key)
		ShowFields()
	end

	local function CreateGroup(label)
		if not ns:AreAurasSecret() then
			body.selectedGroupKey = ns:AddAuraGroup(unit, label)
		end

		ResyncAuraPages()
	end

	local function RenameGroup(key, label)
		ns:RenameAuraGroup(unit, key, label)
		ResyncAuraPages()
	end

	local function DeleteGroup(key)
		StaticPopup_Show(DELETE_POPUP, ns:GetAuraGroupLabel(unit, key), nil, function()
			ns:RemoveAuraGroup(unit, key)
			ResyncAuraPages()
		end)
	end

	local notice = body:CreateFontString(nil, "ARTWORK", "GameFontRed")
	notice:SetPoint("TOPLEFT", body, "TOPLEFT", 0, 0)
	notice:SetPoint("RIGHT", body, "RIGHT", 0, 0)
	notice:SetJustifyH("LEFT")
	notice:SetText(AURA_LOCKED_NOTICE)
	body.notice = notice

	body.strip = ns:CreateEditableTabStrip(body, PAGE_WIDTH, SelectGroup, CreateGroup, RenameGroup, DeleteGroup)

	local footer = CreateBody(body)
	body.footer = footer

	AddSection(footer, "Text")

	local row = AddFontRows(footer, nil, storageUnit, ns.AURA_COUNT_KEY, "stack ")
	row = AddFontRows(footer, row, storageUnit, ns.AURA_DURATION_KEY, "duration ")
	AddShownRow(footer, row, "Scale duration with icon size", storageUnit, ns.AURA_DURATION_SCALE_KEY)
	TagRestrictedRows(footer, 1)
	ReflowBody(footer)

	function body:Resync()
		local groups = ns:GetAuraGroups(unit)
		local selected

		for _, entry in ipairs(groups) do
			if entry.key == body.selectedGroupKey then
				selected = entry.key
			end
		end

		body.selectedGroupKey = selected or (groups[1] or EMPTY).key
		body.strip:SetEntries(Entries(), body.selectedGroupKey)
		Rebuild()
	end

	body.refreshers[#body.refreshers + 1] = function()
		for _, section in ipairs({ footer, body.fields }) do
			RefreshRows(section)
		end

		LockRows(footer)
		body.strip:SetEntries(Entries(), body.selectedGroupKey)
		Layout()

		if body.fields then
			LockRows(body.fields)
		end
	end

	body.selectedGroupKey = (ns:GetAuraGroups(unit)[1] or EMPTY).key
	body.strip:SetEntries(Entries(), body.selectedGroupKey)
	ShowFields()
end

local function CreateBanner(container)
	local banner = ns:CreateInset(container)
	banner:SetPoint("TOPLEFT", container, "TOPLEFT", 0, 0)
	banner:SetPoint("TOPRIGHT", container, "TOPRIGHT", -22, 0)
	banner:SetHeight(BANNER_HEIGHT)
	banner:SetCenterColor(0.05, 0.1, 0.18, 0.9)
	banner:SetBorderColor(SHARED_COLOR[1], SHARED_COLOR[2], SHARED_COLOR[3], 0.8)

	banner.Text = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	banner.Text:SetPoint("LEFT", banner, "LEFT", BANNER_TEXT_X, 0)

	banner.Dot = ns:CreateDot(banner, unpack(OWN_COLOR))
	banner.Dot:SetPoint("RIGHT", banner.Text, "LEFT", -6, 0)

	banner.Chip = ns:CreateChip(banner, "Shared", function()
		OpenShared()
	end, unpack(SHARED_COLOR))
	banner.Chip:SetPoint("LEFT", banner.Text, "RIGHT", 6, 0)

	banner.ShareButton = CreateUndoButton(banner, SHARED_COLOR, "Use Shared settings for this page", function()
		ShareFields(container.content.unit, container.content.fields)
	end)
	banner.ShareButton:SetPoint("RIGHT", banner, "RIGHT", -ROW_BUTTON_INSET, 0)

	return banner
end

local function CreatePage(parent, unit)
	local container = CreateFrame("Frame", nil, parent)
	ns:SetPoint(container, "TOPLEFT", header, "BOTTOMLEFT", 0, -PAGE_GAP)
	container:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
	container:Hide()

	local top = 0

	if unit ~= ALL_KEY then
		container.banner = CreateBanner(container)
		top = BANNER_HEIGHT + PAGE_GAP
	end

	local scroll = CreateFrame("ScrollFrame", nil, container)
	ns:SetPoint(scroll, "TOPLEFT", container, "TOPLEFT", 0, -top)
	ns:SetPoint(scroll, "BOTTOMRIGHT", container, "BOTTOMRIGHT", -22, 0)
	scroll:EnableMouseWheel(true)

	local scrollBar = CreateFrame("EventFrame", nil, container, "MinimalScrollBar")
	scrollBar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 8, 0)
	scrollBar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 8, 0)

	local content = CreateBody(scroll)
	content:SetSize(1, 1)
	scroll:SetScrollChild(content)

	scroll:SetScript("OnSizeChanged", function(_, width)
		content:SetWidth(width)
	end)

	ScrollUtil.InitScrollFrameWithScrollBar(scroll, scrollBar)
	GateMouseWheel(scroll)

	container.content = content
	container.scroll = scroll
	container.scrollBar = scrollBar
	content.container = container

	return container
end

local function GetPage(unit, section, Build, info)
	local pageKey = unit .. "/" .. section
	local page = pages[pageKey]

	if not page then
		page = CreatePage(content, unit)
		pages[pageKey] = page
	end

	if not page.built then
		page.built = true
		page.content.unit = unit
		page.content.section = section
		Build(page.content, unit, info)
		page.content:SetHeight(page.content.contentHeight)

		if page.banner and not HasSharedPage(section) then
			page.banner:Hide()
			page.scroll:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
		end
	end

	return page
end

local function ShowPage(page)
	currentPage = page
	RefreshPage(page)
	ShowMarks()

	for _, other in next, pages do
		other:SetShown(other == page)
	end

	UpdateScrollBar(page.scroll, page.scrollBar, page.content)
end

local PAGE_BUILDERS = {
	[CUSTOM_TEXT_SECTION] = BuildCustomTextPage,
	[PREDICTION_SECTION] = BuildPredictionPage,
	[AURA_SECTION] = BuildAurasPage,
	[STATUS_SECTION] = BuildStatusPage,
}

local function EntryKey(entry)
	return entry.element and entry.element.key or "frame"
end

local function EntryPage(unit, entry)
	local element = entry.element

	if not element then
		return GetPage(unit, "frame", unit == ALL_KEY and BuildGeneralPage or BuildFramePage)
	end

	return GetPage(unit, element.key, PAGE_BUILDERS[element.key] or BuildElementPage, element)
end

local function SelectEntry(entry)
	selectedElement = entry.element
	selectedKey = EntryKey(entry)

	for _, button in ipairs(buttons) do
		button:SetSelected(button:IsShown() and EntryKey(button.entry) == selectedKey)
	end

	RefreshPreviewButton()

	header.Title:SetText(entry.label)
	ShowPage(EntryPage(UNITS[unitIndex].key, entry))
end

local function GetListButton(index)
	local button = buttons[index]

	if not button then
		button = ns:CreateCategoryButton(list, "", function(self)
			SelectEntry(self.entry)
		end)
		buttons[index] = button
	end

	return button
end

local function PageKeys(element)
	local keys = { element.key }

	if element.key == CUSTOM_TEXT_SECTION then
		for index, entry in ipairs(CustomTextEntries()) do
			keys[index] = entry.key
		end
	end

	for _, child in ipairs(ns.ELEMENT_CHILDREN[element.key] or EMPTY) do
		keys[#keys + 1] = child
	end

	if element.key == STATUS_SECTION then
		for _, spot in ipairs(ns:GetPriorityGroups()) do
			keys[#keys + 1] = spot.key
		end
	end

	return keys
end

local function PageHasOwn(unit, element)
	if element and ((element.key == AURA_SECTION and ns:HasOwnAuraGroups(unit))
		or (element.key == STATUS_SECTION and ns:HasOwnPriorityMembers(unit))) then
		return true
	end

	if not element then
		for _, field in ipairs(FRAME_FIELDS) do
			if unit ~= ALL_KEY and ns:ReadUnit(unit, field) ~= nil then
				return true
			end
		end

		return false
	end

	for _, key in ipairs(PageKeys(element)) do
		for _, group in ipairs(ns.ELEMENT_GROUPS) do
			if ns:ReadNested(unit, group, key) ~= nil or ns:IsOverridden(unit, group, key) then
				return true
			end
		end
	end

	return false
end

function RefreshListLabels()
	local unit = UNITS[unitIndex].key

	for _, button in ipairs(buttons) do
		if button:IsShown() then
			button.Label:SetText(button.entry.label)

			if PageHasOwn(unit, button.element) then
				button:SetDot(unpack(OWN_COLOR))
			else
				button:SetDot()
			end
		end
	end
end

function OpenShared()
	unitTabs:SelectTab(1)
end

local function UnitEntries(unit)
	local entries

	if unit == ALL_KEY then
		entries = { { label = "General" } }

		for _, info in ipairs(ELEMENTS) do
			if HasSharedPage(info.key) and not tContains(STATUS_GRID.keys, info.key) then
				entries[#entries + 1] = { label = info.label, element = info }
			end
		end
	else
		entries = { { label = "Frame" } }

		for _, info in ipairs(ELEMENTS) do
			if ns:HasElement(unit, info.key) and not tContains(STATUS_GRID.keys, info.key) then
				entries[#entries + 1] = { label = info.label, element = info }
			end
		end
	end

	return entries
end

local function GroupEntries(entries)
	local byKey, placed, grouped = {}, {}, {}

	for _, entry in ipairs(entries) do
		byKey[EntryKey(entry)] = entry
	end

	for index, group in ipairs(LIST_GROUPS) do
		grouped[index] = {}

		for _, key in ipairs(group.keys or EMPTY) do
			if byKey[key] then
				grouped[index][#grouped[index] + 1] = byKey[key]
				placed[key] = true
			end
		end
	end

	for _, entry in ipairs(entries) do
		if not placed[EntryKey(entry)] then
			table.insert(grouped[#LIST_GROUPS], entry)
		end
	end

	return grouped
end

local function IsGroupCollapsed(group)
	if collapsedGroups[group.label] == nil then
		return group.collapsed or false
	end

	return collapsedGroups[group.label]
end

local BuildList

local function GetListHeader(index)
	local listHeader = listHeaders[index]

	if not listHeader then
		listHeader = ns:CreateCategoryHeader(list, "", function(self)
			collapsedGroups[self.group.label] = not IsGroupCollapsed(self.group)
			BuildList(true)
		end)
		listHeaders[index] = listHeader
	end

	return listHeader
end

function BuildList(layoutOnly)
	local unit = UNITS[unitIndex].key
	local groups = GroupEntries(UnitEntries(unit))
	local y, buttonCount, target = 0, 0
	local matched, listHeader, button, collapsed

	for index, group in ipairs(LIST_GROUPS) do
		matched = groups[index]

		for _, entry in ipairs(matched) do
			if not layoutOnly and EntryKey(entry) == selectedKey then
				target = entry

				if IsGroupCollapsed(group) then
					collapsedGroups[group.label] = false
				end
			end
		end

		listHeader = GetListHeader(index)
		listHeader:SetShown(#matched > 0)

		if #matched > 0 then
			collapsed = IsGroupCollapsed(group)
			listHeader.group = group
			listHeader.Label:SetText(collapsed and group.label .. "  (" .. #matched .. ")" or group.label)
			listHeader:ClearAllPoints()
			ns:SetPoint(listHeader, "TOPLEFT", list, "TOPLEFT", 0, y)
			y = y - LIST_HEADER_HEIGHT

			if not collapsed then
				for _, entry in ipairs(matched) do
					buttonCount = buttonCount + 1
					button = GetListButton(buttonCount)
					button.entry = entry
					button.element = entry.element
					button.Label:SetText(entry.label)
					button:ClearAllPoints()
					ns:SetPoint(button, "TOPLEFT", list, "TOPLEFT", 0, y)
					button:Show()
					y = y - button:GetHeight() - LIST_SPACING
				end
			end

			y = y - LIST_GROUP_GAP
		end
	end

	for index = buttonCount + 1, #buttons do
		buttons[index]:Hide()
	end

	ns:SetHeight(list, math.max(-y, LIST_HEIGHT))
	UpdateScrollBar(listScroll, listScrollBar, list)

	if layoutOnly then
		for _, shown in ipairs(buttons) do
			shown:SetSelected(shown:IsShown() and EntryKey(shown.entry) == selectedKey)
		end
	elseif target then
		SelectEntry(target)
	elseif buttonCount > 0 then
		SelectEntry(buttons[1].entry)
	end
end

local function ApplyChanges(needsReload)
	ns:ApplyMedia()
	ns:ApplyShadeSize()
	ns:ApplyElementColors()
	ns:ApplyHealerPowerEvents()
	ns:UpdatePower()
	ns:UpdateElements()
	ns:UpdateTags()
	ns:DeferMethod(ns, "UpdatePixelGeometry")
	ns:DeferMethod(ns, "UpdatePositions")

	ns:RefreshOptionsWindow()

	if needsReload then
		StaticPopup_Show(RELOAD_POPUP)
	end
end

local function ResetCastbarStyles()
	local db = ns.db

	db.castbarSpark = nil
	db.castbarSparkHidden = nil
	db.castbarShieldStyle = nil
end

local function ResetGeneral()
	local db = ns.db

	db.texture = nil
	db.iconSize = nil
	db.shadeSize = nil
	db.questIcon = nil
	db.roleIcon = nil
	db.pvpIcon = nil
end

local function ResetAll()
	local needsReload

	for _, info in ipairs(UNITS) do
		if not ns:IsUnitEnabled(info.key) then
			needsReload = true
		end
	end

	ResetGeneral()
	ResetCastbarStyles()
	ns:ResetCustomTextElements()
	ns.db.units = {}
	ns:ResetPriorityGroups()

	for _, section in ipairs({ CUSTOM_TEXT_SECTION, STATUS_SECTION, AURA_SECTION }) do
		ResyncPages(section)
	end

	ApplyChanges(needsReload)
end

local function SelectedTextKey(unit)
	local page = pages[unit.key .. "/" .. CUSTOM_TEXT_SECTION]
	return page and page.content.selectedTextKey
end

local SECTION_RESETS = {
	quest = function()
		ns.db.questIcon = nil
	end,
	grouprole = function()
		ns.db.roleIcon = nil
	end,
	pvp = function()
		ns.db.pvpIcon = nil
	end,
	castbar = ResetCastbarStyles,
	[STATUS_SECTION] = function(unit, storageUnit)
		local stored = ns.db.units[storageUnit]

		ns:StoreUnit(storageUnit, "groups", nil)
		ns:ResetPriorityMembers(storageUnit)

		for _, spot in ipairs(ns:GetPriorityGroups()) do
			for _, group in ipairs(ns.ELEMENT_GROUPS) do
				if stored and stored[group] then
					stored[group][spot.key] = nil
				end
			end
		end

		ResyncPage(unit, STATUS_SECTION)
	end,
	[AURA_SECTION] = function(_, storageUnit)
		ns:StoreUnit(storageUnit, "auras", nil)
		ResyncAuraPages()
	end,
}

local function ResetPage()
	local unit = UNITS[unitIndex]
	local storageUnit = unit.key
	local needsReload
	local db = ns.db
	local elementKey = selectedElement and selectedElement.key

	if selectedElement and elementKey == CUSTOM_TEXT_SECTION then
		elementKey = SelectedTextKey(unit) or elementKey
	end

	local stored = db.units[storageUnit]

	if selectedElement then
		local keys = { elementKey }

		for _, extra in ipairs(ns.ELEMENT_CHILDREN[selectedElement.key] or EMPTY) do
			keys[#keys + 1] = extra
		end

		for _, group in ipairs(ns.ELEMENT_GROUPS) do
			if stored and stored[group] then
				for _, key in ipairs(keys) do
					stored[group][key] = nil
				end
			end
		end

		if SECTION_RESETS[elementKey] then
			SECTION_RESETS[elementKey](unit.key, storageUnit)
		end
	elseif unit.key == ALL_KEY then
		ResetGeneral()
	elseif stored then
		needsReload = not ns:IsUnitEnabled(unit.key)

		for _, field in ipairs(FRAME_FIELDS) do
			stored[field] = nil
		end
	end

	ApplyChanges(needsReload)
end

StaticPopupDialogs[RELOAD_POPUP] = {
	text = "oUF_Mania needs the interface reloaded to apply that.",
	button1 = RELOADUI or "Reload UI",
	button2 = CANCEL,
	OnAccept = ReloadUI,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
}

StaticPopupDialogs[DEFAULTS_POPUP] = {
	text = "Do you want to reset all oUF_Mania settings to their defaults, or only the settings for this category?",
	button1 = ALL_SETTINGS or "All Settings",
	button2 = CANCEL,
	button3 = CURRENT_SETTINGS or "These Settings",
	OnAccept = ResetAll,
	OnAlt = ResetPage,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
}

StaticPopupDialogs[DELETE_POPUP] = {
	text = "Delete %s?",
	button1 = DELETE or "Delete",
	button2 = CANCEL,
	OnAccept = function(self)
		self.data()
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
}

local function BuildWindow()
	local frame = CreateFrame("Frame", WINDOW_NAME, UIParent, "DefaultPanelFlatTemplate")
	ns:SetSize(frame, 920, 760)
	ns:SetPoint(frame, "CENTER", UIParent, "CENTER", 0, 0)
	frame:SetFrameStrata("HIGH")
	frame:SetToplevel(true)
	frame:EnableMouse(true)
	frame:SetTitle("oUF_Mania")
	frame:Hide()

	window = frame

	frame:HookScript("OnShow", function(self)
		ns:SnapToPixelGrid(self)
	end)

	frame:HookScript("OnHide", function()
		ns:StopAllElementPreviews()
		ns:StopAllGroupPreviews()
	end)

	ns:SetFrameMoveable(frame)

	local titleClose = CreateFrame("Button", nil, frame, "UIPanelCloseButtonDefaultAnchors")

	local labels = {}

	for index, info in ipairs(UNITS) do
		labels[index] = info.label
	end

	labels[#labels + 1] = "Raid"

	unitTabs = ns:CreateTabSystem(frame, labels, function(index)
		unitIndex = index
		BuildList()
	end)
	unitTabs:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -28)
	unitTabs:SetTabEnabled(#labels, false, "Work in progress")

	local sharedFont = CreateFont("oUF_ManiaSharedTabFont")
	sharedFont:CopyFontObject(GameFontNormal)
	sharedFont:SetTextColor(unpack(SHARED_COLOR))

	local sharedTab = unitTabs.tabs[1]
	sharedTab.unselectedFontObject = sharedFont

	for _, texture in ipairs({ sharedTab.LeftActive, sharedTab.MiddleActive, sharedTab.RightActive }) do
		texture:SetDesaturated(true)
		texture:SetVertexColor(unpack(SHARED_COLOR))
	end

	listScroll = CreateFrame("ScrollFrame", nil, frame)
	ns:SetSize(listScroll, LIST_WIDTH, LIST_HEIGHT)
	ns:SetPoint(listScroll, "TOPLEFT", frame, "TOPLEFT", 10, -62)
	listScroll:EnableMouseWheel(true)

	listScrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
	listScrollBar:SetPoint("TOPLEFT", listScroll, "TOPRIGHT", 2, 0)
	listScrollBar:SetPoint("BOTTOMLEFT", listScroll, "BOTTOMRIGHT", 2, 0)

	list = CreateFrame("Frame", nil, listScroll)
	ns:SetSize(list, LIST_WIDTH, LIST_HEIGHT)
	listScroll:SetScrollChild(list)

	ScrollUtil.InitScrollFrameWithScrollBar(listScroll, listScrollBar)
	GateMouseWheel(listScroll)

	content = CreateFrame("Frame", nil, frame)
	ns:SetPoint(content, "TOPLEFT", listScroll, "TOPRIGHT", 16, 0)
	ns:SetPoint(content, "BOTTOMLEFT", listScroll, "BOTTOMRIGHT", 16, 0)
	ns:SetPoint(content, "RIGHT", frame, "RIGHT", -10, 0)

	header = ns:CreateSettingsHeader(content)

	previewButton = ns:CreateIconButton(header, ns.ICON_VISUAL, TogglePreview, "Preview")

	defaultsButton = ns:CreateIconButton(header, ns.ICON_UNDO, function()
		StaticPopup_Show(DEFAULTS_POPUP)
	end, "Reset to defaults", OWN_COLOR[1], OWN_COLOR[2], OWN_COLOR[3])

	table.insert(UISpecialFrames, WINDOW_NAME)

	unitTabs:SelectTab(1)

	return frame
end

function ns:OpenOptionsWindow()
	window = window or BuildWindow()
	window:Show()
	window:Raise()
end

ns:RegisterSettings("oUF_ManiaDB", {
	{
		type = "description",
		title = "oUF_Mania is configured from its own window.",
	},
	{
		type = "custom",
		title = "Options",
		tooltip = "Opens the oUF_Mania options window.",
		createControl = function(rowFrame)
			local button = CreateFrame("Button", nil, rowFrame, "UIPanelButtonTemplate")
			button:SetSize(200, BUTTON_HEIGHT)
			button:SetText("Open oUF_Mania options")
			button:SetScript("OnClick", function()
				local skipTransitionBackToOpeningPanel = true
				SettingsPanel:Close(skipTransitionBackToOpeningPanel)
				ns:OpenOptionsWindow()
			end)

			return button
		end,
	},
})

ns:SetSettingsHandler(ns.OpenOptionsWindow)
ns:RegisterAddonCompartment()

ns:RegisterSlash("/oufmania", function()
	ns:OpenOptionsWindow()
end)
