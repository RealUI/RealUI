local _, private = ...

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L

if RealUI.locale == "zhCN" then

-- cf-localization: locale="zhCN", format="lua_additive_table", handle-unlocalized="comment"
L["ActionBars_ActionBarsDesc"] = "修改动作条位置与尺寸"
L["ActionBars_BarPlacementDesc"] = "|cffffcc00HuD Layout|r：动作条 1-5 由“中心”、“Side bars”、“反转动作条顺序”和“上方动作条垂直位置”决定位置，并跟随 HuD。\n\n|cffffcc00Free|r：由你自行放置动作条 1-5，它们会留在你放置的位置。首次切换到“Free”时，每个动作条都留在原处；切换回来时它们回到“HuD Layout”，你的位置会保留到下次切换到“Free”。"
L["ActionBars_BarsOff"] = "已变灰：RealUI ActionBars 未运行，没有可放置的动作条。"
L["ActionBars_Center"] = "中心"
--[[Translation missing --]]
--[[ L["ActionBars_CenterDesc"] = "Adjust the location of the three center action bars."--]] 
--[[Translation missing --]]
--[[ L["ActionBars_CenterOption"] = "%d Center - %d Bottom"--]] 
L["ActionBars_EAB"] = "额外操作按钮"
L["ActionBars_FreeLayoutNote"] = "“中心”、“Side bars”、“反转动作条顺序”和“上方动作条垂直位置”会保留各自的数值，并在“Bar Placement”改回“HuD Layout”时重新生效。"
L["ActionBars_FreeOnly"] = "当“Bar Placement”为“HuD Layout”时，重置和复制按钮会变灰：它们只作用于“Free”的位置。"
L["ActionBars_Move"] = "移动 %s"
--[[Translation missing --]]
--[[ L["ActionBars_MoveDesc"] = "Check to allow RealUI to control the position of the %s."--]] 
L["ActionBars_NagaBar"] = "动作条 6（Razer Naga）"
L["ActionBars_NagaBarDesc"] = "在两种布局中开启或关闭动作条 6：12 个按钮，4 行每行 3 个，适合 Razer Naga 或其他有许多侧键的鼠标。在你移动它之前，它位于中间动作条的右侧。动作条 7 和 8 是额外的动作条，在本页有各自的开关。"
L["ActionBars_NagaBarElsewhere"] = "用“Layout”标签页中的“%s”开启或关闭。"
L["ActionBars_NagaBarWizard"] = "%s，4 行每行 3 个按钮"
L["ActionBars_OrderDown"] = "动作条 1-2-3"
L["ActionBars_OrderUp"] = "动作条 3-2-1"
--[[Translation missing --]]
--[[ L["ActionBars_Pet"] = "Pet Bar"--]] 
L["ActionBars_ReverseOrder"] = "反转动作条顺序"
L["ActionBars_ReverseOrderDesc"] = "主动作条从上到下按 3-2-1 排列，动作条 1 在最下面，而不是 1-2-3。"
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
L["ActionBars_TopVertical"] = "上方动作条垂直位置"
L["Alert_CantOpenInCombat"] = "战斗中无法开启RealUI设置"
--[[Translation missing --]]
--[[ L["Alert_CombatLockdown"] = "Combat Lockdown"--]] 
--[[Translation missing --]]
--[[ L["Alert_WaitCombatLockdown"] = "Combat restrictions are active. The UI will be updated when out of combat."--]] 
L["Appearance_AddonMissing"] = "对应插件未安装时，该皮肤会变灰。"
--[[Translation missing --]]
--[[ L["Appearance_ButtonColor"] = "Button Color"--]] 
L["Appearance_ClassColorHealth"] = "生命条按职业着色"
L["Appearance_ClassColorNames"] = "姓名按职业着色"
L["Appearance_ColorMode"] = "颜色模式"
L["Appearance_ColorModeHDR"] = "颜色模式：HDR"
L["Appearance_ColorUnchanged"] = "未更改过的颜色，其重置按钮会变灰：它已经跟随颜色模式。"
L["Appearance_ConfigBar"] = "/realui 打开的设置条"
--[[Translation missing --]]
--[[ L["Appearance_FrameColor"] = "Frame Color"--]] 
--[[Translation missing --]]
--[[ L["Appearance_HighRes"] = "High Resolution"--]] 
--[[Translation missing --]]
--[[ L["Appearance_HighResDesc"] = "This will double the current UI Scale to make interface elements easier to see.\\n\\nNote: This is only recommended when using a display with a vertical resolution of 1440 px or larger."--]] 
L["Appearance_ModScale"] = "信息条和设置条缩放"
L["Appearance_ModScaleDesc"] = "这两者的大小，叠加在界面缩放之上。其他内容不变。\n\n%s"
--[[Translation missing --]]
--[[ L["Appearance_Pixel"] = "Pixel Perfect"--]] 
--[[Translation missing --]]
--[[ L["Appearance_PixelDesc"] = "Sets the scale of the UI so that an in-game pixel matches your physical screen's pixels."--]] 
L["Appearance_PixelLocksScale"] = "开启“Pixel Perfect”时“Custom UI Scale”会变灰，因为此时缩放由你的屏幕计算得出。"
--[[Translation missing --]]
--[[ L["Appearance_Skins"] = "Skins"--]] 
L["Appearance_StripeOpacity"] = "纹理透明度"
--[[Translation missing --]]
--[[ L["Appearance_UIScale"] = "Custom UI Scale"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScaleDesc"] = "Set a custom UI scale (%.2f - %.2f). Note: UI elements may lose their sharp appearance."--]] 
L["Appearance_WorldMapSkin"] = "美化世界地图"
L["Appearance_WorldMapSkinDesc"] = "以 RealUI 的风格绘制世界地图。如果地图标记引发错误（“动作被阻止”、SetPassThroughButtons），请取消勾选：暴雪自带的地图没有这些错误。两种情况下都会显示坐标。"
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
L["CastBars_CenterHorizontally"] = "水平居中"
L["CastBars_CenterHorizontallyDesc"] = "将此施法条锚定到屏幕并左右居中。高度保持不变。"
--[[Translation missing --]]
--[[ L["CastBars_Inside"] = "Inside"--]] 
--[[Translation missing --]]
--[[ L["CastBars_InsideDesc"] = "Name and duration are displayed on the left for the player and on the right for the target."--]] 
L["CastBars_ShowGCD"] = "显示公共冷却"
L["CastBars_ShowGCDDesc"] = "在施法条上显示公共冷却时间。"
L["CastBars_ShowSwing"] = "显示攻击计时"
L["CastBars_ShowSwingDesc"] = "在施法条旁以细条显示你的近战攻击计时（猎人还有远程）。开启时取代暴雪的攻击计时。"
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
L["CombatFade"] = "战斗渐隐"
--[[Translation missing --]]
--[[ L["CombatFade_Desc"] = "Automatically change the opacity of a frame based on combat state, health, and target status."--]] 
L["CombatFade_HarmTarget"] = "可攻击目标"
L["CombatFade_Hurt"] = "伤害"
L["CombatFade_InCombat"] = "进入战斗"
L["CombatFade_NoCombat"] = "离开战斗"
L["CombatFade_Off"] = "战斗渐隐关闭时，不透明度滑块会变灰。"
L["CombatFade_Target"] = "选定目标"
--[[Translation missing --]]
--[[ L["CombatText"] = "Combat Text"--]] 
L["CombatText_Blizzard"] = "暴雪浮动战斗文字"
L["CombatText_BlizzardDamage"] = "目标上方的伤害数字"
L["CombatText_BlizzardDamageDesc"] = "在你击中的单位上方显示暴雪的伤害数字。"
L["CombatText_BlizzardHealing"] = "目标上方的治疗数字"
L["CombatText_BlizzardHealingDesc"] = "在你治疗的单位上方显示暴雪的治疗数字。"
L["CombatText_BlizzardNameplates"] = "姓名板上的伤害数字"
L["CombatText_BlizzardNameplatesDesc"] = "在敌方姓名板上显示暴雪的大号伤害数字。"
L["CombatText_BlizzardNote"] = "暴雪内置的浮动战斗文字。关闭这些选项即可只显示 RealUI 的战斗文字。"
L["CombatText_BlizzardSelf"] = "角色上方的战斗文字"
L["CombatText_BlizzardSelfDesc"] = "在你的角色上方显示暴雪的受到伤害和治疗文字。"
L["CombatText_FontFace"] = "字体"
L["CombatText_FontSize"] = "字体大小"
--[[Translation missing --]]
--[[ L["CombatText_MergeHits"] = " [%d Hits]"--]] 
L["Control_AddonControl"] = "插件控制"
L["Control_Layout"] = "布局控制"
L["Control_LayoutDesc"] = "允许RealUI控制%s的布局设置。"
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
L["DoReloadUI"] = "你需要重载RealUI以使这些改变生效，是否立即重载？"
L["DragFramesDesc"] = "允许自由移动标准界面窗口。关闭后需要重新加载界面。"
L["EditMode_NotReady"] = "RealUI 的编辑模式布局|cffff4444尚未就绪|r，因此下方两个选项变灰。请重新加载界面后再试。"
L["EventNotifier_EnabledDesc"] = "显示日历邀请、公会活动和小地图上稀有怪物的通知。在此开启后，日历会在下一次加载画面之后首次检查。"
L["Extras_LootMissing"] = "“Instant loot”已变灰，因为 RealUI 的拾取模块没有加载。"
L["Fonts"] = "配置"
L["Fonts_Chat"] = "聊天字体"
--[[Translation missing --]]
--[[ L["Fonts_ChatDesc"] = "This font is used for the chat box and occasionally numbers."--]] 
L["Fonts_Crit"] = "暴击和通知字体"
L["Fonts_Header"] = "标题字体"
L["Fonts_HeaderDesc"] = "这个字体主要用于标题"
L["Fonts_Normal"] = "普通字体"
L["Fonts_NormalDesc"] = "这个字体是大部分UI元素使用的字体，比如鼠标提示，任务和物品。"
L["General_AccountDefaultUsed"] = "“Use the account default”已变灰，因为正在使用账号默认值。"
--[[Translation missing --]]
--[[ L["General_AnchorPoint"] = "Anchor Point"--]] 
L["General_AnchorTo"] = "锚定到"
L["General_AnchorToCastBarDesc"] = "将此施法条锚定到屏幕，或固定到某个单位框体并跟随它。\n\n固定后，下方的偏移以单位框体为基准，而不是屏幕。"
L["General_AnchorToResourceDesc"] = "将职业资源锚定到屏幕，或固定到某个单位框体并跟随它。\n\n固定后，下方的偏移以单位框体为基准，而不是屏幕。"
L["General_AnchorToScreen"] = "屏幕"
L["General_AnchorToUnitDesc"] = "将此框体固定到某个单位框体并跟随它，或留在屏幕上。\n\n建议：|cff00ff00%s|r。\n\n此框体最初就是相对于%s放置的，但一经拖动，这种关联就会消失。固定可以永久恢复它：偏移以锚点为基准保存，因此无论哪一个移动，框体都会跟随。\n\n固定后，上方的 X/Y 偏移不再生效。拖动框体可微调；拖动结果保存为相对锚点的偏移。"
--[[Translation missing --]]
--[[ L["General_Debug"] = "Debug"--]] 
--[[Translation missing --]]
--[[ L["General_DebugDesc"] = "Provides extra debugging information"--]] 
L["General_Enabled"] = "可用"
--[[Translation missing --]]
--[[ L["General_EnabledDesc"] = "Enable/Disable %s"--]] 
L["General_InvalidParent"] = "%s的父级框体不存在，输入/realadv并进入%s -> %s设定新的父级框体。"
L["General_Lock"] = "锁定"
L["General_LockDesc"] = "取消勾选即可用鼠标移动。不会保存：重新加载后会再次锁定。"
L["General_LockedBy"] = "“%s”关闭时变灰。"
L["General_LockedByPage"] = "%s关闭时变灰。勾选本页顶部的“可用”即可开启。"
L["General_NeedsReload"] = "需要重新加载界面才能生效。"
--[[Translation missing --]]
--[[ L["General_NoteParent"] = "To find the name of a frame, type /fstack and hover over the frame you want to attach to. Use ALT to cycle the green highlight area"--]] 
L["General_NoteReload"] = "注意：你需要重载插件以使改变生效。"
L["General_NothingDragged"] = "“%s”已变灰，因为此框体没有被手动移动过。"
L["General_Position"] = "位置"
L["General_Positions"] = "位置"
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
L["HuD_AlertHuDChangeSize"] = "HuD大小变动可能会改变一些界面元素的位置，所以强烈建议在改变HuD大小后检查UI元素的位置。"
L["HuD_EditModeDPSTank"] = "编辑模式布局：DPS/T"
L["HuD_EditModeDPSTankDesc"] = "RealUI 为输出和坦克专精保持启用的编辑模式布局。默认：RealUI。"
L["HuD_EditModeHealing"] = "编辑模式布局：治疗"
L["HuD_EditModeHealingDesc"] = "RealUI 为治疗专精保持启用的编辑模式布局。默认：RealUI-Healing。"
L["HuD_Height"] = "高度"
L["HuD_Horizontal"] = "HuD 水平位置"
L["HuD_HorizontalDesc"] = "调整单位框体及固定在其上的内容的水平位置。动作条以及首领和竞技场框体保持不动。"
L["HuD_ReattachDesc"] = "你手动拖动过的元素不再跟随“HuD 垂直位置”和“Anchor Width”滑块 — 它们会留在你放下的位置。此操作会清除当前布局中的手动位置，让滑块重新控制它们。\n\n固定在单位框体上的施法条和职业资源不受影响，小队和团队的锚点也不受影响。"
L["HuD_ReattachDone"] = "|cff30d0ffRealUI|r：已将 %d 个 HuD 元素重新关联到位置滑块。"
L["HuD_ReattachUndone"] = "|cff30d0ffRealUI|r：已恢复 %d 个手动位置。"
L["HuD_ReverseBars"] = "反向显示生命条和法力条"
L["HuD_ShowElements"] = "预览框体"
--[[Translation missing --]]
--[[ L["HuD_Uninterruptible"] = "Uninterruptible"--]] 
L["HuD_UseLarge"] = "使用大型HuD"
L["HuD_UseLargeDesc"] = "增大主要的HuD元素（单位框体等）"
L["HuD_Vertical"] = "HuD 垂直位置"
--[[Translation missing --]]
--[[ L["HuD_VerticalDesc"] = "Adjust the vertical position of the entire HuD."--]] 
L["HuD_Width"] = "宽度"
--[[Translation missing --]]
--[[ L["Infobar"] = "Infobar"--]] 
--[[Translation missing --]]
--[[ L["Infobar_AllBlocks"] = "All Blocks"--]] 
L["Infobar_BackgroundOpacity"] = "背景不透明度"
L["Infobar_BackgroundOpacityDesc"] = "信息条背景的不透明程度。"
--[[Translation missing --]]
--[[ L["Infobar_BlockGap"] = "Block Gap"--]] 
--[[Translation missing --]]
--[[ L["Infobar_BlockGapDesc"] = "The amount of space between each block."--]] 
L["Infobar_BlockLocked"] = "已关闭的信息块，其“Show label”和“Show icon”会变灰。"
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_Lock"] = "锁定信息条"
L["Infobar_LockDesc"] = "取消勾选即可用鼠标移动信息条上的信息块。不会保存：重新加载后会再次锁定。"
L["Infobar_NoProgress"] = "下方的进度信息块关闭时，两个状态条开关会变灰。"
--[[Translation missing --]]
--[[ L["Infobar_ShowIcon"] = "Show icon"--]] 
--[[Translation missing --]]
--[[ L["Infobar_ShowLabel"] = "Show label"--]] 
--[[Translation missing --]]
--[[ L["Infobar_ShowStatusBar"] = "Show status bars"--]] 
--[[Translation missing --]]
--[[ L["Infobar_ShowStatusBarDesc"] = "Show the progress watch status bars."--]] 
L["Install"] = "点击安装"
--[[Translation missing --]]
--[[ L["Install_UseHighRes"] = "Enable high resolution scaling"--]] 
--[[Translation missing --]]
--[[ L["Install_UseHighResDec"] = "Set up RealUI using 2x UI Scaling so that UI elements are easier to see on a high resolution display."--]] 
L["Install_WizardMayReset"] = "|cffffcc00⚠|r 首次设置或升级时，安装向导可能会重置此选项。"
--[[Translation missing --]]
--[[ L["Inventory"] = "Inventory"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilter"] = "Create a new filter bag"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilterDesc"] = "New filter bags cannot share a name with an existing one. They are not case sensitive."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Duplicate"] = "A filter with this name already exists."--]] 
L["Inventory_FilterLocked"] = "过滤器停用时，它的位置以及上移、下移按钮会变灰。"
--[[Translation missing --]]
--[[ L["Inventory_MaxHeight"] = "Max Height"--]] 
--[[Translation missing --]]
--[[ L["Inventory_MaxHeightDesc"] = "The height at which Inventory will create a new column, as a percentage of screen height."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Restack"] = "Re-stack Items"--]] 
--[[Translation missing --]]
--[[ L["Inventory_SellJunk"] = "Auto Sell Junk"--]] 
L["Inventory_SellJunkDesc"] = "与商人对话时，出售垃圾包中的物品。"
L["Layout_ApplyOOC"] = "离开战斗后将改变布局"
L["Layout_DPSTank"] = "DPS/T"
L["Layout_Healing"] = "治疗"
--[[Translation missing --]]
--[[ L["Layout_Layout"] = "Layout"--]] 
--[[Translation missing --]]
--[[ L["Layout_Link"] = "Link Layouts"--]] 
L["Layout_LinkDesc"] = "使 DPS/T 和治疗布局中 HuD 的位置和大小保持一致：“HuD 垂直位置”和“HuD 水平位置”、动作条的“上方动作条垂直位置”、单位框体的“Anchor Width”、首领框体的位置以及 HuD 大小。开启时会把当前布局保存的所有位置复制到另一个布局。其他设置仍按布局分开。\n\n|cffffcc00账号通用：|r此选项适用于每个角色，因为它写入的两个布局配置由所有角色共用。|cff808080/realui resetchar|r 不会清除它。"
L["Minimap_GathererMissing"] = "“Gatherer toggle”已变灰，因为没有安装 Gatherer 插件。"
L["Minimap_HideAddonBox"] = "隐藏插件按钮"
L["Minimap_HideAddonBoxDesc"] = "信息条的插件信息块开启时，隐藏小地图的插件按钮。取消勾选可同时显示两者。"
L["Minimap_HideDiel"] = "隐藏昼夜标志"
L["Minimap_HideDielDesc"] = "信息条的时钟以图标显示昼夜时，隐藏小地图的昼夜标志。取消勾选可同时显示两者。"
L["MirrorBar_EnabledDesc"] = "用 RealUI 的计时条取代暴雪的呼吸、疲劳和假死计时条。关闭后需要重新加载界面，暴雪的计时条才会恢复。"
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "调整角色周围法术警报的大小。"
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Pages_AroundCharacter"] = "角色周围"
L["Pages_Auras"] = "光环"
L["Pages_AurasOff"] = "屏幕右上角的暴雪增益和减益框体显示你自己的效果。目标、焦点、目标的目标、首领和竞技场框体不显示光环。"
L["Pages_BuildError"] = "由于 %s 出错，无法生成此页面。"
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "姓名板"
L["Pages_NotInstalled"] = "%s 未安装。"
L["Pages_Off"] = "%s 已关闭。请在“Components”页面或插件列表中开启它，然后重新加载。"
L["Pages_RealUI"] = "RealUI 本身"
L["Pages_RestOfScreen"] = "屏幕其他部分"
L["Pages_StandingDown"] = "%s 处于待机状态，因为另一个插件在做它的工作。要使用它，请在插件列表中关闭那个插件并重新加载。"
L["Pages_Tracker"] = "目标追踪"
L["Patch_DoApply"] = "是否愿意应用最新的RealUI设置？"
L["Patch_MiniPatch"] = "RealUI小型补丁"
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_NothingToDelete"] = "“Delete Profile”已变灰，因为没有可删除的配置：RealUI、RealUI-Healing 和正在使用的配置始终保留。"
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
L["Raid_30Width"] = "30人宽度"
L["Raid_40Width"] = "40人宽度"
--[[Translation missing --]]
--[[ L["Raid_LargeGroup"] = "Large groups"--]] 
--[[Translation missing --]]
--[[ L["Raid_LargeGroupDesc"] = "Use horizontal groups while in large groups like raids or battlegrounds"--]] 
L["Raid_ShowSolo"] = "单人下显示"
--[[Translation missing --]]
--[[ L["Raid_SmallGroup"] = "Small groups"--]] 
--[[Translation missing --]]
--[[ L["Raid_SmallGroupDesc"] = "Use horizontal groups while in small groups like dungeons or arenas"--]] 
L["Reset_Confirm"] = "是否确定需要重置RealUI设置？"
L["Reset_SettingsLost"] = "所有用户设置都将丢失。"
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
L["Scope_Account"] = "此账号的所有角色，两种布局通用。"
L["Scope_Appearance"] = "正在使用的 Skins 配置。所有角色共用一个，除非你在“Profiles”页面将它与布局关联。保存在别处的选项会另行说明。"
L["Scope_Character"] = "此角色。"
L["Scope_Class"] = "你的所有该职业角色，两种布局通用。“可用”仅为%s布局保存。"
L["Scope_ControlAccount"] = "为所有角色保存。"
L["Scope_ControlCharacter"] = "仅为此角色保存。"
L["Scope_ControlMinimap"] = "按上方“Position Scope”的选择保存。"
L["Scope_ControlPerLayout"] = "按布局分别保存。"
L["Scope_Extras"] = "%s布局，适用于使用它的每个角色。另一种布局有自己的设置。标有“Account-wide”的开关为所有角色保存。"
L["Scope_Frames"] = "Frame Mover：%s布局，适用于使用它的每个角色。编辑模式：此角色。可拖动框体：所有角色。"
L["Scope_HuD"] = "%s布局，适用于使用它的每个角色。另一种布局有自己的设置。布局和两个编辑模式布局为此角色保存，“Link Layouts”为所有角色保存。"
L["Scope_Inventory"] = "此账号的所有角色，两种布局通用。背包拖动后的位置为此角色保存。"
L["Scope_Layout"] = "%s布局，适用于使用它的每个角色。另一种布局有自己的设置。"
L["Scope_LayoutMixed"] = "%s布局，适用于使用它的每个角色。另一种布局有自己的设置。保存在别处的选项会另行说明。"
L["Scope_Minimap"] = "%s布局，适用于使用它的每个角色。另一种布局有自己的设置。小地图的位置另行保存：见“Position”标签页。"
L["Scope_Overview"] = "此页没有内容。其他每个页面都以这样一行开头；各说法的含义见下文。"
L["Scope_Profiles"] = "配置由所有角色共用。每个专精使用哪个配置以及关联开关，为此角色保存。"
L["Scope_SavedFor"] = "|cffffcc00保存范围：|r%s"
L["Scope_Systems"] = "模块开关和性能监视：%s布局，适用于使用它的每个角色。GC Mode：随 Skins 配置保存，适用于所有角色，除非它与布局关联。"
--[[Translation missing --]]
--[[ L["Slash_Profile"] = "|cFFBB0000CPU Profiling is enabled!|r To disable, type: |cFF8080FF/cpuProfiling|r"--]] 
L["Slash_RealUI"] = "输入%s配置UI的格局、位置和相关设置"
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
L["Systems_ModuleActionBars"] = "动作条布局"
L["Systems_ModuleCooldownCount"] = "冷却计数"
L["Systems_ModuleEventNotifier"] = "事件通知"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleLoot"] = "拾取窗口"
L["Systems_ModuleSpellAlerts"] = "法术警报"
L["Systems_ModuleWorldMarker"] = "世界标记按钮"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorOff"] = "“Anchor to Cursor”关闭时，“Side”和偏移会变灰。"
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
L["UnitFrames_AltBarStyle"] = "备用状态条样式"
L["UnitFrames_AltBarStyleDesc"] = "使用深色前景，前景缩短时露出彩色背景条。关闭时，状态条使用普通的纯色填充。"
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
L["UnitFrames_AurasElsewhere"] = "此框体的增益和减益在“光环”页面设置。"
L["UnitFrames_BackgroundColor"] = "背景颜色"
L["UnitFrames_BackgroundOpacity"] = "背景不透明度"
L["UnitFrames_BarStyle"] = "状态条样式"
L["UnitFrames_BossAltPowerOnly"] = "仅在有特殊能量时显示能量条"
L["UnitFrames_BossAltPowerOnlyDesc"] = "除非战斗中有特殊能量，否则隐藏首领的能量条。关闭此项时，在抽蓝或打断类战斗中仍可看到首领的法力。"
L["UnitFrames_BossArenaHorizontal"] = "首领和竞技场水平位置"
L["UnitFrames_BossArenaVertical"] = "首领和竞技场垂直位置"
L["UnitFrames_BossCastBars"] = "显示施法条"
L["UnitFrames_BossCastBarsDesc"] = "每个首领框体下方的施法条。施法无法打断时显示为暗红色。"
L["UnitFrames_BossHighlight"] = "突出显示当前目标"
L["UnitFrames_BossHighlightDesc"] = "在你当前选中的首领的框体周围显示边框。"
L["UnitFrames_BossNearTarget"] = "两个滑块已变灰，因为这些框体位于目标框体旁边。它们在“Screen edge”下生效。"
L["UnitFrames_BossNothingDragged"] = "“Reset position”已变灰，因为你没有拖动过这些框体。"
L["UnitFrames_BossUseDefaultDesc"] = "清除在此配置中所做的上述选择，让首领和竞技场框体跟随账号默认值。此处没有选择时变灰。"
--[[Translation missing --]]
--[[ L["UnitFrames_BuffCount"] = "Buff Count"--]] 
L["UnitFrames_CellHeight"] = "单元格高度"
L["UnitFrames_CellWidth"] = "单元格宽度"
L["UnitFrames_ClassColorBackground"] = "背景使用职业颜色"
L["UnitFrames_ClassColorForeground"] = "前景使用职业颜色"
--[[Translation missing --]]
--[[ L["UnitFrames_DebuffCount"] = "Debuff Count"--]] 
L["UnitFrames_DebuffType"] = "减益类型颜色"
L["UnitFrames_DebuffTypeDesc"] = "左上角的小方块，按减益类型（魔法、诅咒、疾病、中毒）着色，适用于这些类型的所有减益，而不仅是你能驱散的。"
L["UnitFrames_DispelIcon"] = "可驱散减益图标"
L["UnitFrames_ForegroundColor"] = "前景颜色"
L["UnitFrames_ForegroundOpacity"] = "前景不透明度"
L["UnitFrames_FrameSize"] = "框体大小"
--[[Translation missing --]]
--[[ L["UnitFrames_Gap"] = "Gap"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_GapDesc"] = "Vertical distance between each unit."--]] 
L["UnitFrames_Grid2"] = "小队和团队框体由 Grid2 处理。它开启时 RealUI 自己的团队和小队框体不工作，因此相关设置变灰。"
L["UnitFrames_GroupNothingDragged"] = "“Reset position”已变灰，因为你在此布局中没有拖动过这些框体。"
L["UnitFrames_GroupPositionDesc"] = "在动作条之间：团队和小队框体在动作条之间居中，随动作条移动，并随团队人数向两侧扩展。左侧：位于屏幕左边缘。适用于当前布局。手动拖动的位置优先于此选择，直到你将其重置。"
L["UnitFrames_GroupsEnabledDesc"] = "显示 RealUI 自己的小队和团队框体。"
L["UnitFrames_GroupSharedNote"] = "小队和团队框体共用这些单元格设置。两者各有自己的锚点：在 /realui 设置条上勾选“预览框体”即可拖动。每种布局各自保存位置。"
L["UnitFrames_GroupsOff"] = "下方的“可用”关闭时，位置选项会变灰：没有可放置的团队或小队框体。"
L["UnitFrames_GroupUseDefaultDesc"] = "清除在当前布局中所做的上述选择，让团队和小队框体跟随账号默认值。此处没有选择时变灰。"
L["UnitFrames_HealthBarColors"] = "生命条颜色（玩家、目标和首领）"
L["UnitFrames_HealthPrediction"] = "生命预测"
L["UnitFrames_HealthPredictionDesc"] = "在生命条上显示即将到来的治疗、伤害吸收和治疗吸收。"
L["UnitFrames_HealthTextColor"] = "生命文字颜色"
L["UnitFrames_HealthTextColorReset"] = "重置生命文字颜色"
L["UnitFrames_HoTsOnly"] = "仅持续治疗和护盾"
L["UnitFrames_HoTsOnlyDesc"] = "左侧图标仅显示精选的持续治疗和护盾，而不是你的全部增益。"
--[[Translation missing --]]
--[[ L["UnitFrames_ModifierKey"] = "Modifier Key"--]] 
L["UnitFrames_MyBuffsCount"] = "显示我的增益数量"
L["UnitFrames_MyBuffsCountDesc"] = "每个单元格最多显示多少个你的增益。"
L["UnitFrames_MyBuffsIcon"] = "我的增益图标"
L["UnitFrames_NameTextColor"] = "名字文字颜色"
L["UnitFrames_NameTextColorReset"] = "重置名字文字颜色"
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAuras"] = "Show NPC Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAurasDesc"] = "Show Buffs/Debuffs cast by NPCs."--]] 
L["UnitFrames_OutOfRangeOpacity"] = "超出距离时的不透明度"
L["UnitFrames_OutOfRangeOpacityDesc"] = "超出你施法距离的玩家，其单元格的不透明程度。"
L["UnitFrames_PartyRow"] = "小队框体横排"
L["UnitFrames_PartyRowDesc"] = "在两种布局中将小队框体排成一行而不是一列（如果正在使用自定义配置，也包括它）。"
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAuras"] = "Show Player Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAurasDesc"] = "Show Buffs/Debuffs cast by you."--]] 
L["UnitFrames_PowerTextColor"] = "能量文字颜色"
L["UnitFrames_PowerTextColorReset"] = "重置能量文字颜色"
L["UnitFrames_ReverseFillDesc"] = "反转此框体状态条的填充方向。"
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocus"] = "Click to set Focus"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocusDesc"] = "Set focus by click+modifier on a Unit Frame."--]] 
L["UnitFrames_Spacing"] = "间距"
L["UnitFrames_StatusTextOutline"] = "状态文字描边"
L["UnitFrames_StatusTextOutline_Outline"] = "描边"
L["UnitFrames_StatusTextOutline_Shadow"] = "阴影"
L["UnitFrames_StatusTextOutline_Thick"] = "粗描边"
L["UnitFrames_StatusTextOutlineDesc"] = "选择生命和能量文字的描边方式。"
L["UnitFrames_TextColors"] = "文字颜色"
--[[Translation missing --]]
--[[ L["UnitFrames_Units"] = "Units"--]] 
L["Version"] = "版本"
--[[Translation missing --]]
--[[ L["WorldMarker"] = "World Marker"--]] 
--[[Translation missing --]]
--[[ L["WorldMarker_Show"] = "Show the World Marker in..."--]] 
--[[Translation missing --]]
--[[ L["WorldMarkerDesc"] = "Quick access to World Markers"--]] 
-- cf-localization end
end
