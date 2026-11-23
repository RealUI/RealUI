local ADDON_NAME, ns = ... -- luacheck: ignore

-- /realdev band          toggle an outline over RealUI_AB_LayoutBand and print its info
-- /realdev band print    print the band's rect and info without toggling
--
-- CHECKPOINT B of the actionbars-free-placement spec (task 2.4). The band is
-- the frame RealUI_ActionBars publishes for whatever is linked to the bars
-- (RealUI_ActionBars/Integration.lua, "The layout band"). It has no art of
-- its own, so this draws one: a tinted fill, a one-unit outline and a label
-- with the size. While the outline is shown, every layout pass prints one
-- line when its REALUI_ACTIONBARS_LAYOUT_CHANGED message arrives, which is
-- how a change made in combat is seen to land only when combat ends.
--
-- The outline is this addon's own frame. It is anchored TO the band; it
-- writes no field on the band, and the band is never anchored to it. It is
-- not protected, so it can be toggled in combat.

local OUTLINE_STRATA = "HIGH"
local COLOR_ROOM = { 0.2, 0.8, 1 }      -- the band has room
local COLOR_NO_ROOM = { 1, 0.2, 0.2 }   -- info.height <= 0: the frame is the one-unit strip

local outline

local function GetBand()
    local AB = _G.LibStub("AceAddon-3.0"):GetAddon("RealUIActionBars", true)
    if AB and AB:IsEnabled() and AB.GetLayoutBand then
        return AB:GetLayoutBand()
    end
end

local function fmt(v)
    if type(v) ~= "number" or (_G.issecretvalue and _G.issecretvalue(v)) then return tostring(v) end
    return ("%.2f"):format(v)
end

local function PrintBand(tag)
    local band, info = GetBand()
    if not band then
        _G.print("|cff00ccff[band]|r none: RealUI_ActionBars is not active or has not laid out yet")
        return
    end
    local left, bottom, width, height = band:GetRect()
    local top = (type(bottom) == "number" and type(height) == "number") and (bottom + height) or nil
    _G.print(("|cff00ccff[band]|r %s t=%.2f combat=%s | rect left=%s bottom=%s top=%s %sx%s | points=%d"):format(
        tag, _G.GetTime(), tostring(_G.InCombatLockdown()),
        fmt(left), fmt(bottom), fmt(top), fmt(width), fmt(height), band:GetNumPoints()))
    _G.print(("|cff00ccff[band]|r info: placement=%s virtual=%s numTop=%s numBottom=%s reversed=%s sides=4:%s,5:%s height=%s width=%s"):format(
        tostring(info.placement), tostring(info.virtual), tostring(info.numTop), tostring(info.numBottom),
        tostring(info.reversed), tostring(info.sides and info.sides[4]), tostring(info.sides and info.sides[5]),
        fmt(info.height), fmt(info.width)))
end

local function Edge(parent, point, relPoint, isHorizontal)
    local tex = parent:CreateTexture(nil, "OVERLAY")
    tex:SetPoint(point, parent, point)
    tex:SetPoint(relPoint, parent, relPoint)
    if isHorizontal then tex:SetHeight(1) else tex:SetWidth(1) end
    return tex
end

local function CreateOutline()
    local frame = _G.CreateFrame("Frame", "RealUIDevBandOutline", _G.UIParent)
    frame:SetFrameStrata(OUTLINE_STRATA)
    frame:EnableMouse(false)
    frame:Hide()

    frame.fill = frame:CreateTexture(nil, "BACKGROUND")
    frame.fill:SetAllPoints(frame)

    frame.edges = {
        Edge(frame, "TOPLEFT", "TOPRIGHT", true),
        Edge(frame, "BOTTOMLEFT", "BOTTOMRIGHT", true),
        Edge(frame, "TOPLEFT", "BOTTOMLEFT", false),
        Edge(frame, "TOPRIGHT", "BOTTOMRIGHT", false),
    }

    frame.label = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.label:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 2)
    return frame
end

--- Re-anchor the outline to the band and refresh its colour and label.
--- Returns false when there is no band to outline.
local function UpdateOutline()
    local band, info = GetBand()
    if not band then return false end

    outline:ClearAllPoints()
    outline:SetAllPoints(band)

    local color = (info.height > 0) and COLOR_ROOM or COLOR_NO_ROOM
    outline.fill:SetColorTexture(color[1], color[2], color[3], 0.15)
    for _, edge in _G.ipairs(outline.edges) do
        edge:SetColorTexture(color[1], color[2], color[3], 0.9)
    end
    outline.label:SetTextColor(color[1], color[2], color[3])
    outline.label:SetText(("band %s x %s%s  top %d / bottom %d  %s"):format(
        fmt(info.width), fmt(info.height), (info.height > 0) and "" or " (NO ROOM)",
        info.numTop, info.numBottom, tostring(info.placement)))
    return true
end

-- AceEvent messages need an embedding object; this table is only that.
local listener = {}
local listening = false

local function OnLayoutChanged()
    if not (outline and outline:IsShown()) then return end
    UpdateOutline()
    PrintBand("layout pass")
end

function ns.commands:band(arg)
    if arg == "print" then
        PrintBand("print")
        return
    end

    outline = outline or CreateOutline()
    if outline:IsShown() then
        outline:Hide()
        _G.print("|cff00ccff[band]|r outline off")
        return
    end

    if not listening then
        local AceEvent = _G.LibStub("AceEvent-3.0", true)
        if AceEvent then
            AceEvent:Embed(listener)
            listener:RegisterMessage("REALUI_ACTIONBARS_LAYOUT_CHANGED", OnLayoutChanged)
            listening = true
        end
    end

    if not UpdateOutline() then
        PrintBand("toggle")
        return
    end
    outline:Show()
    _G.print("|cff00ccff[band]|r outline on (red = no room, the frame is then one unit high)")
    PrintBand("toggle")
end
