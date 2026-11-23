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

     The engine never learns about Free and never writes `free`; nothing in
     this phase writes it either (seeding, reset and copy are phase 3).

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
