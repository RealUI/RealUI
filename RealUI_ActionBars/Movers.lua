local _, private = ...
local AB = private.AB

--[[ B239 (spec: actionbars-free-placement), phase 5: bar movers and the Edit
     Mode watch (design.md "Edit Mode detection" and "Movers"; AF-D4, AF-D5,
     AF-D6, AF-D11).

     Movers are this addon's own plain frames. They anchor TO the bars, never
     the reverse: idle, a mover is SetAllPoints(bar); during a drag the mover
     moves freely and the bar is re-pointed at UIParent each frame, out of
     combat. No bar ever hangs from an insecure frame, and no protected frame
     hangs from a mover, so the movers can be hidden at any time.

     Edit Mode is learned from Blizzard's own EventRegistry callbacks,
     "EditMode.Enter" and "EditMode.Exit" (registration and dispatch are taint
     barriers: CallbackRegistry.lua SecureInsertEvent, securecallfunction).
     The lock state (Edit Mode active, its manager frame hidden while a
     settings panel opened from inside it is up) has no event, so a throttled
     OnUpdate on a frame of this file calls `_G.EditModeManagerFrame:IsShown()`
     while Edit Mode is active. That method call is the only thing this file
     does with any Edit Mode object: no hook, no script, no field, no
     C_EditMode, nothing opened, closed or selected
     (.kiro/steering/objective-tracker-taint.md, rules 1, 6, 8).

     Movers are shown while all of these hold: Edit Mode active with its
     manager frame shown, or the `/rab move` toggle on; and not in combat
     lockdown. Which bars (AF-D5): bars 1-5 only while the bars are Free, bar
     6, the stance bar and the pet bar in both modes; enabled bars only, and
     no stance mover for a class with no forms.

     A drop writes the dragged bar's user-owned point in the ACTIVE bars
     profile only: `free` (seeded first) on bars 1-5, `position` on bar 6
     (with `auto = false`), on the stance bar and on the pet bar. The anchor
     point name is kept; only the offsets change. A drag never runs the
     layout engine (the band and its message do not move) and never writes
     another profile. Combat: a drag starts out of combat only; the per-frame
     update re-points the bar only while not in lockdown; when combat starts
     the movers hide and an active drag is committed at the point the bar
     already has, and the bar's apply is queued (phase 6 adds the
     PLAYER_REGEN_DISABLED registration; until then the watch below notices
     combat on its next tick). ]]--

local Print = function(text)
    _G.print("|cff30d0ffRealUI ActionBars|r: " .. text)
end

local POLL_INTERVAL = 0.1      -- seconds between Edit Mode / combat checks
local DROP_RETRIES = 10        -- frames to wait for a readable rect on a drop

local layer                    -- RealUI_AB_MoverLayer, parent of every mover
local watcher                  -- the poll frame (always shown, script set only while needed)
local movers = {}              -- key -> mover frame
local editModeActive = false   -- between EditMode.Enter and EditMode.Exit
local moveToggle = false       -- /rab move
local layerWanted = false
local activeDrag               -- the mover being dragged, or nil

--[[ Values read from frames can be nil or secret (12.x). Nothing is compared
     or computed with a coordinate until this says it is a readable number. ]]
local function Readable(value)
    if _G.type(value) ~= "number" then return false end
    if _G.canaccessvalue then return _G.canaccessvalue(value) and true or false end
    if _G.issecretvalue then return not _G.issecretvalue(value) end
    return true
end

local function ReadRect(frame)
    local left, bottom, width, height = frame:GetRect()
    if Readable(left) and Readable(bottom) and Readable(width) and Readable(height) then
        return left, bottom, width, height
    end
end

--[[ The targets: what each mover moves, how its saved point is anchored, and
     where a drop is written. Keys: bar ids 1-6, "stance", "pet". ]]

--- The bar's anchoring: the frame, the corner of the frame that is anchored
--- (its grow-origin corner, as Bar.lua / StancePetBar.lua set it) and the
--- saved point table it is drawn from. Nil when the frame does not exist.
local function GetAnchoring(key)
    if key == "stance" then
        local frame = private.GetStanceBar and private.GetStanceBar()
        local db = AB.dbStanceBar.profile
        local corner = (db.growHorizontal == "LEFT") and "TOPRIGHT" or "TOPLEFT"
        return frame, corner, db.position
    elseif key == "pet" then
        local frame = private.GetPetBar and private.GetPetBar()
        return frame, "TOPLEFT", AB.dbPetBar.profile.position
    end
    local frame = AB.bars[key]
    if not frame then return nil end
    local geometry = private.GetGeometry(key)
    local cornerV = (geometry.growVertical == "UP") and "BOTTOM" or "TOP"
    local cornerH = (geometry.growHorizontal == "LEFT") and "RIGHT" or "LEFT"
    return frame, cornerV .. cornerH, geometry.position
end

--- Whether this target gets a mover now (AF-D5, requirements 3.1, 3.2, 3.5).
local function IsEligible(key)
    if key == "stance" then
        return AB.dbStanceBar.profile.enabled and (_G.GetNumShapeshiftForms() or 0) > 0
            and (private.GetStanceBar and private.GetStanceBar()) ~= nil
    elseif key == "pet" then
        return AB.dbPetBar.profile.enabled and (private.GetPetBar and private.GetPetBar()) ~= nil
    end
    local db = AB.dbActionBars.profile.actionbars[key]
    if not (db and db.enabled and AB.bars[key]) then return false end
    if key <= 5 then return private.IsFree() end
    return true
end

local function TargetKeys()
    local keys = {}
    for id in _G.pairs(AB.bars) do keys[#keys + 1] = id end
    _G.table.sort(keys)
    keys[#keys + 1] = "stance"
    keys[#keys + 1] = "pet"
    return keys
end

local function TargetLabel(key)
    if key == "stance" then return "Stance Bar" end
    if key == "pet" then return "Pet Bar" end
    if key == 6 and private.GetPageLayout() == "bartender" then return "Bar 6 (Naga)" end
    return "Bar " .. key
end

--- Write a drop into the target's user-owned point, in the active bars
--- profile, and queue the bar's apply. Only this one target is written.
local function SaveTarget(key, x, y)
    if key == "stance" or key == "pet" then
        local _, _, position = GetAnchoring(key)
        position.x, position.y = x, y
        private.QueueSecure(private.BuildStancePetBars)
    elseif key <= 5 then
        local free = private.SeedFree(key)
        free.position.x, free.position.y = x, y
        private.RefreshBar(key)
    else
        local position = AB.dbActionBars.profile.actionbars[key].position
        position.x, position.y = x, y
        position.auto = false  -- a drag is an edit (requirement 7.2, Options.lua)
        private.RefreshBar(key)
    end
    local registry = _G.LibStub("AceConfigRegistry-3.0", true)
    if registry then registry:NotifyChange("RealUI_ActionBars") end
end

--- Re-apply the target from its saved point (a drop given up on).
local function RefreshTarget(key)
    if key == "stance" or key == "pet" then
        private.QueueSecure(private.BuildStancePetBars)
    else
        private.RefreshBar(key)
    end
end

--[[ Geometry. Units are UIParent's: movers live on the layer, a child of
     UIParent with scale 1, so a mover's rect is in UIParent units. A bar's
     offsets are in its own scaled space (Bar.lua ApplyConfig sets scale
     before anchoring), so the screen offset is divided by its scale. ]]

local function PointCoords(point, width, height)
    local x = point:find("LEFT") and 0 or point:find("RIGHT") and width or width / 2
    local y = point:find("BOTTOM") and 0 or point:find("TOP") and height or height / 2
    return x, y
end

--- AF-D6: the pixel grid, nothing else. Rounds a UIParent-unit coordinate
--- measured from the screen's bottom left to a whole physical pixel.
local function Snap(value)
    local PixelUtil = _G.PixelUtil
    if PixelUtil and PixelUtil.GetNearestPixelSize then
        return PixelUtil.GetNearestPixelSize(value, _G.UIParent:GetEffectiveScale())
    end
    return value
end

--- Offsets that put a frame of `scale` with this rect (UIParent units) at
--- the same place when its `corner` is anchored to UIParent's `point`.
--- Pure arithmetic on readable numbers; `snap` rounds the corner to the
--- pixel grid first.
function private.RectToOffsets(left, bottom, width, height, corner, point, scale, snap)
    local cx = corner:find("RIGHT") and (left + width) or left
    local cy = corner:find("TOP") and (bottom + height) or bottom
    if snap then
        cx, cy = Snap(cx), Snap(cy)
    end
    local px, py = PointCoords(point, _G.UIParent:GetWidth(), _G.UIParent:GetHeight())
    scale = (scale and scale > 0) and scale or 1
    return (cx - px) / scale, (cy - py) / scale
end

--[[ Drag ]]

local function AttachToBar(mover)
    local frame = GetAnchoring(mover.key)
    mover:ClearAllPoints()
    if frame then mover:SetAllPoints(frame) end
end

--- Per-frame while dragging: re-point the bar under the mover, out of
--- combat only (a refused SetPoint in combat is silent, so it is never
--- tried). The bar follows; the drop writes the saved point.
local function OnDragUpdate(mover)
    if _G.InCombatLockdown() then return end
    local frame, corner, position = GetAnchoring(mover.key)
    if not (frame and position and position.point) then return end
    local left, bottom, width, height = ReadRect(mover)
    if not left then return end
    local x, y = private.RectToOffsets(left, bottom, width, height, corner, position.point, frame:GetScale())
    frame:ClearAllPoints()
    frame:SetPoint(corner, _G.UIParent, position.point, x, y)
end

local FinishDrag
--- Stop the drag and save it. StopMovingOrSizing first and unconditionally
--- (FramePoint.OnDragStop's lesson). A nil or secret rect is retried on the
--- next frame, up to DROP_RETRIES; after that the old point is kept.
function FinishDrag(mover, retries)
    mover:StopMovingOrSizing()
    mover:SetScript("OnUpdate", nil)
    local key = mover.key
    local frame, corner, position = GetAnchoring(key)
    local left, bottom, width, height = ReadRect(mover)
    if not left then
        retries = (retries or 0) + 1
        if retries <= DROP_RETRIES then
            _G.C_Timer.After(0, function() FinishDrag(mover, retries) end)
            return
        end
        if activeDrag == mover then activeDrag = nil end
        RefreshTarget(key)  -- give up: back to the saved point
    else
        -- Cleared BEFORE the save: the save refreshes the bar, whose
        -- ApplyConfig calls RefreshMovers, which must see no drag in progress
        -- (or it would finish this one again).
        if activeDrag == mover then activeDrag = nil end
        if frame and position and position.point then
            local x, y = private.RectToOffsets(left, bottom, width, height, corner, position.point,
                frame:GetScale(), true)
            if _G.InCombatLockdown() then
                Print(("%s is placed when combat ends."):format(TargetLabel(key)))
            end
            SaveTarget(key, x, y)
        end
    end
    AttachToBar(mover)
end

local function OnDragStart(mover)
    if activeDrag or _G.InCombatLockdown() then return end
    local left, bottom, width, height = ReadRect(mover)
    if not left then return end
    -- Detach from the bar at its current rect, then move freely.
    mover:ClearAllPoints()
    mover:SetPoint("BOTTOMLEFT", _G.UIParent, "BOTTOMLEFT", left, bottom)
    mover:SetSize(width, height)
    activeDrag = mover
    mover:StartMoving()
    mover:SetScript("OnUpdate", OnDragUpdate)
end

local function OnDragStop(mover)
    if activeDrag ~= mover then
        mover:StopMovingOrSizing()
        return
    end
    FinishDrag(mover)
end

--[[ Mover frames ]]

local function CreateLayer()
    layer = _G.CreateFrame("Frame", "RealUI_AB_MoverLayer", _G.UIParent)
    layer:SetAllPoints(_G.UIParent)
    layer:SetFrameStrata("HIGH")
    layer:EnableMouse(false)
    layer:Hide()
end

local function CreateMover(key)
    local mover = _G.CreateFrame("Frame", "RealUI_AB_Mover_" .. key, layer)
    mover.key = key
    -- B101 (FramePoint): HIGH, above the secure buttons, so the mover gets
    -- the mouse; below Edit Mode's own dialog strata.
    mover:SetFrameStrata("HIGH")
    mover:SetClampedToScreen(true)
    mover:SetMovable(true)
    mover:EnableMouse(true)
    mover:RegisterForDrag("LeftButton")
    mover:SetScript("OnDragStart", OnDragStart)
    mover:SetScript("OnDragStop", OnDragStop)

    local Aurora = _G.Aurora
    if Aurora and Aurora.Base and Aurora.Base.SetBackdrop and Aurora.Color then
        Aurora.Base.SetBackdrop(mover, Aurora.Color.highlight or Aurora.Color.white, 0.35)
    else
        local fill = mover:CreateTexture(nil, "BACKGROUND")
        fill:SetAllPoints(mover)
        fill:SetColorTexture(0.2, 0.6, 1, 0.35)
    end
    mover.label = mover:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    mover.label:SetPoint("CENTER")

    movers[key] = mover
    AttachToBar(mover)
    return mover
end

--- Show a mover for every eligible target and hide the rest. Cheap; called
--- when the layer shows, when the mode changes, after a bar's ApplyConfig
--- and after the stance/pet bars are rebuilt. Does nothing while the layer
--- is hidden (the next show refreshes).
function private.RefreshMovers()
    if not (layer and layer:IsShown()) then return end
    for _, key in _G.ipairs(TargetKeys()) do
        local mover = movers[key]
        if IsEligible(key) then
            mover = mover or CreateMover(key)
            mover.label:SetText(TargetLabel(key))
            if mover ~= activeDrag then AttachToBar(mover) end
            mover:Show()
        elseif mover then
            if mover == activeDrag then FinishDrag(mover) end
            mover:Hide()
        end
    end
end

local function SetLayerShown(show)
    if show then
        if not layer then CreateLayer() end
        layer:Show()
        private.RefreshMovers()
    elseif layer then
        if activeDrag then FinishDrag(activeDrag) end
        layer:Hide()
    end
end

--[[ The watch ]]

local elapsedSinceCheck = 0

--- One check: what the layer should be, and whether the watch still has
--- anything to watch. The manager frame is read with IsShown only.
local function Evaluate()
    local inCombat = _G.InCombatLockdown()
    if moveToggle and inCombat then
        moveToggle = false
        Print("bar movers off: combat started.")
    end
    local manager = _G.EditModeManagerFrame
    local editModeShown = editModeActive and manager ~= nil and manager:IsShown()
    local want = (moveToggle or editModeShown) and not inCombat
    if want ~= layerWanted then
        layerWanted = want
        SetLayerShown(want)
    end
    if not (editModeActive or moveToggle) then
        watcher:SetScript("OnUpdate", nil)
    end
end

local function OnWatchUpdate(_, elapsed)
    elapsedSinceCheck = elapsedSinceCheck + elapsed
    if elapsedSinceCheck < POLL_INTERVAL then return end
    elapsedSinceCheck = 0
    Evaluate()
end

local function StartWatch()
    watcher = watcher or _G.CreateFrame("Frame")
    elapsedSinceCheck = POLL_INTERVAL  -- check on the very next frame
    watcher:SetScript("OnUpdate", OnWatchUpdate)
end

--- The EventRegistry callbacks. They run inside Blizzard's Edit Mode
--- execution (behind securecallfunction), so they only set this file's own
--- state and start the watch; the layer is shown by the watch's next tick.
local function OnEditModeEnter()
    editModeActive = true
    StartWatch()
end

local function OnEditModeExit()
    editModeActive = false
    StartWatch()  -- one more tick hides the layer, then the watch stops itself
end

--- Called from AB:OnEnable after the bars exist (task 5.1). Skipped when the
--- client has no EventRegistry; `/rab move` works either way.
function private.WatchEditMode()
    local registry = _G.EventRegistry
    if not (registry and registry.RegisterCallback) then return end
    -- The addon object is the owner key; a number is reserved by Blizzard.
    registry:RegisterCallback("EditMode.Enter", OnEditModeEnter, AB)
    registry:RegisterCallback("EditMode.Exit", OnEditModeExit, AB)

    -- Enabled while Edit Mode is already open: read the state once.
    local manager = _G.EditModeManagerFrame
    if manager and manager:IsShown() then
        OnEditModeEnter()
    end
end

--- `/rab move` (AF-D4, task 5.5): show or hide the movers outside Edit
--- Mode. Refused in combat; switches itself off when combat starts.
function private.ToggleMovers()
    if _G.InCombatLockdown() then
        Print("bar movers are not available in combat.")
        return
    end
    moveToggle = not moveToggle
    Print(moveToggle and "bar movers on (/rab move again to hide them)." or "bar movers off.")
    StartWatch()
end

-- Public, read-only: for RealUI_Dev's free-placement test.
function AB:RectToOffsets(...) return private.RectToOffsets(...) end
function AB:GetMoverTargets()
    local targets = {}
    for _, key in _G.ipairs(TargetKeys()) do
        local frame, corner, position = GetAnchoring(key)
        targets[#targets + 1] = {
            key = key, frame = frame, corner = corner,
            point = position and position.point, x = position and position.x, y = position and position.y,
            eligible = IsEligible(key) and true or false,
        }
    end
    return targets
end
