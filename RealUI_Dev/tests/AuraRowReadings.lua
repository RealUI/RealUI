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
         edge and boss frame 1's left edge;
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

local function BoxLines(out, r, layoutId, frames)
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
    -- Only next to the target (a room): at the screen edge there is no gap to be inside.
    if (r.host == "boss" or r.host == "arena") and r.room and frames.target and frames[r.host] then
        local target, column = frames.target, frames[r.host]
        local gap = column.l - target.r
        local inside = first.l >= target.r - 0.05 and first.r <= column.l + 0.05
        out:Add("   gap target right %s .. %s1 left %s = %s (LB-D7 %d %s); box1 %s..%s inside %s",
            N(target.r), r.host, N(column.l), N(gap), EXPECTED_GAP[layoutId],
            Verdict(_G.math.abs(gap - EXPECTED_GAP[layoutId]) < 0.5), N(first.l), N(first.r), Verdict(inside))
    end
end

local function SideLines(out, r, layoutId, bossPlacement)
    if r.stored.anchor ~= "SIDE" then return end
    local side = r.resolved.side
    local parts = { ("side %s (expected %s) %s"):format(tostring(side), EXPECTED_SIDE,
        Verdict(side == EXPECTED_SIDE)) }
    local expected = EXPECTED_ROOM[layoutId]
    if r.room then
        parts[#parts + 1] = ("room %s (expected %d) %s"):format(N(r.room), expected,
            Verdict(_G.math.abs(r.room - expected) < 0.05))
    elseif bossPlacement == "edge" then
        -- No room at the screen edge by design (UnitFrames:GetAuraRoom), and the edge is what
        -- an existing account has (LB-D15): a reading, not a failure (review 2026-12-01, SHOULD 2).
        parts[#parts + 1] = "room n/a at the screen edge"
    else
        parts[#parts + 1] = ("room none (boss %s; next to the target expected %d) %s"):format(
            tostring(bossPlacement), expected, Verdict(false))
    end
    -- Only against a room; at the edge the row wraps at its host's width.
    if r.extent and r.room then
        parts[#parts + 1] = ("width %s <= %d %s"):format(N(r.extent.width), expected,
            Verdict(r.extent.width <= expected + 0.05))
    end
    out:Add("   %s", _G.table.concat(parts, "  "))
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
    local chained = buffs.stored.after == "playerDebuffs" and buffs.stored.anchor == debuffs.stored.anchor
    local stack = (_G.tonumber(debuffs.stored.gap) or 0) + dH
        -- A missing afterGap falls back to gap, as the row does (Rows.lua:482; NOTE 7).
        + (chained and (_G.tonumber(buffs.stored.afterGap) or _G.tonumber(buffs.stored.gap) or 0) or 0) + bH
    local want = ASD26[layoutId]
    out:Add("AS-D26 %d debuffs (%s lines) + %d buffs (%s lines at %s) = stack %s above the frame's top"
        .. " (design %d %s); session A room %d (4k_desk) -> %s",
        ASD26_DEBUFFS, N(dLines), ASD26_BUFFS, N(bLines), N(bPer), N(stack), want.stack,
        Verdict(_G.math.abs(stack - want.stack) < 0.05), want.room,
        stack > want.room and ("over by " .. N(stack - want.room)) or ("fits, " .. N(want.room - stack) .. " spare"))
    if not chained then
        out:Add("   note: playerBuffs does not hang on playerDebuffs here, so the two rows overlap;"
            .. " the stack above is the chained arithmetic")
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
            BoxLines(out, r, layoutId, frames)
            SideLines(out, r, layoutId, bossPlacement)
        elseif r then
            off[#off + 1] = rowKey
        end
    end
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
