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
local toggleClearedByExit = false  -- AF-D15 b: the exit cleared the toggle; the watch says so
local layerWanted = false
local activeDrag               -- the mover being dragged, or nil
local dragProfile, dragRecord  -- the bars profile and the record table the drag started on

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

--- A bar's or holder's own rect in UIParent units (the movers' units). A
--- bar's GetRect is in its own scaled space, so it is converted by the two
--- effective scales; nil when any value is not readable. Reading a rect is
--- legal in combat.
local function ReadFrameRectInParent(frame)
    local left, bottom, width, height = ReadRect(frame)
    if not left then return nil end
    local frameScale, parentScale = frame:GetEffectiveScale(), _G.UIParent:GetEffectiveScale()
    if not (Readable(frameScale) and Readable(parentScale) and parentScale > 0) then return nil end
    local ratio = frameScale / parentScale
    return left * ratio, bottom * ratio, width * ratio, height * ratio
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
        return frame, private.GetStanceCorner(db), db.position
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
    if key == 6 and private.GetPageLayout() == "bartender" then return "Bar 6 (Razer Naga)" end
    return "Bar " .. key
end

--- Write a drop into the target's user-owned point, in the active bars
--- profile, and queue the bar's apply (none with `noApply`, for the commit
--- on a profile shutdown). Only this one target is written.
local function SaveTarget(key, x, y, noApply)
    if key == "stance" or key == "pet" then
        local _, _, position = GetAnchoring(key)
        position.x, position.y = x, y
        if not noApply then private.QueueSecure(private.BuildStancePetBars) end
    elseif key <= 5 then
        local free = private.SeedFree(key)
        free.position.x, free.position.y = x, y
        if not noApply then private.RefreshBar(key) end
    else
        local position = AB.dbActionBars.profile.actionbars[key].position
        position.x, position.y = x, y
        -- Bar 6: a drag is an edit (requirement 7.2, Options.lua). Bars 7
        -- and 8 have no automatic spot (B369).
        if key == 6 then position.auto = false end
        if not noApply then private.RefreshBar(key) end
    end
    if noApply then return end
    local registry = _G.LibStub("AceConfigRegistry-3.0", true)
    if registry then registry:NotifyChange("RealUI_ActionBars") end
end

--- The saved-variable table a drop on `key` writes into: the bar record
--- (`actionbars[id]`, whose `free` or `position` the drop sets) or the
--- stance/pet `position` table. AceDB gives the active profile new tables on
--- every SetProfile, ResetProfile, CopyProfile and profile import, so the
--- identity of this table tells whether the records changed under a drag.
local function RecordOf(key)
    if key == "stance" then return AB.dbStanceBar.profile.position end
    if key == "pet" then return AB.dbPetBar.profile.position end
    return AB.dbActionBars.profile.actionbars[key]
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

--- True when the bars profile and the target's record are still the ones
--- the drag started on. A drop is written only then: the guard makes the
--- write safe whatever changed the profile, also by a path that fires no
--- callback this file listens to.
local function DragTargetUnchanged(key)
    return AB.db:GetCurrentProfile() == dragProfile and RecordOf(key) == dragRecord
end

--- End the drag state: the mover stops, loses its per-frame update, is no
--- longer the active drag and is put back on its bar. Writes nothing.
local function ReleaseDrag(mover)
    mover:StopMovingOrSizing()
    mover:SetScript("OnUpdate", nil)
    if activeDrag == mover then
        activeDrag, dragProfile, dragRecord = nil, nil, nil
    end
    AttachToBar(mover)
end

local FinishDrag
--- Stop the drag and save it. StopMovingOrSizing first and unconditionally
--- (FramePoint.OnDragStop's lesson). A nil or secret rect is retried on the
--- next frame, up to DROP_RETRIES; after that the old point is kept.
--
-- `commit` (from the profile shutdown, Movers below): write the point into
-- the profile that is about to be left, and nothing else: no bar method, no
-- retry (the records are about to change), no apply (the incoming profile's
-- OnProfileUpdate re-applies every bar).
function FinishDrag(mover, retries, commit)
    -- Only the active drag is finished. A retry timer can outlive its drag
    -- (an OnHide finished it first): it then only makes sure the move stopped.
    if activeDrag ~= mover then
        mover:StopMovingOrSizing()
        return
    end
    mover:StopMovingOrSizing()
    mover:SetScript("OnUpdate", nil)
    local key = mover.key
    local frame, corner, position = GetAnchoring(key)
    -- Phase 6 (Fable review of phase 5, finding 3): in lockdown the bar no
    -- longer follows the mover (OnDragUpdate stops re-pointing it), so the
    -- point saved is the BAR's, where it already stands; the queued apply
    -- then moves nothing when combat ends. Out of combat the bar has
    -- followed the mover every frame, and the mover is measured as before.
    -- If the bar's rect cannot be read, the mover's is used.
    local inLockdown = _G.InCombatLockdown()
    local left, bottom, width, height
    if inLockdown and frame then
        left, bottom, width, height = ReadFrameRectInParent(frame)
    end
    if not left then
        left, bottom, width, height = ReadRect(mover)
    end
    if not left and not commit then
        retries = (retries or 0) + 1
        if retries <= DROP_RETRIES then
            _G.C_Timer.After(0, function() FinishDrag(mover, retries) end)
            return
        end
    end
    -- Read before the release, which clears them.
    local unchanged = DragTargetUnchanged(key)
    -- Released BEFORE the save: the save refreshes the bar, whose ApplyConfig
    -- calls RefreshMovers, which must see no drag in progress (or it would
    -- finish this one again).
    ReleaseDrag(mover)
    if not left then
        if not commit then RefreshTarget(key) end  -- give up: back to the saved point
        return
    end
    if not unchanged then
        -- The bars profile or this bar's record changed under the drag: the
        -- point belongs to records that are gone. Write nothing.
        Print(("%s: drag discarded, the bar profile changed."):format(TargetLabel(key)))
        if not commit then RefreshTarget(key) end
        return
    end
    if frame and position and position.point then
        local x, y = private.RectToOffsets(left, bottom, width, height, corner, position.point,
            frame:GetScale(), true)
        if commit then
            SaveTarget(key, x, y, true)
            return
        end
        if inLockdown then
            Print(("%s: drag ended by combat, saved where the bar stands."):format(TargetLabel(key)))
        end
        SaveTarget(key, x, y)
    end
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
    dragProfile, dragRecord = AB.db:GetCurrentProfile(), RecordOf(mover.key)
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
    -- A drag can end with no drop when the mover is hidden through an
    -- ancestor (Alt+Z, a cinematic, a loading screen hide UIParent): finish
    -- it as a drop where the mover was, which is where the bar already sits.
    -- The client may or may not stop the move itself; FinishDrag stops it
    -- either way, and a late OnDragStop then finds no active drag.
    mover:SetScript("OnHide", function(self)
        if activeDrag == self then FinishDrag(self) end
    end)
    -- Named and movable: without this, a drag makes it user-placed and the
    -- client saves its point in layout-local.txt. Blizzard's selection frames
    -- set the same (EditModeSystemTemplates.xml, dontSavePosition).
    mover:SetDontSavePosition(true)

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
    if toggleClearedByExit then
        toggleClearedByExit = false
        Print("bar movers off: Edit Mode closed.")
    end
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

--[[ Combat (phase 6, task 6.1; design.md decision 9 and the combat table).

     PLAYER_REGEN_DISABLED fires as combat starts, before lockdown takes
     effect (task 6.2 checks that in game): `/rab move` goes off with one
     line, a drag in progress is committed, and the layer hides. Nothing on a
     bar is called here except through FinishDrag's save, whose apply goes
     through QueueSecure. If lockdown is already on, FinishDrag measures the
     bar, saves that, and the queued apply runs at PLAYER_REGEN_ENABLED, with
     one chat line.

     The watch's own tick (Evaluate: want is false in combat) is the
     fallback and normally runs second, up to 0.1 s later; by then the
     handler has set layerWanted false and the toggle off, so it finds
     nothing to change. Running both is harmless: each acts only on a change.

     After combat the queue runs first (AB:PLAYER_REGEN_ENABLED), then
     OnCombatEnd lets the watch show the layer again if Edit Mode is still
     active. `/rab move` stays off (AF-D15 b's rule that only Edit Mode
     brings the movers back after it was switched off). ]]

local devCombatTiming = false  -- 6.2: `/rab devcombat` toggles it for this session

function private.ToggleDevCombatTiming()
    devCombatTiming = not devCombatTiming
    Print(("dev: combat timing print %s."):format(devCombatTiming and "on" or "off"))
end

function private.OnCombatStart()
    if devCombatTiming then
        Print(("dev: PLAYER_REGEN_DISABLED, InCombatLockdown() = %s"):format(
            _G.tostring(_G.InCombatLockdown())))
    end
    if moveToggle then
        moveToggle = false
        Print("bar movers off: combat started.")
    end
    toggleClearedByExit = false  -- the combat line says it; no second line
    if layerWanted then
        layerWanted = false
        SetLayerShown(false)  -- finishes a drag in progress first
    elseif activeDrag then
        FinishDrag(activeDrag)
    end
end

function private.OnCombatEnd()
    -- The queue has run (AB:PLAYER_REGEN_ENABLED calls this after it). The
    -- watch is still running while Edit Mode is active; one check now
    -- instead of on its next tick.
    if editModeActive and watcher then
        Evaluate()
    end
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
    -- AF-D15 b (owner, 2026-11-25): leaving Edit Mode clears `/rab move`, so
    -- no movers remain once Edit Mode is closed. Cleared here, at exit only:
    -- this one place covers the toggle switched on before Edit Mode and the
    -- one typed while it was open, and inside Edit Mode the toggle keeps
    -- doing what it does outside it. A flag of this file; nothing on a bar.
    -- The chat line is printed by the watch's next tick, not here: this
    -- callback runs inside Blizzard's Edit Mode exit and only sets state.
    if moveToggle then
        moveToggle = false
        toggleClearedByExit = true
    end
    -- One more tick hides the layer (finishing a drag in progress first,
    -- SetLayerShown), then the watch stops itself: neither Edit Mode nor
    -- the toggle needs it.
    StartWatch()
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
--- Mode. Refused in combat; switches itself off when combat starts and when
--- Edit Mode is closed (AF-D15 b, OnEditModeExit).
function private.ToggleMovers()
    if _G.InCombatLockdown() then
        Print("bar movers are not available in combat.")
        return
    end
    moveToggle = not moveToggle
    toggleClearedByExit = false  -- a pending exit notice is stale now
    Print(moveToggle and "bar movers on: the bars cannot be clicked while they show (/rab move again to hide them)."
        or "bar movers off.")
    StartWatch()
end

--[[ Profile changes during a drag (Fable review, phase 5, finding 1).

     The drop must land in the profile the drag started on, or nowhere. AceDB
     fires "OnProfileShutdown" on the bars' root database at the start of
     SetProfile, while the outgoing profile is still active
     (AceDB-3.0.lua:498-502): the drag is committed there, into that profile,
     with no bar method and no apply. CopyProfile, ResetProfile and a profile
     import (ProfileExporter writes the tables, then fires OnProfileChanged
     itself) fire no shutdown, so AB:OnProfileUpdate cancels a drag still
     running, without a write. The guard in FinishDrag (profile name and
     record table) covers anything else. ]]

--- AceDB "OnProfileShutdown" on AB.db (RealUI_ActionBars.lua registers it).
function private.CommitDragOnProfileShutdown()
    if activeDrag then FinishDrag(activeDrag, nil, true) end
end

--- Top of AB:OnProfileUpdate: a drag still running is cancelled, no write;
--- the queued ApplyAllBars, and RefreshTarget for the stance and pet bars,
--- put the bar where the incoming profile says.
function private.CancelDrag()
    local mover = activeDrag
    if not mover then return end
    ReleaseDrag(mover)
    RefreshTarget(mover.key)
end

-- Public, read-only: for RealUI_Dev's free-placement test.
function AB:RectToOffsets(...) return private.RectToOffsets(...) end
-- The drop guard on made-up state: would a drop on `key` be written if the
-- drag had started on `profileName` and `record`? Reads only.
function AB:WouldDropWrite(key, profileName, record)
    return AB.db:GetCurrentProfile() == profileName and RecordOf(key) == record
end
function AB:GetMoverRecord(key) return RecordOf(key) end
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
