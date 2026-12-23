-- Original code from DragEmAll by Emelio
-- http://www.wowace.com/addons/drag-em-all/
local _, private = ...

-- Lua Globals --
-- luacheck: globals next type tinsert

-- Libs --
local LibWin = _G.LibStub("LibWindow-1.1")

-- RealUI --
local RealUI = private.RealUI
local FramePoint = RealUI:GetModule("FramePoint")

local MODNAME = "DragEmAll"
local DragEmAll = RealUI:NewModule(MODNAME, "AceEvent-3.0")

local baseFames = {
    --[[
    FrameName = { list of child frames to hook }
    ]]

    AddonList = {},
    AudioOptionsFrame = {},
    BankFrame = {},
    CharacterFrame = {},
    ChatConfigFrame = {},
    ColorPickerFrame = {},
    DressUpFrame = {},
    FriendsFrame = {},
    GameMenuFrame = {},
    GossipFrame = {},
    GuildInviteFrame = {},
    GuildRegistrarFrame = {},
    HelpFrame = {},
    InterfaceOptionsFrame = {},
    ItemTextFrame = {},
    LootFrame = {},
    MailFrame = {"SendMailFrame", "OpenMailFrame"},
    MerchantFrame = {},
    PetitionFrame = {},
    PetStableFrame = {},
    PVEFrame = {},
    QuestFrame = {},
    QuestLogPopupDetailFrame = {},
    SpellBookFrame = {},
    TabardFrame = {},
    TaxiFrame = {},
    TradeFrame = {},
    TutorialFrame = {},
    VideoOptionsFrame = {},
}
-- CollectionsJournal:GetPoint()
--/run TradeSkillFrame:ClearAllPoints(); TradeSkillFrame:SetPoint("CENTER")

local addonFrames = {
    --[[
    AddonName = {
        FrameName = { list of child frames to hook }
            OR
        FrameName = "Name of parent in baseFames"
    ]]

    Blizzard_AchievementUI = {
        AchievementFrame = {},
    },
    Blizzard_AlliedRacesUI = {
        AlliedRacesFrame = {}
    },
    Blizzard_ArchaeologyUI = {
        ArchaeologyFrame = {}
    },
    --Blizzard_ArenaUI = {},
    --Blizzard_ArtifactUI = {},
    Blizzard_AuctionHouseUI = {
        AuctionHouseFrame = {}
    },
    Blizzard_AzeriteEssenceUI = {
        AzeriteEssenceUI = {}
    },
    Blizzard_AzeriteRespecUI = {
        AzeriteRespecFrame = {}
    },
    Blizzard_AzeriteUI = {
        AzeriteEmpoweredItemUI = {}
    },
    Blizzard_BarbershopUI = {
        BarberShopFrame = {}
    },
    --Blizzard_BattlefieldMap = {},
    Blizzard_BindingUI = {
        KeyBindingFrame = {}
    },
    Blizzard_BlackMarketUI = {
        BlackMarketFrame = {}
    },
    --Blizzard_BoostTutorial = {},
    Blizzard_Calendar = {
        CalendarFrame = {"CalendarCreateEventFrame"}
    },
    Blizzard_ChallengesUI = {
        ChallengesLeaderboardFrame = {}
    },
    Blizzard_Channels = {
        ChannelFrame = {}
    },
    --Blizzard_ClassTrial = {},
    Blizzard_Collections = {
        CollectionsJournalMover = {"CollectionsJournal"}
    },
    Blizzard_Communities = {
        CommunitiesFrame = {"CommunitiesFrame"},
        CommunitiesGuildLogFrame = {"CommunitiesGuildLogFrame"}
    },
    --Blizzard_CompactRaidFrames = {},
    --Blizzard_Contribution = {},
    -- B286: the Cooldown Settings window (/cdm). A pushable left panel; the
    -- ShowUIPanel / UpdateUIPanelPositions hooks below put it back where it
    -- was dropped after the panel manager places it.
    Blizzard_CooldownViewer = {
        CooldownViewerSettings = {}
    },
    Blizzard_CovenantPreviewUI = {
        CovenantPreviewFrame = {}
    },
    --Blizzard_DeathRecap = {},
    --Blizzard_DebugTools = {},
    Blizzard_DelvesCompanionConfiguration = {
        DelvesCompanionConfigurationFrame = {},
        DelvesCompanionAbilityListFrame = {}
    },
    Blizzard_EncounterJournal = {
        EncounterJournal = {}
    },
    Blizzard_FlightMap = {
        FlightMapFrame = {}
    },
    Blizzard_GarrisonUI = {
        GarrisonLandingPage = {},
        GarrisonBuildingFrame = {},
        GarrisonMissionFrame = {}
    },
    --Blizzard_GMChatUI = {},
    Blizzard_GMSurveyUI = {
        GMSurveyFrame = {}
    },
    -- Forever's group finder (LoadOnDemand). Since 1.60.1.70009 its three
    -- panels fill the whole frame with the mouse enabled, so they are the
    -- drag handles.
    Blizzard_GroupFinder_VanillaStyle = {
        LFGParentFrame = {"LFGListingFrame", "LFGBrowseFrame", "LFGWhoListFrame"}
    },
    Blizzard_GuildBankUI = {
        GuildBankFrame = {"GuildBankEmblemFrame"}
    },
    --Blizzard_GuildControlUI = {},
    Blizzard_HouseEditor = {
        HouseEditorStoragePanelMover = {"StoragePanel", "StorageButton"}
    },

    Blizzard_HousingDashboard = {
        HousingDashboardFrame = {}
    },
    Blizzard_GuildUI = {
        GuildFrame = {"GuildRosterFrame", "TitleMouseover" }
    },
    Blizzard_InspectUI = {
        InspectFrame = {"InspectPVPFrame", "InspectTalentFrame"}
    },
    --Blizzard_IslandsPartyPoseUI = {},
    --Blizzard_IslandsQueueUI = {},
    Blizzard_ItemInteractionUI = {
        ItemInteractionFrame = {}
    },
    Blizzard_ItemSocketingUI = {
        ItemSocketingFrame = {}
    },
    Blizzard_ItemUpgradeUI = {
        ItemUpgradeFrame = {},
    },
    Blizzard_LookingForGuildUI = {
        LookingForGuildFrame = {}
    },
    Blizzard_MacroUI = {
        MacroFrame = {}
    },
    Blizzard_NewPlayerExperienceGuide = {
        GuideFrame = {}
    },
    --Blizzard_ObjectiveTracker = {},
    Blizzard_ObliterumUI = {},
    Blizzard_OrderHallUI = {
        OrderHallTalentFrame = {}
    },
    --Blizzard_PartyPoseUI = {},
    Blizzard_PlayerSpells = {
        PlayerSpellsFrame = {}
    },
    Blizzard_PlayerChoice = {
        PlayerChoiceFrame = {"PlayerChoiceFrame"}
    },
    --Blizzard_PVPMatch = {},
    --Blizzard_PVPUI = {},
    Blizzard_Professions = {
        ProfessionsFrame = {}
    },
    Blizzard_ProfessionsBook = {
        ProfessionsBookFrame = {}
    },
    Blizzard_QuestChoice = {
        QuestChoiceFrame = {}
    },
    --Blizzard_RaidUI = {},
    Blizzard_ScrappingMachineUI = {},
    Blizzard_Soulbinds = {
        SoulbindViewer = {}
    },
    -- 12.1 Social UI: Forever opens it in place of FriendsFrame.
    Blizzard_SocialUI = {
        SocialUIFrame = {}
    },
    --Blizzard_StoreUI = {},
    Blizzard_TalentUI = {
        PlayerTalentFrame = {}
    },
    Blizzard_TimeManager = {
        TimeManagerFrame = {}
    },
    Blizzard_TokenUI = {
        CurrencyTransferMenu = {}
    },
    Blizzard_TradeSkillUI = {
        TradeSkillFrame = {}
    },
    Blizzard_TrainerUI = {
        ClassTrainerFrame = {}
    },
    Blizzard_WarboardUI = {
        WarboardQuestChoiceFrame = {}
    },
    --Blizzard_WarfrontsPartyPoseUI = {},
    Blizzard_WeeklyRewards = {
        WeeklyRewardsFrame = {}
    },
    Blizzard_WorldMap = {
        WorldMapFrame = {}
    },
}

local frames = {}

-- UI panels the panel manager may already have shown (ShowUIPanel sets secure
-- attributes, so IsProtected() is true) by the time we hook them. Same case as
-- PlayerSpellsFrame below; HookFrame's force path wraps the calls in pcall.
-- B223/B220: on Forever the Social UI and the professions window were skipped
-- this way and could not be dragged.
local forceHook = {
    ProfessionsFrame = true,
    SocialUIFrame = true,
}

local function CanHookFrame(frame)
    if not frame then
        return false
    end

    if frame.IsForbidden and frame:IsForbidden() then
        return false
    end

    if frame.IsProtected and frame:IsProtected() then
        return false
    end

    return true
end

function DragEmAll:HookFrames(list)
    for frameName, children in next, list do
        self:HookFrame(frameName, children, forceHook[frameName])
    end
end

function DragEmAll:HookFrame(frameName, children, force)
    local frame = _G[frameName]
    if not frame then return end

    if type(children) == "string" then
        local parentName = children
        frame = _G[parentName]

        children = frames[parentName]
        tinsert(children, frameName)

        frameName = parentName
    end

    -- force bypasses the IsProtected check for frames we know are safe to hook
    -- but whose secure attributes were set before ADDON_LOADED fired (e.g. PlayerSpellsFrame).
    -- IsForbidden frames are always skipped regardless of force.
    if not force and not CanHookFrame(frame) then
        return
    elseif force and frame.IsForbidden and frame:IsForbidden() then
        return
    end

    for i, childName in next, children do
        local child = _G[childName] or frame[childName]
        if not child and frameName == "HouseEditorStoragePanelMover" and _G.HouseEditorFrame then
            child = _G.HouseEditorFrame[childName]
        end
        if child then
            child:HookScript("OnMouseDown", function(this)
                FramePoint.OnDragStart(frame)
            end)
            child:HookScript("OnMouseUp", function(this)
                FramePoint.OnDragStop(frame)
            end)
        end
    end

    -- Protected frames (force-hooked) may block EnableMouse/SetMovable;
    -- wrap in pcall so we don't trigger ADDON_ACTION_BLOCKED.
    if force then
        pcall(frame.EnableMouse, frame, true)
        pcall(frame.SetMovable, frame, true)
        pcall(frame.RegisterForDrag, frame, "LeftButton")
        pcall(frame.SetClampedToScreen, frame, false)
    else
        frame:EnableMouse(true)
        frame:SetMovable(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetClampedToScreen(false)
    end
    frame:HookScript("OnDragStart", FramePoint.OnDragStart)
    frame:HookScript("OnDragStop", FramePoint.OnDragStop)

    LibWin.RegisterConfig(frame, self.db.global[frameName])
    if frameName == "CollectionsJournalMover" then
        frame:SetWidth(_G.CollectionsJournal:GetWidth())
        frame:SetHeight(_G.CollectionsJournal:GetHeight())
        _G.CollectionsJournal:HookScript("OnShow", function()
            frame:Show()
            FramePoint.FixCollectionJournal(frame:GetPoint())
        end)
        _G.CollectionsJournal:HookScript("OnHide", function()
            frame:Hide()
        end)
    end
    if frameName == "CommunitiesFrameMover" then
        _G.print("CommunitiesFrameMover")
        frame:SetWidth(_G.CommunitiesFrame:GetWidth())
        frame:SetHeight(_G.CommunitiesFrame:GetHeight())
        _G.CommunitiesFrame:HookScript("OnShow", function()
            frame:Show()
            FramePoint.FixCommunitiesFrame(frame:GetPoint())
        end)
        _G.CommunitiesFrame:HookScript("OnHide", function()
            frame:Hide()
        end)
    end
    if frameName == "HouseEditorStoragePanelMover" then
        local function UpdateHouseEditorStorageMover()
            local houseEditorFrame = _G.HouseEditorFrame
            local anchorFrame
            if not houseEditorFrame then
                frame:Hide()
                return
            end

            if houseEditorFrame.StoragePanel and houseEditorFrame.StoragePanel:IsShown() then
                anchorFrame = houseEditorFrame.StoragePanel
            elseif houseEditorFrame.StorageButton and houseEditorFrame.StorageButton:IsShown() then
                anchorFrame = houseEditorFrame.StorageButton
            end

            if anchorFrame then
                frame:SetSize(anchorFrame:GetSize())
                frame:Show()
                FramePoint.FixHouseEditorStoragePanel(frame:GetPoint())
            else
                frame:Hide()
            end
        end

        _G.HouseEditorFrame.StoragePanel:HookScript("OnShow", UpdateHouseEditorStorageMover)
        _G.HouseEditorFrame.StoragePanel:HookScript("OnHide", UpdateHouseEditorStorageMover)
        _G.HouseEditorFrame.StorageButton:HookScript("OnShow", UpdateHouseEditorStorageMover)
        _G.HouseEditorFrame.StorageButton:HookScript("OnHide", UpdateHouseEditorStorageMover)
        _G.HouseEditorFrame:HookScript("OnHide", function()
            frame:Hide()
        end)

        UpdateHouseEditorStorageMover()
    end

    frames[frameName] = children
end

local function _UpdateFrames()
    for frameName, children in next, frames do
        local frame = _G[frameName]
        if frame:IsVisible() and not DragEmAll.db.global[frameName].seen then
            LibWin.SavePosition(frame)
            DragEmAll.db.global[frameName].seen = true
        end

        if DragEmAll.db.global[frameName].seen then
            LibWin.RestorePosition(frame)
        end
    end
end
local function UpdateFrames()
    RealUI.TryInCombat(_UpdateFrames, false)
end

local function ResetFrames()
    local reset
    local left, right, top, bottom
    left = _G.UIParent:GetLeft()
    right = _G.UIParent:GetRight()
    top = _G.UIParent:GetTop()
    bottom = _G.UIParent:GetBottom()

    for frameName, children in next, frames do
        local frame = _G[frameName]
        if frame:IsVisible() then
            if frame:GetLeft() > right then
                reset = true
            end

            if frame:GetRight() < left then
                reset = true
            end

            if frame:GetTop() > top then
                reset = true
            end

            if frame:GetBottom() < bottom then
                reset = true
            end

            if reset then
                frame:ClearAllPoints()
                frame:SetPoint("CENTER")
                -- Saved, or the window opens in its old place the next time.
                LibWin.SavePosition(frame)
                DragEmAll.db.global[frameName].seen = true
                _G.print(_G.INSTANCE_RESET_SUCCESS:format(frame:GetName()))
                reset = false
            end
        end
    end
end

function DragEmAll:ADDON_LOADED(event, name)
    if _G.InCombatLockdown() then
        -- Defer all frame hooking until combat ends to avoid taint
        RealUI.TryInCombat(function()
            self:ADDON_LOADED(event, name)
        end, false)
        return
    end

    if name == "Blizzard_PlayerSpells" then
        -- PlayerSpellsFrameMixin:OnLoad() calls ShowUIPanel() during frame creation,
        -- which triggers SetAttributeNoHandler() on the frame before ADDON_LOADED fires.
        -- This makes IsProtected() == true and CanHookFrame() skip it.
        -- We bypass the protection check via force=true: SetMovable/RegisterForDrag/HookScript
        -- are not restricted by frame protection (only IsForbidden frames block Lua access).
        -- The existing hooksecurefunc("ShowUIPanel", UpdateFrames) already handles restoring
        -- the saved position after the panel manager repositions the frame on each open.
        self:HookFrame("PlayerSpellsFrame", {}, true)
        return
    end
    if name == "Blizzard_ProfessionsBook" then
        -- ProfessionsBookFrame is registered in UIPanelWindows (area = "left"), so
        -- ShowUIPanel dispatches to secure code that calls SetAttributeNoHandler(),
        -- making IsProtected() == true. This can happen before ADDON_LOADED if the
        -- frame was visible during a UI reload. Force-hook it directly; the existing
        -- hooksecurefunc("ShowUIPanel", UpdateFrames) restores the saved position.
        self:HookFrame("ProfessionsBookFrame", {}, true)
        return
    end

    local frameList = addonFrames[name]
    if frameList then
        self:HookFrames(frameList)
    end
end

--------------------
-- Initialization --
--------------------
function DragEmAll:OnInitialize()
    self.db = RealUI.db:RegisterNamespace(MODNAME)
    self.db:RegisterDefaults({
        global = {
            ["**"] = {
                x = 0,
                y = 0,
                point = "TOPLEFT",
                seen = false,
            }
        },
    })

    -- One switch for every character and layout: the account's dragFrames. The
    -- module's flag in the layout's profile only seeds it on a new account.
    local InterfaceTweaks = RealUI:GetModule("InterfaceTweaks")
    local isEnabled = _G.rawget(InterfaceTweaks.db.global, "dragFrames")
    if isEnabled == nil then
        isEnabled = RealUI:GetModuleEnabled(MODNAME)
    end
    self:SetEnabledState(isEnabled)
    InterfaceTweaks:AddTweak("dragFrames", {
        name = "DragFrames",
        setEnabled = function(enabled)
            if self:IsEnabled() == enabled then return end
            if enabled then
                self:Enable()
            else
                self:Disable()
            end
        end,
    }, isEnabled)
end

function DragEmAll:OnEnable()
    self:HookFrames(baseFames)

    -- Hook prior loaded addons
    for addon, frameList in next, addonFrames do
        if _G.C_AddOns.IsAddOnLoaded(addon) then
            if addon == "Blizzard_PlayerSpells" then
                -- PlayerSpellsFrame calls ShowUIPanel during OnLoad, setting secure attributes
                -- before our code runs, making IsProtected() == true. Force-hook it directly.
                self:HookFrame("PlayerSpellsFrame", {}, true)
            elseif addon == "Blizzard_ProfessionsBook" then
                -- ProfessionsBookFrame is in UIPanelWindows; if it was shown before OnEnable
                -- runs (e.g. UI reload while open), IsProtected() == true. Force-hook it.
                self:HookFrame("ProfessionsBookFrame", {}, true)
            else
                self:HookFrames(frameList)
            end
        end
    end

    -- Since 9.1.5 the collections journal has been bugging out when moved, so
    -- we set up a workaround.
    local collectionsJournalMover = _G.CreateFrame("Frame", "CollectionsJournalMover", _G.UIParent)
    collectionsJournalMover:SetSize(100, 100)
    collectionsJournalMover:SetPoint("TOPLEFT")
    collectionsJournalMover:Hide()

    local bg = collectionsJournalMover:CreateTexture(nil, "BACKGROUND")
    bg:SetColorTexture(1, 1, 1, 0.2)
    bg:SetAllPoints(collectionsJournalMover)
    bg:Hide()
    collectionsJournalMover.dragBG = bg

    local CommunitiesFrameMover = _G.CreateFrame("Frame", "CommunitiesFrameMover", _G.UIParent)
    CommunitiesFrameMover:SetSize(100, 100)
    CommunitiesFrameMover:SetPoint("TOPLEFT")
    CommunitiesFrameMover:Hide()

    local communitiesbg = CommunitiesFrameMover:CreateTexture(nil, "BACKGROUND")
    communitiesbg:SetColorTexture(1, 1, 1, 0.2)
    communitiesbg:SetAllPoints(CommunitiesFrameMover)
    communitiesbg:Hide()
    CommunitiesFrameMover.dragBG = bg

    local HouseEditorStoragePanelMover = _G.CreateFrame("Frame", "HouseEditorStoragePanelMover", _G.UIParent)
    HouseEditorStoragePanelMover:SetSize(100, 100)
    HouseEditorStoragePanelMover:SetPoint("TOPLEFT")
    HouseEditorStoragePanelMover:Hide()

    local houseEditorBG = HouseEditorStoragePanelMover:CreateTexture(nil, "BACKGROUND")
    houseEditorBG:SetColorTexture(1, 1, 1, 0.2)
    houseEditorBG:SetAllPoints(HouseEditorStoragePanelMover)
    houseEditorBG:Hide()
    HouseEditorStoragePanelMover.dragBG = houseEditorBG


    -- Making the ColorPickerFrame itself draggable makes interacting with the
    -- color picker widgets difficult, so we need to do something different to
    -- make it movable.
    local ColorPickerFrame = _G.ColorPickerFrame
    ColorPickerFrame:RegisterForDrag()

    local Header = ColorPickerFrame.Header
    Header:HookScript("OnMouseDown", function(this)
        FramePoint.OnDragStart(ColorPickerFrame)
    end)
    Header:HookScript("OnMouseUp", function(this)
        FramePoint.OnDragStop(ColorPickerFrame)
    end)

    _G.hooksecurefunc("ShowUIPanel", UpdateFrames)
    _G.hooksecurefunc("HideUIPanel", UpdateFrames)
    _G.hooksecurefunc("UpdateUIPanelPositions", UpdateFrames)

    self:RegisterEvent("ADDON_LOADED")
    RealUI:RegisterChatCommand("resetFrames", function()
        RealUI.TryInCombat(ResetFrames, false)
    end)
end

function DragEmAll:OnDisable()
    RealUI:FlagReloadPending() -- its hooks stay until then
end
