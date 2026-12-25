local _, private = ...

-- Lua Globals --
-- luacheck: globals ipairs next tremove tinsert
-- luacheck: globals tostring tonumber

-- Libs --
local ACR = _G.LibStub("AceConfigRegistry-3.0")
local LSM = _G.LibStub("LibSharedMedia-3.0")

-- RealUI --
local RealUI = _G.RealUI
local L = RealUI.L
-- local round = RealUI.Round

local _CombatFader = RealUI:GetModule("CombatFader")
local FramePoint = RealUI:GetModule("FramePoint")
local order = 0

local ValidateOffset = private.ValidateOffset
local LockNote = private.LockNote
local options = private.options
local debug = private.debug

local optArgs = options.RealUI.args
optArgs.profiles = private.unifiedProfilePage or _G.LibStub("AceDBOptions-3.0"):GetOptionsTable(RealUI.db)

-- Only enhance with LibDualSpec if we fell back to the old table
if not private.unifiedProfilePage then
    _G.LibStub("LibDualSpec-1.0"):EnhanceOptions(optArgs.profiles, RealUI.db)
end

-- Profile Unification Evaluation comment block removed — superseded by Unified Profile Page (UPP).
-- The UPP (private.unifiedProfilePage) now provides all profile scope descriptions and controls.



-- The page of a suite addon that is not loaded says so. Its one switch is on
-- the Components page (SP-D10).
local function CreateAddonSection(name, args)
    debug("CreateAddonSection", name, args)

    local hide = false

    if not args then
        local addonName = "RealUI_" .. name
        local _, _, _, _, reason = _G.C_AddOns.GetAddOnInfo(addonName)
        hide = reason == "MISSING"
        args = {
            state = {
                name = L["Pages_OffCharacter"]:format(addonName),
                type = "description",
                fontSize = "medium",
                order = 1,
            },
            components = {
                name = L["Pages_OpenComponents"],
                type = "execute",
                func = function() private.OpenPage("components") end,
                order = 2,
            },
        }
    end

    return {
        name = L[name],
        type = "group",
        hidden = hide,
        order = order,
        args = args
    }
end

do -- Overview, Infobar, Components
    debug("Adv Infobar")
    do
        local MODNAME = "Infobar"
        local Infobar = RealUI:GetModule(MODNAME)
        local allEnabled, allLabeled, allIcons
        local progress
        local infobar = {
            name = L["Infobar"],
            desc = L["Infobar_PageDesc"],
            type = "group",
            args = {
                header = {
                    name = L["Infobar"],
                    type = "header",
                    order = 10,
                },
                desc = {
                    name = L["Infobar_PageDesc"],
                    type = "description",
                    fontSize = "medium",
                    order = 20,
                },
                enabled = {
                    name = L["Infobar_Lock"],
                    desc = L["Infobar_LockDesc"],
                    type = "toggle",
                    get = function() return Infobar.locked end,
                    set = function(info, value)
                        if value then
                            Infobar:Lock()
                        else
                            Infobar:Unlock()
                        end
                    end,
                    order = 30,
                },
                gap1 = {
                    name = " ",
                    type = "description",
                    order = 31,
                },
                bgAlpha = {
                    name = L["Infobar_BackgroundOpacity"],
                    desc = L["Infobar_BackgroundOpacityDesc"],
                    type = "range",
                    isPercent = true,
                    min = 0, max = 1, step = 0.05,
                    get = function(info) return Infobar.db.profile.bgAlpha end,
                    set = function(info, value)
                        Infobar.db.profile.bgAlpha = value
                        Infobar:SettingsUpdate(info[#info])
                    end,
                    order = 34,
                },
                statusBarLocked = LockNote(39, L["Infobar_NoProgress"], function()
                    return not Infobar.db.profile.blocks.realui.progress.enabled
                end),
                statusBar = {
                    name = L["Infobar_ShowStatusBar"],
                    desc = L["Infobar_ShowStatusBarDesc"]
                        .. "\n\n" .. L["Infobar_DisabledNoProgress"],
                    type = "toggle",
                    disabled = function() return not Infobar.db.profile.blocks.realui.progress.enabled end,
                    get = function() return Infobar.db.profile.showBars end,
                    set = function(info, value)
                        Infobar.db.profile.showBars = value
                        Infobar:SettingsUpdate(info[#info], progress)
                    end,
                    order = 40,
                },
                gap2 = {
                    name = " ",
                    type = "description",
                    order = 41,
                },
                HideStatusBarMaxLevel = {
                    name = L["Infobar_HideStatusBarMaxLevel"],
                    desc = L["Infobar_HideStatusBarMaxLevelDesc"]
                        .. "\n\n" .. L["Infobar_DisabledNoProgress"],
                    type = "toggle",
                    disabled = function() return not Infobar.db.profile.blocks.realui.progress.enabled end,
                    get = function() return Infobar.db.profile.HideStatusBarMaxLevel end,
                    set = function(info, value)
                        Infobar.db.profile.HideStatusBarMaxLevel = value
                        Infobar:SettingsUpdate(info[#info], progress)
                    end,
                    order = 42,
                },
                gap3 = {
                    name = " ",
                    type = "description",
                    order = 43,
                },
                inCombat = {
                    name = L["Infobar_CombatTooltips"],
                    desc = L["Infobar_CombatTooltipsDesc"],
                    type = "toggle",
                    get = function() return Infobar.db.profile.combatTips end,
                    set = function(info, value)
                        Infobar.db.profile.combatTips = value
                    end,
                    order = 50,
                },
                blockGap = {
                    name = L["Infobar_BlockGap"],
                    desc = L["Infobar_BlockGapDesc"],
                    type = "input",
                    width = "half",
                    get = function(info) return _G.tostring(Infobar.db.profile.blockGap) end,
                    set = function(info, value)
                        value = ValidateOffset(value)
                        Infobar.db.profile.blockGap = value
                        Infobar:SettingsUpdate(info[#info])
                    end,
                    order = 52,
                },
                --[[ B124: the infobar font had no settings anywhere.

                     The family always followed RealUI's chat font with no way
                     to override it, and the size was derived from the bar
                     height — so changing the bar height silently changed the
                     font size, and nothing in the UI could change it directly.
                     Font Scale (on Appearance) was the nearest thing and it does
                     not touch the infobar at all (verified 2026-08-24: its
                     whole implementation covers chat, the tracker's scale, and
                     GameTooltip). ]]
                fontGroup = {
                    name = L["CombatText_FontFace"],
                    type = "group",
                    inline = true,
                    order = 55,
                    args = {
                        face = {
                            name = L["CombatText_FontFace"],
                            desc = L["Infobar_FontDesc"],
                            type = "select",
                            dialogControl = "LSM30_Font",
                            values = function()
                                -- The LSM30_Font widget takes name -> font PATH
                                -- (it renders each entry in that font, and the
                                -- selected value through SetFont), so the extra
                                -- entry has to carry a real path too. A label
                                -- here was passed straight to SetFont and threw
                                -- "Invalid font asset (Use RealUI's font)".
                                local list = {}
                                for key, value in next, _G.AceGUIWidgetLSMlists.font do
                                    list[key] = value
                                end
                                list["default"] = Infobar:GetDefaultFontPath()
                                return list
                            end,
                            get = function()
                                return Infobar.db.profile.font.face or "default"
                            end,
                            set = function(_, value)
                                Infobar.db.profile.font.face = value
                                Infobar:SettingsUpdate("font")
                            end,
                            order = 1,
                        },
                        size = {
                            name = L["CombatText_FontSize"],
                            desc = L["Infobar_FontSizeDesc"],
                            type = "range",
                            min = 0, max = 20, step = 1,
                            get = function()
                                return Infobar.db.profile.font.size or 0
                            end,
                            set = function(_, value)
                                Infobar.db.profile.font.size = value
                                Infobar:SettingsUpdate("font")
                            end,
                            order = 2,
                        },
                    },
                },
                blocks = {
                    name = L["Infobar_Blocks"],
                    type = "group",
                    inline = true,
                    order = 60,
                    args = {
                        enableAll = {
                            name = L["Infobar_AllBlocks"],
                            desc = L["General_EnabledDesc"]:format(L["Infobar_AllBlocks"]),
                            type = "toggle",
                            tristate = true,
                            get = function() return allEnabled end,
                            -- B91: `IterateBlocks` returns `next, orderedBlocks`
                            -- — an ARRAY — so it yields (index, block), not
                            -- (dataObj, block). Binding the index as `dataObj`
                            -- fed a number into AddBlock, which keyed
                            -- `blocksByData` by it, built a block whose
                            -- `.dataObj` was a number, and then blew up in
                            -- `SortBlocks` on `block1.dataObj.name`. The real
                            -- data object is on the block.
                            set = function(data, value)
                                for _, block in Infobar:IterateBlocks() do
                                    local dataObj = block.dataObj
                                    local blockInfo = Infobar:GetBlockInfo(block.name, dataObj)
                                    if blockInfo.enabled ~= -1 then
                                        if value then
                                            Infobar:AddBlock(block.name, dataObj, blockInfo)
                                        elseif blockInfo.enabled then
                                            Infobar:RemoveBlock(block.name, dataObj, blockInfo)
                                        end
                                        blockInfo.enabled = not not value
                                    end
                                end
                                allEnabled = not not value
                            end,
                            order = 1,
                        },
                        showLabel = {
                            name = L["Infobar_ShowLabel"],
                            type = "toggle",
                            tristate = true,
                            get = function() return allLabeled end,
                            -- Same (index, block) correction as the toggle above.
                            set = function(info, value)
                                for _, block in Infobar:IterateBlocks() do
                                    local blockInfo = Infobar:GetBlockInfo(block.name, block.dataObj)
                                    if blockInfo.enabled ~= -1 then
                                        blockInfo.showLabel = not not value
                                        -- Fake blocks (disabled data sources)
                                        -- are plain tables with no mixin.
                                        if blockInfo.enabled and block.AdjustElements then
                                            block:AdjustElements(blockInfo)
                                        end
                                    end
                                end
                                allLabeled = not not value
                            end,
                            order = 2,
                        },
                        showIcon = {
                            name = L["Infobar_ShowIcon"],
                            type = "toggle",
                            tristate = true,
                            get = function() return allIcons end,
                            -- Same (index, block) correction as the toggles above.
                            set = function(info, value)
                                for _, block in Infobar:IterateBlocks() do
                                    local blockInfo = Infobar:GetBlockInfo(block.name, block.dataObj)
                                    if blockInfo.enabled ~= -1 then
                                        blockInfo.showIcon = not not value
                                        -- Fake blocks (disabled data sources)
                                        -- are plain tables with no mixin.
                                        if blockInfo.enabled and block.AdjustElements then
                                            block:AdjustElements(blockInfo)
                                        end
                                    end
                                end
                                allIcons = not not value
                            end,
                            order = 3,
                        },
                        realui = {
                            name = L["Infobar_BlocksRealUI"],
                            type = "header",
                            order = 10,
                        },
                        other = {
                            name = L["Infobar_BlocksOther"],
                            type = "header",
                            order = 110,
                        },
                    }
                }
            },
        }
        optArgs.infobar = infobar
        infobar.args.blocks.args.blockLocked = LockNote(4, L["Infobar_BlockLocked"], function()
            for _, block in Infobar:IterateBlocks() do
                if not Infobar:GetBlockInfo(block.name, block.dataObj).enabled then return true end
            end
        end)

        local realuiOrder, otherOrder = 10, 110
        local numBlocks, numEnabled, numLabeled, numIcons = 0, 0, 0, 0
        for index, block in Infobar:IterateBlocks() do
            local name = block.name
            if name == "progress" then
                progress = block
            end
            local blockInfo = Infobar:GetBlockInfo(name, block.dataObj)
            if blockInfo.enabled ~= -1 then
                numBlocks = numBlocks + 1
                local displayName = block.dataObj.name or name

                --[[ Order comes from a per-category counter ALONE.
                     It used to be `base + index`, mixing a per-category
                     counter that steps by 5 with the block's position in the
                     full ordered list, which steps by 1 and counts the other
                     category's blocks too. Two entries could then land on the
                     same order, and AceConfigDialog lays same-order widgets
                     over each other — which is what a "Show label" checkbox
                     that is invisible but still clickable, and that steals the
                     neighbouring row's checkbox when clicked, actually is.
                     Each block owns a clean band of 5. ]]
                local blockOrder
                if block.dataObj.type == "RealUI" then
                    realuiOrder = realuiOrder + 5
                    blockOrder = realuiOrder
                else
                    otherOrder = otherOrder + 5
                    blockOrder = otherOrder
                end
                infobar.args.blocks.args[name.."Toggle"] = {
                    name = displayName,
                    desc = L["General_EnabledDesc"]:format(displayName),
                    type = "toggle",
                    get = function() return blockInfo.enabled end,
                    set = function(data, value)
                        if value then
                            block = Infobar:AddBlock(name, block.dataObj, blockInfo)
                        else
                            Infobar:RemoveBlock(name, block.dataObj, blockInfo)
                        end
                        allEnabled = nil
                        blockInfo.enabled = value
                    end,
                    order = blockOrder,
                }
                infobar.args.blocks.args[name.."Label"] = {
                    name = L["Infobar_ShowLabel"],
                    desc = L["Infobar_DisabledNoBlock"],
                    type = "toggle",
                    disabled = function() return not blockInfo.enabled end,
                    get = function() return blockInfo.showLabel end,
                    set = function(data, value)
                        allLabeled = nil
                        blockInfo.showLabel = value
                        if block.AdjustElements then
                            block:AdjustElements(blockInfo)
                        end
                    end,
                    order = blockOrder + 1,
                }
                infobar.args.blocks.args[name.."Icon"] = {
                    name = L["Infobar_ShowIcon"],
                    desc = L["Infobar_DisabledNoBlock"],
                    type = "toggle",
                    disabled = function() return not blockInfo.enabled end,
                    get = function() return blockInfo.showIcon end,
                    set = function(data, value)
                        allIcons = nil
                        blockInfo.showIcon = value
                        if block.AdjustElements then
                            block:AdjustElements(blockInfo)
                        end
                    end,
                    order = blockOrder + 2,
                }
                if blockInfo.enabled then
                    numEnabled = numEnabled + 1
                end

                if  blockInfo.showLabel then
                    numLabeled = numLabeled + 1
                end

                if blockInfo.showIcon then
                    numIcons = numIcons + 1
                end
            end
        end
        if numEnabled == 0 then
            allEnabled = false
        elseif numEnabled == numBlocks then
            allEnabled = true
        else
            allEnabled = nil
        end

        if numLabeled == 0 then
            allLabeled = false
        elseif numLabeled == numBlocks then
            allLabeled = true
        else
            allLabeled = nil
        end

        if numIcons == 0 then
            allIcons = false
        elseif numIcons == numBlocks then
            allIcons = true
        else
            allIcons = nil
        end

        -- Hearthstone Block Settings
        local function UpdateHearthstones()
            local bar = RealUI:GetModule("Infobar")
            if bar.UpdateHearthstones then -- not while the Infobar is off
                bar:UpdateHearthstones()
            end
        end
        local hearthstones = {
            -- Standard Hearthstones
            [6948] = L["Hearthstone"],
            [110560] = L["Hearthstone_Garrison"],
            [140192] = L["Hearthstone_Dalaran"],
            [141605] = L["Hearthstone_FlightMasterWhistle"],

            -- Class/Racial Teleports
            [556] = L["Hearthstone_AstralRecall"],

            -- Alternate Hearthstones
            [54452] = L["Hearthstone_EtherealPortal"],
            [64488] = L["Hearthstone_InnkeepersDaughter"],
            [93672] = L["Hearthstone_DarkPortal"],
            [142542] = L["Hearthstone_TownPortal"],
            [162973] = L["Hearthstone_GreatfatherWinter"],
            [163045] = L["Hearthstone_HeadlessHorseman"],
            [165669] = L["Hearthstone_LunarElder"],
            [165670] = L["Hearthstone_Peddlefeet"],
            [165802] = L["Hearthstone_NobleGardener"],
            [166746] = L["Hearthstone_FireEater"],
            [166747] = L["Hearthstone_BrewfestReveler"],
            [168907] = L["Hearthstone_Holographic"],
            [172179] = L["Hearthstone_EternalTraveler"],
            [180817] = L["Hearthstone_CypherOfRelocation"],
            [246565] = L["Hearthstone_Cosmic"],

            -- Covenant Hearthstones
            [180290] = L["Hearthstone_NightFae"],
            [182773] = L["Hearthstone_Necrolord"],
            [183716] = L["Hearthstone_Venthyr"],
            [184353] = L["Hearthstone_Kyrian"],

            -- Shadowlands+
            [188952] = L["Hearthstone_Dominated"],
            [190196] = L["Hearthstone_Enlightened"],
            [190237] = L["Hearthstone_BrokerMatrix"],
            [193588] = L["Hearthstone_Timewalker"],

            -- Dragonflight
            [200630] = L["Hearthstone_OhnirWindsage"],
            [206195] = L["Hearthstone_PathOfTheNaaru"],
            [208704] = L["Hearthstone_DeepdwellerEarthen"],
            [209035] = L["Hearthstone_Flame"],
            [212337] = L["Hearthstone_StoneOfTheHearth"],

            -- The War Within
            [228940] = L["Hearthstone_NotoriousThread"],
        }
        -- The game's own name once it has loaded the item, ours until then.
        local function GetHearthstoneNames()
            local names = {}
            for id, name in next, hearthstones do
                -- 556 is a spell
                names[id] = id ~= 556 and _G.C_Item.GetItemNameByID(id) or name
            end
            return names
        end
        infobar.args.hearthstoneSettings = {
            name = L["Hearthstone_Settings"],
            type = "group",
            inline = true,
            order = 70,
            args = {
                header = {
                    name = L["Hearthstone"],
                    type = "header",
                    order = 1,
                },
                primaryHS = {
                    name = L["Hearthstone_Primary"],
                    desc = L["Hearthstone_PrimaryDesc"],
                    type = "select",
                    values = GetHearthstoneNames,
                    get = function()
                        return RealUI.db.profile.infobar.hearthstone.primary
                    end,
                    set = function(info, value)
                        RealUI.db.profile.infobar.hearthstone.primary = value
                        UpdateHearthstones()
                    end,
                    order = 10,
                },
                secondaryHS = {
                    name = L["Hearthstone_Secondary"],
                    desc = L["Hearthstone_SecondaryDesc"],
                    type = "select",
                    values = GetHearthstoneNames,
                    get = function()
                        return RealUI.db.profile.infobar.hearthstone.secondary
                    end,
                    set = function(info, value)
                        RealUI.db.profile.infobar.hearthstone.secondary = value
                        UpdateHearthstones()
                    end,
                    order = 20,
                },
            }
        }

        local function GetRepairMountNames()
            local mounts = {}
            for _, mount in ipairs(RealUI:GetRepairMounts()) do
                mounts[mount.id] = mount.name
            end
            if next(mounts) == nil then
                mounts[280] = L["Repair_MammothHorde"]
                mounts[284] = L["Repair_MammothAlliance"]
            end
            mounts[0] = _G.NONE -- the setup wizard offers it too
            return mounts
        end

        -- Durability Block Settings
        infobar.args.durabilitySettings = {
            name = L["Repair_Settings"],
            type = "group",
            inline = true,
            order = 80,
            args = {
                autoRepairHeader = {
                    name = L["Repair_Header"],
                    type = "header",
                    order = 0.1,
                },
                autoRepair = {
                    name = L["Repair_Automatic"],
                    desc = L["Repair_AutomaticDesc"],
                    type = "toggle",
                    order = 0.2,
                    get = function()
                        return RealUI.db.profile.infobar.autoRepair.enabled
                    end,
                    set = function(info, value)
                        RealUI.db.profile.infobar.autoRepair.enabled = value
                    end,
                },
                autoRepairGuild = {
                    name = L["Repair_GuildFunds"],
                    desc = L["Repair_GuildFundsDesc"],
                    type = "toggle",
                    order = 0.3,
                    disabled = function()
                        return not RealUI.db.profile.infobar.autoRepair.enabled
                    end,
                    get = function()
                        return RealUI.db.profile.infobar.autoRepair.useGuildFunds
                    end,
                    set = function(info, value)
                        RealUI.db.profile.infobar.autoRepair.useGuildFunds = value
                    end,
                },
                autoRepairConfirm = {
                    name = L["Repair_AskAbove"],
                    desc = L["Repair_AskAboveDesc"],
                    type = "range",
                    min = 0, max = 1000000,
                    softMin = 0, softMax = 50000,
                    step = 1, bigStep = 500,
                    order = 0.4,
                    disabled = function()
                        return not RealUI.db.profile.infobar.autoRepair.enabled
                    end,
                    get = function()
                        return RealUI.db.profile.infobar.autoRepair.confirmAbove
                    end,
                    set = function(info, value)
                        RealUI.db.profile.infobar.autoRepair.confirmAbove = value
                    end,
                },
                autoRepairLocked = LockNote(0.5, L["General_LockedBy"]:format(L["Repair_Automatic"]), function()
                    return not RealUI.db.profile.infobar.autoRepair.enabled
                end),
                header = {
                    name = L["Repair_Mount"],
                    type = "header",
                    order = 1,
                },
                repairMount = {
                    name = L["Repair_Mount"],
                    desc = L["Repair_MountDesc"],
                    type = "select",
                    values = GetRepairMountNames,
                    -- A mount this character does not own summons nothing: None,
                    -- as the setup wizard shows it.
                    get = function()
                        local mountID = RealUI:GetRepairMount()
                        return GetRepairMountNames()[mountID] and mountID or 0
                    end,
                    set = function(info, value)
                        RealUI.db.profile.infobar.repairMount = value
                    end,
                    order = 10,
                },
            }
        }
    end
    -- B17: enable/disable the suite's optional component ADDONS from settings
    -- instead of the AddOn list. Per-character, same scope as the AddOn list's
    -- default; changes need a /reload (addons cannot unload live).
    do
        local componentAddons = {
            {addon = "RealUI_ActionBars", label = _G.ACTIONBARS_LABEL,
                blurb = L["Components_ActionBarsDesc"]},
            {addon = "RealUI_Auras", label = L["Pages_Auras"],
                blurb = L["Components_AurasDesc"]},
            {addon = "RealUI_Chat", label = _G.CHAT,
                blurb = L["Components_ChatDesc"]},
            {addon = "RealUI_CombatText", label = L["CombatText"],
                blurb = L["Components_CombatTextDesc"]},
            {addon = "RealUI_Inventory", label = L["Inventory"],
                blurb = L["Components_InventoryDesc"]},
            {addon = "RealUI_Nameplates", label = L["Pages_Nameplates"],
                blurb = L["Components_NameplatesDesc"]},
            {addon = "RealUI_Tooltips", label = L["Tooltips"],
                blurb = L["Components_TooltipsDesc"]},
            {addon = "RealUI_Tracker", label = L["Pages_Tracker"],
                blurb = L["Components_TrackerDesc"]},
        }

        local function AddonExists(name)
            if _G.C_AddOns.DoesAddOnExist then
                return _G.C_AddOns.DoesAddOnExist(name)
            end
            local ok, info = _G.pcall(_G.C_AddOns.GetAddOnInfo, name)
            return ok and info ~= nil
        end

        local componentArgs = {
            desc = {
                name = L["Components_Intro"],
                type = "description",
                fontSize = "medium",
                order = 0.5,
            },
        }
        for index, comp in next, componentAddons do
            if AddonExists(comp.addon) then
                componentArgs[comp.addon] = RealUI.NeedsReload({
                    name = comp.label,
                    desc = comp.blurb,
                    type = "toggle",
                    width = "full",
                    order = index * 10,
                    get = function()
                        return _G.C_AddOns.GetAddOnEnableState(comp.addon, RealUI.GetAddonCharacter()) == _G.Enum.AddOnEnableState.All
                    end,
                    set = function(_, value)
                        if value then
                            _G.C_AddOns.EnableAddOn(comp.addon, RealUI.GetAddonCharacter())
                        else
                            _G.C_AddOns.DisableAddOn(comp.addon, RealUI.GetAddonCharacter())
                        end
                    end,
                })
            end
        end

        optArgs.components = {
            name = L["Pages_Components"],
            desc = L["Components_PageDesc"],
            type = "group",
            args = componentArgs,
        }
    end
    -- What each page holds, in the order of the tree. The titles are the pages'
    -- own; a page this character does not have is left out.
    local pageLines = {
        { "other", L["Overview_PageHuD"] },
        { "unitframes", L["Overview_PageUnitFrames"] },
        { "castbars", L["Overview_PageCastBars"] },
        { "classresource", L["Overview_PageClassResource"] },
        { "actionbars", L["Overview_PageActionBars"] },
        { "auras", L["Overview_PageAuras"] },
        { "nameplates", L["Overview_PageNameplates"] },
        { "infobar", L["Overview_PageInfobar"] },
        { "minimap", L["Overview_PageMinimap"] },
        { "inventory", L["Overview_PageInventory"] },
        { "tooltips", L["Overview_PageTooltips"] },
        { "combatText", L["Overview_PageCombatText"] },
        { "tracker", L["Overview_PageTracker"] },
        { "chat", L["Overview_PageChat"] },
        { "skins", L["Overview_PageAppearance"] },
        { "frames", L["Overview_PageFrames"] },
        { "extras", L["Overview_PageExtras"] },
        { "components", L["Overview_PageComponents"] },
        { "profiles", L["Overview_PageProfiles"] },
        { "systems", L["Overview_PageSystems"] },
    }

    optArgs.overview = {
        name = L["Pages_Overview"],
        type = "group",
        args = {
            intro = {
                name = L["Overview_Intro"],
                type = "description",
                fontSize = "medium",
                order = 0.5,
            },
            displaySetup = {
                name = L["DisplaySetup"],
                desc = L["DisplaySetup_Desc"],
                type = "execute",
                func = function()
                    if RealUI.DisplayStage then
                        RealUI.DisplayStage.Toggle()
                    end
                end,
                order = 1,
            },
            addon = {
                name = L["Control_AddonControl"],
                desc = L["Overview_AddonControlDesc"],
                type = "execute",
                func = function(info, ...)
                    -- B61: toggle, don't just open
                    RealUI:GetModule("AddonControl"):ToggleOptionsWindow()
                end,
                order = 2,
            },
            pages = {
                name = function()
                    local lines = { "\n" .. L["Overview_WhatIsWhere"] .. "\n" }
                    for _, line in _G.ipairs(pageLines) do
                        local page = optArgs[line[1]]
                        if page and not page.hidden then
                            lines[#lines + 1] = ("|cff88ccff%s|r: %s"):format(page.name, line[2])
                        end
                    end
                    return _G.table.concat(lines, "\n")
                end,
                type = "description",
                fontSize = "medium",
                order = 10,
            },
            scope = {
                name = "\n" .. L["Overview_Scope"],
                type = "description",
                fontSize = "medium",
                order = 20,
            },
            inWorld = {
                name = "\n" .. L["Overview_MovedWithMouse"],
                type = "description",
                fontSize = "medium",
                order = 30,
            },
        },
    }
end
do -- CombatText
    debug("CombatText")
    order = order + 1

    local args
    local CombatText = RealUI:GetModule("CombatText", true)
    local function appGet(info)
        return CombatText.db.global[info[#info]]
    end
    local function appSet(info, value)
        CombatText.db.global[info[#info]] = value
        CombatText:UpdateLineOptions()
    end

    local function fontGet(info)
        return CombatText.db.global.fonts[info[#info-1]][info[#info]]
    end
    local function fontSet(info, value)
        CombatText.db.global.fonts[info[#info-1]][info[#info]] = value
        CombatText:UpdateLineOptions()
    end

    debug("Module", CombatText)
    if CombatText then
        args = {
            lock = {
                name = L["General_Lock"],
                desc = L["General_LockDesc"],
                type = "toggle",
                get = function(info) return FramePoint:IsModLocked(CombatText) end,
                set = function(info, value)
                    if value then
                        FramePoint:LockMod(CombatText)
                    else
                        FramePoint:UnlockMod(CombatText)
                    end
                end,
                order = 0.1,
            },
            scrollDuration = {
                name = L.CombatText_ScrollDuration,
                desc = L.CombatText_ScrollDurationDesc,
                type = "range",
                min = 1, max = 5, step = 0.5,
                get = appGet,
                set = appSet,
                order = 1,
            },
            test = {
                name = _G.PREVIEW,
                type = "execute",
                func = function()
                    CombatText:ToggleTest()
                end,
                order = 2,
            },
            normal = {
                name = L.Fonts_Normal,
                type = "group",
                inline = true,
                order = 10,
                args = {
                    name = {
                        name = L.CombatText_FontFace,
                        type = "select",
                        dialogControl = "LSM30_Font",
                        values = _G.AceGUIWidgetLSMlists.font,
                        get = fontGet,
                        set = fontSet,
                        order = 1,
                    },
                    size = {
                        name = L.CombatText_FontSize,
                        type = "range",
                        min = 8, max = 24, step = 1,
                        get = fontGet,
                        set = fontSet,
                        order = 2,
                    },
                }
            },
            sticky = {
                name = L.Fonts_Crit,
                type = "group",
                inline = true,
                order = 20,
                args = {
                    name = {
                        name = L.CombatText_FontFace,
                        type = "select",
                        dialogControl = "LSM30_Font",
                        values = _G.AceGUIWidgetLSMlists.font,
                        get = fontGet,
                        set = fontSet,
                        order = 1,
                    },
                    size = {
                        name = L.CombatText_FontSize,
                        type = "range",
                        min = 8, max = 24, step = 1,
                        get = fontGet,
                        set = fontSet,
                        order = 2,
                    },
                }
            },
            blizzardFCT = {
                name = L.CombatText_Blizzard,
                type = "group",
                inline = true,
                order = 30,
                args = {
                    desc = {
                        name = L.CombatText_BlizzardNote,
                        type = "description",
                        order = 0,
                    },
                    enableFloatingCombatText = {
                        name = L.CombatText_BlizzardSelf,
                        desc = L.CombatText_BlizzardSelfDesc,
                        type = "toggle",
                        get = function() return CombatText.db.global.blizzardFCT.enableFloatingCombatText end,
                        set = function(_, value)
                            CombatText.db.global.blizzardFCT.enableFloatingCombatText = value
                            _G.SetCVar("enableFloatingCombatText", value and "1" or "0")
                        end,
                        order = 1,
                    },
                    floatingCombatTextCombatDamage = {
                        name = L.CombatText_BlizzardDamage,
                        desc = L.CombatText_BlizzardDamageDesc,
                        type = "toggle",
                        get = function() return CombatText.db.global.blizzardFCT.floatingCombatTextCombatDamage end,
                        set = function(_, value)
                            CombatText.db.global.blizzardFCT.floatingCombatTextCombatDamage = value
                            CombatText:SetBlizzardFCTCVar("floatingCombatTextCombatDamage", value)
                        end,
                        order = 2,
                    },
                    floatingCombatTextCombatHealing = {
                        name = L.CombatText_BlizzardHealing,
                        desc = L.CombatText_BlizzardHealingDesc,
                        type = "toggle",
                        get = function() return CombatText.db.global.blizzardFCT.floatingCombatTextCombatHealing end,
                        set = function(_, value)
                            CombatText.db.global.blizzardFCT.floatingCombatTextCombatHealing = value
                            CombatText:SetBlizzardFCTCVar("floatingCombatTextCombatHealing", value)
                        end,
                        order = 3,
                    },
                    nameplateShowDamage = {
                        name = L.CombatText_BlizzardNameplates,
                        desc = L.CombatText_BlizzardNameplatesDesc,
                        type = "toggle",
                        get = function() return CombatText.db.global.blizzardFCT.nameplateShowDamage end,
                        set = function(_, value)
                            CombatText.db.global.blizzardFCT.nameplateShowDamage = value
                            _G.SetCVar("nameplateShowDamage", value and "1" or "0")
                        end,
                        order = 4,
                    },
                },
            },
        }
    end


    debug("CombatText create")
    optArgs.combatText = CreateAddonSection("CombatText", args)
end
do -- Inventory
    debug("Inventory")
    order = order + 1

    local args
    local Inventory = RealUI:GetModule("Inventory", true)
    local function appGet(info)
        return Inventory.db.global[info[#info]]
    end
    local function appSet(info, value)
        Inventory.db.global[info[#info]] = value
        Inventory:Update()
    end
    -- B393: the item ID and plain name from an item link (a shift-clicked
    -- item in the new filter box), or nil for any other text. The name is
    -- the link's bracket text without colour codes or a quality icon.
    local function ParseItemLink(value)
        local itemID = tonumber(value:match("item:(%d+)"))
        if not itemID then return end
        local name = value:match("%[(.-)%]") or ""
        name = name:gsub("|A.-|a", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        name = _G.strtrim(name)
        if name == "" then
            name = _G.C_Item.GetItemNameByID(itemID) or ("item " .. itemID)
        end
        return itemID, name
    end

    local function AddFilter(filter)
        debug("AddFilter", filter.tag)
        local tag = filter.tag

        -- The widths of a filter's four controls are shares of the page, so
        -- each filter fills one line at every window size.
        args.filters.args[tag.."Index"] = {
            name = filter.name,
            desc = L["Inventory_DisabledNoFilter"],
            type = "input",
            width = "relative",
            relWidth = 0.38,
            disabled = function()
                return not filter:IsEnabled()
            end,
            get = function() return tostring(filter:GetIndex() or "") end,
            -- B363: a whole position from 1 to the filter count. A dropped
            -- item puts its link here, which saved nil as the position.
            -- B381: text that is not a number (a shift-clicked or dropped
            -- item link, an empty box) passes and set ignores it; the panel
            -- redraw after set puts the saved position back. Only a real
            -- number out of range gets the message.
            validate = function(_, value)
                local index = tonumber(value)
                if not index then
                    return true
                end
                if index ~= _G.floor(index)
                or index < 1 or index > Inventory:GetNumFilters() then
                    return L.Inventory_BadPosition:format(Inventory:GetNumFilters())
                end
                return true
            end,
            set = function(_, value)
                local index = tonumber(value)
                if index then
                    filter:SetIndex(index)
                end
            end,
            order = function()
                return (filter:GetIndex() or 0) * 10
            end,
        }
        args.filters.args[tag.."Up"] = {
            name = _G.TRACKER_SORT_MANUAL_UP,
            type = "execute",
            desc = L["Inventory_DisabledNoFilter"],
            disabled = function()
                --print("Up:disabled", tag, filter:IsEnabled())
                return not filter:IsEnabled()
            end,
            width = "relative",
            relWidth = 0.2,
            func = function()
                filter:SetIndex(filter:GetIndex() - 1)
            end,
            order = function()
                return ((filter:GetIndex() or 0) * 10) + 1
            end,
        }
        args.filters.args[tag.."Down"] = {
            name = _G.TRACKER_SORT_MANUAL_DOWN,
            type = "execute",
            desc = L["Inventory_DisabledNoFilter"],
            disabled = function()
                return not filter:IsEnabled()
            end,
            width = "relative",
            relWidth = 0.2,
            func = function()
                filter:SetIndex(filter:GetIndex() + 1)
            end,
            order = function()
                return ((filter:GetIndex() or 0) * 10) + 2
            end,
        }

        if filter.isCustom then
            args.filters.args[tag.."Delete"] = {
                name = _G.DELETE,
                type = "execute",
                width = "relative",
                relWidth = 0.18,
                confirm = function() return L.Inventory_DeleteFilterConfirm:format(filter.name) end,
                func = function()
                    filter:Delete()

                    args.filters.args[tag.."Index"] = nil
                    args.filters.args[tag.."Up"] = nil
                    args.filters.args[tag.."Down"] = nil
                    args.filters.args[tag.."Delete"] = nil

                    ACR:NotifyChange("RealUI")
                    Inventory.Update()
                end,
                order = function()
                    return ((filter:GetIndex() or 0) * 10) + 3
                end,
            }
        else
            args.filters.args[tag.."Disable"] = {
                name = _G.DISABLE,
                type = "execute",
                hidden = function()
                    return not filter:IsEnabled()
                end,
                width = "relative",
                relWidth = 0.18,
                func = function()
                    filter:SetEnabled(false)
                    ACR:NotifyChange("RealUI")
                    Inventory.Update()
                end,
                order = function()
                    return ((filter:GetIndex() or 0) * 10) + 3
                end,
            }
            args.filters.args[tag.."Enable"] = {
                name = _G.ENABLE,
                type = "execute",
                hidden = function()
                    return filter:IsEnabled()
                end,
                width = "relative",
                relWidth = 0.18,
                func = function()
                    filter:SetEnabled(true)
                    ACR:NotifyChange("RealUI")
                    Inventory.Update()
                end,
                order = function()
                    return ((filter:GetIndex() or 0) * 10) + 3
                end,
            }
        end
    end

    -- The junk bag holds what is sold, and it is empty while its filter is off.
    local function IsJunkFilterOn()
        return Inventory:GetFilter("junk"):IsEnabled()
    end

    debug("Module", Inventory)
    if Inventory then
        args = {
            maxHeight = {
                name = L.Inventory_MaxHeight,
                desc = L.Inventory_MaxHeightDesc,
                type = "range",
                isPercent = true,
                min = 0.3, max = 0.7, step = 0.05,
                get = appGet,
                set = appSet,
                order = 1,
            },
            sellJunk = {
                name = L.Inventory_SellJunk,
                -- Under the box, not in a tooltip: a greyed box shows none.
                desc = function()
                    if not IsJunkFilterOn() then
                        return L.Inventory_SellJunkOff:format(Inventory:GetFilter("junk").name)
                    end
                    return L.Inventory_SellJunkDesc
                end,
                descStyle = "inline",
                type = "toggle",
                width = "double",
                disabled = function() return not IsJunkFilterOn() end,
                get = appGet,
                set = appSet,
                order = 2,
            },
            addFilter = {
                name = L.Inventory_AddFilter,
                desc = L.Inventory_AddFilterDesc,
                type = "input",
                set = function(_, value)
                    -- B393: an empty or blank name made a filter with no
                    -- label; ignore it, as the position box ignores non-numbers.
                    value = _G.strtrim(value or "")
                    if value == "" then return end
                    -- B393 (owner 2026-12-13): an item link makes a filter
                    -- for that item, named after it, with the item assigned.
                    local itemID, itemName = ParseItemLink(value)
                    if itemID then value = itemName end
                    local tag = value:lower()
                    AddFilter(Inventory:CreateCustomFilter(tag, value, true))
                    if itemID then
                        Inventory.db.global.assignedFilters[itemID] = tag
                        Inventory:Update()
                    end
                end,
                validate = function(_, value)
                    value = _G.strtrim(value or "")
                    if value == "" then return true end -- set ignores it
                    local itemID, itemName = ParseItemLink(value)
                    if itemID then value = itemName end
                    local tag = value:lower()
                    for i, filter in Inventory:IndexedFilters() do
                        if filter.tag == tag or filter.name == value then
                            return L.Inventory_Duplicate
                        end
                    end
                    return true
                end,
                order = 3,
            },
            filtersLocked = LockNote(9, L.Inventory_FilterLocked, function()
                for _, filter in Inventory:IndexedFilters() do
                    if not filter:IsEnabled() then return true end
                end
            end),
            filters = {
                name = _G.FILTERS,
                type = "group",
                inline = true,
                order = 10,
                args = {
                }
            },
        }

        for i, filter in Inventory:IndexedFilters() do
            AddFilter(filter)
        end
    end


    debug("Inventory create")
    optArgs.inventory = CreateAddonSection("Inventory", args)
end
do -- Skins
    debug("Adv Skins")
    order = order + 1

    local SkinsDB = RealUI.GetOptions("Skins")
    local function appGet(info)
        return SkinsDB.profile[info[#info]]
    end
    local function appSet(info, value)
        SkinsDB.profile[info[#info]] = value
        RealUI:UpdateFrameStyle()
    end

    local function auroraGetValue(key, fallbackValue)
        return RealUI.GetAuroraConfigValue(key, fallbackValue)
    end

    local function auroraSetValue(key, value)
        RealUI.SetAuroraConfigValue(key, value)
    end

    local function auroraGetTable(key)
        local profileTable, runtimeTable = RealUI.GetAuroraConfigTable(key)
        return profileTable or runtimeTable
    end

    local function auroraSetTable(key, value)
        RealUI.SetAuroraConfigTable(key, value)
    end

    local function fontGet(info)
        return SkinsDB.profile.fonts[info[#info]].name
    end
    local function fontSet(info, value)
        --[[
            We have to save the path because Skins gets loaded before other
            addons have a chance to properly register thier fonts.
        ]]
        SkinsDB.profile.fonts[info[#info]].name = value
        SkinsDB.profile.fonts[info[#info]].path = LSM:Fetch("font", value)
    end

    local Color = _G.Aurora.Color
    local Util = _G.Aurora.Util
    -- [Duplication Resolution] Class Colors: The set callback writes to both
    -- CUSTOM_CLASS_COLORS (SkinsDB runtime) and AuroraConfig.customClassColors
    -- (Aurora standalone sync). This dual-write ensures class color changes made
    -- in RealUI carry over if the user later runs Aurora standalone.
    -- See design: Duplication Resolution Matrix — Class Colors.
    local classColors do
        classColors = {
            name = _G.CLASS_COLORS,
            type = "group",
            args = {
            }
        }

        for classToken, color in next, _G.CUSTOM_CLASS_COLORS do
            if (classToken == "ADVENTURER") then
               classToken = "Adventurer"
            end
            classColors.args[classToken] = {
                name = _G.LOCALIZED_CLASS_NAMES_MALE[classToken],
                type = "color",
                get = function(info) return color:GetRGB() end,
                set = function(info, r, g, b)
                    color:SetRGB(r, g, b)
                    _G.CUSTOM_CLASS_COLORS:NotifyChanges()
                    local customClassColors = auroraGetTable("customClassColors")
                    customClassColors[classToken] = {r = r, g = g, b = b}
                    auroraSetTable("customClassColors", customClassColors)
                end,
            }
        end
    end
    local minScale, maxScale = 0.25, 1
    -- =========================================================================
    -- Addon Skin Coverage Evaluation (Requirements 23.1, 23.2, 23.3)
    -- =========================================================================
    --
    -- Addons skinned by default in a standard RealUI installation:
    --   - Grid2           (raid/party frames, included in RealUI suite)
    --   - Masque          (button skinning, optional companion)
    --
    -- The addon skin list below is dynamically generated from
    -- Aurora.Base.GetAddonSkins(). Adding new skins requires writing skin
    -- code in Aurora or RealUI_Skins — changes to this config file alone
    -- will NOT add a new skin.
    --
    -- Candidate addons evaluated for future skin coverage:
    --
    --   Platynator (nameplate addon, included in RealUI workspace as reference)
    --     - Aurora does NOT provide a skin via GetAddonSkins().
    --     - A new skin would need to be written in RealUI_Skins.
    --     - Platynator manages its own nameplate frames; skinning would
    --       require hooking into its frame creation pipeline.
    --
    --   Details! Damage Meter (popular companion addon)
    --     - Aurora does NOT provide a skin via GetAddonSkins().
    --     - A new skin would need to be written in RealUI_Skins.
    --     - Details has its own extensive theming/skin system which may
    --       conflict with external skinning attempts.
    --
    --   WeakAuras (popular companion addon)
    --     - Aurora does NOT provide a skin via GetAddonSkins().
    --     - A new skin would need to be written in RealUI_Skins.
    --     - WeakAuras frames are user-created and highly dynamic; skinning
    --       the options UI is feasible but individual displays are not.
    --
    --   BigWigs / DBM (raid boss mods)
    --     - Aurora does NOT provide skins for either via GetAddonSkins().
    --     - New skins would need to be written in RealUI_Skins.
    --     - Both addons have their own bar/alert styling systems.
    --     - BigWigs has a plugin API that may be more appropriate than
    --       external frame skinning.
    --
    -- Recommendation: Details and BigWigs/DBM have mature internal theming
    -- systems, so external skins offer limited value. Platynator and
    -- WeakAuras options UI are the strongest candidates if skin coverage
    -- is expanded in the future.
    -- =========================================================================
    local addons do
        local addonSkins = _G.Aurora.Base.GetAddonSkins()
        addons = {
            name = _G.ADDONS,
            type = "group",
            hidden = #addonSkins == 0,
            args = {
            }
        }

        local isMissing = false
        for i = 1, #addonSkins do
            local name = addonSkins[i]
            if not name:find("RealUI") then
                local isInstalled = _G.C_AddOns.GetAddOnInfo(name) ~= nil
                isMissing = isMissing or not isInstalled
                addons.args[name] = RealUI.NeedsReload({
                    name = name,
                    desc = not isInstalled and (L["Appearance_SkinNotInstalled"]:format(name)) or nil,
                    type = "toggle",
                    disabled = not isInstalled and function() return true end or nil,
                    get = function() return SkinsDB.profile.addons[name] end,
                    set = function(info, value)
                        SkinsDB.profile.addons[name] = value
                    end,
                })
            end
        end
        addons.args.missing = LockNote(1, L["Appearance_AddonMissing"], function() return isMissing end)
    end
    local blizzardSkins do
        blizzardSkins = {
            name = L["Appearance_Skins"] .. " - Blizzard",
            type = "group",
            args = {
                Blizzard_WorldMap = RealUI.NeedsReload({
                    name = L["Appearance_WorldMapSkin"],
                    desc = L["Appearance_WorldMapSkinDesc"],
                    type = "toggle",
                    width = "double",
                    get = function() return not not SkinsDB.profile.addons["Blizzard_WorldMap"] end,
                    set = function(info, value)
                        SkinsDB.profile.addons["Blizzard_WorldMap"] = value
                    end,
                    order = 1,
                }),
            }
        }
    end
    optArgs.skins = {
        name = _G.APPEARANCE_LABEL,
        type = "group",
        order = order,
        args = {
            headerAppear = {
                name = _G.APPEARANCE_LABEL,
                type = "header",
                order = 0.1,
            },
            colorMode = RealUI.NeedsReload({
                name = L["Appearance_ColorMode"],
                desc = L["Appearance_ColorModeDesc"] .. "\n\n" .. L["Scope_ControlAccount"],
                type = "select",
                values = function()
                    local values = {}
                    for _, mode in _G.ipairs(RealUI.DisplayPresets.colorModes) do
                        values[mode.key] = mode.name
                    end
                    return values
                end,
                sorting = function()
                    local keys = {}
                    for i, mode in _G.ipairs(RealUI.DisplayPresets.colorModes) do
                        keys[i] = mode.key
                    end
                    return keys
                end,
                get = function() return RealUI.DisplayPresets.GetColorMode() end,
                set = function(info, value) RealUI.DisplayPresets.SetColorMode(value, true) end,
                order = 0.5,
            }),
            frameColor = RealUI.NeedsReload({
                name = L.Appearance_FrameColor,
                desc = L["Appearance_FrameColorDesc"],
                type = "color",
                hasAlpha = true,
                get = function(info)
                    return SkinsDB.profile.frameColor.r, SkinsDB.profile.frameColor.g, SkinsDB.profile.frameColor.b, SkinsDB.profile.frameColor.a
                end,
                set = function(info, r, g, b, a)
                    -- B164: a changed picker pins its colour above the colour mode.
                    Color.SetTokenOverride("frame", Color.Create(r, g, b))
                    SkinsDB.profile.frameColor.r = r
                    SkinsDB.profile.frameColor.g = g
                    SkinsDB.profile.frameColor.b = b
                    SkinsDB.profile.frameColor.a = a
                    Util.SetFrameAlpha(a)
                    RealUI:UpdateFrameStyle()
                end,
                order = 1,
            }),
            frameColorReset = {
                name = _G.RESET,
                desc = L["Appearance_FrameColorResetDesc"] .. "\n\n|cffffcc00" .. L["General_NeedsReload"] .. "|r",
                type = "execute",
                width = "half",
                disabled = function() return not RealUI.IsSkinColorChanged("frame", SkinsDB.profile.frameColor) end,
                func = function()
                    local default = Color.Modes.Normal.tokens.frame
                    SkinsDB.profile.frameColor.r, SkinsDB.profile.frameColor.g, SkinsDB.profile.frameColor.b = default:GetRGB()
                    Color.SetTokenOverride("frame", nil)
                    RealUI:UpdateFrameStyle()
                    RealUI:FlagReloadPending()
                end,
                order = 1.5,
            },
            buttonColor = RealUI.NeedsReload({
                name = L.Appearance_ButtonColor,
                desc = L["Appearance_ButtonColorDesc"],
                type = "color",
                get = function(info)
                    return SkinsDB.profile.buttonColor.r, SkinsDB.profile.buttonColor.g, SkinsDB.profile.buttonColor.b
                end,
                set = function(info, r, g, b)
                    Color.SetTokenOverride("button", Color.Create(r, g, b))
                    SkinsDB.profile.buttonColor.r = r
                    SkinsDB.profile.buttonColor.g = g
                    SkinsDB.profile.buttonColor.b = b
                    RealUI:UpdateFrameStyle()
                end,
                order = 2,
            }),
            buttonColorReset = {
                name = _G.RESET,
                desc = L["Appearance_ButtonColorResetDesc"] .. "\n\n|cffffcc00" .. L["General_NeedsReload"] .. "|r",
                type = "execute",
                width = "half",
                disabled = function() return not RealUI.IsSkinColorChanged("button", SkinsDB.profile.buttonColor) end,
                func = function()
                    local default = Color.Modes.Normal.tokens.button
                    SkinsDB.profile.buttonColor.r, SkinsDB.profile.buttonColor.g, SkinsDB.profile.buttonColor.b = default:GetRGB()
                    Color.SetTokenOverride("button", nil)
                    RealUI:UpdateFrameStyle()
                    RealUI:FlagReloadPending()
                end,
                order = 2.5,
            },
            colorResetLocked = LockNote(2.7, L["Appearance_ColorUnchanged"], function()
                return not RealUI.IsSkinColorChanged("frame", SkinsDB.profile.frameColor)
                    or not RealUI.IsSkinColorChanged("button", SkinsDB.profile.buttonColor)
            end),
            stripeAlpha = {
                name = L.Appearance_StripeOpacity,
                type = "range",
                isPercent = true,
                min = 0, max = 1, step = 0.05,
                get = appGet,
                set = appSet,
                order = 3,
            },
            headerFonts = {
                name = L.Fonts,
                type = "header",
                order = 10,
            },
            -- The windows are skinned with these at load.
            normal = RealUI.NeedsReload({
                name = L.Fonts_Normal,
                desc = L.Fonts_NormalDesc,
                type = "select",
                dialogControl = "LSM30_Font",
                values = _G.AceGUIWidgetLSMlists.font,
                get = fontGet,
                set = fontSet,
                order = 11,
            }),
            chat = RealUI.NeedsReload({
                name = L.Fonts_Chat,
                desc = L.Fonts_ChatDesc,
                type = "select",
                dialogControl = "LSM30_Font",
                values = _G.AceGUIWidgetLSMlists.font,
                get = fontGet,
                set = fontSet,
                order = 12,
            }),
            header = RealUI.NeedsReload({
                name = L.Fonts_Header,
                desc = L.Fonts_HeaderDesc,
                type = "select",
                dialogControl = "LSM30_Font",
                values = _G.AceGUIWidgetLSMlists.font,
                get = fontGet,
                set = fontSet,
                order = 13,
            }),
            fontScale = {
                name = L["Appearance_FontScale"],
                desc = L["Appearance_FontScaleDesc"] .. "\n\n" .. L["Scope_ControlAccount"],
                type = "range",
                width = "full",
                min = 0.8, max = 1.5, step = 0.05,
                isPercent = true,
                get = function()
                    local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
                    return display and display.fontScale or 1.0
                end,
                set = function(info, value)
                    local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
                    if display then
                        display.fontScale = value
                    end
                    local DisplayPresets = RealUI.DisplayPresets
                    if DisplayPresets and DisplayPresets.RefreshFontScale then
                        DisplayPresets.RefreshFontScale(value)
                    end
                end,
                order = 14,
            },
            headerScale = {
                name = _G.UI_SCALE,
                type = "header",
                order = 20,
            },
            scaleDesc = {
                name = L["Appearance_ScaleHelp"] .. "\n"
                    .. L["Appearance_ScaleHelp1"] .. "\n"
                    .. L["Appearance_ScaleHelp2"]:format(L.Appearance_Pixel, L.Appearance_UIScale) .. "\n"
                    .. L["Appearance_ScaleHelp3"]:format(L.Appearance_UIScale, L.Appearance_Pixel) .. "\n"
                    .. L["Appearance_ScaleHelp4"]:format(L.Appearance_HighRes) .. "\n"
                    .. L["Appearance_ScaleHelp5"]:format(L.Appearance_ModScale),
                type = "description",
                fontSize = "medium",
                order = 20.5,
            },
            -- ============================================================
            -- Install Wizard Affected Settings — Developer Reference
            -- (Requirement 18.3)
            --
            -- The Install Wizard (InstallWizard.lua) may reset or set
            -- the following settings during first-time setup or upgrade:
            --
            -- 1. isHighRes (Appearance → High Resolution) — Advanced.lua
            -- 2. layout (HuD → General → Layout) — ConfigBar.lua
            -- 3. useLarge / hudSize (HuD → General → Use Large) — ConfigBar.lua
            -- 4. The four scale settings — written by the display preset picked in the wizard (DisplayPresets.Apply)
            -- 5. Chat settings (RealUI_Chat) — not in RealUI_Config
            -- 6. CVars (nameplateShowFriendlyNPCs, etc.) — set directly by wizard, not config controls
            -- 7. Naga bar visibility — set by wizard based on mouse type selection
            -- 8. Repair mount — set by wizard based on mount selection
            --
            -- Settings 1–3 that have config controls are annotated with
            -- a ⚠ warning in their desc field. Settings 4–8 are managed
            -- outside RealUI_Config and have no corresponding controls.
            -- ============================================================
            -- ============================================================
            -- Controls removed because no code reads their key (B372, SP-D11).
            -- The saved values and the defaults are untouched.
            --   Appearance: the skin toggles bags, banks, chat, loot, mainmenubar,
            --     fonts, tooltips, chatBubbles, chatBubbleNames, characterSheet
            --     and the frame opacity (alpha). Only standalone Aurora reads
            --     them (Aurora/aurora.lua), a file RealUI does not load.
            --   Minimap: information.coordDelayHide, information.position.
            --   Tooltips: multiTip (MultiTip.xml is commented out in the TOC).
            --   Frame Mover: worldstate (the frame is gone from the game).
            -- ============================================================
            isHighRes = {
                name = L.Appearance_HighRes,
                desc = L.Appearance_HighResDesc
                    .. "\n\n" .. L["Appearance_HighResPresetNote"] .. "\n\n" .. L["Install_WizardMayReset"],
                type = "toggle",
                -- B214: HiDPI doubles whatever scale is set. Over the Desktop
                -- 1440p canvas (0.64 -> 1.28) or pixel-perfect below 4K the
                -- canvas drops under 768 UI units and everything is twice as
                -- large, so turning it on there asks first.
                confirm = function(info, value)
                    if not value then return false end
                    local profile = SkinsDB.profile
                    local base = profile.customScale or 1
                    if profile.isPixelScale then
                        local _, screenH = _G.GetPhysicalScreenSize()
                        base = 768 / screenH
                    end
                    if base * 2 > 1 then
                        return L["Appearance_HighResConfirm"]
                            :format(base, base * 2)
                    end
                    return false
                end,
                get = function() return SkinsDB.profile.isHighRes end,
                set = function(info, value)
                    SkinsDB.profile.isHighRes = value
                    RealUI.UpdateUIScale(SkinsDB.profile.customScale, true)
                end,
                order = 21,
            },
            isPixelScale = {
                name = L.Appearance_Pixel,
                desc = L.Appearance_PixelDesc
                    .. "\n\n" .. L["Appearance_PixelNote"],
                type = "toggle",
                get = function() return SkinsDB.profile.isPixelScale end,
                set = function(info, value)
                    SkinsDB.profile.isPixelScale = value
                    RealUI.UpdateUIScale(nil, true)
                end,
                order = 22
            },
            customScale = {
                name = L.Appearance_UIScale,
                desc = L.Appearance_UIScaleDesc:format(minScale, maxScale)
                    .. "\n\n" .. L["Appearance_UIScaleNote"],
                type = "input",
                disabled = function() return SkinsDB.profile.isPixelScale end,
                validate = function(info, value)
                    value = _G.tonumber(value)
                    if value then
                        if value >= minScale and value <= maxScale then
                            return true
                        else
                            return L["Appearance_UIScaleRange"]:format(minScale, maxScale)
                        end
                    else
                        return L["Appearance_UIScaleNumber"]
                    end
                end,
                get = function() return _G.tostring(SkinsDB.profile.customScale) end,
                set = function(info, value)
                    RealUI.UpdateUIScale(_G.tonumber(value), true)
                end,
                order = 23,
            },
            customScaleLocked = LockNote(23.5, L["Appearance_PixelLocksScale"], function() return SkinsDB.profile.isPixelScale end),
            uiModScale = {
                name = L.Appearance_ModScale,
                desc = L.Appearance_ModScaleDesc:format(L.Infobar.."\n"..L.Appearance_ConfigBar),
                type = "range",
                isPercent = true,
                min = 0.5, max = 2, step = 0.05,
                get = function(info) return SkinsDB.profile.uiModScale end,
                set = function(info, value)
                    SkinsDB.profile.uiModScale = value
                    RealUI.UpdateUIScale()
                end,
                order = 24,
            },
            classColors = classColors,
            addons = addons,
            blizzardSkins = blizzardSkins,
            skinFeatures = {
                name = L["Appearance_SkinFeatures"],
                type = "group",
                inline = true,
                order = 30,
                args = {
                    desc = {
                        name = L["Appearance_SkinFeaturesDesc"],
                        type = "description",
                        order = 0,
                    },
                    objectiveTracker = RealUI.NeedsReload({
                        name = L["Appearance_SkinTracker"],
                        desc = L["Appearance_SkinTrackerDesc"],
                        type = "toggle",
                        get = function() return auroraGetValue("objectiveTracker", true) end,
                        set = function(info, value) auroraSetValue("objectiveTracker", value) end,
                        order = 11,
                    }),
                },
            },
            skinStyle = {
                name = L["Appearance_SkinStyle"],
                type = "group",
                inline = true,
                order = 31,
                args = {
                    desc = {
                        name = L["Appearance_SkinStyleDesc"],
                        type = "description",
                        order = 0,
                    },
                    -- Skins read all of these when they are applied, at load.
                    buttonsHaveGradient = RealUI.NeedsReload({
                        name = L["Appearance_ButtonGradient"],
                        desc = L["Appearance_ButtonGradientDesc"],
                        type = "toggle",
                        get = function() return auroraGetValue("buttonsHaveGradient", true) end,
                        set = function(info, value) auroraSetValue("buttonsHaveGradient", value) end,
                        order = 1,
                    }),
                    talentArtBackground = RealUI.NeedsReload({
                        name = L["Appearance_TalentArt"],
                        desc = L["Appearance_TalentArtDesc"],
                        type = "toggle",
                        get = function() return auroraGetValue("talentArtBackground", true) end,
                        set = function(info, value) auroraSetValue("talentArtBackground", value) end,
                        order = 2,
                    }),
                    heroTalentsCustomAnchor = RealUI.NeedsReload({
                        name = L["Appearance_HeroTalents"],
                        desc = L["Appearance_HeroTalentsDesc"] .. "\n\n" .. L["Scope_ControlCharacter"],
                        type = "toggle",
                        get = function() return auroraGetValue("heroTalentsCustomAnchor", false) end,
                        set = function(info, value)
                            auroraSetValue("heroTalentsCustomAnchor", value)
                        end,
                        order = 3,
                    }),
                    heroTalentsAnchorPreset = RealUI.NeedsReload({
                        name = L["Appearance_HeroTalentsPreset"],
                        desc = L["Appearance_HeroTalentsPresetDesc"] .. "\n\n" .. L["Scope_ControlCharacter"],
                        type = "select",
                        values = {
                            default = L["Appearance_HeroTalentsBalanced"],
                            topcenter = L["Appearance_HeroTalentsTop"],
                            centercenter = L["Appearance_HeroTalentsCenter"],
                            left = L["Appearance_HeroTalentsLeft"],
                            lower = L["Appearance_HeroTalentsLowered"],
                            compact = L["Appearance_HeroTalentsCompact"],
                        },
                        get = function() return auroraGetValue("heroTalentsAnchorPreset", "default") end,
                        set = function(info, value)
                            auroraSetValue("heroTalentsAnchorPreset", value)
                        end,
                        disabled = function() return not auroraGetValue("heroTalentsCustomAnchor", false) end,
                        order = 4,
                    }),
                    heroTalentsLocked = LockNote(4.5, L["General_LockedBy"]:format(L["Appearance_HeroTalents"]), function()
                        return not auroraGetValue("heroTalentsCustomAnchor", false)
                    end),
                    customHighlightEnabled = RealUI.NeedsReload({
                        name = L["Appearance_Highlight"],
                        desc = L["Appearance_HighlightDesc"],
                        type = "toggle",
                        get = function()
                            return auroraGetTable("customHighlight").enabled
                        end,
                        set = function(info, value)
                            local customHighlight = auroraGetTable("customHighlight")
                            customHighlight.enabled = value
                            auroraSetTable("customHighlight", customHighlight)
                        end,
                        order = 5,
                    }),
                    highlightLocked = LockNote(6.5, L["General_LockedBy"]:format(L["Appearance_Highlight"]), function()
                        return not auroraGetTable("customHighlight").enabled
                    end),
                    highlightColor = RealUI.NeedsReload({
                        name = L["Appearance_HighlightColor"],
                        desc = L["Appearance_HighlightColorDesc"],
                        type = "color",
                        hasAlpha = false,
                        disabled = function()
                            return not auroraGetTable("customHighlight").enabled
                        end,
                        get = function()
                            local ch = auroraGetTable("customHighlight")
                            return ch.r or 0, ch.g or 0, ch.b or 0
                        end,
                        set = function(info, r, g, b)
                            local customHighlight = auroraGetTable("customHighlight")
                            customHighlight.r = r
                            customHighlight.g = g
                            customHighlight.b = b
                            auroraSetTable("customHighlight", customHighlight)
                        end,
                        order = 6,
                    }),
                },
            },
        }
    }
end
do -- Tooltips
    debug("Adv Tooltips")
    order = order + 1

    local args
    local Tooltips = RealUI:GetModule("Tooltips", true)
    local function appGet(info)
        return Tooltips.db.global[info[#info]]
    end
    local function appSet(info, value)
        Tooltips.db.global[info[#info]] = value
    end
    local function positionDisabled()
        return not Tooltips.db.global.position.cursor.enabled
    end

    if Tooltips then
        -- The four switches are read for each tooltip, so none needs a reload.
        args = {
            showTitles = {
                name = L.Tooltips_ShowTitles,
                type = "toggle",
                get = appGet,
                set = appSet,
                order = 1,
            },
            showRealm = {
                name = L.Tooltips_ShowRealm,
                type = "toggle",
                get = appGet,
                set = appSet,
                order = 2,
            },
            showIDs = {
                name = L.Tooltips_ShowIDs,
                desc = L["Tooltips_ShowIDsDesc"],
                type = "toggle",
                get = appGet,
                set = appSet,
                order = 3,
            },
            showTransmog = {
                name = L.Tooltips_ShowTransmog,
                type = "toggle",
                get = appGet,
                set = appSet,
                order = 4,
            },
            position = {
                name = L["General_Position"],
                type = "group",
                inline = true,
                order = 10,
                args = {
                    atCursor = {
                        name = L["Tooltips_CursorAnchor"],
                        desc = L["Tooltips_CursorAnchorDesc"],
                        type = "toggle",
                        get = function() return Tooltips.db.global.position.cursor.enabled end,
                        set = function(info, value)
                            Tooltips.db.global.position.cursor.enabled = value
                        end,
                        order = 1,
                    },
                    cursorOff = LockNote(1.5, L["Tooltips_CursorOff"], positionDisabled),
                    side = {
                        name = L["Tooltips_CursorSide"],
                        desc = L["Tooltips_CursorSideDesc"],
                        type = "select",
                        disabled = positionDisabled,
                        values = {
                            RIGHT = L["General_Right"],
                            LEFT = L["General_Left"],
                        },
                        get = function() return Tooltips.db.global.position.cursor.side end,
                        set = function(info, value)
                            Tooltips.db.global.position.cursor.side = value
                        end,
                        order = 2,
                    },
                    x = {
                        name = L["General_XOffset"],
                        desc = L["Tooltips_CursorXDesc"],
                        type = "input",
                        width = "half",
                        disabled = positionDisabled,
                        get = function() return tostring(Tooltips.db.global.position.cursor.x) end,
                        set = function(info, value)
                            Tooltips.db.global.position.cursor.x = ValidateOffset(value)
                        end,
                        order = 3,
                    },
                    y = {
                        name = L["General_YOffset"],
                        desc = L["Tooltips_CursorYDesc"],
                        type = "input",
                        width = "half",
                        disabled = positionDisabled,
                        get = function() return tostring(Tooltips.db.global.position.cursor.y) end,
                        set = function(info, value)
                            Tooltips.db.global.position.cursor.y = ValidateOffset(value)
                        end,
                        order = 4,
                    },
                },
            },
        }
    end

    optArgs.tooltips = CreateAddonSection("Tooltips", args)
end
do -- Minimap, Frames and positions, Extras
    debug("Adv Extras")
    local altPowerBar do
        local MODNAME = "AltPowerBar"
        local AltPowerBar = RealUI:GetModule(MODNAME)
        altPowerBar = {
            name = L["AltPowerBar"],
            type = "group",
            childGroups = "tab",
            args = {
                header = {
                    name = L["AltPowerBar"],
                    type = "header",
                    order = 10,
                },
                desc = {
                    name = L["AltPowerBar_Desc"],
                    type = "description",
                    fontSize = "medium",
                    order = 20,
                },
                enabled = {
                    name = L["General_Enabled"],
                    desc = L["General_EnabledModuleDesc"]:format(L["AltPowerBar"]),
                    type = "toggle",
                    get = function() return RealUI:GetModuleEnabled(MODNAME) end,
                    set = function(info, value)
                        RealUI:SetModuleEnabled(MODNAME, value)
                    end,
                    order = 30,
                },
                pageLocked = LockNote(30.5, L["General_LockedBy"]:format(L["General_Enabled"]), function()
                    return not RealUI:GetModuleEnabled(MODNAME)
                end),
                gap1 = {
                    name = " ",
                    type = "description",
                    order = 31,
                },
                size = {
                    name = L["General_Size"],
                    desc = L["General_DisabledByModule"]:format(L["AltPowerBar"]),
                    type = "group",
                    inline = true,
                    disabled = function() if RealUI:GetModuleEnabled(MODNAME) then return false else return true end end,
                    order = 50,
                    args = {
                        width = {
                            name = L["HuD_Width"],
                            type = "input",
                            width = "half",
                            get = function(info) return tostring(AltPowerBar.db.profile.size.width) end,
                            set = function(info, value)
                                value = ValidateOffset(value)
                                AltPowerBar.db.profile.size.width = value
                                AltPowerBar:UpdatePosition()
                            end,
                            order = 10,
                        },
                        height = {
                            name = L["HuD_Height"],
                            type = "input",
                            width = "half",
                            get = function(info) return tostring(AltPowerBar.db.profile.size.height) end,
                            set = function(info, value)
                                value = ValidateOffset(value)
                                AltPowerBar.db.profile.size.height = value
                                AltPowerBar:UpdatePosition()
                            end,
                            order = 20,
                        },
                    },
                },
                gap2 = {
                    name = " ",
                    type = "description",
                    order = 51,
                },
                position = {
                    name = L["General_Position"],
                    desc = L["General_DisabledByModule"]:format(L["AltPowerBar"]),
                    type = "group",
                    inline = true,
                    disabled = function() if RealUI:GetModuleEnabled(MODNAME) then return false else return true end end,
                    order = 60,
                    args = {
                        position = {
                            name = L["General_Position"],
                            type = "group",
                            inline = true,
                            order = 10,
                            args = {
                                xoffset = {
                                    name = L["General_XOffset"],
                                    type = "input",
                                    width = "half",
                                    get = function(info) return tostring(AltPowerBar.db.profile.position.x) end,
                                    set = function(info, value)
                                        value = ValidateOffset(value)
                                        AltPowerBar.db.profile.position.x = value
                                        AltPowerBar:UpdatePosition()
                                    end,
                                    order = 10,
                                },
                                yoffset = {
                                    name = L["General_YOffset"],
                                    type = "input",
                                    width = "half",
                                    get = function(info) return tostring(AltPowerBar.db.profile.position.y) end,
                                    set = function(info, value)
                                        value = ValidateOffset(value)
                                        AltPowerBar.db.profile.position.y = value
                                        AltPowerBar:UpdatePosition()
                                    end,
                                    order = 20,
                                },
                                anchorto = {
                                    name = L["General_AnchorTo"],
                                    type = "select",
                                    values = RealUI.globals.anchorPoints,
                                    get = function(info)
                                        for k,v in next, RealUI.globals.anchorPoints do
                                            if v == AltPowerBar.db.profile.position.anchorto then return k end
                                        end
                                    end,
                                    set = function(info, value)
                                        AltPowerBar.db.profile.position.anchorto = RealUI.globals.anchorPoints[value]
                                        AltPowerBar:UpdatePosition()
                                    end,
                                    order = 30,
                                },
                                anchorfrom = {
                                    name = L["General_AnchorFrom"],
                                    type = "select",
                                    values = RealUI.globals.anchorPoints,
                                    get = function(info)
                                        for k,v in next, RealUI.globals.anchorPoints do
                                            if v == AltPowerBar.db.profile.position.anchorfrom then return k end
                                        end
                                    end,
                                    set = function(info, value)
                                        AltPowerBar.db.profile.position.anchorfrom = RealUI.globals.anchorPoints[value]
                                        AltPowerBar:UpdatePosition()
                                    end,
                                    order = 40,
                                },
                            },
                        },
                    },
                },
            },
        }
    end
    local cooldown do
        local MODNAME = "CooldownCount"
        local CooldownCount = RealUI:GetModule(MODNAME)
        local anchors = {
            "TOPLEFT",
            "TOPRIGHT",
            "BOTTOMLEFT",
            "BOTTOMRIGHT",
        }
        cooldown = {
            name = L["Tweaks_CooldownCount"],
            desc = L["Tweaks_CooldownCountDesc"],
            type = "group",
            args = {
                header = {
                    name = L["Tweaks_CooldownCount"],
                    type = "header",
                    order = 10,
                },
                enabled = RealUI.NeedsReload({
                    name = L["General_Enabled"],
                    desc = L["General_EnabledDesc"]:format(L["Tweaks_CooldownCount"]),
                    type = "toggle",
                    get = function(info) return RealUI:GetModuleEnabled(MODNAME) end,
                    set = function(info, value)
                        RealUI:SetModuleEnabled(MODNAME, value)
                    end,
                    order = 30,
                }),
                pageLocked = LockNote(30.5, L["General_LockedBy"]:format(L["General_Enabled"]), function()
                    return not RealUI:GetModuleEnabled(MODNAME)
                end),
                gap1 = {
                    name = " ",
                    type = "description",
                    order = 41,
                },
                minDuration = {
                    name = L["CooldownCount_MinDuration"],
                    desc = L["CooldownCount_MinDurationDesc"] .. "\n\n" .. L["General_DisabledByModule"]:format(MODNAME),
                    type = "range",
                    min = 0, max = 30, step = 0.1, bigStep = 1,
                    disabled = function(info) return not RealUI:GetModuleEnabled(MODNAME) end,
                    get = function(info) return CooldownCount.db.profile.minDuration end,
                    set = function(info, value)
                        CooldownCount.db.profile.minDuration = value
                    end,
                    order = 70,
                },
                expiringDuration = {
                    name = L["CooldownCount_Expiring"],
                    desc = L["CooldownCount_ExpiringDesc"] .. "\n\n" .. L["General_DisabledByModule"]:format(MODNAME),
                    type = "range",
                    min = 0, max = 30, step = 1,
                    disabled = function(info) return not RealUI:GetModuleEnabled(MODNAME) end,
                    get = function(info) return CooldownCount.db.profile.expiringDuration end,
                    set = function(info, value)
                        CooldownCount.db.profile.expiringDuration = value
                    end,
                    order = 80,
                },
                point = RealUI.NeedsReload({ -- read when a cooldown's text is made
                    name = L["General_Anchor"],
                    type = "select",
                    values = anchors,
                    get = function(info)
                        for k,v in next, anchors do
                            if v == CooldownCount.db.profile.point then return k end
                        end
                    end,
                    set = function(info, value)
                        CooldownCount.db.profile.point = anchors[value]
                    end,
                    order = 90,
                }),
            },
        }
    end
    local eventNotify do
        local MODNAME = "EventNotifier"
        local EventNotifier = RealUI:GetModule(MODNAME)
        eventNotify = {
            name = L["Systems_ModuleEventNotifier"],
            desc = L["EventNotifier_Desc"],
            type = "group",
            childGroups = "tab",
            args = {
                header = {
                    name = L["Systems_ModuleEventNotifier"],
                    type = "header",
                    order = 10,
                },
                desc = {
                    name = L["EventNotifier_Desc"],
                    type = "description",
                    fontSize = "medium",
                    order = 20,
                },
                enabled = {
                    name = L["General_Enabled"],
                    desc = L["EventNotifier_EnabledDesc"],
                    type = "toggle",
                    get = function() return RealUI:GetModuleEnabled(MODNAME) end,
                    set = function(info, value)
                        RealUI:SetModuleEnabled(MODNAME, value)
                    end,
                    order = 30,
                },
                events = {
                    name = L["EventNotifier_Events"],
                    type = "group",
                    inline = true,
                    order = 40,
                    args = {
                        checkEvents = {
                            name = L["EventNotifier_Calendar"],
                            type = "toggle",
                            get = function() return EventNotifier.db.profile.checkEvents end,
                            set = function(info, value)
                                EventNotifier.db.profile.checkEvents = value
                            end,
                            order = 10,
                        },
                        checkGuildEvents = {
                            name = L["EventNotifier_Guild"],
                            type = "toggle",
                            get = function() return EventNotifier.db.profile.checkGuildEvents end,
                            set = function(info, value)
                                EventNotifier.db.profile.checkGuildEvents = value
                            end,
                            order = 20,
                        },
                        checkMinimapRares = {
                            name = _G.MINIMAP_LABEL.." ".._G.ITEM_QUALITY3_DESC,
                            type = "toggle",
                            get = function() return EventNotifier.db.profile.checkMinimapRares end,
                            set = function(info, value)
                                EventNotifier.db.profile.checkMinimapRares = value
                            end,
                            order = 30,
                        },
                    },
                },
            },
        }
    end
    local frameMover do
        local MODNAME = "FrameMover"
        local FrameMover = RealUI:GetModule(MODNAME)

        local FrameList = FrameMover.FrameList
        local MoveFrameGroup = FrameMover.MoveFrameGroup

        -- Create UIFrames options table
        local uiFramesOpts do
            uiFramesOpts = {
                name = L["FrameMover_UIFrames"],
                type = "group",
                desc = L["General_DisabledByModule"]:format(MODNAME),
                disabled = function() if RealUI:GetModuleEnabled(MODNAME) then return false else return true end end,
                order = 60,
                args = {},
            }
            for uiSlug, ui in next, FrameList.uiframes do
                -- Create base options for UIFrames
                uiFramesOpts.args[uiSlug] = {
                    type = "group",
                    name = ui.name,
                    order = 10, -- the same for all: the pages sort by name
                    args = {
                        header = {
                            type = "header",
                            name = L["FrameMover_FrameHeader"]:format(ui.name),
                            order = 10,
                        },
                        enabled = {
                            type = "toggle",
                            name = L["ActionBars_Move"]:format(ui.name),
                            get = function(info) return FrameMover.db.profile.uiframes[uiSlug].move end,
                            set = function(info, value)
                                FrameMover.db.profile.uiframes[uiSlug].move = value
                                if FrameMover.db.profile.uiframes[uiSlug].move and ui.frames then MoveFrameGroup(ui.frames, FrameMover.db.profile.uiframes[uiSlug].frames) end
                            end,
                            order = 20,
                        },
                    },
                }

                -- Create options table for Frames
                if ui.frames then
                    uiFramesOpts.args[uiSlug].args.framesLocked = LockNote(25,
                        L["General_LockedBy"]:format(L["ActionBars_Move"]:format(ui.name)),
                        function() return RealUI:GetModuleEnabled(MODNAME) and not FrameMover.db.profile.uiframes[uiSlug].move end)
                    local frameopts = {
                        name = L["FrameMover_Frames"],
                        type = "group",
                        inline = true,
                        desc = L["FrameMover_DisabledNoMove"],
                        disabled = function() if FrameMover.db.profile.uiframes[uiSlug].move then return false else return true end end,
                        order = 30,
                        args = {},
                    }
                    local FrameOrderCnt = 10
                    for i = 1, #ui.frames do
                        frameopts.args[tostring(i)] = {
                            type = "group",
                            name = ui.frames[i].name,
                            inline = true,
                            order = FrameOrderCnt,
                            args = {
                                x = {
                                    type = "input",
                                    name = L["General_XOffset"],
                                    width = "half",
                                    order = 10,
                                    get = function(info) return tostring(FrameMover.db.profile.uiframes[uiSlug].frames[i].x) end,
                                    set = function(info, value)
                                        value = ValidateOffset(value)
                                        FrameMover.db.profile.uiframes[uiSlug].frames[i].x = value
                                        MoveFrameGroup(ui.frames, FrameMover.db.profile.uiframes[uiSlug].frames)
                                    end,
                                },
                                yoffset = {
                                    type = "input",
                                    name = L["General_YOffset"],
                                    width = "half",
                                    order = 20,
                                    get = function(info) return tostring(FrameMover.db.profile.uiframes[uiSlug].frames[i].y) end,
                                    set = function(info, value)
                                        value = ValidateOffset(value)
                                        FrameMover.db.profile.uiframes[uiSlug].frames[i].y = value
                                        MoveFrameGroup(ui.frames, FrameMover.db.profile.uiframes[uiSlug].frames)
                                    end,
                                },
                                anchorto = {
                                    type = "select",
                                    name = L["General_AnchorTo"],
                                    get = function(info)
                                        for idx, point in next, RealUI.globals.anchorPoints do
                                            if point == FrameMover.db.profile.uiframes[uiSlug].frames[i].rpoint then return idx end
                                        end
                                    end,
                                    set = function(info, value)
                                        FrameMover.db.profile.uiframes[uiSlug].frames[i].rpoint = RealUI.globals.anchorPoints[value]
                                        MoveFrameGroup(ui.frames, FrameMover.db.profile.uiframes[uiSlug].frames)
                                    end,
                                    style = "dropdown",
                                    values = RealUI.globals.anchorPoints,
                                    order = 30,
                                },
                                anchorfrom = {
                                    type = "select",
                                    name = L["General_AnchorFrom"],
                                    get = function(info)
                                        for idx, point in next, RealUI.globals.anchorPoints do
                                            if point == FrameMover.db.profile.uiframes[uiSlug].frames[i].point then return idx end
                                        end
                                    end,
                                    set = function(info, value)
                                        FrameMover.db.profile.uiframes[uiSlug].frames[i].point = RealUI.globals.anchorPoints[value]
                                        MoveFrameGroup(ui.frames, FrameMover.db.profile.uiframes[uiSlug].frames)
                                    end,
                                    style = "dropdown",
                                    values = RealUI.globals.anchorPoints,
                                    order = 40,
                                },
                            },
                        }
                        FrameOrderCnt = FrameOrderCnt + 10
                    end

                    -- Add Frames to UI Frames options
                    uiFramesOpts.args[uiSlug].args.frames = frameopts
                end
            end
            uiFramesOpts.args.worldstate = nil -- its frame is gone from the game
        end

        -- Add extra options to Options table
        frameMover = {
            name = L["Systems_ModuleFrameMover"],
            desc = L["FrameMover_Desc"],
            type = "group",
            args = {
                header = {
                    type = "header",
                    name = L["Systems_ModuleFrameMover"],
                    order = 10,
                },
                desc = {
                    type = "description",
                    name = L["FrameMover_Desc"],
                    fontSize = "medium",
                    order = 20,
                },
                docPanel = {
                    type = "description",
                    name = L["FrameMover_Help"],
                    fontSize = "medium",
                    order = 25,
                },
                enabled = RealUI.NeedsReload({
                    name = L["General_Enabled"],
                    desc = L["General_EnabledModuleDesc"]:format(L["Systems_ModuleFrameMover"]),
                    type = "toggle",
                    get = function() return RealUI:GetModuleEnabled(MODNAME) end,
                    set = function(info, value)
                        RealUI:SetModuleEnabled(MODNAME, value)
                    end,
                    order = 30,
                }),
                pageLocked = LockNote(31, L["General_LockedBy"]:format(L["General_Enabled"]), function()
                    return not RealUI:GetModuleEnabled(MODNAME)
                end),
                uiframes = uiFramesOpts,
            },
        }
    end
    local editMode do
        local EditModeManager = RealUI.EditModeManager
        local LAYOUT_TYPE_NAMES = {
            [1] = L["EditMode_TypeAccount"],
            [2] = L["EditMode_TypeCharacter"],
        }
        local ROLE_LAYOUT_NAMES = {
            dpstank = "RealUI",
            healing = "RealUI-Healing",
        }

        -- B407: on or off, then the panel shows what really happened. A written
        -- layout taints Edit Mode until a reload, so ask for one.
        local function SetPerCharacter(enabled, copyAccount)
            local ok, message = EditModeManager:SetPerCharacter(enabled, copyAccount)
            if ok then
                RealUI:FlagReloadPending()
                if not _G.LibStub("AceConfigDialog-3.0").OpenFrames.RealUI then
                    RealUI:PromptPendingReload() -- the window that would ask is closed
                end
            elseif message then
                RealUI:Print(message)
            end
            _G.LibStub("AceConfigRegistry-3.0"):NotifyChange("RealUI")
        end
        _G.StaticPopupDialogs["REALUI_CHARACTER_LAYOUTS"] = {
            text = L["EditMode_CharacterPrompt"],
            button1 = L["EditMode_CharacterCopies"],
            button2 = _G.CANCEL,
            button3 = L["EditMode_CharacterDefaults"],
            OnAccept = function() SetPerCharacter(true, true) end,
            OnAlt = function() SetPerCharacter(true, false) end,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
        }

        editMode = {
            name = L["EditMode_Page"],
            desc = L["EditMode_PageDesc"],
            type = "group",
            args = {
                header = {
                    type = "header",
                    name = L["EditMode_Page"],
                    order = 10,
                },
                desc = {
                    type = "description",
                    name = L["EditMode_Intro"],
                    fontSize = "medium",
                    order = 20,
                },
                status = {
                    type = "description",
                    arg = "lock",
                    name = function()
                        if not EditModeManager or not EditModeManager:IsInitialized() then
                            return L["EditMode_NotReady"]
                        end
                        local role = (RealUI.cLayout == 2) and "healing" or "dpstank"
                        local layoutName = ROLE_LAYOUT_NAMES[role] or _G.UNKNOWN
                        local layoutType = EditModeManager:GetUsedLayoutType() or EditModeManager:GetCurrentLayoutType()
                        local typeName = LAYOUT_TYPE_NAMES[layoutType] or _G.UNKNOWN
                        return L["EditMode_Status"]:format(layoutName, typeName)
                    end,
                    fontSize = "medium",
                    order = 30,
                },
                gap1 = {
                    name = " ",
                    type = "description",
                    order = 35,
                },
                reapply = {
                    type = "execute",
                    name = L["EditMode_Reapply"],
                    desc = L["EditMode_ReapplyDesc"],
                    disabled = function()
                        return not EditModeManager or not EditModeManager:IsInitialized()
                    end,
                    func = function()
                        if not EditModeManager or not EditModeManager:IsInitialized() then return end
                        local role = (RealUI.cLayout == 2) and "healing" or "dpstank"
                        local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
                        local presetId = (display and display.presetId) or "standard"
                        EditModeManager:ApplyLayout(role, presetId)
                    end,
                    order = 40,
                },
                gap2 = {
                    name = " ",
                    type = "description",
                    order = 45,
                },
                perCharacter = {
                    type = "toggle",
                    name = L["EditMode_PerCharacter"],
                    desc = L["EditMode_PerCharacterDesc"] .. "\n\n" .. L["Scope_ControlCharacter"],
                    disabled = function()
                        return not EditModeManager or not EditModeManager:IsInitialized()
                    end,
                    get = function()
                        local dbc = RealUI.db and RealUI.db.char
                        if dbc and dbc.editmode then
                            return dbc.editmode.perCharacter
                        end
                        return false
                    end,
                    set = function(info, value)
                        if EditModeManager and EditModeManager:IsInitialized() then
                            if value and EditModeManager:CanCopyAccountLayouts() then
                                _G.StaticPopup_Show("REALUI_CHARACTER_LAYOUTS")
                            else
                                SetPerCharacter(value)
                            end
                        end
                    end,
                    order = 50,
                },
            },
        }
    end
    do
        local MODNAME = "MinimapAdv"
        local MinimapAdv = RealUI:GetModule(MODNAME)
        local minimapOffsets = {
            {x = 7, y = -7},
            {x = -7, y = -7},
            {x = 7, y = 28},
            {x = -7, y = 28},
        }
        local minimapAnchors = {
            "TOPLEFT",
            "TOPRIGHT",
            "BOTTOMLEFT",
            "BOTTOMRIGHT",
        }
        optArgs.minimap = {
            name = _G.MINIMAP_LABEL,
            desc = L["Minimap_Desc"],
            type = "group",
            childGroups = "tab",
            args = {
                header = {
                    name = _G.MINIMAP_LABEL,
                    type = "header",
                    order = 10,
                },
                desc = {
                    name = L["Minimap_Desc"],
                    type = "description",
                    fontSize = "medium",
                    order = 20,
                },
                enabled = RealUI.NeedsReload({
                    name = L["General_Enabled"],
                    desc = L["General_EnabledModuleDesc"]:format(_G.MINIMAP_LABEL),
                    type = "toggle",
                    get = function() return RealUI:GetModuleEnabled(MODNAME) end,
                    set = function(info, value)
                        RealUI:SetModuleEnabled(MODNAME, value)
                    end,
                    order = 30,
                }),
                pageLocked = LockNote(30.5, L["General_LockedByPage"]:format(_G.MINIMAP_LABEL), function()
                    return not RealUI:GetModuleEnabled(MODNAME)
                end),
                gap1 = {
                    name = " ",
                    type = "description",
                    order = 31,
                },
                information = {
                    name = L["Minimap_Information"],
                    type = "group",
                    desc = L["General_DisabledByModule"]:format(_G.MINIMAP_LABEL),
                    disabled = function() if RealUI:GetModuleEnabled(MODNAME) then return false else return true end end,
                    order = 40,
                    args = {
                        minimapbuttons = RealUI.NeedsReload({
                            name = L["Minimap_HideButtons"],
                            desc = L["Minimap_HideButtonsDesc"],
                            type = "toggle",
                            get = function(info) return MinimapAdv.db.profile.information.minimapbuttons end,
                            set = function(info, value)
                                MinimapAdv.db.profile.information.minimapbuttons = value
                            end,
                            order = 20,
                        }),
                        location = {
                            name = L["Minimap_Location"],
                            desc = L["Minimap_LocationDesc"],
                            type = "toggle",
                            get = function(info) return MinimapAdv.db.profile.information.location end,
                            set = function(info, value)
                                MinimapAdv.db.profile.information.location = value
                                MinimapAdv:UpdateInfoPosition()
                            end,
                            order = 30,
                        },
                        queueEye = RealUI.NeedsReload({
                            name = L["Minimap_QueueEye"],
                            desc = L["Minimap_QueueEyeDesc"],
                            type = "select",
                            values = {
                                minimap = L["Minimap_QueueEyeCorner"],
                                editmode = L["Minimap_QueueEyeBlizzard"],
                            },
                            sorting = { "minimap", "editmode" },
                            -- Retail 12.1.7+: RealUI's Edit Mode layout places it
                            hidden = function()
                                return MinimapAdv:IsQueueEyeInLayout()
                            end,
                            get = function(info)
                                return MinimapAdv:DocksQueueEye() and "minimap" or "editmode"
                            end,
                            set = function(info, value)
                                MinimapAdv.db.profile.information.queueEye = value
                            end,
                            order = 35,
                        }),
                        hideDiel = {
                            name = L["Minimap_HideDiel"],
                            desc = L["Minimap_HideDielDesc"],
                            type = "toggle",
                            -- B304: WoW Forever only, the badge exists nowhere else
                            hidden = function()
                                return not RealUI.isForever
                            end,
                            get = function(info)
                                return MinimapAdv.db.profile.information.hideDiel ~= false
                            end,
                            set = function(info, value)
                                MinimapAdv.db.profile.information.hideDiel = value
                                MinimapAdv:UpdateDielPosition()
                            end,
                            order = 36,
                        },
                        hideCompartment = {
                            name = L["Minimap_HideAddonBox"],
                            desc = L["Minimap_HideAddonBoxDesc"],
                            type = "toggle",
                            get = function(info)
                                return MinimapAdv.db.profile.information.hideCompartment ~= false
                            end,
                            set = function(info, value)
                                MinimapAdv.db.profile.information.hideCompartment = value
                                MinimapAdv:UpdateAddonCompartmentShown()
                            end,
                            order = 37,
                        },
                        gap = {
                            name = L["UnitFrames_Gap"],
                            desc = L["Minimap_GapDesc"],
                            type = "range",
                            min = 1, max = 28, step = 1,
                            get = function(info) return MinimapAdv.db.profile.information.gap end,
                            set = function(info, value)
                                MinimapAdv.db.profile.information.gap = value
                                MinimapAdv:UpdateInfoPosition()
                            end,
                            order = 40,
                        },
                    },
                },
                hidden = {
                    name = L["Minimap_AutoHide"],
                    type = "group",
                    desc = L["General_DisabledByModule"]:format(_G.MINIMAP_LABEL),
                    disabled = function() if RealUI:GetModuleEnabled(MODNAME) then return false else return true end end,
                    order = 50,
                    args = {
                        enabled = {
                            name = L["General_Enabled"],
                            type = "toggle",
                            get = function(info) return MinimapAdv.db.profile.hidden.enabled end,
                            set = function(info, value) MinimapAdv.db.profile.hidden.enabled = value end,
                            order = 10,
                        },
                        gap1 = {
                            name = " ",
                            type = "description",
                            order = 11,
                        },
                        zonesLocked = LockNote(12, L["General_LockedBy"]:format(L["General_Enabled"]), function()
                            return RealUI:GetModuleEnabled(MODNAME) and not MinimapAdv.db.profile.hidden.enabled
                        end),
                        zones = {
                            name = L["Minimap_AutoHideIn"],
                            type = "group",
                            inline = true,
                            desc = L["Minimap_DisabledNoAutoHide"],
                            disabled = function()
                                return not(MinimapAdv.db.profile.hidden.enabled and RealUI:GetModuleEnabled(MODNAME))
                            end,
                            order = 20,
                            args = {
                                arena = {
                                    name = L["Minimap_AutoHideArenas"],
                                    type = "toggle",
                                    get = function(info) return MinimapAdv.db.profile.hidden.zones.arena end,
                                    set = function(info, value) MinimapAdv.db.profile.hidden.zones.arena = value end,
                                    order = 10,
                                },
                                pvp = {
                                    name = _G.BATTLEGROUNDS,
                                    type = "toggle",
                                    get = function(info) return MinimapAdv.db.profile.hidden.zones.pvp end,
                                    set = function(info, value) MinimapAdv.db.profile.hidden.zones.pvp = value end,
                                    order = 200,
                                },
                                party = {
                                    name = _G.DUNGEONS,
                                    type = "toggle",
                                    get = function(info) return MinimapAdv.db.profile.hidden.zones.party end,
                                    set = function(info, value) MinimapAdv.db.profile.hidden.zones.party = value end,
                                    order = 30,
                                },
                                raid = {
                                    name = _G.RAIDS,
                                    type = "toggle",
                                    get = function(info) return MinimapAdv.db.profile.hidden.zones.raid end,
                                    set = function(info, value) MinimapAdv.db.profile.hidden.zones.raid = value end,
                                    order = 40,
                                },
                            },
                        },
                    },
                },
                sizeposition = {
                    name = L["General_Position"],
                    type = "group",
                    desc = L["General_DisabledByModule"]:format(_G.MINIMAP_LABEL),
                    disabled = function() if RealUI:GetModuleEnabled(MODNAME) then return false else return true end end,
                    order = 60,
                    args = {
                        -- B280: once Edit Mode places the minimap, one line stands here in place
                        -- of RealUI's own options, which are still there for everybody else.
                        editmode = {
                            name = function()
                                if MinimapAdv:IsEditModePlaced() then
                                    return L["Minimap_PlacedByEditMode"]
                                end
                                return L["Minimap_PlacedByRealUI"]
                            end,
                            type = "description",
                            fontSize = "medium",
                            order = 1,
                        },
                        moveover = {
                            name = L["Minimap_MoveToEditMode"],
                            type = "execute",
                            width = "double",
                            hidden = function() return MinimapAdv:IsEditModePlaced() end,
                            func = function() MinimapAdv:ShowEditModePrompt() end,
                            order = 2,
                        },
                        scope = {
                            name = L["Minimap_PositionScope"],
                            desc = L["Minimap_PositionScopeDesc"],
                            type = "select",
                            values = { char = L["Minimap_ScopeCharacter"], global = L["Minimap_ScopeAll"] },
                            hidden = function() return MinimapAdv:IsEditModePlaced() end,
                            get = function(info) return MinimapAdv.db.global.positionScope end,
                            set = function(info, value) MinimapAdv:SetPositionScope(value) end,
                            order = 5,
                        },
                        size = {
                            name = L["General_Size"],
                            desc = L["Minimap_SizeDesc"] .. "\n\n" .. L["Scope_ControlMinimap"],
                            type = "range",
                            min = 134, max = 250, step = 1,
                            hidden = function() return MinimapAdv:IsEditModePlaced() end,
                            get = function(info) return MinimapAdv:GetPositionDB().size end,
                            set = function(info, value)
                                MinimapAdv:GetPositionDB().size = value
                                MinimapAdv:UpdateMinimapPosition()
                            end,
                            order = 10,
                        },
                        position = {
                            name = L["General_Position"],
                            type = "group",
                            inline = true,
                            hidden = function() return MinimapAdv:IsEditModePlaced() end, -- the four in it too
                            order = 20,
                            args = {
                                scale = {
                                    name = L["General_Scale"],
                                    desc = L["Scope_ControlMinimap"],
                                    type = "range",
                                    isPercent = true,
                                    min = 0.5, max = 2, step = 0.05,
                                    get = function(info) return MinimapAdv:GetPositionDB().scale end,
                                    set = function(info, value)
                                        MinimapAdv:GetPositionDB().scale = value
                                        MinimapAdv:UpdateMinimapPosition()
                                    end,
                                    order = 10,
                                },
                                xoffset = {
                                    name = L["General_XOffset"],
                                    desc = L["Scope_ControlMinimap"],
                                    type = "input",
                                    width = "half",
                                    get = function(info) return tostring(MinimapAdv:GetPositionDB().x) end,
                                    set = function(info, value)
                                        value = ValidateOffset(value)
                                        MinimapAdv:GetPositionDB().x = value
                                        MinimapAdv:UpdateMinimapPosition()
                                    end,
                                    order = 20,
                                },
                                yoffset = {
                                    name = L["General_YOffset"],
                                    desc = L["Scope_ControlMinimap"],
                                    type = "input",
                                    width = "half",
                                    get = function(info) return tostring(MinimapAdv:GetPositionDB().y) end,
                                    set = function(info, value)
                                        value = ValidateOffset(value)
                                        MinimapAdv:GetPositionDB().y = value
                                        MinimapAdv:UpdateMinimapPosition()
                                    end,
                                    order = 30,
                                },
                                anchorto = {
                                    name = L["General_AnchorTo"],
                                    desc = L["Scope_ControlMinimap"],
                                    type = "select",
                                    values = minimapAnchors,
                                    get = function(info)
                                        local pos = MinimapAdv:GetPositionDB()
                                        for k, v in next, minimapAnchors do
                                            if v == pos.anchorto then return k end
                                        end
                                    end,
                                    set = function(info, value)
                                        local pos = MinimapAdv:GetPositionDB()
                                        pos.anchorto = minimapAnchors[value]
                                        pos.x        = minimapOffsets[value].x
                                        pos.y        = minimapOffsets[value].y
                                        MinimapAdv:UpdateMinimapPosition()
                                    end,
                                    order = 40,
                                },
                            },
                        },
                    },
                },
                expand = {
                    name = L["Minimap_FarmMode"],
                    type = "group",
                    desc = L["General_DisabledByModule"]:format(_G.MINIMAP_LABEL),
                    disabled = function() if RealUI:GetModuleEnabled(MODNAME) then return false else return true end end,
                    order = 70,
                    args = {
                        appearance = {
                            name = _G.APPEARANCE_LABEL,
                            type = "group",
                            inline = true,
                            order = 10,
                            args = {
                                scale = {
                                    name = L["General_Scale"],
                                    type = "range",
                                    isPercent = true,
                                    min = 0.5, max = 2, step = 0.05,
                                    get = function(info) return MinimapAdv.db.profile.expand.appearance.scale end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.expand.appearance.scale = value
                                        MinimapAdv:UpdateMinimapPosition()
                                    end,
                                    order = 10,
                                },
                                opacity = {
                                    name = _G.OPACITY,
                                    type = "range",
                                    isPercent = true,
                                    min = 0, max = 1, step = 0.05,
                                    get = function(info) return MinimapAdv.db.profile.expand.appearance.opacity end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.expand.appearance.opacity = value
                                        MinimapAdv:UpdateMinimapPosition()
                                    end,
                                    order = 20,
                                },
                            },
                        },
                        gap1 = {
                            name = " ",
                            type = "description",
                            order = 21,
                        },
                        position = {
                            name = L["General_Position"],
                            type = "group",
                            inline = true,
                            order = 30,
                            args = {
                                xoffset = {
                                    name = L["General_XOffset"],
                                    type = "input",
                                    width = "half",
                                    get = function(info) return tostring(MinimapAdv.db.profile.expand.position.x) end,
                                    set = function(info, value)
                                        value = ValidateOffset(value)
                                        MinimapAdv.db.profile.expand.position.x = value
                                        MinimapAdv:UpdateMinimapPosition()
                                    end,
                                    order = 10,
                                },
                                yoffset = {
                                    name = L["General_YOffset"],
                                    type = "input",
                                    width = "half",
                                    get = function(info) return tostring(MinimapAdv.db.profile.expand.position.y) end,
                                    set = function(info, value)
                                        value = ValidateOffset(value)
                                        MinimapAdv.db.profile.expand.position.y = value
                                        MinimapAdv:UpdateMinimapPosition()
                                    end,
                                    order = 20,
                                },
                                anchorto = {
                                    name = L["General_AnchorTo"],
                                    type = "select",
                                    values = minimapAnchors,
                                    get = function(info)
                                        for k, v in next, minimapAnchors do
                                            if v == MinimapAdv.db.profile.expand.position.anchorto then return k end
                                        end
                                    end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.expand.position.anchorto = minimapAnchors[value]
                                        MinimapAdv.db.profile.expand.position.x = minimapOffsets[value].x
                                        MinimapAdv.db.profile.expand.position.y = minimapOffsets[value].y
                                        MinimapAdv:UpdateMinimapPosition()
                                    end,
                                    order = 30,
                                },
                            },
                        },
                        gap2 = {
                            name = " ",
                            type = "description",
                            order = 31,
                        },
                        extras = {
                            name = L["Pages_Extras"],
                            type = "group",
                            inline = true,
                            order = 40,
                            args = {
                                gatherertoggle = {
                                    name = L["Minimap_Gatherer"],
                                    desc = L["Minimap_GathererDesc"],
                                    type = "toggle",
                                    disabled = function() if not _G.Gatherer then return true else return false end end,
                                    get = function(info) return MinimapAdv.db.profile.expand.extras.gatherertoggle end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.expand.extras.gatherertoggle = value
                                        MinimapAdv:ToggleGatherer()
                                    end,
                                    order = 10,
                                },
                                gathererMissing = LockNote(40, L["Minimap_GathererMissing"], function() return not _G.Gatherer end),
                                clickthrough = {
                                    name = L["Minimap_Clickthrough"],
                                    desc = L["Minimap_ClickthroughDesc"],
                                    type = "toggle",
                                    get = function(info) return MinimapAdv.db.profile.expand.extras.clickthrough end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.expand.extras.clickthrough = value
                                        MinimapAdv:UpdateClickthrough()
                                    end,
                                    order = 20,
                                },
                                hidepoi = {
                                    name = L["Minimap_HidePOI"],
                                    type = "toggle",
                                    get = function(info) return MinimapAdv.db.profile.expand.extras.hidepoi end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.expand.extras.hidepoi = value
                                        MinimapAdv:UpdateFarmModePOI()
                                    end,
                                    order = 30,
                                },
                                showtracking = {
                                    name = L["Minimap_ShowTracking"],
                                    type = "toggle",
                                    get = function(info) return MinimapAdv.db.profile.expand.extras.showtracking end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.expand.extras.showtracking = value
                                        MinimapAdv:UpdateFarmModeShowTracking()
                                    end,
                                    order = 30,
                                },
                                farmlist = {
                                    name = L["FarmList"],
                                    desc = L["FarmList_Desc"],
                                    type = "toggle",
                                    get = function(info) return RealUI:GetModule("FarmList"):IsOn() end,
                                    set = function(info, value) RealUI:GetModule("FarmList"):SetOn(value) end,
                                    order = 40,
                                },
                            },
                        },
                    },
                },
                poi = {
                    name = L["Minimap_POI"],
                    type = "group",
                    desc = L["General_DisabledByModule"]:format(_G.MINIMAP_LABEL),
                    disabled = function() if RealUI:GetModuleEnabled(MODNAME) then return false else return true end end,
                    order = 80,
                    args = {
                        enabled = {
                            name = L["General_Enabled"],
                            desc = L["Minimap_POIEnabledDesc"],
                            type = "toggle",
                            get = function(info) return MinimapAdv.db.profile.poi.enabled end,
                            set = function(info, value)
                                MinimapAdv.db.profile.poi.enabled = value
                                MinimapAdv:UpdatePOIEnabled()
                            end,
                            order = 10,
                        },
                        gap1 = {
                            name = " ",
                            type = "description",
                            order = 11,
                        },
                        poiLocked = LockNote(12, L["General_LockedBy"]:format(L["General_Enabled"]), function()
                            return RealUI:GetModuleEnabled(MODNAME) and not MinimapAdv.db.profile.poi.enabled
                        end),
                        general = {
                            name = L["Minimap_POIGeneral"],
                            type = "group",
                            inline = true,
                            desc = L["Minimap_DisabledNoPOI"],
                            disabled = function()
                                return not(MinimapAdv.db.profile.poi.enabled and RealUI:GetModuleEnabled(MODNAME))
                            end,
                            order = 20,
                            args = {
                                watchedOnly = {
                                    name = L["Minimap_POIWatched"],
                                    desc = L["Minimap_POIWatchedDesc"],
                                    type = "toggle",
                                    get = function(info) return MinimapAdv.db.profile.poi.watchedOnly end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.poi.watchedOnly = value
                                        MinimapAdv:POIUpdate()
                                    end,
                                    order = 10,
                                },
                                fadeEdge = {
                                    name = L["Minimap_POIFade"],
                                    desc = L["Minimap_POIFadeDesc"],
                                    type = "toggle",
                                    get = function(info) return MinimapAdv.db.profile.poi.fadeEdge end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.poi.fadeEdge = value
                                        MinimapAdv:UpdatePOIVisibility()
                                    end,
                                    order = 10,
                                },
                            },
                        },
                        gap2 = {
                            name = " ",
                            type = "description",
                            order = 21,
                        },
                        icons = {
                            name = L["Minimap_POIIcons"],
                            type = "group",
                            inline = true,
                            desc = L["Minimap_DisabledNoPOI"],
                            disabled = function()
                                return not(MinimapAdv.db.profile.poi.enabled and RealUI:GetModuleEnabled(MODNAME))
                            end,
                            order = 30,
                            args = {
                                scale = {
                                    name = L["General_Scale"],
                                    type = "range",
                                    isPercent = true,
                                    min = 0.1, max = 1.5, step = 0.05,
                                    get = function(info) return MinimapAdv.db.profile.poi.icons.scale end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.poi.icons.scale = value
                                        MinimapAdv:UpdatePOIVisibility()
                                    end,
                                    order = 10,
                                },
                                opacity = {
                                    name = _G.OPACITY,
                                    type = "range",
                                    isPercent = true,
                                    min = 0.5, max = 1, step = 0.01,
                                    get = function(info) return MinimapAdv.db.profile.poi.icons.opacity end,
                                    set = function(info, value)
                                        MinimapAdv.db.profile.poi.icons.opacity = value
                                        MinimapAdv:UpdatePOIVisibility()
                                    end,
                                    order = 10,
                                },
                            },
                        },
                    },
                },
            },
        }
    end
    local mirrorBar do
        local MODNAME = "MirrorBar"
        local MirrorBar = RealUI:GetModule(MODNAME)
        mirrorBar = {
            name = L["MirrorBar"],
            desc = L["MirrorBar_Desc"],
            type = "group",
            childGroups = "tab",
            args = {
                header = {
                    name = L["MirrorBar"],
                    type = "header",
                    order = 10,
                },
                desc = {
                    name = L["MirrorBar_Desc"],
                    type = "description",
                    fontSize = "medium",
                    order = 20,
                },
                enabled = {
                    name = L["General_Enabled"],
                    desc = L["MirrorBar_EnabledDesc"],
                    type = "toggle",
                    get = function() return RealUI:GetModuleEnabled(MODNAME) end,
                    set = function(info, value)
                        RealUI:SetModuleEnabled(MODNAME, value)
                        if not value then RealUI:FlagReloadPending() end
                    end,
                    order = 30,
                },
                pageLocked = LockNote(30.5, L["General_LockedBy"]:format(L["General_Enabled"]), function()
                    return not RealUI:GetModuleEnabled(MODNAME)
                end),
                gap1 = {
                    name = " ",
                    type = "description",
                    order = 31,
                },
                size = {
                    name = L["General_Size"],
                    type = "group",
                    inline = true,
                    desc = L["General_DisabledByModule"]:format(L["MirrorBar"]),
                    disabled = function() if RealUI:GetModuleEnabled(MODNAME) then return false else return true end end,
                    order = 50,
                    args = {
                        width = {
                            name = L["HuD_Width"],
                            type = "input",
                            width = "half",
                            get = function(info) return _G.tostring(MirrorBar.db.profile.size.width) end,
                            set = function(info, value)
                                value = ValidateOffset(value)
                                MirrorBar.db.profile.size.width = value
                                MirrorBar:UpdatePosition()
                            end,
                            order = 10,
                        },
                        height = {
                            name = L["HuD_Height"],
                            type = "input",
                            width = "half",
                            get = function(info) return _G.tostring(MirrorBar.db.profile.size.height) end,
                            set = function(info, value)
                                value = ValidateOffset(value)
                                MirrorBar.db.profile.size.height = value
                                MirrorBar:UpdatePosition()
                            end,
                            order = 20,
                        },
                    },
                },
                gap2 = {
                    name = " ",
                    type = "description",
                    order = 51,
                },
                position = {
                    name = L["General_Position"],
                    type = "group",
                    inline = true,
                    desc = L["General_DisabledByModule"]:format(L["MirrorBar"]),
                    disabled = function() if RealUI:GetModuleEnabled(MODNAME) then return false else return true end end,
                    order = 60,
                    args = {
                        position = {
                            name = L["General_Position"],
                            type = "group",
                            inline = true,
                            order = 10,
                            args = {
                                xoffset = {
                                    name = L["General_XOffset"],
                                    type = "input",
                                    width = "half",
                                    get = function(info) return _G.tostring(MirrorBar.db.profile.position.x) end,
                                    set = function(info, value)
                                        value = ValidateOffset(value)
                                        MirrorBar.db.profile.position.x = value
                                        MirrorBar:UpdatePosition()
                                    end,
                                    order = 10,
                                },
                                yoffset = {
                                    name = L["General_YOffset"],
                                    type = "input",
                                    width = "half",
                                    get = function(info) return _G.tostring(MirrorBar.db.profile.position.y) end,
                                    set = function(info, value)
                                        value = ValidateOffset(value)
                                        MirrorBar.db.profile.position.y = value
                                        MirrorBar:UpdatePosition()
                                    end,
                                    order = 20,
                                },
                                anchorto = {
                                    name = L["General_AnchorTo"],
                                    type = "select",
                                    style = "dropdown",
                                    values = RealUI.globals.anchorPoints,
                                    get = function(info)
                                        for k,v in next, RealUI.globals.anchorPoints do
                                            if v == MirrorBar.db.profile.position.anchorto then return k end
                                        end
                                    end,
                                    set = function(info, value)
                                        MirrorBar.db.profile.position.anchorto = RealUI.globals.anchorPoints[value]
                                        MirrorBar:UpdatePosition()
                                    end,
                                    order = 30,
                                },
                                anchorfrom = {
                                    name = L["General_AnchorFrom"],
                                    type = "select",
                                    style = "dropdown",
                                    values = RealUI.globals.anchorPoints,
                                    get = function(info)
                                        for k,v in next, RealUI.globals.anchorPoints do
                                            if v == MirrorBar.db.profile.position.anchorfrom then return k end
                                        end
                                    end,
                                    set = function(info, value)
                                        MirrorBar.db.profile.position.anchorfrom = RealUI.globals.anchorPoints[value]
                                        MirrorBar:UpdatePosition()
                                    end,
                                    order = 40,
                                },
                            },
                        },
                    },
                },
            },
        }
    end
    local screenSaver do
        local MODNAME = "ScreenSaver"
        local ScreenSaver = RealUI:GetModule(MODNAME)
        screenSaver = {
            name = L["ScreenSaver"],
            desc = L["ScreenSaver_Desc"],
            type = "group",
            childGroups = "tab",
            args = {
                header = {
                    name = L["ScreenSaver"],
                    type = "header",
                    order = 10,
                },
                desc = {
                    name = L["ScreenSaver_Desc"],
                    type = "description",
                    fontSize = "medium",
                    order = 20,
                },
                enabled = {
                    name = L["General_Enabled"],
                    desc = L["General_EnabledModuleDesc"]:format(L["ScreenSaver"]),
                    type = "toggle",
                    get = function() return RealUI:GetModuleEnabled(MODNAME) end,
                    set = function(info, value)
                        RealUI:SetModuleEnabled(MODNAME, value)
                    end,
                    order = 30,
                },
                pageLocked = LockNote(30.5, L["General_LockedBy"]:format(L["General_Enabled"]), function()
                    return not RealUI:GetModuleEnabled(MODNAME)
                end),
                gap1 = {
                    name = " ",
                    type = "description",
                    order = 31,
                },
                general = {
                    name = _G.GENERAL,
                    desc = L["General_DisabledByModule"]:format(L["ScreenSaver"]),
                    type = "group",
                    inline = true,
                    disabled = function() return not RealUI:GetModuleEnabled(MODNAME) end,
                    order = 40,
                    args = {
                        combatwarning = {
                            name = L["ScreenSaver_CombatWarning"],
                            desc = L["ScreenSaver_CombatWarningDesc"],
                            type = "toggle",
                            get = function() return ScreenSaver.db.profile.combatwarning end,
                            set = function(info, value)
                                ScreenSaver.db.profile.combatwarning = value
                            end,
                            order = 30,
                        },
                    },
                },
            },
        }
    end
    optArgs.frames = {
        name = L["Pages_Frames"],
        type = "group",
        args = {
            header = {
                name = L["Pages_Frames"],
                type = "header",
                order = 0.1,
            },
            editMode = editMode,
            frameMover = frameMover,
        },
    }
    optArgs.extras = {
        name = L["Pages_Extras"],
        type = "group",
        args = {
            header = {
                name = L["Pages_Extras"],
                type = "header",
                order = 0.1,
            },
            altPowerBar = altPowerBar,
            cooldown = cooldown,
            eventNotify = eventNotify,
            mirrorBar = mirrorBar,
            screenSaver = screenSaver,
            instantLootLocked = LockNote(51, L["Extras_LootMissing"], function()
                local Loot = RealUI:GetModule("Loot", true)
                return not (Loot and Loot.db)
            end),
            instantLoot = {
                name = L["Extras_InstantLoot"],
                desc = L["Extras_InstantLootDesc"] .. "\n\n" .. L["Scope_AccountWide"],
                type = "toggle",
                order = 50,
                get = function()
                    local Loot = RealUI:GetModule("Loot", true)
                    return Loot and Loot.db and Loot.db.global.instantLoot or false
                end,
                set = function(_, value)
                    local Loot = RealUI:GetModule("Loot", true)
                    if Loot and Loot.db then
                        Loot.db.global.instantLoot = value
                    end
                end,
                disabled = function()
                    local Loot = RealUI:GetModule("Loot", true)
                    return not (Loot and Loot.db)
                end,
            },
        }
    }

    local InterfaceTweaks = RealUI:GetModule("InterfaceTweaks")
    local tweaks = InterfaceTweaks:GetTweaks()
    for tag, info in next, tweaks do
        local page = tag == "dragFrames" and optArgs.frames or optArgs.extras
        page.args[tag] = {
            name = L[info.name],
            desc = L[info.name.."Desc"] .. "\n\n" .. L["Scope_AccountWide"],
            type = "toggle",
            get = function() return InterfaceTweaks.db.global[tag] end,
            set = function(_, value)
                InterfaceTweaks.db.global[tag] = value
                if info.setEnabled then
                    info.setEnabled(value)
                end
            end
        }
    end
end
