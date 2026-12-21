-- MinimapPlacementTest.lua
-- B280 (spec realui-minimap-editmode, task 3A.2): the arithmetic that puts the
-- minimap in Edit Mode's box (MinimapAdv.Placement).
-- Usage: /realdev minimapplacement
--
-- Checks: the box and the map at the Sizes read in game; the nearest Size to a
-- side; RealUI's position record as an Edit Mode entry, for both clients
-- whatever client it runs on; the corner of the screen a rect is in.
-- Numbers only: it reads no frame and no saved variable, and changes nothing.

local _, ns = ... -- luacheck: ignore

local EPSILON = 0.1

local RECORD = { anchorto = "TOPLEFT", x = 7, y = -7, size = 134, scale = 1 }

local function Near(a, b)
    return type(a) == "number" and type(b) == "number" and _G.math.abs(a - b) <= EPSILON
end

local function ClientName(isForever)
    return isForever and "Forever" or "retail"
end

local function CheckBox(Placement, fail)
    local cases = { -- isForever, percent, box width, box height, map side
        { false, 100, 235, 236, 235 },
        { false, 70, 170.5, 168.2, 168.2 },
        { true, 100, 273, 280, 273 },
        { true, 70, 201.5, 204.1, 201.5 },
        { true, 60, 188.9, 178.8, 178.8 },
        { true, 50, 176.25, 153.5, 153.5 },
    }
    for _, case in _G.ipairs(cases) do
        local isForever, percent, wantWidth, wantHeight, wantSide = _G.unpack(case)
        local width, height = Placement.BoxSize(percent / 100, isForever)
        local side = Placement.MapSide(percent / 100, isForever)
        if not (Near(width, wantWidth) and Near(height, wantHeight) and Near(side, wantSide)) then
            fail("%s at %d%%: box %s by %s, map %s, expected %s by %s, %s", ClientName(isForever), percent,
                _G.tostring(width), _G.tostring(height), _G.tostring(side), wantWidth, wantHeight, wantSide)
        end
    end
end

local function CheckNearestSize(Placement, fail)
    local cases = { -- isForever, side, percent
        { false, 123, 50 },
        { false, 134, 60 }, -- 50% is 0.6 nearer: a tie, so the larger
        { false, 250, 110 },
        { false, 1000, 200 },
        { true, 134, 50 },
        { true, 187.6, 60 },
        { true, 201.5, 70 },
    }
    for _, case in _G.ipairs(cases) do
        local isForever, side, want = _G.unpack(case)
        local got = Placement.NearestSize(side, isForever)
        if got ~= want then
            fail("nearest Size to %s on %s: %s, expected %d", side, ClientName(isForever), _G.tostring(got), want)
        end
    end
end

local function CheckCarryOver(Placement, fail)
    local cases = { -- name, record, container scale, isForever, then point, x, y, Size value
        { "retail default", RECORD, 1, false, "TOPLEFT", 5.3, -7, 1 },
        { "retail bottom right", { anchorto = "BOTTOMRIGHT", x = -7, y = 28, size = 134, scale = 1 }, 1, false,
            "BOTTOMRIGHT", -5.3, 28, 1 },
        { "retail default, box at 160%", RECORD, 1.6, false, "TOPLEFT", 11.2, -11.2, 4 },
        { "Forever default", RECORD, 1, true, "TOPLEFT", 0, -7, 0 },
    }
    for _, case in _G.ipairs(cases) do
        local name, record, containerScale, isForever, wantPoint, wantX, wantY, wantValue = _G.unpack(case)
        local point, x, y, value = Placement.CarryOver(record, containerScale, isForever)
        if not (point == wantPoint and Near(x, wantX) and Near(y, wantY) and Near(value, wantValue)) then
            fail("carry-over, %s: %s %s, %s, Size value %s, expected %s %s, %s, %s", name, _G.tostring(point),
                _G.tostring(x), _G.tostring(y), _G.tostring(value), wantPoint, wantX, wantY, wantValue)
        end
    end
end

local function CheckCorner(Placement, fail)
    local cases = { -- name, left, bottom of a 100 square box on a 1000 by 600 screen, corner
        { "top left", 0, 500, "TOPLEFT" },
        { "top right", 900, 500, "TOPRIGHT" },
        { "bottom left", 0, 0, "BOTTOMLEFT" },
        { "bottom right", 900, 0, "BOTTOMRIGHT" },
        { "on the horizontal middle line", 900, 250, "TOPRIGHT" },
        { "on the vertical middle line", 450, 0, "BOTTOMLEFT" },
        { "no rect", nil, nil, nil },
    }
    for _, case in _G.ipairs(cases) do
        local name, left, bottom, want = case[1], case[2], case[3], case[4]
        local got = Placement.CornerOf(left, bottom, left and 100, left and 100, 0, 0, 1000, 600)
        if got ~= want then
            fail("corner, %s: %s, expected %s", name, _G.tostring(got), _G.tostring(want))
        end
    end
end

function ns.commands:minimapplacement()
    local Placement = _G.RealUIMinimap and _G.RealUIMinimap.Placement
    if not Placement then
        _G.print("|cffff0000[FAIL]|r minimapplacement: RealUI's minimap module has no Placement functions.")
        return false
    end

    local failures = 0
    local function fail(fmt, ...)
        failures = failures + 1
        _G.print("|cffff0000[FAIL]|r " .. fmt:format(...))
    end

    CheckBox(Placement, fail)
    CheckNearestSize(Placement, fail)
    CheckCarryOver(Placement, fail)
    CheckCorner(Placement, fail)

    if failures == 0 then
        _G.print("|cff00ff00[PASS]|r B280 minimap placement: arithmetic correct")
    else
        _G.print(("|cffff0000[FAIL]|r B280 minimap placement: %d failures"):format(failures))
    end
    return failures == 0
end
