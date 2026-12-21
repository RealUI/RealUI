local ADDON_NAME, private = ...
local options = {}
private.options = options

-- Lua Globals --
-- luacheck: globals next tonumber max min

-- Libs --
local ACR = _G.LibStub("AceConfigRegistry-3.0")
local ACD = _G.LibStub("AceConfigDialog-3.0")
local Aurora = _G.Aurora
local Base = Aurora.Base
local Skin = Aurora.Skin
local Color = Aurora.Color

local fa = _G.LibStub("LibIconFonts-1.0"):GetIconFont("FontAwesome-4.7")
fa.path = _G.LibStub("LibSharedMedia-3.0"):Fetch("font", "Font Awesome")

-- RealUI --
local RealUI = _G.RealUI
local L = RealUI.L
local Scale = RealUI.Scale
--local round = RealUI.Round

local FramePoint = RealUI:GetModule("FramePoint")

local _, MOD_NAME = _G.strsplit("_", ADDON_NAME)
local initialized = false
local isHuDShown = false

local debug = RealUI.GetDebug(MOD_NAME)
private.debug = debug

_G.hooksecurefunc(_G.ZoneAbilityFrame, "Hide", function(dialog)
    if dialog._show then
        dialog:Show()
    end
end)

-- Prompt for /reload if any setting changed this session that can't apply
-- live (see RealUI.NeedsReload / RealUI:FlagReloadPending in RealUI/Core.lua).
-- NOTE: AceConfigDialog:Close() is NOT called when the user clicks the
-- window's own close button or presses Escape -- AceGUI's Frame widget
-- hides itself directly and fires its internal "OnClose" callback instead
-- (see AceGUIContainer-Frame.lua: frame:SetScript("OnHide", Frame_OnClose)).
-- The underlying Blizzard frame's OnHide is the one event that fires no
-- matter how the window closes, so hook that instead. The frame object is
-- recycled from AceGUI's shared widget pool on each open/close, so re-hook
-- (idempotently, via a weak-keyed set) every time we open a dialog.
local reloadPromptHookedFrames = setmetatable({}, { __mode = "k" })
local function HookReloadPromptOnClose(appName)
    local widget = ACD.OpenFrames[appName]
    if not widget or not widget.frame or reloadPromptHookedFrames[widget.frame] then return end
    reloadPromptHookedFrames[widget.frame] = true
    widget.frame:HookScript("OnHide", function()
        if RealUI:ConsumeReloadPending() then
            RealUI:ReloadUIDialog()
        end
    end)
end

function RealUI:ToggleGridTestMode(show)
    if not _G.Grid2Options then
        _G.C_AddOns.LoadAddOn("Grid2Options")
    end
    if not _G.Grid2Options then return end
    if not _G.Grid2 then
        _G.C_AddOns.LoadAddOn("Grid2")
    end
    if not _G.Grid2 then return end

    local theme = _G.Grid2Options.editedTheme
    local layouts, layoutName, maxPlayers = theme.layout.layouts

    maxPlayers = "20"
    layoutName = layouts["raid"]
    local enabled = (not _G.Grid2.testMaxPlayers) or (theme.index~=_G.Grid2.testThemeIndex or layoutName~=_G.Grid2Layout.testLayoutName or maxPlayers~=_G.Grid2.testMaxPlayers)


    if show then
        if not _G.RealUIGridConfiguring then
            _G.RealUIGridConfiguring = _G.Grid2Layout:SetTestMode( enabled, theme.index, layoutName, maxPlayers)
        end
    else
            _G.RealUIGridConfiguring = _G.Grid2Layout:SetTestMode()
    end

    return _G.RealUIGridConfiguring
end

-- Tracker alpha / CombatFader hold found on entering HuD test mode.
local trackerTestHold

function RealUI:HuDTestMode(isConfigMode)
    FramePoint:ToggleAll(not isConfigMode)

    RealUI:ToggleGridTestMode(isConfigMode)

    -- Built-in raid frames: placeholder cells while positioning (solo, no Grid2)
    local UnitFrames = RealUI:GetModule("UnitFrames", true)
    if UnitFrames and UnitFrames.ToggleRaidTestMode then
        UnitFrames:ToggleRaidTestMode(isConfigMode)
    end

    -- Module ToggleConfigMode calls route through FramePoint:ToggleAll
    -- above (the old configModeModules table was never populated)

    --[[ Objective tracker: faded, not hidden. SetShown from RealUI ran the
         tracker's OnShow/OnHide (managed-container layout, UpdateHeight)
         under RealUI taint (tracker taint doctrine R3). SetAlpha runs no
         Blizzard layout; CombatFader is told to leave the alpha alone
         meanwhile, as RealUI_Tracker's instance fade does (Context.lua). ]]
    local tracker = _G.ObjectiveTrackerFrame
    local CombatFader = RealUI:GetModule("CombatFader", true)
    if isConfigMode and not trackerTestHold then
        local alpha = tracker:GetAlpha()
        trackerTestHold = {
            alpha = RealUI.isSecret(alpha) and 1 or alpha,
            faderHeld = CombatFader and CombatFader.IsFrameHidden and CombatFader:IsFrameHidden(tracker),
        }
        if CombatFader and CombatFader.SetFrameHidden then
            CombatFader:SetFrameHidden(tracker, true)
        end
        tracker:SetAlpha(0)
    elseif not isConfigMode and trackerTestHold then
        tracker:SetAlpha(trackerTestHold.alpha)
        -- Release CombatFader only if test mode took the hold (RealUI_Tracker's
        -- instance fade may hold it too).
        if not trackerTestHold.faderHeld and CombatFader and CombatFader.SetFrameHidden then
            CombatFader:SetFrameHidden(tracker, false)
        end
        trackerTestHold = nil
    end

    -- Arena/Boss Frames
    RealUI:DemoUnitGroup("Arena", isConfigMode)
    RealUI:DemoUnitGroup("Boss", isConfigMode)
    -- layout-blueprint 4.3: a box per boss and arena frame, the boss boxes
    -- with their cast bar's box (plain textures on the frames).
    if UnitFrames and UnitFrames.ToggleBossColumnPreview then
        UnitFrames:ToggleBossColumnPreview(isConfigMode)
    end
    -- RealUI_Auras' row boxes (aura-setup-review phase 4); that addon draws
    -- them, this only asks.
    local Auras = _G.RealUI_Auras
    if Auras and Auras.Rows and Auras.Rows.SetPreview then
        Auras.Rows.SetPreview(isConfigMode)
    end

    -- Spell Alerts
    local sAlert = {
        id = 17941,
        texture = [[TEXTURES\SPELLACTIVATIONOVERLAYS\NIGHTFALL]],
        positions = "Left + Right (Flipped)",
        scale = 1,
        r = 255, g = 255, b = 255,
    }
    if isConfigMode then
        _G.SpellActivationOverlayFrame:ShowAllOverlays(_G.SpellActivationOverlayFrame, sAlert.id, sAlert.texture, sAlert.positions, sAlert.scale, sAlert.r, sAlert.g, sAlert.b);
    else
        _G.SpellActivationOverlayFrame:HideOverlays(_G.SpellActivationOverlayFrame, sAlert.id);
    end

    -- Extra Action Button (none on WoW Forever: Camelot's
    -- IsExtraActionButtonDisabled returns true since 70450)
    local EABFrame = _G.ExtraActionBarFrame
    local ActionButtonUtil = _G.ActionButtonUtil
    local eabDisabled = ActionButtonUtil and ActionButtonUtil.IsExtraActionButtonDisabled
        and ActionButtonUtil.IsExtraActionButtonDisabled()
    if not eabDisabled and not _G.C_ActionBar.HasExtraActionBar() then
        if isConfigMode then
            EABFrame.button:Show()
            EABFrame:Show()
            EABFrame.outro:Stop()
            EABFrame.intro:Play()
            if not EABFrame.button.icon:GetTexture() then
                EABFrame.button.icon:SetTexture([[Interface\ICONS\ABILITY_SEAL]])
                EABFrame.button.icon:Show()
            end
        else
            EABFrame:Hide()
            EABFrame.button:Hide()
            EABFrame.intro:Stop()
            EABFrame.outro:Play()
        end
    end

    -- Zone Ability Button
    local ZAFFrame = _G.ZoneAbilityFrame
    local zoneAbilities = _G.C_ZoneAbility.GetActiveAbilities()
    for spellButton in ZAFFrame.SpellButtonContainer:EnumerateActive() do
        if spellButton then
            if isConfigMode then
                spellButton:Disable()
                spellButton.Icon:SetTexture([[Interface\ICONS\ABILITY_SEAL]])
            else
                spellButton:Enable()
            end
        end
    end

    if #zoneAbilities == 0 then
        ZAFFrame:SetShown(isConfigMode)
    end

    self.isConfigMode = isConfigMode
end

_G.StaticPopupDialogs["RUI_ChangeHuDSize"] = {
    text = L["HuD_AlertHuDChangeSize"],
    button1 = _G.OKAY,
    OnAccept = function()
        RealUI:ReloadUIDialog()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    notClosableByLogout = false,
}

local width, height = 65, 50
local hudConfig, hudToggle do
    -- The HuD Config bar
    hudConfig = _G.CreateFrame("Frame", "RealUIHuDConfig", _G.UIParent)
    Scale.Point(hudConfig, "BOTTOM", _G.UIParent, "TOP", 0, 1)
    -- The bar can be implicitly protected (something protected ends up
    -- anchored to it), so moving it in combat is blocked (ADDON_ACTION_BLOCKED
    -- on ClearAllPoints when combat began mid-slide or on the combat close).
    -- Move now when allowed, otherwise once combat ends.
    local pendingShown
    local function PlaceHuDConfig(shown)
        if _G.InCombatLockdown() and hudConfig:IsProtected() then
            pendingShown = shown
            hudConfig:RegisterEvent("PLAYER_REGEN_ENABLED")
            -- SetAlpha is not protected: a closing bar vanishes now, and
            -- moves off screen once combat ends.
            if not shown then hudConfig:SetAlpha(0) end
            return
        end
        pendingShown = nil
        hudConfig:SetAlpha(1)
        hudConfig:ClearAllPoints()
        if shown then
            Scale.Point(hudConfig, "TOP", _G.UIParent, "TOP", 0, 0)
        else
            Scale.Point(hudConfig, "BOTTOM", _G.UIParent, "TOP", 0, 1)
        end
    end

    hudConfig:SetScript("OnEvent", function(dialog, event, ...)
        if event == "PLAYER_REGEN_DISABLED" then
            hudToggle(true)
        elseif event == "PLAYER_REGEN_ENABLED" then
            hudConfig:UnregisterEvent("PLAYER_REGEN_ENABLED")
            if pendingShown ~= nil then
                PlaceHuDConfig(pendingShown)
            end
        end
    end)

    local slideAnim = hudConfig:CreateAnimationGroup()
    slideAnim:SetScript("OnFinished", function(dialog)
        local _, y = dialog.slide:GetOffset()
        PlaceHuDConfig(y < 0)
    end)
    hudConfig.slideAnim = slideAnim

    local slide = slideAnim:CreateAnimation("Translation")
    slide:SetDuration(1)
    slide:SetSmoothing("OUT")
    slideAnim.slide = slide

    -- Highlight frame
    local highlight = _G.CreateFrame("Frame", "RealUIHuDConfigHighlight", hudConfig) -- was "RealUIHuDConfig", which overwrote the bar's own global
    Base.SetBackdrop(highlight, Color.highlight)
    highlight:Hide()
    hudConfig.highlight = highlight

    local hlAnim = highlight:CreateAnimationGroup()
    highlight.hlAnim = hlAnim
    local hl = hlAnim:CreateAnimation("Translation")
    hl:SetDuration(0.2)
    hl:SetSmoothing("OUT")
    hlAnim.hl = hl

    local CloseHuDWindow = function()
        -- hide highlight
        highlight:Hide()
        highlight.hover = nil
        highlight.clicked = nil

        ACD:Close("HuD")
    end
    private.CloseHuDWindow = CloseHuDWindow
    hudToggle = function(skipAnim)
        if isHuDShown then
            CloseHuDWindow()

            -- slide out
            if skipAnim then
                PlaceHuDConfig(false)
            else
                slide:SetOffset(0, Scale.Value(height))
                slideAnim:Play()
            end
            RealUI:HuDTestMode(false)
            hudConfig:UnregisterEvent("PLAYER_REGEN_DISABLED")
            isHuDShown = false
        else
            -- slide in
            if skipAnim then
                PlaceHuDConfig(true)
            else
                slide:SetOffset(0, Scale.Value(-height))
                slideAnim:Play()
            end
            hudConfig:RegisterEvent("PLAYER_REGEN_DISABLED")
            isHuDShown = true
        end
    end

    Skin.FrameTypeFrame(hudConfig)
    Scale.Point(_G.RealUIUINotifications, "TOP", hudConfig, "BOTTOM")
    RealUI.RegisterModdedFrame(hudConfig)
end

local tabs = {}
local function InitializeOptions()
    debug("InitializeOptions", options.RealUI, options.HuD)
    if not (options.RealUI and options.HuD) then
        -- Not sure how people are getting this....
        return _G.print("Options initialization failed. Please notify the developer.")
    end
    local slideAnim = hudConfig.slideAnim
    local highlight = hudConfig.highlight
    local hlAnim = highlight.hlAnim
    local hl = hlAnim.hl

    ACR:RegisterOptionsTable("RealUI", options.RealUI)
    ACD:SetDefaultSize("RealUI", 800, 600)

    ACR:RegisterOptionsTable("HuD", options.HuD)
    ACD:SetDefaultSize("HuD", 620, 480)
    initialized = true

    -- Buttons: one per HuD tab, in `order`, with close (order -1) last.
    -- Collected, then sorted. The old way inserted each at `order + 2` while
    -- `next` walked the keys in hash order; in Lua 5.1 an insert past the end
    -- leaves a hole, and the result depended on the hash order. Adding the
    -- Auras tab (4.3.0) changed that order and left nil tabs in the list
    -- (aura-setup-review, task 4.5 note). A tab that is not built (no class
    -- resource, an addon not loaded) leaves a gap in the orders, which is
    -- fine now.
    for slug, tab in next, options.HuD.args do
        debug("init tabs", slug, tab.order)
        tabs[#tabs + 1] = {
            slug = slug,
            name = tab.name,
            icon = tab.icon,
            order = tab.order,
            onclick = tab.order == -1 and function(dialog, ...)
                debug("OnClick", dialog.slug, ...)
                highlight:Hide()
                hudToggle()
            end or nil,
        }
    end
    _G.table.sort(tabs, function(a, b)
        local aClose, bClose = a.order == -1, b.order == -1
        if aClose ~= bClose then return bClose end -- close goes last
        if a.order ~= b.order then return a.order < b.order end
        return a.slug < b.slug -- equal orders: a fixed order all the same
    end)
    local function tabOnClick(dialog, ...)
        debug("OnClick", dialog.slug, ...)
        if highlight.clicked and tabs[highlight.clicked].frame then
            tabs[highlight.clicked].frame:Hide()
        end
        local widget = ACD.OpenFrames["HuD"]
        if widget and highlight.clicked == dialog.ID then
            highlight.clicked = nil
            Scale.Point(widget.titlebg, "TOP", 0, 12)
            ACD:Close("HuD")
        else
            highlight.clicked = dialog.ID
            ACD:Open("HuD", dialog.slug)
            HookReloadPromptOnClose("HuD")
            widget = ACD.OpenFrames["HuD"]
            widget:ClearAllPoints()
            Scale.Point(widget, "TOP", hudConfig, "BOTTOM")
            widget:SetTitle(dialog.text:GetText())
            Scale.Point(widget.titlebg, "TOP", 0, 0)
            -- the position will get reset via SetStatusTable, so we need to set our new positions there too.
            local status = widget.status or widget.localstatus
            status.top = widget.frame:GetTop()
            status.left = widget.frame:GetLeft()
        end
    end
    local prevFrame
    debug("size", width, height)
    for i = 1, #tabs do
        local tab = tabs[i]
        debug("iter tabs", i, tab.slug)
        hudConfig[tab.slug] = _G.CreateFrame("Button", "$parentBtn"..i, hudConfig)
        local btn = hudConfig[tab.slug]
        btn.ID = i
        btn.slug = tab.slug
        Scale.Size(btn, width, height)
        btn:SetScript("OnEnter", function(dialog, ...)
            if slideAnim:IsPlaying() then return end
            debug("OnEnter", tab.slug)
            if highlight:IsShown() then
                debug(highlight.hover, highlight.clicked)
                if not highlight.hover then
                    -- No known start (a click landed while slideAnim ran, and
                    -- OnEnter bails then): snap instead of sliding from nil.
                    highlight.hover = i
                    highlight:SetAllPoints(dialog)
                elseif highlight.hover ~= dialog.ID then
                    hl:SetOffset(Scale.Value(width) * (dialog.ID - highlight.hover), 0)
                    hlAnim:SetScript("OnFinished", function(anim)
                        highlight.hover = i
                        highlight:SetAllPoints(dialog)
                    end)
                    hlAnim:Play()
                elseif hlAnim:IsPlaying() then
                    debug("Stop Playing")
                    hlAnim:Stop()
                end
            else
                highlight.hover = i
                highlight:SetAllPoints(dialog)
                highlight:Show()
            end
        end)
        btn:SetScript("OnLeave", function(dialog, ...)
            if hudConfig:IsMouseOver() then return end
            debug("OnLeave hudConfig", ...)
            if highlight.clicked then
                debug(highlight.hover, highlight.clicked)
                if not highlight.hover then
                    -- Same nil start as OnEnter: snap back to the clicked tab.
                    highlight.hover = highlight.clicked
                    highlight:SetAllPoints(tabs[highlight.clicked].button)
                elseif highlight.hover ~= highlight.clicked then
                    hl:SetOffset(Scale.Value(width) * (highlight.clicked - highlight.hover), 0)
                    hlAnim:SetScript("OnFinished", function(anim)
                        highlight.hover = highlight.clicked
                        highlight:SetAllPoints(tabs[highlight.clicked].button)
                    end)
                    hlAnim:Play()
                elseif hlAnim:IsPlaying() then
                    debug("Stop Playing")
                    hlAnim:Stop()
                end
            else
                highlight:Hide()
            end
        end)

        if i == 1 then
            Scale.Point(btn, "TOPLEFT")
            -- Plain checkbox. It used to inherit SecureActionButtonTemplate too,
            -- for nothing (no action attributes; OnClick is replaced below),
            -- which made the whole HuD config bar implicitly protected: moving
            -- it in combat was ADDON_ACTION_BLOCKED (found with
            -- /realdev protectedby, 2026-09-26).
            local check = _G.CreateFrame("CheckButton", nil, btn, "UICheckButtonTemplate")

            Skin.UICheckButtonTemplate(check)
            Scale.Point(check, "CENTER", 0, 10)
            check:SetHitRectInsets(-10, -10, -1, -21)

            check:SetScript("OnClick", function(dialog)
                RealUI:HuDTestMode(dialog:GetChecked())
            end)
        else
            Scale.Point(btn, "TOPLEFT", prevFrame, "TOPRIGHT")
            btn:SetScript("OnClick", tab.onclick or tabOnClick)

            local icon = btn:CreateFontString(nil, "ARTWORK")
            icon:SetFont(fa.path, 40)
            icon:SetText(fa[tab.icon])
            Scale.Point(icon, "TOPLEFT", 0, 0)
            Scale.Point(icon, "BOTTOMRIGHT", 0, 20)
        end

        local text = btn:CreateFontString(nil, "ARTWORK")
        text:SetFontObject(_G.Game16Font)
        text:SetSpacing(-1)
        text:SetText(tab.name)
        Scale.Point(text, "TOPLEFT", btn, "BOTTOMLEFT", 0, 23)
        Scale.Point(text, "BOTTOMRIGHT", 0, 0)
        btn.text = text

        tab.button = btn
        prevFrame = btn
    end
    hudConfig.tabs = tabs
    Scale.Size(hudConfig, #tabs * width, height)
end

-- Named config pages: name -> the app and group path that hold the page today.
-- Callers say `RealUI.LoadConfig("minimap")` and never a path, so a page that
-- moves changes one line here (realui-settings-pass, design K4).
-- `optional` says why a page may be missing on a character; the one-home test
-- (/realdev onehome) fails on any other name that does not resolve.
local configTargets = {
    -- HuD config bar
    other            = { app = "HuD", "other" },
    actionbarsLayout = { app = "HuD", "other", "actionbars" },
    unitframes       = { app = "HuD", "unitframes" },
    castbars         = { app = "HuD", "castbars" },
    classresource    = { app = "HuD", "classresource", optional = "the class has no resource display" },
    nameplates       = { app = "HuD", "nameplates", optional = "RealUI_Nameplates is off" },
    auras            = { app = "HuD", "auras", optional = "RealUI_Auras is off" },
    actionbars       = { app = "HuD", "actionbars", optional = "RealUI_ActionBars is off or standing down" },

    -- Advanced window
    core             = { app = "RealUI", "core" },
    infobar          = { app = "RealUI", "core", "infobar" },
    components       = { app = "RealUI", "core", "components" },
    combatText       = { app = "RealUI", "combatText" },
    inventory        = { app = "RealUI", "inventory" },
    skins            = { app = "RealUI", "skins" },
    display          = { app = "RealUI", "display" },
    tooltips         = { app = "RealUI", "tooltips" },
    uiTweaks         = { app = "RealUI", "uiTweaks" },
    altPowerBar      = { app = "RealUI", "uiTweaks", "altPowerBar" },
    cooldown         = { app = "RealUI", "uiTweaks", "cooldown" },
    eventNotify      = { app = "RealUI", "uiTweaks", "eventNotify" },
    minimap          = { app = "RealUI", "uiTweaks", "minimap" },
    mirrorBar        = { app = "RealUI", "uiTweaks", "mirrorBar" },
    profiles         = { app = "RealUI", "profiles" },
    systems          = { app = "RealUI", "systems" },
    tracker          = { app = "RealUI", "tracker", optional = "RealUI_Tracker is off, or adds its page one frame after the config loads" },
}
RealUI.ConfigTargets = configTargets

-- `app` is "HuD" or "RealUI" followed by a group path, or a name from
-- configTargets on its own.
function RealUI.ToggleConfig(app, ...)
    debug("Toggle", app, ...)
    if not initialized then InitializeOptions() end

    local target = configTargets[app]
    if target then
        return RealUI.ToggleConfig(target.app, _G.unpack(target))
    end

    if ACD.OpenFrames[app] then
        ACD:Close(app)
    elseif app == "HuD" then
        if not isHuDShown then
            hudToggle(...)
        end

        if ... then
            debug("Highlight", #tabs, ...)
            for i = 1, #tabs do
                local tab = tabs[i]
                if tab.slug == ... then
                    tab.button:GetScript("OnClick")(tab.button)
                    hudConfig.highlight.hover = i
                    hudConfig.highlight:SetAllPoints(tab.button)
                    hudConfig.highlight:Show()
                end
            end

            ACD:Open(app, ...)
            HookReloadPromptOnClose(app)
            ACD:SelectGroup(app, ...)
        end
    else
        ACD:Open(app)
        HookReloadPromptOnClose(app)
        if not RealUI:IsFrameSkinned(ACD.OpenFrames[app]) then
            RealUI:RegisterSkinnedFrame(ACD.OpenFrames[app].frame, Color.frame)
            RealUI:RegisterSkinnedFrame(ACD.OpenFrames[app].frame:GetChildren(), Color.button)
        end

        if ... then
            ACD:SelectGroup(app, ...)
        end
    end
end

function private.ValidateOffset(value, ...)
    local val = tonumber(value)
    local vmin, vmax = -5000, 5000
    if ... then vmin, vmax = ... end
    if val == nil then val = 0 end
    val = max(val, vmin)
    val = min(val, vmax)
    return val
end
