local _, ns = ...
local oUF = ns.oUF

local LSM = LibStub("LibSharedMedia-3.0")

ns.FRAME_LEVEL = {
	GLOW = 0,
	BEHIND = 1,
	BASE = 2,
	BAR = 3,
	BAR_FILL = 4,
	BAR_ABSORB = 5,
	TEXT = 6,
	BORDER = 7,
	OVERLAY = 8,
}

local TEXTURE_NAME = "Blizzard Unit Frame"

LSM:Register("statusbar", TEXTURE_NAME, [[Interface\AddOns\oUF_Mania\Media\statusbar]])

local BLIZZARD_POWER_COLORS = {
	MANA = { 0.039, 0.553, 1 },
	RAGE = { 1, 0.217, 0.136 },
	FOCUS = { 1, 0.724, 0.378 },
	ENERGY = { 1, 1, 0.136 },
	RUNIC_POWER = { 0.124, 0.993, 1 },
	LUNAR_POWER = { 0.395, 0.486, 1 },
	MAELSTROM = { 0.248, 0.803, 0.934 },
	INSANITY = { 0.508, 0.178, 0.886 },
	FURY = { 1, 0.367, 1 },
	PAIN = { 0.853, 0.536, 0.017 },
	EBON_MIGHT = { 0.961, 0.554, 0.263 },
}

oUF.colors.health = oUF:CreateColor(0.56, 1, 0.154)

for token, color in next, BLIZZARD_POWER_COLORS do
	if oUF.colors.power[token] then
		oUF.colors.power[token]:SetRGB(unpack(color))
	end
end

local DEFAULT_PROFILE = "Default"

local KNOWN_ROOT_KEYS = {
	profiles = true,
	profileKeys = true,
}

local function PruneUnknownKeys()
	for key in pairs(oUF_ManiaDB) do
		if not KNOWN_ROOT_KEYS[key] then
			oUF_ManiaDB[key] = nil
		end
	end
end

local LEGACY_BAR_COLORS = {
	{ element = "healthbar", mode = "healthColorMode", color = "healthCustomColor" },
	{ element = "powerbar", mode = "powerColorMode" },
}

local function MigrateBarColors()
	local db = ns.db
	local units = { ns.ALL_KEY, unpack(ns.UNIT_KEYS) }
	local mode, color

	for _, legacy in ipairs(LEGACY_BAR_COLORS) do
		mode = db[legacy.mode]
		color = legacy.color and db[legacy.color]

		for _, unit in ipairs(units) do
			if mode then
				ns:SetElementColorMode(unit, legacy.element, mode)
			end

			if color then
				ns:SetElementColor(unit, legacy.element, unpack(color))
			end
		end

		db[legacy.mode] = nil

		if legacy.color then
			db[legacy.color] = nil
		end
	end
end

local function MigratePowerHeight()
	for _, stored in next, ns.db.units do
		if stored.power then
			stored.sizes = stored.sizes or {}
			stored.sizes.powerbar = stored.power
			stored.power = nil
		end
	end
end

local BACKGROUND_ELEMENTS = {
	"healthbar", "powerbar", "castbar", "classresource", "additionalpower", "swingtimer",
}

local function MigrateBackgroundAlpha()
	local db = ns.db
	local alpha = db.backgroundAlpha

	if not alpha then
		return
	end

	for _, unit in ipairs({ ns.ALL_KEY, unpack(ns.UNIT_KEYS) }) do
		for _, element in ipairs(BACKGROUND_ELEMENTS) do
			ns:SetElementBackgroundAlpha(unit, element, alpha)
		end
	end

	db.backgroundAlpha = nil
end

local function MigratePartyGrowth()
	local stored = ns.db.units.party

	if stored and stored.vertical ~= nil then
		stored.growth = stored.vertical and "DOWN" or "RIGHT"
		stored.vertical = nil
	end
end

function ns:OnLoad()
	oUF_ManiaDB = oUF_ManiaDB or {}
	oUF_ManiaDB.profiles = oUF_ManiaDB.profiles or {}
	oUF_ManiaDB.profileKeys = oUF_ManiaDB.profileKeys or {}
	PruneUnknownKeys()

	local charKey = ns:GetProfileKey()
	local profileName = oUF_ManiaDB.profileKeys[charKey] or DEFAULT_PROFILE

	oUF_ManiaDB.profileKeys[charKey] = profileName
	oUF_ManiaDB.profiles[profileName] = oUF_ManiaDB.profiles[profileName] or {}
	ns.db = oUF_ManiaDB.profiles[profileName]
	ns.db.units = ns.db.units or {}

	MigrateBarColors()
	MigratePowerHeight()
	MigrateBackgroundAlpha()
	MigratePartyGrowth()

	ns:RebuildTextElements()
	ns:SeedDefaultPriorityGroup()

	oUF:RegisterStyle("oUF_Mania", ns.Style)
	oUF:SetActiveStyle("oUF_Mania")
end

oUF:RegisterInitCallback(function(frame)
	ns:OnFrameInitialized(frame)
end)

local function DeferPixelGeometry()
	ns:DeferMethod(ns, "UpdatePixelGeometry")
end

function ns:OnLogin()
	LSM.RegisterCallback(ns, "LibSharedMedia_Registered", function(_, mediaType)
		if mediaType == "font" or mediaType == "statusbar" then
			ns:ApplyMedia()
		end
	end)

	ns:RegisterEvent("UI_SCALE_CHANGED", DeferPixelGeometry)
	ns:RegisterEvent("DISPLAY_SIZE_CHANGED", DeferPixelGeometry)
	ns:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED", ns.UpdatePower)
	ns:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED", ns.ApplyAuraRestriction)
	ns:ApplyHealerPowerEvents()
end

local INDICATOR_SIZE = 14
ns.INDICATOR_SIZE = INDICATOR_SIZE

local RESTING_SIZE = 20
ns.RESTING_SIZE = RESTING_SIZE

local OVERLAY_LEVEL = ns.FRAME_LEVEL.BORDER - ns.FRAME_LEVEL.BASE

local PREDICTION_ALPHA = 0.55

ns.Defaults = {
	iconSize = 12,
	fontSize = 12,
	fontOutline = "OUTLINE",
	fontSmooth = true,
	texture = TEXTURE_NAME,
	backgroundAlpha = 0.7,
	shadeSize = 4,

	units = {
		player = { width = 200, height = 46 },
		target = { width = 200, height = 46 },
		focus = { width = 160, height = 36 },
		targettarget = { width = 120, height = 28 },
		pet = { width = 120, height = 28 },
		party = { width = 150, height = 36, spacing = 6, growth = "DOWN" },
		boss = { width = 160, height = 36, spacing = 30 },
	},
	unitFallback = { width = 160, height = 36 },

	elements = {
		healthbar = { color = { 1, 1, 1 }, colorMode = { default = "blizzard" }, background = "black" },
		healthbarDispel = { hidden = { default = true } },
		powerbar = {
			size = { default = 10, min = 2 },
			color = { 1, 1, 1 },
			colorMode = { default = "blizzard" },
			background = "black",
		},
		auraDurationScale = { hidden = { default = true } },
		powerbarCost = { color = { 1, 0.82, 0 }, alpha = 0.8 },
		portrait = {
			anchor = { default = "LEFT", target = "RIGHT" },
			size = { default = 40 },
			hidden = { default = true },
		},
		portraitGap = { size = { default = 0 } },
		portraitMirror = { hidden = { default = true } },
		castbarIcon ={ anchor = { default = "LEFT", target = "RIGHT" }, size = { default = 16 } },
		castbarIconGap = { size = { default = 0 } },
		castbarShield = { anchor = { default = "LEFT", target = "RIGHT" }, size = { default = 16 } },
		castbarShieldGap = { size = { default = 0 } },
		healingPlayer = { color = { 0.25, 0.8, 0.3 }, alpha = PREDICTION_ALPHA },
		healingOther = { color = { 0.13, 0.5, 0.2 }, alpha = PREDICTION_ALPHA },
		damageAbsorb = { color = { 0.4, 0.68, 1 }, alpha = PREDICTION_ALPHA },
		healAbsorb = { color = { 0.8, 0.24, 0.24 }, alpha = PREDICTION_ALPHA },
		tempLoss = { color = { 0.25, 0.08, 0.08 }, alpha = 1 },
		name = {
			anchor = { default = "LEFT" },
			tag = { default = "[mania:difficulty][mania:smartlevel<$ ][mania:reset][name]", pet = "[name]",
				focus = "[name]", boss = "[name]", targettarget = "[name]" },
		},
		health = {
			anchor = { default = "RIGHT" },
			tag = { default = "[mania:curhp]" },
		},
		resting = {
			anchor = { default = "TOPLEFT" },
			offset = { 3, 8 },
			size = { default = RESTING_SIZE },
			level = OVERLAY_LEVEL,
		},
		leader = {
			anchor = { default = "TOPLEFT" },
			offset = { 22, 4 },
			size = { default = INDICATOR_SIZE },
			level = OVERLAY_LEVEL,
		},
		assistant = {
			anchor = { default = "TOPLEFT" },
			offset = { 36, 4 },
			size = { default = INDICATOR_SIZE },
			level = OVERLAY_LEVEL,
		},
		raidrole = {
			anchor = { default = "TOPLEFT" },
			offset = { 50, 4 },
			size = { default = INDICATOR_SIZE },
			level = OVERLAY_LEVEL,
		},
		raidtarget = {
			anchor = { default = "TOP" },
			offset = { 0, 5 },
			size = { default = 20 },
			level = OVERLAY_LEVEL,
		},
		combat = {
			anchor = { default = "BOTTOM" },
			offset = { 0, -2 },
			size = { default = 16, pet = 14, targettarget = 14 },
			level = OVERLAY_LEVEL,
			hidden = { default = false, party = true, boss = true },
		},
		phase = {
			anchor = { default = "CENTER" },
			offset = { 0, 0 },
			size = { default = 32, pet = 22, targettarget = 22 },
			level = OVERLAY_LEVEL,
		},
		grouprole = {
			anchor = { default = "LEFT" },
			offset = { -3, 0 },
			size = { default = INDICATOR_SIZE },
			level = OVERLAY_LEVEL,
		},
		quest = {
			anchor = { default = "RIGHT" },
			offset = { 6, 0 },
			size = { default = INDICATOR_SIZE },
			level = OVERLAY_LEVEL,
		},
		pvp = {
			anchor = { default = "TOPLEFT" },
			offset = { 0, 0 },
			size = { default = 12, min = 8 },
			layout = "tab",
			level = OVERLAY_LEVEL,
		},
		header = {
			hidden = { default = true },
			offset = { 0, 0 },
			size = { default = 16, min = 8 },
		},
		group = {
			hidden = { default = true },
			anchor = { default = "TOPRIGHT" },
			offset = { 0, 0 },
			size = { default = 11, min = 8 },
		},
		pvpclass = {
			anchor = { default = "BOTTOMRIGHT" },
			offset = { 0, -4 },
			size = { default = INDICATOR_SIZE },
			level = OVERLAY_LEVEL,
		},
		readycheck = {
			anchor = { default = "CENTER" },
			offset = { 0, 0 },
			size = { default = 32, targettarget = 18 },
			level = OVERLAY_LEVEL,
		},
		resurrect = {
			anchor = { default = "CENTER" },
			offset = { 0, 0 },
			size = { default = 32, pet = 22, targettarget = 22 },
			level = OVERLAY_LEVEL,
		},
		summon = {
			anchor = { default = "CENTER" },
			offset = { 0, 0 },
			size = { default = 32, pet = 22, targettarget = 22 },
			level = OVERLAY_LEVEL,
		},
		classresource = {
			size = { default = 10 },
			color = { 1, 1, 1 },
			colorMode = { default = "blizzard" },
			background = "black",
			placement = { default = "outside" },
			pixelSnap = { default = false },
			freePlacement = true,
			position = { 0, 240 },
		},
		classresourceWidth = { size = { default = 200 } },
		additionalpower = {
			size = { default = 8 },
			color = { 1, 1, 1 },
			colorMode = { default = "blizzard" },
			background = "black",
			placement = { default = "outside" },
			freePlacement = true,
			position = { 0, 224 },
		},
		additionalpowerWidth = { size = { default = 200 } },
		castbar = {
			size = { default = 16 },
			color = { 1, 1, 1 },
			colorMode = { default = "blizzard" },
			background = "black",
			placement = { default = "outside" },
			freePlacement = true,
			noInside = true,
			offset = { target = { 0, -25 } },
			position = { 0, 200 },
		},
		castbarWidth = { size = { default = 200 } },
		castbarUninterruptible = { color = { 0.7, 0.7, 0.7 } },
		swingtimer = {
			size = { default = 6 },
			background = "black",
			placement = { default = "outside" },
			freePlacement = true,
			noInside = true,
			above = true,
			position = { 0, 176 },
		},
		swingtimerWidth = { size = { default = 200 } },
		swingtimerCombat = { hidden = { default = true } },
		swingtimerTime = { hidden = { default = true } },
		swingtimerSeparate = { hidden = { default = true } },
		swingtimerGap = { size = { default = 6 } },
		swingtimerMainHand = { color = { 1, 0.82, 0 } },
		swingtimerOffHand = { color = { 1, 0.5, 0 } },
		swingtimerRanged = { color = { 0.4, 0.8, 1 } },
		threat = { size = { default = 8 }, color = { 1, 0, 0 }, alpha = 1 },
		threatBorder = { hidden = { default = true } },
		dispelTint = { hidden = { default = true } },
		dispelIcon = { hidden = { default = true } },
		dispelGlow = { hidden = { default = true } },
		dispelBorder = { hidden = { default = true } },
	},
}

ns.DISPEL_SECTION = "dispel"
ns.DISPEL_ELEMENTS = { "dispelTint", "dispelIcon", "dispelGlow", "dispelBorder" }

ns.ELEMENT_UNITS = {
	auras = { player = true, target = true, focus = true, pet = true, party = true, boss = true },
	castbar = { player = true, target = true, focus = true, boss = true },
	swingtimer = C_SwingTimer and { player = true } or {},
	classresource = { player = true },
	additionalpower = { player = true },
	resting = { player = true },
	readycheck = { player = true, target = true, targettarget = true, focus = true, party = true },
	leader = { player = true, target = true, targettarget = true, focus = true, party = true },
	assistant = { player = true, target = true, targettarget = true, focus = true, party = true },
	raidrole = { player = true, target = true, targettarget = true, focus = true, party = true },
	grouprole = { player = true, target = true, targettarget = true, focus = true, party = true },
	summon = { player = true, target = true, targettarget = true, focus = true, party = true },
	quest = { target = true, targettarget = true, focus = true, boss = true },
	dispel = { player = true, target = true, focus = true, pet = true, party = true },
}

ns.PREVIEWABLE = {
	auras = true,
	prediction = true,
	threat = true,
	dispel = true,
	resting = true,
	castbar = true,
	swingtimer = true,
	classresource = true,
	additionalpower = true,
	leader = true,
	assistant = true,
	raidrole = true,
	raidtarget = true,
	combat = true,
	phase = true,
	grouprole = true,
	quest = true,
	pvp = true,
	pvpclass = true,
	group = true,
	readycheck = true,
	resurrect = true,
	summon = true,
}
