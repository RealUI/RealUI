local ADDON_NAME, ns = ... -- luacheck: ignore

-- Property Test: Free slot count accuracy
-- Feature: inventory-bank-rewrite, Property 12: Free slot count accuracy
-- Validates: Requirements 4.6
--
-- B367: the bank is one bag over every purchased tab. The drop target's
-- displayed count should equal the sum of C_Container.GetContainerNumFreeSlots()
-- over the bank's bagIDs, counting only general bags (bag family 0, or no
-- family reported). An empty bagIDs counts 0.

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

-- Simple RNG (xorshift32), same pattern as other tests
local rngState = 317
local function nextRandom(max)
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 13))
    rngState = _G.bit.bxor(rngState, _G.bit.rshift(rngState, 17))
    rngState = _G.bit.bxor(rngState, _G.bit.lshift(rngState, 5))
    if rngState < 0 then rngState = rngState + 0x7FFFFFFF end
    return (rngState % max) + 1
end

local function RunBankFreeSlotCountTest()
    local Inventory = RealUI:GetModule("Inventory")
    if not Inventory or not Inventory.bank then
        _G.print("|cffff0000[ERROR]|r Inventory module or bank frame not available. Open a banker first to initialize.")
        return false
    end

    _G.print("|cff00ccff[PBT]|r Free slot count accuracy — running", NUM_ITERATIONS, "iterations")

    local bank = Inventory.bank

    -- Save original C_Container.GetContainerNumFreeSlots so we can mock it
    local originalGetContainerNumFreeSlots = _G.C_Container.GetContainerNumFreeSlots

    -- bagIDs is live state: change it in place and put it back afterwards
    local originalBagIDs = {}
    for k, id in ipairs(bank.bagIDs) do
        originalBagIDs[k] = id
    end

    -- Per-container mock data. The mock is a pure lookup by container ID:
    -- the bank asks a bag's family and its free slots in separate calls.
    local mockFree, mockFamily = {}, {}
    _G.C_Container.GetContainerNumFreeSlots = function(containerID)
        local free = mockFree[containerID]
        if free then
            return free, mockFamily[containerID]
        end
        return 0, 0
    end

    local failures = 0

    for i = 1, NUM_ITERATIONS do
        _G.wipe(mockFree)
        _G.wipe(mockFamily)
        _G.wipe(bank.bagIDs)

        -- Also test an empty bagIDs (no tab purchased) ~20% of the time
        local useEmpty = (nextRandom(5) == 1)

        local expectedFreeSlots = 0
        local details = {}
        if not useEmpty then
            for _, tabID in ipairs(allBankTabIDs) do
                if nextRandom(2) == 1 then
                    _G.tinsert(bank.bagIDs, tabID)
                    -- Random free slot count: 0 to 98 (bank tabs have up to 98 slots)
                    local free = nextRandom(99) - 1  -- 0..98
                    -- Bag family: 0 (general), nil (none reported, general) or a
                    -- special family (not counted)
                    local roll = nextRandom(3)
                    local family
                    if roll == 1 then
                        family = 0
                    elseif roll == 3 then
                        family = _G.bit.lshift(1, nextRandom(10) - 1)  -- 1..512
                    end
                    mockFree[tabID] = free
                    mockFamily[tabID] = family
                    if not family or family == 0 then
                        expectedFreeSlots = expectedFreeSlots + free
                    end
                    details[#details + 1] = ("%d:%d/%s"):format(tabID, free, tostring(family))
                end
            end
        end

        -- Call GetNumFreeSlots and verify
        local ok, result = pcall(bank.GetNumFreeSlots, bank)
        if not ok then
            failures = failures + 1
            _G.print(("|cffff0000[FAIL]|r iteration %d: GetNumFreeSlots raised an error: %s"):format(i, tostring(result)))
            break
        end

        if result ~= expectedFreeSlots then
            failures = failures + 1
            _G.print(
                ("|cffff0000[FAIL]|r iteration %d: bags {%s} (id:free/family) expectedFree=%d got=%s"):format(
                    i, _G.table.concat(details, " "), expectedFreeSlots, tostring(result)
                )
            )
        end
    end

    -- Restore original function and the bank's bagIDs
    _G.C_Container.GetContainerNumFreeSlots = originalGetContainerNumFreeSlots
    _G.wipe(bank.bagIDs)
    for k, id in ipairs(originalBagIDs) do
        bank.bagIDs[k] = id
    end

    if failures == 0 then
        _G.print(("|cff00ff00[PASS]|r Property 12: Free slot count accuracy — %d/%d iterations passed"):format(NUM_ITERATIONS, NUM_ITERATIONS))
    else
        _G.print(("|cffff0000[FAIL]|r Property 12: Free slot count accuracy — %d/%d failures"):format(failures, NUM_ITERATIONS))
    end

    return failures == 0
end

-- Register slash command
function ns.commands:bankfreeslots()
    return RunBankFreeSlotCountTest()
end
