local _, ns = ...
local oUF = ns.oUF

local issecretvalue = issecretvalue

local BREAKPOINTS = {
	{
		breakpoint = 1e12,
		abbreviation = "B",
		significandDivisor = 1e7,
		fractionDivisor = 100,
		abbreviationIsGlobal = false,
	},
	{
		breakpoint = 1e11,
		abbreviation = "B",
		significandDivisor = 1e9,
		fractionDivisor = 1,
		abbreviationIsGlobal = false,
	},
	{
		breakpoint = 1e10,
		abbreviation = "B",
		significandDivisor = 1e8,
		fractionDivisor = 10,
		abbreviationIsGlobal = false,
	},
	{
		breakpoint = 1e9,
		abbreviation = "B",
		significandDivisor = 1e7,
		fractionDivisor = 100,
		abbreviationIsGlobal = false,
	},
	{
		breakpoint = 1e8,
		abbreviation = "M",
		significandDivisor = 1e6,
		fractionDivisor = 1,
		abbreviationIsGlobal = false,
	},
	{
		breakpoint = 1e7,
		abbreviation = "M",
		significandDivisor = 1e5,
		fractionDivisor = 10,
		abbreviationIsGlobal = false,
	},
	{
		breakpoint = 1e6,
		abbreviation = "M",
		significandDivisor = 1e4,
		fractionDivisor = 100,
		abbreviationIsGlobal = false,
	},
	{
		breakpoint = 1e5,
		abbreviation = "K",
		significandDivisor = 1000,
		fractionDivisor = 1,
		abbreviationIsGlobal = false,
	},
	{
		breakpoint = 1e4,
		abbreviation = "K",
		significandDivisor = 100,
		fractionDivisor = 10,
		abbreviationIsGlobal = false,
	}
}

local options = { config = CreateAbbreviateConfig(BREAKPOINTS) }

local function FormatNumber(value)
	return AbbreviateNumbers(value, options)
end

ns.FormatNumber = FormatNumber

oUF.Tags.Methods["mania:curhp"] = function(unit)
	if not UnitIsConnected(unit) then
		return "Offline"
	end

	if UnitIsDead(unit) then
		return ""
	end

	if UnitIsGhost(unit) then
		return "Ghost"
	end

	return FormatNumber(UnitHealth(unit))
end

oUF.Tags.Events["mania:curhp"] = "UNIT_HEALTH UNIT_MAXHEALTH UNIT_CONNECTION"

oUF.Tags.Methods["mania:maxhp"] = function(unit)
	return FormatNumber(UnitHealthMax(unit))
end

oUF.Tags.Events["mania:maxhp"] = "UNIT_MAXHEALTH"

oUF.Tags.Methods["mania:curpp"] = function(unit)
	return FormatNumber(UnitPower(unit))
end

oUF.Tags.Events["mania:curpp"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER"

oUF.Tags.Methods["mania:maxpp"] = function(unit)
	return FormatNumber(UnitPowerMax(unit))
end

oUF.Tags.Events["mania:maxpp"] = "UNIT_MAXPOWER"

ns.RAID_MARKER_SHEET = [[Interface\AddOns\oUF_Mania\Media\ui-raidtargetingicons-small]]
local RAID_MARKER_COLUMNS = 4
ns.RESTING_SHEET = [[Interface\CharacterFrame\UI-StateIcon]]

function ns:GetIconTagSize()
	return ns.db.iconSize or ns.Defaults.iconSize
end

function ns:SetIconTagSize(size)
	ns.db.iconSize = size
	ns:UpdateTags()
end

oUF.Tags.Methods["mania:reset"] = function()
	return "|r"
end

local SmartLevel = oUF.Tags.Methods["smartlevel"]

oUF.Tags.Methods["mania:smartlevel"] = function(unit)
	if UnitClassification(unit) == "worldboss" then
		return "??"
	end

	if UnitEffectiveLevel(unit) >= (GetMaxPlayerLevel() or 0) then
		return ""
	end

	return SmartLevel(unit)
end

oUF.Tags.Events["mania:smartlevel"] = oUF.Tags.Events["smartlevel"]

oUF.Tags.Methods["mania:difficulty"] = function(unit)
	local color = GetDifficultyColor(C_PlayerInfo.GetContentDifficultyCreatureForPlayer(unit))
	return "|c" .. C_ColorUtil.GenerateTextColorCode(color)
end

oUF.Tags.Events["mania:difficulty"] = "UNIT_FACTION UNIT_LEVEL PLAYER_LEVEL_CHANGED"
oUF.Tags.SharedEvents.PLAYER_LEVEL_CHANGED = true

local latinNames = {}

local function Transliterate(name)
	if not (name and ns.db.transliterateNames) then
		return name
	end

	if issecretvalue(name) then
		return C_Intl.Transliterate(name, "Any-Latin; Latin-ASCII")
	end

	if not latinNames[name] then
		latinNames[name] = C_Intl.Transliterate(name, "Any-Latin; Latin-ASCII")
	end

	return latinNames[name]
end

oUF.Tags.Methods["mania:name"] = function(unit, realUnit)
	return Transliterate(UnitName(realUnit or unit))
end

oUF.Tags.Events["mania:name"] = oUF.Tags.Events["name"]

if ns:IsForever() then
	oUF.Tags.Methods["mania:firstname"] = function(unit, realUnit)
		return Transliterate(UnitNameUnmodified(realUnit or unit))
	end

	oUF.Tags.Events["mania:firstname"] = oUF.Tags.Events["name"]
end

local function Icon(atlas)
	return ns:CreateIconMarkup(atlas, ns:GetIconTagSize())
end

local function IconTag(name, event, Read)
	oUF.Tags.Methods["mania:" .. name] = function(unit)
		if issecretvalue(unit) then
			return ""
		end

		return Read(unit) or ""
	end

	oUF.Tags.Events["mania:" .. name] = event
end

local function ReadLeaderIcon(unit)
	if UnitIsGroupLeader(unit) then
		return Icon("UI-HUD-UnitFrame-Player-Group-LeaderIcon")
	end
end

local function ReadAssistantIcon(unit)
	if UnitIsGroupAssistant(unit) and not UnitIsGroupLeader(unit) then
		return Icon("UI-HUD-UnitFrame-Player-Group-GuideIcon")
	end
end

local function ReadRoleIcon(unit)
	local atlas = IsInGroup() and ns:GetRoleIcon(UnitGroupRolesAssigned(unit))

	if atlas then
		return Icon(atlas)
	end
end

local function ReadCombatIcon(unit)
	if UnitAffectingCombat(unit) then
		return Icon("UI-HUD-UnitFrame-Player-CombatIcon")
	end
end

local function ReadRestingIcon(unit)
	if unit == "player" and IsResting() then
		local size = ns:GetIconTagSize()
		return ("|T%s:%d:%d:0:0:64:64:0:32:0:27|t"):format(ns.RESTING_SHEET, size, size)
	end
end

local function ReadPvPIcon(unit)
	local isPvP = UnitIsPVP(unit)

	if issecretvalue(isPvP) or not isPvP then
		return
	end

	local atlas = ns:GetPvPIcon(UnitFactionGroup(unit))

	if atlas then
		return Icon(atlas)
	end
end

local function ReadQuestIcon(unit)
	if UnitIsQuestBoss(unit) then
		return Icon(ns:GetQuestIconStyle())
	end
end

local function ReadPhaseIcon(unit)
	local reason = UnitIsPlayer(unit) and UnitIsConnected(unit) and UnitPhaseReason(unit)

	if not issecretvalue(reason) and reason then
		return Icon("RaidFrame-Icon-Phasing")
	end
end

local function ReadResurrectIcon(unit)
	if UnitHasIncomingResurrection(unit) then
		return Icon("RaidFrame-Icon-Rez")
	end
end

local function ReadSummonIcon(unit)
	if C_IncomingSummon.HasIncomingSummon(unit) then
		return Icon("RaidFrame-Icon-SummonPending")
	end
end

local function ReadGhostIcon(unit)
	if UnitIsGhost(unit) then
		return Icon("Ghost")
	end
end

local function ReadDeadIcon(unit)
	if UnitIsDead(unit) then
		return Icon("Dead")
	end
end

local function ReadRaidTargetIcon(unit)
	local index = GetRaidTargetIndex(unit)

	if not index then
		return
	end

	local size = ns:GetIconTagSize()
	local column = (index - 1) % RAID_MARKER_COLUMNS
	local row = math.floor((index - 1) / RAID_MARKER_COLUMNS)
	local left = column * 32
	local top = row * 32

	return ("|T%s:%d:%d:0:0:128:128:%d:%d:%d:%d|t"):format(ns.RAID_MARKER_SHEET, size, size, left, left + 32, top, top + 32)
end

IconTag("leader", "UNIT_FLAGS PARTY_LEADER_CHANGED GROUP_ROSTER_UPDATE", ReadLeaderIcon)
IconTag("assistant", "GROUP_ROSTER_UPDATE", ReadAssistantIcon)
IconTag("role", "PLAYER_ROLES_ASSIGNED GROUP_ROSTER_UPDATE", ReadRoleIcon)
IconTag("combat", "UNIT_FLAGS", ReadCombatIcon)
IconTag("resting", "PLAYER_UPDATE_RESTING", ReadRestingIcon)
IconTag("pvp", "UNIT_FACTION", ReadPvPIcon)
IconTag("quest", "UNIT_CLASSIFICATION_CHANGED", ReadQuestIcon)
IconTag("phase", "UNIT_PHASE UNIT_FLAGS UNIT_CTR_OPTIONS UNIT_CONNECTION", ReadPhaseIcon)
IconTag("resurrect", "INCOMING_RESURRECT_CHANGED", ReadResurrectIcon)
IconTag("summon", "INCOMING_SUMMON_CHANGED", ReadSummonIcon)
IconTag("raidtarget", "RAID_TARGET_UPDATE", ReadRaidTargetIcon)
IconTag("ghost", "UNIT_HEALTH UNIT_FLAGS", ReadGhostIcon)
IconTag("dead", "UNIT_HEALTH", ReadDeadIcon)
