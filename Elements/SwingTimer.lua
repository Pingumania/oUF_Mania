local _, ns = ...

local SWING_TIMER_KEY = "swingtimer"
local SWING_COMBAT_KEY = "swingtimerCombat"
local SWING_TIME_KEY = "swingtimerTime"
local SWING_SEPARATE_KEY = "swingtimerSeparate"
local SWING_GAP_KEY = "swingtimerGap"
local SWING_UP_KEY = "swingtimerUp"
local SWING_BAR_KEYS = { "MainHand", "OffHand", "Ranged" }
local SWING_BAR_KEYS_UP = { "Ranged", "OffHand", "MainHand" }

ns.SWING_BAR_KEYS = SWING_BAR_KEYS

local function SwingTimerPostUpdate(element)
	local frame = element.__owner
	local count = 0

	for _, key in ipairs(SWING_BAR_KEYS) do
		if element.bars[key]:IsShown() then
			count = count + 1
		end
	end

	if frame.swingCount ~= count then
		frame.swingCount = count
		ns:DeferMethod(ns, "UpdatePixelGeometry", frame.unitKey)
	end
end

local swingFormatter

local function CreateSwingFormatter()
	local formatter = C_StringUtil.CreateSecondsFormatter()
	formatter:SetDefaultAbbreviation(Enum.SecondsFormatterAbbreviation.OneLetter)
	formatter:SetMinInterval(Enum.SecondsFormatterInterval.Seconds)
	formatter:SetMillisecondsThreshold(60)
	return formatter
end

local function CreateSwingBox(swingTimer)
	local box = CreateFrame("Frame", nil, swingTimer)
	box:SetFrameLevel(swingTimer:GetFrameLevel() + ns.FRAME_LEVEL.BASE)
	ns:CreateBorder(box)
	return box
end

local function CreateSwingTimer(frame)
	local swingTimer = CreateFrame("Frame", nil, frame)
	swingTimer:SetFrameLevel(frame:GetFrameLevel() + ns.FRAME_LEVEL.BASE)
	swingTimer:Hide()

	swingTimer.box = CreateSwingBox(swingTimer)
	swingTimer.box:SetAllPoints()
	swingTimer.anchor = CreateFrame("Frame", nil, frame)

	swingFormatter = swingFormatter or CreateSwingFormatter()
	swingTimer.bars = {}

	local bar, time

	for _, key in ipairs(SWING_BAR_KEYS) do
		bar = ns:CreateBar(swingTimer)
		bar:SetFrameLevel(swingTimer:GetFrameLevel() + ns.FRAME_LEVEL.BAR)
		bar:SetMinMaxValues(0, 1)
		bar.box = CreateSwingBox(swingTimer)
		bar.box:Hide()
		bar.backgroundKey = SWING_TIMER_KEY

		time = ns:CreateText(bar, "RIGHT", frame.unitKey, SWING_TIME_KEY)
		time:SetPoint("RIGHT", bar, "RIGHT", -ns.TEXT_PADDING, 0)
		time:Hide()
		time.binding = C_DurationUtil.CreateDurationTextBinding()
		time.binding:SetFormatter(swingFormatter)
		time.binding:SetFontString(time)
		time.binding:SetEnabled(false)
		bar.timeText = time

		swingTimer.bars[key] = bar
		swingTimer[key] = bar
	end

	swingTimer.PostUpdate = SwingTimerPostUpdate

	return swingTimer
end

local function UpdateSwingTimerShown(frame)
	local unit = frame.unitKey
	local allowed = frame.swingInCombat
		or not ns:IsElementShown(unit, SWING_COMBAT_KEY)
		or ns:ShouldPreview(unit, SWING_TIMER_KEY)

	frame.SwingTimer:SetShown(frame.swingPlaced and allowed)
end

local function OnSwingCombatChanged(frame, event)
	frame.swingInCombat = event == "PLAYER_REGEN_DISABLED"
	UpdateSwingTimerShown(frame)
end

function ns:ApplySwingTimerCombat(frame)
	local unit = frame.unitKey

	if ns:IsElementShown(unit, SWING_TIMER_KEY) and ns:IsElementShown(unit, SWING_COMBAT_KEY) then
		frame.swingInCombat = UnitAffectingCombat("player")
		frame:RegisterEvent("PLAYER_REGEN_DISABLED", OnSwingCombatChanged, true)
		frame:RegisterEvent("PLAYER_REGEN_ENABLED", OnSwingCombatChanged, true)
	else
		frame.swingInCombat = nil
		frame:UnregisterEvent("PLAYER_REGEN_DISABLED", OnSwingCombatChanged)
		frame:UnregisterEvent("PLAYER_REGEN_ENABLED", OnSwingCombatChanged)
	end

	UpdateSwingTimerShown(frame)
end

function ns:ApplySwingTimerTime(frame)
	local shown = ns:IsElementShown(frame.unitKey, SWING_TIME_KEY)

	if frame.swingTimeShown == shown then
		return
	end

	frame.swingTimeShown = shown
	frame.swingCount = nil
	frame:DisableElement("SwingTimer")

	local bar

	for _, key in ipairs(SWING_BAR_KEYS) do
		bar = frame.SwingTimer.bars[key]
		bar.Time = shown and bar.timeText or nil
		bar.timeText:SetShown(shown)

		if not shown then
			bar.timeText.binding:SetEnabled(false)
		end
	end
end

function ns:ApplySwingTimerBars(frame)
	local swingTimer = frame.SwingTimer
	local bar, shown

	for _, key in ipairs(SWING_BAR_KEYS) do
		bar = swingTimer.bars[key]
		shown = ns:IsElementShown(frame.unitKey, SWING_TIMER_KEY .. key)

		if (swingTimer[key] ~= nil) ~= shown then
			ns:StopSwingPreview(frame)
			frame:DisableElement("SwingTimer")
			frame.swingCount = nil
			swingTimer[key] = shown and bar or nil
			bar:Hide()
		end
	end
end

function ns:ApplySwingTimerLayout(frame)
	local separate = ns:IsElementShown(frame.unitKey, SWING_SEPARATE_KEY)
	local up = ns:IsElementShown(frame.unitKey, SWING_UP_KEY)

	if frame.swingSeparate == separate and frame.swingUp == up then
		return
	end

	frame.swingSeparate = separate
	frame.swingUp = up
	ns:DeferMethod(ns, "UpdatePixelGeometry", frame.unitKey)
end

local function GetSwingTimerHeight(frame)
	local height = frame.swingCount * ns:GetElementSize(frame.unitKey, SWING_TIMER_KEY)

	if frame.swingSeparate then
		height = height + (frame.swingCount - 1)
			* (ns.BAR_INSET + ns:GetElementSize(frame.unitKey, SWING_GAP_KEY))
	end

	return height
end

function ns:ApplySwingTimerColors(frame)
	local unit = frame.unitKey

	for _, key in ipairs(SWING_BAR_KEYS) do
		frame.SwingTimer.bars[key]:SetStatusBarColor(ns:GetElementColor(unit, SWING_TIMER_KEY .. key))
	end
end

function ns.SwingTimerSlot(frame)
	local unit = frame.unitKey

	if not frame.SwingTimer or not frame.swingCount or frame.swingCount == 0 then
		return nil
	elseif not ns:IsElementShown(unit, SWING_TIMER_KEY) and not ns:ShouldPreview(unit, SWING_TIMER_KEY) then
		return nil
	end

	return frame.SwingTimer, GetSwingTimerHeight(frame)
end

local swingAnchors = {}

function ns.PlaceSwingTimer(frame, _, placement, stackY)
	local swingTimer = frame.SwingTimer

	if not swingTimer then
		return
	elseif not placement then
		frame.swingPlaced = false
		swingTimer:Hide()
		return
	end

	local unit = frame.unitKey
	local pixel = ns:PixelSize(swingTimer)
	local height = Round(ns:GetElementSize(unit, SWING_TIMER_KEY) / pixel) * pixel
	local inset = Round(ns.BAR_INSET / pixel) * pixel
	local separate = frame.swingSeparate
	local gap = Round((ns:GetElementSize(unit, SWING_GAP_KEY) - ns.BAR_INSET) / pixel) * pixel
	local up = placement == ns.PLACEMENT_FREE and frame.swingUp
	local count, shown = 0, 0
	local x, y, previous, bar, box, above, anchor, side

	swingTimer:ClearAllPoints()

	if placement == ns.PLACEMENT_FREE then
		anchor = swingTimer.anchor
		anchor:ClearAllPoints()
		ns:PlaceDetached(anchor, frame, SWING_TIMER_KEY)
		ns:SetSize(anchor, ns:GetElementSize(unit, SWING_TIMER_KEY .. "Width"), height + 2 * inset)
		ns:SnapToPixelGrid(anchor)
		side = up and "BOTTOM" or "TOP"
		ns:SetPoint(swingTimer, side .. "LEFT", anchor, side .. "LEFT", 0, 0)
		ns:SetPoint(swingTimer, side .. "RIGHT", anchor, side .. "RIGHT", 0, 0)
	elseif placement == ns.PLACEMENT_ABOVE then
		x, y = ns:GetElementOffset(unit, SWING_TIMER_KEY)
		above = frame.headerBar:IsShown() and frame.headerBar or frame
		ns:SetPoint(swingTimer, "BOTTOMLEFT", above, "TOPLEFT", x, ns.BORDER_GAP + y)
		ns:SetPoint(swingTimer, "BOTTOMRIGHT", above, "TOPRIGHT", x, ns.BORDER_GAP + y)
	else
		x, y = ns:GetElementOffset(unit, SWING_TIMER_KEY)
		ns:SetPoint(swingTimer, "TOPLEFT", frame, "BOTTOMLEFT", x, stackY + y)
		ns:SetPoint(swingTimer, "TOPRIGHT", frame, "BOTTOMRIGHT", x, stackY + y)
	end

	swingTimer.box:SetShown(not separate)

	for _, key in ipairs(up and SWING_BAR_KEYS_UP or SWING_BAR_KEYS) do
		bar = swingTimer.bars[key]
		box = bar.box
		box:SetShown(separate and bar:IsShown())
		bar.backgroundPanel = nil

		if bar:IsShown() and separate then
			bar:ClearAllPoints()
			box:ClearAllPoints()

			if previous then
				ns:SetPoint(box, "TOPLEFT", previous, "BOTTOMLEFT", 0, -gap)
				ns:SetPoint(box, "TOPRIGHT", previous, "BOTTOMRIGHT", 0, -gap)
			else
				ns:SetPoint(box, "TOPLEFT", swingTimer, "TOPLEFT", 0, 0)
				ns:SetPoint(box, "TOPRIGHT", swingTimer, "TOPRIGHT", 0, 0)
			end

			ns:SetHeight(box, height + 2 * inset)
			ns:SetPoint(bar, "TOPLEFT", box, "TOPLEFT", inset, -inset)
			ns:SetPoint(bar, "TOPRIGHT", box, "TOPRIGHT", -inset, -inset)
			ns:SetHeight(bar, height)
			ns:SetBorderDividers(box, nil, nil, height)
			bar.backgroundPanel = box.borderPanels[1]
			shown = shown + 1
			previous = box
		elseif bar:IsShown() then
			bar:ClearAllPoints()

			if previous then
				ns:SetPoint(bar, "TOPLEFT", previous, "BOTTOMLEFT", 0, 0)
				ns:SetPoint(bar, "TOPRIGHT", previous, "BOTTOMRIGHT", 0, 0)
			else
				ns:SetPoint(bar, "TOPLEFT", swingTimer, "TOPLEFT", inset, -inset)
				ns:SetPoint(bar, "TOPRIGHT", swingTimer, "TOPRIGHT", -inset, -inset)
			end

			ns:SetHeight(bar, height)
			count = count + 1
			swingAnchors[count] = bar
			previous = bar
		end
	end

	if separate then
		ns:SetHeight(swingTimer, math.max(shown, 1) * (height + 2 * inset) + math.max(shown - 1, 0) * gap)
	else
		ns:SetHeight(swingTimer, math.max(count, 1) * height + 2 * inset)
	end

	ns:SetBorderDividers(swingTimer.box, swingAnchors, count - 1, height)

	for index = 1, count do
		swingAnchors[index].backgroundPanel = swingTimer.box.borderPanels[index]
	end

	frame.swingPlaced = true
	UpdateSwingTimerShown(frame)
end

function ns:CreateSwingTimer(frame, texts)
	frame.SwingTimer = CreateSwingTimer(frame)

	for _, key in ipairs(SWING_BAR_KEYS) do
		frame.backgroundBars[#frame.backgroundBars + 1] = frame.SwingTimer.bars[key]
	end
	ns:ApplySwingTimerColors(frame)

	for _, key in ipairs(SWING_BAR_KEYS) do
		texts[#texts + 1] = frame.SwingTimer.bars[key].timeText
	end
end
