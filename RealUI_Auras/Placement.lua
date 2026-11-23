-- Placement.lua: where the player's own buffs and debuffs are drawn, and the
-- fade of Blizzard's two frames (spec aura-setup-review, tasks 5.1 and 5.2;
-- AS-D1 a, AS-D2 b, AS-D18 b).
--
--   "hud"     RealUI_Auras draws playerDebuffs and playerBuffs above the player
--             frame, and Blizzard's BuffFrame and DebuffFrame are faded.
--   "corner"  no player row; Blizzard's frames draw the player's auras at the
--             top right, at full alpha. Absent means corner: an existing
--             install is on corner after the update (AS-D8 a).
--
-- The value is RealUI_AurasDB.profile.placement. RealUI_Auras has one profile
-- for every character, so it holds for the whole account. No Edit Mode layout
-- is read or written for it (Requirement 5.5, 11.5).
--
-- THE FADE is UpdateFade below. It is the only RealUI code that calls a method
-- on _G.BuffFrame or _G.DebuffFrame, and the only method it calls is SetAlpha
-- (Requirement 6.1). It writes no field on either frame and keeps what it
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

-- What the fade last applied. A frame's alpha is not saved, so every load
-- starts with Blizzard's 1 (Requirement 6.3).
local appliedAlpha = 1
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
--- fade. Out of combat only: in combat it is refused with a printed reason
--- (the rows are children of the secure player frame). No reload.
--- @return true when it was set
function Placement.Set(value)
    if value ~= "hud" and value ~= "corner" then return false end
    if _G.InCombatLockdown() then
        Print("where your buffs and debuffs are shown can be changed out of combat only.")
        return false
    end
    AurasAddon.db.profile.placement = value
    -- Both player rows; playerBuffs also follows playerDebuffs when it hangs
    -- off it (Rows.Refresh). Flush ends in UpdateFade.
    for _, rowKey in _G.ipairs(PLAYER_ROWS) do
        AurasAddon:RequestRefresh(rowKey)
    end
    return true
end

---------------------------------------------------------------------------
-- The fade (5.2)
---------------------------------------------------------------------------

--- The alpha Blizzard's two frames should have now: 0 while RealUI_Auras is
--- active, the placement is "hud", both player rows are drawn and Edit Mode
--- is closed (Requirement 6.3); 1 at every other moment. With one player row
--- switched off, Blizzard's frames stay visible, so no aura kind is lost.
function Placement.GetWantedAlpha()
    if editModeOpen then return 1 end
    if Placement.Get() ~= "hud" then return 1 end
    if not AurasAddon:IsActive() then return 1 end
    local Rows = AurasAddon.Rows
    if not Rows then return 1 end
    for _, rowKey in _G.ipairs(PLAYER_ROWS) do
        if not Rows.HasLiveRow(rowKey) then return 1 end
    end
    return 0
end

--- Apply the wanted alpha to BuffFrame and DebuffFrame, when it differs from
--- what was applied last. In combat the change waits for
--- PLAYER_REGEN_ENABLED.
--- @return true when the frames are at the wanted alpha now
function Placement.UpdateFade()
    local wanted = Placement.GetWantedAlpha()
    if wanted == appliedAlpha then
        pendingFade = false
        return true
    end
    if _G.InCombatLockdown() then
        pendingFade = true
        return false
    end
    pendingFade = false
    local buffFrame, debuffFrame = _G.BuffFrame, _G.DebuffFrame
    if buffFrame then buffFrame:SetAlpha(wanted) end
    if debuffFrame then debuffFrame:SetAlpha(wanted) end
    appliedAlpha = wanted
    Debug("fade", wanted)
    return true
end

--- After a loading screen: the frames should be where the fade left them.
--- From source nothing in Blizzard's code sets their alpha (indices 1 and 2
--- have no Opacity setting); if something did, it is put back while the fade
--- is in charge (alpha 0) and logged either way. At alpha 1 the frames are
--- Blizzard's and are not touched.
function Placement.CheckFade()
    local buffFrame, debuffFrame = _G.BuffFrame, _G.DebuffFrame
    for _, frame in _G.ipairs({ buffFrame, debuffFrame }) do
        if frame then
            local alpha = frame:GetAlpha()
            if _G.type(alpha) == "number" and not _G.issecretvalue(alpha)
                and _G.math.abs(alpha - appliedAlpha) > 0.01 then
                Debug("fade: alpha", alpha, "found after a loading screen, applied", appliedAlpha)
                if appliedAlpha == 0 then
                    -- Forget what was applied so UpdateFade sets it again.
                    appliedAlpha = alpha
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
        wanted = Placement.GetWantedAlpha(),
        applied = appliedAlpha,
        pending = pendingFade,
        editMode = editModeOpen,
    }
end
