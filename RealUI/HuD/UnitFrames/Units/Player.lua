local _, private = ...

-- Libs --
local oUF = private.oUF


-- RealUI --
local RealUI = private.RealUI
local db

local UnitFrames = RealUI:GetModule("UnitFrames")
local CombatFader = RealUI:GetModule("CombatFader")
local FramePoint = RealUI:GetModule("FramePoint")

local PLAYER_CLASS = _G.UnitClassBase and _G.UnitClassBase('player')

-- B309: the totem timers in the aura rows' text style (B308, AuraStyle.lua):
-- the slots are 22 units, under the rows' 24, so the tiny number font with a
-- plain outline, as on the 20-unit aura icons. The timer is the Cooldown's own
-- countdown, which takes a named font object (SetCountdownFont), so one is
-- made from NumberFont_Shadow_Tiny (its face, size and shadow) plus OUTLINE.
local TOTEM_TIMER_FONT = "RealUI_TotemTimerFont"
local function GetTotemTimerFont()
    if not _G[TOTEM_TIMER_FONT] then
        local base = _G.NumberFont_Shadow_Tiny
        if not base then return nil end
        local fontObject = _G.CreateFont(TOTEM_TIMER_FONT)
        fontObject:CopyFontObject(base)
        local font, fontSize = base:GetFont()
        if font and fontSize then
            fontObject:SetFont(font, fontSize, "OUTLINE")
        end
    end
    return TOTEM_TIMER_FONT
end

-- B356: the timer where the aura rows' timers sit, not Blizzard's centre.
-- B360: that place is the aura rows' text placement (AuraStyle.lua), the
-- bottom right corner by default, so the totem timers move with the option.
-- The totem buttons are RealUI's own, not secure: re-anchored at any time.
local function PlaceTotemTimer(totem, placement)
    local cooldown = totem.Cooldown
    local countdown = cooldown and cooldown.GetCountdownFontString and cooldown:GetCountdownFontString()
    if not countdown then return end
    local point, x, y = "BOTTOM", 0, 1
    if RealUI.GetAuraTextAnchor then
        point, x, y = RealUI.GetAuraTextAnchor("time", placement)
    end
    countdown:ClearAllPoints()
    countdown:SetPoint(point, totem, point, x, y)
end

local function CreateTotems(parent)
    local container = _G.CreateFrame("Frame", nil, parent)
    container:SetPoint("TOPLEFT", parent, "BOTTOMLEFT", 10, -4)
    container:SetSize(4 * 22 + 3 * 3, 22) -- 4 icons * size + 3 gaps
    CombatFader:RegisterFrameForFade("UnitFrames", container)

    local Totems = {}
    for index = 1, 4 do
        local totem = _G.CreateFrame("Button", nil, container)
        totem:SetSize(22, 22)
        totem:SetPoint("TOPLEFT", container, "TOPLEFT", (index - 1) * 25, 0)

        local bg = totem:CreateTexture(nil, "BACKGROUND")
        bg:SetPoint("TOPLEFT", -1, 1)
        bg:SetPoint("BOTTOMRIGHT", 1, -1)
        bg:SetColorTexture(0, 0, 0)

        local icon = totem:CreateTexture(nil, "BORDER")
        icon:SetTexCoord(.08, .92, .08, .92)
        icon:SetAllPoints()
        totem.Icon = icon

        local cooldown = _G.CreateFrame("Cooldown", nil, totem, "CooldownFrameTemplate")
        cooldown:SetAllPoints()
        cooldown:SetDrawEdge(false)
        cooldown:SetDrawSwipe(true)
        local timerFont = GetTotemTimerFont()
        if timerFont and cooldown.SetCountdownFont then
            cooldown:SetCountdownFont(timerFont)
        end
        totem.Cooldown = cooldown
        PlaceTotemTimer(totem)

        Totems[index] = totem
    end
    if RealUI.RegisterAuraTextPlacementCallback then
        RealUI.RegisterAuraTextPlacementCallback(function(placement)
            for index = 1, #Totems do
                PlaceTotemTimer(Totems[index], placement)
            end
        end)
    end

    -- B247: oUF shows a slot when GetTotemInfo's haveTotem is true. On WoW
    -- Forever (classic totems) that means "you have a totem for this slot",
    -- not "one is down", so empty slots showed with stale "3m" timers.
    -- Blizzard's TotemFrame also requires duration > 0; do the same when both
    -- values are readable (both can be secret; oUF's alpha stays otherwise).
    function Totems:PostUpdate(slot, haveTotem)
        local _, _, _, duration = _G.GetTotemInfo(slot)
        if _G.issecretvalue(haveTotem) or _G.issecretvalue(duration) then return end
        local totem = self[_G.SHAMAN_TOTEM_PRIORITIES[slot]]
        if totem then
            totem:SetAlpha((haveTotem and duration and duration > 0) and 1 or 0)
        end
    end

    parent.Totems = Totems
end

UnitFrames.player = {
    create = function(dialog)
        if PLAYER_CLASS == 'SHAMAN' then
            CreateTotems(dialog)
        end

        --[[ Additional Power ]]--
        local AdditionalPower = _G.CreateFrame("StatusBar", nil, dialog.Power)
        AdditionalPower:SetStatusBarTexture(RealUI.textures.plain, "BORDER")
        AdditionalPower:SetStatusBarColor(0, 0, 0, 0.75)
        AdditionalPower:SetPoint("BOTTOMLEFT", dialog.Power, "TOPLEFT", 0, 0)
        AdditionalPower:SetPoint("BOTTOMRIGHT", dialog.Power, "TOPRIGHT", -dialog.Power:GetHeight(), 0)
        AdditionalPower:SetHeight(1)

        -- local bg = AdditionalPower:CreateTexture(nil, 'BACKGROUND')
        -- bg:SetAllPoints(AdditionalPower)
        -- bg:SetColorTexture(.2, .2, 1)

        -- function AdditionalPower.PostUpdate(this, cur, max)
        --     if cur == max then
        --         if this:IsVisible() then
        --             this:Hide()
        --         end
        --     else
        --         if not this:IsVisible() then
        --             this:Show()
        --         end
        --     end
        -- end

        AdditionalPower.colorPower = true
        AdditionalPower.displayPairs = {
            DRUID = {
                [_G.Enum.PowerType.LunarPower] = true,
                [_G.Enum.PowerType.Rage] = true,
                [_G.Enum.PowerType.Energy] = true,
            },
            PRIEST = {
                [_G.Enum.PowerType.Insanity] = true,
            },
            SHAMAN = {
                [_G.Enum.PowerType.Maelstrom] = true,
            },
        }

        dialog.AdditionalPower = AdditionalPower
        -- dialog.AdditionalPower.bg = bg

        --[[ PvP Timer ]]--
        local pvp = dialog.PvPIndicator
        pvp.text = pvp:CreateFontString(nil, "OVERLAY")
        -- Anchored after the name below (B380 follow-up).
        pvp.text:SetFontObject("SystemFont_Shadow_Med1_Outline")
        pvp.text:SetJustifyH("LEFT")
        pvp.text.frequentUpdates = 1
        dialog:Tag(pvp.text, "[realui:pvptimer]")

        --[[ Name ]]--
        -- B380: level and name over the health bar, in the target frame's
        -- font and name tag (Target.lua). The level is plain (white): a
        -- difficulty colour on your own level says nothing. Placed as the
        -- target's mirror (owner 2026-12-13, 4.3.3 checks): at the bar's
        -- outer (left) end, 12 in, growing towards the health text at the
        -- inner end. The PvP timer, which had that spot, follows the name.
        dialog.Name = dialog.overlay:CreateFontString(nil, "OVERLAY")
        dialog.Name:SetPoint("BOTTOMLEFT", dialog.Health, "TOPLEFT", 12, 2)
        dialog.Name:SetFontObject("SystemFont_Shadow_Med1_Outline")
        dialog.Name:SetJustifyH("LEFT")
        dialog:Tag(dialog.Name, "[level] [realui:name]")
        pvp.text:SetPoint("BOTTOMLEFT", dialog.Name, "BOTTOMRIGHT", 6, 0)

        --[[ Raid Group ]]--
        -- B380: the raid group ("G6", Tags.lua) under the health bar's outer
        -- end, left of the power bar's angled start. The combat and leader
        -- boxes (Shared.lua CreatePowerStatus) sit on that start, the leader
        -- box outermost, so the text hangs off the leader box. Empty outside
        -- a raid.
        dialog.RaidGroup = dialog.overlay:CreateFontString(nil, "OVERLAY")
        dialog.RaidGroup:SetPoint("RIGHT", dialog.LeaderIndicator, "LEFT", -2, 0)
        dialog.RaidGroup:SetFontObject("SystemFont_Shadow_Med1_Outline")
        dialog:Tag(dialog.RaidGroup, "[realui:group]")

        --[[ Raid Icon ]]--
        dialog.RaidTargetIndicator = dialog:CreateTexture(nil, "OVERLAY")
        dialog.RaidTargetIndicator:SetSize(20, 20)
        dialog.RaidTargetIndicator:SetPoint("BOTTOMLEFT", dialog, "TOPRIGHT", 10, 4)

        -- The player's private aura anchors are RealUI_Auras' (spec
        -- aura-setup-review, task 6.1, AS-D12 a: RealUI_Auras/Private.lua);
        -- the oUF PrivateAuras element is no longer used here.

        --[[ Class Resource ]]--
        RealUI:GetModule("ClassResource"):Setup(dialog, "player")

        -- The player's aura rows are RealUI_Auras' (spec aura-setup-review,
        -- task 4.1), drawn in its HuD placement; they reach this frame through
        -- AuraHost.lua.
    end,
    health = {
        leftVertex = 1,
        rightVertex = 4,
        point = "RIGHT",
        text = true,
    },
    power = {
        leftVertex = 2,
        rightVertex = 3,
        point = "RIGHT",
        text = true,
    },
    isBig = true,
}

-- Init
_G.tinsert(UnitFrames.units, function(...)
    db = UnitFrames.db.profile

    local player = oUF:Spawn("player", "RealUIPlayerFrame")
    player:SetPoint("RIGHT", "RealUIPositionersUnitFrames", "LEFT", db.positions[UnitFrames.layoutSize].player.x, db.positions[UnitFrames.layoutSize].player.y)
    player:RegisterEvent("PLAYER_FLAGS_CHANGED", player.AwayIndicator.Override)
    player:RegisterEvent("UPDATE_SHAPESHIFT_FORM", player.PostUpdate, true)
    FramePoint:PositionFrame(UnitFrames, player, {"profile", "units", "player", "framePoint"})
end)
