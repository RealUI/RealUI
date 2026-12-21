local _, private = ...

-- Lua Globals --
-- luacheck: globals next ipairs unpack tinsert

-- Libs --
local Aurora = _G.Aurora
local Color = Aurora.Color
local Skin = Aurora.Skin

-- RealUI --
local RealUI = private.RealUI
local db
local dbPos  -- position scope: char or global depending on positionScope setting

-- Libs --
local HBD = _G.LibStub("HereBeDragons-2.0", true)
local HBDP = _G.LibStub("HereBeDragons-Pins-2.0", true)

local MODNAME = "MinimapAdv"
local MinimapAdv = RealUI:NewModule(MODNAME, "AceEvent-3.0", "AceBucket-3.0")
local MenuFrame = RealUI:GetModule("MenuFrame")

_G.RealUIMinimap = MinimapAdv
_G.BINDING_HEADER_REALUIMINIMAP = "RealUI Minimap"
_G.BINDING_NAME_REALUIMINIMAPTOGGLE = "Toggle Minimap"
_G.BINDING_NAME_REALUIMINIMAPFARM = "Toggle Farm Mode"

local infoTexts = {}

local Textures = {
    SquareMask = [[Interface\AddOns\RealUI\Media\Minimap\SquareMinimapMask]],
    Minimize = [[Interface\Addons\RealUI\Media\Minimap\Minimize]],
    Maximize = [[Interface\Addons\RealUI\Media\Minimap\Maximize]],
    Config = [[Interface\Addons\RealUI\Media\Minimap\Config]],
    Tracking = [[Interface\Addons\RealUI\Media\Minimap\Tracking]],
    Expand = [[Interface\Addons\RealUI\Media\Minimap\Expand]],
    Collapse = [[Interface\Addons\RealUI\Media\Minimap\Collapse]],
    ZoneIndicator = [[Interface\Addons\RealUI\Media\Minimap\ZoneIndicator]],
    TooltipIcon = [[Interface\Addons\RealUI\Media\Minimap\TooltipIcon]],
}

local MMFrames = MinimapAdv.Frames
local isInFarmMode = false
local UpdateProcessing = false

local function RefreshPositionDB()
    if MinimapAdv.db.global.positionScope == "global" then
        dbPos = MinimapAdv.db.global.position
    else
        dbPos = MinimapAdv.db.char.position
    end
end

function MinimapAdv:GetPositionDB()
    return dbPos
end

function MinimapAdv:SetPositionScope(scope)
    local prev = dbPos
    MinimapAdv.db.global.positionScope = scope
    RefreshPositionDB()
    if prev and dbPos ~= prev then
        dbPos.size    = prev.size
        dbPos.scale   = prev.scale
        dbPos.anchorto = prev.anchorto
        dbPos.x       = prev.x
        dbPos.y       = prev.y
    end
    self:UpdateMinimapPosition()
end

-- B280: Edit Mode places and sizes the minimap once the account's saved spot has been
-- moved into its Edit Mode layouts. A character with RealUI layouts of its own has its own
-- flags; nil is "no". The per-character option alone is not enough: with it on, a character
-- can still be on the account's layouts, and then the account's flags are its flags.
local usedLayoutType -- kept once it is known
local function EditModeFlags()
    local EditModeManager = RealUI.EditModeManager
    if EditModeManager:GetCurrentLayoutType() == 2 then
        usedLayoutType = usedLayoutType or EditModeManager:GetUsedLayoutType()
        if usedLayoutType ~= 1 then
            return MinimapAdv.db.char
        end
    end
    return MinimapAdv.db.global
end

-- The one reader of that state: everything else asks this.
function MinimapAdv:IsEditModePlaced()
    return self:IsEnabled() and EditModeFlags().editModePlaced == true
end

-------------------------
-- EDIT MODE PLACEMENT --
-------------------------
-- B280: the arithmetic behind the minimap in Edit Mode's box. Pure functions: no frame is
-- read here and the client is an argument. Lengths are in UIParent's units. Checked by
-- /realdev minimapplacement.
local Placement = {}
MinimapAdv.Placement = Placement

-- What the records hold on a new account (OnInitialize's defaults).
Placement.DEFAULT_RECORD = { anchorto = "TOPLEFT", x = 7, y = -7, size = 134, scale = 1 }

local MIN_PERCENT, MAX_PERCENT, PERCENT_STEP = 50, 200, 10 -- Edit Mode's Size setting
local SIZE_TIE = 1 -- two Size steps this close to equally near: the larger

--- The quarter of the screen a rect's centre is in, as an anchor name. A centre on a
--- middle line counts as top, or as left. Nil without a rect.
function Placement.CornerOf(left, bottom, width, height, screenLeft, screenBottom, screenWidth, screenHeight)
    if not left then return nil end
    local isTop = bottom + height / 2 >= screenBottom + screenHeight / 2
    local isLeft = left + width / 2 <= screenLeft + screenWidth / 2
    return (isTop and "TOP" or "BOTTOM") .. (isLeft and "LEFT" or "RIGHT")
end

--- Width and height of Edit Mode's Minimap box at a Size of 0.5 to 2. Measured fits, with
--- the pieces of HideClusterPieces out of the box and Header Underneath off.
function Placement.BoxSize(size, isForever)
    if isForever then
        return _G.math.max(253 * size + 20, 126.5 * size + 113), 253 * size + 27
    end
    return 215 * size + 20, 226 * size + 10
end

--- The side of the square map that fills the box at a Size.
function Placement.MapSide(size, isForever)
    return _G.math.min(Placement.BoxSize(size, isForever))
end

--- The Size step, in percent, whose map is nearest to a side.
function Placement.NearestSize(side, isForever)
    local nearest, nearestDistance
    for percent = MIN_PERCENT, MAX_PERCENT, PERCENT_STEP do
        local distance = _G.math.abs(Placement.MapSide(percent / 100, isForever) - side)
        if not nearest or distance <= nearestDistance + SIZE_TIE then
            nearest, nearestDistance = percent, distance
        end
    end
    return nearest
end

--- RealUI's own position record as a Minimap entry for an Edit Mode layout. The corner of
--- the map that faces its screen corner stays where it is.
-- @param record table  anchorto, x, y, size, scale (MinimapAdv:GetPositionDB)
-- @param containerScale number  the scale Edit Mode's Size gives the map today
-- @return string, number, number, number  point (and relative point), its two offsets, and
--   the value Edit Mode stores for Size
function Placement.CarryOver(record, containerScale, isForever)
    local isTop, isLeft = record.anchorto:find("TOP"), record.anchorto:find("LEFT")
    local scale = record.scale * containerScale
    local fromSide = _G.math.max(0, (isLeft and record.x or -record.x) * scale)
    local fromEdge = _G.math.max(0, (isTop and -record.y or record.y) * scale)

    -- The box is wider or higher than the map in its middle: it stands that much nearer.
    local percent = Placement.NearestSize(record.size * scale, isForever)
    local width, height = Placement.BoxSize(percent / 100, isForever)
    local side = _G.math.min(width, height)
    fromSide = _G.math.max(0, fromSide - (width - side) / 2)
    fromEdge = _G.math.max(0, fromEdge - (height - side) / 2)

    return record.anchorto, isLeft and fromSide or -fromSide, isTop and -fromEdge or fromEdge,
        (percent - MIN_PERCENT) / PERCENT_STEP
end

-- The box is MinimapCluster. It is only ever read: Edit Mode moves it and lays it out.
local MIN_BOX_SIDE = 20 -- a smaller box has not been laid out
local currentCorner = "TOPLEFT" -- the quarter of the screen the box is in

-- Coordinates can be nil or secret (12.x): nothing is computed with one before this says yes.
local function Readable(value)
    return type(value) == "number" and not (_G.issecretvalue and _G.issecretvalue(value))
end

-- Whether the map can hang on the box. Without a point the box has no place on screen.
local function IsBoxUsable()
    local box = _G.MinimapCluster
    local points, width, height = box:GetNumPoints(), box:GetSize()
    return Readable(points) and Readable(width) and Readable(height)
        and points >= 1 and _G.math.min(width, height) >= MIN_BOX_SIDE
end

-- The corner the box is in now, or nil when its rect can't be read.
local function ReadBoxCorner()
    local left, bottom, width, height = _G.MinimapCluster:GetRect()
    local screenLeft, screenBottom, screenWidth, screenHeight = _G.UIParent:GetRect()
    local boxScale, uiScale = _G.MinimapCluster:GetEffectiveScale(), _G.UIParent:GetEffectiveScale()
    if not (Readable(left) and Readable(bottom) and Readable(width) and Readable(height)
            and Readable(screenLeft) and Readable(screenBottom) and Readable(screenWidth) and Readable(screenHeight)
            and Readable(boxScale) and Readable(uiScale) and uiScale > 0) then
        return nil
    end
    local ratio = boxScale / uiScale
    return Placement.CornerOf(left * ratio, bottom * ratio, width * ratio, height * ratio,
        screenLeft, screenBottom, screenWidth, screenHeight)
end

----------
-- Zoom Out
local function ZoomMinimapOut()
    _G.Minimap:SetZoom(0)
end

-- RealUI.FadeAlpha, not UIFrameFadeIn/Out: the landing page button is
-- Blizzard's, and UIFrameFade wrote `fadeInfo` onto it, called its Show()
-- (unhiding a button Blizzard had hidden) and queued it in Blizzard's shared
-- FADEFRAMES list.
local function fadeIn(frame)
    --print("fadeIn")
    if _G.InCombatLockdown() then return end
    RealUI.FadeAlpha(frame, 0.1, 1)
end
local function fadeOut(frame)
    --print("fadeOut")
    RealUI.FadeAlpha(frame, 0.5, 0)
end

-- Hover / pulse state for Blizzard's Minimap and landing page button. Module
-- locals, never fields on those frames (tracker taint doctrine R1).
local minimapMouseover = false
local landingMouseover, landingShouldShow = false, false

---------------------------
-- MINIMAP FRAME UPDATES --
---------------------------
-- B405: the Minimap is implicitly protected, most likely because the world
-- marker strip hangs its secure buttons on it (WorldMarker.lua). Sizing,
-- scaling, anchoring, showing, hiding and EnableMouse are refused in combat.
-- A click on the farm or toggle button is refused before it changes anything;
-- the functions that place the map wait for combat to end and then read the
-- state of that moment. RealUI.TryInCombat queues each function once.
local function RefuseClickInCombat()
    if not _G.InCombatLockdown() then return false end
    _G.print("|cff0099ffRealUI|r: " .. (_G.ERR_NOT_IN_COMBAT or "You can't do that while in combat"))
    return true
end

-- Clickthrough
function MinimapAdv:UpdateClickthrough()
    if _G.InCombatLockdown() then
        return RealUI.TryInCombat(self.UpdateClickthrough, false, self)
    end

    if isInFarmMode and db.expand.extras.clickthrough then
        _G.Minimap:EnableMouse(false)
    else
        _G.Minimap:EnableMouse(true)
    end
end

-- Farm Mode - Hide POI option
function MinimapAdv:UpdateFarmModePOI()
    self:POIUpdate("UpdateFarmModePOI", isInFarmMode)
end

function MinimapAdv:UpdateFarmModeShowTracking()
    MinimapAdv:FadeButtons()
    MinimapAdv:UpdateButtonsPosition()
end

-- Get size and position data
local function GetPositionData()
    -- Get Normal or Expanded data
    local mapPoints
    local pos = dbPos or { anchorto = "TOPLEFT", x = 7, y = -7, size = 134, scale = 1 }

    -- B280: with the map in Edit Mode's box, the box says which corner everything turns
    -- to, in Farm Mode too. Its spot and size are not in here: see PlaceInBox.
    local corner = pos.anchorto
    if MinimapAdv:IsEditModePlaced() and IsBoxUsable() then
        corner = currentCorner
        pos = { anchorto = corner, x = 0, y = 0, scale = 1 }
    end

    if isInFarmMode then
        local expandPos = db.expand and db.expand.position or pos
        local expandApp = db.expand and db.expand.appearance or { scale = 1.4, opacity = 0.5 }
        mapPoints = {
            xofs = expandPos.x,
            yofs = expandPos.y,
            anchor = expandPos.anchorto,
            scale = expandApp.scale,
            opacity = expandApp.opacity,
            isTop = corner:find("TOP"),
            isLeft = corner:find("LEFT"),
        }
    else
        mapPoints = {
            xofs = pos.x,
            yofs = pos.y,
            anchor = pos.anchorto,
            scale = pos.scale,
            opacity = 1,
            isTop = corner:find("TOP"),
            isLeft = corner:find("LEFT"),
        }
    end

    return mapPoints
end

-- Set Info text/button positions
function MinimapAdv:UpdateInfoPosition()
    self:debug("UpdateInfoPosition")
    if not db.information then return end
    self.numText = 1
    if _G.Minimap:IsVisible() and not isInFarmMode then
        local mapPoints = GetPositionData()
        local isTop = mapPoints.isTop
        local isLeft = mapPoints.isLeft
        local numText = self.numText

        -- Set Offsets, Positions, Gaps
        local yofs, justify
        local rpoint, point, Cpoint
        if isTop then
            yofs = -db.information.gap
            point = "TOP"
            rpoint = "BOTTOM"
            Cpoint = "BOTTOM"
        else
            yofs = db.information.gap
            point = "BOTTOM"
            rpoint = "TOP"
            Cpoint = "TOP"
        end
        if isLeft then
            justify = "LEFT"
            point = point .. "LEFT"
            rpoint = rpoint .. "LEFT"
            Cpoint = Cpoint .. "LEFT"
        else
            justify = "RIGHT"
            point = point .. "RIGHT"
            rpoint = rpoint .. "RIGHT"
            Cpoint = Cpoint .. "RIGHT"
        end

        -- Zone Indicator
        if MMFrames.info.zoneIndicator.isHostile then
            MMFrames.info.zoneIndicator:Show()
        else
            MMFrames.info.zoneIndicator:Hide()
        end

        ---- Info List
        -- The info frames take their width from the minimap at CREATION time
        -- (NewInfoFrame), but the minimap is resized afterwards from
        -- dbPos.size and can be resized again from the options. Their
        -- fontstrings fill the frame, so a stale width is invisible while the
        -- map is anchored LEFT (text is left-justified against the anchored
        -- edge) and shows up as an offset the moment it is anchored RIGHT,
        -- where the justify edge is the far one. Re-assert the width here,
        -- which runs on every position/size change.
        local mapWidth = _G.Minimap:GetWidth()
        local prevFrame = _G.Minimap
        for i = 1, #infoTexts do
            local info = infoTexts[i]
            local infoText = MMFrames.info[info.type]
            if info.shown then
                infoText:SetWidth(mapWidth)
                infoText:ClearAllPoints()
                if info.type == "Coords" then
                    infoText:SetPoint(Cpoint, _G.Minimap, Cpoint, 0, 0)
                else
                    infoText:SetPoint(point, prevFrame, rpoint, 0, yofs)
                    prevFrame = infoText
                    numText = numText + 1
                end
                infoText.text:SetJustifyH(justify)
                infoText:Show()
            else
                infoText:Hide()
            end
        end
        MMFrames.info.lastFrame = prevFrame

        -- B218: the button box (shown on hover) hangs past the info list,
        -- not under the map itself: anchored to the map, it covered the
        -- location and queue lines with a button sitting on the zone name.
        -- With no info lines prevFrame is the Minimap, the old anchor.
        local buttonBox = _G.ButtonCollectFrame
        if buttonBox then
            buttonBox:ClearAllPoints()
            if isTop then
                buttonBox:SetPoint("TOPLEFT", prevFrame, "BOTTOMLEFT", -1, -5)
                buttonBox:SetPoint("TOPRIGHT", prevFrame, "BOTTOMRIGHT", 1, -5)
            else
                buttonBox:SetPoint("BOTTOMLEFT", prevFrame, "TOPLEFT", -1, 5)
                buttonBox:SetPoint("BOTTOMRIGHT", prevFrame, "TOPRIGHT", 1, 5)
            end
        end
    else
        MMFrames.info.Location:Hide()
        MMFrames.info.Coords:Hide()
        MMFrames.info.DungeonDifficulty:Hide()
        MMFrames.info.LootSpec:Hide()
        MMFrames.info.LFG:Hide()
        MMFrames.info.Queue:Hide()
        MMFrames.info.RFQueue:Hide()
        MMFrames.info.SQueue:Hide()
        MMFrames.info.zoneIndicator:Hide()
    end
end

function MinimapAdv:AdjustCRFManager(CRFM, mapPoints)
    self:debug("AdjustCRFManager", (_G.InCombatLockdown() or mapPoints.anchor ~= "TOPLEFT"))
    if (_G.InCombatLockdown() or mapPoints.anchor ~= "TOPLEFT") then
        return
    end
    local screenH = _G.UIParent:GetHeight()
    local bottom = MMFrames.info.lastFrame:GetBottom()
    local show = _G.UnitIsGroupLeader("player") or _G.UnitIsGroupAssistant("player") or not db.information.hideRaidFilters
    self:debug("yOfs", bottom, mapPoints.scale, db.information.gap)
    local yofs = ((bottom and bottom * mapPoints.scale or screenH * 0.85) - screenH) - db.information.gap
    if CRFM.collapsed then
        CRFM:SetPoint("TOPLEFT", _G.UIParent, "TOPLEFT", show and -182 or -200, yofs)
    else
        CRFM:SetPoint("TOPLEFT", _G.UIParent, "TOPLEFT", show and -7 or -200, yofs)
    end
end


-- Set Button positions
function MinimapAdv:UpdateButtonsPosition()
    self:debug("UpdateButtonsPosition")

    -- Safety check: ensure frames are initialized
    if not MMFrames or not MMFrames.config then
        return
    end

    local mapPoints = GetPositionData()

    local anchor = mapPoints.anchor
    local scale = mapPoints.scale
    local isTop = mapPoints.isTop
    local isLeft = mapPoints.isLeft
    local frameOrder = {
        "toggle",
    }

    -- Set visibility for Normal or Farm Mode
    local bfWidth = 21

    -- Config
    if _G.Minimap:IsVisible() then
        MMFrames.config:Show()
        _G.tinsert(frameOrder, "config")
        bfWidth = bfWidth + 15
    else
        MMFrames.config:Hide()
        MMFrames.config.mouseover = false
    end

    -- Tracking
    if _G.Minimap:IsVisible() and ((not isInFarmMode) or (isInFarmMode and db.expand.extras.showtracking)) then
        MMFrames.tracking:Show()
        _G.tinsert(frameOrder, "tracking")
        bfWidth = bfWidth + 15
    else
        MMFrames.tracking:Hide()
        MMFrames.tracking.mouseover = false
    end

    -- Farm mode
    if _G.Minimap:IsVisible() and not _G.IsInInstance() then
        MMFrames.farm:Show()
        _G.tinsert(frameOrder, "farm")
        bfWidth = bfWidth + 15
    else
        MMFrames.farm:Hide()
        MMFrames.farm.mouseover = false
    end

    -- Set button positions
    MMFrames.buttonframe:ClearAllPoints()
    MMFrames.buttonframe:SetPoint(anchor, "Minimap", isLeft and 1 or -1, isTop and -1 or 1)
    MMFrames.buttonframe:SetScale(1)
    MMFrames.buttonframe:Show()

    if isLeft then
        local prevFrame = MMFrames.buttonframe.edge
        prevFrame:ClearAllPoints()
        prevFrame:SetPoint("LEFT", MMFrames.buttonframe, 1, 0)
        for i = 1, #frameOrder do
            --print("Left", frameOrder[i])
            local frame = MMFrames[frameOrder[i]]
            frame:ClearAllPoints()
            frame:SetPoint("TOPLEFT", prevFrame, "TOPRIGHT", 0, 0)
            prevFrame = frame
        end
        MMFrames.buttonframe.tooltip:ClearAllPoints()
        MMFrames.buttonframe.tooltip:SetPoint("TOPLEFT", prevFrame, "TOPRIGHT", 9, -3)
    else
        local prevFrame = MMFrames.buttonframe.edge
        prevFrame:ClearAllPoints()
        prevFrame:SetPoint("RIGHT", MMFrames.buttonframe, -1, 0)
        for i = 1, #frameOrder do
            --print("Right", frameOrder[i])
            local frame = MMFrames[frameOrder[i]]
            frame:ClearAllPoints()
            frame:SetPoint("TOPRIGHT", prevFrame, "TOPLEFT", 0, 0)
            prevFrame = frame
        end
        MMFrames.buttonframe.tooltip:ClearAllPoints()
        MMFrames.buttonframe.tooltip:SetPoint("TOPRIGHT", prevFrame, "TOPLEFT", 0, -3)
    end

    if MMFrames.buttonframe.tooltip:IsShown() then
        MMFrames.buttonframe:SetWidth(_G.Minimap:GetWidth() * scale + 2)
    else
        MMFrames.buttonframe:SetWidth(bfWidth)
    end

    self:FadeButtons()
end

local garrisonTypeSL = _G.Enum.GarrisonType["Type_9_0_Garrison"]
local function UpdateGarrisonButton(isTop, isLeft)
    -- Blizzard_ExpansionLandingPage is standard-only; no button on WoW Forever.
    local button = _G.ExpansionLandingPageMinimapButton
    if not button then return end

    local garrisonType = _G.C_Garrison.GetLandingPageGarrisonType()

    local x, y = 2, 2
    if garrisonType == garrisonTypeSL then
        x, y = 15, 15
    end

    local point
    if isTop then
        point = "TOP"
    else
        y = -y
        point = "BOTTOM"
    end
    if isLeft then
        point = point .. "RIGHT"
    else
        x = -x
        point = point .. "LEFT"
    end

    button:ClearAllPoints()
    button:SetPoint(point, x, y)
end

-- Keep the LFG eye docked to the Minimap's inner corner (the corner facing
-- screen center). Blizzard's MicroMenu re-anchors QueueStatusButton to the
-- EditMode-managed micro menu via QueueStatusButton:UpdatePosition, which is
-- what detaches it from the map — a hook in SetUpMinimapFrame re-asserts this
-- whenever that happens.
--
-- B217: optional. The eye is a Blizzard Edit Mode system, and docking it
-- overrides any Edit Mode move, so a tester on Forever "could not move it, not
-- even with Bartender". Forever's own default already anchors it to the
-- minimap edge, so there it defaults to Blizzard ("editmode"); retail keeps
-- the B29 dock, since its default sits on the micro menu. Read at setup:
-- switching needs a reload.
--
-- 12.1.7 made retail's eye an Edit Mode system too (GroupFinder), parented to
-- UIParent and anchored to the micro menu, and dropped UpdatePosition, so
-- the dock was no longer re-asserted. RealUI's Edit Mode layout places it at
-- the minimap instead (EditModeTemplates, system 27), so retail never docks.
function MinimapAdv:IsQueueEyeInLayout()
    return not RealUI.isForever and _G.QueueStatusButton and _G.QueueStatusButton.system ~= nil
end
function MinimapAdv:DocksQueueEye()
    if self:IsQueueEyeInLayout() then return false end
    local mode = db.information.queueEye
    if mode == nil then
        mode = RealUI.isForever and "editmode" or "minimap"
    end
    return mode == "minimap"
end
-- WoW Forever's day/night badge (MinimapCluster.DielFrame, see
-- SetUpMinimapFrame). It sat in the anchor corner, under RealUI's own
-- buttons (toggle, config, tracking, farm), which start there and grow along
-- the same edge. It now takes the far corner of that edge. The expansion
-- button uses that corner on retail, but retail has no day/night badge.
function MinimapAdv:UpdateDielPosition()
    local dielFrame = _G.MinimapCluster.DielFrame
    if not dielFrame then return end

    local mapPoints = GetPositionData()
    local point = (mapPoints.isTop and "TOP" or "BOTTOM") .. (mapPoints.isLeft and "RIGHT" or "LEFT")
    dielFrame:SetParent(_G.Minimap)
    dielFrame:SetScale(0.45)
    dielFrame:ClearAllPoints()
    dielFrame:SetPoint(point, _G.Minimap, point, mapPoints.isLeft and -2 or 2, mapPoints.isTop and -2 or 2)
    -- B304: hidden while the Infobar clock shows day or night as its icon
    -- (Forever only: the badge does not exist elsewhere). Blizzard never shows
    -- or hides it, so this holds.
    dielFrame:SetShown(not self:ClockShowsDiel())
end
function MinimapAdv:ClockShowsDiel()
    return RealUI.isForever and db.information.hideDiel ~= false and RealUI:GetModuleEnabled("Infobar")
end

local updatingQueueStatus = false
function MinimapAdv:UpdateQueueStatusPosition()
    local queueStatusButton = _G.QueueStatusButton
    if not queueStatusButton or updatingQueueStatus or not self:DocksQueueEye() then return end
    updatingQueueStatus = true

    local mapPoints = GetPositionData()
    local point = (mapPoints.isTop and "BOTTOM" or "TOP") .. (mapPoints.isLeft and "RIGHT" or "LEFT")

    queueStatusButton:SetParent(_G.Minimap)
    queueStatusButton:ClearAllPoints()
    queueStatusButton:SetPoint(point, mapPoints.isLeft and 2 or -2, mapPoints.isTop and 2 or -2)
    queueStatusButton:SetScale(0.5)
    queueStatusButton:SetAlpha(0.7)

    updatingQueueStatus = false
end

-- B280: the map in Edit Mode's box. Everything here is called out of combat only.
local SCALE_TOLERANCE, LENGTH_TOLERANCE = 0.001, 0.05
local isPlacedInBox = false -- what UpdateMinimapPosition did last
local hasZoomedOut = false -- RealUI's zoom-out of the session (MINIMAP_UPDATE_ZOOM) has run

local function Differs(value, wanted, tolerance)
    return Readable(value) and _G.math.abs(value - wanted) > tolerance
end

-- The scale that gives the map the size on screen it would have on UIParent: Edit Mode's
-- Size is a scale on the map's parent, and what stands on the map must not grow with it.
local function ScaleInBox(wanted)
    local uiScale, parentScale = _G.UIParent:GetEffectiveScale(), _G.Minimap:GetParent():GetEffectiveScale()
    if not (Readable(uiScale) and Readable(parentScale) and parentScale > 0) then return nil end
    return wanted * uiScale / parentScale
end

-- The box's shorter side, in UIParent's units. Farm Mode's scale comes on top of it.
local function SideInBox()
    local box = _G.MinimapCluster
    local width, height = box:GetSize()
    local boxScale, uiScale = box:GetEffectiveScale(), _G.UIParent:GetEffectiveScale()
    if not (Readable(width) and Readable(height) and Readable(boxScale) and Readable(uiScale) and uiScale > 0) then
        return nil
    end
    return _G.math.min(width, height) * boxScale / uiScale
end

-- Where the map hangs: in the middle of the box, or on Farm Mode's own spot.
local function AnchorInBox(mapPoints)
    if isInFarmMode then
        return mapPoints.anchor, _G.UIParent, mapPoints.xofs, mapPoints.yofs
    end
    return "CENTER", _G.MinimapCluster, 0, 0
end

local function HangsAt(point, relativeTo, xofs, yofs)
    if _G.Minimap:GetNumPoints() ~= 1 then return false end
    local mapPoint, frame, relativePoint, x, y = _G.Minimap:GetPoint(1)
    return mapPoint == point and frame == relativeTo and relativePoint == point
        and not Differs(x, xofs, LENGTH_TOLERANCE) and not Differs(y, yofs, LENGTH_TOLERANCE)
end

-- SetSize leaves the map's picture at its old size until the player moves; a zoom step away
-- and back draws it again (as HereBeDragons-Pins does).
local function RedrawMap()
    local map = _G.Minimap
    local zoom, levels = map:GetZoom(), map:GetZoomLevels()
    if levels < 2 then return end
    -- Before the first step, which can bring MINIMAP_UPDATE_ZOOM and set the flag.
    local target = hasZoomedOut and zoom or 0
    map:SetZoom(zoom < levels - 1 and zoom + 1 or zoom - 1)
    map:SetZoom(target)
end

local function PlaceInBox()
    local map = _G.Minimap
    currentCorner = ReadBoxCorner() or currentCorner
    local mapPoints = GetPositionData()

    local scale, side = ScaleInBox(mapPoints.scale), SideInBox()
    if scale and Differs(map:GetScale(), scale, SCALE_TOLERANCE) then
        map:SetScale(scale)
    end
    if side and (Differs(map:GetWidth(), side, LENGTH_TOLERANCE)
            or Differs(map:GetHeight(), side, LENGTH_TOLERANCE)) then
        map:SetSize(side, side)
        RedrawMap()
    end
    map:SetAlpha(mapPoints.opacity)

    local point, relativeTo, xofs, yofs = AnchorInBox(mapPoints)
    if not HangsAt(point, relativeTo, xofs, yofs) then
        map:ClearAllPoints()
        map:SetPoint(point, relativeTo, point, xofs, yofs)
    end
    return mapPoints
end

-- Whether the box asks for something else than what is applied. Reads only.
local function NeedsPlacement()
    local isUsable = IsBoxUsable()
    if isUsable ~= isPlacedInBox then return true end
    if not isUsable then return false end

    local corner = ReadBoxCorner()
    if corner and corner ~= currentCorner then return true end

    local map, mapPoints = _G.Minimap, GetPositionData()
    local scale, side = ScaleInBox(mapPoints.scale), SideInBox()
    return scale and Differs(map:GetScale(), scale, SCALE_TOLERANCE)
        or side and (Differs(map:GetWidth(), side, LENGTH_TOLERANCE)
            or Differs(map:GetHeight(), side, LENGTH_TOLERANCE))
        or not HangsAt(AnchorInBox(mapPoints))
end

-- RealUI's own spot and size: an account that has not moved over to Edit Mode, or a box the
-- map can't hang on.
local function PlaceFromRecord()
    local mapPoints = GetPositionData()

    local xofs = mapPoints.xofs
    local yofs = mapPoints.yofs
    local anchor = mapPoints.anchor
    local scale = mapPoints.scale
    local opacity = mapPoints.opacity

    -- Set new size and position
    _G.Minimap:SetSize(dbPos.size, dbPos.size)
    _G.Minimap:SetScale(scale)
    _G.Minimap:SetAlpha(opacity)

    _G.Minimap:SetMovable(true)
    _G.Minimap:ClearAllPoints()
    _G.Minimap:SetPoint(anchor, "UIParent", anchor, xofs, yofs)
    _G.Minimap:SetUserPlaced(true)
    return mapPoints
end

-- Set Minimap position
function MinimapAdv:UpdateMinimapPosition()
    self:debug("UpdateMinimapPosition")
    if _G.InCombatLockdown() then
        return RealUI.TryInCombat(self.UpdateMinimapPosition, false, self)
    end

    isPlacedInBox = self:IsEditModePlaced() and IsBoxUsable()
    local mapPoints = isPlacedInBox and PlaceInBox() or PlaceFromRecord()
    local isTop = mapPoints.isTop
    local isLeft = mapPoints.isLeft

    -- Garrisons
    UpdateGarrisonButton(isTop, isLeft)

    -- LFG eye follows the configured corner
    self:UpdateQueueStatusPosition()
    -- and the Forever day/night badge the far corner of the button edge
    self:UpdateDielPosition()
    -- B217: the addon compartment flips with the map's corner
    if self.PlaceAddonCompartment and _G.AddonCompartmentFrame then
        self.PlaceAddonCompartment()
    end

    _G.ButtonCollectFrame:ClearAllPoints()
    if isTop then
        _G.ButtonCollectFrame:SetPoint("TOPLEFT", _G.Minimap, "BOTTOMLEFT", -1, -5)
        _G.ButtonCollectFrame:SetPoint("TOPRIGHT", _G.Minimap, "BOTTOMRIGHT", 1, -5)
    else
        _G.ButtonCollectFrame:SetPoint("BOTTOMLEFT", _G.Minimap, "TOPLEFT", -1, 5)
        _G.ButtonCollectFrame:SetPoint("BOTTOMRIGHT", _G.Minimap, "TOPRIGHT", 1, 5)
    end

    -- The world marker strip hangs off whichever side of the map faces the
    -- screen interior; it owns the flip, we just tell it which corner we're on.
    local worldMarker = RealUI:GetModule("WorldMarker", true)
    if worldMarker and worldMarker.UpdateAnchor then
        worldMarker:UpdateAnchor(isLeft and true or false)
    end

    -- Update the rest of the Minimap
    self:UpdateButtonsPosition()
    self:UpdateInfoPosition()
    self:UpdateClickthrough()
end

-- B280: the engine moves the map with the box, but the map's size and the corner have to be
-- worked out again. The watcher is RealUI's own frame, on an account Edit Mode places the map
-- for. It looks at the box while Edit Mode is open and for a second after an event that can
-- move or size it: that event can reach us before Blizzard has acted on it.
local WATCH_INTERVAL, WATCH_TIME = 0.1, 1
local watcher
local editModeActive = false
local watchUntil, sinceLook = 0, 0

local function OnWatchUpdate(self, elapsed)
    sinceLook = sinceLook + elapsed
    if sinceLook < WATCH_INTERVAL then return end
    sinceLook = 0

    if not _G.InCombatLockdown() and MinimapAdv:IsEditModePlaced() and NeedsPlacement() then
        MinimapAdv:UpdateMinimapPosition()
    end
    if not editModeActive and _G.GetTime() >= watchUntil then
        self:SetScript("OnUpdate", nil)
    end
end

local function ArmWatcher()
    if not watcher then return end
    watchUntil = _G.GetTime() + WATCH_TIME
    sinceLook = 0
    watcher:SetScript("OnUpdate", OnWatchUpdate)
end

local function StartWatcher()
    if watcher then return end
    watcher = _G.CreateFrame("Frame")
    editModeActive = _G.EditModeManagerFrame ~= nil and _G.EditModeManagerFrame:IsShown()

    -- These two run inside Blizzard's EnterEditMode and ExitEditMode: a flag and the
    -- watcher's own OnUpdate, and no frame of Blizzard's touched.
    _G.EventRegistry:RegisterCallback("EditMode.Enter", function()
        editModeActive = true
        ArmWatcher()
    end, watcher)
    _G.EventRegistry:RegisterCallback("EditMode.Exit", function()
        editModeActive = false
        ArmWatcher()
    end, watcher)

    watcher:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
    watcher:RegisterUnitEvent("PLAYER_SPECIALIZATION_CHANGED", "player")
    watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
    watcher:RegisterEvent("UI_SCALE_CHANGED")
    watcher:RegisterEvent("DISPLAY_SIZE_CHANGED")
    watcher:SetScript("OnEvent", ArmWatcher)
end

------------------------------
-- MOVING OVER TO EDIT MODE --
------------------------------
-- B280: an existing account is asked once, and can do it later from the options. The write
-- into the Edit Mode layouts is this popup's Accept and nothing else, followed by a reload.
local EDIT_MODE_POPUP = "REALUI_MINIMAP_EDITMODE"
local PROMPT_DELAY = 10 -- seconds after the session's first PLAYER_ENTERING_WORLD
local isPromptScheduled = false

-- The spot and size in use now, as SetMinimapEntry's arguments.
local function CarryOverNow()
    local containerScale = _G.MinimapCluster.MinimapContainer:GetScale()
    return Placement.CarryOver(dbPos, Readable(containerScale) and containerScale or 1, RealUI.isForever)
end

local function IsRealUILayoutActive()
    local ok, data = _G.pcall(_G.C_EditMode.GetLayouts)
    return ok and data and RealUI.EditModeManager:GetActiveRealUILayoutIndex(data) ~= nil
end

function MinimapAdv:ShowEditModePrompt()
    local _, _, _, sizeValue = CarryOverNow()
    local who = EditModeFlags() == self.db.char and "on this character" or "on every character"
    local text = ("Edit Mode now places and sizes RealUI's minimap. Move it over now? RealUI writes the minimap's spot to your RealUI Edit Mode layouts at Size %d%%, the nearest to its size today, and reloads the UI. After that you move and size it in Edit Mode, %s, and RealUI's own position options are gone. Until you do this, nothing changes."):format(
        MIN_PERCENT + sizeValue * PERCENT_STEP, who)
    if self:IsQueueEyeInLayout() then
        text = text .. " The group finder eye goes onto the map with it, unless you have moved the eye yourself."
    end
    if not IsRealUILayoutActive() then
        text = text .. " Your active Edit Mode layout is not one of RealUI's, so the minimap will stand where that layout puts it."
    end
    _G.StaticPopup_Show(EDIT_MODE_POPUP, text)
end

-- The one time it shows by itself.
function MinimapAdv:OfferEditMode()
    if _G.InCombatLockdown() then
        return RealUI.TryInCombat(self.OfferEditMode, false, self)
    end
    if not self:IsEnabled() or self:IsEditModePlaced() or EditModeFlags().editModeAsked then return end
    local init = RealUI.db.char.init
    if not (init and init.initialized) or RealUI:IsInstallWizardActive() then return end
    if _G.RealUINewDefaultsFrame and _G.RealUINewDefaultsFrame:IsShown() then return end
    self:ShowEditModePrompt()
end

_G.StaticPopupDialogs[EDIT_MODE_POPUP] = {
    text = "%s", -- built by ShowEditModePrompt
    button1 = "Move over and reload",
    button2 = "Later",
    OnAccept = function()
        if _G.InCombatLockdown() then
            RealUI:Print("the minimap can't be moved over in combat. The same step is under Minimap > Position in RealUI's options.")
            return
        end
        local EditModeManager = RealUI.EditModeManager
        local point, x, y, sizeValue = CarryOverNow()
        EditModeManager:BeginUserWrite()
        local ok, wrote = _G.pcall(EditModeManager.SetMinimapEntry, EditModeManager, point, x, y, sizeValue)
        EditModeManager:EndUserWrite()
        if ok and wrote then
            EditModeFlags().editModePlaced = true
            _G.ReloadUI()
        else
            RealUI:Print("the minimap's spot could not be written to the Edit Mode layouts.")
        end
    end,
    OnCancel = function(_, _, reason)
        if reason ~= "clicked" then return end -- "Later" and Escape, not a popup lost another way
        EditModeFlags().editModeAsked = true
        RealUI:Print("the minimap stays as it is. The same step is under Minimap > Position in RealUI's options.")
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
}

--- A character turns its own Edit Mode layouts on or off (EditModeManager:SetPerCharacter,
--- before it writes them and after). New layouts come from the template, so on an account Edit Mode
--- places the map for, they start with its default spot.
function MinimapAdv:OnPerCharacterLayouts(enabled)
    local char = self.db.char
    char.editModePlaced = enabled and self.db.global.editModePlaced == true or nil
    char.editModeAsked = nil
    usedLayoutType = nil
    if self:IsEditModePlaced() then
        StartWatcher()
    end
end

---------------------
-- MINIMAP BUTTONS --
---------------------
do -- ButtonCollectFrame
    local ignoreList = {
        QueueStatusButton = true,
        QueueStatusMinimapButton = true,
        ExpansionLandingPageMinimapButton = true,
        GarrisonLandingPageMinimapButton = true,
        MiniMapTracking = true,
        MiniMapMailFrame = true,
        HelpOpenTicketButton = true,
        GameTimeFrame = true,
        TimeManagerClockButton = true,
    }
    -- Named buttons the Minimap child scan cannot find. B349: Feed Pet:
    -- Forever parents its button to the Minimap's parent, not the Minimap.
    local OddList = {
        BagSync_MinimapButton = true,
        OutfitterMinimapButton = true,
        FeedPetForeverMinimapButton = true,
    }

    local buttonFrame = _G.CreateFrame("Frame", "ButtonCollectFrame", _G.UIParent)
    Aurora.Base.SetBackdrop(buttonFrame, Color.frame)
    buttonFrame:SetPoint("BOTTOMLEFT", _G.Minimap, "BOTTOMLEFT", -1, -5)
    buttonFrame:SetPoint("TOPRIGHT", _G.Minimap, "BOTTOMRIGHT", 1, -5)
    buttonFrame:SetHeight(32)
    buttonFrame:SetFrameStrata("LOW")
    buttonFrame:SetFrameLevel(10)
    buttonFrame:EnableMouse(true)
    buttonFrame:SetAlpha(0)
    buttonFrame:Show()
    buttonFrame:HookScript("OnEnter", fadeIn)
    buttonFrame:HookScript("OnLeave", fadeOut)

    local function setupButton(button)
        if not button then return end
        if not button:IsVisible() then return end
        if button._isSkinned then return end

        button:SetParent(buttonFrame)
        button.ClearAllPoints = function() return end
        button.SetPoint = function() return end
        button:HookScript("OnEnter", function() fadeIn(buttonFrame) end)
        button:HookScript("OnLeave", function() fadeOut(buttonFrame) end)
        _G.tinsert(buttonFrame, button)
        button._isSkinned = true
    end

    local ClearAllPoints, SetPoint = buttonFrame.ClearAllPoints, buttonFrame.SetPoint
    local function positionButtons()
        local line, row = _G.floor(buttonFrame:GetWidth() / 32), 0
        for i = 1, #buttonFrame do
            if i <= #buttonFrame and not buttonFrame[i]:IsVisible() then
                _G.tremove(buttonFrame,i)
            end
        end

        for i = 1, #buttonFrame do
            local button = buttonFrame[i]

            ClearAllPoints(button)
            if i + line - 1 == _G.floor(row + 1) * line then
                SetPoint(button, "TOPLEFT", buttonFrame, "TOPLEFT", 0, -(row * 32))
            else
                SetPoint(button, "TOPLEFT", buttonFrame[i - 1], "TOPRIGHT", 2, 0)
            end
            row = i / line
            -- button:Show()
        end
        buttonFrame:SetHeight(_G.ceil(row) * 32)
    end

    -- LibDBIcon-registered buttons (LibDBIcon10_*) are swept via the library's
    -- own registry instead of relying on the name scan below.
    local LDBIcon
    local function CollectLibDBIconButtons()
        if not LDBIcon then
            LDBIcon = _G.LibStub and _G.LibStub("LibDBIcon-1.0", true)
            if LDBIcon and LDBIcon.RegisterCallback then
                LDBIcon.RegisterCallback(MinimapAdv, "LibDBIcon_IconCreated", function()
                    MinimapAdv:UpdateButtonCollection()
                end)
            end
        end
        if not (LDBIcon and LDBIcon.GetButtonList) then return end

        for _, name in next, LDBIcon:GetButtonList() do
            local button
            if LDBIcon.GetMinimapButton then
                button = LDBIcon:GetMinimapButton(name)
            elseif LDBIcon.objects then
                button = LDBIcon.objects[name]
            end
            setupButton(button)
        end
    end

    function MinimapAdv:UpdateButtonCollection()
        if not db.information or not db.information.minimapbuttons then return end
        CollectLibDBIconButtons()
        -- HereBeDragons parents every minimap pin (HandyNotes, TomTom, ...)
        -- to the Minimap; named ones would otherwise be swept into the box.
        local hbdPins = HBDP and HBDP.minimapPins
        for i, child in next, {_G.Minimap:GetChildren()} do
            if child:GetName() and not (hbdPins and hbdPins[child]) then
                -- B253: map pins from addons that do not use HereBeDragons
                -- (quest "!", mailbox and node icons) are named buttons too and
                -- filled the box with rows of them. Minimap buttons are about
                -- 31px; pins 12-16px, so anything under 20px is left alone.
                if not(ignoreList[child:GetName()]) and not child.questID and (child:GetWidth() or 0) >= 20 then
                    if (child:GetObjectType() == "Button") and child:GetNumRegions() >= 3 then
                        setupButton(child)
                    end
                end
            end
        end
        for f, _ in next, OddList do
            setupButton(_G[f])
        end

        if #buttonFrame == 0 then
            buttonFrame:Hide()
        else
            positionButtons()
            buttonFrame:Show()
        end
    end
end

-------------------------
-- INFORMATION UPDATES --
-------------------------
---- POI ----
local poiTable

local MinimapPOIMixin = {}
function MinimapPOIMixin:OnEnter()
    -- Set Tooltip's parent
    if _G.UIParent:IsVisible() then
        _G.GameTooltip:SetParent(_G.UIParent)
    else
        _G.GameTooltip:SetParent(self)
    end

    -- Set Tooltip position
    local mapPoints = GetPositionData()
    local mm_anchor = mapPoints.anchor
    if mm_anchor == "TOPLEFT" then
        _G.GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT", 10, -10)
    elseif mm_anchor == "BOTTOMLEFT" then
        _G.GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 5, 5)
    end

    -- Add Hyperlink
    local link = _G.GetQuestLink(self.questID)
    if link then
        _G.GameTooltip:SetHyperlink(link)
    end
end
function MinimapPOIMixin:OnLeave()
    _G.GameTooltip:Hide()
end
function MinimapPOIMixin:OnClick()
    -- Safety check: ensure QuestPOI functions exist
    if _G.QuestPOIButton_OnClick then
        _G.QuestPOIButton_OnClick(self)
    end
    if _G.QuestMapFrame_OpenToQuestDetails then
        _G.QuestMapFrame_OpenToQuestDetails(self.questID)
    end
end

function MinimapPOIMixin:UpdateAlpha()
    local isOnEdge = HBDP:IsMinimapIconOnEdge(self)
    if isOnEdge == nil then
        _G.C_Timer.After(0, function()
            self:UpdateAlpha()
        end)
        return
    end

    self:Show()
    if isOnEdge then
        self:SetAlpha(db.poi.icons.opacity * (db.poi.fadeEdge and 0.6 or 1))
    else
        self:SetAlpha(db.poi.icons.opacity)

        if _G.C_QuestLog.IsComplete(self.questID) then
            self:Hide()
        end
    end
end
function MinimapPOIMixin:UpdateScale()
    local scale = db.poi.icons.scale
    local size50 = 50 * scale
    local size32 = 32 * scale

    if self.Number then
        self.Glow:SetSize(size50, size50)
        self.Number:SetSize(size32, size32)
        self.NormalTexture:SetSize(size32, size32)
        self.HighlightTexture:SetSize(size32, size32)
        self.PushedTexture:SetSize(size32, size32)
    else
        self.Glow:SetSize(size50, size50)
        local icon = self.Display.Icon

        if self.style == "waypoint" then
            icon:SetSize(13 * scale, 17 * scale)
        else
            icon:SetSize(24 * scale, 24 * scale)
        end
        self.NormalTexture:SetSize(size32, size32)
        self.PushedTexture:SetSize(size32, size32)
    end
end

function MinimapPOIMixin:Add(xCoord, yCoord, instanceID)
    HBDP:AddMinimapIconWorld(MinimapAdv, self, instanceID, xCoord, yCoord, true)
end
function MinimapPOIMixin:Remove()
    HBDP:RemoveMinimapIcon(MinimapAdv, self)
    self.used = nil
end


local function GetTaskPOIStyle(questID, questInfo)
    if not _G.POIButtonUtil then
        return nil
    end

    if questInfo and questInfo.isMapIndicatorQuest then
        return _G.POIButtonUtil.Style.WorldQuest
    end

    if _G.QuestUtils_IsQuestWorldQuest(questID) then
        return _G.POIButtonUtil.Style.WorldQuest
    end

    local questClassification = _G.C_QuestInfoSystem.GetQuestClassification(questID)
    if questClassification == _G.Enum.QuestClassification.Threat then
        return _G.POIButtonUtil.Style.QuestThreat
    end

    if _G.QuestUtils_IsQuestBonusObjective(questID) then
        return _G.POIButtonUtil.Style.BonusObjective
    end

    return nil
end

local function AcquirePOIButton(questID, numNumericQuests, styleOverride)
    local poiButton = _G.QuestMapFrame.QuestsFrame.ScrollFrame.Contents:FindButtonByQuestID(questID)
    if not poiButton then
        if styleOverride then
            poiButton = _G.QuestScrollFrame.Contents:GetButtonForQuest(questID, "normal")
        elseif _G.C_QuestLog.IsComplete(questID) then
            poiButton = _G.QuestScrollFrame.Contents:GetButtonForQuest(questID, "normal", nil)
        else
            numNumericQuests = numNumericQuests + 1
            poiButton = _G.QuestScrollFrame.Contents:GetButtonForQuest(questID, "numeric", numNumericQuests)
        end
    end

    if poiButton and styleOverride and poiButton.SetStyle and poiButton.UpdateButtonStyle then
        poiButton:SetStyle(styleOverride)
        poiButton:UpdateButtonStyle()
    end

    return poiButton, numNumericQuests
end

local function UpdatePOIButton(poiButton, questID, xCoord, yCoord, instanceID, isSuperTracked)
    if not poiButton then
        return
    end

    if _G.QuestUtils_IsQuestWatched(questID) or not db.poi.watchedOnly then
        poiButton.xCoord = xCoord
        poiButton.yCoord = yCoord
        poiButton.instanceID = instanceID
        if isSuperTracked then
            -- Safety check: ensure QuestPOI_SelectButton exists
            if _G.QuestPOI_SelectButton then
                _G.QuestPOI_SelectButton(poiButton)
            end
        end
    end
end

local function TryAddPOIQuest(zoneInfo, questInfo, numNumericQuests, styleOverride)
    local questID = questInfo.questID
    local isSuperTracked = _G.C_SuperTrack.GetSuperTrackedQuestID() == questID

    MinimapAdv:debug("Add POI", questID, questInfo.x, questInfo.y, zoneInfo.mapID)
    local xCoord, yCoord, instanceID = HBD:GetWorldCoordinatesFromZone(questInfo.x, questInfo.y, zoneInfo.mapID)
    if xCoord and yCoord and instanceID then
        local poiButton
        poiButton, numNumericQuests = AcquirePOIButton(questID, numNumericQuests, styleOverride)
        UpdatePOIButton(poiButton, questID, xCoord, yCoord, instanceID, isSuperTracked)
    elseif RealUI.isDev then
        _G.print("Could not place POI", questID, xCoord, yCoord, instanceID)
    end

    return numNumericQuests
end


local function AddPOIsForZone(zoneInfo, numNumericQuests)
    -- local quests = _G.C_QuestLog.GetQuestsOnMap(zoneInfo.mapID)
    local quests = _G.GetQuestsOnMapCached(zoneInfo.mapID)
    local seenQuestIDs = {}

    if quests then
        for _, questInfo in next, quests do
            local questID = questInfo.questID
            seenQuestIDs[questID] = true
            if not _G.C_QuestLog.IsQuestCalling(questID) then
                local questLogIndex = _G.C_QuestLog.GetLogIndexForQuestID(questID)
                local questLogInfo = questLogIndex and _G.C_QuestLog.GetInfo(questLogIndex)
                local isSuperTracked = _G.C_SuperTrack.GetSuperTrackedQuestID() == questID

                if questLogInfo and ((not questLogInfo.isHidden and questLogInfo.hasLocalPOI) or isSuperTracked) then
                    numNumericQuests = TryAddPOIQuest(zoneInfo, questInfo, numNumericQuests)
                end
            end
        end
    end

    local tasks = _G.GetTasksOnMapCached and _G.GetTasksOnMapCached(zoneInfo.mapID)
    if not tasks then return numNumericQuests end

    for _, questInfo in next, tasks do
        local questID = questInfo.questID
        if not seenQuestIDs[questID] and not _G.C_QuestLog.IsQuestCalling(questID) then
            local questLogIndex = _G.C_QuestLog.GetLogIndexForQuestID(questID)
            local questLogInfo = questLogIndex and _G.C_QuestLog.GetInfo(questLogIndex)
            local isSuperTracked = _G.C_SuperTrack.GetSuperTrackedQuestID() == questID
            local styleOverride = GetTaskPOIStyle(questID, questInfo)

            if styleOverride and (isSuperTracked or not (questLogInfo and questLogInfo.isHidden)) then
                numNumericQuests = TryAddPOIQuest(zoneInfo, questInfo, numNumericQuests, styleOverride)
            end
        end
    end

    return numNumericQuests
end

function MinimapAdv:POIUpdate(event, ...)
    self:debug("POIUpdate", event, ...)
    if not db.poi.enabled then return end
    if isInFarmMode and db.expand.extras.hidepoi then
        return self:RemoveAllPOIs()
    end

    local currentMapID, continentMapID = _G.C_Map.GetBestMapForUnit("player")
    if currentMapID then
        local mapInfo = _G.C_Map.GetMapInfo(currentMapID)
        local exit = false
        while mapInfo and not exit do
            if mapInfo.mapType < _G.Enum.UIMapType.Continent then
                exit = true
            else
                continentMapID = mapInfo.mapID
                mapInfo = _G.C_Map.GetMapInfo(mapInfo.parentMapID)
            end
        end
    end
    --  print("POIUpdate", currentMapID, continentMapID)
    if continentMapID then
        self:RemoveAllPOIs()

        -- Add current map first, which may be lower than the zone maps added later.
        local numNumericQuests = AddPOIsForZone(_G.C_Map.GetMapInfo(currentMapID), 0)

        local childrenZones = _G.C_Map.GetMapChildrenInfo(continentMapID, _G.Enum.UIMapType.Zone)
        for _, zoneInfo in next, childrenZones do
            numNumericQuests = AddPOIsForZone(zoneInfo, numNumericQuests)
        end
    end
end

function MinimapAdv:UpdatePOIVisibility(event, ...)
    self:debug("UpdatePOIVisibility", event, ...)
    for _, poiType in next, poiTable do
        for _, poiButton in next, poiType do
            if poiButton.used then
                poiButton:UpdateScale()
                poiButton:UpdateAlpha()
            end
        end
    end
end

function MinimapAdv:RemoveAllPOIs()
    if not poiTable then return end

    for _, poiType in next, poiTable do
        for _, poiButton in next, poiType do
            poiButton:Remove()
        end
    end

    -- Safety check: ensure QuestPOI_ClearSelection exists
    if _G.QuestPOI_ClearSelection then
        _G.QuestPOI_ClearSelection(_G.Minimap)
    end
end

function MinimapAdv:InitializePOI()
    -- Safety check: ensure QuestPOI_Initialize exists
    if not _G.QuestPOI_Initialize then
        self:debug("QuestPOI_Initialize not available, skipping POI initialization")
        return false
    end

    _G.QuestPOI_Initialize(_G.Minimap, function(poiButton)
        _G.Mixin(poiButton, MinimapPOIMixin)
        poiButton:SetScript("OnEnter", poiButton.OnEnter)
        poiButton:SetScript("OnLeave", poiButton.OnLeave)
        poiButton:SetScript("OnClick", poiButton.OnClick)

        poiButton:UpdateScale()
        poiButton:UpdateAlpha()
    end)
    poiTable = _G.Minimap.poiTable
    return true
end

function MinimapAdv:UpdatePOIEnabled()
    if db.poi.enabled then
        if not poiTable then
            local success = self:InitializePOI()
            if not success then
                self:debug("POI initialization failed, disabling POI")
                return
            end
        end

        self:RegisterEvent("QUEST_POI_UPDATE", "POIUpdate")
        self:RegisterEvent("QUEST_LOG_UPDATE", "POIUpdate")
        self:RegisterEvent("QUEST_WATCH_LIST_CHANGED", "POIUpdate")
        self:RegisterEvent("SUPER_TRACKING_CHANGED", "POIUpdate")

        --[[ B118, 2026-08-24: we do NOT subscribe to
             `EventRegistry:RegisterCallback("Supertracking.OnChanged", ...)`.

             It was redundant. `Supertracking.OnChanged` is fired from
             `SuperTrackEventMixin:CacheCurrentSuperTrackInfo`, which Blizzard
             calls from exactly one live path — the `SUPER_TRACKING_CHANGED`
             branch of its own OnEvent (Blizzard_QuestSuperTracking.lua:15-27).
             We already take that game event on the line above, so POIUpdate ran
             TWICE for every super-track change, and POIUpdate is not cheap: it
             clears and rebuilds every POI across all zone children.

             The second call was also the dangerous one. Blizzard's
             `QuestDataProvider` subscribes to the same event, and the dispatch
             is one execution — so our callback running in it carried taint into
             `RefreshAllData → AddQuest → AcquirePin → CheckMouseButtonPassthrough`
             and the protected `SetPassThroughButtons` was refused. Reported
             against beta 10 with the map CLOSED, which is what distinguishes it
             from B95.

             POIUpdate reads only `C_Map` APIs and our own state — it never
             touches the callback arguments or Blizzard's cached mixin fields —
             so taking the game event directly loses nothing. It also runs in
             our own execution, where our taint cannot reach Blizzard's pins.

             Bonus: the old registration was never torn down in the `else`
             branch below, so disabling POI left the callback (and the taint
             path) live for the rest of the session. ]]
    else
        self:RemoveAllPOIs()
        self:UnregisterEvent("QUEST_POI_UPDATE")
        self:UnregisterEvent("QUEST_LOG_UPDATE")
        self:UnregisterEvent("QUEST_WATCH_LIST_CHANGED")
        self:UnregisterEvent("SUPER_TRACKING_CHANGED")
    end
end


---- LFG ----
function MinimapAdv:GetLFGList(event, arg)
    self:debug("GetLFGList", event, arg)
    local active, _, _, _, _, _, _, old_autoAccept, autoAccept = _G.C_LFGList.GetActiveEntryInfo()
    if active then
        local status
        if autoAccept or (_G.type(old_autoAccept) == "boolean" and old_autoAccept) then
            status = _G.LFG_LIST_AUTO_ACCEPT
        else
            local _, numActiveApplicants = _G.C_LFGList.GetNumApplicants()
            status = _G.LFG_LIST_PENDING_APPLICANTS:format(numActiveApplicants)
        end
        MMFrames.info.LFG.text:SetFormattedText("|c%sLFG:|r %s", Color.orange.colorStr, status)
        MMFrames.info.LFG:SetHeight(MMFrames.info.LFG.text:GetStringHeight())
        infoTexts.LFG.shown = true
    else
        infoTexts.LFG.shown = false
    end
    if not UpdateProcessing then
        self:UpdateInfoPosition()
    end
end

local queueFrames = {
    [1] = "Queue",
    [3] = "RFQueue",
    [4] = "SQueue"
}
function MinimapAdv:GetLFGQueue(event, ...)
    self:debug("GetLFGQueue", event, ...)
    for category = 1, _G.NUM_LE_LFG_CATEGORYS do
        local infoText = infoTexts[queueFrames[category]]
        local queueFrame = MMFrames.info[queueFrames[category]]
        if not (infoText and queueFrame) then return end

        local mode = _G.GetLFGMode(category)
        self:debug("LFGQueue", category, mode)
        if mode and mode == "queued" then
            local hasData, _, _, _, _, _, _, _, _, _, _, _, _, _, _, myWait, queuedTime = _G.GetLFGQueueStats(category)

            local queueStr
            if not hasData then
                queueStr = _G.LESS_THAN_ONE_MINUTE
            else
                local timeInQueue = _G.SecondsToClock(_G.GetTime() - queuedTime)
                if myWait > 0 then
                    local avgWait = _G.SecondsToTime(myWait, false, false, 1)
                    queueStr = ("%s |cffc0c0c0(%s)|r"):format(timeInQueue, avgWait)
                else
                    queueStr = ("%s"):format(timeInQueue)
                end
            end

            queueFrame.text:SetFormattedText(infoText.format, Color.orange.colorStr, queueStr)
            queueFrame:SetHeight(queueFrame.text:GetStringHeight())
            queueFrame.myWait = myWait
            queueFrame.queuedTime = queuedTime
            infoText.shown = true
        else
            infoText.shown = false
        end
    end
    if not UpdateProcessing then
        self:UpdateInfoPosition()
    end
end

--[[ Dungeon Difficulty ----
    ID - "Name"
    1  - "Normal"
    2  - "Heroic"
    3  - "10 Player"
    4  - "25 Player"
    5  - "10 Player (Heroic)"
    6  - "25 Player (Heroic)"
    7  - "Looking For Raid"
    8  - "Challenge Mode"
    9  - "40 Player"
    10 - nil
    11 - "Heroic Scenario"
    12 - "Normal Scenario"
    13 - nil
    14 - "Normal"  10-30 Player
    15 - "Heroic"  10-30 Player
    16 - "Mythic"  20 Player
    17 - "Looking For Raid" 10-25 Player
]]--
function MinimapAdv:DungeonDifficultyUpdate()
    self:debug("DungeonDifficultyUpdate")

    -- Safety check: ensure frames are initialized
    if not MMFrames or not MMFrames.info or not MMFrames.info.DungeonDifficulty then
        return
    end

    -- If in a Party/Raid then show Dungeon Difficulty text
    MMFrames.info.DungeonDifficulty.text:SetText("")
    local instanceName, instanceType, difficulty, _, maxPlayers, _, _, _, currPlayers = _G.GetInstanceInfo()
    local _, _, isHeroic, isChallengeMode = _G.GetDifficultyInfo(difficulty)
    self:debug("instanceType", instanceType)
    if instanceType ~= "none" and not instanceName:find("Garrison") then
        if (instanceType == "party" or instanceType == "scenario") and (maxPlayers <= 5) then
            self.DifficultyText = "D: "..maxPlayers
            if isChallengeMode then self.DifficultyText = self.DifficultyText.."+" end
        elseif (instanceType == "raid") then
            self.DifficultyText = "R: "

            --Set raid size
            if (difficulty <= 9) or (difficulty == 16) then
                --Legacy raids and Mythic are fixed size
                self.DifficultyText = self.DifficultyText..maxPlayers
            else
                --Current Normal, Heroic, and LFR are flexible
                self.DifficultyText = self.DifficultyText..currPlayers
            end

            --Give Mythic double "+" because it's #Hardcore
            if (difficulty == 16) then
                --Mythic gets the isHeroic flag
                self.DifficultyText = self.DifficultyText.."+"
            elseif (difficulty == 15) then
                --Heroic does not
                self.DifficultyText = self.DifficultyText.."+"
            end
        else
            self.DifficultyText = "PvP: "
            if (instanceType == "arena") then
                self.DifficultyText = self.DifficultyText..currPlayers
            else
                self.DifficultyText = self.DifficultyText..maxPlayers
            end
        end

        if isHeroic then self.DifficultyText = self.DifficultyText.."+" end

        -- Update Frames
        MMFrames.info.DungeonDifficulty.text:SetText(self.DifficultyText.." ")
        MMFrames.info.DungeonDifficulty:EnableMouse(true)
        MMFrames.info.DungeonDifficulty:SetHeight(MMFrames.info.DungeonDifficulty.text:GetStringHeight())

        -- Set to show DungeonDifficulty
        infoTexts.DungeonDifficulty.shown = true
    else
        self.DifficultyText = ""
        -- Set to hide DungeonDifficulty
        infoTexts.DungeonDifficulty.shown = false
    end
    if self.IsGuildGroup then
        self.DifficultyText = self.DifficultyText.."(".._G.GUILD..")"
        MMFrames.info.DungeonDifficulty:SetScript("OnEnter", function(diffFrame)
            local guildName = _G.GetGuildInfo("player")
            local _, _, numGuildRequired = _G.InGuildParty()
            if instanceType == "arena" then
                maxPlayers = numGuildRequired
            end
            _G.GameTooltip:SetOwner(diffFrame, "ANCHOR_RIGHT", 18)
            _G.GameTooltip:SetText(_G.GUILD_GROUP, 1, 1, 1)
            _G.GameTooltip:AddLine(_G.GUILD_ACHIEVEMENTS_ELIGIBLE:format(numGuildRequired, maxPlayers, guildName), nil, nil, nil, 1)
            _G.GameTooltip:Show()
        end)
        MMFrames.info.DungeonDifficulty:SetScript("OnLeave", function()
            if _G.GameTooltip:IsShown() then _G.GameTooltip:Hide() end
        end)
    else
        MMFrames.info.DungeonDifficulty:SetScript("OnEnter", nil)
    end

    -- Loot Spec
    self:LootSpecUpdate()

    if not UpdateProcessing then
        self:UpdateInfoPosition()
    end
end

function MinimapAdv:UpdateGuildPartyState(event, ...)
    self:debug("UpdateGuildPartyState", event, ...)
    -- Update Guild info and then update Dungeon Difficulty
    if event == "GUILD_PARTY_STATE_UPDATED" then
        local isGuildGroup = ...
        if isGuildGroup ~= self.IsGuildGroup then
            self.IsGuildGroup = isGuildGroup
            self:DungeonDifficultyUpdate()
        end
    else
        if _G.IsInGuild() then
            _G.RequestGuildPartyState()
        else
            self.IsGuildGroup = nil
        end
    end
end

function MinimapAdv:InstanceDifficultyOnEvent(event, ...)
    self:debug("InstanceDifficultyOnEvent", event, ...)
    self:DungeonDifficultyUpdate()
end

---- Loot Specialization ----
function MinimapAdv:LootSpecUpdate()
    self:debug("LootSpecUpdate")
    -- If in a Dungeon, Raid or Garrison show Loot Spec
    local _, instanceType = _G.GetInstanceInfo()
    if (instanceType == "party" or instanceType == "raid") then
        self:debug("IsInInstance", Color.blue.colorStr, RealUI.GetCurrentLootSpecName())
        MMFrames.info.LootSpec.text:SetFormattedText("|c%s%s:|r %s", Color.blue.colorStr, _G.LOOT, RealUI.GetCurrentLootSpecName())
        MMFrames.info.LootSpec:SetHeight(MMFrames.info.LootSpec.text:GetStringHeight())
        infoTexts.LootSpec.shown = true
    else
        MMFrames.info.LootSpec.text:SetText("")
        infoTexts.LootSpec.shown = false
    end
end


---------------------
-- MINIMAP UPDATES --
---------------------
function MinimapAdv:Update()
    -- Safety check: ensure frames are initialized
    if not MMFrames or not MMFrames.info then
        return
    end

    UpdateProcessing = true     -- Stops individual update functions from calling UpdateInfoPosition
    self:ZoneChange()
    self:DungeonDifficultyUpdate()
    self:UpdateButtonsPosition()
    self:UpdateButtonCollection()
    UpdateProcessing = false
end

-- Set Minimap visibility. Protected: callers check for combat first (B405).
function MinimapAdv:Toggle(shown)
    if shown then
        _G.Minimap:Show()
        MMFrames.toggle.icon:SetTexture(Textures.Minimize)
    else
        _G.Minimap:Hide()
        MMFrames.toggle.icon:SetTexture(Textures.Maximize)
    end
    self:Update()
end

-- Determine what visibility state the Minimap should be in
function MinimapAdv:UpdateShownState()
    local Inst, InstType = _G.IsInInstance()
    -- B405: in combat the map keeps its size and visibility, and Farm Mode
    -- stays on with it; all of this runs again when combat ends.
    local inCombat = _G.InCombatLockdown()
    local MinimapShown = true
    if Inst then
        if db.hidden.enabled then
            if (InstType == "pvp" and db.hidden.zones.pvp) then         -- Battlegrounds
                MinimapShown = false
            elseif (InstType == "arena" and db.hidden.zones.arena) then -- Arena
                MinimapShown = false
            elseif (InstType == "party" and db.hidden.zones.party) then -- 5 Man Dungeons
                MinimapShown = false
            elseif (InstType == "raid" and db.hidden.zones.raid) then   -- Raid Dungeons
                MinimapShown = false
            end
        end

        -- Disable Farm Mode while in dungeon
        if isInFarmMode and not inCombat then
            isInFarmMode = false
            MMFrames.farm.icon:SetTexture(Textures.Expand)
            self:ToggleGatherer()
            self:UpdateMinimapPosition()
        end
        infoTexts.Coords.shown = false
    else
        infoTexts.Coords.shown = true
    end

    if inCombat then
        RealUI.TryInCombat(self.UpdateShownState, false, self)
        -- The info lines are RealUI's own frames and can follow the zone now.
        self:Update()
        self:UpdateInfoPosition()
    else
        self:Toggle(MinimapShown)
    end
end


-------------
-- BUTTONS --
-------------
---- Fade
function MinimapAdv:FadeButtons()
    local mapPoints = GetPositionData()
    local scale = mapPoints.scale

    if _G.Minimap:IsVisible() then
        if minimapMouseover or MenuFrame:IsMenuOpen(MMFrames.tracking) or MMFrames.toggle.mouseover or MMFrames.config.mouseover or MMFrames.tracking.mouseover or MMFrames.farm.mouseover then
            local numButtons = 2

            if (not isInFarmMode) or (isInFarmMode and db.expand.extras.showtracking) then
                MMFrames.tracking:Show()
                numButtons = numButtons + 1
            end

            if not _G.IsInInstance() then
                MMFrames.farm:Show()
                numButtons = numButtons + 1
            end

            if MMFrames.buttonframe.tooltip:IsShown() and not isInFarmMode then
                MMFrames.buttonframe:SetWidth(_G.Minimap:GetWidth() * scale + 2)
            else
                MMFrames.buttonframe.tooltip:Hide()
                MMFrames.buttonframe.tooltipIcon:Hide()
                MMFrames.buttonframe:SetWidth(6 + numButtons * 15)
            end

            MMFrames.buttonframe:Show()

            local landingButton = _G.ExpansionLandingPageMinimapButton
            if landingButton and landingButton:IsShown() then
                fadeIn(landingButton)
            end
        else
            MMFrames.buttonframe:Hide()
            MMFrames.tracking:Hide()
            MMFrames.farm:Hide()

            local landingButton = _G.ExpansionLandingPageMinimapButton
            if landingButton and not landingShouldShow and not landingMouseover then
                fadeOut(landingButton)
            end
        end
    end
end

---- Toggle Button ----
local function Toggle_OnMouseDown()
    if RefuseClickInCombat() then return end

    local MinimapShown = _G.Minimap:IsVisible()
    if MinimapShown then
        _G.PlaySound(_G.SOUNDKIT.IG_MINIMAP_CLOSE)
        MinimapAdv:Toggle(false)
    else
        _G.PlaySound(_G.SOUNDKIT.IG_MINIMAP_OPEN)
        MinimapAdv:Toggle(true)
    end
end

function MinimapAdv:ToggleBind()
    Toggle_OnMouseDown()
end

local function Toggle_OnEnter()
    MMFrames.toggle.mouseover = true

    MMFrames.toggle.icon:SetVertexColor(RealUI.charInfo.class.color:GetRGB())
    MMFrames.toggle:SetFrameLevel(6)

    MMFrames.buttonframe.tooltip:Hide()
    MMFrames.buttonframe.tooltipIcon:Hide()

    MinimapAdv:FadeButtons()
end

local function Toggle_OnLeave()
    MMFrames.toggle.mouseover = false

    MMFrames.toggle.icon:SetVertexColor(0.8, 0.8, 0.8)
    MMFrames.toggle:SetFrameLevel(5)

    MMFrames.buttonframe.tooltip:Hide()
    MMFrames.buttonframe.tooltipIcon:Hide()

    MinimapAdv:FadeButtons()
end

---- Config Button ----
local function Config_OnMouseDown()
    RealUI.Debug("Config", "Minimap")
    RealUI.LoadConfig("RealUI", "uiTweaks", "minimap")
end

local function Config_OnEnter()
    MMFrames.config.mouseover = true

    MMFrames.config.icon:SetVertexColor(RealUI.charInfo.class.color:GetRGB())
    MMFrames.config:SetFrameLevel(6)

    if not isInFarmMode then
        MMFrames.buttonframe.tooltip:SetText("Options")
        MMFrames.buttonframe.tooltip:Show()
        MMFrames.buttonframe.tooltipIcon:Show()
    end

    MinimapAdv:FadeButtons()
end

local function Config_OnLeave()
    MMFrames.config.mouseover = false

    MMFrames.config.icon:SetVertexColor(0.8, 0.8, 0.8)
    MMFrames.config:SetFrameLevel(5)

    MMFrames.buttonframe.tooltip:Hide()
    MMFrames.buttonframe.tooltipIcon:Hide()

    MinimapAdv:FadeButtons()

    if _G.GameTooltip:IsShown() then _G.GameTooltip:Hide() end
end

---- Tracking Button ----
local function Tracking_OnMouseDown()
    MenuFrame:Open(MMFrames.tracking, "BOTTOMLEFT", MMFrames.tracking.menuList)
end

local function Tracking_OnEnter()
    MMFrames.tracking.mouseover = true

    MMFrames.tracking.icon:SetVertexColor(RealUI.charInfo.class.color:GetRGB())
    MMFrames.tracking:SetFrameLevel(6)

    if not isInFarmMode then
        MMFrames.buttonframe.tooltip:SetText("Tracking")
        MMFrames.buttonframe.tooltip:Show()
        MMFrames.buttonframe.tooltipIcon:Show()
    end

    MinimapAdv:FadeButtons()
end

local function Tracking_OnLeave()
    MMFrames.tracking.mouseover = false

    MMFrames.tracking.icon:SetVertexColor(0.8, 0.8, 0.8)
    MMFrames.tracking:SetFrameLevel(5)

    MMFrames.buttonframe.tooltip:Hide()
    MMFrames.buttonframe.tooltipIcon:Hide()

    MinimapAdv:FadeButtons()

    if _G.GameTooltip:IsShown() then _G.GameTooltip:Hide() end
end

---- Farm Button ----
function MinimapAdv:ToggleGatherer()
    if ( (not db.expand.extras.gatherertoggle) or (not _G.Gatherer) ) then return end

    if isInFarmMode then
        _G.Gatherer.Config.SetSetting("minimap.enable", true)
    else
        _G.Gatherer.Config.SetSetting("minimap.enable", false)
    end
end

local function Farm_OnMouseDown()
    if RefuseClickInCombat() then return end

    if isInFarmMode then
        isInFarmMode = false
        MMFrames.farm.icon:SetTexture(Textures.Expand)
        _G.PlaySound(_G.SOUNDKIT.IG_MINIMAP_CLOSE)
    else
        isInFarmMode = true
        MMFrames.farm.icon:SetTexture(Textures.Collapse)
        _G.PlaySound(_G.SOUNDKIT.IG_MINIMAP_OPEN)
    end

    MinimapAdv:ToggleGatherer()
    MinimapAdv:UpdateMinimapPosition()
    MinimapAdv:UpdateFarmModePOI()
    MinimapAdv:UpdateButtonCollection()
end

function MinimapAdv:FarmBind()
    if _G.IsInInstance() then return end
    Farm_OnMouseDown()
end

local function Farm_OnEnter()
    MMFrames.farm.mouseover = true

    MMFrames.farm.icon:SetVertexColor(RealUI.charInfo.class.color:GetRGB())
    MMFrames.farm:SetFrameLevel(6)

    if not isInFarmMode then
        MMFrames.buttonframe.tooltip:SetText("Farm Mode")
        MMFrames.buttonframe.tooltip:Show()
        MMFrames.buttonframe.tooltipIcon:Show()
    end

    MinimapAdv:FadeButtons()
end

local function Farm_OnLeave()
    MMFrames.farm.mouseover = false

    MMFrames.farm.icon:SetVertexColor(0.8, 0.8, 0.8)
    MMFrames.farm:SetFrameLevel(5)

    MMFrames.buttonframe.tooltip:Hide()
    MMFrames.buttonframe.tooltipIcon:Hide()

    MinimapAdv:FadeButtons()
end

--[[ Garrison ]]--
-- GarrisonLandingPageMinimapButton.MinimapLoopPulseAnim:Play()
-- ShowGarrisonPulse(GarrisonLandingPageMinimapButton)

local function ShowGarrisonPulse(self)
    local isPlaying = self.MinimapLoopPulseAnim:IsPlaying()
    MinimapAdv:debug("ShowGarrisonPulse", isPlaying)
    self.MinimapLoopPulseAnim:Stop()
    landingShouldShow = true
    fadeIn(self)
    if isPlaying then
        _G.C_Timer.After(0.2, function()
            self.MinimapLoopPulseAnim:Play()
        end)
    end
end

local isPulseEvent = {
    GARRISON_BUILDING_ACTIVATABLE = true,
    GARRISON_MISSION_FINISHED = true,
    GARRISON_INVASION_AVAILABLE = true,
    SHIPMENT_UPDATE = true,
}

local garrisonTypeWoD = _G.Enum.GarrisonType["Type_7_0_Garrison"]
local followerTypeWoD = _G.Enum.GarrisonFollowerType["FollowerType_7_0_GarrisonFollower"]

local currencyId = _G.C_Garrison.GetCurrencyTypes(garrisonTypeWoD)
local categoryInfo = {}
do -- by nebula
    local frame = _G.CreateFrame("Frame")
    frame:SetScript("OnEvent", function(dialog, event)
        if _G.C_Garrison.GetLandingPageGarrisonType() ~= garrisonTypeWoD then return end

        if event == "GARRISON_FOLLOWER_CATEGORIES_UPDATED" then
            categoryInfo = _G.C_Garrison.GetClassSpecCategoryInfo(followerTypeWoD)
        else
            _G.C_Garrison.RequestClassSpecCategoryInfo(followerTypeWoD)
        end
    end)
    frame:RegisterEvent("GARRISON_FOLLOWER_CATEGORIES_UPDATED")
    frame:RegisterEvent("GARRISON_FOLLOWER_ADDED")
    frame:RegisterEvent("GARRISON_FOLLOWER_REMOVED")
    frame:RegisterEvent("GARRISON_TALENT_COMPLETE")
    frame:RegisterEvent("GARRISON_TALENT_UPDATE")
    frame:RegisterEvent("GARRISON_SHOW_LANDING_PAGE")
end

local function Garrison_OnEvent(self, event, ...)
    MinimapAdv:debug("Garrison_OnEvent", event, ...)
    MinimapAdv:debug("button has pulse", self.MinimapLoopPulseAnim:IsPlaying())
    if event == "GARRISON_SHOW_LANDING_PAGE" then
        -- This fires quite often, so only react when the landing page is actually open.
        if _G.GarrisonLandingPage and _G.GarrisonLandingPage:IsShown() then
            MinimapAdv:debug("inLandingPage fadein")
            fadeIn(self)
        else
            MinimapAdv:debug("notLandingPage")
            landingShouldShow = self.MinimapLoopPulseAnim:IsPlaying()
        end

        local mapPoints = GetPositionData()
        UpdateGarrisonButton(mapPoints.isTop, mapPoints.isLeft)
    elseif isPulseEvent[event] then
        ShowGarrisonPulse(self)
    end
end
local function Garrison_OnLeave(self)
    MinimapAdv:debug("Garrison_OnLeave")
    landingMouseover = false
    -- Only fade out if the minimap itself is also no longer hovered and no pulse is active.
    if not minimapMouseover and not landingShouldShow then
        fadeOut(self)
    end
end
local function Garrison_OnEnter(self)
    MinimapAdv:debug("Garrison_OnEnter")
    if not self.title then return end
    landingMouseover = true
    local isLeft = GetPositionData().isLeft
    _G.GameTooltip:SetOwner(self, "ANCHOR_" .. (isLeft and "RIGHT" or "LEFT"))
    _G.GameTooltip:SetText(self.title, 1, 1, 1)
    _G.GameTooltip:AddLine(self.description, nil, nil, nil, true)
    if _G.C_Garrison.GetLandingPageGarrisonType() == garrisonTypeWoD then
        _G.GameTooltip:AddLine(" ")

        local currency, amount = _G.C_CurrencyInfo.GetCurrencyInfo(currencyId)
        _G.GameTooltip:AddDoubleLine(currency, RealUI.ReadableNumber(amount), 1, 1, 1, 1, 1, 1)

        if #categoryInfo > 0 then
            _G.GameTooltip:AddLine(" ")
            for index, category in ipairs(categoryInfo) do
                _G.GameTooltip:AddDoubleLine(category.name, _G.ORDER_HALL_COMMANDBAR_CATEGORY_COUNT:format(category.count, category.limit), 1, 1, 1, 1, 1, 1)
            end
        end
    end
    _G.GameTooltip:Show()
    fadeIn(self)
end

---- Minimap
local function Minimap_OnEnter()
    minimapMouseover = true
    MinimapAdv:FadeButtons()
end

local function Minimap_OnLeave()
    minimapMouseover = false
    MinimapAdv:FadeButtons()
end

---- Hybrid Minimap
local function SetupHybridMinimap()
    _G.HybridMinimap.MapCanvas:SetUseMaskTexture(false)
end

------------
-- EVENTS --
------------
local hostilePvPTypes = {
    arena = true,
    hostile = true,
    contested = true,
    combat = true,
}
function MinimapAdv:ZoneChange(event, ...)
    self:debug("ZoneChange", event, ...)

    -- Safety check: ensure frames are initialized
    if not MMFrames or not MMFrames.info or not MMFrames.info.zoneIndicator then
        return
    end

    local r, g, b = 0.5, 0.5, 0.5
    local pvpType = _G.C_PvP.GetZonePVPInfo()
    if pvpType == "sanctuary" then
        r, g, b = 0.41, 0.8, 0.94
    elseif pvpType == "arena" then
        r, g, b = 1, 0.1, 0.1
    elseif pvpType == "friendly" then
        r, g, b = 0.2, 0.9, 0.2
    elseif pvpType == "hostile" then
        r, g, b = 1, 0.15, 0.15
    elseif pvpType == "contested" then
        r, g, b = 1, 0.7, 0
    elseif pvpType == "combat" then
        r, g, b = 1, 0, 0
    end

    MMFrames.info.zoneIndicator.bg:SetVertexColor(r, g, b)
    MMFrames.info.zoneIndicator.isHostile = hostilePvPTypes[pvpType]
    if MMFrames.info.zoneIndicator.isHostile then
        MMFrames.info.zoneIndicator:Show()
    else
        MMFrames.info.zoneIndicator:Hide()
    end

    local zName = _G.GetMinimapZoneText()

    local Location = MMFrames.info.Location
    Location.text:SetText(zName)
    Location.text:SetTextColor(r, g, b)
    Location:SetHeight(Location.text:GetStringHeight())
    infoTexts.Location.shown = db.information and db.information.location
end

function MinimapAdv:ZONE_CHANGED_NEW_AREA(event, ...)
    self:debug(event, ...)
    self:ZoneChange(event, ...)
end

function MinimapAdv:MINIMAP_UPDATE_ZOOM(event, ...)
    self:debug(event, ...)
    ZoomMinimapOut()
    hasZoomedOut = true
    self:UnregisterEvent("MINIMAP_UPDATE_ZOOM")
end

-- Keep a Blizzard frame hidden with an OnShow post-hook, installed once.
-- Replaces `frame.Show = function() end` / `frame.SetShown = ...`: a method
-- shadow is a Lua field on a Blizzard frame (tracker taint doctrine R1) that
-- runs RealUI code inside every Blizzard caller (TimeManager_FireAlarm calls
-- TimeManagerClockButton:Show()).
local keptHidden = _G.setmetatable({}, {__mode = "k"})
local function KeepHidden(frame)
    if not frame then return end
    if not keptHidden[frame] then
        keptHidden[frame] = true
        frame:HookScript("OnShow", frame.Hide)
    end
    frame:Hide()
end

-- B280: Edit Mode's Minimap box measures every shown child of MinimapCluster, and is laid
-- out once at login, before PLAYER_LOGIN. What RealUI takes out of the box has to be out by
-- then, so this runs in OnInitialize. RealUI never lays the box out itself.
local function HideClusterPieces()
    local cluster = _G.MinimapCluster
    -- 12.1.7: MinimapCluster re-shows it on every PLAYER_ENTERING_WORLD.
    KeepHidden(cluster.ZoneTextButton)
    cluster.IndicatorFrame:Hide() -- disable the mail icon -- FIXLATER to make configurable
    -- disable the Instance Difficulty icon; built in code since Forever
    -- 70450, and Camelot never creates it
    if cluster.InstanceDifficulty then
        cluster.InstanceDifficulty:Hide()
    end
    -- Forever 70450 moved BorderTop into ZoneTextButton (Camelot drops it).
    if cluster.BorderTop then
        cluster.BorderTop:Hide()
    end
    KeepHidden(_G.GameTimeFrame)
    _G.AddonCompartmentFrame:SetParent(_G.UIParent)
    -- Not on WoW Forever: without it the box fits the map worse at most sizes.
    if not RealUI.isForever then
        KeepHidden(cluster.Tracking)
    end
end

function MinimapAdv:PLAYER_ENTERING_WORLD(event, ...)
    self:debug(event, ...)
    -- Hide persistent Minimap elements
    KeepHidden(_G.GameTimeFrame)
    KeepHidden(_G.TimeManagerClockButton)

    -- Update Minimap position and visible state
    self:UpdateShownState() -- Will also call MinimapAdv:Update
    self:UpdateMinimapPosition()
    if self:IsEditModePlaced() then
        StartWatcher() -- OnEnable did, unless the layouts were not there yet
    end
    ArmWatcher()
    if not isPromptScheduled then
        isPromptScheduled = true
        _G.C_Timer.After(PROMPT_DELAY, function() self:OfferEditMode() end)
    end
    self:UpdateButtonCollection()
    -- B349: some addons make their button after this event (Horizon Suite
    -- half a second later), so the box looks once more.
    _G.C_Timer.After(2, function()
        self:UpdateButtonCollection()
    end)
end

-- Hide default Clock Button
function MinimapAdv:ADDON_LOADED(event, ...)
    self:debug(event, ...)
    local addon = ...
    if addon == "Blizzard_TimeManager" then
        KeepHidden(_G.TimeManagerClockButton)
    elseif addon == "Blizzard_OrderHallUI" then
        -- OrderHallCommandBar no longer exists in 12.x (this used to index nil).
        KeepHidden(_G.OrderHallCommandBar)
    elseif addon == "Blizzard_HybridMinimap" then
        SetupHybridMinimap()
    end

    self:UpdateButtonCollection()
end

function MinimapAdv:PLAYER_LOGIN(event, ...)
    self:debug(event, ...)
    MMFrames.buttonframe.edge:SetColorTexture(RealUI.charInfo.class.color:GetRGB())
end

-- Register events
function MinimapAdv:RegEvents()
    -- Hook into Blizzard addons
    self:RegisterEvent("ADDON_LOADED")

    -- Basic settings
    self:RegisterEvent("PLAYER_LOGIN")

    -- Initialise settings on UI load
    self:RegisterEvent("PLAYER_ENTERING_WORLD")

    -- Set Minimap Zoom
    self:RegisterEvent("MINIMAP_UPDATE_ZOOM")

    -- Location
    self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    self:RegisterBucketEvent({
        "ZONE_CHANGED",
        "ZONE_CHANGED_INDOORS",
    }, 0.2, "ZoneChange")

    -- Dungeon Difficulty
    self:RegisterEvent("GUILD_PARTY_STATE_UPDATED", "UpdateGuildPartyState")
    self:RegisterEvent("PLAYER_GUILD_UPDATE", "UpdateGuildPartyState")
    self:RegisterBucketEvent({
        "PLAYER_DIFFICULTY_CHANGED",
        "UPDATE_INSTANCE_INFO",
        "PARTY_MEMBER_ENABLE",
        "PARTY_MEMBER_DISABLE",
    }, 1, "InstanceDifficultyOnEvent")

    -- Queue
    self:RegisterEvent("LFG_UPDATE", "GetLFGQueue")
    self:RegisterEvent("LFG_PROPOSAL_SHOW", "GetLFGQueue")
    self:RegisterEvent("LFG_QUEUE_STATUS_UPDATE", "GetLFGQueue")
    self:RegisterEvent("LFG_LIST_APPLICANT_UPDATED", "GetLFGList")
    self:RegisterEvent("LFG_LIST_ACTIVE_ENTRY_UPDATE", "GetLFGList")
    self:GetLFGList("OnEnable", true)
end

--------------------------
-- FRAME INITIALIZATION --
--------------------------

-- Frame Template
local function NewInfoFrame(name, parent, format)
    local NewFrame = _G.CreateFrame("Frame", "MinimapAdv_"..name, parent)
    NewFrame:SetSize(_G.Minimap:GetWidth(), 12)
    NewFrame:SetFrameStrata("LOW")
    NewFrame:SetFrameLevel(5)

    local text = NewFrame:CreateFontString(nil, "ARTWORK")
    text:SetNonSpaceWrap(true)
    text:SetAllPoints()
    text:SetFontObject("SystemFont_Shadow_Med1_Outline")
    NewFrame.text = text

    if format then
        NewFrame:SetScript("OnUpdate", function(dialog, elapsed)
            if not dialog.queuedTime then return end
            --Don't update every tick (can't do 1 second beause it might be 1.01 seconds and we'll miss a tick.
            --Also can't do slightly less than 1 second (0.9) because we'll end up with some lingering numbers
            dialog.updateThrottle = (dialog.updateThrottle or 0.1) - elapsed
            if ( dialog.updateThrottle <= 0 ) then
                local queueStr
                local timeInQueue = _G.SecondsToClock(_G.GetTime() - dialog.queuedTime)
                if dialog.myWait > 0 then
                    local avgWait = _G.SecondsToTime(dialog.myWait, false, false, 1)
                    queueStr = ("%s |cffc0c0c0(%s)|r"):format(timeInQueue, avgWait)
                else
                    queueStr = ("%s"):format(timeInQueue)
                end

                dialog.text:SetFormattedText(format, Color.orange.colorStr, queueStr)
                dialog:SetHeight(dialog.text:GetStringHeight())
                dialog.updateThrottle = 0.1
            end
        end)
    end
    infoTexts[name] = {type = name, shown = false, format = format}
    _G.tinsert(infoTexts, infoTexts[name])
    return NewFrame
end

-- Create Information/Toggle frames
local function CreateButton(Name, Texture, index)
    local NewButton

    NewButton = _G.CreateFrame("Frame", Name, MMFrames.buttonframe)
    NewButton:SetPoint("BOTTOMLEFT", MMFrames.buttonframe, "BOTTOMLEFT", 5 + ((index -1) * 15), 1)
    NewButton:SetHeight(15)
    NewButton:SetWidth(15)
    NewButton:EnableMouse(true)
    NewButton:Show()

    NewButton.icon = NewButton:CreateTexture(nil, "ARTWORK")
    NewButton.icon:SetTexture(Texture)
    NewButton.icon:SetVertexColor(0.8, 0.8, 0.8)
    NewButton.icon:SetPoint("BOTTOMLEFT", NewButton, "BOTTOMLEFT", 0, 0)
    NewButton.icon:SetHeight(16)
    NewButton.icon:SetWidth(16)

    return NewButton
end

-- The addon compartment (the small box with a count of the addons in it) sits
-- next to the coordinates, inside the map. B217: the offset was always +20 (up),
-- which is inside the map only when the coords are on its bottom edge (map at
-- the top). With the map at the bottom the coords are on the top edge, and +20
-- put the box above the map, over the zone name. It now steps toward the map's
-- inside either way, and follows the map when it changes corner
-- (UpdateMinimapPosition).
local function PlaceAddonCompartment()
    if not MMFrames or not MMFrames.info.Coords then return end

    local mapPoints = GetPositionData()
    local isTop, isLeft = mapPoints.isTop, mapPoints.isLeft
    local CompartmentFramePosition = _G.format("%s%s", isTop and "BOTTOM" or "TOP", isLeft and "LEFT" or "RIGHT")

    _G.AddonCompartmentFrame:ClearAllPoints()
    _G.AddonCompartmentFrame:SetPoint(CompartmentFramePosition, MMFrames.info.Coords, CompartmentFramePosition,
        0, isTop and 20 or -20)
end
MinimapAdv.PlaceAddonCompartment = PlaceAddonCompartment

-- B306: the compartment hides while the Infobar's Addons block lists it. The
-- block sets compartmentInInfobar; the OnShow hook (CreateFrames) keeps it
-- hidden when Blizzard's UpdateDisplay shows it again.
MinimapAdv.compartmentInInfobar = false
function MinimapAdv:HidesAddonCompartment()
    return self.compartmentInInfobar and db and db.information.hideCompartment ~= false
end
function MinimapAdv:SetCompartmentInInfobar(isOn)
    self.compartmentInInfobar = isOn and true or false
    self:UpdateAddonCompartmentShown()
end
function MinimapAdv:UpdateAddonCompartmentShown()
    local frame = _G.AddonCompartmentFrame
    if not frame then return end
    if self:HidesAddonCompartment() then
        frame:Hide()
    else
        -- Blizzard's own rule (AddonCompartmentMixin:UpdateDisplay), read only
        local registered = frame.registeredAddons
        frame:SetShown(registered ~= nil and #registered > 0)
    end
end

local function CreateFrames()
    -- Set up Frame table
    MinimapAdv.Frames = {
        toggle = nil,
        config = nil,
        tracking = nil,
        -- farm = nil,
        info = {},
    }
    MMFrames = MinimapAdv.Frames

    ---- Buttons
    MMFrames.buttonframe = _G.CreateFrame("Frame", nil, _G.UIParent)
    MMFrames.buttonframe:SetPoint("TOPLEFT", _G.Minimap, "TOPLEFT", 1, -1)
    MMFrames.buttonframe:SetSize(66, 17)
    MMFrames.buttonframe:SetFrameStrata("MEDIUM")
    MMFrames.buttonframe:SetFrameLevel(5)
    Aurora.Skin.FrameTypeFrame(MMFrames.buttonframe)

    MMFrames.buttonframe.edge = MMFrames.buttonframe:CreateTexture(nil, "ARTWORK")
    MMFrames.buttonframe.edge:SetColorTexture(1, 1, 1, 1)
    MMFrames.buttonframe.edge:SetPoint("LEFT", MMFrames.buttonframe, "LEFT", 1, 0)
    MMFrames.buttonframe.edge:SetSize(4, 15)

    MMFrames.buttonframe.tooltip = MMFrames.buttonframe:CreateFontString()
    MMFrames.buttonframe.tooltip:SetPoint("BOTTOMLEFT", MMFrames.buttonframe, "BOTTOMLEFT", 78.5, 4.5)
    MMFrames.buttonframe.tooltip:SetFontObject("SystemFont_Shadow_Med1")
    MMFrames.buttonframe.tooltip:SetTextColor(0.8, 0.8, 0.8)
    MMFrames.buttonframe.tooltip:Hide()

    MMFrames.buttonframe.tooltipIcon = MMFrames.buttonframe:CreateTexture(nil, "ARTWORK")
    MMFrames.buttonframe.tooltipIcon:SetPoint("BOTTOMRIGHT", MMFrames.buttonframe.tooltip, "BOTTOMLEFT", -1.5, -0.5)
    MMFrames.buttonframe.tooltipIcon:SetWidth(16)
    MMFrames.buttonframe.tooltipIcon:SetHeight(16)
    MMFrames.buttonframe.tooltipIcon:SetTexture(Textures.TooltipIcon)
    MMFrames.buttonframe.tooltipIcon:SetVertexColor(RealUI.charInfo.class.color:GetRGB())
    MMFrames.buttonframe.tooltipIcon:Hide()

    -- Toggle Button
    MMFrames.toggle = CreateButton("MinimapAdv_Toggle", Textures.Minimize, 1)
    MMFrames.toggle:SetScript("OnEnter", Toggle_OnEnter)
    MMFrames.toggle:SetScript("OnLeave", Toggle_OnLeave)
    MMFrames.toggle:SetScript("OnMouseDown", Toggle_OnMouseDown)

    -- Config Button
    MMFrames.config = CreateButton("MinimapAdv_Config", Textures.Config, 2)
    MMFrames.config:SetScript("OnEnter", Config_OnEnter)
    MMFrames.config:SetScript("OnLeave", Config_OnLeave)
    MMFrames.config:SetScript("OnMouseDown", Config_OnMouseDown)

    -- Tracking Button
    MMFrames.tracking = CreateButton("MinimapAdv_Tracking", Textures.Tracking, 3)
    MMFrames.tracking:SetScript("OnEnter", Tracking_OnEnter)
    MMFrames.tracking:SetScript("OnLeave", Tracking_OnLeave)
    MMFrames.tracking:SetScript("OnMouseDown", Tracking_OnMouseDown)

    local menuList = {
        {text = _G.MINIMAP_TRACKING_NONE,
            checked = _G.MiniMapTrackingDropDown_IsNoTrackingActive,
            func = _G.C_Minimap.ClearAllTracking
        },
    }
    do
        local GetTrackingInfo = _G.C_Minimap.GetTrackingInfo

        local name, texture, category, nested, numTracking
        local count = _G.C_Minimap.GetNumTrackingTypes()
        local classToken = RealUI.charInfo.class.token

        local hunterTracking
        if classToken == "HUNTER" then --only show hunter dropdown for hunters
            numTracking = 0
            -- make sure there are at least two options in dropdown
            for id = 1, count do
                local trackingInfoHunter = GetTrackingInfo(id)
                if (trackingInfoHunter.subType == _G.HUNTER_TRACKING and trackingInfoHunter.type == "spell") then
                    numTracking = numTracking + 1
                end
            end
            if numTracking > 1 then
                hunterTracking = {
                    text = _G.HUNTER_TRACKING_TEXT,
                    menuList = {}
                }
                tinsert(menuList, hunterTracking)
            end
        end

        local townsfolk = {
            text = _G.TOWNSFOLK_TRACKING_TEXT,
            menuList = {}
        }
        tinsert(menuList, townsfolk)

        for id = 1, count do
            local trackingInfo = GetTrackingInfo(id)
            name, texture, category, nested = trackingInfo.name, trackingInfo.texture, trackingInfo.type, trackingInfo.subType
            local info = {
                text = name,
                icon = texture,
                checked = function(dialog)
                    local trackingInfo2 = _G.C_Minimap.GetTrackingInfo(id)
                    return trackingInfo2.active
                end,
                func = function(dialog, arg1, arg2, selected)
                    _G.MinimapUtil.SetTrackingFilterByFilterIndex(id, selected);
                    -- _G.C_Minimap.SetTracking(id, isChecked)
                end,
                keepShown = true
            }

            if category == "spell" then
                info.iconTexCoords = {0.0625, 0.9, 0.0625, 0.9}
            else
                info.iconTexCoords = {0, 1, 0, 1}
            end

            if (nested < 0 or -- this tracking shouldn't be nested
                (nested == _G.HUNTER_TRACKING and classToken ~= "HUNTER") or
                (numTracking == 1 and category == "spell")) then -- this is a hunter tracking ability, but you only have one
                    tinsert(menuList, info)
            elseif nested == _G.TOWNSFOLK_TRACKING then
                tinsert(townsfolk.menuList, info)
            elseif nested == _G.HUNTER_TRACKING and classToken == "HUNTER" then
                tinsert(hunterTracking.menuList, info)
            end
        end
    end
    MMFrames.tracking.menuList = menuList

    -- Farm Button
    MMFrames.farm = CreateButton("MinimapAdv_Farm", Textures.Expand, 4)
    MMFrames.farm:SetScript("OnEnter", Farm_OnEnter)
    MMFrames.farm:SetScript("OnLeave", Farm_OnLeave)
    MMFrames.farm:SetScript("OnMouseDown", Farm_OnMouseDown)

    -- Info
    MMFrames.info.Location = NewInfoFrame("Location", _G.Minimap)
    MMFrames.info.LootSpec = NewInfoFrame("LootSpec", _G.Minimap)
    MMFrames.info.DungeonDifficulty = NewInfoFrame("DungeonDifficulty", _G.Minimap)
    MMFrames.info.LFG = NewInfoFrame("LFG", _G.Minimap)
    MMFrames.info.Queue = NewInfoFrame("Queue", _G.Minimap, "|c%sDF:|r %s")
    MMFrames.info.RFQueue = NewInfoFrame("RFQueue", _G.Minimap, "|c%sRF:|r %s")
    MMFrames.info.SQueue = NewInfoFrame("SQueue", _G.Minimap, "|c%sS:|r %s")

    -- Coordinates
    -- Blizzard's own readout (12.1.5 / Forever, opt-in via minimapShowPlayerCoords)
    -- anchors to Minimap BOTTOM, i.e. into this info stack, and would duplicate
    -- ours. Hide only: Blizzard never shows it again, it only clears its text.
    local minimapContainer = _G.MinimapCluster and _G.MinimapCluster.MinimapContainer
    if minimapContainer and minimapContainer.PlayerCoords then
        minimapContainer.PlayerCoords:Hide()
    end

    local lastUpdate, threshold = 0, 0.5
    MMFrames.info.Coords = NewInfoFrame("Coords", _G.Minimap)
    MMFrames.info.Coords:SetAlpha(0.75)
    MMFrames.info.Coords:SetScript("OnUpdate", function(coordsFrame, elapsed)
        lastUpdate = lastUpdate + elapsed
        if lastUpdate > threshold then
            local x, y = HBD:GetPlayerZonePosition()
            if x and y then
                coordsFrame.text:SetText(("%.1f  %.1f"):format(x * 100, y * 100))
                coordsFrame:SetHeight(coordsFrame.text:GetStringHeight())
            else
                coordsFrame.text:SetText("")
            end
            lastUpdate = 0
        end
    end)

    -- Zone Indicator
    MMFrames.info.zoneIndicator = _G.CreateFrame("Frame", "MinimapAdv_Zone", _G.Minimap)
    MMFrames.info.zoneIndicator:SetHeight(16)
    MMFrames.info.zoneIndicator:SetWidth(16)
    MMFrames.info.zoneIndicator:SetFrameStrata("MEDIUM")
    MMFrames.info.zoneIndicator:SetFrameLevel(5)
    MMFrames.info.zoneIndicator:ClearAllPoints()
    MMFrames.info.zoneIndicator:SetPoint("BOTTOMRIGHT", "Minimap", "BOTTOMRIGHT", 1, -1)

    MMFrames.info.zoneIndicator.bg = MMFrames.info.zoneIndicator:CreateTexture(nil, "BACKGROUND")
    MMFrames.info.zoneIndicator.bg:SetTexture(Textures.ZoneIndicator)
    MMFrames.info.zoneIndicator.bg:SetVertexColor(0.5, 0.5, 0.5)
    MMFrames.info.zoneIndicator.bg:SetAllPoints(MMFrames.info.zoneIndicator)

    Skin.DropdownButton(_G.AddonCompartmentFrame) -- on UIParent since HideClusterPieces
    _G.AddonCompartmentFrame:SetFrameLevel(10)
    PlaceAddonCompartment()
    _G.AddonCompartmentFrame:SetScale(0.7)
    _G.AddonCompartmentFrame:Hide()
    _G.AddonCompartmentFrame:HookScript("OnShow", function(frame)
        if MinimapAdv:HidesAddonCompartment() then
            frame:Hide()
        end
    end)

    -- SetHeaderUnderneath (run on every Edit Mode minimap apply) re-anchors
    -- the compartment next to GameTimeFrame since Forever 70450; Mainline
    -- has the same code for retail to pick up. Re-assert our anchor after.
    if _G.MinimapCluster.SetHeaderUnderneath then
        _G.hooksecurefunc(_G.MinimapCluster, "SetHeaderUnderneath", PlaceAddonCompartment)
    end
end

-------------------
-- MINIMAP FRAME --
-------------------
local function SetUpMinimapFrame()
    -- Establish Scroll Wheel zoom
    _G.MinimapCompassTexture:Hide()
    _G.Minimap:HookScript("OnEnter", Minimap_OnEnter)
    _G.Minimap:HookScript("OnLeave", Minimap_OnLeave)
   -- -- Make it square
    _G.Minimap:SetMaskTexture(Textures.SquareMask)

    -- WoW Forever: toggling the rotateMinimap CVar runs Camelot's
    -- UpdateMinimapConfig, which puts the round mask back and shows the
    -- compass underlay. Mainline's is an empty stub.
    if _G.MinimapCluster.UpdateMinimapConfig then
        _G.hooksecurefunc(_G.MinimapCluster, "UpdateMinimapConfig", function()
            _G.Minimap:SetMaskTexture(Textures.SquareMask)
            if _G.MinimapCompassTextureUnderlay then
                _G.MinimapCompassTextureUnderlay:Hide()
            end
        end)
    end

    -- Inside a house Blizzard shows a static round picture on MinimapBackdrop
    -- (UpdateStaticOverlayTexture, atlas ui-hud-minimap-housing-indoor-static-bg),
    -- drawn for its round minimap, so the square map looked round again.
    -- Blizzard only toggles it with SetShown/SetAtlas, so alpha 0 sticks.
    local staticOverlay = _G.MinimapBackdrop and _G.MinimapBackdrop.StaticOverlayTexture
    if staticOverlay then
        staticOverlay:SetAlpha(0)
    end

    -- -- Create New Border
    local top = _G.Minimap:CreateTexture(nil, "BACKGROUND")
    top:SetPoint("TOPLEFT", -1, 1)
    top:SetPoint("BOTTOMRIGHT", _G.Minimap, "TOPRIGHT", 1, 0)
    top:SetColorTexture(0, 0, 0)

    local bottom = _G.Minimap:CreateTexture(nil, "BACKGROUND")
    bottom:SetPoint("TOPLEFT", _G.Minimap, "BOTTOMLEFT", -1, 0)
    bottom:SetPoint("BOTTOMRIGHT", 1, -1)
    bottom:SetColorTexture(0, 0, 0)

    local left = _G.Minimap:CreateTexture(nil, "BACKGROUND")
    left:SetPoint("TOPLEFT", -1, 1)
    left:SetPoint("BOTTOMRIGHT", _G.Minimap, "BOTTOMLEFT", 0, -1)
    left:SetColorTexture(0, 0, 0)

    local right = _G.Minimap:CreateTexture(nil, "BACKGROUND")
    right:SetPoint("TOPLEFT", _G.Minimap, "TOPRIGHT", 0, 1)
    right:SetPoint("BOTTOMRIGHT", 1, -1)
    right:SetColorTexture(0, 0, 0)

    _G.Minimap.ZoomIn:EnableMouse(false)
    _G.Minimap.ZoomIn:ClearAllPoints()
    _G.Minimap.ZoomOut:EnableMouse(false)
    _G.Minimap.ZoomOut:ClearAllPoints()
    _G.Minimap.ZoomIn:Hide()

    -- -- Disable MinimapCluster area; its other pieces are gone since HideClusterPieces
    _G.MinimapCluster:EnableMouse(false)
    _G.MinimapCluster.Tracking.Button:Hide()
    _G.MinimapCluster.Tracking.Background:Hide()

    local landingButton = _G.ExpansionLandingPageMinimapButton or _G.GarrisonLandingPageMinimapButton
    if landingButton then
        landingButton:SetParent(_G.Minimap)
        landingButton:ClearAllPoints()
        landingButton:SetAlpha(0)
        landingButton:SetPoint("TOPRIGHT", -1, -1)
        landingButton:SetScale(.3)
        landingButton:HookScript("OnEvent", Garrison_OnEvent)
        landingButton:HookScript("OnLeave", Garrison_OnLeave)
        -- HookScript, not SetScript (R6): Blizzard's OnEnter tooltip runs
        -- first, Garrison_OnEnter then re-owns the tooltip with RealUI's.
        landingButton:HookScript("OnEnter", Garrison_OnEnter)
        landingShouldShow, landingMouseover = false, false

        -- Midnight: RefreshButton/UpdateIcon runs SetLandingPageIconOffset,
        -- which re-anchors the button to Blizzard's TOPLEFT offsets (the
        -- expansion overlay — Omnium Folio — supplies a customOffset) on
        -- every overlay or mode refresh, after our placement. Same disease
        -- as the LFG eye's UpdatePosition re-anchor; same cure: re-assert
        -- the corner-aware dock after every stomp.
        if landingButton.SetLandingPageIconOffset then
            _G.hooksecurefunc(landingButton, "SetLandingPageIconOffset", function()
                local mapPoints = GetPositionData()
                UpdateGarrisonButton(mapPoints.isTop, mapPoints.isLeft)
            end)
        end
    end

    -- WoW Forever: Camelot's day/night indicator (Blizzard_Minimap\Camelot\
    -- Diel.lua) is a plain frame parented to MinimapCluster.MinimapContainer
    -- and anchored by CENTER offsets, so once RealUI moves the Minimap it is
    -- left behind in the screen corner. Re-home it as a small badge on our minimap. Blizzard's
    -- SetEditModeScale override re-anchors it with a CENTER point on every
    -- layout apply, which would stack a second point on ours; re-assert after.
    if _G.MinimapCluster.DielFrame then
        MinimapAdv:UpdateDielPosition()
        _G.hooksecurefunc(_G.MinimapCluster, "SetEditModeScale", function()
            MinimapAdv:UpdateDielPosition()
        end)
    end

    -- Forever 70450 (Mainline code, so retail later): the external event
    -- button sits on MinimapBackdrop at fixed offsets for the round map, and
    -- has no name, so the button collector never sees it. Dock it on the
    -- left edge, the one side no other RealUI badge uses.
    local eventButton = _G.MinimapBackdrop and _G.MinimapBackdrop.ExternalEventURLButton
    if eventButton then
        local function PlaceEventButton()
            eventButton:SetScale(0.6)
            eventButton:ClearAllPoints()
            eventButton:SetPoint("LEFT", _G.Minimap, "LEFT", 2, 0)
        end
        PlaceEventButton()
        if _G.MinimapCluster.ApplyExternalEventURLButtonAnchor then
            _G.hooksecurefunc(_G.MinimapCluster, "ApplyExternalEventURLButtonAnchor", PlaceEventButton)
        end
    end

    local queueStatusButton = _G.QueueStatusButton
    if queueStatusButton then
        MinimapAdv:UpdateQueueStatusPosition()
        -- Blizzard's MicroMenu (EditMode-managed) calls UpdatePosition to pull
        -- the eye back to the micro menu; re-assert our minimap attachment.
        -- Camelot's QueueStatusFrameOverrides has no UpdatePosition on the
        -- button (it moves QueueStatusFrame instead), so only hook when present.
        if queueStatusButton.UpdatePosition then
            _G.hooksecurefunc(queueStatusButton, "UpdatePosition", function()
                MinimapAdv:UpdateQueueStatusPosition()
            end)
        end
    end
end

----------
function MinimapAdv:RefreshMod()
    db = self.db.profile
    RefreshPositionDB()

    -- Only update if frames are initialized
    if MMFrames and MMFrames.info then
        self:Update()
    end

    self:UpdatePOIEnabled()
end

function MinimapAdv:OnInitialize()
    self.db = RealUI.db:RegisterNamespace(MODNAME)
    self.db:RegisterDefaults({
        global = {
            positionScope = "char",
            position = {
                size = 134,
                scale = 1,
                anchorto = "TOPLEFT",
                x = 7,
                y = -7,
            },
        },
        char = {
            position = {
                size = 134,
                scale = 1,
                anchorto = "TOPLEFT",
                x = 7,
                y = -7,
            },
        },
        profile = {
            hidden = {
                enabled = true,
                zones = {
                    pvp = false,
                    arena = true,
                    party = false,
                    raid = false,
                    dvelve = false,
                },
            },
            expand = {
                appearance = {
                    scale = 1.4,
                    opacity = 0.5,
                },
                position = {
                    anchorto = "TOPLEFT",
                    x = 7,
                    y = -7,
                },
                extras = {
                    gatherertoggle = false,
                    clickthrough = false,
                    hidepoi = true,
                    showtracking = false,
                },
            },
            information = {
                position = {x = -1, y = 0},
                location = false,
                minimapbuttons = true,
                coordDelayHide = true,
                gap = 4,
                hideRaidFilters = true,
                -- B217: "minimap" (dock to the inner corner) or "editmode"
                -- (Blizzard's placement, movable in Edit Mode); nil = the
                -- flavour default, see MinimapAdv:DocksQueueEye
                queueEye = nil,
                -- B304 (Forever): hide the day/night badge while the
                -- Infobar clock shows it as its icon
                hideDiel = true,
                -- B306: hide the addon compartment while the Infobar's Addons
                -- block is on
                hideCompartment = true,
            },
            poi = {
                enabled = true,
                watchedOnly = true,
                fadeEdge = true,
                icons = {
                    scale = 0.7,
                    opacity = .85,
                },
            },
        },
    })
    db = self.db.profile

    -- B280: set once, at the first login with this code. A new account starts with Edit Mode
    -- placing the map; an existing one stays on its own spot until it is moved over. No
    -- default above for editModePlaced: AceDB would drop a stored value that equals it.
    if self.db.global.editModePlaced == nil then
        self.db.global.editModePlaced = RealUI.db.global.tags.firsttime == true
    end

    self:SetEnabledState(RealUI:GetModuleEnabled(MODNAME))
    if self:IsEnabled() then
        HideClusterPieces()
    end
end

function MinimapAdv:OnEnable()
    db = self.db.profile

    -- One-time migration: copy position from profile scope → char scope.
    -- db.profile.position still exists in old saves even though it's no longer
    -- in RegisterDefaults, so existing users keep their settings.
    if not self.db.char.positionMigrated then
        local savedPos = db.position
        if savedPos and savedPos.anchorto then
            local target = self.db.char.position
            target.anchorto = savedPos.anchorto
            target.size     = savedPos.size  or target.size
            target.scale    = savedPos.scale or target.scale
            target.x        = savedPos.x     or target.x
            target.y        = savedPos.y     or target.y
        end
        self.db.char.positionMigrated = true
    end

    RefreshPositionDB()

    if not HBD then
        _G.C_AddOns.LoadAddOn("HereBeDragons")
        HBD = _G.LibStub("HereBeDragons-2.0")
        HBDP = _G.LibStub("HereBeDragons-Pins-2.0")
    end

    if _G.HybridMinimap then
        SetupHybridMinimap()
    end

    -- Create frames, register events, begin the Minimap
    HideClusterPieces() -- again: OnInitialize skips it while the module is off
    currentCorner = ReadBoxCorner() or "TOPLEFT" -- B280: the frames below turn to it
    SetUpMinimapFrame()
    CreateFrames()
    self:RegEvents()
    if self:IsEditModePlaced() then
        StartWatcher()
    end
    --self:POIUpdate("MinimapAdv:OnEnable")
    --self:UpdatePOIEnabled()

    -- Community defined API
    function _G.GetMinimapShape()
        return "SQUARE"
    end
end
