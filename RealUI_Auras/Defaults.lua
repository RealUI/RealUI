-- Defaults.lua: the aura rows and the AceDB defaults of RealUI_Auras
-- (spec aura-setup-review, task 3.1).
--
-- A row is one aura display for one unit and one kind, for example "target
-- debuffs". The set is fixed: players switch rows on and off, they do not add
-- or remove them (Requirement 2.1).
--
-- Two tables describe a row:
--   AurasAddon.rowDefs[rowKey]   what the row is; code, never saved
--   db.profile.layouts[layoutId].rows[rowKey]   its settings, per layout
--       (1 DPS/Tank, 2 Healing; AS-D13 c). RealUI_Auras has one profile for
--       every character, so the two layout tables are the only split.

local AurasAddon = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Auras")

-- Every row key, in build order. The rows are built in this order, but a
-- row hanging on a later row of its host (`after`) is moved behind it
-- (Rows.GetBuildOrder; B307's buffs-first arrangement).
AurasAddon.rowOrder = {
    "playerDebuffs", "playerBuffs",
    "targetDebuffs", "targetBuffs",
    "focusDebuffs", "focusBuffs",
    "totDebuffs", "totBuffs",
    "bossDebuffs", "bossBuffs",
    "arenaDebuffs", "arenaBuffs",
}

-- What a row is.
--   kind      "buff" or "debuff": the base filter, and whether the buttons
--             carry the dispel colour border
--   host      the unit key of the HuD's host interface (AuraHost.lua); "boss"
--             and "arena" have one container per frame 1 to 5
--   cancel    right-click cancels the aura (the player's buffs)
--   pandemic  the border turns white in the pandemic window (B193)
--   enchants  the row also shows the player's temporary weapon enchants
--             (task 5.3), after its auras and on top of its count
AurasAddon.rowDefs = {
    playerDebuffs = { kind = "debuff", host = "player" },
    playerBuffs   = { kind = "buff",   host = "player", cancel = true, enchants = true },
    targetDebuffs = { kind = "debuff", host = "target", pandemic = true },
    targetBuffs   = { kind = "buff",   host = "target" },
    focusDebuffs  = { kind = "debuff", host = "focus" },
    focusBuffs    = { kind = "buff",   host = "focus" },
    totDebuffs    = { kind = "debuff", host = "targettarget" },
    totBuffs      = { kind = "buff",   host = "targettarget" },
    bossDebuffs   = { kind = "debuff", host = "boss" },
    bossBuffs     = { kind = "buff",   host = "boss" },
    arenaDebuffs  = { kind = "debuff", host = "arena" },
    arenaBuffs    = { kind = "buff",   host = "arena" },
}

-- A row's settings. Every key has a default, so a reader never meets nil.
--   enabled       the row is drawn. The player's two rows are drawn only in
--                 HuD placement, whatever this says (Rows.IsWanted).
--   count         icons at most
--   size          icon edge in units; a change rebuilds the row's containers
--   spacing       the visible gap between two icons' borders
--   anchor        where the row hangs on its host: TOPLEFT, TOPRIGHT,
--                 BOTTOMLEFT, BOTTOMRIGHT, LEFT, RIGHT, LEFTTOP, LEFTBOTTOM,
--                 RIGHTTOP, RIGHTBOTTOM, or for boss and arena frames SIDE
--                 (the side the host interface reports, growing away from
--                 it) and SIDEFAR (the other side next to the target, SIDE
--                 elsewhere; Rows.anchorNames)
--   gap           distance from the host's edge, away from the host
--   afterGap      distance from the row named by `after`, while the row hangs
--                 on it (review finding 4: `gap` stays the distance from the
--                 host, used whenever the row is not chained)
--   shift         offset along that edge: to the right for the top and bottom
--                 anchors, upwards for the side anchors
--   after         another row of the same host; while both rows use the same
--                 anchor this row hangs off that row's far side instead of
--                 the host. false: none.
--   growthX       "RIGHT" or "LEFT" (SIDE ignores it: away from the host)
--   growthY       "UP" or "DOWN"
--   maxWidth      wrap width; 0 is the host's width
--   filterPreset  a key of Filters.presets
--   sort          a key of Filters.sortMethods
--   sortReverse   reverse the sort
--   maxDuration   seconds; hides longer and permanent auras; 0 is off
--   greyOthers    "Grey out auras not cast by me": mine first, then the
--                 others desaturated (AS-D5 a)
--   hideSpells    "Hide these spells" (task 6.2, AS-D16 a): spell ID -> true,
--                 handed to the engine as the row's `excludeSpellIDs`
--                 (Filters.Resolve). Empty by default.
local function Row(overrides)
    local row = {
        enabled = false,
        count = 16,
        size = 28,
        spacing = 2,
        anchor = "TOPLEFT",
        gap = 20,
        afterGap = 4,
        shift = 0,
        after = false,
        growthX = "RIGHT",
        growthY = "UP",
        maxWidth = 0,
        filterPreset = "all",
        sort = "default",
        sortReverse = false,
        maxDuration = 0,
        greyOthers = false,
        hideSpells = {},
    }
    for key, value in _G.next, overrides do
        row[key] = value
    end
    return row
end

-- One fresh table per layout. The rows are equal on both layouts today;
-- each layout keeps its own table (AS-D13 c).
--
-- On: the player, target and boss debuff rows. Off: the boss buff row,
-- focus, target of target and arena, which show no auras before 4.3.0
-- (AS-D15 a).
--
-- The target rows carry the HuD rows' values of 4.2: 16 icons of 28 units,
-- target debuffs "Mine, important to my class" (B163).
-- The boss rows keep 4.2's 20-unit icons and filters, boss debuffs "Cast by
-- me" and boss buffs "Dispellable" (B56), 4 units from the frame, one line
-- each: session B showed that two rows stacked beside a frame never fit the
-- frames' pitch (frame height + `boss.gap` 15), which a line of 20 does.
-- AS-D30 as the owner revised it on 2026-12-03, from the UX tester's
-- blueprint: "so buffs off by default.. / debuffs on right side growing..".
--   bossDebuffs  SIDEFAR, the outer side: right of the frame next to the
--                target, growing right. 4 icons on both layouts, the
--                blueprint's four a frame; nothing measured bounds that side.
--                The row wraps at its frame's width (no room on that side),
--                and 4 icons of 20 at a step of 4 need a frame 91.5 wide
--                (24 x 4 - 4.5): one line at any boss frame size RealUI
--                ships. On 4k_desk the objective tracker's box begins less
--                than one icon right of the column (sessions A and B), so
--                the row lies over it at any count; the tracker fades in
--                boss encounters, except in a keystone.
--                At the screen edge (LB-D15) the outer side is the screen's
--                edge: the row goes on the inner side, left, as in 4.2.
--   bossBuffs    Off. Switched on, it stands on SIDE, the inner side: next
--                to the target in the gap towards it, which the outer row
--                leaves free. Its room (UnitFrames:GetAuraRoom; 106 on
--                DPS/Tank, 52 on Healing, LB-D7 a) holds floor((room + 4) /
--                24) icons a line: 4 and 2. 2 icons are one line on both
--                layouts, and the dispellable buffs a boss has up are few.
--                `after` stays: at the screen edge both rows are on the
--                inner side and the buffs hang beside the debuffs, on one
--                line with them; without it they would lie on the debuffs,
--                and the panel has no control for it (review 2026-12-03).
-- The arena rows take the same (AS-D29 a) and stay off.
-- The player's two rows (task 5.3, AS-D18 b), drawn only in HuD placement:
-- both above the player frame, sharing the room up to the encounter
-- timeline's preview rows (about 290 on DPS/Tank, 314 on Healing, from the
-- frame's top; layout-blueprint session A). The debuff row sits nearest the
-- frame, 20 above it where the HuD's buff row was; the buff row hangs off
-- the debuff row's top edge (`after`), 6 above it (`afterGap`), so the two
-- stack without a hole whatever the debuff row holds. With the debuff row
-- off or on another anchor the buff row sits 20 above the frame (`gap`), as
-- the HuD's did. Both wrap at the frame's width
-- (7 icons a line on DPS/Tank, 8 on Healing) and grow right and up.
-- A line of 28px icons takes 32 (the icon and the 4-unit step), so the stack
-- is 20 + 32 x (debuff lines + buff lines) - 2 high. The room holds 8 lines
-- on DPS/Tank (274 of 290) and 9 on Healing (306 of 314).
-- An unsplit buff row of 32 always fits:
--   DPS/Tank: 16 debuffs = 3 lines, 32 buffs (plus up to 2 enchants) = 5
--             lines, 8 lines = 274 of 290.
--   Healing:  16 debuffs = 2 lines, 32 buffs = 5 lines with the enchants,
--             7 lines = 242 of 314.
-- 32 is the count of EACH HALF once the row is split: for the Cooldown
-- Manager's tracked buffs (AS-D24 a, on by default whenever a tracked buff
-- applies) or for "Grey out auras not cast by me" (AS-D21 a). A split row
-- can show up to 64 icons plus the enchants, and stops fitting at:
--   DPS/Tank: the 36th icon (enchants included) with 15 or more debuffs up
--             (3 debuff lines leave 5 buff lines, 35 icons); the 43rd with
--             8 to 14 debuffs (6 lines, 42); the 50th with 1 to 7 (7 lines,
--             49). The first extra line ends at 306, 16 into the encounter
--             timeline's preview rows, and each further line 32 more.
--   Healing:  the 57th icon (2 debuff lines leave 7 buff lines, 56 icons).
-- Nothing reserves this room: the row is as long as the buffs that are up,
-- and Rows.GetExtent, which counts both halves, has no caller. The owner
-- kept it so (AS-D26 a, "Keep and record"): the unsplit cap dropped the 33rd
-- buff without notice. Session B looks at a raid-sized buff row (task 8.3).
local function RowDefaults(layoutId) -- luacheck: ignore 212
    return {
        playerDebuffs = Row({ enabled = true }),
        playerBuffs   = Row({ enabled = true, count = 32, afterGap = 6, after = "playerDebuffs" }),

        targetDebuffs = Row({ enabled = true, filterPreset = "classImportant" }),
        targetBuffs   = Row({ enabled = true, anchor = "TOPRIGHT", growthX = "LEFT" }),

        focusDebuffs  = Row({ filterPreset = "mine" }),
        focusBuffs    = Row({ anchor = "TOPRIGHT", growthX = "LEFT" }),

        totDebuffs    = Row({ filterPreset = "mine" }),
        totBuffs      = Row({ anchor = "TOPRIGHT", growthX = "LEFT" }),

        -- growthX is not used by the side anchors (they grow away from the
        -- frame); it is the side's own direction, so a plain anchor picked
        -- later grows the same way.
        bossDebuffs   = Row({ enabled = true, count = 4, size = 20, anchor = "SIDEFAR", gap = 4,
                              filterPreset = "mine" }),
        bossBuffs     = Row({ count = 2, size = 20, anchor = "SIDE", gap = 4,
                              growthX = "LEFT", after = "bossDebuffs", filterPreset = "dispellable" }),

        arenaDebuffs  = Row({ count = 4, size = 20, anchor = "SIDEFAR", gap = 4,
                              filterPreset = "mine" }),
        arenaBuffs    = Row({ count = 2, size = 20, anchor = "SIDE", gap = 4,
                              growthX = "LEFT", after = "arenaDebuffs", filterPreset = "dispellable" }),
    }
end

-- The schema RealUI_AurasDB is written in. `global.schema` holds what the
-- saved data was last migrated to; it has no default, so a database from
-- before the rows reads nil there. Migration.lua (task 4.3) compares the two
-- and stamps it.
AurasAddon.SCHEMA = 2

AurasAddon.defaults = {
    profile = {
        cooldownViewer = {
            buffIconCountdown = false,
        },
        -- The player's private aura anchor row (Private.lua, task 6.1): on.
        -- One value for every character, like `placement`.
        privateAuras = true,
        -- "Leave out buffs the Cooldown Manager shows" (Tracked.lua, task
        -- 7.2, AS-D7 a): the player buff row skips them. On; one value for
        -- every character.
        hideTracked = true,
        -- B360: where the stack count and the timer sit on every row's icons
        -- and on the totem timers: "corners" (count top left, timer bottom
        -- right, flush; the default, existing accounts included, since they
        -- have no value saved) or "classic" (count top right, timer bottom
        -- centre). One value for every character.
        textPlacement = "corners",
        layouts = {
            [1] = { rows = RowDefaults(1) },
            [2] = { rows = RowDefaults(2) },
        },
    },
}
