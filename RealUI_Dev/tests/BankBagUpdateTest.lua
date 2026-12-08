local ADDON_NAME, ns = ... -- luacheck: ignore

-- Property Test: BAG_UPDATE triggers refresh for the bank's tabs only
-- Feature: inventory-bank-rewrite, Property 15: BAG_UPDATE triggers refresh for the bank's tabs only
-- Validates: Requirements 5.6
--
-- B367: the bank is one bag. Its bagIDs hold every purchased tab of the bank
-- type on show. For any BAG_UPDATE event, the bank frame should refresh its
-- item display if and only if the event's container ID is one of bagIDs.

local RealUI = _G.RealUI

local NUM_ITERATIONS = 100

-- All possible bank tab container IDs (Character + Account)
local allBankTabIDs = {
    _G.Enum.BagIndex.CharacterBankTab_1,
    _G.Enum.BagIndex.CharacterBankTab_2,
    _G.Enum.BagIndex.CharacterBankTab_3,
    _G.Enum.BagIndex.CharacterBankTab_4,
    _G.Enum.BagIndex.CharacterBankTab_5,
    _G.Enum.BagIndex.CharacterBankTab_6,
    _G.Enum.BagIndex.AccountBankTab_1,
    _G.Enum.BagIndex.AccountBankTab_2,
    _G.Enum.BagIndex.AccountBankTab_3,
    _G.Enum.BagIndex.AccountBankTab_4,
    _G.Enum.BagIndex.AccountBankTab_5,
}

-- Include some non-bank container IDs to test that unrelated BAG_UPDATE events are ignored
local nonBankContainerIDs = {
    _G.Enum.BagIndex.Backpack,
    _G.Enum.BagIndex.Bag_1,
    _G.Enum.BagIndex.Bag_2,
    _G.Enum.BagIndex.Bag_3,
    _G.Enum.BagIndex.Bag_4,
    _G.Enum.BagIndex.ReagentBag,
}

-- Combined pool of all container IDs for random selection
local allContainerIDs = {}
for _, id in ipairs(allBankTabIDs) do
    allContainerIDs[#allContainerIDs + 1] = id
end
for _, id in ipairs(nonBankContainerIDs) do
    allContainerIDs[#allContainerIDs + 1] = id
end

-- Simple RNG (xorshift32), same pattern as other tests
local rngState = 251
local function nextRandom(max)
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 13))
    rngState = _G.bit.bxor(rngState, _G.bit.rshift(rngState, 17))
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 5))
    if rngState < 0 then rngState = rngState + 0x7FFFFFFF end
    return (rngState % max) + 1
end

local function RunBankBagUpdateTest()
    local Inventory = RealUI:GetModule("Inventory")
    if not Inventory or not Inventory.bank then
        _G.print("|cffff0000[ERROR]|r Inventory module or bank frame not available. Open a banker first to initialize.")
        return false
    end

    _G.print("|cff00ccff[PBT]|r BAG_UPDATE selective refresh — running", NUM_ITERATIONS, "iterations")

    local bank = Inventory.bank

    -- Track whether Update was called by hooking MainBagMixin's throttle path.
    -- BankBagMixin:OnEvent delegates to MainBagMixin.OnEvent for matching BAG_UPDATE,
    -- which either calls self:Update() (via throttle) or skips based on debounce.
    -- We bypass the throttle by setting bank.time far in the past.
    local updateCalled
    local originalUpdate = bank.Update
    bank.Update = function(self, ...)
        updateCalled = true
        -- Don't call original — avoid side effects from actual item iteration
    end

    -- bagIDs is live state: change it in place and put it back afterwards
    local originalBagIDs = {}
    for k, id in ipairs(bank.bagIDs) do
        originalBagIDs[k] = id
    end

    local failures = 0

    -- Fires BAG_UPDATE and checks the refresh against the bank's bagIDs.
    -- Returns false when the handler raised an error.
    local function check(label, eventContainerID, shouldRefresh)
        -- Reset throttle so MainBagMixin.OnEvent will call Update
        bank.time = 0
        updateCalled = false

        -- Fire BAG_UPDATE event directly on the bank frame's OnEvent
        local ok, err = pcall(bank.OnEvent, bank, "BAG_UPDATE", eventContainerID)
        if not ok then
            failures = failures + 1
            _G.print(("|cffff0000[FAIL]|r %s: OnEvent raised an error: %s"):format(label, tostring(err)))
            return false
        end

        local bagList = _G.table.concat(bank.bagIDs, ",")
        if shouldRefresh and not updateCalled then
            failures = failures + 1
            _G.print(
                ("|cffff0000[FAIL]|r %s: bagIDs={%s} event=%d — expected refresh but Update was NOT called"):format(
                    label, bagList, eventContainerID
                )
            )
        elseif not shouldRefresh and updateCalled then
            failures = failures + 1
            _G.print(
                ("|cffff0000[FAIL]|r %s: bagIDs={%s} event=%d — expected NO refresh but Update WAS called"):format(
                    label, bagList, eventContainerID
                )
            )
        end
        return true
    end

    for i = 1, NUM_ITERATIONS do
        -- Set up bank state: a random set of bank tabs as the bank's bagIDs
        _G.wipe(bank.bagIDs)
        local inBag = {}
        for _, id in ipairs(allBankTabIDs) do
            if nextRandom(2) == 1 then
                _G.tinsert(bank.bagIDs, id)
                inBag[id] = true
            end
        end

        -- Pick the event container: half the time any member of bagIDs (not
        -- only the first), otherwise any container (bank tab or player bag)
        local eventContainerID
        if #bank.bagIDs > 0 and nextRandom(2) == 1 then
            eventContainerID = bank.bagIDs[nextRandom(#bank.bagIDs)]
        else
            eventContainerID = allContainerIDs[nextRandom(#allContainerIDs)]
        end

        local shouldRefresh = inBag[eventContainerID] == true
        if not check(("iteration %d"):format(i), eventContainerID, shouldRefresh) then
            break
        end
    end

    -- An empty bagIDs (no tab purchased) never refreshes
    _G.wipe(bank.bagIDs)
    check("empty bagIDs", allBankTabIDs[nextRandom(#allBankTabIDs)], false)

    -- Restore original Update and the bank's bagIDs
    bank.Update = originalUpdate
    _G.wipe(bank.bagIDs)
    for k, id in ipairs(originalBagIDs) do
        bank.bagIDs[k] = id
    end

    if failures == 0 then
        _G.print(("|cff00ff00[PASS]|r Property 15: BAG_UPDATE triggers refresh for the bank's tabs only — %d/%d iterations passed"):format(NUM_ITERATIONS, NUM_ITERATIONS))
    else
        _G.print(("|cffff0000[FAIL]|r Property 15: BAG_UPDATE triggers refresh for the bank's tabs only — %d/%d failures"):format(failures, NUM_ITERATIONS))
    end

    return failures == 0
end

-- Register slash command
function ns.commands:bankbagupdate()
    return RunBankBagUpdateTest()
end
