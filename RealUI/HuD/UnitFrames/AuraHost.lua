local _, private = ...

-- Libs --
local oUF = private.oUF

-- RealUI --
local RealUI = private.RealUI
local UnitFrames = RealUI:GetModule("UnitFrames")

--[[ Aura host interface (spec aura-setup-review, task 2.2).

     RealUI_Auras builds its aura rows as children of the HuD's unit frames.
     This is everything it may know about them, so it never looks a frame up
     by global name and never reads an oUF private field (Requirement 4.1).

     Functions, on the UnitFrames module:
       UnitFrames:GetAuraHosts(unitKey)  -> array of frames, or nil
       UnitFrames:GetAuraSide(unitKey)   -> "LEFT" or "RIGHT"
       UnitFrames:GetLiveUnit(frame)     -> unit token, or nil
       UnitFrames:GetDispelColors()      -> dispel colour map
       UnitFrames:IsAuraHost(unitKey)    -> boolean

     AceEvent messages, sent from Shared.lua:
       REALUI_UNITFRAMES_SPAWNED
           Once, after every spawn function has run. Nothing below answers
           with a frame before it.
       REALUI_UNITFRAME_UPDATED, frame, unitKey, event
           After oUF updated a host frame (its PostUpdate). Host frames only,
           never before REALUI_UNITFRAMES_SPAWNED. `event` is oUF's reason
           string: a game event name, or "OnShow", "OnUpdate" (the 0.5s poll
           of target of target), "RefreshUnit", "OnAttributeChanged",
           "RefreshMod", "InitAuraState".

     The hosts are RealUI's own secure unit buttons. Nothing here writes to
     them, and the messages carry no unit data: a frame, a constant key and
     a reason string. ]]

-- unitKey -> global frame names, in order. The key is what Shared.lua's
-- style function calls `unit`: the spawn token without its index.
local hostFrameNames = {
    player = {"RealUIPlayerFrame"},
    target = {"RealUITargetFrame"},
    focus = {"RealUIFocusFrame"},
    targettarget = {"RealUITargetTargetFrame"},
    boss = {},
    arena = {},
}
for i = 1, 5 do
    hostFrameNames.boss[i] = "RealUIBossFrame" .. i
    hostFrameNames.arena[i] = "RealUIArenaFrame" .. i
end

--- Whether frames of this unit key are aura hosts.
-- Shared.lua asks once per frame, when it is styled, so pet and focus target
-- send no update message.
function UnitFrames:IsAuraHost(unitKey)
    return hostFrameNames[unitKey] ~= nil
end

--- The frames aura rows are built on.
-- @param unitKey "player", "target", "focus", "targettarget", "boss", "arena"
-- @return a new array of the frames that exist (one, or frames 1 to 5), or
--         nil: before REALUI_UNITFRAMES_SPAWNED, for an unknown key, and for
--         a kind that was never spawned (arena frames switched off, the
--         UnitFrames module disabled at load).
function UnitFrames:GetAuraHosts(unitKey)
    -- Set by Shared.lua once the spawn functions have run. A frame exists
    -- from its own Spawn call on, but the kinds spawned after it do not.
    if not self.auraHostsSpawned then return nil end

    local names = hostFrameNames[unitKey]
    if not names then return nil end

    local hosts
    for i = 1, #names do
        local frame = _G[names[i]]
        if frame then
            hosts = hosts or {}
            hosts[#hosts + 1] = frame
        end
    end
    return hosts
end

--- The side of the host frame that boss and arena rows hang off.
-- The boss column stands at the right screen edge, or right of the target
-- (layout-blueprint, LB-D7 a); either way its rows go on the frames' left.
-- For boss and arena frames the answer is layout-blueprint's, from the boss
-- placement and its near-target definition (UnitFrames:GetBossAuraSide,
-- UnitFrames.lua; task 6.3); every other host reports "LEFT".
-- The value is never stored by a caller: rows ask when they are built and
-- again after a core profile or layout change (Requirement 15.1).
-- @return "LEFT"; "RIGHT" stays a valid answer and is not used in 4.3.0
function UnitFrames:GetAuraSide(unitKey)
    if (unitKey == "boss" or unitKey == "arena") and self.GetBossAuraSide then
        return self:GetBossAuraSide()
    end
    return "LEFT"
end

--- The unit a frame shows right now.
-- oUF keeps it as the frame's private __unit: the spawn token ("target",
-- "boss3"), "vehicle" on the player frame while the player is in a vehicle
-- with a vehicle UI, and "player" on a boss or arena frame in the HuD's
-- demo mode (RealUI:DemoUnitGroup). It is a plain token, never a secret.
-- oUF sets it before it runs the frame's update, so inside a
-- REALUI_UNITFRAME_UPDATED handler it is already the new unit.
-- @return the unit token, or nil for nil or a frame that is not an oUF frame
function UnitFrames:GetLiveUnit(frame)
    if not frame then return nil end
    return frame.__unit
end

--- The dispel colours, the map the raid cells use (Groups/Raid.lua).
-- oUF's own table (frame.colors.dispel): dispel name -> oUF colour object,
-- in the shape the aura engine takes as `customDispelColorMap`. It is the
-- live table, not a copy; callers hand it on and do not change it.
function UnitFrames:GetDispelColors()
    return oUF.colors.dispel
end
