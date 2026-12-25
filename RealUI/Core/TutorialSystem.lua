local _, private = ...

-- Lua Globals --
-- luacheck: globals ipairs tinsert

-- Libs --
local Skin = _G.Aurora.Skin

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L

--[[ The tutorial window: five steps with Back, Next and Close, opened by
     /tutorial, and by itself once per account: at the first login after the
     install wizard's first run (InstallWizard:Complete). /tutorial help shows
     one page of commands in the same window. ]]--
local TutorialSystem = {}
RealUI.TutorialSystem = TutorialSystem

local TEXT_WIDTH, MARGIN = 440, 20

local steps = {
    { L["Tutorial_Welcome"], L["Tutorial_WelcomeText"] },
    { L["Tutorial_Interface"], L["Tutorial_InterfaceText"] },
    { L["Tutorial_Layouts"], L["Tutorial_LayoutsText"]:format(L["Layout_DPSTank"], L["Layout_Healing"]) },
    { L["Tutorial_Components"], L["Tutorial_ComponentsText"] },
    { L["Tutorial_Finish"], L["Tutorial_FinishText"]:format(L["HuD_ShowElements"]) },
}
local help = { L["Tutorial_Help"], L["Tutorial_HelpText"] }

local window

-- `step` is a number, or nil for the help page
local function ShowPage(step)
    local page = step and steps[step] or help
    window.step = step
    window.title:SetText(page[1])
    window.text:SetText(page[2])
    window.page:SetText(step and _G.PAGE_NUMBER_WITH_MAX:format(step, #steps) or "")
    window.back:SetShown(step ~= nil)
    window.next:SetShown(step ~= nil)
    window.back:SetEnabled(step ~= nil and step > 1)
    window.next:SetEnabled(step ~= nil and step < #steps)
end

local function CreateButton(text, onClick)
    local button = _G.CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    Skin.UIPanelButtonTemplate(button)
    button:SetSize(100, 24)
    button:SetText(text)
    button:SetScript("OnClick", onClick)
    return button
end

local function CreateWindow()
    window = _G.CreateFrame("Frame", "RealUITutorial", _G.UIParent)
    window:Hide()
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:EnableMouse(true)
    Skin.FrameTypeFrame(window)
    RealUI.MakeFrameDraggable(window)
    tinsert(_G.UISpecialFrames, "RealUITutorial") -- Escape closes it

    window.title = window:CreateFontString(nil, "ARTWORK", "Fancy16Font")
    window.title:SetPoint("TOP", 0, -MARGIN)

    window.text = window:CreateFontString(nil, "ARTWORK", "SystemFont_Shadow_Med1")
    window.text:SetPoint("TOPLEFT", MARGIN, -MARGIN - 32)
    window.text:SetWidth(TEXT_WIDTH)
    window.text:SetJustifyH("LEFT")
    window.text:SetSpacing(4)

    window.back = CreateButton(_G.BACK, function() ShowPage(window.step - 1) end)
    window.back:SetPoint("BOTTOMLEFT", MARGIN, 14)
    window.next = CreateButton(_G.NEXT, function() ShowPage(window.step + 1) end)
    window.next:SetPoint("LEFT", window.back, "RIGHT", 8, 0)
    window.close = CreateButton(_G.CLOSE, function() window:Hide() end)
    window.close:SetPoint("BOTTOMRIGHT", -MARGIN, 14)

    window.page = window:CreateFontString(nil, "ARTWORK", "SystemFont_Shadow_Med1")
    window.page:SetPoint("LEFT", window.next, "RIGHT", 8, 0)
    window.page:SetPoint("RIGHT", window.close, "LEFT", -8, 0)

    -- As high as the longest page, so the buttons stay under the cursor.
    window.text:SetText(help[2])
    local height = window.text:GetStringHeight()
    for _, page in ipairs(steps) do
        window.text:SetText(page[2])
        height = _G.max(height, window.text:GetStringHeight())
    end
    window:SetSize(TEXT_WIDTH + MARGIN * 2, height + 122)
end

function TutorialSystem:Open(showHelp)
    if not window then
        CreateWindow()
    end
    ShowPage(not showHelp and 1 or nil)
    window:Show()
end

-- `offer` and not `stage`: 4.4.x shares the saved settings, and its old tour
-- starts from `stage`.
local loginFrame = _G.CreateFrame("Frame")
loginFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
loginFrame:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    if not RealUI.db.global.tutorial.offer then return end
    _G.C_Timer.After(3, function()
        -- Another character's own wizard, or a fight: at a later login
        if RealUI.db.char.init.installStage ~= -1 or _G.InCombatLockdown() then return end
        RealUI.db.global.tutorial.offer = nil
        TutorialSystem:Open()
    end)
end)
