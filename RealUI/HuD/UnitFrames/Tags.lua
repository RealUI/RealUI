local _, private = ...

-- Libs --
local oUF = private.oUF
if not oUF then
    _G.print("|cffff0000[RealUI Tags] ERROR: private.oUF is nil — tags will not register|r")
    return
end
local tags = oUF.Tags
if not tags then
    _G.print("|cffff0000[RealUI Tags] ERROR: oUF.Tags is nil — tags will not register|r")
    return
end
local Color = _G.Aurora.Color

-- RealUI --
local RealUI = private.RealUI

local UnitFrames = RealUI:GetModule("UnitFrames")

-- Abbreviation config: hardened for 12.0.5 precondition changes
-- AbbreviateNumbers accepts secret values natively (no string conversion needed)
--
-- Strategy (in priority order):
--   1. AbbreviatedNumberFormatter (new 12.0.5+ ScriptObject API)
--   2. CreateAbbreviateConfig (legacy path, pcall-guarded)
--   3. AbbreviateNumbers with nil abbrevData (Blizzard default formatting)
--   4. Pure-Lua fallback (if AbbreviateNumbers itself is unavailable)

local abbrevBreakpoints = {
    { breakpoint = 1e12, abbreviation = "B", significandDivisor = 1e10, fractionDivisor = 100, abbreviationIsGlobal = false },
    { breakpoint = 1e11, abbreviation = "B", significandDivisor = 1e9,  fractionDivisor = 1,   abbreviationIsGlobal = false },
    { breakpoint = 1e10, abbreviation = "B", significandDivisor = 1e8,  fractionDivisor = 10,  abbreviationIsGlobal = false },
    { breakpoint = 1e9,  abbreviation = "B", significandDivisor = 1e7,  fractionDivisor = 100, abbreviationIsGlobal = false },
    { breakpoint = 1e8,  abbreviation = "M", significandDivisor = 1e6,  fractionDivisor = 1,   abbreviationIsGlobal = false },
    { breakpoint = 1e7,  abbreviation = "M", significandDivisor = 1e5,  fractionDivisor = 10,  abbreviationIsGlobal = false },
    { breakpoint = 1e6,  abbreviation = "M", significandDivisor = 1e4,  fractionDivisor = 100, abbreviationIsGlobal = false },
    { breakpoint = 1e5,  abbreviation = "K", significandDivisor = 1000, fractionDivisor = 1,   abbreviationIsGlobal = false },
    { breakpoint = 1e4,  abbreviation = "K", significandDivisor = 100,  fractionDivisor = 10,  abbreviationIsGlobal = false },
}

-- Path 1: Try AbbreviatedNumberFormatter (12.0.5+)
local abbrevFormatter
if _G.C_StringUtil and _G.C_StringUtil.CreateAbbreviatedNumberFormatter then
    local ok, formatter = pcall(_G.C_StringUtil.CreateAbbreviatedNumberFormatter)
    if ok and formatter then
        local setOk = pcall(formatter.SetBreakpoints, formatter, abbrevBreakpoints)
        if setOk then
            abbrevFormatter = formatter
        else
            -- Custom breakpoints rejected; reset to locale defaults
            pcall(formatter.ResetBreakpoints, formatter)
            abbrevFormatter = formatter
            _G.print("|cffffff00[RealUI Tags] Custom breakpoints rejected by 12.0.5 validation, using locale defaults|r")
        end
    end
end

-- Path 2: Try CreateAbbreviateConfig (legacy, pcall-guarded)
local abbrevData
if not abbrevFormatter then
    if _G.CreateAbbreviateConfig then
        local ok, config = pcall(_G.CreateAbbreviateConfig, abbrevBreakpoints)
        if ok and config then
            abbrevData = { breakpointData = abbrevBreakpoints, config = config }
        else
            _G.print("|cffffff00[RealUI Tags] CreateAbbreviateConfig failed, falling back to default formatting|r")
        end
    end
end

-- Path 4: Pure-Lua fallback for when AbbreviateNumbers is unavailable
local function luaAbbreviate(value)
    if value >= 1e10 then
        return _G.string.format("%.1fB", value / 1e9)
    elseif value >= 1e9 then
        return _G.string.format("%.2fB", value / 1e9)
    elseif value >= 1e7 then
        return _G.string.format("%.1fM", value / 1e6)
    elseif value >= 1e6 then
        return _G.string.format("%.2fM", value / 1e6)
    elseif value >= 1e5 then
        return _G.string.format("%dK", value / 1e3)
    elseif value >= 1e4 then
        return _G.string.format("%.1fK", value / 1e3)
    else
        return _G.tostring(value)
    end
end

-- Unified abbreviation function used by health/power tags and RealUI_CombatText
local function AbbreviateValue(value)
    -- Secret values must go through Blizzard APIs (they handle display restrictions)
    if _G.issecretvalue and _G.issecretvalue(value) then
        if _G.AbbreviateNumbers then
            -- Prefer formatter path for secrets too
            if abbrevFormatter then
                local ok, result = pcall(_G.AbbreviateNumbers, value, abbrevFormatter)
                if ok then return result end
            end
            return _G.AbbreviateNumbers(value, abbrevData)
        end
        -- Cannot format secret values without AbbreviateNumbers
        return "?"
    end
    -- Non-secret: prefer formatter, then legacy, then Lua fallback
    if abbrevFormatter then
        local ok, result = pcall(_G.AbbreviateNumbers, value, abbrevFormatter)
        if ok then return result end
    end
    if abbrevData and _G.AbbreviateNumbers then
        return _G.AbbreviateNumbers(value, abbrevData)
    end
    if _G.AbbreviateNumbers then
        return _G.AbbreviateNumbers(value)
    end
    return luaAbbreviate(value)
end
RealUI.AbbreviateValue = AbbreviateValue

----------------------------------
------ Tag String Composers ------
----------------------------------
function UnitFrames.GetHealthTagString(statusText)
    if statusText == "perc" or statusText == "smart" then
        return "[realui:healthcolor][realui:healthPercent<$%]"
    elseif statusText == "value" or statusText == "abs" then
        return "[realui:healthcolor][realui:healthValue]"
    elseif statusText == "both" then
        return "[realui:healthcolor][realui:healthPercent<$%] - [realui:healthcolor][realui:healthValue]"
    end
    -- Fallback to percentage if unknown statusText
    return "[realui:healthcolor][realui:healthPercent<$%]"
end

function UnitFrames.GetPowerTagString(statusText, powerType)
    local tc = UnitFrames.db and UnitFrames.db.profile.misc.textColors
    local colorTag = (tc and tc.power) and "[realui:customPowerColor]" or "[powercolor]"
    if powerType ~= "MANA" then
        return colorTag .. "[realui:powerValue]"
    end
    if statusText == "perc" or statusText == "smart" then
        return colorTag .. "[realui:powerPercent<$%]"
    elseif statusText == "value" or statusText == "abs" then
        return colorTag .. "[realui:powerValue]"
    elseif statusText == "both" then
        return colorTag .. "[realui:powerPercent<$%] - " .. colorTag .. "[realui:powerValue]"
    end
    -- Fallback to percentage if unknown statusText
    return colorTag .. "[realui:powerPercent<$%]"
end

------------------
------ Tags ------
------------------

-- Health Color
tags.Methods["realui:healthcolor"] = function(unit)
    if _G.UnitIsDead(unit) or _G.UnitIsGhost(unit) or not _G.UnitIsConnected(unit) then
        return "|cff3f3f3f"
    end
    local c = UnitFrames.db.profile.misc.textColors and UnitFrames.db.profile.misc.textColors.health
    if c then
        return ("|cff%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255)
    end
    return ("|c%s"):format(RealUI.GetColorString(oUF.colors.health))
end
tags.Events["realui:healthcolor"] = "UNIT_HEALTH UNIT_MAXHEALTH UNIT_CONNECTION"

-- Health Percent
tags.Methods["realui:healthPercent"] = function(unit)
    if _G.UnitIsDead(unit) or _G.UnitIsGhost(unit) or not _G.UnitIsConnected(unit) then
        return "0"
    end
    return _G.string.format('%d', _G.UnitHealthPercent(unit, true, _G.CurveConstants.ScaleTo100))
end
tags.Events["realui:healthPercent"] = "UNIT_HEALTH UNIT_MAXHEALTH UNIT_TARGETABLE_CHANGED"

-- Health Absolute Value
tags.Methods["realui:healthValue"] = function(unit)
    if _G.UnitIsDead(unit) or _G.UnitIsGhost(unit) or not _G.UnitIsConnected(unit) then
        return "0"
    end
    return AbbreviateValue(_G.UnitHealth(unit))
end
tags.Events["realui:healthValue"] = "UNIT_HEALTH UNIT_MAXHEALTH UNIT_TARGETABLE_CHANGED"

-- Power Percent
tags.Methods["realui:powerPercent"] = function(unit)
    if _G.UnitIsDead(unit) or _G.UnitIsGhost(unit) or not _G.UnitIsConnected(unit) then
        return "0"
    end
    local powerType = _G.UnitPowerType(unit)
    return _G.string.format('%d', _G.UnitPowerPercent(unit, powerType, true, _G.CurveConstants.ScaleTo100))
end
tags.Events["realui:powerPercent"] = "UNIT_POWER_FREQUENT UNIT_MAXPOWER UNIT_DISPLAYPOWER UNIT_TARGETABLE_CHANGED"

-- Power Absolute Value
tags.Methods["realui:powerValue"] = function(unit)
    if _G.UnitIsDead(unit) or _G.UnitIsGhost(unit) or not _G.UnitIsConnected(unit) then
        return "0"
    end
    return AbbreviateValue(_G.UnitPower(unit))
end
tags.Events["realui:powerValue"] = "UNIT_POWER_FREQUENT UNIT_MAXPOWER UNIT_DISPLAYPOWER UNIT_TARGETABLE_CHANGED"

-- Custom Power Color (uses custom textColors.power if set, otherwise delegates to powercolor)
tags.Methods["realui:customPowerColor"] = function(unit)
    local c = UnitFrames.db.profile.misc.textColors and UnitFrames.db.profile.misc.textColors.power
    if c then
        return ("|cff%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255)
    end
    return tags.Methods["powercolor"](unit)
end
tags.Events["realui:customPowerColor"] = "UNIT_POWER_FREQUENT UNIT_DISPLAYPOWER"

-- Name
-- On Forever, UnitName's second return is the Camelot surname, not the realm.
-- Target and focus show it, joined the way Blizzard's NameUtil does; the
-- smaller frames and raid cells keep the first name. Truncation below still
-- applies to the joined string.
local SURNAME_UNITS = {target = true, focus = true}
local function AppendSurname(name, surname)
    if not surname or _G.issecretvalue(name) or _G.issecretvalue(surname) or surname == "" then
        return name
    end
    local consts = _G.Constants.CharacterNameSeparatorConsts
    local separator = consts and consts.CHARACTERNAME_SURNAME_SEPARATOR or " "
    return name .. separator .. surname
end

tags.Methods["realui:name"] = function(unit)
    local name, surname = _G.UnitName(unit)
    name = name or ""
    local unitTag = unit:match("^(%w-)%d") or unit
    if RealUI.isForever and SURNAME_UNITS[unitTag] then
        name = AppendSurname(name, surname)
    end
    if not _G.issecretvalue(name) then
        local maxLen = UnitFrames[unitTag] and UnitFrames[unitTag].nameLength
        if maxLen and #name > maxLen then
            name = name:sub(1, maxLen) .. "..."
        end
    end
    local nameColor = "|cffffffff"
    if _G.UnitIsDead(unit) or _G.UnitIsGhost(unit) or not _G.UnitIsConnected(unit) then
        nameColor = "|cff3f3f3f"
    else
        local nameColorSetting = UnitFrames.db.profile.misc.textColors and UnitFrames.db.profile.misc.textColors.name
        if nameColorSetting then
            nameColor = ("|cff%02x%02x%02x"):format(nameColorSetting[1] * 255, nameColorSetting[2] * 255, nameColorSetting[3] * 255)
        elseif UnitFrames.db.profile.overlay.classColorNames then
            -- Only units with a class: for a classless arenaN (arena prep)
            -- oUF's raidcolor falls back to GetArenaOpponentSpec, which 12.1.5
            -- returns as a secret, and truth-tests it.
            local _, class = _G.UnitClass(unit)
            if class ~= nil then
                nameColor = tags.Methods.raidcolor(unit) or nameColor
            end
        end
    end
    return ("%s%s|r"):format(nameColor, name)
end
tags.Events["realui:name"] = "UNIT_NAME_UPDATE"

-- Level
tags.Methods["realui:level"] = function(unit, realUnit)
    local level = tags.Methods.level(unit, realUnit)
    if level == "??" then
        return ("|cff%02x%02x%02x%s|r"):format(255, 0, 0, level)
    end
    local color = RealUI.GetCreatureDifficultyColor(level)
    return ("|cff%02x%02x%02x%s|r"):format(color.r * 255, color.g * 255, color.b * 255, level)
end
tags.Events["realui:level"] = "UNIT_LEVEL PLAYER_LEVEL_UP"

-- Raid group (B380): "G6" on the player frame. oUF's [group] gives the
-- subgroup from GetRaidRosterInfo, nothing outside a raid; it guards
-- UnitIsUnit with C_Secrets.CanCompareUnitTokens. The "G" is joined here, not
-- with oUF's "$>" prefix, which hands the value to C_StringUtil.WrapString as
-- a string and [group] returns a number. GROUP_ROSTER_UPDATE is one of oUF's
-- unitless tag events, so a move between groups updates it.
tags.Methods["realui:group"] = function(unit)
    local group = tags.Methods.group(unit)
    if group then
        return "G" .. group
    end
end
tags.Events["realui:group"] = "GROUP_ROSTER_UPDATE"

-- PvP Timer
tags.Methods["realui:pvptimer"] = function()
    if not _G.IsPVPTimerRunning() then return "" end
    return _G.SecondsToClock(_G.math.floor(_G.GetPVPTimer() / 1000))
end
tags.Events["realui:pvptimer"] = "UNIT_FACTION PLAYER_FLAGS_CHANGED"

-- Colored Threat Percent
tags.Methods["realui:threat"] = function(unit)
    local color = tags.Methods["threatcolor"](unit)
    local isTanking, _, _, percentage = _G.UnitDetailedThreatSituation("player", "target")
    if percentage and not _G.UnitIsDeadOrGhost(unit) then
        if isTanking then
            percentage = _G.UnitThreatPercentageOfLead("player", "target")
        end
        if percentage and percentage ~= 0 then
            return ("%s%1.0f%%|r"):format(color, percentage)
        end
    end
end
tags.Events["realui:threat"] = "UNIT_THREAT_SITUATION_UPDATE UNIT_THREAT_LIST_UPDATE"

-- Range
local rangeColors = {
    [5] = Color.green,
    [30] = Color.yellow,
    [35] = Color.yellow,
    [40] = Color.orange,
    [50] = Color.red,
    [100] = Color.red,
}

local rangeCheck
do
    local ok, lib = _G.pcall(_G.LibStub, "LibRangeCheck-3.0")
    if ok then rangeCheck = lib end
end
tags.Methods["realui:range"] = function()
    if not rangeCheck then return end
    local _, maxRange = rangeCheck:GetRange("target")
    if maxRange and not _G.UnitIsUnit("target", "player") then
        local section
        if maxRange <= 5 then section = 5
        elseif maxRange <= 30 then section = 30
        elseif maxRange <= 35 then section = 35
        elseif maxRange <= 40 then section = 40
        elseif maxRange <= 50 then section = 50
        else section = 100
        end
        local color = rangeColors[section]
        if color and color.colorStr then
            return ("|c%s%d|r"):format(color.colorStr, maxRange)
        end
    end
end

-- B58: resolve a possibly-secret boolean without throwing. Secret booleans
-- throw on truth tests, and a pcall-caught throw still writes a taint.log
-- entry — issecretvalue answers without either. nil = inaccessible/unknown.
local function PlainBool(fn, unit)
    local value = fn(unit)
    if value == nil or (_G.issecretvalue and _G.issecretvalue(value)) then
        return nil
    end
    return value and true or false
end

-- Raid cell name: NOT class-colored (the bar behind it already is — colored text
-- on same-colored fill is unreadable). White via the fontstring; grey when dead,
-- ghost, or offline. Truncation is left to the fontstring's width clipping
-- (auto-ellipsis), which is UTF-8 safe. Status booleans secret-checked, no pcall.
tags.Methods["realui:raidname"] = function(unit)
    local name = _G.UnitName(unit) or ""
    if _G.issecretvalue(name) then return name end
    if PlainBool(_G.UnitIsDeadOrGhost, unit)
        or PlainBool(_G.UnitIsConnected, unit) == false then
        return ("|cff8f8f8f%s|r"):format(name)
    end
    return name
end
tags.Events["realui:raidname"] = "UNIT_NAME_UPDATE UNIT_CONNECTION UNIT_FLAGS"

-- Raid cell top text: status override chain (charmed > feign > offline > dead >
-- vehicle), else health deficit. All combat reads can return secrets: booleans
-- throw on truth tests, deficit math throws on secret health. B58: guarded
-- with issecretvalue pre-checks instead of pcall — a caught throw still
-- writes a taint.log entry, and these two sites alone produced ~350 of them
-- in one 8-minute log, swamping other investigations. While health is secret
-- the deficit shows as a missing percent (SecretDeficitText). Of the status
-- chain only UnitIsCharmed can be secret; that case is a separate CHARMED
-- fontstring in Groups/Raid.lua, so the skip below is intended.
-- B58: missing health as a percent (health remaining 0..1 -> 100..0), for the
-- secret path of raidtop below. Built lazily: CurveUtil may load after us.
local missingPercentCurve
local function SecretDeficitText(unit)
    local StringUtil = _G.C_StringUtil
    if not (_G.UnitHealthPercent and _G.C_CurveUtil and StringUtil
        and StringUtil.TruncateWhenZero and StringUtil.WrapString) then
        return
    end
    if not missingPercentCurve then
        missingPercentCurve = _G.C_CurveUtil.CreateCurve()
        missingPercentCurve:SetType(_G.Enum.LuaCurveType.Linear)
        missingPercentCurve:AddPoint(0, 100)
        missingPercentCurve:AddPoint(1, 0)
    end
    -- The engine evaluates the curve; TruncateWhenZero gives "" at full health
    -- (or under 1% missing) and WrapString keeps "" empty, so no Lua test on a
    -- secret is needed. A percent, not the abbreviated value: TruncateWhenZero
    -- prints whole integers, and a 6-7 digit deficit does not fit a raid cell.
    return StringUtil.WrapString(
        StringUtil.TruncateWhenZero(_G.UnitHealthPercent(unit, true, missingPercentCurve)), "-", "%")
end

tags.Methods["realui:raidtop"] = function(unit)
    if PlainBool(_G.UnitIsCharmed, unit) then return "|cffff33ffCHARMED|r" end
    if PlainBool(_G.UnitIsFeignDeath, unit) then return "|cffcccc33FEIGN|r" end
    if PlainBool(_G.UnitIsConnected, unit) == false then return "|cff8f8f8fOFFLINE|r" end
    if PlainBool(_G.UnitIsDeadOrGhost, unit) then return "|cff8f8f8fDEAD|r" end
    if _G.UnitInVehicle and PlainBool(_G.UnitInVehicle, unit) then return "|cff33ccffVEHICLE|r" end
    -- AFK was a Grid2 status (yellow); it went with the de-bundling.
    if PlainBool(_G.UnitIsAFK, unit) then return "|cffffff00AFK|r" end

    local max, cur = _G.UnitHealthMax(unit), _G.UnitHealth(unit)
    if _G.issecretvalue and (_G.issecretvalue(max) or _G.issecretvalue(cur)) then
        return SecretDeficitText(unit)
    end
    if not (max and cur) then return end
    local missing = max - cur
    if missing <= 0 then return end
    if missing >= 1000 then
        return ("-%.1fk"):format(missing / 1000)
    end
    return ("-%d"):format(missing)
end
tags.Events["realui:raidtop"] = "UNIT_HEALTH UNIT_MAXHEALTH UNIT_CONNECTION UNIT_FLAGS PLAYER_FLAGS_CHANGED UNIT_ENTERED_VEHICLE UNIT_EXITED_VEHICLE"

-- Diagnostic: confirm tags registered
if tags.Methods["realui:healthValue"] then
    _G.print("|cff00ff00[RealUI Tags] All tags registered successfully|r")
else
    _G.print("|cffff0000[RealUI Tags] ERROR: tags.Methods['realui:healthValue'] is nil after registration|r")
end

