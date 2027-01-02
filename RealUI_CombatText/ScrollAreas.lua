local _, private = ...

-- Lua Globals --
-- luacheck: globals tremove tinsert wipe

-- RealUI --
local RealUI = _G.RealUI
local FramePoint = RealUI:GetModule("FramePoint")

local L = RealUI.L
local CombatText = private.CombatText

local scrollAreas = {}
local function CreateScrollArea(scrollType, scrollDirection, label)
    local scrollSettings = CombatText.db.global[scrollType]

    local scrollArea = _G.CreateFrame("Frame", "CombatText_"..scrollType, _G.UIParent)
    scrollArea:SetSize(scrollSettings.size.x, scrollSettings.size.y)
    FramePoint:PositionFrame(CombatText, scrollArea, {"global", scrollType, "position"}, nil, label)
    scrollArea.scrollType = scrollType
    scrollArea.direction = scrollDirection
    if scrollDirection == "alt" then
        scrollArea.state = true
    end

    scrollAreas[scrollType] = scrollArea
    return scrollArea
end

function private.CreateScrollAreas()
    -- The type names are saved keys and stay. "outgoing" holds the damage you
    -- take (Events.lua), so the movers get labels of their own.
    CreateScrollArea("incoming", "down", L.CombatText_BoxIncoming)
    CreateScrollArea("outgoing", "up", L.CombatText_BoxOutgoing)
    CreateScrollArea("notification", "alt", L.CombatText_BoxNotification)
end

local function FormatAmount(eventInfo)
    local text = RealUI.AbbreviateValue(eventInfo.secretAmount)
    if eventInfo.reducedText then
        text = ("%s %s"):format(text, eventInfo.reducedText:format(RealUI.AbbreviateValue(eventInfo.reduced)))
    end
    if eventInfo.color then
        text = eventInfo.color:WrapTextInColorCode(text)
    end
    return text
end

function private.DisplayEvent(eventInfo)
    local text, isFormatted = eventInfo.string, true
    if not text then
        if not eventInfo.secretAmount then return end
        -- Retail 12.2.0 may refuse to build text from a hidden amount (B445)
        isFormatted, text = _G.pcall(FormatAmount, eventInfo)
    end

    local scrollArea = scrollAreas[eventInfo.scrollType]
    local scrollDirection = scrollArea.direction
    if scrollDirection == "alt" then
        scrollDirection = scrollArea.state and "up" or "down"
        scrollArea.state = not scrollArea.state
    end

    local scrollLine = private.GetScrollLine(eventInfo.scrollType, eventInfo.isSticky)
    scrollLine:AddToScrollArea(scrollArea, scrollDirection)
    if isFormatted then
        scrollLine:DisplayText(text, eventInfo.icon)
    else
        scrollLine:DisplayAmount(eventInfo.secretAmount, eventInfo.color, eventInfo.icon)
    end
end

local eventQueue = {}
_G.C_Timer.NewTicker(0.1, function( ... )
    if #eventQueue == 0 then return end

    private.DisplayEvent(tremove(eventQueue, 1))
end)

-- Summary categories: map messageType → broad category for flush summaries
local SUMMARY_CATEGORY = {
    DAMAGE = "damage", DAMAGE_CRIT = "damage",
    SPELL_DAMAGE = "damage", SPELL_DAMAGE_CRIT = "damage",
    DAMAGE_SHIELD = "damage", SPLIT_DAMAGE = "damage",

    HEAL = "healing", HEAL_CRIT = "healing",
    PERIODIC_HEAL = "healing", PERIODIC_HEAL_CRIT = "healing",
    HEAL_ABSORB = "healing", PERIODIC_HEAL_ABSORB = "healing",
    HEAL_CRIT_ABSORB = "healing", ABSORB_ADDED = "healing",

    MISS = "miss", DODGE = "miss", PARRY = "miss", EVADE = "miss",
    IMMUNE = "miss", DEFLECT = "miss", BLOCK = "miss",
    ABSORB = "miss", RESIST = "miss",
    SPELL_MISS = "miss", SPELL_DODGE = "miss", SPELL_PARRY = "miss",
    SPELL_EVADE = "miss", SPELL_IMMUNE = "miss", SPELL_DEFLECT = "miss",
    SPELL_REFLECT = "miss", SPELL_BLOCK = "miss",
    SPELL_ABSORB = "miss", SPELL_RESIST = "miss",
}

local CATEGORY_LABELS = {
    damage = "CombatText_SummaryCat_Damage",
    healing = "CombatText_SummaryCat_Healing",
    miss = "CombatText_SummaryCat_Miss",
}

local CATEGORY_SCROLL_TYPE = {
    damage = "outgoing",
    healing = "incoming",
    miss = "notification",
}

-- Per-category counters for flush summary (includes both queued and dropped events)
local summary = {}
local function trackEvent(eventInfo)
    local cat = eventInfo.messageType and SUMMARY_CATEGORY[eventInfo.messageType]
    if not cat then return end

    if not summary[cat] then
        summary[cat] = { hits = 0, crits = 0, color = nil }
    end
    local s = summary[cat]
    s.hits = s.hits + 1
    if eventInfo.isSticky then
        s.crits = s.crits + 1
    end
    if not s.color and eventInfo.color then
        s.color = eventInfo.color
    end
end

local MAX_QUEUE_SIZE = 30
local CATEGORY_ORDER = {"damage", "healing", "miss"}
local function emitSummary()
    for _, cat in _G.ipairs(CATEGORY_ORDER) do
        local s = summary[cat]
        if s and s.hits > 0 then
            local label = L[CATEGORY_LABELS[cat]]
            local text
            if s.crits > 0 then
                text = L["CombatText_Summary"]:format(label, s.hits, s.crits)
            else
                text = L["CombatText_SummaryNoCrit"]:format(label, s.hits)
            end
            if s.color then
                text = s.color:WrapTextInColorCode(text)
            end
            tinsert(eventQueue, {
                string = text,
                scrollType = CATEGORY_SCROLL_TYPE[cat],
            })
        end
    end
    wipe(summary)
end

function private.AddEvent(eventInfo)
    trackEvent(eventInfo)
    if #eventQueue >= MAX_QUEUE_SIZE then
        wipe(eventQueue)
        emitSummary()
    end
    tinsert(eventQueue, eventInfo)
end

function private.FlushQueues()
    wipe(eventQueue)
    emitSummary()
end
