local _, private = ...

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L

if RealUI.locale == "koKR" then

-- cf-localization: locale="koKR", format="lua_additive_table", handle-unlocalized="comment"
--[[Translation missing --]]
--[[ L["ActionBars_ActionBarsDesc"] = "Modify the position and size of the Action Bars."--]] 
L["ActionBars_BarPlacementDesc"] = "|cffffcc00HuD Layout|r: 단축바 1-5를 \"Center bars\", \"Side bars\", \"단축바 순서 뒤집기\", \"위쪽 단축바 세로 위치\"로 배치하며 HuD를 따라갑니다.\n\n|cffffcc00Free|r: 단축바 1-5를 하나씩 직접 배치하며, 놓은 자리에 그대로 있습니다. 처음 \"Free\"로 바꾸면 모든 단축바가 제자리에 있고, 되돌리면 \"HuD Layout\"으로 돌아가며 내 위치는 다음에 \"Free\"로 바꿀 때까지 보관됩니다."
L["ActionBars_BarsOff"] = "RealUI ActionBars가 실행 중이 아니어서 배치할 행동 단축바가 없으므로 비활성화되었습니다."
--[[Translation missing --]]
--[[ L["ActionBars_Center"] = "Center"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_CenterDesc"] = "Adjust the location of the three center action bars."--]] 
--[[Translation missing --]]
--[[ L["ActionBars_CenterOption"] = "%d Center - %d Bottom"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_EAB"] = "Extra Action Button"--]] 
L["ActionBars_FreeLayoutNote"] = "\"Center bars\", \"Side bars\", \"단축바 순서 뒤집기\", \"위쪽 단축바 세로 위치\"는 값을 유지하며 \"Bar Placement\"를 \"HuD Layout\"으로 되돌리면 다시 적용됩니다."
L["ActionBars_FreeOnly"] = "\"Bar Placement\"가 \"HuD Layout\"인 동안에는 초기화 및 복사 버튼이 비활성화됩니다. 이 버튼들은 \"Free\" 위치에만 적용됩니다."
--[[Translation missing --]]
--[[ L["ActionBars_Move"] = "Move %s"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_MoveDesc"] = "Check to allow RealUI to control the position of the %s."--]] 
L["ActionBars_NagaBar"] = "단축바 6 (Razer Naga)"
L["ActionBars_NagaBarDesc"] = "두 레이아웃 모두에서 행동 단축바 6을 켜거나 끕니다. Razer Naga처럼 옆 버튼이 많은 마우스를 위한 3개씩 4줄, 12개 버튼입니다. 옮기기 전까지는 가운데 단축바 바로 오른쪽에 있습니다. 단축바 7과 8은 추가 단축바이며 이 페이지에 각각의 스위치가 있습니다."
L["ActionBars_NagaBarElsewhere"] = "\"Layout\" 탭의 \"%s\"(으)로 켜거나 끕니다."
L["ActionBars_NagaBarWizard"] = "%s, 버튼 3개씩 4줄"
L["ActionBars_OrderDown"] = "단축바 1-2-3"
L["ActionBars_OrderUp"] = "단축바 3-2-1"
--[[Translation missing --]]
--[[ L["ActionBars_Pet"] = "Pet Bar"--]] 
L["ActionBars_ReverseOrder"] = "단축바 순서 뒤집기"
L["ActionBars_ReverseOrderDesc"] = "주 단축바를 위에서부터 1-2-3 대신 3-2-1로 쌓아 단축바 1이 가장 아래에 옵니다."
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
L["ActionBars_TopVertical"] = "위쪽 단축바 세로 위치"
--[[Translation missing --]]
--[[ L["Alert_CantOpenInCombat"] = "Cannot open RealUI Configuration while in combat."--]] 
--[[Translation missing --]]
--[[ L["Alert_CombatLockdown"] = "Combat Lockdown"--]] 
--[[Translation missing --]]
--[[ L["Alert_WaitCombatLockdown"] = "Combat restrictions are active. The UI will be updated when out of combat."--]] 
L["AltPowerBar"] = "보조 자원 바"
L["AltPowerBar_Desc"] = "기본 보조 자원 바를 대신합니다."
L["Appearance_AddonMissing"] = "해당 애드온이 설치되어 있지 않으면 스킨이 비활성화됩니다."
--[[Translation missing --]]
--[[ L["Appearance_ButtonColor"] = "Button Color"--]] 
L["Appearance_ButtonColorDesc"] = "기본값으로 두면 버튼 색상은 \"색상 모드\"를 따릅니다. 한 번 바꾸면 초기화 버튼을 누를 때까지 모든 모드에서 유지됩니다."
L["Appearance_ButtonColorResetDesc"] = "버튼 색상을 다시 \"색상 모드\"에 맡깁니다."
L["Appearance_ButtonGradient"] = "버튼 그라데이션"
L["Appearance_ButtonGradientDesc"] = "버튼에 그라데이션을 사용합니다"
--[[Translation missing --]]
--[[ L["Appearance_ClassColorHealth"] = "Class Colored Health"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorNames"] = "Class Colored Names"--]] 
L["Appearance_ColorMode"] = "색상 모드"
L["Appearance_ColorModeDesc"] = "스킨이 적용된 모든 창의 색상표입니다. HDR은 검은색을 더 깊게, 테두리와 직업 색상을 더 밝게 만듭니다. 세 가지 색각 이상 모드는 적록 색맹, 적색약, 청황 색맹에서도 구분되도록 강조 색상을 바꿉니다.\n\n\"화면 설정\"의 HDR 선택란으로도 바뀝니다."
L["Appearance_ColorModeHDR"] = "색상 모드: HDR"
L["Appearance_ColorUnchanged"] = "변경하지 않은 색상의 초기화 버튼은 비활성화됩니다. 이미 색상 모드를 따르고 있습니다."
L["Appearance_ConfigBar"] = "/realui로 여는 설정 바"
L["Appearance_FontScale"] = "글꼴 크기 비율"
L["Appearance_FontScaleDesc"] = "대화창과 툴팁의 글꼴 크기에 적용되는 배율입니다.\n\nUI 크기 비율과는 별개이며 화면 사전 설정을 고른 뒤에도 조절할 수 있습니다."
--[[Translation missing --]]
--[[ L["Appearance_FrameColor"] = "Frame Color"--]] 
L["Appearance_FrameColorDesc"] = "RealUI 창 배경의 색상과 투명도입니다. 여기의 알파 값이 RealUI 창 배경의 불투명도를 정합니다.\n\n기본값으로 두면 \"색상 모드\"를 따릅니다. 한 번 바꾸면 초기화 버튼을 누를 때까지 모든 모드에서 유지됩니다."
L["Appearance_FrameColorResetDesc"] = "창 색상을 다시 \"색상 모드\"에 맡깁니다."
L["Appearance_HeroTalents"] = "영웅 특성 위치 변경"
L["Appearance_HeroTalentsBalanced"] = "균형 (50, -4)"
L["Appearance_HeroTalentsCenter"] = "정가운데 (0, 0)"
L["Appearance_HeroTalentsCompact"] = "좁게 (38, -18)"
L["Appearance_HeroTalentsDesc"] = "특성 창에서 영웅 특성 영역을 다른 위치에 놓습니다.\n\n|cff888888끄면 블리자드의 기본 위치를 유지합니다.|r"
L["Appearance_HeroTalentsLeft"] = "왼쪽으로 (30, -4)"
L["Appearance_HeroTalentsLowered"] = "아래로 (50, -28)"
L["Appearance_HeroTalentsPreset"] = "영웅 특성 위치 선택"
L["Appearance_HeroTalentsPresetDesc"] = "영웅 특성 영역의 위치를 미리 정해진 것 중에서 선택합니다."
L["Appearance_HeroTalentsTop"] = "위쪽 가운데 (0, -4)"
L["Appearance_Highlight"] = "사용자 강조 색상"
L["Appearance_HighlightColor"] = "강조 색상"
L["Appearance_HighlightColorDesc"] = "직접 정한 강조 색상입니다.\n\n|cff888888\"사용자 강조 색상\"이 꺼져 있으면 비활성화됩니다.|r"
L["Appearance_HighlightDesc"] = "직접 정한 강조 색상을 사용합니다"
--[[Translation missing --]]
--[[ L["Appearance_HighRes"] = "High Resolution"--]] 
L["Appearance_HighResConfirm"] = "HiDPI는 UI 크기 비율을 %.2f에서 %.2f(으)로 두 배 늘려 모든 것이 약 두 배로 커집니다. 4K 화면에서 픽셀에 정확히 맞는 크기(4K 사전 설정)를 위한 기능입니다. 4K 화면에서 1440p처럼 보이게 하려면 HiDPI를 끄고 Desktop 1440p 사전 설정을 사용하세요.\n\n그래도 HiDPI를 켜시겠습니까?"
--[[Translation missing --]]
--[[ L["Appearance_HighResDesc"] = "This will double the current UI Scale to make interface elements easier to see.\\n\\nNote: This is only recommended when using a display with a vertical resolution of 1440 px or larger."--]] 
L["Appearance_HighResPresetNote"] = "|cffffcc00참고:|r \"화면 설정\"에서 사전 설정을 고르면 이 설정도 바뀝니다."
L["Appearance_ModScale"] = "Infobar 및 설정 바 크기 비율"
L["Appearance_ModScaleDesc"] = "UI 크기 비율에 더해 이 두 가지의 크기를 정합니다. 다른 것은 바뀌지 않습니다.\n\n%s"
--[[Translation missing --]]
--[[ L["Appearance_Pixel"] = "Pixel Perfect"--]] 
--[[Translation missing --]]
--[[ L["Appearance_PixelDesc"] = "Sets the scale of the UI so that an in-game pixel matches your physical screen's pixels."--]] 
L["Appearance_PixelLocksScale"] = "\"Pixel Perfect\"가 켜져 있으면 화면에 맞춰 크기가 계산되므로 \"Custom UI Scale\"이 비활성화됩니다."
L["Appearance_PixelNote"] = "|cffffcc00참고:|r 켜면 사용자 크기 비율 입력란이 잠기고 값은 자동으로 계산됩니다."
L["Appearance_ScaleHelp"] = "크기 비율 설정이 함께 작동하는 방식:"
L["Appearance_ScaleHelp1"] = "1. |cff00ff00화면 설정|r — 거기서 사전 설정을 고르면 아래 네 가지 설정이 모두 정해집니다. 그 후 여기서 바꿀 수 있습니다."
L["Appearance_ScaleHelp2"] = "2. |cff00ff00%s|r — 화면에 맞춰 크기 비율을 계산하고 %s을(를) 잠급니다."
L["Appearance_ScaleHelp3"] = "3. |cff00ff00%s|r — 직접 정한 값으로, %s이(가) 꺼져 있을 때 사용됩니다."
L["Appearance_ScaleHelp4"] = "4. |cff00ff00%s|r — 2번이나 3번의 크기 비율을 두 배로 늘립니다."
L["Appearance_ScaleHelp5"] = "5. |cff00ff00%s|r — 나머지에 더해 이 두 가지의 크기만 조절합니다."
L["Appearance_SkinFeatures"] = "스킨 적용 대상"
L["Appearance_SkinFeaturesDesc"] = "UI 요소별로 스킨을 켜거나 끕니다."
L["Appearance_SkinNotInstalled"] = "%s이(가) 설치되어 있지 않습니다. 이 스킨을 켜려면 애드온을 설치하세요."
--[[Translation missing --]]
--[[ L["Appearance_Skins"] = "Skins"--]] 
L["Appearance_SkinStyle"] = "스킨 스타일"
L["Appearance_SkinStyleDesc"] = "스킨이 적용된 UI 요소의 모양을 조절합니다."
L["Appearance_SkinTracker"] = "목표 추적기 꾸미기"
L["Appearance_SkinTrackerDesc"] = "목표/퀘스트 추적기를 꾸밉니다.\n\n|cff888888끄면 블리자드의 기본 추적기 모양으로 돌아갑니다.|r"
--[[Translation missing --]]
--[[ L["Appearance_StripeOpacity"] = "Stripe Opacity"--]] 
L["Appearance_TalentArt"] = "특성 창 배경 그림"
L["Appearance_TalentArtDesc"] = "특성 트리 뒤에 블리자드의 직업별 그림을 표시합니다.\n\n|cff888888끄면 그림을 숨기고 단색의 어두운 배경을 표시합니다.|r"
--[[Translation missing --]]
--[[ L["Appearance_UIScale"] = "Custom UI Scale"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScaleDesc"] = "Set a custom UI scale (%.2f - %.2f). Note: UI elements may lose their sharp appearance."--]] 
L["Appearance_UIScaleNote"] = "|cffffcc00참고:|r \"Pixel Perfect\"가 켜져 있으면 이 값은 무시됩니다(크기 비율이 자동으로 계산됨). \"화면 설정\"에서 사전 설정을 골라도 바뀝니다."
L["Appearance_UIScaleNumber"] = "값은 숫자여야 합니다"
L["Appearance_UIScaleRange"] = "값은 %.2f에서 %.2f 사이여야 합니다"
L["Appearance_WorldMapSkin"] = "세계 지도 꾸미기"
L["Appearance_WorldMapSkinDesc"] = "세계 지도를 RealUI 스타일로 그립니다. 지도 핀 때문에 오류(\"행동 차단됨\", SetPassThroughButtons)가 보이면 선택을 해제하세요. 블리자드 기본 지도에는 이 오류가 없습니다. 좌표는 어느 쪽이든 표시됩니다."
L["Auras_AfterCombat"] = "|cff30d0ffRealUI Auras|r: 전투가 끝나면 변경 사항이 적용됩니다."
L["Auras_AllRows"] = "모든 줄"
L["Auras_AnchorBottomLeft"] = "아래, 왼쪽부터"
L["Auras_AnchorBottomRight"] = "아래, 오른쪽부터"
L["Auras_AnchorColumnDesc"] = "줄이 창의 어디에 붙는지 정합니다. 안쪽: 창이 대상 창 옆에 있으면 대상 창 쪽, 화면 가장자리에 있으면 화면 가운데 쪽입니다. 바깥쪽: 그 반대쪽이며 대상 창 옆일 때만 해당합니다. 화면 가장자리에서는 이 줄도 안쪽으로 가서 다른 줄 옆에 놓입니다."
L["Auras_AnchorDesc"] = "줄이 창의 어디에 붙는지 정합니다."
L["Auras_AnchorLeft"] = "왼쪽, 가운데"
L["Auras_AnchorLeftBottom"] = "왼쪽, 아래"
L["Auras_AnchorLeftTop"] = "왼쪽, 위"
L["Auras_AnchorRight"] = "오른쪽, 가운데"
L["Auras_AnchorRightBottom"] = "오른쪽, 아래"
L["Auras_AnchorRightTop"] = "오른쪽, 위"
L["Auras_AnchorSideInner"] = "창 옆, 안쪽"
L["Auras_AnchorSideOuter"] = "창 옆, 바깥쪽"
L["Auras_AnchorTopLeft"] = "위, 왼쪽부터"
L["Auras_AnchorTopRight"] = "위, 오른쪽부터"
L["Auras_Arrangement"] = "줄 배열"
L["Auras_ArrangementBuffsFirst"] = "강화 효과를 창 가까이, 약화 효과를 그 위에"
L["Auras_ArrangementBuffsFirstDesc"] = "강화 효과 줄이 창 위쪽에 놓이고, 약화 효과 줄은 그 위에 서서 강화 효과가 한 단 늘어날 때마다 한 단씩 올라갑니다."
L["Auras_ArrangementCustom"] = "사용자 지정 (아래 줄에서 설정)"
L["Auras_ArrangementDesc"] = "약화 효과 줄과 강화 효과 줄이 창 위에 놓이는 방식입니다. 위아래로 놓으면 아래 줄이 한 단 찰 때마다 위 줄이 한 단씩 올라갑니다. 나란히 놓으면 둘 다 창 위쪽에서 시작하고 각각 창 전체 너비에서 줄바꿈하므로, 아이콘이 합쳐서 7개(Healing은 8개)를 넘으면 서로 겹칩니다. 이 레이아웃에만 적용됩니다. 하나를 고르면 아래 두 줄의 \"고정 위치\", \"가로 확장\", \"세로 확장\"이 정해지고, 거기서 바꾸면 이 설정도 바뀝니다."
L["Auras_ArrangementSideBySide"] = "나란히: 약화 효과는 왼쪽부터, 강화 효과는 오른쪽부터"
L["Auras_ArrangementSideBySideDesc"] = "두 줄 모두 창 위쪽에서 시작하며 약화 효과는 왼쪽부터, 강화 효과는 오른쪽부터 놓이고 각각 창 전체 너비에서 줄바꿈합니다. 아이콘이 합쳐서 7개(Healing은 8개)를 넘으면 서로 겹칩니다."
L["Auras_ArrangementStacked"] = "약화 효과를 창 가까이, 강화 효과를 그 위에"
L["Auras_ArrangementStackedDesc"] = "약화 효과 줄이 창 위쪽에 놓이고, 강화 효과 줄은 그 위에 서서 약화 효과가 한 단 늘어날 때마다 한 단씩 올라갑니다."
L["Auras_BuffCountdown"] = "강화 효과 아이콘 남은 시간"
L["Auras_BuffCountdownDesc"] = "강화 효과 추적기(BuffIconCooldownViewer)에 남은 시간을 숫자로 표시합니다. 블리자드 기본 설정에서는 표시되지 않습니다."
L["Auras_Buffs"] = "강화 효과"
L["Auras_CooldownManager"] = "재사용 대기시간 관리자"
L["Auras_CooldownManagerMissing"] = "이 캐릭터는 블리자드의 재사용 대기시간 관리자를 사용할 수 없어 버튼이 비활성화되었습니다."
L["Auras_CornerPlacement"] = "내 강화 및 약화 효과는 오른쪽 위의 블리자드 창이 표시합니다. 이 줄들은 \"플레이어 창 위\"일 때만 그려집니다(\"오라\" 페이지, \"모든 줄\" 탭)."
L["Auras_Count"] = "아이콘 개수"
L["Auras_CountDesc"] = "0이면 예전 HuD 슬라이더처럼 아무것도 표시하지 않습니다. 줄 자체는 사용 선택란으로 끕니다."
L["Auras_Debuffs"] = "약화 효과"
L["Auras_Distance"] = "창과의 거리"
L["Auras_DistanceBuffsDesc"] = "창과의 거리입니다. 강화 효과 줄이 켜져 있고 고정 위치가 같으면 이 줄은 대신 그 줄에서 %s만큼 떨어져 붙습니다."
L["Auras_DistanceBuffsSideDesc"] = "창과의 거리입니다. 강화 효과 줄이 켜져 있고 창의 같은 쪽에 있으면(화면 가장자리에서는 두 \"창 옆\" 위치가 모두 안쪽입니다) 이 줄은 대신 그 줄에서 %s만큼 떨어져 붙습니다."
L["Auras_DistanceDebuffsDesc"] = "창과의 거리입니다. 약화 효과 줄이 켜져 있고 고정 위치가 같으면 이 줄은 대신 그 줄에서 %s만큼 떨어져 붙습니다."
L["Auras_DistanceDebuffsSideDesc"] = "창과의 거리입니다. 약화 효과 줄이 켜져 있고 창의 같은 쪽에 있으면(화면 가장자리에서는 두 \"창 옆\" 위치가 모두 안쪽입니다) 이 줄은 대신 그 줄에서 %s만큼 떨어져 붙습니다."
L["Auras_DistanceDesc"] = "창 가장자리와의 거리입니다."
L["Auras_EnableColumnDesc"] = "이 줄을 다섯 개의 창에 하나씩 표시합니다."
L["Auras_EnableDesc"] = "이 줄을 표시합니다."
L["Auras_Filter"] = "표시"
L["Auras_FilterAll"] = "모두"
L["Auras_FilterBuffsDesc"] = "표시할 강화 효과를 정합니다."
L["Auras_FilterClassImportant"] = "내 직업에 중요한 내 효과"
L["Auras_FilterCrowdControl"] = "군중 제어"
L["Auras_FilterDebuffsDesc"] = "표시할 약화 효과를 정합니다."
L["Auras_FilterDesc"] = "\"내 직업에 중요한 내 효과\"는 블리자드가 내 직업에 추적할 가치가 있다고 표시한 주문만 남기고 사소한 발동 효과는 제외합니다."
L["Auras_FilterDispellable"] = "해제 가능"
L["Auras_FilterImportant"] = "중요"
L["Auras_FilterMine"] = "내가 시전"
L["Auras_FilterNotMine"] = "내가 시전하지 않음"
L["Auras_GreyOthers"] = "내가 시전하지 않은 오라는 회색으로"
L["Auras_GreyOthersDesc"] = "내 것을 먼저, 그다음 다른 플레이어의 것을 회색으로 표시합니다. \"표시\"에서 이미 내 것이나 다른 플레이어의 것만 골랐다면 아무 효과가 없습니다."
L["Auras_GreyOthersLocked"] = "\"표시\"에서 이미 내 오라나 다른 플레이어의 오라만 골랐으므로 회색 표시 설정이 비활성화되었습니다."
L["Auras_GrowthX"] = "가로 확장"
L["Auras_GrowthXDesc"] = "\"창 옆\"에서는 항상 창에서 멀어지는 쪽으로 늘어납니다."
L["Auras_GrowthXLocked"] = "창 옆의 줄은 항상 창에서 멀어지는 쪽으로 늘어나므로 \"가로 확장\"이 비활성화되었습니다."
L["Auras_GrowthY"] = "세로 확장"
L["Auras_GrowthYDesc"] = "아이콘의 둘째 단이 첫째 단의 위와 아래 중 어디에 놓일지 정합니다."
L["Auras_Hide"] = "주문 숨기기"
L["Auras_HideBuffDesc"] = "주문 ID를 입력하고 Enter를 누르거나 주문 링크를 붙여 넣으면 그 강화 효과가 이 줄에 더 이상 표시되지 않습니다."
L["Auras_HideDebuffDesc"] = "주문 ID를 입력하고 Enter를 누르거나 주문 링크를 붙여 넣으면 그 약화 효과가 이 줄에 더 이상 표시되지 않습니다."
L["Auras_HideDesc"] = "다른 줄에는 영향이 없습니다. 블리자드는 애드온이 주문을 식별할 수 있는 곳에서만 숨기기를 허용합니다. 나와 우호적 플레이어의 강화 효과, 적에게 걸린 약화 효과, 그리고 비밀이 아니라고 표시된 몇몇 주문(소진, 만족함)이 해당합니다. 적 몬스터나 우두머리의 강화 효과와 나에게 걸린 대부분의 약화 효과는 숨길 수 없어 계속 표시됩니다."
L["Auras_HideList"] = "숨긴 주문: %s."
L["Auras_HideListEmpty"] = "숨긴 주문이 없으므로 다시 표시할 것이 없습니다."
L["Auras_HideNoSpell"] = "ID가 %d인 주문이 없습니다"
L["Auras_HideNoText"] = "주문 ID를 숫자로 입력하세요"
L["Auras_HideNotSpellID"] = "\"%s\"은(는) 주문 ID가 아닙니다. 57723처럼 숫자를 입력하세요"
L["Auras_HideSpellID"] = "주문 %d"
L["Auras_HideSpellUnknown"] = "알 수 없는 주문"
L["Auras_HideTracked"] = "재사용 대기시간 관리자에 있는 강화 효과 제외"
L["Auras_HideTrackedDesc"] = "플레이어 창 위의 내 강화 효과 줄에서 재사용 대기시간 관리자가 추적하는 강화 효과(추적 중인 강화 효과와 추적 중인 바)를 빼서 한 곳에만 표시되게 합니다. 적용되는 동안 이 줄은 내 강화 효과를 먼저, 그다음 다른 플레이어의 것을 표시하며 \"아이콘 개수\"의 두 배까지 담을 수 있습니다. 목록은 전문화와 재사용 대기시간 관리자 설정에서 고른 내용을 따르며, 그 설정 창을 닫은 뒤 비전투 중에 갱신됩니다. 재사용 대기시간 관리자가 꺼져 있거나, 오른쪽 위의 블리자드 창을 쓰거나(모든 강화 효과를 표시함), RealUI가 재사용 대기시간 관리자 레이아웃을 읽을 수 없으면 작동하지 않습니다. 편집 모드에서 항상 표시로 설정하지 않은 묶음의 강화 효과는 줄에 그대로 남습니다. 모든 캐릭터에 적용됩니다."
L["Auras_HideUndo"] = "다시 표시"
L["Auras_HideUndoDesc"] = "숨긴 주문을 고르면 이 줄에 다시 표시됩니다."
L["Auras_IconSize"] = "아이콘 크기"
L["Auras_IconSizeDesc"] = "크기를 바꾸면 줄을 다시 만듭니다. UI를 다시 불러올 필요는 없습니다."
L["Auras_LayoutNote"] = "%s 레이아웃의 설정입니다. 다른 레이아웃은 따로 저장됩니다."
L["Auras_MaxDuration"] = "다음보다 길면 숨기기"
L["Auras_MaxDurationDesc"] = "초 단위입니다. 0이면 모두 표시합니다. 다른 값이면 지속시간이 없는 오라도 숨깁니다."
L["Auras_NoArrangement"] = "이 유닛에는 줄 배열이 없습니다."
L["Auras_NoRows"] = "HuD 유닛 창이 꺼져 있어(유닛 창 페이지) RealUI가 오라 줄을 그리지 않으므로 비활성화되었습니다."
L["Auras_NotEnabled"] = "RealUI_Auras가 꺼져 있습니다. 애드온 목록에서 켜고 다시 불러오세요."
L["Auras_NotLoaded"] = "RealUI_Auras를 불러오지 않았거나 꺼져 있습니다."
L["Auras_Offset"] = "가장자리를 따라 이동"
L["Auras_OffsetDesc"] = "창의 위와 아래에서는 오른쪽으로, 옆에서는 위쪽으로 옮깁니다."
L["Auras_Placement"] = "내 강화 및 약화 효과"
L["Auras_PlacementAfterCombat"] = "전투가 끝나면 내 강화 및 약화 효과의 표시 위치가 바뀝니다."
L["Auras_PlacementCorner"] = "오른쪽 위의 블리자드 창"
L["Auras_PlacementDesc"] = "플레이어 창 위: RealUI가 내 약화 효과와 강화 효과를 플레이어 창 위에 그립니다. \"플레이어\" 탭에서 해당 줄이 켜져 있는 동안 오른쪽 위에 있는 그 종류의 블리자드 창은 보이지 않게 됩니다(그 자리의 아이콘은 여전히 툴팁을 보여 주고 우클릭도 됩니다). 블리자드 창: 오른쪽 위에서 내 오라를 표시하고 \"플레이어\" 탭의 두 줄은 그리지 않습니다. 모든 캐릭터에 즉시 적용되며, 전투 중이면 전투가 끝난 뒤 적용됩니다."
L["Auras_PlacementHuD"] = "플레이어 창 위"
L["Auras_Presets"] = "재사용 대기시간 사전 설정 다시 적용 (모든 전문화)"
L["Auras_PresetsAdded"] = "|cff30d0ffRealUI Auras|r: 재사용 대기시간 레이아웃 %d개를 추가했습니다. UI를 다시 불러오면 표시됩니다."
L["Auras_PresetsDesc"] = "내 직업의 전문화 중 RealUI의 재사용 대기시간 관리자 레이아웃이 없는 곳에 추가하고, 그 전문화의 활성 레이아웃으로 만들고, 재사용 대기시간 관리자를 켭니다. 이미 있는 \"RealUI - ...\" 레이아웃은 그대로 둡니다. RealUI의 원래 버전으로 되돌리려면 먼저 재사용 대기시간 관리자에서 삭제하세요. UI를 다시 불러와야 합니다."
L["Auras_PresetsFailed"] = "[RealUI_Auras] 사전 설정 적용 실패:"
L["Auras_PresetsMergeError"] = "|cffff4444[RealUI_Auras]|r 모든 전문화의 재사용 대기시간 레이아웃 병합 오류: %s"
L["Auras_PresetsNothing"] = "|cff30d0ffRealUI Auras|r: 모든 전문화에 이미 RealUI 재사용 대기시간 레이아웃이 있습니다."
L["Auras_PresetsPrompt"] = "현재 전문화에 맞는 RealUI 재사용 대기시간 레이아웃이 있습니다. 지금 적용하시겠습니까?"
L["Auras_PresetsReload"] = "재사용 대기시간 레이아웃을 적용했습니다. 지금 UI를 다시 불러와 활성화하시겠습니까?"
L["Auras_PresetsReloadLater"] = "나중에"
L["Auras_PresetsReloadNow"] = "다시 불러오기"
L["Auras_PresetsSkip"] = "건너뛰기"
L["Auras_PreviewFromLeft"] = "가득 찬 상태, 왼쪽부터"
L["Auras_PreviewFromRight"] = "가득 찬 상태, 오른쪽부터"
L["Auras_PreviewHung"] = "%s 줄이 비면\n그 상자 아래쪽에서 시작"
L["Auras_PreviewUnder"] = "가득 찬 상태; %s 줄은\n이 줄의 실제 위쪽에서 시작"
L["Auras_Private"] = "비공개 오라"
L["Auras_PrivateDesc"] = "블리자드가 비공개로 두는 오라(우두머리 공략 효과)를 플레이어 창 아래에 여섯 칸짜리 줄로 표시합니다. 그리는 것은 블리자드이고 RealUI는 위치만 정합니다. 두 표시 위치 모두에서 작동합니다. 모든 캐릭터에 즉시 적용되며, 전투 중이면 전투가 끝난 뒤 적용됩니다."
L["Auras_Reset"] = "이 줄 초기화"
L["Auras_ResetConfirm"] = "%s 창의 %s 줄을 %s 레이아웃에서 기본값으로 되돌리시겠습니까?"
L["Auras_ResetDesc"] = "%s 레이아웃에서만 숨긴 주문을 포함해 이 상자의 모든 설정을 기본값으로 되돌립니다. 다른 레이아웃과 다른 줄은 그대로 유지됩니다."
L["Auras_ResetLocked"] = "이 줄은 이 레이아웃에서 이미 기본값이므로 초기화 버튼이 비활성화되었습니다."
L["Auras_ResetNothing"] = "이 줄은 이 레이아웃에서 이미 기본값입니다."
L["Auras_RowsNotDrawn"] = "지금은 오른쪽 위의 블리자드 강화 및 약화 효과 창이 내 오라를 표시합니다. 이 줄들은 \"내 강화 및 약화 효과\"(\"모든 줄\" 탭)가 \"플레이어 창 위\"일 때만 그려집니다."
L["Auras_Sort"] = "정렬 기준"
L["Auras_SortDesc"] = "남은 시간: 가장 먼저 끝나는 오라가 맨 앞에, 시간제한이 없는 오라가 맨 뒤에 옵니다.\n\n내 것 먼저: 내 오라가 다른 플레이어의 오라보다 앞에 오고, 그 안에서 함께 적힌 순서를 따릅니다."
L["Auras_SortMineName"] = "내 것 먼저, 그다음 이름"
L["Auras_SortMineTime"] = "내 것 먼저, 그다음 남은 시간"
L["Auras_SortReverse"] = "역순"
L["Auras_SortReverseDesc"] = "전체 순서를 뒤집습니다. \"내 것 먼저\" 정렬이면 다른 플레이어의 오라가 먼저 오고, 시간제한이 없는 오라가 맨 앞에 옵니다."
L["Auras_SortTime"] = "남은 시간"
L["Auras_SpacingDesc"] = "두 아이콘의 테두리 사이 간격입니다."
L["Auras_TargetOfTarget"] = "대상의 대상"
L["Auras_TextClassic"] = "오른쪽 위와 아래 가운데"
L["Auras_TextCorners"] = "모서리 (중첩은 왼쪽 위, 시간은 오른쪽 아래)"
L["Auras_TextPlacement"] = "중첩 횟수와 시간"
L["Auras_TextPlacementDesc"] = "모든 유닛 탭과 두 레이아웃의 모든 오라 줄, 그리고 토템 타이머에서 아이콘 위 숫자의 위치를 정합니다. 모서리: 중첩 횟수는 왼쪽 위, 시간은 오른쪽 아래에 모서리에 붙여 표시하므로 아이콘이 더 많이 보입니다. 오른쪽 위와 아래 가운데: 이전 버전처럼 중첩 횟수는 오른쪽 위, 시간은 아래 가운데에 표시합니다. 모든 캐릭터에 즉시 적용되며, 전투 중이면 오라 줄에는 전투가 끝난 뒤 적용됩니다."
L["Auras_UnitFramesOff"] = "HuD 유닛 창이 꺼져 있어 RealUI가 오라 줄을 그리지 않습니다."
L["Auras_WizardDesc"] = "현재 전문화에 맞는 RealUI 추천 재사용 대기시간 추적 레이아웃을 적용합니다."
L["Auras_WizardFailed"] = "|cffff4444[RealUI_Auras]|r 재사용 대기시간 사전 설정 적용 실패: %s"
L["Auras_WizardTitle"] = "재사용 대기시간 레이아웃"
L["Auras_WrapWidth"] = "줄바꿈 너비"
L["Auras_WrapWidthDesc"] = "아이콘이 이 너비를 넘으면 새 단으로 넘어갑니다. 0이면 창 너비에서 줄바꿈합니다."
--[[Translation missing --]]
--[[ L["CastBars"] = "Cast Bars"--]] 
--[[Translation missing --]]
--[[ L["CastBars_Bottom"] = "Bottom"--]] 
--[[Translation missing --]]
--[[ L["CastBars_BottomDesc"] = "Name and duration are displayed below the cast bars."--]] 
L["CastBars_CenterHorizontally"] = "가로 가운데 정렬"
L["CastBars_CenterHorizontallyDesc"] = "이 시전 바를 화면의 가로 가운데에 고정합니다. 높이는 그대로입니다."
--[[Translation missing --]]
--[[ L["CastBars_Inside"] = "Inside"--]] 
--[[Translation missing --]]
--[[ L["CastBars_InsideDesc"] = "Name and duration are displayed on the left for the player and on the right for the target."--]] 
L["CastBars_ShowGCD"] = "전역 재사용 대기시간 표시"
L["CastBars_ShowGCDDesc"] = "시전 바에 전역 재사용 대기시간을 표시합니다."
L["CastBars_ShowSwing"] = "공격 타이머 표시"
L["CastBars_ShowSwingDesc"] = "시전 바 옆에 근접 공격 타이머(사냥꾼은 원거리 포함)를 얇은 바로 표시합니다. 켜져 있는 동안 블리자드의 공격 타이머를 대신합니다."
L["CastBars_ShowSwingGCD"] = "공격 타이머에 전역 대기시간 눈금"
L["CastBars_ShowSwingGCDDesc"] = "공격 타이머에 흰색 눈금을 표시합니다. 공격이 적중하는 순간보다 전역 재사용 대기시간 한 번만큼 앞선 지점입니다. 눈금보다 먼저 사용한 기술은 공격할 때 전역 재사용 대기시간이 끝나 있습니다. 전역 재사용 대기시간보다 짧은 공격에는 표시되지 않습니다. 다음 공격부터 적용됩니다."
L["CastBars_ShowSwingWindows"] = "자동 사격 구간 표시"
L["CastBars_ShowSwingWindowsDesc"] = "원거리 공격 타이머 끝에 빨간색 구간을 표시합니다. 자동 사격이 발사되기 전 마지막 0.5초입니다. 바가 이 구간에 있는 동안에는 움직이지 마세요. 움직이면 사격이 늦어집니다. 구간 밖에서는 자유롭게 움직일 수 있습니다. 조준 사격을 시전해도 자동 사격은 늦어지지 않습니다. 공격 간격이 0.5초 이하이면 표시되지 않습니다. 다음 사격부터 적용됩니다."
L["Chat_Blizzard"] = "게임 자체 대화 설정"
L["Chat_BlizzardNote"] = "RealUI는 이 두 설정을 따로 저장하지 않습니다. 게임의 설정이며 직접 바꿀 때만 바뀝니다."
L["Chat_ChannelNames"] = "채널 이름"
L["Chat_ChannelNamesDesc"] = "메시지 앞에 공개, 거래 등 번호가 붙은 채널을 표시하는 방식입니다. 이미 줄인 줄은 그대로 짧게 남습니다. [길드], [파티], [공격대]는 게임의 표시를 그대로 따릅니다."
L["Chat_ChannelNamesFull"] = "[2. 거래 - 도시]"
L["Chat_ChannelNamesNumber"] = "[2]"
L["Chat_ChannelNamesShort"] = "[2. 거래]"
L["Chat_ClassColors"] = "직업 색상으로 이름 표시"
L["Chat_ClassColorsAlways"] = "모든 대화에서"
L["Chat_ClassColorsDesc"] = "대화창의 플레이어 이름을 직업 색상으로 표시합니다."
L["Chat_ClassColorsNever"] = "사용 안 함"
L["Chat_ClassColorsPerType"] = "대화 종류별 설정에 따름"
L["Chat_CopyBoxHint"] = "Ctrl+C로 복사, Esc로 닫기"
L["Chat_CopyBoxTitle"] = "웹 주소"
L["Chat_FontFaceDesc"] = "|cffffcc00default|r는 외형 페이지의 대화 글꼴을 따릅니다."
L["Chat_FontNote"] = "대화창에만 적용됩니다. 크기는 화면 설정과 글꼴 배율, 또는 대화 탭의 메뉴를 따릅니다."
L["Chat_FontOutline"] = "외곽선"
L["Chat_FontOutlineDefault"] = "기본값"
L["Chat_WebLinks"] = "웹 링크"
L["Chat_WebLinksDesc"] = "대화창의 웹 주소를 클릭하면 복사할 수 있는 작은 창이 열립니다. RealUI는 주소를 직접 열지 않습니다. 우두머리 전투처럼 게임이 비밀로 처리하는 메시지의 주소는 일반 텍스트로 남습니다."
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
L["CombatFade_Off"] = "\"Combat Fade\"가 꺼져 있으면 불투명도 슬라이더가 비활성화됩니다."
--[[Translation missing --]]
--[[ L["CombatFade_Target"] = "Target Selected"--]] 
--[[Translation missing --]]
--[[ L["CombatText"] = "Combat Text"--]] 
L["CombatText_Blizzard"] = "블리자드 전투 상황 알림"
L["CombatText_BlizzardDamage"] = "대상 위에 피해량 표시"
L["CombatText_BlizzardDamageDesc"] = "공격한 유닛 위에 블리자드의 피해량 숫자를 표시합니다."
L["CombatText_BlizzardHealing"] = "대상 위에 치유량 표시"
L["CombatText_BlizzardHealingDesc"] = "치유한 유닛 위에 블리자드의 치유량 숫자를 표시합니다."
L["CombatText_BlizzardNameplates"] = "이름표에 피해량 표시"
L["CombatText_BlizzardNameplatesDesc"] = "적 이름표에 블리자드의 큰 피해량 숫자를 표시합니다."
L["CombatText_BlizzardNote"] = "블리자드의 기본 전투 상황 알림입니다. RealUI의 전투 문자만 보려면 끄세요."
L["CombatText_BlizzardSelf"] = "내 캐릭터 위의 전투 문자"
L["CombatText_BlizzardSelfDesc"] = "내가 받는 피해와 치유에 대한 블리자드의 문자를 내 캐릭터 위에 표시합니다."
L["CombatText_FontFace"] = "글꼴"
L["CombatText_FontSize"] = "글꼴 크기"
--[[Translation missing --]]
--[[ L["CombatText_MergeHits"] = " [%d Hits]"--]] 
L["Components_ActionBarsDesc"] = "RealUI의 행동 단축바입니다. 끄면 블리자드 기본 단축바를 사용합니다."
L["Components_AurasDesc"] = "유닛 창(플레이어, 대상, 주시 대상, 대상의 대상, 우두머리, 투기장)에 강화 및 약화 효과를 그리고 재사용 대기시간 관리자 사전 설정을 적용합니다. 끄면 유닛 창에 오라가 표시되지 않지만, 내 효과는 오른쪽 위의 블리자드 창에 계속 표시됩니다."
L["Components_ChatDesc"] = "웹 링크, 짧은 채널 이름, 대화창 글꼴. 대화 복사 버튼은 RealUI 자체에 포함되어 있습니다."
L["Components_CombatTextDesc"] = "RealUI의 스크롤 전투 문자입니다. 꺼도 블리자드의 전투 상황 알림이 돌아오지는 않습니다. \"Combat Text\" 페이지에서 설정한 대로 유지되며 기본값은 꺼짐입니다."
L["Components_Intro"] = "각 구성 요소는 RealUI 모음에 속한 별도의 애드온입니다. 여기서 끄는 것은 애드온 목록에서 이 캐릭터에 대해 선택을 해제하는 것과 같으며, UI를 다시 불러와야 적용됩니다."
L["Components_InventoryDesc"] = "분류별로 정리되는 가방입니다. 끄면 블리자드 가방으로 돌아갑니다."
L["Components_NameplatesDesc"] = "RealUI의 이름표입니다. 끄면 블리자드 이름표로 돌아갑니다."
L["Components_PageDesc"] = "RealUI의 선택 구성 요소 애드온을 켜거나 끕니다."
L["Components_TooltipsDesc"] = "툴팁 꾸미기와 추가 정보입니다."
L["Components_TrackerDesc"] = "RealUI의 목표 추적기 추가 기능입니다."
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
L["CooldownCount_Expiring"] = "곧 끝남 기준"
L["CooldownCount_ExpiringDesc"] = "남은 재사용 대기시간이 이 시간(초) 이하이면 곧 끝나는 형식으로 표시합니다."
L["CooldownCount_MinDuration"] = "최소 지속시간"
L["CooldownCount_MinDurationDesc"] = "숫자를 표시할 재사용 대기시간의 최소 길이(초)입니다."
--[[Translation missing --]]
--[[ L["Currency_Cycle"] = "<Click> Open currency list, <Alt+Click> Cycle displayed currency"--]] 
--[[Translation missing --]]
--[[ L["Currency_EraseData"] = "<Alt+Click> Erase highlighted character data"--]] 
--[[Translation missing --]]
--[[ L["Currency_TotalMoney"] = "Total money on realm: "--]] 
--[[Translation missing --]]
--[[ L["Currency_UpdatedAbbr"] = "Upd."--]] 
L["DisplaySetup"] = "화면 설정"
L["DisplaySetup_Desc"] = "화면에 맞춘 사전 설정입니다: UI 크기 비율, 글꼴 크기 비율, HDR."
--[[Translation missing --]]
--[[ L["DoReloadUI"] = "You need to Reload the UI for changes to take effect. Reload Now?"--]] 
L["DragFramesDesc"] = "기본 UI 창을 자유롭게 옮길 수 있게 합니다. 끄려면 UI를 다시 불러와야 합니다."
L["EditMode_CharacterCopies"] = "계정 레이아웃"
L["EditMode_CharacterDefaults"] = "RealUI 기본값"
L["EditMode_CharacterPrompt"] = "이 캐릭터의 편집 모드 레이아웃을 무엇에서 시작하시겠습니까?\n\n복사하면 모든 것이 지금 위치에 그대로 있습니다. 그 뒤로 편집 모드에서 바꾼 내용은 이 캐릭터에만 적용됩니다."
L["EditMode_Intro"] = "RealUI는 블리자드 편집 모드 레이아웃을 관리하여 화면 사전 설정과 역할에 맞게 시스템 창(미니맵, 강화 효과, 대화창, 목표 추적기 등)을 배치합니다."
L["EditMode_NotReady"] = "RealUI의 편집 모드 레이아웃이 |cffff4444준비되지 않아|r 아래 두 설정이 비활성화되었습니다. UI를 다시 불러와 다시 시도하세요."
L["EditMode_Page"] = "편집 모드"
L["EditMode_PageDesc"] = "RealUI의 편집 모드 레이아웃 연동을 관리합니다."
L["EditMode_PerCharacter"] = "캐릭터별 편집 모드 레이아웃 사용"
L["EditMode_PerCharacterDesc"] = "계정 전체가 함께 쓰는 레이아웃 대신 이 캐릭터만의 RealUI 편집 모드 레이아웃을 만듭니다. 계정 레이아웃을 복사해서 시작할지 RealUI 기본값에서 시작할지 고를 수 있습니다.\n\n끄면 이 캐릭터의 두 레이아웃을 삭제하고 계정 레이아웃으로 돌아갑니다."
L["EditMode_Reapply"] = "RealUI 레이아웃 다시 적용"
L["EditMode_ReapplyDesc"] = "현재 역할에 맞는 RealUI 편집 모드 레이아웃을 다시 활성 상태로 만듭니다. 없으면 먼저 만들고, 있으면 그대로 사용합니다."
L["EditMode_Status"] = "|cff88ccff활성 레이아웃:|r %s\n|cff88ccff레이아웃 종류:|r %s"
L["EditMode_TypeAccount"] = "계정"
L["EditMode_TypeCharacter"] = "캐릭터"
L["EventNotifier_Calendar"] = "달력 초대"
L["EventNotifier_Desc"] = "일정과 사건을 알려 줍니다(대기 중인 달력 일정, 희귀 몬스터 출현 등)"
L["EventNotifier_EnabledDesc"] = "달력 초대, 길드 일정, 미니맵의 희귀 몬스터를 알려 줍니다. 여기서 켜면 달력은 다음 로딩 화면 이후에 처음 확인합니다."
L["EventNotifier_Events"] = "알림 항목"
L["EventNotifier_Guild"] = "길드 일정"
L["Extras_InstantLoot"] = "즉시 전리품 획득"
L["Extras_InstantLootDesc"] = "자동 전리품 획득이 켜져 있으면 전리품 창을 띄우지 않고 모든 것을 바로 획득합니다.\n\n획득할 수 없는 아이템(가방이 가득 참, 잠긴 칸)은 창에 남고 소리로 알려 줍니다."
L["Extras_LootMissing"] = "RealUI의 전리품 모듈을 불러오지 못해 \"즉시 전리품 획득\"이 비활성화되었습니다."
L["FarmList"] = "파밍 목록"
L["FarmList_Added"] = "파밍 목록에 %s을(를) 추가했습니다. 목록은 미니맵의 파밍 모드에서 표시됩니다."
L["FarmList_Desc"] = "파밍 모드에서 미니맵 옆에 원하는 아이템과 가방에 있는 개수를 보여 주는 작은 목록을 표시합니다. 아이템을 목록에 끌어다 놓거나 /farmlist를 입력해 추가하세요."
L["FarmList_Empty"] = "여기에 아이템을 놓으세요"
L["FarmList_Hint"] = "여기에 아이템을 놓고 원하는 개수를 입력하세요. 아직 없는 아이템은 /farmlist 뒤에 아이템 링크나 ID, 그리고 개수를 입력하세요. 은행은 빼고 가방에 있는 것만 셉니다."
L["FarmList_Removed"] = "파밍 목록에서 %s을(를) 제거했습니다."
L["FarmList_RowHint"] = "클릭하면 개수를 바꾸고, 오른쪽 클릭하면 제거합니다. 다른 아이템을 여기에 놓으면 추가됩니다."
L["FarmList_Unknown"] = "\"%s\"에 해당하는 아이템을 찾을 수 없습니다. 아이템 링크나 ID를 사용하세요."
L["FarmList_Usage"] = "/farmlist <아이템 링크, ID 또는 이름> <개수>. 개수가 0이면 목록에서 아이템을 제거합니다."
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts_Chat"] = "Chat Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_ChatDesc"] = "This font is used for the chat box and occasionally numbers."--]] 
L["Fonts_Crit"] = "치명타 및 알림 글꼴"
--[[Translation missing --]]
--[[ L["Fonts_Header"] = "Header Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_HeaderDesc"] = "This font is used primarily for titles and headers."--]] 
--[[Translation missing --]]
--[[ L["Fonts_Normal"] = "Normal Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_NormalDesc"] = "This font is used for most of the UI such as tooltips, quests, and objectives."--]] 
L["FrameMover_Desc"] = "편집 모드가 관리하지 않는 기타 UI 창의 위치를 옮깁니다."
L["FrameMover_DisabledNoMove"] = "|cff888888이 UI 창의 이동이 꺼져 있으면 비활성화됩니다.|r"
L["FrameMover_FrameHeader"] = "Frame Mover - UI 창 - %s"
L["FrameMover_Frames"] = "창"
L["FrameMover_Help"] = "|cffffcc00창 배치 방식|r\n\n|cff88ccff편집 모드|r: WoW에 내장된 레이아웃 편집기로, 블리자드의 모든 창 위치(미니맵, 강화 효과, 대화창, 목표 추적기, 내구도, 탈것 좌석 등)를 관리합니다. 이 창들은 편집 모드에서 옮기세요.\n\n|cff88ccffFrame Mover|r: 편집 모드에 없는 기타 UI 창만 다룹니다: 지역 이름, 고객지원 요청 상태, 오류 메시지."
L["FrameMover_UIFrames"] = "UI 창"
L["General_AccountDefaultUsed"] = "이미 계정 기본값을 사용 중이므로 \"Use the account default\"가 비활성화되었습니다."
L["General_Anchor"] = "고정 위치"
L["General_AnchorFrom"] = "고정 지점"
--[[Translation missing --]]
--[[ L["General_AnchorPoint"] = "Anchor Point"--]] 
L["General_AnchorTo"] = "고정 대상"
L["General_AnchorToCastBarDesc"] = "이 시전 바를 화면에 고정하거나 유닛 창에 붙여 따라다니게 합니다.\n\n붙이면 아래 간격은 화면이 아니라 유닛 창을 기준으로 합니다."
L["General_AnchorToResourceDesc"] = "직업 자원을 화면에 고정하거나 유닛 창에 붙여 따라다니게 합니다.\n\n붙이면 아래 간격은 화면이 아니라 유닛 창을 기준으로 합니다."
L["General_AnchorToScreen"] = "화면"
L["General_AnchorToUnitDesc"] = "이 창을 유닛 창에 붙여 따라다니게 하거나 화면에 그대로 둡니다.\n\n추천: |cff00ff00%s|r.\n\n이 창은 처음부터 %s 기준으로 배치되어 있지만, 끌어서 옮기는 순간 그 연결이 사라집니다. 붙이면 연결이 영구히 복원됩니다. 간격이 고정 대상을 기준으로 저장되므로 어느 쪽이 움직여도 창이 따라갑니다.\n\n붙이면 위의 X/Y 간격은 적용되지 않습니다. 창을 끌어 미세 조정하면 고정 대상과의 간격으로 저장됩니다."
--[[Translation missing --]]
--[[ L["General_Debug"] = "Debug"--]] 
--[[Translation missing --]]
--[[ L["General_DebugDesc"] = "Provides extra debugging information"--]] 
L["General_DisabledByModule"] = "|cff888888%s이(가) 꺼져 있으면 비활성화됩니다.|r"
L["General_Down"] = "아래"
--[[Translation missing --]]
--[[ L["General_Enabled"] = "Enabled"--]] 
--[[Translation missing --]]
--[[ L["General_EnabledDesc"] = "Enable/Disable %s"--]] 
L["General_EnabledModuleDesc"] = "%s 모듈을 켜거나 끕니다."
--[[Translation missing --]]
--[[ L["General_InvalidParent"] = "The parent frame set for %s does not exist. Type /realadv and go to %s -> %s to set a new parent."--]] 
L["General_Left"] = "왼쪽"
--[[Translation missing --]]
--[[ L["General_Lock"] = "Locked"--]] 
L["General_LockDesc"] = "선택을 해제하면 마우스로 옮길 수 있습니다. 저장되지 않으며, 다시 불러오면 다시 잠깁니다."
L["General_LockedBy"] = "\"%s\"이(가) 꺼져 있는 동안 비활성화됩니다."
L["General_LockedByPage"] = "%s이(가) 꺼져 있는 동안 비활성화됩니다. 켜려면 이 페이지 위쪽의 \"Enabled\"를 선택하세요."
L["General_NeedsReload"] = "UI를 다시 불러와야 적용됩니다."
--[[Translation missing --]]
--[[ L["General_NoteParent"] = "To find the name of a frame, type /fstack and hover over the frame you want to attach to. Use ALT to cycle the green highlight area"--]] 
--[[Translation missing --]]
--[[ L["General_NoteReload"] = "Note: You will need to reload the UI (/rl) for changes to take effect."--]] 
L["General_NothingDragged"] = "이 창을 직접 옮긴 적이 없으므로 \"%s\"이(가) 비활성화되었습니다."
L["General_OtherLockedBy"] = "%s: \"%s\"이(가) 꺼져 있는 동안 비활성화됩니다."
--[[Translation missing --]]
--[[ L["General_Position"] = "Position"--]] 
--[[Translation missing --]]
--[[ L["General_Positions"] = "Positions"--]] 
L["General_Right"] = "오른쪽"
L["General_Size"] = "크기"
--[[Translation missing --]]
--[[ L["General_Tristatefalse"] = "|cffff0000Ignored|r - Single - Multiple"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatenil"] = "Ignored - Single - |cff00ff00Multiple|r"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatetrue"] = "Ignored - |cff00ff00Single|r - Multiple"--]] 
L["General_Up"] = "위"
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
L["Hearthstone"] = "귀환석"
L["Hearthstone_AstralRecall"] = "영혼의 귀환 (주술사)"
L["Hearthstone_BrewfestReveler"] = "가을 축제 축제꾼의 귀환석"
L["Hearthstone_BrokerMatrix"] = "중개자 전송 매트릭스"
L["Hearthstone_Cosmic"] = "우주 귀환석"
L["Hearthstone_CypherOfRelocation"] = "위치 이동의 암호"
L["Hearthstone_Dalaran"] = "달라란 귀환석"
L["Hearthstone_DarkPortal"] = "어둠의 문"
L["Hearthstone_DeepdwellerEarthen"] = "심층 거주자의 토석인 귀환석"
L["Hearthstone_Dominated"] = "지배된 귀환석"
L["Hearthstone_Enlightened"] = "깨달은 자의 귀환석"
L["Hearthstone_EternalTraveler"] = "영원한 여행자의 귀환석"
L["Hearthstone_EtherealPortal"] = "에테리얼 차원문"
L["Hearthstone_FireEater"] = "불을 삼키는 자의 귀환석"
L["Hearthstone_Flame"] = "불꽃의 귀환석"
L["Hearthstone_FlightMasterWhistle"] = "비행 조련사의 호루라기"
L["Hearthstone_Garrison"] = "주둔지 귀환석"
L["Hearthstone_GreatfatherWinter"] = "겨울 할아버지의 귀환석"
L["Hearthstone_HeadlessHorseman"] = "저주받은 기사의 귀환석"
L["Hearthstone_Holographic"] = "홀로그램 디지털화 귀환석"
L["Hearthstone_InnkeepersDaughter"] = "여관주인의 딸"
L["Hearthstone_Kyrian"] = "키리안 귀환석"
L["Hearthstone_LunarElder"] = "달의 장로의 귀환석"
L["Hearthstone_Necrolord"] = "강령군주 귀환석"
L["Hearthstone_NightFae"] = "나이트 페이 귀환석"
L["Hearthstone_NobleGardener"] = "귀족 정원사의 귀환석"
L["Hearthstone_NotoriousThread"] = "악명 높은 실의 귀환석"
L["Hearthstone_OhnirWindsage"] = "온이르 바람현자의 귀환석"
L["Hearthstone_PathOfTheNaaru"] = "나루의 길"
L["Hearthstone_Peddlefeet"] = "사랑둥이의 사랑스러운 귀환석"
L["Hearthstone_Primary"] = "주 귀환석"
L["Hearthstone_PrimaryDesc"] = "왼쪽 클릭으로 사용할 귀환석을 선택합니다"
L["Hearthstone_Secondary"] = "보조 귀환석"
L["Hearthstone_SecondaryDesc"] = "오른쪽 클릭으로 사용할 귀환석을 선택합니다"
L["Hearthstone_Settings"] = "귀환석 설정"
L["Hearthstone_StoneOfTheHearth"] = "화로의 돌"
L["Hearthstone_Timewalker"] = "시간여행자의 귀환석"
L["Hearthstone_TownPortal"] = "마을 차원문의 고서"
L["Hearthstone_Venthyr"] = "벤티르 죄악석"
--[[Translation missing --]]
--[[ L["HuD_AlertHuDChangeSize"] = "Changing the HuD size may alter the positions of some elements, therefore it is recommended to check UI Element positions once the changes have taken effect."--]] 
L["HuD_EditModeDPSTank"] = "편집 모드 레이아웃: 공격/방어"
L["HuD_EditModeDPSTankDesc"] = "공격 및 방어 전문화에서 RealUI가 활성 상태로 유지하는 편집 모드 레이아웃입니다. 기본값: RealUI."
L["HuD_EditModeHealing"] = "편집 모드 레이아웃: 치유"
L["HuD_EditModeHealingDesc"] = "치유 전문화에서 RealUI가 활성 상태로 유지하는 편집 모드 레이아웃입니다. 기본값: RealUI-Healing."
--[[Translation missing --]]
--[[ L["HuD_Height"] = "Height"--]] 
L["HuD_Horizontal"] = "HuD 가로 위치"
L["HuD_HorizontalDesc"] = "유닛 창과 거기에 붙은 요소의 가로 위치를 조절합니다. 행동 단축바와 우두머리 및 투기장 창은 그대로 있습니다."
L["HuD_ReattachDesc"] = "직접 끌어서 옮긴 요소는 \"HuD 세로 위치\"와 \"Anchor Width\" 슬라이더를 더 이상 따르지 않고 — 놓은 자리에 그대로 있습니다. 이 버튼은 현재 레이아웃의 직접 지정한 위치를 지워 슬라이더가 다시 제어하게 합니다.\n\n유닛 창에 붙인 시전 바와 직업 자원, 그리고 파티/공격대 고정 위치에는 영향이 없습니다."
L["HuD_ReattachDone"] = "|cff30d0ffRealUI|r: HuD 요소 %d개를 위치 슬라이더에 다시 연결했습니다."
L["HuD_ReattachUndone"] = "|cff30d0ffRealUI|r: 직접 지정한 위치 %d개를 복원했습니다."
--[[Translation missing --]]
--[[ L["HuD_ReverseBars"] = "Colored when full"--]] 
L["HuD_ShowElements"] = "창 미리보기"
--[[Translation missing --]]
--[[ L["HuD_Uninterruptible"] = "Uninterruptible"--]] 
--[[Translation missing --]]
--[[ L["HuD_UseLarge"] = "Use Large HuD"--]] 
--[[Translation missing --]]
--[[ L["HuD_UseLargeDesc"] = "Increases size of key HuD elements (Unit Frames, etc)."--]] 
L["HuD_Vertical"] = "HuD 세로 위치"
--[[Translation missing --]]
--[[ L["HuD_VerticalDesc"] = "Adjust the vertical position of the entire HuD."--]] 
--[[Translation missing --]]
--[[ L["HuD_Width"] = "Width"--]] 
--[[Translation missing --]]
--[[ L["Infobar"] = "Infobar"--]] 
--[[Translation missing --]]
--[[ L["Infobar_AllBlocks"] = "All Blocks"--]] 
L["Infobar_BackgroundOpacity"] = "배경 불투명도"
L["Infobar_BackgroundOpacityDesc"] = "Infobar 배경의 불투명한 정도입니다."
--[[Translation missing --]]
--[[ L["Infobar_BlockGap"] = "Block Gap"--]] 
--[[Translation missing --]]
--[[ L["Infobar_BlockGapDesc"] = "The amount of space between each block."--]] 
L["Infobar_BlockLocked"] = "꺼져 있는 블록의 \"Show label\"과 \"Show icon\"은 비활성화됩니다."
L["Infobar_Blocks"] = "블록"
L["Infobar_BlocksOther"] = "다른 애드온의 블록"
L["Infobar_BlocksRealUI"] = "RealUI 블록"
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_DisabledNoBlock"] = "|cff888888이 블록이 꺼져 있으면 비활성화됩니다.|r"
L["Infobar_DisabledNoProgress"] = "|cff888888진행도 블록이 꺼져 있으면 비활성화됩니다.|r"
L["Infobar_FontDesc"] = "Infobar 문자에 사용할 글꼴입니다.\n\n|cffffcc00default|r는 \"외형\" 페이지의 대화창 글꼴을 따르며, 이것이 기본 동작입니다."
L["Infobar_FontSizeDesc"] = "문자 크기(포인트)입니다.\n\n|cffffcc000|r은 대화창 글꼴에 맞춘다는 뜻으로, 대화창 설정과 \"외형\" 페이지의 \"글꼴 크기 비율\"을 따릅니다. 문자가 잘리지 않도록 크기는 바 높이로 제한됩니다."
L["Infobar_Lock"] = "Infobar 잠금"
L["Infobar_LockDesc"] = "선택을 해제하면 마우스로 Infobar 블록을 옮길 수 있습니다. 저장되지 않으며, 다시 불러오면 다시 잠깁니다."
L["Infobar_NoProgress"] = "아래의 진행도 블록이 꺼져 있으면 두 상태 바 설정이 비활성화됩니다."
L["Infobar_PageDesc"] = "정보 및 버튼 표시입니다."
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
L["Install_WizardMayReset"] = "|cffffcc00⚠|r 처음 설정하거나 업그레이드할 때 설치 마법사가 이 설정을 초기화할 수 있습니다."
--[[Translation missing --]]
--[[ L["Inventory"] = "Inventory"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilter"] = "Create a new filter bag"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilterDesc"] = "New filter bags cannot share a name with an existing one. They are not case sensitive."--]] 
L["Inventory_DisabledNoFilter"] = "|cff888888이 필터가 꺼져 있으면 비활성화됩니다.|r"
--[[Translation missing --]]
--[[ L["Inventory_Duplicate"] = "A filter with this name already exists."--]] 
L["Inventory_FilterLocked"] = "필터가 꺼져 있는 동안에는 그 필터의 위치와 위/아래 버튼이 비활성화됩니다."
--[[Translation missing --]]
--[[ L["Inventory_MaxHeight"] = "Max Height"--]] 
--[[Translation missing --]]
--[[ L["Inventory_MaxHeightDesc"] = "The height at which Inventory will create a new column, as a percentage of screen height."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Restack"] = "Re-stack Items"--]] 
--[[Translation missing --]]
--[[ L["Inventory_SellJunk"] = "Auto Sell Junk"--]] 
L["Inventory_SellJunkDesc"] = "상인과 대화할 때 잡동사니 가방의 아이템을 판매합니다."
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
L["Layout_LinkDesc"] = "DPS/Tank 레이아웃과 Healing 레이아웃에서 HuD의 위치와 크기를 같게 유지합니다. \"HuD 세로 위치\"와 \"HuD 가로 위치\", 행동 단축바의 \"위쪽 단축바 세로 위치\", 유닛 창의 \"Anchor Width\", 우두머리 창의 위치, HuD 크기가 해당됩니다. 켜면 현재 레이아웃에 저장된 모든 위치를 다른 레이아웃으로 복사합니다. 나머지는 레이아웃별로 유지됩니다.\n\n|cffffcc00계정 공통:|r 이 설정이 기록하는 두 레이아웃 프로필을 모든 캐릭터가 함께 쓰므로 모든 캐릭터에 적용됩니다. |cff808080/realui resetchar|r로는 지워지지 않습니다."
L["Minimap_AutoHide"] = "자동 숨기기/표시"
L["Minimap_AutoHideArenas"] = "투기장"
L["Minimap_AutoHideIn"] = "숨길 장소..."
L["Minimap_Clickthrough"] = "클릭 통과"
L["Minimap_ClickthroughDesc"] = "파밍 모드에서 미니맵이 마우스 클릭에 반응하지 않고 클릭을 통과시킵니다."
L["Minimap_Desc"] = "기능을 더한 간결한 미니맵입니다."
L["Minimap_DisabledNoAutoHide"] = "|cff888888\"자동 숨기기/표시\"가 꺼져 있으면 비활성화됩니다.|r"
L["Minimap_DisabledNoPOI"] = "|cff888888퀘스트 아이콘 표시가 꺼져 있으면 비활성화됩니다.|r"
L["Minimap_FarmMode"] = "파밍 모드"
L["Minimap_GapDesc"] = "정보 요소 사이의 간격입니다."
L["Minimap_Gatherer"] = "Gatherer 전환"
L["Minimap_GathererDesc"] = "Gatherer가 설치되어 있으면 파밍 모드가 아닐 때 Gatherer의 미니맵 아이콘과 HUD를 자동으로 끄고, 파밍 모드에서는 켭니다.\n\n|cff888888Gatherer가 설치되어 있지 않으면 비활성화됩니다.|r"
L["Minimap_GathererMissing"] = "Gatherer 애드온이 설치되어 있지 않아 \"Gatherer 전환\"이 비활성화되었습니다."
L["Minimap_HideAddonBox"] = "애드온 상자 숨기기"
L["Minimap_HideAddonBoxDesc"] = "Infobar의 애드온 블록이 켜져 있는 동안 미니맵의 애드온 상자를 숨깁니다. 둘 다 보려면 선택을 해제하세요."
L["Minimap_HideButtons"] = "미니맵 버튼 숨기기"
L["Minimap_HideButtonsDesc"] = "미니맵에 붙은 버튼을 미니맵 아래쪽으로 옮기고 마우스를 올리면 표시합니다."
L["Minimap_HideDiel"] = "낮/밤 표시 숨기기"
L["Minimap_HideDielDesc"] = "Infobar 시계가 아이콘으로 보여 주는 동안 미니맵의 낮/밤 표시를 숨깁니다. 둘 다 보려면 선택을 해제하세요."
L["Minimap_HidePOI"] = "퀘스트 아이콘 숨기기"
L["Minimap_Information"] = "정보"
L["Minimap_Location"] = "지역 이름"
L["Minimap_LocationDesc"] = "현재 위치의 이름을 미니맵 아래에 표시합니다."
L["Minimap_MoveToEditMode"] = "편집 모드로 미니맵 배치"
L["Minimap_PlacedByEditMode"] = "편집 모드가 미니맵의 위치와 크기를 정합니다. 편집 모드를 열고 미니맵 상자를 클릭한 다음 끌어서 옮기고 크기를 정하세요. 위치와 크기는 활성화된 편집 모드 레이아웃에 저장되므로, RealUI의 것이 아닌 레이아웃에서는 그 레이아웃의 방식대로 배치됩니다."
L["Minimap_PlacedByRealUI"] = "RealUI가 아래 설정에 따라 미니맵을 배치합니다. 편집 모드에 맡길 수도 있습니다. 그러면 편집 모드가 미니맵의 위치와 크기를 정하고 이 설정들은 사라집니다."
L["Minimap_POI"] = "퀘스트 아이콘"
L["Minimap_POIEnabledDesc"] = "미니맵의 퀘스트 아이콘 표시를 켜거나 끕니다."
L["Minimap_POIFade"] = "가장자리에서 흐리게"
L["Minimap_POIFadeDesc"] = "아이콘이 미니맵 가장자리를 벗어나면 흐려집니다."
L["Minimap_POIGeneral"] = "일반 설정"
L["Minimap_POIIcons"] = "아이콘 설정"
L["Minimap_POIWatched"] = "추적 중인 것만"
L["Minimap_POIWatchedDesc"] = "추적 중인 퀘스트의 아이콘만 표시합니다."
L["Minimap_PositionScope"] = "위치 저장 범위"
L["Minimap_PositionScopeDesc"] = "\"캐릭터별\"은 캐릭터마다 위치를 따로 저장합니다. \"모든 캐릭터\"는 계정 전체가 한 위치를 함께 씁니다."
L["Minimap_QueueEye"] = "파티 찾기 눈"
L["Minimap_QueueEyeBlizzard"] = "블리자드 (편집 모드)"
L["Minimap_QueueEyeCorner"] = "미니맵 모서리"
L["Minimap_QueueEyeDesc"] = "파티 찾기 눈의 위치입니다. 미니맵 모서리: 미니맵의 안쪽 모서리에 붙습니다. 블리자드: 게임의 기본 위치이며 편집 모드에서 옮길 수 있습니다."
L["Minimap_ScopeAll"] = "모든 캐릭터"
L["Minimap_ScopeCharacter"] = "캐릭터별"
L["Minimap_ShowTracking"] = "파밍 모드에서 추적 표시"
L["Minimap_SizeDesc"] = "참고: 캐릭터가 움직이면 미니맵이 새 크기에 맞게 갱신됩니다."
L["MirrorBar"] = "호흡 및 피로 바"
L["MirrorBar_Desc"] = "호흡, 피로, 죽은척하기를 표시합니다."
L["MirrorBar_EnabledDesc"] = "블리자드의 호흡, 피로, 죽은척하기 바를 RealUI의 바로 바꿉니다. 끈 뒤에는 UI를 다시 불러와야 블리자드의 바가 돌아옵니다."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "캐릭터 주위 주문 경보의 크기를 조절합니다."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Overview_AddonControlDesc"] = "RealUI가 자체 프로필을 적용할 수 있는 다른 애드온과, 그 애드온을 초기화하는 버튼입니다."
L["Overview_Intro"] = "RealUI의 모든 설정은 왼쪽 목록의 페이지에 있습니다. 캐릭터 주위에 관한 페이지는 |cff88ccff/realui|r로 화면 위쪽에 나타나는 바에도 버튼이 있습니다. |cff88ccff/realadv|r는 이 페이지를 엽니다."
L["Overview_MovedWithMouse"] = "|cffffcc00여기가 아니라 마우스로 옮기는 것|r\n\nInfobar 잠금을 푼 동안의 Infobar 블록, 끌어서 옮기는 가방과 블리자드 창, 그리고 마우스 오른쪽 버튼으로 옮기는 퀘스트 아이템 버튼입니다."
L["Overview_PageActionBars"] = "단축바와 쌓는 방식"
L["Overview_PageAppearance"] = "색상, 글꼴, UI 크기 비율, 창 스킨"
L["Overview_PageAuras"] = "유닛 창의 강화 및 약화 효과, 재사용 대기시간 관리자"
L["Overview_PageCastBars"] = "나와 대상, 주시 대상의 시전 바"
L["Overview_PageChat"] = "웹 링크, 채널 이름, 대화 글꼴, 시간 표시, 직업 색상"
L["Overview_PageClassResource"] = "연계 점수, 룬 등 직업 자원"
L["Overview_PageCombatText"] = "스크롤되는 피해량과 치유량 숫자"
L["Overview_PageComponents"] = "RealUI의 자체 애드온 켜기/끄기"
L["Overview_PageExtras"] = "재사용 대기시간 숫자, 일정 알림, 호흡 및 보조 자원 바, 화면 보호기, 즉시 전리품 획득"
L["Overview_PageFrames"] = "편집 모드 레이아웃, 창 끌어서 옮기기, 지역 이름과 오류 메시지"
L["Overview_PageHuD"] = "캐릭터 주위 요소의 레이아웃, 크기, 위치와 주문 경보"
L["Overview_PageInfobar"] = "시계, 내구도, 화폐 등의 블록이 있는 바"
L["Overview_PageInventory"] = "가방, 은행과 필터"
L["Overview_PageMinimap"] = "미니맵과 그 주위의 것들"
L["Overview_PageNameplates"] = "세계에서 적과 아군 위에 표시되는 바"
L["Overview_PageProfiles"] = "전문화별로 쓰는 설정, 내보내기와 가져오기"
L["Overview_PageSystems"] = "모듈 상태, 성능, 진단"
L["Overview_PageTooltips"] = "툴팁의 내용과 표시 위치"
L["Overview_PageTracker"] = "퀘스트 추적기 흐리게 하기, 퀘스트 수, 퀘스트 아이템 버튼"
L["Overview_PageUnitFrames"] = "플레이어, 대상, 주시 대상, 파티, 공격대, 우두머리, 투기장 창"
L["Overview_Scope"] = "|cffffcc00설정이 저장되는 범위|r\n\n|cff88ccff레이아웃별|r: DPS/Tank와 Healing이 각각 따로 저장하며, 그 레이아웃을 쓰는 모든 캐릭터에 적용됩니다. 레이아웃은 전문화에 따라 정해집니다. HuD, 유닛 창, Cast Bars, 행동 단축바, \"오라\"의 줄, Infobar, 미니맵, Frame Mover, 그리고 \"기타\"의 대부분이 이 방식입니다. 한 레이아웃에서 끈 모듈은 다른 레이아웃에서는 켜져 있습니다.\n|cff88ccff직업별|r: Class Resource.\n|cff88ccff캐릭터별|r: 구성 요소, 목표 추적기, 편집 모드 레이아웃, 사용 중인 레이아웃, 가방의 위치. 미니맵의 위치는 해당 페이지에서 고른 대로 캐릭터별 또는 전체에 저장됩니다.\n|cff88ccff모든 캐릭터|r: 이름표, Tooltips, Combat Text, Inventory, \"Link Layouts\", 창 끌어서 옮기기, 즉시 전리품 획득, 그리고 \"프로필\" 페이지에서 프로필을 레이아웃에 연결하지 않은 경우의 외형."
L["Overview_WhatIsWhere"] = "|cffffcc00어디에 무엇이 있나|r"
L["Pages_AroundCharacter"] = "캐릭터 주위"
L["Pages_Auras"] = "오라"
L["Pages_AurasOff"] = "화면 오른쪽 위에 있는 블리자드의 강화 및 약화 효과 창이 내 효과를 표시합니다. 대상, 주시 대상, 대상의 대상, 우두머리, 투기장 창에는 오라가 표시되지 않습니다."
L["Pages_BuildError"] = "%s의 오류 때문에 이 페이지를 만들 수 없습니다."
L["Pages_Components"] = "구성 요소"
L["Pages_Extras"] = "기타"
L["Pages_Frames"] = "창과 위치"
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "이름표"
L["Pages_NotInstalled"] = "%s이(가) 설치되어 있지 않습니다."
L["Pages_Off"] = "%s이(가) 꺼져 있습니다. \"구성 요소\" 페이지나 애드온 목록에서 켜고 다시 불러오세요."
L["Pages_OffCharacter"] = "이 캐릭터에서 %s이(가) 꺼져 있습니다. \"구성 요소\" 페이지에서 켜고 다시 불러오세요."
L["Pages_OpenComponents"] = "\"구성 요소\" 열기"
L["Pages_Overview"] = "개요"
L["Pages_Profiles"] = "프로필"
L["Pages_RealUI"] = "RealUI 자체"
L["Pages_RestOfScreen"] = "화면의 나머지 부분"
L["Pages_StandingDown"] = "다른 애드온이 같은 일을 하고 있어 %s이(가) 대기 중입니다. 사용하려면 애드온 목록에서 그 애드온을 끄고 다시 불러오세요."
L["Pages_Systems"] = "시스템"
L["Pages_Tracker"] = "목표 추적기"
--[[Translation missing --]]
--[[ L["Patch_DoApply"] = "A patch has been applied, the UI must be reloaded for the changes to take affect."--]] 
--[[Translation missing --]]
--[[ L["Patch_MiniPatch"] = "RealUI Mini Patch"--]] 
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_BarsScope"] = "행동 단축바 프로필 범위"
L["Profiles_BarsScopeDesc"] = "|cff88ccff행동 단축바 프로필 범위|r\n\nRealUI_ActionBars는 자체 프로필을 RealUI_ActionBarsDB에 보관합니다. 이 범위를 연결하면 일괄 전환할 때마다 단축바 프로필이 Core 및 Skins 범위와 함께 바뀝니다.\n\n단축바별 설정을 하려면 아래 버튼을 클릭해 행동 단축바 설정을 여세요."
L["Profiles_BarsScopeWarning"] = "|cffff8800프로필은 RealUI의 통합 프로필 페이지에서 관리합니다. 여기서 프로필을 만들거나 전환하지 말고 — 통합 프로필 페이지(왼쪽 목록의 \"프로필\")를 사용하세요.|r"
L["Profiles_Coordinated"] = "프로필 일괄 전환"
L["Profiles_CoordinatedDesc"] = "|cffffcc00연결된 모든 범위 전환|r\n프로필을 고르고 \"모두 전환\"을 클릭하면 Core, Skins, 행동 단축바 프로필을 한 번에 바꿉니다. 연결이 켜진 범위만 바뀝니다."
L["Profiles_CoreScope"] = "Core 프로필 범위"
L["Profiles_CoreScopeDesc"] = "|cff88ccffCore 프로필 범위|r\n\nRealUI의 기본 AceDB 프로필(RealUI_ConfigDB)을 관리합니다. Infobar 설정, Frame Mover 위치, 모듈 스위치, HuD 구성과 그 밖의 모든 핵심 설정이 포함됩니다.\n\nLibDualSpec을 통해 전문화를 바꿀 때 프로필을 자동으로 전환할 수 있습니다."
L["Profiles_Create"] = "새 프로필 만들기"
L["Profiles_CreateDesc"] = "이름을 입력하고 Enter를 누르면 연결된 모든 범위에 새 프로필을 만듭니다."
L["Profiles_Delete"] = "프로필 삭제"
L["Profiles_DeleteConfirm"] = "모든 범위에서 이 프로필을 삭제하시겠습니까?"
L["Profiles_Deleted"] = "|cff00ff00RealUI Profiles:|r 프로필 '%s'%s을(를) 삭제했습니다."
L["Profiles_DeleteDesc"] = "삭제할 프로필을 선택하세요. 그 프로필이 있는 모든 범위(Core, 행동 단축바, Skins)에서 삭제됩니다. 기본 제공되는 RealUI 및 RealUI-Healing 프로필과, 어느 범위에서든 사용 중인 프로필은 삭제할 수 없습니다."
L["Profiles_ExportAll"] = "연결된 모든 프로필 내보내기"
L["Profiles_ExportAllDesc"] = "연결된 모든 범위의 프로필을 하나의 문자열로 내보냅니다."
L["Profiles_ExportBars"] = "행동 단축바 내보내기"
L["Profiles_ExportBarsDesc"] = "사용 중인 행동 단축바 프로필을 복사할 수 있는 문자열로 내보냅니다."
L["Profiles_ExportCore"] = "Core 내보내기"
L["Profiles_ExportCoreDesc"] = "사용 중인 Core 프로필을 복사할 수 있는 문자열로 내보냅니다."
L["Profiles_ExportFailed"] = "내보내기 실패: %s"
L["Profiles_ExportImport"] = "내보내기 / 가져오기"
L["Profiles_ExportImportDesc"] = "|cffffcc00프로필 내보내기 및 가져오기|r\n\n프로필 데이터를 공유할 수 있는 문자열로 내보내거나 다른 사용자의 프로필을 가져옵니다. 내보내기 문자열은 base64로 인코딩된 AceSerializer-3.0 형식이며 대화창, 게시판, Discord에 안전하게 붙여 넣을 수 있습니다."
L["Profiles_ExportSkins"] = "Skins 내보내기"
L["Profiles_ExportSkinsDesc"] = "사용 중인 Skins 프로필을 복사할 수 있는 문자열로 내보냅니다."
L["Profiles_ExportString"] = "내보내기 문자열"
L["Profiles_ExportStringDesc"] = "이 문자열을 복사해 프로필을 공유하세요. 위의 내보내기 버튼을 클릭하면 만들어집니다."
L["Profiles_Import"] = "가져오기"
L["Profiles_ImportDesc"] = "붙여 넣은 내보내기 문자열을 확인하고 현재 프로필로 가져옵니다.\n먼저 문자열을 붙여 넣고 입력란 바깥을 클릭한 다음 \"가져오기\"를 클릭하세요."
L["Profiles_ImportDone"] = "|cff00ff00RealUI Profiles:|r 가져오기를 완료했습니다. 가져온 범위: %s"
L["Profiles_ImportEmpty"] = "|cffff4444RealUI Profiles:|r 가져올 문자열이 없습니다. 문자열을 붙여 넣고 입력란 바깥을 클릭한 다음 \"가져오기\"를 클릭하세요."
L["Profiles_ImportError"] = "|cffff4444RealUI Profiles:|r 가져오기 오류: %s"
L["Profiles_ImportFailed"] = "|cffff4444RealUI Profiles:|r 가져오기 실패: %s"
L["Profiles_ImportString"] = "가져오기 문자열"
L["Profiles_ImportStringDesc"] = "RealUI 내보내기 문자열을 여기에 붙여 넣은 다음 \"가져오기\"를 클릭하면 적용됩니다."
L["Profiles_LinkActionBars"] = "행동 단축바 범위 연결"
L["Profiles_LinkActionBarsDesc"] = "켜면 일괄 전환할 때 행동 단축바 프로필(RealUI_ActionBars)이 Core 프로필과 함께 바뀝니다.\n\n기본값: 켜짐(행동 단축바는 보통 전문화에 따라 달라집니다)."
L["Profiles_LinkSkins"] = "Skins 범위 연결"
L["Profiles_LinkSkinsDesc"] = "켜면 일괄 전환할 때 Skins 프로필이 Core 프로필과 함께 바뀝니다.\n\n기본값: 꺼짐(외형은 보통 모든 전문화가 함께 씁니다)."
L["Profiles_NothingToDelete"] = "삭제할 프로필이 없어 \"프로필 삭제\"가 비활성화되었습니다. RealUI, RealUI-Healing 및 사용 중인 프로필은 항상 유지됩니다."
L["Profiles_OpenBars"] = "행동 단축바 설정 열기"
L["Profiles_OpenBarsDesc"] = "RealUI ActionBars 설정을 엽니다."
L["Profiles_Profile"] = "프로필"
L["Profiles_ProfileDesc"] = "연결된 모든 범위에 사용할 프로필을 선택합니다."
L["Profiles_ScopeLinks"] = "범위 연결 설정"
L["Profiles_ScopeLinksDesc"] = "일괄 전환과 전문화 변경(DualSpec)에 따른 전환에 어떤 프로필 범위를 포함할지 정합니다."
L["Profiles_SkinsScope"] = "Skins 프로필 범위"
L["Profiles_SkinsScopeDesc"] = "|cff88ccffSkins 프로필 범위|r\n\nRealUI_SkinsDB에 저장되는 외형 설정을 관리합니다: 창 색상, 버튼 색상, 글꼴, UI 크기 비율, 애드온 스킨 스위치.\n\n외형 취향은 전문화에 따라 거의 달라지지 않으므로 Skins 프로필은 보통 모든 전문화가 함께 씁니다."
L["Profiles_SkinsScopeMissing"] = "|cff88ccffSkins 프로필 범위|r\n\nRealUI_Skins를 불러오지 않아 Skins 프로필을 관리할 수 없습니다."
L["Profiles_SpecMapping"] = "전문화별 프로필"
L["Profiles_SpecMappingAssign"] = "%s(%s) 전문화에 Core 프로필을 지정합니다."
L["Profiles_SpecMappingDesc"] = "|cffffcc00전문화 → 프로필 지정|r\n\n각 전문화에 Core 프로필을 지정하세요. 전문화를 바꾸면 RealUI가 지정한 프로필로 전환합니다."
L["Profiles_SwitchAll"] = "모두 전환"
L["Profiles_SwitchAllDesc"] = "연결된 모든 범위를 선택한 프로필로 전환합니다."
L["Queue"] = "대기열"
L["Queue_InQueue"] = "대기 중"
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
L["Repair_AskAbove"] = "다음보다 비싸면 확인 (골드)"
L["Repair_AskAboveDesc"] = "수리비가 이 골드보다 많으면 수리하기 전에 물어봅니다. 0이면 금액만으로는 묻지 않습니다. 비정상으로 보이는 금액이면 항상 물어봅니다."
L["Repair_Automatic"] = "자동으로 수리"
L["Repair_AutomaticDesc"] = "수리할 수 있는 상인과 대화하면 모든 장비를 수리합니다."
L["Repair_GuildFunds"] = "길드 자금 사용"
L["Repair_GuildFundsDesc"] = "내 길드 자금 한도로 비용을 낼 수 있으면 길드 은행에서 수리비를 내고, 아니면 내 돈을 씁니다."
L["Repair_Header"] = "자동 수리"
L["Repair_MammothAlliance"] = "여행자의 툰드라 매머드 (얼라이언스)"
L["Repair_MammothHorde"] = "여행자의 툰드라 매머드 (호드)"
L["Repair_Mount"] = "수리용 탈것"
L["Repair_MountDesc"] = "내구도 블록을 오른쪽 클릭했을 때 소환할 수리용 탈것을 선택합니다"
L["Repair_Settings"] = "내구도 설정"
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
L["Scope_Account"] = "이 계정의 모든 캐릭터, 두 레이아웃 모두."
L["Scope_AccountWide"] = "계정 공통입니다."
L["Scope_Appearance"] = "사용 중인 Skins 프로필. \"프로필\" 페이지에서 레이아웃과 연결하지 않으면 모든 캐릭터가 하나를 함께 씁니다. 다른 곳에 저장되는 설정은 따로 안내합니다."
L["Scope_Auras"] = "이 계정의 모든 캐릭터. 각 유닛 탭의 줄은 DPS/Tank 레이아웃과 Healing 레이아웃에 따로 저장됩니다."
L["Scope_Character"] = "이 캐릭터."
L["Scope_Class"] = "이 직업의 모든 내 캐릭터, 두 레이아웃 모두. \"Enabled\"는 %s 레이아웃에만 저장됩니다."
L["Scope_ControlAccount"] = "모든 캐릭터에 저장됩니다."
L["Scope_ControlCharacter"] = "이 캐릭터에만 저장됩니다."
L["Scope_ControlMinimap"] = "위의 \"위치 저장 범위\"에 따라 저장됩니다."
L["Scope_ControlPerLayout"] = "레이아웃별로 저장됩니다."
L["Scope_Extras"] = "%s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 다른 레이아웃은 따로 저장됩니다. \"계정 공통\"으로 표시된 설정은 모든 캐릭터에 저장됩니다."
L["Scope_Frames"] = "Frame Mover: %s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 편집 모드: 이 캐릭터. Draggable Frames: 모든 캐릭터."
L["Scope_HuD"] = "%s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 다른 레이아웃은 따로 저장됩니다. 레이아웃과 두 편집 모드 레이아웃은 이 캐릭터에, \"Link Layouts\"는 모든 캐릭터에 저장됩니다."
L["Scope_Inventory"] = "이 계정의 모든 캐릭터, 두 레이아웃 모두. 가방을 끌어다 놓은 위치는 이 캐릭터에 저장됩니다."
L["Scope_Layout"] = "%s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 다른 레이아웃은 따로 저장됩니다."
L["Scope_LayoutMixed"] = "%s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 다른 레이아웃은 따로 저장됩니다. 다른 곳에 저장되는 설정은 따로 안내합니다."
L["Scope_Minimap"] = "%s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 다른 레이아웃은 따로 저장됩니다. 미니맵의 위치는 별도로 저장됩니다. \"Position\" 탭을 보세요."
L["Scope_Overview"] = "이 페이지에는 없습니다. 다른 모든 페이지는 이런 줄로 시작하며, 각 표현의 뜻은 아래에 있습니다."
L["Scope_Profiles"] = "프로필은 모든 캐릭터가 함께 씁니다. 전문화별로 쓰는 프로필과 연결 설정은 이 캐릭터에 저장됩니다."
L["Scope_SavedFor"] = "|cffffcc00저장 범위:|r %s"
L["Scope_Systems"] = "모듈 스위치와 성능 모니터: %s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. GC 모드: Skins 프로필과 함께, 레이아웃에 연결하지 않았다면 모든 캐릭터."
L["ScreenSaver"] = "화면 보호기"
L["ScreenSaver_CombatWarning"] = "전투 경고"
L["ScreenSaver_CombatWarningDesc"] = "자리 비움 중에 전투가 시작되면 경고음을 재생합니다."
L["ScreenSaver_Desc"] = "자리 비움 중에 화면을 어둡게 합니다."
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
L["Systems_Actions"] = "작업"
L["Systems_Compatibility"] = "호환성"
L["Systems_CompatibilityCheck"] = "호환성 검사"
L["Systems_CompatibilityManager"] = "호환성 관리자"
L["Systems_CompatibilityNone"] = "호환성 문제가 발견되지 않았습니다"
L["Systems_CompatibilityRun"] = "호환성 검사 실행"
L["Systems_Deployment"] = "설치 상태"
L["Systems_DeploymentValidator"] = "설치 상태 검사기"
L["Systems_Desc"] = "모듈, 성능 모니터, 프로필, 레이아웃 등 RealUI의 고급 시스템을 설정합니다."
L["Systems_DisplayCurrent"] = "현재 화면"
L["Systems_DisplayNone"] = "화면: %dx%d\n화면 사전 설정이 없습니다"
L["Systems_DisplayOpen"] = "화면 설정 열기"
L["Systems_DisplayOpenDesc"] = "해상도, 크기 비율, HDR 설정을 바꿀 수 있는 화면 사전 설정 선택 창을 엽니다"
L["Systems_DisplayText"] = "화면: %dx%d\n사전 설정: %s\n색상 모드: %s\n크기 비율: %.2g  |  글꼴: %.2g"
L["Systems_GCCombat"] = "전투 중 중지 — 전투 중에는 GC를 끄고 전투 후에 정리합니다. 메모리 사용량이 많으면 위험합니다"
L["Systems_GCDefault"] = "기본 — Lua의 표준 GC 방식이며 가끔 크게 멈출 수 있습니다"
L["Systems_GCDesc"] = "Lua의 가비지 컬렉터가 작동하는 방식을 정합니다. 메모리 정리 때문에 생기는 미세한 끊김에 영향을 줍니다. 변경 사항은 즉시 적용되며 다음 접속에도 유지됩니다."
L["Systems_GCHeader"] = "가비지 컬렉션 조정"
L["Systems_GCMemory"] = "현재 애드온 메모리: %.1f MB"
L["Systems_GCMode"] = "GC 모드"
L["Systems_GCModeDesc"] = "부드럽게: GC를 더 작게, 더 자주 실행합니다(대부분의 사용자에게 가장 좋음).\n기본: Lua의 표준 방식이며 메모리가 많으면 30-80ms 멈출 수 있습니다.\n전투 중 중지: 전투 중에는 GC를 완전히 멈춥니다 — 전투 중 GC로 인한 끊김은 없지만 메모리가 제한 없이 늘어납니다. 애드온 메모리가 500MB를 넘으면 주의하세요."
L["Systems_GCNote"] = "|cffffcc00참고:|r 애드온을 많이 쓴다면(500MB 이상) '부드럽게'를 추천합니다. '전투 중 중지'는 전투가 끝날 때 미뤄 둔 정리를 한꺼번에 하므로 크게 끊길 수 있습니다."
L["Systems_GCShared"] = "|cffffcc00공유 설정:|r 이 GC 모드는 공유 설정(AuroraConfig.gcMode)에 저장됩니다. 나중에 Aurora만 단독으로 사용해도 이 설정이 자동으로 이어집니다."
L["Systems_GCSmooth"] = "부드럽게 (추천) — GC를 조금씩 자주 실행해 큰 끊김을 줄입니다"
L["Systems_GCTuning"] = "GC 조정"
L["Systems_Header"] = "고급 시스템 설정"
L["Systems_LayoutCurrent"] = "현재 레이아웃"
L["Systems_LayoutDPSTank"] = "DPS/Tank 레이아웃"
L["Systems_LayoutHealing"] = "Healing 레이아웃"
L["Systems_LayoutManager"] = "레이아웃 관리자"
L["Systems_LayoutSwitch"] = "레이아웃 전환"
L["Systems_LayoutText"] = "레이아웃: %d - %s"
L["Systems_LayoutToggle"] = "다른 레이아웃으로"
L["Systems_ModuleActionBars"] = "행동 단축바 레이아웃"
L["Systems_ModuleCooldownCount"] = "재사용 대기시간 숫자"
L["Systems_ModuleCounts"] = "초기화됨: %s\n전체 모듈: %d\n켜짐: %d\n꺼짐: %d"
L["Systems_ModuleEventNotifier"] = "일정 알림"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleFramework"] = "모듈 프레임워크"
L["Systems_ModuleList"] = "등록된 모듈"
L["Systems_ModuleLoot"] = "전리품 창"
L["Systems_ModuleOff"] = "%s: 꺼짐. %s에서 바꿀 수 있습니다."
L["Systems_ModuleOn"] = "%s: 켜짐. %s에서 바꿀 수 있습니다."
L["Systems_ModuleSpellAlerts"] = "주문 경보"
L["Systems_ModuleState"] = "종류: %s\n상태: %s"
L["Systems_ModuleWorldMarker"] = "공격대 위치 표시기 버튼"
L["Systems_OpenPage"] = "페이지 열기"
L["Systems_PerformanceMonitor"] = "성능 모니터"
L["Systems_Profiles"] = "프로필 시스템"
L["Systems_ProfilesMoved"] = "|cffffcc00프로필 관리 위치가 바뀌었습니다|r\n\n이제 모든 프로필은 통합 프로필 페이지에서 관리합니다.\n\n|cff88ccff프로필|r 페이지를 열면 Core, Skins, 행동 단축바 프로필과 전문화별 프로필, 범위 연결, 내보내기/가져오기를 관리할 수 있습니다."
L["Systems_Statistics"] = "현재 통계"
L["Systems_StatisticsNone"] = "성능 데이터가 없습니다"
L["Systems_StatisticsText"] = "메모리: %.2f MB (최고: %.2f MB)\nCPU: %.2f ms (최고: %.2f ms)\n초당 프레임: %.1f FPS (최저: %.1f FPS)"
L["Systems_Validation"] = "검사 상태"
L["Systems_ValidationFailed"] = "검사 실패:"
L["Systems_ValidationPassed"] = "검사를 통과했습니다!"
L["Systems_ValidationRun"] = "검사 실행"
L["Systems_ValidationText"] = "검사함: %s\n통과: %s\n오류: %d\n경고: %d"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorAnchor"] = "커서에 고정"
L["Tooltips_CursorAnchorDesc"] = "기본 툴팁이 마우스 커서를 따라다닙니다: 세계의 유닛과 사물, 유닛 창, 행동 단축 버튼(게임의 UberTooltips 설정이 기본값인 켜짐일 때). 지도 핀이나 가방 아이템처럼 스스로 위치를 정하는 툴팁은 그대로입니다.\n\n|cff888888끄면 편집 모드의 HUD 툴팁이 정하는 기본 툴팁 위치를 유지합니다.|r"
L["Tooltips_CursorOff"] = "\"커서에 고정\"이 꺼져 있으면 \"방향\"과 간격이 비활성화됩니다."
L["Tooltips_CursorSide"] = "방향"
L["Tooltips_CursorSideDesc"] = "툴팁이 커서의 어느 쪽에 열릴지 정합니다."
L["Tooltips_CursorXDesc"] = "커서와의 가로 간격입니다."
L["Tooltips_CursorYDesc"] = "커서와의 세로 간격입니다."
L["Tooltips_EnemyForces"] = "적 병력"
--[[Translation missing --]]
--[[ L["Tooltips_ShowIDs"] = "Show object IDs"--]] 
L["Tooltips_ShowIDsDesc"] = "아이템, 주문, 오라, 몬스터의 ID와 지도, 퀘스트 목록, 목표 추적기에 있는 퀘스트의 ID를 표시합니다. 게임이 ID를 숨기는 곳에는 표시되지 않습니다."
--[[Translation missing --]]
--[[ L["Tooltips_ShowRealm"] = "Show realm names"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_ShowTitles"] = "Show player titles"--]] 
L["Tracker_BossFade"] = "우두머리 전투 중 숨기기"
L["Tracker_BossFadeDesc"] = "인스턴스와 야외 어디서든 우두머리 전투가 시작될 때부터 끝날 때까지 추적기를 사라지게 합니다. 추적기에 시간이 표시되는 신화+ 쐐기돌 던전은 제외됩니다."
L["Tracker_CombatFade"] = "전투 여부에 따라 흐리게"
L["Tracker_CombatFadeDesc"] = "전투, 대상, 생명력 상태에 따라 추적기에 아래의 불투명도를 적용합니다."
L["Tracker_Conflict"] = "|cffff6600RealUI Tracker:|r 꺼짐 — %s와(과) 충돌합니다. RealUI Tracker를 사용하려면 그 애드온을 제거하세요."
L["Tracker_Context"] = "상황"
L["Tracker_Desc"] = "전투, 우두머리 전투, 선택한 인스턴스 유형에서 블리자드의 목표 추적기를 흐리게 하고, 퀘스트 아이템 버튼을 추가하며, 퀘스트 수, 퀘스트 목록 용량, 완료할 수 있는 퀘스트를 표시합니다.\n\n다른 곳에서 설정하는 것: 추적기의 위치와 높이는 블리자드의 편집 모드, 모양은 \"외형\" 페이지의 \"목표 추적기 꾸미기\", 아이템 버튼의 단축키는 단축키 설정 > 애드온 > RealUI Tracker."
L["Tracker_Display"] = "표시"
L["Tracker_FadeFriendly"] = "우호적 대상"
L["Tracker_FadeHostile"] = "적대적 대상"
L["Tracker_FadeHurt"] = "부상 / 자원 부족"
L["Tracker_Hide"] = "인스턴스에서 숨기기"
L["Tracker_HideDesc"] = "아래에서 고른 인스턴스 유형에서 추적기를 자동으로 숨깁니다."
L["Tracker_HideIn"] = "추적기를 숨길 곳:"
L["Tracker_HideNote"] = "이 인스턴스 유형에서는 추적기가 완전히 사라졌다가 나오면 돌아옵니다. 보이지 않아도 그 자리의 클릭은 퀘스트 아이템 버튼을 포함해 그대로 작동합니다."
L["Tracker_ItemButton"] = "아이템 버튼"
L["Tracker_ItemButtonBinding"] = "가장 가까운 퀘스트 아이템 사용"
L["Tracker_ItemButtonDrag"] = "오른쪽 버튼으로 끌어서 이동"
L["Tracker_ItemButtonNote"] = "왼쪽 클릭이나 단축키로 아이템을 사용합니다. 오른쪽 버튼으로 끌면 버튼이 움직입니다. 단축키는 단축키 설정 > 애드온 > RealUI Tracker에서 지정하세요. 전투 중에 바꾼 내용은 전투가 끝나면 적용됩니다."
L["Tracker_ItemButtonResetDesc"] = "버튼을 기본 위치로 되돌립니다."
L["Tracker_ItemButtonShow"] = "퀘스트 아이템 버튼 표시"
L["Tracker_ItemButtonShowDesc"] = "가장 가까운 퀘스트의 사용 가능한 아이템 버튼을 표시합니다. 집중 추적 중인 퀘스트에 아이템이 있으면 그것을 표시합니다."
L["Tracker_Mouseover"] = "마우스오버 표시"
L["Tracker_MouseoverOpacity"] = "흐려졌을 때 불투명도"
L["Tracker_MouseoverReveal"] = "마우스를 올리면 표시"
L["Tracker_MouseoverRevealDesc"] = "비전투 중에는 마우스를 올릴 때까지 추적기를 흐리게 유지합니다."
L["Tracker_QuestCapacity"] = "퀘스트 목록 용량"
L["Tracker_QuestCapacityDesc"] = "추적기의 맨 위 제목에 퀘스트 목록이 얼마나 찼는지 표시합니다(예: 12/35). 한도까지 3개 이하로 남으면 주황색, 가득 차면 빨간색입니다."
L["Tracker_QuestCount"] = "퀘스트 수"
L["Tracker_QuestCountDesc"] = "각 구역의 제목에 추적 중인 항목 수를 표시합니다."
L["Tracker_QuestNumber"] = "퀘스트 %d"
L["Tracker_TurnInColor"] = "완료 가능 퀘스트 색상"
L["Tracker_TurnInColorDesc"] = "완료할 수 있는 퀘스트의 제목을 녹색으로 표시합니다."
L["Tracker_Wowhead"] = "Wowhead 링크"
L["Tracker_WowheadDesc"] = "추적기와 퀘스트 목록의 퀘스트 오른쪽 클릭 메뉴에 \"Wowhead 링크\"를 추가합니다."
L["Tracker_WowheadHint"] = "Ctrl+C로 복사, Esc로 닫기"
L["Tracker_WowheadMenu"] = "Wowhead 링크"
L["Tutorial_Components"] = "모듈식 구성 요소"
L["Tutorial_ComponentsText"] = "RealUI는 행동 단축바, 이름표, 가방, 툴팁, 퀘스트 추적기 등 여러 애드온으로 이루어져 있습니다.\n\n• |cffffcc00/realadv|r > 구성 요소에서 하나씩 켜거나 끌 수 있습니다.\n• 같은 기능에 다른 애드온을 쓰고 싶다면 해당 항목을 끄십시오.\n• 이곳의 변경 사항은 다시 불러와야 적용됩니다."
L["Tutorial_Finish"] = "튜토리얼 완료!"
L["Tutorial_FinishText"] = "먼저 해 볼 만한 것들입니다:\n\n• |cffffcc00/realui|r 바에서 \"%s\" 항목을 선택하면 HuD의 창을 끌어 옮길 수 있습니다. 끝나면 선택을 해제하십시오.\n• |cffffcc00/rab bind|r: 단축 버튼 위에 마우스를 올리고 키를 누르면 지정됩니다.\n• |cffffcc00/realui display|r: 화면에 맞는 UI 크기와 글자 크기.\n\n|cffffcc00/tutorial|r을 입력하면 이 창이 다시 열리고, |cffffcc00/tutorial help|r를 입력하면 더 많은 명령어를 볼 수 있습니다."
L["Tutorial_Help"] = "설정 도움말"
L["Tutorial_HelpText"] = "• |cffffcc00/realui setup|r: 처음 설정을 다시 진행합니다.\n• |cffffcc00/realui display|r: 화면에 맞는 UI 크기와 글자 크기.\n• |cffffcc00/realui newdefaults|r: 바뀐 기본값을 보고 원하는 것을 고릅니다.\n• |cffffcc00/realui editmode reset|r: RealUI의 편집 모드 레이아웃 두 개를 다시 만듭니다.\n• |cffffcc00/realui reset|r: 처음부터 다시 시작합니다. 무엇을 초기화할지 묻습니다.\n• |cffffcc00/rab|r, |cffffcc00/rnp|r: 행동 단축바와 이름표 설정.\n• |cffffcc00/rab bind|r: 버튼 위에 마우스를 올려 단축키를 지정합니다.\n• |cffffcc00/rl|r: 인터페이스를 다시 불러옵니다."
L["Tutorial_Interface"] = "인터페이스 둘러보기"
L["Tutorial_InterfaceText"] = "• 캐릭터 주위의 HuD는 나와 대상의 생명력, 자원, 시전 바, 강화 효과와 약화 효과를 보여 줍니다.\n• 행동 단축바는 HuD 아래와 화면 옆쪽에 있습니다.\n• 정보 막대는 화면 아래쪽 가장자리에 있으며 시계, 내구도, 화폐 등을 보여 줍니다. 항목 위에 마우스를 올리면 자세한 내용이 나옵니다.\n• 미니맵은 왼쪽 위 모서리에 있습니다."
L["Tutorial_Layouts"] = "레이아웃"
L["Tutorial_LayoutsText"] = "RealUI에는 두 가지 레이아웃이 있습니다: %s, %s.\n\n• 레이아웃은 전문화에 따라 바뀝니다.\n• 레이아웃마다 위치와 크기가 따로 저장되므로, 지금 쓰는 레이아웃을 조정하십시오.\n• |cffffcc00/layoutswitch 1|r, |cffffcc00/layoutswitch 2|r로 직접 바꿀 수 있습니다."
L["Tutorial_Welcome"] = "RealUI에 오신 것을 환영합니다!"
L["Tutorial_WelcomeText"] = "RealUI는 게임 인터페이스의 대부분을 대신합니다. 두 가지 명령어로 설정을 엽니다:\n\n• |cffffcc00/realui|r: 설정 바를 엽니다. 각 아이콘은 해당 페이지를 엽니다.\n• |cffffcc00/realadv|r: 모든 설정이 있는 창을 엽니다. \"개요\" 페이지에서 무엇이 어디에 있는지 볼 수 있습니다.\n\n대부분의 변경 사항은 바로 보입니다. 다시 불러와야 하는 경우에는 창을 닫을 때 RealUI가 묻습니다."
--[[Translation missing --]]
--[[ L["Tweaks_CooldownCount"] = "Cooldown Count"--]] 
--[[Translation missing --]]
--[[ L["Tweaks_CooldownCountDesc"] = "Modifies the countdown text on cooldown swipes"--]] 
--[[Translation missing --]]
--[[ L["Tweaks_UITweaks"] = "UI Tweaks"--]] 
--[[Translation missing --]]
--[[ L["Tweaks_UITweaksDesc"] = "Minor functional tweaks for the default UI"--]] 
L["UnitFrames_AltBarStyle"] = "다른 바 스타일"
L["UnitFrames_AltBarStyleDesc"] = "어두운 전경이 줄어들면서 색이 있는 배경 바가 드러납니다. 끄면 일반적인 단색 채우기를 사용합니다."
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
L["UnitFrames_AurasElsewhere"] = "이 창의 강화 및 약화 효과는 \"오라\" 페이지에서 설정합니다."
L["UnitFrames_BackgroundColor"] = "배경 색상"
L["UnitFrames_BackgroundOpacity"] = "배경 불투명도"
L["UnitFrames_BarStyle"] = "바 스타일"
L["UnitFrames_BossAltPowerOnly"] = "보조 자원이 있을 때만 자원 바 표시"
L["UnitFrames_BossAltPowerOnlyDesc"] = "전투에 보조 자원이 없으면 우두머리의 자원 바를 숨깁니다. 끄면 마나 흡수나 차단이 중요한 전투에서도 우두머리의 마나가 보입니다."
L["UnitFrames_BossArenaHorizontal"] = "우두머리 및 투기장 가로 위치"
L["UnitFrames_BossArenaVertical"] = "우두머리 및 투기장 세로 위치"
L["UnitFrames_BossCastBars"] = "시전 바 표시"
L["UnitFrames_BossCastBarsDesc"] = "각 우두머리 창 아래의 시전 바입니다. 시전을 차단할 수 없는 동안 어두운 빨간색이 됩니다."
L["UnitFrames_BossHighlight"] = "현재 대상 강조"
L["UnitFrames_BossHighlightDesc"] = "현재 대상으로 잡은 우두머리의 창에 테두리를 표시합니다."
L["UnitFrames_BossNearTarget"] = "창이 대상 창 옆에 있어 두 슬라이더가 비활성화되었습니다. \"Screen edge\"일 때 작동합니다."
L["UnitFrames_BossNothingDragged"] = "이 창들을 끌어서 옮긴 적이 없어 \"Reset position\"이 비활성화되었습니다."
L["UnitFrames_BossUseDefaultDesc"] = "이 프로필에서 위에 선택한 값을 지워 우두머리 및 투기장 창이 계정 기본값을 따르게 합니다. 여기서 선택한 것이 없으면 비활성화됩니다."
--[[Translation missing --]]
--[[ L["UnitFrames_BuffCount"] = "Buff Count"--]] 
L["UnitFrames_CellHeight"] = "칸 높이"
L["UnitFrames_CellWidth"] = "칸 너비"
L["UnitFrames_ClassColorBackground"] = "배경에 직업 색상 사용"
L["UnitFrames_ClassColorForeground"] = "전경에 직업 색상 사용"
--[[Translation missing --]]
--[[ L["UnitFrames_DebuffCount"] = "Debuff Count"--]] 
L["UnitFrames_DebuffType"] = "약화 효과 유형 색상"
L["UnitFrames_DebuffTypeDesc"] = "왼쪽 위 모서리의 작은 사각형으로, 약화 효과 유형(마법, 저주, 질병, 독)에 따라 색이 바뀝니다. 내가 해제할 수 있는 것뿐 아니라 해당 유형의 모든 약화 효과에 표시됩니다."
L["UnitFrames_DispelIcon"] = "해제 가능한 약화 효과 아이콘"
L["UnitFrames_ForegroundColor"] = "전경 색상"
L["UnitFrames_ForegroundOpacity"] = "전경 불투명도"
L["UnitFrames_FrameSize"] = "창 크기"
--[[Translation missing --]]
--[[ L["UnitFrames_Gap"] = "Gap"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_GapDesc"] = "Vertical distance between each unit."--]] 
L["UnitFrames_Grid2"] = "Grid2가 파티 창을 담당하고 있습니다. 켜져 있는 동안 RealUI의 공격대 및 파티 창은 작동하지 않으므로 관련 설정이 비활성화됩니다."
L["UnitFrames_GroupNothingDragged"] = "이 레이아웃에서 이 창들을 끌어서 옮긴 적이 없어 \"Reset position\"이 비활성화되었습니다."
L["UnitFrames_GroupPositionDesc"] = "행동 단축바 사이: 공격대 및 파티 창이 행동 단축바 사이 가운데에 놓이고, 단축바가 움직이면 따라가며, 공격대가 커지면 양쪽으로 늘어납니다. 왼쪽: 화면 왼쪽 가장자리. 현재 레이아웃에 적용됩니다. 직접 끌어 놓은 위치는 초기화할 때까지 이 선택보다 우선합니다."
L["UnitFrames_GroupsEnabledDesc"] = "RealUI의 파티 및 공격대 창을 표시합니다."
L["UnitFrames_GroupSharedNote"] = "파티와 공격대 창은 이 칸 설정을 함께 씁니다. 고정 위치는 각각 따로 있습니다. /realui 바에서 \"창 미리보기\"를 선택하고 끌어서 옮기세요. 레이아웃마다 위치를 따로 저장합니다."
L["UnitFrames_GroupsOff"] = "아래의 \"Enabled\"가 꺼져 있으면 배치할 공격대나 파티 창이 없으므로 위치 설정이 비활성화됩니다."
L["UnitFrames_GroupUseDefaultDesc"] = "현재 레이아웃에서 위에 선택한 값을 지워 공격대 및 파티 창이 계정 기본값을 따르게 합니다. 여기서 선택한 것이 없으면 비활성화됩니다."
L["UnitFrames_HealthBarColors"] = "생명력 바 색상 (플레이어, 대상, 우두머리)"
L["UnitFrames_HealthPrediction"] = "생명력 예측"
L["UnitFrames_HealthPredictionDesc"] = "생명력 바에 들어올 치유, 피해 흡수, 치유 흡수를 표시합니다."
L["UnitFrames_HealthTextColor"] = "생명력 문자 색상"
L["UnitFrames_HealthTextColorReset"] = "생명력 문자 색상 초기화"
L["UnitFrames_HoTsOnly"] = "지속 치유/보호막만"
L["UnitFrames_HoTsOnlyDesc"] = "왼쪽 아이콘을 내 모든 강화 효과 대신 선별된 지속 치유 및 보호막 목록으로 제한합니다."
--[[Translation missing --]]
--[[ L["UnitFrames_ModifierKey"] = "Modifier Key"--]] 
L["UnitFrames_MyBuffsCount"] = "표시할 내 강화 효과 수"
L["UnitFrames_MyBuffsCountDesc"] = "한 칸에 표시할 내 강화 효과의 최대 개수입니다."
L["UnitFrames_MyBuffsIcon"] = "내 강화 효과 아이콘"
L["UnitFrames_NameTextColor"] = "이름 문자 색상"
L["UnitFrames_NameTextColorReset"] = "이름 문자 색상 초기화"
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAuras"] = "Show NPC Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAurasDesc"] = "Show Buffs/Debuffs cast by NPCs."--]] 
L["UnitFrames_OutOfRangeOpacity"] = "사거리 밖 불투명도"
L["UnitFrames_OutOfRangeOpacityDesc"] = "사거리 밖에 있는 플레이어 칸의 불투명한 정도입니다."
L["UnitFrames_PartyRow"] = "파티 창 가로 배열"
L["UnitFrames_PartyRowDesc"] = "두 레이아웃 모두(사용 중인 사용자 프로필이 있으면 그것도)에서 파티 창을 세로 대신 가로로 배열합니다."
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAuras"] = "Show Player Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAurasDesc"] = "Show Buffs/Debuffs cast by you."--]] 
L["UnitFrames_PowerTextColor"] = "자원 문자 색상"
L["UnitFrames_PowerTextColorReset"] = "자원 문자 색상 초기화"
L["UnitFrames_ReverseFillDesc"] = "이 창의 바가 채워지는 방향을 뒤집습니다."
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocus"] = "Click to set Focus"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocusDesc"] = "Set focus by click+modifier on a Unit Frame."--]] 
L["UnitFrames_Spacing"] = "간격"
L["UnitFrames_StatusTextOutline"] = "상태 문자 외곽선"
L["UnitFrames_StatusTextOutline_Outline"] = "외곽선"
L["UnitFrames_StatusTextOutline_Shadow"] = "그림자"
L["UnitFrames_StatusTextOutline_Thick"] = "굵은 외곽선"
L["UnitFrames_StatusTextOutlineDesc"] = "생명력 및 자원 문자의 외곽선을 선택합니다."
L["UnitFrames_TextColors"] = "문자 색상"
--[[Translation missing --]]
--[[ L["UnitFrames_Units"] = "Units"--]] 
L["Version"] = "번역"
--[[Translation missing --]]
--[[ L["WorldMarker"] = "World Marker"--]] 
--[[Translation missing --]]
--[[ L["WorldMarker_Show"] = "Show the World Marker in..."--]] 
--[[Translation missing --]]
--[[ L["WorldMarkerDesc"] = "Quick access to World Markers"--]] 
-- cf-localization end
end
