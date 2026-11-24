local _, private = ...

-- Libs --
local oUF = private.oUF

-- Libs --
local Base = _G.Aurora.Base
local Color = _G.Aurora.Color

-- RealUI --
local RealUI = private.RealUI
local UnitFrames = RealUI:GetModule("UnitFrames")
local FramePoint = RealUI:GetModule("FramePoint")

-- B56: HuD castbar colours (HuD/CastBars.lua), so boss casts read like the
-- target's. The uninterruptible tint is a texture whose alpha the engine sets
-- from the (possibly secret) notInterruptible flag.
local CAST_INTERRUPTIBLE = Color.Create(0.5, 1.0, 1.0)
local CAST_UNINTERRUPTIBLE = Color.Create(0.5, 0.0, 0.0)
local CASTBAR_HEIGHT = 10

local function SetCastTint(castbar, notInterruptible)
    _G.pcall(castbar.Tint.SetAlphaFromBoolean, castbar.Tint, notInterruptible, 1, 0)
end
local function PostCastStart(castbar, _, _, notInterruptible)
    SetCastTint(castbar, notInterruptible)
end
local function PostCastInterruptible(castbar, _, _, notInterruptible)
    SetCastTint(castbar, notInterruptible)
end

local function CreateCastbar(dialog)
    local Castbar = _G.CreateFrame("StatusBar", nil, dialog)
    Castbar:SetPoint("TOPLEFT", dialog, "BOTTOMLEFT", 0, -2)
    Castbar:SetPoint("TOPRIGHT", dialog, "BOTTOMRIGHT", 0, -2)
    Castbar:SetHeight(CASTBAR_HEIGHT)
    Castbar:SetStatusBarTexture(RealUI.textures.plain)
    Castbar:SetStatusBarColor(CAST_INTERRUPTIBLE:GetRGB())
    Base.SetBackdrop(Castbar, Color.black, 0.7)

    local Tint = Castbar:CreateTexture(nil, "ARTWORK", nil, 1)
    Tint:SetAllPoints(Castbar)
    Tint:SetColorTexture(CAST_UNINTERRUPTIBLE:GetRGB())
    Tint:SetAlpha(0)
    Castbar.Tint = Tint

    local Text = Castbar:CreateFontString(nil, "OVERLAY")
    Text:SetFontObject("SystemFont_Shadow_Small")
    Text:SetPoint("LEFT", Castbar, 2, 0)
    Text:SetPoint("RIGHT", Castbar, -30, 0)
    Text:SetJustifyH("LEFT")
    Text:SetWordWrap(false)
    Castbar.Text = Text

    local Time = Castbar:CreateFontString(nil, "OVERLAY")
    Time:SetFontObject("SystemFont_Shadow_Small")
    Time:SetPoint("RIGHT", Castbar, -2, 0)
    Castbar.Time = Time

    Castbar.PostCastStart = PostCastStart
    Castbar.PostCastInterruptible = PostCastInterruptible
    return Castbar
end

-- B56: which of the five is your target. UnitIsUnit can be secret, so the
-- engine resolves the border's alpha from it.
local function UpdateTargetHighlight(dialog)
    local highlight = dialog.TargetHighlight
    if not highlight then return end
    local unit = dialog.__unit
    local exists = unit and _G.UnitExists(unit)
    if _G.issecretvalue(exists) then exists = true end
    if not exists or not dialog.showTargetHighlight then
        highlight:SetAlpha(0)
        return
    end
    if not _G.pcall(highlight.SetAlphaFromBoolean, highlight, _G.UnitIsUnit(unit, "target"), 1, 0) then
        highlight:SetAlpha(0)
    end
end

local function CreateTargetHighlight(dialog)
    local highlight = _G.CreateFrame("Frame", nil, dialog)
    highlight:SetPoint("TOPLEFT", dialog, -2, 2)
    highlight:SetPoint("BOTTOMRIGHT", dialog, 2, -2)
    highlight:SetFrameLevel(dialog:GetFrameLevel())
    Base.SetBackdrop(highlight, Color.highlight, 0)
    highlight:SetBackdropBorderColor(Color.highlight:GetRGB())
    highlight:SetAlpha(0)
    dialog.TargetHighlight = highlight
    dialog.showTargetHighlight = UnitFrames.db.profile.boss.targetHighlight ~= false

    local function update() UpdateTargetHighlight(dialog) end
    dialog:RegisterEvent("PLAYER_TARGET_CHANGED", update, true)
    dialog:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT", update, true)
    dialog:HookScript("OnShow", update)
end
UnitFrames.UpdateBossTargetHighlight = UpdateTargetHighlight

UnitFrames.boss = {
    create = function(dialog)

        dialog.Health.text:SetPoint("LEFT", dialog.Health, 1, 0)
        dialog.Power.displayAltPower = true
        -- B56: optionally hide the power strip unless the encounter supplies
        -- alternative power (oUF 14.0.1 displayAltPowerOnly). Off by default —
        -- always-visible power keeps boss mana readable on drain/interrupt
        -- fights. oUF re-Shows the element on the next update when cleared.
        local bossDB = UnitFrames.db.profile.boss
        dialog.Power.displayAltPowerOnly = (bossDB and bossDB.altPowerOnly) or nil

        dialog.Name = dialog.Health:CreateFontString(nil, "OVERLAY")
        dialog.Name:SetPoint("RIGHT", dialog.Health, -1, 0)
        dialog.Name:SetFontObject("SystemFont_Shadow_Med1")
        dialog.Name:SetJustifyH("RIGHT")
        dialog:Tag(dialog.Name, "[realui:name]")

        dialog.RaidTargetIndicator = dialog:CreateTexture(nil, "OVERLAY")
        dialog.RaidTargetIndicator:SetSize(20, 20)
        dialog.RaidTargetIndicator:SetPoint("CENTER", dialog)

        -- The boss frames' aura rows are RealUI_Auras' (spec aura-setup-review,
        -- task 4.1). They hang on the side UnitFrames:GetAuraSide reports
        -- (AuraHost.lua), left of the frame today (B34, B56).
        bossDB = bossDB or {}

        -- B56: boss cast bar under the frame (the gap default makes room).
        -- oUF enables elements after this style function, so a disabled bar is
        -- kept aside rather than handed to oUF; RefreshUnits toggles it live.
        dialog._ruiCastbar = CreateCastbar(dialog)
        if bossDB.showCastbar ~= false then
            dialog.Castbar = dialog._ruiCastbar
        else
            dialog._ruiCastbar:Hide()
        end

        CreateTargetHighlight(dialog)
    end,
    health = {
        text = true,
    },
    power = {
    },
}

-- Init
_G.tinsert(UnitFrames.units, function()
    -- Frame 1 on UnitFrames:GetBossAnchor (the target frame under "target",
    -- the boss positioner under "edge"), frames 2 to 5 chained by
    -- ChainBossColumn: the placement RepositionFrames also uses
    -- (layout-blueprint 6.2). The spawn runs out of combat (oUF:Factory).
    -- The target frame spawns first (Units.xml loads before Groups.xml).
    -- The mover is registered with the group queue (Raid.lua), so in combat
    -- FramePoint's restore of a saved drag runs after PlaceBossColumn's queued
    -- placement, in order, and the saved position still wins.
    for i = 1, 5 do
        local boss = oUF:Spawn("boss" .. i, "RealUIBossFrame" .. i)
        if i == 1 then
            boss:SetPoint(UnitFrames:GetBossAnchor())
            FramePoint:PositionFrame(UnitFrames, boss, {"profile", "units", "boss", "framePoint"}, UnitFrames.QueueSecure)
        else
            UnitFrames:ChainBossColumn("boss")
        end
    end
end)
