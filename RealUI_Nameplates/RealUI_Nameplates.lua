local _, private = ...

-- Clean-room nameplate addon. Safety rules (Aurora Blizzard_NamePlates + oUF-14 findings):
-- hooksecurefunc only, IsForbidden before touching Blizzard frames, no SetAttribute,
-- pcall around any plate/aura read that feeds arithmetic (secret values in BGs / rated PvP).

local NP = _G.LibStub("AceAddon-3.0"):NewAddon("RealUI_Nameplates", "AceEvent-3.0")
private.NP = NP

--[[ Safety helpers ]]--

-- pcall-guarded forbidden check: secure-env frames can throw on IsForbidden itself
-- (LibStrataFix incident).
function private.IsAccessible(frame)
    if not frame then return false end
    local ok, forbidden = _G.pcall(frame.IsForbidden, frame)
    return ok and not forbidden
end

-- Run fn in pcall; returns its results on success, nil on error (secret value hit).
function private.Safe(fn, ...)
    local ok, a, b, c, d = _G.pcall(fn, ...)
    if ok then return a, b, c, d end
end

-- Like Safe, but returns whether the call succeeded (for APIs that return nothing).
function private.Try(fn, ...)
    return (_G.pcall(fn, ...))
end

-- B195: engine pixel rounding for a frame, its regions and its children, the
-- way 12.1.5's own nameplates do it (in place of PixelUtil.Set*). Keeps the
-- 1px borders on whole pixels as the plate follows its base. The setter is a
-- protected function: harmless on our own plates, guarded for the aura
-- engine's buttons.
function private.RoundToPixels(frame)
    local PixelUtil = _G.PixelUtil
    if frame and frame.SetRoundLayoutToNearestPixel and PixelUtil and PixelUtil.SetRoundLayoutToNearestPixelRecursively then
        private.Try(PixelUtil.SetRoundLayoutToNearestPixelRecursively, frame, true)
    end
end

-- Truth-test fn's result without throwing. Secret BOOLEANS throw on truth
-- tests (unlike secret strings/numbers), so any condition built on combat-API
-- booleans goes through here. B58: the result is resolved via SafeBool
-- (canaccessvalue) instead of a bare truth test — a pcall-caught throw still
-- writes a taint.log entry, and these guards were producing thousands per
-- session. The pcall stays only to isolate real errors from fn itself.
function private.SafeTest(fn, ...)
    local ok, result = _G.pcall(fn, ...)
    return ok and private.SafeBool(result) == true
end

-- True when value exists and is plain (non-secret). canaccessvalue never
-- throws and never logs, unlike arithmetic-in-pcall probing (B58).
function private.Accessible(value)
    if value == nil then return false end
    if _G.canaccessvalue then return _G.canaccessvalue(value) end
    return true -- pre-secret client: nothing is secret
end

--[[ C_Secrets predicates — the API family RealUI_Tooltips and Aurora already use.
     They answer "would this read come back secret?" BEFORE the read, so the
     plain path or the fallback is chosen up front: no throw, no pcall, and no
     taint.log entry (a pcall-caught secret throw still writes one, B58). Each
     returns a plain boolean. A client without the API has no secrets. ]]--
local C_Secrets = _G.C_Secrets

function private.IsIdentitySecret(unit)
    return C_Secrets and C_Secrets.ShouldUnitIdentityBeSecret
        and C_Secrets.ShouldUnitIdentityBeSecret(unit) or false
end

function private.IsThreatSecret(unit)
    return C_Secrets and C_Secrets.ShouldUnitThreatStateBeSecret
        and C_Secrets.ShouldUnitThreatStateBeSecret("player", unit) or false
end

-- UnitIsUnit behind CanCompareUnitTokens, as RealUI_Tooltips does. Returns
-- true/false, or nil when the game will not say (comparison not permitted, or
-- the answer is secret) — callers decide what "unknown" means for them.
function private.IsSameUnit(unit1, unit2)
    if C_Secrets and C_Secrets.CanCompareUnitTokens
        and not C_Secrets.CanCompareUnitTokens(unit1, unit2) then
        return nil
    end
    return private.SafeBool(_G.UnitIsUnit(unit1, unit2))
end

-- True only when there is a target and this unit is known to be it.
function private.IsTarget(unit)
    return _G.UnitExists("target") and private.IsSameUnit(unit, "target") == true
end

-- Resolve a possibly-secret boolean to plain true/false, or nil if inaccessible.
function private.SafeBool(value)
    if value == nil then return nil end
    if _G.canaccessvalue then
        if _G.canaccessvalue(value) then
            return value and true or false
        end
        return nil
    end
    local ok, result = _G.pcall(function() return value and true or false end)
    if ok then return result end
end

--[[ Element registry ]]--

local elements = {}
private.elements = elements

-- Element contract: { Create(plate), Attach(plate, unit), Detach(plate) [, OnTick(plate, elapsed)] }
function private.AddElement(name, element)
    elements[name] = element
end

local function ForEachElement(method, plate, ...)
    for _, element in _G.next, elements do
        if element[method] then element[method](plate, ...) end
    end
end

--[[ Plate pool ]]--

local platePool = {}
local activeByUnit = {}   -- unit token -> plate
local activeByBase = {}   -- Blizzard base frame -> plate, or FILTERED marker
local filteredUnits = {}  -- unit token -> base frame (visibility-filtered, no plate)
local FILTERED = "filtered"
private.activeByUnit = activeByUnit

local plateCount = 0
local function CreatePlate()
    plateCount = plateCount + 1
    local plate = _G.CreateFrame("Frame", "RealUI_NP_Plate"..plateCount, _G.UIParent)
    plate:Hide()
    plate.elements = {}
    plate.state = {}
    ForEachElement("Create", plate)
    private.RoundToPixels(plate)
    return plate
end

local function AcquirePlate()
    local plate = _G.next(platePool)
    if plate then
        platePool[plate] = nil
    else
        plate = CreatePlate()
    end
    return plate
end

--[[ Blizzard UnitFrame suppression ]]--

local suppressedUnitFrames = {}
local function OnUnitFrameShow(unitFrame)
    if not private.IsAccessible(unitFrame) then return end
    local parent = private.Safe(unitFrame.GetParent, unitFrame)
    if parent and activeByBase[parent] then
        unitFrame:Hide()
    end
end

local function SuppressUnitFrame(base)
    local unitFrame = base.UnitFrame
    if not private.IsAccessible(unitFrame) then return end
    unitFrame:Hide()
    if not suppressedUnitFrames[unitFrame] then
        suppressedUnitFrames[unitFrame] = true
        _G.hooksecurefunc(unitFrame, "Show", OnUnitFrameShow)
    end
end

--[[ B391: the soft-target icon and the widget bars ]]--
-- Blizzard's SoftTargetFrame (soft-target / interact icon) and WidgetContainer
-- (widget bars under a plate) are children of the UnitFrame we hide. While we
-- own a plate they move onto the base, the way oUF does, with Blizzard's own
-- anchors (base top, base bottom). Blizzard pools its unit frames apart from
-- the bases (NamePlateBaseMixin:AcquireUnitFrame), so they must go back on
-- detach: the next user of that unit frame may be a widgets-only plate (B159),
-- the personal plate or Blizzard after we stand down. Only SetParent; no key
-- is written on Blizzard's frames, and nothing touches the widgets.
local borrowedFrom = _G.setmetatable({}, { __mode = "k" })  -- base -> unitFrame
local UNIT_FRAME_CHILDREN = { "SoftTargetFrame", "WidgetContainer" }

local function ReturnChildren(base)
    local unitFrame = borrowedFrom[base]
    if not unitFrame then return end
    borrowedFrom[base] = nil
    if not private.IsAccessible(unitFrame) then return end
    for _, key in _G.ipairs(UNIT_FRAME_CHILDREN) do
        local child = unitFrame[key]
        if private.IsAccessible(child) and private.Safe(child.GetParent, child) == base then
            private.Try(child.SetParent, child, unitFrame)
        end
    end
end

local function BorrowChildren(base)
    local unitFrame = base.UnitFrame
    if borrowedFrom[base] and borrowedFrom[base] ~= unitFrame then
        ReturnChildren(base)  -- stale record: give the old unit frame its children first
    end
    if not private.IsAccessible(unitFrame) then return end

    local softTarget = unitFrame.SoftTargetFrame
    if private.IsAccessible(softTarget) then
        -- No scripts; the icon texture is shown and hidden by the driver.
        private.Try(softTarget.SetParent, softTarget, base)
    end

    -- The container is a layout frame (OnShow runs Layout) and its model
    -- scenes size themselves to the effective scale: move it only when
    -- neither can change, so no Blizzard handler runs in our execution. Its
    -- unit frame is shown here (we hide it after this), and a unit frame that
    -- once served a loot object keeps SetScale(0.75).
    local widgets = unitFrame.WidgetContainer
    if private.IsAccessible(widgets) then
        local frameShown = private.SafeBool(private.Safe(unitFrame.IsShown, unitFrame))
        local widgetsShown = private.SafeBool(private.Safe(widgets.IsShown, widgets))
        local frameScale = private.Safe(unitFrame.GetEffectiveScale, unitFrame)
        local baseScale = private.Safe(base.GetEffectiveScale, base)
        if (frameShown == true or widgetsShown == false)
            and private.Accessible(frameScale) and private.Accessible(baseScale)
            and frameScale == baseScale then
            private.Try(widgets.SetParent, widgets, base)
        end
    end

    borrowedFrom[base] = unitFrame
end

--[[ Design selection and visibility filter ]]--

local function SelectDesign(unit)
    if _G.UnitCanAttack("player", unit) then
        return "enemy"
    end
    return "friendly"
end

local function PassesVisibility(unit, design)
    if design == "enemy" then return true end
    local db = NP.db.profile.friendly
    if not db.showInInstances then
        local inInstance = _G.IsInInstance()
        if inInstance then return false end
    end
    return true
end

--[[ Attach / detach ]]--

local function AttachPlate(unit)
    if activeByUnit[unit] then return end
    if private.IsSameUnit(unit, "player") then return end  -- personal resource display: out of scope

    local base = _G.C_NamePlate.GetNamePlateForUnit(unit)
    if not private.IsAccessible(base) then return end
    ReturnChildren(base)  -- B391: a borrow that never got a plate (no-op otherwise)

    -- Widgets-only units (clickable objects with a charge or progress bar):
    -- Blizzard's plate is nothing but the WidgetContainer, which lives on the
    -- UnitFrame, so suppressing it hid the bar and left only our name. Leave
    -- the plate to Blizzard. A base recycled from a suppressed unit stays
    -- hidden until shown, and the Show hook only re-hides bases we own.
    if _G.UnitNameplateShowsWidgetsOnly
        and private.SafeTest(_G.UnitNameplateShowsWidgetsOnly, unit) then
        if private.IsAccessible(base.UnitFrame) then
            base.UnitFrame:Show()
        end
        return
    end

    local design = SelectDesign(unit)
    if not PassesVisibility(unit, design) then
        -- Blizzard art stays suppressed; we render nothing for filtered units.
        SuppressUnitFrame(base)
        activeByBase[base] = FILTERED
        filteredUnits[unit] = base
        return
    end

    -- B391: before the hide, so the children never change visibility.
    BorrowChildren(base)
    SuppressUnitFrame(base)

    local plate = AcquirePlate()
    plate.unit = unit
    plate.base = base
    plate.design = design
    _G.wipe(plate.state)

    plate:SetParent(base)  -- inherits Blizzard's occlusion alpha (nameplateOccludedAlphaMult)
    plate:ClearAllPoints()
    plate:SetPoint("CENTER", base, "CENTER", 0, 0)
    local health = NP.db.profile.enemy.health
    plate:SetSize(health.width, health.height)

    activeByUnit[unit] = plate
    activeByBase[base] = plate

    ForEachElement("Attach", plate, unit)
    NP:UpdatePlateAlpha(plate)
    plate:Show()
    NP:StartTicker()
end

local function DetachPlate(unit)
    local filteredBase = filteredUnits[unit]
    if filteredBase then
        filteredUnits[unit] = nil
        activeByBase[filteredBase] = nil
    end

    local plate = activeByUnit[unit]
    activeByUnit[unit] = nil
    if not plate then return end

    activeByBase[plate.base] = nil
    ReturnChildren(plate.base)  -- B391: first, so an element error cannot strand them
    ForEachElement("Detach", plate)
    plate:Hide()
    plate:ClearAllPoints()
    plate:SetParent(_G.UIParent)
    plate.unit, plate.base, plate.design = nil, nil, nil
    platePool[plate] = true

    if not _G.next(activeByUnit) then NP:StopTicker() end
end

--[[ Alpha state machine ]]--
-- Occlusion comes free from the parent chain; we multiply our own states on top.

local rangeChecker
local function UpdateRangeChecker()
    local lrc = _G.LibStub and _G.LibStub("LibRangeCheck-3.0", true)
    if lrc then
        rangeChecker = lrc:GetHarmMaxChecker(40)
    end
end

function NP:UpdatePlateAlpha(plate)
    local unit = plate.unit
    if not unit then return end
    local db = self.db.profile.alpha

    -- The current target is always full alpha — no combat/range/target dimming
    -- (beta feedback: target plates stayed dimmed until combat started).
    -- nil = the game will not say whether this is the target; such a plate is
    -- neither promoted nor dimmed for it.
    local hasTarget = _G.UnitExists("target")
    local isTarget = hasTarget and private.IsSameUnit(unit, "target")
    if isTarget then
        plate:SetAlpha(1)
        return
    end

    local alpha = 1

    if plate.design == "enemy" then
        -- Combat/range results can be secret booleans; failed tests leave alpha as-is.
        if private.SafeTest(function() return not _G.UnitAffectingCombat(unit) end) then
            alpha = alpha * db.noCombat
        end
        if rangeChecker and private.SafeTest(function() return not rangeChecker(unit) end) then
            alpha = alpha * db.outOfRange
        end
    end
    if hasTarget and isTarget == false then
        alpha = alpha * db.notTarget
    end
    if plate.state.casting then
        -- Reaching here means this plate is not known to be the target.
        alpha = _G.math.max(alpha, db.casting * (isTarget == false and db.notTarget or 1))
    end

    plate:SetAlpha(alpha)
end

local function UpdateAllAlphas()
    for _, plate in _G.next, activeByUnit do
        NP:UpdatePlateAlpha(plate)
    end
end

--[[ Aura secrecy (B58) — NOT the same thing as combat.

     This used to be driven off PLAYER_REGEN_ENABLED/DISABLED on the assumption that
     "health values stop being secret when combat drops". Measured 2026-08-30, that is
     false: in a Timewalking dungeon secrecy stayed on through a combat-end edge and for
     the next 29 seconds out of combat; in a party instance it lagged combat exit by 0.6s;
     and it switched ON with no combat edge at all. It also LEADS combat entry by up to
     2.5s. Outdoors it happens to track combat closely, which is why the wrong trigger
     shipped — the failure only shows where the feature matters.

     Consequence of the old trigger: OnCombatChanged fired at the combat edge, found the
     values still secret, and nothing re-checked afterwards — so the health-percent text
     stayed blank for the rest of the window unless an unrelated UNIT_HEALTH event
     happened to re-enter it.

     C_Secrets.ShouldAurasBeSecret is the actual query. There is no event for it, so it is
     polled on the existing slow tick and re-checked on combat edges (free, and catches
     the tight outdoor case without waiting for the next tick). ]]--

local aurasAreSecret = false

local function RefreshSecrecy()
    local secret = false
    if _G.C_Secrets and _G.C_Secrets.ShouldAurasBeSecret then
        local ok, value = _G.pcall(_G.C_Secrets.ShouldAurasBeSecret)
        secret = (ok and value) and true or false
    end
    if secret == aurasAreSecret then return end

    aurasAreSecret = secret
    for _, plate in _G.next, activeByUnit do
        ForEachElement("OnSecrecyChanged", plate)
    end
end

--[[ Shared ticker: 0.1s for aura countdowns, every 3rd tick for range/alpha ]]--

local tickCounter = 0
function NP:StartTicker()
    if self.ticker then return end
    self.ticker = _G.C_Timer.NewTicker(0.1, function()
        tickCounter = tickCounter + 1
        local doSlow = (tickCounter % 3 == 0)
        if doSlow then RefreshSecrecy() end
        for _, plate in _G.next, activeByUnit do
            ForEachElement("OnTick", plate, doSlow)
        end
        if doSlow then UpdateAllAlphas() end
    end)
end

function NP:StopTicker()
    if self.ticker then
        self.ticker:Cancel()
        self.ticker = nil
    end
end

--[[ Event routing ]]--

local unitEvents = {}   -- event -> element method name
function private.RegisterUnitEvent(event, method)
    unitEvents[event] = method
    NP:RegisterEvent(event, "OnUnitEvent")
end

function NP:OnUnitEvent(event, unit, ...)
    local plate = unit and activeByUnit[unit]
    if not plate then return end
    local method = unitEvents[event]
    for _, element in _G.next, elements do
        if element[method] then element[method](plate, event, ...) end
    end
    self:UpdatePlateAlpha(plate)
end

function NP:NAME_PLATE_UNIT_ADDED(_, unit)
    AttachPlate(unit)
end

function NP:NAME_PLATE_UNIT_REMOVED(_, unit)
    DetachPlate(unit)
end

function NP:PLAYER_TARGET_CHANGED()
    UpdateAllAlphas()
    for _, plate in _G.next, activeByUnit do
        ForEachElement("OnTargetChanged", plate)
    end
end

function NP:RAID_TARGET_UPDATE()
    for _, plate in _G.next, activeByUnit do
        ForEachElement("OnRaidTargetUpdate", plate)
    end
end

local function CombatChanged()
    UpdateAllAlphas()
    -- Secrecy usually moves near a combat edge even though it does not track it (see
    -- RefreshSecrecy): checking here costs nothing and avoids waiting up to 0.3s for the
    -- next slow tick. It fires OnSecrecyChanged itself only if the value actually moved.
    RefreshSecrecy()
    for _, plate in _G.next, activeByUnit do
        ForEachElement("OnCombatChanged", plate)
    end
end

--[[ Lifecycle ]]--

function NP:OnInitialize()
    self.db = _G.LibStub("AceDB-3.0"):New("RealUI_NameplatesDB", private.defaults, true)
end

-- Never fight another nameplate addon over the plates: stand down when one is
-- loaded (Platynator since 2026-08; B246 added the rest on tester request).
-- Folder names; they are OptionalDeps in the TOC so they load first.
local OTHER_NAMEPLATE_ADDONS = {
    { addon = "Platynator", title = "Platynator" },
    { addon = "Plater", title = "Plater" },
    { addon = "Kui_Nameplates", title = "KuiNameplates" },
    { addon = "TidyPlates_ThreatPlates", title = "Threat Plates" },
}

function NP:OnEnable()
    for _, other in _G.ipairs(OTHER_NAMEPLATE_ADDONS) do
        if _G.C_AddOns.IsAddOnLoaded(other.addon) then
            _G.print(("|cff30d0ffRealUI Nameplates|r: disabled — %s is handling nameplates."):format(other.title))
            self:Disable()
            return
        end
    end

    UpdateRangeChecker()

    self:RegisterEvent("NAME_PLATE_UNIT_ADDED")
    self:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
    self:RegisterEvent("PLAYER_TARGET_CHANGED")
    self:RegisterEvent("RAID_TARGET_UPDATE")
    self:RegisterEvent("PLAYER_REGEN_ENABLED", CombatChanged)
    self:RegisterEvent("PLAYER_REGEN_DISABLED", CombatChanged)
    self:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED", UpdateRangeChecker)

    for _, element in _G.next, elements do
        if element.OnEnable then element.OnEnable() end
    end

    -- Late-load catch-up for plates that already exist.
    for _, base in _G.next, _G.C_NamePlate.GetNamePlates() do
        local unit = private.IsAccessible(base) and base.namePlateUnitToken
        if unit then AttachPlate(unit) end
    end
end

function NP:OnDisable()
    self:StopTicker()
    for unit in _G.next, activeByUnit do
        DetachPlate(unit)
    end
end

--[[ Slash ]]--

_G.SLASH_REALUINAMEPLATES1 = "/rnp"
_G.SLASH_REALUINAMEPLATES2 = "/realuinameplates"
_G.SlashCmdList.REALUINAMEPLATES = function()
    if private.OpenConfig then
        private.OpenConfig()
    else
        _G.print("|cff30d0ffRealUI Nameplates|r: config requires AceConfig (load RealUI_Config or any Ace3 config addon).")
    end
end
