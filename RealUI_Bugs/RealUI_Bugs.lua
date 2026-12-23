local _, private = ...

-- Lua Globals --
-- luacheck: globals select tostring next
local GetAddOnMetadata = _G.C_AddOns and _G.C_AddOns.GetAddOnMetadata or _G.GetAddOnMetadata

local LTD, debugger = _G.LibStub("LibTextDump-1.0"), {}
local function GetDebugFrame(mod)
    if not debugger[mod] then
        local function save(buffer)
            _G.RealUI_Debug[mod] = buffer
        end
        debugger[mod] = LTD:New(("%s Debug Output"):format(mod), 640, 473, save)
        debugger[mod].numDuped = 0
        debugger[mod].prevLine = ""
    end
    return debugger[mod]
end

local RealUI = {}
function RealUI.Debug(mod, ...)
    local modDebug = GetDebugFrame(mod)

    local text = ""
    for i = 1, select("#", ...) do
        local arg = select(i, ...)
        text = text .. tostring(arg) .. "     "
    end
    if not _G.issecretvalue(text) then
        if modDebug.prevLine == text then
            modDebug.numDuped = modDebug.numDuped + 1
        else
            if modDebug.numDuped > 0 then
                modDebug:AddLine(("^^ Repeated %d %s ^^"):format(modDebug.numDuped, modDebug.numDuped == 1 and "time" or "times"))
                modDebug.numDuped = 0
            end
            modDebug:AddLine(text, "%H:%M:%S")
            modDebug.prevLine = text
        end
    end
end
function RealUI.GetDebug(mod)
    return function (...)
        return RealUI.Debug(mod, ...)
    end
end
_G.RealUI = RealUI

--local debug = RealUI.GetDebug("Bugs")
local errorFrame do
    errorFrame = _G.CreateFrame("Frame", "RealUI_ErrorFrame", _G.UIParent, "UIPanelDialogTemplate")
    errorFrame:SetClampedToScreen(true)
    errorFrame:SetMovable(true)
    errorFrame:SetSize(600, 400)
    errorFrame:SetPoint("CENTER")
    errorFrame:SetToplevel(true)
    errorFrame:Hide()

    errorFrame.Close = _G.RealUI_ErrorFrameClose
    errorFrame.Title:SetText(_G.LUA_ERROR)

    local dragArea = _G.CreateFrame("Frame", nil, errorFrame, "TitleDragAreaTemplate")
    dragArea:SetPoint("TOPLEFT")
    dragArea:SetPoint("BOTTOMRIGHT", errorFrame.Title)
    errorFrame.DragArea = dragArea

    local scrollFrame = _G.CreateFrame("ScrollFrame", nil, errorFrame, "ScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", dragArea, "BOTTOMLEFT", 10, -10)
    scrollFrame:SetPoint("BOTTOMRIGHT", -28, 44)
    _G.ScrollFrame_OnLoad(scrollFrame)
    errorFrame.ScrollFrame = scrollFrame

    local text = _G.CreateFrame("EditBox", nil, scrollFrame)
    text:SetSize(scrollFrame:GetSize())
    text:SetAutoFocus(false)
    text:SetMultiLine(true)
    text:SetMaxLetters(0)
    text:SetFontObject("GameFontHighlightSmall")
    text:SetScript("OnEscapePressed", _G.EditBox_ClearFocus)
    text:SetScript("OnEditFocusGained", function(dialog)
        dialog:HighlightText()
    end)
    scrollFrame:SetScrollChild(text)
    scrollFrame.Text = text

    local reload = _G.CreateFrame("Button", nil, errorFrame, "UIPanelButtonTemplate")
    reload:SetSize(96, 24)
    reload:SetText(_G.RELOADUI)
    reload:SetPoint("BOTTOMLEFT", 10, 10)
    reload:SetScript("OnClick", _G.ReloadUI)
    errorFrame.Reload = reload

    local index = errorFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    index:SetSize(70, 16)
    index:SetPoint("BOTTOM", 0, 16)
    errorFrame.IndexLabel = index

    local prevError = _G.CreateFrame("Button", nil, errorFrame)
    prevError:SetSize(32, 32)
    prevError:SetNormalTexture([[Interface\Buttons\UI-SpellbookIcon-PrevPage-Up]])
    prevError:SetPushedTexture([[Interface\Buttons\UI-SpellbookIcon-PrevPage-Down]])
    prevError:SetDisabledTexture([[Interface\Buttons\UI-SpellbookIcon-PrevPage-Disabled]])
    prevError:SetHighlightTexture([[Interface\Buttons\UI-Common-MouseHilight]], "ADD")
    prevError:SetPoint("RIGHT", index, "LEFT")
    prevError:SetScript("OnClick", function() errorFrame:ShowPrevious() end)
    errorFrame.PreviousError = prevError

    local nextError = _G.CreateFrame("Button", nil, errorFrame)
    nextError:SetSize(32, 32)
    nextError:SetNormalTexture([[Interface\Buttons\UI-SpellbookIcon-NextPage-Up]])
    nextError:SetPushedTexture([[Interface\Buttons\UI-SpellbookIcon-NextPage-Down]])
    nextError:SetDisabledTexture([[Interface\Buttons\UI-SpellbookIcon-NextPage-Disabled]])
    nextError:SetHighlightTexture([[Interface\Buttons\UI-Common-MouseHilight]], "ADD")
    nextError:SetPoint("LEFT", index, "RIGHT")
    nextError:SetScript("OnClick", function() errorFrame:ShowNext() end)
    errorFrame.NextError = nextError
end

local coreVersion
local versions = {
    nibRealUI_Config = "RealUI_Config-",
    nibRealUI_Dev = "RealUI_Dev-",
    RealUI_Bugs = "RealUI_Bugs-",
    RealUI_Chat = "RealUI_Chat-",
    RealUI_CombatText = "RealUI_CombatText-",
    RealUI_Inventory = "RealUI_Inventory-",
    RealUI_Skins = "RealUI_Skins-",
    RealUI_Tooltips = "RealUI_Tooltips-",
}

local CHAT_ERROR_FORMAT = [=[|cFFFF2020|Hgarrmission:error:%s|h[%s: %s]|h|r]=]
local ERROR_FORMAT = [[x%d |cFFFFFFFF %s|r
|cFFFFD200Stack:|r|cFFFFFFFF %s|r
|cFFFFD200Time:|r|cFFFFFFFF %s|r |cFFFFD200Index:|r|cFFFFFFFF %d/%d|r
|cFFFFD200Locals:|r
|cFFFFFFFF%s|r]]

local FormatError do
    -- RAID_CLASS_COLORS is built from the client's class list, and WoW
    -- Forever only has the original nine classes, so MONK and DEMONHUNTER are
    -- absent there. Fall back to Blizzard's own hex for the missing ones.
    local function classColor(token, fallback)
        local color = _G.RAID_CLASS_COLORS[token]
        return "|c" .. (color and color.colorStr or fallback)
    end
    local c = {
        ORANGE = classColor("DRUID", "ffff7c0a"),
        GREEN  = classColor("HUNTER", "ffaad372"),
        MINT   = classColor("MONK", "ff00ff98"),
        BLUE   = classColor("MAGE", "ff3fc7eb"),
        PINK   = classColor("PALADIN", "fff48cba"),
        PURPLE = classColor("DEMONHUNTER", "ffa330c9"),
        TAN    = classColor("WARRIOR", "ffc69b6d"),
        GRAY   = _G.GRAY_FONT_COLOR_CODE,
    }

    local GRAY = c.GRAY .. "%1|r"
    local IN_C = c.TAN .. "[C]|r" .. c.GRAY .. "|r"
    -- debuglocals() has written "name = value"; BugSack 12.1.2 also accepts
    -- "name=value", so the patterns below take either and print it spaced.
    -- %1 is the last character of the name (a word character, ")" of
    -- "(*temporary)" or "]" of "[1]"); requiring it keeps "==" from matching.
    local LOCAL_NAME = "([%w_%)%]]) ?= ?"
    local TYPE_BOOLEAN = "%1 = " .. c.PURPLE .. "%2|r"
    local TYPE_NUMBER  = "%1 = " .. c.ORANGE .. "%2|r"
    local TYPE_STRING  = "%1 = " .. c.BLUE .. "\"%2\"|r"
    local TYPE_TABLE   = "%1 = "
    local TYPE_FUNCTION   = "%1 = " .. c.PINK .. "%2|r"
    local FILE_TEMPLATE   = GRAY .. c.MINT .. "%2|r\\%3:" .. c.GREEN .. "%4|r" .. c.GRAY .. "%5|r%6"
    local STRING_TEMPLATE = c.GRAY .. "%1[string |r" .. c.BLUE .. "\"%2\"|r" .. c.GRAY .. "]|r:" .. c.GREEN .. "%3|r" .. c.GRAY .. "%4|r%5"
    local NAME_TEMPLATE   = c.PINK .. "'%1'|r"

    local function FindRealUI(msg)
        for name, version in next, versions do
            msg = msg:gsub(name, version)
        end
        return msg:gsub("nibRealUI", coreVersion)
    end

    function FormatError(msg)
        msg = msg and _G.tostring(msg)
        if not msg then return "None" end

        if coreVersion then
            msg = FindRealUI(msg)
        end

        msg = msg:gsub("%.%.%.[IA]?[nd]?[td]?[eO]?[rn]?[fs]?a?c?e?\\", "")
        msg = msg:gsub("Interface\\", "")
        msg = msg:gsub("AddOns\\(.-%.[lx][um][al])", "%1")
        msg = msg:gsub("{\n%s*}", "{}")
        msg = msg:gsub("\n%s", "\n    ")
        msg = msg:gsub("%(%*temporary%)", GRAY)
        msg = msg:gsub("%[C%]:%-?%d?", IN_C)
        msg = msg:gsub(LOCAL_NAME .. "([ftn][ari][lu]s?e?)", TYPE_BOOLEAN)
        msg = msg:gsub(LOCAL_NAME .. "([0-9%.%-]+)", TYPE_NUMBER)
        msg = msg:gsub(LOCAL_NAME .. "\"([^\"]+)\"", TYPE_STRING)
        msg = msg:gsub(LOCAL_NAME .. "<(function)> defined", TYPE_FUNCTION)
        msg = msg:gsub(LOCAL_NAME .. "<table>", TYPE_TABLE)
        msg = msg:gsub("(<[a-z]+>)", GRAY)
        msg = msg:gsub("(<?)([%a!_]+)\\(.-%.[lx][um][al]):(%d+)(>?)(:?)", FILE_TEMPLATE)
        msg = msg:gsub("(<?)%[string \"(.-)\"]:(%d+)(>?)(:?)", STRING_TEMPLATE)
        msg = msg:gsub("[`]([^`]+)'", NAME_TEMPLATE)

        return msg
    end
end

-- BugGrabber is embedded, but its load bails out when a standalone !BugGrabber
-- is enabled for this character (asked by GUID) and already loaded (the RealUI
-- patch in Libs/!BugGrabber/BugGrabber.lua). Tolerate its absence here rather
-- than throwing from every error-frame path.
local function GetErrorDB()
    return _G.BugGrabber and _G.BugGrabber:GetDB() or {}
end

function errorFrame:ChangeDisplayedIndex(delta)
    local errors = GetErrorDB()
    self.index = _G.Clamp(self.index + delta, 0, #errors)

    self:Update()
end

function errorFrame:ShowPrevious()
    self:ChangeDisplayedIndex(-1);
end

function errorFrame:ShowNext()
    self:ChangeDisplayedIndex(1);
end

function errorFrame:ShowError(err)
    local errors = GetErrorDB()
    if not err then
        if not self.index then
            self.index = #errors
        end
    elseif _G.type(err) == "string" then
        local errorObject = _G.BugGrabber and _G.BugGrabber:GetErrorByID(err)

        if errorObject ~= errors[self.index] then
            for i = 1, #errors do
                if errorObject == errors[i] then
                    self.index = i
                    break
                end
            end
        end
    end

    if not self:IsShown() then
        self:Show()
    else
        self:Update()
    end
end

local function GetNavigationButtonEnabledStates(count, index)
    -- Returns indicate whether navigation for "previous" and "next" should be enabled, respectively.
    if count > 1 then
        return index > 1, index < count;
    end

    return false, false;
end

function errorFrame:Update()
    local errors = GetErrorDB()
    local numErrors = #errors
    if not self.index then
        self.index = numErrors
    end

    local previousEnabled, nextEnabled = GetNavigationButtonEnabledStates(numErrors, self.index)
    self.PreviousError:SetEnabled(previousEnabled)
    self.NextError:SetEnabled(nextEnabled)

    self.IndexLabel:SetText(("%d / %d"):format(self.index, numErrors))


    if numErrors > 0 then
        local err = errors[self.index]
        local editbox = self.ScrollFrame.Text
        local msg, stack, locals = FormatError(err.message), FormatError(err.stack), FormatError(err.locals)

        -- BugGrabberDB is shared: an entry another display stored (BugSack 12.1.12's received bugs, in
        -- the session before Init.lua's disable takes effect) can lack counter or time.
        editbox:SetText(ERROR_FORMAT:format(err.counter or 1, msg, stack, err.time or "?", self.index, numErrors, locals))
        editbox:HighlightText(0, 0)
        editbox:SetCursorPosition(0)
    end
end

local lastSeen, threshold = {}, 2
function errorFrame:BugGrabber_BugGrabbed(tableID)
    local now = _G.time()

    if not lastSeen[tableID] or (now - lastSeen[tableID]) > threshold then
        lastSeen[tableID] = now
        local trimmedID = tableID:sub(8) -- Trim away "table: "
        _G.print(CHAT_ERROR_FORMAT:format(trimmedID, _G.LUA_ERROR, trimmedID))

        if self:IsShown() then
            self:Update()
        end
    end
end


function errorFrame.ADDON_LOADED(addon)
    if not _G.RealUI_Storage then
        _G.RealUI_Storage = {}
    end
    if not _G.RealUI_Debug then
        _G.RealUI_Debug = {}
    end

    if versions[addon] then
        local version = GetAddOnMetadata(addon, "Version")
        versions[addon] = versions[addon]..version
    end

    if addon == "nibRealUI" then
        coreVersion = GetAddOnMetadata(addon, "Version")
        coreVersion = "RealUI_Core-"..coreVersion
        _G.RealUI_Storage.nibRealUI = {}
        _G.RealUI_Storage.nibRealUI.nibRealUIDB = _G.nibRealUIDB
    end

    if addon == "Blizzard_DebugTools" then
        _G.FrameStackTooltip:HookScript("OnTooltipSetFramestack", private.SetFramestack)
    end
end

-- B274: the bundled BugGrabber has a listener list of its own, so an error does
-- not go through Blizzard's EventRegistry. A standalone !BugGrabber has not.
if _G.BugGrabber and _G.BugGrabber.AddListener then
    _G.BugGrabber:AddListener(errorFrame, function(tableID)
        errorFrame:BugGrabber_BugGrabbed(tableID)
    end)
else
    _G.EventRegistry:RegisterCallback("BugGrabber.BugGrabbed", errorFrame.BugGrabber_BugGrabbed, errorFrame)
    _G.EventRegistry:TriggerEvent("BugGrabber.DisplayRegistered")
end
errorFrame:RegisterEvent("ADDON_LOADED")
errorFrame:SetScript("OnEvent", function(dialog, event, ...)
    if dialog[event] then
        dialog[event](...)
    end
end)

errorFrame:SetScript("OnShow", function(dialog)
    dialog:Update()
end)

_G.hooksecurefunc("SetItemRef", function(link, _, _, frame)
    local _, option, errorID = _G.strsplit(":", link)
    if option == "error" then
        return errorFrame:ShowError(errorID)
    end
end)


_G.SLASH_ERROR1 = '/error'
function _G.SlashCmdList.ERROR(str)
    errorFrame:ShowError()
end

_G.SLASH_DEBUG1 = "/debug"
function _G.SlashCmdList.DEBUG(mod, editBox)
    _G.print("/debug", mod, editBox)
    if mod == "" then
        -- TODO: Make this show a frame w/ buttons to specific debugs
        for k, v in next, debugger do
            _G.print(k, debugger[k]:Lines())
        end
    else
        local modDebug = GetDebugFrame(mod)

        if mod == "test" then
            _G.print("Generating test...")
            for i = 1, 100 do
                modDebug:AddLine("Test line "..i.." WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW")
                --modDebug:AddLine("Test line "..i)
            end
        end
        if modDebug:Lines() == 0 then
            modDebug:AddLine("Nothing to report.")
            modDebug:Display()
            modDebug:Clear()
            return
        end
        modDebug:Display()
    end
end
