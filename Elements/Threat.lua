local _, ns = ...

local THREAT_FADE = 0.25
local THREAT_SUBLEVEL = -1
local THREAT_MEDIA = [[Interface\AddOns\oUF_Mania\Media\threat-glow-]]
local THREAT_CORNER = "corner-bottom-right"
local THREAT_STATUS = "status"
local THREAT_CUSTOM = "custom"

local THREAT_COLOR_MODES = {
	{ value = THREAT_STATUS, label = "Threat status" },
	{ value = THREAT_CUSTOM, label = "Custom color" },
}

local THREAT_CORNERS = {
	{ "TOPLEFT", 1, 0, 1, 0 },
	{ "TOPRIGHT", 0, 1, 1, 0 },
	{ "BOTTOMLEFT", 1, 0, 0, 1 },
	{ "BOTTOMRIGHT", 0, 1, 0, 1 },
}

local THREAT_EDGES = {
	{ "bottom", 0, 1, 1, 0, 1, 2, "TOPRIGHT", "BOTTOMLEFT" },
	{ "bottom", 0, 1, 0, 1, 3, 4, "TOPRIGHT", "BOTTOMLEFT" },
	{ "right", 1, 0, 0, 1, 1, 3, "BOTTOMLEFT", "TOPRIGHT" },
	{ "right", 0, 1, 0, 1, 2, 4, "BOTTOMLEFT", "TOPRIGHT" },
}

local function CreateThreatPiece(threat, file, left, right, top, bottom)
	local piece = threat:CreateTexture(nil, "BACKGROUND", nil, THREAT_SUBLEVEL)
	piece:SetTexture(THREAT_MEDIA .. file)
	piece:SetTexCoord(left, right, top, bottom)
	piece:SetBlendMode("BLEND")
	threat.pieces[#threat.pieces + 1] = piece
	return piece
end

local function PaintThreat(threat)
	local color = threat.custom and threat.color or threat.status
	local r, g, b = color[1], color[2], color[3]

	for _, piece in ipairs(threat.pieces) do
		piece:SetVertexColor(r, g, b, threat.intensity)
	end

	if threat.colorBorder and threat:IsShown() then
		ns:SetBorderColor(threat:GetParent(), r, g, b)
	else
		ns:SetBorderColor(threat:GetParent(), 1, 1, 1)
	end
end

local function SetThreatVertexColor(threat, r, g, b)
	local status = threat.status

	status[1], status[2], status[3] = r, g, b
	PaintThreat(threat)
end

function ns:CreateGlow(parent)
	local glow = CreateFrame("Frame", nil, parent)
	local piece, from, to

	glow.pieces = {}
	glow.corners = {}

	for index, info in ipairs(THREAT_CORNERS) do
		piece = CreateThreatPiece(glow, THREAT_CORNER, info[2], info[3], info[4], info[5])
		piece:SetPoint(info[1], glow, info[1])
		glow.corners[index] = piece
	end

	for _, info in ipairs(THREAT_EDGES) do
		piece = CreateThreatPiece(glow, info[1], info[2], info[3], info[4], info[5])
		from = glow.corners[info[6]]
		to = glow.corners[info[7]]
		piece:SetPoint("TOPLEFT", from, info[8])
		piece:SetPoint("BOTTOMRIGHT", to, info[9])
	end

	return glow
end

local function CreateThreatGlow(frame)
	local threat = ns:CreateGlow(frame)
	threat:SetFrameLevel(frame:GetFrameLevel() + ns.FRAME_LEVEL.GLOW)

	threat.status = { 1, 1, 1 }
	threat.color = { 1, 1, 1 }
	threat.intensity = 1
	threat.SetVertexColor = SetThreatVertexColor

	threat:SetScript("OnShow", PaintThreat)
	threat:SetScript("OnHide", PaintThreat)

	return threat
end

function ns:GetThreatColorModes()
	return THREAT_COLOR_MODES
end

function ns:GetThreatColorMode(unit)
	return ns:GetElementColorMode(unit, "threat") or THREAT_STATUS
end

function ns:ApplyThreatColor(frame)
	local threat = frame.elements.threat
	local unit = frame.unitKey
	local color = threat.color

	threat.custom = ns:GetThreatColorMode(unit) == THREAT_CUSTOM
	color[1], color[2], color[3] = ns:GetElementColor(unit, "threat")
	threat.intensity = ns:GetElementAlpha(unit, "threat")
	threat.colorBorder = ns:IsElementShown(unit, "threatBorder")
	PaintThreat(threat)
end

function ns:PlaceGlow(frame, glow, reach)
	glow:ClearAllPoints()
	ns:SetPoint(glow, "TOPLEFT", frame, "TOPLEFT", -reach, reach)
	ns:SetPoint(glow, "BOTTOMRIGHT", frame, "BOTTOMRIGHT", reach, -reach)

	for _, corner in ipairs(glow.corners) do
		ns:SetSize(corner, reach + ns.BAR_INSET, reach + ns.BAR_INSET)
	end
end

local function CreateThreatFade(texture, from, to)
	local group = texture:CreateAnimationGroup()
	group:SetToFinalAlpha(true)

	local alpha = group:CreateAnimation("Alpha")
	alpha:SetDuration(THREAT_FADE)
	alpha:SetFromAlpha(from)
	alpha:SetToAlpha(to)

	return group
end

local function ThreatPostUpdate(element, _, status)
	local active = (status or 0) > 0

	if active == element.threatActive then
		return
	end

	element.threatActive = active
	element:Show()

	if active then
		element.FadeOut:Stop()
		element.FadeIn:Play()
	else
		element.FadeIn:Stop()
		element.FadeOut:Play()
	end
end

function ns:CreateThreat(frame)
	local threat = CreateThreatGlow(frame)
	threat:Hide()
	threat.threatActive = false
	threat.PostUpdate = ThreatPostUpdate
	threat.FadeIn = CreateThreatFade(threat, 0, 1)
	threat.FadeOut = CreateThreatFade(threat, 1, 0)

	threat.FadeOut:SetScript("OnFinished", function()
		threat:Hide()
		threat:SetAlpha(1)
	end)

	frame.ThreatIndicator = threat
	frame.elements.threat = threat
end
