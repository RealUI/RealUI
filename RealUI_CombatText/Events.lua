local _, private = ...

-- RealUI --
local RealUI = _G.RealUI

-- Libs --
local Aurora = _G.Aurora
local Color = Aurora.Color

-- Message type to color mapping
-- Physical damage: red, Spell damage: purple, Healing: green, Miss types: white
local MESSAGE_TYPE_COLORS = {
    -- Physical damage
    DAMAGE          = Color.Create(1, 0.1, 0.1),
    DAMAGE_CRIT     = Color.Create(1, 0.1, 0.1),
    DAMAGE_SHIELD   = Color.Create(1, 0.1, 0.1),
    SPLIT_DAMAGE    = Color.Create(1, 0.1, 0.1),

    -- Spell damage
    SPELL_DAMAGE      = Color.Create(0.79, 0.3, 0.85),
    SPELL_DAMAGE_CRIT = Color.Create(0.79, 0.3, 0.85),

    -- Healing
    HEAL               = Color.green,
    HEAL_CRIT          = Color.green,
    PERIODIC_HEAL      = Color.green,
    PERIODIC_HEAL_CRIT = Color.green,
    HEAL_ABSORB           = Color.green,
    PERIODIC_HEAL_ABSORB  = Color.green,
    HEAL_CRIT_ABSORB      = Color.green,
    ABSORB_ADDED          = Color.green,

    -- Miss types
    MISS    = Color.white,  DODGE   = Color.white,  PARRY    = Color.white,
    EVADE   = Color.white,  IMMUNE  = Color.white,  DEFLECT  = Color.white,
    BLOCK   = Color.white,  ABSORB  = Color.white,  RESIST   = Color.white,
    SPELL_MISS    = Color.white,  SPELL_DODGE   = Color.white,
    SPELL_PARRY   = Color.white,  SPELL_EVADE   = Color.white,
    SPELL_IMMUNE  = Color.white,  SPELL_DEFLECT = Color.white,
    SPELL_REFLECT = Color.white,  SPELL_BLOCK   = Color.white,
    SPELL_ABSORB  = Color.white,  SPELL_RESIST  = Color.white,
}
private.MESSAGE_TYPE_COLORS = MESSAGE_TYPE_COLORS

-- Scroll area routing: damage → "outgoing", healing → "incoming", other → "notification"
local SCROLL_AREA_ROUTING = {
    -- Damage → outgoing
    DAMAGE          = "outgoing",
    DAMAGE_CRIT     = "outgoing",
    SPELL_DAMAGE      = "outgoing",
    SPELL_DAMAGE_CRIT = "outgoing",
    DAMAGE_SHIELD   = "outgoing",
    SPLIT_DAMAGE    = "outgoing",

    -- Healing → incoming
    HEAL               = "incoming",
    HEAL_CRIT          = "incoming",
    PERIODIC_HEAL      = "incoming",
    PERIODIC_HEAL_CRIT = "incoming",
    HEAL_ABSORB           = "incoming",
    PERIODIC_HEAL_ABSORB  = "incoming",
    HEAL_CRIT_ABSORB      = "incoming",
    ABSORB_ADDED          = "incoming",

    -- Miss types → notification
    MISS    = "notification",  DODGE   = "notification",  PARRY    = "notification",
    EVADE   = "notification",  IMMUNE  = "notification",  DEFLECT  = "notification",
    BLOCK   = "notification",  ABSORB  = "notification",  RESIST   = "notification",
    SPELL_MISS    = "notification",  SPELL_DODGE   = "notification",
    SPELL_PARRY   = "notification",  SPELL_EVADE   = "notification",
    SPELL_IMMUNE  = "notification",  SPELL_DEFLECT = "notification",
    SPELL_REFLECT = "notification",  SPELL_BLOCK   = "notification",
    SPELL_ABSORB  = "notification",  SPELL_RESIST  = "notification",

    -- Energize → notification
    ENERGIZE          = "notification",
    PERIODIC_ENERGIZE = "notification",
}
private.SCROLL_AREA_ROUTING = SCROLL_AREA_ROUTING

-- Crit types that use sticky display
local CRIT_TYPES = {
    DAMAGE_CRIT        = true,
    SPELL_DAMAGE_CRIT  = true,
    HEAL_CRIT          = true,
    PERIODIC_HEAL_CRIT = true,
    HEAL_CRIT_ABSORB   = true,
}
private.CRIT_TYPES = CRIT_TYPES

-- Hits and heals that were partly blocked, absorbed or resisted: the game's own
-- text for the reduced part, such as "(%d absorbed)". The part is a short number
-- here, so it goes in as text.
local REDUCED_TEXT = {
    BLOCK  = _G.BLOCK_TRAILER,   SPELL_BLOCK  = _G.BLOCK_TRAILER,
    ABSORB = _G.ABSORB_TRAILER,  SPELL_ABSORB = _G.ABSORB_TRAILER,
    RESIST = _G.RESIST_TRAILER,  SPELL_RESIST = _G.RESIST_TRAILER,

    HEAL_ABSORB          = _G.ABSORB_TRAILER,
    PERIODIC_HEAL_ABSORB = _G.ABSORB_TRAILER,
    HEAL_CRIT_ABSORB     = _G.ABSORB_TRAILER,
}
for messageType, text in _G.next, REDUCED_TEXT do
    REDUCED_TEXT[messageType] = text:gsub("%%(%d*%$?)d", "%%%1s")
end

-- Sets for categorizing message types
local DAMAGE_TYPES = {
    DAMAGE = true, DAMAGE_CRIT = true,
    SPELL_DAMAGE = true, SPELL_DAMAGE_CRIT = true,
    DAMAGE_SHIELD = true, SPLIT_DAMAGE = true,
}

local HEAL_TYPES = {
    HEAL = true, HEAL_CRIT = true,
    PERIODIC_HEAL = true, PERIODIC_HEAL_CRIT = true,
    HEAL_ABSORB = true, PERIODIC_HEAL_ABSORB = true,
    HEAL_CRIT_ABSORB = true, ABSORB_ADDED = true,
}

local MISS_TYPES = {
    MISS = true, DODGE = true, PARRY = true, EVADE = true,
    IMMUNE = true, DEFLECT = true, BLOCK = true, ABSORB = true, RESIST = true,
    SPELL_MISS = true, SPELL_DODGE = true, SPELL_PARRY = true,
    SPELL_EVADE = true, SPELL_IMMUNE = true, SPELL_DEFLECT = true,
    SPELL_REFLECT = true, SPELL_BLOCK = true, SPELL_ABSORB = true,
    SPELL_RESIST = true,
}

local ENERGIZE_TYPES = {
    ENERGIZE = true,
    PERIODIC_ENERGIZE = true,
}

-- The amounts are secret values. They can be shown, but not compared, added up or
-- used as a table key, so they are kept as they are until the line is drawn.

-- Is there an amount to show? In game it is hidden; the preview uses plain numbers.
-- A hit that was avoided completely carries nothing hidden.
local function HasAmount(value)
    return RealUI.isSecret(value) or (type(value) == "number" and value > 0)
end

-- messageType: event payload of COMBAT_TEXT_UPDATE, never secret
-- desc1 to desc3: from C_CombatText.GetCurrentEventInfo()
--   Damage:   desc1=amount
--   Heals:    desc1=source name, desc2=amount, desc3=absorbed part
--   Energize: desc1=amount, desc2=power type
--   Avoided:  nothing; a partial block, absorb or resist has desc1=damage, desc2=reduced part
function private.HandleMessageType(messageType, desc1, desc2, desc3)
    if not messageType then
        return
    end

    local reducedText = REDUCED_TEXT[messageType]
    if reducedText and MISS_TYPES[messageType] and HasAmount(desc1) and HasAmount(desc2) then
        -- It still did damage, so it is shown and counted as damage
        messageType = messageType:find("^SPELL_") and "SPELL_DAMAGE" or "DAMAGE"
    end

    local scrollType = SCROLL_AREA_ROUTING[messageType]
    if not scrollType then
        return
    end

    local eventInfo = {
        messageType = messageType,
        scrollType = scrollType,
        color = MESSAGE_TYPE_COLORS[messageType],
        isSticky = CRIT_TYPES[messageType] or false,
    }

    local reduced
    if DAMAGE_TYPES[messageType] then
        eventInfo.secretAmount = desc1
        reduced = desc2
    elseif HEAL_TYPES[messageType] then
        eventInfo.secretAmount = desc2
        reduced = desc3
    elseif MISS_TYPES[messageType] then
        eventInfo.string = _G[messageType] or _G[messageType:gsub("SPELL_", "")]
    elseif ENERGIZE_TYPES[messageType] then
        eventInfo.secretAmount = desc1
    end

    if reducedText and HasAmount(reduced) then
        eventInfo.reduced = reduced
        eventInfo.reducedText = reducedText
    end
    private.AddEvent(eventInfo)
end
