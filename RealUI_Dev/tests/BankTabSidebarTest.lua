local ADDON_NAME, ns = ... -- luacheck: ignore

-- Property Test: Tab sidebar reflects purchased tabs
-- Feature: inventory-bank-rewrite, Property 6: Tab sidebar reflects purchased tabs
-- Validates: Requirements 3.1, 3.4
--
-- For any bank type and any set of purchased tab data returned by
-- C_Bank.FetchPurchasedBankTabData(), the Tab_Sidebar should display exactly
-- one button per purchased tab, each carrying that tab's data.
-- B367: the bank is one bag, so there is no tab selection: a left-click on a
-- tab button (with no item on the cursor) leaves the bank's bagIDs alone and
-- does not update the bank.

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
local rngState = 613
local function nextRandom(max)
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 13))
    rngState = _G.bit.bxor(rngState, _G.bit.rshift(rngState, 17))
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 5))
    if rngState < 0 then rngState = rngState + 0x7FFFFFFF end
    return (rngState % max) + 1
end

--- Generate a random set of purchased tab data for a given bank type.
--- Returns 0 to maxTabs purchased tabs with sequential IDs from the tab range.
local function generatePurchasedTabs(bankType)
    local range = tabRanges[bankType]
    local count = nextRandom(#range + 1) - 1  -- 0 to maxTabs
    local tabs = {}
    for i = 1, count do
        tabs[i] = {
            ID = range[i],
            name = ("Tab %d"):format(i),
            icon = _G.QUESTION_MARK_ICON or 134400,
        }
    end
    return tabs
end

local function RunTabSidebarTest()
    local Inventory = RealUI:GetModule("Inventory")
    if not Inventory or not Inventory.bank then
        _G.print("|cffff0000[ERROR]|r Inventory module or bank frame not available. Open a banker first to initialize.")
        return false
    end

    local bank = Inventory.bank
    if not bank.tabSidebar then
        _G.print("|cffff0000[ERROR]|r TabSidebar not found on bank frame.")
        return false
    end

    _G.print("|cff00ccff[PBT]|r Tab sidebar reflects purchased tabs — running", NUM_ITERATIONS, "iterations")

    local sidebar = bank.tabSidebar

    -- Save originals
    local originalFetchPurchased = _G.C_Bank.FetchPurchasedBankTabData
    local originalHasMaxTabs = _G.C_Bank.HasMaxBankTabs
    local originalUpdate = bank.Update
    local originalCursorHasItem = _G.CursorHasItem

    -- Mock FetchPurchasedBankTabData to return our generated data
    local mockPurchasedTabs = {}
    _G.C_Bank.FetchPurchasedBankTabData = function()
        return mockPurchasedTabs
    end

    -- Mock HasMaxBankTabs to always return true (hide purchase button, simplify test)
    _G.C_Bank.HasMaxBankTabs = function()
        return true
    end

    -- Count bank updates (a tab click must not cause one) without running the
    -- full item refresh pipeline
    local updateCalls = 0
    bank.Update = function()
        updateCalls = updateCalls + 1
    end

    -- No item on the cursor, so a left-click cannot pick up or drop a bag
    _G.CursorHasItem = function()
        return false
    end

    local failures = 0

    for i = 1, NUM_ITERATIONS do
        -- Pick a random bank type
        local bankType = bankTypes[nextRandom(#bankTypes)]

        -- Generate random purchased tab data
        mockPurchasedTabs = generatePurchasedTabs(bankType)
        local tabCount = #mockPurchasedTabs

        -- Call Refresh which populates tab buttons
        local ok, err = pcall(sidebar.Refresh, sidebar, bankType)
        if not ok then
            failures = failures + 1
            _G.print(("|cffff0000[FAIL]|r iteration %d: Refresh raised an error: %s"):format(i, tostring(err)))
            break
        end

        -- Check 1: Exactly one visible button per purchased tab
        local visibleCount = 0
        for _, btn in ipairs(sidebar.tabButtons) do
            if btn:IsShown() then
                visibleCount = visibleCount + 1
            end
        end

        if visibleCount ~= tabCount then
            failures = failures + 1
            _G.print(
                ("|cffff0000[FAIL]|r iteration %d: bankType=%d expected %d visible tab buttons, got %d"):format(
                    i, bankType, tabCount, visibleCount
                )
            )
        end

        -- Check 2: Each visible button has correct tabData
        for j = 1, tabCount do
            local btn = sidebar.tabButtons[j]
            if btn and btn:IsShown() then
                if not btn.tabData or btn.tabData.ID ~= mockPurchasedTabs[j].ID then
                    failures = failures + 1
                    _G.print(
                        ("|cffff0000[FAIL]|r iteration %d: button %d tabData.ID expected %s, got %s"):format(
                            i, j,
                            tostring(mockPurchasedTabs[j].ID),
                            tostring(btn.tabData and btn.tabData.ID)
                        )
                    )
                end
            end
        end

        -- Check 3: Empty-state label is hidden while tabs are purchased
        if tabCount > 0 and sidebar.emptyLabel and sidebar.emptyLabel:IsShown() then
            failures = failures + 1
            _G.print(
                ("|cffff0000[FAIL]|r iteration %d: empty-state label shown despite %d purchased tabs"):format(i, tabCount)
            )
        end

        -- Check 4: No tab selection — a left-click on a tab button leaves the
        -- bank's bagIDs alone and does not update the bank. It toggles showing
        -- only that tab's items (B367), so the test clicks twice: on, then off.
        if tabCount > 0 then
            local btn = sidebar.tabButtons[nextRandom(tabCount)]
            local onClick = btn and btn:GetScript("OnClick")
            if onClick then
                local before = _G.table.concat(bank.bagIDs, ",")
                updateCalls = 0
                ok, err = pcall(onClick, btn, "LeftButton")
                if ok then
                    ok, err = pcall(onClick, btn, "LeftButton")
                end
                if not ok then
                    failures = failures + 1
                    _G.print(("|cffff0000[FAIL]|r iteration %d: tab button OnClick raised an error: %s"):format(i, tostring(err)))
                    break
                end
                local after = _G.table.concat(bank.bagIDs, ",")
                if after ~= before or updateCalls ~= 0 then
                    failures = failures + 1
                    _G.print(
                        ("|cffff0000[FAIL]|r iteration %d: left-click on tab %s changed bagIDs {%s} -> {%s} or updated the bank (%d)"):format(
                            i, tostring(btn.tabData and btn.tabData.ID), before, after, updateCalls
                        )
                    )
                end
            end
        end
    end

    -- Restore original functions
    _G.C_Bank.FetchPurchasedBankTabData = originalFetchPurchased
    _G.C_Bank.HasMaxBankTabs = originalHasMaxTabs
    bank.Update = originalUpdate
    _G.CursorHasItem = originalCursorHasItem

    if failures == 0 then
        _G.print(("|cff00ff00[PASS]|r Property 6: Tab sidebar reflects purchased tabs — %d/%d iterations passed"):format(NUM_ITERATIONS, NUM_ITERATIONS))
    else
        _G.print(("|cffff0000[FAIL]|r Property 6: Tab sidebar reflects purchased tabs — %d/%d failures"):format(failures, NUM_ITERATIONS))
    end

    return failures == 0
end

-- Register slash command
function ns.commands:banktabsidebar()
    return RunTabSidebarTest()
end
