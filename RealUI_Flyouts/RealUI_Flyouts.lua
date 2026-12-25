local ADDON_NAME = ...

--[[ RealUI Flyouts, prototype (B316, 2026-12-03).

     A test of the mechanics only, outside the 4.3.0 plan. One RealUI-owned
     secure button (not a bar button) opens a column of the player's equipment
     sets. Picking a set uses Blizzard's own secure action
     (SecureActionButtonTemplate, type "equipmentset", SecureTemplates.lua) and
     closes the column. Clean-room: written from the Blizzard source only.

     - Open and close is a secure snippet, so it works in combat. A pick in
       combat is up to the game, which refuses most gear swaps there.
     - Every button is created at load. Their sets, Show/Hide and position
       change only out of combat; a change that comes in combat waits for
       PLAYER_REGEN_ENABLED.
     - Reads sets with GetEquipmentSetIDs and GetEquipmentSetInfo only.
       GetItemLocations crashes the Forever client on arm64 Macs (B300), and
       the set tooltip is not used for the same reason: the tooltip is the name.
     - Hooks nothing of Blizzard's, and nothing of RealUI_ActionBars.

     Right-drag moves the button (out of combat). /rflyout up, down, left or
     right sets the side the column opens to; /rflyout reset puts the button
     back. ]]

local MAX_BUTTONS = 10
local BUTTON_SIZE = 36
local GAP = 4
-- Used by Blizzard on both clients. The toggle shows the equipped set's icon
-- (else the first set's) and falls back to this.
local FALLBACK_ICON = [[Interface\Icons\INV_Misc_QuestionMark]]
-- Above the character, clear of the HuD.
local DEFAULT_POINT = { "CENTER", "CENTER", 0, 250 }

-- For each direction: the column's point on the toggle, and where each button
-- sits on the one before it.
local LAYOUT = {
    up    = { "BOTTOM", "TOP",    0,   GAP, "BOTTOM", "TOP",    0,   GAP },
    down  = { "TOP",    "BOTTOM", 0,  -GAP, "TOP",    "BOTTOM", 0,  -GAP },
    left  = { "RIGHT",  "LEFT",  -GAP,  0,  "RIGHT",  "LEFT",  -GAP,  0 },
    right = { "LEFT",   "RIGHT",  GAP,  0,  "LEFT",   "RIGHT",  GAP,  0 },
}

local db
local toggle, panel
local buttons = {}
local pending = false

---------------------------------------------------------
-- Look
---------------------------------------------------------

local function SkinButton(button)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    button.icon = icon

    button:SetHighlightTexture([[Interface\Buttons\ButtonHilight-Square]], "ADD")
    button:SetPushedTexture([[Interface\Buttons\UI-Quickslot-Depress]])

    -- A plain dark frame behind the icon, so the button shows even when an
    -- icon fails to load.
    local bg = button:CreateTexture(nil, "BACKGROUND")
    bg:SetPoint("TOPLEFT", -1, 1)
    bg:SetPoint("BOTTOMRIGHT", 1, -1)
    bg:SetColorTexture(0, 0, 0, 0.8)

    local Aurora = _G.Aurora
    if Aurora and Aurora.Base then
        Aurora.Base.CropIcon(icon, button)
    end
end

---------------------------------------------------------
-- Filling the column
---------------------------------------------------------

local function ApplyLayout()
    local layout = LAYOUT[db.direction] or LAYOUT.up
    panel:ClearAllPoints()
    panel:SetPoint(layout[1], toggle, layout[2], layout[3], layout[4])

    local shown = 0
    for i = 1, MAX_BUTTONS do
        local button = buttons[i]
        button:ClearAllPoints()
        if i == 1 then
            button:SetPoint(layout[1], panel, layout[1])
        else
            button:SetPoint(layout[5], buttons[i - 1], layout[6], layout[7], layout[8])
        end
        if button:IsShown() then shown = shown + 1 end
    end

    local length = shown > 0 and (shown * BUTTON_SIZE + (shown - 1) * GAP) or 1
    if db.direction == "left" or db.direction == "right" then
        panel:SetSize(length, BUTTON_SIZE)
    else
        panel:SetSize(BUTTON_SIZE, length)
    end
end

-- Marks the set that is on now and puts its icon on the toggle. Textures
-- only, so this is allowed in combat.
local function UpdateEquipped()
    local toggleIcon = buttons[1].setID and buttons[1].iconFileID or FALLBACK_ICON
    for i = 1, MAX_BUTTONS do
        local button = buttons[i]
        local setID = button.setID
        local isEquipped = false
        if setID then
            isEquipped = select(4, _G.C_EquipmentSet.GetEquipmentSetInfo(setID)) and true or false
        end
        button.equipped:SetShown(isEquipped)
        if isEquipped then toggleIcon = button.iconFileID end
    end
    toggle.icon:SetTexture(toggleIcon or FALLBACK_ICON)
end

local function Refresh()
    if _G.InCombatLockdown() then
        pending = true
        return
    end
    pending = false

    local setIDs = _G.C_EquipmentSet.GetEquipmentSetIDs() or {}
    for i = 1, MAX_BUTTONS do
        local button = buttons[i]
        local setID = setIDs[i]
        local name, iconFileID
        if setID then
            name, iconFileID = _G.C_EquipmentSet.GetEquipmentSetInfo(setID)
        end
        if name then
            button.setID = setID
            button.setName = name
            button.iconFileID = iconFileID or FALLBACK_ICON
            button:SetAttribute("equipmentset", name)
            button.icon:SetTexture(button.iconFileID)
            button:Show()
        else
            button.setID = nil
            button.setName = nil
            button.iconFileID = nil
            button:SetAttribute("equipmentset", nil)
            button:Hide()
        end
    end
    toggle.numSets = #setIDs

    ApplyLayout()
    UpdateEquipped()
end

---------------------------------------------------------
-- Position
---------------------------------------------------------

local function ApplyPosition()
    local p = db.point or DEFAULT_POINT
    toggle:ClearAllPoints()
    toggle:SetPoint(p[1], _G.UIParent, p[2], p[3], p[4])
end

local function SavePosition()
    local point, _, relativePoint, x, y = toggle:GetPoint(1)
    db.point = { point, relativePoint, x, y }
end

---------------------------------------------------------
-- Scripts
---------------------------------------------------------

local function Toggle_OnEnter(self)
    _G.GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    _G.GameTooltip:SetText("Equipment sets")
    if (self.numSets or 0) == 0 then
        _G.GameTooltip:AddLine("No equipment sets saved yet.", 1, 1, 1)
    end
    _G.GameTooltip:AddLine("Click to open. Right-drag to move.", 0.6, 0.6, 0.6)
    _G.GameTooltip:Show()
end

local function Button_OnEnter(self)
    if not self.setName then return end
    _G.GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    _G.GameTooltip:SetText(self.setName)
    if self.equipped:IsShown() then
        _G.GameTooltip:AddLine("Equipped", 0.6, 0.6, 0.6)
    end
    _G.GameTooltip:Show()
end

local function OnLeave()
    _G.GameTooltip:Hide()
end

local function OnDragStart(self)
    if _G.InCombatLockdown() then return end
    self:StartMoving()
end

local function OnDragStop(self)
    self:StopMovingOrSizing()
    self:SetUserPlaced(false)
    SavePosition()
end

---------------------------------------------------------
-- Frames
---------------------------------------------------------

local function CreateFrames()
    toggle = _G.CreateFrame("Button", "RealUI_FlyoutsToggle", _G.UIParent, "SecureHandlerClickTemplate")
    toggle:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    toggle:SetFrameStrata("HIGH")
    toggle:SetClampedToScreen(true)
    toggle:SetMovable(true)
    toggle:RegisterForClicks("AnyUp")
    toggle:RegisterForDrag("RightButton")
    toggle:SetScript("OnDragStart", OnDragStart)
    toggle:SetScript("OnDragStop", OnDragStop)
    toggle:SetScript("OnEnter", Toggle_OnEnter)
    toggle:SetScript("OnLeave", OnLeave)
    SkinButton(toggle)
    toggle.icon:SetTexture(FALLBACK_ICON)

    -- The column is protected, so the snippet may show and hide it in combat.
    panel = _G.CreateFrame("Frame", "RealUI_FlyoutsPanel", toggle, "SecureFrameTemplate")
    panel:Hide()
    toggle:SetFrameRef("panel", panel)
    toggle:SetAttribute("_onclick", [=[
        if button ~= "LeftButton" then return end
        local column = self:GetFrameRef("panel")
        if column:IsShown() then
            column:Hide()
        else
            column:Show()
        end
    ]=])

    for i = 1, MAX_BUTTONS do
        local button = _G.CreateFrame("Button", "RealUI_FlyoutsButton" .. i, panel, "SecureActionButtonTemplate")
        button:SetSize(BUTTON_SIZE, BUTTON_SIZE)
        -- Both phases: the template acts on the one ActionButtonUseKeyDown
        -- selects (as RealUI_Tracker's item button does).
        button:RegisterForClicks("AnyUp", "AnyDown")
        button:SetAttribute("type", "equipmentset")
        button:SetScript("OnEnter", Button_OnEnter)
        button:SetScript("OnLeave", OnLeave)
        SkinButton(button)

        local equipped = button:CreateTexture(nil, "OVERLAY")
        equipped:SetAllPoints()
        equipped:SetColorTexture(0.2, 0.8, 0.2, 0.25)
        equipped:Hide()
        button.equipped = equipped

        -- Close the column after the pick, on the release only: hiding it on
        -- the press would swallow a release that does the action.
        _G.SecureHandlerWrapScript(button, "OnClick", toggle, [=[
            return nil, true
        ]=], [=[
            if not down then
                self:GetParent():Hide()
            end
        ]=])

        button:Hide()
        buttons[i] = button
    end

    ApplyPosition()
end

---------------------------------------------------------
-- Setup
---------------------------------------------------------

local events = _G.CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        self:UnregisterEvent("ADDON_LOADED")

        _G.RealUI_FlyoutsDB = _G.RealUI_FlyoutsDB or {}
        db = _G.RealUI_FlyoutsDB
        if not LAYOUT[db.direction or ""] then db.direction = "up" end

        CreateFrames()
        self:RegisterEvent("PLAYER_ENTERING_WORLD")
        self:RegisterEvent("EQUIPMENT_SETS_CHANGED")
        self:RegisterEvent("EQUIPMENT_SWAP_FINISHED")
        self:RegisterEvent("PLAYER_REGEN_ENABLED")
    elseif event == "EQUIPMENT_SWAP_FINISHED" then
        UpdateEquipped()
    elseif event == "PLAYER_REGEN_ENABLED" then
        if pending then Refresh() end
    else
        Refresh()
    end
end)

_G.SLASH_REALUI_FLYOUTS1 = "/rflyout"
_G.SlashCmdList.REALUI_FLYOUTS = function(msg)
    msg = (msg or ""):lower():match("^%s*(%S*)")
    if _G.InCombatLockdown() then
        _G.print("RealUI Flyouts: not in combat.")
        return
    end
    if LAYOUT[msg] then
        db.direction = msg
        ApplyLayout()
    elseif msg == "reset" then
        db.point = nil
        db.direction = "up"
        ApplyPosition()
        ApplyLayout()
    else
        _G.print("RealUI Flyouts: /rflyout up, down, left, right or reset")
    end
end
