local _, private = ...

-- Lua Globals --
-- luacheck: globals _G assert next

-- RealUI --
local RealUI = private.RealUI
local db

local CombatFader = RealUI:GetModule("CombatFader")
local FramePoint = RealUI:GetModule("FramePoint")
local ASB = RealUI:GetModule("AngleStatusBar")

local MODNAME = "CastBars"
local CastBars = RealUI:NewModule(MODNAME, "AceEvent-3.0", "AceTimer-3.0")

local Aurora = _G.Aurora
local Color = Aurora.Color

local uninterruptible = Color.Create(0.5, 0.0, 0.0)
local interruptible = Color.Create(0.5, 1.0, 1.0)

local castbarSizes = {
    player = {
        x = 230,
        y = 8,
        icon = 28,
    },
    target = {
        x = 230,
        y = 8,
        icon = 28,
    },
    focus = {
        x = 126,
        y = 5,
        icon = 16,
    },
}

local ChannelingTicks = {}
do
    local spellNotFound = "The spell for ID %d no longer exists."
    local function RegisterSpellName(spellID, numticks, isInstant)
        local known = _G.C_Spell.GetSpellInfo(spellID)
        -- Forever ships the original spell set, so a retail-only ID is not
        -- a stale entry there, just a channel this client cannot cast.
        if not known and RealUI.isForever then return end
        assert(known, spellNotFound:format(spellID))

        ChannelingTicks[spellID] = {
            ticks = numticks,
            isInstant = isInstant
        }
    end

    -- RegisterSpellName(spellID, (duration / interval), isInstant)

    -- Death Knight
    RegisterSpellName(206931, 3 / 1, true) -- Blooddrinker

    -- Demon Hunter
    RegisterSpellName(198013, 2 / 2, true)    -- Eye Beam
    RegisterSpellName(211053, 2 / 0.25, true) -- Fel Barrage
    RegisterSpellName(212084, 2 / 0.2, true)  -- Fel Devastation

    -- Druid
    RegisterSpellName(740, 8 / 2, true) -- Tranquility

    -- Hunter
    RegisterSpellName(120360, 3 / 0.2, true) -- Barrage
    RegisterSpellName(212640, 6 / 1, false)  -- Mending Bandage

    -- Mage
    RegisterSpellName(5143, 2 / 0.4, false)  -- Arcane Missiles
    RegisterSpellName(12051, 6 / 2, true)    -- Evocation
    RegisterSpellName(205021, 10 / 1, false) -- Ray of Frost

    -- Monk
    RegisterSpellName(117952, 4 / 1, false)     -- Crackling Jade Lightning
    -- RegisterSpellName(191837, 3 / 1.002, false) -- Essence Font
    RegisterSpellName(113656, 4 / 1, true)      -- Fists of Fury
    RegisterSpellName(115175, 20 / 0.5, false)  -- Soothing Mist
    RegisterSpellName(101546, 1.5 / 0.5, true)  -- Spinning Crane Kick

    -- Priest
    RegisterSpellName(64843, 4 / 2, true)     -- Divine Hymn
    RegisterSpellName(15407, 3 / 0.75, false) -- Mind Flay
    RegisterSpellName(47540, 2 / 1, true)     -- Penance

    -- Shaman
    RegisterSpellName(204437, 6 / 1, false) -- Lightning Lasso

    -- Warlock
    RegisterSpellName(193440, 3 / 0.2, false) -- Demonfire
    RegisterSpellName(193440, 3 / 1, false)   -- Demonwrath
    RegisterSpellName(234153, 6 / 1, false)   -- Drain Life
    RegisterSpellName(198590, 6 / 1, false)   -- Drain Soul
    RegisterSpellName(755, 6 / 1, false)      -- Health Funnel
end

-- B362: the bar's width before Scale. Unset keeps the built-in one (230, or
-- 126 for focus); Config stores nil when the default is entered.
CastBars.MIN_WIDTH, CastBars.MAX_WIDTH = 50, 600
function CastBars:GetWidth(unit)
    local width = db[unit].width
    if _G.type(width) ~= "number" then
        width = castbarSizes[unit].x
    end
    return width
end
function CastBars:GetDefaultWidth(unit)
    return castbarSizes[unit].x
end

function CastBars:SetBarTicks(tickInfo)
    CastBars:debug("SetBarTicks", tickInfo)
    if not tickInfo then return end
    local size = castbarSizes.player

    local numTicks = tickInfo.ticks
    local hasteRating = _G.UnitSpellHaste("player")
    local haste = 1
    if not _G.issecretvalue(hasteRating) and type(hasteRating) == "number" then
        haste = hasteRating / 100 + 1
    end
    numTicks = _G.floor(numTicks * haste + 0.5)
    for i = 1, numTicks do
        local xOfs
        if i == 1 and tickInfo.isInstant then
            xOfs = 0
        else
            xOfs = _G.floor((CastBars:GetWidth("player") * db.player.scale) * ((i - 1) / numTicks))
        end
        local tick = self.tickPool:Acquire()
        tick:SetSize(2, size.y * db.player.scale)
        tick:SetPoint("TOPRIGHT", -xOfs, 0)
        tick:Show()
    end
end

function CastBars:UpdateSettings(unit)
    CastBars:debug("Set config cast", unit)
    local castbar = CastBars[unit]

    -- Safety check: ensure castbar exists
    if not castbar then
        CastBars:debug("Castbar not found for unit:", unit)
        return
    end

    local unitDB = db[unit]
    local size = castbarSizes[unit]

    castbar:SetReverseFill(unitDB.reverse)
    castbar:SetSize(self:GetWidth(unit) * unitDB.scale, size.y * unitDB.scale)
    castbar.Icon:SetSize(size.icon * unitDB.scale, size.icon * unitDB.scale)

    local anchor = castbar.textOverlay or castbar
    if unit == "focus" then
        castbar.Icon:SetPoint("BOTTOMLEFT", anchor, "BOTTOMRIGHT", 2, 1)
        castbar.Text:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", 0, 2)
        castbar.Time:SetPoint("BOTTOMLEFT", castbar.Icon, "BOTTOMRIGHT", 2, 0)
    else
        local iconX, iconY
        local iconPoint, iconRelPoint

        local textX, textY
        local textPoint, textRelPoint
        local timePoint, timeRelPoint
        local delayPoint, delayRelPoint, delayX

        local setOnTop = unitDB.text:find("TOP")
        if setOnTop then
            iconY = 2
            iconPoint, iconRelPoint = "BOTTOM", "TOP"

            textY = 0
            textPoint = "BOTTOM"
            timePoint = "TOP"
        else
            iconY = -2
            iconPoint, iconRelPoint = "TOP", "BOTTOM"

            textY = 0
            textPoint = "TOP"
            timePoint = "BOTTOM"
        end

        local horizPoint
        local setOnLeft = unitDB.text:find("LEFT")
        if setOnLeft then
            horizPoint = "LEFT"

            iconX = 0
            iconPoint, iconRelPoint = iconPoint..horizPoint, iconRelPoint..horizPoint

            textX = 2
            textPoint, textRelPoint = textPoint..horizPoint, textPoint.."RIGHT"
            timePoint, timeRelPoint = timePoint..horizPoint, timePoint.."RIGHT"
            delayPoint, delayRelPoint, delayX = "BOTTOMLEFT", "BOTTOMRIGHT", 2
        else
            horizPoint = "RIGHT"

            iconX = 0
            iconPoint, iconRelPoint = iconPoint..horizPoint, iconRelPoint..horizPoint

            textX = -2
            textPoint, textRelPoint = textPoint..horizPoint, textPoint.."LEFT"
            timePoint, timeRelPoint = timePoint..horizPoint, timePoint.."LEFT"
            delayPoint, delayRelPoint, delayX = "BOTTOMRIGHT", "BOTTOMLEFT", -2
        end

        castbar.Text:SetJustifyH(horizPoint)

        castbar.Time:ClearAllPoints()
        castbar.Text:ClearAllPoints()
        castbar.Icon:ClearAllPoints()
        castbar.Delay:ClearAllPoints()

        ASB:AttachFrame(castbar.Icon, iconPoint, castbar, iconRelPoint, iconX, iconY)
        castbar.Text:SetPoint(textPoint, castbar.Icon, textRelPoint, textX, textY)
        castbar.Time:SetPoint(timePoint, castbar.Icon, timeRelPoint, textX, textY)
        -- .Delay trails .Time on whichever side the text block grows, so the
        -- pushback number stays clear of the icon instead of sitting on it.
        castbar.Delay:SetPoint(delayPoint, castbar.Time, delayRelPoint, delayX, 0)

        -- B241: swing bars go on the side away from the icon and text
        CastBars.AnchorSwingBars(castbar, not setOnTop)
    end
end

--[[ B241: Forever swing timer, from oUF 14.3's Swing meta element (player
     only, Forever only, off by default). Thin plain bars stacked outward from
     the cast bar, main hand first, then ranged for Hunters. oUF's Enable sets
     the showSwingTimer CVar to 0, hiding Blizzard's own swing timer; the
     config toggle gives it back when switched off. ]]--
local SWING_HEIGHT, SWING_GAP = 3, 2
function CastBars.AnchorSwingBars(castbar, above)
    if not castbar.swingBars then return end
    local prev = castbar
    for _, swing in _G.ipairs(castbar.swingBars) do
        swing:ClearAllPoints()
        swing:SetHeight(SWING_HEIGHT)
        if above then
            swing:SetPoint("BOTTOMLEFT", prev, "TOPLEFT", 0, SWING_GAP)
            swing:SetPoint("BOTTOMRIGHT", prev, "TOPRIGHT", 0, SWING_GAP)
        else
            swing:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -SWING_GAP)
            swing:SetPoint("TOPRIGHT", prev, "BOTTOMRIGHT", 0, -SWING_GAP)
        end
        prev = swing
    end
end
local function CreateSwingBars(unitFrame, castbar)
    local SwingType = _G.Enum.PlayerSwingType
    local types = { SwingType.MainHand }
    local _, class = _G.UnitClass("player")
    if class == "HUNTER" then
        types[2] = SwingType.Ranged
    end

    castbar.swingBars = {}
    for i, swingType in _G.ipairs(types) do
        local swing = unitFrame:CreateSwingElement(swingType)
        swing:SetStatusBarTexture([[Interface\Buttons\WHITE8x8]])
        swing:SetStatusBarColor(Color.highlight:GetRGB())
        local bg = swing:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.6)
        castbar.swingBars[i] = swing
    end
end

local function PlayFlash(anim)
    CastBars:debug("flashAnim:PlayFlash")
    -- oUF 14's DurationTextBinding owns the Time text — hide instead of
    -- writing over it
    anim.bar.Time:Hide()
    anim.bar.Text:SetTextColor(anim.color:GetRGB())
    anim.bar:SetStatusBarColor(anim.color:GetRGB())

    local fromAlpha = anim.bar:GetAlpha()
    if _G.issecretvalue(fromAlpha) or type(fromAlpha) ~= "number" then
        fromAlpha = 1
    elseif fromAlpha < 0 then
        fromAlpha = 0
    elseif fromAlpha > 1 then
        fromAlpha = 1
    end
    anim.flash:SetFromAlpha(fromAlpha)
    anim.flash:SetToAlpha(0)
end
local function EndFlash(anim, ...)
    CastBars:debug("flashAnim:EndFlash", ...)
    anim.color = nil
    anim.bar:SetAlpha(1)
    anim.bar.Time:Show()
    anim.bar.Text:SetTextColor(1, 1, 1, 1)
    anim.bar:SetStatusBarColor(uninterruptible:GetRGB())
    anim.bar:Hide()
end

-- oUF 14 privatized all castbar state; the PostCast* callbacks now carry it
-- as arguments and RealUI caches what its OnUpdate needs in the namespaced
-- _ruiState table (never loose fields that could collide with oUF privates).

-- B388: how long a finished, failed or interrupted cast stays on the bar.
-- Deliberately NOT given to oUF as `element.timeToHold`. oUF 14 keeps its
-- private cast state (castID included) while its own hold is above 0
-- (castbar.lua resetState :101-109), and only oUF's onUpdate counts that hold
-- down (:583-586) - RealUI replaces it with Castbar.OnUpdate, so after any
-- fail or interrupt oUF kept the castID until the next cast started, and
-- CastGlobal (:535) stayed blocked (no GCD bar) until a cast ended cleanly.
-- It also let the STOP that follows an INTERRUPTED pass oUF's castID check
-- into PostCastStop ("Success"). Without timeToHold oUF wipes its state on
-- fail as oUF 13 did (resetAttributes, unconditionally);
-- the hold below is RealUI's alone (_ruiState.holdTime + the flash).
local CAST_HOLD = 1

local function SetInterruptColor(self, notInterruptible)
    -- notInterruptible can be a secret boolean (other players' casts).
    -- Secret booleans cannot be tested or compared — issecretvalue() first,
    -- then fall back to the interruptible color.
    if _G.issecretvalue(notInterruptible) or notInterruptible == nil then
        self:SetStatusBarColor(interruptible:GetRGB())
    elseif notInterruptible then
        self:SetStatusBarColor(uninterruptible:GetRGB())
    else
        self:SetStatusBarColor(interruptible:GetRGB())
    end
end

local function PostCastStart(self, unit, spellID, notInterruptible)
    CastBars:debug("PostCastStart", unit, spellID)
    if self.flashAnim:IsPlaying() then
        self.flashAnim:Stop()
    end

    -- oUF no longer exposes element.channeling; distinguish at callback time
    local state = self._ruiState
    local channelName = _G.UnitChannelInfo(unit)
    if _G.issecretvalue(channelName) then channelName = nil end
    state.channeling = channelName and true or nil
    state.casting = not state.channeling or nil
    state.holdTime = nil
    state.gcdEnd = nil -- a real cast overrides any GCD window

    SetInterruptColor(self, notInterruptible)

    if self.tickPool then
        self.tickPool:ReleaseAll()

        if state.channeling and spellID and not _G.issecretvalue(spellID) then
            self:SetBarTicks(ChannelingTicks[spellID])
        end
    end
end
local function PostCastStop(self, unit, spellID, empowerComplete)
    CastBars:debug("PostCastStop", unit, spellID, empowerComplete)
    local state = self._ruiState
    state.casting, state.channeling = nil, nil
    state.holdTime = CAST_HOLD
    self.Text:SetText(_G.SUCCESS)
    self:Show()
    self.flashAnim.color = Color.green
    if _G.InCombatLockdown and _G.InCombatLockdown() then
        return
    end
    self.flashAnim:Play()
end
local function PostCastFail(self, unit, spellID)
    CastBars:debug("PostCastFail", unit, spellID)
    local state = self._ruiState
    state.casting, state.channeling = nil, nil
    -- oUF 13 wrote holdTime for us on fail; under 14 the hold is ours
    state.holdTime = CAST_HOLD
    self.flashAnim.color = Color.red
    if _G.InCombatLockdown and _G.InCombatLockdown() then
        return
    end
    self.flashAnim:Play()
end
-- B388: oUF calls PostCastInterrupted *instead of* PostCastFail when the
-- interrupt names its source (CastFail on UNIT_SPELLCAST_INTERRUPTED,
-- castbar.lua:471-474) and *instead of* PostCastStop when a channel or
-- empower stop carries one (CastStop, :413-424). Without it RealUI's state
-- stayed "casting"/"channeling" (unless a later STOP reached PostCastStop and
-- wrongly said "Success"), so the bar stuck until the next cast and
-- PostCastGlobal returned early. oUF has already written "Interrupted".
-- interruptedBy (a GUID, possibly secret) is never read, tested or logged.
local function PostCastInterrupted(self, unit, spellID, interruptedBy)
    CastBars:debug("PostCastInterrupted", unit, spellID)
    PostCastFail(self, unit, spellID)
end
local function PostCastInterruptible(self, unit, spellID, notInterruptible)
    CastBars:debug("PostCastInterruptible", unit, spellID)
    SetInterruptColor(self, notInterruptible)
end
local function PostCastGlobal(self, unit, spellID, cooldownInfo, duration)
    -- oUF 14 GCD display (player only, gated on showGlobalCooldown). A real
    -- cast always takes precedence over the GCD window.
    --
    -- `duration` is a **DurationObject**, not a number of seconds. Since oUF
    -- 14.1.1 it is one object per castbar, `element.globalCooldownDuration`,
    -- created once in Enable (oUF/elements/castbar.lua:677) and re-filled with
    -- `SetTimeFromStart` on every GCD before going to the engine's
    -- `SetTimerDuration` (:554-557); the callback simply forwards that object.
    -- Never keep a reference to it: the next GCD overwrites it in place.
    -- Reading it as a number threw
    -- `attempt to compare userdata with number` on *every* GCD once the GCD
    -- display was switched on — 290 errors in one session.
    --
    -- `issecretvalue` did not catch it because it is not a secret value; it is
    -- ordinary userdata, and the guard only ever protected against the secret
    -- case. Deliberately unused here, and left in the signature to document what
    -- oUF actually passes so this is not "fixed" back to the old reading.
    --
    -- The numbers we need are in `cooldownInfo`, which is a plain table.
    local state = self._ruiState
    if state.casting or state.channeling then return end

    -- B382: oUF's CastGlobal (castbar.lua:528-581) re-shows the bar but never
    -- touches .Icon or .Text, so an instant's GCD bar kept the last hardcast's
    -- icon and its "Success" text. The GCD bar stands for the spell that
    -- started the GCD: fill both from `spellID`, but only on a new GCD
    -- (CastGlobal runs on every player SUCCEEDED while a GCD is up, off-GCD
    -- spells and procs included). Done before the early returns below, since
    -- oUF shows the bar after this callback either way.
    local gcdStart = cooldownInfo and cooldownInfo.startTime
    if _G.issecretvalue(gcdStart) then gcdStart = nil end
    if not gcdStart or gcdStart ~= state.gcdStart then
        state.gcdStart = gcdStart

        -- A hardcast's success/fail hold is still running when the next GCD
        -- starts: stop it as PostCastStart does, or OnUpdate keeps serving
        -- the hold before the GCD fill and EndFlash hides the bar at 1s.
        if self.flashAnim:IsPlaying() then
            self.flashAnim:Stop()
        end
        state.holdTime = nil

        -- spellID can be secret (SecretWhenUnitSpellCastRestricted); the
        -- C_Spell getters take secrets and SetTexture/SetText accept them,
        -- so a secret result is passed through without a test.
        if _G.issecretvalue(spellID) or spellID then
            local texture = _G.C_Spell.GetSpellTexture(spellID)
            if _G.issecretvalue(texture) or texture then
                self.Icon:SetTexture(texture)
            end
            local name = _G.C_Spell.GetSpellName(spellID)
            if _G.issecretvalue(name) or name then
                self.Text:SetText(name)
            end
        end
    end

    if not cooldownInfo then return end

    local gcdDuration = cooldownInfo.duration
    if not gcdDuration or _G.issecretvalue(gcdDuration) or gcdDuration <= 0 then return end

    -- Time the window from the GCD's own start, not from "now": this callback
    -- can run a frame or two after the GCD began, and anchoring to GetTime()
    -- stretches the bar by that much every time.
    local startTime = cooldownInfo.startTime
    if startTime and not _G.issecretvalue(startTime) then
        state.gcdEnd = startTime + gcdDuration
    else
        state.gcdEnd = _G.GetTime() + gcdDuration
    end
    state.gcdDuration = gcdDuration

    -- `cooldownInfo.modRate` is ignored on purpose. It is 1 for the global
    -- cooldown in every observed case, and guessing whether it scales the
    -- duration or only the display rate would trade a loud bug for a quiet one.
end


function CastBars:CreateCastBars(unitFrame, unit, unitData)
    self:debug("CreateCastBars", unit)
    local info, unitDB = unitData.power or unitData.health, db[unit]
    if not unitDB then return end
    unitFrame.Castbar = unitFrame:CreateAngle("CastBar", nil, unitFrame)
    local Castbar = unitFrame.Castbar
    Castbar:SetAngleVertex(info.leftVertex, info.rightVertex)
    -- B355: the bar's background and border are drawn off the pixel grid
    -- (AngleStatusBar SetPixels), the fill was not, so on a fractional
    -- position (the target bar) it snapped a pixel past the border.
    Castbar.fill:SetSnapToPixelGrid(false)
    Castbar.fill:SetTexelSnappingBias(0)
    Castbar:SetStatusBarColor(interruptible:GetRGB())
    -- Castbar:smoothing       (false)
    -- Castbar:SetSmooth(false)
    Castbar:SetReverseFill(unitDB.reverse)

    Castbar.textOverlay = _G.CreateFrame("Frame", nil, Castbar)
    Castbar.textOverlay:SetFrameLevel(Castbar:GetFrameLevel() + 5)
    Castbar.textOverlay:SetAllPoints(Castbar)

    Castbar.Icon = Castbar.textOverlay:CreateTexture(nil, "OVERLAY")
    Aurora.Base.CropIcon(Castbar.Icon, Castbar)

    Castbar.Text = Castbar.textOverlay:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
    -- oUF 14 installs a C++-driven DurationTextBinding on .Time (secret-safe
    -- cast time); .Delay is the new pushback sub-widget (oUF's default
    -- CustomDelayText drives it with a signed '%s%.2f')
    Castbar.Time = Castbar.textOverlay:CreateFontString(nil, "OVERLAY", "NumberFont_Outline_Large")
    Castbar.Delay = Castbar.textOverlay:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
    Castbar.Delay:SetTextColor(1, 0, 0)
    Castbar.Delay:SetPoint("BOTTOMLEFT", Castbar.Time, "BOTTOMRIGHT", 2, 0)

    -- RealUI-owned cast state, fed by the PostCast* callbacks (oUF 14
    -- privatized casting/channeling/spellID/holdTime)
    Castbar._ruiState = {}

    local SafeZone = unitFrame:CreateAngle("Texture", nil, Castbar)
    SafeZone:SetColorTexture(uninterruptible:GetRGB())
    SafeZone:SetSize(10, 10)
    Castbar.SafeZone = SafeZone

    if unit == "player" then
        Castbar.tickPool = _G.CreateUnsecuredObjectPool(function(pool)
            local tick = unitFrame:CreateAngle("Texture", nil, Castbar)
            tick:SetColorTexture(1, 1, 1, 0.5)
            return tick
        end, function(pool, tick)
            tick:ClearAllPoints()
            tick:Hide()
        end)
        Castbar.SetBarTicks = CastBars.SetBarTicks
    end

    -- B388: no Castbar.timeToHold - see CAST_HOLD
    local flashAnim = Castbar:CreateAnimationGroup()
    flashAnim:SetScript("OnPlay", PlayFlash)
    flashAnim:SetScript("OnFinished", EndFlash)
    flashAnim:SetScript("OnStop", EndFlash)
    flashAnim.bar = Castbar
    Castbar.flashAnim = flashAnim

    local flash = flashAnim:CreateAnimation("Alpha")
    flash:SetDuration(CAST_HOLD)
    flash:SetSmoothing("OUT")
    flashAnim.flash = flash

    Castbar.PostCastStart = PostCastStart
    --Castbar.PostCastUpdate = PostCastUpdate
    Castbar.PostCastStop = PostCastStop
    Castbar.PostCastFail = PostCastFail
    Castbar.PostCastInterrupted = PostCastInterrupted
    Castbar.PostCastInterruptible = PostCastInterruptible

    -- GCD bar (oUF 14, player only, default off — flashes on every global)
    if unit == "player" and unitDB.showGCD then
        Castbar.showGlobalCooldown = true
        Castbar.PostCastGlobal = PostCastGlobal
    end

    -- B241: swing timer (Forever only; needs oUF 14.3's Swing element)
    if unit == "player" and unitDB.showSwing and RealUI.isForever and unitFrame.CreateSwingElement then
        CreateSwingBars(unitFrame, Castbar)
    end

    -- Custom OnUpdate that syncs the native timer to AngleStatusBar fill.
    -- oUF checks element.OnUpdate before falling back to its default onUpdate,
    -- so setting this property ensures oUF uses our function.
    --
    -- Blizzard's own CastingBarMixin:OnUpdate manually tracks self.value via
    -- elapsed and calls SetValue each frame. oUF instead uses SetTimerDuration
    -- which drives the native StatusBar C++ timer, but that doesn't call our
    -- SetBarValue. We follow Blizzard's pattern: query UnitCastingInfo/
    -- UnitChannelInfo for startTime/endTime (works for ALL units), compute
    -- the current value, and drive SetBarValue directly.
    -- oUF 14: state comes from _ruiState (fed by the callbacks); time text
    -- left entirely to the DurationTextBinding on .Time — this OnUpdate's
    -- only job is the AngleStatusBar trapezoid fill (plus hold/reset).
    Castbar.OnUpdate = function(castbar, elapsed) -- luacheck: ignore 432
        local state = castbar._ruiState
        if state.casting or state.channeling then
            local ownerUnit = castbar.__owner and castbar.__owner.__unit
            local startTime, endTime, duration, value

            -- Query the API for cast times (works for ALL units).
            -- startTime/endTime may be secret numbers for enemy units,
            -- so we must check with issecretvalue before arithmetic.
            if ownerUnit then
                if state.casting then
                    local _, _, _, st, et = _G.UnitCastingInfo(ownerUnit)
                    if st and et and not _G.issecretvalue(st) and not _G.issecretvalue(et) then
                        startTime = st / 1000
                        endTime = et / 1000
                    end
                elseif state.channeling then
                    local _, _, _, st, et = _G.UnitChannelInfo(ownerUnit)
                    if st and et and not _G.issecretvalue(st) and not _G.issecretvalue(et) then
                        startTime = st / 1000
                        endTime = et / 1000
                    end
                end
            end

            if startTime and endTime then
                local now = _G.GetTime()
                duration = endTime - startTime
                if duration > 0 then
                    if state.channeling then
                        value = endTime - now
                    else
                        value = now - startTime
                    end
                    if value < 0 then value = 0 end
                    if value > duration then value = duration end

                    -- Drive the AngleStatusBar fill
                    local meta = ASB:GetBarMeta(castbar)
                    if meta then
                        meta.minVal = 0
                        meta.maxVal = duration
                        ASB:SetBarValue(castbar, value)
                    end
                end
            else
                -- Secret times fallback for enemy casts.
                -- The native C++ timer engine (driven by oUF's SetTimerDuration)
                -- is already sizing castbar.fill since fill IS the native StatusBar
                -- texture. Read back the computed width for trapezoid vertex offsets.
                local meta = ASB:GetBarMeta(castbar)
                if meta then
                    local width = castbar.fill:GetWidth()
                    if not _G.issecretvalue(width) and width > 0.001 then
                        castbar.fill:SetShown(true)
                        if meta.isTrapezoid then
                            if width < (meta.minWidth * 2) then
                                local vertexOfs = width / 2
                                castbar.fill:SetPoint(meta.isTrapezoid, 0, (meta.minWidth - vertexOfs) * (meta.isTrapezoid == "TOP" and -1 or 1))
                                castbar.fill:SetVertexOffset(meta.leftVertex, vertexOfs, 0)
                                castbar.fill:SetVertexOffset(meta.rightVertex, -vertexOfs, 0)
                                meta.isLess = true
                            elseif meta.isLess then
                                castbar.fill:SetPoint(meta.isTrapezoid)
                                castbar.fill:SetVertexOffset(meta.leftVertex, meta.minWidth, 0)
                                castbar.fill:SetVertexOffset(meta.rightVertex, -meta.minWidth, 0)
                                meta.isLess = false
                            end
                        end
                    else
                        -- Width is secret or zero — just show fill, native handles it
                        castbar.fill:SetShown(true)
                    end
                end
            end
        elseif state.holdTime and state.holdTime > 0 then
            state.holdTime = state.holdTime - elapsed
        elseif state.gcdEnd then
            -- GCD window (showGlobalCooldown): drive the angled fill from
            -- the PostCastGlobal-cached end time
            local now = _G.GetTime()
            if now < state.gcdEnd then
                local duration = state.gcdDuration
                local meta = ASB:GetBarMeta(castbar)
                if meta and duration and duration > 0 then
                    meta.minVal = 0
                    meta.maxVal = duration
                    ASB:SetBarValue(castbar, duration - (state.gcdEnd - now))
                end
            else
                state.gcdEnd = nil
                state.gcdDuration = nil
                castbar:Hide()
            end
        else
            -- Reset and hide; config-mode demo bars stay shown
            if castbar.config then return end
            state.holdTime = nil
            if castbar.Pips then
                for _, pip in _G.next, castbar.Pips do
                    pip:Hide()
                end
            end
            castbar:Hide()
        end
    end

    unitFrame.Castbar = Castbar
    self[unit] = Castbar
    self:UpdateSettings(unit)
    CombatFader:RegisterFrameForFade(MODNAME, Castbar)
    FramePoint:PositionFrame(self, Castbar, {"profile", unit, "position"})
end

local function OnDragStop(castbar)
    FramePoint.OnDragStop(castbar)
    _G.LibStub("AceConfigRegistry-3.0"):NotifyChange("HuD")
end

function CastBars:ToggleConfigMode(isConfigMode)
    if not RealUI:GetModuleEnabled(MODNAME) then return end
    if self.configMode == isConfigMode then return end
    CastBars:debug("ToggleConfigMode", isConfigMode)
    self.configMode = isConfigMode

    for _, unit in next, {"player", "target", "focus"} do
        CastBars:debug("Set config cast", unit)
        local castbar = CastBars[unit]
        if not castbar then return end

        castbar.config = isConfigMode
        if isConfigMode then
            CastBars:debug("Setup bar", castbar.__owner.__unit, castbar.config)
            castbar:SetMinMaxValues(0, 10)
            castbar.Text:SetText(_G.SPELL_CASTING)
            castbar.Icon:SetTexture([[Interface\Icons\INV_Misc_Dice_02]])
            castbar.SafeZone:Hide()

            -- We need to wait a bit for the game to register that we have a target and focus
            _G.C_Timer.After(0.2, function()
                castbar:Show()
                CastBars:debug("IsShown", unit, castbar:IsShown())
            end)
        end
    end
end

function CastBars:RefreshMod()
    if not RealUI:GetModuleEnabled(MODNAME) then return end
    db = self.db.profile

    self:UpdateSettings("player")
    self:UpdateSettings("target")
    self:UpdateSettings("focus")
end

function CastBars:OnInitialize()
    self.db = RealUI.db:RegisterNamespace(MODNAME)
    self.db:RegisterDefaults({
        profile = {
            player = {
                position = {
                    --[[ B12: pinned to the unit frame by DEFAULT (2026-08-23).
                         Offsets are Arnvid's hand-tuned reference layout,
                         measured live via /realdev layoutdump 2026-08-22 and
                         symmetrized against the target bar (x mirrored, y
                         averaged). Screen anchoring remains available via the
                         "Anchor To" option; these are the same values the
                         `/realui newdefaults` "pinned" item applies, so the
                         shipped defaults and the migration nudge now agree. ]]
                    point = "TOP",
                    x = -10,
                    y = -48,
                    -- "screen" | "player" | "target" | "focus" (FramePoint.ANCHOR_FRAMES)
                    anchorTo = "player",
                },
                scale = 1,
                text = "BOTTOMRIGHT",
                reverse = true,
                showGCD = false, -- oUF 14 showGlobalCooldown (player only)
                showSwing = false, -- B241: Forever swing timer (oUF 14.3 Swing)
                debug = false
            },
            target = {
                position = {
                    -- B12: pinned by default — see the player bar above.
                    point = "TOP",
                    x = 10,
                    y = -48,
                    anchorTo = "target",
                },
                scale = 1,
                text = "BOTTOMLEFT",
                reverse = false,
                debug = false
            },
            focus = {
                position = {
                    -- B12: pinned by default — see the player bar above.
                    point = "TOP",
                    x = -6,
                    y = -34,
                    anchorTo = "focus",
                },
                scale = 1,
                reverse = true,
                debug = false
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
    })
    db = self.db.profile

    self:SetEnabledState(RealUI:GetModuleEnabled(MODNAME))
    CombatFader:RegisterModForFade(MODNAME, "profile", "combatfade")
    FramePoint:RegisterMod(self, nil, OnDragStop)
end

function CastBars:OnEnable()
    db = self.db.profile
    self.configMode = false
end

function CastBars:OnDisable()
    -- Enable default Cast Bars
    if not _G.CastingBarFrame or not _G.PetCastingBarFrame then
        if _G.C_AddOns and _G.C_AddOns.LoadAddOn then
            _G.C_AddOns.LoadAddOn("Blizzard_CastingBarUI")
        else
            _G.LoadAddOn("Blizzard_CastingBarUI")
        end
    end

    if _G.CastingBarFrame and _G.CastingBarFrame.GetScript then
        local onLoad = _G.CastingBarFrame:GetScript("OnLoad")
        if onLoad then
            onLoad(_G.CastingBarFrame)
        end
    end

    if _G.PetCastingBarFrame and _G.PetCastingBarFrame.GetScript then
        local onLoad = _G.PetCastingBarFrame:GetScript("OnLoad")
        if onLoad then
            onLoad(_G.PetCastingBarFrame)
        end
    end
end
