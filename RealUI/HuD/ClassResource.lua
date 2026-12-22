local _, private = ...

-- Lua Globals --
-- luacheck: globals next max floor ceil type

-- RealUI --
local RealUI = private.RealUI
local db, pointDB

local CombatFader = RealUI:GetModule("CombatFader")
local FramePoint = RealUI:GetModule("FramePoint")

local MODNAME = "ClassResource"
local ClassResource = RealUI:NewModule(MODNAME, "AceEvent-3.0", "AceBucket-3.0")

local playerClass = RealUI.charInfo.class.token
local power
local powerTextures = {
    circle = [[Interface\Addons\RealUI\Media\PointTracking\Point]],
    SOUL_SHARDS = [[Interface\Addons\RealUI\Media\PointTracking\SoulShard]],
    HOLY_POWER = {
        [[Interface\Addons\RealUI\Media\PointTracking\HolyPower1]],
        [[Interface\Addons\RealUI\Media\PointTracking\HolyPower2]],
        [[Interface\Addons\RealUI\Media\PointTracking\HolyPower3]],
        [[Interface\Addons\RealUI\Media\PointTracking\HolyPower4]],
        [[Interface\Addons\RealUI\Media\PointTracking\HolyPower5]]
    }
}

function ClassResource:GetResources()
    return self.points.info, self.bar and self.bar.info
end

--- B352 (a): why the class points page has nothing to set, or nil. Only
--- retail shamans outside Enhancement: oUF's element shows Maelstrom Weapon
--- for the Enhancement talent only, and Elemental's Maelstrom is a power on
--- the main power bar. Read live, so a spec change updates the page.
function ClassResource:GetUntrackedReason()
    if playerClass ~= "SHAMAN" or RealUI.isForever then return nil end
    local known = _G.C_SpellBook.IsSpellKnownOrInSpellBook(187880, 0, false)
    if known then return nil end
    return "Maelstrom Weapon is tracked for Enhancement shamans only. Elemental's Maelstrom is shown on the power bar."
end

function ClassResource:ForceUpdate()
    local pts, bar = ClassResource.points, ClassResource.bar
    if pts and pts.ForceUpdate then
        pts:ForceUpdate()
    end
    if bar and bar.ForceUpdate then
        bar:ForceUpdate()
    end
    CombatFader:RefreshMod()
end

-- Show or hide the DH SoulFragments bar based on the current spec.
-- Only Devourer (spec 3) has a soul fragment resource tracked by oUF's
-- ClassPower element. Havoc (spec 1) and Vengeance (spec 2) have no
-- ClassPower-compatible resource, so the bar is hidden for those specs.
--
-- oUF's ClassPower Visibility function checks GetAuraInfo() which only
-- returns POWER_TYPE_SOUL_FRAGMENTS for SPEC_DEMONHUNTER_DEVOURER (3).
-- For other specs, oUF disables the element and hides the bar. We call
-- ForceUpdate to let oUF re-run its Visibility path after the spec change,
-- which naturally shows/hides the bar based on the new spec.
--
-- CombatFader also manages the bar's visibility (alpha fading on combat
-- state changes). We use the .realUIHidden flag to prevent CombatFader
-- from showing the bar when it shouldn't be visible.
function ClassResource:SwitchDHSpec(specIndex)
    self:debug("SwitchDHSpec", specIndex)

    local pts = self.points
    if not pts then return end

    local isDevourer = (specIndex == (_G.SPEC_DEMONHUNTER_DEVOURER or 3))

    -- Set the CombatFader suppression flag. When realUIHidden is true,
    -- CombatFader:FadeIt skips the frame entirely, preventing it from
    -- being shown via UIFrameFadeIn on combat state changes.
    local barFrame = pts.frame or pts[1]
    if barFrame then
        barFrame.realUIHidden = not isDevourer
        if not isDevourer then
            barFrame:Hide()
        end
    end

    -- Trigger oUF's Visibility path which will enable/disable ClassPower
    -- based on the current spec. ForceUpdate routes through VisibilityPath
    -- which calls GetAuraInfo() → only returns a power type for Devourer.
    if pts.ForceUpdate then
        pts:ForceUpdate()
    elseif barFrame and isDevourer then
        barFrame:Show()
    end
end

--[[ B387: the points turn white at max (pointDB.whiteatmax, on by default).
     Only the fills are painted: at max every point is full, so the bg
     under a fill does not show, and the bg colours stay as they are. The
     class colour comes back when the count drops below max. `skip` is a
     point another rule colours (the charged combo point keeps its blue). ]]
local function PaintFills(element, skip, r, g, b)
    for i = 1, #element do
        if i ~= skip then
            element[i]:SetStatusBarColor(r, g, b)
        end
    end
end

-- The settings page used to store the text typed into Width and Height. A
-- stored text is read as its number, one that is no number as the default.
local function GetSize(kind)
    local size, defaults = db[kind].size, ClassResource.db.defaults.class[kind].size
    return {
        width = tonumber(size.width) or defaults.width,
        height = tonumber(size.height) or defaults.height,
        gap = tonumber(size.gap) or defaults.gap,
    }
end

local function PositionRune(rune, index)
    ClassResource:debug("PositionRune", rune, index)
    local size = GetSize("points")
    local gap, middle, mod = size.gap + 2, (power.max / 2) + 0.5
    if index < middle then
        mod = index - _G.floor(middle)
    else
        mod = index - _G.ceil(middle)
    end
    rune:SetPoint("CENTER", (size.width + gap) * mod, 0)
end
local function PositionIcon(icon, index, prevIcon)
    local point, size = pointDB.reverse and "RIGHT" or "LEFT", GetSize("points")
    local gap = pointDB.reverse and -(size.gap) or size.gap
    if index == 1 then
        icon:SetPoint(point)
    else
        icon:SetPoint(point, prevIcon, pointDB.reverse and "LEFT" or "RIGHT", gap, 0)
    end
end


function ClassResource:SettingsUpdate(kind, event)
    self:debug("SettingsUpdate", kind, event)
    local size = GetSize(kind)
    if kind == "points" then
        local frame = self.points
        for i = 1, #frame do
            local point = frame[i]
            if self.isRunes then
                point:SetSize(size.width, size.height)
                PositionRune(point, i)
            else
                if event == "gap" then
                    point:ClearAllPoints()
                    PositionIcon(point, i, frame[i-1])
                elseif event == "size" then
                    point:SetSize(size.width, size.height)
                end
            end
        end
    elseif kind == "bar" then
        if event == "size" then
            self.bar:SetSize(size.width, size.height)
        end
    end
end

function ClassResource:CreateClassPower(unitFrame, unit)
    self:debug("CreateClassPower", unit)
    local ClassPower = {}
    local holder = _G.CreateFrame("Frame", nil, unitFrame)
    holder:SetSize(16, 16)
    ClassPower.frame = holder

    local texture, size = powerTextures[power.token], GetSize("points")
    for index = 1, power.max do
        local name, icon = "ClassPower"..index
        if playerClass == "WARLOCK" then
            icon = unitFrame:CreateAngle("StatusBar", name, holder)
            icon:SetSize(size.width, size.height)
            icon:SetAngleVertex(2, 3)
            icon:SetMinMaxValues(0, 1)
        else
            icon = _G.CreateFrame("StatusBar", name, holder)
            icon:SetSize(size.width, size.height)

            local bg = icon:CreateTexture(nil, "BACKGROUND")
            bg:SetAllPoints()
            icon.bg = bg
        end

        local tex
        if playerClass == "PALADIN" then
            icon:SetPoint("CENTER")
            tex = texture[index]
        else
            PositionIcon(icon, index, ClassPower[index - 1])
            tex = texture
        end

        if not tex then
            tex = powerTextures.circle
        end
        icon:SetStatusBarTexture(tex)
        icon.bg:SetTexture(tex)
        icon.bg.multiplier = 0.5

        ClassPower[index] = icon
    end

    CombatFader:RegisterFrameForFade(MODNAME, holder)
    if self.isRunes then
        holder:SetPoint("CENTER", -160, -40.5)
    else
        FramePoint:PositionFrame(self, holder, {"class", "points", "position"})
    end

    local lastChargedIndex
    -- oUF 14: hasCurChanged inserted as arg 3, and charged points arrive as
    -- an unpacked varargs tail (..., powerType, idx1, idx2, ...) instead of
    -- a single chargedIndex. RealUI renders the first charged index only
    -- (matching its previous single-index visual capability).
    function ClassPower.PostUpdate(element, curPoints, maxPoints, hasCurChanged, hasMaxChanged, powerType, ...)
        if not curPoints or not powerType then return end
        -- B387: everything below compares and adds the counts. They are not
        -- secret today (oUF's own Update already compares and adds them
        -- before this runs); should a power type turn secret, stop here
        -- instead of erroring.
        if _G.issecretvalue(curPoints) or _G.issecretvalue(maxPoints) then return end
        local chargedIndex = ...
        self:debug("ClassPower:PostUpdate", curPoints, maxPoints, hasCurChanged, hasMaxChanged, powerType, chargedIndex)

        local showUnused = not pointDB.hideempty or self.configMode
        local hasPartial = (curPoints - floor(curPoints)) > 0
        local hasChargedPoint = chargedIndex and chargedIndex <= curPoints
        self:debug("data", showUnused, hasPartial, hasChargedPoint)

        local color = element.__owner.colors.power[powerType]
        local r, g, b
        if color and color.GetRGB then
            r, g, b = color:GetRGB()
        end
        local mu = element[1].bg.multiplier

        if lastChargedIndex and lastChargedIndex ~= chargedIndex and r then
            element[lastChargedIndex].bg:SetVertexColor(r * mu, g * mu, b * mu)
            element[lastChargedIndex]:SetStatusBarColor(r, g, b)
        end
        lastChargedIndex = chargedIndex

        -- B387: white at max. Destruction shards count only at the whole
        -- max (4.7 of 5 is not max).
        local atMax = pointDB.whiteatmax and maxPoints and maxPoints > 0
            and curPoints >= maxPoints
        if atMax then
            PaintFills(element, hasChargedPoint and chargedIndex, 1, 1, 1)
        elseif element.ruiAtMax and r then
            PaintFills(element, chargedIndex, r, g, b)
        end
        element.ruiAtMax = atMax

        for i = 1, maxPoints or 0 do
            local icon = element[i]
            local isPartial = hasPartial and ceil(curPoints) == i
            local isUnused = i > ceil(curPoints)
            self:debug("Icon", i, isPartial, isUnused)

            if i == chargedIndex then
                if hasChargedPoint then
                    r, g, b = 0.25, 0.75, 1
                    icon.bg:SetVertexColor(r * mu, g * mu, b * mu)
                    icon:SetStatusBarColor(r, g, b)
                end
            end

            if hasPartial and isPartial then
                icon:SetAlpha(0.5)
            else
                icon:SetAlpha(1)
            end

            if isUnused then
                if showUnused or (chargedIndex and i <= chargedIndex) then
                    icon:Show()
                else
                    icon:Hide()
                end
            else
                icon:Show()
            end
        end

        if curPoints > 0 then
            for i = 1, ceil(curPoints) do
                if element[i] then
                    element[i]:Show()
                end
            end
        end
    end

    -- B387: oUF's colour pass (spec change, SPELLS_CHANGED, ForceUpdate)
    -- paints every point in the class colour without a PostUpdate, so the
    -- white goes back on here while the points are at max.
    function ClassPower.PostUpdateColor(element)
        if element.ruiAtMax then
            PaintFills(element, lastChargedIndex, 1, 1, 1)
            -- At max every charged point is held: its blue, as PostUpdate draws it.
            if lastChargedIndex and element[lastChargedIndex] then
                element[lastChargedIndex]:SetStatusBarColor(0.25, 0.75, 1)
            end
        end
    end

    unitFrame.ClassPower = ClassPower
    return ClassPower
end
function ClassResource:CreateRunes(unitFrame, unit)
    self:debug("CreateRunes", unit)
    local Runes = _G.CreateFrame("Frame", nil, unitFrame)
    Runes:SetSize(16, 16)
    Runes.colorSpec = true

    local size = GetSize("points")
    for index = 1, power.max do
        local Rune = _G.CreateFrame("StatusBar", nil, Runes)
        Rune:SetOrientation("VERTICAL")
        Rune:SetSize(size.width, size.height)
        PositionRune(Rune, index)

        local tex = Rune:CreateTexture(nil, "ARTWORK")
        tex:SetTexture(RealUI.textures.plain)
        Rune:SetStatusBarTexture(tex)
        Rune.tex = tex

        local runeBG = Rune:CreateTexture(nil, "BACKGROUND")
        runeBG:SetTexture(RealUI.textures.plain)
        runeBG:SetPoint("TOPLEFT", Rune, -1, 1)
        runeBG:SetPoint("BOTTOMRIGHT", Rune, 1, -1)
        runeBG.multiplier = 0.2
        Rune.bg = runeBG

        Runes[index] = Rune
    end

    CombatFader:RegisterFrameForFade(MODNAME, Runes)
    FramePoint:PositionFrame(self, Runes, {"class", "points", "position"})

    function Runes.PostUpdate(element, runemap)
        local rune, runeReady, _
        local allReady = true
        for index, runeID in next, runemap do
            rune = element[index]
            _, _, runeReady = _G.GetRuneCooldown(runeID)
            if runeReady then
                rune.tex:SetAlpha(1)
            else
                rune.tex:SetAlpha(0.5)
                allReady = false
            end
        end

        -- B387: white when all six runes are ready (GetRuneCooldown is
        -- never secret), the spec colour again once one is spent.
        allReady = allReady and pointDB.whiteatmax and true or false
        if allReady then
            PaintFills(element, nil, 1, 1, 1)
        elseif element.ruiAtMax and element.ruiColor then
            PaintFills(element, nil, element.ruiColor:GetRGB())
        end
        element.ruiAtMax = allReady
    end

    -- B387: oUF's colour pass runs after PostUpdate on ForceUpdate and on a
    -- spec change; keep its colour for the way back and the white on top.
    function Runes.PostUpdateColor(element, color)
        if color and color.GetRGB then
            element.ruiColor = color
        end
        if element.ruiAtMax then
            PaintFills(element, nil, 1, 1, 1)
        end
    end

    unitFrame.Runes = Runes
    return Runes
end
function ClassResource:CreateSoulFragments(unitFrame, unit)
    self:debug("CreateSoulFragments", unit)
    local ClassPower = {}
    local bar = unitFrame:CreateAngle("StatusBar", nil, unitFrame)
    local size = GetSize("bar")
    bar:SetSize(size.width, size.height)
    bar:SetAngleVertex(1, 3)
    bar:SetMinMaxValues(0, 1)
    bar:DisableNativeFill()

    CombatFader:RegisterFrameForFade(MODNAME, bar)
    FramePoint:PositionFrame(self, bar, {"class", "bar", "position"})

    ClassPower[1] = bar
    ClassPower.frame = bar

    -- oUF 14 signature (hasCurChanged inserted as arg 3)
    function ClassPower.PostUpdate(element, cur, maxVal, hasCurChanged, hasMaxChanged, powerType)
        self:debug("SoulFragments:PostUpdate", cur, maxVal, powerType)
        if self.configMode then
            cur = 0.6
            element[1]:SetValue(cur)
        end
        element[1]:SetShown(cur and cur > 0)
    end

    function ClassPower.PostUpdateColor(element, color)
        self:debug("SoulFragments:PostUpdateColor")
        if color and color.GetRGB then
            local r, g, b = color:GetRGB()
            element[1]:SetStatusBarColor(RealUI.ColorDarken(0.5, r, g, b))
        end
    end

    unitFrame.ClassPower = ClassPower
    return ClassPower
end
function ClassResource:CreateStagger(unitFrame, unit)
    self:debug("CreateStagger", unit)
    local Stagger = unitFrame:CreateAngle("StatusBar", nil, unitFrame)

    local size = GetSize("bar")
    Stagger:SetSize(size.width, size.height)
    Stagger:SetAngleVertex(1, 3)
    Stagger:DisableNativeFill()

    FramePoint:PositionFrame(self, Stagger, {"class", "bar", "position"})

    function Stagger.PostUpdateColor(element, color)
        self:debug("Stagger:PostUpdateColor", color)
        if self.configMode then
            color = unitFrame.colors.power.STAGGER and unitFrame.colors.power.STAGGER[2]
        end
        if color then
            local r, g, b
            if color.GetRGB then
                r, g, b = color:GetRGB()
            else
                r, g, b = color[1] or color.r, color[2] or color.g, color[3] or color.b
            end
            if r then
                element:SetStatusBarColor(RealUI.ColorDarken(0.5, r, g, b))
            end
        end
    end
    function Stagger.PostUpdate(element, cur, max)
        local r, g, b = element:GetStatusBarColor()
        self:debug("Stagger:PostUpdate", cur, max, r, g, b)
        if self.configMode then
            cur = max * 0.3
            element:SetValue(cur)
        end
        element:SetShown(cur > 0)
    end

    unitFrame.Stagger = Stagger
    return Stagger
end

--[[ B352 (b), B378: Maelstrom Weapon on WoW Forever.

     oUF's ClassPower knows only retail's shaman spells (talent 187880, buff
     344179), so on Forever it never shows. The buff is Forever's 408505,
     max 5 from the talent tooltip.

     B378: the stacks showed out of combat only. C_UnitAuras.
     GetPlayerAuraBySpellID is RequiresNonSecretAura and
     SecretWhenUnitAuraRestricted (UnitAuraDocumentation, origin/forever),
     so in combat it gives nil or a secret count; which of the two is not
     measured yet. Blizzard has no Maelstrom Weapon display of its own on
     Forever. The fill is therefore drawn by Blizzard's aura engine: one
     CustomAuraContainer with five aura slots, each admitting only 408505
     (includeSpellIDs is allowed for the player's own buffs,
     Blizzard_AuraContainerUtil CanApplyIdentityCandidateFilters), each
     with an application bar over one icon. Bar i spans i-1 to i
     applications, so it is full from i stacks and empty below; the engine
     sets the value in its secure code, so a secret count never reaches
     RealUI. The oUF icons underneath stay as the empty background, shown
     or hidden by "Hide unused". The slot frames refuse tainted access
     while auras are secret, so the container is built out of combat only;
     until it exists (or if the engine refuses it) B352's direct read
     stays the fallback. ]]--
local FOREVER_MAELSTROM_WEAPON = 408505
local FOREVER_MAELSTROM_MAX = 5

-- The slot frames (and the bars inside them) deny tainted access while
-- auras are secret (CustomAuraContainerConstants.AccessRestrictionFlags).
local function SlotsWritable()
    if _G.InCombatLockdown() then return false end
    local secrets = _G.C_Secrets
    return not (secrets and secrets.ShouldAurasBeSecret and secrets.ShouldAurasBeSecret())
end

local function ForeverMaelstromBarColor(element, r, g, b)
    local bars = element.ruiMaelstromBars
    if type(bars) ~= "table" or not SlotsWritable() then return end
    for i = 1, #bars do bars[i]:SetStatusBarColor(r, g, b) end
end

--[[ B387: white at max on Forever. In combat the count is secret, so
     RealUI cannot see 5 of 5 and PostUpdate's white never runs (it gets 0
     while the container draws). The white is drawn by the engine too: a
     second container holds five more slots on the same buff, one over each
     point, each with a white application bar spanning 4 to 5 applications.
     At 4 stacks the bar is shown but empty, at 5 it is full, below 4 the
     engine hides it. A second container, not five more slots in the first:
     it sits above the coloured bars by frame level, and a refusal here
     (ruiMaelstromMaxError) leaves B378's bars as they are. Built in the same
     out-of-combat pass, after the coloured bars; shown per
     pointDB.whiteatmax in ForeverMaelstromUpdate. ]]
local function BuildForeverMaelstromMax(element, texture)
    local built = 0
    local ok, err = _G.pcall(function()
        local layer = _G.CreateFrame("AuraContainer", nil, element.frame, "CustomAuraContainerTemplate")
        element.ruiMaelstromMax = layer
        layer:SetAllPoints(element.frame)
        layer:SetFrameLevel(element[1]:GetFrameLevel() + 6)
        layer:SetUnit("player")
        for i = 1, FOREVER_MAELSTROM_MAX do
            local icon = element[i]
            layer:AddAuraSlot("maelstromMax" .. i, "HELPFUL|PLAYER", {
                candidateFilters = { includeSpellIDs = { [FOREVER_MAELSTROM_WEAPON] = true } },
                initializeFrame = function(slot)
                    slot:EnableMouse(false)
                    slot:ClearAllPoints()
                    slot:SetAllPoints(icon)
                    local bar = _G.CreateFrame("StatusBar", nil, slot)
                    bar:SetAllPoints()
                    bar:SetStatusBarTexture(texture)
                    bar:SetStatusBarColor(1, 1, 1)
                    slot:SetApplicationBar(bar, {
                        minApplications = FOREVER_MAELSTROM_MAX - 1,
                        maxApplications = FOREVER_MAELSTROM_MAX,
                    })
                    built = built + 1
                end,
            })
        end
        if built ~= FOREVER_MAELSTROM_MAX then
            _G.error("max slot setup ran for " .. built .. " of " .. FOREVER_MAELSTROM_MAX)
        end
    end)
    if not ok then
        element.ruiMaelstromMaxError = _G.tostring(err)
        ClassResource:debug("Maelstrom max", element.ruiMaelstromMaxError)
        if element.ruiMaelstromMax then element.ruiMaelstromMax:Hide() end
        element.ruiMaelstromMax = nil
        return
    end
    local layer = element.ruiMaelstromMax
    _G.pcall(layer.SetEditModePreviewEnabled, layer, false)
    layer:SetShown(pointDB.whiteatmax and true or false)
end

-- Built once, out of combat. If the engine is missing or refuses,
-- ruiMaelstromBars stays false, the error is kept in ruiMaelstromError,
-- and the direct read in ForeverMaelstromUpdate goes on drawing.
local function BuildForeverMaelstromBars(element)
    element.ruiMaelstromBars = false
    if not _G.CustomAuraContainerSlotDefaultOptions then
        element.ruiMaelstromError = "no CustomAuraContainer"
        ClassResource:debug("Maelstrom bars", element.ruiMaelstromError)
        return
    end

    local bars, built = {}, 0
    local texture = powerTextures[power.token] or powerTextures.circle
    -- B387: the colour from the colour table, not from the icons: B387's
    -- direct-read fallback may have painted them white at 5 stacks.
    local owner = element.__owner
    local colors = owner and owner.colors and owner.colors.power
    local color = colors and (colors.MAELSTROM or colors[_G.Enum.PowerType.Maelstrom])
    local ok, err = _G.pcall(function()
        local container = _G.CreateFrame("AuraContainer", nil, element.frame, "CustomAuraContainerTemplate")
        element.ruiMaelstromContainer = container
        container:SetAllPoints(element.frame)
        container:SetFrameLevel(element[1]:GetFrameLevel() + 2)
        container:SetUnit("player")
        for i = 1, FOREVER_MAELSTROM_MAX do
            local icon = element[i]
            container:AddAuraSlot("maelstrom" .. i, "HELPFUL|PLAYER", {
                candidateFilters = { includeSpellIDs = { [FOREVER_MAELSTROM_WEAPON] = true } },
                -- The engine's own setup hook, as RealUI_Auras' buttons use.
                initializeFrame = function(slot)
                    slot:EnableMouse(false)
                    slot:ClearAllPoints()
                    slot:SetAllPoints(icon)
                    local bar = _G.CreateFrame("StatusBar", nil, slot)
                    bar:SetAllPoints()
                    bar:SetStatusBarTexture(texture)
                    if color and color.GetRGB then
                        bar:SetStatusBarColor(color:GetRGB())
                    else
                        bar:SetStatusBarColor(icon:GetStatusBarColor())
                    end
                    slot:SetApplicationBar(bar, { minApplications = i - 1, maxApplications = i })
                    bars[i] = bar
                    built = built + 1
                end,
            })
        end
        if built ~= FOREVER_MAELSTROM_MAX then
            _G.error("slot setup ran for " .. built .. " of " .. FOREVER_MAELSTROM_MAX)
        end
    end)
    if not ok then
        element.ruiMaelstromError = _G.tostring(err)
        ClassResource:debug("Maelstrom bars", element.ruiMaelstromError)
        if element.ruiMaelstromContainer then element.ruiMaelstromContainer:Hide() end
        element.ruiMaelstromContainer = nil
        return
    end
    -- The template turns on an Edit Mode fake aura source. Outside the main
    -- pcall, so a failure here cannot latch the bars off.
    local container = element.ruiMaelstromContainer
    _G.pcall(container.SetEditModePreviewEnabled, container, false)
    element.ruiMaelstromBars = bars
    BuildForeverMaelstromMax(element, texture)
end

local ForeverMaelstromVisibility

-- Builds the bars when the slots are writable. Otherwise (a reload in
-- combat, login inside an instance) waits for the end of combat once, so
-- the build does not depend on the next UNIT_AURA; that retry stays too.
local function TryBuildForeverMaelstromBars(unitFrame)
    local element = unitFrame.ClassPower
    if element.ruiMaelstromBars ~= nil then return end
    if SlotsWritable() then
        BuildForeverMaelstromBars(element)
        if element.ruiMaelstromWait then
            element.ruiMaelstromWait = nil
            unitFrame:UnregisterEvent("PLAYER_REGEN_ENABLED", ForeverMaelstromVisibility)
        end
    elseif not element.ruiMaelstromWait then
        element.ruiMaelstromWait = true
        unitFrame:RegisterEvent("PLAYER_REGEN_ENABLED", ForeverMaelstromVisibility, true)
    end
end

local function ForeverMaelstromUpdate(unitFrame, event, unit)
    local element = unitFrame.ClassPower
    local container = element.ruiMaelstromContainer
    if event == "ClassPowerDisable" then
        -- oUF's disable has unregistered UNIT_AURA: the next visibility
        -- pass must enable again. It hides the icons only, so the slot
        -- bars go with the container.
        element.ruiMaelstromOn = nil
        if container then container:Hide() end
        if element.ruiMaelstromMax then element.ruiMaelstromMax:Hide() end
        return
    end
    if unit and unit ~= "player" then return end

    if element.ruiMaelstromBars == nil then
        TryBuildForeverMaelstromBars(unitFrame)
        container = element.ruiMaelstromContainer
    end

    local maxPoints = FOREVER_MAELSTROM_MAX
    local cur = 0
    if container then
        -- The fill is the slot bars'. The icons are the empty background;
        -- PostUpdate with no points shows them for "Hide unused" off (and
        -- in config mode) and hides them otherwise.
        if not container:IsShown() then container:Show() end
        -- B387: the white layer follows the option (a config change
        -- reaches here through ForceUpdate).
        local layer = element.ruiMaelstromMax
        if layer then
            local wanted = pointDB.whiteatmax and true or false
            if layer:IsShown() ~= wanted then layer:SetShown(wanted) end
        end
    else
        -- Fallback (B352): read the stacks directly. issecretvalue first: a
        -- secret value cannot even be truth-tested.
        local ok, aura = _G.pcall(_G.C_UnitAuras.GetPlayerAuraBySpellID, FOREVER_MAELSTROM_WEAPON)
        if not ok or _G.issecretvalue(aura) then
            for i = 1, #element do element[i]:Hide() end
            return
        end
        cur = aura and aura.applications
        if _G.issecretvalue(cur) then
            for i = 1, #element do element[i]:Hide() end
            return
        end
        cur = type(cur) == "number" and cur or 0
    end

    for i = 1, #element do
        if i <= maxPoints then
            element[i]:SetValue(i <= cur and 1 or 0)
        else
            element[i]:SetValue(0)
            element[i]:Hide()
        end
    end
    if element.PostUpdate then
        element:PostUpdate(cur, maxPoints, true, false, "MAELSTROM")
    end
end

local function ForeverMaelstromColor(unitFrame)
    local element = unitFrame.ClassPower
    local colors = unitFrame.colors and unitFrame.colors.power
    local color = colors and (colors.MAELSTROM or colors[_G.Enum.PowerType.Maelstrom])
    if not (color and color.GetRGB) then return end
    local r, g, b = color:GetRGB()
    for i = 1, #element do
        local icon = element[i]
        icon:SetStatusBarColor(r, g, b)
        local mu = icon.bg and icon.bg.multiplier
        if mu then icon.bg:SetVertexColor(r * mu, g * mu, b * mu) end
    end
    ForeverMaelstromBarColor(element, r, g, b)
end

function ForeverMaelstromVisibility(unitFrame, event)
    local element = unitFrame.ClassPower
    TryBuildForeverMaelstromBars(unitFrame)
    if not element.ruiMaelstromOn and element.ClassPowerEnable then
        element.ruiMaelstromOn = true
        ForeverMaelstromColor(unitFrame)
        -- oUF's own enable: registers UNIT_AURA on its Path, which runs
        -- our Override, and runs it once now.
        element.ClassPowerEnable(unitFrame, true)
    else
        ForeverMaelstromUpdate(unitFrame, event, "player")
    end
end

function ClassResource:Setup(unitFrame, unit)
    -- Store unitFrame for potential future use by SwitchDHSpec
    self._unitFrame = unitFrame

    local isEnabled = ClassResource:IsEnabled()

    -- Demon Hunter: only Devourer (spec 3) has a soul fragment resource
    -- tracked by oUF's ClassPower element. Create the SoulFragments bar
    -- unconditionally; oUF's Visibility function will show/hide it based
    -- on the active spec. For Havoc/Vengeance, the bar stays hidden.
    if playerClass == "DEMONHUNTER" then
        if isEnabled then
            self.points = self:CreateSoulFragments(unitFrame, unit)
        else
            self.points = {}
        end
        self.points.info = {token = power.token, name = _G[power.token] or power.name or power.token}

        -- Let oUF handle visibility; call SwitchDHSpec to pre-hide if not
        -- Devourer (before oUF Enable runs).
        self:SwitchDHSpec(_G.C_SpecializationInfo.GetSpecialization() or 1)
        return
    end

    -- Points
    if isEnabled then
        if playerClass == "DEATHKNIGHT" then
            self.points = self:CreateRunes(unitFrame, unit)
        else
            self.points = self:CreateClassPower(unitFrame, unit)
            if playerClass == "SHAMAN" and RealUI.isForever then
                self.points.Override = ForeverMaelstromUpdate
                self.points.OverrideVisibility = ForeverMaelstromVisibility
                -- oUF's own colour pass reads updaters only its own
                -- visibility pass sets; ClassPowerEnable hooks it to
                -- SPELLS_CHANGED, so it must be ours too.
                self.points.UpdateColor = ForeverMaelstromColor
            end
        end
    else
        self.points = {}
    end
    -- B352: an explicit name wins over the token's global string, so the
    -- shaman page says "Maelstrom Weapon", not Elemental's "Maelstrom".
    self.points.info = {token = power.token, name = power.name or _G[power.token] or power.token}

    -- Bars
    if playerClass == "MONK" then
        self.bar = isEnabled and self:CreateStagger(unitFrame, unit) or {}
        self.bar.info = _G.C_Spell.GetSpellInfo(124255)
    end
end

function ClassResource:ToggleConfigMode(isConfigMode)
    if self.configMode == isConfigMode then return end
    self.configMode = isConfigMode

    if isConfigMode then
        local pts, bar = self.points, self.bar
        local ptsFrame = pts and pts.frame
        if ptsFrame and ptsFrame.SetAlpha then
            ptsFrame:SetAlpha(1)
            for i = 1, power.max do
                if self.isRunes then
                    if pts[i] and pts[i].SetValue then
                        pts[i]:SetValue(i / power.max)
                    end
                else
                    if pts[i] and pts[i].SetShown then
                        pts[i]:SetShown(true)
                    end
                end
            end
            if not self.isRunes and pts.PostUpdate then
                pts:PostUpdate(3, 5, true, power.type)
            end
        end
        if bar and bar.SetMinMaxValues and bar.PostUpdate then
            local maxHealth = _G.UnitHealthMax("player")
            bar:SetMinMaxValues(0, maxHealth)
            bar:PostUpdate(maxHealth * 0.4, maxHealth)
        end
        -- DH Soul Fragments bar in config mode. The bar uses normalized 0-1
        -- values and only exists for Devourer (spec 3). Show a preview fill
        -- so the user can see the bar in config mode regardless of current
        -- soul fragment count.
        if playerClass == "DEMONHUNTER" and pts
            and pts[1] and pts[1].SetMinMaxValues then
            pts[1]:SetMinMaxValues(0, 1)
            pts[1]:SetValue(0.6)
            pts[1]:Show()
        end
    else
        -- Explicitly undo the SetShown(true) calls from config mode
        -- before ForceUpdate restores the correct display state
        local pts = self.points
        if pts then
            for i = 1, power.max do
                if pts[i] and pts[i].Hide then
                    pts[i]:Hide()
                end
            end
        end
        ClassResource:ForceUpdate()
    end
end

local classPowers = {
    default = {type = _G.Enum.PowerType.ComboPoints, token = "COMBO_POINTS"},
    DEATHKNIGHT = {
        type = _G.Enum.PowerType.Runes,
        token = "RUNES",
        max = 6
    },
    -- name: explicit display label for tokens that have no _G[token] global string.
    -- Tokens like COMBO_POINTS, CHI, HOLY_POWER, etc. resolve via _G[token] at
    -- runtime so they pick up localization automatically.  SOUL_FRAGMENTS,
    -- TIP_OF_THE_SPEAR, and POWER_TYPE_ESSENCE are internal/alternate-power
    -- identifiers that Blizzard does not expose as global strings.
    HUNTER = {token = "TIP_OF_THE_SPEAR", max = 3, name = "Tip of the Spear"},
    MAGE = {type = _G.Enum.PowerType.ArcaneCharges, token = "ARCANE_CHARGES", max = 5}, -- 4 for Arcane, 5 for Frost Icicles
    MONK = {type = _G.Enum.PowerType.Chi, token = "CHI"},
    PALADIN = {
        type = _G.Enum.PowerType.HolyPower,
        token = "HOLY_POWER",
        max = 5
    },
    DEMONHUNTER = {token = "SOUL_FRAGMENTS", max = 1, name = "Soul Fragments"},
    -- B352: Maelstrom Weapon (Enhancement on retail; Forever's own buff,
    -- max 5, driven by RealUI above). The name is set in OnInitialize.
    SHAMAN = {token = "MAELSTROM", max = 10},
    WARLOCK = {type = _G.Enum.PowerType.SoulShards, token = "SOUL_SHARDS"},
    EVOKER = {type = _G.Enum.PowerType.Essence, token = "POWER_TYPE_ESSENCE", name = "Essence"},
}
function ClassResource:OnInitialize()
    self:debug("OnInitialize")
    local points do
        points = {
            hideempty = true, -- Only show used icons
            whiteatmax = true, -- B387: points (all runes ready) turn white at max
            reverse = false, -- Points start on the right
            size = {
                width = 13,
                height = 13,
                gap = 2,
            },
            position = {
                --[[ B12: class points pinned to the player frame by DEFAULT
                     (2026-08-23). Arnvid's placement, left-below the player
                     frame, re-measured 2026-08-22 AFTER the ClassResource
                     drag-save fix — the earlier readings were LibWindow
                     screen coords masquerading as frame-relative offsets.
                     Matches the `/realui newdefaults` "pinned" item. ]]
                x = -85,
                y = -25,
                point = "CENTER",
                -- "screen" | "player" | "target" | "focus" (FramePoint.ANCHOR_FRAMES)
                anchorTo = "player",
            },
        }

        if playerClass == "DEATHKNIGHT" then
            points.size.width = 9
            points.size.height = 38
            points.size.gap = 1

            points.position.x = 0
            points.position.y = -110
        elseif playerClass == "PALADIN" then
            points.size.width = 64
            points.size.height = 64

            points.position.x = 0
            points.position.y = -110
        elseif playerClass == "WARLOCK" then
            points.size.width = 22
            points.size.height = 13
            points.size.gap = -5
        end
    end

    self.db = RealUI.db:RegisterNamespace(MODNAME)
    self.db:RegisterDefaults({
        class = {
            locked = true,
            bar = {
                size = {
                    width = 200,
                    height = 8,
                },
                position = {
                    x = 0,
                    y = -128,
                    point = "CENTER",
                    anchorTo = "screen",
                },
            },
            points = points,
            combatfade = {
                enabled = true,
                opacity = {
                    incombat = 1,
                    harmtarget = .8,
                    target = .8,
                    hurt = .5,
                    outofcombat = playerClass == "DEATHKNIGHT" and 0 or .3,
                }
            }
        }
    })
    db = self.db.class
    pointDB = db.points

    power = classPowers[playerClass] or classPowers.default
    if playerClass == "SHAMAN" then
        local spellID = RealUI.isForever and FOREVER_MAELSTROM_WEAPON or 344179
        power.name = _G.C_Spell.GetSpellName(spellID) or "Maelstrom Weapon"
        if RealUI.isForever then power.max = FOREVER_MAELSTROM_MAX end
    end
    power.max = power.max or 10
    self.isRunes = power.type == _G.Enum.PowerType.Runes

    local isEnabled = RealUI:GetModuleEnabled(MODNAME)
    self:SetEnabledState(isEnabled)
end

-- Same wrapper CastBars uses: the DEFAULT LibWindow drag handlers save
-- SCREEN coordinates into the position config, but ApplyAnchor reads that
-- config as UNIT-FRAME-relative offsets whenever anchorTo is set — so every
-- drag of pinned class points made the frame teleport on the next refresh
-- ("keeps moving", found live 2026-08-22 during the B10 layout session).
-- FramePoint.OnDragStop converts drags into anchor-relative offsets.
local function OnDragStop(frame)
    FramePoint.OnDragStop(frame)
    _G.LibStub("AceConfigRegistry-3.0"):NotifyChange("RealUI")
end

function ClassResource:OnEnable()
    self:debug("OnEnable")

    CombatFader:RegisterModForFade(MODNAME, "class", "combatfade")
    FramePoint:RegisterMod(self, nil, OnDragStop)

    -- Demon Hunter: listen for spec changes so the SoulFragments bar
    -- shows/hides correctly when switching to/from Devourer (spec 3).
    if playerClass == "DEMONHUNTER" then
        self:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED", "OnSpecChanged")
    end
end

function ClassResource:OnSpecChanged()
    self:debug("OnSpecChanged")
    self:SwitchDHSpec(_G.C_SpecializationInfo.GetSpecialization() or 1)
end

function ClassResource:OnDisable()
    self:debug("OnEnable")
end
