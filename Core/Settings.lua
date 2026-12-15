local _, ns = ...

local LSM = LibStub("LibSharedMedia-3.0")

local EMPTY = {}

ns.ALL_KEY = "all"
ns.ELEMENT_GROUPS = {
	"elements", "offsets", "anchors", "widths", "sizes", "tags", "levels", "colors",
	"alphas", "placements", "modes", "pixels", "positions", "fonts", "fontSizes", "outlines",
	"shadows", "smoothTexts", "bgModes", "bgColors", "bgAlphas", "layouts", "attachments", "anchorFrames",
}

ns.PREDICTION_SECTION = "prediction"

ns.PREDICTION_ELEMENTS = {
	"healingPlayer", "healingOther", "damageAbsorb", "healAbsorb", "tempLoss",
}

ns.ELEMENT_CHILDREN = {
	healthbar = { "healthbarDispel" },
	powerbar = { "powerbarCost" },
	portrait = { "portraitGap", "portraitMatch", "portraitMirror" },
	castbar = {
		"castbarIcon", "castbarIconGap", "castbarIconMatch", "castbarShield", "castbarShieldGap",
		"castbarShieldMatch", "castbarLatency", "castbarWidth", "castbarWidthMatch", "castbarText",
		"castbarTime", "castbarUninterruptible",
	},
	auras = { "auraCount", "auraDuration", "auraDurationScale" },
	classresource = { "classresourceWidth" },
	additionalpower = { "additionalpowerWidth" },
	swingtimer = {
		"swingtimerWidth", "swingtimerCombat", "swingtimerTime", "swingtimerSeparate", "swingtimerGap", "swingtimerUp",
		"swingtimerMainHand", "swingtimerOffHand", "swingtimerRanged",
	},
	threat = { "threatBorder" },
	[ns.PREDICTION_SECTION] = ns.PREDICTION_ELEMENTS,
	[ns.DISPEL_SECTION] = ns.DISPEL_ELEMENTS,
}

local SHARED_GROUPS = {
	colors = true, alphas = true, modes = true, fonts = true, outlines = true, shadows = true,
	smoothTexts = true, bgModes = true, bgColors = true, bgAlphas = true, layouts = true,
}

ns.PLACEMENT_INSIDE = "inside"
ns.PLACEMENT_OUTSIDE = "outside"
ns.PLACEMENT_FREE = "free"
ns.PLACEMENT_ABOVE = "above"

local INSIDE_OPTION = { value = ns.PLACEMENT_INSIDE, label = "Inside the frame" }
local BELOW_OPTION = { value = ns.PLACEMENT_OUTSIDE, label = "Below the frame" }
local DETACHED_OPTION = { value = ns.PLACEMENT_FREE, label = "Detached" }
local ABOVE_OPTION = { value = ns.PLACEMENT_ABOVE, label = "Above the frame" }

local PLACEMENTS = { INSIDE_OPTION, BELOW_OPTION }
local FREE_PLACEMENTS = { INSIDE_OPTION, BELOW_OPTION, DETACHED_OPTION }
local BOXED_PLACEMENTS = { BELOW_OPTION, DETACHED_OPTION }
local EDGE_PLACEMENTS = { BELOW_OPTION, ABOVE_OPTION, DETACHED_OPTION }

local TEXT_POINTS = { "LEFT", "CENTER", "RIGHT" }

local ANCHOR_POINTS = {
	"TOPLEFT", "TOP", "TOPRIGHT",
	"LEFT", "CENTER", "RIGHT",
	"BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT",
}

local ATTACH_FRAME = "frame"
local ATTACH_HEADER = "header"

local ATTACHMENTS = {
	{ value = ATTACH_FRAME, label = "Frame" },
	{ value = ATTACH_HEADER, label = "Header bar" },
}

local BACKGROUND_MODES = {
	{ value = "black", label = "Black" },
	{ value = "dark", label = "Darkened bar color" },
	{ value = "custom", label = "Custom color" },
}

local LEVEL_MIN, LEVEL_MAX = 0, 10

local SIZE_ORDER = { "targettarget", "player", "target", "focus", "pet", "party", "boss" }

ns.UNIT_KEYS = { "player", "target", "targettarget", "focus", "pet", "party", "boss" }

local HIDDEN_POWER_UNITS = {
	pet = true,
	focus = true,
	targettarget = true,
}

function ns:FindOption(options, value)
	for _, option in ipairs(options) do
		if option.value == value then
			return option
		end
	end
end

function ns:ReadUnit(key, field)
	local stored = ns.db.units[key]
	return stored and stored[field]
end

function ns:StoreUnit(key, field, value)
	ns.db.units[key] = ns.db.units[key] or {}
	ns.db.units[key][field] = value
end

function ns:ReadNested(unit, group, field)
	local sub = ns:ReadUnit(unit, group)
	return sub and sub[field]
end

function ns:StoreNested(unit, group, field, value)
	if not ns:ReadUnit(unit, group) then
		ns:StoreUnit(unit, group, {})
	end

	ns.db.units[unit][group][field] = value
end

local USE_DEFAULT = "useDefault"

local function UseDefaultKey(group, element)
	return group .. ":" .. element
end

local function FollowsShared(unit, group, element)
	return unit ~= ns.ALL_KEY and SHARED_GROUPS[group] and not ns:ReadNested(unit, USE_DEFAULT, UseDefaultKey(group, element))
end

function ns:ReadElement(unit, group, element)
	local stored = ns:ReadNested(unit, group, element)

	if stored == nil and FollowsShared(unit, group, element) then
		return ns:ReadNested(ns.ALL_KEY, group, element)
	end

	return stored
end

function ns:IsSharedGroup(group)
	return not not SHARED_GROUPS[group]
end

function ns:IsOverridden(unit, group, element)
	return unit ~= ns.ALL_KEY and ns:IsSharedGroup(group)
		and (ns:ReadNested(unit, group, element) ~= nil or not FollowsShared(unit, group, element))
end

function ns:IsChanged(unit, group, element)
	if ns:ReadNested(unit, group, element) ~= nil then
		return true
	end

	return FollowsShared(unit, group, element) and ns:ReadNested(ns.ALL_KEY, group, element) ~= nil
end

function ns:GetOverrideUnits(group, element)
	local units = {}

	for _, unit in ipairs(ns.UNIT_KEYS) do
		if ns:IsOverridden(unit, group, element) then
			units[#units + 1] = unit
		end
	end

	return units
end

local function RefreshFields(unit)
	ns:ApplyMedia()
	ns:UpdateElements()
	ns:ApplyElementColors()
	ns:UpdateTags()
	ns:DeferMethod(ns, "UpdatePixelGeometry", unit ~= ns.ALL_KEY and unit or nil)
end

function ns:ClearOverrides(unit, fields)
	for _, field in ipairs(fields) do
		if SHARED_GROUPS[field[1]] then
			ns:StoreNested(unit, field[1], field[2], nil)
			ns:StoreNested(unit, USE_DEFAULT, UseDefaultKey(field[1], field[2]), nil)
		end
	end

	RefreshFields(unit)
end

function ns:CopySection(fromUnit, toUnits, fields)
	local group, element, value, key

	for _, toUnit in ipairs(toUnits) do
		for _, field in ipairs(fields) do
			group, element = field[1], field[2]
			value = ns:ReadNested(fromUnit, group, element)
			key = UseDefaultKey(group, element)
			ns:StoreNested(toUnit, group, element, type(value) == "table" and CopyTable(value) or value)
			ns:StoreNested(toUnit, USE_DEFAULT, key, ns:ReadNested(fromUnit, USE_DEFAULT, key))
		end
	end

	RefreshFields()
end

function ns:ResetToDefaults(unit, fields)
	local group, element

	for _, field in ipairs(fields) do
		group, element = field[1], field[2]
		ns:StoreNested(unit, group, element, nil)
		ns:StoreNested(unit, USE_DEFAULT, UseDefaultKey(group, element), unit ~= ns.ALL_KEY and SHARED_GROUPS[group]
			and ns:ReadNested(ns.ALL_KEY, group, element) ~= nil or nil)
	end

	RefreshFields(unit)
end

local function Info(element)
	return ns.Defaults.elements[element] or EMPTY
end

local function UnitDefault(unit, element, field)
	local values = Info(element)[field]

	if not values then
		return nil
	elseif values[unit] ~= nil then
		return values[unit]
	end

	return values.default
end

local function ReadOrDefault(unit, group, element, field)
	local stored = ns:ReadElement(unit, group, element)

	if stored ~= nil then
		return stored
	end

	return UnitDefault(unit, element, field)
end

local function GeometryKey(unit)
	return unit ~= ns.ALL_KEY and unit or nil
end

function ns:StoreGeometry(unit, group, element, value)
	ns:StoreNested(unit, group, element, value)
	ns:DeferMethod(ns, "UpdatePixelGeometry", GeometryKey(unit))
end

local function StoreColor(unit, group, element, value)
	ns:StoreNested(unit, group, element, value)
	ns:ApplyElementColors()
end

local function StoreFont(unit, group, element, value)
	ns:StoreNested(unit, group, element, value)
	ns:ApplyMedia()
end

local function ReadAxes(unit, group, element, default)
	local stored = ns:ReadElement(unit, group, element) or EMPTY

	return stored.x or default[1] or 0, stored.y or default[2] or 0
end

local function StoreAxis(unit, group, element, axis, value)
	local stored = ns:ReadNested(unit, group, element) or {}

	stored[axis] = value
	ns:StoreGeometry(unit, group, element, stored)
end

function ns:GetUnitKey(unit)
	for _, prefix in ipairs(SIZE_ORDER) do
		if unit:match("^" .. prefix) then
			return prefix
		end
	end
end

function ns:GetUnitSizes(key)
	local defaults = ns.Defaults.units[key] or ns.Defaults.unitFallback

	return ns:ReadUnit(key, "width") or defaults.width, ns:ReadUnit(key, "height") or defaults.height
end

function ns:SetUnitSize(key, field, value)
	if field == "width" then
		value = ns:SnapWidthToPips(key, value)
	end

	ns:StoreUnit(key, field, value)
	ns:DeferMethod(ns, "UpdatePixelGeometry", key)
end

function ns:IsUnitPowerShown(key)
	local shown = ns:ReadUnit(key, "showPower")

	if shown == nil then
		return not HIDDEN_POWER_UNITS[key]
	end

	return shown
end

function ns:SetUnitPowerEnabled(key, enabled)
	ns:StoreUnit(key, "showPower", enabled)
	ns:UpdatePower()
end

function ns:IsHealerPowerOnly(key)
	return not not ns:ReadUnit(key, "healerPower")
end

local HEALER_POWER_EVENTS = { "PLAYER_ROLES_ASSIGNED", "GROUP_ROSTER_UPDATE" }

local function AnyHealerPowerOnly()
	for _, key in ipairs(ns.UNIT_KEYS) do
		if ns:IsHealerPowerOnly(key) then
			return true
		end
	end

	return false
end

function ns:ApplyHealerPowerEvents()
	local wanted = AnyHealerPowerOnly()
	local registered

	for _, event in ipairs(HEALER_POWER_EVENTS) do
		registered = ns:IsEventRegistered(event, ns.UpdatePower)

		if wanted and not registered then
			ns:RegisterEvent(event, ns.UpdatePower)
		elseif registered and not wanted then
			ns:UnregisterEvent(event, ns.UpdatePower)
		end
	end
end

function ns:SetHealerPowerOnly(key, enabled)
	ns:StoreUnit(key, "healerPower", enabled)
	ns:ApplyHealerPowerEvents()
	ns:UpdatePower()
end

function ns:IsHidingFriendlyNPCPower(key)
	local hidden = ns:ReadUnit(key, "hideFriendlyNPCPower")

	if hidden == nil then
		return not not (ns.Defaults.units[key] or EMPTY).hideFriendlyNPCPower
	end

	return hidden
end

function ns:SetHideFriendlyNPCPower(key, enabled)
	ns:StoreUnit(key, "hideFriendlyNPCPower", enabled)
	ns:UpdatePower()
end

function ns:GetUnitOffset(key)
	local defaults = ns.Defaults.units[key] or EMPTY

	return ns:ReadUnit(key, "posX") or defaults.posX or 0, ns:ReadUnit(key, "posY") or defaults.posY or 0
end

function ns:SetUnitOffset(key, axis, value)
	ns:StoreUnit(key, axis == "x" and "posX" or "posY", value)
	ns:DeferMethod(ns, "UpdatePositions")
end

function ns:HasUnitSpacing(key)
	return ns.Defaults.units[key] and ns.Defaults.units[key].spacing ~= nil
end

function ns:GetUnitSpacing(key)
	local defaults = ns.Defaults.units[key]
	return ns:ReadUnit(key, "spacing") or (defaults and defaults.spacing)
end

function ns:SetUnitSpacing(key, value)
	ns:StoreUnit(key, "spacing", value)
	ns:DeferMethod(ns, "ApplyGroupLayout")
end

function ns:GetPartyGrowth()
	return ns:ReadUnit("party", "growth") or ns.Defaults.units.party.growth
end

function ns:SetPartyGrowth(growth)
	ns:StoreUnit("party", "growth", growth)
	ns:DeferMethod(ns, "ApplyGroupLayout")
end

function ns:IsPartyPlayerShown()
	return not not ns:ReadUnit("party", "showPlayer")
end

function ns:SetPartyPlayerShown(shown)
	ns:StoreUnit("party", "showPlayer", shown)
	ns:DeferMethod(ns, "ApplyGroupLayout")
end

function ns:IsUnitEnabled(key)
	return ns:ReadUnit(key, "enabled") ~= false
end

function ns:SetUnitEnabled(key, enabled)
	ns:StoreUnit(key, "enabled", enabled)
end

function ns:GetElementUnits(element)
	local units = {}

	for _, unit in ipairs(ns.UNIT_KEYS) do
		if ns:HasElement(unit, element) then
			units[#units + 1] = unit
		end
	end

	return units
end

function ns:HasElement(unit, element)
	local units = ns.ELEMENT_UNITS[element]

	return not units or not not units[unit]
end

function ns:IsElementShown(unit, element)
	local shown = ns:ReadElement(unit, "elements", element)

	if shown == nil then
		return not UnitDefault(unit, element, "hidden")
	end

	return shown
end

function ns:SetElementShown(unit, element, shown)
	ns:StoreNested(unit, "elements", element, shown)
	ns:UpdateElements()
	ns:ApplyElementColors()

	if ns:HasElementPlacement(element) then
		ns:DeferMethod(ns, "UpdatePixelGeometry", GeometryKey(unit))
	end
end

function ns:GetElementOffset(unit, element)
	local default = Info(element).offset or EMPTY
	return ReadAxes(unit, "offsets", element, default[unit] or default)
end

function ns:SetElementOffset(unit, element, axis, value)
	StoreAxis(unit, "offsets", element, axis, value)
end

function ns:GetElementPosition(unit, element)
	local default = Info(element).position or EMPTY
	return ReadAxes(unit, "positions", element, default[unit] or default)
end

function ns:SetElementPosition(unit, element, axis, value)
	StoreAxis(unit, "positions", element, axis, value)
end

local DETACHED_POINT = "BOTTOM"

ns.ANCHOR_FRAME_SCREEN = "screen"
ns.ANCHOR_FRAME_UNIT = "unit"

local ANCHOR_FRAMES = {
	{ value = ns.ANCHOR_FRAME_SCREEN, label = "Screen" },
	{ value = ns.ANCHOR_FRAME_UNIT, label = "Unit frame" },
}

function ns:GetAnchorFrames()
	return ANCHOR_FRAMES
end

function ns:GetElementAnchorFrame(unit, element)
	return ns:ReadElement(unit, "anchorFrames", element) or ns.ANCHOR_FRAME_SCREEN
end

function ns:SetElementAnchorFrame(unit, element, value)
	ns:StoreGeometry(unit, "anchorFrames", element, value)
end

function ns:GetElementPositionPoint(unit, element)
	return (ns:ReadElement(unit, "positions", element) or EMPTY).point or DETACHED_POINT
end

function ns:SetElementPositionPoint(unit, element, point)
	StoreAxis(unit, "positions", element, "point", point)
end

function ns:PlaceDetached(region, frame, element)
	local unit = frame.unitKey
	local x, y = ns:GetElementPosition(unit, element)
	local point = ns:GetElementPositionPoint(unit, element)
	local relative = ns:GetElementAnchorFrame(unit, element) == ns.ANCHOR_FRAME_UNIT and frame or UIParent

	ns:SetPoint(region, point, relative, point, x, y)
end

function ns:GetAnchorPoints(element)
	return Info(element).tag and TEXT_POINTS or ANCHOR_POINTS
end

function ns:HasElementAnchor(element)
	return Info(element).anchor ~= nil
end

function ns:GetElementAnchor(unit, element)
	return ReadOrDefault(unit, "anchors", element, "anchor")
end

function ns:SetElementAnchor(unit, element, point)
	ns:StoreGeometry(unit, "anchors", element, point)
end

function ns:HasElementPixelSnap(element)
	return Info(element).pixelSnap ~= nil
end

function ns:IsElementPixelSnapped(unit, element)
	return not not ReadOrDefault(unit, "pixels", element, "pixelSnap")
end

function ns:SetElementPixelSnapped(unit, element, value)
	ns:StoreGeometry(unit, "pixels", element, value)
end

function ns:HasFreePlacement(element)
	return Info(element).freePlacement ~= nil
end

function ns:GetPlacements(element)
	local info = Info(element)

	if not info.freePlacement then
		return PLACEMENTS
	elseif info.noInside and info.above then
		return EDGE_PLACEMENTS
	elseif info.noInside then
		return BOXED_PLACEMENTS
	end

	return FREE_PLACEMENTS
end

function ns:HasElementPlacement(element)
	return Info(element).placement ~= nil
end

function ns:GetElementPlacement(unit, element)
	local stored = ns:ReadElement(unit, "placements", element)

	if stored and ns:FindOption(ns:GetPlacements(element), stored) then
		return stored
	end

	return UnitDefault(unit, element, "placement")
end

function ns:SetElementPlacement(unit, element, placement)
	ns:StoreGeometry(unit, "placements", element, placement)
end

function ns:HasElementAttach(element)
	return ns:HasElementLayout(element) or element == "group" or tContains(ns.TEXT_ELEMENTS, element)
end

function ns:GetElementAttachments()
	return ATTACHMENTS
end

function ns:GetElementAttach(unit, element)
	return ns:ReadElement(unit, "attachments", element) == ATTACH_HEADER and ATTACH_HEADER or ATTACH_FRAME
end

function ns:SetElementAttach(unit, element, value)
	ns:StoreGeometry(unit, "attachments", element, value ~= ATTACH_FRAME and value or nil)
end

function ns:GetAttachTarget(frame, unit, element, default)
	if frame.headerBar:IsShown() and ns:GetElementAttach(unit, element) == ATTACH_HEADER then
		return frame.headerBar
	end

	return default
end

function ns:HasElementWidth(element)
	return Info(element).tag ~= nil
end

function ns:GetElementWidth(unit, element)
	return ns:ReadElement(unit, "widths", element) or UnitDefault(unit, element, "width") or 0
end

function ns:SetElementWidth(unit, element, width)
	ns:StoreGeometry(unit, "widths", element, width)
end

function ns:HasElementLevel(element)
	return Info(element).level ~= nil
end

function ns:GetElementLevelRange()
	return LEVEL_MIN, LEVEL_MAX
end

function ns:GetElementLevel(unit, element)
	return ns:ReadElement(unit, "levels", element) or Info(element).level
end

function ns:SetElementLevel(unit, element, level)
	ns:StoreGeometry(unit, "levels", element, level)
end

function ns:HasElementSize(element)
	return Info(element).size ~= nil
end

function ns:GetElementSize(unit, element)
	local stored = ns:ReadElement(unit, "sizes", element)

	if stored then
		return math.max(stored, (Info(element).size or EMPTY).min or 0)
	end

	return UnitDefault(unit, element, "size")
end

function ns:SetElementSize(unit, element, size)
	ns:StoreGeometry(unit, "sizes", element, size)
end

function ns:GetElementColor(unit, element)
	local color = ns:ReadElement(unit, "colors", element) or Info(element).color or EMPTY

	return color[1] or 1, color[2] or 1, color[3] or 1
end

function ns:SetElementColor(unit, element, r, g, b)
	StoreColor(unit, "colors", element, { r, g, b })
end

function ns:HasElementColorMode(element)
	return Info(element).colorMode ~= nil
end

function ns:GetElementColorMode(unit, element)
	return ReadOrDefault(unit, "modes", element, "colorMode")
end

function ns:SetElementColorMode(unit, element, mode)
	StoreColor(unit, "modes", element, mode)
end

function ns:GetElementAlpha(unit, element)
	return ns:ReadElement(unit, "alphas", element) or Info(element).alpha or 1
end

function ns:SetElementAlpha(unit, element, alpha)
	StoreColor(unit, "alphas", element, alpha)
end

function ns:GetBackgroundModes()
	return BACKGROUND_MODES
end

function ns:HasElementBackground(element)
	return Info(element).background ~= nil
end

function ns:GetElementBackgroundMode(unit, element)
	return ns:ReadElement(unit, "bgModes", element) or Info(element).background
end

function ns:SetElementBackgroundMode(unit, element, mode)
	StoreColor(unit, "bgModes", element, mode)
end

function ns:GetElementBackgroundColor(unit, element)
	local color = ns:ReadElement(unit, "bgColors", element) or EMPTY

	return color[1] or 0, color[2] or 0, color[3] or 0
end

function ns:SetElementBackgroundColor(unit, element, r, g, b)
	StoreColor(unit, "bgColors", element, { r, g, b })
end

function ns:GetElementBackgroundAlpha(unit, element)
	return ns:ReadElement(unit, "bgAlphas", element) or ns.Defaults.backgroundAlpha
end

function ns:SetElementBackgroundAlpha(unit, element, alpha)
	StoreColor(unit, "bgAlphas", element, alpha)
end

function ns:GetTextFont(unit, element)
	return ns:ReadElement(unit, "fonts", element) or LSM:GetDefault("font")
end

function ns:SetTextFont(unit, element, font)
	StoreFont(unit, "fonts", element, font)
end

function ns:GetTextFontSize(unit, element)
	return ns:ReadElement(unit, "fontSizes", element) or Info(element).fontSize or ns.Defaults.fontSize
end

function ns:SetTextFontSize(unit, element, size)
	StoreFont(unit, "fontSizes", element, size)
end

function ns:GetTextOutline(unit, element)
	return ns:ReadElement(unit, "outlines", element) or ns.Defaults.fontOutline
end

function ns:SetTextOutline(unit, element, outline)
	StoreFont(unit, "outlines", element, outline)
end

function ns:HasTextShadow(unit, element)
	return not not ns:ReadElement(unit, "shadows", element)
end

function ns:SetTextShadow(unit, element, shadow)
	StoreFont(unit, "shadows", element, shadow)
end

function ns:IsTextSmooth(unit, element)
	local smooth = ns:ReadElement(unit, "smoothTexts", element)

	if smooth == nil then
		return ns.Defaults.fontSmooth
	end

	return smooth
end

function ns:SetTextSmooth(unit, element, smooth)
	StoreFont(unit, "smoothTexts", element, smooth)
end

function ns:GetElementTag(unit, element)
	return ReadOrDefault(unit, "tags", element, "tag")
end

function ns:SetElementTag(unit, element, tagString)
	ns:StoreNested(unit, "tags", element, tagString)
	ns:UpdateTags()
end

local CUSTOM_TEXT_PREFIX = "customText"

local function CustomTextKey(id)
	return CUSTOM_TEXT_PREFIX .. id
end

local function FindCustomTextIndex(key)
	for index, entry in ipairs(ns.db.customTexts or EMPTY) do
		if CustomTextKey(entry.id) == key then
			return index
		end
	end
end

local function CustomTextDefaults()
	return {
		anchor = { default = "CENTER" },
		offset = { 0, 0 },
		tag = { default = "" },
		hidden = { default = true },
	}
end

ns.TEXT_ELEMENTS = { "name", "health" }
ns.CUSTOM_TEXT_ELEMENTS = {}

function ns:RebuildTextElements()
	local custom = ns.CUSTOM_TEXT_ELEMENTS
	local all = ns.TEXT_ELEMENTS
	local key

	for index = #custom, 1, -1 do
		custom[index] = nil
	end

	for index = #all, 1, -1 do
		all[index] = nil
	end

	all[1], all[2] = "name", "health"

	for _, entry in ipairs(ns.db.customTexts or EMPTY) do
		key = CustomTextKey(entry.id)
		custom[#custom + 1] = key
		all[#all + 1] = key
		ns.Defaults.elements[key] = ns.Defaults.elements[key] or CustomTextDefaults()
	end
end

function ns:GetCustomTexts()
	local entries = {}

	for _, entry in ipairs(ns.db.customTexts or EMPTY) do
		entries[#entries + 1] = { key = CustomTextKey(entry.id), label = entry.label }
	end

	return entries
end

function ns:AddCustomTextElement(label)
	local db = ns.db
	local id = (db.nextCustomTextId or 0) + 1
	local key = CustomTextKey(id)

	db.nextCustomTextId = id
	db.customTexts = db.customTexts or {}
	db.customTexts[#db.customTexts + 1] = { id = id, label = label }

	ns:RebuildTextElements()
	ns:CreateLiveTextElement(key)

	return key
end

function ns:RenameCustomTextElement(key, label)
	local index = FindCustomTextIndex(key)

	if index then
		ns.db.customTexts[index].label = label
	end
end

function ns:RemoveCustomTextElement(key)
	local db = ns.db
	local index = FindCustomTextIndex(key)

	if index then
		table.remove(db.customTexts, index)
	end

	ns.Defaults.elements[key] = nil

	for _, stored in next, db.units do
		for _, group in ipairs(ns.ELEMENT_GROUPS) do
			if stored[group] then
				stored[group][key] = nil
			end
		end
	end

	ns:RebuildTextElements()
	ns:RemoveLiveTextElement(key)
end

function ns:ResetCustomTextElements()
	local db = ns.db

	for _, key in ipairs(ns.CUSTOM_TEXT_ELEMENTS) do
		ns.Defaults.elements[key] = nil
		ns:RemoveLiveTextElement(key)
	end

	db.customTexts = nil
	db.nextCustomTextId = nil

	ns:RebuildTextElements()
end
