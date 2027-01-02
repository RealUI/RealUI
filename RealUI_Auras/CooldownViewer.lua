-- CooldownViewer.lua
-- Preset codec and merge logic for the native CooldownViewer system.
-- Graduated from RealUI_Dev/tests/CooldownViewer_MergeTest.lua.
-- Exports: Decode, Encode, MergePreset, IsPresetApplied

local CooldownViewer = {}
RealUI_Auras.CooldownViewer = CooldownViewer

-- Factory-default sentinel: CBOR-encoded empty layout [4, []]
local EMPTY_PAYLOAD = "a2JpAAA="

-- The game loads a character's saved layouts some time during login, before or
-- after PLAYER_LOGIN. Until then GetLayoutData returns an empty string, and what
-- is written is replaced by the saved copy (B452). So nothing here reads or
-- writes the layouts before this event. Registered at file load, so that an
-- early one is not missed; it also fires on a reload.
local dataLoaded = false
local onDataLoaded
do
    local frame = _G.CreateFrame("Frame")
    frame:RegisterEvent("COOLDOWN_VIEWER_DATA_LOADED")
    frame:SetScript("OnEvent", function(self)
        self:UnregisterAllEvents()
        dataLoaded = true
        if onDataLoaded then
            onDataLoaded()
        end
    end)
end

--- Call func once the saved layouts are there: now, or when they arrive.
function CooldownViewer.WhenDataLoaded(func)
    if dataLoaded then
        func()
    else
        onDataLoaded = func
    end
end

-- Set when a merge wrote a new layout in this session. Blizzard's Cooldown
-- Manager keeps the layouts it loaded until the reload the merge asks for,
-- so until then the saved data and what the viewers show differ, and the
-- tracked buff list (Tracked.lua) stays nil (aura-setup-review, review of
-- phase 7, finding 4). A reload clears it.
local mergePending = false

--- Whether a preset was merged in this session and the reload is still due.
function CooldownViewer.IsMergePending()
    return mergePending
end

local function MarkMerged()
    mergePending = true
    local Tracked = RealUI_Auras.Tracked
    if Tracked and Tracked.Request then
        Tracked.Request()
    end
end

---------------------------------------------------------------------------
-- Codec
---------------------------------------------------------------------------

--- Decode a CooldownViewer import string into a Lua table.
--- @param importStr string  "1|<base64>"
--- @return table  {[1]=version, [2]=activeLayouts, [3]=specLayouts, [4]=layoutNames}
function CooldownViewer.Decode(importStr)
    local payload = importStr:match("^%d+|(.+)$")
    if not payload then error("bad import string format") end
    local compressed = C_EncodingUtil.DecodeBase64(payload)
    if not compressed then error("DecodeBase64 failed") end
    local raw = C_EncodingUtil.DecompressString(compressed, Enum.CompressionMethod.Deflate)
    if not raw then error("DecompressString failed") end
    local data = C_EncodingUtil.DeserializeCBOR(raw)
    if not data then error("DeserializeCBOR failed") end
    return data
end

--- Encode a layout table back into a CooldownViewer import string.
--- @param data table  {[1]=version, [2]=activeLayouts, [3]=specLayouts, [4]=layoutNames}
--- @return string  "1|<base64>"
function CooldownViewer.Encode(data)
    local raw = C_EncodingUtil.SerializeCBOR(data)
    if not raw then error("SerializeCBOR failed") end
    local compressed = C_EncodingUtil.CompressString(raw, Enum.CompressionMethod.Deflate)
    if not compressed then error("CompressString failed") end
    local encoded = C_EncodingUtil.EncodeBase64(compressed)
    if not encoded then error("EncodeBase64 failed") end
    return "1|" .. encoded
end

---------------------------------------------------------------------------
-- Merge
---------------------------------------------------------------------------

-- Blizzard's CBOR roundtrip has in some cases returned stringified numeric
-- keys, so layout IDs go through tonumber.
local function FindMaxLayoutID(specLayouts, layoutNames)
    local maxID = 0
    for _, layouts in next, specLayouts do
        for id in next, layouts do
            maxID = _G.math.max(maxID, tonumber(id) or 0)
        end
    end
    for id in next, layoutNames do
        maxID = _G.math.max(maxID, tonumber(id) or 0)
    end
    return maxID
end

-- Put the layouts of one decoded preset into the decoded current data.
-- data[1]=version, data[2]=activeLayouts, data[3]=specLayouts, data[4]=layoutNames
local function MergeInto(current, preset)
    local activeLayouts = current[2]
    local specLayouts = current[3]
    local layoutNames = current[4]
    local presetNames = preset[4] or {}
    local maxID = FindMaxLayoutID(specLayouts, layoutNames)
    local added, skipped = 0, 0

    for specTag, presetLayouts in next, preset[3] or {} do
        if not specLayouts[specTag] then specLayouts[specTag] = {} end
        for layoutID, layoutData in next, presetLayouts do
            local dstName = "RealUI - " .. presetNames[layoutID]

            -- Skip if a layout with this name already exists for this spec
            local exists = false
            for existingID in next, specLayouts[specTag] do
                if layoutNames[existingID] == dstName then exists = true; break end
            end

            if exists then
                skipped = skipped + 1
            else
                maxID = maxID + 1
                specLayouts[specTag][maxID] = layoutData
                layoutNames[maxID] = dstName
                -- Set as active layout for this spec
                activeLayouts[specTag] = maxID
                added = added + 1
            end
        end
    end
    return added, skipped
end

-- Merge a list of preset strings and save the result in one write. One write
-- per preset did not hold: on a new character only the first two were kept
-- (B452). Nothing is written when every layout is there already.
local function MergePresets(presetStrs)
    if not C_CooldownViewer.IsCooldownViewerAvailable() then
        return 0, 0, "CooldownViewer unavailable"
    end
    if not dataLoaded then
        return 0, 0, "the saved cooldown layouts are not loaded yet"
    end

    local current
    local currentStr = C_CooldownViewer.GetLayoutData()
    if currentStr and currentStr ~= "" then
        local ok, decoded = pcall(CooldownViewer.Decode, currentStr)
        if not ok then
            return 0, 0, "Decode(current) failed: " .. tostring(decoded)
        end
        current = decoded
    else
        current = {}
    end
    current[2] = current[2] or {}
    current[3] = current[3] or {}
    current[4] = current[4] or {}

    local added, skipped = 0, 0
    local firstErr
    for _, presetStr in _G.ipairs(presetStrs) do
        local ok, preset = pcall(CooldownViewer.Decode, presetStr)
        if ok then
            current[1] = current[1] or preset[1]
            local a, s = MergeInto(current, preset)
            added, skipped = added + a, skipped + s
        else
            firstErr = firstErr or ("Decode(preset) failed: " .. tostring(preset))
        end
    end

    if added > 0 then
        local ok, err = pcall(function()
            C_CooldownViewer.SetLayoutData(CooldownViewer.Encode(current))
        end)
        if not ok then return 0, 0, err end
        SetCVar("cooldownViewerEnabled", 1)
        MarkMerged()
    end
    return added, skipped, firstErr
end

--- Merge a preset import string into the current live layout.
--- Existing layouts named "RealUI - <x>" are skipped (idempotent).
--- New layout IDs are assigned as max(existing IDs) + 1 (collision-safe).
--- @param presetStr string  The preset import string to merge
--- @return number added   Number of layouts added
--- @return number skipped Number of layouts skipped (already present)
--- @return string|nil err  Error message, or nil on success
function CooldownViewer.MergePreset(presetStr)
    return MergePresets({ presetStr })
end

--- Diagnostic: dump the current live CooldownViewer layout data
--- to help diagnose merge failures. Prints names, specs, and active layout
--- assignments. Handy when /reloading doesn't bring in an expected layout.
function CooldownViewer.Dump()
    if not C_CooldownViewer or not C_CooldownViewer.IsCooldownViewerAvailable() then
        print("[CDV.Dump] CooldownViewer not available")
        return
    end

    local data = C_CooldownViewer.GetLayoutData()
    if not data or data == "" then
        print("[CDV.Dump] GetLayoutData returned empty")
        return
    end

    local payload = data:match("^%d+|(.+)$") or ""
    if payload == EMPTY_PAYLOAD then
        print("[CDV.Dump] Layout data is factory-default (empty)")
        return
    end

    local ok, decoded = pcall(CooldownViewer.Decode, data)
    if not ok then
        print(("[CDV.Dump] Decode failed: %s"):format(tostring(decoded)))
        return
    end

    local version      = decoded[1]
    local activeByTag  = decoded[2] or {}
    local layoutsByTag = decoded[3] or {}
    local names        = decoded[4] or {}

    print(("[CDV.Dump] version=%s"):format(tostring(version)))

    -- Names
    local nameCount = 0
    for _ in next, names do nameCount = nameCount + 1 end
    print(("[CDV.Dump] layoutNames (%d entries):"):format(nameCount))
    for id, name in next, names do
        print(("  [%s] (%s) = %s"):format(tostring(id), type(id), tostring(name)))
    end

    -- Specs
    local specCount = 0
    for _ in next, layoutsByTag do specCount = specCount + 1 end
    print(("[CDV.Dump] specLayouts (%d spec tags):"):format(specCount))
    for specTag, layouts in next, layoutsByTag do
        local ids = {}
        for id in next, layouts do ids[#ids + 1] = tostring(id) .. "(" .. type(id) .. ")" end
        local active = activeByTag[specTag]
        print(("  specTag %s(%s) active=%s layouts=[%s]"):format(
            tostring(specTag), type(specTag),
            tostring(active),
            table.concat(ids, ",")))
    end
end

-- Register slash command for quick dump
if not _G.SLASH_REALUICDVDUMP1 then
    _G.SLASH_REALUICDVDUMP1 = "/cdvdump"
    _G.SlashCmdList["REALUICDVDUMP"] = CooldownViewer.Dump
end

---------------------------------------------------------------------------
-- MergeAllSpecsForClass — merge presets for every spec of the player's
-- class in one call. Avoids timing/per-spec issues by applying the full
-- set at once (after login or in STAGE_COOLDOWNS), so every spec
-- has its layout immediately after the next reload and spec swaps do not
-- need to mutate layout data.
--
-- @return number added  total layouts added across all specs
-- @return number skipped number of layouts already present
-- @return string|nil err first error encountered (if any)
---------------------------------------------------------------------------
function CooldownViewer.MergeAllSpecsForClass(classID)
    if not C_CooldownViewer or not C_CooldownViewer.IsCooldownViewerAvailable() then
        return 0, 0, "CooldownViewer unavailable"
    end
    classID = classID or select(3, UnitClass("player"))
    if not classID then
        return 0, 0, "unknown classID"
    end

    local Presets = RealUI_Auras and RealUI_Auras.Presets
    if not Presets then
        return 0, 0, "Presets table missing"
    end

    local presetStrs = {}
    -- Specs are 1..4 in practice; iterate a small range to cover all
    for specIndex = 1, 4 do
        local presetStr = Presets[classID * 10 + specIndex]
        if presetStr then
            presetStrs[#presetStrs + 1] = presetStr
        end
    end
    return MergePresets(presetStrs)
end

--- Check whether any RealUI preset is already applied.
--- @return boolean
function CooldownViewer.IsPresetApplied()
    if not C_CooldownViewer.IsCooldownViewerAvailable() then return false end
    local data = C_CooldownViewer.GetLayoutData()
    if not data or data == "" then return false end
    local payload = data:match("^%d+|(.+)$") or ""
    if payload == EMPTY_PAYLOAD then return false end
    local ok, decoded = pcall(CooldownViewer.Decode, data)
    if not ok then return false end
    local layoutNames = decoded[4] or {}
    for _, name in next, layoutNames do
        if type(name) == "string" and name:sub(1, 9) == "RealUI - " then
            return true
        end
    end
    return false
end

---------------------------------------------------------------------------
-- BuffIconCooldownViewer countdown numbers
-- BuffIconCooldownViewer countdown timer
--
-- Blizzard intentionally omits cooldownFont from CooldownViewerBuffIconItemTemplate
-- (compare CooldownViewerEssentialItemTemplate which has cooldownFont=GameFontHighlightHugeOutline).
-- Without a font, the built-in C-side countdown text is invisible even though the
-- CooldownFrame is driven correctly by RefreshCooldownInfo → CooldownFrame_Set.
--
-- Strategy: hook CooldownFrame_Set (global Lua function, fires AFTER CDM's
-- non-tainted RefreshCooldownInfo). Call SetCountdownFont + SetHideCountdownNumbers(false)
-- on the cooldown frame. Blizzard's own C code drives the display from there —
-- no custom timer, no OnUpdate, no C_UnitAuras, no secret-number exposure.
--
-- CDM calls SetTimerShown(false) → SetHideCountdownNumbers(true) in OnAcquireItemFrame,
-- which fires BEFORE CooldownFrame_Set in the RefreshLayout chain. Our hook therefore
-- always wins in the same refresh cycle without hooking OnAcquireItemFrame (which would
-- taint CDM's subsequent RefreshCooldownInfo call).
---------------------------------------------------------------------------
local buffIconCdEnabled     = false
local buffIconCdFont        = "GameFontHighlightHugeOutline"
local cooldownFrameSetHooked = false

local function ApplyToBuffIconCooldown(cooldown, enabled)
    if enabled then
        cooldown:SetCountdownFont(buffIconCdFont)
        cooldown:SetHideCountdownNumbers(false)
    else
        cooldown:SetHideCountdownNumbers(true)
    end
end

local function EnsureCooldownFrameSetHooked()
    if cooldownFrameSetHooked then return end
    cooldownFrameSetHooked = true

    _G.hooksecurefunc("CooldownFrame_Set", function(cooldown)
        if not buffIconCdEnabled then return end
        -- This global hook also fires for FORBIDDEN cooldowns (Blizzard's
        -- restricted nameplate aura frames route through CooldownFrame_Set);
        -- even GetParent throws on those from tainted code. pcall-guarded
        -- accessibility check first (LibStrataFix pattern).
        local ok, forbidden = _G.pcall(cooldown.IsForbidden, cooldown)
        if not ok or forbidden then return end
        -- Reading a field from a Blizzard frame is taint-safe (no write).
        local item = cooldown:GetParent()
        if not (item and item.viewerFrame == _G.BuffIconCooldownViewer) then return end
        ApplyToBuffIconCooldown(cooldown, true)
    end)
end

--- Apply or remove countdown font on all currently active BuffIcon items.
--- Call this when the setting changes at runtime, or at login.
function CooldownViewer.ApplyBuffIconCountdown(enabled)
    buffIconCdEnabled = enabled
    local viewer = _G.BuffIconCooldownViewer
    if not viewer then return end
    for _, item in next, {viewer:GetItemFrames()} do
        if item.Cooldown then
            ApplyToBuffIconCooldown(item.Cooldown, enabled)
        end
    end
end

--- Install the global CooldownFrame_Set hook. Safe to call multiple times.
function CooldownViewer.InitBuffIconCountdown()
    EnsureCooldownFrameSetHooked()
end
