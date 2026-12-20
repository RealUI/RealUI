local ADDON_NAME, ns = ... -- luacheck: ignore

-- Property Test: Bar fill visible at max value
-- Feature: hud-rewrite, Property 6: Bar fill visible at max value
-- Validates: Requirements 5.1, 5.2, 5.3, 6.5
-- Updated for hud-bar-fill (model A): the fill is the track's native texture,
-- sized by the engine to p * w, where w is the width given to SetSize (the
-- track's width; the outer bar is w + h). The engine applies the value on the
-- next frame (CHECKPOINT S.1), so the widths are read one frame later.
--
-- For any AngleStatusBar with SetMinMaxValues(0, max) where max > 0,
-- SetValue(max) results in a fill that is shown and w wide.

local RealUI = _G.RealUI

local NUM_ITERATIONS = 100

-- Simple RNG (xorshift32)
local rngState = 251
local function nextRandom(max)
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 13))
    rngState = _G.bit.bxor(rngState, _G.bit.rshift(rngState, 17))
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 5))
    if rngState < 0 then rngState = rngState + 0x7FFFFFFF end
    return (rngState % max) + 1
end

local function RunAngleStatusBarFillMaxTest()
    local AngleStatusBar = RealUI:GetModule("AngleStatusBar")
    if not AngleStatusBar then
        _G.print("|cffff0000[ERROR]|r AngleStatusBar module not available.")
        return false
    end

    _G.print("|cff00ccff[PBT]|r Bar fill visible at max value — running", NUM_ITERATIONS, "iterations")

    -- The engine's width comes from layout, so the bars need a place on screen
    local parentFrame = _G.CreateFrame("Frame", nil, _G.UIParent)
    parentFrame:SetSize(260, 28)
    parentFrame:SetPoint("CENTER")
    parentFrame:SetAlpha(0)

    local barWidth = 200
    local barHeight = 14
    local expectedWidth = barWidth

    local cases = {}
    for i = 1, NUM_ITERATIONS do
        local maxVal = nextRandom(10000)
        local bar = AngleStatusBar:CreateAngle("StatusBar", nil, parentFrame)
        bar:SetSize(barWidth, barHeight)
        bar:SetPoint("LEFT")
        bar:SetMinMaxValues(0, maxVal)
        bar:SetValue(maxVal)
        cases[i] = { bar = bar, maxVal = maxVal }
    end

    _G.C_Timer.After(0, function()
        local failures = 0
        for i, case in _G.ipairs(cases) do
            local fill = case.bar:GetStatusBarTexture()
            if not fill:IsShown() then
                failures = failures + 1
                _G.print(("|cffff0000[FAIL]|r iteration %d: max=%d - fill not shown"):format(i, case.maxVal))
            end
            local fillWidth = fill:GetWidth()
            if _G.math.abs(fillWidth - expectedWidth) > 0.01 then
                failures = failures + 1
                _G.print(("|cffff0000[FAIL]|r iteration %d: max=%d - fill width=%.2f, expected=%d"):format(
                    i, case.maxVal, fillWidth, expectedWidth))
            end
            case.bar:Hide()
        end
        parentFrame:Hide()

        if failures == 0 then
            _G.print(("|cff00ff00[PASS]|r Property 6: Bar fill visible at max value - %d iterations passed"):format(NUM_ITERATIONS))
        else
            _G.print(("|cffff0000[FAIL]|r Property 6: Bar fill visible at max value - %d failures"):format(failures))
        end
    end)

    return true
end

function ns.commands:anglefillmax()
    return RunAngleStatusBarFillMaxTest()
end
