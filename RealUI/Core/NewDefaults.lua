local _, private = ...

-- Lua Globals --
-- luacheck: globals next ipairs

-- B47: one-time "apply new defaults" nudge. WoW only applies defaults to
-- settings the user has never touched, so testers carrying profiles from
-- earlier 4.0 betas (or 3.4.x) never see changed defaults. This popup lists
-- the defaults that changed since 3.4.0, each selectable, and applies only
-- what the user ticks. Auto-shows once per character when at least one
-- detectable item is off-default; `/realui newdefaults` reopens it anytime.

local RealUI = private.RealUI
local debug = RealUI.GetDebug("NewDefaults")

local NewDefaults = {}
RealUI.NewDefaults = NewDefaults

-- Each item: label, desc, changed (beta tag), needsReload, available(),
-- isApplied() -> true/false/nil, apply() -> nil. Items whose modules/frames are
-- missing are shown disabled. available() may return false plus a reason
-- string when the component is there but the item does not apply to this
-- setup; the dialog shows the reason instead of "component not loaded".
--
-- isApplied's three states are distinct and the dialog renders each differently
-- (B126): true = already applied, false = off-default and pre-ticked, nil = the
-- current value could not be read, shown unticked and labelled. nil used to
-- render as a ticked item, indistinguishable from a real finding.
--
-- `installApply` marks an item the install wizard applies itself, so a
-- freshly-wizarded character has nothing left to be nudged about. Its value is
-- the item's install scope (layout-blueprint X9, task 9.5):
--   true       every wizard completion; for per-character items (the bags).
--   "account"  a first-time account's completion only; for an item that
--              changes a shared setting. A later character's wizard, and a
--              `/realui setup` re-run, never apply it: the dialog offers it.
--              Its apply must be safe on a fresh account. The dialog labels
--              the item "Applies to all characters on this account."
--
-- `round = "4.3.0"` puts an item in the 4.3.0 round (task 9.6): shown by
-- itself once per account, see ROUND_43_REQUIRED and NewDefaults:IsRoundDue.
--
-- `editModeItem = true` marks an item that writes the account's Edit Mode
-- layouts (HT-D9 a): an automatic showing does not offer it to a character on
-- per-character Edit Mode layouts (IsOffered).
-- B102: the keys whose calculated defaults used to carry the HuD size offset
-- twice. See Core/Positioners.lua.
local B102_KEYS = { "ActionBarsY", "CastBarPlayerY", "CastBarTargetY" }

-- The aura rows (RealUI_Auras, spec aura-setup-review). The two aura items
-- are available only while RealUI_Auras is active: loaded, enabled, the HuD's
-- UnitFrames module on and its frames spawned.
local AURA_SIZE_ROWS = { "playerBuffs", "targetBuffs", "targetDebuffs" }

local function AuraRowsAvailable()
    local Auras = _G.RealUI_Auras
    if not (Auras and Auras.IsActive and Auras.Rows) then
        return false, "RealUI_Auras is not loaded"
    end
    if not Auras:IsActive() then
        return false, "RealUI_Auras is not active (the HuD unit frames are off)"
    end
    return true
end

-- The live settings table of a row in the current layout, or nil.
local function GetAuraRow(rowKey)
    local Auras = _G.RealUI_Auras
    return Auras and Auras.Rows and Auras.Rows.GetSettings(rowKey)
end

local items = {
    {
        -- 4.3.0 (spec aura-setup-review, task 4.2): the aura rows are
        -- RealUI_Auras'. Both aura items read and write the rows of the
        -- current layout (the one this core profile maps to), as they acted on
        -- the current core profile before, and ask RealUI_Auras to refresh.
        id = "auraSize",
        label = "Larger aura icons on unit frames (28px)",
        desc = "Buff/debuff icons on the player and target frames were 20px; timers were unreadable.",
        changed = "beta 4",
        available = function()
            return AuraRowsAvailable()
        end,
        isApplied = function()
            for _, rowKey in ipairs(AURA_SIZE_ROWS) do
                local row = GetAuraRow(rowKey)
                if not row then return nil end
                if row.size ~= 28 then return false end
            end
            return true
        end,
        apply = function()
            -- A size change rebuilds the rows' containers; RequestRefresh does
            -- it now out of combat, or when combat ends. No reload.
            for _, rowKey in ipairs(AURA_SIZE_ROWS) do
                local row = GetAuraRow(rowKey)
                if row then
                    row.size = 28
                    _G.RealUI_Auras:RequestRefresh(rowKey)
                end
            end
        end,
    },
    {
        -- beta 11 narrowed this row from everything to "Cast by me"; 4.2.0
        -- (B163) narrows it again to the debuffs Blizzard flags as important
        -- for your class, the same rule the nameplates use.
        id = "targetDebuffsImportant",
        label = "Target debuffs show only your important ones",
        desc = "The target debuff row showed every debuff you cast, minor procs included. It now shows the ones Blizzard marks as important for your class, sorted by time remaining. \"Cast by me\" is still there on the Auras page, Target tab.",
        changed = "4.2.0",
        available = function()
            return AuraRowsAvailable()
        end,
        isApplied = function()
            local row = GetAuraRow("targetDebuffs")
            if not row then return nil end
            return row.filterPreset == "classImportant"
        end,
        apply = function()
            local row = GetAuraRow("targetDebuffs")
            if not row then return end
            row.filterPreset = "classImportant"
            -- The filter is live on the container: no reload.
            _G.RealUI_Auras:RequestRefresh("targetDebuffs")
        end,
    },
    {
        -- 4.3.0 (spec aura-setup-review, task 5.6; AS-D1 a, AS-D2 b, AS-D18 b):
        -- the player's buffs and debuffs as two rows above the player frame,
        -- Blizzard's frames at the top right faded. The placement is
        -- RealUI_Auras' one value for every character, so the item is a
        -- shared setting: the wizard applies it on a first-time account only,
        -- and the dialog adds the account line under the description. It
        -- writes no Edit Mode layout (AS-D2 b), so it is not an editModeItem.
        -- Placement.Set applies at once out of combat and when combat ends
        -- in combat (review finding 2), so the dialog may count it applied.
        id = "auraPlacement",
        round = "4.3.0",
        installApply = "account",
        label = "Your buffs and debuffs above the player frame",
        desc = "RealUI draws your debuffs and buffs in two rows above the player frame, and Blizzard's buff and debuff frames at the top right are made invisible while those rows are shown. Their icons there still show a tooltip and take a right-click.",
        changed = "4.3.0",
        available = function()
            return AuraRowsAvailable()
        end,
        isApplied = function()
            local Auras = _G.RealUI_Auras
            if not (Auras and Auras.Placement) then return nil end
            return Auras.Placement.Get() == "hud"
        end,
        apply = function()
            _G.RealUI_Auras.Placement.Set("hud")
        end,
    },
    {
        id = "statusText",
        label = "Health and power values shown on bars",
        desc = "Status Text now defaults to \"Both\". The old default rendered blank.",
        changed = "beta 4",
        available = function()
            local UnitFrames = RealUI:GetModule("UnitFrames", true)
            return UnitFrames and UnitFrames.db and UnitFrames.db.profile.misc
        end,
        isApplied = function()
            return RealUI:GetModule("UnitFrames", true).db.profile.misc.statusText == "both"
        end,
        apply = function()
            local UnitFrames = RealUI:GetModule("UnitFrames", true)
            UnitFrames.db.profile.misc.statusText = "both"
            UnitFrames:RefreshUnits("NewDefaults")
        end,
    },
    {
        id = "pinned",
        label = "Cast bars and class resource pinned to unit frames",
        desc = "Moves them to the default position and pins them there, so they follow their unit frame from now on.",
        changed = "beta 4",
        available = function()
            local CastBars = RealUI:GetModule("CastBars", true)
            local ClassResource = RealUI:GetModule("ClassResource", true)
            local FramePoint = RealUI:GetModule("FramePoint", true)
            return FramePoint and CastBars and CastBars.db
                and ClassResource and ClassResource.db
        end,
        isApplied = function()
            local CastBars = RealUI:GetModule("CastBars", true)
            local ClassResource = RealUI:GetModule("ClassResource", true)
            -- Drag saves keep 0.1 precision (RealUI.Round(x, 1)); the baked
            -- targets are integers — compare with a 1px tolerance or a real
            -- placement can never read as "applied".
            local function at(live, anchorTo, point, x, y)
                return live.anchorTo == anchorTo and live.point == point
                    and type(live.x) == "number" and _G.math.abs(live.x - x) < 1
                    and type(live.y) == "number" and _G.math.abs(live.y - y) < 1
            end
            return at(CastBars.db.profile.player.position, "player", "TOP", -10, -48)
                and at(CastBars.db.profile.target.position, "target", "TOP", 10, -48)
                and at(CastBars.db.profile.focus.position, "focus", "TOP", -6, -34)
                and at(ClassResource.db.class.points.position, "player", "CENTER", -85, -25)
        end,
        apply = function()
            local FramePoint = RealUI:GetModule("FramePoint", true)
            local CastBars = RealUI:GetModule("CastBars", true)
            local ClassResource = RealUI:GetModule("ClassResource", true)

            -- "Move to the new default position" (Arnvid, 2026-08-21). The DB
            -- defaults are the old SCREEN positions — a pinned default did not
            -- exist. These offsets are Arnvid's hand-tuned reference layout,
            -- measured live via /realdev layoutdump (2026-08-22) and
            -- symmetrized (player/target x mirrored, y averaged to -48).
            -- FramePoint.ApplyAnchor anchors point-to-same-point on the unit
            -- frame; offsets are frame-relative so they hold on both layouts.
            local function pinAt(live, anchorTo, point, x, y)
                live.anchorTo = anchorTo
                live.point = point
                live.x = x
                live.y = y
            end

            pinAt(CastBars.db.profile.player.position, "player", "TOP", -10, -48)
            pinAt(CastBars.db.profile.target.position, "target", "TOP", 10, -48)
            pinAt(CastBars.db.profile.focus.position, "focus", "TOP", -6, -34)
            FramePoint:RestorePosition(CastBars)

            -- Class points left-below the player frame (Arnvid's placement,
            -- re-measured 2026-08-22 AFTER the ClassResource drag-save fix —
            -- the first two readings were LibWindow screen coords masquerading
            -- as player-relative offsets).
            pinAt(ClassResource.db.class.points.position, "player", "CENTER", -85, -25)
            FramePoint:RestorePosition(ClassResource)
        end,
    },
    {
        id = "castbarUninterruptible",
        label = "Purple for casts you cannot interrupt",
        desc = "Nameplate cast bars tinted uninterruptible casts a dull red, next to the bright red for \"interrupt not ready\". Both read as a red bar. Uninterruptible is now purple.",
        changed = "4.0.3",
        -- The tint texture takes its colour when each plate's castbar is built.
        needsReload = true,
        available = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            local castbar = NP and NP.db and NP.db.profile.enemy and NP.db.profile.enemy.castbar
            return castbar and castbar.colors
        end,
        isApplied = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            local color = NP.db.profile.enemy.castbar.colors.uninterruptible
            local r, g, b = 0x8C / 255, 0x4D / 255, 0xCC / 255
            return _G.math.abs(color.r - r) < 0.01 and _G.math.abs(color.g - g) < 0.01
                and _G.math.abs(color.b - b) < 0.01
        end,
        apply = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            NP.db.profile.enemy.castbar.colors.uninterruptible = {
                r = 0x8C / 255, g = 0x4D / 255, b = 0xCC / 255, a = 1,
            }
        end,
    },
    {
        -- B236: "below" became the default the same day the option arrived;
        -- untouched profiles follow it, this catches an explicit "inside".
        id = "nameplatePipsBelow",
        label = "Combo points below the nameplate health bar",
        desc = "Your combo points or class resource on the target's nameplate sat on the bottom edge of its health bar. They now sit just below it, and the castbar moves down to make room. \"Inside health bar\" is still there under Nameplates \226\134\146 Combo points / class power.",
        changed = "4.2.7",
        -- Live plates re-anchor on their next cast or target change; a reload
        -- applies it everywhere at once.
        needsReload = true,
        available = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            return NP and NP.db and NP.db.profile.enemy and NP.db.profile.enemy.classPower
        end,
        isApplied = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            return NP.db.profile.enemy.classPower.position == "below"
        end,
        apply = function()
            local NP = _G.LibStub("AceAddon-3.0"):GetAddon("RealUI_Nameplates", true)
            NP.db.profile.enemy.classPower.position = "below"
        end,
    },
    {
        id = "abHeightB102",
        label = "Action bar height at Large HuD",
        desc = "At Large HuD the top action bars sat 20px lower than intended, because the HuD size offset was counted twice. This removes the extra 20px from both layouts' saved heights. Heights you set with the HuD Vertical slider keep their adjustment, and bottom bars stay on the Infobar. Leaving this unticked makes bottom bars sit 20px lower.",
        changed = "4.0.3",
        needsReload = true,
        available = function()
            local settings = RealUI.db and RealUI.db.profile.settings
            if not (RealUI.LayoutManager and RealUI.defaultPositions and settings) then
                return false
            end
            return settings.hudSize == 2, "only applies to Large HuD"
        end,
        isApplied = function()
            -- One-shot per profile: the saved values cannot tell us whether
            -- they still carry the doubled offset, so a flag records it.
            local settings = RealUI.LayoutManager:GetLayoutSettingsStore(RealUI.cLayout or 1)
            return settings and settings.b102Migrated == true
        end,
        apply = function()
            local offsets = RealUI.hudSizeOffsets[2]
            for layoutId in next, RealUI.defaultPositions do
                local settings = RealUI.LayoutManager:GetLayoutSettingsStore(layoutId)
                local store = RealUI.LayoutManager:GetLayoutPositionsStore(layoutId)
                if settings and store and not settings.b102Migrated then
                    for _, key in ipairs(B102_KEYS) do
                        if store[key] then
                            store[key] = store[key] - (offsets[key] or 0)
                        end
                    end
                    settings.b102Migrated = true
                end
            end
        end,
    },
    {
        id = "bags",
        label = "Bags open bottom-right",
        desc = "The bag cluster now opens above the Infobar at the bottom-right, clear of the minimap.",
        changed = "beta 6",
        -- B126: the install wizard applies this itself. `InventoryBagMixin:Init`
        -- (RealUI_Inventory/Bags.lua:406) writes the same anchor at
        -- OnInitialize, but something later overrides it on upgrading profiles —
        -- measured on a 3.4.0 character after wizard + reload, the frame sat at
        -- CENTER 139,-68 with the relativeTo dropped, which is the shape
        -- `RealUI.SetPixelPoint` leaves behind (Util.lua:326) rather than
        -- anything Init produces. Applying at wizard completion runs after all
        -- of that, and `SetUserPlaced(false)` clears the saved placement too.
        installApply = true,
        available = function()
            return _G.RealUIInventory ~= nil
        end,
        isApplied = function()
            local point, _, relPoint, x, y = _G.RealUIInventory:GetPoint(1)
            if not point or _G.issecretvalue(x) or _G.issecretvalue(y) then return nil end
            return point == "BOTTOMRIGHT" and relPoint == "BOTTOMRIGHT"
                and _G.math.abs((x or 0) + 50) < 1 and _G.math.abs((y or 0) - 100) < 1
        end,
        apply = function()
            local main = _G.RealUIInventory
            main:ClearAllPoints()
            main:SetPoint("BOTTOMRIGHT", _G.UIParent, "BOTTOMRIGHT", -50, 100)
            main:SetUserPlaced(false)

            -- B212: drop the saved drag position, or the next login restores it.
            local invMod = RealUI:GetModule("Inventory", true)
            local position = invMod and invMod.db and invMod.db.char and invMod.db.char.position
            if position then
                position.main = nil
            end
        end,
    },
    {
        id = "chat",
        label = "Chat sits clear of the Infobar",
        desc = "The chat frame moves to the bottom-left default, above the Infobar at any resolution.",
        changed = "beta 6",
        available = function()
            return _G.ChatFrame1 ~= nil
        end,
        isApplied = function()
            local point, _, relPoint, x, y = _G.ChatFrame1:GetPoint(1)
            if not point or _G.issecretvalue(x) or _G.issecretvalue(y) then return nil end
            local layout = RealUI.db.char.layout and RealUI.db.char.layout.current or 1
            local wantY = RealUI.GetChatYOffset(layout)
            -- FCF saves chat positions as screen RATIOS and recomputes pixels
            -- at login, so the restored offsets drift a few px from what we
            -- set (flapped applied/not-applied across reloads at 1px).
            return point == "BOTTOMLEFT" and relPoint == "BOTTOMLEFT"
                and _G.math.abs((x or 0) - 6) < 12 and _G.math.abs((y or 0) - wantY) < 12
        end,
        -- B126: moving the frame alone does not stick. EditMode owns system 8
        -- and re-applies its saved anchor on every login, so ticking this item
        -- used to look like it worked and silently revert next session. The
        -- EditMode entry has to be corrected too, and that needs a reload to
        -- take effect — hence needsReload.
        needsReload = true,
        apply = function()
            local layout = RealUI.db.char.layout and RealUI.db.char.layout.current or 1
            local chatFrame = _G.ChatFrame1
            chatFrame:ClearAllPoints()
            chatFrame:SetPoint("BOTTOMLEFT", _G.UIParent, "BOTTOMLEFT", 6, RealUI.GetChatYOffset(layout))
            chatFrame:SetUserPlaced(true)
            _G.FCF_SavePositionAndDimensions(chatFrame)

            local EMM = RealUI.EditModeManager
            if EMM and EMM.SetChatAnchor then
                EMM:BeginUserWrite()
                EMM:SetChatAnchor()
                EMM:EndUserWrite()
            end
        end,
    },
    {
        id = "encounterEvents",
        label = "Boss Abilities timeline clear of the HuD",
        desc = "RealUI's Edit Mode layouts placed the Boss Abilities timeline at the top centre, so it ran down through the HuD, and the Boss Warnings sat one slot too low. The timeline moves left of the HuD and the warnings back to the top. Your other Edit Mode positions are kept.",
        changed = "4.1.1",
        -- EditMode applies the saved layout at login (see the chat item).
        needsReload = true,
        available = function()
            local EMM, Templates = RealUI.EditModeManager, RealUI.EditModeTemplates
            return EMM and EMM.ResetSystemToTemplate and Templates
                and Templates.SYSTEM_ENCOUNTER_EVENTS
        end,
        isApplied = function()
            return RealUI.EditModeManager:IsSystemAtTemplate(RealUI.EditModeTemplates.SYSTEM_ENCOUNTER_EVENTS)
        end,
        apply = function()
            local EMM = RealUI.EditModeManager
            EMM:BeginUserWrite()
            EMM:ResetSystemToTemplate(RealUI.EditModeTemplates.SYSTEM_ENCOUNTER_EVENTS)
            EMM:EndUserWrite()
        end,
    },
}

-- The 4.3.0 round (spec layout-blueprint, X5 and X9; requirement 10.5). The
-- round shows itself only in a build that registers every id below, each as an
-- item with `round = ROUND_43`; a build missing one shows no round. An item
-- joins the round by carrying the field; it joins this list only when the
-- release needs it before the round may show.
local ROUND_43 = "4.3.0"
local ROUND_43_REQUIRED = {
    "auraPlacement",     -- aura-setup-review
    "groupFramesLinked", -- layout-blueprint
    "bossNearTarget",    -- layout-blueprint
    "hudTooltip",        -- hud-tooltip
    "editModeLayouts",   -- layout-blueprint
    "barGap",            -- layout-blueprint
}

local function IsRoundComplete()
    local registered = {}
    for _, item in ipairs(items) do
        if item.round == ROUND_43 then
            registered[item.id] = true
        end
    end
    for _, id in ipairs(ROUND_43_REQUIRED) do
        if not registered[id] then
            return false
        end
    end
    return true
end

--- The round's one gate: does the 4.3.0 round show now, for this character?
-- Yes when the character has finished the install wizard, the account has not
-- had the round (`db.global.newDefaultsRound43`), and this build registers
-- every required id. Everything else about the round reads this answer.
-- @return boolean
function NewDefaults:IsRoundDue()
    local db = RealUI.db
    local dbc, dbg = db and db.char, db and db.global
    if not (dbc and dbc.init and dbc.init.initialized and dbg) then
        return false
    end
    if dbg.newDefaultsRound43 then
        return false
    end
    return IsRoundComplete()
end

-- In an automatic showing an item is offered (pre-ticked when off-default, and
-- counted toward showing the dialog at all) only while its own once-gate is
-- open: the round's for a round item, the character's `shownNewDefaults40` for
-- the older ones. `/realui newdefaults` offers every item: true states always.
--
-- HT-D9 a: an `editModeItem = true` item changes the account's Edit Mode
-- layouts, which a character on per-character layouts does not use, so an
-- automatic showing never offers it there; `/realui newdefaults` still does.
local function UsesPerCharacterEditMode()
    local EMM = RealUI.EditModeManager
    return EMM and EMM.GetCurrentLayoutType and EMM:GetCurrentLayoutType() == 2 or false
end

local function IsOffered(item, auto, olderDue, roundDue)
    if not auto then
        return true
    end
    if item.editModeItem and UsesPerCharacterEditMode() then
        return false
    end
    if item.round == ROUND_43 then
        return roundDue
    end
    return olderDue
end

--- Review finding 3 (HT-D9 a, requirement 10.10): a character on per-character
--- Edit Mode layouts is not covered by the account's round for the Edit Mode
--- items, so its showing never marks the round had: the next character on the
--- account's own layouts gets the round, Edit Mode items included.
local function RoundWithheldHere()
    if not UsesPerCharacterEditMode() then
        return false
    end
    for _, item in ipairs(items) do
        if item.round == ROUND_43 and item.editModeItem then
            return true
        end
    end
    return false
end

--- Review finding 2: whether an automatic showing settled the round for the
--- account, from what Show reports. Yes when a round item was offered in a
--- dialog that showed, or when every round item was available and read
--- applied on this character. Not when the dialog stayed hidden with a round
--- item unavailable, unreadable or failing: the next character gets the round.
local function MarksRound(result)
    if not result or RoundWithheldHere() then
        return false
    end
    return result.roundOffered or result.roundSettled
end

--- An item's `available` or `isApplied`, called protected: an error goes to
--- the error handler and reads as "could not be read" (review finding 2), so
--- one broken item neither stops the dialog nor costs the account its round.
--- @return ok, the function's own returns
local function Protected(item, key)
    local ok, a, b = _G.pcall(item[key])
    if not ok then
        _G.geterrorhandler()(a)
        return false
    end
    return true, a, b
end

-- The item's description, with the scope line under an account-scope item
-- (requirement 10.6; the wizard's own label text, InstallUI and DisplayStage).
local function DescText(item)
    if item.installApply == "account" then
        return item.desc .. "\n|cff808080" .. RealUI.L["Install_ScopeAccount"] .. "|r"
    end
    return item.desc
end

local dialog

local function BuildDialog()
    dialog = _G.CreateFrame("Frame", "RealUINewDefaultsFrame", _G.UIParent)
    dialog:SetSize(420, 100) -- height set after rows are laid out
    dialog:SetPoint("CENTER", 0, 100)
    dialog:SetFrameStrata("DIALOG")
    dialog:EnableMouse(true)
    dialog:SetMovable(true)
    dialog:RegisterForDrag("LeftButton")
    dialog:SetScript("OnDragStart", dialog.StartMoving)
    dialog:SetScript("OnDragStop", dialog.StopMovingOrSizing)
    dialog:Hide()

    if _G.Aurora then
        _G.Aurora.Base.SetBackdrop(dialog, _G.Aurora.Color.black, 0.85)
    else
        local bg = dialog:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.9)
    end

    local title = dialog:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Large")
    title:SetPoint("TOPLEFT", 16, -14)
    title:SetText("|cff0099ffRealUI|r — new defaults available")
    dialog.title = title

    local body = dialog:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1")
    body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    body:SetPoint("RIGHT", dialog, -16, 0)
    body:SetJustifyH("LEFT")
    body:SetText("These defaults changed since 3.4.0, but your saved settings kept their old values. Tick what you want and press Apply — everything else stays exactly as you have it.")
    dialog.body = body

    dialog.rows = {}
    local anchor = body
    for index, item in ipairs(items) do
        local check = _G.CreateFrame("CheckButton", nil, dialog, "UICheckButtonTemplate")
        do -- B121 family: the skin exists, it was simply never called.
            local Skin = _G.Aurora and _G.Aurora.Skin
            if Skin and Skin.UICheckButtonTemplate then
                Skin.UICheckButtonTemplate(check)
            end
        end
        check:SetSize(24, 24)
        -- Rows 2+ anchor to the previous row's description, which is indented
        -- 28px from the checkbox column — compensate to keep the column flush.
        if index == 1 then
            check:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -12)
        else
            check:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", -28, -8)
        end

        local label = dialog:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1")
        label:SetPoint("LEFT", check, "RIGHT", 4, 0)
        label:SetPoint("RIGHT", dialog, -16, 0)
        label:SetJustifyH("LEFT")
        check.label = label

        local desc = dialog:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Small")
        desc:SetPoint("TOPLEFT", check, "BOTTOMLEFT", 28, 2)
        desc:SetPoint("RIGHT", dialog, -16, 0)
        desc:SetJustifyH("LEFT")
        desc:SetTextColor(0.7, 0.7, 0.7)
        check.desc = desc

        check.item = item
        dialog.rows[index] = check
        anchor = desc
    end

    --[[ Centred as a pair, and Aurora-skinned.

         The buttons used to hang off the last description's BOTTOMLEFT, which
         left them flush left under a centred dialog. Centring on that anchor
         directly would still be ~14px off, because the description column is
         inset 44px from the dialog's left edge but only 16px from its right.

         So the row spans the dialog (LEFT/RIGHT) and takes its Y from the last
         row (TOP) — the same mixed-point idiom `body`, `label` and `desc` above
         already use — and the buttons sit either side of its centre.

         The vertical chain anchor -> row -> apply -> hint has to stay intact:
         AdjustHeight sizes the dialog by measuring from its top to hint's
         bottom, so a break here silently collapses the dialog. ]]
    local row = _G.CreateFrame("Frame", nil, dialog)
    row:SetHeight(24)
    row:SetPoint("TOP", anchor, "BOTTOM", 0, -14)
    row:SetPoint("LEFT", dialog, "LEFT")
    row:SetPoint("RIGHT", dialog, "RIGHT")

    local apply = _G.CreateFrame("Button", nil, dialog, "UIPanelButtonTemplate")
    apply:SetSize(140, 24)
    apply:SetPoint("RIGHT", row, "CENTER", -5, 0)
    apply:SetText("Apply selected")
    apply:SetScript("OnClick", function()
        NewDefaults:ApplySelected()
    end)
    dialog.apply = apply

    local later = _G.CreateFrame("Button", nil, dialog, "UIPanelButtonTemplate")
    later:SetSize(140, 24)
    later:SetPoint("LEFT", row, "CENTER", 5, 0)
    later:SetText("Keep my settings")
    later:SetScript("OnClick", function()
        dialog:Hide()
    end)

    -- Same omission as B121 in the install wizard: the skins existed and were
    -- never called, so the one dialog that greets an upgrading user was the one
    -- window that did not look like RealUI.
    local Skin = _G.Aurora and _G.Aurora.Skin
    if Skin and Skin.UIPanelButtonTemplate then
        Skin.UIPanelButtonTemplate(apply)
        Skin.UIPanelButtonTemplate(later)
    end

    local hint = dialog:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Small")
    hint:SetPoint("TOPLEFT", apply, "BOTTOMLEFT", 0, -8)
    hint:SetTextColor(0.5, 0.5, 0.5)
    hint:SetText("Reopen anytime with /realui newdefaults")
    dialog.hint = hint
end

-- Wrapped description text makes row heights variable, so the dialog height
-- is measured off the laid-out content rather than computed up front.
local function AdjustHeight()
    if not (dialog and dialog:IsShown()) then return end
    local top, bottom = dialog:GetTop(), dialog.hint:GetBottom()
    if top and bottom then
        dialog:SetHeight((top - bottom) + 16)
    end
end

function NewDefaults:ApplySelected()
    local appliedLabels, needsReload = {}, false
    for _, check in ipairs(dialog.rows) do
        if check:IsShown() and check:GetChecked() then
            local ok, err = _G.pcall(check.item.apply)
            if ok then
                appliedLabels[#appliedLabels + 1] = check.item.label
                needsReload = needsReload or check.item.needsReload
            else
                debug("apply failed", check.item.id, err)
                _G.print("|cff0099ffRealUI|r: could not apply \"" .. check.item.label .. "\"")
            end
        end
    end
    dialog:Hide()

    if #appliedLabels > 0 then
        _G.print("|cff0099ffRealUI|r: applied " .. #appliedLabels .. " new default(s).")
        if needsReload then
            RealUI:ReloadUIDialog()
        end
    end
end

--- B126: apply the defaults the install wizard owns.
--
-- Finishing the wizard should leave the character on current defaults, so the
-- nudge that runs eight seconds later has nothing to offer. Items tagged
-- `installApply` are the ones no other install-path code reliably lands.
--
-- Called from InstallWizard:Complete, which is user-initiated and ends in a
-- reload — the same contract the rest of that function's writes use. Each apply
-- is pcall'd: a component that is loaded but not ready must not take the tail of
-- the wizard down with it.
--
-- X9 (task 9.5): an account-scope item applies on a first-time account only;
-- `Complete` passes the first-time state it captured before clearing the tag.
-- A first-time account also has the 4.3.0 round's defaults already (task 9.6),
-- so it sets the round's flag, but only in a build where the round is
-- complete: one missing an item has not given the account that item's default.
-- @param isFirstTimeAccount boolean  `db.global.tags.firsttime` as it was
--   when this wizard run began
-- @return number  how many items were applied
function NewDefaults:ApplyInstallDefaults(isFirstTimeAccount)
    local applied = 0
    for _, item in ipairs(items) do
        local scope = item.installApply
        local due = scope == true or (scope == "account" and isFirstTimeAccount)
        local okAvailable, available = false, nil
        if due then
            okAvailable, available = Protected(item, "available")
        end
        if okAvailable and available then
            local ok, err = _G.pcall(item.apply)
            if ok then
                applied = applied + 1
                debug("install-applied default", item.id)
            else
                debug("install-apply failed", item.id, err)
            end
        end
    end
    if isFirstTimeAccount and IsRoundComplete() and RealUI.db.global then
        RealUI.db.global.newDefaultsRound43 = true
        debug("4.3.0 round marked had: first-time account")
    end
    return applied
end

--- Show the popup. When `auto` is set, only detectably off-default items make
--- it worth interrupting; a fully up-to-date profile skips the popup entirely.
--- In an automatic showing `olderDue` and `roundDue` say whose once-gate is
--- open (see IsOffered); `/realui newdefaults` passes neither.
function NewDefaults:Show(auto, olderDue, roundDue)
    if not dialog then
        BuildDialog()
    end

    local anyDetectableOff = false
    -- What this showing did with the 4.3.0 round (MarksRound): a round item
    -- offered in a dialog that shows, or every round item available and
    -- applied here.
    local result = { roundOffered = false, roundSettled = true }
    for index, check in ipairs(dialog.rows) do
        local item = check.item
        local isRound = item.round == ROUND_43
        local ok, available, reason = Protected(item, "available")
        if not ok then
            available, reason = false, "could not be read"
        end
        if available then
            check:Show()
            -- Rows are reused across opens; one disabled last time (say, before
            -- a switch to Large HuD) must come back live.
            check:Enable()
            check.label:SetText(item.label .. " |cff808080(" .. item.changed .. ")|r")
            check.desc:SetText(DescText(item))

            -- B126: three states, not two. `isApplied` returns nil when it
            -- cannot read the current value (frame not positioned yet, secret
            -- coordinates), and an indeterminate item used to render as a
            -- ticked one — visually identical to "this is off-default, fix it".
            -- That is a false positive with consequences: the user applies a
            -- change they may not have needed, and a nudge that fires with one
            -- genuine item plus one unreadable one reads as two faults.
            -- Indeterminate items are now shown unticked and labelled as such.
            local _, applied = Protected(item, "isApplied") -- an error reads as nil: unreadable
            if applied == true then
                check:SetChecked(false)
                check.label:SetText(item.label .. " |cff00ff00(already applied)|r")
            elseif applied == false then
                -- Off-default. Offered (pre-ticked, counted) only while the
                -- item's once-gate is open; otherwise shown unticked.
                local offered = IsOffered(item, auto, olderDue, roundDue)
                check:SetChecked(offered)
                anyDetectableOff = anyDetectableOff or offered
                if isRound then
                    result.roundSettled = false
                    result.roundOffered = result.roundOffered or offered
                end
            else
                check:SetChecked(false)
                check.label:SetText(item.label
                    .. " |cff808080(can't tell — tick to apply anyway)|r")
                if isRound then result.roundSettled = false end
            end
        else
            if isRound then result.roundSettled = false end
            check:Show()
            check:SetChecked(false)
            check:Disable()
            check.label:SetText(item.label .. " |cff808080(" .. (reason or "component not loaded") .. ")|r")
            check.desc:SetText(DescText(item))
        end
    end

    if auto and not anyDetectableOff then
        debug("auto-show skipped: nothing detectably off-default")
        return result
    end

    dialog:Show()
    _G.C_Timer.After(0, AdjustHeight)
    return result
end

-- Auto-show after login has settled and only for characters that finished the
-- install wizard (fresh installs get the new defaults natively and are skipped
-- by the detectable-items guard anyway). Two once-gates: the older items once
-- per character (`shownNewDefaults40`, set when the gate is used, as before),
-- the 4.3.0 round once per account (IsRoundDue; its flag set afterwards, only
-- when MarksRound says this showing settled the round).
local eventFrame = _G.CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    _G.C_Timer.After(8, function()
        local dbc = RealUI.db and RealUI.db.char
        if not dbc or not dbc.init or not dbc.init.initialized then return end
        local olderDue = not dbc.shownNewDefaults40
        local roundDue = NewDefaults:IsRoundDue()
        if not (olderDue or roundDue) then return end
        dbc.shownNewDefaults40 = true
        local result = NewDefaults:Show(true, olderDue, roundDue)
        if roundDue and MarksRound(result) then
            RealUI.db.global.newDefaultsRound43 = true
            debug("4.3.0 round marked had")
        end
    end)
end)
