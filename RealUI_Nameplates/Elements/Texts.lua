local _, private = ...
local NP = private.NP
local Safe = private.Safe

--[[ Name (above the bar; the whole plate for friendlies), health percent and
     the title under a friendly NPC's name.
     UnitName and health values can be secret in rated PvP — all guarded. ]]--

local Texts = {}

function Texts.Create(plate)
    local name = plate:CreateFontString(nil, "OVERLAY")
    name:SetWordWrap(false)
    name:SetPoint("BOTTOM", plate, "TOP", 0, 3)

    -- B439: light grey, so it reads apart from the name
    local title = plate:CreateFontString(nil, "OVERLAY")
    title:SetWordWrap(false)
    title:SetPoint("TOP", name, "BOTTOM", 0, 0)
    title:SetTextColor(0.8, 0.8, 0.8)
    title:Hide()

    local healthPercent = plate:CreateFontString(nil, "OVERLAY")
    healthPercent:SetPoint("LEFT", plate, "RIGHT", 4, 0)

    -- Fonts at CREATION, not just in Attach: Detach calls SetText on a plate
    -- that may never have been attached (rapid plate churn in a battleground
    -- releases pooled plates before the attach pass), and SetText on a
    -- font-less FontString throws "FontString:SetText(): Font not set"
    -- (x7, 2026-08-22). Attach re-applies the configured sizes afterwards.
    private.ApplyFont(name, NP.db.profile.enemy.texts.name.size)
    private.ApplyFont(title, 9)
    private.ApplyFont(healthPercent, 9)

    plate.Texts = { name = name, title = title, healthPercent = healthPercent }
end

local function FriendlyNameColor(unit)
    local db = NP.db.profile.friendly.name
    -- Role and class are both secret-capable in a battleground; indexing a
    -- plain table with either throws (see private.ClassColor in Health.lua).
    if private.IsIdentitySecret(unit) then
        return NP.db.profile.enemy.colors.reaction.friendly
    end
    local role = _G.UnitGroupRolesAssigned(unit)
    if private.Accessible(role) and db.roleColors[role] then
        return db.roleColors[role]
    end
    local classColor = private.ClassColor(unit)
    if classColor then return classColor end
    return NP.db.profile.enemy.colors.reaction.friendly
end

-- Mob level in front of the enemy name, in the difficulty colour. RealUI's
-- helper knows WoW Forever's classic grey level (B237); RealUI is only an
-- optional dependency, so Blizzard's own rule is the fallback.
local function DifficultyColor(level)
    local RealUI = _G.RealUI
    if RealUI and RealUI.GetCreatureDifficultyColor then
        return RealUI.GetCreatureDifficultyColor(level)
    end
    return _G.GetCreatureDifficultyColor(level)
end
local function LevelPrefix(unit)
    if not NP.db.profile.enemy.texts.level then return "" end
    local level = _G.UnitLevel(unit)
    if not private.Accessible(level) then return "" end
    if level <= 0 then
        return "|cffff0000??|r " -- bosses and skull-level mobs
    end
    local color = DifficultyColor(level)
    return ("|cff%02x%02x%02x%d|r "):format(color.r * 255, color.g * 255, color.b * 255, level)
end

local function UpdateName(plate)
    local unit = plate.unit
    local texts = plate.Texts
    local enemyDB = NP.db.profile.enemy.texts.name

    if plate.design == "enemy" and not enemyDB.enabled then
        texts.name:Hide()
        return
    end

    local prefix = plate.design == "enemy" and LevelPrefix(unit) or ""
    local shown = Safe(function()
        -- SetFormattedText takes the name even when it is secret
        texts.name:SetFormattedText("%s%s", prefix, _G.UnitName(unit))
        return true
    end)
    if not shown then
        texts.name:Hide()
        return
    end

    if plate.design == "friendly" then
        -- Role/class lookups can hit secret strings in odd instance states.
        local color = Safe(FriendlyNameColor, unit)
            or NP.db.profile.enemy.colors.reaction.friendly
        texts.name:SetTextColor(color.r, color.g, color.b)
        texts.name:SetWidth(0)
    else
        texts.name:SetTextColor(1, 1, 1)
        -- Fixed width, no GetStringWidth comparison: string width of a secret name
        -- is itself secret. Short names center inside the fixed box.
        -- B438: wider for a larger name, or long names are cut sooner.
        texts.name:SetWidth(enemyDB.maxWidth * _G.math.max(enemyDB.size / private.NAME_BASE_SIZE, 1))
    end
    texts.name:Show()
    -- B244: pull the rare and quest icons in to the drawn name
    if private.AnchorNameMarkers then
        private.AnchorNameMarkers(plate)
    end
end

-- canaccesstable: a table can be readable as a value and still refuse its fields.
local function ReadableTable(value)
    return private.Accessible(value) and _G.type(value) == "table"
        and (not _G.canaccesstable or _G.canaccesstable(value))
end

--[[ B439: an NPC's title ("Innkeeper"), or nil. It has no line type of its own:
     it is the first untyped line between name and level. Without a level line
     there is no telling it from the faction and "PvP" lines, so no title. For a
     player that line is the guild. Every value is checked before it is used;
     one that is secret or missing means no title. The Safe is for the call
     alone, whose unit argument is restricted in PvP. ]]--
local function ReadTitle(unit)
    local GetUnit = _G.C_TooltipInfo and _G.C_TooltipInfo.GetUnit
    local lineTypes = _G.Enum and _G.Enum.TooltipDataLineType
    if not (GetUnit and lineTypes and lineTypes.None and lineTypes.UnitName and lineTypes.UnitLevel) then return end
    if private.IsIdentitySecret(unit) or private.SafeBool(_G.UnitIsPlayer(unit)) ~= false then return end

    local data = Safe(GetUnit, unit)
    if not ReadableTable(data) then return end
    local lines = data.lines
    if not ReadableTable(lines) then return end

    -- Color-blind mode seems to add a line of its own right after the name (not
    -- seen in game): leave out one untyped line then, a wrong title is worse than none.
    local skipLine = _G.C_CVar.GetCVarBool("colorblindMode")
    local nameSeen, title
    for i = 1, #lines do
        local line = lines[i]
        if not ReadableTable(line) then return end
        local lineType = line.type
        if not private.Accessible(lineType) then return end
        if lineType == lineTypes.UnitLevel then
            return title ~= "" and title or nil
        elseif lineType == lineTypes.UnitName then
            nameSeen = true
        elseif lineType == lineTypes.None and nameSeen and not title then
            if skipLine then
                skipLine = false
            else
                title = line.leftText
                if not private.Accessible(title) or _G.type(title) ~= "string" then return end
            end
        end
    end
end

local function UpdateTitle(plate, unit)
    local title = plate.Texts.title
    title:SetText("")
    title:Hide()
    local db = NP.db.profile.friendly
    if plate.design ~= "friendly" or not db.showTitles then return end

    local text = ReadTitle(unit)
    if not text then return end
    private.ApplyFont(title, _G.math.max(db.name.size - 2, 7))
    title:SetText(text)
    title:Show()
end

-- B138: "Health values" puts cur - max - pct inside the bar, centred; the
-- percent-only text keeps its spot right of the bar. Re-anchored only when the
-- mode changes.
local function AnchorHealthText(texts, plate, inside)
    if texts.healthInside == inside then return end
    texts.healthInside = inside
    texts.healthPercent:ClearAllPoints()
    if inside then
        texts.healthPercent:SetPoint("CENTER", plate, "CENTER", 0, 0)
    else
        texts.healthPercent:SetPoint("LEFT", plate, "RIGHT", 4, 0)
    end
end

local function UpdateHealthPercent(plate)
    local texts = plate.Texts
    local textsDB = NP.db.profile.enemy.texts
    if plate.design ~= "enemy" or not (textsDB.healthPercent or textsDB.healthValues) then
        texts.healthPercent:Hide()
        return
    end
    AnchorHealthText(texts, plate, textsDB.healthValues)
    local unit = plate.unit

    -- B138: secret-safe path, the one the HuD's realui:healthPercent and
    -- realui:healthValue tags ship (HuD/UnitFrames/Tags.lua). The percent comes
    -- from UnitHealthPercent with the ScaleTo100 curve, so the engine does the
    -- maths; AbbreviateNumbers and string.format accept secret numbers, and
    -- SetFormattedText accepts the secret strings they return. So the text now
    -- shows where health is secret too (instances, and open-world combat on
    -- Forever), instead of blanking.
    if _G.UnitHealthPercent and _G.CurveConstants and _G.CurveConstants.ScaleTo100 then
        local percent = _G.string.format("%d",
            _G.UnitHealthPercent(unit, true, _G.CurveConstants.ScaleTo100))
        if textsDB.healthValues then
            texts.healthPercent:SetFormattedText("%s - %s - %s%%",
                _G.AbbreviateNumbers(_G.UnitHealth(unit)),
                _G.AbbreviateNumbers(_G.UnitHealthMax(unit)), percent)
        else
            texts.healthPercent:SetFormattedText("%s%%", percent)
        end
        texts.healthPercent:Show()
        return
    end

    -- Fallback for a client without the curve API. B58: pre-check with
    -- Accessible instead of computing inside a pcall (the caught throw still
    -- logged); the text hides while health is secret.
    local shown = false
    local max, cur = _G.UnitHealthMax(unit), _G.UnitHealth(unit)
    if private.Accessible(max) and private.Accessible(cur) and max > 0 then
        local percent = _G.math.floor(cur / max * 100 + 0.5)
        if textsDB.healthValues then
            texts.healthPercent:SetFormattedText("%s - %s - %d%%",
                _G.AbbreviateNumbers(cur), _G.AbbreviateNumbers(max), percent)
        else
            texts.healthPercent:SetFormattedText("%d%%", percent)
        end
        shown = true
    end
    texts.healthPercent:SetShown(shown)
end

function Texts.Attach(plate, unit)
    local texts = plate.Texts
    private.ApplyFont(texts.name, plate.design == "friendly"
        and NP.db.profile.friendly.name.size or NP.db.profile.enemy.texts.name.size)
    private.ApplyFont(texts.healthPercent, 9)

    -- Friendly plates are name-only: name sits where the bar would be.
    texts.name:ClearAllPoints()
    if plate.design == "friendly" then
        texts.name:SetPoint("CENTER", plate, "CENTER", 0, 0)
    else
        texts.name:SetPoint("BOTTOM", plate, "TOP", 0, 3)
    end

    -- B138: make the health text a region of the health bar, so OVERLAY puts
    -- it above the fill. As a plate region it drew under the bar (a child
    -- frame) once "Health values" moved it inside, and a sibling frame at a
    -- higher level did not hold: reparenting the plate to Blizzard's base
    -- clamps child levels, which can tie them. Done here, not in Create,
    -- because element creation order is not fixed.
    if plate.Health and plate.Health.bar and texts.healthPercent:GetParent() ~= plate.Health.bar then
        texts.healthPercent:SetParent(plate.Health.bar)
    end

    UpdateName(plate)
    UpdateTitle(plate, unit)
    UpdateHealthPercent(plate)
end

function Texts.Detach(plate)
    plate.Texts.name:SetText("")
    plate.Texts.title:SetText("")
    plate.Texts.title:Hide()
    plate.Texts.healthPercent:Hide()
end

function Texts.OnNameEvent(plate)
    UpdateName(plate)
end

function Texts.OnHealthEvent(plate)
    UpdateHealthPercent(plate)
end

-- No UNIT_HEALTH event fires when values stop being secret, so the % text needs an
-- explicit re-check or it stays blank until something unrelated updates health.
--
-- B58: this used to hang off the combat edge alone, on the assumption that secrecy ends
-- when combat ends. Measured 2026-08-30, it does not — secrecy lagged a combat-end edge
-- by 29 seconds in one dungeon and by 0.6s in another, so the refresh ran while values
-- were still secret and nothing looked again. OnSecrecyChanged is driven by the real
-- C_Secrets.ShouldAurasBeSecret transition (RealUI_Nameplates.lua). The combat hook stays
-- because it is free and still a valid moment to re-check.
-- (WoW 12 gives tainted code no secret-capable numeric text API at all —
-- NumericFormatter is AllowedWhenUntainted — so % text during secrecy cannot exist.)
function Texts.OnCombatChanged(plate)
    UpdateHealthPercent(plate)
end
Texts.OnSecrecyChanged = Texts.OnCombatChanged

private.RegisterUnitEvent("UNIT_NAME_UPDATE", "OnNameEvent")
private.RegisterUnitEvent("UNIT_LEVEL", "OnNameEvent")

-- The level colour is relative to the player's level, so a level-up recolours
-- every plate on screen.
function Texts.OnEnable()
    local events = _G.CreateFrame("Frame")
    events:RegisterEvent("PLAYER_LEVEL_UP")
    events:SetScript("OnEvent", function()
        for _, plate in _G.next, private.activeByUnit do
            UpdateName(plate)
        end
    end)
end
-- UNIT_HEALTH / UNIT_MAXHEALTH are registered by Health.lua; the router calls every
-- element that implements the mapped method, so we share the mapping name.

private.AddElement("Texts", Texts)
