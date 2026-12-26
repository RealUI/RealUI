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
L["AltPowerBar"] = "特殊能量條"
L["AltPowerBar_Desc"] = "取代暴雪預設的特殊能量條。"
L["Appearance_AddonMissing"] = "對應的插件未安裝時，該外觀會變灰。"
--[[Translation missing --]]
--[[ L["Appearance_ButtonColor"] = "Button Color"--]] 
L["Appearance_ButtonColorDesc"] = "保持預設時，按鈕顏色跟隨色彩模式。更改之後，它在每種模式下都保持不變，直到你按下「重設」。"
L["Appearance_ButtonColorResetDesc"] = "讓色彩模式重新決定按鈕顏色。"
L["Appearance_ButtonGradient"] = "按鈕漸層"
L["Appearance_ButtonGradientDesc"] = "按鈕使用漸層效果"
--[[Translation missing --]]
--[[ L["Appearance_ClassColorHealth"] = "Class Colored Health"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorNames"] = "Class Colored Names"--]] 
L["Appearance_ColorMode"] = "色彩模式"
L["Appearance_ColorModeDesc"] = "所有美化視窗使用的配色。HDR 會加深黑色，並提亮邊框和職業顏色。三種色盲模式會調整醒目顏色，讓紅綠色盲、紅色弱和藍黃色盲的玩家也能清楚分辨。\n\n「顯示設定」中的 HDR 核取方塊也會更改此項。"
L["Appearance_ColorModeHDR"] = "色彩模式：HDR"
L["Appearance_ColorUnchanged"] = "未更改過的顏色，其重設按鈕會變灰：它已經跟隨色彩模式。"
L["Appearance_ConfigBar"] = "/realui 開啟的設定列"
L["Appearance_FontScale"] = "字型縮放"
L["Appearance_FontScaleDesc"] = "聊天視窗和滑鼠提示字型大小的倍率。\n\n它獨立於介面縮放，可以在選擇顯示預設組之後再調整。"
--[[Translation missing --]]
--[[ L["Appearance_FrameColor"] = "Frame Color"--]] 
L["Appearance_FrameColorDesc"] = "RealUI 框架背景的顏色和透明度。這裡的透明度決定 RealUI 框架背景的不透明程度。\n\n保持預設時，顏色跟隨色彩模式。更改之後，它在每種模式下都保持不變，直到你按下「重設」。"
L["Appearance_FrameColorResetDesc"] = "讓色彩模式重新決定框架顏色。"
L["Appearance_HeroTalents"] = "自訂英雄天賦位置"
L["Appearance_HeroTalentsBalanced"] = "均衡（50, -4）"
L["Appearance_HeroTalentsCenter"] = "正中（0, 0）"
L["Appearance_HeroTalentsCompact"] = "緊湊（38, -18）"
L["Appearance_HeroTalentsDesc"] = "在天賦視窗中為英雄天賦區域使用另一個位置。\n\n|cff888888關閉時保持暴雪的預設位置。|r"
L["Appearance_HeroTalentsLeft"] = "左移（30, -4）"
L["Appearance_HeroTalentsLowered"] = "下移（50, -28）"
L["Appearance_HeroTalentsPreset"] = "英雄天賦位置預設組"
L["Appearance_HeroTalentsPresetDesc"] = "為英雄天賦區域選擇一個預先設定的位置。"
L["Appearance_HeroTalentsTop"] = "頂端置中（0, -4）"
L["Appearance_Highlight"] = "自訂醒目顯示"
L["Appearance_HighlightColor"] = "醒目顏色"
L["Appearance_HighlightColorDesc"] = "自訂的醒目顏色。\n\n|cff888888「自訂醒目顯示」未開啟時無法使用。|r"
L["Appearance_HighlightDesc"] = "使用自訂的醒目顏色"
--[[Translation missing --]]
--[[ L["Appearance_HighRes"] = "High Resolution"--]] 
L["Appearance_HighResConfirm"] = "HiDPI 會將介面縮放從 %.2f 加倍到 %.2f，所有內容都會變成大約兩倍大。它用於在 4K 顯示器上實現像素級精確的縮放（4K 預設組）。如果想在 4K 螢幕上得到 1440p 的效果，請使用「Desktop 1440p」預設組並關閉 HiDPI。\n\n仍要開啟 HiDPI 嗎？"
--[[Translation missing --]]
--[[ L["Appearance_HighResDesc"] = "This will double the current UI Scale to make interface elements easier to see.\\n\\nNote: This is only recommended when using a display with a vertical resolution of 1440 px or larger."--]] 
L["Appearance_HighResPresetNote"] = "|cffffcc00注意：|r在「顯示設定」中選擇預設組時也會更改此項。"
L["Appearance_ModScale"] = "Infobar 和設定列縮放"
L["Appearance_ModScaleDesc"] = "這兩者的大小，疊加在介面縮放之上。其他內容不變。\n\n%s"
--[[Translation missing --]]
--[[ L["Appearance_Pixel"] = "Pixel Perfect"--]] 
--[[Translation missing --]]
--[[ L["Appearance_PixelDesc"] = "Sets the scale of the UI so that an in-game pixel matches your physical screen's pixels."--]] 
L["Appearance_PixelLocksScale"] = "開啟「Pixel Perfect」時「Custom UI Scale」會變灰，因為此時縮放由你的螢幕計算得出。"
L["Appearance_PixelNote"] = "|cffffcc00注意：|r開啟時，自訂縮放輸入框會鎖定，其數值自動計算。"
L["Appearance_ScaleHelp"] = "各項縮放設定如何搭配："
L["Appearance_ScaleHelp1"] = "1. |cff00ff00顯示設定|r — 在那裡選擇預設組會設定下面全部四項。之後你可以在這裡更改。"
L["Appearance_ScaleHelp2"] = "2. |cff00ff00%s|r — 依你的螢幕計算縮放，並鎖定「%s」。"
L["Appearance_ScaleHelp3"] = "3. |cff00ff00%s|r — 你自己的數值，在「%s」關閉時使用。"
L["Appearance_ScaleHelp4"] = "4. |cff00ff00%s|r — 將第 2 或第 3 項得出的縮放加倍。"
L["Appearance_ScaleHelp5"] = "5. |cff00ff00%s|r — 只縮放這兩者，疊加在其他設定之上。"
L["Appearance_SkinFeatures"] = "美化項目"
L["Appearance_SkinFeaturesDesc"] = "個別開啟或關閉各個介面元件的美化。"
L["Appearance_SkinNotInstalled"] = "%s 未安裝。安裝該插件後才能開啟此外觀。"
--[[Translation missing --]]
--[[ L["Appearance_Skins"] = "Skins"--]] 
L["Appearance_SkinStyle"] = "美化樣式"
L["Appearance_SkinStyleDesc"] = "調整經過美化的介面元件的視覺樣式。"
L["Appearance_SkinTracker"] = "美化目標追蹤器"
L["Appearance_SkinTrackerDesc"] = "美化目標/任務追蹤器。\n\n|cff888888關閉後恢復暴雪預設的追蹤器外觀。|r"
--[[Translation missing --]]
--[[ L["Appearance_StripeOpacity"] = "Stripe Opacity"--]] 
L["Appearance_TalentArt"] = "天賦背景圖"
L["Appearance_TalentArtDesc"] = "在天賦樹後面顯示暴雪的職業背景圖。\n\n|cff888888關閉後隱藏背景圖，改為純深色背景。|r"
--[[Translation missing --]]
--[[ L["Appearance_UIScale"] = "Custom UI Scale"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScaleDesc"] = "Set a custom UI scale (%.2f - %.2f). Note: UI elements may lose their sharp appearance."--]] 
L["Appearance_UIScaleNote"] = "|cffffcc00注意：|r開啟「Pixel Perfect」時此數值不起作用（縮放自動計算）。在「顯示設定」中選擇預設組時也會更改它。"
L["Appearance_UIScaleNumber"] = "必須輸入數字"
L["Appearance_UIScaleRange"] = "數值必須在 %.2f 到 %.2f 之間"
L["Appearance_WorldMapSkin"] = "美化世界地圖"
L["Appearance_WorldMapSkinDesc"] = "以 RealUI 的風格繪製世界地圖。如果地圖標記引發錯誤（「動作被阻擋」、SetPassThroughButtons），請取消勾選：暴雪內建的地圖沒有這些錯誤。兩種情況下都會顯示座標。"
L["Auras_AfterCombat"] = "|cff30d0ffRealUI Auras|r：變更將在戰鬥結束後生效。"
L["Auras_AllRows"] = "所有光環列"
L["Auras_AnchorBottomLeft"] = "下方，從左側開始"
L["Auras_AnchorBottomRight"] = "下方，從右側開始"
L["Auras_AnchorColumnDesc"] = "此列附著在框架的哪個位置。內側：框架位於目標框架旁邊時，朝向目標框架；位於螢幕邊緣時，朝向螢幕中央。外側：另一側，僅在位於目標旁邊時有效；在螢幕邊緣時此列會放在內側，排在另一列旁邊。"
L["Auras_AnchorDesc"] = "此列附著在框架的哪個位置。"
L["Auras_AnchorLeft"] = "左側，置中"
L["Auras_AnchorLeftBottom"] = "左側，底部"
L["Auras_AnchorLeftTop"] = "左側，頂端"
L["Auras_AnchorRight"] = "右側，置中"
L["Auras_AnchorRightBottom"] = "右側，底部"
L["Auras_AnchorRightTop"] = "右側，頂端"
L["Auras_AnchorSideInner"] = "框架旁邊，內側"
L["Auras_AnchorSideOuter"] = "框架旁邊，外側"
L["Auras_AnchorTopLeft"] = "上方，從左側開始"
L["Auras_AnchorTopRight"] = "上方，從右側開始"
L["Auras_Arrangement"] = "光環列排列"
L["Auras_ArrangementBuffsFirst"] = "增益緊貼框架，減益在其上方"
L["Auras_ArrangementBuffsFirstDesc"] = "增益列位於框架頂端；減益列疊在它上面，增益每多一排，減益列就上移一排。"
L["Auras_ArrangementCustom"] = "自訂（在下方各列中設定）"
L["Auras_ArrangementDesc"] = "減益列和增益列在框架上方如何排列。上下疊放時，下面一列每多佔一排，上面一列就上移一排。並排時，兩列都從框架頂端開始，各自在框架全寬處換排，因此兩者圖示合計超過 7 個（Healing 版面為 8 個）時會互相重疊。僅限此版面。選擇一項會同時設定下方兩列的「錨點」、「水平延伸」和「垂直延伸」；在那裡更改這些選項也會改變此項。"
L["Auras_ArrangementSideBySide"] = "並排：減益從左側開始，增益從右側開始"
L["Auras_ArrangementSideBySideDesc"] = "兩列都從框架頂端開始，減益從左側、增益從右側，各自在框架全寬處換排。兩者圖示合計超過 7 個（Healing 版面為 8 個）時會互相重疊。"
L["Auras_ArrangementStacked"] = "減益緊貼框架，增益在其上方"
L["Auras_ArrangementStackedDesc"] = "減益列位於框架頂端；增益列疊在它上面，減益每多一排，增益列就上移一排。"
L["Auras_BuffCountdown"] = "增益圖示倒數"
L["Auras_BuffCountdownDesc"] = "在增益追蹤（BuffIconCooldownViewer）上顯示倒數數字。暴雪預設不顯示。"
L["Auras_Buffs"] = "增益"
L["Auras_CooldownManager"] = "冷卻管理器"
L["Auras_CooldownManagerMissing"] = "按鈕已變灰，因為此角色無法使用暴雪的冷卻管理器。"
L["Auras_CornerPlacement"] = "你的增益和減益由螢幕右上角的暴雪框架顯示。只有選擇「玩家框架上方」時才會繪製這些光環列（「光環」頁面，「所有光環列」分頁）。"
L["Auras_Count"] = "圖示數量"
L["Auras_CountDesc"] = "0 表示不顯示圖示，與以前 HuD 的滑桿相同；要關閉此列，請使用「啟用」。"
L["Auras_Debuffs"] = "減益"
L["Auras_Distance"] = "與框架的距離"
L["Auras_DistanceBuffsDesc"] = "與框架的距離。當增益列開啟且使用相同錨點時，此列改為附著在增益列上，與其相距 %s。"
L["Auras_DistanceBuffsSideDesc"] = "與框架的距離。當增益列開啟且位於框架的同一側時（在螢幕邊緣，兩個「框架旁邊」錨點都在內側），此列改為附著在增益列上，與其相距 %s。"
L["Auras_DistanceDebuffsDesc"] = "與框架的距離。當減益列開啟且使用相同錨點時，此列改為附著在減益列上，與其相距 %s。"
L["Auras_DistanceDebuffsSideDesc"] = "與框架的距離。當減益列開啟且位於框架的同一側時（在螢幕邊緣，兩個「框架旁邊」錨點都在內側），此列改為附著在減益列上，與其相距 %s。"
L["Auras_DistanceDesc"] = "從框架邊緣算起。"
L["Auras_EnableColumnDesc"] = "顯示此列，五個框架上各有一列。"
L["Auras_EnableDesc"] = "顯示此列。"
L["Auras_Filter"] = "顯示"
L["Auras_FilterAll"] = "全部"
L["Auras_FilterBuffsDesc"] = "顯示哪些增益。"
L["Auras_FilterClassImportant"] = "我的，且對我的職業重要"
L["Auras_FilterCrowdControl"] = "群體控制"
L["Auras_FilterDebuffsDesc"] = "顯示哪些減益。"
L["Auras_FilterDesc"] = "「我的，且對我的職業重要」只保留暴雪標記為值得你的職業追蹤的法術，去掉次要的觸發效果。"
L["Auras_FilterDispellable"] = "可驅散"
L["Auras_FilterImportant"] = "重要"
L["Auras_FilterMine"] = "由我施放"
L["Auras_FilterNotMine"] = "非我施放"
L["Auras_GreyOthers"] = "非我施放的光環顯示為灰色"
L["Auras_GreyOthersDesc"] = "先顯示你的光環，再以灰色顯示其他人的。如果「顯示」已經只選取你的或其他玩家的光環，則不起作用。"
L["Auras_GreyOthersLocked"] = "灰色顯示選項已變灰：「顯示」已經只選取你的或其他玩家的光環。"
L["Auras_GrowthX"] = "水平延伸"
L["Auras_GrowthXDesc"] = "選擇「框架旁邊」時，一律朝遠離框架的方向延伸。"
L["Auras_GrowthXLocked"] = "「水平延伸」已變灰：框架旁邊的光環列一律朝遠離框架的方向延伸。"
L["Auras_GrowthY"] = "垂直延伸"
L["Auras_GrowthYDesc"] = "第二排圖示放在第一排的上方還是下方。"
L["Auras_Hide"] = "隱藏法術"
L["Auras_HideBuffDesc"] = "輸入法術 ID 並按 Enter（或貼上法術連結）：該增益不再顯示在此列中。"
L["Auras_HideDebuffDesc"] = "輸入法術 ID 並按 Enter（或貼上法術連結）：該減益不再顯示在此列中。"
L["Auras_HideDesc"] = "其他列不受影響。暴雪只允許插件在能夠辨識法術的地方隱藏它：你自己和友方玩家的增益、敵人身上的減益，以及少數被標記為永不保密的法術（精疲力竭、飽足）。敵方生物或首領身上的增益不行，你自己的大多數減益也不行：這些法術仍會顯示。"
L["Auras_HideList"] = "已隱藏的法術：%s。"
L["Auras_HideListEmpty"] = "已隱藏的法術：無，因此沒有可恢復顯示的法術。"
L["Auras_HideNoSpell"] = "沒有 ID 為 %d 的法術"
L["Auras_HideNoText"] = "請輸入法術 ID（數字）"
L["Auras_HideNotSpellID"] = "「%s」不是法術 ID：請輸入數字，例如 57723"
L["Auras_HideSpellID"] = "法術 %d"
L["Auras_HideSpellUnknown"] = "未知法術"
L["Auras_HideTracked"] = "排除冷卻管理器顯示的增益"
L["Auras_HideTrackedDesc"] = "玩家框架上方的增益列會略過冷卻管理器已追蹤的增益（其「追蹤的增益」和「追蹤的狀態條」），讓每個增益只在一處顯示。此項生效時，該列先顯示你自己的增益，再顯示其他玩家的，最多可容納「圖示數量」的兩倍。清單跟隨你的專精以及你在冷卻管理器設定中的選擇，在關閉該視窗後更新，且只在脫離戰鬥時更新。以下情況不起作用：冷卻管理器關閉、使用右上角位置（暴雪框架會顯示所有增益），或 RealUI 無法讀取你的冷卻管理器版面。如果某個檢視器在編輯模式中沒有設為「總是可見」，它的增益會留在此列中。適用於所有角色。"
L["Auras_HideUndo"] = "恢復顯示"
L["Auras_HideUndoDesc"] = "選擇一個已隱藏的法術，讓它重新顯示在此列中。"
L["Auras_IconSize"] = "圖示大小"
L["Auras_IconSizeDesc"] = "更改大小會重建此列。不需要重新載入。"
L["Auras_LayoutNote"] = "%s版面的設定。另一種版面有自己的設定。"
L["Auras_MaxDuration"] = "隱藏長於"
L["Auras_MaxDurationDesc"] = "單位為秒。0 表示全部顯示。其他任何數值也會隱藏永久光環。"
L["Auras_NoArrangement"] = "此單位沒有光環列排列選項。"
L["Auras_NoRows"] = "已變灰，因為 RealUI 沒有繪製光環列：HuD 單位框架已關閉（「單位框架」頁面）。"
L["Auras_NotEnabled"] = "RealUI_Auras 未啟用。請在插件清單中啟用它，然後重新載入。"
L["Auras_NotLoaded"] = "RealUI_Auras 未載入或未啟用。"
L["Auras_Offset"] = "沿邊緣偏移"
L["Auras_OffsetDesc"] = "在框架上方和下方時向右偏移，在框架旁邊時向上偏移。"
L["Auras_Placement"] = "你的增益和減益"
L["Auras_PlacementAfterCombat"] = "你的增益和減益的顯示位置將在戰鬥結束後變更。"
L["Auras_PlacementCorner"] = "右上角的暴雪框架"
L["Auras_PlacementDesc"] = "玩家框架上方：RealUI 在玩家框架上方繪製你的減益和增益；「玩家」分頁中對應的列開啟時，右上角相應的暴雪框架會變為不可見（那裡的圖示仍會顯示滑鼠提示並回應右鍵點擊）。暴雪框架：由它們在右上角顯示你的光環，「玩家」分頁中的兩列不會繪製。適用於所有角色，立即生效；戰鬥中則在戰鬥結束後生效。"
L["Auras_PlacementHuD"] = "玩家框架上方"
L["Auras_Presets"] = "重新套用冷卻預設組（所有專精）"
L["Auras_PresetsAdded"] = "|cff30d0ffRealUI Auras|r：已新增 %d 個冷卻版面。重新載入後顯示。"
L["Auras_PresetsDesc"] = "為你職業中缺少 RealUI 冷卻管理器版面的每個專精新增該版面，將其設為該專精的使用中版面，並開啟冷卻管理器。仍然存在的名為「RealUI - ...」的版面會保持原樣：要恢復 RealUI 的版本，請先在冷卻管理器中將其刪除。需要重新載入。"
L["Auras_PresetsFailed"] = "[RealUI_Auras] 套用預設組失敗："
L["Auras_PresetsMergeError"] = "|cffff4444[RealUI_Auras]|r 合併所有專精的冷卻版面時發生錯誤：%s"
L["Auras_PresetsNothing"] = "|cff30d0ffRealUI Auras|r：每個專精都已有自己的 RealUI 冷卻版面。"
L["Auras_PresetsPrompt"] = "RealUI 有適合你專精的冷卻版面預設組。現在套用嗎？"
L["Auras_PresetsReload"] = "冷卻版面已套用。現在重新載入介面以啟用它們嗎？"
L["Auras_PresetsReloadLater"] = "稍後"
L["Auras_PresetsReloadNow"] = "重新載入"
L["Auras_PresetsSkip"] = "略過"
L["Auras_PreviewFromLeft"] = "以全滿顯示，從左側開始"
L["Auras_PreviewFromRight"] = "以全滿顯示，從右側開始"
L["Auras_PreviewHung"] = "%s 為空時：\n從該框底部開始"
L["Auras_PreviewUnder"] = "以全滿顯示；%s\n從此列實際頂端開始"
L["Auras_Private"] = "私人光環"
L["Auras_PrivateDesc"] = "在玩家框架下方以一列六個圖示顯示暴雪設為私人的光環（首領機制）。由暴雪繪製，RealUI 只負責放置。兩種顯示位置下均有效。適用於所有角色，立即生效；戰鬥中則在戰鬥結束後生效。"
L["Auras_Reset"] = "重設此列"
L["Auras_ResetConfirm"] = "將「%s」的「%s」列恢復為「%s」版面的預設值？"
L["Auras_ResetDesc"] = "將此框中的所有設定恢復為預設值，包括已隱藏的法術，僅限%s版面。另一種版面和其他列保持不變。"
L["Auras_ResetLocked"] = "重設已變灰：此列在此版面中已是預設值。"
L["Auras_ResetNothing"] = "此列在此版面中已是預設值。"
L["Auras_RowsNotDrawn"] = "你的光環目前由右上角的暴雪增益和減益框架顯示。只有「你的增益和減益」（「所有光環列」分頁）設為「玩家框架上方」時才會繪製這些光環列。"
L["Auras_Sort"] = "排序方式"
L["Auras_SortDesc"] = "剩餘時間：最快結束的光環排在最前，沒有時限的排在最後。\n\n我的優先：先顯示你自己的光環，再顯示其他人的，然後依所選順序排列。"
L["Auras_SortMineName"] = "我的優先，再依名稱"
L["Auras_SortMineTime"] = "我的優先，再依剩餘時間"
L["Auras_SortReverse"] = "反轉順序"
L["Auras_SortReverseDesc"] = "將整個順序反過來：使用「我的優先」排序時，其他人的光環會排在前面，沒有時限的光環排在最前。"
L["Auras_SortTime"] = "剩餘時間"
L["Auras_SpacingDesc"] = "兩個圖示邊框之間的間隔。"
L["Auras_TargetOfTarget"] = "目標的目標"
L["Auras_TextClassic"] = "右上角和底部置中"
L["Auras_TextCorners"] = "在角落（層數左上，計時右下）"
L["Auras_TextPlacement"] = "層數和計時"
L["Auras_TextPlacementDesc"] = "每個光環列的圖示以及圖騰計時器上數字的位置，適用於所有單位分頁和兩種版面。在角落：層數在左上角，計時在右下角，都緊貼角落，露出更多圖示。右上角和底部置中：層數在右上角，計時在底部中間，與早期版本相同。適用於所有角色，立即生效；戰鬥中光環列則在戰鬥結束後生效。"
L["Auras_UnitFramesOff"] = "HuD 單位框架已關閉，因此 RealUI 不繪製光環列。"
L["Auras_WizardDesc"] = "套用 RealUI 為你的專精推薦的冷卻追蹤版面。"
L["Auras_WizardFailed"] = "|cffff4444[RealUI_Auras]|r 套用冷卻預設組失敗：%s"
L["Auras_WizardTitle"] = "冷卻版面"
L["Auras_WrapWidth"] = "換排寬度"
L["Auras_WrapWidthDesc"] = "圖示超出此寬度時另起一排。0 表示依框架寬度換排。"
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
L["CastBars_ShowSwingGCD"] = "顯示共用冷卻標記"
L["CastBars_ShowSwingGCDDesc"] = "攻擊計時條上的白色標記，位於攻擊命中前一個共用冷卻時間處。在標記之前使用的技能，到你攻擊時共用冷卻已經結束。攻擊間隔短於共用冷卻時不顯示標記。下一次攻擊時生效。"
L["CastBars_ShowSwingWindows"] = "顯示自動射擊區間"
L["CastBars_ShowSwingWindowsDesc"] = "遠程攻擊計時條末端的紅色區間：自動射擊發射前的最後半秒。計時條處於該區間時請站著不動，移動會延後射擊。在區間之外可以自由移動。施放瞄準射擊不會延後自動射擊。攻擊間隔不超過半秒時不顯示區間。下一次射擊時生效。"
L["Chat_Blizzard"] = "遊戲內建的聊天設定"
L["Chat_BlizzardNote"] = "RealUI 不會保存這兩項的副本。它們屬於遊戲，只有在你變更時才會改變。"
L["Chat_ChannelNames"] = "頻道名稱"
L["Chat_ChannelNamesDesc"] = "綜合、交易等帶編號的頻道在訊息前的寫法。已經縮短的行會維持簡短。[公會]、[隊伍]和[團隊]維持遊戲原樣。"
L["Chat_ChannelNamesFull"] = "[2. 交易 - 城市]"
L["Chat_ChannelNamesNumber"] = "[2]"
L["Chat_ChannelNamesShort"] = "[2. 交易]"
L["Chat_ClassColors"] = "以職業顏色顯示名字"
L["Chat_ClassColorsAlways"] = "所有聊天"
L["Chat_ClassColorsDesc"] = "依職業為聊天中的玩家名字著色。"
L["Chat_ClassColorsNever"] = "從不"
L["Chat_ClassColorsPerType"] = "依每種聊天類型的設定"
L["Chat_CopyBoxHint"] = "按 Ctrl+C 複製，按 Esc 關閉"
L["Chat_CopyBoxTitle"] = "網址"
L["Chat_FontFaceDesc"] = "|cffffcc00default|r 使用外觀頁面上的聊天字型。"
L["Chat_FontNote"] = "僅用於聊天視窗。大小來自顯示設定和字型縮放，或聊天標籤的選單。"
L["Chat_FontOutline"] = "外框"
L["Chat_FontOutlineDefault"] = "預設"
L["Chat_WebLinks"] = "網頁連結"
L["Chat_WebLinksDesc"] = "點擊聊天中的網址，會出現一個小視窗供你複製。RealUI 從不開啟網址。遊戲保密的訊息（例如首領戰中）裡的網址會維持為純文字。"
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
L["Components_ActionBarsDesc"] = "RealUI 的快捷列系統。停用後只剩下暴雪預設的快捷列。"
L["Components_AurasDesc"] = "在單位框架（玩家、目標、專注目標、目標的目標、首領、競技場）上繪製增益和減益，並套用冷卻管理器預設組。停用後單位框架不再顯示光環；右上角的暴雪框架仍會顯示你自己的光環。"
L["Components_ChatDesc"] = "網頁連結、簡短的頻道名稱以及聊天視窗的字型。聊天複製按鈕屬於 RealUI 本身。"
L["Components_CombatTextDesc"] = "RealUI 的捲動戰鬥文字。停用後不會恢復暴雪的浮動戰鬥文字：它保持「Combat Text」頁面上的設定，預設關閉。"
L["Components_Intro"] = "每個元件都是 RealUI 套件中的一個獨立插件。在此關閉元件，等同於在插件清單中為此角色取消勾選它，重新載入介面後生效。"
L["Components_InventoryDesc"] = "分類背包系統。停用後恢復暴雪的背包。"
L["Components_NameplatesDesc"] = "RealUI 的名條。停用後恢復暴雪的名條。"
L["Components_PageDesc"] = "啟用或停用 RealUI 的選用元件插件。"
L["Components_TooltipsDesc"] = "滑鼠提示的樣式和額外資訊。"
L["Components_TrackerDesc"] = "RealUI 對目標追蹤器的強化。"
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
L["CooldownCount_Expiring"] = "即將結束時間"
L["CooldownCount_ExpiringDesc"] = "冷卻剩餘時間不超過此秒數時，以即將結束的格式顯示。"
L["CooldownCount_MinDuration"] = "最短持續時間"
L["CooldownCount_MinDurationDesc"] = "冷卻時間至少達到此秒數時才顯示文字。"
--[[Translation missing --]]
--[[ L["Currency_Cycle"] = "<Click> Open currency list, <Alt+Click> Cycle displayed currency"--]] 
--[[Translation missing --]]
--[[ L["Currency_EraseData"] = "<Alt+Click> Erase highlighted character data"--]] 
--[[Translation missing --]]
--[[ L["Currency_TotalMoney"] = "Total money on realm: "--]] 
--[[Translation missing --]]
--[[ L["Currency_UpdatedAbbr"] = "Upd."--]] 
L["DisplaySetup"] = "顯示設定"
L["DisplaySetup_Desc"] = "適合你螢幕的預設組：介面縮放、字型縮放和 HDR。"
--[[Translation missing --]]
--[[ L["DoReloadUI"] = "You need to Reload the UI for changes to take effect. Reload Now?"--]] 
L["DragFramesDesc"] = "允許自由移動標準介面視窗。關閉後需要重新載入介面。"
L["EditMode_CharacterCopies"] = "帳號的版面"
L["EditMode_CharacterDefaults"] = "RealUI 的預設版面"
L["EditMode_CharacterPrompt"] = "此角色自己的編輯模式版面應以什麼為起點？\n\n複製帳號版面會讓所有內容留在現在的位置。之後，在編輯模式中的變更只影響此角色。"
L["EditMode_Intro"] = "RealUI 管理暴雪的編輯模式版面，依你的顯示預設組和職責放置系統框架（小地圖、增益、聊天、目標追蹤等）。"
L["EditMode_NotReady"] = "RealUI 的編輯模式版面|cffff4444尚未就緒|r，因此下方兩個選項變灰。請重新載入介面後再試。"
L["EditMode_Page"] = "編輯模式"
L["EditMode_PageDesc"] = "管理 RealUI 與編輯模式版面的整合。"
L["EditMode_PerCharacter"] = "使用角色專用的編輯模式版面"
L["EditMode_PerCharacterDesc"] = "為此角色提供自己的 RealUI 編輯模式版面，而不是整個帳號共用的版面。你可以選擇以帳號版面的副本或 RealUI 的預設版面為起點。\n\n關閉後會刪除此角色的兩個版面，並恢復使用帳號的版面。"
L["EditMode_Reapply"] = "重新套用 RealUI 版面"
L["EditMode_ReapplyDesc"] = "重新啟用與你目前職責對應的 RealUI 編輯模式版面。如果該版面不存在，會先建立它；已存在的則原樣使用。"
L["EditMode_Status"] = "|cff88ccff使用中的版面：|r%s\n|cff88ccff版面類型：|r%s"
L["EditMode_TypeAccount"] = "帳號"
L["EditMode_TypeCharacter"] = "角色"
L["EventNotifier_Calendar"] = "行事曆邀請"
L["EventNotifier_Desc"] = "顯示事件通知（待處理的行事曆活動、稀有怪物出現等）"
L["EventNotifier_EnabledDesc"] = "顯示行事曆邀請、公會活動和小地圖上稀有怪物的通知。在此開啟後，行事曆會在下一次載入畫面之後首次檢查。"
L["EventNotifier_Events"] = "事件"
L["EventNotifier_Guild"] = "公會活動"
L["Extras_InstantLoot"] = "立即拾取"
L["Extras_InstantLootDesc"] = "開啟自動拾取時，立即拾取所有物品，不顯示拾取視窗。\n\n無法拾取的物品（背包已滿、欄位被鎖定）會留在視窗中，並播放提示音。"
L["Extras_LootMissing"] = "「立即拾取」已變灰，因為 RealUI 的拾取模組沒有載入。"
L["FarmList"] = "採集清單"
L["FarmList_Added"] = "%s 已加入採集清單。清單在小地圖的採集模式中顯示。"
L["FarmList_Desc"] = "在採集模式下，於小地圖旁顯示一個小清單：你想要的物品，以及背包中有多少。將物品拖放到清單上即可新增，或輸入 /farmlist。"
L["FarmList_Empty"] = "將物品拖放到此處"
L["FarmList_Hint"] = "將物品拖放到此處，然後輸入想要的數量。對於還沒有的物品，請輸入 /farmlist、物品的連結或 ID，以及數量。只計算背包中的物品，不包括銀行。"
L["FarmList_Removed"] = "%s 已從採集清單中移除。"
L["FarmList_RowHint"] = "左鍵點擊變更數量，右鍵點擊移除。將其他物品拖放到此處即可新增。"
L["FarmList_Unknown"] = "找不到與「%s」相符的物品。請使用它的連結或 ID。"
L["FarmList_Usage"] = "/farmlist <物品連結、ID 或名稱> <數量>。數量為 0 時將物品從清單中移除。"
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
L["FrameMover_Desc"] = "調整不受編輯模式管理的其他介面框架的位置。"
L["FrameMover_DisabledNoMove"] = "|cff888888未開啟此介面框架的移動功能時無法使用。|r"
L["FrameMover_FrameHeader"] = "Frame Mover - 介面框架 - %s"
L["FrameMover_Frames"] = "框架"
L["FrameMover_Help"] = "|cffffcc00框架定位系統|r\n\n|cff88ccff編輯模式|r：魔獸世界內建的版面編輯器，現在管理所有暴雪框架的位置（小地圖、增益、聊天、目標追蹤、耐久度、載具座位等）。請使用編輯模式調整這些框架的位置。\n\n|cff88ccffFrameMover|r：只處理不屬於編輯模式的其他介面框架：區域文字、客服回報狀態和錯誤訊息。"
L["FrameMover_UIFrames"] = "介面框架"
L["General_AccountDefaultUsed"] = "「Use the account default」已變灰，因為正在使用帳號預設值。"
L["General_Anchor"] = "錨點"
L["General_AnchorFrom"] = "自身錨點"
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
L["General_DisabledByModule"] = "|cff888888%s模組未啟用時無法使用。|r"
L["General_Down"] = "下"
--[[Translation missing --]]
--[[ L["General_Enabled"] = "Enabled"--]] 
--[[Translation missing --]]
--[[ L["General_EnabledDesc"] = "Enable/Disable %s"--]] 
L["General_EnabledModuleDesc"] = "啟用/停用%s模組。"
--[[Translation missing --]]
--[[ L["General_InvalidParent"] = "The parent frame set for %s does not exist. Type /realadv and go to %s -> %s to set a new parent."--]] 
L["General_Left"] = "左"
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
L["General_OtherLockedBy"] = "「%s」已變灰，因為「%s」已關閉。"
--[[Translation missing --]]
--[[ L["General_Position"] = "Position"--]] 
--[[Translation missing --]]
--[[ L["General_Positions"] = "Positions"--]] 
L["General_Right"] = "右"
L["General_Size"] = "大小"
--[[Translation missing --]]
--[[ L["General_Tristatefalse"] = "|cffff0000Ignored|r - Single - Multiple"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatenil"] = "Ignored - Single - |cff00ff00Multiple|r"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatetrue"] = "Ignored - |cff00ff00Single|r - Multiple"--]] 
L["General_Up"] = "上"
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
L["Hearthstone"] = "爐石"
L["Hearthstone_AstralRecall"] = "星界召回（薩滿）"
L["Hearthstone_BrewfestReveler"] = "啤酒節狂歡者的爐石"
L["Hearthstone_BrokerMatrix"] = "仲介者傳送矩陣"
L["Hearthstone_Cosmic"] = "宇宙爐石"
L["Hearthstone_CypherOfRelocation"] = "重置密文"
L["Hearthstone_Dalaran"] = "達拉然爐石"
L["Hearthstone_DarkPortal"] = "黑暗之門"
L["Hearthstone_DeepdwellerEarthen"] = "深居者的土靈爐石"
L["Hearthstone_Dominated"] = "受統御的爐石"
L["Hearthstone_Enlightened"] = "受啟迪者爐石"
L["Hearthstone_EternalTraveler"] = "永恆旅人的爐石"
L["Hearthstone_EtherealPortal"] = "以太傳送門"
L["Hearthstone_FireEater"] = "吞火者的爐石"
L["Hearthstone_Flame"] = "烈焰爐石"
L["Hearthstone_FlightMasterWhistle"] = "飛行管理員的哨子"
L["Hearthstone_Garrison"] = "要塞爐石"
L["Hearthstone_GreatfatherWinter"] = "冬天爺爺的爐石"
L["Hearthstone_HeadlessHorseman"] = "無頭騎士的爐石"
L["Hearthstone_Holographic"] = "全像數位化爐石"
L["Hearthstone_InnkeepersDaughter"] = "旅店老闆的女兒"
L["Hearthstone_Kyrian"] = "琪瑞安爐石"
L["Hearthstone_LunarElder"] = "新年長者的爐石"
L["Hearthstone_Necrolord"] = "死靈領主爐石"
L["Hearthstone_NightFae"] = "暗夜妖精爐石"
L["Hearthstone_NobleGardener"] = "貴族園丁的爐石"
L["Hearthstone_NotoriousThread"] = "惡名絲線的爐石"
L["Hearthstone_OhnirWindsage"] = "雍伊爾風賢者的爐石"
L["Hearthstone_PathOfTheNaaru"] = "那魯之路"
L["Hearthstone_Peddlefeet"] = "皮德菲特的可愛爐石"
L["Hearthstone_Primary"] = "主要爐石"
L["Hearthstone_PrimaryDesc"] = "選擇左鍵點擊時使用的爐石"
L["Hearthstone_Secondary"] = "次要爐石"
L["Hearthstone_SecondaryDesc"] = "選擇右鍵點擊時使用的爐石"
L["Hearthstone_Settings"] = "爐石設定"
L["Hearthstone_StoneOfTheHearth"] = "爐之石"
L["Hearthstone_Timewalker"] = "時光行者的爐石"
L["Hearthstone_TownPortal"] = "城鎮傳送之書"
L["Hearthstone_Venthyr"] = "汎希爾罪孽石"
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
L["Infobar_Blocks"] = "區塊"
L["Infobar_BlocksOther"] = "第三方區塊"
L["Infobar_BlocksRealUI"] = "RealUI 區塊"
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_DisabledNoBlock"] = "|cff888888此區塊未啟用時無法使用。|r"
L["Infobar_DisabledNoProgress"] = "|cff888888進度區塊未啟用時無法使用。|r"
L["Infobar_FontDesc"] = "Infobar 文字使用的字型。\n\n|cffffcc00default|r 跟隨「外觀」頁面的聊天字型，這是原始設定。"
L["Infobar_FontSizeDesc"] = "文字大小，單位為點。\n\n|cffffcc000|r 表示與聊天字型一致，它跟隨你的聊天設定和「外觀」頁面的「字型縮放」。大小以 Infobar 的高度為上限，以免文字被裁切。"
L["Infobar_Lock"] = "鎖定 Infobar"
L["Infobar_LockDesc"] = "取消勾選即可用滑鼠移動 Infobar 上的區塊。不會儲存：重新載入後會再次鎖定。"
L["Infobar_NoProgress"] = "下方的進度區塊關閉時，兩個狀態條開關會變灰。"
L["Infobar_PageDesc"] = "資訊/按鈕顯示。"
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
L["Inventory_DisabledNoFilter"] = "|cff888888此過濾器未啟用時無法使用。|r"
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
L["Minimap_AutoHide"] = "自動隱藏/顯示"
L["Minimap_AutoHideArenas"] = "競技場"
L["Minimap_AutoHideIn"] = "在以下場合隱藏.."
L["Minimap_Clickthrough"] = "滑鼠穿透"
L["Minimap_ClickthroughDesc"] = "在採集模式下，讓滑鼠點擊穿透小地圖（小地圖不回應滑鼠點擊）。"
L["Minimap_Desc"] = "功能更強的簡約小地圖。"
L["Minimap_DisabledNoAutoHide"] = "|cff888888「自動隱藏/顯示」未開啟時無法使用。|r"
L["Minimap_DisabledNoPOI"] = "|cff888888興趣點顯示未開啟時無法使用。|r"
L["Minimap_FarmMode"] = "採集模式"
L["Minimap_GapDesc"] = "各個資訊元件之間的間隔。"
L["Minimap_Gatherer"] = "Gatherer 切換"
L["Minimap_GathererDesc"] = "如果安裝了 Gatherer，MinimapAdv 會在非採集模式下自動關閉 Gatherer 的小地圖圖示和 HUD，並在採集模式下開啟它們。\n\n|cff888888未安裝 Gatherer 時無法使用。|r"
L["Minimap_GathererMissing"] = "「Gatherer 切換」已變灰，因為沒有安裝 Gatherer 插件。"
L["Minimap_HideAddonBox"] = "隱藏插件按鈕"
L["Minimap_HideAddonBoxDesc"] = "Infobar 的插件區塊開啟時，隱藏小地圖的插件按鈕。取消勾選可同時顯示兩者。"
L["Minimap_HideButtons"] = "隱藏小地圖按鈕"
L["Minimap_HideButtonsDesc"] = "將附著在小地圖上的按鈕移到小地圖下方，滑鼠移過時顯示。"
L["Minimap_HideDiel"] = "隱藏晝夜標誌"
L["Minimap_HideDielDesc"] = "Infobar 的時鐘以圖示顯示晝夜時，隱藏小地圖的晝夜標誌。取消勾選可同時顯示兩者。"
L["Minimap_HidePOI"] = "隱藏興趣點圖示"
L["Minimap_Information"] = "資訊"
L["Minimap_Location"] = "地點名稱"
L["Minimap_LocationDesc"] = "在小地圖下方顯示你目前所在地點的名稱。"
L["Minimap_MoveToEditMode"] = "由編輯模式放置小地圖"
L["Minimap_PlacedByEditMode"] = "小地圖的位置和大小由編輯模式決定。開啟編輯模式，點擊小地圖框，拖曳它並設定其大小。位置和大小屬於使用中的編輯模式版面，因此非 RealUI 的版面會依自己的方式放置小地圖。"
L["Minimap_PlacedByRealUI"] = "RealUI 依下方的選項放置小地圖。也可以交給編輯模式：此後由它決定小地圖的位置和大小，這些選項會消失。"
L["Minimap_POI"] = "興趣點"
L["Minimap_POIEnabledDesc"] = "開啟/關閉在小地圖上顯示興趣點圖示。"
L["Minimap_POIFade"] = "邊緣淡化"
L["Minimap_POIFadeDesc"] = "圖示超出小地圖邊緣時淡化顯示。"
L["Minimap_POIGeneral"] = "一般設定"
L["Minimap_POIIcons"] = "圖示設定"
L["Minimap_POIWatched"] = "僅追蹤的任務"
L["Minimap_POIWatchedDesc"] = "僅為已追蹤的任務顯示興趣點圖示。"
L["Minimap_PositionScope"] = "位置儲存範圍"
L["Minimap_PositionScopeDesc"] = "「依角色」為每個角色分別儲存位置。「所有角色」則在整個帳號中共用一個位置。"
L["Minimap_QueueEye"] = "佇列之眼"
L["Minimap_QueueEyeBlizzard"] = "暴雪（編輯模式）"
L["Minimap_QueueEyeCorner"] = "小地圖角落"
L["Minimap_QueueEyeDesc"] = "隊伍搜尋器眼睛圖示的位置。小地圖角落：停靠在小地圖的內側角落。暴雪：遊戲內建的位置，可以在編輯模式中移動。"
L["Minimap_ScopeAll"] = "所有角色"
L["Minimap_ScopeCharacter"] = "依角色"
L["Minimap_ShowTracking"] = "在採集模式下顯示追蹤按鈕"
L["Minimap_SizeDesc"] = "注意：角色移動後，小地圖才會重新整理以符合新的大小。"
L["MirrorBar"] = "計時條"
L["MirrorBar_Desc"] = "顯示呼吸、疲勞和假死。"
L["MirrorBar_EnabledDesc"] = "用 RealUI 的計時條取代暴雪的呼吸、疲勞和假死計時條。關閉後需要重新載入介面，暴雪的計時條才會恢復。"
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "調整角色周圍法術警示的大小。"
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Overview_AddonControlDesc"] = "RealUI 可以為哪些其他插件提供設定檔，以及用於重設它們的按鈕。"
L["Overview_Intro"] = "RealUI 的每項設定在左側清單中都有對應的頁面。角色周圍相關的頁面在 |cff88ccff/realui|r 從螢幕頂端滑出的設定列上也有按鈕。|cff88ccff/realadv|r 開啟此頁面。"
L["Overview_MovedWithMouse"] = "|cffffcc00用滑鼠移動，不在此處設定|r\n\nInfobar 解鎖時的區塊、可拖曳的背包、可拖曳的暴雪視窗，以及用滑鼠右鍵拖曳的任務物品按鈕。"
L["Overview_PageActionBars"] = "快捷列及其堆疊方式"
L["Overview_PageAppearance"] = "顏色、字型、介面縮放和視窗美化"
L["Overview_PageAuras"] = "單位框架上的增益和減益；冷卻管理器"
L["Overview_PageCastBars"] = "你的施法條，以及目標和專注目標的施法條"
L["Overview_PageChat"] = "網頁連結、頻道名稱、聊天字型、時間戳記和職業顏色"
L["Overview_PageClassResource"] = "連擊點數、符文和其他職業資源"
L["Overview_PageCombatText"] = "捲動的傷害和治療數字"
L["Overview_PageComponents"] = "開啟或關閉 RealUI 自己的插件"
L["Overview_PageExtras"] = "冷卻數字、事件通知、呼吸條和特殊能量條、螢幕保護、立即拾取"
L["Overview_PageFrames"] = "編輯模式版面、拖曳視窗、區域文字和錯誤訊息"
L["Overview_PageHuD"] = "角色周圍內容的版面、大小和位置；法術警示"
L["Overview_PageInfobar"] = "顯示時鐘、耐久度、貨幣和其他區塊的資訊列"
L["Overview_PageInventory"] = "背包、銀行及其過濾器"
L["Overview_PageMinimap"] = "小地圖及其周圍的內容"
L["Overview_PageNameplates"] = "遊戲世界中敵人和友方頭頂的血條"
L["Overview_PageProfiles"] = "哪些設定屬於哪個專精；匯出和匯入"
L["Overview_PageSystems"] = "模組狀態、效能和診斷"
L["Overview_PageTooltips"] = "滑鼠提示顯示什麼、在哪裡開啟"
L["Overview_PageTracker"] = "任務追蹤器淡出、任務數量和任務物品按鈕"
L["Overview_PageUnitFrames"] = "玩家、目標、專注目標、隊伍、團隊、首領和競技場框架"
L["Overview_Scope"] = "|cffffcc00設定為誰儲存|r\n\n|cff88ccff依版面|r：DPS/Tank 和 Healing 版面各自儲存，適用於使用該版面的所有角色。版面由你的專精決定。HuD、單位框架、Cast Bars、快捷列、「光環」頁面的各列、Infobar、小地圖、Frame Mover 以及「附加功能」的大部分內容都是如此。在一種版面中關閉的模組，在另一種版面中仍然開啟。\n|cff88ccff依職業|r：Class Resource。\n|cff88ccff依角色|r：元件、目標追蹤、編輯模式版面、使用中的版面，以及背包的位置。小地圖的位置依角色儲存或由所有角色共用，可在其頁面上選擇。\n|cff88ccff所有角色|r：名條、Tooltips、Combat Text、Inventory、Link Layouts、拖曳視窗、立即拾取，以及外觀（除非你在「設定檔」頁面將其設定檔與版面連結）。"
L["Overview_WhatIsWhere"] = "|cffffcc00各頁面內容|r"
L["Pages_AroundCharacter"] = "角色周圍"
L["Pages_Auras"] = "光環"
L["Pages_AurasOff"] = "螢幕右上角的暴雪增益和減益框架顯示你自己的效果。目標、專注目標、目標的目標、首領和競技場框架不顯示光環。"
L["Pages_BuildError"] = "由於 %s 發生錯誤，無法產生此頁面。"
L["Pages_Components"] = "元件"
L["Pages_Extras"] = "附加功能"
L["Pages_Frames"] = "框架與位置"
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "名條"
L["Pages_NotInstalled"] = "%s 未安裝。"
L["Pages_Off"] = "%s 已關閉。請在「元件」頁面或插件清單中開啟它，然後重新載入。"
L["Pages_OffCharacter"] = "%s 在此角色上已關閉。請在「元件」頁面中開啟它，然後重新載入。"
L["Pages_OpenComponents"] = "開啟「元件」"
L["Pages_Overview"] = "總覽"
L["Pages_Profiles"] = "設定檔"
L["Pages_RealUI"] = "RealUI 本身"
L["Pages_RestOfScreen"] = "螢幕其他部分"
L["Pages_StandingDown"] = "%s 處於待命狀態，因為另一個插件在做它的工作。要使用它，請在插件清單中關閉那個插件並重新載入。"
L["Pages_Systems"] = "系統"
L["Pages_Tracker"] = "目標追蹤"
--[[Translation missing --]]
--[[ L["Patch_DoApply"] = "A patch has been applied, the UI must be reloaded for the changes to take affect."--]] 
--[[Translation missing --]]
--[[ L["Patch_MiniPatch"] = "RealUI Mini Patch"--]] 
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_BarsScope"] = "快捷列設定檔範圍"
L["Profiles_BarsScopeDesc"] = "|cff88ccff快捷列設定檔範圍|r\n\nRealUI_ActionBars 在 RealUI_ActionBarsDB 中儲存自己的設定檔。連結此範圍後，每次連動切換時，快捷列設定檔都會與 Core 和 Skins 範圍一起切換。\n\n點擊下方按鈕開啟快捷列設定，可單獨設定各個快捷列。"
L["Profiles_BarsScopeWarning"] = "|cffff8800設定檔由 RealUI 的統一設定檔頁面管理。請不要在此建立或切換設定檔 — 請使用統一設定檔頁面（左側清單中的「設定檔」）。|r"
L["Profiles_Coordinated"] = "連動切換設定檔"
L["Profiles_CoordinatedDesc"] = "|cffffcc00切換所有已連結的範圍|r\n選擇一個設定檔並點擊「全部切換」，即可一次變更 Core、Skins 和快捷列設定檔。只有開啟了連結開關的範圍才會參與。"
L["Profiles_CoreScope"] = "Core 設定檔範圍"
L["Profiles_CoreScopeDesc"] = "|cff88ccffCore 設定檔範圍|r\n\n控制 RealUI 的主要 AceDB 設定檔（RealUI_ConfigDB）。其中包括 Infobar 設定、FrameMover 位置、模組開關、HuD 設定以及所有其他核心設定。\n\n透過 LibDualSpec，可以在你更換專精時自動切換設定檔。"
L["Profiles_Create"] = "建立新設定檔"
L["Profiles_CreateDesc"] = "輸入名稱並按 Enter，在所有已連結的範圍中建立新設定檔。"
L["Profiles_Delete"] = "刪除設定檔"
L["Profiles_DeleteConfirm"] = "確定要在所有範圍中刪除此設定檔嗎？"
L["Profiles_Deleted"] = "|cff00ff00RealUI Profiles：|r已刪除設定檔「%s」%s。"
L["Profiles_DeleteDesc"] = "選擇要刪除的設定檔。它會從所有包含它的範圍（Core、快捷列和 Skins）中刪除。內建的 RealUI 和 RealUI-Healing 設定檔無法刪除，在任何範圍中使用中的設定檔也無法刪除。"
L["Profiles_ExportAll"] = "匯出所有已連結的設定檔"
L["Profiles_ExportAllDesc"] = "將所有已連結範圍的設定檔匯出為一個合併的文字字串。"
L["Profiles_ExportBars"] = "匯出快捷列"
L["Profiles_ExportBarsDesc"] = "將使用中的快捷列設定檔匯出為可複製的文字字串。"
L["Profiles_ExportCore"] = "匯出 Core"
L["Profiles_ExportCoreDesc"] = "將使用中的 Core 設定檔匯出為可複製的文字字串。"
L["Profiles_ExportFailed"] = "匯出失敗：%s"
L["Profiles_ExportImport"] = "匯出/匯入"
L["Profiles_ExportImportDesc"] = "|cffffcc00匯出和匯入設定檔|r\n\n將你的設定檔資料匯出為可分享的文字字串，或匯入其他使用者的設定檔。匯出字串使用 AceSerializer-3.0 和 base64 編碼，可以放心貼到聊天、論壇或 Discord 中。"
L["Profiles_ExportSkins"] = "匯出 Skins"
L["Profiles_ExportSkinsDesc"] = "將使用中的 Skins 設定檔匯出為可複製的文字字串。"
L["Profiles_ExportString"] = "匯出字串"
L["Profiles_ExportStringDesc"] = "複製此字串即可分享你的設定檔。點擊上方的匯出按鈕產生。"
L["Profiles_Import"] = "匯入"
L["Profiles_ImportDesc"] = "驗證貼上的匯出字串，並將其匯入目前的設定檔。\n先貼上字串並點擊文字方塊以外的地方，然後點擊「匯入」。"
L["Profiles_ImportDone"] = "|cff00ff00RealUI Profiles：|r匯入成功。已匯入的範圍：%s"
L["Profiles_ImportEmpty"] = "|cffff4444RealUI Profiles：|r沒有提供匯入字串。請貼上字串，點擊文字方塊以外的地方，然後點擊「匯入」。"
L["Profiles_ImportError"] = "|cffff4444RealUI Profiles：|r匯入發生錯誤：%s"
L["Profiles_ImportFailed"] = "|cffff4444RealUI Profiles：|r匯入失敗：%s"
L["Profiles_ImportString"] = "匯入字串"
L["Profiles_ImportStringDesc"] = "在此貼上 RealUI 匯出字串，然後點擊「匯入」套用它。"
L["Profiles_LinkActionBars"] = "連結快捷列範圍"
L["Profiles_LinkActionBarsDesc"] = "開啟後，連動切換時快捷列設定檔（RealUI_ActionBars）會與 Core 設定檔一起切換。\n\n預設：開啟（快捷列通常隨專精變化）。"
L["Profiles_LinkSkins"] = "連結 Skins 範圍"
L["Profiles_LinkSkinsDesc"] = "開啟後，連動切換時 Skins 設定檔會與 Core 設定檔一起切換。\n\n預設：關閉（各專精通常共用同一外觀）。"
L["Profiles_NothingToDelete"] = "「刪除設定檔」已變灰，因為沒有可刪除的設定檔：RealUI、RealUI-Healing 和使用中的設定檔一律保留。"
L["Profiles_OpenBars"] = "開啟快捷列設定"
L["Profiles_OpenBarsDesc"] = "開啟 RealUI ActionBars 的設定。"
L["Profiles_Profile"] = "設定檔"
L["Profiles_ProfileDesc"] = "為所有已連結的範圍選擇目標設定檔。"
L["Profiles_ScopeLinks"] = "範圍連結開關"
L["Profiles_ScopeLinksDesc"] = "決定哪些設定檔範圍參與連動切換以及由 DualSpec 觸發的切換。"
L["Profiles_SkinsScope"] = "Skins 設定檔範圍"
L["Profiles_SkinsScopeDesc"] = "|cff88ccffSkins 設定檔範圍|r\n\n控制儲存在 RealUI_SkinsDB 中的外觀設定：框架顏色、按鈕顏色、字型、介面縮放和插件外觀開關。\n\nSkins 設定檔通常由各專精共用，因為外觀偏好很少隨專精改變。"
L["Profiles_SkinsScopeMissing"] = "|cff88ccffSkins 設定檔範圍|r\n\nRealUI_Skins 目前未載入，無法管理 Skins 設定檔。"
L["Profiles_SpecMapping"] = "DualSpec 對應"
L["Profiles_SpecMappingAssign"] = "為%s（%s）指定一個 Core 設定檔。"
L["Profiles_SpecMappingDesc"] = "|cffffcc00專精 → 設定檔對應|r\n\n為你的每個專精指定一個 Core 設定檔。更換專精時，RealUI 會切換到指定的設定檔。"
L["Profiles_SwitchAll"] = "全部切換"
L["Profiles_SwitchAllDesc"] = "將所有已連結的範圍切換到所選設定檔。"
L["Queue"] = "佇列"
L["Queue_InQueue"] = "佇列中"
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
L["Repair_AskAbove"] = "超過時詢問（金幣）"
L["Repair_AskAboveDesc"] = "修理費用超過此金幣數時，先詢問再修理。0 表示不會因金額大小而詢問；看起來異常的費用一律會詢問。"
L["Repair_Automatic"] = "自動修理"
L["Repair_AutomaticDesc"] = "與提供修理的商人對話時，修理你的所有裝備。"
L["Repair_GuildFunds"] = "使用公會資金"
L["Repair_GuildFundsDesc"] = "公會給你的額度足以支付費用時，使用公會銀行修理；否則使用你自己的金錢。"
L["Repair_Header"] = "自動修理"
L["Repair_MammothAlliance"] = "旅行者的凍原猛瑪象（聯盟）"
L["Repair_MammothHorde"] = "旅行者的凍原猛瑪象（部落）"
L["Repair_Mount"] = "修理坐騎"
L["Repair_MountDesc"] = "選擇右鍵點擊耐久度區塊時召喚的修理坐騎"
L["Repair_Settings"] = "耐久度設定"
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
L["Scope_AccountWide"] = "帳號通用。"
L["Scope_Appearance"] = "使用中的 Skins 設定檔。所有角色共用一個，除非你在「設定檔」頁面將它與版面連結。儲存在別處的選項會另行說明。"
L["Scope_Auras"] = "此帳號的所有角色。每個單位分頁中的光環列依 DPS/Tank 和 Healing 版面分別儲存。"
L["Scope_Character"] = "此角色。"
L["Scope_Class"] = "你的所有該職業角色，兩種版面通用。「Enabled」僅為%s版面儲存。"
L["Scope_ControlAccount"] = "為所有角色儲存。"
L["Scope_ControlCharacter"] = "僅為此角色儲存。"
L["Scope_ControlMinimap"] = "依上方「位置儲存範圍」的選擇儲存。"
L["Scope_ControlPerLayout"] = "依版面分別儲存。"
L["Scope_Extras"] = "%s版面，適用於使用它的每個角色。另一種版面有自己的設定。標有「帳號通用」的開關為所有角色儲存。"
L["Scope_Frames"] = "Frame Mover：%s版面，適用於使用它的每個角色。編輯模式：此角色。Draggable Frames：所有角色。"
L["Scope_HuD"] = "%s版面，適用於使用它的每個角色。另一種版面有自己的設定。版面和兩個編輯模式版面為此角色儲存，「Link Layouts」為所有角色儲存。"
L["Scope_Inventory"] = "此帳號的所有角色，兩種版面通用。背包拖曳後的位置為此角色儲存。"
L["Scope_Layout"] = "%s版面，適用於使用它的每個角色。另一種版面有自己的設定。"
L["Scope_LayoutMixed"] = "%s版面，適用於使用它的每個角色。另一種版面有自己的設定。儲存在別處的選項會另行說明。"
L["Scope_Minimap"] = "%s版面，適用於使用它的每個角色。另一種版面有自己的設定。小地圖的位置另行儲存：見「Position」分頁。"
L["Scope_Overview"] = "此頁沒有內容。其他每個頁面都以這樣一行開頭；各說法的含義見下文。"
L["Scope_Profiles"] = "設定檔由所有角色共用。每個專精使用哪個設定檔以及連結開關，為此角色儲存。"
L["Scope_SavedFor"] = "|cffffcc00儲存範圍：|r%s"
L["Scope_Systems"] = "模組開關和效能監視：%s版面，適用於使用它的每個角色。GC 模式：隨 Skins 設定檔儲存，適用於所有角色，除非它與版面連結。"
L["ScreenSaver"] = "螢幕保護"
L["ScreenSaver_CombatWarning"] = "戰鬥警告"
L["ScreenSaver_CombatWarningDesc"] = "暫離時進入戰鬥，播放警告音效。"
L["ScreenSaver_Desc"] = "你處於暫離狀態時使螢幕變暗。"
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
L["Systems_Actions"] = "操作"
L["Systems_Compatibility"] = "相容性"
L["Systems_CompatibilityCheck"] = "相容性檢查"
L["Systems_CompatibilityManager"] = "相容性管理"
L["Systems_CompatibilityNone"] = "未發現相容性問題"
L["Systems_CompatibilityRun"] = "檢查相容性"
L["Systems_Deployment"] = "部署"
L["Systems_DeploymentValidator"] = "部署驗證"
L["Systems_Desc"] = "設定 RealUI 的進階系統，包括模組、效能監視、設定檔和版面。"
L["Systems_DisplayCurrent"] = "目前顯示"
L["Systems_DisplayNone"] = "螢幕：%dx%d\n未設定顯示預設組"
L["Systems_DisplayOpen"] = "開啟顯示設定"
L["Systems_DisplayOpenDesc"] = "開啟顯示預設組選擇視窗，變更解析度、縮放和 HDR 設定"
L["Systems_DisplayText"] = "螢幕：%dx%d\n預設組：%s\n色彩模式：%s\n縮放：%.2g  |  字型：%.2g"
L["Systems_GCCombat"] = "戰鬥暫停 — 戰鬥中停用 GC，戰鬥後進行清理。記憶體用量高時有風險"
L["Systems_GCDefault"] = "預設 — 標準的 Lua GC 行為，偶爾可能造成較長的停頓"
L["Systems_GCDesc"] = "控制 Lua 垃圾回收器的執行方式。它會影響記憶體清理造成的微卡頓。變更立即生效，並在下次登入後保留。"
L["Systems_GCHeader"] = "垃圾回收調校"
L["Systems_GCMemory"] = "目前插件記憶體：%.1f MB"
L["Systems_GCMode"] = "GC 模式"
L["Systems_GCModeDesc"] = "平滑：更小、更頻繁的 GC 過程（最適合大多數使用者）。\n預設：標準的 Lua 行為，記憶體用量高時可能造成 30-80ms 的停頓。\n戰鬥暫停：戰鬥中完全停止 GC — 戰鬥中沒有 GC 卡頓，但記憶體會不受限制地增長。插件記憶體超過 500MB 時請謹慎使用。"
L["Systems_GCNote"] = "|cffffcc00注意：|r如果使用很多插件（500MB 以上），建議選擇「平滑」。「戰鬥暫停」會在戰鬥結束時一次回收所有累積的垃圾，可能造成明顯卡頓。"
L["Systems_GCShared"] = "|cffffcc00共用設定：|r此 GC 模式儲存在共用設定（AuroraConfig.gcMode）中。如果以後改為單獨使用 Aurora，此設定會自動沿用。"
L["Systems_GCSmooth"] = "平滑（推薦） — 頻繁的小型 GC 過程，減少嚴重卡頓"
L["Systems_GCTuning"] = "GC 調校"
L["Systems_Header"] = "進階系統設定"
L["Systems_LayoutCurrent"] = "目前版面"
L["Systems_LayoutDPSTank"] = "DPS/Tank 版面"
L["Systems_LayoutHealing"] = "Healing 版面"
L["Systems_LayoutManager"] = "版面管理"
L["Systems_LayoutSwitch"] = "切換版面"
L["Systems_LayoutText"] = "版面：%d - %s"
L["Systems_LayoutToggle"] = "切換到另一版面"
L["Systems_ModuleActionBars"] = "快捷列版面"
L["Systems_ModuleCooldownCount"] = "冷卻計數"
L["Systems_ModuleCounts"] = "已初始化：%s\n模組總數：%d\n已啟用：%d\n已停用：%d"
L["Systems_ModuleEventNotifier"] = "事件通知"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleFramework"] = "模組架構"
L["Systems_ModuleList"] = "已註冊的模組"
L["Systems_ModuleLoot"] = "拾取視窗"
L["Systems_ModuleOff"] = "%s：關閉。請在 %s 變更。"
L["Systems_ModuleOn"] = "%s：開啟。請在 %s 變更。"
L["Systems_ModuleSpellAlerts"] = "法術警示"
L["Systems_ModuleState"] = "類型：%s\n狀態：%s"
L["Systems_ModuleWorldMarker"] = "世界標記按鈕"
L["Systems_OpenPage"] = "開啟其頁面"
L["Systems_PerformanceMonitor"] = "效能監視"
L["Systems_Profiles"] = "設定檔系統"
L["Systems_ProfilesMoved"] = "|cffffcc00設定檔管理已移走|r\n\n所有設定檔管理現在都由統一設定檔頁面處理。\n\n開啟 |cff88ccff設定檔|r 頁面，可管理 Core、Skins 和快捷列設定檔、DualSpec 對應、範圍連結開關以及匯出/匯入。"
L["Systems_Statistics"] = "目前統計"
L["Systems_StatisticsNone"] = "沒有可用的效能資料"
L["Systems_StatisticsText"] = "記憶體：%.2f MB（峰值：%.2f MB）\nCPU：%.2f ms（峰值：%.2f ms）\n畫面更新率：%.1f FPS（最低：%.1f FPS）"
L["Systems_Validation"] = "驗證狀態"
L["Systems_ValidationFailed"] = "驗證失敗："
L["Systems_ValidationPassed"] = "驗證通過！"
L["Systems_ValidationRun"] = "執行驗證"
L["Systems_ValidationText"] = "已驗證：%s\n已通過：%s\n錯誤：%d\n警告：%d"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorAnchor"] = "錨定到滑鼠游標"
L["Tooltips_CursorAnchorDesc"] = "預設滑鼠提示跟隨滑鼠游標：遊戲世界中的單位和物體、單位框架以及快捷列按鈕（僅當遊戲的 UberTooltips 設定開啟時；該設定預設為開啟）。自行定位的滑鼠提示，例如地圖標記和背包物品的提示，保持原位。\n\n|cff888888關閉時保持預設的滑鼠提示位置，由編輯模式的「HUD提示」決定。|r"
L["Tooltips_CursorOff"] = "「錨定到滑鼠游標」關閉時，「方向」和偏移會變灰。"
L["Tooltips_CursorSide"] = "方向"
L["Tooltips_CursorSideDesc"] = "滑鼠提示在游標的哪一側開啟。"
L["Tooltips_CursorXDesc"] = "相對於滑鼠游標的水平偏移。"
L["Tooltips_CursorYDesc"] = "相對於滑鼠游標的垂直偏移。"
L["Tooltips_EnemyForces"] = "敵方部隊"
--[[Translation missing --]]
--[[ L["Tooltips_ShowIDs"] = "Show object IDs"--]] 
L["Tooltips_ShowIDsDesc"] = "物品、法術、光環和生物的 ID，以及地圖、任務日誌和目標追蹤器中任務的 ID。遊戲隱藏 ID 時不顯示。"
--[[Translation missing --]]
--[[ L["Tooltips_ShowRealm"] = "Show realm names"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_ShowTitles"] = "Show player titles"--]] 
L["Tracker_BossFade"] = "首領戰中淡出"
L["Tracker_BossFadeDesc"] = "從開怪到首領戰結束，追蹤器一直淡出，適用於任何副本和野外。傳奇鑰石地城中不會淡出，因為追蹤器顯示計時器。"
L["Tracker_CombatFade"] = "進出戰鬥時淡入淡出"
L["Tracker_CombatFadeDesc"] = "依戰鬥、目標和生命值狀態，讓追蹤器使用下方的不透明度。"
L["Tracker_Conflict"] = "|cffff6600RealUI Tracker：|r已停用 — 與 %s 衝突。要使用 RealUI Tracker，請解除安裝它。"
L["Tracker_Context"] = "場合"
L["Tracker_Desc"] = "讓暴雪的目標追蹤器在戰鬥、首領戰和所選副本類型中淡出，新增任務物品按鈕，並顯示任務數量、任務日誌容量以及可回報的任務。\n\n在別處設定：追蹤器的位置和高度在暴雪的編輯模式中，外觀由「外觀」頁面的「美化目標追蹤器」決定，物品按鈕的按鍵在「快捷鍵 > 插件 > RealUI Tracker」中。"
L["Tracker_Display"] = "顯示"
L["Tracker_FadeFriendly"] = "友方目標"
L["Tracker_FadeHostile"] = "敵方目標"
L["Tracker_FadeHurt"] = "受傷/能量不足"
L["Tracker_Hide"] = "在副本中隱藏"
L["Tracker_HideDesc"] = "在下方所選的副本類型中自動隱藏追蹤器。"
L["Tracker_HideIn"] = "在以下副本中隱藏追蹤器："
L["Tracker_HideNote"] = "在這些副本類型中追蹤器會完全淡出，離開後恢復。它所在的位置仍可點擊，包括任務物品按鈕。"
L["Tracker_ItemButton"] = "物品按鈕"
L["Tracker_ItemButtonBinding"] = "使用最近的任務物品"
L["Tracker_ItemButtonDrag"] = "右鍵拖曳可移動"
L["Tracker_ItemButtonNote"] = "左鍵點擊或使用按鍵即可使用物品。右鍵拖曳可移動按鈕。按鍵在「快捷鍵 > 插件 > RealUI Tracker」中設定。戰鬥中所做的變更在戰鬥結束後生效。"
L["Tracker_ItemButtonResetDesc"] = "將按鈕放回預設位置。"
L["Tracker_ItemButtonShow"] = "顯示任務物品按鈕"
L["Tracker_ItemButtonShowDesc"] = "為最近任務的可用物品顯示一個按鈕；如果重點追蹤的任務有可用物品，則優先顯示它。"
L["Tracker_Mouseover"] = "滑鼠移過顯現"
L["Tracker_MouseoverOpacity"] = "淡出時的不透明度"
L["Tracker_MouseoverReveal"] = "滑鼠移過時顯現"
L["Tracker_MouseoverRevealDesc"] = "非戰鬥時讓追蹤器保持淡出，直到滑鼠移到它上面。"
L["Tracker_QuestCapacity"] = "任務日誌容量"
L["Tracker_QuestCapacityDesc"] = "在追蹤器頂端標題中顯示任務日誌已用多少，例如 12/35。距上限三個以內為橙色，已滿為紅色。"
L["Tracker_QuestCount"] = "任務數量"
L["Tracker_QuestCountDesc"] = "在每個模組標題中顯示已追蹤項目的數量。"
L["Tracker_QuestNumber"] = "任務 %d"
L["Tracker_TurnInColor"] = "可回報顏色"
L["Tracker_TurnInColorDesc"] = "以綠色顯示可回報任務的標題。"
L["Tracker_Wowhead"] = "Wowhead 連結"
L["Tracker_WowheadDesc"] = "在追蹤器和任務日誌的任務右鍵選單中新增「Wowhead 連結」。"
L["Tracker_WowheadHint"] = "Ctrl+C 複製，Esc 關閉"
L["Tracker_WowheadMenu"] = "Wowhead 連結"
L["Tutorial_Components"] = "模組化元件"
L["Tutorial_ComponentsText"] = "RealUI 由多個獨立插件組成：快捷列、名條、背包、滑鼠提示、任務追蹤等。\n\n• 在 |cffffcc00/realadv|r > 元件 中可以逐一開啟或關閉。\n• 如果想用其他插件實現同樣的功能，請關閉對應的元件。\n• 在那裡的變更需要重新載入介面。"
L["Tutorial_Finish"] = "教學完成！"
L["Tutorial_FinishText"] = "可以先試試這些：\n\n• 在 |cffffcc00/realui|r 設定列上勾選「%s」，即可拖曳 HuD 的框架。完成後取消勾選。\n• |cffffcc00/rab bind|r：將滑鼠指向快捷列按鈕並按下一個鍵，即可綁定。\n• |cffffcc00/realui display|r：適合你螢幕的介面縮放和文字大小。\n\n|cffffcc00/tutorial|r 可再次開啟此視窗，|cffffcc00/tutorial help|r 顯示更多指令。"
L["Tutorial_Help"] = "設定提示"
L["Tutorial_HelpText"] = "• |cffffcc00/realui setup|r：重新進行初始設定。\n• |cffffcc00/realui display|r：適合你螢幕的介面縮放和文字大小。\n• |cffffcc00/realui newdefaults|r：檢視有變動的預設值，並選擇想要的。\n• |cffffcc00/realui editmode reset|r：重建 RealUI 的兩個編輯模式版面。\n• |cffffcc00/realui reset|r：重新開始；會詢問要重置什麼。\n• |cffffcc00/rab|r 和 |cffffcc00/rnp|r：快捷列和名條的設定。\n• |cffffcc00/rab bind|r：指向按鈕來綁定按鍵。\n• |cffffcc00/rl|r：重新載入介面。"
L["Tutorial_Interface"] = "介面概覽"
L["Tutorial_InterfaceText"] = "• 角色周圍的 HuD 顯示你和目標的生命值、能量、施法條、增益和減益效果。\n• 快捷列位於 HuD 下方和螢幕側邊。\n• 資訊列位於螢幕底部邊緣：時鐘、耐久度、貨幣等。將滑鼠指向一個區塊可檢視詳情。\n• 小地圖位於左上角。"
L["Tutorial_Layouts"] = "版面系統"
L["Tutorial_LayoutsText"] = "RealUI 有兩種版面：%s和%s。\n\n• 版面會隨你的專精切換。\n• 每種版面各自儲存位置和大小，因此請調整你目前使用的版面。\n• |cffffcc00/layoutswitch 1|r 和 |cffffcc00/layoutswitch 2|r 可手動切換。"
L["Tutorial_Welcome"] = "歡迎使用 RealUI！"
L["Tutorial_WelcomeText"] = "RealUI 取代了遊戲的大部分介面。用兩個指令即可開啟設定：\n\n• |cffffcc00/realui|r 開啟設定列。每個圖示開啟對應的頁面。\n• |cffffcc00/realadv|r 開啟包含所有設定的視窗。「總覽」頁面說明了各項設定的位置。\n\n大多數變更會立即生效。如果需要重新載入，RealUI 會在你關閉視窗時詢問。"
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
