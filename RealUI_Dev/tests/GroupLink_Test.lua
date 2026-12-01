local _, ns = ... -- luacheck: ignore

-- GroupLink_Test.lua
-- layout-blueprint task 5.10: the group link against the bar arrangements.
-- Usage: /realdev grouplink
--
-- Out of combat only. It cycles the four Center choices, each in both bar
-- orders, on the CURRENT layout, and after each one checks:
--   * the link frame covers the band frame (within 0.5);
--   * correctness property 1: the raid and party anchors' offsets from
--     RealUIGroupLink are the same in every step (within 0.5); with the
--     linked default that is BOTTOM 0,4;
--   * property 2: a full 40-player raid block (8 columns), centred on the
--     link with its bottom 4 above the band's lower edge, does not intersect
--     main bars 1 to 3. A step where it does but the band-too-small note is
--     due (band height below the block, task 5.9) reports NOTE, not FAIL;
--   * property 13, on the previews as they are today: the 20-player preview
--     (4 groups) and the party preview are centred on the link (within 0.5)
--     with their bottom edge 4 above the band's lower edge (within 0.5). The
--     previews are sized to their cells (review finding 5), so this is the
--     cells' position. The 1, 5 and 8 group counts need the 40-player preview
--     (task 4.2) and are not checked yet.
--   * property 14 (layout-blueprint group 14, LB-D19): the band is 166 high
--     (within 0.5) in every step, on the layout the test runs on; run it on
--     each layout. SKIP when this layout's store is not at the 4.3.0 default
--     (unmarked, a 4.2.x value, or moved with the Vertical slider), or the
--     bars are in Free placement. Below 2160 high a height other than 166 is
--     a NOTE (task 14.6 asks the owner), not a FAIL.
--
-- It needs the linked position with no saved drag on this layout; otherwise
-- it reports SKIP for the offset checks. It shows the previews if test mode
-- is off and hides them again afterwards, and it puts back the Center choice
-- and the bar order it found, also after an error. Bars are re-applied while
-- it runs, so they move.

local HALF = 0.5
local STEP_DELAY = 0.2
local MARGIN = 4
local BAND_HEIGHT = 166 -- LB-D19: the 158-high block plus 4 above and 4 below
local DAILY_HEIGHT = 2160 -- the screen the 166 is computed for

local function Print(text, ...)
    _G.print("|cff00ccff[grouplink]|r " .. text:format(...))
end

local function Rect(frame)
    if not frame then return nil end
    local l, b, w, h = frame:GetRect()
    if not l or _G.issecretvalue(l) or _G.issecretvalue(b)
        or _G.issecretvalue(w) or _G.issecretvalue(h) then
        return nil
    end
    return l, b, w, h
end

local function Near(a, b)
    return _G.math.abs(a - b) <= HALF
end

local function Intersects(l1, b1, w1, h1, l2, b2, w2, h2)
    return l1 < l2 + w2 and l2 < l1 + w1 and b1 < b2 + h2 and b2 < b1 + h1
end

local function GetBand()
    local AB = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
    if AB and AB.GetLayoutBand then
        return AB:GetLayoutBand()
    end
end

-- The offset of an anchor's BOTTOM from the link's BOTTOM.
local function Offset(anchor, link)
    local al, ab, aw = Rect(anchor)
    local ll, lb, lw = Rect(link)
    if not (al and ll) then return nil end
    return (al + aw / 2) - (ll + lw / 2), ab - lb
end

local results

local function Record(step, ok, text, ...)
    local tag = ok == true and "|cff00ff00PASS|r" or ok == "note" and "|cffffff00NOTE|r"
        or ok == "skip" and "|cff999999SKIP|r" or "|cffff4444FAIL|r"
    if ok == false then results.failed = results.failed + 1 end
    Print("%s %s: " .. text, tag, step, ...)
end

local function CheckStep(step, UF, first)
    local link = _G.RealUIGroupLink
    local band, info = GetBand()

    -- The link covers the band.
    local ll, lb, lw, lh = Rect(link)
    local bl, bb, bw, bh = Rect(band)
    if ll and bl then
        Record(step, Near(ll, bl) and Near(lb, bb) and Near(lw, bw) and Near(lh, bh),
            "link %.1f,%.1f %.1fx%.1f, band %.1f,%.1f %.1fx%.1f", ll, lb, lw, lh, bl, bb, bw, bh)
    else
        Record(step, false, "link or band has no readable rectangle")
        return
    end

    -- Property 14: the band is 166 high at the 4.3.0 default.
    if first.p14 == true then
        local height = info and info.height
        if _G.type(height) ~= "number" then
            Record(step, false, "property 14: the band reports no height")
        elseif _G.math.abs(height - BAND_HEIGHT) <= HALF then
            Record(step, true, "property 14: band %.2f high", height)
        elseif first.daily then
            Record(step, false, "property 14: band %.2f high, expected %d", height, BAND_HEIGHT)
        else
            Record(step, "note", "property 14: band %.2f high on this screen; 166 is the 2160-high value (task 14.6)", height)
        end
    else
        Record(step, "skip", "property 14: %s", first.p14)
    end

    -- Property 1: the anchors' offsets are constant.
    if first.linked then
        for _, name in _G.ipairs({ "RealUIRaidAnchor", "RealUIPartyAnchor" }) do
            local dx, dy = Offset(_G[name], link)
            if dx then
                first[name] = first[name] or { dx, dy }
                Record(step, Near(dx, first[name][1]) and Near(dy, first[name][2]),
                    "%s offset %.1f,%.1f (first step %.1f,%.1f)", name, dx, dy,
                    first[name][1], first[name][2])
            else
                Record(step, false, "%s has no readable rectangle", name)
            end
        end
    else
        Record(step, "skip", "offsets: not the linked default on this layout (a saved drag, or Left side)")
    end

    if not first.linked then return end

    -- Property 2: a full raid block stays clear of main bars 1 to 3.
    local rdb = UF.db.profile.units.raid
    local spacing = rdb.spacing or 2
    local blockW = (rdb.size.x + spacing) * 8 - spacing
    local blockH = (rdb.size.y + spacing) * 5 - spacing
    local blockL = ll + lw / 2 - blockW / 2
    local blockB = lb + MARGIN
    local hit
    for id = 1, 3 do
        local bar = _G["RealUI_AB_Bar" .. id]
        if bar and bar:IsShown() then
            local l, b, w, h = Rect(bar)
            if l and Intersects(blockL, blockB, blockW, blockH, l, b, w, h) then
                hit = (hit and hit .. "," or "") .. id
            end
        end
    end
    if not hit then
        Record(step, true, "a 40-player block clears bars 1-3")
    elseif info and info.height < blockH + MARGIN then
        Record(step, "note", "a 40-player block meets bar(s) %s; band %.1f is below %.1f, so the band-too-small note is due (LB-D3 a)",
            hit, info.height, blockH + MARGIN)
    else
        Record(step, false, "a 40-player block meets bar(s) %s with a band of %.1f", hit, info and info.height or -1)
    end

    -- Property 13 on the blocks shown: the live header while it has
    -- members, else the preview (the 4-group raid preview, the party one).
    for which, block in _G.next, first.blocks do
        local pl, pb, pw = Rect(block)
        if pl then
            local dx = (pl + pw / 2) - (ll + lw / 2)
            local dy = pb - lb
            Record(step, Near(dx, 0) and Near(dy, MARGIN),
                "%s block centre %+.1f from the link, bottom %.1f above the band", which, dx, dy)
        end
    end
end

function ns.commands:grouplink()
    if _G.InCombatLockdown() then
        Print("not in combat.")
        return
    end
    local RealUI = _G.RealUI
    local UF = RealUI:GetModule("UnitFrames", true)
    local ActionBars = RealUI:GetModule("ActionBars", true)
    if not (UF and UF.GetGroupPosition and _G.RealUIGroupLink and _G.RealUIRaidAnchor) then
        Print("FAIL: the group link or the raid anchor does not exist (Grid2 loaded, raid frames off, or an older build).")
        return
    end
    if not GetBand() then
        Print("FAIL: RealUI_ActionBars gives no band (disabled, standing down, or not laid out yet).")
        return
    end
    if not (ActionBars and ActionBars.db) then
        Print("FAIL: the ActionBars module is not available.")
        return
    end

    -- One run at a time (LayoutDump.lua's guard). Refused here, before any
    -- setup; the run is registered last, just before the first step, so a
    -- setup that raises leaves nothing registered (re-check SHOULD 2).
    if ns.RunBusy and ns.RunBusy("grouplink") then return end

    local layout = RealUI.cLayout == 2 and 2 or 1
    -- The table is held, so the put-back goes into this profile's record
    -- whatever profile is current by then (review finding 4).
    local barDB = ActionBars.db.profile[layout]
    local saved = { center = barDB.centerPositions, reverse = barDB.reverseCenterOrder }

    --[[ One run at a time with /realdev layoutdump and layoutcycle
         (LayoutDump.lua, review findings 1, 2 and 5): a second run would
         save this one's temporary Center choice as the original, and its
         readings would fall inside another run's. The data put-back also
         runs at logout; combat puts back and lays out at once. It writes
         once only, whoever calls it (re-check SHOULD 2). ]]
    local function WriteBack()
        barDB.centerPositions = saved.center
        barDB.reverseCenterOrder = saved.reverse
    end
    local PutBackData = ns.Once and ns.Once(WriteBack) or WriteBack
    local shownByUs = not RealUI.isConfigMode
    local restored = false
    local function Restore()
        if restored then return end
        restored = true
        PutBackData()
        if ns.ApplyBars then
            ns.ApplyBars("grouplink")
        else
            ActionBars:ApplyABSettings()
            RealUI:UpdatePositioners()
        end
        if shownByUs then _G.pcall(UF.ToggleRaidTestMode, UF, false) end
    end

    -- Setup: reads only, and the previews shown for the run if test mode
    -- ("Show UI Elements" on the HuD config bar) is off. Under pcall.
    local first, steps
    local setupOk, setupErr = _G.pcall(function()
        first = {
            linked = UF:GetGroupPosition() == "bars" and not UF:HasGroupDrag(),
            blocks = {},
        }

        -- Property 14 applies only where this layout's stored bar height is
        -- the 4.3.0 default: no value, or the new default with its marker
        -- (HuDPositioning:GetActionBarsYState, group 14). Read only.
        local HP = RealUI.HuDPositioning
        local store = RealUI.db.profile.positions and RealUI.db.profile.positions[layout]
        local AB = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
        local state, baseline, _, newDefault
        if HP and HP.GetActionBarsYState then
            state, baseline, _, newDefault = HP:GetActionBarsYState(layout, store)
        end
        if not state then
            first.p14 = "RealUI core has no bar gap state, or it is not calculated yet"
        elseif AB and AB.GetPlacement and AB:GetPlacement() == "free" then
            first.p14 = "the bars are in Free placement"
        elseif state ~= "new" or baseline ~= newDefault then
            first.p14 = ("this layout's bar height is not the 4.3.0 default (%s%s): apply barGap or reset the profile")
                :format(state, (baseline ~= newDefault) and ", unmarked" or "")
        else
            first.p14 = true
        end
        local _, screenHeight = _G.GetPhysicalScreenSize()
        first.daily = (screenHeight or 0) >= DAILY_HEIGHT

        if shownByUs then
            _G.pcall(UF.ToggleRaidTestMode, UF, true)
        end
        for _, which in _G.ipairs({ "raid", "party" }) do
            first.blocks[which] = UF:GetGroupBlockFrame(which)
        end

        steps = {}
        for center = 1, 4 do
            for _, reverse in _G.ipairs({ false, true }) do
                steps[#steps + 1] = { center = center, reverse = reverse }
            end
        end
    end)
    if not setupOk then
        if shownByUs then _G.pcall(UF.ToggleRaidTestMode, UF, false) end
        Print("FAIL: the setup raised %s. Nothing was changed.", tostring(setupErr))
        return
    end

    local run
    results = { failed = 0 }

    -- Put back and end the run; reached on every path, once.
    local finished = false
    local function Finish(text, ...)
        if finished then return end
        finished = true
        local ok, err = _G.pcall(Restore)
        if not ok then
            _G.pcall(PutBackData)
            Print("putting back raised %s; the settings are back, /reload lays them out.", tostring(err))
        end
        if ns.EndRun then ns.EndRun(run) end
        Print(text, ...)
    end

    local index = 0
    local NextStep
    local function RunStep()
        index = index + 1
        local step = steps[index]
        if not step then
            return Finish("%s: %d failure(s). Settings put back.",
                results.failed == 0 and "|cff00ff00PASS|r" or "|cffff4444FAIL|r", results.failed)
        end
        -- Combat, or a profile or layout switch (review finding 4).
        local stopped = run and ns.RunStopped(run) or (_G.InCombatLockdown() and "combat started")
        if stopped then
            return Finish("stopped: %s. Settings put back.", stopped)
        end
        local ok, err = _G.pcall(function()
            barDB.centerPositions = step.center
            barDB.reverseCenterOrder = step.reverse
            ActionBars:ApplyABSettings()
            RealUI:UpdatePositioners()
        end)
        if not ok then
            return Finish("FAIL: applying step %d raised: %s. Settings put back.", index, tostring(err))
        end
        _G.C_Timer.After(STEP_DELAY, function()
            if not (run and run.stopped) then
                local label = ("center %d%s"):format(step.center - 1, step.reverse and " reversed" or "")
                local checked, checkErr = _G.pcall(CheckStep, label, UF, first)
                if not checked then
                    Record(label, false, "check raised: %s", tostring(checkErr))
                end
            end
            NextStep()
        end)
    end
    NextStep = function()
        local ok, err = _G.pcall(RunStep)
        if not ok then
            Finish("FAIL: step %d raised: %s. Settings put back.", index, tostring(err))
        end
    end

    if ns.BeginRun then
        run = ns.BeginRun("grouplink", PutBackData, Restore)
        if not run then
            if shownByUs then _G.pcall(UF.ToggleRaidTestMode, UF, false) end
            return
        end
    end
    Print("layout %d, %d steps, %s. Running, about 2 s; do not switch spec, profile or layout until it ends.",
        layout, #steps, first.linked and "linked default" or "not the linked default")
    NextStep()
end
