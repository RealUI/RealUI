local _, private = ...
local AB = private.AB
local L = private.L

--[[ RealUI HuD integration: compute the bar layout from the HuD settings and
     write it into our own DB. Standalone (no RealUI) keeps the static
     defaults from Defaults.lua.

     The geometry is expressed in RealUI_ActionBars' own terms — real rendered
     extents, the B28 box model (visible gap = padding, frame gap = padding +
     2 borders), per-bar buttonSize/scale read from the user's settings.

     Lineage, since it explains the comments below: this math was ported from
     RealUI's `Modules/ActionBars.lua` ApplyABSettings, which computed in
     Bartender4 proportions (35px "math cells", 36px effective button pitch,
     -9 overlap padding). Those units are NOT ours and every one of them that
     survived the port has produced a bug — off-centre bars (fixed by
     switching horizontal centering to real extents) and a 5px-per-row error
     in vertical stacking (fixed the same way). If a bare numeric constant
     appears in this file again, check which addon's button size it belongs to.

     Trigger: RealUI recomputes on layout/spec/HuD changes through
     ApplyABSettings — we hooksecurefunc it and ride the same web. ]]--

-- Read-fallbacks only (mirror Defaults.lua) — the geometry reads the user's
-- per-bar buttonSize/padding/scale and never writes them back.
local BUTTON_SIZE = 27       -- RealUI's button face
local BUTTON_GAP = 2         -- true visible gap between borders (B28 box model)

local function IsOdd(value)
    return value % 2 == 1
end

--[[ Height of the strip the bottom bar row must clear (the Infobar).

     Takes the LARGER of the live frame height and the scaled BAR_HEIGHT
     constant rather than preferring the live value outright. The old
     `height > 0` guard accepted any positive number, so an Infobar caught
     mid-construction — sized but not yet laid out — yielded a too-small base
     and sat the bottom bar row on top of it. B65 is an unreproduced report of
     exactly that, and the failure is invisible afterwards because nothing
     re-runs the layout once the Infobar finishes sizing.

     The raw `16` last resort is deliberately last: it is the UNSCALED
     constant and is known to put bars ~29px under the Infobar on HiDPI (see
     the ActionBarsBotY section of the spec-swap steering doc).

     B333: a third candidate, the Infobar's height once the STORED scale
     settings are in effect (RealUI_Skins' GetSettledModdedHeight, B295). At
     login the Infobar is sized before Aurora's deferred UpdateUIScale sets the
     real uiMod, so both live candidates read low (16.2 instead of 20.16 at
     4K with a mod scale above 1). Out of combat the resize re-queues the pass
     at once; after a /reload in combat that pass waited for the fight to end
     and the bars and the linked raid block stood about 4 low until then. The
     settled height is right from the first pass. Once the deferred scale
     pass has run, it equals the live height when no scale change is pending; with a change stored but
     not yet reloaded it can be higher, and the bottom row sits that much
     high until the reload. ]]
local function GetBottomBase()
    local RealUI = _G.RealUI
    local scaled = 16
    if RealUI and RealUI.Scale and RealUI.Scale.Value then
        scaled = RealUI.Scale.Value(16) or 16
    end
    -- UIParent units, or nil before the Skins database exists (standalone has
    -- no RealUI at all).
    local settled = RealUI and RealUI.GetSettledModdedHeight
        and RealUI.GetSettledModdedHeight(16)

    -- The Infobar is a modded frame with its own scale (ResetScale), so its
    -- GetHeight is in ITS units, not UIParent's. Convert both candidates,
    -- or the base is only right when that scale happens to be 1.
    local infobar = _G.RealUI_Infobar
    if infobar and infobar.GetHeight then
        local infobarScale = infobar:GetScale() or 1
        scaled = scaled * infobarScale
        local height = infobar:GetHeight()
        if height then
            height = height * infobarScale
            if height > scaled then scaled = height end
        end
    end

    if settled and settled > scaled then return settled end
    return scaled
end

--[[ B65, the other half: taking the larger value stops us BELIEVING a
     half-built Infobar, but it does not fix the case the comment above
     admits — "nothing re-runs the layout once the Infobar finishes sizing".
     A layout computed while the Infobar was still smaller than its final
     height stays wrong for the rest of the session, which is exactly the
     shape of an unreproducible overlap report: it depends on load-order
     timing, and once it has happened nothing disturbs it.

     So watch the Infobar and recompute when its height actually changes.
     Cheap: OnSizeChanged fires rarely, the layout is only re-driven when the
     base moves by more than a rounding wobble, and there is no feedback loop
     because the bar layout never sizes the Infobar. ]]
local lastBottomBase
local function OnInfobarResized()
    local base = GetBottomBase()
    if lastBottomBase and _G.math.abs(base - lastBottomBase) < 0.5 then return end
    private.QueueSecure(private.ApplyRealUILayout)
end

function private.WatchInfobarHeight()
    local infobar = _G.RealUI_Infobar
    if not (infobar and infobar.HookScript) or infobar._ruiABHeightWatch then return end
    infobar._ruiABHeightWatch = true
    infobar:HookScript("OnSizeChanged", OnInfobarResized)
    -- A rescale moves its real height without firing OnSizeChanged.
    _G.hooksecurefunc(infobar, "SetScale", OnInfobarResized)
    -- The Infobar may already have grown past whatever the first layout used.
    OnInfobarResized()
end

-- Naga bar (6): its shipped CENTER -360 anchor sat at a different height
-- on every canvas size (60 units higher at 1440p than 1080p). While it
-- is untouched, bottom-align it with the lowest bar row, just right of
-- the centre bars. Any edit in the options sets `auto = false` and hands
-- the position back to the user. Kept out of ApplyRealUILayout for the
-- luacheck complexity limit.
-- B350: the spot this pass computed (UIParent units, before any step past a
-- stance column), so StepNagaPastStance can put bar 6 back on it. B386: kept
-- for every bar 6 record, a dragged one too (`written` false), with the
-- stepped left edge in `spotX`, for AB:GetNagaSpot.
local nagaBase
-- The gap bar 6 keeps from the centre bars and from a right stance column:
-- 13, as the stance column stands 13 off the centre bars (StancePetBar.lua
-- STANCE_BAR_GAP); 26 until 4.3.2 (owner, B350 follow-up). A bar 6 still on
-- its automatic spot (`auto = true`, whatever x it stored) is recomputed
-- by every layout pass, so saved profiles move with no migration; a dragged
-- one (`auto = false`) is never touched. The shipped CENTER 210 / -360
-- below is the default record's mark, not this spot: it stays.
local NAGA_GAP = 13

-- Bar 6's width in UIParent units, as Bar.lua lays its buttons out (columns
-- from the button count and rows).
local function NagaWidth(naga)
    local size = naga.buttonSize or BUTTON_SIZE
    local gap = (naga.padding or BUTTON_GAP) + (private.BUTTON_BORDER or 1) * 2
    local shown = naga.buttons or 12
    local rows = _G.math.max(1, _G.math.min(naga.rows or 4, shown))
    return (_G.math.ceil(shown / rows) * (size + gap) - gap) * (naga.scale or 1)
end

-- B386: the automatic spot is worked out for every bar 6 record, a dragged
-- one too, because the damage meter's Edit Mode spot is read from it
-- (AB:GetNagaSpot); only an automatic record is written.
local function PlaceNagaBar(barSizes, bottomBase, border)
    local naga = AB.dbActionBars.profile.actionbars[6]
    local pos = naga and naga.position
    if not pos then
        nagaBase = nil
        return
    end
    local size = naga.buttonSize or BUTTON_SIZE
    local gap = (naga.padding or BUTTON_GAP) + border * 2
    local scale = naga.scale or 1
    local rows = naga.rows or 4
    local height = (rows * (size + gap) - gap) * scale
    local centreWidth = _G.math.max(barSizes[1] or 0, barSizes[2] or 0, barSizes[3] or 0)
    local x = centreWidth / 2 + NAGA_GAP
    local top = bottomBase + gap * scale + height
    -- `pos` ties the spot to the record this pass computed it for: after a
    -- profile switch, a stance rebuild that runs before the next layout pass
    -- finds another profile's record and leaves bar 6 alone. AceDB hands back
    -- the same table when switching back to a profile it already holds; the
    -- check still holds because every pass replaces `nagaBase`. `spotX` is
    -- the automatic left edge after any step past a stance column; `written`
    -- says this pass put the record on the spot, which StepNagaPastStance
    -- requires before it writes (as before B386, when only such a pass made
    -- a `nagaBase`).
    nagaBase = { pos = pos, x = x, spotX = x, top = top, height = height, written = false }
    if not (pos.auto ~= false and (pos.auto
        or (pos.point == "CENTER" and pos.x == 210 and pos.y == -360))) then
        return
    end
    nagaBase.written = true
    naga.growHorizontal = "RIGHT"
    naga.growVertical = "DOWN"
    pos.auto = true
    pos.point = "BOTTOM"
    pos.x = x / scale
    pos.y = top / scale
end

--- B386: bar 6's automatic spot, for the damage meter's Edit Mode spot
--- (RealUI core, EditModeTemplates). Returns `left, right, enabled`: the
--- left and right edges in UIParent units from the bottom centre of the
--- screen, of the spot the last layout pass worked out (with any step past a
--- right stance column), also for a bar 6 the player dragged away. nil
--- before the first layout pass, after a profile switch until the next pass,
--- and while the addon is disabled. Reads data only; safe in combat.
function AB:GetNagaSpot()
    if not (nagaBase and AB:IsEnabled()) then return nil end
    local naga = AB.dbActionBars.profile.actionbars[6]
    if not (naga and naga.position == nagaBase.pos) then return nil end
    local left = nagaBase.spotX
    return left, left + NagaWidth(naga), naga.enabled and true or false
end

--[[ B350: bar 6 on its automatic spot steps past the stance bar while that
     stands as the right column (on its dock spot, enabled, with forms):
     bar 6's left edge goes to the column's right edge plus NAGA_GAP, the
     same gap it keeps from the centre bars. Only when the column would
     otherwise overlap bar 6 or come closer than that (so a column beside a higher or
     narrower bar, or in Free, moves nothing it does not have to). The
     column is read from its frame, so it holds in Free too, where it hangs
     from a bar the player placed. A hand-placed bar 6 (`auto = false`) is
     never touched, nor bars 7 and 8 (no automatic spot, B369).

     Runs after the stance bar is placed: in the layout pass, and after
     every stance rebuild (forms learned or lost, dock, size, enable, drag,
     Reset), and after a refresh of bars 1-3 (ActionBars.lua RefreshBar:
     Free drops and X/Y edits, Reset, size, buttons, scale), so a hidden or
     moved column gives bar 6 its spot back. The callers run queued
     (QueueSecure), or inside a layout pass that UpdateLayoutBand re-queues
     in combat (`/rab layout` and OnEnable call the pass directly); the
     combat guard below is a second line.
     Only the bar 6 record is written, and bar 6 is re-applied only when its
     x changed. Kept out of ApplyRealUILayout for the complexity limit.
     B386: the stepped spot is also kept (`nagaBase.spotX`) for a dragged
     bar 6, which is not moved, for AB:GetNagaSpot. ]]--
local function StanceColumnRect()
    local column = private.GetRightStanceColumn and private.GetRightStanceColumn()
    if not column then return nil end
    local left, right = column:GetLeft(), column:GetRight()
    local top, bottom = column:GetTop(), column:GetBottom()
    if not (left and right and top and bottom) then return nil end
    local k = column:GetEffectiveScale() / _G.UIParent:GetEffectiveScale()
    local centre = _G.UIParent:GetWidth() / 2
    return left * k - centre, right * k - centre, top * k, bottom * k
end

function private.StepNagaPastStance()
    if not nagaBase or _G.InCombatLockdown() then return end
    local naga = AB.dbActionBars.profile.actionbars[6]
    local pos = naga and naga.position
    if not (pos and pos == nagaBase.pos) then return end
    local scale = naga.scale or 1
    local x = nagaBase.x
    local colLeft, colRight, colTop, colBottom = StanceColumnRect()
    if colLeft then
        local width = NagaWidth(naga)
        local top, bottom = nagaBase.top, nagaBase.top - nagaBase.height
        local overlapsY = colBottom < top and colTop > bottom
        local tooClose = colLeft < x + width and colRight + NAGA_GAP > x
        if overlapsY and tooClose then
            x = colRight + NAGA_GAP
        end
    end
    nagaBase.spotX = x
    if not (nagaBase.written and pos.auto == true) then return end
    if _G.math.abs(pos.x * scale - x) < 0.01 then return end
    pos.x = x / scale
    if AB.bars[6] then AB.bars[6]:ApplyConfig() end
end

--[[ The layout band (spec actionbars-free-placement, phase 2; X1, B143).

     One frame for whatever is linked to the bars: it covers the free strip
     between the top bar group and the bottom bar group, so a consumer (the
     4.3.0 raid block, layout-blueprint) follows rows, Center, Vertical and
     the bar order without reading this addon's internals.

     THE CONTRACT, word for word from the spec's design.md ("layout-blueprint
     (B143): the layout band"). It does not change shape within the 4.x line
     without a note in the changelog.

     - Frame `RealUI_AB_LayoutBand`: plain `Frame`, child of `UIParent`, never
       hidden, no mouse, one anchor point and an explicit size (height at
       least 1), positioned only inside the queued layout function, out of
       combat. It covers the free strip between the top bar group and the
       bottom bar group.
     - `AB:GetLayoutBand()` returns `band, info`; `nil` before the first
       layout pass.
     - `info` fields: `placement` (`"layout"` or `"free"`), `virtual` (true in
       Free), `numTop`, `numBottom`, `reversed`, `sides`, `height` (the band's
       real height, may be zero or negative when there is no room), `width`
       (the widest enabled main bar).
     - Message `REALUI_ACTIONBARS_LAYOUT_CHANGED`, argument `info`, sent after
       each applied layout, out of combat. Dragging a Free bar does not move
       the band and sends no message.
     - A band with no room is reported through `info.height`, never through
       an inverted frame.

     HOW IT IS BUILT (not part of the contract's wording, but what a consumer
     can rely on):

     - Anchor: the band's BOTTOM against UIParent's BOTTOM, x 0, y = the top
       of the bottom group (the bottom base plus the summed row pitch of the
       enabled bottom-group bars; the bottom base itself with none). That is
       the frame top edge of the highest bottom bar, so the lower edge is
       exact in every case. The point is re-set in place, never cleared, so
       the band always has a rect once it exists.
     - `info.height`: from that edge up to half of UIParent's height plus the
       top offset minus the summed row pitch of the enabled top-group bars
       (the top offset line itself with none). Computed, unclamped. The
       frame is `width` by `max(1, info.height)`.
     - Insets, read from the engine's arithmetic (CHECKPOINT B measures them):
       the bottom bar's 1px border overhangs the band's lower edge by one
       border width; the upper edge is one frame gap (padding + 2 borders, 4
       at the shipped settings) below the lowest top bar's frame.
     - `width` is in UIParent units (bar scale applied); the shipped
       12-button extent, 368, when no main bar is enabled.
     - `sides` is `{ [4] = "RIGHT" | "LEFT", [5] = "RIGHT" | "LEFT" }`: the
       screen edge the engine places each side bar on. The side bars are not
       part of the band.
     - `info` is a NEW table on every applied pass (and `sides` a new table
       inside it). The one sent with the message is the one
       `AB:GetLayoutBand()` returns until the next pass. Read it, do not
       write to it, and do not keep it across passes.
     - The message is an AceEvent-3.0 message sent by the addon object
       ("RealUIActionBars"). A consumer embeds AceEvent-3.0 and calls
       `obj:RegisterMessage("REALUI_ACTIONBARS_LAYOUT_CHANGED", handler)`;
       the handler receives `(messageName, info)`.
     - In Free (AF-D8) the engine still runs, so the band reports where the
       stack WOULD be: `placement = "free"`, `virtual = true`. Nothing says
       where the bars really are.
     - The band is only ever touched in UpdateLayoutBand below, which
       ApplyRealUILayout calls and which refuses to run in combat lockdown:
       a protected frame anchored to the band makes the band protected by
       association, and moving it in combat would be a blocked action.
     - Not available (`AB:GetLayoutBand()` returns nil, no message): before
       the first successful pass, standalone, standing down for Bartender4,
       RealUI's database not ready, or this addon disabled. ]]--

local layoutBand, layoutBandInfo

-- The shipped main bar: 12 buttons in one row (Defaults.lua).
local MAIN_BAR_BUTTONS = 12

--- Place the band and build its `info`. Called from ApplyRealUILayout only,
--- after the bar records are computed and before the bars are applied.
--- Returns the new info, or nil when it did nothing (combat lockdown).
local function UpdateLayoutBand(topYOfs, bottomBase, pitchOf, isTopOf, barSizes, sidePositions, reverseOrder, border)
    -- Every queued caller gets here out of combat (QueueSecure). A DIRECT
    -- call during lockdown (`/rab layout`, an enable mid-fight) must not
    -- move the band: leave it and its info as they are, send nothing, and
    -- run the whole pass again when combat ends.
    if _G.InCombatLockdown() then
        private.QueueSecure(private.ApplyRealUILayout)
        return nil
    end

    local numTop, numBottom = 0, 0
    local topPitch, bottomPitch = 0, 0
    local width = 0
    for id = 1, 3 do
        local db = AB.dbActionBars.profile.actionbars[id]
        if db and db.enabled then
            if isTopOf[id] then
                numTop = numTop + 1
                topPitch = topPitch + pitchOf[id]
            else
                numBottom = numBottom + 1
                bottomPitch = bottomPitch + pitchOf[id]
            end
            width = _G.math.max(width, barSizes[id] or 0)
        end
    end
    if width <= 0 then
        width = BUTTON_SIZE * MAIN_BAR_BUTTONS + (BUTTON_GAP + border * 2) * (MAIN_BAR_BUTTONS - 1)
    end

    -- Both edges in UIParent units from the bottom of the screen. The bottom
    -- bars' top edges are `bottomBase + stack + pitch` and the top bars hang
    -- from UIParent's CENTER at `topYOfs - stack` (the placement loop in
    -- ApplyRealUILayout), so these are the two groups' inner edges.
    local lowerEdge = bottomBase + bottomPitch
    local upperEdge = _G.UIParent:GetHeight() / 2 + topYOfs - topPitch
    local height = upperEdge - lowerEdge

    if not layoutBand then
        layoutBand = _G.CreateFrame("Frame", "RealUI_AB_LayoutBand", _G.UIParent)
        layoutBand:EnableMouse(false)
    end
    -- One anchor point, re-set in place (same point name replaces itself),
    -- and an explicit size that is never inverted: no room shows as a
    -- one-unit strip on the lower edge, with the real figure in info.height.
    layoutBand:SetPoint("BOTTOM", _G.UIParent, "BOTTOM", 0, lowerEdge)
    layoutBand:SetSize(width, _G.math.max(1, height))

    local placement = private.GetPlacement()
    layoutBandInfo = {
        placement = placement,
        virtual = placement == "free",
        numTop = numTop,
        numBottom = numBottom,
        reversed = reverseOrder and true or false,
        sides = { [4] = sidePositions[4], [5] = sidePositions[5] },
        height = height,
        width = width,
    }
    return layoutBandInfo
end

--- Tell consumers a layout was applied. `info` is UpdateLayoutBand's result:
--- nil when the band was not touched (a direct call in combat), and then
--- nothing is sent. Kept out of ApplyRealUILayout, like PlaceNagaBar, for the
--- luacheck complexity limit.
local function AnnounceLayoutBand(info)
    if info then
        AB:SendMessage("REALUI_ACTIONBARS_LAYOUT_CHANGED", info)
    end
end

--- The layout band and its info (the contract is in the comment block above).
--- Returns nil before the first successful layout pass and while the addon
--- is disabled.
function AB:GetLayoutBand()
    if not (layoutBand and layoutBandInfo and AB:IsEnabled()) then return nil end
    return layoutBand, layoutBandInfo
end

--[[ The Vertical slider's baseline for the bottom bars (layout-blueprint
     group 14, LB-D19).

     The bottom bars follow the slider by `stored ActionBarsY - baseline`,
     raise only. 4.3.0 changed the core ActionBarsY default (-161.5 / -115.5
     to -138.0 on both layouts), so a store filled on 4.2.x must still be
     measured against the default it was filled with, or an untouched Healing
     profile reads as a +31 slider move and its bottom bars rise. RealUI core
     answers which baseline a layout's store is measured in:
     HuDPositioning:GetActionBarsYState(layoutId, positionsTable), second
     return; the new default for a store with the `barGapDefault` marker or
     no ActionBarsY, the 4.2.x default otherwise. It reads the table and
     writes nothing.

     Fallback, unchanged from 4.2.x: RealUI.defaultPositions[layout]
     .ActionBarsY, when RealUI core has no such function (older core) or it
     returns nil (HuDPositioning not calculated yet). Only the bottom bars'
     delta uses this; the top bars, the stored value and the raise-only clamp
     do not change. Kept out of ApplyRealUILayout for the luacheck complexity
     limit. ]]--
local lastVertical  -- for /rab dump: the last pass's ActionBarsY, baseline, source, raise

--- Returns the baseline and where it came from ("core: 4.3.0 default",
--- "core: 4.2.x default", "fallback: defaultPositions"), or nil and
--- "none" when there is no baseline at all.
local function GetVerticalBaseline(RealUI, cLayout, layoutPositions, defaultLayoutPositions)
    local HP = RealUI.HuDPositioning
    if HP and HP.GetActionBarsYState then
        local _, baseline, _, newDefault = HP:GetActionBarsYState(cLayout, layoutPositions)
        if baseline then
            return baseline, (baseline == newDefault) and "core: 4.3.0 default" or "core: 4.2.x default"
        end
    end
    local fallback = defaultLayoutPositions.ActionBarsY
    if fallback then return fallback, "fallback: defaultPositions" end
    return nil, "none"
end

--- /rab dump: the band's anchor, frame size and info.
function private.DumpLayoutBand()
    local band, info = AB:GetLayoutBand()
    if not band then
        _G.print("band: none (no layout pass yet, or the addon is disabled)")
        return
    end
    local point, rel, relPoint, x, y = band:GetPoint(1)
    local relName = rel and rel.GetName and (rel:GetName() or "?anon?") or "?nil?"
    _G.print(("band: %s->%s %s %.2f,%.2f | frame %.2fx%.2f | points %d | %s"):format(
        _G.tostring(point), relName, _G.tostring(relPoint), x or 0, y or 0,
        band:GetWidth(), band:GetHeight(), band:GetNumPoints(),
        band:IsShown() and "shown" or "HIDDEN"))
    _G.print(("band info: placement=%s virtual=%s numTop=%d numBottom=%d reversed=%s sides=4:%s,5:%s height=%.2f width=%.2f"):format(
        _G.tostring(info.placement), _G.tostring(info.virtual), info.numTop, info.numBottom,
        _G.tostring(info.reversed), _G.tostring(info.sides[4]), _G.tostring(info.sides[5]),
        info.height, info.width))
end

--- /rab dump: the Vertical slider reading the last layout pass used for the
--- bottom bars, so a profile's era (4.2.x or 4.3.0 baseline) can be read.
function private.DumpVerticalBaseline()
    local v = lastVertical
    if not v then
        _G.print("vertical: none (no layout pass yet)")
        return
    end
    _G.print(("vertical: layout %d ActionBarsY=%s (used %.2f) baseline=%s (%s) bottom raise=%.2f"):format(
        v.layout, v.stored and ("%.2f"):format(v.stored) or "nil (default)", v.abY,
        v.baseline and ("%.2f"):format(v.baseline) or "nil", v.source, v.raise))
end

-- B313: the lowest enabled centre bar (1 to 3), for a stance column to stand
-- by. Bottom-group rows count up from the Infobar (row 1 lowest), top-group
-- rows down from the HuD (the highest row lowest); any bottom bar is below
-- every top bar. Lifted out of ApplyRealUILayout for the luacheck complexity
-- limit, as PlaceNagaBar was.
local function FindLowestCentreBar(rowOf, isTopOf)
    local lowestID, lowestKey
    for id = 1, 3 do
        local db = AB.dbActionBars.profile.actionbars[id]
        if db and db.enabled then
            local key = isTopOf[id] and (10 - rowOf[id]) or rowOf[id]
            if not lowestKey or key < lowestKey then
                lowestID, lowestKey = id, key
            end
        end
    end
    return lowestID
end

function private.ApplyRealUILayout()
    local RealUI = _G.RealUI
    if not (RealUI and RealUI.db and RealUI.db.profile) then return false, L["Reason_NoRealUI"] end
    local abModule = RealUI.GetModule and RealUI:GetModule("ActionBars", true)
    if not (abModule and abModule.db and abModule.db.profile) then return false, L["Reason_NoModule"] end

    local cLayout = RealUI.cLayout or 1
    local barSettings = abModule.db.profile[cLayout]
    if not barSettings then return false, L["Reason_NoBarSettings"]:format(_G.tostring(cLayout)) end

    local ndb = RealUI.db.profile
    local layoutPositions = ndb.positions and ndb.positions[cLayout]
    if not layoutPositions then return false, L["Reason_NoPositions"]:format(_G.tostring(cLayout)) end

    local numTopBars = (barSettings.centerPositions or 2) - 1
    local sidePositions
    if barSettings.sidePositions == 1 then
        sidePositions = { [4] = "RIGHT", [5] = "RIGHT" }
    elseif barSettings.sidePositions == 2 then
        sidePositions = { [4] = "RIGHT", [5] = "LEFT" }
    else
        sidePositions = { [4] = "LEFT", [5] = "LEFT" }
    end

    local hudSizeOffsets = RealUI.hudSizeOffsets or {}
    local hudSize = ndb.settings and ndb.settings.hudSize
    local sizeOffsets = (hudSize and hudSizeOffsets[hudSize]) or hudSizeOffsets[2] or hudSizeOffsets[1] or {}
    -- A MISSING key is not zero. `positions[layout]` can exist while individual
    -- keys were never populated — observed 2026-08-22 on RealUI-Healing, where
    -- /bardumptrace reported `abY=nil hudY=nil`. The old `or 0` silently
    -- substituted screen origin for the layout's intended baseline: layout 2
    -- should total -38 + -115.5 + -20 = -173.5 and instead got -20, lifting
    -- every centre bar 153 units up the screen. Fall back to the layout
    -- DEFAULTS, which is what an unpopulated profile is supposed to inherit.
    local defaultLayoutPositions = (RealUI.defaultPositions and RealUI.defaultPositions[cLayout]) or {}
    local hudY = layoutPositions.HuDY or defaultLayoutPositions.HuDY or 0
    local abY = layoutPositions.ActionBarsY or defaultLayoutPositions.ActionBarsY or 0
    local topYOfs = hudY + abY + (sizeOffsets.ActionBarsY or 0)
    -- B11: the HuD "Vertical" slider writes positions[layout].ActionBarsY,
    -- which only top (CENTER-anchored) bars consume via topYOfs — bottom
    -- bars sat at the infobar and ignored it, so the slider was dead on any
    -- layout with bottom bars. Bottom bars now follow the USER's slider
    -- delta: current value minus the computed baseline HuDPositioning keeps
    -- in RealUI.defaultPositions. Untouched slider -> delta 0 -> bottom bars
    -- stay exactly on the infobar, same as always.
    -- Uses the same resolved `abY` as topYOfs above: when the profile has no
    -- saved value it equals the baseline, so the delta is 0 and bottom bars
    -- sit on the infobar exactly as an untouched slider should leave them.
    -- LB-D19: the baseline is the default this layout's store was filled
    -- with (GetVerticalBaseline above), not always today's default.
    local baselineY, baselineSource = GetVerticalBaseline(RealUI, cLayout, layoutPositions, defaultLayoutPositions)
    local sliderDelta = 0
    if baselineY then
        sliderDelta = abY - baselineY
    end
    local rawBottomBase = GetBottomBase()
    -- Remembered so the Infobar watcher can tell a real height change from
    -- the float wobble a rescale produces (B65).
    lastBottomBase = rawBottomBase
    -- Bars anchor by their TOP edge, so each bottom row's own pitch is added
    -- at placement below. This was `+ 14`, a constant that only matched when
    -- the unscaled Infobar height overstated the real one by about a row
    -- (1440p HiDPI); at 0.64 it sank the row into the Infobar, at 4K it left
    -- a 16-unit gap.
    -- The slider may RAISE the bottom bars, never sink them into the Infobar.
    -- The delta is only a true slider reading when the saved ActionBarsY was
    -- written by the slider; profiles also carry values filled from an older
    -- calculation (HuD size / resolution multipliers), and those read as a
    -- phantom negative delta — -17 at 1440p, which put the row under the bar.
    local bottomBase = rawBottomBase + _G.math.max(0, sliderDelta)
    lastVertical = {
        layout = cLayout, stored = layoutPositions.ActionBarsY, abY = abY,
        baseline = baselineY, source = baselineSource, raise = bottomBase - rawBottomBase,
    }

    local border = private.BUTTON_BORDER or 1

    --[[ Vertical stacking of the centre/bottom bars.

         This used to advance a fixed 36px per row (a 35px "math cell" plus 1)
         — inherited from ApplyABSettings, where 36 is BARTENDER4's button
         height. RealUI's own buttons are 27px with the B28 box model, so the
         correct row pitch is buttonSize + frame gap = 27 + 4 = 31, which is
         exactly what the shipped static defaults encode (Defaults.lua bars 2
         and 3 sit 31 apart). The computed layout and the static defaults
         therefore disagreed by 5px per stacked row, and every stacked bar
         carried BT4's proportions rather than ours.

         Now the rows stack on the REAL rendered heights, the same correction
         the horizontal centering already got. Bars may differ in size, so the
         offset for a row is the cumulative pitch of the rows beneath it.

         Row mapping is hoisted out of the placement loop below (it only
         depends on id and numTopBars) so the cumulative sums can be built
         before any bar is positioned. ]]--
    --[[ Each centre bar takes a screen slot, 1 to 3 from the top: bar N in
         slot N normally, bar 1 lowest when the order is reversed
         (`reverseCenterOrder`, 3-2-1 from the top, as Blizzard's bars stack).
         The first numTopBars slots are the centre group, whose rows count
         downward from the HuD; the rest are the bottom group, whose rows
         count upward from the infobar (row 1 = the lowest bar). ]]--
    local reverseOrder = barSettings.reverseCenterOrder
    local rowOf, isTopOf = {}, {}
    local pitchOf = {}
    for id = 1, 3 do
        local db = AB.dbActionBars.profile.actionbars[id]
        local slot = reverseOrder and (4 - id) or id
        local isTopBar = slot <= numTopBars
        isTopOf[id] = isTopBar
        rowOf[id] = isTopBar and slot or (4 - slot)

        if db and db.enabled then
            local buttonSize = db.buttonSize or BUTTON_SIZE
            local gap = (db.padding or BUTTON_GAP) + border * 2
            pitchOf[id] = (buttonSize + gap) * (db.scale or 1)
        else
            pitchOf[id] = 0
        end
    end

    --- Cumulative offset from a group's base to the given row: the summed
    --- pitch of every enabled bar occupying a lower row in the same group.
    local function StackOffset(isTopBar, row)
        local offset = 0
        for id = 1, 3 do
            if isTopOf[id] == isTopBar and rowOf[id] < row then
                offset = offset + pitchOf[id]
            end
        end
        return offset
    end

    local barSizes = {}
    for id = 1, 5 do
        local db = AB.dbActionBars.profile.actionbars[id]
        if db and db.enabled then
            local numButtons = db.buttons or 12
            -- Per-bar look settings belong to the USER. They are AceDB
            -- defaults (Defaults.lua: 27px buttons, 2px visible gap,
            -- scale 1), so the shipped look arrives as a default — the
            -- geometry only READS them. Force-writing 27/0/1 here on every
            -- recompute was the last settings-reset vector left after the
            -- B43/B44 coordinator fixes: with RealUI_ActionBarsDB now
            -- profile-switched via ProfileCoordinator, every swap ran a
            -- recompute that wiped configured per-bar values.
            local buttonSize = db.buttonSize or BUTTON_SIZE
            local gap = (db.padding or BUTTON_GAP) + border * 2  -- frame gap (B28 box model)
            local scale = db.scale or 1
            -- REAL rendered extent in SCREEN pixels (border-aware gaps, bar
            -- scale applied), not the 35+1 math cells ApplyABSettings used —
            -- centering with the math width left bars half-a-cell-per-button
            -- off on screen.
            local frameExtent = buttonSize * numButtons + gap * (numButtons - 1)
            barSizes[id] = frameExtent * scale

            local isVertBar = id > 3
            local isRightBar = isVertBar and sidePositions[id] == "RIGHT"
            local isTopBar = not isVertBar and isTopOf[id]

            local x, y, point
            if isVertBar then
                -- B05: the bar's grow corner IS its screen corner (Bar.lua
                -- anchoring) and the 1px border overhangs the frame — the
                -- BT4-era x = +/-8 pushed side bars 8px past the screen edge
                -- (clipping the keybind text with them). Inset one border
                -- width so the bar sits fully on-screen, border flush with
                -- the edge.
                x = (isRightBar and -border or border) * scale
                if sidePositions[4] == sidePositions[5] then
                    -- Linked side bars stack: bar 4 above bar 5, with the
                    -- same visible gap between the bars as between buttons.
                    if id == 4 then
                        y = barSizes[4] + gap * scale + 10.5
                    else
                        y = 10.5
                    end
                else
                    -- Vertically centered on the side point (top edge at half
                    -- the real height; half-pixel nudge keeps odd heights on
                    -- the pixel grid).
                    y = (barSizes[id] / 2) + 10
                    if IsOdd(frameExtent) then y = y + 0.5 end
                end
                point = sidePositions[id]
                db.flyoutDirection = (sidePositions[id] == "LEFT") and "RIGHT" or "LEFT"
                db.rows = 12
                db.growHorizontal = isRightBar and "LEFT" or "RIGHT"
            else
                -- Horizontally centered: left edge at half the real width
                -- (the outside borders overhang symmetrically, so centering
                -- the frame centers the visual too).
                x = -(barSizes[id] / 2)
                if IsOdd(frameExtent) then x = x + 0.5 end

                -- Real-height stacking (see StackOffset above): top bars grow
                -- downward from the HuD offset, bottom bars upward from the
                -- infobar base.
                local stack = StackOffset(isTopBar, rowOf[id])
                y = isTopBar and (topYOfs - stack) or (bottomBase + stack + pitchOf[id])

                point = isTopBar and "CENTER" or "BOTTOM"
                db.flyoutDirection = isTopBar and "DOWN" or "UP"
                db.rows = 1
                db.growHorizontal = "RIGHT"
            end

            -- NO writes to buttonSize/padding/scale here — user-owned (see
            -- above). The layout engine owns only orientation + position.
            db.growVertical = "DOWN"
            db.position.point = point
            -- x/y above are screen-space intents; SetPoint offsets live in
            -- the bar's scaled space (Bar.lua sets scale before anchoring),
            -- so store them divided by the bar's scale.
            db.position.x = x / scale
            db.position.y = y / scale
        else
            barSizes[id] = 0
        end
    end

    PlaceNagaBar(barSizes, bottomBase, border)

    -- B313: the lowest enabled centre bar, for a stance column to stand by.
    if private.SetLowestCentreBar then
        private.SetLowestCentreBar(FindLowestCentreBar(rowOf, isTopOf))
    end

    -- The layout band, from the same values the bars were just placed with.
    -- Before ApplyAllBars so the band and the bars move in one pass; the
    -- engine's writes to the bar records above are untouched by it.
    local bandInfo = UpdateLayoutBand(topYOfs, bottomBase, pitchOf, isTopOf, barSizes,
        sidePositions, reverseOrder, border)

    private.ApplyAllBars()

    -- B313: a stance column stands by the bars just applied
    if private.PlaceStanceBar then
        private.PlaceStanceBar()
    end
    -- B350: bar 6 steps past a right stance column (after it is placed).
    private.StepNagaPastStance()

    -- After the bars are applied, still inside this (queued) call.
    AnnounceLayoutBand(bandInfo)
    return true
end

function private.SetupRealUIIntegration()
    local RealUI = _G.RealUI
    if not (RealUI and RealUI.GetModule) then return end
    local abModule = RealUI:GetModule("ActionBars", true)
    if not abModule then return end

    -- Ride RealUI's own recompute triggers (layout swaps, HuD size, spec
    -- changes): whenever it recomputes the bar layout, re-apply ours.
    _G.hooksecurefunc(abModule, "ApplyABSettings", function()
        private.QueueSecure(private.ApplyRealUILayout)
    end)

    -- B65: recompute if the Infobar settles at a different height than the
    -- one the first layout saw.
    private.WatchInfobarHeight()
end
