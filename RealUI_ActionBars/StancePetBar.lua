local _, private = ...
local AB = private.AB
local L = private.L

--[[ Stance + pet bars: rather than reimplementing the (fiddly, secure) stance
     and pet button behavior, adopt Blizzard's own StanceButton1..N and
     PetActionButton1..10 into RealUI-owned secure holder frames — their click
     handling stays Blizzard-secure, we own position, layout, and visibility.
     Fixes the stray vertical Blizzard stance bar (EditMode layout) by making
     it horizontal at the RealUI position. ]]--

local stanceBar, petBar

-- B239 phase 5: the holders for Movers.lua (nil until built).
function private.GetStanceBar() return stanceBar end
function private.GetPetBar() return petBar end

-- The stance/pet movers follow every rebuild: enable, forms gained or lost
-- (UPDATE_SHAPESHIFT_FORMS rebuilds the stance bar alone), the relayout
-- hooks below. Insecure frames only (Movers.lua RefreshMovers).
local function RefreshMovers()
    if private.RefreshMovers then private.RefreshMovers() end
end

local function AdoptButtons(holder, buttonPrefix, kind, count, size, padding, growH, growV)
    local dirH = (growH == "LEFT") and -1 or 1
    local vertical = (growV ~= nil)
    -- Same box model as Bar.lua (B28): the skin draws a 1px border OUTSIDE the
    -- button frame, so db.padding is the visible gap between borders and both
    -- neighbours' borders sit between the frames.
    local gap = padding + private.BUTTON_BORDER * 2
    local shown = 0
    for i = 1, count do
        local button = _G[buttonPrefix .. i]
        if button then
            shown = shown + 1
            _G.pcall(button.SetParent, button, holder)
            button:ClearAllPoints()
            button:SetSize(size, size)
            if vertical then
                button:SetPoint("TOP", holder, "TOP", 0, -((i - 1) * (size + gap)))
            else
                button:SetPoint(dirH == 1 and "LEFT" or "RIGHT", holder,
                    dirH == 1 and "LEFT" or "RIGHT",
                    (i - 1) * (size + gap) * dirH, 0)
            end
            -- Blizzard's own buttons: nothing else skins them (see Skin.lua).
            -- After the resize, so the size-derived resets land on final sizes.
            if private.SkinAdoptedButton then
                private.SkinAdoptedButton(button, kind)
            end
        end
    end
    if vertical then
        holder:SetSize(size, _G.math.max(1, shown * (size + gap) - gap))
    else
        holder:SetSize(_G.math.max(1, shown * (size + gap) - gap), size)
    end
    if private.ReSkinAdoptedBar then
        private.ReSkinAdoptedBar(kind)
    end
end

local function EnsureHolder(name)
    local holder = _G.CreateFrame("Frame", name, _G.UIParent, "SecureHandlerStateTemplate")
    private.SetupVisibility(holder)
    return holder
end

--[[ B313: the stance bar's dock, "row" (the shipped row), "left" or "right"
     (a column beside the centre bars, private.STANCE_DOCKS in Defaults.lua).
     Any other stored value reads as "row". ]]--
function private.GetStanceDock(db)
    db = db or AB.dbStanceBar.profile
    local dock = db.dock
    if dock == "left" or dock == "right" then return dock end
    return "row"
end

--- The corner of the stance bar its saved point anchors (the movers read it
--- too): a column hangs from its bottom inner corner and grows up; the row
--- grows from its top corner, as Bar.lua does (LEFT growth: top-right).
function private.GetStanceCorner(db)
    db = db or AB.dbStanceBar.profile
    local dockInfo = private.STANCE_DOCKS[private.GetStanceDock(db)]
    if dockInfo.corner then return dockInfo.corner end
    return (db.growHorizontal == "LEFT") and "TOPRIGHT" or "TOPLEFT"
end

--- B313: put the stance bar on a dock, at that dock's default spot (a drag
--- afterwards keeps the dock). Active bars profile only; plain data, the
--- rebuild is queued (out of combat). Returns true, or false for an unknown
--- dock.
function private.SetStanceDock(dock)
    local dockInfo = private.STANCE_DOCKS[dock]
    if not dockInfo then return false end
    local db = AB.dbStanceBar.profile
    db.dock = dock
    db.position.point, db.position.x, db.position.y = dockInfo.point, dockInfo.x, dockInfo.y
    if AB:IsEnabled() then
        private.NoteDeferredInCombat("stance", L["Combat_Bar"]:format(L["Bars_Stance"]))
        private.QueueSecure(private.BuildStancePetBars)
    end
    return true
end

--[[ B313: a column on its dock's own spot stands beside the centre bars,
     wherever the layout (or Free) puts them: its bottom inner corner on the
     lowest enabled centre bar's bottom outer corner, 13 off its edge, as the
     row stands 13 off the bars. The layout pass names that bar
     (Integration.lua, SetLowestCentreBar) and re-places the column after the
     bars are applied, so it moves only in that queued pass, out of combat.
     The fixed STANCE_DOCKS point is the fallback (before the first pass, or
     with no centre bar enabled). A dragged column (its saved point no longer
     the dock's) stays where it was dropped; Reset position brings it back. ]]--
local STANCE_BAR_GAP = 13
local lowestCentreBar
function private.SetLowestCentreBar(id)
    lowestCentreBar = id
end

local function IsOnDockSpot(position, dockInfo)
    return position.point == dockInfo.point
        and _G.math.abs((position.x or 0) - dockInfo.x) < 0.01
        and _G.math.abs((position.y or 0) - dockInfo.y) < 0.01
end

--- The bar a column hangs from, the bar's corner and the x offset; nil for
--- the row, a dragged column, or no centre bar to stand by.
local function GetColumnAnchor(db)
    local dock = private.GetStanceDock(db)
    if dock == "row" then return nil end
    if not IsOnDockSpot(db.position, private.STANCE_DOCKS[dock]) then return nil end
    local bar = lowestCentreBar and AB.bars[lowestCentreBar]
    if not bar then return nil end
    if dock == "left" then
        return bar, "BOTTOMLEFT", -STANCE_BAR_GAP
    end
    return bar, "BOTTOMRIGHT", STANCE_BAR_GAP
end

local function PlaceStanceBar(db)
    stanceBar:ClearAllPoints()
    local corner = private.GetStanceCorner(db)
    local bar, barCorner, x = GetColumnAnchor(db)
    if bar then
        stanceBar:SetPoint(corner, bar, barCorner, x, 0)
    else
        stanceBar:SetPoint(corner, _G.UIParent, db.position.point,
            db.position.x, db.position.y)
    end
end

--- Re-place the stance bar without rebuilding it: the layout pass calls this
--- after the bars are applied. Out of combat only.
function private.PlaceStanceBar()
    if not stanceBar or _G.InCombatLockdown() then return end
    local db = AB.dbStanceBar.profile
    if not db.enabled then return end
    PlaceStanceBar(db)
    private.ApplyExtraButtons()
end

--[[ B313 follow-up: a column that hangs from a centre bar moves with that
     bar by its anchor, but a change to the bar alone (a Free drop or X/Y
     edit, Reset, size, buttons, scale; ActionBars.lua RefreshBar) never
     re-pointed the stance bar. So the extra action button kept the offset
     measured against the old spot, and the raid block (Raid.lua re-decides
     its side from the stance bar's SetPoint and SetSize hooks) kept its side
     until the next layout pass. This re-points the column on the bar it
     hangs from, the same SetPoint as the layout pass makes, and re-measures
     the extra action button (PlaceStanceBar). The row and a dragged column
     hang from no bar and are left alone. Out of combat only: PlaceStanceBar
     refuses in lockdown, and its callers run queued (QueueSecure). ]]--
function private.ReplaceStanceColumn()
    if not stanceBar then return end
    local db = AB.dbStanceBar.profile
    if not db.enabled or not GetColumnAnchor(db) then return end
    private.PlaceStanceBar()
end

--- B313: the stance bar while it stands as the left column beside a centre
--- bar (on its dock spot, with forms to show); nil otherwise. The extra
--- action button keeps clear of it (ActionBars.lua ApplyExtraButtons).
function private.GetLeftStanceColumn()
    if not stanceBar then return nil end
    local db = AB.dbStanceBar.profile
    if not db.enabled or (_G.GetNumShapeshiftForms() or 0) == 0 then return nil end
    if private.GetStanceDock(db) ~= "left" or not GetColumnAnchor(db) then return nil end
    return stanceBar
end

--- B350: the stance bar while it stands as the right column beside a centre
--- bar (on its dock spot, with forms to show); nil otherwise. Bar 6 on its
--- automatic spot steps past it (Integration.lua StepNagaPastStance).
function private.GetRightStanceColumn()
    if not stanceBar then return nil end
    local db = AB.dbStanceBar.profile
    if not db.enabled or (_G.GetNumShapeshiftForms() or 0) == 0 then return nil end
    if private.GetStanceDock(db) ~= "right" or not GetColumnAnchor(db) then return nil end
    return stanceBar
end

-- B350: bar 6 follows the column after every rebuild (Integration.lua).
local function StepNaga()
    if private.StepNagaPastStance then private.StepNagaPastStance() end
end

function AB:GetStanceDock() return private.GetStanceDock() end
function AB:SetStanceDock(dock) return private.SetStanceDock(dock) end

function private.BuildStanceBar()
    local db = AB.dbStanceBar.profile
    if not db.enabled then
        if stanceBar then
            _G.UnregisterStateDriver(stanceBar, "vis")
            stanceBar:Hide()
        end
        RefreshMovers()
        private.ApplyExtraButtons()
        StepNaga()
        return
    end

    stanceBar = stanceBar or EnsureHolder("RealUI_AB_Stance")
    stanceBar._ruiConfig = db
    stanceBar._ruiAlpha = 1
    PlaceStanceBar(db)

    -- A column (B313) takes the pet bar's vertical path; the row passes no
    -- vertical flag, as it always has.
    local column = (private.GetStanceDock(db) ~= "row") and "DOWN" or nil
    local numForms = _G.GetNumShapeshiftForms() or 0
    AdoptButtons(stanceBar, "StanceButton", "Stance", _G.math.max(numForms, 1),
        db.buttonSize, db.padding, db.growHorizontal, column)

    if numForms > 0 then
        private.ApplyVisibility(stanceBar, db.visibility)
    else
        _G.UnregisterStateDriver(stanceBar, "vis")
        stanceBar:Hide()
    end
    RefreshMovers()
    -- B313: the column's size or dock may have changed (forms, options).
    private.ApplyExtraButtons()
    StepNaga()
end

function private.BuildPetBar()
    local db = AB.dbPetBar.profile
    if not db.enabled then
        if petBar then
            _G.UnregisterStateDriver(petBar, "vis")
            petBar:Hide()
        end
        RefreshMovers()
        return
    end

    petBar = petBar or EnsureHolder("RealUI_AB_Pet")
    petBar._ruiConfig = db
    petBar._ruiAlpha = 1
    petBar:ClearAllPoints()
    petBar:SetPoint("TOPLEFT", _G.UIParent, db.position.point,
        db.position.x, db.position.y)

    -- Vertical column (the shipped RealUI look: rows = 10).
    AdoptButtons(petBar, "PetActionButton", "Pet", 10, db.buttonSize, db.padding, nil, "DOWN")
    private.ApplyVisibility(petBar, db.visibility)
    RefreshMovers()
end

local layoutHooksInstalled
local function InstallRelayoutHooks()
    -- Blizzard's parked bar containers still run their own layout code on
    -- events and re-anchor/re-size the buttons we adopted; re-adopt whenever
    -- that happens.
    if layoutHooksInstalled then return end
    layoutHooksInstalled = true
    for frameName, rebuild in _G.next, {
        StanceBar = private.BuildStanceBar,
        PetActionBar = private.BuildPetBar,
    } do
        local frame = _G[frameName]
        if frame then
            for _, method in _G.ipairs({ "Layout", "UpdateGridLayout" }) do
                if _G.type(frame[method]) == "function" then
                    _G.hooksecurefunc(frame, method, function()
                        private.QueueSecure(rebuild)
                    end)
                end
            end
        end
    end
end

function private.BuildStancePetBars()
    private.BuildStanceBar()
    private.BuildPetBar()
    InstallRelayoutHooks()
end
