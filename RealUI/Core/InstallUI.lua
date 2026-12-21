local _, private = ...

-- Lua Globals --
-- luacheck: globals next type _G

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L
local debug = RealUI.GetDebug("InstallUI") -- luacheck: ignore

-- X9: the grey second line under a shared choice.
local function ScopeLine(key)
    return "\n|cff808080" .. L[key] .. "|r"
end

-- Aurora --
local Aurora = _G.Aurora
local Base = Aurora.Base
local Color = Aurora.Color

-- Installation UI
-- Provides visual interface for the installation wizard

local InstallUI = _G.CreateFrame("Frame", "RealUIInstallWizard", _G.UIParent)
RealUI.InstallUI = InstallUI

local function GetWizardDisplayScale()
    local uiParentScale = (_G.UIParent and _G.UIParent:GetScale()) or 1
    if uiParentScale <= 0 then
        return 1
    end

    local targetScale = 1 / uiParentScale
    local _, screenHeight = _G.GetPhysicalScreenSize()

    if screenHeight and screenHeight >= 2160 then
        targetScale = _G.max(targetScale, 1.15)
    end

    targetScale = _G.min(_G.max(targetScale, 1), 1.6)
    return RealUI.Scale.Round(targetScale, 2)
end

InstallUI:SetPoint("CENTER")
InstallUI:SetSize(550, 500)
InstallUI:SetFrameStrata("DIALOG")
InstallUI:Hide()

-- Add backdrop with texture
-- B121: the border is left at Aurora's own colour. It used to be forced to
-- opaque white, which is why the wizard was the one RealUI frame with a thick
-- light border — everything else in the UI carries Aurora's thin dark one.
Base.SetBackdrop(InstallUI, Color.frame, 0.95)

-- Title
local title = InstallUI:CreateFontString(nil, "ARTWORK", "GameFont_Gigantic")
title:SetPoint("TOP", 0, -20)
title:SetText("RealUI Installation")
InstallUI.title = title

-- Logo
local logo = InstallUI:CreateTexture(nil, "ARTWORK")
logo:SetTexture([[Interface\AddOns\RealUI\Media\Logo]])
logo:SetSize(120, 120)
logo:SetPoint("TOP", 0, -55)
InstallUI.logo = logo

-- Version string
local versionText = InstallUI:CreateFontString(nil, "ARTWORK", "GameFontNormal")
versionText:SetPoint("TOP", logo, "BOTTOM", 0, -3)
versionText:SetText("Version " .. (RealUI.verinfo and RealUI.verinfo.string or ""))
InstallUI.versionText = versionText

-- Stage content frame
local content = _G.CreateFrame("Frame", nil, InstallUI)
content:SetPoint("TOPLEFT", 20, -200)
content:SetPoint("BOTTOMRIGHT", -20, 60)
InstallUI.content = content

-- Stage text
local stageText = content:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
stageText:SetPoint("TOP", 0, -10)
stageText:SetWidth(500)
stageText:SetJustifyH("LEFT")
InstallUI.stageText = stageText

-- Progress indicator
local progressText = InstallUI:CreateFontString(nil, "ARTWORK", "GameFontNormal")
progressText:SetPoint("BOTTOM", 0, 35)
InstallUI.progressText = progressText

-- Navigation buttons
local prevButton = _G.CreateFrame("Button", nil, InstallUI, "UIPanelButtonTemplate")
prevButton:SetSize(100, 25)
prevButton:SetPoint("BOTTOMLEFT", 20, 10)
prevButton:SetText("Previous")
prevButton:SetScript("OnClick", function()
    if RealUI.InstallWizard then
        RealUI.InstallWizard:PreviousStage()
    end
end)
InstallUI.prevButton = prevButton

local nextButton = _G.CreateFrame("Button", nil, InstallUI, "UIPanelButtonTemplate")
nextButton:SetSize(100, 25)
nextButton:SetPoint("BOTTOMRIGHT", -20, 10)
nextButton:SetText("Next")
nextButton:SetScript("OnClick", function()
    if RealUI.InstallWizard then
        RealUI.InstallWizard:NextStage()
    end
end)
InstallUI.nextButton = nextButton

local skipButton = _G.CreateFrame("Button", nil, InstallUI, "UIPanelButtonTemplate")
skipButton:SetSize(100, 25)
skipButton:SetPoint("BOTTOM", 0, 10)
skipButton:SetText("Skip")
skipButton:SetScript("OnClick", function()
    if RealUI.InstallWizard then
        RealUI.InstallWizard:Complete()
    end
end)
InstallUI.skipButton = skipButton

-- Close button
local closeButton = _G.CreateFrame("Button", nil, InstallUI, "UIPanelCloseButton")
closeButton:SetScript("OnClick", function()
    InstallUI:Hide()
end)
InstallUI.closeButton = closeButton

-- B121: the wizard built stock Blizzard widgets and never skinned them, so the
-- first thing a new user saw was the one window in the suite that does not look
-- like RealUI. Aurora already has a skin for each of these templates; they were
-- simply never called.
local Skin = Aurora.Skin
if Skin then
    if Skin.UIPanelButtonTemplate then
        Skin.UIPanelButtonTemplate(prevButton)
        Skin.UIPanelButtonTemplate(nextButton)
        Skin.UIPanelButtonTemplate(skipButton)
    end
    if Skin.UIPanelCloseButton then
        Skin.UIPanelCloseButton(closeButton)
    end
end

-- Stage content definitions
local stageContent = {
    [RealUI.InstallWizard and RealUI.InstallWizard.STAGE_WELCOME or 0] = {
        title = "Welcome to RealUI!",
        text = [[
Thank you for installing RealUI!

This wizard will guide you through the initial setup process.

RealUI is a comprehensive UI replacement that provides:
• Minimalistic and functional interface design
• Role-specific layouts (DPS/Tank and Healing)
• Modular components you can enable or disable
• Automatic specialization-based layout switching

Click "Next" to begin the setup process, or "Skip" to use default settings.
]],
        upgradeText = ([[
Welcome to RealUI %s!

You're upgrading from a previous version. This wizard will help you configure the new version.

What's new in %s:
• Enhanced setup system with better upgrade detection
• Improved configuration migration
• New modular architecture
• Better performance and stability

Your previous settings have been migrated where possible. Click "Next" to review and complete the setup.
]]):format(RealUI.verinfo.string, RealUI.verinfo.string),
        showPrev = false,
        showNext = true,
        showSkip = true
    },
    [RealUI.InstallWizard and RealUI.InstallWizard.STAGE_LAYOUT or 1] = {
        title = "Layout Configuration",
        text = [[
RealUI provides two different layouts optimized for different roles:

Layout 1 (DPS/Tank): Optimized for damage dealing and tanking
Layout 2 (Healing): Optimized for healing with better raid frame visibility

The system can automatically switch layouts based on your specialization.

Based on your current role, we recommend:
]],
        showPrev = true,
        showNext = true,
        showSkip = true,
        onShow = function(self)
            -- Add role-specific recommendation
            if RealUI.CharacterInit then
                local charInfo = RealUI.CharacterInit:GetCharacterInfo()
                local recommendedLayout = charInfo.role == "HEALER" and 2 or 1
                local layoutName = recommendedLayout == 2 and "Healing" or "DPS/Tank"

                local baseText = [[
RealUI provides two different layouts optimized for different roles:

Layout 1 (DPS/Tank): Optimized for damage dealing and tanking
Layout 2 (Healing): Optimized for healing with better raid frame visibility

The system can automatically switch layouts based on your specialization.
]]
                local extraText = ("\nYour role: %s\nRecommended layout: Layout %d (%s)"):format(
                    charInfo.role, recommendedLayout, layoutName)
                self.stageText:SetText(baseText .. extraText)
            end

            -- X9 (layout-blueprint task 9.3): outside a full run (a later
            -- character of an account that is set up) the two shared boxes
            -- are not shown and nothing shared is written; one line says so.
            local IW = RealUI.InstallWizard
            if not (IW and IW:IsFullRun()) then
                if self.linkCheck then self.linkCheck:Hide() end
                if self.nagaCheck then self.nagaCheck:Hide() end
                if not self.sharedKeptText then
                    local kept = self.content:CreateFontString(nil, "ARTWORK", "GameFontDisable")
                    kept:SetPoint("BOTTOMLEFT", self.content, "BOTTOMLEFT", 10, 14)
                    kept:SetWidth(490)
                    kept:SetJustifyH("LEFT")
                    kept:SetText(L["Install_SharedSettingsKept"])
                    self.sharedKeptText = kept
                end
                self.sharedKeptText:Show()
                return
            end
            if self.sharedKeptText then self.sharedKeptText:Hide() end

            -- Link Layouts (owner request, beta 8): the toggle only ever
            -- existed buried in HuD config, so most users met it after the two
            -- layouts had already drifted apart. Asking here, while both are
            -- still at defaults, is the moment where it costs nothing.
            if not self.linkCheck then
                local linkCheck = _G.CreateFrame("CheckButton", nil, self.content, "UICheckButtonTemplate")
                if Skin and Skin.UICheckButtonTemplate then Skin.UICheckButtonTemplate(linkCheck) end
                linkCheck:SetSize(26, 26)
                linkCheck:SetPoint("BOTTOMLEFT", self.content, "BOTTOMLEFT", 10, 40)
                linkCheck.text = linkCheck:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
                linkCheck.text:SetPoint("LEFT", linkCheck, "RIGHT", 4, 0)
                -- The scope is spelled out because `positionsLink` lives in
                -- db.global: the layout profiles it writes through are shared
                -- by every character, so a narrower scope could not protect
                -- anything (see the note in Core.lua). That also means
                -- `/realui resetchar` does NOT clear it — ResetCharacter only
                -- touches db.char.init — which is exactly how a tester hit a
                -- ticked box on what they expected to be a clean slate.
                linkCheck.text:SetText("Link layouts (DPS/Tank and Healing share HuD positions)"
                    .. ScopeLine("Install_ScopeAccount"))
                linkCheck.text:SetJustifyH("LEFT")
                linkCheck:SetScript("OnClick", function(btn)
                    if RealUI.InstallWizard then
                        RealUI.InstallWizard:GetState().stageData.linkLayouts = btn:GetChecked()
                    end
                end)
                self.linkCheck = linkCheck
            end
            self.linkCheck:Show()

            -- Show Naga checkbox
            if not self.nagaCheck then
                local nagaCheck = _G.CreateFrame("CheckButton", nil, self.content, "UICheckButtonTemplate")
                if Skin and Skin.UICheckButtonTemplate then Skin.UICheckButtonTemplate(nagaCheck) end
                nagaCheck:SetSize(26, 26)
                nagaCheck:SetPoint("BOTTOMLEFT", self.content, "BOTTOMLEFT", 10, 10)
                nagaCheck:SetChecked(false)
                nagaCheck.text = nagaCheck:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
                nagaCheck.text:SetPoint("LEFT", nagaCheck, "RIGHT", 4, 0)
                nagaCheck.text:SetJustifyH("LEFT")
                -- B272: one choice for the character, on both layout profiles.
                nagaCheck.text:SetText("Enable Razer Naga action bar (4x3 grid)"
                    .. ScopeLine("Install_ScopeNagaBar"))
                nagaCheck:SetScript("OnClick", function(btn)
                    if RealUI.InstallWizard then
                        local state = RealUI.InstallWizard:GetState()
                        state.stageData.enableNagaBar = btn:GetChecked()
                    end
                end)
                self.nagaCheck = nagaCheck
            end
            self.nagaCheck:Show()

            -- Restore previous state. Both boxes are seeded from the live
            -- setting, not from `false`: on a re-run the box must show what
            -- the player already has (X9), so Next changes nothing.
            local state = IW:GetState()
            if state.stageData.enableNagaBar == nil then
                state.stageData.enableNagaBar = IW:GetNagaBarState()
                -- The start, kept for Complete's comparison (as the repair
                -- mount's seed): a box the player did not change writes nothing.
                state.stageData.enableNagaBarSeed = state.stageData.enableNagaBar
            end
            self.nagaCheck:SetChecked(state.stageData.enableNagaBar)

            if state.stageData.linkLayouts == nil then
                state.stageData.linkLayouts = RealUI.db and RealUI.db.global.positionsLink or false
            end
            self.linkCheck:SetChecked(state.stageData.linkLayouts)
        end,
        onHide = function(self)
            if self.nagaCheck then
                self.nagaCheck:Hide()
            end
            if self.linkCheck then
                self.linkCheck:Hide()
            end
            if self.sharedKeptText then
                self.sharedKeptText:Hide()
            end
        end,
        onAdvance = function()
            -- X9: in a full run only, and only when the box differs from the
            -- stored setting. SetPositionsLink copies this layout's positions
            -- over the other layout's when it turns the link on, so calling it
            -- on every pass with the box ticked re-copied them each time.
            local IW = RealUI.InstallWizard
            if not (IW and IW:IsFullRun() and RealUI.LayoutManager and RealUI.db) then return end
            local wanted = IW:GetState().stageData.linkLayouts and true or false
            local stored = RealUI.db.global.positionsLink and true or false
            if wanted ~= stored then
                RealUI.LayoutManager:SetPositionsLink(wanted)
            end
        end
    },
    -- B04: action bar layout choice. Sits after the role/layout stage (it
    -- refines that choice) and before Display Setup.
    [RealUI.InstallWizard and RealUI.InstallWizard.STAGE_ACTIONBARS or 6] = {
        title = "Action Bar Layout",
        text = "",
        showPrev = true,
        showNext = true,
        showSkip = true,
        onShow = function(self)
            -- ActionBarStage renders its own content; the stage text would
            -- overlap it (same arrangement as Display Setup). Guarded: a
            -- broken stage must not take the whole first-install wizard down.
            self.stageText:SetText("")
            if RealUI.ActionBarStage then
                RealUI.ActionBarStage.Show(self.content)
            else
                self.stageText:SetText("Action bar layout options are unavailable; "
                    .. "the default arrangement will be used. You can change it later "
                    .. "in HuD config > Action Bars > Layout.")
            end
        end,
        onHide = function()
            if RealUI.ActionBarStage then
                RealUI.ActionBarStage.Hide()
            end
        end,
        onAdvance = function()
            if RealUI.ActionBarStage then
                _G.pcall(RealUI.ActionBarStage.Apply)
            end
        end,
    },
    -- LB-D29 b (layout-blueprint 8): the party arrangement. FramesStage
    -- renders its own content, as ActionBarStage.
    [RealUI.InstallWizard and RealUI.InstallWizard.STAGE_PARTY or 7] = {
        title = "Party Frames",
        text = "",
        showPrev = true,
        showNext = true,
        showSkip = true,
        onShow = function(self)
            self.stageText:SetText("")
            if RealUI.FramesStage then
                RealUI.FramesStage.Party.Show(self.content)
            else
                self.stageText:SetText("Party frame options are unavailable; the default arrangement "
                    .. "will be used. You can change it later in HuD config > Unit Frames > Groups > Party / Raid.")
            end
        end,
        onHide = function()
            if RealUI.FramesStage then
                RealUI.FramesStage.Party.Hide()
            end
        end,
        onAdvance = function()
            if RealUI.FramesStage then
                local ok, err = _G.pcall(RealUI.FramesStage.Party.Apply)
                if not ok then debug("Party Frames apply failed:", err) end
            end
        end,
    },
    -- AS-D31 (layout-blueprint 8): the player's and the target's aura row
    -- arrangement, through RealUI_Auras' entry point.
    [RealUI.InstallWizard and RealUI.InstallWizard.STAGE_AURAS or 8] = {
        title = "Buffs and Debuffs",
        text = "",
        showPrev = true,
        showNext = true,
        showSkip = true,
        onShow = function(self)
            self.stageText:SetText("")
            if RealUI.FramesStage then
                RealUI.FramesStage.Auras.Show(self.content)
            else
                self.stageText:SetText("Buff and debuff options are unavailable; the default arrangement "
                    .. "will be used. You can change it later in the Auras panel.")
            end
        end,
        onHide = function()
            if RealUI.FramesStage then
                RealUI.FramesStage.Auras.Hide()
            end
        end,
        onAdvance = function()
            if RealUI.FramesStage then
                local ok, err = _G.pcall(RealUI.FramesStage.Auras.Apply)
                if not ok then debug("Buffs and Debuffs apply failed:", err) end
            end
        end,
    },
    [RealUI.InstallWizard and RealUI.InstallWizard.STAGE_DISPLAY or 2] = {
        title = "Display Setup",
        text = "",
        showPrev = true,
        showNext = true,
        showSkip = true,
        onShow = function(self)
            -- Hide the default stage text — DisplayStage renders its own card grid
            self.stageText:SetText("")
            RealUI.DisplayStage.Show(self.content)
        end,
        onHide = function(self)
            RealUI.DisplayStage.Hide()
        end,
        canAdvance = function()
            return RealUI.DisplayStage.selectedPresetId ~= nil
        end,
        onAdvance = function()
            -- X9: the stage starts with the stored preset selected
            -- (DisplayStage.Show), so Next on an unchanged stage must not
            -- re-apply it: Apply resets the scale and font settings to the
            -- preset's and rewrites the chat font size.
            local selected = RealUI.DisplayStage.selectedPresetId
            local hdr = RealUI.DisplayStage.hdrEnabled and true or false
            local display = RealUI.db.global.display
            local presets = RealUI.DisplayPresets
            if selected ~= display.presetId then
                presets.Apply(selected, hdr)
            elseif hdr ~= (display.hdrEnabled and true or false) then
                -- Same preset, HDR alone changed: the colour mode only, so a
                -- scale or font changed since the preset was chosen stays.
                presets.SetColorMode(presets.ResolveColorMode(hdr))
            end
        end,
    },
    [RealUI.InstallWizard and RealUI.InstallWizard.STAGE_CHAT or 3] = {
        title = "Chat Configuration",
        text = [[
RealUI includes enhanced chat features:

• Improved chat frame positioning and styling
• Chat copying and text manipulation
• Enhanced chat bubble display

The chat frames will be positioned automatically based on your chosen layout.

You can customize chat settings later through the RealUI configuration.
]],
        showPrev = true,
        showNext = true,
        showSkip = true
    },
    [RealUI.InstallWizard and RealUI.InstallWizard.STAGE_QOL or 4] = {
        title = "Quality of Life",
        text = [[
Configure optional quality of life features:
]],
        showPrev = true,
        showNext = true,
        showSkip = true,
        onShow = function(self)
            -- Build repair mount dropdown
            if not self.repairMountLabel then
                local label = self.content:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
                label:SetPoint("TOPLEFT", self.content, "TOPLEFT", 10, -50)
                label:SetJustifyH("LEFT")
                label:SetText("Default repair mount (if owned):" .. ScopeLine("Install_ScopeAccount"))
                self.repairMountLabel = label
            end
            self.repairMountLabel:Show()

            if not self.repairMountDropdown then
                -- Known repair mounts: mountID, name
                local repairMounts = {
                    {id = 280, name = "Traveler's Tundra Mammoth"},
                    {id = 460, name = "Grand Expedition Yak"},
                    {id = 1039, name = "Mighty Caravan Brutosaur"},
                    {id = 2237, name = "Grizzly Hills Packmaster"},
                }

                local dropdown = _G.CreateFrame("Frame", "RealUIWizardRepairMount", self.content, "UIDropDownMenuTemplate")
                dropdown:SetPoint("TOPLEFT", self.repairMountLabel, "BOTTOMLEFT", -16, -4)

                local selectedMount = 0
                local ownedMounts = {}

                -- Check which repair mounts the player owns
                for _, mount in _G.ipairs(repairMounts) do
                    local name, _, _, _, isUsable, _, _, _, _, _, isCollected = _G.C_MountJournal.GetMountInfoByID(mount.id)
                    if isCollected then
                        ownedMounts[#ownedMounts + 1] = {id = mount.id, name = name or mount.name, isUsable = isUsable}
                    end
                end

                local function GetSelectedName()
                    for _, m in _G.ipairs(ownedMounts) do
                        if m.id == selectedMount then return m.name end
                    end
                    return "None"
                end

                -- X9: start from the stored mount (db.global.qol, account)
                -- when this character still owns it, else from None. The
                -- start is kept as the seed: Complete writes only a pick that
                -- differs from it. A pick made earlier in this run wins. Run on
                -- every show: the dropdown is built once per session, a run's
                -- stageData is new on every Start.
                function dropdown.Reseed()
                    local qol = RealUI.db and RealUI.db.global.qol
                    local storedMount = qol and qol.repairMountID or 0
                    selectedMount = 0
                    for _, m in _G.ipairs(ownedMounts) do
                        if m.id == storedMount then
                            selectedMount = storedMount
                            break
                        end
                    end
                    if RealUI.InstallWizard then
                        local state = RealUI.InstallWizard:GetState()
                        if state.stageData.repairMountSeed == nil then
                            state.stageData.repairMountSeed = selectedMount
                        end
                        if state.stageData.repairMountID then
                            selectedMount = state.stageData.repairMountID
                        end
                    end
                    _G.UIDropDownMenu_SetText(dropdown, GetSelectedName())
                end

                _G.UIDropDownMenu_SetWidth(dropdown, 220)
                dropdown.Reseed()

                _G.UIDropDownMenu_Initialize(dropdown, function(frame, level)
                    local info = _G.UIDropDownMenu_CreateInfo()

                    -- None option
                    info.text = "None"
                    info.value = 0
                    info.checked = (selectedMount == 0)
                    info.func = function()
                        selectedMount = 0
                        _G.UIDropDownMenu_SetText(dropdown, "None")
                        if RealUI.InstallWizard then
                            local state = RealUI.InstallWizard:GetState()
                            state.stageData.repairMountID = 0
                        end
                        _G.CloseDropDownMenus()
                    end
                    _G.UIDropDownMenu_AddButton(info, level)

                    for _, mount in _G.ipairs(ownedMounts) do
                        info = _G.UIDropDownMenu_CreateInfo()
                        info.text = mount.name
                        info.value = mount.id
                        info.checked = (selectedMount == mount.id)
                        info.func = function()
                            selectedMount = mount.id
                            _G.UIDropDownMenu_SetText(dropdown, mount.name)
                            if RealUI.InstallWizard then
                                local state = RealUI.InstallWizard:GetState()
                                state.stageData.repairMountID = mount.id
                            end
                            _G.CloseDropDownMenus()
                        end
                        _G.UIDropDownMenu_AddButton(info, level)
                    end
                end)

                --[[ B121: the dropdown was the last stock widget on this page.

                     Three separate complaints, three separate causes:

                     1. Unskinned. `Skin.UIDropDownMenuTemplate` exists and was
                        never called. It must run AFTER UIDropDownMenu_SetWidth,
                        because the skin picks its right-hand offset from the
                        frame's current width.

                     2. The selected text was centred while the menu entries
                        below it are left-aligned, so the value appeared to jump
                        sideways when the menu opened. The fontstring is
                        `<name>Text`; left-justify it and inset it past the
                        skin's left edge so it lines up with the entries.

                     3. "Tiny dropdown options". `DropDownList1` is a global
                        frame parented to UIParent, so it does NOT inherit the
                        wizard's scale — and the wizard scales itself up to 1.6
                        on HiDPI (GetWizardDisplayScale). The menu rendered at
                        UIParent scale next to a control 60% larger. Match the
                        scale while our menu is open and put it back on hide,
                        since the list is shared with every other dropdown. ]]
                if Skin and Skin.UIDropDownMenuTemplate then
                    Skin.UIDropDownMenuTemplate(dropdown)
                end

                local dropdownText = _G[dropdown:GetName() .. "Text"]
                if dropdownText then
                    dropdownText:SetJustifyH("LEFT")
                    dropdownText:ClearAllPoints()
                    dropdownText:SetPoint("LEFT", dropdown, "LEFT", 24, 2)
                    dropdownText:SetPoint("RIGHT", dropdown, "RIGHT", -24, 2)
                end

                local list = _G.DropDownList1
                if list then
                    local restoreScale = list:GetScale()
                    list:HookScript("OnShow", function(menu)
                        if _G.UIDROPDOWNMENU_OPEN_MENU == dropdown then
                            restoreScale = menu:GetScale()
                            menu:SetScale(InstallUI:GetScale())
                        end
                    end)
                    list:HookScript("OnHide", function(menu)
                        if menu:GetScale() ~= restoreScale then
                            menu:SetScale(restoreScale)
                        end
                    end)
                end

                self.repairMountDropdown = dropdown

                -- Show a note if no repair mounts are owned
                if #ownedMounts == 0 then
                    if not self.noMountText then
                        local noMount = self.content:CreateFontString(nil, "ARTWORK", "GameFontDisable")
                        noMount:SetPoint("TOPLEFT", self.repairMountLabel, "BOTTOMLEFT", 0, -8)
                        noMount:SetText("No repair mounts found in your collection.")
                        self.noMountText = noMount
                    end
                    self.noMountText:Show()
                    dropdown:Hide()
                end
            else
                self.repairMountDropdown.Reseed()
                self.repairMountDropdown:Show()
                if self.noMountText then
                    -- Re-evaluate visibility based on whether dropdown is useful
                    -- (noMountText was only created if no mounts were found)
                    self.noMountText:Show()
                end
            end
        end,
        onHide = function(self)
            if self.repairMountLabel then self.repairMountLabel:Hide() end
            if self.repairMountDropdown then self.repairMountDropdown:Hide() end
            if self.noMountText then self.noMountText:Hide() end
        end
    },
    [RealUI.InstallWizard and RealUI.InstallWizard.STAGE_FINISH or 5] = {
        title = "Installation Complete!",
        text = [[
RealUI has been successfully configured!

You can access RealUI settings at any time by typing:
• /realui - Main configuration
• /real - Quick access
• /realadv - All settings in one window

To reposition UI elements, use Config Mode from the settings menu.

Enjoy your new interface!
]],
        showPrev = true,
        showNext = false,
        showSkip = false
    }
}

-- Update stage display
function InstallUI:UpdateStage(stage)
    local stageInfo = stageContent[stage]

    if not stageInfo then
        return
    end

    -- Hide elements from previous stage
    for stageKey, info in next, stageContent do
        if stageKey ~= stage and info.onHide then
            info.onHide(self)
        end
    end

    -- Check if this is an upgrade
    local isUpgrade = false
    local oldVersion = nil
    if RealUI.InstallWizard then
        local state = RealUI.InstallWizard:GetState()
        isUpgrade = state.isUpgrade
        oldVersion = state.oldVersion
    end

    -- Update title
    local stageTitle = stageInfo.title
    if isUpgrade and stage == 0 then
        stageTitle = "Welcome to RealUI " .. RealUI.verinfo.string .. "!"
    end
    self.title:SetText(stageTitle)

    -- Update text based on upgrade status
    local text = stageInfo.text
    if isUpgrade and stageInfo.upgradeText then
        text = stageInfo.upgradeText
        if oldVersion then
            text = text:gsub("previous version", oldVersion)
        end
    end
    self.stageText:SetText(text)

    -- Call onShow handler if available
    if stageInfo.onShow then
        stageInfo.onShow(self)
    end

    -- Update progress over the stages this run shows (X9)
    local shownStages = RealUI.InstallWizard and RealUI.InstallWizard:GetShownStages() or {}
    local totalStages = #shownStages
    local stageIndex = 1
    for i, s in _G.ipairs(shownStages) do
        if s == stage then
            stageIndex = i
            break
        end
    end
    self.progressText:SetFormattedText("Step %d of %d", stageIndex, totalStages)

    -- Update button visibility
    self.prevButton:SetShown(stageInfo.showPrev)
    self.nextButton:SetShown(stageInfo.showNext)
    self.skipButton:SetShown(stageInfo.showSkip)

    -- Update next button text for final stage
    local finishStage = RealUI.InstallWizard and RealUI.InstallWizard.STAGE_FINISH or 5
    if stage == finishStage then
        self.nextButton:SetText("Finish")
        self.nextButton:SetShown(true)
        self.nextButton:SetScript("OnClick", function()
            if RealUI.InstallWizard then
                RealUI.InstallWizard:Complete()
            end
        end)
    else
        self.nextButton:SetText("Next")
        self.nextButton:SetScript("OnClick", function()
            if RealUI.InstallWizard then
                -- Call onAdvance before advancing to the next stage
                local currentStage = RealUI.InstallWizard:GetCurrentStage()
                local currentInfo = stageContent[currentStage]
                if currentInfo and currentInfo.onAdvance then
                    currentInfo.onAdvance()
                end
                RealUI.InstallWizard:NextStage()
            end
        end)
    end

    -- canAdvance support: if the stage content has a canAdvance callback,
    -- call it and enable/disable the Next button accordingly.
    -- Stages without canAdvance default to enabled.
    if stageInfo.canAdvance then
        self.nextButton:SetEnabled(stageInfo.canAdvance())
    else
        self.nextButton:SetEnabled(true)
    end
end

-- Show installation UI
function InstallUI:Show()
    _G.FrameUtil.RegisterFrameForEvents(self, {
        "PLAYER_REGEN_DISABLED",
        "UI_SCALE_CHANGED",
        "DISPLAY_SIZE_CHANGED",
    })

    self:SetScale(GetWizardDisplayScale())

    local stage = RealUI.InstallWizard and RealUI.InstallWizard:GetCurrentStage() or 0
    self:UpdateStage(stage)

    _G.getmetatable(self).__index.Show(self)
end

-- Hide installation UI
function InstallUI:Hide()
    _G.FrameUtil.UnregisterFrameForEvents(self, {
        "PLAYER_REGEN_DISABLED",
        "UI_SCALE_CHANGED",
        "DISPLAY_SIZE_CHANGED",
    })
    _G.getmetatable(self).__index.Hide(self)
end

-- Event handler
InstallUI:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_REGEN_DISABLED" then
        -- Hide during combat
        self:Hide()
    elseif event == "UI_SCALE_CHANGED" or event == "DISPLAY_SIZE_CHANGED" then
        self:SetScale(GetWizardDisplayScale())
    end
end)

-- Initialize UI styling
function InstallUI:InitializeStyle()
    -- Apply RealUI styling if available
    if RealUI.Skins then
        RealUI.Skins:Reskin(self)
        RealUI.Skins:Reskin(self.prevButton)
        RealUI.Skins:Reskin(self.nextButton)
        RealUI.Skins:Reskin(self.skipButton)
        RealUI.Skins:Reskin(self.closeButton)
    end
end
