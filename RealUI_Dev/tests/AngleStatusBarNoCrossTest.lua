local ADDON_NAME, ns = ... -- luacheck: ignore

-- Property Test: an angled fill never leaves the bar's shape
-- Feature: hud-bar-fill (model A), Requirement 1.3; design.md "Testing"
--
-- For every vertex pair the HuD uses on a bar with a track ((1, 4) and (2, 3))
-- and p in {0, 0.01, h/(w+h), 0.5, 1}, in both fill directions, no vertex of
-- the fill lies outside the background's shape. The fill is the track's native
-- texture, sized by the engine on the next frame, so it is read one frame
-- later. Plain values only; the secret case is the in-game checkpoint.
--
-- Run with: /realdev anglenocross

local RealUI = _G.RealUI

local W, H = 200, 20            -- the width given to SetSize, and the slant
local TOLERANCE = 0.51          -- the engine gives whole units (CHECKPOINT S.1)
local PAIRS = { {1, 4}, {2, 3} }
local SHARES = { 0, 0.01, H / (W + H), 0.5, 1 }

-- The background's row extents on a frame W + H wide: the left vertex is
-- moved in by H, and the right one in by H (AngleStatusBar SetVertexOffset).
local function Outline(leftVertex, rightVertex)
    local full = W + H
    local topLeft = leftVertex == 1 and H or 0
    local bottomLeft = leftVertex == 2 and H or 0
    local topRight = rightVertex == 3 and full - H or full
    local bottomRight = rightVertex == 4 and full - H or full
    return topLeft, topRight, bottomLeft, bottomRight
end

local function Offset(texture, index)
    local x = texture:GetVertexOffset(index)
    return x or 0
end

local function RunAngleStatusBarNoCrossTest()
    local AngleStatusBar = RealUI:GetModule("AngleStatusBar")
    if not AngleStatusBar then
        _G.print("|cffff0000[ERROR]|r AngleStatusBar module not available.")
        return false
    end

    _G.print("|cff00ccff[PBT]|r Angled fill stays inside the bar's shape - vertex pairs x shares x directions")

    local parentFrame = _G.CreateFrame("Frame", nil, _G.UIParent)
    parentFrame:SetSize(W + H + 20, H + 10)
    parentFrame:SetPoint("CENTER")
    parentFrame:SetAlpha(0)

    local cases = {}
    for _, pair in _G.ipairs(PAIRS) do
        for _, reverse in _G.ipairs({ false, true }) do
            for _, share in _G.ipairs(SHARES) do
                local bar = AngleStatusBar:CreateAngle("StatusBar", nil, parentFrame)
                bar:SetAngleVertex(pair[1], pair[2])
                bar:SetSize(W, H)
                bar:SetPoint("LEFT", 5, 0)
                bar:SetReverseFill(reverse)
                bar:SetMinMaxValues(0, 1)
                bar:SetValue(share)
                cases[#cases + 1] = { bar = bar, pair = pair, reverse = reverse, share = share }
            end
        end
    end

    _G.C_Timer.After(0, function()
        local failures = 0
        for _, case in _G.ipairs(cases) do
            local bar, fill = case.bar, case.bar:GetStatusBarTexture()
            if not fill:GetLeft() then -- no rect at all (p = 0 may leave none): nothing drawn
                bar:Hide()
            else
            local left = fill:GetLeft() - bar:GetLeft()
            local right = fill:GetRight() - bar:GetLeft()
            local topLeft, topRight, bottomLeft, bottomRight = Outline(case.pair[1], case.pair[2])

            -- vertices: 1 TOPLEFT, 2 BOTTOMLEFT, 3 TOPRIGHT, 4 BOTTOMRIGHT
            local x1, x2 = left + Offset(fill, 1), left + Offset(fill, 2)
            local x3, x4 = right + Offset(fill, 3), right + Offset(fill, 4)
            local outside = x1 < topLeft - TOLERANCE or x3 > topRight + TOLERANCE
                or x2 < bottomLeft - TOLERANCE or x4 > bottomRight + TOLERANCE
                or x1 > x3 + TOLERANCE or x2 > x4 + TOLERANCE
            if outside then
                failures = failures + 1
                _G.print(("|cffff0000[FAIL]|r %d,%d %s p=%.4f: top %.2f..%.2f (shape %.2f..%.2f), bottom %.2f..%.2f (shape %.2f..%.2f)"):format(
                    case.pair[1], case.pair[2], case.reverse and "reversed" or "from the left", case.share,
                    x1, x3, topLeft, topRight, x2, x4, bottomLeft, bottomRight))
            end
            bar:Hide()
            end
        end
        parentFrame:Hide()

        if failures == 0 then
            _G.print(("|cff00ff00[PASS]|r Angled fill stays inside the bar's shape - %d cases passed"):format(#cases))
        else
            _G.print(("|cffff0000[FAIL]|r Angled fill stays inside the bar's shape - %d of %d cases failed"):format(failures, #cases))
        end
    end)

    return true
end

function ns.commands:anglenocross()
    return RunAngleStatusBarNoCrossTest()
end
