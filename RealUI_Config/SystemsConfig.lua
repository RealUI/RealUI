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
        name = "Systems",
        type = "group",
        order = 100,
        args = {
            header = {
                name = "Advanced System Configuration",
                type = "header",
                order = 1,
            },
            desc = {
                name = "Configure advanced RealUI systems including modules, performance monitoring, profiles, and layouts.",
                type = "description",
                fontSize = "medium",
                order = 2,
            },
        }
    }

    -- Module Framework Configuration
    if RealUI.ModuleFramework then
        systemsConfig.args.moduleFramework = {
            name = "Module Framework",
            type = "group",
            order = 10,
            args = {
                header = {
                    name = "Module Framework",
                    type = "header",
                    order = 1,
                },
                status = {
                    name = "Status",
                    type = "group",
                    inline = true,
                    order = 10,
                    args = {
                        info = {
                            name = function()
                                local status = RealUI.ModuleFramework:GetFrameworkStatus()
                                return ("Initialized: %s\nTotal Modules: %d\nEnabled: %d\nDisabled: %d"):format(
                                    status.initialized and "Yes" or "No",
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
                    name = "Registered Modules",
                    type = "group",
                    inline = true,
                    order = 20,
                    args = {
                        refresh = {
                            name = "Refresh",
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
            CooldownCount = { target = "cooldown", place = "Extras > Cooldown Count" },
            EventNotifier = { target = "eventNotify", place = "Extras > Event Notifier" },
            FrameMover = { target = "frameMover", place = "Frames and positions > Frame Mover" },
            SpellAlerts = { target = "spellAlerts", place = "HuD > Spell Alerts" },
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
                        return ("%s: %s. Change it on %s."):format(label, isEnabled and "on" or "off", page.place)
                    end,
                    type = "description",
                    width = "double",
                    fontSize = "medium",
                    order = order,
                }
                moduleArgs[name.."Page"] = {
                    name = "Open its page",
                    type = "execute",
                    func = function() private.OpenPage(page.target) end,
                    order = order + 1,
                }
            else
                moduleArgs[name] = RealUI.NeedsReload({
                    name = label,
                    desc = ("Type: %s\nState: %s"):format(info.type, state),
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
            name = "Performance Monitor",
            type = "group",
            order = 20,
            args = {
                header = {
                    name = "Performance Monitor",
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
                    name = "Current Statistics",
                    type = "group",
                    inline = true,
                    order = 10,
                    args = {
                        info = {
                            name = function()
                                local perfData = RealUI.PerformanceMonitor:GetPerformanceData()
                                if perfData then
                                    return ("Memory: %.2f MB (Peak: %.2f MB)\nCPU: %.2f ms (Peak: %.2f ms)\nFramerate: %.1f FPS (Min: %.1f FPS)"):format(
                                        (perfData.memory.current or 0) / 1024,
                                        (perfData.memory.peak or 0) / 1024,
                                        perfData.cpu.current or 0,
                                        perfData.cpu.peak or 0,
                                        perfData.framerate.current or 0,
                                        perfData.framerate.min or 0
                                    )
                                else
                                    return "Performance data not available"
                                end
                            end,
                            type = "description",
                            fontSize = "medium",
                            order = 1,
                        },
                        refresh = {
                            name = "Refresh",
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
            smooth  = "Smooth (recommended) — frequent small GC passes, reduces large stutter spikes",
            default = "Default — standard Lua GC behavior, may cause occasional large pauses",
            combat  = "Combat Pause — disables GC during combat, runs cleanup after. Risky at high memory",
        }

        systemsConfig.args.gcTuning = {
            name = "GC Tuning",
            type = "group",
            order = 25,
            args = {
                header = {
                    name = "Garbage Collection Tuning",
                    type = "header",
                    order = 1,
                },
                desc = {
                    name = "Controls how Lua's garbage collector runs. This affects microstutter caused by memory cleanup. Changes take effect immediately and are saved across sessions.",
                    type = "description",
                    fontSize = "medium",
                    order = 2,
                },
                sharedNote = {
                    name = "|cffffcc00Shared setting:|r This GC mode is stored in the shared configuration (AuroraConfig.gcMode). If you later switch to running Aurora standalone, this setting carries over automatically.",
                    type = "description",
                    order = 3,
                },
                mode = {
                    name = "GC Mode",
                    desc = "Smooth: smaller, more frequent GC passes (best for most users).\nDefault: standard Lua behavior, can cause 30-80ms stalls at high memory.\nCombat Pause: stops GC during combat entirely — zero GC stutter in combat but memory grows unchecked. Use with caution above 500MB addon memory.",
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
                        return ("Current addon memory: %.1f MB"):format(mem / 1024)
                    end,
                    type = "description",
                    fontSize = "medium",
                    order = 20,
                },
                note = {
                    name = "\n|cffffcc00Note:|r If you use many addons (500MB+), 'Smooth' is recommended. 'Combat Pause' can cause a large stutter when combat ends as all deferred garbage is collected at once.",
                    type = "description",
                    order = 30,
                },
            },
        }
    end

    -- Profile System Configuration — redirected to Unified Profile Page
    systemsConfig.args.profiles = {
        name = "Profile System",
        type = "group",
        order = 30,
        args = {
            redirect = {
                name = "|cffffcc00Profile management has moved|r\n\n"
                    .. "All profile management is now handled by the Unified Profile Page.\n\n"
                    .. "Open the |cff88ccffProfiles|r page to manage Core, Skins, and Action Bars profiles, "
                    .. "DualSpec mappings, scope link toggles, and export/import.",
                type = "description",
                fontSize = "medium",
                order = 1,
            },
        },
    }

    -- Layout Manager Configuration
    if RealUI.LayoutManager then
        systemsConfig.args.layout = {
            name = "Layout Manager",
            type = "group",
            order = 40,
            args = {
                header = {
                    name = "Layout Manager",
                    type = "header",
                    order = 1,
                },
                current = {
                    name = "Current Layout",
                    type = "group",
                    inline = true,
                    order = 10,
                    args = {
                        info = {
                            name = function()
                                local current = RealUI.LayoutManager:GetCurrentLayout()
                                local name = RealUI.LayoutManager:GetCurrentLayoutName()
                                return ("Layout: %d - %s"):format(current, name)
                            end,
                            type = "description",
                            fontSize = "medium",
                            order = 1,
                        },
                    },
                },
                switch = {
                    name = "Switch Layout",
                    type = "group",
                    inline = true,
                    order = 20,
                    args = {
                        dps = {
                            name = "DPS/Tank Layout",
                            type = "execute",
                            func = function()
                                RealUI.LayoutManager:SwitchToDPSTankLayout()
                            end,
                            order = 1,
                        },
                        healing = {
                            name = "Healing Layout",
                            type = "execute",
                            func = function()
                                RealUI.LayoutManager:SwitchToHealingLayout()
                            end,
                            order = 2,
                        },
                        toggle = {
                            name = "Toggle Layout",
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
        name = "Display Setup",
        type = "group",
        order = 50,
        args = {
            header = {
                name = "Display Setup",
                type = "header",
                order = 1,
            },
            current = {
                name = "Current Display",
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
                                return ("Screen: %dx%d\nPreset: %s\nColor mode: %s\nScale: %.2g  |  Font: %.2g"):format(
                                    width, height, presetName, colorMode,
                                    display.customScale or 1.0, display.fontScale or 1.0
                                )
                            else
                                return ("Screen: %dx%d\nNo display preset configured"):format(width, height)
                            end
                        end,
                        type = "description",
                        fontSize = "medium",
                        order = 1,
                    },
                },
            },
            actions = {
                name = "Actions",
                type = "group",
                inline = true,
                order = 20,
                args = {
                    openWizard = {
                        name = "Open Display Setup",
                        desc = "Open the display preset selector to change resolution, scale, and HDR settings",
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
            name = "Compatibility",
            type = "group",
            order = 60,
            args = {
                header = {
                    name = "Compatibility Manager",
                    type = "header",
                    order = 1,
                },
                check = {
                    name = "Compatibility Check",
                    type = "group",
                    inline = true,
                    order = 10,
                    args = {
                        run = {
                            name = "Check Compatibility",
                            type = "execute",
                            func = function()
                                local issues = RealUI.CompatibilityManager:CheckCompatibility()
                                if #issues > 0 then
                                    for _, issue in ipairs(issues) do
                                        _G.print(("[%s] %s: %s"):format(issue.severity, issue.addon, issue.message))
                                    end
                                else
                                    _G.print("No compatibility issues detected")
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
            name = "Deployment",
            type = "group",
            order = 70,
            args = {
                header = {
                    name = "Deployment Validator",
                    type = "header",
                    order = 1,
                },
                validation = {
                    name = "Validation Status",
                    type = "group",
                    inline = true,
                    order = 10,
                    args = {
                        status = {
                            name = function()
                                local state = RealUI.DeploymentValidator:GetValidationState()
                                return ("Validated: %s\nPassed: %s\nErrors: %d\nWarnings: %d"):format(
                                    state.validated and "Yes" or "No",
                                    state.passed and "Yes" or "No",
                                    #state.errors,
                                    #state.warnings
                                )
                            end,
                            type = "description",
                            fontSize = "medium",
                            order = 1,
                        },
                        validate = {
                            name = "Run Validation",
                            type = "execute",
                            func = function()
                                local passed, errors = RealUI.DeploymentValidator:RunValidation()
                                if passed then
                                    _G.print("Validation passed!")
                                else
                                    _G.print("Validation failed:")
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
