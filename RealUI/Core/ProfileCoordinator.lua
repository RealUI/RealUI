local ADDON_NAME, private = ... -- luacheck: ignore

-- RealUI Profile Coordinator
-- Orchestrates profile operations across all three AceDB scopes:
-- Core (RealUI_ConfigDB), Skins (RealUI_SkinsDB), Action Bars
-- (RealUI_ActionBarsDB).
--
-- Bartender4 support was removed in 4.0.0 (2026-08-22) along with the bundled
-- addon; RealUI_ActionBars is the only bar backend. The action-bar scope was
-- called "bt4" until 2026-09-23 and is "actionbars" now. The old name is
-- still read in two places: exports made before the rename carry "bt4" as
-- their scope/payload key (ProfileExporter imports it as SCOPE_ACTIONBARS),
-- and db.char.scopeLinks.bt4 is moved to .actionbars the first time the link
-- state is read, so the "action bars change with spec" choice survives.

-- luacheck: globals next type pairs ipairs tostring

local RealUI = private.RealUI
local L = RealUI.L
local debug = RealUI.GetDebug("ProfileCoordinator")

local ProfileCoordinator = {}
RealUI.ProfileCoordinator = ProfileCoordinator

-- Scope constants
ProfileCoordinator.SCOPE_CORE = "core"
ProfileCoordinator.SCOPE_SKINS = "skins"
ProfileCoordinator.SCOPE_ACTIONBARS = "actionbars"
-- Pre-rename name of SCOPE_ACTIONBARS, accepted on import only (see header).
ProfileCoordinator.SCOPE_ACTIONBARS_LEGACY = "bt4"

-- Internal state
local switchInProgress = false

-- Combat deferral frame (dedicated frame to avoid conflicts with other PLAYER_REGEN_ENABLED handlers)
local combatDeferFrame = _G.CreateFrame("Frame")
combatDeferFrame:Hide()

------------------------------------------------------------
-- Helpers
------------------------------------------------------------

-- AceDB's SetProfile errors on a name that is empty, all spaces or longer
-- than 50 characters (UTF-8 aware). CoordinatedSwitch calls SetProfile once
-- per scope, so a bad name has to be caught before the first one, or the
-- scopes are left half switched.
local MAX_PROFILE_NAME = 50

--- Check a profile name against AceDB's rule.
--- @param profileName string|nil
--- @return boolean, string|nil  true, or false plus a message
function ProfileCoordinator.ValidateProfileName(profileName)
    if type(profileName) ~= "string" or profileName == "" or profileName:find("^ +$") then
        return false, "Profile name cannot be empty."
    end
    if _G.strlenutf8(profileName) > MAX_PROFILE_NAME then
        return false, ("Profile names cannot be longer than %d characters."):format(MAX_PROFILE_NAME)
    end
    return true
end

--- Build "<base><suffix>" within AceDB's limit, trimming base by whole
--- UTF-8 characters so a multi-byte character is never cut in half.
--- @param base string
--- @param suffix string|nil
--- @return string
function ProfileCoordinator.ClampProfileName(base, suffix)
    suffix = suffix or ""
    local room = MAX_PROFILE_NAME - _G.strlenutf8(suffix)
    if _G.strlenutf8(base) > room then
        local count, cut = 0, 0
        for char in base:gmatch("[%z\1-\127\192-\255][\128-\191]*") do
            count = count + 1
            if count > room then break end
            cut = cut + #char
        end
        base = base:sub(1, cut)
    end
    return base .. suffix
end

--- Get the Skins AceDB instance, if available.
local function GetSkinsDB()
    local skinsModule = RealUI:GetModule("Skins", true)
    if skinsModule and skinsModule.db then
        return skinsModule.db
    end
    return nil
end

--- Check whether a profile name exists in an AceDB instance.
local function ProfileExistsInDB(acedb, profileName)
    if not acedb then return false end
    local profiles = acedb:GetProfiles()
    if not profiles then return false end
    for _, name in ipairs(profiles) do
        if name == profileName then
            return true
        end
    end
    return false
end

------------------------------------------------------------
-- Action bars scope (RealUI_ActionBars)
--
-- Gated by the SCOPE_ACTIONBARS link flag ("action bars change with spec",
-- default true). RealUI_ActionBarsDB must follow RealUI/RealUI-Healing so
-- per-layout bar settings apply on layout switches (B44).
------------------------------------------------------------

--- Get the RealUI_ActionBars AceAddon (registered as "RealUIActionBars"), or nil.
local function GetRABAddon()
    local AceAddon = _G.LibStub and _G.LibStub("AceAddon-3.0", true)
    local addon = AceAddon and AceAddon:GetAddon("RealUIActionBars", true)
    if addon and addon.db and addon.db.SetProfile then
        return addon
    end
    return nil
end

--- Check whether a profile name already exists in RealUI_ActionBarsDB.
local function ProfileExistsInRAB(profileName)
    local sv = _G.RealUI_ActionBarsDB
    if type(sv) ~= "table" then return false end
    if type(sv.profiles) == "table" and sv.profiles[profileName] ~= nil then
        return true
    end
    if type(sv.namespaces) == "table" then
        for _, nsData in pairs(sv.namespaces) do
            if type(nsData) == "table" and type(nsData.profiles) == "table"
               and nsData.profiles[profileName] ~= nil then
                return true
            end
        end
    end
    if type(sv.profileKeys) == "table" then
        for _, pName in pairs(sv.profileKeys) do
            if pName == profileName then return true end
        end
    end
    return false
end

--- Switch RealUI_ActionBars to profileName. A brand-new profile is seeded by
--- copying the current one so the user's bar settings carry over instead of
--- resetting to defaults (never write defaults over saved settings).
--- Returns true if the scope was switched.
local function SwitchActionBarsScope(profileName)
    local rab = GetRABAddon()
    if not rab then
        debug("RealUI_ActionBars not loaded, skipping bars scope")
        return false
    end

    local current = rab.db:GetCurrentProfile()
    if current == profileName then
        debug("RealUI_ActionBars already on profile:", profileName)
        return true
    end

    local isNew = not ProfileExistsInRAB(profileName)
    debug("Switching RealUI_ActionBars scope to:", profileName, "isNew:", tostring(isNew))
    rab.db:SetProfile(profileName)

    if isNew and current and current ~= profileName then
        debug("Seeding new RealUI_ActionBars profile from:", current)
        rab.db:CopyProfile(current, true)
    end
    return true
end


------------------------------------------------------------
-- Scope Link State (reads/writes from db.char.scopeLinks)
------------------------------------------------------------

--- db.char.scopeLinks, with the pre-rename `bt4` key carried over to
--- `actionbars` (see header). May return nil.
local function GetLinks()
    local links = RealUI.db.char.scopeLinks
    if links and links.bt4 ~= nil then
        links.actionbars = links.bt4
        links.bt4 = nil
    end
    return links
end

--- Check whether a scope is linked for coordinated switching.
--- @param scope string One of SCOPE_SKINS or SCOPE_ACTIONBARS
--- @return boolean
function ProfileCoordinator:IsScopeLinked(scope)
    if not RealUI.db then return false end
    -- nil falls back to the documented default (skins unlinked, bars linked):
    -- characters whose saved variables predate char-scoped scopeLinks have no
    -- stored table, and requiring an explicit true silently unlinked the bars
    -- scope for them (same nil-tolerant reading /systemstatus already uses).
    local links = GetLinks()
    if scope == self.SCOPE_SKINS then
        return (links and links.skins) == true
    elseif scope == self.SCOPE_ACTIONBARS then
        return not links or links.actionbars ~= false
    end
    -- Core is always "linked" (it is the primary scope)
    return false
end

--- Set whether a scope participates in coordinated switching.
--- @param scope string One of SCOPE_SKINS or SCOPE_ACTIONBARS
--- @param linked boolean
function ProfileCoordinator:SetScopeLinked(scope, linked)
    if not RealUI.db then return end
    local links = GetLinks()
    if not links then
        RealUI.db.char.scopeLinks = {}
        links = RealUI.db.char.scopeLinks
    end

    if scope == self.SCOPE_SKINS then
        links.skins = linked and true or false
        debug("Skins scope link set to:", links.skins)
    elseif scope == self.SCOPE_ACTIONBARS then
        links.actionbars = linked and true or false
        debug("Action bars scope link set to:", links.actionbars)

        -- Sync RealUI_ActionBars' LibDualSpec mappings to match Core's so
        -- spec-triggered switches stay coordinated.
        if linked and RealUI.DualSpecSystem and RealUI.DualSpecSystem:IsLibDualSpecReady() then
            local rab = GetRABAddon()
            if rab and rab.db.SetDualSpecProfile then
                for specIndex = 1, #RealUI.charInfo.specs do
                    local profileName = RealUI.DualSpecSystem:GetSpecProfile(specIndex)
                    if profileName then
                        debug("Syncing action bars LDS on link enable, spec:", specIndex, "->", profileName)
                        rab.db:SetDualSpecProfile(profileName, specIndex)
                    end
                end
            end
        end
    end
end

--- Return a table of linked scopes (excluding Core, which is always switched).
--- @return table  e.g. { skins = true, actionbars = false }
function ProfileCoordinator:GetLinkedScopes()
    return {
        skins = self:IsScopeLinked(self.SCOPE_SKINS),
        actionbars = self:IsScopeLinked(self.SCOPE_ACTIONBARS),
    }
end

------------------------------------------------------------
-- Scope Profile Queries
------------------------------------------------------------

--- Get the currently active profile name for a given scope.
--- @param scope string One of SCOPE_CORE, SCOPE_SKINS, SCOPE_ACTIONBARS
--- @return string|nil
function ProfileCoordinator:GetScopeProfile(scope)
    if scope == self.SCOPE_CORE then
        if RealUI.db then
            return RealUI.db:GetCurrentProfile()
        end
    elseif scope == self.SCOPE_SKINS then
        local skinsDB = GetSkinsDB()
        if skinsDB then
            return skinsDB:GetCurrentProfile()
        end
    elseif scope == self.SCOPE_ACTIONBARS then
        local rab = GetRABAddon()
        if rab then
            return rab.db:GetCurrentProfile()
        end
        -- Addon not loaded: fall back to the saved profileKeys mapping.
        local sv = _G.RealUI_ActionBarsDB
        if type(sv) == "table" and type(sv.profileKeys) == "table" and RealUI.key then
            return sv.profileKeys[RealUI.key]
        end
    end
    return nil
end

--- Get the active profile for every scope.
--- @return table  { core = "...", skins = "...", actionbars = "..." }
function ProfileCoordinator:GetAllScopeProfiles()
    return {
        core       = self:GetScopeProfile(self.SCOPE_CORE),
        skins      = self:GetScopeProfile(self.SCOPE_SKINS),
        actionbars = self:GetScopeProfile(self.SCOPE_ACTIONBARS),
    }
end

------------------------------------------------------------
-- Reentrancy Guard
------------------------------------------------------------

--- @return boolean  true while a coordinated switch is executing
function ProfileCoordinator:IsSwitchInProgress()
    return switchInProgress
end


------------------------------------------------------------
-- Coordinated Switch
------------------------------------------------------------

--- Switch all linked scopes to the given profile name.
---
--- Returns:
---   success (boolean) – true if the switch completed (even with warnings)
---   warnings (table)  – array of warning strings for skipped scopes
---
--- If called during combat lockdown the switch is deferred to
--- PLAYER_REGEN_ENABLED and the function returns false immediately
--- with a "pending" warning.
---
--- If a switch is already in progress (reentrancy), returns false.
---
--- @param profileName string  Target profile name
--- @param forceCreate boolean|nil  If true, create profiles in linked scopes even if they don't exist yet
--- @return boolean, string[]
function ProfileCoordinator:CoordinatedSwitch(profileName, forceCreate)
    debug("CoordinatedSwitch requested:", profileName)

    local nameOk, nameErr = ProfileCoordinator.ValidateProfileName(profileName)
    if not nameOk then
        debug("Invalid profile name, rejecting:", nameErr)
        return false, {nameErr}
    end

    -- Reentrancy guard
    if switchInProgress then
        debug("Switch already in progress, rejecting")
        return false, {"A profile switch is already in progress."}
    end

    -- Combat lockdown check — defer until combat ends
    if _G.InCombatLockdown() then
        debug("In combat lockdown, deferring switch")
        RealUI:Notification(
            L["Alert_CombatLockdown"],
            true,
            "Profile switch to '" .. profileName .. "' will apply after combat.",
            nil,
            [[Interface\AddOns\RealUI\Media\Notification_Alert]]
        )
        combatDeferFrame:SetScript("OnEvent", function(frame)
            frame:UnregisterEvent("PLAYER_REGEN_ENABLED")
            frame:SetScript("OnEvent", nil)
            self:CoordinatedSwitch(profileName, forceCreate)
        end)
        combatDeferFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return false, {"Switch deferred until combat ends."}
    end

    -- Begin switch
    switchInProgress = true

    local warnings = {}
    local switchedScopes = {}

    -- When forceCreate is true (new profile), snapshot source profile names
    -- so we can CopyProfile after switching to seed the new profile with data.
    local sourceCoreProfile, sourceSkinsProfile
    if forceCreate then
        sourceCoreProfile = RealUI.db:GetCurrentProfile()
        local skinsDB = GetSkinsDB()
        if skinsDB then
            sourceSkinsProfile = skinsDB:GetCurrentProfile()
        end
    end

    -- 1. Action bars scope — switch FIRST so the bars DB is already on the
    -- new profile when Core's OnProfileUpdate cascade fires. RealUI's
    -- ActionBars module applies positioning during that cascade and reads
    -- live bar state to reposition bars. If the bars DB is still on the old
    -- profile when the cascade runs, the bars are written/read to the wrong
    -- profile and need a reload to self-correct.
    if self:IsScopeLinked(self.SCOPE_ACTIONBARS) then
        if SwitchActionBarsScope(profileName) then
            switchedScopes[#switchedScopes + 1] = self.SCOPE_ACTIONBARS
        end
    end

    -- 2. Core scope — fires the OnProfileUpdate cascade (modules, positioners, etc.)
    debug("Switching Core scope to:", profileName)
    RealUI.db:SetProfile(profileName)  -- triggers OnProfileUpdate via AceDB callback
    switchedScopes[#switchedScopes + 1] = self.SCOPE_CORE

    -- Copy source data into new Core profile
    if forceCreate and sourceCoreProfile and sourceCoreProfile ~= profileName then
        debug("Copying Core profile data from:", sourceCoreProfile)
        RealUI.db:CopyProfile(sourceCoreProfile, true)
    end

    -- 3. Skins scope
    if self:IsScopeLinked(self.SCOPE_SKINS) then
        local skinsDB = GetSkinsDB()
        if skinsDB then
            if forceCreate or ProfileExistsInDB(skinsDB, profileName) then
                debug("Switching Skins scope to:", profileName)
                skinsDB:SetProfile(profileName)
                switchedScopes[#switchedScopes + 1] = self.SCOPE_SKINS

                -- Copy source data into new Skins profile
                if forceCreate and sourceSkinsProfile and sourceSkinsProfile ~= profileName then
                    debug("Copying Skins profile data from:", sourceSkinsProfile)
                    skinsDB:CopyProfile(sourceSkinsProfile, true)
                end
            else
                local msg = "Skins: profile '" .. profileName .. "' does not exist — skipped."
                debug(msg)
                warnings[#warnings + 1] = msg
            end
        else
            local msg = "Skins: database not available — skipped."
            debug(msg)
            warnings[#warnings + 1] = msg
        end
    end

    -- Switch complete
    switchInProgress = false

    -- Fire completion message (Req 7.3)
    debug("Coordinated switch complete. Scopes switched:", table.concat(switchedScopes, ", "))
    RealUI:SendMessage("REALUI_PROFILES_SWITCHED", profileName, switchedScopes)

    -- Show warnings to user if any
    if #warnings > 0 then
        for _, w in ipairs(warnings) do
            RealUI:Notification(
                "Profile Switch",
                false,
                w,
                nil,
                [[Interface\AddOns\RealUI\Media\Notification_Alert]]
            )
        end
    end

    return true, warnings
end

------------------------------------------------------------
-- Profile Deletion (B284)
--
-- A name made by "Create New Profile" lives in Core, the action bars and
-- (when linked at the time) the skins database, so deleting it deletes it
-- in every loaded one. The skins copy goes whatever the link says now:
-- skins profile names only come from the coordinator (or an import), and the
-- link may have been on when the name was made. A database whose addon is not
-- loaded is skipped; its saved variables are never edited by hand.
------------------------------------------------------------

local BUILTIN_PROFILES = { ["RealUI"] = true, ["RealUI-Healing"] = true }

--- The loaded databases a coordinated profile name can live in.
--- @return table[] list of { label = string, db = AceDBObject }
local function GetProfileDatabases()
    local dbs = {}
    if RealUI.db then
        dbs[#dbs + 1] = { label = "Core", db = RealUI.db }
    end
    local rab = GetRABAddon()
    if rab then
        dbs[#dbs + 1] = { label = "Action Bars", db = rab.db }
    end
    local skinsDB = GetSkinsDB()
    if skinsDB then
        dbs[#dbs + 1] = { label = "Skins", db = skinsDB }
    end
    return dbs
end

--- Whether profileName may be deleted. Refuses the built-ins, a name that is
--- the active profile of ANY loaded database (an unlinked scope can sit on
--- it), and combat or a running switch: deleting a name LibDualSpec maps to
--- the current spec makes it switch Core's profile.
--- @param profileName string
--- @return boolean, string|nil  ok, reason when refused
function ProfileCoordinator:CanDeleteProfile(profileName)
    if type(profileName) ~= "string" or profileName == "" then
        return false, "No profile selected."
    end
    if BUILTIN_PROFILES[profileName] then
        return false, "Cannot delete built-in profile '" .. profileName .. "'."
    end
    if switchInProgress then
        return false, "A profile switch is in progress."
    end
    if _G.InCombatLockdown() then
        return false, "Cannot delete a profile in combat."
    end
    for _, entry in ipairs(GetProfileDatabases()) do
        if entry.db:GetCurrentProfile() == profileName then
            return false, "'" .. profileName .. "' is the active " .. entry.label
                .. " profile. Switch that scope to another profile first."
        end
    end
    return true
end

--- Delete profileName in every loaded database. All or nothing: every
--- database is checked by CanDeleteProfile before any is touched.
--- @param profileName string
--- @return boolean, string|string[]  false + reason, or true + labels of the databases that held it
function ProfileCoordinator:DeleteProfile(profileName)
    local ok, reason = self:CanDeleteProfile(profileName)
    if not ok then
        debug("DeleteProfile refused:", reason)
        return false, reason
    end

    local deletedFrom = {}
    -- Core first, so DualSpecSystem's OnProfileDeleted fallback runs before
    -- the other databases change.
    for _, entry in ipairs(GetProfileDatabases()) do
        if ProfileExistsInDB(entry.db, profileName) then
            deletedFrom[#deletedFrom + 1] = entry.label
        end
        -- silent: also clears other characters' profileKeys and namespace
        -- copies when this character's list does not show the name.
        entry.db:DeleteProfile(profileName, true)
    end
    debug("DeleteProfile:", profileName, "from", table.concat(deletedFrom, ", "))
    return true, deletedFrom
end

------------------------------------------------------------
-- OnProfileChanged Hook
-- Catches ANY Core profile switch (LibDualSpec, manual, etc.)
-- and coordinates linked scopes to follow.
------------------------------------------------------------

--- Called by AceDB whenever Core's profile changes.
--- If the switch was NOT initiated by CoordinatedSwitch (i.e. switchInProgress
--- is false), we coordinate Skins and action bars to follow.
--- This catches LibDualSpec-triggered switches and any other external callers.
local function OnCoreProfileChanged(_, _, newProfile)
    -- If CoordinatedSwitch is running, it already handles Skins/action bars
    if switchInProgress then
        debug("OnCoreProfileChanged: switchInProgress, skipping (CoordinatedSwitch handles it)")
        return
    end

    debug("OnCoreProfileChanged: external switch detected, profile =", newProfile)

    -- Read link state (stored in db.char, persists across profile switches)
    local linkSkins = ProfileCoordinator:IsScopeLinked(ProfileCoordinator.SCOPE_SKINS)
    local linkActionBars   = ProfileCoordinator:IsScopeLinked(ProfileCoordinator.SCOPE_ACTIONBARS)

    if not linkSkins and not linkActionBars then
        debug("OnCoreProfileChanged: no scopes linked, nothing to coordinate")
        return
    end

    debug("OnCoreProfileChanged: coordinating linked scopes, skins =", tostring(linkSkins), "actionbars =", tostring(linkActionBars))

    -- Switch Skins scope
    if linkSkins then
        local skinsDB = GetSkinsDB()
        if skinsDB then
            -- Snapshot source profile before switching so we can seed new profiles
            local sourceProfile = skinsDB:GetCurrentProfile()
            local isNew = not ProfileExistsInDB(skinsDB, newProfile)

            debug("OnCoreProfileChanged: switching Skins to", newProfile, "isNew:", isNew)
            skinsDB:SetProfile(newProfile)

            -- If the profile was just created, copy source data so settings
            -- (UI scale, colors, etc.) carry over instead of being empty defaults.
            if isNew and sourceProfile and sourceProfile ~= newProfile then
                debug("OnCoreProfileChanged: copying Skins data from", sourceProfile)
                skinsDB:CopyProfile(sourceProfile, true)
            end
        end
    end

    -- Switch the action bars scope. This callback registers BEFORE RealUI's
    -- own OnProfileUpdate, so the bars DB is on the new profile before the
    -- Core cascade reads it — the same bars-before-Core invariant
    -- CoordinatedSwitch enforces.
    if linkActionBars then
        SwitchActionBarsScope(newProfile)
    end
end

--- Register the callback once RealUI.db is available.
--- Called from outside after Core.lua sets up the database.
function ProfileCoordinator:RegisterProfileCallback()
    if RealUI.db then
        RealUI.db.RegisterCallback(self, "OnProfileChanged", OnCoreProfileChanged)
        RealUI.db.RegisterCallback(self, "OnProfileReset", OnCoreProfileChanged)
        debug("Registered OnProfileChanged callback for coordinated scope switching")
    end
end

--[[ Bring linked scopes into line with the Core profile at login.

     Every other path here is CHANGE-driven: OnProfileChanged fires, or
     CoordinatedSwitch is called explicitly. A character that logs in already
     on the right Core profile fires neither, so nothing ever moved its bars
     DB off the stock "Default" profile — its bars were laid out from a table
     nobody had configured. Found on a mage 2026-08-23 (`/bardump` reporting
     `current profile: Default` while Core was on "RealUI").

     Bartender4 used to be pulled onto the right profile by AddonData's
     profile forcing and the install wizard's post-setup block; both were
     removed with BT4 support on 2026-08-22 and nothing replaced them for
     RealUI_ActionBars. This is that replacement.

     Deliberately NOT offered through `/realui newdefaults`: this is not a
     changed default the user opts into, it is an unestablished link. The
     scope-link toggle is what expresses intent — when it is on, the user has
     asked for bars to follow the profile, so a mismatch is a contract
     violation rather than a preference. When it is off, nothing happens. ]]
function ProfileCoordinator:ReconcileScopes()
    if not (RealUI.db and self:IsScopeLinked(self.SCOPE_ACTIONBARS)) then return end

    local rab = GetRABAddon()
    if not (rab and rab.db) then return end

    local coreProfile = RealUI.db:GetCurrentProfile()
    if not coreProfile then return end

    if rab.db:GetCurrentProfile() ~= coreProfile then
        debug("ReconcileScopes: bars DB on", rab.db:GetCurrentProfile(),
            "but Core is on", coreProfile, "— correcting")
        SwitchActionBarsScope(coreProfile)
    end
end

-- PLAYER_ENTERING_WORLD is the first point at which RealUI_ActionBars is
-- loaded and enabled AND the Core profile has resolved. A later LibDualSpec
-- switch is still covered by OnProfileChanged, so this only has to catch the
-- no-change-event case.
local reconcileFrame = _G.CreateFrame("Frame")
reconcileFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
reconcileFrame:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    ProfileCoordinator:ReconcileScopes()
end)

------------------------------------------------------------
-- Register with RealUI namespace
------------------------------------------------------------
RealUI:RegisterNamespace("ProfileCoordinator", ProfileCoordinator)
