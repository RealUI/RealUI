local ADDON_NAME, ns = ... -- luacheck: ignore

-- Property Test: Auto-deposit button visibility matches bank type
-- Feature: inventory-bank-rewrite, Property 16: Auto-deposit button visibility matches bank type
-- Validates: Requirements 6.1, 6.4
--
-- For any active bank type, the Auto_Deposit button should be visible
-- if and only if the active type is Enum.BankType.Account.

local RealUI = _G.RealUI

local NUM_ITERATIONS = 100

local bankTypes = {
    _G.Enum.BankType.Character,
    _G.Enum.BankType.Account,
}

-- Simple RNG (xorshift32)
local rngState = 421
local function nextRandom(max)
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 13))
    rngState = _G.bit.bxor(rngState, _G.bit.rshift(rngState, 17))
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 5))
    if rngState < 0 then rngState = rngState + 0x7FFFFFFF end
    return (rngState % max) + 1
end

local function RunAutoDepositVisibilityTest()
    local Inventory = RealUI:GetModule("Inventory")
    if not Inventory or not Inventory.bank then
        _G.print("|cffff0000[ERROR]|r Inventory module or bank frame not available. Open a banker first to initialize.")
        return false
    end

    local bank = Inventory.bank
    if not bank.deposit then
        _G.print("|cffff0000[ERROR]|r Auto-deposit button not found on bank frame.")
        return false
    end

    _G.print("|cff00ccff[PBT]|r Auto-deposit button visibility matches bank type — running", NUM_ITERATIONS, "iterations")

    -- Mock C_Bank.FetchPurchasedBankTabData to prevent side effects during SetBankType
    local originalFetchPurchased = _G.C_Bank.FetchPurchasedBankTabData
    _G.C_Bank.FetchPurchasedBankTabData = function() return {} end

    -- Stub RefreshTabs: SetBankType ends with RefreshTabs(true), which would
    -- redraw the tab sidebar and run the full Update cascade
    local originalBankType = bank:GetActiveBankType()
    local originalRefreshTabs = bank.RefreshTabs
    bank.RefreshTabs = function() end

    local failures = 0

    for i = 1, NUM_ITERATIONS do
        -- Pick a random bank type
        local bankType = bankTypes[nextRandom(#bankTypes)]

        -- Call SetBankType which should toggle deposit button visibility
        local ok, err = pcall(bank.SetBankType, bank, bankType)
        if not ok then
            failures = failures + 1
            _G.print(("|cffff0000[FAIL]|r iteration %d: SetBankType raised an error: %s"):format(i, tostring(err)))
            break
        end

        local isShown = bank.deposit:IsShown()
        local expectedVisible = (bankType == _G.Enum.BankType.Account)

        if isShown ~= expectedVisible then
            _G.print(
                ("|cffff0000[FAIL]|r iteration %d: bankType=%d expected deposit visible=%s got visible=%s"):format(
                    i, bankType, tostring(expectedVisible), tostring(isShown)
                )
            )
            failures = failures + 1
        end
    end

    -- Restore original functions
    _G.C_Bank.FetchPurchasedBankTabData = originalFetchPurchased
    bank.RefreshTabs = originalRefreshTabs
    -- SetBankType released the bank's slots: show the original bank type again
    if originalBankType then
        local ok, err = pcall(bank.SetBankType, bank, originalBankType)
        if not ok then
            failures = failures + 1
            _G.print(("|cffff0000[FAIL]|r restoring the bank type raised an error: %s"):format(tostring(err)))
        end
    end

    if failures == 0 then
        _G.print(("|cff00ff00[PASS]|r Property 16: Auto-deposit button visibility matches bank type — %d/%d iterations passed"):format(NUM_ITERATIONS, NUM_ITERATIONS))
    else
        _G.print(("|cffff0000[FAIL]|r Property 16: Auto-deposit button visibility matches bank type — %d/%d failures"):format(failures, NUM_ITERATIONS))
    end

    return failures == 0
end

-- Register slash command
function ns.commands:bankautodeposit()
    return RunAutoDepositVisibilityTest()
end
