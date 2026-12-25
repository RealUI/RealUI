local _, private = ...

-- Lua Globals --
-- luacheck: globals ipairs tonumber tinsert tremove

-- Libs --
local Aurora = _G.Aurora
local Base = Aurora.Base
local Color = Aurora.Color

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L
local db

--[[ A short list of items and how many of each you want (RealUI/RealUI#64). It stands beside
     the minimap while the map is in Farm Mode and counts what is in your bags. Outside Farm
     Mode the frame is hidden and listens to nothing. ]]
local MODNAME = "FarmList"
local FarmList = RealUI:NewModule(MODNAME, "AceConsole-3.0")
local MinimapAdv -- its file loads after this one

local DEFAULT_GOAL, MAX_GOAL = 100, 999999
local ROW_HEIGHT, ICON_SIZE = 18, 14
local MIN_WIDTH = 80
local FONT = "SystemFont_Shadow_Med1_Outline"
local TICK = [[|TInterface\RaidFrame\ReadyCheck-Ready:0|t ]]
local UNKNOWN_ICON = [[Interface\Icons\INV_Misc_QuestionMark]]

local frame -- made the first time Farm Mode is on
local rows = {}
local droppedAt -- GetTime() of the last item dropped on the list

-- The list --
-- goal: nil keeps the amount the item has, or sets the default one; 0 takes the item off
local function SetGoal(itemID, goal)
    local items = db.char.items
    local index
    for i, item in ipairs(items) do
        if item.id == itemID then
            index = i
        end
    end

    if goal == 0 then
        if index then
            tremove(items, index)
        end
    elseif index then
        items[index].goal = goal or items[index].goal
    else
        tinsert(items, {id = itemID, goal = goal or DEFAULT_GOAL})
    end
    FarmList:Update()
end

-- Typing an amount, in the row itself --
local function StartEdit(itemID)
    if not (frame and frame:IsShown()) then return end
    for i, item in ipairs(db.char.items) do
        if item.id == itemID then
            local edit = frame.edit
            edit.itemID = itemID
            edit:ClearAllPoints()
            edit:SetPoint("TOPLEFT", rows[i].icon, "TOPRIGHT", 2, 2)
            edit:SetPoint("BOTTOMRIGHT", rows[i], "BOTTOMRIGHT", -1, 0)
            edit:SetText(item.goal)
            edit:Show()
            edit:SetFocus()
            edit:HighlightText()
        end
    end
end

local function Edit_OnEnterPressed(self)
    local itemID, text = self.itemID, self:GetText()
    self:Hide()
    if text ~= "" then
        SetGoal(itemID, tonumber(text))
    end
end

local function Edit_Close(self)
    self:Hide()
end

-- Mouse --
local function TakeCursorItem()
    local kind, itemID = _G.GetCursorInfo()
    if kind ~= "item" then return false end

    _G.ClearCursor()
    droppedAt = _G.GetTime()
    SetGoal(itemID)
    if not _G.InCombatLockdown() then -- the box takes the keyboard
        StartEdit(itemID)
    end
    return true
end

local function ShowTooltip(owner)
    local isRight = frame:GetPoint(1):find("RIGHT")
    _G.GameTooltip:SetOwner(owner, isRight and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
end

local function Frame_OnEnter(self)
    ShowTooltip(self)
    _G.GameTooltip:SetText(L["FarmList"])
    _G.GameTooltip:AddLine(L["FarmList_Hint"], 1, 1, 1, true)
    _G.GameTooltip:Show()
end

local function Row_OnEnter(self)
    ShowTooltip(self)
    _G.GameTooltip:SetItemByID(self.itemID)
    _G.GameTooltip:AddLine(" ")
    _G.GameTooltip:AddLine(L["FarmList_RowHint"], 0.6, 0.6, 0.6, true)
    _G.GameTooltip:Show()
end

local function OnLeave()
    _G.GameTooltip:Hide()
end

local function Row_OnClick(self, button)
    -- The drop itself can end in a click on the row under it.
    if TakeCursorItem() or droppedAt == _G.GetTime() then return end

    frame.edit:Hide()
    if button == "RightButton" then
        SetGoal(self.itemID, 0)
        if self:IsShown() then
            Row_OnEnter(self) -- the next item has moved into this row
        end
    else
        StartEdit(self.itemID)
    end
end

-- Frames --
local function CreateRow(index)
    local row = _G.CreateFrame("Button", nil, frame)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", 1, -1 - (index - 1) * ROW_HEIGHT)
    row:SetPoint("RIGHT", -1, 0)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row:SetScript("OnClick", Row_OnClick)
    row:SetScript("OnReceiveDrag", TakeCursorItem)
    row:SetScript("OnEnter", Row_OnEnter)
    row:SetScript("OnLeave", OnLeave)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetPoint("LEFT", 2, 0)
    row.icon:SetSize(ICON_SIZE, ICON_SIZE)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    row.text = row:CreateFontString(nil, "ARTWORK", FONT)
    row.text:SetPoint("LEFT", row.icon, "RIGHT", 5, 0)
    return row
end

local function CreateList()
    -- On UIParent, not on the Minimap: Farm Mode makes the map see-through and scales it up.
    frame = _G.CreateFrame("Frame", "RealUI_FarmList", _G.UIParent)
    frame:Hide()
    frame:SetFrameStrata("LOW")
    frame:SetFrameLevel(10)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    Base.SetBackdrop(frame, Color.frame)

    frame:SetScript("OnShow", function(self)
        self:RegisterEvent("BAG_UPDATE_DELAYED")
        FarmList:Update() -- the bags may have changed while the whole UI was hidden
    end)
    frame:SetScript("OnHide", function(self)
        self:UnregisterEvent("BAG_UPDATE_DELAYED")
        self.edit:Hide()
    end)
    frame:SetScript("OnEvent", function()
        FarmList:Update()
    end)
    frame:SetScript("OnMouseUp", TakeCursorItem)
    frame:SetScript("OnReceiveDrag", TakeCursorItem)
    frame:SetScript("OnEnter", Frame_OnEnter)
    frame:SetScript("OnLeave", OnLeave)

    frame.empty = frame:CreateFontString(nil, "ARTWORK", FONT)
    frame.empty:SetPoint("CENTER")
    frame.empty:SetTextColor(0.6, 0.6, 0.6)
    frame.empty:SetText(L["FarmList_Empty"])

    local edit = _G.CreateFrame("EditBox", nil, frame)
    edit:Hide()
    edit:SetFrameLevel(frame:GetFrameLevel() + 5)
    edit:SetFontObject(FONT)
    edit:SetTextInsets(3, 3, 0, 0)
    edit:SetAutoFocus(false)
    edit:SetNumeric(true)
    edit:SetMaxLetters(6) -- MAX_GOAL
    edit:SetScript("OnEnterPressed", Edit_OnEnterPressed)
    edit:SetScript("OnEscapePressed", Edit_Close)
    edit:SetScript("OnEditFocusLost", Edit_Close)
    Base.SetBackdrop(edit, Color.frame)
    frame.edit = edit
end

-- At the map's corner that faces the middle of the screen, and along its side from there.
-- Read from Farm Mode's own spot: the map can stand in another corner outside Farm Mode.
local function Place()
    local anchor = MinimapAdv.db.profile.expand.position.anchorto
    local vertical = anchor:find("TOP") and "BOTTOM" or "TOP"
    local isLeft = anchor:find("LEFT")
    local side, mapSide = isLeft and "LEFT" or "RIGHT", isLeft and "RIGHT" or "LEFT"

    -- A group leader's world marker strip stands on one side of the map (WorldMarker.lua).
    local neighbour, yofs = _G.Minimap, vertical == "BOTTOM" and -1 or 1
    local strip = _G.RealUI_WorldMarker
    if strip and strip:IsShown() and strip:GetPoint(1) == "TOP" .. side then
        neighbour, yofs = strip, 0
    end

    frame:ClearAllPoints()
    frame:SetPoint(vertical .. side, neighbour, vertical .. mapSide, isLeft and 5 or -5, yofs)
end

local function Refresh()
    local items = db.char.items
    local width = MIN_WIDTH
    for i, item in ipairs(items) do
        local row = rows[i] or CreateRow(i)
        rows[i] = row
        row.itemID = item.id
        row.icon:SetTexture(_G.C_Item.GetItemIconByID(item.id) or UNKNOWN_ICON)

        -- Bags only: the bank, reagent bank and warband bank arguments stay off.
        local count = _G.C_Item.GetItemCount(item.id)
        if not RealUI.isSecret(count) then
            local isDone = count >= item.goal
            row.text:SetFormattedText("%s%d/%d", isDone and TICK or "", count, item.goal)
            row.text:SetTextColor((isDone and Color.green or Color.white):GetRGB())
        end
        width = _G.max(width, row.text:GetStringWidth() + ICON_SIZE + 14)
        row:Show()
    end
    for i = #items + 1, #rows do
        rows[i]:Hide()
    end

    local isEmpty = #items == 0
    frame.empty:SetShown(isEmpty)
    if isEmpty then
        width = _G.max(width, frame.empty:GetStringWidth() + 14)
    end
    frame:SetSize(width, _G.max(#items, 1) * ROW_HEIGHT + 2)
end

function FarmList:Update()
    if db.profile.enabled and MinimapAdv:IsInFarmMode() and _G.Minimap:IsShown() then
        if not frame then
            CreateList()
        end
        Place()
        Refresh()
        frame:Show()
    elseif frame then
        frame:Hide()
    end
end

-- For the options --
function FarmList:IsOn()
    return db.profile.enabled
end
function FarmList:SetOn(value)
    db.profile.enabled = value
    self:Update()
end

-- /farmlist <item link, ID or name> [amount] --
function FarmList:ChatCommand(input)
    local item, amount = input:match("|Hitem:(%d+).-|h|r(.*)$")
    if item then
        amount = amount:match("%d+")
    else
        item, amount = input:match("^%s*(%S.-)%s+(%d+)%s*$")
        item = item or _G.strtrim(input)
    end
    if item == "" then
        RealUI:Print(L["FarmList_Usage"])
        return
    end

    -- A name is only known for items the game has shown you.
    local itemID = _G.C_Item.GetItemInfoInstant(tonumber(item) or item)
    if not itemID then
        RealUI:Print(L["FarmList_Unknown"]:format(item))
        return
    end

    local goal = amount and _G.min(tonumber(amount), MAX_GOAL)
    SetGoal(itemID, goal)
    local name = _G.C_Item.GetItemNameByID(itemID) or item
    if goal == 0 then
        RealUI:Print(L["FarmList_Removed"]:format(name))
    else
        RealUI:Print(L["FarmList_Added"]:format(name))
    end
end

---------------
function FarmList:RefreshMod()
    self:Update()
end

function FarmList:OnInitialize()
    db = RealUI.db:RegisterNamespace(MODNAME)
    db:RegisterDefaults({
        char = {
            items = {}, -- {id, goal}, in the order they were added
        },
        profile = {
            enabled = true,
        },
    })
    self.db = db
    MinimapAdv = RealUI:GetModule("MinimapAdv")

    -- MinimapAdv calls these two whenever Farm Mode, its spot or the map's visibility changes.
    _G.hooksecurefunc(MinimapAdv, "UpdateMinimapPosition", function() self:Update() end)
    _G.hooksecurefunc(MinimapAdv, "Toggle", function() self:Update() end)

    self:RegisterChatCommand("farmlist", "ChatCommand")
end
