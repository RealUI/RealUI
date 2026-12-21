local ADDON_NAME, ns = ... -- luacheck: ignore

-- /realdev minimapfollow <sub> [arg]
--
-- realui-minimap-editmode (B280): the reading tool of the checkpoints. It was the spike
-- behind CHECKPOINT S; since MinimapAdv places the map in Edit Mode's box itself, only the
-- commands that read are left. Nothing here moves, sizes or changes a frame of Blizzard's or
-- RealUI's, and nothing is saved.
--
--   read               where box and map stand, what the box is made of, protection
--   corners [list|clear]
--                      one line for the corner the box is in now; "list" prints them all
--   scan               issecurevariable over the box, its Selection, the spot Edit Mode
--                      keeps for it and EditModeManagerFrame
--   userplaced         whether the client has the map as user placed, and where the map
--                      stood during the last login or reload
--   norect             what GetRect gives for the box, and for hidden or unplaced frames
--                      of the tool's own

local MAX_NAMES = 12      -- addon-owned keys printed per table

local ANCHOR_FLAG = "editModeSystemAnchorDirty"

local editModeSeen = false -- between EditMode.Enter and EditMode.Exit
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

local function SizePercent()
    local scale = _G.MinimapCluster.MinimapContainer:GetScale()
    return Readable(scale) and ("%.0f%%"):format(scale * 100) or "?"
end

local sub = {}

-- Whether Edit Mode's open and close reach an addon on this client: MinimapAdv listens to the
-- same two. A flag and nothing else, they run inside Blizzard's Edit Mode.
_G.EventRegistry:RegisterCallback("EditMode.Enter", function() editModeSeen = true end, sub)
_G.EventRegistry:RegisterCallback("EditMode.Exit", function() editModeSeen = false end, sub)

-- Subcommands -----------------------------------------------------------------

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
    local minimapAdv = _G.RealUIMinimap
    local position = minimapAdv and minimapAdv:GetPositionDB()
    Print("read: placed by Edit Mode %s, Size %s, Edit Mode seen %s / shown %s, combat %s",
        YesNo(minimapAdv and minimapAdv:IsEditModePlaced()), SizePercent(), YesNo(editModeSeen),
        YesNo(manager and manager:IsShown()), YesNo(_G.InCombatLockdown()))
    Print("  box: %s | rect %s", PointText(box), RectText(box))
    Print("  handle: rect %s", box.Selection and RectText(box.Selection) or "none")
    Print("  map: %s | %s by %s on screen, effective scale %s", PointText(map), Num(width), Num(height),
        Readable(map:GetEffectiveScale()) and ("%.3f"):format(map:GetEffectiveScale()) or "?")
    Print("  left of the box beside the map: %s left, %s right, %s top, %s bottom", Num(restLeft), Num(restRight),
        Num(restTop), Num(restBottom))
    Print("  the box is made of: %s", BoxParts())
    Print("  corner by the box's centre: %s (RealUI's own record says %s)", tostring(CurrentCorner()),
        tostring(position and position.anchorto))
    Print("  protected: map %s, box %s", ProtectedText(map), ProtectedText(box))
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
    Print("scan:")
    local count = ScanTable("MinimapCluster", box) + ScanTable("its Selection", box.Selection)
        + ScanTable("its entry", spot) + ScanTable("the entry's anchor", spot and spot.anchorInfo)
        + ScanTable("EditModeManagerFrame", manager)
    Print("  %s", AnchorFlagText())
    Print("  total: %d addon-owned", count)
end

-- User placed -----------------------------------------------------------------

function sub.userplaced()
    Print("userplaced: %s", tostring(_G.Minimap:IsUserPlaced()))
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

    -- The same questions on frames of the tool's own: nothing of Blizzard's is hidden.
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

local ORDER = { "read", "corners", "scan", "userplaced", "norect" }

function ns.commands:minimapfollow(name, argument)
    local handler = name and sub[name]
    if not handler then
        Print("usage: /realdev minimapfollow <%s>", _G.table.concat(ORDER, " | "))
        Print("  corners [list | clear]")
        return
    end
    if not (_G.MinimapCluster and _G.MinimapCluster.MinimapContainer and _G.Minimap) then
        Print("this client has no MinimapCluster with a container")
        return
    end
    handler(argument ~= "" and argument or nil)
end
