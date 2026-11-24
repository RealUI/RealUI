-- Migration.lua: the one-time move into the rows (spec aura-setup-review,
-- task 4.3). Runs from AurasAddon:OnInitialize, right after the database is
-- opened and before OnEnable builds any row.
--
-- What it does, once per account (RealUI_AurasDB.global.schema):
--   1. Asks RealUI core for the aura values the player saved in the HuD
--      (RealUI.FinalMigrations:CollectHuDAuraSettings, Core/FinalMigrations.lua),
--      one table per layout, and writes each value that passes the checks
--      below into that layout's rows. A value the player never changed is not
--      in those tables, so the row keeps its default: a profile that never
--      changed an aura setting comes out with nothing written.
--   2. Deletes what the six groups left in RealUI_AurasDB: profile.groups in
--      every profile, global.SpellLists and the aura type colours
--      (AS-D16 a). Masque's own data is not touched (AS-D17 a).
--   3. Stamps global.schema = AurasAddon.SCHEMA. The next login sees the
--      stamp and does nothing.
-- The HuD's values stay in RealUIDB, unread, so a downgrade still has them.
--
-- RealUI core collects and this file writes, because RealUI_Auras loads after
-- RealUI: when RealUI's FinalMigrations runs, RealUI_AurasDB is not open yet.

local AurasAddon = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Auras")
local Migration = {}
AurasAddon.Migration = Migration

-- The HuD placed its rows a fixed distance from the frame per anchor name
-- (UnitFrames.lua's auraPositionMap, 4.2.x): 20 above or below, 10 to the
-- side. A row carries that distance as `gap`, whose default is 20, so a saved
-- side anchor is written with gap 10 to stay where it was.
local HUD_GAP = {
    TOPLEFT = 20, TOPRIGHT = 20, BOTTOMLEFT = 20, BOTTOMRIGHT = 20,
    LEFT = 10, RIGHT = 10, LEFTTOP = 10, LEFTBOTTOM = 10, RIGHTTOP = 10, RIGHTBOTTOM = 10,
}

local GROWTH_X = { LEFT = true, RIGHT = true }
local GROWTH_Y = { UP = true, DOWN = true }

local function IsNumberAtLeast(value, minimum)
    return _G.type(value) == "number" and value == value and value >= minimum
end

-- setting -> check. A value that fails is left out, and the row keeps its
-- default for it.
local CHECKS = {
    enabled = function(v) return _G.type(v) == "boolean" end,
    count = function(v) return IsNumberAtLeast(v, 0) end,
    size = function(v) return IsNumberAtLeast(v, 1) end,
    anchor = function(v) return HUD_GAP[v] ~= nil end,
    growthX = function(v) return GROWTH_X[v] ~= nil end,
    growthY = function(v) return GROWTH_Y[v] ~= nil end,
    maxWidth = function(v) return IsNumberAtLeast(v, 0) end,
    filterPreset = function(v) return AurasAddon.Filters.presets[v] ~= nil end,
    sort = function(v) return AurasAddon.Filters.sortMethods[v] ~= nil end,
    sortReverse = function(v) return _G.type(v) == "boolean" end,
    maxDuration = function(v) return IsNumberAtLeast(v, 0) end,
}

-- The six groups' leftovers (removed in 4.3.0, task 3.5).
local GLOBAL_KEYS_REMOVED = {
    "SpellLists",
    "DefaultBuffColor", "DefaultDebuffColor", "DefaultMagicColor", "DefaultCurseColor",
    "DefaultDiseaseColor", "DefaultPoisonColor", "DefaultCooldownColor",
}

-- Write one layout's collected values into its rows.
-- @return the number of settings written, and of values left out
local function ImportLayout(layoutId, collected, result)
    local layout = AurasAddon.db.profile.layouts[layoutId]
    local written, skipped = 0, 0
    for rowKey, values in _G.next, collected do
        local row = AurasAddon.rowDefs[rowKey] and layout.rows[rowKey]
        if row then
            for key, value in _G.next, values do
                local check = CHECKS[key]
                if check and check(value) then
                    row[key] = value
                    written = written + 1
                    if key == "anchor" then
                        row.gap = HUD_GAP[value]
                    end
                else
                    skipped = skipped + 1
                    result.skipped[#result.skipped + 1] = ("%d.%s.%s"):format(layoutId, rowKey, _G.tostring(key))
                end
            end
        end
    end
    return written, skipped
end

local function DeleteGroupData(db)
    local sv = db.sv
    local deleted = 0
    if _G.type(sv.profiles) == "table" then
        for _, profile in _G.next, sv.profiles do
            if _G.type(profile) == "table" and profile.groups ~= nil then
                profile.groups = nil
                deleted = deleted + 1
            end
        end
    end
    if _G.type(sv.global) == "table" then
        for _, key in _G.ipairs(GLOBAL_KEYS_REMOVED) do
            if sv.global[key] ~= nil then
                sv.global[key] = nil
                deleted = deleted + 1
            end
        end
    end
    return deleted
end

-- A failed run is reported once per login through the error handler
-- (BugGrabber / BugSack), so a cause that persists is seen instead of
-- quietly importing again at every login. Reporting does not stop the
-- addon's initialisation.
local function ReportError(result, message)
    result.error = message
    local handler = _G.geterrorhandler and _G.geterrorhandler()
    if handler then
        handler("RealUI_Auras: the 4.3.0 aura settings migration did not finish and will run again"
            .. " at the next login: " .. message)
    end
end

--- Run the migration if the database is older than AurasAddon.SCHEMA.
-- Stamps the schema only when every step ran; a failed run is reported and
-- tried again at the next login, and writing the same values twice changes
-- nothing.
-- @return the result table (also kept as Migration.result), or nil when the
--         database was already migrated
function Migration.Run()
    local db = AurasAddon.db
    local schema = db.global.schema
    if _G.type(schema) == "number" and schema >= AurasAddon.SCHEMA then
        return nil
    end

    local result = {
        from = schema,
        sources = {},
        written = { 0, 0 },
        skipped = {},
        deleted = 0,
        stamped = false,
    }
    Migration.result = result

    local core = _G.RealUI
    local finalMigrations = core and core.FinalMigrations
    if not (finalMigrations and finalMigrations.CollectHuDAuraSettings) then
        -- RealUI core without the collector: leave the stamp off, so the
        -- import still runs once a matching core is installed.
        ReportError(result, "RealUI.FinalMigrations:CollectHuDAuraSettings is missing")
        return result
    end

    local ok, err = _G.pcall(function()
        local collected = finalMigrations:CollectHuDAuraSettings()
        for layoutId = 1, 2 do
            result.sources[layoutId] = collected.sources[layoutId]
            result.written[layoutId] = ImportLayout(layoutId, collected.layouts[layoutId] or {}, result)
        end
        result.deleted = DeleteGroupData(db)
    end)
    if not ok then
        ReportError(result, _G.tostring(err))
        return result
    end

    db.global.schema = AurasAddon.SCHEMA
    result.stamped = true
    return result
end

--[[ The HuD's "Private Auras" toggle (task 6.1, AS-D12 a): a second carry
     with its own rule. The row migration above is stamped (schema 2) on every
     account that already ran a 4.3.0 build, so it cannot carry this; this has
     its own once-per-account flag, `global.privateAurasCarried`.

     Read from: the UnitFrames namespace of RealUIDB, raw (`misc.showPrivateAuras`
     of the "RealUI" and "RealUI-Healing" profiles, the two built-in profiles
     AS-D20 a carries from). The HuD's default was true and AceDB keeps only a
     value that differs, so a stored `false` is a player who switched it off.
     Written to: RealUI_AurasDB's current profile, `privateAuras = false`, one
     value for every character, like the placement. Off in either profile
     carries as off. An account that never changed the toggle has nothing
     stored and keeps the default, on. The HuD's value stays in RealUIDB,
     unread, as the row migration leaves the aura values. ]]
local CARRY_PROFILES = { "RealUI", "RealUI-Healing" }

local function HuDPrivateAurasOff()
    local core = _G.RealUI
    local UnitFrames = core and core.GetModule and core:GetModule("UnitFrames", true)
    local sv = UnitFrames and UnitFrames.db and UnitFrames.db.sv
    if not sv then
        local rdb = _G.RealUIDB
        sv = _G.type(rdb) == "table" and _G.type(rdb.namespaces) == "table" and rdb.namespaces.UnitFrames
    end
    local profiles = _G.type(sv) == "table" and sv.profiles
    if _G.type(profiles) ~= "table" then return false end
    for _, name in _G.ipairs(CARRY_PROFILES) do
        local profile = profiles[name]
        local misc = _G.type(profile) == "table" and profile.misc
        if _G.type(misc) == "table" and misc.showPrivateAuras == false then
            return true
        end
    end
    return false
end

--- Run once per account; see above.
--- @return true when it ran now (the flag was not set)
function Migration.CarryPrivateAuras()
    local db = AurasAddon.db
    if db.global.privateAurasCarried then return false end
    if HuDPrivateAurasOff() then
        db.profile.privateAuras = false
    end
    db.global.privateAurasCarried = true
    return true
end
