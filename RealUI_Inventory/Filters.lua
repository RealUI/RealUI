local _, private = ...

-- Lua Globals --
-- luacheck: globals tinsert tremove next ipairs unpack wipe

-- RealUI --
local RealUI = _G.RealUI
local Inventory = private.Inventory
local L = RealUI.L
local floor, huge, sort = _G.math.floor, _G.math.huge, _G.table.sort

--[[ B358: where a junk mark is kept.

     Anything that cannot be equipped is junk by item ID, in the account-wide
     `assignedFilters` every other filter uses (junk worked that way until
     0236ff37 in 2020): the mark is permanent and holds on every character.
     Equippable items keep the per-character, per-slot mark in `char.junk`,
     because gear shares one item ID across item levels and Sell Junk runs by
     itself at a vendor, so an item-ID mark would also sell a better copy.
     An item whose link is not known yet counts as equippable (the old,
     narrower mark). ]]--
function private.IsJunkBySlot(slot)
    local link = slot.item and slot.item:GetItemLink()
    if not link then return true end
    return _G.C_Item.IsEquippableItem(link) and true or false
end

local menu do
    local MenuFrame = RealUI:GetModule("MenuFrame")
    menu = {}

    local menuList = {}
    local title = {
        text = "Choose bag",
        isTitle = true,
    }

    local function SetToFilter(filterButton, arg1, arg2, isChecked)
        local slot = menu.slot
        if arg1 == "junk" and not private.IsJunkBySlot(slot) then
            -- B358: by item ID, account-wide. Unticking also clears an old
            -- per-slot mark on this slot.
            local itemID = slot.item:GetItemID()
            local assigned = Inventory.db.global.assignedFilters
            if isChecked then
                assigned[itemID] = "junk"
            elseif assigned[itemID] == "junk" then
                assigned[itemID] = nil
            end
            if not isChecked then
                local bagID, slotIndex = slot:GetBagAndSlot()
                if Inventory.db.char.junk[bagID] then
                    Inventory.db.char.junk[bagID][slotIndex] = nil
                end
            end
            private.Update()
            MenuFrame:Close(1, true)
            return
        end

        if isChecked then
            if arg1 == "junk" then
                local bagID, slotIndex = menu.slot:GetBagAndSlot()
                if not Inventory.db.char.junk[bagID] then
                    Inventory.db.char.junk[bagID] = {}
                end

                Inventory.db.char.junk[bagID][slotIndex] = true
            else
                Inventory.db.global.assignedFilters[menu.slot.item:GetItemID()] = arg1
            end
        else
            if arg1 == "junk" then
                local bagID, slotIndex = menu.slot:GetBagAndSlot()
                if not Inventory.db.char.junk[bagID] then
                    Inventory.db.char.junk[bagID] = {}
                end

                Inventory.db.char.junk[bagID][slotIndex] = nil
            else
                Inventory.db.global.assignedFilters[menu.slot.item:GetItemID()] = nil
            end
        end
        private.Update()
        MenuFrame:Close(1, true)
    end
    function menu:AddFilter(filter)
        local tag = filter.tag
        tinsert(menuList, {
            text = filter.name,
            func = SetToFilter,
            arg1 = tag,
            checked = function(...)
                if tag == "junk" then
                    -- B358: an item-ID mark first (non-equippable items).
                    if Inventory.db.global.assignedFilters[menu.slot.item:GetItemID()] == "junk" then
                        return true
                    end
                    local bagID, slotIndex = menu.slot:GetBagAndSlot()
                    if Inventory.db.char.junk[bagID] then
                        return Inventory.db.char.junk[bagID][slotIndex] or false
                    end

                    return false
                else
                    return Inventory.db.global.assignedFilters[self.slot.item:GetItemID()] == tag
                end
            end
        })
    end
    function menu:UpdateLines()
        wipe(menuList)
        tinsert(menuList, 1, title)
        for _, filter in Inventory:IndexedFilters() do
            -- Skip a nil filter rather than returning: bailing out here drops
            -- every remaining filter from the menu, so one bad index silently
            -- truncates the list instead of losing a single row.
            if filter and filter:IsEnabled() then
                self:AddFilter(filter)
            end
        end
    end
    function menu:Open(slot)
        if slot.item then
            self.slot = slot
            if slot:GetBagType() == "main" then
                MenuFrame:Open(slot, "TOPLEFT", menuList)
            else
                MenuFrame:Open(slot, "BOTTOMLEFT", menuList)
            end
        end
    end
    private.menu = menu
end

do
    local filters, FilterMixin = {}, {}
    function FilterMixin:GetIndex()
        return Inventory.db.global.filters[self.tag]
    end
    function FilterMixin:SetIndex(newIndex)
        -- B363: only a whole position from 1 to the filter count. Anything
        -- else (nil from an item link dropped in the config box, 0, 1.5, past
        -- the end) saved a position IndexedFilters never reaches.
        if type(newIndex) ~= "number" or newIndex ~= floor(newIndex)
        or newIndex < 1 or newIndex > Inventory:GetNumFilters() then
            return
        end

        local oldIndex = Inventory.db.global.filters[self.tag]
        -- B392: the filter already there is this one (Enter on an unchanged
        -- position box); swapping with itself recursed until the stack ran out.
        if newIndex == oldIndex then return end
        local filter = Inventory:GetFilterAtIndex(newIndex)
        Inventory.db.global.filters[self.tag] = newIndex
        if filter then
            filter:SetIndex(oldIndex)
        end

        menu:UpdateLines()
        private.Update()
    end
    function FilterMixin:DoesMatchSlot(slot)
        if not self:IsEnabled() then return false end
        if self.filter then
            return self.filter(slot)
        end
    end
    function FilterMixin:HasPriority(filterTag)
        local filter = Inventory:GetFilter(filterTag)
        if not filter then
            _G.print(L.Inventory_UnknownFilter, filterTag)
            return true
        end

        -- Lower ranks have priority
        return self.rank < filter.rank
    end
    function FilterMixin:Delete()
        Inventory:RemoveFilter(self.tag, true)
        menu:UpdateLines()
    end
    function FilterMixin:SetEnabled(enabled)
        Inventory.db.global.disabledFilters[self.tag] = not enabled
        menu:UpdateLines()
    end
    function FilterMixin:IsEnabled()
        if self.isCustom then return true end
        --print("FilterMixin:IsEnabled", self.tag, not Inventory.db.global.disabledFilters[self.tag])
        return not Inventory.db.global.disabledFilters[self.tag]
    end

    local numFilters = 0
    function Inventory:GetNumFilters()
        return numFilters
    end
    function Inventory:ClearAssignedItems(tag)
        for itemID, assignedTag in next, Inventory.db.global.assignedFilters do
            if assignedTag == tag then
                Inventory.db.global.assignedFilters[itemID] = nil
            end
        end
    end
    function Inventory:AddFilter(filter)
        numFilters = numFilters + 1
        filters[filter.tag] = filter
        if not Inventory.db.global.filters[filter.tag] then
            Inventory.db.global.filters[filter.tag] = numFilters
        end
    end
    function Inventory:RemoveFilter(tag, clearItems)
        numFilters = numFilters - 1
        Inventory.db.global.filters[tag] = nil
        filters[tag] = nil
        -- B363: close the gap, or the top filter falls past numFilters.
        Inventory:RenumberFilters()

        if Inventory.db.global.customFilters[tag] or clearItems then
            Inventory:ClearAssignedItems(tag)
        end
        Inventory.db.global.customFilters[tag] = nil
    end
    function Inventory:CreateFilter(info)
        local filter = _G.Mixin(info, FilterMixin)

        private.CreateFilterBag(Inventory.main, filter)
        if filter.tag ~= "new" then
            private.CreateFilterBag(Inventory.bank, filter)
        end

        Inventory:AddFilter(filter)
        return filter
    end
    function Inventory:CreateCustomFilter(tag, name, fromConfig)
        if not Inventory.db.global.customFilters[tag] then
            Inventory.db.global.customFilters[tag] = name
        end

        local filter = Inventory:CreateFilter({
            tag = tag,
            name = name,
            isCustom = true,
        })

        if fromConfig then
            menu:AddFilter(filter)
        end

        return filter
    end


    -- B363: give every filter a unique position 1..N. Sorted by saved
    -- position; a missing or bad one goes last, and ties (two filters at one
    -- position, from AceDB's defaults filling a hole, or 4.3.0's Keyring
    -- moving the defaults after it) go by filterList order, custom filters
    -- after the built-ins. Saved positions of filters that do not exist here
    -- are dropped, so they cannot shadow a real one in GetFilterAtIndex.
    function Inventory:RenumberFilters()
        local saved = Inventory.db.global.filters
        local listOrder = {}
        for i, info in ipairs(private.filterList) do
            listOrder[info.tag] = i
        end

        local function Position(tag)
            local index = saved[tag]
            if type(index) == "number" and index >= 1 then
                return index
            end
            return huge
        end

        local tags = {}
        for tag in next, filters do
            tinsert(tags, tag)
        end
        sort(tags, function(a, b)
            local pa, pb = Position(a), Position(b)
            if pa ~= pb then return pa < pb end
            local la, lb = listOrder[a] or huge, listOrder[b] or huge
            if la ~= lb then return la < lb end
            return a < b
        end)

        for tag in next, saved do
            if not filters[tag] then
                saved[tag] = nil
            end
        end
        for i, tag in ipairs(tags) do
            saved[tag] = i
        end
    end

    local function iPairsFilter(filterTable, index)
        index = index + 1
        local tag = filterTable[index]
        if tag ~= nil then
            return index, filters[tag]
        else
            return nil
        end
    end

    local indexedFilters = {}
    function Inventory:IndexedFilters()
        wipe(indexedFilters)
        for i = 1, numFilters do
            for tag, index in next, Inventory.db.global.filters do
                if index == i then
                    tinsert(indexedFilters, tag)
                end
            end
        end

        return iPairsFilter, indexedFilters, 0
    end
    function Inventory:GetFilter(tag)
        return filters[tag]
    end
    function Inventory:GetFilterAtIndex(index)
        for tag, i in next, Inventory.db.global.filters do
            if index == i then
                return filters[tag]
            end
        end
    end
end

local ItemClass = _G.Enum.ItemClass

private.filterList = {}
tinsert(private.filterList, {
    tag = "new",
    name = _G.NEW,
    rank = 1,
    filter = function(slot)
        local bagID, slotIndex = slot:GetBagAndSlot()
        if Inventory.main.new[bagID] then
            return Inventory.main.new[bagID][slotIndex]
        end
    end,
})

tinsert(private.filterList, {
    tag = "junk",
    name = _G.BAG_FILTER_JUNK,
    rank = 0,
    filter = function(slot)
        local itemInfo = _G.C_Container.GetContainerItemInfo(slot:GetBagAndSlot())
        return itemInfo.quality == _G.Enum.ItemQuality.Poor and not itemInfo.hasNoValue
    end,
})

tinsert(private.filterList, {
    tag = "consumables",
    name = _G.AUCTION_CATEGORY_CONSUMABLES,
    rank = 10,
    filter = function(slot)
        local _, _, _, _, _, typeID = _G.C_Item.GetItemInfoInstant(slot.item:GetItemID())
        return typeID == ItemClass.Consumable
    end,
})

tinsert(private.filterList, {
    tag = "equipment",
    name = _G.BAG_FILTER_EQUIPMENT,
    rank = 22,
    filter = function(slot)
        return slot:GetItemType() == "equipment"
    end,
})

tinsert(private.filterList, {
    tag = "sets",
    name = (":"):split(_G.EQUIPMENT_SETS),
    rank = 20,
    filter = function(slot)
        local bagID, slotIndex = slot:GetBagAndSlot()
        if RealUI.isForever then
            -- See UpdateEquipSetItems: GetItemLocations crashes on Forever
            return (_G.C_Container.GetContainerItemEquipmentSetInfo(bagID, slotIndex))
        end
        local isSet = private.equipSetItems[bagID] and private.equipSetItems[bagID][slotIndex]
        return isSet
    end,
})

tinsert(private.filterList, {
    tag = "ToBnetAccountUntilEquipped",
    -- Prefer Blizzard's localized string, as every other filter here does;
    -- fall back to a readable label rather than the raw enum name.
    name = _G.ITEM_ACCOUNTBOUND_UNTIL_EQUIP or _G.ITEM_BNETACCOUNTBOUND or "Warbound until Equipped",
    rank = 21,
    filter = function(slot)
        local _, _, _, _, _, _, _, _, _, _, _, _, _, bindType, _, _, _ = _G.C_Item.GetItemInfo(slot.item:GetItemID())
        return bindType == _G.Enum.ItemBind.BnetAccountUntilEquipped
    end,
})

tinsert(private.filterList, {
    tag = "questitems",
    name = _G.AUCTION_CATEGORY_QUEST_ITEMS,
    rank = 3,
    filter = function(slot)
        local _, _, _, _, _, typeID = _G.C_Item.GetItemInfoInstant(slot.item:GetItemID())
        return typeID == ItemClass.Questitem
    end,
})

local prefix = _G.BAG_FILTER_PROFESSION_GOODS .. ": %s"
local tradegoods = _G.C_AuctionHouse.GetAuctionItemSubClasses(ItemClass.Tradegoods)
for i = 1, (#tradegoods - 1) do
    local subClassID = tradegoods[i]
    local name = _G.C_Item.GetItemSubClassInfo(ItemClass.Tradegoods, subClassID)
    tinsert(private.filterList, {
        tag = "tradegoods_"..subClassID,
        name = prefix:format(name),
        rank = 30,
        filter = function(slot)
            local _, _, _, _, _, typeID, subTypeID = _G.C_Item.GetItemInfoInstant(slot.item:GetItemID())
            return typeID == ItemClass.Tradegoods and subTypeID == subClassID
        end,
    })
end

tinsert(private.filterList, {
    tag = "tradegoods",
    name = _G.AUCTION_CATEGORY_TRADE_GOODS,
    rank = 31,
    filter = function(slot)
        local _, _, _, _, _, typeID = _G.C_Item.GetItemInfoInstant(slot.item:GetItemID())
        return typeID == ItemClass.Tradegoods
    end,
})

tinsert(private.filterList, {
    tag = "anima",
    name = _G.POWER_TYPE_ANIMA,
    rank = 50,
    filter = function(slot)
        return _G.C_Item.IsAnimaItemByID(slot.item:GetItemID())
    end,
})

-- B312: WoW Forever's keyring, by bag, not by item class. Rank -1 puts its
-- slots here ahead of New and Junk (a key is never sold by Sell Junk). Like
-- the other filters it can be turned off, and its slots then sort as usual.
if private.KEYRING then
    tinsert(private.filterList, {
        tag = "keys",
        name = _G.KEYRING or "Keyring",
        rank = -1,
        filter = function(slot)
            return (slot:GetBagAndSlot()) == private.KEYRING
        end,
    })
end

local travel = private.travel
tinsert(private.filterList, {
    tag = "travel",
    name = _G.TUTORIAL_TITLE35,
    rank = 2,
    filter = function(slot)
        return travel[slot.item:GetItemID()]
    end,
})

function private.CreateFilters()
    for tag, name in next, Inventory.db.global.customFilters do
        Inventory:CreateCustomFilter(tag, name)
    end

    for i, info in ipairs(private.filterList) do
        Inventory:CreateFilter(info)
    end
    -- B363: repairs positions broken before this build on the first load.
    Inventory:RenumberFilters()
    menu:UpdateLines()
end


