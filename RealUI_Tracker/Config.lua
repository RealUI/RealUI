local RealUI_Tracker = LibStub("AceAddon-3.0"):GetAddon("RealUI_Tracker")
local L = _G.RealUI.L

---------------------------------------------------------
-- ObjectivesAdv config migration (Task 8)
---------------------------------------------------------

-- 8.1–8.3: Migrate settings from the old ObjectivesAdv namespace in RealUI.db
-- into RealUI_Tracker.db.profile. Fixes the "proffesion" → "professions" typo.
-- Gated on db.global.migratedFromObjectivesAdv so it only runs once per account.
function RealUI_Tracker:MigrateFromObjectivesAdv()
    -- 8.3: Gate — skip if already migrated
    if self.db.global.migratedFromObjectivesAdv then return end

    local RealUI_Core = _G.RealUI
    local old = RealUI_Core and RealUI_Core.db and RealUI_Core.db:GetNamespace("Objectives Adv.", true)
    if not old then return end
    local op = old.profile
    if not op then return end

    local db = self.db.profile

    -- Position
    if op.position then
        db.position.anchorTo        = op.position.anchorto   or db.position.anchorTo
        db.position.anchorFrom      = op.position.anchorfrom or db.position.anchorFrom
        db.position.x               = op.position.x          or db.position.x
        db.position.y               = op.position.y          or db.position.y
    end

    -- Context hide. The old collapse / collapseframe settings are not carried
    -- over: the per-instance collapse was dropped (tracker-widget-taint-rewrite D2).
    if op.hidden then
        for k, v in pairs(op.hidden.hide     or {}) do db.context.hide[k]     = v end

        -- Combat fade
        if op.hidden.combatfade then
            db.combatFade.enabled = op.hidden.combatfade.enabled
            if op.hidden.combatfade.opacity then
                local o = op.hidden.combatfade.opacity
                db.combatFade.opacity.incombat    = o.incombat
                db.combatFade.opacity.hurt        = o.hurt
                db.combatFade.opacity.target      = o.target
                db.combatFade.opacity.harmtarget  = o.harmtarget
                db.combatFade.opacity.outofcombat = o.outofcombat
            end
        end
    end

    -- 8.3: Mark migration done so it only runs once
    self.db.global.migratedFromObjectivesAdv = true
end

-- Remove saved settings whose features are gone, from every profile (the
-- defaults no longer carry them).
--  * tracker-widget-taint-rewrite D2, 2026-10-05: the per-instance module
--    collapse. It called SetCollapsed on the tracker modules from RealUI
--    code, which writes Blizzard's `isCollapsed` and schedules the tracker's
--    layout under RealUI taint; there is no clean version of it. The
--    per-instance hide settings stay and run as a fade.
--  * 2026-10-10: difficulty colour (retail scales most quests to the
--    player's level, and Forever colours titles natively) and Wrap Text,
--    which nothing ever read.
function RealUI_Tracker:DropRemovedSettings()
    local profiles = self.db.sv and self.db.sv.profiles
    if not profiles then return end
    for _, profile in pairs(profiles) do
        local ctx = profile.context
        if ctx then
            ctx.collapse = nil
            ctx.collapseModules = nil
            -- The opt-in Hidden mode was dropped the next day (D1).
            ctx.hideMode = nil
        end
        local display = profile.display
        if display then
            display.difficultyColor = nil
            display.wrapText = nil
        end
    end
end

---------------------------------------------------------
-- Config panel (Task 14)
---------------------------------------------------------

-- Combat fade opacity key order and labels (matches CombatFader.lua keyOrder)
local FADE_KEY_ORDER = {
    "incombat",
    "harmtarget",
    "target",
    "hurt",
    "outofcombat",
}
local FADE_KEY_LABELS = {
    incombat    = L["CombatFade_InCombat"],
    hurt        = L["Tracker_FadeHurt"],
    harmtarget  = L["Tracker_FadeHostile"],
    target      = L["Tracker_FadeFriendly"],
    outofcombat = L["CombatFade_NoCombat"],
}

local function BuildTrackerOptions()
    local db = RealUI_Tracker.db.profile

    -- Helper: get CombatFader module (may be nil)
    local function GetCombatFader()
        local RealUI_Core = _G.RealUI
        return RealUI_Core and RealUI_Core:GetModule("CombatFader", true)
    end

    ---------------------------------------------------------------------------
    -- Context section
    ---------------------------------------------------------------------------
    local contextArgs = {
        enabled = {
            name = L["Tracker_Hide"],
            desc = L["Tracker_HideDesc"],
            type = "toggle",
            width = "full",
            get = function() return db.context.enabled end,
            set = function(_, value)
                db.context.enabled = value
                RealUI_Tracker:UpdateState()
            end,
            order = 1,
        },
        hideNote = {
            name = L["Tracker_HideNote"],
            type = "description",
            order = 5,
        },
        bossFade = {
            name = L["Tracker_BossFade"],
            desc = L["Tracker_BossFadeDesc"],
            type = "toggle",
            width = "full",
            get = function() return db.context.bossFade end,
            set = function(_, value) db.context.bossFade = value; RealUI_Tracker:UpdateState() end,
            order = 30,
        },
        mouseover = {
            name = L["Tracker_Mouseover"],
            type = "group",
            inline = true,
            order = 40,
            args = {
                enabled = {
                    name = L["Tracker_MouseoverReveal"],
                    desc = L["Tracker_MouseoverRevealDesc"],
                    type = "toggle",
                    get = function() return db.mouseover.enabled end,
                    set = function(_, value) db.mouseover.enabled = value; RealUI_Tracker:UpdateMouseover() end,
                    order = 1,
                },
                alphaLocked = {
                    name = L["General_OtherLockedBy"]:format(L["Tracker_MouseoverOpacity"], L["Tracker_MouseoverReveal"]),
                    type = "description",
                    fontSize = "medium",
                    order = 3,
                    hidden = function() return db.mouseover.enabled end,
                    arg = "lock", -- a greyed control has no tooltip
                },
                alpha = {
                    name = L["Tracker_MouseoverOpacity"],
                    desc = L["General_LockedBy"]:format(L["Tracker_MouseoverReveal"]),
                    type = "range",
                    isPercent = true,
                    min = 0, max = 1, step = 0.05,
                    get = function() return db.mouseover.alpha end,
                    set = function(_, value) db.mouseover.alpha = value; RealUI_Tracker:UpdateMouseover() end,
                    disabled = function() return not db.mouseover.enabled end,
                    order = 2,
                },
            },
        },
        hideHeader = {
            name = L["Tracker_HideIn"],
            type = "description",
            order = 9,
        },
        hideLocked = {
            name = L["General_LockedBy"]:format(L["Tracker_Hide"]),
            type = "description",
            fontSize = "medium",
            order = 9.5,
            hidden = function() return db.context.enabled end,
            arg = "lock", -- a greyed control has no tooltip
        },
        hideArena = {
            name = _G.ARENA,
            desc = L["General_LockedBy"]:format(L["Tracker_Hide"]),
            type = "toggle",
            get = function() return db.context.hide.arena end,
            set = function(_, value) db.context.hide.arena = value; RealUI_Tracker:UpdateState() end,
            disabled = function() return not db.context.enabled end,
            order = 10,
        },
        hideRaid = {
            name = _G.RAIDS,
            desc = L["General_LockedBy"]:format(L["Tracker_Hide"]),
            type = "toggle",
            get = function() return db.context.hide.raid end,
            set = function(_, value) db.context.hide.raid = value; RealUI_Tracker:UpdateState() end,
            disabled = function() return not db.context.enabled end,
            order = 11,
        },
        hidePvp = {
            name = _G.BATTLEGROUNDS,
            desc = L["General_LockedBy"]:format(L["Tracker_Hide"]),
            type = "toggle",
            get = function() return db.context.hide.pvp end,
            set = function(_, value) db.context.hide.pvp = value; RealUI_Tracker:UpdateState() end,
            disabled = function() return not db.context.enabled end,
            order = 12,
        },
        hideParty = {
            name = _G.DUNGEONS,
            desc = L["General_LockedBy"]:format(L["Tracker_Hide"]),
            type = "toggle",
            get = function() return db.context.hide.party end,
            set = function(_, value) db.context.hide.party = value; RealUI_Tracker:UpdateState() end,
            disabled = function() return not db.context.enabled end,
            order = 13,
        },
        hideScenario = {
            name = _G.SCENARIOS,
            desc = L["General_LockedBy"]:format(L["Tracker_Hide"]),
            type = "toggle",
            get = function() return db.context.hide.scenario end,
            set = function(_, value) db.context.hide.scenario = value; RealUI_Tracker:UpdateState() end,
            disabled = function() return not db.context.enabled end,
            order = 14,
        },
    }

    ---------------------------------------------------------------------------
    -- Combat Fade section (14.4: read/write db.profile.combatFade directly,
    -- call CombatFader:RefreshMod() on changes — do NOT use AddFadeConfig)
    ---------------------------------------------------------------------------
    local FADE_LOCKED = L["General_LockedBy"]:format(L["Tracker_CombatFade"])
    local fadeOpacityArgs = {}
    for i, key in ipairs(FADE_KEY_ORDER) do
        fadeOpacityArgs[key] = {
            name = FADE_KEY_LABELS[key],
            desc = FADE_LOCKED,
            type = "range",
            isPercent = true,
            min = 0, max = 1, step = 0.05,
            get = function() return db.combatFade.opacity[key] end,
            set = function(_, value)
                db.combatFade.opacity[key] = value
                local cf = GetCombatFader()
                if cf then cf:RefreshMod() end
            end,
            disabled = function() return not db.combatFade.enabled end,
            order = i,
        }
    end

    local combatFadeArgs = {
        enabled = {
            name = L["Tracker_CombatFade"],
            desc = L["Tracker_CombatFadeDesc"],
            type = "toggle",
            width = "full",
            get = function() return db.combatFade.enabled end,
            set = function(_, value)
                db.combatFade.enabled = value
                local cf = GetCombatFader()
                if cf then cf:RefreshMod() end
            end,
            order = 1,
        },
        opacityLocked = {
            name = FADE_LOCKED,
            type = "description",
            fontSize = "medium",
            order = 5,
            hidden = function() return db.combatFade.enabled end,
            arg = "lock", -- a greyed control has no tooltip
        },
        opacity = {
            name = _G.OPACITY,
            desc = FADE_LOCKED,
            type = "group",
            inline = true,
            disabled = function() return not db.combatFade.enabled end,
            order = 10,
            args = fadeOpacityArgs,
        },
    }

    ---------------------------------------------------------------------------
    -- Display section
    ---------------------------------------------------------------------------
    local displayArgs = {
        questCount = {
            name = L["Tracker_QuestCount"],
            desc = L["Tracker_QuestCountDesc"],
            type = "toggle",
            get = function() return db.display.questCount end,
            set = function(_, value) db.display.questCount = value end,
            order = 1,
        },
        questCapacity = {
            name = L["Tracker_QuestCapacity"],
            desc = L["Tracker_QuestCapacityDesc"],
            type = "toggle",
            get = function() return db.display.questCapacity end,
            set = function(_, value)
                db.display.questCapacity = value
                RealUI_Tracker.UpdateContainerHeader()
            end,
            order = 2,
        },
        turnInColor = {
            name = L["Tracker_TurnInColor"],
            desc = L["Tracker_TurnInColorDesc"],
            type = "toggle",
            get = function() return db.display.turnInColor end,
            set = function(_, value)
                db.display.turnInColor = value
                RealUI_Tracker:RefreshTurnInColor()
            end,
            order = 3,
        },
        wowheadLink = {
            name = L["Tracker_Wowhead"],
            desc = L["Tracker_WowheadDesc"],
            type = "toggle",
            get = function() return db.display.wowheadLink end,
            set = function(_, value) db.display.wowheadLink = value end,
            order = 4,
        },
    }

    ---------------------------------------------------------------------------
    -- Item Button section
    ---------------------------------------------------------------------------
    local itemButtonArgs = {
        enabled = {
            name = L["Tracker_ItemButtonShow"],
            desc = L["Tracker_ItemButtonShowDesc"],
            type = "toggle",
            width = "full",
            get = function() return db.itemButton.enabled end,
            set = function(_, value)
                db.itemButton.enabled = value
                RealUI_Tracker:RefreshItemButton()
            end,
            order = 1,
        },
        note = {
            name = L["Tracker_ItemButtonNote"],
            type = "description",
            order = 2,
        },
        reset = {
            name = L["UnitFrames_GroupPositionReset"],
            desc = L["Tracker_ItemButtonResetDesc"],
            type = "execute",
            func = function() RealUI_Tracker:ResetItemButtonPosition() end,
            disabled = function() return not db.itemButton.enabled end,
            order = 3,
        },
        resetLocked = {
            name = L["General_OtherLockedBy"]:format(L["UnitFrames_GroupPositionReset"], L["Tracker_ItemButtonShow"]),
            type = "description",
            fontSize = "medium",
            order = 4,
            hidden = function() return db.itemButton.enabled end,
            arg = "lock", -- a greyed control has no tooltip
        },
    }

    ---------------------------------------------------------------------------
    -- Top-level Tracker group
    ---------------------------------------------------------------------------
    return {
        name = "Tracker",
        type = "group",
        childGroups = "tab",
        args = {
            scopeNote = {
                name = L["Scope_SavedFor"]:format(L["Scope_Character"]),
                type = "description",
                fontSize = "medium",
                order = 0,
            },
            header = {
                name = "RealUI Tracker",
                type = "header",
                order = 0.1,
            },
            desc = {
                name = L["Tracker_Desc"],
                type = "description",
                fontSize = "medium",
                order = 1,
            },
            context = {
                name = L["Tracker_Context"],
                type = "group",
                order = 20,
                args = contextArgs,
            },
            combatFade = {
                name = L["CombatFade"],
                type = "group",
                order = 30,
                args = combatFadeArgs,
            },
            display = {
                name = L["Tracker_Display"],
                type = "group",
                order = 40,
                args = displayArgs,
            },
            itemButton = {
                name = L["Tracker_ItemButton"],
                type = "group",
                order = 50,
                args = itemButtonArgs,
            },
        },
    }
end

-- Public: RealUI_Config puts this page into the RealUI options tree when it
-- loads, as it does for the other suite addons (ConfigBar.lua, MountPage).
function RealUI_Tracker:GetConfigOptions()
    return BuildTrackerOptions()
end
