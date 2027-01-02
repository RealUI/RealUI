local ADDON_NAME, ns = ... -- luacheck: ignore

-- Unit Tests: partly avoided hits, short numbers, the game's own settings
-- Plan: docs/CombatText-Triage.md, section 10 (B443, B444, B445, B446)

local function RunTest()
    local RealUI = _G.RealUI
    local CombatText = RealUI:GetModule("CombatText", true)
    local private = CombatText and CombatText._testPrivate
    if not private then
        _G.print("|cffff0000[ERROR]|r CombatText module not available")
        return false
    end

    _G.print("|cff00ccff[PBT]|r Unit Tests: Combat text amounts and settings — running")

    local failures, totalTests = 0, 0
    local function check(name, condition)
        totalTests = totalTests + 1
        if not condition then
            failures = failures + 1
        end
        _G.print((condition and "|cff00ff00[PASS]|r " or "|cffff0000[FAIL]|r ") .. name)
    end

    local origAddEvent, origGetScrollLine = private.AddEvent, private.GetScrollLine
    local origAbbreviate = RealUI.AbbreviateValue

    local ok, err = _G.pcall(function()
        local event
        private.AddEvent = function(eventInfo)
            event = eventInfo
        end
        local function handle(...)
            event = nil
            private.HandleMessageType(...)
            return event or {}
        end

        -- 1. Partly avoided hits are damage, fully avoided ones only a word
        for _, kind in _G.ipairs({"BLOCK", "ABSORB", "RESIST"}) do
            for prefix, damageType in _G.next, {[""] = "DAMAGE", SPELL_ = "SPELL_DAMAGE"} do
                local messageType = prefix .. kind
                local info = handle(messageType, 1234, 567)
                check(messageType .. " with damage is shown as " .. damageType,
                    info.messageType == damageType and info.scrollType == "outgoing" and info.string == nil
                    and info.color == private.MESSAGE_TYPE_COLORS[damageType])
                check(messageType .. " keeps the damage and the reduced part",
                    info.secretAmount == 1234 and info.reduced == 567 and info.reducedText ~= nil)

                for name, values in _G.next, {["no values"] = {}, ["zero damage"] = {0, 567}, ["no reduced part"] = {1234}} do
                    info = handle(messageType, values[1], values[2])
                    check(messageType .. " with " .. name .. " is only the word",
                        info.string ~= nil and info.secretAmount == nil and info.scrollType == "notification")
                end
            end
        end

        -- 2. Heals: the absorbed part is the third value
        for _, messageType in _G.ipairs({"HEAL_ABSORB", "PERIODIC_HEAL_ABSORB", "HEAL_CRIT_ABSORB"}) do
            local info = handle(messageType, "TestHealer", 1234, 567)
            check(messageType .. " keeps the heal and the absorbed part",
                info.secretAmount == 1234 and info.reduced == 567 and info.scrollType == "incoming")
        end
        private.AddEvent = origAddEvent

        -- 3. What is drawn
        local line
        private.GetScrollLine = function(...)
            line = origGetScrollLine(...)
            return line
        end
        local partial = {
            secretAmount = 123456, reduced = 234567, reducedText = "(%s absorbed)",
            scrollType = "outgoing", color = private.MESSAGE_TYPE_COLORS.DAMAGE,
        }
        private.DisplayEvent(partial)
        local text = line.text:GetText()
        check("Amounts read like the unit frames' (" .. _G.tostring(text) .. ")",
            text and text:find(origAbbreviate(123456), 1, true) and text:find("(" .. origAbbreviate(234567) .. " absorbed)", 1, true))

        RealUI.AbbreviateValue = function() _G.error("refused") end
        private.DisplayEvent(partial)
        RealUI.AbbreviateValue = origAbbreviate
        check("A refused format still draws the number", line.text:GetText() == "123456")
        private.GetScrollLine = origGetScrollLine

        -- 4. The "over your target" settings belong to the game, so RealUI has no default for them
        local saved = CombatText.db.defaults.global.blizzardFCT
        check("RealUI only keeps the setting for the text over your character",
            saved.enableFloatingCombatText == false and _G.next(saved, (_G.next(saved))) == nil)
        for _, name in _G.ipairs({"floatingCombatTextCombatDamage", "floatingCombatTextCombatHealing"}) do
            local twin = name .. "_v2"
            local value = _G.C_CVar.GetCVarInfo(_G.C_CVar.GetCVarInfo(twin) and twin or name)
            check(name .. " is read from the game", CombatText:GetBlizzardFCTCVar(name) == (value == "1"))
        end
    end)
    private.AddEvent, private.GetScrollLine = origAddEvent, origGetScrollLine
    RealUI.AbbreviateValue = origAbbreviate
    check("The test ran to its end" .. (ok and "" or ": " .. _G.tostring(err)), ok)

    _G.print("|cff00ccff[PBT]|r Combat text amounts and settings — " .. totalTests .. " tests, " .. failures .. " failures")
    return failures == 0
end

function ns.commands:ctamount()
    return RunTest()
end
