local _, private = ...

-- RealUI --
local RealUI = private.RealUI

--[[ The aura button look (spec aura-setup-review, task 2.3; Requirement 8).

     One function for every RealUI aura icon: the HuD rows and the raid cells
     today (through UnitFrames.CreateAuraElement), RealUI_Auras' rows later
     (from their container's initializeFrame). It takes the button's widgets
     instead of reading oUF's field names, so a caller without oUF can use it.

       RealUI.StyleAuraButton(button, widgets, opts)
       RealUI.GetAuraDurationTextFormat()   -- textFormat for SetDurationText
       RealUI.GetAuraDurationFormatter()    -- textFormatter fallback

     Moved from UnitFrames.lua (AuraPostCreateButton and the duration format)
     with one change, AS-D6 a: the stack count sits at the top right; the time
     stays at the bottom centre.

     AS-D19 a: on icons under 24 units (the boss rows' 20) both texts use the
     10px NumberFont_Shadow_Tiny, so the count and a "59m" fit one above the
     other. Icons of 24 and over keep NumberFont_Outline_Med for the count and
     NumberFont_Shadow_Small for the time. The anchors are the same for both. ]]

-- AS-D19 a: icons with an edge below this use the tiny number font.
local SMALL_ICON_SIZE = 24

-- B308: the outline on the count and the time of the aura rows (every caller
-- but the raid cells' mini icons, opts.small). The font object still gives
-- the face and the size; only its flags change: a thick outline on icons of
-- 24 and over, a plain outline on the 10px tiny font, where a thick one fills
-- the digits in. Text style only, no anchor or size changes.
-- The face and size are read from the named font object, never from the
-- string: these strings sit on AuraContainer buttons, whose region getters can
-- return secret values in 12.1 (see Base.CropIcon), and the initializer that
-- calls this also runs in combat when the engine adds buttons.
local function OutlineNumbers(fontString, fontObjectName, tiny)
    local fontObject = _G[fontObjectName]
    if not fontObject then return end
    local font, fontSize = fontObject:GetFont()
    if font and fontSize then
        fontString:SetFont(font, fontSize, tiny and "OUTLINE" or "THICKOUTLINE")
    end
end
RealUI.AuraNumberOutline = OutlineNumbers

-- B19/B45: the timer text we could never restyle is the COOLDOWN WIDGET's
-- built-in countdown (CooldownFrameTemplate draws it by default), not something
-- oUF owns — hence the silent SetFontObject refusals.
--
-- oUF 14 provides the supported route: pass `showDuration` and it creates a
-- `button.Time` FontString and drives it via button:SetDurationText(), with
-- durationFormat / durationFormatter / durationColors as options
-- (oUF/elements/auras.lua:181-190). That FontString is oUF's, so it is ours to
-- style and position. Hiding the cooldown's own numbers leaves exactly one
-- timer per icon. No secret aura data is read at any point.
-- Mirrors Blizzard's DefaultAuraDurationFormatter
-- (Blizzard_AuraContainerShared.lua:93-98) so we own it rather than inherit it.
--
-- B19: the SecondsFormatter path rendered "51 m" — the space belongs to the
-- locale's OneLetter abbreviation ("%d m"), and SetStripIntervalWhitespace
-- only removes whitespace BETWEEN intervals, so no formatter tweak can drop
-- it. The structured textFormat (DurationTextBindingFormatOptions) owns the
-- whole string instead: a NumericRuleFormatter with magnitude breakpoints
-- renders bare seconds, then 51m / 3h / 2d. Seconds round up so 0.4s reads
-- "1", not "0".
--
-- B364: m/h/d round to nearest, as CooldownCount does (and Blizzard's
-- SecondsToTimeAbbrev rounds up): the quotient division alone floored, so a
-- fresh 1h 59m buff read "1h". The breakpoint's step rounds the input before
-- the division; the thresholds sit where the rounded value reaches the next
-- unit (59.5 s, 59.5 m, 23.5 h, CooldownCount's), so "60m" and "24h" never show.
local durationTextFormat
function RealUI.GetAuraDurationTextFormat()
    if durationTextFormat == nil then
        durationTextFormat = false
        if _G.C_StringUtil and _G.C_StringUtil.CreateNumericRuleFormatter then
            local ok, formatter = _G.pcall(_G.C_StringUtil.CreateNumericRuleFormatter)
            if ok and formatter then
                local Nearest = _G.Enum.NumericRuleFormatRounding.Nearest
                local set = _G.pcall(formatter.SetBreakpoints, formatter, {
                    { threshold = 0, format = "%d", components = {
                        { step = 1, rounding = _G.Enum.NumericRuleFormatRounding.Up },
                    } },
                    { threshold = 59.5, step = 60, rounding = Nearest,
                      format = "%dm", components = { { div = 60 } } },
                    { threshold = 3570, step = 3600, rounding = Nearest,
                      format = "%dh", components = { { div = 3600 } } },
                    { threshold = 84600, step = 86400, rounding = Nearest,
                      format = "%dd", components = { { div = 86400 } } },
                })
                if set then
                    durationTextFormat = {
                        -- The binding's placeholder syntax is "{}", one per
                        -- component ("%s" reads as zero placeholders and
                        -- SetTextFormat rejects the mismatch).
                        formatString = "{}",
                        components = {
                            {
                                property = _G.Enum.DurationTextBindingProperty.RemainingDuration,
                                formatter = formatter,
                            },
                        },
                    }
                end
            end
        end
    end
    return durationTextFormat or nil
end

-- Fallback when NumericRuleFormatter is unavailable: the old SecondsFormatter
-- ("51 m" spacing and all). SetDurationText only consults textFormatter when
-- no textFormat was given.
local durationFormatter
function RealUI.GetAuraDurationFormatter()
    if durationFormatter == nil and _G.C_StringUtil and _G.C_StringUtil.CreateSecondsFormatter then
        local ok, formatter = _G.pcall(_G.C_StringUtil.CreateSecondsFormatter)
        if ok and formatter then
            _G.pcall(formatter.SetDefaultAbbreviation, formatter, _G.Enum.SecondsFormatterAbbreviation.OneLetter)
            _G.pcall(formatter.SetMinInterval, formatter, _G.Enum.SecondsFormatterInterval.Seconds)
            _G.pcall(formatter.SetDesiredUnitCount, formatter, 1)
            _G.pcall(formatter.SetStripIntervalWhitespace, formatter, true)
            durationFormatter = formatter
        else
            durationFormatter = false
        end
    end
    return durationFormatter or nil
end

--- Style one aura button. Call it once, when the button is created; it is
-- never re-run on a live button (Requirement 8.5).
-- @param button  the engine's aura button (CustomAuraButton): CreateTexture
--                and, if present, AddPandemicRegion are called on it
-- @param widgets table, every field optional:
--                icon     the icon texture
--                cooldown the Cooldown frame, if the button has one
--                count    the stack count FontString
--                time     the duration FontString (driven by SetDurationText)
--                border   a texture registered with AddDispelTypeTexture,
--                         style PreserveAsset (the dispel colour)
-- @param opts    table or nil:
--                pandemic  add the white pandemic border (B193)
--                small     the raid cells' mini icons keep their look: the
--                          count stays where the caller put it and `size`
--                          is ignored, so the fonts stay as below
--                size      the icon's edge in units, the number the row's
--                          buttons are sized to (AddGroup's `size`). Under
--                          24, the count and the time both use
--                          NumberFont_Shadow_Tiny (AS-D19 a). Nil or not a
--                          number: the 24-and-over fonts.
-- Writes no field on the button or its widgets and reads no aura data.
function RealUI.StyleAuraButton(button, widgets, opts)
    opts = opts or {}
    local icon = widgets.icon

    -- AS-D19 a. `size` is a profile setting, never aura data.
    local size = opts.size
    local tiny = not opts.small and _G.type(size) == "number" and size < SMALL_ICON_SIZE

    if icon then
        _G.Aurora.Base.CropIcon(icon, button)
    end

    -- B19: the double icon on dispellable target debuffs. With the default
    -- Border style the engine stamps AuraUtil.SetAuraBorderAtlas — full-size
    -- Blizzard border art at OVERLAY over our cropped icon, reading as two
    -- stacked squares. The group passes dispelBorderStyle = PreserveAsset, so
    -- the engine only ever SetVertexColors this texture (dispel color,
    -- through oUF's colors.dispel map) and never touches its asset. Reshape
    -- it into Aurora's iconBorder geometry — a white fill 1px outside the
    -- icon at BACKGROUND 1: above the black CropIcon border (BACKGROUND 0),
    -- below the icon. Dispellable debuffs get a colored 1px border, exactly
    -- the RealUI button style. NOT done in Auras:PostUpdate (oUF 14.0.1):
    -- that fires only on oUF-initiated updates, while the engine restyles
    -- recycled buttons on its own — asset-preservation is the reliable path.
    local border = widgets.border
    if border then
        border:SetColorTexture(1, 1, 1)
        border:SetDrawLayer("BACKGROUND", 1)
        border:ClearAllPoints()
        if icon then
            border:SetPoint("TOPLEFT", icon, -1, 1)
            border:SetPoint("BOTTOMRIGHT", icon, 1, -1)
        else
            border:SetAllPoints(button)
        end
    end

    -- AS-D6 a: the count at the top right, the time at the bottom centre, so
    -- "9m" and a count of 3 no longer read as "9m3". The count FontString may
    -- sit on a text frame above the cooldown; it is anchored to the button,
    -- which that frame covers exactly.
    local count = widgets.count
    if count then
        local countFont = tiny and "NumberFont_Shadow_Tiny" or "NumberFont_Outline_Med"
        count:SetFontObject(countFont)
        if not opts.small then
            OutlineNumbers(count, countFont, tiny)
            count:ClearAllPoints()
            count:SetPoint("TOPRIGHT", button, "TOPRIGHT", -1, -1)
        end
    end

    -- B193: pandemic cue. A white fill in the dispel border's geometry, one
    -- sublevel above it: while the debuff is inside its pandemic window (the
    -- part of it a refresh carries over, C_UnitAuras.GetRefreshCarryOverDuration)
    -- the 1px border turns white. The engine owns the shown state.
    if opts.pandemic and button.AddPandemicRegion and icon then
        local pandemic = button:CreateTexture(nil, "BACKGROUND", nil, 2)
        pandemic:SetColorTexture(1, 1, 1)
        pandemic:SetPoint("TOPLEFT", icon, -1, 1)
        pandemic:SetPoint("BOTTOMRIGHT", icon, 1, -1)
        pandemic:Hide()
        _G.pcall(button.AddPandemicRegion, button, pandemic)
    end

    -- Blizzard's countdown numbers on the cooldown spiral: unstylable from here
    -- and the source of the oversized digits. The time FontString replaces them.
    local cooldown = widgets.cooldown
    if cooldown and cooldown.SetHideCountdownNumbers then
        cooldown:SetHideCountdownNumbers(true)
    end

    local time = widgets.time
    if time then
        -- NumberFont_Outline_Small does NOT exist; the outline family is only
        -- Med/Large/Huge. Shadow_Small (12px) is the time font on icons of
        -- 24 and over; Shadow_Tiny (10px) on smaller ones, AS-D19 a.
        local timeFont = tiny and "NumberFont_Shadow_Tiny" or "NumberFont_Shadow_Small"
        time:SetFontObject(timeFont)
        if not opts.small then
            OutlineNumbers(time, timeFont, tiny)
        end
        time:ClearAllPoints()
        time:SetPoint("BOTTOM", button, "BOTTOM", 0, 1)
    end
end
