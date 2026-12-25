local _, private = ...

-- Lua Globals --
-- luacheck: globals next pairs ipairs type tostring

-- Libs --
local ADBO = _G.LibStub("AceDBOptions-3.0")

-- RealUI --
local RealUI = _G.RealUI
local L = RealUI.L

local ProfileCoordinator = RealUI.ProfileCoordinator
local ProfileExporter = RealUI.ProfileExporter

-- Cached state for coordinated switch dropdown
local selectedProfile

-- Helpers ----------------------------------------------------------------

--- Build a values table of all Core profile names keyed by name.
local function GetCoreProfileValues()
    local values = {}
    local profiles = RealUI.db:GetProfiles()
    if profiles then
        for _, name in ipairs(profiles) do
            values[name] = name
        end
    end
    return values
end

--- Core profile names the Delete Profile dropdown offers: those the
--- coordinator would delete (not built-in, not active in any scope).
local function GetDeletableProfileValues()
    local values = {}
    local profiles = RealUI.db:GetProfiles()
    if profiles then
        for _, name in ipairs(profiles) do
            if ProfileCoordinator:CanDeleteProfile(name) then
                values[name] = name
            end
        end
    end
    return values
end

--- Return the current spec index (1-based) or nil.
local function GetCurrentSpecIndex()
    local specInfo = RealUI.charInfo.specs.current
    return specInfo and specInfo.index or nil
end

--- Color a spec name if it is the active spec.
local function FormatSpecName(specIndex, specData)
    local currentIndex = GetCurrentSpecIndex()
    local label = specData.name .. " (" .. specData.role .. ")"
    if specIndex == currentIndex then
        label = "|cff00ff00" .. label .. " \226\151\128|r"
    end
    return label
end

-- Export/Import popup state
local importString = ""
local lastExportString = ""


-- ========================================================================
-- Build the Unified Profile Page options table
-- All sections live under tabs — no inline groups at the top level.
-- ========================================================================

local order = 0
local function nextOrder()
    order = order + 1
    return order
end

local unifiedProfilePage = {
    name = L["Pages_Profiles"],
    type = "group",
    childGroups = "tab",
    order = 90,
    args = {},
}

local args = unifiedProfilePage.args

-- ========================================================================
-- Tab 1: General (Coordinated Switch + Scope Links + DualSpec Mapping)
-- ========================================================================

do
    local DualSpecSystem = RealUI.DualSpecSystem

    local generalArgs = {
        coordinatedSwitch = {
            name = L["Profiles_Coordinated"],
            type = "group",
            inline = true,
            order = 1,
            args = {
                desc = {
                    name = L["Profiles_CoordinatedDesc"],
                    type = "description",
                    fontSize = "medium",
                    order = 1,
                },
                profileSelect = {
                    name = L["Profiles_Profile"],
                    desc = L["Profiles_ProfileDesc"],
                    type = "select",
                    values = GetCoreProfileValues,
                    get = function()
                        if not selectedProfile then
                            selectedProfile = RealUI.db:GetCurrentProfile()
                        end
                        return selectedProfile
                    end,
                    set = function(_, value)
                        selectedProfile = value
                    end,
                    order = 2,
                },
                switchAll = {
                    name = L["Profiles_SwitchAll"],
                    desc = L["Profiles_SwitchAllDesc"],
                    type = "execute",
                    func = function()
                        if selectedProfile then
                            ProfileCoordinator:CoordinatedSwitch(selectedProfile)
                        end
                    end,
                    order = 3,
                },
                newProfileSpacer = {
                    name = "",
                    type = "description",
                    width = "full",
                    order = 4,
                },
                newProfileName = {
                    name = L["Profiles_Create"],
                    desc = L["Profiles_CreateDesc"],
                    type = "input",
                    width = 1.2,
                    get = function() return "" end,
                    validate = function(_, value)
                        local ok, err = ProfileCoordinator.ValidateProfileName(value)
                        return ok or err
                    end,
                    set = function(_, value)
                        if not value or value == "" then return end
                        -- forceCreate = true so CoordinatedSwitch creates profiles in all linked scopes
                        ProfileCoordinator:CoordinatedSwitch(value, true)
                        selectedProfile = value
                    end,
                    order = 5,
                },
                deleteProfile = {
                    name = L["Profiles_Delete"],
                    desc = L["Profiles_DeleteDesc"],
                    type = "select",
                    width = 1.2,
                    get = false,
                    disabled = function()
                        return next(GetDeletableProfileValues()) == nil
                    end,
                    set = function(_, value)
                        local ok, result = ProfileCoordinator:DeleteProfile(value)
                        if not ok then
                            _G.print("|cffff4444RealUI Profiles:|r " .. tostring(result))
                            return
                        end
                        if selectedProfile == value then
                            selectedProfile = nil
                        end
                        local scopes = #result > 0 and (" (" .. _G.table.concat(result, ", ") .. ")") or ""
                        _G.print(L["Profiles_Deleted"]:format(value, scopes))
                    end,
                    values = GetDeletableProfileValues,
                    confirm = true,
                    confirmText = L["Profiles_DeleteConfirm"],
                    order = 6,
                },
                deleteProfileLocked = private.LockNote(7, L["Profiles_NothingToDelete"], function()
                    return next(GetDeletableProfileValues()) == nil
                end),
            },
        },
        scopeLinks = {
            name = L["Profiles_ScopeLinks"],
            type = "group",
            inline = true,
            order = 2,
            args = {
                desc = {
                    name = L["Profiles_ScopeLinksDesc"],
                    type = "description",
                    fontSize = "medium",
                    order = 0,
                },
                skinsLink = {
                    name = L["Profiles_LinkSkins"],
                    desc = L["Profiles_LinkSkinsDesc"],
                    type = "toggle",
                    get = function()
                        return ProfileCoordinator:IsScopeLinked(ProfileCoordinator.SCOPE_SKINS)
                    end,
                    set = function(_, value)
                        ProfileCoordinator:SetScopeLinked(ProfileCoordinator.SCOPE_SKINS, value)
                    end,
                    order = 1,
                },
                actionBarsLink = {
                    name = L["Profiles_LinkActionBars"],
                    desc = L["Profiles_LinkActionBarsDesc"],
                    type = "toggle",
                    get = function()
                        return ProfileCoordinator:IsScopeLinked(ProfileCoordinator.SCOPE_ACTIONBARS)
                    end,
                    set = function(_, value)
                        ProfileCoordinator:SetScopeLinked(ProfileCoordinator.SCOPE_ACTIONBARS, value)
                    end,
                    order = 2,
                },
            },
        },
        dualSpecMapping = {
            name = L["Profiles_SpecMapping"],
            type = "group",
            inline = true,
            order = 3,
            args = {
                desc = {
                    name = L["Profiles_SpecMappingDesc"],
                    type = "description",
                    fontSize = "medium",
                    order = 0,
                },
            },
        },
    }

    -- Add per-spec dropdowns
    local specs = RealUI.charInfo.specs
    for specIndex = 1, #specs do
        local specData = specs[specIndex]
        local sIdx = specIndex

        generalArgs.dualSpecMapping.args["spec" .. specIndex] = {
            name = function()
                return FormatSpecName(sIdx, specData)
            end,
            desc = L["Profiles_SpecMappingAssign"]:format(specData.name, specData.role),
            type = "select",
            values = GetCoreProfileValues,
            get = function()
                if DualSpecSystem then
                    local profile = DualSpecSystem:GetSpecProfile(sIdx)
                    if profile then return profile end
                    return DualSpecSystem:GetDefaultProfileForSpec(sIdx)
                end
                return nil
            end,
            set = function(_, value)
                if DualSpecSystem then
                    DualSpecSystem:SetSpecProfile(sIdx, value)
                end
            end,
            order = 10 + specIndex,
        }
    end

    args.general = {
        name = _G.GENERAL,
        type = "group",
        order = nextOrder(),
        args = generalArgs,
    }
end


-- ========================================================================
-- Tab 2: Core Profile Scope
-- ========================================================================

local coreProfileOptions = ADBO:GetOptionsTable(RealUI.db)
-- Don't call LDS:EnhanceOptions here — DualSpec is handled on the General tab

-- AceDBOptions uses a shared args table — whitelist only the keys we want
-- so we don't mutate the shared table and break other consumers.
local keysToKeep = {desc = true, current = true, choose = true}

--- Shallow-copy a single AceConfig option entry so we can override fields
--- without mutating the shared AceDBOptions table.
local function ShallowCopyOption(src)
    local copy = {}
    for k, v in pairs(src) do
        copy[k] = v
    end
    return copy
end

--- The profiles that exist in `db`. AceDBOptions' own list adds the usual names
--- (character, realm, class, Default), and picking one of those creates it.
local function ExistingProfiles(db)
    local profiles = {}
    for _, name in pairs(db:GetProfiles()) do
        profiles[name] = name
    end
    return profiles
end

do
    local filteredArgs = {}
    for k, v in pairs(coreProfileOptions.args) do
        if keysToKeep[k] then
            filteredArgs[k] = v
        end
    end
    -- Override choose.set to route through CoordinatedSwitch instead of
    -- the default handler.db:SetProfile(value) which only switches Core.
    if filteredArgs.choose then
        filteredArgs.choose = ShallowCopyOption(filteredArgs.choose)
        filteredArgs.choose.values = function() return ExistingProfiles(RealUI.db) end
        filteredArgs.choose.set = function(_, value)
            ProfileCoordinator:CoordinatedSwitch(value)
        end
    end
    coreProfileOptions.args = filteredArgs
end

args.coreScope = {
    name = L["Profiles_CoreScope"],
    type = "group",
    order = nextOrder(),
    args = {
        desc = {
            name = L["Profiles_CoreScopeDesc"],
            type = "description",
            fontSize = "medium",
            order = 0,
        },
        coreProfiles = coreProfileOptions,
    },
}
args.coreScope.args.coreProfiles.order = 1

-- ========================================================================
-- Tab 3: Skins Profile Scope
-- ========================================================================

do
    local skinsModule = RealUI:GetModule("Skins", true)
    local skinsDB = skinsModule and skinsModule.db

    if skinsDB then
        local skinsProfileOptions = ADBO:GetOptionsTable(skinsDB)

        -- Whitelist only the keys we want (same filter as Core)
        do
            local filteredArgs = {}
            for k, v in pairs(skinsProfileOptions.args) do
                if keysToKeep[k] then
                    filteredArgs[k] = v
                end
            end
            -- This picker switches the Skins profile alone; the Core one above
            -- takes Skins along when that scope is linked.
            if filteredArgs.choose then
                filteredArgs.choose = ShallowCopyOption(filteredArgs.choose)
                filteredArgs.choose.values = function() return ExistingProfiles(skinsDB) end
                filteredArgs.choose.set = function(_, value)
                    skinsDB:SetProfile(value)
                end
            end
            skinsProfileOptions.args = filteredArgs
        end

        args.skinsScope = {
            name = L["Profiles_SkinsScope"],
            type = "group",
            order = nextOrder(),
            args = {
                desc = {
                    name = L["Profiles_SkinsScopeDesc"],
                    type = "description",
                    fontSize = "medium",
                    order = 0,
                },
                skinsProfiles = skinsProfileOptions,
            },
        }
        args.skinsScope.args.skinsProfiles.order = 1
    else
        args.skinsScope = {
            name = L["Profiles_SkinsScope"],
            type = "group",
            order = nextOrder(),
            args = {
                desc = {
                    name = L["Profiles_SkinsScopeMissing"],
                    type = "description",
                    fontSize = "medium",
                    order = 0,
                },
            },
        }
    end
end

-- ========================================================================
-- Tab 4: Action Bars Profile Scope
-- ========================================================================

args.actionBarsScope = {
    name = L["Profiles_BarsScope"],
    type = "group",
    order = nextOrder(),
    args = {
        profileWarning = {
            name = L["Profiles_BarsScopeWarning"],
            type = "description",
            fontSize = "medium",
            order = 0,
        },
        desc = {
            name = L["Profiles_BarsScopeDesc"],
            type = "description",
            fontSize = "medium",
            order = 1,
        },
        openBars = {
            name = L["Profiles_OpenBars"],
            desc = L["Profiles_OpenBarsDesc"],
            type = "execute",
            func = function()
                local AceAddon = _G.LibStub("AceAddon-3.0", true)
                local rab = AceAddon and AceAddon:GetAddon("RealUIActionBars", true)
                if rab and rab.OpenConfig then
                    rab:OpenConfig()
                end
            end,
            order = 2,
        },
    },
}

-- ========================================================================
-- Tab 5: Export / Import
-- ========================================================================

args.exportImport = {
    name = L["Profiles_ExportImport"],
    type = "group",
    order = nextOrder(),
    args = {
        desc = {
            name = L["Profiles_ExportImportDesc"],
            type = "description",
            fontSize = "medium",
            order = 0,
        },
        exportCore = {
            name = L["Profiles_ExportCore"],
            desc = L["Profiles_ExportCoreDesc"],
            type = "execute",
            func = function()
                local str, err = ProfileExporter:ExportScope(ProfileCoordinator.SCOPE_CORE)
                if str then
                    lastExportString = str
                else
                    lastExportString = L["Profiles_ExportFailed"]:format(tostring(err))
                end
            end,
            order = 1,
        },
        exportSkins = {
            name = L["Profiles_ExportSkins"],
            desc = L["Profiles_ExportSkinsDesc"],
            type = "execute",
            func = function()
                local str, err = ProfileExporter:ExportScope(ProfileCoordinator.SCOPE_SKINS)
                if str then
                    lastExportString = str
                else
                    lastExportString = L["Profiles_ExportFailed"]:format(tostring(err))
                end
            end,
            order = 2,
        },
        exportActionBars = {
            name = L["Profiles_ExportBars"],
            desc = L["Profiles_ExportBarsDesc"],
            type = "execute",
            func = function()
                local str, err = ProfileExporter:ExportScope(ProfileCoordinator.SCOPE_ACTIONBARS)
                if str then
                    lastExportString = str
                else
                    lastExportString = L["Profiles_ExportFailed"]:format(tostring(err))
                end
            end,
            order = 3,
        },
        exportAll = {
            name = L["Profiles_ExportAll"],
            desc = L["Profiles_ExportAllDesc"],
            type = "execute",
            func = function()
                local str, err = ProfileExporter:ExportAllLinked()
                if str then
                    lastExportString = str
                else
                    lastExportString = L["Profiles_ExportFailed"]:format(tostring(err))
                end
            end,
            order = 4,
        },
        exportOutput = {
            name = L["Profiles_ExportString"],
            desc = L["Profiles_ExportStringDesc"],
            type = "input",
            multiline = 8,
            width = "full",
            get = function() return lastExportString end,
            set = function() end,
            order = 5,
        },
        importSpacer = {
            name = "\n",
            type = "description",
            order = 6,
        },
        importInput = {
            name = L["Profiles_ImportString"],
            desc = L["Profiles_ImportStringDesc"],
            type = "input",
            multiline = 8,
            width = "full",
            get = function() return importString end,
            set = function(_, value)
                importString = value
            end,
            order = 7,
        },
        importButton = {
            name = L["Profiles_Import"],
            desc = L["Profiles_ImportDesc"],
            type = "execute",
            func = function()
                if not importString or importString == "" then
                    _G.print(L["Profiles_ImportEmpty"])
                    return
                end
                local ok, err = _G.pcall(function()
                    local success, result = ProfileExporter:Import(importString)
                    if success then
                        local scopes = type(result) == "table" and _G.table.concat(result, ", ") or tostring(result)
                        _G.print(L["Profiles_ImportDone"]:format(scopes))
                        importString = ""
                        RealUI:ReloadUIDialog()
                    else
                        _G.print(L["Profiles_ImportFailed"]:format(tostring(result)))
                    end
                end)
                if not ok then
                    _G.print(L["Profiles_ImportError"]:format(tostring(err)))
                end
            end,
            order = 8,
        },
    },
}

-- ========================================================================
-- Register the Unified Profile Page in private for Advanced.lua wiring
-- ========================================================================

private.unifiedProfilePage = unifiedProfilePage
