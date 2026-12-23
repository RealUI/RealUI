local ADDON_NAME, private = ...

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

-- Every page is a group in this one table, the AceConfig app "RealUI"
-- (realui-settings-pass phase 4). ConfigBar.lua, Advanced.lua and
-- SystemsConfig.lua add theirs; `pages` below orders them.
local APP = "RealUI"
local options = {
    RealUI = {
        name = "|cffffffffRealUI|r "..RealUI:GetVerString(true),
        type = "group",
        args = {},
    },
}
private.options = options

-- The pages in the order of the tree. `icon` (a FontAwesome name) gives the
-- page a button on the HuD config bar, in the same order. A `heading` is a
-- greyed line in the tree. A page that is not built (a class without a
-- resource display) is left out of both.
-- `scope` is who the page's settings are saved for, its first line; %s is the
-- layout. The suite addons' pages without one bring their own line, which
-- their own windows show too.
local pages = {
    { key = "overview", scope = L["Scope_Overview"] },
    { heading = L["Pages_AroundCharacter"] },
    { key = "other", icon = "sliders", scope = L["Scope_HuD"] },
    { key = "unitframes", icon = "th", scope = L["Scope_LayoutMixed"] },
    { key = "castbars", icon = "bolt", scope = L["Scope_Layout"] },
    { key = "classresource", icon = "cogs", scope = L["Scope_Class"] },
    { key = "actionbars", icon = "keyboard-o" },
    { key = "auras", icon = "magic" },
    { key = "nameplates", icon = "crosshairs" },
    { heading = L["Pages_RestOfScreen"] },
    { key = "infobar", scope = L["Scope_Layout"] },
    { key = "minimap", scope = L["Scope_Minimap"] },
    { key = "inventory", scope = L["Scope_Inventory"] },
    { key = "tooltips", scope = L["Scope_Account"] },
    { key = "combatText", scope = L["Scope_Account"] },
    { key = "tracker" },
    { key = "skins", scope = L["Scope_Appearance"] },
    { key = "frames", scope = L["Scope_Frames"] },
    { key = "extras", scope = L["Scope_Extras"] },
    { heading = L["Pages_RealUI"] },
    { key = "components", scope = L["Scope_Character"] },
    { key = "profiles", scope = L["Scope_Profiles"] },
    { key = "systems", scope = L["Scope_Systems"] },
}

-- The page `/realadv` opens.
local HOME_PAGE = "overview"
-- SP-D17: `/realui` slides in the bar and opens no page. A page name here in
-- place of `false` opens the window with it.
local BAR_PAGE = false

local debug = RealUI.GetDebug(MOD_NAME)
private.debug = debug

-- The current layout's name, for the texts that say what a setting is saved for.
function private.GetLayoutName()
    local layout = RealUI.cLayout or RealUI.db.char.layout.current
    return layout == 2 and L["Layout_Healing"] or L["Layout_DPSTank"]
end

-- A line that says why the options next to it are greyed out, there only while
-- they are. A tooltip cannot: AceGUI takes the mouse off a greyed control.
-- `arg` marks it for the checks.
function private.LockNote(order, text, isLocked)
    return {
        name = text,
        type = "description",
        fontSize = "medium",
        order = order,
        hidden = function() return not isLocked() end,
        arg = "lock",
    }
end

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
-- AceGUI shares its frames between windows (`/rab`, `/rnp`), so what is ours
-- alone runs only when the frame that hides is the one our window had.
local hookedFrames = setmetatable({}, { __mode = "k" })
local windowFrame, OnWindowHide
local function HookWindowHide(widget)
    windowFrame = widget.frame
    if hookedFrames[widget.frame] then return end
    hookedFrames[widget.frame] = true
    widget.frame:HookScript("OnHide", function(frame)
        if frame == windowFrame then
            windowFrame = nil
            OnWindowHide(widget)
        end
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

local width, height = 65, 50
local hudConfig, hudToggle, OpenWindow, FollowPage do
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
            -- Combat closes both, the window also when it is open on its own.
            if isHuDShown then
                hudToggle(true)
            else
                private.CloseHuDWindow()
            end
        elseif event == "PLAYER_REGEN_ENABLED" then
            hudConfig:UnregisterEvent("PLAYER_REGEN_ENABLED")
            if pendingShown ~= nil then
                PlaceHuDConfig(pendingShown)
            end
        end
    end)

    hudConfig:RegisterEvent("PLAYER_REGEN_DISABLED")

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

        ACD:Close(APP)
    end
    private.CloseHuDWindow = CloseHuDWindow

    -- The window's title sits on its top edge; under the bar it has to stay
    -- inside the frame.
    local function SetTitleOffset(widget, y)
        Scale.Point(widget.titlebg, "TOP", 0, y)
    end

    -- However it was closed (X, Escape, the icon, combat): the bar stays, with
    -- no page marked.
    function OnWindowHide(widget)
        SetTitleOffset(widget, 12)
        FollowPage(nil)
    end

    -- Mark the open page's icon on the bar; a page without one marks none.
    -- While the mouse is on the bar the highlight is under it, and OnLeave
    -- brings it back to the marked icon.
    function FollowPage(page)
        local index
        for i, tab in next, hudConfig.tabs do
            if page and tab.slug == page then index = i end
        end
        highlight.clicked = index
        if highlight:IsShown() and hudConfig:IsMouseOver() then return end
        hlAnim:Stop()
        highlight.hover = index
        if index then
            highlight:SetAllPoints(hudConfig.tabs[index].button)
        end
        highlight:SetShown(index ~= nil)
    end

    -- A page picked in the tree goes through FeedGroup, as does every open and
    -- redraw; `path` starts with the page's key.
    _G.hooksecurefunc(ACD, "FeedGroup", function(_, appName, _, _, _, path)
        if appName == APP and path[1] and isHuDShown then
            FollowPage(path[1])
        end
    end)

    -- Open the window at `path` (a list of group keys), under the bar when the
    -- bar is out.
    function OpenWindow(path)
        ACD:SelectGroup(APP, _G.unpack(path))
        ACD:Open(APP)
        local widget = ACD.OpenFrames[APP]
        HookWindowHide(widget)
        RealUI:RegisterSkinnedFrame(widget.frame, Color.frame)
        RealUI:RegisterSkinnedFrame(widget.frame:GetChildren(), Color.button)

        if isHuDShown then
            widget:ClearAllPoints()
            Scale.Point(widget, "TOP", hudConfig, "BOTTOM")
            SetTitleOffset(widget, 0)
            -- the position will get reset via SetStatusTable, so we need to set our new positions there too.
            local status = widget.status or widget.localstatus
            status.top = widget.frame:GetTop()
            status.left = widget.frame:GetLeft()
        end
    end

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
            isHuDShown = false
        else
            -- slide in
            if skipAnim then
                PlaceHuDConfig(true)
            else
                slide:SetOffset(0, Scale.Value(-height))
                slideAnim:Play()
            end
            isHuDShown = true
        end
    end

    Skin.FrameTypeFrame(hudConfig)
    Scale.Point(_G.RealUIUINotifications, "TOP", hudConfig, "BOTTOM")
    RealUI.RegisterModdedFrame(hudConfig)
end

-- The bar's buttons: test mode, the pages that have an icon, close.
local tabs = {}
hudConfig.tabs = tabs

local function IsPageOpen(path)
    if not ACD.OpenFrames[APP] then return false end
    local groups = ACD:GetStatusTable(APP).groups
    local selected = groups and groups.selected
    if selected == _G.table.concat(path, "\001") then return true end
    if not path[2] or selected ~= path[1] then return false end
    -- a tab of the open page
    local tabGroups = ACD:GetStatusTable(APP, { path[1] }).groups
    return tabGroups ~= nil and tabGroups.selected == path[2]
end

local function InitializeOptions()
    debug("InitializeOptions")
    local slideAnim = hudConfig.slideAnim
    local highlight = hudConfig.highlight
    local hlAnim = highlight.hlAnim
    local hl = hlAnim.hl
    local args = options.RealUI.args

    tabs[1] = { slug = "toggle", name = L["HuD_ShowElements"] }
    for i = 1, #pages do
        local page = pages[i]
        if page.heading then
            args["heading" .. i] = {
                name = page.heading,
                type = "group",
                disabled = true,
                order = i,
                args = {},
            }
        elseif args[page.key] then
            args[page.key].order = i
            if page.scope and not args[page.key].args.state then -- `state`: the addon is off
                args[page.key].args.scopeNote = {
                    name = function()
                        return L["Scope_SavedFor"]:format(page.scope:format(private.GetLayoutName()))
                    end,
                    type = "description",
                    fontSize = "medium",
                    order = 0,
                }
            end
            if page.icon then
                tabs[#tabs + 1] = { slug = page.key, name = args[page.key].name, icon = page.icon }
            end
        end
    end
    tabs[#tabs + 1] = {
        slug = "close",
        name = _G.CLOSE,
        icon = "close",
        onclick = function()
            hudToggle()
        end,
    }

    ACR:RegisterOptionsTable(APP, options.RealUI)
    ACD:SetDefaultSize(APP, 800, 600)
    initialized = true

    local function tabOnClick(dialog, ...)
        debug("OnClick", dialog.slug, ...)
        if ACD.OpenFrames[APP] and highlight.clicked == dialog.ID then
            ACD:Close(APP)
        else
            OpenWindow({ dialog.slug })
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
    Scale.Size(hudConfig, #tabs * width, height)
end

-- Named config pages: name -> the group path that holds the page today.
-- Callers say `RealUI.LoadConfig("minimap")` and never a path, so a page that
-- moves changes one line here (realui-settings-pass, design K4).
-- `optional` says why a page may be missing on a character; the one-home test
-- (/realdev onehome) fails on any other name that does not resolve.
local configTargets = {
    overview         = { "overview" },
    other            = { "other" },
    spellAlerts      = { "other", "spellalert" },
    unitframes       = { "unitframes" },
    castbars         = { "castbars" },
    classresource    = { "classresource", optional = "the class has no resource display" },
    actionbars       = { "actionbars" },
    actionbarsLayout = { "actionbars", "layout", optional = "RealUI_ActionBars is off or standing down" },
    auras            = { "auras" },
    nameplates       = { "nameplates" },
    infobar          = { "infobar" },
    minimap          = { "minimap" },
    inventory        = { "inventory" },
    tooltips         = { "tooltips" },
    combatText       = { "combatText" },
    tracker          = { "tracker" },
    skins            = { "skins" },
    frames           = { "frames" },
    editMode         = { "frames", "editMode" },
    frameMover       = { "frames", "frameMover" },
    extras           = { "extras" },
    altPowerBar      = { "extras", "altPowerBar" },
    cooldown         = { "extras", "cooldown" },
    eventNotify      = { "extras", "eventNotify" },
    mirrorBar        = { "extras", "mirrorBar" },
    screenSaver      = { "extras", "screenSaver" },
    components       = { "components" },
    profiles         = { "profiles" },
    systems          = { "systems" },
}
RealUI.ConfigTargets = configTargets

-- Old paths whose page has moved: path -> the name to use now.
local movedPaths = {
    ["other.actionbars"] = "actionbarsLayout",
    ["core"] = "overview",
    ["core.infobar"] = "infobar",
    ["core.screenSaver"] = "screenSaver",
    ["core.components"] = "components",
    ["display"] = "skins",
    ["uiTweaks"] = "extras",
    ["uiTweaks.altPowerBar"] = "altPowerBar",
    ["uiTweaks.cooldown"] = "cooldown",
    ["uiTweaks.editMode"] = "editMode",
    ["uiTweaks.eventNotify"] = "eventNotify",
    ["uiTweaks.frameMover"] = "frameMover",
    ["uiTweaks.minimap"] = "minimap",
    ["uiTweaks.mirrorBar"] = "mirrorBar",
}

-- The part of `path` that exists: a missing tab gives its page, a missing
-- page the first one in the tree.
local function GetExistingPath(path)
    local existing, group = {}, options.RealUI
    for i = 1, #path do
        group = group.args and group.args[path[i]]
        if not group then break end
        existing[i] = path[i]
    end
    return existing
end

-- `app` is a name from configTargets on its own, or "HuD" or "RealUI" (the
-- config's two windows until 4.3.3) with or without a group path. A page opens,
-- and a second call for the open page closes the window. On its own, "HuD" is
-- the bar and "RealUI" the window without it.
function RealUI.ToggleConfig(app, ...)
    debug("Toggle", app, ...)
    if not initialized then InitializeOptions() end

    local path = configTargets[app]
    if not path then
        if app ~= "HuD" and app ~= APP then
            _G.error(("RealUI config: there is no page named %q"):format(_G.tostring(app)), 2)
        end
        path = { ... }
        path = configTargets[movedPaths[_G.table.concat(path, ".")]] or path
    end

    if #path == 0 then
        if app == "HuD" and not isHuDShown then
            if BAR_PAGE then
                return RealUI.ToggleConfig(BAR_PAGE)
            end
            hudToggle()
            if ACD.OpenFrames[APP] then
                -- open already, from /realadv: mark its page
                FollowPage((ACD:GetStatusTable(APP).groups.selected or ""):match("^[^\001]+"))
            end
        elseif ACD.OpenFrames[APP] then
            private.CloseHuDWindow()
        elseif app == APP then
            OpenWindow(GetExistingPath({ HOME_PAGE }))
        end
        return
    end

    path = GetExistingPath(path)
    if IsPageOpen(path) then
        return private.CloseHuDWindow()
    end
    if not isHuDShown and hudConfig[path[1]] then
        -- a page of the bar: bring the bar in with it, without the slide
        hudToggle(true)
    end
    OpenWindow(path)
end

-- For a button on a page: opens the page `name` a frame later. Changing the
-- page inside the click releases the button while AceConfigDialog still reads it.
function private.OpenPage(name)
    _G.C_Timer.After(0, function() RealUI.LoadConfig(name) end)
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
