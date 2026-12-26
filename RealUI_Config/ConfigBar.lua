local _, private = ...

-- Lua Globals --
local next = _G.next
local tostring = _G.tostring

-- RealUI --
local RealUI = _G.RealUI
local L = RealUI.L
local round = RealUI.Round

local CombatFader = RealUI:GetModule("CombatFader")
local FramePoint = RealUI:GetModule("FramePoint")
-- The position sliders' ranges (HuD and bar Vertical, Anchor Width, boss
-- Horizontal and Vertical) are fractions of the screen in UIParent units:
-- the stored offsets are SetPoint offsets on UIParent children
-- (Positioners.lua). The physical pixel size (`RealUI.GetInterfaceSize`)
-- is twice that under HiDPI, and at 4K the sliders ran far past the screen
-- (B297). Read once, when the config first loads; a scale change takes a
-- reload, as before.
local uiWidth, uiHeight = _G.UIParent:GetWidth(), _G.UIParent:GetHeight()

local ValidateOffset = private.ValidateOffset
local LockNote = private.LockNote
local options = private.options
local debug = private.debug

-- Safe layout accessor: returns the current layout index, falling back to
-- the character DB value or 1 if RealUI.cLayout is nil/tainted.
local function safeLayout()
    return RealUI.cLayout or (RealUI.db and RealUI.db.char.layout.current) or 1
end

-- Anchor targets for FramePoint-managed HuD elements. Keys match
-- FramePoint.ANCHOR_FRAMES; "screen" means the legacy UIParent-relative
-- LibWindow position.
local ANCHOR_TO_VALUES = {
    screen = L["General_AnchorToScreen"],
    player = _G.PLAYER or "Player",
    target = _G.TARGET or "Target",
    focus  = _G.FOCUS or "Focus",
}
local ANCHOR_TO_ORDER = { "screen", "player", "target", "focus" }

-- Where the aura rows of the HuD unit frames are set since 4.3.0 (spec
-- aura-setup-review, task 4.6). That page says so when RealUI_Auras is off.
local AURAS_NOTE = L["UnitFrames_AurasElsewhere"]

-- Safe position accessor: returns the positions table for the current layout,
-- or nil if unavailable.
local function safePositions()
    local layout = safeLayout()
    return RealUI.db and RealUI.db.profile.positions[layout]
end

--- Write a HuD position key, honouring the "Link Layouts" toggle.
--
-- `positionsLink` used to be a ONE-SHOT copy performed at the moment the
-- toggle was ticked (see the linkLayout setter): every position slider
-- afterwards wrote only the layout you happened to be on, so the two layouts
-- silently drifted apart while the UI still claimed they were linked. A
-- beta 7 tester hit this from the healer side — with Link Layouts on, the
-- HuD Vertical slider moved the DPS/Tank HuD and left Healing behind.
--
-- Writing through to the other layout keeps the toggle's promise. It matches
-- the semantics the one-shot copy already established (a full DeepCopy of the
-- positions table, i.e. the layouts are meant to be identical while linked).
--- The other layout's positions table, in the PROFILE that layout runs under.
--
-- The layouts do not share a profile (layout 1 → "RealUI", layout 2 →
-- "RealUI-Healing") while `positions` lives on the profile, so mirroring only
-- inside `db.profile.positions` writes into a table the other layout NEVER
-- reads. LayoutManager owns the mapping and the store; see the full note on
-- `GetLayoutPositionsStore`.
local function otherLayoutPositions(otherLayout)
    local LayoutManager = RealUI.LayoutManager
    if not (LayoutManager and LayoutManager.GetLayoutPositionsStore) then return end
    return LayoutManager:GetLayoutPositionsStore(otherLayout)
end

local function writePosition(key, value)
    local db = RealUI.db
    if not db then return end

    local layout = safeLayout()
    local positions = db.profile.positions
    if not positions then return end

    -- CREATE the layout table if it is absent rather than skipping the write.
    -- These tables are populated lazily and are routinely sparse — the whole
    -- B79/B80 family came from code that quietly did nothing when a position
    -- entry was missing. Guarding with `if positions[n] then` meant the mirror
    -- silently no-opped whenever the OTHER layout had never been written to,
    -- which is exactly the case where linking matters most.
    positions[layout] = positions[layout] or {}
    -- layout-blueprint 14 (LB-D19, review finding 1): ActionBarsY goes through
    -- core's one writer, which marks a value written into a store that held
    -- none (it was moved from the 4.3.0 default) and otherwise keeps the
    -- store's marker state.
    local HP = RealUI.HuDPositioning
    local barWriter = key == "ActionBarsY" and HP and HP.WriteActionBarsY and HP.BAR_Y_MARKER
    if barWriter then
        HP:WriteActionBarsY(positions[layout], value)
    else
        positions[layout][key] = value
    end

    if db.global.positionsLink then
        local other = layout == 1 and 2 or 1

        --[[ B104: link the RESULT, not the raw number.

             Several keys are read as an offset from a PER-LAYOUT baseline in
             `RealUI.defaultPositions`, not as an absolute. `ActionBarsY` is
             the clearest: `RealUI_ActionBars/Integration.lua` computes
             `sliderDelta = abY - defaultPositions[cLayout].ActionBarsY`, and
             the two baselines ship 46px apart (−161.5 DPS, −115.5 Healing).
             Copying the number verbatim therefore produces two different
             offsets — reported as the same setting sitting over the Infobar on
             DPS and under it on Healing, with bars 2 and 3 across it.

             So translate through the baselines: keep the offset from baseline
             identical, which is what "these layouts are linked" means to
             someone looking at the screen. Keys whose baselines match — HuDY
             among them — are unaffected and still copy verbatim, so B86's
             verified behaviour is unchanged.

             Same lesson as B89, one level down: linking has to carry the
             transform, and where the transform cannot be shared it has to be
             compensated for. ]]
        local otherValue = value
        local defaults = RealUI.defaultPositions
        local baseHere = defaults and defaults[layout] and defaults[layout][key]
        local baseThere = defaults and defaults[other] and defaults[other][key]

        --[[ layout-blueprint 14 (LB-D19): ActionBarsY is measured against the
             default its store's marker names (HuDPositioning.BAR_Y_MARKER): the
             4.3.0 default when marked, the 4.2.x one otherwise. The copy takes
             the source store's marker, so both layouts are measured the same
             way, and it is translated through those baselines: equal when
             marked, the two 4.2.x defaults otherwise, as 4.2.8 translated.
             The marker is read after the write above, so a value written into
             an empty store goes across marked. ]]
        local barMarker = barWriter and HP.GetActionBarsYState and HP.BAR_Y_MARKER
        local marked
        if barMarker then
            marked = positions[layout][barMarker] == true
            local _, _, oldHere, newHere = HP:GetActionBarsYState(layout, positions[layout])
            local _, _, oldThere, newThere = HP:GetActionBarsYState(other, nil)
            if oldHere and oldThere then
                baseHere = marked and newHere or oldHere
                baseThere = marked and newThere or oldThere
            end
        end
        if baseHere and baseThere and baseHere ~= baseThere then
            otherValue = value + (baseThere - baseHere)
        end

        positions[other] = positions[other] or {}
        if barMarker then
            HP:WriteActionBarsY(positions[other], otherValue, marked)
        else
            positions[other][key] = otherValue
        end

        -- ...and into the profile that layout runs under, which is the copy it
        -- will actually read.
        local otherProfile = otherLayoutPositions(other)
        if otherProfile then
            if barMarker then
                HP:WriteActionBarsY(otherProfile, otherValue, marked)
            else
                otherProfile[key] = otherValue
            end
        end
    end
end


-- The pages around the character. Each is a top-level group of the one options
-- table; its place in the tree and its icon on the bar are in Config.lua, `pages`.
local optArgs = options.RealUI.args

-- The Action Bars page's "Layout" tab, set below and mounted with the page.
local actionBarsLayout


do -- HuD (key "other", its name until 4.3.3)
    debug("HuD Other")
    local MODNAME = "ActionBars"
    local ActionBars = RealUI:GetModule(MODNAME)
    optArgs.other = {
        name = L["Pages_HuD"],
        type = "group",
        childGroups = "tab",
        args = {
            general = {
                name = _G.GENERAL,
                type = "group",
                order = 10,
                args = {
                    layout = {
                        name = L["Layout_Layout"],
                        desc = L["Scope_ControlCharacter"] .. "\n\n" .. L["Install_WizardMayReset"],
                        type = "select",
                        values = function()
                            return {
                                L["Layout_DPSTank"],
                                L["Layout_Healing"],
                            }
                        end,
                        get = function(info)
                            return RealUI.db.char.layout.current
                        end,
                        set = function(info, value)
                            RealUI.LayoutManager:SetLayout(value)
                        end,
                        order = 10,
                    },
                    -- B60: which EditMode layout each role activates. RealUI
                    -- re-asserts the role's layout on reload and spec swaps
                    -- (WoW 12's per-spec EditMode tracking resets to a preset
                    -- otherwise); these pickers let that re-assert target a
                    -- user-made layout instead of always forcing RealUI's own.
                    editModeDpsTank = {
                        name = L["HuD_EditModeDPSTank"],
                        desc = L["HuD_EditModeDPSTankDesc"] .. "\n\n" .. L["Scope_ControlCharacter"],
                        type = "select",
                        values = function()
                            return RealUI.EditModeManager:GetSavedLayoutNames()
                        end,
                        get = function()
                            return RealUI.EditModeManager:GetConfiguredLayoutName("dpstank")
                        end,
                        set = function(info, value)
                            RealUI.EditModeManager:SetRoleLayout("dpstank", value)
                        end,
                        order = 12,
                    },
                    editModeHealing = {
                        name = L["HuD_EditModeHealing"],
                        desc = L["HuD_EditModeHealingDesc"] .. "\n\n" .. L["Scope_ControlCharacter"],
                        type = "select",
                        values = function()
                            return RealUI.EditModeManager:GetSavedLayoutNames()
                        end,
                        get = function()
                            return RealUI.EditModeManager:GetConfiguredLayoutName("healing")
                        end,
                        set = function(info, value)
                            RealUI.EditModeManager:SetRoleLayout("healing", value)
                        end,
                        order = 14,
                    },
                    linkLayout = {
                        name = L["Layout_Link"],
                        desc = L["Layout_LinkDesc"],
                        type = "toggle",
                        get = function() return RealUI.db.global.positionsLink end,
                        set = function(info, value)
                            RealUI.cLayout = RealUI.db.char.layout.current
                            RealUI.ncLayout = RealUI.cLayout == 1 and 2 or 1

                            -- Seeding the other layout (and the profile it
                            -- actually reads) lives in LayoutManager, shared
                            -- with the install wizard's Link Layouts option.
                            RealUI.LayoutManager:SetPositionsLink(value)
                        end,
                        order = 20,
                    },
                    useLarge = {
                        name = L["HuD_UseLarge"],
                        desc = L["HuD_UseLargeDesc"]
                            .. "\n\n" .. L["Install_WizardMayReset"],
                        type = "toggle",
                        get = function() return RealUI.db.profile.settings.hudSize ~= 1 end, -- a stored 3 draws as 2
                        set = function(info, value)
                            RealUI.LayoutManager:SetHuDSize(value and 2 or 1)
                        end,
                        order = 30,
                    },
                    hudVert = {
                        name = L["HuD_Vertical"],
                        desc = L["HuD_VerticalDesc"],
                        type = "range",
                        width = "full",
                        min = -round(uiHeight * 0.3),
                        max = round(uiHeight * 0.3),
                        step = 1,
                        bigStep = 4,
                        order = 40,
                        get = function(info)
                            local pos = safePositions()
                            return pos and pos["HuDY"] or 0
                        end,
                        set = function(info, value)
                            local pos = safePositions()
                            if not pos then return end

                            local previous = pos["HuDY"] or 0
                            writePosition("HuDY", value)
                            RealUI:UpdatePositioners()

                            -- Elements the user has dragged are anchored to
                            -- UIParent, not to a positioner, so UpdatePositioners
                            -- alone moves nothing for them — the slider looked
                            -- dead in whichever profile carried saved drag
                            -- positions. Move them by the same delta.
                            local delta = value - previous
                            if delta ~= 0 then
                                FramePoint:ShiftScreenAnchored(0, delta)
                            end
                        end,
                    },
                    hudHoriz = {
                        name = L["HuD_Horizontal"],
                        desc = L["HuD_HorizontalDesc"],
                        type = "range",
                        width = "full",
                        min = -round(uiWidth * 0.3),
                        max = round(uiWidth * 0.3),
                        step = 1,
                        bigStep = 4,
                        order = 40.5,
                        get = function(info)
                            local pos = safePositions()
                            return pos and pos["HuDX"] or 0
                        end,
                        -- As Vertical above, frames dragged by hand included.
                        set = function(info, value)
                            local pos = safePositions()
                            if not pos then return end

                            local previous = pos["HuDX"] or 0
                            writePosition("HuDX", value)
                            RealUI:UpdatePositioners()
                            FramePoint:ShiftScreenAnchored(value - previous, 0)
                        end,
                    },
                    -- The tester's own ask: nothing on this panel said what
                    -- "Link Layouts" covers, so a per-spec Vertical difference
                    -- read as a bug in the toggle rather than as data it had
                    -- never been given a chance to copy.
                    hudVertNote = {
                        name = L["Layout_LinkNote"],
                        type = "description",
                        fontSize = "medium",
                        order = 41,
                    },
                    -- B93: dragging an element detaches it from the positioners
                    -- for good, and after that these sliders cannot place it.
                    -- Without a way back, a profile that has ever been hand-
                    -- positioned can never be made to match another one.
                    reattach = {
                        name = L["HuD_Reattach"],
                        desc = L["HuD_ReattachDesc"],
                        type = "execute",
                        confirm = true,
                        confirmText = L["HuD_ReattachConfirm"],
                        order = 42,
                        func = function()
                            local count = FramePoint:ReattachToPositioners()
                            _G.print(L["HuD_ReattachDone"]:format(count))
                        end,
                    },
                    undoReattach = {
                        name = L["HuD_ReattachUndo"],
                        desc = L["HuD_ReattachUndoDesc"],
                        type = "execute",
                        order = 43,
                        hidden = function()
                            return FramePoint:GetReattachUndoCount() == 0
                        end,
                        func = function()
                            local count = FramePoint:UndoReattach()
                            _G.print(L["HuD_ReattachUndone"]:format(count))
                        end,
                    }
                }
            },
            spellalert = {
                name = _G.COMBAT_TEXT_SHOW_REACTIVES_TEXT,
                desc = L["Misc_SpellAlertsDesc"],
                type = "group",
                args = {
                    enabled = RealUI.NeedsReload({
                        name = L["General_Enabled"],
                        desc = L["General_EnabledDesc"]:format(_G.COMBAT_TEXT_SHOW_REACTIVES_TEXT),
                        type = "toggle",
                        get = function() return RealUI:GetModuleEnabled("SpellAlerts") end,
                        set = function(info, value)
                            RealUI:SetModuleEnabled("SpellAlerts", value)
                        end,
                        order = 30,
                    }),
                    scaleLocked = LockNote(35, L["General_LockedBy"]:format(L["General_Enabled"]), function()
                        return not RealUI:GetModuleEnabled("SpellAlerts")
                    end),
                    -- B13: spell alerts are statically centered on the character;
                    -- the only settings are on/off and scale (the old Width slider
                    -- wrote the retired SpellAlertWidth position key).
                    scale = {
                        name = L["General_Scale"],
                        desc = L["Misc_SpellAlertsScaleDesc"],
                        type = "range",
                        width = "full",
                        min = 0.5,
                        max = 2,
                        step = 0.05,
                        isPercent = true,
                        order = 40,
                        disabled = function() return not RealUI:GetModuleEnabled("SpellAlerts") end,
                        get = function(info)
                            local SpellAlerts = RealUI:GetModule("SpellAlerts")
                            return (SpellAlerts.db and SpellAlerts.db.profile.scale) or 1
                        end,
                        set = function(info, value)
                            local SpellAlerts = RealUI:GetModule("SpellAlerts")
                            if SpellAlerts.db then
                                SpellAlerts.db.profile.scale = value
                            end
                            SpellAlerts:UpdatePosition()
                        end,
                    }
                }
            },
        }
    }

    -- The first tab of the Action Bars page (SP-D5): how the HuD layout stacks
    -- the bars, saved with RealUI's core settings and not with the bars addon.
    actionBarsLayout = {
        name = L["Layout_Layout"],
        desc = L["ActionBars_ActionBarsDesc"],
        type = "group",
        order = 0.9, -- before Bar 1; the page's own controls stand above the tabs
        args = {
            showDoodads = {
                name = L["ActionBars_ShowDoodads"],
                desc = L["ActionBars_ShowDoodadsDesc"],
                type = "toggle",
                get = function() return ActionBars.db.profile.showDoodads end,
                set = function(info, value)
                    ActionBars.db.profile.showDoodads = value
                    ActionBars:RefreshDoodads()
                end,
                order = 20,
            },
            enableNagaBar = {
                -- B151 follow-up: bars 7 and 8 exist since B369 (4.3.1), so the
                -- toggle names its bar and points at the other two; bar 6's
                -- automatic spot is right of the centre bars (Integration.lua
                -- PlaceNagaBar), not the bottom centre.
                name = L["ActionBars_NagaBar"],
                desc = L["ActionBars_NagaBarDesc"],
                type = "toggle",
                width = "full",
                -- The one switch for bar 6 (SP-D10): it shows bar 6 itself, and
                -- ToggleNagaBar writes it on every layout.
                get = function() return RealUI.InstallWizard:GetNagaBarState() end,
                set = function(info, value)
                    ActionBars:ToggleNagaBar(value)
                end,
                order = 25,
            },
            header = {
                name = L["General_Position"],
                type = "header",
                order = 39,
            },
            position = {
                name = "",
                type = "group",
                inline = true,
                args = {
                    -- B239 (actionbars-free-placement): who places bars
                    -- 1-5. Everything below goes through public methods
                    -- of the RealUI_ActionBars addon object, never its
                    -- database. The three dead "Move Stance Bar / Pet Bar
                    -- / Extra Action Button" toggles that sat here were
                    -- removed (AF-D12): nothing read `moveBars` since
                    -- Bartender4 support went. Stored values are left.
                    -- Orders 10-14 sit before Center (20): AceConfigDialog
                    -- sorts negative orders AFTER every positive one, which
                    -- is why Vertical (-1) and its note (-0.5) come last.
                    barPlacement = {
                        name = L["ActionBars_BarPlacement"],
                        desc = L["ActionBars_BarPlacementDesc"],
                        type = "select",
                        values = function()
                            return {
                                layout = L["ActionBars_PlacementLayout"],
                                free = L["ActionBars_PlacementFree"],
                            }
                        end,
                        sorting = { "layout", "free" },
                        disabled = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            return not (rab and rab:IsEnabled() and rab.SetPlacement)
                        end,
                        get = function(info)
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            return rab and rab.GetPlacement and rab:GetPlacement() or "layout"
                        end,
                        set = function(info, value)
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            if rab and rab.SetPlacement then
                                rab:SetPlacement(value)
                            end
                        end,
                        order = 10,
                    },
                    barPlacementLocked = LockNote(10.5, L["ActionBars_BarsOff"], function()
                        local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                        return not (rab and rab:IsEnabled() and rab.SetPlacement)
                    end),
                    -- Shown in Free only: how bars are moved, and why
                    -- the four layout controls below are disabled.
                    freeNote = {
                        arg = "lock",
                        name = function()
                            return L["ActionBars_FreeNote"] .. "\n\n" .. L["ActionBars_FreeLayoutNote"]
                        end,
                        type = "description",
                        fontSize = "medium",
                        hidden = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            return not (rab and rab.GetPlacement and rab:GetPlacement() == "free")
                        end,
                        order = 11,
                    },
                    -- Shown while the bars scope link is off: then one
                    -- bars profile serves both layouts.
                    sharedNote = {
                        name = L["ActionBars_PlacementShared"],
                        type = "description",
                        fontSize = "medium",
                        hidden = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            if not (rab and rab.GetOtherLayoutProfile) then return true end
                            local _, reason = rab:GetOtherLayoutProfile()
                            return reason ~= "shared"
                        end,
                        order = 12,
                    },
                    resetPositions = {
                        name = L["ActionBars_ResetPositions"],
                        desc = L["ActionBars_ResetPositionsDesc"],
                        type = "execute",
                        confirm = function() return L["ActionBars_ResetPositionsConfirm"] end,
                        disabled = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            return not (rab and rab:IsEnabled() and rab.GetPlacement and rab:GetPlacement() == "free")
                        end,
                        func = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            if rab and rab.ResetFreePositions then
                                rab:ResetFreePositions()
                            end
                        end,
                        order = 13,
                    },
                    -- AF-D3: a one-shot copy into the other layout's
                    -- bars profile; no live mirroring. Hidden while the
                    -- scope link is off (no other profile to copy to).
                    copyPositions = {
                        name = function()
                            local other = (safeLayout() == 2) and L["Layout_DPSTank"] or L["Layout_Healing"]
                            return L["ActionBars_CopyPositions"]:format(other)
                        end,
                        desc = function()
                            local other = (safeLayout() == 2) and L["Layout_DPSTank"] or L["Layout_Healing"]
                            return L["ActionBars_CopyPositionsDesc"]:format(other)
                        end,
                        type = "execute",
                        confirm = function()
                            local other = (safeLayout() == 2) and L["Layout_DPSTank"] or L["Layout_Healing"]
                            return L["ActionBars_CopyPositionsConfirm"]:format(other)
                        end,
                        hidden = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            return not (rab and rab.GetOtherLayoutProfile and rab:GetOtherLayoutProfile())
                        end,
                        disabled = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            return not (rab and rab:IsEnabled() and rab.GetPlacement and rab:GetPlacement() == "free")
                        end,
                        func = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            if rab and rab.CopyFreePositionsTo then
                                rab:CopyFreePositionsTo(rab:GetOtherLayoutProfile())
                            end
                        end,
                        order = 14,
                    },
                    positionsLocked = LockNote(14.5, L["ActionBars_FreeOnly"], function()
                        local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                        return rab and rab:IsEnabled() and rab.GetPlacement and rab:GetPlacement() ~= "free"
                    end),
                    -- SP-D8: what these write, next to the wizard's.
                    layoutNote = {
                        name = function()
                            local layout = (safeLayout() == 2) and L["Layout_Healing"] or L["Layout_DPSTank"]
                            return L["ActionBars_ArrangementScope"]:format(layout)
                        end,
                        type = "description",
                        fontSize = "medium",
                        order = 19,
                    },
                    center = {
                        name = L["ActionBars_Center"],
                        desc = L["ActionBars_CenterDesc"],
                        type = "select",
                        disabled = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            return rab and rab.GetPlacement and rab:GetPlacement() == "free" or false
                        end,
                        values = function()
                            return {
                                L["ActionBars_CenterOption"]:format(0, 3),
                                L["ActionBars_CenterOption"]:format(1, 2),
                                L["ActionBars_CenterOption"]:format(2, 1),
                                L["ActionBars_CenterOption"]:format(3, 0),
                            }
                        end,
                        get = function(info)
                            return ActionBars.db.profile[safeLayout()].centerPositions
                        end,
                        set = function(info, value)
                            ActionBars:SetArrangement({ centerPositions = value })
                        end,
                        order = 20,
                    },
                    side = {
                        name = L["ActionBars_Sides"],
                        desc = L["ActionBars_SidesDesc"],
                        type = "select",
                        disabled = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            return rab and rab.GetPlacement and rab:GetPlacement() == "free" or false
                        end,
                        values = function()
                            return {
                                L["ActionBars_SidesOption"]:format(0, 2),
                                L["ActionBars_SidesOption"]:format(1, 1),
                                L["ActionBars_SidesOption"]:format(2, 0),
                            }
                        end,
                        get = function(info)
                            return ActionBars.db.profile[safeLayout()].sidePositions
                        end,
                        set = function(info, value)
                            ActionBars:SetArrangement({ sidePositions = value })
                        end,
                        order = 30,
                    },
                    reverseOrder = {
                        name = L["ActionBars_ReverseOrder"],
                        desc = L["ActionBars_ReverseOrderDesc"],
                        type = "toggle",
                        disabled = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            return rab and rab.GetPlacement and rab:GetPlacement() == "free" or false
                        end,
                        get = function(info)
                            return ActionBars.db.profile[safeLayout()].reverseCenterOrder
                        end,
                        set = function(info, value)
                            ActionBars:SetArrangement({ reverseCenterOrder = value })
                        end,
                        order = 35,
                    },
                    vertical = {
                        name = L["ActionBars_TopVertical"],
                        desc = L["HuD_VerticalActionBarDesc"],
                        type = "range",
                        disabled = function()
                            local rab = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
                            return rab and rab.GetPlacement and rab:GetPlacement() == "free" or false
                        end,
                        width = "full",
                        min = -round(uiHeight * 0.3), max = round(uiHeight * 0.3),
                        step = 1, bigStep = 4,
                        order = -1,
                        get = function(info)
                            local pos = safePositions()
                            if pos and pos["ActionBarsY"] then
                                return pos["ActionBarsY"]
                            end
                            -- The fallback used to be a hard-coded
                            -- -161.5 — layout 1's baseline, shown on
                            -- layout 2 as well, where the baseline is
                            -- -115.5 (B104). Read the layout's own.
                            local layout = safeLayout()
                            local defaults = RealUI.defaultPositions
                            local base = defaults and defaults[layout]
                            return (base and base.ActionBarsY) or -138.0
                        end,
                        set = function(info, value)
                            local pos = safePositions()
                            if pos then
                                writePosition("ActionBarsY", value)
                                ActionBars:ApplyABSettings()
                                RealUI:UpdatePositioners()
                            end
                        end,
                    },
                    -- B104: this slider goes through `writePosition`,
                    -- so "Link Layouts" governs it — but that toggle
                    -- lives on the HuD page and nothing here said so.
                    -- Reported as "the vertical for actionbar is shared
                    -- between the two even tho there is no linked
                    -- option there".
                    --
                    -- Shown only while linking is ON, so it reports the
                    -- state the user is actually in rather than
                    -- describing a feature they may not be using. The
                    -- panel stays clean for everyone else.
                    verticalNote = {
                        name = L["Layout_LinkNoteBars"],
                        type = "description",
                        fontSize = "medium",
                        order = -0.5,
                        hidden = function()
                            local db = RealUI.db
                            return not (db and db.global and db.global.positionsLink)
                        end,
                    }
                }
            }
        }
    }
end
do -- UnitFrames
    debug("HuD UnitFrames")
    local MODNAME = "UnitFrames"
    local UnitFrames = RealUI:GetModule(MODNAME)

    --[[ layout-blueprint 5.8, LB-D22 a (owner, 2026-11-23): the "Raid and
         party position" select and "Reset position" apply at once, with no
         reload prompt (Requirement 4.8), through Groups/Raid.lua's
         UpdateGroupAnchors, the path every layout switch takes. In combat the
         change is queued and applied when combat ends, with one chat line. ]]
    local function ApplyGroupPosition(apply)
        apply()
        if _G.InCombatLockdown() then
            _G.print(L["UnitFrames_GroupPositionCombat"])
        end
    end
    local function GroupsOff()
        return _G.Grid2 ~= nil or UnitFrames.db.profile.units.raid.enabled == false
    end

    -- 5.9: the band-too-small note follows the bars; redraw the panel when a
    -- bar layout is applied (out of combat, contract Requirement 11.1).
    do
        local watcher = {}
        _G.LibStub("AceEvent-3.0"):Embed(watcher)
        watcher:RegisterMessage("REALUI_ACTIONBARS_LAYOUT_CHANGED", function()
            _G.LibStub("AceConfigRegistry-3.0"):NotifyChange("RealUI")
        end)
    end

    local pageOff = L["General_LockedByPage"]:format(_G.UNITFRAME_LABEL)
    optArgs.unitframes = {
        name = _G.UNITFRAME_LABEL,
        type = "group",
        childGroups = "tab",
        args = {
            enable = RealUI.NeedsReload({
                name = L["General_Enabled"],
                desc = L["General_EnabledDesc"]:format("RealUI ".._G.UNITFRAME_LABEL),
                type = "toggle",
                order = 1,
                get = function(info) return RealUI:GetModuleEnabled(MODNAME) end,
                set = function(info, value)
                    RealUI:SetModuleEnabled("UnitFrames", value)
                end,
            }),
            pageLocked = LockNote(2, pageOff, function() return not RealUI:GetModuleEnabled(MODNAME) end),
            general = {
                name = _G.GENERAL,
                desc = pageOff,
                type = "group",
                disabled = function() return not(RealUI:GetModuleEnabled(MODNAME)) end,
                order = 10,
                args = {
                    classColor = {
                        name = L["Appearance_ClassColorHealth"],
                        type = "toggle",
                        get = function() return UnitFrames.db.profile.overlay.classColor end,
                        set = function(info, value)
                            UnitFrames.db.profile.overlay.classColor = value
                            UnitFrames:RefreshUnits("ClassColorBars")
                        end,
                        order = 10,
                    },
                    classColorNames = {
                        name = L["Appearance_ClassColorNames"],
                        type = "toggle",
                        get = function() return UnitFrames.db.profile.overlay.classColorNames end,
                        set = function(info, value)
                            UnitFrames.db.profile.overlay.classColorNames = value
                            UnitFrames:RefreshNameTags()
                        end,
                        order = 15,
                    },
                    statusText = {
                        name = _G.STATUS_TEXT,
                        desc = _G.OPTION_TOOLTIP_STATUS_TEXT_DISPLAY,
                        type = "select",
                        values = function()
                            return {
                                both = _G.STATUS_TEXT_BOTH,
                                perc = _G.STATUS_TEXT_PERCENT,
                                value = _G.STATUS_TEXT_VALUE,
                            }
                        end,
                        get = function(info)
                            return UnitFrames.db.profile.misc.statusText
                        end,
                        set = function(info, value)
                            UnitFrames.db.profile.misc.statusText = value
                            UnitFrames:RefreshUnits("StatusText")
                        end,
                        order = 30,
                    },
                    statusTextOutline = {
                        name = L["UnitFrames_StatusTextOutline"],
                        desc = L["UnitFrames_StatusTextOutlineDesc"],
                        type = "select",
                        values = function()
                            return {
                                shadow = L["UnitFrames_StatusTextOutline_Shadow"],
                                outline = L["UnitFrames_StatusTextOutline_Outline"],
                                thick = L["UnitFrames_StatusTextOutline_Thick"],
                            }
                        end,
                        get = function()
                            return UnitFrames.db.profile.misc.statusTextOutline or "outline"
                        end,
                        set = function(_, value)
                            UnitFrames.db.profile.misc.statusTextOutline = value
                            UnitFrames:RefreshUnits("StatusTextOutline")
                        end,
                        order = 31,
                    },
                    -- Both are read when a frame is made.
                    focusClick = RealUI.NeedsReload({
                        name = L["UnitFrames_SetFocus"],
                        desc = L["UnitFrames_SetFocusDesc"],
                        type = "toggle",
                        get = function() return UnitFrames.db.profile.misc.focusclick end,
                        set = function(info, value)
                            UnitFrames.db.profile.misc.focusclick = value
                        end,
                        order = 40,
                    }),
                    focusKeyLocked = LockNote(41.5, L["General_LockedBy"]:format(L["UnitFrames_SetFocus"]), function()
                        return not UnitFrames.db.profile.misc.focusclick
                    end),
                    focusKey = RealUI.NeedsReload({
                        name = L["UnitFrames_ModifierKey"],
                        desc = L["General_LockedBy"]:format(L["UnitFrames_SetFocus"]),
                        type = "select",
                        values = function()
                            return {
                                shift = _G.SHIFT_KEY_TEXT,
                                ctrl = _G.CTRL_KEY_TEXT,
                                alt = _G.ALT_KEY_TEXT,
                            }
                        end,
                        disabled = function() return not UnitFrames.db.profile.misc.focusclick end,
                        get = function(info)
                            return UnitFrames.db.profile.misc.focuskey
                        end,
                        set = function(info, value)
                            UnitFrames.db.profile.misc.focuskey = value
                        end,
                        order = 41,
                    }),
                    showPrediction = {
                        name = L["UnitFrames_HealthPrediction"],
                        desc = L["UnitFrames_HealthPredictionDesc"],
                        type = "toggle",
                        get = function() return UnitFrames.db.profile.misc.showPrediction end,
                        set = function(_, value)
                            UnitFrames.db.profile.misc.showPrediction = value
                            UnitFrames:RefreshUnits("HealthPrediction")
                        end,
                        order = 42,
                    },
                    -- The "Private Auras" toggle moved to the Auras page in 4.3.0
                    -- (aura-setup-review 6.1, AS-D12 a), now its All rows tab.
                    -- Health Bar Colors
                    healthBarHeader = {
                        name = L["UnitFrames_HealthBarColors"],
                        type = "header",
                        hidden = function() return not UnitFrames.db.profile.misc.alternativeBarStyle end,
                        order = 50,
                    },
                    foregroundColor = {
                        name = L["UnitFrames_ForegroundColor"],
                        type = "color",
                        hasAlpha = false,
                        hidden = function() return not UnitFrames.db.profile.misc.alternativeBarStyle end,
                        order = 51,
                        get = function()
                            local db = UnitFrames.db.profile
                            local c = db.units.player.healthBar.foreground
                            return c[1], c[2], c[3]
                        end,
                        set = function(_, r, g, b)
                            local db = UnitFrames.db.profile
                            for _, unitKey in next, {"player", "target", "boss"} do
                                if db.units[unitKey] and db.units[unitKey].healthBar then
                                    db.units[unitKey].healthBar.foreground = {r, g, b}
                                end
                            end
                            UnitFrames:RefreshUnits("HealthBarColors")
                        end,
                    },
                    foregroundOpacity = {
                        name = L["UnitFrames_ForegroundOpacity"],
                        type = "range",
                        min = 0, max = 1, step = 0.05,
                        isPercent = true,
                        hidden = function() return not UnitFrames.db.profile.misc.alternativeBarStyle end,
                        order = 52,
                        get = function()
                            return UnitFrames.db.profile.units.player.healthBar.foregroundOpacity
                        end,
                        set = function(_, val)
                            local db = UnitFrames.db.profile
                            for _, unitKey in next, {"player", "target", "boss"} do
                                if db.units[unitKey] and db.units[unitKey].healthBar then
                                    db.units[unitKey].healthBar.foregroundOpacity = val
                                end
                            end
                            UnitFrames:RefreshUnits("HealthBarColors")
                        end,
                    },
                    backgroundColor = {
                        name = L["UnitFrames_BackgroundColor"],
                        type = "color",
                        hasAlpha = false,
                        hidden = function() return not UnitFrames.db.profile.misc.alternativeBarStyle end,
                        order = 53,
                        get = function()
                            local c = UnitFrames.db.profile.units.player.healthBar.background
                            return c[1], c[2], c[3]
                        end,
                        set = function(_, r, g, b)
                            local db = UnitFrames.db.profile
                            for _, unitKey in next, {"player", "target", "boss"} do
                                if db.units[unitKey] and db.units[unitKey].healthBar then
                                    db.units[unitKey].healthBar.background = {r, g, b}
                                end
                            end
                            UnitFrames:RefreshUnits("HealthBarColors")
                        end,
                    },
                    backgroundOpacity = {
                        name = L["UnitFrames_BackgroundOpacity"],
                        type = "range",
                        min = 0, max = 1, step = 0.05,
                        isPercent = true,
                        hidden = function() return not UnitFrames.db.profile.misc.alternativeBarStyle end,
                        order = 54,
                        get = function()
                            return UnitFrames.db.profile.units.player.healthBar.backgroundOpacity
                        end,
                        set = function(_, val)
                            local db = UnitFrames.db.profile
                            for _, unitKey in next, {"player", "target", "boss"} do
                                if db.units[unitKey] and db.units[unitKey].healthBar then
                                    db.units[unitKey].healthBar.backgroundOpacity = val
                                end
                            end
                            UnitFrames:RefreshUnits("HealthBarColors")
                        end,
                    },
                    colorForegroundByClass = {
                        name = L["UnitFrames_ClassColorForeground"],
                        type = "toggle",
                        hidden = function() return not UnitFrames.db.profile.misc.alternativeBarStyle end,
                        order = 55,
                        get = function()
                            return UnitFrames.db.profile.units.player.healthBar.colorForegroundByClass
                        end,
                        set = function(_, val)
                            local db = UnitFrames.db.profile
                            for _, unitKey in next, {"player", "target", "boss"} do
                                if db.units[unitKey] and db.units[unitKey].healthBar then
                                    db.units[unitKey].healthBar.colorForegroundByClass = val
                                end
                            end
                            UnitFrames:RefreshUnits("HealthBarColors")
                        end,
                    },
                    colorBackgroundByClass = {
                        name = L["UnitFrames_ClassColorBackground"],
                        type = "toggle",
                        hidden = function() return not UnitFrames.db.profile.misc.alternativeBarStyle end,
                        order = 56,
                        get = function()
                            return UnitFrames.db.profile.units.player.healthBar.colorBackgroundByClass
                        end,
                        set = function(_, val)
                            local db = UnitFrames.db.profile
                            for _, unitKey in next, {"player", "target", "boss"} do
                                if db.units[unitKey] and db.units[unitKey].healthBar then
                                    db.units[unitKey].healthBar.colorBackgroundByClass = val
                                end
                            end
                            UnitFrames:RefreshUnits("HealthBarColors")
                        end,
                    },
                    -- Text Colors
                    textColorHeader = {
                        name = L["UnitFrames_TextColors"],
                        type = "header",
                        order = 60,
                    },
                    healthTextColor = {
                        name = L["UnitFrames_HealthTextColor"],
                        type = "color",
                        hasAlpha = false,
                        order = 61,
                        get = function()
                            local c = UnitFrames.db.profile.misc.textColors and UnitFrames.db.profile.misc.textColors.health
                            if c then return c[1], c[2], c[3] end
                            return 0.66, 0.22, 0.22
                        end,
                        set = function(_, r, g, b)
                            UnitFrames.db.profile.misc.textColors.health = {r, g, b}
                            UnitFrames:RefreshUnits("TextColors")
                        end,
                    },
                    healthTextColorReset = {
                        name = L["UnitFrames_HealthTextColorReset"],
                        type = "execute",
                        order = 62,
                        func = function()
                            UnitFrames.db.profile.misc.textColors.health = nil
                            UnitFrames:RefreshUnits("TextColors")
                        end,
                    },
                    powerTextColor = {
                        name = L["UnitFrames_PowerTextColor"],
                        type = "color",
                        hasAlpha = false,
                        order = 63,
                        get = function()
                            local c = UnitFrames.db.profile.misc.textColors and UnitFrames.db.profile.misc.textColors.power
                            if c then return c[1], c[2], c[3] end
                            return 1, 1, 1
                        end,
                        set = function(_, r, g, b)
                            UnitFrames.db.profile.misc.textColors.power = {r, g, b}
                            UnitFrames:RefreshUnits("TextColors")
                        end,
                    },
                    powerTextColorReset = {
                        name = L["UnitFrames_PowerTextColorReset"],
                        type = "execute",
                        order = 64,
                        func = function()
                            UnitFrames.db.profile.misc.textColors.power = nil
                            UnitFrames:RefreshUnits("TextColors")
                        end,
                    },
                    nameTextColor = {
                        name = L["UnitFrames_NameTextColor"],
                        type = "color",
                        hasAlpha = false,
                        order = 65,
                        get = function()
                            local c = UnitFrames.db.profile.misc.textColors and UnitFrames.db.profile.misc.textColors.name
                            if c then return c[1], c[2], c[3] end
                            return 1, 1, 1
                        end,
                        set = function(_, r, g, b)
                            UnitFrames.db.profile.misc.textColors.name = {r, g, b}
                            UnitFrames:RefreshUnits("TextColors")
                        end,
                    },
                    nameTextColorReset = {
                        name = L["UnitFrames_NameTextColorReset"],
                        type = "execute",
                        order = 66,
                        func = function()
                            UnitFrames.db.profile.misc.textColors.name = nil
                            UnitFrames:RefreshUnits("TextColors")
                        end,
                    },
                    -- Alternative Bar Style
                    altBarStyleHeader = {
                        name = L["UnitFrames_BarStyle"],
                        type = "header",
                        order = 75,
                    },
                    alternativeBarStyle = {
                        name = L["UnitFrames_AltBarStyle"],
                        desc = L["UnitFrames_AltBarStyleDesc"],
                        type = "toggle",
                        order = 76,
                        get = function()
                            return UnitFrames.db.profile.misc.alternativeBarStyle
                        end,
                        set = function(_, val)
                            UnitFrames.db.profile.misc.alternativeBarStyle = val
                            UnitFrames:RefreshUnits("AlternativeBarStyle")
                        end,
                    },
                }
            },
            units = {
                name = L["UnitFrames_Units"],
                desc = pageOff,
                type = "group",
                childGroups = "tab",
                disabled = function() return not(RealUI:GetModuleEnabled(MODNAME)) end,
                order = 20,
                args = {
                    player = {
                        name = _G.PLAYER,
                        type = "group",
                        order = 10,
                        args = {}
                    },
                    pet = {
                        name = _G.PET,
                        type = "group",
                        order = 20,
                        args = {}
                    },
                    target = {
                        name = _G.TARGET,
                        type = "group",
                        order = 30,
                        args = {}
                    },
                    targettarget = {
                        name = _G.SHOW_TARGET_OF_TARGET_TEXT,
                        type = "group",
                        order = 40,
                        args = {}
                    },
                    focus = {
                        name = _G.FOCUS,
                        type = "group",
                        order = 50,
                        args = {}
                    },
                    focustarget = {
                        name = _G.BINDING_NAME_FOCUSTARGET,
                        type = "group",
                        order = 60,
                        args = {}
                    },
                }
            },
            groups = {
                name = _G.GROUPS,
                desc = pageOff,
                type = "group",
                childGroups = "tab",
                disabled = function() return not(RealUI:GetModuleEnabled(MODNAME)) end,
                order = 30,
                args = {
                    bossArena = {
                        name = L["UnitFrames_BossArena"],
                        type = "group",
                        order = 5,
                        args = {}
                    },
                    boss = {
                        name = _G.BOSS,
                        type = "group",
                        order = 10,
                        args = {
                        }
                    },
                    arena = {
                        name = _G.ARENA,
                        type = "group",
                        order = 20,
                        args = {
                            enabled = RealUI.NeedsReload({ -- read when the frames are made
                                name = L["General_Enabled"],
                                desc = L["General_EnabledDesc"]:format("RealUI ".._G.SHOW_ARENA_ENEMY_FRAMES_TEXT),
                                type = "toggle",
                                get = function() return UnitFrames.db.profile.arena.enabled end,
                                set = function(info, value)
                                    UnitFrames.db.profile.arena.enabled = value
                                end,
                                order = 10,
                            }),
                            optionsLocked = LockNote(15, L["General_LockedBy"]:format(L["General_Enabled"]), function()
                                return not UnitFrames.db.profile.arena.enabled
                            end),
                            options = {
                                name = "",
                                desc = L["General_LockedBy"]:format(L["General_Enabled"]),
                                type = "group",
                                inline = true,
                                disabled = function() return not UnitFrames.db.profile.arena.enabled end,
                                order = 20,
                                args = {
                                    announceUse = {
                                        name = L["UnitFrames_AnnounceTrink"],
                                        desc = L["UnitFrames_AnnounceTrinkDesc"],
                                        type = "toggle",
                                        get = function() return UnitFrames.db.profile.arena.announceUse end,
                                        set = function(info, value)
                                            UnitFrames.db.profile.arena.announceUse = value
                                        end,
                                        order = 10,
                                    },
                                    announceChatLocked = LockNote(21, L["General_LockedBy"]:format(L["UnitFrames_AnnounceTrink"]), function()
                                        local arena = UnitFrames.db.profile.arena
                                        return arena.enabled and not arena.announceUse
                                    end),
                                    announceChat = {
                                        name = _G.CHAT,
                                        desc = L["UnitFrames_AnnounceChatDesc"],
                                        type = "select",
                                        values = function()
                                            return {
                                                GROUP = _G.INSTANCE_CHAT,
                                                SAY = _G.CHAT_MSG_SAY,
                                            }
                                        end,
                                        disabled = function() return not UnitFrames.db.profile.arena.announceUse end,
                                        get = function(info)
                                            return _G.strupper(UnitFrames.db.profile.arena.announceChat)
                                        end,
                                        set = function(info, value)
                                            UnitFrames.db.profile.arena.announceChat = value
                                        end,
                                        order = 20,
                                    },
                                    --[[showPets = {
                                        name = SHOW_ARENA_ENEMY_PETS_TEXT,
                                        desc = OPTION_TOOLTIP_SHOW_ARENA_ENEMY_PETS,
                                        type = "toggle",
                                        get = function() return db.arena.showPets end,
                                        set = function(info, value)
                                            db.arena.showPets = value
                                        end,
                                        order = 30,
                                    },
                                    showCast = {
                                        name = SHOW_ARENA_ENEMY_CASTBAR_TEXT,
                                        desc = OPTION_TOOLTIP_SHOW_ARENA_ENEMY_CASTBAR,
                                        type = "toggle",
                                        get = function() return db.arena.showCast end,
                                        set = function(info, value)
                                            db.arena.showCast = value
                                        end,
                                        order = 40,
                                    },]]
                                },
                            },
                        }
                    },
                    -- B15: the RealUIParty header shares the raid cells' style and
                    -- DB (units.raid), so party and raid are configured together
                    -- on one tab. Party-only settings (B31: own anchor +
                    -- orientation) live on the same tab; split it into its own
                    -- tab if they ever outgrow it.
                    raid = {
                        name = ("%s / %s"):format(_G.PARTY, _G.RAID),
                        type = "group",
                        childGroups = "tab",
                        order = 30,
                        args = {
                            sharedNote = {
                                name = L["UnitFrames_GroupSharedNote"],
                                type = "description",
                                order = 2,
                                fontSize = "medium",
                            },
                            -- layout-blueprint 5.8: the position choice and
                            -- its reset, for the current layout (LB-D17 a).
                            groupPosition = {
                                name = L["UnitFrames_GroupPosition"],
                                desc = L["UnitFrames_GroupPositionDesc"],
                                type = "select",
                                values = function()
                                    return {
                                        bars = L["UnitFrames_GroupPositionBars"],
                                        side = L["UnitFrames_GroupPositionSide"],
                                    }
                                end,
                                sorting = { "bars", "side" },
                                disabled = GroupsOff,
                                get = function() return UnitFrames:GetGroupPosition() end,
                                set = function(info, value)
                                    ApplyGroupPosition(function()
                                        UnitFrames:SetGroupPosition(value)
                                    end)
                                end,
                                order = 3,
                            },
                            groupsLocked = LockNote(3.01, L["UnitFrames_GroupsOff"], function()
                                return _G.Grid2 == nil and GroupsOff()
                            end),
                            -- SP-D8: the account default (the setup wizard's
                            -- choice) and the way back to it.
                            groupDefaultNote = {
                                name = function()
                                    return L["General_AccountDefault"]:format(
                                        UnitFrames:GetGroupPositionDefault() == "side" and L["UnitFrames_GroupPositionSide"]
                                        or L["UnitFrames_GroupPositionBars"])
                                end,
                                type = "description",
                                hidden = GroupsOff,
                                order = 3.05,
                            },
                            groupUseDefault = {
                                name = L["General_UseAccountDefault"],
                                desc = L["UnitFrames_GroupUseDefaultDesc"],
                                type = "execute",
                                disabled = function()
                                    return GroupsOff() or not UnitFrames:HasOwnGroupPosition()
                                end,
                                func = function()
                                    ApplyGroupPosition(function()
                                        UnitFrames:SetGroupPosition(nil)
                                    end)
                                end,
                                order = 3.06,
                            },
                            groupUseDefaultLocked = LockNote(3.07, L["General_AccountDefaultUsed"], function()
                                return not GroupsOff() and not UnitFrames:HasOwnGroupPosition()
                            end),
                            groupDraggedNote = {
                                name = L["UnitFrames_GroupPositionDragged"],
                                type = "description",
                                hidden = function()
                                    return GroupsOff() or not UnitFrames:HasGroupDrag()
                                end,
                                order = 3.1,
                            },
                            groupBandTooSmall = {
                                name = function()
                                    local band, need = UnitFrames:GetGroupBandFit()
                                    return L["UnitFrames_GroupBandTooSmall"]:format(band or 0, need or 0)
                                end,
                                type = "description",
                                hidden = function()
                                    if GroupsOff() or UnitFrames:GetGroupPosition() ~= "bars" then
                                        return true
                                    end
                                    local band, need = UnitFrames:GetGroupBandFit()
                                    return not (band and band < need)
                                end,
                                order = 3.2,
                            },
                            groupPositionReset = {
                                name = L["UnitFrames_GroupPositionReset"],
                                desc = L["UnitFrames_GroupPositionResetDesc"],
                                type = "execute",
                                disabled = function()
                                    return GroupsOff() or not UnitFrames:HasGroupDrag()
                                end,
                                func = function()
                                    ApplyGroupPosition(function()
                                        UnitFrames:ResetGroupPositions()
                                    end)
                                end,
                                order = 4,
                            },
                            groupPositionResetLocked = LockNote(4.5, L["UnitFrames_GroupNothingDragged"], function()
                                return not GroupsOff() and not UnitFrames:HasGroupDrag()
                            end),
                            grid2Note = {
                                name = L["UnitFrames_Grid2"],
                                arg = "lock",
                                type = "description",
                                hidden = not _G.Grid2,
                                order = 0,
                            },
                            grid2Config = {
                                name = "Grid 2",
                                type = "execute",
                                hidden = not _G.Grid2,
                                func = function(info, ...)
                                    _G.Grid2:OnChatCommand("")
                                end,
                                order = 1,
                            },
                            enabled = {
                                name = L["General_Enabled"],
                                desc = L["UnitFrames_GroupsEnabledDesc"],
                                type = "toggle",
                                disabled = function() return _G.Grid2 ~= nil end,
                                get = function() return UnitFrames.db.profile.units.raid.enabled ~= false end,
                                set = function(info, value)
                                    UnitFrames.db.profile.units.raid.enabled = value
                                    if UnitFrames.RefreshRaid then UnitFrames:RefreshRaid() end
                                end,
                                order = 5,
                            },
                            -- B31: party orientation is a spawn-time header
                            -- attribute — see the note in Groups/Raid.lua's
                            -- RefreshRaid for why it is not applied live.
                            -- LB-D29 b, Fable review round 3 (SHOULD 1): both
                            -- layouts at once, as the setup wizard and the
                            -- round's item. Every load spawns the header on
                            -- "RealUI" (B301), so a value on one layout alone
                            -- was not the one a live party used.
                            partyHorizontal = {
                                name = L["UnitFrames_PartyRow"],
                                desc = L["UnitFrames_PartyRowDesc"],
                                type = "toggle",
                                disabled = function() return _G.Grid2 ~= nil end,
                                get = function()
                                    -- Both layouts' value. While they differ, the layout 1
                                    -- profile's: every load builds the header on it (B301),
                                    -- so it is what a reload shows (Fable review round 3b).
                                    if UnitFrames.GetPartyOrientationEverywhere then
                                        local both, layoutOne = UnitFrames:GetPartyOrientationEverywhere()
                                        if both ~= nil then return both end
                                        if layoutOne ~= nil then return layoutOne end
                                    end
                                    local rdb = UnitFrames.db.profile.units.raid
                                    return rdb.party and rdb.party.horizontal or false
                                end,
                                set = function(info, value)
                                    if UnitFrames.SetPartyOrientation then
                                        UnitFrames:SetPartyOrientation(value and true or false, true)
                                    else
                                        local rdb = UnitFrames.db.profile.units.raid
                                        rdb.party = rdb.party or {}
                                        rdb.party.horizontal = value
                                    end
                                end,
                                order = 6,
                            },
                            -- B390: account-wide (RealUI.db.global), because a
                            -- profile switch does not re-register the party
                            -- header's visibility driver. RefreshRaid applies
                            -- it out of combat; no reload.
                            partyShowAlone = {
                                name = L["UnitFrames_PartyShowAlone"],
                                desc = L["UnitFrames_PartyShowAloneDesc"],
                                type = "toggle",
                                disabled = function() return _G.Grid2 ~= nil end,
                                get = function()
                                    return RealUI.db.global.partyShowAlone == true
                                end,
                                set = function(info, value)
                                    RealUI.db.global.partyShowAlone = value and true or nil
                                    if UnitFrames.RefreshRaid then UnitFrames:RefreshRaid() end
                                end,
                                order = 7,
                            },
                            width = {
                                name = L["UnitFrames_CellWidth"],
                                type = "range", min = 50, max = 140, step = 1,
                                disabled = function() return _G.Grid2 ~= nil end,
                                get = function() return UnitFrames.db.profile.units.raid.size.x end,
                                set = function(info, value)
                                    UnitFrames.db.profile.units.raid.size.x = value
                                end,
                                order = 10,
                            },
                            height = {
                                name = L["UnitFrames_CellHeight"],
                                type = "range", min = 20, max = 60, step = 1,
                                disabled = function() return _G.Grid2 ~= nil end,
                                get = function() return UnitFrames.db.profile.units.raid.size.y end,
                                set = function(info, value)
                                    UnitFrames.db.profile.units.raid.size.y = value
                                end,
                                order = 11,
                            },
                            spacing = {
                                name = L["UnitFrames_Spacing"],
                                type = "range", min = 0, max = 10, step = 1,
                                disabled = function() return _G.Grid2 ~= nil end,
                                get = function() return UnitFrames.db.profile.units.raid.spacing end,
                                set = function(info, value)
                                    UnitFrames.db.profile.units.raid.spacing = value
                                end,
                                order = 12,
                            },
                            rangeAlpha = {
                                name = L["UnitFrames_OutOfRangeOpacity"],
                                desc = L["UnitFrames_OutOfRangeOpacityDesc"],
                                type = "range", min = 0.1, max = 1, step = 0.05, isPercent = true,
                                disabled = function() return _G.Grid2 ~= nil end,
                                get = function() return UnitFrames.db.profile.units.raid.rangeAlpha end,
                                set = function(info, value)
                                    UnitFrames.db.profile.units.raid.rangeAlpha = value
                                    if UnitFrames.RefreshRaid then UnitFrames:RefreshRaid() end
                                end,
                                order = 13,
                            },
                            centerDebuff = {
                                name = L["UnitFrames_DispelIcon"],
                                type = "toggle",
                                disabled = function() return _G.Grid2 ~= nil end,
                                get = function() return UnitFrames.db.profile.units.raid.icons.centerDebuff end,
                                set = function(info, value)
                                    UnitFrames.db.profile.units.raid.icons.centerDebuff = value
                                end,
                                order = 20,
                            },
                            debuffType = {
                                name = L["UnitFrames_DebuffType"],
                                desc = L["UnitFrames_DebuffTypeDesc"],
                                type = "toggle",
                                disabled = function() return _G.Grid2 ~= nil end,
                                get = function() return UnitFrames.db.profile.units.raid.icons.debuffType ~= false end,
                                set = function(info, value)
                                    UnitFrames.db.profile.units.raid.icons.debuffType = value
                                end,
                                order = 21,
                            },
                            hots = {
                                name = L["UnitFrames_MyBuffsIcon"],
                                type = "toggle",
                                disabled = function() return _G.Grid2 ~= nil end,
                                get = function() return UnitFrames.db.profile.units.raid.icons.hots end,
                                set = function(info, value)
                                    UnitFrames.db.profile.units.raid.icons.hots = value
                                end,
                                order = 21,
                            },
                            hotsCount = {
                                name = L["UnitFrames_MyBuffsCount"],
                                desc = L["UnitFrames_MyBuffsCountDesc"]
                                    .. "\n\n" .. L["General_LockedBy"]:format(L["UnitFrames_MyBuffsIcon"]),
                                type = "range", min = 1, max = 4, step = 1,
                                disabled = function() return _G.Grid2 ~= nil or not UnitFrames.db.profile.units.raid.icons.hots end,
                                get = function() return UnitFrames.db.profile.units.raid.icons.hotsCount or 2 end,
                                set = function(info, value)
                                    UnitFrames.db.profile.units.raid.icons.hotsCount = value
                                    if UnitFrames.RefreshRaid then UnitFrames:RefreshRaid() end
                                end,
                                order = 22,
                            },
                            hotsFilter = {
                                name = L["UnitFrames_HoTsOnly"],
                                desc = L["UnitFrames_HoTsOnlyDesc"],
                                type = "toggle",
                                disabled = function() return _G.Grid2 ~= nil or not UnitFrames.db.profile.units.raid.icons.hots end,
                                get = function() return UnitFrames.db.profile.units.raid.icons.hotsFilter ~= false end,
                                set = function(info, value)
                                    UnitFrames.db.profile.units.raid.icons.hotsFilter = value
                                    if UnitFrames.RefreshRaid then UnitFrames:RefreshRaid() end
                                end,
                                order = 23,
                            },
                            hotsLocked = LockNote(24, L["General_LockedBy"]:format(L["UnitFrames_MyBuffsIcon"]), function()
                                return _G.Grid2 == nil and not UnitFrames.db.profile.units.raid.icons.hots
                            end),
                        }
                    },
                }
            },
        },
    }

    local ufArgs = optArgs.unitframes.args
    -- The group headers and their cells are made at login with these.
    for _, key in next, { "enabled", "partyHorizontal", "width", "height", "spacing", "centerDebuff", "debuffType", "hots" } do
        RealUI.NeedsReload(ufArgs.groups.args.raid.args[key])
    end
    CombatFader:AddFadeConfig("UnitFrames", ufArgs.general, 50, true)
    --[[ B122/B123: pin a secondary frame to the primary it belongs to.

         Only the SECONDARY frames get this. Anchoring the player frame to the
         target frame is not a thing anyone wants, and offering it would just
         invite someone to build a cycle.

         Everything this needs already existed — pet and ToT are registered
         with `FramePoint:PositionFrame` (Units/Pet.lua:35,
         Units/TargetTarget.lua:34), `FramePoint.ANCHOR_FRAMES` already
         resolves player/target/focus, and `SetAnchorTo` already rewrites the
         offsets between coordinate spaces so the frame does not jump. This is
         the same control the cast bars and class resource have shipped since
         B12; the unit panels simply never exposed it. ]]
    local ANCHORABLE_UNITS = {
        pet          = "player",
        targettarget = "target",
        focustarget  = "focus",
    }

    --[[ Is FramePoint driving this frame instead of the positioner?

         The condition is `framePoint.x`, NOT `anchorTo`. `RestorePosition`
         acts on any frame with saved coordinates, so a frame that was merely
         DRAGGED is just as detached from the positioner as one that was
         pinned — the documented B93 behaviour, restated in
         `FramePoint:ShiftScreenAnchored`'s own comment: *"A managed frame
         follows its positioner only while it has NEVER been dragged."*

         Keying the check on `anchorTo` would re-enable the offset boxes as
         soon as someone set Anchor To back to Screen, at which point they
         would look live and still do nothing. ]]
    local function IsFramePointControlled(unitSlug)
        local unitDB = UnitFrames.db.profile.units[unitSlug]
        local fp = unitDB and unitDB.framePoint
        return (fp and fp.x) ~= nil
    end

    local units = ufArgs.units.args
    for unitSlug, unit in next, units do
        --[[ The offset inputs below write `db.profile.positions[layout][unit]`,
             which is the HuD POSITIONER value — a different coordinate system
             from the FramePoint offsets a pinned frame rides on. Once a frame
             is pinned, the positioner is out of the chain and typing in these
             boxes does nothing visible.

             They are disabled rather than hidden while pinned. B59 in the beta
             feedback is exactly this failure — "options panel offers settings
             the layout engine overwrites" — and a control that silently does
             nothing is the same bug wearing a different hat. ]]
        local function OffsetsDisabled()
            return IsFramePointControlled(unitSlug)
        end
        -- B353: the tooltip names the way back this tab has: Reset position
        -- below for the four frames that hang from another unit frame, the
        -- General page's re-attach for player and target (the six tabs here).
        local offsetPinnedDesc = L["UnitFrames_OffsetsPinnedReattach"]
        if UnitFrames:IsFollowerUnit(unitSlug) then
            offsetPinnedDesc = L["UnitFrames_OffsetsPinnedReset"]
        end

        unit.args.x = {
            name = L["General_XOffset"],
            desc = function() return L["General_XOffsetDesc"] .. (OffsetsDisabled() and offsetPinnedDesc or "") end,
            type = "input",
            order = 10,
            disabled = OffsetsDisabled,
            get = function(info) return tostring(UnitFrames.db.profile.positions[safeLayout()][unitSlug].x) end,
            set = function(info, value)
                value = ValidateOffset(value)
                UnitFrames.db.profile.positions[safeLayout()][unitSlug].x = value
                UnitFrames:RepositionFrames()
            end,
        }
        unit.args.y = {
            name = L["General_YOffset"],
            desc = function() return L["General_YOffsetDesc"] .. (OffsetsDisabled() and offsetPinnedDesc or "") end,
            type = "input",
            order = 20,
            disabled = OffsetsDisabled,
            get = function(info) return tostring(UnitFrames.db.profile.positions[safeLayout()][unitSlug].y) end,
            set = function(info, value)
                value = ValidateOffset(value)
                UnitFrames.db.profile.positions[safeLayout()][unitSlug].y = value
                UnitFrames:RepositionFrames()
            end,
        }
        unit.args.offsetsLocked = LockNote(20.5, _G.strtrim(offsetPinnedDesc), OffsetsDisabled)
        -- B353: drops the drag or pin on this profile, so the offsets above
        -- drive the frame again; greyed while there is none (as the Boss and arena tab's).
        if UnitFrames:IsFollowerUnit(unitSlug) then
            unit.args.positionReset = {
                name = L["UnitFrames_GroupPositionReset"],
                desc = L["UnitFrames_FollowerPositionResetDesc"],
                type = "execute",
                order = 21,
                disabled = function()
                    return not UnitFrames:HasFollowerDrag(unitSlug)
                end,
                func = function()
                    UnitFrames:ResetFollowerPosition(unitSlug)
                    if _G.InCombatLockdown() then
                        _G.print(L["UnitFrames_FollowerPositionCombat"])
                    end
                end,
            }
            unit.args.positionResetLocked = LockNote(21.5,
                L["General_NothingDragged"]:format(L["UnitFrames_GroupPositionReset"]),
                function() return not UnitFrames:HasFollowerDrag(unitSlug) end)
            unit.args.positionResetUndo = {
                name = L["UnitFrames_FollowerPositionUndo"],
                desc = L["UnitFrames_FollowerPositionUndoDesc"],
                type = "execute",
                order = 22,
                hidden = function()
                    return not UnitFrames:CanUndoFollowerReset(unitSlug)
                end,
                func = function()
                    UnitFrames:UndoFollowerReset(unitSlug)
                    if _G.InCombatLockdown() then
                        _G.print(L["UnitFrames_FollowerPositionCombat"])
                    end
                end,
            }
        end
        if ANCHORABLE_UNITS[unitSlug] then
            local suggested = ANCHORABLE_UNITS[unitSlug]
            unit.args.anchorTo = {
                name = L["General_AnchorTo"],
                desc = L["General_AnchorToUnitDesc"]:format(ANCHOR_TO_VALUES[suggested], ANCHOR_TO_VALUES[suggested]),
                type = "select",
                values = ANCHOR_TO_VALUES,
                sorting = ANCHOR_TO_ORDER,
                order = 5,
                get = function()
                    local unitDB = UnitFrames.db.profile.units[unitSlug]
                    return (unitDB and unitDB.framePoint and unitDB.framePoint.anchorTo) or "screen"
                end,
                set = function(_, value)
                    -- Must go through SetAnchorTo: it captures where the frame
                    -- currently sits and rewrites x/y into the new coordinate
                    -- space, so switching modes never teleports the frame.
                    FramePoint:SetAnchorTo(UnitFrames,
                        {"profile", "units", unitSlug, "framePoint"}, value)
                end,
            }
        end
        -- reverseFill is generic (GetReverseFill/RefreshUnits key off db.units[unit]
        -- for any unit), so it applies to every frame with a health bar, not just
        -- player/target. Pet and TargetTarget inherit their parent frame's
        -- direction (pet→player, targettarget→target) automatically; their own
        -- toggle flips them relative to that inherited direction.
        if unitSlug == "player" or unitSlug == "target"
            or unitSlug == "pet" or unitSlug == "targettarget" then
            unit.args.reverseFill = {
                name = L["UnitFrames_ReverseFill"],
                desc = L["UnitFrames_ReverseFillDesc"],
                type = "toggle",
                order = 25,
                get = function() return UnitFrames.db.profile.units[unitSlug].reverseFill end,
                set = function(info, value)
                    UnitFrames.db.profile.units[unitSlug].reverseFill = value
                    UnitFrames:RefreshUnits("ReverseFill")
                end,
            }
        end
        -- spec aura-setup-review, task 4.6: the buff and debuff rows on the
        -- unit frames are RealUI_Auras' since 4.3.0, set per layout on its page.
        if unitSlug == "player" or unitSlug == "target" then
            unit.args.aurasNote = {
                name = AURAS_NOTE,
                type = "description",
                width = "full",
                order = 35,
            }
        end
        -- B14: per-unit width/height for every unit frame. All six units go
        -- through db.units[unit].size + UnitFrames:ResizeFrames(), which uses
        -- the frame's ApplySize (defined for all angled frames). The small
        -- frames (pet/ToT/focus/focustarget) get smaller ranges to match
        -- their defaults (126-138 x 10-13).
        local isBigFrame = unitSlug == "player" or unitSlug == "target"
        unit.args.frameSizeHeader = {
            name = L["UnitFrames_FrameSize"],
            type = "header",
            order = 31,
        }
        unit.args.frameWidth = {
            name = L["HuD_Width"],
            type = "range",
            min = isBigFrame and 150 or 60,
            max = isBigFrame and 400 or 300,
            step = 1, bigStep = 5,
            order = 32,
            get = function()
                return UnitFrames.db.profile.units[unitSlug].size.x
            end,
            set = function(_, val)
                UnitFrames.db.profile.units[unitSlug].size.x = val
                UnitFrames:ResizeFrames()
            end,
        }
        unit.args.frameHeight = {
            name = L["HuD_Height"],
            type = "range",
            min = isBigFrame and 18 or 8,
            max = isBigFrame and 50 or 30,
            step = 1, bigStep = 2,
            order = 33,
            get = function()
                return UnitFrames.db.profile.units[unitSlug].size.y
            end,
            set = function(_, val)
                UnitFrames.db.profile.units[unitSlug].size.y = val
                UnitFrames:ResizeFrames()
            end,
        }
    end
    -- One home for the gap between the player and target frames: the slider
    -- drives the shared UFHorizontal position key, so it stands above the unit
    -- tabs. Added after the loop above, which treats every group in there as a
    -- unit frame.
    units.playerTarget = {
        name = L["UnitFrames_PlayerTarget"],
        type = "group",
        inline = true,
        order = 1,
        args = {
            anchorWidth = {
                name = L["UnitFrames_AnchorWidth"],
                desc = L["UnitFrames_AnchorWidthDesc"],
                type = "range",
                width = "full",
                min = 0,
                max = round(uiWidth * 0.5),
                step = 1,
                bigStep = 4,
                order = 10,
                get = function(info)
                    local pos = safePositions()
                    return pos and pos["UFHorizontal"] or 200
                end,
                set = function(info, value)
                    local pos = safePositions()
                    if pos then
                        writePosition("UFHorizontal", value)
                        RealUI:UpdatePositioners()
                    end
                end,
            },
        },
    }
    local groups = ufArgs.groups.args
    local args = groups.bossArena.args
    -- layout-blueprint 6.5: the place and spacing of the boss and arena column
    -- are one setting for both kinds (LB-D8 a), so they have a tab of their
    -- own. Applied at once, as LB-D22 decided for the raid controls; in combat
    -- when combat ends, with one chat line. The choice is
    -- UnitFrames:SetBossPlacement's, in one place.
    local function NearTargetChosen()
        return UnitFrames:GetBossPlacement() == "target"
    end
    args.placement = {
        name = L["UnitFrames_BossPlacement"],
        desc = L["UnitFrames_BossPlacementDesc"],
        type = "select",
        width = "full",
        order = 1,
        values = {
            target = L["UnitFrames_BossPlacementTarget"],
            edge = L["UnitFrames_BossPlacementEdge"],
        },
        sorting = { "target", "edge" },
        get = function() return UnitFrames:GetBossPlacement() end,
        set = function(_, value)
            if UnitFrames:SetBossPlacement(value) and _G.InCombatLockdown() then
                _G.print(L["UnitFrames_BossPlacementCombat"])
            end
        end,
    }
    -- SP-D8: the account default (the 4.3.0 new-defaults item, or the setup
    -- wizard on a new account) and the way back to it.
    args.placementDefaultNote = {
        name = function()
            return L["General_AccountDefault"]:format(
                UnitFrames:GetBossPlacementDefault() == "target" and L["UnitFrames_BossPlacementTarget"]
                or L["UnitFrames_BossPlacementEdge"])
        end,
        type = "description",
        order = 1.1,
    }
    args.placementUseDefault = {
        name = L["General_UseAccountDefault"],
        desc = L["UnitFrames_BossUseDefaultDesc"],
        type = "execute",
        order = 1.2,
        disabled = function() return not UnitFrames:HasOwnBossPlacement() end,
        func = function()
            UnitFrames:SetBossPlacement(nil)
            if _G.InCombatLockdown() then
                _G.print(L["UnitFrames_BossPlacementCombat"])
            end
        end,
    }
    -- LB-D30 a: clears a boss and an arena drag of either kind on this
    -- profile; greyed while there is none (as the Party / Raid tab's).
    args.positionReset = {
        name = L["UnitFrames_GroupPositionReset"],
        desc = L["UnitFrames_BossPositionResetDesc"],
        type = "execute",
        order = 1.5,
        disabled = function()
            return not (UnitFrames.HasBossDrag and UnitFrames:HasBossDrag())
        end,
        func = function()
            UnitFrames:ResetBossPositions()
            if _G.InCombatLockdown() then
                _G.print(L["UnitFrames_BossPlacementCombat"])
            end
        end,
    }
    args.placementUseDefaultLocked = LockNote(1.3, L["General_AccountDefaultUsed"], function()
        return not UnitFrames:HasOwnBossPlacement()
    end)
    args.positionResetLocked = LockNote(1.6, L["UnitFrames_BossNothingDragged"], function()
        return not (UnitFrames.HasBossDrag and UnitFrames:HasBossDrag())
    end)
    args.slidersLocked = LockNote(1.9, L["UnitFrames_BossNearTarget"], NearTargetChosen)
    args.horizontal = {
        name = L["UnitFrames_BossArenaHorizontal"],
        desc = L["UnitFrames_BossPlacementEdgeOnly"],
        disabled = NearTargetChosen,
        type = "range",
        width = "full",
        min = -round(uiWidth * 0.85),
        max = -30,
        step = 1,
        bigStep = 4,
        get = function(info)
            local pos = safePositions()
            return pos and pos["BossX"] or -32
        end,
        set = function(info, value)
            local pos = safePositions()
            if pos then
                writePosition("BossX", value)
                RealUI:UpdatePositioners()
            end
        end,
        order = 2,
    }
    args.vertical = {
        name = L["UnitFrames_BossArenaVertical"],
        desc = L["UnitFrames_BossPlacementEdgeOnly"],
        disabled = NearTargetChosen,
        type = "range",
        width = "full",
        min = -round(uiHeight * 0.4),
        max = round(uiHeight * 0.4),
        step = 1,
        bigStep = 2,
        get = function(info)
            local pos = safePositions()
            return pos and pos["BossY"] or 314
        end,
        set = function(info, value)
            local pos = safePositions()
            if pos then
                writePosition("BossY", value)
                RealUI:UpdatePositioners()
            end
        end,
        order = 4,
    }
    args.gap = {
        name = L["UnitFrames_Gap"],
        desc = L["UnitFrames_GapDesc"],
        type = "range",
        -- The default is 15 (3 between the frames plus the 10-high cast bar
        -- that hangs 2 below each), so the range holds it; a max of 10 stored
        -- 10 on any touch and put each cast bar 2 into the next frame.
        min = 0, max = 30, step = 1,
        get = function(info) return UnitFrames.db.profile.boss.gap end,
        set = function(info, value)
            UnitFrames.db.profile.boss.gap = value
            -- Re-chain frames 2 to 5 now (secure frames: through the group queue).
            if UnitFrames.ChainBossColumn and UnitFrames.QueueSecure then
                UnitFrames.QueueSecure(function()
                    UnitFrames:ChainBossColumn("boss")
                    UnitFrames:ChainBossColumn("arena")
                end)
            end
        end,
        order = 6,
    }

    local bossArgs = groups.boss.args
    for _, groupArgs in _G.ipairs({ bossArgs, groups.arena.args }) do
        groupArgs.placeNote = {
            name = L["UnitFrames_BossArenaNote"],
            type = "description",
            width = "full",
            order = 1,
        }
    end
    bossArgs.altPowerOnly = {
        name = L["UnitFrames_BossAltPowerOnly"],
        desc = L["UnitFrames_BossAltPowerOnlyDesc"],
        type = "toggle",
        width = "full",
        order = 8,
        get = function() return UnitFrames.db.profile.boss.altPowerOnly end,
        set = function(_, val)
            UnitFrames.db.profile.boss.altPowerOnly = val
            UnitFrames:RefreshUnits("BossAltPower")
        end,
    }
    -- spec aura-setup-review, task 4.6: the boss rows are RealUI_Auras'.
    bossArgs.aurasNote = {
        name = AURAS_NOTE,
        type = "description",
        width = "full",
        order = 10,
    }
    bossArgs.showCastbar = {
        name = L["UnitFrames_BossCastBars"],
        desc = L["UnitFrames_BossCastBarsDesc"],
        type = "toggle",
        order = 30,
        get = function() return UnitFrames.db.profile.boss.showCastbar ~= false end,
        set = function(_, val)
            UnitFrames.db.profile.boss.showCastbar = val
            UnitFrames:RefreshUnits("BossCastbar")
        end,
    }
    bossArgs.targetHighlight = {
        name = L["UnitFrames_BossHighlight"],
        desc = L["UnitFrames_BossHighlightDesc"],
        type = "toggle",
        order = 31,
        get = function() return UnitFrames.db.profile.boss.targetHighlight ~= false end,
        set = function(_, val)
            UnitFrames.db.profile.boss.targetHighlight = val
            UnitFrames:RefreshUnits("BossHighlight")
        end,
    }
end
do -- CastBars
    debug("HuD CastBars")
    local MODNAME = "CastBars"
    local CastBars = RealUI:GetModule(MODNAME)
    local pageOff = L["General_LockedByPage"]:format(L[MODNAME])

    local function CreateFrameOptions(unit, order)
        return {
            name = _G[unit:upper()],
            desc = pageOff,
            type = "group",
            disabled = function(info)
                return not RealUI:GetModuleEnabled(MODNAME)
            end,
            order = order,
            args = {
                scale = {
                    name = L["General_Scale"],
                    type = "range",
                    min = 0.5, max = 2.0, step = 0.05,
                    isPercent = true,
                    order = 0.5,
                    get = function() return CastBars.db.profile[unit].scale end,
                    set = function(info, value)
                        CastBars.db.profile[unit].scale = value
                        CastBars:UpdateSettings(unit)
                    end,
                },
                width = {
                    -- B362: the width before Scale; the default stores nil.
                    name = L["HuD_Width"],
                    desc = L["CastBars_WidthDesc"]:format(CastBars:GetDefaultWidth(unit)),
                    type = "input",
                    dialogControl = "NumberEditBox",
                    order = 0.6,
                    get = function()
                        return _G.tostring(CastBars:GetWidth(unit))
                    end,
                    validate = function(info, value)
                        local width = _G.tonumber(value)
                        if not width or width < CastBars.MIN_WIDTH or width > CastBars.MAX_WIDTH then
                            return L["CastBars_BadWidth"]:format(CastBars.MIN_WIDTH, CastBars.MAX_WIDTH)
                        end
                        return true
                    end,
                    set = function(info, value)
                        local width = _G.floor(_G.tonumber(value) + 0.5)
                        if width == CastBars:GetDefaultWidth(unit) then
                            width = nil
                        end
                        CastBars.db.profile[unit].width = width
                        CastBars:UpdateSettings(unit)
                    end,
                },
                reverse = {
                    name = L["HuD_ReverseBars"],
                    type = "toggle",
                    get = function() return CastBars.db.profile[unit].reverse end,
                    set = function(info, value)
                        CastBars.db.profile[unit].reverse = value
                        CastBars:UpdateSettings(unit)
                    end,
                    order = 1,
                },
                -- This and the swing timer are made with the bar.
                showGCD = RealUI.NeedsReload({
                    name = _G.SHOW_GLOBAL_COOLDOWN or L["CastBars_ShowGCD"],
                    desc = L["CastBars_ShowGCDDesc"],
                    type = "toggle",
                    hidden = unit ~= "player",
                    get = function() return CastBars.db.profile[unit].showGCD end,
                    set = function(info, value)
                        CastBars.db.profile[unit].showGCD = value
                    end,
                    order = 1.5,
                }),
                showSwing = RealUI.NeedsReload({
                    name = L["CastBars_ShowSwing"],
                    desc = L["CastBars_ShowSwingDesc"],
                    type = "toggle",
                    hidden = unit ~= "player" or not RealUI.isForever,
                    get = function() return CastBars.db.profile[unit].showSwing end,
                    set = function(info, value)
                        CastBars.db.profile[unit].showSwing = value
                        -- oUF turned Blizzard's swing timer off when ours
                        -- enabled; give it back when ours goes.
                        if not value then
                            _G.C_CVar.SetCVar("showSwingTimer", 1)
                        end
                    end,
                    order = 1.6,
                }),
                showSwingGCD = {
                    name = L["CastBars_ShowSwingGCD"],
                    desc = L["CastBars_ShowSwingGCDDesc"],
                    type = "toggle",
                    hidden = unit ~= "player" or not RealUI.isForever,
                    disabled = function() return not CastBars.db.profile[unit].showSwing end,
                    get = function() return CastBars.db.profile[unit].showSwingGCD end,
                    set = function(info, value)
                        CastBars.db.profile[unit].showSwingGCD = value
                    end,
                    order = 1.7,
                },
                showSwingWindows = {
                    name = L["CastBars_ShowSwingWindows"],
                    desc = L["CastBars_ShowSwingWindowsDesc"],
                    type = "toggle",
                    -- Only Auto Shot has a window on Forever.
                    hidden = unit ~= "player" or not RealUI.isForever
                        or RealUI.charInfo.class.token ~= "HUNTER",
                    disabled = function() return not CastBars.db.profile[unit].showSwing end,
                    get = function() return CastBars.db.profile[unit].showSwingWindows end,
                    set = function(info, value)
                        CastBars.db.profile[unit].showSwingWindows = value
                    end,
                    order = 1.8,
                },
                text = {
                    name = _G.LOCALE_TEXT_LABEL,
                    type = "select",
                    hidden = unit == "focus",
                    values = RealUI.globals.cornerPoints,
                    get = function(info)
                        for k,v in next, RealUI.globals.cornerPoints do
                            if v == CastBars.db.profile[unit].text then return k end
                        end
                    end,
                    set = function(info, value)
                        CastBars.db.profile[unit].text = RealUI.globals.cornerPoints[value]
                        CastBars:UpdateSettings(unit)
                    end,
                    order = 2,
                },
                position = {
                    name = L["General_Position"],
                    type = "group",
                    inline = true,
                    order = 3,
                    args = {
                        anchorTo = {
                            name = L["General_AnchorTo"],
                            desc = L["General_AnchorToCastBarDesc"],
                            type = "select",
                            values = ANCHOR_TO_VALUES,
                            sorting = ANCHOR_TO_ORDER,
                            get = function(info)
                                return CastBars.db.profile[unit].position.anchorTo or "screen"
                            end,
                            set = function(info, value)
                                -- Goes through SetAnchorTo so the offsets are
                                -- rewritten into the new coordinate space and
                                -- the bar does not jump.
                                FramePoint:SetAnchorTo(CastBars, {"profile", unit, "position"}, value)
                            end,
                            order = 5,
                        },
                        point = {
                            name = L["General_AnchorPoint"],
                            type = "select",
                            values = RealUI.globals.anchorPoints,
                            get = function(info)
                                for k,v in next, RealUI.globals.anchorPoints do
                                    if v == CastBars.db.profile[unit].position.point then return k end
                                end
                            end,
                            set = function(info, value)
                                CastBars.db.profile[unit].position.point = RealUI.globals.anchorPoints[value]
                                FramePoint:RestorePosition(CastBars)
                            end,
                            order = 10,
                        },
                        x = {
                            name = L["General_XOffset"],
                            desc = L["General_XOffsetDesc"],
                            type = "input",
                            dialogControl = "NumberEditBox",
                            get = function(info)
                                return _G.tostring(CastBars.db.profile[unit].position.x)
                            end,
                            set = function(info, value)
                                CastBars.db.profile[unit].position.x = round(_G.tonumber(value), 1)
                                FramePoint:RestorePosition(CastBars)
                            end,
                            order = 11,
                        },
                        y = {
                            name = L["General_YOffset"],
                            desc = L["General_YOffsetDesc"],
                            type = "input",
                            dialogControl = "NumberEditBox",
                            get = function(info) return _G.tostring(CastBars.db.profile[unit].position.y) end,
                            set = function(info, value)
                                CastBars.db.profile[unit].position.y = round(_G.tonumber(value), 1)
                                FramePoint:RestorePosition(CastBars)
                            end,
                            order = 12,
                        },
                        -- B371: one click to the exact horizontal centre, as
                        -- the old screen-anchored default was. Anchor To
                        -- Screen first (SetAnchorTo rewrites the offsets, so
                        -- the bar keeps its height); then the anchor point
                        -- loses its LEFT/RIGHT half, which leaves the Y offset
                        -- measured from the same screen edge, and X becomes 0.
                        center = {
                            name = L["CastBars_CenterHorizontally"],
                            desc = L["CastBars_CenterHorizontallyDesc"],
                            type = "execute",
                            func = function()
                                local path = {"profile", unit, "position"}
                                local position = CastBars.db.profile[unit].position
                                if (position.anchorTo or "screen") ~= "screen" then
                                    FramePoint:SetAnchorTo(CastBars, path, "screen")
                                end
                                local point = position.point or "CENTER"
                                point = point:gsub("LEFT", ""):gsub("RIGHT", "")
                                position.point = (point == "") and "CENTER" or point
                                position.x = 0
                                FramePoint:RestorePosition(CastBars)
                            end,
                            order = 13,
                        },
                    }
                }
            }
        }
    end

    optArgs.castbars = {
        name = L[MODNAME],
        type = "group",
        childGroups = "tab",
        args = {
            enable = RealUI.NeedsReload({
                name = L["General_Enabled"],
                desc = L["General_EnabledDesc"]:format(L[MODNAME]),
                type = "toggle",
                get = function(info) return RealUI:GetModuleEnabled(MODNAME) end,
                set = function(info, value)
                    RealUI:SetModuleEnabled("CastBars", value)
                end,
                order = 1,
            }),
            pageLocked = LockNote(3, pageOff, function() return not RealUI:GetModuleEnabled(MODNAME) end),
            lock = {
                name = L["General_Lock"],
                desc = L["General_LockDesc"],
                type = "toggle",
                disabled = function(info)
                    return not RealUI:GetModuleEnabled(MODNAME)
                end,
                get = function(info) return FramePoint:IsModLocked(CastBars) end,
                set = function(info, value)
                    if value then
                        FramePoint:LockMod(CastBars)
                    else
                        FramePoint:UnlockMod(CastBars)
                    end
                end,
                order = 2,
            },
            player = CreateFrameOptions("player", 10),
            target = CreateFrameOptions("target", 20),
            focus = CreateFrameOptions("focus", 30),
        }
    }
    -- A tab of its own: the page's own controls stand above the tabs, where
    -- six sliders would push them out of the window.
    CombatFader:AddFadeConfig(MODNAME, optArgs.castbars, 40)
end
do -- ClassResource
    debug("HuD ClassResource")
    local MODNAME = "ClassResource"
    local ClassResource = RealUI:GetModule(MODNAME)

    local points, bars = ClassResource:GetResources()
    debug("points and bars", points, bars)
    if points or bars then
        local pageOff = L["General_LockedByPage"]:format(L["Resource"])
        local barOptions, pointOptions
        pointOptions = {
            name = points.name,
            desc = pageOff,
            type = "group",
            disabled = function(info)
                return not RealUI:GetModuleEnabled(MODNAME)
            end,
            order = 20,
            args = {
                hideempty = {
                    name = L["Resource_HideUnused"]:format(points.name),
                    desc = L["Resource_HideUnusedDesc"]:format(points.name),
                    type = "toggle",
                    hidden = RealUI.charInfo.class.token == "DEATHKNIGHT",
                    get = function(info) return ClassResource.db.class.points.hideempty end,
                    set = function(info, value)
                        ClassResource.db.class.points.hideempty = value
                        ClassResource:ForceUpdate()
                    end,
                    order = 1,
                },
                reverse = {
                    name = L["Resource_Reverse"],
                    desc = L["Resource_ReverseDesc"]:format(points.name),
                    type = "toggle",
                    hidden = points.token ~= "COMBO_POINTS",
                    get = function(info) return ClassResource.db.class.points.reverse end,
                    set = function(info, value)
                        ClassResource.db.class.points.reverse = value
                        ClassResource:SettingsUpdate("points", "gap")
                    end,
                    order = 2,
                },
                whiteatmax = {
                    name = L["Resource_WhiteAtMax"],
                    desc = L["Resource_WhiteAtMaxDesc"]:format(points.name),
                    type = "toggle",
                    -- B387: Devourer's soul fragment bar has no white at max
                    hidden = RealUI.charInfo.class.token == "DEMONHUNTER",
                    get = function(info) return ClassResource.db.class.points.whiteatmax end,
                    set = function(info, value)
                        ClassResource.db.class.points.whiteatmax = value
                        ClassResource:ForceUpdate()
                    end,
                    order = 3,
                },
                width = {
                    name = L["HuD_Width"],
                    type = "input",
                    hidden = RealUI.charInfo.class.token ~= "DEATHKNIGHT",
                    get = function(info) return tostring(ClassResource.db.class.points.size.width) end,
                    set = function(info, value)
                        ClassResource.db.class.points.size.width = ValidateOffset(value, 1, 5000)
                        ClassResource:SettingsUpdate("points", "size")
                    end,
                    order = 10,
                },
                height = {
                    name = L["HuD_Height"],
                    type = "input",
                    hidden = RealUI.charInfo.class.token ~= "DEATHKNIGHT",
                    get = function(info) return tostring(ClassResource.db.class.points.size.height) end,
                    set = function(info, value)
                        ClassResource.db.class.points.size.height = ValidateOffset(value, 1, 5000)
                        ClassResource:SettingsUpdate("points", "size")
                    end,
                    order = 11,
                },
                gap = {
                    name = L["Resource_Gap"],
                    desc = L["Resource_GapDesc"]:format(points.name),
                    type = "input",
                    hidden = RealUI.charInfo.class.token == "PALADIN",
                    get = function(info) return tostring(ClassResource.db.class.points.size.gap) end,
                    set = function(info, value)
                        value = ValidateOffset(value)
                        ClassResource.db.class.points.size.gap = value
                        ClassResource:SettingsUpdate("points", "gap")
                    end,
                    order = 12,
                },
                -- B352 (a): one line where nothing can show (retail shaman
                -- outside Enhancement); the options below hide then.
                untracked = {
                    name = function() return ClassResource:GetUntrackedReason() or "" end,
                    type = "description",
                    fontSize = "medium",
                    hidden = function() return not ClassResource:GetUntrackedReason() end,
                    order = 0,
                },
                position = {
                    name = L["General_Position"],
                    type = "group",
                    inline = true,
                    order = 20,
                    args = {
                        anchorTo = {
                            name = L["General_AnchorTo"],
                            desc = L["General_AnchorToResourceDesc"],
                            type = "select",
                            values = ANCHOR_TO_VALUES,
                            sorting = ANCHOR_TO_ORDER,
                            get = function(info)
                                return ClassResource.db.class.points.position.anchorTo or "screen"
                            end,
                            set = function(info, value)
                                FramePoint:SetAnchorTo(ClassResource, {"class", "points", "position"}, value)
                            end,
                            order = 0,
                        },
                        point = {
                            name = L["General_AnchorPoint"],
                            type = "select",
                            values = RealUI.globals.anchorPoints,
                            get = function(info)
                                for k,v in next, RealUI.globals.anchorPoints do
                                    if v == ClassResource.db.class.points.position.point then return k end
                                end
                            end,
                            set = function(info, value)
                                ClassResource.db.class.points.position.point = RealUI.globals.anchorPoints[value]
                                FramePoint:RestorePosition(ClassResource)
                            end,
                            order = 1,
                        },
                        x = {
                            name = L["General_XOffset"],
                            desc = L["General_XOffsetDesc"],
                            type = "input",
                            dialogControl = "NumberEditBox",
                            get = function(info)
                                return _G.tostring(ClassResource.db.class.points.position.x)
                            end,
                            set = function(info, value)
                                ClassResource.db.class.points.position.x = round(_G.tonumber(value), 1)
                                FramePoint:RestorePosition(ClassResource)
                            end,
                            order = 2,
                        },
                        y = {
                            name = L["General_YOffset"],
                            desc = L["General_YOffsetDesc"],
                            type = "input",
                            dialogControl = "NumberEditBox",
                            get = function(info) return _G.tostring(ClassResource.db.class.points.position.y) end,
                            set = function(info, value)
                                ClassResource.db.class.points.position.y = round(_G.tonumber(value), 1)
                                FramePoint:RestorePosition(ClassResource)
                            end,
                            order = 3,
                        },
                    }
                }
            }
        }
        CombatFader:AddFadeConfig(MODNAME, pointOptions, 50, true)

        -- B352 (a): while the page has nothing to set, every option but the
        -- note hides; each keeps its own hidden test otherwise.
        for key, option in next, pointOptions.args do
            if key ~= "untracked" then
                local ownHidden = option.hidden
                option.hidden = function(...)
                    if ClassResource:GetUntrackedReason() then return true end
                    if _G.type(ownHidden) == "function" then return ownHidden(...) end
                    return ownHidden
                end
            end
        end

        if bars then
            barOptions = {
                name = bars.name,
                desc = pageOff,
                type = "group",
                disabled = function(info)
                    return not RealUI:GetModuleEnabled(MODNAME)
                end,
                order = 20,
                args = {
                    width = {
                        name = L["HuD_Width"],
                        type = "input",
                        get = function(info) return tostring(ClassResource.db.class.bar.size.width) end,
                        set = function(info, value)
                            ClassResource.db.class.bar.size.width = ValidateOffset(value, 1, 5000)
                            ClassResource:SettingsUpdate("bar", "size")
                        end,
                        order = 1,
                    },
                    height = {
                        name = L["HuD_Height"],
                        type = "input",
                        get = function(info) return tostring(ClassResource.db.class.bar.size.height) end,
                        set = function(info, value)
                            ClassResource.db.class.bar.size.height = ValidateOffset(value, 1, 5000)
                            ClassResource:SettingsUpdate("bar", "size")
                        end,
                        order = 2,
                    },
                    position = {
                        name = L["General_Position"],
                        type = "group",
                        inline = true,
                        order = 3,
                        args = {
                            -- as the points group's (SP-D12)
                            anchorTo = {
                                name = L["General_AnchorTo"],
                                desc = L["General_AnchorToResourceDesc"],
                                type = "select",
                                values = ANCHOR_TO_VALUES,
                                sorting = ANCHOR_TO_ORDER,
                                get = function(info)
                                    return ClassResource.db.class.bar.position.anchorTo or "screen"
                                end,
                                set = function(info, value)
                                    FramePoint:SetAnchorTo(ClassResource, {"class", "bar", "position"}, value)
                                end,
                                order = 0,
                            },
                            point = {
                                name = L["General_AnchorPoint"],
                                type = "select",
                                values = RealUI.globals.anchorPoints,
                                get = function(info)
                                    for k,v in next, RealUI.globals.anchorPoints do
                                        if v == ClassResource.db.class.bar.position.point then return k end
                                    end
                                end,
                                set = function(info, value)
                                    ClassResource.db.class.bar.position.point = RealUI.globals.anchorPoints[value]
                                    FramePoint:RestorePosition(ClassResource)
                                end,
                                order = 1,
                            },
                            x = {
                                name = L["General_XOffset"],
                                desc = L["General_XOffsetDesc"],
                                type = "input",
                                dialogControl = "NumberEditBox",
                                get = function(info)
                                    return _G.tostring(ClassResource.db.class.bar.position.x)
                                end,
                                set = function(info, value)
                                    ClassResource.db.class.bar.position.x = round(_G.tonumber(value), 1)
                                    FramePoint:RestorePosition(ClassResource)
                                end,
                                order = 2,
                            },
                            y = {
                                name = L["General_YOffset"],
                                desc = L["General_YOffsetDesc"],
                                type = "input",
                                dialogControl = "NumberEditBox",
                                get = function(info) return _G.tostring(ClassResource.db.class.bar.position.y) end,
                                set = function(info, value)
                                    ClassResource.db.class.bar.position.y = round(_G.tonumber(value), 1)
                                    FramePoint:RestorePosition(ClassResource)
                                end,
                                order = 3,
                            },
                        }
                    }
                }
            }
        end

        optArgs.classresource = {
            name = L["Resource"],
            type = "group",
            childGroups = "tab",
            args = {
                enable = RealUI.NeedsReload({
                    name = L["General_Enabled"],
                    desc = L["General_EnabledDesc"]:format(L["Resource"]) .. "\n\n" .. L["Scope_ControlPerLayout"],
                    type = "toggle",
                    get = function(info)
                        return RealUI:GetModuleEnabled(MODNAME)
                    end,
                    set = function(info, value)
                        RealUI:SetModuleEnabled(MODNAME, value)
                    end,
                    order = 1,
                }),
                pageLocked = LockNote(3, pageOff, function() return not RealUI:GetModuleEnabled(MODNAME) end),
                lock = {
                    name = L["General_Lock"],
                    desc = L["General_LockDesc"],
                    type = "toggle",
                    disabled = function(info)
                        return not RealUI:GetModuleEnabled(MODNAME)
                    end,
                    get = function(info) return FramePoint:IsModLocked(ClassResource) end,
                    set = function(info, value)
                        if value then
                            FramePoint:LockMod(ClassResource)
                        else
                            FramePoint:UnlockMod(ClassResource)
                        end
                    end,
                    order = 2,
                },
                bars = barOptions,
                points = pointOptions,
            }
        }
    end
end

do -- The suite addons' pages
    -- Each addon's GetConfigOptions builds the content; its page, name and
    -- place are RealUI_Config's. All four load long before this file does. A
    -- page is always there: with the addon missing, off or standing down it
    -- says so and has no controls, and a builder that fails costs its own page.
    local function MountPage(key, name, folder, addonName, offText)
        local text
        local addon = _G.LibStub("AceAddon-3.0"):GetAddon(addonName, true)
        if addon and addon:IsEnabled() then
            local ok, page = _G.pcall(addon.GetConfigOptions, addon)
            if ok and page then
                page.name = name
                optArgs[key] = page
                return page
            end
            text = L["Pages_BuildError"]:format(folder)
            _G.geterrorhandler()(tostring(page))
        elseif addon then
            text = L["Pages_StandingDown"]:format(folder)
        elseif _G.C_AddOns.DoesAddOnExist(folder) then
            text = L["Pages_Off"]:format(folder)
        else
            text = L["Pages_NotInstalled"]:format(folder)
        end
        optArgs[key] = {
            name = name,
            type = "group",
            args = {
                off = {
                    name = offText and text .. "\n\n" .. offText or text,
                    type = "description",
                    fontSize = "medium",
                    order = 1,
                },
            },
        }
    end

    local suitePages = {
        { "actionbars", _G.ACTIONBARS_LABEL, "RealUI_ActionBars", "RealUIActionBars" },
        { "auras", L["Pages_Auras"], "RealUI_Auras", "RealUI_Auras", L["Pages_AurasOff"] },
        { "nameplates", L["Pages_Nameplates"], "RealUI_Nameplates", "RealUI_Nameplates" },
        { "tracker", L["Pages_Tracker"], "RealUI_Tracker", "RealUI_Tracker" },
    }
    if _G.C_AddOns.DoesAddOnExist("RealUI_Chat") then -- new in 4.5.0, a hand-made install may lack it
        suitePages[#suitePages + 1] = { "chat", _G.CHAT, "RealUI_Chat", "RealUI_Chat" }
    end
    for i = 1, #suitePages do
        local page = MountPage(_G.unpack(suitePages[i]))
        if page and page == optArgs.actionbars then
            page.args.layout = actionBarsLayout
            -- One switch for bar 6 (SP-D10), on the Layout tab.
            page.args.bar6.args.enabled = {
                name = L["ActionBars_NagaBarElsewhere"]:format(L["ActionBars_NagaBar"]),
                type = "description",
                fontSize = "medium",
                order = 1,
            }
        end
    end
end

debug("HuD Options")
