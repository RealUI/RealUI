local _, private = ...

-- Libs --
local oUF = private.oUF

-- RealUI --
local RealUI = private.RealUI
local db

local UnitFrames = RealUI:GetModule("UnitFrames")
local FramePoint = RealUI:GetModule("FramePoint")
UnitFrames.target = {
    create = function(dialog)
        dialog.Name = dialog.overlay:CreateFontString(nil, "OVERLAY")
        dialog.Name:SetPoint("BOTTOMRIGHT", dialog.Health, "TOPRIGHT", -12, 2)
        dialog.Name:SetFontObject("SystemFont_Shadow_Med1_Outline")
        dialog:Tag(dialog.Name, "[realui:level] [realui:name]")

        dialog.RaidTargetIndicator = dialog:CreateTexture(nil, "OVERLAY")
        dialog.RaidTargetIndicator:SetSize(20, 20)
        dialog.RaidTargetIndicator:SetPoint("BOTTOMRIGHT", dialog, "TOPLEFT", -10, 4)

        dialog.Threat = dialog.overlay:CreateFontString(nil, "OVERLAY")
        dialog.Threat:SetPoint("TOPRIGHT", dialog, "TOPLEFT", -10, -18)
        dialog.Threat:SetFontObject("SystemFont_Shadow_Med1_Outline")
        dialog:Tag(dialog.Threat, "[realui:threat]")

        -- Not "Range": that is oUF's range fader, which would take the text for
        -- its settings and change the whole frame's opacity (B450).
        dialog.RangeText = dialog.overlay:CreateFontString(nil, "OVERLAY")
        dialog.RangeText:SetPoint("TOPRIGHT", dialog, "TOPLEFT", -10, -4)
        dialog.RangeText:SetFontObject("SystemFont_Shadow_Med1_Outline")
        dialog.RangeText.frequentUpdates = true
        dialog:Tag(dialog.RangeText, "[realui:range]")

        -- No PrivateAuras element here: private aura anchors for external
        -- units ("target", "focus", "boss") crash Blizzard's aura code since
        -- the 2026-07-21 client patch — see known-wow-ui-bugs.md #5.

        -- The target's aura rows are RealUI_Auras' (spec aura-setup-review,
        -- task 4.1); they reach this frame through AuraHost.lua.
    end,
    health = {
        leftVertex = 2,
        rightVertex = 3,
        point = "LEFT",
        text = true,
    },
    power = {
        leftVertex = 1,
        rightVertex = 4,
        point = "LEFT",
        text = true,
    },
    isBig = true,
}

-- Init
_G.tinsert(UnitFrames.units, function(...)
    db = UnitFrames.db.profile

    local target = oUF:Spawn("target", "RealUITargetFrame")
    target:SetPoint("LEFT", "RealUIPositionersUnitFrames", "RIGHT", db.positions[UnitFrames.layoutSize].target.x, db.positions[UnitFrames.layoutSize].target.y)
    FramePoint:PositionFrame(UnitFrames, target, {"profile", "units", "target", "framePoint"})
end)
