local _, private = ...
local NP = private.NP
local L = private.L

--[[ AceConfig panel. AceConfig is not bundled (kept out of the minimal lib set);
     the options register lazily when a config-capable environment is present —
     RealUI_Config or any addon embedding AceConfig-3.0 provides it. ]]--

local function RefreshAll()
    -- B163: aura containers re-apply their filters when they fall behind this.
    private.auraConfigGeneration = (private.auraConfigGeneration or 0) + 1
    local health = NP.db.profile.enemy.health
    for _, plate in _G.next, private.activeByUnit do
        -- Live dimensions first (beta feedback: sizes shouldn't need a reload),
        -- then let each element re-read its config.
        plate:SetSize(health.width, health.height)
        for _, element in _G.next, private.elements do
            if element.OnDimensionsChanged then element.OnDimensionsChanged(plate) end
        end
        for _, element in _G.next, private.elements do
            if element.Attach then element.Attach(plate, plate.unit) end
        end
        NP:UpdatePlateAlpha(plate)
    end
end

-- Path resolution starts at the first known profile root so the same options
-- table works standalone AND embedded deeper in RealUI's config tree (where
-- info[] carries extra parent keys like "nameplates").
local PROFILE_ROOTS = { enemy = true, friendly = true, alpha = true, target = true, font = true }
local function GetPath(info)
    local db = NP.db.profile
    local start = 1
    while info[start] and not PROFILE_ROOTS[info[start]] do
        start = start + 1
    end
    for i = start, #info - 1 do
        db = db[info[i]]
    end
    return db, info[#info]
end

local function Get(info)
    local db, key = GetPath(info)
    return db[key]
end

local function Set(info, value)
    local db, key = GetPath(info)
    db[key] = value
    RefreshAll()
end

local function GetColor(info)
    local db, key = GetPath(info)
    return db[key].r, db[key].g, db[key].b
end

local function SetColor(info, r, g, b)
    local db, key = GetPath(info)
    db[key].r, db[key].g, db[key].b = r, g, b
    RefreshAll()
end

-- For an option the plates read once, when a plate is made. RealUI asks for the
-- reload when its settings window closes; without RealUI the text has to do.
local function NeedsReload(setter, option)
    option.desc = "|cffffcc00" .. L["General_NeedsReload"] .. "|r"
    option.set = function(...)
        setter(...)
        local RealUI = _G.RealUI
        if RealUI and RealUI.FlagReloadPending then RealUI:FlagReloadPending() end
    end
    return option
end

--- The font select: each name drawn in its own font where the LibSharedMedia
--- widget is there (RealUI_Config ships it; it wants name -> path), a plain
--- list of names elsewhere.
local function FontOption(order)
    local lsm = _G.LibStub("LibSharedMedia-3.0", true)
    local gui = _G.LibStub("AceGUI-3.0", true)
    local hasWidget = gui and gui:GetWidgetVersion("LSM30_Font") ~= nil
    return NeedsReload(Set, {
        type = "select", name = L["Font_Name"], order = order,
        hidden = not lsm,
        dialogControl = hasWidget and "LSM30_Font" or nil,
        values = function()
            local fonts = lsm:HashTable("font")
            if hasWidget then return fonts end
            local names = {}
            for name in _G.next, fonts do names[name] = name end
            return names
        end,
    })
end

-- An inline group without a name: only there for the path to name.size.
local function NameSizeOption(order, desc)
    return {
        type = "group", name = "", inline = true, order = order,
        args = {
            size = {
                type = "range", name = L["General_NameSize"], min = 8, max = 20, step = 1, order = 1,
                desc = desc,
            },
        },
    }
end

local function AuraGroupOptions(displayName, order, maxCap)
    return {
        type = "group", name = displayName, inline = true, order = order,
        args = {
            enabled = { type = "toggle", name = L["General_Enabled"], order = 1 },
            max = { type = "range", name = L["Auras_MaxShown"], min = 1, max = maxCap, step = 1, order = 2 },
            position = {
                type = "select", name = L["Auras_Anchor"], order = 3,
                values = private.auraPositionNames,
            },
            offset = {
                type = "group", name = L["Auras_Offset"], inline = true, order = 4,
                args = {
                    x = { type = "range", name = "X", min = -80, max = 80, step = 1, order = 1 },
                    y = { type = "range", name = "Y", min = -80, max = 80, step = 1, order = 2 },
                },
            },
        },
    }
end

--[[ B163: always-show / never-show spell lists for My debuffs.
     Spells are added by ID, or by name for anything in the player's spellbook
     (C_Spell.GetSpellInfo resolves names only for known spells). ]]
local function SpellLabel(spellID)
    local name = _G.C_Spell.GetSpellName(spellID) or _G.UNKNOWN
    local icon = _G.C_Spell.GetSpellTexture(spellID)
    return (icon and ("|T%s:16:16:0:0:64:64:4:60:4:60|t "):format(icon) or "") .. name .. " (" .. spellID .. ")"
end

local function ResolveSpellInput(text)
    text = text and _G.strtrim(text) or ""
    if text == "" then return end
    local info = _G.C_Spell.GetSpellInfo(_G.tonumber(text) or text)
    return info and info.spellID
end

local function SpellListOptions(listKey, displayName, desc, order)
    local selected
    local function List()
        return NP.db.profile.enemy.auras.myDebuffs[listKey]
    end
    return {
        type = "group", name = displayName, inline = true, order = order,
        args = {
            desc = { type = "description", name = desc, order = 0 },
            add = {
                type = "input", name = L["SpellList_Add"], order = 1,
                desc = L["SpellList_AddDesc"],
                get = function() return "" end,
                set = function(_, text)
                    local spellID = ResolveSpellInput(text)
                    if spellID then
                        List()[spellID] = true
                        RefreshAll()
                    else
                        _G.print("|cff30d0ffRealUI Nameplates|r: " .. L["Chat_SpellNotFound"]:format(_G.tostring(text)))
                    end
                end,
            },
            spells = {
                type = "select", name = L["SpellList_Spells"], order = 2,
                values = function()
                    local values = {}
                    for spellID, enabled in _G.next, List() do
                        if enabled then values[spellID] = SpellLabel(spellID) end
                    end
                    return values
                end,
                get = function() return selected end,
                set = function(_, spellID) selected = spellID end,
            },
            remove = {
                type = "execute", name = L["SpellList_Remove"], order = 3,
                desc = L["SpellList_RemoveDesc"] .. " " .. L["SpellList_NothingPicked"],
                disabled = function() return not (selected and List()[selected]) end,
                func = function()
                    List()[selected] = nil
                    selected = nil
                    RefreshAll()
                end,
            },
            -- Text, as a greyed button has no tooltip.
            removeLocked = {
                type = "description", name = L["SpellList_NothingPicked"], order = 4, arg = "lock",
                hidden = function() return (selected and List()[selected]) and true or false end,
            },
        },
    }
end

local function MyDebuffOptions(order)
    local options = AuraGroupOptions(L["Auras_MyDebuffs"], order, 12)
    local args = options.args
    args.show = {
        type = "select", name = L["Auras_Show"], order = 1.5,
        desc = L["Auras_ShowDesc"],
        values = { important = L["Auras_ShowImportant"], all = L["Auras_ShowAll"] },
        sorting = { "important", "all" },
    }
    args.sort = {
        type = "select", name = L["Auras_SortBy"], order = 1.6,
        desc = L["Auras_SortByDesc"],
        values = private.auraSortNames,
    }
    args.alwaysShow = SpellListOptions("alwaysShow", L["SpellList_Always"],
        L["SpellList_AlwaysDesc"], 5)
    args.neverShow = SpellListOptions("neverShow", L["SpellList_Never"],
        L["SpellList_NeverDesc"], 6)
    return options
end

local function BuildOptions()
    return {
        type = "group",
        name = "RealUI Nameplates",
        get = Get, set = Set,
        childGroups = "tab",
        args = {
            scopeNote = {
                type = "description", order = 0, fontSize = "medium",
                name = L["General_SavedFor"],
            },
            enemy = {
                type = "group", name = L["Pages_Enemy"], order = 10,
                args = {
                    health = {
                        type = "group", name = L["Health_Bar"], inline = true, order = 10,
                        args = {
                            width  = { type = "range", name = L["General_Width"],  min = 60, max = 220, step = 1, order = 1 },
                            height = { type = "range", name = L["General_Height"], min = 4,  max = 30,  step = 1, order = 2 },
                            absorb = { type = "toggle", name = L["Health_Absorb"], order = 3 },
                        },
                    },
                    execute = {
                        type = "group", name = L["Execute_Range"], inline = true, order = 20,
                        args = {
                            enabled   = { type = "toggle", name = L["General_Enabled"], order = 1 },
                            threshold = { type = "range", name = L["Execute_Threshold"], min = 0.1, max = 0.5, step = 0.05, isPercent = true, order = 2 },
                        },
                    },
                    classPower = {
                        type = "group", name = L["ClassPower_Title"], inline = true, order = 25,
                        args = {
                            enabled = {
                                type = "toggle", name = L["General_Enabled"], order = 1,
                                desc = L["ClassPower_EnabledDesc"],
                            },
                            height = { type = "range", name = L["General_Height"], min = 2, max = 8, step = 1, order = 2 },
                            position = {
                                type = "select", name = L["ClassPower_Position"], order = 3,
                                desc = L["ClassPower_PositionDesc"],
                                values = { inside = L["ClassPower_Inside"], below = L["ClassPower_Below"] },
                                sorting = { "inside", "below" },
                            },
                        },
                    },
                    castbar = {
                        type = "group", name = L["Castbar_Title"], inline = true, order = 30,
                        args = {
                            enabled = { type = "toggle", name = L["General_Enabled"], order = 1 },
                            icon    = { type = "toggle", name = L["Castbar_Icon"], order = 2 },
                            height  = { type = "range", name = L["General_Height"], min = 3, max = 20, step = 1, order = 3 },
                            colors = {
                                type = "group", name = L["Castbar_Colors"], inline = true, order = 4,
                                get = GetColor, set = SetColor,
                                args = {
                                    interruptReady    = {
                                        type = "color", name = L["Castbar_InterruptReady"], order = 1,
                                        desc = L["Castbar_InterruptReadyDesc"],
                                    },
                                    interruptNotReady = {
                                        type = "color", name = L["Castbar_InterruptNotReady"], order = 2,
                                        desc = L["Castbar_InterruptNotReadyDesc"],
                                    },
                                    empowered         = { type = "color", name = L["Castbar_Empowered"], order = 3 },
                                    uninterruptible   = NeedsReload(SetColor, {
                                        type = "color", name = L["Castbar_Uninterruptible"], order = 4,
                                    }),
                                    interrupted       = NeedsReload(SetColor, {
                                        type = "color", name = L["Castbar_Interrupted"], order = 5,
                                    }),
                                },
                            },
                        },
                    },
                    power = {
                        type = "group", name = L["PowerBar_Title"], inline = true, order = 35,
                        args = {
                            enabled = {
                                type = "toggle", name = L["General_Enabled"], order = 1,
                                desc = L["PowerBar_EnabledDesc"],
                            },
                        },
                    },
                    auras = {
                        type = "group", name = L["Auras_Title"], inline = true, order = 40,
                        args = {
                            size = NeedsReload(Set, {
                                type = "range", name = L["Auras_IconSize"], min = 12, max = 32, step = 1,
                                order = 1,
                            }),
                            myDebuffs    = MyDebuffOptions(2),
                            crowdControl = AuraGroupOptions(L["Auras_CrowdControl"], 3, 8),
                            buffs        = AuraGroupOptions(L["Auras_Buffs"], 4, 8),
                        },
                    },
                    texts = {
                        type = "group", name = L["Texts_Title"], inline = true, order = 50,
                        args = {
                            name = NameSizeOption(0, L["Texts_NameSizeDesc"]),
                            healthPercent = {
                                type = "toggle", name = L["Texts_HealthPercent"], order = 1,
                                desc = L["Texts_HealthPercentDesc"],
                            },
                            healthValues  = {
                                type = "toggle", name = L["Texts_HealthValues"], order = 1.5,
                                desc = L["Texts_HealthValuesDesc"],
                            },
                            level         = {
                                type = "toggle", name = L["Texts_Level"], order = 1.7,
                                desc = L["Texts_LevelDesc"],
                            },
                            spellName     = { type = "toggle", name = L["Texts_SpellName"], order = 2 },
                            castTarget    = {
                                type = "toggle", name = L["Texts_CastTarget"], order = 3,
                                desc = L["Texts_CastTargetDesc"],
                            },
                        },
                    },
                    markers = {
                        type = "group", name = L["Markers_Title"], inline = true, order = 60,
                        args = {
                            quest    = { type = "toggle", name = L["Markers_Quest"], order = 1 },
                            raidIcon = { type = "toggle", name = L["Markers_RaidIcon"], order = 2 },
                            rare     = { type = "toggle", name = L["Markers_Rare"], order = 3 },
                            stealthDetection = {
                                type = "toggle", name = L["Markers_Stealth"], order = 4,
                                desc = L["Markers_StealthDesc"],
                            },
                        },
                    },
                    colors = {
                        type = "group", name = L["Colors_Title"], inline = true, order = 70,
                        get = GetColor, set = SetColor,
                        args = {
                            execute = {
                                type = "color", name = L["Colors_Execute"], order = 1,
                                desc = L["Colors_ExecuteDesc"],
                            },
                            executeCombat = {
                                type = "color", name = L["Colors_ExecuteCombat"], order = 1.5,
                                desc = L["Colors_ExecuteCombatDesc"],
                            },
                            cast    = {
                                type = "color", name = L["Colors_Cast"], order = 2,
                                desc = L["Colors_CastDesc"],
                            },
                            tapped  = { type = "color", name = L["Colors_Tapped"], order = 3 },
                            threat = {
                                type = "group", name = L["Threat_Title"], inline = true, order = 4,
                                args = {
                                    enabled    = { type = "toggle", name = L["Threat_Enabled"], get = Get, set = Set, order = 1 },
                                    warning    = { type = "color", name = L["Threat_Warning"], order = 2 },
                                    transition = { type = "color", name = L["Threat_Transition"], order = 3 },
                                    safe       = { type = "color", name = L["Threat_Safe"], order = 4 },
                                    offtank    = { type = "color", name = L["Threat_OffTank"], order = 5 },
                                },
                            },
                            reaction = {
                                type = "group", name = L["Reaction_Title"], inline = true, order = 5,
                                args = {
                                    desc = {
                                        type = "description", order = 0,
                                        name = L["Reaction_Desc"],
                                    },
                                    hostile    = { type = "color", name = L["Reaction_Hostile"], order = 1 },
                                    unfriendly = { type = "color", name = L["Reaction_Unfriendly"], order = 2 },
                                    neutral    = { type = "color", name = L["Reaction_Neutral"], order = 3 },
                                    friendly   = { type = "color", name = L["Reaction_Friendly"], order = 4 },
                                },
                            },
                        },
                    },
                },
            },
            friendly = {
                type = "group", name = L["Pages_Friendly"], order = 20,
                args = {
                    desc = { type = "description", name = L["Friendly_Desc"], order = 0 },
                    name = NameSizeOption(0.3),
                    -- The game's own option, off by default: nothing saved here. The
                    -- game does not take a change to it from an addon in combat.
                    showNPCs = {
                        type = "toggle", name = L["Friendly_NPCs"], order = 0.5,
                        desc = L["Friendly_NPCsDesc"],
                        disabled = function() return _G.InCombatLockdown() end,
                        get = function() return _G.C_CVar.GetCVarBool("nameplateShowFriendlyNpcs") end,
                        set = function(_, value)
                            if _G.InCombatLockdown() then return end
                            _G.C_CVar.SetCVar("nameplateShowFriendlyNpcs", value and "1" or "0")
                        end,
                    },
                    showTitles = {
                        type = "toggle", name = L["Friendly_Titles"], order = 0.6,
                        desc = L["Friendly_TitlesDesc"],
                    },
                    showInInstances = {
                        type = "toggle", name = L["Friendly_Instances"], order = 1,
                        desc = L["Friendly_InstancesDesc"],
                    },
                    targetGlow = { type = "toggle", name = L["Friendly_TargetGlow"], order = 2 },
                },
            },
            alpha = {
                type = "group", name = L["Pages_Alpha"], order = 30,
                args = {
                    outOfRange = { type = "range", name = L["Alpha_OutOfRange"], min = 0.1, max = 1, step = 0.05, order = 1 },
                    noCombat   = { type = "range", name = L["Alpha_NoCombat"], min = 0.1, max = 1, step = 0.05, order = 2 },
                    notTarget  = { type = "range", name = L["Alpha_NotTarget"], min = 0.1, max = 1, step = 0.05, order = 3 },
                    casting    = { type = "range", name = L["Alpha_Casting"], min = 0.1, max = 1, step = 0.05, order = 4,
                        desc = L["Alpha_CastingDesc"] },
                },
            },
            target = {
                type = "group", name = L["Pages_Target"], order = 40,
                get = GetColor, set = SetColor,
                args = {
                    highlight = { type = "color", name = L["Target_Highlight"], order = 1 },
                },
            },
            font = {
                type = "group", name = L["Pages_Font"], order = 50,
                args = {
                    name = FontOption(1),
                    outline = NeedsReload(Set, {
                        type = "select", name = L["Font_Outline"], order = 2,
                        values = { [""] = L["Font_OutlineNone"], OUTLINE = L["Font_OutlineThin"], THICKOUTLINE = L["Font_OutlineThick"] },
                        sorting = { "", "OUTLINE", "THICKOUTLINE" },
                    }),
                    shadow = NeedsReload(Set, { type = "toggle", name = L["Font_Shadow"], order = 3 }),
                },
            },
        },
    }
end

-- Public: RealUI_Config embeds this into the RealUI options tree.
function NP:GetConfigOptions()
    return BuildOptions()
end

local registered = false
local function EnsureRegistered()
    local registry = _G.LibStub("AceConfigRegistry-3.0", true)
    local dialog = _G.LibStub("AceConfigDialog-3.0", true)
    if not (registry and dialog) then return false end
    if not registered then
        registered = true
        registry:RegisterOptionsTable("RealUI_Nameplates", BuildOptions)
    end
    return true
end

function private.OpenConfig()
    local prefix = "|cff30d0ffRealUI Nameplates|r: "
    if not NP:IsEnabled() then
        _G.print(prefix .. L["Chat_StandingDown"])
        return
    end
    -- AceConfig ships in RealUI_Config, which loads on demand and, as from
    -- /realui, not in combat.
    if not EnsureRegistered() then
        if _G.InCombatLockdown() then
            _G.print(prefix .. L["Chat_NotFirstInCombat"])
            return
        end
        _G.C_AddOns.LoadAddOn("RealUI_Config")
    end
    if EnsureRegistered() then
        local dialog = _G.LibStub("AceConfigDialog-3.0")
        dialog:Open("RealUI_Nameplates")
        local RealUI, window = _G.RealUI, dialog.OpenFrames["RealUI_Nameplates"]
        if RealUI and RealUI.HookReloadPrompt and window then
            RealUI:HookReloadPrompt(window.frame)
        end
    else
        _G.print(prefix .. L["Chat_NoAceConfig"])
    end
end

--[[ The addon's entry in Blizzard's Settings > AddOns, there from login
     (B372, SP-D3). AceConfig may not exist yet at login, so AddToBlizOptions
     cannot make it: the entry is a small page with a button for the window. ]]--
do
    local page = _G.CreateFrame("Frame")
    page:Hide()
    local title = page:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("RealUI Nameplates")
    local text = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    text:SetText(L["Window_OwnWindow"])

    local button = _G.CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    button:SetSize(180, 24)
    button:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -12)
    button:SetText(L["Window_Open"])
    button:SetScript("OnClick", function()
        if _G.InCombatLockdown() then
            _G.print("|cff30d0ffRealUI Nameplates|r: " .. L["Chat_NotInCombat"])
            return
        end
        private.OpenConfig()
    end)
    local Skin = _G.Aurora and _G.Aurora.Skin
    if Skin and Skin.UIPanelButtonTemplate then
        Skin.UIPanelButtonTemplate(button)
    end

    _G.Settings.RegisterAddOnCategory(_G.Settings.RegisterCanvasLayoutCategory(page, "RealUI Nameplates"))
end
