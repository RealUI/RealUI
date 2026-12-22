-- Private.lua: the player's private aura anchor row (spec aura-setup-review,
-- task 6.1; AS-D12 a).
--
-- Private auras are never readable from Lua: Blizzard draws them itself into
-- anchors an addon registers with C_UnitAuras.AddPrivateAuraAnchor. This file
-- builds those anchors on the HuD's player frame, as the oUF PrivateAuras
-- element did before 4.3.0 (addon-references/oUF/elements/privateauras.lua),
-- which has left Units/Player.lua.
--
-- What the API asks (wow-ui-source and wow-ui-source-forever,
-- Blizzard_APIDocumentationGenerated/UnitAuraDocumentation.lua and
-- UnitConstantsDocumentation.lua, the same on both clients):
--   * AddPrivateAuraAnchor(args) -> anchorID, RemovePrivateAuraAnchor(anchorID).
--     Neither is marked HasRestrictions, so neither is blocked in combat.
--     `SecretArguments = "AllowedWhenUntainted"`: nothing secret is passed here.
--   * args.parent is any frame ("SimpleFrame"); args.unitToken a unit token;
--     args.auraIndex the 1-based slot; iconInfo places the icon on our frame.
--     The field names are Blizzard's (BuffFrame.lua, BuffFramePrivateAuraAnchorMixin):
--     showCooldownFrame, showCooldownEdge, showCountdownNumbers, showDispelIcon.
--
-- Rules this file keeps:
--   * Player only (Requirement 13.4).
--   * The row is a child of a secure unit frame, so it is built, anchored and
--     retired out of combat only, through RealUI_Auras' queue (Core.lua's
--     Flush calls Private.Refresh). Re-registering the anchors for a new live
--     unit (a vehicle) is an API call on frames that exist, allowed in combat.
--   * Nothing is written onto the host frame. All state is in this file.
--   * Where it shows is one condition in one place: WantedInPlacement.

local AurasAddon = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Auras")
local Private = {}
AurasAddon.Private = Private

-- As the oUF element was set up on the player frame (4.2.x): six anchors of
-- 22, 2 apart, in one line from the frame's lower left. Its strip was 24 high
-- at 10 in and 30 below, and oUF put each icon at the strip's bottom, so the
-- icons started 32 below the frame (review finding 2).
local NUM_ANCHORS = 6
local ICON_SIZE = 22
local SPACING = 2
local OFFSET_X, OFFSET_Y = 10, -32

local row        -- the container frame, a child of the player host
local slots = {} -- slot frames 1..NUM_ANCHORS (each with an .Icon child)
local anchorIDs = {}
local boundUnit  -- the unit token the anchors are registered for, or nil
local boundHost  -- the host the row was built on

--- The placement rule, in one place (task 6.1). "Both placements" until
--- CHECKPOINT O (task 6.4) answers whether the player's HARMFUL row shows a
--- private aura by itself; if it does, this becomes `placement == "corner"`,
--- so the aura is not drawn twice inside RealUI in HuD placement.
-- @param placement "hud" or "corner" (Placement.Get)
local function WantedInPlacement(placement) -- luacheck: ignore 212
    return true -- both placements
end

local function Api()
    local api = _G.C_UnitAuras
    if api and api.AddPrivateAuraAnchor and api.RemovePrivateAuraAnchor then
        return api
    end
end

local function HostInterface()
    local RealUI = _G.RealUI
    return RealUI and RealUI.GetModule and RealUI:GetModule("UnitFrames", true)
end

--- The saved on/off (the Auras page, All rows tab). Default on.
function Private.IsEnabled()
    local db = AurasAddon.db
    return not (db and db.profile.privateAuras == false)
end

local function Unregister()
    local api = Api()
    for i = #anchorIDs, 1, -1 do
        if api then
            _G.pcall(api.RemovePrivateAuraAnchor, anchorIDs[i])
        end
        anchorIDs[i] = nil
    end
    boundUnit = nil
end

local function Register(unit)
    local api = Api()
    if not api then return end
    Unregister()
    for index = 1, NUM_ANCHORS do
        local slot = slots[index]
        local ok, anchorID = _G.pcall(api.AddPrivateAuraAnchor, {
            unitToken = unit,
            auraIndex = index,
            parent = slot,
            showCooldownFrame = true,
            showCooldownEdge = false,
            showCountdownNumbers = true,
            showDispelIcon = false,
            isContainer = false,
            iconInfo = {
                iconWidth = ICON_SIZE,
                iconHeight = ICON_SIZE,
                iconAnchor = {
                    point = "CENTER",
                    relativeTo = slot.Icon,
                    relativePoint = "CENTER",
                    offsetX = 0,
                    offsetY = 0,
                },
            },
        })
        if ok and anchorID then
            anchorIDs[#anchorIDs + 1] = anchorID
        end
    end
    boundUnit = unit
end

-- Build the row on `host` once (out of combat, from Refresh).
local function Build(host)
    if row and boundHost == host then return end
    if row then
        -- The anchors are on the old slots: take them off, so Refresh
        -- registers on the new ones even for the same unit (review finding 3).
        Unregister()
        row:Hide()
    end
    row = _G.CreateFrame("Frame", nil, host)
    row:SetSize(NUM_ANCHORS * (ICON_SIZE + SPACING) - SPACING, ICON_SIZE)
    row:SetPoint("TOPLEFT", host, "BOTTOMLEFT", OFFSET_X, OFFSET_Y)
    for index = 1, NUM_ANCHORS do
        local slot = _G.CreateFrame("Frame", nil, row)
        slot:SetSize(ICON_SIZE, ICON_SIZE)
        slot:SetPoint("TOPLEFT", row, "TOPLEFT", (index - 1) * (ICON_SIZE + SPACING), 0)
        local icon = _G.CreateFrame("Frame", nil, slot)
        icon:SetAllPoints()
        slot.Icon = icon
        slots[index] = slot
    end
    boundHost = host
end

--- Whether the row is to be shown now.
function Private.IsWanted()
    if not (Api() and AurasAddon:IsActive() and Private.IsEnabled()) then return false end
    local Placement = AurasAddon.Placement
    return WantedInPlacement(Placement and Placement.Get())
end

--- Build, register, or retire the row as IsWanted says. Out of combat only:
--- returns false in combat without touching anything (Core.lua queues).
function Private.Refresh()
    if _G.InCombatLockdown() then return false end
    local UnitFrames = HostInterface()
    local hosts = Private.IsWanted() and UnitFrames and UnitFrames:GetAuraHosts("player")
    local host = hosts and hosts[1]
    if not host then
        Unregister()
        if row then row:Hide() end
        return true
    end
    Build(host)
    row:Show()
    local unit = UnitFrames:GetLiveUnit(host) or "player"
    if boundUnit ~= unit then
        Register(unit)
    end
    return true
end

--- The player frame was updated by oUF (REALUI_UNITFRAME_UPDATED): follow
--- its live unit ("vehicle" while in a vehicle with a vehicle UI). An API
--- call on existing frames; runs in combat too.
function Private.OnHostUpdated(host)
    if not (row and host == boundHost and boundUnit) then return end
    local UnitFrames = HostInterface()
    local unit = UnitFrames and UnitFrames:GetLiveUnit(host)
    if _G.type(unit) == "string" and unit ~= boundUnit then
        Register(unit)
    end
end

--- For tests and /dump: the row's state.
function Private.GetState()
    return {
        built = row ~= nil,
        shown = row ~= nil and row:IsShown() or false,
        anchors = #anchorIDs,
        unit = boundUnit,
    }
end
