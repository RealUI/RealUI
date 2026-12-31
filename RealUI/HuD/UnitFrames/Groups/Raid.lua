local _, private = ...

-- Libs --
local oUF = private.oUF

-- RealUI --
local RealUI = private.RealUI
local UnitFrames = RealUI:GetModule("UnitFrames")
local FramePoint = RealUI:GetModule("FramePoint")

--[[ The group link (spec layout-blueprint, group 5). The whole anchor chain of
     the raid and party blocks is in this file:

       RealUI_AB_LayoutBand  (RealUI_ActionBars; moved only in its own queued
           |                  layout pass, out of combat)
       RealUIGroupLink       covers the band, or FALLBACK_BAND when there is none
           |                  (UpdateGroupLink)
       mover (FramePoint)    one per anchor; the default from GROUP_DEFAULTS or
           |                  the drag saved for the current layout
       RealUIRaidAnchor / RealUIPartyAnchor   CENTER on the mover
           |
       RealUIRaid / RealUIParty   the secure headers; BOTTOM on BOTTOM when the
                                  block is linked, TOPLEFT on TOPLEFT otherwise
                                  (AnchorHeaders)

     Every SetPoint, ClearAllPoints, SetSize, Show and Hide on a frame of the
     chain runs through QueueSecure (FramePoint's movers through the queue they
     were registered with). In combat the client refuses those calls without
     an error (task 3.1), so nothing here is tried in combat: the change waits
     for PLAYER_REGEN_ENABLED. The band moves the chain by itself; a bar layout
     change needs no call on this side (Requirement 2.2).

     Centring (LB-D2 b): the header hangs BOTTOM on the anchor's BOTTOM, and
     the anchor's BOTTOM is 4 above the band's lower edge. The secure header
     sizes itself to its buttons on every roster change, in combat too, so the
     block stays centred on the band and grows up by itself. No code here
     centres it. ]]

-- The link frame. Created at load, also when Grid2 is loaded or the raid
-- frames are off (design.md, "Error handling"), so FramePoint's "bars" anchor
-- always resolves. Plain frame, child of UIParent, never hidden, no mouse. Its
-- name must not start with "RealUIPositioners": FramePoint treats frames hung
-- from a positioner as followers of the HuD sliders.
local link = _G.CreateFrame("Frame", "RealUIGroupLink", _G.UIParent)

-- The band at the shipped bar arrangement (1+2), per layout, used only when
-- RealUI_ActionBars gives no band frame: not loaded, disabled, standing down
-- for Bartender4, or not laid out yet (Requirement 11.3). Read in session B
-- (task 8.2, M4 on the daily preset, 2026-12-02 and 2026-12-03): LB-D19's band
-- at the shipped arrangement, the same on both layouts.
local FALLBACK_BAND = {
    [1] = { bottom = 82.16, height = 166.03, width = 368 },
    [2] = { bottom = 82.16, height = 166.03, width = 368 },
}

-- The defaults, per position choice, anchor and layout (design.md, "The
-- defaults"). "bars": offsets from RealUIGroupLink, BOTTOM on both frames;
-- x 0 is the band's centre (LB-D2 b), y 4 the margin under the block (LB-D19).
-- Computed 2026-11-22, not measured; session B confirms M2 and M3 (task 8.2).
-- "side": the left edge, offsets from UIParent, below the player frame so a
-- 40-player block clears it (LB-D26 b). Placed by the owner per layout in
-- session B (M11, 2026-12-02 and 2026-12-03); the party takes the raid's value.
local GROUP_DEFAULTS = {
    bars = {
        raid  = { [1] = { point = "BOTTOM", x = 0, y = 4 }, [2] = { point = "BOTTOM", x = 0, y = 4 } },
        party = { [1] = { point = "BOTTOM", x = 0, y = 4 }, [2] = { point = "BOTTOM", x = 0, y = 4 } },
    },
    side = {
        raid  = { [1] = { point = "LEFT", x = 2, y = -141 }, [2] = { point = "LEFT", x = 1, y = -151 } },
        party = { [1] = { point = "LEFT", x = 2, y = -141 }, [2] = { point = "LEFT", x = 1, y = -151 } },
    },
}

--[[ RealUI raid/party frames (spec: realui-raidframes).

     oUF secure group headers in their own lightweight "RealUI-Raid" style —
     deliberately NOT the HuD `Shared` style, whose angled-bar pipeline and
     unitData model don't fit 70×30 grid cells.

     Mutual exclusion: when Grid2 is loaded, nothing here spawns and Grid2
     keeps working exactly as today (spec req 2.1).

     Secret-value rules apply throughout (steering doc): no naked truth tests
     on combat booleans, no health arithmetic outside pcall (the raidtop tag
     handles that), aura rendering only via the AuraContainer intrinsic
     (UnitFrames.CreateAuraElement). ]]--

local function GetRaidDB()
    return UnitFrames.db.profile.units.raid
end

-- B31: party sub-settings. `horizontal` = party cells in a row instead of a
-- column; the row by default since 4.3.0 (LB-D29 b, UnitFrames.lua's
-- defaults and KeepPartyColumn). The party anchor's saved position is per
-- layout since 4.3.0 (GetGroupLayoutDB below).
local function GetPartyDB()
    local rdb = GetRaidDB()
    if not rdb.party then rdb.party = {} end
    if rdb.party.horizontal == nil then rdb.party.horizontal = true end
    return rdb.party
end

--[[ Per-layout group data (LB-D17 a, Requirement 4.3). Inside the profile:
     units.raid.layouts[1|2] = {
         position = "bars" | "side" | nil,  -- the choice (written by the config, task 5.8)
         raid  = { ... },                   -- the raid anchor's saved position (FramePoint)
         party = { ... },                   -- the party anchor's saved position
     }
     The layout is RealUI.cLayout, read each time; nothing here stores one. ]]
local function GetLayoutId()
    return RealUI.cLayout == 2 and 2 or 1
end

-- Creates what is missing: a sparse profile is a normal state, never a reason
-- to skip (realui-spec-swap-gotchas.md, "absent value treated as do nothing").
local function GetGroupLayoutDB(layoutId)
    local rdb = GetRaidDB()
    if _G.type(rdb.layouts) ~= "table" then rdb.layouts = {} end
    layoutId = layoutId or GetLayoutId()
    local ldb = rdb.layouts[layoutId]
    if _G.type(ldb) ~= "table" then
        ldb = {}
        rdb.layouts[layoutId] = ldb
    end
    if _G.type(ldb.raid) ~= "table" then ldb.raid = {} end
    if _G.type(ldb.party) ~= "table" then ldb.party = {} end
    return ldb
end

-- FramePoint's option paths: functions, so the table is resolved for the
-- current layout at every read and save (FramePoint GetConfig).
local GROUP_PATHS = {
    raid = function() return GetGroupLayoutDB().raid end,
    party = function() return GetGroupLayoutDB().party end,
}

-- A saved FramePoint position: any key in the table. The same test FramePoint
-- uses to choose between a saved position and the default (PlaceFrame).
local function HoldsPosition(saved)
    return _G.type(saved) == "table" and _G.next(saved) ~= nil
end

--- The position choice for the current layout: the profile's own value, then
--- the account default (`db.global.layoutDefaults.group`, written by the
--- wizard), then "bars". An unknown value at either step counts as absent
--- (design.md, "Error handling"); nothing reads `info.placement`, the band is
--- valid in both bar modes.
local VALID_POSITION = { bars = true, side = true }
function UnitFrames:GetGroupPosition()
    local own = GetGroupLayoutDB().position
    if VALID_POSITION[own] then return own end
    return self:GetGroupPositionDefault()
end

--- The account default on its own, and whether the current layout has a
--- choice that wins over it (SP-D8: the Party / Raid tab shows both).
function UnitFrames:GetGroupPositionDefault()
    local account = RealUI:GetLayoutDefault("group")
    return VALID_POSITION[account] and account or "bars"
end
function UnitFrames:HasOwnGroupPosition()
    return VALID_POSITION[GetGroupLayoutDB().position] or false
end

--- Move the pre-4.3.0 saved positions (`units.raid.framePoint`,
--- `units.raid.party.framePoint`) into the per-layout tables (LB-D17 a).
--- Decided by the data's shape, with no flag: an old key that holds a
--- position is copied into each target layout that holds none, then cleared.
--- Targets: "RealUI" → layout 1, "RealUI-Healing" → layout 2, any other
--- profile → both (it starts with the one position it had, on both). Clearing
--- the old key is what makes a second pass a no-op; keeping it would undo a
--- later "Reset position" on the next pass. The coordinates are copied as
--- they are, so a hand-dragged block stays exactly where it was (LB-D5).
function UnitFrames:MoveOldGroupPositions()
    if not self.db then return end
    local rdb = GetRaidDB()
    -- The root database: a namespace has no GetCurrentProfile (AceDB copies
    -- that method onto root databases only) and always runs its parent's
    -- profile.
    local layoutId = private.profileToLayout[RealUI.db:GetCurrentProfile()]
    local targets = layoutId and { layoutId } or { 1, 2 }

    local party = _G.type(rdb.party) == "table" and rdb.party or nil
    local old = {
        raid = rdb.framePoint,
        party = party and party.framePoint,
    }
    for which, saved in _G.next, old do
        if HoldsPosition(saved) then
            for _, target in _G.ipairs(targets) do
                local ldb = GetGroupLayoutDB(target)
                if not HoldsPosition(ldb[which]) then
                    local copy = {}
                    for key, value in _G.next, saved do copy[key] = value end
                    ldb[which] = copy
                end
            end
        end
        -- Cleared also when empty, so the old key is gone for good.
        if which == "raid" then
            rdb.framePoint = nil
        elseif party then
            party.framePoint = nil
        end
    end
end

-- Secure header attributes for the two party orientations. Applied at spawn and
-- from RefreshRaid (via QueueSecure — attribute writes are combat-locked).
local function GetPartyLayoutAttributes(rdb)
    local spacing = rdb.spacing or 2
    if GetPartyDB().horizontal then
        return "LEFT", spacing, 0   -- point, xOffset, yOffset: grow right
    end
    return "TOP", 0, -spacing       -- grow down
end

-- HoT/shield watch-list for the left icons (Grid2-profile parity set + the
-- obvious modern additions). Combined across healer classes: the PLAYER filter
-- already limits it to the player's own casts, so foreign entries never match.
-- B419: Blizzard reads includeSpellIDs as a map, spell ID -> true. A plain
-- list lets nothing through, and raises no error. The IDs are the buff's, not
-- the cast's.
local HOT_SPELLS = {
    [139] = true,    -- Renew
    [41635] = true,  -- Prayer of Mending (the cast is 33076)
    [17] = true,     -- Power Word: Shield
    [61295] = true,  -- Riptide
    [774] = true,    -- Rejuvenation
    [33763] = true,  -- Lifebloom
    [8936] = true,   -- Regrowth
    [48438] = true,  -- Wild Growth
    [119611] = true, -- Renewing Mist
    [124682] = true, -- Enveloping Mist
    [53563] = true,  -- Beacon of Light
    [364343] = true, -- Echo (Evoker)
    [355941] = true, -- Dream Breath
}
if RealUI.isForever then
    -- Every rank is a spell of its own on WoW Forever.
    HOT_SPELLS = {}
    for _, ranks in _G.ipairs({
        { 139, 6074, 6075, 6076, 6077, 6078, 10927, 10928, 10929, 25315 }, -- Renew
        { 17, 592, 600, 3747, 6065, 6066, 10898, 10899, 10900, 10901 }, -- Power Word: Shield
        { 774, 1058, 1430, 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299 }, -- Rejuvenation
        { 8936, 8938, 8939, 8940, 8941, 9750, 9856, 9857, 9858 }, -- Regrowth
        -- New on Forever; which of these is the buff was not read in game.
        { 41637, 401859, 401863, 401877, 401880, 401882, 402832, 1240826, 1240827,
          1240848, 1240849, 1240918, 1240919, 1313379, 1313381 }, -- Prayer of Mending
        { 408120, 409810, 1238214, 1238215 }, -- Wild Growth
    }) do
        for _, spellID in _G.ipairs(ranks) do
            HOT_SPELLS[spellID] = true
        end
    end
end
local HOT_CANDIDATES = { includeSpellIDs = HOT_SPELLS }

local function ApplyHotFilter(element, filtered)
    if not (element and element._ruiGroupKey) then return end
    _G.pcall(element.SetAuraGroupCandidateFilters, element,
        element._ruiGroupKey, filtered and HOT_CANDIDATES or nil)
end

--[[ Blizzard party/raid frame suppression (reversible, spec req 2.3) ]]--

local hider
local suppressed = {}
local function SuppressBlizzard()
    -- PartyFrame is handled by oUF's own DisableBlizzard('party') (triggered by
    -- the showParty attribute at SpawnHeader time); we only cover the raid side.
    hider = hider or _G.CreateFrame("Frame", "RealUIRaidBlizzHider", _G.UIParent)
    hider:Hide()
    for _, name in _G.ipairs({ "CompactRaidFrameManager", "CompactRaidFrameContainer" }) do
        local frame = _G[name]
        if frame and not suppressed[name] then
            local ok, parent = _G.pcall(frame.GetParent, frame)
            if ok and _G.pcall(frame.SetParent, frame, hider) then
                suppressed[name] = parent or _G.UIParent
            end
        end
    end
end

function UnitFrames:RestoreBlizzardGroupFrames()
    for name, parent in _G.next, suppressed do
        local frame = _G[name]
        if frame then
            _G.pcall(frame.SetParent, frame, parent)
        end
        suppressed[name] = nil
    end
end

--[[ Out-of-combat queue for secure header changes (spec req: combat lockdown).
     A list (layout-blueprint 5.3): a call made in combat waits for
     PLAYER_REGEN_ENABLED and keeps its place behind earlier ones, so a
     visibility change and an anchor change made in the same fight both run,
     in the order they were asked for. Out of combat a call runs at once. ]]--

local pendingApply = {}
local regenWatcher
local function QueueSecure(fn)
    if not _G.InCombatLockdown() then return fn() end
    pendingApply[#pendingApply + 1] = fn
    if not regenWatcher then
        regenWatcher = _G.CreateFrame("Frame")
        regenWatcher:RegisterEvent("PLAYER_REGEN_ENABLED")
        regenWatcher:SetScript("OnEvent", function()
            local list = pendingApply
            pendingApply = {}
            -- One failing call must not drop the ones behind it (review
            -- finding 4): each runs under the error handler, so the error is
            -- still reported (BugSack) and the rest still run. This hides no
            -- blocked call: a refused SetPoint raises nothing (task 3.1).
            local handler = _G.geterrorhandler()
            for i = 1, #list do
                _G.xpcall(list[i], handler)
            end
        end)
    end
end
UnitFrames.QueueSecure = QueueSecure

--[[ The link frame ]]--

local function GetBand()
    local AB = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
    if AB and AB.GetLayoutBand then
        -- The frame, stack or virtual; nil before the first pass, while the
        -- addon is disabled or standing down (contract, Requirement 11.1).
        return (AB:GetLayoutBand())
    end
end

local linkSource -- the band frame the link covers, or false for the fallback
local function PlaceLink(band)
    link:ClearAllPoints()
    if band then
        link:SetAllPoints(band)
    else
        local fb = FALLBACK_BAND[GetLayoutId()] or FALLBACK_BAND[1]
        link:SetPoint("BOTTOM", _G.UIParent, "BOTTOM", 0, fb.bottom)
        link:SetSize(fb.width, fb.height)
    end
    linkSource = band or false
end
-- At load nothing hangs from the link yet, so this first placement is not
-- refused in combat either (a frame is protected only through a secure frame
-- anchored to it, task 3.1); every later one goes through the queue.
PlaceLink(nil)

--- Point the link frame at the band, or at the fallback rectangle for the
--- current layout when RealUI_ActionBars gives no band. Called at spawn, from
--- RefreshMod (every layout and profile switch: the fallback depends on the
--- layout) and on REALUI_ACTIONBARS_LAYOUT_CHANGED. Once the link covers the
--- band frame, the band carries it; a later message changes nothing here.
function UnitFrames:UpdateGroupLink()
    QueueSecure(function()
        local band = GetBand()
        if band and band == linkSource then return end
        PlaceLink(band)
        -- B384: a side decision queued ahead of this (in combat, after a
        -- reload) read the fallback rectangle; decide again on the band.
        if UnitFrames.UpdateRaidBlockSide then UnitFrames.UpdateRaidBlockSide() end
    end)
end

function UnitFrames:REALUI_ACTIONBARS_LAYOUT_CHANGED()
    if not linkSource then -- not yet on the band frame
        self:UpdateGroupLink()
    end
    -- B323: the band carries the block, but a new Center can bring it to the
    -- stance bar or away from it; the side is decided again behind the link.
    if self.UpdateRaidBlockSide then self:UpdateRaidBlockSide() end
end

--[[ Style ]]--

local function RaidStyle(self, unit)
    local rdb = GetRaidDB()
    local width = rdb.size.x

    self:RegisterForClicks("AnyUp")
    self:SetScript("OnEnter", UnitFrames.OnEnter)  -- Shared.lua
    self:SetScript("OnLeave", UnitFrames.OnLeave)

    local bg = self:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(self)
    bg:SetColorTexture(0, 0, 0, 0.6)

    -- Health: class-colored fill over a dark background — the growing dark
    -- region IS the deficit indicator (Grid2 health-deficit parity).
    local Health = _G.CreateFrame("StatusBar", nil, self)
    Health:SetPoint("TOPLEFT", self, "TOPLEFT", 1, -1)
    Health:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -1, 1)
    Health:SetStatusBarTexture([[Interface\Buttons\WHITE8x8]])
    Health:SetClipsChildren(true)
    Health.colorClass = true
    Health.colorReaction = true
    Health.colorDisconnected = true
    self.Health = Health

    -- Incoming heals + absorbs ride the health fill edge; values are driven
    -- secret-safe by the oUF 14 health element (StatusBar:SetValue is
    -- secret-capable), anchoring is ours.
    local HealingAll = _G.CreateFrame("StatusBar", nil, Health)
    HealingAll:SetPoint("TOPLEFT", Health:GetStatusBarTexture(), "TOPRIGHT")
    HealingAll:SetPoint("BOTTOMLEFT", Health:GetStatusBarTexture(), "BOTTOMRIGHT")
    HealingAll:SetWidth(width)
    HealingAll:SetStatusBarTexture([[Interface\Buttons\WHITE8x8]])
    HealingAll:SetStatusBarColor(0.2, 0.8, 0.2, 0.25)
    Health.HealingAll = HealingAll

    local DamageAbsorb = _G.CreateFrame("StatusBar", nil, Health)
    DamageAbsorb:SetPoint("TOPLEFT", HealingAll:GetStatusBarTexture(), "TOPRIGHT")
    DamageAbsorb:SetPoint("BOTTOMLEFT", HealingAll:GetStatusBarTexture(), "BOTTOMRIGHT")
    DamageAbsorb:SetWidth(width)
    DamageAbsorb:SetStatusBarTexture([[Interface\Buttons\WHITE8x8]])
    DamageAbsorb:SetStatusBarColor(1, 1, 1, 0.25)
    Health.DamageAbsorb = DamageAbsorb

    -- Threat border: single ring texture oUF shows/colors by threat status.
    local ThreatIndicator = self:CreateTexture(nil, "BACKGROUND", nil, -1)
    ThreatIndicator:SetPoint("TOPLEFT", self, "TOPLEFT", -1, 1)
    ThreatIndicator:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", 1, -1)
    ThreatIndicator:SetColorTexture(1, 1, 1, 0.9)
    self.ThreatIndicator = ThreatIndicator

    -- Texts (tags are event-driven and secret-guarded in Tags.lua). White +
    -- outline for contrast on class-colored fills; the raidname tag deliberately
    -- skips class coloring for the same reason.
    local function ApplyCellFont(fontString)
        fontString:SetFontObject("SystemFont_Shadow_Small")
        local font, size = fontString:GetFont()
        if font and size then
            fontString:SetFont(font, size, "OUTLINE")
        end
        fontString:SetTextColor(1, 1, 1)
    end

    local topText = Health:CreateFontString(nil, "OVERLAY")
    ApplyCellFont(topText)
    topText:SetPoint("TOP", self, "TOP", 0, -2)
    self:Tag(topText, "[realui:raidtop]")

    -- B58: CHARMED while UnitIsCharmed is secret. It is the only status in the
    -- raidtop chain that can be (SecretWhenUnitPossessionRestricted); the tag
    -- skips a secret boolean and falls through to the next status or the
    -- deficit. A second fontstring in the same spot and the top text both take
    -- their alpha from that one boolean, inverted, so exactly one shows and
    -- CHARMED keeps its priority. A plain boolean stays with the tag.
    local charmedText = Health:CreateFontString(nil, "OVERLAY")
    ApplyCellFont(charmedText)
    charmedText:SetTextColor(1, 0.2, 1)
    charmedText:SetText("CHARMED")
    charmedText:SetPoint("TOP", self, "TOP", 0, -2)
    charmedText:SetAlpha(0)

    local function UpdateCharmed(frame)
        local frameUnit = frame.__unit
        local charmed = frameUnit and _G.UnitIsCharmed(frameUnit)
        if charmed == nil or not _G.issecretvalue(charmed) then
            charmedText:SetAlpha(0)
            topText:SetAlpha(1)
            return
        end
        -- B429: 12.2.0 may refuse this boolean. Then CHARMED stays hidden and
        -- the top text shows.
        if not (_G.pcall(charmedText.SetAlphaFromBoolean, charmedText, charmed, 1, 0)
            and _G.pcall(topText.SetAlphaFromBoolean, topText, charmed, 0, 1)) then
            charmedText:SetAlpha(0)
            topText:SetAlpha(1)
        end
    end
    self:RegisterEvent("UNIT_FLAGS", UpdateCharmed)
    self:RegisterEvent("UNIT_FACTION", UpdateCharmed)
    -- Unit reassignment by the header and every oUF refresh run through here.
    _G.hooksecurefunc(self, "UpdateAllElements", UpdateCharmed)

    local nameText = Health:CreateFontString(nil, "OVERLAY")
    ApplyCellFont(nameText)
    nameText:SetPoint("BOTTOM", self, "BOTTOM", 0, 2)
    nameText:SetWidth(width - 4)
    nameText:SetWordWrap(false)
    self:Tag(nameText, "[realui:raidname]")

    -- Indicator icons (all built-in oUF elements). B39: Health is a child FRAME
    -- of the cell, so textures created directly on the cell render underneath
    -- the health fill no matter what draw layer they use. Put the indicators on
    -- a dedicated overlay frame parented to the cell (NOT to Health, whose
    -- SetClipsChildren would clip the icons that hang past the cell edge) with
    -- a frame level safely above Health and its heal/absorb child bars.
    local Overlay = _G.CreateFrame("Frame", nil, self)
    Overlay:SetAllPoints(self)
    Overlay:SetFrameLevel(Health:GetFrameLevel() + 5)

    local RaidTargetIndicator = Overlay:CreateTexture(nil, "OVERLAY")
    RaidTargetIndicator:SetSize(12, 12)
    RaidTargetIndicator:SetPoint("RIGHT", self, "RIGHT", -2, 0)
    self.RaidTargetIndicator = RaidTargetIndicator

    local GroupRoleIndicator = Overlay:CreateTexture(nil, "OVERLAY")
    GroupRoleIndicator:SetSize(10, 10)
    GroupRoleIndicator:SetPoint("BOTTOM", self, "BOTTOM", 0, -4)
    self.GroupRoleIndicator = GroupRoleIndicator

    local LeaderIndicator = Overlay:CreateTexture(nil, "OVERLAY")
    LeaderIndicator:SetSize(10, 10)
    LeaderIndicator:SetPoint("TOPRIGHT", self, "TOPRIGHT", 2, 4)
    self.LeaderIndicator = LeaderIndicator

    local AssistantIndicator = Overlay:CreateTexture(nil, "OVERLAY")
    AssistantIndicator:SetSize(10, 10)
    AssistantIndicator:SetPoint("TOPRIGHT", self, "TOPRIGHT", 2, 4)
    self.AssistantIndicator = AssistantIndicator

    -- oUF 14.1 enables this only on Forever, the one client with master loot.
    -- Mirrors the leader icon on the free top-left corner.
    local MasterLooterIndicator = Overlay:CreateTexture(nil, "OVERLAY")
    MasterLooterIndicator:SetSize(10, 10)
    MasterLooterIndicator:SetPoint("TOPLEFT", self, "TOPLEFT", -2, 4)
    self.MasterLooterIndicator = MasterLooterIndicator

    local ReadyCheckIndicator = Overlay:CreateTexture(nil, "OVERLAY", nil, 2)
    ReadyCheckIndicator:SetSize(16, 16)
    ReadyCheckIndicator:SetPoint("CENTER", self)
    self.ReadyCheckIndicator = ReadyCheckIndicator

    -- Range fading.
    self.Range = { insideAlpha = 1, outsideAlpha = rdb.rangeAlpha or 0.4 }

    -- Center debuff: dispellable-by-me debuffs via the AuraContainer intrinsic
    -- ("RAID" filter token = auras the player can dispel). Curated boss-debuff
    -- lists are explicitly out of scope (spec overview).
    if rdb.icons.centerDebuff then
        local Debuffs = UnitFrames.CreateAuraElement(self, {
            filter = "HARMFUL|RAID",
            count = 1,
            size = 14,
            spacing = 0,
            growthX = "RIGHT",
            growthY = "UP",
            showDebuffBorder = true,
            -- Mini icons: no cooldown swipe/countdown — the engine countdown
            -- text dwarfs a 14px icon.
            disableCooldown = true,
        })
        Debuffs:SetPoint("CENTER", self, "CENTER", 0, 0)
        self.Debuffs = Debuffs
    end

    -- B235: debuff-type square, the Grid2 Curse/Disease/Poison/Magic colours,
    -- for ANY debuff of those types, not only the ones the player can dispel
    -- (that is the centre icon above). The engine does both halves: the slot's
    -- includeDispelTypes candidate filter picks the aura, and PreserveAsset
    -- tints our white square through oUF's colors.dispel. No dispel type is
    -- ever read or compared in Lua, so secret auras are fine.
    if rdb.icons.debuffType ~= false then
        local size = 6
        local colorMap = self.colors.dispel
        local PreserveAsset = _G.Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
        local DebuffType = self:CreateAurasElement()
        DebuffType:SetSize(size, size)
        DebuffType:SetPoint("TOPLEFT", self, "TOPLEFT", 2, -2)
        DebuffType:AddSlot("HARMFUL", {
            candidateFilters = {
                includeDispelTypes = { Magic = true, Curse = true, Disease = true, Poison = true },
            },
            initializeFrame = function(button)
                button:SetSize(size, size)
                button:EnableMouse(false)
                local outline = button:CreateTexture(nil, "BACKGROUND")
                outline:SetPoint("TOPLEFT", -1, 1)
                outline:SetPoint("BOTTOMRIGHT", 1, -1)
                outline:SetColorTexture(0, 0, 0)
                local square = button:CreateTexture(nil, "OVERLAY")
                square:SetAllPoints()
                square:SetColorTexture(1, 1, 1)
                button:AddDispelTypeTexture(square, {
                    style = PreserveAsset,
                    showWhenHarmful = true,
                    customDispelColorMap = colorMap,
                })
            end,
        })
        self.RealUIDebuffType = DebuffType
    end

    -- Left icons: my HoTs/shields on the unit (HELPFUL|PLAYER), growing right.
    -- Count is live-configurable (SetAuraGroupMaxFrameCount in RefreshRaid).
    -- Per-spell watch-list refinement pending candidate-filter verification.
    if rdb.icons.hots then
        local Buffs = UnitFrames.CreateAuraElement(self, {
            filter = "HELPFUL|PLAYER",
            count = rdb.icons.hotsCount or 2,
            size = 10,
            spacing = 1,
            growthX = "RIGHT",
            growthY = "UP",
            disableCooldown = true,
        })
        ApplyHotFilter(Buffs, rdb.icons.hotsFilter ~= false)
        Buffs:SetPoint("LEFT", self, "LEFT", 2, 0)
        self.Buffs = Buffs
    end
end

--[[ Spawn ]]--

local function BuildInitialConfig(rdb)
    return ([[self:SetWidth(%d) self:SetHeight(%d)]]):format(rdb.size.x, rdb.size.y)
end

local anchorHolder, partyAnchor

--- The default for one anchor on the current layout, under the current choice:
--- the GROUP_DEFAULTS entry, and the frame it is measured from.
local function GetGroupDefault(which)
    local choice = UnitFrames:GetGroupPosition()
    local byLayout = GROUP_DEFAULTS[choice][which]
    local default = byLayout[GetLayoutId()] or byLayout[1]
    local relativeTo = choice == "bars" and link or _G.UIParent
    return default, relativeTo
end

--- Does this anchor's block hang from the link (BOTTOM rule) or sit on the
--- screen (TOPLEFT rule)? A saved position decides by its kind: a drag under
--- the linked position carries anchorTo = "bars"; any other saved position is
--- a screen position, including every drag saved before 4.3.0, which keeps
--- the TOPLEFT rule and so stays exactly where it was (Requirement 4.6). With
--- no saved position the choice decides.
local function IsLinked(which)
    local saved = GetGroupLayoutDB()[which]
    if HoldsPosition(saved) then
        return saved.anchorTo == "bars"
    end
    return UnitFrames:GetGroupPosition() == "bars"
end

--[[ B323 (LB-D33 b): the linked raid block and the stance bar. The stance bar
     stands at a fixed spot left of the centred main bars (its right edge at
     751.15, its top at 49 at 4K). Only at Center 4 ("3 Center - 0 Bottom")
     is the block low enough to reach it (bottom 24.16), and only from six
     columns (26 players and up). There the block stops being centred: its
     left edge stands CLEAR_GAP right of the stance bar and it grows to the
     right. Everywhere else the rule below is the centred one, unchanged.

     Decided from the frames where they stand, not from the Center setting:
     the block a centred header of `columns` columns would make, against the
     stance bar's rect, both in UIParent units. Five columns or fewer never
     shift (MIN_SHIFT_COLUMNS), so a raid of 25 or fewer keeps every rect.
     A class with no forms has no stance bar in the way.

     Out of combat only, like every move of the chain: the roster, form and
     band changes below queue through QueueSecure, so a raid that passes 25
     in a fight moves once combat ends. No secure snippet.

     B313: the stance bar can also stand as a column left or right of the
     centre bars (RealUI_ActionBars `dock`), taller than the row, so a column
     reaches the block at every Center. The side is read from the frames too:
     a stance bar whose middle is left of the block's centre keeps the rule
     above; one right of it puts the block's right edge CLEAR_GAP left of
     the stance bar, the block growing to the left.

     B384: bar 6 and Blizzard's damage meter too. Bar 6's automatic spot
     starts 197 right of the centre (120 high from the Infobar up), and with
     bar 6 off (shipped) the meter stands there (B386, 300 x 140, placed by
     Edit Mode when the layout is built, never moved from here: taint). A
     centred block of six groups (half 215) meets them at every Center. The
     block steps aside, as for the stance bar: every obstacle it meets on
     one side, its edge CLEAR_GAP off the nearest of them, growing away. The
     step is taken only when the stepped block meets nothing, stays on the
     screen and still spans the anchor's centre (a bar 6 or meter dragged
     under the middle of the block would otherwise send it across the
     screen). Otherwise the stance bar first: the rule above alone (the
     block may then meet bar 6 or the meter), or centred. The band has four
     units to spare above the block at every Center, so the block never
     rises. Bar 6 counts while it is on (not while shown: its state driver
     hides it in a vehicle), the meter while it is enabled and its Edit Mode
     Visibility is not Hidden (not while shown: "In combat" shows it exactly
     when the block cannot move). Both are read where they stand, dragged or
     not; only reads, nothing on the meter or Edit Mode is written or
     hooked. ]]
local CLEAR_GAP = 4 -- B323's gap (STANCE_GAP until 4.3.3), also for bar 6 and the meter (B384)
local MIN_SHIFT_COLUMNS = 6
local ROWS_PER_COLUMN = 5 -- unitsPerColumn of the raid header

-- The rect of `frame` in UIParent units, or nil.
local function UIRect(frame)
    if not frame then return nil end
    local l, b, w, h = frame:GetRect()
    if l == nil or b == nil or w == nil or h == nil then return nil end
    if _G.issecretvalue(l) or _G.issecretvalue(b) or _G.issecretvalue(w) or _G.issecretvalue(h) then
        return nil
    end
    local ratio = frame:GetEffectiveScale() / _G.UIParent:GetEffectiveScale()
    return l * ratio, b * ratio, w * ratio, h * ratio
end

-- The stance bar while it shows and the class has forms (B323).
local function StanceObstacle()
    local stance = _G.RealUI_AB_Stance
    if not (stance and stance:IsShown()) then return nil end
    if (_G.GetNumShapeshiftForms() or 0) <= 0 then return nil end
    return stance
end

-- B384: bar 6 while it is on in RealUI_ActionBars' profile (and the addon
-- runs: a stand-down or a disabled addon has no bar 6).
local function NagaObstacle()
    local AB = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
    if not (AB and AB:IsEnabled() and AB.dbActionBars) then return nil end
    local bars = AB.dbActionBars.profile.actionbars
    local naga = bars and bars[6]
    if not (naga and naga.enabled) then return nil end
    return _G.RealUI_AB_Bar6
end

-- B384: Blizzard's damage meter (the Edit Mode system frame, not the extra
-- session windows) while it can show: enabled, available to this character,
-- its Visibility not Hidden. A nil Visibility (no layout applied yet) shows,
-- as Blizzard reads it (DamageMeterMixin:ShouldBeShown).
local DAMAGE_METER_CVAR = "damageMeterEnabled"
local function MeterObstacle()
    local meter = _G.DamageMeter
    if not (meter and meter.GetRect) then return nil end
    if not (_G.C_CVar and _G.C_CVar.GetCVarBool(DAMAGE_METER_CVAR)) then return nil end
    local visibility = _G.Enum.DamageMeterVisibility
    if visibility and visibility.Hidden ~= nil and meter.visibility == visibility.Hidden then
        return nil
    end
    local api = _G.C_DamageMeter
    if api and api.IsDamageMeterAvailable then
        local ok, available = _G.pcall(api.IsDamageMeterAvailable)
        if ok and not _G.issecretvalue(available) and not available then return nil end
    end
    return meter
end

local function Meets(l1, b1, w1, h1, l2, b2, w2, h2)
    return l1 < l2 + w2 and l2 < l1 + w1 and b1 < b2 + h2 and b2 < b1 + h1
end

--- The block (`left`, `bottom`, `bw`, `bh`, around `centre`) stepped clear of
--- the `frames` it meets, in UIParent units: its left edge, its right edge
--- and the side the obstacles stand on ("left" or "right" of the centre, by
--- their middle). nil when it meets none of them; false when they stand on
--- both sides.
local function StepClear(frames, left, bottom, bw, bh, centre)
    local leftEdge, rightEdge -- of the obstacles right / left of the centre
    for i = 1, #frames do
        local l, b, w, h = UIRect(frames[i])
        if l and Meets(left, bottom, bw, bh, l, b, w, h) then
            if l + w / 2 <= centre then
                rightEdge = _G.math.max(rightEdge or l + w, l + w)
            else
                leftEdge = _G.math.min(leftEdge or l, l)
            end
        end
    end
    if leftEdge and rightEdge then return false end
    if rightEdge then
        return rightEdge + CLEAR_GAP, rightEdge + CLEAR_GAP + bw, "left"
    end
    if leftEdge then
        return leftEdge - CLEAR_GAP - bw, leftEdge - CLEAR_GAP, "right"
    end
    return nil
end

--- Where a linked raid block of `columns` columns hung from `holder` stands to
--- stay clear of the stance bar, bar 6 and the damage meter (B323, B313,
--- B384), in UIParent units: its left edge, its right edge, the obstacles'
--- side ("left" or "right" of the block's centre) and the holder's centre.
--- nil when it stays centred.
local function GetBlockClear(holder, columns)
    if not columns or columns < MIN_SHIFT_COLUMNS then return nil end
    local hl, hb, hw = UIRect(holder)
    if not hl then return nil end

    local rdb = GetRaidDB()
    local spacing = rdb.spacing or 2
    local bw = (rdb.size.x + spacing) * columns - spacing
    local bh = (rdb.size.y + spacing) * ROWS_PER_COLUMN - spacing
    local centre = hl + hw / 2
    local left = centre - bw / 2

    local stance = StanceObstacle()
    local obstacles = {}
    for _, frame in _G.ipairs({ stance or false, NagaObstacle() or false, MeterObstacle() or false }) do
        if frame then obstacles[#obstacles + 1] = frame end
    end

    local clearLeft, clearRight, side = StepClear(obstacles, left, hb, bw, bh, centre)
    if clearLeft == nil then return nil end -- the centred block meets nothing
    if clearLeft then
        -- Taken when the stepped block meets nothing, stays on the screen and
        -- still spans the anchor's centre (Fable design review, finding 1).
        local fits = clearLeft >= 0 and clearRight <= _G.UIParent:GetWidth()
            and clearLeft < centre and centre < clearRight
        for i = 1, #obstacles do
            local l, b, w, h = UIRect(obstacles[i])
            if fits and l and Meets(clearLeft, hb, bw, bh, l, b, w, h) then fits = false end
        end
        if fits then return clearLeft, clearRight, side, centre end
    end

    -- The stance bar first: B323 / B313's rule alone, unchanged.
    if not stance then return nil end
    clearLeft, clearRight, side = StepClear({ stance }, left, hb, bw, bh, centre)
    if not clearLeft then return nil end
    return clearLeft, clearRight, side, centre
end

--- B323, for RealUI_Dev's layout dump and the in-game check: the left edge
--- (UIParent units) of a linked raid block of `columns` columns on the raid
--- anchor as it stands now, or nil when it is centred. B313: on either side
--- of the stance bar; the side is the second value. B384: of bar 6 and the
--- damage meter too.
function UnitFrames:GetRaidBlockClearLeft(columns)
    if not anchorHolder then return nil end
    local left, _, side = GetBlockClear(anchorHolder, columns)
    return left, side
end

-- The header anchor rule (design.md, decision 7; LB-D2 b). `columns`: how
-- many columns the block has (the live raid's, or the preview's); nil or
-- under six for the party and small raids, which keeps the centred rule.
-- Returns the point, the holder's point and the x offset (y is 0).
local function GetHeaderPoint(header, holder, linked, columns)
    if not linked then return "TOPLEFT", "TOPLEFT", 0 end
    local clearLeft, clearRight, side, centre = GetBlockClear(holder, columns)
    if not clearLeft then return "BOTTOM", "BOTTOM", 0 end
    local ratio = _G.UIParent:GetEffectiveScale() / header:GetEffectiveScale()
    if side == "left" then
        return "BOTTOMLEFT", "BOTTOM", (clearLeft - centre) * ratio
    end
    return "BOTTOMRIGHT", "BOTTOM", (clearRight - centre) * ratio
end

local function AnchorHeader(header, holder, linked, columns)
    local point, relativePoint, x = GetHeaderPoint(header, holder, linked, columns)
    header:ClearAllPoints()
    header:SetPoint(point, holder, relativePoint, x, 0)
end

-- The live raid's column count: one column per five members.
local function GetRaidColumns()
    if not _G.IsInRaid() then return 0 end
    local members = _G.GetNumGroupMembers()
    if _G.issecretvalue(members) or not members then return 0 end
    return _G.math.ceil(members / ROWS_PER_COLUMN)
end

--- Bring the group anchors and headers in line with the current layout's data:
--- each mover gets the default for the layout and choice (and goes there if it
--- holds no saved position), and each header gets its anchor rule. Called at
--- spawn, from RefreshMod (layout and profile switches, Requirement 3.1 to
--- 3.3), after a drag and after a reset. The rule is applied here rather than
--- once at spawn because the two layouts can hold different kinds of position
--- (a pre-4.3.0 screen drag on one, the linked default on the other), and a
--- layout switch must not leave a linked block on the TOPLEFT rule.
function UnitFrames:UpdateGroupAnchors()
    if not (anchorHolder and partyAnchor) then return end
    for which, holder in _G.next, { raid = anchorHolder, party = partyAnchor } do
        local default, relativeTo = GetGroupDefault(which)
        -- Queued inside FramePoint (the movers were registered with QueueSecure).
        FramePoint:SetDefaultAnchor(UnitFrames, holder, default.point, relativeTo,
            default.point, default.x, default.y)
    end
    QueueSecure(function()
        if UnitFrames.raidHeader then
            AnchorHeader(UnitFrames.raidHeader, anchorHolder, IsLinked("raid"), GetRaidColumns())
        end
        if UnitFrames.partyHeader then
            AnchorHeader(UnitFrames.partyHeader, partyAnchor, IsLinked("party"))
        end
    end)
    UnitFrames:LayoutGroupPreviews()
end

--- B323: re-apply the raid header's rule when what decides the stance-bar
--- side may have changed (the roster, the forms, the band). Queued: in combat
--- it runs when combat ends. Skipped when the side and the edge are the same
--- as the header's point already says, so a roster change that keeps the
--- column count re-anchors nothing.
--- QueueSecure does not de-duplicate, so one queued decision at a time: a run
--- of roster events in combat adds one entry, not one per event.
--- B384: the skip compares the whole point the rule gives (point, offset)
--- with the header's, so an unchanged step re-anchors nothing either. And
--- one decision per frame: every trigger only asks for it, and it runs on
--- the next frame (C_Timer.After 0). One bar ApplyConfig fires SetPoint
--- (old size), SetSize and Hide, and a mover drag re-points the bar every
--- frame; they now make one decision a frame, on the final rect. The Edit
--- Mode triggers need that frame too: the meter is re-anchored by
--- Blizzard's own handler.
local sideQueued, sideAsked = false, false
local HookObstacles
local function DecideRaidBlockSide()
    sideAsked = false
    HookObstacles()
    if not sideQueued then
        sideQueued = true
        QueueSecure(function()
            sideQueued = false
            local header = UnitFrames.raidHeader
            if not (header and anchorHolder) then return end
            local point, relativePoint, x = GetHeaderPoint(header, anchorHolder,
                IsLinked("raid"), GetRaidColumns())
            local p, rel, rp, px, py = header:GetPoint(1)
            if header:GetNumPoints() == 1 and p == point and rel == anchorHolder
                    and rp == relativePoint and px and py
                    and _G.math.abs(px - x) < 0.01 and _G.math.abs(py) < 0.01 then
                return
            end
            header:ClearAllPoints()
            header:SetPoint(point, anchorHolder, relativePoint, x, 0)
        end)
    end
    UnitFrames:LayoutGroupPreviews()
end

local function UpdateRaidBlockSide()
    if sideAsked then return end
    sideAsked = true
    _G.C_Timer.After(0, DecideRaidBlockSide)
end

UnitFrames.UpdateRaidBlockSide = UpdateRaidBlockSide

-- The stance bar's own changes: its visibility rule shows and hides it
-- (vehicle, pet battle, override bar), and a drop or a Free placement re-sets
-- its point, none of which sends a message. RealUI_ActionBars builds the frame
-- after this file loads, so the hooks go on the first time it exists. Post
-- hooks on RealUI's own frame; they only queue the decision above.
-- B313: SetSize too. The stance build sets the point before it lays the
-- buttons out and sizes the bar, so the SetPoint pass reads the old size; the
-- SetSize pass after it reads the new one (a column's height follows the
-- form count, as a row's width does).
-- B384: bar 6 (RealUI_AB_Bar6, also RealUI's own frame) the same way: on or
-- off, its step past a stance column, a drag, a size or row change all go
-- through its ApplyConfig (SetPoint, then SetSize, then Show or Hide).
local hooked = {}
local function HookObstacle(name)
    local frame = _G[name]
    if hooked[name] or not frame then return end
    hooked[name] = true
    frame:HookScript("OnShow", UpdateRaidBlockSide)
    frame:HookScript("OnHide", UpdateRaidBlockSide)
    _G.hooksecurefunc(frame, "SetPoint", UpdateRaidBlockSide)
    _G.hooksecurefunc(frame, "SetSize", UpdateRaidBlockSide)
end
function HookObstacles()
    HookObstacle("RealUI_AB_Stance")
    HookObstacle("RealUI_AB_Bar6")
end

-- B384: the damage meter is Blizzard's; nothing hooks it. Its spot, size and
-- Visibility change with an Edit Mode layout (applied, or swapped with the
-- spec, which re-reads the layouts without that event), with a drag or a
-- setting in Edit Mode (EditMode.Exit, through Blizzard's EventRegistry,
-- whose dispatch is a taint barrier, as RealUI_ActionBars' Movers.lua and
-- RealUI_Auras use it), with its CVar and with the level (availability).
-- Events a client does not know are skipped (pcall), not an error.
local sideWatcher = _G.CreateFrame("Frame")
for _, event in _G.ipairs({
    "GROUP_ROSTER_UPDATE", "UPDATE_SHAPESHIFT_FORMS", "EDIT_MODE_LAYOUTS_UPDATED",
    "PLAYER_LEVEL_CHANGED", "CVAR_UPDATE",
}) do
    _G.pcall(sideWatcher.RegisterEvent, sideWatcher, event)
end
-- The player's own spec only, as Blizzard's Edit Mode listens to it.
_G.pcall(sideWatcher.RegisterUnitEvent, sideWatcher, "PLAYER_SPECIALIZATION_CHANGED", "player")
sideWatcher:SetScript("OnEvent", function(_, event, name)
    if event == "CVAR_UPDATE" and not (_G.type(name) == "string"
            and name:lower() == DAMAGE_METER_CVAR:lower()) then
        return
    end
    UpdateRaidBlockSide()
end)
if _G.EventRegistry and _G.EventRegistry.RegisterCallback then
    _G.EventRegistry:RegisterCallback("EditMode.Exit", UpdateRaidBlockSide, sideWatcher)
end

--- Clear the current layout's saved raid and party positions; both anchors go
--- back to the default of the current choice (Requirement 4.7; the config's
--- "Reset position" button, task 5.8). Applies at once out of combat, queued
--- in combat (UpdateGroupAnchors).
function UnitFrames:ResetGroupPositions()
    local ldb = GetGroupLayoutDB()
    ldb.raid = {}
    ldb.party = {}
    self:UpdateGroupAnchors()
end

--- Write the current layout's position choice ("bars" or "side"; nil to
--- follow the account default) and apply
--- it (task 5.8: the "Raid and party position" select). A saved drag on this
--- layout keeps winning over the choice until it is reset (IsLinked).
function UnitFrames:SetGroupPosition(value)
    if value ~= nil and not VALID_POSITION[value] then return end
    GetGroupLayoutDB().position = value
    self:UpdateGroupAnchors()
end

--- Does the current layout hold a dragged raid or party position?
function UnitFrames:HasGroupDrag()
    local ldb = GetGroupLayoutDB()
    return HoldsPosition(ldb.raid) or HoldsPosition(ldb.party)
end

--- The band against the raid block (task 5.9, LB-D3 a). The block is a full
--- raid column (5 rows) at the current cell size and spacing, standing the
--- linked default's margin above the band's lower edge.
--- @return bandHeight, neededHeight; nil when RealUI_ActionBars gives no band
function UnitFrames:GetGroupBandFit()
    local AB = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
    if not (AB and AB.GetLayoutBand) then return end
    local _, info = AB:GetLayoutBand()
    if not (info and _G.type(info.height) == "number") then return end
    local rdb = GetRaidDB()
    local spacing = rdb.spacing or 2
    local rows = 5 -- unitsPerColumn of the raid header
    local block = (rdb.size.y + spacing) * rows - spacing
    local margin = GROUP_DEFAULTS.bars.raid[GetLayoutId()].y
    return info.height, margin + block
end

local function IsValidNumber(value)
    return value ~= nil and not _G.issecretvalue(value)
end

--- Save a group mover's drag (UnitFrames.lua's drag handler, 5.6; runs out of
--- combat, through the queue). Under the linked position the drag becomes an
--- offset from the link frame at the default's point (Requirement 4.4);
--- under "Left side" a screen position, as before (Requirement 4.5).
---
--- Nothing is written before the save has valid coordinates (review finding
--- 2): FramePoint.OnDragStop writes anchorTo, point, x and y together, also on
--- its retry, and the anchors are re-applied only after that.
---
--- A drag that changes how the block hangs (TOPLEFT on a screen position,
--- BOTTOM when linked) keeps the block where it was dropped (review finding
--- 6): the mover stands for one corner of the block before the save and for
--- another after it, so the save measures the block itself when it is shown
--- (the live header, or the test mode preview).
--- @return true when dragFrame is a group anchor's mover
function UnitFrames:SaveGroupDrag(dragFrame)
    local which
    if dragFrame == self.raidMover then
        which = "raid"
    elseif dragFrame == self.partyMover then
        which = "party"
    end
    if not which then return false end

    local wasLinked = IsLinked(which)
    local block = self:GetGroupBlockFrame(which)
    local function Reanchor()
        UnitFrames:UpdateGroupAnchors()
        -- The Party / Raid tab's "Reset position" reads the new drag at once
        -- (LB-D30 review, SHOULD 1). Here, because Reanchor runs after every
        -- save of a group drag, FramePoint's retried one and LibWindow's
        -- included (wave 3 bake review, NOTE 4). A config redraw only,
        -- nothing protected. The registry ships with RealUI_Config, which
        -- loads on demand: without it there is no panel to redraw (NOTE 3).
        local registry = _G.LibStub("AceConfigRegistry-3.0", true)
        if registry then registry:NotifyChange("RealUI") end
    end

    if self:GetGroupPosition() == "bars" then
        FramePoint.OnDragStop(dragFrame, nil, {
            anchorTo = "bars",
            point = GetGroupDefault(which).point,
            -- Until now the block hung by its top-left corner from the mover:
            -- measure the block's bottom centre, where it will hang from.
            measure = (not wasLinked) and block or nil,
            onSaved = Reanchor,
        })
    else
        dragFrame:StopMovingOrSizing()
        if wasLinked and block then
            -- Until now the block hung by its bottom centre: put the mover's
            -- top-left on the block's top-left, which is what it will hang
            -- from, before LibWindow saves the mover.
            local left, top = block:GetLeft(), block:GetTop()
            if IsValidNumber(left) and IsValidNumber(top) then
                local ratio = block:GetEffectiveScale() / dragFrame:GetEffectiveScale()
                dragFrame:ClearAllPoints()
                dragFrame:SetPoint("TOPLEFT", _G.UIParent, "BOTTOMLEFT", left * ratio, top * ratio)
            end
        end
        GetGroupLayoutDB()[which].anchorTo = nil
        _G.LibStub("LibWindow-1.1").OnDragStop(dragFrame)
        Reanchor()
    end
    return true
end

-- B390: the headers' visibility drivers test unit existence, not [group]:
-- oUF 14.3.2 (#954) found [group] does not update in combat, so a party
-- turning into a raid, or a player joining, kept the old header until combat
-- ended. Same rule as oUF's own raid/party aliases. raid1 goes first because
-- party1 also exists in a raid (your subgroup). Follower-dungeon NPCs are AI
-- party units (UnitInPartyIsAI), so party1 exists and the header lists them;
-- a delve companion is unchecked.
-- A party of one (a Group Finder listing with no members yet, the last one
-- left) hides the party header by default; the account-wide option
-- `partyShowAlone` (RealUI.db.global, owner 2026-12-13) shows it there with
-- your own cell (showPlayer). Its [group:party] clause is reached only with
-- no raid1 and no party1, so the combat switch above does not depend on it.
local PARTY_VISIBILITY = "[@raid1,exists] hide; [@party1,exists] show; hide"
local PARTY_VISIBILITY_ALONE =
    "[@raid1,exists] hide; [@party1,exists] show; [group:party] show; hide"
local RAID_VISIBILITY = "[@raid1,exists] show; hide"

local function GetPartyVisibility()
    local global = RealUI.db and RealUI.db.global
    if _G.type(global) == "table" and global.partyShowAlone == true then
        return PARTY_VISIBILITY_ALONE
    end
    return PARTY_VISIBILITY
end

_G.tinsert(UnitFrames.units, function()
    local rdb = GetRaidDB()
    if not rdb or rdb.enabled == false then return end

    -- Grid2 mutual exclusion: Grid2 owns group frames when present.
    if _G.C_AddOns.IsAddOnLoaded("Grid2") then
        UnitFrames:debug("Raid: Grid2 detected, skipping spawn")
        return
    end

    -- B31: extend the registered AceDB defaults with the party sub-table. A
    -- no-op since the defaults in UnitFrames.lua carry it; kept as a guard.
    local defaults = UnitFrames.db.defaults
    local defRaid = defaults and defaults.profile and defaults.profile.units
        and defaults.profile.units.raid
    if defRaid and not defRaid.party then
        defRaid.party = { horizontal = true } -- LB-D29 b
    end

    oUF:RegisterStyle("RealUI-Raid", RaidStyle)
    oUF:SetActiveStyle("RealUI-Raid")

    local spacing = rdb.spacing or 2

    -- The saved positions of a profile from before 4.3.0 move to the
    -- per-layout tables before FramePoint first reads them (LB-D17 a).
    UnitFrames:MoveOldGroupPositions()

    -- Separate movable anchors per header (B31), one mover each. Nothing hangs
    -- from these two frames yet, so their first point is set directly; from
    -- PositionFrame on, every move of the chain goes through QueueSecure.
    -- The headers are anchored last, in UpdateGroupAnchors.
    anchorHolder = _G.CreateFrame("Frame", "RealUIRaidAnchor", _G.UIParent)
    partyAnchor = _G.CreateFrame("Frame", "RealUIPartyAnchor", _G.UIParent)
    for which, holder in _G.next, { raid = anchorHolder, party = partyAnchor } do
        local default, relativeTo = GetGroupDefault(which)
        holder:SetSize(rdb.size.x, rdb.size.y)
        holder:SetPoint(default.point, relativeTo, default.point, default.x, default.y)
        -- B101: FramePoint raises every mover to HIGH, so registering before
        -- the headers no longer buries the movers under the cells.
        FramePoint:PositionFrame(UnitFrames, holder, GROUP_PATHS[which], QueueSecure)
    end
    UnitFrames.raidMover = FramePoint:GetMover(UnitFrames, anchorHolder)
    UnitFrames.partyMover = FramePoint:GetMover(UnitFrames, partyAnchor)

    -- oUF 14: SpawnHeader takes (name, template, ...attribute pairs) — NO
    -- visibility parameter (removed from oUF 13); visibility is driven below
    -- with RegisterStateDriver. A stray string in the vararg list shifts every
    -- attribute pair by one and ends in SetAttribute(true, ...) → blocked.
    local pPoint, pXOff, pYOff = GetPartyLayoutAttributes(rdb)
    local party = oUF:SpawnHeader("RealUIParty", nil,
        "showParty", true,
        "showPlayer", true,
        "showSolo", false,
        "point", pPoint,
        "xOffset", pXOff,
        "yOffset", pYOff,
        "oUF-initialConfigFunction", BuildInitialConfig(rdb))
    _G.RegisterStateDriver(party, "visibility", GetPartyVisibility())

    local raid = oUF:SpawnHeader("RealUIRaid", nil,
        "showRaid", true,
        "showSolo", false,
        "groupBy", "GROUP",
        "groupingOrder", "1,2,3,4,5,6,7,8",
        "unitsPerColumn", 5,
        "maxColumns", 8,
        "point", "TOP",
        "yOffset", -spacing,
        "columnAnchorPoint", "LEFT",
        "columnSpacing", spacing,
        "oUF-initialConfigFunction", BuildInitialConfig(rdb))
    _G.RegisterStateDriver(raid, "visibility", RAID_VISIBILITY)

    UnitFrames.partyHeader = party
    UnitFrames.raidHeader = raid

    -- The link on the band (or the fallback), the movers on the defaults or
    -- the saved positions, the headers on their rule. Queued.
    UnitFrames:UpdateGroupLink()
    UnitFrames:UpdateGroupAnchors()

    -- A secure header can reconfigure its buttons in combat but cannot create
    -- new ones, so a member joining mid-fight got no frame until combat ended.
    -- Build every button now (Grid2's ForceFramesCreation trick): a negative
    -- startingIndex makes the header lay out maxFrames buttons. Restore the
    -- shown state afterwards instead of hiding — the visibility state driver
    -- owns it and only re-evaluates on a state change. Through the queue (it
    -- was skipped in combat): after a /reload in combat it now runs when
    -- combat ends, behind the anchoring above.
    QueueSecure(function()
        for _, header in _G.ipairs({ party, raid }) do
            local maxFrames = (header:GetAttribute("maxColumns") or 1)
                * (header:GetAttribute("unitsPerColumn") or 5)
            local startingIndex = header:GetAttribute("startingIndex") or 1
            local shown = header:IsShown()
            header:Show()
            header:SetAttribute("startingIndex", 1 - maxFrames)
            header:SetAttribute("startingIndex", startingIndex)
            if not shown then header:Hide() end
        end
    end)

    -- Hand the style token back for anything spawned later.
    oUF:SetActiveStyle("RealUI")

    QueueSecure(SuppressBlizzard)
end)

--[[ Config-mode placeholder cells: secure headers can't show fake units, so
     positioning while solo gets styled dummy textures anchored exactly where
     the raid and party headers render (one preview per anchor since B31 split
     them). Toggled by RealUI:HuDTestMode. ]]--

local testFrame
-- Only classes the client has a colour for: Forever has no Monk, Death
-- Knight, Demon Hunter or Evoker, and RAID_CLASS_COLORS has no entry for them.
local TEST_CLASSES = {}
for _, class in _G.ipairs({
    "SHAMAN", "MAGE", "DRUID", "PALADIN", "WARRIOR",
    "PRIEST", "HUNTER", "WARLOCK", "ROGUE", "MONK",
    "DEATHKNIGHT", "DEMONHUNTER", "EVOKER",
}) do
    if _G.RAID_CLASS_COLORS[class] then
        TEST_CLASSES[#TEST_CLASSES + 1] = class
    end
end
local TEST_PER_GROUP = 5
-- layout-blueprint 4.2: the preview is built with all eight groups (the
-- 40-player block) and shows the first `testGroups` of them; four, the
-- 20-player preview like Grid2's test mode, unless SetRaidPreviewGroups chose
-- another count. The count is for this session only and is not saved.
local TEST_MAX_GROUPS, TEST_DEFAULT_GROUPS = 8, 4
local testGroups = TEST_DEFAULT_GROUPS
local testColumns -- [col] = { textures and font strings of that group }

-- B31: party preview — 5 cells on the party anchor, re-flowed on every show so
-- the column ↔ row orientation setting is previewed live.
local partyTestFrame, partyTestCells
local function LayoutPartyTest(rdb)
    local spacing = rdb.spacing or 2
    local horizontal = GetPartyDB().horizontal
    local cellW, cellH = rdb.size.x, rdb.size.y
    -- Sized to the cells, with no spacing after the last (review finding 5):
    -- under the BOTTOM rule the frame's edges are what is centred and
    -- aligned, so they must be the cells' edges, as the live header's are.
    if horizontal then
        partyTestFrame:SetSize((cellW + spacing) * TEST_PER_GROUP - spacing, cellH)
    else
        partyTestFrame:SetSize(cellW, (cellH + spacing) * TEST_PER_GROUP - spacing)
    end
    for i, cell in _G.ipairs(partyTestCells) do
        cell:ClearAllPoints()
        if horizontal then
            cell:SetPoint("TOPLEFT", partyTestFrame, "TOPLEFT", (i - 1) * (cellW + spacing), 0)
        else
            cell:SetPoint("TOPLEFT", partyTestFrame, "TOPLEFT", 0, -((i - 1) * (cellH + spacing)))
        end
    end
end

-- Size the raid preview to `testGroups` columns and show only those. Sized to
-- the cells (review finding 5), as the live header sizes itself: 286 x 158
-- for four groups at the default cell, 574 x 158 for eight. The frame's edges
-- are what the anchor rule centres, so they must be the shown cells' edges.
local function LayoutRaidTest(rdb)
    local spacing = rdb.spacing or 2
    testFrame:SetSize((rdb.size.x + spacing) * testGroups - spacing,
        (rdb.size.y + spacing) * TEST_PER_GROUP - spacing)
    for col, regions in _G.ipairs(testColumns) do
        local shown = col <= testGroups
        for _, region in _G.ipairs(regions) do
            region:SetShown(shown)
        end
    end
end

function UnitFrames:ToggleRaidTestMode(show)
    local rdb = GetRaidDB()
    if show then
        if rdb.enabled == false or _G.C_AddOns.IsAddOnLoaded("Grid2") then return end
        if not anchorHolder then return end
        if not testFrame then
            local spacing = rdb.spacing or 2
            local cellW, cellH = rdb.size.x, rdb.size.y
            testFrame = _G.CreateFrame("Frame", nil, _G.UIParent)
            testColumns = {}
            -- Columns mirror the live raid header: cells stack downward, groups
            -- extend rightward (point TOP / columnAnchorPoint LEFT). In a real
            -- group the live cells simply cover preview column 1.
            local n = 0
            for col = 0, TEST_MAX_GROUPS - 1 do
                local regions = {}
                testColumns[col + 1] = regions
                for row = 0, TEST_PER_GROUP - 1 do
                    n = n + 1
                    local cell = testFrame:CreateTexture(nil, "ARTWORK")
                    cell:SetSize(cellW, cellH)
                    cell:SetPoint("TOPLEFT", testFrame, "TOPLEFT",
                        col * (cellW + spacing), -(row * (cellH + spacing)))
                    local color = _G.RAID_CLASS_COLORS[TEST_CLASSES[(n - 1) % #TEST_CLASSES + 1]]
                    cell:SetColorTexture(color.r, color.g, color.b, 0.7)

                    local label = testFrame:CreateFontString(nil, "OVERLAY")
                    label:SetFontObject("SystemFont_Shadow_Small")
                    label:SetTextColor(1, 1, 1)
                    label:SetPoint("BOTTOM", cell, "BOTTOM", 0, 2)
                    if row == 0 then
                        label:SetFormattedText("%s %d", _G.GROUP, col + 1)
                    else
                        label:SetFormattedText("%s %d", _G.RAID, n)
                    end
                    regions[#regions + 1] = cell
                    regions[#regions + 1] = label
                end
            end
        end
        LayoutRaidTest(rdb)
        testFrame:Show()

        if partyAnchor then
            if not partyTestFrame then
                partyTestFrame = _G.CreateFrame("Frame", nil, _G.UIParent)
                partyTestCells = {}
                for i = 1, TEST_PER_GROUP do
                    local cell = partyTestFrame:CreateTexture(nil, "ARTWORK")
                    cell:SetSize(rdb.size.x, rdb.size.y)
                    local color = _G.RAID_CLASS_COLORS[TEST_CLASSES[i]]
                    cell:SetColorTexture(color.r, color.g, color.b, 0.7)

                    local label = partyTestFrame:CreateFontString(nil, "OVERLAY")
                    label:SetFontObject("SystemFont_Shadow_Small")
                    label:SetTextColor(1, 1, 1)
                    label:SetPoint("BOTTOM", cell, "BOTTOM", 0, 2)
                    label:SetFormattedText("%s %d", _G.PARTY, i)
                    partyTestCells[i] = cell
                end
            end
            LayoutPartyTest(rdb)
            partyTestFrame:Show()
        end
        UnitFrames:LayoutGroupPreviews()
    else
        if testFrame then testFrame:Hide() end
        if partyTestFrame then partyTestFrame:Hide() end
    end
end

--- The block a group anchor stands for, when it is shown: the live header
--- while it has members, else the test mode preview. nil when neither is.
--- Used by SaveGroupDrag to keep a block where it was dropped.
function UnitFrames:GetGroupBlockFrame(which)
    local header = which == "raid" and self.raidHeader or self.partyHeader
    if header and header:IsShown() then
        local height = header:GetHeight()
        if height and not _G.issecretvalue(height) and height > 1 then
            return header
        end
    end
    local preview = which == "raid" and testFrame or partyTestFrame
    if preview and preview:IsShown() then
        return preview
    end
end

--- The previews hang from the anchors by the same rule as the headers
--- (design.md, "The header anchor rule"), so config mode shows the block where
--- it will be: centred on the band and growing up under the linked position.
--- Plain frames that nothing secure hangs from, so no queue.
function UnitFrames:LayoutGroupPreviews()
    if testFrame and anchorHolder then
        AnchorHeader(testFrame, anchorHolder, IsLinked("raid"), testGroups)
    end
    if partyTestFrame and partyAnchor then
        AnchorHeader(partyTestFrame, partyAnchor, IsLinked("party"))
    end
end

--- How many groups of five the raid preview shows (layout-blueprint 4.2): 1
--- to 8, the 40-player block at 8; 4 (the 20-player preview) until changed.
--- For this session only, not saved. A shown preview is re-sized at once and
--- stays on its anchor rule, so under the linked position it re-centres on
--- the band as the live header does (LB-D2 b). Plain frames, no queue.
--- RealUI_Dev's `/realdev raidpreview` and `/realdev layoutdump` call it.
--- @param groups number|nil  1 to 8; nil puts back the default
--- @return the count in effect before the call
function UnitFrames:SetRaidPreviewGroups(groups)
    local previous = testGroups
    groups = _G.tonumber(groups) or TEST_DEFAULT_GROUPS
    testGroups = _G.math.max(1, _G.math.min(TEST_MAX_GROUPS, _G.math.floor(groups)))
    if testFrame then
        LayoutRaidTest(GetRaidDB())
        self:LayoutGroupPreviews()
    end
    return previous
end

--- The raid preview's group count (see SetRaidPreviewGroups).
function UnitFrames:GetRaidPreviewGroups()
    return testGroups
end

--[[ Runtime toggle support (config lands in a later task; the plumbing is
     here so enabling/disabling is already reversible). ]]--

function UnitFrames:RefreshRaid()
    local rdb = GetRaidDB()
    if not (self.partyHeader and self.raidHeader) then return end

    -- Live-updatable bits on existing cells (insecure reads only).
    for _, header in _G.ipairs({ self.partyHeader, self.raidHeader }) do
        for i = 1, header:GetNumChildren() do
            local cell = _G.select(i, header:GetChildren())
            if cell and cell.Range then
                cell.Range.outsideAlpha = rdb.rangeAlpha or 0.4
            end
            if cell and cell.Buffs and cell.Buffs._ruiGroupKey then
                _G.pcall(cell.Buffs.SetAuraGroupMaxFrameCount, cell.Buffs,
                    cell.Buffs._ruiGroupKey, rdb.icons.hotsCount or 2)
                ApplyHotFilter(cell.Buffs, rdb.icons.hotsFilter ~= false)
            end
        end
    end
    -- Keep the config-mode preview in sync with the orientation setting.
    if partyTestFrame and partyTestFrame:IsShown() then
        LayoutPartyTest(rdb)
    end

    QueueSecure(function()
        if rdb.enabled == false then
            _G.UnregisterStateDriver(self.partyHeader, "visibility")
            _G.UnregisterStateDriver(self.raidHeader, "visibility")
            self.partyHeader:Hide()
            self.raidHeader:Hide()
            UnitFrames:RestoreBlizzardGroupFrames()
        else
            -- B31: party orientation is deliberately NOT written here. The
            -- attributes are spawn-time: writing them to a live header updates
            -- the stored values without re-flowing the children, leaving the
            -- cells anchored diagonally (verified in game 2026-08-19 — the
            -- attributes read back as LEFT/2/0 on a visible header while the
            -- layout stayed stale). Forcing a re-flow means calling Blizzard's
            -- SecureGroupHeader_Update from an addon, which is exactly the
            -- secure-frame meddling that caused the delve tracker taint, so the
            -- orientation toggle prompts a reload instead (RealUI_Config).
            -- B390: also how the partyShowAlone option applies, no reload. The
            -- driver's own Show and the template's OnShow update are the
            -- accepted route, not the addon-called update ruled out above.
            _G.RegisterStateDriver(self.partyHeader, "visibility", GetPartyVisibility())
            _G.RegisterStateDriver(self.raidHeader, "visibility", RAID_VISIBILITY)
            SuppressBlizzard()
        end
    end)
end
