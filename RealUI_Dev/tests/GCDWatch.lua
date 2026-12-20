local _, ns = ... -- luacheck: ignore

-- hud-bar-fill CHECKPOINT R.9: the player's GCD bar does not show with
-- "Show Global Cooldown" on. Live-session instrumentation, not a pass/fail
-- test.
--
--   /realdev gcdwatch  - for 20 s, logs each step of the GCD path: the
--                        player's spell successes, the global cooldown as
--                        oUF reads it, RealUI's PostCastGlobal (the window's
--                        end it sets), and every Show and Hide of the cast
--                        bar with its timer and alpha. Press a few instant
--                        abilities, in and out of combat, and paste the log.
--
-- It wraps the cast bar's PostCastGlobal for the 20 s and puts it back
-- after. Hide is hooked once (hooksecurefunc cannot be undone); the hook
-- prints only while a watch runs.

local GLOBAL_SPELL_ID = _G.WOW_PROJECT_ID == 18 and 1283885 or 61304 -- oUF castbar.lua:94
local WATCH_TIME = 20

local watching = false
local startTime = 0
local hooked = {}

local function Show(value)
    if _G.issecretvalue(value) then return "<secret>" end
    if type(value) == "number" then return ("%.2f"):format(value) end
    return _G.tostring(value)
end

-- A time relative to the watch's start; a secret is never tested or subtracted
local function Rel(value)
    if _G.issecretvalue(value) then return "<secret>" end
    if value == nil then return "nil" end
    return ("%.2f"):format(value - startTime)
end

local function Log(fmt, ...)
    _G.print(("|cff00ccff[GCDWatch]|r %5.2f "):format(_G.GetTime() - startTime) .. fmt:format(...))
end

local function BarState(castbar)
    local state = castbar._ruiState or {}
    return ("shown %s, visible %s, alpha %s, timer %s, casting %s, channeling %s, hold %s, gcdEnd %s"):format(
        Show(castbar:IsShown()), Show(castbar:IsVisible()), Show(castbar:GetAlpha()),
        Show(castbar:GetTimerDuration() ~= nil), Show(state.casting), Show(state.channeling),
        Show(state.holdTime), Rel(state.gcdEnd))
end

function ns.commands:gcdwatch()
    local frame = _G.RealUIPlayerFrame
    local castbar = frame and frame.Castbar
    if not castbar then
        _G.print("|cffff0000[GCDWatch]|r no RealUIPlayerFrame.Castbar")
        return
    end
    if watching then
        _G.print("|cffff0000[GCDWatch]|r already watching")
        return
    end
    watching, startTime = true, _G.GetTime()

    Log("start: showGlobalCooldown %s, PostCastGlobal %s, SUCCEEDED registered %s",
        Show(castbar.showGlobalCooldown), Show(castbar.PostCastGlobal ~= nil),
        Show(frame:IsEventRegistered("UNIT_SPELLCAST_SUCCEEDED")))
    Log("bar: %s", BarState(castbar))

    if not hooked[castbar] then
        hooked[castbar] = true
        _G.hooksecurefunc(castbar, "Show", function(bar)
            if watching then Log("Show: %s", BarState(bar)) end
        end)
        _G.hooksecurefunc(castbar, "Hide", function(bar)
            if watching then Log("Hide: %s", BarState(bar)) end
        end)
    end

    local original = castbar.PostCastGlobal
    if original then
        castbar.PostCastGlobal = function(bar, unit, spellID, cooldownInfo, duration)
            Log("PostCastGlobal in: %s", BarState(bar))
            original(bar, unit, spellID, cooldownInfo, duration)
            Log("PostCastGlobal out: %s", BarState(bar))
        end
    end

    local events = _G.CreateFrame("Frame")
    events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    events:SetScript("OnEvent", function(_, _, _, _, spellID)
        local info = _G.C_Spell.GetSpellCooldown(GLOBAL_SPELL_ID)
        Log("SUCCEEDED spell %s: GCD isOnGCD %s, start %s, duration %s; bar %s", Show(spellID),
            Show(info and info.isOnGCD), Rel(info and info.startTime),
            Show(info and info.duration), BarState(castbar))
    end)

    _G.C_Timer.After(WATCH_TIME, function()
        events:UnregisterAllEvents()
        if original then castbar.PostCastGlobal = original end
        watching = false
        Log("done")
    end)
end
