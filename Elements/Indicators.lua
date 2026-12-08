local _, ns = ...

local EMPTY = {}

local INDICATOR_SIZE = ns.INDICATOR_SIZE
local INDICATOR_SUBLEVEL = 2
local PVP_FFA_ATLAS = "UI-HUD-UnitFrame-Player-PVP-FFAIcon"

local ICON_MEDIA = [[Interface\AddOns\oUF_Mania\Media\]]
local ICON_MARKUP_SIZE = 32
local ICON_FILES = {
	["AutoQuest-Badge-Campaign"] = { size = 128, canvas = 128 },
	["QuestNormal"] = { size = 64, canvas = 64 },
	["QuestPortraitIcon-Alliance"] = { size = 88, canvas = 128 },
	["QuestPortraitIcon-Horde"] = { size = 96, canvas = 128 },
	[PVP_FFA_ATLAS] = { size = 88, canvas = 128 },
	["UI-LFG-RoleIcon-Tank-Micro"] = { size = 61, canvas = 64 },
	["UI-LFG-RoleIcon-Healer-Micro"] = { size = 61, canvas = 64 },
	["UI-LFG-RoleIcon-DPS-Micro"] = { size = 61, canvas = 64 },
	["UI-LFG-RoleIcon-Tank-Micro-Raid"] = { size = 12, canvas = 16 },
	["UI-LFG-RoleIcon-Healer-Micro-Raid"] = { size = 12, canvas = 16 },
	["UI-LFG-RoleIcon-DPS-Micro-Raid"] = { size = 12, canvas = 16 },
	["GM-icon-role-tank"] = { size = 40, canvas = 64 },
	["GM-icon-role-healer"] = { size = 40, canvas = 64 },
	["GM-icon-role-dps"] = { size = 40, canvas = 64 },
	["icons_16x16_tank"] = { size = 32, canvas = 32 },
	["icons_16x16_heal"] = { size = 32, canvas = 32 },
	["icons_16x16_damage"] = { size = 32, canvas = 32 },
	["groupfinder-icon-role-micro-tank"] = { size = 16, canvas = 16 },
	["groupfinder-icon-role-micro-heal"] = { size = 16, canvas = 16 },
	["groupfinder-icon-role-micro-dps"] = { size = 16, canvas = 16 },
	["UI-HUD-UnitFrame-Target-PortraitOn-Boss-Quest"] = { size = 52, canvas = 64 },
	["UI-HUD-UnitFrame-Player-Group-LeaderIcon"] = { size = 32, canvas = 32 },
	["UI-HUD-UnitFrame-Player-Group-GuideIcon"] = { size = 32, canvas = 32 },
	["UI-HUD-UnitFrame-Player-CombatIcon"] = { size = 32, canvas = 32 },
	["RaidFrame-Icon-Phasing"] = { size = 44, canvas = 64 },
	["RaidFrame-Icon-Rez"] = { size = 44, canvas = 64 },
	["RaidFrame-Icon-SummonPending"] = { size = 44, canvas = 64 },
	["Ghost"] = { size = 128, canvas = 128 },
	["Dead"] = { size = 128, canvas = 128 },
}

for atlas, info in pairs(ICON_FILES) do
	info.file = ICON_MEDIA .. strlower(atlas)
	info.coord = info.size / info.canvas

	if info.size > ICON_MARKUP_SIZE then
		info.markupFile = info.file .. "-small"
		info.markupSize = ICON_MARKUP_SIZE
		info.markupCanvas = ICON_MARKUP_SIZE
	else
		info.markupFile = info.file
		info.markupSize = info.size
		info.markupCanvas = info.canvas
	end
end

local GAME_ICON_CANVAS = 64
local GAME_ICON_INSET = ns.ICON_ZOOM * GAME_ICON_CANVAS

local BANNER_ALLIANCE = ICON_MEDIA .. "pvp-banner-alliance"
local BANNER_HORDE = ICON_MEDIA .. "pvp-banner-horde"
local SQUARE_ALLIANCE = ICON_MEDIA .. "pvp-square-alliance"
local SQUARE_HORDE = ICON_MEDIA .. "pvp-square-horde"

local GAME_ICONS = {
	[BANNER_ALLIANCE] = true,
	[BANNER_HORDE] = true,
	[SQUARE_ALLIANCE] = true,
	[SQUARE_HORDE] = true,
}

function ns:SetIcon(texture, atlas)
	local info = ICON_FILES[atlas]

	if GAME_ICONS[atlas] then
		texture:SetTexture(atlas)
		texture:SetTexCoord(ns.ICON_ZOOM, 1 - ns.ICON_ZOOM, ns.ICON_ZOOM, 1 - ns.ICON_ZOOM)
	elseif info then
		texture:SetTexture(info.file, nil, nil, "TRILINEAR")
		texture:SetTexCoord(0, info.coord, 0, info.coord)
	else
		texture:SetAtlas(atlas, false, nil, true)
	end
end

function ns:CreateIconMarkup(atlas, size)
	local info = ICON_FILES[atlas]

	if GAME_ICONS[atlas] then
		return ("|T%s:%d:%d:0:0:%d:%d:%d:%d:%d:%d|t"):format(
			atlas,
			size,
			size,
			GAME_ICON_CANVAS,
			GAME_ICON_CANVAS,
			GAME_ICON_INSET,
			GAME_ICON_CANVAS - GAME_ICON_INSET,
			GAME_ICON_INSET,
			GAME_ICON_CANVAS - GAME_ICON_INSET
		)
	end

	if info then
		return ("|T%s:%d:%d:0:0:%d:%d:0:%d:0:%d|t"):format(info.markupFile, size, size, info.markupCanvas, info.markupCanvas, info.markupSize, info.markupSize)
	end

	return CreateAtlasMarkup(atlas, size, size)
end

local PVP_ICON_STYLES = {
	{ value = "smallcircle", label = "Small circle",
		Alliance = "UI-HUD-UnitFrame-SmallCircle-Alliance", Horde = "UI-HUD-UnitFrame-SmallCircle-Horde",
		FFA = PVP_FFA_ATLAS },
	{ value = "questportrait", label = "Quest portrait",
		Alliance = "QuestPortraitIcon-Alliance", Horde = "QuestPortraitIcon-Horde",
		FFA = PVP_FFA_ATLAS },
	{ value = "banner", label = "Battle standard",
		Alliance = BANNER_ALLIANCE, Horde = BANNER_HORDE,
		FFA = PVP_FFA_ATLAS },
	{ value = "square", label = "Square icon",
		Alliance = SQUARE_ALLIANCE, Horde = SQUARE_HORDE,
		FFA = PVP_FFA_ATLAS },
}

local function GetPvPStyle()
	return ns:FindOption(PVP_ICON_STYLES, ns.db.pvpIcon) or PVP_ICON_STYLES[1]
end

function ns:GetPvPIconStyles()
	return PVP_ICON_STYLES
end

function ns:GetPvPIconStyle()
	return GetPvPStyle().value
end

function ns:SetPvPIconStyle(value)
	ns.db.pvpIcon = value
	ns:UpdateElements()
	ns:UpdateTags()
end

local pvpAtlasExists = {}

function ns:GetPvPIcon(status)
	local atlas = status and GetPvPStyle()[status]

	if not atlas then
		return nil
	end

	if pvpAtlasExists[atlas] == nil then
		pvpAtlasExists[atlas] = GAME_ICONS[atlas] or ICON_FILES[atlas] ~= nil or C_Texture.GetAtlasInfo(atlas) ~= nil
	end

	return pvpAtlasExists[atlas] and atlas or nil
end

local LAYOUT_ICON = "icon"
local LAYOUT_TAB = "tab"
local LAYOUT_BOX = "box"
local LAYOUT_MEDALLION = "medallion"
local LAYOUT_GOLD_MEDALLION = "goldmedallion"

local LAYOUTS = {
	{ value = LAYOUT_ICON, label = "Icon" },
	{ value = LAYOUT_TAB, label = "Tab" },
	{ value = LAYOUT_BOX, label = "Square frame" },
	{ value = LAYOUT_MEDALLION, label = "Medallion" },
	{ value = LAYOUT_GOLD_MEDALLION, label = "Gold medallion" },
}

local MEDALLIONS = {
	[LAYOUT_MEDALLION] = { atlas = "UI-HUD-UnitFrame-SmallCircle", scale = 39 / 27 },
	[LAYOUT_GOLD_MEDALLION] = { atlas = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-IconRing", scale = 26 / 18 },
}
local CIRCLE_MASK = [[Interface\CharacterFrame\TempPortraitAlphaMask]]
local TAB_OVERLAP = 8
local DECOR_MIRRORED = { "Show", "Hide", "SetShown", "SetAlpha", "SetAlphaFromBoolean" }

local OPPOSITE = { TOP = "BOTTOM", BOTTOM = "TOP", LEFT = "RIGHT", RIGHT = "LEFT" }
local OUTWARD = { TOP = { 0, 1 }, BOTTOM = { 0, -1 }, LEFT = { -1, 0 }, RIGHT = { 1, 0 } }
local ALIGN = { LEFT = 1, RIGHT = -1, [""] = 0 }

local TAB_SIDES = {
	TOPLEFT = { "TOP", "LEFT" }, TOP = { "TOP", "" }, TOPRIGHT = { "TOP", "RIGHT" },
	LEFT = { "LEFT", "" }, CENTER = { "TOP", "" }, RIGHT = { "RIGHT", "" },
	BOTTOMLEFT = { "BOTTOM", "LEFT" }, BOTTOM = { "BOTTOM", "" }, BOTTOMRIGHT = { "BOTTOM", "RIGHT" },
}

local PVP_COLORS = {
	Alliance = PLAYER_FACTION_COLOR_ALLIANCE,
	Horde = PLAYER_FACTION_COLOR_HORDE,
	FFA = NORMAL_FONT_COLOR,
}

local function MirrorDecor(element, method)
	hooksecurefunc(element, method, function(_, ...)
		local decor = element.activeDecor

		if decor then
			decor[method](decor, ...)
		end
	end)
end

local function CreateBox(frame)
	local box = CreateFrame("Frame", nil, frame)
	ns:CreateBorder(box)
	return box
end

local function CreateTab(frame)
	local clip = CreateFrame("Frame", nil, frame)
	clip:SetFrameLevel(frame:GetFrameLevel() + ns.FRAME_LEVEL.BEHIND)
	clip:SetClipsChildren(true)

	local tab = CreateFrame("Frame", nil, clip)
	tab:SetFrameLevel(clip:GetFrameLevel())
	ns:CreateBorder(tab)
	clip.tab = tab

	return clip
end

local function CreateMedallion(frame, layout)
	local medallion = CreateFrame("Frame", nil, frame)
	local disc = medallion:CreateTexture(nil, "BACKGROUND")
	disc:SetAtlas(MEDALLIONS[layout].atlas)
	disc:SetAllPoints()
	medallion.scale = MEDALLIONS[layout].scale

	local mask = medallion:CreateMaskTexture()
	mask:SetTexture(CIRCLE_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
	medallion.mask = mask

	return medallion
end

local DECOR_CREATORS = {
	[LAYOUT_TAB] = CreateTab,
	[LAYOUT_BOX] = CreateBox,
	[LAYOUT_MEDALLION] = CreateMedallion,
	[LAYOUT_GOLD_MEDALLION] = CreateMedallion,
}

local function GetDecor(frame, element, layout)
	local decors = element.decors

	if not decors then
		decors = {}
		element.decors = decors

		for _, method in ipairs(DECOR_MIRRORED) do
			MirrorDecor(element, method)
		end
	end

	if not decors[layout] then
		decors[layout] = DECOR_CREATORS[layout](frame, layout)
		decors[layout]:Hide()
	end

	return decors[layout]
end

local function ApplyDecorColor(element)
	local color = element.decorColor
	local decors = element.decors
	local r, g, b = 1, 1, 1

	if not decors then
		return
	end

	if color then
		r, g, b = color:GetRGB()
	end

	if decors[LAYOUT_TAB] then
		ns:SetBorderColor(decors[LAYOUT_TAB].tab, r, g, b)
	end
end

local function PlaceBox(target, box, element, point, x, y, size)
	box:SetFrameLevel(element:GetParent():GetFrameLevel())
	box:ClearAllPoints()
	ns:SetPoint(box, point, target, point, x, y)
	ns:SetSize(box, size + 2 * ns.BAR_INSET, size + 2 * ns.BAR_INSET)
	ns:SetBorderPanelSize(box, size)
	element:SetParent(box)
	element:ClearAllPoints()
	ns:SetPoint(element, "CENTER", box, "CENTER", 0, 0)
end

local function PlaceMedallion(target, medallion, element, point, x, y, size)
	local diameter = size + 2 * math.ceil(size * (medallion.scale - 1) / 2)

	medallion:SetFrameLevel(element:GetParent():GetFrameLevel() + 1)
	medallion:ClearAllPoints()
	ns:SetPoint(medallion, "CENTER", target, point, x, y)
	ns:SetSize(medallion, diameter, diameter)
	element:SetParent(medallion)
	element:ClearAllPoints()
	ns:SetPoint(element, "CENTER", medallion, "CENTER", 0, 0)

	if element.AddMaskTexture then
		medallion.mask:SetAllPoints(element)
		element:AddMaskTexture(medallion.mask)
		element.decorMask = medallion.mask
	end
end

local function PlaceTab(target, clip, element, point, x, y, size)
	local tab = clip.tab
	local side, align = unpack(TAB_SIDES[point] or TAB_SIDES.TOP)
	local outX, outY = unpack(OUTWARD[side])
	local sink = ns.BORDER_SHADOW
	local pad = ns.BAR_INSET
	local length = size + 2 * pad
	local thickness = sink + pad + size

	clip:ClearAllPoints()
	tab:ClearAllPoints()

	if outX == 0 then
		ns:SetSize(clip, length, thickness)
		ns:SetPoint(clip, OPPOSITE[side] .. align, target, side .. align, ALIGN[align] * ns.BORDER_GAP + x, -outY * sink + y)
		ns:SetPoint(tab, side .. "LEFT", clip, side .. "LEFT", 0, 0)
		ns:SetPoint(tab, side .. "RIGHT", clip, side .. "RIGHT", 0, 0)
		ns:SetHeight(tab, thickness + TAB_OVERLAP)
	else
		ns:SetSize(clip, thickness, length)
		ns:SetPoint(clip, OPPOSITE[side], target, side, -outX * sink + x, y)
		ns:SetPoint(tab, "TOP" .. side, clip, "TOP" .. side, 0, 0)
		ns:SetPoint(tab, "BOTTOM" .. side, clip, "BOTTOM" .. side, 0, 0)
		ns:SetWidth(tab, thickness + TAB_OVERLAP)
	end

	ns:SetBorderPanelSize(tab, size)
	element:SetParent(tab)
	element:ClearAllPoints()
	ns:SetPoint(element, side, clip, side, -outX * pad, -outY * pad)
end

local DECOR_PLACERS = {
	[LAYOUT_TAB] = PlaceTab,
	[LAYOUT_BOX] = PlaceBox,
	[LAYOUT_MEDALLION] = PlaceMedallion,
	[LAYOUT_GOLD_MEDALLION] = PlaceMedallion,
}

local function PlaceDecor(frame, target, info, unit)
	local element = frame.elements[info.key]
	local layout = ns:GetElementLayout(unit, info.key)
	local decor, x, y

	for _, other in next, element.decors or EMPTY do
		other:Hide()
	end

	if element.decorMask then
		element:RemoveMaskTexture(element.decorMask)
		element.decorMask = nil
	end

	if layout ~= LAYOUT_ICON then
		decor = GetDecor(frame, element, layout)
		element.decorColor = element.decorColor or info.tabColor
		x, y = ns:GetElementOffset(unit, info.key)
		DECOR_PLACERS[layout](target, decor, element, ns:GetElementAnchor(unit, info.key), x, y, ns:GetElementSize(unit, info.key))
		ApplyDecorColor(element)
		decor:SetShown(element:IsShown())
	end

	element.activeDecor = decor

	if decor and frame.__unit and frame:IsElementEnabled(info.element) then
		element:ForceUpdate()
	end
end

local function PvPPostUpdate(element, unit, status)
	local size = ns:GetElementSize(element.__owner.unitKey, "pvp")
	local ffa, faction

	if not status then
		ffa = UnitIsPVPFreeForAll(unit)
		faction = UnitFactionGroup(unit)

		if not issecretvalue(ffa) and ffa then
			status = "FFA"
		elseif not issecretvalue(faction) then
			status = faction
		end
	end

	local atlas = ns:GetPvPIcon(status)

	if atlas then
		ns:SetIcon(element, atlas)
		element.decorColor = PVP_COLORS[status]
		ApplyDecorColor(element)
	end

	ns:SetSize(element, size, size)

	local isPvP = status == "FFA" or UnitIsPVP(unit)

	if issecretvalue(isPvP) then
		element:SetShown(atlas ~= nil)
		element:SetAlphaFromBoolean(isPvP, 1, 0)
	else
		element:SetAlpha(1)
		element:SetShown(atlas ~= nil and isPvP)
	end
end

local PVP_PREVIEW_ORDER = { "Alliance", "Horde", "FFA" }

local function GetPvPPreviewVariants()
	local variants = {}
	local atlas

	for _, status in ipairs(PVP_PREVIEW_ORDER) do
		atlas = ns:GetPvPIcon(status)

		if atlas then
			variants[#variants + 1] = atlas
		end
	end

	return variants
end

local RAIDROLE_ATLASES = { "RaidFrame-Icon-MainTank", "RaidFrame-Icon-MainAssist" }

local function GetRaidRolePreviewVariants()
	return RAIDROLE_ATLASES
end

local LFG_ROLE_STRINGS = {
	[Enum.LFGRole.Tank] = "TANK",
	[Enum.LFGRole.Healer] = "HEALER",
	[Enum.LFGRole.Damage] = "DAMAGER",
}

local ROLE_ICON_STYLES = {
	{ value = "raid", label = "Raid frame",
		TANK = "UI-LFG-RoleIcon-Tank-Micro-Raid", HEALER = "UI-LFG-RoleIcon-Healer-Micro-Raid",
		DAMAGER = "UI-LFG-RoleIcon-DPS-Micro-Raid" },
	{ value = "group", label = "Group finder",
		TANK = "UI-LFG-RoleIcon-Tank-Micro", HEALER = "UI-LFG-RoleIcon-Healer-Micro",
		DAMAGER = "UI-LFG-RoleIcon-DPS-Micro" },
	{ value = "compact", label = "Compact raid frame",
		TANK = "GM-icon-role-tank", HEALER = "GM-icon-role-healer", DAMAGER = "GM-icon-role-dps" },
	{ value = "journal", label = "Encounter journal",
		TANK = "icons_16x16_tank", HEALER = "icons_16x16_heal", DAMAGER = "icons_16x16_damage" },
	{ value = "premade", label = "Premade groups",
		TANK = "groupfinder-icon-role-micro-tank", HEALER = "groupfinder-icon-role-micro-heal",
		DAMAGER = "groupfinder-icon-role-micro-dps" },
}

local ROLE_STYLE_DEFAULT = "journal"

function ns:GetRoleIconStyles()
	return ROLE_ICON_STYLES
end

function ns:GetRoleIconStyle()
	return ns.db.roleIcon or ROLE_STYLE_DEFAULT
end

function ns:SetRoleIconStyle(value)
	ns.db.roleIcon = value
	ns:UpdateElements()
	ns:UpdateTags()
end

local roleAtlasExists = {}

function ns:GetRoleIcon(roleString)
	if not roleString then
		return nil
	end

	local style = ns:FindOption(ROLE_ICON_STYLES, ns:GetRoleIconStyle())
	local atlas = style and style[roleString]

	if not atlas then
		return nil
	end

	if roleAtlasExists[atlas] == nil then
		roleAtlasExists[atlas] = ICON_FILES[atlas] ~= nil or C_Texture.GetAtlasInfo(atlas) ~= nil
	end

	return roleAtlasExists[atlas] and atlas or nil
end

local function HideOutsideGroup(element)
	if not IsInGroup() then
		element:Hide()
	end
end

local function RoleIndicatorPostUpdate(element, role)
	HideOutsideGroup(element)

	local atlas = ns:GetRoleIcon(LFG_ROLE_STRINGS[role])

	if atlas then
		ns:SetIcon(element, atlas)
	end
end

local ROLE_PREVIEW_ORDER = { "TANK", "HEALER", "DAMAGER" }

local function GetRolePreviewVariants()
	local variants = {}
	local atlas

	for _, role in ipairs(ROLE_PREVIEW_ORDER) do
		atlas = ns:GetRoleIcon(role)

		if atlas then
			variants[#variants + 1] = atlas
		end
	end

	return variants
end

local QUEST_ICON_STYLES = {
	{ value = "AutoQuest-Badge-Campaign", label = "Campaign badge" },
	{ value = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Quest", label = "Unit frame quest icon" },
	{ value = "QuestNormal", label = "Quest available (!)" },
}

local QUEST_ATLAS = QUEST_ICON_STYLES[1].value

function ns:GetQuestIconStyles()
	return QUEST_ICON_STYLES
end

function ns:GetQuestIconStyle()
	return ns.db.questIcon or QUEST_ATLAS
end

function ns:SetQuestIconStyle(atlas)
	ns.db.questIcon = atlas
	ns:UpdateElements()
end

function ns:ApplyQuestIcon(element)
	ns:SetIcon(element, ns:GetQuestIconStyle())
end

local function QuestPostUpdate(element)
	ns:ApplyQuestIcon(element)
end

local INDICATORS = {
	{ key = "leader", element = "LeaderIndicator",
		atlas = "UI-HUD-UnitFrame-Player-Group-LeaderIcon", PostUpdate = HideOutsideGroup, groupOnly = true,
		tabColor = CreateColor(1, 0.82, 0) },
	{ key = "assistant", element = "AssistantIndicator",
		texture = [[Interface\GroupFrame\UI-Group-AssistantIcon]], PostUpdate = HideOutsideGroup, groupOnly = true,
		tabColor = CreateColor(0.75, 0.75, 0.75) },
	{ key = "raidrole", element = "RaidRoleIndicator",
		PostUpdate = HideOutsideGroup, PreviewVariants = GetRaidRolePreviewVariants, groupOnly = true },
	{ key = "raidtarget", element = "RaidTargetIndicator",
		marker = 1 },
	{ key = "combat", element = "CombatIndicator",
		atlas = "UI-HUD-UnitFrame-Player-CombatIcon", tabColor = CreateColor(1, 0.23, 0.19) },
	{ key = "phase", element = "PhaseIndicator",
		atlas = "RaidFrame-Icon-Phasing", tabColor = CreateColor(0.73, 0.55, 1) },
	{ key = "grouprole", element = "GroupRoleIndicator",
		PostUpdate = RoleIndicatorPostUpdate, PreviewVariants = GetRolePreviewVariants, groupOnly = true },
	{ key = "quest", element = "QuestIndicator",
		PostUpdate = QuestPostUpdate, tabColor = CreateColor(1, 0.82, 0) },
	{ key = "pvp", element = "PvPIndicator",
		PostUpdate = PvPPostUpdate, PreviewVariants = GetPvPPreviewVariants, tabColor = PVP_COLORS.Alliance },
	{ key = "pvpclass", element = "PvPClassificationIndicator",
		atlas = "nameplates-icon-flag-alliance" },
	{ key = "readycheck", element = "ReadyCheckIndicator",
		atlas = "UI-LFG-ReadyMark-Raid", gateUnit = "party" },
	{ key = "resurrect", element = "ResurrectIndicator",
		atlas = "RaidFrame-Icon-Rez", tabColor = CreateColor(0.3, 0.85, 0.4) },
	{ key = "summon", element = "SummonIndicator",
		atlas = "RaidFrame-Icon-SummonPending", tabColor = CreateColor(0.6, 0.4, 1) },
}

ns.INDICATORS = INDICATORS

local INDICATOR_INFO = {}

for _, info in ipairs(INDICATORS) do
	INDICATOR_INFO[info.key] = info
	ns.PREVIEWABLE[info.key] = true
end

local RESTING_SIZE = ns.RESTING_SIZE
local RESTING_TEXTURE_RATIO = 1.5
local RESTING_ATLAS = "UI-HUD-UnitFrame-Player-Rest-Flipbook"
local RESTING_DURATION = 1.5
local RESTING_ROWS = 7
local RESTING_COLUMNS = 6
local RESTING_FRAMES = 42
local RESTING_ICON_FRAME = 33

function ns:SetIndicatorIcon(texture, key, slot)
	local info = INDICATOR_INFO[key]
	local variants = info and info.PreviewVariants and info.PreviewVariants()
	local left, top, _, bottom, right

	if not info then
		texture:SetAtlas(RESTING_ATLAS)
		left, top, _, bottom, right = texture:GetTexCoord()
		right, bottom = (right - left) / RESTING_COLUMNS, (bottom - top) / RESTING_ROWS
		left = left + (RESTING_ICON_FRAME % RESTING_COLUMNS) * right
		top = top + math.floor(RESTING_ICON_FRAME / RESTING_COLUMNS) * bottom
		texture:SetTexCoord(left, left + right, top, top + bottom)
	elseif variants and variants[1] then
		ns:SetIcon(texture, variants[((slot or 1) - 1) % #variants + 1])
	elseif info.marker then
		SetRaidTargetIconTexture(texture, info.marker)
	elseif key == "quest" then
		ns:ApplyQuestIcon(texture)
	elseif info.atlas then
		texture:SetAtlas(info.atlas, false, nil, true)
	elseif info.texture then
		texture:SetTexture(info.texture)
		texture:SetTexCoord(0, 1, 0, 1)
	end
end

function ns:HasElementLayout(element)
	return INDICATOR_INFO[element] ~= nil
end

function ns:GetElementLayouts()
	return LAYOUTS
end

function ns:GetElementLayout(unit, element)
	local stored = ns:ReadElement(unit, "layouts", element)

	if ns:FindOption(LAYOUTS, stored) then
		return stored
	end

	return ns.Defaults.elements[element].layout or LAYOUT_ICON
end

function ns:SetElementLayout(unit, element, layout)
	ns:StoreGeometry(unit, "layouts", element, layout)
end

local GROUP_TAG = "[group]"
local GROUP_PREVIEW = "3"

function ns:CreateGroupTab(frame)
	local clip = CreateTab(frame)
	local text = clip.tab:CreateFontString(nil, "OVERLAY")

	clip:Hide()
	hooksecurefunc(text, "SetText", function(_, value)
		clip:SetShown(value ~= nil and value ~= "")
	end)

	clip.text = text
	frame.groupTab = clip
end

function ns:ApplyGroupTab(frame)
	local clip = frame.groupTab
	local unit = frame.unitKey
	local preview = ns:ShouldPreview(unit, "group")
	local tagged = not preview and ns:IsElementShown(unit, "group")

	if tagged ~= clip.tagged then
		if tagged then
			frame:Tag(clip.text, GROUP_TAG)
		else
			frame:Untag(clip.text)
		end

		clip.tagged = tagged
	end

	if tagged then
		if frame.__unit then
			clip.text:UpdateTag()
		end
	else
		clip.text:SetText(preview and GROUP_PREVIEW or nil)
	end
end

local function PlaceGroupTab(frame, unit)
	local clip = frame.groupTab
	local name = frame.elements.name
	local size = ns:GetElementSize(unit, "group")
	local font, _, flags = name:GetFont()
	local x, y = ns:GetElementOffset(unit, "group")

	clip.text:SetFont(font, size, flags)
	clip.text:SetShadowOffset(name:GetShadowOffset())
	PlaceTab(ns:GetAttachTarget(frame, unit, "group", frame), clip, clip.text, ns:GetElementAnchor(unit, "group"), x, y, size)
end

local function RestingPostUpdate(element, isResting)
	if isResting then
		element.Anim:Play()
	else
		element.Anim:Stop()
	end
end

function ns:CreateRestingIndicator(frame)
	local indicator = CreateFrame("Frame", nil, frame.borderOverlay)
	ns:SetSize(indicator, RESTING_SIZE, RESTING_SIZE)
	indicator:Hide()

	local texture = indicator:CreateTexture(nil, "OVERLAY")
	texture:SetAtlas(RESTING_ATLAS)
	texture:SetPoint("CENTER", indicator, "CENTER", 0, 0)
	indicator.Texture = texture

	local group = indicator:CreateAnimationGroup()
	group:SetLooping("REPEAT")

	local flipBook = group:CreateAnimation("FlipBook")
	flipBook:SetTarget(texture)
	flipBook:SetSmoothing("NONE")
	flipBook:SetOrder(1)
	flipBook:SetDuration(RESTING_DURATION)
	flipBook:SetFlipBookRows(RESTING_ROWS)
	flipBook:SetFlipBookColumns(RESTING_COLUMNS)
	flipBook:SetFlipBookFrames(RESTING_FRAMES)
	flipBook:SetFlipBookFrameWidth(0)
	flipBook:SetFlipBookFrameHeight(0)

	indicator.Anim = group
	indicator.PostUpdate = RestingPostUpdate

	return indicator
end

function ns:CreateIndicators(frame)
	local indicator

	for _, info in ipairs(INDICATORS) do
		indicator = frame.borderOverlay:CreateTexture(nil, "OVERLAY", nil, INDICATOR_SUBLEVEL)
		ns:SetSize(indicator, INDICATOR_SIZE, INDICATOR_SIZE)
		indicator:Hide()

		indicator.PostUpdate = info.PostUpdate

		frame[info.element] = indicator
		frame.elements[info.key] = indicator
	end
end

function ns:SetOUFElement(frame, element, shown, gateUnit)
	if shown then
		if not frame:IsElementEnabled(element) then
			frame[element]:Hide()
			frame:EnableElement(element, gateUnit)

			if frame:IsElementEnabled(element) then
				frame[element]:ForceUpdate()
			end
		end
	else
		frame:DisableElement(element)
		frame[element]:Hide()
	end
end

local PHASE_EVENTS = { "UNIT_FLAGS", "UNIT_CTR_OPTIONS", "UNIT_CONNECTION" }

local function UpdatePhase(frame)
	frame.PhaseIndicator:ForceUpdate()
end

local function ApplyPhaseEvents(frame)
	local enabled = frame:IsElementEnabled("PhaseIndicator")

	for _, event in ipairs(PHASE_EVENTS) do
		if enabled then
			frame:RegisterEvent(event, UpdatePhase)
		else
			frame:UnregisterEvent(event, UpdatePhase)
		end
	end
end

function ns:UpdateGroupIndicators(frame)
	for _, info in ipairs(INDICATORS) do
		if info.groupOnly and frame:IsElementEnabled(info.element) then
			frame[info.element]:ForceUpdate()
		end
	end
end

function ns:GetLevelHolder(frame, level)
	frame.levelHolders = frame.levelHolders or {}

	local holder = frame.levelHolders[level]

	if not holder then
		holder = CreateFrame("Frame", nil, frame)
		holder:SetAllPoints()
		holder:SetFrameLevel(frame:GetFrameLevel() + ns.FRAME_LEVEL.BASE + level)
		frame.levelHolders[level] = holder
	end

	return holder
end

local function ApplyLevel(frame, region, unit, element)
	local holder = ns:GetLevelHolder(frame, ns:GetElementLevel(unit, element))

	if region:GetParent() ~= holder then
		region:SetParent(holder)
	end
end

local function PlaceIcon(frame, region, unit, element)
	local source = ns:GetPriorityGroupOf(unit, element) or element
	local point = ns:GetElementAnchor(unit, source)
	local x, y = ns:GetElementOffset(unit, source)
	local size = ns:GetElementSize(unit, source)

	ApplyLevel(frame, region, unit, element)
	region:ClearAllPoints()
	ns:SetPoint(region, point, ns:GetAttachTarget(frame, unit, source, frame), point, x, y)
	ns:SetSize(region, size, size)

	return size
end

function ns:ApplyIndicators(frame)
	local unit = frame.unitKey
	local elements = frame.elements

	for _, info in ipairs(INDICATORS) do
		if ns:ShouldPreview(unit, info.key) and ns:HasElement(unit, info.key) then
			ns:ShowIndicatorPreview(frame, info)
		else
			ns:ClearIndicatorPreview(elements[info.key])
			ns:SetOUFElement(frame, info.element, ns:HasElement(unit, info.key) and ns:IsElementShown(unit, info.key), info.gateUnit)
		end
	end

	ApplyPhaseEvents(frame)

	if elements.quest and frame:IsElementEnabled("QuestIndicator") then
		elements.quest:ForceUpdate()
	end

	if elements.pvp and frame:IsElementEnabled("PvPIndicator") then
		elements.pvp:ForceUpdate()
	end

	if elements.grouprole and frame:IsElementEnabled("GroupRoleIndicator") then
		elements.grouprole:ForceUpdate()
	end
end

function ns:PlaceIndicators(frame)
	local unit = frame.unitKey
	local elements = frame.elements

	if elements.resting then
		local size = PlaceIcon(frame, elements.resting, unit, "resting")
		ns:SetSize(elements.resting.Texture, size * RESTING_TEXTURE_RATIO, size * RESTING_TEXTURE_RATIO)
	end

	for _, info in ipairs(INDICATORS) do
		PlaceIcon(frame, elements[info.key], unit, info.key)
		PlaceDecor(frame, ns:GetAttachTarget(frame, unit, info.key, frame), info, unit)
	end

	PlaceGroupTab(frame, unit)
end
