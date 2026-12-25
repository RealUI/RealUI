local _, private = ...

-- Lua Globals --
-- luacheck: globals next type _G

-- RealUI --
local RealUI = private.RealUI
local debug = RealUI.GetDebug("InstallWizard")

-- Installation Wizard Framework
-- Handles first-time setup detection, progressive installation stages, and resumption

local InstallWizard = {}
RealUI.InstallWizard = InstallWizard

-- StaticPopup dialog for reload after setup
_G.StaticPopupDialogs["REALUI_SETUP_RELOAD"] = {
    text = "|cff00ff00RealUI setup is complete!|r\n\nA UI reload is required to apply all settings properly.\n\n|cffff8000Please reload your UI now.|r",
    button1 = "Reload UI",
    button2 = "Later",
    OnAccept = function()
        _G.ReloadUI()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = false,
    preferredIndex = 3,
}

-- Installation stage constants
InstallWizard.STAGE_COMPLETE = -1
InstallWizard.STAGE_WELCOME = 0
InstallWizard.STAGE_LAYOUT = 1
InstallWizard.STAGE_DISPLAY = 2
InstallWizard.STAGE_CHAT = 3
InstallWizard.STAGE_QOL = 4
InstallWizard.STAGE_FINISH = 5
-- B04: appended numerically (saved `installStage` values must keep their
-- meaning), but ordered between LAYOUT and DISPLAY in the STAGES table below —
-- navigation iterates that table, never the numbers.
InstallWizard.STAGE_ACTIONBARS = 6
-- LB-D29 b and AS-D31 (layout-blueprint 8): the party arrangement, then the
-- player's and target's aura arrangement on a page of its own; appended
-- numerically as B04's, ordered after ACTIONBARS in STAGES.
InstallWizard.STAGE_PARTY = 7
InstallWizard.STAGE_AURAS = 8

-- Ordered STAGES table is the single authority for flow order.
-- Navigation (Advance/Retreat) must iterate this table, not compare
-- numeric values directly, so future insertions only require adding
-- an entry here.
InstallWizard.STAGES = {
    InstallWizard.STAGE_WELCOME,
    InstallWizard.STAGE_LAYOUT,
    InstallWizard.STAGE_ACTIONBARS,
    InstallWizard.STAGE_PARTY,
    InstallWizard.STAGE_AURAS,
    InstallWizard.STAGE_DISPLAY,
    InstallWizard.STAGE_CHAT,
    InstallWizard.STAGE_QOL,
    InstallWizard.STAGE_FINISH,
}

-- X9 (layout-blueprint task 9.2): the stages whose settings every character
-- shares. A run that is not a full run skips them (IsStageShown). Layout is
-- mixed and not listed: its role text is per-character, so it is always shown,
-- and InstallUI hides its two shared checkboxes outside a full run.
InstallWizard.SHARED_STAGES = {
    [InstallWizard.STAGE_ACTIONBARS] = true,
    [InstallWizard.STAGE_PARTY] = true,
    [InstallWizard.STAGE_AURAS] = true,
    [InstallWizard.STAGE_DISPLAY] = true,
    [InstallWizard.STAGE_QOL] = true,
}

-- Installation state
local installState = {
    currentStage = InstallWizard.STAGE_WELCOME,
    isFirstTime = false,
    needsResume = false,
    keepDisplay = false,  -- X9: Display Setup shown in a run that is not full
    stageData = {}
}

local function ProfileExists(aceDB, profileName)
    if not aceDB or not profileName then
        return false
    end

    local profiles = aceDB:GetProfiles()
    if not profiles then
        return false
    end

    for _, existingName in ipairs(profiles) do
        if existingName == profileName then
            return true
        end
    end

    return false
end

local function ApplyStartupDisplayOptimization()
    -- 4K only. At 1440p HiDPI doubling shrinks the canvas to 718 units; the
    -- Desktop 1440p preset picked in the wizard sets the right scale there.
    -- B214: only until a display preset is chosen. The wizard resumes after
    -- the reload Display Setup asks for, and forcing HiDPI there doubled the
    -- preset just applied (Desktop 1440p's 0.64 became 1.28 on a 4K screen).
    local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
    if display and display.presetId then return end

    local _, screenH = _G.GetPhysicalScreenSize()
    if screenH >= 2160 then
        local skinsOptions = RealUI.GetOptions and RealUI.GetOptions("Skins")
        local skinsDB = skinsOptions and skinsOptions.profile

        if skinsDB and not skinsDB.isHighRes and RealUI.UpdateUIScale then
            skinsDB.isHighRes = true
            RealUI.UpdateUIScale(skinsDB.customScale)
            debug("Applied startup high-res scaling for install wizard")
        end
    end
end

-- Check if this is first-time setup
function InstallWizard:IsFirstTime()
    if not RealUI.db or not RealUI.db.char then
        return true
    end

    local charInit = RealUI.db.char.init
    if not charInit then
        return true
    end

    return not charInit.initialized
end

-- Check if this is an upgrade from previous version
function InstallWizard:IsUpgrade()
    if not RealUI.db or not RealUI.db.char then
        return false
    end

    local charInit = RealUI.db.char.init
    if charInit and charInit.hadPreviousVersion then
        return true, charInit.previousVersion
    end

    return false, nil
end

-- Get current installation stage
function InstallWizard:GetCurrentStage()
    if not RealUI.db or not RealUI.db.char then
        return InstallWizard.STAGE_WELCOME
    end

    local stage = RealUI.db.char.init.installStage or InstallWizard.STAGE_WELCOME
    return stage
end

-- Set installation stage
function InstallWizard:SetStage(stage)
    if not RealUI.db or not RealUI.db.char then
        return
    end

    RealUI.db.char.init.installStage = stage
    installState.currentStage = stage

    debug("Stage set to:", stage)
end

-- Find the index of a stage in the STAGES table
local function StageIndex(stage)
    for i, s in ipairs(InstallWizard.STAGES) do
        if s == stage then
            return i
        end
    end
    return nil
end

--[[ X9 (layout-blueprint task 9.2): the full run.

     A full run shows every stage and may write shared settings (each one only
     when the player changed it). It is a first-time account
     (`db.global.tags.firsttime`, cleared by Complete), or a run the player
     started with /realui setup (`Start(true)`). The second is remembered in
     `db.char.init.fullRun` until Complete, because a reload in the middle of
     the wizard (Display Setup asks for one) loses the in-memory state and the
     wizard resumes from `installStage`.

     Anything else is the automatic run of a later character on an account that
     is set up: only the per-character stages, and no shared write.

     This is the one place that decides it. ]]
function InstallWizard:IsFullRun()
    local db = RealUI.db
    if not db then return false end
    if db.char and db.char.init and db.char.init.fullRun then
        return true
    end
    return (db.global and db.global.tags and db.global.tags.firsttime) and true or false
end

--- Whether this run is a first-time account's: the value Complete captures
--- (`isFirstTimeAccount`) before it clears the tag, read the same way, so a
--- stage can know before Complete what ApplyInstallDefaults will be given.
function InstallWizard:IsFirstTimeAccount()
    local dbg = RealUI.db and RealUI.db.global
    return (dbg and dbg.tags and dbg.tags.firsttime) and true or false
end

--- X9: whether `stage` is part of this run. The one place that filters the
--- stage list; navigation, resume and the step counter all go through it.
--- Display Setup stays in a run that is not full while no display preset has
--- ever been chosen on the account (`keepDisplay`, decided in Start so the
--- list does not change under the player once a preset is applied).
function InstallWizard:IsStageShown(stage)
    if not InstallWizard.SHARED_STAGES[stage] then return true end
    if self:IsFullRun() then return true end
    return stage == InstallWizard.STAGE_DISPLAY and installState.keepDisplay
end

--- X9: the stages of this run, in flow order.
function InstallWizard:GetShownStages()
    local shown = {}
    for _, stage in ipairs(InstallWizard.STAGES) do
        if self:IsStageShown(stage) then
            shown[#shown + 1] = stage
        end
    end
    return shown
end

--- X9: the next shown stage after `stage` in flow order (`step` 1), or the
--- one before it (`step` -1); nil past either end. Walks the full STAGES
--- table, so it works from a stage that is not shown itself (a saved
--- `installStage` from before the filter).
local function AdjacentShownStage(stage, step)
    local idx = StageIndex(stage)
    if not idx then return nil end
    idx = idx + step
    while InstallWizard.STAGES[idx] do
        local candidate = InstallWizard.STAGES[idx]
        if InstallWizard:IsStageShown(candidate) then
            return candidate
        end
        idx = idx + step
    end
    return nil
end

--- X9: the live state of the Razer Naga bar (bar 6), which the Layout
--- step's box starts from (and keeps as its seed). Bar 6 is the truth
--- when RealUI_ActionBars is active (Modules/ActionBars.lua RefreshMod
--- note); without it, the ActionBars module's `enableNagaBar` flag.
function InstallWizard:GetNagaBarState()
    local AceAddon = _G.LibStub and _G.LibStub("AceAddon-3.0", true)
    local AB = AceAddon and AceAddon:GetAddon("RealUIActionBars", true)
    if AB and AB:IsEnabled() and AB.dbActionBars then
        local bar = AB.dbActionBars.profile.actionbars[6]
        if bar then
            return bar.enabled and true or false
        end
    end
    local module = RealUI:GetModule("ActionBars", true)
    return (module and module.db and module.db.profile.enableNagaBar) and true or false
end

-- Check if installation needs to be resumed
function InstallWizard:NeedsResume()
    local stage = self:GetCurrentStage()
    if stage == InstallWizard.STAGE_COMPLETE then
        return false
    end
    local idx = StageIndex(stage)
    -- Resume if the stage is past the first entry in the flow
    return idx ~= nil and idx > 1
end

-- Initialize installation system
function InstallWizard:Initialize()
    installState.isFirstTime = self:IsFirstTime()
    installState.currentStage = self:GetCurrentStage()
    installState.needsResume = self:NeedsResume()

    -- Check if this is an upgrade
    local isUpgrade, oldVersion = self:IsUpgrade()
    installState.isUpgrade = isUpgrade
    installState.oldVersion = oldVersion

    debug("Initialized - FirstTime:", installState.isFirstTime,
          "Stage:", installState.currentStage, "NeedsResume:", installState.needsResume,
          "IsUpgrade:", installState.isUpgrade, "OldVersion:", tostring(installState.oldVersion))

    return installState
end

-- Start installation wizard
function InstallWizard:Start(forceShow)
    -- X9: decided once per session, before the first stage is shown, so the
    -- stage list stays the same while the player is in it.
    local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
    installState.keepDisplay = not (display and display.presetId)

    -- Allow forcing the wizard to show (for manual /realui setup command)
    if forceShow then
        debug("Forcing installation wizard to show")
        -- X9: an explicit re-run is a full run, kept across a reload.
        if RealUI.db and RealUI.db.char then
            RealUI.db.char.init.fullRun = true
        end
        installState.stageData = {}
        self:SetStage(InstallWizard.STAGE_WELCOME)

        ApplyStartupDisplayOptimization()

        -- Show installation wizard UI
        if RealUI.InstallUI then
            RealUI.InstallUI:Show()
        end

        return true
    end

    if not installState.isFirstTime and not installState.needsResume then
        debug("Installation not needed")
        return false
    end

    if installState.needsResume then
        debug("Resuming installation from stage:", installState.currentStage)
        -- X9: a saved stage this run does not show (a shared stage on a later
        -- character, or Display Setup once a preset is stored) moves on to the
        -- next shown one. Finish is always shown, so there is one.
        if not self:IsStageShown(installState.currentStage) then
            local nextStage = AdjacentShownStage(installState.currentStage, 1)
                or InstallWizard.STAGE_FINISH
            debug("Saved stage not shown in this run, moving to:", nextStage)
            self:SetStage(nextStage)
        end
    else
        debug("Starting new installation")
        -- X9: an automatic start is a full run only on a first-time account;
        -- a flag left by an unfinished /realui setup does not carry over.
        if RealUI.db and RealUI.db.char then
            RealUI.db.char.init.fullRun = nil
        end
        installState.stageData = {}
        self:SetStage(InstallWizard.STAGE_WELCOME)
    end

    ApplyStartupDisplayOptimization()
    installState.offerReload = true -- this login ran as one of a character not set up

    -- Show installation wizard UI
    if RealUI.InstallUI then
        RealUI.InstallUI:Show()
    end

    return true
end

-- Propagate unified profiles across linked scopes after initial profile setup.
-- Creates Core profiles ("RealUI" / "RealUI-Healing") based on character specs,
-- assigns them via DualSpecSystem, and ensures matching profiles exist in the
-- action bars and Skins scopes when their scope links are enabled.
-- Does NOT overwrite existing custom profile assignments in db.char.specProfiles.
local function PropagateUnifiedProfiles()
    debug("PropagateUnifiedProfiles: starting")

    local specs = RealUI.charInfo and RealUI.charInfo.specs
    if not specs or #specs == 0 then
        debug("PropagateUnifiedProfiles: no spec info available, skipping")
        return
    end

    local DualSpec = RealUI.DualSpecSystem
    local PC = RealUI.ProfileCoordinator

    -- Determine if character has at least one healer spec
    local hasHealer = false
    local hasNonHealer = false
    for i = 1, #specs do
        if specs[i].role == "HEALER" then
            hasHealer = true
        else
            hasNonHealer = true
        end
    end

    local builtInProfiles  -- list of profile names to ensure
    if hasHealer and hasNonHealer then
        builtInProfiles = { "RealUI", "RealUI-Healing" }
    else
        builtInProfiles = { "RealUI" }
    end

    local scopeResults = {}  -- { scope = true/false }
    local scopeErrors = {}   -- { scope = errorMsg }

    ----------------------------------------------------------------
    -- 1. Core scope: create profiles and assign specs
    ----------------------------------------------------------------
    local coreOk, coreErr = pcall(function()
        if not RealUI.db then return end

        -- Ensure both built-in profiles exist in Core scope
        local currentProfile = RealUI.db:GetCurrentProfile()
        for _, profileName in ipairs(builtInProfiles) do
            -- SetProfile creates the profile if it doesn't exist
            RealUI.db:SetProfile(profileName)
        end
        -- Switch back to original profile
        RealUI.db:SetProfile(currentProfile)

        -- Assign specs via DualSpecSystem, respecting existing custom assignments
        if DualSpec then
            local dbc = RealUI.db.char
            for i = 1, #specs do
                -- Skip if user already has a custom assignment
                if dbc and dbc.specProfiles and dbc.specProfiles[i] then
                    debug("PropagateUnifiedProfiles: spec", i, "already has custom assignment:", dbc.specProfiles[i])
                else
                    local profileName
                    if hasHealer and hasNonHealer then
                        profileName = (specs[i].role == "HEALER") and "RealUI-Healing" or "RealUI"
                    else
                        profileName = "RealUI"
                    end
                    DualSpec:SetSpecProfile(i, profileName)
                    debug("PropagateUnifiedProfiles: assigned spec", i, "->", profileName)
                end
            end
        end
    end)
    scopeResults["core"] = coreOk
    if not coreOk then
        scopeErrors["core"] = coreErr
        debug("PropagateUnifiedProfiles: Core scope error:", coreErr)
    end

    ----------------------------------------------------------------
    -- 2. Action bars scope. RealUI_ActionBars seeds its built-in profiles
    -- through AceDB defaults, and ProfileCoordinator's SwitchActionBarsScope
    -- copy-on-creates any missing profile at first switch — nothing to
    -- pre-create here since Bartender4 support was removed (2026-08-22).
    ----------------------------------------------------------------
    if PC and PC:IsScopeLinked(PC.SCOPE_ACTIONBARS) then
        scopeResults[PC.SCOPE_ACTIONBARS] = true
        debug("PropagateUnifiedProfiles: action bars scope seeds itself (AceDB defaults)")
    else
        debug("PropagateUnifiedProfiles: action bars scope not linked, skipping")
    end

    ----------------------------------------------------------------
    -- 3. Skins scope: create matching profiles
    ----------------------------------------------------------------
    if PC and PC:IsScopeLinked(PC.SCOPE_SKINS) then
        local skinsOk, skinsErr = pcall(function()
            local skinsModule = RealUI:GetModule("Skins", true)
            if not skinsModule or not skinsModule.db then
                debug("PropagateUnifiedProfiles: Skins module/db not available, skipping")
                return
            end
            local skinsDB = skinsModule.db
            local currentSkins = skinsDB:GetCurrentProfile()
            for _, profileName in ipairs(builtInProfiles) do
                local profileExists = ProfileExists(skinsDB, profileName)

                -- SetProfile creates the profile if it doesn't exist.
                -- When we create a built-in Skins profile during setup, seed it
                -- from the current profile so display scale choices detected for
                -- this character carry over instead of reverting to raw defaults.
                skinsDB:SetProfile(profileName)

                if not profileExists and currentSkins and currentSkins ~= profileName then
                    skinsDB:CopyProfile(currentSkins, true)
                    debug("PropagateUnifiedProfiles: seeded new Skins profile", profileName, "from", currentSkins)
                end
            end
            -- Switch back to original profile
            skinsDB:SetProfile(currentSkins)
            debug("PropagateUnifiedProfiles: Skins profiles ensured")
        end)
        scopeResults["skins"] = skinsOk
        if not skinsOk then
            scopeErrors["skins"] = skinsErr
            debug("PropagateUnifiedProfiles: Skins scope error:", skinsErr)
        end
    else
        debug("PropagateUnifiedProfiles: Skins scope not linked, skipping")
    end

    ----------------------------------------------------------------
    -- Summary
    ----------------------------------------------------------------
    local succeeded, failed = {}, {}
    for scope, ok in pairs(scopeResults) do
        if ok then
            succeeded[#succeeded + 1] = scope
        else
            failed[#failed + 1] = scope
        end
    end

    if #failed > 0 then
        debug("PropagateUnifiedProfiles: completed with errors. Succeeded:", table.concat(succeeded, ", "), "Failed:", table.concat(failed, ", "))
        for scope, err in pairs(scopeErrors) do
            debug("  ", scope, ":", tostring(err))
        end
    else
        debug("PropagateUnifiedProfiles: completed successfully. Scopes:", table.concat(succeeded, ", "))
    end
end

-- Complete installation
function InstallWizard:Complete()
    -- X9: read before the first-time tag is cleared below, and before the
    -- run's own flag is dropped. Gates the shared wizard choices at the end.
    local isFullRun = self:IsFullRun()

    self:SetStage(InstallWizard.STAGE_COMPLETE)

    if RealUI.db and RealUI.db.char then
        RealUI.db.char.init.initialized = true
        RealUI.db.char.init.fullRun = nil
    end

    -- Disable old tutorial system
    local dbg = RealUI.db and RealUI.db.global
    if dbg and dbg.tutorial then
        dbg.tutorial.stage = -1
        debug("Disabled old tutorial system")
    end

    -- Capture first-time state before it gets cleared by the CVar block below
    local isFirstTimeAccount = self:IsFirstTimeAccount()

    -- Apply CVars
    if isFirstTimeAccount then
        debug("Applying first-time account CVars")
        self:ApplyAccountCVars()
        dbg.tags.firsttime = false
        dbg.tutorial = dbg.tutorial or {}
        dbg.tutorial.stage = -1
        dbg.tutorial.offer = true -- the tutorial window opens at the next login
    end

    -- Character CVars apply for every new character, not just the first account
    debug("Applying character CVars")
    self:ApplyCharacterCVars()

    -- Chat frame setup
    for i = 1, 10 do
        local cf = _G["ChatFrame"..i]
        if cf then _G.FCF_SetLocked(cf, 1) end
    end

    -- Class-color player names in all chat channels
    for _, v in next, _G.CHAT_CONFIG_CHAT_LEFT do
        _G.ToggleChatColorNamesByClassGroup(true, v.type)
    end
    for iCh = 1, 15 do
        _G.ToggleChatColorNamesByClassGroup(true, "CHANNEL"..iCh)
    end

    -- Chat window transparency
    _G.SetChatWindowAlpha(1, 0)
    _G.SetChatWindowAlpha(2, 0)
    _G.DEFAULT_CHATFRAME_ALPHA = 0

    -- Update version info for minipatch system
    if dbg then
        dbg.verinfo = {}
        for k, v in next, RealUI.verinfo do
            dbg.verinfo[k] = v
        end
        debug("Updated verinfo")
    end

    -- Account-wide addon profile creation: only run for truly first-time accounts.
    -- Profile data already exists after the first character completes setup.
    if isFirstTimeAccount then
        if RealUI.AddRealUIProfiles then
            debug("Adding RealUI profiles to addons")
            RealUI:AddRealUIProfiles()
        end
    else
        debug("Skipping account-wide profile creation (firsttime already false)")
    end

    -- B322: profiles written only where missing (Grid2), on every run, so an
    -- add-on installed after the first setup still gets RealUI's profiles
    -- before the specs are pointed at them below. Never over an existing one.
    if RealUI.AddMissingRealUIProfiles then
        debug("Adding missing RealUI profiles to addons")
        RealUI:AddMissingRealUIProfiles()
    end

    -- Character-specific profile assignment: always run so each new character
    -- (or resetchar'd character) gets linked to the correct addon profiles.
    if RealUI.SetProfilesToRealUI then
        debug("Setting addon profiles to RealUI for this character")
        RealUI:SetProfilesToRealUI()
    end

    -- Profile keys map this character to the correct profile in each addon's
    -- saved variables.  This is per-character data, so run for every setup.
    if RealUI.SetProfileKeys then
        debug("Setting profile keys for this character")
        RealUI:SetProfileKeys()
    end

    -- Propagate unified profiles across linked scopes (Core, Action Bars, Skins)
    -- Runs for all characters: creates built-in profiles, assigns specs,
    -- and ensures matching profiles in linked scopes.
    PropagateUnifiedProfiles()

    -- Perform character initialization
    -- For truly new characters, run full setup; for already-initialized characters,
    -- only run character-specific steps (layout, spec mapping, chat positioning)
    if RealUI.CharacterInit then
        if not RealUI.CharacterInit:IsInitialized() then
            -- B126: force the chat placement. Finishing the wizard is exactly
            -- the moment chat should land on the current default, and the
            -- `needchatmoved` gate reads false for every upgrading character.
            RealUI.CharacterInit:Setup(true)
        else
            -- Character already initialized — only apply role defaults and chat positioning
            debug("Character already initialized, running character-specific steps only")
            RealUI.CharacterInit:ApplyRoleDefaults()
            RealUI.CharacterInit:SetupChatFrames(true)
            RealUI.CharacterInit:RegisterCharacter()
        end
    end

    -- Complete setup in SetupSystem
    if RealUI.SetupSystem then
        RealUI.SetupSystem:CompleteSetup()
    end

    debug("Installation completed")

    -- X9: the shared wizard choices below are written in a full run only, and
    -- each only when the player's choice differs from the stored one. Outside
    -- a full run their controls are not shown, so stageData has no value;
    -- the gate says so in one place.
    if isFullRun then
        -- Naga bar. B272: one choice for the character; ToggleNagaBar writes
        -- the flag and bar 6 on both layout profiles and each spec's own
        -- (Modules/ActionBars.lua, RealUI_ActionBars/Placement.lua
        -- SetBarEnabledAllLayouts). It works with the module disabled too:
        -- the flags are written, bar 6 only when RealUI_ActionBars runs.
        -- Compared with the box's seed (InstallUI, Layout step), not with the
        -- live state now: /naga after the step, or the layout switch above
        -- (ApplyRoleDefaults), must not turn an untouched box into a write.
        local enableNaga = installState.stageData.enableNagaBar
        if enableNaga ~= nil and enableNaga ~= installState.stageData.enableNagaBarSeed then
            local ActionBarsModule = RealUI:GetModule("ActionBars", true)
            if ActionBarsModule and ActionBarsModule.db and ActionBarsModule.ToggleNagaBar then
                ActionBarsModule:ToggleNagaBar(enableNaga)
            end
        end

        -- Repair mount (SP-D8): the Infobar page's key, on both layouts.
        -- Compared with what the dropdown started from (the mount in effect
        -- when this character owns it, else None), so a character that does
        -- not own the stored mount does not clear it.
        local repairMountID = installState.stageData.repairMountID
        if repairMountID ~= nil and repairMountID ~= installState.stageData.repairMountSeed then
            RealUI:SetRepairMountAllLayouts(repairMountID)
        end
    end

    -- Apply the bar layout now that installStage is -1. RealUI_ActionBars
    -- hooks ApplyABSettings and rebuilds its own bars from it; no per-button
    -- forcing is needed (that was Bartender4 machinery, removed 2026-08-22).
    local ActionBars = RealUI:GetModule("ActionBars", true)
    if ActionBars and ActionBars:IsEnabled() then
        ActionBars:ApplyABSettings()
    end

    -- Apply EditMode layout for the current role and display preset
    if RealUI.EditModeManager and RealUI.EditModeManager:IsInitialized() then
        local role = (RealUI.cLayout == 2) and "healing" or "dpstank"
        local display = RealUI.db.global.display
        local presetId = display and display.presetId or "standard"
        RealUI.EditModeManager:ApplyLayout(role, presetId)
    end

    -- B126: land the defaults no other install-path code reliably applies, so
    -- the new-defaults nudge eight seconds after the next login has nothing to
    -- offer a character that just finished the wizard. Measured on a 3.4.0
    -- profile: the bag frame sat at CENTER 139,-68 after wizard + reload,
    -- despite Bags.lua:406 writing the correct anchor at OnInitialize.
    -- Review finding 5: after ApplyLayout, so an account-scope Edit Mode item
    -- finds the RealUI layouts created and the character's one active; before
    -- the tracker seed, so the player's stored tracker position keeps the last
    -- word on that entry. The bar layout pass above does not see an item's bar
    -- write; the reload that ends the wizard does.
    if RealUI.NewDefaults then
        -- X9 (task 9.5): account-scope items on a first-time account only.
        local applied = RealUI.NewDefaults:ApplyInstallDefaults(isFirstTimeAccount)
        debug("Applied install-owned defaults:", applied)
    end

    -- B280: Edit Mode places a new account's minimap. RealUI layouts left on
    -- the server by an earlier install are not rebuilt above, so the entry is
    -- written here. The reload that ends the wizard follows.
    if isFirstTimeAccount and RealUI.EditModeManager then
        local EditModeManager = RealUI.EditModeManager
        EditModeManager:BeginUserWrite()
        local ok, wrote = _G.pcall(EditModeManager.ResetSystemToTemplate, EditModeManager, 2) -- Minimap
        EditModeManager:EndUserWrite()
        debug("Minimap entry for a new account:", ok, wrote)
    end

    -- Seed the stored objective-tracker position into the freshly applied
    -- layout. This is the only sanctioned moment for that write: it is
    -- user-initiated and the wizard ends with a reload, which clears the
    -- EditMode taint any layout write introduces. RealUI_Tracker must never do
    -- this from an event handler — see the note in RealUI_Tracker/Container.lua.
    local Tracker = _G.LibStub and _G.LibStub("AceAddon-3.0", true)
    Tracker = Tracker and Tracker:GetAddon("RealUI_Tracker", true)
    if Tracker and Tracker.SeedPositionIntoEditMode then
        Tracker:SeedPositionIntoEditMode()
    end

    -- B126: correct the chat anchor in the layout we just applied. Must come
    -- AFTER ApplyLayout — EditMode owns system 8, so placing the chat frame
    -- before the layout is applied achieves nothing; the layout puts it back.
    -- That ordering is exactly what made SetupChatFrames look broken when it was
    -- running correctly all along. Targeted single-entry write, so the other 49
    -- entries (and any the user has moved) are untouched.
    -- X9 (owner decision 2026-11-23, a): the layout is shared by every
    -- character that uses it, so the chat entry is written in a full run only
    -- (first-time account or /realui setup). A later character's automatic run
    -- keeps where the player put chat; SetupChatFrames' live placement above
    -- is undone by EditMode at the reload (Blizzard's FCF_RestorePositionAndDimensions
    -- skips DEFAULT_CHAT_FRAME: "now controlled via edit mode").
    if not isFullRun then
        debug("Chat anchor kept: not a full run (X9)")
    elseif RealUI.EditModeManager and RealUI.EditModeManager.SetChatAnchor then
        RealUI.EditModeManager:BeginUserWrite()
        local wrote = RealUI.EditModeManager:SetChatAnchor()
        RealUI.EditModeManager:EndUserWrite()
        debug("Chat anchor corrected in EditMode layout:", wrote)
    end

    -- Hide installation wizard UI
    if RealUI.InstallUI then
        RealUI.InstallUI:Hide()
    end

    -- Show completion message
    print("|cff00ff00RealUI " .. RealUI.verinfo.string .. " setup completed successfully!|r")

    -- Show reload UI dialog
    _G.StaticPopup_Show("REALUI_SETUP_RELOAD")
end

--- SetCVar for a CVar this client has. C_CVar.GetCVarInfo returns nothing for
--- a CVar the client does not know: on retail 12.1.5 that is nameplateMotion
--- and useCompactPartyFrames (owner's dumps, 2026-11-25; neither is used by
--- the live, PTR or Forever UI source). SetCVar's API requires a valid CVar,
--- so a missing one is skipped rather than set.
--- @return boolean  true when the CVar exists and was set
local function SetExistingCVar(cvar, value)
    if _G.C_CVar.GetCVarInfo(cvar) == nil then
        debug("CVar not on this client, skipped:", cvar)
        return false
    end
    return _G.SetCVar(cvar, value) and true or false
end

-- Apply account-wide CVars (first-time setup only)
function InstallWizard:ApplyAccountCVars()
    local accountCVars = {
        -- Sound
        ["Sound_EnableErrorSpeech"] = 0,

        -- Screenshots
        ["screenshotQuality"] = "10",              -- Highest quality

        -- Help
        ["showTutorials"] = 0,                     -- Turn off Tutorials
        ["UberTooltips"] = 1,                      -- Turn on Enhanced Tooltips
        ["scriptErrors"] = 1,                      -- Turn on Display Lua Errors

        -- Controls
        ["deselectOnClick"] = 1,                   -- Turn off Sticky Targeting (inverted)

        -- Combat
        ["spellActivationOverlayOpacity"] = 0.75,  -- Spell Alert Opacity

        -- Social
        ["chatBubbles"] = 0,                       -- Turn off Chat Bubbles
        ["chatBubblesParty"] = 0,                  -- Turn off Party Chat Bubbles
        ["chatStyle"] = "classic",                 -- Chat Style = "Classic"
        ["whisperMode"] = "inline",                -- Whisper Mode = "In-line"

        -- ActionBars
        ["countdownForCooldowns"] = 0,             -- Disable Blizz cooldown count

        -- Quests
        ["autoQuestWatch"] = 1,                    -- Auto Track Quests

        -- Map
        -- Replaces RealUI's hand-rolled coordinate overlay, retired 2026-08-16.
        -- Blizzard's WorldMapCoordsPanel renders the same two values from
        -- inside secure code; the addon overlay had to dodge the pin-creation
        -- taint path by hand (aurora-121-surfaces task 4.2).
        ["worldMapShowPlayerCoords"] = 1,          -- Show player map coordinates
        ["worldMapShowCursorCoords"] = 1,          -- Show cursor map coordinates

        -- Names
        ["UnitNameNPC"] = 1,                       -- Turn on NPC Names
        ["UnitNamePlayerPVPTitle"] = 0,            -- Turn off PvP Player Titles
        ["UnitNameEnemyGuardianName"] = 1,         -- Turn on Enemy Pet Names
        ["UnitNameEnemyTotemName"] = 1,            -- Turn on Enemy Totem Names

        -- Camera
        ["cameraSmoothStyle"] = 0,                 -- Never adjust the camera

        -- Quality of Life
        ["guildShowOffline"] = 0,                  -- Hide Offline Guild Members
        ["profanityFilter"] = 0,                   -- Turn off Profanity Filter

        -- Nameplates. Moved from the character list (2026-11-26): the client
        -- stores it per account (GetCVarInfo: isStoredServerAccount true on
        -- retail 12.1.5), so a later character's wizard must not set it (X9).
        ["nameplateShowAll"] = 1,                  -- Always show nameplates
    }

    -- Check if RealUI_CombatText is loaded. On the 12.x code path (Midnight
    -- and Forever alike) RealUI_CombatText drives this CVar from its own DB.
    if _G.C_AddOns and _G.C_AddOns.IsAddOnLoaded("RealUI_CombatText") and not RealUI.isTwelveAPI then
        accountCVars["enableFloatingCombatText"] = 0   -- Turn off Combat Text
    end

    for cvar, value in next, accountCVars do
        SetExistingCVar(cvar, value)
    end

    debug("Account CVars applied")
end

-- Apply character-specific CVars (first-time setup only)
function InstallWizard:ApplyCharacterCVars()
    local characterCVars = {
        -- Nameplates. nameplateShowAll moved to the account list (2026-11-26).
        -- nameplateMotion does not exist on retail 12.1.5; SetExistingCVar
        -- skips it there.
        ["nameplateMotion"] = 1,                       -- Stacking Nameplates
        ["nameplateShowSelf"] = 0,                     -- Hide Personal Resource Display

        -- Combat
        ["displaySpellActivationOverlays"] = 1,        -- Turn on Spell Alerts

        -- Raid/Party. Does not exist on retail 12.1.5 (raid-style party frames
        -- are an Edit Mode setting there, UseRaidStylePartyFrames); skipped.
        ["useCompactPartyFrames"] = 1,                 -- Raid-style party frames

        -- Quality of Life
        ["autoLootDefault"] = 1,                       -- Turn on Auto Loot
    }

    for cvar, value in next, characterCVars do
        SetExistingCVar(cvar, value)
    end

    debug("Character CVars applied")
end


-- Advance to next stage
function InstallWizard:NextStage()
    local currentStage = self:GetCurrentStage()

    if currentStage == InstallWizard.STAGE_COMPLETE then
        return
    end

    if not StageIndex(currentStage) then
        return
    end

    -- X9: the next stage this run shows (IsStageShown), not the next number.
    local nextStage = AdjacentShownStage(currentStage, 1)
    if not nextStage then
        self:Complete()
    else
        installState.offerReload = true
        self:SetStage(nextStage)

        -- Update UI if available
        if RealUI.InstallUI then
            RealUI.InstallUI:UpdateStage(nextStage)
        end
    end
end

-- Go to previous stage
function InstallWizard:PreviousStage()
    local currentStage = self:GetCurrentStage()

    local prevStage = AdjacentShownStage(currentStage, -1)
    if not prevStage then
        return
    end

    self:SetStage(prevStage)

    -- Update UI if available
    if RealUI.InstallUI then
        RealUI.InstallUI:UpdateStage(prevStage)
    end
end

--- The player closed the wizard with its X (B409). InstallUI:Hide alone is what
--- combat does, and Complete: neither is the player leaving.
---
--- A character that is set up (`init.initialized`: Complete sets it, Start(true)
--- leaves it, and it is saved) goes back to set up, or the wizard would return
--- at every login. Nothing of Complete runs: what Next has applied stays, the
--- rest is not written. An unfinished first setup keeps its stage and returns
--- at the next login.
function InstallWizard:Close()
    local init = RealUI.db and RealUI.db.char and RealUI.db.char.init
    local isSetUp = init and init.initialized
    if isSetUp then
        self:SetStage(InstallWizard.STAGE_COMPLETE)
        init.fullRun = nil
        installState.needsResume = false
    end

    if RealUI.InstallUI then
        RealUI.InstallUI:Hide()
    end

    -- Some choices show after a reload only (party frames, Display Setup), as
    -- does what a login leaves out while the wizard is under way. The wizard
    -- holds every reload prompt back until it is gone.
    if isSetUp and installState.offerReload then
        RealUI:FlagReloadPending()
    end
    RealUI:PromptPendingReload()
end

-- Reset installation
function InstallWizard:Reset()
    self:SetStage(InstallWizard.STAGE_WELCOME)

    if RealUI.db and RealUI.db.char then
        RealUI.db.char.init.initialized = false
        RealUI.db.char.init.fullRun = nil
    end

    installState.stageData = {}

    debug("Installation reset")
end

-- Store data for current stage
function InstallWizard:SetStageData(key, value)
    local stage = self:GetCurrentStage()

    if not installState.stageData[stage] then
        installState.stageData[stage] = {}
    end

    installState.stageData[stage][key] = value
end

-- Get data for current stage
function InstallWizard:GetStageData(key)
    local stage = self:GetCurrentStage()

    if not installState.stageData[stage] then
        return nil
    end

    return installState.stageData[stage][key]
end

-- Get installation state
function InstallWizard:GetState()
    return installState
end
