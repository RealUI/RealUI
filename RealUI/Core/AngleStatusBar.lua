local _, private = ...

-- Lua Globals --
local abs = _G.math.abs
local next, type = _G.next, _G.type

-- Libs --
local oUF = private.oUF

-- RealUI --
local RealUI = private.RealUI
local MODNAME = "AngleStatusBar"
local AngleStatusBar = RealUI:NewModule(MODNAME)

local bars = {}

local Lerp = _G.Lerp

-- hud-bar-fill, model A: every angled StatusBar has a child StatusBar, the
-- track, w wide, whose native texture is the visible fill. The engine is that
-- fill's one writer (values, timers, secret or not) and the slant is a row
-- shift, so no fill width can cross the border. The outer bar keeps the
-- background, border, anchors and the oUF interface, and holds no value,
-- range or timer: the mixin's setters go to the track and its getters read it.
-- Bars that call DisableNativeFill (Stagger, soul fragments: TOP trapezoids
-- with plain values) drop the track and keep the Lua fill below.
-- The native StatusBar methods, for calls past the mixin (the outer bar's own
-- methods are the mixin's; the track is a plain StatusBar).
local NativeStatusBar = _G.getmetatable(_G.CreateFrame("StatusBar")).__index

-- Narrow-fill trapezoid geometry, shared by every value path. The narrow
-- branch used to re-apply SetPoint + two SetVertexOffsets UNCONDITIONALLY on
-- every SetValue — for bars whose steady state is a narrow fill (ToT at full
-- health with missing-health style) that meant a re-tessellation on every
-- 0.5s eventless poll, rendering as a visible 2Hz flicker (B24, caught live
-- 2026-08-21: "ToT fill SetVertexOffset: 30 (2.0/s)"). Guarded on the actual
-- offset value now; the widen branch was already guarded by isLess.
local function UpdateTrapezoid(self, meta, width)
    if not meta.isTrapezoid then return end

    if width < (meta.minWidth * 2) then
        local vertexOfs = width / 2
        if meta.lastVertexOfs ~= vertexOfs then
            meta.lastVertexOfs = vertexOfs
            self.fill:SetPoint(meta.isTrapezoid, 0, (meta.minWidth - vertexOfs) * (meta.isTrapezoid == "TOP" and -1 or 1))
            self.fill:SetVertexOffset(meta.leftVertex, vertexOfs, 0)
            self.fill:SetVertexOffset(meta.rightVertex, -vertexOfs, 0)
        end
        meta.isLess = true
    elseif meta.isLess then
        meta.lastVertexOfs = nil
        self.fill:SetPoint(meta.isTrapezoid)
        self.fill:SetVertexOffset(meta.leftVertex, meta.minWidth, 0)
        self.fill:SetVertexOffset(meta.rightVertex, -meta.minWidth, 0)
        meta.isLess = false
    end
end

--[[ Core bar fill logic — simplified for oUF-native values (no secret arithmetic) ]]--
local function SetBarValue(self, value)
    local meta = bars[self]
    if not meta then return end

    -- Secret values from WoW APIs cannot be compared or used in arithmetic
    if _G.issecretvalue(value) then
        meta.value = 0
        -- The native engine has already sized fill. Read back width.
        local width = self.fill:GetWidth()
        if not _G.issecretvalue(width) and width > 0.001 then
            self.fill:SetShown(true)
            UpdateTrapezoid(self, meta, width)
        else
            -- Width is secret or zero — just show fill and let native handle it
            self.fill:SetShown(true)
        end
        return
    end

    meta.value = value
    local maxVal = meta.maxVal
    if not maxVal or maxVal == 0 then
        self.fill:SetWidth(_G.max(meta.minWidth, 0.001))
        self.fill:SetShown(false)
        return
    end

    local percent = value / maxVal
    if percent < 0 then percent = 0 end
    if percent > 1 then percent = 1 end

    local minWidth, maxWidth = meta.minWidth, meta.maxWidth
    local left, right, top, bottom = 0, 1, 0, 1

    if meta.isReverseFill then
        left = Lerp(1, 0, percent)
    else
        right = Lerp(0, 1, percent)
    end

    local width = Lerp(minWidth, maxWidth, percent)
    if width < 0.001 then width = 0.001 end
    self.fill:SetWidth(width)

    UpdateTrapezoid(self, meta, width)

    if meta.texture then
        self.fill:SetTexCoord(left, right, top, bottom)
    end

    self.fill:SetShown(not _G.issecretvalue(value) and value > meta.minVal)
end

--[[ Smooth bar animation ]]--
local smoothBars do
    local FrameDeltaLerp, Clamp = _G.FrameDeltaLerp, _G.Clamp
    smoothBars = {}

    local function IsCloseEnough(bar, newValue, targetValue)
        local min, max = bar:GetMinMaxValues()
        if _G.issecretvalue(min) or _G.issecretvalue(max) then
            return true
        end
        local range = max - min
        if range > 0.0 then
            return abs((newValue - targetValue) / range) < .00001
        end
        return true
    end

    local function ProcessSmoothStatusBars()
        for bar, targetValue in next, smoothBars do
            if _G.issecretvalue(targetValue) then
                smoothBars[bar] = nil
            else
                local meta = bars[bar]
                local min, max
                if meta and meta.hasSecretRange then
                    -- Read from native StatusBar when we have secret range
                    local nativeGetMinMax = _G.getmetatable(bar).__index.GetMinMaxValues
                    if nativeGetMinMax then
                        min, max = nativeGetMinMax(bar)
                    end
                else
                    min, max = bar:GetMinMaxValues()
                end
                if _G.issecretvalue(min) or _G.issecretvalue(max) then
                    smoothBars[bar] = nil
                else
                    local effectiveTargetValue = Clamp(targetValue, min, max)
                    local newValue = FrameDeltaLerp(bar:GetValue(), effectiveTargetValue, .25)

                    if IsCloseEnough(bar, newValue, effectiveTargetValue) then
                        newValue = effectiveTargetValue
                        smoothBars[bar] = nil
                    end

                    SetBarValue(bar, newValue)
                end
            end
        end
    end
    _G.C_Timer.NewTicker(0, ProcessSmoothStatusBars)
end

--[[ Vertex geometry (unchanged) ]]--
-- The row shift and the end textures (below) are shared with the mixin.
local SetRowShift, PlaceEndTexture
local UpdateAngle do
    local function SetVertexOffset(tex, meta)
        for i = 1, 4 do
            tex:SetVertexOffset(i, 0, 0)
        end
        tex:SetVertexOffset(meta.leftVertex, meta.minWidth, 0)
        tex:SetVertexOffset(meta.rightVertex, -meta.minWidth, 0)
    end

    -- The row shift (model A): both vertices of one row move by h, so a
    -- rectangle of any width, 0 included, stays a parallelogram with the
    -- bar's slant. A TOPLEFT bar (odd leftVertex) shifts its top row, a
    -- BOTTOMLEFT bar its bottom row. The track's fill and the prediction bars
    -- share it, so a heal bar on the fill's edge starts flush with it.
    function SetRowShift(tex, meta)
        local h = meta.minWidth
        local top, bottom = 0, h
        if meta.leftVertex % 2 == 1 then
            top, bottom = h, 0
        end
        tex:SetVertexOffset(1, top, 0)
        tex:SetVertexOffset(3, top, 0)
        tex:SetVertexOffset(2, bottom, 0)
        tex:SetVertexOffset(4, bottom, 0)
    end

    -- The track: w wide from the outer bar's left edge, its fill row-shifted.
    -- Both writes are change-guarded (K6); they only run on a size or vertex
    -- change, never on a value update.
    local function UpdateTrack(meta)
        local width = meta.maxWidth - meta.minWidth
        if width < 0 then width = 0 end
        if meta.trackWidth ~= width then
            meta.trackWidth = width
            meta.track:SetWidth(width)
        end
        if meta.shiftVertex ~= meta.leftVertex or meta.shift ~= meta.minWidth then
            meta.shiftVertex, meta.shift = meta.leftVertex, meta.minWidth
            SetRowShift(meta.trackFill, meta)
            if meta.endTextures then
                for _, info in _G.ipairs(meta.endTextures) do
                    PlaceEndTexture(meta, info)
                end
            end
        end
    end

    function UpdateAngle(self)
        local mw = bars[self].minWidth
        if _G.issecretvalue(mw) or mw <= 0 then
            return
        end

        local meta = bars[self]
        local minWidth = meta.minWidth
        if meta.regions then
            local setOffset = meta.isPredictionWidget and SetRowShift or SetVertexOffset
            for index = 1, #meta.regions do
                setOffset(meta.regions[index], meta)
            end
        else
            SetVertexOffset(self, meta)
        end
        if meta.track then
            UpdateTrack(meta)
        end

        if meta.hasBG then
            if meta.leftVertex == 1 then
                self.top:SetPoint("TOPLEFT", minWidth, 0)
                self.bottom:SetPoint("BOTTOMLEFT", 0, 0)

                self.left:SetStartPoint("TOPLEFT", minWidth, 0)
                _G.C_Timer.After(0, function()
                    self.left:SetEndPoint("BOTTOMLEFT", 0, 0)
                end)
            else
                self.top:SetPoint("TOPLEFT", 0, 0)
                self.bottom:SetPoint("BOTTOMLEFT", minWidth, 0)

                self.left:SetStartPoint("TOPLEFT", 0, 0)
                _G.C_Timer.After(0, function()
                    self.left:SetEndPoint("BOTTOMLEFT", minWidth, 0)
                end)
            end

            if meta.rightVertex == 4 then
                self.top:SetPoint("TOPRIGHT", 0, 0)
                self.bottom:SetPoint("BOTTOMRIGHT", -minWidth, 0)

                self.right:SetStartPoint("TOPRIGHT", 0, 0)
                _G.C_Timer.After(0, function()
                    self.right:SetEndPoint("BOTTOMRIGHT", -minWidth, 0)
                end)
            else
                self.top:SetPoint("TOPRIGHT", -minWidth, 0)
                self.bottom:SetPoint("BOTTOMRIGHT", 0, 0)

                self.right:SetStartPoint("TOPRIGHT", -minWidth, 0)
                _G.C_Timer.After(0, function()
                    self.right:SetEndPoint("BOTTOMRIGHT", 0, 0)
                end)
            end
        end

        if meta.value and not meta.engine then
            -- The offsets above overwrote whatever the narrow-fill branch had
            -- applied; invalidate its cache so UpdateTrapezoid re-applies.
            meta.lastVertexOfs = nil
            SetBarValue(self, meta.value)
        end
    end
end

local function OnSizeChanged(self, width, height)
    -- Layout engine can propagate secret taint through anchor chains
    -- (e.g. prediction bars anchored to a health fill sized by secret values).
    -- Ignore these callbacks; our explicit SetSize calls will fire non-secret ones.
    if _G.issecretvalue(width) or _G.issecretvalue(height) then return end
    local meta = bars[self]
    meta.maxWidth = width
    meta.minWidth = height
    UpdateAngle(self)
end

--[[ Base mixin — shared by all angle types ]]--
local Frame_SetWidth = _G.getmetatable(_G.UIParent).__index.SetWidth
local Frame_SetSize = _G.getmetatable(_G.UIParent).__index.SetSize
local BaseAngleMixin = {}
function BaseAngleMixin:SetWidth(width)
    local meta = bars[self]
    if meta and meta.isPredictionWidget then
        Frame_SetWidth(self, width)
    else
        Frame_SetWidth(self, meta.minWidth + width)
    end
    if meta and meta.isTex then
        OnSizeChanged(self, width, self:GetHeight())
    end
end
function BaseAngleMixin:SetSize(width, height)
    Frame_SetSize(self, height + width, height)
    -- Always call OnSizeChanged synchronously so meta.maxWidth/minWidth are set
    -- before the first SetValue call (the script fires asynchronously in WoW).
    -- For textures (isTex), pass the logical width; for StatusBars, pass the frame width.
    local meta = bars[self]
    if meta and meta.isTex then
        OnSizeChanged(self, width, height)
    else
        OnSizeChanged(self, height + width, height)
    end
end
function BaseAngleMixin:SetAngleVertex(leftVertex, rightVertex)
    local meta = bars[self]
    meta.leftVertex = leftVertex
    meta.rightVertex = rightVertex

    local leftMod, rightMod = leftVertex % 2, rightVertex % 2
    if leftMod == 1 and rightMod == 1 then
        meta.isTrapezoid = "TOP"
    elseif leftMod == 0 and rightMod == 0 then
        meta.isTrapezoid = "BOTTOM"
    else
        meta.isTrapezoid = nil
    end
    UpdateAngle(self)

    if meta.children and #meta.children > 0 then
        for i = 1, #meta.children do
            meta.children[i]:SetAngleVertex(leftVertex, rightVertex)
        end
    end
end

--[[ AngleFrame mixin — for "Frame" type ]]--
local AngleFrameMixin = _G.Mixin({}, BaseAngleMixin)
function AngleFrameMixin:SetBackgroundColor(r, g, b, a)
    if type(r) == "table" then
        -- Colour objects (oUF 13+ colors, Aurora) have no array part: reading
        -- [1]..[4] off them gave nils and the paint was silently skipped,
        -- which is how the PvP stripe lost its flagged colour.
        if r.GetRGBA then
            r, g, b, a = r:GetRGBA()
        else
            r, g, b, a = r[1], r[2], r[3], r[4]
        end
    end
    local color = bars[self].bgColor
    color.r, color.g, color.b, color.a = r, g, b, a
    if (color.r) and (color.g) and (color.b) then
        -- Undo a SetBackgroundColorFromBoolean tint, which multiplies the paint.
        self.bg:SetVertexColor(1, 1, 1, 1)
        self.bg:SetColorTexture(r, g, b, a)
    end
end
--- Colours the background from a possibly-secret boolean: the engine picks
--- colorIfTrue or colorIfFalse (ColorMixins), so a tainted caller can show a
--- flag it may not read. Returns false where the client cannot, so the caller
--- can fall back to SetBackgroundColor.
function AngleFrameMixin:SetBackgroundColorFromBoolean(value, colorIfTrue, colorIfFalse)
    local bg = self.bg
    if not bg.SetVertexColorFromBoolean then return false end
    bg:SetColorTexture(1, 1, 1, 1)
    if not _G.pcall(bg.SetVertexColorFromBoolean, bg, value, colorIfTrue, colorIfFalse) then
        bg:SetVertexColor(1, 1, 1, 1)
        return false
    end
    return true
end
function AngleFrameMixin:GetBackgroundColor()
    return self.bg:GetColorTexture()
end
function AngleFrameMixin:SetBackgroundBorderColor(r, g, b, a)
    if type(r) == "table" then
        r, g, b, a = r[1], r[2], r[3], r[4]
    end
    local color = bars[self].borderColor
    color.r, color.g, color.b, color.a = r, g, b, a
    self.top:SetColorTexture(r, g, b, a)
    self.bottom:SetColorTexture(r, g, b, a)
    self.left:SetColorTexture(r, g, b, a)
    self.right:SetColorTexture(r, g, b, a)
end
function AngleFrameMixin:GetBackgroundBorderColor()
    local color = bars[self].bgColor
    return color.r, color.g, color.b, color.a
end

--[[ AngleStatusBar mixin — oUF StatusBar interface ]]--
local AngleStatusBarMixin = _G.Mixin({}, BaseAngleMixin)

function AngleStatusBarMixin:SetStatusBarColor(r, g, b, a)
    if type(r) == "table" then
        r, g, b, a = r[1], r[2], r[3], r[4]
    end

    local meta = bars[self]
    local color = meta.fillColor
    if r == nil then
        r = color.r or 1
        g = color.g or 1
        b = color.b or 1
        a = color.a or 1
    else
        a = a or color.a or 1
    end
    color.r, color.g, color.b, color.a = r, g, b, a

    if not meta.texture or meta.texture == "" then
        self.fill:SetColorTexture(r, g, b, a)
    else
        self.fill:SetVertexColor(r, g, b, a)
    end

    -- The native colour goes to whichever StatusBar owns the fill: the track,
    -- a prediction bar itself, or the outer bar (whose native texture is the
    -- hidden proxy on a Lua-filled bar).
    NativeStatusBar.SetStatusBarColor(meta.engine or self, r, g, b, a)
end
function AngleStatusBarMixin:GetStatusBarColor()
    local color = bars[self].fillColor
    return color.r, color.g, color.b, color.a
end

-- A path or a file ID goes onto the existing fill through SetTexture (oUF's
-- power colour update, the warlock points). Never the engine's own
-- SetStatusBarTexture with a path: that makes a new texture, without the row
-- shift and the snapping.
function AngleStatusBarMixin:SetStatusBarTexture(texture, layer)
    if not texture then return end
    local texType = type(texture)
    if texType == "string" or texType == "number" then
        bars[self].texture = texture
        if self.fill then
            self.fill:SetTexture(texture)
        end
        if layer and self.fill then
            self.fill:SetDrawLayer(layer)
        end
    elseif not bars[self].engine then
        self.fill = texture
    end
end
function AngleStatusBarMixin:GetStatusBarTexture()
    if self.fill then
        return self.fill
    end
    return nil
end

function AngleStatusBarMixin:SetMinMaxValues(minVal, maxVal)
    local meta = bars[self]
    if meta.engine then
        -- Also releases a timer the bar holds (CHECKPOINT S.11 step 5): oUF's
        -- fail and interrupt path sets the range before its SetValue.
        NativeStatusBar.SetMinMaxValues(meta.engine, minVal, maxVal)
        -- A plain range is kept for a later DisableNativeFill (soul fragments
        -- set theirs first); nothing reads it while the engine fills.
        if not (_G.issecretvalue(minVal) or _G.issecretvalue(maxVal)) then
            meta.minVal, meta.maxVal = minVal, maxVal
        end
        return
    end
    local oldMaxVal = meta.maxVal

    -- Forward to native StatusBar so oUF/WoW can read values back
    local nativeSetMinMax = _G.getmetatable(self).__index.SetMinMaxValues
    if nativeSetMinMax then
        nativeSetMinMax(self, minVal, maxVal)
    end

    -- Secret values from WoW APIs cannot be used in arithmetic
    if _G.issecretvalue(minVal) or _G.issecretvalue(maxVal) then
        meta.minVal = 0
        meta.maxVal = 0
        meta.hasSecretRange = true
        smoothBars[self] = nil
        return
    end

    meta.hasSecretRange = false
    meta.minVal = minVal
    meta.maxVal = maxVal

    local targetValue = smoothBars[self]
    if targetValue then
        local ratio = 1
        if oldMaxVal and oldMaxVal ~= 0 and maxVal ~= 0 then
            ratio = maxVal / oldMaxVal
        end
        smoothBars[self] = targetValue * ratio
    end
end
function AngleStatusBarMixin:GetMinMaxValues()
    local meta = bars[self]
    if meta.engine then
        return NativeStatusBar.GetMinMaxValues(meta.engine)
    end
    if meta.hasSecretRange then
        -- Return native values when we have secret range
        local nativeGetMinMax = _G.getmetatable(self).__index.GetMinMaxValues
        if nativeGetMinMax then
            return nativeGetMinMax(self)
        end
    end
    return meta.minVal, meta.maxVal
end

function AngleStatusBarMixin:SetValue(value, interpolation)
    local meta = bars[self]
    if meta.engine then
        -- The engine sizes the fill, secret or not; the interpolation (oUF's
        -- element.smoothing, BF-D5) is passed on as given.
        NativeStatusBar.SetValue(meta.engine, value, interpolation)
        if not _G.issecretvalue(value) then
            meta.value = value
        end
        return
    end

    -- A Lua-filled bar (DisableNativeFill): the native call only sizes the
    -- hidden proxy; the Lua fill below is the one writer.
    local nativeSetValue = _G.getmetatable(self).__index.SetValue
    if nativeSetValue then
        nativeSetValue(self, value)
    end

    -- Secret values cannot be compared or used in arithmetic.
    -- The native StatusBar C++ engine has already sized our fill texture.
    -- Read back the computed width and use it for trapezoid vertex offsets.
    if _G.issecretvalue(value) then
        if meta.smooth then
            smoothBars[self] = nil
        end
        meta.hasSecretRange = true

        -- The native engine sized fill. Read back the width for vertex offsets.
        local width = self.fill:GetWidth()
        if not _G.issecretvalue(width) and width > 0.001 then
            -- We have a usable width — update trapezoid geometry
            self.fill:SetShown(true)
            UpdateTrapezoid(self, meta, width)
        else
            -- Width is also secret or zero — let native rendering show through
            self.fill:SetShown(true)
        end
        return
    end

    -- Non-secret value with secret range: the native engine has already
    -- sized the fill correctly (e.g. prediction amount with secret max health).
    -- Read back the computed width instead of using our Lua formula.
    if meta.hasSecretRange then
        local width = self.fill:GetWidth()
        if not _G.issecretvalue(width) and width > 0.001 then
            self.fill:SetShown(true)
        else
            self.fill:SetShown(false)
        end
        return
    end

    if type(meta.maxVal) == "number" and value > meta.maxVal then
        value = meta.maxVal
    end

    if meta.smooth then
        smoothBars[self] = value
    else
        SetBarValue(self, value)
    end
end
function AngleStatusBarMixin:GetValue()
    local meta = bars[self]
    if meta.engine then
        return NativeStatusBar.GetValue(meta.engine)
    end
    return meta.value
end

-- Cast bars (oUF's castbar and its GCD bar): the engine runs the timer on the
-- track. The outer bar gets none, and GetTimerDuration reads the track's.
function AngleStatusBarMixin:SetTimerDuration(duration, interpolation, direction)
    NativeStatusBar.SetTimerDuration(bars[self].engine or self, duration, interpolation, direction)
end
function AngleStatusBarMixin:GetTimerDuration()
    return NativeStatusBar.GetTimerDuration(bars[self].engine or self)
end

-- The Lua smoothing ticker serves the Lua-filled bars only; on a bar with a
-- track the engine eases (BF-D5, oUF's element.smoothing).
function AngleStatusBarMixin:SetSmooth(isSmooth)
    bars[self].smooth = isSmooth
end

--- The fill's straight run, w: the track's width. Prediction bars are sized to
--- it, so a heal of share p is as long as a health fill of share p.
function AngleStatusBarMixin:GetTrackWidth()
    local meta = bars[self]
    local width = meta.maxWidth - meta.minWidth
    return width > 0 and width or 0
end

-- An end texture sits at the track's full end: the right end filling from
-- the left, the left end when reversed, its art mirrored there. The row shift
-- is applied last, so the slant survives the texture coordinates.
function PlaceEndTexture(meta, info)
    local texture, side = info.texture, meta.isReverseFill and "LEFT" or "RIGHT"
    texture:ClearAllPoints()
    texture:SetPoint("TOP" .. side, meta.track)
    texture:SetPoint("BOTTOM" .. side, meta.track)
    -- A share of the bar's height, so it follows a HuD size change
    texture:SetWidth(_G.max(3, _G.floor(meta.minWidth * info.share + 0.5)))
    if meta.isReverseFill then
        texture:SetTexCoord(1, 0, 0, 1)
    else
        texture:SetTexCoord(0, 1, 0, 1)
    end
    if meta.minWidth > 0 then
        SetRowShift(texture, meta)
    end
end

--- A glow over the fill at the bar's full end, inside the border, with the
--- bar's slant (the track's row shift): the over-absorb mark (B365), drawn
--- with Blizzard's own over-absorb art (soft falloff built in, additive), as
--- its unit frames and nameplates do. It sits on the chrome, under the
--- border. Follows the fill direction. r, g, b tint it (1, 1, 1 for none).
function AngleStatusBarMixin:CreateEndGlow(share, r, g, b, a)
    local meta = bars[self]
    local texture = meta.chrome:CreateTexture(nil, "ARTWORK")
    texture:SetTexture([[Interface\RaidFrame\Shield-Overshield]])
    texture:SetBlendMode("ADD")
    texture:SetVertexColor(r or 1, g or 1, b or 1, a or 1)
    texture:SetTexelSnappingBias(0.0)
    texture:SetSnapToPixelGrid(false)
    local info = {
        texture = texture,
        share = share,
    }
    meta.endTextures = meta.endTextures or {}
    _G.tinsert(meta.endTextures, info)
    PlaceEndTexture(meta, info)
    return texture
end

--- The outer bar's levels: the track at the bar's level, the chrome (border,
--- safe zone, ticks) one above it. Re-asserted on every change, so a later
--- SetFrameLevel (HealthBG, PowerBG) does not leave them behind.
function AngleStatusBarMixin:SetFrameLevel(level)
    NativeStatusBar.SetFrameLevel(self, level)
    local meta = bars[self]
    if meta.track then
        meta.track:SetFrameLevel(level)
    end
    if meta.chrome then
        meta.chrome:SetFrameLevel(level + 1)
    end
end

--- Pairs a bar with the alternative style's background bar (HealthBG,
--- PowerBG) one level below it. While that bar is shown, this bar's own
--- background goes to alpha 0: it sits over the background bar's fill and
--- would dim it (CHECKPOINT S.7); the background bar keeps its own, so the
--- fill still sits on the same black as on 4.3.3. When it is hidden (faded,
--- or the style switched off) the background comes back.
function AngleStatusBarMixin:SetBackgroundBar(bgBar)
    local bg = self.bg
    -- Shown state, not alpha: SetBackgroundColor resets the vertex colour,
    -- which would bring an alpha 0 back (phase 6 review)
    bgBar:HookScript("OnShow", function() bg:Hide() end)
    bgBar:HookScript("OnHide", function() bg:Show() end)
    bg:SetShown(not bgBar:IsVisible())
end

--- Opts a bar out of the track: the Lua fill on the outer bar becomes the one
--- writer, as before model A. For bars whose values are always plain and whose
--- shape no row shift draws: Stagger and soul fragments (TOP trapezoids).
--- Bars that may receive secret values (Health, CastBar) must NOT call this.
function AngleStatusBarMixin:DisableNativeFill()
    local meta = bars[self]
    if not meta.track then return end

    meta.track:Hide()
    meta.track, meta.trackFill, meta.engine = nil, nil, nil

    local fill = self:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOP")
    fill:SetPoint("BOTTOM")
    fill:SetPoint(meta.isReverseFill and "RIGHT" or "LEFT")
    self.fill = fill
    _G.tinsert(meta.regions, fill)
    if meta.texture then
        fill:SetTexture(meta.texture)
    end
    if meta.fillColor.r then
        self:SetStatusBarColor()
    end
    -- The native engine keeps sizing the hidden proxy set at creation.
    UpdateAngle(self)
end

function AngleStatusBarMixin:SetReverseFill(isReverseFill)
    local meta = bars[self]
    isReverseFill = not not isReverseFill

    -- B24: Health.PreUpdate calls this on EVERY health update — including the
    -- 0.5s eventless poll (ToT/focustarget) — and the ClearAllPoints +
    -- re-anchor below tore the fill down and rebuilt it each tick: the
    -- visible 2Hz flicker on both eventless frames. Idempotent now; the
    -- creation-time anchors (TOP/BOTTOM/LEFT, isReverseFill=false) match the
    -- guard's initial state, so the first real flip still applies.
    -- (An anchor-verification variant was tried 2026-08-21 and REVERTED the
    -- same night: its check failed per tick and brought the re-anchor churn
    -- back. If dark/empty fills on target/focus are seen again after idling,
    -- run `/realdev fillstate` before and after — that decides whether the
    -- native engine actually rewrites these anchors.)
    if meta.isReverseFill == isReverseFill then return end
    meta.isReverseFill = isReverseFill

    -- On the engine's fill the native call is all: the engine moves the fill
    -- to the other end itself and keeps the row shift (CHECKPOINT S.2). No
    -- anchor is written; the engine owns the fill's points (S.1).
    if meta.engine then
        NativeStatusBar.SetReverseFill(meta.engine, isReverseFill)
        if meta.endTextures then
            for _, info in _G.ipairs(meta.endTextures) do
                PlaceEndTexture(meta, info)
            end
        end
        return
    end

    -- Re-anchoring the fill discards the narrow-fill SetPoint tweak;
    -- invalidate the trapezoid cache so the next value update re-applies it.
    meta.lastVertexOfs = nil
    -- Sync native StatusBar state for oUF compatibility (Defect 1.3)
    local nativeSetReverseFill = _G.getmetatable(self).__index.SetReverseFill
    if nativeSetReverseFill then
        nativeSetReverseFill(self, isReverseFill)
    end
    self.fill:ClearAllPoints()
    self.fill:SetPoint("TOP")
    self.fill:SetPoint("BOTTOM")
    if isReverseFill then
        self.fill:SetPoint("RIGHT")
    else
        self.fill:SetPoint("LEFT")
    end
end
function AngleStatusBarMixin:GetReverseFill()
    return bars[self].isReverseFill
end

function AngleStatusBarMixin:SetOrientation(orientation) -- luacheck: ignore
end
function AngleStatusBarMixin:GetOrientation()
    return "HORIZONTAL"
end

--[[ Frame Construction ]]--
local function SetPixels(texture)
    texture:SetTexelSnappingBias(0.0)
    texture:SetSnapToPixelGrid(false)
end

local function SetAngleFrameDefaults(frame)
    frame:SetScript("OnSizeChanged", OnSizeChanged)

    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetColorTexture(0, 0, 0, 0.5)
    bg:SetAllPoints()
    SetPixels(bg)
    frame.bg = bg

    local top = frame:CreateTexture(nil, "BORDER")
    top:SetColorTexture(0, 0, 0)
    top:SetPoint("TOPLEFT")
    top:SetPoint("TOPRIGHT")
    top:SetHeight(1)
    SetPixels(top)
    frame.top = top

    local bottom = frame:CreateTexture(nil, "BORDER")
    bottom:SetColorTexture(0, 0, 0)
    bottom:SetPoint("BOTTOMLEFT")
    bottom:SetPoint("BOTTOMRIGHT")
    bottom:SetHeight(1)
    SetPixels(bottom)
    frame.bottom = bottom

    local left = frame:CreateLine(nil, "BORDER")
    left:SetColorTexture(0, 0, 0)
    left:SetThickness(0.5)
    left:SetStartPoint("TOPLEFT")
    left:SetEndPoint("BOTTOMLEFT")
    SetPixels(left)
    frame.left = left

    local right = frame:CreateLine(nil, "BORDER")
    right:SetColorTexture(0, 0, 0)
    right:SetThickness(0.5)
    right:SetStartPoint("TOPRIGHT")
    right:SetEndPoint("BOTTOMRIGHT")
    SetPixels(right)
    frame.right = right
end

local function CreateAngleFrame(name, parent)
    local frame = _G.CreateFrame("Frame", name, parent)
    SetAngleFrameDefaults(frame)
    return frame
end

-- Model A's frames (draw order, design.md "Draw order under model A"), at the
-- outer bar's level L: its background, then the track's fill, then the chrome
-- (L + 1) with the border and, on a cast bar, the safe zone and the ticks.
-- Angled children of the bar (predictions, stripes, end boxes) go to L + 2 in
-- CreateAngle. Returns the bar, the track and the chrome.
local function CreateAngleStatusBar(name, parent)
    local bar = _G.CreateFrame("StatusBar", name, parent)
    SetAngleFrameDefaults(bar)
    bar:SetScript("OnSizeChanged", OnSizeChanged)
    _G.Mixin(bar, AngleFrameMixin)
    local level = bar:GetFrameLevel()

    -- The outer bar's own native texture: a hidden proxy. The outer bar holds
    -- no value, so it is never sized (a Lua-filled bar's native calls size it).
    local proxy = bar:CreateTexture(nil, "ARTWORK")
    proxy:SetPoint("TOP")
    proxy:SetPoint("BOTTOM")
    proxy:SetPoint("LEFT")
    proxy:SetAlpha(0)
    NativeStatusBar.SetStatusBarTexture(bar, proxy)

    -- The track: its native texture is the visible fill. RealUI sets the fill's
    -- anchors, offsets and snapping once; the engine replaces the points with
    -- its own on the first value and keeps the offsets (CHECKPOINT S.1).
    local track = _G.CreateFrame("StatusBar", nil, bar)
    track:SetPoint("TOPLEFT")
    track:SetPoint("BOTTOMLEFT")
    track:SetWidth(1)
    track:SetFrameLevel(level)
    local fill = track:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOP")
    fill:SetPoint("BOTTOM")
    fill:SetPoint("LEFT")
    SetPixels(fill)
    track:SetStatusBarTexture(fill)
    bar.fill = fill

    -- The chrome: the border over the fill (S.7).
    local chrome = _G.CreateFrame("Frame", nil, bar)
    chrome:SetAllPoints()
    chrome:SetFrameLevel(level + 1)
    for _, piece in _G.ipairs({bar.top, bar.bottom, bar.left, bar.right}) do
        piece:SetParent(chrome)
        piece:SetDrawLayer("OVERLAY")
    end

    return bar, track, chrome
end

-- Lightweight StatusBar for prediction overlays (no background or borders).
-- No track: the bar's own native texture is its fill, sized by the engine
-- only, with the track's row shift (meta.engine is the bar itself).
local function CreateAnglePredictionBar(name, parent)
    local bar = _G.CreateFrame("StatusBar", name, parent)
    bar:SetScript("OnSizeChanged", OnSizeChanged)

    local fill = bar:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOP")
    fill:SetPoint("BOTTOM")
    fill:SetPoint("LEFT")
    SetPixels(fill)
    bar.fill = fill
    NativeStatusBar.SetStatusBarTexture(bar, fill)

    return bar
end

local function NewBarMeta(smooth)
    return {
        regions = {},
        children = {},
        fillColor = {},
        bgColor = {},
        borderColor = {},
        minWidth = 0,
        maxWidth = 0,
        minVal = 0,
        maxVal = 0,
        leftVertex = 1,
        rightVertex = 4,
        smooth = smooth,
        value = 0,
        isReverseFill = false,
        hasSecretRange = false,
        hasBG = true,
    }
end

-- An angled child of a bar with a track (prediction bars, stripes, end boxes)
-- sits above the bar's chrome, so the border stays under it as on 4.3.3
-- (design.md, the level table: L + 2).
local function RaiseOverChrome(child, parentMeta)
    if parentMeta.chrome then
        child:SetFrameLevel(parentMeta.chrome:GetFrameLevel() + 1)
    end
end

--[[ CreateAngle factory ]]--
function AngleStatusBar:CreateAngle(frameType, name, parent)
    if frameType == "Texture" then
        local texture = parent:CreateTexture(name, "ARTWORK")
        _G.Mixin(texture, BaseAngleMixin)

        bars[texture] = {
            minWidth = 0,
            maxWidth = 0,
            leftVertex = 1,
            rightVertex = 4,
            isTex = true,
        }

        local parentMeta = bars[parent]
        if parentMeta then
            _G.tinsert(parentMeta.regions, texture)
            texture:SetAngleVertex(parentMeta.leftVertex, parentMeta.rightVertex)
            -- A cast bar's safe zone and ticks draw over the fill: they keep
            -- the bar's vertices (its regions list) and move to its chrome,
            -- which covers the bar exactly, so anchors without a relative
            -- frame land where they did.
            if parentMeta.chrome then
                texture:SetParent(parentMeta.chrome)
            end
        end

        return texture

    elseif frameType == "Frame" then
        local frame = CreateAngleFrame(name, parent)
        _G.Mixin(frame, AngleFrameMixin)

        bars[frame] = {
            regions = {},
            children = {},
            bgColor = {},
            borderColor = {},
            minWidth = 0,
            maxWidth = 0,
            leftVertex = 1,
            rightVertex = 4,
            hasBG = true,
        }
        _G.tinsert(bars[frame].regions, frame.bg)

        local parentMeta = bars[parent]
        if parentMeta then
            _G.tinsert(parentMeta.children, frame)
            RaiseOverChrome(frame, parentMeta)
            frame:SetAngleVertex(parentMeta.leftVertex, parentMeta.rightVertex)
        end

        return frame

    elseif frameType == "CastBar" or frameType == "StatusBar" then
        local bar, track, chrome = CreateAngleStatusBar(name, parent)
        _G.Mixin(bar, AngleStatusBarMixin)

        local meta = NewBarMeta(true)
        meta.track, meta.trackFill, meta.engine, meta.chrome = track, bar.fill, track, chrome
        bars[bar] = meta
        -- The track's fill is not a region: it takes the row shift, not the
        -- pinch (UpdateTrack). Nor is the track a child: it is a plain
        -- StatusBar, and SetAngleVertex would not reach it.
        _G.tinsert(meta.regions, bar.bg)

        local parentMeta = bars[parent]
        if parentMeta then
            _G.tinsert(parentMeta.children, bar)
            bar:SetAngleVertex(parentMeta.leftVertex, parentMeta.rightVertex)
        end

        return bar

    elseif frameType == "Prediction" then
        local bar = CreateAnglePredictionBar(name, parent)
        _G.Mixin(bar, AngleStatusBarMixin)

        local meta = NewBarMeta(false)
        meta.hasBG = false
        meta.isPredictionWidget = true
        meta.engine = bar
        bars[bar] = meta
        _G.tinsert(meta.regions, bar.fill)

        local parentMeta = bars[parent]
        if parentMeta then
            _G.tinsert(parentMeta.children, bar)
            RaiseOverChrome(bar, parentMeta)
            bar:SetAngleVertex(parentMeta.leftVertex, parentMeta.rightVertex)
        end

        return bar
    end
end
oUF:RegisterMetaFunction("CreateAngle", AngleStatusBar.CreateAngle)

--[[ Utility: attach a frame to an angled bar with vertex-aware offset ]]--
local pointToVertex = {
    ["TOPLEFT"] = 1,
    ["BOTTOMLEFT"] = 2,
    ["TOPRIGHT"] = 3,
    ["BOTTOMRIGHT"] = 4,
}
--[[ Test utility: expose bar metadata for property tests ]]--
function AngleStatusBar:GetBarMeta(bar)
    return bars[bar]
end

--[[ Expose SetBarValue for external callers (the dev tests) ]]--
-- A bar with a track has no Lua writer: there this is a plain SetValue.
function AngleStatusBar:SetBarValue(bar, value)
    local meta = bars[bar]
    if meta and meta.engine then
        bar:SetValue(value)
        return
    end
    SetBarValue(bar, value)
end

function AngleStatusBar:AttachFrame(frame, point, bar, relPoint, xOffset, yOffset)
    local meta = bars[bar]

    local vertex = pointToVertex[relPoint]
    if vertex then
        if meta.leftVertex == vertex then
            xOffset = meta.minWidth
        end
        if meta.rightVertex == vertex then
            xOffset = -meta.minWidth
        end
    end

    frame:SetPoint(point, bar, relPoint, xOffset, yOffset)
end
