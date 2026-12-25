local _, private = ...
local AB = private.AB
local L = private.L

--[[ The six bars + bar 1's paging state driver.

     PAGE_MAP is data (spec req 3.1). The generic map covers Blizzard's
     bonusbar mechanics for every class (Druid forms, Rogue stealth, etc. all
     surface as bonusbar pages); per-class entries exist for the cases where a
     distinct page beyond the bonusbar default is wanted. Verified per class
     in-game (task 4 checkpoint). ]]--

-- Special pages come from the client, not folklore: our buttons map page N
-- straight to action slots (N-1)*12+i, so the conditionals MUST resolve to
-- the real special pages — vehicle/possess 12, override 14, temp-shapeshift
-- 17 (skyriding is bonusbar 5 -> page 11). Wrong numbers here leave the bar
-- stuck on page 1 with empty special slots (the "flight bar doesn't swap"
-- symptom). Read from C_ActionBar: the bare globals are Blizzard_Deprecated
-- shims, nil when loadDeprecationFallbacks is off.
local function BuildCommonMap()
    local ActionBar = _G.C_ActionBar
    local vehicle = ActionBar.GetVehicleBarIndex() or 12
    local override = ActionBar.GetOverrideBarIndex() or 14
    local tempShapeshift = ActionBar.GetTempShapeshiftBarIndex() or 17
    return ("[overridebar]%d;[possessbar]%d;[vehicleui]%d;[shapeshift]%d;"):format(
            override, vehicle, vehicle, tempShapeshift)
        .. "[bonusbar:5]11;[bonusbar:1]7;[bonusbar:2]8;[bonusbar:3]9;[bonusbar:4]10;"
        .. "[bar:2]2;[bar:3]3;[bar:4]4;[bar:5]5;[bar:6]6;1"
end

local function GetPageMap()
    local common = BuildCommonMap()
    local _, class = _G.UnitClass("player")
    if class == "DRUID" then
        -- Prowl gets its own page on top of cat form (classic RealUI/KUI
        -- muscle memory); everything else rides the generic bonusbar map.
        return "[bonusbar:1,stealth]8;" .. common
    end
    return common
end

function private.BuildBars()
    for id = 1, private.NUM_BARS do
        if not AB.bars[id] then
            AB.bars[id] = private.CreateBar(id)
        end
    end

    -- Bar 1 paging: canonical LAB header pattern — the driver flips the
    -- header's state, the snippet pushes it to the children.
    local bar1 = AB.bars[1]
    bar1:SetAttribute("_onstate-page", [[
        self:SetAttribute("state", newstate)
        control:ChildUpdate("state", newstate)
    ]])
    _G.RegisterStateDriver(bar1, "page", GetPageMap())
end

function private.ApplyAllBars()
    for id = 1, private.NUM_BARS do
        if AB.bars[id] then
            AB.bars[id]:ApplyConfig()
        end
    end
end

function private.RefreshBar(id)
    private.QueueSecure(function()
        if AB.bars[id] then
            AB.bars[id]:ApplyConfig()
        end
        -- B350: a right stance column hangs from a centre bar, so a change to
        -- bars 1-3 (a Free drop or X/Y edit, Reset, size, buttons, scale) can
        -- move it; bar 6 re-steps past it (Integration.lua).
        -- B313 follow-up: first the column itself is re-pointed on its bar,
        -- which re-measures the extra action button against it and lets the
        -- raid block re-decide its side (StancePetBar.lua ReplaceStanceColumn).
        if id <= 3 then
            if private.ReplaceStanceColumn then
                private.ReplaceStanceColumn()
            end
            if private.StepNagaPastStance then
                private.StepNagaPastStance()
            end
        end
    end)
end

--- Public wrapper: RealUI's ActionBars module delegates its wizard-driven
--- Naga toggle through this (it has no access to `private`).
function AB:RefreshBar(id)
    private.RefreshBar(id)
end

--[[ Button lock: the game's own "Lock Action Bars" setting, mirrored.

     Blizzard buttons check `lockActionBars` on every drag and only let an
     action leave the bar while the Pick Up Action key (PICKUPACTION, Shift by
     default) is held. LAB buttons never read that setting — they read a
     `buttonlock` attribute per button, which Bartender4 used to set from its
     own profile option. Nothing set it after the BT4 removal, so every RealUI
     button was permanently unlocked and a stray drag in combat lost the spell.

     No RealUI option of its own: the attribute follows the game setting, so
     the one checkbox the user can already see is the one that counts, and the
     modifier is whatever they chose there. The secure drag handler honours
     the same modifier. Attribute writes are secure state — callers queue. ]]--

function private.IsActionBarLocked()
    local Settings = _G.Settings
    if Settings and Settings.GetValue then
        local ok, value = _G.pcall(Settings.GetValue, "lockActionBars")
        if ok and value ~= nil then
            return value and true or false
        end
    end
    return _G.GetCVarBool("lockActionBars") and true or false
end

function private.ApplyButtonLock()
    local locked = private.IsActionBarLocked()
    for id = 1, private.NUM_BARS do
        local bar = AB.bars[id]
        if bar then
            for i = 1, 12 do
                local button = bar.buttons[i]
                if button then
                    button:SetAttribute("buttonlock", locked)
                end
            end
        end
    end
end

--[[ ExtraActionButton / ZoneAbility: anchored to the left of bar 1, stacked
     outward (parity with the old RealUI arrangement, which anchored them to
     BT4Bar1 — a path that died with Bartender4). The EditMode-managed
     CONTAINER stays wherever the template put it; we re-anchor the child
     buttons, exactly as the old module did. ]]--

--[[ B313: a left stance column can stand where the button would (Center 4
     with three forms or more, or bar 1 lowest when the order is reversed).
     Then the button keeps its anchor on bar 1 and only its x offset grows, so
     its right edge stands `pad` left of the column. Measured from the frames
     in screen pixels (the bars, the column and the button can each have
     their own scale), against the spot the button takes today; the row, the
     right column, a dragged column or a column out of the way change
     nothing. StancePetBar.lua re-runs this whenever the column is placed or
     rebuilt. ]]--
local function ExtraButtonX(bar1, eab, pad)
    local column = private.GetLeftStanceColumn and private.GetLeftStanceColumn()
    if not column then return -pad end
    local bs, cs, es = bar1:GetEffectiveScale(), column:GetEffectiveScale(), eab:GetEffectiveScale()
    local barLeft, barBottom = bar1:GetLeft(), bar1:GetBottom()
    local left, right, bottom, top = column:GetLeft(), column:GetRight(), column:GetBottom(), column:GetTop()
    if not (barLeft and left) then return -pad end
    barLeft, barBottom = barLeft * bs, barBottom * bs
    left, right, bottom, top = left * cs, right * cs, bottom * cs, top * cs
    local eabRight = barLeft - pad * es
    local eabLeft = eabRight - eab:GetWidth() * es
    local eabTop = barBottom + eab:GetHeight() * es
    if eabLeft < right and eabRight > left and barBottom < top and eabTop > bottom then
        return _G.math.min(-pad, (left - barLeft) / es - pad)
    end
    return -pad
end

function private.ApplyExtraButtons()
    if not AB.db.profile.moveExtraButton then return end
    local bar1 = AB.bars[1]
    if not bar1 then return end
    local pad = 4

    local eab = _G.ExtraActionButton1
    if eab then
        _G.pcall(function()
            local x = ExtraButtonX(bar1, eab, pad)
            eab:ClearAllPoints()
            eab:SetPoint("BOTTOMRIGHT", bar1, "BOTTOMLEFT", x, 0)
        end)
    end
    local zone = _G.ZoneAbilityFrame and _G.ZoneAbilityFrame.SpellButtonContainer
    if zone then
        _G.pcall(function()
            zone:ClearAllPoints()
            if eab then
                zone:SetPoint("TOPRIGHT", eab, "TOPLEFT", -pad, 0)
            else
                zone:SetPoint("BOTTOMRIGHT", bar1, "BOTTOMLEFT", -pad, 0)
            end
        end)
    end
end

--[[ Task 4.2: vehicle-exit button with independent position/scale.

     `MainMenuBarVehicleLeaveButton` is an EditMode SYSTEM frame (parented to
     MainActionBar, EditModeVehicleLeaveButtonSystemTemplate), so EditMode
     re-anchors it on every layout apply — the same stomp that took the
     Omnium Folio button (B68) and the LFG eye (B29). Cure is the same:
     re-assert our placement from a hooksecurefunc on the frame's own
     position updater, plus the layout/login events.

     Visibility stays Blizzard's (UpdateShownState / CanExitVehicle) — we only
     own where it sits and how big it is. Position/scale come from the
     `Vehicle` namespace that Defaults.lua has carried unused until now. ]]--

local vehicleHooked = false

-- B281: the hooks below fire inside Edit Mode's own pass over its systems, so
-- they only ask for the re-apply; it runs on the next frame, once, outside
-- Blizzard's execution.
local vehiclePending = false
local function RequestVehicleButton()
    if vehiclePending then return end
    vehiclePending = true
    _G.C_Timer.After(0, function()
        vehiclePending = false
        private.QueueSecure(private.ApplyVehicleButton)
    end)
end

function private.ApplyVehicleButton()
    local button = _G.MainMenuBarVehicleLeaveButton
    if not button then return end

    local db = AB.dbVehicle and AB.dbVehicle.profile
    if not db or not db.enabled then return end

    local pos = db.position or {}
    _G.pcall(function()
        -- REPARENT FIRST, and this is load-bearing: Blizzard declares this
        -- button as parent="MainActionBar" (Blizzard_ActionBar/Shared/
        -- VehicleLeaveButton.xml:4), and HideBlizzardBars() parks MainActionBar
        -- on the hidden blizzHider frame. A child of a hidden frame never
        -- renders no matter what UpdateShownState() does, so the button was
        -- unreachable in every vehicle. Anchoring alone was not enough — we
        -- already point at UIParent, but the PARENT chain is what hides it.
        if button:GetParent() ~= _G.UIParent then
            button:SetParent(_G.UIParent)
        end
        button:ClearAllPoints()
        button:SetPoint(pos.point or "TOPRIGHT", _G.UIParent,
            pos.point or "TOPRIGHT", pos.x or -36, pos.y or -59.5)
        button:SetScale(db.scale or 0.84)
    end)

    if not vehicleHooked then
        vehicleHooked = true
        -- EditMode calls UpdateSystemSettingFrameposition/UpdateMagnetismRegistration
        -- on its system frames; hook whichever exists so our anchor wins the
        -- last write without us fighting the frame every OnUpdate.
        for _, method in _G.next, {"UpdateSystemSettingFramePosition", "ApplySystemAnchor", "UpdateShownState"} do
            if type(button[method]) == "function" then
                _G.hooksecurefunc(button, method, RequestVehicleButton)
            end
        end
    end
end

-- Naga bar (bar 6) toggle — behavior parity with the RealUI /naga command.
-- B272: one choice for the character, so it switches bar 6 on both layout
-- profiles (Placement.lua SetBarEnabledAllLayouts), not the active one only.
_G.SLASH_REALUIABNAGA1 = "/naga"
_G.SlashCmdList.REALUIABNAGA = function()
    local db = AB.dbActionBars and AB.dbActionBars.profile.actionbars[6]
    if not db then return end
    local _, written = private.SetBarEnabledAllLayouts(6, not db.enabled)
    -- Sorted for the chat line, so it reads the same on every layout (the
    -- list comes back with the active profile first).
    _G.table.sort(written)
    -- B151: "Naga" is bar 6's Bartender-numbering name (see Options.lua).
    local label = (private.GetPageLayout() == "bartender") and L["Bars_Naga"] or L["Bars_Bar"]:format(6)
    _G.print("|cff30d0ffRealUI ActionBars|r: " .. L[db.enabled and "Chat_BarOn" or "Chat_BarOff"]:format(label,
        _G.table.concat(written, ", ")))
end
