local ADDON_NAME, private = ... -- luacheck: ignore

-- RealUI Profile Exporter
-- Handles serialization and deserialization of profile data for export/import.
-- Uses AceSerializer-3.0 for payload serialization and a built-in base64
-- encoder/decoder for paste-safe string encoding.

-- luacheck: globals next type pairs ipairs tostring tonumber table string math

local RealUI = private.RealUI
local debug = RealUI.GetDebug("ProfileExporter")

local ProfileExporter = {}
RealUI.ProfileExporter = ProfileExporter

-- AceSerializer-3.0 (loaded via Libs.xml / LibStub)
local AceSerializer = _G.LibStub("AceSerializer-3.0")

------------------------------------------------------------
-- Base64 Encode / Decode
------------------------------------------------------------

local b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function Base64Encode(data)
    local out = {}
    local len = #data
    for i = 1, len, 3 do
        local a = string.byte(data, i)
        local b = i + 1 <= len and string.byte(data, i + 1) or 0
        local c = i + 2 <= len and string.byte(data, i + 2) or 0

        local n = a * 65536 + b * 256 + c

        local c1 = math.floor(n / 262144) % 64
        local c2 = math.floor(n / 4096) % 64
        local c3 = math.floor(n / 64) % 64
        local c4 = n % 64

        out[#out + 1] = string.sub(b64chars, c1 + 1, c1 + 1)
        out[#out + 1] = string.sub(b64chars, c2 + 1, c2 + 1)

        if i + 1 <= len then
            out[#out + 1] = string.sub(b64chars, c3 + 1, c3 + 1)
        else
            out[#out + 1] = "="
        end

        if i + 2 <= len then
            out[#out + 1] = string.sub(b64chars, c4 + 1, c4 + 1)
        else
            out[#out + 1] = "="
        end
    end
    return table.concat(out)
end

-- Build reverse lookup table for base64 decoding
local b64lookup = {}
for i = 1, 64 do
    b64lookup[string.byte(b64chars, i)] = i - 1
end
b64lookup[string.byte("=")] = 0

local function Base64Decode(data)
    -- Strip any whitespace
    data = data:gsub("%s", "")

    local out = {}
    local len = #data
    for i = 1, len, 4 do
        local a = b64lookup[string.byte(data, i)] or 0
        local b = b64lookup[string.byte(data, i + 1)] or 0
        local c = b64lookup[string.byte(data, i + 2)] or 0
        local d = b64lookup[string.byte(data, i + 3)] or 0

        local n = a * 262144 + b * 4096 + c * 64 + d

        out[#out + 1] = string.char(math.floor(n / 65536) % 256)

        if i + 2 <= len and string.sub(data, i + 2, i + 2) ~= "=" then
            out[#out + 1] = string.char(math.floor(n / 256) % 256)
        end
        if i + 3 <= len and string.sub(data, i + 3, i + 3) ~= "=" then
            out[#out + 1] = string.char(n % 256)
        end
    end
    return table.concat(out)
end

------------------------------------------------------------
-- Header Constants
------------------------------------------------------------

local HEADER_PREFIX = "REALUI_EXPORT"
local HEADER_SEPARATOR = ":"
local HEADER_SCOPE_SEPARATOR = ","

------------------------------------------------------------
-- Helpers
------------------------------------------------------------

--- Deep-copy a table (reuse ProfileSystem's utility if available).
local function DeepCopy(original)
    if type(original) ~= "table" then return original end
    local copy = {}
    for k, v in pairs(original) do
        copy[DeepCopy(k)] = DeepCopy(v)
    end
    return copy
end

--- Get the Skins AceDB instance, if available.
local function GetSkinsDB()
    local skinsModule = RealUI:GetModule("Skins", true)
    if skinsModule and skinsModule.db then
        return skinsModule.db
    end
    return nil
end

--- Get the current RealUI version string.
local function GetVersion()
    if RealUI.verinfo and RealUI.verinfo.string then
        return RealUI.verinfo.string
    end
    return _G.C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") or "0.0.0"
end

--- Read the active profile data table for a given scope.
--- Returns the raw profile data table (not a copy).
--- A database's active profile plus every registered namespace's active
-- profile under `__namespaces`. Module settings live in namespaces on all
-- three scopes — 22 RealUI core modules (the bar arrangement among them),
-- RealUI_ActionBars' per-bar layout, Skins' sub-tables — and an export that
-- carried only the root profile restored keybinds and colours while every
-- module went back to defaults (found 2026-09-22 on Forever, where a
-- code-held export is the only persistence). Old exports without the key
-- still import; the namespaces are simply not there to apply.
local function ProfileWithNamespaces(db)
    local data = {}
    for k, v in pairs(db.profile) do
        data[k] = v
    end
    if db.children then
        data.__namespaces = {}
        for name, ns in pairs(db.children) do
            data.__namespaces[name] = ns.profile
        end
    end
    return data
end

--- The parts `data` does not hold, from the defaults. An import replaces whole
--- tables, and AceDB gives a table its defaults only when it opens the profile.
local function FillDefaults(data, defaults)
    for k, v in pairs(defaults) do
        if k ~= "*" and k ~= "**" then
            if data[k] == nil then
                data[k] = DeepCopy(v)
            elseif type(v) == "table" and type(data[k]) == "table" then
                FillDefaults(data[k], v)
            end
        end
    end
end

--- Inverse of ProfileWithNamespaces onto the database's current profile.
-- GetNamespace with `silent` returns nil for a name this build no longer
-- registers, which is the right thing to skip.
local function ApplyProfileWithNamespaces(db, scopeData)
    for k, v in pairs(scopeData) do
        if k ~= "__namespaces" then
            db.profile[k] = DeepCopy(v)
        end
    end
    if db.defaults and db.defaults.profile then
        FillDefaults(db.profile, db.defaults.profile)
    end
    if type(scopeData.__namespaces) == "table" then
        for name, nsData in pairs(scopeData.__namespaces) do
            local ns = db:GetNamespace(name, true)
            if ns and type(nsData) == "table" then
                for k, v in pairs(nsData) do
                    ns.profile[k] = DeepCopy(v)
                end
            end
        end
    end
    -- SetProfile fired the callbacks before the data landed; fire them again
    -- now so every module rebuilds from what was just written, in the same
    -- order a real profile switch uses.
    if db.callbacks and db.callbacks.Fire then
        db.callbacks:Fire("OnProfileChanged", db, db:GetCurrentProfile())
    end
end

local function GetScopeProfileData(scope)
    local PC = RealUI.ProfileCoordinator
    if scope == PC.SCOPE_CORE then
        if RealUI.db then
            return ProfileWithNamespaces(RealUI.db)
        end
    elseif scope == PC.SCOPE_SKINS then
        local skinsDB = GetSkinsDB()
        if skinsDB then
            return ProfileWithNamespaces(skinsDB)
        end
    elseif scope == PC.SCOPE_ACTIONBARS then
        local AceAddon = _G.LibStub and _G.LibStub("AceAddon-3.0", true)
        local rab = AceAddon and AceAddon:GetAddon("RealUIActionBars", true)
        if rab and rab.db then
            return ProfileWithNamespaces(rab.db)
        end
        -- Fallback: read from the raw saved variable
        local sv = _G.RealUI_ActionBarsDB
        if type(sv) == "table" and type(sv.profileKeys) == "table" and RealUI.key then
            local profileName = sv.profileKeys[RealUI.key]
            if profileName and sv.profiles and sv.profiles[profileName] then
                return sv.profiles[profileName]
            end
        end
    end
    return nil
end

--- Build the header string for an export.
local function BuildHeader(scopeNames)
    local version = GetVersion()
    local timestamp = tostring(_G.time())
    local scopes = table.concat(scopeNames, HEADER_SCOPE_SEPARATOR)
    return HEADER_PREFIX .. HEADER_SEPARATOR
        .. version .. HEADER_SEPARATOR
        .. timestamp .. HEADER_SEPARATOR
        .. scopes
end

--- Parse a header string. Returns a table with version, timestamp, scopes
--- or nil + error message on failure.
local function ParseHeader(header)
    if type(header) ~= "string" then
        return nil, "Header is not a string."
    end

    local parts = {_G.strsplit(HEADER_SEPARATOR, header)}
    if #parts < 4 then
        return nil, "Header has too few fields."
    end

    local prefix = parts[1]
    if prefix ~= HEADER_PREFIX then
        return nil, "Invalid header prefix: expected '" .. HEADER_PREFIX .. "'."
    end

    local version = parts[2]
    if not version or version == "" then
        return nil, "Missing version in header."
    end

    local timestamp = tonumber(parts[3])
    if not timestamp then
        return nil, "Invalid timestamp in header."
    end

    local scopeStr = parts[4]
    if not scopeStr or scopeStr == "" then
        return nil, "Missing scopes in header."
    end

    local scopes = {_G.strsplit(HEADER_SCOPE_SEPARATOR, scopeStr)}
    if #scopes == 0 then
        return nil, "No scopes found in header."
    end

    return {
        version = version,
        timestamp = timestamp,
        scopes = scopes,
    }
end

------------------------------------------------------------
-- Public API
------------------------------------------------------------

--- Export a single scope's active profile data.
--- @param scope string  One of ProfileCoordinator.SCOPE_CORE / SCOPE_SKINS / SCOPE_ACTIONBARS
--- @return string|nil  Encoded export string, or nil on failure
--- @return string|nil  Error message on failure
function ProfileExporter:ExportScope(scope)
    debug("ExportScope:", scope)

    local data = GetScopeProfileData(scope)
    if not data then
        return nil, "No profile data available for scope: " .. tostring(scope)
    end

    -- Deep-copy so serialization doesn't reference live tables
    local payload = {
        [scope] = DeepCopy(data),
    }

    local header = BuildHeader({scope})

    local serialized = AceSerializer:Serialize(payload)
    if not serialized then
        return nil, "Serialization failed."
    end

    local encoded = Base64Encode(serialized)
    return header .. "\n" .. encoded
end

--- Export all linked scopes into a single string.
--- @return string|nil  Encoded export string, or nil on failure
--- @return string|nil  Error message on failure
function ProfileExporter:ExportAllLinked()
    debug("ExportAllLinked")

    local PC = RealUI.ProfileCoordinator
    local payload = {}
    local scopeNames = {}

    -- Core is always included
    local coreData = GetScopeProfileData(PC.SCOPE_CORE)
    if coreData then
        payload[PC.SCOPE_CORE] = DeepCopy(coreData)
        scopeNames[#scopeNames + 1] = PC.SCOPE_CORE
    end

    -- Skins if linked
    if PC:IsScopeLinked(PC.SCOPE_SKINS) then
        local skinsData = GetScopeProfileData(PC.SCOPE_SKINS)
        if skinsData then
            payload[PC.SCOPE_SKINS] = DeepCopy(skinsData)
            scopeNames[#scopeNames + 1] = PC.SCOPE_SKINS
        end
    end

    -- Action bars if linked
    if PC:IsScopeLinked(PC.SCOPE_ACTIONBARS) then
        local barsData = GetScopeProfileData(PC.SCOPE_ACTIONBARS)
        if barsData then
            payload[PC.SCOPE_ACTIONBARS] = DeepCopy(barsData)
            scopeNames[#scopeNames + 1] = PC.SCOPE_ACTIONBARS
        end
    end

    if #scopeNames == 0 then
        return nil, "No profile data available for any scope."
    end

    local header = BuildHeader(scopeNames)

    local serialized = AceSerializer:Serialize(payload)
    if not serialized then
        return nil, "Serialization failed."
    end

    local encoded = Base64Encode(serialized)
    return header .. "\n" .. encoded
end

--- Validate an import string without applying any changes.
--- @param str string  The encoded export string
--- @return boolean  true if valid
--- @return table|string  Parsed header info on success, or error message on failure
function ProfileExporter:ValidateImportString(str)
    debug("ValidateImportString")

    if type(str) ~= "string" or str == "" then
        return false, "Import string is empty or not a string."
    end

    -- Split header from body at the first newline
    local newlinePos = str:find("\n")
    if not newlinePos then
        return false, "Import string is missing body (no newline separator)."
    end

    local headerStr = str:sub(1, newlinePos - 1)
    local body = str:sub(newlinePos + 1)

    if body == "" then
        return false, "Import string body is empty."
    end

    -- Parse header
    local headerInfo, headerErr = ParseHeader(headerStr)
    if not headerInfo then
        return false, headerErr
    end

    -- Decode base64
    local decoded = Base64Decode(body)
    if not decoded or decoded == "" then
        return false, "Base64 decoding failed."
    end

    -- Deserialize
    local ok, payload = AceSerializer:Deserialize(decoded)
    if not ok then
        return false, "Deserialization failed: " .. tostring(payload)
    end

    if type(payload) ~= "table" then
        return false, "Deserialized payload is not a table."
    end

    -- Verify at least one scope is present
    local hasScope = false
    for _, scope in ipairs(headerInfo.scopes) do
        if payload[scope] then
            hasScope = true
            break
        end
    end
    if not hasScope then
        return false, "Payload does not contain data for any declared scope."
    end

    return true, headerInfo
end

--- Import an encoded export string, creating or overwriting profile data.
--- @param encodedString string  The full export string (header + body)
--- @param profileName string|nil  Optional target profile name; defaults to current profile
--- @return boolean  true on success
--- @return table|string  Imported scope list on success, or error message on failure
function ProfileExporter:Import(encodedString, profileName)
    debug("Import:", profileName)

    -- A bad target name makes AceDB's SetProfile error after some scopes
    -- have already been written.
    if profileName then
        local nameOk, nameErr = RealUI.ProfileCoordinator.ValidateProfileName(profileName)
        if not nameOk then
            return false, nameErr
        end
    end

    -- Validate first
    local valid, headerOrErr = self:ValidateImportString(encodedString)
    if not valid then
        return false, headerOrErr
    end

    local headerInfo = headerOrErr

    -- Version warning (newer version)
    local currentVersion = GetVersion()
    if headerInfo.version ~= currentVersion then
        -- Parse both versions for comparison
        local impParts = {_G.strsplit(".", headerInfo.version)}
        local curParts = {_G.strsplit(".", currentVersion)}
        local isNewer = false
        for i = 1, 3 do
            local imp = tonumber(impParts[i]) or 0
            local cur = tonumber(curParts[i]) or 0
            if imp > cur then
                isNewer = true
                break
            elseif imp < cur then
                break
            end
        end
        if isNewer then
            debug("Import from newer version:", headerInfo.version, "current:", currentVersion)
            -- Warn but allow (Req 11.9)
        end
    end

    -- Decode body
    local newlinePos = encodedString:find("\n")
    local body = encodedString:sub(newlinePos + 1)
    local decoded = Base64Decode(body)
    local deserOk, payload = AceSerializer:Deserialize(decoded)
    if not deserOk then
        return false, "Deserialization failed: " .. tostring(payload)
    end

    local PC = RealUI.ProfileCoordinator
    local importedScopes = {}

    for _, wireScope in ipairs(headerInfo.scopes) do
        local scopeData = payload[wireScope]
        -- Exports made before the rename name the bars scope "bt4".
        local scope = wireScope == PC.SCOPE_ACTIONBARS_LEGACY and PC.SCOPE_ACTIONBARS or wireScope
        if scopeData and type(scopeData) == "table" then
            if scope == PC.SCOPE_CORE then
                if RealUI.db then
                    -- Switch to target profile (creates it if needed)
                    local target = profileName or RealUI.db:GetCurrentProfile()
                    RealUI.db:SetProfile(target)
                    ApplyProfileWithNamespaces(RealUI.db, scopeData)
                    importedScopes[#importedScopes + 1] = scope
                end
            elseif scope == PC.SCOPE_SKINS then
                local skinsDB = GetSkinsDB()
                if skinsDB then
                    local target = profileName or skinsDB:GetCurrentProfile()
                    skinsDB:SetProfile(target)
                    ApplyProfileWithNamespaces(skinsDB, scopeData)
                    importedScopes[#importedScopes + 1] = scope
                end
            elseif scope == PC.SCOPE_ACTIONBARS then
                -- Also reached by "bt4" exports (see above), including
                -- pre-4.0 ones: an old export's BT4 root profile carried no
                -- meaningful bar data (it was namespaced), so writing its
                -- keys into RAB's root profile is harmless.
                local AceAddon = _G.LibStub and _G.LibStub("AceAddon-3.0", true)
                local rab = AceAddon and AceAddon:GetAddon("RealUIActionBars", true)
                if rab and rab.db then
                    local target = profileName or rab.db:GetCurrentProfile()
                    rab.db:SetProfile(target)
                    -- AF-D16 (B239): an export made before 4.3.0 has no Bar
                    -- Placement. The apply below writes only the keys the
                    -- string carries, so a target in Free would stay Free
                    -- with its `free` records replaced; it imports as HuD
                    -- Layout instead. Every 4.3.0 export carries `placement`
                    -- (AceDB copies the root default into the live profile),
                    -- so those import unchanged. Written into the target
                    -- before the apply fires OnProfileChanged; the decoded
                    -- payload is left as it is.
                    if scopeData.placement == nil then
                        rab.db.profile.placement = "layout"
                    end
                    ApplyProfileWithNamespaces(rab.db, scopeData)
                    importedScopes[#importedScopes + 1] = scope
                end
            end
        end
    end

    if #importedScopes == 0 then
        return false, "No scopes were imported (databases not available)."
    end

    debug("Import complete. Scopes imported:", table.concat(importedScopes, ", "))
    return true, importedScopes
end
