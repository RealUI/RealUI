local _, private = ...

-- Lua Globals --
-- luacheck: globals tinsert next wipe ipairs sort

-- Libs --
local fa = _G.LibStub("LibIconFonts-1.0"):GetIconFont("FontAwesome-4.7")
fa.path = _G.LibStub("LibSharedMedia-3.0"):Fetch("font", "Font Awesome")

local Aurora = _G.Aurora
local Base = Aurora.Base
local Skin = Aurora.Skin
local Color = Aurora.Color

-- RealUI --
local RealUI = _G.RealUI
local Inventory = private.Inventory
local L = RealUI.L

local BagMixin do
    local HEADER_SPACE = 20
    local BAG_MARGIN = 5

    local SLOT_SPACING = 3
    local SLOTS_PER_ROW = 6

    local InventoryType = _G.Enum.InventoryType
    local invTypes = {
        [InventoryType.IndexHeadType] = 1,
        [InventoryType.IndexNeckType] = 2,
        [InventoryType.IndexShoulderType] = 3,
        [InventoryType.IndexCloakType] = 4,
        [InventoryType.IndexChestType] = 5,
        [InventoryType.IndexRobeType] = 5, -- Holiday chest
        [InventoryType.IndexBodyType] = 6, -- Shirt
        [InventoryType.IndexTabardType] = 7,
        [InventoryType.IndexWristType] = 8,
        [InventoryType.IndexHandType] = 9,
        [InventoryType.IndexWaistType] = 10,
        [InventoryType.IndexLegsType] = 11,
        [InventoryType.IndexFeetType] = 12,
        [InventoryType.IndexFingerType] = 13,
        [InventoryType.IndexTrinketType] = 14,

        [InventoryType.Index2HweaponType] = 15,
        [InventoryType.IndexRangedType] = 16, -- Bows
        [InventoryType.IndexRangedrightType] = 16, -- Wands, Guns, and Crossbows

        [InventoryType.IndexWeaponType] = 17, -- One-Hand
        [InventoryType.IndexWeaponmainhandType] = 18,
        [InventoryType.IndexWeaponoffhandType] = 19,
        [InventoryType.IndexShieldType] = 20,

        [InventoryType.IndexHoldableType] = 21,
        [InventoryType.IndexRelicType] = 21,

        [InventoryType.IndexAmmoType] = 22,
        [InventoryType.IndexThrownType] = 22,

        [InventoryType.IndexBagType] = 25,
        [InventoryType.IndexQuiverType] = 25,
        [InventoryType.IndexProfessionToolType] = 25,
        [InventoryType.IndexProfessionGearType] = 25,

        [InventoryType.IndexEquipablespellOffensiveType] = 30,
        [InventoryType.IndexEquipablespellUtilityType] = 30,
        [InventoryType.IndexEquipablespellDefensiveType] = 30,
        [InventoryType.IndexEquipablespellWeaponType] = 30,
        [InventoryType.IndexNonEquipType] = 30,
    }
    local function SortSlots(a, b)
        local qualityA = a.item:GetItemQuality()
        local qualityB = b.item:GetItemQuality()
        if qualityA ~= qualityB then
            if qualityA and qualityB then
                return qualityA > qualityB
            elseif (qualityA == nil) or (qualityB == nil) then
                return not not qualityA
            else
                return false
            end
        end


        local invTypeA = a.item:GetInventoryType()
        local invTypeB = b.item:GetInventoryType()
        if invTypes[invTypeA] ~= invTypes[invTypeB] then
            return invTypes[invTypeA] < invTypes[invTypeB]
        end


        local ilvlA = a.item:GetCurrentItemLevel()
        local ilvlB = b.item:GetCurrentItemLevel()
        if ilvlA ~= ilvlB then
            return ilvlA > ilvlB
        end


        local nameA = a.item:GetItemName()
        local nameB = b.item:GetItemName()
        if nameA ~= nameB then
            return nameA < nameB
        end


        local stackA = _G.C_Item.GetStackCount(a.location)
        local stackB = _G.C_Item.GetStackCount(b.location)
        if stackA ~= stackB then
            return stackA > stackB
        end
    end

    -- The height a bag may reach before the next one starts a new column.
    local function GetMaxHeight()
        local _, screenHeight, _, scaledHeight = RealUI.GetInterfaceSize()
        return (scaledHeight or screenHeight) * Inventory.db.global.maxHeight
    end

    BagMixin = {}
    -- B367: the bank shows every tab at once, so one of its bags can hold
    -- hundreds of items. A bank bag that would be taller than the column
    -- height adds slots per row instead; the bags keep six.
    function BagMixin:GetSlotsPerRow(numSlots)
        local bagType = self.bagType or (self.parent and self.parent.bagType)
        if bagType ~= "bank" or numSlots <= 0 then
            return SLOTS_PER_ROW
        end
        local slotSize = self.dropTarget and self.dropTarget:GetWidth() or 37
        local room = GetMaxHeight() - self.marginTop - self.marginBottom + SLOT_SPACING
        local maxRows = _G.floor(room / (slotSize + SLOT_SPACING))
        if maxRows < 1 then
            return SLOTS_PER_ROW
        end
        return _G.max(SLOTS_PER_ROW, _G.ceil(numSlots / maxRows))
    end
    function BagMixin:Init()
        Skin.FrameTypeFrame(self)
        self:EnableMouse(true)
        self.slots = {}

        self.marginTop = HEADER_SPACE
        self.marginBottom = BAG_MARGIN
        self.marginSide = BAG_MARGIN
    end
    function BagMixin:ArrangeSlots()
        Inventory:debug("BagMixin:ArrangeSlots", self.bagType or self.filter.tag)
        local perRow = self.slotsPerRow or SLOTS_PER_ROW
        local numSlots, numRows = 0, 0
        local previousButton, cornerButton
        local slotSize = 0
        for _, slot in ipairs(self.slots) do
            numSlots = numSlots + 1
            slot:ClearAllPoints() -- The template has anchors
            if not previousButton then
                slot:SetPoint("TOPLEFT", self, self.marginSide, -self.marginTop)
                previousButton = slot
                cornerButton = slot

                slotSize = slot:GetWidth()
                numRows = numRows + 1
            else
                if numSlots % perRow == 1 or perRow == 1 then -- new row
                    slot:SetPoint("TOPLEFT", cornerButton, "BOTTOMLEFT", 0, -SLOT_SPACING)
                    cornerButton = slot

                    numRows = numRows + 1
                else
                    slot:SetPoint("TOPLEFT", previousButton, "TOPRIGHT", SLOT_SPACING, 0)
                end

                previousButton = slot
            end
        end

        local gapOffsetH = SLOT_SPACING * (perRow - 1)
        local gapOffsetV = SLOT_SPACING * (numRows - 1)
        return (slotSize * perRow) + gapOffsetH, (slotSize * numRows) + gapOffsetV
    end
    function BagMixin:UpdateSize(columnHeight, columnBase, prevBag)
        Inventory:debug("BagMixin:UpdateSize", self.bagType or self.filter.tag)
        -- A repeat layout (LayOutLateSlot) finds the drop target from the last
        -- one in the list; it has no item to sort by.
        if self.isPrimary then
            _G.tDeleteItem(self.slots, self.dropTarget)
        end
        sort(self.slots, SortSlots)

        if self.isPrimary then
            -- For the bank frame, position the dropTarget explicitly after the
            -- slot grid rather than treating it as a regular slot.  This avoids
            -- inconsistent placement that depends on the number of items in the
            -- active tab.  Inventory bags continue to use the old behaviour.
            if self.bagType ~= "bank" then
                tinsert(self.slots, self.dropTarget)
            end
        end

        -- The bank's own bag counts its drop target, which takes the next spot.
        local extra = (self.isPrimary and self.bagType == "bank") and 1 or 0
        self.slotsPerRow = self:GetSlotsPerRow(#self.slots + extra)
        local perRow = self.slotsPerRow

        local slotWidth, slotHeight = self:ArrangeSlots()

        -- Bank: anchor the free-slot counter below the last row of slots so it
        -- stays in a predictable position regardless of item count.
        if self.isPrimary and self.bagType == "bank" then
            self.dropTarget:ClearAllPoints()
            local numSlots = #self.slots
            if numSlots > 0 then
                local lastSlot = self.slots[numSlots]
                -- Place it right after the last slot in the grid row
                if numSlots % perRow == 0 then
                    -- Last row is full — start a new row
                    -- Find the first slot of the last row to use as corner
                    local cornerSlot = self.slots[numSlots - perRow + 1]
                    self.dropTarget:SetPoint("TOPLEFT", cornerSlot, "BOTTOMLEFT", 0, -SLOT_SPACING)
                else
                    self.dropTarget:SetPoint("TOPLEFT", lastSlot, "TOPRIGHT", SLOT_SPACING, 0)
                end
            else
                -- No items at all — place at the top-left of the frame
                self.dropTarget:SetPoint("TOPLEFT", self, self.marginSide, -self.marginTop)
            end
            self.dropTarget:Show()

            -- Recalculate frame height to account for the dropTarget row
            local dropRow = math.ceil((numSlots + 1) / perRow)
            local totalRows = math.max(dropRow, 1)
            local slotSize = self.dropTarget:GetWidth()
            local gapOffsetH = SLOT_SPACING * (perRow - 1)
            local gapOffsetV = SLOT_SPACING * (totalRows - 1)
            slotWidth = (slotSize * perRow) + gapOffsetH
            slotHeight = (slotSize * totalRows) + gapOffsetV
        end
        self:SetSize(slotWidth + (self.marginSide * 2), slotHeight + (self.marginTop + self.marginBottom))

        local maxHeight = GetMaxHeight()
        local height = self:GetHeight()

        local newColumnHeight = columnHeight + height + 5

        if self.isPrimary then
            if self.debugTexture and self.bagType == "main" then
                self.debugTexture:SetPoint("BOTTOMRIGHT", 50, maxHeight)
            end

            return newColumnHeight, self, self
        else
            local parent = self.parent
            self:ClearAllPoints() --Fix bags overlapping sometimes

            if newColumnHeight >= maxHeight then
                if parent.bagType == "main" then
                    self:SetPoint("BOTTOMRIGHT", columnBase, "BOTTOMLEFT", -5, 0)
                else
                    self:SetPoint("TOPLEFT", columnBase, "TOPRIGHT", 5, 0)
                end

                columnHeight, columnBase = height, self
            else
                if parent.bagType == "main" then
                    self:SetPoint("BOTTOMRIGHT", prevBag, "TOPRIGHT", 0, 5)
                else
                    self:SetPoint("TOPLEFT", prevBag, "BOTTOMLEFT", 0, -5)
                end

                columnHeight = newColumnHeight
            end

            return columnHeight, columnBase, self
        end
    end
end

local FilterBagMixin = _G.CreateFromMixins(BagMixin)
function FilterBagMixin:Update()
    -- body
end

-- local bagCost = _G.CreateAtlasMarkup("NPE_RightClick", 20, 20, 0, -2) .. _G.COSTS_LABEL .. " "
local BasicEvents = {
    "BAG_UPDATE",
    "BAG_UPDATE_COOLDOWN",
    "BAG_CLOSED",
    "BAG_UPDATE_DELAYED",
    "BANK_BAG_SLOT_FLAGS_UPDATED",
    "PLAYERBANKSLOTS_CHANGED",
    "UNIT_INVENTORY_CHANGED",
    "INVENTORY_SEARCH_UPDATE",
    "ITEM_LOCK_CHANGED",
    "BAG_CONTAINER_UPDATE",
}

local MainBagMixin = _G.CreateFromMixins(_G.ContinuableContainer, BagMixin)
function MainBagMixin:Init()
    BagMixin.Init(self)
    self.time = _G.GetTime()

    RealUI.MakeFrameDraggable(self)
    self:SetToplevel(true)
    self.isPrimary = true

    local debugTexture
    if RealUI.isDev then
        debugTexture = self:CreateTexture("InventoryMaxHeightDebug", "OVERLAY")
        debugTexture:SetSize(300, 2)
        debugTexture:SetColorTexture(1, 1, 1, 0.8)
        self.debugTexture = debugTexture
    end

    self:SetScript("OnEvent", self.OnEvent)
    self:SetScript("OnShow", self.OnShow)
    self:SetScript("OnHide", self.OnHide)
end
function MainBagMixin:Update()
    if self:AreAnyLoadsOutstanding() then return end
    -- Until this update's layout runs, an item joining a bag is not late.
    self.laidOut = false

    wipe(self.slots)
    for tag, bag in next, self.bags do
        bag:Hide()
        wipe(bag.slots)
    end

    private.UpdateEquipSetItems()
    for k, bagID in self:IterateBagIDs() do
        private.UpdateSlots(bagID)
    end
    -- B312: the keyring is read with the main bag but kept out of bagIDs, so
    -- it gets no bag button, adds no free slots and never takes a new item
    -- (GetFirstFreeSlot). Its slots go to the "keys" filter.
    if self.bagType == "main" then
        local keyring = private.GetKeyringBagID()
        if keyring then
            private.UpdateSlots(keyring)
        elseif private.KEYRING then
            -- B354: closed. Its slots have no bag button to hide with, so
            -- hide the ones an earlier pass showed.
            local index = private.GetSlotTypeForBag(private.KEYRING).byLocation[private.KEYRING]
            if index then
                for _, slot in next, index do
                    slot:Hide()
                end
            end
        end
        if self.keyringButton then
            self.keyringButton:SetShown(private.HasKeyring())
        end
    end

    self.dropTarget.count:SetText(self:GetNumFreeSlots())
    self:ContinueOnLoad(function()
        self.laidOut = true
        self:UpdateSlots()
    end)
end
-- An item that was not cached when the frame updated joins the wait only once
-- it loads, so it can arrive after the layout ran: shown, in its bag's list,
-- but placed nowhere (the off-grid icons in the owner's bank screenshot,
-- 2026-12-09). Lay the frame out again on the next frame, once for a batch.
function MainBagMixin:LayOutLateSlot()
    if not self.laidOut or self.relayoutPending then return end
    self.relayoutPending = true
    _G.C_Timer.After(0, function()
        self.relayoutPending = false
        if self.laidOut and self:IsShown() then
            self:UpdateSlots()
        end
    end)
end
function MainBagMixin:UpdateSlots()
    Inventory:debug("MainBagMixin:UpdateSlots", self.bagType or self.filter.tag)
    local columnHeight, columnBase, prevBag = 0, "main"
    columnHeight, columnBase, prevBag = self:UpdateSize(columnHeight, columnBase)

    local numSkipped = 0
    for i, filter in Inventory:IndexedFilters() do
        local bag = self.bags[filter.tag]
        if bag then
            if #bag.slots <= 0 then
                numSkipped = numSkipped + 1
            else
                columnHeight, columnBase, prevBag = bag:UpdateSize(columnHeight, columnBase, prevBag)
                bag:Show()
                numSkipped = 0
            end
        end
    end
end
-- A bag that takes any item: bag family 0 (B367: or none reported).
local function IsGeneralBag(bagID)
    local _, bagFamily = _G.C_Container.GetContainerNumFreeSlots(bagID)
    return not bagFamily or bagFamily == 0
end
function MainBagMixin:GetNumFreeSlots()
    local totalFree = 0
    for k, bagID in self:IterateBagIDs() do
        if IsGeneralBag(bagID) then
            totalFree = totalFree + (_G.C_Container.GetContainerNumFreeSlots(bagID) or 0)
        end
    end

    return totalFree
end
-- B367: general bags first, so the drop target does not aim an item at a
-- profession or other special bag it may not fit; special bags after.
function MainBagMixin:GetFirstFreeSlot()
    for pass = 1, 2 do
        for k, bagID in self:IterateBagIDs() do
            if IsGeneralBag(bagID) == (pass == 1) then
                local slotIndex = private.GetFirstFreeSlot(bagID)
                if slotIndex then
                    return bagID, slotIndex
                end
            end
        end
    end

    return false
end
function MainBagMixin:HasBagID(bagID)
    for k, id in self:IterateBagIDs() do
        if id == bagID then
            return true
        end
    end
    return false
end
function MainBagMixin:IterateBagIDs()
    return ipairs(self.bagIDs)
end

function MainBagMixin:OnEvent(event, ...)
    if event == "ITEM_LOCK_CHANGED" then
        local bagID, slotIndex = ...
        if bagID and slotIndex then
            local slot = private.GetSlot(bagID, slotIndex)
            if slot then
                _G.SetItemButtonDesaturated(slot, slot.item:IsItemLocked())
            end
        end
    elseif event == "BAG_UPDATE_COOLDOWN" then
        -- B379: the unsorted items sit in the frame's own slots, not in a
        -- filter bag; the bags' drop target is among them, hence the guard.
        for _, slot in ipairs(self.slots) do
            if slot.UpdateCooldown then slot:UpdateCooldown() end
        end
        for tag, bag in next, self.bags do
            for _, slot in ipairs(bag.slots) do
                slot:UpdateCooldown()
            end
        end
    elseif event == "INVENTORY_SEARCH_UPDATE" then
        -- B379: the unsorted items too (see BAG_UPDATE_COOLDOWN above).
        for _, slot in ipairs(self.slots) do
            if slot.UpdateItemContext then slot:UpdateItemContext() end
        end
        for tag, bag in next, self.bags do
            for _, slot in ipairs(bag.slots) do
                slot:UpdateItemContext()
            end
        end
    else
        local now = _G.debugprofilestop()
        if (now - self.time) > 1000 or event == "BAG_UPDATE_DELAYED" then
            self.time = now
            self:Update()
        end
    end
end
function MainBagMixin:OnShow()
    _G.FrameUtil.RegisterFrameForEvents(self, BasicEvents)
    _G.FrameUtil.RegisterFrameForEvents(self, self.events)
    self:Update()
end
function MainBagMixin:OnHide()
    _G.FrameUtil.UnregisterFrameForEvents(self, BasicEvents)
    _G.FrameUtil.UnregisterFrameForEvents(self, self.events)
    self:Cancel()

    if self.showBags then
        self.showBags:ToggleBags(false)
    end
end


local InventoryBagMixin = _G.CreateFromMixins(MainBagMixin)
function InventoryBagMixin:Init()
    MainBagMixin.Init(self)
    self.events = {
        "UNIT_INVENTORY_CHANGED",
        "PLAYER_SPECIALIZATION_CHANGED",
    }

    self.new = {}
    self:SetDefaultPoint()
    self:RegisterEvent("QUEST_ACCEPTED")
    self:RegisterEvent("UNIT_QUEST_LOG_CHANGED")
    self:RegisterEvent("BAG_NEW_ITEMS_UPDATED")
end
-- B212: also the target of Inventory:ResetPositions.
function InventoryBagMixin:SetDefaultPoint()
    self:ClearAllPoints()
    -- B62: TOPLEFT 100,-100 sat on top of RealUI's minimap. Bottom-right is
    -- where the 3.x bags lived and keeps the default clear of the minimap,
    -- HuD and Infobar; the offset clears the Infobar strip.
    self:SetPoint("BOTTOMRIGHT", _G.UIParent, "BOTTOMRIGHT", -50, 100)
    self:SetUserPlaced(false)
end
function InventoryBagMixin:OnShow()
    MainBagMixin.OnShow(self)
    _G.PlaySound(_G.SOUNDKIT.IG_BACKPACK_OPEN)
end
function InventoryBagMixin:OnHide()
    MainBagMixin.OnHide(self)
    _G.PlaySound(_G.SOUNDKIT.IG_BACKPACK_CLOSE)
end

local BankBagMixin = _G.CreateFromMixins(MainBagMixin)

function BankBagMixin:Init()
    MainBagMixin.Init(self)
    self.events = {
        "BANK_TABS_CHANGED",
        "BANK_TAB_SETTINGS_UPDATED",
        "PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED", -- Account bank
        "ACCOUNT_MONEY",
        "PLAYER_MONEY",
    }

    self:SetDefaultPoint()
end
-- B212: also the target of Inventory:ResetPositions.
function BankBagMixin:SetDefaultPoint()
    self:ClearAllPoints()
    self:SetUserPlaced(false)
    -- Position the bank frame to the right of center, vertically centered.
    -- Using CENTER anchor on UIParent gives a predictable position that works
    -- across resolutions and UI scales.
    self:SetPoint("CENTER", _G.UIParent, "CENTER", 200, 0)
end
function BankBagMixin:OnShow()
    MainBagMixin.OnShow(self)
    _G.PlaySound(_G.SOUNDKIT.IG_MAINMENU_OPEN)

    if self.bankTypeSwitcher then
        self.bankTypeSwitcher:Refresh()
    end

    -- Deferred re-fetch: server may not have sent custom tab names/icons yet
    -- on initial bank open. Re-refresh the sidebar after a short delay to pick
    -- up freshly arrived C_Bank data, then force an Update so items display.
    if self.tabSidebar and self.activeBankType then
        _G.C_Timer.After(0.5, function()
            if self:IsShown() and self.activeBankType then
                -- Force item display in case the initial Update() ran before
                -- the tab data or ContinuableContainer resolved.
                self:RefreshTabs(true)

                -- Re-apply deposit button visibility for the active bank type
                -- in case the initial SetBankType ran before the UI was fully
                -- laid out (anchor chain not yet resolved on first open).
                if self.deposit then
                    local config = private.bankTypeConfig[self.activeBankType]
                    if config and config.supportsAutoDeposit then
                        self.deposit:Show()
                    else
                        self.deposit:Hide()
                    end
                end
            end
        end)
    end
end
function BankBagMixin:OnHide()
    MainBagMixin.OnHide(self)
    _G.PlaySound(_G.SOUNDKIT.IG_MAINMENU_CLOSE)
    _G.C_Bank.CloseBankFrame()
end
function BankBagMixin:SetBankType(bankType)
    Inventory:debug("BankBagMixin:SetBankType", bankType)
    self.activeBankType = bankType

    -- Toggle auto-deposit button: visible only for Warband Bank
    if self.deposit then
        local config = private.bankTypeConfig[bankType]
        if config and config.supportsAutoDeposit then
            self.deposit:Show()
        else
            self.deposit:Hide()
        end
    end

    -- Toggle withdraw/deposit money buttons based on money transfer support
    if self.withdrawButton and self.depositButton then
        if _G.C_Bank.DoesBankTypeSupportMoneyTransfer(bankType) then
            self.withdrawButton:Show()
            self.depositButton:Show()
        else
            self.withdrawButton:Hide()
            self.depositButton:Hide()
        end
    end
    self:UpdateMoneyButtonLockState()

    -- Update money frame balance for active bank type
    if self.moneyFrame then
        if bankType == _G.Enum.BankType.Account then
            _G.MoneyFrame_SetType(self.moneyFrame, "ACCOUNT")
        else
            _G.MoneyFrame_SetType(self.moneyFrame, "PLAYER")
        end
        _G.MoneyFrame_UpdateMoney(self.moneyFrame)
    end

    -- B367: the other bank type's items leave the frame; then every purchased
    -- tab of this one is read. A tab toggled on belonged to the other type.
    private.SetBankSoloTab(nil)
    private.ReleaseAllBankSlots()
    wipe(self.bagIDs)
    self:RefreshTabs(true)
end
-- B367: the bank is one bag. bagIDs holds every purchased tab of the bank type
-- on show, and the items sort through the filters as the bags' do. Returns
-- whether the tab list changed.
function BankBagMixin:UpdateTabs()
    local tabs = self.activeBankType and _G.C_Bank.FetchPurchasedBankTabData(self.activeBankType) or {}
    local changed = #tabs ~= #self.bagIDs
    if not changed then
        for i, tabData in ipairs(tabs) do
            if self.bagIDs[i] ~= tabData.ID then
                changed = true
                break
            end
        end
    end
    if changed then
        wipe(self.bagIDs)
        for _, tabData in ipairs(tabs) do
            tinsert(self.bagIDs, tabData.ID)
        end
    end
    return changed
end
-- Redraws the tab buttons and reads the tabs again; `force` updates the items
-- even when the tab list is the same.
function BankBagMixin:RefreshTabs(force)
    if self.tabSidebar then
        self.tabSidebar:Refresh(self.activeBankType)
    end
    if self:UpdateTabs() or force then
        self:Update()
    end
end
function BankBagMixin:GetActiveBankType()
    return self.activeBankType
end
function BankBagMixin:UpdateMoneyButtonLockState()
    if not self.withdrawButton or not self.depositButton then return end
    if not self.activeBankType then return end

    local lockedReason = _G.C_Bank.FetchBankLockedReason(self.activeBankType)
    local isLocked = (lockedReason ~= nil)

    self.withdrawButton:SetEnabled(not isLocked)
    self.depositButton:SetEnabled(not isLocked)

    -- Dim the icons when disabled
    if self.withdrawButton.icon then
        if isLocked then
            self.withdrawButton.icon:SetTextColor(0.5, 0.5, 0.5)
        else
            self.withdrawButton.icon:SetTextColor(Color.white:GetRGB())
        end
    end
    if self.depositButton.icon then
        if isLocked then
            self.depositButton.icon:SetTextColor(0.5, 0.5, 0.5)
        else
            self.depositButton.icon:SetTextColor(Color.white:GetRGB())
        end
    end
end
function BankBagMixin:OnEvent(event, ...)
    if event == "BAG_UPDATE" then
        local containerID = ...
        if not self:HasBagID(containerID) then
            return
        end
    elseif event == "BANK_TABS_CHANGED" then
        if self.activeBankType then
            self:RefreshTabs()
        end
        return
    elseif event == "BANK_TAB_SETTINGS_UPDATED" then
        local bankType = ...
        if bankType == self.activeBankType and self.tabSidebar then
            self.tabSidebar:Refresh(self.activeBankType)
        end
        return
    elseif event == "PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED" then
        if self.activeBankType == _G.Enum.BankType.Account then
            self:Update()
        end
        return
    elseif event == "ACCOUNT_MONEY" then
        if self.activeBankType == _G.Enum.BankType.Account and self.moneyFrame then
            _G.MoneyFrame_UpdateMoney(self.moneyFrame)
            self:UpdateMoneyButtonLockState()
        end
        return
    elseif event == "PLAYER_MONEY" then
        if self.activeBankType == _G.Enum.BankType.Character and self.moneyFrame then
            _G.MoneyFrame_UpdateMoney(self.moneyFrame)
            self:UpdateMoneyButtonLockState()
        end
        return
    elseif (event == "PLAYERBANKSLOTS_CHANGED" or event == "BAG_CONTAINER_UPDATE")
        and RealUI.isForever and self.tabSidebar and self.activeBankType then
        -- A bank bag moved in or out of a Forever bag tab: redraw its icon.
        -- The update below reads its slots.
        self.tabSidebar:Refresh(self.activeBankType)
        self:UpdateTabs()
    end

    -- Delegate to parent for all other events and for matching BAG_UPDATE
    MainBagMixin.OnEvent(self, event, ...)
end

-- Deposit filter flags for bank tab settings
local depositFilterFlags = {
    { flag = _G.Enum.BagSlotFlags.ClassEquipment, label = _G.BAG_FILTER_EQUIPMENT },
    { flag = _G.Enum.BagSlotFlags.ClassConsumables, label = _G.BAG_FILTER_CONSUMABLES },
    { flag = _G.Enum.BagSlotFlags.ClassProfessionGoods, label = _G.BAG_FILTER_PROFESSION_GOODS },
    { flag = _G.Enum.BagSlotFlags.ClassJunk, label = _G.BAG_FILTER_JUNK },
    { flag = _G.Enum.BagSlotFlags.ClassQuestItems, label = _G.BAG_FILTER_QUEST_ITEMS },
    { flag = _G.Enum.BagSlotFlags.ClassReagents, label = _G.BAG_FILTER_REAGENTS },
}

-- B367: the icon picker offers every icon the macro and bank tab pickers do
-- (the same four lists Blizzard's IconDataProvider reads), in a grid that
-- scrolls by mouse wheel or its bar. The list is built when the picker opens,
-- in RealUI's own table, and dropped when it closes.
local QUESTION_MARK_ICON = 134400
local function GetIconTexture(icon)
    if _G.type(icon) == "string" and not _G.tonumber(icon) then
        return [[Interface\Icons\]] .. icon
    end
    return _G.tonumber(icon) or icon
end
local function BuildIconList()
    local icons = { QUESTION_MARK_ICON }
    _G.GetLooseMacroIcons(icons)
    _G.GetLooseMacroItemIcons(icons)
    _G.GetMacroIcons(icons)
    _G.GetMacroItemIcons(icons)
    return icons
end

local ICON_COLS, ICON_ROWS = 8, 6
local ICON_SIZE, ICON_PADDING, ICON_BAR = 32, 4, 12
local function CreateIconPickerPopup(menu)
    local popup = _G.CreateFrame("Frame", "$parentIconPicker", menu, "BackdropTemplate")
    local gridW = ICON_COLS * (ICON_SIZE + ICON_PADDING) + ICON_PADDING
    local gridH = ICON_ROWS * (ICON_SIZE + ICON_PADDING) + ICON_PADDING
    popup:SetSize(gridW + ICON_BAR + ICON_PADDING, gridH)
    popup:SetPoint("TOP", menu, "BOTTOM", 0, -4)
    popup:SetFrameStrata("DIALOG")
    popup:SetToplevel(true)
    popup:EnableMouse(true)
    popup:EnableMouseWheel(true)
    Skin.FrameTypeFrame(popup)  -- same opacity as the bags

    local bar = _G.CreateFrame("Slider", nil, popup)
    bar:SetOrientation("VERTICAL")
    bar:SetPoint("TOPRIGHT", -ICON_PADDING, -ICON_PADDING)
    bar:SetPoint("BOTTOMRIGHT", -ICON_PADDING, ICON_PADDING)
    bar:SetWidth(ICON_BAR)
    bar:SetValueStep(1)
    bar:SetObeyStepOnDrag(true)
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints()
    track:SetColorTexture(0, 0, 0, 0.5)
    local thumb = bar:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(ICON_BAR, 24)
    thumb:SetColorTexture(Color.highlight:GetRGB())
    bar:SetThumbTexture(thumb)
    popup.bar = bar

    popup.buttons = {}
    for i = 1, ICON_COLS * ICON_ROWS do
        local row = _G.floor((i - 1) / ICON_COLS)
        local col = (i - 1) % ICON_COLS
        local btn = _G.CreateFrame("Button", nil, popup)
        btn:SetSize(ICON_SIZE, ICON_SIZE)
        btn:SetPoint("TOPLEFT", ICON_PADDING + col * (ICON_SIZE + ICON_PADDING), -(ICON_PADDING + row * (ICON_SIZE + ICON_PADDING)))

        local tex = btn:CreateTexture(nil, "ARTWORK")
        tex:SetAllPoints()
        btn.icon = tex

        -- The current icon: a highlight frame behind it.
        local selected = btn:CreateTexture(nil, "BACKGROUND")
        selected:SetPoint("TOPLEFT", -2, 2)
        selected:SetPoint("BOTTOMRIGHT", 2, -2)
        selected:SetColorTexture(Color.highlight:GetRGB())
        btn.selected = selected

        local highlight = btn:CreateTexture(nil, "HIGHLIGHT")
        highlight:SetAllPoints()
        highlight:SetColorTexture(1, 1, 1, 0.3)

        btn:SetScript("OnClick", function(b)
            menu.selectedIcon = b.iconValue
            menu.iconDisplay:SetTexture(GetIconTexture(b.iconValue))
            popup:Hide()
        end)

        popup.buttons[i] = btn
    end

    function popup:ShowRow(firstRow)
        local icons = self.icons or {}
        for i, btn in ipairs(self.buttons) do
            local icon = icons[firstRow * ICON_COLS + i]
            if icon then
                btn.iconValue = icon
                btn.icon:SetTexture(GetIconTexture(icon))
                btn.selected:SetShown(GetIconTexture(icon) == GetIconTexture(menu.selectedIcon))
                btn:Show()
            else
                btn:Hide()
            end
        end
    end
    bar:SetScript("OnValueChanged", function(_, value)
        popup:ShowRow(_G.floor(value + 0.5))
    end)
    popup:SetScript("OnMouseWheel", function(_, delta)
        bar:SetValue(bar:GetValue() - delta)
    end)
    popup:SetScript("OnShow", function(self)
        self.icons = BuildIconList()
        local numRows = _G.ceil(#self.icons / ICON_COLS)
        bar:SetMinMaxValues(0, _G.max(0, numRows - ICON_ROWS))
        bar:SetValue(0)
        self:ShowRow(0)
    end)
    popup:SetScript("OnHide", function(self)
        self.icons = nil
    end)

    popup:Hide()
    return popup
end

local function CreateTabSettingsMenu(bankFrame)
    local menu = _G.CreateFrame("Frame", "RealUIBankTabSettings", bankFrame, "BackdropTemplate")
    menu:SetSize(240, 300)
    menu:SetPoint("CENTER", _G.UIParent, "CENTER")
    menu:SetFrameStrata("DIALOG")
    menu:SetToplevel(true)
    menu:EnableMouse(true)
    RealUI.MakeFrameDraggable(menu) -- B367: the settings can be moved
    Skin.FrameTypeFrame(menu)  -- same opacity as the bags; Base.SetBackdrop alone was near see-through

    -- Title
    local title = menu:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    title:SetPoint("TOP", 0, -10)
    title:SetText(_G.BANK_TAB_SETTINGS or "Tab Settings")
    menu.title = title

    -- Icon picker button
    local iconBtn = _G.CreateFrame("Button", "$parentIconBtn", menu)
    iconBtn:SetSize(36, 36)
    iconBtn:SetPoint("TOPLEFT", 15, -32)

    local iconDisplay = iconBtn:CreateTexture(nil, "ARTWORK")
    iconDisplay:SetAllPoints()
    iconDisplay:SetTexture(QUESTION_MARK_ICON)
    menu.iconDisplay = iconDisplay

    local iconHighlight = iconBtn:CreateTexture(nil, "HIGHLIGHT")
    iconHighlight:SetAllPoints()
    iconHighlight:SetColorTexture(1, 1, 1, 0.2)

    iconBtn:SetScript("OnClick", function()
        if not menu.iconPicker then
            menu.iconPicker = CreateIconPickerPopup(menu)
        end
        if menu.iconPicker:IsShown() then
            menu.iconPicker:Hide()
        else
            menu.iconPicker:Show()
        end
    end)
    menu.iconBtn = iconBtn

    -- Tab name edit box
    local nameLabel = menu:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    nameLabel:SetPoint("LEFT", iconBtn, "RIGHT", 8, 8)
    nameLabel:SetText(_G.NAME or "Name")

    local nameBox = _G.CreateFrame("EditBox", "$parentNameBox", menu, "InputBoxTemplate")
    nameBox:SetSize(168, 20)
    nameBox:SetPoint("TOPLEFT", nameLabel, "BOTTOMLEFT", 0, -4)
    nameBox:SetAutoFocus(false)
    nameBox:SetMaxLetters(32)
    Skin.InputBoxTemplate(nameBox)
    menu.nameBox = nameBox

    -- Deposit filter checkboxes (Bug 6 fix: use plain label, not the format string)
    local filterLabel = menu:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    filterLabel:SetPoint("TOPLEFT", 15, -80)
    filterLabel:SetText("Deposit Filters")

    menu.checkboxes = {}
    local lastAnchor = filterLabel
    for i, info in ipairs(depositFilterFlags) do
        local cb = _G.CreateFrame("CheckButton", "$parentFilter" .. i, menu, "UICheckButtonTemplate")
        cb:SetSize(24, 24)
        cb:SetPoint("TOPLEFT", lastAnchor, "BOTTOMLEFT", i == 1 and -4 or 0, -2)
        cb.text = cb.text or cb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        if cb.text then
            cb.text:SetText(info.label)
        end
        -- Use the WoW 12+ Text property if available
        if cb.Text then
            cb.Text:SetText(info.label)
        end
        cb.settingFlag = info.flag
        Skin.UICheckButtonTemplate(cb)
        menu.checkboxes[i] = cb
        lastAnchor = cb
    end

    -- OK / Cancel buttons
    local okBtn = _G.CreateFrame("Button", "$parentOK", menu, "UIPanelButtonTemplate")
    okBtn:SetSize(80, 22)
    okBtn:SetPoint("BOTTOMRIGHT", menu, "BOTTOM", -5, 10)
    okBtn:SetText(_G.OKAY)
    Skin.UIPanelButtonTemplate(okBtn)
    menu.okBtn = okBtn

    local cancelBtn = _G.CreateFrame("Button", "$parentCancel", menu, "UIPanelButtonTemplate")
    cancelBtn:SetSize(80, 22)
    cancelBtn:SetPoint("BOTTOMLEFT", menu, "BOTTOM", 5, 10)
    cancelBtn:SetText(_G.CANCEL)
    Skin.UIPanelButtonTemplate(cancelBtn)
    menu.cancelBtn = cancelBtn

    cancelBtn:SetScript("OnClick", function()
        menu:Hide()
    end)

    okBtn:SetScript("OnClick", function()
        local tabData = menu.tabData
        if not tabData then
            menu:Hide()
            return
        end

        local bankType = tabData.bankType or bankFrame:GetActiveBankType()
        local tabID = tabData.ID
        local tabName = menu.nameBox:GetText() or ""
        local tabIcon = menu.selectedIcon or tabData.icon or QUESTION_MARK_ICON

        -- Collect deposit flags from checkboxes
        local depositFlags = 0
        for _, cb in ipairs(menu.checkboxes) do
            if cb.settingFlag and cb:GetChecked() then
                depositFlags = _G.bit.bor(depositFlags, cb.settingFlag)
            end
        end

        _G.C_Bank.UpdateBankTabSettings(bankType, tabID, tabName, tabIcon, depositFlags)
        _G.PlaySound(_G.SOUNDKIT.GS_TITLE_OPTION_OK)
        menu:Hide()
    end)

    menu:SetScript("OnShow", function()
        _G.PlaySound(_G.SOUNDKIT.IG_CHARACTER_INFO_TAB)
    end)
    menu:SetScript("OnHide", function()
        _G.PlaySound(_G.SOUNDKIT.IG_CHARACTER_INFO_TAB)
        if menu.iconPicker then
            menu.iconPicker:Hide()
        end
    end)

    menu:Hide()
    return menu
end

function BankBagMixin:OnTabSettingsRequested(tabID)
    if not self.activeBankType then return end

    -- Fetch current tab data
    local purchasedTabs = _G.C_Bank.FetchPurchasedBankTabData(self.activeBankType)
    if not purchasedTabs then return end

    local tabData
    for _, td in ipairs(purchasedTabs) do
        if td.ID == tabID then
            tabData = td
            break
        end
    end
    if not tabData then return end

    -- Lazily create the settings menu
    if not self.tabSettingsMenu then
        self.tabSettingsMenu = CreateTabSettingsMenu(self)
    end

    local menu = self.tabSettingsMenu
    tabData.bankType = self.activeBankType
    menu.tabData = tabData

    -- Populate name
    menu.nameBox:SetText(tabData.name or "")
    menu.nameBox:HighlightText()

    -- Populate icon picker with current tab icon
    local currentIcon = tabData.icon or QUESTION_MARK_ICON
    menu.selectedIcon = currentIcon
    menu.iconDisplay:SetTexture(GetIconTexture(currentIcon))

    -- Populate deposit filter checkboxes from tabData.depositFlags
    local currentFlags = tabData.depositFlags or 0
    for _, cb in ipairs(menu.checkboxes) do
        if cb.settingFlag then
            cb:SetChecked(_G.bit.band(currentFlags, cb.settingFlag) ~= 0)
        end
    end

    menu:Show()
end

-- B367: Blizzard's bank sorts with SortBank(bankType) on retail and Forever;
-- the older per-type calls stay as the fallback.
function private.SortBank(bankType)
    if _G.C_Container.SortBank then
        _G.C_Container.SortBank(bankType)
    elseif bankType == _G.Enum.BankType.Account then
        _G.C_Container.SortAccountBankBags()
    else
        _G.C_Container.SortBankBags()
    end
end

private.bankTypeConfig = {
    [_G.Enum.BankType.Character] = {
        tabRange = {
            _G.Enum.BagIndex.CharacterBankTab_1,
            _G.Enum.BagIndex.CharacterBankTab_2,
            _G.Enum.BagIndex.CharacterBankTab_3,
            _G.Enum.BagIndex.CharacterBankTab_4,
            _G.Enum.BagIndex.CharacterBankTab_5,
            _G.Enum.BagIndex.CharacterBankTab_6,
            _G.Enum.BagIndex.CharacterBankTab_7,
            _G.Enum.BagIndex.CharacterBankTab_8,
            _G.Enum.BagIndex.CharacterBankTab_9,
        },
        sortFunc = function() private.SortBank(_G.Enum.BankType.Character) end,
        supportsAutoDeposit = true,
    },
    [_G.Enum.BankType.Account] = {
        tabRange = {
            _G.Enum.BagIndex.AccountBankTab_1,
            _G.Enum.BagIndex.AccountBankTab_2,
            _G.Enum.BagIndex.AccountBankTab_3,
            _G.Enum.BagIndex.AccountBankTab_4,
            _G.Enum.BagIndex.AccountBankTab_5,
            _G.Enum.BagIndex.AccountBankTab_6,
            _G.Enum.BagIndex.AccountBankTab_7,
            _G.Enum.BagIndex.AccountBankTab_8,
            _G.Enum.BagIndex.AccountBankTab_9,
        },
        sortFunc = function() private.SortBank(_G.Enum.BankType.Account) end,
        supportsAutoDeposit = true,
    },
}

-- Static popup for bank sort confirmation (replaces Blizzard's BankCleanUpConfirmationPopup
-- which depends on BankPanelSystemMixin and the suppressed BankFrame)
_G.StaticPopupDialogs["REALUI_BANK_SORT_CONFIRM"] = {
    text = _G.BANK_CONFIRM_CLEANUP_PROMPT or "Are you sure you want to sort this bank tab?",
    button1 = _G.OKAY,
    button2 = _G.CANCEL,
    OnAccept = function(self, data)
        local config = data and private.bankTypeConfig[data.bankType]
        if config then
            _G.PlaySound(_G.SOUNDKIT.UI_BAG_SORTING_01)
            config.sortFunc()
        end
    end,
    hasItemFrame = false,
    timeout = 0,
    whileDead = false,
    hideOnEscape = true,
    preferredIndex = 3,
}

local TAB_BUTTON_SIZE = 37
local TAB_BUTTON_SPACING = 5

-- Forever's (Camelot) bank has no retail tabs: tab 1 is the bank itself and
-- every later tab is a bank bag, the item in slot N of the Characterbanktab
-- (or Accountbanktab) container, as Camelot/BankFrame.lua's bag buttons read
-- it. Returns that container and slot for a bag tab, nil for anything else.
local function GetBankBagSlot(bankType, tabID)
    if not RealUI.isForever then return end
    local BagIndex = _G.Enum.BagIndex
    local first, container
    if bankType == _G.Enum.BankType.Character then
        first, container = BagIndex.CharacterBankTab_1, BagIndex.Characterbanktab
    elseif bankType == _G.Enum.BankType.Account then
        first, container = BagIndex.AccountBankTab_1, BagIndex.Accountbanktab
    end
    if not (first and container) then return end
    local slot = tabID - first + 1
    if slot >= 2 then
        return container, slot
    end
end
local function GetTabIcon(bankType, tabData)
    local container, slot = GetBankBagSlot(bankType, tabData.ID)
    if container then
        local location = _G.ItemLocation:CreateFromBagAndSlot(container, slot)
        if _G.C_Item.DoesItemExist(location) then
            return _G.C_Item.GetItemIcon(location)
        end
        return [[Interface\PaperDoll\UI-PaperDoll-Slot-Bag]]
    elseif RealUI.isForever and (not tabData.icon or tabData.icon == 134400
        or tabData.icon == _G.QUESTION_MARK_ICON) then
        -- Forever's tab 1 (the bank itself) reports the question-mark icon
        -- (fileID 134400), not nil.
        return [[Interface\Buttons\Button-Backpack-Up]]
    end
    return tabData.icon or _G.QUESTION_MARK_ICON
end
local function PickupBankBag(btn)
    local container, slot = GetBankBagSlot(btn.bankType, btn.tabData.ID)
    if container then
        _G.C_Container.PickupContainerItem(container, slot)
        return true
    end
end

local TabSidebarMixin = {}
function TabSidebarMixin:Init(bankFrame)
    self.bankFrame = bankFrame
    self.tabButtons = {}

    -- Purchase button — uses Blizzard's BankPanelPurchaseButtonScriptTemplate
    -- so the OnClick calls StaticPopup_Show("CONFIRM_BUY_BANK_TAB") from
    -- Blizzard's secure code path, avoiding ADDON_ACTION_FORBIDDEN taint.
    local purchaseBtn = _G.CreateFrame("Button", "RealUIBankPurchaseTabBtn", bankFrame, "BankPanelPurchaseButtonScriptTemplate")
    purchaseBtn:SetSize(TAB_BUTTON_SIZE, TAB_BUTTON_SIZE)
    Base.CreateBackdrop(purchaseBtn, {
        bgFile = [[Interface\PaperDoll\UI-Backpack-EmptySlot]],
        tile = false,
        offsets = { left = -1, right = -1, top = -1, bottom = -1 },
    })
    Base.CropIcon(purchaseBtn:GetBackdropTexture("bg"))
    purchaseBtn:SetBackdropColor(0.2, 0.8, 0.2, 0.5)
    purchaseBtn:SetBackdropBorderColor(Color.frame:GetRGB())

    local plusIcon = purchaseBtn:CreateFontString(nil, "ARTWORK")
    plusIcon:SetPoint("CENTER")
    plusIcon:SetFont(fa.path, 20, "")
    plusIcon:SetText(fa["plus"])
    plusIcon:SetTextColor(Color.white:GetRGB())
    purchaseBtn.icon = plusIcon

    purchaseBtn:RegisterForClicks("LeftButtonUp")
    -- PreClick sets the overrideBankType attribute so the Blizzard mixin
    -- knows which bank type to purchase a tab for.
    purchaseBtn:SetScript("PreClick", function(btn)
        local bankType2 = bankFrame:GetActiveBankType()
        btn:SetAttribute("overrideBankType", bankType2)
    end)
    -- PostClick refreshes our sidebar after the purchase popup is shown
    purchaseBtn:SetScript("PostClick", function()
        -- The popup is now shown; when the user confirms and BANK_TABS_CHANGED
        -- fires, BankBagMixin:OnEvent will refresh the sidebar automatically.
    end)
    purchaseBtn:SetScript("OnEnter", function(btn)
        local bankType = bankFrame:GetActiveBankType()
        if not bankType then return end
        local tabData = _G.C_Bank.FetchNextPurchasableBankTabData(bankType)
        _G.GameTooltip:SetOwner(btn, "ANCHOR_LEFT")
        if tabData then
            _G.GameTooltip_SetTitle(_G.GameTooltip, tabData.purchasePromptTitle, nil, true)
            _G.GameTooltip_AddNormalLine(_G.GameTooltip, _G.GetMoneyString(tabData.tabCost, true))
        end
        _G.GameTooltip:Show()
    end)
    purchaseBtn:SetScript("OnLeave", _G.GameTooltip_Hide)
    purchaseBtn:Hide()
    self.purchaseButton = purchaseBtn
end
function TabSidebarMixin:Refresh(bankType)
    -- Hide all existing tab buttons
    for _, btn in ipairs(self.tabButtons) do
        btn:Hide()
    end

    if not bankType then return end

    local purchasedTabs = _G.C_Bank.FetchPurchasedBankTabData(bankType)
    if not purchasedTabs then purchasedTabs = {} end
    local lastButton

    for i, tabData in ipairs(purchasedTabs) do
        local btn = self.tabButtons[i]
        if not btn then
            btn = _G.CreateFrame("Button", nil, self.bankFrame)
            btn:SetSize(TAB_BUTTON_SIZE, TAB_BUTTON_SIZE)
            Base.CreateBackdrop(btn, {
                bgFile = [[Interface\PaperDoll\UI-Backpack-EmptySlot]],
                tile = false,
                offsets = { left = -1, right = -1, top = -1, bottom = -1 },
            })
            Base.CropIcon(btn:GetBackdropTexture("bg"))
            btn:SetBackdropBorderColor(Color.frame:GetRGB())

            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetAllPoints(btn:GetBackdropTexture("bg"))
            btn.tabIcon = icon

            btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            btn:RegisterForDrag("LeftButton")
            -- Forever bag tabs: drag a bag off, or drop one on, like the
            -- bag slots in Blizzard's bank.
            btn:SetScript("OnDragStart", PickupBankBag)
            btn:SetScript("OnReceiveDrag", PickupBankBag)
            btn:SetScript("OnClick", function(b, button)
                if button == "LeftButton" and _G.CursorHasItem() and PickupBankBag(b) then
                    return
                end
                if button == "RightButton" and b.tabData then
                    -- Right-click opens tab settings (task 9)
                    if self.bankFrame.OnTabSettingsRequested then
                        self.bankFrame:OnTabSettingsRequested(b.tabData.ID)
                    end
                elseif b.tabData then
                    -- B367: left-click shows only this tab's items; again, all.
                    local tabID = b.tabData.ID
                    private.SetBankSoloTab(private.GetBankSoloTab() ~= tabID and tabID or nil)
                    self:UpdateSoloBorders()
                end
            end)
            btn:SetScript("OnEnter", function(b)
                if not b.tabData then return end
                -- B367: every tab is on show; hovering one dims the others' items.
                private.HighlightBankTab(b.tabData.ID)
                _G.GameTooltip:SetOwner(b, "ANCHOR_LEFT")
                local container, slot = GetBankBagSlot(b.bankType, b.tabData.ID)
                if not (container and _G.GameTooltip:SetBagItem(container, slot)) then
                    _G.GameTooltip_SetTitle(_G.GameTooltip, container and _G.BANK_BAG or b.tabData.name, nil, true)
                end
                _G.GameTooltip_AddNormalLine(_G.GameTooltip, L.Inventory_BankTabHint, true)
                _G.GameTooltip:Show()
            end)
            btn:SetScript("OnLeave", function()
                _G.GameTooltip_Hide()
                private.HighlightBankTab(nil)
            end)

            self.tabButtons[i] = btn
        end

        btn.tabData = tabData
        btn.bankType = bankType
        btn.tabIcon:SetTexture(GetTabIcon(bankType, tabData))
        Base.CropIcon(btn.tabIcon)

        if not lastButton then
            btn:SetPoint("TOPRIGHT", self.bankFrame, "TOPLEFT", -TAB_BUTTON_SPACING, -30)
        else
            btn:SetPoint("TOP", lastButton, "BOTTOM", 0, -TAB_BUTTON_SPACING)
        end

        btn:Show()
        lastButton = btn
    end

    -- Purchase button
    self:AddPurchaseButton(bankType, lastButton)

    -- A tab toggled on that is gone (another bank type, or no longer bought)
    -- stops narrowing the items.
    local soloTab = private.GetBankSoloTab()
    if soloTab then
        local found = false
        for _, tabData in ipairs(purchasedTabs) do
            if tabData.ID == soloTab then
                found = true
                break
            end
        end
        if not found then
            private.SetBankSoloTab(nil)
        end
    end
    self:UpdateSoloBorders()

    if #purchasedTabs > 0 then
        -- Hide empty-state label if it was shown
        if self.emptyLabel then
            self.emptyLabel:Hide()
        end
    else
        -- No tabs purchased: show a hint inside the bank frame
        if not self.emptyLabel then
            local label = self.bankFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            label:SetPoint("CENTER", self.bankFrame, "CENTER", 0, 0)
            label:SetWidth(200)
            label:SetJustifyH("CENTER")
            self.emptyLabel = label
        end
        if not _G.C_Bank.HasMaxBankTabs(bankType) then
            self.emptyLabel:SetText(_G.BANKSLOTPURCHASE_LABEL or "Purchase Bank Tab")
            self.emptyLabel:Show()
        end
    end
end
-- The tab toggled on has the highlight border.
function TabSidebarMixin:UpdateSoloBorders()
    local soloTab = private.GetBankSoloTab()
    for _, btn in ipairs(self.tabButtons) do
        if btn.tabData and btn.tabData.ID == soloTab then
            btn:SetBackdropBorderColor(Color.highlight:GetRGB())
        else
            btn:SetBackdropBorderColor(Color.frame:GetRGB())
        end
    end
end
function TabSidebarMixin:AddPurchaseButton(bankType, lastButton)
    if _G.C_Bank.HasMaxBankTabs(bankType) then
        self.purchaseButton:Hide()
        return
    end

    if not lastButton then
        self.purchaseButton:SetPoint("TOPRIGHT", self.bankFrame, "TOPLEFT", -TAB_BUTTON_SPACING, -30)
    else
        self.purchaseButton:SetPoint("TOP", lastButton, "BOTTOM", 0, -TAB_BUTTON_SPACING)
    end
    self.purchaseButton:Show()
end

local function CreateFeatureButton(bag, text, atlas, onClick, onEnter)
    local button = _G.CreateFrame("Button", nil, bag)
    button:SetSize(16, 16)

    if fa[atlas] then
        local icon = button:CreateFontString(nil, "ARTWORK")
        icon:SetPoint("CENTER")
        icon:SetFont(fa.path, 14, "")
        icon:SetText(fa[atlas])
        icon:SetTextColor(Color.white:GetRGB())
        button.icon = icon
    else
        local atlasInfo = _G.C_Texture.GetAtlasInfo(atlas)
        button:SetNormalAtlas(atlas)
        local texture = button:GetNormalTexture()
        texture:ClearAllPoints()
        texture:SetPoint("CENTER")
        texture:SetSize(atlasInfo.width, atlasInfo.height)
        button.texture = texture
    end

    if text then
        button:SetHitRectInsets(-5, -50, -5, -5)
        button:SetNormalFontObject("GameFontDisableSmall")
        button:SetPushedTextOffset(0, 0)
        button:SetText(text)
        button.text = button:GetFontString()
        button.text:SetPoint("LEFT", button, "RIGHT", 1, 0)
    end

    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(dialog)
        if dialog.icon then
            dialog.icon:SetTextColor(Color.highlight:GetRGB())
        else
            dialog.texture:SetVertexColor(Color.highlight:GetRGB())
        end

        if onEnter then
            onEnter(dialog)
        end
    end)
    button:SetScript("OnLeave", function(dialog)
        if dialog.icon then
            dialog.icon:SetTextColor(Color.white:GetRGB())
        else
            dialog.texture:SetVertexColor(Color.white:GetRGB())
        end
        _G.GameTooltip_Hide()
    end)

    return button
end

local BankTypeSwitcherMixin = {}
function BankTypeSwitcherMixin:Init(bankFrame)
    self.bankFrame = bankFrame
    self.buttons = {}

    local bankTypes = {
        { type = _G.Enum.BankType.Character, icon = "user" },
        { type = _G.Enum.BankType.Account, icon = "users" },
    }

    local prevButton
    for _, info in ipairs(bankTypes) do
        local btn = CreateFeatureButton(bankFrame, nil, info.icon,
        function()
            self:SetActiveType(info.type)
        end)
        btn.bankType = info.type

        if not prevButton then
            btn:SetPoint("LEFT", bankFrame.showBags, "RIGHT", 6, 0)
        else
            btn:SetPoint("LEFT", prevButton, "RIGHT", 6, 0)
        end

        self.buttons[info.type] = btn
        prevButton = btn
    end
end
function BankTypeSwitcherMixin:Refresh()
    local firstAvailable
    for bankType, btn in next, self.buttons do
        local canView = _G.C_Bank.CanViewBank(bankType)
        if canView then
            btn:Show()
            if not firstAvailable then
                firstAvailable = bankType
            end
        else
            btn:Hide()
        end
    end

    if firstAvailable then
        self:SetActiveType(firstAvailable)
    end
end
function BankTypeSwitcherMixin:SetActiveType(bankType)
    self.activeType = bankType

    for bt, btn in next, self.buttons do
        if bt == bankType then
            btn.icon:SetTextColor(Color.highlight:GetRGB())
        else
            btn.icon:SetTextColor(Color.white:GetRGB())
        end
    end

    self.bankFrame:SetBankType(bankType)
end
function BankTypeSwitcherMixin:GetActiveType()
    return self.activeType
end

function private.UpdateBags()
    Inventory:debug("private.UpdateBags")
    Inventory.main:Update()
    if Inventory.atBank then
        Inventory.bank:Update()
    end
end

function private.AddSlotToBag(slot, bagID)
    local bagType = private.GetBagTypeForBagID(bagID)
    local main = Inventory[bagType]

    local _, slotIndex = slot:GetBagAndSlot()
    Inventory:debug("private.AddSlotToBag", bagID, slotIndex)
    if bagType == "main" and _G.C_NewItems.IsNewItem(bagID, slotIndex) then
        if not main.new[bagID] then
            main.new[bagID] = {}
        end
        main.new[bagID][slotIndex] = true
    end

    local assignedTag = Inventory.db.global.assignedFilters[slot.item:GetItemID()]
    if Inventory.db.char.junk[bagID] and Inventory.db.char.junk[bagID][slotIndex] then
        assignedTag = "junk"
        -- B358: an old per-slot mark on an item that cannot be equipped moves
        -- to its item ID (account-wide, permanent) the first time it is seen.
        if not private.IsJunkBySlot(slot) then
            Inventory.db.global.assignedFilters[slot.item:GetItemID()] = "junk"
            Inventory.db.char.junk[bagID][slotIndex] = nil
        end
    end

    if not Inventory:GetFilter(assignedTag) then
        for i, filter in Inventory:IndexedFilters() do
            if filter:DoesMatchSlot(slot) then
                if assignedTag then
                    if filter:HasPriority(assignedTag) then
                        assignedTag = filter.tag
                    end
                else
                    assignedTag = filter.tag
                end
            end
        end
    end
    Inventory:debug("assignedTag", assignedTag)

    --[[
    if slot.item:GetItemID() == 98091 then
        print("Found item", bagID, slotIndex, assignedTag)
    end
    ]]

    slot.assignedTag = assignedTag or "main"
    local bag = main.bags[assignedTag] or main

    tinsert(bag.slots, slot)
    local bagSlotParent = private.bagSlots[main.bagType][bagID] or main
    slot:SetParent(bagSlotParent)

    main:AddContinuable(slot.item)
    main:LayOutLateSlot()
end

function private.CreateFilterBag(main, filter)
    Inventory:debug("private.CreateFilterBag", main.bagType, filter.tag)
    local tag = filter.tag
    local bag = _G.CreateFrame("Frame", "$parent_"..tag, main)
    _G.Mixin(bag, FilterBagMixin)
    bag:Init()

    local name = bag:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    name:SetPoint("TOPLEFT")
    name:SetPoint("BOTTOMRIGHT", bag, "TOPRIGHT", 0, -bag.marginTop)
    name:SetText(filter.name)
    name:SetJustifyV("MIDDLE")

    bag.parent = main
    bag.filter = filter

    -- B63: only the primary bag was draggable. Categorized bags are children
    -- anchored to it, so forward their drag to the primary — dragging any bag
    -- moves the whole cluster, and the drop reuses the primary's pixel
    -- snapping.
    bag:RegisterForDrag("LeftButton")
    bag:SetScript("OnDragStart", function(this)
        if this.parent:IsMovable() then
            this.parent:StartMoving()
        end
    end)
    bag:SetScript("OnDragStop", function(this)
        this.parent:StopMovingOrSizing()
        RealUI.SetPixelPoint(this.parent)
        private.SaveBagPosition(this.parent)
    end)

    if tag == "new" then
        bag.resetNew = CreateFeatureButton(bag, _G.RESET, "check", function(dialog)
            for bagID, items in next, main.new do
                for slotIndex in next, items do
                    _G.C_NewItems.RemoveNewItem(bagID, slotIndex)
                end
            end

            wipe(main.new)
            main:Update()
        end)

        bag.resetNew:SetPoint("TOPLEFT", 5, -2)
    end

    if tag == "junk" then
        bag.sellJunk = CreateFeatureButton(bag, _G.AUCTION_HOUSE_SELL_TAB, "trash", private.SellJunk,
        function(dialog)
            _G.GameTooltip:SetOwner(dialog, "ANCHOR_LEFT")
            _G.GameTooltip_SetTitle(_G.GameTooltip, _G.GetMoneyString(bag.profit, true), nil, true)

            _G.GameTooltip:Show()
        end)
        bag.sellJunk:Hide()
        bag.sellJunk:SetPoint("TOPLEFT", 5, -2)
    end

    main.bags[tag] = bag

    return bag
end

local bagInfo = {
    main = {
        name = "RealUIInventory",
        mixin = InventoryBagMixin,
        bagIDs = {_G.Enum.BagIndex.Backpack, _G.Enum.BagIndex.Bag_1, _G.Enum.BagIndex.Bag_2, _G.Enum.BagIndex.Bag_3, _G.Enum.BagIndex.Bag_4, _G.Enum.BagIndex.ReagentBag}, -- BACKPACK_CONTAINER through NUM_TOTAL_EQUIPPED_BAG_SLOTS
    },
    bank = {
        name = "RealUIBank",
        mixin = BankBagMixin,
        bagIDs = {}, -- Dynamic: every purchased tab of the bank type, BankBagMixin:UpdateTabs()
    },
}

local function CreateBag(bagType)
    local info = bagInfo[bagType]

    local main = _G.CreateFrame("Frame", info.name, _G.UIParent)
    _G.Mixin(main, info.mixin)
    main:Init()
    main.bagType = bagType
    main.bagIDs = info.bagIDs
    Inventory[bagType] = main

    -- B212: Init set the default anchor; a saved drag position wins. The
    -- shared OnDragStop (MakeFrameDraggable) only snaps to pixels, so save
    -- after it.
    private.RestoreBagPosition(main)
    main:HookScript("OnDragStop", private.SaveBagPosition)
    tinsert(_G.UISpecialFrames, info.name)
    local showBagsLabel = bagType ~= "bank" and _G.BAGSLOTTEXT or nil
    local showBags = CreateFeatureButton(main, showBagsLabel, "shopping-bag",
    function(dialog, button)
        if bagType == "bank" and button == "RightButton" then
            -- Tab purchasing is handled by the sidebar "+" button which uses
            -- Blizzard's BankPanelPurchaseButtonScriptTemplate for taint-free
            -- secure purchase flow. Nothing to do here on right-click.
            return
        else
            dialog:ToggleBags()
        end
    end,
    function(dialog)
        if bagType == "bank" then
            local bankType2 = main:GetActiveBankType()
            if not bankType2 then return end
            _G.GameTooltip:SetOwner(dialog, "ANCHOR_BOTTOMRIGHT")
            if _G.C_Bank.HasMaxBankTabs(bankType2) then
                _G.GameTooltip_SetTitle(_G.GameTooltip, _G.BANKSLOTPURCHASE_LABEL, nil, true)
                _G.GameTooltip_AddNormalLine(_G.GameTooltip, _G.BANK_ALL_TABS_PURCHASED or "All bank tabs purchased")
            else
                local tabData = _G.C_Bank.FetchNextPurchasableBankTabData(bankType2)
                if tabData then
                    _G.GameTooltip_SetTitle(_G.GameTooltip, tabData.purchasePromptTitle or _G.BANKSLOTPURCHASE_LABEL, nil, true)
                    local costText = _G.GetMoneyString(tabData.tabCost, true)
                    if _G.GetMoney() >= tabData.tabCost then
                        _G.GameTooltip_AddNormalLine(_G.GameTooltip, costText)
                    else
                        _G.GameTooltip_AddErrorLine(_G.GameTooltip, costText)
                    end
                end
            end
            _G.GameTooltip:Show()
        end
    end)

    showBags:SetPoint("TOPLEFT", 5, -5)
    function showBags:ToggleBags(show)
        if show == nil then
            show = not self.isShowing
        end

        local firstBag = _G.BACKPACK_CONTAINER
        if bagType == "bank" then
            firstBag = _G.Enum.BagIndex.CharacterBankTab_1 -- _G.BANK_CONTAINER
        end


        local bagSlots = private.bagSlots[bagType]
        if show then
            if bagType ~= "bank" and self.text then
                self:SetText("")
                self:SetHitRectInsets(-5, -5, -5, -5)
            end

            if bagSlots[firstBag] then
                bagSlots[firstBag]:SetPoint("TOPLEFT", main.showBags, "TOPRIGHT", 5, 0)
            end
            for k, bagID in main:IterateBagIDs() do
                if bagSlots[bagID] then
                    bagSlots[bagID]:Update()
                end
            end
        else
            if bagType ~= "bank" and self.text then
                self:SetText(_G.BAGSLOTTEXT)
                self:SetHitRectInsets(-5, -50, -5, -5)
            end

            if bagSlots[firstBag] then
                bagSlots[firstBag]:SetPoint("TOPLEFT", _G.UIParent, "TOPRIGHT", 5, 0)
            end
            for k, bagID in main:IterateBagIDs() do
                if bagSlots[bagID] then
                    bagSlots[bagID]:Update()
                end
            end

            if bagSlots[firstBag] then
                private.SearchItemsForBag(firstBag)
            end
        end

        self.isShowing = show
    end
    main.showBags = showBags

    local close = _G.CreateFrame("Button", "$parentClose", main, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -2, -2)
    Skin.UIPanelCloseButton(close)
    main.close = close

    --[[ B06: per-character position lock.
         Locking flips SetMovable(false), which is enough on its own: the
         primary's own drag handler and the categorized bags' forwarded drag
         (CreateFilterBag, gated on `parent:IsMovable()`) both stop, so the
         whole cluster freezes without touching either script. ]]--
    local lock = CreateFeatureButton(main, nil, "unlock", function(dialog)
        local locked = not private.IsBagLocked(bagType)
        private.SetBagLocked(bagType, locked)
        dialog:UpdateLockState()
    end,
    function(dialog)
        _G.GameTooltip:SetOwner(dialog, "ANCHOR_BOTTOMRIGHT")
        _G.GameTooltip_SetTitle(_G.GameTooltip,
            private.IsBagLocked(bagType) and "Position Locked" or "Position Unlocked", nil, true)
        _G.GameTooltip_AddNormalLine(_G.GameTooltip,
            private.IsBagLocked(bagType)
                and "Position is locked for this character. Click to unlock."
                or "Click to lock this position for this character.")
        _G.GameTooltip:Show()
    end)
    -- Anchored after the bagType blocks below, once the rest of the chain
    -- exists (main: restack > cog > close, bank: deposit > restack > close).

    function lock:UpdateLockState()
        local locked = private.IsBagLocked(bagType)
        main:SetMovable(not locked)
        if self.icon then
            self.icon:SetText(locked and fa["lock"] or fa["unlock"])
        end
    end

    main.lock = lock
    lock:UpdateLockState()
    main.marginTop = main.marginTop + 10

    if bagType == "main" then
        local settingsButton = CreateFeatureButton(main, nil, "cog",
        function(dialog)
            RealUI.LoadConfig("RealUI", "inventory")
        end,
        function(dialog)
            _G.GameTooltip:SetOwner(dialog, "ANCHOR_LEFT")
            _G.GameTooltip_SetTitle(_G.GameTooltip, _G.SETTINGS, nil, true)
            -- B368: the filter menu has no other pointer to it.
            _G.GameTooltip_AddNormalLine(_G.GameTooltip, L.Inventory_AssignHint, true)

            _G.GameTooltip:Show()
        end)

        settingsButton:SetPoint("TOPRIGHT", close:GetBackdropTexture("bg"), "TOPLEFT", -5, 0)
        main.settingsButton = settingsButton

        local restackButton = CreateFeatureButton(main, nil, "repeat",
        function(dialog)
            _G.PlaySound(_G.SOUNDKIT.UI_BAG_SORTING_01)
            _G.C_Container.SortBags()
        end,
        function(dialog)
            _G.GameTooltip:SetOwner(dialog, "ANCHOR_LEFT")
            _G.GameTooltip_SetTitle(_G.GameTooltip, L.Inventory_Restack, nil, true)

            _G.GameTooltip:Show()
        end)

        restackButton:SetPoint("TOPRIGHT", settingsButton, "TOPLEFT", -5, 0)
        main.restackButton = restackButton
    end
    if bagType == "bank" then
        local deposit = CreateFeatureButton(main, nil, "download",
        function()
            _G.PlaySound(_G.SOUNDKIT.IG_MAINMENU_OPTION)
            local bankType = main:GetActiveBankType() or _G.Enum.BankType.Account
            -- Refundable items check only applies to Account (Warband) bank
            if bankType == _G.Enum.BankType.Account
                and _G.C_Bank.HasRefundableItemsInBags and _G.C_Bank.HasRefundableItemsInBags() then
                _G.StaticPopup_Show("ACCOUNT_BANK_DEPOSIT_ALL_NO_REFUND_CONFIRM")
            else
                _G.C_Bank.AutoDepositItemsIntoBank(bankType)
            end
        end,
        function(dialog)
            _G.GameTooltip:SetOwner(dialog, "ANCHOR_BOTTOMRIGHT")
            local bankType = main:GetActiveBankType()
            local label
            if bankType == _G.Enum.BankType.Character then
                label = _G.REAGENT_BANK_DEPOSIT or "Deposit All Reagents"
            else
                label = _G.ACCOUNT_BANK_DEPOSIT_BUTTON_LABEL or "Deposit Warbound Items"
            end
            _G.GameTooltip_SetTitle(_G.GameTooltip, label, nil, true)
            _G.GameTooltip:Show()
        end)

        -- Anchor chain: restack → close, deposit → restack
        -- This way restack is always stable next to close. When deposit is
        -- hidden (e.g. if a future bank type doesn't support it), restack
        -- stays correctly positioned without overlapping the switcher.
        deposit:SetFrameLevel(close:GetFrameLevel())
        main.deposit = deposit

        local restackButton = CreateFeatureButton(main, nil, "repeat",
        function(dialog)
            local bankType = main:GetActiveBankType()
            local config = bankType and private.bankTypeConfig[bankType]
            if not config then return end

            -- Blizzard asks first for both bank types while bankConfirmTabCleanUp
            -- is on (B367: the character bank sorts every tab now).
            if _G.GetCVarBool("bankConfirmTabCleanUp") then
                _G.StaticPopup_Show("REALUI_BANK_SORT_CONFIRM", nil, nil, { bankType = bankType })
                return
            end

            _G.PlaySound(_G.SOUNDKIT.UI_BAG_SORTING_01)
            config.sortFunc()
        end,
        function(dialog)
            _G.GameTooltip:SetOwner(dialog, "ANCHOR_LEFT")
            _G.GameTooltip_SetTitle(_G.GameTooltip, L.Inventory_Restack, nil, true)

            _G.GameTooltip:Show()
        end)

        restackButton:SetPoint("TOPRIGHT", close:GetBackdropTexture("bg"), "TOPLEFT", -5, 0)
        main.restackButton = restackButton

        deposit:SetPoint("TOPRIGHT", restackButton, "TOPLEFT", -5, 0)
    end

    -- B06: park the lock at the far left of whatever button chain this bag
    -- actually has, so it can never land on top of an existing control.
    -- Anchoring it to `close` directly would have collided with the cog, which
    -- is already anchored there — and the bank has a different chain again.
    -- Falls back to the close button's BACKDROP, matching how the other
    -- buttons anchor: the skinned close button's frame is wider than its art.
    local lockAnchor = main.deposit or main.restackButton or main.settingsButton
    lock:ClearAllPoints()
    if lockAnchor then
        lock:SetPoint("TOPRIGHT", lockAnchor, "TOPLEFT", -5, 0)
    else
        lock:SetPoint("TOPRIGHT", close:GetBackdropTexture("bg"), "TOPLEFT", -5, 0)
    end

    -- B354: WoW Forever's keyring, left of the lock. Shown by the bag pass
    -- (MainBagMixin:Update) only while Blizzard says there is a keyring.
    if bagType == "main" and private.KEYRING then
        local keyringButton = CreateFeatureButton(main, nil, "key", private.ToggleKeyring,
        function(dialog)
            _G.GameTooltip:SetOwner(dialog, "ANCHOR_BOTTOMRIGHT")
            _G.GameTooltip_SetTitle(_G.GameTooltip, _G.KEYRING or "Keyring", nil, true)
            _G.GameTooltip_AddNormalLine(_G.GameTooltip,
                private.showKeyring and "Click to hide your keys." or "Click to show your keys.")
            _G.GameTooltip:Show()
        end)
        keyringButton:SetPoint("TOPRIGHT", lock, "TOPLEFT", -5, 0)
        keyringButton:Hide()
        main.keyringButton = keyringButton
    end

    local searchBox = _G.CreateFrame("EditBox", "$parentSearchBox", main, "BagSearchBoxTemplate")
    searchBox:SetPoint("BOTTOMLEFT", 9, 5)
    searchBox:SetPoint("BOTTOMRIGHT", -4, 5)
    searchBox:SetHeight(20)
    searchBox:Hide()
    _G.hooksecurefunc(searchBox, "ClearFocus", function(dialog)
        dialog:Hide()
        main.moneyFrame:Show()
        main.searchButton:Show()
    end)
    Skin.BagSearchBoxTemplate(searchBox)
    main.searchBox = searchBox

    local searchButton = CreateFeatureButton(main, _G.SEARCH, "common-search-magnifyingglass",
    function(dialog)
        dialog:Hide()
        main.moneyFrame:Hide()
        main.searchBox:Show()
        main.searchBox:SetFocus()
    end)
    searchButton:SetPoint("TOPLEFT", searchBox, 0, -3)
    searchButton.texture:SetSize(10, 10)
    searchButton.text:SetPoint("LEFT", searchButton, "RIGHT", 1, 1)
    main.searchButton = searchButton

    -- Create bank type switcher and tab sidebar AFTER showBags exists,
    -- so BankTypeSwitcherMixin can anchor to bankFrame.showBags.text
    if bagType == "bank" then
        local bankTypeSwitcher = _G.CreateFrame("Frame", nil, main)
        _G.Mixin(bankTypeSwitcher, BankTypeSwitcherMixin)
        bankTypeSwitcher:Init(main)
        main.bankTypeSwitcher = bankTypeSwitcher

        local tabSidebar = _G.CreateFrame("Frame", nil, main)
        _G.Mixin(tabSidebar, TabSidebarMixin)
        tabSidebar:Init(main)
        main.tabSidebar = tabSidebar
    end

    local moneyFrame = _G.CreateFrame("Frame", "$parentMoney", main, "SmallMoneyFrameTemplate")
    moneyFrame:SetPoint("BOTTOMRIGHT", 8, 8)
    main.moneyFrame = moneyFrame
    main.marginBottom = main.marginBottom + 25

    if bagType == "bank" then
        local withdrawButton = CreateFeatureButton(main, nil, "arrow-up",
        function()
            _G.StaticPopup_Show("BANK_MONEY_WITHDRAW", nil, nil, { bankType = main.activeBankType })
        end,
        function(dialog)
            _G.GameTooltip:SetOwner(dialog, "ANCHOR_LEFT")
            _G.GameTooltip_SetTitle(_G.GameTooltip, _G.BANK_WITHDRAW or "Withdraw", nil, true)
            _G.GameTooltip:Show()
        end)
        withdrawButton:SetPoint("RIGHT", moneyFrame, "LEFT", -4, 0)
        withdrawButton:Hide()
        main.withdrawButton = withdrawButton

        local depositButton = CreateFeatureButton(main, nil, "arrow-down",
        function()
            _G.StaticPopup_Show("BANK_MONEY_DEPOSIT", nil, nil, { bankType = main.activeBankType })
        end,
        function(dialog)
            _G.GameTooltip:SetOwner(dialog, "ANCHOR_LEFT")
            _G.GameTooltip_SetTitle(_G.GameTooltip, _G.BANK_DEPOSIT or "Deposit", nil, true)
            _G.GameTooltip:Show()
        end)
        depositButton:SetPoint("RIGHT", withdrawButton, "LEFT", -4, 0)
        depositButton:Hide()
        main.depositButton = depositButton
    end

    local dropTarget = _G.CreateFrame("Button", "$parentEmptySlot", main)
    dropTarget:SetSize(37, 37)
    Base.CreateBackdrop(dropTarget, {
        bgFile = [[Interface\PaperDoll\UI-Backpack-EmptySlot]],
        tile = false,
        offsets = {
            left = -1,
            right = -1,
            top = -1,
            bottom = -1,
        }
    })
    Base.CropIcon(dropTarget:GetBackdropTexture("bg"))
    dropTarget:SetBackdropColor(1, 1, 1, 0.75)
    dropTarget:SetBackdropBorderColor(Color.frame:GetRGB())
    function dropTarget:FindSlot()
        local bagID, slotIndex = main:GetFirstFreeSlot()
        if bagID then
            _G.C_Container.PickupContainerItem(bagID, slotIndex)
        end
    end
    dropTarget:SetScript("OnMouseUp", dropTarget.FindSlot)
    dropTarget:SetScript("OnReceiveDrag", dropTarget.FindSlot)
    main.dropTarget = dropTarget

    local count = dropTarget:CreateFontString(nil, "ARTWORK")
    count:SetFontObject("NumberFontNormal")
    count:SetPoint("BOTTOMRIGHT", 0, 2)
    count:SetText(main:GetNumFreeSlots())
    dropTarget.count = count

    main.bags = {}
    private.CreateBagSlots(main)

    main:Hide()
end


function private.CreateBags()
    Inventory:debug("private.CreateBags")
    CreateBag("main")
    CreateBag("bank")
end
