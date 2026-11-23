local ADDON_NAME, ns = ... -- luacheck: ignore

-- /realdev groupspike           spike on the header that is shown (raid first, then party)
-- /realdev groupspike raid      force RealUIRaidAnchor's mover
-- /realdev groupspike party     force RealUIPartyAnchor's mover
--
-- layout-blueprint task 3.1 (no shipped code). Question: does the client
-- block `SetPoint` on a PLAIN frame that a secure group header hangs from,
-- in combat? The chain today (read from source):
--
--   RealUIRaid (oUF secure header)  TOPLEFT -> RealUIRaidAnchor    (Groups/Raid.lua:466)
--   RealUIRaidAnchor                CENTER  -> its FramePoint mover (Core/FramePoint.lua:554-555)
--   mover (anonymous drag frame)    LibWindow / default point -> UIParent
--
-- and the same for RealUIParty -> RealUIPartyAnchor (Raid.lua:451). The mover
-- has no global name, so it is found as the relativeTo of the anchor's own
-- point. Design: layout-blueprint design.md, "Anchoring a secure header to
-- another addon's frame".
--
-- Out of combat it only prints the chain and the protection flags. In combat
-- it moves the mover's first point 20 units right with one SetPoint call
-- (same point name, so no ClearAllPoints), prints whether the point and the
-- rects changed, any Lua error from the call and any ADDON_ACTION_BLOCKED /
-- ADDON_ACTION_FORBIDDEN seen within half a second. When combat ends it puts
-- back every point it found, if anything differs. One run at a time.

local SHIFT_X = 20
local EVENT_WINDOW = 0.5

local TARGETS = {
    raid = { header = "RealUIRaid", anchor = "RealUIRaidAnchor" },
    party = { header = "RealUIParty", anchor = "RealUIPartyAnchor" },
}

local pending      -- the saved state of a run waiting for combat to end
local caught = {}  -- events seen during the window
local watcher = _G.CreateFrame("Frame")

local function Print(fmt, ...)
    _G.print("|cff00ccff[groupspike]|r " .. fmt:format(...))
end

local function IsSecret(v)
    return _G.issecretvalue and _G.issecretvalue(v)
end

local function Num(v)
    if type(v) ~= "number" or IsSecret(v) then return tostring(v) end
    return ("%.2f"):format(v)
end

local function NameOf(frame)
    if not frame then return "nil" end
    local name = frame.GetName and frame:GetName()
    if name then return name end
    if frame.GetDebugName then
        local ok, debugName = _G.pcall(frame.GetDebugName, frame)
        if ok and debugName then return debugName end
    end
    return tostring(frame)
end

local function Protection(frame)
    if not (frame and frame.IsProtected) then return "n/a" end
    local protected, explicit = frame:IsProtected()
    return ("protected=%s explicit=%s"):format(tostring(protected), tostring(explicit))
end

local function Rect(frame)
    local left, bottom, width, height = frame:GetRect()
    return ("rect %s,%s %sx%s"):format(Num(left), Num(bottom), Num(width), Num(height))
end

--- Every point of a frame, as plain tables (relativeTo kept as the object).
local function GetPoints(frame)
    local points = {}
    for i = 1, frame:GetNumPoints() do
        local point, relativeTo, relativePoint, x, y = frame:GetPoint(i)
        points[i] = { point = point, relativeTo = relativeTo, relativePoint = relativePoint, x = x, y = y }
    end
    return points
end

local function PointsText(points)
    local parts = {}
    for i, p in _G.ipairs(points) do
        parts[i] = ("%s->%s %s %s,%s"):format(tostring(p.point), NameOf(p.relativeTo),
            tostring(p.relativePoint), Num(p.x), Num(p.y))
    end
    return #parts > 0 and _G.table.concat(parts, " ; ") or "(no points)"
end

local function SamePoints(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do
        local p, q = a[i], b[i]
        if p.point ~= q.point or p.relativeTo ~= q.relativeTo or p.relativePoint ~= q.relativePoint
            or p.x ~= q.x or p.y ~= q.y then
            return false
        end
    end
    return true
end

--- The header, anchor and mover for `which` ("raid", "party" or nil = the
--- shown header, raid first). Returns a table or nil plus a reason.
local function Resolve(which)
    local order = which and { which } or { "raid", "party" }
    local chosen
    for _, key in _G.ipairs(order) do
        local target = TARGETS[key]
        if not target then return nil, "unknown argument '" .. tostring(key) .. "' (raid or party)" end
        local header = _G[target.header]
        if header and (which or header:IsVisible()) then
            chosen = key
            break
        end
    end
    if not chosen then
        return nil, "no raid or party header is shown: be in a raid or a party (a follower dungeon works)"
    end

    local target = TARGETS[chosen]
    local header, anchor = _G[target.header], _G[target.anchor]
    if not (header and anchor) then
        return nil, ("%s or %s does not exist (UnitFrames' group frames not spawned?)"):format(
            target.header, target.anchor)
    end
    local _, mover = anchor:GetPoint(1)
    if not mover or mover == _G.UIParent then
        return nil, ("%s is not anchored to a FramePoint mover (its point 1 is %s)"):format(
            target.anchor, NameOf(mover))
    end
    return { key = chosen, header = header, anchor = anchor, mover = mover }
end

local function Report(chain, tag)
    Print("%s: %s | InCombatLockdown=%s", tag, chain.key, tostring(_G.InCombatLockdown()))
    Print("  header %s: shown=%s visible=%s %s | %s | points %s", NameOf(chain.header),
        tostring(chain.header:IsShown()), tostring(chain.header:IsVisible()),
        Protection(chain.header), Rect(chain.header), PointsText(GetPoints(chain.header)))
    Print("  anchor %s: %s | %s | points %s", NameOf(chain.anchor), Protection(chain.anchor),
        Rect(chain.anchor), PointsText(GetPoints(chain.anchor)))
    Print("  mover %s: %s | %s | points %s", NameOf(chain.mover), Protection(chain.mover),
        Rect(chain.mover), PointsText(GetPoints(chain.mover)))
end

local function Restore()
    local run = pending
    pending = nil
    watcher:UnregisterEvent("PLAYER_REGEN_ENABLED")
    if not run then return end

    local mover = run.chain.mover
    local now = GetPoints(mover)
    if SamePoints(now, run.points) then
        Print("combat over: mover already at the point it was found at, nothing to restore")
    else
        mover:ClearAllPoints()
        for _, p in _G.ipairs(run.points) do
            mover:SetPoint(p.point, p.relativeTo, p.relativePoint, p.x, p.y)
        end
        Print("combat over: restored the mover to %s (it was %s)", PointsText(run.points), PointsText(now))
    end
    Report(run.chain, "after restore")
end

watcher:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_REGEN_ENABLED" then
        Restore()
    else
        caught[#caught + 1] = ("%s: %s"):format(event, _G.strjoin(", ", _G.tostringall(...)))
    end
end)

function ns.commands:groupspike(arg)
    if pending then
        Print("a run is waiting for combat to end (it restores the mover then); try again after")
        return
    end

    local chain, reason = Resolve(arg)
    if not chain then
        Print("%s", reason)
        return
    end

    if not _G.InCombatLockdown() then
        Report(chain, "out of combat, nothing moved")
        Print("enter combat (a training dummy) with the header shown and run it again")
        return
    end

    Report(chain, "before")
    local mover = chain.mover
    local points = GetPoints(mover)
    local first = points[1]
    pending = { chain = chain, points = points }
    watcher:RegisterEvent("PLAYER_REGEN_ENABLED")

    _G.wipe(caught)
    watcher:RegisterEvent("ADDON_ACTION_BLOCKED")
    watcher:RegisterEvent("ADDON_ACTION_FORBIDDEN")

    local ok, err = _G.pcall(mover.SetPoint, mover, first.point, first.relativeTo,
        first.relativePoint, (first.x or 0) + SHIFT_X, first.y or 0)

    local after = GetPoints(mover)
    Print("SetPoint(%s, %s, %s, x%+d) on the mover: pcall ok=%s error=%s", tostring(first.point),
        NameOf(first.relativeTo), tostring(first.relativePoint), SHIFT_X, tostring(ok), tostring(err))
    Print("  stored point changed: %s (before %s | after %s)", tostring(not SamePoints(points, after)),
        PointsText(points), PointsText(after))
    Report(chain, "after the call")

    _G.C_Timer.After(EVENT_WINDOW, function()
        watcher:UnregisterEvent("ADDON_ACTION_BLOCKED")
        watcher:UnregisterEvent("ADDON_ACTION_FORBIDDEN")
        if #caught == 0 then
            Print("no ADDON_ACTION_BLOCKED / ADDON_ACTION_FORBIDDEN within %.1fs", EVENT_WINDOW)
        else
            for _, line in _G.ipairs(caught) do Print("event %s", line) end
        end
        Report(chain, ("%.1fs later"):format(EVENT_WINDOW))
        Print("the mover is put back when combat ends")
    end)
end
