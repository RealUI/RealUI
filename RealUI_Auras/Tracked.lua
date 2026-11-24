-- Tracked.lua: the spell IDs of the buffs the player's Cooldown Manager
-- tracks (spec aura-setup-review, task 7.1; AS-D7 a). The player's buff row
-- leaves them out (Filters.Resolve, task 7.2).
--
-- The selection is rebuilt from the saved Cooldown Manager data, the way
-- Blizzard's settings data provider builds it (design.md, "Cooldown Manager
-- (AS-D7 a)", decided 2026-11-24):
--   default category of every cooldown (C_CooldownViewer category sets and
--   cooldown info; HideByDefault starts hidden), then the category overrides
--   of the current spec's active layout (C_CooldownViewer.GetLayoutData,
--   decoded as CooldownViewer.Decode does). The cooldowns whose category is
--   then TrackedBuff or TrackedBar, and known, are what the two buff viewers
--   show. No call on a Cooldown Manager frame or object.
--
-- Rules:
--   * Built out of combat only. A request in combat waits for the end of
--     combat. Requests coalesce to one rebuild a frame.
--   * nil means "leave nothing out": the Cooldown Manager off or
--     unavailable, anything unreadable, or any secret value. Never partly
--     filled.
--   * A changed list asks for the player buff row's refresh, nothing else.

local AurasAddon = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Auras")
local Tracked = {}
AurasAddon.Tracked = Tracked

local SHOWN = {}   -- category -> true: the categories the buff viewers show
local HIDDEN_PASSIVE = -2 -- Blizzard's Lua-only category for a disabled buff

-- Cooldown categories Blizzard's data provider reads
-- (CooldownViewerSettingsDataProvider.lua, cooldownCategories).
local CATEGORY_NAMES = {
    "Essential", "Utility", "TrackedBuff", "TrackedBar",
    "EquipSlotEssential", "EquipSlotTracked", "SpecAgnosticEssential", "SpecAgnosticTracked",
}

-- Saved data fields (CooldownViewerSettingsDataStoreSerialization.lua).
local FIELD_VERSION, FIELD_ACTIVE, FIELD_LAYOUTS = 1, 2, 3
local LAYOUT_CATEGORY_OVERRIDES = 2
local DEFAULT_LAYOUT_ID = 0

local list          -- spellID -> true, or nil
local enabled = false
local pending = false     -- a rebuild waits for the end of combat
local scheduled = false   -- a rebuild is queued for the next frame
local eventFrame
local lastReason          -- why the last pass gave nil (for /dump)

local function Readable(value)
    return not _G.canaccessvalue or _G.canaccessvalue(value)
end

-- A plain number, never secret. A secret anywhere fails the pass.
local Unreadable = {}
local function Number(value)
    if value == nil then return nil end
    if not Readable(value) then _G.error(Unreadable) end
    if _G.type(value) ~= "number" then return nil end
    return value
end

local function CooldownViewerOn()
    local api = _G.C_CooldownViewer
    if not (api and api.IsCooldownViewerAvailable and api.GetCooldownViewerCategorySet
        and api.GetCooldownViewerCooldownInfo and api.GetLayoutData) then
        return false, "no Cooldown Manager API"
    end
    local cvar = _G.C_CVar and _G.C_CVar.GetCVarBool and _G.C_CVar.GetCVarBool("cooldownViewerEnabled")
    if not cvar then return false, "Cooldown Manager off" end
    if not api.IsCooldownViewerAvailable() then return false, "Cooldown Manager unavailable" end
    return true
end

-- The current spec's tag, as CooldownViewerUtil.GetCurrentClassAndSpecTag.
local function SpecTag()
    local classID = Number((_G.select(3, _G.UnitClass("player"))))
    local spec = _G.C_SpecializationInfo and _G.C_SpecializationInfo.GetSpecialization
        and Number(_G.C_SpecializationInfo.GetSpecialization())
    if classID and spec and spec > 0 then
        return classID * 10 + spec
    end
end

-- The category overrides of the spec's active layout: cooldownID -> category,
-- an empty table for the default layout, or nil and a reason.
local function Overrides(specTag)
    local data = _G.C_CooldownViewer.GetLayoutData()
    if not Readable(data) then _G.error(Unreadable) end
    if _G.type(data) ~= "string" or data == "" then
        return {} -- never saved: every cooldown in its default category
    end
    local decoded = AurasAddon.CooldownViewer.Decode(data)
    local version = Number(decoded[FIELD_VERSION])
    if not version or version < 4 then return nil, "layout data format " .. _G.tostring(version) end

    local active = decoded[FIELD_ACTIVE] or {}
    local specLayouts = (decoded[FIELD_LAYOUTS] or {})[specTag]
    local layoutID = Number(active[specTag])
    if layoutID == DEFAULT_LAYOUT_ID then return {} end
    if _G.type(specLayouts) ~= "table" then return {} end -- no layout for this spec

    local layout
    if layoutID then
        layout = specLayouts[layoutID]
    end
    if not layout then
        -- Blizzard takes the spec's only layout; with several it takes the
        -- one `pairs` meets first, which cannot be told from here.
        local count = 0
        for _, candidate in _G.next, specLayouts do
            count = count + 1
            layout = candidate
        end
        if count > 1 then return nil, "several layouts and none active for this spec" end
    end
    if _G.type(layout) ~= "table" then return {} end

    local out = {}
    for category, ids in _G.next, layout[LAYOUT_CATEGORY_OVERRIDES] or {} do
        category = Number(category)
        if category and _G.type(ids) == "table" then
            for _, cooldownID in _G.next, ids do
                cooldownID = Number(cooldownID)
                if cooldownID then out[cooldownID] = category end
            end
        end
    end
    return out
end

local function AddSpell(ids, spellID)
    spellID = Number(spellID)
    if spellID and spellID > 0 then ids[spellID] = true end
end

-- One pass. @return the list (may be empty), or nil and a reason.
local function Build()
    local on, why = CooldownViewerOn()
    if not on then return nil, why end
    local categories = _G.Enum and _G.Enum.CooldownViewerCategory
    local flags = _G.Enum and _G.Enum.CooldownSetSpellFlags
    if not (categories and flags) then return nil, "no category enums" end
    _G.wipe(SHOWN)
    SHOWN[categories.TrackedBuff] = true
    SHOWN[categories.TrackedBar] = true

    local specTag = SpecTag()
    if not specTag then return nil, "no specialization" end
    local overrides, reason = Overrides(specTag)
    if not overrides then return nil, reason end

    local api = _G.C_CooldownViewer
    local ids = {}
    for _, name in _G.ipairs(CATEGORY_NAMES) do
        local category = categories[name]
        if category ~= nil then
            for _, cooldownID in _G.ipairs(api.GetCooldownViewerCategorySet(category, true) or {}) do
                cooldownID = Number(cooldownID)
                local info = cooldownID and api.GetCooldownViewerCooldownInfo(cooldownID)
                if _G.type(info) == "table" then
                    local effective = Number(info.category)
                    local infoFlags = Number(info.flags) or 0
                    if _G.bit.band(infoFlags, flags.HideByDefault) ~= 0
                        and (effective == categories.TrackedBuff or effective == categories.TrackedBar) then
                        effective = HIDDEN_PASSIVE
                    end
                    effective = overrides[cooldownID] or effective
                    if not Readable(info.isKnown) then _G.error(Unreadable) end
                    if SHOWN[effective] and info.isKnown then
                        AddSpell(ids, info.spellID)
                        AddSpell(ids, info.overrideSpellID)
                        AddSpell(ids, info.overrideTooltipSpellID)
                        for _, linked in _G.next, info.linkedSpellIDs or {} do
                            AddSpell(ids, linked)
                        end
                    end
                end
            end
        end
    end
    return ids
end

local function Same(a, b)
    if a == nil or b == nil then return a == b end
    for k in _G.next, a do if not b[k] then return false end end
    for k in _G.next, b do if not a[k] then return false end end
    return true
end

--- Rebuild the list now, out of combat; in combat it waits.
--- @return true when it ran
function Tracked.Rebuild()
    scheduled = false
    if _G.InCombatLockdown() then
        pending = true
        return false
    end
    pending = false
    local new, why
    if enabled then
        local ok, result, reason = _G.pcall(Build)
        if ok then
            new, why = result, reason
        else
            new, why = nil, result == Unreadable and "a secret value" or _G.tostring(result)
        end
    else
        why = "RealUI_Auras disabled"
    end
    lastReason = new == nil and why or nil
    if not Same(new, list) then
        list = new
        AurasAddon:RequestRefresh("playerBuffs")
    end
    return true
end

--- Ask for a rebuild on the next frame (several notices, one pass).
function Tracked.Request()
    if _G.InCombatLockdown() then
        pending = true
        return
    end
    if scheduled then return end
    scheduled = true
    _G.C_Timer.After(0, Tracked.Rebuild)
end

--- The tracked spell IDs (spellID -> true), or nil. The live table: do not
--- change it; Filters.Resolve copies from it.
function Tracked.GetList()
    return list
end

local function OnEvent(_, event, arg1)
    if event == "PLAYER_REGEN_ENABLED" then
        if pending then Tracked.Rebuild() end
    elseif event == "CVAR_UPDATE" then
        if arg1 == "cooldownViewerEnabled" then Tracked.Request() end
    elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
        if arg1 == nil or arg1 == "player" then Tracked.Request() end
    else
        Tracked.Request()
    end
end

local EVENTS = {
    "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "COOLDOWN_VIEWER_DATA_LOADED",
    "COOLDOWN_VIEWER_SPELL_OVERRIDE_UPDATED", "PLAYER_SPECIALIZATION_CHANGED",
    "TRAIT_CONFIG_UPDATED", "SPELLS_CHANGED", "CVAR_UPDATE",
}

local function OnSettingsChanged()
    Tracked.Request()
end

function Tracked.OnEnable()
    enabled = true
    if not eventFrame then
        eventFrame = _G.CreateFrame("Frame")
        eventFrame:SetScript("OnEvent", OnEvent)
    end
    for _, event in _G.ipairs(EVENTS) do
        _G.pcall(eventFrame.RegisterEvent, eventFrame, event)
    end
    local registry = _G.EventRegistry
    if registry then
        registry:RegisterCallback("CooldownViewerSettings.OnHide", OnSettingsChanged, Tracked)
        registry:RegisterCallback("CooldownViewerSettings.OnDataChanged", OnSettingsChanged, Tracked)
    end
    Tracked.Request()
end

function Tracked.OnDisable()
    enabled = false
    if eventFrame then eventFrame:UnregisterAllEvents() end
    local registry = _G.EventRegistry
    if registry then
        registry:UnregisterCallback("CooldownViewerSettings.OnHide", Tracked)
        registry:UnregisterCallback("CooldownViewerSettings.OnDataChanged", Tracked)
    end
    list, pending, scheduled = nil, false, false
end

--- For /dump: the list as a sorted array, its size, and why it is nil.
function Tracked.GetState()
    local ids = {}
    for spellID in _G.next, list or {} do ids[#ids + 1] = spellID end
    _G.table.sort(ids)
    return {
        active = list ~= nil,
        count = #ids,
        spellIDs = ids,
        whyNil = lastReason,
        waitingForCombatEnd = pending,
        hideTracked = AurasAddon.db and AurasAddon.db.profile.hideTracked ~= false,
    }
end
