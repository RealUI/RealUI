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
L["AltPowerBar"] = "特殊能量条"
L["AltPowerBar_Desc"] = "取代暴雪默认的特殊能量条。"
L["Appearance_AddonMissing"] = "对应插件未安装时，该皮肤会变灰。"
--[[Translation missing --]]
--[[ L["Appearance_ButtonColor"] = "Button Color"--]] 
L["Appearance_ButtonColorDesc"] = "保持默认时，按钮颜色跟随颜色模式。更改之后，它在每种模式下都保持不变，直到你按下“重置”。"
L["Appearance_ButtonColorResetDesc"] = "让颜色模式重新决定按钮颜色。"
L["Appearance_ButtonGradient"] = "按钮渐变"
L["Appearance_ButtonGradientDesc"] = "按钮使用渐变效果"
L["Appearance_ClassColorHealth"] = "生命条按职业着色"
L["Appearance_ClassColorNames"] = "姓名按职业着色"
L["Appearance_ColorMode"] = "颜色模式"
L["Appearance_ColorModeDesc"] = "所有美化窗口使用的配色。HDR 会加深黑色，并提亮边框和职业颜色。三种色盲模式会调整高亮颜色，使红绿色盲、红色弱和蓝黄色盲的玩家也能清楚分辨。\n\n“显示设置”中的 HDR 复选框也会更改此项。"
L["Appearance_ColorModeHDR"] = "颜色模式：HDR"
L["Appearance_ColorUnchanged"] = "未更改过的颜色，其重置按钮会变灰：它已经跟随颜色模式。"
L["Appearance_ConfigBar"] = "/realui 打开的设置条"
L["Appearance_FontScale"] = "字体缩放"
L["Appearance_FontScaleDesc"] = "聊天框和鼠标提示字体大小的倍率。\n\n它独立于界面缩放，可以在选择显示预设之后再调整。"
--[[Translation missing --]]
--[[ L["Appearance_FrameColor"] = "Frame Color"--]] 
L["Appearance_FrameColorDesc"] = "RealUI 框体背景的颜色和透明度。这里的透明度决定 RealUI 框体背景的不透明程度。\n\n保持默认时，颜色跟随颜色模式。更改之后，它在每种模式下都保持不变，直到你按下“重置”。"
L["Appearance_FrameColorResetDesc"] = "让颜色模式重新决定框体颜色。"
L["Appearance_HeroTalents"] = "自定义英雄天赋位置"
L["Appearance_HeroTalentsBalanced"] = "均衡（50, -4）"
L["Appearance_HeroTalentsCenter"] = "正中（0, 0）"
L["Appearance_HeroTalentsCompact"] = "紧凑（38, -18）"
L["Appearance_HeroTalentsDesc"] = "在天赋窗口中为英雄天赋区域使用另一个位置。\n\n|cff888888关闭时保持暴雪的默认位置。|r"
L["Appearance_HeroTalentsLeft"] = "左移（30, -4）"
L["Appearance_HeroTalentsLowered"] = "下移（50, -28）"
L["Appearance_HeroTalentsPreset"] = "英雄天赋位置预设"
L["Appearance_HeroTalentsPresetDesc"] = "为英雄天赋区域选择一个预设位置。"
L["Appearance_HeroTalentsTop"] = "顶部居中（0, -4）"
L["Appearance_Highlight"] = "自定义高亮"
L["Appearance_HighlightColor"] = "高亮颜色"
L["Appearance_HighlightColorDesc"] = "自定义的高亮颜色。\n\n|cff888888“自定义高亮”未开启时不可用。|r"
L["Appearance_HighlightDesc"] = "使用自定义的高亮颜色"
--[[Translation missing --]]
--[[ L["Appearance_HighRes"] = "High Resolution"--]] 
L["Appearance_HighResConfirm"] = "HiDPI 会将界面缩放从 %.2f 翻倍到 %.2f，所有内容都会变成大约两倍大。它用于在 4K 显示器上实现像素级精确的缩放（4K 预设）。如果想在 4K 屏幕上得到 1440p 的效果，请使用“Desktop 1440p”预设并关闭 HiDPI。\n\n仍要开启 HiDPI 吗？"
--[[Translation missing --]]
--[[ L["Appearance_HighResDesc"] = "This will double the current UI Scale to make interface elements easier to see.\\n\\nNote: This is only recommended when using a display with a vertical resolution of 1440 px or larger."--]] 
L["Appearance_HighResPresetNote"] = "|cffffcc00注意：|r在“显示设置”中选择预设时也会更改此项。"
L["Appearance_ModScale"] = "信息条和设置条缩放"
L["Appearance_ModScaleDesc"] = "这两者的大小，叠加在界面缩放之上。其他内容不变。\n\n%s"
--[[Translation missing --]]
--[[ L["Appearance_Pixel"] = "Pixel Perfect"--]] 
--[[Translation missing --]]
--[[ L["Appearance_PixelDesc"] = "Sets the scale of the UI so that an in-game pixel matches your physical screen's pixels."--]] 
L["Appearance_PixelLocksScale"] = "开启“Pixel Perfect”时“Custom UI Scale”会变灰，因为此时缩放由你的屏幕计算得出。"
L["Appearance_PixelNote"] = "|cffffcc00注意：|r开启时，“Custom UI Scale”会锁定，并由你的屏幕计算得出。"
L["Appearance_ScaleHelp"] = "各项缩放设置如何配合："
L["Appearance_ScaleHelp1"] = "1. |cff00ff00显示设置|r — 在那里选择预设会设定下面全部四项。之后你可以在这里更改。"
L["Appearance_ScaleHelp2"] = "2. |cff00ff00%s|r — 根据你的屏幕计算缩放，并锁定“%s”。"
L["Appearance_ScaleHelp3"] = "3. |cff00ff00%s|r — 你自己的数值，在“%s”关闭时使用。"
L["Appearance_ScaleHelp4"] = "4. |cff00ff00%s|r — 将第 2 或第 3 项得出的缩放翻倍。"
L["Appearance_ScaleHelp5"] = "5. |cff00ff00%s|r — 只缩放这两者，叠加在其他设置之上。"
L["Appearance_SkinFeatures"] = "美化项目"
L["Appearance_SkinFeaturesDesc"] = "单独开启或关闭各个界面元素的美化。"
L["Appearance_SkinNotInstalled"] = "%s 未安装。安装该插件后才能开启此皮肤。"
--[[Translation missing --]]
--[[ L["Appearance_Skins"] = "Skins"--]] 
L["Appearance_SkinStyle"] = "美化样式"
L["Appearance_SkinStyleDesc"] = "调整经过美化的界面元素的视觉样式。"
L["Appearance_SkinTracker"] = "美化目标追踪栏"
L["Appearance_SkinTrackerDesc"] = "美化目标/任务追踪栏。\n\n|cff888888关闭后恢复暴雪默认的追踪栏外观。|r"
L["Appearance_StripeOpacity"] = "纹理透明度"
L["Appearance_TalentArt"] = "天赋背景图"
L["Appearance_TalentArtDesc"] = "在天赋树后面显示暴雪的职业背景图。\n\n|cff888888关闭后隐藏背景图，改为纯深色背景。|r"
--[[Translation missing --]]
--[[ L["Appearance_UIScale"] = "Custom UI Scale"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScaleDesc"] = "Set a custom UI scale (%.2f - %.2f). Note: UI elements may lose their sharp appearance."--]] 
L["Appearance_UIScaleNote"] = "|cffffcc00注意：|r开启“Pixel Perfect”时此数值不起作用（缩放自动计算）。在“显示设置”中选择预设时也会更改它。"
L["Appearance_UIScaleNumber"] = "必须输入数字"
L["Appearance_UIScaleRange"] = "数值必须在 %.2f 到 %.2f 之间"
L["Appearance_WorldMapSkin"] = "美化世界地图"
L["Appearance_WorldMapSkinDesc"] = "以 RealUI 的风格绘制世界地图。如果地图标记引发错误（“动作被阻止”、SetPassThroughButtons），请取消勾选：暴雪自带的地图没有这些错误。两种情况下都会显示坐标。"
L["Auras_AfterCombat"] = "|cff30d0ffRealUI Auras|r：更改将在战斗结束后生效。"
L["Auras_AllRows"] = "所有光环行"
L["Auras_AnchorBottomLeft"] = "下方，从左侧开始"
L["Auras_AnchorBottomRight"] = "下方，从右侧开始"
L["Auras_AnchorColumnDesc"] = "此行附着在框体的哪个位置。内侧：框体位于目标框体旁边时，朝向目标框体；位于屏幕边缘时，朝向屏幕中央。外侧：另一侧，仅在位于目标旁边时有效；在屏幕边缘时此行会放在内侧，排在另一行旁边。"
L["Auras_AnchorDesc"] = "此行附着在框体的哪个位置。"
L["Auras_AnchorLeft"] = "左侧，居中"
L["Auras_AnchorLeftBottom"] = "左侧，底部"
L["Auras_AnchorLeftTop"] = "左侧，顶部"
L["Auras_AnchorRight"] = "右侧，居中"
L["Auras_AnchorRightBottom"] = "右侧，底部"
L["Auras_AnchorRightTop"] = "右侧，顶部"
L["Auras_AnchorSideInner"] = "框体旁边，内侧"
L["Auras_AnchorSideOuter"] = "框体旁边，外侧"
L["Auras_AnchorTopLeft"] = "上方，从左侧开始"
L["Auras_AnchorTopRight"] = "上方，从右侧开始"
L["Auras_Arrangement"] = "光环行排列"
L["Auras_ArrangementBuffsFirst"] = "增益紧贴框体，减益在其上方"
L["Auras_ArrangementBuffsFirstDesc"] = "增益行位于框体顶部；减益行叠在它上面，增益每多一排，减益行就上移一排。"
L["Auras_ArrangementCustom"] = "自定义（在下方各行中设置）"
L["Auras_ArrangementDesc"] = "减益行和增益行在框体上方如何排列。上下叠放时，下面一行每多占一排，上面一行就上移一排。并排时，两行都从框体顶部开始，各自在框体全宽处换排，因此两者图标合计超过 7 个（治疗布局为 8 个）时会互相重叠。仅限此布局。选择一项会同时设定下方两行的“锚点”、“水平延伸”和“垂直延伸”；在那里更改这些选项也会改变此项。"
L["Auras_ArrangementSideBySide"] = "并排：减益从左侧开始，增益从右侧开始"
L["Auras_ArrangementSideBySideDesc"] = "两行都从框体顶部开始，减益从左侧、增益从右侧，各自在框体全宽处换排。两者图标合计超过 7 个（治疗布局为 8 个）时会互相重叠。"
L["Auras_ArrangementStacked"] = "减益紧贴框体，增益在其上方"
L["Auras_ArrangementStackedDesc"] = "减益行位于框体顶部；增益行叠在它上面，减益每多一排，增益行就上移一排。"
L["Auras_BuffCountdown"] = "增益图标倒计时"
L["Auras_BuffCountdownDesc"] = "在增益追踪（BuffIconCooldownViewer）上显示倒计时数字。暴雪默认不显示。"
L["Auras_Buffs"] = "增益"
L["Auras_CooldownManager"] = "冷却管理器"
L["Auras_CooldownManagerMissing"] = "按钮已变灰，因为此角色无法使用暴雪的冷却管理器。"
L["Auras_CornerPlacement"] = "你的增益和减益由屏幕右上角的暴雪框体显示。只有选择“玩家框体上方”时才会绘制这些光环行（“光环”页面，“所有光环行”标签页）。"
L["Auras_Count"] = "图标数量"
L["Auras_CountDesc"] = "0 表示不显示图标，与以前 HuD 的滑块相同；要关闭此行，请使用“启用”。"
L["Auras_Debuffs"] = "减益"
L["Auras_Distance"] = "与框体的距离"
L["Auras_DistanceBuffsDesc"] = "与框体的距离。当增益行开启且使用相同锚点时，此行改为附着在增益行上，与其相距 %s。"
L["Auras_DistanceBuffsSideDesc"] = "与框体的距离。当增益行开启且位于框体的同一侧时（在屏幕边缘，两个“框体旁边”锚点都在内侧），此行改为附着在增益行上，与其相距 %s。"
L["Auras_DistanceDebuffsDesc"] = "与框体的距离。当减益行开启且使用相同锚点时，此行改为附着在减益行上，与其相距 %s。"
L["Auras_DistanceDebuffsSideDesc"] = "与框体的距离。当减益行开启且位于框体的同一侧时（在屏幕边缘，两个“框体旁边”锚点都在内侧），此行改为附着在减益行上，与其相距 %s。"
L["Auras_DistanceDesc"] = "从框体边缘算起。"
L["Auras_EnableColumnDesc"] = "显示此行，五个框体上各有一行。"
L["Auras_EnableDesc"] = "显示此行。"
L["Auras_Filter"] = "显示"
L["Auras_FilterAll"] = "全部"
L["Auras_FilterBuffsDesc"] = "显示哪些增益。"
L["Auras_FilterClassImportant"] = "我的，且对我的职业重要"
L["Auras_FilterCrowdControl"] = "群体控制"
L["Auras_FilterDebuffsDesc"] = "显示哪些减益。"
L["Auras_FilterDesc"] = "“我的，且对我的职业重要”只保留暴雪标记为值得你的职业追踪的法术，去掉次要的触发效果。"
L["Auras_FilterDispellable"] = "可驱散"
L["Auras_FilterImportant"] = "重要"
L["Auras_FilterMine"] = "由我施放"
L["Auras_FilterNotMine"] = "非我施放"
L["Auras_GreyOthers"] = "非我施放的光环显示为灰色"
L["Auras_GreyOthersDesc"] = "先显示你的光环，再以灰色显示其他人的。如果“显示”已经只选取你的或其他玩家的光环，则不起作用。"
L["Auras_GreyOthersLocked"] = "此处无法使用灰色显示：“显示”已经只选取你的或其他玩家的光环。"
L["Auras_GrowthX"] = "水平延伸"
L["Auras_GrowthXDesc"] = "选择“框体旁边”时，始终朝远离框体的方向延伸。"
L["Auras_GrowthXLocked"] = "“水平延伸”已变灰：框体旁边的光环行始终朝远离框体的方向延伸。"
L["Auras_GrowthY"] = "垂直延伸"
L["Auras_GrowthYDesc"] = "第二排图标放在第一排的上方还是下方。"
L["Auras_Hide"] = "隐藏法术"
L["Auras_HideBuffDesc"] = "输入法术 ID 并按回车键（或粘贴法术链接）：该增益不再显示在此行中。"
L["Auras_HideDebuffDesc"] = "输入法术 ID 并按回车键（或粘贴法术链接）：该减益不再显示在此行中。"
L["Auras_HideDesc"] = "其他行不受影响。暴雪只允许插件在能够识别法术的地方隐藏它：你自己和友方玩家的增益、敌人身上的减益，以及少数被标记为从不保密的法术（精疲力尽、心满意足）。敌方生物或首领身上的增益不行，你自己的大多数减益也不行：这些法术仍会显示。"
L["Auras_HideList"] = "已隐藏的法术：%s。"
L["Auras_HideListEmpty"] = "已隐藏的法术：无，因此没有可恢复显示的法术。"
L["Auras_HideNoSpell"] = "没有 ID 为 %d 的法术"
L["Auras_HideNoText"] = "请输入法术 ID（数字）"
L["Auras_HideNotSpellID"] = "“%s”不是法术 ID：请输入数字，例如 57723"
L["Auras_HideSpellID"] = "法术 %d"
L["Auras_HideSpellUnknown"] = "未知法术"
L["Auras_HideTracked"] = "排除冷却管理器显示的增益"
L["Auras_HideTrackedDesc"] = "玩家框体上方的增益行会跳过冷却管理器已追踪的增益（其“追踪的增益”和“追踪的状态条”），使每个增益只在一处显示。此项生效时，该行先显示你自己的增益，再显示其他玩家的，最多可容纳“图标数量”的两倍。列表跟随你的专精以及你在冷却管理器设置中的选择，在关闭该窗口后更新，且只在脱离战斗时更新。以下情况不起作用：冷却管理器关闭、使用右上角位置（暴雪框体会显示所有增益），或 RealUI 无法读取你的冷却管理器布局。如果某个查看器在编辑模式中没有设为“始终可见”，它的增益会留在此行中。适用于所有角色。"
L["Auras_HideUndo"] = "恢复显示"
L["Auras_HideUndoDesc"] = "选择一个已隐藏的法术，使其重新显示在此行中。"
L["Auras_IconSize"] = "图标大小"
L["Auras_IconSizeDesc"] = "更改大小会重建此行。无需重新加载。"
L["Auras_LayoutNote"] = "%s布局的设置。另一种布局有自己的设置。"
L["Auras_MaxDuration"] = "隐藏长于"
L["Auras_MaxDurationDesc"] = "单位为秒。0 表示全部显示。其他任何数值也会隐藏永久光环。"
L["Auras_NoArrangement"] = "此单位没有光环行排列选项。"
L["Auras_NoRows"] = "已变灰，因为 RealUI 没有绘制光环行：HuD 单位框体已关闭（“单位框体”页面）。"
L["Auras_NotEnabled"] = "RealUI_Auras 未启用。请在插件列表中启用它，然后重新加载。"
L["Auras_NotLoaded"] = "RealUI_Auras 未加载或未启用。"
L["Auras_Offset"] = "沿边缘偏移"
L["Auras_OffsetDesc"] = "在框体上方和下方时向右偏移，在框体旁边时向上偏移。"
L["Auras_Placement"] = "你的增益和减益"
L["Auras_PlacementAfterCombat"] = "你的增益和减益的显示位置将在战斗结束后更改。"
L["Auras_PlacementCorner"] = "右上角的暴雪框体"
L["Auras_PlacementDesc"] = "玩家框体上方：RealUI 在玩家框体上方绘制你的减益和增益；“玩家”标签页中对应的行开启时，右上角相应的暴雪框体会变为不可见（那里的图标仍会显示鼠标提示并响应右键点击）。暴雪框体：由它们在右上角显示你的光环，“玩家”标签页中的两行不会绘制。适用于所有角色，立即生效；战斗中则在战斗结束后生效。"
L["Auras_PlacementHuD"] = "玩家框体上方"
L["Auras_Presets"] = "重新应用冷却预设（所有专精）"
L["Auras_PresetsAdded"] = "|cff30d0ffRealUI Auras|r：已添加 %d 个冷却布局。重新加载后显示。"
L["Auras_PresetsDesc"] = "为你职业中缺少 RealUI 冷却管理器布局的每个专精添加该布局，将其设为该专精的当前布局，并开启冷却管理器。仍然存在的名为“RealUI - ...”的布局会保持原样：要恢复 RealUI 的版本，请先在冷却管理器中将其删除。需要重新加载。"
L["Auras_PresetsFailed"] = "[RealUI_Auras] 应用预设失败："
L["Auras_PresetsMergeError"] = "|cffff4444[RealUI_Auras]|r 合并所有专精的冷却布局时出错：%s"
L["Auras_PresetsNothing"] = "|cff30d0ffRealUI Auras|r：每个专精都已有自己的 RealUI 冷却布局。"
L["Auras_PresetsPrompt"] = "RealUI 有适合你专精的冷却布局预设。现在应用吗？"
L["Auras_PresetsReload"] = "冷却布局已应用。现在重新加载界面以启用它们吗？"
L["Auras_PresetsReloadLater"] = "稍后"
L["Auras_PresetsReloadNow"] = "重新加载"
L["Auras_PresetsSkip"] = "跳过"
L["Auras_PreviewFromLeft"] = "按满显示，从左侧开始"
L["Auras_PreviewFromRight"] = "按满显示，从右侧开始"
L["Auras_PreviewHung"] = "%s 为空时：\n从该框底部开始"
L["Auras_PreviewUnder"] = "按满显示；%s\n从此行实际顶端开始"
L["Auras_Private"] = "私有光环"
L["Auras_PrivateDesc"] = "在玩家框体下方以一行六个图标显示暴雪设为私有的光环（首领机制）。由暴雪绘制，RealUI 只负责放置。两种显示位置下均有效。适用于所有角色，立即生效；战斗中则在战斗结束后生效。"
L["Auras_Reset"] = "重置此行"
L["Auras_ResetConfirm"] = "将“%s”的“%s”行恢复为“%s”布局的默认值？"
L["Auras_ResetDesc"] = "将此框中的所有设置恢复为默认值，包括已隐藏的法术，仅限%s布局。另一种布局和其他行保持不变。"
L["Auras_ResetLocked"] = "重置已变灰：此行在此布局中已是默认值。"
L["Auras_ResetNothing"] = "此行在此布局中已是默认值。"
L["Auras_RowsNotDrawn"] = "你的光环目前由右上角的暴雪增益和减益框体显示。只有“你的增益和减益”（“所有光环行”标签页）设为“玩家框体上方”时才会绘制这些光环行。"
L["Auras_Sort"] = "排序方式"
L["Auras_SortDesc"] = "剩余时间：最快结束的光环排在最前，没有时限的排在最后。\n\n我的优先：先显示你自己的光环，再显示其他人的，然后按所选顺序排列。"
L["Auras_SortMineName"] = "我的优先，再按名称"
L["Auras_SortMineTime"] = "我的优先，再按剩余时间"
L["Auras_SortReverse"] = "反转顺序"
L["Auras_SortReverseDesc"] = "将整个顺序反过来：使用“我的优先”排序时，其他人的光环会排在前面，没有时限的光环排在最前。"
L["Auras_SortTime"] = "剩余时间"
L["Auras_SpacingDesc"] = "两个图标边框之间的间隔。"
L["Auras_TargetOfTarget"] = "目标的目标"
L["Auras_TextClassic"] = "右上角和底部居中"
L["Auras_TextCorners"] = "在角落（层数左上，计时右下）"
L["Auras_TextPlacement"] = "层数和计时"
L["Auras_TextPlacementDesc"] = "每个光环行的图标以及图腾计时器上数字的位置，适用于所有单位标签页和两种布局。在角落：层数在左上角，计时在右下角，都紧贴角落，露出更多图标。右上角和底部居中：层数在右上角，计时在底部中间，与早期版本相同。适用于所有角色，立即生效；战斗中光环行则在战斗结束后生效。"
L["Auras_UnitFramesOff"] = "HuD 单位框体已关闭，因此 RealUI 不绘制光环行。"
L["Auras_WizardDesc"] = "应用 RealUI 为你的专精推荐的冷却追踪布局。"
L["Auras_WizardFailed"] = "|cffff4444[RealUI_Auras]|r 应用冷却预设失败：%s"
L["Auras_WizardTitle"] = "冷却布局"
L["Auras_WrapWidth"] = "换排宽度"
L["Auras_WrapWidthDesc"] = "图标超出此宽度时另起一排。0 表示按框体宽度换排。"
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
L["CastBars_ShowSwingGCD"] = "显示公共冷却标记"
L["CastBars_ShowSwingGCDDesc"] = "攻击计时条上的白色标记，位于攻击命中前一个公共冷却时间处。在标记之前使用的技能，到你攻击时公共冷却已经结束。攻击间隔短于公共冷却时不显示标记。下一次攻击时生效。"
L["CastBars_ShowSwingWindows"] = "显示自动射击区间"
L["CastBars_ShowSwingWindowsDesc"] = "远程攻击计时条末端的红色区间：自动射击发射前的最后半秒。计时条处于该区间时请站着不动，移动会推迟射击。在区间之外可以自由移动。施放瞄准射击不会推迟自动射击。攻击间隔不超过半秒时不显示区间。下一次射击时生效。"
L["Chat_Blizzard"] = "游戏自带的聊天设置"
L["Chat_BlizzardNote"] = "RealUI 不保存这两项的副本。它们属于游戏，只有在你更改时才会改变。"
L["Chat_ChannelNames"] = "频道名称"
L["Chat_ChannelNamesDesc"] = "综合、交易等带编号的频道在消息前的写法。已经缩短的行保持简短。[公会]、[小队]和[团队]保持游戏原样。"
L["Chat_ChannelNamesFull"] = "[2. 交易 - 城市]"
L["Chat_ChannelNamesNumber"] = "[2]"
L["Chat_ChannelNamesShort"] = "[2. 交易]"
L["Chat_ClassColors"] = "以职业颜色显示姓名"
L["Chat_ClassColorsAlways"] = "所有聊天"
L["Chat_ClassColorsDesc"] = "按职业为聊天中的玩家姓名着色。"
L["Chat_ClassColorsNever"] = "从不"
L["Chat_ClassColorsPerType"] = "按每种聊天类型的设置"
L["Chat_CopyBoxHint"] = "按 Ctrl+C 复制，按 Esc 关闭"
L["Chat_CopyBoxTitle"] = "网址"
L["Chat_FontFaceDesc"] = "|cffffcc00default|r 使用外观页面上的聊天字体。"
L["Chat_FontNote"] = "仅用于聊天窗口。大小来自显示设置和字体缩放，或聊天标签的菜单。"
L["Chat_FontOutline"] = "描边"
L["Chat_FontOutlineDefault"] = "默认"
L["Chat_WebLinks"] = "网页链接"
L["Chat_WebLinksDesc"] = "点击聊天中的网址，会出现一个小窗口供你复制。RealUI 从不打开网址。游戏保密的消息（例如首领战中）里的网址保持为普通文本。"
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
L["CombatText_BoxIncoming"] = "受到的治疗"
L["CombatText_BoxNotification"] = "闪避的攻击和获得的资源"
L["CombatText_BoxOutgoing"] = "受到的伤害"
L["CombatText_FontFace"] = "字体"
L["CombatText_FontSize"] = "字体大小"
--[[Translation missing --]]
--[[ L["CombatText_MergeHits"] = " [%d Hits]"--]] 
L["Components_ActionBarsDesc"] = "RealUI 的动作条系统。停用后只剩下暴雪默认的动作条。"
L["Components_AurasDesc"] = "在单位框体（玩家、目标、焦点、目标的目标、首领、竞技场）上绘制增益和减益，并应用冷却管理器预设。停用后单位框体不再显示光环；右上角的暴雪框体仍会显示你自己的光环。"
L["Components_ChatDesc"] = "网页链接、简短的频道名称以及聊天窗口的字体。聊天复制按钮属于 RealUI 本身。"
L["Components_CombatTextDesc"] = "RealUI 的滚动战斗文字。停用后不会恢复暴雪的浮动战斗文字：它保持“Combat Text”页面上的设置，默认关闭。"
L["Components_Intro"] = "每个组件都是 RealUI 套件中的一个独立插件。在此关闭组件，等同于在插件列表中为此角色取消勾选它，重新加载界面后生效。"
L["Components_InventoryDesc"] = "分类背包系统。停用后恢复暴雪的背包。"
L["Components_NameplatesDesc"] = "RealUI 的姓名板。停用后恢复暴雪的姓名板。"
L["Components_PageDesc"] = "启用或停用 RealUI 的可选组件插件。"
L["Components_TooltipsDesc"] = "鼠标提示的样式和额外信息。"
L["Components_TrackerDesc"] = "RealUI 对目标追踪栏的增强。"
L["Control_AddonControl"] = "插件控制"
L["Control_Layout"] = "布局控制"
L["Control_LayoutDesc"] = "允许RealUI控制%s的布局设置。"
--[[Translation missing --]]
--[[ L["Control_Position"] = "Control Position"--]] 
--[[Translation missing --]]
--[[ L["Control_PositionDesc"] = "Allow RealUI to control %s's position."--]] 
L["CooldownCount_Expiring"] = "即将结束时间"
L["CooldownCount_ExpiringDesc"] = "冷却剩余时间不超过此秒数时，以即将结束的格式显示。"
L["CooldownCount_MinDuration"] = "最短持续时间"
L["CooldownCount_MinDurationDesc"] = "冷却时间至少达到此秒数时才显示文字。"
--[[Translation missing --]]
--[[ L["Currency_Cycle"] = "<Click> Open currency list, <Alt+Click> Cycle displayed currency"--]] 
--[[Translation missing --]]
--[[ L["Currency_EraseData"] = "<Alt+Click> Erase highlighted character data"--]] 
--[[Translation missing --]]
--[[ L["Currency_TotalMoney"] = "Total money on realm: "--]] 
--[[Translation missing --]]
--[[ L["Currency_UpdatedAbbr"] = "Upd."--]] 
L["DisplaySetup"] = "显示设置"
L["DisplaySetup_Desc"] = "适合你屏幕的预设：界面缩放、字体缩放和 HDR。"
L["DoReloadUI"] = "你需要重载RealUI以使这些改变生效，是否立即重载？"
L["DragFramesDesc"] = "允许自由移动标准界面窗口。关闭后需要重新加载界面。"
L["EditMode_CharacterCopies"] = "账号的布局"
L["EditMode_CharacterDefaults"] = "RealUI 的默认布局"
L["EditMode_CharacterPrompt"] = "此角色自己的编辑模式布局应以什么为起点？\n\n复制账号布局会让所有内容留在现在的位置。之后，在编辑模式中的更改只影响此角色。"
L["EditMode_Intro"] = "RealUI 管理暴雪的编辑模式布局，根据你的显示预设和职责放置系统框体（小地图、增益、聊天、目标追踪等）。"
L["EditMode_NotReady"] = "RealUI 的编辑模式布局|cffff4444尚未就绪|r，因此下方两个选项变灰。请重新加载界面后再试。"
L["EditMode_Page"] = "编辑模式"
L["EditMode_PageDesc"] = "管理 RealUI 与编辑模式布局的整合。"
L["EditMode_PerCharacter"] = "使用角色专用的编辑模式布局"
L["EditMode_PerCharacterDesc"] = "为此角色提供自己的 RealUI 编辑模式布局，而不是整个账号共用的布局。你可以选择以账号布局的副本或 RealUI 的默认布局为起点。\n\n关闭后会删除此角色的两个布局，并恢复使用账号的布局。"
L["EditMode_Reapply"] = "重新应用 RealUI 布局"
L["EditMode_ReapplyDesc"] = "重新启用与你当前职责对应的 RealUI 编辑模式布局。如果该布局不存在，会先创建它；已存在的则原样使用。"
L["EditMode_Status"] = "|cff88ccff当前布局：|r%s\n|cff88ccff布局类型：|r%s"
L["EditMode_TypeAccount"] = "账号"
L["EditMode_TypeCharacter"] = "角色"
L["EventNotifier_Calendar"] = "日历邀请"
L["EventNotifier_Desc"] = "显示事件通知（待处理的日历活动、稀有怪物出现等）"
L["EventNotifier_EnabledDesc"] = "显示日历邀请、公会活动和小地图上稀有怪物的通知。在此开启后，日历会在下一次加载画面之后首次检查。"
L["EventNotifier_Events"] = "事件"
L["EventNotifier_Guild"] = "公会活动"
L["Extras_InstantLoot"] = "立即拾取"
L["Extras_InstantLootDesc"] = "开启自动拾取时，立即拾取所有物品，不显示拾取窗口。\n\n无法拾取的物品（背包已满、栏位被锁定）会留在窗口中，并播放提示音。"
L["Extras_LootMissing"] = "“立即拾取”已变灰，因为 RealUI 的拾取模块没有加载。"
L["FarmList"] = "采集清单"
L["FarmList_Added"] = "%s 已加入采集清单。清单在小地图的采集模式中显示。"
L["FarmList_Desc"] = "在采集模式下，于小地图旁显示一个小清单：你想要的物品，以及背包中有多少。将物品拖放到清单上即可添加，或输入 /farmlist。"
L["FarmList_Empty"] = "将物品拖放到此处"
L["FarmList_Hint"] = "将物品拖放到此处，然后输入想要的数量。对于还没有的物品，请输入 /farmlist、物品的链接或 ID，以及数量。只计算背包中的物品，不包括银行。"
L["FarmList_Removed"] = "%s 已从采集清单中移除。"
L["FarmList_RowHint"] = "左键点击更改数量，右键点击移除。将其他物品拖放到此处即可添加。"
L["FarmList_Unknown"] = "找不到与“%s”对应的物品。请使用它的链接或 ID。"
L["FarmList_Usage"] = "/farmlist <物品链接、ID 或名称> <数量>。数量为 0 时将物品从清单中移除。"
L["Fonts"] = "字体"
L["Fonts_Chat"] = "聊天字体"
--[[Translation missing --]]
--[[ L["Fonts_ChatDesc"] = "This font is used for the chat box and occasionally numbers."--]] 
L["Fonts_Crit"] = "暴击和通知字体"
L["Fonts_Header"] = "标题字体"
L["Fonts_HeaderDesc"] = "这个字体主要用于标题"
L["Fonts_Normal"] = "普通字体"
L["Fonts_NormalDesc"] = "这个字体是大部分UI元素使用的字体，比如鼠标提示，任务和物品。"
L["FrameMover_Desc"] = "调整不受编辑模式管理的其他界面框体的位置。"
L["FrameMover_DisabledNoMove"] = "|cff888888未开启此界面框体的移动功能时不可用。|r"
L["FrameMover_FrameHeader"] = "Frame Mover - 界面框体 - %s"
L["FrameMover_Frames"] = "框体"
L["FrameMover_Help"] = "|cffffcc00框体定位系统|r\n\n|cff88ccff编辑模式|r：魔兽世界内置的布局编辑器，现在管理所有暴雪框体的位置（小地图、增益、聊天、目标追踪、耐久度、载具座位等）。请使用编辑模式调整这些框体的位置。\n\n|cff88ccffFrameMover|r：只处理不属于编辑模式的其他界面框体：区域文字、客服请求状态和错误信息。"
L["FrameMover_UIFrames"] = "界面框体"
L["General_AccountDefaultUsed"] = "“Use the account default”已变灰，因为正在使用账号默认值。"
L["General_Anchor"] = "锚点"
L["General_AnchorFrom"] = "自身锚点"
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
L["General_DisabledByModule"] = "|cff888888%s模块未启用时不可用。|r"
L["General_Down"] = "下"
L["General_Enabled"] = "可用"
--[[Translation missing --]]
--[[ L["General_EnabledDesc"] = "Enable/Disable %s"--]] 
L["General_EnabledModuleDesc"] = "启用/停用%s模块。"
L["General_InvalidParent"] = "%s的父级框体不存在，输入/realadv并进入%s -> %s设定新的父级框体。"
L["General_Left"] = "左"
L["General_Lock"] = "锁定"
L["General_LockDesc"] = "取消勾选即可用鼠标移动。不会保存：重新加载后会再次锁定。"
L["General_LockedBy"] = "“%s”关闭时变灰。"
L["General_LockedByPage"] = "%s关闭时变灰。勾选本页顶部的“可用”即可开启。"
L["General_NeedsReload"] = "需要重新加载界面才能生效。"
--[[Translation missing --]]
--[[ L["General_NoteParent"] = "To find the name of a frame, type /fstack and hover over the frame you want to attach to. Use ALT to cycle the green highlight area"--]] 
L["General_NoteReload"] = "注意：你需要重载插件以使改变生效。"
L["General_NothingDragged"] = "“%s”已变灰，因为此框体没有被手动移动过。"
L["General_OtherLockedBy"] = "“%s”已变灰，因为“%s”已关闭。"
L["General_Position"] = "位置"
L["General_Positions"] = "位置"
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
L["Hearthstone"] = "炉石"
L["Hearthstone_AstralRecall"] = "星界传送（萨满祭司）"
L["Hearthstone_BrewfestReveler"] = "美酒节狂欢者的炉石"
L["Hearthstone_BrokerMatrix"] = "掮灵移位矩阵"
L["Hearthstone_Cosmic"] = "宇宙炉石"
L["Hearthstone_CypherOfRelocation"] = "移位密文"
L["Hearthstone_Dalaran"] = "达拉然炉石"
L["Hearthstone_DarkPortal"] = "黑暗之门"
L["Hearthstone_DeepdwellerEarthen"] = "深居者的土灵炉石"
L["Hearthstone_Dominated"] = "被统御的炉石"
L["Hearthstone_Enlightened"] = "开悟者炉石"
L["Hearthstone_EternalTraveler"] = "永恒旅者的炉石"
L["Hearthstone_EtherealPortal"] = "虚灵之门"
L["Hearthstone_FireEater"] = "吞火者的炉石"
L["Hearthstone_Flame"] = "烈焰炉石"
L["Hearthstone_FlightMasterWhistle"] = "飞行管理员的哨子"
L["Hearthstone_Garrison"] = "要塞炉石"
L["Hearthstone_GreatfatherWinter"] = "冬天爷爷的炉石"
L["Hearthstone_HeadlessHorseman"] = "无头骑士的炉石"
L["Hearthstone_Holographic"] = "全息数字化炉石"
L["Hearthstone_InnkeepersDaughter"] = "旅店老板的女儿"
L["Hearthstone_Kyrian"] = "格里恩炉石"
L["Hearthstone_LunarElder"] = "春节长者的炉石"
L["Hearthstone_Necrolord"] = "通灵领主炉石"
L["Hearthstone_NightFae"] = "法夜炉石"
L["Hearthstone_NobleGardener"] = "复活节的炉石"
L["Hearthstone_NotoriousThread"] = "恶名丝线的炉石"
L["Hearthstone_OhnirWindsage"] = "欧恩伊尔风贤者的炉石"
L["Hearthstone_PathOfTheNaaru"] = "纳鲁之路"
L["Hearthstone_Peddlefeet"] = "匹德菲特的可爱炉石"
L["Hearthstone_Primary"] = "主要炉石"
L["Hearthstone_PrimaryDesc"] = "选择左键点击时使用的炉石"
L["Hearthstone_Secondary"] = "次要炉石"
L["Hearthstone_SecondaryDesc"] = "选择右键点击时使用的炉石"
L["Hearthstone_Settings"] = "炉石设置"
L["Hearthstone_StoneOfTheHearth"] = "炉之石"
L["Hearthstone_Timewalker"] = "时光旅行者的炉石"
L["Hearthstone_TownPortal"] = "城镇传送之书"
L["Hearthstone_Venthyr"] = "温西尔罪碑"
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
L["HuD_UseLarge"] = "宽 HuD"
L["HuD_UseLargeDesc"] = "让单位框体间隔更宽，动作条和施法条略微下移。不会放大任何元素。"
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
L["Infobar_Blocks"] = "信息块"
L["Infobar_BlocksOther"] = "其他插件的信息块"
L["Infobar_BlocksRealUI"] = "RealUI 信息块"
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_DisabledNoBlock"] = "|cff888888此信息块未启用时不可用。|r"
L["Infobar_DisabledNoProgress"] = "|cff888888进度信息块未启用时不可用。|r"
L["Infobar_FontDesc"] = "信息条文字使用的字体。\n\n|cffffcc00default|r 跟随“外观”页面的聊天字体，这是出厂设置。"
L["Infobar_FontSizeDesc"] = "文字大小，单位为磅。\n\n|cffffcc000|r 表示与聊天字体一致，它跟随你的聊天设置和“外观”页面的“字体缩放”。大小以信息条的高度为上限，以免文字被裁切。"
L["Infobar_Lock"] = "锁定信息条"
L["Infobar_LockDesc"] = "取消勾选即可用鼠标移动信息条上的信息块。不会保存：重新加载后会再次锁定。"
L["Infobar_NoProgress"] = "下方的进度信息块关闭时，两个状态条开关会变灰。"
L["Infobar_PageDesc"] = "信息/按钮显示。"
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
L["Inventory_DisabledNoFilter"] = "|cff888888此过滤器未启用时不可用。|r"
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
L["Minimap_AutoHide"] = "自动隐藏/显示"
L["Minimap_AutoHideArenas"] = "竞技场"
L["Minimap_AutoHideIn"] = "在以下场合隐藏"
L["Minimap_Clickthrough"] = "鼠标穿透"
L["Minimap_ClickthroughDesc"] = "在采集模式下，让鼠标点击穿透小地图（小地图不响应鼠标点击）。"
L["Minimap_Desc"] = "功能更强的简约小地图。"
L["Minimap_DisabledNoAutoHide"] = "|cff888888“自动隐藏/显示”未开启时不可用。|r"
L["Minimap_DisabledNoPOI"] = "|cff888888兴趣点显示未开启时不可用。|r"
L["Minimap_FarmMode"] = "采集模式"
L["Minimap_GapDesc"] = "各个信息元素之间的间隔。"
L["Minimap_Gatherer"] = "Gatherer 切换"
L["Minimap_GathererDesc"] = "如果安装了 Gatherer，RealUI 会在非采集模式下自动关闭 Gatherer 的小地图图标和 HUD，并在采集模式下开启它们。\n\n|cff888888未安装 Gatherer 时不可用。|r"
L["Minimap_GathererMissing"] = "“Gatherer 切换”已变灰，因为没有安装 Gatherer 插件。"
L["Minimap_HideAddonBox"] = "隐藏插件按钮"
L["Minimap_HideAddonBoxDesc"] = "信息条的插件信息块开启时，隐藏小地图的插件按钮。取消勾选可同时显示两者。"
L["Minimap_HideButtons"] = "隐藏小地图按钮"
L["Minimap_HideButtonsDesc"] = "将附着在小地图上的按钮移到小地图下方，鼠标悬停时显示。"
L["Minimap_HideDiel"] = "隐藏昼夜标志"
L["Minimap_HideDielDesc"] = "信息条的时钟以图标显示昼夜时，隐藏小地图的昼夜标志。取消勾选可同时显示两者。"
L["Minimap_HidePOI"] = "隐藏兴趣点图标"
L["Minimap_Information"] = "信息"
L["Minimap_Location"] = "地点名称"
L["Minimap_LocationDesc"] = "在小地图下方显示你当前所在地点的名称。"
L["Minimap_MoveToEditMode"] = "由编辑模式放置小地图"
L["Minimap_PlacedByEditMode"] = "小地图的位置和大小由编辑模式决定。打开编辑模式，点击小地图框，拖动它并设置其大小。位置和大小属于当前的编辑模式布局，因此非 RealUI 的布局会按自己的方式放置小地图。"
L["Minimap_PlacedByRealUI"] = "RealUI 按下方的选项放置小地图。也可以交给编辑模式：此后由它决定小地图的位置和大小，这些选项会消失。"
L["Minimap_POI"] = "兴趣点"
L["Minimap_POIEnabledDesc"] = "开启/关闭在小地图上显示兴趣点图标。"
L["Minimap_POIFade"] = "边缘淡化"
L["Minimap_POIFadeDesc"] = "图标超出小地图边缘时淡化显示。"
L["Minimap_POIGeneral"] = "常规设置"
L["Minimap_POIIcons"] = "图标设置"
L["Minimap_POIWatched"] = "仅追踪的任务"
L["Minimap_POIWatchedDesc"] = "仅为已追踪的任务显示兴趣点图标。"
L["Minimap_PositionScope"] = "位置保存范围"
L["Minimap_PositionScopeDesc"] = "“按角色”为每个角色分别保存位置。“所有角色”则在整个账号中共用一个位置。"
L["Minimap_QueueEye"] = "队列之眼"
L["Minimap_QueueEyeBlizzard"] = "暴雪（编辑模式）"
L["Minimap_QueueEyeCorner"] = "小地图角落"
L["Minimap_QueueEyeDesc"] = "队伍查找器眼睛图标的位置。小地图角落：停靠在小地图的内侧角落。暴雪：游戏自带的位置，可以在编辑模式中移动。"
L["Minimap_ScopeAll"] = "所有角色"
L["Minimap_ScopeCharacter"] = "按角色"
L["Minimap_ShowTracking"] = "在采集模式下显示追踪按钮"
L["Minimap_SizeDesc"] = "注意：角色移动后，小地图才会刷新以适应新的大小。"
L["MirrorBar"] = "计时条"
L["MirrorBar_Desc"] = "显示呼吸、疲劳和假死。"
L["MirrorBar_EnabledDesc"] = "用 RealUI 的计时条取代暴雪的呼吸、疲劳和假死计时条。关闭后需要重新加载界面，暴雪的计时条才会恢复。"
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "调整角色周围法术警报的大小。"
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Overview_AddonControlDesc"] = "RealUI 可以为哪些其他插件提供配置，以及用于重置它们的按钮。"
L["Overview_Intro"] = "RealUI 的每项设置在左侧列表中都有对应的页面。角色周围相关的页面在 |cff88ccff/realui|r 从屏幕顶部滑出的设置条上也有按钮。|cff88ccff/realadv|r 打开此页面。"
L["Overview_MovedWithMouse"] = "|cffffcc00用鼠标移动，不在此处设置|r\n\n信息条解锁时的信息块、可拖动的背包、可拖动的暴雪窗口，以及用鼠标右键拖动的任务物品按钮。"
L["Overview_PageActionBars"] = "动作条及其堆叠方式"
L["Overview_PageAppearance"] = "颜色、字体、界面缩放和窗口美化"
L["Overview_PageAuras"] = "单位框体上的增益和减益；冷却管理器"
L["Overview_PageCastBars"] = "你的施法条，以及目标和焦点的施法条"
L["Overview_PageChat"] = "网页链接、频道名称、聊天字体、时间戳和职业颜色"
L["Overview_PageClassResource"] = "连击点、符文和其他职业资源"
L["Overview_PageCombatText"] = "滚动的伤害和治疗数字"
L["Overview_PageComponents"] = "开启或关闭 RealUI 自己的插件"
L["Overview_PageExtras"] = "冷却数字、事件通知、呼吸条和特殊能量条、屏幕保护、立即拾取"
L["Overview_PageFrames"] = "编辑模式布局、拖动窗口、区域文字和错误信息"
L["Overview_PageHuD"] = "角色周围内容的布局、大小和位置；法术警报"
L["Overview_PageInfobar"] = "显示时钟、耐久度、货币和其他信息块的信息条"
L["Overview_PageInventory"] = "背包、银行及其过滤器"
L["Overview_PageMinimap"] = "小地图及其周围的内容"
L["Overview_PageNameplates"] = "游戏世界中敌人和友方头顶的血条"
L["Overview_PageProfiles"] = "哪些设置属于哪个专精；导出和导入"
L["Overview_PageSystems"] = "模块状态、性能和诊断"
L["Overview_PageTooltips"] = "鼠标提示显示什么、在哪里打开"
L["Overview_PageTracker"] = "任务追踪栏渐隐、任务数量和任务物品按钮"
L["Overview_PageUnitFrames"] = "玩家、目标、焦点、小队、团队、首领和竞技场框体"
L["Overview_Scope"] = "|cffffcc00设置为谁保存|r\n\n|cff88ccff按布局|r：DPS/T 和治疗布局各自保存，适用于使用该布局的所有角色。布局由你的专精决定。HuD、单位框体、Cast Bars、动作条、“光环”页面的各行、Infobar、小地图、Frame Mover 以及“附加功能”的大部分内容都是如此。在一种布局中关闭的模块，在另一种布局中仍然开启。\n|cff88ccff按职业|r：Class Resource。\n|cff88ccff按角色|r：组件、目标追踪、编辑模式布局、正在使用哪种布局，以及背包的位置。小地图的位置按角色保存或由所有角色共用，可在其页面上选择。\n|cff88ccff所有角色|r：姓名板、Tooltips、Combat Text、Inventory、Link Layouts、拖动窗口、立即拾取，以及外观（除非你在“配置”页面将其配置与布局关联）。"
L["Overview_WhatIsWhere"] = "|cffffcc00各页面内容|r"
L["Pages_AroundCharacter"] = "角色周围"
L["Pages_Auras"] = "光环"
L["Pages_AurasOff"] = "屏幕右上角的暴雪增益和减益框体显示你自己的效果。目标、焦点、目标的目标、首领和竞技场框体不显示光环。"
L["Pages_BuildError"] = "由于 %s 出错，无法生成此页面。"
L["Pages_Components"] = "组件"
L["Pages_Extras"] = "附加功能"
L["Pages_Frames"] = "框体与位置"
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "姓名板"
L["Pages_NotInstalled"] = "%s 未安装。"
L["Pages_Off"] = "%s 已关闭。请在“组件”页面或插件列表中开启它，然后重新加载。"
L["Pages_OffCharacter"] = "%s 在此角色上已关闭。请在“组件”页面中开启它，然后重新加载。"
L["Pages_OpenComponents"] = "打开“组件”"
L["Pages_Overview"] = "概览"
L["Pages_Profiles"] = "配置"
L["Pages_RealUI"] = "RealUI 本身"
L["Pages_RestOfScreen"] = "屏幕其他部分"
L["Pages_StandingDown"] = "%s 处于待机状态，因为另一个插件在做它的工作。要使用它，请在插件列表中关闭那个插件并重新加载。"
L["Pages_Systems"] = "系统"
L["Pages_Tracker"] = "目标追踪"
L["Patch_DoApply"] = "是否愿意应用最新的RealUI设置？"
L["Patch_MiniPatch"] = "RealUI小型补丁"
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_BarsScope"] = "动作条配置范围"
L["Profiles_BarsScopeDesc"] = "|cff88ccff动作条配置范围|r\n\nRealUI_ActionBars 在 RealUI_ActionBarsDB 中保存自己的配置。关联此范围后，每次联动切换时，动作条配置都会与 Core 和 Skins 范围一起切换。\n\n点击下方按钮打开动作条设置，可单独设置各个动作条。"
L["Profiles_BarsScopeWarning"] = "|cffff8800请在“配置”页面（左侧列表中）创建和切换配置，不要在此操作。|r"
L["Profiles_Coordinated"] = "联动切换配置"
L["Profiles_CoordinatedDesc"] = "|cffffcc00切换所有已关联的范围|r\n选择一个配置并点击“全部切换”，即可一次更改 Core、Skins 和动作条配置。只有开启了关联开关的范围才会参与。"
L["Profiles_CoreScope"] = "Core 配置范围"
L["Profiles_CoreScopeDesc"] = "|cff88ccffCore 配置范围|r\n\n控制 RealUI 的主要配置。其中包括信息条设置、FrameMover 位置、模块开关、HuD 设置以及所有其他核心设置。\n\n更换专精时可以自动切换配置。"
L["Profiles_Create"] = "创建新配置"
L["Profiles_CreateDesc"] = "输入名称并按回车键，在所有已关联的范围中创建新配置。"
L["Profiles_Delete"] = "删除配置"
L["Profiles_DeleteConfirm"] = "确定要在所有范围中删除此配置吗？"
L["Profiles_Deleted"] = "|cff00ff00RealUI Profiles：|r已删除配置“%s”%s。"
L["Profiles_DeleteDesc"] = "选择要删除的配置。它会从所有包含它的范围（Core、动作条和 Skins）中删除。内置的 RealUI 和 RealUI-Healing 配置无法删除，在任何范围中正在使用的配置也无法删除。"
L["Profiles_ExportAll"] = "导出所有已关联的配置"
L["Profiles_ExportAllDesc"] = "将所有已关联范围的配置导出为一个合并的文本字符串。"
L["Profiles_ExportBars"] = "导出动作条"
L["Profiles_ExportBarsDesc"] = "将当前的动作条配置导出为可复制的文本字符串。"
L["Profiles_ExportCore"] = "导出 Core"
L["Profiles_ExportCoreDesc"] = "将当前的 Core 配置导出为可复制的文本字符串。"
L["Profiles_ExportFailed"] = "导出失败：%s"
L["Profiles_ExportImport"] = "导出/导入"
L["Profiles_ExportImportDesc"] = "|cffffcc00导出和导入配置|r\n\n将你的配置数据导出为可分享的文本字符串，或导入其他用户的配置。导出的文本可以放心粘贴到聊天、论坛或 Discord 中。"
L["Profiles_ExportSkins"] = "导出 Skins"
L["Profiles_ExportSkinsDesc"] = "将当前的 Skins 配置导出为可复制的文本字符串。"
L["Profiles_ExportString"] = "导出字符串"
L["Profiles_ExportStringDesc"] = "复制此字符串即可分享你的配置。点击上方的导出按钮生成。"
L["Profiles_Import"] = "导入"
L["Profiles_ImportDesc"] = "验证粘贴的导出字符串，并将其导入当前配置。\n先粘贴字符串并点击文本框以外的地方，然后点击“导入”。"
L["Profiles_ImportDone"] = "|cff00ff00RealUI Profiles：|r导入成功。已导入的范围：%s"
L["Profiles_ImportEmpty"] = "|cffff4444RealUI Profiles：|r没有提供导入字符串。请粘贴字符串，点击文本框以外的地方，然后点击“导入”。"
L["Profiles_ImportError"] = "|cffff4444RealUI Profiles：|r导入出错：%s"
L["Profiles_ImportFailed"] = "|cffff4444RealUI Profiles：|r导入失败：%s"
L["Profiles_ImportString"] = "导入字符串"
L["Profiles_ImportStringDesc"] = "在此粘贴 RealUI 导出字符串，然后点击“导入”应用它。"
L["Profiles_LinkActionBars"] = "关联动作条范围"
L["Profiles_LinkActionBarsDesc"] = "开启后，联动切换时动作条配置（RealUI_ActionBars）会与 Core 配置一起切换。\n\n默认：开启（动作条通常随专精变化）。"
L["Profiles_LinkSkins"] = "关联 Skins 范围"
L["Profiles_LinkSkinsDesc"] = "开启后，联动切换时 Skins 配置会与 Core 配置一起切换。\n\n默认：关闭（各专精通常共用同一外观）。"
L["Profiles_NothingToDelete"] = "“删除配置”已变灰，因为没有可删除的配置：RealUI、RealUI-Healing 和正在使用的配置始终保留。"
L["Profiles_OpenBars"] = "打开动作条设置"
L["Profiles_OpenBarsDesc"] = "打开 RealUI ActionBars 的设置。"
L["Profiles_Profile"] = "配置"
L["Profiles_ProfileDesc"] = "为所有已关联的范围选择目标配置。"
L["Profiles_ScopeLinks"] = "范围关联开关"
L["Profiles_ScopeLinksDesc"] = "决定哪些配置范围参与联动切换以及由 DualSpec 触发的切换。"
L["Profiles_SkinsScope"] = "Skins 配置范围"
L["Profiles_SkinsScopeDesc"] = "|cff88ccffSkins 配置范围|r\n\n控制保存在 RealUI_SkinsDB 中的外观设置：框体颜色、按钮颜色、字体、界面缩放和插件皮肤开关。\n\nSkins 配置通常由各专精共用，因为外观偏好很少随专精改变。"
L["Profiles_SkinsScopeMissing"] = "|cff88ccffSkins 配置范围|r\n\nRealUI_Skins 当前未加载，无法管理 Skins 配置。"
L["Profiles_SpecMapping"] = "DualSpec 对应"
L["Profiles_SpecMappingAssign"] = "为%s（%s）指定一个 Core 配置。"
L["Profiles_SpecMappingDesc"] = "|cffffcc00专精 → 配置对应|r\n\n为你的每个专精指定一个 Core 配置。更换专精时，RealUI 会切换到指定的配置。"
L["Profiles_SwitchAll"] = "全部切换"
L["Profiles_SwitchAllDesc"] = "将所有已关联的范围切换到所选配置。"
L["Queue"] = "队列"
L["Queue_InQueue"] = "排队中"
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
L["Repair_AskAbove"] = "超过时询问（金币）"
L["Repair_AskAboveDesc"] = "修理费用超过此金币数时，先询问再修理。0 表示不会因金额大小而询问；看起来异常的费用始终会询问。"
L["Repair_Automatic"] = "自动修理"
L["Repair_AutomaticDesc"] = "与提供修理的商人对话时，修理你的所有装备。"
L["Repair_GuildFunds"] = "使用公会资金"
L["Repair_GuildFundsDesc"] = "公会给你的额度足以支付费用时，使用公会银行修理；否则使用你自己的金钱。"
L["Repair_Header"] = "自动修理"
L["Repair_MammothAlliance"] = "旅行者的苔原猛犸象（联盟）"
L["Repair_MammothHorde"] = "旅行者的苔原猛犸象（部落）"
L["Repair_Mount"] = "修理坐骑"
L["Repair_MountDesc"] = "选择右键点击耐久度信息块时召唤的修理坐骑"
L["Repair_Settings"] = "耐久度设置"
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
L["Scope_AccountWide"] = "账号通用。"
L["Scope_Appearance"] = "正在使用的 Skins 配置。所有角色共用一个，除非你在“配置”页面将它与布局关联。保存在别处的选项会另行说明。"
L["Scope_Auras"] = "此账号的所有角色。每个单位标签页中的光环行按 DPS/T 和治疗布局分别保存。"
L["Scope_Character"] = "此角色。"
L["Scope_Class"] = "你的所有该职业角色，两种布局通用。“可用”仅为%s布局保存。"
L["Scope_ControlAccount"] = "为所有角色保存。"
L["Scope_ControlCharacter"] = "仅为此角色保存。"
L["Scope_ControlMinimap"] = "按上方“位置保存范围”的选择保存。"
L["Scope_ControlPerLayout"] = "按布局分别保存。"
L["Scope_Extras"] = "%s布局，适用于使用它的每个角色。另一种布局有自己的设置。标有“账号通用”的开关为所有角色保存。"
L["Scope_Frames"] = "Frame Mover：%s布局，适用于使用它的每个角色。编辑模式：此角色。可拖动框体：所有角色。"
L["Scope_HuD"] = "%s布局，适用于使用它的每个角色。另一种布局有自己的设置。布局和两个编辑模式布局为此角色保存，“Link Layouts”为所有角色保存。"
L["Scope_Inventory"] = "此账号的所有角色，两种布局通用。背包拖动后的位置为此角色保存。"
L["Scope_Layout"] = "%s布局，适用于使用它的每个角色。另一种布局有自己的设置。"
L["Scope_LayoutMixed"] = "%s布局，适用于使用它的每个角色。另一种布局有自己的设置。保存在别处的选项会另行说明。"
L["Scope_Minimap"] = "%s布局，适用于使用它的每个角色。另一种布局有自己的设置。小地图的位置另行保存：见“Position”标签页。"
L["Scope_Overview"] = "此页没有内容。其他每个页面都以这样一行开头；各说法的含义见下文。"
L["Scope_Profiles"] = "配置由所有角色共用。每个专精使用哪个配置以及关联开关，为此角色保存。"
L["Scope_SavedFor"] = "|cffffcc00保存范围：|r%s"
L["Scope_Systems"] = "模块开关和性能监视：%s布局，适用于使用它的每个角色。GC 模式：随 Skins 配置保存，适用于所有角色，除非它与布局关联。"
L["ScreenSaver"] = "屏幕保护"
L["ScreenSaver_CombatWarning"] = "战斗警告"
L["ScreenSaver_CombatWarningDesc"] = "暂离时进入战斗，播放警告音效。"
L["ScreenSaver_Desc"] = "你处于暂离状态时使屏幕变暗。"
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
L["Systems_Actions"] = "操作"
L["Systems_Compatibility"] = "兼容性"
L["Systems_CompatibilityCheck"] = "兼容性检查"
L["Systems_CompatibilityManager"] = "兼容性管理"
L["Systems_CompatibilityNone"] = "未发现兼容性问题"
L["Systems_CompatibilityRun"] = "检查兼容性"
L["Systems_Deployment"] = "安装"
L["Systems_DeploymentValidator"] = "安装检查"
L["Systems_Desc"] = "设置 RealUI 的高级系统，包括模块、性能监视、配置和布局。"
L["Systems_DisplayCurrent"] = "当前显示"
L["Systems_DisplayNone"] = "屏幕：%dx%d\n未设置显示预设"
L["Systems_DisplayOpen"] = "打开显示设置"
L["Systems_DisplayOpenDesc"] = "打开显示预设选择窗口，更改分辨率、缩放和 HDR 设置"
L["Systems_DisplayText"] = "屏幕：%dx%d\n预设：%s\n颜色模式：%s\n缩放：%.2g  |  字体：%.2g"
L["Systems_GCCombat"] = "战斗暂停 — 战斗中停用 GC，战斗后进行清理。内存占用高时有风险"
L["Systems_GCDefault"] = "默认 — 标准的 Lua GC 行为，偶尔可能造成较长的停顿"
L["Systems_GCDesc"] = "控制 Lua 垃圾回收器的运行方式。它会影响内存清理造成的微卡顿。更改立即生效，并在下次登录后保留。"
L["Systems_GCHeader"] = "垃圾回收调校"
L["Systems_GCMemory"] = "当前插件内存：%.1f MB"
L["Systems_GCMode"] = "GC 模式"
L["Systems_GCModeDesc"] = "平滑：更小、更频繁的 GC 过程（最适合大多数用户）。\n默认：标准的 Lua 行为，内存占用高时可能造成 30-80ms 的停顿。\n战斗暂停：战斗中完全停止 GC — 战斗中没有 GC 卡顿，但内存会不受限制地增长。插件内存超过 500MB 时请谨慎使用。"
L["Systems_GCNote"] = "|cffffcc00注意：|r如果使用很多插件（500MB 以上），建议选择“平滑”。“战斗暂停”会在战斗结束时一次性回收所有积累的垃圾，可能造成明显卡顿。"
L["Systems_GCShared"] = "|cffffcc00共用设置：|r此设置与 Aurora 的设置一起保存，以后不使用 RealUI 而单独使用 Aurora 时仍然有效。"
L["Systems_GCSmooth"] = "平滑（推荐） — 频繁的小型 GC 过程，减少严重卡顿"
L["Systems_GCTuning"] = "GC 调校"
L["Systems_Header"] = "高级系统设置"
L["Systems_LayoutCurrent"] = "当前布局"
L["Systems_LayoutDPSTank"] = "DPS/T 布局"
L["Systems_LayoutHealing"] = "治疗布局"
L["Systems_LayoutManager"] = "布局管理"
L["Systems_LayoutSwitch"] = "切换布局"
L["Systems_LayoutText"] = "布局：%d - %s"
L["Systems_LayoutToggle"] = "切换到另一布局"
L["Systems_ModuleActionBars"] = "动作条布局"
L["Systems_ModuleCooldownCount"] = "冷却计数"
L["Systems_ModuleCounts"] = "已初始化：%s\n模块总数：%d\n已启用：%d\n已停用：%d"
L["Systems_ModuleEventNotifier"] = "事件通知"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleFramework"] = "模块框架"
L["Systems_ModuleList"] = "已注册的模块"
L["Systems_ModuleLoot"] = "拾取窗口"
L["Systems_ModuleOff"] = "%s：关闭。请在 %s 更改。"
L["Systems_ModuleOn"] = "%s：开启。请在 %s 更改。"
L["Systems_ModuleSpellAlerts"] = "法术警报"
L["Systems_ModuleState"] = "类型：%s\n状态：%s"
L["Systems_ModuleWorldMarker"] = "世界标记按钮"
L["Systems_OpenPage"] = "打开其页面"
L["Systems_PerformanceMonitor"] = "性能监视"
L["Systems_Profiles"] = "配置系统"
L["Systems_ProfilesMoved"] = "|cffffcc00配置管理已移走|r\n\n打开 |cff88ccff配置|r 页面，可管理 Core、Skins 和动作条配置、DualSpec 对应、范围关联开关以及导出/导入。"
L["Systems_Statistics"] = "当前统计"
L["Systems_StatisticsNone"] = "没有可用的性能数据"
L["Systems_StatisticsText"] = "内存：%.2f MB（峰值：%.2f MB）\nCPU：%.2f ms（峰值：%.2f ms）\n帧数：%.1f FPS（最低：%.1f FPS）"
L["Systems_Validation"] = "验证状态"
L["Systems_ValidationFailed"] = "验证失败："
L["Systems_ValidationPassed"] = "验证通过！"
L["Systems_ValidationRun"] = "运行验证"
L["Systems_ValidationText"] = "已验证：%s\n已通过：%s\n错误：%d\n警告：%d"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorAnchor"] = "锚定到鼠标指针"
L["Tooltips_CursorAnchorDesc"] = "默认鼠标提示跟随鼠标指针：游戏世界中的单位和物体、单位框体以及动作按钮（仅当游戏的 UberTooltips 设置开启时；该设置默认开启）。自行定位的鼠标提示，例如地图标记和背包物品的提示，保持原位。\n\n|cff888888关闭时保持默认的鼠标提示位置，由编辑模式的“HUD提示信息”决定。|r"
L["Tooltips_CursorOff"] = "“锚定到鼠标指针”关闭时，“方向”和偏移会变灰。"
L["Tooltips_CursorSide"] = "方向"
L["Tooltips_CursorSideDesc"] = "鼠标提示在指针的哪一侧打开。"
L["Tooltips_CursorXDesc"] = "相对于鼠标指针的水平偏移。"
L["Tooltips_CursorYDesc"] = "相对于鼠标指针的垂直偏移。"
L["Tooltips_EnemyForces"] = "敌方部队"
--[[Translation missing --]]
--[[ L["Tooltips_ShowIDs"] = "Show object IDs"--]] 
L["Tooltips_ShowIDsDesc"] = "物品、法术、光环和生物的 ID，以及地图、任务日志和目标追踪栏中任务的 ID。游戏隐藏 ID 时不显示。"
--[[Translation missing --]]
--[[ L["Tooltips_ShowRealm"] = "Show realm names"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_ShowTitles"] = "Show player titles"--]] 
L["Tracker_BossFade"] = "首领战中淡出"
L["Tracker_BossFadeDesc"] = "从开怪到首领战结束，追踪栏一直淡出，适用于任何副本和野外。史诗钥石地下城中不会淡出，因为追踪栏显示计时器。"
L["Tracker_CombatFade"] = "进出战斗时渐隐"
L["Tracker_CombatFadeDesc"] = "根据战斗、目标和生命值状态，让追踪栏使用下方的不透明度。"
L["Tracker_Conflict"] = "|cffff6600RealUI Tracker：|r已停用 — 与 %s 冲突。要使用 RealUI Tracker，请卸载它。"
L["Tracker_Context"] = "场合"
L["Tracker_Desc"] = "让暴雪的目标追踪栏在战斗、首领战和所选副本类型中淡出，添加任务物品按钮，并显示任务数量、任务日志容量以及可交付的任务。\n\n在别处设置：追踪栏的位置和高度在暴雪的编辑模式中，外观由“外观”页面的“美化目标追踪栏”决定，物品按钮的按键在“快捷键 > 插件 > RealUI Tracker”中。"
L["Tracker_Display"] = "显示"
L["Tracker_FadeFriendly"] = "友方目标"
L["Tracker_FadeHostile"] = "敌方目标"
L["Tracker_FadeHurt"] = "受伤/能量不足"
L["Tracker_Hide"] = "在副本中隐藏"
L["Tracker_HideDesc"] = "在下方所选的副本类型中自动隐藏追踪栏。"
L["Tracker_HideIn"] = "在以下副本中隐藏追踪栏："
L["Tracker_HideNote"] = "在这些副本类型中追踪栏会完全淡出，离开后恢复。它所在的位置仍可点击，包括任务物品按钮。"
L["Tracker_ItemButton"] = "物品按钮"
L["Tracker_ItemButtonBinding"] = "使用最近的任务物品"
L["Tracker_ItemButtonDrag"] = "右键拖动可移动"
L["Tracker_ItemButtonNote"] = "左键点击或使用按键即可使用物品。右键拖动可移动按钮。按键在“快捷键 > 插件 > RealUI Tracker”中设置。战斗中所做的更改在战斗结束后生效。"
L["Tracker_ItemButtonResetDesc"] = "将按钮放回默认位置。"
L["Tracker_ItemButtonShow"] = "显示任务物品按钮"
L["Tracker_ItemButtonShowDesc"] = "为最近任务的可用物品显示一个按钮；如果重点追踪的任务有可用物品，则优先显示它。"
L["Tracker_Mouseover"] = "鼠标悬停显现"
L["Tracker_MouseoverOpacity"] = "淡出时的不透明度"
L["Tracker_MouseoverReveal"] = "鼠标悬停时显现"
L["Tracker_MouseoverRevealDesc"] = "非战斗时让追踪栏保持淡出，直到鼠标移到它上面。"
L["Tracker_QuestCapacity"] = "任务日志容量"
L["Tracker_QuestCapacityDesc"] = "在追踪栏顶部标题中显示任务日志已用多少，例如 12/35。距上限三个以内为橙色，已满为红色。"
L["Tracker_QuestCount"] = "任务数量"
L["Tracker_QuestCountDesc"] = "在每个模块标题中显示已追踪项目的数量。"
L["Tracker_QuestNumber"] = "任务 %d"
L["Tracker_TurnInColor"] = "可交付颜色"
L["Tracker_TurnInColorDesc"] = "以绿色显示可交付任务的标题。"
L["Tracker_Wowhead"] = "Wowhead 链接"
L["Tracker_WowheadDesc"] = "在追踪栏和任务日志的任务右键菜单中添加“Wowhead 链接”。"
L["Tracker_WowheadHint"] = "Ctrl+C 复制，Esc 关闭"
L["Tracker_WowheadMenu"] = "Wowhead 链接"
L["Tutorial_Components"] = "模块化组件"
L["Tutorial_ComponentsText"] = "RealUI 由多个独立插件组成：动作条、姓名板、背包、鼠标提示、任务追踪等。\n\n• 在 |cffffcc00/realadv|r > 组件 中可以逐个开启或关闭。\n• 如果想用其他插件实现同样的功能，请关闭对应的组件。\n• 在那里的更改需要重新加载界面。"
L["Tutorial_Finish"] = "教程完成！"
L["Tutorial_FinishText"] = "可以先试试这些：\n\n• 在 |cffffcc00/realui|r 设置条上勾选“%s”，即可拖动 HuD 的框体。完成后取消勾选。\n• |cffffcc00/rab bind|r：将鼠标指向动作按钮并按下一个键，即可绑定。\n• |cffffcc00/realui display|r：适合你屏幕的界面缩放和文字大小。\n\n|cffffcc00/tutorial|r 可再次打开此窗口，|cffffcc00/tutorial help|r 显示更多命令。"
L["Tutorial_Help"] = "设置提示"
L["Tutorial_HelpText"] = "• |cffffcc00/realui setup|r：重新进行初始设置。\n• |cffffcc00/realui display|r：适合你屏幕的界面缩放和文字大小。\n• |cffffcc00/realui newdefaults|r：查看有变化的默认设置，并选择想要的。\n• |cffffcc00/realui editmode reset|r：重建 RealUI 的两个编辑模式布局。\n• |cffffcc00/realui reset|r：重新开始；会询问要重置什么。\n• |cffffcc00/rab|r 和 |cffffcc00/rnp|r：动作条和姓名板的设置。\n• |cffffcc00/rab bind|r：指向按钮来绑定按键。\n• |cffffcc00/rl|r：重新加载界面。"
L["Tutorial_Interface"] = "界面概览"
L["Tutorial_InterfaceText"] = "• 角色周围的 HuD 显示你和目标的生命值、能量、施法条、增益和减益效果。\n• 动作条位于 HuD 下方和屏幕侧边。\n• 信息条位于屏幕底部边缘：时钟、耐久度、货币等。将鼠标指向一个区块可查看详情。\n• 小地图位于左上角。"
L["Tutorial_Layouts"] = "布局系统"
L["Tutorial_LayoutsText"] = "RealUI 有两种布局：%s和%s。\n\n• 布局会随你的专精切换。\n• 每种布局各自保存位置和大小，因此请调整你当前使用的布局。\n• |cffffcc00/layoutswitch 1|r 和 |cffffcc00/layoutswitch 2|r 可手动切换。"
L["Tutorial_Welcome"] = "欢迎使用 RealUI！"
L["Tutorial_WelcomeText"] = "RealUI 取代了游戏的大部分界面。用两个命令即可打开设置：\n\n• |cffffcc00/realui|r 打开设置条。每个图标打开对应的页面。\n• |cffffcc00/realadv|r 打开包含所有设置的窗口。“概览”页面说明了各项设置的位置。\n\n大多数更改会立即生效。如果需要重新加载，RealUI 会在你关闭窗口时询问。"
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
