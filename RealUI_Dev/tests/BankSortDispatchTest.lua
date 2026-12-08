local ADDON_NAME, ns = ... -- luacheck: ignore

-- Property Test: Sort dispatches correct function per bank type
-- Feature: inventory-bank-rewrite, Property 21: Sort dispatches correct function per bank type
-- Validates: Requirements 8.3
--
-- B367: for any active bank type, clicking the sort button should call
-- C_Container.SortBank(bankType) when the client has it, and otherwise fall
-- back to C_Container.SortBankBags() for Character Bank or
-- C_Container.SortAccountBankBags() for Warband Bank. While the CVar
-- bankConfirmTabCleanUp is on, the click shows the REALUI_BANK_SORT_CONFIRM
-- popup for both bank types instead, and accepting it sorts as above.

local RealUI = _G.RealUI

local NUM_ITERATIONS = 100

local bankTypes = {
    _G.Enum.BankType.Character,
    _G.Enum.BankType.Account,
}

-- Simple RNG (xorshift32), same pattern as other tests
local rngState = 2101
local function nextRandom(max)
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 13))
    rngState = _G.bit.bxor(rngState, _G.bit.rshift(rngState, 17))
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 5))
    if rngState < 0 then rngState = rngState + 0x7FFFFFFF end
    return (rngState % max) + 1
end

local function RunBankSortDispatchTest()
    local Inventory = RealUI:GetModule("Inventory")
    if not Inventory or not Inventory.bank then
        _G.print("|cffff0000[ERROR]|r Inventory module or bank frame not available.")
        return false
    end

    _G.print("|cff00ccff[PBT]|r Sort dispatches correct function per bank type — running", NUM_ITERATIONS, "iterations")

    local bank = Inventory.bank
    local restackButton = bank.restackButton
    if not restackButton then
        _G.print("|cffff0000[ERROR]|r bank.restackButton not found.")
        return false
    end

    local clickHandler = restackButton:GetScript("OnClick")
    if not clickHandler then
        _G.print("|cffff0000[ERROR]|r restackButton has no OnClick handler.")
        return false
    end

    local popup = _G.StaticPopupDialogs and _G.StaticPopupDialogs["REALUI_BANK_SORT_CONFIRM"]
    if not popup or not popup.OnAccept then
        _G.print("|cffff0000[ERROR]|r REALUI_BANK_SORT_CONFIRM popup not found.")
        return false
    end

    local failures = 0

    -- Save originals (C_Container.SortBank may be nil on this client)
    local originalSortBank = _G.C_Container.SortBank
    local originalSortBankBags = _G.C_Container.SortBankBags
    local originalSortAccountBankBags = _G.C_Container.SortAccountBankBags
    local originalPlaySound = _G.PlaySound
    local originalGetCVarBool = _G.GetCVarBool
    local originalStaticPopup = _G.StaticPopup_Show

    -- Track which sort function was called, with what, and how often
    local sortCalled, sortArg, sortCount
    local function mockSortBank(bankType)
        sortCalled, sortArg = "SortBank", bankType
        sortCount = sortCount + 1
    end
    _G.C_Container.SortBankBags = function()
        sortCalled, sortArg = "SortBankBags", nil
        sortCount = sortCount + 1
    end
    _G.C_Container.SortAccountBankBags = function()
        sortCalled, sortArg = "SortAccountBankBags", nil
        sortCount = sortCount + 1
    end

    -- Suppress sound, control the CVar and capture popups during test
    local confirmOn
    local popupWhich, popupData
    _G.PlaySound = function() end
    _G.GetCVarBool = function(cvar)
        if cvar == "bankConfirmTabCleanUp" then return confirmOn end
        return originalGetCVarBool(cvar)
    end
    _G.StaticPopup_Show = function(which, _, _, data)
        popupWhich, popupData = which, data
    end

    local originalBankType = bank:GetActiveBankType()

    -- Checks the sort call made for bankType; returns an error text or nil
    local function checkSort(bankType, hasSortBank)
        local expectedSort, expectedArg
        if hasSortBank then
            expectedSort, expectedArg = "SortBank", bankType
        elseif bankType == _G.Enum.BankType.Character then
            expectedSort = "SortBankBags"
        else
            expectedSort = "SortAccountBankBags"
        end

        if sortCount ~= 1 or sortCalled ~= expectedSort or sortArg ~= expectedArg then
            return ("expected %s(%s) once, got %s(%s) x%d"):format(
                expectedSort, tostring(expectedArg), tostring(sortCalled), tostring(sortArg), sortCount
            )
        end
    end

    for i = 1, NUM_ITERATIONS do
        local bankType = bankTypes[nextRandom(#bankTypes)]
        bank.activeBankType = bankType

        -- Random client: with or without C_Container.SortBank
        local hasSortBank = (nextRandom(2) == 1)
        _G.C_Container.SortBank = hasSortBank and mockSortBank or nil

        -- Random CVar state
        confirmOn = (nextRandom(2) == 1)

        sortCalled, sortArg, sortCount = nil, nil, 0
        popupWhich, popupData = nil, nil
        local ok, err = pcall(clickHandler, restackButton)

        local problem
        if not ok then
            problem = "OnClick raised an error: " .. tostring(err)
        elseif confirmOn then
            -- The click asks first, for both bank types, and sorts nothing
            if popupWhich ~= "REALUI_BANK_SORT_CONFIRM" then
                problem = ("expected REALUI_BANK_SORT_CONFIRM popup, got %s"):format(tostring(popupWhich))
            elseif not popupData or popupData.bankType ~= bankType then
                problem = ("popup data.bankType expected %s, got %s"):format(
                    tostring(bankType), tostring(popupData and popupData.bankType)
                )
            elseif sortCount ~= 0 then
                problem = ("sort ran before the popup was accepted (%s)"):format(tostring(sortCalled))
            else
                -- Accepting the popup sorts as the click would without the CVar
                ok, err = pcall(popup.OnAccept, nil, popupData)
                if not ok then
                    problem = "popup OnAccept raised an error: " .. tostring(err)
                else
                    problem = checkSort(bankType, hasSortBank)
                end
            end
        else
            if popupWhich then
                problem = ("unexpected popup %s with the CVar off"):format(tostring(popupWhich))
            else
                problem = checkSort(bankType, hasSortBank)
            end
        end

        if problem then
            failures = failures + 1
            if failures <= 5 then
                _G.print(
                    ("|cffff0000[FAIL]|r iteration %d: bankType=%s SortBank=%s confirm=%s — %s"):format(
                        i, tostring(bankType), tostring(hasSortBank), tostring(confirmOn), problem
                    )
                )
            end
            if not ok then
                break
            end
        end
    end

    -- Restore originals
    bank.activeBankType = originalBankType
    _G.C_Container.SortBank = originalSortBank
    _G.C_Container.SortBankBags = originalSortBankBags
    _G.C_Container.SortAccountBankBags = originalSortAccountBankBags
    _G.PlaySound = originalPlaySound
    _G.GetCVarBool = originalGetCVarBool
    _G.StaticPopup_Show = originalStaticPopup

    if failures == 0 then
        _G.print(("|cff00ff00[PASS]|r Property 21: Sort dispatches correct function per bank type — %d/%d iterations passed"):format(NUM_ITERATIONS, NUM_ITERATIONS))
    else
        _G.print(("|cffff0000[FAIL]|r Property 21: Sort dispatches correct function per bank type — %d/%d failures"):format(failures, NUM_ITERATIONS))
    end

    return failures == 0
end

function ns.commands:banksortdispatch()
    return RunBankSortDispatchTest()
end
