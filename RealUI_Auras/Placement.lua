-- Placement.lua: where the player's own buffs and debuffs are drawn, and the
-- fade of Blizzard's two frames (spec aura-setup-review, tasks 5.1 and 5.2;
-- AS-D1 a, AS-D2 b, AS-D18 b).
--
--   "hud"     RealUI_Auras draws playerDebuffs and playerBuffs above the player
--             frame, and Blizzard's BuffFrame and DebuffFrame are faded, each
--             while its own row exists.
--   "corner"  no player row; Blizzard's frames draw the player's auras at the
--             top right, at full alpha. Absent means corner: an existing
--             install is on corner after the update (AS-D8 a).
--
-- The value is RealUI_AurasDB.profile.placement. RealUI_Auras has one profile
-- for every character, so it holds for the whole account. No Edit Mode layout
-- is read or written for it (Requirement 5.5, 11.5).
--
-- THE FADE is UpdateFade below. It is the only RealUI code that calls a method
-- on _G.BuffFrame or _G.DebuffFrame: SetAlpha, and GetAlpha as a read in
-- CheckFade (Requirement 6.1). It writes no field on either frame and keeps what it
-- applied in the locals of this file (objective-tracker-taint.md rule 1); it
-- hooks nothing on them and replaces nothing (rules 6, 8). It runs in
-- RealUI_Auras' own executions (its events, the options, the queue) or in an
-- EventRegistry callback that Blizzard triggers after its Edit Mode work and
-- that securecallfunction isolates (rule 9).
--
-- Who calls it (design.md, "Placement and Blizzard's frames"):
--   * Core.lua's Flush, after the rows were built or retired: at login after
--     REALUI_UNITFRAMES_SPAWNED, after Placement.Set, when the UnitFrames
--     module goes off, and from OnDisable (all through the queue).
--   * "EditMode.Enter" (alpha 1, so the frames can be seen and moved) and
--     "EditMode.Exit" (back to the wanted alpha).
--   * PLAYER_ENTERING_WORLD: CheckFade compares and re-applies.
--   * PLAYER_REGEN_ENABLED, for a change asked for in combat.

local AurasAddon = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Auras")
local Placement = {}
AurasAddon.Placement = Placement

local PLAYER_ROWS = { "playerDebuffs", "playerBuffs" }

-- Each of Blizzard's frames is faded for its own row (review finding 1, step
-- 11): BuffFrame stands in for playerBuffs, DebuffFrame for playerDebuffs, so
-- with one row switched off its kind stays in Blizzard's frame and the other
-- kind is not drawn twice.
local FADES = {
    { frameName = "BuffFrame", rowKey = "playerBuffs" },
    { frameName = "DebuffFrame", rowKey = "playerDebuffs" },
}

-- What the fade last applied, per frame. A frame's alpha is not saved, so
-- every load starts with Blizzard's 1 (Requirement 6.3).
local appliedAlpha = { BuffFrame = 1, DebuffFrame = 1 }
-- A change was asked for in combat and waits for PLAYER_REGEN_ENABLED, until
-- CHECKPOINT P shows whether SetAlpha on these frames is allowed in combat.
local pendingFade = false
-- Edit Mode is open (between "EditMode.Enter" and "EditMode.Exit").
local editModeOpen = false

local function Print(text)
    _G.print("|cff30d0ffRealUI Auras|r: " .. text)
end

local function Debug(...)
    local RealUI = _G.RealUI
    if RealUI and RealUI.Debug then
        RealUI.Debug("RealUI_Auras", ...)
    end
end

---------------------------------------------------------------------------
-- The value (5.1)
---------------------------------------------------------------------------

--- "hud" or "corner". Absent, or anything else, reads as corner.
function Placement.Get()
    local db = AurasAddon.db
    local value = db and db.profile.placement
    return value == "hud" and "hud" or "corner"
end

--- Set the placement and apply it: build or retire the player rows, then the
--- fade. No reload. In combat the value is stored and the rest waits for the
--- end of combat, with one chat line (review finding 2): the rows are children
--- of the secure player frame, so they are built and retired out of combat
--- only, by the queue in Core.lua, and the fade follows them there. A caller
--- that counts a returned Set as applied (the new-defaults dialog, the
--- wizard) is then right.
--- @return true when the value was set (applied now, or when combat ends)
function Placement.Set(value)
    if value ~= "hud" and value ~= "corner" then return false end
    AurasAddon.db.profile.placement = value
    -- Both player rows; playerBuffs also follows playerDebuffs when it hangs
    -- off it (Rows.Refresh). Flush ends in UpdateFade. In combat both requests
    -- are queued; Rows.IsWanted reads the stored value when they run.
    local now = true
    for _, rowKey in _G.ipairs(PLAYER_ROWS) do
        now = AurasAddon:RequestRefresh(rowKey) and now
    end
    if not now and _G.InCombatLockdown() then
        Print("where your buffs and debuffs are shown changes when combat ends.")
    end
    return true
end

---------------------------------------------------------------------------
-- The fade (5.2)
---------------------------------------------------------------------------

--- The alpha one of Blizzard's frames should have now: 0 while RealUI_Auras
--- is active, the placement is "hud", Edit Mode is closed and that frame's own
--- player row exists (Requirement 6.3, per frame since review finding 1);
--- 1 at every other moment.
--- @param rowKey "playerBuffs" (BuffFrame) or "playerDebuffs" (DebuffFrame)
function Placement.GetWantedAlpha(rowKey)
    if editModeOpen then return 1 end
    if Placement.Get() ~= "hud" then return 1 end
    if not AurasAddon:IsActive() then return 1 end
    local Rows = AurasAddon.Rows
    if not (Rows and Rows.HasLiveRow(rowKey)) then return 1 end
    return 0
end

--- Apply each frame's wanted alpha, when it differs from what was applied
--- last. In combat the change waits for PLAYER_REGEN_ENABLED.
--- @return true when both frames are at their wanted alpha now
function Placement.UpdateFade()
    local inCombat = _G.InCombatLockdown()
    local allDone = true
    for _, fade in _G.ipairs(FADES) do
        local wanted = Placement.GetWantedAlpha(fade.rowKey)
        if wanted ~= appliedAlpha[fade.frameName] then
            if inCombat then
                allDone = false
            else
                local frame = _G[fade.frameName]
                if frame then frame:SetAlpha(wanted) end
                appliedAlpha[fade.frameName] = wanted
                Debug("fade", fade.frameName, wanted)
            end
        end
    end
    pendingFade = not allDone
    return allDone
end

--- After a loading screen: the frames should be where the fade left them.
--- From source nothing in Blizzard's code sets their alpha (indices 1 and 2
--- have no Opacity setting); if something did, it is put back while the fade
--- is in charge of that frame (alpha 0) and logged either way. At alpha 1 a
--- frame is Blizzard's and is not touched.
function Placement.CheckFade()
    for _, fade in _G.ipairs(FADES) do
        local frame = _G[fade.frameName]
        local applied = appliedAlpha[fade.frameName]
        if frame then
            local alpha = frame:GetAlpha()
            if _G.type(alpha) == "number" and not _G.issecretvalue(alpha)
                and _G.math.abs(alpha - applied) > 0.01 then
                Debug("fade:", fade.frameName, "alpha", alpha, "found after a loading screen, applied", applied)
                if applied == 0 then
                    -- Forget what was applied so UpdateFade sets it again.
                    appliedAlpha[fade.frameName] = alpha
                end
            end
        end
    end
    return Placement.UpdateFade()
end

--- PLAYER_REGEN_ENABLED: a change asked for in combat.
function Placement.OnCombatEnded()
    if pendingFade then
        Placement.UpdateFade()
    end
end

local function OnEditModeEnter()
    editModeOpen = true
    Placement.UpdateFade()
end

local function OnEditModeExit()
    editModeOpen = false
    Placement.UpdateFade()
end

function Placement.OnEnable()
    local registry = _G.EventRegistry
    if registry then
        registry:RegisterCallback("EditMode.Enter", OnEditModeEnter, Placement)
        registry:RegisterCallback("EditMode.Exit", OnEditModeExit, Placement)
    end
end

--- OnDisable: the callbacks go, and the frames go back to 1 (the rows are
--- retired by Core's OnDisable first; UpdateFade sees RealUI_Auras inactive).
function Placement.OnDisable()
    local registry = _G.EventRegistry
    if registry then
        registry:UnregisterCallback("EditMode.Enter", Placement)
        registry:UnregisterCallback("EditMode.Exit", Placement)
    end
    editModeOpen = false
    Placement.UpdateFade()
end

--- For the dev checks and the options: what the fade holds.
function Placement.GetState()
    return {
        placement = Placement.Get(),
        wantedBuff = Placement.GetWantedAlpha("playerBuffs"),
        wantedDebuff = Placement.GetWantedAlpha("playerDebuffs"),
        appliedBuff = appliedAlpha.BuffFrame,
        appliedDebuff = appliedAlpha.DebuffFrame,
        pending = pendingFade,
        editMode = editModeOpen,
    }
end
