local _, private = ...

-- [[ Lua Globals ]]
-- luacheck: globals

do --[[ SharedXML\FriendsFrame.lua ]]
    local wowFormat = "%s, ".. _G.LEVEL_ABBR .. " %d"
    local bnetFriendColor = _G.FRIENDS_BNET_NAME_COLOR:GenerateHexColor()
    local bnetFormat = "|c"..bnetFriendColor.."%s|r (".. wowFormat .. ")"
    local function GetBNetAccountNameAndStatus(accountInfo, noCharacterName)
        if not accountInfo then
            return
        end

        local nameText, nameColor
        nameText = _G.BNet_GetBNetAccountName(accountInfo)

        -- Blizzard's FriendsFrame_GetBNetAccountNameAndStatus always returns a colour,
        -- keyed off isOnline. Default it here for the same reason: a friend who is
        -- online but not in a game has an empty characterName, which skips the block
        -- below and would otherwise return a nil colour to the caller.
        nameColor = accountInfo.gameAccountInfo.isOnline and _G.FRIENDS_BNET_NAME_COLOR or _G.FRIENDS_GRAY_COLOR

		local characterName = _G.FriendsFrame_GetFormattedCharacterName(accountInfo.gameAccountInfo.characterName, nil, accountInfo.gameAccountInfo.clientProgram, accountInfo.gameAccountInfo.timerunningSeasonID);

        if characterName ~= "" then
            if accountInfo.gameAccountInfo.clientProgram == _G.BNET_CLIENT_WOW and _G.CanCooperateWithGameAccount(accountInfo) then
                local classToken = _G.CUSTOM_CLASS_COLORS:GetClassToken(accountInfo.gameAccountInfo.className)
                nameColor = _G.CUSTOM_CLASS_COLORS[classToken] or nameColor
            else
                if _G.ENABLE_COLORBLIND_MODE == "1" then
                    characterName = accountInfo.gameAccountInfo.characterName.._G.CANNOT_COOPERATE_LABEL
                end
                nameColor = _G.FRIENDS_GRAY_COLOR
            end

            nameText = bnetFormat:format(nameText, characterName, accountInfo.gameAccountInfo.characterLevel)
        end

        return nameText, nameColor
    end

    -- B294: was a hooksecurefunc on Aurora's Hook.FriendsFrame_UpdateFriendButton,
    -- which runs inside Blizzard's row initializer (FriendsFrame.lua, the
    -- factory("FriendsListButtonTemplate", FriendsFrame_UpdateFriendButton)
    -- line, Mainline and Camelot alike), so our writes on the row's name and
    -- star ran in Blizzard's own update. The friends window comes under a
    -- protected frame once the raid tab has been shown in it. Aurora keeps
    -- that hook point, empty, because released RealUI versions hook it.
    --
    -- Now the ScrollBox's own OnInitializedFrame, as Aurora's Communities list
    -- does: ScrollBoxListViewMixin:InvokeInitializer fires it after the
    -- initializer has returned (name, colour and star already set), and
    -- CallbackRegistryMixin:TriggerEvent calls each callback through
    -- secureexecuterange, so what we do here cannot reach Blizzard's
    -- execution or another row's initializer.
    local owner = {} -- B294: one owner, so a second run re-registers instead of adding a callback
    local function ApplyFriendName(button, elementData)
        if not elementData then return end

        local nameText, nameColor, isFavoriteFriend
        if elementData.buttonType == _G.FRIENDS_BUTTON_TYPE_WOW then
            local info = _G.C_FriendList.GetFriendInfoByIndex(elementData.id)
            if info and info.connected then
                local classToken = _G.CUSTOM_CLASS_COLORS:GetClassToken(info.className)
                nameText = wowFormat:format(info.name, info.level)
                -- GetClassToken returns nil for an unknown/missing class name
                nameColor = _G.CUSTOM_CLASS_COLORS[classToken] or _G.FRIENDS_WOW_NAME_COLOR
            end
        elseif elementData.buttonType == _G.FRIENDS_BUTTON_TYPE_BNET then
            local accountInfo = _G.C_BattleNet.GetFriendAccountInfo(elementData.id)
            if accountInfo then
                local gameAccountInfo = accountInfo.gameAccountInfo
                if gameAccountInfo.isOnline and gameAccountInfo.characterName then
                    nameText, nameColor = GetBNetAccountNameAndStatus(accountInfo)
                    isFavoriteFriend = accountInfo.isFavorite
                end
            end
        end

        if nameText and nameColor then
            button.name:SetText(nameText)
            button.name:SetTextColor(nameColor:GetRGB())

            if isFavoriteFriend then
                button.Favorite:SetPoint("TOPLEFT", button.name, "TOPLEFT", button.name:GetStringWidth(), 0)
            end
        end
    end

    -- Hooked on Aurora's FriendsFrame skin, as before: with Aurora's friends
    -- skin off, RealUI does not colour the names either.
    _G.hooksecurefunc(private.FrameXML, "FriendsFrame", function()
        local scrollBox = _G.FriendsListFrame and _G.FriendsListFrame.ScrollBox
        if not (scrollBox and _G.ScrollUtil and _G.ScrollUtil.AddInitializedFrameCallback) then
            return
        end

        -- The event hands the callback (owner, frame, elementData) and
        -- ForEachFrame hands (frame, elementData), so register for future rows
        -- and sweep the existing ones by hand (none at login). The owner is a
        -- table of our own: CallbackRegistry keys callbacks by owner, so the
        -- scroll box as owner could replace another registration.
        _G.ScrollUtil.AddInitializedFrameCallback(scrollBox, function(_, button, elementData)
            ApplyFriendName(button, elementData)
        end, owner)
        scrollBox:ForEachFrame(ApplyFriendName)
    end)
end

-- do --[[ SharedXML\FriendsFrame.xml ]]
-- end
