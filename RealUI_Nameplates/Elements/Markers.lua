local _, private = ...
local NP = private.NP
local Safe = private.Safe

--[[ Quest objective, raid target icon, rare/elite marker, stealth detection.
     Quest detection scans C_TooltipInfo unit data (no direct unit-quest API);
     fully guarded and throttled to the slow tick. ]]--

--[[ B383: an eye behind the name of a unit that sees through stealth. Mobs
     detect stealth by level with no aura, so only the units that carry a
     "Vigilant" aura ("Heightened stealth detection.") get the eye: the guards.
     1326064 is the one the Forever guards carry (read in game 2026-12-13, not
     secret per C_Secrets.ShouldSpellAuraBeSecret); 225489 and 214793 are the
     older "Vigilant" spells (Wowhead), not yet read on a retail guard. ]]--
local VIGILANT_SPELLS = { 1326064, 225489, 214793 }

local Markers = {}

function Markers.Create(plate)
    local raidIcon = plate:CreateTexture(nil, "OVERLAY")
    raidIcon:SetSize(18, 18)
    raidIcon:SetTexture([[Interface\TargetingFrame\UI-RaidTargetingIcons]])
    raidIcon:SetPoint("LEFT", plate, "RIGHT", 30, 0)
    raidIcon:Hide()

    -- B32: anchored in front of the name text in Attach (element creation order
    -- is nondeterministic, so plate.Texts may not exist yet). This point is only
    -- a fallback.
    local rare = plate:CreateTexture(nil, "OVERLAY")
    rare:SetSize(14, 14)
    rare:SetPoint("RIGHT", plate, "LEFT", -2, 8)
    rare:Hide()

    local quest = plate:CreateTexture(nil, "OVERLAY")
    quest:SetSize(12, 12)
    quest:SetPoint("RIGHT", rare, "LEFT", -2, 0)
    if not private.Try(quest.SetAtlas, quest, "SmallQuestBang", false) then
        quest:SetTexture([[Interface\GossipFrame\AvailableQuestIcon]])
    end
    quest:Hide()

    local vigilant = plate:CreateTexture(nil, "OVERLAY")
    vigilant:SetSize(14, 14)
    vigilant:SetPoint("LEFT", plate, "RIGHT", 2, 8)
    if not private.Try(vigilant.SetAtlas, vigilant, "socialqueuing-icon-eye", false) then
        private.Try(vigilant.SetAtlas, vigilant, "groupfinder-eye-single", false)
    end
    vigilant:Hide()

    plate.Markers = { raidIcon = raidIcon, rare = rare, quest = quest, vigilant = vigilant, questDirty = false }
end

--[[ B244: the rare and quest icons sit right in front of the name text.
     B32 anchored them to the name BOX, which is a fixed 160px with the name
     centred in it (a secret name's width is secret too, so the box cannot
     shrink to fit), so a short name left both icons far out, and the quest
     icon stayed a rare icon's width further out when no rare icon showed.
     When the drawn width is readable, the icons move in to the text's edge;
     when it is secret they stay at the box edge, as before. The quest icon
     takes the rare icon's place when that is hidden. Re-run whenever the name
     text or the rare icon changes (Texts.lua calls it after setting the name).
     B383: the stealth detection eye sits at the other end of the name. ]]--
function private.AnchorNameMarkers(plate)
    local markers, texts = plate.Markers, plate.Texts
    if not (markers and texts) then return end
    local name = texts.name

    local inset = 0
    local textWidth = name:GetStringWidth()
    if private.Accessible(textWidth) then
        local boxWidth = name:GetWidth()
        if boxWidth > textWidth then
            inset = (boxWidth - textWidth) / 2
        end
    end

    local rareShown = markers.rare:IsShown()
    if markers.nameInset == inset and markers.rareWasShown == rareShown then return end
    markers.nameInset, markers.rareWasShown = inset, rareShown

    markers.rare:ClearAllPoints()
    markers.rare:SetPoint("RIGHT", name, "LEFT", inset - 2, 0)
    markers.vigilant:ClearAllPoints()
    markers.vigilant:SetPoint("LEFT", name, "RIGHT", 2 - inset, 0)
    markers.quest:ClearAllPoints()
    if rareShown then
        markers.quest:SetPoint("RIGHT", markers.rare, "LEFT", -2, 0)
    else
        markers.quest:SetPoint("RIGHT", name, "LEFT", inset - 2, 0)
    end
end

local function UpdateRaidIcon(plate)
    local markers = plate.Markers
    if not NP.db.profile.enemy.markers.raidIcon then
        markers.raidIcon:Hide()
        return
    end
    local index = _G.GetRaidTargetIndex(plate.unit)
    if index then
        _G.SetRaidTargetIconTexture(markers.raidIcon, index)
        markers.raidIcon:Show()
    else
        markers.raidIcon:Hide()
    end
end

local function UpdateRare(plate)
    local markers = plate.Markers
    if plate.design ~= "enemy" or not NP.db.profile.enemy.markers.rare then
        markers.rare:Hide()
        return
    end
    -- UnitClassification can hand back a SECRET string in combat, and comparing
    -- one against a plain string throws (same shape as the B52 chat-copy bug).
    -- No classification data → no elite/rare marker, like every other tier.
    local classification = _G.UnitClassification(plate.unit)
    if not private.Accessible(classification) then
        markers.rare:Hide()
        return
    end
    if classification == "rare" then
        Safe(markers.rare.SetAtlas, markers.rare, "nameplates-icon-elite-silver", false)
        markers.rare:Show()
    elseif classification == "elite" or classification == "rareelite" or classification == "worldboss" then
        Safe(markers.rare.SetAtlas, markers.rare, "nameplates-icon-elite-gold", false)
        markers.rare:Show()
    else
        markers.rare:Hide()
    end
end

local function UpdateQuest(plate)
    local markers = plate.Markers
    markers.questDirty = false
    if plate.design ~= "enemy" or not NP.db.profile.enemy.markers.quest then
        markers.quest:Hide()
        return
    end
    local isQuestUnit = Safe(function()
        local data = _G.C_TooltipInfo.GetUnit(plate.unit)
        if not data or not data.lines then return false end
        local questObjective = _G.Enum.TooltipDataLineType.QuestObjective
        local questTitle = _G.Enum.TooltipDataLineType.QuestTitle
        for i = 1, #data.lines do
            local lineType = data.lines[i].type
            if lineType == questObjective or lineType == questTitle then
                return true
            end
        end
        return false
    end)
    markers.quest:SetShown(isQuestUnit or false)
end

-- B383: the eye shows while the unit carries a Vigilant aura. A read the game
-- will not answer (an error, or a secret result) leaves the eye as it was.
local function UpdateVigilant(plate)
    local markers = plate.Markers
    if plate.design ~= "enemy" or not NP.db.profile.enemy.markers.stealthDetection then
        markers.vigilant:Hide()
        return
    end
    local GetUnitAuraBySpellID = _G.C_UnitAuras and _G.C_UnitAuras.GetUnitAuraBySpellID
    if not GetUnitAuraBySpellID then return end
    for i = 1, #VIGILANT_SPELLS do
        local ok, aura = _G.pcall(GetUnitAuraBySpellID, plate.unit, VIGILANT_SPELLS[i])
        if not ok or (aura ~= nil and not private.Accessible(aura)) then return end
        if aura then
            markers.vigilant:Show()
            return
        end
    end
    markers.vigilant:Hide()
end

function Markers.Attach(plate, unit)
    -- B32: the rare/elite and quest icons sit in front of the name, clear of
    -- the castbar icon below the plate's top-left. B244: the anchoring is
    -- private.AnchorNameMarkers, run once the rare icon's shown state is known.
    UpdateRaidIcon(plate)
    UpdateRare(plate)
    UpdateQuest(plate)
    UpdateVigilant(plate)
    private.AnchorNameMarkers(plate)
end

function Markers.Detach(plate)
    plate.Markers.raidIcon:Hide()
    plate.Markers.rare:Hide()
    plate.Markers.quest:Hide()
    plate.Markers.vigilant:Hide()
end

function Markers.OnUnitAura(plate)
    UpdateVigilant(plate)
end

function Markers.OnRaidTargetUpdate(plate)
    UpdateRaidIcon(plate)
end

function Markers.OnTick(plate, doSlow)
    if doSlow and plate.Markers.questDirty then
        UpdateQuest(plate)
    end
end

function Markers.OnEnable()
    NP:RegisterEvent("QUEST_LOG_UPDATE", function()
        for _, plate in _G.next, private.activeByUnit do
            plate.Markers.questDirty = true
        end
    end)
end

private.AddElement("Markers", Markers)
private.RegisterUnitEvent("UNIT_AURA", "OnUnitAura")
