local _, private = ...
local Aurora = _G.Aurora
local RealUI = private.RealUI

local function IsNewMarkerDismissed()
    return type(_G.RealUI_Storage) == "table" and _G.RealUI_Storage.gameMenuNewDismissed == true
end

local function SetNewMarkerDismissed()
    if type(_G.RealUI_Storage) ~= "table" then
        _G.RealUI_Storage = {}
    end
    _G.RealUI_Storage.gameMenuNewDismissed = true
end

local function GetRealUIMenuLabel()
    local L = RealUI and RealUI.L
    if L and L["Start_Config"] then
        return L["Start_Config"]
    end
    return "RealUI"
end

local function AddRealUIButton(menu)
    if not menu or not menu.buttonPool or not menu.AddButton then return end

    local label = GetRealUIMenuLabel()

    -- Avoid duplicates in case another addon/hook runs too.
    for button in menu.buttonPool:EnumerateActive() do
        if button.GetText and button:GetText() == label then
            return
        end
    end

    local button = menu:AddButton(label, function()
        -- B278: HideUIPanel from addon code is refused in combat ("Interface
        -- action failed"), and the HuD config closes itself in combat anyway.
        if _G.InCombatLockdown() then
            _G.print("|cff0099ffRealUI|r: " .. (_G.ERR_NOT_IN_COMBAT or "You can't do that while in combat"))
            return
        end
        SetNewMarkerDismissed()
        if menu.RealUINewFeatureLabel then
            menu.RealUINewFeatureLabel:Hide()
        end
        if _G.PlaySound and _G.SOUNDKIT then
            _G.PlaySound(_G.SOUNDKIT.IG_MAINMENU_OPTION)
        end
        _G.HideUIPanel(menu)
        if RealUI and RealUI.LoadConfig then
            RealUI.LoadConfig("HuD")
        end
    end)

    if button and not menu.RealUINewFeatureLabel then
        menu.RealUINewFeatureLabel = _G.CreateFrame("Frame", nil, button, "NewFeatureLabelTemplate")
        menu.RealUINewFeatureLabel:SetScale(0.8)
        if menu.RealUINewFeatureLabel.EnableMouse then
            menu.RealUINewFeatureLabel:EnableMouse(false)
        end
    end

    if button and menu.RealUINewFeatureLabel then
        menu.RealUINewFeatureLabel:SetParent(button)
        if button.GetFrameLevel and menu.RealUINewFeatureLabel.SetFrameLevel then
            menu.RealUINewFeatureLabel:SetFrameLevel((button:GetFrameLevel() or 0) + 10)
        end
        menu.RealUINewFeatureLabel:ClearAllPoints()
        local fs = button.GetFontString and button:GetFontString() or nil
        if fs then
            menu.RealUINewFeatureLabel:SetPoint("RIGHT", fs, "LEFT", -20, 10)
        else
            menu.RealUINewFeatureLabel:SetPoint("LEFT", button, "LEFT", 20, 10)
        end

        if IsNewMarkerDismissed() then
            menu.RealUINewFeatureLabel:Hide()
        else
            menu.RealUINewFeatureLabel:Show()
        end
    end

    if Aurora and Aurora.Hook and Aurora.Hook.GameMenuInitButtons then
        Aurora.Hook.GameMenuInitButtons(menu)
    end
end

local function HookGameMenu()
    if not _G.GameMenuFrame then return end
    local frame = _G.GameMenuFrame

    if frame.InitButtons then
        _G.hooksecurefunc(frame, "InitButtons", function() AddRealUIButton(frame) end)
    end
end

if _G.GameMenuFrame then
    HookGameMenu()
else
    local init = _G.CreateFrame("Frame")
    init:RegisterEvent("ADDON_LOADED")
    init:SetScript("OnEvent", function(self, _, addonName)
        if addonName == "Blizzard_GameMenu" and _G.GameMenuFrame then
            HookGameMenu()
            self:UnregisterEvent("ADDON_LOADED")
        end
    end)
end

--[[ RealUI's entry in Blizzard's Settings > AddOns, there from login (B372,
     SP-D3). RealUI_Config loads on demand, so the entry is a small page with
     a button; LoadConfig loads it, and refuses in combat with a notice. ]]--
do
    local page = _G.CreateFrame("Frame")
    page:Hide()
    local title = page:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetPoint("TOPRIGHT", -16, -16)
    title:SetJustifyH("LEFT")
    title:SetText("RealUI")
    local text = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    -- as wide as the page, so that a long line wraps
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    text:SetPoint("TOPRIGHT", title, "BOTTOMRIGHT", 0, -8)
    text:SetJustifyH("LEFT")
    text:SetText("RealUI's settings have a window of their own. /realadv opens it too, /realui the bar at the top of the screen.")

    local button = _G.CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    button:SetSize(200, 24)
    button:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -12)
    button:SetText("Open RealUI's settings")
    button:SetScript("OnClick", function()
        RealUI.LoadConfig("overview")
    end)
    Aurora.Skin.UIPanelButtonTemplate(button)

    _G.Settings.RegisterAddOnCategory(_G.Settings.RegisterCanvasLayoutCategory(page, "RealUI"))
end
