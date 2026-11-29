local ADDON_NAME, ns = ... -- luacheck: ignore

-- B47/B12 reference-layout capture: Arnvid positions everything in game by
-- hand, then `/realdev layoutdump` prints every value the defaults need —
-- pinned element positions straight from their DBs, and the small unit
-- frames' offsets RELATIVE to their anchor frames, computed from live rects
-- in exactly the coordinate form the UnitFrames `positions` table uses.
-- Paste the output back; the numbers get baked into the defaults.

local RealUI = _G.RealUI

local function fmt(v)
    if type(v) ~= "number" or _G.issecretvalue(v) then return tostring(v) end
    return ("%.1f"):format(v)
end

local function rect(frame)
    if not frame then return nil end
    local l, b, w, h = frame:GetRect()
    if not l or _G.issecretvalue(l) or _G.issecretvalue(b) then return nil end
    return l, b, w or 0, h or 0
end

-- The positions-table semantics per frame (see UnitFrames.lua RepositionFrames):
--   pet          BOTTOMLEFT  -> player BOTTOMLEFT
--   focus        BOTTOMLEFT  -> player BOTTOMLEFT
--   focustarget  TOPLEFT     -> focus  BOTTOMLEFT
--   targettarget BOTTOMRIGHT -> target BOTTOMRIGHT
local function RelativeOffset(frame, anchor, mode)
    local fl, fb, fw, fh = rect(frame)
    local al, ab, aw = rect(anchor)
    if not fl or not al then return nil end

    if mode == "BOTTOMLEFT" then
        return fl - al, fb - ab
    elseif mode == "BOTTOMRIGHT" then
        return (fl + fw) - (al + aw), fb - ab
    elseif mode == "TOPLEFT_TO_BOTTOMLEFT" then
        return fl - al, (fb + fh) - ab
    end
end

-- Alignment grid moved into RealUI as `/realui grid [spacing]`
-- (RealUI/Core/AlignGrid.lua); kept here as an alias for muscle memory.
function ns.commands:grid(arg)
    RealUI:ToggleAlignGrid(arg)
end

function ns.commands:layoutdump()
    local layout = (RealUI.db and RealUI.db.char.layout and RealUI.db.char.layout.current) or 1
    _G.print(("|cff00ccff[LayoutDump]|r layout=%d (1=DPS/Tank, 2=Healing)"):format(layout))

    local CastBars = RealUI:GetModule("CastBars", true)
    if CastBars and CastBars.db then
        for _, unit in _G.ipairs({"player", "target", "focus"}) do
            local pos = CastBars.db.profile[unit] and CastBars.db.profile[unit].position
            if pos then
                _G.print(("  castbar %s: anchorTo=%s point=%s x=%s y=%s"):format(
                    unit, tostring(pos.anchorTo), tostring(pos.point), fmt(pos.x), fmt(pos.y)))
            end
        end
    end

    local ClassResource = RealUI:GetModule("ClassResource", true)
    if ClassResource and ClassResource.db then
        local pos = ClassResource.db.class.points and ClassResource.db.class.points.position
        if pos then
            _G.print(("  classpoints: anchorTo=%s point=%s x=%s y=%s"):format(
                tostring(pos.anchorTo), tostring(pos.point), fmt(pos.x), fmt(pos.y)))
        end
        local barPos = ClassResource.db.class.bar and ClassResource.db.class.bar.position
        if barPos then
            _G.print(("  classbar: anchorTo=%s point=%s x=%s y=%s"):format(
                tostring(barPos.anchorTo), tostring(barPos.point), fmt(barPos.x), fmt(barPos.y)))
        end
    end

    local player = _G.RealUIPlayerFrame
    local target = _G.RealUITargetFrame
    local focus = _G.RealUIFocusFrame
    local sets = {
        {"pet", _G.RealUIPetFrame, player, "BOTTOMLEFT", "player"},
        {"focus", focus, player, "BOTTOMLEFT", "player"},
        {"focustarget", _G.RealUIFocusTargetFrame, focus, "TOPLEFT_TO_BOTTOMLEFT", "focus"},
        {"targettarget", _G.RealUITargetTargetFrame, target, "BOTTOMRIGHT", "target"},
    }
    for _, set in _G.ipairs(sets) do
        local name, frame, anchor, mode, anchorName = set[1], set[2], set[3], set[4], set[5]
        local x, y = RelativeOffset(frame, anchor, mode)
        if x then
            _G.print(("  %s: { x = %d, y = %d } -- vs %s (%s)"):format(
                name, _G.Round and _G.Round(x) or _G.math.floor(x + 0.5),
                _G.Round and _G.Round(y) or _G.math.floor(y + 0.5), anchorName, mode))
        else
            _G.print(("  %s: not measurable (frame hidden or secret rect)"):format(name))
        end
    end

    -- Group-frame anchors (B10 reference layout): screen-anchored holders.
    -- Printed in several point conventions; the bake picks the natural one.
    local uiW, uiH = _G.UIParent:GetWidth(), _G.UIParent:GetHeight()
    for _, holderName in _G.ipairs({"RealUIRaidAnchor", "RealUIPartyAnchor"}) do
        local holder = _G[holderName]
        local l, b, w, h = rect(holder)
        if l then
            local cx, cy = l + w / 2, b + h / 2
            _G.print(("  %s: BOTTOMLEFT(%d,%d) | BOTTOM(%d,%d) | LEFT(%d,%d) | TOP(%d,%d)"):format(
                holderName,
                l + 0.5, b + 0.5,
                cx - uiW / 2 + 0.5, b + 0.5,
                l + 0.5, cy - uiH / 2 + 0.5,
                cx - uiW / 2 + 0.5, (b + h) - uiH + 0.5))
        else
            _G.print(("  %s: not present (Grid2 loaded, or headers not spawned)"):format(holderName))
        end
    end

    -- layout-blueprint 5.9 (LB-D3 a): the band against the raid block.
    local UF = RealUI:GetModule("UnitFrames", true)
    -- Called in an if-block: an `and` chain keeps only the first return, which
    -- left needH nil and threw on the compare below.
    local bandH, needH
    if UF and UF.GetGroupBandFit then
        bandH, needH = UF:GetGroupBandFit()
    end
    local verdict = (type(bandH) == "number" and type(needH) == "number")
        and (bandH < needH and "TOO SMALL, the block reaches above the band" or "fits")
        or "can't tell"
    _G.print(bandH and ("  band: height %s, raid block needs %s -> %s"):format(fmt(bandH), fmt(needH), verdict)
        or "  band: none (RealUI_ActionBars gives no band; the link is on the fallback)")

    _G.print("|cff00ccff[LayoutDump]|r position everything first (frames visible: set a target/focus that has a target), then paste this output back.")
end
