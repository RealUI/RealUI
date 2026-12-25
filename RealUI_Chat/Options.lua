local ADDON_NAME, private = ...

local RealUI = _G.RealUI
local L = private.L

local RealUI_Chat = _G.LibStub("AceAddon-3.0"):GetAddon(ADDON_NAME)

-- The formats Blizzard's own menu offers (Blizzard_SettingsDefinitions_Frame/Social.lua).
local TIMESTAMP_FORMATS = {
    "TIMESTAMP_FORMAT_HHMM",
    "TIMESTAMP_FORMAT_HHMMSS",
    "TIMESTAMP_FORMAT_HHMM_AMPM",
    "TIMESTAMP_FORMAT_HHMMSS_AMPM",
    "TIMESTAMP_FORMAT_HHMM_24HR",
    "TIMESTAMP_FORMAT_HHMMSS_24HR",
}
local EXAMPLE_TIME = { year = 2010, month = 12, day = 15, hour = 15, min = 27, sec = 32 }

-- RealUI_Config gives this page its name and place.
function RealUI_Chat:GetConfigOptions()
    local db = self.db.global

    local timestamps, timestampOrder = { none = _G.TIMESTAMP_FORMAT_NONE }, { "none" }
    for _, name in _G.ipairs(TIMESTAMP_FORMATS) do
        local format = _G[name]
        if format and not timestamps[format] then
            timestamps[format] = _G.TimeUtil.BetterDate(format, _G.time(EXAMPLE_TIME))
            timestampOrder[#timestampOrder + 1] = format
        end
    end

    return {
        type = "group",
        args = {
            webLinks = {
                name = L["WebLinks"],
                desc = L["WebLinks_Desc"],
                type = "toggle",
                get = function() return db.webLinks end,
                set = function(_, value) db.webLinks = value end,
                order = 1,
            },
            channelNames = {
                name = L["ChannelNames"],
                desc = L["ChannelNames_Desc"],
                type = "select",
                values = {
                    full = L["ChannelNames_Full"],
                    short = L["ChannelNames_Short"],
                    number = L["ChannelNames_Number"],
                },
                sorting = { "full", "short", "number" },
                get = function() return db.channelNames end,
                set = function(_, value) db.channelNames = value end,
                order = 2,
            },
            font = {
                name = RealUI.L["CombatText_FontFace"],
                type = "group",
                inline = true,
                order = 10,
                args = {
                    note = {
                        name = L["Font_Note"],
                        type = "description",
                        fontSize = "medium",
                        order = 1,
                    },
                    face = {
                        name = RealUI.L["CombatText_FontFace"],
                        desc = L["Font_FaceDesc"],
                        type = "select",
                        dialogControl = "LSM30_Font",
                        values = function() -- name -> font file; the extra entry needs one too
                            local list = {}
                            for name, file in _G.next, _G.AceGUIWidgetLSMlists.font do
                                list[name] = file
                            end
                            list["default"] = _G.ChatFontNormal:GetFont()
                            return list
                        end,
                        get = function() return db.font.face end,
                        set = function(_, value)
                            db.font.face = value
                            self:UpdateFont()
                        end,
                        order = 2,
                    },
                    outline = {
                        name = L["Font_Outline"],
                        type = "select",
                        values = {
                            default = L["Font_OutlineDefault"],
                            OUTLINE = RealUI.L["UnitFrames_StatusTextOutline_Outline"],
                            THICKOUTLINE = RealUI.L["UnitFrames_StatusTextOutline_Thick"],
                        },
                        sorting = { "default", "OUTLINE", "THICKOUTLINE" },
                        get = function() return db.font.outline end,
                        set = function(_, value)
                            db.font.outline = value
                            self:UpdateFont()
                        end,
                        order = 3,
                    },
                },
            },
            blizzard = {
                name = L["Blizzard"],
                type = "group",
                inline = true,
                order = 20,
                args = {
                    note = {
                        name = L["Blizzard_Note"],
                        type = "description",
                        fontSize = "medium",
                        order = 1,
                    },
                    timestamps = {
                        name = _G.TIMESTAMPS_LABEL,
                        desc = _G.OPTION_TOOLTIP_TIMESTAMPS,
                        type = "select",
                        values = timestamps,
                        sorting = timestampOrder,
                        get = function() return _G.GetCVar("showTimestamps") end,
                        set = function(_, value) _G.SetCVar("showTimestamps", value) end,
                        order = 2,
                    },
                    classColors = {
                        name = L["ClassColors"],
                        desc = L["ClassColors_Desc"],
                        type = "select",
                        -- "0" and "1" as in ChatFrameUtil.ShouldColorChatByClass;
                        -- anything else there means the choice per chat type.
                        values = {
                            ["0"] = L["ClassColors_Always"],
                            ["1"] = L["ClassColors_Never"],
                            ["2"] = L["ClassColors_PerType"],
                        },
                        sorting = { "0", "1", "2" },
                        get = function()
                            local value = _G.GetCVar("chatClassColorOverride")
                            return (value == "0" or value == "1") and value or "2"
                        end,
                        set = function(_, value) _G.SetCVar("chatClassColorOverride", value) end,
                        order = 3,
                    },
                },
            },
        },
    }
end
