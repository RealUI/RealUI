local _, private = ...

-- Lua Globals --
-- luacheck: globals next type pairs ipairs

-- RealUI --
local RealUI = _G.RealUI
local L = RealUI.L

local options = private.options
local debug = private.debug

-- Configuration options for new systems
local function CreateSystemsConfig()
    debug("Creating Systems Configuration")

    local function auroraGetValue(key, fallbackValue)
        return RealUI.GetAuroraConfigValue(key, fallbackValue)
    end

    local function auroraSetValue(key, value)
        RealUI.SetAuroraConfigValue(key, value)
    end

    local systemsConfig = {
        name = L["Pages_Systems"],
        type = "group",
        order = 100,
        args = {
            header = {
                name = L["Systems_Header"],
                type = "header",
                order = 1,
            },
            desc = {
                name = L["Systems_Desc"],
                type = "description",
                fontSize = "medium",
                order = 2,
            },
        }
    }

    -- Module Framework Configuration
    if RealUI.ModuleFramework then
        systemsConfig.args.moduleFramework = {
            name = L["Systems_ModuleFramework"],
            type = "group",
            order = 10,
            args = {
                header = {
                    name = L["Systems_ModuleFramework"],
                    type = "header",
                    order = 1,
                },
                status = {
                    name = _G.STATUS,
                    type = "group",
                    inline = true,
                    order = 10,
                    args = {
                        info = {
                            name = function()
                                local status = RealUI.ModuleFramework:GetFrameworkStatus()
                                return L["Systems_ModuleCounts"]:format(
                                    status.initialized and _G.YES or _G.NO,
                                    status.totalModules,
                                    status.enabledModules,
                                    status.disabledModules
                                )
                            end,
                            type = "description",
                            fontSize = "medium",
                            order = 1,
                        },
                    },
                },
                modules = {
                    name = L["Systems_ModuleList"],
                    type = "group",
                    inline = true,
                    order = 20,
                    args = {
                        refresh = {
                            name = _G.REFRESH,
                            type = "execute",
                            func = function()
                                -- Force options refresh
                                _G.LibStub("AceConfigRegistry-3.0"):NotifyChange("RealUI")
                            end,
                            order = 1,
                        },
                    },
                },
            },
        }

        -- A module with a page is switched there and only shows its state here
        -- (SP-D10). The others have no page, so this is their switch.
        local modulePages = {
            CooldownCount = { target = "cooldown", place = L["Pages_Extras"] .. " > " .. L["Tweaks_CooldownCount"] },
            EventNotifier = { target = "eventNotify", place = L["Pages_Extras"] .. " > " .. L["Systems_ModuleEventNotifier"] },
            FrameMover = { target = "frameMover", place = L["Pages_Frames"] .. " > " .. L["Systems_ModuleFrameMover"] },
            SpellAlerts = { target = "spellAlerts", place = L["Pages_HuD"] .. " > " .. _G.COMBAT_TEXT_SHOW_REACTIVES_TEXT },
        }
        local moduleNames = {
            ActionBars = L["Systems_ModuleActionBars"],
            CooldownCount = L["Systems_ModuleCooldownCount"],
            EventNotifier = L["Systems_ModuleEventNotifier"],
            FrameMover = L["Systems_ModuleFrameMover"],
            Loot = L["Systems_ModuleLoot"],
            SpellAlerts = L["Systems_ModuleSpellAlerts"],
            WorldMarker = L["Systems_ModuleWorldMarker"],
        }
        local modules = RealUI.ModuleFramework:GetRegisteredModules()
        local moduleArgs = systemsConfig.args.moduleFramework.args.modules.args
        local order = 10
        for name, info in pairs(modules) do
            order = order + 2
            local state = RealUI.ModuleFramework:GetModuleState(name)
            local page = modulePages[name]
            local label = moduleNames[name] or name

            if page then
                moduleArgs[name] = {
                    name = function()
                        local isEnabled = RealUI.ModuleFramework:GetModuleState(name) == "enabled"
                        return (isEnabled and L["Systems_ModuleOn"] or L["Systems_ModuleOff"]):format(label, page.place)
                    end,
                    type = "description",
                    width = "double",
                    fontSize = "medium",
                    order = order,
                }
                moduleArgs[name.."Page"] = {
                    name = L["Systems_OpenPage"],
                    type = "execute",
                    func = function() private.OpenPage(page.target) end,
                    order = order + 1,
                }
            else
                moduleArgs[name] = RealUI.NeedsReload({
                    name = label,
                    desc = L["Systems_ModuleState"]:format(info.type, state),
                    type = "toggle",
                    width = "full",
                    get = function()
                        local currentState = RealUI.ModuleFramework:GetModuleState(name)
                        return currentState == "enabled"
                    end,
                    set = function(_, value)
                        if value then
                            RealUI.ModuleFramework:EnableModule(name)
                        else
                            RealUI.ModuleFramework:DisableModule(name)
                        end
                        -- Refresh the config to show updated state
                        _G.C_Timer.After(0.1, function()
                            _G.LibStub("AceConfigRegistry-3.0"):NotifyChange("RealUI")
                        end)
                    end,
                    order = order,
                })
            end
        end
    end

    -- Performance Monitor Configuration
    if RealUI.PerformanceMonitor then
        systemsConfig.args.performance = {
            name = L["Systems_PerformanceMonitor"],
            type = "group",
            order = 20,
            args = {
                header = {
                    name = L["Systems_PerformanceMonitor"],
                    type = "header",
                    order = 1,
                },
                enabled = {
                    name = L["Sys_PerformanceMonitorEnabled"],
                    desc = L["Sys_PerformanceMonitorEnabledDesc"],
                    type = "toggle",
                    order = 5,
                    get = function()
                        return RealUI.db and RealUI.db.profile.settings.performanceMonitorEnabled
                    end,
                    set = function(_, value)
                        if RealUI.db then
                            RealUI.db.profile.settings.performanceMonitorEnabled = value
                        end
                        if value then
                            if not RealUI.PerformanceMonitor:IsMonitoring() then
                                RealUI.PerformanceMonitor:StartMonitoring()
                            end
                        else
                            if RealUI.PerformanceMonitor:IsMonitoring() then
                                RealUI.PerformanceMonitor:StopMonitoring()
                            end
                        end
                    end,
                },
                stats = {
                    name = L["Systems_Statistics"],
                    type = "group",
                    inline = true,
                    order = 10,
                    args = {
                        info = {
                            name = function()
                                local perfData = RealUI.PerformanceMonitor:GetPerformanceData()
                                if perfData then
                                    return L["Systems_StatisticsText"]:format(
                                        (perfData.memory.current or 0) / 1024,
                                        (perfData.memory.peak or 0) / 1024,
                                        perfData.cpu.current or 0,
                                        perfData.cpu.peak or 0,
                                        perfData.framerate.current or 0,
                                        perfData.framerate.min or 0
                                    )
                                else
                                    return L["Systems_StatisticsNone"]
                                end
                            end,
                            type = "description",
                            fontSize = "medium",
                            order = 1,
                        },
                        refresh = {
                            name = _G.REFRESH,
                            type = "execute",
                            func = function()
                                _G.LibStub("AceConfigRegistry-3.0"):NotifyChange("RealUI")
                            end,
                            order = 2,
                        },
                    },
                },
            },
        }
    end

    -- GC Tuning Configuration
    -- [Duplication Resolution] GC Mode: This section reads/writes AuroraConfig.gcMode
    -- directly and is the authoritative control for this setting under RealUI. The
    -- same saved variable is read by Aurora standalone, so changes here carry over.
    -- No other config section duplicates this control.
    -- See design: Duplication Resolution Matrix — GC Mode.
    do
        local gcModeValues = {
            smooth  = L["Systems_GCSmooth"],
            default = L["Systems_GCDefault"],
            combat  = L["Systems_GCCombat"],
        }

        systemsConfig.args.gcTuning = {
            name = L["Systems_GCTuning"],
            type = "group",
            order = 25,
            args = {
                header = {
                    name = L["Systems_GCHeader"],
                    type = "header",
                    order = 1,
                },
                desc = {
                    name = L["Systems_GCDesc"],
                    type = "description",
                    fontSize = "medium",
                    order = 2,
                },
                sharedNote = {
                    name = L["Systems_GCShared"],
                    type = "description",
                    order = 3,
                },
                mode = {
                    name = L["Systems_GCMode"],
                    desc = L["Systems_GCModeDesc"],
                    type = "select",
                    width = "full",
                    values = gcModeValues,
                    sorting = { "smooth", "default", "combat" },
                    get = function() return auroraGetValue("gcMode", "smooth") end,
                    set = function(_, value)
                        auroraSetValue("gcMode", value)
                        -- Apply immediately via Aurora's public API
                        if _G.Aurora and _G.Aurora.ApplyGCMode then
                            _G.Aurora.ApplyGCMode(value)
                        end
                    end,
                    order = 10,
                },
                currentInfo = {
                    name = function()
                        local mem = _G.collectgarbage("count")
                        return L["Systems_GCMemory"]:format(mem / 1024)
                    end,
                    type = "description",
                    fontSize = "medium",
                    order = 20,
                },
                note = {
                    name = "\n" .. L["Systems_GCNote"],
                    type = "description",
                    order = 30,
                },
            },
        }
    end

    -- Profile System Configuration — redirected to Unified Profile Page
    systemsConfig.args.profiles = {
        name = L["Systems_Profiles"],
        type = "group",
        order = 30,
        args = {
            redirect = {
                name = L["Systems_ProfilesMoved"],
                type = "description",
                fontSize = "medium",
                order = 1,
            },
        },
    }

    -- Layout Manager Configuration
    if RealUI.LayoutManager then
        systemsConfig.args.layout = {
            name = L["Systems_LayoutManager"],
            type = "group",
            order = 40,
            args = {
                header = {
                    name = L["Systems_LayoutManager"],
                    type = "header",
                    order = 1,
                },
                current = {
                    name = L["Systems_LayoutCurrent"],
                    type = "group",
                    inline = true,
                    order = 10,
                    args = {
                        info = {
                            name = function()
                                local current = RealUI.LayoutManager:GetCurrentLayout()
                                local name = RealUI.LayoutManager:GetCurrentLayoutName()
                                return L["Systems_LayoutText"]:format(current, name)
                            end,
                            type = "description",
                            fontSize = "medium",
                            order = 1,
                        },
                    },
                },
                switch = {
                    name = L["Systems_LayoutSwitch"],
                    type = "group",
                    inline = true,
                    order = 20,
                    args = {
                        dps = {
                            name = L["Systems_LayoutDPSTank"],
                            type = "execute",
                            func = function()
                                RealUI.LayoutManager:SwitchToDPSTankLayout()
                            end,
                            order = 1,
                        },
                        healing = {
                            name = L["Systems_LayoutHealing"],
                            type = "execute",
                            func = function()
                                RealUI.LayoutManager:SwitchToHealingLayout()
                            end,
                            order = 2,
                        },
                        toggle = {
                            name = L["Systems_LayoutToggle"],
                            type = "execute",
                            func = function()
                                RealUI.LayoutManager:ToggleLayout()
                            end,
                            order = 3,
                        },
                    },
                },
            },
        }
    end

    -- Display Wizard Configuration (replaces Resolution Optimizer)
    systemsConfig.args.displayWizard = {
        name = L["DisplaySetup"],
        type = "group",
        order = 50,
        args = {
            header = {
                name = L["DisplaySetup"],
                type = "header",
                order = 1,
            },
            current = {
                name = L["Systems_DisplayCurrent"],
                type = "group",
                inline = true,
                order = 10,
                args = {
                    info = {
                        name = function()
                            local width, height = _G.GetPhysicalScreenSize()
                            local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
                            if display and display.presetId then
                                local preset = RealUI.DisplayPresets and RealUI.DisplayPresets.GetById(display.presetId)
                                local presetName = preset and preset.name or display.presetId
                                local colorMode = RealUI.DisplayPresets.GetColorMode()
                                return L["Systems_DisplayText"]:format(
                                    width, height, presetName, colorMode,
                                    display.customScale or 1.0, display.fontScale or 1.0
                                )
                            else
                                return L["Systems_DisplayNone"]:format(width, height)
                            end
                        end,
                        type = "description",
                        fontSize = "medium",
                        order = 1,
                    },
                },
            },
            actions = {
                name = L["Systems_Actions"],
                type = "group",
                inline = true,
                order = 20,
                args = {
                    openWizard = {
                        name = L["Systems_DisplayOpen"],
                        desc = L["Systems_DisplayOpenDesc"],
                        type = "execute",
                        func = function()
                            if RealUI.DisplayStage then
                                RealUI.DisplayStage.Open()
                            end
                        end,
                        order = 1,
                    },
                },
            },
        },
    }

    -- Compatibility Manager Configuration
    if RealUI.CompatibilityManager then
        systemsConfig.args.compatibility = {
            name = L["Systems_Compatibility"],
            type = "group",
            order = 60,
            args = {
                header = {
                    name = L["Systems_CompatibilityManager"],
                    type = "header",
                    order = 1,
                },
                check = {
                    name = L["Systems_CompatibilityCheck"],
                    type = "group",
                    inline = true,
                    order = 10,
                    args = {
                        run = {
                            name = L["Systems_CompatibilityRun"],
                            type = "execute",
                            func = function()
                                local issues = RealUI.CompatibilityManager:CheckCompatibility()
                                if #issues > 0 then
                                    for _, issue in ipairs(issues) do
                                        _G.print(("[%s] %s: %s"):format(issue.severity, issue.addon, issue.message))
                                    end
                                else
                                    _G.print(L["Systems_CompatibilityNone"])
                                end
                            end,
                            order = 1,
                        },
                    },
                },
            },
        }
    end

    -- Deployment Validator Configuration
    if RealUI.DeploymentValidator then
        systemsConfig.args.deployment = {
            name = L["Systems_Deployment"],
            type = "group",
            order = 70,
            args = {
                header = {
                    name = L["Systems_DeploymentValidator"],
                    type = "header",
                    order = 1,
                },
                validation = {
                    name = L["Systems_Validation"],
                    type = "group",
                    inline = true,
                    order = 10,
                    args = {
                        status = {
                            name = function()
                                local state = RealUI.DeploymentValidator:GetValidationState()
                                return L["Systems_ValidationText"]:format(
                                    state.validated and _G.YES or _G.NO,
                                    state.passed and _G.YES or _G.NO,
                                    #state.errors,
                                    #state.warnings
                                )
                            end,
                            type = "description",
                            fontSize = "medium",
                            order = 1,
                        },
                        validate = {
                            name = L["Systems_ValidationRun"],
                            type = "execute",
                            func = function()
                                local passed, errors = RealUI.DeploymentValidator:RunValidation()
                                if passed then
                                    _G.print(L["Systems_ValidationPassed"])
                                else
                                    _G.print(L["Systems_ValidationFailed"])
                                    for _, error in ipairs(errors) do
                                        _G.print(("  %s: %s"):format(error.check, error.message))
                                    end
                                end
                                _G.LibStub("AceConfigRegistry-3.0"):NotifyChange("RealUI")
                            end,
                            order = 2,
                        },
                    },
                },
            },
        }
    end

    return systemsConfig
end

-- Add to options when config is loaded
local function OnConfigLoad()
    options.RealUI.args.systems = CreateSystemsConfig()
end

-- Hook into initialization
if RealUI.isInitialized then
    OnConfigLoad()
else
    local frame = _G.CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_LOGIN")
    frame:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_LOGIN" then
            _G.C_Timer.After(1, OnConfigLoad)
            self:UnregisterAllEvents()
        end
    end)
end
