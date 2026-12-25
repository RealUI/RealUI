local _, private = ...
local AB = private.AB
local L = private.L

local LAB = _G.LibStub("LibActionButton-1.0")

--[[ Bar object: a SecureHandlerStateTemplate frame owning 12 LAB action
     buttons. Layout math (rows/padding/grow, negative padding legal) and the
     hookable Layout() live here; per-button behavior is all LAB's. ]]--

-- The skin draws a 1px black border OUTSIDE each button frame (Skin.lua
-- CreateBorder), so a button's on-screen cell is buttonSize + 2. All layout
-- math counts it: db.padding is the ACTUAL visible gap between neighbouring
-- buttons' border art (B28 box model), not the frame-to-frame distance.
private.BUTTON_BORDER = 1

-- Task 7.1 (final piece): RealUI fonts on the LAB-managed button text.
-- LAB only takes a font through the config's text section
-- (UpdateTextElement: `config.font.font or defaultFont`), so it belongs here
-- rather than in Skin.lua — the skin can't reach these without fighting
-- LAB's every-update reset.
--
-- The faces are the ones picked on RealUI's Appearance page (RealUI.GetSkinFont);
-- without RealUI or RealUI_Skins it is the stock font. `chat` is the condensed
-- number face (Aurora maps every NumberFont to it); `normal` is the text face
-- used for macro names.
local function GetSkinFont(fontType, fallback)
    local RealUI = _G.RealUI
    return RealUI and RealUI.GetSkinFont and RealUI.GetSkinFont(fontType) or fallback
end
-- Skin.lua needs the same faces for the adopted stance/pet buttons, which get
-- their text from Blizzard rather than from a LAB config.
private.GetSkinFont = GetSkinFont

-- `geometry` is private.GetGeometry's first result (B239): the flyout
-- direction is geometry, the rest of the button config is the bar record's.
local function BuildButtonConfig(barDB, keyBoundTarget, geometry)
    local numberFont = GetSkinFont("chat", [[Fonts\ARIALN.TTF]])
    local nameFont = GetSkinFont("normal", [[Fonts\FRIZQT__.TTF]])
    return {
        outOfRangeColoring = "button",
        tooltip = "enabled",
        showGrid = barDB.showgrid,
        flyoutDirection = geometry.flyoutDirection or "UP",
        hideElements = {
            macro = barDB.hidemacrotext,
            hotkey = false,
            -- B64 (real cause): LAB draws a green border on any button holding
            -- an EQUIPPED item — `Border:SetVertexColor(0, 1.0, 0, 0.35)` at
            -- LibActionButton-1.0.lua:1817. That is the green box: it only
            -- appears on equipped gear, which is why it came and went between
            -- sessions and sat alone at the end of a bar. Skin.lua already
            -- alpha-0'd Border, but only once at skin time; LAB re-Shows it on
            -- every Update. Setting this takes LAB's `else` branch instead,
            -- which calls Border:Hide() — durable, and matches the intent the
            -- one-shot SetAlpha(0) already expressed.
            equipped = true,
            -- B64: left unset, LAB paints every *empty* slot with Blizzard's
            -- "UI-HUD-ActionBar-IconFrame-AddRow" atlas — the green box
            -- reported at the end of a bar (/fstack named it exactly:
            -- RealUI_AB_Bar6B11NormalTexture, that atlas). Setting this makes
            -- LAB clear the texture instead, on every Update rather than once.
            borderIfEmpty = true,
        },
        keyBoundTarget = keyBoundTarget,
        colors = {
            range = { 0.8, 0.1, 0.1 },
            mana = { 0.5, 0.5, 1 },
        },
        text = {
            hotkey = {
                font = { font = numberFont, size = 11, flags = "OUTLINE" },
                position = {
                    anchor = "TOPRIGHT", relAnchor = "TOPRIGHT",
                    offsetX = -1, offsetY = -1,
                },
            },
            count = {
                font = { font = numberFont, size = 12, flags = "OUTLINE" },
                position = {
                    anchor = "BOTTOMRIGHT", relAnchor = "BOTTOMRIGHT",
                    offsetX = -1, offsetY = 1,
                },
            },
            -- Macro names sit on the button face, so they get the text face at
            -- a small size; LAB's default position (BOTTOM, +2) is kept.
            macro = {
                font = { font = nameFont, size = 10, flags = "OUTLINE" },
                position = {
                    anchor = "BOTTOM", relAnchor = "BOTTOM",
                    offsetX = 0, offsetY = 1,
                },
            },
        },
    }
end

--[[ B151: page numbering. Which action page each bar shows is a per-profile
     choice (`AB.db.profile.pageLayout`):

       bartender — bar N shows page N. Bartender4's numbering, which RealUI
                   inherited with the layout; every 4.x profile and every BT4
                   import has its spells in these slots, so it stays default.
       blizzard  — bars 1-6 show the pages of Blizzard's Action Bars 1-6
                   (Blizzard_ActionBar/Shared/MultiActionBars.xml `actionpage`:
                   MultiBarBottomLeft 6, BottomRight 5, Right 3, Left 4,
                   MultiBar5 13).

     Bar 1 is page 1 plus the bonusbar pages under either layout; its paging
     driver (ActionBars.lua) does not change. Switching moves no spells — it
     changes which slots each bar shows.

     B369: bars 7 and 8 show pages 14 and 15 under both numberings: Blizzard's
     Action Bars 7 and 8 (MultiBar6/7), with their binding commands. The only
     pages free in both: page 13 is bar 6's under Blizzard numbering, page 2
     is where Shift+scroll pages bar 1 ([bar:2] in ActionBars.lua), and pages
     7 to 10 are the stance and stealth pages bar 1 swaps to. ]]--
local PAGE_LAYOUTS = {
    bartender = { 1, 2, 3, 4, 5, 6, 14, 15 },
    blizzard  = { 1, 6, 5, 3, 4, 13, 14, 15 },
}
local DEFAULT_PAGE_LAYOUT = "bartender"

-- Blizzard binding command per action PAGE, not per bar: a bar mirrors the
-- command of whichever Blizzard bar shows the same page. In Bartender mode
-- this gives exactly the old per-bar table (1, 3-6 mirrored, bar 2 = page 2
-- capture-only), because bar and page coincide on bars 1 and 3-6.
local PAGE_BINDINGS = {
    [1]  = "ACTIONBUTTON%d",
    [6]  = "MULTIACTIONBAR1BUTTON%d",  -- MultiBarBottomLeft  (Blizzard bar 2)
    [5]  = "MULTIACTIONBAR2BUTTON%d",  -- MultiBarBottomRight (Blizzard bar 3)
    [3]  = "MULTIACTIONBAR3BUTTON%d",  -- MultiBarRight       (Blizzard bar 4)
    [4]  = "MULTIACTIONBAR4BUTTON%d",  -- MultiBarLeft        (Blizzard bar 5)
    [13] = "MULTIACTIONBAR5BUTTON%d",  -- MultiBar5           (Blizzard bar 6)
    [14] = "MULTIACTIONBAR6BUTTON%d",  -- MultiBar6           (Blizzard bar 7)
    [15] = "MULTIACTIONBAR7BUTTON%d",  -- MultiBar7           (Blizzard bar 8)
}

--- The active page layout name; anything unknown reads as the default.
function private.GetPageLayout()
    local layout = AB.db and AB.db.profile.pageLayout
    if PAGE_LAYOUTS[layout] then return layout end
    return DEFAULT_PAGE_LAYOUT
end

--- Action page shown by bar `id` (layout optional: defaults to the profile's).
function private.GetBarPage(id, layout)
    local pages = PAGE_LAYOUTS[layout or private.GetPageLayout()] or PAGE_LAYOUTS[DEFAULT_PAGE_LAYOUT]
    return pages[id] or id
end

--- Blizzard binding command format mirrored by bar `id`, or nil (capture-only).
function private.GetBindingFormat(id, layout)
    return PAGE_BINDINGS[private.GetBarPage(id, layout)]
end

local function GetKeyBoundTarget(id, i)
    local commandFormat = private.GetBindingFormat(id)
    return commandFormat and commandFormat:format(i) or nil
end

--- Switch the profile's page layout and re-apply slots + bindings. SetState
--- writes secure attributes, so the re-apply goes through QueueSecure: live
--- out of combat, deferred to PLAYER_REGEN_ENABLED in it. `noApply` = DB write
--- only (called before the bars exist).
function private.SetPageLayout(layout, noApply)
    if not PAGE_LAYOUTS[layout] then return false end
    AB.db.profile.pageLayout = layout
    if noApply then return true end
    if _G.InCombatLockdown() then
        _G.print("|cff30d0ffRealUI ActionBars|r: " .. L["Combat_Paging"])
    end
    private.QueueSecure(function()
        private.ApplyAllBars()
        private.ApplyBindings()
    end)
    return true
end

-- Public: accessors for RealUI_Dev's page-layout test, and the setter the
-- install wizard's Action Bar Layout step uses (RealUI/Core/ActionBarStage.lua).
function AB:GetPageLayout() return private.GetPageLayout() end
function AB:SetPageLayout(layout) return private.SetPageLayout(layout) end
function AB:GetBarPage(id, layout) return private.GetBarPage(id, layout) end
function AB:GetBindingFormat(id, layout) return private.GetBindingFormat(id, layout) end

local barMixin = {}

function barMixin:GetDB()
    return AB.dbActionBars.profile.actionbars[self.id]
end

-- Grid layout from the bar's config. Insecure sizing/anchoring on our own
-- frame + LAB buttons: legal out of combat; callers queue via QueueSecure.
function barMixin:Layout()
    local db = self:GetDB()
    -- B239: rows and grow directions come from the record the bar is drawn
    -- from (engine or Free); size, padding and button count stay the bar's.
    local geometry = private.GetGeometry(self.id)
    local shown = db.buttons or 12
    local rows = _G.math.max(1, _G.math.min(geometry.rows or 1, shown))
    local perRow = _G.math.ceil(shown / rows)
    local size, pad = db.buttonSize or 26, db.padding or 2
    -- Border-aware spacing (B28): neighbouring buttons put both of their
    -- 1px outside borders between the frames before any padding, so the
    -- frame-to-frame gap is padding + 2*border. padding 0 = borders
    -- touching; padding 2 = a true 2px visible gap.
    local gap = pad + private.BUTTON_BORDER * 2

    local dirH = (geometry.growHorizontal == "LEFT") and -1 or 1
    local dirV = (geometry.growVertical == "UP") and 1 or -1
    local corner = ((dirV == -1) and "TOP" or "BOTTOM") .. ((dirH == 1) and "LEFT" or "RIGHT")

    self:SetSize(perRow * (size + gap) - gap, rows * (size + gap) - gap)

    for i = 1, 12 do
        local button = self.buttons[i]
        button:ClearAllPoints()
        if i > shown then
            button:Hide()
        else
            local col = (i - 1) % perRow
            local row = _G.math.floor((i - 1) / perRow)
            button:SetSize(size, size)
            button:SetPoint(corner, self, corner,
                col * (size + gap) * dirH,
                row * (size + gap) * dirV)
            button:Show()
            -- B408: a Masque-owned button keeps the art size it was skinned at.
            private.ReSkinBarButton(self, button, size)
        end
    end
end

-- B151: point bars 2-8 at their layout page. Idempotent — SetState runs only
-- when the slot actually differs, so the frequent ApplyConfig callers (HuD
-- recompute, option sliders) cost nothing, and Bartender mode never touches
-- a button after CreateBar. Secure attributes: out of combat only (callers
-- of ApplyConfig already queue). Bar 1 is paged and the same in both layouts.
-- B316: a gear set flyout button holds no action; Flyouts.lua fills it.
function barMixin:ApplySlots()
    if self.id == 1 then return end
    local base = (private.GetBarPage(self.id) - 1) * 12
    for i = 1, 12 do
        local button = self.buttons[i]
        local kind, action = button:GetAction(0)
        if (kind ~= "action" or action ~= base + i)
            and not (private.IsFlyoutButton and private.IsFlyoutButton(button)) then
            button:SetState(0, "action", base + i)
        end
    end
end

function barMixin:ApplyConfig()
    local db = self:GetDB()
    -- B239: position, grow corner and flyout come from the record the bar
    -- is drawn from; `userOwned` is true only for bars 1-5 drawn from Free.
    local geometry, userOwned = private.GetGeometry(self.id)

    -- Slots before the config pass: UpdateConfig refreshes the button from
    -- whatever action it holds.
    self:ApplySlots()
    -- B316: an error here must not keep the bar from its config.
    if private.ApplyFlyouts then
        _G.xpcall(function() private.ApplyFlyouts(self) end, _G.geterrorhandler())
    end

    self._ruiConfig = db
    self._ruiAlpha = db.alpha or 1
    self:SetAlpha(db.alpha or 1)

    -- Scale BEFORE anchoring: SetPoint offsets live in the frame's scaled
    -- space, so setting scale afterwards would shift the bar.
    self:SetScale(db.scale or 1)
    -- BT4-semantics anchoring (what the RealUI geometry was written for): the
    -- bar's GROW-ORIGIN CORNER anchors to the named UIParent point at (x, y) —
    -- not the frame's own matching point.
    local cornerV = (geometry.growVertical == "UP") and "BOTTOM" or "TOP"
    local cornerH = (geometry.growHorizontal == "LEFT") and "RIGHT" or "LEFT"
    self:ClearAllPoints()
    self:SetPoint(cornerV .. cornerH, _G.UIParent, geometry.position.point,
        geometry.position.x, geometry.position.y)
    -- A user-owned (Free) point may come from another screen size or scale,
    -- so keep it on screen. Engine-placed bars stay unclamped: the side bars
    -- rely on a one-pixel border overhang at the screen edge (B05).
    self:SetClampedToScreen(userOwned)

    local locked = private.IsActionBarLocked()
    for i = 1, 12 do
        local button = self.buttons[i]
        -- Recomputed rather than carried over: the page layout decides it.
        button.config = BuildButtonConfig(db, GetKeyBoundTarget(self.id, i), geometry)
        button:UpdateConfig(button.config)
        button:SetAttribute("buttonlock", locked)
    end

    self:Layout()
    private.ApplyVisibility(self, db.enabled and db.visibility or nil)
    if not db.enabled then
        _G.UnregisterStateDriver(self, "vis")
        self:Hide()
    end
    -- B239 phase 5: a bar switched on or off gains or loses its mover. The
    -- movers are insecure frames anchored to the bars; nothing here touches
    -- a bar.
    if private.RefreshMovers then private.RefreshMovers() end
    -- B369: bars 7 and 8 take their mirrored keys only while on (Bindings.lua),
    -- so a switch on or off re-applies the bindings. Same secure context as
    -- the rest of ApplyConfig (callers queue).
    if self.id > 6 and private.ApplyBindings then
        local enabled = db.enabled and true or false
        if self._ruiBindingsEnabled ~= enabled then
            self._ruiBindingsEnabled = enabled
            private.ApplyBindings()
        end
    end
    -- B394: bar 6 landed (a layout pass, a step past a stance column, a drop,
    -- switched on or off). RealUI core checks, debounced and out of combat,
    -- whether it now covers Blizzard's damage meter, and offers to move the
    -- meter; nothing is written unless the player accepts.
    if self.id == 6 then
        local EMM = _G.RealUI and _G.RealUI.EditModeManager
        if EMM and EMM.QueueDamageMeterCheck then EMM:QueueDamageMeterCheck() end
    end
end

-- LAB abbreviates hotkey text only through LibKeyBound, which failed our
-- license gate and is not shipped — without it LAB renders the RAW binding
-- string ("SHIFT-2"), which clips on 27px buttons (part of B05: side bars
-- showed "SHIF…" while bar 1's plain "1".."=" keys looked fine). Replace
-- per-button: same Blizzard-abbreviated text (GetBindingText's abbreviated
-- form, exactly what Blizzard's own UpdateHotkeys uses) on EVERY bar, and
-- fold in our own /rab bind captures so they ride the same pipeline.
-- B370: numpad keys as N1, N+ and so on. Blizzard's abbreviated text for
-- them is longer and clips on the small buttons. The numpad part of the
-- binding text is swapped for the short form, so the modifiers keep
-- Blizzard's own (localized) short forms.
local NUMPAD_SHORT = {
    NUMPADPLUS = "N+", NUMPADMINUS = "N-", NUMPADMULTIPLY = "N*",
    NUMPADDIVIDE = "N/", NUMPADDECIMAL = "N.", NUMPADEQUALS = "N=",
}
for digit = 0, 9 do NUMPAD_SHORT["NUMPAD" .. digit] = "N" .. digit end

local function ShortenNumpad(key, text)
    local base = key:match("(NUMPAD%u*%d*)$")
    local short = base and NUMPAD_SHORT[base]
    if not short then return text end
    local long = _G.GetBindingText(base, 1)
    if not long or long == "" then return text end
    local start, finish = text:find(long, 1, true)
    if not start then return text end
    return text:sub(1, start - 1) .. short .. text:sub(finish + 1)
end
private.ShortenNumpad = ShortenNumpad

local function GetHotkeyText(self)
    local key
    local target = self.config and self.config.keyBoundTarget
    if target then
        key = _G.GetBindingKey(target)
    end
    if not key then
        key = _G.GetBindingKey(("CLICK %s:LeftButton"):format(self:GetName()))
    end
    if not key then
        local bindings = AB.db and AB.db.profile and AB.db.profile.bindings
        key = bindings and bindings[self:GetName()]
    end
    if key and key ~= "" then
        local text = _G.GetBindingText(key, 1)
        if text and text ~= "" then
            return ShortenNumpad(key, text)
        end
    end
end

function private.CreateBar(id)
    local bar = _G.CreateFrame("Frame", "RealUI_AB_Bar" .. id, _G.UIParent,
        "SecureHandlerStateTemplate")
    _G.Mixin(bar, barMixin)
    bar.id = id
    bar.buttons = {}

    private.SetupVisibility(bar)

    -- Bars showing a Blizzard bar's action page mirror that bar's binding
    -- commands — pressed via override bindings (Bindings.lua) and displayed
    -- via LAB's keyBoundTarget. A bar on page 2 (bar 2 in Bartender mode) has
    -- no Blizzard binding set; it uses custom captures only. PAGE_BINDINGS.
    local db = AB.dbActionBars.profile.actionbars[id]
    local geometry = private.GetGeometry(id)
    local base = (private.GetBarPage(id) - 1) * 12
    for i = 1, 12 do
        local button = LAB:CreateButton(i, bar:GetName() .. "B" .. i, bar,
            BuildButtonConfig(db, GetKeyBoundTarget(id, i), geometry))
        -- Instance override beats LAB's Generic:GetHotkey (metatable) — this
        -- is the only hook point LAB offers for hotkey text; UpdateHotkeys
        -- always routes through self:GetHotkey().
        button.GetHotkey = GetHotkeyText

        if id == 1 then
            -- Paged: state N = action page N (the state driver in ActionBars.lua
            -- flips the header state; LAB routes it to the buttons).
            for page = 1, 18 do
                button:SetState(page, "action", (page - 1) * 12 + i)
            end
            button:SetState(0, "action", i)
        else
            -- B151: the layout's page, not `id` (barMixin:ApplySlots re-runs
            -- this on a layout switch).
            button:SetState(0, "action", base + i)
        end

        bar.buttons[i] = button
    end

    return bar
end
