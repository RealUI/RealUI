local _, private = ...

-- Lua Globals --
-- luacheck: globals next ipairs type _G

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L
local debug = RealUI.GetDebug("ActionBarStage") -- luacheck: ignore

--[[ B04: "choose your action bar layout" wizard stage.

     The install wizard never offered a bar-layout choice, so every fresh
     install landed on the shipped default and testers had to find
     HuD config → Other → Action Bars afterwards.

     Two INDEPENDENT axes drive the layout (`RealUI:GetModule("ActionBars")`
     db, read by RealUI_ActionBars/Integration.lua):
       centerPositions 1..4 = "%d Center - %d Bottom"  (0/3, 1/2, 2/1, 3/0)
       sidePositions   1..3 = "%d Left - %d Right"     (0/2, 1/1, 2/0)
     Naming combinations of those as "presets" would invent meaning that
     isn't in the data, so this stage offers one row of choices per axis and
     a live schematic showing the result — the DisplayStage card idioms
     (selection highlight, recommended badge) without pretending the two
     axes are one.

     B151: a third, separate choice, which action PAGES the bars show
     (RealUI_ActionBars `pageLayout`: Bartender4's numbering or Blizzard's).
     It is not geometry, so it sits under the preview instead of driving it,
     and it only appears when RealUI_ActionBars is the active bar addon.

     B240: the order of the three main bars (`reverseCenterOrder`): 1-2-3 from
     the top, or 3-2-1 with bar 1 lowest. It does change the geometry, so the
     preview numbers its main bars. ]]--

local ActionBarStage = {}
RealUI.ActionBarStage = ActionBarStage

---------------------------------------------------------------------------
-- State
---------------------------------------------------------------------------
ActionBarStage.centerPositions = 2  -- shipped default: 1 center, 2 bottom
ActionBarStage.sidePositions = 1    -- shipped default: 0 left, 2 right
ActionBarStage.pageLayout = "bartender"
ActionBarStage.reverseOrder = false

-- X9: the three arrangement values as Show read them, so Apply can tell what
-- the player changed.
local seeded = {}

local container          -- the frame holding everything (built lazily)
local schematic          -- the preview box
local centerButtons = {}
local sideButtons = {}
local pageButtons = {}
local orderButtons = {}
local pageRow            -- label + buttons, hidden without RealUI_ActionBars

---------------------------------------------------------------------------
-- Constants
---------------------------------------------------------------------------
local SELECTED_COLOR = {r = 0.3, g = 0.6, b = 1.0}
local NORMAL_BG = {r = 0.15, g = 0.15, b = 0.15, a = 0.8}
local HOVER_BG  = {r = 0.2, g = 0.2, b = 0.2, a = 0.9}

-- The wizard's content frame is only 510x240 (InstallUI: 550x500 window,
-- content inset TOPLEFT 20,-200 / BOTTOMRIGHT -20,60), so everything here is
-- budgeted against that: a 262px left column of single-line options (~220px
-- tall) and a 230px column beside it: the schematic (120px, from -30), the
-- bar-order buttons under it (-156 to -182), then the page-numbering row
-- (label + one row of buttons, down to ~-232).
local LEFT_WIDTH = 262
local OPTION_HEIGHT = 26
local OPTION_GAP = 4
local SIDE_OPTION_WIDTH = 82
local SIDE_OPTION_GAP = 8

local SCHEMATIC_WIDTH = 230
local SCHEMATIC_HEIGHT = 120
local PAGE_OPTION_WIDTH = 111   -- two buttons + SIDE_OPTION_GAP = SCHEMATIC_WIDTH

-- (centerPositions) -> centre bars above the HuD, bars along the bottom
local CENTER_OPTIONS = {
    {value = 1, top = 0, bottom = 3},
    {value = 2, top = 1, bottom = 2},
    {value = 3, top = 2, bottom = 1},
    {value = 4, top = 3, bottom = 0},
}
-- (sidePositions) -> vertical bars on each edge
local SIDE_OPTIONS = {
    {value = 1, left = 0, right = 2},
    {value = 2, left = 1, right = 1},
    {value = 3, left = 2, right = 0},
}

local DEFAULT_CENTER = 2
local DEFAULT_SIDE = 1

-- (pageLayout) -> RealUI_ActionBars page numbering (B151)
local PAGE_OPTIONS = {
    {value = "bartender", label = "Bartender4",
     tip = "RealUI's numbering since the move from Bartender4: bar 2 shows action page 2. Keeps the spells of any existing RealUI or Bartender4 setup where they are."},
    {value = "blizzard", label = "Blizzard",
     tip = "Each bar shows the same spells as the matching Blizzard action bar, and takes over its keybinds. Pick this if you are coming from the default UI."},
}
local DEFAULT_PAGE = "bartender"

-- (reverseCenterOrder) -> main bar order, top to bottom (B240)
local ORDER_OPTIONS = {
    {value = false, label = "Bars 1-2-3",
     tip = "Bar 1 on top, then bars 2 and 3 below it."},
    {value = true, label = "Bars 3-2-1",
     tip = "Bar 3 on top and bar 1 lowest, the way Blizzard's bars stack."},
}
local DEFAULT_ORDER = false

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

--- RealUI_ActionBars, when it is the active bar addon (it stands down for
--- Bartender4). nil otherwise; the page row is hidden then.
local function GetRAB()
    local AceAddon = _G.LibStub and _G.LibStub("AceAddon-3.0", true)
    local rab = AceAddon and AceAddon:GetAddon("RealUIActionBars", true)
    if rab and rab.db and rab.GetPageLayout and rab.SetPageLayout then
        return rab
    end
end

local function GetOption(list, value)
    for _, option in ipairs(list) do
        if option.value == value then return option end
    end
    return list[1]
end

--- Notify the wizard that stage state changed (mirrors DisplayStage).
local function NotifyWizardStateChanged()
    if RealUI.InstallUI and RealUI.InstallWizard then
        RealUI.InstallUI:UpdateStage(RealUI.InstallWizard:GetCurrentStage())
    end
end

---------------------------------------------------------------------------
-- Schematic preview
---------------------------------------------------------------------------

local function BuildSchematic(parent)
    schematic = _G.CreateFrame("Frame", nil, parent)
    schematic:SetSize(SCHEMATIC_WIDTH, SCHEMATIC_HEIGHT)
    schematic:EnableMouse(false)

    local bg = schematic:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.08, 0.08, 0.08, 0.9)

    local border = schematic:CreateTexture(nil, "BORDER")
    border:SetPoint("TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", 1, -1)
    border:SetColorTexture(0.3, 0.3, 0.3, 1)
    border:SetDrawLayer("BORDER", -1)

    local label = schematic:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOP", 0, -4)
    label:SetText("|cffaaaaaaPreview|r")

    -- A dot marking where the character/HuD sits, for orientation
    local hud = schematic:CreateTexture(nil, "ARTWORK")
    hud:SetSize(30, 30)
    hud:SetPoint("CENTER", 0, 10)
    hud:SetColorTexture(0.2, 0.25, 0.32, 0.9)

    -- Pool of bar rectangles, positioned by RefreshSchematic
    schematic.bars = {}
    for i = 1, 10 do
        local bar = schematic:CreateTexture(nil, "OVERLAY")
        bar:SetColorTexture(SELECTED_COLOR.r, SELECTED_COLOR.g, SELECTED_COLOR.b, 0.85)
        bar:Hide()
        schematic.bars[i] = bar
    end

    -- Main bar numbers, so the bar order shows (B240)
    schematic.numbers = {}
    for i = 1, 3 do
        local number = schematic:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        local font = number:GetFont()
        number:SetFont(font, 8, "")
        number:Hide()
        schematic.numbers[i] = number
    end
end

--- Draw the currently selected arrangement into the schematic.
local function RefreshSchematic()
    if not schematic then return end

    local center = GetOption(CENTER_OPTIONS, ActionBarStage.centerPositions)
    local side = GetOption(SIDE_OPTIONS, ActionBarStage.sidePositions)

    for _, bar in ipairs(schematic.bars) do
        bar:Hide()
    end
    for _, number in ipairs(schematic.numbers) do
        number:Hide()
    end

    -- Screen slot (1-3 from the top) -> bar number, as Integration.lua maps it
    local function NumberBar(bar, slot)
        local id = ActionBarStage.reverseOrder and (4 - slot) or slot
        local number = schematic.numbers[id]
        number:ClearAllPoints()
        number:SetPoint("RIGHT", bar, "LEFT", -3, 0)
        number:SetText(id)
        number:Show()
    end

    local index = 0
    local function NextBar()
        index = index + 1
        local bar = schematic.bars[index]
        if bar then
            bar:ClearAllPoints()
            bar:Show()
        end
        return bar
    end

    local barW, barH = 78, 6
    local gap = 4

    -- Centre bars: stacked downward from just under the HuD dot (slot i)
    for i = 1, center.top do
        local bar = NextBar()
        if bar then
            bar:SetSize(barW, barH)
            bar:SetPoint("CENTER", schematic, "CENTER", 0, -8 - (i - 1) * (barH + gap))
            NumberBar(bar, i)
        end
    end

    -- Bottom bars: stacked upward from the bottom edge (the lowest is slot 3)
    for i = 1, center.bottom do
        local bar = NextBar()
        if bar then
            bar:SetSize(barW, barH)
            bar:SetPoint("BOTTOM", schematic, "BOTTOM", 0, 8 + (i - 1) * (barH + gap))
            NumberBar(bar, 4 - i)
        end
    end

    --[[ Side bars: ONE column per edge, bars stacked vertically within it.

         B127, 2026-08-24. This used to step each bar sideways
         (`8 + (i - 1) * (barH + gap)`), drawing two side bars as two adjacent
         columns. The layout engine has never done that: `Integration.lua:239-247`
         gives every side bar the same x (border-flush against the screen edge)
         and, when both are on the same side, stacks bar 4 above bar 5.

         So the wizard was promising an arrangement that does not exist, and a
         tester reasonably reported the RESULT as the bug. The engine is right;
         the picture was wrong.

         Confirmed by the owner 2026-08-24: side bars should stack, not sit
         side by side. Worth stating because the single-column geometry is also
         what `TRACKER_X` in EditModeTemplates.lua is derived from (B116) — if
         this ever does become two columns, that offset has to widen with it. ]]
    local sideLen = 48  -- two stacked fit the 120px preview

    local function DrawSideColumn(count, edge, xSign)
        for i = 1, count do
            local bar = NextBar()
            if bar then
                bar:SetSize(barH, sideLen)
                -- Centre the stack on the single-bar position so the one-bar
                -- case is unchanged, then step downward for each extra bar.
                local yOfs = 6 + ((count - 1) / 2 - (i - 1)) * (sideLen + gap)
                bar:SetPoint(edge, schematic, edge, xSign * 8, yOfs)
            end
        end
    end

    DrawSideColumn(side.left, "LEFT", 1)
    DrawSideColumn(side.right, "RIGHT", -1)
end

---------------------------------------------------------------------------
-- Option buttons
---------------------------------------------------------------------------

-- Which stage field each option row edits.
local AXIS_FIELDS = {
    center = "centerPositions", side = "sidePositions", page = "pageLayout", order = "reverseOrder",
}

local function IsSelected(btn)
    return btn.value == ActionBarStage[AXIS_FIELDS[btn.axis]]
end

local function RefreshHighlights()
    for _, buttons in ipairs({centerButtons, sideButtons, pageButtons, orderButtons}) do
        for _, btn in ipairs(buttons) do
            local selected = IsSelected(btn)
            btn.bg:SetColorTexture(
                selected and SELECTED_COLOR.r or NORMAL_BG.r,
                selected and SELECTED_COLOR.g or NORMAL_BG.g,
                selected and SELECTED_COLOR.b or NORMAL_BG.b,
                selected and 0.35 or NORMAL_BG.a)
            btn.border:SetColorTexture(
                selected and SELECTED_COLOR.r or 0.3,
                selected and SELECTED_COLOR.g or 0.3,
                selected and SELECTED_COLOR.b or 0.3, 1)
        end
    end
end

local function CreateOptionButton(parent, width, labelText, value, isDefault, onClick)
    local btn = _G.CreateFrame("Button", nil, parent)
    btn:SetSize(width, OPTION_HEIGHT)
    btn.value = value

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(NORMAL_BG.r, NORMAL_BG.g, NORMAL_BG.b, NORMAL_BG.a)
    btn.bg = bg

    local border = btn:CreateTexture(nil, "BORDER")
    border:SetPoint("TOPLEFT")
    border:SetPoint("BOTTOMLEFT")
    border:SetWidth(3)
    border:SetColorTexture(0.3, 0.3, 0.3, 1)
    btn.border = border

    -- Single line: at 26px there is no room for a heading plus a subtitle,
    -- and the descriptive line ("1 centre, 2 bottom") is the useful half.
    local name = btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    name:SetPoint("LEFT", 9, 0)
    name:SetPoint("RIGHT", isDefault and -16 or -6, 0)
    name:SetJustifyH("LEFT")
    name:SetText(labelText)

    if isDefault then
        local badge = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        badge:SetPoint("RIGHT", -5, 0)
        badge:SetText("|cff33cc33*|r")
    end

    btn:SetScript("OnEnter", function(self)
        if not IsSelected(self) then
            self.bg:SetColorTexture(HOVER_BG.r, HOVER_BG.g, HOVER_BG.b, HOVER_BG.a)
        end
        if self.tip then
            _G.GameTooltip:SetOwner(self, "ANCHOR_TOP")
            _G.GameTooltip:SetText(self.tip, nil, nil, nil, nil, true)
            _G.GameTooltip:Show()
        end
    end)
    btn:SetScript("OnLeave", function(self)
        if self.tip then _G.GameTooltip:Hide() end
        RefreshHighlights()
    end)
    btn:SetScript("OnClick", function(self)
        onClick(self.value)
        RefreshHighlights()
        RefreshSchematic()
        NotifyWizardStateChanged()
    end)

    return btn
end

---------------------------------------------------------------------------
-- Build
---------------------------------------------------------------------------

local function Build(parent)
    container = _G.CreateFrame("Frame", nil, parent)
    container:SetAllPoints()

    -- Plain ASCII only: the wizard's font rendered the UTF-8 arrow escapes as
    -- replacement glyphs on first run.
    local intro = container:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    intro:SetPoint("TOPLEFT", 0, 0)
    intro:SetPoint("TOPRIGHT", 0, 0)
    intro:SetJustifyH("LEFT")
    -- X9 (layout-blueprint task 9.4): the scope, because these are profile
    -- values every character on the profile shares.
    intro:SetText(L["Install_ActionBarsIntro"])

    BuildSchematic(container)
    schematic:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -30)

    -- Main-bar options: single column down the left
    local centerLabel = container:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    centerLabel:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -30)
    centerLabel:SetText("Main bars")

    for i, option in ipairs(CENTER_OPTIONS) do
        local btn = CreateOptionButton(container, LEFT_WIDTH,
            ("%d centre, %d bottom"):format(option.top, option.bottom),
            option.value, option.value == DEFAULT_CENTER,
            function(value) ActionBarStage.centerPositions = value end)
        btn.axis = "center"
        if i == 1 then
            btn:SetPoint("TOPLEFT", centerLabel, "BOTTOMLEFT", 0, -4)
        else
            btn:SetPoint("TOPLEFT", centerButtons[i - 1], "BOTTOMLEFT", 0, -OPTION_GAP)
        end
        centerButtons[i] = btn
    end

    -- Side-bar options: one row underneath
    local sideLabel = container:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    sideLabel:SetPoint("TOPLEFT", centerButtons[#CENTER_OPTIONS], "BOTTOMLEFT", 0, -8)
    sideLabel:SetText("Side bars")

    for i, option in ipairs(SIDE_OPTIONS) do
        local btn = CreateOptionButton(container, SIDE_OPTION_WIDTH,
            ("%dL / %dR"):format(option.left, option.right),
            option.value, option.value == DEFAULT_SIDE,
            function(value) ActionBarStage.sidePositions = value end)
        btn.axis = "side"
        if i == 1 then
            btn:SetPoint("TOPLEFT", sideLabel, "BOTTOMLEFT", 0, -4)
        else
            btn:SetPoint("LEFT", sideButtons[i - 1], "RIGHT", SIDE_OPTION_GAP, 0)
        end
        sideButtons[i] = btn
    end

    -- B240 bar order: right under the preview, next to the numbers it
    -- changes. The button labels say what they are; no heading fits.
    for i, option in ipairs(ORDER_OPTIONS) do
        local btn = CreateOptionButton(container, PAGE_OPTION_WIDTH, option.label,
            option.value, option.value == DEFAULT_ORDER,
            function(value) ActionBarStage.reverseOrder = value end)
        btn.axis = "order"
        btn.tip = option.tip
        if i == 1 then
            btn:SetPoint("TOPLEFT", schematic, "BOTTOMLEFT", 0, -6)
        else
            btn:SetPoint("LEFT", orderButtons[i - 1], "RIGHT", SIDE_OPTION_GAP, 0)
        end
        orderButtons[i] = btn
    end

    -- B151 page numbering: under the bar order, in the right-hand column
    pageRow = _G.CreateFrame("Frame", nil, container)
    pageRow:SetPoint("TOPLEFT", orderButtons[1], "BOTTOMLEFT", 0, -8)
    pageRow:SetPoint("RIGHT", schematic, "RIGHT", 0, 0)
    pageRow:SetHeight(42)

    local pageLabel = pageRow:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    pageLabel:SetPoint("TOPLEFT", 0, 0)
    pageLabel:SetText("Bar page numbering")

    for i, option in ipairs(PAGE_OPTIONS) do
        local btn = CreateOptionButton(pageRow, PAGE_OPTION_WIDTH, option.label,
            option.value, option.value == DEFAULT_PAGE,
            function(value) ActionBarStage.pageLayout = value end)
        btn.axis = "page"
        btn.tip = option.tip
        if i == 1 then
            btn:SetPoint("TOPLEFT", pageLabel, "BOTTOMLEFT", 0, -4)
        else
            btn:SetPoint("LEFT", pageButtons[i - 1], "RIGHT", SIDE_OPTION_GAP, 0)
        end
        pageButtons[i] = btn
    end
end

---------------------------------------------------------------------------
-- Public API
---------------------------------------------------------------------------

--- Show the stage content inside the wizard's content frame.
function ActionBarStage.Show(parentFrame)
    if container and container:IsShown() and container:GetParent() == parentFrame then
        return
    end

    if not container then
        Build(parentFrame)
    else
        container:SetParent(parentFrame)
        container:SetAllPoints()
    end

    -- Seed from the live settings so the stage reflects reality (re-entry,
    -- or a re-run of the wizard on a configured character).
    local abModule = RealUI.GetModule and RealUI:GetModule("ActionBars", true)
    local layout = RealUI.cLayout or 1
    local settings = abModule and abModule.db and abModule.db.profile[layout]
    ActionBarStage.centerPositions = (settings and settings.centerPositions) or DEFAULT_CENTER
    ActionBarStage.sidePositions = (settings and settings.sidePositions) or DEFAULT_SIDE
    ActionBarStage.reverseOrder = (settings and settings.reverseCenterOrder) or DEFAULT_ORDER
    seeded.centerPositions = ActionBarStage.centerPositions
    seeded.sidePositions = ActionBarStage.sidePositions
    seeded.reverseCenterOrder = ActionBarStage.reverseOrder

    local rab = GetRAB()
    ActionBarStage.pageLayout = (rab and rab:GetPageLayout()) or DEFAULT_PAGE
    pageRow:SetShown(rab ~= nil)

    RefreshHighlights()
    RefreshSchematic()
    container:Show()
end

function ActionBarStage.Hide()
    if container then
        container:Hide()
    end
end

--- Write the chosen arrangement into RealUI's ActionBars module DB and
--- re-apply. Both layout keys of the active profile get a changed value; per-
--- layout tuning stays available in HuD config afterwards.
---
--- X9 (layout-blueprint task 9.4): a value is written only when the player
--- changed it on this step (it differs from what Show read), and then only
--- into a layout key where it differs from the stored one. Next on an
--- unchanged step writes nothing, even when the two layout keys hold
--- different values.
function ActionBarStage.Apply()
    local abModule = RealUI.GetModule and RealUI:GetModule("ActionBars", true)
    if not (abModule and abModule.db and abModule.db.profile) then
        debug("Apply: ActionBars module db not available")
        return false
    end
    -- Nothing to compare with when Show did not get as far as reading the
    -- stored values: write nothing rather than the file's defaults.
    if seeded.centerPositions == nil then
        debug("Apply: stage was never seeded, nothing written")
        return false
    end

    local chosen = {
        centerPositions = ActionBarStage.centerPositions,
        sidePositions = ActionBarStage.sidePositions,
        reverseCenterOrder = ActionBarStage.reverseOrder,
    }
    local wrote = false
    for _, layout in ipairs({1, 2}) do
        local settings = abModule.db.profile[layout]
        if settings then
            for key, value in next, chosen do
                if value ~= seeded[key] and settings[key] ~= value then
                    settings[key] = value
                    wrote = true
                end
            end
        end
    end

    -- Same refresh pair the config sliders use (ConfigBar center/side setters).
    if wrote then
        if abModule.ApplyABSettings then
            _G.pcall(abModule.ApplyABSettings, abModule)
        end
        if RealUI.UpdatePositioners then
            _G.pcall(RealUI.UpdatePositioners, RealUI)
        end
    end

    -- B151: only on a real change. Switching re-points every bar's slots, so
    -- re-running the wizard on a configured character must not do it for nothing.
    local rab = GetRAB()
    if rab and rab:GetPageLayout() ~= ActionBarStage.pageLayout then
        _G.pcall(rab.SetPageLayout, rab, ActionBarStage.pageLayout)
    end

    debug("Applied centerPositions", ActionBarStage.centerPositions,
        "sidePositions", ActionBarStage.sidePositions, "pageLayout", ActionBarStage.pageLayout,
        "reverseOrder", ActionBarStage.reverseOrder)
    return true
end

RealUI:RegisterNamespace("ActionBarStage", ActionBarStage)
