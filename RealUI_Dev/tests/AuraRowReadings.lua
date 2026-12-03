local _, ns = ...

--[[ AuraRowReadings.lua — aura-setup-review, task 8.1: the readings for measuring session B.

     /realdev aurarows

     For the current layout, one block per enabled aura row: the row key, its host, the anchor
     as stored and as resolved (point, offsets, side), icon size, spacing, count, wrap width,
     icons per line and lines, the extent from Rows.GetExtent, and the screen rectangle of the
     row's preview box (HuD test mode). Lines carry their capture ID from layout-blueprint's
     capture table where they have one (A1 player debuffs, A2 player buffs, A4 boss and arena
     rows, M6 the boss rows' part of the column). Where the design gives an expected value the
     line says PASS or FAIL with it:
       * boss and arena rows: the side "LEFT" (LB-D7 a); next to the target the room 106 on
         DPS/Tank and 52 on Healing (LB-D7's gaps 110 and 56 less the rows' stand-off of 4),
         the row's width inside it, and the boxes on screen between the target frame's right
         edge and boss frame 1's left edge. Since AS-D30 (2026-12-03, revised the same day:
         debuffs on the outer side, buffs off) a SIDEFAR row is expected on the other side next
         to the target ("outer", with a reading against the objective tracker's and the damage
         meter's boxes) and on the inner side at the screen edge, the side judged from where
         the preview box stands; every row is expected on one line; and per column the frames'
         pitch is read from frames 1 and 2, and no two preview boxes of one frame, nor of
         neighbouring frames, may overlap;
       * AS-D26: the player's stack with a full debuff row (16) and 36 buff icons, against
         design.md's arithmetic (306 above the frame's top on DPS/Tank, 242 on Healing) and
         session A's room (290 and 314). Against the encounter timeline: its preview spell
         rows lie outside its own frame rectangle and are drawn only in Edit Mode (or in an
         encounter), so the command looks for the lowest visible frame under EncounterTimeline
         above the player frame over the stack's width, and prints how far the stack's top
         reaches into it. Run it with Edit Mode open for that line; when the rows' rectangles
         are secret or not found, the line says so and it stays a look.

     Output: the text window (Ctrl+A, Ctrl+C), as the other aura dev commands; chat when
     LibTextDump is missing. Reads only: RealUI_Auras' readings (Rows.GetReadings), the host
     interface's frames and the encounter timeline's GetRect. Runs in combat as well.
     Dev only: RealUI_Dev is not packaged. ]]

local RealUI = _G.RealUI
local tostring, type, ipairs, pcall = _G.tostring, _G.type, _G.ipairs, _G.pcall

local PREFIX = "|cff00ccff[aurarows]|r "
local LAYOUT_NAMES = { "DPS/Tank", "Healing" }

-- Capture IDs (layout-blueprint design.md, "Capture table").
local CAPTURE = {
    playerDebuffs = "A1", playerBuffs = "A2",
    bossDebuffs = "A4", bossBuffs = "A4", arenaDebuffs = "A4", arenaBuffs = "A4",
}

-- LB-D7 a (docs/4.3.0-Owner-Decisions.md): the gap between the target frame and the boss
-- column, and the room the rows have in it (the gap less their stand-off of 4).
local EXPECTED_GAP = { 110, 56 }
local EXPECTED_ROOM = { 106, 52 }
local EXPECTED_SIDE = "LEFT"
local OTHER_SIDE = { LEFT = "RIGHT", RIGHT = "LEFT" }

-- AS-D26 (design.md, "As built (task 5.3)"; the comment above RowDefaults in
-- RealUI_Auras/Defaults.lua): a full debuff row and 36 buff icons. `stack` is the height
-- above the player frame's top at the default rows; `room` is session A's free height above
-- the frame (layout-blueprint tasks.md 2.10, A1 and T12; measured on 4k_desk).
local ASD26_DEBUFFS, ASD26_BUFFS = 16, 36
local ASD26 = {
    [1] = { stack = 306, room = 290 },
    [2] = { stack = 242, room = 314 },
}

---------------------------------------------------------------------------
-- Formatting
---------------------------------------------------------------------------
local function IsPlain(v)
    if type(v) ~= "number" then return false end
    if _G.issecretvalue and _G.issecretvalue(v) then return false end
    return true
end

local function N(v)
    if v == nil then return "-" end
    if not IsPlain(v) then return tostring(v) end
    if v == _G.math.floor(v) then return ("%d"):format(v) end
    return ("%.1f"):format(v)
end

local function Signed(v)
    if not IsPlain(v) then return N(v) end
    return (v >= 0 and "+" or "") .. N(v)
end

local function Verdict(ok)
    return ok and "|cff00ff00PASS|r" or "|cffff4040FAIL|r"
end

-- l, b, r, t, w, h of a frame in UIParent units; or nil, and true when the rectangle is secret.
-- GetRect is in the frame's own scale, and the encounter timeline and its icons carry scales
-- of their own (review 2026-12-01, SHOULD 1), so the rectangle is multiplied by the frame's
-- effective scale over UIParent's, as LayoutDump.lua's URect does. For the HuD frames and the
-- row boxes the factor is 1.
local function Edges(frame)
    if not frame then return nil end
    local ok, l, b, w, h = pcall(frame.GetRect, frame)
    if not ok or l == nil then return nil end
    if not (IsPlain(l) and IsPlain(b) and IsPlain(w) and IsPlain(h)) then return nil, true end
    local okScale, ratio = pcall(function()
        return frame:GetEffectiveScale() / _G.UIParent:GetEffectiveScale()
    end)
    if not (okScale and IsPlain(ratio)) then return nil, true end
    l, b, w, h = l * ratio, b * ratio, w * ratio, h * ratio
    return { l = l, b = b, r = l + w, t = b + h, w = w, h = h }
end

local function BoxEdges(rect)
    if not rect then return nil end
    return { l = rect.left, b = rect.bottom, r = rect.left + rect.width, t = rect.bottom + rect.height,
        w = rect.width, h = rect.height }
end

local function EdgesText(e)
    if not e then return "none" end
    return ("L%s R%s B%s T%s (%sx%s)"):format(N(e.l), N(e.r), N(e.b), N(e.t), N(e.w), N(e.h))
end

local function NewOutput(title)
    local lines = {}
    return {
        Add = function(_, fmt, ...)
            lines[#lines + 1] = fmt:format(...)
        end,
        Show = function()
            local LTD = _G.LibStub and _G.LibStub("LibTextDump-1.0", true)
            if LTD then
                local ok = pcall(function()
                    local dump = LTD:New(title, 900, 420)
                    for _, line in ipairs(lines) do dump:AddLine(line) end
                    dump:Display()
                end)
                if ok then
                    _G.print(PREFIX .. ("%d lines in the text window (Ctrl+A, Ctrl+C to copy)."):format(#lines))
                    return
                end
            end
            for _, line in ipairs(lines) do _G.print(line) end
        end,
    }
end

---------------------------------------------------------------------------
-- Context
---------------------------------------------------------------------------
local function SpecText()
    local api = _G.C_SpecializationInfo
    local ok, index = pcall(function() return api and api.GetSpecialization() end)
    if not ok or not index then return "none" end
    local okRole, role = pcall(_G.GetSpecializationRole, index)
    return ("%s (%s)"):format(tostring(index), okRole and tostring(role) or "?")
end

local function FirstHost(UnitFrames, unitKey)
    local hosts = UnitFrames and UnitFrames:GetAuraHosts(unitKey)
    return hosts and hosts[1]
end

local function Header(out, Auras, UnitFrames, layoutId)
    local version, build = _G.GetBuildInfo()
    local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
    local settings = RealUI.db and RealUI.db.profile and RealUI.db.profile.settings
    local okUI, uiW, uiH = pcall(function() return _G.UIParent:GetWidth(), _G.UIParent:GetHeight() end)
    out:Add("aurarows  client %s (%s)  layout %d %s  spec %s  preset %s  HuD size %s  UIParent %s",
        tostring(version), tostring(build), layoutId, LAYOUT_NAMES[layoutId] or "?", SpecText(),
        tostring(display and display.presetId), tostring(settings and settings.hudSize),
        okUI and (N(uiW) .. "x" .. N(uiH)) or "?")

    local boss = UnitFrames and UnitFrames.GetBossPlacement and UnitFrames:GetBossPlacement() or "?"
    local shown, pending = Auras.Rows.IsPreviewShown()
    out:Add("placement %s  boss %s  preview %s  in combat %s  active %s",
        Auras.Placement.Get(), tostring(boss),
        shown and (pending and "waits for combat end" or "on") or "off (tick test mode on the HuD config bar)",
        _G.InCombatLockdown() and "yes" or "no", Auras:IsActive() and "yes" or "no")
    out:Add("frames  player %s  target %s  boss1 %s",
        EdgesText(Edges(FirstHost(UnitFrames, "player"))), EdgesText(Edges(FirstHost(UnitFrames, "target"))),
        EdgesText(Edges(FirstHost(UnitFrames, "boss"))))
end

---------------------------------------------------------------------------
-- One row
---------------------------------------------------------------------------
local function AnchorLines(out, r, id)
    local s, a = r.stored, r.resolved
    local stored = ("%s gap %s shift %s grow %s/%s"):format(tostring(s.anchor), N(s.gap), N(s.shift),
        tostring(s.growthX), tostring(s.growthY))
    if s.after then
        stored = stored .. (" after %s %s"):format(tostring(s.after), N(s.afterGap))
    end
    local resolved
    if r.chained then
        resolved = ("%s on %s %s %s,%s (chained)"):format(a.afterOwnPoint, tostring(s.after), a.afterPoint,
            Signed(a.afterX), Signed(a.afterY))
    else
        resolved = ("%s on host %s %s,%s"):format(a.point, a.hostPoint, Signed(a.x), Signed(a.y))
    end
    out:Add("%s %s  [%s x%d%s]  stored %s", id, r.rowKey, r.host, r.hostCount,
        r.live and "" or ", not built", stored)
    out:Add("   resolved %s: %s", a.name, resolved)
end

local function SizeLine(out, r)
    local icons = r.count
    local countText = ("n%d"):format(r.count)
    if r.split then
        icons = icons * 2
        countText = ("split %s 2x%d"):format(r.split, r.count)
    end
    if r.enchants > 0 then
        icons = icons + r.enchants
        countText = countText .. (" +%d enchants"):format(r.enchants)
    end
    -- The source of the wrap width: the row's own, the host's width plus 0.5, or the room.
    local wrap = r.lineSize and ("%s (%s%s)"):format(N(r.lineSize), r.lineSource,
        (r.hostWidth and r.lineSource ~= "host") and (", host " .. N(r.hostWidth)) or "") or "none"
    local e = r.extent
    -- pitch: icon plus the engine's spacing (the visible gap and the two 1px borders).
    out:Add("   %dpx spacing %d (pitch %d) %s = %d icons  wrap %s  ->  %s/line, %s lines  extent %s",
        r.size, r.spacing, r.size + r.step, countText, icons, wrap,
        e and N(e.perLine) or "-", e and N(e.lines) or "-",
        e and (N(e.width) .. "x" .. N(e.height)) or "none (no host to wrap at)")
end

-- A boss or arena column dragged under "Next to target" (Fable review round 2, the Layout
-- track's UnitFrames:TargetDragRoom): the drag is saved as an offset from the target frame's
-- TOPLEFT, so the gap is the stored x less the target frame's width, and the room that gap less
-- the stand-off (LB-D7's gap less its room, 4). Computed here from the stored framePoint and the
-- target frame's width on screen, not asked of the host interface, so the line checks it. A drag
-- saved at another point than the definition's counts as no drag, as in TargetDragRoom.
-- @return { x, width, gap, room (nil at the stand-off or less) }, or nil without such a drag
local function TargetDrag(UnitFrames, hostKey, layoutId, frames)
    if not (UnitFrames and (hostKey == "boss" or hostKey == "arena") and frames.target) then return nil end
    local units = UnitFrames.db and UnitFrames.db.profile and UnitFrames.db.profile.units
    local framePoint = units and units[hostKey] and units[hostKey].framePoint
    if not (_G.type(framePoint) == "table" and framePoint.anchorTo == "target"
            and IsPlain(framePoint.x)) then
        return nil
    end
    local def = UnitFrames.GetBossNearTarget and UnitFrames:GetBossNearTarget()
    if def and def.point and framePoint.point ~= def.point then return nil end
    local width = frames.target.w
    local gap = framePoint.x - width
    local room = gap - (EXPECTED_GAP[layoutId] - EXPECTED_ROOM[layoutId])
    return { x = framePoint.x, width = width, gap = gap, room = room > 0 and room or nil }
end

local function BoxLines(out, r, layoutId, frames, drag)
    local first = BoxEdges(r.boxes[1] or nil)
    if r.hostCount == 0 then
        out:Add("   box: none (no host frame)")
        return
    end
    if not first then
        out:Add("   box: none (preview off, waiting for the end of combat, or the row is not drawn)")
        return
    end
    if r.hostCount == 1 then
        out:Add("   box %s", EdgesText(first))
    else
        -- The column of boxes, frames 1 to 5 (M6, the rows' part).
        local col
        local n = 0
        for i = 1, r.hostCount do
            local e = BoxEdges(r.boxes[i] or nil)
            if e then
                n = n + 1
                col = col or { l = e.l, b = e.b, r = e.r, t = e.t }
                col.l, col.b = _G.math.min(col.l, e.l), _G.math.min(col.b, e.b)
                col.r, col.t = _G.math.max(col.r, e.r), _G.math.max(col.t, e.t)
            end
        end
        col.w, col.h = col.r - col.l, col.t - col.b
        out:Add("   box1 %s", EdgesText(first))
        out:Add("   M6 %d boxes %s", n, EdgesText(col))
    end

    local player = frames.player
    if r.host == "player" and player then
        out:Add("   on screen: bottom %s above the frame's top, left %s from the frame's left",
            Signed(first.b - player.t), Signed(first.l - player.l))
    end
    -- Only next to the target (the host reports a room): at the screen edge there is no gap.
    -- The gap is the column's, so it prints for any side row there (review addendum, NOTE:
    -- since the revised AS-D30 no SIDE row is on by default); `inside` only for the row the
    -- room caps (SIDE).
    local a = r.resolved
    if (r.host == "boss" or r.host == "arena") and a.inner and r.hostRoom and frames.target
        and frames[r.host] then
        local target, column = frames.target, frames[r.host]
        local gap = column.l - target.r
        local text
        if drag then
            -- Dragged under "Next to target": the drag's gap, not LB-D7's.
            text = ("   gap target right %s .. %s1 left %s = %s (target drag: x %s - target width %s = %s %s)")
                :format(N(target.r), r.host, N(column.l), N(gap), N(drag.x), N(drag.width), N(drag.gap),
                Verdict(_G.math.abs(gap - drag.gap) < 0.5))
        else
            text = ("   gap target right %s .. %s1 left %s = %s (LB-D7 %d %s)"):format(
                N(target.r), r.host, N(column.l), N(gap), EXPECTED_GAP[layoutId],
                Verdict(_G.math.abs(gap - EXPECTED_GAP[layoutId]) < 0.5))
        end
        if r.room then
            local inside = first.l >= target.r - 0.05 and first.r <= column.l + 0.05
            text = text .. ("; box1 %s..%s inside %s"):format(N(first.l), N(first.r), Verdict(inside))
        end
        out:Add("%s", text)
    end
    -- The outer row (SIDEFAR next to the target, AS-D30 a): where box 1 starts from frame 1's
    -- right edge, and whether it meets the objective tracker's box and the damage meter's (by
    -- the global names LayoutDump.lua's M9 lines read). Readings: nothing measured bounds the
    -- outer side.
    if (r.host == "boss" or r.host == "arena") and a.inner and a.side ~= a.inner and frames[r.host] then
        local column = frames[r.host]
        out:Add("   outer: box1 %s..%s, %s from %s1's right edge %s", N(first.l), N(first.r),
            Signed(first.l - column.r), r.host, N(column.r))
        for _, name in ipairs({ "ObjectiveTrackerFrame", "DamageMeter" }) do
            local frame = _G[name]
            local e = Edges(frame)
            if e then
                local okShown, shown = pcall(function() return frame:IsShown() end)
                local w = _G.math.min(first.r, e.r) - _G.math.max(first.l, e.l)
                local h = _G.math.min(first.t, e.t) - _G.math.max(first.b, e.b)
                out:Add("      %s %s%s: box1 %s", name, EdgesText(e),
                    (okShown and not shown) and " (hidden)" or "",
                    (w > 0.05 and h > 0.05) and ("meets it, " .. N(w) .. "x" .. N(h)) or "clear of it")
            else
                out:Add("      %s: no rect", name)
            end
        end
    end
end

-- The boss and arena rows' arrangement (AS-D30, 2026-12-03): SIDE on the inner side, in the
-- gap next to the target, capped at its room; SIDEFAR on the outer side next to the target,
-- with no room, and on the inner side at the screen edge. One line each.

-- The side box 1 stands on, read from where it is against frame 1's edges, not from the
-- anchor the engine resolved (review 2026-12-03, SHOULD 3): "RIGHT" when it starts at or
-- past the frame's right edge, "LEFT" when it ends at or before its left edge, else
-- "over the frame". nil without a box (preview off) or a frame.
local function BoxSide(r, frames)
    local first, frame = BoxEdges(r.boxes[1] or nil), frames[r.host]
    if not (first and frame) then return nil end
    if first.l >= frame.r - 0.05 then return "RIGHT" end
    if first.r <= frame.l + 0.05 then return "LEFT" end
    return "over the frame"
end

local function SideLines(out, r, layoutId, bossPlacement, frames, near, drag)
    if r.host ~= "boss" and r.host ~= "arena" then return end
    local anchor = r.stored.anchor
    local parts = {}
    if anchor == "SIDE" or anchor == "SIDEFAR" then
        local expected, where = EXPECTED_SIDE, "inner"
        if anchor == "SIDEFAR" then
            if r.hostRoom then
                expected, where = OTHER_SIDE[EXPECTED_SIDE], "outer"
            else
                -- No room: the screen edge, or a column the host interface treats as not
                -- next to the target (dragged on the screen).
                if bossPlacement ~= "edge" and near == false then
                    where = "inner, no outer side away from the target"
                elseif drag then
                    where = "inner, no outer side after a drag onto the target"
                else
                    where = "inner, no outer side at the screen edge"
                end
            end
        end
        local seen = BoxSide(r, frames)
        if r.extent and r.extent.lines == 0 then
            parts[#parts + 1] = ("side %s as resolved (%s, expected %s); no box at 0 icons"):format(
                tostring(r.resolved.side), where, expected)
        elseif seen then
            parts[#parts + 1] = ("side %s from box1 (%s, expected %s) %s"):format(seen, where, expected,
                Verdict(seen == expected))
        else
            parts[#parts + 1] = ("side %s as resolved (%s, expected %s); the verdict needs the preview"
                .. " box (test mode on)"):format(tostring(r.resolved.side), where, expected)
        end
        -- The undragged column: LB-D7's room. Dragged under "Next to target": the drag's gap less
        -- the stand-off, computed from the stored drag (TargetDrag), or no room at all.
        local expectedRoom = EXPECTED_ROOM[layoutId]
        local roomSource = ""
        if drag then
            expectedRoom = drag.room
            roomSource = drag.room and " after the target drag" or ""
        end
        if r.hostRoom and expectedRoom then
            parts[#parts + 1] = ("room %s (expected %s%s) %s"):format(N(r.hostRoom), N(expectedRoom),
                roomSource, Verdict(_G.math.abs(r.hostRoom - expectedRoom) < 0.05))
            if anchor == "SIDE" and r.extent then
                parts[#parts + 1] = ("width %s <= %s %s"):format(N(r.extent.width), N(expectedRoom),
                    Verdict(r.extent.width <= expectedRoom + 0.05))
            elseif anchor == "SIDEFAR" then
                parts[#parts + 1] = "outer side: not capped, wraps at the frame"
            end
        elseif bossPlacement == "edge" then
            -- No room at the screen edge by design (UnitFrames:GetAuraRoom), and the edge is what
            -- an existing account has (LB-D15): a reading, not a failure (review 2026-12-01, SHOULD 2).
            parts[#parts + 1] = "room n/a at the screen edge"
        elseif near == false then
            -- "Next to target" chosen, but the host interface says the column is not next to it
            -- (no target frame, or a column the host interface treats as dragged away): no room
            -- by design, a reading.
            parts[#parts + 1] = "room n/a: the host interface says the column is not next to the target"
        elseif drag and not drag.room and not r.hostRoom then
            -- Dragged under "Next to target" onto the target or to its left: no room by design
            -- (TargetDragRoom), a reading.
            parts[#parts + 1] = ("room n/a: dragged onto the target (gap %s, the stand-off %d or less)")
                :format(N(drag.gap), EXPECTED_GAP[layoutId] - EXPECTED_ROOM[layoutId])
        elseif r.hostRoom then
            -- The host reports a room where the stored drag leaves none.
            parts[#parts + 1] = ("room %s (expected none: the target drag's gap %s) %s"):format(
                N(r.hostRoom), N(drag and drag.gap), Verdict(false))
        else
            parts[#parts + 1] = ("room none (boss %s; next to the target expected %s) %s"):format(
                tostring(bossPlacement), N(expectedRoom), Verdict(false))
        end
    else
        parts[#parts + 1] = ("anchor %s is a saved setting, not the default (Reset this row puts it back)")
            :format(tostring(anchor))
    end
    if r.extent and r.extent.lines == 0 then
        -- 0 icons: the row shows nothing, which is not a second line (review, NOTE).
        parts[#parts + 1] = "no line (0 icons)"
    elseif r.extent then
        parts[#parts + 1] = ("%s line(s) (expected 1) %s"):format(N(r.extent.lines),
            Verdict(r.extent.lines == 1))
    end
    out:Add("   %s", _G.table.concat(parts, "  "))
end

-- One column (boss or arena): the frames' pitch, read now from frames 1 and 2, and whether the
-- rows of one frame stay clear of each other and of the rows of the next (AS-D30). It runs on the preview
-- boxes, so it holds for any arrangement: one row each side, beside at the screen edge, or
-- stacked under. Reads only.
local function ColumnLines(out, Rows, Auras, UnitFrames, hostKey)
    local hosts = UnitFrames and UnitFrames:GetAuraHosts(hostKey)
    if not (hosts and #hosts >= 2) then return end
    local f1, f2 = Edges(hosts[1]), Edges(hosts[2])
    local pitch = (f1 and f2) and _G.math.abs(f1.t - f2.t) or nil

    -- boxes[i] = { {key, e}, ... } on frame i
    local boxes, any, drawn = {}, false, false
    for _, rowKey in ipairs(Auras.rowOrder) do
        if Auras.rowDefs[rowKey].host == hostKey then
            local r = Rows.GetReadings(rowKey)
            if r and r.wanted then
                drawn = true
                for i = 1, #hosts do
                    local e = BoxEdges(r.boxes[i] or nil)
                    if e then
                        boxes[i] = boxes[i] or {}
                        boxes[i][#boxes[i] + 1] = { key = rowKey, e = e }
                        any = true
                    end
                end
            end
        end
    end
    if not drawn then return end -- the column's rows are off (arena by default, AS-D15 a)
    local head = ("A4 %s column: pitch %s (frames 1 and 2, read now)"):format(hostKey,
        pitch and N(pitch) or "?")
    if not any then
        local shown = Rows.IsPreviewShown()
        out:Add("%s; %s", head, shown and "no row of this column has a box (0 icons)"
            or "the rows' check needs the preview (test mode on)")
        return
    end

    local span
    for _, b in ipairs(boxes[1] or {}) do
        span = span or { b = b.e.b, t = b.e.t }
        span.b, span.t = _G.math.min(span.b, b.e.b), _G.math.max(span.t, b.e.t)
    end
    local function Overlap(a, c)
        local w = _G.math.min(a.e.r, c.e.r) - _G.math.max(a.e.l, c.e.l)
        local h = _G.math.min(a.e.t, c.e.t) - _G.math.max(a.e.b, c.e.b)
        if w > 0.05 and h > 0.05 then return w, h end
    end
    -- Two rows of one frame (review 2026-12-03, SHOULD 2): rows on the same side under
    -- different anchor names do not chain (a side anchor with "Right", say) and can lie on
    -- each other.
    local own
    for i = 1, #hosts do
        local list = boxes[i] or {}
        for x = 1, #list - 1 do
            for y = x + 1, #list do
                local w, h = Overlap(list[x], list[y])
                if w and not own then
                    own = ("%s and %s on frame %d overlap by %sx%s"):format(list[x].key, list[y].key, i,
                        N(w), N(h))
                end
            end
        end
    end
    local clash
    for i = 1, #hosts - 1 do
        for _, a in ipairs(boxes[i] or {}) do
            for _, c in ipairs(boxes[i + 1] or {}) do
                local w, h = Overlap(a, c)
                if w and not clash then
                    clash = ("%s on frame %d and %s on frame %d overlap by %sx%s"):format(a.key, i, c.key,
                        i + 1, N(w), N(h))
                end
            end
        end
    end
    out:Add("%s; frame 1's rows span %s high; rows of one frame %s %s; rows of neighbouring frames %s %s",
        head, span and N(span.t - span.b) or "?", own or "apart", Verdict(not own), clash or "apart",
        Verdict(not clash))
end

---------------------------------------------------------------------------
-- B307 (AS-D31 a): the player's and the target's row arrangement, and whether their first
-- lines stand level
---------------------------------------------------------------------------

-- Which rows an arrangement puts nearest the frame (Rows.SetArrangement).
local NEAREST = {
    stacked = { debuffs = true },
    buffsFirst = { buffs = true },
    sideBySide = { debuffs = true, buffs = true },
}

-- One unit: its arrangement, each drawn row's box bottom above the frame's top, the lowest
-- bottom (the first line, in UIParent y), and whether the rows at that height are the ones
-- the arrangement puts nearest the frame.
-- @return text, lowest bottom y or nil, nearest-rows verdict (true, false, or nil = no check)
local function UnitArrangement(Rows, unitKey, frame)
    local name = Rows.GetArrangement(unitKey) or "?"
    local rows = { debuffs = unitKey .. "Debuffs", buffs = unitKey .. "Buffs" }
    local bottoms, parts, low = {}, {}, nil
    for _, role in ipairs({ "debuffs", "buffs" }) do
        local r = Rows.GetReadings(rows[role])
        local e = r and r.wanted and BoxEdges(r.boxes[1] or nil)
        if e and frame then
            bottoms[role] = e.b
            low = (not low or e.b < low) and e.b or low
            parts[#parts + 1] = ("%s %s%s"):format(role, Signed(e.b - frame.t), r.chained and " (chained)" or "")
        else
            parts[#parts + 1] = ("%s %s"):format(role, (r and r.wanted) and "no box" or "not drawn")
        end
    end
    local nearestOk
    local want = NEAREST[name]
    -- Only with both rows' boxes: with one row off (or at 0 icons) the other one stands on the
    -- frame by right.
    if want and bottoms.debuffs and bottoms.buffs then
        nearestOk = true
        for _, role in ipairs({ "debuffs", "buffs" }) do
            local atLow = bottoms[role] and _G.math.abs(bottoms[role] - low) < 0.5
            -- A row the arrangement puts nearest must be at the first line when it is drawn;
            -- a row it puts on top must not be.
            if bottoms[role] and (want[role] and not atLow or not want[role] and atLow) then
                nearestOk = false
            end
        end
    end
    return ("%s %s (%s)"):format(unitKey, name, _G.table.concat(parts, ", ")), low, nearestOk
end

local function ArrangementLine(out, Rows, frames)
    if not Rows.GetArrangement then
        out:Add("B307 arrangement n/a: an older RealUI_Auras without arrangements")
        return
    end
    local pText, pLow, pOk = UnitArrangement(Rows, "player", frames.player)
    local tText, tLow, tOk = UnitArrangement(Rows, "target", frames.target)
    local verdict
    if pLow and tLow and frames.player and frames.target then
        local level = _G.math.abs(pLow - tLow) < 0.5
        verdict = ("first lines player y %s, target y %s: level %s"):format(N(pLow), N(tLow), Verdict(level))
    else
        verdict = "first lines: need both units' boxes (test mode on, \"Above the player frame\")"
    end
    local order = ""
    if pOk ~= nil or tOk ~= nil then
        order = ("; nearest rows as arranged %s"):format(Verdict(pOk ~= false and tOk ~= false))
    end
    out:Add("B307 arrangement: %s; %s (box bottom above each frame's top); %s%s", pText, tText, verdict,
        order)
end

---------------------------------------------------------------------------
-- AS-D26: the split player buff row at 36 icons over a full debuff row
---------------------------------------------------------------------------

-- The lowest bottom edge of a visible frame under EncounterTimeline (four levels down) that
-- overlaps x left..right and lies above y floor. Reads only (GetChildren, IsVisible, GetRect on
-- Blizzard's frames; nothing is written). A rect that is secret is counted and skipped.
-- @return lowest bottom or nil, frames read, frames with a secret rect
local function TimelineAbove(left, right, floor)
    local root = _G.EncounterTimeline
    local low, seen, secret = nil, 0, 0
    local function Walk(frame, depth)
        local okKids, kids = pcall(function() return { frame:GetChildren() } end)
        if not okKids then return end
        for _, child in ipairs(kids) do
            local okVis, visible = pcall(child.IsVisible, child)
            if okVis and visible == true then
                seen = seen + 1
                -- UIParent units, like the player frame it is set against (SHOULD 1).
                local e, isSecret = Edges(child)
                if e then
                    if e.l < right and e.r > left and e.b >= floor and (not low or e.b < low) then
                        low = e.b
                    end
                elseif isSecret then
                    secret = secret + 1
                end
                if depth < 4 then Walk(child, depth + 1) end
            end
        end
    end
    if root then Walk(root, 1) end
    return low, seen, secret
end

local function ASD26Lines(out, Rows, layoutId, frames)
    local debuffs = Rows.GetReadings("playerDebuffs")
    local buffs = Rows.GetReadings("playerBuffs")
    if not (debuffs and buffs and debuffs.wanted and buffs.wanted) then
        out:Add("AS-D26 n/a: both player rows must be drawn (placement \"Above the player frame\")")
        return
    end
    local _, dH, _, dLines = Rows.GetExtent("playerDebuffs", nil, ASD26_DEBUFFS)
    local _, bH, bPer, bLines = Rows.GetExtent("playerBuffs", nil, ASD26_BUFFS)
    if not (dH and bH) then
        out:Add("AS-D26 n/a: no extent (player frame missing)")
        return
    end
    -- The row nearest the frame and the row on top of it, as the live rows stand (`chained`:
    -- the row's container hangs on its `after` row on the frame). B307's "buffsFirst" turns
    -- them round; the arrangement's name is printed only.
    local arrangement = Rows.GetArrangement and Rows.GetArrangement("player")
    local lower, upper = debuffs, buffs
    if debuffs.chained and not buffs.chained then lower, upper = buffs, debuffs end
    local chained = upper.chained
    local stack = (_G.tonumber(lower.stored.gap) or 0) + dH
        -- A missing afterGap falls back to gap, as the row does (Rows.lua:482; NOTE 7).
        + (chained and (_G.tonumber(upper.stored.afterGap) or _G.tonumber(upper.stored.gap) or 0) or 0) + bH
    local want = ASD26[layoutId]
    out:Add("AS-D26 %d debuffs (%s lines) + %d buffs (%s lines at %s) = stack %s above the frame's top"
        .. " (design %d %s); session A room %d (4k_desk) -> %s",
        ASD26_DEBUFFS, N(dLines), ASD26_BUFFS, N(bLines), N(bPer), N(stack), want.stack,
        -- The design's 306 / 242 is the stacked pair's height; side by side it does not apply.
        chained and Verdict(_G.math.abs(stack - want.stack) < 0.05) or "n/a", want.room,
        stack > want.room and ("over by " .. N(stack - want.room)) or ("fits, " .. N(want.room - stack) .. " spare"))
    if not chained then
        out:Add("   note: the player's two rows do not hang on each other on the frame (arrangement %s;"
            .. " built %s/%s), so the stack above is not their height", tostring(arrangement or "?"),
            tostring(debuffs.live), tostring(buffs.live))
    end
    local player = frames.player
    local timeline = Edges(_G.EncounterTimeline)
    local okShown, shown = pcall(function() return _G.EncounterTimeline and _G.EncounterTimeline:IsShown() end)
    out:Add("   stack top y %s;  EncounterTimeline frame %s shown %s",
        player and N(player.t + stack) or "?", EdgesText(timeline), okShown and tostring(shown) or "?")
    if not player then return end

    -- What of the timeline stands above the player frame over the stack's width: its visible
    -- descendant frames (the preview spell rows in Edit Mode lie outside its own rect).
    local low, seen, secret = TimelineAbove(player.l, player.l + player.w, player.t)
    if low then
        local top = player.t + stack
        out:Add("   lowest visible timeline frame over x %s..%s: bottom y %s, %s above the frame's top -> the"
            .. " stack %s (%d frames read, %d secret)", N(player.l), N(player.l + player.w), N(low),
            N(low - player.t), top > low and ("reaches " .. N(top - low) .. " into it") or
            ("ends " .. N(low - top) .. " below it"), seen, secret)
    else
        out:Add("   timeline content over the stack: none readable (%d frames read, %d secret). Its preview"
            .. " spell rows are drawn in Edit Mode: open Edit Mode and run /realdev aurarows again; if"
            .. " still none, it is a look", seen, secret)
    end
end

---------------------------------------------------------------------------
-- The command
---------------------------------------------------------------------------
local function Readings(out)
    local Auras = _G.RealUI_Auras
    if not (Auras and Auras.Rows and Auras.Rows.GetReadings) then
        out:Add("aurarows: RealUI_Auras is not loaded, or has no readings (an older build).")
        return
    end
    local Rows = Auras.Rows
    local UnitFrames = RealUI:GetModule("UnitFrames", true)
    local layoutId = Rows.GetLayout()
    Header(out, Auras, UnitFrames, layoutId)

    local frames = {
        player = Edges(FirstHost(UnitFrames, "player")),
        target = Edges(FirstHost(UnitFrames, "target")),
        boss = Edges(FirstHost(UnitFrames, "boss")),
        arena = Edges(FirstHost(UnitFrames, "arena")),
    }
    local bossPlacement = UnitFrames and UnitFrames.GetBossPlacement and UnitFrames:GetBossPlacement()
    local near
    if UnitFrames and UnitFrames.IsBossNearTarget then
        near = UnitFrames:IsBossNearTarget() and true or false
    end

    local off = {}
    for _, rowKey in ipairs(Auras.rowOrder) do
        local r = Rows.GetReadings(rowKey)
        if r and r.enabled then
            local id = CAPTURE[rowKey] or "--"
            AnchorLines(out, r, id)
            if not r.wanted then
                out:Add("   not drawn: placement %s (the player's rows need \"Above the player frame\")",
                    Auras.Placement.Get())
            end
            SizeLine(out, r)
            -- A column dragged under "Next to target" (only while it is next to the target).
            local drag = near and bossPlacement == "target"
                and TargetDrag(UnitFrames, r.host, layoutId, frames) or nil
            BoxLines(out, r, layoutId, frames, drag)
            -- "Next to target" is per column: a boss or arena column dragged on the screen has no
            -- room by design (UnitFrames:GetAuraRoom), even while IsBossNearTarget stays true.
            local rowNear = near
            if rowNear and UnitFrames.IsBossColumnOnScreen and (r.host == "boss" or r.host == "arena")
                and UnitFrames:IsBossColumnOnScreen(r.host) then
                rowNear = false
            end
            SideLines(out, r, layoutId, bossPlacement, frames, rowNear, drag)
        elseif r then
            off[#off + 1] = rowKey
        end
    end
    ArrangementLine(out, Rows, frames)
    ColumnLines(out, Rows, Auras, UnitFrames, "boss")
    ColumnLines(out, Rows, Auras, UnitFrames, "arena")
    if #off > 0 then
        out:Add("off: %s", _G.table.concat(off, ", "))
    end
    ASD26Lines(out, Rows, layoutId, frames)
end

function ns.commands:aurarows()
    local out = NewOutput("RealUI aurarows")
    local ok, err = pcall(Readings, out)
    if not ok then
        out:Add("aurarows stopped with an error: %s", tostring(err))
    end
    out:Show()
end
