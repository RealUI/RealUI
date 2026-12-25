-- Rows.lua: the aura rows (spec aura-setup-review, task 3.2).
--
-- A row is one aura display for one unit and one kind (Defaults.lua). Each
-- row is drawn by Blizzard's AuraContainer intrinsic: this file declares
-- filters and hands the engine plain widgets, and the engine drives them, so
-- no aura data is read in Lua here (Requirement 14.1).
--
-- What the HuD's oUF aura element did, and nothing more
-- (addon-references/oUF/elements/auras.lua:359-456):
--   * a container per host frame, created as a CHILD of the host. The host's
--     secure state driver hides the row with the frame, and a hidden
--     container does no work.
--   * the button widgets, in the container's initializeFrame, with the core
--     look (RealUI.StyleAuraButton). Buttons are never touched afterwards.
--   * SetUnit when the host's live unit changed, else UpdateAllAuras.
--
-- Rules this file keeps:
--   * Hosts come from the HuD's host interface only (AuraHost.lua). No frame
--     is looked up by name and no oUF field is read.
--   * Nothing is written onto a host, a container or a button. All state is
--     in the tables below.
--   * The engine cannot remove an aura group or destroy a container. A row
--     has two aura groups, built once: its filter, and the "not cast by me"
--     half, off until the row splits (B194): for "Grey out auras not cast by
--     me", greyed; or, on the player buff row only, for the Cooldown
--     Manager's tracked buffs (AS-D24 a), plain. A container that
--     is no longer wanted is parked: SetEnabled(false), Hide(). It is taken
--     back into use when the same row asks for the same build again.
--   * Build, park, anchor and configure run out of combat only. Refresh,
--     RefreshAll and RetireAll return false in combat without touching
--     anything; Core.lua queues the request. Only OnHostUpdated runs in
--     combat, as oUF's element does.
--   * A row's size is never read from its container (the engine sizes it
--     with secret values). GetExtent computes it from the settings.
--   * Nothing but another aura container is anchored to a container. The
--     preview boxes of HuD test mode (task 8.1, at the end of this file)
--     hang on the hosts and on each other, never on a container.

local AurasAddon = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Auras")
local L = _G.RealUI.L
local Filters = AurasAddon.Filters
local Rows = {}
AurasAddon.Rows = Rows

-- The two aura groups of every container, in layout order.
local GROUP_MAIN = "main"
local GROUP_OTHERS = "others"

-- Width of the two 1px icon borders between two neighbouring buttons. Every
-- button carries a black border 1px OUTSIDE its own rect (Aurora's CropIcon,
-- in the core look), but the flow layout spaces the button rects. The row's
-- `spacing` is the gap the player sees, so the engine gets it plus this
-- (B108).
local BORDER_PAD = 2

-- Bumped when the widgets built in initializeFrame change, so a container
-- from an older build is not taken back into use.
local LOOK_VERSION = 1

-- The temporary weapon enchants a row with `enchants` shows (task 5.3; spike
-- 1.3 passed on retail and Forever). The engine draws them apart from the aura
-- groups, so they come on top of the row's `count`. They are placed after the
-- auras (AfterAuraGroups, set in Configure): the engine's default is before
-- them; the HuD's 4.2.8 player row showed no enchants at all, so there was no
-- place to keep, and after the buffs is the place the review asked for when
-- none could be told (step 11, review finding 5).
local ENCHANT_SLOTS = { "MainHand", "OffHand" }

-- Slack on a wrap width taken from the host (review finding 3). Seven 28px
-- icons at a step of 32 are exactly 220 wide, the DPS/Tank player frame's
-- width, and the engine wraps when a line would be WIDER than the limit
-- (AnchorUtil.lua:713-718); a GetWidth() a hair under 220 would wrap the
-- seventh. With 0.5 more, a line of n icons fits whenever the host is less
-- than half a unit short of it, which is the rounding case and nothing else:
-- the next icon needs a whole step more (12 at the smallest size and
-- spacing the options allow, 10 + 0 + the 2 border units), so it never fits
-- because of the slack.
local WRAP_SLACK = 0.5

-- Task 5.3 and AS-D10 a: the player's rows stay fully visible while the HuD
-- is faded out of combat. Today's HuD rows did not fade with the frame (task
-- 1.4); whether the new rows do is seen at CHECKPOINT P. If they do, this is
-- the one switch: true makes every player row container ignore its parent's
-- alpha.
local PLAYER_ROWS_IGNORE_PARENT_ALPHA = false

-- The ten anchor names of the HuD rows: the point on the host, and the
-- direction away from the host that `gap` moves the row in.
local ANCHORS = {
    TOPLEFT     = { point = "TOPLEFT",     outX = 0,  outY = 1 },
    TOPRIGHT    = { point = "TOPRIGHT",    outX = 0,  outY = 1 },
    BOTTOMLEFT  = { point = "BOTTOMLEFT",  outX = 0,  outY = -1 },
    BOTTOMRIGHT = { point = "BOTTOMRIGHT", outX = 0,  outY = -1 },
    LEFT        = { point = "LEFT",        outX = -1, outY = 0 },
    RIGHT       = { point = "RIGHT",       outX = 1,  outY = 0 },
    LEFTTOP     = { point = "TOPLEFT",     outX = -1, outY = 0 },
    LEFTBOTTOM  = { point = "BOTTOMLEFT",  outX = -1, outY = 0 },
    RIGHTTOP    = { point = "TOPRIGHT",    outX = 1,  outY = 0 },
    RIGHTBOTTOM = { point = "BOTTOMRIGHT", outX = 1,  outY = 0 },
}
-- And two for boss and arena frames, whose side the host interface reports
-- (Requirement 15.1), never stored: SIDE, the inner side (towards the target
-- next to it, towards the screen's middle at the screen edge), and SIDEFAR,
-- the outer side (AS-D30 a, 2026-12-03: one row each side). SIDEFAR is the
-- outer side only while the host reports a room, that is next to the target;
-- at the screen edge the outer side is the screen's edge, and it falls back
-- to the inner side, where a row hanging `after` another one goes beside it.
Rows.anchorNames = {
    "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT", "LEFT", "RIGHT",
    "LEFTTOP", "LEFTBOTTOM", "RIGHTTOP", "RIGHTBOTTOM", "SIDE", "SIDEFAR",
}
local SIDE_ANCHORS = { SIDE = true, SIDEFAR = true }

-- entries[rowKey][host] = {
--     container   the container in use, or nil while the row is parked
--     signature   what `container` was built for
--     unit        the unit token `container` is bound to
--     pool        signature -> container, every container built for this
--                 row on this host, the one in use included
--     anchor      the resolved anchor the container hangs by, for `after`
--     hostWidth   the host width the wrap width was taken from, or nil
-- }
local entries = {}
-- hostEntries[host] = array of the entries on that host frame
local hostEntries = {}

-- What the last refresh was made for; NeedsRefresh compares against it.
local applied = {
    layout = nil,
    sides = {}, -- host unit key -> the inner side SIDE and SIDEFAR rows were resolved from
    rooms = {}, -- host unit key -> the room the host reported for them, or false
}

local stats = {
    built = 0,   -- containers created since load
    retired = 0, -- of those, parked right now
    failed = 0,  -- engine calls that raised an error
    lastError = nil,
}

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

-- The HuD's host interface, or nil when RealUI's UnitFrames module is gone.
local function HostInterface()
    local RealUI = _G.RealUI
    return RealUI and RealUI.GetModule and RealUI:GetModule("UnitFrames", true)
end

-- Engine setters are wrapped: a refused call must not take the row down, and
-- it must not go unseen either (GetStats).
local function Call(what, method, ...)
    local ok, err = _G.pcall(method, ...)
    if not ok then
        stats.failed = stats.failed + 1
        stats.lastError = what .. ": " .. _G.tostring(err)
    end
    return ok
end

local function Whole(value, fallback)
    if _G.type(value) ~= "number" then return fallback end
    return _G.math.max(0, _G.math.floor(value + 0.5))
end

local function Number(value, fallback)
    if _G.type(value) ~= "number" then return fallback end
    return value
end

--- The room a SIDE row has beside its host frame, from the host interface
--- (UnitFrames:GetAuraRoom; layout-blueprint 6.3), or nil for no limit. Only
--- boss and arena frames next to the target report one: 106 on DPS/Tank, 52
--- on Healing, the gap to the target frame less the row's stand-off. With a
--- room, a SIDE row wraps inside it, and a SIDE row hanging `after` another
--- one goes under it instead of beside it, so each row has the whole room
--- (answer b, 2026-11-24). Never stored; asked at every refresh.
--- The room is the gap's, so only the inner side (SIDE) has it: a SIDEFAR
--- row wraps at its host's width on the outer side (AS-D30 a).
local function HostRoom(def)
    local UnitFrames = HostInterface()
    local room = UnitFrames and UnitFrames.GetAuraRoom and UnitFrames:GetAuraRoom(def.host)
    if _G.type(room) == "number" and room > 0 then return room end
    return nil
end

local function SideRoom(def, settings)
    if settings.anchor ~= "SIDE" then return nil end
    return HostRoom(def)
end

--- The inner side of a boss or arena host: the host interface's answer.
local function InnerSide(def)
    local UnitFrames = HostInterface()
    return UnitFrames and UnitFrames:GetAuraSide(def.host) == "RIGHT" and "RIGHT" or "LEFT"
end

--- The layout the rows are read for: 1 DPS/Tank, 2 Healing.
-- RealUI core sets RealUI.cLayout before it runs the profile cascade
-- (realui-spec-swap-gotchas.md).
function Rows.GetLayout()
    local RealUI = _G.RealUI
    return (RealUI and RealUI.cLayout == 2) and 2 or 1
end

--- A row's settings table for a layout (the current one by default).
-- It is the live AceDB table: a writer changes it and then asks for a
-- refresh (AurasAddon:RequestRefresh).
function Rows.GetSettings(rowKey, layoutId)
    local db = AurasAddon.db
    if not (db and AurasAddon.rowDefs[rowKey]) then return nil end
    local layout = db.profile.layouts[layoutId == 2 and 2 or (layoutId == 1 and 1 or Rows.GetLayout())]
    return layout and layout.rows and layout.rows[rowKey]
end

-- A row's defaults for a layout: Defaults.lua's own table
-- (AurasAddon.defaults.profile.layouts[n].rows[rowKey]), never a copy.
local function RowDefaultsFor(rowKey, layoutId)
    local defaults = AurasAddon.defaults
    local layouts = defaults and defaults.profile and defaults.profile.layouts
    local layout = layouts and layouts[layoutId]
    return layout and layout.rows and layout.rows[rowKey]
end

local function LayoutOf(layoutId)
    return layoutId == 2 and 2 or (layoutId == 1 and 1 or Rows.GetLayout())
end

-- Whether two saved values are the same. The one table a row holds is
-- `hideSpells` (spell ID -> true); a false entry counts as absent.
local function SameValue(a, b)
    if _G.type(a) ~= "table" or _G.type(b) ~= "table" then return a == b end
    for k, v in _G.next, a do
        if v and not b[k] then return false end
    end
    for k, v in _G.next, b do
        if v and not a[k] then return false end
    end
    return true
end

--- Whether a row holds its defaults on a layout (the current one by
--- default): every key equal to Defaults.lua's value, and no other key.
--- "Reset this row" (AS-D27 a) is greyed while this is true. Also for /dump:
--- `/dump RealUI_Auras.Rows.IsDefault("targetBuffs")`.
--- @return true or false; nil for an unknown row
function Rows.IsDefault(rowKey, layoutId)
    layoutId = LayoutOf(layoutId)
    local settings = Rows.GetSettings(rowKey, layoutId)
    local defaults = RowDefaultsFor(rowKey, layoutId)
    if not (settings and defaults) then return nil end
    for key, value in _G.next, defaults do
        if not SameValue(settings[key], value) then return false end
    end
    for key in _G.next, settings do
        if defaults[key] == nil then return false end
    end
    return true
end

--- Put one row back to its defaults on a layout (the current one by
--- default): "Reset this row" (AS-D27 a). Every key is set to Defaults.lua's
--- value (a table value as a new empty or copied table), and a key Defaults
--- does not know is removed. AceDB strips default-equal values when it saves,
--- so the saved row ends up empty. Only this row and this layout; the
--- page-level settings (placement, the Cooldown Manager option, private
--- auras) are not row settings and are not touched. Writes only: the caller
--- asks for the refresh (AurasAddon:RequestRefresh), as every control does.
--- @return true when the row was reset
function Rows.ResetRow(rowKey, layoutId)
    layoutId = LayoutOf(layoutId)
    local settings = Rows.GetSettings(rowKey, layoutId)
    local defaults = RowDefaultsFor(rowKey, layoutId)
    if not (settings and defaults) then return false end
    for key in _G.next, settings do
        if defaults[key] == nil then settings[key] = nil end
    end
    for key, value in _G.next, defaults do
        if _G.type(value) == "table" then
            local copy = {}
            for k, v in _G.next, value do copy[k] = v end
            settings[key] = copy
        else
            settings[key] = value
        end
    end
    return true
end

--- Whether a row is to be drawn in the current layout.
-- The player's two rows are drawn only in HuD placement, whatever their own
-- settings say (Requirement 5.4); in corner placement Blizzard's own frames
-- draw the player's auras. Placement.lua (task 5.1) owns that value.
function Rows.IsWanted(rowKey)
    local def = AurasAddon.rowDefs[rowKey]
    local settings = Rows.GetSettings(rowKey)
    if not (def and settings and settings.enabled) then return false end
    if def.host == "player" then
        local Placement = AurasAddon.Placement
        return Placement ~= nil and Placement.Get() == "hud"
    end
    return true
end

-- Whether the row's "not cast by me" group is built plain instead of grey
-- (AS-D24 a). Only the player buff row splits without "Grey out auras not
-- cast by me" (for the Cooldown Manager's tracked buffs, Filters.Resolve),
-- and its others half then draws exactly like its main half. Every other row
-- splits only for the grey option, so its others group stays grey.
local function OthersPlain(rowKey, settings)
    return rowKey == Filters.SPLIT_ROW and not settings.greyOthers
end

-- Only what the buttons are built from needs another container: the icon
-- size, and the look of the others group (grey or plain; the grey is set on
-- each button once, when the engine creates it, and buttons are never
-- touched afterwards). Kind, cancel and pandemic are fixed per row; filters,
-- sort, count, spacing, wrap and anchor are live.
-- B360: where the stack count and the timer sit on every row's icons, one
-- choice for all rows and characters (profile `textPlacement`; AuraStyle.lua
-- TEXT_PLACEMENTS). It is part of the signature, so a change builds (or takes
-- back from the pool) containers whose buttons carry it, on the refresh the
-- options ask for: at once out of combat, else when combat ends.
local function TextPlacement()
    local db = AurasAddon.db
    return (db and db.profile.textPlacement == "classic") and "classic" or "corners"
end

local function Signature(rowKey, settings)
    return LOOK_VERSION .. ":" .. Whole(settings.size, 28)
        .. ":" .. TextPlacement()
        .. (OthersPlain(rowKey, settings) and ":plain" or "")
end

---------------------------------------------------------------------------
-- Build
---------------------------------------------------------------------------

-- The widgets of one aura button, as oUF's CreateButton builds them
-- (addon-references/oUF/elements/auras.lua:96-205), then the core look.
-- Runs inside the engine: once per pre-created button while the group is
-- added, and again whenever the engine needs more buttons, in combat too.
local function MakeInitializer(def, size, grey, dispelColors, placement)
    local RealUI = _G.RealUI
    return function(button)
        button:SetSize(size, size)
        button:EnableMouse(true)
        button:SetTooltipAnchorPoint("ANCHOR_BOTTOMLEFT", 0, 0)

        local cooldown = _G.CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
        cooldown:SetAllPoints()
        -- A swipe without an edge (Requirement 8.1). The look hides the
        -- countdown numbers.
        cooldown:SetDrawEdge(false)
        button:SetDurationCooldown(cooldown)

        local icon = button:CreateTexture(nil, "BORDER")
        icon:SetAllPoints()
        button:SetIcon(icon)
        if grey then
            -- The engine sets the icon's texture and nothing else on it.
            icon:SetDesaturated(true)
        end

        -- Count and time sit one level above the cooldown, so the swipe
        -- does not cover them.
        local textParent = _G.CreateFrame("Frame", nil, button)
        textParent:SetAllPoints()
        textParent:SetFrameLevel(cooldown:GetFrameLevel() + 1)

        -- Placed by the look below (B360: `placement`).
        local count = textParent:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
        button:SetApplicationCount(count, {})

        -- Debuffs: the 1px border in the dispel type's colour. PreserveAsset
        -- makes the engine colour this texture and leave its asset alone; the
        -- look reshapes it (B19).
        local border
        if def.kind == "debuff" then
            border = button:CreateTexture(nil, "OVERLAY")
            border:SetAllPoints()
            button:AddDispelTypeTexture(border, {
                style = _G.Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset,
                showWhenHarmful = true,
                customDispelColorMap = dispelColors,
            })
        end

        local time = textParent:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
        button:SetDurationText(time, {
            textFormat = RealUI.GetAuraDurationTextFormat(),
            textFormatter = RealUI.GetAuraDurationFormatter(),
        })

        -- Combat-legal right-click cancel (the engine's own click handler).
        if def.cancel then
            button:SetCancelAuraButtons("RightButtonUp")
        end

        RealUI.StyleAuraButton(button, {
            icon = icon,
            cooldown = cooldown,
            count = count,
            time = time,
            border = border,
        }, {
            pandemic = def.pandemic,
            size = size,
            textPlacement = placement,
        })
    end
end

-- A new container on `host`, with both aura groups. The groups get their
-- real filters, counts and layout from Configure. `othersPlain`: the "not
-- cast by me" group draws like the main group instead of grey (AS-D24 a,
-- OthersPlain).
local function Build(def, settings, host, othersPlain)
    local RealUI = _G.RealUI
    local UnitFrames = HostInterface()
    if not (RealUI and RealUI.StyleAuraButton and UnitFrames) then return nil end
    if not (_G.AuraContainerSortMethod and _G.Enum.CustomAuraButtonDispelTypeTextureStyle) then return nil end

    local ok, container = _G.pcall(_G.CreateFrame, "AuraContainer", nil, host, "CustomAuraContainerTemplate")
    if not ok or not container then
        stats.failed = stats.failed + 1
        stats.lastError = "CreateFrame: " .. _G.tostring(container)
        return nil
    end
    stats.built = stats.built + 1

    local size = Whole(settings.size, 28)
    local base = Filters.GetBaseFilter(def.kind)
    local dispelColors = UnitFrames:GetDispelColors()
    local placement = TextPlacement()
    local built = Call("SetSize", container.SetSize, container, 1, 1)
        and Call("AddAuraGroup main", container.AddAuraGroup, container, GROUP_MAIN, base, {
            initializeFrame = MakeInitializer(def, size, false, dispelColors, placement),
        })
        and Call("AddAuraGroup others", container.AddAuraGroup, container, GROUP_OTHERS, base .. "|!PLAYER", {
            initializeFrame = MakeInitializer(def, size, not othersPlain, dispelColors, placement),
        })
        and Call("SetAuraGroupEnabled others", container.SetAuraGroupEnabled, container, GROUP_OTHERS, false)
    if built and def.enchants then
        -- After the two aura groups, with the same look (task 5.3). The
        -- engine reads the player's weapon enchants itself.
        local slots = _G.AuraContainerItemEnchantmentSlot
        for _, slotName in _G.ipairs(ENCHANT_SLOTS) do
            local slot = slots and slots[slotName]
            if slot ~= nil then
                built = Call("AddItemEnchantment " .. slotName, container.AddItemEnchantment, container, slot, {
                    initializeFrame = MakeInitializer(def, size, false, dispelColors, placement),
                }) and Call("SetItemEnchantmentEnabled " .. slotName, container.SetItemEnchantmentEnabled,
                    container, slot, true) and built
            end
        end
    end
    if not built then
        -- Half built and not usable. It cannot be destroyed, so it is
        -- counted as parked and never offered again.
        _G.pcall(container.Hide, container)
        stats.retired = stats.retired + 1
        return nil
    end
    return container
end

-- Take the entry's container out of use. It stays in the entry's pool.
local function Park(entry)
    local container = entry.container
    if not container then return end
    Call("SetEnabled", container.SetEnabled, container, false)
    Call("Hide", container.Hide, container)
    stats.retired = stats.retired + 1
    entry.container = nil
    entry.unit = nil
    entry.anchor = nil
    entry.hostWidth = nil
end

local function GetEntry(rowKey, host, create)
    local rowEntries = entries[rowKey]
    if not rowEntries then
        if not create then return nil end
        rowEntries = {}
        entries[rowKey] = rowEntries
    end
    local entry = rowEntries[host]
    if not entry and create then
        entry = { pool = {} }
        rowEntries[host] = entry
        local list = hostEntries[host]
        if not list then
            list = {}
            hostEntries[host] = list
        end
        list[#list + 1] = entry
    end
    return entry
end

---------------------------------------------------------------------------
-- Anchor
---------------------------------------------------------------------------

-- The anchor a row hangs by on a host of `def.host`.
-- @return name ("SIDE:LEFT", "TOPLEFT", ...), then the points and offsets
local function ResolveAnchor(def, settings)
    local growthX = settings.growthX == "LEFT" and "LEFT" or "RIGHT"
    local growthY = settings.growthY == "DOWN" and "DOWN" or "UP"
    local gap = Number(settings.gap, 0)
    -- The distance from the row this one hangs on (`after`); `gap` stays the
    -- distance from the host (review finding 4).
    local afterGap = Number(settings.afterGap, gap)
    local shift = Number(settings.shift, 0)

    local resolved = {}
    if SIDE_ANCHORS[settings.anchor] then
        -- The side comes from the host interface and is never stored
        -- (Requirement 15.1). The row is centred on the host's edge and
        -- grows away from it. SIDEFAR takes the other side while the host
        -- reports a room (next to the target), else the inner side (AS-D30 a).
        local inner = InnerSide(def)
        local side = inner
        if settings.anchor == "SIDEFAR" and HostRoom(def) then
            side = (inner == "LEFT") and "RIGHT" or "LEFT"
        end
        local out = (side == "LEFT") and -1 or 1
        growthX = side
        -- Two rows chain (`after`) only on the same name, so an outer row
        -- never hangs on an inner one; at the screen edge both are inner.
        resolved.name = "SIDE:" .. side
        resolved.side = side
        resolved.inner = inner
        resolved.point = (side == "LEFT") and "RIGHT" or "LEFT"
        resolved.hostPoint = side
        resolved.x = out * gap
        resolved.y = shift
        if SideRoom(def, settings) then
            -- Room-capped (boss and arena next to the target): the row
            -- hanging `after` goes under that row, the edges next to the
            -- frame in line, `afterGap` below it.
            resolved.afterPoint = "BOTTOM" .. resolved.point
            resolved.afterOwnPoint = "TOP" .. resolved.point
            resolved.afterX = 0
            resolved.afterY = -afterGap
        else
            resolved.afterPoint = side
            resolved.afterOwnPoint = resolved.point
            resolved.afterX = out * afterGap
            resolved.afterY = 0
        end
    else
        local anchor = ANCHORS[settings.anchor] or ANCHORS.TOPLEFT
        local flowV = (growthY == "DOWN") and "TOP" or "BOTTOM"
        local flowH = (growthX == "LEFT") and "RIGHT" or "LEFT"
        resolved.name = ANCHORS[settings.anchor] and settings.anchor or "TOPLEFT"
        -- On the host: the corner the first icon sits in, as the HuD rows
        -- were placed (UnitFrames.SetAuraPosition).
        resolved.point = flowV .. flowH
        resolved.hostPoint = anchor.point
        -- After another row: this row's near edge on that row's far edge,
        -- `gap` apart. `shift` is not applied again: the row it hangs off
        -- carries its own.
        if anchor.outY ~= 0 then
            resolved.x = shift
            resolved.y = anchor.outY * gap
            resolved.afterPoint = ((anchor.outY > 0) and "TOP" or "BOTTOM") .. flowH
            resolved.afterOwnPoint = ((anchor.outY > 0) and "BOTTOM" or "TOP") .. flowH
            resolved.afterX = 0
            resolved.afterY = anchor.outY * afterGap
        else
            resolved.x = anchor.outX * gap
            resolved.y = shift
            resolved.afterPoint = flowV .. ((anchor.outX < 0) and "LEFT" or "RIGHT")
            resolved.afterOwnPoint = flowV .. ((anchor.outX < 0) and "RIGHT" or "LEFT")
            resolved.afterX = anchor.outX * afterGap
            resolved.afterY = 0
        end
    end
    resolved.flowPoint = ((growthY == "DOWN") and "TOP" or "BOTTOM") .. ((growthX == "LEFT") and "RIGHT" or "LEFT")
    resolved.growX = (growthX == "LEFT") and -1 or 1
    resolved.growY = (growthY == "DOWN") and -1 or 1
    return resolved
end

--- The row a row hangs on, as the rows follow `after`: a row of the same
--- host, not the row itself, earlier or later in `rowOrder` (the
--- buffs-first arrangement, B307: the debuff row hangs on the buff row).
--- When the two rows of a host name each other, the earlier row's `after`
--- wins: buffs-first is the debuff row's `after` set on top of the buff
--- row's default one, so "Reset this row" on either row of that pair leaves
--- the rows stacked one way or the other, never both on the frame. Each
--- host has two rows, so no longer loop can form.
--- @param layoutId the layout `settings` is from; nil for the current one
--- @return the row key, or nil
local function EffectiveAfter(rowKey, settings, layoutId)
    local afterKey = settings and settings.after
    if not afterKey or afterKey == rowKey then return nil end
    local def, afterDef = AurasAddon.rowDefs[rowKey], AurasAddon.rowDefs[afterKey]
    if not (def and afterDef and afterDef.host == def.host) then return nil end
    for _, key in _G.ipairs(AurasAddon.rowOrder) do
        if key == rowKey then return afterKey end -- the earlier row of the two
        if key == afterKey then break end
    end
    local other = Rows.GetSettings(afterKey, layoutId)
    if other and other.after == rowKey then return nil end
    return afterKey
end

--- The row a row hangs on, as the rows follow it (EffectiveAfter): nil when
--- its `after` is unset, names a row of another host, or loses a mutual
--- pair. For texts that must say what the row does, not what is stored.
--- @param layoutId 1 or 2; nil for the current layout
--- @return the row key, or nil
function Rows.GetEffectiveAfter(rowKey, layoutId)
    layoutId = LayoutOf(layoutId)
    return EffectiveAfter(rowKey, Rows.GetSettings(rowKey, layoutId), layoutId)
end

--- The order the rows are built, anchored and drawn in: `rowOrder`, with a
--- row moved behind the row it hangs on (EffectiveAfter), so a row is always
--- anchored before a row that hangs on it.
--- @return a new list of row keys
function Rows.GetBuildOrder()
    local order, placed = {}, {}
    local function Place(rowKey, depth)
        if placed[rowKey] then return end
        local afterKey = EffectiveAfter(rowKey, Rows.GetSettings(rowKey))
        if afterKey and not placed[afterKey] and depth < #AurasAddon.rowOrder then
            Place(afterKey, depth + 1)
        end
        if not placed[rowKey] then
            placed[rowKey] = true
            order[#order + 1] = rowKey
        end
    end
    for _, rowKey in _G.ipairs(AurasAddon.rowOrder) do
        Place(rowKey, 0)
    end
    return order
end

---------------------------------------------------------------------------
-- Arrangements: how a unit's two rows stand above its frame (B307, AS-D31 a)
---------------------------------------------------------------------------

-- The units with an arrangement, and their two rows.
local ARRANGEMENT_ROWS = {
    player = { debuffs = "playerDebuffs", buffs = "playerBuffs" },
    target = { debuffs = "targetDebuffs", buffs = "targetBuffs" },
}

--- The arrangements, in the order the panel lists them:
---   stacked     debuffs nearest the frame, the buff row on top of them (the
---               player's default)
---   buffsFirst  buffs nearest the frame, the debuff row on top of them
---   sideBySide  both on the frame's top, debuffs from the left, buffs from
---               the right (the target's default)
Rows.arrangementNames = { "stacked", "buffsFirst", "sideBySide" }

-- What each writes on the unit's two rows. `after` names the other row by
-- role ("debuffs" or "buffs"). DEFAULT puts the row's own default back, so a
-- pair put back to its default arrangement reads as default again (side by
-- side the `after` does nothing: the anchors differ). Under buffsFirst the
-- buff row keeps `after` on the debuff row and the debuff row's `after` wins
-- (EffectiveAfter): a reset of the debuff row then leaves the pair stacked,
-- not both on the frame. Distance from the frame, offset, size, count and
-- filters are the rows' own and are not touched.
local DEFAULT = {}
local ARRANGEMENTS = {
    stacked = {
        debuffs = { anchor = "TOPLEFT", growthX = "RIGHT", growthY = "UP", after = false, afterGap = DEFAULT },
        buffs = { anchor = "TOPLEFT", growthX = "RIGHT", growthY = "UP", after = "debuffs", afterGap = 6 },
    },
    buffsFirst = {
        debuffs = { anchor = "TOPLEFT", growthX = "RIGHT", growthY = "UP", after = "buffs", afterGap = 6 },
        buffs = { anchor = "TOPLEFT", growthX = "RIGHT", growthY = "UP", after = "debuffs", afterGap = 6 },
    },
    sideBySide = {
        debuffs = { anchor = "TOPLEFT", growthX = "RIGHT", growthY = "UP", after = false, afterGap = DEFAULT },
        buffs = { anchor = "TOPRIGHT", growthX = "LEFT", growthY = "UP", after = DEFAULT, afterGap = DEFAULT },
    },
}

--- The arrangement a unit's rows hold on a layout, read from the settings
--- as the rows follow them: an arrangement's name, or "custom" when the rows
--- stand any other way (another anchor or growth set on a row, a stored row
--- from 4.2 that was moved, both rows on the frame without a chain).
--- @param unitKey "player" or "target"
--- @param layoutId 1 or 2; nil for the current layout
--- @return the name, "custom", or nil for another unit
function Rows.GetArrangement(unitKey, layoutId)
    local rows = ARRANGEMENT_ROWS[unitKey]
    if not rows then return nil end
    layoutId = LayoutOf(layoutId)
    local debuffs = Rows.GetSettings(rows.debuffs, layoutId)
    local buffs = Rows.GetSettings(rows.buffs, layoutId)
    if not (debuffs and buffs) then return nil end
    -- As ResolveAnchor reads them: growth is LEFT or not, DOWN or not.
    local function Is(settings, anchor, growthX)
        return settings.anchor == anchor and (settings.growthX == "LEFT") == (growthX == "LEFT")
            and settings.growthY ~= "DOWN"
    end
    if Is(debuffs, "TOPLEFT", "RIGHT") and Is(buffs, "TOPRIGHT", "LEFT") then
        return "sideBySide"
    end
    if Is(debuffs, "TOPLEFT", "RIGHT") and Is(buffs, "TOPLEFT", "RIGHT") then
        if EffectiveAfter(rows.buffs, buffs, layoutId) == rows.debuffs then return "stacked" end
        if EffectiveAfter(rows.debuffs, debuffs, layoutId) == rows.buffs then return "buffsFirst" end
    end
    return "custom"
end

--- Write an arrangement on a unit's two rows on one layout. Writes only:
--- the caller asks for the refresh (AurasAddon:RequestRefresh() for every
--- row, since the build order of the pair can turn around), as every
--- control does. Safe in combat and before the rows are built: it touches
--- no frame.
--- @param unitKey "player" or "target"
--- @param name a key of ARRANGEMENTS (Rows.arrangementNames)
--- @param layoutId 1 or 2; nil for the current layout
--- @return true, or false and the reason
function Rows.SetArrangement(unitKey, name, layoutId)
    local rows = ARRANGEMENT_ROWS[unitKey]
    if not rows then return false, "no arrangement for unit " .. _G.tostring(unitKey) end
    local spec = ARRANGEMENTS[name]
    if not spec then return false, "unknown arrangement " .. _G.tostring(name) end
    layoutId = LayoutOf(layoutId)
    for role, keys in _G.next, spec do
        local rowKey = rows[role]
        local settings = Rows.GetSettings(rowKey, layoutId)
        local defaults = RowDefaultsFor(rowKey, layoutId)
        if not (settings and defaults) then return false, "no settings for " .. rowKey end
        for key, value in _G.next, keys do
            if value == DEFAULT then
                settings[key] = defaults[key]
            elseif key == "after" then
                settings.after = value and rows[value] or false
            else
                settings[key] = value
            end
        end
    end
    return true
end

-- The container of the row named by `after`, when this row is to hang off
-- it: the row EffectiveAfter follows, in use on this host frame, and hanging
-- by the same anchor.
local function AfterContainer(rowKey, def, settings, host, anchorName) -- luacheck: ignore 212
    local afterKey = EffectiveAfter(rowKey, settings)
    if not afterKey then return nil end
    local afterEntry = GetEntry(afterKey, host)
    if afterEntry and afterEntry.container and afterEntry.anchor == anchorName then
        return afterEntry.container
    end
end

local function Anchor(rowKey, def, settings, host, entry)
    local container = entry.container
    local resolved = ResolveAnchor(def, settings)

    Call("SetFlowLayoutAnchorPoint", container.SetFlowLayoutAnchorPoint, container, resolved.flowPoint)
    Call("SetFlowLayoutGrowthDirection", container.SetFlowLayoutGrowthDirection, container,
        resolved.growX, resolved.growY)

    local afterContainer = AfterContainer(rowKey, def, settings, host, resolved.name)
    local ok = Call("ClearAllPoints", container.ClearAllPoints, container)
    if afterContainer then
        ok = Call("SetPoint", container.SetPoint, container,
            resolved.afterOwnPoint, afterContainer, resolved.afterPoint, resolved.afterX, resolved.afterY) and ok
    else
        ok = Call("SetPoint", container.SetPoint, container,
            resolved.point, host, resolved.hostPoint, resolved.x, resolved.y) and ok
    end

    entry.anchor = resolved.name
    if resolved.inner then
        -- The inner side, which NeedsRefresh compares with GetAuraSide; an
        -- outer row's own side would never match it.
        applied.sides[def.host] = resolved.inner
    end
    return ok
end

---------------------------------------------------------------------------
-- Configure
---------------------------------------------------------------------------

-- The wrap width: the row's own, or the host's width, capped at `room` when
-- the row has one (SideRoom; layout-blueprint 6.3).
-- A wrap width taken from the host gets WRAP_SLACK; the host width itself is
-- returned second, for NeedsRefresh.
local function LineSize(settings, host, room)
    local lineSize, hostWidth
    local maxWidth = Number(settings.maxWidth, 0)
    if maxWidth > 0 then
        lineSize = maxWidth
    else
        local width = host and host:GetWidth()
        if _G.type(width) == "number" and width > 0 then
            lineSize, hostWidth = width + WRAP_SLACK, width
        end
    end
    if room then
        lineSize = lineSize and _G.math.min(lineSize, room) or room
    end
    return lineSize, hostWidth
end

-- Everything that is live on a container: filters, candidates, count, sort,
-- the greyed half, spacing and wrap width.
local function Configure(rowKey, def, settings, host, entry)
    local container = entry.container
    -- The row key: playerBuffs also leaves out the Cooldown Manager's tracked
    -- buffs (Filters.Resolve, task 7.2).
    local resolved = Filters.Resolve(def.kind, settings, rowKey)
    local count = Whole(settings.count, 16)
    local step = Whole(settings.spacing, 2) + BORDER_PAD
    local layout = { elementSpacing = step, lineSpacing = step }

    local ok = true
    -- `candidates` is the group's own table: the main group takes
    -- `resolved.candidates`, the greyed group `resolved.othersCandidates`,
    -- which never holds the Cooldown Manager's tracked IDs (review of phase 7,
    -- finding 1: the Cooldown Manager shows only the player's own casts).
    local function Group(groupKey, filter, candidates)
        -- The filter first: a group is only ever enabled with its own.
        ok = Call("SetAuraGroupFilterString", container.SetAuraGroupFilterString, container, groupKey, filter) and ok
        -- nil clears a cut-off that was set before, so it is always passed,
        -- for the greyed group as for the main one.
        ok = Call("SetAuraGroupCandidateFilters", container.SetAuraGroupCandidateFilters, container,
            groupKey, candidates) and ok
        ok = Call("SetAuraGroupMaxFrameCount", container.SetAuraGroupMaxFrameCount, container, groupKey, count) and ok
        if resolved.sortMethod then
            ok = Call("SetAuraGroupSortMethod", container.SetAuraGroupSortMethod, container,
                groupKey, resolved.sortMethod, resolved.sortDirection) and ok
        end
        ok = Call("SetAuraGroupLayout", container.SetAuraGroupLayout, container, groupKey, layout) and ok
    end

    Group(GROUP_MAIN, resolved.filter, resolved.candidates)
    if resolved.othersFilter then
        Group(GROUP_OTHERS, resolved.othersFilter, resolved.othersCandidates)
    end
    ok = Call("SetAuraGroupEnabled", container.SetAuraGroupEnabled, container,
        GROUP_OTHERS, resolved.othersFilter ~= nil) and ok

    if def.enchants then
        local placements = _G.CustomAuraContainerItemEnchantmentPlacement
        ok = Call("SetItemEnchantmentLayout", container.SetItemEnchantmentLayout, container, {
            elementSpacing = step,
            lineSpacing = step,
            placement = placements and placements.AfterAuraGroups,
        }) and ok
    end

    local room = SideRoom(def, settings)
    if SIDE_ANCHORS[settings.anchor] then
        -- The host's room, whether this row is capped by it or not: it also
        -- decides the side of a SIDEFAR row.
        applied.rooms[def.host] = HostRoom(def) or false
    end
    local lineSize, hostWidth = LineSize(settings, host, room)
    -- nil is "no limit" to the engine.
    ok = Call("SetFlowLayoutMaximumLineSize", container.SetFlowLayoutMaximumLineSize, container, lineSize) and ok
    entry.hostWidth = hostWidth
    return ok
end

---------------------------------------------------------------------------
-- Refresh
---------------------------------------------------------------------------

-- Bind the entry's container to `unit` and put it to work. A new token makes
-- the engine do a full update. A container is enabled only once it has a
-- unit: the engine registers unit events for the token it is bound to.
-- Not a layout call, so it also runs in combat (OnHostUpdated).
-- @return true when the container is bound, enabled and shown
local function Bind(entry, unit)
    local container = entry.container
    if _G.type(unit) ~= "string" then return false end
    if entry.unit == unit then return true end

    local first = entry.unit == nil
    if not Call("SetUnit", container.SetUnit, container, unit) then return false end
    entry.unit = unit
    if first then
        return Call("SetEnabled", container.SetEnabled, container, true)
            and Call("Show", container.Show, container)
    end
    return true
end

-- One row on one host frame: the right container, configured, anchored,
-- bound and shown.
local function Apply(rowKey, def, settings, host)
    local entry = GetEntry(rowKey, host, true)
    local signature = Signature(rowKey, settings)
    if not entry.container or entry.signature ~= signature then
        Park(entry)
        local container = entry.pool[signature]
        if container then
            stats.retired = stats.retired - 1
        else
            container = Build(def, settings, host, OthersPlain(rowKey, settings))
            if not container then return false end
            entry.pool[signature] = container
        end
        entry.container = container
        entry.signature = signature
    end

    local ok = Configure(rowKey, def, settings, host, entry)
    ok = Anchor(rowKey, def, settings, host, entry) and ok
    if PLAYER_ROWS_IGNORE_PARENT_ALPHA and def.host == "player" then
        ok = Call("SetIgnoreParentAlpha", entry.container.SetIgnoreParentAlpha, entry.container, true) and ok
    end
    -- A host without a live unit yet is bound by its first update notice.
    local UnitFrames = HostInterface()
    local unit = UnitFrames and UnitFrames:GetLiveUnit(host)
    if unit ~= nil then
        ok = Bind(entry, unit) and ok
    end
    return ok
end

local function RefreshRow(rowKey)
    local def = AurasAddon.rowDefs[rowKey]
    if not def then return false end

    local UnitFrames = HostInterface()
    local settings = Rows.GetSettings(rowKey)
    local hosts = Rows.IsWanted(rowKey) and UnitFrames and UnitFrames:GetAuraHosts(def.host) or nil

    -- A missing host is not an error: arena frames can be off
    -- (Requirement 4.7). Whatever is on a host that is not wanted goes.
    local wanted = {}
    local ok = true
    if hosts then
        for i = 1, #hosts do
            wanted[hosts[i]] = true
            ok = Apply(rowKey, def, settings, hosts[i]) and ok
        end
    end
    local rowEntries = entries[rowKey]
    if rowEntries then
        for host, entry in _G.next, rowEntries do
            if not wanted[host] then
                Park(entry)
            end
        end
    end
    return ok
end

--- Bring one row in line with its settings: build or take back its
-- containers, park them when the row is off, configure, anchor, bind.
-- Rows that hang off this one (`after`) are refreshed with it.
-- Out of combat only.
-- @return true when it was applied; false in combat (nothing was touched;
--         ask through AurasAddon:RequestRefresh, which queues) or when an
--         engine call failed (GetStats has the error)
function Rows.Refresh(rowKey)
    if _G.InCombatLockdown() then return false end
    if not AurasAddon.rowDefs[rowKey] then return false end

    -- With it, the other rows of its host that `after` links to it either
    -- way, all in build order: the row hung on is anchored first, so after
    -- a pair turns around (Rows.SetArrangement) the new first row leaves the
    -- old chain before the other hangs on it, and no two containers ever
    -- hang on each other.
    local host = AurasAddon.rowDefs[rowKey].host
    local own = Rows.GetSettings(rowKey)
    local ok = true
    for _, key in _G.ipairs(Rows.GetBuildOrder()) do
        if key == rowKey then
            ok = RefreshRow(key) and ok
        elseif AurasAddon.rowDefs[key].host == host then
            local settings = Rows.GetSettings(key)
            if (settings and settings.after == rowKey) or (own and own.after == key) then
                ok = RefreshRow(key) and ok
            end
        end
    end
    return ok
end

--- Bring every row in line with the current layout's settings.
-- Out of combat only; see Rows.Refresh.
function Rows.RefreshAll()
    if _G.InCombatLockdown() then return false end

    local ok = true
    _G.wipe(applied.sides)
    _G.wipe(applied.rooms)
    for _, rowKey in _G.ipairs(Rows.GetBuildOrder()) do
        ok = RefreshRow(rowKey) and ok
    end
    applied.layout = Rows.GetLayout()
    return ok
end

--- Park every container. For RealUI_Auras going inactive.
-- Out of combat only; see Rows.Refresh.
function Rows.RetireAll()
    if _G.InCombatLockdown() then return false end

    for _, rowEntries in _G.next, entries do
        for _, entry in _G.next, rowEntries do
            Park(entry)
        end
    end
    applied.layout = nil
    _G.wipe(applied.sides)
    _G.wipe(applied.rooms)
    return true
end

--- Whether any container is in use.
function Rows.HasLive()
    return stats.built - stats.retired > 0
end

--- Whether a row has a container in use on at least one host frame. The fade
--- (Placement.lua) asks it for the two player rows.
function Rows.HasLiveRow(rowKey)
    local rowEntries = entries[rowKey]
    if not rowEntries then return false end
    for _, entry in _G.next, rowEntries do
        if entry.container then return true end
    end
    return false
end

--- Whether the rows were last refreshed for something that has changed
-- since: the layout, the side boss and arena rows hang off, the room they
-- have (layout-blueprint 6.3), or the width of a host whose row wraps at the
-- host's width. Cheap; made for the host interface's update notice.
function Rows.NeedsRefresh()
    if applied.layout ~= Rows.GetLayout() then return true end

    local UnitFrames = HostInterface()
    if UnitFrames then
        for hostKey, side in _G.next, applied.sides do
            local now = UnitFrames:GetAuraSide(hostKey) == "RIGHT" and "RIGHT" or "LEFT"
            if now ~= side then return true end
        end
        if UnitFrames.GetAuraRoom then
            for hostKey, room in _G.next, applied.rooms do
                local now = UnitFrames:GetAuraRoom(hostKey)
                if (_G.type(now) == "number" and now > 0 and now or false) ~= room then
                    return true
                end
            end
        end
    end

    for host, list in _G.next, hostEntries do
        for i = 1, #list do
            local hostWidth = list[i].hostWidth
            if hostWidth and list[i].container then
                local width = host:GetWidth()
                if _G.type(width) == "number" and _G.math.abs(width - hostWidth) > 0.01 then
                    return true
                end
            end
        end
    end
    return false
end

--- The host frame was updated by oUF (REALUI_UNITFRAME_UPDATED): follow its
-- unit. A changed token is bound with SetUnit; with the same token the unit
-- behind it may be another one (a new target, the 0.5s poll of target of
-- target), so the row is refreshed. Runs in combat.
function Rows.OnHostUpdated(host)
    local list = hostEntries[host]
    if not list then return end

    local UnitFrames = HostInterface()
    local unit = UnitFrames and UnitFrames:GetLiveUnit(host)
    if _G.type(unit) ~= "string" then return end

    for i = 1, #list do
        local entry = list[i]
        local container = entry.container
        if container then
            if entry.unit ~= unit then
                Bind(entry, unit)
            else
                Call("UpdateAllAuras", container.UpdateAllAuras, container)
            end
        end
    end
end

---------------------------------------------------------------------------
-- Numbers for others
---------------------------------------------------------------------------

--- Containers built and parked since load (Requirement 16.2, B194).
-- A filter, sort, count, wrap, anchor or "grey out" change leaves `built`
-- alone; a new icon size raises it by one per host frame of the row, and
-- going back to a size used before does not.
-- @return a new table: built, retired (parked now), live (in use now),
--         failed (engine calls that raised an error), lastError
function Rows.GetStats()
    return {
        built = stats.built,
        retired = stats.retired,
        live = stats.built - stats.retired,
        failed = stats.failed,
        lastError = stats.lastError,
    }
end

--- The size of a row at its full count, from its settings (Requirement 4.5,
-- 15.2): the rectangle of its button rects, which is what the engine sizes
-- the container to. Each icon's 1px border lies outside it.
-- While the row is split (Filters.Resolve: "Grey out auras not cast by me",
-- or the player buff row leaving out tracked buffs, AS-D24 a) it has two
-- halves of `count` icons each, and both are counted; a row with `enchants`
-- adds one icon per weapon slot.
-- @param rowKey   a key of AurasAddon.rowOrder
-- @param layoutId 1 or 2; the current layout by default. A row that wraps
--                 at its host's width (maxWidth 0) uses the width the host
--                 has now, whichever layout is asked for.
-- @param icons    optional: the size at this many icons instead of the full
--                 count (the AS-D26 reading of task 8.1: 36 buffs)
-- @return width, height, icons per line, lines; or nil when the row is
--         unknown or wraps at the width of a host that does not exist
function Rows.GetExtent(rowKey, layoutId, icons)
    local def = AurasAddon.rowDefs[rowKey]
    local settings = Rows.GetSettings(rowKey, layoutId)
    if not (def and settings) then return nil end

    local host
    if Number(settings.maxWidth, 0) <= 0 then
        local UnitFrames = HostInterface()
        local hosts = UnitFrames and UnitFrames:GetAuraHosts(def.host)
        host = hosts and hosts[1]
        if not host then return nil end
    end
    -- A SIDE row next to the target wraps inside its room (6.3), as Configure.
    local lineSize = LineSize(settings, host, SideRoom(def, settings))

    local size = Whole(settings.size, 28)
    local step = Whole(settings.spacing, 2) + BORDER_PAD
    local count = Whole(settings.count, 16)
    if Filters.Resolve(def.kind, settings, rowKey).othersFilter then
        count = count * 2
    end
    if def.enchants then
        count = count + #ENCHANT_SLOTS
    end
    if _G.type(icons) == "number" then
        count = Whole(icons, 0)
    end
    if count == 0 or size == 0 then return 0, 0, 0, 0 end

    -- The flow layout's rule: an icon goes on the line while the line,
    -- with it, is no wider than the wrap width; a line holds at least one.
    local perLine = count
    if lineSize then
        perLine = _G.math.max(1, _G.math.min(count, _G.math.floor((lineSize + step) / (size + step))))
    end
    local lines = _G.math.ceil(count / perLine)
    return perLine * size + (perLine - 1) * step, lines * size + (lines - 1) * step, perLine, lines
end

---------------------------------------------------------------------------
-- Preview (task 8.1)
--
-- In HuD test mode every row that is drawn shows a box of its full extent
-- (GetExtent), labelled with its row key, for measuring session B
-- (layout-blueprint, "Measuring protocol", step 5). RealUI_Auras' own
-- frames: a plain Frame per row and host frame, a child of the host so it
-- shows and hides with it (boss frames in the test mode's demo, a target
-- frame without a target). A box hangs on the host by the row's resolved
-- anchor, or on the box of the row it hangs `after`, exactly as the row's
-- container does, and never on a container. Nothing is written onto the
-- host. The boxes take no mouse and ignore the HuD's fade.
--
-- Combat: the boxes are not protected (nothing protected hangs on them or
-- under them), but they are anchored to secure unit frames, so they are
-- built and placed out of combat only, like the rows. SetPreview(true) in
-- combat places nothing; the boxes come with the queue's flush when combat
-- ends (Core.lua's Flush ends in UpdatePreview). SetPreview(false) hides the
-- boxes at once, in combat too: Hide on a frame of our own that nothing
-- protected depends on.
---------------------------------------------------------------------------

local preview = {
    wanted = false,  -- test mode is on
    pending = false, -- asked for in combat, placed when combat ends
}
-- previewBoxes[rowKey][host] = box
local previewBoxes = {}
-- box -> { label = FontString, anchor = resolved anchor name, shown = bool }
local boxInfo = {}

local BOX_COLORS = {
    buff = { 0.25, 0.85, 0.35 },
    debuff = { 0.95, 0.30, 0.25 },
}

-- A 1-unit edge inside the box, so the box's outer edge is the extent.
local BOX_EDGES = {
    { "TOPLEFT", "TOPRIGHT", nil, 1 },
    { "BOTTOMLEFT", "BOTTOMRIGHT", nil, 1 },
    { "TOPLEFT", "BOTTOMLEFT", 1, nil },
    { "TOPRIGHT", "BOTTOMRIGHT", 1, nil },
}

local function MakeBox(def, host)
    local box = _G.CreateFrame("Frame", nil, host)
    box:EnableMouse(false)
    box:SetIgnoreParentAlpha(true)
    box:SetFrameLevel(_G.math.min(host:GetFrameLevel() + 30, 9000))
    local color = BOX_COLORS[def.kind] or BOX_COLORS.buff

    local fill = box:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints()
    fill:SetColorTexture(color[1], color[2], color[3], 0.18)

    for _, edge in _G.ipairs(BOX_EDGES) do
        local line = box:CreateTexture(nil, "BORDER")
        line:SetColorTexture(color[1], color[2], color[3], 0.9)
        line:SetPoint(edge[1])
        line:SetPoint(edge[2])
        if edge[3] then line:SetWidth(edge[3]) end
        if edge[4] then line:SetHeight(edge[4]) end
    end

    local label = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", box, "TOPLEFT", 2, -2)
    label:SetJustifyH("LEFT")
    label:SetTextColor(1, 1, 1)

    boxInfo[box] = { label = label, shown = false }
    box:Hide()
    return box
end

local function GetBox(rowKey, def, host)
    local rowBoxes = previewBoxes[rowKey]
    if not rowBoxes then
        rowBoxes = {}
        previewBoxes[rowKey] = rowBoxes
    end
    local box = rowBoxes[host]
    if not box then
        box = MakeBox(def, host)
        rowBoxes[host] = box
    end
    return box
end

local function HideBox(box)
    box:Hide()
    boxInfo[box].shown = false
end

local function HideAllBoxes()
    for _, rowBoxes in _G.next, previewBoxes do
        for _, box in _G.next, rowBoxes do
            HideBox(box)
        end
    end
end

-- The box of the row named by `after`, under AfterContainer's rule: the row
-- EffectiveAfter follows, whose box is shown on this host frame by the same
-- anchor. UpdatePreview places the boxes in build order, so that box was
-- placed in this pass.
local function AfterBox(rowKey, def, settings, host, anchorName) -- luacheck: ignore 212
    local afterKey = EffectiveAfter(rowKey, settings)
    if not afterKey then return nil end
    local box = previewBoxes[afterKey] and previewBoxes[afterKey][host]
    local info = box and boxInfo[box]
    if info and info.shown and info.anchor == anchorName then
        return box
    end
end

-- AS-D33 b (the owner's answer of 2026-12-03): the labels of the player's
-- and the target's rows say how the two rows stack. A box shows its row
-- full, while a live row that hangs on it starts on its live icons; with
-- nothing up that is near the box's bottom, not where the upper box is
-- drawn. The first line stays "<row> WxH", which the measuring steps
-- quote; every other row (boss, arena, focus, target of target) keeps that
-- line alone, in the top left corner.
local ARRANGEMENT_UNIT = {}
for unitKey, rows in _G.next, ARRANGEMENT_ROWS do
    ARRANGEMENT_UNIT[rows.debuffs] = unitKey
    ARRANGEMENT_UNIT[rows.buffs] = unitKey
end
-- Side by side both boxes start on the frame's top: the label of the row
-- growing from the right sits in its own top right corner, this far down,
-- under the two lines of the other row's label.
local LABEL_DROP = 26

local function PlaceLabel(box, info, text, right, drop)
    local label = info.label
    label:ClearAllPoints()
    if right then
        label:SetPoint("TOPRIGHT", box, "TOPRIGHT", -2, -2 - drop)
        label:SetJustifyH("RIGHT")
    else
        label:SetPoint("TOPLEFT", box, "TOPLEFT", 2, -2 - drop)
        label:SetJustifyH("LEFT")
    end
    label:SetText(text)
end

-- One shown box's label. `hungOn[box]` is the row whose box hangs on this
-- one in this pass.
local function LabelBox(box, info, hungOn)
    local text = ("%s %dx%d"):format(info.rowKey,
        _G.math.floor(info.width + 0.5), _G.math.floor(info.height + 0.5))
    local unitKey = ARRANGEMENT_UNIT[info.rowKey]
    if not unitKey then
        PlaceLabel(box, info, text, false, 0)
        return
    end
    local upper = hungOn[box]
    if info.afterRow then
        text = text .. "\n" .. L["Auras_PreviewHung"]:format(info.afterRow)
    elseif upper then
        text = text .. "\n" .. L["Auras_PreviewUnder"]:format(upper)
    elseif Rows.GetArrangement(unitKey) == "sideBySide" then
        if info.growLeft then
            PlaceLabel(box, info, text .. "\n" .. L["Auras_PreviewFromRight"], true, LABEL_DROP)
            return
        end
        text = text .. "\n" .. L["Auras_PreviewFromLeft"]
    end
    PlaceLabel(box, info, text, info.growLeft, 0)
end

--- Bring the preview boxes in line with the rows: every row that is drawn
--- gets a box on each of its host frames, every other box is hidden. Called
--- by SetPreview and at the end of every refresh flush (Core.lua), so the
--- boxes follow a setting, the placement, a layout switch or the boss side.
--- Out of combat only; in combat it places nothing and returns false.
function Rows.UpdatePreview()
    if not preview.wanted then
        HideAllBoxes()
        preview.pending = false
        return true
    end
    if _G.InCombatLockdown() then
        preview.pending = true
        return false
    end
    preview.pending = false

    -- Every box counts as unplaced until this pass places it, so AfterBox
    -- never chains to a box of the last pass; the unplaced are hidden at the
    -- end (not first, so a box that stays does not flicker).
    for _, info in _G.next, boxInfo do
        info.shown = false
    end
    local UnitFrames = HostInterface()
    if AurasAddon:IsActive() and UnitFrames then
        local hungOn = {}
        for _, rowKey in _G.ipairs(Rows.GetBuildOrder()) do
            local def = AurasAddon.rowDefs[rowKey]
            local settings = Rows.GetSettings(rowKey)
            -- No host is not an error: arena frames switched off.
            local hosts = Rows.IsWanted(rowKey) and UnitFrames:GetAuraHosts(def.host)
            local width, height = Rows.GetExtent(rowKey)
            if hosts and width and width > 0 and height > 0 then
                local resolved = ResolveAnchor(def, settings)
                for i = 1, #hosts do
                    local host = hosts[i]
                    local box = GetBox(rowKey, def, host)
                    local info = boxInfo[box]
                    box:ClearAllPoints()
                    local afterBox = AfterBox(rowKey, def, settings, host, resolved.name)
                    if afterBox then
                        box:SetPoint(resolved.afterOwnPoint, afterBox, resolved.afterPoint,
                            resolved.afterX, resolved.afterY)
                        hungOn[afterBox] = rowKey
                    else
                        box:SetPoint(resolved.point, host, resolved.hostPoint, resolved.x, resolved.y)
                    end
                    box:SetSize(width, height)
                    info.rowKey, info.width, info.height = rowKey, width, height
                    info.afterRow = afterBox and boxInfo[afterBox].rowKey or nil
                    info.growLeft = resolved.growX == -1
                    info.anchor = resolved.name
                    info.shown = true
                    box:Show()
                end
            end
        end
        -- The labels once every box of this pass is placed: a row learns
        -- only here that another hangs on it (AS-D33 b).
        for box, info in _G.next, boxInfo do
            if info.shown then LabelBox(box, info, hungOn) end
        end
    end
    for box, info in _G.next, boxInfo do
        if not info.shown then box:Hide() end
    end
    return true
end

--- Show or hide the preview boxes. RealUI:HuDTestMode (RealUI_Config)
--- calls it as _G.RealUI_Auras.Rows.SetPreview(isConfigMode) when test mode
--- goes on and off. Safe to call again with the same value, before the
--- rows exist, without a host, and in combat (see "Combat" above).
--- @param show true when test mode goes on, false when it goes off
--- @return true when the boxes are as asked now; false when they wait for
---         the end of combat
function Rows.SetPreview(show)
    preview.wanted = show and true or false
    return Rows.UpdatePreview()
end

--- Whether the preview is on, and whether it waits for the end of combat.
function Rows.IsPreviewShown()
    return preview.wanted, preview.pending
end

---------------------------------------------------------------------------
-- Readings (task 8.1, for measuring session B)
---------------------------------------------------------------------------

local function BoxRect(box)
    local info = box and boxInfo[box]
    if not (info and info.shown) then return nil end
    local left, bottom, width, height = box:GetRect()
    if _G.type(left) ~= "number" then return nil end
    return { left = left, bottom = bottom, width = width, height = height }
end

--- Everything the rows' code uses for one row in the current layout, for
--- RealUI_Dev's `/realdev aurarows`: the settings as stored, the anchor as
--- resolved, the wrap width with its source, the extent and the preview
--- boxes' screen rectangles (false for a host frame without a shown box).
--- Reads only; touches no frame but its own boxes' GetRect.
--- @return a new table, or nil for an unknown row
function Rows.GetReadings(rowKey)
    local def = AurasAddon.rowDefs[rowKey]
    local settings = Rows.GetSettings(rowKey)
    if not (def and settings) then return nil end

    local UnitFrames = HostInterface()
    local hosts = UnitFrames and UnitFrames:GetAuraHosts(def.host)
    local resolved = ResolveAnchor(def, settings)
    local room = SideRoom(def, settings)
    local lineSize, hostWidth = LineSize(settings, hosts and hosts[1], room)
    local lineSource = "none"
    if Number(settings.maxWidth, 0) > 0 then
        lineSource = "maxWidth"
    elseif hostWidth then
        lineSource = "host"
    end
    if room and lineSize == room then
        lineSource = "room"
    end
    -- nil, "grey" or "tracked" (Filters.Resolve)
    local split = Filters.Resolve(def.kind, settings, rowKey).split
    local width, height, perLine, lines = Rows.GetExtent(rowKey)

    local boxes = {}
    local chained = false
    if hosts then
        for i = 1, #hosts do
            local box = previewBoxes[rowKey] and previewBoxes[rowKey][hosts[i]]
            boxes[i] = BoxRect(box) or false
        end
        -- Whether the live container on host frame 1 hangs on its `after` row.
        local entry = GetEntry(rowKey, hosts[1])
        chained = (entry and entry.container
            and AfterContainer(rowKey, def, settings, hosts[1], resolved.name)) and true or false
    end

    return {
        rowKey = rowKey,
        host = def.host,
        kind = def.kind,
        hostCount = hosts and #hosts or 0,
        enabled = settings.enabled and true or false,
        wanted = Rows.IsWanted(rowKey),
        live = Rows.HasLiveRow(rowKey),
        stored = {
            anchor = settings.anchor, gap = settings.gap, shift = settings.shift,
            after = settings.after, afterGap = settings.afterGap,
            growthX = settings.growthX, growthY = settings.growthY,
        },
        resolved = resolved,
        chained = chained,
        size = Whole(settings.size, 28),
        spacing = Whole(settings.spacing, 2),
        step = Whole(settings.spacing, 2) + BORDER_PAD,
        count = Whole(settings.count, 16),
        split = split or false,
        enchants = def.enchants and #ENCHANT_SLOTS or 0,
        maxWidth = Number(settings.maxWidth, 0),
        lineSize = lineSize,
        lineSource = lineSource,
        hostWidth = hostWidth,
        room = room,
        -- The host's room, also for a row that is not capped by it (SIDEFAR).
        hostRoom = HostRoom(def),
        extent = width and { width = width, height = height, perLine = perLine, lines = lines } or nil,
        boxes = boxes,
    }
end
