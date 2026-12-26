local ADDON_NAME, private = ... -- luacheck: ignore

-- RealUI --
local RealUI = private.RealUI
local debug = RealUI.GetDebug("UserExperiencePolish")

-- One tip in chat per session until each has been shown once.
local UXPolish = {}
local initialized = false

local hints = {
    {
        id = "layout_switching",
        message = "Tip: Layouts automatically switch with your specialization. Use /layouttoggle to switch manually.",
    },
    {
        id = "config_mode",
        message = "Tip: type /realui and tick " .. RealUI.L["HuD_ShowElements"] .. " to drag the HuD's frames.",
    },
    {
        id = "performance_monitoring",
        message = "Tip: Use /perfmon status to check RealUI's resource usage and performance.",
    }
}

function UXPolish:ShowHelpfulHints()
    if not RealUI.db or not RealUI.db.global then
        return false
    end

    -- Initialize hints_shown table if needed
    if not RealUI.db.global.hints_shown then
        RealUI.db.global.hints_shown = {}
    end

    -- Setup comes first
    if RealUI.db.char.init.installStage ~= -1 then
        return true
    end

    -- Show one hint per session
    for _, hint in ipairs(hints) do
        if not RealUI.db.global.hints_shown[hint.id] then
            RealUI:ScheduleTimer(function()
                _G.print("|cFF00A0FF[RealUI]|r " .. hint.message)
                RealUI.db.global.hints_shown[hint.id] = true
            end, 5)
            break
        end
    end

    return true
end

function UXPolish:Initialize()
    if initialized then
        return true
    end

    -- Show helpful hints after a delay
    RealUI:ScheduleTimer(function()
        self:ShowHelpfulHints()
    end, 10)

    initialized = true
    debug("User experience polish initialized")

    return true
end

-- Expose UXPolish to RealUI
RealUI.UXPolish = UXPolish
