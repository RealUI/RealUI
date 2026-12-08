local ADDON_NAME, ns = ... -- luacheck: ignore

-- Property Test: The bank is one bag over every purchased tab
-- Feature: inventory-bank-rewrite, Property 7: The bank shows every purchased tab
-- Validates: Requirements 3.2
--
-- B367: there is no tab selection. For any bank type and any set of purchased
-- tab data returned by C_Bank.FetchPurchasedBankTabData(), the bank frame
-- iterates every purchased tab. Specifically:
-- 1. After UpdateTabs(), bagIDs holds the ID of every purchased tab of the
--    active bank type, in the order the API returns them
-- 2. UpdateTabs() returns true only when that list really changed (count,
--    IDs or order); reading the same tabs again returns false
-- 3. No purchased tabs (or no active bank type) gives an empty bagIDs
-- 4. RefreshTabs(force) calls Update() iff the list changed or force is set,
--    and Update() then iterates exactly the purchased tabs

local RealUI = _G.RealUI

local NUM_ITERATIONS = 100

local bankTypes = {
    _G.Enum.BankType.Character,
    _G.Enum.BankType.Account,
}

-- Tab ID ranges per bank type (mirrors bankTypeConfig)
local tabRanges = {
    [_G.Enum.BankType.Character] = {
        _G.Enum.BagIndex.CharacterBankTab_1,
        _G.Enum.BagIndex.CharacterBankTab_2,
        _G.Enum.BagIndex.CharacterBankTab_3,
        _G.Enum.BagIndex.CharacterBankTab_4,
        _G.Enum.BagIndex.CharacterBankTab_5,
        _G.Enum.BagIndex.CharacterBankTab_6,
    },
    [_G.Enum.BankType.Account] = {
        _G.Enum.BagIndex.AccountBankTab_1,
        _G.Enum.BagIndex.AccountBankTab_2,
        _G.Enum.BagIndex.AccountBankTab_3,
        _G.Enum.BagIndex.AccountBankTab_4,
        _G.Enum.BagIndex.AccountBankTab_5,
    },
}

-- Simple RNG (xorshift32), same pattern as other tests
local rngState = 709
local function nextRandom(max)
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 13))
    rngState = _G.bit.bxor(rngState, _G.bit.rshift(rngState, 17))
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 5))
    if rngState < 0 then rngState = rngState + 0x7FFFFFFF end
    return (rngState % max) + 1
end

--- Purchased tab data for the first `count` tabs of a bank type.
local function makeTabs(bankType, count)
    local range = tabRanges[bankType]
    local tabs = {}
    for i = 1, count do
        tabs[i] = { ID = range[i], name = ("Tab %d"):format(i), icon = 134400 }
    end
    return tabs
end

--- Same tab data in a different order (reversed).
local function reverseTabs(tabs)
    local reversed = {}
    for i = #tabs, 1, -1 do
        reversed[#reversed + 1] = tabs[i]
    end
    return reversed
end

--- Tab data with one tab more (when one is left to buy) or one less.
local function changeCount(bankType, tabs)
    local max = #tabRanges[bankType]
    if #tabs < max and (#tabs == 0 or nextRandom(2) == 1) then
        return makeTabs(bankType, #tabs + 1)
    end
    return makeTabs(bankType, #tabs - 1)
end

local function idsMatch(list, tabs)
    if #list ~= #tabs then return false end
    for i, tabData in ipairs(tabs) do
        if list[i] ~= tabData.ID then return false end
    end
    return true
end

local function listToString(list)
    return "{" .. _G.table.concat(list, ",") .. "}"
end

local function tabsToString(tabs)
    local ids = {}
    for i, tabData in ipairs(tabs) do
        ids[i] = tabData.ID
    end
    return listToString(ids)
end

local function RunTabSelectionTest()
    local Inventory = RealUI:GetModule("Inventory")
    if not Inventory or not Inventory.bank then
        _G.print("|cffff0000[ERROR]|r Inventory module or bank frame not available. Open a banker first to initialize.")
        return false
    end

    _G.print("|cff00ccff[PBT]|r The bank shows every purchased tab — running", NUM_ITERATIONS, "iterations")

    local bank = Inventory.bank

    -- Save originals
    local originalUpdate = bank.Update
    local originalFetchPurchased = _G.C_Bank.FetchPurchasedBankTabData
    local originalBankType = bank.activeBankType
    local originalBagIDs = {}
    for k, id in ipairs(bank.bagIDs) do
        originalBagIDs[k] = id
    end
    local originalSidebarRefresh
    if bank.tabSidebar then
        -- Stub the sidebar so RefreshTabs draws no tab buttons from mock data
        originalSidebarRefresh = bank.tabSidebar.Refresh
        bank.tabSidebar.Refresh = function() end
    end

    -- Mock FetchPurchasedBankTabData and record which bank type it was asked for
    local mockTabs = {}
    local fetchedType
    _G.C_Bank.FetchPurchasedBankTabData = function(bankType)
        fetchedType = bankType
        return mockTabs
    end

    -- Track which bagIDs were iterated during Update
    local iteratedBagIDs = {}
    local updateCalls = 0

    bank.Update = function(self)
        updateCalls = updateCalls + 1
        -- Capture the bagIDs that would be iterated (same as MainBagMixin:Update does)
        _G.wipe(iteratedBagIDs)
        for _, bagID in self:IterateBagIDs() do
            iteratedBagIDs[#iteratedBagIDs + 1] = bagID
        end
        -- Don't call original — avoid side effects from actual item iteration
    end

    local failures = 0
    local function fail(i, text)
        failures = failures + 1
        _G.print(("|cffff0000[FAIL]|r iteration %d: %s"):format(i, text))
    end

    -- Calls bank:UpdateTabs() and checks the result against mockTabs
    local function checkUpdateTabs(i, step, expectChanged)
        local ok, changed = pcall(bank.UpdateTabs, bank)
        if not ok then
            fail(i, ("%s: UpdateTabs raised an error: %s"):format(step, tostring(changed)))
            return false
        end
        if not idsMatch(bank.bagIDs, mockTabs) then
            fail(i, ("%s: bagIDs expected %s, got %s"):format(step, tabsToString(mockTabs), listToString(bank.bagIDs)))
        end
        if (changed and true or false) ~= expectChanged then
            fail(i, ("%s: UpdateTabs returned %s, expected %s"):format(step, tostring(changed), tostring(expectChanged)))
        end
        return true
    end

    for i = 1, NUM_ITERATIONS do
        local bankType = bankTypes[nextRandom(#bankTypes)]
        bank.activeBankType = bankType
        _G.wipe(bank.bagIDs)

        -- 0 to all tabs purchased (~1 in 7 has none)
        mockTabs = makeTabs(bankType, nextRandom(#tabRanges[bankType] + 1) - 1)

        -- Check 1: the first read fills bagIDs with every purchased tab; it is
        -- a change unless no tab is purchased (empty to empty)
        fetchedType = nil
        if not checkUpdateTabs(i, "first read", #mockTabs > 0) then break end

        -- Check 2: the tabs were read for the active bank type
        if fetchedType ~= bankType then
            fail(i, ("FetchPurchasedBankTabData asked for bankType %s, expected %s"):format(
                tostring(fetchedType), tostring(bankType)))
        end

        -- Check 3: reading the same tabs again is not a change
        if not checkUpdateTabs(i, "same tabs", false) then break end

        -- Check 4: a real change (other order, or a tab more or less) is a change
        if #mockTabs >= 2 and nextRandom(2) == 1 then
            mockTabs = reverseTabs(mockTabs)
            if not checkUpdateTabs(i, "reordered", true) then break end
        else
            mockTabs = changeCount(bankType, mockTabs)
            if not checkUpdateTabs(i, "count change", true) then break end
        end

        -- Check 5: RefreshTabs(force) updates iff the list changed or force is set
        local willChange = (nextRandom(2) == 1)
        if willChange then
            mockTabs = changeCount(bankType, mockTabs)
        end
        local force = (nextRandom(2) == 1)
        updateCalls = 0
        _G.wipe(iteratedBagIDs)

        local ok, err = pcall(bank.RefreshTabs, bank, force)
        if not ok then
            fail(i, ("RefreshTabs(%s) raised an error: %s"):format(tostring(force), tostring(err)))
            break
        end

        local expectedCalls = (willChange or force) and 1 or 0
        if updateCalls ~= expectedCalls then
            fail(i, ("RefreshTabs(%s) with changed=%s called Update %d times, expected %d"):format(
                tostring(force), tostring(willChange), updateCalls, expectedCalls))
        elseif updateCalls == 1 and not idsMatch(iteratedBagIDs, mockTabs) then
            -- Check 6: Update iterates exactly the purchased tabs
            fail(i, ("Update iterated %s, expected %s"):format(listToString(iteratedBagIDs), tabsToString(mockTabs)))
        end
    end

    -- Check 7: no active bank type gives an empty bagIDs without asking the API
    do
        mockTabs = makeTabs(bankTypes[1], 2)
        bank.activeBankType = nil
        fetchedType = nil
        local ok, err = pcall(bank.UpdateTabs, bank)
        if not ok then
            fail(0, ("no bank type: UpdateTabs raised an error: %s"):format(tostring(err)))
        elseif #bank.bagIDs ~= 0 or fetchedType ~= nil then
            fail(0, ("no bank type: bagIDs expected {}, got %s (API asked for %s)"):format(
                listToString(bank.bagIDs), tostring(fetchedType)))
        end
    end

    -- Restore originals
    bank.Update = originalUpdate
    _G.C_Bank.FetchPurchasedBankTabData = originalFetchPurchased
    if bank.tabSidebar and originalSidebarRefresh then
        bank.tabSidebar.Refresh = originalSidebarRefresh
    end
    bank.activeBankType = originalBankType
    _G.wipe(bank.bagIDs)
    for k, id in ipairs(originalBagIDs) do
        bank.bagIDs[k] = id
    end

    if failures == 0 then
        _G.print(("|cff00ff00[PASS]|r Property 7: The bank shows every purchased tab — %d/%d iterations passed"):format(NUM_ITERATIONS, NUM_ITERATIONS))
    else
        _G.print(("|cffff0000[FAIL]|r Property 7: The bank shows every purchased tab — %d/%d failures"):format(failures, NUM_ITERATIONS))
    end

    return failures == 0
end

-- Register slash command
function ns.commands:banktabselection()
    return RunTabSelectionTest()
end
