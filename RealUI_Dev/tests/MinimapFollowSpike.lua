local ADDON_NAME, ns = ... -- luacheck: ignore

-- /realdev minimapfollow <sub> [arg]
--
-- realui-minimap-editmode phase 1 (task 1.1, B280): the spike behind CHECKPOINT S.
-- Nothing here ships and nothing is saved by it. A /reload undoes everything. See the
-- spec's design.md, "The takeover, as decided" and "What the spike has to show".
--
--   on                 the map in the middle of Edit Mode's Minimap box, as large as the
--                      box's shorter side, sized again whenever the box changes
--   off                back to RealUI's own size and spot
--   strip [on|off]     retail: Blizzard's empty tracking frame kept hidden, or shown again
--   redraw [zoom|next|mask]
--                      how the picture is forced to the new size: a zoom step and back at
--                      once (the default), back on the next frame, or the mask set again.
--                      Does it once, and is the way used from then on
--   read               where box and map stand, what the box is made of, protection
--   corners [list|clear]
--                      one line for the corner the box is in now; "list" prints them all
--   scan               issecurevariable over the box, its Selection, the spot Edit Mode
--                      keeps for it and EditModeManagerFrame
--   userplaced [off]   is SetUserPlaced(true) taken while the map hangs on the box, and
--                      where the map stood during the last login or reload
--   norect             what GetRect gives for the box, and for hidden or unplaced frames
--                      of the spike's own
--   control            the scan's positive control. Taints Edit Mode until a /reload. Last.
--                      Open and close Edit Mode once before it: the key has to be empty
--
-- On Blizzard's frames: MinimapCluster, its Selection and EditModeManagerFrame are only
-- read, apart from "control". The map (Minimap) is RealUI's to place, and is moved and
-- sized out of combat only.
--
-- RealUI puts the map back itself (MinimapAdv:UpdateMinimapPosition: every loading screen,
-- each Position option, Farm Mode). A post-hook on that function, which is RealUI's own,
-- takes the map over again in the same frame.

local POLL_INTERVAL = 0.1 -- seconds between two looks at the box
local SETTLE_TIME = 1     -- how long to keep looking after an event or after Edit Mode closes
local TOLERANCE = 0.05    -- size differences below this are left alone
local MIN_SIDE = 20       -- a box smaller than this has not been laid out
local MAX_NAMES = 12      -- addon-owned keys printed per table

local SQUARE_MASK = [[Interface\AddOns\RealUI\Media\Minimap\SquareMinimapMask]] -- as MinimapAdv
local ANCHOR_FLAG = "editModeSystemAnchorDirty"
local PLANTED_KEY = "realuiScanControl" -- "control" writes it on the manager

local following = false      -- "on"
local editModeActive = false -- between EditMode.Enter and EditMode.Exit
local watchUntil = 0         -- GetTime() until which the watch goes on without Edit Mode
local watchReason = "on"     -- what the watch is running for, printed by "read"
local stripWanted = false
local stripHooked, realuiHooked, watchReady = false, false, false
local redrawMode = "zoom"
local zoomToRestore          -- "next": the zoom to go back to
local sizedCount, sizedReason, takenBack = 0, nil, 0
local cornerLines = {}
local loginTrace = {}

-- Helpers ---------------------------------------------------------------------

-- An indented line goes on with the one before it and has no name in front: shorter to paste.
local function Print(fmt, ...)
    _G.print((fmt:find("^  ") and "" or "|cff00ccff[minimapfollow]|r ") .. fmt:format(...))
end

-- Coordinates can be nil or secret (12.x): nothing is computed with one before this says yes.
local function Readable(value)
    if type(value) ~= "number" then return false end
    return not (_G.issecretvalue and _G.issecretvalue(value))
end

local function Num(value)
    if value == nil then return "nil" end
    if not Readable(value) then return "<secret>" end
    return ("%.1f"):format(_G.math.floor(value * 10 + 0.5) / 10) -- floor: never "-0.0"
end

local function YesNo(value)
    return value and "yes" or "no"
end

local function NameOf(frame)
    if frame == nil then return "nil" end
    if type(frame) ~= "table" then return tostring(frame) end
    return frame.GetDebugName and frame:GetDebugName() or tostring(frame)
end

local function PointText(frame)
    if frame:GetNumPoints() == 0 then return "no point" end
    local point, relativeTo, relativePoint, x, y = frame:GetPoint(1)
    return ("%s on %s %s %s, %s"):format(tostring(point), NameOf(relativeTo), tostring(relativePoint), Num(x), Num(y))
end

local function RectText(frame)
    local left, bottom, width, height = frame:GetRect()
    if left == nil then return "nil" end
    return ("%s, %s, %s by %s"):format(Num(left), Num(bottom), Num(width), Num(height))
end

local function RefusedInCombat()
    if not _G.InCombatLockdown() then return false end
    Print("not in combat")
    return true
end

--- A frame's rect in UIParent's units: left, bottom, width, height, or nil.
local function ScreenRect(frame)
    local left, bottom, width, height = frame:GetRect()
    local scale, parentScale = frame:GetEffectiveScale(), _G.UIParent:GetEffectiveScale()
    if not (Readable(left) and Readable(bottom) and Readable(width) and Readable(height)
            and Readable(scale) and Readable(parentScale)) or parentScale == 0 then
        return nil
    end
    local ratio = scale / parentScale
    return left * ratio, bottom * ratio, width * ratio, height * ratio
end

--- The corner rule: the quarter of the screen a rect's centre is in, as an anchor name.
--- Pure arithmetic. A centre on a middle line counts as top, or as left.
local function CornerOf(left, bottom, width, height, screenLeft, screenBottom, screenWidth, screenHeight)
    if not left then return nil end
    local isTop = bottom + height / 2 >= screenBottom + screenHeight / 2
    local isLeft = left + width / 2 <= screenLeft + screenWidth / 2
    return (isTop and "TOP" or "BOTTOM") .. (isLeft and "LEFT" or "RIGHT")
end

--- The map's side in its own units: the box's shorter side with the scales between the two
--- divided out (the container's, and RealUI's own if it is not 1). Nil without a usable box.
local function WantedSide()
    local box = _G.MinimapCluster
    local width, height = box:GetSize()
    local boxScale, mapScale = box:GetEffectiveScale(), _G.Minimap:GetEffectiveScale()
    if not (Readable(width) and Readable(height) and Readable(boxScale) and Readable(mapScale)) then return nil end
    local side = _G.math.min(width, height)
    if side < MIN_SIDE or mapScale <= 0 then return nil end
    return side * boxScale / mapScale
end

local function SizePercent()
    local scale = _G.MinimapCluster.MinimapContainer:GetScale()
    return Readable(scale) and ("%.0f%%"):format(scale * 100) or "?"
end

-- The redraw ------------------------------------------------------------------

-- SetSize leaves the picture at its old size until the player moves. SetZoom has no source to
-- read; that a step away and back in one frame is taken at once is what HereBeDragons-Pins
-- relies on (UpdateMinimapZoom), and to the same level there may be nothing to do.
local function Redraw()
    local map = _G.Minimap
    if redrawMode == "mask" then
        map:SetMaskTexture(SQUARE_MASK)
        return
    end
    local zoom, levels = zoomToRestore or map:GetZoom(), map:GetZoomLevels()
    if levels < 2 then return end
    map:SetZoom(zoom < levels - 1 and zoom + 1 or zoom - 1)
    if redrawMode == "zoom" then
        map:SetZoom(zoom)
        zoomToRestore = nil
    elseif not zoomToRestore then
        zoomToRestore = zoom
        _G.C_Timer.After(0, function()
            if zoomToRestore then
                map:SetZoom(zoomToRestore)
                zoomToRestore = nil
            end
        end)
    end
end

-- Following the box -----------------------------------------------------------

local function HangsOnBox()
    local map = _G.Minimap
    if map:GetNumPoints() ~= 1 then return false end
    local point, relativeTo, relativePoint = map:GetPoint(1)
    return point == "CENTER" and relativeTo == _G.MinimapCluster and relativePoint == "CENTER"
end

--- Put the map on the box and size it, if either is not so already. Out of combat only: the
--- map is protected. Returns the side in the map's units, or nil when nothing could be done.
local function Follow(reason)
    if not following or _G.InCombatLockdown() then return nil end
    local map = _G.Minimap
    if map:GetScale() ~= 1 then map:SetScale(1) end
    local side = WantedSide()
    if not side then return nil end -- no usable box: the map stays where it is
    if not HangsOnBox() then
        map:ClearAllPoints()
        map:SetPoint("CENTER", _G.MinimapCluster, "CENTER")
    end
    if _G.math.abs(map:GetWidth() - side) > TOLERANCE or _G.math.abs(map:GetHeight() - side) > TOLERANCE then
        map:SetSize(side, side)
        sizedCount, sizedReason = sizedCount + 1, reason
        Redraw()
    end
    return side
end

local watcher = _G.CreateFrame("Frame")
local sinceLook = 0

local function OnWatchUpdate(self, elapsed)
    sinceLook = sinceLook + elapsed
    if sinceLook < POLL_INTERVAL then return end
    sinceLook = 0
    Follow(watchReason)
    if not following or not (editModeActive or _G.GetTime() < watchUntil) then
        self:SetScript("OnUpdate", nil)
    end
end

--- Look at the box from the spike's own OnUpdate, never from the caller: the callers run
--- inside Blizzard's Edit Mode or beside its event handler, before the box is laid out.
local function Watch(reason)
    if not following then return end
    watchReason = reason
    watchUntil = _G.GetTime() + SETTLE_TIME
    sinceLook = 0
    watcher:SetScript("OnUpdate", OnWatchUpdate)
end

local function StartWatching()
    if watchReady then return end
    watchReady = true
    -- EventRegistry's dispatch is a taint barrier (RealUI_ActionBars/Movers.lua). Leaving Edit
    -- Mode reverts what was not saved just before EditMode.Exit: the settle time covers it.
    if _G.EventRegistry then
        _G.EventRegistry:RegisterCallback("EditMode.Enter", function()
            editModeActive = true
            Watch("Edit Mode open")
        end, watcher)
        _G.EventRegistry:RegisterCallback("EditMode.Exit", function()
            editModeActive = false
            Watch("Edit Mode closed")
        end, watcher)
    end
    -- A spec swap applies the layouts from Edit Mode's own handler of the spec event
    -- (EditModeManager.lua, OnEvent), not only through EDIT_MODE_LAYOUTS_UPDATED.
    watcher:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
    watcher:RegisterUnitEvent("PLAYER_SPECIALIZATION_CHANGED", "player")
    watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
    watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
    watcher:SetScript("OnEvent", function(_, event) Watch(event) end)
end

-- RealUI's module table, not a Blizzard object. The hook also runs after the function has only
-- queued itself in combat; Follow does nothing then, and the queued call runs the hook again.
local function HookRealUI(minimapAdv)
    if realuiHooked then return end
    realuiHooked = true
    _G.hooksecurefunc(minimapAdv, "UpdateMinimapPosition", function()
        if following and not _G.InCombatLockdown() then
            takenBack = takenBack + 1
            Follow("RealUI placed the map")
        end
    end)
end

-- Subcommands -----------------------------------------------------------------

local sub = {}

function sub.on()
    if RefusedInCombat() then return end
    local minimapAdv = _G.RealUIMinimap
    if not (minimapAdv and minimapAdv.UpdateMinimapPosition and minimapAdv:IsEnabled()) then
        Print("RealUI's minimap module is not running")
        return
    end
    if not WantedSide() then
        Print("the box has no usable size, the map stays where it is. Run |cffffff00read|r and |cffffff00norect|r")
        return
    end
    following = true
    HookRealUI(minimapAdv)
    StartWatching()
    -- typed with Edit Mode open, Enter has already gone by
    editModeActive = _G.EditModeManagerFrame ~= nil and _G.EditModeManagerFrame:IsShown()
    Follow("on")
    Watch(editModeActive and "Edit Mode open" or "on")
    local _, _, width = ScreenRect(_G.Minimap)
    local boxWidth, boxHeight = _G.MinimapCluster:GetSize()
    Print("on: the map is %s square, the box %s by %s at Size %s", Num(width), Num(boxWidth), Num(boxHeight), SizePercent())
end

function sub.off()
    if RefusedInCombat() then return end
    if not following then
        Print("it is not on")
        return
    end
    following = false
    watcher:SetScript("OnUpdate", nil)
    _G.RealUIMinimap:UpdateMinimapPosition()
    Redraw()
    Print("off: the map is RealUI's again, %s, %s square. The tracking frame %s", PointText(_G.Minimap),
        Num(_G.Minimap:GetWidth()), stripWanted and "is still kept hidden (strip off)" or "was left alone")
end

function sub.strip(state)
    if RefusedInCombat() then return end
    if _G.RealUI.isForever then
        Print("strip is for retail: on WoW Forever the box would get worse, not better")
        return
    end
    local tracking = _G.MinimapCluster.Tracking
    if state == "off" then
        stripWanted = false
        tracking:Show()
    else
        stripWanted = true
        if not stripHooked then -- MinimapAdv's KeepHidden, with a way back
            stripHooked = true
            tracking:HookScript("OnShow", function(self)
                if stripWanted then self:Hide() end
            end)
        end
        tracking:Hide()
    end
    Print("strip %s: the tracking frame is %s. The box takes its new size the next time Blizzard lays it out: change Size once",
        stripWanted and "on" or "off", tracking:IsShown() and "shown" or "hidden")
end

function sub.redraw(mode)
    if mode and mode ~= "zoom" and mode ~= "next" and mode ~= "mask" then
        Print("redraw [zoom | next | mask]")
        return
    end
    redrawMode = mode or redrawMode
    Redraw()
    Print("redraw: %s, used from now on", redrawMode)
end

--- The shown children the box's size is measured from (ResizeLayoutMixin:Layout), with their
--- sizes on screen.
local function BoxParts()
    local parts = {}
    local function Add(...)
        for i = 1, _G.select("#", ...) do
            local part = _G.select(i, ...)
            if part:IsShown() and not part.ignoreInLayout then
                local _, _, width, height = ScreenRect(part)
                parts[#parts + 1] = ("%s %s by %s"):format(NameOf(part):gsub("^MinimapCluster%.", ""), Num(width), Num(height))
            end
        end
    end
    Add(_G.MinimapCluster:GetChildren())
    Add(_G.MinimapCluster:GetRegions())
    return #parts > 0 and _G.table.concat(parts, ", ") or "nothing"
end

local function CurrentCorner()
    local left, bottom, width, height = ScreenRect(_G.MinimapCluster)
    if not left then return nil end
    return CornerOf(left, bottom, width, height, _G.UIParent:GetRect())
end

local function ProtectedText(frame)
    local isProtected, explicit = frame:IsProtected()
    return ("%s, %s"):format(tostring(isProtected), tostring(explicit))
end

--- What is left of the box beside the map: left, right, top, bottom, in UIParent's units.
local function LeftOver()
    local boxLeft, boxBottom, boxWidth, boxHeight = ScreenRect(_G.MinimapCluster)
    local left, bottom, width, height = ScreenRect(_G.Minimap)
    if not (boxLeft and left) then return nil end
    return left - boxLeft, boxLeft + boxWidth - left - width, boxBottom + boxHeight - bottom - height, bottom - boxBottom
end

function sub.read()
    local box, map = _G.MinimapCluster, _G.Minimap
    local manager = _G.EditModeManagerFrame
    local _, _, width, height = ScreenRect(map)
    local restLeft, restRight, restTop, restBottom = LeftOver()
    local position = _G.RealUIMinimap and _G.RealUIMinimap.GetPositionDB and _G.RealUIMinimap:GetPositionDB()
    Print("read: following %s, Size %s, strip %s, Edit Mode seen %s / shown %s, combat %s", YesNo(following),
        SizePercent(), YesNo(stripWanted), YesNo(editModeActive), YesNo(manager and manager:IsShown()),
        YesNo(_G.InCombatLockdown()))
    Print("  box: %s | rect %s", PointText(box), RectText(box))
    Print("  handle: rect %s", box.Selection and RectText(box.Selection) or "none")
    Print("  map: %s | %s by %s on screen, effective scale %s", PointText(map), Num(width), Num(height),
        Readable(map:GetEffectiveScale()) and ("%.3f"):format(map:GetEffectiveScale()) or "?")
    Print("  left of the box beside the map: %s left, %s right, %s top, %s bottom", Num(restLeft), Num(restRight),
        Num(restTop), Num(restBottom))
    Print("  the box is made of: %s", BoxParts())
    Print("  corner by the box's centre: %s (RealUI's lines and buttons still use %s)", tostring(CurrentCorner()),
        tostring(position and position.anchorto))
    Print("  protected: map %s, box %s", ProtectedText(map), ProtectedText(box))
    Print("  sized %d times, last for \"%s\"; taken back from RealUI %d times", sizedCount, tostring(sizedReason), takenBack)
end

function sub.corners(what)
    if what == "clear" then
        _G.wipe(cornerLines)
        Print("corners: list emptied")
        return
    elseif what == "list" then
        Print("corners, %d lines:", #cornerLines)
        for _, line in _G.ipairs(cornerLines) do
            Print("  %s", line)
        end
        return
    end
    local corner = CurrentCorner()
    local left, bottom, width, height = ScreenRect(_G.Minimap)
    local restLeft, restRight, restTop, restBottom = LeftOver()
    if not (corner and left and restLeft) then
        Print("corners: no readable rect")
        return
    end
    local screenLeft, screenBottom, screenWidth, screenHeight = _G.UIParent:GetRect()
    local fromSide = corner:find("LEFT") and left - screenLeft or screenLeft + screenWidth - left - width
    local fromEdge = corner:find("TOP") and screenBottom + screenHeight - bottom - height or bottom - screenBottom
    local line = ("%s %s: map %s, %s from the side, %s from the %s; box left over %s/%s/%s/%s"):format(SizePercent(),
        corner, Num(width), Num(fromSide), Num(fromEdge), corner:find("TOP") and "top" or "bottom",
        Num(restLeft), Num(restRight), Num(restTop), Num(restBottom))
    cornerLines[#cornerLines + 1] = line
    Print("%s (left/right/top/bottom)", line)
end

-- The scan --------------------------------------------------------------------

local function ScanTable(label, tbl)
    if type(tbl) ~= "table" then
        Print("  %s: not there", label)
        return 0
    end
    local keys, names = 0, {}
    for key in next, tbl do
        if type(key) == "string" then
            keys = keys + 1
            local isSecure, owner = _G.issecurevariable(tbl, key)
            if not isSecure then
                names[#names + 1] = ("%s (%s)"):format(key, tostring(owner))
            end
        end
    end
    _G.table.sort(names)
    local count = #names
    local more = count > MAX_NAMES and (" and %d more"):format(count - MAX_NAMES) or ""
    Print("  %s: %d of %d keys addon-owned%s%s", label, count, keys, count > 0 and ": " or "",
        _G.table.concat(names, ", ", 1, _G.math.min(count, MAX_NAMES)) .. more)
    return count
end

-- Asked by name: Blizzard sets this key back to nil, and "next" does not see a nil key.
local function AnchorFlagText()
    local manager = _G.EditModeManagerFrame
    local isSecure, owner = _G.issecurevariable(manager, ANCHOR_FLAG)
    return ("%s is %s, %s"):format(ANCHOR_FLAG, tostring(_G.rawget(manager, ANCHOR_FLAG)),
        isSecure and "secure" or "addon-owned by " .. tostring(owner))
end

function sub.scan()
    local box, manager = _G.MinimapCluster, _G.EditModeManagerFrame
    if not manager then
        Print("scan: there is no EditModeManagerFrame")
        return
    end
    local spot = box.systemInfo
    Print("scan, following %s:", YesNo(following))
    local count = ScanTable("MinimapCluster", box) + ScanTable("its Selection", box.Selection)
        + ScanTable("its entry", spot) + ScanTable("the entry's anchor", spot and spot.anchorInfo)
        + ScanTable("EditModeManagerFrame", manager)
    Print("  %s", AnchorFlagText())
    Print("  total: %d addon-owned", count)
end

function sub.control()
    if RefusedInCombat() then return end
    local box, manager = _G.MinimapCluster, _G.EditModeManagerFrame
    if not manager then
        Print("control: there is no EditModeManagerFrame")
        return
    end
    -- Shown, the manager's OnUpdate clears the key on the next frame.
    if manager:IsShown() or editModeActive then
        Print("control: close Edit Mode first, it clears the key the control has to turn")
        return
    end
    -- First run, 2026-12-21: written over a key that was true since login, it stayed secure.
    if _G.rawget(manager, ANCHOR_FLAG) ~= nil then
        Print("control: %s is already set, so writing it may not show. Open Edit Mode, close it, and type this again", ANCHOR_FLAG)
        return
    end
    if box:GetNumPoints() ~= 1 then
        Print("control: the box has %d points, one was expected. Nothing done", box:GetNumPoints())
        return
    end
    Print("control, before: %s; the box's SetPoint is Edit Mode's: %s", AnchorFlagText(),
        YesNo(box.SetPoint == box.SetPointOverride))
    box:SetPoint(box:GetPoint(1)) -- the one deliberate break of the rule: the box stays where it is
    Print("control, after: %s", AnchorFlagText())
    -- Says only that the scan can see an addon's key on this table, whatever the call above did.
    manager[PLANTED_KEY] = true
    local plantedSecure, plantedOwner = _G.issecurevariable(manager, PLANTED_KEY)
    Print("  a key planted on the manager: %s", plantedSecure and "secure" or "addon-owned by " .. tostring(plantedOwner))
    Print("  |cffff4040Edit Mode is tainted now.|r Do not open it. Run |cffffff00/realdev minimapfollow scan|r, then |cffffff00/reload|r")
end

-- User placed -----------------------------------------------------------------

function sub.userplaced(state)
    local map = _G.Minimap
    if following and not RefusedInCombat() then
        local wanted = state ~= "off"
        map:SetUserPlaced(false)
        local ok, err = true, nil
        if wanted then ok, err = _G.pcall(map.SetUserPlaced, map, true) end
        Print("userplaced: SetUserPlaced(%s) %s, now %s", tostring(wanted),
            ok and "taken" or "refused: " .. tostring(err), tostring(map:IsUserPlaced()))
        Print("  map: %s, %s square, movable %s", PointText(map), Num(map:GetWidth()), tostring(map:IsMovable()))
    elseif not following then
        Print("userplaced: not on, so only the login is printed. The map is user placed: %s", tostring(map:IsUserPlaced()))
    end
    Print("  the last login or reload, in order:")
    for _, line in _G.ipairs(loginTrace) do
        Print("  %s", line)
    end
end

-- The map and the box at each step of loading, read before RealUI places the map. The client
-- restores a user placed frame somewhere in here.
local function Trace(label)
    local box, map = _G.MinimapCluster, _G.Minimap
    if not (box and map) then return end
    loginTrace[#loginTrace + 1] = ("%s: map %s, %s wide, user placed %s; box %s by %s, tracking frame %s"):format(label,
        PointText(map), Num(map:GetWidth()), tostring(map:IsUserPlaced()), Num(box:GetWidth()), Num(box:GetHeight()),
        box.Tracking and box.Tracking:IsShown() and "shown" or "hidden")
end

Trace("files loaded")
local tracer = _G.CreateFrame("Frame")
for _, event in _G.ipairs({ "VARIABLES_LOADED", "PLAYER_LOGIN", "EDIT_MODE_LAYOUTS_UPDATED", "PLAYER_ENTERING_WORLD" }) do
    tracer:RegisterEvent(event)
end
tracer:SetScript("OnEvent", function(self, event)
    self:UnregisterEvent(event) -- the first of each only
    Trace(event)
    if event == "PLAYER_ENTERING_WORLD" then
        _G.C_Timer.After(0, function() Trace("one frame later") end)
    end
end)

-- No rect ---------------------------------------------------------------------

local norectTicker

local function NoRectText(frame)
    return ("shown %s, visible %s, points %d, rect %s"):format(YesNo(frame:IsShown()), YesNo(frame:IsVisible()),
        frame:GetNumPoints(), RectText(frame))
end

function sub.norect()
    local box = _G.MinimapCluster
    Print("norect: box %s", NoRectText(box))
    Print("  map: %s", NoRectText(_G.Minimap))

    -- The same questions on frames of the spike's own: nothing of Blizzard's is hidden.
    local hidden = _G.CreateFrame("Frame", nil, _G.UIParent)
    hidden:SetSize(100, 100)
    hidden:SetPoint("CENTER")
    hidden:Hide()
    local onHidden = _G.CreateFrame("Frame", nil, _G.UIParent)
    onHidden:SetSize(50, 50)
    onHidden:SetPoint("CENTER", hidden, "CENTER")
    local unplaced = _G.CreateFrame("Frame", nil, _G.UIParent)
    unplaced:SetSize(100, 100)
    local onUnplaced = _G.CreateFrame("Frame", nil, _G.UIParent)
    onUnplaced:SetSize(50, 50)
    onUnplaced:SetPoint("CENTER", unplaced, "CENTER")
    Print("  a hidden frame: %s", NoRectText(hidden))
    Print("  a frame hung on it: %s", NoRectText(onHidden))
    Print("  a frame with no point: %s", NoRectText(unplaced))
    Print("  a frame hung on that: %s", NoRectText(onUnplaced))
    onHidden:Hide()
    unplaced:Hide()
    onUnplaced:Hide()

    if norectTicker then
        norectTicker:Cancel()
        norectTicker = nil
        Print("  no longer waiting for the box to be hidden")
        return
    end
    local wasShown = box:IsShown()
    norectTicker = _G.C_Timer.NewTicker(0.5, function()
        local shown = box:IsShown()
        if shown ~= wasShown then
            wasShown = shown
            Print("norect: the box was just %s: %s", shown and "shown" or "hidden", NoRectText(box))
            Print("  map: %s", NoRectText(_G.Minimap))
        end
    end)
    Print("  a line follows if the box is hidden or shown from now on; run it again to stop")
end

local ORDER = { "on", "off", "strip", "redraw", "read", "corners", "scan", "userplaced", "norect", "control" }

function ns.commands:minimapfollow(name, argument)
    local handler = name and sub[name]
    if not handler then
        Print("usage: /realdev minimapfollow <%s>", _G.table.concat(ORDER, " | "))
        Print("  strip [on | off], redraw [zoom | next | mask], corners [list | clear], userplaced [off]")
        return
    end
    if not (_G.MinimapCluster and _G.MinimapCluster.MinimapContainer and _G.Minimap) then
        Print("this client has no MinimapCluster with a container")
        return
    end
    handler(argument ~= "" and argument or nil)
end
