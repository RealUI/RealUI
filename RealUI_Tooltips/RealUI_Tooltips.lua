local _, private = ...

-- Lua Globals --
-- luacheck: globals _G next tinsert type wipe

-- Libs --
local Aurora = _G.Aurora
local Color = Aurora.Color

-- RealUI --
local RealUI = _G.RealUI
local L = RealUI.L
--local FramePoint = RealUI:GetModule("FramePoint")
--local round = RealUI.Round

local Tooltips = RealUI:NewModule("Tooltips", "AceEvent-3.0")
private.Tooltips = Tooltips

local defaults = {
    global = {
        showTitles = true,
        showRealm = false,
        showIDs = false,
        showTransmog = true,
        multiTip = true,
        currency = {},
        position = {
            -- HT-D6 b: new keys; the pre-12.0 atCursor/x/y/point are never read.
            cursor = {
                enabled = false,
                side = "RIGHT", -- ANCHOR_CURSOR_RIGHT or ANCHOR_CURSOR_LEFT
                x = 0,
                y = 0,
            },
        }
    }
}

local normalFont = _G.NORMAL_FONT_COLOR
local classificationTypes = {
    elite = "+",
    rare = " |cff6699ffR|r",
    rareelite = " |cff6699ffR+|r",
    worldboss = (" |cffFF0000%s|r"):format(_G.BOSS)
}

--[[ Per-tooltip state, in weak-keyed tables owned by RealUI, never as fields on
     the tooltip (tracker taint doctrine R1). Shared with ObjectID.lua and
     Currency.lua, which load after this file. ]]
local ourTooltips = _G.setmetatable({}, {__mode = "k"})  -- tooltips passed to HookTooltip
local tipID = _G.setmetatable({}, {__mode = "k"})        -- tooltip -> ID line already added
local factionIcons = _G.setmetatable({}, {__mode = "k"}) -- tooltip -> faction icon texture
private.tipID = tipID

--[[ B416. Everything below runs from TooltipDataProcessor post-calls, after
     Blizzard has drawn the lines and before it shows and sizes the tooltip, so
     no Show() is needed. The rules:
     - no pre-calls, and nothing written into tooltipData or its lines: they are
       Blizzard's own tables and its code reads them again afterwards;
     - a value is checked with isSecret before anything else is done with it, and
       one we may not read leaves Blizzard's text as it is;
     - only the tooltips in HookTooltip's list. The item upgrade previews and the
       reward tooltips on map pins are not ours to add to. (Hovering the item or
       the cost in the upgrade window is GameTooltip, so lines are added there.) ]]
local function CanUseTooltip(tooltip, tooltipData)
    if RealUI.isSecret(tooltip) or not ourTooltips[tooltip] or tooltip:IsForbidden() then
        return false
    end
    return not RealUI.isSecret(tooltipData) and type(tooltipData) == "table"
end
private.CanUseTooltip = CanUseTooltip

local function ReadableString(value)
    if not RealUI.isSecret(value) and type(value) == "string" and value ~= "" then
        return value
    end
end
local function ReadableNumber(value)
    if not RealUI.isSecret(value) and type(value) == "number" then
        return value
    end
end
private.ReadableString, private.ReadableNumber = ReadableString, ReadableNumber

local function IsNonSecretTrue(value)
    return not RealUI.isSecret(value) and value == true
end

local function IsUnitIdentitySecret(unit)
    return _G.C_Secrets and _G.C_Secrets.ShouldUnitIdentityBeSecret and _G.C_Secrets.ShouldUnitIdentityBeSecret(unit)
end

-- These return nil for what cannot be read; the caller then changes nothing.
local function GetUnitColor(unit)
    if IsNonSecretTrue(_G.UnitPlayerControlled(unit)) then
        local _, class = _G.UnitClass(unit)
        class = ReadableString(class)
        return class and _G.CUSTOM_CLASS_COLORS[class]
    elseif IsNonSecretTrue(_G.UnitIsTapDenied(unit)) then
        return Color.gray
    end

    local reaction = ReadableNumber(_G.UnitReaction(unit, "player"))
    return reaction and _G.FACTION_BAR_COLORS[reaction]
end
local function GetUnitName(unit)
    if IsUnitIdentitySecret(unit) then return end

    local unitName, server = _G.UnitName(unit)
    unitName, server = ReadableString(unitName), ReadableString(server)
    if not unitName or not IsNonSecretTrue(_G.UnitIsPlayer(unit)) then
        return unitName
    end

    if Tooltips.db.global.showTitles then
        unitName = ReadableString(_G.UnitPVPName(unit)) or unitName
    end
    if server then
        if Tooltips.db.global.showRealm then
            unitName = unitName.."-"..server
        else
            local relationship = ReadableNumber(_G.UnitRealmRelationship(unit))
            if relationship == _G.LE_REALM_RELATION_VIRTUAL then
                unitName = unitName.._G.INTERACTIVE_SERVER_LABEL
            elseif relationship == _G.LE_REALM_RELATION_COALESCED then
                unitName = unitName.._G.FOREIGN_SERVER_LABEL
            end
        end
    end

    return unitName
end

local function GetUnitType(unit, isBattlePet)
    if IsNonSecretTrue(_G.UnitIsPlayer(unit)) then
        local race = ReadableString((_G.UnitRace(unit)))
        local class = ReadableString((_G.UnitClass(unit)))
        local color = GetUnitColor(unit)
        if race and class and color then
            return ("%s |c%s%s|r"):format(race, RealUI.GetColorString(color), class)
        end
    elseif isBattlePet then
        local petType = ReadableNumber(_G.UnitBattlePetType(unit))
        return petType and _G["BATTLE_PET_NAME_"..petType]
    else
        return ReadableString((_G.UnitCreatureType(unit)))
    end
end
local function GetBattlePetColor(level)
    local teamLevel = ReadableNumber(_G.C_PetJournal.GetPetTeamAverageLevel())
    if not teamLevel then
        --If you unlocked pet battles but have no team, level ranges are meaningless so make them grey
        return _G.QuestDifficultyColors.header
    elseif teamLevel < level then
        --add 2 to the min level because it's really hard to fight higher level pets
        return _G.GetRelativeDifficultyColor(teamLevel, level + 2)
    elseif teamLevel > level then
        return _G.GetRelativeDifficultyColor(teamLevel, level)
    end
    --if your team is in the level range, no need to call the function, just make it yellow
    return _G.QuestDifficultyColors.difficult
end
-- hasType, hasDead: Blizzard drew these on lines of their own, so they are not repeated.
local function GetLevelText(unit, hasType, hasDead)
    local isBattlePet = IsNonSecretTrue(_G.UnitIsBattlePet(unit))
    local level
    if isBattlePet then
        level = ReadableNumber(_G.UnitBattlePetLevel(unit))
    else
        level = ReadableNumber(_G.UnitEffectiveLevel(unit)) -- as on the unit frames
    end
    if not level then return end

    local color
    if level <= 0 then
        level, color = "??", _G.QuestDifficultyColors.impossible
    elseif isBattlePet then
        color = GetBattlePetColor(level)
    else
        color = RealUI.GetCreatureDifficultyColor(level)
    end

    local classification = ReadableString(_G.UnitClassification(unit))
    local text = ("|c%s%s%s|r"):format(RealUI.GetColorString(color), level, classification and classificationTypes[classification] or "")

    local unitType
    if not hasType then
        unitType = GetUnitType(unit, isBattlePet)
        if not unitType then return end
    elseif IsNonSecretTrue(_G.UnitIsPlayer(unit)) then
        -- A player's own line has the specialization and class, not the race.
        unitType = ReadableString((_G.UnitRace(unit)))
        if not unitType then return end
    end
    if unitType then
        text = text.." "..unitType
    else
        -- The creature type is on the next line: no number on its own.
        text = _G.LEVEL.." "..text
    end
    if not hasDead and IsNonSecretTrue(_G.UnitIsDeadOrGhost(unit)) then
        text = ("%s |cffCCCCCC%s|r"):format(text, _G.DEAD)
    end
    return text
end

local Scripts = {}
function private.AddHook(name, func)
    if not Scripts[name] then
        Scripts[name] = {}
    end
    tinsert(Scripts[name], func)
end
function private.HookTooltip(tooltip)
    ourTooltips[tooltip] = true

    for scriptName, funcs in next, Scripts do
        tooltip:HookScript(scriptName, function(...)
            for i = 1, #funcs do
                funcs[i](tooltip)
            end
        end)
    end
end

local factionIcon = {
    Alliance = {
        texture = "pvpqueue-sidebar-honorbar-badge-alliance",
        width = 27,
        height = 32,
    },
    Horde = {
        texture = "pvpqueue-sidebar-honorbar-badge-horde",
        width = 27,
        height = 32,
    },
    Neutral = {
        texture = "UI-HUD-UnitFrame-Player-PVP-FFAIcon",
        width = 24,
        height = 38,
    },
}

-- On a frame of our own: a texture on the tooltip itself would be among the
-- regions Blizzard walks through (NarratableTooltipMixin). It shares the
-- tooltip's level, so the icon stays under the text.
local function UpdateFactionIcon(tooltip, unit)
    local icon = factionIcons[tooltip]
    if not IsNonSecretTrue(_G.UnitIsPVP(unit)) then
        if icon then icon:Hide() end
        return
    end

    if not icon then
        local frame = _G.CreateFrame("Frame", nil, tooltip)
        frame:SetAllPoints(tooltip)
        frame:SetUsingParentLevel(true)
        icon = frame:CreateTexture(nil, "BORDER")
        -- Level with the name, and clear of the text (B449).
        icon:SetPoint("RIGHT", tooltip:GetLeftLine(1), "LEFT", -1, 0)
        factionIcons[tooltip] = icon
    end

    local faction = ReadableString((_G.UnitFactionGroup(unit)))
    local iconInfo = faction and factionIcon[faction] or factionIcon.Neutral
    icon:SetAtlas(iconInfo.texture)
    icon:SetSize(iconInfo.width, iconInfo.height)
    icon:Show()
end

local LineTypeEnums = _G.Enum.TooltipDataLineType
local TooltipTypeEnums = _G.Enum.TooltipDataType

-- The lines we care about, found by type. The guild line has no type of its
-- own: EditUnitLines checks the first untyped line between name and level.
local unitLines = {}
local function FindUnitLines(tooltipData)
    wipe(unitLines)
    local lines = tooltipData.lines
    if RealUI.isSecret(lines) or type(lines) ~= "table" then return unitLines end

    for i = 1, #lines do
        local lineData = lines[i]
        if not RealUI.isSecret(lineData) and type(lineData) == "table" then
            local lineType = ReadableNumber(lineData.type)
            if lineType == LineTypeEnums.UnitName then
                unitLines.name = unitLines.name or lineData
            elseif lineType == LineTypeEnums.UnitLevel then
                unitLines.level = unitLines.level or lineData
            elseif lineType == LineTypeEnums.UnitType then
                unitLines.hasType = true
            elseif lineType == LineTypeEnums.UnitDead then
                unitLines.hasDead = true
            elseif lineType == LineTypeEnums.UnitCriteriaProgress then
                unitLines.hasProgress = true
            elseif lineType == LineTypeEnums.None and unitLines.name and not unitLines.level then
                unitLines.untyped = unitLines.untyped or lineData
            end
        end
    end
    return unitLines
end

local function EditLine(tooltip, lineData, text, color)
    -- A line without text draws nothing, and lineIndex is then its neighbour's.
    if not ReadableString(lineData.leftText) then return end
    local index = ReadableNumber(lineData.lineIndex)
    if not index or index < 1 or index > tooltip:NumLines() then return end

    local fontString = tooltip:GetLeftLine(index)
    local drawn = fontString and fontString:GetText()
    -- Still the line the data describes: never another one, never twice
    if RealUI.isSecret(drawn) or drawn ~= lineData.leftText then return end
    if text then
        fontString:SetText(text)
    end
    if color then
        fontString:SetTextColor(color.r, color.g, color.b)
    end
end

--[[ TT-D1: the only place that changes lines Blizzard has drawn. With this off,
     RealUI only adds lines. Not an option: `/realdev tooltipcheck edits` turns
     it off and on for the session. ]]
local editBlizzardLines = true
function Tooltips:LineEdits(enabled)
    if enabled ~= nil then
        editBlizzardLines = enabled
    end
    return editBlizzardLines
end
local function EditUnitLines(tooltip, unit, lines)
    if not editBlizzardLines or tooltip ~= _G.GameTooltip or IsUnitIdentitySecret(unit) then return end

    local isPlayer = IsNonSecretTrue(_G.UnitIsPlayer(unit))
    EditLine(tooltip, lines.name, isPlayer and GetUnitName(unit), GetUnitColor(unit))

    if isPlayer and lines.untyped and lines.level then
        local guild, rank = _G.GetGuildInfo(unit)
        guild, rank = ReadableString(guild), ReadableString(rank)
        local lineText = ReadableString(lines.untyped.leftText)
        if guild and rank and lineText and lineText:find(guild, 1, true) then
            EditLine(tooltip, lines.untyped, ("|cffffffb3<%s>|r |cff00E6A8%s|r"):format(guild, rank))
        end
    end

    if lines.level then
        local levelText = GetLevelText(unit, lines.hasType, lines.hasDead)
        if levelText then
            EditLine(tooltip, lines.level, levelText)
        end
    end
end

local function AddTargetLine(tooltip, unit)
    local target = unit.."target"
    if not IsNonSecretTrue(_G.UnitExists(target)) then return end

    local text
    local canCompare = not _G.C_Secrets or not _G.C_Secrets.CanCompareUnitTokens or _G.C_Secrets.CanCompareUnitTokens(target, "player")
    if canCompare and IsNonSecretTrue(_G.UnitIsUnit(target, "player")) then
        text = ("|cffff0000%s|r"):format("> ".._G.YOU.." <")
    else
        text = GetUnitName(target)
    end

    if text then
        _G.GameTooltip_AddColoredDoubleLine(tooltip, _G.TARGET, text, normalFont, GetUnitColor(target) or Color.white, false)
    end
end

-- TT-D3: what a kill adds to a dungeon's enemy forces. The game returns nothing
-- for other units, and secret values where unit identity is restricted.
local function AddEnemyForcesLine(tooltip, unit)
    local GetValues = _G.C_ScenarioInfo.GetUnitCriteriaProgressValues
    if not GetValues then return end

    local _, percent, percentText = GetValues(unit)
    percent, percentText = ReadableNumber(percent), ReadableString(percentText)
    if percent and percent > 0 and percentText then
        if not percentText:find("%", 1, true) then
            percentText = percentText.."%"
        end
        _G.GameTooltip_AddColoredDoubleLine(tooltip, L["Tooltips_EnemyForces"], percentText, normalFont, Color.white, false)
    end
end

_G.TooltipDataProcessor.AddTooltipPostCall(TooltipTypeEnums.Unit, function(tooltip, tooltipData)
    if not CanUseTooltip(tooltip, tooltipData) then return end

    local lines = FindUnitLines(tooltipData)
    local unit = lines.name and ReadableString(lines.name.unitToken)
    if not unit then return end

    EditUnitLines(tooltip, unit, lines)
    UpdateFactionIcon(tooltip, unit)
    AddTargetLine(tooltip, unit)
    if not lines.hasProgress then
        AddEnemyForcesLine(tooltip, unit)
    end
end)

local TRANSMOGRIFY_TOOLTIP_APPEARANCE_KNOWN_CHECKMARK = "|A:common-icon-checkmark:16:16:0:-1|a ".._G.TRANSMOGRIFY_TOOLTIP_APPEARANCE_KNOWN;
local function GetItemLink(tooltipData)
    local guid = ReadableString(tooltipData.guid)
    local link = guid and ReadableString(_G.C_Item.GetItemLinkByGUID(guid))
    return link or ReadableString(tooltipData.hyperlink)
end
local function CanCollectAppearance(appearanceID, sourceInfo)
    local hasItemData, canCollect = _G.C_TransmogCollection.AccountCanCollectSource(appearanceID)
    if not canCollect then
        local invSlot = _G.C_Transmog.GetSlotForInventoryType(sourceInfo.invType)
        if invSlot == _G.INVSLOT_MAINHAND or invSlot == _G.INVSLOT_OFFHAND then
            local pairedID = _G.C_TransmogCollection.GetPairedArtifactAppearance(appearanceID)
            if pairedID then
                hasItemData, canCollect = _G.C_TransmogCollection.AccountCanCollectSource(pairedID)
            end
        end
    end
    return hasItemData, canCollect
end
_G.TooltipDataProcessor.AddTooltipPostCall(TooltipTypeEnums.Item, function(tooltip, tooltipData)
    if not CanUseTooltip(tooltip, tooltipData) or not Tooltips.db.global.showTransmog then return end

    -- The dressing room's own list says it already.
    local owner = tooltip:GetOwner()
    local detailsPanel = _G.DressUpFrame and _G.DressUpFrame.CustomSetDetailsPanel
    if detailsPanel and owner and not owner:IsForbidden() and owner:GetParent() == detailsPanel then
        return
    end

    local link = GetItemLink(tooltipData)
    if not link then return end
    local _, appearanceID = _G.C_TransmogCollection.GetItemInfo(link)
    local sourceInfo = appearanceID and _G.C_TransmogCollection.GetSourceInfo(appearanceID)
    if not sourceInfo then return end

    if _G.C_TransmogCollection.PlayerHasTransmog(sourceInfo.itemID, sourceInfo.itemModID) then
        _G.GameTooltip_AddColoredLine(tooltip, TRANSMOGRIFY_TOOLTIP_APPEARANCE_KNOWN_CHECKMARK , _G.GREEN_FONT_COLOR)
    end

    -- Without item data the answer is always "no", so say nothing yet.
    local hasItemData, canCollect = _G.C_TransmogCollection.PlayerCanCollectSource(appearanceID)
    if hasItemData and not canCollect then
        hasItemData, canCollect = CanCollectAppearance(appearanceID, sourceInfo)
        if canCollect then
            _G.GameTooltip_AddErrorLine(tooltip, _G.TRANSMOGRIFY_TOOLTIP_APPEARANCE_UNUSABLE)
        elseif hasItemData then
            _G.GameTooltip_AddErrorLine(tooltip, _G.TRANSMOGRIFY_TOOLTIP_APPEARANCE_UNCOLLECTABLE)
        end
    end
end)

local frameColor = Aurora.Color.frame
private.AddHook("OnTooltipCleared", function(tooltip)
    if factionIcons[tooltip] then
        factionIcons[tooltip]:Hide()
    end

    tipID[tooltip] = nil
    tooltip.NineSlice:SetBorderColor(frameColor.r, frameColor.g, frameColor.b)
end)

function Tooltips:OnInitialize()
    self.db = _G.LibStub("AceDB-3.0"):New("RealUI_TooltipsDB", defaults, true)
    private.SetupIDTips()
    private.SetupCurrency()

    --[[ B94: the comparison tooltips belong on this list too.

         Aurora's taint-safe tooltip skin alpha-0s the eight NineSlice border
         pieces; what puts a visible border back is the `OnTooltipCleared`
         hook below, `NineSlice:SetBorderColor(frameColor…)`, which re-tints
         them (and restores their alpha) in RealUI's frame colour. That hook
         only reaches tooltips passed through `HookTooltip`, and this list was
         GameTooltip and ItemRefTooltip only.

         So the shopping tooltips came out as a bare dark panel with no border
         while the main tooltip had one — the "better but not quite there"
         after the skinning half of B94 was fixed. Same list, same look.

         The ItemRef pair can be absent this early (different addon), hence the
         existence check rather than a bare list. ]]
    for _, tooltip in next, {
        _G.GameTooltip, _G.ItemRefTooltip,
        _G.ShoppingTooltip1, _G.ShoppingTooltip2,
        _G.ItemRefShoppingTooltip1, _G.ItemRefShoppingTooltip2,
    } do
        if tooltip then
            private.HookTooltip(tooltip)
            -- The OnTooltipCleared hook only runs from the first clear on, so
            -- the first tooltip after login had no border. Same call, once now.
            if tooltip.NineSlice then
                tooltip.NineSlice:SetBorderColor(frameColor.r, frameColor.g, frameColor.b)
            end
        end
    end

    -- Anchor to Cursor: hand the tooltip to the engine's own cursor anchor.
    -- With it off, Blizzard / Edit Mode placement is left alone.
    _G.hooksecurefunc("GameTooltip_SetDefaultAnchor", function(tooltip, parent)
        -- GameTooltip only: EmbeddedItemTooltip and (Forever) QueueStatusFrame
        -- also come through here.
        if tooltip ~= _G.GameTooltip then return end

        local cursor = Tooltips.db.global.position.cursor
        if not cursor.enabled then return end
        -- A forbidden parent (nameplate auras) cannot be passed to SetOwner.
        if parent ~= _G.UIParent and parent:IsForbidden() then return end

        local anchor = cursor.side == "LEFT" and "ANCHOR_CURSOR_LEFT" or "ANCHOR_CURSOR_RIGHT"
        tooltip:SetOwner(parent, anchor, cursor.x, cursor.y)
    end)
end
