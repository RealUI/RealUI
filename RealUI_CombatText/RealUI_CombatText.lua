local _, private = ...
-- Lua Globals --
-- luacheck: globals next tinsert ceil tostring tostringall

-- WoW 12 API Migration: Lost Features
-- C_CombatText.GetCurrentEventInfo() does not provide:
--   - Spell IDs: spell-specific icons can no longer be displayed
--   - Spell school data: spell school color coding is unavailable
--   - Source/destination GUIDs: incoming vs outgoing distinction is not possible
--   - Spell names: spell-name-based merge grouping is not possible
--   - Interrupt/dispel/stolen spell names: these notifications are unavailable

-- RealUI --
local RealUI = _G.RealUI
local FramePoint = RealUI:GetModule("FramePoint")

local CombatText = RealUI:NewModule("CombatText", "AceEvent-3.0")
private.CombatText = CombatText
CombatText._testPrivate = private

local defaults = {
    global = {
        fonts = {
            normal = {
                name = "Roboto",
                size = 10,
                flags = "OUTLINE"
            },
            sticky = {
                name = "Roboto Bold-Italic",
                size = 14,
                flags = "OUTLINE"
            },
        },
        incoming = {
            justify = "RIGHT",
            size = {
                x = 100,
                y = 300,
            },
            position = {
                x = -200,
                y = 0,
                point = "CENTER"
            }
        },
        outgoing = {
            justify = "LEFT",
            size = {
                x = 100,
                y = 300,
            },
            position = {
                x = 200,
                y = 0,
                point = "CENTER"
            }
        },
        notification = {
            justify = "CENTER",
            size = {
                x = 200,
                y = 50,
            },
            position = {
                x = 0,
                y = 200,
                point = "CENTER"
            }
        },
        scrollDuration = 2,
        blizzardFCT = {
            enableFloatingCombatText = false,
        },
    }
}

function CombatText:PLAYER_REGEN_ENABLED()
    private.FlushQueues()
    local eventInfo = {
        string = _G.LEAVING_COMBAT,
        scrollType = "notification",
    }
    private.AddEvent(eventInfo)
end
function CombatText:PLAYER_REGEN_DISABLED()
    local eventInfo = {
        string = _G.ENTERING_COMBAT,
        scrollType = "notification",
    }
    private.AddEvent(eventInfo)
end

function CombatText:COMBAT_TEXT_UPDATE(event, messageType)
    private.HandleMessageType(messageType, _G.C_CombatText.GetCurrentEventInfo())
end

function CombatText:UNIT_ENTERED_VEHICLE(event, unit, showVehicle, ...)
    if unit == "player" and showVehicle then
        _G.C_CombatText.SetActiveUnit("vehicle")
    end
end

function CombatText:UNIT_EXITING_VEHICLE(event, unit)
    if unit == "player" then
        _G.C_CombatText.SetActiveUnit("player")
    end
end

-- The two "over your target" settings belong to the game: RealUI's settings page
-- shows and changes them, and nothing is written at login. Blizzard's options use
-- the `_v2` names where the client has them, so those are read, and both are written.
function CombatText:GetBlizzardFCTCVar(name)
    local twin = name .. "_v2"
    return _G.C_CVar.GetCVarBool(_G.C_CVar.GetCVarInfo(twin) and twin or name) or false
end
function CombatText:SetBlizzardFCTCVar(name, enabled)
    local value = enabled and "1" or "0"
    _G.SetCVar(name, value)
    local twin = name .. "_v2"
    if _G.C_CVar.GetCVarInfo(twin) then
        _G.SetCVar(twin, value)
    end
end

-- RealUI's text replaces Blizzard's text over your character, so that setting follows
-- RealUI. The game's settings are final from this event on, not when the addon loads.
function CombatText:VARIABLES_LOADED()
    local showBlizzardText = self.db.global.blizzardFCT.enableFloatingCombatText
    if (_G.C_CVar.GetCVarBool("enableFloatingCombatText") or false) ~= showBlizzardText then
        _G.SetCVar("enableFloatingCombatText", showBlizzardText and "1" or "0")
    end
end

function CombatText:OnInitialize()
    self.db = _G.LibStub("AceDB-3.0"):New("RealUI_CombatTextDB", defaults, true)
    FramePoint:RegisterMod(self)

    self:RegisterEvent("PLAYER_REGEN_ENABLED")
    self:RegisterEvent("PLAYER_REGEN_DISABLED")
    _G.C_CombatText.SetActiveUnit("player")
    self:RegisterEvent("COMBAT_TEXT_UPDATE")
    self:RegisterEvent("UNIT_ENTERED_VEHICLE")
    self:RegisterEvent("UNIT_EXITING_VEHICLE")
    self:RegisterEvent("VARIABLES_LOADED")
    private.CreateScrollAreas()

    local LibSink = _G.LibStub("LibSink-2.0", true)
    if LibSink then
        local textFormat = "|c%s%s|r"
        local function sink(addon, text, r, g, b, font, size, outline, sticky, location, icon)
            local eventInfo = {
                string = textFormat:format(RealUI.GetColorString(r, g, b), text),
                icon = icon,
                scrollType = location or "notification",
                isSticky = sticky,
            }
            private.AddEvent(eventInfo)
        end

        local scrollAreas = {"incoming", "outgoing", "notification"}
        local function getScrollAreasChoices()
            return scrollAreas
        end

        LibSink:RegisterSink("CombatText", "RealUI CombatText", nil, sink, getScrollAreasChoices, true)
    end
end
