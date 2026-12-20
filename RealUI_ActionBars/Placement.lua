local _, private = ...
local AB = private.AB

--[[ B239 (spec: actionbars-free-placement), phase 1: the bar placement mode
     and the geometry accessor.

     Two records, one switch. `actionbars[id]` keeps the geometry the HuD
     layout engine writes (Integration.lua ApplyRealUILayout: position, rows,
     growHorizontal, growVertical, flyoutDirection). `actionbars[id].free`
     is the user's copy of those same five fields, absent until seeded.
     The profile's `placement` decides which one a bar is drawn from:

       "layout" — the engine owns bars 1-5 (the default, every 4.x release)
       "free"   — the user owns them, from `free` where it exists

     The engine never learns about Free and never writes `free`. Its only
     writers are the user actions below (phase 3: switch, seed, reset, copy)
     and the per-bar options (Options.lua), all through SeedFree.

     An absent `free` record falls back to the engine's record, and an absent
     field inside one falls back to the engine's field of the same name. It
     never means zero and never means "skip" (realui-spec-swap-gotchas.md,
     "absent value treated as do nothing"). ]]--

local MODE_LAYOUT, MODE_FREE = "layout", "free"

-- Bars whose geometry the engine owns, and so the only ones Free applies to.
-- Bar 6 (auto-placed until edited), the stance bar and the pet bar keep their
-- own user-owned `position` in both modes and have no `free` record.
local FREE_BARS = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true }

--- The stored mode, normalised: anything but "free" reads as "layout", so an
--- export made before this feature (no key) imports as the HuD layout.
function private.GetPlacement()
    local profile = AB.db and AB.db.profile
    if profile and profile.placement == MODE_FREE then
        return MODE_FREE
    end
    return MODE_LAYOUT
end

--- True when RealUI core is not loaded: the engine cannot run, so bars 1-5
--- are treated as Free (requirement 1.8).
function private.IsStandalone()
    return not _G.C_AddOns.IsAddOnLoaded("RealUI")
end

--- True when bars 1-5 are user-owned: the mode is Free, or the engine cannot
--- run at all.
function private.IsFree()
    return private.GetPlacement() == MODE_FREE or private.IsStandalone()
end

local function Pick(free, engine, key)
    local value = free and free[key]
    if value == nil then
        return engine and engine[key]
    end
    return value
end

--- Geometry the bar is drawn from, and whether the user owns it.
--
-- Returns the engine record itself (the same table, `false`) unless the bar
-- is one of 1-5, the bars are Free and a `free` record exists; then a fresh
-- read-only view of that record with every missing field taken from the
-- engine record, and `true`. Callers read `position.point/x/y`, `rows`,
-- `growHorizontal`, `growVertical` and `flyoutDirection` from the first
-- result and must not write to it.
function private.GetGeometry(id)
    local db = AB.dbActionBars.profile.actionbars[id]
    local free = db and db.free
    if not (FREE_BARS[id] and free and private.IsFree()) then
        return db, false
    end

    local freePos, enginePos = free.position, db.position
    return {
        position = {
            point = Pick(freePos, enginePos, "point"),
            x = Pick(freePos, enginePos, "x"),
            y = Pick(freePos, enginePos, "y"),
        },
        rows = Pick(free, db, "rows"),
        growHorizontal = Pick(free, db, "growHorizontal"),
        growVertical = Pick(free, db, "growVertical"),
        flyoutDirection = Pick(free, db, "flyoutDirection"),
    }, true
end

--- Name of the record bar `id` is drawn from, for /rab dump.
function private.GetGeometrySource(id)
    local db = AB.dbActionBars.profile.actionbars[id]
    if not FREE_BARS[id] then
        return ("actionbars[%d]"):format(id)
    end
    if not private.IsFree() then
        return ("actionbars[%d] (engine)"):format(id)
    end
    if db and db.free then
        return ("actionbars[%d].free (user, clamped)"):format(id)
    end
    return ("actionbars[%d] (engine; free mode but no free record yet)"):format(id)
end

-- Public: the stored mode ("layout" or "free"). The Position options
-- (RealUI_Config/ConfigBar.lua) and the install wizard's Free note read it.
function AB:GetPlacement() return private.GetPlacement() end
-- Public, read-only: for RealUI_Dev's free-placement test
-- (tests/ActionBars_FreePlacementTest.lua). Do not write to the result.
function AB:GetGeometry(id) return private.GetGeometry(id) end

--[[ Phase 3: switching, seeding and reset (active profile only).

     Seeding is a USER action, never a load-time one (design decision 4):
     it runs when the user switches to Free, resets, copies, or first edits
     a bar. The engine fields it copies are the ones the bar is drawn from
     in the HuD layout, as the last layout pass left them. All of it is a
     table copy inside the saved variables, so it is legal in combat; only
     the re-apply is queued. ]]--

local function Print(text)
    _G.print("|cff30d0ffRealUI ActionBars|r: " .. text)
end

--- A fresh copy of the five geometry fields of bar record `src` (an engine
--- record or a `free` record). Missing fields stay missing.
local function CopyGeometry(src)
    local pos = src.position or {}
    return {
        position = { point = pos.point, x = pos.x, y = pos.y },
        rows = src.rows,
        growHorizontal = src.growHorizontal,
        growVertical = src.growVertical,
        flyoutDirection = src.flyoutDirection,
    }
end

--- Seed bar `id`'s `free` record from its engine fields (active profile).
--
-- No record: create it as a copy of the engine fields. A record with a
-- missing field (a partial import, a hand edit): fill that field from the
-- engine's field of the same name, which is what the bar is drawn from
-- anyway (GetGeometry's per-field fallback), so nothing moves. Existing
-- fields are never overwritten. Returns the record, or nil for a bar that
-- has no Free record (6 and up).
--
-- Every writer of a bar's user geometry calls this first, so a write always
-- lands in a complete record.
function private.SeedFree(id)
    if not FREE_BARS[id] then return nil end
    local db = AB.dbActionBars.profile.actionbars[id]
    if not db then return nil end
    local engine = CopyGeometry(db)
    local free = db.free
    if not free then
        db.free = engine
        return engine
    end
    free.position = free.position or {}
    for _, key in _G.ipairs({ "point", "x", "y" }) do
        if free.position[key] == nil then free.position[key] = engine.position[key] end
    end
    for _, key in _G.ipairs({ "rows", "growHorizontal", "growVertical", "flyoutDirection" }) do
        if free[key] == nil then free[key] = engine[key] end
    end
    return free
end

--- One re-apply for a mode change: the engine pass (so the band's `info`
--- and the message follow the new mode), or the plain bar apply when the
--- engine cannot run (standalone, RealUI's database not ready). Queued.
local function QueueLayoutPass()
    private.QueueSecure(function()
        if not private.ApplyRealUILayout() then
            private.ApplyAllBars()
        end
    end)
end
-- B313 follow-up: the Enabled switch of bars 1 to 3 (Options.lua) queues it.
private.QueueLayoutPass = QueueLayoutPass

local function NotifyOptions()
    local registry = _G.LibStub("AceConfigRegistry-3.0", true)
    if registry then
        registry:NotifyChange("RealUI_ActionBars")
    end
end

--- Switch the active profile's bar placement mode.
--
-- To Free: seed every bar 1-5 that has no record (SeedFree), write the mode,
-- queue the layout pass. No bar moves: each starts from the geometry it is
-- drawn from now. Back to the HuD layout: write the mode and queue the same
-- pass; the `free` records are kept for the next switch. In combat the
-- writes happen at once and the pass waits for the end of combat, with one
-- chat line (as SetPageLayout does). While the addon is disabled only the
-- mode is written. Returns true, or false for an unknown mode.
function private.SetPlacement(mode)
    if mode ~= MODE_LAYOUT and mode ~= MODE_FREE then return false end
    if mode == MODE_FREE then
        for id = 1, 5 do
            if not AB.dbActionBars.profile.actionbars[id].free then
                private.SeedFree(id)
            end
        end
    end
    AB.db.profile.placement = mode
    -- Disabled (standing down for Bartender4): store the mode only. The
    -- band contract says there is no band then, so no engine pass runs and
    -- no message is sent; the bars pick the mode up when the addon runs.
    if not AB:IsEnabled() then
        NotifyOptions()
        return true
    end
    if _G.InCombatLockdown() then
        Print("bar placement changes when combat ends.")
    end
    QueueLayoutPass()
    NotifyOptions()
    -- Phase 5: bars 1-5 have movers in Free only (AF-D5).
    if private.RefreshMovers then private.RefreshMovers() end
    return true
end

--- Overwrite the `free` record of bar `id` (1-5), or of all of bars 1-5
--- when `id` is nil, with a copy of its engine fields, and queue the apply.
--- The bar returns to its stack slot and stays in Free. Returns true, or
--- false for a bar that has no Free record.
function private.ResetFreePositions(id)
    if id ~= nil and not FREE_BARS[id] then return false end
    for barID = 1, 5 do
        if id == nil or id == barID then
            local db = AB.dbActionBars.profile.actionbars[barID]
            db.free = CopyGeometry(db)
            private.RefreshBar(barID)
        end
    end
    if _G.InCombatLockdown() then
        Print("bar positions are reset when combat ends.")
    end
    NotifyOptions()
    return true
end

--[[ B285: "Reset position" for the three bars the player places in both
     modes: bar 6 (Naga), the stance bar and the pet bar. Active profile only.

     Bar 6 goes back to its automatic spot, as on a profile that never moved
     it: the shipped point with `auto = true`, which makes the next layout
     pass (Integration.lua PlaceNagaBar) place it again, with the grow
     directions that placement uses. Rows, size, scale and flyout stay. The
     stance and pet bars get their shipped point; size, padding and enabled
     stay. The values are written, not left for AceDB to fill in. Plain data;
     the apply is queued. Disabled (standing down for Bartender4): data only,
     as SetPlacement. ]]--

-- B369: bars 7 and 8 go back to their shipped point (no automatic spot).
local RESET_TARGETS = { [6] = true, [7] = true, [8] = true, stance = true, pet = true }

local function ShippedPosition(key)
    local ns = private.nsDefaults
    -- B313: the spot of the dock the stance bar is on (the row's is the
    -- shipped point above).
    if key == "stance" then return private.STANCE_DOCKS[private.GetStanceDock()] end
    if key == "pet" then return ns.PetBar.profile.position end
    return ns.ActionBars.profile.actionbars[key].position
end

--- Put bar 6, 7 or 8, "stance" or "pet" back on its default spot. Returns
--- true, or false for any other key.
function private.ResetBarPosition(key)
    if not RESET_TARGETS[key] then return false end
    local shipped = ShippedPosition(key)
    local position
    if key == "stance" then
        position = AB.dbStanceBar.profile.position
    elseif key == "pet" then
        position = AB.dbPetBar.profile.position
    else
        position = AB.dbActionBars.profile.actionbars[key].position
        if key == 6 then position.auto = true end
    end
    position.point, position.x, position.y = shipped.point, shipped.x, shipped.y
    if AB:IsEnabled() then
        if key == 6 then
            QueueLayoutPass()  -- PlaceNagaBar runs inside the engine pass
        elseif key == "stance" or key == "pet" then
            private.QueueSecure(private.BuildStancePetBars)
        else
            private.RefreshBar(key)
        end
        if _G.InCombatLockdown() then
            Print("bar positions are reset when combat ends.")
        end
    end
    NotifyOptions()
    return true
end

function AB:SetPlacement(mode) return private.SetPlacement(mode) end
function AB:ResetFreePositions(id) return private.ResetFreePositions(id) end

--[[ Writers into ANOTHER bars profile's raw saved variables.

     Two functions write a profile that is not the active one: the copy
     action (AF-D3) and the all-layouts bar switch (B272). Both go through
     the AceDB raw stores, `AB.db.profiles[name]` (root: `placement`) and
     `AB.dbActionBars.profiles[name]` (namespace "ActionBars": `actionbars`).
     AceDB applies its defaults when that profile is next made active, so a
     raw table only needs the keys being written.

     A profile that does not exist yet is NOT created. ProfileCoordinator
     seeds a new bars profile by copying the active one
     (ProfileCoordinator.lua:162-170, `ProfileExistsInRAB` decides "new"),
     and a raw table written here would make it look existing and skip that
     copy, so the new layout would start from defaults instead. Skipping is
     correct here only because of that seed: the copy carries the active
     profile's value, which the writer has just set.

     The two layout profiles are "RealUI" (DPS/Tank) and "RealUI-Healing"
     (Healing): RealUI/Core.lua:111-118 (profileToLayout / layoutToProfile),
     and the bars scope follows them (ProfileCoordinator.lua:105-110). A
     spec may also run a profile of its own (AF-D2, DualSpecSystem
     SetSpecProfile); with the scope link on, the bars profile follows it
     under the same name. ]]--

local LAYOUT_PROFILES = { "RealUI", "RealUI-Healing" }

--- The bars profiles a character-wide bar choice (B272) is written to: the
--- two layout profiles, then the profile each of this character's specs is
--- assigned (RealUI.DualSpecSystem:GetSpecProfile), deduplicated. Only the
--- layout profiles when RealUI core is not loaded.
local function CharacterProfiles()
    local names, seen = {}, {}
    local function add(name)
        if _G.type(name) == "string" and not seen[name] then
            seen[name] = true
            names[#names + 1] = name
        end
    end
    for _, name in _G.ipairs(LAYOUT_PROFILES) do add(name) end
    local RealUI = _G.RealUI
    local dualSpec = RealUI and RealUI.DualSpecSystem
    local specs = RealUI and RealUI.charInfo and RealUI.charInfo.specs
    if dualSpec and dualSpec.GetSpecProfile and specs then
        for specIndex = 1, #specs do add(dualSpec:GetSpecProfile(specIndex)) end
    end
    return names
end

--- True when bars profile `name` exists in the saved variables, by the
--- same test ProfileCoordinator uses (ProfileExistsInRAB): a root profile,
--- a profile in any namespace, or a character assigned to it.
local function ProfileExists(name)
    local sv = AB.db.sv
    if _G.type(sv.profiles) == "table" and sv.profiles[name] ~= nil then return true end
    if _G.type(sv.namespaces) == "table" then
        for _, ns in _G.next, sv.namespaces do
            if _G.type(ns) == "table" and _G.type(ns.profiles) == "table" and ns.profiles[name] ~= nil then
                return true
            end
        end
    end
    if _G.type(sv.profileKeys) == "table" then
        for _, assigned in _G.next, sv.profileKeys do
            if assigned == name then return true end
        end
    end
    return false
end

--- The raw `actionbars` table of an existing, non-active bars profile,
--- created when absent (and the namespace profile table with it). Nil when
--- the profile does not exist.
local function RawActionBars(name)
    if not ProfileExists(name) then return nil end
    local profiles = AB.dbActionBars.profiles
    profiles[name] = profiles[name] or {}
    profiles[name].actionbars = profiles[name].actionbars or {}
    return profiles[name].actionbars
end

--- The bars profile of the other RealUI layout, or nil and a reason:
--- "standalone" (RealUI core not loaded) or "shared" (the scope link is off,
--- so one bars profile serves both layouts).
function private.GetOtherLayoutProfile()
    local RealUI = _G.RealUI
    if private.IsStandalone() or not RealUI then return nil, "standalone" end
    local coordinator = RealUI.ProfileCoordinator
    if coordinator and coordinator.IsScopeLinked
        and not coordinator:IsScopeLinked(coordinator.SCOPE_ACTIONBARS) then
        return nil, "shared"
    end
    local other = (RealUI.cLayout == 2) and 1 or 2
    return LAYOUT_PROFILES[other]
end

--- Copy writer (AF-D3): write the active profile's mode and a copy of each
--- of bars 1-5's `free` record into bars profile `profileName`.
--
-- The active bars are seeded first (SeedFree), so every bar has a complete
-- record to copy and none falls back to the other layout's engine fields.
-- X and Y are converted by this profile's scale over the target's, so the
-- anchored corner lands on the same screen point when the two scales
-- differ. Nothing changes on screen: no apply is queued. Pure data, so it
-- also runs in combat.
--
-- Tables created in the target when absent: its namespace profile table,
-- `actionbars`, `actionbars[id]` for bars 1-5, and its root profile table.
-- Each target `free` is replaced whole. Returns true, or false and a
-- reason (no name, the active profile, a profile that does not exist yet).
function private.CopyFreePositionsTo(profileName)
    -- Every refusal prints one line: the options button ignores the result.
    if _G.type(profileName) ~= "string" or profileName == "" then
        Print("nothing copied: there is no other layout profile to copy to.")
        return false, "no profile name"
    end
    if profileName == AB.db:GetCurrentProfile() then
        Print(("nothing copied: %s is the bar profile in use now."):format(profileName))
        return false, "that is the active profile"
    end
    local targetBars = RawActionBars(profileName)
    if not targetBars then
        Print(("%s has no bar profile yet; it will start as a copy of this one."):format(profileName))
        return false, "profile does not exist"
    end

    AB.db.profiles[profileName] = AB.db.profiles[profileName] or {}
    AB.db.profiles[profileName].placement = private.GetPlacement()

    for id = 1, 5 do
        local source = private.SeedFree(id)
        local sourceScale = AB.dbActionBars.profile.actionbars[id].scale or 1
        targetBars[id] = targetBars[id] or {}
        local targetScale = targetBars[id].scale
            or private.nsDefaults.ActionBars.profile.actionbars[id].scale or 1
        local copy = CopyGeometry(source)
        copy.position.x = copy.position.x * sourceScale / targetScale
        copy.position.y = copy.position.y * sourceScale / targetScale
        targetBars[id].free = copy
    end
    Print(("bar placement and Free positions copied to %s."):format(profileName))
    return true
end

--- B272 writer: switch bar `id` on or off in the active bars profile and in
--- every profile of CharacterProfiles (both layout profiles and each spec's
--- own), so a spec swap does not change it.
--
-- The active profile is written through AceDB as usual; the others, where
-- not the active one, through the raw store. A profile that does not exist
-- yet is skipped (see the block above): it will be created as a copy of
-- the active one. Tables created in
-- an existing one when absent: its namespace profile table, `actionbars`,
-- and `actionbars[id]`. Then the bar is refreshed (queued in combat). No
-- layout pass for bar 6: it is not part of the stack or the band, and the
-- engine places its automatic spot on every pass whether it is enabled or
-- not. B313 follow-up: bars 1 to 3 get the layout pass instead, while the
-- addon runs (every caller passes 6 today).
--
-- Returns true and the list of profile names written (the active first),
-- or false for a bar that does not exist.
function private.SetBarEnabledAllLayouts(id, enabled)
    enabled = enabled and true or false
    local active = AB.dbActionBars.profile.actionbars[id]
    if not active then return false end

    local current = AB.db:GetCurrentProfile()
    active.enabled = enabled
    local written = { current }
    for _, name in _G.ipairs(CharacterProfiles()) do
        if name ~= current then
            local bars = RawActionBars(name)
            if bars then
                bars[id] = bars[id] or {}
                bars[id].enabled = enabled
                written[#written + 1] = name
            end
        end
    end
    -- B313 follow-up: a centre bar on or off changes the stack, the band and
    -- the bar a stance column hangs from (FindLowestCentreBar), all decided in
    -- the engine pass; the other bars keep the plain re-apply. Disabled
    -- (standing down for Bartender4): no pass, no band and no message, as
    -- SetPlacement; RefreshBar finds no bar then.
    if id <= 3 and AB:IsEnabled() then
        if _G.InCombatLockdown() then
            Print("bar changes apply when combat ends.")
        end
        QueueLayoutPass()
    else
        private.RefreshBar(id)
    end
    return true, written
end

--- B313 writer, the setup wizard's: put the stance bar on `dock` at that
--- dock's spot in the active bars profile (SetStanceDock, which queues the
--- rebuild) and, as B272 does, in every other existing profile of
--- CharacterProfiles through the raw store (namespace "StanceBar": `dock`
--- and the whole `position`). A profile that does not exist yet is skipped:
--- it will be created as a copy of the active one. Returns true and the
--- names written (the active first), or false for an unknown dock.
function private.SetStanceDockAllLayouts(dock)
    local dockInfo = private.STANCE_DOCKS[dock]
    if not (dockInfo and private.SetStanceDock(dock)) then return false end
    local current = AB.db:GetCurrentProfile()
    local written = { current }
    local profiles = AB.dbStanceBar.profiles
    for _, name in _G.ipairs(CharacterProfiles()) do
        if name ~= current and ProfileExists(name) then
            profiles[name] = profiles[name] or {}
            profiles[name].dock = dock
            profiles[name].position = { point = dockInfo.point, x = dockInfo.x, y = dockInfo.y }
            written[#written + 1] = name
        end
    end
    return true, written
end

function AB:SetStanceDockAllLayouts(dock) return private.SetStanceDockAllLayouts(dock) end
function AB:GetOtherLayoutProfile() return private.GetOtherLayoutProfile() end
function AB:CopyFreePositionsTo(profileName) return private.CopyFreePositionsTo(profileName) end
function AB:SetBarEnabledAllLayouts(id, enabled) return private.SetBarEnabledAllLayouts(id, enabled) end
