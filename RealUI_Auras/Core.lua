local AurasAddon = LibStub("AceAddon-3.0"):NewAddon("RealUI_Auras", "AceEvent-3.0")
RealUI_Auras = AurasAddon

-- Core.lua: lifecycle of RealUI_Auras.
--
-- Two jobs live here:
--   * the aura rows on the HuD's unit frames (spec aura-setup-review, task
--     3.4): when they are built, how they follow their units, and the queue
--     for what must wait until combat ends. The rows themselves are Rows.lua.
--   * the Cooldown Manager presets (CooldownViewer.lua, Presets.lua).
--
-- RealUI_Auras is ACTIVE while it is enabled, RealUI's UnitFrames module is
-- enabled and the HuD's unit frames have been spawned. Not active, it draws
-- no row (Requirement 4.8).

local Rows -- resolved in OnEnable (Rows.lua loads after this file)

---------------------------------------------------------------------------
-- The host interface (RealUI/HuD/UnitFrames/AuraHost.lua)
---------------------------------------------------------------------------
local function GetUnitFrames()
    local core = _G.RealUI
    return core and core.GetModule and core:GetModule("UnitFrames", true)
end

-- Set once the HuD's frames exist: by REALUI_UNITFRAMES_SPAWNED, or in
-- OnEnable when they were spawned before this addon was enabled.
local hostsSpawned = false

--- Whether RealUI_Auras draws rows: enabled, the HuD's UnitFrames module
-- enabled, its frames spawned.
function AurasAddon:IsActive()
    if not (hostsSpawned and self:IsEnabled()) then return false end
    local UnitFrames = GetUnitFrames()
    return (UnitFrames and UnitFrames.GetAuraHosts and UnitFrames:IsEnabled()) and true or false
end

---------------------------------------------------------------------------
-- The refresh queue
--
-- Containers are children of secure unit frames: they are built, parked,
-- anchored and configured out of combat only (Requirement 4.3). A request
-- made in combat stays here until PLAYER_REGEN_ENABLED.
---------------------------------------------------------------------------
local pending = {
    all = false,
    rows = {},
}

local function Flush()
    if _G.InCombatLockdown() then return false end
    if not Rows then return false end

    if pending.all then
        pending.all = false
        _G.wipe(pending.rows)
        if AurasAddon:IsActive() then
            Rows.RefreshAll()
        else
            Rows.RetireAll()
        end
    elseif _G.next(pending.rows) then
        if AurasAddon:IsActive() then
            -- In build order, so a row is refreshed before one that hangs
            -- off it.
            for _, rowKey in _G.ipairs(Rows.GetBuildOrder()) do
                if pending.rows[rowKey] then
                    Rows.Refresh(rowKey)
                end
            end
        end
        _G.wipe(pending.rows)
    end
    -- The private aura anchor row (Private.lua, task 6.1) follows whatever
    -- changed: the placement, the toggle, the module, the host. Idempotent.
    if AurasAddon.Private then
        AurasAddon.Private.Refresh()
    end
    -- The player rows may have been built or retired: Blizzard's two frames
    -- follow (Placement.lua, task 5.2; applies only a change).
    if AurasAddon.Placement then
        AurasAddon.Placement.UpdateFade()
    end
    -- The tracked buff list is built only while something reads it (review
    -- finding 5): the option, the placement, the buff row or a layout switch
    -- may have changed that. Asks for a build only on a change.
    if AurasAddon.Tracked then
        AurasAddon.Tracked.CheckUse()
    end
    -- The preview boxes of HuD test mode (task 8.1) follow the rows: a
    -- setting, the placement, a layout switch, the boss side, and a preview
    -- asked for in combat. Nothing while the preview is off.
    Rows.UpdatePreview()
    return true
end

--- Ask for the rows to be brought in line with their settings: one row, or
-- all of them without an argument. Every writer of a row setting calls this
-- afterwards. Applied at once out of combat, else when combat ends.
-- @param rowKey a key of AurasAddon.rowOrder, or nil for every row
-- @return true when it was applied now, false when it was queued
function AurasAddon:RequestRefresh(rowKey)
    if rowKey and self.rowDefs[rowKey] then
        pending.rows[rowKey] = true
    else
        pending.all = true
    end
    return Flush()
end

--- How a unit's two aura rows stand above its frame (B307, AS-D31 a): the
--- entry point for the setup wizard and the Auras panel.
---   "stacked"     debuffs nearest the frame, buffs on top (player default)
---   "buffsFirst"  buffs nearest the frame, debuffs on top
---   "sideBySide"  debuffs from the left, buffs from the right, both on the
---                 frame's top (target default)
--- Writes the two rows' anchor, growth and stacking on the layout given, or
--- on both layouts, and asks for the refresh: at once out of combat, when
--- combat ends, or when the rows are first built. Touches no frame, so it is
--- safe before a reload.
--- @param unitKey "player" or "target"
--- @param name "stacked", "buffsFirst" or "sideBySide"
--- @param layoutId 1 (DPS/Tank) or 2 (Healing); nil for both layouts
--- @return true, or false and the reason (nothing written)
function AurasAddon:SetRowArrangement(unitKey, name, layoutId)
    local rowsApi = self.Rows
    if not (self.db and rowsApi) then return false, "RealUI_Auras is not loaded" end
    local layouts = (layoutId == 1 or layoutId == 2) and { layoutId } or { 1, 2 }
    -- Check first, so a bad argument writes nothing on either layout.
    if rowsApi.GetArrangement(unitKey, layouts[1]) == nil then
        return false, "no arrangement for unit " .. _G.tostring(unitKey)
    end
    local known = false
    for _, arrangement in _G.ipairs(rowsApi.arrangementNames) do
        if arrangement == name then known = true end
    end
    if not known then return false, "unknown arrangement " .. _G.tostring(name) end
    for _, id in _G.ipairs(layouts) do
        local ok, reason = rowsApi.SetArrangement(unitKey, name, id)
        if not ok then return false, reason end
    end
    self:RequestRefresh()
    return true
end

-- The arrangements' words, one table for the Auras panel (Config.lua) and
-- the setup wizard (GetRowArrangements), so neither keeps a copy. The order
-- is Rows.arrangementNames.
AurasAddon.arrangementText = {
    stacked = {
        label = "Debuffs nearest the frame, buffs above them",
        desc = "The debuff row sits on the frame's top; the buff row stands on it and moves up"
            .. " a line with every debuff line.",
    },
    buffsFirst = {
        label = "Buffs nearest the frame, debuffs above them",
        desc = "The buff row sits on the frame's top; the debuff row stands on it and moves up"
            .. " a line with every buff line.",
    },
    sideBySide = {
        label = "Side by side: debuffs from the left, buffs from the right",
        desc = "Both rows start on the frame's top, debuffs from the left and buffs from the"
            .. " right, and each wraps at the frame's full width. With more than 7 icons between"
            .. " them (8 on Healing) they lie over each other.",
    },
}

-- Each unit's default arrangement: what Defaults.lua's rows stand as
-- (playerBuffs hangs on playerDebuffs; targetBuffs on TOPRIGHT growing
-- left). Change both together. Kept as a table, not derived from the
-- defaults: Rows.GetArrangement reads the live rows (EffectiveAfter looks at
-- the other row's live settings), so deriving it would need a second source
-- of settings for one line. A fresh profile reads as these (checked in the
-- mock, 2026-12-03).
local DEFAULT_ARRANGEMENT = { player = "stacked", target = "sideBySide" }

-- Arrangements the setup wizard does not offer for a unit; the Auras panel
-- offers all three for both units. The owner's answer of 2026-12-03 to the
-- Fable review's round 2 (SHOULD 2), "b: reword, not in wizard": the player's
-- rows side by side lie over each other past 7 icons between them (8 on
-- Healing), so a first setup does not suggest it.
local NOT_IN_WIZARD = { player = { sideBySide = true } }

--- The arrangements a unit offers, in the panel's order, with the panel's
--- words: a new list of { value, label, desc, default, wizard } (default:
--- true for the unit's default arrangement; wizard: false for an entry the
--- setup wizard skips, true otherwise). For the setup wizard.
--- @param unitKey "player" or "target"
--- @return the list, or nil for another unit
function AurasAddon:GetRowArrangements(unitKey)
    local default = DEFAULT_ARRANGEMENT[unitKey]
    if not (default and self.Rows) then return nil end
    local list = {}
    for _, name in _G.ipairs(self.Rows.arrangementNames) do
        local text = self.arrangementText[name]
        local skip = NOT_IN_WIZARD[unitKey] and NOT_IN_WIZARD[unitKey][name]
        list[#list + 1] = {
            value = name, label = text.label, desc = text.desc,
            default = name == default, wizard = not skip,
        }
    end
    return list
end

--- Whether a unit's arrangement can be chosen now; the panel greys its
--- select out, and the wizard its choice, when not. Does not ask whether the
--- rows are built yet: the choice is stored and applies when they are.
--- The code is for callers that know the placement is about to change: in a
--- first-time setup wizard run the placement is still "corner" until the
--- wizard's aura placement applies at Finish, so a wizard that is about to
--- set "Above the player frame" may offer the player's choice on "placement".
--- SetRowArrangement does not ask this; it stores the choice either way.
--- @param unitKey "player" or "target"
--- @return true, or false, a sentence to show the player, and a code:
---         "addon" (RealUI_Auras not loaded or not enabled), "unit" (no
---         arrangement for this unit), "unitframes" (the HuD unit frames are
---         off), "placement" (the player's rows need "Above the player frame")
function AurasAddon:CanArrangeRows(unitKey)
    if not (self.db and self.Rows and self:IsEnabled()) then
        return false, "RealUI_Auras is not loaded or not enabled.", "addon"
    end
    if not DEFAULT_ARRANGEMENT[unitKey] then
        return false, "This unit has no row arrangement.", "unit"
    end
    local UnitFrames = GetUnitFrames()
    if not (UnitFrames and UnitFrames.GetAuraHosts and UnitFrames:IsEnabled()) then
        return false, "The HuD unit frames are off, so RealUI draws no aura rows.", "unitframes"
    end
    if unitKey == "player" and self.Placement and self.Placement.Get() ~= "hud" then
        return false, "Your buffs and debuffs are shown by Blizzard's frames at the top right."
            .. " These rows are drawn only with \"Above the player frame\" (Auras, All rows tab).",
            "placement"
    end
    return true
end

--- The arrangement a unit's rows hold.
--- @param unitKey "player" or "target"
--- @param layoutId 1 or 2; nil for the current layout
--- @return "stacked", "buffsFirst", "sideBySide", "custom" (the rows were
---         set any other way); nil for another unit or before the database
function AurasAddon:GetRowArrangement(unitKey, layoutId)
    local rowsApi = self.Rows
    if not (self.db and rowsApi) then return nil end
    return rowsApi.GetArrangement(unitKey, layoutId)
end

function AurasAddon:PLAYER_REGEN_ENABLED()
    Flush()
    -- A fade asked for in combat with no row change behind it (Edit Mode).
    self.Placement.OnCombatEnded()
end

-- After a loading screen the fade checks that Blizzard's frames are still
-- where it left them (task 5.2).
function AurasAddon:PLAYER_ENTERING_WORLD()
    self.Placement.CheckFade()
end

---------------------------------------------------------------------------
-- Notices from the host interface
---------------------------------------------------------------------------

-- Every HuD unit frame that will exist does: build the rows.
function AurasAddon:REALUI_UNITFRAMES_SPAWNED()
    hostsSpawned = true
    self:RequestRefresh()
end

-- oUF updated a host frame: follow its unit. Runs in combat.
function AurasAddon:REALUI_UNITFRAME_UPDATED(_, frame, _, reason)
    if not Rows then return end

    if not self:IsActive() then
        -- The UnitFrames module was switched off in this session.
        if Rows.HasLive() then
            self:RequestRefresh()
        end
        return
    end

    -- RealUI core refreshes the unit frames at the end of every profile and
    -- layout change, with RealUI.cLayout already set, and the player frame
    -- always answers that with an update. So this notice is also how the
    -- rows learn of a layout switch, a changed boss side or a resized host.
    -- No profile callback is registered on RealUI's database
    -- (realui-spec-swap-gotchas.md). The 0.5s poll of target of target is
    -- left out of the check.
    if reason ~= "OnUpdate" and Rows.NeedsRefresh() then
        self:RequestRefresh()
    end

    Rows.OnHostUpdated(frame)
    if self.Private then
        self.Private.OnHostUpdated(frame)
    end
end

function AurasAddon:OnInitialize()
    self.db = LibStub("AceDB-3.0"):New("RealUI_AurasDB", self.defaults or {}, "RealUI")

    -- 4.3.0: the HuD's aura settings move into the rows, once per account
    -- (Migration.lua). Before OnEnable builds any row.
    self.Migration.Run()
    -- 4.3.0, task 6.1: the HuD's private aura toggle, its own once-per-account
    -- carry (schema 2 is already stamped on accounts that ran the build).
    self.Migration.CarryPrivateAuras()

    -- B360: the totem timers in RealUI core follow the rows' text placement.
    if _G.RealUI and _G.RealUI.SetAuraTextPlacement then
        _G.RealUI.SetAuraTextPlacement(self.db.profile.textPlacement)
    end

    -- Register with the install wizard (API defined by realui-display-wizard spec)
    if RealUI and RealUI.InstallWizard and RealUI.InstallWizard.RegisterStage then
        RealUI.InstallWizard:RegisterStage("STAGE_COOLDOWNS", {
            title       = "Cooldown Layouts",
            description = "Apply RealUI's recommended cooldown tracker layouts for your specialization.",
            available   = function() return C_CooldownViewer.IsCooldownViewerAvailable() end,
            OnApply     = function()
                -- Merge presets for ALL specs of the player's class at once.
                -- Doing it up-front avoids per-spec-swap merges (which have
                -- historically been unreliable) and ensures the picker shows
                -- every spec's layout immediately after the next reload.
                local added, _, err = RealUI_Auras.CooldownViewer.MergeAllSpecsForClass()
                if err then
                    print(("|cffff4444[RealUI_Auras]|r Cooldown preset apply failed: %s"):format(err))
                end
                if added and added > 0 then
                    StaticPopup_Show("REALUI_AURAS_RELOAD")
                end
                self.db.char.cooldownPresetOffered = true
            end,
        })
    end
end

function AurasAddon:OnEnable()
    Rows = self.Rows

    self:RegisterMessage("REALUI_UNITFRAMES_SPAWNED")
    self:RegisterMessage("REALUI_UNITFRAME_UPDATED")
    self:RegisterEvent("PLAYER_REGEN_ENABLED")
    self:RegisterEvent("PLAYER_ENTERING_WORLD")
    self.Placement.OnEnable()
    -- The Cooldown Manager's tracked buffs (Tracked.lua, task 7.1): its own
    -- events; a changed list asks for the player buff row's refresh.
    self.Tracked.OnEnable()

    -- The HuD spawns its frames through oUF's factory, at once or on
    -- PLAYER_LOGIN, so they may exist already. If they do not, the spawn
    -- message builds the rows; no timer (Requirement 4.2).
    local UnitFrames = GetUnitFrames()
    if UnitFrames and UnitFrames.GetAuraHosts and UnitFrames:GetAuraHosts("player") then
        hostsSpawned = true
        self:RequestRefresh()
    end

    -- 4.1: PLAYER_LOGIN → first-login CooldownViewer preset check and
    -- MergeAllSpecsForClass on subsequent logins (covers new specs/specs
    -- that failed to apply previously). CDM merging is intentionally
    -- NOT tied to PLAYER_SPECIALIZATION_CHANGED — merging during the
    -- spec-switch cascade destabilised BT4 bar positioning.
    self:RegisterEvent("PLAYER_LOGIN")
end

function AurasAddon:OnDisable()
    -- AceEvent drops the registrations. The rows go now, or when combat
    -- ends: the queue's frame event is gone, so ask once more then. Flush
    -- ends in the fade, which sets alpha 1 (RealUI_Auras is not active).
    pending.all = true
    self.Tracked.OnDisable()
    self.Placement.OnDisable()
    if not Flush() then
        local waiter = _G.CreateFrame("Frame")
        waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
        waiter:SetScript("OnEvent", function(frame)
            frame:UnregisterAllEvents()
            Flush()
        end)
    end
end

---------------------------------------------------------------------------
-- 4.1  PLAYER_LOGIN — first-login CooldownViewer preset check
-- Offers a one-time popup to apply RealUI cooldown presets if:
--   • The popup has not been offered before (db.char.cooldownPresetOffered)
--   • The RealUI install wizard has been completed
--   • No RealUI preset is already applied
---------------------------------------------------------------------------
function AurasAddon:PLAYER_LOGIN()
    local CooldownViewer = self.CooldownViewer

    -- BuffIcon countdown: install hook for future items, apply to any already created.
    CooldownViewer.InitBuffIconCountdown()
    local cdvDB = self.db.profile.cooldownViewer
    CooldownViewer.ApplyBuffIconCountdown(cdvDB and cdvDB.buffIconCountdown)

    -- If the preset popup was already offered, also re-attempt merging
    -- any missing per-spec layouts on login (covers new specs added in
    -- game updates, and recovers from any earlier merge failures that
    -- left specs without their preset).
    if self.db.char.cooldownPresetOffered then
        local added, _, err = CooldownViewer.MergeAllSpecsForClass()
        if err then
            print(("|cffff4444[RealUI_Auras]|r Cooldown merge-all-specs error: %s"):format(err))
        end
        if added and added > 0 then
            -- A spec that was missing got added — nudge a reload so it
            -- actually appears in the CDV picker.
            StaticPopup_Show("REALUI_AURAS_RELOAD")
        end
        return
    end

    -- Install wizard not yet completed — don't interrupt the user
    if not RealUI or not RealUI.db or not RealUI.db.char
       or not RealUI.db.char.init or not RealUI.db.char.init.initialized then return end

    -- A RealUI preset is already present (e.g. applied via wizard)
    if CooldownViewer.IsPresetApplied() then
        self.db.char.cooldownPresetOffered = true
        return
    end

    self:ShowPresetPopup()
end

---------------------------------------------------------------------------
-- NOTE: PLAYER_SPECIALIZATION_CHANGED is intentionally NOT registered.
-- All cooldown layout presets are merged up-front on PLAYER_LOGIN via
-- MergeAllSpecsForClass. Running MergePreset on spec change was
-- historically unreliable (individual specs could fail to serialize,
-- and SetCVar/SetLayoutData side effects during the spec-switch cascade
-- visibly moved Bartender4 bars around until a reload).
---------------------------------------------------------------------------

---------------------------------------------------------------------------
-- Reload prompt — shown after a preset is applied so CooldownViewer picks
-- up the new layout data without requiring a manual /reload.
---------------------------------------------------------------------------
StaticPopupDialogs["REALUI_AURAS_RELOAD"] = {
    text = "Cooldown layouts applied. Reload UI now to activate them?",
    button1 = "Reload",
    button2 = "Later",
    OnAccept = function() ReloadUI() end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
}

--- Merge the presets of every spec of this class, up-front so the CDV picker
--- has all layouts at once: spec-change merging has proven unreliable when the
--- data-store roundtrip corrupts or drops individual specs. A layout that is
--- already there is left as it is. For the popup below and the Auras page.
--- @return number added, string|nil error (printed)
function AurasAddon:ApplyCooldownPresets()
    local added, _, err = self.CooldownViewer.MergeAllSpecsForClass()
    if err then
        print("[RealUI_Auras] Preset apply failed:", err)
    end
    self.db.char.cooldownPresetOffered = true
    return added or 0, err
end

---------------------------------------------------------------------------
-- 4.2 / 4.3  ShowPresetPopup — StaticPopup for preset application
-- Accept = look up the preset for the current class/spec, merge it, set flag.
-- Cancel = set flag only (suppress future popups).
---------------------------------------------------------------------------
StaticPopupDialogs["REALUI_AURAS_PRESET"] = {
    text = "RealUI has cooldown layout presets for your specialization. Apply them now?",
    button1 = "Apply",
    button2 = "Skip",
    OnAccept = function()
        local added, err = AurasAddon:ApplyCooldownPresets()
        if added > 0 and not err then
            StaticPopup_Show("REALUI_AURAS_RELOAD")
        end
    end,
    OnCancel = function()
        AurasAddon.db.char.cooldownPresetOffered = true
    end,
    timeout = 0,
    whileDead = false,
    hideOnEscape = true,
}

function AurasAddon:ShowPresetPopup()
    StaticPopup_Show("REALUI_AURAS_PRESET")
end
