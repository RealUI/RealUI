local _, private = ...

-- Libs --
local oUF = private.oUF

-- RealUI --
local RealUI = private.RealUI
local db, ndb -- luacheck: ignore

local CombatFader = RealUI:GetModule("CombatFader")
local FramePoint = RealUI:GetModule("FramePoint")

local MODNAME = "UnitFrames"
local UnitFrames = RealUI:NewModule(MODNAME, "AceEvent-3.0", "AceTimer-3.0")
local refreshRetryPending = false

UnitFrames.units = {}

function UnitFrames.GetInitialAnchor(growthX, growthY)
    return ((growthY == "DOWN") and "TOP" or "BOTTOM") .. ((growthX == "LEFT") and "RIGHT" or "LEFT")
end

-- The raid and party cells' mini aura icons (Groups/Raid.lua): oUF 14 aura
-- elements built via frame:CreateAurasElement() + AddGroup. The aura rows on
-- the player, target, focus, target of target, boss and arena frames are
-- RealUI_Auras' (spec aura-setup-review, task 4.1); they reach the frames
-- through AuraHost.lua. Positioning stays the caller's job.
-- The look of every aura button (icon crop, borders, count, time, the
-- duration format) lives in AuraStyle.lua; this hands it the oUF widgets.
local StyleAuraButton = RealUI.StyleAuraButton

-- Width of the two 1px icon borders that sit between any two adjacent aura
-- buttons; see CreateAuraElement.
local AURA_BORDER_PAD = 2

local function AuraPostCreateButton(element, button)
    StyleAuraButton(button, {
        icon = button.Icon,
        cooldown = button.Cooldown,
        count = button.Count,
        time = button.Time,
        border = button.Border,
    }, {
        small = element._ruiSmall,
        size = element._ruiSize,
    })
end

-- settings = {filter, count, size, spacing, growthX, growthY,
--             showDebuffBorder (dispel-type coloring from colors.dispel),
--             disableCooldown (the cells' mini icons: no swipe, no countdown)}
-- The two callers are Groups/Raid.lua's cells. Sort is oUF's default,
-- ExpirationOnly (addon-references/oUF/elements/auras.lua:250).
function UnitFrames.CreateAuraElement(dialog, settings)
    local frameWidth = dialog:GetWidth()
    local element = dialog:CreateAurasElement({
        initialAnchor = UnitFrames.GetInitialAnchor(settings.growthX, settings.growthY),
        growthX = settings.growthX,
        growthY = settings.growthY,
        layoutLimit = frameWidth,
    })
    element.PostCreateButton = AuraPostCreateButton
    -- Read by AuraPostCreateButton, which AddGroup's pre-created pool already
    -- runs, so they are set before AddGroup below. The cells' mini icons have
    -- no cooldown and keep the count where oUF puts it (bottom right), as
    -- before AS-D6 a; with `small` set the look ignores `size`.
    element._ruiSmall = settings.disableCooldown
    element._ruiSize = settings.size
    -- Every aura button carries a 1px black border 1px OUTSIDE its own rect
    -- (Base.CropIcon, in AuraStyle.lua), but the flow layout
    -- spaces the button rects, not the borders. A raw elementSpacing of 2
    -- therefore renders as a 0px visible gap — the two borders eat it. Pad by
    -- the pair of borders that sits between any two neighbours so `spacing`
    -- means the gap the user actually sees, matching the 2px between action
    -- bar icons.
    --
    -- B108, second pass (2026-08-24): the spacing has to go inside `layout`.
    -- `oUF/elements/auras.lua:242-243` reads ONLY `options.layout.elementSpacing`
    -- (falling back to the element attribute `self.elementSpacing`), and
    -- Blizzard's `AddAuraGroup` stores `options.layout` and nothing else
    -- (Blizzard_CustomAuraContainer.lua:312). A top-level `elementSpacing` — which
    -- is what this passed since the element was written — is silently dropped.
    --
    -- So the spacing was never nil-by-accident, it was nil ALWAYS: buttons laid
    -- out flush, and because each one carries a border 1px outside its own rect,
    -- neighbouring borders overlapped rather than merely touched. That is exactly
    -- the "if anything more overlapping" in the beta 10 p3 report, and it means
    -- the first B108 fix moved a number that nothing read.
    local spacing = (settings.spacing or 0) + AURA_BORDER_PAD
    element._ruiGroupKey = element:AddGroup(settings.filter, {
        maxFrameCount = settings.count,
        size = settings.size,
        layout = {
            elementSpacing = spacing,
            lineSpacing = spacing,
        },
        showCount = true,
        -- B19: oUF-owned duration text (button.Time), replacing the cooldown
        -- widget's own countdown numbers which cannot be restyled. Minutes and
        -- hours are shown without decimals so long raid buffs stay narrow.
        showDuration = true,
        durationFormat = RealUI.GetAuraDurationTextFormat(),
        durationFormatter = RealUI.GetAuraDurationFormatter(),
        showDebuffBorder = settings.showDebuffBorder,
        -- B19: PreserveAsset = the engine colors button.Border but never
        -- replaces its asset (see RealUI.StyleAuraButton in AuraStyle.lua).
        dispelBorderStyle = _G.Enum.CustomAuraButtonDispelTypeTextureStyle
            and _G.Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset,
        -- Must be an AddGroup option, not a post-hoc element flag: the intrinsic
        -- pre-creates its button pool during AddGroup, so flags set after
        -- CreateAuraElement returns are too late (raid-cell mini icons).
        disableCooldown = settings.disableCooldown,
    })

    return element
end

local units = {
    "Player",
    "Target",
    "Focus",
    "FocusTarget",
    "Pet",
    "TargetTarget",
}

function UnitFrames:ApplyStatusTextFont(fontString)
    if not fontString then return end

    local misc = db and db.misc or {}
    local mode = misc.statusTextOutline or "outline"

    if mode == "shadow" then
        fontString:SetFontObject("SystemFont_Shadow_Med1")
        return
    end

    -- Start from the shadowed base font, then swap in outline flags.
    fontString:SetFontObject("SystemFont_Shadow_Med1")
    local font, size = fontString:GetFont()
    if not font or not size then
        fontString:SetFontObject("SystemFont_Shadow_Med1_Outline")
        return
    end

    if mode == "thick" then
        fontString:SetFont(font, size, "THICKOUTLINE")
    else
        fontString:SetFont(font, size, "OUTLINE")
    end
end

function UnitFrames:RefreshUnits(event) --luacheck: ignore 561
    -- Swap oUF.colors.health based on alternative bar style (only affects angled bars via UpdateColor override)
    oUF.colors.health = oUF:CreateColor(0.66, 0.22, 0.22)

    -- Profile may not be fully populated on a fresh profile switch; bail and wait for the
    -- next RefreshMod call which will retry once AceDB has settled the new profile.
    if not db.units or not db.overlay then return end

    for i = 1, #units do
        local frame = _G["RealUI" .. units[i] .. "Frame"]
        if not frame then
            self:debug("Unit frame not found:", units[i])
        else
            -- oUF 14 privatized frame.unit; the key derives from our own
            -- units table ("Player" -> "player", "FocusTarget" -> "focustarget")
            local unitKey = units[i]:lower()
            local unitData = UnitFrames[unitKey]

            -- Update class color settings
            if frame.Health then
                local unitDB = db.units[unitKey]
                local hb = unitDB and unitDB.healthBar
                local colorByClass = db.overlay.classColor or (hb and hb.colorForegroundByClass)
                frame.Health.colorClass = colorByClass
                frame.Health.colorReaction = colorByClass
                frame.Health.colorHealth = not colorByClass

                -- Update alternative bar style
                if frame.Health and frame.Health.bg then
                    if db.misc.alternativeBarStyle then
                        if not frame.HealthBG then
                            -- Create HealthBG on demand
                            local unitData2 = UnitFrames[unitKey]
                            if unitData2 and unitData2.health and unitData2.health.leftVertex then
                                local HealthBG = frame:CreateAngle("StatusBar", nil, frame.overlay)
                                HealthBG:SetAngleVertex(unitData2.health.leftVertex, unitData2.health.rightVertex)
                                -- The angle SetSize adds the height to the width it
                                -- is given, and Health:GetWidth() already includes
                                -- it; take it off or the background is one
                                -- bar-height wider than the health bar
                                local healthHeight = frame.Health:GetHeight()
                                HealthBG:SetSize(frame.Health:GetWidth() - healthHeight, healthHeight)
                                HealthBG:SetPoint("TOP"..(unitData2.health.point or "RIGHT"), frame)
                                HealthBG:SetFrameLevel(frame.Health:GetFrameLevel() - 1)
                                HealthBG.top:Hide()
                                HealthBG.bottom:Hide()
                                HealthBG.left:Hide()
                                HealthBG.right:Hide()
                                HealthBG:SetMinMaxValues(0, 1)
                                HealthBG:SetValue(1)
                                frame.Health:SetBackgroundBar(HealthBG)
                                frame.HealthBG = HealthBG
                            end
                        else
                            frame.HealthBG:Show()
                        end

                        -- Re-apply background color every refresh (not just at creation)
                        -- so "Background Color" / "Class Color Background" changes take
                        -- effect immediately, and honor colorBackgroundByClass the same
                        -- way the foreground bar honors colorForegroundByClass.
                        if frame.HealthBG then
                            local bgOpacity = (hb and hb.backgroundOpacity) or 1.0
                            local bgColor
                            if hb and hb.colorBackgroundByClass then
                                local _, class = _G.UnitClass(unitKey)
                                bgColor = class and frame.colors and frame.colors.class[class]
                            end
                            if bgColor then
                                local r, g, b = bgColor:GetRGB()
                                frame.HealthBG:SetStatusBarColor(r, g, b, bgOpacity)
                            else
                                local c = (hb and hb.background) or {0.78, 0.15, 0.15}
                                frame.HealthBG:SetStatusBarColor(c[1], c[2], c[3], bgOpacity)
                            end
                        end
                    elseif frame.HealthBG then
                        frame.HealthBG:Hide()
                    end
                end

                -- Force oUF to re-run color logic (Health.UpdateColor) immediately with
                -- the flags/style just set above, instead of waiting for the next
                -- natural health-update event (UNIT_HEALTH, etc). Without this, color
                -- config changes only visibly apply once something else happens to
                -- trigger a health update (e.g. taking damage).
                if frame.Health.ForceUpdate then
                    frame.Health:ForceUpdate()
                end

                -- Update fill direction (shared rule: natural side, parent
                -- inheritance for pet/targettarget, per-unit toggle)
                if frame.Health.SetReverseFill then
                    frame.Health:SetReverseFill(UnitFrames.GetReverseFill(unitKey, unitData and unitData.health))
                end

                -- Retag health text
                if frame.Health.text then
                    self:ApplyStatusTextFont(frame.Health.text)
                    frame:Untag(frame.Health.text)
                    frame:Tag(frame.Health.text, UnitFrames.GetHealthTagString(db.misc.statusText))
                end
            end

            -- Update power fill direction and retag power text
            if frame.Power then
                local pInfo = unitData and unitData.power

                -- Update alternative bar style (mirrors the Health block above)
                if db.misc.alternativeBarStyle then
                    if not frame.PowerBG then
                        -- Create PowerBG on demand (style enabled mid-session)
                        if pInfo and pInfo.leftVertex and frame.CreateAngle and frame.Health then
                            local hbUnitDB = db.units[unitKey]
                            local healthHeightPct = (hbUnitDB and hbUnitDB.healthHeight) or 0.6
                            local pWidth = RealUI.Round(frame:GetWidth() * 0.9)
                            local pHeight = RealUI.Round((frame:GetHeight() - 3) * (1 - healthHeightPct))
                            local xOffset = frame.Health:GetHeight() - pHeight
                            local PowerBG = frame:CreateAngle("StatusBar", nil, frame.overlay)
                            PowerBG:SetSize(pWidth, pHeight)
                            PowerBG:SetPoint("BOTTOM"..(pInfo.point or "LEFT"), frame, pInfo.point == "RIGHT" and -xOffset or xOffset, 0)
                            PowerBG:SetAngleVertex(pInfo.leftVertex, pInfo.rightVertex)
                            PowerBG:SetReverseFill(UnitFrames.GetReverseFill(unitKey, pInfo))
                            PowerBG:SetFrameLevel(frame.Power:GetFrameLevel() - 1)
                            PowerBG.top:Hide()
                            PowerBG.bottom:Hide()
                            PowerBG.left:Hide()
                            PowerBG.right:Hide()
                            PowerBG:SetMinMaxValues(0, 1)
                            PowerBG:SetValue(1)
                            frame.Power:SetBackgroundBar(PowerBG)
                            frame.PowerBG = PowerBG
                        end
                    else
                        frame.PowerBG:Show()
                    end
                elseif frame.PowerBG then
                    frame.PowerBG:Hide()
                end

                -- Fill direction goes first: the angled bar's SetReverseFill
                -- re-anchors the fill and leaves the angled end to the next
                -- value update, which is the ForceUpdate below (B238)
                if frame.Power.SetReverseFill then
                    frame.Power:SetReverseFill(UnitFrames.GetReverseFill(unitKey, pInfo))
                end

                -- Re-run color logic now (PostUpdateColor repaints the fill
                -- dark and recolors PowerBG) instead of waiting for the next
                -- natural power event
                if frame.Power.ForceUpdate then
                    frame.Power:ForceUpdate()
                end

                if frame.Power.text then
                    self:ApplyStatusTextFont(frame.Power.text)
                    frame:Untag(frame.Power.text)
                    local _, powerType = _G.UnitPowerType(unitKey)
                    frame:Tag(frame.Power.text, UnitFrames.GetPowerTagString(db.misc.statusText, powerType))
                end
            end

            -- Private auras: RealUI_Auras' anchor row since 4.3.0
            -- (aura-setup-review 6.1, AS-D12 a), not an oUF element here.

            -- Toggle Health Prediction sub-widgets
            if frame.Health then
                local predictionWidgets = {"HealingAll", "DamageAbsorb", "HealAbsorb"}
                for _, wn in ipairs(predictionWidgets) do
                    local widget = frame.Health[wn]
                    if widget then
                        if db.misc.showPrediction then
                            widget:Show()
                        else
                            widget:Hide()
                        end
                    end
                end
            end

            frame:UpdateAllElements(event)
        end
    end

    -- Refresh boss frames
    for i = 1, 5 do
        local frame = _G["RealUIBossFrame" .. i]
        if frame then
            -- B56: live-apply the alt-power-only toggle (UpdateAllElements
            -- below re-runs the Power update with the new flag)
            if frame.Power then
                frame.Power.displayAltPowerOnly = (db.boss and db.boss.altPowerOnly) or nil
            end

            if frame.Health then
                local hb = db.units.boss and db.units.boss.healthBar
                local colorByClass = db.overlay.classColor or (hb and hb.colorForegroundByClass)
                frame.Health.colorClass = colorByClass
                frame.Health.colorReaction = colorByClass
                frame.Health.colorHealth = not colorByClass

                -- Update alternative bar style on boss frames
                if frame.HealthBG then
                    if db.misc.alternativeBarStyle then
                        frame.HealthBG:Show()
                    else
                        frame.HealthBG:Hide()
                    end
                end

                if frame.Health.text then
                    frame:Untag(frame.Health.text)
                    frame:Tag(frame.Health.text, UnitFrames.GetHealthTagString(db.misc.statusText))
                end
            end

            -- B56: cast bar and target highlight toggles, live
            local castbar = frame._ruiCastbar
            if castbar and db.boss then
                local want = db.boss.showCastbar ~= false
                if want and not frame.Castbar then
                    frame.Castbar = castbar
                    frame:EnableElement("Castbar")
                elseif not want and frame.Castbar then
                    frame:DisableElement("Castbar")
                    frame.Castbar = nil
                    castbar:Hide()
                end
            end
            if frame.TargetHighlight and db.boss then
                frame.showTargetHighlight = db.boss.targetHighlight ~= false
                UnitFrames.UpdateBossTargetHighlight(frame)
            end

            frame:UpdateAllElements(event)
        end
    end

    -- Refresh arena frames
    for i = 1, 5 do
        local frame = _G["RealUIArenaFrame" .. i]
        if frame then
            if frame.Health then
                frame.Health.colorClass = db.overlay.classColor
                frame.Health.colorReaction = db.overlay.classColor
                frame.Health.colorHealth = not db.overlay.classColor

                if frame.Health.text then
                    frame:Untag(frame.Health.text)
                    frame:Tag(frame.Health.text, UnitFrames.GetHealthTagString(db.misc.statusText))
                end
            end

            frame:UpdateAllElements(event)
        end
    end
end

-- B389: redraw the name texts after a setting the name tag reads changes
-- (Class Colored Names). [realui:name] listens only to UNIT_NAME_UPDATE, so
-- nothing else repaints it until the unit changes or /reload. Only the Name
-- font strings: RefreshUnits would also retag the status texts and
-- force-update the bars. UpdateTag only sets text, so it is safe in combat.
-- Hidden frames are skipped, as oUF's own tag events do; their OnShow runs
-- UpdateAllElements, which includes the tags.
local function UpdateNameTag(frame)
    local name = frame and frame.Name
    if name and name.UpdateTag and name:IsVisible() then
        name:UpdateTag()
    end
end

function UnitFrames:RefreshNameTags()
    for i = 1, #units do
        UpdateNameTag(_G["RealUI" .. units[i] .. "Frame"])
    end
    for i = 1, 5 do
        UpdateNameTag(_G["RealUIBossFrame" .. i])
        UpdateNameTag(_G["RealUIArenaFrame" .. i])
    end
end

UnitFrames.steppoints = {
    default = {0.35, 0.25},
    health = {
        HUNTER  = {0.8, 0.2},
        PALADIN = {0.4, 0.2},
        WARRIOR = {0.35, 0.2},
    },
    power = {
        MAGE    = {0.7, 0.25},
        WARLOCK = {0.6, 0.4},
    },
}

local unitGroups = {
    Arena = 5,
    Boss = 5,
}
function RealUI:DemoUnitGroup(unitType, toggle)
    local baseName = "RealUI" .. unitType .. "Frame"
    for i = 1, unitGroups[unitType] do
        local frame = _G[baseName .. i]
        if frame then
            -- oUF 14: the unit attribute swap is still honoured (the
            -- attribute driver rewrites __unit and updates all elements);
            -- the old direct frame.unit writes were inert and are gone.
            -- _ruiRealUnit is RealUI-owned (was __realunit — one capital
            -- letter from oUF's private __realUnit).
            if toggle then
                if not frame._ruiRealUnit then
                    frame._ruiRealUnit = frame:GetAttribute("unit")
                    frame:SetAttribute("unit", "player")
                    frame:Show()
                end
            else
                if frame._ruiRealUnit then
                    frame:SetAttribute("unit", frame._ruiRealUnit)
                    frame._ruiRealUnit = nil
                    frame:Hide()
                end
            end
        end
    end
end

----------------------------
------ Initialization ------
----------------------------
function UnitFrames:RefreshMod()
    db = self.db.profile
    ndb = RealUI.db.profile
    self.layoutSize = RealUI.cLayout or RealUI.db.char.layout.current or 1

    -- A profile seen for the first time on 4.3.0 moves its old group
    -- positions into the per-layout tables before anything reads them
    -- (layout-blueprint 5.5). Data only; safe before the frames exist.
    self:MoveOldGroupPositions()

    -- During early login, profile updates can fire before oUF frames are spawned.
    -- Delay one tick so frame reposition/refresh does not run against nil frames.
    if not _G.RealUIPlayerFrame then
        if not refreshRetryPending then
            refreshRetryPending = true
            self:ScheduleTimer(function()
                refreshRetryPending = false
                if self:IsEnabled() then
                    self:RefreshMod()
                end
            end, 0.5)
        end
        return
    end

    -- Reposition unit frames for the new layout
    self:RepositionFrames()

    -- Resize unit frames if layoutSize changed since they were spawned
    self:ResizeFrames()

    -- The group link and anchors for the layout now current (layout-blueprint
    -- 5.4): the fallback rectangle depends on the layout, an unmoved anchor
    -- takes this layout's default, a dragged one the position saved for this
    -- layout, and each header its anchor rule. Both queue in combat.
    self:UpdateGroupLink()
    self:UpdateGroupAnchors()

    self:RefreshUnits("RefreshMod")
end

--- Size a boss or arena frame, and frame 1's mover with it (Fable review
--- round 3, NOTE 1). A dragged frame 1 hangs CENTER on its mover
--- (FramePoint), and the mover is otherwise sized only at the spawn and at a
--- drag's start, so after a switch into a profile with a drag the column
--- stood half the size difference off where it was dropped, and
--- TargetDragRoom read the same error. One call through the group queue
--- (round 3b): the frames are secure and the mover a secure frame hangs on is
--- anchor-restricted, so in combat both wait for the end of combat together.
local function SizeColumnFrame(mod, frame, width, height, withMover)
    local mover = withMover and FramePoint:GetMover(mod, frame)
    local function Size()
        frame:SetSize(width, height)
        if mover then mover:SetSize(width, height) end
    end
    if mod.QueueSecure then
        mod.QueueSecure(Size)
    else
        Size()
    end
end

function UnitFrames:ResizeFrames()
    local sizeMod = self.layoutSize == 1 and 0.85 or 1
    local round = RealUI.Round

    for i = 1, #units do
        local frame = _G["RealUI" .. units[i] .. "Frame"]
        if frame then
            local unitKey = units[i]:lower() -- oUF 14: frame.unit privatized
            local unitDB = db.units[unitKey]
            if unitDB and unitDB.size then
                local width = round(unitDB.size.x * sizeMod)
                local height = round(unitDB.size.y * sizeMod)
                if frame.ApplySize then
                    frame:ApplySize(width, height)
                else
                    frame:SetSize(width - 2, height - 2)
                end
            end
        end
    end

    -- Resize boss and arena frames. Their bars are not angled, so, as at the
    -- spawn (Shared.lua, "Account for backdrop borders"), the frame is the
    -- setting less 2 each way: the same size after a login and after a
    -- switch (B298, LB-D27 a).
    for i = 1, 5 do
        local frame = _G["RealUIBossFrame" .. i]
        if frame then
            local unitDB = db.units.boss
            if unitDB and unitDB.size then
                local width = round(unitDB.size.x * sizeMod)
                local height = round(unitDB.size.y * sizeMod)
                SizeColumnFrame(self, frame, width - 2, height - 2, i == 1)
            end
        end
    end

    for i = 1, 5 do
        local frame = _G["RealUIArenaFrame" .. i]
        if frame then
            local unitDB = db.units.arena
            if unitDB and unitDB.size then
                local width = round(unitDB.size.x * sizeMod)
                local height = round(unitDB.size.y * sizeMod)
                SizeColumnFrame(self, frame, width - 2, height - 2, i == 1)
                -- B320: the trinket icon is as high as the frame
                -- (Groups/Arena.lua CreateTrinket), sized at the spawn only;
                -- it follows the frame here, in the same queue.
                local trinket = frame.Trinket
                if trinket then
                    local size = height - 2
                    local function SizeTrinket() trinket:SetSize(size, size) end
                    if self.QueueSecure then self.QueueSecure(SizeTrinket) else SizeTrinket() end
                end
            end
        end
    end
end

function UnitFrames:OnProfileUpdate(event, profile)
    -- Profile changed, refresh unit frames for the new profile's settings
    self:RefreshMod()
end

--[[ Boss and arena frames (spec layout-blueprint, group 6; LB-D7 a, LB-D8 a,
     LB-D15).

     Two positions, one setting for both kinds: "edge", the screen edge on the
     boss positioner and its sliders, as before 4.3.0; and "target", the column
     beside the target frame. The value is `boss.placement` in this profile, with
     no default value, so a profile that never chose follows the account default
     (`db.global.layoutDefaults.boss`, written by the bossNearTarget new-defaults
     item and the wizard), else "edge". Existing profiles keep the screen edge;
     nothing is migrated (LB-D15).

     The near-target position is data: anchor points, offsets, growth, the side
     the aura rows hang on and the room they have. The code reads these fields
     and names no side itself (Requirement 7.4). x is the gap from the target's
     right edge, y frame 1's top above the target's top; both are baked from
     session B (task 8.3, M5). auraRoom is the gap less the 4 the aura rows
     stand off the frame. ]]
local BOSS_NEAR_TARGET = {
    [1] = { point = "TOPLEFT", relPoint = "TOPRIGHT", x = 110, y = 28, grow = "DOWN", auraSide = "LEFT", auraRoom = 106 },
    [2] = { point = "TOPLEFT", relPoint = "TOPRIGHT", x = 56,  y = 28, grow = "DOWN", auraSide = "LEFT", auraRoom = 52 },
}
UnitFrames.BOSS_NEAR_TARGET = BOSS_NEAR_TARGET

local VALID_BOSS_PLACEMENT = { target = true, edge = true }
local BOSS_FRAME_NAMES = { boss = "RealUIBossFrame", arena = "RealUIArenaFrame" }

--- The boss and arena position in effect: the profile's value, then the
--- account default, then "edge"; an unknown value at either step counts as
--- absent.
function UnitFrames:GetBossPlacement()
    local profile = self.db and self.db.profile
    local own = profile and profile.boss and profile.boss.placement
    if VALID_BOSS_PLACEMENT[own] then return own end
    return self:GetBossPlacementDefault()
end

--- The account default on its own, and whether this profile has a choice that
--- wins over it (SP-D8: the Boss and arena tab shows both).
function UnitFrames:GetBossPlacementDefault()
    local account = RealUI:GetLayoutDefault("boss")
    return VALID_BOSS_PLACEMENT[account] and account or "edge"
end
function UnitFrames:HasOwnBossPlacement()
    local profile = self.db and self.db.profile
    return VALID_BOSS_PLACEMENT[profile and profile.boss and profile.boss.placement] or false
end

--- The near-target definition for the current layout; a missing entry falls
--- back to layout 1's.
function UnitFrames:GetBossNearTarget()
    local layoutId = (RealUI.cLayout == 2) and 2 or 1
    return BOSS_NEAR_TARGET[layoutId] or BOSS_NEAR_TARGET[1]
end

--- Whether the column stands next to the target right now: "target" in
--- effect and the target frame exists. Every reader of the near-target
--- definition goes through this, so the anchor, the growth, the aura side and
--- the aura room always agree (review note 15). The aura room also asks
--- IsBossColumnOnScreen: a column dragged on the screen stands where it was
--- dropped, not beside the target.
function UnitFrames:IsBossNearTarget()
    return self:GetBossPlacement() == "target" and _G.RealUITargetFrame ~= nil
end

--- Whether a boss or arena column holds a drag saved on the screen: FramePoint
--- restores a frame whose `framePoint` holds `x` (FramePoint:RestorePosition),
--- and such a drag is kept under either placement (ClearTargetDrag below
--- clears only the other kind). A drag saved under "Next to target" carries
--- `anchorTo = "target"` (OnMoverDragStop): an offset from the target frame,
--- still beside it, so it is not one of these.
--- @param unitKey "boss" or "arena"
function UnitFrames:IsBossColumnOnScreen(unitKey)
    local unitDB = db and db.units and db.units[unitKey]
    local framePoint = unitDB and unitDB.framePoint
    return _G.type(framePoint) == "table" and framePoint.x ~= nil
        and framePoint.anchorTo ~= "target"
end

--- Where frame 1 of a column goes: point, relative frame, relative point, x, y.
--- Under "target" the definition's anchor on RealUITargetFrame; under "edge",
--- or while the target frame does not exist yet, the boss positioner as
--- before 4.3.0 (the RefreshMod retry places it again once the target frame
--- is there).
function UnitFrames:GetBossAnchor()
    if self:IsBossNearTarget() then
        local def = self:GetBossNearTarget()
        return def.point, _G.RealUITargetFrame, def.relPoint, def.x, def.y
    end
    local positions = db and db.positions and (db.positions[self.layoutSize] or db.positions[1])
    local boss = positions and positions.boss or { x = 0, y = 0 }
    return "RIGHT", "RealUIPositionersBossFrames", "LEFT", boss.x, boss.y
end

--- How frames 2 to 5 of a column chain: the definition's `grow` under
--- "target" (while frame 1 hangs on the target frame), "DOWN" under "edge".
function UnitFrames:GetBossGrow()
    if self:IsBossNearTarget() then
        return self:GetBossNearTarget().grow or "DOWN"
    end
    return "DOWN"
end

--- Chain frames 2 to 5 of a column on frame 1 by GetBossGrow, `boss.gap`
--- apart. Part of the one placement path: PlaceBossColumn and the spawn
--- (Groups/Boss.lua, Groups/Arena.lua) use it. The caller keeps it out of
--- combat (the frames are secure unit frames).
--- @param kind "boss" or "arena"
function UnitFrames:ChainBossColumn(kind)
    local prefix = BOSS_FRAME_NAMES[kind]
    if not prefix then return end
    local grow = self:GetBossGrow()
    local gap = (db and db.boss and db.boss.gap) or 15
    for i = 2, 5 do
        local frame = _G[prefix .. i]
        local previous = _G[prefix .. (i - 1)]
        if frame and previous then
            frame:ClearAllPoints()
            if grow == "UP" then
                frame:SetPoint("BOTTOM", previous, "TOP", 0, gap)
            else
                frame:SetPoint("TOP", previous, "BOTTOM", 0, -gap)
            end
        end
    end
end

--- Place the boss or arena column (layout-blueprint 6.2): frame 1 on
--- GetBossAnchor, frames 2 to 5 chained (ChainBossColumn). Called from
--- RepositionFrames on every layout and profile switch; the spawn sets frame
--- 1's first point from GetBossAnchor itself, before FramePoint restores a
--- saved drag. The frames are secure unit frames, so this runs out of combat,
--- through the group queue in combat (Groups/Raid.lua's QueueSecure). Frame
--- 1's mover gets the same anchor as its default, so config mode shows it
--- where the frame is; a saved drag still wins: RepositionFrames ends in
--- FramePoint:RestorePosition, which hangs a dragged frame back on its mover.
--- @param kind "boss" or "arena"
function UnitFrames:PlaceBossColumn(kind)
    local prefix = BOSS_FRAME_NAMES[kind]
    if not prefix then return end
    local function Place()
        local first = _G[prefix .. 1]
        if not first then return end
        local point, relativeTo, relPoint, x, y = self:GetBossAnchor()
        first:ClearAllPoints()
        first:SetPoint(point, relativeTo, relPoint, x, y)
        self:ChainBossColumn(kind)
        if _G.type(relativeTo) == "string" then
            relativeTo = _G[relativeTo]
        end
        if relativeTo then
            FramePoint:SetDefaultAnchor(self, first, point, relativeTo, relPoint, x, y)
        end
    end
    if self.QueueSecure then
        self.QueueSecure(Place)
    else
        Place()
    end
end

--- The room the aura rows of a boss or arena frame have beside the frame
--- (layout-blueprint 6.3): the definition's auraRoom while the column stands
--- next to the target, nil (no limit) under "edge", while the target frame
--- does not exist, for a column dragged on the screen, and for any other unit. RealUI_Auras
--- reads it when it builds the rows (Rows.lua caps a SIDE row's wrap width at
--- it and stacks the second row under the first; a SIDEFAR row takes the
--- outer side only while a room is reported). The side is GetAuraSide
--- (AuraHost.lua).
---
--- A column dragged on the screen reports no room (Fable review of AS-D30,
--- SHOULD 1): such a drag is kept when the placement becomes "target" (the
--- `bossNearTarget` item clears none), and the column stays where it was
--- dropped, near the right screen edge say, where a SIDEFAR row pushed right
--- of it would leave the screen. Without a room its rows stand as at the
--- screen edge: both on the inner side, the left, uncapped.
---
--- A column dragged under "Next to target" still stands beside the target
--- and moves with it, but at the drag's gap, not the definition's (Fable
--- review round 2). The definition's room would let the inner row overlap the
--- target after a drag towards it, so the room is the drag's own gap less the
--- same stand-off (TargetDragRoom).
function UnitFrames:GetAuraRoom(unitKey)
    if (unitKey == "boss" or unitKey == "arena") and self:IsBossNearTarget()
            and not self:IsBossColumnOnScreen(unitKey) then
        return self:TargetDragRoom(unitKey, self:GetBossNearTarget())
    end
    return nil
end

--- The room of a column next to the target: the definition's auraRoom, or,
--- for a drag saved under "Next to target", the drag's gap less the
--- definition's stand-off (def.x - def.auraRoom, 4). OnMoverDragStop saves
--- such a drag at the definition's point (TOPLEFT) from the same point of the
--- target frame, so the gap is `x` less the target frame's width; the boss,
--- arena and target frames share UIParent's scale. A gap of the stand-off or
--- less (the column dragged onto the target or to its left) reports no room.
--- @param unitKey "boss" or "arena"
--- @param def the layout's BOSS_NEAR_TARGET entry
function UnitFrames:TargetDragRoom(unitKey, def)
    local unitDB = db and db.units and db.units[unitKey]
    local framePoint = unitDB and unitDB.framePoint
    local target = _G.RealUITargetFrame
    if not (_G.type(framePoint) == "table" and framePoint.anchorTo == "target"
            and _G.type(framePoint.x) == "number" and framePoint.point == def.point and target) then
        return def.auraRoom
    end
    local room = framePoint.x - target:GetWidth() - (def.x - def.auraRoom)
    if room <= 0 then return nil end
    return room
end

--- The side the aura rows of a boss or arena frame hang on: the definition's
--- auraSide next to the target ("LEFT" since LB-D7 a), "LEFT" otherwise.
--- AuraHost.lua's GetAuraSide answers the host interface with it.
function UnitFrames:GetBossAuraSide()
    if self:IsBossNearTarget() then
        return self:GetBossNearTarget().auraSide or "LEFT"
    end
    return "LEFT"
end

--[[ The "Boss and arena position" choice (layout-blueprint 6.5; LB-D22 covers
     it: applied at once, the choice in one place). The select in
     RealUI_Config/ConfigBar.lua calls this and nothing else.

     - Writes this profile's `boss.placement`.
     - Clears a boss or arena drag saved as an offset from the target frame
       (review finding 12): under "Screen edge" it would still win and the
       select would do nothing. A position dragged on the screen
       (`anchorTo` unset or "screen") is kept, under either choice.
     - Places both columns, restores saved drags and asks RealUI_Auras to
       rebuild the rows (the side and the room follow the choice). Out of
       combat at once; in combat the frames' part waits in the group queue
       for the end of combat (the rows' part in RealUI_Auras' own queue). The
       select prints the one chat line for that case. ]]
local function ClearTargetDrag(unitKey)
    local unitDB = db and db.units and db.units[unitKey]
    local framePoint = unitDB and unitDB.framePoint
    if _G.type(framePoint) == "table" and framePoint.anchorTo == "target" then
        _G.wipe(framePoint)
        return true
    end
    return false
end

--- @param value "target" or "edge", nil to follow the account default
--- @return true when the value was valid and written
function UnitFrames:SetBossPlacement(value)
    if value ~= nil and not VALID_BOSS_PLACEMENT[value] then return false end
    local profile = self.db and self.db.profile
    if not (profile and profile.boss) then return false end
    profile.boss.placement = value

    ClearTargetDrag("boss")
    ClearTargetDrag("arena")

    self:PlaceBossColumn("boss")
    self:PlaceBossColumn("arena")
    -- After the placement, through the same queue: the restore also touches
    -- the player and target frames' movers, which are not queued themselves.
    local function Restore() FramePoint:RestorePosition(self) end
    if self.QueueSecure then
        self.QueueSecure(Restore)
    else
        Restore()
    end
    local Auras = _G.RealUI_Auras
    if Auras and Auras.RequestRefresh then
        Auras:RequestRefresh()
    end
    return true
end

--[[ LB-D30 a: the Boss and arena tab's "Reset position". Clears a boss and an
     arena drag of either kind on the profile in use: an offset from the target
     (FramePoint's save) or a screen position (LibWindow's x, y, point, scale).
     Both live in the unit's `framePoint`, which LibWindow holds by reference,
     so it is wiped in place, as ResetPositions does. Then both columns go to
     the chosen position through SetBossPlacement's path: PlaceBossColumn sets
     frame 1's anchor (taking it off its mover) and gives the mover its default
     (SetDefaultAnchor; with nothing saved the mover goes there), the queued
     restore, and the rows' refresh. With the stock profiles the other
     layout's profile keeps its drags, as the Party / Raid tab's reset keeps
     the other layout's (one custom profile on both layouts is cleared for
     both). The select
     still clears only a target drag (SetBossPlacement). ]]
local function HoldsBossDrag(unitKey)
    local unitDB = db and db.units and db.units[unitKey]
    local framePoint = unitDB and unitDB.framePoint
    return _G.type(framePoint) == "table" and _G.next(framePoint) ~= nil
end

--- Does this profile hold a boss or arena drag (the button's enabled state)?
function UnitFrames:HasBossDrag()
    return HoldsBossDrag("boss") or HoldsBossDrag("arena")
end

function UnitFrames:ResetBossPositions()
    for _, unitKey in _G.ipairs({ "boss", "arena" }) do
        if HoldsBossDrag(unitKey) then
            _G.wipe(db.units[unitKey].framePoint)
        end
    end
    self:PlaceBossColumn("boss")
    self:PlaceBossColumn("arena")
    local function Restore() FramePoint:RestorePosition(self) end
    if self.QueueSecure then
        self.QueueSecure(Restore)
    else
        Restore()
    end
    self:RefreshBossRows()
end

--[[ B353: the "Reset position" of the Pet, Focus, Target of Target and Focus
     Target tabs. These four take their default anchor from another unit frame
     (Units/Pet.lua, Focus.lua, TargetTarget.lua, FocusTarget.lua), so the
     General page's re-attach (FramePoint:ReattachToPositioners, positioner
     frames only) skips them: once dragged or pinned, their saved `framePoint`
     kept the X/Y offset boxes disabled for good.

     The reset wipes the unit's `framePoint` on the profile in use, in place
     (LibWindow holds it by reference, and FramePoint's PlaceFrame only goes
     to the default anchor when the table is empty; a table holding `point`
     or `scale` alone would be centred by LibWindow). Then RepositionFrames
     puts the frame back on its partner at this layout's offsets, off its
     mover, as for a frame never dragged, and the mover gets that same anchor
     as its default (SetDefaultAnchor) so config mode shows it on the frame.
     The spawn-time default alone would hold the offsets of the layout that
     was active at login.

     The undo is session-only, like the re-attach's: one entry per unit, the
     wiped keys (`anchorTo` with them) and the table they came from. It is
     offered only on that profile's table, and only while the table is still
     empty: after a layout switch it would write into the other profile, after
     a new drag it would overwrite it. Out of combat at once, else through the
     group queue (the frames are secure unit frames). ]]
local FOLLOWER_FRAMES = {
    pet = "RealUIPetFrame",
    focus = "RealUIFocusFrame",
    targettarget = "RealUITargetTargetFrame",
    focustarget = "RealUIFocusTargetFrame",
}
local followerUndo = {}

local function GetFollowerFramePoint(unitKey)
    if not FOLLOWER_FRAMES[unitKey] then return nil end
    local unitDB = db and db.units and db.units[unitKey]
    local framePoint = unitDB and unitDB.framePoint
    return _G.type(framePoint) == "table" and framePoint or nil
end

local function RunSecure(fn)
    if UnitFrames.QueueSecure then
        UnitFrames.QueueSecure(fn)
    else
        fn()
    end
end

--- Is this one of the four frames with a per-unit Reset position?
function UnitFrames:IsFollowerUnit(unitKey)
    return FOLLOWER_FRAMES[unitKey] ~= nil
end

--- Does this profile hold a drag or pin for the unit (the button's state)?
function UnitFrames:HasFollowerDrag(unitKey)
    local framePoint = GetFollowerFramePoint(unitKey)
    return framePoint ~= nil and _G.next(framePoint) ~= nil
end

--- Is the unit's last reset still undoable here (same profile, nothing saved since)?
function UnitFrames:CanUndoFollowerReset(unitKey)
    local entry = followerUndo[unitKey]
    local framePoint = GetFollowerFramePoint(unitKey)
    return entry ~= nil and entry.config == framePoint and _G.next(framePoint) == nil
end

--- @return true when there was something to clear
function UnitFrames:ResetFollowerPosition(unitKey)
    if not self:HasFollowerDrag(unitKey) then return false end
    local framePoint = GetFollowerFramePoint(unitKey)
    local saved = {}
    for key, value in _G.next, framePoint do
        saved[key] = value
    end
    followerUndo[unitKey] = { config = framePoint, saved = saved }
    _G.wipe(framePoint)

    RunSecure(function()
        self:RepositionFrames()
        local frame = _G[FOLLOWER_FRAMES[unitKey]]
        local point, relativeTo, relativePoint, x, y
        if frame then
            point, relativeTo, relativePoint, x, y = frame:GetPoint(1)
        end
        -- Not re-anchored (no positions for this layout): the frame still
        -- hangs on its mover, which must not become its own default.
        if point and relativeTo and relativeTo ~= FramePoint:GetMover(self, frame) then
            FramePoint:SetDefaultAnchor(self, frame, point, relativeTo, relativePoint, x, y)
        end
    end)
    return true
end

--- @return true when the saved position was put back
function UnitFrames:UndoFollowerReset(unitKey)
    if not self:CanUndoFollowerReset(unitKey) then return false end
    local entry = followerUndo[unitKey]
    followerUndo[unitKey] = nil
    for key, value in _G.next, entry.saved do
        entry.config[key] = value
    end
    -- Hangs the frame back on its mover and places the mover: pinned first,
    -- else LibWindow's saved screen position.
    RunSecure(function() FramePoint:RestorePosition(self) end)
    return true
end

function UnitFrames:RepositionFrames()
    -- Get the positioner frame and force it to update its layout
    local positioner = _G["RealUIPositionersUnitFrames"]
    if positioner then
        -- Force the positioner frame to update its size/position immediately
        positioner:SetScript("OnUpdate", nil)  -- Clear any pending updates
        positioner:GetCenter()  -- Force layout calculation
    end

    -- Reposition player frame
    local player = _G["RealUIPlayerFrame"]
    if player and db.positions[self.layoutSize] then
        player:ClearAllPoints()
        player:SetPoint("RIGHT", "RealUIPositionersUnitFrames", "LEFT",
            db.positions[self.layoutSize].player.x,
            db.positions[self.layoutSize].player.y)
    end

    -- Reposition target frame
    local target = _G["RealUITargetFrame"]
    if target and db.positions[self.layoutSize] then
        target:ClearAllPoints()
        target:SetPoint("LEFT", "RealUIPositionersUnitFrames", "RIGHT",
            db.positions[self.layoutSize].target.x,
            db.positions[self.layoutSize].target.y)
    end

    -- Reposition pet frame (anchored to player)
    local pet = _G["RealUIPetFrame"]
    if pet and db.positions[self.layoutSize] then
        pet:ClearAllPoints()
        pet:SetPoint("BOTTOMLEFT", "RealUIPlayerFrame",
            db.positions[self.layoutSize].pet.x,
            db.positions[self.layoutSize].pet.y)
    end

    -- Reposition focus frame (anchored to player)
    local focus = _G["RealUIFocusFrame"]
    if focus and db.positions[self.layoutSize] then
        focus:ClearAllPoints()
        focus:SetPoint("BOTTOMLEFT", "RealUIPlayerFrame",
            db.positions[self.layoutSize].focus.x,
            db.positions[self.layoutSize].focus.y)
    end

    -- Reposition focustarget frame (anchored to focus)
    local focustarget = _G["RealUIFocusTargetFrame"]
    if focustarget and db.positions[self.layoutSize] then
        focustarget:ClearAllPoints()
        focustarget:SetPoint("TOPLEFT", "RealUIFocusFrame", "BOTTOMLEFT",
            db.positions[self.layoutSize].focustarget.x,
            db.positions[self.layoutSize].focustarget.y)
    end

    -- Reposition targettarget frame (anchored to target)
    local targettarget = _G["RealUITargetTargetFrame"]
    if targettarget and db.positions[self.layoutSize] then
        targettarget:ClearAllPoints()
        targettarget:SetPoint("BOTTOMRIGHT", "RealUITargetFrame",
            db.positions[self.layoutSize].targettarget.x,
            db.positions[self.layoutSize].targettarget.y)
    end

    -- Force all frames to update their layout immediately
    if player then player:GetCenter() end
    if target then target:GetCenter() end
    if pet then pet:GetCenter() end
    if focus then focus:GetCenter() end
    if focustarget then focustarget:GetCenter() end
    if targettarget then targettarget:GetCenter() end

    -- Boss and arena frames: one placement function (layout-blueprint 6.2).
    self:PlaceBossColumn("boss")
    self:PlaceBossColumn("arena")

    -- Re-anchor FramePoint-managed frames to their drag frames and restore any
    -- LibWindow-saved positions. RepositionFrames() sets frame anchors directly,
    -- which breaks the frame -> dragFrame -> LibWindow chain for frames the user
    -- has moved in the frame editor.
    FramePoint:RestorePosition(self)
end

--[[ LB-D29 b (owner, 2026-12-03: "b + it should be in the setup wizard").
     The party as a row (`units.raid.party.horizontal`) became the default in
     4.3.0. AceDB stores only a value that differs from the default, so on
     4.2.x a profile that kept the column held nothing, and would read the row
     after the update. Once per account, at the first login with this code,
     every profile of an EXISTING account that holds no orientation gets
     `false` written: its party stays a column, and the 4.3.0 round's
     `partyRow` item offers the row (Core/NewDefaults.lua).

     When. Core.lua calls this right after the core database is created
     (OnInitialize), beside LB-D24's HuDPositioning:KeepOldBarHeights and for
     the same reason: before Core.lua rewrites db.global.verinfo. This
     module's namespace is registered later (UnitFrames:OnInitialize), so the
     write goes into the raw saved table, which RegisterNamespace picks up.

     Existing or not, as LB-D24: a saved `verinfo.string` means the account
     has logged in before. A first-time account has none, and neither has an
     account after `/realui resetall`: both get the flag and no write, so
     they get the row.

     What. Every profile name in the core database's raw store
     (db.sv.profiles) and in this namespace's (db.sv.namespaces.UnitFrames.
     profiles): the namespace's table for that profile is created where it
     is missing, and `units.raid.party.horizontal` is written `false` where it
     holds nothing. A stored `true` is the player's own row and is left.
     Nothing else is written.

     AceDB keeps the write: the default is `true`, so removeDefaults (at
     logout) strips a `true` and keeps a `false`.
     @param coreDB  the core AceDB database (RealUI.db)
     @return the number of profiles written, or nil when it did not run ]]
local PARTY_COLUMN_FLAG = "partyColumnKept"
UnitFrames.PARTY_COLUMN_FLAG = PARTY_COLUMN_FLAG

--- The table `t[key]`, created when it is missing; nil when `t[key]` holds
--- something that is not a table (left alone).
local function SubTable(t, key)
    local sub = t[key]
    if sub == nil then
        sub = {}
        t[key] = sub
    end
    return _G.type(sub) == "table" and sub or nil
end

function UnitFrames:KeepPartyColumn(coreDB)
    local global = coreDB and coreDB.global
    if _G.type(global) ~= "table" or global[PARTY_COLUMN_FLAG] then return nil end

    local saved = global.verinfo
    if not (_G.type(saved) == "table" and _G.type(saved.string) == "string") then
        -- A first-time account, or one after /realui resetall: the row.
        global[PARTY_COLUMN_FLAG] = true
        return 0
    end

    local sv = coreDB.sv
    if _G.type(sv) ~= "table" then return nil end
    local namespaces = SubTable(sv, "namespaces")
    local ns = namespaces and SubTable(namespaces, MODNAME)
    local nsProfiles = ns and SubTable(ns, "profiles")
    if not nsProfiles then return nil end

    local names = {}
    for _, list in _G.ipairs({ _G.type(sv.profiles) == "table" and sv.profiles or {}, nsProfiles }) do
        for name in _G.next, list do
            if _G.type(name) == "string" then
                names[name] = true
            end
        end
    end

    local written = 0
    for name in _G.next, names do
        local profile = SubTable(nsProfiles, name)
        local unitsDB = profile and SubTable(profile, "units")
        local raid = unitsDB and SubTable(unitsDB, "raid")
        local party = raid and SubTable(raid, "party")
        if party and party.horizontal == nil then
            party.horizontal = false
            written = written + 1
        end
    end

    global[PARTY_COLUMN_FLAG] = true
    return written
end

--[[ The party orientation choice (LB-D29 b), one place for its writers: the
     4.3.0 round's `partyRow` item (Core/NewDefaults.lua), the setup wizard's
     "Party Frames" stage (Core/FramesStage.lua) and the Party / Raid tab's
     "Party frames in a row" (RealUI_Config/ConfigBar.lua). All cover the
     profiles barGap covers: each layout's layout profile ("RealUI",
     "RealUI-Healing"), and the current core profile when it is neither (a
     custom profile runs both layouts). The orientation is a header attribute
     set at spawn (Groups/Raid.lua, RefreshRaid), so a change shows after a
     reload; the callers ask for one. Writing both layouts matters beyond the
     wording: every load spawns the header on "RealUI" and the spec's profile
     comes a moment later (B301), so a value on one layout alone was not the
     one a live party used (Fable review round 3, SHOULD 1).

     The wizard and the tab are the player's own choice and record it:
     `db.global.partyOrientationChosen` holds "row" or "column", the last one
     chosen (nil: no choice). The round's `partyRow` item does not offer the
     row while the stored choice is the column (round 3b: the value, so the
     item's reason is true). ]]
local PARTY_CHOSEN_FLAG = "partyOrientationChosen"
UnitFrames.PARTY_CHOSEN_FLAG = PARTY_CHOSEN_FLAG

--- The profile names the choice covers.
function UnitFrames:GetPartyOrientationProfiles()
    local LM, coreDB = RealUI.LayoutManager, RealUI.db
    local names, list = {}, {}
    for layoutId = 1, 2 do
        local config = LM and LM.GetLayoutConfiguration and LM:GetLayoutConfiguration(layoutId)
        if config and config.profile then names[config.profile] = true end
    end
    if coreDB then names[coreDB:GetCurrentProfile()] = true end
    for name in _G.next, names do
        list[#list + 1] = name
    end
    return list
end

--- One profile's stored party table, read without writing; nil when it holds
--- none (it reads the default, the row).
local function StoredParty(profiles, name)
    local profile = _G.type(profiles) == "table" and profiles[name]
    local unitsDB = _G.type(profile) == "table" and profile.units
    local raid = _G.type(unitsDB) == "table" and unitsDB.raid
    local party = _G.type(raid) == "table" and raid.party
    return _G.type(party) == "table" and party or nil
end

--- Whether RealUI's party frames are in use, so the choice means something.
--- @return true; or false and "grid2" / "off" (each final for the profile)
function UnitFrames:GetPartyOrientationState()
    if _G.Grid2 ~= nil or _G.C_AddOns.IsAddOnLoaded("Grid2") then
        return false, "grid2"
    end
    local raid = self.db and self.db.profile.units and self.db.profile.units.raid
    if not (RealUI:GetModuleEnabled(MODNAME) and raid and raid.enabled ~= false) then
        return false, "off"
    end
    return true
end

--- The orientation every covered profile reads: true (the row), false (the
--- column), or nil when they differ. A profile with nothing stored reads the
--- row, the default. The second value is the layout 1 profile's own (nil
--- without the LayoutManager): every load builds the party header on it
--- (B301), so while the profiles differ it is the value a reload produces
--- (round 3b; the Party / Raid tab's toggle shows it then).
function UnitFrames:GetPartyOrientationEverywhere()
    local profiles = self.db and self.db.profiles
    local value
    local mixed = false
    for _, name in _G.ipairs(self:GetPartyOrientationProfiles()) do
        local party = StoredParty(profiles, name)
        local row = not (party and party.horizontal == false)
        if value == nil then
            value = row
        elseif value ~= row then
            mixed = true
        end
    end
    local LM = RealUI.LayoutManager
    local config = LM and LM.GetLayoutConfiguration and LM:GetLayoutConfiguration(1)
    local layoutOne
    if config and config.profile then
        local party = StoredParty(profiles, config.profile)
        layoutOne = not (party and party.horizontal == false)
    end
    if mixed then return nil, layoutOne end
    if value == nil then value = true end
    return value, layoutOne
end

--- Whether every covered profile reads the row (none stores `false`).
function UnitFrames:IsPartyRowEverywhere()
    local profiles = self.db and self.db.profiles
    for _, name in _G.ipairs(self:GetPartyOrientationProfiles()) do
        local party = StoredParty(profiles, name)
        if party and party.horizontal == false then return false end
    end
    return true
end

--- Write one orientation into every covered profile: the row writes `true`
--- only where `false` is stored (nothing is created; nothing stored reads the
--- row); the column writes `false` everywhere, creating the profile's tables.
--- @param horizontal boolean  true for the row
--- @param byPlayer boolean|nil  the player's own choice (the wizard, the tab):
---        recorded in `db.global.partyOrientationChosen` as "row" or "column"
--- @return the number of profiles changed
function UnitFrames:SetPartyOrientation(horizontal, byPlayer)
    local profiles = self.db and self.db.profiles
    if _G.type(profiles) ~= "table" then return 0 end
    local global = RealUI.db and RealUI.db.global
    if byPlayer and _G.type(global) == "table" then
        global[PARTY_CHOSEN_FLAG] = horizontal and "row" or "column"
    end
    local changed = 0
    for _, name in _G.ipairs(self:GetPartyOrientationProfiles()) do
        if horizontal then
            local party = StoredParty(profiles, name)
            if party and party.horizontal == false then
                party.horizontal = true
                changed = changed + 1
            end
        else
            local profile = SubTable(profiles, name)
            local unitsDB = profile and SubTable(profile, "units")
            local raid = unitsDB and SubTable(unitsDB, "raid")
            local party = raid and SubTable(raid, "party")
            if party and party.horizontal ~= false then
                party.horizontal = false
                changed = changed + 1
            end
        end
    end
    return changed
end

function UnitFrames:OnInitialize()
    ---[[
    self.db = RealUI.db:RegisterNamespace(MODNAME)
    self.db:RegisterDefaults({
        profile = {
            misc = {
                focusclick = true,
                focuskey = "shift",
                -- B27: default to "Both" so fresh installs always see HP values.
                -- The old default ("smart") isn't offered by the config dropdown
                -- (it rendered as a blank selection) and Tags.lua treats it as
                -- percent-only. NO migration for saved profiles here — that's
                -- the B47 one-time defaults nudge, handled separately.
                statusText = "both",
                statusTextOutline = "outline",
                alwaysDisplayFullHealth = true,
                showPrediction = true,
                -- showPrivateAuras: moved to RealUI_Auras in 4.3.0
                -- (aura-setup-review 6.1). No default here any more, so a
                -- saved `false` stays in the profile, unread except by
                -- RealUI_Auras' one-time carry (Migration.lua).
                alternativeBarStyle = false,
                textColors = {
                    health = nil,
                    power = nil,
                    name = nil,
                },
                combatfade = {
                    enabled = true,
                    opacity = {
                        incombat = 1,
                        harmtarget = 0.85,
                        target = 0.75,
                        hurt = 0.6,
                        outofcombat = 0.25,
                    },
                },
            },
            units = {
                -- Eventually, these settings will be used to adjust unit frame size.
                player = {
                    size = {x = 259, y = 28},
                    position = {x = 0, y = 0},
                    healthHeight = 0.6, --percentage of the unit height used by the healthbar
                    reverseFill = false,
                    reverseMissing = false,
                    reversePercent = false,
                    framePoint = {},
                    healthBar = {
                        foreground = {0.08, 0.08, 0.08},
                        foregroundOpacity = 0.8,
                        background = {0.78, 0.15, 0.15},
                        backgroundOpacity = 1.0,
                        colorForegroundByClass = false,
                        colorBackgroundByClass = false,
                    },
                },
                target = {
                    size = {x = 259, y = 28},
                    position = {x = 0, y = 0},
                    healthHeight = 0.6, --percentage of the unit height used by the healthbar
                    reverseFill = false,
                    framePoint = {},
                    healthBar = {
                        foreground = {0.08, 0.08, 0.08},
                        foregroundOpacity = 0.8,
                        background = {0.78, 0.15, 0.15},
                        backgroundOpacity = 1.0,
                        colorForegroundByClass = false,
                        colorBackgroundByClass = false,
                    },
                },
                -- B14: the small (health-only) frames declare healthHeight = 1
                -- so creation (Shared.lua CreateHealthBar) and runtime resizing
                -- (ApplySize, which falls back to 0.6 when healthHeight is nil)
                -- agree on the health bar height. Without it, the first
                -- ResizeFrames call squished these bars to 60% of the frame.
                -- size.y is 13 so the (y - 3) health height stays the familiar
                -- 10px bar.
                targettarget = {
                    size = {x = 138, y = 13},
                    position = {x = 0, y = 0},
                    healthHeight = 1,
                    reverseFill = false,
                    framePoint = {},
                },
                focus = {
                    size = {x = 138, y = 13},
                    position = {x = 0, y = 0},
                    healthHeight = 1,
                    framePoint = {},
                },
                focustarget = {
                    size = {x = 126, y = 13},
                    position = {x = 0, y = 0},
                    healthHeight = 1,
                    framePoint = {},
                },
                pet = {
                    size = {x = 126, y = 13},
                    position = {x = 0, y = 0},
                    healthHeight = 1,
                    reverseFill = false,
                    framePoint = {},
                },
                arena = {
                    size = {x = 140, y = 28},
                    position = {x = 0, y = 0},
                    framePoint = {},
                },
                boss = {
                    size = {x = 140, y = 28},
                    position = {x = 0, y = 0},
                    framePoint = {},
                    healthBar = {
                        foreground = {0.08, 0.08, 0.08},
                        foregroundOpacity = 0.8,
                        background = {0.78, 0.15, 0.15},
                        backgroundOpacity = 1.0,
                        colorForegroundByClass = false,
                        colorBackgroundByClass = false,
                    },
                },
                raid = {
                    enabled = true,
                    size = {x = 70, y = 30},
                    spacing = 2,
                    rangeAlpha = 0.4,
                    icons = {
                        centerDebuff = true,
                        debuffType = true, -- B235: Curse/Disease/Poison/Magic square, any debuff of those types
                        hots = true,
                        hotsCount = 2,
                        hotsFilter = true,
                    },
                    -- B31: party header sub-settings (orientation).
                    -- Registering these here makes the guarded runtime
                    -- defaults-extension in Groups/Raid.lua a no-op.
                    -- LB-D29 b (2026-12-03): the row is the default for new
                    -- accounts and new profiles. An existing account's
                    -- profiles keep the column through a one-time write of
                    -- `false` (KeepPartyColumn, above); the 4.3.0 round offers
                    -- the row (NewDefaults.lua, `partyRow`).
                    party = {
                        horizontal = true,
                    },
                    -- layout-blueprint 5.5 (LB-D17 a): the raid and party
                    -- anchors' saved positions and the position choice, per
                    -- layout (Groups/Raid.lua, GetGroupLayoutDB). The old
                    -- `framePoint` keys are moved here by MoveOldGroupPositions.
                    layouts = {
                        [1] = { raid = {}, party = {} },
                        [2] = { raid = {}, party = {} },
                    },
                },
            },
            arena = {
                enabled = true,
                announceUse = true,
                announceChat = "GROUP",
                showCast = true,
                showPets = true,
            },
            boss = {
                -- B56: 3px between frames plus room for the 10px cast bar that
                -- hangs 2px below each one.
                gap = 15,
                -- B56: hide the boss power strip unless the encounter provides
                -- alt power. Default off = current always-visible behaviour.
                altPowerOnly = false,
                -- B56
                showCastbar = true,
                targetHighlight = true,
            },
            -- TODO: Convert to FramePoint
            -- B47/B12 reference layout: layout 1 measured from Arnvid's
            -- hand-tuned placement (/realdev layoutdump, 2026-08-22), spaced
            -- clear of the pinned cast bars. Layout 2 = layout 1 x 1.176
            -- (frames render at 85% in layout 1, so offsets scale by 1/0.85 —
            -- the same relationship the old defaults approximated).
            positions = {
                [1] = {
                    player =       { x = 0,   y = 0},   -- Anchored to Positioner
                    pet =          { x = -4,  y = -64}, -- Anchored to Player
                    focus =        { x = 69,  y = -78}, -- Anchored to Player
                    focustarget =  { x = -9,  y = -6},  -- Anchored to Focus
                    target =       { x = 0,   y = 0},   -- Anchored to Positioner
                    targettarget = { x = -77, y = -79}, -- Anchored to Target
                    boss =         { x = 0,   y = 0},   -- Anchored to Positioner
                },
                [2] = {
                    player =       { x = 0,   y = 0},   -- Anchored to Positioner
                    pet =          { x = -5,  y = -75}, -- Anchored to Player
                    focus =        { x = 81,  y = -92}, -- Anchored to Player
                    focustarget =  { x = -11, y = -7},  -- Anchored to Focus
                    target =       { x = 0,   y = 0},   -- Anchored to Positioner
                    targettarget = { x = -91, y = -93}, -- Anchored to Target
                    boss =         { x = 0,   y = 0},   -- Anchored to Positioner
                },
            },
            overlay = {
                bar = {
                    opacity = {
                        absorb = 0.25,          -- Absorb Bar
                    },
                },
                classColor = false,
                classColorNames = true,
            },
        },
    })
    db = self.db.profile
    ndb = RealUI.db.profile

    self.layoutSize = RealUI.cLayout or RealUI.db.char.layout.current or 1
    self:SetEnabledState(RealUI:GetModuleEnabled(MODNAME))
    CombatFader:RegisterModForFade(MODNAME, "profile", "misc", "combatfade")
    FramePoint:RegisterMod(self, self.OnMoverDragStart, self.OnMoverDragStop)
end

--[[ Drag handlers for every UnitFrames mover (layout-blueprint 5.6).

     Screen-anchored movers save exactly as before: LibWindow's OnDragStop,
     the handler they had (FramePoint:RegisterMod's default). FramePoint's
     OnDragStop would snap the point to half pixels first (SetPixelPoint), so
     it is used only where its anchor-relative conversion is needed: a mover
     pinned with "Anchor To" (pet, target of target, focus target), which used
     to save screen coordinates that ApplyAnchor then read as offsets from its
     anchor, and a group anchor under the linked position, which saves an
     offset from RealUIGroupLink.

     The group anchors' movers are protected through the headers hanging from
     them (task 3.1): no drag starts in combat, a release whose drag never
     started saves nothing (review finding 3), and a drag that ends in combat
     is saved and applied when combat ends (Groups/Raid.lua, SaveGroupDrag). ]]
local groupDragStarted = {}

local function IsGroupMover(dragFrame)
    return dragFrame == UnitFrames.raidMover or dragFrame == UnitFrames.partyMover
end

-- Boss frame 1's and arena frame 1's movers (layout-blueprint 6.4). The boss
-- and arena frames are secure unit frames hanging from these movers, so they
-- follow the group anchors' rule: no drag starts in combat, a release whose
-- drag never started saves nothing, and a drag that ends in combat is saved
-- when combat ends (the mover is let go of at once).
local columnDragStarted = {}

--- Frame 1 of the boss or arena column whose mover this is, or nil.
local function BossColumnFrame(dragFrame)
    for _, prefix in _G.next, BOSS_FRAME_NAMES do
        local first = _G[prefix .. 1]
        if first and FramePoint:GetMover(UnitFrames, first) == dragFrame then
            return first
        end
    end
    return nil
end

local function IsBossColumnMover(dragFrame)
    return BossColumnFrame(dragFrame) ~= nil
end

function UnitFrames.OnMoverDragStart(dragFrame)
    if IsGroupMover(dragFrame) then
        if _G.InCombatLockdown() then return end
        groupDragStarted[dragFrame] = true
    else
        local first = BossColumnFrame(dragFrame)
        if first then
            if _G.InCombatLockdown() then return end
            columnDragStarted[dragFrame] = true
            -- Review finding 10: a column that was never dragged stands on
            -- its own anchor (PlaceBossColumn), not on its mover, so the first
            -- drag would move only the mover. Hang frame 1 on the mover first,
            -- at the mover's size so nothing jumps (both stand on the same
            -- anchor); frames 2 to 5 follow frame 1. Out of combat (above).
            dragFrame:SetSize(first:GetSize())
            first:ClearAllPoints()
            first:SetPoint("CENTER", dragFrame)
        end
    end
    FramePoint.OnDragStart(dragFrame)
end

--- After a boss or arena drag is saved: the rows ask GetAuraRoom again, and the
--- HuD config redraws, so the Boss and arena tab's "Reset position" reads the
--- new drag (LB-D30 review, SHOULD 1: AceConfigDialog reads `disabled` only
--- when it draws), as CastBars' drag stop does. A data refresh and a redraw of
--- the config only, nothing protected, so it may run from the combat queue.
--- The registry ships with RealUI_Config, which loads on demand: without it
--- there is no panel to redraw (wave 3 bake review, NOTE 3).
local function BossDragSaved()
    UnitFrames:RefreshBossRows()
    local registry = _G.LibStub("AceConfigRegistry-3.0", true)
    if registry then registry:NotifyChange("RealUI") end
end

function UnitFrames.OnMoverDragStop(dragFrame)
    if IsBossColumnMover(dragFrame) then
        if not columnDragStarted[dragFrame] then return end
        columnDragStarted[dragFrame] = nil
        local Save
        if UnitFrames:GetBossPlacement() == "target" then
            -- Under "Next to target" the drag is saved as an offset from the
            -- target frame, at the definition's point (Requirement 7.9).
            -- `onSaved` refreshes the rows also for a save FramePoint
            -- retries a frame later (Fable review round 3).
            local want = { anchorTo = "target", point = UnitFrames:GetBossNearTarget().point,
                onSaved = BossDragSaved }
            Save = function() FramePoint.OnDragStop(dragFrame, nil, want) end
        elseif FramePoint.GetAnchorFrame(dragFrame._framePointConfig) then
            -- Under "edge", the save below as before: pinned with "Anchor To"...
            Save = function() FramePoint.OnDragStop(dragFrame) end
        else
            -- ...or LibWindow's screen save.
            Save = function() _G.LibStub("LibWindow-1.1").OnDragStop(dragFrame) end
        end
        -- The rows ask GetAuraRoom again once the drag is saved: a column
        -- dragged on the screen has no room (SHOULD 1 of the AS-D30 review).
        -- Inside the save, so a save queued in combat is written first. A save
        -- FramePoint retries a frame later refreshes again through
        -- `want.onSaved` under "Next to target"; LibWindow's screen save never
        -- retries.
        local SaveOnly = Save
        Save = function()
            SaveOnly()
            BossDragSaved()
        end
        if _G.InCombatLockdown() and UnitFrames.QueueSecure then
            dragFrame:StopMovingOrSizing()
            UnitFrames.QueueSecure(Save)
        else
            Save()
        end
        return
    end
    if IsGroupMover(dragFrame) then
        -- The client fires OnDragStop on release even when OnDragStart
        -- refused to start the drag.
        if not groupDragStarted[dragFrame] then return end
        groupDragStarted[dragFrame] = nil
        -- The save redraws the HuD config itself (Groups/Raid.lua, Reanchor).
        UnitFrames.QueueSecure(function()
            UnitFrames:SaveGroupDrag(dragFrame)
        end)
    elseif FramePoint.GetAnchorFrame(dragFrame._framePointConfig) then
        FramePoint.OnDragStop(dragFrame)
    else
        -- Screen-anchored: LibWindow's save, exactly as before.
        _G.LibStub("LibWindow-1.1").OnDragStop(dragFrame)
    end
end

function UnitFrames:ResetPositions()
    -- Clear saved FramePoint positions for all units, restoring defaults
    -- B353: nothing left for a follower's Undo reset to put back.
    _G.wipe(followerUndo)
    for unitKey, unitConf in _G.next, db.units do
        if unitConf.framePoint then
            _G.wipe(unitConf.framePoint)
        end
    end
    FramePoint:RestorePosition(self)
    -- The raid and party anchors' positions are per layout (5.5).
    if self.ResetGroupPositions then
        self:ResetGroupPositions()
    end
    -- A boss or arena drag was wiped: the rows ask GetAuraRoom again.
    self:RefreshBossRows()
end

--- Ask RealUI_Auras to rebuild the rows after a boss or arena drag was saved:
--- the room they read follows the drag (GetAuraRoom). RealUI_Auras
--- runs the rebuild out of combat, at once or when combat ends.
function UnitFrames:RefreshBossRows()
    local Auras = _G.RealUI_Auras
    if Auras and Auras.RequestRefresh then
        Auras:RequestRefresh()
    end
end

function UnitFrames:OnEnable()
    -- Override the green that oUF uses
    oUF.colors.health = oUF:CreateColor(0.66, 0.22, 0.22)
    oUF.colors.power.MANA = RealUI.ColorDesaturate(0.1, oUF.colors.power.MANA)
    oUF.colors.power.MANA = RealUI.ColorShift(-0.07, oUF.colors.power.MANA)
    -- Mute the new oUF 13.4.0 class-power colors to match RealUI's subdued palette
    oUF.colors.power.ICICLES = RealUI.ColorDesaturate(0.15, oUF.colors.power.ICICLES)
    oUF.colors.power.TIP_OF_THE_SPEAR = RealUI.ColorDesaturate(0.15, oUF.colors.power.TIP_OF_THE_SPEAR)

    -- layout-blueprint 5.2: the first layout pass of RealUI_ActionBars puts
    -- the link frame on the band frame (Groups/Raid.lua). No branch on
    -- info.placement: the band is valid in both bar modes.
    self:RegisterMessage("REALUI_ACTIONBARS_LAYOUT_CHANGED")

    self:InitializeLayout()

    -- Apply the saved toggles after the frames are spawned (prediction
    -- widgets, private auras, boss cast bar and highlight). Without this,
    -- frames created visible by default ignore them until a config change
    -- triggers RefreshUnits. The aura rows are RealUI_Auras' since 4.3.0; the
    -- reason string stays, AuraHost.lua documents it.
    _G.C_Timer.After(0, function()
        self:RefreshUnits("InitAuraState")
    end)
end
