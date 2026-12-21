local ADDON_NAME, ns = ... -- luacheck: ignore

-- Every RealUI saved variable as text, to compare before and after an update
-- (realui-settings-pass, Requirement 11.3).
--
--   /realdev svdump          the first window, and a list of all windows in chat
--   /realdev svdump 2        the second window, and so on
--   /realdev svdump <name>   one saved variable, e.g. RealUI_SkinsDB, or one
--                            module of RealUIDB, e.g. RealUIDB/Infobar
--
-- Keys are sorted and numbers have one format, so two dumps compare as text.
-- Values equal to their default are left out for the characters and profiles
-- loaded now, as AceDB does when it saves; otherwise opening a page would
-- change the dump. Nothing else is left out: a value that cannot be written
-- shows as <...> and is counted in the chat summary.
-- Reads only; the defaults are taken out of a copy.

-- From the SavedVariables lines of the RealUI*.toc files (the client has no
-- way to ask for them).
local SAVED_VARIABLES = {
    "RealUIDB",
    "RealUICharacter",
    "nibRealUIDB",
    "nibRealUICharacter",
    "RealUI_ActionBarsDB",
    "RealUI_AurasDB",
    "RealUI_ChatDB",
    "RealUI_CombatTextDB",
    "RealUI_InventoryDB",
    "RealUI_NameplatesDB",
    "RealUI_SkinsDB",
    "RealUI_TooltipsDB",
    "RealUI_TrackerDB",
    "RealUI_Debug",
    "RealUI_Storage",
}

local WINDOW_BYTES = 60000 -- one copy window; a longer part gets windows of its own

local next, type, rawget = _G.next, _G.type, _G.rawget

---------------------------------------------------------------------------
-- Serializer
---------------------------------------------------------------------------
local TYPE_ORDER = { number = 1, string = 2, boolean = 3 }
local function KeyLess(a, b)
    local ta, tb = type(a), type(b)
    if ta ~= tb then
        return (TYPE_ORDER[ta] or 4) < (TYPE_ORDER[tb] or 4)
    end
    if ta == "number" or ta == "string" then return a < b end
    return _G.tostring(a) < _G.tostring(b)
end

local function FormatNumber(value)
    if value ~= value then return "nan" end
    if value == _G.math.huge then return "inf" end
    if value == -_G.math.huge then return "-inf" end
    if value == 0 then return "0" end -- never "-0"
    return ("%.14g"):format(value)
end

-- `|` is written as its code: the copy window would draw |c and |T, and the
-- copied text would not have them.
local function FormatString(value)
    return '"' .. value:gsub('[%c|"\\]', function(char)
        if char == '"' or char == "\\" then return "\\" .. char end
        return ("\\%03d"):format(char:byte())
    end) .. '"'
end

local function FormatValue(value, count)
    if _G.issecretvalue and _G.issecretvalue(value) then
        count.unwritable = count.unwritable + 1
        return "<secret>"
    end
    local valueType = type(value)
    if valueType == "number" then return FormatNumber(value) end
    if valueType == "string" then return FormatString(value) end
    if valueType == "boolean" or valueType == "nil" then return _G.tostring(value) end
    count.unwritable = count.unwritable + 1
    return "<" .. valueType .. ">"
end

local function AddTable(lines, tbl, indent, parents, count)
    local keys = {}
    for key in next, tbl do keys[#keys + 1] = key end
    _G.table.sort(keys, KeyLess)

    parents[tbl] = true
    for i = 1, #keys do
        local value = rawget(tbl, keys[i])
        local name = indent .. "[" .. FormatValue(keys[i], count) .. "] = "
        if type(value) ~= "table" then
            lines[#lines + 1] = name .. FormatValue(value, count)
        elseif parents[value] then
            count.unwritable = count.unwritable + 1
            lines[#lines + 1] = name .. "<loop>"
        elseif next(value) == nil then
            lines[#lines + 1] = name .. "{}"
        else
            lines[#lines + 1] = name .. "{"
            AddTable(lines, value, indent .. " ", parents, count)
            lines[#lines + 1] = indent .. "}"
        end
    end
    parents[tbl] = nil
end

--- The lines of `value` as text. `count.unwritable` goes up for each value
--- written as <...>.
local function Serialize(name, value, count)
    count = count or { unwritable = 0 }
    if type(value) ~= "table" then
        return { name .. " = " .. FormatValue(value, count) }
    end
    local lines = { name .. " = {" }
    AddTable(lines, value, " ", {}, count)
    lines[#lines + 1] = "}"
    return lines
end

---------------------------------------------------------------------------
-- Defaults out, on a copy (AceDB does this to the real tables at logout)
---------------------------------------------------------------------------
-- A copy without metatables; `copies` maps each table to its copy.
local function Copy(tbl, copies)
    if type(tbl) ~= "table" then return tbl end
    if copies[tbl] then return copies[tbl] end
    local copy = {}
    copies[tbl] = copy
    for key, value in next, tbl do
        copy[key] = Copy(value, copies)
    end
    return copy
end

-- AceDB-3.0's removeDefaults, line for line but for the metatables, which the
-- copy does not have.
local function RemoveDefaults(tbl, defaults, blocker)
    for k, v in next, defaults do
        if k == "*" or k == "**" then
            if type(v) == "table" then
                for key, value in next, tbl do
                    if type(value) == "table" then
                        if defaults[key] == nil and (not blocker or blocker[key] == nil) then
                            RemoveDefaults(value, v)
                            if next(value) == nil then tbl[key] = nil end
                        elseif k == "**" then
                            RemoveDefaults(value, v, defaults[key])
                        end
                    end
                end
            elseif k == "*" then
                for key, value in next, tbl do
                    if defaults[key] == nil and v == value then tbl[key] = nil end
                end
            end
        elseif type(v) == "table" and type(tbl[k]) == "table" then
            RemoveDefaults(tbl[k], v, blocker and blocker[k])
            if next(tbl[k]) == nil then tbl[k] = nil end
        elseif tbl[k] == defaults[k] and (not blocker or blocker[k] == nil) then
            tbl[k] = nil
        end
    end
end

-- As AceDB's logout handler: the defaults, then the sections left empty, then
-- the namespaces left empty.
local function RemoveAceDefaults(copies)
    local AceDB = _G.LibStub("AceDB-3.0", true)
    if not AceDB then return end

    for db in next, AceDB.db_registry do
        local sv = copies[rawget(db, "sv")]
        if sv then
            local defaults = rawget(db, "defaults")
            for section in next, rawget(db, "keys") do
                local tbl = copies[rawget(db, section)]
                if tbl and defaults and defaults[section] then
                    RemoveDefaults(tbl, defaults[section])
                end
            end
            for section in next, rawget(db, "keys") do
                if sv[section] then
                    if section ~= "global" and (section ~= "profiles" or rawget(db, "parent")) then
                        for key, value in next, sv[section] do
                            if type(value) == "table" and next(value) == nil then sv[section][key] = nil end
                        end
                    end
                    if next(sv[section]) == nil then sv[section] = nil end
                end
            end
        end
    end
    for db in next, AceDB.db_registry do
        local sv = copies[rawget(db, "sv")]
        local namespaces = sv and sv.namespaces
        if namespaces then
            for name, space in next, namespaces do
                if space.profiles and next(space.profiles) == nil then space.profiles = nil end
                if next(space) == nil then namespaces[name] = nil end
            end
        end
    end
end

---------------------------------------------------------------------------
-- Parts and windows
---------------------------------------------------------------------------
-- One part per saved variable, and one per module of RealUIDB.
local function BuildParts(count)
    local parts, copies = {}, {}
    local saved = {}
    for _, name in _G.ipairs(SAVED_VARIABLES) do
        saved[name] = Copy(_G[name], copies)
    end
    RemoveAceDefaults(copies)

    local function Add(name, value)
        local lines = Serialize(name, value, count)
        local bytes = 0
        for i = 1, #lines do bytes = bytes + #lines[i] + 1 end
        parts[#parts + 1] = { name = name, lines = lines, bytes = bytes }
    end
    for _, name in _G.ipairs(SAVED_VARIABLES) do
        local value = saved[name]
        if name == "RealUIDB" and type(value) == "table" and type(value.namespaces) == "table" then
            local namespaces = value.namespaces
            value.namespaces = nil
            Add(name, value)
            local modules = {}
            for module in next, namespaces do modules[#modules + 1] = module end
            _G.table.sort(modules, KeyLess)
            for _, module in _G.ipairs(modules) do
                Add(name .. "/" .. _G.tostring(module), namespaces[module])
            end
        else
            Add(name, value)
        end
    end
    return parts
end

-- Whole parts together up to WINDOW_BYTES; a part longer than that is cut into
-- pieces, each named "(1 of 2)" and so on.
local function BuildWindows(parts)
    local windows, current = {}, nil
    local function Put(name, lines, first, last, bytes)
        if not current or current.bytes + bytes > WINDOW_BYTES then
            current = { names = {}, lines = {}, bytes = 0 }
            windows[#windows + 1] = current
        end
        current.names[#current.names + 1] = name
        current.bytes = current.bytes + bytes
        current.lines[#current.lines + 1] = "-- " .. name
        for i = first, last do current.lines[#current.lines + 1] = lines[i] end
    end

    for _, part in _G.ipairs(parts) do
        local pieces, first, bytes = {}, 1, 0
        for i = 1, #part.lines do
            local size = #part.lines[i] + 1
            if bytes > 0 and bytes + size > WINDOW_BYTES then
                pieces[#pieces + 1] = { first, i - 1, bytes }
                first, bytes = i, 0
            end
            bytes = bytes + size
        end
        pieces[#pieces + 1] = { first, #part.lines, bytes }
        for i, piece in _G.ipairs(pieces) do
            local name = #pieces > 1 and ("%s (%d of %d)"):format(part.name, i, #pieces) or part.name
            Put(name, part.lines, piece[1], piece[2], piece[3])
        end
    end
    for i, window in _G.ipairs(windows) do
        window.lines[#window.lines + 1] = ("-- end of window %d of %d"):format(i, #windows)
    end
    return windows
end

local function ShowWindow(window, title)
    local dump = _G.LibStub("LibTextDump-1.0"):New(title, 800, 600)
    for _, line in _G.ipairs(window.lines) do dump:AddLine(line) end
    dump:Display()
end

ns.SvDump = {
    SAVED_VARIABLES = SAVED_VARIABLES,
    WINDOW_BYTES = WINDOW_BYTES,
    Serialize = Serialize,
    BuildParts = BuildParts,
    BuildWindows = BuildWindows,
}

---------------------------------------------------------------------------
-- Slash command entry point: /realdev svdump [window number | name]
---------------------------------------------------------------------------
local PREFIX = "|cff00ccff[svdump]|r "
function ns.commands:svdump(which)
    local count = { unwritable = 0 }
    local parts = BuildParts(count)
    local number = _G.tonumber(which)

    local wanted
    if which and which ~= "" and not number then
        for _, part in _G.ipairs(parts) do
            if part.name:lower() == which:lower() then wanted = part end
        end
        if not wanted then
            _G.print(PREFIX .. "no saved variable or module named " .. which .. ". The names:")
            for _, part in _G.ipairs(parts) do _G.print("  " .. part.name) end
            return
        end
        parts = { wanted }
    end

    local windows = BuildWindows(parts)
    local shown = number or 1
    if not windows[shown] then
        _G.print(PREFIX .. ("there is no window %s, only 1 to %d."):format(which, #windows))
        return
    end
    -- By name, every window of that part opens: there is no other way to reach them.
    local last = wanted and #windows or shown
    for i = last, shown, -1 do
        ShowWindow(windows[i], ("svdump %d of %d"):format(i, #windows))
    end

    for i, window in _G.ipairs(windows) do
        _G.print(PREFIX .. ("window %d of %d%s, %d lines, %d bytes: %s"):format(i, #windows,
            (i >= shown and i <= last) and " (open)" or "", #window.lines, window.bytes, _G.table.concat(window.names, ", ")))
    end
    if #windows > 1 and last ~= #windows then
        _G.print(PREFIX .. ("next: /realdev svdump %d"):format(shown % #windows + 1))
    end
    if count.unwritable > 0 then
        _G.print(PREFIX .. ("|cffff9900%d value(s) could not be written|r and show as <...>."):format(count.unwritable))
    end
end
