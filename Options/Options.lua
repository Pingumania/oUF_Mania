local _, ns = ...

local WINDOW_NAME = "oUF_ManiaOptionsFrame"

local LIST_WIDTH = 199
local LIST_HEIGHT = 430

local LIST_SPACING = 2

local PAGE_GAP = 6
local PAGE_WIDTH = 640

local ROW_HEIGHT = 38
local ROW_SPACING = 4
local LABEL_INSET = 12
local CONTROL_COLUMN = 300
local DROPDOWN_OFFSET = 32

local BUTTON_HEIGHT = 22
local TAG_BUTTON_WIDTH = 30

local OFFSET_MIN, OFFSET_MAX = -200, 200
local POSITION_MIN, POSITION_MAX = -1000, 1000
local SIZE_MIN, SIZE_MAX = 0, 64

local SLIDER_WIDTH = 250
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

local UNITS = { { key = ALL_KEY, label = "All units" } }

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

local ELEMENTS = {
	{ key = "healthbar", label = "Health bar", noShow = true, noOffset = true },
	{ key = "powerbar", label = "Power bar", bar = true, noShow = true, noOffset = true },
	{ key = CUSTOM_TEXT_SECTION, label = "Text" },
	{ key = ns.PREDICTION_SECTION, label = "Health prediction" },
	{ key = "portrait", label = "Portrait", noOffset = true, noAnchor = true, noSize = true },
	{ key = "castbar", label = "Cast bar", noSize = true, noWidth = true },
	{ key = ns.AURA_SECTION, label = "Auras" },
	{ key = ns.CLASS_SLOT, label = "Class resource", bar = true },
	{ key = ns.POWER_SLOT, label = "Additional power", bar = true },
	{ key = "resting", label = "Resting icon" },
	{ key = "combat", label = "Combat icon" },
	{ key = "leader", label = "Leader icon" },
	{ key = "assistant", label = "Assistant icon" },
	{ key = "raidrole", label = "Main tank and assist" },
	{ key = "grouprole", label = "Group role icon" },
	{ key = "raidtarget", label = "Raid target marker" },
	{ key = "readycheck", label = "Ready check icon" },
	{ key = "resurrect", label = "Resurrect icon" },
	{ key = "summon", label = "Summon icon" },
	{ key = "phase", label = "Phasing icon" },
	{ key = "quest", label = "Quest icon" },
	{ key = "pvp", label = "PvP icon" },
	{ key = "pvpclass", label = "PvP classification" },
	{ key = "group", label = "Raid group tab" },
	{ key = "header", label = "Header bar", sizeLabel = "Height" },
	{ key = "threat", label = "Threat glow", sizeLabel = "Glow size", noOffset = true },
	{ key = ns.DISPEL_SECTION, label = "Dispel highlight", noShow = true, noOffset = true },
	{ key = ns.PRIORITY_SECTION, label = "Priority groups" },
}

if C_SwingTimer then
	for index, info in ipairs(ELEMENTS) do
		if info.key == ns.POWER_SLOT then
			table.insert(ELEMENTS, index + 1, { key = "swingtimer", label = "Swing timer", bar = true })
			break
		end
	end
end

local LINK_PADDING = 12
local LINK_WIDTH = TAG_BUTTON_RIGHT + LINK_PADDING
local LINK_LINE_HEIGHT = 30
local LINK_BUTTON_WIDTH = 60

local EMPTY = {}

local SWING_BAR_COLORS = {
	{ key = "swingtimerMainHand", label = "Main hand color" },
	{ key = "swingtimerOffHand", label = "Off hand color" },
	{ key = "swingtimerRanged", label = "Ranged color" },
}

local ICON_SIDES = {
	{ value = "LEFT", label = "Left" },
	{ value = "RIGHT", label = "Right" },
}

local SHIELD_SIDES = {
	{ value = "LEFT", label = "Left" },
	{ value = "CENTER", label = "Center" },
	{ value = "RIGHT", label = "Right" },
}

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

local SYNC_OPTIONS = {
	{ key = "playerTarget", label = "Sync player and target sizes" },
	{ key = "smallFrames", label = "Sync pet, focus and target of target sizes" },
	{ key = "mirrorPosition", label = "Mirror player and target positions" },
}

local window
local content
local list
local listScroll
local listScrollBar
local header
local previewButton
local selectedElement
local pages = {}
local buttons = {}
local unitIndex = 1
local refreshing
local RefreshListLabels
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

	previewButton:SetShown(mode ~= nil)

	if IsPreviewing(mode, unit, element) then
		previewButton:SetText("Stop preview")
	elseif mode == "element" then
		previewButton:SetText("Preview")
	elseif mode == "group" then
		previewButton:SetText("Preview group")
	else
		previewButton:SetText("Preview all")
	end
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
	body.controls[#body.controls + 1] = { row = row, control = control }
	return row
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

	if label then
		local text = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		text:SetPoint("LEFT", row, "LEFT", LABEL_INSET, 0)
		text:SetPoint("RIGHT", row, "LEFT", CONTROL_COLUMN - 8, 0)
		text:SetJustifyH("LEFT")
		text:SetWordWrap(false)
		text:SetText(label)
		row.Label = text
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
		return ns:CreateSlider(row, minValue, maxValue, 1, GetValue, function(value)
			if not refreshing then
				SetValue(value)
			end
		end)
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
	return AddToggleRow(body, previous, label, function()
		return ns:IsElementShown(storageUnit, key)
	end, function(value)
		ns:SetElementShown(storageUnit, key, value)

		if OnChanged then
			OnChanged()
		end
	end)
end

local function AddElementColorRow(body, previous, label, storageUnit, key)
	return AddColorRow(body, previous, label, function()
		return ns:GetElementColor(storageUnit, key)
	end, function(r, g, b)
		ns:SetElementColor(storageUnit, key, r, g, b)
	end)
end

local function AddSizeRow(body, previous, label, minValue, maxValue, storageUnit, key)
	return AddSliderRow(body, previous, label, minValue, maxValue, function()
		return ns:GetElementSize(storageUnit, key)
	end, function(value)
		ns:SetElementSize(storageUnit, key, value)
	end)
end

local function AddOpacityRow(body, previous, label, GetAlpha, SetAlpha)
	return AddSliderRow(body, previous, label, 0, ALPHA_PERCENT_MAX, function()
		return Round(GetAlpha() * ALPHA_PERCENT_MAX)
	end, function(value)
		SetAlpha(value / ALPHA_PERCENT_MAX)
	end)
end

local function AddElementOpacityRow(body, previous, label, storageUnit, key)
	return AddOpacityRow(body, previous, label, function()
		return ns:GetElementAlpha(storageUnit, key)
	end, function(value)
		ns:SetElementAlpha(storageUnit, key, value)
	end)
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

local function AddAxisRows(body, previous, label, minValue, maxValue, GetValue, SetValue)
	local row = previous

	for index, axis in ipairs({ "x", "y" }) do
		row = AddSliderRow(body, row, label .. " " .. axis:upper(), minValue, maxValue, function()
			return select(index, GetValue())
		end, function(value)
			SetValue(axis, value)
		end)
	end

	return row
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

	row = AddMediaRow(body, row, Label("font"), "font", function()
		return ns:GetTextFont(storageUnit, key)
	end, function(name)
		ns:SetTextFont(storageUnit, key, name)
	end)

	row = AddSliderRow(body, row, Label("font size"), minSize, maxSize, function()
		return ns:GetTextFontSize(storageUnit, key)
	end, function(value)
		ns:SetTextFontSize(storageUnit, key, value)
	end)

	row = AddDropdownRow(body, row, Label("outline"), ns:GetFontOutlines(), function()
		return ns:GetTextOutline(storageUnit, key)
	end, function(value)
		ns:SetTextOutline(storageUnit, key, value)
	end)

	row = AddToggleRow(body, row, Label("shadow"), function()
		return ns:HasTextShadow(storageUnit, key)
	end, function(value)
		ns:SetTextShadow(storageUnit, key, value)
	end)

	return AddToggleRow(body, row, Label("smooth text"), function()
		return ns:IsTextSmooth(storageUnit, key)
	end, function(value)
		ns:SetTextSmooth(storageUnit, key, value)
	end)
end

local function BuildGeneralPage(body)
	local row = AddMediaRow(body, nil, "Bar texture", "statusbar", function()
		return ns.db.texture or ns.Defaults.texture
	end, function(name)
		ns.db.texture = name
		ns:ApplyMedia()
	end)

	row = AddSliderRow(body, row, "Icon tag size", ICON_SIZE_MIN, ICON_SIZE_MAX, function()
		return ns:GetIconTagSize()
	end, function(value)
		ns:SetIconTagSize(value)
	end)

	row = AddSliderRow(body, row, "Inner shade size", ns.SHADE_SIZE_MIN, ns.SHADE_SIZE_MAX, function()
		return ns:GetShadeSize()
	end, function(value)
		ns:SetShadeSize(value)
	end)

	for _, sync in ipairs(SYNC_OPTIONS) do
		row = AddToggleRow(body, row, sync.label, function()
			return ns:IsSyncEnabled(sync.key)
		end, function(value)
			ns:SetSyncEnabled(sync.key, value)
			ns:RefreshOptionsWindow()
		end)
	end
end

local function BuildFramePage(body, unit)
	local row = AddToggleRow(body, nil, "Enable this frame", function()
		return ns:IsUnitEnabled(unit)
	end, function(value)
		ns:SetUnitEnabled(unit, value)
		StaticPopup_Show(RELOAD_POPUP)
	end)

	row = AddAxisRows(body, row, "Position", POSITION_MIN, POSITION_MAX, function()
		return ns:GetUnitOffset(unit)
	end, function(axis, value)
		ns:SetUnitOffset(unit, axis, value)
	end)

	for index, size in ipairs(SIZE_ROWS) do
		row = AddSliderRow(body, row, size.label, size.min, size.max, function()
			return math.floor(select(index, ns:GetUnitSizes(unit)) + 0.5)
		end, function(value)
			ns:SetUnitSize(unit, size.field, value)
		end)
	end

	row = AddToggleRow(body, row, "Show the power bar", function()
		return ns:IsUnitPowerShown(unit)
	end, function(value)
		ns:SetUnitPowerEnabled(unit, value)
	end)

	row = AddToggleRow(body, row, "Only on healers", function()
		return ns:IsHealerPowerOnly(unit)
	end, function(value)
		ns:SetHealerPowerOnly(unit, value)
	end)

	row = AddToggleRow(body, row, "Hide on friendly NPCs", function()
		return ns:IsHidingFriendlyNPCPower(unit)
	end, function(value)
		ns:SetHideFriendlyNPCPower(unit, value)
	end)

	if unit == "party" then
		row = AddDropdownRow(body, row, "Growth", GROWTH_OPTIONS, function()
			return ns:GetPartyGrowth()
		end, function(growth)
			ns:SetPartyGrowth(growth)
		end)

		row = AddToggleRow(body, row, "Show the player", function()
			return ns:IsPartyPlayerShown()
		end, function(value)
			ns:SetPartyPlayerShown(value)
		end)
	end

	if ns:HasUnitSpacing(unit) then
		AddSliderRow(body, row, "Gap between units", SPACING_MIN, SPACING_MAX, function()
			return ns:GetUnitSpacing(unit)
		end, function(value)
			ns:SetUnitSpacing(unit, value)
		end)
	end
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

local function AddLinkRow(body, previous, element, units)
	local available = LINK_WIDTH - 2 * LINK_PADDING
	local top = 2 * LINK_PADDING + BUTTON_HEIGHT
	local row = CreateRow(body, previous, nil, LINK_LINE_HEIGHT)

	local inset = ns:CreateInset(body)
	ns:SetPoint(inset, "TOPLEFT", row, "TOPLEFT", 0, 0)
	ns:SetPoint(inset, "BOTTOMLEFT", row, "BOTTOMLEFT", 0, LINK_PADDING)

	local header = ns:CreateSectionHeader(row, "Applies to")
	header.Divider:Hide()
	ns:SetHeight(header, BUTTON_HEIGHT)
	ns:SetPoint(header, "TOPLEFT", inset, "TOPLEFT", LINK_PADDING, -LINK_PADDING)
	ns:SetPoint(header, "TOPRIGHT", inset, "TOPRIGHT", -LINK_PADDING, -LINK_PADDING)
	ns:SetPoint(header.Title, "LEFT", header, "LEFT", 0, 0)

	local toggles = {}
	local x, line, toggleHeight = 0, 0, LINK_LINE_HEIGHT
	local toggle, toggleWidth

	for index, key in ipairs(units) do
		toggle = ns:CreateToggle(row, UNIT_LABELS[key], function()
			return ns:IsElementLinked(key, element)
		end, function(value)
			ns:SetElementLinked({ key }, element, value)
			ns:RefreshOptionsWindow()
		end)

		toggleWidth = toggle:GetWidth() + toggle.Text:GetStringWidth() + 2
		toggleHeight = toggle:GetHeight()

		if x > 0 and x + toggleWidth > available then
			x, line = 0, line + 1
		end

		ns:SetPoint(toggle, "TOPLEFT", row, "TOPLEFT", LINK_PADDING + x + toggleWidth - toggle:GetWidth(), -(top + line * LINK_LINE_HEIGHT))

		x = x + toggleWidth + LINK_PADDING
		toggles[index] = toggle
	end

	local rowHeight = top + line * LINK_LINE_HEIGHT + toggleHeight + 2 * LINK_PADDING

	body.contentHeight = body.contentHeight + rowHeight - LINK_LINE_HEIGHT
	ns:SetHeight(row, rowHeight)
	ns:SetWidth(inset, LINK_WIDTH)

	local function SetAll(linked)
		ns:SetElementLinked(units, element, linked)
		ns:RefreshOptionsWindow()
	end

	local none = ns:CreateButton(header, "None", function()
		SetAll(false)
	end)
	none:SetSize(LINK_BUTTON_WIDTH, BUTTON_HEIGHT)
	ns:SetPoint(none, "RIGHT", header, "RIGHT", 0, 0)

	local all = ns:CreateButton(header, "All", function()
		SetAll(true)
	end)
	all:SetSize(LINK_BUTTON_WIDTH, BUTTON_HEIGHT)
	ns:SetPoint(all, "RIGHT", none, "LEFT", -6, 0)

	body.refreshers[#body.refreshers + 1] = function()
		for index, key in ipairs(units) do
			toggles[index]:SetValue(ns:IsElementLinked(key, element))
		end
	end

	return RegisterControl(body, row)
end

local function StorageUnit(unit, element)
	if unit ~= ALL_KEY then
		return unit
	end

	local units = ns:GetElementUnits(element)

	return #units == 1 and units[1] or ALL_KEY
end

local function AnchorOptions(element)
	local options = {}

	for _, point in ipairs(ns:GetAnchorPoints(element)) do
		options[#options + 1] = { value = point, label = point }
	end

	return options
end

local function AddSideRows(body, row, storageUnit, key, title, sides, matchLabel, IsShown)
	local from = #body.controls + 1

	row = AddDropdownRow(body, row, title .. " side", sides, function()
		return ns:GetElementAnchor(storageUnit, key)
	end, function(point)
		ns:SetElementAnchor(storageUnit, key, point)
		ReflowBody(body)
	end)

	row = AddAxisRows(body, row, title .. " offset", OFFSET_MIN, OFFSET_MAX, function()
		return ns:GetElementOffset(storageUnit, key)
	end, function(axis, value)
		ns:SetElementOffset(storageUnit, key, axis, value)
	end)

	local gapFrom = #body.controls + 1

	row = AddSizeRow(body, row, title .. " gap", SPACING_MIN, SPACING_MAX, storageUnit, key .. "Gap")

	TagShownRows(body, gapFrom, function()
		return ns:GetElementAnchor(storageUnit, key) ~= "CENTER"
	end)

	row = AddShownRow(body, row, matchLabel, storageUnit, key .. "Match", function()
		ns:DeferMethod(ns, "UpdatePixelGeometry")
		ReflowBody(body)
	end)

	TagRows(body, from, IsShown)

	from = #body.controls + 1

	row = AddSizeRow(body, row, title .. " size", ICON_SIZE_MIN, SIZE_MAX, storageUnit, key)

	TagRows(body, from, function()
		return IsShown() and not ns:IsElementShown(storageUnit, key .. "Match")
	end)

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

	return AddSideRows(body, row, storageUnit, key, noun:gsub("^%l", string.upper), sides, "Match " .. noun .. " to cast bar height", IsShown)
end

local function AddUnitLinkRow(body, previous, unit, section, OnChanged)
	local units = ns:GetElementUnits(section)

	if #units < 2 then
		return previous
	elseif unit == ALL_KEY then
		return AddLinkRow(body, previous, section, units)
	end

	return AddToggleRow(body, previous, "Use All units settings", function()
		return ns:IsElementLinked(unit, section)
	end, function(value)
		ns:SetElementLinked({ unit }, section, value)

		if OnChanged then
			OnChanged()
		end

		ns:RefreshOptionsWindow()
	end)
end

local function LockLinkedRows(body, first, unit, section)
	if unit == ALL_KEY or #ns:GetElementUnits(section) < 2 then
		return
	end

	local last = #body.controls

	body.refreshers[#body.refreshers + 1] = function()
		local linked = ns:IsElementLinked(unit, section)

		for index = first, last do
			body.controls[index].locked = linked
			ApplyRowState(body.controls[index])
		end
	end
end

local DETAIL_ROWS = {
	portrait = function(body, row, storageUnit, key)
		local function IsShown()
			return ns:IsElementShown(storageUnit, key)
		end

		local from = #body.controls + 1

		row = AddDropdownRow(body, row, "Style", ns:GetPortraitStyles(), function()
			return ns:GetPortraitStyle(storageUnit)
		end, function(value)
			ns:SetPortraitStyle(storageUnit, value)
			ReflowBody(body)
		end)

		TagRows(body, from, IsShown)

		from = #body.controls + 1

		row = AddShownRow(body, row, "Mirror portrait", storageUnit, "portraitMirror")

		TagRows(body, from, function()
			return IsShown() and ns:GetPortraitStyle(storageUnit) == "portrait"
		end)

		return AddSideRows(body, row, storageUnit, key, "Portrait", ICON_SIDES, "Match portrait to frame height", IsShown)
	end,
	castbar = function(body, row, storageUnit, key)
		local function IsBoxed()
			local placement = ns:GetElementPlacement(storageUnit, key)
			return placement == ns.PLACEMENT_OUTSIDE or placement == ns.PLACEMENT_FREE
		end

		row = AddCastbarIconRows(body, row, storageUnit, "castbarIcon", "icon", ICON_SIDES)
		row = AddCastbarIconRows(body, row, storageUnit, "castbarShield", "shield", SHIELD_SIDES)

		local shieldStyleFrom = #body.controls + 1

		row = AddDropdownRow(body, row, "Shield style", ns:GetShieldStyles(), function()
			return ns:GetShieldStyle()
		end, function(value)
			ns:SetShieldStyle(value)
		end)

		TagRows(body, shieldStyleFrom, function()
			return ns:IsElementShown(storageUnit, "castbarShield")
		end)

		row = AddSizeRow(body, row, "Height", SIZE_MIN, SIZE_MAX, storageUnit, "castbar")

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

		local widthMatchFrom = #body.controls + 1

		row = AddShownRow(body, row, "Match cast bar to frame width", storageUnit, "castbarWidthMatch", function()
			ns:DeferMethod(ns, "UpdatePixelGeometry")
			ReflowBody(body)
		end)

		local widthFrom = #body.controls + 1

		row = AddSizeRow(body, row, "Width", 20, 400, storageUnit, "castbarWidth")

		TagShownRows(body, widthMatchFrom, IsBoxed)

		TagRows(body, widthFrom, function()
			return not ns:IsElementShown(storageUnit, "castbarWidthMatch")
		end)

		if storageUnit == "player" or storageUnit == ALL_KEY then
			row = AddShownRow(body, row, "Show latency", storageUnit, "castbarLatency")
		end

		row = AddFontRows(body, row, storageUnit, "castbarText", "spell name ")
		row = AddSliderRow(body, row, "Spell name max width (0 = unlimited)", 0, 300, function()
			return ns:GetElementWidth(storageUnit, "castbarText")
		end, function(value)
			ns:SetElementWidth(storageUnit, "castbarText", value)
		end)
		return AddFontRows(body, row, storageUnit, "castbarTime", "cast time ")
	end,
	swingtimer = function(body, row, storageUnit)
		row = AddShownRow(body, row, "Only show in combat", storageUnit, "swingtimerCombat")
		row = AddShownRow(body, row, "Show timer", storageUnit, "swingtimerTime")

		row = AddFontRows(body, row, storageUnit, "swingtimerTime", "timer ")

		row = AddShownRow(body, row, "Separate bars", storageUnit, "swingtimerSeparate", function()
			ReflowBody(body)
		end)

		local gapFrom = #body.controls + 1

		row = AddSizeRow(body, row, "Gap between bars", SPACING_MIN, SPACING_MAX, storageUnit, "swingtimerGap")

		TagRows(body, gapFrom, function()
			return ns:IsElementShown(storageUnit, "swingtimerSeparate")
		end)

		for _, entry in ipairs(SWING_BAR_COLORS) do
			row = AddElementColorRow(body, row, entry.label, storageUnit, entry.key)
		end

		return row
	end,
	threat = function(body, row, storageUnit, key)
		row = AddDropdownRow(body, row, "Color", ns:GetThreatColorModes(), function()
			return ns:GetThreatColorMode(storageUnit)
		end, function(value)
			ns:SetElementColorMode(storageUnit, key, value)
		end)

		row = AddElementColorRow(body, row, "Custom color", storageUnit, key)
		row = AddElementOpacityRow(body, row, "Opacity", storageUnit, key)

		return AddShownRow(body, row, "Color border", storageUnit, "threatBorder")
	end,
	quest = function(body, row)
		return AddDropdownRow(body, row, "Icon style", ns:GetQuestIconStyles(), function()
			return ns:GetQuestIconStyle()
		end, function(value)
			ns:SetQuestIconStyle(value)
		end)
	end,
	grouprole = function(body, row)
		return AddDropdownRow(body, row, "Icon style", ns:GetRoleIconStyles(), function()
			return ns:GetRoleIconStyle()
		end, function(value)
			ns:SetRoleIconStyle(value)
		end)
	end,
	[ns.DISPEL_SECTION] = function(body, row, storageUnit)
		for _, entry in ipairs(DISPEL_ROWS) do
			row = AddShownRow(body, row, entry.label, storageUnit, entry.key)
		end

		return row
	end,
}

local LAYOUT_ROWS = {
	pvp = function(body, row)
		return AddDropdownRow(body, row, "Icon style", ns:GetPvPIconStyles(), function()
			return ns:GetPvPIconStyle()
		end, function(value)
			ns:SetPvPIconStyle(value)
		end)
	end,
}

local COLOR_ROWS = {
	healthbar = function(body, row, storageUnit)
		return AddShownRow(body, row, "Color by dispellable debuff", storageUnit, "healthbarDispel")
	end,
	powerbar = function(body, row, storageUnit)
		row = AddShownRow(body, row, "Show cost prediction", storageUnit, "powerbarCost")
		row = AddElementColorRow(body, row, "Cost prediction color", storageUnit, "powerbarCost")

		return AddElementOpacityRow(body, row, "Cost prediction opacity", storageUnit, "powerbarCost")
	end,
	castbar = function(body, row, storageUnit)
		return AddElementColorRow(body, row, "Not interruptible color", storageUnit, "castbarUninterruptible")
	end,
}

local function AddExtraRows(builders, body, row, storageUnit, key)
	local AddRows = builders[key]
	return AddRows and AddRows(body, row, storageUnit, key) or row
end

local function BuildElementPage(body, unit, info)
	local storageUnit = StorageUnit(unit, info.key)
	local row

	local function IsDetached()
		return ns:GetElementPlacement(storageUnit, info.key) == ns.PLACEMENT_FREE
	end

	local function IsAttached()
		local placement = ns:GetElementPlacement(storageUnit, info.key)
		return placement == ns.PLACEMENT_OUTSIDE or placement == ns.PLACEMENT_ABOVE
	end

	local function IsStacked()
		return not IsDetached()
	end

	row = AddUnitLinkRow(body, nil, unit, info.key)

	local first = #body.controls + 1

	if not info.noShow then
		row = AddShownRow(body, row, "Show", storageUnit, info.key, function()
			ReflowBody(body)
		end)
	end

	if info.tag then
		row = AddTagEditRow(body, row, "Tag", info.label, function()
			return ns:GetElementTag(storageUnit, info.key)
		end, function(text)
			ns:SetElementTag(storageUnit, info.key, text)
		end)
	end

	if ns:HasElementAnchor(info.key) and not info.noAnchor then
		row = AddDropdownRow(body, row, info.tag and "Alignment" or "Anchor point", AnchorOptions(info.key), function()
			return ns:GetElementAnchor(storageUnit, info.key)
		end, function(point)
			ns:SetElementAnchor(storageUnit, info.key, point)
		end)
	end

	if ns:HasElementAttach(info.key) then
		row = AddDropdownRow(body, row, "Attach to", ns:GetElementAttachments(), function()
			return ns:GetElementAttach(storageUnit, info.key)
		end, function(value)
			ns:SetElementAttach(storageUnit, info.key, value)
		end)
	end

	if ns:HasElementPlacement(info.key) then
		row = AddDropdownRow(body, row, "Placement", ns:GetPlacements(info.key), function()
			return ns:GetElementPlacement(storageUnit, info.key)
		end, function(placement)
			ns:SetElementPlacement(storageUnit, info.key, placement)
			ReflowBody(body)
		end)
	end

	if ns:HasFreePlacement(info.key) then
		local from = #body.controls + 1

		if not info.noWidth then
			row = AddSizeRow(body, row, "Width", 40, 400, storageUnit, info.key .. "Width")
		end

		row = AddAxisRows(body, row, "Position", POSITION_MIN, POSITION_MAX, function()
			return ns:GetElementPosition(storageUnit, info.key)
		end, function(axis, value)
			ns:SetElementPosition(storageUnit, info.key, axis, value)
		end)

		TagShownRows(body, from, IsDetached)
	end

	if ns:HasElementPixelSnap(info.key) then
		local from = #body.controls + 1

		row = AddToggleRow(body, row, "Snap frame width to fit the bars", function()
			return ns:IsElementPixelSnapped(storageUnit, info.key)
		end, function(value)
			ns:SetElementPixelSnapped(storageUnit, info.key, value)
		end)

		TagShownRows(body, from, IsStacked)
	end

	if ns:HasElementLevel(info.key) then
		local minLevel, maxLevel = ns:GetElementLevelRange()

		row = AddSliderRow(body, row, "Frame level", minLevel, maxLevel, function()
			return ns:GetElementLevel(storageUnit, info.key)
		end, function(value)
			ns:SetElementLevel(storageUnit, info.key, value)
		end)
	end

	if not info.noOffset then
		local offsetFrom = #body.controls + 1

		row = AddAxisRows(body, row, "Offset", OFFSET_MIN, OFFSET_MAX, function()
			return ns:GetElementOffset(storageUnit, info.key)
		end, function(axis, value)
			ns:SetElementOffset(storageUnit, info.key, axis, value)
		end)

		if ns:HasElementPlacement(info.key) then
			TagShownRows(body, offsetFrom, IsAttached)
		end
	end

	row = AddExtraRows(DETAIL_ROWS, body, row, storageUnit, info.key)

	if ns:HasElementLayout(info.key) then
		row = AddDropdownRow(body, row, "Style", ns:GetElementLayouts(), function()
			return ns:GetElementLayout(storageUnit, info.key)
		end, function(value)
			ns:SetElementLayout(storageUnit, info.key, value)
		end)
	end

	row = AddExtraRows(LAYOUT_ROWS, body, row, storageUnit, info.key)

	if not info.noSize and ns:HasElementSize(info.key) then
		local label = info.sizeLabel or (info.bar and "Height" or "Size")

		row = AddSizeRow(body, row, label, ns.Defaults.elements[info.key].size.min or SIZE_MIN, SIZE_MAX, storageUnit, info.key)
	end

	if ns:HasElementColorMode(info.key) then
		row = AddDropdownRow(body, row, "Color", ns:GetBarColorModes(), function()
			return ns:GetElementColorMode(storageUnit, info.key)
		end, function(value)
			ns:SetElementColorMode(storageUnit, info.key, value)
		end)

		row = AddElementColorRow(body, row, "Custom color", storageUnit, info.key)

		row = AddExtraRows(COLOR_ROWS, body, row, storageUnit, info.key)
	end

	if ns:HasElementBackground(info.key) then
		row = AddDropdownRow(body, row, "Background", ns:GetBackgroundModes(), function()
			return ns:GetElementBackgroundMode(storageUnit, info.key)
		end, function(value)
			ns:SetElementBackgroundMode(storageUnit, info.key, value)
		end)

		row = AddColorRow(body, row, "Background color", function()
			return ns:GetElementBackgroundColor(storageUnit, info.key)
		end, function(r, g, b)
			ns:SetElementBackgroundColor(storageUnit, info.key, r, g, b)
		end)

		row = AddOpacityRow(body, row, "Background opacity", function()
			return ns:GetElementBackgroundAlpha(storageUnit, info.key)
		end, function(value)
			ns:SetElementBackgroundAlpha(storageUnit, info.key, value)
		end)
	end

	if ns:HasElementWidth(info.key) then
		row = AddSliderRow(body, row, "Max width (0 = unlimited)", 0, 300, function()
			return ns:GetElementWidth(storageUnit, info.key)
		end, function(value)
			ns:SetElementWidth(storageUnit, info.key, value)
		end)
	end

	if info.tag then
		AddFontRows(body, row, storageUnit, info.key, "")
	end

	ReflowBody(body)

	LockLinkedRows(body, first, unit, info.key)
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

local function AddHeaderRow(body, previous, label)
	local row = CreateRow(body, previous, nil, ROW_HEIGHT)
	local header = ns:CreateSectionHeader(row, label)

	ns:SetPoint(header, "TOPLEFT", row, "TOPLEFT", LABEL_INSET, 0)
	ns:SetPoint(header, "TOPRIGHT", row, "TOPRIGHT", -LABEL_INSET, 0)

	return row
end

local function AddPredictionRows(body, previous, unit, element)
	local row = AddHeaderRow(body, previous, PREDICTION_LABELS[element])

	row = AddShownRow(body, row, "Show", unit, element)
	row = AddElementColorRow(body, row, "Color", unit, element)

	return AddElementOpacityRow(body, row, "Opacity", unit, element)
end

local function BuildPredictionPage(body, unit)
	local storageUnit = StorageUnit(unit, PREDICTION_SECTION)
	local row = AddDescriptionRow(body, nil, PREDICTION_DESCRIPTION)

	row = AddUnitLinkRow(body, row, unit, PREDICTION_SECTION)

	local first = #body.controls + 1

	for _, element in ipairs(ns.PREDICTION_ELEMENTS) do
		row = AddPredictionRows(body, row, storageUnit, element)
	end

	LockLinkedRows(body, first, unit, PREDICTION_SECTION)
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
	end
end

function ReflowBody(body)
	local previous
	local shown

	body.contentHeight = 0

	for _, entry in ipairs(body.controls) do
		shown = not entry.IsShown or entry.IsShown()

		entry.row:SetShown(shown)

		if shown then
			entry.row:ClearAllPoints()
			PlaceRow(body, entry.row, previous)
			previous = entry.row
		end

		if entry.IsEnabled then
			ApplyRowState(entry)
		end
	end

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

local PRIORITY_SECTION = ns.PRIORITY_SECTION
local PRIORITY_DESCRIPTION = "Only one indicator in a group is shown at a time. The one highest in "
	.. "the list wins, and the rest stay hidden while it is visible. Groups themselves are shared "
	.. "by every unit, but which indicators are in them, and in what order, is set per unit."

local function ElementLabel(key)
	for _, info in ipairs(ELEMENTS) do
		if info.key == key then
			return info.label
		end
	end

	return key
end

local function PriorityGroupLabel(key)
	for _, entry in ipairs(ns:GetPriorityGroups()) do
		if entry.key == key then
			return entry.label
		end
	end
end

local function ResyncPriorityPages()
	ResyncPages(PRIORITY_SECTION)
end

local function BuildPriorityPage(body, unit)
	local groups = ns:GetPriorityGroups()

	body.selectedGroupKey = body.selectedGroupKey or (groups[1] and groups[1].key)

	local function MemberEntries()
		local entries = {}

		if body.selectedGroupKey then
			for _, element in ipairs(ns:GetPriorityMembers(unit, body.selectedGroupKey)) do
				entries[#entries + 1] = { key = element, label = ElementLabel(element) }
			end
		end

		return entries
	end

	local function Candidates()
		local options = {}

		for _, element in ipairs(ns:GetPriorityCandidates(unit)) do
			options[#options + 1] = { value = element, label = ElementLabel(element) }
		end

		return options
	end

	local function Layout()
		local hasGroup = body.selectedGroupKey ~= nil
		local candidates

		if body.pendingElement and ns:GetPriorityGroupOf(unit, body.pendingElement) then
			body.pendingElement = nil
		end

		if not body.pendingElement then
			candidates = Candidates()
			body.pendingElement = candidates[1] and candidates[1].value
		end

		body.members:SetShown(hasGroup)
		body.list:SetShown(hasGroup)
		body.list:SetEntries(MemberEntries())

		body.contentHeight = body.description:GetHeight() + PAGE_GAP + body.strip:GetHeight()
			+ PAGE_GAP + body.links:GetHeight()

		if hasGroup then
			body.contentHeight = body.contentHeight + PAGE_GAP + body.members:GetHeight()
				+ PAGE_GAP + body.list:GetHeight()
		end

		FitBody(body)
	end

	local function SelectGroup(key)
		body.selectedGroupKey = key
		body.pendingElement = nil
		body.strip:SetEntries(ns:GetPriorityGroups(), key)
		Layout()
	end

	local function CreateGroup(label)
		body.selectedGroupKey = ns:AddPriorityGroup(label)
		body.pendingElement = nil
		ResyncPriorityPages()
	end

	local function RenameGroup(key, label)
		ns:RenamePriorityGroup(key, label)
		ResyncPriorityPages()
	end

	local function DoDeleteGroup(key)
		local entries = ns:GetPriorityGroups()

		if body.selectedGroupKey == key then
			for index, entry in ipairs(entries) do
				if entry.key == key then
					body.selectedGroupKey = (entries[index - 1] or entries[index + 1] or EMPTY).key
					break
				end
			end
		end

		ns:RemovePriorityGroup(key)
		ResyncPriorityPages()
		ns:RefreshOptionsWindow()
	end

	local function DeleteGroup(key)
		StaticPopup_Show(DELETE_POPUP, PriorityGroupLabel(key), nil, function()
			DoDeleteGroup(key)
		end)
	end

	body.description = ns:CreateDescription(body, PAGE_WIDTH - LABEL_INSET, PRIORITY_DESCRIPTION)
	body.description:SetPoint("TOPLEFT", body, "TOPLEFT", LABEL_INSET, 0)

	body.strip = ns:CreateEditableTabStrip(body, PAGE_WIDTH, SelectGroup, CreateGroup, RenameGroup, DeleteGroup)
	body.strip:SetPoint("TOPLEFT", body.description, "BOTTOMLEFT", -LABEL_INSET, -PAGE_GAP)

	local links = CreateBody(body)
	links:SetPoint("TOPLEFT", body.strip, "BOTTOMLEFT", 0, -PAGE_GAP)
	links:SetPoint("RIGHT", body, "RIGHT", 0, 0)
	body.links = links

	AddUnitLinkRow(links, nil, unit, PRIORITY_SECTION, ResyncPriorityPages)

	links:SetHeight(links.contentHeight)

	local members = CreateBody(body)
	members:SetPoint("TOPLEFT", links, "BOTTOMLEFT", 0, -PAGE_GAP)
	members:SetPoint("RIGHT", body, "RIGHT", 0, 0)
	body.members = members

	local addButton, addDropdown, addRow

	AddControlRow(members, nil, "Add indicator", DROPDOWN_OFFSET, function(controlRow)
		local dropdown = ns:CreateDropdown(controlRow, Candidates, function()
			return body.pendingElement
		end, function(value)
			body.pendingElement = value
		end)

		addDropdown = dropdown
		addRow = controlRow

		addButton = ns:CreateButton(controlRow, "Add", function()
			if body.pendingElement and body.selectedGroupKey then
				ns:AddPriorityMember(unit, body.selectedGroupKey, body.pendingElement)
				body.pendingElement = nil
				ResyncPriorityPages()
				ns:RefreshOptionsWindow()
			end
		end)
		addButton:SetSize(LINK_BUTTON_WIDTH, BUTTON_HEIGHT)

		return dropdown
	end, function(dropdown)
		dropdown:GenerateMenu()
	end)

	addButton:SetPoint("RIGHT", addRow, "LEFT", TAG_BUTTON_RIGHT, 0)

	addDropdown:ClearAllPoints()
	addDropdown:SetPoint("RIGHT", addButton, "LEFT", -(TAG_BUTTON_OFFSET + 4 + addDropdown.IncrementButton:GetWidth()), 0)

	members:SetHeight(members.contentHeight)

	body.list = ns:CreateOrderedList(body, TAG_BUTTON_RIGHT, function(key, delta)
		ns:MovePriorityMember(unit, body.selectedGroupKey, key, delta)
		ResyncPriorityPages()
	end, function(key)
		ns:RemovePriorityMember(unit, body.selectedGroupKey, key)
		body.pendingElement = nil
		ResyncPriorityPages()
		ns:RefreshOptionsWindow()
	end)
	body.list:SetPoint("TOP", members, "BOTTOM", 0, -PAGE_GAP)

	function body:Resync()
		if not PriorityGroupLabel(body.selectedGroupKey) then
			body.selectedGroupKey = (ns:GetPriorityGroups()[1] or EMPTY).key
		end

		body.strip:SetEntries(ns:GetPriorityGroups(), body.selectedGroupKey)
		Layout()
	end

	body.refreshers[#body.refreshers + 1] = function()
		local editable = unit == ALL_KEY or not ns:IsElementLinked(unit, PRIORITY_SECTION)

		for _, entry in ipairs(members.controls) do
			SetRowEnabled(entry, editable)
		end

		addButton:SetEnabled(editable and body.pendingElement ~= nil)
		body.list:SetEnabled(editable)

		RefreshRows(links)

		RefreshRows(members)
	end

	body.strip:SetEntries(groups, body.selectedGroupKey)
	Layout()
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

	local row = AddToggleRow(fields, nil, "Show", Get("shown"), Set("shown"))
	local from

	TagRestrictedRows(fields, 1)

	row = RegisterControl(fields, AddHeaderRow(fields, row, "Filter"))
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

	row = RegisterControl(fields, AddHeaderRow(fields, row, "Layout"))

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

	row = AddDropdownRow(fields, row, "Anchor point", AnchorOptions(AURA_SECTION), Get("point"), Set("point"))

	from = #fields.controls + 1
	row = AddAxisRows(fields, row, "Offset", OFFSET_MIN, OFFSET_MAX, function()
		return ns:GetAuraValue(unit, key, "x"), ns:GetAuraValue(unit, key, "y")
	end, function(axis, value)
		ns:SetAuraValue(unit, key, axis, value)
	end)
	TagShownRows(fields, from, IsAttached)

	from = #fields.controls + 1
	row = AddAxisRows(fields, row, "Position", POSITION_MIN, POSITION_MAX, function()
		return ns:GetAuraValue(unit, key, "posX"), ns:GetAuraValue(unit, key, "posY")
	end, function(axis, value)
		ns:SetAuraValue(unit, key, "pos" .. axis:upper(), value)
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

	row = RegisterControl(fields, AddHeaderRow(fields, row, "Icon"))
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
	local storageUnit = StorageUnit(unit, AURA_SECTION)
	local Layout, ShowFields

	body.fieldsByKey = {}

	local function IsLinked()
		return unit ~= ALL_KEY and ns:IsElementLinked(unit, AURA_SECTION)
	end

	local function Entries()
		local entries = ns:GetAuraGroups(unit)

		for _, entry in ipairs(entries) do
			entry.locked = IsLinked() or nil
		end

		return entries
	end

	local function LockRows(section, from)
		local linked = IsLinked()
		local secret = ns:AreAurasSecret()
		local entry

		for index = 1, #section.controls do
			entry = section.controls[index]

			if entry.control then
				entry.locked = linked and index >= (from or 1) or secret and entry.restricted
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
		body.links:ClearAllPoints()
		body.links:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -noticeHeight)
		body.links:SetPoint("RIGHT", body, "RIGHT", 0, 0)

		body.footer:ClearAllPoints()
		body.footer:SetPoint("TOPLEFT", body.fields or body.strip, "BOTTOMLEFT", 0, -PAGE_GAP)
		body.footer:SetPoint("RIGHT", body, "RIGHT", 0, 0)

		body.contentHeight = noticeHeight + body.links:GetHeight() + PAGE_GAP + body.strip:GetHeight()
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
		if not (IsLinked() or ns:AreAurasSecret()) then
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

	local links = CreateBody(body)
	body.links = links

	local function OnLinkChanged()
		ns:DeferMethod(ns, "UpdateAuras")
		ResyncAuraPages()
	end

	local row = AddUnitLinkRow(links, nil, unit, AURA_SECTION, OnLinkChanged)

	local swapFrom = #links.controls + 1

	TagRestrictedRows(links, 1)

	AddShownRow(links, row, "Debuffs first on hostile units", storageUnit, ns.AURA_SWAP_KEY)

	links:SetHeight(links.contentHeight)

	body.strip = ns:CreateEditableTabStrip(body, PAGE_WIDTH, SelectGroup, CreateGroup, RenameGroup, DeleteGroup)
	body.strip:SetPoint("TOPLEFT", links, "BOTTOMLEFT", 0, -PAGE_GAP)

	local footer = CreateBody(body)
	body.footer = footer

	row = AddHeaderRow(footer, nil, "Text")
	row = AddFontRows(footer, row, storageUnit, ns.AURA_COUNT_KEY, "stack ")
	row = AddFontRows(footer, row, storageUnit, ns.AURA_DURATION_KEY, "duration ")
	AddShownRow(footer, row, "Scale duration with icon size", storageUnit, ns.AURA_DURATION_SCALE_KEY)
	TagRestrictedRows(footer, 1)
	footer:SetHeight(footer.contentHeight)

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
		for _, section in ipairs({ links, footer, body.fields }) do
			RefreshRows(section)
		end

		LockRows(links, swapFrom)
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

local function CreatePage(parent)
	local container = CreateFrame("Frame", nil, parent)
	container:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -PAGE_GAP)
	container:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
	container:Hide()

	local scroll = CreateFrame("ScrollFrame", nil, container)
	scroll:SetPoint("TOPLEFT", container, "TOPLEFT", 0, 0)
	scroll:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -22, 0)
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

local function ShowPage(unit, section, Build, info)
	local pageKey = unit .. "/" .. section
	local page = pages[pageKey]

	if not page then
		page = CreatePage(content)
		pages[pageKey] = page
	end

	if not page.built then
		page.built = true
		Build(page.content, unit, info)
		page.content:SetHeight(page.content.contentHeight)
	end

	for _, other in next, pages do
		other:SetShown(other == page)
	end

	RefreshPage(page)
	UpdateScrollBar(page.scroll, page.scrollBar, page.content)
end

local PAGE_BUILDERS = {
	[CUSTOM_TEXT_SECTION] = BuildCustomTextPage,
	[PREDICTION_SECTION] = BuildPredictionPage,
	[PRIORITY_SECTION] = BuildPriorityPage,
	[AURA_SECTION] = BuildAurasPage,
}

local function SelectSection(index)
	local unit = UNITS[unitIndex]
	local element = buttons[index].element

	selectedElement = element

	for position, button in ipairs(buttons) do
		button:SetSelected(position == index)
	end

	RefreshPreviewButton()

	header.Title:SetText(buttons[index].Label:GetText())

	if not element then
		ShowPage(unit.key, "frame", unit.key == ALL_KEY and BuildGeneralPage or BuildFramePage)
	else
		ShowPage(unit.key, element.key, PAGE_BUILDERS[element.key] or BuildElementPage, element)
	end
end

local function GetListButton(index)
	local button = buttons[index]

	if not button then
		button = ns:CreateCategoryButton(list, "", function()
			SelectSection(index)
		end)
		buttons[index] = button
	end

	return button
end

local function ListLabel(unit, entry)
	if entry.element and unit ~= ALL_KEY and ns:IsElementLinked(unit, entry.element.key) then
		return entry.label .. " *"
	end

	return entry.label
end

function RefreshListLabels()
	local unit = UNITS[unitIndex].key

	for _, button in ipairs(buttons) do
		if button:IsShown() then
			button.Label:SetText(ListLabel(unit, button.entry))
		end
	end
end

local function BuildList()
	local unit = UNITS[unitIndex]
	local entries = {}

	if unit.key == ALL_KEY then
		entries[1] = { label = "General" }

		for _, info in ipairs(ELEMENTS) do
			entries[#entries + 1] = { label = info.label, element = info }
		end
	else
		entries[1] = { label = "Frame" }

		for _, info in ipairs(ELEMENTS) do
			if ns:HasElement(unit.key, info.key) then
				entries[#entries + 1] = { label = info.label, element = info }
			end
		end
	end

	local previous, button

	for index, entry in ipairs(entries) do
		button = GetListButton(index)
		button.entry = entry
		button.Label:SetText(ListLabel(unit.key, entry))
		button.element = entry.element
		button:ClearAllPoints()

		if previous then
			ns:SetPoint(button, "TOPLEFT", previous, "BOTTOMLEFT", 0, -LIST_SPACING)
		else
			ns:SetPoint(button, "TOPLEFT", list, "TOPLEFT", 0, 0)
		end

		button:Show()
		previous = button
	end

	for index = #entries + 1, #buttons do
		buttons[index]:Hide()
	end

	local height = #entries * button:GetHeight() + (#entries - 1) * LIST_SPACING

	ns:SetHeight(list, math.max(height, LIST_HEIGHT))
	UpdateScrollBar(listScroll, listScrollBar, list)

	SelectSection(1)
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
	db.sync = nil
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

	for _, section in ipairs({ CUSTOM_TEXT_SECTION, PRIORITY_SECTION, AURA_SECTION }) do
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
	[PRIORITY_SECTION] = function(unit, storageUnit)
		ns:StoreUnit(storageUnit, "groups", nil)
		ns:ResetPriorityMembers(storageUnit)
		ResyncPage(unit, PRIORITY_SECTION)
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

	if selectedElement then
		storageUnit = StorageUnit(unit.key, elementKey)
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
	ns:SetSize(frame, 920, 532)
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

	local inner = ns:CreateTabContainer(frame, 454)
	inner:SetPoint("TOPLEFT", frame, "TOPLEFT", 17, -64)

	local labels = {}

	for index, info in ipairs(UNITS) do
		labels[index] = info.label
	end

	local tabs = ns:CreateTabSystem(frame, labels, function(index)
		unitIndex = index
		BuildList()
	end)
	tabs:SetPoint("TOPLEFT", frame, "TOPLEFT", 32, -27)

	listScroll = CreateFrame("ScrollFrame", nil, frame)
	ns:SetSize(listScroll, LIST_WIDTH, LIST_HEIGHT)
	ns:SetPoint(listScroll, "TOPLEFT", frame, "TOPLEFT", 18, -76)
	listScroll:EnableMouseWheel(true)

	listScrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
	listScrollBar:SetPoint("TOPLEFT", listScroll, "TOPRIGHT", -14, 0)
	listScrollBar:SetPoint("BOTTOMLEFT", listScroll, "BOTTOMRIGHT", -14, 0)

	list = CreateFrame("Frame", nil, listScroll)
	ns:SetSize(list, LIST_WIDTH, LIST_HEIGHT)
	listScroll:SetScrollChild(list)

	ScrollUtil.InitScrollFrameWithScrollBar(listScroll, listScrollBar)
	GateMouseWheel(listScroll)

	content = CreateFrame("Frame", nil, frame)
	content:SetPoint("TOPLEFT", listScroll, "TOPRIGHT", 16, 0)
	content:SetPoint("BOTTOMLEFT", listScroll, "BOTTOMRIGHT", 16, 0)
	content:SetPoint("RIGHT", frame, "RIGHT", -22, 0)

	header = ns:CreateSettingsHeader(content)

	local defaults = header.DefaultsButton
	defaults:Show()
	defaults:SetScript("OnClick", function()
		StaticPopup_Show(DEFAULTS_POPUP)
	end)

	previewButton = ns:CreateButton(header, "Preview", TogglePreview)
	previewButton:SetSize(110, BUTTON_HEIGHT)
	previewButton:SetPoint("RIGHT", defaults, "LEFT", -6, 0)

	table.insert(UISpecialFrames, WINDOW_NAME)

	tabs:SelectTab(1)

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
