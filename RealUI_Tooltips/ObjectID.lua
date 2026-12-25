local _, private = ...

-- Lua Globals --
-- luacheck: globals _G

-- Libs --
local Aurora = _G.Aurora
local Color = Aurora.Color

local Tooltips = private.Tooltips
local CanUseTooltip = private.CanUseTooltip
local ReadableString, ReadableNumber = private.ReadableString, private.ReadableNumber

local TooltipTypeEnums = _G.Enum.TooltipDataType
local TooltipTypes = {
    spell = "Spell",
    item = "Item",
    unit = "Creature",
    quest = "Quest",
}

local formatString = "%s ID: %d"
-- Per-tooltip state from RealUI_Tooltips.lua (weak table, not a tooltip field)
local tipID = private.tipID
local function AddToTooltip(tooltip, tooltipType, tooltipID)
    if not Tooltips.db.global.showIDs or tipID[tooltip] then return end

    tooltipID = ReadableNumber(tooltipID)
    if tooltipID then
        _G.GameTooltip_AddColoredLine(tooltip, formatString:format(tooltipType, tooltipID), Color.gray)
        tipID[tooltip] = tooltipID
        return true
    end
end

local function SetupDataTooltips(dataType, tooltipType)
    _G.TooltipDataProcessor.AddTooltipPostCall(dataType, function(tooltip, tooltipData)
        if CanUseTooltip(tooltip, tooltipData) then
            AddToTooltip(tooltip, tooltipType, tooltipData.id)
        end
    end)
end

local function SetupUnitTooltips()
    _G.TooltipDataProcessor.AddTooltipPostCall(TooltipTypeEnums.Unit, function(tooltip, tooltipData)
        if not CanUseTooltip(tooltip, tooltipData) then return end

        local guid = ReadableString(tooltipData.guid)
        if not guid then return end
        -- "Creature-0-server-instance-zone-ID-spawn"
        local guidType, _, _, _, _, creatureID = _G.strsplit("-", guid)
        if guidType == "Creature" or guidType == "Vehicle" then
            AddToTooltip(tooltip, TooltipTypes.unit, _G.tonumber(creatureID))
        end
    end)
end

local function SetupQuestTooltips()
    -- Blizzard has already shown this tooltip, so it needs a Show() to fit the line.
    local function QuestTooltipHook(sender, dialog, questID, isGroup)
        if AddToTooltip(_G.GameTooltip, TooltipTypes.quest, questID) then
            _G.GameTooltip:Show()
        end
    end

    _G.EventRegistry:RegisterCallback("TaskPOI.TooltipShown", QuestTooltipHook, Tooltips)
    _G.EventRegistry:RegisterCallback("QuestMapLogTitleButton.OnEnter", QuestTooltipHook, Tooltips)
    _G.EventRegistry:RegisterCallback("OnQuestBlockHeader.OnEnter", QuestTooltipHook, Tooltips)
end

-- Always set up; the option is read for each tooltip.
function private.SetupIDTips()
    SetupDataTooltips(TooltipTypeEnums.Item, TooltipTypes.item)
    SetupDataTooltips(TooltipTypeEnums.Spell, TooltipTypes.spell)
    SetupDataTooltips(TooltipTypeEnums.UnitAura, TooltipTypes.spell)
    SetupUnitTooltips()
    SetupQuestTooltips()
end
