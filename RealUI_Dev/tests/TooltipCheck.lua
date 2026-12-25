local ADDON_NAME, ns = ... -- luacheck: ignore

--[[ B416, checkpoint S of the tooltip rebuild: what the game gives us for the
     tooltip on screen. Keep the mouse on the unit and type the command.

       /realdev tooltipcheck        print the tooltip's lines
       /realdev tooltipcheck edits  RealUI's changes to Blizzard's name, guild
                                    and level lines off or on, until a reload

     Every value goes through Show(), which asks issecretvalue before anything
     else, so a secret value is only ever reported as <secret>. Reads only. ]]

local TAG = "|cff00ccff[TooltipCheck]|r "

local function IsSecret(value)
    return _G.issecretvalue(value) or _G.issecrettable(value)
end
local function Show(value)
    if IsSecret(value) then return "|cffff9900<secret>|r" end
    -- Escapes doubled, so colour codes show as text
    return (_G.tostring(value):gsub("|", "||"))
end
local function EnumName(enum, value)
    if not IsSecret(value) then
        for name, number in _G.next, enum do
            if number == value then return name end
        end
    end
    return "?"
end

local function PrintLine(tooltip, i, lineData)
    if IsSecret(lineData) then
        _G.print(("  %d: line data %s"):format(i, Show(lineData)))
        return
    end

    local lineIndex = lineData.lineIndex
    _G.print(("  %d: %s (%s), lineIndex %s, text %s"):format(i,
        EnumName(_G.Enum.TooltipDataLineType, lineData.type), Show(lineData.type),
        Show(lineIndex), Show(lineData.leftText)))

    if IsSecret(lineIndex) or _G.type(lineIndex) ~= "number" or lineIndex < 1 or lineIndex > tooltip:NumLines() then
        return
    end
    local fontString = tooltip:GetLeftLine(lineIndex)
    _G.print(("      drawn: %s, width readable: %s"):format(
        Show(fontString:GetText()), IsSecret(fontString:GetStringWidth()) and "|cffff9900no|r" or "yes"))
end

local function PrintUnit(unit)
    if IsSecret(unit) or _G.type(unit) ~= "string" then
        _G.print(TAG .. "unit token on the name line: " .. Show(unit))
        return
    end
    _G.print(("%sunit %s, identity secret: %s"):format(TAG, unit,
        Show(_G.C_Secrets.ShouldUnitIdentityBeSecret(unit))))

    local GetValues = _G.C_ScenarioInfo.GetUnitCriteriaProgressValues
    if _G.select("#", GetValues(unit)) == 0 then
        _G.print(TAG .. "GetUnitCriteriaProgressValues: returned nothing")
    else
        local count, percent, percentText = GetValues(unit)
        _G.print(("%sGetUnitCriteriaProgressValues: count %s, percent %s, text %s"):format(TAG,
            Show(count), Show(percent), Show(percentText)))
    end
end

function ns.commands:tooltipcheck(arg)
    local Tooltips = _G.RealUI:GetModule("Tooltips", true)
    if not Tooltips then
        _G.print(TAG .. "RealUI_Tooltips is not loaded")
        return
    end
    if arg == "edits" then
        Tooltips:LineEdits(not Tooltips:LineEdits())
    end
    _G.print(TAG .. "changes to Blizzard's lines: " .. (Tooltips:LineEdits() and "on" or "off"))
    if arg == "edits" then return end

    local tooltip = _G.GameTooltip
    local data = tooltip:IsShown() and tooltip:GetPrimaryTooltipData()
    if IsSecret(data) or (data and IsSecret(data.lines)) then
        _G.print(TAG .. "the tooltip's data is secret as a whole")
        return
    end
    if not data then
        _G.print(TAG .. "no tooltip with game data on screen")
        return
    end
    _G.print(("%stype %s (%s), id %s, %d lines"):format(TAG,
        EnumName(_G.Enum.TooltipDataType, data.type), Show(data.type), Show(data.id), tooltip:NumLines()))

    local types, unit, hasUnit = _G.Enum.TooltipDataLineType, nil, false
    local hasProgress = false
    for i, lineData in _G.ipairs(data.lines) do
        PrintLine(tooltip, i, lineData)
        if not IsSecret(lineData) and not IsSecret(lineData.type) then
            if lineData.type == types.UnitName and not hasUnit then
                hasUnit, unit = true, lineData.unitToken
            elseif lineData.type == types.UnitCriteriaProgress then
                hasProgress = true
            end
        end
    end

    if hasUnit then
        _G.print(TAG .. "Blizzard drew an enemy forces line: " .. (hasProgress and "yes" or "no"))
        PrintUnit(unit)
    end
end
