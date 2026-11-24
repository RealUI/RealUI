local ADDON_NAME, private = ... -- luacheck: ignore

-- Lua Globals --
-- luacheck: globals next type pairs ipairs table pcall print string _G

-- RealUI HuD Positioning and Sizing System
-- This module handles HuD position calculation, size scaling, and resolution-specific optimization

local RealUI = private.RealUI
local debug = RealUI.GetDebug("HuDPositioning")

local HuDPositioning = {}
RealUI.HuDPositioning = HuDPositioning

-- HuD Positioning Constants
local HUD_SIZES = {
    [1] = { name = "Small", scale = 0.8, description = "Compact HuD for smaller screens" },
    [2] = { name = "Large", scale = 1.0, description = "Standard HuD size" },
    [3] = { name = "Extra Large", scale = 1.2, description = "Larger HuD for high resolution displays" }
}

local RESOLUTION_THRESHOLDS = {
    LOW_RES = 1080,      -- Below this height is considered low resolution
    HIGH_RES = 1440,     -- Above this height is considered high resolution
    ULTRA_HIGH_RES = 2160 -- 4K and above
}

-- HuD positioning state
local hudState = {
    currentSize = 2,
    currentScale = 1.0,
    basePositions = {},
    calculatedPositions = {},
    resolutionOptimized = false,
    screenWidth = 0,
    screenHeight = 0,
    aspectRatio = 0,
    initialized = false
}

-- HuD Position Calculation Functions

function HuDPositioning:Initialize()
    debug("Initializing HuDPositioning system")

    if hudState.initialized then
        debug("HuDPositioning already initialized")
        return true
    end

    -- Get current screen resolution
    self:UpdateScreenResolution()

    -- Load HuD size from database
    self:LoadHuDSize()

    --[[ B92: `hudState.currentSize` is a CACHE of `db.profile.settings.hudSize`,
         and it used to be filled exactly once, here. Nothing re-read it when
         the profile changed — and a spec swap changes the profile (layout 1 →
         "RealUI", layout 2 → "RealUI-Healing"). Two failures followed:

         1. Stale reads. `GetHuDSizeOffset` below keys `RealUI.hudSizeOffsets`
            off the cache while `Positioners.GetKeyAdjust` reads the LIVE
            `ndb.settings.hudSize`. After a swap those disagree, so calculated
            positions and applied positions use different HuD sizes.
         2. Stale WRITES, which is the damaging half. `SetHuDSize` ends in
            `SaveHuDSize`, which writes the cache into whatever profile is
            current — so the resolution optimiser (`ApplyResolutionOptimizations`,
            which calls SetHuDSize from cache comparisons) could stamp the
            PREVIOUS profile's size onto the new one. That is how two profiles
            silently end up on different HuD sizes without the user ever
            touching the "Use Large HuD" box, which is exactly the beta 9
            report: identical `UFHorizontal = 200` in both profiles rendering
            at visibly different widths, because the applied offset is
            +100 at Large and +0 at Small.

         Re-read on every profile change. ]]
    local db = RealUI.db
    if db and db.RegisterCallback then
        db.RegisterCallback(self, "OnProfileChanged", "OnProfileUpdate")
        db.RegisterCallback(self, "OnProfileCopied", "OnProfileUpdate")
        db.RegisterCallback(self, "OnProfileReset", "OnProfileUpdate")
    end

    -- Initialize base positions from RealUI defaults
    self:InitializeBasePositions()

    -- Calculate initial positions
    self:CalculatePositions()

    -- Apply resolution-specific optimizations
    self:ApplyResolutionOptimizations()

    -- Register for resolution change events
    self:RegisterEvents()

    hudState.initialized = true
    debug("HuDPositioning initialized successfully")
    return true
end

function HuDPositioning:UpdateScreenResolution()
    local width, height = _G.GetPhysicalScreenSize()

    hudState.screenWidth = width
    hudState.screenHeight = height
    hudState.aspectRatio = width / height

    debug("Screen resolution updated:", width, "x", height, "Aspect ratio:", hudState.aspectRatio)

    -- Trigger position recalculation if initialized
    if hudState.initialized then
        self:CalculatePositions()
        self:ApplyResolutionOptimizations()
    end
end

function HuDPositioning:InitializeBasePositions()
    debug("Initializing base positions from RealUI defaults")

    if not RealUI.defaultPositions then
        debug("RealUI.defaultPositions not available")
        return false
    end

    -- Deep copy default positions to avoid modifying originals
    hudState.basePositions = {}
    for layoutId, positions in pairs(RealUI.defaultPositions) do
        hudState.basePositions[layoutId] = {}
        for key, value in pairs(positions) do
            hudState.basePositions[layoutId][key] = value
        end
    end

    debug("Base positions initialized for", #hudState.basePositions, "layouts")
    return true
end

function HuDPositioning:LoadHuDSize()
    debug("Loading HuD size from database")

    local db = RealUI.db
    if db and db.profile and db.profile.settings then
        local savedSize = db.profile.settings.hudSize
        if savedSize and HUD_SIZES[savedSize] then
            hudState.currentSize = savedSize
            hudState.currentScale = HUD_SIZES[savedSize].scale
            debug("Loaded HuD size:", savedSize, "Scale:", hudState.currentScale)
        else
            debug("Invalid or missing HuD size, using default")
            hudState.currentSize = 2
            hudState.currentScale = 1.0
        end
    else
        debug("Database not available, using default HuD size")
        hudState.currentSize = 2
        hudState.currentScale = 1.0
    end
end

--- Re-sync the cached HuD size after a profile switch (B92).
-- Read-only on purpose: this must never write, or it would push the outgoing
-- profile's size into the incoming one — the fault it exists to prevent.
function HuDPositioning:OnProfileUpdate()
    self:LoadHuDSize()
end

function HuDPositioning:SaveHuDSize()
    debug("Saving HuD size to database")

    local db = RealUI.db
    if db and db.profile and db.profile.settings then
        db.profile.settings.hudSize = hudState.currentSize
        debug("HuD size saved:", hudState.currentSize)
        return true
    end

    debug("Database not available for saving")
    return false
end

-- HuD Size Management

function HuDPositioning:SetHuDSize(sizeId)
    if not HUD_SIZES[sizeId] then
        debug("Invalid HuD size ID:", sizeId)
        return false
    end

    debug("Setting HuD size to:", sizeId, HUD_SIZES[sizeId].name)

    hudState.currentSize = sizeId
    hudState.currentScale = HUD_SIZES[sizeId].scale

    -- Recalculate positions with new size
    self:CalculatePositions()

    -- Save to database
    self:SaveHuDSize()

    -- Notify other systems of the change
    self:NotifyHuDSizeChange(sizeId)

    return true
end

function HuDPositioning:GetHuDSize()
    return hudState.currentSize
end

function HuDPositioning:GetHuDScale()
    return hudState.currentScale
end

function HuDPositioning:GetHuDSizeInfo(sizeId)
    sizeId = sizeId or hudState.currentSize
    return HUD_SIZES[sizeId]
end

function HuDPositioning:GetAvailableHuDSizes()
    local sizes = {}
    for id, info in pairs(HUD_SIZES) do
        sizes[id] = {
            id = id,
            name = info.name,
            scale = info.scale,
            description = info.description
        }
    end
    return sizes
end

-- Position Calculation System

function HuDPositioning:CalculatePositions()
    debug("Calculating HuD positions for size:", hudState.currentSize, "scale:", hudState.currentScale)

    if not hudState.basePositions then
        debug("Base positions not initialized")
        return false
    end

    hudState.calculatedPositions = {}

    -- Calculate positions for each layout
    for layoutId, basePositions in pairs(hudState.basePositions) do
        hudState.calculatedPositions[layoutId] = {}

        for positionKey, baseValue in pairs(basePositions) do
            local calculatedValue = self:CalculatePositionValue(positionKey, baseValue, layoutId)
            hudState.calculatedPositions[layoutId][positionKey] = calculatedValue
        end

        debug("Calculated positions for layout", layoutId, "with", #hudState.calculatedPositions[layoutId], "elements")
    end

    -- Update RealUI position data
    self:UpdateRealUIPositions()

    return true
end

function HuDPositioning:CalculatePositionValue(positionKey, baseValue, layoutId)
    local calculatedValue = baseValue

    -- Apply size-based scaling for specific position types
    if self:IsScalablePosition(positionKey) then
        calculatedValue = baseValue * hudState.currentScale
    end

    -- B102: no RealUI.hudSizeOffsets here. Every reader adds the size offset
    -- at READ time (Positioners.GetKeyAdjust, RealUI_ActionBars Integration's
    -- topYOfs), so baking it in counted it twice: -40 instead of -20 on
    -- ActionBarsY and both cast bar Y keys at Large. Calculated values are
    -- pre-offset now, like the runtime-owned UFHorizontal always was.

    -- Apply resolution-specific adjustments
    calculatedValue = self:ApplyResolutionAdjustment(positionKey, calculatedValue, layoutId)

    return calculatedValue
end

function HuDPositioning:IsScalablePosition(positionKey)
    -- Define which position types should be scaled with HuD size
    -- (B13: SpellAlertWidth is retired — spell alerts are statically
    -- center-anchored and sized by Modules/SpellAlerts.lua's scale setting.
    -- Stale SpellAlertWidth values in saved profiles are simply ignored.)
    local scalablePositions = {
        ["UFHorizontal"] = true,
        ["ActionBarsY"] = true,
        ["ActionBarsBotY"] = true,
        ["CastBarPlayerY"] = true,
        ["CastBarTargetY"] = true
    }

    return scalablePositions[positionKey] == true
end

function HuDPositioning:ApplyResolutionAdjustment(positionKey, value, layoutId)
    local adjustedValue = value

    -- Apply aspect ratio corrections
    if hudState.aspectRatio > 0 then
        if positionKey:find("X") and hudState.aspectRatio > 1.8 then
            -- Ultra-wide screen adjustments
            adjustedValue = adjustedValue * 1.1
        elseif positionKey:find("Y") and hudState.aspectRatio < 1.5 then
            -- Tall screen adjustments
            adjustedValue = adjustedValue * 0.9
        end
    end

    -- Apply resolution-based scaling
    if hudState.screenHeight > 0 then
        local resolutionScale = self:GetResolutionScale()
        if resolutionScale ~= 1.0 and self:IsResolutionScalablePosition(positionKey) then
            adjustedValue = adjustedValue * resolutionScale
        end
    end

    return adjustedValue
end

function HuDPositioning:IsResolutionScalablePosition(positionKey)
    -- Define which positions should be adjusted for resolution
    local resolutionScalablePositions = {
        ["HuDY"] = true,
        ["ActionBarsY"] = true,
        ["ActionBarsBotY"] = true,
        ["BossY"] = true
    }

    return resolutionScalablePositions[positionKey] == true
end

function HuDPositioning:GetResolutionScale()
    if hudState.screenHeight <= RESOLUTION_THRESHOLDS.LOW_RES then
        return 0.85  -- Scale down for low resolution
    elseif hudState.screenHeight >= RESOLUTION_THRESHOLDS.HIGH_RES then
        return 1.15  -- Scale up for high resolution
    else
        return 1.0   -- Standard scaling
    end
end

-- B102: keys whose calculated values used to carry the HuD size offset twice.
local B102_KEYS = { ActionBarsY = true, CastBarPlayerY = true, CastBarTargetY = true }

-- layout-blueprint group 14 (LB-D19, step 14): the marker beside ActionBarsY in
-- a layout's positions store that says the stored value belongs to the 4.3.0
-- default (-138.0 before scaling), so a Vertical slider move from it is
-- measured against the new default. Without it a stored value is a 4.2.x one
-- (the old default or a value moved from it) and is measured against the old
-- default, as 4.2.8 measured it. Set in exactly two places: the fill below
-- (UpdateRealUIPositions, only where ActionBarsY was missing) and the barGap
-- item (SetActionBarsYDefault). Nothing else writes it, and nothing writes it
-- into a store that holds a 4.2.x value.
--
-- The name cannot meet another key of that table: every position key is a
-- CamelCase name read by its exact spelling (HuDX, HuDY, UFHorizontal,
-- ActionBarsY, ActionBarsBotY, CastBar*, BossX, BossY), positioner frames are
-- named "RealUIPositioners*" and never stored here, and no code walks the
-- stored table doing arithmetic on every value (the walks are over the
-- calculated or default tables, which never hold it). Its value is `true`.
local BAR_Y_MARKER = "barGapDefault"
HuDPositioning.BAR_Y_MARKER = BAR_Y_MARKER

function HuDPositioning:UpdateRealUIPositions()
    debug("Updating RealUI position data with calculated positions")

    if not RealUI.defaultPositions then
        debug("RealUI.defaultPositions not available")
        return false
    end

    -- Keys owned by runtime modules that HuDPositioning MUST NOT clobber:
    --   ActionBarsBotY — Infobar writes Scale.Value(BAR_HEIGHT) here to
    --     keep action bars stacked above the infobar. HuDPositioning only
    --     has the raw default (16), which on HiDPI displays puts bars
    --     underneath the infobar by ~29px.
    --   UFHorizontal — user-owned via the ConfigBar "Anchor Width" slider.
    --     Positioners already adds the hudSizeOffset at apply time, so writing
    --     the scaled value back here causes double-offset and resets saved widths.
    local runtimeOwnedKeys = {
        ["ActionBarsBotY"] = true,
        ["UFHorizontal"] = true,
    }

    -- Update RealUI's position data with calculated values
    for layoutId, positions in pairs(hudState.calculatedPositions) do
        if not RealUI.defaultPositions[layoutId] then
            RealUI.defaultPositions[layoutId] = {}
        end

        for positionKey, value in pairs(positions) do
            if not runtimeOwnedKeys[positionKey] then
                RealUI.defaultPositions[layoutId][positionKey] = value
            end
        end
    end

    -- Update database positions if available — fill in MISSING keys only.
    -- db.profile.positions is user-owned state: the HuD Vertical slider
    -- writes HuDY, per-layout bar heights derive from ActionBarsY, the cast
    -- bar offsets are config-set, etc. Positioners:GetKeyAdjust and
    -- ActionBars:ApplyABSettings add hudSize offsets at READ time, so writing
    -- the calculated (scaled + offset) values here both wiped user-saved
    -- values on every layout switch/login/resolution event (B44: layout
    -- toggle reset the UI vertical position and bar heights to defaults) and
    -- double-applied the hudSize offset. Calculated values still flow into
    -- RealUI.defaultPositions above, which is the shared fallback source.
    -- Same fill-missing rule as LayoutManager:UpdateDatabasePositions.
    local db = RealUI.db
    if db and db.profile and db.profile.positions then
        for layoutId, positions in pairs(hudState.calculatedPositions) do
            if not db.profile.positions[layoutId] then
                db.profile.positions[layoutId] = {}
            end

            local dest = db.profile.positions[layoutId]
            for positionKey, value in pairs(positions) do
                if not runtimeOwnedKeys[positionKey] and dest[positionKey] == nil then
                    dest[positionKey] = value
                    -- B102: filled pre-offset, so this profile never needs the
                    -- abHeightB102 migration in /realui newdefaults.
                    if B102_KEYS[positionKey] then
                        db.profile.settings = db.profile.settings or {}
                        db.profile.settings.b102Migrated = true
                    end
                    -- LB-D19: a filled ActionBarsY is the 4.3.0 default.
                    if positionKey == "ActionBarsY" then
                        dest[BAR_Y_MARKER] = true
                    end
                end
            end
        end
    end

    debug("RealUI positions updated successfully")
    return true
end

--[[ The bar gap (spec layout-blueprint, LB-D19, group 14).

     4.3.0 changed the ActionBarsY default to -138.0 on both layouts (it was
     -161.5 on DPS/Tank and -115.5 on Healing). A profile that has logged in
     holds the value this module filled in at its first login, scaled for that
     screen and HuD size; requirement 19.3 leaves an old stored default alone
     until the player applies the `barGap` new default. "Alone" includes what is
     derived from it: RealUI_ActionBars lets the bottom bars follow the Vertical
     slider by `stored - default`, so against the new default an untouched old
     Healing value would read as a slider move of about +31 and raise the
     bottom bars. This answers, for one layout, which default a stored value is,
     and which baseline a slider move must be measured against.

     One reader, here because this module owns the calculation the stored
     values were filled with (CalculatePositionValue and the low-resolution
     step), and one writer for the barGap item. Callers: RealUI_ActionBars'
     layout pass (the baseline) and the `barGap` item in Core/NewDefaults.lua
     (the state, and the write). The reader reads only the store it is given
     and this module's own state: nothing is written and no table is created.

     Since step 14 (answer b) the baseline does not come from the state: it
     follows the marker (BAR_Y_MARKER above). A 4.2.x store is measured against
     the old default whether its value is the old default or a moved one, and
     a slider move made on 4.3.0 in such a store stays measured the way it was
     made. The state still tells old, new and moved apart, for barGap. ]]
local BAR_Y_OLD_BASE = { [1] = -161.5, [2] = -115.5 } -- 4.2.x, before scaling
local BAR_Y_TOLERANCE = 0.5

--- Which default a layout's stored ActionBarsY is, on this screen and HuD
--- size, and which baseline a Vertical slider move is measured against.
--- @param layoutId 1 (DPS/Tank) or 2 (Healing)
--- @param store    that layout's positions table (positions[layoutId]) of the
---                 profile in question, or nil; only read
--- @return state     "new" (no stored value, or the new calculated default
---                   within 0.5), "old" (the 4.2.x calculated default within
---                   0.5), or "moved" (anything else: moved with the Vertical
---                   slider, or filled on another screen or HuD size); nil
---                   before this module has calculated its positions
--- @return baseline  the new default when the store carries the marker or holds
---                   no value (the value read is then the new code default);
---                   the old default otherwise, a 4.2.x value
--- @return oldDefault, newDefault  the two calculated values
function HuDPositioning:GetActionBarsYState(layoutId, store)
    local oldBase = BAR_Y_OLD_BASE[layoutId]
    local base = hudState.basePositions[layoutId]
    local calculated = hudState.calculatedPositions[layoutId]
    local newBase = base and base.ActionBarsY
    local newDefault = calculated and calculated.ActionBarsY
    if not (oldBase and type(newBase) == "number" and type(newDefault) == "number") then
        return nil
    end
    -- The same path the fill took: CalculatePositionValue (HuD size scale,
    -- aspect, resolution), plus whatever the optimisers added afterwards (the
    -- low-resolution +20), which is the difference between the live value and
    -- a fresh calculation of the new base.
    local extra = newDefault - self:CalculatePositionValue("ActionBarsY", newBase, layoutId)
    local oldDefault = self:CalculatePositionValue("ActionBarsY", oldBase, layoutId) + extra

    local stored = type(store) == "table" and store.ActionBarsY or nil
    local marked = type(store) == "table" and store[BAR_Y_MARKER] == true
    local baseline = (type(stored) ~= "number" or marked) and newDefault or oldDefault

    local state
    if type(stored) ~= "number" or _G.math.abs(stored - newDefault) <= BAR_Y_TOLERANCE then
        state = "new"
    elseif _G.math.abs(stored - oldDefault) <= BAR_Y_TOLERANCE then
        state = "old"
    else
        state = "moved"
    end
    return state, baseline, oldDefault, newDefault
end

--- Write the new default into a layout's positions store, with its marker:
--- the barGap item's write (layout-blueprint 14.2). The other places that
--- set the marker are the fill in UpdateRealUIPositions and WriteActionBarsY
--- below (a slider value written into an empty store).
--- @param store  the layout's positions table, from
---               LayoutManager:GetLayoutPositionsStore(layoutId)
--- @param value  the new calculated default (GetActionBarsYState's fourth return)
function HuDPositioning:SetActionBarsYDefault(store, value)
    if type(store) ~= "table" or type(value) ~= "number" then return end
    store.ActionBarsY = value
    store[BAR_Y_MARKER] = true
end

--- Write a Vertical slider value into a layout's positions store: the one
--- writer for the slider and its Link Layouts copy (RealUI_Config/ConfigBar.lua,
--- writePosition; layout-blueprint 14, step 18, review finding 1).
---
--- The rule. A store with no ActionBarsY is measured against the new default
--- (GetActionBarsYState), so a value written into it was moved from the new
--- default: it is a 4.3.0 value and gets the marker. A value written over an
--- existing one keeps that store's marker state, set or not: a 4.2.x store's
--- moves stay measured against the old default, as on 4.2.8.
---
--- `marked` is for the Link Layouts copy only: the copy takes the marker state
--- of the store it was copied from, which this same rule has already settled
--- for the source write (true sets, false clears). The slider passes nil.
--- @param store   the layout's positions table
--- @param value   the stored ActionBarsY to write
--- @param marked  nil (apply the rule), or the source store's marker state
function HuDPositioning:WriteActionBarsY(store, value, marked)
    if type(store) ~= "table" or type(value) ~= "number" then return end
    if marked == nil then
        if type(store.ActionBarsY) ~= "number" then
            store[BAR_Y_MARKER] = true
        end
    else
        store[BAR_Y_MARKER] = marked and true or nil
    end
    store.ActionBarsY = value
end

-- Resolution-Specific Optimization

function HuDPositioning:ApplyResolutionOptimizations()
    debug("Applying resolution-specific optimizations")

    local optimizationsApplied = false

    -- Low resolution optimizations
    if self:IsLowResolution() and not hudState.resolutionOptimized then
        optimizationsApplied = self:ApplyLowResolutionOptimizations()
    end

    -- High resolution optimizations
    if self:IsHighResolution() then
        optimizationsApplied = self:ApplyHighResolutionOptimizations() or optimizationsApplied
    end

    -- Ultra-wide screen optimizations
    if self:IsUltraWideScreen() then
        optimizationsApplied = self:ApplyUltraWideOptimizations() or optimizationsApplied
    end

    if optimizationsApplied then
        hudState.resolutionOptimized = true
        self:UpdateRealUIPositions()
        debug("Resolution optimizations applied")
    else
        debug("No resolution optimizations needed")
    end

    return optimizationsApplied
end

function HuDPositioning:ApplyLowResolutionOptimizations()
    debug("Applying low resolution optimizations")

    local optimized = false

    -- Move HuD up to provide more space
    for layoutId, positions in pairs(hudState.calculatedPositions) do
        if positions["HuDY"] and positions["HuDY"] <= -30 then
            positions["HuDY"] = -5
            optimized = true
            debug("Adjusted HuDY for low resolution in layout", layoutId)
        end
    end

    -- Reduce HuD size if not already small
    if hudState.currentSize > 1 then
        self:SetHuDSize(1)
        optimized = true
        debug("Reduced HuD size for low resolution")
    end
    -- B130: SetHuDSize writes the current profile only. Reach the other
    -- layout too, as the HuDY adjustment above already does; this runs once
    -- (resolutionOptimized), so a missed profile kept Large for good.
    if RealUI.LayoutManager and RealUI.LayoutManager:SetSettingForAllLayouts("hudSize", 1) then
        optimized = true
    end

    -- Adjust action bar positioning
    for layoutId, positions in pairs(hudState.calculatedPositions) do
        if positions["ActionBarsY"] then
            positions["ActionBarsY"] = positions["ActionBarsY"] + 20
            optimized = true
            debug("Adjusted ActionBarsY for low resolution in layout", layoutId)
        end
    end

    return optimized
end

function HuDPositioning:ApplyHighResolutionOptimizations()
    debug("Applying high resolution optimizations")

    local optimized = false

    -- Increase HuD size for better visibility on high resolution displays
    if hudState.currentSize < 3 and hudState.screenHeight >= RESOLUTION_THRESHOLDS.ULTRA_HIGH_RES then
        self:SetHuDSize(3)
        optimized = true
        debug("Increased HuD size for ultra-high resolution")
    elseif hudState.currentSize < 2 and hudState.screenHeight >= RESOLUTION_THRESHOLDS.HIGH_RES then
        self:SetHuDSize(2)
        optimized = true
        debug("Increased HuD size for high resolution")
    end

    -- Adjust spacing for better proportions
    -- (B13: SpellAlertWidth no longer adjusted here — key retired, see
    -- IsScalablePosition.)
    for layoutId, positions in pairs(hudState.calculatedPositions) do
        if positions["UFHorizontal"] then
            positions["UFHorizontal"] = positions["UFHorizontal"] * 1.1
            optimized = true
        end
    end

    return optimized
end

function HuDPositioning:ApplyUltraWideOptimizations()
    debug("Applying ultra-wide screen optimizations")

    local optimized = false

    -- Adjust horizontal positioning for ultra-wide screens
    if hudState.aspectRatio > 2.0 then
        for layoutId, positions in pairs(hudState.calculatedPositions) do
            if positions["BossX"] then
                positions["BossX"] = positions["BossX"] * 1.2
                optimized = true
            end
        end
        debug("Applied ultra-wide optimizations")
    end

    return optimized
end

-- Resolution Detection Functions

function HuDPositioning:IsLowResolution()
    return hudState.screenHeight > 0 and hudState.screenHeight < RESOLUTION_THRESHOLDS.LOW_RES
end

function HuDPositioning:IsHighResolution()
    return hudState.screenHeight >= RESOLUTION_THRESHOLDS.HIGH_RES
end

function HuDPositioning:IsUltraHighResolution()
    return hudState.screenHeight >= RESOLUTION_THRESHOLDS.ULTRA_HIGH_RES
end

function HuDPositioning:IsUltraWideScreen()
    return hudState.aspectRatio > 2.0
end

function HuDPositioning:GetResolutionCategory()
    if self:IsUltraHighResolution() then
        return "ultra_high"
    elseif self:IsHighResolution() then
        return "high"
    elseif self:IsLowResolution() then
        return "low"
    else
        return "standard"
    end
end

-- Position Access Functions

function HuDPositioning:GetPosition(layoutId, positionKey)
    if not hudState.calculatedPositions[layoutId] then
        debug("Layout not found:", layoutId)
        return nil
    end

    return hudState.calculatedPositions[layoutId][positionKey]
end

function HuDPositioning:GetAllPositions(layoutId)
    return hudState.calculatedPositions[layoutId]
end

function HuDPositioning:SetPosition(layoutId, positionKey, value)
    if not hudState.calculatedPositions[layoutId] then
        debug("Layout not found:", layoutId)
        return false
    end

    debug("Setting position", positionKey, "to", value, "for layout", layoutId)

    hudState.calculatedPositions[layoutId][positionKey] = value
    self:UpdateRealUIPositions()

    -- Notify position change
    self:NotifyPositionChange(layoutId, positionKey, value)

    return true
end

function HuDPositioning:ResetPositions(layoutId)
    debug("Resetting positions for layout:", layoutId)

    if not hudState.basePositions[layoutId] then
        debug("Base positions not found for layout:", layoutId)
        return false
    end

    -- Reset to base positions and recalculate
    hudState.calculatedPositions[layoutId] = {}
    for positionKey, baseValue in pairs(hudState.basePositions[layoutId]) do
        local calculatedValue = self:CalculatePositionValue(positionKey, baseValue, layoutId)
        hudState.calculatedPositions[layoutId][positionKey] = calculatedValue
    end

    self:UpdateRealUIPositions()
    debug("Positions reset for layout", layoutId)
    return true
end

-- Event System

function HuDPositioning:RegisterEvents()
    debug("Registering HuDPositioning events")

    -- Register for UI scale changes
    if RealUI.RegisterEvent then
        RealUI:RegisterEvent("UI_SCALE_CHANGED", function()
            debug("UI scale changed, updating positions")
            self:UpdateScreenResolution()
        end)

        -- Register for display size changes
        RealUI:RegisterEvent("DISPLAY_SIZE_CHANGED", function()
            debug("Display size changed, updating positions")
            self:UpdateScreenResolution()
        end)
    end
end

function HuDPositioning:NotifyHuDSizeChange(newSize)
    debug("Notifying HuD size change:", newSize)

    -- Fire custom event for other modules
    if RealUI.FireEvent then
        RealUI:FireEvent("REALUI_HUD_SIZE_CHANGED", newSize, hudState.currentScale)
    end

    -- Update any registered callbacks
    if self.hudSizeChangeCallbacks then
        for _, callback in ipairs(self.hudSizeChangeCallbacks) do
            if type(callback) == "function" then
                local success, err = pcall(callback, newSize, hudState.currentScale)
                if not success then
                    debug("HuD size change callback failed:", err)
                end
            end
        end
    end
end

function HuDPositioning:NotifyPositionChange(layoutId, positionKey, value)
    debug("Notifying position change:", layoutId, positionKey, value)

    -- Fire custom event for other modules
    if RealUI.FireEvent then
        RealUI:FireEvent("REALUI_POSITION_CHANGED", layoutId, positionKey, value)
    end
end

function HuDPositioning:RegisterHuDSizeChangeCallback(callback)
    if type(callback) ~= "function" then
        debug("Invalid callback type")
        return false
    end

    if not self.hudSizeChangeCallbacks then
        self.hudSizeChangeCallbacks = {}
    end

    table.insert(self.hudSizeChangeCallbacks, callback)
    debug("HuD size change callback registered")
    return true
end

-- Utility and Debug Functions

function HuDPositioning:GetHuDState()
    return {
        currentSize = hudState.currentSize,
        currentScale = hudState.currentScale,
        screenWidth = hudState.screenWidth,
        screenHeight = hudState.screenHeight,
        aspectRatio = hudState.aspectRatio,
        resolutionOptimized = hudState.resolutionOptimized,
        resolutionCategory = self:GetResolutionCategory(),
        initialized = hudState.initialized
    }
end

function HuDPositioning:GetDebugInfo()
    return {
        hudState = hudState,
        hudSizes = HUD_SIZES,
        resolutionThresholds = RESOLUTION_THRESHOLDS,
        basePositions = hudState.basePositions,
        calculatedPositions = hudState.calculatedPositions
    }
end

function HuDPositioning:PrintStatus()
    local state = self:GetHuDState()

    print("=== RealUI HuD Positioning Status ===")
    print("Current Size:", state.currentSize, "-", HUD_SIZES[state.currentSize].name)
    print("Current Scale:", state.currentScale)
    print("Screen Resolution:", state.screenWidth, "x", state.screenHeight)
    print("Aspect Ratio:", string.format("%.2f", state.aspectRatio))
    print("Resolution Category:", state.resolutionCategory)
    print("Resolution Optimized:", state.resolutionOptimized)
    print("Initialized:", state.initialized)

    -- Print current positions for active layout
    if RealUI.cLayout and hudState.calculatedPositions[RealUI.cLayout] then
        print("Current Layout Positions:")
        for key, value in pairs(hudState.calculatedPositions[RealUI.cLayout]) do
            print("  " .. key .. ":", value)
        end
    end
end

-- Register with RealUI namespace
RealUI:RegisterNamespace("HuDPositioning", HuDPositioning)
