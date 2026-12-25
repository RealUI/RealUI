local _, private = ...

--[[ THE shipped RealUI action bar layout. This is the canonical definition —
     RealUI_ActionBars is the bar backend as of 4.0.0, and these values are
     expressed in ITS terms: 27px button faces, `padding` = the true visible
     gap between neighbouring borders (B28 box model), scale 1, positions in
     screen space.

     The arrangement: bar 1 centred below the HuD, bars 2/3 stacked above the
     Infobar, two vertical side bars at the right edge, bar 6 = Naga (off),
     bars 7 and 8 (off, B369) free-standing until the player places them.

     Historical note, not a dependency: this layout began as a port of
     RealUI's old Bartender4 profile, whose buttons were 36px with -9 padding
     (overlapping borders). That translation is done and finished — nothing
     here is derived from BT4 at runtime, and BT4's proportions must not leak
     back in (they did, in the vertical bar stacking; see Integration.lua).
     RealUI no longer drives Bartender4 at all: when it is installed, these
     bars stand down, and `/rab import` is the only path that reads its data.

     Fade strings ship inert (`fadeoutalpha = 0`, visibility ends in `show`):
     classic RealUI displayed all bars, and the old BT4 profile's fade data
     was never activated. Fade is opt-in through config. ]]--
local HIDE = "[petbattle][overridebar][vehicleui][possessbar,@vehicle,exists]hide;"
local VIS_SHOW = HIDE .. "show"

local function bar(overrides)
    local defaults = {
        enabled = true,
        buttons = 12,
        rows = 1,
        -- 27px buttons with a 1px border drawn outside the frame. padding is
        -- the TRUE visible gap between neighbouring borders (Bar.lua box
        -- model, B28): the shipped look is a clean 2px gap.
        buttonSize = 27,
        padding = 2,
        scale = 1,
        alpha = 1,
        showgrid = true,
        hidemacrotext = true,
        flyoutDirection = "UP",
        growHorizontal = "RIGHT",
        growVertical = "DOWN",
        visibility = VIS_SHOW,
        fadeoutalpha = 0,
        position = { point = "BOTTOM", x = 0, y = 84 },
    }
    for k, v in _G.next, overrides do defaults[k] = v end
    return defaults
end

private.nsDefaults = {
    ActionBars = {
        profile = {
            actionbars = {
                -- Static geometry mirrors what Integration.lua computes for
                -- the default RealUI layout (12 buttons, 27px, 2px visible
                -- gap -> 368px frame extent): center bars at -width/2, side
                -- bars border-flush with the screen edge (B05), bar 4
                -- stacked above bar 5 with the same 2px visible gap.
                [1] = bar({ flyoutDirection = "DOWN",
                            position = { point = "CENTER", x = -184, y = -199.5 } }),
                [2] = bar({ position = { point = "BOTTOM", x = -184, y = 93 } }),
                [3] = bar({ position = { point = "BOTTOM", x = -184, y = 62 } }),
                [4] = bar({ rows = 12, flyoutDirection = "LEFT",
                            position = { point = "RIGHT", x = -1, y = 382.5 } }),
                [5] = bar({ rows = 12, flyoutDirection = "LEFT",
                            position = { point = "RIGHT", x = -1, y = 10.5 } }),
                [6] = bar({ enabled = false, rows = 4,
                            position = { point = "CENTER", x = 210, y = -360 } }),
                -- B369: pages 14 and 15 (Bar.lua PAGE_LAYOUTS). Off; switched
                -- on, they stand stacked above the screen centre, clear of
                -- the HuD, for the player to drag (Edit Mode or /rab move).
                -- Never placed by the layout engine.
                [7] = bar({ enabled = false,
                            position = { point = "CENTER", x = -184, y = 160 } }),
                [8] = bar({ enabled = false,
                            position = { point = "CENTER", x = -184, y = 191 } }),
            },
        },
    },
    -- Adopted Blizzard buttons keep their own art (no inset skin), so no
    -- overlap padding here — positive gap keeps them square and separate.
    StanceBar = {
        profile = {
            enabled = true,
            -- B313: 27, the main bars' size (30 until 4.3.0).
            buttonSize = 27,
            padding = 2,
            fadeoutalpha = 0,
            growHorizontal = "LEFT",
            visibility = VIS_SHOW,
            -- Grow-corner semantics: right edge just left of the centered
            -- bars (which are 368px wide with the B28 box model — keep the
            -- same 13px clearance the old 324px-wide bars had).
            position = { point = "BOTTOM", x = -197, y = 49 },
            -- B313: "row" (the row above, the default), "left" or "right"
            -- (a column beside the centre bars, STANCE_DOCKS below).
            dock = "row",
        },
    },
    PetBar = {
        profile = {
            enabled = true,
            buttonSize = 26,
            padding = 2,
            fadeoutalpha = 0,
            visibility = "[nopet]hide;" .. VIS_SHOW,
            position = { point = "LEFT", x = 4, y = 124.5 },
        },
    },
    Vehicle = {
        profile = {
            enabled = true,
            scale = 0.84,
            position = { point = "TOPRIGHT", x = -36, y = -59.5 },
        },
    },
}

--[[ B313: where each stance bar dock puts the bar, and the corner it hangs
     from. "row" is the shipped row (its corner follows growHorizontal,
     StancePetBar.lua GetStanceCorner): it hangs from its top-right corner,
     so a button size change moves its bottom, never its top or right edge.
     A column on its own spot stands beside the lowest centre bar
     (StancePetBar.lua PlaceStanceBar); the points below are only its
     fallback and the mark that it has not been dragged, so they stay as
     SetStanceDock already wrote them into saved profiles: y 19 is the row's
     bottom line at the old 30 button (49 less 30), the inner edges -197 and
     +197 from the screen's bottom centre, 13 off the 368-wide centre bars as
     the row is. ]]--
private.STANCE_DOCKS = {
    row = { point = "BOTTOM", x = -197, y = 49 },
    left = { point = "BOTTOM", x = -197, y = 19, corner = "BOTTOMRIGHT" },
    right = { point = "BOTTOM", x = 197, y = 19, corner = "BOTTOMLEFT" },
}

private.defaults = {
    profile = {
        bindings = {},  -- [buttonName] = key (custom, beyond the bar-1 ACTIONBUTTON mirror)
        moveExtraButton = true,  -- anchor ExtraAction/ZoneAbility left of bar 1
        -- B151: which action page each bar shows (Bar.lua PAGE_LAYOUTS).
        -- "bartender" = bar N on page N (every 4.x profile and BT4 import);
        -- "blizzard" = Blizzard's Action Bars 1-6 pages. Not `layout`: that
        -- word already means the HuD geometry everywhere in this addon.
        pageLayout = "bartender",
        -- B239 (actionbars-free-placement): who owns the geometry of bars
        -- 1-5. "layout" = the HuD layout engine (Integration.lua), as in
        -- every 4.x release; "free" = the user, from actionbars[id].free.
        -- Placement.lua reads it. There is deliberately NO default for
        -- actionbars[id].free in nsDefaults: an absent record is the signal
        -- to fall back to the engine's fields.
        placement = "layout",
    },
    char = {
        -- B316: [buttonName] = { type = "equipmentset" }, a button that opens the
        -- gear sets (Flyouts.lua). Per character, as the sets and the actions on
        -- the bars are; not in the bars profile, which other characters share.
        flyouts = {},
    },
    global = {
        importedBT4 = false,
    },
}
