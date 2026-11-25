local _, private = ...

-- Lua Globals --
-- luacheck: globals next type pairs _G

-- RealUI --
local RealUI = private.RealUI
local debug = RealUI.GetDebug("CharacterInit")

-- Character Initialization System
-- Handles character-specific setup, role-based defaults, and chat frame positioning

local CharacterInit = {}
RealUI.CharacterInit = CharacterInit

-- Get player role based on specialization
local function GetPlayerRole()
    local role
    -- Spec roles only mean something under the ChrSpecialization system.
    -- Forever's classic preset uses talent tabs, where spec index 1 is the
    -- first talent tree and its "role" is not the player's. Fall back to the
    -- group role there, as PlayerUtil.IsPlayerEffectivelyTank does.
    if _G.GetSpecializationSystem() == _G.Enum.SpecializationSystem.ChrSpecialization then
        local spec = _G.C_SpecializationInfo.GetSpecialization()
        if not spec then
            return "DPS" -- Default to DPS if no spec
        end
        role = _G.GetSpecializationRole(spec)
    else
        role = _G.UnitGroupRolesAssigned("player")
    end

    if role == "HEALER" then
        return "HEALER"
    elseif role == "TANK" then
        return "TANK"
    else
        return "DPS"
    end
end

-- Initialize character-specific configuration
function CharacterInit:Initialize()
    if not RealUI.db then
        return false
    end

    -- Ensure character data structure exists
    if not RealUI.db.char then
        RealUI.db.char = {}
    end

    local charData = RealUI.db.char

    -- Initialize character init data
    if not charData.init then
        charData.init = {
            installStage = 0,
            initialized = false,
            needchatmoved = true
        }
    end

    -- Initialize layout data
    if not charData.layout then
        charData.layout = {
            current = 1,
            spec = {}
        }
    end

    debug("Character data initialized")
    return true
end

-- Apply default settings based on character role
function CharacterInit:ApplyRoleDefaults()
    if not RealUI.db then
        return
    end

    local role = GetPlayerRole()
    local charData = RealUI.db.char

    if not charData or not charData.layout then
        return
    end

    -- Set default layout based on role
    if role == "HEALER" then
        charData.layout.current = 2 -- Healing layout
        debug("Applied HEALER defaults - Layout 2")
    else
        charData.layout.current = 1 -- DPS/Tank layout
        debug("Applied", role, "defaults - Layout 1")
    end

    -- Map ALL specs to their correct layout based on role, not just current
    for specIndex = 1, #RealUI.charInfo.specs do
        local specRole = RealUI.charInfo.specs[specIndex].role
        charData.layout.spec[specIndex] = (specRole == "HEALER") and 2 or 1
    end

    -- Update layout manager if available
    if RealUI.LayoutManager then
        RealUI.LayoutManager:SwitchToLayout(charData.layout.current)
    end
end

-- Setup chat frame positioning.
-- @param force boolean|nil  B126: place the chat frame regardless of the
--   `needchatmoved` flag. The install wizard passes this.
--
-- `needchatmoved` means "this character has never had its chat placed by ANY
-- version of RealUI", and `FinalMigrations.lua:125-126` sets it false for every
-- upgrading character. It was being used as though it meant "this character is
-- already on the current default", and those stopped being the same thing the
-- moment the default moved (beta 6, chat clearing the Infobar).
--
-- The result: a 3.4.0 character ran the install wizard, the wizard called this,
-- it returned on the flag, and the chat frame stayed at its 3.4.0 position — so
-- the new-defaults nudge correctly offered "Chat sits clear of the Infobar"
-- immediately after a wizard that was supposed to have handled it. Finishing the
-- wizard IS the moment chat should be placed, unconditionally.
function CharacterInit:SetupChatFrames(force)
    if not RealUI.db or not RealUI.db.char then
        return
    end

    local charData = RealUI.db.char

    -- Check if chat frames need to be positioned
    if not charData.init then
        return
    end
    if not force and not charData.init.needchatmoved then
        return
    end

    -- Position chat frames based on layout
    local layout = charData.layout and charData.layout.current or 1

    -- Get default chat frame
    local chatFrame = _G.ChatFrame1
    if not chatFrame then
        return
    end

    -- Clear any existing points
    chatFrame:ClearAllPoints()

    -- Position based on layout, clearing the Infobar at any scale (B66)
    chatFrame:SetPoint("BOTTOMLEFT", _G.UIParent, "BOTTOMLEFT", 6, RealUI.GetChatYOffset(layout))

    -- Set chat frame size
    chatFrame:SetFrameLevel(15)
    chatFrame:SetHeight(145)
    chatFrame:SetWidth(400)
    chatFrame:SetUserPlaced(true)
    _G.FCF_SavePositionAndDimensions(chatFrame)

    -- Mark chat as moved
    charData.init.needchatmoved = false

    debug("Chat frames positioned for layout", layout)
end

-- Complete character initialization
function CharacterInit:Complete()
    if not RealUI.db or not RealUI.db.char then
        return
    end

    local charData = RealUI.db.char

    if charData.init then
        charData.init.initialized = true
        charData.init.installStage = -1
    end

    debug("Character initialization completed")
end

-- Check if character is initialized
function CharacterInit:IsInitialized()
    if not RealUI.db or not RealUI.db.char then
        return false
    end

    local charData = RealUI.db.char
    return charData.init and charData.init.initialized
end

-- Reset character initialization
function CharacterInit:Reset()
    if not RealUI.db or not RealUI.db.char then
        return
    end

    local charData = RealUI.db.char

    if charData.init then
        charData.init.initialized = false
        charData.init.installStage = 0
        charData.init.needchatmoved = true
    end

    debug("Character initialization reset")
end

-- Get character information
function CharacterInit:GetCharacterInfo()
    local name = RealUI.charInfo.name
    local realm = RealUI.charInfo.realm -- ruleset name on Forever (Init.lua)
    local class = _G.UnitClass("player")
    local role = GetPlayerRole()
    local level = _G.UnitLevel("player")

    return {
        name = name,
        realm = realm,
        class = class,
        role = role,
        level = level,
        fullName = name .. "-" .. realm
    }
end

-- Register character in profile system
function CharacterInit:RegisterCharacter()
    if not RealUI.db or not RealUI.db.profile then
        return
    end

    local profile = RealUI.db.profile

    if not profile.registeredChars then
        profile.registeredChars = {}
    end

    local charInfo = self:GetCharacterInfo()
    local charKey = charInfo.fullName

    -- Register character if not already registered
    if not profile.registeredChars[charKey] then
        profile.registeredChars[charKey] = {
            name = charInfo.name,
            realm = charInfo.realm,
            class = charInfo.class,
            role = charInfo.role,
            level = charInfo.level,
            lastSeen = _G.time()
        }

        debug("Character registered:", charKey)
    else
        -- Update last seen time
        profile.registeredChars[charKey].lastSeen = _G.time()
    end
end

-- Perform full character setup
-- @param force boolean|nil  B126: passed through to SetupChatFrames so the
--   install wizard places chat regardless of the `needchatmoved` flag.
function CharacterInit:Setup(force)
    -- Initialize character data
    self:Initialize()

    -- Apply initial settings (from old setup system)
    self:ApplyInitialSettings()

    -- Apply role-based defaults
    self:ApplyRoleDefaults()

    -- Setup chat frames
    self:SetupChatFrames(force)

    -- Register character
    self:RegisterCharacter()

    -- Mark as complete
    self:Complete()

    debug("Full character setup completed")
end

-- Apply initial character settings (from old setup system)
function CharacterInit:ApplyInitialSettings()
    debug("Applying initial settings")

    -- Lock chat frames
    for i = 1, 10 do
        local cf = _G["ChatFrame"..i]
        if cf then
            _G.FCF_SetLocked(cf, 1)
        end
    end

    -- Set all chat channels to color player names by class
    for k, v in next, _G.CHAT_CONFIG_CHAT_LEFT do
        _G.ToggleChatColorNamesByClassGroup(true, v.type)
    end
    for iCh = 1, 15 do
        _G.ToggleChatColorNamesByClassGroup(true, "CHANNEL"..iCh)
    end

    -- Make Chat windows transparent
    _G.SetChatWindowAlpha(1, 0)
    _G.SetChatWindowAlpha(2, 0)

    -- Character-specific CVars: the same list as InstallWizard:ApplyCharacterCVars.
    -- nameplateShowAll is stored per account (retail 12.1.5) and is set only by
    -- the wizard's account step on a first-time account (X9), not here. A CVar
    -- the client does not have (nameplateMotion and useCompactPartyFrames on
    -- retail 12.1.5) is skipped: C_CVar.GetCVarInfo returns nothing for it.
    local characterCVars = {
        -- Nameplates
        ["nameplateMotion"] = 1,          -- Stacking Nameplates
        ["nameplateShowSelf"] = 0,        -- Hide Personal Resource Display

        -- Combat
        ["displaySpellActivationOverlays"] = 1,    -- Turn on Spell Alerts

        -- Raid/Party
        ["useCompactPartyFrames"] = 1,    -- Raid-style party frames

        -- Quality of Life
        ["autoLootDefault"] = 1,          -- Turn on Auto Loot
    }

    for cvar, value in next, characterCVars do
        if _G.C_CVar.GetCVarInfo(cvar) ~= nil then
            _G.SetCVar(cvar, value)
        else
            debug("CVar not on this client, skipped:", cvar)
        end
    end

    debug("Initial settings applied")
end

