local _, private = ...

-- Lua Globals --
-- luacheck: globals next type pairs ipairs table

-- RealUI --
local RealUI = private.RealUI

---------------------------------------------------------------------------
-- EditMode Layout Templates
-- Defines base positions and settings for all EditMode-managed systems.
-- Used by EditModeManager to build complete EditMode layouts.
---------------------------------------------------------------------------

local Templates = {}
RealUI.EditModeTemplates = Templates

---------------------------------------------------------------------------
-- Constants
---------------------------------------------------------------------------
-- EditMode system enums
local SYSTEM_ACTION_BAR         = 0
local SYSTEM_CAST_BAR           = 1
local SYSTEM_MINIMAP            = 2
local SYSTEM_UNIT_FRAME         = 3
local SYSTEM_ENCOUNTER_BAR      = 4
local SYSTEM_EXTRA_ABILITIES    = 5
local SYSTEM_AURA_FRAME         = 6
local SYSTEM_TALKING_HEAD       = 7
local SYSTEM_CHAT_FRAME         = 8
local SYSTEM_VEHICLE_LEAVE      = 9
local SYSTEM_LOOT_FRAME         = 10
local SYSTEM_HUD_TOOLTIP        = 11
local SYSTEM_OBJECTIVE_TRACKER  = 12
local SYSTEM_MICRO_MENU         = 13
local SYSTEM_BAGS               = 14
local SYSTEM_STATUS_TRACKING    = 15
local SYSTEM_DURABILITY         = 16
local SYSTEM_TIMER_BARS         = 17
local SYSTEM_VEHICLE_SEAT       = 18
local SYSTEM_ARCHAEOLOGY        = 19
local SYSTEM_COOLDOWN_VIEWER    = 20
local SYSTEM_PERSONAL_RESOURCE  = 21
local SYSTEM_ENCOUNTER_EVENTS   = 22
local SYSTEM_DAMAGE_METER       = 23
-- 12.1 appends RaidWarning=24, TotemActionBar=25. 12.1.7 (and Forever) go on
-- with MainActionBarEndCap=26, GroupFinder=27, LossOfControl=28 (26 on 12.1.5),
-- SwingTimer=29, GamepadMainActionBar=30, GamepadInfoHud=31 (IDs 0-25
-- unchanged). RaidWarning gets an entry here — it replaces the old
-- FrameMover "Raid Alerts" SetPoint (which would fight EditMode layout
-- application) — and so does GroupFinder, the queue eye.
-- TotemActionBar/LossOfControl deliberately stay at Blizzard defaults until a
-- calibrated position exists (decision 2026-08-12).
local SYSTEM_RAID_WARNING       = 24
local SYSTEM_MAIN_BAR_END_CAP   = 26
local SYSTEM_GROUP_FINDER       = 27

-- Action bar settings (Enum.EditModeActionBarSetting / ActionBarVisibleSetting,
-- the same on retail and Forever). B377: setting 0 is Orientation, not
-- visibility; only bars 2 to 8 have a VisibleSetting (5) at all. The main bar,
-- stance, pet and possess bars have none, so they stay parked off-screen only.
local SETTING_ORIENTATION = 0
local ORIENTATION_HORIZONTAL = 0
local SETTING_VISIBLE = 5
local VISIBILITY_HIDDEN = 3

-- Off-screen offset for replaced frames
local OFF_SCREEN_Y = -5000

---------------------------------------------------------------------------
-- Objective tracker position — the ONE source of truth (B116, 2026-08-24)
--
-- This used to be stated twice: here as an EditMode anchor, and again as an
-- AceDB default in RealUI_Tracker. They drifted (-25 here against -50 there)
-- and the EditMode value wins for every install past first run, so the
-- shipped tracker sat under the right-hand action bars. RealUI_Tracker now
-- seeds from `Templates.trackerDefaultPosition` below instead of restating
-- the numbers, which is what makes the two agree by construction rather than
-- by someone remembering to update both.
--
-- The X offset is derived, not eyeballed. RealUI_ActionBars/Defaults.lua
-- ships `buttonSize = 27` with a 1px border drawn OUTSIDE the frame, so a
-- side-bar column is 27 + 2 = 29px wide; Integration.lua anchors it
-- border-flush at `x = -border` (RIGHT). The column therefore occupies screen
-- x [-30, -1], and the tracker's right edge has to clear -30.
--
-- Note this tracks the SHIPPED button size. A user who enlarges their buttons
-- widens the column and can reintroduce the overlap; making the tracker
-- follow that live would mean recomputing an EditMode anchor from action bar
-- settings, which is a bigger change than this fix. Deliberately not done.
local SIDE_BAR_INSET     = 1                                    -- Integration.lua: x = -border
local SIDE_BAR_COLUMN    = 29                                   -- buttonSize 27 + 2 borders
--
-- TRACKER_EDGE_GAP was 6 (x -36). It is 14 since LB-D18 (2026-11-22;
-- layout-blueprint 7.10): the tracker's header strips reach past the
-- frame's own rectangle, so at -36 they still met the side bars (task 2.10,
-- T2). 8 further left clears them. The boss column's Healing gap (LB-D7, 56)
-- is measured against this spot.
local TRACKER_EDGE_GAP   = 14
local TRACKER_X = -(SIDE_BAR_INSET + SIDE_BAR_COLUMN + TRACKER_EDGE_GAP)  -- -44
local TRACKER_Y = -210

-- B126: the chat frame's left inset. Shared with CharacterInit:SetupChatFrames
-- and the `chat` new-defaults item, which both use 6. The matching y is not a
-- constant — see Templates.ApplyComputedAnchors.
local CHAT_X = 6

Templates.trackerDefaultPosition = {
    anchorFrom = "TOPRIGHT",
    anchorTo   = "TOPRIGHT",
    x          = TRACKER_X,
    y          = TRACKER_Y,
}

---------------------------------------------------------------------------
-- Helper: create a system entry
---------------------------------------------------------------------------
local function Entry(system, systemIndex, anchorInfo, settings, isInDefaultPosition)
    return {
        system = system,
        systemIndex = systemIndex,
        settings = settings or {},
        anchorInfo = anchorInfo,
        isInDefaultPosition = isInDefaultPosition or false,
    }
end

local function Anchor(point, relativeTo, relativePoint, offsetX, offsetY)
    return {
        point = point,
        relativeTo = relativeTo or "UIParent",
        relativePoint = relativePoint,
        offsetX = offsetX or 0,
        offsetY = offsetY or 0,
    }
end

---------------------------------------------------------------------------
-- Base Template: All 50 system entries for RealUI's standard layout
-- Positions calibrated for a 1920x1080 "standard" display preset.
-- Last exported: 2026-05-09
---------------------------------------------------------------------------
Templates.base = {
    -- =====================================================================
    -- System 0: Action Bars (indices 1-8 = bars, 11 = stance, 12 = pet, 13 = possess)
    -- All parked off-screen; bars 2-8 also hidden (B377) — RealUI_ActionBars
    -- replaces them
    -- =====================================================================
    Entry(SYSTEM_ACTION_BAR, 1,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 2, value = 12 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
            { setting = 6, value = 0 },
            { setting = 8, value = 0 },
            { setting = 9, value = 1 },
        }),
    Entry(SYSTEM_ACTION_BAR, 2,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 2, value = 12 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
            { setting = SETTING_VISIBLE, value = VISIBILITY_HIDDEN },
            { setting = 9, value = 1 },
        }),
    Entry(SYSTEM_ACTION_BAR, 3,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 2, value = 12 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
            { setting = SETTING_VISIBLE, value = VISIBILITY_HIDDEN },
            { setting = 9, value = 1 },
        }),
    Entry(SYSTEM_ACTION_BAR, 4,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 2, value = 12 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
            { setting = SETTING_VISIBLE, value = VISIBILITY_HIDDEN },
            { setting = 9, value = 1 },
        }),
    Entry(SYSTEM_ACTION_BAR, 5,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 2, value = 12 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
            { setting = SETTING_VISIBLE, value = VISIBILITY_HIDDEN },
            { setting = 9, value = 1 },
        }),
    Entry(SYSTEM_ACTION_BAR, 6,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 2, value = 12 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
            { setting = SETTING_VISIBLE, value = VISIBILITY_HIDDEN },
            { setting = 9, value = 1 },
        }),
    Entry(SYSTEM_ACTION_BAR, 7,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 2, value = 12 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
            { setting = SETTING_VISIBLE, value = VISIBILITY_HIDDEN },
            { setting = 9, value = 1 },
        }),
    Entry(SYSTEM_ACTION_BAR, 8,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 2, value = 12 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
            { setting = SETTING_VISIBLE, value = VISIBILITY_HIDDEN },
            { setting = 9, value = 1 },
        }),
    Entry(SYSTEM_ACTION_BAR, 11, -- Stance bar (WoW systemIndex = 11)
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
        }),
    Entry(SYSTEM_ACTION_BAR, 12, -- Pet bar (WoW systemIndex = 12)
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
            { setting = 9, value = 0 },
        }),
    Entry(SYSTEM_ACTION_BAR, 13, -- Possess bar (WoW systemIndex = 13)
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = SETTING_ORIENTATION, value = ORIENTATION_HORIZONTAL },
            { setting = 1, value = 1 },
            { setting = 3, value = 5 },
            { setting = 4, value = 2 },
        }),

    -- =====================================================================
    -- System 1: Cast Bar — positioned center-bottom (used by RealUI)
    -- =====================================================================
    Entry(SYSTEM_CAST_BAR, nil,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, 200),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 0 },
            { setting = 2, value = 0 },
        }),

    -- =====================================================================
    -- System 2: Minimap — top-left corner (B351, 2026-12-05: the owner's
    -- spot, on both layouts). This entry is for an account whose map RealUI
    -- still places itself: nothing the player sees hangs on it. Where Edit
    -- Mode places the map (B280), Templates.PlaceMinimap writes RealUI's
    -- default spot and Size over it at BuildLayout time. No display preset
    -- moves it (a corner needs no per-resolution delta).
    -- =====================================================================
    Entry(SYSTEM_MINIMAP, nil,
        Anchor("TOPLEFT", "UIParent", "TOPLEFT", 0, 0),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 0 },
            { setting = 2, value = 5 },
        }),

    -- =====================================================================
    -- System 3: Unit Frames
    -- Indices 1-3, 8 = off-screen (oUF replaces Player, Target, Focus, Pet)
    -- Indices 4-7 = positioned (Party, Raid, Boss, Arena)
    -- =====================================================================
    Entry(SYSTEM_UNIT_FRAME, 1, -- Player (oUF replaces)
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = 1, value = 0 },
            { setting = 16, value = 0 },
        }),
    Entry(SYSTEM_UNIT_FRAME, 2, -- Target (oUF replaces)
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = 2, value = 0 },
            { setting = 16, value = 0 },
        }),
    Entry(SYSTEM_UNIT_FRAME, 3, -- Focus (oUF replaces)
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = 2, value = 0 },
            { setting = 3, value = 0 },
            { setting = 16, value = 0 },
        }),
    -- Party (4) and raid (5) frames, Blizzard's: bottom centre on both
    -- layouts, where RealUI's own linked block sits (LB-D18, 2026-11-22;
    -- layout-blueprint 7.6). 86.2 is that block's bottom at 1+2 on the daily
    -- preset: the band's bottom 82.16 + 4. RealUI's party and raid frames
    -- replace these while they are on. The DPS/Tank override that put them at
    -- BOTTOM 0,220 / 0,200 with empty settings is gone; settings unchanged.
    Entry(SYSTEM_UNIT_FRAME, 4, -- Party frames
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, 86.2),
        {
            { setting = 4, value = 0 },
            { setting = 5, value = 0 },
            { setting = 6, value = 0 },
            { setting = 10, value = 26 },
            { setting = 11, value = 8 },
            { setting = 12, value = 0 },
            { setting = 14, value = 1 },
            { setting = 16, value = 0 },
            { setting = 18, value = 0 },
            -- 12.1: setting 19 renamed IconSize -> DebuffIconSize; raw stored
            -- scale unchanged (Blizzard's own presets store 5). 22 = new
            -- BuffIconSize, added at the same value.
            { setting = 19, value = 5 },
            { setting = 20, value = 100 },
            { setting = 21, value = 5 },
            { setting = 22, value = 5 },
        }),
    Entry(SYSTEM_UNIT_FRAME, 5, -- Raid frames (see party frames above)
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, 86.2),
        {
            { setting = 9, value = 0 },
            { setting = 10, value = 26 },
            { setting = 11, value = 8 },
            { setting = 12, value = 0 },
            { setting = 13, value = 0 },
            { setting = 14, value = 0 },
            { setting = 15, value = 5 },
            { setting = 18, value = 0 },
            { setting = 19, value = 5 },  -- DebuffIconSize (12.1 rename)
            { setting = 20, value = 100 },
            { setting = 21, value = 5 },
            { setting = 22, value = 5 },  -- BuffIconSize (new in 12.1)
        }),
    Entry(SYSTEM_UNIT_FRAME, 6, -- Boss frames
        Anchor("RIGHT", "UIParent", "RIGHT", -32, 314),
        {
            { setting = 3, value = 0 },
            { setting = 7, value = 1 },
            { setting = 16, value = 0 },
        }),
    Entry(SYSTEM_UNIT_FRAME, 7, -- Arena frames
        Anchor("TOPRIGHT", "UIParent", "TOPRIGHT", -32, -304.79998779297),
        {
            { setting = 10, value = 26 },
            { setting = 11, value = 8 },
            { setting = 12, value = 0 },
            { setting = 17, value = 1 },
            { setting = 18, value = 0 },
            { setting = 19, value = 5 },  -- DebuffIconSize (12.1 rename)
            { setting = 20, value = 100 },
            { setting = 21, value = 5 },
            { setting = 22, value = 5 },  -- BuffIconSize (new in 12.1)
        }),
    Entry(SYSTEM_UNIT_FRAME, 8, -- Pet (oUF replaces)
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = 16, value = 0 },
        }),

    -- =====================================================================
    -- System 4: Encounter Bar
    -- =====================================================================
    Entry(SYSTEM_ENCOUNTER_BAR, nil,
        Anchor("CENTER", "UIParent", "CENTER", -406.90771484375, -218.58201599121),
        {}),

    -- =====================================================================
    -- System 5: Extra Abilities
    -- =====================================================================
    Entry(SYSTEM_EXTRA_ABILITIES, nil,
        Anchor("LEFT", "UIParent", "LEFT", 171.29663085938, -177.7772064209),
        {}),

    -- =====================================================================
    -- System 6: Aura Frames (Buff = index 1, Debuff = index 2, External Defensives = index 3)
    -- Top-right, below minimap
    -- =====================================================================
    Entry(SYSTEM_AURA_FRAME, 1, -- Buff Frame
        Anchor("TOPRIGHT", "UIParent", "TOPRIGHT", -195, -15),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 0 },
            { setting = 2, value = 0 },
            { setting = 3, value = 11 },
            { setting = 5, value = 5 },
            { setting = 6, value = 5 },
        }),
    Entry(SYSTEM_AURA_FRAME, 2, -- Debuff Frame
        Anchor("TOPRIGHT", "UIParent", "TOPRIGHT", -195, -105),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 0 },
            { setting = 2, value = 0 },
            { setting = 4, value = 8 },
            { setting = 5, value = 5 },
            { setting = 6, value = 5 },
            { setting = 10, value = 1 },
        }),
    Entry(SYSTEM_AURA_FRAME, 3, -- External Defensives
        Anchor("TOPLEFT", "UIParent", "TOPLEFT", 664.12640380859, -696.42596435547),
        {
            { setting = 0, value = 1 },
            { setting = 1, value = 1 },
            { setting = 2, value = 0 },
            { setting = 3, value = 10 },
            { setting = 5, value = 4 },
            { setting = 6, value = 5 },
            { setting = 8, value = 0 },
            { setting = 9, value = 100 },
        }),

    -- =====================================================================
    -- System 7: Talking Head
    -- =====================================================================
    Entry(SYSTEM_TALKING_HEAD, nil,
        Anchor("TOPLEFT", "UIParent", "TOPLEFT", 662.14819335938, -95.521003723145),
        {}),

    -- =====================================================================
    -- System 8: Chat Frame — bottom-left
    -- =====================================================================
    -- B126: x comes from CHAT_X and y is COMPUTED at BuildLayout time by
    -- Templates.ApplyComputedAnchors — do not paste an exported number back in
    -- here. The exported pair used to be 36.2 / 52.3, captured from a hand-moved
    -- layout, and it silently won every argument: CharacterInit and the
    -- new-defaults item both place chat at (6, GetChatYOffset), then
    -- InstallWizard:Complete applies the EditMode layout afterwards and EditMode
    -- (which owns system 8) put it straight back. Measured on a 3.4.0 profile as
    -- exactly 36.2 / 52.3 — the template constant, not user drift.
    --
    -- y cannot be a constant: GetChatYOffset reads the live Infobar height,
    -- so the same number means different placements at different
    -- resolutions. Both layouts get the same y since LB-D18 (2026-11-22;
    -- the healing layout's +20 is gone). The 0 below is a placeholder.
    Entry(SYSTEM_CHAT_FRAME, nil,
        Anchor("BOTTOMLEFT", "UIParent", "BOTTOMLEFT", CHAT_X, 0),
        {
            { setting = 0, value = 4 },
            { setting = 1, value = 30 },
            { setting = 2, value = 1 },
            { setting = 3, value = 70 },
        }),

    -- =====================================================================
    -- System 9: Vehicle Leave Button
    -- =====================================================================
    Entry(SYSTEM_VEHICLE_LEAVE, nil,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 300, 100),
        {}),

    -- =====================================================================
    -- System 10: Loot Frame — center-left
    -- =====================================================================
    Entry(SYSTEM_LOOT_FRAME, nil,
        Anchor("LEFT", "UIParent", "LEFT", 50, 0),
        {}),

    -- =====================================================================
    -- System 11: HUD Tooltip — bottom-right
    -- =====================================================================
    Entry(SYSTEM_HUD_TOOLTIP, nil,
        Anchor("BOTTOMRIGHT", "UIParent", "BOTTOMRIGHT", -200, 100),
        {}),

    -- =====================================================================
    -- System 12: Objective Tracker — right side
    --
    -- Resolved Enum.EditModeObjectiveTrackerSetting names (verified against
    -- wow-ui-source/Interface/AddOns/Blizzard_APIDocumentationGenerated/
    -- EditModeManagerConstantsDocumentation.lua, lines 528-530):
    --   setting = 0 -> Enum.EditModeObjectiveTrackerSetting.Height
    --   setting = 1 -> Enum.EditModeObjectiveTrackerSetting.Opacity
    --   setting = 2 -> Enum.EditModeObjectiveTrackerSetting.TextSize
    --
    -- There is NO visibility setting in the ObjectiveTracker enum. The
    -- "always shown" hard-coded value of 0 mentioned in Requirement 7.5 is
    -- intentionally NOT applied here: per Requirement 7.11, since no enum
    -- member documents that semantic, criterion 7.5's hard-coded 0 is
    -- inapplicable. Bug B (periodic disappearance) is not addressed by an
    -- enum-write at this site; see the design's "Bug Root Cause Analysis"
    -- and the inverted-anchoring fix in RealUI_Tracker/Container.lua.
    --
    -- Anchor below uses relativeTo = "UIParent" and (implicit) relativeFrame
    -- = nil (Requirement 6.3) so the saved layout never references a frame
    -- name outside EditMode's standard target set.
    -- =====================================================================
    -- Offsets come from TRACKER_X / TRACKER_Y at the top of this file, which
    -- RealUI_Tracker's AceDB defaults also read. Do not inline numbers here.
    Entry(SYSTEM_OBJECTIVE_TRACKER, nil,
        Anchor("TOPRIGHT", "UIParent", "TOPRIGHT", TRACKER_X, TRACKER_Y),
        {
            { setting = 0, value = 40 },  -- Height
            { setting = 1, value = 0 },   -- Opacity
            { setting = 2, value = 0 },   -- TextSize
        }),

    -- =====================================================================
    -- System 13: Micro Menu — bottom-right
    -- =====================================================================
    Entry(SYSTEM_MICRO_MENU, nil,
        Anchor("BOTTOMRIGHT", "UIParent", "BOTTOMRIGHT", -15, 35),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 0 },
            { setting = 2, value = 6 },
            { setting = 3, value = 10 },
        }),

    -- =====================================================================
    -- System 14: Bags — bottom-right above micro menu
    -- =====================================================================
    Entry(SYSTEM_BAGS, nil,
        Anchor("BOTTOMRIGHT", "UIParent", "BOTTOMRIGHT", -15, 60),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 0 },
            { setting = 2, value = 5 },
        }),

    -- =====================================================================
    -- System 15: Status Tracking Bars (XP/Rep/Honor) — bottom-center
    -- Index 1 = primary bar, Index 2 = secondary bar
    -- =====================================================================
    Entry(SYSTEM_STATUS_TRACKING, 1,
        Anchor("BOTTOM", "StatusTrackingBarManager", "BOTTOM", 0, 0),
        {
            { setting = 3, value = 10 },
        }),
    Entry(SYSTEM_STATUS_TRACKING, 2,
        Anchor("BOTTOM", "StatusTrackingBarManager", "BOTTOM", 0, 17),
        {
            { setting = 3, value = 10 },
        }),

    -- =====================================================================
    -- System 16: Durability Frame — top-right below minimap area
    -- =====================================================================
    Entry(SYSTEM_DURABILITY, nil,
        Anchor("TOPRIGHT", "UIParent", "TOPRIGHT", -100, -200),
        {
            { setting = 0, value = 5 },
        }),

    -- =====================================================================
    -- System 17: Timer Bars (Duration Bars) — top-center
    -- =====================================================================
    Entry(SYSTEM_TIMER_BARS, nil,
        Anchor("TOP", "UIParent", "TOP", 0, -100),
        {
            { setting = 0, value = 0 },
        }),

    -- =====================================================================
    -- System 18: Vehicle Seat Indicator — top-right
    -- =====================================================================
    Entry(SYSTEM_VEHICLE_SEAT, nil,
        Anchor("TOPRIGHT", "UIParent", "TOPRIGHT", -10, -180),
        {
            { setting = 0, value = 10 },
        }),

    -- =====================================================================
    -- System 19: Archaeology Bar — top-center
    -- =====================================================================
    Entry(SYSTEM_ARCHAEOLOGY, nil,
        Anchor("TOP", "UIParent", "TOP", 0, -50),
        {
            { setting = 0, value = 0 },
        }),

    -- =====================================================================
    -- System 20: Cooldown Viewer
    -- Index 1 = Essential Cooldowns, Index 2 = Utility Cooldowns
    -- Index 3 = Tracked Buffs (icons), Index 4 = Tracked Buff Bars
    --
    -- B351 (2026-12-05): the three icon rows (1-3) stand centred at x 0 in
    -- one stack, with no y of their own here: Templates.StackCooldownRows
    -- (below) computes each row's y from its IconSize, per layout, at
    -- BuildLayout time. The 0 offsets on rows 1-3 are placeholders.
    -- The buff bars (4) keep their LB-D18 spot: left edge 4 clear of a
    -- centred 40-player raid block, at Healing's height (clear of the
    -- player tooltip). Healing overrides keep only their counts and sizes.
    -- Setting 1 is IconLimit, setting 3 IconSize.
    -- =====================================================================
    Entry(SYSTEM_COOLDOWN_VIEWER, 1, -- Essential Cooldowns
        Anchor("CENTER", "UIParent", "CENTER", 0, 0),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 12 },
            { setting = 2, value = 1 },
            { setting = 3, value = 3 },
            -- IconPadding: effective grid gap is (value - 4); 7 gives the 3px
            -- gap Aurora used to add via a taint-unsafe RefreshLayout hook
            { setting = 4, value = 7 },
            { setting = 5, value = 100 },
            { setting = 6, value = 0 },
            { setting = 8, value = 1 },
            { setting = 9, value = 1 },
            { setting = 10, value = 1 },
        }),
    Entry(SYSTEM_COOLDOWN_VIEWER, 2, -- Utility Cooldowns
        Anchor("CENTER", "UIParent", "CENTER", 0, 0),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 14 },
            { setting = 2, value = 1 },
            { setting = 3, value = 5 },
            { setting = 4, value = 7 },   -- IconPadding (see Essential entry)
            { setting = 5, value = 100 },
            { setting = 6, value = 0 },
            { setting = 8, value = 1 },
            { setting = 9, value = 1 },
            { setting = 10, value = 1 },
        }),
    Entry(SYSTEM_COOLDOWN_VIEWER, 3, -- Tracked Buffs (BuffIcon)
        Anchor("CENTER", "UIParent", "CENTER", 0, 0),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 1 },
            { setting = 2, value = 1 },
            { setting = 3, value = 2 },
            { setting = 4, value = 7 },   -- IconPadding (see Essential entry)
            { setting = 5, value = 100 },
            { setting = 6, value = 0 },
            { setting = 8, value = 1 },
            { setting = 9, value = 1 },
            { setting = 10, value = 1 },
        }),
    Entry(SYSTEM_COOLDOWN_VIEWER, 4, -- Tracked Buff Bars
        Anchor("BOTTOM", "UIParent", "BOTTOM", 458.0, 203.6),
        {
            { setting = 0, value = 1 },
            { setting = 1, value = 1 },
            { setting = 2, value = 0 },
            { setting = 3, value = 5 },
            { setting = 4, value = 0 },
            { setting = 5, value = 100 },
            { setting = 6, value = 0 },
            { setting = 7, value = 0 },
            { setting = 8, value = 1 },
            { setting = 9, value = 1 },
            { setting = 10, value = 1 },
            { setting = 11, value = 100 },
        }),

    -- =====================================================================
    -- System 21: Personal Resource Display (12.0.0) — off-screen (oUF replaces)
    -- =====================================================================
    Entry(SYSTEM_PERSONAL_RESOURCE, nil,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 0, OFF_SCREEN_Y),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 0 },
        }),

    -- =====================================================================
    -- System 22: Encounter Events (12.0.0) — Enum.EditModeEncounterEventsSystemIndices
    -- Index 1 = Timeline ("Boss Abilities")
    -- Index 2 = CriticalWarnings, 3 = MediumWarnings, 4 = NormalWarnings
    --
    -- B150: these were shifted one index. Index 1 carried the Timeline's
    -- settings (vertical) on the critical warning's anchor, TOP 0,-40, so the
    -- timeline hung from the top centre straight down through the HuD, and
    -- every warning sat one slot (40px) lower than Blizzard's. All four now
    -- match Blizzard's Modern preset (EditModePresetLayouts.lua): the timeline
    -- stands left of the HuD with its bottom-right corner at BOTTOM -457,336.
    -- An owner placement pass may still move it; the `encounterEvents`
    -- new-defaults item carries these entries to existing layouts.
    -- =====================================================================
    Entry(SYSTEM_ENCOUNTER_EVENTS, 1,
        Anchor("BOTTOMRIGHT", "UIParent", "BOTTOM", -457, 336),
        {
            { setting = 0, value = 1 },    -- Orientation = Vertical
            { setting = 1, value = 1 },    -- IconDirection = Right
            { setting = 2, value = 0 },    -- ShowSpellName
            { setting = 3, value = 5 },    -- IconSize
            { setting = 4, value = 5 },    -- OverallSize
            { setting = 5, value = 0 },    -- BackgroundTransparency
            { setting = 6, value = 50 },   -- Transparency
            { setting = 7, value = 1 },    -- Visibility = InEncounter
            { setting = 8, value = 2 },    -- TooltipAnchor = Cursor
            { setting = 9, value = 1 },    -- ShowTimer
            { setting = 10, value = 0 },   -- ViewType = Timeline
            { setting = 11, value = 0 },   -- FlipHorizontally
            { setting = 12, value = 50 },  -- BarWidth
            { setting = 13, value = 2 },   -- Padding
        }),
    Entry(SYSTEM_ENCOUNTER_EVENTS, 2,
        Anchor("TOP", "UIParent", "TOP", 0, -40),
        {
            { setting = 3, value = 5 },
            { setting = 4, value = 5 },
            { setting = 6, value = 50 },
            { setting = 7, value = 0 },
            { setting = 8, value = 2 },
        }),
    Entry(SYSTEM_ENCOUNTER_EVENTS, 3,
        Anchor("TOP", "UIParent", "TOP", 0, -90),
        {
            { setting = 3, value = 5 },
            { setting = 4, value = 5 },
            { setting = 6, value = 50 },
            { setting = 7, value = 0 },
            { setting = 8, value = 2 },
        }),
    Entry(SYSTEM_ENCOUNTER_EVENTS, 4,
        Anchor("TOP", "UIParent", "TOP", 0, -130),
        {
            { setting = 3, value = 5 },
            { setting = 4, value = 5 },
            { setting = 6, value = 50 },
            { setting = 7, value = 0 },
            { setting = 8, value = 2 },
        }),

    -- =====================================================================
    -- System 23: Damage Meter (12.0.0) — beside bar 6, bottom right of centre
    -- B386 (owner 2026-12-12): just right of bar 6 (the Naga bar) when bar 6
    -- is on, in bar 6's place when it is off; with RealUI_ActionBars off,
    -- just right of Blizzard's main bar on retail (owner 2026-12-13). It used to stand at
    -- BOTTOMRIGHT -10, 250, inside the objective tracker's column and over
    -- the side bars. The anchor is COMPUTED at BuildLayout time
    -- (Templates.PlaceDamageMeter, from bar 6's automatic spot), which always
    -- overwrites this one; it is only what a reader of Templates.base sees:
    -- bar 6's shipped place (off, beside 368-wide centre bars) above a
    -- 16-high Infobar. Settings: FrameWidth 100 and FrameHeight 20
    -- are 300 x 140 (sliders from 200 and 120).
    -- =====================================================================
    Entry(SYSTEM_DAMAGE_METER, nil,
        Anchor("BOTTOMLEFT", "UIParent", "BOTTOM", 197, 20),
        {
            { setting = 0, value = 0 },
            { setting = 1, value = 0 },
            { setting = 2, value = 1 },
            { setting = 3, value = 100 },
            { setting = 4, value = 20 },
            { setting = 5, value = 2 },
            { setting = 6, value = 50 },
            { setting = 8, value = 1 },
            { setting = 9, value = 1 },
            { setting = 10, value = 1 },
            { setting = 11, value = 5 },
            { setting = 12, value = 50 },
        }),

    -- =====================================================================
    -- System 24: Raid Warning (12.1.0) — center, above the HuD
    -- Position migrated from FrameMover's "Raid Alerts" entry (CENTER 0,214);
    -- Enum.EditModeRaidWarningSetting has no members, so no settings.
    -- =====================================================================
    Entry(SYSTEM_RAID_WARNING, nil,
        Anchor("CENTER", "UIParent", "CENTER", 0, 214),
        {}),

    -- =====================================================================
    -- System 27: Group Finder, the LFG queue eye (12.1.7) — the minimap's
    -- inner corner, where MinimapAdv used to dock it (B29). Retail's default
    -- anchors it to the micro menu, which RealUI parks. Size 0 = 50%.
    -- Forever's default is a distance from the map's middle that Edit Mode's
    -- Size scales, and RealUI's square map does not follow it (B451).
    -- =====================================================================
    Entry(SYSTEM_GROUP_FINDER, nil,
        Anchor("BOTTOMRIGHT", "Minimap", "BOTTOMRIGHT", 2, 2),
        {
            { setting = 0, value = 0 },
        }),
}

---------------------------------------------------------------------------
-- Role Overrides
-- Keyed by composite key: "system_systemIndex" (systemIndex = "nil" if nil)
-- Each override is a COMPLETE system entry that replaces the base entry.
---------------------------------------------------------------------------
Templates.overrides = {}

-- DPS/Tank ("dpstank") has no overrides: it is the base (LB-D18, 2026-11-22;
-- its party and raid override moved into the base, layout-blueprint 7.6).
-- BuildLayout skips the merge for a role with no table.

-- Healing overrides: only what the role needs (LB-D18, 2026-11-22). The
-- extra abilities box (5_nil) and the talking head (7_nil) take the base's
-- spot on both layouts; party/raid frames (3_4, 3_5) match base.
Templates.overrides.healing = {
    -- Encounter bar: beside the bottom bars on Healing, kept different from
    -- DPS/Tank's spot under the player frame by the owner (LB-D18).
    ["4_nil"] = Entry(SYSTEM_ENCOUNTER_BAR, nil,
        Anchor("BOTTOM", "UIParent", "BOTTOM", -337.72973632812, 137.04301452637),
        {}),
    -- External Defensives: the base's position (LB-D18), smaller icons on
    -- Healing: setting 5 is IconSize, 3 here against the base's 4.
    ["6_3"] = Entry(SYSTEM_AURA_FRAME, 3,
        Anchor("TOPLEFT", "UIParent", "TOPLEFT", 664.12640380859, -696.42596435547),
        {
            { setting = 0, value = 1 },
            { setting = 1, value = 1 },
            { setting = 2, value = 0 },
            { setting = 3, value = 10 },
            { setting = 5, value = 3 },    -- IconSize (base 4)
            { setting = 6, value = 5 },
            { setting = 8, value = 0 },
            { setting = 9, value = 100 },
        }),
    -- Cooldown Viewer (idx=1), Essential: the base's centred stack (B351, y
    -- computed by StackCooldownRows; 0 is a placeholder), 20-icon limit kept
    -- on Healing.
    ["20_1"] = Entry(SYSTEM_COOLDOWN_VIEWER, 1,
        Anchor("CENTER", "UIParent", "CENTER", 0, 0),
        {
            { setting = 0, value = 0 },    -- Orientation = Horizontal
            { setting = 1, value = 20 },   -- IconLimit
            { setting = 2, value = 1 },    -- IconDirection = Right
            { setting = 3, value = 3 },    -- IconSize
            { setting = 4, value = 7 },    -- IconPadding (gap = value - 4; see Essential entry)
            { setting = 5, value = 100 },  -- Opacity
            { setting = 6, value = 0 },
            { setting = 8, value = 1 },    -- HideWhenInactive
            { setting = 9, value = 1 },    -- ShowTimer
            { setting = 10, value = 1 },   -- ShowTooltips
        }),
    -- Cooldown Viewer (idx=2), Utility: the base's centred stack (B351, y
    -- computed; IconSize 4 makes this row 27 high, so Essential above it
    -- stands 3 lower than on the base), Healing keeps its 20-icon limit and
    -- IconSize 4 (base 14 and 5).
    ["20_2"] = Entry(SYSTEM_COOLDOWN_VIEWER, 2,
        Anchor("CENTER", "UIParent", "CENTER", 0, 0),
        {
            { setting = 0, value = 0 },    -- Orientation = Horizontal
            { setting = 1, value = 20 },   -- IconLimit
            { setting = 2, value = 1 },    -- IconDirection = Right
            { setting = 3, value = 4 },    -- IconSize
            { setting = 4, value = 7 },    -- IconPadding (gap = value - 4; see Essential entry)
            { setting = 5, value = 100 },  -- Opacity
            { setting = 6, value = 0 },
            { setting = 8, value = 1 },    -- HideWhenInactive
            { setting = 9, value = 1 },    -- ShowTimer
            { setting = 10, value = 1 },   -- ShowTooltips
        }),
    -- Cooldown Viewer (idx=3), Tracked Buffs: no override; the base's centred
    -- spot (the stack's bottom row) and settings on both layouts.
    -- Cooldown Viewer (idx=4), Tracked Buff Bars: the base's spot (LB-D18),
    -- smaller icons kept on Healing (IconSize 3, base 5).
    ["20_4"] = Entry(SYSTEM_COOLDOWN_VIEWER, 4,
        Anchor("BOTTOM", "UIParent", "BOTTOM", 458.0, 203.6),
        {
            { setting = 0, value = 1 },    -- Mode = Bars
            { setting = 1, value = 1 },
            { setting = 2, value = 0 },
            { setting = 3, value = 3 },    -- IconSize
            { setting = 4, value = 0 },    -- Padding
            { setting = 5, value = 100 },  -- Opacity
            { setting = 6, value = 0 },
            { setting = 7, value = 0 },
            { setting = 8, value = 1 },    -- HideWhenInactive
            { setting = 9, value = 1 },    -- ShowTimer
            { setting = 10, value = 1 },   -- ShowTooltips
            { setting = 11, value = 100 }, -- BarWidthScale
        }),
}

---------------------------------------------------------------------------
-- Display Adjustments
-- Per-display-preset offset DELTAS applied to anchorInfo.offsetX/offsetY.
-- Keyed by composite key: "system_systemIndex"
-- Values: { offsetX = delta, offsetY = delta }
---------------------------------------------------------------------------
Templates.displayAdjustments = {
    -- Standard: no adjustments (reference baseline)
    standard = {},

    -- Laptop: tighter spacing, elements pulled inward
    laptop = {
        -- Objective tracker: vertical tightening only. offsetX was +5, which
        -- pulled it back to -31 against a side-bar column that ends at -30 —
        -- a 1px gap, and the overlap again on any enlarged button size. The
        -- bars are the same width on a laptop as anywhere else, so this axis
        -- has nothing to reclaim (B116, 2026-08-24).
        ["12_nil"] = { offsetX = 0, offsetY = 20 },
        -- Chat frame tighter to corner
        ["8_nil"]  = { offsetX = -5, offsetY = -5 },
        -- Buffs tighter
        ["6_1"]    = { offsetX = 10, offsetY = 5 },
        ["6_2"]    = { offsetX = 10, offsetY = 5 },
        -- Micro menu tighter
        ["13_nil"] = { offsetX = 5, offsetY = 0 },
    },

    -- High-res: slightly wider spacing
    highres = {
        -- Objective tracker slightly more inward
        ["12_nil"] = { offsetX = -10, offsetY = 0 },
        -- Buffs slightly more inward
        ["6_1"]    = { offsetX = -10, offsetY = 0 },
        ["6_2"]    = { offsetX = -10, offsetY = 0 },
    },

    -- 4K Desk: scaled positions for high pixel density
    ["4k_desk"] = {
        -- No objective tracker (12_nil, was -15,-10) or chat (8_nil, was
        -- +5,+5) delta: both sit where LB-D18 puts them on this preset, the
        -- owner's daily one (LB-D21, 2026-11-23; layout-blueprint 7.12).
        -- Buffs offset
        ["6_1"]    = { offsetX = -15, offsetY = -5 },
        ["6_2"]    = { offsetX = -15, offsetY = -5 },
        -- Micro menu offset
        ["13_nil"] = { offsetX = -5, offsetY = 5 },
        -- Bags offset
        ["14_nil"] = { offsetX = -5, offsetY = 5 },
    },

    -- 4K Theater: similar to 4K desk with additional scaling
    ["4k_theater"] = {
        ["12_nil"] = { offsetX = -15, offsetY = -10 },
        ["8_nil"]  = { offsetX = 5, offsetY = 5 },
        ["6_1"]    = { offsetX = -15, offsetY = -5 },
        ["6_2"]    = { offsetX = -15, offsetY = -5 },
        ["13_nil"] = { offsetX = -5, offsetY = 5 },
        ["14_nil"] = { offsetX = -5, offsetY = 5 },
    },

    -- Ultrawide: wider chat, objective tracker offset, minimap adjusted
    ultrawide = {
        -- Chat frame: wider offset from left edge (more room on ultrawide)
        ["8_nil"]  = { offsetX = 20, offsetY = 0 },
        -- Objective tracker: pushed further right for aspect ratio
        ["12_nil"] = { offsetX = -30, offsetY = 0 },
        -- Buffs: adjusted for wider aspect ratio
        ["6_1"]    = { offsetX = -30, offsetY = 0 },
        ["6_2"]    = { offsetX = -30, offsetY = 0 },
        -- No damage meter (23_nil) delta since B386: it stands beside bar 6,
        -- from the bottom centre, and the old -30 (written for a
        -- BOTTOMRIGHT anchor) would push it into bar 6.
    },
}

---------------------------------------------------------------------------
-- Utility: Composite Key
---------------------------------------------------------------------------
local function CompositeKey(system, systemIndex)
    return system .. "_" .. tostring(systemIndex or "nil")
end

---------------------------------------------------------------------------
-- Utility: DeepCopy
-- Recursively clones a table. Handles nested tables.
---------------------------------------------------------------------------
--- Removes every entry for one EditMode system from a built layout.
function Templates.StripSystem(layout, system)
    for i = #layout, 1, -1 do
        if layout[i].system == system then
            table.remove(layout, i)
        end
    end
end

--- Appends Blizzard's own Modern-preset entries for one system, read from
-- EDIT_MODE_MODERN_SYSTEM_MAP (Blizzard_EditMode; loaded on every
-- retail-family client including WoW Forever, with per-game constants).
-- A system merely *omitted* from a layout is not reset by EditMode: it keeps
-- whatever the previously active layout left it with (seen 2026-09-22 on
-- Forever, where the main bar stayed hidden after the entries were dropped),
-- so "leave it to Blizzard" has to be written out explicitly.
-- Map shape: indexed systems nest `[systemIndex] = { settings, anchorInfo }`;
-- singletons (MicroMenu, Bags) hold `{ settings, anchorInfo }` directly.
-- @return boolean  true if the map was available and entries were added
local function AppendPresetEntry(layout, system, systemIndex, info)
    local settings = {}
    for setting, value in pairs(info.settings or {}) do
        settings[#settings + 1] = { setting = setting, value = value }
    end
    local a = info.anchorInfo or {}
    layout[#layout + 1] = Entry(system, systemIndex,
        Anchor(a.point, a.relativeTo, a.relativePoint, a.offsetX, a.offsetY),
        settings, true)
end
function Templates.AppendBlizzardDefaults(layout, system)
    local map = _G.EDIT_MODE_MODERN_SYSTEM_MAP
    local entries = map and map[system]
    if not entries then
        return false
    end
    if entries.anchorInfo or entries.settings then
        AppendPresetEntry(layout, system, nil, entries)
    else
        for systemIndex, info in pairs(entries) do
            AppendPresetEntry(layout, system, systemIndex, info)
        end
    end
    return true
end

--- The systems RealUI_ActionBars replaces or parks, and that Blizzard anchors
-- to one another: on Camelot the main bar hangs off MicroMenuContainer, the
-- bags off the micro menu, the end caps off the main bar. Handing only the
-- action bars back to Blizzard leaves them anchored to frames RealUI moved,
-- which is how the main bar ended up at the top of the screen, mirrored, on
-- Forever (2026-09-22). The cluster goes back as a whole or not at all.
Templates.BLIZZARD_BAR_CLUSTER = {
    SYSTEM_ACTION_BAR,
    SYSTEM_MICRO_MENU,
    SYSTEM_BAGS,
    SYSTEM_STATUS_TRACKING,
    SYSTEM_MAIN_BAR_END_CAP, -- no template entry, but the map has one
}
Templates.SYSTEM_ACTION_BAR = SYSTEM_ACTION_BAR
Templates.SYSTEM_MAIN_BAR_END_CAP = SYSTEM_MAIN_BAR_END_CAP -- B318: the end cap goes with bar 1
Templates.SYSTEM_ENCOUNTER_EVENTS = SYSTEM_ENCOUNTER_EVENTS
-- The one shared change (layout-blueprint 7.2, hud-tooltip 5.1, 2026-11-24):
-- the systems the 4.3.0 new-defaults items write through
-- EditModeManager:ResetSystemToTemplate / IsSystemAtTemplate / IsSystemAtAnchor.
-- `editModeLayouts` writes 3_4, 3_5, 5_nil, 6_3, 7_nil, 8_nil, 12_nil and
-- 20_1 to 20_4 (with index lists for 3, 6 and 20). The HUD tooltip's 11_nil
-- is placed by the template and written by no item. The 4.3.3 `damageMeter`
-- item writes 23_nil (B386).
Templates.SYSTEM_UNIT_FRAME = SYSTEM_UNIT_FRAME
Templates.SYSTEM_EXTRA_ABILITIES = SYSTEM_EXTRA_ABILITIES
Templates.SYSTEM_AURA_FRAME = SYSTEM_AURA_FRAME
Templates.SYSTEM_TALKING_HEAD = SYSTEM_TALKING_HEAD
Templates.SYSTEM_CHAT_FRAME = SYSTEM_CHAT_FRAME
Templates.SYSTEM_HUD_TOOLTIP = SYSTEM_HUD_TOOLTIP
Templates.SYSTEM_OBJECTIVE_TRACKER = SYSTEM_OBJECTIVE_TRACKER
Templates.SYSTEM_COOLDOWN_VIEWER = SYSTEM_COOLDOWN_VIEWER
Templates.SYSTEM_GROUP_FINDER = SYSTEM_GROUP_FINDER
Templates.SYSTEM_DAMAGE_METER = SYSTEM_DAMAGE_METER

function Templates.DeepCopy(orig)
    if type(orig) ~= "table" then
        return orig
    end
    local copy = {}
    for k, v in pairs(orig) do
        if type(v) == "table" then
            copy[k] = Templates.DeepCopy(v)
        else
            copy[k] = v
        end
    end
    return copy
end

---------------------------------------------------------------------------
-- Utility: MergeOverrides
-- Overrides are keyed by composite key (system_systemIndex).
-- Each override performs a WHOLE-ENTRY replacement of the matching system
-- entry in the layout array.
-- @param layout table  Array of system entries (modified in place)
-- @param overrides table  Keyed by composite key, values are complete entries
---------------------------------------------------------------------------
function Templates.MergeOverrides(layout, overrides)
    if not overrides then return layout end

    for i, entry in ipairs(layout) do
        local key = CompositeKey(entry.system, entry.systemIndex)
        if overrides[key] then
            -- Whole-entry replacement: deep copy the override into the layout
            layout[i] = Templates.DeepCopy(overrides[key])
        end
    end

    return layout
end

---------------------------------------------------------------------------
-- Utility: StackCooldownRows (B351, 2026-12-05)
--
-- The Cooldown Manager's three icon rows stand in one centred stack, built
-- upward from a fixed bottom (the Tracked Buffs row's bottom edge, the
-- owner's spot) with one gap between rows, each row as high as its icons.
-- Not from the top action bar: at Center 4 the linked raid and party block
-- sits on the top bar (owner).
--
-- A row's height is Blizzard's icon height for that row times its IconSize
-- scale: CooldownViewer.xml sizes the item templates 50 (Essential), 30
-- (Utility) and 40 (BuffIcon), and the IconSize setting stores a slider step
-- (50% plus 10% per step; EditModeSettingDisplayInfo.lua ConvertValueDefault).
-- EditModeSystemTemplates.lua only stores that percentage as the viewer's
-- `iconScale` (value / 100); CooldownViewer.lua applies it with SetScale on
-- each icon, and the viewer frame itself stays at scale 1, so the row is as
-- high as its scaled icons. Read per
-- layout from the entry's own setting, so Healing's smaller Utility row
-- (IconSize 4, 27 high) lowers Essential with it and a later IconSize change
-- keeps the gaps. Assumes one row of icons per viewer (a row that wraps
-- grows both ways from its centre).
--
-- @param layout table  Array of system entries (modified in place)
---------------------------------------------------------------------------
local CDM_STACK_BOTTOM = -250.87  -- BuffIcon's bottom edge, from the screen centre
local CDM_ROW_GAP = 3.5
local CDM_SETTING_ICON_SIZE = 3   -- Enum.EditModeCooldownViewerSetting.IconSize
local CDM_ICON_SIZE_DEFAULT = 5   -- the 100% step, Blizzard's default
local CDM_ROW_HEIGHT = { [1] = 50, [2] = 30, [3] = 40 }  -- by systemIndex
local CDM_STACK_ORDER = { 3, 2, 1 }  -- bottom to top: BuffIcon, Utility, Essential

local function CooldownRowHeight(entry)
    local step = CDM_ICON_SIZE_DEFAULT
    for _, setting in ipairs(entry.settings or {}) do
        if setting.setting == CDM_SETTING_ICON_SIZE then
            step = setting.value
            break
        end
    end
    return CDM_ROW_HEIGHT[entry.systemIndex] * (0.5 + 0.1 * step)
end

function Templates.StackCooldownRows(layout)
    local rows = {}
    for _, entry in ipairs(layout) do
        if entry.system == SYSTEM_COOLDOWN_VIEWER and CDM_ROW_HEIGHT[entry.systemIndex] then
            rows[entry.systemIndex] = entry
        end
    end

    local bottom = CDM_STACK_BOTTOM
    for _, systemIndex in ipairs(CDM_STACK_ORDER) do
        local entry = rows[systemIndex]
        if entry and entry.anchorInfo then
            local height = CooldownRowHeight(entry)
            entry.anchorInfo.offsetX = 0
            entry.anchorInfo.offsetY = bottom + height / 2
            bottom = bottom + height + CDM_ROW_GAP
        end
    end

    return layout
end

-- The base carries the computed spots too, so what reads Templates.base
-- directly (RealUI_Dev's EditModeDump) compares against real numbers.
Templates.StackCooldownRows(Templates.base)

---------------------------------------------------------------------------
-- Utility: PlaceDamageMeter (B386, 2026-12-13)
--
-- Blizzard's damage meter (system 23) stands just right of bar 6 when bar 6
-- is on and in bar 6's place when it is off (owner 2026-12-12), its bottom
-- level with the bottom bars' frames while the Vertical slider has not
-- raised them: BOTTOMLEFT against UIParent's BOTTOM, so it grows right and
-- up, away from bar 6 and the centre bars.
--
-- Bar 6 is RealUI_ActionBars' own bar and its automatic spot moves (centre
-- bar width, a right stance column, B350), while Edit Mode saves a fixed
-- anchor. The spot is therefore read here, when the layout is built, from
-- RealUI_ActionBars' AB:GetNagaSpot: the AUTOMATIC spot, also for a bar 6
-- the player dragged away (owner 2026-12-13). y is the Infobar's height
-- under the stored scale settings (GetSettledModdedHeight, as the chat's y,
-- B295) plus the bars' frame gap, so the same number on both layouts and
-- before and after a pending scale change's reload. Nothing follows bar 6
-- at run time (the design review: Edit Mode owns system 23 and re-applies
-- its saved anchor; an addon SetPoint on a system frame is tainted). Bar 6
-- turned on later, or stepping past a stance column later, can cover the
-- meter until the `damageMeter` new-defaults item is applied again;
-- IsSystemAtTemplate then reads it off.
--
-- Known limit: both RealUI layouts are built from the current character's
-- bars profile, and Edit Mode layouts are account-wide.
--
-- Before the bars' first layout pass, and after a profile switch until the
-- next one (no spot), the shipped arithmetic stands in: bar 6's place beside
-- 368-wide centre bars (184 + 13 = 197), on or off as its record says, 89
-- wide (3 x 27 + 2 x 4); a reshaped or rescaled bar 6 is not read then.
--
-- With RealUI_ActionBars off: beside Blizzard's main bar, see
-- BesideBlizzardMainBar below.
--
-- @param layout table  Array of system entries (modified in place)
-- @param barsActive boolean  RealUI_ActionBars replaces Blizzard's bars
---------------------------------------------------------------------------
local METER_GAP = 13             -- RealUI_ActionBars NAGA_GAP: bar 6 to its neighbours
local NAGA_SHIPPED_LEFT = 197    -- 368 / 2 + 13
local NAGA_SHIPPED_WIDTH = 89    -- 3 columns of 27 with a 4 frame gap
local BAR_FRAME_GAP = 4          -- padding 2 + two 1px borders, above the Infobar
--[[ With RealUI_ActionBars off, Blizzard's own bars stand where bar 6 would
     (owner 2026-12-13): on retail the meter goes just right of Blizzard's
     main bar, the same 13 from it, bottom aligned with it; on WoW Forever,
     where Blizzard's bar hangs off the micro menu at the bottom right, and
     whenever that bar is not a one-row bar at UIParent's BOTTOM, it keeps
     its old spot (METER_WITHOUT_BARS). The ultrawide preset's -30 for
     23_nil went with B386, so on ultrawide that old spot is now -10, not
     -40.

     The main bar is read from Blizzard's Modern map
     (EDIT_MODE_MODERN_SYSTEM_MAP), which is what BuildLayout writes for it
     in this case (step 3b, Templates.AppendBlizzardDefaults): its anchor and
     its settings. Width: NumIcons buttons of 45 (ActionButtonTemplate.xml)
     with IconPadding between them, times IconSize (a slider step, 50% plus
     10% per step, ConvertValueDefault). Retail's Modern bar: BOTTOM 0, 45,
     12 x 45 + 11 x 2 = 562, right edge 281. Its art (HideBarArt 0) adds the
     right end cap: 104.5 wide, its left edge 8 inside the bar's right edge
     (MainMenuBarEndCaps.xml), so 96.5 more. The meter's left edge:
     281 + 96.5 + 13 = 390.5, y 45.

     Known limits (diff review): the meter then reaches x 690.5, so on a
     UIParent narrower than about 1850 it can meet Blizzard's bags above the
     micro menu in the bottom-right corner (MicroButtonAndBagsBar, 232 x 80
     at BOTTOMRIGHT -6, 6). And it assumes Blizzard's bar is shown: in a
     Bartender4 stand-down that bar is hidden and the spot is beside
     nothing in particular. ]]
local METER_WITHOUT_BARS = { point = "BOTTOMRIGHT", relativePoint = "BOTTOMRIGHT", x = -10, y = 250 }
local BLIZZARD_MAIN_BAR_INDEX = 1     -- Enum.EditModeActionBarSystemIndices.MainBar
local BLIZZARD_BUTTON_SIZE = 45
local BLIZZARD_END_CAP_REACH = 104.5 - 8
-- Enum.EditModeActionBarSetting
local AB_SETTING_NUM_ROWS, AB_SETTING_NUM_ICONS = 1, 2
local AB_SETTING_ICON_SIZE, AB_SETTING_ICON_PADDING = 3, 4
local AB_SETTING_HIDE_BAR_ART = 6

-- The meter's left edge and bottom beside Blizzard's Modern main bar, or nil
-- when that bar is not where this reads it (Forever, another anchor, rows).
local function BesideBlizzardMainBar()
    if RealUI.isForever then return nil end
    local map = _G.EDIT_MODE_MODERN_SYSTEM_MAP
    local bars = map and map[SYSTEM_ACTION_BAR]
    local main = bars and bars[BLIZZARD_MAIN_BAR_INDEX]
    local a, s = main and main.anchorInfo, main and main.settings
    if not (a and s and a.point == "BOTTOM" and a.relativePoint == "BOTTOM"
            and (a.relativeTo == nil or a.relativeTo == "UIParent")
            and (s[AB_SETTING_NUM_ROWS] or 1) == 1) then
        return nil
    end
    local icons = s[AB_SETTING_NUM_ICONS] or 12
    local padding = s[AB_SETTING_ICON_PADDING] or 2
    local scale = (50 + 10 * (s[AB_SETTING_ICON_SIZE] or 5)) / 100
    local right = (a.offsetX or 0) + (icons * BLIZZARD_BUTTON_SIZE + (icons - 1) * padding) * scale / 2
    if (s[AB_SETTING_HIDE_BAR_ART] or 0) == 0 then
        right = right + BLIZZARD_END_CAP_REACH * scale
    end
    return right + METER_GAP, a.offsetY or 0
end

local function GetActionBarsAddon()
    local AceAddon = _G.LibStub and _G.LibStub("AceAddon-3.0", true)
    return AceAddon and AceAddon:GetAddon("RealUIActionBars", true)
end

-- The meter's y: the settled Infobar height plus the bars' frame gap.
local function MeterBottom()
    local bottom = RealUI.GetSettledModdedHeight and RealUI.GetSettledModdedHeight(16)
    if not bottom then
        bottom = RealUI.Scale and RealUI.Scale.Value and RealUI.Scale.Value(16) or 16
    end
    return bottom + BAR_FRAME_GAP
end

-- The fallback: bar 6's shipped spot, on or off as its record says.
local function ShippedNagaSpot(AB)
    local db = AB and AB.dbActionBars and AB.dbActionBars.profile
    local naga = db and db.actionbars and db.actionbars[6]
    local enabled = naga and naga.enabled and true or false
    return NAGA_SHIPPED_LEFT, NAGA_SHIPPED_LEFT + NAGA_SHIPPED_WIDTH, enabled
end

function Templates.PlaceDamageMeter(layout, barsActive)
    local anchor
    for _, entry in ipairs(layout) do
        if entry.system == SYSTEM_DAMAGE_METER then
            anchor = entry.anchorInfo
            break
        end
    end
    if not anchor then return layout end

    if not barsActive then
        local x, y = BesideBlizzardMainBar()
        anchor.relativeTo = "UIParent"
        if x then
            anchor.point = "BOTTOMLEFT"
            anchor.relativePoint = "BOTTOM"
            anchor.offsetX = x
            anchor.offsetY = y
        else
            anchor.point = METER_WITHOUT_BARS.point
            anchor.relativePoint = METER_WITHOUT_BARS.relativePoint
            anchor.offsetX = METER_WITHOUT_BARS.x
            anchor.offsetY = METER_WITHOUT_BARS.y
        end
        return layout
    end

    local AB = GetActionBarsAddon()
    local left, right, enabled
    if AB and AB.GetNagaSpot then
        left, right, enabled = AB:GetNagaSpot()
    end
    if not left then
        left, right, enabled = ShippedNagaSpot(AB)
    end

    anchor.point = "BOTTOMLEFT"
    anchor.relativeTo = "UIParent"
    anchor.relativePoint = "BOTTOM"
    anchor.offsetX = enabled and (right + METER_GAP) or left
    anchor.offsetY = MeterBottom()
    return layout
end

---------------------------------------------------------------------------
-- Utility: PlaceMinimap (B280)
-- Where Edit Mode places the map, a layout built from the template starts
-- with the map at RealUI's default spot, at the Size nearest to its default
-- size: what the carry-over gives for a new account's position record. Any
-- other account keeps the base entry.
--
-- @param layout table  Array of system entries (modified in place)
---------------------------------------------------------------------------
function Templates.PlaceMinimap(layout)
    local MinimapAdv = RealUI:GetModule("MinimapAdv", true)
    if not (MinimapAdv and MinimapAdv:IsEditModePlaced()) then return layout end

    local Placement = MinimapAdv.Placement
    local point, x, y, sizeValue = Placement.CarryOver(Placement.DEFAULT_RECORD, 1, RealUI.isForever)
    for _, entry in ipairs(layout) do
        if entry.system == SYSTEM_MINIMAP then
            entry.anchorInfo = Anchor(point, "UIParent", point, x, y)
            for _, setting in ipairs(entry.settings) do
                if setting.setting == 2 then -- Size
                    setting.value = sizeValue
                end
            end
            break
        end
    end

    return layout
end

---------------------------------------------------------------------------
-- Utility: ApplyComputedAnchors (B126)
--
-- Some anchors cannot be constants in `Templates.base` because they depend on
-- runtime state (the chat's y; the damage meter beside bar 6, B386). They
-- are written here instead, at BuildLayout time, so the template stays the
-- single definition and no exported number can quietly disagree with the
-- code that places the same frame.
--
-- Must run BEFORE ApplyDisplayAdjustments — those are deltas added on top, and
-- computing afterwards would discard them.
--
-- Chat (system 8): `RealUI.GetChatYOffset` reads the live Infobar height, so
-- a fixed y means different placements at different resolutions (the same y
-- on both roles since LB-D18). Falls back to leaving the placeholder alone
-- if the helper is somehow unavailable, which is better than writing a 0 that
-- would put chat on the screen edge.
--
-- @param layout table  Array of system entries (modified in place)
-- @param role string  "dpstank" or "healing"
-- @param barsActive boolean  RealUI_ActionBars replaces Blizzard's bars
--   (EditModeManager's RealUIActionBarsActive)
---------------------------------------------------------------------------
function Templates.ApplyComputedAnchors(layout, role, barsActive)
    -- B351: the Cooldown Manager stack, from this layout's own IconSizes
    -- (after the role overrides are merged). Pure data, so it never waits
    -- on the chat helper below.
    Templates.StackCooldownRows(layout)
    -- B386: the damage meter beside bar 6. Before the chat helper's early
    -- returns, which must not skip it.
    Templates.PlaceDamageMeter(layout, barsActive)
    -- B280: the minimap's default spot, before those returns too.
    Templates.PlaceMinimap(layout)

    if not RealUI.GetChatYOffset then return layout end

    local chatY = RealUI.GetChatYOffset(role == "healing" and 2 or 1)
    if not chatY then return layout end

    for _, entry in ipairs(layout) do
        if entry.system == SYSTEM_CHAT_FRAME and entry.anchorInfo then
            entry.anchorInfo.offsetX = CHAT_X
            entry.anchorInfo.offsetY = chatY
            break
        end
    end

    return layout
end

---------------------------------------------------------------------------
-- Utility: ApplyDisplayAdjustments
-- Adjustments are offset DELTAS keyed by composite key.
-- Adds delta values to existing anchorInfo.offsetX and anchorInfo.offsetY.
-- @param layout table  Array of system entries (modified in place)
-- @param adjustments table  Keyed by composite key, values are {offsetX, offsetY}
---------------------------------------------------------------------------
function Templates.ApplyDisplayAdjustments(layout, adjustments)
    if not adjustments then return layout end

    for _, entry in ipairs(layout) do
        local key = CompositeKey(entry.system, entry.systemIndex)
        local adj = adjustments[key]
        if adj and entry.anchorInfo then
            if adj.offsetX then
                entry.anchorInfo.offsetX = (entry.anchorInfo.offsetX or 0) + adj.offsetX
            end
            if adj.offsetY then
                entry.anchorInfo.offsetY = (entry.anchorInfo.offsetY or 0) + adj.offsetY
            end
        end
    end

    return layout
end
