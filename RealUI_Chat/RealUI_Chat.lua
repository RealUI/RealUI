local ADDON_NAME, private = ...

local Text = private.Text
local type = _G.type

local RealUI_Chat = _G.LibStub("AceAddon-3.0"):NewAddon(ADDON_NAME, "AceEvent-3.0")

--[[ Web links, short channel names and a font for Blizzard's chat windows.

     A line is changed after Blizzard has made it, with TransformMessages, one of
     the functions Blizzard keeps for addons on a chat window. The changed entry
     counts as the addon's, as any line an addon prints does. A message event
     filter cannot do the channel names: Blizzard drops or trips over a line whose
     channel name was shortened (ChatFrameOverrides.lua). ]]

-- With one of these, all of this is theirs to do. Folder names.
local OTHER_CHAT_ADDONS = { "Prat-3.0", "Chattynator", "BasicChatMods" }

local defaults = {
    global = {
        webLinks = true,
        channelNames = "full", -- "full", "short" or "number"
        font = {
            face = "default",
            outline = "default", -- "default", "OUTLINE" or "THICKOUTLINE"
        },
    },
}

-- Lines players write. System messages, loot and what addons print are left alone.
local MESSAGE_EVENTS = {
    CHAT_MSG_SAY = true,
    CHAT_MSG_YELL = true,
    CHAT_MSG_EMOTE = true,
    CHAT_MSG_AFK = true,
    CHAT_MSG_DND = true,
    CHAT_MSG_WHISPER = true,
    CHAT_MSG_WHISPER_INFORM = true,
    CHAT_MSG_BN_WHISPER = true,
    CHAT_MSG_BN_WHISPER_INFORM = true,
    CHAT_MSG_PARTY = true,
    CHAT_MSG_PARTY_LEADER = true,
    CHAT_MSG_RAID = true,
    CHAT_MSG_RAID_LEADER = true,
    CHAT_MSG_RAID_WARNING = true,
    CHAT_MSG_INSTANCE_CHAT = true,
    CHAT_MSG_INSTANCE_CHAT_LEADER = true,
    CHAT_MSG_GUILD = true,
    CHAT_MSG_OFFICER = true,
    CHAT_MSG_GUILD_DISCORD = true,
    CHAT_MSG_CHANNEL = true,
    CHAT_MSG_COMMUNITIES_CHANNEL = true,
}

local function IsReadable(value, valueType)
    return type(value) == valueType and _G.canaccessvalue(value)
end

---------------------------------------------------------
-- Lines
---------------------------------------------------------

-- Lines looked at before: window name -> the table Blizzard keeps their parts in ->
-- the text we left. Another text there means Blizzard has written the line anew.
local seenByWindow = _G.setmetatable({}, {
    __index = function(windows, name)
        windows[name] = _G.setmetatable({}, { __mode = "k" })
        return windows[name]
    end,
})
local seen -- those of the window being changed

-- The new text is worked out in IsChanged, where an error only skips the line. An
-- error in ChangeLine would leave a hole in the window's history.
local newLine
local MAX_LENGTH = 1000 -- the search gets slow on a very long line without spaces

local function IsChanged(line, _, _, _, _, _, _, event, eventArgs)
    newLine = nil
    if not (IsReadable(line, "string") and IsReadable(event, "string") and IsReadable(eventArgs, "table")) then
        return false
    end
    if seen[eventArgs] == line or #line > MAX_LENGTH or not MESSAGE_EVENTS[event] then return false end
    seen[eventArgs] = line

    local db = RealUI_Chat.db.global
    local shortened = event == "CHAT_MSG_CHANNEL" and Text.ShortenChannel(line, db.channelNames)
    local linked = db.webLinks and Text.LinkAddresses(shortened or line)
    newLine = linked or shortened or nil
    if not newLine then return false end
    seen[eventArgs] = newLine
    return true
end

local function ChangeLine(line, ...)
    return newLine or line, ...
end

local isQueued = false
local function ChangeLines()
    isQueued = false
    for _, name in _G.ipairs(_G.CHAT_FRAMES) do
        local chatFrame = _G[name]
        if not _G.IsCombatLog(chatFrame) then
            seen = seenByWindow[name]
            chatFrame:TransformMessages(IsChanged, ChangeLine)
        end
    end
end

-- The windows make their line in the same event, before or after this runs, so the
-- change waits for the next frame. A secret message, or one with nothing to change,
-- ends here.
function RealUI_Chat:OnMessage(event, message)
    if isQueued or not IsReadable(message, "string") then return end
    local db = self.db.global
    if (db.webLinks and message:find("%w%.%w"))
        or (event == "CHAT_MSG_CHANNEL" and db.channelNames ~= "full") then
        isQueued = true
        _G.C_Timer.After(0, ChangeLines)
    end
end

---------------------------------------------------------
-- Copy box
---------------------------------------------------------

local dialog

-- RealUI's own frame, not a StaticPopup, so Blizzard's popups are not involved.
local function CreateDialog()
    local L = _G.RealUI.L
    local Aurora = _G.Aurora and _G.Aurora.Base and _G.Aurora.Skin and _G.Aurora
    dialog = _G.CreateFrame("Frame", nil, _G.UIParent, not Aurora and "BackdropTemplate" or nil)
    dialog:SetSize(420, 86)
    dialog:SetPoint("CENTER", 0, 200)
    dialog:SetFrameStrata("DIALOG")
    dialog:EnableMouse(true)
    dialog:Hide()
    if Aurora then
        Aurora.Base.SetBackdrop(dialog)
    else -- RealUI_Skins is off
        dialog:SetBackdrop({ bgFile = [[Interface\Buttons\WHITE8x8]] })
        dialog:SetBackdropColor(0, 0, 0, 0.9)
    end

    local title = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText(L["Chat_CopyBoxTitle"])

    local close = _G.CreateFrame("Button", nil, dialog, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 0, 0)
    if Aurora then Aurora.Skin.UIPanelCloseButton(close) end

    local editBox = _G.CreateFrame("EditBox", nil, dialog, "InputBoxTemplate")
    editBox:SetPoint("TOPLEFT", 16, -32)
    editBox:SetPoint("TOPRIGHT", -12, -32)
    editBox:SetHeight(20)
    editBox:SetAutoFocus(false)
    if Aurora then Aurora.Skin.InputBoxTemplate(editBox) end
    -- Read-only: any typing puts the address back.
    editBox:SetScript("OnTextChanged", function(self, userInput)
        if userInput then
            self:SetText(dialog.address)
            self:HighlightText()
        end
    end)
    editBox:SetScript("OnEscapePressed", function() dialog:Hide() end)
    editBox:SetScript("OnEnterPressed", function() dialog:Hide() end)
    dialog.editBox = editBox

    local hint = dialog:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", editBox, "BOTTOMLEFT", -4, -6)
    hint:SetText(L["Chat_CopyBoxHint"])
end

-- Runs for every addon's link. The address is shown and never opened.
function RealUI_Chat:OnLinkClicked(link)
    local address = IsReadable(link, "string") and Text.GetAddress(link)
    if not address then return end

    if not dialog then CreateDialog() end
    dialog.address = address
    dialog:Show()
    dialog.editBox:SetText(address)
    dialog.editBox:SetFocus()
    dialog.editBox:HighlightText()
end

---------------------------------------------------------
-- Font
---------------------------------------------------------

local hasOurFont = _G.setmetatable({}, { __mode = "k" }) -- chat window -> true

--[[ Font file and outline only. The size is read back and handed on as it is: it
     belongs to Display Setup, the font scale and Blizzard's own menu, and all of
     them set it through FCF_SetChatWindowFontSize, which keeps file and outline.
     A window is not touched before the player picks something here. ]]
function RealUI_Chat:UpdateFont()
    local font = self.db.global.font
    -- nil without a choice, and for a font whose addon is gone
    local file = font.face ~= "default" and _G.LibStub("LibSharedMedia-3.0"):Fetch("font", font.face, true) or nil
    local outline = font.outline ~= "default" and font.outline or nil
    local isOurs = (file or outline) and true or nil

    local normalFile, _, normalOutline = _G.ChatFontNormal:GetFont()
    for _, name in _G.ipairs(_G.CHAT_FRAMES) do
        local chatFrame = _G[name]
        local _, size = chatFrame:GetFont()
        if size and (isOurs or hasOurFont[chatFrame]) then
            chatFrame:SetFont(file or normalFile, size, outline or normalOutline or "")
            hasOurFont[chatFrame] = isOurs
        end
    end
end

---------------------------------------------------------
-- Edit box
---------------------------------------------------------

-- Blizzard's is 32 high, Prat's 22. RealUI works out where chat stands from the
-- height it finds (RealUI.GetChatYOffset) and saves that, so for a player who
-- comes from Prat a box of 32 hangs into the Infobar.
local EDIT_BOX_HEIGHT = 22

local function UpdateEditBoxes()
    for _, name in _G.ipairs(_G.CHAT_FRAMES) do
        _G[name].editBox:SetHeight(EDIT_BOX_HEIGHT)
    end
end

---------------------------------------------------------
-- Lifecycle
---------------------------------------------------------

function RealUI_Chat:OnInitialize()
    self.db = _G.LibStub("AceDB-3.0"):New("RealUI_ChatDB", defaults, true)
end

function RealUI_Chat:OnEnable()
    -- The page in the settings says why it is off.
    for _, addon in _G.ipairs(OTHER_CHAT_ADDONS) do
        if _G.C_AddOns.IsAddOnLoaded(addon) then
            self:Disable()
            return
        end
    end

    for event in _G.next, MESSAGE_EVENTS do
        if _G.C_EventUtils.IsEventValid(event) then
            self:RegisterEvent(event, "OnMessage")
        end
    end
    _G.EventRegistry:RegisterCallback("SetItemRef", self.OnLinkClicked, self)

    local function UpdateWindows()
        self:UpdateFont()
        UpdateEditBoxes()
    end
    UpdateWindows()
    -- A window made later copies the size of another window, not its font, and has
    -- Blizzard's edit box.
    local function UpdateWindowsLater()
        _G.C_Timer.After(0, UpdateWindows)
    end
    _G.hooksecurefunc("FCF_OpenTemporaryWindow", UpdateWindowsLater)
    _G.hooksecurefunc("FCF_OpenNewWindow", UpdateWindowsLater)
end
