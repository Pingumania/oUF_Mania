local _, ns = ...

function ns:HasPreviewArt(element)
	return not not ns.PREVIEWABLE[element]
end

function ns:ApplyElementText(frame)
	local unit = frame.unitKey
	local elements = frame.elements

	for _, element in ipairs(ns.TEXT_ELEMENTS) do
		elements[element]:SetShown(ns:IsElementShown(unit, element))
	end
end

function ns:ApplyElements(frame)
	local unit = frame.unitKey
	local elements = frame.elements

	ns:ApplyElementText(frame)

	if not frame.elementsReady then
		return
	end

	if ns:ShouldPreview(unit, ns.PREDICTION_SECTION) then
		ns:ShowPredictionPreview(frame)
	else
		ns:StopPredictionPreview(frame)
	end

	ns:ApplyResourceSlots(frame)
	ns:ApplyPortrait(frame)

	if elements.castbar then
		if ns:ShouldPreview(unit, "castbar") then
			ns:StartCastPreview(frame)
		else
			ns:StopCastPreview(frame)
			ns:SetOUFElement(frame, "Castbar", ns:IsElementShown(unit, "castbar"))
		end

		elements.castbar.SafeZone:SetShown(ns:IsElementShown(unit, "castbarLatency"))
		frame.castbarIconBorder:SetShown(ns:IsElementShown(unit, "castbarIcon"))
		frame.castbarShieldHolder:SetShown(ns:IsElementShown(unit, "castbarShield"))
	end

	if frame.SwingTimer then
		ns:ApplySwingTimerTime(frame)
		ns:ApplySwingTimerBars(frame)
		ns:ApplySwingTimerLayout(frame)

		if ns:ShouldPreview(unit, "swingtimer") then
			ns:StartSwingPreview(frame)
		else
			ns:StopSwingPreview(frame)
			ns:SetOUFElement(frame, "SwingTimer", ns:IsElementShown(unit, "swingtimer"))
		end

		ns:ApplySwingTimerCombat(frame)
	end

	ns:ApplyIndicators(frame)
	ns:ApplyThreatColor(frame)

	if ns:ShouldPreview(unit, "threat") then
		ns:ShowThreatPreview(frame)
	else
		ns:SetOUFElement(frame, "ThreatIndicator", ns:IsElementShown(unit, "threat"))
	end

	if elements.resting then
		if ns:ShouldPreview(unit, "resting") then
			ns:ShowRestingPreview(frame)
		else
			ns:SetOUFElement(frame, "RestingIndicator", ns:IsElementShown(unit, "resting"))
		end
	end

	ns:ApplyGroupTab(frame)

	if frame.headerBar:IsShown() ~= ns:IsElementShown(unit, "header") then
		ns:DeferMethod(ns, "UpdatePixelGeometry", unit)
	end

	ns:ApplyPriorityGroups(frame)
	ns:ApplyAuras(frame)
	ns:ApplyDispel(frame)
end

function ns:ApplyTags(frame)
	local unit = frame.unitKey

	for _, element in ipairs(ns.TEXT_ELEMENTS) do
		frame:Tag(frame.elements[element], ns:GetElementTag(unit, element))
	end

	if frame.__unit then
		frame:UpdateTags()
	end
end

local HEALTH_RESERVE_TEXT = "00000"
local CAST_TIME_RESERVE_TEXT = "00.0s"

local measure = UIParent:CreateFontString()
measure:Hide()

local function TextInset(point)
	if point == "LEFT" then
		return ns.TEXT_PADDING
	elseif point == "RIGHT" then
		return -ns.TEXT_PADDING
	end

	return 0
end

local function PlaceText(frame, text, unit, element)
	local point = ns:GetElementAnchor(unit, element)
	local x, y = ns:GetElementOffset(unit, element)
	local target = ns:GetAttachTarget(frame, unit, element, frame.healthBox)

	text:ClearAllPoints()
	text:SetJustifyH(point)
	ns:SetPoint(text, point, target, point, TextInset(point) + x, y)

	return point, target
end

function ns:PlaceElements(frame)
	local unit = frame.unitKey
	local elements = frame.elements

	local healthPoint = PlaceText(frame, elements.health, unit, "health")
	local namePoint, nameTarget = PlaceText(frame, elements.name, unit, "name")
	local targetWidth = ns:GetUnitSizes(unit)

	if nameTarget == frame.healthBox then
		targetWidth = targetWidth - 2 * ns.BAR_INSET
	end

	local nameWidth = targetWidth * ns:GetNameWidth(unit) / 100 - 2 * ns.TEXT_PADDING

	for _, key in ipairs(ns.CUSTOM_TEXT_ELEMENTS) do
		PlaceText(frame, elements[key], unit, key)
	end

	if namePoint == "LEFT" and healthPoint == "RIGHT" then
		measure:SetFont(elements.health:GetFont())
		measure:SetText(HEALTH_RESERVE_TEXT)
		nameWidth = math.min(nameWidth, targetWidth - measure:GetUnboundedStringWidth() - 3 * ns.TEXT_PADDING)
	end

	ns:SetWidth(elements.name, math.max(nameWidth, 1))

	if frame.Castbar then
		measure:SetFont(frame.Castbar.Time:GetFont())
		measure:SetText(CAST_TIME_RESERVE_TEXT)
		frame.Castbar.Time:SetWidth(measure:GetUnboundedStringWidth())
	end

	ns:PlaceIndicators(frame)

	local reach = ns:GetElementSize(unit, "threat")
	ns:PlaceGlow(frame, elements.threat, reach)
	ns:PlaceDispelGlow(frame, reach)
end
