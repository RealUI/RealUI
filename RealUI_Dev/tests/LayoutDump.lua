local ADDON_NAME, ns = ... -- luacheck: ignore

-- B47/B12 reference-layout capture: Arnvid positions everything in game by
-- hand, then `/realdev layoutdump` prints every value the defaults need —
-- pinned element positions straight from their DBs, and the small unit
-- frames' offsets RELATIVE to their anchor frames, computed from live rects
-- in exactly the coordinate form the UnitFrames `positions` table uses.
-- Paste the output back; the numbers get baked into the defaults.
--
-- layout-blueprint group 4 (measuring session B) adds, after those lines:
--   * one header line: client, build, screen, UI scale, display preset, HuD
--     size, layout and spec;
--   * the band (M1, and M4 at the shipped arrangement), the raid and party
--     anchors as offsets from RealUIGroupLink (M2, M3; M11 under "Left
--     side"), boss and arena frame 1 as offsets from the target frame (M5,
--     M7), the boss column and its aura rows where they stand (M6);
--   * PASS / FAIL where the design gives the expected value: the band at 166
--     (LB-D19), the raid preview centred on the band at 1, 4 and 8 groups
--     (LB-D2 b), each LB-D18 Edit Mode entry at its template anchor.
-- Numbers that are baked are printed with their capture ID and no verdict.
-- The output goes to a copy window (LibTextDump, the project's habit for
-- long output: Ctrl+A, Ctrl+C), with one summary line in chat.
--
-- `/realdev layoutdump screen` reads the same at this screen's own HuD
-- defaults (see ClearScreenKeys below), for the second screen of session B.
-- `/realdev layoutcycle` is the scripted part of session B step 4 that
-- `/realdev grouplink` does not cover; `/realdev raidpreview <1-8>` sets the
-- test mode raid preview's group count (task 4.2).

local RealUI = _G.RealUI

local function fmt(v)
    if type(v) ~= "number" or _G.issecretvalue(v) then return tostring(v) end
    return ("%.1f"):format(v)
end

local function rect(frame)
    if not frame then return nil end
    local l, b, w, h = frame:GetRect()
    if not l or _G.issecretvalue(l) or _G.issecretvalue(b) then return nil end
    return l, b, w or 0, h or 0
end

-- The positions-table semantics per frame (see UnitFrames.lua RepositionFrames):
--   pet          BOTTOMLEFT  -> player BOTTOMLEFT
--   focus        BOTTOMLEFT  -> player BOTTOMLEFT
--   focustarget  TOPLEFT     -> focus  BOTTOMLEFT
--   targettarget BOTTOMRIGHT -> target BOTTOMRIGHT
local function RelativeOffset(frame, anchor, mode)
    local fl, fb, fw, fh = rect(frame)
    local al, ab, aw = rect(anchor)
    if not fl or not al then return nil end

    if mode == "BOTTOMLEFT" then
        return fl - al, fb - ab
    elseif mode == "BOTTOMRIGHT" then
        return (fl + fw) - (al + aw), fb - ab
    elseif mode == "TOPLEFT_TO_BOTTOMLEFT" then
        return fl - al, (fb + fh) - ab
    end
end

-- Alignment grid moved into RealUI as `/realui grid [spacing]`
-- (RealUI/Core/AlignGrid.lua); kept here as an alias for muscle memory.
function ns.commands:grid(arg)
    RealUI:ToggleAlignGrid(arg)
end

--[[ layout-blueprint group 4: shared helpers ]]--

local HALF = 0.5
local BAND_HEIGHT = 166     -- LB-D19
local DAILY_HEIGHT = 2160   -- the screen the 166 is computed for
local DAILY_PRESET = "4k_desk" -- and its display preset (review finding 8)
local STEP_DELAY = 0.2      -- as /realdev grouplink: let a bar pass settle
local PREVIEW_COUNTS = { 1, 4, 8 } -- design.md, session B step 3

-- A rectangle in UIParent units: left, bottom, width, height. nil when the
-- frame is missing or any value is secret (as rect() above). Frames with
-- their own scale are converted, so every reading shares one space.
local function URect(frame)
    if not frame then return nil end
    local l, b, w, h = frame:GetRect()
    if l == nil or b == nil or w == nil or h == nil then return nil end
    if _G.issecretvalue(l) or _G.issecretvalue(b) or _G.issecretvalue(w) or _G.issecretvalue(h) then
        return nil
    end
    local ratio = frame:GetEffectiveScale() / _G.UIParent:GetEffectiveScale()
    return l * ratio, b * ratio, w * ratio, h * ratio
end

local function Near(a, b)
    return _G.math.abs(a - b) <= HALF
end

local function GetAB()
    return _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
end

local function GetBand()
    local AB = GetAB()
    if AB and AB.GetLayoutBand then
        return AB:GetLayoutBand()
    end
end

local function LayoutId()
    return RealUI.cLayout == 2 and 2 or 1
end

-- Lay the bars and the HuD positioners out again, as the Vertical sliders do
-- (ConfigBar.lua). UpdatePositioners moves frames secure unit frames hang
-- from, so in combat both wait for the end of combat.
local function ApplyBars(who)
    local function Run()
        local ActionBars = RealUI:GetModule("ActionBars", true)
        if ActionBars and ActionBars.ApplyABSettings then
            ActionBars:ApplyABSettings()
        end
        RealUI:UpdatePositioners()
    end
    if not _G.InCombatLockdown() then return Run() end
    local waiter = _G.CreateFrame("Frame")
    waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
    waiter:SetScript("OnEvent", function(frame)
        frame:UnregisterAllEvents()
        Run()
    end)
    _G.print(("|cff00ccff[%s]|r the values are put back; the bars and the HuD follow when combat ends."):format(who))
end
ns.ApplyBars = ApplyBars

--[[ One run at a time (Fable review of the measuring tools, 2026-11-30:
     findings 1, 2, 4 and 5). `layoutdump` (both forms), `layoutcycle` and
     `/realdev grouplink` each register a run; while one is active the others
     refuse with one chat line, so a second run can never save the first's
     temporary state as the original.

     While a run is active one frame listens for:
       PLAYER_LOGOUT          the run's data put-back, which calls no frame
                              method (a /reload, logout or disconnect inside
                              a run saves the original values);
       PLAYER_REGEN_DISABLED  the run's full put-back, data and layout. The
                              event comes before the lockdown (the HuD config
                              bar closes on it, RealUI_Config/Config.lua), so
                              the bars and the HuD are laid out at once.
     A run also stops when the core profile or the layout is no longer the
     one it started on (RunStopped). ]]
local activeRun
local runWatcher = _G.CreateFrame("Frame")
runWatcher:SetScript("OnEvent", function(_, event)
    local run = activeRun
    if not run then return end
    if event == "PLAYER_LOGOUT" then
        _G.pcall(run.putBackData)
    elseif event == "PLAYER_REGEN_DISABLED" then
        run.stopped = run.stopped or "combat started"
        _G.pcall(run.putBack)
    end
end)

--- Register a run. putBackData writes the saved values back and calls no
--- frame method; putBack (optional) also lays out. Returns the run, or nil
--- after one chat line when another run is active.
local STALE_RUN = 10 -- s; every run ends in about 2 s

--- Is another run active? Prints the one refusal line when it is. A run
--- that never ended (an error outside every pcall, or a loading screen of
--- more than 10 s inside it) is stale: its data goes back, it is marked
--- stopped so its own chain ends at its next step (re-check NOTE 3), and
--- the guard is freed, rather than blocking until a /reload. Each command's
--- data put-back writes once only (re-check SHOULD 2), so the old chain's
--- own put-back later writes nothing.
function ns.RunBusy(name)
    if activeRun and _G.GetTime() - activeRun.started > STALE_RUN then
        activeRun.stopped = "a newer command took over"
        _G.pcall(activeRun.putBackData)
        _G.print(("|cff00ccff[%s]|r the earlier /realdev %s did not end; its values were put back. /reload lays them out."):format(
            name, activeRun.name))
        activeRun = nil
        runWatcher:UnregisterAllEvents()
    end
    if activeRun then
        _G.print(("|cff00ccff[%s]|r not now: /realdev %s is running (about 2 s). Run it again when that one's window opens."):format(
            name, activeRun.name))
        return true
    end
    return false
end

--- Wrap a data put-back so it writes once only, whoever calls it (the
--- command, the logout or combat handler, the stale rule). Re-check SHOULD
--- 2: a run that is put back and later seen again must not write its old
--- values over what changed since.
function ns.Once(fn)
    local done = false
    return function(...)
        if done then return end
        done = true
        return fn(...)
    end
end

function ns.BeginRun(name, putBackData, putBack)
    if ns.RunBusy(name) then return nil end
    activeRun = {
        name = name,
        putBackData = putBackData,
        putBack = putBack or putBackData,
        profile = RealUI.db:GetCurrentProfile(),
        layout = RealUI.cLayout,
        started = _G.GetTime(),
    }
    runWatcher:RegisterEvent("PLAYER_LOGOUT")
    runWatcher:RegisterEvent("PLAYER_REGEN_DISABLED")
    return activeRun
end

function ns.EndRun(run)
    if not run or activeRun ~= run then return end
    activeRun = nil
    runWatcher:UnregisterAllEvents()
end

--- Why the run has to stop now, or nil: combat, or a core profile or layout
--- other than the one it started on.
function ns.RunStopped(run)
    if not run.stopped then
        if RealUI.db:GetCurrentProfile() ~= run.profile then
            run.stopped = "the core profile changed"
        elseif RealUI.cLayout ~= run.layout then
            run.stopped = "the layout changed"
        elseif _G.InCombatLockdown() then
            run.stopped = "combat started"
        end
    end
    return run.stopped
end

local LAYOUT_NAMES = { [1] = "DPS/Tank", [2] = "Healing" }

-- The anchor's BOTTOM against the link's BOTTOM: the GROUP_DEFAULTS form.
local function BottomOffset(frame, link)
    local fl, fb, fw = URect(frame)
    local ll, lb, lw = URect(link)
    if not (fl and ll) then return nil end
    return (fl + fw / 2) - (ll + lw / 2), fb - lb
end

-- Frame 1's TOPLEFT against the target frame's TOPRIGHT: the
-- BOSS_NEAR_TARGET form (x the gap, y frame 1's top above the target's top).
local function TargetOffset(frame)
    local fl, fb, _, fh = URect(frame)
    local tl, tb, tw, th = URect(_G.RealUITargetFrame)
    if not (fl and tl) then return nil end
    return fl - (tl + tw), (fb + fh) - (tb + th)
end

-- Collected output: a copy window when LibTextDump is there, else chat.
local function NewOutput(title)
    local out = { lines = {}, pass = 0, fail = 0, other = 0 }
    function out:Add(text, ...)
        self.lines[#self.lines + 1] = _G.select("#", ...) > 0 and text:format(...) or text
    end
    -- verdict: true PASS, false FAIL, "note" NOTE, "skip" SKIP
    function out:Check(verdict, text, ...)
        local tag = verdict == true and "PASS" or verdict == "note" and "NOTE"
            or verdict == "skip" and "SKIP" or "FAIL"
        if verdict == true then
            self.pass = self.pass + 1
        elseif verdict == false then
            self.fail = self.fail + 1
        else
            self.other = self.other + 1
        end
        self:Add(tag .. " " .. text, ...)
    end
    function out:Show(summary)
        local LTD = _G.LibStub("LibTextDump-1.0", true)
        local shown = false
        if LTD then
            shown = _G.pcall(function()
                local dump = LTD:New(title, 760, 520)
                for _, line in _G.ipairs(self.lines) do dump:AddLine(line) end
                dump:Display()
            end)
        end
        if not shown then
            for _, line in _G.ipairs(self.lines) do _G.print(line) end
        end
        local verdict = self.fail == 0 and "|cff00ff00PASS|r" or "|cffff4444FAIL|r"
        _G.print(("|cff00ccff[%s]|r %s: %d pass, %d fail, %d skip or note. %s%s"):format(title, verdict,
            self.pass, self.fail, self.other, summary or "", shown and " Text window open (Ctrl+A, Ctrl+C)." or ""))
    end
    return out
end

-- The one line the owner would otherwise write by hand.
local function HeaderLine()
    local version, build = _G.GetBuildInfo()
    local pw, ph = _G.GetPhysicalScreenSize()
    local uiW, uiH = _G.UIParent:GetSize()
    local display = RealUI.db.global.display
    local preset = display and display.presetId or "none"
    local settings = RealUI.db.profile.settings
    local hudSize = settings and settings.hudSize
    local layout = LayoutId()

    local spec = "none"
    local specInfo = _G.C_SpecializationInfo
    local index = specInfo and specInfo.GetSpecialization and specInfo.GetSpecialization()
    if index and index > 0 and specInfo.GetSpecializationInfo then
        local id, name = specInfo.GetSpecializationInfo(index)
        spec = ("%s (%s)"):format(tostring(name), tostring(id))
    end

    -- Review finding 6: the calculated defaults use HuDPositioning's
    -- in-memory size (set at login, 3 forced at 2160 high), not the profile's.
    local HP = RealUI.HuDPositioning
    local hud = HP and HP.GetHuDState and HP:GetHuDState() or {}

    return ("%s %s.%s | screen %dx%d | UIParent %.1fx%.1f, scale %.4f | preset %s | HuD size %s (in use %s, scale %s, HuD screen height %s) | layout %d %s | spec %s | profile %s"):format(
        RealUI.isForever and "Forever" or "retail", tostring(version), tostring(build),
        pw or 0, ph or 0, uiW, uiH, _G.UIParent:GetEffectiveScale(),
        tostring(preset), tostring(hudSize), tostring(hud.currentSize), tostring(hud.currentScale),
        tostring(hud.screenHeight), layout, LAYOUT_NAMES[layout],
        spec, tostring(RealUI.db:GetCurrentProfile()))
end

-- Is the band at the 4.3.0 default bar height on this layout, so 166 is the
-- expected value? The same test as /realdev grouplink's property 14. Returns
-- true, or the reason it is not.
local function BandDefaultState()
    local HP = RealUI.HuDPositioning
    local layout = LayoutId()
    local store = RealUI.db.profile.positions and RealUI.db.profile.positions[layout]
    local AB = GetAB()
    local state, baseline, _, newDefault
    if HP and HP.GetActionBarsYState then
        state, baseline, _, newDefault = HP:GetActionBarsYState(layout, store)
    end
    if not state then
        return "RealUI core has no bar gap state, or it is not calculated yet"
    elseif AB and AB.GetPlacement and AB:GetPlacement() == "free" then
        return "the bars are in Free placement"
    elseif state ~= "new" or baseline ~= newDefault then
        return ("the bar height on this layout is not this screen's 4.3.0 default (%s%s): `/realdev layoutdump screen` reads at the default"):format(
            tostring(state), (baseline ~= newDefault) and ", unmarked" or "")
    end
    -- Review finding 8: the band's height also carries HuDY.
    local hudY = type(store) == "table" and store.HuDY
    local calcHuDY = HP.GetPosition and HP:GetPosition(layout, "HuDY")
    if type(hudY) == "number" and type(calcHuDY) == "number" and not Near(hudY, calcHuDY) then
        return ("the HuD Vertical on this layout (HuDY %.1f) is not this screen's calculated %.1f: `/realdev layoutdump screen` reads at the default"):format(
            hudY, calcHuDY)
    end
    -- Review finding 6: size 3 kept from a 2160-high start on a smaller screen.
    local hud = HP.GetHuDState and HP:GetHuDState()
    local _, ph = _G.GetPhysicalScreenSize()
    if hud and hud.currentSize == 3 and (ph or 0) < DAILY_HEIGHT then
        return "HuD size 3 is in use below 2160 high (the session began on a larger screen): /reload on this screen first"
    end
    return true
end

-- The raid or party anchor's saved data on this layout, read only (nothing
-- is created; Raid.lua's GetGroupLayoutDB creates what is missing).
local function GroupState(UF, which)
    local rdb = UF.db.profile.units.raid
    local ldb = type(rdb.layouts) == "table" and rdb.layouts[LayoutId()]
    local saved = type(ldb) == "table" and ldb[which]
    local position = UF:GetGroupPosition()
    if type(saved) == "table" and next(saved) ~= nil then
        return saved.anchorTo == "bars" and "dragged in the band" or "dragged on the screen", position
    end
    return position == "bars" and "linked default" or "Left side default", position
end

--[[ The sections of the dump ]]--

local function DumpBand(out)
    local band, info = GetBand()
    if not band then
        out:Add("M1 band: none (RealUI_ActionBars gives no band); the link is on FALLBACK_BAND")
        return
    end
    local l, b, w, h = URect(band)
    local arrangement = ("%d+%d%s"):format(info.numTop or -1, info.numBottom or -1,
        info.reversed and " reversed" or "")
    if l then
        out:Add("M1 band: %s, placement %s, virtual %s | rect %.2f..%.2f x %.2f..%.2f (%.2f x %.2f) | info.height %.2f",
            arrangement, tostring(info.placement), tostring(info.virtual), l, l + w, b, b + h, w, h, info.height or -1)
    else
        out:Add("M1 band: %s, no readable rectangle | info.height %s", arrangement, fmt(info.height))
    end

    -- LB-D19: 166 at the default bar height, on both layouts.
    local state = BandDefaultState()
    local height = info.height
    if state ~= true then
        out:Check("skip", "band height 166 (LB-D19): %s", state)
    elseif type(height) ~= "number" then
        out:Check(false, "band height 166 (LB-D19): the band reports no height")
    else
        -- Review finding 8: 166 is computed for the daily preset; a FAIL
        -- only there, a NOTE on any other preset.
        local display = RealUI.db.global.display
        local daily = display and display.presetId == DAILY_PRESET
        if Near(height, BAND_HEIGHT) then
            out:Check(true, "band height %.2f (LB-D19: 166 within 0.5)", height)
        elseif daily then
            out:Check(false, "band height %.2f (LB-D19: 166 within 0.5)", height)
        else
            out:Check("note", "band height %.2f on this preset; 166 is the 4k_desk value: the owner decides (task 14.6)", height)
        end
    end

    -- M4: the band at the shipped arrangement (1+2, normal order, default
    -- bar height, HuD layout), the FALLBACK_BAND values. One value per
    -- layout: 8.2 bakes the daily preset's (review note 15).
    if l and info.numTop == 1 and info.numBottom == 2 and not info.reversed and state == true then
        out:Add("M4 band at the shipped arrangement: bottom %.2f, height %.2f, width %.2f (8.2 bakes the 4k_desk reading)", b, height, w)
    else
        out:Add("M4: not read here (needs 1+2, normal order, the default bar height, HuD Layout)")
    end
end

--- LB-D29 b: the party's orientation and the party block where it stands:
--- the live header while it has members, else the test mode preview
--- (UnitFrames:GetGroupBlockFrame). M3 reads the same for a row and a column,
--- so this is the line that tells them apart. The value is the profile's
--- `horizontal`; a stored value cannot be told from the default here (AceDB
--- copies the defaults into the current profile), but the default is the
--- row, so a column is always a stored `false`.
---
--- Fable review round 3 (SHOULD 1): the header's own `point` attribute is
--- printed too ("LEFT" a row, "TOP" a column, Groups/Raid.lua's
--- GetPartyLayoutAttributes). It is set once at the spawn, from the layout 1
--- profile on every load (B301), while the preview follows the current
--- profile, so the two can differ. A check line follows (round 3b: in the
--- dump's PASS/FAIL count), with the way on: the toggle while the layouts
--- differ, a reload after a change otherwise.
local HEADER_POINT = { LEFT = "row", TOP = "column" }

local function DumpPartyOrientation(out, UF)
    local rdb = UF.db.profile.units.raid
    local row = rdb.party and rdb.party.horizontal
    local profileWord = row and "row" or "column"
    local header = UF.partyHeader
    local point = header and header:GetAttribute("point")
    local headerPart, headerWord
    if point then
        headerWord = HEADER_POINT[point] or "unknown"
        headerPart = ("header %s (point %s)"):format(headerWord, _G.tostring(point))
    else
        headerPart = "header none (not spawned: Grid2, or the raid frames off)"
    end
    local block = UF.GetGroupBlockFrame and UF:GetGroupBlockFrame("party")
    local l, b, w, h = URect(block)
    local blockPart
    if l then
        blockPart = ("block %.2f..%.2f x %.2f..%.2f (%.2f x %.2f), %s"):format(l, l + w, b, b + h, w, h,
            block == header and "live party" or "test mode preview")
    else
        blockPart = "no block shown (test mode off and no party)"
    end
    out:Add("M3 party: %s (horizontal %s) | %s | %s", profileWord, _G.tostring(row), headerPart, blockPart)
    if not headerWord then return end
    if headerWord == profileWord then
        out:Check(true, "M3 party: the header and this profile agree (%s)", profileWord)
        return
    end
    local mixed = UF.GetPartyOrientationEverywhere and UF:GetPartyOrientationEverywhere() == nil
    out:Check(false, "M3 party: the header stands as a %s, this profile reads a %s: %s", headerWord, profileWord,
        mixed and "the layouts differ, and every load builds the header from the layout 1 profile (B301);"
            .. " Horizontal party layout sets both"
        or "the header is set at the spawn; reload after a change")
end

local function DumpGroups(out, UF, ctx)
    local link = _G.RealUIGroupLink
    if not (UF and UF.GetGroupPosition and link and _G.RealUIRaidAnchor) then
        out:Add("M2, M3: no group link or raid anchor (Grid2 loaded, raid frames off, or an older build)")
        return
    end
    for _, set in _G.ipairs({ { "M2", "raid", _G.RealUIRaidAnchor }, { "M3", "party", _G.RealUIPartyAnchor } }) do
        local id, which, anchor = set[1], set[2], set[3]
        local kind, position = GroupState(UF, which)
        local dx, dy = BottomOffset(anchor, link)
        if dx then
            out:Add("%s %s anchor from RealUIGroupLink: BOTTOM %.2f, %.2f (%s)", id, which, dx, dy, kind)
        else
            out:Add("%s %s anchor: no readable rectangle", id, which)
        end
        -- The 40-player block this anchor stands for, by the header anchor
        -- rule (Raid.lua AnchorHeader): BOTTOM on the anchor when linked,
        -- TOPLEFT on it otherwise. For the overlap list (M9).
        local al, ab, aw, ah = URect(anchor)
        if which == "raid" and al then
            local rdb = UF.db.profile.units.raid
            local spacing = rdb.spacing or 2
            local bw = (rdb.size.x + spacing) * 8 - spacing
            local bh = (rdb.size.y + spacing) * 5 - spacing
            local linked = kind == "linked default" or kind == "dragged in the band"
            local l = linked and (al + aw / 2 - bw / 2) or al
            -- B323: a linked block of 26 and up stands right of the stance
            -- bar where the centred one would meet it (Center 4).
            local clearLeft = linked and UF.GetRaidBlockClearLeft and UF:GetRaidBlockClearLeft(8)
            if clearLeft then l = clearLeft end
            local b = linked and ab or (ab + ah - bh)
            ctx.block = { l, b, l + bw, b + bh, linked and "linked" or "Left side" }
        end
        -- M11: the left-side position, from UIParent's LEFT.
        if position == "side" then
            local l, b, _, h = URect(anchor)
            if l then
                out:Add("M11 %s anchor, Left side, from UIParent: LEFT %.2f, %.2f (%s)", which, l,
                    b + h / 2 - _G.UIParent:GetHeight() / 2, kind)
            end
        end
    end
    DumpPartyOrientation(out, UF)
end

-- A saved drag of boss or arena frame 1 (the precondition of session B: none).
local function DragState(UF, unitKey)
    local unitDB = UF.db.profile.units[unitKey]
    local saved = unitDB and unitDB.framePoint
    if type(saved) == "table" and next(saved) ~= nil then
        return ("DRAGGED, anchorTo %s"):format(tostring(saved.anchorTo))
    end
    return "not dragged"
end

--[[ M6, the boss aura rows where they stand (2026-12-03). Each row is read
     from RealUI_Auras' own resolution, Rows.GetReadings: the side it hangs on
     (SIDE and SIDEFAR are resolved from the host's answer and its room, so
     the stored anchor alone does not say), its gap, its extent and its test
     mode boxes where they are shown. A row that is off is named off and adds
     no edge. The column's edge is given on each side that has a row: from the
     boxes when test mode shows them, else computed from the frames' edge, the
     gap and the extent. The boxes, when read, also give ctx.bossRows, the
     column with its rows, for M9. ]]
local BOSS_ROWS = { "bossDebuffs", "bossBuffs" }

local function DumpBossRows(out, UF, ctx)
    local Auras = _G.RealUI_Auras
    local Rows = Auras and Auras.Rows
    if not (Rows and Rows.GetReadings) then
        out:Add("M6 aura rows: RealUI_Auras not loaded, or no Rows.GetReadings")
        return
    end
    local column = ctx.boss
    local hosts = UF.GetAuraHosts and UF:GetAuraHosts("boss")
    local uiScale = _G.UIParent:GetEffectiveScale()
    local union = { column[1], column[2], column[3], column[4] }
    local parts, edges, boxesRead = {}, {}, false

    for _, rowKey in _G.ipairs(BOSS_ROWS) do
        local r = Rows.GetReadings(rowKey)
        if not r then
            parts[#parts + 1] = rowKey .. " unknown"
        elseif not r.enabled then
            parts[#parts + 1] = rowKey .. " off"
        else
            local resolved = r.resolved or {}
            local side = resolved.side
            local where
            if side then
                where = ("on the %s (%s, %s side)"):format(side, tostring(r.stored.anchor),
                    side == resolved.inner and "inner" or "outer")
            else
                where = ("at %s"):format(tostring(resolved.name or r.stored.anchor))
            end
            local gap = type(r.stored.gap) == "number" and r.stored.gap or 0
            local ext = r.extent
            parts[#parts + 1] = ("%s %s, gap %s, host room %s: %s"):format(rowKey, where, tostring(gap),
                r.hostRoom and ("%.0f"):format(r.hostRoom) or "none",
                ext and ("%.0f x %.0f (%s a line, %s line(s))"):format(ext.width, ext.height,
                    tostring(ext.perLine), tostring(ext.lines)) or "no extent")

            -- The row's test mode boxes in UIParent units. A box is a plain
            -- child of its host frame (Rows.lua), so it has the host's scale.
            local minL, minB, maxR, maxT
            for i, box in _G.ipairs(r.boxes or {}) do
                local host = hosts and hosts[i]
                if box and host then
                    local ratio = host:GetEffectiveScale() / uiScale
                    local l, b = box.left * ratio, box.bottom * ratio
                    local rt, t = l + box.width * ratio, b + box.height * ratio
                    minL = minL and _G.math.min(minL, l) or l
                    minB = minB and _G.math.min(minB, b) or b
                    maxR = maxR and _G.math.max(maxR, rt) or rt
                    maxT = maxT and _G.math.max(maxT, t) or t
                end
            end
            if minL then
                boxesRead = true
                union[1] = _G.math.min(union[1], minL)
                union[2] = _G.math.min(union[2], minB)
                union[3] = _G.math.max(union[3], maxR)
                union[4] = _G.math.max(union[4], maxT)
            end

            -- A row on a plain "LEFT" or "RIGHT" anchor has no resolved side
            -- (only SIDE and SIDEFAR are resolved); its anchor is its side.
            local edgeSide = side or ((r.stored.anchor == "LEFT" or r.stored.anchor == "RIGHT") and r.stored.anchor)
            if edgeSide == "LEFT" or edgeSide == "RIGHT" then
                side = edgeSide
                local edge, source
                if minL then
                    edge, source = (side == "LEFT") and minL or maxR, "test mode boxes"
                elseif ext then
                    -- Each row alone: two rows chained beside each other on
                    -- one side (no room, bossBuffs on) reach further.
                    edge = (side == "LEFT") and (column[1] - gap - ext.width) or (column[3] + gap + ext.width)
                    source = "computed: the frames' edge, the gap and this row's extent alone"
                end
                local held = edges[side]
                if edge and (not held or (side == "LEFT" and edge < held.edge)
                        or (side == "RIGHT" and edge > held.edge)) then
                    edges[side] = { edge = edge, rowKey = rowKey, source = source }
                end
            end
        end
    end

    out:Add("M6 aura rows, per frame: %s", _G.table.concat(parts, "; "))
    local function EdgeText(side, word)
        local held = edges[side]
        if not held then return word .. ": no row" end
        return ("%s edge %.2f (%s, %s)"):format(word, held.edge, held.rowKey, held.source)
    end
    out:Add("M6 column with the rows: %s | %s", EdgeText("LEFT", "left"), EdgeText("RIGHT", "right"))
    if boxesRead then
        ctx.bossRows = union
    end
end

local function DumpBossColumn(out, UF, ctx)
    if not (UF and UF.db and UF.GetBossPlacement) then
        out:Add("M5 to M7: the UnitFrames module is not there, or an older build")
        return
    end
    local placement = UF:GetBossPlacement()
    for _, set in _G.ipairs({ { "M5", "boss", _G.RealUIBossFrame1 }, { "M7", "arena", _G.RealUIArenaFrame1 } }) do
        local id, kind, frame = set[1], set[2], set[3]
        if not frame then
            out:Add("%s %s frame 1: not spawned", id, kind)
        else
            local x, y = TargetOffset(frame)
            local _, _, w, h = URect(frame)
            if x then
                out:Add("%s %s frame 1 from the target: TOPLEFT on TOPRIGHT %.2f, %.2f | frame %.2f x %.2f | placement %s, %s",
                    id, kind, x, y, w, h, placement, DragState(UF, kind))
            else
                out:Add("%s %s frame 1: no readable rectangle (target yourself, test mode on)", id, kind)
            end
        end
    end

    -- M6: the boss column, five frames and their cast bars.
    local showCastbar = UF.db.profile.boss.showCastbar ~= false
    local minL, minB, maxR, maxT
    local function Grow(l, b, w, h)
        minL = minL and _G.math.min(minL, l) or l
        minB = minB and _G.math.min(minB, b) or b
        maxR = maxR and _G.math.max(maxR, l + w) or l + w
        maxT = maxT and _G.math.max(maxT, b + h) or b + h
    end
    local fromPreview, castMissing = false, false
    for i = 1, 5 do
        local frame = _G["RealUIBossFrame" .. i]
        local l, b, w, h = URect(frame)
        if not l then
            out:Add("M6 boss column: frame %d has no readable rectangle (test mode on)", i)
            return
        end
        Grow(l, b, w, h)
        if showCastbar then
            local cl, cb, cw, ch = URect(frame._ruiCastbar)
            if not cl and UF.GetBossColumnPreview then
                local _, preview = UF:GetBossColumnPreview("boss", i)
                cl, cb, cw, ch = URect(preview)
                fromPreview = fromPreview or cl ~= nil
            end
            if cl then
                Grow(cl, cb, cw, ch)
            else
                castMissing = true
            end
        end
    end
    local castSource = not showCastbar and "cast bars off"
        or castMissing and "cast bars NOT all readable, test mode on"
        or fromPreview and "cast bars, some from the test mode boxes" or "cast bars"
    out:Add("M6 boss column (frames, %s): %.2f..%.2f x %.2f..%.2f (%.2f x %.2f) | placement %s",
        castSource, minL, maxR, minB, maxT, maxR - minL, maxT - minB, placement)
    ctx.boss = { minL, minB, maxR, maxT }

    DumpBossRows(out, UF, ctx)
end

-- M9, the collision list (design.md, "Collision list"), read from the frames
-- where they stand now: yes or no per pair. Not judged: LB-D20 accepts the
-- overlaps of raids over 25. A frame that is hidden now is still listed by
-- where it stands, marked "hidden". A name not in this client is "absent".
local M9_BLOCK_LINKED = {
    "RealUI_AB_Bar6", "RealUI_AB_Stance", "MainMenuBarVehicleLeaveButton", "EncounterBar",
    "ExtraAbilityContainer", "ExternalDefensivesFrame", "EssentialCooldownViewer",
    "UtilityCooldownViewer", "BuffIconCooldownViewer", "BuffBarCooldownViewer", "DamageMeter",
}
local M9_BLOCK_SIDE = {
    "ChatFrame1", "RealUI_AB_Pet", "RealUI_AB_Bar4", "RealUI_AB_Bar5", "EncounterTimeline",
    "RealUIPlayerFrame", "ExtraAbilityContainer",
}
local M9_BOSS = {
    "RealUITargetTargetFrame", "GameTooltipDefaultContainer", "DamageMeter", "ObjectiveTrackerFrame",
    "RealUI_AB_Bar4", "RealUI_AB_Bar5",
}
local M9_TALKING_HEAD = {
    "RealUI_AB_Bar1", "RealUI_AB_Bar2", "RealUI_AB_Bar3", "EncounterTimeline", "MinimapCluster",
}

local function Meets(box, l, b, r, t)
    return l < box[3] and box[1] < r and b < box[4] and box[2] < t
end

local function OverlapLine(box, names)
    local meets, clear, absent = {}, {}, {}
    for _, name in _G.ipairs(names) do
        local frame = _G[name]
        local l, b, w, h = URect(frame)
        if not l then
            absent[#absent + 1] = name
        else
            local label = frame:IsVisible() and name or (name .. " (hidden)")
            if Meets(box, l, b, l + w, b + h) then
                meets[#meets + 1] = label
            else
                clear[#clear + 1] = label
            end
        end
    end
    return ("meets: %s | clear: %s | absent or no rect: %s"):format(
        #meets > 0 and _G.table.concat(meets, ", ") or "none",
        #clear > 0 and _G.table.concat(clear, ", ") or "none",
        #absent > 0 and _G.table.concat(absent, ", ") or "none")
end

local function DumpOverlaps(out, ctx)
    local block = ctx.block
    if block then
        out:Add("M9 a 40-player block (%s), %.2f..%.2f x %.2f..%.2f, %s", block[5], block[1], block[3],
            block[2], block[4], OverlapLine(block, block[5] == "linked" and M9_BLOCK_LINKED or M9_BLOCK_SIDE))
    else
        out:Add("M9 a 40-player block: no raid anchor to measure from")
    end
    if ctx.boss then
        out:Add("M9 the boss column, %s", OverlapLine(ctx.boss, M9_BOSS))
        if ctx.bossRows then
            out:Add("M9 the boss column with its rows (test mode boxes), %.2f..%.2f x %.2f..%.2f, %s",
                ctx.bossRows[1], ctx.bossRows[3], ctx.bossRows[2], ctx.bossRows[4],
                OverlapLine(ctx.bossRows, M9_BOSS))
        else
            out:Add("M9 the boss column with its rows: no row box shown (test mode off, or no row on)")
        end
    end
    -- The talking head's Edit Mode box (system 7; the alert toasts are not
    -- frames that stand anywhere until one shows, so they stay a look).
    local tl, tb, tw, th = URect(_G.TalkingHeadFrame)
    if tl then
        out:Add("M9 the talking head box, %.2f..%.2f x %.2f..%.2f, %s", tl, tl + tw, tb, tb + th,
            OverlapLine({ tl, tb, tl + tw, tb + th }, M9_TALKING_HEAD))
    else
        out:Add("M9 the talking head box: TalkingHeadFrame not present or no rect")
    end
    -- H1: the HUD tooltip's Edit Mode box (system 11) against the two.
    local l, b, w, h = URect(_G.GameTooltipDefaultContainer)
    if l then
        local box = { l, b, l + w, b + h }
        out:Add("H1 HUD tooltip box: %.2f..%.2f x %.2f..%.2f (%.2f x %.2f) | meets the 40-player block: %s | meets the boss column: %s (a long tooltip grows past the box)",
            l, l + w, b, b + h, w, h,
            block and (Meets(box, block[1], block[2], block[3], block[4]) and "yes" or "no") or "?",
            ctx.boss and (Meets(box, ctx.boss[1], ctx.boss[2], ctx.boss[3], ctx.boss[4]) and "yes" or "no") or "?")
    else
        out:Add("H1 HUD tooltip box: GameTooltipDefaultContainer not present or no rect")
    end
end

-- LB-D18's entries, as the editModeLayouts item checks them, one by one.
local function EditModeEntries()
    local T = RealUI.EditModeTemplates
    return {
        { "3_4 party frames", T.SYSTEM_UNIT_FRAME, 4 },
        { "3_5 raid frames", T.SYSTEM_UNIT_FRAME, 5 },
        { "5_nil extra abilities", T.SYSTEM_EXTRA_ABILITIES },
        { "6_3 external defensives", T.SYSTEM_AURA_FRAME, 3 },
        { "7_nil talking head", T.SYSTEM_TALKING_HEAD },
        { "8_nil chat", T.SYSTEM_CHAT_FRAME },
        { "12_nil objective tracker", T.SYSTEM_OBJECTIVE_TRACKER },
        { "20_1 essential cooldowns", T.SYSTEM_COOLDOWN_VIEWER, 1 },
        { "20_2 utility cooldowns", T.SYSTEM_COOLDOWN_VIEWER, 2 },
        { "20_3 tracked buffs", T.SYSTEM_COOLDOWN_VIEWER, 3 },
        { "20_4 tracked buff bars", T.SYSTEM_COOLDOWN_VIEWER, 4 },
    }
end

local function AnchorText(anchor)
    if type(anchor) ~= "table" then return "none" end
    return ("%s %s %.1f,%.1f"):format(tostring(anchor.point), tostring(anchor.relativePoint),
        anchor.offsetX or 0, anchor.offsetY or 0)
end

-- What the saved layout has and what the template wants, for a FAIL line.
-- The verdict itself is IsSystemAtTemplate's.
local function EditModeDetail(EMM, system, index)
    local ok, data = _G.pcall(_G.C_EditMode.GetLayouts)
    if not (ok and data) then return "" end
    local layoutIdx = EMM:GetActiveRealUILayoutIndex(data)
    local saved = layoutIdx and data.layouts[layoutIdx]
    if not saved then return "" end
    local role = (saved.layoutName == "RealUI-Healing") and "healing" or "dpstank"
    local display = RealUI.db.global.display
    local preset = display and display.presetId or "standard"
    local built = EMM:BuildLayout(role, preset)
    local want = built and EMM:FindSystemInfo(built, system, index)
    local have = EMM:FindSystemInfo(saved, system, index)
    return (" | have %s, template %s"):format(AnchorText(have and have.anchorInfo), AnchorText(want and want.anchorInfo))
end

local function DumpEditMode(out)
    local EMM, T = RealUI.EditModeManager, RealUI.EditModeTemplates
    if RealUI.isForever then
        out:Check("skip", "Edit Mode entries (LB-D18): not on WoW Forever (editModeLayouts is Mainline only)")
        return
    end
    if not (EMM and EMM.IsSystemAtTemplate and T and T.SYSTEM_COOLDOWN_VIEWER) then
        out:Check(false, "Edit Mode entries (LB-D18): no IsSystemAtTemplate or template exports")
        return
    end
    for _, entry in _G.ipairs(EditModeEntries()) do
        local name, system, index = entry[1], entry[2], entry[3]
        local at = EMM:IsSystemAtTemplate(system, index and { index } or nil)
        if at == nil then
            out:Check("skip", "Edit Mode entries (LB-D18): the active Edit Mode layout is not RealUI's")
            return
        end
        if at then
            out:Check(true, "Edit Mode %s at its template anchor", name)
        else
            out:Check(false, "Edit Mode %s not at its template anchor%s", name, EditModeDetail(EMM, system, index))
        end
    end
end

-- The raid preview's centre on the band at 1, 4 and 8 groups (LB-D2 b), one
-- count per step so each re-size is laid out before it is read.
local function CheckPreviews(out, UF, done)
    local link = _G.RealUIGroupLink
    if not (UF and UF.SetRaidPreviewGroups and link and _G.RealUIRaidAnchor) then
        out:Check("skip", "raid preview centre (LB-D2 b): no raid preview in this build, or no raid anchor")
        return done()
    end
    local kind = GroupState(UF, "raid")
    if kind ~= "linked default" and kind ~= "dragged in the band" then
        out:Check("skip", "raid preview centre (LB-D2 b): the raid block is not linked on this layout (%s)", kind)
        return done()
    end
    local shownByUs = not RealUI.isConfigMode
    if shownByUs then UF:ToggleRaidTestMode(true) end
    local previous = UF:GetRaidPreviewGroups()

    -- Review finding 3: every call on the preview runs under pcall, and done
    -- is reached in every case (the screen read's put-back hangs on it).
    local index = 0
    local function Finish()
        _G.pcall(UF.SetRaidPreviewGroups, UF, previous)
        if shownByUs then _G.pcall(UF.ToggleRaidTestMode, UF, false) end
        done()
    end
    local NextCount
    -- Re-size the preview, then read it on the next frame and go on.
    local function CheckCount(groups)
        UF:SetRaidPreviewGroups(groups)
        _G.C_Timer.After(0, function()
            local ok, err = _G.pcall(function()
                local block = UF:GetGroupBlockFrame("raid")
                if block == nil then
                    out:Check(false, "raid preview %d group(s): no preview shown", groups)
                elseif block == _G.RealUIRaid then
                    out:Check("skip", "raid preview centre: the live raid header is shown (in a raid); leave the raid to check the preview")
                    index = #PREVIEW_COUNTS
                else
                    local pl, pb, pw = URect(block)
                    local ll, lb, lw = URect(link)
                    local ax, ay = BottomOffset(_G.RealUIRaidAnchor, link)
                    if pl and ll and ax then
                        -- The linked default stands on the band's centre; a
                        -- block dragged in the band re-centres on its anchor.
                        local centre = kind == "linked default" and 0 or ax
                        local dx = (pl + pw / 2) - (ll + lw / 2)
                        -- Review note 13: the preview frame's rectangle, which
                        -- the BOTTOM anchor centres at any width; the live
                        -- header is CHECKPOINT C's.
                        out:Check(Near(dx, centre) and Near(pb - lb, ay),
                            "raid preview %d group(s), %.0f wide: centre %+.2f from the band's centre, bottom %.2f above the band (LB-D2 b: centre %+.2f, bottom %.2f, within 0.5%s; the preview frame, not the live header)",
                            groups, pw, dx, pb - lb, centre, ay, kind == "linked default" and "" or "; dragged, so on its anchor")
                    else
                        out:Check(false, "raid preview %d group(s): no readable rectangle", groups)
                    end
                end
            end)
            if not ok then
                out:Check(false, "raid preview %d group(s): the check raised %s", groups, tostring(err))
            end
            NextCount()
        end)
    end
    NextCount = function()
        index = index + 1
        local groups = PREVIEW_COUNTS[index]
        if not groups then return Finish() end
        local ok, err = _G.pcall(CheckCount, groups)
        if not ok then
            out:Check(false, "raid preview %d group(s): raised %s", groups, tostring(err))
            return Finish()
        end
    end
    NextCount()
end

local function RunDump(out, done)
    local layout = (RealUI.db and RealUI.db.char.layout and RealUI.db.char.layout.current) or 1
    out:Add("layout=%d (1=DPS/Tank, 2=Healing)", layout)

    local CastBars = RealUI:GetModule("CastBars", true)
    if CastBars and CastBars.db then
        for _, unit in _G.ipairs({"player", "target", "focus"}) do
            local pos = CastBars.db.profile[unit] and CastBars.db.profile[unit].position
            if pos then
                out:Add("  castbar %s: anchorTo=%s point=%s x=%s y=%s",
                    unit, tostring(pos.anchorTo), tostring(pos.point), fmt(pos.x), fmt(pos.y))
            end
        end
    end

    local ClassResource = RealUI:GetModule("ClassResource", true)
    if ClassResource and ClassResource.db then
        local pos = ClassResource.db.class.points and ClassResource.db.class.points.position
        if pos then
            out:Add("  classpoints: anchorTo=%s point=%s x=%s y=%s",
                tostring(pos.anchorTo), tostring(pos.point), fmt(pos.x), fmt(pos.y))
        end
        local barPos = ClassResource.db.class.bar and ClassResource.db.class.bar.position
        if barPos then
            out:Add("  classbar: anchorTo=%s point=%s x=%s y=%s",
                tostring(barPos.anchorTo), tostring(barPos.point), fmt(barPos.x), fmt(barPos.y))
        end
    end

    local player = _G.RealUIPlayerFrame
    local target = _G.RealUITargetFrame
    local focus = _G.RealUIFocusFrame
    local sets = {
        {"pet", _G.RealUIPetFrame, player, "BOTTOMLEFT", "player"},
        {"focus", focus, player, "BOTTOMLEFT", "player"},
        {"focustarget", _G.RealUIFocusTargetFrame, focus, "TOPLEFT_TO_BOTTOMLEFT", "focus"},
        {"targettarget", _G.RealUITargetTargetFrame, target, "BOTTOMRIGHT", "target"},
    }
    for _, set in _G.ipairs(sets) do
        local name, frame, anchor, mode, anchorName = set[1], set[2], set[3], set[4], set[5]
        local x, y = RelativeOffset(frame, anchor, mode)
        if x then
            out:Add("  %s: { x = %d, y = %d } -- vs %s (%s)",
                name, _G.Round and _G.Round(x) or _G.math.floor(x + 0.5),
                _G.Round and _G.Round(y) or _G.math.floor(y + 0.5), anchorName, mode)
        else
            out:Add("  %s: not measurable (frame hidden or secret rect)", name)
        end
    end

    -- Group-frame anchors (B10 reference layout): screen-anchored holders.
    -- Printed in several point conventions; the bake picks the natural one.
    local uiW, uiH = _G.UIParent:GetWidth(), _G.UIParent:GetHeight()
    for _, holderName in _G.ipairs({"RealUIRaidAnchor", "RealUIPartyAnchor"}) do
        local holder = _G[holderName]
        local l, b, w, h = rect(holder)
        if l then
            local cx, cy = l + w / 2, b + h / 2
            out:Add("  %s: BOTTOMLEFT(%d,%d) | BOTTOM(%d,%d) | LEFT(%d,%d) | TOP(%d,%d)",
                holderName,
                l + 0.5, b + 0.5,
                cx - uiW / 2 + 0.5, b + 0.5,
                l + 0.5, cy - uiH / 2 + 0.5,
                cx - uiW / 2 + 0.5, (b + h) - uiH + 0.5)
        else
            out:Add("  %s: not present (Grid2 loaded, or headers not spawned)", holderName)
        end
    end

    -- layout-blueprint 5.9 (LB-D3 a): the band against the raid block.
    local UF = RealUI:GetModule("UnitFrames", true)
    -- Called in an if-block: an `and` chain keeps only the first return, which
    -- left needH nil and threw on the compare below.
    local bandH, needH
    if UF and UF.GetGroupBandFit then
        bandH, needH = UF:GetGroupBandFit()
    end
    local verdict = (type(bandH) == "number" and type(needH) == "number")
        and (bandH < needH and "TOO SMALL, the block reaches above the band" or "fits")
        or "can't tell"
    out:Add(bandH and ("  band: height %s, raid block needs %s -> %s"):format(fmt(bandH), fmt(needH), verdict)
        or "  band: none (RealUI_ActionBars gives no band; the link is on the fallback)")

    -- layout-blueprint group 4: session B's readings and checks. Each part
    -- runs under pcall, so one that raises still leaves the others' lines.
    out:Add("-- session B (layout-blueprint 4.1) --")
    local function Section(name, fn, ...)
        local ok, err = _G.pcall(fn, out, ...)
        if not ok then
            out:Check(false, "%s raised: %s", name, tostring(err))
        end
    end
    local ctx = {}
    Section("band", DumpBand)
    Section("group anchors", DumpGroups, UF, ctx)
    Section("boss column", DumpBossColumn, UF, ctx)
    Section("overlaps", DumpOverlaps, ctx)
    Section("Edit Mode", DumpEditMode)
    -- done runs once, also when the preview check raises before its end.
    local finished = false
    local function Done()
        if finished then return end
        finished = true
        done()
    end
    local ok, err = _G.pcall(CheckPreviews, out, UF, Done)
    if not ok then
        out:Check(false, "raid preview raised: %s", tostring(err))
        Done()
    end
end

--[[ `/realdev layoutdump screen`: the same dump, read with this screen's own
     HuD defaults. A layout's positions store keeps the values it was first
     filled with (HuDPositioning fills missing keys only), so on a second
     screen the daily preset's numbers are still in it, and the band, the
     target frame and every absolute reading are the first screen's. For the
     read, every key HuDPositioning calculates (RealUI.defaultPositions of
     the layout, less the runtime-owned ActionBarsBotY and UFHorizontal) and
     the bar height's marker are taken out of the current layout's store, so
     each reads this screen's calculated default, as on a profile filled
     here (Positioners.GetKeyAdjust, RealUI_ActionBars Integration.lua);
     then every value is put back exactly, nil included. Out of combat only.
     Saved drags are not touched. ]]
local SCREEN_KEEP = { ActionBarsBotY = true, UFHorizontal = true }

local function ClearScreenKeys()
    local layout = LayoutId()
    local positions = RealUI.db.profile.positions
    local store = positions and positions[layout]
    local defaults = RealUI.defaultPositions and RealUI.defaultPositions[layout]
    if type(store) ~= "table" or type(defaults) ~= "table" then return nil end
    local HP = RealUI.HuDPositioning
    local marker = HP and HP.BAR_Y_MARKER or "barGapDefault"
    local saved, count = { [marker] = { store[marker] } }, 0
    -- Review finding 7: a recalculation inside the read sets this flag on
    -- the profile while it fills the cleared keys; it goes back with them.
    -- The profile table is held, so it goes back into this profile.
    local profile = RealUI.db.profile
    local b102 = type(profile.settings) == "table" and profile.settings.b102Migrated
    store[marker] = nil
    for key in next, defaults do
        if not SCREEN_KEEP[key] then
            saved[key] = { store[key] }
            if store[key] ~= nil then count = count + 1 end
            store[key] = nil
        end
    end
    -- Data only, no frame method: also the logout put-back.
    return function()
        for key, value in next, saved do
            store[key] = value[1]
        end
        if type(profile.settings) == "table" then
            profile.settings.b102Migrated = b102
        end
    end, count
end

local BELT_DELAY = 2 -- s; the screen read ends in about 0.3 s (review finding 3)

function ns.commands:layoutdump(arg)
    local screen = arg == "screen"
    if screen and _G.InCombatLockdown() then
        _G.print("|cff00ccff[LayoutDump]|r screen: not in combat.")
        return
    end
    local out = NewOutput("LayoutDump")
    local summary = ("layout %d %s."):format(LayoutId(), LAYOUT_NAMES[LayoutId()])

    if not screen then
        -- A run too: it changes the preview's group count for its read, and
        -- its readings must not fall inside another run's.
        if ns.RunBusy("layoutdump") then return end
        out:Add(HeaderLine())
        out:Add("(test mode on and a target set give every reading; paste the whole window back)")
        local run = ns.BeginRun("layoutdump", function() end)
        local ok, err = _G.pcall(RunDump, out, function()
            ns.EndRun(run)
            out:Show(summary)
        end)
        if not ok then
            ns.EndRun(run)
            out:Check(false, "the dump raised %s", tostring(err))
            out:Show(summary)
        end
        return
    end

    -- Reading only, before the run is registered (re-check SHOULD 2).
    if ns.RunBusy("layoutdump screen") then return end
    out:Add(HeaderLine())
    out:Add("(test mode on and a target set give every reading; paste the whole window back)")

    -- The data put-back is set once the keys are out; until then it does
    -- nothing. Once only (ns.Once), whoever calls it.
    local putBackData = function() end
    local restored = false
    local function PutBack()
        if restored then return end
        restored = true
        putBackData()
        ApplyBars("LayoutDump")
    end
    local run = ns.BeginRun("layoutdump screen", function() putBackData() end, PutBack)
    if not run then return end

    local clear, count = ClearScreenKeys()
    if not clear then
        ns.EndRun(run)
        _G.print("|cff00ccff[LayoutDump]|r screen: this layout has no positions store or no calculated defaults yet.")
        return
    end
    putBackData = ns.Once(clear)

    -- End and the belt are set before anything else runs with the keys out
    -- (re-check NOTE 4). End puts back under pcall and ends the run in every
    -- case (re-check SHOULD 2).
    local shown = false
    local function End(text)
        if shown then return end
        shown = true
        local putOk, putErr = _G.pcall(PutBack)
        ns.EndRun(run)
        if not putOk then
            out:Check(false, "screen: laying out after the put-back raised %s; the values are back, /reload lays them out", tostring(putErr))
        end
        if run.stopped then
            out:Check(false, "screen: %s during the read; the values are back in the profile it began on, and readings taken after it are not at this screen's defaults", run.stopped)
        end
        out:Show(summary .. " " .. text)
    end
    -- The belt: whatever happens to the chain, the values go back.
    _G.C_Timer.After(BELT_DELAY, function()
        if not shown then
            out:Check(false, "screen: the read did not end within %d s", BELT_DELAY)
            End("Values put back.")
        end
    end)
    out:Add("read at this screen's HuD defaults: %d saved HuD key(s) of layout %d left out for the read and put back after", count, LayoutId())

    -- The read's two conditions (review, the first-screen finding). The
    -- calculated defaults use the HuD size in memory, which a login on this
    -- screen sets (3 at 2160 high, else 2; finding 6); and Anchor Width
    -- (UFHorizontal) is kept, so it must be the shipped one.
    local HP = RealUI.HuDPositioning
    local hud = HP and HP.GetHuDState and HP:GetHuDState() or {}
    local _, ph = _G.GetPhysicalScreenSize()
    local wantSize = (ph or 0) >= DAILY_HEIGHT and 3 or 2
    out:Check(hud.currentSize == wantSize,
        "screen condition: HuD size in use %s, a login on this %s-high screen gives %d (else /reload here first)",
        tostring(hud.currentSize), tostring(ph), wantSize)
    local store = RealUI.db.profile.positions[LayoutId()]
    local shipped = RealUI.defaultPositions[LayoutId()].UFHorizontal
    local width = store and store.UFHorizontal
    out:Check(width == nil or (type(shipped) == "number" and Near(width, shipped)),
        "screen condition: Anchor Width %s, shipped %s (Unit Frames > Player; the target frame and the boss column stand on it)",
        tostring(width or shipped), tostring(shipped))

    local ok, err = _G.pcall(ApplyBars, "LayoutDump")
    if not ok then
        out:Check(false, "screen: laying out at the defaults raised %s", tostring(err))
        return End("Values put back.")
    end
    _G.C_Timer.After(STEP_DELAY, function()
        -- Review finding 4: a profile or layout switch, or combat, in the
        -- wait: the readings would mix two states.
        local stopped = ns.RunStopped(run)
        if stopped then
            return End(("Stopped (%s); values put back."):format(stopped))
        end
        local ran, runErr = _G.pcall(RunDump, out, function()
            ns.RunStopped(run)
            End("Read at this screen's defaults; values put back.")
        end)
        if not ran then
            out:Check(false, "screen: the dump raised %s", tostring(runErr))
            End("Values put back.")
        end
    end)
end

--- /realdev raidpreview <1-8>: how many groups the test mode raid preview
--- shows (task 4.2); no argument puts back the 20-player preview (4).
function ns.commands:raidpreview(arg)
    local UF = RealUI:GetModule("UnitFrames", true)
    if not (UF and UF.SetRaidPreviewGroups) then
        _G.print("|cff00ccff[raidpreview]|r no raid preview in this build (or Grid2 is loaded).")
        return
    end
    UF:SetRaidPreviewGroups(_G.tonumber(arg))
    _G.print(("|cff00ccff[raidpreview]|r %d group(s), %d players. Test mode (Show UI Elements) shows it."):format(
        UF:GetRaidPreviewGroups(), UF:GetRaidPreviewGroups() * 5))
end

--[[ /realdev layoutcycle: session B step 4, the part /realdev grouplink does
     not run. grouplink cycles the four Center choices in both bar orders;
     this cycles, on the current layout:

       1, 2  the action bars' Vertical slider (ActionBarsY) at its two ends
       3     back to the value it had
       4, 5  the HuD Vertical slider (HuDY) at its two ends
       6     back to the value it had
       7     Bar Placement "Free"
       8     back to "HuD Layout"

     and after each one checks that the dump's offsets have not moved: the
     link covers the band, the raid and party anchors' offsets from the link
     (M2, M3; an anchor that is not linked, "Left side" or a screen drag,
     hangs on UIParent, so its offset from the link moves with the band and
     its own screen position is judged instead, 2026-12-03), the raid
     preview's centre (under the linked position), and
     boss frame 1's offset from the target (M5, under "Next to target"). The
     band's height is printed at each step as a reading (M1), not judged.

     What it changes and puts back: the current layout's ActionBarsY and its
     barGapDefault marker, HuDY (raw, in this layout's store only: Link
     Layouts is not mirrored, saved drags are not shifted), the bar placement
     mode and any `free` record the switch seeds, and `b102Migrated`, all
     into the tables captured at the start. Put back at the end, after an
     error, when the core profile or the layout changes, at once when combat
     starts (PLAYER_REGEN_DISABLED), and as data only at logout (the run
     guard above).

     What it cannot cover: the HuD size ("Use Large HuD" asks for a reload),
     a spec change, a layout switch, the Infobar's scale. Those stay hand
     steps. Out of combat only. ]]

local GROUP_ANCHORS = { { "RealUIRaidAnchor", "raid" }, { "RealUIPartyAnchor", "party" } }

local function Snapshot(UF, link)
    local snap = {}
    snap.band = { URect(link) }
    for _, entry in _G.ipairs(GROUP_ANCHORS) do
        local name = entry[1]
        local frame = _G[name]
        local kind = GroupState(UF, entry[2])
        local l, b = URect(frame)
        snap[name] = { BottomOffset(frame, link) }
        snap[name].kind = kind
        snap[name].linked = kind == "linked default" or kind == "dragged in the band"
        snap[name].screen = { l, b }
    end
    if UF:GetBossPlacement() == "target" and _G.RealUIBossFrame1 then
        snap.boss = { TargetOffset(_G.RealUIBossFrame1) }
    end
    return snap
end

--- Which of the named frames has its top or bottom on the screen's top or
--- bottom edge (within HALF), as "the target frame at the top, …"; nil when
--- none. A frame with no readable rectangle is not counted here; the caller
--- reports that case itself.
local function HeldAtEdge(frames)
    local top = _G.UIParent:GetHeight()
    local held = {}
    for _, entry in _G.ipairs(frames) do
        local _, b, _, h = URect(entry[2])
        if b then
            if Near(b + h, top) then
                held[#held + 1] = entry[1] .. " at the top"
            elseif Near(b, 0) then
                held[#held + 1] = entry[1] .. " at the bottom"
            end
        end
    end
    return #held > 0 and _G.table.concat(held, ", ") or nil
end

local function CheckCycleStep(out, step, UF, first)
    local link = _G.RealUIGroupLink
    local band, info = GetBand()
    local ll, lb, lw, lh = URect(link)
    local bl, bb, bw, bh = URect(band)
    if ll and bl then
        out:Check(Near(ll, bl) and Near(lb, bb) and Near(lw, bw) and Near(lh, bh),
            "%s: the link covers the band (link %.1f,%.1f %.1fx%.1f, band %.1f,%.1f %.1fx%.1f; true by construction once the link is on the band)",
            step, ll, lb, lw, lh, bl, bb, bw, bh)
    else
        out:Check(false, "%s: the link or the band has no readable rectangle", step)
    end
    out:Add("     M1 %s: band height %s, virtual %s", step, fmt(info and info.height), tostring(info and info.virtual))

    for _, entry in _G.ipairs(GROUP_ANCHORS) do
        local name = entry[1]
        local was = first[name]
        if was.linked then
            local dx, dy = BottomOffset(_G[name], link)
            if dx and was[1] then
                out:Check(Near(dx, was[1]) and Near(dy, was[2]), "%s: %s offset %.2f,%.2f (before %.2f,%.2f)",
                    step, name, dx, dy, was[1], was[2])
            else
                out:Check(false, "%s: %s has no readable rectangle", step, name)
            end
        else
            -- Not linked: the anchor hangs on UIParent, so its offset from the
            -- link follows the band and is not meant to hold. What must hold
            -- is the anchor itself: the block stays put while the bars move.
            local l, b = URect(_G[name])
            if l and was.screen[1] then
                out:Check(Near(l, was.screen[1]) and Near(b, was.screen[2]),
                    "%s: %s stays at %.2f,%.2f on the screen (before %.2f,%.2f; %s, not linked, so its offset from the link is not judged)",
                    step, name, l, b, was.screen[1], was.screen[2], was.kind)
            else
                out:Check(false, "%s: %s has no readable rectangle", step, name)
            end
        end
    end

    if first.linked then
        local block = UF:GetGroupBlockFrame("raid")
        local pl, pb, pw = URect(block)
        if pl and ll then
            local dx = (pl + pw / 2) - (ll + lw / 2)
            out:Check(Near(dx, 0), "%s: raid block centre %+.2f from the band's centre, bottom %.2f above it",
                step, dx, pb - lb)
        end
    end

    if first.boss then
        local x, y = TargetOffset(_G.RealUIBossFrame1)
        if x and first.boss[1] then
            -- Login 1's layoutcycle FAIL (2026-12-02, Fable diagnosis): every
            -- FramePoint mover is clamped to the screen, and the HuD Vertical's
            -- ends (648 at 2160 high) can push the target frame past an edge.
            -- There the clamp holds the target and boss frame 1 and the offset
            -- says nothing about the layout: a NOTE, not a verdict.
            local held = HeldAtEdge({ { "the target frame", _G.RealUITargetFrame },
                { "boss frame 1", _G.RealUIBossFrame1 } })
            if held then
                out:Check("note", "%s: boss frame 1 from the target %.2f,%.2f (before %.2f,%.2f), not judged: held at the screen edge (%s)",
                    step, x, y, first.boss[1], first.boss[2], held)
            else
                out:Check(Near(x, first.boss[1]) and Near(y, first.boss[2]),
                    "%s: boss frame 1 from the target %.2f,%.2f (before %.2f,%.2f)", step, x, y, first.boss[1], first.boss[2])
            end
        else
            out:Check(false, "%s: boss frame 1 or the target frame has no readable rectangle", step)
        end
    end
end

function ns.commands:layoutcycle()
    local function Say(text, ...)
        _G.print("|cff00ccff[layoutcycle]|r " .. text:format(...))
    end
    if _G.InCombatLockdown() then
        Say("not in combat.")
        return
    end
    local UF = RealUI:GetModule("UnitFrames", true)
    local ActionBars = RealUI:GetModule("ActionBars", true)
    local AB = GetAB()
    if not (UF and UF.GetGroupPosition and _G.RealUIGroupLink and _G.RealUIRaidAnchor) then
        Say("FAIL: no group link or raid anchor (Grid2 loaded, raid frames off, or an older build).")
        return
    end
    if not (GetBand() and AB and AB.SetPlacement and AB.db and AB.dbActionBars and ActionBars
        and ActionBars.ApplyABSettings) then
        Say("FAIL: RealUI_ActionBars gives no band, or has no SetPlacement.")
        return
    end
    if AB:GetPlacement() == "free" then
        Say("SKIP: the bars are in Free placement; set Bar Placement to HuD Layout first.")
        return
    end

    local layout = LayoutId()
    local positions = RealUI.db.profile.positions
    positions[layout] = positions[layout] or {}
    local HP = RealUI.HuDPositioning
    local marker = HP and HP.BAR_Y_MARKER or "barGapDefault"
    local uiHeight = _G.UIParent:GetHeight()
    if RealUI.GetInterfaceSize then
        local _, height = RealUI.GetInterfaceSize()
        uiHeight = height or uiHeight
    end
    local slider = _G.math.floor(uiHeight * 0.3 + 0.5) -- the sliders' range (ConfigBar.lua)

    -- Review finding 4: every table the steps write is captured now, and the
    -- put-back writes into these, whatever profile is current by then.
    local store = positions[layout]
    local profile = RealUI.db.profile
    local abProfile = AB.db.profile
    local abBars = AB.dbActionBars.profile.actionbars

    -- Everything the steps write, to put back exactly (nil included; the
    -- bars' keys read raw, past AceDB's defaults).
    local saved = {
        abY = store.ActionBarsY,
        marker = store[marker],
        hudY = store.HuDY,
        placement = _G.rawget(abProfile, "placement"),
        b102 = type(profile.settings) == "table" and profile.settings.b102Migrated,
        free = {},
    }
    for id = 1, 5 do
        saved.free[id] = _G.rawget(abBars[id], "free")
    end

    -- Data only, no frame method (also the logout put-back, finding 2). The
    -- `free` records go back before any SetPlacement call. Once only, whoever
    -- calls it (re-check SHOULD 2). The placement goes first and a missing
    -- bar record is skipped: at logout AceDB may already have stripped a
    -- record equal to its defaults (re-check NOTE 5).
    local PutBackData = ns.Once(function()
        store.ActionBarsY = saved.abY
        store[marker] = saved.marker
        store.HuDY = saved.hudY
        abProfile.placement = saved.placement
        if type(profile.settings) == "table" then
            profile.settings.b102Migrated = saved.b102
        end
        for id = 1, 5 do
            local record = abBars[id]
            if type(record) == "table" then
                record.free = saved.free[id]
            end
        end
    end)

    -- Re-check SHOULD 1: the bars keep their own LibDualSpec database, so a
    -- spec change can switch the bars' profile alone.
    local function BarsProfileChanged()
        return AB.db.profile ~= abProfile
    end

    -- Data, then one layout pass. Once only.
    local restored = false
    local function Restore()
        if restored then return end
        restored = true
        PutBackData()
        -- The bars' engine pass for the mode, as the select runs it, only
        -- while the bars' profile is still the one the run began on; a
        -- profile switch has laid the new one out already.
        if AB.db.profile == abProfile and AB:IsEnabled() then
            _G.pcall(AB.SetPlacement, AB, AB:GetPlacement())
            abProfile.placement = saved.placement -- keep a missing key missing
        end
        ApplyBars("layoutcycle")
    end

    local run = ns.BeginRun("layoutcycle", PutBackData, Restore)
    if not run then return end

    local function Apply()
        ApplyBars("layoutcycle")
    end
    local function SetBarsY(value)
        -- The slider's own writer: marks a store that held no value.
        if HP and HP.WriteActionBarsY then
            HP:WriteActionBarsY(store, value - 0.5)
        else
            store.ActionBarsY = value - 0.5
        end
        Apply()
    end
    local function SetHuDY(value)
        store.HuDY = value
        Apply()
    end

    local steps = {
        { "bars' Vertical at its upper end", function() SetBarsY(slider) end },
        { "bars' Vertical at its lower end", function() SetBarsY(-slider) end },
        { "bars' Vertical put back", function()
            store.ActionBarsY = saved.abY
            store[marker] = saved.marker
            Apply()
        end },
        { "HuD Vertical at its upper end", function() SetHuDY(slider) end },
        { "HuD Vertical at its lower end", function() SetHuDY(-slider) end },
        { "HuD Vertical put back", function() SetHuDY(saved.hudY) end },
        { "Bar Placement Free", function()
            if BarsProfileChanged() then _G.error("the bars' profile changed", 0) end
            AB:SetPlacement("free")
        end },
        { "Bar Placement back to HuD Layout", function()
            if BarsProfileChanged() then _G.error("the bars' profile changed", 0) end
            for id = 1, 5 do
                local record = abBars[id]
                if type(record) == "table" then
                    record.free = saved.free[id]
                end
            end
            AB:SetPlacement("layout")
        end },
    }

    local out = NewOutput("layoutcycle")
    local shownByUs = not RealUI.isConfigMode
    local index = 0
    local finished = false
    local first

    -- Put back, check once more, show. Reached on every path; each part
    -- under pcall, so the run always ends.
    local function Finish(text)
        if finished then return end
        finished = true
        local ok, err = _G.pcall(Restore)
        if not ok then
            _G.pcall(PutBackData)
            out:Check(false, "putting back raised %s; the values are back, /reload lays them out", tostring(err))
        end
        if shownByUs then _G.pcall(UF.ToggleRaidTestMode, UF, false) end
        local function Show()
            ns.EndRun(run)
            out:Show(text)
        end
        local scheduled = _G.pcall(_G.C_Timer.After, STEP_DELAY, function()
            -- After the restore has laid the bars out again: nothing has moved.
            if first and not run.stopped then
                local checked, checkErr = _G.pcall(CheckCycleStep, out, "after putting back", UF, first)
                if not checked then out:Check(false, "after putting back: the check raised %s", tostring(checkErr)) end
            end
            Show()
        end)
        if not scheduled then Show() end
    end

    local NextStep
    local function RunStep()
        index = index + 1
        local step = steps[index]
        if not step then return Finish("Settings put back.") end
        if not run.stopped and BarsProfileChanged() then
            run.stopped = "the bars' profile changed"
        end
        local stopped = ns.RunStopped(run)
        if stopped then
            out:Check(false, "stopped before step %d: %s", index, stopped)
            return Finish(("Stopped (%s); settings put back."):format(stopped))
        end
        local ok, err = _G.pcall(step[2])
        if not ok then
            out:Check(false, "%s: applying raised %s", step[1], tostring(err))
            return Finish("Stopped by an error; settings put back.")
        end
        _G.C_Timer.After(STEP_DELAY, function()
            if not run.stopped then
                local checked, checkErr = _G.pcall(CheckCycleStep, out, step[1], UF, first)
                if not checked then
                    out:Check(false, "%s: the check raised %s", step[1], tostring(checkErr))
                end
            end
            NextStep()
        end)
    end
    NextStep = function()
        local ok, err = _G.pcall(RunStep)
        if not ok then
            out:Check(false, "step %d raised %s", index, tostring(err))
            Finish("Stopped by an error; settings put back.")
        end
    end

    local ok, err = _G.pcall(function()
        out:Add(HeaderLine())
        local kind = GroupState(UF, "raid")
        first = Snapshot(UF, _G.RealUIGroupLink)
        first.linked = kind == "linked default" or kind == "dragged in the band"
        out:Add("before: raid block %s; boss placement %s; %d steps; the Center choices and bar order are /realdev grouplink's",
            kind, UF:GetBossPlacement(), #steps)
        if shownByUs then UF:ToggleRaidTestMode(true) end
    end)
    if not ok then
        out:Check(false, "starting raised %s", tostring(err))
        return Finish("Nothing was changed.")
    end
    Say("running, about 2 s; the bars move. Do not switch spec, profile or layout until its window opens.")
    NextStep()
end
