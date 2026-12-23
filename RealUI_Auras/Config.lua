-- Config.lua: AceConfig options table for RealUI_Auras
-- Exposes an "Auras" group that RealUI_Config pulls into the shared
-- RealUI options tree while it builds.
--
-- The "All rows" tab, one tab per unit with its two aura rows, and the Cooldown Manager tab
-- (spec aura-setup-review, task 4.5). A row setter writes the row's settings
-- for the current layout and asks RealUI_Auras to refresh the row: at once
-- out of combat, else when combat ends.

local AurasAddon = LibStub("AceAddon-3.0"):GetAddon("RealUI_Auras")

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
    { key = "player", name = "Player", rows = { "playerDebuffs", "playerBuffs" } },
    { key = "target", name = "Target", rows = { "targetDebuffs", "targetBuffs" } },
    { key = "focus", name = "Focus", rows = { "focusDebuffs", "focusBuffs" } },
    { key = "targettarget", name = "Target of target", rows = { "totDebuffs", "totBuffs" } },
    { key = "boss", name = "Boss", rows = { "bossDebuffs", "bossBuffs" } },
    { key = "arena", name = "Arena", rows = { "arenaDebuffs", "arenaBuffs" } },
}

-- Anchor names (Rows.anchorNames) as the dropdown shows them.
local ANCHOR_LABELS = {
    TOPLEFT = "Above, from the left",
    TOPRIGHT = "Above, from the right",
    BOTTOMLEFT = "Below, from the left",
    BOTTOMRIGHT = "Below, from the right",
    LEFT = "Left, at the middle",
    RIGHT = "Right, at the middle",
    LEFTTOP = "Left, at the top",
    LEFTBOTTOM = "Left, at the bottom",
    RIGHTTOP = "Right, at the top",
    RIGHTBOTTOM = "Right, at the bottom",
    SIDE = "Beside the frame, inner side",
    SIDEFAR = "Beside the frame, outer side",
}
-- The side anchors exist only for boss and arena frames (Rows.anchorNames).
local COLUMN_ANCHORS = { SIDE = true, SIDEFAR = true }

local LAYOUT_NAMES = { "DPS/Tank", "Healing" }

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
            name = "Auras",
            type = "group",
            order = 6,
            args = {
                notLoaded = {
                    name = "RealUI_Auras is not enabled. Enable it in the addon list and reload.",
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
        name = "|cffffcc00Saved for:|r all characters on this account. The rows on each unit's tab are saved"
            .. " apart for the DPS/Tank and the Healing layout.",
        type = "description",
        fontSize = "medium",
        order = 0,
    }

    return {
        name = "Auras",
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
            _G.print("|cff30d0ffRealUI Auras|r: the change applies when combat ends.")
        end
        NotifyChange()
    end
end

-- A spell's name for the hide list, or nil when the client knows no such
-- spell. C_Spell.GetSpellName exists on retail and Forever; without it every
-- number is taken as it is.
local function SpellName(spellID)
    local api = _G.C_Spell
    if not (api and api.GetSpellName) then return ("Spell %d"):format(spellID) end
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
        _G.print("|cff30d0ffRealUI Auras|r: the change applies when combat ends.")
    end
    NotifyChange()
end

-- The row's hidden spells as select values: ID -> "Name (ID)".
local function HiddenValues(rowKey)
    local out = {}
    local list = AurasAddon.Filters.HiddenSpellIDs(Settings(rowKey))
    for spellID in next, list or {} do
        out[spellID] = ("%s (%d)"):format(SpellName(spellID) or "unknown spell", spellID)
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
        return "Greyed out because RealUI draws no aura rows: the HuD unit frames are off (Unit Frames page)."
    end
end

-- Why a row's controls are greyed out, or nil.
local function RowBlocked(rowKey)
    local inactive = InactiveReason()
    if inactive then return inactive end
    if AurasAddon.rowDefs[rowKey].host == "player" and AurasAddon.Placement.Get() ~= "hud" then
        return "Blizzard's buff and debuff frames at the top right show your auras now."
            .. " These rows are drawn only when \"Your buffs and debuffs\" (All rows tab) is set to"
            .. " \"Above the player frame\"."
    end
end

---------------------------------------------------------------------------
-- BuildAllRowsOptions — the settings that are not one unit's: for every
-- character and both layouts
---------------------------------------------------------------------------
function BuildAllRowsOptions(order)
    return {
        name = "All rows",
        type = "group",
        order = order,
        args = {
            locked = LockNote(0.5, InactiveReason),
            -- Task 5.5: the placement switch (Placement.lua). Applies at once out
            -- of combat, without a reload; in combat Placement.Set refuses with a
            -- line in chat.
            placement = {
                name = "Your buffs and debuffs",
                desc = "Above the player frame: RealUI draws your debuffs and buffs above the player"
                    .. " frame, and Blizzard's frame for each kind at the top right is made invisible"
                    .. " while its row on the Player tab is on (its icons still show a tooltip and take a"
                    .. " right-click there). Blizzard's frames: they show your auras at the top right"
                    .. " and the two rows of the Player tab are not drawn. Applies to all characters, at once;"
                    .. " in combat, when combat ends.",
                type = "select",
                values = {
                    hud = "Above the player frame",
                    corner = "Blizzard's frames at the top right",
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
                name = "Private auras",
                desc = "Show the auras Blizzard keeps private (boss mechanics) in a row of six"
                    .. " below the player frame. Blizzard draws them; RealUI only places them."
                    .. " In both placements. Applies to all characters, at once; in combat, when"
                    .. " combat ends.",
                type = "toggle",
                width = "full",
                order = 2,
                disabled = function() return not AurasAddon:IsActive() end,
                get = function() return AurasAddon.Private.IsEnabled() end,
                set = function(_, value)
                    AurasAddon.db.profile.privateAuras = value and true or false
                    if not AurasAddon:RequestRefresh() then
                        _G.print("|cff30d0ffRealUI Auras|r: the change applies when combat ends.")
                    end
                    NotifyChange()
                end,
            },
            -- B360 (owner 2026-12-20): both placements, the corners the default.
            -- Every row is rebuilt with it (Rows.lua Signature); the totem timers
            -- move at once (AuraStyle.lua SetAuraTextPlacement).
            textPlacement = {
                name = "Stack count and timer",
                desc = "Where the numbers sit on the icons of every aura row, on every unit tab and"
                    .. " both layouts, and on the totem timers. In the corners: the stack count at the"
                    .. " top left and the timer at the bottom right, both flush to the corner, so more"
                    .. " of the icon shows. Top right and bottom center: the stack count at the top"
                    .. " right and the timer at the bottom middle, as in earlier versions. Applies to"
                    .. " all characters, at once; the aura rows in combat when combat ends.",
                type = "select",
                values = {
                    corners = "In the corners (stacks top left, timer bottom right)",
                    classic = "Top right and bottom center",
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
                        _G.print("|cff30d0ffRealUI Auras|r: the change applies when combat ends.")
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
                return ("Settings for the %s layout. The other layout keeps its own.")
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
        local LABELS = { custom = "Custom (set on the rows below)" }
        for name, text in next, AurasAddon.arrangementText do LABELS[name] = text.label end
        local function Current()
            return AurasAddon.Rows.GetArrangement(tab.key)
        end
        args.arrangement = {
            name = "Row arrangement",
            desc = "How the debuff and the buff row stand above the frame. Above each other, the"
                .. " row further up moves up a line with every line the lower row fills. Side by"
                .. " side, both start on the frame's top and each wraps at the frame's full width,"
                .. " so with more than 7 icons between them (8 on Healing) they lie over each other."
                .. " This layout only. Choosing one sets Anchor, Horizontal growth and Vertical growth"
                .. " on both rows below; changing those there changes it too.",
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
                    _G.print("|cff30d0ffRealUI Auras|r: the change applies when combat ends.")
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
        name = isDebuff and "Debuffs" or "Buffs",
        type = "group",
        inline = true,
        order = order,
        args = {
            enabled = {
                name = "Enable",
                desc = isColumn and "Show this row, one on each of the five frames." or "Show this row.",
                type = "toggle",
                order = 1,
                disabled = Blocked,
                get = Getter(rowKey, "enabled"),
                set = Setter(rowKey, "enabled"),
            },
            locked = LockNote(1.5, function()
                if not Blocked() and Off() then return "Greyed out while \"Enable\" is off." end
            end),
            count = {
                name = "Number of icons",
                desc = "0 shows none, as the HuD's slider did; Enable switches the row off.",
                type = "range",
                min = 0, max = 40, step = 1,
                order = 2,
                disabled = Off,
                get = Getter(rowKey, "count"),
                set = Setter(rowKey, "count"),
            },
            size = {
                name = "Icon size",
                desc = "Changing the size rebuilds the row. No reload is needed.",
                type = "range",
                min = 10, max = 60, step = 1,
                order = 3,
                disabled = Off,
                get = Getter(rowKey, "size"),
                set = Setter(rowKey, "size"),
            },
            spacing = {
                name = "Spacing",
                desc = "The gap between two icons' borders.",
                type = "range",
                min = 0, max = 10, step = 1,
                order = 4,
                disabled = Off,
                get = Getter(rowKey, "spacing"),
                set = Setter(rowKey, "spacing"),
            },
            anchor = {
                name = "Anchor",
                desc = isColumn and ("Where the row hangs on the frame. Inner side: towards the target"
                    .. " frame when the frames stand next to it, towards the middle of the screen at the"
                    .. " screen edge. Outer side: the other side, next to the target only; at the screen"
                    .. " edge the row goes on the inner side, beside the other row.")
                    or "Where the row hangs on the frame.",
                type = "select",
                values = anchorValues,
                sorting = anchorSorting,
                order = 10,
                disabled = Off,
                get = Getter(rowKey, "anchor"),
                set = Setter(rowKey, "anchor"),
            },
            gap = {
                name = "Distance from the frame",
                desc = function()
                    -- A row that can hang on another row of its frame (`after` as the rows
                    -- follow it, Rows.GetEffectiveAfter: not a row of another frame, and not
                    -- the losing row of a mutual pair; Rows.lua's AfterContainer then needs
                    -- both on and the same anchor as resolved).
                    local settings = Settings(rowKey)
                    local afterKey = AurasAddon.Rows.GetEffectiveAfter(rowKey)
                    local afterDef = afterKey and AurasAddon.rowDefs[afterKey]
                    if not afterDef then return "From the edge of the frame." end
                    local other = afterDef.kind == "debuff" and "debuff" or "buff"
                    local same = isColumn
                        and ("on the same side of the frame (at the screen edge both \"Beside the frame\""
                            .. " anchors are on the inner side)")
                        or "on the same anchor"
                    return ("From the frame. While the %s row is on and %s, this row hangs on that row"
                        .. " instead, %s from it."):format(other, same, _G.tostring(settings.afterGap))
                end,
                type = "range",
                min = 0, max = 100, step = 1,
                order = 11,
                disabled = Off,
                get = Getter(rowKey, "gap"),
                set = Setter(rowKey, "gap"),
            },
            shift = {
                name = "Offset along the edge",
                desc = "To the right above and below the frame, upwards beside it.",
                type = "range",
                min = -200, max = 200, step = 1,
                order = 12,
                disabled = Off,
                get = Getter(rowKey, "shift"),
                set = Setter(rowKey, "shift"),
            },
            growthX = {
                name = "Horizontal growth",
                desc = "\"Beside the frame\" always grows away from the frame.",
                type = "select",
                values = { LEFT = "Left", RIGHT = "Right" },
                order = 13,
                disabled = function() return Off() or COLUMN_ANCHORS[Settings(rowKey).anchor] ~= nil end,
                get = Getter(rowKey, "growthX"),
                set = Setter(rowKey, "growthX"),
            },
            growthXLocked = LockNote(14.5, function()
                if not Off() and COLUMN_ANCHORS[Settings(rowKey).anchor] then
                    return "Horizontal growth is greyed out: a row beside the frame always grows away from it."
                end
            end),
            growthY = {
                name = "Vertical growth",
                desc = "Where the second line of icons goes, above or below the first.",
                type = "select",
                values = { UP = "Up", DOWN = "Down" },
                order = 14,
                disabled = Off,
                get = Getter(rowKey, "growthY"),
                set = Setter(rowKey, "growthY"),
            },
            maxWidth = {
                name = "Wrap width",
                desc = "Icons start a new line past this width. 0 wraps at the frame's width.",
                type = "range",
                min = 0, max = 600, step = 1,
                order = 15,
                disabled = Off,
                get = Getter(rowKey, "maxWidth"),
                set = Setter(rowKey, "maxWidth"),
            },
            filterPreset = {
                name = "Show",
                desc = "Which " .. (isDebuff and "debuffs" or "buffs") .. " appear."
                    .. " \"Mine, important to my class\" keeps the spells Blizzard marks as worth"
                    .. " tracking for your class and drops minor procs.",
                type = "select",
                values = function() return Values(Filters.presets) end,
                sorting = function() return Sorting(Filters.presets) end,
                order = 20,
                disabled = Off,
                get = Getter(rowKey, "filterPreset"),
                set = Setter(rowKey, "filterPreset"),
            },
            sort = {
                name = "Sort by",
                desc = "Time remaining: the aura closest to running out first, auras without a timer last.\n\n"
                    .. "Mine first: your own auras before everyone else's, then the order named.",
                type = "select",
                values = function() return Values(Filters.sortMethods) end,
                sorting = function() return Sorting(Filters.sortMethods) end,
                order = 21,
                disabled = Off,
                get = Getter(rowKey, "sort"),
                set = Setter(rowKey, "sort"),
            },
            sortReverse = {
                name = "Reverse order",
                desc = "Turns the whole order round: with a Mine first sort, everyone else's auras then come first, and auras without a timer lead.",
                type = "toggle",
                order = 22,
                disabled = Off,
                get = Getter(rowKey, "sortReverse"),
                set = Setter(rowKey, "sortReverse"),
            },
            maxDuration = {
                name = "Hide longer than",
                desc = "Seconds. 0 shows everything. Any other value also hides permanent auras.",
                type = "range",
                min = 0, max = 3600, step = 5, bigStep = 30,
                order = 23,
                disabled = Off,
                get = Getter(rowKey, "maxDuration"),
                set = Setter(rowKey, "maxDuration"),
            },
            greyOthers = {
                name = "Grey out auras not cast by me",
                desc = "Yours first, then everyone else's in grey. Does nothing when \"Show\""
                    .. " already picks yours or other players'.",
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
                    return "Grey out is greyed out itself: \"Show\" already picks yours or other players' auras."
                end
            end),
            resetLocked = LockNote(41, function()
                if not Blocked() and AurasAddon.Rows.IsDefault(rowKey) ~= false then
                    return "Reset is greyed out: this row holds its defaults on this layout."
                end
            end),
            -- AS-D27 a: this row's controls back to their defaults, this
            -- layout only. Not the page-level settings above the boxes.
            reset = {
                name = "Reset this row",
                desc = function()
                    if AurasAddon.Rows.IsDefault(rowKey) then
                        return "This row already holds its defaults on this layout."
                    end
                    return "Puts every setting in this box back to its default, the hidden spells"
                        .. " included, on the " .. (LAYOUT_NAMES[AurasAddon.Rows.GetLayout()] or "current")
                        .. " layout only. The other layout and the other rows keep theirs."
                end,
                type = "execute",
                order = 40,
                disabled = function()
                    return Blocked() or AurasAddon.Rows.IsDefault(rowKey) ~= false
                end,
                confirm = function()
                    return ("Put the %s %s row back to its defaults on the %s layout?"):format(
                        ROW_UNIT_NAMES[rowKey] or "", isDebuff and "Debuffs" or "Buffs",
                        LAYOUT_NAMES[AurasAddon.Rows.GetLayout()] or "current")
                end,
                func = function()
                    if not AurasAddon.Rows.ResetRow(rowKey) then return end
                    if not AurasAddon:RequestRefresh(rowKey) then
                        _G.print("|cff30d0ffRealUI Auras|r: the change applies when combat ends.")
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
            name = "Hide a spell",
            desc = "Type a spell ID and press Enter (or paste a spell link): that "
                .. (isDebuff and "debuff" or "buff") .. " no longer shows in this row."
                .. " Other rows are not affected. Blizzard lets an addon hide a spell only"
                .. " where it may identify it: your buffs and those of friendly players,"
                .. " debuffs on enemies, and a few spells it marks as never secret"
                .. " (Exhaustion, Sated). Not a buff on an enemy creature or boss, and"
                .. " not most of your own debuffs: there the spell still shows.",
            type = "input",
            order = 30,
            disabled = Off,
            get = function() return "" end,
            set = function(_, text)
                local spellID, reason = AurasAddon.Filters.ParseSpellID(text)
                if spellID and not SpellName(spellID) then
                    spellID, reason = nil, ("there is no spell with the ID %d"):format(spellID)
                end
                if not spellID then
                    _G.print("|cff30d0ffRealUI Auras|r: " .. reason .. ".")
                    return
                end
                SetHidden(rowKey, spellID, true)
            end,
        }
        options.args.hideRemove = {
            name = "Show again",
            desc = "Pick a hidden spell to show it in this row again.",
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
                if #names == 0 then return "Hidden spells: none, so there is nothing to show again." end
                return "Hidden spells: " .. table.concat(names, ", ") .. "."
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
        name = "Cooldown Manager",
        type = "group",
        order = order,
        args = {
            hideTrackedLocked = LockNote(2.5, InactiveReason),
            applyPresetsLocked = LockNote(4, function()
                if not _G.C_CooldownViewer.IsCooldownViewerAvailable() then
                    return "The button is greyed out because Blizzard's Cooldown Manager is not available on this character."
                end
            end),
            buffIconCountdown = {
                name = "Buff Icon Countdown",
                desc = "Show countdown numbers on the buff tracker (BuffIconCooldownViewer)."
                    .. " Blizzard omits these by default.",
                type = "toggle",
                order = 1,
                width = "full",
                get = GetCDV("buffIconCountdown"),
                set = SetCDV("buffIconCountdown"),
            },
            -- Task 7.2 (AS-D7 a): the buff row skips what the Cooldown Manager shows.
            hideTracked = {
                name = "Leave out buffs the Cooldown Manager shows",
                desc = "Your buff row above the player frame skips the buffs your Cooldown Manager"
                    .. " tracks (its Tracked Buffs and Tracked Bars), so each shows in one place."
                    .. " While it applies, the row shows your own buffs first, then other players',"
                    .. " and can hold up to twice its Number of icons."
                    .. " The list follows your spec and what you choose in the Cooldown Manager's"
                    .. " settings, once that window is closed, and is updated out of combat."
                    .. " It does nothing while the Cooldown Manager is off, in corner placement"
                    .. " (Blizzard's frames show every buff), or when RealUI cannot read your"
                    .. " Cooldown Manager layout. Buffs of a viewer that is not set to Always"
                    .. " visible in Edit Mode stay in the row. Applies to all characters.",
                type = "toggle",
                width = "full",
                order = 2,
                disabled = function() return not AurasAddon:IsActive() end,
                get = function() return AurasAddon.db.profile.hideTracked ~= false end,
                set = function(_, value)
                    AurasAddon.db.profile.hideTracked = value and true or false
                    if not AurasAddon:RequestRefresh("playerBuffs") then
                        _G.print("|cff30d0ffRealUI Auras|r: the change applies when combat ends.")
                    end
                    NotifyChange()
                end,
            },
            -- SP-D12: what the first-login offer does, asked for by hand.
            applyPresets = {
                name = "Re-apply cooldown presets (all specs)",
                desc = "Adds RealUI's Cooldown Manager layout for every spec of your class where it is"
                    .. " missing, makes it that spec's active layout and turns the Cooldown Manager on."
                    .. " A layout named \"RealUI - ...\" that is still there is left as it is: delete it in"
                    .. " the Cooldown Manager first to get RealUI's version back. Needs a reload.",
                type = "execute",
                width = "double",
                order = 3,
                disabled = function() return not _G.C_CooldownViewer.IsCooldownViewerAvailable() end,
                func = function()
                    local added, err = AurasAddon:ApplyCooldownPresets()
                    if added > 0 then
                        if _G.RealUI and _G.RealUI.FlagReloadPending then _G.RealUI:FlagReloadPending() end
                        _G.print(("|cff30d0ffRealUI Auras|r: %d cooldown layouts added. They show after a reload.")
                            :format(added))
                    elseif not err then
                        _G.print("|cff30d0ffRealUI Auras|r: every spec already has its RealUI cooldown layout.")
                    end
                end,
            },
        },
    }
end
