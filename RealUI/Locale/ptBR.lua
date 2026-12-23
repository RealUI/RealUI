local _, private = ...

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L

if RealUI.locale == "ptBR" then

-- cf-localization: locale="ptBR", format="lua_additive_table", handle-unlocalized="comment"
--[[Translation missing --]]
--[[ L["ActionBars_ActionBarsDesc"] = "Modify the position and size of the Action Bars."--]] 
L["ActionBars_BarPlacementDesc"] = "|cffffcc00HuD Layout|r: as barras 1-5 são posicionadas por \"Center bars\", \"Side bars\", \"Inverter a ordem das barras\" e \"Barras superiores: vertical\", e seguem o HuD.\n\n|cffffcc00Free|r: você posiciona cada uma das barras 1-5, e elas ficam onde você as colocar. A primeira mudança para \"Free\" deixa cada barra onde está; ao voltar, elas retornam ao \"HuD Layout\" e suas posições ficam guardadas para a próxima mudança para \"Free\"."
L["ActionBars_BarsOff"] = "Esmaecido porque o RealUI ActionBars não está em execução, então não há barras para posicionar."
--[[Translation missing --]]
--[[ L["ActionBars_Center"] = "Center"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_CenterDesc"] = "Adjust the location of the three center action bars."--]] 
--[[Translation missing --]]
--[[ L["ActionBars_CenterOption"] = "%d Center - %d Bottom"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_EAB"] = "Extra Action Button"--]] 
L["ActionBars_FreeLayoutNote"] = "\"Center bars\", \"Side bars\", \"Inverter a ordem das barras\" e \"Barras superiores: vertical\" mantêm seus valores e voltam a valer quando \"Bar Placement\" retorna a \"HuD Layout\"."
L["ActionBars_FreeOnly"] = "Os botões de redefinir e copiar ficam esmaecidos enquanto \"Bar Placement\" for \"HuD Layout\": eles agem nas posições de \"Free\"."
--[[Translation missing --]]
--[[ L["ActionBars_Move"] = "Move %s"--]] 
--[[Translation missing --]]
--[[ L["ActionBars_MoveDesc"] = "Check to allow RealUI to control the position of the %s."--]] 
L["ActionBars_NagaBar"] = "Barra 6 (Razer Naga)"
L["ActionBars_NagaBarDesc"] = "Liga ou desliga a barra de ação 6 nos dois layouts: 12 botões em 4 fileiras de 3, para um Razer Naga ou outro mouse com muitos botões laterais. Ela fica logo à direita das barras de ação centrais até você movê-la. As barras 7 e 8 são barras extras com o próprio botão de ativação nesta página."
L["ActionBars_NagaBarElsewhere"] = "Ligada ou desligada com \"%s\" na aba \"Layout\"."
L["ActionBars_NagaBarWizard"] = "%s, 4 fileiras de 3 botões"
L["ActionBars_OrderDown"] = "Barras 1-2-3"
L["ActionBars_OrderUp"] = "Barras 3-2-1"
--[[Translation missing --]]
--[[ L["ActionBars_Pet"] = "Pet Bar"--]] 
L["ActionBars_ReverseOrder"] = "Inverter a ordem das barras"
L["ActionBars_ReverseOrderDesc"] = "Empilha as barras principais como 3-2-1 de cima para baixo, com a barra 1 por último, em vez de 1-2-3."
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
L["ActionBars_TopVertical"] = "Barras superiores: vertical"
--[[Translation missing --]]
--[[ L["Alert_CantOpenInCombat"] = "Cannot open RealUI Configuration while in combat."--]] 
--[[Translation missing --]]
--[[ L["Alert_CombatLockdown"] = "Combat Lockdown"--]] 
--[[Translation missing --]]
--[[ L["Alert_WaitCombatLockdown"] = "Combat restrictions are active. The UI will be updated when out of combat."--]] 
L["Appearance_AddonMissing"] = "Um visual fica esmaecido quando o addon dele não está instalado."
--[[Translation missing --]]
--[[ L["Appearance_ButtonColor"] = "Button Color"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorHealth"] = "Class Colored Health"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorNames"] = "Class Colored Names"--]] 
L["Appearance_ColorMode"] = "Modo de cor"
L["Appearance_ColorModeHDR"] = "Modo de cor: HDR"
L["Appearance_ColorUnchanged"] = "Redefinir fica esmaecido em uma cor que você não alterou: ela já segue o modo de cor."
L["Appearance_ConfigBar"] = "a barra que /realui abre"
--[[Translation missing --]]
--[[ L["Appearance_FrameColor"] = "Frame Color"--]] 
--[[Translation missing --]]
--[[ L["Appearance_HighRes"] = "High Resolution"--]] 
--[[Translation missing --]]
--[[ L["Appearance_HighResDesc"] = "This will double the current UI Scale to make interface elements easier to see.\\n\\nNote: This is only recommended when using a display with a vertical resolution of 1440 px or larger."--]] 
L["Appearance_ModScale"] = "Escala da Infobar e da barra de configuração"
L["Appearance_ModScaleDesc"] = "O tamanho destas duas, além da escala da interface. Nada mais muda.\n\n%s"
--[[Translation missing --]]
--[[ L["Appearance_Pixel"] = "Pixel Perfect"--]] 
--[[Translation missing --]]
--[[ L["Appearance_PixelDesc"] = "Sets the scale of the UI so that an in-game pixel matches your physical screen's pixels."--]] 
L["Appearance_PixelLocksScale"] = "\"Custom UI Scale\" fica esmaecido enquanto \"Pixel Perfect\" estiver ligado, porque a escala é então calculada pela sua tela."
--[[Translation missing --]]
--[[ L["Appearance_Skins"] = "Skins"--]] 
--[[Translation missing --]]
--[[ L["Appearance_StripeOpacity"] = "Stripe Opacity"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScale"] = "Custom UI Scale"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScaleDesc"] = "Set a custom UI scale (%.2f - %.2f). Note: UI elements may lose their sharp appearance."--]] 
L["Appearance_WorldMapSkin"] = "Aplicar visual ao mapa-múndi"
L["Appearance_WorldMapSkinDesc"] = "Desenha o mapa-múndi no estilo do RealUI. Desmarque se aparecerem erros dos marcadores do mapa (\"ação bloqueada\", SetPassThroughButtons): o mapa da Blizzard não os tem. As coordenadas aparecem nos dois casos."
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
L["CastBars_CenterHorizontally"] = "Centralizar na horizontal"
L["CastBars_CenterHorizontallyDesc"] = "Ancora esta barra de lançamento na tela, centralizada da esquerda para a direita. A altura não muda."
--[[Translation missing --]]
--[[ L["CastBars_Inside"] = "Inside"--]] 
--[[Translation missing --]]
--[[ L["CastBars_InsideDesc"] = "Name and duration are displayed on the left for the player and on the right for the target."--]] 
L["CastBars_ShowGCD"] = "Mostrar a recarga global"
L["CastBars_ShowGCDDesc"] = "Mostra a recarga global na barra de lançamento."
L["CastBars_ShowSwing"] = "Mostrar o cronômetro de golpes"
L["CastBars_ShowSwingDesc"] = "Mostra o cronômetro dos seus golpes corpo a corpo (e à distância, para Caçadores) como barras finas ao lado da barra de lançamento. Substitui o da Blizzard enquanto estiver ligado."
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
L["CombatFade_Off"] = "Os controles de opacidade ficam esmaecidos enquanto \"Combat Fade\" estiver desligado."
--[[Translation missing --]]
--[[ L["CombatFade_Target"] = "Target Selected"--]] 
--[[Translation missing --]]
--[[ L["CombatText"] = "Combat Text"--]] 
L["CombatText_Blizzard"] = "Texto de combate flutuante da Blizzard"
L["CombatText_BlizzardDamage"] = "Números de dano sobre o alvo"
L["CombatText_BlizzardDamageDesc"] = "Mostra os números da Blizzard para o dano que você causa, sobre a unidade atingida."
L["CombatText_BlizzardHealing"] = "Números de cura sobre o alvo"
L["CombatText_BlizzardHealingDesc"] = "Mostra os números da Blizzard para a cura que você faz, sobre a unidade curada."
L["CombatText_BlizzardNameplates"] = "Números de dano nas placas de nome"
L["CombatText_BlizzardNameplatesDesc"] = "Mostra os números grandes de dano da Blizzard nas placas de nome inimigas."
L["CombatText_BlizzardNote"] = "O texto de combate flutuante da própria Blizzard. Desligue estas opções para ver só o texto de combate do RealUI."
L["CombatText_BlizzardSelf"] = "Texto de combate sobre o seu personagem"
L["CombatText_BlizzardSelfDesc"] = "Mostra o texto da Blizzard para o dano e a cura que você recebe, sobre o seu personagem."
L["CombatText_FontFace"] = "Fonte"
L["CombatText_FontSize"] = "Tamanho da fonte"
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
L["DragFramesDesc"] = "Permite mover livremente as janelas padrão da interface. Para desligar, é preciso recarregar a interface."
L["EditMode_NotReady"] = "Os layouts do Modo de Edição do RealUI |cffff4444não estão prontos|r, então os dois controles abaixo ficam esmaecidos. Recarregue a interface para tentar de novo."
L["EventNotifier_EnabledDesc"] = "Mostra avisos de convites do calendário, eventos da guilda e inimigos raros no minimapa. Ao ligar aqui, o calendário só é verificado depois da próxima tela de carregamento."
L["Extras_LootMissing"] = "\"Instant loot\" fica esmaecido porque o módulo de saque do RealUI não foi carregado."
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts_Chat"] = "Chat Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_ChatDesc"] = "This font is used for the chat box and occasionally numbers."--]] 
L["Fonts_Crit"] = "Fonte de críticos e avisos"
--[[Translation missing --]]
--[[ L["Fonts_Header"] = "Header Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_HeaderDesc"] = "This font is used primarily for titles and headers."--]] 
--[[Translation missing --]]
--[[ L["Fonts_Normal"] = "Normal Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_NormalDesc"] = "This font is used for most of the UI such as tooltips, quests, and objectives."--]] 
L["General_AccountDefaultUsed"] = "\"Use the account default\" fica esmaecido porque o padrão da conta já está em uso."
--[[Translation missing --]]
--[[ L["General_AnchorPoint"] = "Anchor Point"--]] 
L["General_AnchorTo"] = "Ancorar em"
L["General_AnchorToCastBarDesc"] = "Ancora esta barra de lançamento na tela ou a prende a um quadro de unidade para que ela o siga.\n\nQuando presa, os deslocamentos abaixo são medidos a partir do quadro de unidade, não da tela."
L["General_AnchorToResourceDesc"] = "Ancora o recurso de classe na tela ou o prende a um quadro de unidade para que ele o siga.\n\nQuando preso, os deslocamentos abaixo são medidos a partir do quadro de unidade, não da tela."
L["General_AnchorToScreen"] = "Tela"
L["General_AnchorToUnitDesc"] = "Prende este quadro a um quadro de unidade para que ele o siga, ou o deixa na tela.\n\nSugerido: |cff00ff00%s|r.\n\nEste quadro já começa posicionado em relação a %s, mas esse vínculo se perde assim que ele é arrastado. Prender o restaura de vez: o deslocamento é salvo em relação à âncora, e o quadro a segue, não importa qual dos dois se mova.\n\nQuando preso, os deslocamentos X/Y acima deixam de valer. Arraste o quadro para o ajuste fino; o movimento é salvo como um deslocamento da âncora."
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
L["General_LockDesc"] = "Desmarque para mover com o mouse. Não é salvo: após recarregar, volta a ficar travado."
L["General_LockedBy"] = "Esmaecido enquanto \"%s\" estiver desligado."
L["General_LockedByPage"] = "Esmaecido enquanto %s estiver desligado. Marque \"Enabled\" no topo desta página para ligar."
L["General_NeedsReload"] = "É preciso recarregar a interface para ter efeito."
--[[Translation missing --]]
--[[ L["General_NoteParent"] = "To find the name of a frame, type /fstack and hover over the frame you want to attach to. Use ALT to cycle the green highlight area"--]] 
--[[Translation missing --]]
--[[ L["General_NoteReload"] = "Note: You will need to reload the UI (/rl) for changes to take effect."--]] 
L["General_NothingDragged"] = "\"%s\" fica esmaecido porque este quadro não foi movido à mão."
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
L["HuD_EditModeDPSTank"] = "Layout do Modo de Edição: DPS/Tanque"
L["HuD_EditModeDPSTankDesc"] = "O layout do Modo de Edição que o RealUI mantém ativo para especializações de DPS e tanque. Padrão: RealUI."
L["HuD_EditModeHealing"] = "Layout do Modo de Edição: Cura"
L["HuD_EditModeHealingDesc"] = "O layout do Modo de Edição que o RealUI mantém ativo para especializações de cura. Padrão: RealUI-Healing."
--[[Translation missing --]]
--[[ L["HuD_Height"] = "Height"--]] 
L["HuD_Horizontal"] = "HuD: horizontal"
L["HuD_HorizontalDesc"] = "Ajusta a posição horizontal dos quadros de unidade e do que está preso a eles. As barras de ação e os quadros de chefe e arena ficam onde estão."
L["HuD_ReattachDesc"] = "Os elementos que você arrastou à mão deixam de seguir os controles \"HuD: vertical\" e \"Anchor Width\" — eles ficam onde você os soltou. Isto apaga essas posições no layout atual para que os controles voltem a movê-los.\n\nBarras de lançamento e recursos de classe presos a um quadro de unidade não são afetados, nem as âncoras de grupo e raide."
L["HuD_ReattachDone"] = "|cff30d0ffRealUI|r: %d elemento(s) do HuD religado(s) aos controles de posição."
L["HuD_ReattachUndone"] = "|cff30d0ffRealUI|r: %d posição(ões) definida(s) à mão restaurada(s)."
--[[Translation missing --]]
--[[ L["HuD_ReverseBars"] = "Colored when full"--]] 
L["HuD_ShowElements"] = "Prévia dos quadros"
--[[Translation missing --]]
--[[ L["HuD_Uninterruptible"] = "Uninterruptible"--]] 
--[[Translation missing --]]
--[[ L["HuD_UseLarge"] = "Use Large HuD"--]] 
--[[Translation missing --]]
--[[ L["HuD_UseLargeDesc"] = "Increases size of key HuD elements (Unit Frames, etc)."--]] 
L["HuD_Vertical"] = "HuD: vertical"
--[[Translation missing --]]
--[[ L["HuD_VerticalDesc"] = "Adjust the vertical position of the entire HuD."--]] 
--[[Translation missing --]]
--[[ L["HuD_Width"] = "Width"--]] 
--[[Translation missing --]]
--[[ L["Infobar"] = "Infobar"--]] 
--[[Translation missing --]]
--[[ L["Infobar_AllBlocks"] = "All Blocks"--]] 
L["Infobar_BackgroundOpacity"] = "Opacidade do fundo"
L["Infobar_BackgroundOpacityDesc"] = "O quanto o fundo da Infobar é opaco."
--[[Translation missing --]]
--[[ L["Infobar_BlockGap"] = "Block Gap"--]] 
--[[Translation missing --]]
--[[ L["Infobar_BlockGapDesc"] = "The amount of space between each block."--]] 
L["Infobar_BlockLocked"] = "\"Show label\" e \"Show icon\" ficam esmaecidos em um bloco desligado."
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_Lock"] = "Travar a Infobar"
L["Infobar_LockDesc"] = "Desmarque para mover os blocos da Infobar com o mouse. Não é salvo: após recarregar, ela volta a ficar travada."
L["Infobar_NoProgress"] = "As duas opções das barras de status ficam esmaecidas enquanto o bloco de progresso abaixo estiver desligado."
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
L["Install_WizardMayReset"] = "|cffffcc00⚠|r O assistente de instalação pode redefinir esta opção na primeira configuração ou em uma atualização."
--[[Translation missing --]]
--[[ L["Inventory"] = "Inventory"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilter"] = "Create a new filter bag"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilterDesc"] = "New filter bags cannot share a name with an existing one. They are not case sensitive."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Duplicate"] = "A filter with this name already exists."--]] 
L["Inventory_FilterLocked"] = "A posição de um filtro e os botões para subir e descer ficam esmaecidos enquanto esse filtro estiver desativado."
--[[Translation missing --]]
--[[ L["Inventory_MaxHeight"] = "Max Height"--]] 
--[[Translation missing --]]
--[[ L["Inventory_MaxHeightDesc"] = "The height at which Inventory will create a new column, as a percentage of screen height."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Restack"] = "Re-stack Items"--]] 
--[[Translation missing --]]
--[[ L["Inventory_SellJunk"] = "Auto Sell Junk"--]] 
L["Inventory_SellJunkDesc"] = "Vende o que está na bolsa de lixo quando você fala com um comerciante."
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
L["Layout_LinkDesc"] = "Mantém o lugar e o tamanho do HuD iguais nos layouts DPS/Tank e Healing: \"HuD: vertical\" e \"HuD: horizontal\", \"Barras superiores: vertical\" das barras de ação, \"Anchor Width\" dos quadros de unidade, a posição dos quadros de chefe e o tamanho do HuD. Ao ligar, todas as posições salvas do layout atual são copiadas para o outro. Todo o resto continua separado por layout.\n\n|cffffcc00Para toda a conta:|r esta opção vale para todos os personagens, porque todos compartilham os dois perfis de layout em que ela grava. |cff808080/realui resetchar|r não a apaga."
L["Minimap_GathererMissing"] = "\"Gatherer toggle\" fica esmaecido porque o addon Gatherer não está instalado."
L["Minimap_HideAddonBox"] = "Ocultar a caixa de addons"
L["Minimap_HideAddonBoxDesc"] = "Oculta a caixa de addons do minimapa enquanto o bloco de addons da Infobar estiver ligado. Desmarque para ver os dois."
L["Minimap_HideDiel"] = "Ocultar o indicador de dia e noite"
L["Minimap_HideDielDesc"] = "Oculta o indicador de dia e noite do minimapa enquanto o relógio da Infobar o mostrar como ícone. Desmarque para ver os dois."
L["MirrorBar_EnabledDesc"] = "Substitui as barras de fôlego, fadiga e Fingir de Morto da Blizzard pelas do RealUI. Ao desligar, é preciso recarregar a interface para as barras da Blizzard voltarem."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "Ajusta o tamanho dos alertas de feitiço ao redor do seu personagem."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Pages_AroundCharacter"] = "Ao redor do seu personagem"
L["Pages_Auras"] = "Auras"
L["Pages_AurasOff"] = "Os quadros de bônus e penalidades da Blizzard, no canto superior direito da tela, mostram os seus. Os quadros de alvo, foco, alvo do alvo, chefe e arena não mostram auras."
L["Pages_BuildError"] = "Não foi possível criar esta página por causa de um erro em %s."
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "Placas de nome"
L["Pages_NotInstalled"] = "%s não está instalado."
L["Pages_Off"] = "%s está desligado. Ligue-o na página \"Components\" ou na lista de addons e recarregue."
L["Pages_RealUI"] = "O próprio RealUI"
L["Pages_RestOfScreen"] = "O resto da tela"
L["Pages_StandingDown"] = "%s está em espera porque outro addon faz o trabalho dele. Desligue esse addon na lista de addons e recarregue para usá-lo."
L["Pages_Tracker"] = "Rastreador de objetivos"
--[[Translation missing --]]
--[[ L["Patch_DoApply"] = "A patch has been applied, the UI must be reloaded for the changes to take affect."--]] 
--[[Translation missing --]]
--[[ L["Patch_MiniPatch"] = "RealUI Mini Patch"--]] 
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_NothingToDelete"] = "\"Delete Profile\" fica esmaecido porque não há perfil para excluir: RealUI, RealUI-Healing e os perfis em uso são sempre mantidos."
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
L["Scope_Account"] = "todos os personagens desta conta, nos dois layouts."
L["Scope_Appearance"] = "o perfil Skins em uso. Todos os personagens compartilham um, a menos que você o vincule ao layout na página \"Profiles\". As opções salvas em outro lugar avisam."
L["Scope_Character"] = "este personagem."
L["Scope_Class"] = "todos os seus personagens desta classe, nos dois layouts. \"Enabled\" é salvo somente para o layout %s."
L["Scope_ControlAccount"] = "Salvo para todos os personagens."
L["Scope_ControlCharacter"] = "Salvo somente para este personagem."
L["Scope_ControlMinimap"] = "Salvo conforme \"Position Scope\", acima."
L["Scope_ControlPerLayout"] = "Salvo por layout."
L["Scope_Extras"] = "o layout %s, para cada personagem que o usa. O outro layout mantém os próprios. As opções marcadas como \"Account-wide\" são salvas para todos os personagens."
L["Scope_Frames"] = "Frame Mover: o layout %s, para cada personagem que o usa. Modo de Edição: este personagem. Draggable Frames: todos os personagens."
L["Scope_HuD"] = "o layout %s, para cada personagem que o usa. O outro layout mantém os próprios. O layout e os dois layouts do Modo de Edição são salvos para este personagem; \"Link Layouts\", para todos."
L["Scope_Inventory"] = "todos os personagens desta conta, nos dois layouts. O lugar para onde você arrasta as bolsas é salvo para este personagem."
L["Scope_Layout"] = "o layout %s, para cada personagem que o usa. O outro layout mantém os próprios."
L["Scope_LayoutMixed"] = "o layout %s, para cada personagem que o usa. O outro layout mantém os próprios. As opções salvas em outro lugar avisam."
L["Scope_Minimap"] = "o layout %s, para cada personagem que o usa. O outro layout mantém os próprios. O lugar do minimapa é salvo à parte: veja a aba \"Position\"."
L["Scope_Overview"] = "nada aqui. Todas as outras páginas começam com uma linha como esta; o significado das palavras está mais abaixo."
L["Scope_Profiles"] = "os perfis são compartilhados por todos os personagens. O perfil usado por cada especialização e as opções de vínculo são salvos para este personagem."
L["Scope_SavedFor"] = "|cffffcc00Salvo para:|r %s"
L["Scope_Systems"] = "opções dos módulos e monitor de desempenho: o layout %s, para cada personagem que o usa. GC Mode: com o perfil Skins, para todos os personagens, a menos que esteja vinculado ao layout."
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
L["Systems_ModuleActionBars"] = "Layout das barras de ação"
L["Systems_ModuleCooldownCount"] = "Contagem de recarga"
L["Systems_ModuleEventNotifier"] = "Avisos de eventos"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleLoot"] = "Janelas de saque"
L["Systems_ModuleSpellAlerts"] = "Alertas de feitiço"
L["Systems_ModuleWorldMarker"] = "Botões de marcadores de mundo"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorOff"] = "\"Side\" e os deslocamentos ficam esmaecidos enquanto \"Anchor to Cursor\" estiver desligado."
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
L["UnitFrames_AltBarStyle"] = "Estilo de barra alternativo"
L["UnitFrames_AltBarStyleDesc"] = "Usa um primeiro plano escuro que encolhe e revela uma barra de fundo colorida. Desligado, as barras usam o preenchimento normal de cor sólida."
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
L["UnitFrames_AurasElsewhere"] = "Os bônus e penalidades deste quadro são configurados na página \"Auras\"."
L["UnitFrames_BackgroundColor"] = "Cor do fundo"
L["UnitFrames_BackgroundOpacity"] = "Opacidade do fundo"
L["UnitFrames_BarStyle"] = "Estilo de barra"
L["UnitFrames_BossAltPowerOnly"] = "Barra de poder só com poder alternativo"
L["UnitFrames_BossAltPowerOnlyDesc"] = "Oculta a barra de poder do chefe, a menos que o encontro use poder alternativo. Desligado, a mana do chefe continua visível em lutas de dreno ou interrupção."
L["UnitFrames_BossArenaHorizontal"] = "Chefe e arena: horizontal"
L["UnitFrames_BossArenaVertical"] = "Chefe e arena: vertical"
L["UnitFrames_BossCastBars"] = "Mostrar barras de lançamento"
L["UnitFrames_BossCastBarsDesc"] = "Uma barra de lançamento sob cada quadro de chefe. Fica vermelho-escura enquanto o lançamento não puder ser interrompido."
L["UnitFrames_BossHighlight"] = "Destacar o alvo atual"
L["UnitFrames_BossHighlightDesc"] = "Uma borda ao redor do quadro do chefe que é o seu alvo."
L["UnitFrames_BossNearTarget"] = "Os dois controles ficam esmaecidos porque os quadros estão ao lado do quadro do seu alvo. Eles funcionam com \"Screen edge\"."
L["UnitFrames_BossNothingDragged"] = "\"Reset position\" fica esmaecido porque você não arrastou estes quadros."
L["UnitFrames_BossUseDefaultDesc"] = "Apaga a escolha feita acima neste perfil, para que os quadros de chefe e arena sigam o padrão da conta. Esmaecido enquanto nada for escolhido aqui."
--[[Translation missing --]]
--[[ L["UnitFrames_BuffCount"] = "Buff Count"--]] 
L["UnitFrames_CellHeight"] = "Altura da célula"
L["UnitFrames_CellWidth"] = "Largura da célula"
L["UnitFrames_ClassColorBackground"] = "Cor de classe no fundo"
L["UnitFrames_ClassColorForeground"] = "Cor de classe no primeiro plano"
--[[Translation missing --]]
--[[ L["UnitFrames_DebuffCount"] = "Debuff Count"--]] 
L["UnitFrames_DebuffType"] = "Cor do tipo de penalidade"
L["UnitFrames_DebuffTypeDesc"] = "Um quadradinho no canto superior esquerdo, colorido pelo tipo de penalidade (magia, maldição, doença, veneno), para qualquer penalidade desses tipos, não só as que você pode dissipar."
L["UnitFrames_DispelIcon"] = "Ícone de penalidade dissipável"
L["UnitFrames_ForegroundColor"] = "Cor do primeiro plano"
L["UnitFrames_ForegroundOpacity"] = "Opacidade do primeiro plano"
L["UnitFrames_FrameSize"] = "Tamanho do quadro"
--[[Translation missing --]]
--[[ L["UnitFrames_Gap"] = "Gap"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_GapDesc"] = "Vertical distance between each unit."--]] 
L["UnitFrames_Grid2"] = "O Grid2 está cuidando dos quadros de grupo. Os quadros de raide e grupo do RealUI ficam inativos enquanto ele estiver ligado, então as opções deles ficam esmaecidas."
L["UnitFrames_GroupNothingDragged"] = "\"Reset position\" fica esmaecido porque você não arrastou estes quadros neste layout."
L["UnitFrames_GroupPositionDesc"] = "Com as barras de ação: os quadros de raide e grupo ficam centralizados entre as suas barras de ação, seguem-nas quando elas se movem e crescem para os dois lados com a raide. Lado esquerdo: na borda esquerda da tela. Vale para o layout atual. Uma posição arrastada à mão prevalece sobre esta escolha até você redefini-la."
L["UnitFrames_GroupsEnabledDesc"] = "Mostra os quadros de grupo e raide do RealUI."
L["UnitFrames_GroupSharedNote"] = "Os quadros de grupo e raide compartilham estas opções de célula. Cada um tem a própria âncora: marque \"Prévia dos quadros\" na barra do /realui para arrastá-los. Cada layout mantém as próprias posições."
L["UnitFrames_GroupsOff"] = "Os controles de posição ficam esmaecidos enquanto \"Enabled\", abaixo, estiver desligado: não há quadros de raide ou grupo para posicionar."
L["UnitFrames_GroupUseDefaultDesc"] = "Apaga a escolha feita acima no layout atual, para que os quadros de raide e grupo sigam o padrão da conta. Esmaecido enquanto nada for escolhido aqui."
L["UnitFrames_HealthBarColors"] = "Cores das barras de vida (jogador, alvo e chefe)"
L["UnitFrames_HealthPrediction"] = "Previsão de vida"
L["UnitFrames_HealthPredictionDesc"] = "Mostra curas a caminho, absorção de dano e absorção de cura nas barras de vida."
L["UnitFrames_HealthTextColor"] = "Cor do texto de vida"
L["UnitFrames_HealthTextColorReset"] = "Redefinir a cor do texto de vida"
L["UnitFrames_HoTsOnly"] = "Só HoTs e escudos"
L["UnitFrames_HoTsOnlyDesc"] = "Limita os ícones da esquerda a uma lista selecionada de curas periódicas e escudos, em vez de todos os seus bônus."
--[[Translation missing --]]
--[[ L["UnitFrames_ModifierKey"] = "Modifier Key"--]] 
L["UnitFrames_MyBuffsCount"] = "Meus bônus exibidos"
L["UnitFrames_MyBuffsCountDesc"] = "O máximo de bônus seus que uma célula mostra."
L["UnitFrames_MyBuffsIcon"] = "Ícone dos meus bônus"
L["UnitFrames_NameTextColor"] = "Cor do texto do nome"
L["UnitFrames_NameTextColorReset"] = "Redefinir a cor do texto do nome"
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAuras"] = "Show NPC Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAurasDesc"] = "Show Buffs/Debuffs cast by NPCs."--]] 
L["UnitFrames_OutOfRangeOpacity"] = "Opacidade fora de alcance"
L["UnitFrames_OutOfRangeOpacityDesc"] = "O quanto é opaca a célula de um jogador fora do seu alcance."
L["UnitFrames_PartyRow"] = "Quadros de grupo em fileira"
L["UnitFrames_PartyRowDesc"] = "Organiza os quadros de grupo em fileira em vez de coluna, nos dois layouts (e no perfil personalizado em uso, se houver)."
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAuras"] = "Show Player Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAurasDesc"] = "Show Buffs/Debuffs cast by you."--]] 
L["UnitFrames_PowerTextColor"] = "Cor do texto de poder"
L["UnitFrames_PowerTextColorReset"] = "Redefinir a cor do texto de poder"
L["UnitFrames_ReverseFillDesc"] = "Inverte a direção de preenchimento das barras deste quadro."
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocus"] = "Click to set Focus"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocusDesc"] = "Set focus by click+modifier on a Unit Frame."--]] 
L["UnitFrames_Spacing"] = "Espaçamento"
L["UnitFrames_StatusTextOutline"] = "Contorno do texto de status"
L["UnitFrames_StatusTextOutline_Outline"] = "Contorno"
L["UnitFrames_StatusTextOutline_Shadow"] = "Sombra"
L["UnitFrames_StatusTextOutline_Thick"] = "Contorno grosso"
L["UnitFrames_StatusTextOutlineDesc"] = "Escolha o contorno do texto de vida e poder."
L["UnitFrames_TextColors"] = "Cores do texto"
--[[Translation missing --]]
--[[ L["UnitFrames_Units"] = "Units"--]] 
L["Version"] = "Versão"
--[[Translation missing --]]
--[[ L["WorldMarker"] = "World Marker"--]] 
--[[Translation missing --]]
--[[ L["WorldMarker_Show"] = "Show the World Marker in..."--]] 
--[[Translation missing --]]
--[[ L["WorldMarkerDesc"] = "Quick access to World Markers"--]] 
-- cf-localization end
end
