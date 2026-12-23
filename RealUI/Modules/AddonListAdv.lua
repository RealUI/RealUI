-- Credit to Sylvanaar's ACP for much of this code.
local _, private = ...

-- Lua Globals --
-- luacheck: globals next unpack table wipe tinsert

-- RealUI --
local RealUI = private.RealUI
local MenuFrame = RealUI:GetModule("MenuFrame")
local dbc, dbk, dbg

local MODNAME = "AddonListAdv"
local AddonListAdv = RealUI:NewModule(MODNAME, "AceEvent-3.0")

local LoggedIn = false
local classInfo = RealUI.charInfo.class

local function OnSaveAs(self)
    local popup;
    if self:GetParent():GetName() == "UIParent" then
        popup = self
    else
        popup = self:GetParent()
    end
    local text = _G.strtrim(_G[popup:GetName() .. "EditBox"]:GetText())
    if text ~= "" then
        if AddonListAdv.renamingSet then
            AddonListAdv:RenameSet(AddonListAdv.renamingSet, text)
        else
            AddonListAdv:NewSet(text)
        end
    end
    popup:Hide()
end

_G.StaticPopupDialogs["ALA_SaveAs"] = {
    text = _G.GEARSETS_POPUP_TEXT,
    button1 = _G.YES,
    button2 = _G.CANCEL,
    OnAccept = OnSaveAs,
    EditBoxOnEnterPressed = OnSaveAs,
    EditBoxOnEscapePressed = function(editbox)
        editbox:GetParent():Hide()
    end,
    timeout = 0,
    hideOnEscape = 1,
    exclusive = 1,
    whileDead = 1,
    hasEditBox = 1,
    maxLetters = 16,
    preferredIndex = 3,
}

_G.StaticPopupDialogs["ALA_DeleteSet"] = {
    text = "Delete the AddOn set [%s]?",
    button1 = _G.DELETE,
    button2 = _G.CANCEL,
    OnAccept = function(self, setName)
        AddonListAdv:DeleteSet(setName)
    end,
    timeout = 0,
    hideOnEscape = 1,
    exclusive = 1,
    whileDead = 1,
    preferredIndex = 3,
}

local RealUISet = {
    name = "RealUI",
    "BadBoy",
    "BadBoy_CCleaner",
    "BadBoy_Guilded",
    "Grid2",
    "Grid2Options",
    "Grid2RaidDebuffs",
    "Grid2RaidDebuffsOptions",
    "RealUI",
    "RealUI_ActionBars",
    "RealUI_Nameplates",
    "RealUI_Config",
    "RealUI_Bugs",
    "RealUI_Inventory",
    "RealUI_Skins",
    "RealUI_Tooltips",
    "Skada",
}

--------------
---- Sets ----
--------------
local function GetSet(name)
    --print("GetSet", name)
    if name == RealUISet.name then
        return RealUISet
    elseif name == classInfo.locale then
        if not dbk[1] then
            dbk[1] = {["name"] = classInfo.locale}
        end
        return dbk[1]
    else
        local set, db
        for k, v in next, {dbg, dbc} do
            local setIndex = 0
            repeat
                setIndex = setIndex + 1
                set = v[setIndex]
                --print("repeat", setIndex, v, dbg)
            until not set or set.name == name
            if set then
                db = v
                break
            end
        end
        return set, db
    end
end

local function IsNameTaken(name)
    if GetSet(name) then
        _G.print(("There is already a set [%s]."):format(name))
        return true
    end
end

-- The character picked in the AddOn list's own dropdown, the way Blizzard's
-- buttons use it: nil is "All". Without a character C_AddOns switches the addon
-- for everyone. (The dropdown's GetSelectionData returns the wrong value, so
-- this reads the selections themselves.)
local function GetSelectedCharacter()
    local _, _, selections = _G.AddonList.Dropdown:CollectSelectionData()
    local selected = selections[1] and selections[1]:GetData()
    if selected == "All" then return nil end
    return selected or _G.UnitGUID("player")
end

function AddonListAdv:NewSet(name)
    if IsNameTaken(name) then return end
    table.insert(dbc, {["name"] = name,})
    self:SaveSet(name)
end

function AddonListAdv:SaveSet(name)
    --print("SaveSet", name)
    local set = GetSet(name)

    for i = #set, 1, -1 do
        set[i] = nil
    end

    for i = 1, _G.C_AddOns.GetNumAddOns() do
        local addonName, _, _, loadable = _G.C_AddOns.GetAddOnInfo(i)
        --print("SaveSet4", addonName, enabled)
        if loadable then
            table.insert(set, addonName)
        end
    end

    _G.print(("Set [%s] Saved."):format(set.name))
end

function AddonListAdv:UnloadSet(set)
    --print("UnloadSet", set)
    if _G.type(set) ~= "table" then
        set = GetSet(set)
    end

    local character = GetSelectedCharacter()
    for i = 1, #set do
        --print("UnloadSet:", set[i])
        if _G.C_AddOns.GetAddOnInfo(set[i]) then
            _G.C_AddOns.DisableAddOn(set[i], character)
        end
    end

    _G.print(("Set [%s] Unloaded."):format(set.name))
    _G.AddonList_Update()
end

function AddonListAdv:DeleteSet(set)
    --print("DeleteSet", set)
    local db
    if _G.type(set) ~= "table" then
        set, db = GetSet(set)
    end

    local setName = set.name
    for i = 1, #db do
        if db[i] == set then
            table.remove(db, i)
        end
    end

    _G.print(("Set [%s] Deleted."):format(setName))
end

function AddonListAdv:ClearSelectionAndLoadSet(name)
    --print("ClearSelectionAndLoadSet", name)
    local set = GetSet(name)

    _G.C_AddOns.DisableAllAddOns(GetSelectedCharacter())
    self:LoadSet(set)
end

function AddonListAdv:LoadSet(set)
    --print("LoadSet", set)
    if _G.type(set) ~= "table" then
        set = GetSet(set)
    end

    local character = GetSelectedCharacter()
    for i = 1, #set do
        --print("LoadSet: name", set[i])
        if _G.C_AddOns.GetAddOnInfo(set[i]) then
            _G.C_AddOns.EnableAddOn(set[i], character)
        end
    end

    _G.print(("Set [%s] Loaded."):format(set.name))
    _G.AddonList_Update()
end
function AddonListAdv:RenameSet(oldName, name)
    if name == oldName or IsNameTaken(name) then return end
    local set = GetSet(oldName)
    set.name = name

    _G.print(("Set [%s] renamed to [%s]."):format(oldName, set.name))
end

local setsButton = _G.CreateFrame("Button", nil, _G.AddonList, "UIPanelButtonTemplate")
_G.Aurora.Skin.UIPanelButtonTemplate(setsButton)
setsButton:SetSize(100, 22)
setsButton:SetText(_G.WARDROBE_SETS)
setsButton:SetPoint("LEFT", _G.AddonList.Dropdown, "RIGHT", 10, 0)
setsButton:SetScript("OnClick", function(dialog)
    MenuFrame:Open(dialog, "BOTTOMRIGHT", dialog:GetMenu())
end)

local function GetSetOptions(setName)
    local menu = {
        {text = setName,
            isTitle = true
        },
        {text = "Load",
            func = function() AddonListAdv:ClearSelectionAndLoadSet(setName) end
        },
        {text = "Add to current selection",
            func = function() AddonListAdv:LoadSet(setName) end
        },
        {text = "Remove from current selection",
            func = function() AddonListAdv:UnloadSet(setName) end
        },
    }

    if setName ~= RealUISet.name then
        table.insert(menu, 2, {
            text = "Save",
            func = function() AddonListAdv:SaveSet(setName) end
        })
    end

    if setName ~= RealUISet.name and setName ~= classInfo.locale then
        table.insert(menu, {
            text = "Delete",
            func = function() _G.StaticPopup_Show("ALA_DeleteSet", setName, nil, setName) end
        })

        table.insert(menu, {
            text = "Rename",
            func = function()
                AddonListAdv.renamingSet = setName
                _G.StaticPopup_Show("ALA_SaveAs", setName)
            end
        })
    end
    return menu
end

local accountTitle = {
    text = "Account Sets",
    isTitle = true,
}
-- Count only addons that exist on disk: the set keeps optional entries (Grid2,
-- user-installed extras) without over-reporting when they aren't installed.
local function CountInstalled(set)
    local count = 0
    for i = 1, #set do
        if _G.C_AddOns.GetAddOnInfo(set[i]) then
            count = count + 1
        end
    end
    return count
end

local setRealUI = {
    text = ("%s (%d)"):format(RealUISet.name, CountInstalled(RealUISet)),
    menuList = GetSetOptions(RealUISet.name)
}
local setClass = {
    text = classInfo.locale,
    menuList = GetSetOptions(classInfo.locale)
}
local characterTitle = {
    text = ("%s %s"):format(RealUI.charInfo.name, _G.WARDROBE_SETS),
    isTitle = true,
}
local setNew = {
    text = _G.PAPERDOLL_NEWEQUIPMENTSET,
    func = function()
        AddonListAdv.renamingSet = nil
        _G.StaticPopup_Show("ALA_SaveAs")
    end,
}

local menuList = {}
function setsButton:GetMenu()
    wipe(menuList)

    tinsert(menuList, accountTitle)
    tinsert(menuList, setRealUI)

    -- Class --
    local count
    if dbk and dbk[1] then
        count = #dbk[1]
    else
        count = 0
    end
    setClass.text = ("%s (%d)"):format(classInfo.locale, count)
    tinsert(menuList, setClass)

    -- Global --
    for i = 1, #dbg do
        if dbg and dbg[i] then
            count = #dbg[i]
        else
            count = 0
        end

        tinsert(menuList, {
            text = ("%s (%d)"):format(dbg[i].name, count),
            menuList = GetSetOptions(dbg[i].name)
        })
    end


    --[[ Character Sets ]]--
    tinsert(menuList, characterTitle)
    for i = 1, #dbc do
        if dbc and dbc[i] then
            count = #dbc[i]
        else
            count = 0
        end

        tinsert(menuList, {
            text = ("%s (%d)"):format(dbc[i].name, count),
            menuList = GetSetOptions(dbc[i].name)
        })
    end

    tinsert(menuList, setNew)

    return menuList
end


-----------------------
function AddonListAdv:RefreshMod()
    if not RealUI:GetModuleEnabled(MODNAME) then return end
end

function AddonListAdv:PLAYER_ENTERING_WORLD()
    --self:ScheduleTimer("UpdatePlayerLocation", 1)
end

function AddonListAdv:PLAYER_LOGIN()
    LoggedIn = true
    self:RefreshMod()
end

function AddonListAdv:OnInitialize()
    self.db = RealUI.db:RegisterNamespace(MODNAME)
    self.db:RegisterDefaults({
        char = {
        },
        class = {
        },
        global = {
        },
    })
    dbc = self.db.char
    dbk = self.db.class
    dbg = self.db.global

    if dbg[1] and dbg[1].name == "RealUI" then
        dbg[1] = nil
    end

    if RealUI.isDev then
        local function AddOptDeps(optDeps)
            for i = 1, #optDeps do
                RealUISet[#RealUISet + 1] = optDeps[i]
            end
        end

        AddOptDeps({_G.C_AddOns.GetAddOnOptionalDependencies("RealUI")})
        AddOptDeps({_G.C_AddOns.GetAddOnOptionalDependencies("RealUI_Config")})
        AddOptDeps({_G.C_AddOns.GetAddOnOptionalDependencies("RealUI_Bugs")})
        AddOptDeps({_G.C_AddOns.GetAddOnOptionalDependencies("RealUI_Skins")})
        AddOptDeps({_G.C_AddOns.GetAddOnOptionalDependencies("RealUI_Tooltips")})
    end

    self:SetEnabledState(true)
    self:RegisterEvent("PLAYER_LOGIN")
end

function AddonListAdv:OnEnable()
    self:RegisterEvent("PLAYER_ENTERING_WORLD")
    if LoggedIn then self:RefreshMod() end
end

function AddonListAdv:OnDisable()
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
end
