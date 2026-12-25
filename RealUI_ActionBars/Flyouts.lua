local _, private = ...
local AB = private.AB
local L = private.L

--[[ B316, stage 1: a button of RealUI's own bars that opens a column of the
     character's gear sets (spec: actionbar-flyouts).

     The bar button gets LibActionButton's own "custom" state, which draws our
     icon and nothing of the action below it. LAB answers a click on a custom
     button with a function of its own (the attribute `_custom`), and Blizzard
     would run that insecurely. Blizzard also takes a STRING there and runs it
     as a secure click snippet (SecureTemplates.lua PerformAction), so a flyout
     button carries TOGGLE instead and opens in combat too.

     The button's own action stays in its action slot, untouched. Taking the
     flyout off puts LAB's function, the action state and dragging back. A
     button that never had a flyout is never written to, and any failure here
     leaves or restores an ordinary button.

     C_EquipmentSet.GetItemLocations is never called: it crashes the Forever
     client on arm64 Macs (B300). The tooltip is the set's name for that reason. ]]--

local NUM_SETS = 10  -- MAX_EQUIPMENT_SETS_PER_PLAYER; TOGGLE counts to it too
local LAST_PAGE = 10  -- bar 1: the normal, form, stance and stealth pages
local FRAME_REF = "ruiflyout"  -- TOGGLE names it too
local FALLBACK_ICON = [[Interface\Icons\INV_Misc_QuestionMark]]

--[[ Snippets. The game refuses one with the word "function" or a brace in it,
     comments included, so they carry no comments (RestrictedExecution.lua).

     TOGGLE runs with self = the bar button, once per press or release (the
     game's "cast on key down" setting picks which). ]]--

local TOGGLE = [[
    local column = self:GetFrameRef("ruiflyout")
    if not column then return end
    local open = column:IsVisible() and column:GetParent() == self
    column:Hide()
    column:ClearBindings()
    if open or not self:IsVisible() then return end

    local count = column:GetAttribute("numSets") or 0
    local size = self:GetWidth() or 0
    if count < 1 or size <= 0 then return end

    local direction = self:GetAttribute("flyoutDirection")
    local near, far, x, y = "BOTTOM", "TOP", 0, 1
    if direction == "DOWN" then
        near, far, x, y = "TOP", "BOTTOM", 0, -1
    elseif direction == "LEFT" then
        near, far, x, y = "RIGHT", "LEFT", -1, 0
    elseif direction == "RIGHT" then
        near, far, x, y = "LEFT", "RIGHT", 1, 0
    end
    local gap = 4
    local length = count * (size + gap) - gap

    column:SetParent(self)
    column:ClearAllPoints()
    column:SetPoint(near, self, far, x * gap, y * gap)
    column:SetWidth(x == 0 and size or length)
    column:SetHeight(x == 0 and length or size)
    for i = 1, 10 do
        local set = column:GetFrameRef("set" .. i)
        if set then
            local offset = (i - 1) * (size + gap)
            set:SetWidth(size)
            set:SetHeight(size)
            set:ClearAllPoints()
            set:SetPoint(near, column, near, x * offset, y * offset)
        end
    end
    column:SetFrameStrata("DIALOG")
    column:Show()
]]

-- The column's own: a vehicle, override, shapeshift or skyriding page closes
-- it, and so does its bar being hidden (it would count as open otherwise).
local ON_SPECIAL = [[
    if newstate == 1 or newstate == "1" then self:Hide() end
]]
local ON_HIDE = [[
    self:Hide()
    self:ClearBindings()
]]
local SPECIAL_DRIVER = "[overridebar][possessbar][vehicleui][shapeshift][bonusbar:5]1;0"

-- Escape closes the column while it is open, in combat too. CLOSE gives the key
-- back itself, before anything else: should the column ever go without its
-- `_onhide`, the next press of Escape frees the key again.
local CLOSE_BUTTON = "RealUI_AB_FlyoutClose"  -- ON_SHOW names it too
local ON_SHOW = [[
    self:SetBindingClick(true, "ESCAPE", "RealUI_AB_FlyoutClose")
]]
local CLOSE = [[
    local column = self:GetFrameRef("column")
    column:ClearBindings()
    column:Hide()
]]

-- Around a set button's click: close after the pick, on the release only. A
-- column hidden on the press would swallow a release that does the action.
local BEFORE_PICK = [[
    return nil, true
]]
local AFTER_PICK = [[
    if not down then owner:Hide() end
]]

-- Each snippet with the arguments Blizzard compiles it with.
local SNIPPETS = {
    [TOGGLE] = "self,button,down",
    [ON_SPECIAL] = "self,stateid,newstate",
    [ON_HIDE] = "self",
    [ON_SHOW] = "self",
    [CLOSE] = "self,button,down",
    [BEFORE_PICK] = "self,button,down",
    [AFTER_PICK] = "self,message,button,down",
}

-- The same tests the game makes, at load instead of at the first click.
local function SnippetsAreValid()
    for body, signature in _G.next, SNIPPETS do
        if body:find("function", 1, true) or body:find("[{}]") then return false end
        if not _G.loadstring("return function (" .. signature .. ") " .. body .. "\nend") then return false end
    end
    return true
end

local column, ready
local setButtons = {}
-- [button] = LAB's own `_custom`, for every bar button that has been changed.
local savedCustom = {}
-- [button] = true: could not be set up, stays an ordinary button until it is
-- unticked or the UI reloads.
local failed = {}
-- Bar 1: the pages that show the flyout. Vehicle, override, temporary
-- shapeshift and skyriding pages keep the game's abilities.
local flyoutPages = {}

-- What LAB draws on every flyout button. `func` is LAB's own click for a
-- custom button; TOGGLE stands in its place.
local info = { texture = FALLBACK_ICON, tooltip = L["Flyout_Title"], func = function() end }

local function Say(text)
    _G.print("|cff30d0ffRealUI ActionBars|r: " .. text)
end

-- Closing it from here. A plain Hide() would run its `_onhide` snippet
-- insecurely, which the game refuses with an error. Out of combat only.
local function CloseColumn()
    if column:IsShown() then
        _G.SecureHandlerExecute(column, "self:Hide() self:ClearBindings()")
    end
end

-- A click that is not on the column or its button closes it, as with Blizzard's
-- menus. Not in combat: only secure code may hide it then, and it sees no
-- clicks but those on its own buttons.
local function CloseOnClickElsewhere(mouseButton)
    if mouseButton ~= "LeftButton" and mouseButton ~= "RightButton" then return end
    if _G.InCombatLockdown() or not column:IsShown() then return end
    if column:IsMouseOver() or column:GetParent():IsMouseOver() then return end
    CloseColumn()
end

--[[ The sets ]]--

-- Icon, worn mark and tooltip text. Textures only, so it is fine in combat;
-- LAB's SetState and UpdateAction are not called here.
local function UpdateWorn()
    local shown, wornName = setButtons[1], nil
    for i = 1, NUM_SETS do
        local button = setButtons[i]
        local isWorn = false
        if button.setID then
            isWorn = _G.select(4, _G.C_EquipmentSet.GetEquipmentSetInfo(button.setID)) and true or false
        end
        button.worn:SetShown(isWorn)
        if isWorn then
            shown, wornName = button, button.setName
        end
    end

    info.texture = shown.setIcon or FALLBACK_ICON
    local line = wornName or (setButtons[1].setID and L["Flyout_NoneWorn"]) or L["Flyout_NoSets"]
    info.tooltip = ("%s\n|cffffffff%s|r"):format(L["Flyout_Title"], line)

    for button in _G.next, savedCustom do
        if button._state_type == "custom" then
            button.icon:SetTexture(info.texture)
        end
    end
end

-- Set names are secure attributes: out of combat only.
local refreshPending = false
local function RefreshSets()
    if _G.InCombatLockdown() then
        if not refreshPending then
            refreshPending = true
            private.QueueSecure(RefreshSets)
        end
        return
    end
    refreshPending = false

    local count = 0
    for _, setID in _G.ipairs(_G.C_EquipmentSet.GetEquipmentSetIDs() or {}) do
        local name, icon = _G.C_EquipmentSet.GetEquipmentSetInfo(setID)
        if name and count < NUM_SETS then
            count = count + 1
            local button = setButtons[count]
            button.setID, button.setName, button.setIcon = setID, name, icon or FALLBACK_ICON
            button.icon:SetTexture(button.setIcon)
            button:SetAttribute("equipmentset", name)
            button:Show()
        end
    end
    for i = count + 1, NUM_SETS do
        local button = setButtons[i]
        button.setID, button.setName, button.setIcon = nil, nil, nil
        button:SetAttribute("equipmentset", nil)
        button:Hide()
    end
    column:SetAttribute("numSets", count)
    if count == 0 then CloseColumn() end

    UpdateWorn()
end

--[[ The column ]]--

local function SetButton_OnEnter(self)
    if not self.setName then return end
    _G.GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    _G.GameTooltip:SetText(self.setName)
    if self.worn:IsShown() then
        _G.GameTooltip:AddLine(L["Flyout_Worn"], 0.6, 0.6, 0.6)
    end
    _G.GameTooltip:Show()
end

local function SetButton_OnLeave()
    _G.GameTooltip:Hide()
end

local function CreateSetButton(index)
    -- Not a RealUI_AB_Bar name: keybind mode would take it for a bar button.
    local button = _G.CreateFrame("Button", "RealUI_AB_FlyoutSet" .. index, column, "SecureActionButtonTemplate")
    button:SetSize(27, 27)
    -- Both phases: the template acts on the one ActionButtonUseKeyDown selects.
    button:RegisterForClicks("AnyUp", "AnyDown")
    button:SetAttribute("type", "equipmentset")
    button:SetScript("OnEnter", SetButton_OnEnter)
    button:SetScript("OnLeave", SetButton_OnLeave)

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    button.icon = icon
    button:SetHighlightTexture([[Interface\Buttons\ButtonHilight-Square]], "ADD")
    button:SetPushedTexture([[Interface\Buttons\UI-Quickslot-Depress]])
    local backdrop = button:CreateTexture(nil, "BACKGROUND")
    backdrop:SetPoint("TOPLEFT", -1, 1)
    backdrop:SetPoint("BOTTOMRIGHT", 1, -1)
    backdrop:SetColorTexture(0, 0, 0, 0.8)
    local worn = button:CreateTexture(nil, "OVERLAY")
    worn:SetAllPoints()
    worn:SetColorTexture(0.2, 0.8, 0.2, 0.25)
    worn:Hide()
    button.worn = worn

    _G.SecureHandlerWrapScript(button, "OnClick", column, BEFORE_PICK, AFTER_PICK)
    _G.SecureHandlerSetFrameRef(column, "set" .. index, button)
    button:Hide()
    setButtons[index] = button
end

-- One column for all flyouts: they show the same sets.
local function CreateColumn()
    column = _G.CreateFrame("Frame", "RealUI_AB_Flyout", _G.UIParent,
        "SecureHandlerStateTemplate, SecureHandlerShowHideTemplate")
    column:Hide()
    column:SetClampedToScreen(true)
    column:SetIgnoreParentAlpha(true)  -- a faded bar does not fade it
    column:SetAttribute("numSets", 0)
    for i = 1, NUM_SETS do
        CreateSetButton(i)
    end
    local close = _G.CreateFrame("Button", CLOSE_BUTTON, nil, "SecureHandlerClickTemplate")
    close:RegisterForClicks("AnyDown")
    _G.SecureHandlerSetFrameRef(close, "column", column)
    close:SetAttribute("_onclick", CLOSE)

    column:SetAttribute("_onshow", ON_SHOW)
    column:SetAttribute("_onhide", ON_HIDE)
    column:SetAttribute("_onstate-special", ON_SPECIAL)
    _G.RegisterStateDriver(column, "special", SPECIAL_DRIVER)
end

local function FindFlyoutPages()
    for page = 0, LAST_PAGE do flyoutPages[page] = true end
    -- 11 is skyriding, above LAST_PAGE already. The other three come from the
    -- client, as in ActionBars.lua BuildCommonMap.
    for _, method in _G.next, { "GetVehicleBarIndex", "GetOverrideBarIndex", "GetTempShapeshiftBarIndex" } do
        local getIndex = _G.C_ActionBar and _G.C_ActionBar[method]
        local page = getIndex and getIndex()
        if page then flyoutPages[page] = nil end
    end
end

--- Called once, after the bars exist and before their first ApplyConfig.
--- Until it has finished, no button is a flyout button.
function private.SetupFlyouts()
    if column then return end
    if _G.InCombatLockdown() then
        private.QueueSecure(function()
            private.SetupFlyouts()
            for _, bar in _G.next, AB.bars do private.ApplyFlyouts(bar) end
        end)
        return
    end
    if not SnippetsAreValid() then
        Say(L["Flyout_Off"])
        return
    end

    CreateColumn()
    FindFlyoutPages()
    RefreshSets()
    ready = true

    local events = _G.CreateFrame("Frame")
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:RegisterEvent("EQUIPMENT_SETS_CHANGED")
    events:RegisterEvent("EQUIPMENT_SWAP_FINISHED")
    events:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    events:RegisterEvent("GLOBAL_MOUSE_DOWN")
    events:SetScript("OnEvent", function(_, event, ...)
        if event == "GLOBAL_MOUSE_DOWN" then
            CloseOnClickElsewhere(...)
        elseif event == "PLAYER_ENTERING_WORLD" or event == "EQUIPMENT_SETS_CHANGED" then
            RefreshSets()
        else
            UpdateWorn()
        end
    end)
end

--[[ The bar buttons ]]--

local function IsTicked(button)
    local flyouts = AB.db and AB.db.char.flyouts
    local entry = _G.type(flyouts) == "table" and flyouts[button:GetName()]
    return _G.type(entry) == "table" and entry.type == "equipmentset"
end

function private.IsFlyoutButton(button)
    return (ready and not failed[button] and IsTicked(button)) or false
end

-- Public: RealUI_Dev's page-layout test.
function AB:IsFlyoutButton(button) return private.IsFlyoutButton(button) end

-- Bars 2 to 8 have one state, 0.
local function IsFlyoutState(bar, state)
    if bar.id == 1 then return flyoutPages[state] or false end
    return state == 0
end

local function AddFlyout(bar, button)
    if savedCustom[button] == nil then
        savedCustom[button] = button:GetAttribute("_custom") or false
    end
    if not button:GetAttribute("frameref-" .. FRAME_REF) then
        _G.SecureHandlerSetFrameRef(button, FRAME_REF, column)
    end
    if button:GetAttribute("_custom") ~= TOGGLE then
        button:SetAttribute("_custom", TOGGLE)
    end
    if not button:GetAttribute("LABdisableDragNDrop") then
        button:DisableDragNDrop(true)
    end
    for state = 0, LAST_PAGE do
        if IsFlyoutState(bar, state) then
            local kind, action = button:GetAction(state)
            if kind ~= "custom" or action ~= info then
                button:SetState(state, "custom", info)
            end
        end
    end
end

-- The button's type is read only on a page that has the flyout: on a vehicle
-- or skyriding page it is an action, and rightly so.
local function IsInPlace(bar, button)
    if button:GetAttribute("_custom") ~= TOGGLE then return false end
    if not button:GetAttribute("frameref-" .. FRAME_REF) then return false end
    local state = _G.tonumber(button:GetAttribute("state"))
    if state and IsFlyoutState(bar, state) then
        return button:GetAttribute("type") == "custom"
    end
    return true
end

-- Back to an ordinary button. The slots are those CreateBar and ApplySlots
-- give it under the page numbering in use (state 0 of bar 1 is page 1).
local function RemoveFlyout(bar, button, index)
    if column:GetParent() == button then
        CloseColumn()
        column:SetParent(_G.UIParent)
    end
    for state = 0, LAST_PAGE do
        if IsFlyoutState(bar, state) then
            local page = state > 0 and state or private.GetBarPage(bar.id)
            local slot = (page - 1) * 12 + index
            local kind, action = button:GetAction(state)
            if kind ~= "action" or action ~= slot then
                button:SetState(state, "action", slot)
            end
        end
    end
    button:SetAttribute("_custom", savedCustom[button] or nil)
    button:SetAttribute("frameref-" .. FRAME_REF, nil)
    button:DisableDragNDrop(false)
    savedCustom[button] = nil
end

local function Try(func, ...)
    local ok, message = _G.pcall(func, ...)
    if not ok then _G.geterrorhandler()(message) end
    return ok
end

--- Bring one bar's buttons in line with the profile. Called by ApplyConfig
--- after ApplySlots; writes only what differs.
function private.ApplyFlyouts(bar)
    if not ready then return end
    if _G.InCombatLockdown() then
        private.QueueSecure(function() private.ApplyFlyouts(bar) end)
        return
    end
    for index = 1, 12 do
        local button = bar.buttons[index]
        -- The bar may be hidden or lose this button right after this.
        if column:GetParent() == button then CloseColumn() end
        if failed[button] and not IsTicked(button) then failed[button] = nil end
        if private.IsFlyoutButton(button) then
            if not (Try(AddFlyout, bar, button) and IsInPlace(bar, button)) then
                failed[button] = true
                Try(RemoveFlyout, bar, button, index)
                Say(L["Flyout_ButtonOff"]:format(bar.id, index))
            end
        elseif savedCustom[button] ~= nil then
            Try(RemoveFlyout, bar, button, index)
        end
    end
end
