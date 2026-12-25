local _, private = ...
local AB = private.AB
local L = private.L

--[[ AceConfig panel, lazily registered (same model as RealUI_Nameplates:
     AceConfig is provided by RealUI_Config or any Ace3 config addon). ]]--

local GROW_H = { RIGHT = "Right", LEFT = "Left" }
local GROW_V = { DOWN = "Down", UP = "Up" }
local FLYOUT = { UP = "Up", DOWN = "Down", LEFT = "Left", RIGHT = "Right" }
local POINTS = {
    BOTTOM = "Bottom", BOTTOMLEFT = "Bottom Left", BOTTOMRIGHT = "Bottom Right",
    TOP = "Top", TOPLEFT = "Top Left", TOPRIGHT = "Top Right",
    LEFT = "Left", RIGHT = "Right", CENTER = "Center",
}

local FADE_HELP = "Used while the visibility conditional above gives \"fade\". A bar whose conditional never says fade does not fade."

-- B239 phase 5 (review finding 5): the X/Y sliders of the bars and the
-- stance/pet bars reach every point a mover drop can write. Offsets are in
-- the bar's scaled space, so the widest is the screen's larger side divided
-- by the smallest bar scale (0.5, the Scale slider's min); never less than
-- the 2000 these sliders always had. Read when the options are built
-- (BuildOptions runs on every registry request), in UIParent units.
local MIN_BAR_SCALE = 0.5
local function OffsetLimit()
    local w, h = _G.UIParent:GetWidth(), _G.UIParent:GetHeight()
    local side = _G.math.max(w or 0, h or 0)
    return _G.math.max(2000, _G.math.ceil(side / MIN_BAR_SCALE))
end

-- Blizzard places both buttons again only at the next load.
local function FlagReload()
    local RealUI = _G.RealUI
    if RealUI and RealUI.FlagReloadPending then RealUI:FlagReloadPending() end
end

local function BarOptions(id)
    local limit = OffsetLimit()
    local function db()
        return AB.dbActionBars.profile.actionbars[id]
    end
    local function refresh()
        -- B239 phase 6: a change made in combat is saved now and applied when
        -- combat ends; one line per bar per combat (requirement 5.5).
        private.NoteDeferredInCombat("bar" .. id, ("Bar %d changes when combat ends."):format(id))
        private.RefreshBar(id)
    end

    -- B59: the HuD layout engine owns geometry on bars 1-5 — Integration.lua's
    -- ApplyRealUILayout rewrites rows, grow direction and position on every
    -- recompute (layout swap, spec change, HuD size change, reload). Offering
    -- those controls here meant a user could set them and silently lose the
    -- change on the next recompute. Hide them on the managed bars and say who
    -- owns them; bar 6 is not touched by the engine, so it keeps the full set.
    -- Same boundary the buttonSize/padding/scale carve-out established.
    --
    -- B239: a function of the bar placement mode. In Free the user owns bars
    -- 1-5 too, and their controls read the drawn geometry and write the bar's
    -- `free` record (seeded first), never the engine's fields.
    local function layoutOwned()
        return id <= 5 and not private.IsFree()
    end

    -- The geometry the controls show (the record the bar is drawn from) and
    -- the record they write: `free` (seeded) for bars 1-5, the bar's own
    -- record for bar 6.
    local function geometry()
        return (private.GetGeometry(id))
    end
    local function geometryTarget()
        if id <= 5 then
            return private.SeedFree(id)
        end
        return db()
    end
    -- Bar 6 leaves its automatic spot on a grow or position edit, as before
    -- (Integration.lua PlaceNagaBar); a Rows edit keeps it, also as before.
    -- Bars 1-5 have no `auto`.
    local function setGeometry(key, value, keepAuto)
        geometryTarget()[key] = value
        if id == 6 and not keepAuto then db().position.auto = false end
        refresh()
    end
    local function setPosition(key, value)
        geometryTarget().position[key] = value
        if id == 6 then db().position.auto = false end
        refresh()
    end

    -- B239 3.4: the position whose offsets a Scale edit converts, or nil when
    -- the engine owns it. Bars 1-5 in Free (seeded first: the bar is drawn
    -- from `free` from here on), bar 6 once it has left its automatic
    -- spot (the same test as Integration.lua PlaceNagaBar), and bars 7 and 8
    -- always (B369: never engine-placed). Offsets live in
    -- the bar's scaled space (Bar.lua ApplyConfig), so they are multiplied by
    -- old scale over new scale to keep the anchored corner where it is.
    local function userOwnedPosition()
        if id <= 5 then
            return private.IsFree() and private.SeedFree(id).position or nil
        end
        if id > 6 then return db().position end
        local pos = db().position
        local auto = pos.auto ~= false and (pos.auto
            or (pos.point == "CENTER" and pos.x == 210 and pos.y == -360))
        return (not auto) and pos or nil
    end

    -- "Naga" names bar 6 under Bartender numbering (page 6, shipped off for
    -- multi-button mice). Under Blizzard numbering it is Blizzard's bar 6
    -- (page 13), so it gets the plain name (B151).
    local function barName()
        if id == 6 and private.GetPageLayout() == "bartender" then
            return "Bar 6 (Razer Naga)"
        end
        return "Bar " .. id
    end

    -- B316: one tick box per button the bar shows. Per character; written at
    -- once; Flyouts.lua brings the buttons in line in ApplyConfig.
    local function flyoutOptions()
        local args = {
            note = { type = "description", name = L["Flyout_OptionsDesc"], order = 0 },
        }
        for i = 1, 12 do
            local buttonName = ("RealUI_AB_Bar%dB%d"):format(id, i)
            args["button" .. i] = {
                type = "toggle", name = _G.tostring(i), width = 0.4, order = i,
                hidden = function() return i > (db().buttons or 12) end,
                get = function() return AB.db.char.flyouts[buttonName] ~= nil end,
                set = function(_, v)
                    AB.db.char.flyouts[buttonName] = v and { type = "equipmentset" } or nil
                    refresh()
                end,
            }
        end
        return args
    end

    return {
        -- B369: bars 7 and 8 at 6.1 and 6.2, ahead of the stance (7) and pet (8) tabs.
        type = "group", name = barName, order = (id <= 6) and id or (6 + (id - 6) / 10),
        args = {
            enabled = {
                type = "toggle", name = "Enabled", order = 1,
                desc = id == 6 and "Saved for both layouts." or nil,
                get = function() return db().enabled end,
                set = function(_, v)
                    if id == 6 then
                        -- On every layout, as `/naga` and RealUI's Layout tab.
                        private.SetBarEnabledAllLayouts(id, v)
                        return
                    end
                    db().enabled = v
                    if id <= 3 and AB:IsEnabled() then
                        -- B313 follow-up: a centre bar on or off moves the
                        -- stack, the band and the bar a stance column hangs
                        -- from, so the engine pass runs (it re-applies every
                        -- bar), not only this bar's apply. Not while the
                        -- addon stands down: no band, no message then.
                        private.NoteDeferredInCombat("bar" .. id, ("Bar %d changes when combat ends."):format(id))
                        private.QueueLayoutPass()
                    else
                        refresh()
                    end
                end,
            },
            buttons = {
                type = "range", name = "Buttons", min = 1, max = 12, step = 1, order = 2,
                get = function() return db().buttons end,
                set = function(_, v) db().buttons = v; refresh() end,
            },
            layoutNote = {
                type = "description", order = 3,
                hidden = function() return not layoutOwned() end,
                name = "|cffffcc00Rows, grow direction and position|r on this bar are set by the HuD layout — they follow layout swaps, spec changes and HuD size. Button size, padding, scale and everything below are yours. To place bars 1-5 yourself, set Bar Placement to Free on RealUI's Action Bars page, Layout tab.",
            },
            rows = {
                type = "range", name = "Rows", min = 1, max = 12, step = 1, order = 3,
                hidden = layoutOwned,
                get = function() return geometry().rows end,
                set = function(_, v) setGeometry("rows", v, true) end,
            },
            buttonSize = {
                type = "range", name = "Button size", min = 16, max = 48, step = 1, order = 4,
                get = function() return db().buttonSize end,
                set = function(_, v) db().buttonSize = v; refresh() end,
            },
            padding = {
                type = "range", name = "Padding", min = -9, max = 12, step = 1, order = 5,
                desc = "Visible gap between buttons, borders included: 0 = borders touching, 2 = a true 2px gap (default).",
                get = function() return db().padding end,
                set = function(_, v) db().padding = v; refresh() end,
            },
            scale = {
                type = "range", name = "Scale", min = 0.5, max = 2, step = 0.05, order = 6,
                get = function() return db().scale end,
                set = function(_, v)
                    local old = db().scale or 1
                    local pos = userOwnedPosition()
                    if pos and v ~= old then
                        pos.x = pos.x * old / v
                        pos.y = pos.y * old / v
                    end
                    db().scale = v
                    refresh()
                end,
            },
            alpha = {
                type = "range", name = "Alpha", min = 0.1, max = 1, step = 0.05, order = 7,
                get = function() return db().alpha end,
                set = function(_, v) db().alpha = v; refresh() end,
            },
            growHorizontal = {
                type = "select", name = "Grow (horizontal)", values = GROW_H, order = 8,
                hidden = layoutOwned,
                get = function() return geometry().growHorizontal end,
                set = function(_, v) setGeometry("growHorizontal", v) end,
            },
            growVertical = {
                type = "select", name = "Grow (vertical)", values = GROW_V, order = 9,
                hidden = layoutOwned,
                get = function() return geometry().growVertical end,
                set = function(_, v) setGeometry("growVertical", v) end,
            },
            -- B239 (AF-D7): flyout direction is a user setting on user-owned
            -- bars. Bar 6 never had the control; the engine does not write
            -- its flyout, so it gets it too.
            flyoutDirection = {
                type = "select", name = "Flyout direction", values = FLYOUT, order = 9.5,
                hidden = layoutOwned,
                get = function() return geometry().flyoutDirection end,
                set = function(_, v) setGeometry("flyoutDirection", v, true) end,
            },
            flyouts = {
                type = "group", name = L["Flyout_Options"], inline = true, order = 9.7,
                args = flyoutOptions(),
            },
            position = {
                type = "group", name = "Position", inline = true, order = 10,
                hidden = layoutOwned,
                args = {
                    point = {
                        type = "select", name = "Anchor", values = POINTS, order = 1,
                        get = function() return geometry().position.point end,
                        set = function(_, v) setPosition("point", v) end,
                    },
                    x = {
                        type = "range", name = "X", min = -limit, max = limit, step = 1, order = 2,
                        get = function() return geometry().position.x end,
                        set = function(_, v) setPosition("x", v) end,
                    },
                    y = {
                        type = "range", name = "Y", min = -limit, max = limit, step = 1, order = 3,
                        get = function() return geometry().position.y end,
                        set = function(_, v) setPosition("y", v) end,
                    },
                },
            },
            -- B239: bars 1-5 in Free only. Back to the spot the HuD layout
            -- would give the bar; it stays Free. B285: bar 6 in both modes,
            -- back to its automatic spot. B369: bars 7 and 8 in both modes,
            -- back to their shipped spot above the screen centre.
            resetPosition = {
                type = "execute", name = "Reset position", order = 10.5,
                desc = function()
                    if id == 6 then
                        return "Put this bar back on its automatic spot: just above the Infobar, to the right of where the HuD layout stacks the main bars."
                    end
                    if id > 6 then
                        return "Put this bar back on its default spot, above the center of the screen."
                    end
                    return "Put this bar back where the HuD layout would place it. It stays Free."
                end,
                hidden = function() return not (id >= 6 or private.IsFree()) end,
                confirm = function()
                    if id == 6 then
                        return ("Put %s back on its automatic spot?"):format(barName())
                    end
                    if id > 6 then
                        return ("Put %s back on its default spot?"):format(barName())
                    end
                    return ("Put %s back where the HuD layout would place it?"):format(barName())
                end,
                func = function()
                    if id >= 6 then
                        private.ResetBarPosition(id)
                    else
                        private.ResetFreePositions(id)
                    end
                end,
            },
            visibility = {
                type = "input", name = "Visibility conditional", width = "full", order = 11,
                desc = "Macro conditional ending in show, hide, or fade — e.g. [petbattle]hide;[mod:ctrl]show;fade",
                get = function() return db().visibility end,
                set = function(_, v) db().visibility = v; refresh() end,
            },
            fadeoutalpha = {
                type = "range", name = "Opacity when faded", min = 0, max = 1, step = 0.05, order = 12,
                desc = FADE_HELP,
                get = function() return db().fadeoutalpha end,
                set = function(_, v) db().fadeoutalpha = v; refresh() end,
            },
            showgrid = {
                type = "toggle", name = "Show empty slots", order = 13,
                get = function() return db().showgrid end,
                set = function(_, v) db().showgrid = v; refresh() end,
            },
            hidemacrotext = {
                type = "toggle", name = "Hide macro text", order = 14,
                get = function() return db().hidemacrotext end,
                set = function(_, v) db().hidemacrotext = v; refresh() end,
            },
        },
    }
end

local function AuxBarOptions(displayName, order, getDB, key)
    local limit = OffsetLimit()
    local function refresh()
        private.NoteDeferredInCombat(displayName, displayName .. " changes when combat ends.")
        private.QueueSecure(private.BuildStancePetBars)
    end
    return {
        type = "group", name = displayName, order = order,
        args = {
            enabled = {
                type = "toggle", name = "Enabled", order = 1,
                get = function() return getDB().enabled end,
                set = function(_, v) getDB().enabled = v; refresh() end,
            },
            buttonSize = {
                type = "range", name = "Button size", min = 16, max = 48, step = 1, order = 2,
                get = function() return getDB().buttonSize end,
                set = function(_, v) getDB().buttonSize = v; refresh() end,
            },
            padding = {
                type = "range", name = "Padding", min = -9, max = 12, step = 1, order = 3,
                get = function() return getDB().padding end,
                set = function(_, v) getDB().padding = v; refresh() end,
            },
            position = {
                type = "group", name = "Position", inline = true, order = 4,
                args = {
                    point = {
                        type = "select", name = "Anchor", values = POINTS, order = 1,
                        get = function() return getDB().position.point end,
                        set = function(_, v) getDB().position.point = v; refresh() end,
                    },
                    x = {
                        type = "range", name = "X", min = -limit, max = limit, step = 1, order = 2,
                        get = function() return getDB().position.x end,
                        set = function(_, v) getDB().position.x = v; refresh() end,
                    },
                    y = {
                        type = "range", name = "Y", min = -limit, max = limit, step = 1, order = 3,
                        get = function() return getDB().position.y end,
                        set = function(_, v) getDB().position.y = v; refresh() end,
                    },
                },
            },
            -- B285: back to the shipped point, in both bar placement modes.
            resetPosition = {
                type = "execute", name = "Reset position", order = 4.5,
                desc = ("Put the %s back on its default spot."):format(displayName),
                confirm = function()
                    return ("Put the %s back on its default spot?"):format(displayName)
                end,
                func = function() private.ResetBarPosition(key) end,
            },
            visibility = {
                type = "input", name = "Visibility conditional", width = "full", order = 5,
                desc = "Macro conditional ending in show, hide, or fade.",
                get = function() return getDB().visibility end,
                set = function(_, v) getDB().visibility = v; refresh() end,
            },
            fadeoutalpha = {
                type = "range", name = "Opacity when faded", min = 0, max = 1, step = 0.05, order = 6,
                desc = FADE_HELP,
                get = function() return getDB().fadeoutalpha end,
                set = function(_, v) getDB().fadeoutalpha = v; refresh() end,
            },
        },
    }
end

-- B313: the stance bar's dock, a choice the pet bar does not have. The words
-- are the setup wizard's (Core/FramesStage.lua, STANCE_OPTIONS).
local STANCE_DOCK_NAMES = {
    row = "Old position",
    left = "Left column",
    right = "Right column",
}
local function StanceBarOptions()
    local group = AuxBarOptions("Stance Bar", 7, function() return AB.dbStanceBar.profile end, "stance")
    group.args.dock = {
        type = "select", name = "Stance Bar Position", order = 1.5, width = "double",
        values = STANCE_DOCK_NAMES, sorting = { "row", "left", "right" },
        desc = "Old position: a row left of the center bars. Left column, Right column: a column of buttons beside them. "
            .. "Choosing one puts the bar on that spot; you can still drag it in Edit Mode. "
            .. "This layout only; the setup wizard sets both.",
        get = function() return private.GetStanceDock() end,
        set = function(_, value) private.SetStanceDock(value) end,
    }
    return group
end

-- Readout only: the lock is the game's own setting (see ActionBars.lua), so
-- the panel shows its state and where to change it rather than duplicating it.
local MODIFIER_TEXT = { SHIFT = _G.SHIFT_KEY_TEXT, CTRL = _G.CTRL_KEY_TEXT, ALT = _G.ALT_KEY_TEXT }
local function ButtonLockText()
    local label = _G.LOCK_ACTIONBAR_TEXT or "Lock Action Bars"
    local where = "Game Options → Gameplay → Action Bars → \"" .. label .. "\""
    if private.IsActionBarLocked() then
        local modifier = _G.GetModifiedClick("PICKUPACTION")
        local how
        if modifier == "NONE" then
            how = "no key is set to pick actions up, so they cannot be moved at all"
        else
            how = ("hold %s to move an action"):format(MODIFIER_TEXT[modifier] or modifier)
        end
        return ("|cff00ff00Action bars are locked|r — %s. This follows the game setting (%s)."):format(how, where)
    end
    return ("|cffff4040Action bars are unlocked|r — actions can be dragged off the bars, in combat too. This follows the game setting (%s)."):format(where)
end

local VEHICLE_LOCKED = "Scale and Position are greyed out while \"Position the vehicle exit button\" is off."

-- B151: page numbering choice (Bar.lua PAGE_LAYOUTS).
local PAGE_LAYOUT_NAMES = {
    bartender = "Bartender4 (RealUI default)",
    blizzard = "Blizzard",
}
local PAGE_LAYOUT_HELP = "Which action slots each bar shows. |cffffcc00Bartender4|r: bar N shows page N — the numbering every RealUI profile and Bartender4 import uses. |cffffcc00Blizzard|r: bars 1-6 show the same slots as Blizzard's Action Bars 1-6, and use their keybinds — for players arriving from the default UI.\n\nSwitching does not move any spells; it changes which slots each bar shows, so on an existing profile your bars will look shuffled. Switching back restores them. /rab import switches to Bartender4."

-- Who the page is saved for: the bars profile, which goes with the layout
-- unless its scope is unlinked on RealUI's Profiles page.
local function ScopeText()
    local text
    local other, reason = private.GetOtherLayoutProfile()
    if other or reason ~= "shared" and not private.IsStandalone() then
        local layout = _G.RealUI.cLayout == 2 and "Healing" or "DPS/Tank"
        text = ("the %s layout, for every character that uses it. The other layout keeps its own."):format(layout)
    elseif reason == "shared" then
        text = "the action bars profile in use, on both layouts, for every character that uses it."
            .. " The bar stacking on the Layout tab is kept per layout."
    else
        text = "the action bars profile in use, for every character that uses it."
    end
    return "|cffffcc00Saved for:|r " .. text
end

local function BuildOptions()
    local options = {
        type = "group", name = "RealUI ActionBars", childGroups = "tab",
        args = {
            scopeNote = {
                type = "description", order = 0, width = "full", fontSize = "medium",
                name = ScopeText,
            },
            bindMode = {
                type = "execute", name = "Keybind mode", order = 0.05,
                desc = "Hover a button and press a key to bind it (ESC clears). Also /rab bind.",
                func = function() private.ToggleBindMode() end,
            },
            buttonLock = {
                type = "description", order = 0.1, width = "full", fontSize = "medium",
                name = ButtonLockText,
            },
            pageLayout = {
                type = "select", name = "Page numbering", order = 0.2,
                values = PAGE_LAYOUT_NAMES, sorting = { "bartender", "blizzard" },
                desc = PAGE_LAYOUT_HELP,
                confirm = function(_, value)
                    if value == private.GetPageLayout() then return false end
                    return "Switch bar page numbering to " .. PAGE_LAYOUT_NAMES[value]
                        .. "?\n\nNo spells move, but each bar will show different slots, so your bars will look shuffled until you switch back."
                end,
                get = function() return private.GetPageLayout() end,
                set = function(_, value)
                    private.SetPageLayout(value)
                    local registry = _G.LibStub("AceConfigRegistry-3.0", true)
                    if registry then
                        registry:NotifyChange("RealUI_ActionBars")
                    end
                end,
            },
            pageLayoutNote = {
                type = "description", order = 0.3, width = "full",
                name = "Page numbering decides which action slots each bar shows. Switching does not move spells — on an existing profile the bars will look shuffled.",
            },
            moveExtraButton = {
                type = "toggle", name = "Anchor Extra/Zone ability to bar 1", order = 0.5, width = "full",
                desc = "Places the Extra Action Button and Zone Ability left of bar 1. Off = where Edit Mode puts them, after a UI reload.",
                get = function() return AB.db.profile.moveExtraButton end,
                set = function(_, v)
                    AB.db.profile.moveExtraButton = v
                    if v then private.QueueSecure(private.ApplyExtraButtons) else FlagReload() end
                end,
            },
            stance = StanceBarOptions(),
            pet = AuxBarOptions("Pet Bar", 8, function() return AB.dbPetBar.profile end, "pet"),
            -- Task 4.2: the vehicle-exit button gets position + scale only.
            -- Its visibility is Blizzard's (CanExitVehicle), so no visibility
            -- conditional or fade here — AuxBarOptions would offer both.
            vehicle = {
                type = "group", name = "Vehicle Exit Button", order = 9,
                args = {
                    enabled = {
                        type = "toggle", name = "Position the vehicle exit button", order = 1,
                        width = "full",
                        desc = "Off = where Edit Mode puts it, after a UI reload.",
                        get = function() return AB.dbVehicle.profile.enabled end,
                        set = function(_, v)
                            AB.dbVehicle.profile.enabled = v
                            if v then private.QueueSecure(private.ApplyVehicleButton) else FlagReload() end
                        end,
                    },
                    -- Text, as no greyed control has a tooltip.
                    locked = {
                        type = "description", order = 1.5, width = "full", fontSize = "medium", arg = "lock",
                        name = VEHICLE_LOCKED,
                        hidden = function() return AB.dbVehicle.profile.enabled end,
                    },
                    scale = {
                        type = "range", name = "Scale", min = 0.5, max = 2, step = 0.01, order = 2,
                        desc = VEHICLE_LOCKED,
                        disabled = function() return not AB.dbVehicle.profile.enabled end,
                        get = function() return AB.dbVehicle.profile.scale end,
                        set = function(_, v)
                            AB.dbVehicle.profile.scale = v
                            private.QueueSecure(private.ApplyVehicleButton)
                        end,
                    },
                    position = {
                        type = "group", name = "Position", inline = true, order = 3,
                        desc = VEHICLE_LOCKED,
                        disabled = function() return not AB.dbVehicle.profile.enabled end,
                        args = {
                            point = {
                                type = "select", name = "Anchor", values = POINTS, order = 1,
                                get = function() return AB.dbVehicle.profile.position.point end,
                                set = function(_, v)
                                    AB.dbVehicle.profile.position.point = v
                                    private.QueueSecure(private.ApplyVehicleButton)
                                end,
                            },
                            x = {
                                type = "range", name = "X", min = -2000, max = 2000, step = 1, order = 2,
                                get = function() return AB.dbVehicle.profile.position.x end,
                                set = function(_, v)
                                    AB.dbVehicle.profile.position.x = v
                                    private.QueueSecure(private.ApplyVehicleButton)
                                end,
                            },
                            y = {
                                type = "range", name = "Y", min = -2000, max = 2000, step = 1, order = 3,
                                get = function() return AB.dbVehicle.profile.position.y end,
                                set = function(_, v)
                                    AB.dbVehicle.profile.position.y = v
                                    private.QueueSecure(private.ApplyVehicleButton)
                                end,
                            },
                        },
                    },
                },
            },
        },
    }
    for id = 1, private.NUM_BARS do
        options.args["bar" .. id] = BarOptions(id)
    end
    return options
end

--- The `/rab` window. The HuD layout's own controls are saved with RealUI's
--- core settings and stand on RealUI's page, so the window names it.
local function BuildWindowOptions()
    local options = BuildOptions()
    if _G.RealUI then
        options.args.layoutPage = {
            type = "description", order = 0.4, width = "full", fontSize = "medium",
            name = "How the HuD layout stacks the bars, and Bar Placement: RealUI's Action Bars page, Layout tab.",
        }
    end
    return options
end

-- Public: RealUI_Config embeds this into the RealUI options tree.
function AB:GetConfigOptions()
    return BuildOptions()
end

-- Public: RealUI_Config's "Action Bars" passthrough button.
function AB:OpenConfig()
    private.OpenConfig()
end

local registered = false
local function EnsureRegistered()
    local registry = _G.LibStub("AceConfigRegistry-3.0", true)
    local dialog = _G.LibStub("AceConfigDialog-3.0", true)
    if not (registry and dialog) then return false end
    if not registered then
        registered = true
        registry:RegisterOptionsTable("RealUI_ActionBars", BuildWindowOptions)
    end
    return true
end

function private.OpenConfig()
    local prefix = "|cff30d0ffRealUI ActionBars|r: "
    if not AB:IsEnabled() then
        _G.print(prefix .. "standing down because Bartender4 is on. Turn it off and reload to use these settings.")
        return
    end
    -- AceConfig ships in RealUI_Config, which loads on demand and, as from
    -- /realui, not in combat.
    if not EnsureRegistered() then
        if _G.InCombatLockdown() then
            _G.print(prefix .. "the settings cannot be opened for the first time in combat.")
            return
        end
        _G.C_AddOns.LoadAddOn("RealUI_Config")
    end
    if EnsureRegistered() then
        local dialog = _G.LibStub("AceConfigDialog-3.0")
        dialog:Open("RealUI_ActionBars")
        local RealUI, window = _G.RealUI, dialog.OpenFrames["RealUI_ActionBars"]
        if RealUI and RealUI.HookReloadPrompt and window then
            RealUI:HookReloadPrompt(window.frame)
        end
    else
        _G.print(prefix .. "config requires AceConfig (load RealUI_Config or any Ace3 config addon).")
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
    title:SetText("RealUI ActionBars")
    local text = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    text:SetText("These settings have a window of their own. /rab opens it too.")

    local button = _G.CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    button:SetSize(180, 24)
    button:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -12)
    button:SetText("Open the settings")
    button:SetScript("OnClick", function()
        if _G.InCombatLockdown() then
            _G.print("|cff30d0ffRealUI ActionBars|r: the settings cannot be opened in combat.")
            return
        end
        private.OpenConfig()
    end)
    local Skin = _G.Aurora and _G.Aurora.Skin
    if Skin and Skin.UIPanelButtonTemplate then
        Skin.UIPanelButtonTemplate(button)
    end

    _G.Settings.RegisterAddOnCategory(_G.Settings.RegisterCanvasLayoutCategory(page, "RealUI ActionBars"))
end
