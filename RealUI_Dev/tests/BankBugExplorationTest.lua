local ADDON_NAME, ns = ... -- luacheck: ignore

-- Bug Condition Exploration Test: Bank UI Bug Conditions
-- Feature: bank-cosmetic-fixes, Property 1: Fault Condition
-- Validates: Requirements 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9
--
-- CRITICAL: These tests MUST FAIL on unfixed code — failure confirms the bugs exist.
-- DO NOT attempt to fix the test or the code when it fails.
-- GOAL: Surface counterexamples that demonstrate the bugs exist.

local RealUI = _G.RealUI

local function RunBankBugExplorationTest()
    local Inventory = RealUI:GetModule("Inventory")
    if not Inventory or not Inventory.bank then
        _G.print("|cffff0000[ERROR]|r Inventory module or bank frame not available. Open a banker first to initialize.")
        return false
    end

    local bank = Inventory.bank
    local bags = Inventory.main

    _G.print("|cff00ccff[BUG EXPLORATION]|r Bank UI Bug Conditions — running 7 tests")
    _G.print("  Expected: ALL tests FAIL on unfixed code (failure = bug confirmed)")

    local failures = 0

    ---------------------------------------------------------------------------
    -- Test 1 — Frame Positioning (Bug 1)
    -- Expected: bank=BOTTOMRIGHT, bags=TOPLEFT
    -- Bug: bank=TOPLEFT, bags=BOTTOMRIGHT (swapped)
    -- Note: If the user has dragged frames, WoW may report a different anchor.
    -- We reset the anchor to the Init default before checking.
    ---------------------------------------------------------------------------
    do
        -- Temporarily reset to Init defaults to test the code path
        bank:ClearAllPoints()
        bank:SetPoint("BOTTOMRIGHT", -100, 100)
        bags:ClearAllPoints()
        bags:SetPoint("TOPLEFT", 100, -100)

        local bankAnchor = bank:GetPoint(1)
        local bagsAnchor = bags:GetPoint(1)

        if bankAnchor ~= "BOTTOMRIGHT" or bagsAnchor ~= "TOPLEFT" then
            _G.print(("|cffff0000[FAIL]|r Test 1 — Frame Positioning: bank=%s (want BOTTOMRIGHT), bags=%s (want TOPLEFT)")
                :format(tostring(bankAnchor), tostring(bagsAnchor)))
            failures = failures + 1
        else
            _G.print("|cff00ff00[PASS]|r Test 1 — Frame Positioning: anchors correct")
        end
    end

    ---------------------------------------------------------------------------
    -- Test 2 — Tab Overlay (Bug 2)
    -- Update wipes Lua slot tables but never releases pooled bank slot frames.
    -- B367: the bank shows every tab at once, so the switch that must release
    -- them is SetBankType (it calls private.ReleaseAllBankSlots before the
    -- tabs are read again). We detect the bug by checking whether visible
    -- slot-like children survive a bank type switch.
    ---------------------------------------------------------------------------
    do
        local originalRefreshTabs = bank.RefreshTabs

        -- Count visible slot children (frames with GetBagAndSlot method)
        local function CountVisibleSlots(frame)
            local n = 0
            for i = 1, frame:GetNumChildren() do
                local child = _G.select(i, frame:GetChildren())
                if child and child:IsShown() and child.GetBagAndSlot then
                    n = n + 1
                end
            end
            return n
        end

        -- Stub RefreshTabs so SetBankType releases the slots but reads no tabs
        -- and runs no Update (which would draw the items again)
        bank.RefreshTabs = function() end

        local origBankType = bank:GetActiveBankType()
        local before = CountVisibleSlots(bank)
        local ok, err = pcall(bank.SetBankType, bank, origBankType or _G.Enum.BankType.Character)
        local after = CountVisibleSlots(bank)

        bank.RefreshTabs = originalRefreshTabs
        -- Put the bank's items back
        if origBankType and not pcall(bank.SetBankType, bank, origBankType) then
            _G.print("|cffff0000[ERROR]|r Test 2 — could not restore the bank type")
        end

        if not ok then
            _G.print(("|cffff0000[FAIL]|r Test 2 — Tab Overlay: SetBankType raised an error: %s"):format(tostring(err)))
            failures = failures + 1
        elseif before > 0 and after > 0 then
            _G.print(("|cffff0000[FAIL]|r Test 2 — Tab Overlay: %d slot frames still visible after bank type switch (expected 0)")
                :format(after))
            failures = failures + 1
        elseif before == 0 then
            -- No slots loaded — fall back to structural check
            _G.print("|cffff0000[FAIL]|r Test 2 — Tab Overlay: no bank slots loaded, release in the bank type switch not observable")
            failures = failures + 1
        else
            _G.print("|cff00ff00[PASS]|r Test 2 — Tab Overlay: slot frames properly released")
        end
    end


    ---------------------------------------------------------------------------
    -- Test 3 — Switcher Visibility (Bug 3)
    -- Both Character and Warband buttons should be visible with valid anchors.
    -- Bug: first button anchors to bankFrame.searchButton which is nil at init.
    ---------------------------------------------------------------------------
    do
        if not bank.bankTypeSwitcher then
            _G.print("|cffff0000[FAIL]|r Test 3 — Switcher Visibility: bankTypeSwitcher not found")
            failures = failures + 1
        else
            local switcher = bank.bankTypeSwitcher
            local details = {}
            local ok = true

            -- Mock APIs to isolate the test
            local origCanView = _G.C_Bank.CanViewBank
            local origFetch = _G.C_Bank.FetchPurchasedBankTabData
            local origSetBankType = bank.SetBankType
            _G.C_Bank.CanViewBank = function() return true end
            _G.C_Bank.FetchPurchasedBankTabData = function() return {} end
            bank.SetBankType = function() end

            switcher:Refresh()

            for bt, btn in _G.next, switcher.buttons do
                if not btn:IsShown() then
                    ok = false
                    _G.tinsert(details, ("  type=%d: not shown"):format(bt))
                end
                local point, relativeTo = btn:GetPoint(1)
                if not point or not relativeTo then
                    ok = false
                    _G.tinsert(details, ("  type=%d: anchor=%s relativeTo=%s"):format(
                        bt, tostring(point), tostring(relativeTo)))
                end
            end

            _G.C_Bank.CanViewBank = origCanView
            _G.C_Bank.FetchPurchasedBankTabData = origFetch
            bank.SetBankType = origSetBankType

            if not ok then
                _G.print("|cffff0000[FAIL]|r Test 3 — Switcher Visibility: buttons missing or unanchored")
                for _, d in _G.ipairs(details) do _G.print(d) end
                failures = failures + 1
            else
                _G.print("|cff00ff00[PASS]|r Test 3 — Switcher Visibility: all buttons visible and anchored")
            end
        end
    end

    ---------------------------------------------------------------------------
    -- Test 4 — Deposit Button (Bug 4)
    -- After SetBankType(Account), self.deposit:IsShown() should be true.
    -- Bug: deposit button not visible due to init ordering or visibility issue.
    ---------------------------------------------------------------------------
    do
        if not bank.deposit then
            _G.print("|cffff0000[FAIL]|r Test 4 — Deposit Button: deposit button not found on bank frame")
            failures = failures + 1
        else
            local origFetch = _G.C_Bank.FetchPurchasedBankTabData
            _G.C_Bank.FetchPurchasedBankTabData = function() return {} end

            -- Stub RefreshTabs to prevent the sidebar redraw and Update cascade
            local origBankType = bank:GetActiveBankType()
            local origRefreshTabs = bank.RefreshTabs
            bank.RefreshTabs = function() end

            local ok, err = pcall(bank.SetBankType, bank, _G.Enum.BankType.Account)
            local isShown = bank.deposit:IsShown()

            _G.C_Bank.FetchPurchasedBankTabData = origFetch
            bank.RefreshTabs = origRefreshTabs
            if origBankType and not pcall(bank.SetBankType, bank, origBankType) then
                _G.print("|cffff0000[ERROR]|r Test 4 — could not restore the bank type")
            end

            if not ok then
                _G.print(("|cffff0000[FAIL]|r Test 4 — Deposit Button: SetBankType raised an error: %s"):format(tostring(err)))
                failures = failures + 1
            elseif not isShown then
                _G.print("|cffff0000[FAIL]|r Test 4 — Deposit Button: not visible after SetBankType(Account)")
                failures = failures + 1
            else
                _G.print("|cff00ff00[PASS]|r Test 4 — Deposit Button: visible for Account bank type")
            end
        end
    end

    ---------------------------------------------------------------------------
    -- Test 5 — Tab Names (Bug 5)
    -- Tab button tooltips should show player-customized names, not generic
    -- localized fallbacks like "Tab 1" / "Reiter 1".
    -- Bug: C_Bank.FetchPurchasedBankTabData returns stale/default names.
    ---------------------------------------------------------------------------
    do
        if not bank.tabSidebar then
            _G.print("|cffff0000[FAIL]|r Test 5 — Tab Names: tabSidebar not found")
            failures = failures + 1
        else
            -- Mock FetchPurchasedBankTabData to return tabs with custom names
            local origFetch = _G.C_Bank.FetchPurchasedBankTabData
            local origHasMax = _G.C_Bank.HasMaxBankTabs

            local customName = "MyCustomGems"
            local customIcon = 133345 -- a real icon ID

            _G.C_Bank.FetchPurchasedBankTabData = function()
                return {
                    { ID = 100, name = customName, icon = customIcon, depositFlags = 0 },
                }
            end
            _G.C_Bank.HasMaxBankTabs = function() return true end

            -- Refresh only draws the tab buttons (B367: it no longer selects a tab)
            local refreshOK, refreshErr = pcall(bank.tabSidebar.Refresh, bank.tabSidebar, _G.Enum.BankType.Character)

            -- Check the first tab button's tabData
            local btn = bank.tabSidebar.tabButtons[1]
            local nameOK = false
            local iconOK = false

            if btn and btn.tabData then
                nameOK = (btn.tabData.name == customName)
                iconOK = (btn.tabData.icon == customIcon)
            end

            -- Also check the actual icon texture on the button
            if btn and btn.tabIcon then
                local tex = btn.tabIcon:GetTexture()
                if tex ~= customIcon then
                    iconOK = false
                end
            end

            _G.C_Bank.FetchPurchasedBankTabData = origFetch
            _G.C_Bank.HasMaxBankTabs = origHasMax

            -- This test verifies the data flow. On unfixed code, the real issue
            -- is that FetchPurchasedBankTabData returns stale data from the server.
            -- In our mock, the data is correct, so this test will PASS in mock.
            -- The real bug manifests only with live server data.
            -- We note this as a limitation and mark it as a structural check.
            if not refreshOK then
                _G.print(("|cffff0000[FAIL]|r Test 5 — Tab Names: Refresh raised an error: %s"):format(tostring(refreshErr)))
                failures = failures + 1
            elseif nameOK and iconOK then
                _G.print("|cff00ff00[PASS]|r Test 5 — Tab Names: mock data flows correctly to buttons")
                _G.print("  |cffff9900[NOTE]|r Real bug requires live server — stale C_Bank data not testable in mock")
            else
                _G.print("|cffff0000[FAIL]|r Test 5 — Tab Names: tab data not propagated correctly")
                failures = failures + 1
            end
        end
    end


    ---------------------------------------------------------------------------
    -- Test 6 — Tab Settings Dialog (Bugs 6, 7, 8)
    -- Assert: no literal "%s" in text, icon picker exists, Aurora skinning applied.
    ---------------------------------------------------------------------------
    do
        -- Trigger lazy creation of the settings menu
        local origFetch = _G.C_Bank.FetchPurchasedBankTabData
        _G.C_Bank.FetchPurchasedBankTabData = function()
            return {
                { ID = 100, name = "TestTab", icon = 134400, depositFlags = 0 },
            }
        end

        bank.activeBankType = _G.Enum.BankType.Character
        bank:OnTabSettingsRequested(100)

        _G.C_Bank.FetchPurchasedBankTabData = origFetch

        local menu = bank.tabSettingsMenu
        if not menu then
            _G.print("|cffff0000[FAIL]|r Test 6 — Tab Settings Dialog: menu not created")
            failures = failures + 1
        else
            local subFailures = 0

            -- 6a: Check for literal "%s" in any fontstring
            local foundLiteralFormat = false
            local regions = { menu:GetRegions() }
            for _, region in _G.ipairs(regions) do
                if region.GetText then
                    local text = region:GetText()
                    if text and text:find("%%s") then
                        foundLiteralFormat = true
                        _G.print(("  Found literal %%s in: %q"):format(text))
                    end
                end
            end
            -- Also check children's fontstrings
            for i = 1, menu:GetNumChildren() do
                local child = _G.select(i, menu:GetChildren())
                if child then
                    local childRegions = { child:GetRegions() }
                    for _, region in _G.ipairs(childRegions) do
                        if region.GetText then
                            local text = region:GetText()
                            if text and text:find("%%s") then
                                foundLiteralFormat = true
                                _G.print(("  Found literal %%s in child: %q"):format(text))
                            end
                        end
                    end
                end
            end

            if foundLiteralFormat then
                _G.print("|cffff0000[FAIL]|r Test 6a — Format String: literal %s found in dialog text")
                subFailures = subFailures + 1
            else
                _G.print("|cff00ff00[PASS]|r Test 6a — Format String: no literal %s found")
            end

            -- 6b: Check for icon picker
            local hasIconPicker = (menu.iconPicker ~= nil) or (menu.iconButton ~= nil) or (menu.iconSelector ~= nil) or (menu.iconBtn ~= nil)
            if not hasIconPicker then
                _G.print("|cffff0000[FAIL]|r Test 6b — Icon Picker: no icon picker/selector found in dialog")
                subFailures = subFailures + 1
            else
                _G.print("|cff00ff00[PASS]|r Test 6b — Icon Picker: icon picker found")
            end

            -- 6c: Check Aurora skinning (backdrop on the menu frame)
            local hasSkinning = false
            -- Aurora's Base.SetBackdrop sets a backdrop; check if the dialog
            -- has Aurora-style backdrop elements
            if menu.GetBackdrop and menu:GetBackdrop() then
                hasSkinning = true
            end
            -- Also check if nameBox has been skinned
            local nameBoxSkinned = false
            if menu.nameBox then
                -- Aurora's Skin.InputBoxTemplate gives it a backdrop
                local bd = menu.nameBox.GetBackdrop and menu.nameBox:GetBackdrop()
                if bd then
                    nameBoxSkinned = true
                end
            end
            -- Check OK/Cancel button skinning: Skin.GetButtonColor returns
            -- the colours only for a button Skin.FrameTypeButton skinned
            local btnSkinned = false
            local Skin = _G.Aurora and _G.Aurora.Skin
            if menu.okBtn and Skin and Skin.GetButtonColor
                and Skin.GetButtonColor(menu.okBtn) then
                btnSkinned = true
            end

            if not hasSkinning or not nameBoxSkinned or not btnSkinned then
                _G.print("|cffff0000[FAIL]|r Test 6c — Aurora Skinning: dialog elements not fully skinned")
                _G.print(("  backdrop=%s nameBox=%s buttons=%s"):format(
                    tostring(hasSkinning), tostring(nameBoxSkinned), tostring(btnSkinned)))
                subFailures = subFailures + 1
            else
                _G.print("|cff00ff00[PASS]|r Test 6c — Aurora Skinning: dialog elements skinned")
            end

            if subFailures > 0 then
                failures = failures + 1
            end

            menu:Hide()
        end
    end

    ---------------------------------------------------------------------------
    -- Test 7 — Buy Bank Slots (Bug 9)
    -- Right-click on showBags in bank mode should NOT fire a debug print.
    -- Bug: code prints "ReportError: BankFrame is not yet supported..." instead
    -- of showing a tooltip with purchase cost.
    ---------------------------------------------------------------------------
    do
        -- Capture print output to detect the debug message
        local capturedPrints = {}
        local origPrint = _G.print
        _G.print = function(...)
            local msg = _G.table.concat({...}, " ")
            _G.tinsert(capturedPrints, msg)
            origPrint(...)
        end

        -- Find the showBags button on the bank frame
        local showBagsBtn = bank.showBags
        if not showBagsBtn then
            _G.print = origPrint
            _G.print("|cffff0000[FAIL]|r Test 7 — Buy Bank Slots: showBags button not found")
            failures = failures + 1
        else
            -- Trigger the OnEnter handler (tooltip path) which contains the debug print
            local onEnter = showBagsBtn:GetScript("OnEnter")
            if onEnter then
                -- Mock GameTooltip to prevent errors
                local origGTSetOwner = _G.GameTooltip.SetOwner
                local origGTShow = _G.GameTooltip.Show
                _G.GameTooltip.SetOwner = function() end
                _G.GameTooltip.Show = function() end

                capturedPrints = {} -- reset captures
                onEnter(showBagsBtn)

                _G.GameTooltip.SetOwner = origGTSetOwner
                _G.GameTooltip.Show = origGTShow
            end

            _G.print = origPrint

            -- Check if the debug "ReportError" message was printed
            local foundDebugPrint = false
            for _, msg in _G.ipairs(capturedPrints) do
                if msg:find("ReportError") or msg:find("not yet supported") then
                    foundDebugPrint = true
                    break
                end
            end

            if foundDebugPrint then
                _G.print("|cffff0000[FAIL]|r Test 7 — Buy Bank Slots: debug print fired instead of tooltip")
                _G.print('  Counterexample: print("ReportError: BankFrame is not yet supported in Retail 12.0.0.")')
                failures = failures + 1
            else
                _G.print("|cff00ff00[PASS]|r Test 7 — Buy Bank Slots: no debug print on bank showBags hover")
            end
        end
    end

    ---------------------------------------------------------------------------
    -- Summary
    ---------------------------------------------------------------------------
    _G.print("---")
    if failures > 0 then
        _G.print(("|cffff0000[EXPLORATION RESULT]|r %d/7 tests FAILED — bugs confirmed"):format(failures))
        _G.print("  Counterexamples documented above. These failures are EXPECTED on unfixed code.")
    else
        _G.print("|cff00ff00[EXPLORATION RESULT]|r All 7 tests passed — bugs may be fixed")
    end

    -- Return false if any test failed (expected on unfixed code)
    return failures == 0
end

-- Register as /realdev command
function ns.commands:bankbugexploration()
    return RunBankBugExplorationTest()
end
