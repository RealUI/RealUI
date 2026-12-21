local ADDON_NAME, ns = ... -- luacheck: ignore

-- realui-settings-pass, Requirement 11.2: one home per setting.
--
-- Check 1: every named page (RealUI_Config/Config.lua, configTargets) is a
--          real group. A page marked `optional` may be missing and is noted.
-- Check 2: no two controls of the config show the same saved key. The ones
--          known before the settings pass are in KNOWN: they are listed, and
--          only a new one fails. The build phases empty KNOWN (task 9.4).
-- Check 3: the check itself changed no saved variable.
--
-- How check 2 works: no setter runs. Each control's getter runs once, as when
-- its page is drawn, while every AceDB section (profile, char, global, ...)
-- is a stand-in over a copy. The stand-in writes down the path of each value
-- read, and a getter that writes (some seed a missing table) writes to the
-- copy. The key of a control is the value its getter returned.
--
-- What it cannot see:
--   * a setter that writes another key than its getter reads, or more than one
--     (the bar 6 switch, dragFrames, the health colours of three units);
--   * settings outside RealUI's saved variables (CVars, Edit Mode, the AddOn
--     list), and buttons, which have no getter;
--   * getters that read a table a module keeps for itself (the Infobar's blocks,
--     the tracker page, the minimap's position, cast bar widths), and values
--     worked out from several keys (the aura rows' Arrangement). Those controls
--     are counted; `/realdev onehome list` names them;
--   * wizard, slash commands and in-world menus.

local next, type, rawget, rawset = _G.next, _G.type, _G.rawget, _G.rawset

local APPS = { "HuD", "RealUI" }

-- Saved keys with two controls on 2026-12-21, before any page moved (P09).
-- [L] is the layout. Take a line out when its second control goes.
local KNOWN = {
    -- Player and Target tabs, "Anchor Width"
    ["RealUIDB profile.positions.[L].UFHorizontal"] = true,
    -- Boss and Arena tabs
    ["RealUIDB profile.positions.[L].BossX"] = true,
    ["RealUIDB profile.positions.[L].BossY"] = true,
    ["RealUIDB/UnitFrames profile.boss.gap"] = true,
    ["RealUIDB/UnitFrames profile.boss.placement"] = true,
    -- Systems > Module Framework and the module's own page
    ["RealUIDB profile.modules.CooldownCount"] = true,
    ["RealUIDB profile.modules.EventNotifier"] = true,
    ["RealUIDB profile.modules.SpellAlerts"] = true,
}

-- An account default a getter falls back to while the profile has no value of
-- its own: the control's key is still the profile's.
local STANDS_IN_FOR = {
    ["RealUIDB global.layoutDefaults.boss"] = "RealUIDB/UnitFrames profile.boss.placement",
}

-- Whole tables shown in both windows (P02); phase 4 removes the second mounts.
local KNOWN_MOUNTS = { actionbars = true, auras = true }

---------------------------------------------------------------------------
-- Stand-ins for the saved tables
---------------------------------------------------------------------------
-- One recorder for a run. `reads` is emptied before each getter.
local function NewRecorder()
    local rec = { reads = {}, probe = {} }
    local standIns = {} -- copy -> stand-in, so one table is always one stand-in

    function rec:Read(path, value)
        self.reads[#self.reads + 1] = { path = path, value = value }
    end

    function rec:StandIn(tbl, path)
        if standIns[tbl] then return standIns[tbl] end
        local standIn = _G.setmetatable({}, {
            __index = function(_, key)
                local value = tbl[key]
                local keyPath = path .. "." .. _G.tostring(key)
                if value == nil and rec.probe[keyPath] then value = {} end
                if type(value) == "table" then
                    return rec:StandIn(value, keyPath)
                end
                rec:Read(keyPath, value)
                return value
            end,
            __newindex = function(_, key, value)
                tbl[key] = value
            end,
        })
        standIns[tbl] = standIn
        return standIn
    end
    return rec
end

-- Every AceDB object with a readable name: "RealUIDB", "RealUIDB/Infobar".
local function NamedDatabases()
    local AceDB = _G.LibStub("AceDB-3.0")
    local names = {}
    for _, svName in _G.ipairs(ns.SvDump.SAVED_VARIABLES) do
        local sv = _G[svName]
        if type(sv) == "table" then
            for db in next, AceDB.db_registry do
                if rawget(db, "sv") == sv then
                    names[db] = svName
                    for child, childDB in next, rawget(db, "children") or {} do
                        names[childDB] = svName .. "/" .. child
                    end
                end
            end
        end
    end
    return names
end

--- Run `func(rec)` with every section of every database replaced by a
--- stand-in, then put the real ones back, also after an error.
local function WithStandIns(func)
    local RealUI = _G.RealUI
    local rec = NewRecorder()
    local undo = {}
    local function Swap(tbl, key, value)
        undo[#undo + 1] = { tbl, key, rawget(tbl, key) }
        rawset(tbl, key, value)
    end

    local ok, err = _G.pcall(function()
        for db, name in next, NamedDatabases() do
            for section in next, rawget(db, "keys") do
                if section ~= "profiles" then
                    -- A section nobody has read yet does not exist, and reading
                    -- it would create it: the defaults stand in for it.
                    local real = rawget(db, section)
                    local defaults = rawget(db, "defaults")
                    local copy = RealUI.DeepCopy(real or (defaults and defaults[section]) or {})
                    Swap(db, section, rec:StandIn(copy, name .. " " .. section))
                end
            end
        end

        -- Module switches: the getters ask the framework, not the database.
        local GetModuleEnabled = RealUI.GetModuleEnabled
        Swap(RealUI, "GetModuleEnabled", function(self, module)
            local value = GetModuleEnabled(self, module)
            rec:Read("RealUIDB profile.modules." .. _G.tostring(module), value and true or false)
            return value
        end)
        local Framework = RealUI.ModuleFramework
        if Framework and Framework.GetModuleState then
            local GetModuleState = Framework.GetModuleState
            Swap(Framework, "GetModuleState", function(self, module)
                local state = GetModuleState(self, module)
                rec:Read("RealUIDB profile.modules." .. _G.tostring(module), state == "enabled")
                return state
            end)
        end

        -- Aurora's settings: RealUI_Skins keeps the table itself, and its
        -- getters also write the running AuroraConfig.
        if RealUI.GetAuroraConfigValue and RealUI.GetAuroraConfigTable then
            Swap(_G, "AuroraConfig", RealUI.DeepCopy(_G.AuroraConfig))
            local GetValue, GetTable = RealUI.GetAuroraConfigValue, RealUI.GetAuroraConfigTable
            Swap(RealUI, "GetAuroraConfigValue", function(key, ...)
                local value = GetValue(key, ...)
                rec:Read("RealUI_SkinsDB auroraConfig." .. _G.tostring(key), value)
                return value
            end)
            Swap(RealUI, "GetAuroraConfigTable", function(key)
                return rec:StandIn(RealUI.DeepCopy((GetTable(key))), "RealUI_SkinsDB auroraConfig." .. _G.tostring(key))
            end)
        end

        func(rec)
    end)

    for i = #undo, 1, -1 do
        rawset(undo[i][1], undo[i][2], undo[i][3])
    end
    if not ok then _G.error(err, 0) end
end

---------------------------------------------------------------------------
-- Controls
---------------------------------------------------------------------------
local HAS_VALUE = {
    toggle = true, range = true, select = true, multiselect = true,
    input = true, color = true, keybinding = true,
}

-- Calls visit(app, path, option, get, handler) for each control with a value.
-- `get` and `handler` come from the nearest parent that has one (AceConfig).
local function WalkControls(app, root, visit)
    local function Walk(group, path, get, handler)
        if group.get ~= nil then get = group.get end
        if group.handler ~= nil then handler = group.handler end
        local function Args(args)
            for key, option in next, args do
                if type(option) == "table" then
                    path[#path + 1] = key
                    if option.type == "group" then
                        Walk(option, path, get, handler)
                    elseif HAS_VALUE[option.type] then
                        local own = option.get
                        if own == nil then own = get end
                        visit(app, path, option, own, option.handler or handler)
                    end
                    path[#path] = nil
                end
            end
        end
        if group.args then Args(group.args) end
        for _, args in next, group.plugins or {} do Args(args) end
    end
    Walk(root, {}, nil, nil)
end

local COLOR_PART = { r = true, g = true, b = true, a = true, ["1"] = true, ["2"] = true, ["3"] = true, ["4"] = true }

local function CallGetter(app, path, option, get, handler, root)
    local info = { [0] = app, options = root, option = option, type = option.type, arg = option.arg,
        handler = handler, appName = app, uiType = "dialog", uiName = "RealUI-1.0" }
    for i = 1, #path do info[i] = path[i] end
    if type(get) == "string" then
        return _G.pcall(handler[get], handler, info)
    end
    return _G.pcall(get, info)
end

-- The saved key a getter showed: the last value it read that is the one it
-- returned, or the only one it read, or the last one when that is not set (the
-- getter returned its fallback). Nil when it worked its value out from several.
local function PickRead(reads, result)
    if result ~= nil then
        for i = #reads, 1, -1 do
            local value = reads[i].value
            if value ~= nil and _G.tostring(value) == _G.tostring(result) then return reads[i] end
        end
    end
    local last = reads[#reads]
    if not last or last.value == nil then return last end
    for i = 1, #reads do
        if reads[i].path ~= last.path then return nil end
    end
    return last
end

local function SavedKey(rec, app, path, option, get, handler, root)
    rec.reads = {}
    local ok, result = CallGetter(app, path, option, get, handler, root)
    if not ok then return nil, "error: " .. _G.tostring(result) end
    if option.type == "color" then
        -- r, g, b and a (or 1 to 4) are one saved colour.
        for _, read in _G.ipairs(rec.reads) do
            local parent, part = read.path:match("^(.*)%.(%w+)$")
            if COLOR_PART[part] then read.path = parent end
        end
    end
    local read = PickRead(rec.reads, result)
    if not read then
        return nil, rec.reads[1] and "worked out from several keys" or "no saved key read"
    end

    -- Nothing saved there yet: it may be a table whose fields several controls
    -- share (`infobar.autoRepair`). Ask again with an empty table in its place,
    -- one level deeper each time (`char.editmode`, then `.layouts`).
    rec.probe = {}
    local deeper = read.value == nil
    while deeper do
        deeper = false
        rec.reads = {}
        rec.probe[read.path] = true
        ok, result = CallGetter(app, path, option, get, handler, root)
        for i = #rec.reads, 1, -1 do
            if ok and rec.reads[i].path:sub(1, #read.path + 1) == read.path .. "." then
                read = rec.reads[i]
                deeper = read.value == nil
                break
            end
        end
    end
    rec.probe = {}

    return read.path
end

-- Per-layout keys read the current layout; the same key for both layouts.
local function WithoutLayout(key)
    key = key:gsub("(positions%.)[12]%f[%D]", "%1[L]")
    key = key:gsub("(layouts%.)[12]%f[%D]", "%1[L]")
    return (key:gsub("(/ActionBars profile%.)[12]%f[%D]", "%1[L]"))
end

--- @return table keys       saved key -> sorted list of control paths
--- @return table untraced   list of "path (why)"
--- @return number controls  controls with a value
local function CollectKeys(roots)
    local keys, untraced, controls = {}, {}, 0
    WithStandIns(function(rec)
        for app, root in next, roots do
            WalkControls(app, root, function(_, path, option, get, handler)
                controls = controls + 1
                local name = app .. ": " .. _G.table.concat(path, ".")
                if not get then
                    untraced[#untraced + 1] = name .. " (no getter)"
                    return
                end
                local key, why = SavedKey(rec, app, path, option, get, handler, root)
                if key then
                    key = WithoutLayout(STANDS_IN_FOR[key] or key)
                    keys[key] = keys[key] or {}
                    _G.table.insert(keys[key], name)
                else
                    untraced[#untraced + 1] = name .. " (" .. why .. ")"
                end
            end)
        end
    end)
    for _, names in next, keys do _G.table.sort(names) end
    _G.table.sort(untraced)
    return keys, untraced, controls
end

--- Split the keys with more than one control.
--- @return table duplicates  list of { key, names }, without the second mounts
--- @return table mounts      page key -> number of controls shown in two apps
local function FindDuplicates(keys)
    local duplicates, mounts = {}, {}
    for key, names in next, keys do
        -- The same path in two apps is one table mounted twice, not two controls.
        local distinct, byPath = {}, {}
        for _, name in _G.ipairs(names) do
            local path = name:match(": (.*)$")
            if byPath[path] then
                local page = path:match("^[^%.]+")
                mounts[page] = (mounts[page] or 0) + 1
            else
                byPath[path] = true
                distinct[#distinct + 1] = name
            end
        end
        if #distinct > 1 then
            duplicates[#duplicates + 1] = { key = key, names = distinct }
        end
    end
    _G.table.sort(duplicates, function(a, b) return a.key < b.key end)
    return duplicates, mounts
end

---------------------------------------------------------------------------
-- Checks
---------------------------------------------------------------------------
-- The logs can grow on their own while a getter runs; every other saved
-- variable must read the same before and after.
local LOGS = { RealUI_Debug = true, RealUI_Storage = true }
local function Fingerprint()
    local prints = {}
    for _, name in _G.ipairs(ns.SvDump.SAVED_VARIABLES) do
        if not LOGS[name] then
            prints[name] = _G.table.concat(ns.SvDump.Serialize(name, _G[name]), "\n")
        end
    end
    return prints
end

local function RunOneHome(listUntraced)
    local passed, failed = 0, 0
    local function Check(ok, text)
        if ok then
            passed = passed + 1
        else
            failed = failed + 1
            _G.print("  |cffff0000[FAIL]|r " .. text)
        end
    end

    ns.LoadConfigOptions()

    -- Check 1: named pages
    local names = {}
    for name in next, _G.RealUI.ConfigTargets do names[#names + 1] = name end
    _G.table.sort(names)
    for _, name in _G.ipairs(names) do
        local target = _G.RealUI.ConfigTargets[name]
        local group = ns.GetConfigTarget(name)
        if not group and target.optional then
            _G.print(("  |cff808080[NOTE]|r page '%s' is not there (allowed: %s)"):format(name, target.optional))
        else
            Check(group and group.type == "group", ("page '%s' does not resolve: %s %s"):format(
                name, target.app, _G.table.concat(target, ".")))
        end
    end

    -- After phase 4 there is one window. Off until then: "HuD" is still a
    -- registered app, and this would fail (realui-settings-pass, task 4.1a).
    -- Check(not _G.LibStub("AceConfigRegistry-3.0"):GetOptionsTable("HuD"),
    --     "the \"HuD\" app is still registered")

    -- Check 2: saved keys
    local roots = {}
    for _, app in _G.ipairs(APPS) do roots[app] = ns.GetConfigRoot(app) end
    local before = Fingerprint()
    local ok, keys, untraced, controls = _G.pcall(CollectKeys, roots)
    local after = Fingerprint()
    Check(ok, "the controls could not be read: " .. _G.tostring(keys))

    if ok then
        local duplicates, mounts = FindDuplicates(keys)
        local seen, traced = {}, 0
        for _ in next, keys do traced = traced + 1 end
        for _, duplicate in _G.ipairs(duplicates) do
            seen[duplicate.key] = true
            local text = duplicate.key .. " = " .. _G.table.concat(duplicate.names, "  +  ")
            if KNOWN[duplicate.key] then
                _G.print("  |cffffcc00[KNOWN]|r " .. text)
            else
                Check(false, "two controls, one saved key: " .. text)
            end
        end
        for page, count in next, mounts do
            if KNOWN_MOUNTS[page] then
                _G.print(("  |cffffcc00[KNOWN]|r page '%s' is in both windows (%d controls)"):format(page, count))
            else
                Check(false, ("page '%s' is in both windows (%d controls)"):format(page, count))
            end
        end
        for key in next, KNOWN do
            if not seen[key] then
                _G.print("  |cff808080[NOTE]|r known duplicate not found (gone, or its page is not there): " .. key)
            end
        end
        Check(traced > 0, "no saved key was traced")
        _G.print(("  %d controls, %d saved keys, %d with two controls; %d controls not traced (/realdev onehome list)"):format(
            controls, traced, #duplicates, #untraced))
        if listUntraced then
            for _, name in _G.ipairs(untraced) do _G.print("    " .. name) end
        end
    end

    -- Check 3: nothing changed
    for name, text in next, before do
        Check(after[name] == text, name .. " changed during the check")
    end
    return passed, failed
end

ns.OneHome = {
    CollectKeys = CollectKeys,
    FindDuplicates = FindDuplicates,
    KNOWN = KNOWN,
}

---------------------------------------------------------------------------
-- Slash command entry point: /realdev onehome [list]
---------------------------------------------------------------------------
function ns.commands:onehome(arg)
    _G.print("|cff00ccff[One Home]|r Checking named pages and saved keys...")
    if _G.InCombatLockdown() then
        _G.print("  Not in combat: the config does not open there. Try again after.")
        return
    end

    local ok, passed, failed = _G.pcall(RunOneHome, arg == "list")
    if not ok then
        _G.print("|cffff0000[ERROR]|r Test threw an error: " .. _G.tostring(passed))
        return false
    end
    _G.print(("  Checks: %d total, %d passed, %d failed"):format(passed + failed, passed, failed))
    if failed > 0 then
        _G.print("|cffff0000[FAIL]|r One home per setting")
        return false
    end
    _G.print("|cff00ff00[PASS]|r One home per setting (known duplicates listed above)")
    return true
end
