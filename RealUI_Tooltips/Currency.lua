local _, private = ...

-- Lua Globals --
-- luacheck: globals _G wipe next tinsert sort

-- RealUI --
local RealUI = _G.RealUI
local characterInfo = RealUI.charInfo

local function GetInlineFactionIcon(faction)
    local fIcon = {["HORDE"] = _G.QUEST_TAG_ATLAS["HORDE"],
                   ["ALLIANCE"] = _G.QUEST_TAG_ATLAS["ALLIANCE"],
                   ["NEUTRAL"] = "BattleMaster"}
    return _G.CreateAtlasMarkup(fIcon[faction:upper()],16,16)
end
local function CharSort(a, b)
    return a.name < b.name
end

local characterList, characterName = {}, "%s %s %s"
-- The player's own amount is Blizzard's total line.
local function UpdateCharacterList(currencyDB, currencyID)
    wipe(characterList)
    local playerRealm = RealUI.realmInfo.realmNormalized
    for index, realm in next, RealUI.realmInfo.connectedRealms do
        local realmDB = currencyDB[realm]
        if realmDB then
            for faction, factionDB in next, realmDB do
                for name, data in next, factionDB do
                    if data[currencyID] and not (name == characterInfo.name and realm == playerRealm) then
                        tinsert(characterList, {
                            name = name,
                            class = data.class,
                            quantity = data[currencyID],
                            realm = realm == playerRealm and "" or realm,
                            faction = GetInlineFactionIcon(faction)
                        })
                    end
                end
            end
        end
    end

    sort(characterList, CharSort)
    return #characterList > 0
end

--[[ One post-call for every currency tooltip, in place of the seven hooks on
     Blizzard's Set functions. Those ran after the tooltip was shown, so each
     needed a Show() of its own, and one of the functions no longer exists. ]]
function private.SetupCurrency()
    _G.TooltipDataProcessor.AddTooltipPostCall(_G.Enum.TooltipDataType.Currency, function(tooltip, tooltipData)
        if not private.CanUseTooltip(tooltip, tooltipData) then return end

        local currencyID = private.ReadableNumber(tooltipData.id)
        if not currencyID or not UpdateCharacterList(RealUI.db.global.currency, currencyID) then return end

        tooltip:AddLine(" ")
        for i = 1, #characterList do
            local charInfo = characterList[i]
            local r, g, b = (_G.CUSTOM_CLASS_COLORS[charInfo.class] or _G.HIGHLIGHT_FONT_COLOR):GetRGB()
            local charName = characterName:format(charInfo.faction, charInfo.name, charInfo.realm)
            tooltip:AddDoubleLine(charName, charInfo.quantity, r, g, b, r, g, b)
        end
    end)
end
