-- Config.lua: AceConfig options table for RealUI_Auras
-- Exposes an "Auras" group that RealUI_Config pulls into the shared
-- RealUI options tree while it builds.
--
-- The "All rows" tab, one tab per unit with its two aura rows, and the Cooldown Manager tab
-- (spec aura-setup-review, task 4.5). A row setter writes the row's settings
-- for the current layout and asks RealUI_Auras to refresh the row: at once
-- out of combat, else when combat ends.

local AurasAddon = LibStub("AceAddon-3.0"):GetAddon("RealUI_Auras")
local L = _G.RealUI.L

-- AceConfigRegistry-3.0 ships inside RealUI_Config, which is LoadOnDemand, so it
-- does not exist when this file runs. Resolve it lazily instead.
local ACR
local function GetACR()
    ACR = ACR or LibStub("AceConfigRegistry-3.0", true)
    return ACR
end

local function NotifyChange()
    local acr = GetACR()
    if acr then
        acr:NotifyChange("RealUI")
    end
end

local BuildAurasOptions, BuildAllRowsOptions, BuildUnitOptions, BuildRowOptions, BuildCooldownMgrOptions

-- The unit tabs, in order, and their two rows (debuffs first, as built).
local UNIT_TABS = {
    { key = "player", name = _G.PLAYER, rows = { "playerDebuffs", "playerBuffs" } },
    { key = "target", name = _G.TARGET, rows = { "targetDebuffs", "targetBuffs" } },
    { key = "focus", name = _G.FOCUS, rows = { "focusDebuffs", "focusBuffs" } },
    { key = "targettarget", name = L["Auras_TargetOfTarget"], rows = { "totDebuffs", "totBuffs" } },
    { key = "boss", name = _G.BOSS, rows = { "bossDebuffs", "bossBuffs" } },
    { key = "arena", name = _G.ARENA, rows = { "arenaDebuffs", "arenaBuffs" } },
}

-- Anchor names (Rows.anchorNames) as the dropdown shows them.
local ANCHOR_LABELS = {
    TOPLEFT = L["Auras_AnchorTopLeft"],
    TOPRIGHT = L["Auras_AnchorTopRight"],
    BOTTOMLEFT = L["Auras_AnchorBottomLeft"],
    BOTTOMRIGHT = L["Auras_AnchorBottomRight"],
    LEFT = L["Auras_AnchorLeft"],
    RIGHT = L["Auras_AnchorRight"],
    LEFTTOP = L["Auras_AnchorLeftTop"],
    LEFTBOTTOM = L["Auras_AnchorLeftBottom"],
    RIGHTTOP = L["Auras_AnchorRightTop"],
    RIGHTBOTTOM = L["Auras_AnchorRightBottom"],
    SIDE = L["Auras_AnchorSideInner"],
    SIDEFAR = L["Auras_AnchorSideOuter"],
}
-- The side anchors exist only for boss and arena frames (Rows.anchorNames).
local COLUMN_ANCHORS = { SIDE = true, SIDEFAR = true }

local LAYOUT_NAMES = { L["Layout_DPSTank"], L["Layout_Healing"] }

-- rowKey -> its tab's name, for the "Reset this row" confirm (AS-D27 a).
local ROW_UNIT_NAMES = {}
for _, tab in ipairs(UNIT_TABS) do
    for _, rowKey in ipairs(tab.rows) do ROW_UNIT_NAMES[rowKey] = tab.name end
end

---------------------------------------------------------------------------
-- Public: RealUI_Config pulls this into the RealUI options tree when it
-- loads. Pulling avoids racing RealUI_Config's InitializeOptions, which only
-- registers the "RealUI" table on the first config open.
---------------------------------------------------------------------------
function AurasAddon:GetConfigOptions()
    return BuildAurasOptions()
end

---------------------------------------------------------------------------
-- BuildAurasOptions — top-level "Auras" group
---------------------------------------------------------------------------
function BuildAurasOptions()
    -- Guard: if RealUI_Auras is not enabled, show a message
    if not AurasAddon:IsEnabled() then
        return {
            name = L["Pages_Auras"],
            type = "group",
            order = 6,
            args = {
                notLoaded = {
                    name = L["Auras_NotEnabled"],
                    type = "description",
                    fontSize = "medium",
                    order = 1,
                },
            },
        }
    end

    local args = {}
    for index, tab in ipairs(UNIT_TABS) do
        args[tab.key] = BuildUnitOptions(tab, index)
    end
    args.allRows = BuildAllRowsOptions(0)
    args.cooldownMgr = BuildCooldownMgrOptions(#UNIT_TABS + 1)
    args.scopeNote = {
        name = L["Scope_SavedFor"]:format(L["Scope_Auras"]),
        type = "description",
        fontSize = "medium",
        order = 0,
    }

    return {
        name = L["Pages_Auras"],
        type = "group",
        childGroups = "tab",
        order = 6,
        args = args,
    }
end

---------------------------------------------------------------------------
-- Helpers for the row controls
---------------------------------------------------------------------------
local function Values(source)
    local out = {}
    for key, def in next, source do out[key] = def.name end
    return out
end

local function Sorting(source)
    local keys = {}
    for key in next, source do keys[#keys + 1] = key end
    table.sort(keys, function(a, b) return source[a].order < source[b].order end)
    return keys
end

-- The settings of a row in the current layout. Resolved on every call: the
-- layout can change while the options are open.
local function Settings(rowKey)
    return AurasAddon.Rows.GetSettings(rowKey) or {}
end

local function Getter(rowKey, key)
    return function()
        return Settings(rowKey)[key]
    end
end

local function Setter(rowKey, key)
    return function(_, value)
        local settings = AurasAddon.Rows.GetSettings(rowKey)
        if not settings then return end
        settings[key] = value
        if not AurasAddon:RequestRefresh(rowKey) then
            _G.print(L["Auras_AfterCombat"])
        end
        NotifyChange()
    end
end

-- A spell's name for the hide list, or nil when the client knows no such
-- spell. C_Spell.GetSpellName exists on retail and Forever; without it every
-- number is taken as it is.
local function SpellName(spellID)
    local api = _G.C_Spell
    if not (api and api.GetSpellName) then return L["Auras_HideSpellID"]:format(spellID) end
    local ok, name = _G.pcall(api.GetSpellName, spellID)
    if ok and _G.type(name) == "string" and name ~= "" then return name end
end

-- Write the row's hide list and ask for the refresh: the one writer, as
-- Setter (task 6.2).
local function SetHidden(rowKey, spellID, hidden)
    local settings = AurasAddon.Rows.GetSettings(rowKey)
    if not settings then return end
    settings.hideSpells = settings.hideSpells or {}
    settings.hideSpells[spellID] = hidden or nil
    if not AurasAddon:RequestRefresh(rowKey) then
        _G.print(L["Auras_AfterCombat"])
    end
    NotifyChange()
end

-- The row's hidden spells as select values: ID -> "Name (ID)".
local function HiddenValues(rowKey)
    local out = {}
    local list = AurasAddon.Filters.HiddenSpellIDs(Settings(rowKey))
    for spellID in next, list or {} do
        out[spellID] = ("%s (%d)"):format(SpellName(spellID) or L["Auras_HideSpellUnknown"], spellID)
    end
    return out
end

-- Why the controls next to it are greyed out: text, as none of them has a
-- tooltip then. `reason` returns the line, or nil while nothing is locked.
local function LockNote(order, reason)
    return {
        name = function() return reason() or "" end,
        type = "description",
        fontSize = "medium",
        order = order,
        hidden = function() return reason() == nil end,
        arg = "lock",
    }
end

local function InactiveReason()
    if not AurasAddon:IsActive() then
        return L["Auras_NoRows"]
    end
end

-- Why a row's controls are greyed out, or nil.
local function RowBlocked(rowKey)
    local inactive = InactiveReason()
    if inactive then return inactive end
    if AurasAddon.rowDefs[rowKey].host == "player" and AurasAddon.Placement.Get() ~= "hud" then
        return L["Auras_RowsNotDrawn"]
    end
end

---------------------------------------------------------------------------
-- BuildAllRowsOptions — the settings that are not one unit's: for every
-- character and both layouts
---------------------------------------------------------------------------
function BuildAllRowsOptions(order)
    return {
        name = L["Auras_AllRows"],
        type = "group",
        order = order,
        args = {
            locked = LockNote(0.5, InactiveReason),
            -- Task 5.5: the placement switch (Placement.lua). Applies at once out
            -- of combat, without a reload; in combat Placement.Set refuses with a
            -- line in chat.
            placement = {
                name = L["Auras_Placement"],
                desc = L["Auras_PlacementDesc"],
                type = "select",
                values = {
                    hud = L["Auras_PlacementHuD"],
                    corner = L["Auras_PlacementCorner"],
                },
                sorting = { "hud", "corner" },
                width = "double",
                order = 1,
                disabled = function() return not AurasAddon:IsActive() end,
                get = function() return AurasAddon.Placement.Get() end,
                set = function(_, value)
                    AurasAddon.Placement.Set(value)
                    NotifyChange()
                end,
            },
            -- Task 6.1 (AS-D12 a): moved from the HuD's unit frame options.
            privateAuras = {
                name = L["Auras_Private"],
                desc = L["Auras_PrivateDesc"],
                type = "toggle",
                width = "full",
                order = 2,
                disabled = function() return not AurasAddon:IsActive() end,
                get = function() return AurasAddon.Private.IsEnabled() end,
                set = function(_, value)
                    AurasAddon.db.profile.privateAuras = value and true or false
                    if not AurasAddon:RequestRefresh() then
                        _G.print(L["Auras_AfterCombat"])
                    end
                    NotifyChange()
                end,
            },
            -- B360 (owner 2026-12-20): both placements, the corners the default.
            -- Every row is rebuilt with it (Rows.lua Signature); the totem timers
            -- move at once (AuraStyle.lua SetAuraTextPlacement).
            textPlacement = {
                name = L["Auras_TextPlacement"],
                desc = L["Auras_TextPlacementDesc"],
                type = "select",
                values = {
                    corners = L["Auras_TextCorners"],
                    classic = L["Auras_TextClassic"],
                },
                sorting = { "corners", "classic" },
                width = "double",
                order = 3,
                disabled = function() return not AurasAddon:IsActive() end,
                get = function()
                    return AurasAddon.db.profile.textPlacement == "classic" and "classic" or "corners"
                end,
                set = function(_, value)
                    AurasAddon.db.profile.textPlacement = (value == "classic") and "classic" or "corners"
                    if _G.RealUI and _G.RealUI.SetAuraTextPlacement then
                        _G.RealUI.SetAuraTextPlacement(AurasAddon.db.profile.textPlacement)
                    end
                    if not AurasAddon:RequestRefresh() then
                        _G.print(L["Auras_AfterCombat"])
                    end
                    NotifyChange()
                end,
            },
        },
    }
end

---------------------------------------------------------------------------
-- BuildUnitOptions — one tab: a line on the layout, then the unit's rows
---------------------------------------------------------------------------
function BuildUnitOptions(tab, order)
    local args = {
        layoutNote = {
            name = function()
                local layoutId = AurasAddon.Rows.GetLayout()
                return L["Auras_LayoutNote"]
                    :format(LAYOUT_NAMES[layoutId] or "current")
            end,
            type = "description",
            order = 1,
        },
    }
    args.placementNote = LockNote(2, function() return RowBlocked(tab.rows[1]) end)
    if tab.key == "player" or tab.key == "target" then
        -- B307 (AS-D31 a): how the two rows stand above the frame, one choice
        -- for both (Rows.SetArrangement). The words are Core.lua's
        -- arrangementText, shared with the setup wizard. "Custom" is listed
        -- only while the rows were set some other way on their own controls.
        local LABELS = { custom = L["Auras_ArrangementCustom"] }
        for name, text in next, AurasAddon.arrangementText do LABELS[name] = text.label end
        local function Current()
            return AurasAddon.Rows.GetArrangement(tab.key)
        end
        args.arrangement = {
            name = L["Auras_Arrangement"],
            desc = L["Auras_ArrangementDesc"],
            type = "select",
            values = function()
                local out = {}
                for _, name in ipairs(AurasAddon.Rows.arrangementNames) do out[name] = LABELS[name] end
                if Current() == "custom" then out.custom = LABELS.custom end
                return out
            end,
            sorting = function()
                local out = {}
                for _, name in ipairs(AurasAddon.Rows.arrangementNames) do out[#out + 1] = name end
                if Current() == "custom" then out[#out + 1] = "custom" end
                return out
            end,
            width = "double",
            order = 5,
            -- The wizard's rule (CanArrangeRows), and the rows' own block.
            disabled = function()
                return not AurasAddon:CanArrangeRows(tab.key) or RowBlocked(tab.rows[1]) ~= nil
            end,
            get = Current,
            set = function(_, value)
                if value == "custom" then return end
                if not AurasAddon.Rows.SetArrangement(tab.key, value) then return end
                if not AurasAddon:RequestRefresh() then
                    _G.print(L["Auras_AfterCombat"])
                end
                NotifyChange()
            end,
        }
    end
    for index, rowKey in ipairs(tab.rows) do
        args[rowKey] = BuildRowOptions(rowKey, 10 * index)
    end

    return {
        name = tab.name,
        type = "group",
        order = order,
        args = args,
    }
end

---------------------------------------------------------------------------
-- BuildRowOptions — the controls of one row, as an inline group
---------------------------------------------------------------------------
function BuildRowOptions(rowKey, order)
    local def = AurasAddon.rowDefs[rowKey]
    local Filters = AurasAddon.Filters
    local isDebuff = def.kind == "debuff"
    local isColumn = def.host == "boss" or def.host == "arena"

    local function Blocked()
        return RowBlocked(rowKey) ~= nil
    end
    local function Off()
        return Blocked() or not Settings(rowKey).enabled
    end

    local anchorValues, anchorSorting = {}, {}
    for _, name in ipairs(AurasAddon.Rows.anchorNames) do
        if not COLUMN_ANCHORS[name] or isColumn then
            anchorValues[name] = ANCHOR_LABELS[name]
            anchorSorting[#anchorSorting + 1] = name
        end
    end

    local options = {
        name = isDebuff and L["Auras_Debuffs"] or L["Auras_Buffs"],
        type = "group",
        inline = true,
        order = order,
        args = {
            enabled = {
                name = _G.ENABLE,
                desc = isColumn and L["Auras_EnableColumnDesc"] or L["Auras_EnableDesc"],
                type = "toggle",
                order = 1,
                disabled = Blocked,
                get = Getter(rowKey, "enabled"),
                set = Setter(rowKey, "enabled"),
            },
            locked = LockNote(1.5, function()
                if not Blocked() and Off() then return L["General_LockedBy"]:format(_G.ENABLE) end
            end),
            count = {
                name = L["Auras_Count"],
                desc = L["Auras_CountDesc"],
                type = "range",
                min = 0, max = 40, step = 1,
                order = 2,
                disabled = Off,
                get = Getter(rowKey, "count"),
                set = Setter(rowKey, "count"),
            },
            size = {
                name = L["Auras_IconSize"],
                desc = L["Auras_IconSizeDesc"],
                type = "range",
                min = 10, max = 60, step = 1,
                order = 3,
                disabled = Off,
                get = Getter(rowKey, "size"),
                set = Setter(rowKey, "size"),
            },
            spacing = {
                name = L["UnitFrames_Spacing"],
                desc = L["Auras_SpacingDesc"],
                type = "range",
                min = 0, max = 10, step = 1,
                order = 4,
                disabled = Off,
                get = Getter(rowKey, "spacing"),
                set = Setter(rowKey, "spacing"),
            },
            anchor = {
                name = L["General_Anchor"],
                desc = isColumn and L["Auras_AnchorColumnDesc"]
                    or L["Auras_AnchorDesc"],
                type = "select",
                values = anchorValues,
                sorting = anchorSorting,
                order = 10,
                disabled = Off,
                get = Getter(rowKey, "anchor"),
                set = Setter(rowKey, "anchor"),
            },
            gap = {
                name = L["Auras_Distance"],
                desc = function()
                    -- A row that can hang on another row of its frame (`after` as the rows
                    -- follow it, Rows.GetEffectiveAfter: not a row of another frame, and not
                    -- the losing row of a mutual pair; Rows.lua's AfterContainer then needs
                    -- both on and the same anchor as resolved).
                    local settings = Settings(rowKey)
                    local afterKey = AurasAddon.Rows.GetEffectiveAfter(rowKey)
                    local afterDef = afterKey and AurasAddon.rowDefs[afterKey]
                    if not afterDef then return L["Auras_DistanceDesc"] end
                    local text
                    if afterDef.kind == "debuff" then
                        text = isColumn and L["Auras_DistanceDebuffsSideDesc"] or L["Auras_DistanceDebuffsDesc"]
                    else
                        text = isColumn and L["Auras_DistanceBuffsSideDesc"] or L["Auras_DistanceBuffsDesc"]
                    end
                    return text:format(_G.tostring(settings.afterGap))
                end,
                type = "range",
                min = 0, max = 100, step = 1,
                order = 11,
                disabled = Off,
                get = Getter(rowKey, "gap"),
                set = Setter(rowKey, "gap"),
            },
            shift = {
                name = L["Auras_Offset"],
                desc = L["Auras_OffsetDesc"],
                type = "range",
                min = -200, max = 200, step = 1,
                order = 12,
                disabled = Off,
                get = Getter(rowKey, "shift"),
                set = Setter(rowKey, "shift"),
            },
            growthX = {
                name = L["Auras_GrowthX"],
                desc = L["Auras_GrowthXDesc"],
                type = "select",
                values = { LEFT = L["General_Left"], RIGHT = L["General_Right"] },
                order = 13,
                disabled = function() return Off() or COLUMN_ANCHORS[Settings(rowKey).anchor] ~= nil end,
                get = Getter(rowKey, "growthX"),
                set = Setter(rowKey, "growthX"),
            },
            growthXLocked = LockNote(14.5, function()
                if not Off() and COLUMN_ANCHORS[Settings(rowKey).anchor] then
                    return L["Auras_GrowthXLocked"]
                end
            end),
            growthY = {
                name = L["Auras_GrowthY"],
                desc = L["Auras_GrowthYDesc"],
                type = "select",
                values = { UP = L["General_Up"], DOWN = L["General_Down"] },
                order = 14,
                disabled = Off,
                get = Getter(rowKey, "growthY"),
                set = Setter(rowKey, "growthY"),
            },
            maxWidth = {
                name = L["Auras_WrapWidth"],
                desc = L["Auras_WrapWidthDesc"],
                type = "range",
                min = 0, max = 600, step = 1,
                order = 15,
                disabled = Off,
                get = Getter(rowKey, "maxWidth"),
                set = Setter(rowKey, "maxWidth"),
            },
            filterPreset = {
                name = L["Auras_Filter"],
                desc = (isDebuff and L["Auras_FilterDebuffsDesc"] or L["Auras_FilterBuffsDesc"])
                    .. " " .. L["Auras_FilterDesc"],
                type = "select",
                values = function() return Values(Filters.presets) end,
                sorting = function() return Sorting(Filters.presets) end,
                order = 20,
                disabled = Off,
                get = Getter(rowKey, "filterPreset"),
                set = Setter(rowKey, "filterPreset"),
            },
            sort = {
                name = L["Auras_Sort"],
                desc = L["Auras_SortDesc"],
                type = "select",
                values = function() return Values(Filters.sortMethods) end,
                sorting = function() return Sorting(Filters.sortMethods) end,
                order = 21,
                disabled = Off,
                get = Getter(rowKey, "sort"),
                set = Setter(rowKey, "sort"),
            },
            sortReverse = {
                name = L["Auras_SortReverse"],
                desc = L["Auras_SortReverseDesc"],
                type = "toggle",
                order = 22,
                disabled = Off,
                get = Getter(rowKey, "sortReverse"),
                set = Setter(rowKey, "sortReverse"),
            },
            maxDuration = {
                name = L["Auras_MaxDuration"],
                desc = L["Auras_MaxDurationDesc"],
                type = "range",
                min = 0, max = 3600, step = 5, bigStep = 30,
                order = 23,
                disabled = Off,
                get = Getter(rowKey, "maxDuration"),
                set = Setter(rowKey, "maxDuration"),
            },
            greyOthers = {
                name = L["Auras_GreyOthers"],
                desc = L["Auras_GreyOthersDesc"],
                type = "toggle",
                width = "double",
                order = 24,
                disabled = function()
                    if Off() then return true end
                    local preset = Filters.presets[Settings(rowKey).filterPreset or "all"]
                    return preset and preset.owner ~= nil
                end,
                get = Getter(rowKey, "greyOthers"),
                set = Setter(rowKey, "greyOthers"),
            },
            greyOthersLocked = LockNote(24.5, function()
                local preset = Filters.presets[Settings(rowKey).filterPreset or "all"]
                if not Off() and preset and preset.owner ~= nil then
                    return L["Auras_GreyOthersLocked"]
                end
            end),
            resetLocked = LockNote(41, function()
                if not Blocked() and AurasAddon.Rows.IsDefault(rowKey) ~= false then
                    return L["Auras_ResetLocked"]
                end
            end),
            -- AS-D27 a: this row's controls back to their defaults, this
            -- layout only. Not the page-level settings above the boxes.
            reset = {
                name = L["Auras_Reset"],
                desc = function()
                    if AurasAddon.Rows.IsDefault(rowKey) then
                        return L["Auras_ResetNothing"]
                    end
                    return L["Auras_ResetDesc"]:format(LAYOUT_NAMES[AurasAddon.Rows.GetLayout()] or "current")
                end,
                type = "execute",
                order = 40,
                disabled = function()
                    return Blocked() or AurasAddon.Rows.IsDefault(rowKey) ~= false
                end,
                confirm = function()
                    return L["Auras_ResetConfirm"]:format(
                        ROW_UNIT_NAMES[rowKey] or "", isDebuff and L["Auras_Debuffs"] or L["Auras_Buffs"],
                        LAYOUT_NAMES[AurasAddon.Rows.GetLayout()] or "current")
                end,
                func = function()
                    if not AurasAddon.Rows.ResetRow(rowKey) then return end
                    if not AurasAddon:RequestRefresh(rowKey) then
                        _G.print(L["Auras_AfterCombat"])
                    end
                    NotifyChange()
                end,
            },
        },
    }
    if rowKey ~= "bossBuffs" then
        -- Task 6.2 (AS-D16 a): one "Hide these spells" list per row. None on the
        -- boss buff row: the engine never matches a buff on an enemy creature or
        -- boss by spell ID, so a list there does nothing (its review finding 4).
        options.args.hideAdd = {
            name = L["Auras_Hide"],
            desc = (isDebuff and L["Auras_HideDebuffDesc"] or L["Auras_HideBuffDesc"]) .. " " .. L["Auras_HideDesc"],
            type = "input",
            order = 30,
            disabled = Off,
            get = function() return "" end,
            set = function(_, text)
                local spellID, reason = AurasAddon.Filters.ParseSpellID(text)
                if spellID and not SpellName(spellID) then
                    spellID, reason = nil, L["Auras_HideNoSpell"]:format(spellID)
                end
                if not spellID then
                    _G.print("|cff30d0ffRealUI Auras|r: " .. reason .. ".")
                    return
                end
                SetHidden(rowKey, spellID, true)
            end,
        }
        options.args.hideRemove = {
            name = L["Auras_HideUndo"],
            desc = L["Auras_HideUndoDesc"],
            type = "select",
            order = 31,
            values = function() return HiddenValues(rowKey) end,
            disabled = function() return Off() or next(HiddenValues(rowKey)) == nil end,
            get = function() return nil end,
            set = function(_, spellID) SetHidden(rowKey, spellID, false) end,
        }
        options.args.hideList = {
            name = function()
                local values = HiddenValues(rowKey)
                local names = {}
                for _, label in next, values do names[#names + 1] = label end
                table.sort(names)
                if #names == 0 then return L["Auras_HideListEmpty"] end
                return L["Auras_HideList"]:format(table.concat(names, ", "))
            end,
            type = "description",
            width = "full",
            order = 32,
        }
    end
    return options
end

---------------------------------------------------------------------------
-- BuildCooldownMgrOptions — the Cooldown Manager tab
---------------------------------------------------------------------------
function BuildCooldownMgrOptions(order)
    local function GetCDV(key)
        return function()
            local cdv = AurasAddon.db.profile.cooldownViewer
            return cdv and cdv[key]
        end
    end
    local function SetCDV(key)
        return function(_, value)
            local db = AurasAddon.db.profile
            db.cooldownViewer[key] = value
            AurasAddon.CooldownViewer.ApplyBuffIconCountdown(db.cooldownViewer.buffIconCountdown)
            NotifyChange()
        end
    end

    return {
        name = L["Auras_CooldownManager"],
        type = "group",
        order = order,
        args = {
            hideTrackedLocked = LockNote(2.5, InactiveReason),
            applyPresetsLocked = LockNote(4, function()
                if not _G.C_CooldownViewer.IsCooldownViewerAvailable() then
                    return L["Auras_CooldownManagerMissing"]
                end
            end),
            buffIconCountdown = {
                name = L["Auras_BuffCountdown"],
                desc = L["Auras_BuffCountdownDesc"],
                type = "toggle",
                order = 1,
                width = "full",
                get = GetCDV("buffIconCountdown"),
                set = SetCDV("buffIconCountdown"),
            },
            -- Task 7.2 (AS-D7 a): the buff row skips what the Cooldown Manager shows.
            hideTracked = {
                name = L["Auras_HideTracked"],
                desc = L["Auras_HideTrackedDesc"],
                type = "toggle",
                width = "full",
                order = 2,
                disabled = function() return not AurasAddon:IsActive() end,
                get = function() return AurasAddon.db.profile.hideTracked ~= false end,
                set = function(_, value)
                    AurasAddon.db.profile.hideTracked = value and true or false
                    if not AurasAddon:RequestRefresh("playerBuffs") then
                        _G.print(L["Auras_AfterCombat"])
                    end
                    NotifyChange()
                end,
            },
            -- SP-D12: what the first-login offer does, asked for by hand.
            applyPresets = {
                name = L["Auras_Presets"],
                desc = L["Auras_PresetsDesc"],
                type = "execute",
                width = "double",
                order = 3,
                disabled = function() return not _G.C_CooldownViewer.IsCooldownViewerAvailable() end,
                func = function()
                    local added, err = AurasAddon:ApplyCooldownPresets()
                    if added > 0 then
                        if _G.RealUI and _G.RealUI.FlagReloadPending then _G.RealUI:FlagReloadPending() end
                        _G.print(L["Auras_PresetsAdded"]
                            :format(added))
                    elseif not err then
                        _G.print(L["Auras_PresetsNothing"])
                    end
                end,
            },
        },
    }
end
