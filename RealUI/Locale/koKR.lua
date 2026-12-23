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
L["Appearance_AddonMissing"] = "해당 애드온이 설치되어 있지 않으면 스킨이 비활성화됩니다."
--[[Translation missing --]]
--[[ L["Appearance_ButtonColor"] = "Button Color"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorHealth"] = "Class Colored Health"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorNames"] = "Class Colored Names"--]] 
L["Appearance_ColorMode"] = "색상 모드"
L["Appearance_ColorModeHDR"] = "색상 모드: HDR"
L["Appearance_ColorUnchanged"] = "변경하지 않은 색상의 초기화 버튼은 비활성화됩니다. 이미 색상 모드를 따르고 있습니다."
L["Appearance_ConfigBar"] = "/realui로 여는 설정 바"
--[[Translation missing --]]
--[[ L["Appearance_FrameColor"] = "Frame Color"--]] 
--[[Translation missing --]]
--[[ L["Appearance_HighRes"] = "High Resolution"--]] 
--[[Translation missing --]]
--[[ L["Appearance_HighResDesc"] = "This will double the current UI Scale to make interface elements easier to see.\\n\\nNote: This is only recommended when using a display with a vertical resolution of 1440 px or larger."--]] 
L["Appearance_ModScale"] = "Infobar 및 설정 바 크기 비율"
L["Appearance_ModScaleDesc"] = "UI 크기 비율에 더해 이 두 가지의 크기를 정합니다. 다른 것은 바뀌지 않습니다.\n\n%s"
--[[Translation missing --]]
--[[ L["Appearance_Pixel"] = "Pixel Perfect"--]] 
--[[Translation missing --]]
--[[ L["Appearance_PixelDesc"] = "Sets the scale of the UI so that an in-game pixel matches your physical screen's pixels."--]] 
L["Appearance_PixelLocksScale"] = "\"Pixel Perfect\"가 켜져 있으면 화면에 맞춰 크기가 계산되므로 \"Custom UI Scale\"이 비활성화됩니다."
--[[Translation missing --]]
--[[ L["Appearance_Skins"] = "Skins"--]] 
--[[Translation missing --]]
--[[ L["Appearance_StripeOpacity"] = "Stripe Opacity"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScale"] = "Custom UI Scale"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScaleDesc"] = "Set a custom UI scale (%.2f - %.2f). Note: UI elements may lose their sharp appearance."--]] 
L["Appearance_WorldMapSkin"] = "세계 지도 꾸미기"
L["Appearance_WorldMapSkinDesc"] = "세계 지도를 RealUI 스타일로 그립니다. 지도 핀 때문에 오류(\"행동 차단됨\", SetPassThroughButtons)가 보이면 선택을 해제하세요. 블리자드 기본 지도에는 이 오류가 없습니다. 좌표는 어느 쪽이든 표시됩니다."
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
L["DragFramesDesc"] = "기본 UI 창을 자유롭게 옮길 수 있게 합니다. 끄려면 UI를 다시 불러와야 합니다."
L["EditMode_NotReady"] = "RealUI의 편집 모드 레이아웃이 |cffff4444준비되지 않아|r 아래 두 설정이 비활성화되었습니다. UI를 다시 불러와 다시 시도하세요."
L["EventNotifier_EnabledDesc"] = "달력 초대, 길드 일정, 미니맵의 희귀 몬스터를 알려 줍니다. 여기서 켜면 달력은 다음 로딩 화면 이후에 처음 확인합니다."
L["Extras_LootMissing"] = "RealUI의 전리품 모듈을 불러오지 못해 \"Instant loot\"가 비활성화되었습니다."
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
L["General_AccountDefaultUsed"] = "이미 계정 기본값을 사용 중이므로 \"Use the account default\"가 비활성화되었습니다."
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
--[[Translation missing --]]
--[[ L["General_Enabled"] = "Enabled"--]] 
--[[Translation missing --]]
--[[ L["General_EnabledDesc"] = "Enable/Disable %s"--]] 
--[[Translation missing --]]
--[[ L["General_InvalidParent"] = "The parent frame set for %s does not exist. Type /realadv and go to %s -> %s to set a new parent."--]] 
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
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_Lock"] = "Infobar 잠금"
L["Infobar_LockDesc"] = "선택을 해제하면 마우스로 Infobar 블록을 옮길 수 있습니다. 저장되지 않으며, 다시 불러오면 다시 잠깁니다."
L["Infobar_NoProgress"] = "아래의 진행도 블록이 꺼져 있으면 두 상태 바 설정이 비활성화됩니다."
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
L["Minimap_GathererMissing"] = "Gatherer 애드온이 설치되어 있지 않아 \"Gatherer toggle\"이 비활성화되었습니다."
L["Minimap_HideAddonBox"] = "애드온 상자 숨기기"
L["Minimap_HideAddonBoxDesc"] = "Infobar의 애드온 블록이 켜져 있는 동안 미니맵의 애드온 상자를 숨깁니다. 둘 다 보려면 선택을 해제하세요."
L["Minimap_HideDiel"] = "낮/밤 표시 숨기기"
L["Minimap_HideDielDesc"] = "Infobar 시계가 아이콘으로 보여 주는 동안 미니맵의 낮/밤 표시를 숨깁니다. 둘 다 보려면 선택을 해제하세요."
L["MirrorBar_EnabledDesc"] = "블리자드의 호흡, 피로, 죽은척하기 바를 RealUI의 바로 바꿉니다. 끈 뒤에는 UI를 다시 불러와야 블리자드의 바가 돌아옵니다."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "캐릭터 주위 주문 경보의 크기를 조절합니다."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Pages_AroundCharacter"] = "캐릭터 주위"
L["Pages_Auras"] = "오라"
L["Pages_AurasOff"] = "화면 오른쪽 위에 있는 블리자드의 강화 및 약화 효과 창이 내 효과를 표시합니다. 대상, 주시 대상, 대상의 대상, 우두머리, 투기장 창에는 오라가 표시되지 않습니다."
L["Pages_BuildError"] = "%s의 오류 때문에 이 페이지를 만들 수 없습니다."
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "이름표"
L["Pages_NotInstalled"] = "%s이(가) 설치되어 있지 않습니다."
L["Pages_Off"] = "%s이(가) 꺼져 있습니다. \"Components\" 페이지나 애드온 목록에서 켜고 다시 불러오세요."
L["Pages_RealUI"] = "RealUI 자체"
L["Pages_RestOfScreen"] = "화면의 나머지 부분"
L["Pages_StandingDown"] = "다른 애드온이 같은 일을 하고 있어 %s이(가) 대기 중입니다. 사용하려면 애드온 목록에서 그 애드온을 끄고 다시 불러오세요."
L["Pages_Tracker"] = "목표 추적기"
--[[Translation missing --]]
--[[ L["Patch_DoApply"] = "A patch has been applied, the UI must be reloaded for the changes to take affect."--]] 
--[[Translation missing --]]
--[[ L["Patch_MiniPatch"] = "RealUI Mini Patch"--]] 
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_NothingToDelete"] = "삭제할 프로필이 없어 \"Delete Profile\"이 비활성화되었습니다. RealUI, RealUI-Healing 및 사용 중인 프로필은 항상 유지됩니다."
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
L["Scope_Account"] = "이 계정의 모든 캐릭터, 두 레이아웃 모두."
L["Scope_Appearance"] = "사용 중인 Skins 프로필. \"Profiles\" 페이지에서 레이아웃과 연결하지 않으면 모든 캐릭터가 하나를 함께 씁니다. 다른 곳에 저장되는 설정은 따로 안내합니다."
L["Scope_Character"] = "이 캐릭터."
L["Scope_Class"] = "이 직업의 모든 내 캐릭터, 두 레이아웃 모두. \"Enabled\"는 %s 레이아웃에만 저장됩니다."
L["Scope_ControlAccount"] = "모든 캐릭터에 저장됩니다."
L["Scope_ControlCharacter"] = "이 캐릭터에만 저장됩니다."
L["Scope_ControlMinimap"] = "위의 \"Position Scope\"에 따라 저장됩니다."
L["Scope_ControlPerLayout"] = "레이아웃별로 저장됩니다."
L["Scope_Extras"] = "%s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 다른 레이아웃은 따로 저장됩니다. \"Account-wide\"로 표시된 설정은 모든 캐릭터에 저장됩니다."
L["Scope_Frames"] = "Frame Mover: %s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 편집 모드: 이 캐릭터. Draggable Frames: 모든 캐릭터."
L["Scope_HuD"] = "%s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 다른 레이아웃은 따로 저장됩니다. 레이아웃과 두 편집 모드 레이아웃은 이 캐릭터에, \"Link Layouts\"는 모든 캐릭터에 저장됩니다."
L["Scope_Inventory"] = "이 계정의 모든 캐릭터, 두 레이아웃 모두. 가방을 끌어다 놓은 위치는 이 캐릭터에 저장됩니다."
L["Scope_Layout"] = "%s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 다른 레이아웃은 따로 저장됩니다."
L["Scope_LayoutMixed"] = "%s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 다른 레이아웃은 따로 저장됩니다. 다른 곳에 저장되는 설정은 따로 안내합니다."
L["Scope_Minimap"] = "%s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. 다른 레이아웃은 따로 저장됩니다. 미니맵의 위치는 별도로 저장됩니다. \"Position\" 탭을 보세요."
L["Scope_Overview"] = "이 페이지에는 없습니다. 다른 모든 페이지는 이런 줄로 시작하며, 각 표현의 뜻은 아래에 있습니다."
L["Scope_Profiles"] = "프로필은 모든 캐릭터가 함께 씁니다. 전문화별로 쓰는 프로필과 연결 설정은 이 캐릭터에 저장됩니다."
L["Scope_SavedFor"] = "|cffffcc00저장 범위:|r %s"
L["Scope_Systems"] = "모듈 스위치와 성능 모니터: %s 레이아웃, 이 레이아웃을 쓰는 모든 캐릭터. GC Mode: Skins 프로필과 함께, 레이아웃에 연결하지 않았다면 모든 캐릭터."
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
L["Systems_ModuleActionBars"] = "행동 단축바 레이아웃"
L["Systems_ModuleCooldownCount"] = "재사용 대기시간 숫자"
L["Systems_ModuleEventNotifier"] = "일정 알림"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleLoot"] = "전리품 창"
L["Systems_ModuleSpellAlerts"] = "주문 경보"
L["Systems_ModuleWorldMarker"] = "공격대 위치 표시기 버튼"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorOff"] = "\"Anchor to Cursor\"가 꺼져 있으면 \"Side\"와 간격이 비활성화됩니다."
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
