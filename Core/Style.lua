local _, ns = ...
local oUF = ns.oUF

local LSM = LibStub("LibSharedMedia-3.0")

local issecretvalue = issecretvalue

local FONT_SIZE_MIN = 8
local FONT_SIZE_MAX = 20

local PREVIEW_UNIT = "player"

local HEALTH_BAR_KEY = "healthbar"
local POWER_BAR_KEY = "powerbar"
local POWER_COST_KEY = "powerbarCost"

local DARK_BACKGROUND = 0.3

local OVER_INDICATOR_WIDTH = 6
local OVER_INDICATOR_ALPHA = 0.8
local SHIELD_GLOW_WIDTH = 16
local SHIELD_GLOW = "RaidFrame-Shield-Overshield"
local MAX_HEALTH_LOSS = 0.95

local SMOOTHING = Enum.StatusBarInterpolation.ExponentialEaseOut
local SMOOTHED_BARS = { "Health", "Power", "AdditionalPower", "Stagger" }

local styled = setmetatable({}, { __mode = "k" })

ns.TEXT_PADDING = 4

local FONT_OUTLINES = {
	{ value = "", label = "None" },
	{ value = "OUTLINE", label = "Outline" },
	{ value = "THICKOUTLINE", label = "Thick outline" },
}

function ns:GetTexture()
	return LSM:Fetch("statusbar", ns.db.texture or ns.Defaults.texture)
end

function ns:GetFontSizeRange()
	return FONT_SIZE_MIN, FONT_SIZE_MAX
end

function ns:GetFontOutlines()
	return FONT_OUTLINES
end

local BAR_COLOR_MODES = {
	{ value = "class", label = "Class color" },
	{ value = "blizzard", label = "Blizzard (default)" },
	{ value = "custom", label = "Custom color" },
}

function ns:GetBarColorModes()
	return BAR_COLOR_MODES
end

function ns:FollowBarColor(bar)
	if bar.darkBackground and bar.backgroundPanel then
		local r, g, b = (bar.colorSource or bar):GetStatusBarColor()
		bar.backgroundPanel:SetVertexColor(r, g, b)
	end
end

local function PaintBackground(frame, bar)
	local panel = bar.backgroundPanel
	local key = bar.backgroundKey
	local unit = frame.unitKey
	local mode = ns:GetElementBackgroundMode(unit, key)
	local alpha = ns:GetElementBackgroundAlpha(unit, key)
	local r, g, b = 0, 0, 0

	bar.darkBackground = mode == "dark"

	if bar.darkBackground then
		panel:SetColorTexture(DARK_BACKGROUND, DARK_BACKGROUND, DARK_BACKGROUND, alpha)
		ns:FollowBarColor(bar)
		return
	elseif mode == "custom" then
		r, g, b = ns:GetElementBackgroundColor(unit, key)
	end

	panel:SetColorTexture(r, g, b, alpha)
	panel:SetVertexColor(1, 1, 1)
end

local function ApplyBackgrounds(frame)
	local panels = frame.borderPanels

	for index = 1, frame.borderPanelCount do
		ns:PaintDefaultBackground(panels[index])
	end

	for _, bar in ipairs(frame.backgroundBars) do
		if bar.backgroundPanel then
			PaintBackground(frame, bar)
		end
	end
end

local function BarPostUpdateColor(element, _, color)
	local unit = element.__owner.unitKey

	if not color and ns:GetElementColorMode(unit, element.colorKey) == "custom" then
		element:SetStatusBarColor(ns:GetElementColor(unit, element.colorKey))
	end

	ns:FollowBarColor(element)
end

function ns:ApplyHealthWidth(frame, boxWidth)
	boxWidth = boxWidth or frame.healthBox:GetWidth()

	if not boxWidth or boxWidth <= 0 then
		return
	end

	ns:SetWidth(frame.Health, boxWidth * (1 - (frame.healthLossPerc or 0)))
end

local function HealthPostUpdate(element, unit, _, max, lossPerc)
	local frame = element.__owner
	local overflow = frame.predictionRegions.shieldOverflow
	local _, clamped

	if element.DamageAbsorb then
		_, clamped = element.values:GetDamageAbsorbs()
		overflow:SetMinMaxValues(0, max)
		overflow:SetValue(UnitGetTotalAbsorbs(unit) or 0)
		overflow:SetAlphaFromBoolean(clamped, 1, 0)
		element.DamageAbsorb:SetAlphaFromBoolean(clamped, 0, 1)
	end

	lossPerc = math.max(0, math.min(lossPerc or 0, MAX_HEALTH_LOSS))

	if frame.healthLossPerc == lossPerc then
		return
	end

	frame.healthLossPerc = lossPerc
	ns:ApplyHealthWidth(frame)
end

local function ApplyBarColorFlags(bar, mode)
	bar.colorClass = mode == "class"
	bar.colorReaction = mode == "class"
	bar.colorHealth = mode == "blizzard"
	bar.colorPower = mode == "blizzard"
end

local function ApplyCostPrediction(frame)
	local power = frame.Power
	local bar = frame.costPrediction
	local unit = frame.unitKey
	local shown = ns:IsElementShown(unit, POWER_COST_KEY)

	bar:SetStatusBarColor(ns:GetElementColor(unit, POWER_COST_KEY))
	bar:SetAlpha(ns:GetElementAlpha(unit, POWER_COST_KEY))

	if (power.CostPrediction ~= nil) == shown then
		return
	end

	local enabled = frame:IsElementEnabled("Power")

	if enabled then
		frame:DisableElement("Power")
	end

	power.CostPrediction = shown and bar or nil
	bar:Hide()

	if enabled then
		frame:EnableElement("Power")
		power:SetShown(not not frame.powerShown)
	end
end

local function ApplyBarColors(frame)
	local unit = frame.unitKey

	ApplyBarColorFlags(frame.Health, ns:GetElementColorMode(unit, HEALTH_BAR_KEY))
	ApplyBarColorFlags(frame.Power, ns:GetElementColorMode(unit, POWER_BAR_KEY))
	ApplyCostPrediction(frame)
	frame.Health:ForceUpdate()
	frame.Power:ForceUpdate()
end

local function RedrawText(text)
	if text:IsShown() then
		local value = text:GetText()
		text:Hide()
		text:SetText("")
		text:SetText(value)
		text:Show()
	end
end

local fontObjects = {}
local fontObjectCount = 0

local function GetFontObject(font, size, outline)
	local key = font..size..outline
	if not fontObjects[key] then
		fontObjectCount = fontObjectCount + 1
		fontObjects[key] = CreateFont("oUF_ManiaFont"..fontObjectCount)
		fontObjects[key]:SetFontObject(Tooltip_Med)
		fontObjects[key]:SetFont(font, size, outline)
	end

	return fontObjects[key]
end

function ns:ApplyFont(text, unit, scale)
	local key = text.fontKey
	local font = LSM:Fetch("font", ns:GetTextFont(unit, key))
	local size = math.max(Round(ns:GetTextFontSize(unit, key) * (scale or 1)), 1)
	local outline = ns:GetTextOutline(unit, key)
	local smooth = ns:IsTextSmooth(unit, key)
	if smooth then
		outline = outline == "" and "SLUG" or outline..", SLUG"
	end
	local shadow = ns:HasTextShadow(unit, key) and 1 or 0

	text:SetFontObject(GetFontObject(font or GameFontNormal:GetFont(), size, outline))

	text:SetShadowColor(0, 0, 0, 1)
	text:SetShadowOffset(shadow, -shadow)

	return smooth
end

local function ApplyTextFont(text, unit)
	local smooth = ns:ApplyFont(text, unit)

	RedrawText(text)

	if smooth then
		RunNextFrame(function()
			RedrawText(text)
		end)
	end
end

function ns:CreateText(parent, justify, unit, key)
	local text = parent:CreateFontString(nil, "OVERLAY")
	text.fontKey = key
	ApplyTextFont(text, unit)
	text:SetJustifyH(justify)
	text:SetWordWrap(false)
	return text
end

function ns:CreateBar(parent)
	local bar = CreateFrame("StatusBar", nil, parent)
	bar:SetStatusBarTexture(ns:GetTexture())
	return bar
end

local function CreatePredictionBar(health, level)
	local bar = ns:CreateBar(health)
	bar:SetFrameLevel(health:GetParent():GetFrameLevel() + level)
	bar:SetPoint("TOP", health, "TOP", 0, 0)
	bar:SetPoint("BOTTOM", health, "BOTTOM", 0, 0)
	return bar
end

local function CreateOverIndicator(parent, health, side)
	local texture = parent:CreateTexture(nil, "OVERLAY")
	texture:SetPoint("TOP", health, "TOP", 0, 0)
	texture:SetPoint("BOTTOM", health, "BOTTOM", 0, 0)
	texture:SetPoint(side, health, side, 0, 0)
	texture:SetWidth(OVER_INDICATOR_WIDTH)
	texture:SetAlpha(0)
	return texture
end

local function ApplyPredictionBar(bar, unit, element, shown)
	local r, g, b = ns:GetElementColor(unit, element)

	bar:SetStatusBarColor(r, g, b)
	bar:SetAlpha(ns:GetElementAlpha(unit, element))

	if not shown then
		bar:SetValue(0)
	end
end

function ns:ApplyPredictionVisuals(frame)
	local health = frame.Health
	local regions = frame.predictionRegions
	local unit = frame.unitKey
	local r, g, b

	local player = ns:IsElementShown(unit, "healingPlayer")
	local other = ns:IsElementShown(unit, "healingOther")
	local damage = ns:IsElementShown(unit, "damageAbsorb")
	local heal = ns:IsElementShown(unit, "healAbsorb")

	ApplyPredictionBar(regions.healingPlayer, unit, "healingPlayer", player)
	ApplyPredictionBar(regions.healingOther, unit, "healingOther", other)
	ApplyPredictionBar(regions.healAbsorb, unit, "healAbsorb", heal)
	ApplyPredictionBar(frame.healthBox, unit, "tempLoss", ns:IsElementShown(unit, "tempLoss"))

	r, g, b = ns:GetElementColor(unit, "healingOther")
	regions.overHeal:SetColorTexture(r, g, b, OVER_INDICATOR_ALPHA)

	r, g, b = ns:GetElementColor(unit, "damageAbsorb")
	regions.overDamageAbsorb:SetVertexColor(r, g, b)
	regions.damageAbsorb:SetStatusBarColor(r, g, b, ns:GetElementAlpha(unit, "damageAbsorb"))
	regions.shieldOverflow:SetStatusBarColor(r, g, b, ns:GetElementAlpha(unit, "damageAbsorb"))

	r, g, b = ns:GetElementColor(unit, "healAbsorb")
	regions.overHealAbsorb:SetColorTexture(r, g, b, OVER_INDICATOR_ALPHA)

	health:Show()
	frame.healthBox:Show()
	regions.healingPlayer:SetShown(player)
	regions.healingOther:SetShown(other)
	regions.damageAbsorb:SetShown(damage)
	regions.shieldOverflow:SetShown(damage)
	regions.healAbsorb:SetShown(heal)
	regions.overHeal:SetShown(player or other)
	regions.overDamageAbsorb:SetShown(damage)
	regions.overHealAbsorb:SetShown(heal)
end

local function ApplyPrediction(frame)
	local health = frame.Health
	local regions = frame.predictionRegions
	local unit = frame.unitKey

	local player = ns:IsElementShown(unit, "healingPlayer")
	local other = ns:IsElementShown(unit, "healingOther")
	local damage = ns:IsElementShown(unit, "damageAbsorb")
	local heal = ns:IsElementShown(unit, "healAbsorb")
	local loss = ns:IsElementShown(unit, "tempLoss")

	health.HealingPlayer = player and regions.healingPlayer or nil
	health.HealingOther = other and regions.healingOther or nil
	health.OverHealIndicator = (player or other) and regions.overHeal or nil
	health.DamageAbsorb = damage and regions.damageAbsorb or nil
	health.OverDamageAbsorbIndicator = damage and regions.overDamageAbsorb or nil
	health.HealAbsorb = heal and regions.healAbsorb or nil
	health.OverHealAbsorbIndicator = heal and regions.overHealAbsorb or nil
	health.TempLoss = loss and frame.healthBox or nil

	local state = (player and 1 or 0) + (other and 2 or 0) + (damage and 4 or 0)
		+ (heal and 8 or 0) + (loss and 16 or 0)
	local changed = frame.predictionState ~= state
	local previewed = frame.elementsReady
		and ns:ShouldPreview(unit, ns.PREDICTION_SECTION)

	frame.predictionState = state

	if changed and frame.elementsReady and not previewed then
		frame:DisableElement("Health")
		frame:EnableElement("Health")
		health:ForceUpdate()
	end

	if previewed then
		ns:ShowPredictionPreview(frame)
	else
		ns:ApplyPredictionVisuals(frame)
	end
end

function ns:ApplyElementColors()
	for frame in next, styled do
		ApplyPrediction(frame)
		ApplyBarColors(frame)
		ns:ApplyResourceColors(frame)
		ns:ApplyThreatColor(frame)
		ns:ApplyCastPreviewColor(frame)

		if frame.SwingTimer then
			ns:ApplySwingTimerColors(frame)
		end

		ApplyBackgrounds(frame)
	end
end

local function OnEnter(frame)
	if GameTooltip:IsForbidden() or not frame.__unit then
		return
	end

	GameTooltip_SetDefaultAnchor(GameTooltip, frame)

	GameTooltip:SetUnit(frame.__unit)
end

local function OnLeave(frame)
	if GameTooltip:IsForbidden() then
		return
	end

	GameTooltip:FadeOut()
end

local function IsHealer(unit)
	if not unit or issecretvalue(unit) then
		return
	end

	local role = UnitGroupRolesAssigned(unit)

	if issecretvalue(role) then
		return
	end

	if role == "NONE" and UnitIsUnit(unit, "player") then
		local spec = C_SpecializationInfo.GetSpecialization()

		role = spec and GetSpecializationRole(spec) or role
	end

	return role == "HEALER"
end

local function IsFriendlyNPC(unit)
	if not unit or issecretvalue(unit) then
		return false
	end

	return not UnitIsPlayer(unit) and UnitIsFriend("player", unit)
end

local function PowerPostUpdate(element, unit, _, _, max)
	local key = element.__owner.unitKey
	local shown

	if not ns:IsUnitPowerShown(key) then
		shown = false
	elseif ns:IsHealerPowerOnly(key) and IsHealer(unit) == false then
		shown = false
	elseif ns:IsHidingFriendlyNPCPower(key) and IsFriendlyNPC(unit) then
		shown = false
	elseif issecretvalue(max) then
		shown = true
	else
		shown = (max or 0) > 0
	end

	ns:SetPowerShown(element.__owner, shown)
end

local function ResourceSlot(frame, key)
	if not ns:IsResourceSlotFilled(frame, key) then
		return nil
	end

	return ns:GetResourceSlotRegion(frame, key), ns:GetElementSize(frame.unitKey, key)
end

local STACK = {
	{ key = ns.POWER_SLOT, Slot = ResourceSlot, Place = ns.PlaceResourceSlot },
	{ key = ns.CLASS_SLOT, Slot = ResourceSlot, Place = ns.PlaceResourceSlot },
	{ key = "castbar", Slot = ns.CastbarSlot, Place = ns.PlaceCastbar },
	{ key = "swingtimer", Slot = ns.SwingTimerSlot, Place = ns.PlaceSwingTimer },
}

local stackRegions = {}
local stackHeights = {}
local stackAnchors = {}
local stackPanelHeights = {}

local function ChainInside(frame, count)
	local healthBox = frame.healthBox
	local previous, region

	for index = count, 1, -1 do
		region = stackRegions[index]
		ns:SetHeight(region, stackHeights[index])

		if previous then
			ns:SetPoint(region, "BOTTOMLEFT", previous, "TOPLEFT", 0, 0)
			ns:SetPoint(region, "BOTTOMRIGHT", previous, "TOPRIGHT", 0, 0)
		else
			ns:SetPoint(region, "BOTTOMLEFT", frame, "BOTTOMLEFT", ns.BAR_INSET, ns.BAR_INSET)
			ns:SetPoint(region, "BOTTOMRIGHT", frame, "BOTTOMRIGHT", -ns.BAR_INSET, ns.BAR_INSET)
		end

		previous = region
	end

	ns:SetPoint(healthBox, "TOPLEFT", frame, "TOPLEFT", ns.BAR_INSET, -ns.BAR_INSET)
	ns:SetPoint(healthBox, "TOPRIGHT", frame, "TOPRIGHT", -ns.BAR_INSET, -ns.BAR_INSET)

	if previous then
		ns:SetPoint(healthBox, "BOTTOMLEFT", previous, "TOPLEFT", 0, 0)
		ns:SetPoint(healthBox, "BOTTOMRIGHT", previous, "TOPRIGHT", 0, 0)
	else
		ns:SetPoint(healthBox, "BOTTOMLEFT", frame, "BOTTOMLEFT", ns.BAR_INSET, ns.BAR_INSET)
		ns:SetPoint(healthBox, "BOTTOMRIGHT", frame, "BOTTOMRIGHT", -ns.BAR_INSET, ns.BAR_INSET)
	end

	stackAnchors[1] = healthBox

	for index = 2, count do
		stackAnchors[index] = stackRegions[index - 1]
	end

	local _, healthHeight = ns:GetUnitSizes(frame.unitKey)
	stackPanelHeights[1] = healthHeight - 2 * ns.BAR_INSET - (frame.powerShown and stackHeights[1] or 0)

	for index = 1, count do
		stackPanelHeights[index + 1] = stackHeights[index]
	end

	ns:SetBorderDividers(frame, stackAnchors, count, stackPanelHeights)
	frame.Health.backgroundPanel = frame.borderPanels[1]

	for index = 1, count do
		region = stackRegions[index]

		if region.backgroundKey then
			region.backgroundPanel = frame.borderPanels[index + 1]
		end
	end
end

local function ApplyBarStack(frame)
	local unit = frame.unitKey
	local count = 0
	local stackY = 0
	local region, height, placement

	frame.Power:SetShown(not not frame.powerShown)
	frame.Power.backgroundPanel = nil

	if frame.powerShown then
		count = count + 1
		stackRegions[count] = frame.Power
		stackHeights[count] = ns:GetElementSize(unit, POWER_BAR_KEY)
	end

	for _, entry in ipairs(STACK) do
		region, height = entry.Slot(frame, entry.key)
		placement = region and ns:GetElementPlacement(unit, entry.key) or nil

		if placement == ns.PLACEMENT_INSIDE then
			count = count + 1
			stackRegions[count] = region
			stackHeights[count] = height
		elseif placement == ns.PLACEMENT_OUTSIDE then
			stackY = stackY - ns.BORDER_GAP
		end

		entry.Place(frame, entry.key, placement, stackY)

		if placement == ns.PLACEMENT_OUTSIDE then
			stackY = stackY - height - 2 * ns.BAR_INSET
		end
	end

	ChainInside(frame, count)
	ns:LayoutResourceBars(frame)
	ApplyBackgrounds(frame)
end

function ns:SetPowerShown(frame, shown)
	if frame.powerShown == shown then
		return
	end

	frame.powerShown = shown
	ApplyBarStack(frame)
end

local function IsInsideReserved(unit, key)
	if not ns:HasElement(unit, key) then
		return false
	elseif ns:GetElementPlacement(unit, key) ~= ns.PLACEMENT_INSIDE then
		return false
	end

	return ns:IsElementShown(unit, key) or ns:ShouldPreview(unit, key)
end

local function InsideHeight(frame)
	local unit = frame.unitKey
	local total = 0

	for _, entry in ipairs(STACK) do
		if IsInsideReserved(unit, entry.key) then
			total = total + ns:GetElementSize(unit, entry.key)
		end
	end

	return total
end

local function PlacePortrait(frame, frameHeight)
	local unit = frame.unitKey
	local holder = frame.portraitHolder
	local x, y = ns:GetElementOffset(unit, "portrait")
	local gap = ns:GetElementSize(unit, "portraitGap") - 2 * ns.BORDER_SHADOW
	local size = frameHeight

	if not ns:IsElementShown(unit, "portraitMatch") then
		size = ns:GetElementSize(unit, "portrait") + 2 * ns.BAR_INSET
	end

	holder:ClearAllPoints()

	if ns:GetElementAnchor(unit, "portrait") == "RIGHT" then
		ns:SetPoint(holder, "TOPLEFT", frame, "TOPRIGHT", gap + x, y)
	else
		ns:SetPoint(holder, "TOPRIGHT", frame, "TOPLEFT", -gap + x, y)
	end

	ns:SetSize(holder, size, size)
	ns:SetBorderPanelSize(holder, size - 2 * ns.BAR_INSET)
end

local function PlaceHeader(frame)
	local unit = frame.unitKey
	local header = frame.headerBar
	local size = ns:GetElementSize(unit, "header")
	local x, y = ns:GetElementOffset(unit, "header")

	header:SetShown(ns:IsElementShown(unit, "header"))
	header:ClearAllPoints()
	ns:SetPoint(header, "BOTTOMLEFT", frame, "TOPLEFT", x, ns.BORDER_GAP + y)
	ns:SetPoint(header, "BOTTOMRIGHT", frame, "TOPRIGHT", x, ns.BORDER_GAP + y)
	ns:SetHeight(header, size + 2 * ns.BAR_INSET)
	ns:SetBorderPanelSize(header, size)
end

local function LayoutFrame(frame)
	local width, height = ns:GetUnitSizes(frame.unitKey)

	height = height + InsideHeight(frame)
	PlacePortrait(frame, height)

	if not InCombatLockdown() then
		ns:SetSize(frame, width, height)

		if frame.standalone then
			ns:SnapToPixelGrid(frame)
		end
	end

	PlaceHeader(frame)
	ApplyBarStack(frame)
	ns:ApplyHealthWidth(frame, width - 2 * ns.BAR_INSET)
	ns:PlaceElements(frame)
end

local function SetBarSmoothing(frame, smoothing)
	local bar

	for _, key in ipairs(SMOOTHED_BARS) do
		bar = frame[key]

		if bar then
			bar.smoothing = smoothing
		end
	end
end

local function FramePreUpdate(frame, event)
	if event ~= "OnUpdate" then
		frame.barsSnapped = true
		SetBarSmoothing(frame, Enum.StatusBarInterpolation.Immediate)
	end
end

local function FramePostUpdate(frame)
	if frame.barsSnapped then
		frame.barsSnapped = nil
		SetBarSmoothing(frame, SMOOTHING)
	end

	ns.RefreshAuraState(frame)
	ns.RefreshDispel(frame)
end

local function RangePostUpdate(element, frame)
	if frame.__unit == "player" then
		frame:SetAlpha(1)
	elseif not UnitIsConnected(frame.__unit) then
		frame:SetAlpha(element.outsideAlpha)
	end
end

local function Style(self, unit)
	unit = unit or ""

	self:RegisterForClicks("AnyUp")
	self:SetScript("OnEnter", OnEnter)
	self:SetScript("OnLeave", OnLeave)
	self.unitKey = ns:GetUnitKey(unit)
	self.PreUpdate = FramePreUpdate
	self.PostUpdate = FramePostUpdate

	if self.unitKey == "party" then
		self.Range = { PostUpdate = RangePostUpdate }
	end

	local power = ns:CreateBar(self)
	power:SetFrameLevel(self:GetFrameLevel() + ns.FRAME_LEVEL.BAR)
	power.smoothing = SMOOTHING
	power.frequentUpdates = unit == "player"
	power.colorTapping = true
	power.colorDisconnected = true
	power.PostUpdate = PowerPostUpdate
	power.PostUpdateColor = BarPostUpdateColor
	power.colorKey = POWER_BAR_KEY
	power.backgroundKey = POWER_BAR_KEY
	self.Power = power

	local healthBox = ns:CreateBar(self)
	healthBox:SetFrameLevel(self:GetFrameLevel() + ns.FRAME_LEVEL.BAR)
	healthBox:SetReverseFill(true)
	healthBox:SetMinMaxValues(0, 1)
	self.healthBox = healthBox

	local health = ns:CreateBar(self)
	health:SetFrameLevel(self:GetFrameLevel() + ns.FRAME_LEVEL.BAR)
	health.smoothing = SMOOTHING
	health.colorTapping = true
	health.colorDisconnected = true
	health.incomingHealOverflow = 1
	health.PostUpdate = HealthPostUpdate
	health.PostUpdateColor = BarPostUpdateColor
	health.colorKey = HEALTH_BAR_KEY
	health.backgroundKey = HEALTH_BAR_KEY
	health:SetClipsChildren(true)
	health:SetPoint("TOPLEFT", healthBox, "TOPLEFT", 0, 0)
	health:SetPoint("BOTTOMLEFT", healthBox, "BOTTOMLEFT", 0, 0)
	self.Health = health
	self.backgroundBars = { health, power }

	local healingPlayer = CreatePredictionBar(health, ns.FRAME_LEVEL.BAR_FILL)
	healingPlayer:SetPoint("LEFT", health:GetStatusBarTexture(), "RIGHT", 0, 0)

	local healingOther = CreatePredictionBar(health, ns.FRAME_LEVEL.BAR_FILL)
	healingOther:SetPoint("LEFT", healingPlayer:GetStatusBarTexture(), "RIGHT", 0, 0)

	local damageAbsorb = CreatePredictionBar(health, ns.FRAME_LEVEL.BAR_ABSORB)
	damageAbsorb:SetPoint("LEFT", healingOther:GetStatusBarTexture(), "RIGHT", 0, 0)

	local shieldOverflow = CreatePredictionBar(health, ns.FRAME_LEVEL.BAR_ABSORB)
	shieldOverflow:SetAllPoints(health)
	shieldOverflow:SetReverseFill(true)
	shieldOverflow:SetAlpha(0)

	local healAbsorb = CreatePredictionBar(health, ns.FRAME_LEVEL.BAR_ABSORB)
	healAbsorb:SetReverseFill(true)
	healAbsorb:SetPoint("RIGHT", health:GetStatusBarTexture(), "RIGHT", 0, 0)

	local healthOverlay = CreateFrame("Frame", nil, self)
	healthOverlay:SetAllPoints(health)
	healthOverlay:SetFrameLevel(self:GetFrameLevel() + ns.FRAME_LEVEL.TEXT)
	self.healthOverlay = healthOverlay

	local shieldGlow = CreateOverIndicator(healthOverlay, health, "LEFT")
	shieldGlow:ClearAllPoints()
	shieldGlow:SetPoint("TOPLEFT", health, "TOPRIGHT", -SHIELD_GLOW_WIDTH / 2, 0)
	shieldGlow:SetPoint("BOTTOMLEFT", health, "BOTTOMRIGHT", -SHIELD_GLOW_WIDTH / 2, 0)
	shieldGlow:SetAtlas(SHIELD_GLOW)
	shieldGlow:SetBlendMode("ADD")
	shieldGlow:SetWidth(SHIELD_GLOW_WIDTH)

	self.predictionRegions = {
		healingPlayer = healingPlayer,
		healingOther = healingOther,
		damageAbsorb = damageAbsorb,
		shieldOverflow = shieldOverflow,
		healAbsorb = healAbsorb,
		overHeal = CreateOverIndicator(healthOverlay, health, "RIGHT"),
		overDamageAbsorb = shieldGlow,
		overHealAbsorb = CreateOverIndicator(healthOverlay, health, "LEFT"),
	}

	ApplyPrediction(self)
	ApplyBarColorFlags(health, ns:GetElementColorMode(self.unitKey, HEALTH_BAR_KEY))
	ApplyBarColorFlags(power, ns:GetElementColorMode(self.unitKey, POWER_BAR_KEY))

	local costPrediction = ns:CreateBar(power)
	costPrediction:SetReverseFill(true)
	costPrediction:Hide()
	costPrediction:SetPoint("TOP", power, "TOP", 0, 0)
	costPrediction:SetPoint("BOTTOM", power, "BOTTOM", 0, 0)
	costPrediction:SetPoint("RIGHT", power:GetStatusBarTexture(), "RIGHT", 0, 0)
	self.costPrediction = costPrediction
	ApplyCostPrediction(self)

	self.borderBackdrop = ns:GetLevelHolder(self, 0)
	ns:CreateBorder(self)

	local portraitHolder = CreateFrame("Frame", nil, self)
	portraitHolder:SetFrameLevel(self:GetFrameLevel() + ns.FRAME_LEVEL.BASE)
	portraitHolder:Hide()
	ns:CreateBorder(portraitHolder)
	self.portraitHolder = portraitHolder

	local headerBar = CreateFrame("Frame", nil, self)
	headerBar:SetFrameLevel(self:GetFrameLevel() + ns.FRAME_LEVEL.BASE)
	headerBar:Hide()
	ns:CreateBorder(headerBar)
	self.headerBar = headerBar

	self.elements = {}

	local texts = {}

	for _, element in ipairs(ns.TEXT_ELEMENTS) do
		self.elements[element] = ns:CreateText(healthOverlay, ns:GetElementAnchor(self.unitKey, element), self.unitKey, element)
		texts[#texts + 1] = self.elements[element]
	end

	ns:CreateIndicators(self)
	ns:CreateThreat(self)
	ns:CreateGroupTab(self)

	if unit == "player" then
		local resting = ns:CreateRestingIndicator(self)
		self.RestingIndicator = resting
		self.elements.resting = resting

		if C_SwingTimer then
			ns:CreateSwingTimer(self, texts)
		end
	end

	if ns:HasElement(self.unitKey, "castbar") then
		ns:CreateCastbar(self, texts)
	end

	styled[self] = texts

	ns:ApplyTags(self)
	ns:ApplyElementText(self)
	LayoutFrame(self)
end

function ns:UpdatePixelGeometry(key)
	for frame in next, styled do
		if not key or frame.unitKey == key then
			LayoutFrame(frame)
		end
	end

	ns:ApplyGroupLayout()
end

function ns:SetPreviewUnit(frame, previewed)
	local unit = frame:GetAttribute("unit")

	if previewed then
		if not (unit and UnitExists(unit)) then
			frame.realUnit = unit or false
			frame:SetAttribute("unit", PREVIEW_UNIT)
		end
	elseif frame.realUnit ~= nil then
		frame:SetAttribute("unit", frame.realUnit or nil)
		frame.realUnit = nil
	end
end

function ns:ApplyFramePreview(key)
	local previewed = ns:AnyPreviewActive(key)

	for frame in next, styled do
		if frame.standalone and frame.unitKey == key then
			ns:SetPreviewUnit(frame, previewed)

			if previewed then
				UnregisterUnitWatch(frame)
				frame:Show()
			else
				RegisterUnitWatch(frame)
			end
		end
	end
end

function ns:UpdateElements()
	ns:ApplyAuraPreview()

	for frame in next, styled do
		ns:ApplyElements(frame)
	end
end

function ns:GROUP_LEFT()
	for frame in next, styled do
		if frame.__unit then
			ns:UpdateGroupIndicators(frame)
		end
	end
end

local function MaskFirstShow(frame)
	if frame.firstShown then
		return
	end

	frame.firstShown = true
	frame:SetAlpha(0)
	C_Timer.After(0, function()
		frame:SetAlpha(1)

		if frame.Range then
			frame:UpdateAllElements("MaskFirstShow")
		end
	end)
end

function ns:OnFrameInitialized(frame)
	if styled[frame] then
		frame.elementsReady = true
		ns:ApplyElements(frame)

		if ns:IsForever() then
			frame:HookScript("OnShow", MaskFirstShow)
		end
	end
end

function ns:UpdateAuras()
	ns:ApplyAuraPreview()

	for frame in next, styled do
		ns:ApplyAuras(frame)
	end
end

function ns:UpdateTags()
	for frame in next, styled do
		ns:ApplyTags(frame)
	end
end

function ns:CreateLiveTextElement(key)
	local text

	for frame, texts in next, styled do
		text = ns:CreateText(frame.healthOverlay, ns:GetElementAnchor(frame.unitKey, key), frame.unitKey, key)
		frame.elements[key] = text
		texts[#texts + 1] = text
	end

	ns:UpdateElements()
	ns:UpdateTags()
	ns:DeferMethod(ns, "UpdatePixelGeometry")
end

function ns:RemoveLiveTextElement(key)
	local text

	for frame, texts in next, styled do
		text = frame.elements[key]

		if text then
			frame:Untag(text)
			text:Hide()
			text:ClearAllPoints()
			frame.elements[key] = nil

			for index, existing in ipairs(texts) do
				if existing == text then
					table.remove(texts, index)
					break
				end
			end
		end
	end
end

function ns:UpdatePower()
	for frame in next, styled do
		if frame.Power and frame:IsElementEnabled("Power") then
			frame.Power:ForceUpdate()
		end
	end
end

function ns:ApplyMedia()
	local texture = ns:GetTexture()

	for frame, texts in next, styled do
		if texture then
			frame.Health:SetStatusBarTexture(texture)
			frame.healthBox:SetStatusBarTexture(texture)
			frame.predictionRegions.healingPlayer:SetStatusBarTexture(texture)
			frame.predictionRegions.healingOther:SetStatusBarTexture(texture)
			frame.predictionRegions.damageAbsorb:SetStatusBarTexture(texture)
			frame.predictionRegions.shieldOverflow:SetStatusBarTexture(texture)
			frame.predictionRegions.healAbsorb:SetStatusBarTexture(texture)
			ns:ApplyDispelTexture(frame, texture)
		end

		if frame.Power and texture then
			frame.Power:SetStatusBarTexture(texture)
			frame.costPrediction:SetStatusBarTexture(texture)
			frame.costPrediction:SetStatusBarColor(ns:GetElementColor(frame.unitKey, POWER_COST_KEY))
		end

		if frame.Castbar and texture then
			frame.Castbar:SetStatusBarTexture(texture)
		end

		if frame.SwingTimer and texture then
			for _, key in ipairs(ns.SWING_BAR_KEYS) do
				frame.SwingTimer.bars[key]:SetStatusBarTexture(texture)
			end

			ns:ApplySwingTimerColors(frame)
		end

		ns:ApplyResourceMedia(frame, texture)

		for _, text in ipairs(texts) do
			ApplyTextFont(text, frame.unitKey)

			if text.binding then
				text.binding:UpdateFontString()
			end
		end

		ns:PlaceElements(frame)

		if frame.__unit then
			frame:UpdateTags()
		end
	end

	ns:DeferMethod(ns, "UpdateAuras")
end

ns.Style = Style
