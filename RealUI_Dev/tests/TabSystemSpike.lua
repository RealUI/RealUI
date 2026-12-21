local ADDON_NAME, ns = ... -- luacheck: ignore

-- /realdev tabprobe <sub> [args]
--
-- aurora-tab-system-skin phase 1 (task 1.1, B293): the probe behind CHECKPOINT S.
-- Nothing here ships. See .kiro/specs/aurora-tab-system-skin/design.md for the
-- shapes (F flat, P panel, R regions) and the open plate's form and colour (TS-D7).
--
--   read [seconds]     every tab of the window's strips: sizes, art, layers, protection.
--                      Reads only. "read 5" waits first, so a flyout can be opened
--   strip              a mock-up window of the probe's own: each shape on bottom, top and
--                      icon tabs, no open plate (the comparison)
--   strip mark         the open plate's four pairs (all or middle, highlight or light) per
--                      shape, on bottom and top text tabs
--   strip icon         icon tabs: Blizzard's pieces alone (R), and "fit": Aurora's panel drawn
--                      round the icon instead of round the tab. Open mark: Blizzard's glow, the
--                      glow in the highlight colour and, under fit, a plain outline
--   apply <flat|panel|regions> [mark [all|middle] [light|highlight]] [alpha]
--                      the same on the real window's tabs, until a /reload. "mark" alone is
--                      "mark all highlight". "alpha" empties the plates by alpha instead of
--                      by texture (S.2's fallback)
--   apply panel fit [glow|tint|outline]
--                      panel, with the icon tabs fitted as in "strip icon"; outline if unsaid
--   under              flat shape only: the fill (normal and disabled texture) moves below
--                      the open plate, on the mock-up and on the real tabs
--   empty <tex|alpha>  step 1 of the skin alone, on the real tabs
--   watch              on/off: prints when the category strip's child count changes
--   plant              writes one key on one real tab: the scan's positive control. Last
--   clear              removes the mock-up window
--
-- On Blizzard's tabs: widget calls only, no hook, no script and, "plant" apart, no key.
-- One shape per /reload, and the window is never loaded from here.
--
-- The mock-up's icon tabs do not go through Blizzard's SetSquareMode: it writes a
-- file-local (TabSideExtraSpacing) every tab in the game is measured with, and nothing
-- puts that back. Called from here it would narrow and taint the real tabs' next
-- UpdateTabWidth, which is what S.2, S.6 and S.11 look at.

-- Aurora's LAYER2_HOVER_ALPHA and LAYER2_PRESSED_STEP (Skin/skin.lua), which are local there
local HOVER_ALPHA = 0.08
local LIGHT_STEP = 0.25

local CLOSED_KEYS = { "Left", "Middle", "Right" }
local OPEN_KEYS = { "LeftActive", "MiddleActive", "RightActive" }
local HOVER_KEYS = { "LeftHighlight", "MiddleHighlight", "RightHighlight" }
local SQUARE_KEYS = { "SquareBackground", "SquareBackgroundActive", "SquareBackgroundActiveGlow" }
local SQUARE_ATLAS = {
    SquareBackground = "spellbook-Tab-Frame-C60",
    SquareBackgroundActive = "spellbook-Tab-Frame-Glow-C60",
    SquareBackgroundActiveGlow = "spellbook-Tab-Frame-glow-gradient-C60",
}
local STATE_TEXTURES = { "Normal", "Pushed", "Disabled", "Highlight" }
local SHAPES = { "flat", "panel", "regions" }
local SHAPE_NAMES = { flat = "F flat", panel = "P panel", regions = "R regions" }
local PLANT_KEY = "RealUIDevTabProbe"

local probe                                       -- the mock-up window
local applied                                     -- what the real tabs wear: { key, text, shape, under }
local watcher                                     -- the watch ticker
local stock = _G.setmetatable({}, { __mode = "k" }) -- tab -> its widths when the probe first saw it

-- Helpers ---------------------------------------------------------------------

local function Print(fmt, ...)
    _G.print("|cff00ccff[tabprobe]|r " .. fmt:format(...))
end

local function IsSecret(v)
    return _G.issecretvalue and _G.issecretvalue(v)
end

local function Num(v)
    if IsSecret(v) then return "<secret>" end
    if type(v) == "number" then return ("%.1f"):format(v) end
    return tostring(v)
end

local function Text(v)
    if IsSecret(v) then return "<secret>" end
    return tostring(v)
end

local function RGB(r, g, b)
    if IsSecret(r) or type(r) ~= "number" then return "?" end
    return ("%.2f,%.2f,%.2f"):format(r, g, b)
end

local function LayerText(region)
    local layer, sublevel = region:GetDrawLayer()
    return ("%s/%s"):format(Text(layer), Text(sublevel))
end

local function Protection(frame)
    local isProtected, explicit = frame:IsProtected()
    if IsSecret(isProtected) then return "<secret>" end
    return ("%s%s"):format(isProtected and "yes" or "no", explicit and " (explicit)" or "")
end

-- Aurora comes in through RealUI_Skins; looked up when a command runs.
local function GetAurora()
    local Aurora = _G.Aurora
    if Aurora and Aurora.Skin and Aurora.Skin.TaintSafeFrameTypeButton then
        return Aurora
    end
    Print("Aurora is not loaded (RealUI_Skins): the shapes need its button primitive")
end

-- One text window, cleared on each run; chat without LibTextDump.
local dump
local function ShowLines(lines)
    local LTD = _G.LibStub and _G.LibStub("LibTextDump-1.0", true)
    local shown = LTD and _G.pcall(function()
        dump = dump or LTD:New("tabprobe read", 900, 560)
        dump:Clear()
        for _, line in _G.ipairs(lines) do
            dump:InsertLine(dump:Lines() + 1, line) -- AddLine redraws an open window per line
        end
        dump:Display()
    end)
    if shown then
        Print("read: %d lines in the text window (Ctrl+A, Ctrl+C to copy)", #lines)
        return
    end
    for _, line in _G.ipairs(lines) do
        _G.print(line)
    end
end

-- The real tabs ---------------------------------------------------------------

local function IsTab(frame)
    return frame:IsObjectType("Button") and frame.Left and frame.MiddleActive and true or false
end

-- The children of a strip, not strip.tabs: how the skin will find them (K6).
local function Tabs(strip)
    local tabs = {}
    for _, child in _G.ipairs({ strip:GetChildren() }) do
        if IsTab(child) then
            tabs[#tabs + 1] = child
        end
    end
    return tabs
end

local function Strips()
    local window = _G.PlayerSpellsFrame
    if not window then
        Print("PlayerSpellsFrame is not loaded yet: open the talents and spell book window once, then run this again")
        return
    end
    local list = {}
    local function Add(name, strip)
        if strip then
            list[#list + 1] = { name = name, strip = strip }
        end
    end
    Add("frame tabs", window.TabSystem)
    Add("spell book categories", window.SpellBookFrame and window.SpellBookFrame.CategoryTabSystem)
    Add("talent trees", window.TalentsFrame and window.TalentsFrame.TabSystem) -- Forever only
    return list
end

-- The widths before the probe's first write; "read" compares against them.
local function Remember(tab)
    if not stock[tab] then
        stock[tab] = { tab = tab:GetWidth(), Left = tab.Left:GetWidth(), Right = tab.Right:GetWidth() }
    end
    return stock[tab]
end

local function Width(now, before)
    if IsSecret(now) or IsSecret(before) then return "<secret>" end
    if _G.math.abs(now - before) < 0.05 then return Num(now) end
    return ("%s (CHANGED, first seen %s)"):format(Num(now), Num(before))
end

-- The skin --------------------------------------------------------------------

local function EmptyRegion(region, how)
    if how == "alpha" then
        region:SetAlpha(0)
    else
        region:SetTexture("")
    end
end

-- Forms of TS-D7: which of the three open regions carry the mark.
local function IsMarked(key, form)
    return form == "all" or (form == "middle" and key == "MiddleActive")
end

local function PaintRegion(region, how, r, g, b)
    if how == "alpha" then -- keeps Blizzard's atlas: a tinted plate, not a flat one
        region:SetAlpha(1)
        region:SetDesaturated(true)
        region:SetVertexColor(r, g, b)
    else
        region:SetColorTexture(r, g, b)
    end
end

local function MarkColour(Color, name)
    if name == "light" then
        local r, g, b = Color.button:GetRGB()
        return _G.math.min(r + LIGHT_STEP, 1), _G.math.min(g + LIGHT_STEP, 1), _G.math.min(b + LIGHT_STEP, 1)
    end
    return Color.highlight:GetRGB()
end

-- Step 1: the closed and hover plates emptied, the open one flat or, with no
-- mark, emptied too.
local function StyleBlizzardPlates(Color, tab, look)
    for _, key in _G.ipairs(CLOSED_KEYS) do
        EmptyRegion(tab[key], look.how)
    end
    for _, key in _G.ipairs(HOVER_KEYS) do
        EmptyRegion(tab[key], look.how)
    end
    for _, key in _G.ipairs(OPEN_KEYS) do
        if IsMarked(key, look.form) then
            PaintRegion(tab[key], look.how, MarkColour(Color, look.colour))
        else
            EmptyRegion(tab[key], look.how)
        end
    end
end

-- Shape R: the nine regions themselves become the plates.
local function StyleInPlace(Color, tab, look)
    local r, g, b = Color.button:GetRGB()
    for _, key in _G.ipairs(CLOSED_KEYS) do
        tab[key]:SetColorTexture(r, g, b)
    end
    for _, key in _G.ipairs(HOVER_KEYS) do
        tab[key]:SetColorTexture(1, 1, 1)
        tab[key]:SetAlpha(HOVER_ALPHA)
    end
    for _, key in _G.ipairs(OPEN_KEYS) do
        if not look.form then -- the label alone: the closed plate's colour
            tab[key]:SetColorTexture(r, g, b)
        elseif IsMarked(key, look.form) then
            tab[key]:SetColorTexture(MarkColour(Color, look.colour))
        else
            tab[key]:SetTexture("")
        end
    end
end

-- Step 4 and TS-D1 b. With a mark the two open regions take the highlight
-- colour, option (b); without one they stay Blizzard's glow, option (a).
local function StyleIcon(Aurora, tab, look)
    tab.SquareBackground:SetAlpha(0)
    Aurora.Base.CropIcon(tab.Icon)
    local r, g, b = 1, 1, 1
    if look.form then
        r, g, b = Aurora.Color.highlight:GetRGB()
    end
    for i = 2, #SQUARE_KEYS do
        local region = tab[SQUARE_KEYS[i]]
        region:SetDesaturated(look.form and true or false)
        region:SetVertexColor(r, g, b)
    end
end

-- The icon tab after CHECKPOINT S load 7: the panel, and with it the hover and pressed
-- textures (anchored to it), sits round the icon and not round the wider, lower tab.
-- mark = "glow" (Blizzard's), "tint" (the same in the highlight colour) or "outline":
-- the button's disabled texture as a 2px edge behind the icon. The open tab is a
-- disabled button and no category tab is ever locked, so the engine shows it there only.
local function StyleFittedIcon(Aurora, tab, mark)
    local r, g, b = Aurora.Color.highlight:GetRGB()
    tab.SquareBackground:SetAlpha(0)
    Aurora.Base.CropIcon(tab.Icon)

    local panel = Aurora.Skin.GetButtonPanel(tab)
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", tab.Icon, -1, 1)
    panel:SetPoint("BOTTOMRIGHT", tab.Icon, 1, -1)
    panel:SetBackdropBorderColor(0, 0, 0)

    for i = 2, #SQUARE_KEYS do
        local region = tab[SQUARE_KEYS[i]]
        region:SetAlpha(mark == "outline" and 0 or 1)
        region:SetDesaturated(mark == "tint")
        if mark == "tint" then
            region:SetVertexColor(r, g, b)
        else
            region:SetVertexColor(1, 1, 1)
        end
    end

    if mark == "outline" then
        tab:SetDisabledTexture([[Interface\Buttons\WHITE8x8]])
        local edge = tab:GetDisabledTexture()
        edge:SetVertexColor(r, g, b)
        edge:SetAlpha(1)
        edge:SetBlendMode("BLEND")
        edge:SetDrawLayer("BACKGROUND", -1)
        edge:ClearAllPoints()
        edge:SetPoint("TOPLEFT", tab.Icon, -2, 2)
        edge:SetPoint("BOTTOMRIGHT", tab.Icon, 2, -2)
    end
end

-- The open tab draws the disabled texture, so both have to go under the mark.
local function LowerFill(tab)
    for _, texture in _G.ipairs({ tab:GetNormalTexture(), tab:GetDisabledTexture() }) do
        texture:SetDrawLayer("BACKGROUND", -1)
    end
end

-- look = { shape, how = "tex"|"alpha", form = nil|"all"|"middle", colour = "highlight"|"light",
--          fit = nil|"glow"|"tint"|"outline" (icon tabs, shape panel only) }
local function StyleTab(Aurora, tab, look)
    local Color, Skin = Aurora.Color, Aurora.Skin
    if look.shape == "regions" then
        StyleInPlace(Color, tab, look)
    else
        StyleBlizzardPlates(Color, tab, look)
        Skin.TaintSafeFrameTypeButton(tab, look.shape)
        -- K2: no disabled look, the open tab is a disabled button
        if look.shape == "flat" then
            tab:GetDisabledTexture():SetVertexColor(Color.button:GetRGB())
        else
            tab:ClearDisabledTexture()
        end
    end
    if tab.squareMode then
        if look.fit then
            StyleFittedIcon(Aurora, tab, look.fit)
        else
            StyleIcon(Aurora, tab, look)
        end
    end
end

-- The mock-up -----------------------------------------------------------------

local ROW_HEIGHT = 54
local BODY = 8 -- the slice of window body a mock strip hangs on

local function NewWindow(title, width)
    if probe then
        probe:Hide()
    end
    probe = _G.CreateFrame("Frame", nil, _G.UIParent)
    probe:SetPoint("CENTER")
    probe:SetFrameStrata("DIALOG")
    probe:SetClampedToScreen(true)
    probe:SetMovable(true)
    probe:EnableMouse(true)
    probe:RegisterForDrag("LeftButton")
    probe:SetScript("OnDragStart", probe.StartMoving)
    probe:SetScript("OnDragStop", probe.StopMovingOrSizing)

    local bg = probe:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.32, 0.32, 0.32)

    probe.flats = {}
    probe.y = -46
    probe:SetWidth(width)
    probe.AddText = function(self, x, y, text, font)
        local label = self:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
        label:SetPoint("TOPLEFT", x, y)
        label:SetText(text)
    end
    probe:AddText(10, -8, title .. "  (drag to move, /realdev tabprobe clear)", "GameFontNormalSmall")
end

local function FinishWindow()
    local height = 10 - probe.y
    probe:SetHeight(height)
    -- never larger than the screen; 1 where it fits
    local fit = _G.math.min((_G.UIParent:GetHeight() - 20) / height, (_G.UIParent:GetWidth() - 20) / probe:GetWidth())
    probe:SetScale(_G.math.min(1, fit))
    probe:Show()
    if fit < 1 then
        Print("the mock-up is scaled to %.2f to fit the screen: judge 1px borders on the real tabs", fit)
    end
end

local missingAtlas

-- What Init and SetSquareMode do to an icon tab, without the shared spacing (see the top).
local function MakeIconTab(tab, icon)
    for _, keys in _G.ipairs({ CLOSED_KEYS, OPEN_KEYS, HOVER_KEYS }) do
        for _, key in _G.ipairs(keys) do
            tab[key]:Hide()
        end
    end
    tab.tabIcon = icon
    tab.squareMode = true
    tab.Icon:SetTexture(icon)
    tab.Icon:Show()
    tab.IconMask:Show()
    for key, atlas in _G.next, SQUARE_ATLAS do
        if _G.C_Texture.GetAtlasInfo(atlas) then
            tab[key]:SetAtlas(atlas, true)
        else
            missingAtlas = true
        end
    end
    tab:SetWidth(tab.Icon:GetWidth() + 8)
end

local LOCK_REASON = "Locked (the probe's mock-up)"
local MOCK_TEXT = { "Talents", "Spellbook", "Locked" }
local MOCK_ICONS = {
    [[Interface\Icons\INV_Misc_Book_09]], [[Interface\Icons\INV_Misc_Gear_01]], [[Interface\Icons\INV_Misc_Key_03]],
}

-- kind = "bottom", "top" or "icon" (icon tabs are top tabs). The third tab is locked.
local function AddStrip(Aurora, x, kind, look)
    local strip = _G.CreateFrame("Frame", nil, probe, "TabSystemTemplate")
    strip.minTabWidth, strip.maxTabWidth = 100, 150
    if kind ~= "bottom" then
        -- OnLoad has already made a pool from the default template
        strip.tabPool = _G.CreateFramePool("BUTTON", strip, "TabSystemTopButtonTemplate")
    end
    strip:SetTabSelectedCallback(function() end)

    local body = probe:CreateTexture(nil, "BORDER")
    body:SetColorTexture(Aurora.Color.frame:GetRGB())
    body:SetHeight(BODY)
    body:SetWidth(kind == "icon" and 150 or 320)
    if kind == "bottom" then
        body:SetPoint("TOPLEFT", x - 8, probe.y)
        strip:SetPoint("TOPLEFT", x, probe.y - BODY)
    else
        body:SetPoint("TOPLEFT", x - 8, probe.y - 32)
        strip:SetPoint("TOPLEFT", x, probe.y)
    end

    for i = 1, 3 do
        local tab
        if kind == "icon" then
            tab = strip:GetTabButton(strip:AddTab())
            MakeIconTab(tab, MOCK_ICONS[i])
            tab:SetTooltipText(MOCK_TEXT[i])
            if i == 3 and not look.fit then -- no real icon tab is ever locked
                -- not SetTabEnabled: on Forever it wraps the missing label in a colour
                tab.forceDisabled, tab.errorReason = true, LOCK_REASON
            end
        else
            tab = strip:GetTabButton(strip:AddTab(MOCK_TEXT[i]))
            if i == 3 then
                tab:SetTabEnabled(false, LOCK_REASON)
            end
        end
        StyleTab(Aurora, tab, look)
        if look.shape == "flat" then
            probe.flats[#probe.flats + 1] = tab
        end
    end
    strip:SetTabVisuallySelected(1)
    strip:MarkDirty()
end

-- For the record (S.4): what the engine draws for a disabled button that has a
-- normal texture and no disabled one.
local function AddDisabledSample()
    probe:AddText(10, probe.y - 6, "a plain button with a normal texture and no disabled one:")
    for i, text in _G.ipairs({ "enabled", "disabled" }) do
        local button = _G.CreateFrame("Button", nil, probe)
        button:SetSize(100, 22)
        button:SetPoint("TOPLEFT", 330 + (i - 1) * 110, probe.y)
        button:SetNormalTexture([[Interface\Buttons\WHITE8x8]])
        button:GetNormalTexture():SetVertexColor(0.1, 0.3, 0.6)
        button:SetNormalFontObject("GameFontHighlightSmall")
        button:SetText(text)
        button:SetEnabled(i == 1)
    end
    probe.y = probe.y - 32
end

local function AddHeaders(columns)
    for _, column in _G.ipairs(columns) do
        probe:AddText(column[1], -28, column[2], "GameFontNormalSmall")
    end
end

local PAIRS = {
    { text = "no mark" },
    { text = "all, highlight", form = "all", colour = "highlight" },
    { text = "middle, highlight", form = "middle", colour = "highlight" },
    { text = "all, light", form = "all", colour = "light" },
    { text = "middle, light", form = "middle", colour = "light" },
}

-- Subcommands -------------------------------------------------------------------

local sub = {}

function sub.strip(mode)
    if mode and mode ~= "mark" and mode ~= "icon" then
        Print("usage: /realdev tabprobe strip [mark | icon]")
        return
    end
    local Aurora = GetAurora()
    if not Aurora then return end
    missingAtlas = false

    if mode == "mark" then
        NewWindow("The open plate, TS-D7", 850)
        AddHeaders({ { 180, "bottom tabs" }, { 520, "top tabs" } })
        for _, shape in _G.ipairs(SHAPES) do
            for _, pair in _G.ipairs(PAIRS) do
                local look = { shape = shape, how = "tex", form = pair.form, colour = pair.colour }
                probe:AddText(10, probe.y - 18, ("%s: %s"):format(SHAPE_NAMES[shape], pair.text))
                AddStrip(Aurora, 180, "bottom", look)
                AddStrip(Aurora, 520, "top", look)
                probe.y = probe.y - ROW_HEIGHT
            end
        end
    elseif mode == "icon" then
        NewWindow("Icon tabs, TS-D1 b", 770)
        AddHeaders({ { 130, "(a) Blizzard's glow" }, { 340, "(b) in the highlight colour" }, { 550, "(c) outline" } })
        probe:AddText(10, probe.y - 18, SHAPE_NAMES.regions)
        AddStrip(Aurora, 130, "icon", { shape = "regions", how = "tex" })
        AddStrip(Aurora, 340, "icon", { shape = "regions", how = "tex", form = "all", colour = "highlight" })
        probe.y = probe.y - ROW_HEIGHT
        probe:AddText(10, probe.y - 18, "P panel, fit")
        for i, mark in _G.ipairs({ "glow", "tint", "outline" }) do
            AddStrip(Aurora, 130 + (i - 1) * 210, "icon", { shape = "panel", how = "tex", fit = mark })
        end
        probe.y = probe.y - ROW_HEIGHT
    else
        NewWindow("The three shapes, no open plate", 980)
        AddHeaders({ { 130, "bottom tabs" }, { 470, "top tabs" }, { 810, "icon tabs" } })
        for _, shape in _G.ipairs(SHAPES) do
            local look = { shape = shape, how = "tex" }
            probe:AddText(10, probe.y - 18, SHAPE_NAMES[shape])
            AddStrip(Aurora, 130, "bottom", look)
            AddStrip(Aurora, 470, "top", look)
            AddStrip(Aurora, 810, "icon", look)
            probe.y = probe.y - ROW_HEIGHT
        end
        AddDisabledSample()
    end
    FinishWindow()

    Print("mock-up shown: the first tab of each strip is open, the third locked; click the second to move the open plate")
    Print("  colours: button %s, highlight %s, light %s", RGB(Aurora.Color.button:GetRGB()),
        RGB(MarkColour(Aurora.Color, "highlight")), RGB(MarkColour(Aurora.Color, "light")))
    local flat = probe.flats[1]
    if flat then
        Print("  F's fill as the engine places it: normal %s, disabled %s (the open plate is on BACKGROUND/0). Mark covered: |cffffff00/realdev tabprobe under|r",
            LayerText(flat:GetNormalTexture()), LayerText(flat:GetDisabledTexture()))
    end
    if missingAtlas then
        Print("  the icon tabs' glow art is not on this client: judge the icon tabs on Forever")
    end
end

-- "mark middle light" -> { form = "middle", colour = "light", how = "tex" }; nil for a
-- word it does not know, so a typo never applies the default look.
local function ParseLook(...)
    local look = { how = "tex" }
    for _, word in _G.ipairs({ ... }) do
        if word == "alpha" then
            look.how = "alpha"
        elseif word == "all" or word == "middle" then
            look.form = word
        elseif word == "light" or word == "highlight" then
            look.colour = word
        elseif word == "mark" then
            look.form = look.form or "all"
        elseif word == "fit" then
            look.fit = look.fit or "outline"
        elseif word == "glow" or word == "tint" or word == "outline" then
            look.fit = word
        else
            return
        end
    end
    if look.form or look.colour then
        look.form, look.colour = look.form or "all", look.colour or "highlight"
    end
    return look
end

-- One experiment per /reload: a second one would be laid over the first.
local function Claim(key, text)
    if applied and applied.key ~= key then
        Print("the real tabs already wear \"%s\": /reload first, one shape at a time", applied.text)
        return false
    end
    applied = applied or { key = key }
    applied.text = text
    return true
end

local function StyleRealTabs(strips, style)
    for _, entry in _G.ipairs(strips) do
        local tabs, icons = Tabs(entry.strip), 0
        for _, tab in _G.ipairs(tabs) do
            Remember(tab)
            style(tab)
            if tab.squareMode then
                icons = icons + 1
            end
        end
        Print("  %s: %d tabs%s", entry.name, #tabs, icons > 0 and (", %d of them icon tabs"):format(icons) or "")
    end
end

function sub.apply(shape, ...)
    local look = ParseLook(...)
    if not SHAPE_NAMES[shape] or not look or (shape == "regions" and look.how == "alpha")
        or (look.fit and shape ~= "panel") then
        Print("usage: /realdev tabprobe apply <flat | panel | regions> [mark [all | middle] [light | highlight]] [alpha]")
        Print("       /realdev tabprobe apply panel fit [glow | tint | outline]")
        Print("  mark alone is \"mark all highlight\"; alpha is for flat and panel only")
        return
    end
    local Aurora = GetAurora()
    local strips = Aurora and Strips()
    if not strips then return end
    look.shape = shape

    local text = ("apply %s%s%s%s"):format(shape, look.fit and (" fit %s"):format(look.fit) or "", look.form and (" mark %s %s"):format(look.form, look.colour) or "",
        look.how == "alpha" and " alpha" or "")
    if not Claim(("%s/%s%s"):format(shape, look.how, look.fit and "/fit" or ""), text) then return end
    applied.shape = shape

    Print("%s:", text)
    StyleRealTabs(strips, function(tab)
        StyleTab(Aurora, tab, look)
        if applied.under then
            LowerFill(tab)
        end
    end)
    Print("  icon tabs: %s. Another mark on this shape needs no /reload, another shape (or fit) does",
        look.fit and ("fitted, open mark " .. look.fit) or look.form and "Blizzard's glow in the highlight colour" or "Blizzard's glow kept")
end

function sub.empty(how)
    if how ~= "tex" and how ~= "alpha" then
        Print("usage: /realdev tabprobe empty <tex | alpha>")
        return
    end
    local Aurora = GetAurora()
    local strips = Aurora and Strips()
    if not strips or not Claim("empty/" .. how, "empty " .. how) then return end

    Print("empty %s: closed and hover plates %s, the open plate %s", how, how == "tex" and "SetTexture(\"\")" or "alpha 0",
        how == "tex" and "flat, highlight colour" or "Blizzard's art tinted to the highlight colour")
    local look = { how = how, form = "all", colour = "highlight" }
    StyleRealTabs(strips, function(tab)
        StyleBlizzardPlates(Aurora.Color, tab, look)
    end)
    Print("  now |cffffff00/realdev tabprobe read|r: a width that moved says CHANGED")
end

function sub.under()
    local done = false
    if probe and probe:IsShown() and #probe.flats > 0 then
        for _, tab in _G.ipairs(probe.flats) do
            LowerFill(tab)
        end
        Print("under: F's fill on the mock-up is now below the open plate")
        done = true
    end
    if applied and applied.shape == "flat" then
        applied.under = true
        for _, entry in _G.ipairs(Strips()) do
            for _, tab in _G.ipairs(Tabs(entry.strip)) do
                if stock[tab] then -- a tab apply has not seen has no fill
                    LowerFill(tab)
                end
            end
        end
        Print("under: the fill on the real tabs is now on BACKGROUND/-1")
        done = true
    end
    if not done then
        Print("under is for the flat shape: run strip, strip mark or apply flat first")
    end
end

-- read ------------------------------------------------------------------------

-- How far a region reaches past the tab: + is outside, - is inside.
local function Overhang(tab, region)
    local tabLeft, tabRight, tabTop, tabBottom = tab:GetLeft(), tab:GetRight(), tab:GetTop(), tab:GetBottom()
    local left, right, top, bottom = region:GetLeft(), region:GetRight(), region:GetTop(), region:GetBottom()
    if IsSecret(tabLeft) or IsSecret(left) then return "<secret>" end
    if not (tabLeft and left) then return "not placed" end
    return ("L%+.1f R%+.1f T%+.1f B%+.1f"):format(tabLeft - left, right - tabRight, top - tabTop, tabBottom - bottom)
end

local function RegionLine(tab, name, region)
    if not region then
        return ("      %-27s none"):format(name)
    end
    local art = region:GetAtlas() or region:GetTexture()
    return ("      %-27s %s %sx%s  past the tab %s  %s  alpha %s  colour %s  grey %s  art %s"):format(name,
        region:IsShown() and "shown " or "hidden", Num(region:GetWidth()), Num(region:GetHeight()), Overhang(tab, region),
        LayerText(region), Text(region:GetAlpha()), RGB(region:GetVertexColor()), Text(region:IsDesaturated()),
        Text(art))
end

-- The tab's own number and name: the pool may hand the same buttons out in another
-- order after a rebuild, so the place in the list says nothing.
local function ReadTab(lines, tab)
    local function Add(fmt, ...)
        lines[#lines + 1] = fmt:format(...)
    end
    local before = Remember(tab)
    local font = tab:GetNormalFontObject()
    local _, labelY = tab.Text:GetCenter()
    local _, tabY = tab:GetCenter()
    local offset = "?"
    if labelY and tabY and not IsSecret(labelY) and not IsSecret(tabY) then
        offset = ("%+.1f"):format(labelY - tabY)
    end

    Add("  tab %s \"%s\"%s  %s  shown %s  enabled %s  %s", Text(tab.tabID),
        Text(tab.squareMode and tab.tooltipText or tab.Text:GetText()),
        tab.squareMode and " (icon tab)" or "", tab.isSelected and "OPEN" or (tab.forceDisabled and "LOCKED" or "closed"),
        Text(tab:IsShown()), Text(tab:IsEnabled()), tab.isTabOnTop and "top tab" or "bottom tab")
    Add("      size %s x %s, Left width %s, Right width %s", Width(tab:GetWidth(), before.tab), Num(tab:GetHeight()),
        Width(tab.Left:GetWidth(), before.Left), Width(tab.Right:GetWidth(), before.Right))
    Add("      label font %s, colour %s, centre %s from the tab's; child frames %d; protected %s",
        font and Text(font:GetName()) or "none", RGB(tab.Text:GetTextColor()), offset, tab:GetNumChildren(), Protection(tab))
    for _, keys in _G.ipairs({ CLOSED_KEYS, OPEN_KEYS, HOVER_KEYS, SQUARE_KEYS }) do
        for _, key in _G.ipairs(keys) do
            lines[#lines + 1] = RegionLine(tab, key, tab[key])
        end
    end
    for _, name in _G.ipairs(STATE_TEXTURES) do
        lines[#lines + 1] = RegionLine(tab, "button's " .. name:lower(), tab["Get" .. name .. "Texture"](tab))
    end
    if tab.squareMode then
        lines[#lines + 1] = RegionLine(tab, "Icon", tab.Icon)
        local left, top, _, _, _, _, right, bottom = tab.Icon:GetTexCoord()
        Add("      %-27s %s to %s, %s to %s; masks %d", "Icon crop", Text(left), Text(right), Text(top), Text(bottom),
            tab.Icon:GetNumMaskTextures())
    end
end

local function Read()
    local strips = Strips()
    if not strips then return end
    local window = _G.PlayerSpellsFrame
    local version, build, _, interface = _G.GetBuildInfo()
    local flyout = _G.SpellFlyout
    local lines = {
        ("tabprobe read | %s | client %s.%s (%s) | real tabs: %s%s"):format(_G.date("%Y-%m-%d %H:%M"), version, build,
            interface, applied and applied.text or "stock", applied and applied.under and ", fill under" or ""),
        ("PlayerSpellsFrame: shown %s, protected %s | spell flyout shown %s | in combat %s"):format(Text(window:IsShown()),
            Protection(window), flyout and Text(flyout:IsShown()) or "n/a", Text(_G.InCombatLockdown())),
        "past the tab: + reaches outside the tab's edge, - stays inside it",
    }
    for _, entry in _G.ipairs(strips) do
        local tabs, used = Tabs(entry.strip), 0
        for _, tab in _G.ipairs(tabs) do
            if tab:IsShown() then
                used = used + 1
            end
        end
        lines[#lines + 1] = " "
        lines[#lines + 1] = ("%s: %d tabs, %d of them shown, %d child frames, strip shown %s, protected %s"):format(
            entry.name:upper(), #tabs, used, entry.strip:GetNumChildren(), Text(entry.strip:IsShown()),
            Protection(entry.strip))
        for _, tab in _G.ipairs(tabs) do
            ReadTab(lines, tab)
        end
    end
    ShowLines(lines)
end

function sub.read(seconds)
    local delay = _G.tonumber(seconds)
    if delay and delay > 0 then
        Print("reading in %d s", delay)
        _G.C_Timer.After(delay, Read)
    else
        Read()
    end
end

function sub.watch()
    if watcher then
        watcher:Cancel()
        watcher = nil
        Print("watch off")
        return
    end
    local strips = Strips()
    if not strips then return end
    local strip
    for _, entry in _G.ipairs(strips) do
        if entry.name == "spell book categories" then
            strip = entry.strip
        end
    end
    if not strip then
        Print("the window has no category strip")
        return
    end
    local count = strip:GetNumChildren()
    Print("watch on: the category strip has %d child frames. Run it again to stop", count)
    watcher = _G.C_Timer.NewTicker(0.5, function()
        local now = strip:GetNumChildren()
        if now ~= count then
            Print("watch: the category strip went from %d to %d child frames%s", count, now,
                applied and ". A new tab is stock until apply is run again" or "")
            count = now
        end
    end)
end

function sub.plant()
    local strips = Strips()
    local tab = strips and strips[1] and Tabs(strips[1].strip)[1]
    if not tab then return end
    tab[PLANT_KEY] = true
    Print("plant: wrote the key %s on the first of the %s (\"%s\"). That tab is tainted now", PLANT_KEY, strips[1].name,
        Text(tab.Text:GetText()))
    Print("  run |cffffff00/realdev buttonscan PlayerSpellsFrame|r (it has to list the key), then |cffffff00/reload|r")
end

function sub.clear()
    if probe then
        probe:Hide()
        probe = nil
    end
    Print("mock-up removed. The real tabs %s", applied and "keep what was applied until a /reload" or "were not touched")
end

local ORDER = { "read", "strip", "apply", "under", "empty", "watch", "plant", "clear" }

-- not "arg": Lua 5.1 shadows a parameter of that name in a vararg function
function ns.commands:tabprobe(name, ...)
    local handler = name and sub[name]
    if not handler then
        Print("usage: /realdev tabprobe <%s>", _G.table.concat(ORDER, " | "))
        Print("  read [seconds], strip [mark | icon], apply <flat | panel | regions> [mark [all | middle] [light | highlight]] [alpha], empty <tex | alpha>")
        return
    end
    local words = {}
    for _, word in _G.ipairs({ ... }) do
        if word ~= "" then -- a double or trailing space
            words[#words + 1] = word
        end
    end
    handler(_G.unpack(words))
end
