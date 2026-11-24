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
local generation = 0      -- bumped by OnDisable: a timer queued before it does nothing
local eventFrame
local lastReason          -- why the last pass gave nil (for /dump)
local lastUsed            -- what IsUsed said at the last check (CheckUse)
local cache = {}          -- the decoded overrides for one layout string and spec

local function Readable(value)
    return not _G.canaccessvalue or _G.canaccessvalue(value)
end

-- A plain number, never secret. A secret anywhere fails the pass. The
-- secret check comes first: nothing is compared before it (review finding 7).
local Unreadable = {}
local function Number(value)
    if not Readable(value) then _G.error(Unreadable) end
    if _G.type(value) ~= "number" then return nil end
    return value
end

-- A key or value of the decoded layout as a number (review finding 2). The
-- CBOR round trip has returned numeric keys as strings (CooldownViewer.lua,
-- MergePreset), and Blizzard's reader calls tonumber on them too. A key of
-- neither shape fails the pass: Unshaped, so it reads as unreadable, never
-- as "no layout".
local Unshaped = {}
local function KeyNumber(value)
    if not Readable(value) then _G.error(Unreadable) end
    local kind = _G.type(value)
    if kind == "nil" then return nil end
    if kind == "number" then return value end
    if kind == "string" then
        local number = _G.tonumber(value)
        if number then return number end
    end
    _G.error(Unshaped)
end

-- t[key] for a number key, also when the decode gave it as a string.
local function Lookup(t, key)
    if _G.type(t) ~= "table" or key == nil then return nil end
    local value = t[key]
    if not Readable(value) then _G.error(Unreadable) end
    if value == nil then value = t[_G.tostring(key)] end
    if not Readable(value) then _G.error(Unreadable) end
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

-- The category overrides of the spec's active layout, decoded from `data`:
-- cooldownID -> category, an empty table for the default layout, or nil and
-- a reason. Every decoded key goes through KeyNumber or Lookup (finding 2).
local function DecodeOverrides(data, specTag)
    if _G.type(data) ~= "string" or data == "" then
        return {} -- never saved: every cooldown in its default category
    end
    local decoded = AurasAddon.CooldownViewer.Decode(data)
    local version = KeyNumber(Lookup(decoded, FIELD_VERSION))
    if not version or version < 4 then return nil, "layout data format " .. _G.tostring(version) end

    local active = Lookup(decoded, FIELD_ACTIVE) or {}
    local specLayouts = Lookup(Lookup(decoded, FIELD_LAYOUTS), specTag)
    local layoutID = KeyNumber(Lookup(active, specTag))
    if layoutID == DEFAULT_LAYOUT_ID then return {} end
    if _G.type(specLayouts) ~= "table" then return {} end -- no layout for this spec

    local layout
    if layoutID then
        layout = Lookup(specLayouts, layoutID)
    end
    if not layout then
        -- Blizzard takes the spec's only layout; with several it takes the
        -- one `pairs` meets first, which cannot be told from here.
        local count = 0
        for key, candidate in _G.next, specLayouts do
            KeyNumber(key) -- a layout ID of neither shape fails the pass
            count = count + 1
            layout = candidate
        end
        if count > 1 then return nil, "several layouts and none active for this spec" end
    end
    if _G.type(layout) ~= "table" then return {} end

    local out = {}
    local overrides = Lookup(layout, LAYOUT_CATEGORY_OVERRIDES) or {}
    for rawCategory, ids in _G.next, overrides do
        local category = KeyNumber(rawCategory)
        if _G.type(ids) == "table" then
            for _, rawID in _G.next, ids do
                out[KeyNumber(rawID)] = category
            end
        end
    end
    return out
end

-- DecodeOverrides, kept while the layout string and the spec are the same
-- (review finding 5): SPELLS_CHANGED and TRAIT_CONFIG_UPDATED fire often and
-- the layout rarely changes. A failed decode is not kept.
local function Overrides(specTag)
    local data = _G.C_CooldownViewer.GetLayoutData()
    if not Readable(data) then _G.error(Unreadable) end
    if cache.data == data and cache.specTag == specTag and cache.overrides then
        return cache.overrides
    end
    local overrides, reason = DecodeOverrides(data, specTag)
    cache.data, cache.specTag, cache.overrides = data, specTag, overrides
    return overrides, reason
end

local function AddSpell(ids, spellID)
    spellID = Number(spellID)
    if spellID and spellID > 0 then ids[spellID] = true end
end

--- Whether anything reads the list (review finding 5): the option on, the
--- player buff row on in the current layout, HuD placement, RealUI_Auras
--- active. Otherwise nothing is decoded and the list is nil.
function Tracked.IsUsed()
    local db = AurasAddon.db
    if not (db and db.profile.hideTracked ~= false) then return false end
    if not AurasAddon:IsActive() then return false end
    local Placement, Rows = AurasAddon.Placement, AurasAddon.Rows
    if not (Placement and Placement.Get() == "hud") then return false end
    local settings = Rows and Rows.GetSettings("playerBuffs")
    return (settings and settings.enabled) and true or false
end

--- Core's Flush calls this after every refresh: when the answer of IsUsed
--- changed (the option, the placement, the row, a layout switch), the list
--- is built or dropped.
function Tracked.CheckUse()
    local used = Tracked.IsUsed()
    if used ~= lastUsed then
        lastUsed = used
        Tracked.Request()
    end
end

-- One pass. @return the list (may be empty), or nil and a reason.
local function Build()
    if not Tracked.IsUsed() then return nil, "not in use" end
    -- A preset merged in this session is in the saved data but not in the
    -- Cooldown Manager until the reload (review finding 4).
    local CooldownViewer = AurasAddon.CooldownViewer
    if CooldownViewer and CooldownViewer.IsMergePending and CooldownViewer.IsMergePending() then
        return nil, "a Cooldown Manager preset was added; reload to apply it"
    end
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
    -- Nothing after OnDisable (review finding 8).
    if not enabled then return false end
    if _G.InCombatLockdown() then
        pending = true
        return false
    end
    pending = false
    local new, why
    local ok, result, reason = _G.pcall(Build)
    if ok then
        new, why = result, reason
    elseif result == Unreadable then
        new, why = nil, "a secret value"
    elseif result == Unshaped then
        new, why = nil, "a layout key that is neither a number nor a numeric string"
    else
        new, why = nil, _G.tostring(result)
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
    if scheduled or not enabled then return end
    scheduled = true
    local queuedIn = generation
    _G.C_Timer.After(0, function()
        -- A timer queued before OnDisable does nothing (review finding 8).
        if queuedIn == generation then Tracked.Rebuild() end
    end)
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
    generation = generation + 1
    lastUsed = nil
    _G.wipe(cache)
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
        used = Tracked.IsUsed(),
    }
end
