local _, private = ...

-- Lua Globals --
-- luacheck: globals next ipairs tonumber

-- B47: one-time "apply new defaults" nudge. WoW only applies defaults to
-- settings the user has never touched, so testers carrying profiles from
-- earlier 4.0 betas (or 3.4.x) never see changed defaults. This popup lists
-- the defaults that changed since 3.4.0, each selectable, and applies only
-- what the user ticks. Auto-shows once per character when at least one
-- detectable item is off-default; `/realui newdefaults` reopens it anytime.

local RealUI = private.RealUI
local debug = RealUI.GetDebug("NewDefaults")

local NewDefaults = {}
RealUI.NewDefaults = NewDefaults

-- Each item: label, desc, changed (the release, "4.2.9"), needsReload, available(),
-- isApplied() -> true/false/nil, apply() -> nil. Items whose modules/frames are
-- missing are shown disabled. available() may return false plus a reason
-- string when the component is there but the item does not apply to this
-- setup; the dialog shows the reason instead of "component not loaded". A
-- third return `true` says that "no" is final for this profile or account (a
-- dragged block, both bar heights moved, WoW Forever): the 4.3.0 round counts
-- such an item as settled (MarksRound). Without it the round waits for a
-- character where the item can be read (review of group 11, finding 3).
--
-- isApplied's three states are distinct and the dialog renders each differently
-- (B126): true = already applied, false = off-default and pre-ticked, nil = the
-- current value could not be read, shown unticked and labelled. nil used to
-- render as a ticked item, indistinguishable from a real finding.
--
-- `installApply` marks an item the install wizard applies itself, so a
-- freshly-wizarded character has nothing left to be nudged about. Its value is
-- the item's install scope (layout-blueprint X9, task 9.5):
--   true       every wizard completion; for per-character items (the bags).
--   "account"  a first-time account's completion only; for an item that
--              changes a shared setting. A later character's wizard, and a
--              `/realui setup` re-run, never apply it: the dialog offers it.
--              Its apply must be safe on a fresh account. The dialog labels
--              the item "Applies to all characters on this account."
--
-- `round = "4.3.0"` puts an item in the 4.3.0 round (task 9.6): shown by
-- itself once per account, see ROUND_43_REQUIRED and NewDefaults:IsRoundDue.
--
-- `editModeItem = true` marks an item that writes the account's Edit Mode
-- layouts (HT-D9 a): an automatic showing does not offer it to a character on
-- per-character Edit Mode layouts (IsOffered).
--
-- `scope = "account"` gives an item the account line without making the
-- wizard apply it (the `chat` item, task 11.3a; `installApply = "account"`
-- implies it). `autoOffer = false` keeps an item out of every automatic
-- showing: shown with its state, never pre-ticked or counted; `/realui
-- newdefaults` offers it as usual (IsOffered).
--
-- B102: the keys whose calculated defaults used to carry the HuD size offset
-- twice. See Core/Positioners.lua.
local B102_KEYS = { "ActionBarsY", "CastBarPlayerY", "CastBarTargetY" }

-- The aura rows (RealUI_Auras, spec aura-setup-review). The two aura items
-- are available only while RealUI_Auras is active: loaded, enabled, the HuD's
-- UnitFrames module on and its frames spawned.
local AURA_SIZE_ROWS = { "playerBuffs", "targetBuffs", "targetDebuffs" }

local function AuraRowsAvailable()
    local Auras = _G.RealUI_Auras
    if not (Auras and Auras.IsActive and Auras.Rows) then
        return false, "RealUI_Auras is not loaded"
    end
    if not Auras:IsActive() then
        return false, "RealUI_Auras is not active (the HuD unit frames are off)"
    end
    return true
end

-- The live settings table of a row in the current layout, or nil.
local function GetAuraRow(rowKey)
    local Auras = _G.RealUI_Auras
    return Auras and Auras.Rows and Auras.Rows.GetSettings(rowKey)
end

--[[ groupFramesLinked (layout-blueprint 11.1, LB-D16 a). The group link as
     built (HuD/UnitFrames/Groups/Raid.lua): per layout, inside the profile,
     `units.raid.layouts[1|2]` holds `position` ("bars" / "side" / nil) and the
     raid and party anchors' saved FramePoint tables. A saved table with any
     key is a drag; one with `anchorTo = "bars"` was dragged under the link
     and still follows the bars, any other is a screen position (every drag
     saved before 4.3.0 is one). The item is a notice: available and applied
     when the current layout's block follows the bars, unavailable with the
     reason otherwise; it writes nothing. ]]
-- The drag reason names the block that was placed (owner's run 2026-11-25:
-- in a raid the raid block sat at the bars while the item said "these
-- frames", which a placed party block alone also triggers). "Reset position"
-- on the Party / Raid tab clears both anchors of the current layout
-- (UnitFrames:ResetGroupPositions), so the second sentence holds in each case.
local GROUP_DRAG_REASON = {
    both = "You placed these frames yourself. Reset position on the Party / Raid tab moves them to the action bars.",
    raid = "You placed the raid frames yourself. Reset position on the Party / Raid tab moves them to the action bars.",
    party = "You placed the party frames yourself. Reset position on the Party / Raid tab moves them to the action bars.",
}

local function GroupLinkState()
    local UnitFrames = RealUI:GetModule("UnitFrames", true)
    if not (UnitFrames and UnitFrames.db and UnitFrames.GetGroupPosition) then
        return false
    end
    -- Each "no" below is final for this profile and layout (finding 3 of the
    -- group 11 review): the round counts the item as settled.
    if _G.Grid2 ~= nil or _G.C_AddOns.IsAddOnLoaded("Grid2") then
        return false, "Grid2 places the group frames", true
    end
    local units = UnitFrames.db.profile.units
    local raid = units and units.raid
    if not (RealUI:GetModuleEnabled("UnitFrames") and raid and raid.enabled ~= false) then
        return false, "RealUI's raid frames are turned off", true
    end
    -- The saved drags are read directly; GetGroupPosition below goes through
    -- the module's accessor, which creates the layout's empty tables when they
    -- are missing (as every RefreshMod does). No setting is written.
    local layouts = type(raid.layouts) == "table" and raid.layouts
    local ldb = layouts and layouts[(RealUI.cLayout == 2) and 2 or 1]
    -- Per anchor, as Groups/Raid.lua's IsLinked resolves it: a saved drag wins
    -- (linked when it carries anchorTo = "bars"), else the position choice.
    local undragged = false
    local placed = {}
    for _, which in ipairs({ "raid", "party" }) do
        local saved = type(ldb) == "table" and ldb[which]
        if type(saved) == "table" and next(saved) ~= nil then
            if saved.anchorTo ~= "bars" then
                placed[which] = true
            end
        else
            undragged = true
        end
    end
    if placed.raid or placed.party then
        local key = (placed.raid and placed.party) and "both" or (placed.raid and "raid" or "party")
        return false, GROUP_DRAG_REASON[key], true
    end
    if undragged and UnitFrames:GetGroupPosition() ~= "bars" then
        return false, "You chose Left side for these frames", true
    end
    return true
end

--[[ barGap (layout-blueprint 14.2, the HuD session's write-out, built here as
     this file's one writer; LB-D19, requirement 19.3). The comparison and the
     write are RealUI core's: `HuDPositioning:GetActionBarsYState(layoutId,
     store)` gives "new" / "old" / "moved", `SetActionBarsYDefault(store,
     value)` writes the value and its marker together. Two owner decisions,
     each in one function below:
       - a store that holds no bar height: BarGapWrites (LB-D24 b, answered
         2026-11-24; no change in the item);
       - a custom profile used on both layouts: BarGapStores (LB-D25 b,
         answered 2026-11-24: the current profile's two layouts are judged
         and written too). ]]

--- One layout's positions table inside a profile, read without writing: no
--- table is created in a profile the item does not change.
local function PositionsStore(profile, layoutId)
    local positions = type(profile) == "table" and profile.positions
    return type(positions) == "table" and positions[layoutId] or nil
end

--- Every store the item judges and may write, as { layoutId, store } pairs:
--- each layout's layout profile ("RealUI" for layout 1, "RealUI-Healing" for
--- layout 2, LayoutManager's configuration); and, LB-D25 b, when the current
--- core profile is neither of them, that profile's own two layouts
--- (`db.profile.positions[1]` and `[2]`: a custom profile runs both layouts
--- and keeps both in its own positions). A store that does not exist is
--- listed as nil and reads "new": nothing to write there.
local function BarGapStores()
    local LM, db = RealUI.LayoutManager, RealUI.db
    local current = db:GetCurrentProfile()
    local list, isLayoutProfile = {}, false
    for layoutId = 1, 2 do
        local config = LM:GetLayoutConfiguration(layoutId)
        local name = config and config.profile
        if name == current then isLayoutProfile = true end
        local profile = name == current and db.profile or (db.profiles and db.profiles[name])
        list[#list + 1] = { layoutId = layoutId, store = PositionsStore(profile, layoutId) }
    end
    if not isLayoutProfile then
        for layoutId = 1, 2 do
            list[#list + 1] = { layoutId = layoutId, store = PositionsStore(db.profile, layoutId) }
        end
    end
    return list
end

--- The one comparison: RealUI core's. Returns state, baseline, old and new
--- default; nil before HuDPositioning has calculated.
local function BarGapState(entry)
    return RealUI.HuDPositioning:GetActionBarsYState(entry.layoutId, entry.store)
end

--- Whether a layout in `state` is rewritten. Only the 4.2.x default ("old");
--- a moved value is never written. A store with no `ActionBarsY` reads "new"
--- and is not written: LB-D24 b (2026-11-24) has RealUI core write the old
--- default, unmarked, into an existing profile's missing value at its first
--- 4.3.0 login, so such a store is rare on an existing account.
local function BarGapWrites(state)
    return state == "old"
end

--[[ editModeLayouts (layout-blueprint 11.3, LB-D18, requirement 18.4): the
     entries the owner's answers moved, one call per system with its index
     list (the HuD session's table under 11.3). Never system 3 indexes 1 to 3
     and 6 to 8, never system 6 indexes 1 and 2; 4_nil (the encounter bar) did
     not change. Built at call time: the exports live on EditModeTemplates. ]]
-- 2 is Enum.EditModeSystem.Minimap (EditModeTemplates' SYSTEM_MINIMAP, which
-- it does not export). B351: the entry is at the top-left corner.
local EDIT_MODE_SYSTEM_MINIMAP = 2
local function EditModeLayoutEntries()
    local T = RealUI.EditModeTemplates
    return {
        { EDIT_MODE_SYSTEM_MINIMAP },           -- 2_nil, Blizzard's minimap cluster
        { T.SYSTEM_UNIT_FRAME, { 4, 5 } },      -- Blizzard party and raid frames
        { T.SYSTEM_EXTRA_ABILITIES },           -- 5_nil
        { T.SYSTEM_AURA_FRAME, { 3 } },         -- 6_3 external defensives
        { T.SYSTEM_TALKING_HEAD },              -- 7_nil
        { T.SYSTEM_CHAT_FRAME },                -- 8_nil
        { T.SYSTEM_OBJECTIVE_TRACKER },         -- 12_nil
        { T.SYSTEM_COOLDOWN_VIEWER },           -- 20_1 to 20_4
    }
end

--[[ partyRow (layout-blueprint 8, LB-D29 b, 2026-12-03). The party as a row
     (`units.raid.party.horizontal`, the UnitFrames namespace) is the default
     for new accounts and profiles; an existing account's profiles that held
     no orientation got `false` at the first 4.3.0 login
     (UnitFrames:KeepPartyColumn). The reads and the write are the UnitFrames
     module's (GetPartyOrientationProfiles and the functions after it), shared
     with the setup wizard; they cover the profiles barGap covers. ]]
local PARTY_ROW_REASON = {
    grid2 = "Grid2 places the group frames",
    off = "RealUI's raid frames are turned off",
    chosen = "you chose the column; \"Horizontal party layout\" on the Party / Raid tab switches",
}

local function PartyRowState()
    local UnitFrames = RealUI:GetModule("UnitFrames", true)
    if not (UnitFrames and UnitFrames.GetPartyOrientationState and RealUI.LayoutManager) then
        return false
    end
    local ok, why = UnitFrames:GetPartyOrientationState()
    if ok then
        -- The player's last choice was the column (the setup wizard or the
        -- Party / Raid tab, UnitFrames:SetPartyOrientation's `byPlayer`, which
        -- stores "row" or "column"): a final "no", so the round does not offer
        -- the row, ticked, right after that choice. A row choice gives none.
        local global = RealUI.db and RealUI.db.global
        if global and global[UnitFrames.PARTY_CHOSEN_FLAG or "partyOrientationChosen"] == "column"
                and not UnitFrames:IsPartyRowEverywhere() then
            return false, PARTY_ROW_REASON.chosen, true
        end
        return true
    end
    -- Each "no" is final for the profile (MarksRound).
    return false, PARTY_ROW_REASON[why], PARTY_ROW_REASON[why] and true or nil
end

local items = {
    {
        -- 4.3.0 (spec aura-setup-review, task 4.2): the aura rows are
        -- RealUI_Auras'. Both aura items read and write the rows of the
        -- current layout (the one this core profile maps to), as they acted on
        -- the current core profile before, and ask RealUI_Auras to refresh.
        id = "auraSize",
        label = "Larger aura icons on unit frames (28px)",
        desc = "Buff/debuff icons on the player and target frames were 20px; timers were unreadable.",
        changed = "4.0.0",
        available = function()
            return AuraRowsAvailable()
        end,
        isApplied = function()
            for _, rowKey in ipairs(AURA_SIZE_ROWS) do
                local row = GetAuraRow(rowKey)
                if not row then return nil end
                if row.size ~= 28 then return false end
            end
            return true
        end,
        apply = function()
            -- A size change rebuilds the rows' containers; RequestRefresh does
            -- it now out of combat, or when combat ends. No reload.
            for _, rowKey in ipairs(AURA_SIZE_ROWS) do
                local row = GetAuraRow(rowKey)
                if row then
                    row.size = 28
                    _G.RealUI_Auras:RequestRefresh(rowKey)
                end
            end
        end,
    },
    {
        -- beta 11 narrowed this row from everything to "Cast by me"; 4.2.0
        -- (B163) narrows it again to the debuffs Blizzard flags as important
        -- for your class, the same rule the nameplates use.
        id = "targetDebuffsImportant",
        label = "Target debuffs show only your important ones",
        desc = "The target debuff row showed every debuff you cast, minor procs included. It now shows the ones Blizzard marks as important for your class, sorted by time remaining. \"Cast by me\" is still there on the Auras page, Target tab.",
        changed = "4.2.0",
        available = function()
            return AuraRowsAvailable()
        end,
        isApplied = function()
            local row = GetAuraRow("targetDebuffs")
            if not row then return nil end
            return row.filterPreset == "classImportant"
        end,
        apply = function()
            local row = GetAuraRow("targetDebuffs")
            if not row then return end
            row.filterPreset = "classImportant"
            -- The filter is live on the container: no reload.
            _G.RealUI_Auras:RequestRefresh("targetDebuffs")
        end,
    },
    {
        -- 4.3.0 (spec aura-setup-review, task 5.6; AS-D1 a, AS-D2 b, AS-D18 b):
        -- the player's buffs and debuffs as two rows above the player frame,
        -- Blizzard's frames at the top right faded. The placement is
        -- RealUI_Auras' one value for every character, so the item is a
        -- shared setting: the wizard applies it on a first-time account only,
        -- and the dialog adds the account line under the description. It
        -- writes no Edit Mode layout (AS-D2 b), so it is not an editModeItem.
        -- Placement.Set applies at once out of combat and when combat ends
        -- in combat (review finding 2), so the dialog may count it applied.
        id = "auraPlacement",
        round = "4.3.0",
        installApply = "account",
        label = "Your buffs and debuffs above the player frame",
        desc = "RealUI draws your debuffs and buffs in two rows above the player frame, and Blizzard's buff and debuff frames at the top right are made invisible while those rows are shown. Their icons there still show a tooltip and take a right-click.",
        changed = "4.3.0",
        available = function()
            return AuraRowsAvailable()
        end,
        isApplied = function()
            local Auras = _G.RealUI_Auras
            if not (Auras and Auras.Placement) then return nil end
            return Auras.Placement.Get() == "hud"
        end,
        apply = function()
            _G.RealUI_Auras.Placement.Set("hud")
        end,
    },
    {
        -- 4.3.0 (layout-blueprint 11.1, LB-D5 (1) a, LB-D16 a): an unmoved
        -- block moved to the bars on the update by itself, so this item is a
        -- notice. It never clears a drag and its apply changes nothing; it
        -- reads applied where the current layout's block follows the bars and
        -- is unavailable with the reason elsewhere (GroupLinkState). Profile
        -- data, not an account setting: no scope line.
        id = "groupFramesLinked",
        round = "4.3.0",
        label = "Raid and party frames follow the action bars",
        desc = "RealUI's raid and party frames now sit in the space between your top and bottom action bars and move with them. Frames you placed yourself stay where you put them; this item never moves them.",
        changed = "4.3.0",
        available = function()
            return GroupLinkState()
        end,
        isApplied = function()
            return true -- only asked while available: the block follows the bars
        end,
        apply = function() end,
    },
    {
        -- 4.3.0 (layout-blueprint 11.2, LB-D15 opt in, requirement 7.2): the
        -- account default for the boss and arena column
        -- (`db.global.layoutDefaults.boss`, read by UnitFrames:GetBossPlacement:
        -- the profile's own value, then this, then "edge"). Clears no drag and
        -- writes no profile. The wizard sets it on a first-time account.
        id = "bossNearTarget",
        round = "4.3.0",
        installApply = "account",
        label = "Boss and arena frames next to your target",
        desc = "The boss and arena frames stand right of your target frame, where you are already looking, instead of at the screen edge. A profile where you chose a position on the Boss tab keeps it, and boss frames you placed by hand stay where you put them.",
        changed = "4.3.0",
        needsReload = true,
        available = function()
            local UnitFrames = RealUI:GetModule("UnitFrames", true)
            return UnitFrames and UnitFrames.GetBossPlacement and RealUI.GetLayoutDefault and true or false
        end,
        isApplied = function()
            return RealUI:GetLayoutDefault("boss") == "target"
        end,
        apply = function()
            local global = RealUI.db.global
            if type(global.layoutDefaults) ~= "table" then
                global.layoutDefaults = {}
            end
            global.layoutDefaults.boss = "target"
        end,
    },
    {
        -- 4.3.0 (layout-blueprint 14.2, LB-D19): see BarGapState above. No
        -- editModeItem: it writes layout profiles, not Edit Mode.
        id = "barGap",
        round = "4.3.0",
        installApply = "account",
        label = "The same space between the bars on both layouts",
        desc = "The space between your top and bottom action bars is now the same on DPS/Tank and Healing, room for a full raid with 4 to spare above and below. The top bars move to the new default height on each layout where you never moved them with the Vertical slider.",
        changed = "4.3.0",
        needsReload = true,
        available = function()
            local HP, LM = RealUI.HuDPositioning, RealUI.LayoutManager
            if not (HP and HP.GetActionBarsYState and HP.SetActionBarsYDefault
                    and LM and LM.GetLayoutConfiguration) then
                return false
            end
            -- Available while a store holds the old default (offered) or every
            -- store reads new (already applied); disabled with a reason when
            -- no store holds the old default and one was moved (LB-D25 b).
            local anyOld, anyMoved = false, false
            for _, entry in ipairs(BarGapStores()) do
                local state = BarGapState(entry)
                -- Review finding 4: before HuDPositioning has calculated there
                -- is nothing to compare, and no reason to name.
                if state == nil then return false end
                if BarGapWrites(state) then anyOld = true end
                if state == "moved" then anyMoved = true end
            end
            if anyOld or not anyMoved then return true end
            -- Review note 6: a Large HuD profile from before B102 holds the
            -- doubled offset, so its untouched heights read "moved" until the
            -- older item has removed it. Not final: that item changes it.
            local settings = RealUI.db and RealUI.db.profile and RealUI.db.profile.settings
            if settings and settings.hudSize == 2 and settings.b102Migrated ~= true then
                return false, "Apply \"Action bar height at Large HuD\" first"
            end
            return false, "You moved your bars with the Vertical slider; your height is kept", true
        end,
        isApplied = function()
            -- Applied only when every store it covers reads new.
            local applied = true
            for _, entry in ipairs(BarGapStores()) do
                local state = BarGapState(entry)
                if state == nil then return nil end
                if state ~= "new" then applied = false end
            end
            return applied
        end,
        apply = function()
            -- Only stores that hold the old default, which needs a stored
            -- number, so each written store already exists: no table is created.
            local HP = RealUI.HuDPositioning
            for _, entry in ipairs(BarGapStores()) do
                local state, _, _, newDefault = BarGapState(entry)
                if BarGapWrites(state) and entry.store then
                    HP:SetActionBarsYDefault(entry.store, newDefault)
                end
            end
        end,
    },
    {
        -- 4.3.0 (layout-blueprint 8, LB-D29 b): see PartyRowState above.
        -- The orientation is a header attribute set at spawn
        -- (Groups/Raid.lua, RefreshRaid), so it needs a reload. Profile data:
        -- no scope line, and no installApply (a first-time account has the
        -- row by default; the wizard's own choice is Core/FramesStage.lua).
        id = "partyRow",
        round = "4.3.0",
        label = "Party frames in a row",
        desc = "RealUI's party frames now stand side by side in one row by default, instead of in a column. This turns the row on for both layouts. \"Horizontal party layout\" on the Party / Raid tab switches back.",
        changed = "4.3.0",
        needsReload = true,
        available = function()
            return PartyRowState()
        end,
        isApplied = function()
            return RealUI:GetModule("UnitFrames"):IsPartyRowEverywhere()
        end,
        apply = function()
            RealUI:GetModule("UnitFrames"):SetPartyOrientation(true)
        end,
    },
    {
        -- 4.3.0 (layout-blueprint 11.3, LB-D18, LB-D21, requirement 18.4): the
        -- entries the owner moved reach existing RealUI layouts only through
        -- this item (no layout is rebuilt at login). Mainline only.
        id = "editModeLayouts",
        round = "4.3.0",
        installApply = "account",
        editModeItem = true,
        label = "Edit Mode layouts: one spot per frame on both layouts",
        desc = "On both RealUI Edit Mode layouts, Blizzard's party and raid frames, the extra abilities box, the external defensives, the talking head, chat, the objective tracker, Edit Mode's minimap entry and the Cooldown Manager's four rows move to one spot each. Your own positions of these are replaced, with their sizes: the objective tracker's size and position, the minimap entry's settings, and the Cooldown Manager's sizes and counts. Your other Edit Mode positions are kept. The Cooldown Manager's three icon rows stand in one stack below the screen centre, one small gap apart, and the minimap entry goes to the top-left corner.",
        changed = "4.3.0",
        needsReload = true,
        available = function()
            if RealUI.isForever then
                return false, "not on WoW Forever", true
            end
            local EMM, Templates = RealUI.EditModeManager, RealUI.EditModeTemplates
            if not (EMM and EMM.IsSystemAtTemplate and EMM.ResetSystemsToTemplate and Templates) then
                return false
            end
            for _, entry in ipairs(EditModeLayoutEntries()) do
                if entry[1] == nil then return false end
            end
            -- Review finding 2: the reset writes nothing in combat.
            if _G.InCombatLockdown() then
                return false, "not in combat"
            end
            return true
        end,
        isApplied = function()
            local EMM = RealUI.EditModeManager
            for _, entry in ipairs(EditModeLayoutEntries()) do
                local at = EMM:IsSystemAtTemplate(entry[1], entry[2])
                if at == nil then return nil end -- the active layout is not RealUI's
                if not at then return false end
            end
            return true
        end,
        apply = function()
            -- One read, the eight systems on both RealUI layouts, one save
            -- (EditModeManager:ResetSystemsToTemplate). The write scope is
            -- closed on every path. Review finding 2: nothing written (combat,
            -- no RealUI layout, a refused or failed save) is an error, so the
            -- dialog prints "could not apply" and does not count the item.
            local EMM = RealUI.EditModeManager
            EMM:BeginUserWrite()
            local ok, wrote = _G.pcall(EMM.ResetSystemsToTemplate, EMM, EditModeLayoutEntries())
            EMM:EndUserWrite()
            if not ok then _G.error(wrote, 0) end
            if not wrote then
                _G.error("editModeLayouts: the Edit Mode layouts were not written", 0)
            end
        end,
    },
    {
        id = "statusText",
        label = "Health and power values shown on bars",
        desc = "Status Text now defaults to \"Both\". The old default rendered blank.",
        changed = "4.0.0",
        available = function()
            local UnitFrames = RealUI:GetModule("UnitFrames", true)
            return UnitFrames and UnitFrames.db and UnitFrames.db.profile.misc
        end,
        isApplied = function()
            return RealUI:GetModule("UnitFrames", true).db.profile.misc.statusText == "both"
        end,
        apply = function()
            local UnitFrames = RealUI:GetModule("UnitFrames", true)
            UnitFrames.db.profile.misc.statusText = "both"
            UnitFrames:RefreshUnits("NewDefaults")
        end,
    },
    {
        id = "pinned",
        label = "Cast bars and class resource pinned to unit frames",
        desc = "Moves them to the default position and pins them there, so they follow their unit frame from now on.",
        changed = "4.0.0",
        available = function()
            local CastBars = RealUI:GetModule("CastBars", true)
            local ClassResource = RealUI:GetModule("ClassResource", true)
            local FramePoint = RealUI:GetModule("FramePoint", true)
            return FramePoint and CastBars and CastBars.db
                and ClassResource and ClassResource.db
        end,
        isApplied = function()
            local CastBars = RealUI:GetModule("CastBars", true)
            local ClassResource = RealUI:GetModule("ClassResource", true)
            -- Drag saves keep 0.1 precision (RealUI.Round(x, 1)); the baked
            -- targets are integers — compare with a 1px tolerance or a real
            -- placement can never read as "applied".
            local function at(live, anchorTo, point, x, y)
                return live.anchorTo == anchorTo and live.point == point
                    and type(live.x) == "number" and _G.math.abs(live.x - x) < 1
                    and type(live.y) == "number" and _G.math.abs(live.y - y) < 1
            end
            return at(CastBars.db.profile.player.position, "player", "TOP", -10, -48)
                and at(CastBars.db.profile.target.position, "target", "TOP", 10, -48)
                and at(CastBars.db.profile.focus.position, "focus", "TOP", -6, -34)
                and at(ClassResource.db.class.points.position, "player", "CENTER", -85, -25)
        end,
        apply = function()
            local FramePoint = RealUI:GetModule("FramePoint", true)
            local CastBars = RealUI:GetModule("CastBars", true)
            local ClassResource = RealUI:GetModule("ClassResource", true)

            -- "Move to the new default position" (Arnvid, 2026-08-21). The DB
            -- defaults are the old SCREEN positions — a pinned default did not
            -- exist. These offsets are Arnvid's hand-tuned reference layout,
            -- measured live via /realdev layoutdump (2026-08-22) and
            -- symmetrized (player/target x mirrored, y averaged to -48).
            -- FramePoint.ApplyAnchor anchors point-to-same-point on the unit
            -- frame; offsets are frame-relative so they hold on both layouts.
            local function pinAt(live, anchorTo, point, x, y)
                live.anchorTo = anchorTo
                live.point = point
                live.x = x
                live.y = y
            end

            pinAt(CastBars.db.profile.player.position, "player", "TOP", -10, -48)
            pinAt(CastBars.db.profile.target.position, "target", "TOP", 10, -48)
            pinAt(CastBars.db.profile.focus.position, "focus", "TOP", -6, -34)
            FramePoint:RestorePosition(CastBars)

            -- Class points left-below the player frame (Arnvid's placement,
            -- re-measured 2026-08-22 AFTER the ClassResource drag-save fix —
            -- the first two readings were LibWindow screen coords masquerading
            -- as player-relative offsets).
            pinAt(ClassResource.db.class.points.position, "player", "CENTER", -85, -25)
            FramePoint:RestorePosition(ClassResource)
        end,
    },
    {
        id = "castbarUninterruptible",
        label = "Purple for casts you cannot interrupt",
        desc = "Nameplate cast bars tinted uninterruptible casts a dull red, next to the bright red for \"interrupt not ready\". Both read as a red bar. Uninterruptible is now purple.",
        changed = "4.0.3",
        -- The tint texture takes its colour when each plate's castbar is built.
        needsReload = true,
        available = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            local castbar = NP and NP.db and NP.db.profile.enemy and NP.db.profile.enemy.castbar
            return castbar and castbar.colors
        end,
        isApplied = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            local color = NP.db.profile.enemy.castbar.colors.uninterruptible
            local r, g, b = 0x8C / 255, 0x4D / 255, 0xCC / 255
            return _G.math.abs(color.r - r) < 0.01 and _G.math.abs(color.g - g) < 0.01
                and _G.math.abs(color.b - b) < 0.01
        end,
        apply = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            NP.db.profile.enemy.castbar.colors.uninterruptible = {
                r = 0x8C / 255, g = 0x4D / 255, b = 0xCC / 255, a = 1,
            }
        end,
    },
    {
        -- B236: "below" became the default the same day the option arrived;
        -- untouched profiles follow it, this catches an explicit "inside".
        id = "nameplatePipsBelow",
        label = "Combo points below the nameplate health bar",
        desc = "Your combo points or class resource on the target's nameplate sat on the bottom edge of its health bar. They now sit just below it, and the castbar moves down to make room. \"Inside health bar\" is still there under Nameplates \226\134\146 Combo points / class power.",
        changed = "4.2.7",
        -- Live plates re-anchor on their next cast or target change; a reload
        -- applies it everywhere at once.
        needsReload = true,
        available = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            return NP and NP.db and NP.db.profile.enemy and NP.db.profile.enemy.classPower
        end,
        isApplied = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            return NP.db.profile.enemy.classPower.position == "below"
        end,
        apply = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            NP.db.profile.enemy.classPower.position = "below"
        end,
    },
    {
        id = "abHeightB102",
        label = "Action bar height at Large HuD",
        desc = "At Large HuD the top action bars sat 20px lower than intended, because the HuD size offset was counted twice. This removes the extra 20px from both layouts' saved heights. Heights you set with the HuD Vertical slider keep their adjustment, and bottom bars stay on the Infobar. Leaving this unticked makes bottom bars sit 20px lower.",
        changed = "4.0.3",
        needsReload = true,
        available = function()
            local settings = RealUI.db and RealUI.db.profile.settings
            if not (RealUI.LayoutManager and RealUI.defaultPositions and settings) then
                return false
            end
            return settings.hudSize == 2, "only applies to Large HuD"
        end,
        isApplied = function()
            -- One-shot per profile: the saved values cannot tell us whether
            -- they still carry the doubled offset, so a flag records it.
            local settings = RealUI.LayoutManager:GetLayoutSettingsStore(RealUI.cLayout or 1)
            return settings and settings.b102Migrated == true
        end,
        apply = function()
            local offsets = RealUI.hudSizeOffsets[2]
            for layoutId in next, RealUI.defaultPositions do
                local settings = RealUI.LayoutManager:GetLayoutSettingsStore(layoutId)
                local store = RealUI.LayoutManager:GetLayoutPositionsStore(layoutId)
                if settings and store and not settings.b102Migrated then
                    for _, key in ipairs(B102_KEYS) do
                        if store[key] then
                            store[key] = store[key] - (offsets[key] or 0)
                        end
                    end
                    settings.b102Migrated = true
                end
            end
        end,
    },
    {
        id = "bags",
        label = "Bags open bottom-right",
        desc = "The bag cluster now opens above the Infobar at the bottom-right, clear of the minimap.",
        changed = "4.0.0",
        -- B126: the install wizard applies this itself. `InventoryBagMixin:Init`
        -- (RealUI_Inventory/Bags.lua:406) writes the same anchor at
        -- OnInitialize, but something later overrides it on upgrading profiles —
        -- measured on a 3.4.0 character after wizard + reload, the frame sat at
        -- CENTER 139,-68 with the relativeTo dropped, which is the shape
        -- `RealUI.SetPixelPoint` leaves behind (Util.lua:326) rather than
        -- anything Init produces. Applying at wizard completion runs after all
        -- of that, and `SetUserPlaced(false)` clears the saved placement too.
        installApply = true,
        available = function()
            return _G.RealUIInventory ~= nil
        end,
        isApplied = function()
            local point, _, relPoint, x, y = _G.RealUIInventory:GetPoint(1)
            if not point or _G.issecretvalue(x) or _G.issecretvalue(y) then return nil end
            return point == "BOTTOMRIGHT" and relPoint == "BOTTOMRIGHT"
                and _G.math.abs((x or 0) + 50) < 1 and _G.math.abs((y or 0) - 100) < 1
        end,
        apply = function()
            local main = _G.RealUIInventory
            main:ClearAllPoints()
            main:SetPoint("BOTTOMRIGHT", _G.UIParent, "BOTTOMRIGHT", -50, 100)
            main:SetUserPlaced(false)

            -- B212: drop the saved drag position, or the next login restores it.
            local invMod = RealUI:GetModule("Inventory", true)
            local position = invMod and invMod.db and invMod.db.char and invMod.db.char.position
            if position then
                position.main = nil
            end
        end,
    },
    {
        id = "chat",
        label = "Chat sits clear of the Infobar",
        desc = "The chat frame moves to the bottom-left default on both RealUI Edit Mode layouts, above the Infobar at any resolution.",
        changed = "4.0.0",
        -- layout-blueprint 11.3a (X9 owner answer b): the apply rewrites the
        -- chat entry of both RealUI Edit Mode layouts, which every character
        -- on them uses, so the account line, and the HT-D9 a marker. Never
        -- offered by an automatic showing: a full wizard run writes this entry
        -- itself (InstallWizard Complete, the full-run gate), so after it the
        -- item reads applied; after a run that was not full it must not offer
        -- to put back a chat frame the player moved. `/realui newdefaults`
        -- shows its true state.
        --
        -- layout-blueprint 11.6a (B295's leftover, 2026-12-01): the item reads
        -- and writes the built template's chat anchor for the account's display
        -- preset, as SetChatAnchor writes it and as `editModeLayouts` reads its
        -- 8_nil: one comparison (EditModeManager:IsSystemAtTemplate), within 1.
        -- It used to compare the live frame with (6, GetChatYOffset) within 12,
        -- which left out the preset's chat delta (ultrawide +20 read off).
        scope = "account",
        editModeItem = true,
        autoOffer = false,
        available = function()
            local EMM, Templates = RealUI.EditModeManager, RealUI.EditModeTemplates
            if not (_G.ChatFrame1 and EMM and EMM.IsSystemAtTemplate and EMM.SetChatAnchor
                    and Templates and Templates.SYSTEM_CHAT_FRAME) then
                return false
            end
            -- SetChatAnchor writes nothing in combat.
            if _G.InCombatLockdown() then
                return false, "not in combat"
            end
            return true
        end,
        isApplied = function()
            -- nil when the active Edit Mode layout is not RealUI's: the chat
            -- spot is then that layout's, and the apply cannot write it.
            return RealUI.EditModeManager:IsSystemAtTemplate(RealUI.EditModeTemplates.SYSTEM_CHAT_FRAME)
        end,
        -- B126: moving the frame alone does not stick. EditMode owns system 8
        -- and re-applies its saved anchor on every login, so ticking this item
        -- used to look like it worked and silently revert next session. The
        -- EditMode entry has to be corrected too, and that needs a reload to
        -- take effect — hence needsReload.
        needsReload = true,
        apply = function()
            -- The Edit Mode entries first, both RealUI layouts, one save. As in
            -- `editModeLayouts`, nothing written (combat, a layout that is not
            -- RealUI's, a refused save) is an error: the dialog prints "could
            -- not apply" and the chat frame is not moved.
            local EMM = RealUI.EditModeManager
            EMM:BeginUserWrite()
            local ok, wrote = _G.pcall(EMM.SetChatAnchor, EMM)
            EMM:EndUserWrite()
            if not ok then _G.error(wrote, 0) end
            if not wrote then
                _G.error("chat: the Edit Mode layouts were not written", 0)
            end

            -- Then the live frame, to the anchor just written, until the reload.
            -- Under pcall: the layouts are written and saved by now, so a
            -- failure here must not turn the item into "could not apply" and
            -- skip the reload prompt. If it fails, chat stays where it is for
            -- this session and Edit Mode puts it at the written anchor at the
            -- reload.
            _G.pcall(function()
                local okRead, data = _G.pcall(_G.C_EditMode.GetLayouts)
                local index = okRead and EMM:GetActiveRealUILayoutIndex(data)
                local entry = index and EMM:FindSystemInfo(data.layouts[index], RealUI.EditModeTemplates.SYSTEM_CHAT_FRAME, 0)
                local anchor = entry and entry.anchorInfo
                if anchor then
                    local chatFrame = _G.ChatFrame1
                    chatFrame:ClearAllPoints()
                    chatFrame:SetPoint(anchor.point, _G.UIParent, anchor.relativePoint, anchor.offsetX, anchor.offsetY)
                    chatFrame:SetUserPlaced(true)
                    _G.FCF_SavePositionAndDimensions(chatFrame)
                end
            end)
        end,
    },
    {
        id = "encounterEvents",
        label = "Boss Abilities timeline clear of the HuD",
        desc = "RealUI's Edit Mode layouts placed the Boss Abilities timeline at the top centre, so it ran down through the HuD, and the Boss Warnings sat one slot too low. The timeline moves left of the HuD and the warnings back to the top. Your other Edit Mode positions are kept.",
        changed = "4.1.1",
        -- EditMode applies the saved layout at login (see the chat item).
        needsReload = true,
        available = function()
            local EMM, Templates = RealUI.EditModeManager, RealUI.EditModeTemplates
            return EMM and EMM.ResetSystemToTemplate and Templates
                and Templates.SYSTEM_ENCOUNTER_EVENTS
        end,
        isApplied = function()
            return RealUI.EditModeManager:IsSystemAtTemplate(RealUI.EditModeTemplates.SYSTEM_ENCOUNTER_EVENTS)
        end,
        apply = function()
            local EMM = RealUI.EditModeManager
            EMM:BeginUserWrite()
            EMM:ResetSystemToTemplate(RealUI.EditModeTemplates.SYSTEM_ENCOUNTER_EVENTS)
            EMM:EndUserWrite()
        end,
    },
    {
        id = "queueEye",
        label = "Queue eye on the minimap",
        desc = "Since patch 12.1.7 the group finder eye is placed by Edit Mode, next to the micro menu that RealUI hides, so it can end up out of sight. It moves back to the minimap's inner corner, where you can still move it in Edit Mode. Your other Edit Mode positions are kept.",
        changed = "4.2.9",
        -- EditMode applies the saved layout at login (see the chat item).
        needsReload = true,
        available = function()
            local EMM, Templates = RealUI.EditModeManager, RealUI.EditModeTemplates
            local MinimapAdv = RealUI:GetModule("MinimapAdv", true)
            if not (EMM and EMM.ResetSystemToTemplate and Templates and Templates.SYSTEM_GROUP_FINDER
                and MinimapAdv and MinimapAdv.IsQueueEyeInLayout) then
                return false
            end
            if not MinimapAdv:IsQueueEyeInLayout() then
                return false, "Not needed on this client."
            end
            return true
        end,
        isApplied = function()
            return RealUI.EditModeManager:IsSystemAtTemplate(RealUI.EditModeTemplates.SYSTEM_GROUP_FINDER)
        end,
        apply = function()
            local EMM = RealUI.EditModeManager
            EMM:BeginUserWrite()
            EMM:ResetSystemToTemplate(RealUI.EditModeTemplates.SYSTEM_GROUP_FINDER)
            EMM:EndUserWrite()
        end,
    },
    {
        -- B386: the template's damage meter spot (Templates.PlaceDamageMeter)
        -- reaches existing layouts only through this item. No round: offered
        -- by `/realui newdefaults` only (autoOffer = false), on retail and on
        -- WoW Forever (owner 2026-12-13). The spot is worked out from bar 6
        -- when the template is built, so turning bar 6 on later makes the
        -- item read off again, and applying it again moves the meter beside
        -- bar 6. B394: when bar 6 covers the meter, EditModeManager offers to
        -- move it (anchor only); for a dragged bar 6 that spot is not this
        -- item's, which then reads off and would move the meter back. It writes the entry's settings too (ResetSystemsToTemplate),
        -- so the meter's size and style go back to the template's; the text
        -- says so.
        id = "damageMeter",
        label = "Damage meter beside bar 6",
        desc = "RealUI's Edit Mode layouts put Blizzard's damage meter at the bottom right, over the column the objective tracker grows into. It moves next to bar 6 at the bottom: just right of bar 6 when bar 6 is on, in bar 6's place when it is off. With RealUI's action bars turned off it goes just right of Blizzard's main action bar instead (on WoW Forever it keeps its spot then). This replaces your own position, size and style of the damage meter on both RealUI layouts; your other Edit Mode positions are kept. If bar 6 later covers the meter, RealUI offers to move the meter next to it.",
        changed = "4.3.3",
        scope = "account",
        editModeItem = true,
        autoOffer = false,
        -- EditMode applies the saved layout at login (see the chat item).
        needsReload = true,
        available = function()
            local EMM, Templates = RealUI.EditModeManager, RealUI.EditModeTemplates
            if not (EMM and EMM.IsSystemAtTemplate and EMM.ResetSystemToTemplate
                    and Templates and Templates.SYSTEM_DAMAGE_METER) then
                return false
            end
            -- ResetSystemsToTemplate writes nothing in combat.
            if _G.InCombatLockdown() then
                return false, "not in combat"
            end
            return true
        end,
        isApplied = function()
            -- nil when the active Edit Mode layout is not RealUI's.
            return RealUI.EditModeManager:IsSystemAtTemplate(RealUI.EditModeTemplates.SYSTEM_DAMAGE_METER)
        end,
        apply = function()
            -- As `editModeLayouts`: nothing written (combat, no RealUI layout,
            -- a refused or failed save) is an error, so the dialog prints
            -- "could not apply" and does not count the item.
            local EMM = RealUI.EditModeManager
            EMM:BeginUserWrite()
            local ok, wrote = _G.pcall(EMM.ResetSystemToTemplate, EMM, RealUI.EditModeTemplates.SYSTEM_DAMAGE_METER)
            EMM:EndUserWrite()
            if not ok then _G.error(wrote, 0) end
            if not wrote then
                _G.error("damageMeter: the Edit Mode layouts were not written", 0)
            end
        end,
    },
}

-- The 4.3.0 round (spec layout-blueprint, X5 and X9; requirement 10.5). The
-- round shows itself only in a build that registers every id below, each as an
-- item with `round = ROUND_43`; a build missing one shows no round. An item
-- joins the round by carrying the field; it joins this list only when the
-- release needs it before the round may show.
local ROUND_43 = "4.3.0"
local ROUND_43_REQUIRED = {
    "auraPlacement",     -- aura-setup-review
    "groupFramesLinked", -- layout-blueprint
    "bossNearTarget",    -- layout-blueprint
    "editModeLayouts",   -- layout-blueprint
    "barGap",            -- layout-blueprint
    "partyRow",          -- layout-blueprint (LB-D29 b)
}

local function IsRoundComplete()
    local registered = {}
    for _, item in ipairs(items) do
        if item.round == ROUND_43 then
            registered[item.id] = true
        end
    end
    for _, id in ipairs(ROUND_43_REQUIRED) do
        if not registered[id] then
            return false
        end
    end
    return true
end

--- The round's one gate: does the 4.3.0 round show now, for this character?
-- Yes when the character has finished the install wizard, the account has not
-- had the round (`db.global.newDefaultsRound43`), and this build registers
-- every required id. Everything else about the round reads this answer.
-- @return boolean
function NewDefaults:IsRoundDue()
    local db = RealUI.db
    local dbc, dbg = db and db.char, db and db.global
    if not (dbc and dbc.init and dbc.init.initialized and dbg) then
        return false
    end
    if dbg.newDefaultsRound43 then
        return false
    end
    return IsRoundComplete()
end

-- In an automatic showing an item is offered (pre-ticked when off-default, and
-- counted toward showing the dialog at all) only while its own once-gate is
-- open: the round's for a round item, the character's `shownNewDefaults40` for
-- the older ones. `/realui newdefaults` offers every item: true states always.
--
-- HT-D9 a: an `editModeItem = true` item changes the account's Edit Mode
-- layouts, which a character on per-character layouts does not use, so an
-- automatic showing never offers it there; `/realui newdefaults` still does.
local function UsesPerCharacterEditMode()
    local EMM = RealUI.EditModeManager
    return EMM and EMM.GetCurrentLayoutType and EMM:GetCurrentLayoutType() == 2 or false
end

local function IsOffered(item, auto, olderDue, roundDue)
    if not auto then
        return true
    end
    if item.autoOffer == false then
        return false
    end
    if item.editModeItem and UsesPerCharacterEditMode() then
        return false
    end
    if item.round == ROUND_43 then
        return roundDue
    end
    return olderDue
end

--- Review finding 3 (HT-D9 a, requirement 10.10): a character on per-character
--- Edit Mode layouts is not covered by the account's round for the Edit Mode
--- items, so its showing never marks the round had: the next character on the
--- account's own layouts gets the round, Edit Mode items included.
local function RoundWithheldHere()
    if not UsesPerCharacterEditMode() then
        return false
    end
    for _, item in ipairs(items) do
        if item.round == ROUND_43 and item.editModeItem then
            return true
        end
    end
    return false
end

--- Review finding 2: whether an automatic showing settled the round for the
--- account, from what Show reports. Yes when a round item was offered in a
--- dialog that showed, or when every round item was available and read
--- applied on this character. Not when the dialog stayed hidden with a round
--- item unavailable, unreadable or failing: the next character gets the round.
local function MarksRound(result)
    if not result or RoundWithheldHere() then
        return false
    end
    return result.roundOffered or result.roundSettled
end

--- An item's `available` or `isApplied`, called protected: an error goes to
--- the error handler and reads as "could not be read" (review finding 2), so
--- one broken item neither stops the dialog nor costs the account its round.
--- @return ok, the function's own returns
local function Protected(item, key)
    local ok, a, b, c = _G.pcall(item[key])
    if not ok then
        _G.geterrorhandler()(a)
        return false
    end
    return true, a, b, c
end

-- The item's description, with the scope line under an account-scope item
-- (requirement 10.6; the wizard's own label text, InstallUI and DisplayStage).
local function DescText(item)
    -- Review note 10: on per-character Edit Mode layouts an Edit Mode item
    -- writes this character's own layouts, so the account line would be wrong.
    if item.editModeItem and UsesPerCharacterEditMode() then
        return item.desc
    end
    if item.installApply == "account" or item.scope == "account" then
        return item.desc .. "\n|cff808080" .. RealUI.L["Install_ScopeAccount"] .. "|r"
    end
    return item.desc
end

-- Sort key for `changed`: major, minor, patch.
local function ReleaseKey(item)
    local major, minor, patch = item.changed:match("^(%d+)%.(%d+)%.(%d+)")
    return tonumber(major) or 0, tonumber(minor) or 0, tonumber(patch) or 0
end

-- The dialog lists the items newest release first; items of one release keep
-- their order in `items`. Only the display is sorted: ApplySelected applies in
-- `items` order, as before.
local function DisplayOrder()
    local order = {}
    for index in ipairs(items) do
        order[index] = index
    end
    _G.table.sort(order, function(a, b)
        local a1, a2, a3 = ReleaseKey(items[a])
        local b1, b2, b3 = ReleaseKey(items[b])
        if a1 ~= b1 then return a1 > b1 end
        if a2 ~= b2 then return a2 > b2 end
        if a3 ~= b3 then return a3 > b3 end
        return a < b
    end)
    return order
end

-- A row's label: the item, the release it changed in, and the row's state when
-- there is one to say.
local function RowLabel(item, state)
    local text = item.label .. " |cff808080(" .. item.changed .. ")|r"
    if state then
        text = text .. " " .. state
    end
    return text
end

local dialog

--[[ Layout (layout-blueprint review of group 11, finding 1). The head (title
     and intro) and the foot (the two buttons and the hint) are fixed; the item
     rows sit in a scroll frame between them. AdjustHeight gives the scroll
     frame the rows' full height when that fits, and caps the dialog to the
     screen less DIALOG_MARGIN above and below otherwise; the dialog is clamped
     to the screen, so a drag cannot push its buttons off it either. With 15
     items the rows are taller than a 1080-unit screen. ]]
local DIALOG_WIDTH = 420
local DIALOG_MARGIN = 40         -- kept free above and below a capped dialog
local SCROLLBAR_ROOM = 34        -- the template's bar sits right of the frame

local function BuildDialog()
    dialog = _G.CreateFrame("Frame", "RealUINewDefaultsFrame", _G.UIParent)
    dialog:SetSize(DIALOG_WIDTH, 100) -- height set after rows are laid out
    dialog:SetPoint("CENTER", 0, 100)
    dialog:SetFrameStrata("DIALOG")
    dialog:SetClampedToScreen(true)
    dialog:EnableMouse(true)
    dialog:SetMovable(true)
    dialog:RegisterForDrag("LeftButton")
    dialog:SetScript("OnDragStart", dialog.StartMoving)
    dialog:SetScript("OnDragStop", dialog.StopMovingOrSizing)
    dialog:Hide()

    if _G.Aurora then
        _G.Aurora.Base.SetBackdrop(dialog, _G.Aurora.Color.black, 0.85)
    else
        local bg = dialog:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.9)
    end

    local title = dialog:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Large")
    title:SetPoint("TOPLEFT", 16, -14)
    title:SetText("|cff0099ffRealUI|r — new defaults available")
    dialog.title = title

    local body = dialog:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1")
    body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    body:SetPoint("RIGHT", dialog, -16, 0)
    body:SetJustifyH("LEFT")
    body:SetText("These defaults changed since 3.4.0, but your saved settings kept their old values. Tick what you want and press Apply — everything else stays exactly as you have it.")
    dialog.body = body

    -- The rows' scroll frame, the same template and skin as Display Setup's
    -- card list (Core/DisplayStage.lua). Its bar hides while the rows fit.
    local scroll = _G.CreateFrame("ScrollFrame", nil, dialog, "UIPanelScrollFrameTemplate")
    scroll.scrollBarHideable = true
    do
        local Skin = _G.Aurora and _G.Aurora.Skin
        if Skin and Skin.UIPanelScrollFrameTemplate then
            Skin.UIPanelScrollFrameTemplate(scroll)
        end
    end
    scroll:SetPoint("TOPLEFT", body, "BOTTOMLEFT", 0, -12)
    scroll:SetPoint("RIGHT", dialog, "RIGHT", -SCROLLBAR_ROOM, 0)
    scroll:SetHeight(100) -- AdjustHeight
    dialog.scroll = scroll

    local content = _G.CreateFrame("Frame", nil, scroll)
    content:SetSize(DIALOG_WIDTH - 16 - SCROLLBAR_ROOM, 100)
    scroll:SetScrollChild(content)
    dialog.content = content

    dialog.rows = {}
    dialog.applyRows = {}
    local anchor = content
    for index, itemIndex in ipairs(DisplayOrder()) do
        local item = items[itemIndex]
        local check = _G.CreateFrame("CheckButton", nil, content, "UICheckButtonTemplate")
        do -- B121 family: the skin exists, it was simply never called.
            local Skin = _G.Aurora and _G.Aurora.Skin
            if Skin and Skin.UICheckButtonTemplate then
                Skin.UICheckButtonTemplate(check)
            end
        end
        check:SetSize(24, 24)
        -- Rows 2+ anchor to the previous row's description, which is indented
        -- 28px from the checkbox column — compensate to keep the column flush.
        if index == 1 then
            check:SetPoint("TOPLEFT", anchor, "TOPLEFT", 0, 0)
        else
            check:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", -28, -8)
        end

        -- The label hangs from the checkbox's top, not its middle, and the
        -- description hangs from the label's bottom, so a label that wraps
        -- (a long reason in brackets) pushes its description down instead of
        -- running over it (owner's run 2026-11-25, the group item's drag
        -- reason). A one-line label sits where it did: centred on the 24-high
        -- box, the description 22 below the box's top, as before.
        local label = content:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1")
        label:SetPoint("TOPLEFT", check, "TOPRIGHT", 4, -5)
        label:SetPoint("RIGHT", content, -4, 0)
        label:SetJustifyH("LEFT")
        label:SetJustifyV("TOP")
        check.label = label

        local desc = content:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Small")
        desc:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -3)
        desc:SetPoint("RIGHT", content, -4, 0)
        desc:SetJustifyH("LEFT")
        desc:SetTextColor(0.7, 0.7, 0.7)
        check.desc = desc

        check.item = item
        dialog.rows[index] = check
        dialog.applyRows[itemIndex] = check
        anchor = desc
    end
    dialog.lastDesc = anchor

    --[[ Centred as a pair, and Aurora-skinned.

         The buttons used to hang off the last description's BOTTOMLEFT, which
         left them flush left under a centred dialog. Centring on that anchor
         directly would still be ~14px off, because the description column is
         inset 44px from the dialog's left edge but only 16px from its right.

         So the row spans the dialog (LEFT/RIGHT) and takes its Y from the
         scroll frame's bottom (TOP) — the same mixed-point idiom `body`,
         `label` and `desc` above already use — and the buttons sit either side
         of its centre.

         The vertical chain scroll -> row -> apply -> hint has to stay intact:
         AdjustHeight sizes the dialog from the head, the scroll frame and this
         foot, so a break here leaves the buttons off the dialog. ]]
    local row = _G.CreateFrame("Frame", nil, dialog)
    row:SetHeight(24)
    row:SetPoint("TOP", scroll, "BOTTOM", 0, -14)
    row:SetPoint("LEFT", dialog, "LEFT")
    row:SetPoint("RIGHT", dialog, "RIGHT")

    local apply = _G.CreateFrame("Button", nil, dialog, "UIPanelButtonTemplate")
    apply:SetSize(140, 24)
    apply:SetPoint("RIGHT", row, "CENTER", -5, 0)
    apply:SetText("Apply selected")
    apply:SetScript("OnClick", function()
        NewDefaults:ApplySelected()
    end)
    dialog.apply = apply

    local later = _G.CreateFrame("Button", nil, dialog, "UIPanelButtonTemplate")
    later:SetSize(140, 24)
    later:SetPoint("LEFT", row, "CENTER", 5, 0)
    later:SetText("Keep my settings")
    later:SetScript("OnClick", function()
        dialog:Hide()
    end)

    -- Same omission as B121 in the install wizard: the skins existed and were
    -- never called, so the one dialog that greets an upgrading user was the one
    -- window that did not look like RealUI.
    local Skin = _G.Aurora and _G.Aurora.Skin
    if Skin and Skin.UIPanelButtonTemplate then
        Skin.UIPanelButtonTemplate(apply)
        Skin.UIPanelButtonTemplate(later)
    end

    local hint = dialog:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Small")
    hint:SetPoint("TOPLEFT", apply, "BOTTOMLEFT", 0, -8)
    hint:SetTextColor(0.5, 0.5, 0.5)
    hint:SetText("Reopen anytime with /realui newdefaults")
    dialog.hint = hint
end

-- Wrapped description text makes row heights variable, so the rows' height is
-- measured off the laid-out content rather than computed up front. The dialog
-- is the head (its top to the scroll frame's top), the scroll frame, and the
-- foot: 14 gap, the 24 button row, 8 gap, the hint, 16 margin.
local function AdjustHeight()
    if not (dialog and dialog:IsShown()) then return end
    local content, scroll = dialog.content, dialog.scroll
    local contentTop, rowsBottom = content:GetTop(), dialog.lastDesc:GetBottom()
    local dialogTop, scrollTop = dialog:GetTop(), scroll:GetTop()
    if not (contentTop and rowsBottom and dialogTop and scrollTop) then return end

    local rowsHeight = (contentTop - rowsBottom) + 4
    content:SetHeight(rowsHeight)

    local head = dialogTop - scrollTop
    local foot = 14 + 24 + 8 + (dialog.hint:GetStringHeight() or 10) + 16
    local room = _G.UIParent:GetHeight() - 2 * DIALOG_MARGIN - head - foot
    local scrollHeight = _G.math.max(60, _G.math.min(rowsHeight, room))
    scroll:SetHeight(scrollHeight)
    dialog:SetHeight(head + scrollHeight + foot)
    debug("dialog rows", rowsHeight, "shown", scrollHeight, "dialog", head + scrollHeight + foot)
end

function NewDefaults:ApplySelected()
    local appliedLabels, needsReload = {}, false
    for _, check in ipairs(dialog.applyRows) do
        if check:IsShown() and check:GetChecked() then
            local ok, err = _G.pcall(check.item.apply)
            if ok then
                appliedLabels[#appliedLabels + 1] = check.item.label
                needsReload = needsReload or check.item.needsReload
            else
                debug("apply failed", check.item.id, err)
                _G.print("|cff0099ffRealUI|r: could not apply \"" .. check.item.label .. "\"")
            end
        end
    end
    dialog:Hide()

    if #appliedLabels > 0 then
        _G.print("|cff0099ffRealUI|r: applied " .. #appliedLabels .. " new default(s).")
        if needsReload then
            RealUI:ReloadUIDialog()
        end
    end
end

-- ApplyInstallDefaults' test for one item: due in this run (always, or on a
-- first-time account for an account-scope item) and available now.
local function IsInstallDue(item, isFirstTimeAccount)
    local scope = item.installApply
    if not (scope == true or (scope == "account" and isFirstTimeAccount)) then
        return false
    end
    local okAvailable, available = Protected(item, "available")
    return okAvailable and available and true or false
end

--- Whether ApplyInstallDefaults will apply the item `id` in a run with this
--- first-time state: its own test, for a wizard stage to ask before Complete
--- (FramesStage: the `auraPlacement` item turns the player's rows on).
function NewDefaults:IsInstallDue(id, isFirstTimeAccount)
    for _, item in ipairs(items) do
        if item.id == id then
            return IsInstallDue(item, isFirstTimeAccount)
        end
    end
    return false
end

--- B126: apply the defaults the install wizard owns.
--
-- Finishing the wizard should leave the character on current defaults, so the
-- nudge that runs eight seconds later has nothing to offer. Items tagged
-- `installApply` are the ones no other install-path code reliably lands.
--
-- Called from InstallWizard:Complete, which is user-initiated and ends in a
-- reload — the same contract the rest of that function's writes use. Each apply
-- is pcall'd: a component that is loaded but not ready must not take the tail of
-- the wizard down with it.
--
-- X9 (task 9.5): an account-scope item applies on a first-time account only;
-- `Complete` passes the first-time state it captured before clearing the tag.
-- A first-time account also has the 4.3.0 round's defaults already (task 9.6),
-- so it sets the round's flag, but only in a build where the round is
-- complete: one missing an item has not given the account that item's default.
-- @param isFirstTimeAccount boolean  `db.global.tags.firsttime` as it was
--   when this wizard run began
-- @return number  how many items were applied
function NewDefaults:ApplyInstallDefaults(isFirstTimeAccount)
    local applied = 0
    for _, item in ipairs(items) do
        if IsInstallDue(item, isFirstTimeAccount) then
            local ok, err = _G.pcall(item.apply)
            if ok then
                applied = applied + 1
                debug("install-applied default", item.id)
            else
                debug("install-apply failed", item.id, err)
            end
        end
    end
    if isFirstTimeAccount and IsRoundComplete() and RealUI.db.global then
        RealUI.db.global.newDefaultsRound43 = true
        debug("4.3.0 round marked had: first-time account")
    end
    return applied
end

--- Show the popup. When `auto` is set, only detectably off-default items make
--- it worth interrupting; a fully up-to-date profile skips the popup entirely.
--- In an automatic showing `olderDue` and `roundDue` say whose once-gate is
--- open (see IsOffered); `/realui newdefaults` passes neither.
function NewDefaults:Show(auto, olderDue, roundDue)
    if not dialog then
        BuildDialog()
    end

    local anyDetectableOff = false
    -- What this showing did with the 4.3.0 round (MarksRound): a round item
    -- offered in a dialog that shows, or every round item available and
    -- applied here.
    local result = { roundOffered = false, roundSettled = true }
    for index, check in ipairs(dialog.rows) do
        local item = check.item
        local isRound = item.round == ROUND_43
        local ok, available, reason, final = Protected(item, "available")
        if not ok then
            available, reason, final = false, "could not be read", false
        end
        if available then
            check:Show()
            -- Rows are reused across opens; one disabled last time (say, before
            -- a switch to Large HuD) must come back live.
            check:Enable()
            check.label:SetText(RowLabel(item))
            check.desc:SetText(DescText(item))

            -- B126: three states, not two. `isApplied` returns nil when it
            -- cannot read the current value (frame not positioned yet, secret
            -- coordinates), and an indeterminate item used to render as a
            -- ticked one — visually identical to "this is off-default, fix it".
            -- That is a false positive with consequences: the user applies a
            -- change they may not have needed, and a nudge that fires with one
            -- genuine item plus one unreadable one reads as two faults.
            -- Indeterminate items are now shown unticked and labelled as such.
            local _, applied = Protected(item, "isApplied") -- an error reads as nil: unreadable
            if applied == true then
                check:SetChecked(false)
                check.label:SetText(RowLabel(item, "|cff00ff00(already applied)|r"))
            elseif applied == false then
                -- Off-default. Offered (pre-ticked, counted) only while the
                -- item's once-gate is open; otherwise shown unticked.
                local offered = IsOffered(item, auto, olderDue, roundDue)
                check:SetChecked(offered)
                anyDetectableOff = anyDetectableOff or offered
                if isRound then
                    result.roundSettled = false
                    result.roundOffered = result.roundOffered or offered
                end
            else
                check:SetChecked(false)
                check.label:SetText(RowLabel(item, "|cff808080(can't tell — tick to apply anyway)|r"))
                if isRound then result.roundSettled = false end
            end
        else
            -- A final "no" settles the item for the round (finding 3).
            if isRound and not final then result.roundSettled = false end
            check:Show()
            check:SetChecked(false)
            check:Disable()
            check.label:SetText(RowLabel(item, "|cff808080(" .. (reason or "component not loaded") .. ")|r"))
            check.desc:SetText(DescText(item))
        end
    end

    if auto and not anyDetectableOff then
        debug("auto-show skipped: nothing detectably off-default")
        return result
    end

    dialog.scroll:SetVerticalScroll(0)
    dialog:Show()
    _G.C_Timer.After(0, AdjustHeight)
    return result
end

-- Auto-show after login has settled and only for characters that finished the
-- install wizard (fresh installs get the new defaults natively and are skipped
-- by the detectable-items guard anyway). Two once-gates: the older items once
-- per character (`shownNewDefaults40`, set when the gate is used, as before),
-- the 4.3.0 round once per account (IsRoundDue; its flag set afterwards, only
-- when MarksRound says this showing settled the round).
--
-- In combat at the tick the showing waits for the end of combat (wave 3 bake
-- review, SHOULD 2): `editModeLayouts` is unavailable in combat without being
-- final, so a showing then could mark the round had without offering it. The
-- frame listens to one event at a time: the session's first
-- PLAYER_ENTERING_WORLD, then, only when the tick found combat,
-- PLAYER_REGEN_ENABLED; each is unregistered when it fires, so the showing
-- runs at most once per session, and a later loading screen does not touch a
-- wait already armed.
local function AutoShow()
    local dbc = RealUI.db and RealUI.db.char
    if not dbc or not dbc.init or not dbc.init.initialized then return end
    local olderDue = not dbc.shownNewDefaults40
    local roundDue = NewDefaults:IsRoundDue()
    if not (olderDue or roundDue) then return end
    dbc.shownNewDefaults40 = true
    local result = NewDefaults:Show(true, olderDue, roundDue)
    if roundDue and MarksRound(result) then
        RealUI.db.global.newDefaultsRound43 = true
        debug("4.3.0 round marked had")
    end
end

local eventFrame = _G.CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(self, event)
    self:UnregisterAllEvents()
    if event == "PLAYER_REGEN_ENABLED" then
        AutoShow()
        return
    end
    _G.C_Timer.After(8, function()
        if _G.InCombatLockdown() then
            debug("auto-show waits for the end of combat")
            self:RegisterEvent("PLAYER_REGEN_ENABLED")
            return
        end
        AutoShow()
    end)
end)
