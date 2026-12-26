local _, private = ...

-- Lua Globals --
-- luacheck: globals min max tonumber floor
-- luacheck: globals sort tinsert unpack wipe
-- luacheck: globals next date strsplit type

-- Libs --
local LDB = _G.LibStub("LibDataBroker-1.1")
local qTipLib = _G.LibStub("LibQTip-2.0")

local qTipKeyMap = setmetatable({}, { __mode = "k" })

local function ToTooltipKey(key)
    if type(key) == "string" then
        return key
    end

    if key == nil then
        error("attempt to use a nil key", 3)
    end

    local mappedKey = qTipKeyMap[key]
    if not mappedKey then
        mappedKey = tostring(key)
        qTipKeyMap[key] = mappedKey
    end

    return mappedKey
end

local qTip = {}

function qTip:Acquire(key, ...)
    return qTipLib:AcquireTooltip(ToTooltipKey(key), ...)
end

function qTip:Release(tooltip)
    qTipLib:ReleaseTooltip(tooltip)
end

function qTip:IsAcquired(key)
    return qTipLib:IsAcquiredTooltip(ToTooltipKey(key))
end

function qTip:CreateCellProvider(baseProvider)
    local values = qTipLib:CreateCellProvider(baseProvider)
    return values.newCellProvider, values.newCellPrototype, values.baseCellPrototype
end

local fa = _G.LibStub("LibIconFonts-1.0"):GetIconFont("FontAwesome-4.7")
fa.path = _G.LibStub("LibSharedMedia-3.0"):Fetch("font", "Font Awesome")

-- Libs --
local Aurora = _G.Aurora
local Color = Aurora.Color

-- RealUI --
local RealUI = private.RealUI
local Scale = RealUI.Scale
local round = RealUI.Round
local L = RealUI.L

local MODNAME = "Infobar"
local Infobar = RealUI:GetModule(MODNAME)
local MenuFrame = RealUI:GetModule("MenuFrame")

--[[ The block alerts (calendar invites, low durability) are Blizzard's
     HelpTip, which takes its parent's scale. The Infobar sits at RealUI's
     pixel scale with its sizes run through Scale.Value, so a tip parented to
     the block came out at 768 / screen height of its normal size: unreadable
     on a 1440p or 4K screen. The tip is parented to a holder of our own,
     scaled back to an effective scale of 1, and still points at the block.
     Blizzard's pooled tip frame is never written to (Aurora's HelpTip.lua has
     the taint reason). Blizzard's autoHorizontalSlide compares the tip's width
     with UIParent's edges as if both had one scale, so the tip opens toward
     the middle of the screen from the block's side instead. ]]
local function GetHelpTipHolder(block)
    local holder = block.helpTipHolder
    if not holder then
        holder = _G.CreateFrame("Frame", nil, block)
        holder:SetAllPoints(block)
        block.helpTipHolder = holder
    end
    local scale = block:GetEffectiveScale()
    if scale > 0 then
        holder:SetScale(1 / scale)
    end
    return holder
end
local function ShowBlockHelpTip(block)
    local info = block.helpTipInfo
    info.alignment = block.side == "right" and _G.HelpTip.Alignment.Right or _G.HelpTip.Alignment.Left
    return _G.HelpTip:Show(GetHelpTipHolder(block), info, block)
end
--[[ B403: Blizzard calls onHideCallback for every close, including our own
     HideBlockHelpTip when the alert's condition clears (a repair, the invites
     answered) and a hide of the block. Only the user's click on the close
     button (Acknowledge, acknowledged = true) keeps the alert away for the
     session; any other close leaves it free to show again on the next drop
     under 10% or the next pending invite. ]]
local function OnBlockHelpTipHidden(acknowledged, block)
    if acknowledged then
        block.alertHidden = true
    end
end
local function HideBlockHelpTip(block)
    if block.helpTipHolder then
        _G.HelpTip:Hide(block.helpTipHolder, block.helpTipInfo.text)
    end
end

local testCell = _G.UIParent:CreateFontString()
Scale.Point(testCell, "CENTER")
Scale.Size(testCell, 500, 20)
testCell:Hide()

local houseLevelFavorCache = {}

local iconFont
local TextTableCellProvider, TextTableCellPrototype, BaseCellPrototype
local function SetupTextTable()
    TextTableCellProvider, TextTableCellPrototype, BaseCellPrototype = qTip:CreateCellProvider()

    --[[ The text table renders inside a LibQTip tooltip, which is laid out in
        plain UI units from font objects (SystemFont_Shadow_Med1 etc.). All
        sizes here must be plain units too — running them through Scale.Value
        (physical pixels) inflated these tooltips by the pixel-scale factor
        relative to the font-driven blocks (B36). ]]
    local MAX_ROWS = 15
    local ROW_HEIGHT = 15
    local TABLE_WIDTH = 320 -- Minimum; the table grows to fit its columns
    -- Columns are sized to their content (B203), so the gap is the only space
    -- between values; at 2 a row read as one run-on string ("Silvermoon City
    -- Grumpster Hanshi alt") while the short headers looked spread out.
    local COLUMN_GAP = 8
    local MAX_TEXT_COLUMN = 150 -- Longer text truncates and shows on hover
    local numTables = 0
    local extData = {}

    local function GetColumnContentWidth(data, col)
        testCell:SetFontObject("SystemFont_Shadow_Med1")
        testCell:SetText(data.header.info[col])
        local width = testCell:GetStringWidth()
        for i = 1, #data do
            testCell:SetText(data[i].info[col] or "")
            width = max(width, testCell:GetStringWidth())
        end
        return width
    end

    local GTT_FrameLevel
    local function Cell_OnEnter(self)
        self.row:GetScript("OnEnter")(self.row)
        local text = self:GetTooltipText()
        if text then
            GTT_FrameLevel = _G.RealUI_InfobarTooltip:GetFrameLevel()
            _G.RealUI_InfobarTooltip:SetFrameLevel(1000)
            _G.RealUI_InfobarTooltip:SetOwner(self, "ANCHOR_TOP")
            _G.RealUI_InfobarTooltip:SetText(text)
            _G.RealUI_InfobarTooltip:Show()
        end
    end
    local function Cell_OnLeave(self)
        self.row:GetScript("OnLeave")(self.row)
        if GTT_FrameLevel and _G.RealUI_InfobarTooltip:IsShown() then
            _G.RealUI_InfobarTooltip:SetFrameLevel(GTT_FrameLevel)
            _G.RealUI_InfobarTooltip:Hide()
        end
    end

    local function UpdateScroll(self)
        Infobar:debug("UpdateScroll", self:GetDebugName(), self:GetName())
        local offset = _G.FauxScrollFrame_GetOffset(self) or 0
        local data = self.textTable.data
        local header = self.textTable.header
        Infobar:debug("offset", offset)
        for i = 1, MAX_ROWS do
            local index = offset + i
            local row = self.textTable.rows[i]
            Infobar:debug("row", i, index)
            if i > #data then
                row:Hide()
            else
                -- B255: the table frames are shared (Guild, Currency, ...). A
                -- table with fewer columns left the last one's extra cells on
                -- the row, so Guild ranks and notes showed in Currency.
                local numColumns = #data.header.justify
                for col = numColumns + 1, #row do
                    row[col]:Hide()
                end
                for col = 1, numColumns do
                    local cell = row[col]
                    if not cell then
                        cell = _G.CreateFrame("Button", "$parentCell"..col, row)
                        cell:SetID(col)
                        cell:SetPoint("TOP")
                        cell:SetPoint("BOTTOM")
                        cell:SetPoint("LEFT", header[col])
                        cell:SetPoint("RIGHT", header[col])
                        cell.row = row
                        row[col] = cell

                        local text = cell:CreateFontString(nil, "ARTWORK")
                        text:SetFontObject("SystemFont_Shadow_Med1")
                        text:SetJustifyH(data.header.justify[col])
                        text:SetAllPoints()
                        cell:SetFontString(text)
                        cell:SetPushedTextOffset(0, 0)

                        cell:SetScript("OnClick", function(c)
                            c.row:GetScript("OnClick")(c.row)
                        end)
                    end
                    -- set every time: a reused cell kept the other table's
                    cell:GetFontString():SetJustifyH(data.header.justify[col])
                    cell:Show()
                    local rowData = data[index]
                    if rowData then
                        rowData.id = i
                        row.meta = rowData.meta
                        cell.GetTooltipText = data.cellGetTooltipText
                        cell:SetText(rowData.info[col])
                        cell:SetScript("OnEnter", Cell_OnEnter)
                        cell:SetScript("OnLeave", Cell_OnLeave)
                    else
                        cell:SetText("")
                        cell:SetScript("OnEnter", nil)
                        cell:SetScript("OnLeave", nil)
                    end
                end
                row:Show()
            end
        end

        self:Show()
        local numToDisplay = min(MAX_ROWS, #data)
        local scrollFrameHeight = (#data - numToDisplay) * ROW_HEIGHT
        if ( scrollFrameHeight < 0 ) then
            scrollFrameHeight = 0
        end

        local scrollBar = self.ScrollBar
        scrollBar:SetMinMaxValues(0, scrollFrameHeight)
        scrollBar:SetValueStep(ROW_HEIGHT)
        scrollBar:SetStepsPerPage(numToDisplay - 1)

        -- Arrow button handling
        local scrollUpButton = scrollBar.ScrollUpButton
        local scrollDownButton = scrollBar.ScrollDownButton

        if ( scrollBar:GetValue() == 0 ) then
            scrollUpButton:Disable()
        else
            scrollUpButton:Enable()
        end
        if ((scrollBar:GetValue() - scrollFrameHeight) == 0) then
            scrollDownButton:Disable()
        else
            scrollDownButton:Enable()
        end

        return (numToDisplay + 1) * ROW_HEIGHT
    end

    do --[[ Sort ]]--
        -- Default sort handler for columns.
        -- Uses Lua's less-than operator.  Nil values are sorted as empty strings.
        -- @param val1  Element value for row 1.
        -- @param val2  Element value for row 2.
        -- @param row1..row2  Row tables being compared.
        -- @return True/false if val1 is less/greater than val2, or nil if they are equal.
        local function SortSimple(val1, val2 --[[, row1, row2]])
            if val1 ~= val2 then
                return val1 < val2
            end
        end


        local sortHandler, sortColumn, sortInverted
        -- Compare function for table.sort that supports inversion and custom sort handlers.
        local function Compare(row1, row2)
            Infobar:debug("Compare1", row1.info[sortColumn])
            Infobar:debug("Compare2", row2.info[sortColumn])
            local result

            Infobar:debug("sortInverted", sortInverted)
            if sortInverted then -- Flip the sorthandler's args
                result = sortHandler(row2.info[sortColumn], row1.info[sortColumn], row2, row1)
            else
                result = sortHandler(row1.info[sortColumn], row2.info[sortColumn], row1, row2)
            end

            if result ~= nil then -- Not equal
                return result
            else -- Equal
                return row1.id < row2.id -- Fall back on previous row order
            end
        end

        local function OnUpdate(self, ...)
            Infobar:debug("textTable:OnUpdate", ...)
            self:SetScript("OnUpdate", nil)
            local data = self.data

            if extData[data].sortColumn and #data > 0 then
                sortColumn = extData[data].sortColumn:GetID()
                Infobar:debug("Header_OnClick", sortColumn, data)


                sortInverted = extData[data].sortInverted
                if data.header.sort then
                    sortHandler = data.header.sort[sortColumn]
                    if sortHandler == true then
                        sortHandler = SortSimple -- Less-than operator
                    end
                else
                    sortHandler = SortSimple
                end

                sort(data, Compare)
                UpdateScroll(self.scrollArea)
            end
        end

        function TextTableCellPrototype:SetSort(header, inverted)
            Infobar:debug("CellProto:SetSort", header:GetID(), inverted)
            local textTable = self.textTable
            local data = textTable.data
            if extData[data].sortColumn ~= header then
                extData[data].sortColumn, extData[data].sortInverted = header, inverted or false

                if header then
                    textTable:SetScript("OnUpdate", OnUpdate)
                end
            elseif header then -- Selected same sort column
                if inverted == nil then -- Unspecified, flip inverted status
                    inverted = not extData[data].sortInverted
                end

                extData[data].sortInverted = inverted
                textTable:SetScript("OnUpdate", OnUpdate)
            end
        end
    end

    function TextTableCellPrototype:SetRowOnClick(func)
        for index = 1, MAX_ROWS do
            local row = self.textTable.rows[index]
            row:SetScript("OnClick", func)
        end
    end

    function TextTableCellPrototype:OnCreation()
        Infobar:debug("CellProto:OnCreation")

        -- Initialize the base Cell fields (ColSpan, LeftPadding, RightPadding, FontString, etc.)
        BaseCellPrototype.OnCreation(self)

        if not self.textTable then
            numTables = numTables + 1
            local textTable = _G.CreateFrame("Frame", "IL_TextTable"..numTables, self)
            textTable:SetPoint("TOPLEFT")
            textTable:SetPoint("BOTTOMRIGHT")
            textTable:EnableMouse(true)

            --[[ Test BG
            local test = textTable:CreateTexture(nil, "BACKGROUND")
            test:SetColorTexture(1, 1, 1, 0.5)
            test:SetAllPoints(textTable)]]

            textTable.header = _G.CreateFrame("Frame", "$parentHeader", textTable)
            textTable.header:SetPoint("TOPLEFT")
            textTable.header:SetPoint("RIGHT")
            textTable.header:SetHeight(ROW_HEIGHT)

            local line = textTable:CreateTexture(nil, "BACKGROUND")
            line:SetColorTexture(1, 1, 1)
            line:SetPoint("TOPLEFT", textTable.header, "BOTTOMLEFT", 0, -5)
            line:SetPoint("RIGHT")
            line:SetHeight(1)

            textTable.scrollArea = _G.CreateFrame("ScrollFrame", "$parentScroll", textTable, "FauxScrollFrameTemplate")
            textTable.scrollArea:SetPoint("TOPLEFT", line, 0, -5)
            textTable.scrollArea:SetPoint("BOTTOMRIGHT")
            textTable.scrollArea:SetScript("OnVerticalScroll", function(scroll, offset)
                _G.FauxScrollFrame_OnVerticalScroll(scroll, offset, ROW_HEIGHT, UpdateScroll)
            end)
            textTable.scrollArea.textTable = textTable

            local prev = textTable.scrollArea
            textTable.rows = {}
            for index = 1, MAX_ROWS do
                local row = _G.CreateFrame("Button", "$parentRow"..index, textTable)
                if index == 1 then
                    row:SetPoint("TOPLEFT", prev)
                else
                    row:SetPoint("TOPLEFT", prev, "BOTTOMLEFT")
                end
                row:SetPoint("RIGHT")
                row:SetHeight(ROW_HEIGHT)
                row:SetScript("OnEnter", function(r)
                    r.highlight:Show()
                end)
                row:SetScript("OnLeave", function(r)
                    r.highlight:Hide()
                end)

                local highlight = row:CreateTexture(nil, "BACKGROUND")
                local r, g, b = RealUI.charInfo.class.color:GetRGB()
                highlight:SetColorTexture(r, g, b, 0.25)
                highlight:SetAllPoints()
                highlight:Hide()
                row.highlight = highlight

                textTable.rows[index] = row
                prev = row
            end

            self.textTable = textTable
        end
    end

    function TextTableCellPrototype:SetupCell(tooltip, data, justification, font, r, g, b)
        Infobar:debug("CellProto:SetupCell")
        if not self.textTable then
            self:OnCreation()
        end
        local textTable = self.textTable
        local width = data.width or TABLE_WIDTH
        extData[data] = extData[data] or {}
        textTable.data = data

        local filler
        local headerRow, headerData = textTable.header, data.header
        local numColumns = #headerData.info
        local totalWidth = COLUMN_GAP * (numColumns - 1)
        for col = 1, numColumns do
            local header = headerRow[col]
            if not header then
                header = _G.CreateFrame("Button", nil, headerRow)
                header:SetID(col)
                header:SetPoint("TOP", 0, -4)
                header:SetPoint("BOTTOM")
                if col == 1 then
                    header:SetPoint("LEFT")
                else
                    header:SetPoint("LEFT", headerRow[col-1], "RIGHT", COLUMN_GAP, 0)
                end

                header.text = header:CreateFontString(nil, "ARTWORK")
                header.text:SetFontObject("SystemFont_Shadow_Med1")
                header.text:SetTextColor(Color.orange:GetRGB())
                header.text:SetAllPoints()

                local hR, hG, hB = RealUI.charInfo.class.color:GetRGB()
                local highlight = header:CreateTexture(nil, "ARTWORK")
                highlight:SetColorTexture(hR, hG, hB)
                highlight:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -5)
                highlight:SetPoint("RIGHT")
                highlight:SetHeight(3)
                header:SetHighlightTexture(highlight)
                header.hl = highlight

                header.textTable = textTable
                headerRow[col] = header
            end
            if headerData.sort then
                header.hl:Show()
                header:SetScript("OnClick", function(btn)
                    _G.PlaySound(_G.SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
                    self:SetSort(btn)
                end)
            else
                header.hl:Hide()
            end
            header:Show()
            header.text:SetText(headerData.info[col])
            header.text:SetJustifyH(headerData.justify[col])

            -- "FIT" and "FILL" columns take their full content. A number is the
            -- column's minimum share of the table, and its text is capped.
            local size = headerData.size[col]
            local columnWidth = GetColumnContentWidth(data, col)
            if size == "FILL" then
                filler = header
            elseif size ~= "FIT" then
                columnWidth = max(width * size, min(columnWidth, MAX_TEXT_COLUMN))
            end

            header:SetWidth(columnWidth)
            totalWidth = totalWidth + columnWidth
            Infobar:debug("Width", col, columnWidth, totalWidth)
        end

        -- B255: hide header columns left over from a wider table
        for col = numColumns + 1, #headerRow do
            headerRow[col]:Hide()
        end

        -- data.width is a minimum. Report the real total, because the tooltip
        -- clips anything past the width this cell gives it.
        if totalWidth < width then
            filler:SetWidth(filler:GetWidth() + width - totalWidth)
        else
            width = totalWidth
        end

        Infobar:debug("Sort", extData[data].sortColumn, extData[data].sortInverted)
        if extData[data].sortColumn then
            self:SetSort(extData[data].sortColumn, extData[data].sortInverted)
        elseif data.defaultSort then
            self:SetSort(headerRow[data.defaultSort])
        end

        if data.rowOnClick then
            self:SetRowOnClick(data.rowOnClick)
        end

        UpdateScroll(textTable.scrollArea)
        textTable:Show()

        -- Compute actual content extent: header + separator gap + visible rows.
        -- ROW_HEIGHT is per-row, scrollArea sits at offset (ROW_HEIGHT + 11) below textTable top
        -- (header height + 5 px gap + 1 px line + 5 px gap).
        local numToDisplay = min(MAX_ROWS, #data)
        local actualHeight = ROW_HEIGHT + 11 + numToDisplay * ROW_HEIGHT

        self.cellWidth = width
        self.cellHeight = actualHeight

        -- Push the computed size up to the row/column layout. The default OnContentChanged
        -- uses self:GetSize(), which we override below to report textTable dimensions.
        self:OnContentChanged()

        return width, actualHeight
    end

    function TextTableCellPrototype:GetSize()
        if self.cellWidth and self.cellHeight then
            return self.cellWidth, self.cellHeight
        end
        return BaseCellPrototype.GetSize(self)
    end

    function TextTableCellPrototype:OnRelease()
        Infobar:debug("CellProto:OnRelease")
        if self.textTable then
            local headerRow = self.textTable.header
            for col = 1, #headerRow do
                headerRow[col]:SetScript("OnClick", nil)
            end

            for index = 1, MAX_ROWS do
                local row = self.textTable.rows[index]
                row:SetScript("OnClick", nil)
                for col = 1, #headerRow do
                    local cell = row[col]
                    if cell then
                        cell:SetScript("OnEnter", nil)
                        cell:SetScript("OnLeave", nil)
                    end
                end
            end
            self.textTable:Hide()
        end

        self.cellWidth = nil
        self.cellHeight = nil

        -- Reset the base Cell fields (ColSpan, padding, FontString, etc.) so the Cell can be reused.
        BaseCellPrototype.OnRelease(self)
    end

    function TextTableCellPrototype:GetContentHeight()
        Infobar:debug("CellProto:GetContentHeight")
        if self.cellHeight then
            return self.cellHeight
        end
        if self.textTable then
            return self.textTable:GetHeight()
        end
        return 0
    end
end

local function SetupTooltip(tooltip, block)
    tooltip:SetDefaultHeadingFont("Fancy16Font")
    tooltip:SetDefaultFont("SystemFont_Shadow_Med1")

    -- LibQTip's SmartAnchorTo falls back to SetPoint("TOPLEFT", "BOTTOMLEFT")
    -- when the anchor frame has no resolved position, which anchors the tooltip
    -- to nothing. UpdateLayout then errors on a nil GetTop(). Anchor to the bar
    -- instead if the block isn't placed.
    if block:GetCenter() then
        tooltip:SmartAnchorTo(block)
    else
        tooltip:ClearAllPoints()
        tooltip:SetPoint("BOTTOM", Infobar.frame or _G.UIParent, "TOP")
    end

    tooltip:SetAutoHideDelay(0.10, block)
    --RealUI.RegisterModdedFrame(tooltip)
    block.tooltip = tooltip
end

--[[
do -- template
    LDB:NewDataObject("test", {
        name = "Test",
        type = "RealUI",
        icon = fa["group"],
        iconFont = iconFont,
        text = "TEST 1 test",
        value = 1,
        suffix = "test",
        OnEnter = function(block, ...)
            if qTip:IsAcquired(block) then return end
            --Infobar:debug("Test: OnEnter", block.side, ...)

            local tooltip = qTip:Acquire(block, 2, "LEFT", "RIGHT")
            SetupTooltip(tooltip, block)
            local lineNum, colNum

            tooltip:AddHeader("Header")
            tooltip:AddLine("Left", "Right")

            tooltip:Show()
        end,
    })
end
--]]

local nameMatch = [=[|cff%x%x%x%x%x%x(.*)|r]=]
local CreateTextureMarkup do
    local textureEscape = "|T%s:%d:%d:0:0:%d:%d:%d:%d:%d:%d|t"
    local textureEscapeColor = "|T%s:%d:%d:0:0:%d:%d:%d:%d:%d:%d:%d:%d:%d|t"
    function CreateTextureMarkup(file, fileWidth, fileHeight, width, height, left, right, top, bottom, r, g, b)
        if r and g and b then
            return textureEscapeColor:format(
                file,
                height,
                width,
                fileWidth,
                fileHeight,
                left * fileWidth,
                right * fileWidth,
                top * fileHeight,
                bottom * fileHeight,
                r, g, b
            )
        else
            return textureEscape:format(
                file,
                height,
                width,
                fileWidth,
                fileHeight,
                left * fileWidth,
                right * fileWidth,
                top * fileHeight,
                bottom * fileHeight
            )
        end
    end
end


function Infobar:CreateBlocks()
    local dbc = Infobar.db.char

    if not TextTableCellPrototype then
        iconFont = {
            font = fa.path,
            outline = Infobar:GetFontOutline()
        }

        SetupTextTable()
    end

    -- TODO: when Blizz fixes the issues with textures not showing, use these.
    --local leftClick = CreateTextureMarkup([[Interface\TutorialFrame\UI-TUTORIAL-FRAME]], 512, 512, 14, 16, 0.0019531, 0.1484375, 0.4257813, 0.6210938)
    --local rightClick = CreateTextureMarkup([[Interface\TutorialFrame\UI-TUTORIAL-FRAME]], 512, 512, 14, 16, 0.0019531, 0.1484375, 0.6269531, 0.8222656)

    --[[ Static Blocks ]]--
    do  -- Start
        local guildText
        if _G.C_Club.IsEnabled() then
            guildText = _G.GUILD_AND_COMMUNITIES
        elseif _G.IsInGuild() then
            guildText = _G.GUILD
        else
            guildText = _G.LOOKINGFORGUILD
        end

        local function ToggleUI(this, arg1, arg2, isChecked)
            if _G.InCombatLockdown() then return end

            local toggle = _G[arg1]
            if toggle then
                toggle(arg2)
            end
        end

        local menuList = {
            {text = L["Start_Config"],
                func = function() RealUI.LoadConfig("HuD") end,
            },
            {text = L["General_Lock"],
                func = function()
                    if Infobar.locked then
                        Infobar:Unlock()
                    else
                        Infobar:Lock()
                    end
                end,
                checked = function() return Infobar.locked end,
            },
            {isSpacer = true},
            {text = _G.MicroButtonTooltipText(_G.CHARACTER_BUTTON, "TOGGLECHARACTER0"),
                func = ToggleUI,
                arg1 = "ToggleCharacter",
                arg2 = "PaperDollFrame",
            },
            {text = _G.MicroButtonTooltipText(_G.PROFESSIONS_BUTTON, "ToggleProfessionsBook"),
                func =  function()
                    if _G.InCombatLockdown() then return end
                    _G.ToggleProfessionsBook()
                end,
            },
            {text = _G.MicroButtonTooltipText(_G.SPELLBOOK_BUTTON, "TOGGLESPELLBOOK"),
                func = function()
                    if _G.InCombatLockdown() then return end
                    _G.PlayerSpellsUtil.TogglePlayerSpellsFrame(_G.PlayerSpellsUtil.FrameTabs.SpellBook)
                end,
                disabled = function( ... )
                    return not _G.C_SpecializationInfo.CanPlayerUseTalentSpecUI()
                end,
            },
            {text = _G.MicroButtonTooltipText(_G.TALENTS, "TOGGLETALENTS"),
                func = function()
                    if _G.InCombatLockdown() then return end
                    _G.PlayerSpellsUtil.TogglePlayerSpellsFrame(_G.PlayerSpellsUtil.FrameTabs.ClassTalents)
                end,
                disabled = function( ... )
                    return not _G.C_SpecializationInfo.CanPlayerUseTalentSpecUI()
                end,
            },
            {text = "Calendar",
                func = ToggleUI,
                arg1 = "ToggleCalendar",
            },
            {text = _G.MicroButtonTooltipText(_G.ACHIEVEMENT_BUTTON, "TOGGLEACHIEVEMENT"),
                func = ToggleUI,
                arg1 = "ToggleAchievementFrame",
            },
            {text = _G.MicroButtonTooltipText(_G.QUESTLOG_BUTTON, "TOGGLEQUESTLOG"),
                func = ToggleUI,
                arg1 = "ToggleQuestLog",
            },
            {text = _G.MicroButtonTooltipText(guildText, "TOGGLEGUILDTAB"),
                func = ToggleUI,
                arg1 = "ToggleGuildFrame",
                disabled = _G.IsCommunitiesUIDisabledByTrialAccount,
            },
            {text = _G.MicroButtonTooltipText(_G.SOCIAL_BUTTON, "TOGGLESOCIAL"),
                func = ToggleUI,
                arg1 = "ToggleFriendsFrame",
                arg2 = 1,
            },
            {text = _G.MicroButtonTooltipText(_G.DUNGEONS_BUTTON, "TOGGLEGROUPFINDER"),
                func = ToggleUI,
                arg1 = "PVEFrame_ToggleFrame",
                disabled = function( ... )
                    return not (_G.C_LFGInfo.CanPlayerUseGroupFinder() and RealUI.charInfo.faction ~= "Neutral")
                end,
            },
            {text = _G.MicroButtonTooltipText(_G.COLLECTIONS, "TOGGLECOLLECTIONS"),
                func = ToggleUI,
                arg1 = "ToggleCollectionsJournal",
            },
            {text = _G.MicroButtonTooltipText(_G.ADVENTURE_JOURNAL, "TOGGLEENCOUNTERJOURNAL"),
                func = ToggleUI,
                arg1 = "ToggleEncounterJournal",
            },
            {text = _G.MicroButtonTooltipText(_G.HOUSING_MICRO_BUTTON or "", "TOGGLEHOUSINGUI"),
                requires = "HousingFramesUtil",
                func =  function()
                    if _G.InCombatLockdown() then return end
                    _G.HousingFramesUtil.ToggleHousingDashboard()
                end,
            },
            {text = _G.BLIZZARD_STORE,
                func = function()
                    if _G.InCombatLockdown() then return end
                    -- C_StorePublic.EventStoreUISetShown is protected so ToggleStoreUI taints.
                    -- For the new CatalogShop, skip straight to SetAttribute which runs secure.
                    if _G.C_CatalogShop and _G.C_CatalogShop.IsShop2Enabled() then
                        local isShown = _G.CatalogShopInboundInterface.IsShown()
                        if not isShown then
                            _G.securecall("CloseAllWindows")
                        end
                        _G.CatalogShopFrame:SetAttribute("action", isShown and "Hide" or "Show")
                    else
                        _G.securecall("ToggleStoreUI")
                    end
                end,
                disabled = function( ... )
                    return ((not _G.C_StorePublic.IsEnabled()) or _G.IsTrialAccount())
                end,
            },
            {text = _G.HELP_BUTTON,
                func = ToggleUI,
                arg1 = "ToggleHelpFrame",
            },
            {isSpacer = true},
            {text = _G.CANCEL,
                func = function() MenuFrame:CloseAll() end,
            },
        }

        -- Drop entries whose Blizzard side is not there. On WoW Forever
        -- Blizzard_EncounterJournal, Blizzard_GroupFinder (the vanilla-style
        -- replacement has no PVEFrame_ToggleFrame) and the Housing addons never
        -- load, so their toggles are nil. None of these are LoadOnDemand on
        -- retail, so at this point absence means "not on this client".
        for i = #menuList, 1, -1 do
            local entry = menuList[i]
            if (entry.arg1 and not _G[entry.arg1]) or (entry.requires and not _G[entry.requires]) then
                _G.tremove(menuList, i)
            end
        end

        local errors
        local function ShowBugIcon(block, callback, errorObject)
            if not errorObject then return end

            --[[errorObject = {
                message = sanitizedMessage,
                stack = table.concat(tmp, "\n"),
                locals = inCombat and "" or debuglocals(3),
                session = addon:GetSessionId(),
                time = date("%Y/%m/%d %H:%M:%S"),
                counter = 1,
            }]]

            if not block.dataObj.value then
                Infobar:debug("insert error line", #menuList)
                tinsert(menuList, 3, {
                    text = _G.SHOW_LUA_ERRORS,
                    func = function() _G.RealUI_ErrorFrame:ShowError() end,
                })

                block.dataObj.icon = fa["bug"]
                block.dataObj.iconR, block.dataObj.iconG, block.dataObj.iconB = Color.red:GetRGB()
            end
            block.dataObj.value = #errors
        end

        LDB:NewDataObject("start", {
            name = L["Start"],
            type = "RealUI",
            icon = fa["bars"],
            iconFont = iconFont,
            OnEnable = function(block)
                -- Absent when BugGrabber's own load bailed (see RealUI_Bugs).
                if not _G.BugGrabber then return end
                errors = _G.BugGrabber:GetDB()
                ShowBugIcon(block, "OnEnable", errors[#errors])

                local function OnBugGrabbed()
                    errors = _G.BugGrabber:GetDB()
                    ShowBugIcon(block, "BugGrabber.BugGrabbed", errors[#errors])
                end
                -- B274: RealUI_Bugs' own list, not Blizzard's EventRegistry;
                -- a standalone !BugGrabber only has the latter.
                if _G.BugGrabber.AddListener then
                    _G.BugGrabber:AddListener(block, OnBugGrabbed)
                else
                    _G.EventRegistry:RegisterCallback("BugGrabber.BugGrabbed", OnBugGrabbed, block)
                end
            end,
            OnEnter = function(block, ...)
                MenuFrame:Open(block, "TOPLEFT", menuList)
            end,
            OnLeave = function(block, ...)
                MenuFrame:CloseAll()
            end,
        })
    end

    do  -- Clock
        local function RetrieveTime(isMilitary, isLocal)
            local timeFormat, hour, min, suffix
            if isLocal then
                hour, min = tonumber(date("%H")), tonumber(date("%M"))
            else
                hour, min = _G.GetGameTime()
            end
            if isMilitary then
                timeFormat = _G.TIMEMANAGER_TICKER_24HOUR
                suffix = ""
            else
                timeFormat = _G.TIMEMANAGER_TICKER_12HOUR
                if hour >= 12 then
                    suffix = _G.TIMEMANAGER_PM
                    if hour > 12 then
                        hour = hour - 12
                    end
                else
                    suffix = _G.TIMEMANAGER_AM
                    if hour == 0 then
                        hour = 12
                    end
                end
            end
            return timeFormat, hour, min, suffix
        end

        -- B304: on WoW Forever the clock shows day or night as its icon, in
        -- place of Camelot's minimap badge (MinimapAdv hides that while this
        -- shows). A block only gets an icon if it has one when it is built,
        -- so the icon is set here; retail keeps the clock without one.
        local isForever = RealUI.isForever
        local function SetDielIcon(dataObj, isDayTime)
            dataObj.icon = isDayTime and fa["sun-o"] or fa["moon-o"]
        end
        local clockEvents = {
            "CALENDAR_UPDATE_EVENT_LIST",
        }
        if isForever then
            tinsert(clockEvents, "DIEL_CYCLE_CHANGED")
        end

        LDB:NewDataObject("clock", {
            name = _G.TIMEMANAGER_TITLE,
            type = "RealUI",
            icon = isForever and fa["sun-o"] or nil,
            iconFont = isForever and iconFont or nil,
            value = 1,
            suffix = "",
            OnEnable = function(block)
                Infobar:debug("clock: OnEnable", block.side)
                if isForever then
                    SetDielIcon(block.dataObj, _G.C_DateAndTime.IsDayTime())
                end
                local function setTimeOptions()
                    block.isMilitary = _G.GetCVar("timeMgrUseMilitaryTime") == "1"
                    block.isLocal = _G.GetCVar("timeMgrUseLocalTime") == "1"
                end
                _G.hooksecurefunc("TimeManager_ToggleTimeFormat", setTimeOptions)
                _G.hooksecurefunc("TimeManager_ToggleLocalTime", setTimeOptions)
                setTimeOptions(block)

                block.helpTipInfo = {
                    text = _G.GAMETIME_TOOLTIP_CALENDAR_INVITES,
                    buttonStyle = _G.HelpTip.ButtonStyle.Close,
                    targetPoint = _G.HelpTip.Point.TopEdgeCenter,
                    onHideCallback = OnBlockHelpTipHidden,
                    callbackArg = block,
                }

                Infobar:ScheduleRepeatingTimer(function()
                    local timeFormat, hour, min, suffix = RetrieveTime(block.isMilitary, block.isLocal)
                    block.dataObj.value = timeFormat:format(hour, min)
                    block.dataObj.suffix = suffix
                end, 1)
            end,
            OnClick = function(block, ...)
                Infobar:debug("Clock: OnClick", block.side, ...)
                if _G.IsAltKeyDown() then
                    _G.ToggleTimeManager()
                else
                    if _G.C_AddOns.IsAddOnLoaded("GroupCalendar5") then
                        if _G.GroupCalendar.UI.Window:IsShown() then
                            _G.HideUIPanel(_G.GroupCalendar.UI.Window)
                        else
                            _G.ShowUIPanel(_G.GroupCalendar.UI.Window)
                        end
                    else
                        _G.ToggleCalendar()
                    end
                end
            end,
            OnEnter = function(block, ...)
                if qTip:IsAcquired(block) then return end
                --Infobar:debug("Clock: OnEnter", block.side, ...)

                local tooltip = qTip:Acquire(block, 3, "LEFT", "RIGHT")
                SetupTooltip(tooltip, block)

                tooltip:AddHeadingRow(_G.TIMEMANAGER_TOOLTIP_TITLE)

                -- Realm time
                local timeFormat, hour, min, suffix = RetrieveTime(block.isMilitary, false)
                tooltip:AddRow(_G.TIMEMANAGER_TOOLTIP_REALMTIME, timeFormat:format(hour, min) .. " " .. suffix)

                -- Local time
                timeFormat, hour, min, suffix = RetrieveTime(block.isMilitary, true)
                tooltip:AddRow(_G.TIMEMANAGER_TOOLTIP_LOCALTIME, timeFormat:format(hour, min) .. " " .. suffix)

                -- Date
                tooltip:AddRow(L["Clock_Date"], date("%b %d (%a)"))

                -- Invites
                if block.invites and block.invites > 0 then
                    tooltip:AddRow(" ")
                    tooltip:AddRow(L["Clock_CalenderInvites"], block.invites)
                end

                -- World Bosses
                local numSavedBosses = _G.GetNumSavedWorldBosses()
                if (_G.UnitLevel("player") >= 90) and (numSavedBosses > 0) then
                    tooltip:AddRow(" ")
                    local bossesHeader = tooltip:AddHeadingRow()
                    bossesHeader:GetCell(1):SetColSpan(2):SetText(_G.LFG_LIST_BOSSES_DEFEATED)
                    for i = 1, numSavedBosses do
                        local bossName, _, bossReset = _G.GetSavedWorldBossInfo(i)
                        tooltip:AddRow(bossName, _G.format(_G.SecondsToTimeAbbrev(bossReset)))
                    end
                end

                tooltip:AddRow(" ")

                local calRow = tooltip:AddRow()
                calRow:GetCell(1):SetColSpan(2):SetText(L["Clock_ShowCalendar"])
                calRow:GetCell(1):SetTextColor(Color.green:GetRGB())

                local timerRow = tooltip:AddRow()
                timerRow:GetCell(1):SetColSpan(2):SetText(L["Clock_ShowTimer"])
                timerRow:GetCell(1):SetTextColor(Color.green:GetRGB())

                tooltip:Show()
            end,
            OnEvent = function(block, event, ...)
                --Infobar:debug("Clock: OnEvent", event, ...)
                if event == "DIEL_CYCLE_CHANGED" then
                    SetDielIcon(block.dataObj, (...))
                    return
                end
                block.invites = _G.C_Calendar.GetNumPendingInvites()
                if block.invites > 0 and not block.alertHidden then
                    ShowBlockHelpTip(block)
                else
                    HideBlockHelpTip(block)
                end
            end,
            events = clockEvents,
        })
    end

    do -- Chromie Time
        LDB:NewDataObject("chromie", {
            name = "Chromie Time",
            type = "RealUI",
            icon = fa["clock-o"],
            iconFont = iconFont,
            text = "",
            OnEnable = function(block)
                Infobar:debug("Chromie: OnEnable", block.side)
                local function UpdateChromie()
                    local chromieData = _G.C_ChromieTime.GetChromieTimeExpansionOptions()
                    local activeName
                    for _, opt in ipairs(chromieData or {}) do
                        if opt and opt.alreadyOn then
                            activeName = opt.name
                            break
                        end
                    end

                    if activeName then
                        block.dataObj.value = 1
                        block.dataObj.text = activeName
                        block.dataObj.iconR, block.dataObj.iconG, block.dataObj.iconB = Color.green:GetRGB()
                    else
                        block.dataObj.value = 0
                        block.dataObj.text = ""
                        block.dataObj.iconR, block.dataObj.iconG, block.dataObj.iconB = 0.6, 0.6, 0.6
                    end
                end

                UpdateChromie()
                Infobar:ScheduleRepeatingTimer(UpdateChromie, 10)
            end,
            OnEnter = function(block, ...)
                if qTip:IsAcquired(block) then return end
                local tooltip = qTip:Acquire(block, 2, "LEFT", "RIGHT")
                SetupTooltip(tooltip, block)
                tooltip:AddHeadingRow("Chromie Time")
                local chromieData = _G.C_ChromieTime.GetChromieTimeExpansionOptions()
                for _, opt in ipairs(chromieData or {}) do
                    if opt then
                        if opt.alreadyOn then
                            tooltip:AddRow(opt.name, "|cff00ff00Active|r")
                        else
                            tooltip:AddRow(opt.name, "|cff999999Inactive|r")
                        end
                    end
                end
                tooltip:Show()
            end,
            OnClick = function(block, ...)
                if _G.IsShiftKeyDown() then
                    _G.ToggleCalendar()
                end
            end,
            OnEvent = function(block, event, ...)
                Infobar:debug("Chromie: OnEvent", event, ...)
                local chromieData = _G.C_ChromieTime.GetChromieTimeExpansionOptions()
                local activeName
                for _, opt in ipairs(chromieData or {}) do
                    if opt and opt.alreadyOn then
                        activeName = opt.name
                        break
                    end
                end

                if activeName then
                    block.dataObj.text = activeName
                    block.dataObj.iconR, block.dataObj.iconG, block.dataObj.iconB = Color.green:GetRGB()
                else
                    block.dataObj.text = ""
                    block.dataObj.iconR, block.dataObj.iconG, block.dataObj.iconB = 0.6, 0.6, 0.6
                end
            end,
            events = {
                "PLAYER_ENTERING_WORLD",
            },
        })
    end

    do -- Addon compartment (B306)
        --[[ Lists Blizzard's addon compartment (AddonCompartmentFrame, the
            minimap's small box with a count) and calls each entry's own
            handlers, with the arguments Blizzard's menu passes. Data only: it
            reads registeredAddons and never writes to it (Blizzard's menu
            sorts that table in place; this sorts a copy), and it calls no
            AddonCompartmentFrame method. Blizzard's own path runs these
            handlers insecure on purpose (forceinsecure for any non-secure
            addon), so calling them from here changes nothing secure.
            MinimapAdv hides the minimap box while this block is on. ]]
        local addons = {}
        local function SortAddons(a, b)
            local textA = _G.C_StringUtil.StripHyperlinks(a.text or "")
            local textB = _G.C_StringUtil.StripHyperlinks(b.text or "")
            return _G.strcmputf8i(textA, textB) < 0
        end
        local function GetAddons()
            wipe(addons)
            local frame = _G.AddonCompartmentFrame
            local registered = frame and frame.registeredAddons
            if registered then
                for _, addonData in ipairs(registered) do
                    tinsert(addons, addonData)
                end
                sort(addons, SortAddons)
            end
            return addons
        end
        local function SetCompartmentInInfobar(isOn)
            local MinimapAdv = RealUI:GetModule("MinimapAdv", true)
            if MinimapAdv and MinimapAdv.SetCompartmentInInfobar then
                MinimapAdv:SetCompartmentInInfobar(isOn)
            end
        end

        --[[ The arguments Blizzard's menu gives each handler (Menu.lua):
            func(data, menuInputData, menu), where data is nil (the
            compartment's CreateButton passes none) and menu is the menu proxy;
            funcOnEnter/funcOnLeave(frame, description). LibDBIcon reads
            description.text and hands `menu` to the broker's OnClick as its
            frame, so the stand-ins are the row (a frame) for the menu and a
            plain { text } table for the description (Blizzard keeps the
            button text in description.text, MenuUtil.lua). Each call goes
            through securecallfunction: an error in one addon's handler is
            still reported, but it cannot break this tooltip. ]]
        local descriptions = setmetatable({}, {__mode = "k"})
        local function GetDescription(addonData)
            local description = descriptions[addonData]
            if not description then
                description = {}
                descriptions[addonData] = description
            end
            description.text = addonData.text
            return description
        end
        local function Addon_OnMouseUp(row, addonData, button)
            if addonData.func then
                local menuInputData = {
                    context = _G.MenuInputContext and _G.MenuInputContext.MouseButton,
                    buttonName = button,
                }
                _G.securecallfunction(addonData.func, nil, menuInputData, row)
            end
        end
        local function Addon_OnEnter(row, addonData)
            if addonData.funcOnEnter then
                _G.securecallfunction(addonData.funcOnEnter, row, GetDescription(addonData))
            end
        end
        local function Addon_OnLeave(row, addonData)
            if addonData.funcOnLeave then
                _G.securecallfunction(addonData.funcOnLeave, row, GetDescription(addonData))
            end
        end
        local function IconMarkup(icon)
            if not icon then return "" end
            if _G.C_Texture.GetAtlasInfo(icon) then
                return _G.CreateAtlasMarkup(icon, 16, 16)
            end
            return ("|T%s:16:16|t"):format(icon)
        end

        LDB:NewDataObject("addons", {
            name = _G.ADDONS,
            type = "RealUI",
            icon = fa["puzzle-piece"],
            iconFont = iconFont,
            text = "",
            OnEnable = function(block)
                Infobar:debug("addons: OnEnable", block.side)
                block.dataObj.text = #GetAddons()
                SetCompartmentInInfobar(true)
            end,
            OnDisable = function(block)
                SetCompartmentInInfobar(false)
            end,
            OnEnter = function(block, ...)
                if qTip:IsAcquired(block) then return end

                local tooltip = qTip:Acquire(block, 2, "LEFT", "RIGHT")
                SetupTooltip(tooltip, block)

                local headingRow = tooltip:AddHeadingRow()
                headingRow:GetCell(1):SetColSpan(2):SetText(_G.ADDONS)

                local list = GetAddons()
                block.dataObj.text = #list
                if #list == 0 then
                    local row = tooltip:AddRow(_G.NONE)
                    row:SetTextColor(Color.grayLight:GetRGB())
                end
                for _, addonData in ipairs(list) do
                    local row = tooltip:AddRow(addonData.text or _G.UNKNOWN, IconMarkup(addonData.icon))
                    row:SetScript("OnMouseUp", Addon_OnMouseUp, addonData)
                    row:SetScript("OnEnter", Addon_OnEnter, addonData)
                    row:SetScript("OnLeave", Addon_OnLeave, addonData)
                end

                tooltip:Show()
            end,
            OnEvent = function(block, event, ...)
                -- Blizzard registers the TOC entries at PLAYER_ENTERING_WORLD
                block.dataObj.text = #GetAddons()
            end,
            events = {
                "PLAYER_ENTERING_WORLD",
            },
        })
    end

    --[[ Left ]]--
    local PlayerStatus = {
        [1] = CreateTextureMarkup(_G.FRIENDS_TEXTURE_AFK, 16, 16, 15, 15, 0, 0.9375, 0, 0.9375),
        [2] = CreateTextureMarkup(_G.FRIENDS_TEXTURE_DND, 16, 16, 15, 15, 0, 0.9375, 0, 0.9375),
    }

    -- B340: className is nilable in the FriendList and BattleNet APIs, and a
    -- friend's class may be one this client's class list lacks. Indexing
    -- CUSTOM_CLASS_COLORS[nil].colorStr can throw after qTip:Acquire, before
    -- Show. Fall back to grey instead.
    local function ClassColorStr(classFile)
        local color = classFile and _G.CUSTOM_CLASS_COLORS[classFile]
        return color and color.colorStr or "ffbfbfbf"
    end

    -- B340: a tooltip whose OnEnter errors before Show stays acquired but
    -- hidden. Its auto-hide timer is a child of the hidden tooltip, so it never
    -- runs, and every later hover returned at IsAcquired until a block event
    -- released it. Keep only a tooltip that is shown; rebuild any other.
    local function IsTooltipOpen(block)
        if not qTip:IsAcquired(block) then return false end
        if block.tooltip and block.tooltip:IsShown() then return true end
        qTip:Release(block.tooltip)
        return false
    end

    do  -- Guild Roster
        local RemoteChatStatus = {
            [0] = CreateTextureMarkup([[Interface\ChatFrame\UI-ChatIcon-ArmoryChat]], 16, 16, 15, 15, 0, 1, 0, 1, 73, 177, 73),
            [1] = CreateTextureMarkup([[Interface\ChatFrame\UI-ChatIcon-ArmoryChat-AwayMobile]], 16, 16, 15, 15, 0, 1, 0, 1),
            [2] = CreateTextureMarkup([[Interface\ChatFrame\UI-ChatIcon-ArmoryChat-BusyMobile]], 16, 16, 15, 15, 0, 1, 0, 1),
        }

        local NameSort do
            function NameSort(val1, val2, row1, row2)
                Infobar:debug("NameSort", strsplit("|", val1))
                val1 = val1:match(nameMatch)
                val2 = val2:match(nameMatch)
                Infobar:debug("Player1", val1)
                Infobar:debug("Player2", val2)

                local isMobile1 = row1.meta[2]
                local isMobile2 = row2.meta[2]
                if isMobile1 ~= isMobile2 then
                    if isMobile1 and not isMobile2 then
                        return false
                    elseif not isMobile1 and isMobile2 then
                        return true
                    end
                elseif val1 ~= val2 then
                    return val1 < val2
                end
            end
        end
        local RankSort, UpdateRanks do
            local rankTable = {}
            function UpdateRanks()
                for i = 1, _G.GuildControlGetNumRanks() do
                    rankTable[_G.GuildControlGetRankName(i)] = i
                end
            end

            function RankSort(val1, val2)
                if val1 ~= val2 then
                    -- B340: a rank missing from the table would compare nil < nil
                    return (rankTable[val1] or 0) < (rankTable[val2] or 0)
                end
            end
        end
        local NoteSort do
            function NoteSort(val1, val2)
                if val1 and val2 then
                    if val1 ~= val2 then
                        return val1 < val2
                    end
                else
                    if val1 and not val2 then
                        return true
                    elseif not val1 and val2 then
                        return false
                    end
                end
            end
        end

        local function Guild_OnClick(row, ...)
            local name = row.meta[1]
            if not name then return end

            if _G.IsAltKeyDown() then
                _G.C_PartyInfo.InviteUnit(name)
            else
                _G.SetItemRef("player:"..name, "|Hplayer:"..name.."|h["..name.."|h", "LeftButton")
            end
        end
        local function Guild_GetTooltipText(cell)
            Infobar:debug("Guild_GetTooltipText")
            if cell:GetTextWidth() > cell:GetWidth() then
                Infobar:debug("Guild_GetTooltipText true")
                return cell:GetText()
            end
        end

        local tableWidth = 320
        local guildData = {}
        local headerData = {
            sort = {
                NameSort, true, true, RankSort, NoteSort, NoteSort
            },
            info = {
                _G.NAME, _G.LEVEL_ABBR, _G.ZONE, _G.RANK, _G.LABEL_NOTE, _G.OFFICER_NOTE_COLON
            },
            justify = {
                "LEFT", "RIGHT", "LEFT", "LEFT", "LEFT", "LEFT"
            },
            size = {
                "FILL", "FIT", 0.2, "FIT", 0.2, 0.2
            }
        }

        LDB:NewDataObject("guild", {
            name = _G.GUILD,
            type = "RealUI",
            icon = fa["group"],
            iconFont = iconFont,
            text = 1,
            value = 1,
            suffix = "",
            OnEnable = function(block, ...)
                Infobar:debug("Guild: OnEnable", block.side, ...)
                if _G.IsInGuild() then
                    UpdateRanks()

                    if _G.GetNumGuildMembers() == 0 then
                        _G.C_GuildInfo.GuildRoster()
                    end
                else
                    local info = Infobar:GetBlockInfo(block.name, block.dataObj)
                    Infobar:HideBlock(block.name, block.dataObj, info)
                end
            end,
            OnClick = function(block, ...)
                Infobar:debug("Guild: OnClick", block.side, ...)
                if not _G.InCombatLockdown() then
                    _G.ToggleGuildFrame()
                end
            end,
            OnEnter = function(block, ...)
                if IsTooltipOpen(block) then return end
                --Infobar:debug("Guild: OnEnter", block.side, ...)
                UpdateRanks()

                local tooltip = qTip:Acquire(block, 1, "LEFT")
                SetupTooltip(tooltip, block)

                local gname = _G.GetGuildInfo("player")
                tooltip:AddHeadingRow(gname or _G.GUILD)

                local motd = _G.C_GuildInfo.GetMOTD()
                if motd and motd ~= "" then
                    local row = tooltip:AddRow()
                    row:GetCell(1):SetJustifyH("LEFT"):SetMaxWidth(tableWidth):SetText(motd)
                end

                wipe(guildData)
                guildData.width = tableWidth
                guildData.header = headerData
                guildData.defaultSort = 4
                guildData.rowOnClick = Guild_OnClick
                guildData.cellGetTooltipText = Guild_GetTooltipText
                for i = 1, _G.GetNumGuildMembers() do
                    local fullName, rank, _, lvl, _, zone, note, offnote, isOnline, status, class, _, _, isMobile = _G.GetGuildRosterInfo(i)
                    if fullName and (isOnline or isMobile) then
                        -- Remove server from name
                        local name = _G.Ambiguate(fullName, "guild")

                        -- Class color names
                        name = _G.PLAYER_CLASS_NO_SPEC:format(ClassColorStr(class), name)

                        -- Tags (B340: an unknown or nil status adds none)
                        if isMobile then
                            zone = _G.REMOTE_CHAT
                            name = (RemoteChatStatus[status] or RemoteChatStatus[0]) .. name
                        elseif status and PlayerStatus[status] then
                            name = PlayerStatus[status] .. name
                        end

                        -- Difficulty color levels
                        if lvl then
                            lvl = ("|c%s%d|r"):format(RealUI.GetColorString(_G.GetQuestDifficultyColor(lvl)), lvl)
                        else
                            lvl = ""
                        end

                        if note == "" then note = nil end
                        if offnote == "" then offnote = nil end

                        tinsert(guildData, {
                            id = i,
                            info = {
                                name, lvl, zone, rank, note, offnote
                            },
                            meta = {
                                fullName, isMobile
                            }
                        })
                    end
                end

                local row = tooltip:AddRow()
                row:GetCell(1, TextTableCellProvider):SetupCell(tooltip, guildData, "LEFT")

                tooltip:AddRow(" ")
                local hintRow = tooltip:AddRow(L["GuildFriend_WhisperInvite"]:format(_G[_G.GetDisplayedInviteType()]))
                hintRow:SetTextColor(Color.green:GetRGB())

                tooltip:Show()
            end,
            OnEvent = function(block, event, ...)
                Infobar:debug("Guild: OnEvent", event, ...)
                if event == "GUILD_RANKS_UPDATE" then
                    UpdateRanks()
                else
                    if event == "GUILD_ROSTER_UPDATE" then
                        local canRequestRosterUpdate = ...
                        if canRequestRosterUpdate then
                            _G.C_GuildInfo.GuildRoster()
                        end
                    end

                    local isVisible, isInGuild = block:IsVisible(), _G.IsInGuild()
                    if isVisible and not isInGuild then
                        local info = Infobar:GetBlockInfo(block.name, block.dataObj)
                        Infobar:HideBlock(block.name, block.dataObj, info)
                    elseif not isVisible and isInGuild then
                        local info = Infobar:GetBlockInfo(block.name, block.dataObj)
                        Infobar:ShowBlock(block.name, block.dataObj, info)
                    end
                    _G.C_GuildInfo.GuildRoster()
                    _G.SetGuildRosterShowOffline(true)
                    local total, online = _G.GetNumGuildMembers()
                    block.dataObj.value = online
                    block.dataObj.suffix = "("..total..")"
                end
            end,
            events = {
                "PLAYER_GUILD_UPDATE",
                "GUILD_ROSTER_UPDATE",
                "GUILD_RANKS_UPDATE",
                "GUILD_MOTD",
            },
        })
    end

    do  -- Friends
        local nameFormat = "|cff%s%s|r |c%s(%s)|r"
        local bnetFriendColor = ("%.2x%.2x%.2x"):format(_G.FRIENDS_BNET_NAME_COLOR.r * 255, _G.FRIENDS_BNET_NAME_COLOR.g * 255, _G.FRIENDS_BNET_NAME_COLOR.b * 255)
        local NameSort do
            function NameSort(val1, val2, row1, row2)
                local index1 = row1.meta[1]
                local index2 = row2.meta[1]
                if index1 ~= index2 then
                    return index1 < index2
                end
            end
        end
        local LevelSort do
            function LevelSort(val1, val2, row1, row2)
                local lvl1 = row1.meta[2]
                local lvl2 = row2.meta[2]
                if lvl1 and lvl2 then
                    return lvl1 < lvl2
                else
                    if lvl1 and not lvl2 then
                        return true
                    elseif not lvl1 and lvl2 then
                        return false
                    end
                end
            end
        end
        local NoteSort do
            function NoteSort(val1, val2)
                if val1 and val2 then
                    return val1 < val2
                else
                    if val1 and not val2 then
                        return true
                    elseif not val1 and val2 then
                        return false
                    end
                end
            end
        end

        local function Friends_OnClick(row, ...)
            local name = row.meta[3]
            if not name[1] then return end

            if _G.IsAltKeyDown() then
                if name[3] then
                    -- B262: a Battle.net friend is invited by game account, the way
                    -- Blizzard's friends list does (FriendsFrame_InviteOrRequestToJoin:
                    -- invite or request to join). name[1] is display text with no realm,
                    -- so InviteUnit could not reach a friend on another realm.
                    if name[6] and name[4] and name[5] and _G.FriendsFrame_InviteOrRequestToJoin then
                        _G.FriendsFrame_InviteOrRequestToJoin(name[4], name[5])
                    end
                else
                    _G.C_PartyInfo.InviteUnit(name[1])
                end
            elseif name[3] then
                _G.SetItemRef("BNplayer:"..name[2]..":"..name[3], "|HBNplayer:"..name[2].."|h["..name[2].."|h", "LeftButton")
            else
                _G.SetItemRef("player:"..name[1], "|Hplayer:"..name[1].."|h["..name[1].."]|h", "LeftButton")
            end
        end
        local function Friends_GetTooltipText(cell)
            Infobar:debug("Friends_GetTooltipText")
            if cell:GetTextWidth() > cell:GetWidth() then
                Infobar:debug("Friends_GetTooltipText true")
                return cell:GetText()
            end
        end

        local ClassLookup, tableWidth = {}, 300
        local friendsData = {}
        local headerData = {
            sort = {
                NameSort, LevelSort, true, NoteSort
            },
            info = {
                _G.NAME, _G.LEVEL_ABBR, _G.STATUS, _G.LABEL_NOTE
            },
            justify = {
                "LEFT", "RIGHT", "LEFT", "LEFT"
            },
            size = {
                "FILL", "FIT", 0.2, 0.2
            }
        }

        LDB:NewDataObject("friends", {
            name = _G.FRIENDS,
            type = "RealUI",
            icon = fa["address-book"],
            iconFont = iconFont,
            value = 1,
            OnEnable = function(block)
                -- Class Name lookup table
                for k, v in next, _G.LOCALIZED_CLASS_NAMES_MALE do
                    ClassLookup[v] = k
                end
                for k, v in next, _G.LOCALIZED_CLASS_NAMES_FEMALE do
                    ClassLookup[v] = k
                end
            end,
            OnClick = function(block, ...)
                Infobar:debug("Friends: OnClick", block.side, ...)
                if not _G.InCombatLockdown() then
                    _G.ToggleFriendsFrame()
                end
            end,
            OnEnter = function(block, ...)
                if IsTooltipOpen(block) then return end
                --Infobar:debug("Friends: OnEnter", block.side, ...)

                local tooltip = qTip:Acquire(block, 1, "LEFT")
                SetupTooltip(tooltip, block)

                tooltip:AddHeadingRow(_G.FRIENDS)

                wipe(friendsData)
                friendsData.width = tableWidth
                friendsData.header = headerData
                friendsData.defaultSort = 1
                friendsData.rowOnClick = Friends_OnClick
                friendsData.cellGetTooltipText = Friends_GetTooltipText

                -- Battle.net Friends
                local numBNetTotal = _G.BNGetNumFriends()
                for i = 1, numBNetTotal do
                    local accountInfo = _G.C_BattleNet.GetFriendAccountInfo(i)
                    if accountInfo and accountInfo.gameAccountInfo.isOnline then
                        local gameAccountInfo = accountInfo.gameAccountInfo
                        local client = gameAccountInfo.clientProgram ~= "" and gameAccountInfo.clientProgram or nil
                        local noteText = accountInfo.note
                        local characterName = gameAccountInfo.characterName
                        local class = gameAccountInfo.className or ""
                        local zoneName = gameAccountInfo.areaName or ""
                        local level = gameAccountInfo.characterLevel or ""
                        local gameText = gameAccountInfo.richPresence or ""

                        local name
                        if accountInfo.accountName then
                            -- B423: Blizzard's display name, hidden when streamer mode asks for
                            -- it. The meta below keeps the real one, the whisper needs it.
                            name = _G.BNet_GetBNetAccountName(accountInfo)
                            characterName = _G.FriendsFrame_GetFormattedCharacterName(accountInfo.gameAccountInfo.characterName, nil, accountInfo.gameAccountInfo.clientProgram, accountInfo.gameAccountInfo.timerunningSeasonID);
                        else
                            name = _G.UNKNOWN
                        end

                        -- Blizzard's own check (faction, realm info): colours the name and,
                        -- B262, decides whether Alt+Click can invite
                        local canInvite = client == _G.BNET_CLIENT_WOW and _G.CanCooperateWithGameAccount(accountInfo)

                        -- App-only friends come back as "", which would print an empty "()"
                        if characterName and characterName ~= "" then
                            if canInvite then
                                -- B340: classFilename skips the localised-name lookup
                                local classFile = gameAccountInfo.classFilename or ClassLookup[class]
                                name = nameFormat:format(bnetFriendColor, name, ClassColorStr(classFile), characterName)
                            else
                                if ( _G.ENABLE_COLORBLIND_MODE == "1" ) then
                                    name = nameFormat:format(bnetFriendColor, name, "ff7b8489", characterName.._G.CANNOT_COOPERATE_LABEL)
                                else
                                    name = nameFormat:format(bnetFriendColor, name, "ff7b8489", characterName)
                                end
                            end
                        end

                        if accountInfo.isAFK or gameAccountInfo.isGameAFK then
                            name = PlayerStatus[1] .. name
                        elseif accountInfo.isDND or gameAccountInfo.isGameBusy then
                            name = PlayerStatus[2] .. name
                        end
                        name = _G.BNet_GetClientEmbeddedAtlas(client, 14, 14, 0, 0) .. name

                        -- Difficulty color levels
                        local lvl = tonumber(level)
                        if lvl then
                            local color = RealUI.GetColorString(_G.GetQuestDifficultyColor(level))
                            level = ("|c%s%d|r"):format(color, level)
                        end

                        local status
                        if client == _G.BNET_CLIENT_WOW then
                            if zoneName and zoneName ~= "" then
                                status = zoneName
                            else
                                status = _G.UNKNOWN
                            end
                        else
                            status = gameText
                        end

                        if noteText == "" then noteText = nil end


                        -- B262: guid and game account ID for Alt+Click invites
                        tinsert(friendsData, {
                            id = i,
                            info = {
                                name, level, status, noteText
                            },
                            meta = {
                                i, lvl, {characterName, accountInfo.accountName, accountInfo.bnetAccountID,
                                    gameAccountInfo.playerGuid, gameAccountInfo.gameAccountID, canInvite}
                            }
                        })
                    end
                end

                -- WoW Friends
                for i = 1, _G.C_FriendList.GetNumOnlineFriends() do
                    local info = _G.C_FriendList.GetFriendInfoByIndex(i)
                    -- B340: info and className are nilable in the FriendList API
                    if info then
                        -- Class color names
                        local name = _G.PLAYER_CLASS_NO_SPEC:format(ClassColorStr(ClassLookup[info.className or ""]), info.name)

                        if info.afk then
                            name = PlayerStatus[1] .. name
                        elseif info.dnd then
                            name = PlayerStatus[2] .. name
                        end

                        -- Difficulty color levels
                        local level = ""
                        if info.level then
                            level = ("|c%s%d|r"):format(RealUI.GetColorString(_G.GetQuestDifficultyColor(info.level)), info.level)
                        end

                        -- Add Friend to list
                        tinsert(friendsData, {
                            id = #friendsData + i,
                            info = {
                                name, level, info.area, info.notes
                            },
                            meta = {
                                #friendsData + i, info.level, {info.name}
                            }
                        })
                    end
                end

                local row = tooltip:AddRow()
                row:GetCell(1, TextTableCellProvider):SetupCell(tooltip, friendsData, "LEFT")

                tooltip:AddRow(" ")
                local hintRow = tooltip:AddRow(L["GuildFriend_WhisperInvite"]:format(_G[_G.GetDisplayedInviteType()]))
                hintRow:SetTextColor(Color.green:GetRGB())

                tooltip:Show()
            end,
            OnEvent = function(block, event, ...)
                Infobar:debug("Friend: OnEvent", event, ...)

                local _, numBNetOnline = _G.BNGetNumFriends()
                local numWoWOnline = _G.C_FriendList.GetNumOnlineFriends()

                block.dataObj.value = numBNetOnline + numWoWOnline
            end,
            events = {
                "FRIENDLIST_UPDATE",
                "BN_FRIEND_INVITE_ADDED",
                "BN_FRIEND_INVITE_LIST_INITIALIZED",
                "BN_FRIEND_INVITE_REMOVED",
                "BN_FRIEND_ACCOUNT_ONLINE",
                "BN_FRIEND_ACCOUNT_OFFLINE",
            },
        })
    end

    do  -- Durability
        local itemSlots = {
            {slot = "Head", hasDura = true},
            {slot = "Neck", hasDura = false},
            {slot = "Shoulder", hasDura = true},
            {}, -- shirt
            {slot = "Chest", hasDura = true},
            {slot = "Waist", hasDura = true},
            {slot = "Legs", hasDura = true},
            {slot = "Feet", hasDura = true},
            {slot = "Wrist", hasDura = true},
            {slot = "Hands", hasDura = true},
            {slot = "Finger0", hasDura = false},
            {slot = "Finger1", hasDura = false},
            {slot = "Trinket0", hasDura = false},
            {slot = "Trinket1", hasDura = false},
            {slot = "Back", hasDura = false},
            {slot = "MainHand", hasDura = true},
            {slot = "SecondaryHand", hasDura = true},
        }

        local function GetAutoRepairConfig()
            return RealUI.db.profile.infobar.autoRepair
        end

        --[[ B165: what a repair would cost right now, away from a merchant.
             GetRepairAllCost only answers at a repair vendor; the per-slot
             tooltip data carries `repairCost` everywhere (Blizzard shows it
             only in repair mode, TooltipDataRules.lua). The player's own gear
             is never secret, but a non-number is skipped all the same. ]]
        --[[ B185: 12.1 repair-cost bug — after a death some items (first seen
             on Chestguard of Corroded Scales) price their repair at tens of
             thousands of gold until /reload, and RepairAllItems really charges
             it. Repair cost is lost durability times a per-item rate, so after
             a death every slot should carry a similar copper-per-point rate.
             A slot pricing far above the rest, or a repair on an undamaged
             slot, marks the estimate as not sane and names that slot. ]]
        local SANE_RATE_FACTOR = 10
        local function EstimateRepairCost()
            if not (_G.C_TooltipInfo and _G.C_TooltipInfo.GetInventoryItem) then return end
            local total, rates, suspect = 0, {}, nil
            for slotID = 1, #itemSlots do
                if itemSlots[slotID].hasDura then
                    local data = _G.C_TooltipInfo.GetInventoryItem("player", slotID)
                    local cost = data and data.repairCost
                    if type(cost) == "number" and cost > 0 then
                        total = total + cost
                        local cur, max = _G.GetInventoryItemDurability(slotID)
                        if cur and max then
                            if cur >= max then
                                suspect = suspect or itemSlots[slotID].slot
                            else
                                rates[#rates + 1] = {slot = itemSlots[slotID].slot, rate = cost / (max - cur)}
                            end
                        end
                    end
                end
            end

            if not suspect and #rates >= 2 then
                _G.table.sort(rates, function(a, b) return a.rate < b.rate end)
                local median = rates[_G.math.ceil(#rates / 2)].rate
                local worst = rates[#rates]
                if worst.rate > median * SANE_RATE_FACTOR then
                    suspect = worst.slot
                end
            end
            return total, suspect
        end

        -- Pays the bill: guild funds when allowed and covered, else own money.
        local function RepairNow(block, cfg)
            local cost, canRepair = _G.GetRepairAllCost()
            if not (canRepair and cost > 0) then return end
            local coins = _G.C_CurrencyInfo.GetCoinTextureString(cost)
            local guildLimit = _G.GetGuildBankWithdrawMoney()
            if cfg.useGuildFunds and _G.CanGuildBankRepair()
            and (guildLimit == -1 or guildLimit >= cost) then
                _G.RepairAllItems(true)
                RealUI:Print(("Repaired for %s (guild funds)."):format(coins))
                block.lastRepair = coins .. " (guild)"
            elseif _G.GetMoney() >= cost then
                _G.RepairAllItems()
                RealUI:Print(("Repaired for %s."):format(coins))
                block.lastRepair = coins
            else
                RealUI:Print(("Not enough money to repair (%s needed)."):format(coins))
            end
        end

        -- B185: a bill over the threshold, or one that looks bugged, asks first.
        -- confirmAbove is in gold; 0 never asks for size alone.
        _G.StaticPopupDialogs["REALUI_REPAIR_CONFIRM"] = {
            text = "%s",
            button1 = _G.YES,
            button2 = _G.NO,
            OnAccept = function(dialog, data)
                if _G.CanMerchantRepair() then
                    RepairNow(data.block, GetAutoRepairConfig())
                end
            end,
            OnCancel = function(dialog, data)
                data.block.lastRepair = "|cffff3333declined|r"
            end,
            timeout = 0,
            whileDead = false,
            hideOnEscape = true,
            preferredIndex = 3,
        }

        LDB:NewDataObject("durability", {
            name = _G.DURABILITY,
            type = "RealUI",
            icon = fa["heartbeat"],
            iconFont = iconFont,
            text = "--", -- B136: neutral until the first pass that measures a slot
            OnEnable = function(block)
                block.helpTipInfo = {
                    text = _G.TUTORIAL36:match("(.-%p)"),
                    buttonStyle = _G.HelpTip.ButtonStyle.Close,
                    targetPoint = _G.HelpTip.Point.TopEdgeCenter,
                    onHideCallback = OnBlockHelpTipHidden,
                    callbackArg = block,
                }
            end,
            OnClick = function(block, ...)
                local button = ...
                Infobar:debug("Durability: OnClick", block.side, button, ...)

                if button == "LeftButton" and _G.IsShiftKeyDown() then
                    -- B165: toggle auto-repair from the bar itself.
                    local cfg = GetAutoRepairConfig()
                    cfg.enabled = not cfg.enabled
                    RealUI:Print(cfg.enabled and "Auto-repair is on." or "Auto-repair is off.")
                    if block.tooltip then
                        -- Redraw so the status line follows the click.
                        qTip:Release(block.tooltip)
                        block.tooltip = nil
                        block.dataObj.OnEnter(block)
                    end
                elseif button == "RightButton" then
                    local repairMountID = RealUI:GetRepairMount() -- 0: none
                    if repairMountID ~= 0 and _G.C_MountJournal and _G.C_MountJournal.GetMountInfoByID then
                        local _, _, _, _, isUsable = _G.C_MountJournal.GetMountInfoByID(repairMountID)
                        if isUsable and not _G.InCombatLockdown() then
                            _G.C_MountJournal.SummonByID(repairMountID)
                        end
                    end
                elseif not _G.InCombatLockdown() then
                    _G.ToggleCharacter("PaperDollFrame")
                end
            end,
            OnEnter = function(block, ...)
                if qTip:IsAcquired(block) then return end
                --Infobar:debug("Durability: OnEnter", block.side, ...)

                local tooltip = qTip:Acquire(block, 2, "LEFT", "RIGHT")
                SetupTooltip(tooltip, block)

                local headerRow = tooltip:AddHeadingRow()
                headerRow:GetCell(1):SetColSpan(2):SetText(_G.DURABILITY)

                for slotID = 1, #itemSlots do
                    local item = itemSlots[slotID]
                    if item.hasDura and item.dura then
                        local row = tooltip:AddRow(item.slot, round(item.dura * 100, 1) .. "%")
                        if slotID == itemSlots.lowSlot then
                            row:SetTextColor(RealUI.GetDurabilityColor(item.min, item.max):GetRGB())
                        else
                            row:GetCell(2):SetTextColor(RealUI.GetDurabilityColor(item.min, item.max):GetRGB())
                        end
                    end
                end

                -- B165: auto-repair status, what the next repair costs, and the
                -- last one this session.
                local cfg = GetAutoRepairConfig()
                tooltip:AddRow(" ")
                local status
                if not cfg.enabled then
                    status = "|cff999999Off|r"
                elseif cfg.useGuildFunds then
                    status = "|cff33cc33On|r, guild funds first"
                else
                    status = "|cff33cc33On|r"
                end
                tooltip:AddRow("Auto-repair", status)
                local estimate, suspect = EstimateRepairCost()
                if estimate then
                    tooltip:AddRow("Repair cost", estimate > 0
                        and _G.C_CurrencyInfo.GetCoinTextureString(estimate) or "|cff999999None|r")
                    if suspect then
                        tooltip:AddRow(("|cffff3333%s cost looks bugged|r"):format(suspect), "|cffff3333/reload|r")
                    end
                end
                if block.lastRepair then
                    tooltip:AddRow("Last repair", block.lastRepair)
                end

                -- Add click hints
                tooltip:AddRow(" ")
                tooltip:AddRow("|cffFFFFFFLeft Click:|r Open Character Panel")
                tooltip:AddRow("|cffFFFFFFShift + Left Click:|r Toggle Auto-repair")
                tooltip:AddRow("|cffFFFFFFRight Click:|r Summon Repair Mount")

                tooltip:Show()
            end,
            OnEvent = function(block, event, ...)
                Infobar:debug("Durability1: OnEvent", event, ...)

                -- Auto-repair. Lives here because this block already owns the
                -- repair UX (repair-mount summon on right-click).
                if event == "MERCHANT_SHOW" then
                    local cfg = GetAutoRepairConfig()

                    if cfg.enabled and not block.repairedThisVisit
                    and _G.CanMerchantRepair() then
                        block.repairedThisVisit = true -- once per merchant visit

                        local cost, canRepair = _G.GetRepairAllCost()
                        if canRepair and cost > 0 then
                            local coins = _G.C_CurrencyInfo.GetCoinTextureString(cost)
                            local estimate, suspect = EstimateRepairCost()
                            -- B185: the equipped slots should account for most of
                            -- the bill; bags can add some, not ten times as much.
                            local totalSuspect = not suspect and estimate and estimate > 0
                                and cost > estimate * SANE_RATE_FACTOR
                            local askAbove = cfg.confirmAbove * _G.COPPER_PER_GOLD

                            local question
                            if suspect then
                                question = ("|cffff3333This repair cost looks bugged.|r\n\nYour %s costs far more to repair than the rest of your gear. This is a known Blizzard bug after a death; /reload resets it.\n\nRepair all items for %s anyway?")
                                    :format(suspect, coins)
                            elseif totalSuspect then
                                question = ("|cffff3333This repair cost looks bugged.|r\n\nThe total is far more than your equipped gear accounts for. This is a known Blizzard bug after a death; /reload resets it.\n\nRepair all items for %s anyway?")
                                    :format(coins)
                            elseif askAbove > 0 and cost > askAbove then
                                question = ("Repair all items for %s?\n\nAuto-repair asks above %s.")
                                    :format(coins, _G.C_CurrencyInfo.GetCoinTextureString(askAbove))
                            end

                            if question then
                                _G.StaticPopup_Show("REALUI_REPAIR_CONFIRM", question, nil, { block = block })
                            else
                                RepairNow(block, cfg)
                            end
                        end
                    end
                    return
                elseif event == "MERCHANT_CLOSED" then
                    block.repairedThisVisit = nil
                    _G.StaticPopup_Hide("REALUI_REPAIR_CONFIRM")
                    return
                end

                local lowDur, lowMin, lowMax, lowSlot = 1, 1, 1
                local measured = 0
                for slotID = 1, #itemSlots do
                    local item = itemSlots[slotID]
                    if item.hasDura then
                        local min, max = _G.GetInventoryItemDurability(slotID)
                        if max then
                            measured = measured + 1
                            item.dura = RealUI.GetSafeVals(min, max)
                            item.min, item.max = min, max
                            if lowDur > item.dura then
                                lowDur, lowSlot = item.dura, slotID
                                lowMin, lowMax = min, max
                            end
                            Infobar:debug(slotID, item.slot, round(item.dura, 3), min, lowMin)
                        end
                    end
                end

                -- B136: a pass that measured nothing is not a pass that measured
                -- 100%. `lowDur` resets to 1 on every call, but `item.dura` -- what
                -- the tooltip renders -- persists in `itemSlots` across calls. So
                -- writing the text unconditionally made the bar read "100%" while
                -- the tooltip still showed the real durability. Item durability is
                -- not always readable immediately after a loading screen, and
                -- nothing recomputes until durability actually changes, so a single
                -- empty read stuck for the rest of the session. Keep the last true
                -- value instead; the debug line confirms which event reads empty.
                if measured > 0 then
                    block.duraRetries = nil
                    itemSlots.lowSlot = lowSlot

                    if lowDur < 0.1 and not block.alertHidden then
                        ShowBlockHelpTip(block)
                    else
                        HideBlockHelpTip(block)
                    end
                    block.dataObj.text = round(lowDur * 100) .. "%"
                    block.dataObj.iconR, block.dataObj.iconG, block.dataObj.iconB = RealUI.GetDurabilityColor(lowMin, lowMax):GetRGB()
                else
                    Infobar:debug("Durability: no slots measured, keeping last value", event)
                    -- Confirmed at login: nothing re-runs until durability
                    -- changes, so re-read a few times on our own. Capped, since
                    -- a character with no durable gear never measures anything.
                    local retries = block.duraRetries or 0
                    if retries < 5 then
                        block.duraRetries = retries + 1
                        _G.C_Timer.After(2, function()
                            block:OnEvent("DURABILITY_RETRY")
                        end)
                    end
                end
                block.timer = false
            end,
            events = {
                "UPDATE_INVENTORY_DURABILITY",
                "PLAYER_EQUIPMENT_CHANGED",
                "MERCHANT_SHOW",
                "MERCHANT_CLOSED",
            },
        })
    end

    do -- Progress Watch
        local C_AzeriteItem = _G.C_AzeriteItem
        local azeriteItem, azeriteItemLocation
        local watchStates = {}
        local guid = _G.C_Housing.GetTrackedHouseGuid()
        if guid then
            _G.C_Housing.GetCurrentHouseLevelFavor(guid)
        end

        watchStates["xp"] = {
            GetNext = function(XP)
                if watchStates["rep"]:IsValid() then
                    return "rep"
                elseif watchStates["artifact"]:IsValid() then
                    return "artifact"
                elseif watchStates["honor"]:IsValid() then
                    return "honor"
                elseif watchStates["housing"]:IsValid() then
                    return "housing"
                elseif watchStates["xp"]:IsValid() then
                    return "xp"
                else
                    return nil
                end
            end,
            GetStats = function(XP)
                return _G.UnitXP("player"), _G.UnitXPMax("player"), _G.GetXPExhaustion()
            end,
            GetColor = function(XP)
                local exhaustionStateID = _G.GetRestState()
                if exhaustionStateID == 1 then
                    return 0.0, 0.39, 0.88
                else
                    return 0.58, 0.0, 0.5
                end
            end,
            IsValid = function(XP)
                return not _G.GameRulesUtil.IsPlayerAtEffectiveMaxLevel()
            end,
            SetTooltip = function(XP, tooltip)
                local curXP, maxXP, restXP = XP:GetStats()
                local xpStatus = ("%s/%s (%.1f%%)"):format(RealUI.ReadableNumber(curXP), RealUI.ReadableNumber(maxXP), (curXP/maxXP)*100)
                local row = tooltip:AddRow(_G.EXPERIENCE_COLON, xpStatus)
                row:GetCell(1):SetTextColor(Color.orange:GetRGB())
                row:GetCell(2):SetTextColor(Color.grayLight:GetRGB())
                if _G.IsXPUserDisabled() then
                    row = tooltip:AddRow(_G.EXPERIENCE_COLON, _G.VIDEO_OPTIONS_DISABLED)
                    row:GetCell(1):SetTextColor(Color.orange:GetRGB())
                    row:GetCell(2):SetTextColor(Color.gray:GetRGB())
                elseif restXP then
                    row = tooltip:AddRow(_G.TUTORIAL_TITLE26, RealUI.ReadableNumber(restXP))
                    row:SetTextColor(Color.grayLight:GetRGB())
                end

                tooltip:AddRow(" ")
            end,
            OnClick = function(XP)
            end
        }
        watchStates["rep"] = {
            hint = L["Progress_OpenRep"],
            GetNext = function(Rep)
                if watchStates["artifact"]:IsValid() then
                    return "artifact"
                elseif watchStates["honor"]:IsValid() then
                    return "honor"
                elseif watchStates["housing"]:IsValid() then
                    return "housing"
                elseif watchStates["xp"]:IsValid() then
                    return "xp"
                elseif watchStates["rep"]:IsValid() then
                    return "rep"
                else
                    return nil
                end
            end,
            GetStats = function(Rep)
                local watchedFactionData = _G.C_Reputation.GetWatchedFactionData()
                if not watchedFactionData then
                    return 0, 1, "", false
                end

                local factionID = watchedFactionData.factionID
                local factionData = _G.C_Reputation.GetFactionDataByID(factionID) or watchedFactionData
                local curRep, minRep, maxRep, reaction, name = factionData.currentStanding, factionData.currentReactionThreshold, factionData.nextReactionThreshold, factionData.reaction, factionData.name

                -- local name, reaction, minRep, maxRep, curRep, factionID = _G.C_Reputation.GetWatchedFactionInfo()
                Rep.factionStandingtext = _G["FACTION_STANDING_LABEL"..reaction]
                Rep.colorIndex = reaction
                Rep.factionID = factionID

                local repInfo = _G.C_GossipInfo.GetFriendshipReputation(factionID)
                local friendshipID = repInfo and repInfo.friendshipFactionID or 0
                local hasReward = false
                Rep.isMajorFaction = false

                if _G.C_Reputation.IsFactionParagonForCurrentPlayer(factionID) then
                    local currentValue, threshold, _, hasRewardPending = _G.C_Reputation.GetFactionParagonInfo(factionID)
                    minRep, maxRep = 0, threshold
                    curRep = currentValue % threshold
                    hasReward = hasRewardPending
                    if hasRewardPending then
                        curRep = curRep + threshold
                    end
                elseif ( _G.C_Reputation.IsMajorFaction(factionID) ) then
                    local majorFactionData = _G.C_MajorFactions.GetMajorFactionData(factionID)
                    minRep, maxRep = 0, majorFactionData.renownLevelThreshold
                    curRep = majorFactionData.renownReputationEarned or curRep
                    Rep.isMajorFaction = true
                elseif friendshipID > 0 then
                    if repInfo.nextThreshold then
                        minRep, maxRep, curRep = repInfo.reactionThreshold, repInfo.nextThreshold, repInfo.standing
                    else
                        -- max rank, make it look like a full bar
                        minRep, maxRep, curRep = 0, 1, 1
                    end
                    Rep.colorIndex = 5     -- always color friendships green
                    Rep.factionStandingtext = repInfo.text
                else
                    if reaction == _G.MAX_REPUTATION_REACTION then
                        -- We're exalted
                        minRep = 0
                    end
                end

                -- Normalize values
                maxRep = maxRep - minRep
                curRep = curRep - minRep
                if maxRep <= 0 then
                    maxRep, curRep = 1, 1
                end
                return curRep, maxRep, name, hasReward
            end,
            GetColor = function(Rep)
                local color = _G.FACTION_BAR_COLORS[Rep.colorIndex]
                return color.r, color.g, color.b
            end,
            IsValid = function(Rep)
                return not not _G.C_Reputation.GetWatchedFactionData()
            end,
            SetTooltip = function(Rep, tooltip)
                local curRep, maxRep, name, hasRewardPending = Rep:GetStats()
                local r, g, b = Rep:GetColor()

                local row = tooltip:AddRow(_G.REPUTATION.._G.HEADER_COLON, name)
                row:GetCell(1):SetTextColor(Color.orange:GetRGB())
                row:GetCell(2):SetTextColor(r, g, b)


                local repStatus = ("%s/%s (%.1f%%)"):format(RealUI.ReadableNumber(curRep), RealUI.ReadableNumber(maxRep), (curRep/maxRep)*100)
                row = tooltip:AddRow(Rep.factionStandingtext, repStatus)
                row:GetCell(1):SetTextColor(r, g, b)
                row:GetCell(2):SetTextColor(Color.grayLight:GetRGB())

                if hasRewardPending then
                    row = tooltip:AddRow(_G.BOUNTY_TUTORIAL_BOUNTY_FINISHED)
                    row:SetTextColor(Color.gray:GetRGB())
                end

                tooltip:AddRow(" ")
            end,
            OnClick = function(Rep)
                if Rep.isMajorFaction and Rep.factionID > 0 then
                    -- 12.1: MajorFactions_LoadUI removed; Blizzard_MajorFactions
                    -- is LoadOnDemand 0 now, so the frame always exists
                    if _G.MajorFactionRenownFrame then
                        _G.HideUIPanel(_G.MajorFactionRenownFrame)
                        _G.EventRegistry:TriggerEvent("MajorFactionRenownMixin.MajorFactionRenownRequest", Rep.factionID)
                        _G.ShowUIPanel(_G.MajorFactionRenownFrame)
                    else
                        _G.ToggleCharacter("ReputationFrame")
                    end
                else
                    _G.ToggleCharacter("ReputationFrame")
                end
            end
        }
        watchStates["artifact"] = {
            hint = L["Progress_OpenArt"],
            GetNext = function(Art)
                if watchStates["honor"]:IsValid() then
                    return "honor"
                elseif watchStates["housing"]:IsValid() then
                    return "housing"
                elseif watchStates["xp"]:IsValid() then
                    return "xp"
                elseif watchStates["rep"]:IsValid() then
                    return "rep"
                elseif watchStates["artifact"]:IsValid() then
                    return "artifact"
                else
                    return nil
                end
            end,
            GetStats = function(Art)
                -- /dump C_AzeriteItem.GetAzeriteItemXPInfo(C_AzeriteItem.FindActiveAzeriteItem())
                azeriteItemLocation = C_AzeriteItem.FindActiveAzeriteItem()

                if azeriteItemLocation then
                    if not azeriteItem then
                        azeriteItem = _G.Item:CreateFromItemLocation(azeriteItemLocation)
                    end

                    local xp, totalLevelXP, currentLevel
                    if _G.AzeriteUtil.IsAzeriteItemLocationBankTab(azeriteItemLocation) then
                        xp, totalLevelXP = 0, 1
                        currentLevel = -1
                    else
                        xp, totalLevelXP = C_AzeriteItem.GetAzeriteItemXPInfo(azeriteItemLocation)
                        currentLevel = C_AzeriteItem.GetPowerLevel(azeriteItemLocation)
                    end

                    return xp, totalLevelXP, azeriteItem:GetItemName() or "", currentLevel
                end
            end,
            GetColor = function(Art)
                return _G.ARTIFACT_BAR_COLOR:GetRGB()
            end,
            IsValid = function(Art)
                local isMaxLevel = C_AzeriteItem.IsAzeriteItemAtMaxLevel()
                if isMaxLevel then
                    return false
                end

                azeriteItemLocation = C_AzeriteItem.FindActiveAzeriteItem()
                return azeriteItemLocation and azeriteItemLocation:IsEquipmentSlot() and C_AzeriteItem.IsAzeriteItemEnabled(azeriteItemLocation)
            end,
            SetTooltip = function(Art, tooltip)
                local xp, totalLevelXP, name, currentLevel = Art:GetStats()
                local xpToNextLevel = totalLevelXP - xp

                local title
                if currentLevel == -1 then
                    title = _G.HEART_OF_AZEROTH_MISSING_ERROR
                else
                    title = _G.AZERITE_POWER_TOOLTIP_TITLE:format(currentLevel, xpToNextLevel)
                end

                local row = tooltip:AddRow()
                row:GetCell(1):SetColSpan(2):SetText(title)
                row:GetCell(1):SetTextColor(Color.orange:GetRGB())

                row = tooltip:AddRow()
                row:GetCell(1):SetColSpan(2):SetText(_G.AZERITE_POWER_TOOLTIP_BODY:format(name))
                row:GetCell(1):SetTextColor(Color.grayLight:GetRGB())

                tooltip:AddRow(" ")
            end,
            OnClick = function(Art)
                _G.ToggleCharacter("PaperDollFrame")
            end
        }
        watchStates["honor"] = {
            hint = L["Progress_OpenHonor"],
            GetNext = function(Honor)
                if watchStates["housing"]:IsValid() then
                    return "housing"
                elseif watchStates["xp"]:IsValid() then
                    return "xp"
                elseif watchStates["rep"]:IsValid() then
                    return "rep"
                elseif watchStates["artifact"]:IsValid() then
                    return "artifact"
                elseif watchStates["honor"]:IsValid() then
                    return "honor"
                else
                    return nil
                end
            end,
            GetStats = function(Honor)
                -- WoW Forever has classic PvP ranks, not honor levels: rank
                -- points toward the next rank live on a major faction, as
                -- Camelot's PVPRankFrame reads them.
                -- Two values only: a third is read as rested XP by the bar.
                if RealUI.isForever then
                    local info = _G.C_MajorFactions.GetMajorFactionProgressionInfo(2800)
                    if info then
                        return info.renownReputationEarned or 0, info.renownLevelThreshold or 0
                    end
                    return 0, 0
                end
                return _G.UnitHonor("player"), _G.UnitHonorMax("player")
            end,
            GetColor = function(Honor)
                return 1.0, 0.24, 0
            end,
            IsValid = function(Honor)
                return true
            end,
            SetTooltip = function(Honor, tooltip)
                local minHonor, maxHonor = Honor:GetStats()
                local percent = maxHonor > 0 and (minHonor / maxHonor) * 100 or 0
                local honorStatus = ("%s/%s (%.1f%%)"):format(RealUI.ReadableNumber(minHonor), RealUI.ReadableNumber(maxHonor), percent)

                local label
                if RealUI.isForever then
                    -- "Rank 1 - Scout", the PVP tab's own wording. B310: Blizzard's
                    -- GetPVPRankText is a file local (Camelot PVPRankFrame.lua),
                    -- so build the title the same way here.
                    local info = _G.C_MajorFactions.GetMajorFactionProgressionInfo(2800)
                    local rank = info and info.renownLevel
                    local title
                    if rank and rank > 0 and _G.PVP_RANK_NUMBER_AND_TITLE then
                        local faction01 = _G.UnitFactionGroup("player") == "Alliance" and 1 or 0
                        local key = "PVP_RANK_" .. (_G.Enum.PvPRanks.Rank_1 + rank - 1) .. "_" .. faction01
                        title = _G.GetText(key, _G.UnitSex("player"))
                    end
                    if title then
                        label = _G.PVP_RANK_NUMBER_AND_TITLE:format(rank, title)
                    else
                        label = _G.PVP_RANK_0_NAME or _G.RANK
                    end
                else
                    label = _G.HONOR_LEVEL_LABEL:format(_G.UnitHonorLevel("player"))
                end
                local row = tooltip:AddRow(label.._G.HEADER_COLON, honorStatus)
                row:GetCell(1):SetTextColor(Color.orange:GetRGB())
                row:GetCell(2):SetTextColor(Color.grayLight:GetRGB())

                tooltip:AddRow(" ")
            end,
            OnClick = function(Honor)
                if RealUI.isForever then
                    _G.ToggleCharacter("PVPRankFrame")
                    return
                end
                _G.PlayerSpellsUtil.TogglePlayerSpellsFrame(_G.PlayerSpellsUtil.FrameTabs.ClassTalents)
            end
        }
        watchStates["housing"] = {
            hint = L["Progress_OpenHousing"],
            GetNext = function(Housing)
                if watchStates["xp"]:IsValid() then
                    return "xp"
                elseif watchStates["rep"]:IsValid() then
                    return "rep"
                elseif watchStates["artifact"]:IsValid() then
                    return "artifact"
                elseif watchStates["honor"]:IsValid() then
                    return "honor"
                elseif watchStates["housing"]:IsValid() then
                    return "housing"
                else
                    return nil
                end
            end,
            GetStats = function(Housing)
                local current, minBar, maxBar, level = 0, 0, 1, 1;
                local trackedHouseGUID = _G.C_Housing.GetTrackedHouseGuid();
                if  houseLevelFavorCache[trackedHouseGUID] == nil then
                    _G.C_Housing.GetCurrentHouseLevelFavor(trackedHouseGUID);
                end
                if houseLevelFavorCache[trackedHouseGUID].houseLevel then
                    current = houseLevelFavorCache[trackedHouseGUID].houseFavor;
                    level = houseLevelFavorCache[trackedHouseGUID].houseLevel;
                    minBar = _G.C_Housing.GetHouseLevelFavorForLevel(level);
                    maxBar = _G.C_Housing.GetHouseLevelFavorForLevel(level + 1);
                end
                return current, maxBar, minBar, level
            end,
            GetColor = function(Housing)
                return 0.58, 0.0, 0.5
            end,
            IsValid = function(Housing)
                local trackedHouse = _G.C_Housing.GetTrackedHouseGuid()
                return trackedHouse ~= nil
            end,
            SetTooltip = function(Housing, tooltip)
                local current, maxBar, _, level = Housing:GetStats()
                local favourStats = ("%s/%s (%.1f%%)"):format(RealUI.ReadableNumber(current), RealUI.ReadableNumber(maxBar), (current/maxBar)*100)
                local titleName = ("Hose level %d"):format(level)
                local row = tooltip:AddRow(titleName.._G.HEADER_COLON, favourStats)
                row:GetCell(1):SetTextColor(Color.orange:GetRGB())
                row:GetCell(2):SetTextColor(Color.grayLight:GetRGB())
                tooltip:AddRow(" ")
            end,
            OnClick = function(Housing)
                _G.HousingFramesUtil.ToggleHousingDashboard();
            end
        }


        function Infobar.frame.watch:UpdateColors()
            local alpha = _G.Lerp(0.4, 0.5, (Infobar.db.profile.bgAlpha / 1))

            local main = self.main
            local r, g, b = watchStates[dbc.progressState]:GetColor()
            main:SetStatusBarColor(r, g, b, alpha)
            main.rested:SetColorTexture(r, g, b, alpha * 0.3)

            -- B343: one thin line, for the next state after the main bar's
            local nextState = watchStates[dbc.progressState]:GetNext()
            if nextState ~= dbc.progressState then
                local bar = self[1]
                r, g, b = watchStates[nextState]:GetColor()
                bar:SetStatusBarColor(r, g, b, alpha * 1.5)

                local bgColor = Color.frame
                bar.bg:SetColorTexture(bgColor.r, bgColor.g, bgColor.b, alpha)
            end
        end

        local function UpdateProgress(block)
            local curValue, maxValue, otherValue = watchStates[dbc.progressState]:GetStats()
            -- A max of 0 (Forever rank points before any are earned) would be NaN
            local value = maxValue > 0 and curValue / maxValue or 0
            block.dataObj.icon = fa["thermometer-"..round(value * 4)]
            block.dataObj.text = round(value, 3) * 100 .. "%"


            if Infobar.db.profile.showBars and not (Infobar.db.profile.HideStatusBarMaxLevel and _G.GameRulesUtil.IsPlayerAtEffectiveMaxLevel()) then
                local watch = Infobar.frame.watch
                Infobar:debug("progress:main", dbc.progressState, curValue, maxValue)

                local main = watch.main
                main:SetMinMaxValues(0, maxValue)
                main:SetValue(curValue)
                main:Show()

                if type(otherValue) == "number" then
                    local restedOfs = max(((curValue + otherValue) / maxValue) * main:GetWidth(), 0)
                    main.rested:SetPoint("BOTTOMRIGHT", main, "BOTTOMLEFT", restedOfs, 0)
                    main.rested:Show()
                    main.restedTick:Show()
                else
                    main.rested:Hide()
                    main.restedTick:Hide()
                end

                -- B343: one thin line for the next state. Hidden when that is
                -- the main bar's own state, or when its max is 0 (Forever's
                -- PvP rank before any points), which drew an empty band.
                local bar = watch[1]
                local nextState = watchStates[dbc.progressState]:GetNext()
                local lineMax = 0
                if nextState ~= dbc.progressState then
                    curValue, maxValue = watchStates[nextState]:GetStats()
                    Infobar:debug("progress:line", nextState, curValue, maxValue)
                    lineMax = maxValue or 0
                end
                watch.lineValid = lineMax > 0
                if watch.lineValid then
                    bar:SetMinMaxValues(0, lineMax)
                    bar:SetValue(curValue)
                    bar:Show()
                else
                    bar:Hide()
                end

                watch:UpdateColors()
            end
        end

        local function UpdateState(block)
            local state = watchStates[dbc.progressState]:GetNext()
            if state then
                Infobar:debug("check state", dbc.progressState, state)
                dbc.progressState = state
                Infobar.frame.watch.main.rested:Hide()
                UpdateProgress(block)
            else
                Infobar:HideBlock(block.name, block.dataObj, block)
            end
        end

        LDB:NewDataObject("progress", {
            name = L["Progress"],
            type = "RealUI",
            icon = fa["thermometer"],
            iconFont = iconFont,
            text = "XP",
            OnEnable = function(block)
                Infobar:debug("progress: OnEnable", block.side)
                if not watchStates[dbc.progressState] then
                    dbc.progressState = "xp"
                end

                if not watchStates[dbc.progressState]:IsValid() then
                    UpdateState(block)
                end
                UpdateProgress(block)
            end,
            OnDisable = function(block)
                Infobar:debug("progress: OnDisable", block.side)
                local watch = Infobar.frame.watch
                watch.main:Hide()
                watch[1]:Hide()
                watch.lineValid = false

                block:UnregisterAllEvents()
            end,
            OnClick = function(block, ...)
                Infobar:debug("progress: OnClick", block.side, ...)
                if _G.IsAltKeyDown() then
                    UpdateState(block)
                else
                    watchStates[dbc.progressState]:OnClick()
                end
            end,
            OnEnter = function(block, ...)
                if qTip:IsAcquired(block) then return end
                --Infobar:debug("progress: OnEnter", block.side, ...)

                local tooltip = qTip:Acquire(block, 2, "LEFT", "RIGHT")
                SetupTooltip(tooltip, block)

                local headerRow = tooltip:AddHeadingRow()
                headerRow:GetCell(1):SetColSpan(2):SetText(L["Progress"])

                watchStates[dbc.progressState]:SetTooltip(tooltip)

                local nextState = watchStates[dbc.progressState]:GetNext()
                for i = 1, 2 do
                    if nextState ~= dbc.progressState then
                        watchStates[nextState]:SetTooltip(tooltip)
                    end
                    nextState = watchStates[nextState]:GetNext()
                end

                -- XP has no click hint; its nil printed as "nil"
                local hint = watchStates[dbc.progressState].hint
                if hint then
                    local hintRow = tooltip:AddRow()
                    hintRow:GetCell(1):SetColSpan(2):SetText(hint)
                    hintRow:GetCell(1):SetTextColor(0, 1, 0)
                end
                local cycleRow = tooltip:AddRow()
                cycleRow:GetCell(1):SetColSpan(2):SetText(L["Progress_Cycle"])
                cycleRow:GetCell(1):SetTextColor(Color.green:GetRGB())

                tooltip:Show()
            end,
            OnEvent = function(block, event, ...)
                Infobar:debug("progress: OnEvent", block.side, event, ...)
                if event == "AZERITE_ITEM_POWER_LEVEL_CHANGED" or event == "AZERITE_EMPOWERED_ITEM_SELECTION_UPDATED" then
                    if _G.AzeriteUtil.DoEquippedItemsHaveUnselectedPowers() then
                        block.pulseAnim:Play()
                    else
                        block.pulseAnim:Finish()
                    end
                elseif event == "UPDATE_EXPANSION_LEVEL" then
                    if not watchStates.xp:IsValid() then
                        dbc.progressState = "xp"
                    end
                elseif event == "UPDATE_FACTION" then
                    if not watchStates[dbc.progressState]:IsValid() then
                        UpdateState(block)
                    end
                elseif event == "HOUSE_LEVEL_FAVOR_UPDATED" then
                    local info = ...
                    if info.houseGUID == nil then
                        return
                    end
                    houseLevelFavorCache[info.houseGUID] = houseLevelFavorCache[info.houseGUID] or {}
                    houseLevelFavorCache[info.houseGUID].houseLevel = info.houseLevel
                    houseLevelFavorCache[info.houseGUID].houseFavor = info.houseFavor
                elseif event == "PLAYER_HOUSE_LIST_UPDATED" then
                    local info = ...
                    if info == nil then
                        return
                    end
                    for _, data in next, info do
                        houseLevelFavorCache[data.houseGUID] = houseLevelFavorCache[data.houseGUID] or {}
                        houseLevelFavorCache[data.houseGUID].houseName = data.houseName
                    end
                elseif event == "TRACKED_HOUSE_CHANGED" then
                    local newguid = ...
                    if newguid == nil then
                        return
                    end
                    _G.C_Housing.GetCurrentHouseLevelFavor(newguid)
                end

                UpdateProgress(block)
            end,
            events = {
                "UPDATE_EXPANSION_LEVEL",
                "PLAYER_LEVEL_CHANGED",
                "UPDATE_EXHAUSTION",

                "PLAYER_XP_UPDATE",
                "PLAYER_UPDATE_RESTING",
                "DISABLE_XP_GAIN",
                "ENABLE_XP_GAIN",

                "UPDATE_FACTION",

                "AZERITE_ITEM_EXPERIENCE_CHANGED",
                "AZERITE_ITEM_POWER_LEVEL_CHANGED",
                "AZERITE_EMPOWERED_ITEM_SELECTION_UPDATED",

                "HONOR_XP_UPDATE",
                "HONOR_LEVEL_UPDATE",

                "HOUSE_LEVEL_FAVOR_UPDATED",
                "PLAYER_HOUSE_LIST_UPDATED",
                "TRACKED_HOUSE_CHANGED",
            },
        })
    end


    --[[ Right ]]--
    do -- Mail
        LDB:NewDataObject("mail", {
            name = _G.MAIL_LABEL,
            type = "RealUI",
            icon = fa["envelope"],
            iconFont = iconFont,
            OnEnter = function(block, ...)
                if qTip:IsAcquired(block) then return end
                --Infobar:debug("Mail: OnEnter", block.side, ...)

                local tooltip = qTip:Acquire(block, 1, "LEFT")
                SetupTooltip(tooltip, block)

                local send1, send2, send3 = _G.GetLatestThreeSenders()
                if (send1 or send2 or send3) then
                    tooltip:AddHeadingRow(_G.HAVE_MAIL_FROM)
                else
                    tooltip:AddHeadingRow(_G.HAVE_MAIL)
                end

                if send1 then tooltip:AddRow(send1) end
                if send2 then tooltip:AddRow(send2) end
                if send3 then tooltip:AddRow(send3) end

                tooltip:Show()
            end,
            OnEvent = function(block, event, ...)
                Infobar:debug("Mail1: OnEvent", event, ...)
                local info = Infobar:GetBlockInfo(block.name, block.dataObj)
                local isVisible, hasNewMail = block:IsVisible(), _G.HasNewMail()
                if not isVisible and hasNewMail then
                    Infobar:ShowBlock(block.name, block.dataObj, info)
                elseif isVisible and not hasNewMail then
                    Infobar:HideBlock(block.name, block.dataObj, info)
                end
            end,
            events = {
                "UPDATE_PENDING_MAIL",
                "MAIL_INBOX_UPDATE",
            },
        })
    end

    do -- Bag space
        LDB:NewDataObject("bags", {
            name = _G.BAGSLOTTEXT,
            type = "RealUI",
            icon = fa["shopping-bag"],
            iconFont = iconFont,
            value = 1,
            tooltiptext = "",
            OnClick = function(block, ...)
                Infobar:debug("Friends: OnClick", block.side, ...)
                _G.ToggleAllBags()
            end,
            OnEvent = function(block, event, ...)
                Infobar:debug("currency: OnEvent", block.side, event, ...)
                local freeSlots, totalSlots = 0, 0

                -- Cycle through bags. B373: general bags only (bag family 0);
                -- soul, ammo, quiver, herb and the like hold only their own
                -- kind, so their free slots are not room for loot. The
                -- reagent bag is skipped by index as well.
                local reagentBag = _G.Enum.BagIndex.ReagentBag
                for bagID = _G.Enum.BagIndex.Backpack, _G.NUM_BAG_SLOTS do
                    local slots, bagFamily = _G.C_Container.GetContainerNumFreeSlots(bagID)
                    local slotsTotal = _G.C_Container.GetContainerNumSlots(bagID)
                    local general = (bagFamily == nil or bagFamily == 0) and bagID ~= reagentBag
                    if general and bagID >= 1 then  -- Extra bag: only if one is equipped
                        general = _G.GetInventoryItemLink("player", _G.C_Container.ContainerIDToInventoryID(bagID)) ~= nil
                    end
                    if general then
                        freeSlots = freeSlots + (slots or 0)
                        totalSlots = totalSlots + (slotsTotal or 0)
                    end
                end

                block.dataObj.value = freeSlots
                block.dataObj.tooltiptext = _G.NUM_FREE_SLOTS:format(freeSlots)
            end,
            events = {
                "UNIT_INVENTORY_CHANGED",
                "BAG_UPDATE_DELAYED",
            },
        })
    end

    do -- Specialization
        local C_EquipmentSet = _G.C_EquipmentSet
        local specInfo, specRows = RealUI.charInfo.specs, {}
        local equipmentSetIDs, equipmentSetInfos = {}, {}
        local equipmentNeedsUpdate = false

        local function Line_OnMouseUp(line, specIndex, button)
            if button == "LeftButton" then
                if _G.IsAltKeyDown() then
                    _G.SetLootSpecialization(specInfo[specIndex].id)
                else
                    if not _G.InCombatLockdown() then
                        if specIndex == specInfo.current.index then
                            if dbc.specgear[specIndex] >= 0 then
                                _G.EquipmentManager_EquipSet(dbc.specgear[specIndex])
                            end
                        else
                            _G.C_SpecializationInfo.SetSpecialization(specIndex)
                            if dbc.specgear[specIndex] >= 0 then
                                equipmentNeedsUpdate = dbc.specgear[specIndex]
                            end
                        end
                    end
                end
            elseif button == "RightButton" and #equipmentSetIDs > 0 then
                if _G.IsAltKeyDown() then
                    dbc.specgear[specIndex] = -1
                    specRows[specIndex]:GetCell(2):SetText("---")
                else
                    local equipIndex
                    if dbc.specgear[specIndex] < 0 then
                        equipIndex = 1
                    else
                        equipIndex = _G.Wrap(equipmentSetInfos[dbc.specgear[specIndex]].index + 1, #equipmentSetIDs)
                    end
                    dbc.specgear[specIndex] = equipmentSetIDs[equipIndex]
                    specRows[specIndex]:GetCell(2):SetText(equipmentSetInfos[dbc.specgear[specIndex]].name)
                end
            end
        end

        local function UpdateGearSets()
            equipmentSetIDs = C_EquipmentSet.GetEquipmentSetIDs()
            wipe(equipmentSetInfos)
            for index = 1, #equipmentSetIDs do
                local equipName = C_EquipmentSet.GetEquipmentSetInfo(equipmentSetIDs[index])
                equipmentSetInfos[equipmentSetIDs[index]] = {
                    name = equipName,
                    index = index
                }
            end

            for specIndex = 1, #specInfo do
                if not equipmentSetInfos[dbc.specgear[specIndex]] then
                    dbc.specgear[specIndex] = -1
                end
            end
        end
        local function UpdateBlock(block)
            block.dataObj.icon = specInfo[specInfo.current.index].icon
            block.dataObj.text = specInfo[specInfo.current.index].name
        end

        local lootSpecRow, hintSpecRow, hintGearRow
        local function Spec_TooltipOnUpdate(tooltip)
            local numColumns = tooltip:GetColumnCount()
            lootSpecRow:GetCell(1):SetColSpan(numColumns):SetText(("%s: %s"):format(_G.SELECT_LOOT_SPECIALIZATION, RealUI.GetCurrentLootSpecName()))
            hintGearRow:GetCell(1):SetColSpan(numColumns):SetText("")

            if tooltip:IsMouseOver() then
                hintSpecRow:GetCell(1):SetColSpan(numColumns):SetText(L["Spec_ChangeSpec"])
                if #equipmentSetIDs > 0 then
                    hintGearRow:GetCell(1):SetColSpan(numColumns):SetText(L["Spec_ChangeGear"])
                    hintGearRow:GetCell(1):SetTextColor(Color.green:GetRGB())
                end
            else
                hintSpecRow:GetCell(1):SetColSpan(numColumns):SetText(L["Spec_Open"])
            end
        end

        LDB:NewDataObject("spec", {
            name = _G.SPECIALIZATION,
            type = "RealUI",
            icon = specInfo[1].icon,
            iconCoords = {.08, .92, .08, .92},
            text = "",
            OnEnable = function(block)
                Infobar:debug("spec: OnEnable", block.side)
                if _G.IsPlayerInitialSpec() then
                    if block:IsVisible() then
                        local info = Infobar:GetBlockInfo(block.name, block.dataObj)
                        Infobar:HideBlock(block.name, block.dataObj, info)
                    end
                else
                    UpdateGearSets()
                    UpdateBlock(block)
                end
            end,
            OnEnter = function(block, ...)
                if qTip:IsAcquired(block) then return end
                --Infobar:debug("spec: OnEnter", block.side, ...)

                local tooltip = qTip:Acquire(block, 2, "LEFT", "LEFT")
                SetupTooltip(tooltip, block)
                tooltip:SetScript("OnUpdate", Spec_TooltipOnUpdate)

                local headerRow = tooltip:AddHeadingRow()
                headerRow:GetCell(1):SetColSpan(2):SetText(_G.SPECIALIZATION)
                for specIndex = 1, #RealUI.charInfo.specs do
                    local row
                    if #equipmentSetIDs > 0 then
                        tooltip:AddColumn("LEFT")
                        local equipSet = dbc.specgear[specIndex] >= 0 and equipmentSetInfos[dbc.specgear[specIndex]]
                        row = tooltip:AddRow(specInfo[specIndex].name, equipSet and equipSet.name or "---", RealUI.db:GetDualSpecProfile(specIndex))
                    else
                        row = tooltip:AddRow(specInfo[specIndex].name, RealUI.db:GetDualSpecProfile(specIndex))
                    end

                    row:SetScript("OnMouseUp", Line_OnMouseUp, specIndex)
                    specRows[specIndex] = row
                    if specIndex == specInfo.current.index then
                        row:SetTextColor(Color.orange:GetRGB())
                    end
                end

                tooltip:AddRow(" ")
                lootSpecRow = tooltip:AddRow()
                hintSpecRow = tooltip:AddRow()
                hintGearRow = tooltip:AddRow()
                hintSpecRow:GetCell(1):SetColSpan(tooltip:GetColumnCount()):SetText(L["Spec_Open"])
                hintSpecRow:GetCell(1):SetTextColor(Color.green:GetRGB())

                tooltip:Show()
            end,
            OnClick = function(block, ...)
                Infobar:debug("spec: OnClick", block.side, ...)
                _G.PlayerSpellsUtil.OpenToClassSpecializationsTab(_G.ProfessionMicroButton.suggestedTab)
            end,
            OnEvent = function(block, event, ...)
                Infobar:debug("spec: OnEvent", block.side, event, ...)
                if _G.IsPlayerInitialSpec() then return end

                if event == "EQUIPMENT_SETS_CHANGED" then
                    UpdateGearSets()
                elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
                    if not block:IsVisible() then
                        local info = Infobar:GetBlockInfo(block.name, block.dataObj)
                        Infobar:ShowBlock(block.name, block.dataObj, info)
                    end
                    UpdateBlock(block)

                    if equipmentNeedsUpdate then
                        _G.EquipmentManager_EquipSet(equipmentNeedsUpdate)
                        equipmentNeedsUpdate = false
                    end
                end
            end,
            events = {
                "PLAYER_SPECIALIZATION_CHANGED",
                "EQUIPMENT_SETS_CHANGED",
                "EQUIPMENT_SWAP_FINISHED",
                "PLAYER_EQUIPMENT_CHANGED",
            },
        })
    end

    do -- Currency
        local GOLD_AMOUNT_STRING = "%s|cfffff226%s|r"
        local SILVER_AMOUNT_STRING = "%d|cffbfbfbf%s|r"
        local COPPER_AMOUNT_STRING = "%d|cffbf734f%s|r"
        local TOKEN_STRING = [[|T%s:12:12:0:0:64:64:5:59:5:59|t %d]]
        local MAX_WATCHED_TOKENS = 10
        local charName = "%s |c%s%s|r"

        local currencyDB
        local ignore = _G.LOCALE_koKR or _G.LOCALE_zhCN or _G.LOCALE_zhTW
        local function ShortenCurrencyName(name)
            if ignore then
                return name
            else
                return name ~= nil and name:gsub("%l*%s*%p*", "") or "-"
            end
        end
        local function SplitMoney(money)
            if not money then return 0,0,0 end
            local gold = floor(money / (_G.COPPER_PER_SILVER * _G.SILVER_PER_GOLD))
            local silver = floor((money - (gold * _G.COPPER_PER_SILVER * _G.SILVER_PER_GOLD)) / _G.COPPER_PER_SILVER)
            local copper = money % _G.COPPER_PER_SILVER
            return gold, silver, copper
        end
        local function GetInlineFactionIcon(faction)
            local fIcon = {["HORDE"] = _G.QUEST_TAG_ATLAS["HORDE"],
                           ["ALLIANCE"] = _G.QUEST_TAG_ATLAS["ALLIANCE"],
                           ["NEUTRAL"] = "BattleMaster"}
            return _G.CreateAtlasMarkup(fIcon[faction:upper()],16,16)
        end
        local function GetMoneyString(money, useFirst)
            local goldString, silverString, copperString
            local gold, silver, copper = SplitMoney(money)

            goldString = GOLD_AMOUNT_STRING:format(RealUI.ReadableNumber(gold), _G.GOLD_AMOUNT_SYMBOL)
            silverString = SILVER_AMOUNT_STRING:format(silver, _G.SILVER_AMOUNT_SYMBOL)
            copperString = COPPER_AMOUNT_STRING:format(copper, _G.COPPER_AMOUNT_SYMBOL)

            local moneyString = ""
            local separator = ""
            if gold > 0 then
                moneyString = goldString
                if useFirst then
                    return moneyString
                else
                    separator = " "
                end
            end
            if silver > 0 then
                moneyString = moneyString..separator..silverString
                if useFirst then
                    return moneyString
                else
                    separator = " "
                end
            end
            if copper > 0 or moneyString == "" then
                moneyString = moneyString..separator..copperString
            end

            return moneyString
        end

        local currencyStates = {}
        local function GetNextToken(index)
            if index == MAX_WATCHED_TOKENS then
                return "money"
            else
                local i = index
                repeat
                    if i == MAX_WATCHED_TOKENS then
                        return "money"
                    end

                    i = i + 1
                until currencyStates["token"..i]:IsValid()

                return "token"..i
            end
        end

        currencyStates["money"] = {
            GetNext = function(Money)
                return GetNextToken(0)
            end,
            -- The block shows THIS character's gold, so it reads it live. The
            -- saved copy (Core/Currency.lua) is for the alt list: it could be
            -- written before login knew the gold, and this block's own
            -- PLAYER_MONEY can run before Currency's, so it showed "0c" with
            -- gold in the bags.
            GetText = function(Money)
                return GetMoneyString(_G.GetMoney() or 0)
            end,
            GetIcon = function(Money)
                local gold, silver = SplitMoney(_G.GetMoney() or 0)
                if gold > 0 then
                    return [[Interface\Icons\INV_Misc_Coin_02]], _G.GOLD_AMOUNT_SYMBOL
                elseif silver > 0 then
                    return [[Interface\Icons\INV_Misc_Coin_03]], _G.SILVER_AMOUNT_SYMBOL
                end
                return [[Interface\Icons\INV_Misc_Coin_19]], _G.COPPER_AMOUNT_SYMBOL
            end,
            IsValid = function(Money)
                return true
            end,
            OnClick = function(Money)
            end
        }
        for i = 1, MAX_WATCHED_TOKENS do
            currencyStates["token"..i] = {
                index = i,
                GetNext = function(token)
                    return GetNextToken(i)
                end,
                GetText = function(token)
                    if token.id and RealUI.realmInfo.realmNormalized then
                        return currencyDB[RealUI.realmInfo.realmNormalized][RealUI.charInfo.faction][RealUI.charInfo.name][token.id] or 0
                    else
                        return false
                    end
                end,
                GetIcon = function(token)
                    return token.icon, ShortenCurrencyName(token.name)
                end,
                IsValid = function(token)
                    return not not token.id
                end,
                OnClick = function(token)
                end
            }
        end

        local function UpdateTrackedCurrency(block)
            if not RealUI.realmInfo.realmNormalized then return end
            local changeIndex

            for i = 1, MAX_WATCHED_TOKENS do
                local token = currencyStates["token"..i]
                local currencyInfo = _G.C_CurrencyInfo.GetBackpackCurrencyInfo(token.index)
                if currencyInfo then
                    if token.id ~= currencyInfo.currencyTypesID and not changeIndex then
                        changeIndex = i
                    end

                    token.name = currencyInfo.name
                    token.icon = currencyInfo.iconFileID
                    token.id = currencyInfo.currencyTypesID
                    currencyDB[RealUI.realmInfo.realmNormalized][RealUI.charInfo.faction][RealUI.charInfo.name]["token"..i] = currencyInfo.currencyTypesID
                end
            end

            return changeIndex
        end

        local function UpdateBlock(block)
            local icon, label = currencyStates[dbc.currencyState]:GetIcon()
            block.dataObj.icon = icon
            block.dataObj.label = label

            block.dataObj.text = currencyStates[dbc.currencyState]:GetText()
        end

        local function UpdateState(block)
            UpdateTrackedCurrency(block)
            local state = currencyStates[dbc.currencyState]:GetNext()
            Infobar:debug("check state", dbc.currencyState, state)
            dbc.currencyState = state

            UpdateBlock(block)
        end

        local function Currency_OnClick(row, ...)
            local name = row[1]:GetText():match(nameMatch)
            if not name then return end
            local realm, faction = strsplit("-", row.meta[1])

            if _G.IsAltKeyDown() then
                currencyDB[realm][faction][name] = nil
            end
        end
        local function Currency_GetTooltipText(cell)
            Infobar:debug("Currency_GetTooltipText")
            local name = cell.row.meta[cell:GetID()]
            if name then
                Infobar:debug("Currency_GetTooltipText", name)
                return name
            end
        end

        local hintRow
        local function Currency_TooltipOnUpdate(tooltip)
            if tooltip:IsMouseOver() then
                hintRow:GetCell(1):SetText(L["Currency_EraseData"])
            else
                hintRow:GetCell(1):SetText(L["Currency_Clicks"])
            end
        end

        -- The overlay's own clicks. "type1" and "type2" answer a click with no
        -- modifier key only, so Alt+Click is left to OnClick (cycles the currency).
        local function SetCurrencyActions(secureFrame)
            -- Left-click: Toggle all bags
            secureFrame:SetAttribute("type1", "macro")
            secureFrame:SetAttribute("macrotext1", "/run ToggleAllBags()")

            -- Right-click: Cast Mobile Warbank
            local spellName = "Mobile Warbank"
            if _G.C_Spell and _G.C_Spell.GetSpellName then
                local fetchedName = _G.C_Spell.GetSpellName(460905)
                if fetchedName then
                    spellName = fetchedName
                end
            end
            secureFrame:SetAttribute("type2", "spell")
            secureFrame:SetAttribute("spell2", spellName)
        end

        local tableWidth = 250
        LDB:NewDataObject("currency", {
            name = _G.CURRENCY,
            type = "RealUI",
            icon = [[Interface\MoneyFrame\UI-GoldIcon]],
            iconCoords = {.08, .92, .08, .92},
            text = "Currency",
            useSecureActions = true,  -- Enable secure frame for Mobile Warbank
            OnEnable = function(block)
                Infobar:debug("currency: OnEnable", block.side)
                if RealUI.realmInfo.realmNormalized then
                    currencyDB = RealUI.db.global.currency
                    local function UpdateTracked(index, backpack)
                        local trackedIndex, trackedName = currencyStates[dbc.currencyState].index, currencyStates[dbc.currencyState].name
                        local changeIndex = UpdateTrackedCurrency(block)
                        if changeIndex and trackedIndex then
                            if changeIndex < trackedIndex then
                                if backpack == 0 and trackedName == currencyStates["token"..trackedIndex-1].name then
                                    dbc.currencyState = "token"..trackedIndex-1
                                end
                            elseif changeIndex == trackedIndex then
                                if backpack == 1 and trackedName == currencyStates["token"..trackedIndex+1].name then
                                    dbc.currencyState = "token"..trackedIndex+1
                                end
                            end

                            if currencyStates[dbc.currencyState].index >= changeIndex then
                                UpdateBlock(block)

                                if not currencyStates[dbc.currencyState]:IsValid() then
                                    UpdateState(block)
                                end
                            end
                        end
                    end

                    _G.hooksecurefunc(_G.C_CurrencyInfo, "SetCurrencyBackpack", UpdateTracked)

                    if not currencyStates[dbc.currencyState]:IsValid() then
                        UpdateState(block)
                    else
                        UpdateTrackedCurrency(block)
                        UpdateBlock(block)
                    end
                else
                    self:RegisterMessage("CurrencyDBInitialized", block.dataObj.OnEnable, block)
                end

                -- Set up secure frame actions
                if block.secureFrame then
                    RealUI.TryInCombat(SetCurrencyActions, false, block.secureFrame)
                end
            end,
            OnClick = function(block, ...)
                local button = ...
                Infobar:debug("currency: OnClick", block.side, button, ...)

                -- The secure overlay does the plain left and right click itself and
                -- passes every click on to here (Bar.lua).
                if _G.IsAltKeyDown() then
                    UpdateState(block)
                elseif button == "MiddleButton" then
                    if not _G.InCombatLockdown() then
                        _G.ToggleCharacter("TokenFrame")
                    end
                end
            end,
            OnEnter = function(block, ...)
                if qTip:IsAcquired(block) then return end
                --Infobar:debug("currency: OnEnter", block.side, ...)

                local tooltip = qTip:Acquire(block, 2, "LEFT", "RIGHT")
                SetupTooltip(tooltip, block)
                tooltip:SetScript("OnUpdate", Currency_TooltipOnUpdate)

                tooltip:AddHeadingRow(_G.CURRENCY)
                local mostTrackedTokens = 0

                local currencyData = {}
                local realmMoneyTotal = 0
                local accountMoneyTotal =  0
                for index, realm in next, RealUI.realmInfo.connectedRealms do
                    local realmDB = currencyDB[realm]
                    if realmDB then
                        for faction, factionDB in next, realmDB do
                            local realm_faction = realm.."-"..faction
                            local factionIcon = GetInlineFactionIcon(faction)
                            for name, data in next, factionDB do
                                name = charName:format(factionIcon, _G.CUSTOM_CLASS_COLORS[data.class].colorStr, name)
                                local money = GetMoneyString(data.money, true)
                                realmMoneyTotal = realmMoneyTotal + data.money

                                local currency = {
                                    id = #currencyData + 1,
                                    info = {
                                        name, money
                                    },
                                    meta = {
                                        realm_faction, GetMoneyString(data.money)
                                    }
                                }
                                for i = 1, MAX_WATCHED_TOKENS do
                                    if data["token"..i] then
                                        if i > mostTrackedTokens then
                                            mostTrackedTokens = i
                                        end

                                        local currencyInfo = _G.C_CurrencyInfo.GetCurrencyInfo(data["token"..i])

                                        local amount = data[data["token"..i]] or 0
                                        if currencyInfo then
                                            tinsert(currency.info, TOKEN_STRING:format(currencyInfo.iconFileID, amount))
                                            tinsert(currency.meta, currencyInfo.name)
                                        else
                                            tinsert(currency.info, "---")
                                        end
                                    else
                                        tinsert(currency.info, "---")
                                    end
                                end

                                tinsert(currency.info, date("%b %d", data.lastSeen))
                                tinsert(currency.meta, "")
                                tinsert(currencyData, currency)
                            end
                        end
                    end
                end

                local headerData = {
                    info = {
                        _G.NAME, _G.MONEY
                    },
                    justify = {
                        "LEFT", "RIGHT"
                    },
                    size = {
                        "FILL", "FIT"
                    }
                }
                for i = 1, mostTrackedTokens do
                    tinsert(headerData.info, i)
                    tinsert(headerData.justify, "CENTER")
                    tinsert(headerData.size, "FIT")
                end
                tinsert(headerData.info, L["Currency_UpdatedAbbr"])
                tinsert(headerData.justify, "LEFT")
                tinsert(headerData.size, 0.15)

                currencyData.width = tableWidth
                currencyData.header = headerData
                currencyData.defaultSort = 1
                currencyData.rowOnClick = Currency_OnClick
                currencyData.cellGetTooltipText = Currency_GetTooltipText

                local row = tooltip:AddRow()
                row:GetCell(1, TextTableCellProvider):SetupCell(tooltip, currencyData, "LEFT")

                tooltip:AddRow(L["Currency_TotalMoney"]..GetMoneyString(realmMoneyTotal))
                tooltip:AddRow(" ")
                tooltip:AddRow(L["Currency_TotalMoney_Account"]..GetMoneyString(accountMoneyTotal))
                tooltip:AddRow(" ")

                hintRow = tooltip:AddRow(L["Currency_Clicks"])
                hintRow:SetTextColor(Color.green:GetRGB())

                -- Add right-click hint for Mobile Warbank
                local warbankRow = tooltip:AddRow("|cffFFFFFFRight Click:|r Cast Mobile Warbank")
                warbankRow:SetTextColor(Color.green:GetRGB())

                tooltip:Show()
            end,
            OnEvent = function(block, event, ...)
                Infobar:debug("currency: OnEvent", block.side, event, ...)
                UpdateBlock(block)
            end,
            events = {
                "CURRENCY_DISPLAY_UPDATE",
                "PLAYER_MONEY",
                "ACCOUNT_MONEY"
            },
        })
    end

    do -- FPS/Ping
        -- Global Upvalues
        local GetFramerate, GetNetStats = _G.GetFramerate, _G.GetNetStats
        local tinsert, tremove = _G.tinsert, _G.tremove

        local PERFORMANCEBAR_LOW_LATENCY = 300
        local PERFORMANCEBAR_MEDIUM_LATENCY = 600

        local blockText = "%d |cff%s|||r %d"
        local lagFormat = "%s |cff808080(%s)|r"

        local period = 5
        local fpsElapsed, fpsCount = 0, 0
        local fps = {cur = 0, avg = 0, set = {}}

        local lagElapsed, lagCount = 0, 0
        local home = {cur = 0, avg = 0, set = {}}
        local world = {cur = 0, avg = 0, set = {}}

        local function UpdateStat(stat)
            local set = stat.set
            tinsert(set, stat.cur)
            if #set > period then
                tremove(set, 1)
            end

            local sum = 0
            for i = 1, #set do
                local part = set[i]
                sum = sum + part
            end
            stat.avg = sum / #set
        end
        LDB:NewDataObject("netstats", {
            name = L["Sys_SysInfo"],
            type = "RealUI",
            icon = fa["microchip"],
            iconFont = iconFont,
            label = "FPS/Ping",
            text = "FPS/Ping",
            OnEnter = function(block, ...)
                if qTip:IsAcquired(block) then return end
                --Infobar:debug("progress: OnEnter", block.side, ...)

                local tooltip = qTip:Acquire(block, 3, "LEFT", "RIGHT", "RIGHT")
                SetupTooltip(tooltip, block)

                tooltip:AddHeadingRow(_G.NETWORK_LABEL)

                local statRow = tooltip:AddRow(L["Sys_Stat"], L["Sys_CurrentAbbr"], L["Sys_AverageAbbr"])
                statRow:SetTextColor(Color.orange:GetRGB())
                tooltip:AddRow(lagFormat:format(_G.HOME, _G.MILLISECONDS_ABBR), round(home.cur), round(home.avg))
                tooltip:AddRow(lagFormat:format(_G.WORLD, _G.MILLISECONDS_ABBR), round(world.cur), round(world.avg))

                tooltip:AddRow(" ")

                tooltip:AddHeadingRow(_G.SYSTEMOPTIONS_MENU)
                statRow = tooltip:AddRow(L["Sys_Stat"], L["Sys_CurrentAbbr"], L["Sys_AverageAbbr"])
                statRow:SetTextColor(Color.orange:GetRGB())
                tooltip:AddRow(_G.FRAMERATE_LABEL, round(fps.cur), round(fps.avg))

                tooltip:Show()
            end,
            OnUpdate = function(block, elapsed)
                fpsElapsed = fpsElapsed + elapsed
                if fpsElapsed > .2 then
                    fps.cur = GetFramerate()
                    fpsCount = fpsCount + 1
                    fpsElapsed = 0
                end

                if fpsCount == period then
                    UpdateStat(fps)
                    fpsCount = 0
                end

                lagElapsed = lagElapsed + elapsed
                if lagElapsed > 6 then
                    local _, _, latencyHome, latencyWorld = GetNetStats()
                    home.cur = latencyHome
                    world.cur = latencyWorld
                    lagCount = lagCount + 1
                    lagElapsed = 0
                end

                if lagCount == period then
                    UpdateStat(home)
                    UpdateStat(world)
                    lagCount = 0
                end

                local latency = home.cur > world.cur and home.cur or world.cur
                local color
                if latency > PERFORMANCEBAR_MEDIUM_LATENCY then
                    color = "FF0000"
                elseif latency > PERFORMANCEBAR_LOW_LATENCY then
                    color = "FFFF00"
                else
                    color = "00FF00"
                end

                block.dataObj.text = blockText:format(fps.cur, color, latency)
            end,
        })
    end

    do -- Hearthstone
        local hearthstones = {
            -- Standard Items/Toys
            [6948] = {name = "Hearthstone", type = "item"},
            [110560] = {name = "Garrison Hearthstone", type = "toy"},
            [140192] = {name = "Dalaran Hearthstone", type = "toy"},
            [141605] = {name = "Flight Master's Whistle", type = "item"},

            -- Class/Racial Teleports
            [556] = {name = "Astral Recall", type = "spell"},

            -- Alternate Hearthstones
            [54452] = {name = "Ethereal Portal", type = "toy"},
            [64488] = {name = "The Innkeeper's Daughter", type = "toy"},
            [93672] = {name = "Dark Portal", type = "toy"},
            [142542] = {name = "Tome of Town Portal", type = "toy"},
            [162973] = {name = "Greatfather Winter's Hearthstone", type = "toy"},
            [163045] = {name = "Headless Horseman's Hearthstone", type = "toy"},
            [165669] = {name = "Lunar Elder's Hearthstone", type = "toy"},
            [165670] = {name = "Peddlefeet's Lovely Hearthstone", type = "toy"},
            [165802] = {name = "Noble Gardener's Hearthstone", type = "toy"},
            [166746] = {name = "Fire Eater's Hearthstone", type = "toy"},
            [166747] = {name = "Brewfest Reveler's Hearthstone", type = "toy"},
            [168907] = {name = "Holographic Digitalization Hearthstone", type = "toy"},
            [172179] = {name = "Eternal Traveler's Hearthstone", type = "toy"},
            [180817] = {name = "Cypher of Relocation", type = "toy"},
            [246565] = {name = "Cosmic Hearthstone", type = "toy"},

            -- Covenant Hearthstones
            [180290] = {name = "Night Fae Hearthstone", type = "toy"},
            [182773] = {name = "Necrolord Hearthstone", type = "toy"},
            [183716] = {name = "Venthyr Sinstone", type = "toy"},
            [184353] = {name = "Kyrian Hearthstone", type = "toy"},

            -- Shadowlands+
            [188952] = {name = "Dominated Hearthstone", type = "toy"},
            [190196] = {name = "Enlightened Hearthstone", type = "toy"},
            [190237] = {name = "Broker Translocation Matrix", type = "toy"},
            [193588] = {name = "Timewalker's Hearthstone", type = "toy"},

            -- Dragonflight
            [200630] = {name = "Ohn'ir Windsage's Hearthstone", type = "toy"},
            [206195] = {name = "Path of the Naaru", type = "toy"},
            [208704] = {name = "Deepdweller's Earthen Hearthstone", type = "toy"},
            [209035] = {name = "Hearthstone of the Flame", type = "toy"},
            [212337] = {name = "Stone of the Hearth", type = "toy"},

            -- The War Within
            [228940] = {name = "Notorious Thread's Hearthstone", type = "toy"},
        }

        local function UseHearthstone(itemID) -- luacheck: ignore
            if not itemID or not hearthstones[itemID] then return end
            local hsData = hearthstones[itemID]

            if hsData.type == "spell" then
                -- Spells can't be cast from non-secure frames
                RealUI:Notification("Hearthstone", false, hsData.name .. " requires a secure action. Please use a macro or keybind instead.")
                return
            elseif hsData.type == "toy" then
                -- Check if player has the toy before using it
                if _G.C_ToyBox and _G.C_ToyBox.PlayerHasToy(itemID) then
                    _G.C_ToyBox.UseToy(itemID)
                end
            else
                -- Use item
                if _G.C_Item.GetItemCount(itemID) > 0 then
                    _G.C_Item.UseItemByName(itemID)
                end
            end
        end

        local function GetHearthstoneCooldown(itemID)
            if not itemID or not hearthstones[itemID] then return false, "N/A" end
            local hsData = hearthstones[itemID]

            local startTime, duration
            if hsData.type == "spell" then
                if _G.C_Spell and _G.C_Spell.GetSpellCooldown then
                    local cooldownInfo = _G.C_Spell.GetSpellCooldown(itemID)
                    if cooldownInfo then
                        startTime, duration = cooldownInfo.startTime, cooldownInfo.duration
                    end
                elseif _G.GetSpellCooldown then
                    startTime, duration = _G.GetSpellCooldown(itemID)
                end
            else
                -- Both toys and items use GetItemCooldown
                if _G.C_Container and _G.C_Container.GetItemCooldown then
                    startTime, duration = _G.C_Container.GetItemCooldown(itemID)
                elseif _G.C_Container.GetItemCooldown then
                    startTime, duration = _G.C_Container.GetItemCooldown(itemID)
                end
            end

            if not startTime or not duration then return true, "Ready" end

            local cooldownTime = startTime + duration - _G.GetTime()
            if duration <= 1.5 or cooldownTime <= 0 then
                return true, "Ready"
            end

            local min = _G.math.floor(cooldownTime / 60)
            local sec = _G.math.floor(cooldownTime % 60)
            return false, _G.string.format("%02d:%02d", min, sec)
        end

        --[[ The two clicks of the block, from the profile in use. Called when the
             block is made, by the Infobar page's selects and on a profile switch;
             in combat it waits for the end of it. It takes no arguments because
             TryInCombat keeps one waiting call per function. ]]
        local hearthstoneBlock
        local function SetHearthstoneActions()
            local secureFrame = hearthstoneBlock and hearthstoneBlock.secureFrame
            if not secureFrame then return end

            local hearthstone = RealUI.db.profile.infobar.hearthstone
            for button, id in _G.ipairs({hearthstone.primary, hearthstone.secondary}) do
                local data = hearthstones[id]
                if not data then
                    secureFrame:SetAttribute("type" .. button, nil)
                elseif data.type == "spell" then
                    local spellName = _G.GetSpellInfo and _G.GetSpellInfo(id) or data.name
                    secureFrame:SetAttribute("type" .. button, "spell")
                    secureFrame:SetAttribute("spell" .. button, spellName)
                else
                    -- Toys and items are both item actions; use item ID for reliability
                    secureFrame:SetAttribute("type" .. button, "item")
                    secureFrame:SetAttribute("item" .. button, "item:" .. id)
                end
            end
        end
        function Infobar:UpdateHearthstones()
            RealUI.TryInCombat(SetHearthstoneActions, false)
        end

        LDB:NewDataObject("hearthstone", {
            name = "Hearthstone",
            type = "RealUI",
            icon = fa["home"],
            iconFont = iconFont,
            text = "",
            value = 1,
            useSecureActions = true,  -- Enable secure frame for this block
            OnEnable = function(block)
                hearthstoneBlock = block
                Infobar:UpdateHearthstones()
            end,
            -- OnClick is handled by the secure frame automatically
            OnEnter = function(block, ...)
                if qTip:IsAcquired(block) then return end

                local hearthstone = RealUI.db.profile.infobar.hearthstone
                local tooltip = qTip:Acquire(block, 2, "LEFT", "RIGHT")
                SetupTooltip(tooltip, block)

                local headerRow = tooltip:AddHeadingRow()
                headerRow:GetCell(1):SetColSpan(2):SetText("Hearthstone")

                tooltip:AddRow(" ")

                -- Show bind location
                local bindLoc = _G.GetBindLocation()
                if bindLoc and bindLoc ~= "" then
                    local bindRow = tooltip:AddRow("Bound to:", bindLoc)
                    bindRow:GetCell(2):SetTextColor(0.1, 1, 0.1)
                    tooltip:AddRow(" ")
                end

                -- Primary hearthstone
                local primaryHS = hearthstones[hearthstone.primary]
                if primaryHS then
                    local ready, cooldownText = GetHearthstoneCooldown(hearthstone.primary)
                    local primaryRow = tooltip:AddRow(primaryHS.name, cooldownText)
                    if ready then
                        primaryRow:GetCell(2):SetTextColor(0.1, 1, 0.1)
                    else
                        primaryRow:GetCell(2):SetTextColor(1, 0.1, 0.1)
                    end
                end

                -- Secondary hearthstone
                local secondaryHS = hearthstones[hearthstone.secondary]
                if secondaryHS then
                    local ready, cooldownText = GetHearthstoneCooldown(hearthstone.secondary)
                    local secondaryRow = tooltip:AddRow(secondaryHS.name, cooldownText)
                    if ready then
                        secondaryRow:GetCell(2):SetTextColor(0.1, 1, 0.1)
                    else
                        secondaryRow:GetCell(2):SetTextColor(1, 0.1, 0.1)
                    end
                end

                tooltip:AddRow(" ")
                tooltip:AddRow("|cffFFFFFFLeft Click:|r Use " .. (primaryHS and primaryHS.name or "Primary"))
                tooltip:AddRow("|cffFFFFFFRight Click:|r Use " .. (secondaryHS and secondaryHS.name or "Secondary"))

                tooltip:Show()
            end,
            OnEvent = function(block, event, ...)
                Infobar:debug("Hearthstone: OnEvent", event, ...)
                local bindLoc = _G.GetBindLocation()
                if bindLoc and bindLoc ~= "" then
                    block.dataObj.text = bindLoc
                else
                    block.dataObj.text = "Home"
                end
            end,
            events = {
                "HEARTHSTONE_BOUND",
                "PLAYER_ENTERING_WORLD",
            },
        })
    end

    do -- Queue (B344)
        --[[ Status only: what the player is queued or listed for, shown only
            while there is something to show. The calls and their order are
            those of Blizzard's QueueStatusFrame (one file for retail and WoW
            Forever); the frame itself, its button and its menu are never
            touched. Left out: what is no longer a queue (inside the instance or
            battleground, a world PvP area). While the block is shown a one
            second timer keeps it current, otherwise only events run, and
            nothing runs while the block is off. ]]
        local entries, queuedIDs = {}, {}
        local updateTimer, isToggling

        -- Bar text: the most pressing kind wins
        local READY, CHECK, QUEUED, OTHER = 1, 2, 3, 4

        -- nil for a missing value and for a secret one (premade group data is
        -- secret in a chat messaging lockdown)
        local function Safe(value)
            if type(value) == "nil" then return nil end
            if _G.canaccessvalue and not _G.canaccessvalue(value) then return nil end
            return value
        end
        local function SafeTable(value)
            value = Safe(value)
            if type(value) ~= "table" then return nil end
            if _G.canaccesstable and not _G.canaccesstable(value) then return nil end
            return value
        end

        -- startTime is on GetTime()'s clock, averageWait in seconds
        local function AddEntry(name, kind, status, startTime, averageWait, detail)
            tinsert(entries, {
                name = Safe(name) or _G.UNKNOWN,
                kind = kind,
                status = status,
                startTime = Safe(startTime),
                averageWait = Safe(averageWait),
                detail = detail,
            })
        end

        -- GetLFGMode's modes that are a queue; the others are the group inside
        local lfgModes = {
            proposal = {READY, _G.QUEUED_STATUS_PROPOSAL},
            rolecheck = {CHECK, _G.QUEUED_STATUS_ROLE_CHECK_IN_PROGRESS},
            queued = {QUEUED},
            listed = {OTHER, _G.QUEUED_STATUS_LISTED},
            suspended = {OTHER, _G.QUEUED_STATUS_SUSPENDED},
        }
        local function GetQueuedIDs(category)
            wipe(queuedIDs)
            _G.GetLFGQueuedList(category, queuedIDs)

            local _, proposalID, proposalCategory, roleCategory, roleID
            _, proposalID, _, _, _, _, _, _, _, _, _, _, _, proposalCategory = _G.GetLFGProposal()
            if proposalID and proposalCategory == category then
                queuedIDs[proposalID] = true
            end
            _, _, _, roleCategory, roleID = _G.GetLFGRoleUpdate()
            if roleID and roleCategory == category then
                queuedIDs[roleID] = true
            end
            return queuedIDs
        end
        local function AddLFGEntry(category, lfgID)
            local mode = lfgModes[_G.GetLFGMode(category, lfgID) or ""]
            if not mode then return end

            -- The Dungeon Finder can hold several dungeons in one queue
            local name
            if lfgID and category ~= _G.LE_LFG_CATEGORY_LFD then
                local hideName = _G.C_LFGInfo and _G.C_LFGInfo.HideNameFromUI
                if not (hideName and hideName(lfgID)) then
                    name = _G.GetLFGDungeonInfo(lfgID)
                end
            end

            local startTime, averageWait, _
            if mode[1] == QUEUED and category ~= _G.LE_LFG_CATEGORY_WORLDPVP then
                _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, averageWait, startTime = _G.GetLFGQueueStats(category, lfgID)
            end
            AddEntry(name or _G.LFG_CATEGORY_NAMES[category], mode[1], mode[2], startTime, averageWait)
        end
        local function AddLFG()
            if not (_G.GetLFGMode and _G.GetLFGQueuedList and _G.GetLFGQueueStats) then return end

            for category = 1, _G.NUM_LE_LFG_CATEGORYS or 0 do
                if _G.GetLFGMode(category) then
                    local ids = GetQueuedIDs(category)
                    if category == _G.LE_LFG_CATEGORY_RF then
                        -- One queue per raid wing
                        for lfgID in next, ids do
                            AddLFGEntry(category, lfgID)
                        end
                    else
                        local _, activeID
                        _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, activeID = _G.GetLFGQueueStats(category)
                        AddLFGEntry(category, activeID or next(ids))
                    end
                end
            end
        end

        -- The activity ("Mythic Keystone", a dungeon), not the group's own title
        local function GetActivityName(info)
            info = SafeTable(info)
            local activityIDs = info and SafeTable(info.activityIDs)
            local activityID = activityIDs and Safe(activityIDs[1])
            local name = activityID and Safe(_G.C_LFGList.GetActivityFullName(activityID, nil, Safe(info.isWarMode)))
            if not name or name == "" then
                return _G.LFGLIST_NAME
            end
            -- WoW Forever's group finder lists for several activities at once
            if #activityIDs > 1 then
                name = ("%s (+%d)"):format(name, #activityIDs - 1)
            end
            return name
        end
        local function GetApplicationStatus(resultID)
            local _, status = _G.C_LFGList.GetApplicationInfo(resultID)
            status = Safe(status)
            return (status == "applied" or status == "invited") and status or nil
        end
        local function AddPremade()
            local C_LFGList = _G.C_LFGList
            if not C_LFGList then return end

            if C_LFGList.HasActiveEntryInfo and Safe(C_LFGList.HasActiveEntryInfo()) then
                local _, numApplicants = C_LFGList.GetNumApplicants()
                numApplicants = Safe(numApplicants) or 0
                AddEntry(GetActivityName(C_LFGList.GetActiveEntryInfo()), OTHER, _G.QUEUED_STATUS_LISTED, nil, nil,
                    numApplicants > 0 and _G.LFG_LIST_PENDING_APPLICANTS:format(numApplicants) or nil)
            end

            if C_LFGList.GetApplications then
                for _, resultID in next, C_LFGList.GetApplications() do
                    local status = GetApplicationStatus(resultID)
                    if status then
                        local name = GetActivityName(C_LFGList.GetSearchResultInfo(resultID))
                        if status == "invited" then
                            AddEntry(name, READY, _G.LFG_LIST_APP_INVITED)
                        else
                            AddEntry(name, OTHER, _G.QUEUED_STATUS_SIGNED_UP)
                        end
                    end
                end
            end
        end

        local function AddPvP()
            -- The checks before a battleground queue; LFG's own are GetLFGMode's
            if _G.GetLFGRoleUpdate and _G.GetLFGRoleUpdateBattlegroundInfo then
                local inProgress, _, _, _, _, isBattleground = _G.GetLFGRoleUpdate()
                if inProgress and isBattleground then
                    AddEntry(_G.GetLFGRoleUpdateBattlegroundInfo(), CHECK, _G.QUEUED_STATUS_ROLE_CHECK_IN_PROGRESS)
                end
            end
            if _G.GetLFGReadyCheckUpdate and _G.GetLFGReadyCheckUpdateBattlegroundInfo then
                local inProgress, isBattleground = _G.GetLFGReadyCheckUpdate()
                if inProgress and isBattleground then
                    AddEntry(_G.GetLFGReadyCheckUpdateBattlegroundInfo(), CHECK, _G.QUEUED_STATUS_READY_CHECK_IN_PROGRESS)
                end
            end

            if _G.GetMaxBattlefieldID and _G.GetBattlefieldStatus then
                for index = 1, _G.GetMaxBattlefieldID() do
                    local status, mapName, _, _, isSuspended = _G.GetBattlefieldStatus(index)
                    status = Safe(status)
                    if status == "queued" and Safe(isSuspended) then
                        AddEntry(mapName, OTHER, _G.QUEUED_STATUS_SUSPENDED)
                    elseif status == "queued" then
                        -- Both in milliseconds
                        local waited = Safe(_G.GetBattlefieldTimeWaited(index))
                        local average = Safe(_G.GetBattlefieldEstimatedWaitTime(index))
                        AddEntry(mapName, QUEUED, nil, waited and _G.GetTime() - waited / 1000, average and average / 1000)
                    elseif status == "confirm" then
                        AddEntry(mapName, READY, _G.QUEUED_STATUS_PROPOSAL)
                    elseif status == "locked" then
                        AddEntry(mapName, OTHER, _G.QUEUED_STATUS_LOCKED)
                    end
                end
            end

            if _G.GetWorldPVPQueueStatus then
                for index = 1, _G.MAX_WORLD_PVP_QUEUES or 0 do
                    local status, mapName, _, _, average, startTime, isSuspended = _G.GetWorldPVPQueueStatus(index)
                    status = Safe(status)
                    if status == "queued" and Safe(isSuspended) then
                        AddEntry(mapName, OTHER, _G.QUEUED_STATUS_SUSPENDED)
                    elseif status == "queued" then
                        average, startTime = Safe(average), Safe(startTime)
                        AddEntry(mapName, QUEUED, nil, startTime and startTime / 1000, average and average / 1000)
                    elseif status == "confirm" then
                        AddEntry(mapName, READY, _G.QUEUED_STATUS_PROPOSAL)
                    end
                end
            end
        end

        local function AddPetBattle()
            if not (_G.C_PetBattles and _G.C_PetBattles.GetPVPMatchmakingInfo) then return end

            local status, averageWait, startTime = _G.C_PetBattles.GetPVPMatchmakingInfo()
            status = Safe(status)
            if status == "queued" then
                AddEntry(_G.PET_BATTLE_PVP_QUEUE, QUEUED, nil, startTime, averageWait)
            elseif status == "proposal" then
                AddEntry(_G.PET_BATTLE_PVP_QUEUE, READY, _G.QUEUED_STATUS_PROPOSAL)
            elseif status == "suspended" then
                AddEntry(_G.PET_BATTLE_PVP_QUEUE, OTHER, _G.QUEUED_STATUS_SUSPENDED)
            elseif status == "entry" then
                AddEntry(_G.PET_BATTLE_PVP_QUEUE, OTHER, _G.QUEUED_STATUS_WAITING)
            end
        end

        local function AddPlunderstorm()
            local C_LobbyMatchmakerInfo = _G.C_LobbyMatchmakerInfo
            if not (C_LobbyMatchmakerInfo and Safe(C_LobbyMatchmakerInfo.IsInQueue())) then return end

            local name, state = _G.WOW_LABS_PLUNDERSTORM_CATEGORY, Safe(C_LobbyMatchmakerInfo.GetCurrQueueState())
            if state == _G.Enum.PlunderstormQueueState.Proposed then
                AddEntry(name, READY, _G.QUEUED_STATUS_PROPOSAL)
            elseif state == _G.Enum.PlunderstormQueueState.Suspended then
                AddEntry(name, OTHER, _G.QUEUED_STATUS_SUSPENDED)
            else
                AddEntry(name, QUEUED, nil, C_LobbyMatchmakerInfo.GetQueueStartTime())
            end
        end

        local function UpdateEntries()
            wipe(entries)
            AddPlunderstorm()
            AddLFG()
            AddPremade()
            AddPvP()
            AddPetBattle()
        end

        local function GetTimeInQueue(entry)
            if entry.startTime then
                return _G.SecondsToClock(max(0, floor(_G.GetTime() - entry.startTime)))
            end
        end
        local function UpdateText(block)
            local top = entries[1]
            for _, entry in next, entries do
                if entry.kind < top.kind then
                    top = entry
                elseif entry.kind == QUEUED and top.kind == QUEUED and entry.startTime
                    and (not top.startTime or entry.startTime < top.startTime) then
                    top = entry -- the longest wait
                end
            end

            local dataObj = block.dataObj
            if top.kind == READY then
                dataObj.text = _G.READY
                dataObj.iconR, dataObj.iconG, dataObj.iconB = Color.green:GetRGB()
            else
                dataObj.text = top.status or GetTimeInQueue(top) or L["Queue_InQueue"]
                dataObj.iconR, dataObj.iconG, dataObj.iconB = 1, 1, 1
            end
        end

        local UpdateBlock
        local function StartTimer(block)
            updateTimer = updateTimer or Infobar:ScheduleRepeatingTimer(function()
                UpdateBlock(block)
                if qTip:IsAcquired(block) then
                    qTip:Release(block.tooltip)
                    block:OnEnter()
                end
            end, 1)
        end
        local function StopTimer()
            if updateTimer then
                Infobar:CancelTimer(updateTimer)
                updateTimer = nil
            end
        end
        -- HideBlock and ShowBlock call OnDisable and OnEnable, as the user's
        -- switch does: isToggling tells them apart
        local function SetBlockShown(block, isShown)
            local info = Infobar:GetBlockInfo(block.name, block.dataObj)
            isToggling = true
            if isShown then
                Infobar:ShowBlock(block.name, block.dataObj, info)
            else
                Infobar:HideBlock(block.name, block.dataObj, info)
            end
            isToggling = false
        end
        function UpdateBlock(block)
            UpdateEntries()
            if #entries > 0 then
                UpdateText(block)
                if not block.isDocked then
                    SetBlockShown(block, true)
                end
                StartTimer(block)
            elseif block.isDocked and not block.isDetatched then -- not mid-drag
                SetBlockShown(block, false)
            end
        end

        LDB:NewDataObject("queue", {
            name = L["Queue"],
            type = "RealUI",
            icon = fa["eye"],
            iconFont = iconFont,
            iconR = 1,
            iconG = 1,
            iconB = 1,
            text = "",
            OnEnable = function(block)
                if isToggling then return end
                Infobar:debug("queue: OnEnable", block.side)
                UpdateBlock(block)
            end,
            OnDisable = function(block)
                StopTimer()
                if qTip:IsAcquired(block) then
                    qTip:Release(block.tooltip)
                end
                if not isToggling then
                    Infobar:debug("queue: OnDisable", block.side)
                    block:UnregisterAllEvents()
                end
            end,
            OnEnter = function(block, ...)
                if IsTooltipOpen(block) then return end

                local tooltip = qTip:Acquire(block, 2, "LEFT", "RIGHT")
                SetupTooltip(tooltip, block)

                local headingRow = tooltip:AddHeadingRow()
                headingRow:GetCell(1):SetColSpan(2):SetText(L["Queue"])

                for _, entry in next, entries do
                    local status = entry.status
                    if not status then
                        local time = GetTimeInQueue(entry)
                        status = time and _G.TIME_IN_QUEUE:format(time) or L["Queue_InQueue"]
                    end
                    local row = tooltip:AddRow(entry.name, status)
                    if entry.kind == READY then
                        row:GetCell(2):SetTextColor(Color.green:GetRGB())
                    end

                    local detail = entry.detail
                    if entry.averageWait and entry.averageWait > 0 then
                        detail = _G.LFG_STATISTIC_AVERAGE_WAIT:format(_G.SecondsToTime(entry.averageWait, false, false, 1))
                    end
                    if detail then
                        local detailRow = tooltip:AddRow()
                        detailRow:GetCell(1):SetColSpan(2):SetText(detail)
                        detailRow:GetCell(1):SetTextColor(Color.grayLight:GetRGB())
                    end
                end

                tooltip:Show()
            end,
            OnEvent = function(block, event, ...)
                if event == "LFG_LIST_SEARCH_RESULT_UPDATED" then
                    -- Fires for every group in the search list, and for an
                    -- application's status. The timer covers a shown block.
                    if block.isDocked or not GetApplicationStatus(...) then return end
                end
                UpdateBlock(block)
            end,
            events = {
                "GROUP_ROSTER_UPDATE",

                "LFG_UPDATE",
                "LFG_ROLE_CHECK_UPDATE",
                "LFG_READY_CHECK_UPDATE",
                "LFG_PROPOSAL_UPDATE",
                "LFG_PROPOSAL_FAILED",
                "LFG_PROPOSAL_SUCCEEDED",
                "LFG_PROPOSAL_SHOW",
                "LFG_QUEUE_STATUS_UPDATE",

                "LFG_LIST_ACTIVE_ENTRY_UPDATE",
                "LFG_LIST_APPLICANT_UPDATED",
                "LFG_LIST_APPLICATION_STATUS_UPDATED",
                "LFG_LIST_SEARCH_RESULT_UPDATED",

                "UPDATE_BATTLEFIELD_STATUS",
                "ZONE_CHANGED",
                "ZONE_CHANGED_NEW_AREA",

                "PET_BATTLE_QUEUE_STATUS",

                "LOBBY_MATCHMAKER_QUEUE_STATUS_UPDATE",
                "LOBBY_MATCHMAKER_QUEUE_ABANDONED",
                "LOBBY_MATCHMAKER_QUEUE_POPPED",
                "LOBBY_MATCHMAKER_QUEUE_EXPIRED",
                "LOBBY_MATCHMAKER_QUEUE_ERROR",
            },
        })
    end
end
