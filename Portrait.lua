local _, ns = ...

local PORTRAIT_STYLES = {
	{ value = "class", label = "Class icon" },
	{ value = "model", label = "3D model" },
	{ value = "portrait", label = "2D portrait" },
}

local PORTRAIT_STYLE_DEFAULT = PORTRAIT_STYLES[1].value

function ns:GetPortraitStyles()
	return PORTRAIT_STYLES
end

function ns:GetPortraitStyle(unit)
	return ns:ReadElement(unit, "modes", "portrait") or PORTRAIT_STYLE_DEFAULT
end

function ns:SetPortraitStyle(unit, value)
	ns:StoreNested(unit, "modes", "portrait", value)
	ns:UpdateElements()
end

local function ApplyPortraitMirror(element)
	local left, right = 0, 1

	if ns:IsElementShown(element.__owner.unitKey, "portraitMirror") then
		left, right = 1, 0
	end

	element:SetTexCoord(left, right, 0, 1)
end

local function PortraitPostUpdate(element, unit, hasStateChanged)
	if hasStateChanged then
		SetPortraitTexture(element, unit, true)
		ApplyPortraitMirror(element)
	end
end

local function CreatePortrait(holder, style)
	local portrait

	if style == "model" then
		portrait = CreateFrame("PlayerModel", nil, holder)
	else
		portrait = holder:CreateTexture(nil, "ARTWORK")
		portrait.showClass = style == "class"
	end

	if style == "portrait" then
		portrait.PostUpdate = PortraitPostUpdate
	end

	ns:SetPoint(portrait, "TOPLEFT", holder, "TOPLEFT", ns.BAR_INSET, -ns.BAR_INSET)
	ns:SetPoint(portrait, "BOTTOMRIGHT", holder, "BOTTOMRIGHT", -ns.BAR_INSET, ns.BAR_INSET)
	holder[style] = portrait

	return portrait
end

function ns:ApplyPortrait(frame)
	local unit = frame.unitKey
	local holder = frame.portraitHolder
	local shown = ns:IsElementShown(unit, "portrait")
	local style = ns:GetPortraitStyle(unit)

	holder:SetShown(shown)

	if shown and frame.portraitStyle ~= style then
		if frame.Portrait then
			ns:SetOUFElement(frame, "Portrait", false)
		end

		frame.Portrait = holder[style] or CreatePortrait(holder, style)
		frame.portraitStyle = style
	end

	if frame.Portrait then
		ns:SetOUFElement(frame, "Portrait", shown)
	end

	if shown and style == "portrait" then
		ApplyPortraitMirror(frame.Portrait)
	end
end
