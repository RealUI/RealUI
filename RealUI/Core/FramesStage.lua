local _, private = ...

-- Lua Globals --
-- luacheck: globals next ipairs type _G

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L
local debug = RealUI.GetDebug("FramesStage") -- luacheck: ignore

--[[ The setup wizard's two unit frame stages (layout-blueprint 8): "Party
     Frames" (LB-D29 b: "b + it should be in the setup wizard") and, after it,
     "Buffs and Debuffs" (AS-D31, with the owner's "would be nice to get the
     target in also.. maybe have a seperate page for auras").

     Both are shared stages (InstallWizard.SHARED_STAGES): shown in a full run
     only, a first-time account's or `/realui setup`, because the choices are
     profile values every character on the profile shares. A later
     character's automatic run skips them. Each writes, on Next, only a choice
     the player changed on it (X9); Skip writes nothing.

     FramesStage.Party: a row or a column. Seeded from the value every
     covered profile holds (UnitFrames:GetPartyOrientationEverywhere: both
     layout profiles, and the current one when it is custom; a first-time
     account shows the row, the default). When they differ nothing is
     selected and a grey line says so; Next then writes only a pick. Written
     through UnitFrames:SetPartyOrientation as the player's own choice, into
     the same profiles. The orientation is a header attribute set at spawn,
     so it shows after the reload that ends the wizard
     (InstallWizard:Complete, REALUI_SETUP_RELOAD).

     FramesStage.Auras: the player's and the target's row arrangement, side by
     side, the named arrangements the list offers to the wizard (three for
     the target, two for the player). Through RealUI_Auras' entry point
     only (`_G.RealUI_Auras`: GetRowArrangements, GetRowArrangement,
     SetRowArrangement, CanArrangeRows); this file writes nothing into
     RealUI_Auras itself. Per unit: seeded from both layouts, the same name
     selects it, two names or "custom" select nothing and show a grey line,
     and Next then writes nothing for that unit unless the player picks one.
     A pick is written on both layouts (`layoutId` nil); RealUI_Auras applies
     it itself, out of combat, and asks for no reload. A unit CanArrangeRows
     refuses shows the reason with its buttons greyed out (the player's,
     while "Your buffs and debuffs" is not "Above the player frame"), with one
     exception: a refusal for the placement (code "placement") while this run
     turns the placement on at Finish (a first-time account, where
     ApplyInstallDefaults applies the `auraPlacement` item) leaves the player
     live with a note; the write is stored and shows once the rows are on.
     Without RealUI_Auras, or a build without the entry point, both columns
     show the reason and no buttons. ]]

local FramesStage = {}
RealUI.FramesStage = FramesStage

local Party = {}
local Auras = {}
FramesStage.Party = Party
FramesStage.Auras = Auras

---------------------------------------------------------------------------
-- Shared (ActionBarStage's idioms; the content frame is 510 x 240)
---------------------------------------------------------------------------
local OPTION_HEIGHT = 26
local OPTION_GAP = 8
local SELECTED_COLOR = {r = 0.3, g = 0.6, b = 1.0}
local NORMAL_BG = {r = 0.15, g = 0.15, b = 0.15, a = 0.8}
local HOVER_BG  = {r = 0.2, g = 0.2, b = 0.2, a = 0.9}

local allButtons = {}

local function NotifyWizardStateChanged()
    if RealUI.InstallUI and RealUI.InstallWizard then
        RealUI.InstallUI:UpdateStage(RealUI.InstallWizard:GetCurrentStage())
    end
end

--- A button is selected when its value is the one its owner holds for its
--- field (Party.choice.row, Auras.choice.player, Auras.choice.target).
local function Highlight(btn)
    local selected = btn.value == btn.owner[btn.field]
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

local function RefreshHighlights()
    for _, btn in ipairs(allButtons) do Highlight(btn) end
end

local function SetButtonsEnabled(buttons, enabled)
    for _, btn in ipairs(buttons) do
        btn:SetEnabled(enabled)
        btn:SetAlpha(enabled and 1 or 0.4)
    end
end

--- One choice button. `owner[field]` is set to `option.value` on a click.
local function CreateOptionButton(parent, owner, field, option, isDefault, width, height)
    local btn = _G.CreateFrame("Button", nil, parent)
    btn:SetSize(width, height or OPTION_HEIGHT)
    btn.owner = owner
    btn.field = field
    btn.value = option.value
    btn.tip = option.tip

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    btn.bg = bg

    local border = btn:CreateTexture(nil, "BORDER")
    border:SetPoint("TOPLEFT")
    border:SetPoint("BOTTOMLEFT")
    border:SetWidth(3)
    btn.border = border

    -- Wraps to a second line in the narrower aura buttons.
    local name = btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    name:SetPoint("LEFT", 9, 0)
    name:SetPoint("RIGHT", isDefault and -16 or -6, 0)
    name:SetJustifyH("LEFT")
    name:SetMaxLines(2)
    name:SetText(option.label)

    if isDefault then
        local badge = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        badge:SetPoint("RIGHT", -5, 0)
        badge:SetText("|cff33cc33*|r")
    end

    btn:SetScript("OnEnter", function(self)
        if self:IsEnabled() and self.value ~= self.owner[self.field] then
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
        self.owner[self.field] = self.value
        RefreshHighlights()
        NotifyWizardStateChanged()
    end)

    allButtons[#allButtons + 1] = btn
    return btn
end

--- A stage container inside the wizard's content frame, with its intro.
local function CreateContainer(parent, introText)
    local container = _G.CreateFrame("Frame", nil, parent)
    container:SetAllPoints()

    local intro = container:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    intro:SetPoint("TOPLEFT", 0, 0)
    intro:SetPoint("TOPRIGHT", 0, 0)
    intro:SetJustifyH("LEFT")
    intro:SetText(introText)
    return container
end

--- Re-parent on a later Show; false when it is already shown there.
local function Attach(container, parent)
    if container:IsShown() and container:GetParent() == parent then
        return false
    end
    container:SetParent(parent)
    container:SetAllPoints()
    return true
end

---------------------------------------------------------------------------
-- Party Frames
---------------------------------------------------------------------------
--   intro, two lines                          0 to -24
--   "Party frames", its note, two buttons   -32 to -88
local PARTY_ROW_WIDTH = 262
local PARTY_OPTION_WIDTH = 127

Party.choice = { row = nil }  -- true (row) / false (column); nil while unavailable or mixed
local partySeed               -- what Show read, so Apply writes only a change

local partyContainer, partyRow, partyNote
local partyButtons = {}

local PARTY_REASON = {
    grid2 = "Install_GroupFramesGrid2",
    off = "Install_GroupFramesOff",
}

--- The party choice's state: shown (false in a build without the shared
--- write: the row is not shown); the reason while RealUI's party frames are
--- not in use; and the seed, the value every covered profile holds, nil when
--- they differ.
local function GetPartyState()
    local UnitFrames = RealUI:GetModule("UnitFrames", true)
    if not (UnitFrames and UnitFrames.SetPartyOrientation and UnitFrames.GetPartyOrientationEverywhere
            and UnitFrames.db) then
        return false
    end
    local ok, why = UnitFrames:GetPartyOrientationState()
    if not ok then
        return true, L[PARTY_REASON[why] or "Install_GroupFramesOff"]
    end
    return true, nil, UnitFrames:GetPartyOrientationEverywhere()
end

local function BuildParty(parent)
    partyContainer = CreateContainer(parent, L["Install_PartyIntro"])

    partyRow = _G.CreateFrame("Frame", nil, partyContainer)
    partyRow:SetPoint("TOPLEFT", partyContainer, "TOPLEFT", 0, -32)
    partyRow:SetSize(PARTY_ROW_WIDTH, 56)

    local label = partyRow:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", 0, 0)
    label:SetText(L["Install_PartyFrames"])

    -- Why the choice is unavailable, or that the layouts differ.
    partyNote = partyRow:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    partyNote:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, 0)
    partyNote:SetWidth(PARTY_ROW_WIDTH * 2)
    partyNote:SetJustifyH("LEFT")

    local options = {
        {value = true, label = L["Install_PartyRow"], tip = L["Install_PartyRowDesc"]},
        {value = false, label = L["Install_PartyColumn"], tip = L["Install_PartyColumnDesc"]},
    }
    for i, option in ipairs(options) do
        -- The row is the default (LB-D29 b).
        local btn = CreateOptionButton(partyRow, Party.choice, "row", option, option.value == true,
            PARTY_OPTION_WIDTH)
        if i == 1 then
            btn:SetPoint("TOPLEFT", partyNote, "BOTTOMLEFT", 0, -4)
        else
            btn:SetPoint("LEFT", partyButtons[i - 1], "RIGHT", OPTION_GAP, 0)
        end
        partyButtons[i] = btn
    end
end

---------------------------------------------------------------------------
-- Stance bar (B313, on this page: the action bar page has no room left)
---------------------------------------------------------------------------
--   "Stance bar", its scope line, three buttons     -96 to -150
--
-- Where RealUI_ActionBars puts the stance bar: the old row (the default) or
-- a column left or right of the centre bars (`dock` in the bars profile's
-- StanceBar namespace). Shown while RealUI_ActionBars is the active bar
-- addon, for every class: the bars profiles are shared by every character
-- on them. Seeded from the active bars profile; Next writes only a change
-- (X9), through AB:SetStanceDockAllLayouts (the active profile and the
-- other existing layout and spec profiles). Data plus a queued rebuild, so
-- safe in combat.
local STANCE_OPTIONS = {
    {value = "row", label = "Old position",
     tip = "A row of buttons left of the center action bars, where it has always been."},
    {value = "left", label = "Left column",
     tip = "A column of buttons left of the center action bars, growing up with each form."},
    {value = "right", label = "Right column",
     tip = "A column of buttons right of the center action bars, growing up with each form."},
}

local Stance = { choice = { dock = nil } }
FramesStage.Stance = Stance
local stanceSeed
local stanceRow
local stanceButtons = {}

--- RealUI_ActionBars with the B313 entry points, when it is the active bar
--- addon (it stands down for Bartender4). nil otherwise.
local function GetStanceRAB()
    local AceAddon = _G.LibStub and _G.LibStub("AceAddon-3.0", true)
    local rab = AceAddon and AceAddon:GetAddon("RealUIActionBars", true)
    if rab and rab.GetStanceDock and rab.SetStanceDockAllLayouts and rab:IsEnabled() then
        return rab
    end
end

local function BuildStance(parent)
    stanceRow = _G.CreateFrame("Frame", nil, parent)
    stanceRow:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -96)
    stanceRow:SetSize(PARTY_ROW_WIDTH * 2, 56)

    local label = stanceRow:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", 0, 0)
    label:SetText("Stance Bar Position")

    local note = stanceRow:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    note:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, 0)
    note:SetWidth(PARTY_ROW_WIDTH * 2)
    note:SetJustifyH("LEFT")
    note:SetText("For classes with forms or stances. Every character on these action bars shares it.")

    for i, option in ipairs(STANCE_OPTIONS) do
        local btn = CreateOptionButton(stanceRow, Stance.choice, "dock", option, option.value == "row",
            PARTY_OPTION_WIDTH)
        if i == 1 then
            btn:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, -4)
        else
            btn:SetPoint("LEFT", stanceButtons[i - 1], "RIGHT", OPTION_GAP, 0)
        end
        stanceButtons[i] = btn
    end
end

local function ShowStance()
    local rab = GetStanceRAB()
    Stance.choice.dock = rab and rab:GetStanceDock() or nil
    stanceSeed = Stance.choice.dock
    stanceRow:SetShown(rab ~= nil)
end

--- Write the stance choice if the player changed it (Party.Apply, Next).
function Stance.Apply()
    local dock = Stance.choice.dock
    if dock == nil or dock == stanceSeed then return end
    local rab = GetStanceRAB()
    if rab then
        local ok, written = rab:SetStanceDockAllLayouts(dock)
        debug("Stance bar dock", dock, ok and "written to" or "not written", written and #written)
    end
    stanceSeed = dock
end

--- Show the stage inside the wizard's content frame, seeded from the live
--- setting (re-entry, or `/realui setup` on a configured account).
function Party.Show(parentFrame)
    if not partyContainer then
        BuildParty(parentFrame)
        BuildStance(partyContainer)
    elseif not Attach(partyContainer, parentFrame) then
        return
    end
    ShowStance()

    local shown, reason, seed = GetPartyState()
    local enabled = shown and reason == nil
    if enabled then
        Party.choice.row = seed
    else
        Party.choice.row = nil
    end
    partySeed = Party.choice.row
    partyRow:SetShown(shown)
    if reason then
        partyNote:SetText(reason)
    elseif enabled and seed == nil then
        partyNote:SetText(L["Install_PartyMixed"])
    else
        -- The intro gives the scope (both layouts), as on the auras page.
        partyNote:SetText("")
    end
    SetButtonsEnabled(partyButtons, enabled)

    RefreshHighlights()
    partyContainer:Show()
end

function Party.Hide()
    if partyContainer then
        partyContainer:Hide()
    end
end

--- Write the party choice if the player changed it, or picked one on a mixed
--- seed (InstallUI's onAdvance, Next). Data only, so it is safe in combat
--- too (`/realui setup` typed in combat shows the wizard); the header takes
--- the value at the reload that ends the wizard.
function Party.Apply()
    -- B313: the stance choice on this page, on its own, so an error there
    -- cannot drop the party write.
    local ok, err = _G.pcall(Stance.Apply)
    if not ok then debug("Stance bar apply failed:", err) end
    local row = Party.choice.row
    if row == nil or row == partySeed then return end
    local UnitFrames = RealUI:GetModule("UnitFrames", true)
    if UnitFrames and UnitFrames.SetPartyOrientation then
        local changed = UnitFrames:SetPartyOrientation(row, true)
        debug("Party orientation", row and "row" or "column", "written to", changed, "profile(s)")
    end
    partySeed = row
end

---------------------------------------------------------------------------
-- Buffs and Debuffs
---------------------------------------------------------------------------
--   intro, two lines                                0 to -24
--   two columns side by side, 250 wide, 10 apart, from -32:
--     the unit's label                              -32 to -44
--     its note (grey line or reason, up to 5 lines) -44 to -114
--     up to three buttons one under the other, 32 high
--     (the player two since "sideBySide" is the panel's only)
--     (the labels are RealUI_Auras' and up to ~60
--     characters: two lines at this width)         -118 to -222 (two: -186)
-- Two rows of three across the page do not fit: three 166-wide buttons
-- would need three lines for the longest label, and two full-width stacks
-- take about 250 of the 240.
local AURA_COLUMN_WIDTH = 250
local AURA_COLUMN_GAP = 10
local AURA_OPTION_HEIGHT = 32
local AURA_OPTION_GAP = 4
local AURA_BUTTONS_TOP = -86   -- from the column's top
local AURA_MAX_OPTIONS = 3

local AURA_UNITS = {
    { unit = "player", label = "Install_AurasPlayer" },
    { unit = "target", label = "Install_AurasTarget" },
}
local AURA_ENTRY_POINT = { "GetRowArrangements", "GetRowArrangement", "SetRowArrangement", "CanArrangeRows" }

Auras.choice = {}   -- unit -> an arrangement name; nil while mixed, custom or without the entry point
local auraSeed = {} -- what Show read per unit, so Apply writes only a change

local aurasContainer
local auraColumns = {}  -- unit -> { frame, note, buttons }

--- RealUI_Auras when it offers the arrangement entry point: the addon, or
--- nil plus the reason both columns show instead.
local function GetAurasAddon()
    local addon = _G.RealUI_Auras
    if not addon then
        return nil, L["Install_AurasNoAddon"]
    end
    for _, method in ipairs(AURA_ENTRY_POINT) do
        if type(addon[method]) ~= "function" then
            return nil, L["Install_AurasOldAddon"]
        end
    end
    return addon
end

--- Whether this run turns the player's rows on at Finish: the `auraPlacement`
--- item is due in ApplyInstallDefaults, by its own test, for the first-time
--- state Complete will pass it.
local function PlacementOnAtFinish()
    local wizard, newDefaults = RealUI.InstallWizard, RealUI.NewDefaults
    if not (wizard and wizard.IsFirstTimeAccount and newDefaults and newDefaults.IsInstallDue) then
        return false
    end
    return newDefaults:IsInstallDue("auraPlacement", wizard:IsFirstTimeAccount())
end

--- Whether the page may offer and write a unit's arrangement, for Show and
--- Apply alike: true, or true plus a note (placement turned on at Finish), or
--- false plus the reason to show. A RealUI_Auras that gives no code stays
--- refused.
local function UnitArrangeState(addon, unit)
    local ok, reason, code = addon:CanArrangeRows(unit)
    if ok then
        return true
    end
    if code == "placement" and PlacementOnAtFinish() then
        return true, L["Install_AurasAfterSetup"]
    end
    return false, L["Install_AurasUnavailable"]:format(_G.tostring(reason))
end

--- A unit's seed: the name both layouts hold, or nil (they differ, "custom",
--- or a name the page does not offer, such as the player's "sideBySide":
--- selected nothing, the grey line, and Next leaves it unless one is picked).
local function GetAuraSeed(addon, unit)
    local first = addon:GetRowArrangement(unit, 1)
    local second = addon:GetRowArrangement(unit, 2)
    if first and first == second and auraColumns[unit].offered[first] then
        return first
    end
    return nil
end

local function BuildAuras(parent)
    aurasContainer = CreateContainer(parent, L["Install_AurasIntro"])

    for i, info in ipairs(AURA_UNITS) do
        local column = _G.CreateFrame("Frame", nil, aurasContainer)
        column:SetPoint("TOPLEFT", aurasContainer, "TOPLEFT", (i - 1) * (AURA_COLUMN_WIDTH + AURA_COLUMN_GAP), -32)
        column:SetSize(AURA_COLUMN_WIDTH, 190)

        local label = column:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        label:SetPoint("TOPLEFT", 0, 0)
        label:SetText(L[info.label])

        local note = column:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        note:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, 0)
        note:SetWidth(AURA_COLUMN_WIDTH)
        note:SetJustifyH("LEFT")
        note:SetJustifyV("TOP")

        auraColumns[info.unit] = { frame = column, note = note, buttons = {}, offered = {} }
    end
end

--- A unit's buttons, once, from RealUI_Auras' list (in the panel's order,
--- `{ value, label, desc, default, wizard }`), one under the other. An entry
--- with `wizard == false` is the panel's only (the player's "sideBySide",
--- which lies over itself past 7 icons, 8 on Healing: the owner's "b: reword,
--- not in wizard"); an entry without the field is offered, as from a
--- RealUI_Auras before it. At most AURA_MAX_OPTIONS offered entries.
local function BuildAuraButtons(addon, unit)
    local column = auraColumns[unit]
    if #column.buttons > 0 then return end
    local list = addon:GetRowArrangements(unit)
    if type(list) ~= "table" then return end
    for _, entry in ipairs(list) do
        if #column.buttons >= AURA_MAX_OPTIONS then break end
        if entry.wizard ~= false then
            local i = #column.buttons + 1
            local btn = CreateOptionButton(column.frame, Auras.choice, unit,
                { value = entry.value, label = entry.label, tip = entry.desc }, entry.default and true or false,
                AURA_COLUMN_WIDTH, AURA_OPTION_HEIGHT)
            btn:SetPoint("TOPLEFT", column.frame, "TOPLEFT", 0,
                AURA_BUTTONS_TOP - (i - 1) * (AURA_OPTION_HEIGHT + AURA_OPTION_GAP))
            column.buttons[i] = btn
            column.offered[entry.value] = true
        end
    end
end

--- Show the stage inside the wizard's content frame, seeded from both
--- layouts per unit.
function Auras.Show(parentFrame)
    if not aurasContainer then
        BuildAuras(parentFrame)
    elseif not Attach(aurasContainer, parentFrame) then
        return
    end

    local addon, missing = GetAurasAddon()
    for _, info in ipairs(AURA_UNITS) do
        local unit = info.unit
        local column = auraColumns[unit]
        if addon then
            BuildAuraButtons(addon, unit)
            local seed = GetAuraSeed(addon, unit)
            local live, note = UnitArrangeState(addon, unit)
            Auras.choice[unit] = seed
            if live and not seed then
                note = note and (note .. " " .. L["Install_AurasMixed"]) or L["Install_AurasMixed"]
            end
            column.note:SetText(note or "")
            SetButtonsEnabled(column.buttons, live)
        else
            Auras.choice[unit] = nil
            column.note:SetText(missing)
        end
        auraSeed[unit] = Auras.choice[unit]
        for _, btn in ipairs(column.buttons) do
            btn:SetShown(addon ~= nil)
        end
    end

    RefreshHighlights()
    aurasContainer:Show()
end

function Auras.Hide()
    if aurasContainer then
        aurasContainer:Hide()
    end
end

--- Write each unit's pick that differs from its seed (a pick on a mixed or
--- "custom" seed always differs), on both layouts (InstallUI's onAdvance,
--- Next; out of combat as Party.Apply).
function Auras.Apply()
    local addon = GetAurasAddon()
    if not addon then return end
    for _, info in ipairs(AURA_UNITS) do
        local unit = info.unit
        local arrangement = Auras.choice[unit]
        if arrangement ~= nil and arrangement ~= auraSeed[unit] and UnitArrangeState(addon, unit) then
            local ok, reason = addon:SetRowArrangement(unit, arrangement)
            if ok then
                auraSeed[unit] = arrangement
                debug("Aura arrangement", unit, arrangement, "written")
            else
                -- The seed stays, so a later Next tries again.
                debug("Aura arrangement", unit, arrangement, "refused:", _G.tostring(reason))
            end
        end
    end
end

RealUI:RegisterNamespace("FramesStage", FramesStage)
