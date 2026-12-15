local _, ns = ...
local oUF = ns.oUF

local issecretvalue = issecretvalue

local CAST_COLOR = CreateColor(1, 0.7, 0)
local CHANNEL_COLOR = CreateColor(0, 1, 0)

local function UnitColor(unit)
	if UnitIsPlayer(unit) then
		local _, class = UnitClass(unit)
		return issecretvalue(class) and C_ClassColor.GetClassColor(class) or oUF.colors.class[class]
	end

	return oUF.colors.reaction[UnitReaction(unit, "player")]
end

local function CastbarColor(element, unit)
	local key = element.__owner.unitKey
	local mode = ns:GetElementColorMode(key, "castbar")

	if mode == "custom" then
		element.customColor:SetRGB(ns:GetElementColor(key, "castbar"))
		return element.customColor
	elseif mode == "class" then
		return UnitColor(unit) or CAST_COLOR
	end

	local name, _, _, _, _, _, _, _, isEmpowered = UnitChannelInfo(unit)

	return (name and not isEmpowered) and CHANNEL_COLOR or CAST_COLOR
end

function ns:ApplyCastbarColor(element, unit, notInterruptible)
	element.uninterruptibleColor:SetRGB(ns:GetElementColor(element.__owner.unitKey, "castbarUninterruptible"))
	element:GetStatusBarTexture():SetVertexColorFromBoolean(notInterruptible, element.uninterruptibleColor, CastbarColor(element, unit))
	ns:FollowBarColor(element)
end

local function CastbarPostCastStart(element, unit, _, notInterruptible)
	ns:ApplyCastbarColor(element, unit, notInterruptible)
end

function ns.CastbarSlot(frame)
	local unit = frame.unitKey

	if not frame.Castbar then
		return nil
	elseif not ns:IsElementShown(unit, "castbar") and not ns:ShouldPreview(unit, "castbar") then
		return nil
	end

	return frame.Castbar, ns:GetElementSize(unit, "castbar")
end

local SPARK_STYLES = {
	{ value = "plunderstorm", label = "Plunderstorm", atlas = "plunderstorm-stormbar-spark",
		ratio = 1.45 },
	{ value = "modern", label = "Modern", atlas = "ui-castingbar-pip-2x", ratio = 0.4 },
	{ value = "classic", label = "Classic",
		texture = [[Interface\CastingBar\UI-CastingBar-Spark]], ratio = 1, scale = 2.2 },
}

function ns:GetSparkStyles()
	return SPARK_STYLES
end

function ns:GetSparkStyle()
	return ns.db.castbarSpark or SPARK_STYLES[1].value
end

function ns:SetSparkStyle(value)
	ns.db.castbarSpark = value
	ns:UpdatePixelGeometry()
end

function ns:IsSparkShown()
	return not ns.db.castbarSparkHidden
end

function ns:SetSparkShown(shown)
	ns.db.castbarSparkHidden = not shown or nil
	ns:UpdatePixelGeometry()
end

local function ApplySparkStyle(spark, height)
	local style = ns:FindOption(SPARK_STYLES, ns:GetSparkStyle()) or SPARK_STYLES[1]
	local sparkHeight

	if style.atlas then
		spark:SetAtlas(style.atlas)
	else
		spark:SetTexture(style.texture)
		spark:SetTexCoord(0, 1, 0, 1)
	end

	spark:SetAlpha(ns:IsSparkShown() and 1 or 0)
	sparkHeight = height * (style.scale or 1)
	ns:SetSize(spark, sparkHeight * style.ratio, sparkHeight)
end

local SHIELD_MEDIA = [[Interface\AddOns\oUF_Mania\Media\shield-]]

local SHIELD_STYLES = {
	{ value = "castbar", label = "Cast bar", width = 75, height = 89, canvas = 128 },
	{ value = "tank", label = "Tank role", width = 16, height = 16, canvas = 16 },
	{ value = "warning", label = "Timeline warning", width = 64, height = 64, canvas = 64 },
	{ value = "groupmanager", label = "Group manager", width = 40, height = 40, canvas = 64 },
	{ value = "grouporganizer", label = "Group organizer", width = 50, height = 50, canvas = 64 },
	{ value = "nameplate", label = "Nameplate", width = 14, height = 16, canvas = 16 },
}

function ns:GetShieldStyles()
	return SHIELD_STYLES
end

function ns:GetShieldStyle()
	return ns.db.castbarShieldStyle or SHIELD_STYLES[1].value
end

function ns:SetShieldStyle(value)
	ns.db.castbarShieldStyle = value
	ns:UpdatePixelGeometry()
end

local function ApplyShieldStyle(holder, shield, size)
	local style = ns:FindOption(SHIELD_STYLES, ns:GetShieldStyle()) or SHIELD_STYLES[1]

	shield:SetTexture(SHIELD_MEDIA .. style.value, nil, nil, "TRILINEAR")
	shield:SetTexCoord(0, style.width / style.canvas, 0, style.height / style.canvas)
	ns:SetSize(holder, size * style.width / style.height, size)
end

local function PlaceCastbarIcon(frame, region, key, anchor, inset)
	local unit = frame.unitKey
	local x, y = ns:GetElementOffset(unit, key)
	local gap = inset + ns:GetElementSize(unit, key .. "Gap") - 2 * ns.BORDER_SHADOW
	local size = ns:GetElementSize(unit, ns:IsElementShown(unit, key .. "Match") and "castbar" or key)
	local side = ns:GetElementAnchor(unit, key)

	region:ClearAllPoints()

	if side == "CENTER" then
		ns:SetPoint(region, "CENTER", frame.Castbar, "CENTER", x, y)
	elseif side == "RIGHT" then
		ns:SetPoint(region, "LEFT", anchor, "RIGHT", gap + x, y)
	else
		ns:SetPoint(region, "RIGHT", anchor, "LEFT", -gap + x, y)
	end

	return size
end

function ns.PlaceCastbar(frame, _, placement, stackY)
	local castbar = frame.Castbar

	if not castbar then
		return
	end

	local border = frame.castbarBorder
	local detached = placement == ns.PLACEMENT_FREE
	local boxed = detached or placement == ns.PLACEMENT_OUTSIDE

	frame.castbarOutside = boxed
	castbar.backgroundPanel = boxed and border.borderPanels[1] or nil

	if not boxed then
		border:Hide()
	end

	if not placement then
		return
	end

	local unit = frame.unitKey
	local height = ns:GetElementSize(unit, "castbar")
	local anchor, inset, iconSize, shieldSize, shieldLevel

	castbar:ClearAllPoints()

	if boxed then
		local width = ns:GetElementSize(unit, "castbarWidth")
		local matchWidth = ns:IsElementShown(unit, "castbarWidthMatch")

		border:ClearAllPoints()

		if detached then
			ns:PlaceDetached(border, frame, "castbar")
			ns:SetWidth(border, matchWidth and ns:GetUnitSizes(unit) or width)
		else
			local x, y = ns:GetElementOffset(unit, "castbar")

			ns:SetPoint(border, "TOPLEFT", frame, "BOTTOMLEFT", x, stackY + y)

			if matchWidth then
				ns:SetPoint(border, "TOPRIGHT", frame, "BOTTOMRIGHT", x, stackY + y)
			else
				ns:SetWidth(border, width)
			end
		end

		ns:SetHeight(border, height + 2 * ns.BAR_INSET)
		ns:SetBorderPanelSize(border, height)

		if detached then
			ns:SnapToPixelGrid(border)
		end

		border:SetShown(castbar:IsShown())

		ns:SetPoint(castbar, "TOPLEFT", border, "TOPLEFT", ns.BAR_INSET, -ns.BAR_INSET)
		ns:SetPoint(castbar, "BOTTOMRIGHT", border, "BOTTOMRIGHT", -ns.BAR_INSET, ns.BAR_INSET)

		anchor, inset = border, 0
	else
		anchor, inset = castbar, ns.BAR_INSET
	end

	iconSize = PlaceCastbarIcon(frame, frame.castbarIconBorder, "castbarIcon", anchor, inset)
	ns:SetSize(frame.castbarIconBorder, iconSize + 2 * ns.BAR_INSET, iconSize + 2 * ns.BAR_INSET)
	ns:SetBorderPanelSize(frame.castbarIconBorder, iconSize)

	shieldSize = PlaceCastbarIcon(frame, frame.castbarShieldHolder, "castbarShield", anchor, inset)

	if ns:GetElementAnchor(unit, "castbarShield") == "CENTER" then
		shieldLevel = frame:GetFrameLevel() + ns.FRAME_LEVEL.OVERLAY
	else
		shieldLevel = frame:GetFrameLevel() + ns.FRAME_LEVEL.BAR
	end

	frame.castbarShieldHolder:SetFrameLevel(shieldLevel)
	ApplyShieldStyle(frame.castbarShieldHolder, castbar.Shield, shieldSize)

	ApplySparkStyle(castbar.Spark, height)

	local textWidth = ns:GetElementWidth(unit, "castbarText")

	if textWidth > 0 then
		ns:SetWidth(castbar.Text, textWidth)
	else
		castbar.Text:SetWidth(0)
	end
end

function ns:CreateCastbar(frame, texts)
	local castbar = ns:CreateBar(frame)
	castbar:SetFrameLevel(frame:GetFrameLevel() + ns.FRAME_LEVEL.BAR)
	castbar.customColor = CreateColor(1, 1, 1)
	castbar.uninterruptibleColor = CreateColor(1, 1, 1)
	castbar.backgroundKey = "castbar"
	castbar.PostCastStart = CastbarPostCastStart
	castbar.PostCastInterruptible = CastbarPostCastStart

	local border = CreateFrame("Frame", nil, frame)
	border:SetFrameLevel(frame:GetFrameLevel() + ns.FRAME_LEVEL.BASE)
	ns:CreateBorder(border)
	border:SetShown(castbar:IsShown())

	castbar:HookScript("OnShow", function()
		border:SetShown(frame.castbarOutside)
	end)

	castbar:HookScript("OnHide", function()
		border:Hide()
	end)

	frame.castbarBorder = border

	local castbarText = ns:CreateText(castbar, "LEFT", frame.unitKey, "castbarText")
	castbarText:SetPoint("LEFT", castbar, "LEFT", ns.TEXT_PADDING, 0)
	castbar.Text = castbarText

	local castbarTime = ns:CreateText(castbar, "RIGHT", frame.unitKey, "castbarTime")
	castbarTime:SetPoint("RIGHT", castbar, "RIGHT", -ns.TEXT_PADDING, 0)
	castbarText:SetPoint("RIGHT", castbarTime, "LEFT", -ns.TEXT_PADDING, 0)
	castbar.Time = castbarTime

	local spark = castbar:CreateTexture(nil, "OVERLAY")
	spark:SetBlendMode("ADD")
	spark:SetPoint("CENTER", castbar:GetStatusBarTexture(), "RIGHT", 0, 0)
	castbar.Spark = spark

	local shieldHolder = CreateFrame("Frame", nil, castbar)
	shieldHolder:SetFrameLevel(frame:GetFrameLevel() + ns.FRAME_LEVEL.BAR)
	frame.castbarShieldHolder = shieldHolder

	local shield = shieldHolder:CreateTexture(nil, "ARTWORK")
	shield:SetAllPoints()
	castbar.Shield = shield

	local iconBorder = CreateFrame("Frame", nil, castbar)
	iconBorder:SetFrameLevel(frame:GetFrameLevel() + ns.FRAME_LEVEL.BAR_FILL)
	ns:CreateBorder(iconBorder)
	frame.castbarIconBorder = iconBorder

	local icon = iconBorder:CreateTexture(nil, "ARTWORK")
	ns:SetPoint(icon, "TOPLEFT", iconBorder, "TOPLEFT", ns.BAR_INSET, -ns.BAR_INSET)
	ns:SetPoint(icon, "BOTTOMRIGHT", iconBorder, "BOTTOMRIGHT", -ns.BAR_INSET, ns.BAR_INSET)
	icon:SetTexCoord(ns.ICON_ZOOM, 1 - ns.ICON_ZOOM, ns.ICON_ZOOM, 1 - ns.ICON_ZOOM)
	castbar.Icon = icon
	castbar.SafeZone = castbar:CreateTexture(nil, "BACKGROUND")

	frame.Castbar = castbar
	frame.backgroundBars[#frame.backgroundBars + 1] = castbar

	texts[#texts + 1] = castbarText
	texts[#texts + 1] = castbarTime

	frame.elements.castbar = castbar
end
