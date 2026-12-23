local _, private = ...

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L

if RealUI.locale == "zhTW" then

-- cf-localization: locale="zhTW", format="lua_additive_table", handle-unlocalized="comment"
--[[Translation missing --]]
--[[ L["ActionBars_ActionBarsDesc"] = "Modify the position and size of the Action Bars."--]] 
L["ActionBars_BarPlacementDesc"] = "|cffffcc00HuD Layout|r：快捷列 1-5 由「Center bars」、「Side bars」、「反轉快捷列順序」和「上方快捷列垂直位置」決定位置，並跟隨 HuD。\n\n|cffffcc00Free|r：由你自行放置快捷列 1-5，它們會留在你放置的位置。首次切換到「Free」時，每個快捷列都留在原處；切換回來時它們回到「HuD Layout」，你的位置會保留到下次切換到「Free」。"
L["ActionBars_BarsOff"] = "已變灰：RealUI ActionBars 未執行，沒有可放置的快捷列。"
--[[Translation missing --]]
--[[ L["ActionBars_Center"] = "Center"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_CenterDesc"] = "Adjust the location of the three center action bars."--]] 
--[[Translation missing --]]
--[[ L["ActionBars_CenterOption"] = "%d Center - %d Bottom"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_EAB"] = "Extra Action Button"--]] 
L["ActionBars_FreeLayoutNote"] = "「Center bars」、「Side bars」、「反轉快捷列順序」和「上方快捷列垂直位置」會保留各自的數值，並在「Bar Placement」改回「HuD Layout」時重新生效。"
L["ActionBars_FreeOnly"] = "當「Bar Placement」為「HuD Layout」時，重設和複製按鈕會變灰：它們只作用於「Free」的位置。"
--[[Translation missing --]]
--[[ L["ActionBars_Move"] = "Move %s"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_MoveDesc"] = "Check to allow RealUI to control the position of the %s."--]] 
L["ActionBars_NagaBar"] = "快捷列 6（Razer Naga）"
L["ActionBars_NagaBarDesc"] = "在兩種版面中開啟或關閉快捷列 6：12 個按鈕，4 列每列 3 個，適合 Razer Naga 或其他有許多側鍵的滑鼠。在你移動它之前，它位於中間快捷列的右側。快捷列 7 和 8 是額外的快捷列，在本頁有各自的開關。"
L["ActionBars_NagaBarElsewhere"] = "用「Layout」分頁中的「%s」開啟或關閉。"
L["ActionBars_NagaBarWizard"] = "%s，4 列每列 3 個按鈕"
L["ActionBars_OrderDown"] = "快捷列 1-2-3"
L["ActionBars_OrderUp"] = "快捷列 3-2-1"
--[[Translation missing --]]
--[[ L["ActionBars_Pet"] = "Pet Bar"--]] 
L["ActionBars_ReverseOrder"] = "反轉快捷列順序"
L["ActionBars_ReverseOrderDesc"] = "主快捷列由上到下依 3-2-1 排列，快捷列 1 在最下面，而不是 1-2-3。"
--[[Translation missing --]]
--[[ L["ActionBars_ShowDoodads"] = "Show Doodads"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_ShowDoodadsDesc"] = "Display doodads to indicate the position of the pet and stance bars."--]] 
--[[Translation missing --]]
--[[ L["ActionBars_Sides"] = "Sides"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_SidesDesc"] = "Adjust the location of the two side action bars."--]] 
--[[Translation missing --]]
--[[ L["ActionBars_SidesOption"] = "%d Left - %d Right"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_Stance"] = "Stance Bar"--]] 
L["ActionBars_TopVertical"] = "上方快捷列垂直位置"
--[[Translation missing --]]
--[[ L["Alert_CantOpenInCombat"] = "Cannot open RealUI Configuration while in combat."--]] 
--[[Translation missing --]]
--[[ L["Alert_CombatLockdown"] = "Combat Lockdown"--]] 
--[[Translation missing --]]
--[[ L["Alert_WaitCombatLockdown"] = "Combat restrictions are active. The UI will be updated when out of combat."--]] 
L["Appearance_AddonMissing"] = "對應的插件未安裝時，該外觀會變灰。"
--[[Translation missing --]]
--[[ L["Appearance_ButtonColor"] = "Button Color"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorHealth"] = "Class Colored Health"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorNames"] = "Class Colored Names"--]] 
L["Appearance_ColorMode"] = "色彩模式"
L["Appearance_ColorModeHDR"] = "色彩模式：HDR"
L["Appearance_ColorUnchanged"] = "未更改過的顏色，其重設按鈕會變灰：它已經跟隨色彩模式。"
L["Appearance_ConfigBar"] = "/realui 開啟的設定列"
--[[Translation missing --]]
--[[ L["Appearance_FrameColor"] = "Frame Color"--]] 
--[[Translation missing --]]
--[[ L["Appearance_HighRes"] = "High Resolution"--]] 
--[[Translation missing --]]
--[[ L["Appearance_HighResDesc"] = "This will double the current UI Scale to make interface elements easier to see.\\n\\nNote: This is only recommended when using a display with a vertical resolution of 1440 px or larger."--]] 
L["Appearance_ModScale"] = "Infobar 和設定列縮放"
L["Appearance_ModScaleDesc"] = "這兩者的大小，疊加在介面縮放之上。其他內容不變。\n\n%s"
--[[Translation missing --]]
--[[ L["Appearance_Pixel"] = "Pixel Perfect"--]] 
--[[Translation missing --]]
--[[ L["Appearance_PixelDesc"] = "Sets the scale of the UI so that an in-game pixel matches your physical screen's pixels."--]] 
L["Appearance_PixelLocksScale"] = "開啟「Pixel Perfect」時「Custom UI Scale」會變灰，因為此時縮放由你的螢幕計算得出。"
--[[Translation missing --]]
--[[ L["Appearance_Skins"] = "Skins"--]] 
--[[Translation missing --]]
--[[ L["Appearance_StripeOpacity"] = "Stripe Opacity"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScale"] = "Custom UI Scale"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScaleDesc"] = "Set a custom UI scale (%.2f - %.2f). Note: UI elements may lose their sharp appearance."--]] 
L["Appearance_WorldMapSkin"] = "美化世界地圖"
L["Appearance_WorldMapSkinDesc"] = "以 RealUI 的風格繪製世界地圖。如果地圖標記引發錯誤（「動作被阻擋」、SetPassThroughButtons），請取消勾選：暴雪內建的地圖沒有這些錯誤。兩種情況下都會顯示座標。"
--[[Translation missing --]]
--[[ L["BindingsReminder"] = "Bindings Reminder"--]] 
--[[Translation missing --]]
--[[ L["BindingsReminderDesc"] = "Shows a visual reminder of what actions are bound to each key."--]] 
--[[Translation missing --]]
--[[ L["CastBars"] = "Cast Bars"--]] 
--[[Translation missing --]]
--[[ L["CastBars_Bottom"] = "Bottom"--]] 
--[[Translation missing --]]
--[[ L["CastBars_BottomDesc"] = "Name and duration are displayed below the cast bars."--]] 
L["CastBars_CenterHorizontally"] = "水平置中"
L["CastBars_CenterHorizontallyDesc"] = "將此施法條錨定到螢幕並左右置中。高度保持不變。"
--[[Translation missing --]]
--[[ L["CastBars_Inside"] = "Inside"--]] 
--[[Translation missing --]]
--[[ L["CastBars_InsideDesc"] = "Name and duration are displayed on the left for the player and on the right for the target."--]] 
L["CastBars_ShowGCD"] = "顯示共用冷卻"
L["CastBars_ShowGCDDesc"] = "在施法條上顯示共用冷卻時間。"
L["CastBars_ShowSwing"] = "顯示攻擊計時"
L["CastBars_ShowSwingDesc"] = "在施法條旁以細條顯示你的近戰攻擊計時（獵人還有遠程）。開啟時取代暴雪的攻擊計時。"
--[[Translation missing --]]
--[[ L["Chat"] = "Chat"--]] 
--[[Translation missing --]]
--[[ L["Chat_ClassColor"] = "Class colored names"--]] 
--[[Translation missing --]]
--[[ L["Chat_ClassColorDesc"] = "Show player names in their class color."--]] 
--[[Translation missing --]]
--[[ L["Clock_CalenderInvites"] = "Pending Invites:"--]] 
--[[Translation missing --]]
--[[ L["Clock_Date"] = "Date"--]] 
--[[Translation missing --]]
--[[ L["Clock_ShowCalendar"] = "<Click> Open calendar"--]] 
--[[Translation missing --]]
--[[ L["Clock_ShowTimer"] = "<Alt+Click> Open clock settings"--]] 
--[[Translation missing --]]
--[[ L["CombatFade"] = "Combat Fade"--]] 
--[[Translation missing --]]
--[[ L["CombatFade_Desc"] = "Automatically change the opacity of a frame based on combat state, health, and target status."--]] 
--[[Translation missing --]]
--[[ L["CombatFade_HarmTarget"] = "Attackable Target"--]] 
--[[Translation missing --]]
--[[ L["CombatFade_Hurt"] = "Hurt"--]] 
--[[Translation missing --]]
--[[ L["CombatFade_InCombat"] = "In Combat"--]] 
--[[Translation missing --]]
--[[ L["CombatFade_NoCombat"] = "Out of Combat"--]] 
L["CombatFade_Off"] = "「Combat Fade」關閉時，不透明度滑桿會變灰。"
--[[Translation missing --]]
--[[ L["CombatFade_Target"] = "Target Selected"--]] 
--[[Translation missing --]]
--[[ L["CombatText"] = "Combat Text"--]] 
L["CombatText_Blizzard"] = "暴雪浮動戰鬥文字"
L["CombatText_BlizzardDamage"] = "目標上方的傷害數字"
L["CombatText_BlizzardDamageDesc"] = "在你擊中的單位上方顯示暴雪的傷害數字。"
L["CombatText_BlizzardHealing"] = "目標上方的治療數字"
L["CombatText_BlizzardHealingDesc"] = "在你治療的單位上方顯示暴雪的治療數字。"
L["CombatText_BlizzardNameplates"] = "名條上的傷害數字"
L["CombatText_BlizzardNameplatesDesc"] = "在敵方名條上顯示暴雪的大型傷害數字。"
L["CombatText_BlizzardNote"] = "暴雪內建的浮動戰鬥文字。關閉這些選項即可只顯示 RealUI 的戰鬥文字。"
L["CombatText_BlizzardSelf"] = "角色上方的戰鬥文字"
L["CombatText_BlizzardSelfDesc"] = "在你的角色上方顯示暴雪的受到傷害和治療文字。"
L["CombatText_FontFace"] = "字型"
L["CombatText_FontSize"] = "字型大小"
--[[Translation missing --]]
--[[ L["CombatText_MergeHits"] = " [%d Hits]"--]] 
--[[Translation missing --]]
--[[ L["Control_AddonControl"] = "AddOn Control"--]] 
--[[Translation missing --]]
--[[ L["Control_Layout"] = "Control Layout"--]] 
--[[Translation missing --]]
--[[ L["Control_LayoutDesc"] = "Allow RealUI to control %s's layout settings."--]] 
--[[Translation missing --]]
--[[ L["Control_Position"] = "Control Position"--]] 
--[[Translation missing --]]
--[[ L["Control_PositionDesc"] = "Allow RealUI to control %s's position."--]] 
--[[Translation missing --]]
--[[ L["Currency_Cycle"] = "<Click> Open currency list, <Alt+Click> Cycle displayed currency"--]] 
--[[Translation missing --]]
--[[ L["Currency_EraseData"] = "<Alt+Click> Erase highlighted character data"--]] 
--[[Translation missing --]]
--[[ L["Currency_TotalMoney"] = "Total money on realm: "--]] 
--[[Translation missing --]]
--[[ L["Currency_UpdatedAbbr"] = "Upd."--]] 
--[[Translation missing --]]
--[[ L["DoReloadUI"] = "You need to Reload the UI for changes to take effect. Reload Now?"--]] 
L["DragFramesDesc"] = "允許自由移動標準介面視窗。關閉後需要重新載入介面。"
L["EditMode_NotReady"] = "RealUI 的編輯模式版面|cffff4444尚未就緒|r，因此下方兩個選項變灰。請重新載入介面後再試。"
L["EventNotifier_EnabledDesc"] = "顯示行事曆邀請、公會活動和小地圖上稀有怪物的通知。在此開啟後，行事曆會在下一次載入畫面之後首次檢查。"
L["Extras_LootMissing"] = "「Instant loot」已變灰，因為 RealUI 的拾取模組沒有載入。"
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts_Chat"] = "Chat Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_ChatDesc"] = "This font is used for the chat box and occasionally numbers."--]] 
L["Fonts_Crit"] = "致命一擊和通知字型"
--[[Translation missing --]]
--[[ L["Fonts_Header"] = "Header Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_HeaderDesc"] = "This font is used primarily for titles and headers."--]] 
--[[Translation missing --]]
--[[ L["Fonts_Normal"] = "Normal Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_NormalDesc"] = "This font is used for most of the UI such as tooltips, quests, and objectives."--]] 
L["General_AccountDefaultUsed"] = "「Use the account default」已變灰，因為正在使用帳號預設值。"
--[[Translation missing --]]
--[[ L["General_AnchorPoint"] = "Anchor Point"--]] 
L["General_AnchorTo"] = "錨定到"
L["General_AnchorToCastBarDesc"] = "將此施法條錨定到螢幕，或固定到某個單位框架並跟隨它。\n\n固定後，下方的偏移以單位框架為基準，而不是螢幕。"
L["General_AnchorToResourceDesc"] = "將職業資源錨定到螢幕，或固定到某個單位框架並跟隨它。\n\n固定後，下方的偏移以單位框架為基準，而不是螢幕。"
L["General_AnchorToScreen"] = "螢幕"
L["General_AnchorToUnitDesc"] = "將此框架固定到某個單位框架並跟隨它，或留在螢幕上。\n\n建議：|cff00ff00%s|r。\n\n此框架最初就是相對於%s放置的，但一經拖曳，這種關聯就會消失。固定可以永久恢復它：偏移以錨點為基準儲存，因此無論哪一個移動，框架都會跟隨。\n\n固定後，上方的 X/Y 偏移不再生效。拖曳框架可微調；拖曳結果儲存為相對錨點的偏移。"
--[[Translation missing --]]
--[[ L["General_Debug"] = "Debug"--]] 
--[[Translation missing --]]
--[[ L["General_DebugDesc"] = "Provides extra debugging information"--]] 
--[[Translation missing --]]
--[[ L["General_Enabled"] = "Enabled"--]] 
--[[Translation missing --]]
--[[ L["General_EnabledDesc"] = "Enable/Disable %s"--]] 
--[[Translation missing --]]
--[[ L["General_InvalidParent"] = "The parent frame set for %s does not exist. Type /realadv and go to %s -> %s to set a new parent."--]] 
--[[Translation missing --]]
--[[ L["General_Lock"] = "Locked"--]] 
L["General_LockDesc"] = "取消勾選即可用滑鼠移動。不會儲存：重新載入後會再次鎖定。"
L["General_LockedBy"] = "「%s」關閉時變灰。"
L["General_LockedByPage"] = "%s關閉時變灰。勾選本頁頂端的「Enabled」即可開啟。"
L["General_NeedsReload"] = "需要重新載入介面才會生效。"
--[[Translation missing --]]
--[[ L["General_NoteParent"] = "To find the name of a frame, type /fstack and hover over the frame you want to attach to. Use ALT to cycle the green highlight area"--]] 
--[[Translation missing --]]
--[[ L["General_NoteReload"] = "Note: You will need to reload the UI (/rl) for changes to take effect."--]] 
L["General_NothingDragged"] = "「%s」已變灰，因為此框架沒有被手動移動過。"
--[[Translation missing --]]
--[[ L["General_Position"] = "Position"--]] 
--[[Translation missing --]]
--[[ L["General_Positions"] = "Positions"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatefalse"] = "|cffff0000Ignored|r - Single - Multiple"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatenil"] = "Ignored - Single - |cff00ff00Multiple|r"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatetrue"] = "Ignored - |cff00ff00Single|r - Multiple"--]] 
--[[Translation missing --]]
--[[ L["General_XOffset"] = "X Offset"--]] 
--[[Translation missing --]]
--[[ L["General_XOffsetDesc"] = "Offset in X direction (horizontal) from the given anchor point."--]] 
--[[Translation missing --]]
--[[ L["General_YOffset"] = "Y Offset"--]] 
--[[Translation missing --]]
--[[ L["General_YOffsetDesc"] = "Offset in Y direction (vertical) from the given anchor point."--]] 
--[[Translation missing --]]
--[[ L["GuildFriend_WhisperInvite"] = "<Click> Send whisper, <Alt+Click> %s"--]] 
--[[Translation missing --]]
--[[ L["HuD_AlertHuDChangeSize"] = "Changing the HuD size may alter the positions of some elements, therefore it is recommended to check UI Element positions once the changes have taken effect."--]] 
L["HuD_EditModeDPSTank"] = "編輯模式版面：DPS/坦克"
L["HuD_EditModeDPSTankDesc"] = "RealUI 為輸出和坦克專精保持啟用的編輯模式版面。預設：RealUI。"
L["HuD_EditModeHealing"] = "編輯模式版面：治療"
L["HuD_EditModeHealingDesc"] = "RealUI 為治療專精保持啟用的編輯模式版面。預設：RealUI-Healing。"
--[[Translation missing --]]
--[[ L["HuD_Height"] = "Height"--]] 
L["HuD_Horizontal"] = "HuD 水平位置"
L["HuD_HorizontalDesc"] = "調整單位框架及固定在其上的內容的水平位置。快捷列以及首領和競技場框架保持不動。"
L["HuD_ReattachDesc"] = "你手動拖曳過的元件不再跟隨「HuD 垂直位置」和「Anchor Width」滑桿 — 它們會留在你放下的位置。此操作會清除目前版面中的手動位置，讓滑桿重新控制它們。\n\n固定在單位框架上的施法條和職業資源不受影響，隊伍和團隊的錨點也不受影響。"
L["HuD_ReattachDone"] = "|cff30d0ffRealUI|r：已將 %d 個 HuD 元件重新連結到位置滑桿。"
L["HuD_ReattachUndone"] = "|cff30d0ffRealUI|r：已恢復 %d 個手動位置。"
--[[Translation missing --]]
--[[ L["HuD_ReverseBars"] = "Colored when full"--]] 
L["HuD_ShowElements"] = "預覽框架"
--[[Translation missing --]]
--[[ L["HuD_Uninterruptible"] = "Uninterruptible"--]] 
--[[Translation missing --]]
--[[ L["HuD_UseLarge"] = "Use Large HuD"--]] 
--[[Translation missing --]]
--[[ L["HuD_UseLargeDesc"] = "Increases size of key HuD elements (Unit Frames, etc)."--]] 
L["HuD_Vertical"] = "HuD 垂直位置"
--[[Translation missing --]]
--[[ L["HuD_VerticalDesc"] = "Adjust the vertical position of the entire HuD."--]] 
--[[Translation missing --]]
--[[ L["HuD_Width"] = "Width"--]] 
--[[Translation missing --]]
--[[ L["Infobar"] = "Infobar"--]] 
--[[Translation missing --]]
--[[ L["Infobar_AllBlocks"] = "All Blocks"--]] 
L["Infobar_BackgroundOpacity"] = "背景不透明度"
L["Infobar_BackgroundOpacityDesc"] = "Infobar 背景的不透明程度。"
--[[Translation missing --]]
--[[ L["Infobar_BlockGap"] = "Block Gap"--]] 
--[[Translation missing --]]
--[[ L["Infobar_BlockGapDesc"] = "The amount of space between each block."--]] 
L["Infobar_BlockLocked"] = "已關閉的區塊，其「Show label」和「Show icon」會變灰。"
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_Lock"] = "鎖定 Infobar"
L["Infobar_LockDesc"] = "取消勾選即可用滑鼠移動 Infobar 上的區塊。不會儲存：重新載入後會再次鎖定。"
L["Infobar_NoProgress"] = "下方的進度區塊關閉時，兩個狀態條開關會變灰。"
--[[Translation missing --]]
--[[ L["Infobar_ShowIcon"] = "Show icon"--]] 
--[[Translation missing --]]
--[[ L["Infobar_ShowLabel"] = "Show label"--]] 
--[[Translation missing --]]
--[[ L["Infobar_ShowStatusBar"] = "Show status bars"--]] 
--[[Translation missing --]]
--[[ L["Infobar_ShowStatusBarDesc"] = "Show the progress watch status bars."--]] 
--[[Translation missing --]]
--[[ L["Install"] = "CLICK TO INSTALL"--]] 
--[[Translation missing --]]
--[[ L["Install_UseHighRes"] = "Enable high resolution scaling"--]] 
--[[Translation missing --]]
--[[ L["Install_UseHighResDec"] = "Set up RealUI using 2x UI Scaling so that UI elements are easier to see on a high resolution display."--]] 
L["Install_WizardMayReset"] = "|cffffcc00⚠|r 首次設定或升級時，安裝精靈可能會重設此選項。"
--[[Translation missing --]]
--[[ L["Inventory"] = "Inventory"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilter"] = "Create a new filter bag"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilterDesc"] = "New filter bags cannot share a name with an existing one. They are not case sensitive."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Duplicate"] = "A filter with this name already exists."--]] 
L["Inventory_FilterLocked"] = "過濾器停用時，它的位置以及上移、下移按鈕會變灰。"
--[[Translation missing --]]
--[[ L["Inventory_MaxHeight"] = "Max Height"--]] 
--[[Translation missing --]]
--[[ L["Inventory_MaxHeightDesc"] = "The height at which Inventory will create a new column, as a percentage of screen height."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Restack"] = "Re-stack Items"--]] 
--[[Translation missing --]]
--[[ L["Inventory_SellJunk"] = "Auto Sell Junk"--]] 
L["Inventory_SellJunkDesc"] = "與商人對話時，出售垃圾包中的物品。"
--[[Translation missing --]]
--[[ L["Layout_ApplyOOC"] = "Layout will change after you leave combat."--]] 
--[[Translation missing --]]
--[[ L["Layout_DPSTank"] = "DPS/Tank"--]] 
--[[Translation missing --]]
--[[ L["Layout_Healing"] = "Healing"--]] 
--[[Translation missing --]]
--[[ L["Layout_Layout"] = "Layout"--]] 
--[[Translation missing --]]
--[[ L["Layout_Link"] = "Link Layouts"--]] 
L["Layout_LinkDesc"] = "使 DPS/Tank 和 Healing 版面中 HuD 的位置和大小保持一致：「HuD 垂直位置」和「HuD 水平位置」、快捷列的「上方快捷列垂直位置」、單位框架的「Anchor Width」、首領框架的位置以及 HuD 大小。開啟時會把目前版面儲存的所有位置複製到另一個版面。其他設定仍依版面分開。\n\n|cffffcc00帳號通用：|r此選項適用於每個角色，因為它寫入的兩個版面設定檔由所有角色共用。|cff808080/realui resetchar|r 不會清除它。"
L["Minimap_GathererMissing"] = "「Gatherer toggle」已變灰，因為沒有安裝 Gatherer 插件。"
L["Minimap_HideAddonBox"] = "隱藏插件按鈕"
L["Minimap_HideAddonBoxDesc"] = "Infobar 的插件區塊開啟時，隱藏小地圖的插件按鈕。取消勾選可同時顯示兩者。"
L["Minimap_HideDiel"] = "隱藏晝夜標誌"
L["Minimap_HideDielDesc"] = "Infobar 的時鐘以圖示顯示晝夜時，隱藏小地圖的晝夜標誌。取消勾選可同時顯示兩者。"
L["MirrorBar_EnabledDesc"] = "用 RealUI 的計時條取代暴雪的呼吸、疲勞和假死計時條。關閉後需要重新載入介面，暴雪的計時條才會恢復。"
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "調整角色周圍法術警示的大小。"
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Pages_AroundCharacter"] = "角色周圍"
L["Pages_Auras"] = "光環"
L["Pages_AurasOff"] = "螢幕右上角的暴雪增益和減益框架顯示你自己的效果。目標、專注目標、目標的目標、首領和競技場框架不顯示光環。"
L["Pages_BuildError"] = "由於 %s 發生錯誤，無法產生此頁面。"
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "名條"
L["Pages_NotInstalled"] = "%s 未安裝。"
L["Pages_Off"] = "%s 已關閉。請在「Components」頁面或插件清單中開啟它，然後重新載入。"
L["Pages_RealUI"] = "RealUI 本身"
L["Pages_RestOfScreen"] = "螢幕其他部分"
L["Pages_StandingDown"] = "%s 處於待命狀態，因為另一個插件在做它的工作。要使用它，請在插件清單中關閉那個插件並重新載入。"
L["Pages_Tracker"] = "目標追蹤"
--[[Translation missing --]]
--[[ L["Patch_DoApply"] = "A patch has been applied, the UI must be reloaded for the changes to take affect."--]] 
--[[Translation missing --]]
--[[ L["Patch_MiniPatch"] = "RealUI Mini Patch"--]] 
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_NothingToDelete"] = "「Delete Profile」已變灰，因為沒有可刪除的設定檔：RealUI、RealUI-Healing 和使用中的設定檔一律保留。"
--[[Translation missing --]]
--[[ L["Progress"] = "Progress Watch"--]] 
--[[Translation missing --]]
--[[ L["Progress_Cycle"] = "<Alt+Click> Cycle display"--]] 
--[[Translation missing --]]
--[[ L["Progress_OpenArt"] = "<Click> Open equipped artifact"--]] 
--[[Translation missing --]]
--[[ L["Progress_OpenHonor"] = "<Click> Open honor talents"--]] 
--[[Translation missing --]]
--[[ L["Progress_OpenRep"] = "<Click> Open faction list"--]] 
--[[Translation missing --]]
--[[ L["Raid_30Width"] = "30 Player Width"--]] 
--[[Translation missing --]]
--[[ L["Raid_40Width"] = "40 Player Width"--]] 
--[[Translation missing --]]
--[[ L["Raid_LargeGroup"] = "Large groups"--]] 
--[[Translation missing --]]
--[[ L["Raid_LargeGroupDesc"] = "Use horizontal groups while in large groups like raids or battlegrounds"--]] 
--[[Translation missing --]]
--[[ L["Raid_ShowSolo"] = "Show While Solo"--]] 
--[[Translation missing --]]
--[[ L["Raid_SmallGroup"] = "Small groups"--]] 
--[[Translation missing --]]
--[[ L["Raid_SmallGroupDesc"] = "Use horizontal groups while in small groups like dungeons or arenas"--]] 
--[[Translation missing --]]
--[[ L["Reset_Confirm"] = "Are you sure you wish to reset RealUI?"--]] 
--[[Translation missing --]]
--[[ L["Reset_SettingsLost"] = "All user settings will be lost."--]] 
--[[Translation missing --]]
--[[ L["Resource"] = "Class Resource"--]] 
--[[Translation missing --]]
--[[ L["Resource_Gap"] = "Gap"--]] 
--[[Translation missing --]]
--[[ L["Resource_GapDesc"] = "The distance between each %s."--]] 
--[[Translation missing --]]
--[[ L["Resource_HeightDesc"] = "Adjust the height of the resource anchor."--]] 
--[[Translation missing --]]
--[[ L["Resource_HideUnused"] = "Hide unused %s"--]] 
--[[Translation missing --]]
--[[ L["Resource_HideUnusedDesc"] = "Only show the %s you have."--]] 
--[[Translation missing --]]
--[[ L["Resource_Reverse"] = "Reverse orientation"--]] 
--[[Translation missing --]]
--[[ L["Resource_ReverseDesc"] = "Reverse the orientation of the %s display."--]] 
--[[Translation missing --]]
--[[ L["Resource_WidthDesc"] = "Adjust the width of the resource anchor."--]] 
L["Scope_Account"] = "此帳號的所有角色，兩種版面通用。"
L["Scope_Appearance"] = "使用中的 Skins 設定檔。所有角色共用一個，除非你在「Profiles」頁面將它與版面連結。儲存在別處的選項會另行說明。"
L["Scope_Character"] = "此角色。"
L["Scope_Class"] = "你的所有該職業角色，兩種版面通用。「Enabled」僅為%s版面儲存。"
L["Scope_ControlAccount"] = "為所有角色儲存。"
L["Scope_ControlCharacter"] = "僅為此角色儲存。"
L["Scope_ControlMinimap"] = "依上方「Position Scope」的選擇儲存。"
L["Scope_ControlPerLayout"] = "依版面分別儲存。"
L["Scope_Extras"] = "%s版面，適用於使用它的每個角色。另一種版面有自己的設定。標有「Account-wide」的開關為所有角色儲存。"
L["Scope_Frames"] = "Frame Mover：%s版面，適用於使用它的每個角色。編輯模式：此角色。Draggable Frames：所有角色。"
L["Scope_HuD"] = "%s版面，適用於使用它的每個角色。另一種版面有自己的設定。版面和兩個編輯模式版面為此角色儲存，「Link Layouts」為所有角色儲存。"
L["Scope_Inventory"] = "此帳號的所有角色，兩種版面通用。背包拖曳後的位置為此角色儲存。"
L["Scope_Layout"] = "%s版面，適用於使用它的每個角色。另一種版面有自己的設定。"
L["Scope_LayoutMixed"] = "%s版面，適用於使用它的每個角色。另一種版面有自己的設定。儲存在別處的選項會另行說明。"
L["Scope_Minimap"] = "%s版面，適用於使用它的每個角色。另一種版面有自己的設定。小地圖的位置另行儲存：見「Position」分頁。"
L["Scope_Overview"] = "此頁沒有內容。其他每個頁面都以這樣一行開頭；各說法的含義見下文。"
L["Scope_Profiles"] = "設定檔由所有角色共用。每個專精使用哪個設定檔以及連結開關，為此角色儲存。"
L["Scope_SavedFor"] = "|cffffcc00儲存範圍：|r%s"
L["Scope_Systems"] = "模組開關和效能監視：%s版面，適用於使用它的每個角色。GC Mode：隨 Skins 設定檔儲存，適用於所有角色，除非它與版面連結。"
--[[Translation missing --]]
--[[ L["Slash_Profile"] = "|cFFBB0000CPU Profiling is enabled!|r To disable, type: |cFF8080FF/cpuProfiling|r"--]] 
--[[Translation missing --]]
--[[ L["Slash_RealUI"] = "Type %s to configure UI style, positions and settings."--]] 
--[[Translation missing --]]
--[[ L["Slash_Taint"] = "|cFFBB0000Taint Logging is enabled!|r To disable, type: |cFF8080FF/taintLogging|r"--]] 
--[[Translation missing --]]
--[[ L["Spec_ChangeGear"] = "<Right+Click> Cycle equip sets, <Alt+Right+Click> Unassign equip set"--]] 
--[[Translation missing --]]
--[[ L["Spec_ChangeSpec"] = "<Click> Change spec, <Alt+Click> Change loot spec"--]] 
--[[Translation missing --]]
--[[ L["Spec_Open"] = "<Click> Open talent frame"--]] 
--[[Translation missing --]]
--[[ L["Spec_SpecChanger"] = "Spec Changer"--]] 
--[[Translation missing --]]
--[[ L["Start"] = "Start"--]] 
--[[Translation missing --]]
--[[ L["Start_Config"] = "RealUI Config"--]] 
--[[Translation missing --]]
--[[ L["Sys_AverageAbbr"] = "Avg"--]] 
--[[Translation missing --]]
--[[ L["Sys_CurrentAbbr"] = "Cur"--]] 
--[[Translation missing --]]
--[[ L["Sys_Stat"] = "Stat"--]] 
--[[Translation missing --]]
--[[ L["Sys_SysInfo"] = "System Info"--]] 
L["Systems_ModuleActionBars"] = "快捷列版面"
L["Systems_ModuleCooldownCount"] = "冷卻計數"
L["Systems_ModuleEventNotifier"] = "事件通知"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleLoot"] = "拾取視窗"
L["Systems_ModuleSpellAlerts"] = "法術警示"
L["Systems_ModuleWorldMarker"] = "世界標記按鈕"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorOff"] = "「Anchor to Cursor」關閉時，「Side」和偏移會變灰。"
--[[Translation missing --]]
--[[ L["Tooltips_ShowIDs"] = "Show object IDs"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_ShowRealm"] = "Show realm names"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_ShowTitles"] = "Show player titles"--]] 
--[[Translation missing --]]
--[[ L["Tweaks_CooldownCount"] = "Cooldown Count"--]] 
--[[Translation missing --]]
--[[ L["Tweaks_CooldownCountDesc"] = "Modifies the countdown text on cooldown swipes"--]] 
--[[Translation missing --]]
--[[ L["Tweaks_UITweaks"] = "UI Tweaks"--]] 
--[[Translation missing --]]
--[[ L["Tweaks_UITweaksDesc"] = "Minor functional tweaks for the default UI"--]] 
L["UnitFrames_AltBarStyle"] = "替代狀態條樣式"
L["UnitFrames_AltBarStyleDesc"] = "使用深色前景，前景縮短時露出彩色背景條。關閉時，狀態條使用一般的純色填滿。"
--[[Translation missing --]]
--[[ L["UnitFrames_AnchorWidth"] = "Anchor Width"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_AnchorWidthDesc"] = "The amount of space between the Player frame and the Target frame."--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_AnnounceChatDesc"] = "Chat channel used for trinket announcement."--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_AnnounceTrink"] = "Announce trinkets"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_AnnounceTrinkDesc"] = "Announce opponent trinket use to chat."--]] 
L["UnitFrames_AurasElsewhere"] = "此框架的增益和減益在「光環」頁面設定。"
L["UnitFrames_BackgroundColor"] = "背景顏色"
L["UnitFrames_BackgroundOpacity"] = "背景不透明度"
L["UnitFrames_BarStyle"] = "狀態條樣式"
L["UnitFrames_BossAltPowerOnly"] = "僅在有特殊能量時顯示能量條"
L["UnitFrames_BossAltPowerOnlyDesc"] = "除非戰鬥中有特殊能量，否則隱藏首領的能量條。關閉此項時，在抽取法力或打斷類戰鬥中仍可看到首領的法力。"
L["UnitFrames_BossArenaHorizontal"] = "首領和競技場水平位置"
L["UnitFrames_BossArenaVertical"] = "首領和競技場垂直位置"
L["UnitFrames_BossCastBars"] = "顯示施法條"
L["UnitFrames_BossCastBarsDesc"] = "每個首領框架下方的施法條。施法無法打斷時顯示為暗紅色。"
L["UnitFrames_BossHighlight"] = "突顯目前目標"
L["UnitFrames_BossHighlightDesc"] = "在你目前選取的首領的框架周圍顯示邊框。"
L["UnitFrames_BossNearTarget"] = "兩個滑桿已變灰，因為這些框架位於目標框架旁邊。它們在「Screen edge」下生效。"
L["UnitFrames_BossNothingDragged"] = "「Reset position」已變灰，因為你沒有拖曳過這些框架。"
L["UnitFrames_BossUseDefaultDesc"] = "清除在此設定檔中所做的上述選擇，讓首領和競技場框架跟隨帳號預設值。此處沒有選擇時變灰。"
--[[Translation missing --]]
--[[ L["UnitFrames_BuffCount"] = "Buff Count"--]] 
L["UnitFrames_CellHeight"] = "儲存格高度"
L["UnitFrames_CellWidth"] = "儲存格寬度"
L["UnitFrames_ClassColorBackground"] = "背景使用職業顏色"
L["UnitFrames_ClassColorForeground"] = "前景使用職業顏色"
--[[Translation missing --]]
--[[ L["UnitFrames_DebuffCount"] = "Debuff Count"--]] 
L["UnitFrames_DebuffType"] = "減益類型顏色"
L["UnitFrames_DebuffTypeDesc"] = "左上角的小方塊，依減益類型（魔法、詛咒、疾病、中毒）著色，適用於這些類型的所有減益，而不僅是你能驅散的。"
L["UnitFrames_DispelIcon"] = "可驅散減益圖示"
L["UnitFrames_ForegroundColor"] = "前景顏色"
L["UnitFrames_ForegroundOpacity"] = "前景不透明度"
L["UnitFrames_FrameSize"] = "框架大小"
--[[Translation missing --]]
--[[ L["UnitFrames_Gap"] = "Gap"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_GapDesc"] = "Vertical distance between each unit."--]] 
L["UnitFrames_Grid2"] = "隊伍和團隊框架由 Grid2 處理。它開啟時 RealUI 自己的團隊和隊伍框架不運作，因此相關設定變灰。"
L["UnitFrames_GroupNothingDragged"] = "「Reset position」已變灰，因為你在此版面中沒有拖曳過這些框架。"
L["UnitFrames_GroupPositionDesc"] = "在快捷列之間：團隊和隊伍框架在快捷列之間置中，隨快捷列移動，並隨團隊人數向兩側擴展。左側：位於螢幕左邊緣。適用於目前版面。手動拖曳的位置優先於此選擇，直到你將其重設。"
L["UnitFrames_GroupsEnabledDesc"] = "顯示 RealUI 自己的隊伍和團隊框架。"
L["UnitFrames_GroupSharedNote"] = "隊伍和團隊框架共用這些儲存格設定。兩者各有自己的錨點：在 /realui 設定列上勾選「預覽框架」即可拖曳。每種版面各自儲存位置。"
L["UnitFrames_GroupsOff"] = "下方的「Enabled」關閉時，位置選項會變灰：沒有可放置的團隊或隊伍框架。"
L["UnitFrames_GroupUseDefaultDesc"] = "清除在目前版面中所做的上述選擇，讓團隊和隊伍框架跟隨帳號預設值。此處沒有選擇時變灰。"
L["UnitFrames_HealthBarColors"] = "生命條顏色（玩家、目標和首領）"
L["UnitFrames_HealthPrediction"] = "生命預測"
L["UnitFrames_HealthPredictionDesc"] = "在生命條上顯示即將到來的治療、傷害吸收和治療吸收。"
L["UnitFrames_HealthTextColor"] = "生命文字顏色"
L["UnitFrames_HealthTextColorReset"] = "重設生命文字顏色"
L["UnitFrames_HoTsOnly"] = "僅持續治療和護盾"
L["UnitFrames_HoTsOnlyDesc"] = "左側圖示僅顯示精選的持續治療和護盾，而不是你的全部增益。"
--[[Translation missing --]]
--[[ L["UnitFrames_ModifierKey"] = "Modifier Key"--]] 
L["UnitFrames_MyBuffsCount"] = "顯示我的增益數量"
L["UnitFrames_MyBuffsCountDesc"] = "每個儲存格最多顯示多少個你的增益。"
L["UnitFrames_MyBuffsIcon"] = "我的增益圖示"
L["UnitFrames_NameTextColor"] = "名字文字顏色"
L["UnitFrames_NameTextColorReset"] = "重設名字文字顏色"
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAuras"] = "Show NPC Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAurasDesc"] = "Show Buffs/Debuffs cast by NPCs."--]] 
L["UnitFrames_OutOfRangeOpacity"] = "超出距離時的不透明度"
L["UnitFrames_OutOfRangeOpacityDesc"] = "超出你施法距離的玩家，其儲存格的不透明程度。"
L["UnitFrames_PartyRow"] = "隊伍框架橫排"
L["UnitFrames_PartyRowDesc"] = "在兩種版面中將隊伍框架排成一列橫排而不是直排（如果使用中的是自訂設定檔，也包括它）。"
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAuras"] = "Show Player Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAurasDesc"] = "Show Buffs/Debuffs cast by you."--]] 
L["UnitFrames_PowerTextColor"] = "能量文字顏色"
L["UnitFrames_PowerTextColorReset"] = "重設能量文字顏色"
L["UnitFrames_ReverseFillDesc"] = "反轉此框架狀態條的填滿方向。"
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocus"] = "Click to set Focus"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocusDesc"] = "Set focus by click+modifier on a Unit Frame."--]] 
L["UnitFrames_Spacing"] = "間距"
L["UnitFrames_StatusTextOutline"] = "狀態文字外框"
L["UnitFrames_StatusTextOutline_Outline"] = "外框"
L["UnitFrames_StatusTextOutline_Shadow"] = "陰影"
L["UnitFrames_StatusTextOutline_Thick"] = "粗外框"
L["UnitFrames_StatusTextOutlineDesc"] = "選擇生命和能量文字的外框方式。"
L["UnitFrames_TextColors"] = "文字顏色"
--[[Translation missing --]]
--[[ L["UnitFrames_Units"] = "Units"--]] 
L["Version"] = "版"
--[[Translation missing --]]
--[[ L["WorldMarker"] = "World Marker"--]] 
--[[Translation missing --]]
--[[ L["WorldMarker_Show"] = "Show the World Marker in..."--]] 
--[[Translation missing --]]
--[[ L["WorldMarkerDesc"] = "Quick access to World Markers"--]] 
-- cf-localization end
end
