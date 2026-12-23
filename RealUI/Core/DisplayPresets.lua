local _, private = ...

-- Lua Globals --
-- luacheck: globals next ipairs

-- RealUI --
local RealUI = private.RealUI

-- DisplayPresets module
-- Single source of truth for all display preset data.
-- The UI, auto-suggest logic, and apply logic all read from this table.

local DisplayPresets = {}
RealUI.DisplayPresets = DisplayPresets

---------------------------------------------------------------------------
-- Preset Data Table (ordered — display order matches table order)
---------------------------------------------------------------------------
local DISPLAY_PRESETS = {
    {
        id              = "laptop",
        name            = "Laptop / Compact",
        description     = "Small screen or high-DPI 1080p. Tight layout, pixel-perfect scale.",
        customScale     = 1,        -- pixel-perfect (recalculated by isPixelScale)
        isHighRes       = false,
        isPixelScale    = true,
        gameCursorScale = 1.0,
        fontScale       = 1.0,
        chatFontSize    = 12,
        uiModScale      = 1,
    },
    {
        id              = "standard",
        name            = "Desktop Standard",
        description     = "24\" monitor, 1080p-1440p. Balanced defaults.",
        customScale     = 1,        -- pixel-perfect (recalculated by isPixelScale)
        isHighRes       = false,
        isPixelScale    = true,
        gameCursorScale = 1.0,
        fontScale       = 1.0,
        chatFontSize    = 14,
        uiModScale      = 1,
    },
    {
        id              = "highres",
        -- B214: was "Desktop High-Res", which read as the HiDPI switch. It is
        -- the opposite: a fixed canvas that must run with HiDPI off.
        name            = "Desktop 1440p",
        description     = "27\" monitor, 1440p, or the 1440p look on a 4K screen. Between 1080p and 4K density. Keep HiDPI off.",
        -- Canvas-based, not pixel-based. The layouts are built on the ~1080-unit
        -- canvas that Desktop Standard and 4K Desk both run; HiDPI doubling at
        -- 1440p (0.53 * 2) shrank it to 718 units and pushed everything out of
        -- place. 0.64 = 768/1200: a 1200-unit canvas, slightly denser than 1080p.
        customScale     = 0.64,
        isHighRes       = false,
        isPixelScale    = false,
        gameCursorScale = 1.1,
        fontScale       = 1.0,
        chatFontSize    = 14,
        uiModScale      = 1,
    },
    {
        id              = "4k_desk",
        name            = "4K Desk",
        description     = "27-32\" monitor, 2160p. Larger UI scale.",
        customScale     = 1,        -- pixel-perfect (recalculated by isPixelScale)
        isHighRes       = true,     -- HiDPI: engineScale = pixelScale * 2
        isPixelScale    = true,
        gameCursorScale = 1.2,
        fontScale       = 1.0,
        chatFontSize    = 14,
        -- Pixel-perfect at 2160p lands around 0.36 effective scale, which
        -- leaves the HuD config bar labels and infobar text too small to read.
        -- 4K Theater already compensates at 1.25 from an even smaller 0.30
        -- base; this preset had no compensation at all.
        uiModScale      = 1.25,    -- boost infobar/HuD elements via Scale.Value()
    },
    {
        id              = "4k_theater",
        name            = "4K Theater",
        description     = "38\"+ screen at desk or couch. Compact scale for large displays.",
        customScale     = 0.30,     -- engine = 0.30 * 2 = 0.60 with HiDPI
        isHighRes       = true,     -- HiDPI: crisp 2x rendering
        isPixelScale    = false,    -- manual scale — smaller than pixel-perfect HiDPI
        gameCursorScale = 1.3,
        fontScale       = 1.0,
        chatFontSize    = 15,
        uiModScale      = 1.25,    -- boost infobar/HuD elements via Scale.Value()
    },
    {
        id              = "ultrawide",
        name            = "Ultrawide",
        description     = "21:9 or 32:9 aspect ratio. Aspect-aware layout.",
        customScale     = 1,        -- pixel-perfect (recalculated by isPixelScale)
        isHighRes       = false,
        isPixelScale    = true,
        gameCursorScale = 1.0,
        fontScale       = 1.0,
        chatFontSize    = 14,
        uiModScale      = 1,
        chatAnchor      = "left",
    },
}

---------------------------------------------------------------------------
-- Lookup table (built once from DISPLAY_PRESETS)
---------------------------------------------------------------------------
local presetById = {}
for _, preset in ipairs(DISPLAY_PRESETS) do
    presetById[preset.id] = preset
end

---------------------------------------------------------------------------
-- Public API
---------------------------------------------------------------------------

--- Return the preset table for a given id, or nil if not found.
-- @param id string  Preset identifier (e.g. "laptop", "4k_desk")
-- @return table|nil
function DisplayPresets.GetById(id)
    return presetById[id]
end

--- Return the ordered list of all presets.
-- @return table  The DISPLAY_PRESETS array (do not modify)
function DisplayPresets.GetAll()
    return DISPLAY_PRESETS
end

--- Auto-suggest the best resolution preset for the current display.
-- Uses GetPhysicalScreenSize() for pixel dimensions and derives effective
-- scale as screenH / 768 (GetScreenDPIScale() is not a reliable WoW API).
-- Rules are evaluated in order — first match wins:
--   1. Width/height ratio > 2.1 → "ultrawide"
--   2. Height ≥ 2160           → "4k_desk"
--   3. Height ≥ 1440           → "highres" (fixed 1200-unit canvas, no HiDPI)
--   4. Height ≥ 1080 and effectiveScale > 1.5 → "laptop"
--   5. Default                 → "standard"
-- "4k_theater" is never auto-suggested (Req 3.3).
-- @return string  Preset id
function DisplayPresets.Suggest()
    local screenW, screenH = _G.GetPhysicalScreenSize()
    local ratio = screenW / screenH
    local effectiveScale = screenH / 768

    if ratio > 2.1 then
        return "ultrawide"
    elseif screenH >= 2160 then
        return "4k_desk"
    elseif screenH >= 1440 then
        return "highres"
    elseif screenH >= 1080 and effectiveScale > 1.5 then
        return "laptop"
    else
        return "standard"
    end
end

---------------------------------------------------------------------------
-- Migration Seed (Task 4.2)
-- On first run (presetId == false), copy the current character's
-- SkinsDB.profile scale values into RealUI.db.global.display as a
-- starting point, then set presetId = nil (configured, no named preset).
---------------------------------------------------------------------------
function DisplayPresets.MigrateSeed()
    local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
    if not display then return end

    -- One-time fix: detect and repair SkinsDB scale values that were
    -- corrupted by an earlier version of DisplayPresets.Apply() which
    -- incorrectly wrote abstract preset values (e.g. customScale = 1.25,
    -- isHighRes = true) into SkinsDB.profile. The Skins module interprets
    -- those differently, causing extreme UI scale on reload.
    local Skins = RealUI:GetModule("Skins", true)
    if Skins and Skins.db then
        local skinsProfile = Skins.db.profile
        local dbg = RealUI.db and RealUI.db.global
        local repaired = dbg and dbg.tags and dbg.tags.skinsScaleRepaired

        if skinsProfile and not repaired then
            -- Detect corruption: customScale should be near pixel-perfect
            -- (768/screenH) when isPixelScale is true, or a small value
            -- when isPixelScale is false. Preset values like 1.25 or 1.5
            -- with isHighRes = true are the telltale sign.
            local _, screenH = _G.GetPhysicalScreenSize()
            local pixelScale = 768 / screenH
            local cs = skinsProfile.customScale or 1

            -- If customScale is far above pixel-perfect AND isHighRes is
            -- true on a display that doesn't need it, reset to defaults.
            -- On a 4K display (pixelScale ~0.36), a customScale of 1.0+
            -- with isHighRes = true is clearly wrong.
            local isSuspicious = (cs > pixelScale * 2) and skinsProfile.isHighRes == true

            if isSuspicious then
                skinsProfile.customScale = 1
                skinsProfile.isHighRes   = false
                skinsProfile.isPixelScale = true
            end

            -- Mark as repaired so we don't re-check every login
            if dbg.tags then
                dbg.tags.skinsScaleRepaired = true
            end
        end
    end

    -- One-time (B214): HiDPI left on over a preset that runs without it. The
    -- check above only fires past twice pixel-perfect, so Desktop 1440p's
    -- fixed 0.64 doubled to 1.28 on a 4K screen slipped through. The usual
    -- source was the install wizard re-forcing HiDPI on 4K after the reload
    -- that followed the preset (fixed in InstallWizard.lua). The preset is
    -- the user's stated choice, so it wins once; turning HiDPI on again
    -- afterwards is deliberate (the Skins toggle asks first) and is kept.
    local tags = RealUI.db.global.tags
    if Skins and Skins.db and tags and not tags.hidpiPresetRepaired then
        tags.hidpiPresetRepaired = true
        local skinsProfile = Skins.db.profile
        local preset = display.presetId and DisplayPresets.GetById(display.presetId)
        if skinsProfile and preset and not preset.isHighRes and skinsProfile.isHighRes then
            skinsProfile.isHighRes = false
            display.isHighRes = false
        end
    end

    -- One-time: Desktop High-Res used to be HiDPI (0.53 * 2 at 1440p, a
    -- 718-unit canvas). Re-apply the preset so stored profiles pick up its
    -- new fixed scale; Apply prompts the reload the engine scale needs.
    local dbg = RealUI.db.global
    if display.presetId == "highres" and dbg.tags and not dbg.tags.highresCanvasMigrated then
        dbg.tags.highresCanvasMigrated = true
        local skinsProfile = Skins and Skins.db and Skins.db.profile
        if skinsProfile and skinsProfile.isHighRes then
            DisplayPresets.Apply("highres", display.hdrEnabled)
        end
    end

    -- Only run seed when presetId is exactly false (not yet configured)
    if display.presetId ~= false then return end

    -- Read current character's SkinsDB.profile values
    if Skins and Skins.db then
        local skinsProfile = Skins.db.profile
        if skinsProfile then
            if skinsProfile.customScale then
                display.customScale = skinsProfile.customScale
            end
            if skinsProfile.isHighRes ~= nil then
                display.isHighRes = skinsProfile.isHighRes
            end
            if skinsProfile.isPixelScale ~= nil then
                display.isPixelScale = skinsProfile.isPixelScale
            end
        end
    end

    -- Mark as configured (no named preset yet)
    display.presetId = nil
end

---------------------------------------------------------------------------
-- Font Scale (Task 6.2)
-- Apply fontScale multiplier to chat frames and the tooltip font objects.
---------------------------------------------------------------------------

--[[ B166, 2026-10-05: no state on Blizzard frames (tracker taint doctrine R1).
     The previous scale used to live in `_realuiFontScale` fields written onto
     ChatFrameN and onto every GameTooltipTextLeft/RightN, and tooltip text was
     scaled with SetFont on each of those lines, which tooltip layout measures
     (R3) and which missed every line past 30. Now:
     - chat: same FCF_SetChatWindowFontSize call, previous scale kept in a
       RealUI-owned weak-keyed table;
     - tooltips: the three tooltip font objects are scaled from the size they
       had the first time this ran (after Aurora's font setup), so repeated
       calls do not compound and every line that uses them follows.

     tracker-widget-taint-rewrite 5.7: the ObjectiveTrackerFrame:SetScale(scale)
     that was here is removed. A scale change fires the tracker container's
     OnSizeChanged -> MarkDirty, so the tracker laid itself out under RealUI
     taint at every preset change (and at login when the font scale was not
     1.0). The tracker text no longer follows the font scale. If it should, the
     clean route is Edit Mode's tracker TextSize setting
     (Enum.EditModeObjectiveTrackerSetting.TextSize) in RealUI's Edit Mode
     layout, under that path's own taint rules (EditModeManager.lua:68-78);
     not built. ]]

local chatFontScale = _G.setmetatable({}, {__mode = "k"}) -- chatFrame -> last scale applied

-- Font objects every GameTooltip line inherits from
-- (Blizzard_Fonts_Shared/Shared/FontStyles.xml:314-322).
local TOOLTIP_FONTS = {"GameTooltipHeaderText", "GameTooltipText", "GameTooltipTextSmall"}
local tooltipBaseSize = {} -- font object name -> size before any RealUI scale
local RefreshTooltipFontScale

--- Apply font scale multiplier to chat frames and tooltips.
-- @param scale number  The font scale multiplier (e.g. 1.0, 1.1, 1.3)
function DisplayPresets.RefreshFontScale(scale)
    if not scale then return end

    -- Chat frames: adjust font size for all chat windows
    for i = 1, _G.NUM_CHAT_WINDOWS do
        local chatFrame = _G["ChatFrame" .. i]
        if chatFrame then
            local _, size = chatFrame:GetFont()
            if size then
                -- Undo previous fontScale before applying new one
                local prevScale = chatFontScale[chatFrame] or 1
                local baseSize = size / prevScale
                _G.FCF_SetChatWindowFontSize(nil, chatFrame, baseSize * scale)
                chatFontScale[chatFrame] = scale
            end
        end
    end

    RefreshTooltipFontScale(scale)
end

-- Tooltips: scale the font objects, from their stored base size
RefreshTooltipFontScale = function(scale)
    for _, fontName in ipairs(TOOLTIP_FONTS) do
        local fontObject = _G[fontName]
        if fontObject then
            local fontFile, fontSize, fontFlags = fontObject:GetFont()
            if fontFile and fontSize then
                local baseSize = tooltipBaseSize[fontName]
                if not baseSize then
                    baseSize = fontSize
                    tooltipBaseSize[fontName] = baseSize
                end
                fontObject:SetFont(fontFile, baseSize * scale, fontFlags)
            end
        end
    end
end

---------------------------------------------------------------------------
-- Apply (Task 4.3)
-- Reset Skins scale settings to optimized defaults for the selected
-- display preset, apply cursor scale, chat font size, font scale, and
-- color mode. Prompts reload since engine scale can only change at login.
---------------------------------------------------------------------------

--- Apply a display preset by id with an independent HDR toggle.
-- Resets Skins scale settings to the preset's optimized defaults, writes
-- to global storage, applies cursor/font/color settings, and prompts
-- reload for the engine scale change to take effect.
-- @param id string  Preset identifier (e.g. "laptop", "4k_desk")
-- @param hdrEnabled boolean  Whether HDR color mode is enabled
function DisplayPresets.Apply(id, hdrEnabled)
    local preset = DisplayPresets.GetById(id)
    if not preset then return end

    -- Derive color mode from the independent HDR toggle (unticking HDR keeps
    -- a colour-blind mode chosen on the Skins page)
    local colorMode = DisplayPresets.ResolveColorMode(hdrEnabled)

    -- Write to global storage
    local display = RealUI.db.global.display
    display.presetId     = id
    display.customScale  = preset.customScale
    -- Compute the actual customScale to write. When isPixelScale is true,
    -- UpdateUIScale will recalculate it as 768/screenH, but we need to
    -- store that value now so ResetScale doesn't use a stale value (like 1)
    -- before UpdateUIScale runs on reload.
    local actualCustomScale = preset.customScale
    if preset.isPixelScale then
        local _, screenH = _G.GetPhysicalScreenSize()
        actualCustomScale = RealUI.Scale and RealUI.Scale.Round(768 / screenH, 2) or (768 / screenH)
    end

    display.customScale  = actualCustomScale
    display.isHighRes    = preset.isHighRes
    display.isPixelScale = preset.isPixelScale
    display.fontScale    = preset.fontScale
    display.hdrEnabled   = hdrEnabled
    display.colorMode    = colorMode

    -- Write scale settings to SkinsDB.profile — this is the "reset to
    -- optimized defaults" action. The Skins module reads these on reload.
    local Skins = RealUI:GetModule("Skins", true)
    if Skins and Skins.db then
        local skinsProfile = Skins.db.profile
        if skinsProfile then
            skinsProfile.customScale  = actualCustomScale
            skinsProfile.isHighRes    = preset.isHighRes
            skinsProfile.isPixelScale = preset.isPixelScale
            skinsProfile.uiModScale   = preset.uiModScale or 1
        end
    end

    -- Fallback: also write directly to the saved variable in case the
    -- Skins module hasn't created its AceDB yet (e.g. during wizard).
    -- B337: with "Skins" switching by spec, each spec's profile has a Skins
    -- profile of the same name, and the screen is the same for all.
    if _G.RealUI_SkinsDB and _G.RealUI_SkinsDB.profiles then
        local Coordinator = RealUI.ProfileCoordinator
        local names = {}
        if Coordinator and Coordinator:IsScopeLinked(Coordinator.SCOPE_SKINS) then
            names = RealUI.LayoutManager:GetProfileNames()
        end
        names[#names + 1] = Skins and Skins.db and Skins.db:GetCurrentProfile() or "RealUI"
        for _, name in _G.ipairs(names) do
            local svProfile = _G.RealUI_SkinsDB.profiles[name]
            if svProfile then
                svProfile.customScale  = actualCustomScale
                svProfile.isHighRes    = preset.isHighRes
                svProfile.isPixelScale = preset.isPixelScale
                svProfile.uiModScale   = preset.uiModScale or 1
            end
        end
    end

    -- Apply cursor scale CVar
    _G.SetCVar("gameCursorScale", preset.gameCursorScale)

    -- Apply chat font size
    if preset.chatFontSize then
        for i = 1, _G.NUM_CHAT_WINDOWS do
            local chatFrame = _G["ChatFrame" .. i]
            if chatFrame then
                _G.FCF_SetChatWindowFontSize(nil, chatFrame, preset.chatFontSize)
                -- Unscaled now, so RefreshFontScale below scales from it
                chatFontScale[chatFrame] = 1
            end
        end
    end

    -- Apply font scale from preset (user can override later via config panel)
    if DisplayPresets.RefreshFontScale then
        DisplayPresets.RefreshFontScale(preset.fontScale)
    end

    -- Apply color mode via Aurora
    local Aurora = _G.Aurora
    if Aurora and Aurora.Color and Aurora.Color.SetMode then
        Aurora.Color.SetMode(colorMode)
    end

    -- Rebuild EditMode layouts with the new display preset positions
    if RealUI.EditModeManager and RealUI.EditModeManager:IsInitialized() then
        local role = (RealUI.cLayout == 2) and "healing" or "dpstank"
        RealUI.EditModeManager:ApplyLayout(role, id)
    end

    -- Engine scale changes require a reload to take effect. The wizard-active
    -- suppression now lives in RealUI:ReloadUIDialog, so every caller gets it.
    if RealUI.ReloadUIDialog then
        RealUI:ReloadUIDialog()
    end
end

---------------------------------------------------------------------------
-- ApplyStored (Task 4.4)
-- On PLAYER_ENTERING_WORLD, read RealUI.db.global.display and re-apply
-- stored settings if presetId is not false.
---------------------------------------------------------------------------

--- Re-apply stored display settings from global storage.
-- Called on PLAYER_ENTERING_WORLD so that alts benefit from the same
-- display configuration without running the wizard again.
-- Applies cursor scale, chat font size, font scale, and HDR/color mode.
-- Does NOT write to SkinsDB — Apply() already saved those values and
-- they persist across sessions. Writing here would trigger a spurious
-- reload dialog from UpdateUIScale.
--[[ Colour modes (B164). Aurora has five; RealUI used to reach only two of
     them through the Display Setup HDR checkbox. `display.colorMode` is the
     stored choice (account-wide, like the rest of `display`), set from the
     Skins page or Display Setup. `hdrEnabled` is kept in step for the wizard's
     checkbox and older code. A profile from before colorMode existed has
     only hdrEnabled, which still resolves. ]]
DisplayPresets.colorModes = {
    {key = "Normal",       name = "Normal"},
    {key = "HDR",          name = "HDR"},
    {key = "Deuteranopia", name = "Deuteranopia (red-green)"},
    {key = "Protanopia",   name = "Protanopia (red-weak)"},
    {key = "Tritanopia",   name = "Tritanopia (blue-yellow)"},
}

--- The stored colour mode, for display in the config.
function DisplayPresets.GetColorMode()
    local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
    if not display then return "Normal" end
    return display.colorMode or (display.hdrEnabled and "HDR" or "Normal")
end

--- The mode an HDR checkbox state means: HDR when ticked; otherwise the
--- stored non-HDR mode, so unticking HDR does not drop a colour-blind mode.
function DisplayPresets.ResolveColorMode(hdrEnabled)
    if hdrEnabled then return "HDR" end
    local current = DisplayPresets.GetColorMode()
    return current ~= "HDR" and current or "Normal"
end

--- Store and apply a colour mode, then offer the reload that re-skins
--- everything in it (a live switch only repaints frame backdrops).
--- @param onClose boolean  offer it when the settings window closes, not now
function DisplayPresets.SetColorMode(mode, onClose)
    local display = RealUI.db.global.display
    if mode == DisplayPresets.GetColorMode() then return end
    display.colorMode = mode
    display.hdrEnabled = mode == "HDR"

    local Aurora = _G.Aurora
    if Aurora and Aurora.Color and Aurora.Color.SetMode then
        Aurora.Color.SetMode(mode)
    end
    if onClose then
        RealUI:FlagReloadPending()
    else
        RealUI:ReloadUIDialog()
    end
end

--- B164: the colour mode to apply at load, or nil when there is nothing to
--- apply: no explicit choice and no display preset (ApplyStored leaves the
--- mode alone then too). RealUI_Skins applies it before Aurora skins
--- anything; ApplyStored's own SetMode at PLAYER_ENTERING_WORLD is then a
--- no-op.
function DisplayPresets.GetStoredColorMode()
    local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
    if not display then return nil end
    if display.colorMode then return display.colorMode end
    if display.presetId == false then return nil end
    return display.hdrEnabled and "HDR" or "Normal"
end

function DisplayPresets.ApplyStored()
    local display = RealUI.db and RealUI.db.global and RealUI.db.global.display
    if not display then return end

    -- Only re-apply if a preset has been configured (presetId is not false)
    if display.presetId == false then return end

    -- Ensure modded frames use the correct scale immediately.
    -- UpdateUIScale recalculates customScale for pixel-perfect mode and
    -- calls UpdateModScale which fixes infobar/modded frame sizes.
    -- Called without fromConfig so it does NOT trigger a reload dialog.
    if RealUI.UpdateUIScale then
        RealUI.UpdateUIScale()
    end

    -- Apply cursor scale CVar
    local chatFontSize
    if display.presetId then
        local preset = DisplayPresets.GetById(display.presetId)
        if preset then
            if preset.gameCursorScale then
                _G.SetCVar("gameCursorScale", preset.gameCursorScale)
            end
            chatFontSize = preset.chatFontSize
        end
    end

    --[[ Chat font at login, in one pass. This used to scale the chat windows
         straight away (RefreshFontScale) and then, a second later, reset them
         to the preset's unscaled size, so the scale was lost on chat and the
         remembered scale no longer matched (the next slider change shrank the
         font). Without a preset size it compounded instead: the scaled size is
         saved by FCF_SetChatWindowFontSize (SetChatWindowSize), and every login
         scaled the saved size again. Now: the preset size times the scale, or
         the saved size left as it is, with the scale it carries remembered. ]]
    local fontScale = display.fontScale or 1.0
    if chatFontSize or fontScale ~= 1.0 then
        _G.C_Timer.After(1, function()
            for i = 1, _G.NUM_CHAT_WINDOWS do
                local chatFrame = _G["ChatFrame" .. i]
                if chatFrame then
                    if chatFontSize then
                        _G.FCF_SetChatWindowFontSize(nil, chatFrame, chatFontSize * fontScale)
                    end
                    chatFontScale[chatFrame] = fontScale
                end
            end
        end)
    end

    -- Apply stored font scale to the tooltip fonts (not saved by the client)
    if fontScale ~= 1.0 then
        RefreshTooltipFontScale(fontScale)
    end

    -- Apply HDR / color mode via Aurora (guarded — Integration may not be ready)
    local colorMode = DisplayPresets.GetStoredColorMode() or "Normal"
    local Aurora = _G.Aurora
    if Aurora and Aurora.Color and Aurora.Color.SetMode then
        Aurora.Color.SetMode(colorMode)
    end
end

---------------------------------------------------------------------------
-- Event Registration
-- Register PLAYER_ENTERING_WORLD to run migration seed and ApplyStored.
---------------------------------------------------------------------------
local eventFrame = _G.CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" then
        -- Run one-time migration seed first
        DisplayPresets.MigrateSeed()
        -- Then re-apply stored settings
        DisplayPresets.ApplyStored()
        -- Unregister after first run — settings are applied once at login
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    end
end)
