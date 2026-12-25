-- Filters.lua: filter presets, sort methods and the resolver that turns a
-- row's settings into engine arguments (spec aura-setup-review, task 3.3).
--
-- Moved from the HuD (UnitFrames.auraFilterPresets, auraSortMethods and
-- ResolveAuraFilter; B112, B163). The aura engine wants three separate
-- things: a filter STRING, a candidate filter TABLE, and a sort method with a
-- direction. A row stores one preset key, one sort key and an optional
-- duration cut-off, and this file is the one place that resolves them.
-- Nothing else builds a filter string.
--
-- Token names are the AuraUtil.AuraFilters enum (wow-ui-source
-- Blizzard_FrameXMLUtil/AuraUtil.lua). The engine ASSERTS
-- AuraUtil.IsValidFilterString, so an invented token is a hard error, not an
-- empty row.

local AurasAddon = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Auras")
local L = _G.RealUI.L
local Filters = {}
AurasAddon.Filters = Filters

-- kind -> the base filter. Never user-set.
local BASE_FILTER = {
    buff = "HELPFUL",
    debuff = "HARMFUL",
}

-- `candidates` on a preset are merged with the row's own candidate settings.
-- classImportant is Blizzard's nameplate rule (Blizzard_NamePlateAuras.lua,
-- AddAura): only the spells Blizzard flags `nameplateShowPersonal` for the
-- player's class, which drops the minor procs and secondary debuffs "Cast by
-- me" lets through. Not an identity filter, so it works on any unit.
--
-- `owner` says whose auras the token already selects. "Grey out auras not
-- cast by me" splits a row into mine and the others, which only means
-- something when the preset has not picked a side.
Filters.presets = {
    all            = { order = 1, name = L["Auras_FilterAll"] },
    classImportant = { order = 2, name = L["Auras_FilterClassImportant"], token = "PLAYER", owner = "mine",
                       candidates = { nameplateShowPersonal = true } },
    mine           = { order = 3, name = L["Auras_FilterMine"],     token = "PLAYER",  owner = "mine" },
    notmine        = { order = 4, name = L["Auras_FilterNotMine"], token = "!PLAYER", owner = "others" },
    dispellable    = { order = 5, name = L["Auras_FilterDispellable"],    token = "DISPELLABLE" },
    important      = { order = 6, name = L["Auras_FilterImportant"],      token = "IMPORTANT" },
    crowd          = { order = 7, name = L["Auras_FilterCrowdControl"],  token = "CROWD_CONTROL" },
}

-- `method` is a key of the engine's AuraContainerSortMethod. "Default" maps
-- to ExpirationOnly, not to the engine's Default: that is what the HuD rows
-- showed, because oUF fills in ExpirationOnly where a group names no sort
-- (addon-references/oUF/elements/auras.lua:250). B357: the names say what the
-- engine does. Its Expiration and Name sorts put your own auras first (then
-- priority ones, then ones you can apply), so only ExpirationOnly is a plain
-- time sort. The keys are the saved values; only the names changed.
Filters.sortMethods = {
    default    = { order = 1, name = L["Auras_SortTime"],                  method = "ExpirationOnly" },
    expiration = { order = 2, name = L["Auras_SortMineTime"], method = "Expiration" },
    name       = { order = 3, name = L["Auras_SortMineName"],           method = "Name" },
}

--- A row's "Hide these spells" list as the engine wants it: a new map of
--- whole positive spell IDs -> true, or nil when the list is empty. Anything
--- else in the saved table (a hand-edited string, a fraction) is left out.
--- @param settings the row's settings table
function Filters.HiddenSpellIDs(settings)
    local list = settings and settings.hideSpells
    if _G.type(list) ~= "table" then return nil end
    local out
    for spellID, on in _G.next, list do
        if on and _G.type(spellID) == "number" and spellID > 0 and spellID == _G.math.floor(spellID) then
            out = out or {}
            out[spellID] = true
        end
    end
    return out
end

--- Parse what a player typed into the list box: one spell ID, a whole
--- number above 0. A spell link or "spell:123" is read for its number.
--- @return the spell ID, or nil and a reason for the chat line
function Filters.ParseSpellID(text)
    if _G.type(text) ~= "string" then return nil, L["Auras_HideNoText"] end
    local digits = text:match("spell:(%d+)") or text:match("^%s*(%d+)%s*$")
    local spellID = digits and _G.tonumber(digits)
    if not spellID or spellID <= 0 then
        return nil, L["Auras_HideNotSpellID"]:format(text)
    end
    return spellID
end

--- The base filter of a row kind.
-- @param kind "buff" or "debuff"
-- @return "HELPFUL" or "HARMFUL"
function Filters.GetBaseFilter(kind)
    return BASE_FILTER[kind] or BASE_FILTER.buff
end

--- The spell IDs the Cooldown Manager tracks, for the row that leaves them
--- out (task 7.2, AS-D7 a): `playerBuffs` only, while "Leave out buffs the
--- Cooldown Manager shows" is on. nil otherwise, and whenever Tracked.lua
--- has no list (Cooldown Manager off, unreadable, or never built).
local function TrackedSpellIDs(rowKey)
    if rowKey ~= "playerBuffs" then return nil end
    local db = AurasAddon.db
    if db and db.profile.hideTracked == false then return nil end
    local Tracked = AurasAddon.Tracked
    return Tracked and Tracked.GetList()
end

--- The one row whose others half can draw plain: the row the Cooldown
--- Manager's tracked buffs are left out of (AS-D24 a). Rows.lua builds that
--- row's others group plain while "Grey out auras not cast by me" is off.
Filters.SPLIT_ROW = "playerBuffs"

--- Resolve a row's settings into engine arguments.
-- @param kind      "buff" or "debuff"
-- @param settings  the row's settings table (may be nil or partly filled)
-- @param rowKey    the row's key; `playerBuffs` also leaves out the
--                  Cooldown Manager's tracked buffs (task 7.2). nil: none.
-- @return a new table:
--   filter         filter string of the row's main aura group
--   othersFilter   filter string of the "not cast by me" group, or nil when
--                  the row is one group. The row splits (`split`) when
--                  "Grey out auras not cast by me" is on, or (AS-D24 a) when
--                  tracked buffs are left out of it; never when the preset
--                  already picks mine or the others.
--   split          nil, "grey" (the others half greyed) or "tracked" (the
--                  others half plain, split only for the tracked buffs)
--   candidates     candidate filter table of the main group, or nil. A fresh
--                  table on every call: the engine copies what it is given,
--                  and a preset's own table must never pick up a row's cut-off.
--   othersCandidates  the same for the "not cast by me" group, or nil: the
--                  row's own candidates without the Cooldown Manager's
--                  tracked IDs. A separate fresh table.
--   sortMethod, sortDirection   engine enum values, or nil when the engine's
--                  enums are missing
function Filters.Resolve(kind, settings, rowKey)
    settings = settings or {}
    local base = Filters.GetBaseFilter(kind)
    local preset = Filters.presets[settings.filterPreset or "all"] or Filters.presets.all

    -- The Cooldown Manager's tracked buffs, when they apply to this row: not
    -- for a preset of other players' auras (review finding 1). nil or empty
    -- means none apply.
    local tracked = preset.owner ~= "others" and TrackedSpellIDs(rowKey)
    if tracked and not _G.next(tracked) then tracked = nil end

    local resolved = {}
    local token = preset.token and ("|" .. preset.token) or ""
    -- AS-D24 a: while tracked buffs are left out, the row splits into mine
    -- (the tracked IDs left out) and the others (kept: the Cooldown Manager
    -- shows only the player's own casts). A preset that picks a side needs
    -- no split. With the list nil or empty, the option off, the Cooldown
    -- Manager off or in corner placement (no list), the row stays one group,
    -- as before.
    if not preset.owner and (settings.greyOthers or tracked) then
        resolved.filter = base .. token .. "|PLAYER"
        resolved.othersFilter = base .. token .. "|!PLAYER"
        resolved.split = settings.greyOthers and "grey" or "tracked"
    else
        resolved.filter = base .. token
    end

    local candidates
    if preset.candidates then
        candidates = {}
        for key, value in _G.next, preset.candidates do
            candidates[key] = value
        end
    end
    -- A cut-off also drops permanent auras: the engine rejects a zero
    -- duration whenever maxDuration is set
    -- (Blizzard_AuraContainerUtil.lua:157-161).
    local maxDuration = settings.maxDuration
    if _G.type(maxDuration) == "number" and maxDuration > 0 then
        candidates = candidates or {}
        candidates.maxDuration = maxDuration
    end
    -- "Hide these spells" (task 6.2, AS-D16 a): the row's list as the
    -- engine's `excludeSpellIDs`, a map spell ID -> true. A fresh table, as
    -- above. The engine applies it only where spell identity may be tested
    -- (Blizzard_AuraContainerUtil.lua, CanApplyIdentityCandidateFilters):
    -- buffs on the player, group members and friendly units; debuffs on
    -- enemies; and any spell Blizzard marks never secret (Exhaustion, Sated).
    -- Elsewhere the engine ignores the list for that aura.
    local hide = Filters.HiddenSpellIDs(settings)

    -- The others half: the row's own candidates, never the tracked IDs. The
    -- Cooldown Manager shows only the player's own casts, so another
    -- player's cast of a tracked spell belongs in the row (review finding 1).
    if resolved.othersFilter then
        local others
        if candidates then
            others = {}
            for key, value in _G.next, candidates do others[key] = value end
        end
        if hide then
            others = others or {}
            others.excludeSpellIDs = Filters.HiddenSpellIDs(settings)
        end
        resolved.othersCandidates = others
    end

    -- The Cooldown Manager's tracked buffs (task 7.2) go into the same new
    -- map, after the hide list: one assignment of excludeSpellIDs, and the
    -- saved hideSpells is never written. Only on the main group, which then
    -- holds the player's own buffs (the split above, or a "mine" preset).
    if tracked then
        hide = hide or {}
        for spellID in _G.next, tracked do
            hide[spellID] = true
        end
    end
    if hide then
        candidates = candidates or {}
        candidates.excludeSpellIDs = hide
    end
    resolved.candidates = candidates

    local sort = Filters.sortMethods[settings.sort or "default"] or Filters.sortMethods.default
    local methods = _G.AuraContainerSortMethod
    local directions = _G.AuraContainerSortDirection
    if methods and directions then
        resolved.sortMethod = methods[sort.method]
        resolved.sortDirection = settings.sortReverse and directions.Reverse or directions.Normal
    end

    return resolved
end
