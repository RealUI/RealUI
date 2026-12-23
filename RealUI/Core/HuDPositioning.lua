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

--- The size the calculated defaults use on a screen of this height. Not the
-- "Use Large HuD" setting (db.profile.settings.hudSize, 1 or 2), which only
-- LayoutManager:SetHuDSize writes (B334): that one is added at read time.
local function ScreenHuDSize(height)
    if height >= RESOLUTION_THRESHOLDS.ULTRA_HIGH_RES then
        return 3
    elseif height < RESOLUTION_THRESHOLDS.LOW_RES then
        return 1
    end
    return 2
end

function HuDPositioning:UpdateScreenResolution()
    local width, height = _G.GetPhysicalScreenSize()

    hudState.screenWidth = width
    hudState.screenHeight = height
    hudState.aspectRatio = width / height
    hudState.currentSize = ScreenHuDSize(height)
    hudState.currentScale = HUD_SIZES[hudState.currentSize].scale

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

-- HuD Size Management

--- The size the defaults are calculated with, for this session (/realdev's
-- test); the next screen change or login takes the screen's own again.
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
            local calculatedValue = self:CalculatePositionValue(positionKey, baseValue)
            hudState.calculatedPositions[layoutId][positionKey] = calculatedValue
        end

        debug("Calculated positions for layout", layoutId, "with", #hudState.calculatedPositions[layoutId], "elements")
    end

    -- Update RealUI position data
    self:UpdateRealUIPositions()

    return true
end

local SIZE_KEYS = { -- scaled with the calculated size
    UFHorizontal = true,
    ActionBarsY = true,
    ActionBarsBotY = true,
    CastBarPlayerY = true,
    CastBarTargetY = true,
}
local RESOLUTION_KEYS = { -- scaled with the screen's height
    HuDY = true,
    ActionBarsY = true,
    ActionBarsBotY = true,
    BossY = true,
}

--- A shipped position as a screen of this size gets it.
-- B102: no RealUI.hudSizeOffsets here. Every reader adds the size offset at
-- READ time (Positioners.GetKeyAdjust, RealUI_ActionBars Integration's
-- topYOfs), so baking it in counted it twice.
local function ScreenValue(positionKey, baseValue, width, height, sizeScale)
    local value = baseValue
    if SIZE_KEYS[positionKey] then
        value = value * sizeScale
    end

    local aspectRatio = width / height
    if positionKey:find("X") and aspectRatio > 1.8 then
        value = value * 1.1 -- ultra-wide
    elseif positionKey:find("Y") and aspectRatio < 1.5 then
        value = value * 0.9 -- tall
    end

    if RESOLUTION_KEYS[positionKey] then
        if height <= RESOLUTION_THRESHOLDS.LOW_RES then
            value = value * 0.85
        elseif height >= RESOLUTION_THRESHOLDS.HIGH_RES then
            value = value * 1.15
        end
    end
    return value
end

function HuDPositioning:CalculatePositionValue(positionKey, baseValue)
    return ScreenValue(positionKey, baseValue, hudState.screenWidth, hudState.screenHeight, hudState.currentScale)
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

function HuDPositioning:UpdateRealUIPositions()
    debug("Updating RealUI position data with calculated positions")

    if not RealUI.defaultPositions then
        debug("RealUI.defaultPositions not available")
        return false
    end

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
    -- The same path the fill took (HuD size scale, aspect, resolution).
    local oldDefault = self:CalculatePositionValue("ActionBarsY", oldBase)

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

--[[ LB-D24 (owner, 2026-11-24, answer b: "Keep the old position"; review
     finding 2). A layout store with no ActionBarsY reads the code default,
     and 4.3.0 changed it: on 4.2.8 such a store read the old default, so its
     bars would move at the update without the player applying barGap. Once
     per account, at the first login with this code, every such store of an
     EXISTING account gets the old calculated default written in, without the
     marker: the bars stay where 4.2.8 had them, the store reads as a 4.2.x
     one ("old"), and barGap offers the change.

     When. Core.lua calls this right after the core database is created
     (OnInitialize), before anything can fill a store or read a bar height:
     this module's fill needs the database and runs only on a later
     recalculation; the bars' first layout pass is at PLAYER_LOGIN. The flag
     below makes it run once per account. It does not hang on the version
     stamp: Core.lua rewrites db.global.verinfo later in OnInitialize, and the
     version string of a development build is whatever its TOC says.

     Existing or not. db.global.verinfo is an AceDB default `{}`; Core.lua
     writes `verinfo.string` at the end of every OnInitialize. So a saved
     `verinfo.string`, read here before that write, means the account has
     logged in before. A first-time account has none, and neither has an
     account after `/realui resetall` (RealUIDB is wiped, ResetEverything):
     both get the flag and no write, so they keep the new gap.
     `tags.firsttime` is not used: it stays true on an existing account whose
     install wizard never finished, and those accounts had 4.2.x bars too.

     What. For every profile in the core database's raw store
     (db.sv.profiles; other profiles are not loaded):
       - a layout store that exists and holds no ActionBarsY gets the old
         default for that layout;
       - a layout store that does not exist is created with it where that
         layout reads it: the layout's own built-in profile ("RealUI" for
         layout 1, "RealUI-Healing" for 2), and both layouts of a custom
         profile (LB-D25). A missing store read the old default on 4.2.8
         through RealUI.defaultPositions, the same as an empty one, so its
         bars stay too. The other-layout copy inside a built-in profile is
         not created: no layout reads it.
     No other ActionBarsY key is written, no marker, and nothing in a store
     that holds a value. The value is what a 4.2.8 fill stored on this screen:
     CalculatePositionValue of the 4.2.x base.

     The B102 flag (review step 22, finding 1). The older "Action bar height
     at Large HuD" item (NewDefaults.lua, abHeightB102) subtracts the HuD size
     offset from a built-in layout profile's stored B102 keys while that
     profile's `settings.b102Migrated` is unset. A height written here is
     pre-offset, as every fill's is, and the fills set the flag; so does this,
     on a built-in layout profile whose own layout store gets the write, when
     that store holds no other B102 key (CastBarPlayerY, CastBarTargetY). A
     store that does hold one, with the flag unset, may carry the doubled
     offset from before B102: the older item is legitimately pending there and
     the flag is left alone. A custom profile's flag is not touched: the older
     item reaches only the two built-in layout profiles.

     AceDB keeps the write: the profile defaults' `positions` is an empty
     table with no keys under it (Core.lua, ProfileSystem.lua), so
     removeDefaults never strips an ActionBarsY, and the old default is not
     the new code default anyway.
     @param db  the core AceDB database (RealUI.db)
     @return the number of stores written, or nil when it did not run (the
             flag is set, or the defaults are not calculated yet: tried again
             at the next login) ]]
local OLD_HEIGHTS_FLAG = "barGapOldHeightsKept"
HuDPositioning.OLD_HEIGHTS_FLAG = OLD_HEIGHTS_FLAG

function HuDPositioning:KeepOldBarHeights(db)
    local global = db and db.global
    if type(global) ~= "table" or global[OLD_HEIGHTS_FLAG] then return nil end

    local saved = global.verinfo
    if not (type(saved) == "table" and type(saved.string) == "string") then
        -- A first-time account, or one after /realui resetall: the new gap.
        global[OLD_HEIGHTS_FLAG] = true
        return 0
    end

    local olds = {}
    for layoutId = 1, 2 do
        -- Calculated yet? (GetActionBarsYState is nil before.)
        if self:GetActionBarsYState(layoutId, nil) == nil then return nil end
        olds[layoutId] = self:CalculatePositionValue("ActionBarsY", BAR_Y_OLD_BASE[layoutId])
    end

    -- The built-in profile of each layout; any other profile is custom and
    -- may run either layout.
    local ownLayout = {}
    local LM = RealUI.LayoutManager
    for layoutId = 1, 2 do
        local config = LM and LM.GetLayoutConfiguration and LM:GetLayoutConfiguration(layoutId)
        if config and config.profile then
            ownLayout[config.profile] = layoutId
        end
    end

    local profiles = (db.sv and db.sv.profiles) or db.profiles
    local written = 0
    for name, profile in next, (type(profiles) == "table" and profiles or {}) do
        if type(profile) == "table" then
            local own = ownLayout[name]
            for layoutId = 1, 2 do
                local positions = profile.positions
                local store = type(positions) == "table" and positions[layoutId] or nil
                if store == nil and (own == nil or own == layoutId) then
                    if type(positions) ~= "table" then
                        positions = {}
                        profile.positions = positions
                    end
                    store = {}
                    positions[layoutId] = store
                end
                if type(store) == "table" and store.ActionBarsY == nil then
                    store.ActionBarsY = olds[layoutId]
                    written = written + 1
                    -- Finding 1: the built-in profile's own store, with no
                    -- other B102 key that could still carry the doubled
                    -- offset: nothing is left for the older item to fix.
                    if own == layoutId and store.CastBarPlayerY == nil and store.CastBarTargetY == nil then
                        if type(profile.settings) ~= "table" then
                            profile.settings = {}
                        end
                        profile.settings.b102Migrated = true
                    end
                end
            end
        end
    end

    global[OLD_HEIGHTS_FLAG] = true
    debug("LB-D24: old bar height kept in", written, "store(s)")
    return written
end

--[[ B296 (owner, 2026-12-23: "Move to defaults"). The fill above writes the
     defaults of the screen in use, and only where a key is missing, so a
     profile kept the heights of the first screen it was filled on. Now every
     stored value that is still a default moves to the defaults of the screen
     in use; a value the player set stays.

     Still a default: equal to what RealUI calculates for the screen the
     stores were last on, `db.global.positionsScreen`. An account from before
     that record has none, so there the value is looked for on every kind of
     screen, and only fractions count: the sliders write whole numbers, a
     whole number may be the player's own.

     Every profile's both layouts, raw, as KeepOldBarHeights does. A 4.2.x bar
     height (no marker) goes to the 4.2.x default, so barGap still offers the
     change. A linked layout may hold the other layout's value: its base is
     tried too, and kept. ]]
local SCREEN_TOLERANCE = 0.01
local SCREEN_KINDS = {} -- one of each height and shape the calculation tells apart
for _, height in ipairs({ 1000, 1080, 1200, 1440 }) do
    for _, aspectRatio in ipairs({ 4 / 3, 16 / 9, 21 / 9 }) do
        SCREEN_KINDS[#SCREEN_KINDS + 1] = { w = height * aspectRatio, h = height }
    end
end

--- Whether `value` is a default RealUI gave `positionKey` on this screen, now
--- or in an earlier version (each size, and the steps added on top of it).
local function IsScreenDefault(positionKey, value, base, screen)
    for _, size in ipairs(HUD_SIZES) do
        local default = ScreenValue(positionKey, base, screen.w, screen.h, size.scale)
        if _G.math.abs(value - default) <= SCREEN_TOLERANCE then return true end
        if positionKey == "ActionBarsY" and screen.h < RESOLUTION_THRESHOLDS.LOW_RES
            and _G.math.abs(value - default - 20) <= SCREEN_TOLERANCE then
            return true
        end
        if positionKey == "BossX" and screen.w / screen.h > 2
            and _G.math.abs(value - default * 1.2) <= SCREEN_TOLERANCE then
            return true
        end
    end
    return false
end

--- The value a store's key moves to on screen `to`, or nil to leave it.
--- @param from  the screen the stores were last on, or nil when not known
local function MovedValue(positionKey, value, bases, from, to)
    local toScale = HUD_SIZES[ScreenHuDSize(to.h)].scale
    for _, base in ipairs(bases) do
        local target = ScreenValue(positionKey, base, to.w, to.h, toScale)
        if from then
            local fromScale = HUD_SIZES[ScreenHuDSize(from.h)].scale
            if value == base or IsScreenDefault(positionKey, value, base, from) then
                -- The same default on both screens: nothing changed for it.
                if ScreenValue(positionKey, base, from.w, from.h, fromScale) == target then return end
                return target
            end
        elseif value % 1 ~= 0 then
            if IsScreenDefault(positionKey, value, base, to) then return end
            for _, screen in ipairs(SCREEN_KINDS) do
                if IsScreenDefault(positionKey, value, base, screen) then return target end
            end
        end
    end
end

--- Move every stored default to the screen in use, and record that screen.
--- Data only; the caller places the frames.
--- @param db  the core AceDB database (RealUI.db)
--- @return the number of values moved
function HuDPositioning:MoveToScreen(db)
    -- B334: a "Use Large HuD" of 3, written at 2160 high before 2026-12-22,
    -- drew as 2 but kept items that ask for 2 from being offered.
    for _, profile in next, (db and db.sv and db.sv.profiles) or {} do
        local settings = type(profile) == "table" and profile.settings
        if type(settings) == "table" and settings.hudSize and not RealUI.hudSizeOffsets[settings.hudSize] then
            settings.hudSize = 2
        end
    end

    local global = db and db.global
    local to = { w = hudState.screenWidth, h = hudState.screenHeight }
    if type(global) ~= "table" or not hudState.initialized or to.w <= 0 or to.h <= 0 then return 0 end
    local from = global.positionsScreen
    if from and from.w == to.w and from.h == to.h then return 0 end

    local moved = 0
    for _, profile in next, (db.sv and db.sv.profiles) or {} do
        local positions = type(profile) == "table" and profile.positions
        for layoutId, own in next, hudState.basePositions do
            local store = type(positions) == "table" and positions[layoutId]
            local otherId = layoutId == 1 and 2 or 1
            for positionKey, base in next, own do
                local value = type(store) == "table" and store[positionKey]
                if type(value) == "number" and not runtimeOwnedKeys[positionKey] then
                    local bases = { base, hudState.basePositions[otherId][positionKey] }
                    if positionKey == "ActionBarsY" and not store[BAR_Y_MARKER] then
                        bases[#bases + 1] = BAR_Y_OLD_BASE[layoutId]
                        bases[#bases + 1] = BAR_Y_OLD_BASE[otherId]
                    end
                    local target = MovedValue(positionKey, value, bases, from, to)
                    if target and target ~= value then
                        store[positionKey] = target
                        moved = moved + 1
                    end
                end
            end
        end
    end

    global.positionsScreen = to
    debug("B296: moved", moved, "position(s) to the defaults of", to.w, "x", to.h)
    return moved
end

--- The screen changed during the session: calculate, move, place. Out of
--- combat, since it places the action bars.
function HuDPositioning:SettleScreen()
    local width, height = _G.GetPhysicalScreenSize()
    if width <= 0 or height <= 0 then return end
    if width == hudState.screenWidth and height == hudState.screenHeight then return end
    self:UpdateScreenResolution()
    local moved = self:MoveToScreen(RealUI.db)

    -- Also when nothing moved: the bottom bars are measured against the
    -- calculated default, which is another one now.
    RealUI:UpdatePositioners()
    local ActionBars = RealUI:GetModule("ActionBars", true)
    if ActionBars and ActionBars:IsEnabled() then
        ActionBars:ApplyABSettings("ScreenSize")
    end
    if moved > 0 then
        print(RealUI.L["HuD_MovedToScreen"])
    end
end

-- Resolution-Specific Optimization

function HuDPositioning:ApplyResolutionOptimizations()
    debug("Applying resolution-specific optimizations")

    local optimizationsApplied = false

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
        local calculatedValue = self:CalculatePositionValue(positionKey, baseValue)
        hudState.calculatedPositions[layoutId][positionKey] = calculatedValue
    end

    self:UpdateRealUIPositions()
    debug("Positions reset for layout", layoutId)
    return true
end

-- Event System

function HuDPositioning:RegisterEvents()
    debug("Registering HuDPositioning events")

    -- No handler for the UI scale here: SystemIntegration recalculates.
    if RealUI.RegisterEvent then
        -- Register for display size changes. The event can come in a row
        -- (dragging a window's edge), so wait for the last one.
        local timer
        local function Settle()
            self:SettleScreen()
        end
        RealUI:RegisterEvent("DISPLAY_SIZE_CHANGED", function()
            debug("Display size changed, updating positions")
            if timer then timer:Cancel() end
            timer = _G.C_Timer.NewTimer(1, function()
                timer = nil
                RealUI.TryInCombat(Settle, false)
            end)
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
