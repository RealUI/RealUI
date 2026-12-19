local ADDON_NAME, ns = ... -- luacheck: ignore

-- /realdev barfill <sub> [args]
--
-- hud-bar-fill phase 1 (task 1.1): the spike probes behind CHECKPOINT S. Nothing
-- here ships; it builds its own bars and only reads (or hooks, read-only) the
-- HuD's. See .kiro/specs/hud-bar-fill/design.md for models A and M.
--
--   probe              a draggable test frame at screen centre: four bars 200 x 20
--                      (w 200, h 20, so 220 wide): "today" (an AngleStatusBar as the
--                      HuD builds it, two writers) and model A (an outer AngleStatusBar
--                      with its native fill disabled, plus a child StatusBar "track"
--                      w wide whose native texture is the fill, slanted by a row
--                      shift), each for vertices 1,4 and 2,3
--   set <p|h|zero>     hold every probe bar at p (0..1; "h" = h/(w+h)) and print widths;
--                      "zero" = a range of 0..0 at value 0, as a dead unit may report
--   sweep              0 to 1 in steps of 0.01; prints at 0, 0.01, h/(w+h), 0.5, 1
--   reverse            flip the fill direction on every bar, then sweep
--   timer [drain] [both]
--                      a 3 s SetTimerDuration on the today bars and the tracks;
--                      "drain" = RemainingTime; "both" also sets it on the outer bars.
--                      Prints GetTimerDuration read back from the outer bars
--   stale              does a finished timer come back after SetValue when the range
--                      changes? A14 keeps it, A23 first tries a zero duration to clear it
--   smooth             side by side, 0.2 to 0.9: today14 with today's Lua smoothing on, a
--                      Lua-only bar (lua14, added on the first run) and the A14 track with
--                      the engine's ExponentialEaseOut; prints each bar's share
--   mirror target      forward the target Health's SetMinMaxValues/SetValue to a track
--   mirror targetcast  forward the target Castbar's SetTimerDuration to a track
--   mirror off         stop both mirrors
--   stack              model A's draw order on the A 1,4 bar: border, tick and safe
--                      zone on an overlay child, a HealthBG-style bar one level below
--   absorb [watch]     the player's damage absorb under the MissingHealth clamp (and
--                      MaximumHealth, today's) and the clamped flag. The values can be
--                      secret, so the bars show them: A 1,4 your health, A 2,3 the
--                      shield, a glow on A 1,4's full end the clamped flag (through
--                      SetAlphaFromBoolean). "watch" updates 4 times a second for 30 s
--   mask               model M: a plain fill clipped by a MaskTexture given vertex offsets
--   read               the geometry of every angled HuD bar as it is now
--   clear              hide the probe and stop the mirrors and timers

local RealUI = _G.RealUI

local W, H = 200, 20 -- the straight run w and the slant h
local ROW_GAP = 34
local LEFT_PAD = 110
local KEY_P = { 0, 0.01, H / (W + H), 0.5, 1 }

local Interp = _G.Enum.StatusBarInterpolation or { Immediate = 0, ExponentialEaseOut = 1 }
local TimerDir = _G.Enum.StatusBarTimerDirection or { ElapsedTime = 0, RemainingTime = 1 }

local probe       -- the test frame; probe.rows in display order
local mirror = {} -- mirror.target / mirror.cast: the row a mirror drives
local hooked = {}
local lastPrint = {}
local tickers = {}

-- Helpers ---------------------------------------------------------------------

local function Print(fmt, ...)
    _G.print("|cff00ccff[barfill]|r " .. fmt:format(...))
end

local function IsSecret(v)
    return _G.issecretvalue and _G.issecretvalue(v)
end

local function Num(v)
    if v == nil then return "nil" end
    if IsSecret(v) then return "<secret>" end
    if type(v) == "number" then return ("%.2f"):format(v) end
    return tostring(v)
end

local function Bool(v)
    if IsSecret(v) then return "<secret>" end
    return tostring(v)
end

local function ASB()
    return RealUI:GetModule("AngleStatusBar")
end

local function Native(object, method)
    return _G.getmetatable(object).__index[method]
end

local function Throttle(key, seconds)
    local now = _G.GetTime()
    if lastPrint[key] and now - lastPrint[key] < (seconds or 1) then return false end
    lastPrint[key] = now
    return true
end

local function AddTicker(ticker)
    tickers[#tickers + 1] = ticker
    return ticker
end

local function StopTickers()
    for i = 1, #tickers do
        tickers[i]:Cancel()
    end
    _G.wipe(tickers)
end

-- The points of a region: names, plus "moved" if any offset is not 0.
local function PointsText(region)
    local n = region:GetNumPoints()
    local names, moved = {}, false
    for i = 1, n do
        local point, _, relPoint, x, y = region:GetPoint(i)
        names[#names + 1] = point == relPoint and tostring(point) or ("%s>%s"):format(tostring(point), tostring(relPoint))
        if IsSecret(x) or IsSecret(y) then
            moved = "secret"
        elseif (x and x ~= 0) or (y and y ~= 0) then
            moved = true
        end
    end
    local text = ("%d [%s]"):format(n, _G.table.concat(names, ","))
    if moved == "secret" then
        text = text .. " offsets secret"
    elseif moved then
        text = text .. " offsets moved"
    end
    return text
end

local function OffsetsText(texture)
    local parts = {}
    for i = 1, 4 do
        local ok, x = _G.pcall(texture.GetVertexOffset, texture, i)
        parts[i] = ok and Num(x) or "?"
    end
    return _G.table.concat(parts, "/")
end

-- The probe -------------------------------------------------------------------

local function RowY(index)
    return -30 - (index - 1) * ROW_GAP
end

local function AddLabel(row, text)
    local label = probe:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("RIGHT", row.bar, "LEFT", -8, 0)
    label:SetText(text)
    row.label = label
end

local function AddRow(row, text)
    local index = #probe.rows + 1
    row.bar:SetPoint("TOPLEFT", probe, "TOPLEFT", LEFT_PAD, RowY(index))
    probe.rows[index] = row
    probe[row.key] = row
    AddLabel(row, text)
    probe:SetHeight(40 + index * ROW_GAP)
    return row
end

-- "today": an AngleStatusBar as Shared.lua builds Health, Lua smoothing off so
-- each SetValue lands at once. The engine and SetBarValue both write its fill.
local function CreateTodayRow(key, leftVertex, rightVertex)
    local bar = ASB():CreateAngle("StatusBar", nil, probe)
    bar:SetAngleVertex(leftVertex, rightVertex)
    bar:SetSize(W, H)
    bar:SetFrameLevel(probe:GetFrameLevel() + 3)
    bar:SetSmooth(false)
    bar:SetStatusBarColor(0.25, 0.8, 0.25)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    return AddRow({ key = key, kind = "today", bar = bar, fill = bar.fill }, ("today %d,%d"):format(leftVertex, rightVertex))
end

-- Model A: the outer bar keeps the chrome and the oUF surface; its native texture
-- is a hidden proxy (DisableNativeFill) and its Lua fill stays hidden (no mixin
-- SetValue is ever called on it). The track, w wide at the straight run's start,
-- is a plain StatusBar whose native texture is the visible fill. The slant is a
-- row shift: both vertices of one row moved +h.
local function CreateTrackRow(key, leftVertex, rightVertex)
    local outer = ASB():CreateAngle("StatusBar", nil, probe)
    outer:SetAngleVertex(leftVertex, rightVertex)
    outer:SetSize(W, H)
    outer:SetFrameLevel(probe:GetFrameLevel() + 3)
    outer:DisableNativeFill()
    outer.fill:SetAlpha(0)

    local track = _G.CreateFrame("StatusBar", nil, outer)
    track:SetPoint("TOPLEFT")
    track:SetPoint("BOTTOMLEFT")
    track:SetWidth(W)
    track:SetFrameLevel(outer:GetFrameLevel())

    local fill = track:CreateTexture(nil, "ARTWORK")
    fill:SetColorTexture(1, 1, 1)
    fill:SetPoint("TOP")
    fill:SetPoint("BOTTOM")
    fill:SetPoint("LEFT")
    fill:SetSnapToPixelGrid(false)
    fill:SetTexelSnappingBias(0)
    track:SetStatusBarTexture(fill)
    track:SetStatusBarColor(0.25, 0.55, 1)

    if leftVertex % 2 == 1 then -- TOPLEFT pinched today: shift the top row
        fill:SetVertexOffset(1, H, 0)
        fill:SetVertexOffset(3, H, 0)
    else                        -- BOTTOMLEFT pinched today: shift the bottom row
        fill:SetVertexOffset(2, H, 0)
        fill:SetVertexOffset(4, H, 0)
    end

    track:SetMinMaxValues(0, 1)
    track:SetValue(0)

    outer.track = track
    return AddRow({ key = key, kind = "A", bar = outer, track = track, fill = fill }, ("A %d,%d"):format(leftVertex, rightVertex))
end

local function BuildProbe()
    probe = _G.CreateFrame("Frame", "RealUIDevBarFillProbe", _G.UIParent)
    probe:SetSize(LEFT_PAD + W + H + 20, 40)
    probe:SetPoint("CENTER")
    probe:SetFrameStrata("DIALOG")
    probe:SetFrameLevel(5)
    probe:SetClampedToScreen(true)
    probe:SetMovable(true)
    probe:EnableMouse(true)
    probe:RegisterForDrag("LeftButton")
    probe:SetScript("OnDragStart", probe.StartMoving)
    probe:SetScript("OnDragStop", probe.StopMovingOrSizing)

    local bg = probe:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.1, 0.1, 0.1, 0.85)

    local title = probe:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("TOPLEFT", 8, -8)
    title:SetText(("/realdev barfill  (w %d, h %d; drag to move)"):format(W, H))

    probe.rows = {}
    CreateTodayRow("today14", 1, 4)
    CreateTrackRow("A14", 1, 4)
    CreateTodayRow("today23", 2, 3)
    CreateTrackRow("A23", 2, 3)
end

local function EnsureProbe()
    if not probe then
        BuildProbe()
    end
    probe:Show()
    return probe
end

local function SetRowValue(row, p)
    if row.kind == "A" then
        row.track:SetValue(p)
    else -- today, lua (AngleStatusBar mixin) and M (plain StatusBar)
        row.bar:SetValue(p)
    end
end

local function SetAll(p)
    for _, row in _G.ipairs(probe.rows) do
        SetRowValue(row, p)
    end
end

local function Widths()
    local widths = {}
    for i, row in _G.ipairs(probe.rows) do
        widths[i] = row.fill:GetWidth()
    end
    return widths
end

-- One line per row: the fill width read in the same frame as SetValue and on
-- the next frame, what each writer would give, whether the narrow fill crosses,
-- and the fill's anchors.
local function Report(p, label)
    local now = Widths()
    _G.C_Timer.After(0, function()
        if not probe then return end
        Print("%s p=%.4f (h/(w+h) = %.4f):", label or "value", p, H / (W + H))
        for i, row in _G.ipairs(probe.rows) do
            local width = row.fill:GetWidth()
            local expect
            if row.kind == "today" then
                expect = ("engine p*(w+h) %.2f | Lua h+p*w %.2f"):format(p * (W + H), H + p * W)
            elseif row.kind == "A" then
                expect = ("engine p*w %.2f"):format(p * W)
            elseif row.kind == "lua" then
                expect = ("Lua h+p*w %.2f"):format(H + p * W)
            else
                expect = ("engine p*(w+h) %.2f"):format(p * (W + H))
            end
            local cross = ""
            if row.kind == "today" and not IsSecret(width) and width < H and p > 0 then
                cross = " |cffff4040CROSSES (width < h)|r"
            end
            Print("  %-8s width %s (same frame %s) %s, shown %s, anchors %s%s", row.key, Num(width), Num(now[i]),
                expect, Bool(row.fill:IsShown()), PointsText(row.fill), cross)
        end
    end)
end

local function IsKey(p)
    for _, key in _G.ipairs(KEY_P) do
        if _G.math.abs(p - key) < 1e-6 then return true end
    end
    return false
end

local function Sweep(label)
    StopTickers()
    local steps = {}
    for i = 0, 100 do
        steps[#steps + 1] = i / 100
    end
    steps[#steps + 1] = H / (W + H)
    _G.table.sort(steps)

    local index = 0
    for _, row in _G.ipairs(probe.rows) do -- undo a `set zero` or a mirror's range
        local bar = row.kind == "A" and row.track or row.bar
        bar:SetMinMaxValues(0, 1)
    end
    Print("%s: 0 to 1 over %d steps", label, #steps)
    AddTicker(_G.C_Timer.NewTicker(0.03, function()
        index = index + 1
        local p = steps[index]
        if not p or not probe then return end
        SetAll(p)
        if IsKey(p) then
            Report(p, label)
        end
        if index == #steps then
            Print("%s done. |cffffff00/realdev barfill set 0.01|r or |cffffff00set h|r holds a value for a screenshot", label)
        end
    end, #steps))
end

-- Subcommands -------------------------------------------------------------------

local sub = {}

function sub.probe()
    EnsureProbe()
    SetAll(0)
    Print("probe shown: %d rows. Next: |cffffff00/realdev barfill sweep|r", #probe.rows)
    for _, row in _G.ipairs(probe.rows) do
        Print("  %-8s fill anchors %s, vertex offsets %s, snap %s bias %s", row.key, PointsText(row.fill),
            OffsetsText(row.fill), Bool(row.fill:IsSnappingToPixelGrid()), Num(row.fill:GetTexelSnappingBias()))
    end
end

local function SetRange(minValue, maxValue)
    for _, row in _G.ipairs(probe.rows) do
        local bar = row.kind == "A" and row.track or row.bar
        bar:SetMinMaxValues(minValue, maxValue)
    end
end

-- `set zero`: a range of 0..0 with value 0, as a dead unit may report (max 0).
-- Today's bars hide their fill in Lua on a zero max; the tracks have only the
-- engine, so this shows what the engine draws for an empty range.
function sub.set(value)
    EnsureProbe()
    StopTickers()
    if value == "zero" then
        SetRange(0, 0)
        SetAll(0)
        Report(0, "zero range (0..0), value 0")
        Print("  any blue showing here is what the engine draws for an empty range; |cffffff00set 0.5|r puts the range back")
        return
    end
    local p = value == "h" and H / (W + H) or _G.tonumber(value)
    if not p then
        Print("usage: /realdev barfill set <0..1 | h | zero>")
        return
    end
    SetRange(0, 1)
    SetAll(p)
    Report(p, "set")
end

function sub.sweep()
    EnsureProbe()
    Sweep("sweep")
end

function sub.reverse()
    EnsureProbe()
    probe.reversed = not probe.reversed
    for _, row in _G.ipairs(probe.rows) do
        if row.kind == "A" then
            row.track:SetReverseFill(probe.reversed)
        else
            row.bar:SetReverseFill(probe.reversed)
        end
    end
    Print("fill direction now %s (run reverse again to flip back)", probe.reversed and "reversed" or "normal")
    Sweep(probe.reversed and "reverse sweep" or "sweep")
end

local function DurationText(ok, duration, mine)
    if not ok then
        return ("error: %s"):format(tostring(duration))
    end
    if duration == nil then return "nil" end
    local text = type(duration)
    if mine and _G.rawequal(duration, mine) then
        text = text .. ", the same object"
    end
    if type(duration) == "userdata" or type(duration) == "table" then
        local okZero, isZero = _G.pcall(duration.IsZero, duration)
        local okLeft, left = _G.pcall(duration.GetRemainingDuration, duration)
        text = text .. (", IsZero %s, remaining %s"):format(okZero and Bool(isZero) or "?", okLeft and Num(left) or "?")
    end
    return text
end

function sub.timer(arg2, arg3)
    EnsureProbe()
    StopTickers()
    local drain = arg2 == "drain" or arg3 == "drain"
    local both = arg2 == "both" or arg3 == "both"
    local direction = drain and TimerDir.RemainingTime or TimerDir.ElapsedTime

    local duration = _G.C_DurationUtil.CreateDuration()
    duration:SetTimeFromStart(_G.GetTime(), 3)

    for _, row in _G.ipairs(probe.rows) do
        local target = row.kind == "A" and row.track or row.bar
        local ok, err = _G.pcall(Native(target, "SetTimerDuration"), target, duration, Interp.Immediate, direction)
        if not ok then
            Print("  %-8s SetTimerDuration error: %s", row.key, tostring(err))
        end
        if row.kind == "A" and both then
            ok, err = _G.pcall(Native(row.bar, "SetTimerDuration"), row.bar, duration, Interp.Immediate, direction)
            if not ok then
                Print("  %-8s outer SetTimerDuration error: %s", row.key, tostring(err))
            end
        end
    end
    Print("timer: 3 s, %s, %s", drain and "RemainingTime (drain)" or "ElapsedTime (fill)",
        both and "on the tracks AND the outer bars" or "on the tracks only (outer bars untouched)")

    for _, row in _G.ipairs(probe.rows) do
        if row.kind == "A" then
            -- pcall is not the last argument here, so keep its two results apart:
            -- inline it would be cut to one value and print our own duration.
            local okOuter, outerDuration = _G.pcall(Native(row.bar, "GetTimerDuration"), row.bar)
            Print("  %-8s outer GetTimerDuration: %s", row.key, DurationText(okOuter, outerDuration, duration))
            local okTrack, trackDuration = _G.pcall(Native(row.track, "GetTimerDuration"), row.track)
            Print("  %-8s track GetTimerDuration: %s", row.key, DurationText(okTrack, trackDuration, duration))
        end
    end

    local samples = { 0.1, 1.5, 2.9, 3.3 }
    for _, at in _G.ipairs(samples) do
        AddTicker(_G.C_Timer.NewTimer(at, function()
            if not probe then return end
            local parts = {}
            for _, row in _G.ipairs(probe.rows) do
                local width = row.fill:GetWidth()
                local flag = ""
                if row.kind == "today" and not IsSecret(width) and width > 0 and width < H then
                    flag = " CROSSES"
                end
                parts[#parts + 1] = ("%s %s%s"):format(row.key, Num(width), flag)
            end
            Print("  t=%.1fs widths: %s", at, _G.table.concat(parts, " | "))
        end))
    end
end

-- `stale`: does a finished timer come back? Both tracks get a 1 s timer on a
-- 0..1 range. After it ends, SetValue(0.3). A23 first tries to clear the timer
-- with a zero duration (no clear call is documented). Then the range changes to
-- 0..2 with no SetValue: if the value stays, both read 30 (0.3 of 2 on 200);
-- if the timer's value (1 s) comes back, 100.
function sub.stale()
    EnsureProbe()
    StopTickers()
    local keep, cleared = probe.A14, probe.A23
    local function Line(label)
        local parts = {}
        for _, row in _G.ipairs({ keep, cleared }) do
            local ok, duration = _G.pcall(Native(row.track, "GetTimerDuration"), row.track)
            local okZ, isZero = false, nil
            if ok and duration then
                okZ, isZero = _G.pcall(duration.IsZero, duration)
            end
            parts[#parts + 1] = ("%s width %s value %s timer %s"):format(row.key, Num(row.fill:GetWidth()),
                Num(row.track:GetValue()), (ok and duration == nil) and "nil" or (okZ and ("IsZero " .. Bool(isZero)) or "?"))
        end
        Print("  %s: %s", label, _G.table.concat(parts, " | "))
    end

    local duration = _G.C_DurationUtil.CreateDuration()
    duration:SetTimeFromStart(_G.GetTime(), 1)
    for _, row in _G.ipairs({ keep, cleared }) do
        row.track:SetMinMaxValues(0, 1)
        row.track:SetTimerDuration(duration, Interp.Immediate, TimerDir.ElapsedTime)
    end
    Print("stale: a 1 s timer on the A14 and A23 tracks (range 0..1)")

    AddTicker(_G.C_Timer.NewTimer(1.5, function()
        for _, row in _G.ipairs({ keep, cleared }) do
            row.track:SetValue(0.3)
        end
        _G.C_Timer.After(0, function() Line("+1.5s timer done, SetValue(0.3) (expect 60)") end)
    end))
    AddTicker(_G.C_Timer.NewTimer(1.8, function()
        local zero = _G.C_DurationUtil.CreateDuration()
        local ok, err = _G.pcall(cleared.track.SetTimerDuration, cleared.track, zero, Interp.Immediate, TimerDir.ElapsedTime)
        cleared.track:SetValue(0.3)
        Print("  +1.8s A23: SetTimerDuration(zero duration) %s, then SetValue(0.3)", ok and "ok" or ("error: " .. tostring(err)))
        _G.C_Timer.After(0, function() Line("+1.8s") end)
    end))
    AddTicker(_G.C_Timer.NewTimer(2.2, function()
        for _, row in _G.ipairs({ keep, cleared }) do
            row.track:SetMinMaxValues(0, 2)
        end
        _G.C_Timer.After(0, function()
            Line("+2.2s range now 0..2, no SetValue (value kept: 30; timer back: 100)")
        end)
    end))
    -- Added after the first run: SetValue ignored while a timer is held, and
    -- GetTimerDuration nil after SetMinMaxValues. Does SetValue work again now?
    AddTicker(_G.C_Timer.NewTimer(2.6, function()
        for _, row in _G.ipairs({ keep, cleared }) do
            row.track:SetValue(0.3)
        end
        _G.C_Timer.After(0, function()
            Line("+2.6s SetValue(0.3) on range 0..2 (works again: 30; still held: 200 or 0)")
            Print("  |cffffff00set 0.5|r puts the range back")
        end)
    end))
end

-- The share of the bar a fill width stands for, per writer's formula.
local function Share(width, kind)
    if IsSecret(width) or type(width) ~= "number" then return "?" end
    local share
    if kind == "today" then
        share = width / (W + H)   -- the engine's p*(w+h)
    elseif kind == "lua" then
        share = (width - H) / W   -- SetBarValue's h + p*w
    else
        share = width / W         -- the track's p*w
    end
    return ("%.2f"):format(share)
end

-- Side by side, the same jump from 0.2 to 0.9 on three bars:
--   today14  the HuD as built: AngleStatusBar with Lua smoothing on, the engine also writing
--   lua14    Lua only (native fill disabled, as Stagger): today's smoothing curve on its own
--   A14      the track: the engine's ExponentialEaseOut, no Lua
function sub.smooth()
    EnsureProbe()
    StopTickers()
    if not probe.lua14 then
        local bar = ASB():CreateAngle("StatusBar", nil, probe)
        bar:SetAngleVertex(1, 4)
        bar:SetSize(W, H)
        bar:SetFrameLevel(probe:GetFrameLevel() + 3)
        bar:DisableNativeFill()
        bar:SetSmooth(false)
        bar:SetStatusBarColor(0.95, 0.8, 0.2)
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(0)
        AddRow({ key = "lua14", kind = "lua", bar = bar, fill = bar.fill }, "Lua-only 1,4")
    end

    local today, lua, row = probe.today14, probe.lua14, probe.A14
    local track = row.track
    today.bar:SetSmooth(false)
    lua.bar:SetSmooth(false)
    today.bar:SetValue(0.2)
    lua.bar:SetValue(0.2)
    track:SetValue(0.2)
    Print("smooth: today14 (HuD as built, Lua smoothing on), lua14 (Lua only) and A14 (engine ease) at 0.2; all go to 0.9 in 0.3 s")
    Print("  the numbers are each bar's share (0.20 to 0.90) from its width")

    AddTicker(_G.C_Timer.NewTimer(0.3, function()
        today.bar:SetSmooth(true)
        lua.bar:SetSmooth(true)
        today.bar:SetValue(0.9)
        lua.bar:SetValue(0.9)
        track:SetValue(0.9, Interp.ExponentialEaseOut)
        local count, samples = 0, 20
        AddTicker(_G.C_Timer.NewTicker(0.05, function()
            count = count + 1
            local okB, busy = _G.pcall(track.IsInterpolating, track)
            Print("  +%.2fs today14 %s | lua14 %s | A14 %s (interpolating %s)", count * 0.05,
                Share(today.fill:GetWidth(), "today"), Share(lua.fill:GetWidth(), "lua"),
                Share(row.fill:GetWidth(), "A"), okB and Bool(busy) or "n/a")
            if count == samples then
                -- back to immediate, so set and sweep land at once again
                today.bar:SetSmooth(false)
                lua.bar:SetSmooth(false)
            end
        end, samples))
    end))
end

local function RowFor(bar)
    local meta = ASB():GetBarMeta(bar)
    if meta and meta.leftVertex % 2 == 0 then
        return probe.A23
    end
    return probe.A14
end

local function HookTargetHealth(health)
    if hooked.health then return end
    hooked.health = true
    _G.hooksecurefunc(health, "SetMinMaxValues", function(_, minValue, maxValue)
        local row = mirror.target
        if not row then return end
        local ok, err = _G.pcall(row.track.SetMinMaxValues, row.track, minValue, maxValue)
        if not ok and Throttle("target minmax", 2) then
            Print("mirror target: track SetMinMaxValues error: %s", tostring(err))
        end
        row.maxSecret = IsSecret(maxValue)
    end)
    _G.hooksecurefunc(health, "SetValue", function(self, value, interpolation)
        local row = mirror.target
        if not row then return end
        local ok, err
        if interpolation ~= nil then
            ok, err = _G.pcall(row.track.SetValue, row.track, value, interpolation)
        else
            ok, err = _G.pcall(row.track.SetValue, row.track, value)
        end
        if Throttle("target value") then
            Print("mirror target: value secret %s, max secret %s, forwarded %s%s | track width %s | HuD fill width %s",
                Bool(IsSecret(value)), Bool(row.maxSecret), tostring(ok), ok and "" or (" (" .. tostring(err) .. ")"),
                Num(row.fill:GetWidth()), Num(self.fill and self.fill:GetWidth()))
        end
    end)
end

local function HookTargetCast(castbar)
    if hooked.cast then return end
    hooked.cast = true
    _G.hooksecurefunc(castbar, "SetTimerDuration", function(self, duration, interpolation, direction)
        local row = mirror.cast
        if not row then return end
        row.track:SetReverseFill(not not self:GetReverseFill())
        local ok, err = _G.pcall(row.track.SetTimerDuration, row.track, duration,
            interpolation or Interp.Immediate, direction or TimerDir.ElapsedTime)
        local okS, hasSecret = false, nil
        if duration then
            okS, hasSecret = _G.pcall(duration.HasSecretValues, duration)
        end
        Print("mirror targetcast: duration has secret values %s, direction %s, forwarded %s%s | track width %s",
            okS and Bool(hasSecret) or "?", tostring(direction), tostring(ok), ok and "" or (" (" .. tostring(err) .. ")"),
            Num(row.fill:GetWidth()))
        AddTicker(_G.C_Timer.NewTimer(0.5, function()
            if mirror.cast then
                Print("  0.5s later: track width %s, HuD cast fill width %s", Num(row.fill:GetWidth()),
                    Num(self.fill and self.fill:GetWidth()))
            end
        end))
    end)
end

function sub.mirror(which)
    if which == "off" then
        mirror.target, mirror.cast = nil, nil
        Print("mirrors off")
        return
    end

    local frame = _G.RealUITargetFrame
    if not frame then
        Print("RealUITargetFrame not found")
        return
    end
    EnsureProbe()

    if which == "target" then
        local health = frame.Health
        if not health then
            Print("the target frame has no Health")
            return
        end
        HookTargetHealth(health)
        if mirror.target then
            mirror.target = nil
            Print("mirror target off")
            return
        end
        local row = RowFor(health)
        mirror.target = row
        row.track:SetReverseFill(not not health:GetReverseFill())
        _G.pcall(row.track.SetMinMaxValues, row.track, Native(health, "GetMinMaxValues")(health))
        _G.pcall(row.track.SetValue, row.track, Native(health, "GetValue")(health))
        Print("mirror target on: the target's health drives the %s track. Target an enemy and enter combat", row.key)
    elseif which == "targetcast" then
        local castbar = frame.Castbar
        if not castbar then
            Print("the target frame has no Castbar")
            return
        end
        HookTargetCast(castbar)
        if mirror.cast then
            mirror.cast = nil
            Print("mirror targetcast off")
            return
        end
        mirror.cast = RowFor(castbar)
        Print("mirror targetcast on: the target's casts drive the %s track. Target a caster", mirror.cast.key)
    else
        Print("usage: /realdev barfill mirror target | targetcast | off")
    end
end

function sub.stack()
    EnsureProbe()
    StopTickers()
    local row = probe.A14
    local outer, track = row.bar, row.track
    track:SetValue(0.6)

    if not row.overlay then
        local overlay = _G.CreateFrame("Frame", nil, outer)
        overlay:SetAllPoints(outer)
        overlay:SetFrameLevel(track:GetFrameLevel() + 1)
        row.overlay = overlay

        for _, key in _G.ipairs({ "top", "bottom", "left", "right" }) do
            local ok, err = _G.pcall(outer[key].SetParent, outer[key], overlay)
            if not ok then
                Print("  border %s SetParent error: %s", key, tostring(err))
            end
        end

        local tick = overlay:CreateTexture(nil, "OVERLAY")
        tick:SetColorTexture(1, 1, 1, 0.9)
        tick:SetSize(2, H)
        tick:SetPoint("LEFT", outer, "LEFT", H / 2 + W * 0.3, 0)

        local safeZone = overlay:CreateTexture(nil, "ARTWORK")
        safeZone:SetColorTexture(0.9, 0.2, 0.2, 0.6)
        safeZone:SetSize(W * 0.15, H)
        safeZone:SetPoint("LEFT", outer, "LEFT", H / 2 + W * 0.45, 0)

        local healthBG = ASB():CreateAngle("StatusBar", nil, probe)
        healthBG:SetAngleVertex(1, 4)
        healthBG:SetSize(W, H)
        healthBG:SetAllPoints(outer)
        healthBG:SetFrameLevel(outer:GetFrameLevel() - 1)
        healthBG.bg:SetAlpha(0)
        healthBG.top:Hide()
        healthBG.bottom:Hide()
        healthBG.left:Hide()
        healthBG.right:Hide()
        healthBG:SetSmooth(false)
        healthBG:SetStatusBarColor(0.78, 0.15, 0.15)
        healthBG:SetMinMaxValues(0, 1)
        healthBG:SetValue(1)
        row.healthBG = healthBG
    end

    Print("stack on the A14 bar (track at 0.6). Frame levels: HealthBG-style %d, outer %d (its background), track %d (fill), overlay %d (border, tick, safe zone)",
        row.healthBG:GetFrameLevel(), outer:GetFrameLevel(), track:GetFrameLevel(), row.overlay:GetFrameLevel())
    Print("  expected: border, white tick and red safe zone over the blue fill; the red HealthBG-style bar under the fill, visible past it")
    Print("  border parent now: %s", outer.top:GetParent() == row.overlay and "the overlay" or "still the outer bar")
end

local function AbsorbGlow()
    local row = probe.A14
    if row.glow then return row.glow end
    local glow = row.track:CreateTexture(nil, "OVERLAY")
    glow:SetColorTexture(1, 1, 1, 0.9)
    glow:SetSize(4, H)
    glow:SetPoint("BOTTOMLEFT", row.bar, "BOTTOMLEFT", W - 4, 0)
    glow:SetVertexOffset(1, H, 0) -- the bar's slant, as a row shift
    glow:SetVertexOffset(3, H, 0)
    row.glow = glow
    return glow
end

-- The player's values can be secret (in combat on Midnight even your own), so
-- the bars are the reading: A 1,4 = health, A 2,3 = the MissingHealth absorb
-- amount on the same scale, the glow on A 1,4's full end = the clamped flag.
-- Secret values go into the bars as they are; Lua never compares them.
local function ReadAbsorb(calc, glow, quiet)
    local clampEnum = _G.Enum.UnitDamageAbsorbClampMode
    calc:SetDamageAbsorbClampMode(clampEnum.MissingHealth)
    _G.UnitGetDetailedHealPrediction("player", "player", calc)
    local amount, clamped = calc:GetDamageAbsorbs()
    local cur, max = calc:GetCurrentHealth(), calc:GetMaximumHealth()
    local okG, errG = _G.pcall(glow.SetAlphaFromBoolean, glow, clamped, 1, 0)

    local health, shield = probe.A14.track, probe.A23.track
    local okH = _G.pcall(health.SetMinMaxValues, health, 0, max) and _G.pcall(health.SetValue, health, cur)
    local okS = _G.pcall(shield.SetMinMaxValues, shield, 0, max) and _G.pcall(shield.SetValue, shield, amount)

    calc:SetDamageAbsorbClampMode(clampEnum.MaximumHealth)
    _G.UnitGetDetailedHealPrediction("player", "player", calc)
    local amountMax, clampedMax = calc:GetDamageAbsorbs()

    if quiet and (IsSecret(amount) or not Throttle("absorb", 1)) then return end
    Print("absorb: health %s / %s | MissingHealth: amount %s clamped %s | MaximumHealth (today): amount %s clamped %s | glow %s | bars %s",
        Num(cur), Num(max), Num(amount), Bool(clamped), Num(amountMax), Bool(clampedMax),
        okG and "ok" or ("error: " .. tostring(errG)), (okH and okS) and "ok" or "error")
end

function sub.absorb(mode)
    EnsureProbe()
    StopTickers()
    if not _G.CreateUnitHealPredictionCalculator then
        Print("CreateUnitHealPredictionCalculator is missing on this client")
        return
    end
    probe.calc = probe.calc or _G.CreateUnitHealPredictionCalculator()
    local glow = AbsorbGlow()
    Print("absorb: A 1,4 = your health, A 2,3 = the shield under the MissingHealth clamp (same scale), white glow at A 1,4's right end = clamped")
    ReadAbsorb(probe.calc, glow)
    if mode == "watch" then
        Print("watching for 30 s (the bars update 4 times a second; lines print only while the values are readable)")
        AddTicker(_G.C_Timer.NewTicker(0.25, function()
            if probe then ReadAbsorb(probe.calc, glow, true) end
        end, 120))
    end
end

function sub.mask()
    EnsureProbe()
    if not probe.M14 then
        local bar = _G.CreateFrame("StatusBar", nil, probe)
        bar:SetSize(W + H, H)
        bar:SetFrameLevel(probe:GetFrameLevel() + 3)

        -- the shape as today's background draws it, for comparison
        local shape = bar:CreateTexture(nil, "BACKGROUND")
        shape:SetAllPoints()
        shape:SetColorTexture(0.5, 0.5, 0.5, 0.35)
        shape:SetVertexOffset(1, H, 0)
        shape:SetVertexOffset(4, -H, 0)

        local fill = bar:CreateTexture(nil, "ARTWORK")
        fill:SetColorTexture(1, 1, 1)
        bar:SetStatusBarTexture(fill)
        bar:SetStatusBarColor(0.95, 0.6, 0.2)

        local mask = bar:CreateMaskTexture()
        mask:SetTexture("Interface\\Buttons\\WHITE8x8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(bar)
        local has = type(mask.SetVertexOffset) == "function"
        local ok1, err1, ok2, err2 = false, "no method", false, "no method"
        if has then
            ok1, err1 = _G.pcall(mask.SetVertexOffset, mask, 1, H, 0)
            ok2, err2 = _G.pcall(mask.SetVertexOffset, mask, 4, -H, 0)
        end
        fill:AddMaskTexture(mask)

        bar:SetMinMaxValues(0, 1)
        local row = AddRow({ key = "M14", kind = "M", bar = bar, fill = fill, mask = mask }, "M 1,4")
        Print("mask: MaskTexture SetVertexOffset present %s; calls %s / %s%s", tostring(has), tostring(ok1), tostring(ok2),
            (ok1 and ok2) and "" or (" (" .. tostring(err1) .. " / " .. tostring(err2) .. ")"))
        if has then
            Print("  mask vertex offsets read back %s", OffsetsText(row.mask))
        end
    end
    probe.M14.bar:SetValue(0.5)
    Print("M14 at 0.5: the orange fill should be clipped to the grey shape (slanted ends, a straight moving edge)")
end

-- read: every angled HuD bar --------------------------------------------------

local FRAMES = {
    "RealUIPlayerFrame", "RealUITargetFrame", "RealUIFocusFrame", "RealUIFocusTargetFrame",
    "RealUIPetFrame", "RealUITargetTargetFrame", "RealUIBossFrame1", "RealUIArenaFrame1",
}
local KEYS = { "Health", "HealthBG", "Power", "PowerBG", "Castbar", "Stagger" }
local PREDICTIONS = { "HealingAll", "DamageAbsorb", "HealAbsorb" }

local function ReadBar(label, bar, seen)
    if not bar or seen[bar] then return end
    seen[bar] = true
    local meta = ASB():GetBarMeta(bar)
    if not meta or not bar.fill then return end

    local nativeTexture = Native(bar, "GetStatusBarTexture")(bar)
    local writer = nativeTexture == bar.fill and "engine + Lua" or "Lua only (native fill disabled)"
    if bar.track then
        writer = "track (model A)"
    end
    local h, maxWidth = meta.minWidth, meta.maxWidth
    local w = (type(h) == "number" and type(maxWidth) == "number" and not IsSecret(h) and not IsSecret(maxWidth))
        and maxWidth - h or nil
    local fill = bar.fill

    Print("%s: shown %s, frame %s (w %s h %s), vertices %d,%d, reverse %s, smooth %s, secret range %s, writer %s",
        label, Bool(bar:IsShown()), Num(bar:GetWidth()), Num(w), Num(h), meta.leftVertex or 0, meta.rightVertex or 0,
        tostring(meta.isReverseFill), tostring(meta.smooth), tostring(meta.hasSecretRange), writer)
    Print("    fill width %s, anchors %s, vertex x %s, snap %s bias %s | bg snap %s",
        Num(fill:GetWidth()), PointsText(fill), OffsetsText(fill), Bool(fill:IsSnappingToPixelGrid()),
        Num(fill:GetTexelSnappingBias()), bar.bg and Bool(bar.bg:IsSnappingToPixelGrid()) or "n/a")
    if bar.track then
        Print("    track width %s, track fill width %s", Num(bar.track:GetWidth()),
            Num(bar.track:GetStatusBarTexture():GetWidth()))
    end
end

function sub.read()
    local count = 0
    for _, name in _G.ipairs(FRAMES) do
        local frame = _G[name]
        if frame then
            local seen = {}
            local short = name:gsub("^RealUI", ""):gsub("Frame", "")
            for _, key in _G.ipairs(KEYS) do
                local bar = frame[key]
                if bar and ASB():GetBarMeta(bar) then
                    ReadBar(short .. "." .. key, bar, seen)
                    count = count + 1
                end
            end
            local health = frame.Health
            if health then
                for _, key in _G.ipairs(PREDICTIONS) do
                    local bar = health[key]
                    if bar and ASB():GetBarMeta(bar) then
                        ReadBar(short .. ".Health." .. key, bar, seen)
                        count = count + 1
                    end
                end
            end
            local classPower = frame.ClassPower
            if classPower then
                for i = 1, #classPower do
                    if ASB():GetBarMeta(classPower[i]) then
                        ReadBar(("%s.ClassPower[%d]"):format(short, i), classPower[i], seen)
                        count = count + 1
                    end
                end
            end
        end
    end
    Print("read: %d angled bars", count)
end

function sub.clear()
    StopTickers()
    mirror.target, mirror.cast = nil, nil
    if probe then
        probe:Hide()
    end
    Print("probe hidden, mirrors and timers stopped (the hooks stay in place but idle until a /reload)")
end

local ORDER = { "probe", "set", "sweep", "reverse", "timer", "stale", "smooth", "mirror", "stack", "absorb", "mask", "read", "clear" }

function ns.commands:barfill(arg, arg2, arg3)
    local handler = arg and sub[arg]
    if not handler then
        Print("usage: /realdev barfill <%s>", _G.table.concat(ORDER, " | "))
        Print("  set <0..1 or h or zero>, timer [drain] [both], mirror <target or targetcast or off>, absorb [watch]")
        return
    end
    handler(arg2, arg3)
end
