-- ActionBars_FreePlacementTest.lua
-- B239 (spec actionbars-free-placement, task 3.7): the data rules of Free
-- bar placement in RealUI_ActionBars.
-- Usage: /realdev abfreeplacement
--
-- Checks: the default mode; switching to Free seeds bars 1-5 with a copy of
-- the five engine fields and moves no bar; a missing record and a missing
-- field fall back to the engine's; the first options edit completes a
-- partial record; reset (one bar, all bars, refused ids); the Scale
-- conversion (bars 1-5 in Free, bar 6 once placed by hand, none in the HuD
-- layout); AB:GetLayoutBand()'s info in both modes; the Vertical baseline of
-- the bottom bars (LB-D19: a 4.2.x Healing store raises them by 0); the
-- movers' data rules (phase 5: which bars get a mover in each mode, the drop
-- arithmetic round-trips every placed bar's saved offsets, and the pixel snap
-- moves a corner by less than one physical pixel; a drop is written only on
-- the profile and record it started on; the X/Y sliders reach the screen).
-- It shows no mover and drags nothing.
--
-- Not covered here (CHECKPOINT C's manual part): the copy action and the
-- all-layouts bar switch, which write ANOTHER profile's saved variables.
--
-- It writes the ACTIVE bars profile only, and puts back what it changed when
-- it finishes, also after an error: the mode, bars 1-5's `free` records, the
-- scale of bars 1-6 and bar 6's position. It refuses to start in combat.
-- Bars are re-applied while it runs (out of combat), so they may flicker.

local _, ns = ... -- luacheck: ignore

local EPSILON = 0.01

local function GetAB()
    local AceAddon = _G.LibStub("AceAddon-3.0", true)
    local AB = AceAddon and AceAddon:GetAddon("RealUIActionBars", true)
    if AB and AB:IsEnabled() and AB.SetPlacement and AB.GetGeometry then
        return AB
    end
end

local function DeepCopy(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for k, v in _G.next, value do copy[k] = DeepCopy(v) end
    return copy
end

local function Near(a, b)
    return type(a) == "number" and type(b) == "number" and _G.math.abs(a - b) < EPSILON
end

--- The bar's grow-origin corner in UIParent units (the point its saved
--- offsets anchor), from its on-screen rect.
local function CornerOf(bar, geometry)
    local left, bottom, width, height = bar:GetRect()
    if not left then return nil end
    local ratio = bar:GetEffectiveScale() / _G.UIParent:GetEffectiveScale()
    local x = (geometry.growHorizontal == "LEFT") and (left + width) or left
    local y = (geometry.growVertical == "UP") and bottom or (bottom + height)
    return x * ratio, y * ratio
end

local GEOMETRY_FIELDS = { "rows", "growHorizontal", "growVertical", "flyoutDirection" }
local POSITION_FIELDS = { "point", "x", "y" }

--- Snapshot of everything the test may change, raw (no AceDB defaults).
local function Snapshot(AB)
    local bars = AB.dbActionBars.profile.actionbars
    local saved = {
        placement = _G.rawget(AB.db.profile, "placement"),
        mode = AB:GetPlacement(),
        free = {},
        scale = {},
        naga = DeepCopy(_G.rawget(bars[6], "position")),
    }
    for id = 1, 6 do
        if id <= 5 then saved.free[id] = DeepCopy(_G.rawget(bars[id], "free")) end
        saved.scale[id] = _G.rawget(bars[id], "scale")
    end
    return saved
end

local function PutBack(AB, saved)
    local bars = AB.dbActionBars.profile.actionbars
    AB.db.profile.placement = saved.placement
    for id = 1, 6 do
        if id <= 5 then bars[id].free = DeepCopy(saved.free[id]) end
        bars[id].scale = saved.scale[id]
    end
    bars[6].position = DeepCopy(saved.naga)
end

local function Restore(AB, saved)
    -- 1. The raw values first, so the layout pass below computes the engine
    --    offsets for the original scales (Integration.lua divides by scale),
    --    also after an error thrown between a scale change and its reset.
    PutBack(AB, saved)
    -- 2. The mode through the setter: its pass leaves the band's info in the
    --    original mode. Switching to Free may seed records...
    AB:SetPlacement(saved.mode)
    -- 3. ...so put the raw values back once more, and redraw every bar.
    PutBack(AB, saved)
    for id = 1, 6 do AB:RefreshBar(id) end
end

--[[ The check groups, in the order RunChecks calls them. Split out of one
     RunChecks for the luacheck complexity limit (AF-D18); the checks, their
     order and their lines are unchanged. ]]

--- 1. The default mode.
local function CheckMode(AB, fail, bars, options)
    -- 1. Default mode, and the reading of a value that is not "free".
    if AB.db.defaults.profile.placement ~= "layout" then
        fail("default placement is %s, expected layout", _G.tostring(AB.db.defaults.profile.placement))
    end
    AB.db.profile.placement = nil
    if AB:GetPlacement() ~= "layout" then fail("no stored mode does not read as layout") end
    AB.db.profile.placement = "bogus"
    if AB:GetPlacement() ~= "layout" then fail("an unknown mode does not read as layout") end
    AB:SetPlacement("layout")
    if AB:SetPlacement("bogus") ~= false then fail("SetPlacement accepted an unknown mode") end
end

--- 2. The switch to Free: the seed, no bar moves, the band info.
local function CheckSeed(AB, fail, bars, options)
    -- 2. Switching to Free seeds bars 1-5 from the engine fields, moves no
    --    bar, and the band reports the virtual stack.
    -- The engine fields are read BEFORE the switch: the switch's own layout
    -- pass may rewrite them after the seed.
    local before, engineBefore = {}, {}
    for id = 1, 5 do
        bars[id].free = nil
        engineBefore[id] = DeepCopy(bars[id])
        local bar = AB.bars[id]
        before[id] = bar and { bar:GetRect() }
    end
    local _, infoLayout = AB:GetLayoutBand()
    AB:SetPlacement("free")
    for id = 1, 5 do
        local db, free, engine = bars[id], bars[id].free, engineBefore[id]
        if type(free) ~= "table" then
            fail("bar %d: no free record after switching to Free", id)
        else
            if free.position == db.position then fail("bar %d: free.position is the engine table, not a copy", id) end
            for _, key in _G.ipairs(POSITION_FIELDS) do
                if free.position[key] ~= engine.position[key] then
                    fail("bar %d: seeded position.%s %s, engine %s", id, key,
                        _G.tostring(free.position[key]), _G.tostring(engine.position[key]))
                end
            end
            for _, key in _G.ipairs(GEOMETRY_FIELDS) do
                if free[key] ~= engine[key] then
                    fail("bar %d: seeded %s %s, engine %s", id, key, _G.tostring(free[key]), _G.tostring(engine[key]))
                end
            end
            local _, userOwned = AB:GetGeometry(id)
            if not userOwned then fail("bar %d: not user-owned in Free with a record", id) end
        end
        local bar = AB.bars[id]
        if bar and before[id] and before[id][1] and db.enabled then
            local after = { bar:GetRect() }
            for i = 1, 4 do
                if not Near(before[id][i], after[i]) then
                    fail("bar %d: rect value %d moved from %s to %s on the switch to Free", id, i,
                        _G.tostring(before[id][i]), _G.tostring(after[i]))
                end
            end
        end
    end
    local _, infoFree = AB:GetLayoutBand()
    if not (infoLayout and infoFree) then
        _G.print("|cffffcc00[SKIP]|r band info: no layout band (RealUI core not loaded, or no pass yet)")
    else
        if infoLayout.placement ~= "layout" or infoLayout.virtual ~= false then
            fail("band info in the HuD layout: placement=%s virtual=%s", _G.tostring(infoLayout.placement),
                _G.tostring(infoLayout.virtual))
        end
        if infoFree.placement ~= "free" or infoFree.virtual ~= true then
            fail("band info in Free: placement=%s virtual=%s", _G.tostring(infoFree.placement),
                _G.tostring(infoFree.virtual))
        end
        if not (Near(infoLayout.height, infoFree.height) and Near(infoLayout.width, infoFree.width)) then
            fail("band size differs between the modes: %s x %s, then %s x %s",
                _G.tostring(infoLayout.width), _G.tostring(infoLayout.height),
                _G.tostring(infoFree.width), _G.tostring(infoFree.height))
        end
    end
end

--- 3, 4 and 4b. Fallback to the engine record and fields, the first edit.
local function CheckFallback(AB, fail, bars, options)
    -- 3. A missing record falls back to the engine record itself.
    bars[2].free = nil
    local geometry, userOwned = AB:GetGeometry(2)
    if geometry ~= bars[2] or userOwned then
        fail("bar 2 with no record: not drawn from its engine record (userOwned=%s)", _G.tostring(userOwned))
    end

    -- 4. A missing field falls back to the engine's field of the same name.
    bars[2].free = { position = { point = "CENTER" }, rows = 2 }
    geometry, userOwned = AB:GetGeometry(2)
    if not userOwned then fail("bar 2 with a partial record: not user-owned") end
    if geometry.position.point ~= "CENTER" or geometry.rows ~= 2 then
        fail("bar 2 partial record: its own fields not used (point=%s rows=%s)",
            _G.tostring(geometry.position.point), _G.tostring(geometry.rows))
    end
    if geometry.position.x ~= bars[2].position.x or geometry.position.y ~= bars[2].position.y then
        fail("bar 2 partial record: x/y did not fall back to the engine's")
    end
    for _, key in _G.ipairs({ "growHorizontal", "growVertical", "flyoutDirection" }) do
        if geometry[key] ~= bars[2][key] then fail("bar 2 partial record: %s did not fall back", key) end
    end

    -- 4b. The first options edit completes the partial record, keeping the
    --     fields it had, and writes no engine field.
    local engineX = bars[2].position.x
    options.args.bar2.args.position.args.y.set(nil, 10)
    local free = bars[2].free
    if free.position.y ~= 10 then fail("bar 2: the Y option did not write free.position.y") end
    if free.position.point ~= "CENTER" or free.rows ~= 2 then fail("bar 2: the edit overwrote existing free fields") end
    if free.position.x ~= engineX or free.growHorizontal ~= bars[2].growHorizontal
        or free.growVertical ~= bars[2].growVertical or free.flyoutDirection ~= bars[2].flyoutDirection then
        fail("bar 2: the edit did not complete the record from the engine fields")
    end
    if bars[2].position.x ~= engineX then fail("bar 2: the Y option wrote the engine position") end
end

--- 5. Reset.
local function CheckReset(AB, fail, bars, options)
    -- 5. Reset: one bar, all bars, refused ids.
    bars[3].free.position.x = bars[3].position.x + 50
    bars[4].free.position.x = bars[4].position.x + 50
    if not AB:ResetFreePositions(3) then fail("ResetFreePositions(3) refused") end
    if bars[3].free.position.x ~= bars[3].position.x then fail("bar 3: reset did not restore the engine x") end
    if bars[4].free.position.x ~= bars[4].position.x + 50 then fail("bar 4: reset of bar 3 touched bar 4") end
    AB:ResetFreePositions()
    for id = 1, 5 do
        for _, key in _G.ipairs(POSITION_FIELDS) do
            if bars[id].free.position[key] ~= bars[id].position[key] then
                fail("bar %d: reset all left position.%s off the engine's", id, key)
            end
        end
        for _, key in _G.ipairs(GEOMETRY_FIELDS) do
            if bars[id].free[key] ~= bars[id][key] then fail("bar %d: reset all left %s off the engine's", id, key) end
        end
    end
    if AB:ResetFreePositions(6) ~= false or AB:ResetFreePositions(0) ~= false then
        fail("ResetFreePositions accepted a bar outside 1-5")
    end
end

--- 6. The Scale conversion in Free, and bar 6 placed by hand. Returns bar 3's
--- Scale setter and the two scales the HuD layout check reuses.
local function CheckScaleFree(AB, fail, bars, options)
    -- 6. Scale conversion. Bar 3 in Free: offsets scale by old over new and
    --    the anchored corner stays on screen. The new scale is SMALLER, so
    --    the Free screen clamp cannot move the bar and fake a failure.
    local scaleSet = options.args.bar3.args.scale.set
    local oldScale = bars[3].scale or 1
    local newScale = (_G.math.abs(oldScale - 0.8) < EPSILON) and 0.7 or 0.8
    local x0, y0 = bars[3].free.position.x, bars[3].free.position.y
    local cornerX, cornerY = CornerOf(AB.bars[3], AB:GetGeometry(3))
    scaleSet(nil, newScale)
    if not (Near(bars[3].free.position.x, x0 * oldScale / newScale)
        and Near(bars[3].free.position.y, y0 * oldScale / newScale)) then
        fail("bar 3 Free: scale %.2f -> %.2f gave x,y %s,%s, expected %.2f,%.2f", oldScale, newScale,
            _G.tostring(bars[3].free.position.x), _G.tostring(bars[3].free.position.y),
            x0 * oldScale / newScale, y0 * oldScale / newScale)
    end
    if cornerX and bars[3].enabled then
        local afterX, afterY = CornerOf(AB.bars[3], AB:GetGeometry(3))
        if not (afterX and _G.math.abs(afterX - cornerX) < 0.5 and _G.math.abs(afterY - cornerY) < 0.5) then
            fail("bar 3 Free: anchored corner moved from %.2f,%.2f to %s,%s", cornerX, cornerY,
                _G.tostring(afterX), _G.tostring(afterY))
        end
    end
    scaleSet(nil, oldScale)

    -- Bar 6 placed by hand: its own position converts.
    bars[6].position = { point = "BOTTOM", x = 300, y = 120, auto = false }
    local naga = options.args.bar6.args.scale.set
    local nagaScale = bars[6].scale or 1
    local nagaNew = (_G.math.abs(nagaScale - 0.8) < EPSILON) and 0.7 or 0.8
    naga(nil, nagaNew)
    if not (Near(bars[6].position.x, 300 * nagaScale / nagaNew) and Near(bars[6].position.y, 120 * nagaScale / nagaNew)) then
        fail("bar 6 placed by hand: scale gave x,y %s,%s", _G.tostring(bars[6].position.x), _G.tostring(bars[6].position.y))
    end
    return scaleSet, oldScale, newScale
end

--- 7. LB-D19, the Vertical baseline.
local function CheckVerticalBaseline(AB, fail, bars, options)
    -- 7. LB-D19: the Vertical baseline the bottom bars are measured against
    --    (Integration.lua GetVerticalBaseline -> RealUI core). Data only, on
    --    made-up stores; no profile is read or written. Raise = max(0,
    --    stored - baseline).
    local HP = _G.RealUI and _G.RealUI.HuDPositioning
    local oldHeal, newHeal
    if HP and HP.GetActionBarsYState then
        -- Not `HP and HP:Get...()`: an `and` keeps only the first return.
        local _
        _, _, oldHeal, newHeal = HP:GetActionBarsYState(2, nil)
    end
    if not (oldHeal and newHeal) then
        _G.print("|cffffcc00[SKIP]|r vertical baseline: RealUI core has no GetActionBarsYState, or it is not calculated yet")
    else
        local function Raise(store)
            local _, baseline = HP:GetActionBarsYState(2, store)
            return _G.math.max(0, (store.ActionBarsY or newHeal) - baseline)
        end
        local marker = HP.BAR_Y_MARKER or "barGapDefault"
        local cases = {
            { "4.2.x Healing, untouched", { ActionBarsY = oldHeal }, 0 },
            { "4.2.x Healing, moved +20.5", { ActionBarsY = oldHeal + 20.5 }, 20.5 },
            { "4.3.0 Healing, no value", {}, 0 },
            { "4.3.0 Healing, marked", { ActionBarsY = newHeal, [marker] = true }, 0 },
        }
        for _, case in _G.ipairs(cases) do
            local got = Raise(case[2])
            if not Near(got, case[3]) then
                fail("vertical baseline, %s: bottom raise %.2f, expected %.2f", case[1], got, case[3])
            end
        end
    end
end

--- The Scale option in the HuD layout.
local function CheckScaleLayout(AB, fail, bars, scaleSet, oldScale, newScale)
    -- HuD layout: bars 1-5 are the engine's, nothing converts.
    AB:SetPlacement("layout")
    local freeX, engX = bars[3].free.position.x, bars[3].position.x
    scaleSet(nil, newScale)
    if bars[3].free.position.x ~= freeX or bars[3].position.x ~= engX then
        fail("bar 3 in the HuD layout: the Scale option converted an offset")
    end
    scaleSet(nil, oldScale)
end

--- 8. Movers: which bars get one.
local function CheckMoverEligibility(AB, fail, bars, options)
    -- Which bars get a mover (AF-D5): bars 1-5 in Free only; 6, stance, pet
    -- in both modes, enabled only. The mode is "layout" here (step above).
    local function CheckEligible(mode)
        for _, t in _G.ipairs(AB:GetMoverTargets()) do
            if _G.type(t.key) == "number" then
                local enabled = bars[t.key].enabled and true or false
                local want = enabled and (t.key > 5 or mode == "free")
                if t.eligible ~= want then
                    fail("mover eligibility in %s: bar %d is %s, expected %s", mode, t.key,
                        _G.tostring(t.eligible), _G.tostring(want))
                end
            end
        end
    end
    CheckEligible("layout")
    AB:SetPlacement("free")
    CheckEligible("free")
end

--- 8. Movers: the drop arithmetic and the pixel snap.
local function CheckDropArithmetic(AB, fail, bars, options)
    -- The drop arithmetic, run on each placed frame's own rect, gives back
    -- its saved offsets; the pixel snap moves the corner by less than one
    -- physical pixel. Hidden frames keep their anchor, so they count too.
    local uiScale = _G.UIParent:GetEffectiveScale()
    local pixel = _G.PixelUtil and _G.PixelUtil.GetPixelToUIUnitFactor
        and (_G.PixelUtil.GetPixelToUIUnitFactor() / uiScale) or nil
    for _, t in _G.ipairs(AB:GetMoverTargets()) do
        local frame = t.frame
        local left, bottom, width, height
        if frame then left, bottom, width, height = frame:GetRect() end
        if left and t.point and _G.type(t.x) == "number" and _G.type(t.y) == "number" then
            local ratio = frame:GetEffectiveScale() / uiScale
            left, bottom, width, height = left * ratio, bottom * ratio, width * ratio, height * ratio
            local scale = frame:GetScale()
            local x, y = AB:RectToOffsets(left, bottom, width, height, t.corner, t.point, scale)
            if not (_G.math.abs(x - t.x) < 0.05 and _G.math.abs(y - t.y) < 0.05) then
                fail("mover drop arithmetic, %s: %.2f,%.2f from its rect, saved %.2f,%.2f (clamped to the screen?)",
                    _G.tostring(t.key), x, y, t.x, t.y)
            end
            if pixel then
                local sx, sy = AB:RectToOffsets(left, bottom, width, height, t.corner, t.point, scale, true)
                if _G.math.abs(sx - x) * scale > pixel + 0.001 or _G.math.abs(sy - y) * scale > pixel + 0.001 then
                    fail("mover pixel snap, %s: moved the corner by more than one pixel", _G.tostring(t.key))
                end
            end
        end
    end
end

--- 8. Movers: the drop guard.
local function CheckDropGuard(AB, fail, bars, options)
    -- The drop guard (review finding 1): a drop is written only on the
    -- profile and record table the drag started on. Made-up state, no drag.
    if AB.WouldDropWrite and AB.GetMoverRecord then
        local current = AB.db:GetCurrentProfile()
        for _, key in _G.ipairs({ 2, 6, "stance", "pet" }) do
            local record = AB:GetMoverRecord(key)
            if not AB:WouldDropWrite(key, current, record) then
                fail("drop guard, %s: refused a drop on the profile and record it started on", _G.tostring(key))
            end
            if AB:WouldDropWrite(key, current .. " (another profile)", record) then
                fail("drop guard, %s: would write after the bars profile changed", _G.tostring(key))
            end
            if AB:WouldDropWrite(key, current, {}) then
                fail("drop guard, %s: would write after the record table was replaced", _G.tostring(key))
            end
        end
    else
        _G.print("|cffffcc00[SKIP]|r drop guard: RealUI_ActionBars without the guard accessors")
    end
end

--- 8. Movers: the X/Y slider limits.
local function CheckSliderLimits(AB, fail, bars, options)
    -- The X/Y slider limits (review finding 5): at least 2000, at least the
    -- screen's larger side over the smallest bar scale, and every saved
    -- offset of a placed frame inside them.
    local limitWant = _G.math.max(2000, _G.math.ceil(_G.math.max(_G.UIParent:GetWidth(),
        _G.UIParent:GetHeight()) / 0.5))
    local sliders = {
        bar4 = options.args.bar4 and options.args.bar4.args.position.args,
        stance = options.args.stance and options.args.stance.args.position.args,
        pet = options.args.pet and options.args.pet.args.position.args,
    }
    for name, args in _G.pairs(sliders) do
        for _, axis in _G.ipairs({ "x", "y" }) do
            local slider = args[axis]
            if not (slider.max >= limitWant and slider.min == -slider.max) then
                fail("%s %s slider: %s..%s, expected at least -%d..%d", name, axis,
                    _G.tostring(slider.min), _G.tostring(slider.max), limitWant, limitWant)
            end
        end
    end
    local limit = sliders.bar4 and sliders.bar4.x.max or limitWant
    for _, t in _G.ipairs(AB:GetMoverTargets()) do
        if _G.type(t.x) == "number" and _G.type(t.y) == "number"
            and (_G.math.abs(t.x) > limit or _G.math.abs(t.y) > limit) then
            fail("%s: saved offset %.1f,%.1f is outside the X/Y sliders (±%d)", _G.tostring(t.key), t.x, t.y, limit)
        end
    end
end

local function RunChecks(AB, fail)
    local bars = AB.dbActionBars.profile.actionbars
    local options = AB:GetConfigOptions()

    CheckMode(AB, fail, bars, options)
    CheckSeed(AB, fail, bars, options)
    CheckFallback(AB, fail, bars, options)
    CheckReset(AB, fail, bars, options)
    local scaleSet, oldScale, newScale = CheckScaleFree(AB, fail, bars, options)
    CheckVerticalBaseline(AB, fail, bars, options)
    CheckScaleLayout(AB, fail, bars, scaleSet, oldScale, newScale)

    -- 8. Movers (phase 5), data only: no mover is shown, nothing is dragged.
    if not (AB.GetMoverTargets and AB.RectToOffsets) then
        _G.print("|cffffcc00[SKIP]|r movers: RealUI_ActionBars without Movers.lua")
        return
    end
    CheckMoverEligibility(AB, fail, bars, options)
    CheckDropArithmetic(AB, fail, bars, options)
    CheckDropGuard(AB, fail, bars, options)
    CheckSliderLimits(AB, fail, bars, options)
end

function ns.commands:abfreeplacement()
    if _G.InCombatLockdown() then
        _G.print("|cffff0000[FAIL]|r abfreeplacement: refused in combat; run it out of combat.")
        return false
    end
    local AB = GetAB()
    if not AB then
        _G.print("|cffff0000[FAIL]|r abfreeplacement: RealUI_ActionBars (with Free placement) not loaded or not enabled.")
        return false
    end

    local failures = 0
    local function fail(fmt, ...)
        failures = failures + 1
        _G.print("|cffff0000[FAIL]|r " .. fmt:format(...))
    end

    local saved = Snapshot(AB)
    local ok, err = _G.pcall(RunChecks, AB, fail)
    Restore(AB, saved)
    if not ok then
        fail("abfreeplacement stopped on an error: %s", _G.tostring(err))
    end

    if failures == 0 then
        _G.print(("|cff00ff00[PASS]|r B239 free placement: data rules correct (mode restored: %s)"):format(AB:GetPlacement()))
    else
        _G.print(("|cffff0000[FAIL]|r B239 free placement: %d failures (mode restored: %s)"):format(failures, AB:GetPlacement()))
    end
    return failures == 0
end
