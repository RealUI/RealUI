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
L["AltPowerBar"] = "Barra de poder alternativo"
L["AltPowerBar_Desc"] = "Substitui a barra de poder alternativo da Blizzard."
L["Appearance_AddonMissing"] = "Um visual fica esmaecido quando o addon dele não está instalado."
--[[Translation missing --]]
--[[ L["Appearance_ButtonColor"] = "Button Color"--]] 
L["Appearance_ButtonColorDesc"] = "Enquanto estiver no padrão, a cor dos botões segue o modo de cor. Depois de alterada, ela é mantida em todos os modos até você a redefinir."
L["Appearance_ButtonColorResetDesc"] = "Deixa o modo de cor decidir a cor dos botões de novo."
L["Appearance_ButtonGradient"] = "Gradiente nos botões"
L["Appearance_ButtonGradientDesc"] = "Usa um gradiente nos botões"
--[[Translation missing --]]
--[[ L["Appearance_ClassColorHealth"] = "Class Colored Health"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorNames"] = "Class Colored Names"--]] 
L["Appearance_ColorMode"] = "Modo de cor"
L["Appearance_ColorModeDesc"] = "A paleta de todas as janelas com o visual do RealUI. HDR deixa os pretos mais profundos e as bordas e cores de classe mais vivas. Os três modos para daltônicos mudam as cores de destaque para que continuem distintas com deuteranopia, protanopia e tritanopia.\n\nA caixa HDR em \"Configuração de tela\" também a define."
L["Appearance_ColorModeHDR"] = "Modo de cor: HDR"
L["Appearance_ColorUnchanged"] = "Redefinir fica esmaecido em uma cor que você não alterou: ela já segue o modo de cor."
L["Appearance_ConfigBar"] = "a barra que /realui abre"
L["Appearance_FontScale"] = "Escala da fonte"
L["Appearance_FontScaleDesc"] = "Multiplicador aplicado ao tamanho da fonte do chat e dos tooltips.\n\nNão depende da escala da interface e pode ser ajustado depois de escolher uma predefinição de tela."
--[[Translation missing --]]
--[[ L["Appearance_FrameColor"] = "Frame Color"--]] 
L["Appearance_FrameColorDesc"] = "Cor e opacidade do fundo dos quadros do RealUI. O canal alfa aqui controla a opacidade do fundo.\n\nEnquanto estiver no padrão, a cor segue o modo de cor. Depois de alterada, ela é mantida em todos os modos até você a redefinir."
L["Appearance_FrameColorResetDesc"] = "Deixa o modo de cor decidir a cor dos quadros de novo."
L["Appearance_HeroTalents"] = "Mover os talentos heroicos"
L["Appearance_HeroTalentsBalanced"] = "Equilibrada (50, -4)"
L["Appearance_HeroTalentsCenter"] = "No centro (0, 0)"
L["Appearance_HeroTalentsCompact"] = "Compacta (38, -18)"
L["Appearance_HeroTalentsDesc"] = "Usa uma posição alternativa para os talentos heroicos na janela de talentos.\n\n|cff888888Desligado, mantém a posição padrão da Blizzard.|r"
L["Appearance_HeroTalentsLeft"] = "Mais à esquerda (30, -4)"
L["Appearance_HeroTalentsLowered"] = "Mais abaixo (50, -28)"
L["Appearance_HeroTalentsPreset"] = "Âncora dos talentos heroicos"
L["Appearance_HeroTalentsPresetDesc"] = "Escolha uma posição predefinida para o quadro dos talentos heroicos."
L["Appearance_HeroTalentsTop"] = "No topo, ao centro (0, -4)"
L["Appearance_Highlight"] = "Destaque personalizado"
L["Appearance_HighlightColor"] = "Cor de destaque"
L["Appearance_HighlightColorDesc"] = "Cor de destaque personalizada.\n\n|cff888888Desativada enquanto \"Destaque personalizado\" não estiver ligado.|r"
L["Appearance_HighlightDesc"] = "Usa uma cor de destaque personalizada"
--[[Translation missing --]]
--[[ L["Appearance_HighRes"] = "High Resolution"--]] 
L["Appearance_HighResConfirm"] = "HiDPI dobra a escala da interface de %.2f para %.2f, o que deixa tudo com cerca do dobro do tamanho. Serve para ter pixels perfeitos em uma tela 4K (as predefinições 4K). Para o visual de 1440p em uma tela 4K, use a predefinição \"Desktop 1440p\" com HiDPI desligado.\n\nLigar HiDPI mesmo assim?"
--[[Translation missing --]]
--[[ L["Appearance_HighResDesc"] = "This will double the current UI Scale to make interface elements easier to see.\\n\\nNote: This is only recommended when using a display with a vertical resolution of 1440 px or larger."--]] 
L["Appearance_HighResPresetNote"] = "|cffffcc00Nota:|r escolher uma predefinição em \"Configuração de tela\" também define isto."
L["Appearance_ModScale"] = "Escala da Infobar e da barra de configuração"
L["Appearance_ModScaleDesc"] = "O tamanho destas duas, além da escala da interface. Nada mais muda.\n\n%s"
--[[Translation missing --]]
--[[ L["Appearance_Pixel"] = "Pixel Perfect"--]] 
--[[Translation missing --]]
--[[ L["Appearance_PixelDesc"] = "Sets the scale of the UI so that an in-game pixel matches your physical screen's pixels."--]] 
L["Appearance_PixelLocksScale"] = "\"Custom UI Scale\" fica esmaecido enquanto \"Pixel Perfect\" estiver ligado, porque a escala é então calculada pela sua tela."
L["Appearance_PixelNote"] = "|cffffcc00Nota:|r quando ligado, \"Custom UI Scale\" fica travado e o valor é calculado automaticamente."
L["Appearance_ScaleHelp"] = "Como as opções de escala funcionam juntas:"
L["Appearance_ScaleHelp1"] = "1. |cff00ff00Configuração de tela|r — Escolher uma predefinição lá define as quatro opções abaixo. Depois você pode alterá-las aqui."
L["Appearance_ScaleHelp2"] = "2. |cff00ff00%s|r — Calcula a escala pela sua tela e trava \"%s\"."
L["Appearance_ScaleHelp3"] = "3. |cff00ff00%s|r — O seu próprio valor, usado quando \"%s\" está desligado."
L["Appearance_ScaleHelp4"] = "4. |cff00ff00%s|r — Dobra a escala de 2 ou 3."
L["Appearance_ScaleHelp5"] = "5. |cff00ff00%s|r — Muda a escala só dessas duas, além do resto."
L["Appearance_SkinFeatures"] = "Visual por elemento"
L["Appearance_SkinFeaturesDesc"] = "Liga ou desliga o visual do RealUI em cada elemento da interface."
L["Appearance_SkinNotInstalled"] = "%s não está instalado. Instale o addon para ligar este visual."
--[[Translation missing --]]
--[[ L["Appearance_Skins"] = "Skins"--]] 
L["Appearance_SkinStyle"] = "Estilo do visual"
L["Appearance_SkinStyleDesc"] = "Ajusta o estilo dos elementos da interface com o visual do RealUI."
L["Appearance_SkinTracker"] = "Visual do rastreador de objetivos"
L["Appearance_SkinTrackerDesc"] = "Aplica o visual do RealUI ao quadro de objetivos e missões.\n\n|cff888888Desligado, volta o visual padrão da Blizzard.|r"
--[[Translation missing --]]
--[[ L["Appearance_StripeOpacity"] = "Stripe Opacity"--]] 
L["Appearance_TalentArt"] = "Fundo artístico dos talentos"
L["Appearance_TalentArtDesc"] = "Mostra a arte da Blizzard para a sua classe atrás da árvore de talentos.\n\n|cff888888Desligado, a arte fica oculta e aparece um fundo escuro liso.|r"
--[[Translation missing --]]
--[[ L["Appearance_UIScale"] = "Custom UI Scale"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScaleDesc"] = "Set a custom UI scale (%.2f - %.2f). Note: UI elements may lose their sharp appearance."--]] 
L["Appearance_UIScaleNote"] = "|cffffcc00Nota:|r este valor não é usado quando \"Pixel Perfect\" está ligado (a escala é calculada automaticamente). Escolher uma predefinição em \"Configuração de tela\" também o define."
L["Appearance_UIScaleNumber"] = "O valor precisa ser um número"
L["Appearance_UIScaleRange"] = "O valor precisa estar entre %.2f e %.2f"
L["Appearance_WorldMapSkin"] = "Aplicar visual ao mapa-múndi"
L["Appearance_WorldMapSkinDesc"] = "Desenha o mapa-múndi no estilo do RealUI. Desmarque se aparecerem erros dos marcadores do mapa (\"ação bloqueada\", SetPassThroughButtons): o mapa da Blizzard não os tem. As coordenadas aparecem nos dois casos."
L["Auras_AfterCombat"] = "|cff30d0ffRealUI Auras|r: a mudança vale quando o combate terminar."
L["Auras_AllRows"] = "Todas as fileiras"
L["Auras_AnchorBottomLeft"] = "Abaixo, da esquerda"
L["Auras_AnchorBottomRight"] = "Abaixo, da direita"
L["Auras_AnchorColumnDesc"] = "Onde a fileira se prende ao quadro. Lado interno: na direção do quadro do alvo quando os quadros estão ao lado dele, na direção do meio da tela quando estão na borda da tela. Lado externo: o outro lado, só ao lado do alvo; na borda da tela a fileira vai para o lado interno, ao lado da outra."
L["Auras_AnchorDesc"] = "Onde a fileira se prende ao quadro."
L["Auras_AnchorLeft"] = "À esquerda, no meio"
L["Auras_AnchorLeftBottom"] = "À esquerda, embaixo"
L["Auras_AnchorLeftTop"] = "À esquerda, em cima"
L["Auras_AnchorRight"] = "À direita, no meio"
L["Auras_AnchorRightBottom"] = "À direita, embaixo"
L["Auras_AnchorRightTop"] = "À direita, em cima"
L["Auras_AnchorSideInner"] = "Ao lado do quadro, lado interno"
L["Auras_AnchorSideOuter"] = "Ao lado do quadro, lado externo"
L["Auras_AnchorTopLeft"] = "Acima, da esquerda"
L["Auras_AnchorTopRight"] = "Acima, da direita"
L["Auras_Arrangement"] = "Disposição das fileiras"
L["Auras_ArrangementBuffsFirst"] = "Bônus mais perto do quadro, penalidades acima"
L["Auras_ArrangementBuffsFirstDesc"] = "A fileira de bônus fica no topo do quadro; a de penalidades fica sobre ela e sobe uma linha a cada linha de bônus."
L["Auras_ArrangementCustom"] = "Personalizada (definida nas fileiras abaixo)"
L["Auras_ArrangementDesc"] = "Como as fileiras de penalidades e de bônus ficam acima do quadro. Uma sobre a outra, a fileira de cima sobe uma linha para cada linha que a de baixo preenche. Lado a lado, as duas começam no topo do quadro e quebram na largura total dele, então com mais de 7 ícones somados (8 no Healing) elas se sobrepõem. Só para este layout. Escolher uma define \"Âncora\", \"Crescimento horizontal\" e \"Crescimento vertical\" nas duas fileiras abaixo; mudar isso lá também muda esta opção."
L["Auras_ArrangementSideBySide"] = "Lado a lado: penalidades da esquerda, bônus da direita"
L["Auras_ArrangementSideBySideDesc"] = "As duas fileiras começam no topo do quadro, penalidades da esquerda e bônus da direita, e quebram na largura total dele. Com mais de 7 ícones somados (8 no Healing) elas se sobrepõem."
L["Auras_ArrangementStacked"] = "Penalidades mais perto do quadro, bônus acima"
L["Auras_ArrangementStackedDesc"] = "A fileira de penalidades fica no topo do quadro; a de bônus fica sobre ela e sobe uma linha a cada linha de penalidades."
L["Auras_BuffCountdown"] = "Contagem nos ícones de bônus"
L["Auras_BuffCountdownDesc"] = "Mostra os números da contagem regressiva no rastreador de bônus (BuffIconCooldownViewer). A Blizzard não os mostra por padrão."
L["Auras_Buffs"] = "Bônus"
L["Auras_CooldownManager"] = "Gerenciador de Recarga"
L["Auras_CooldownManagerMissing"] = "O botão fica esmaecido porque o Gerenciador de Recarga da Blizzard não está disponível neste personagem."
L["Auras_CornerPlacement"] = "Os seus bônus e penalidades são mostrados pelos quadros da Blizzard no canto superior direito. Estas fileiras só são desenhadas com \"Acima do quadro do jogador\" (Auras, aba \"Todas as fileiras\")."
L["Auras_Count"] = "Número de ícones"
L["Auras_CountDesc"] = "0 não mostra nenhum, como o controle do HuD fazia; a opção de ativar desliga a fileira."
L["Auras_Debuffs"] = "Penalidades"
L["Auras_Distance"] = "Distância do quadro"
L["Auras_DistanceBuffsDesc"] = "A partir do quadro. Enquanto a fileira de bônus estiver ligada e na mesma âncora, esta fileira se prende a ela, a %s de distância."
L["Auras_DistanceBuffsSideDesc"] = "A partir do quadro. Enquanto a fileira de bônus estiver ligada e do mesmo lado do quadro (na borda da tela, as duas âncoras \"Ao lado do quadro\" ficam no lado interno), esta fileira se prende a ela, a %s de distância."
L["Auras_DistanceDebuffsDesc"] = "A partir do quadro. Enquanto a fileira de penalidades estiver ligada e na mesma âncora, esta fileira se prende a ela, a %s de distância."
L["Auras_DistanceDebuffsSideDesc"] = "A partir do quadro. Enquanto a fileira de penalidades estiver ligada e do mesmo lado do quadro (na borda da tela, as duas âncoras \"Ao lado do quadro\" ficam no lado interno), esta fileira se prende a ela, a %s de distância."
L["Auras_DistanceDesc"] = "A partir da borda do quadro."
L["Auras_EnableColumnDesc"] = "Mostra esta fileira, uma em cada um dos cinco quadros."
L["Auras_EnableDesc"] = "Mostra esta fileira."
L["Auras_Filter"] = "Mostrar"
L["Auras_FilterAll"] = "Tudo"
L["Auras_FilterBuffsDesc"] = "Quais bônus aparecem."
L["Auras_FilterClassImportant"] = "Minhas, importantes para minha classe"
L["Auras_FilterCrowdControl"] = "Controle de grupo"
L["Auras_FilterDebuffsDesc"] = "Quais penalidades aparecem."
L["Auras_FilterDesc"] = "\"Minhas, importantes para minha classe\" mantém os feitiços que a Blizzard considera dignos de acompanhar para a sua classe e descarta efeitos menores."
L["Auras_FilterDispellable"] = "Dissipáveis"
L["Auras_FilterImportant"] = "Importantes"
L["Auras_FilterMine"] = "Lançadas por mim"
L["Auras_FilterNotMine"] = "Não lançadas por mim"
L["Auras_GreyOthers"] = "Em cinza as auras não lançadas por mim"
L["Auras_GreyOthersDesc"] = "Primeiro as suas, depois as de todos os outros em cinza. Não faz nada quando \"Mostrar\" já escolhe as suas ou as de outros jogadores."
L["Auras_GreyOthersLocked"] = "Esta opção fica esmaecida: \"Mostrar\" já escolhe as suas auras ou as de outros jogadores."
L["Auras_GrowthX"] = "Crescimento horizontal"
L["Auras_GrowthXDesc"] = "\"Ao lado do quadro\" sempre cresce para longe do quadro."
L["Auras_GrowthXLocked"] = "\"Crescimento horizontal\" fica esmaecido: uma fileira ao lado do quadro sempre cresce para longe dele."
L["Auras_GrowthY"] = "Crescimento vertical"
L["Auras_GrowthYDesc"] = "Para onde vai a segunda linha de ícones, acima ou abaixo da primeira."
L["Auras_Hide"] = "Ocultar um feitiço"
L["Auras_HideBuffDesc"] = "Digite o ID de um feitiço e pressione Enter (ou cole o link de um feitiço): esse bônus não aparece mais nesta fileira."
L["Auras_HideDebuffDesc"] = "Digite o ID de um feitiço e pressione Enter (ou cole o link de um feitiço): essa penalidade não aparece mais nesta fileira."
L["Auras_HideDesc"] = "As outras fileiras não mudam. A Blizzard só deixa um addon ocultar um feitiço onde ele pode identificá-lo: os seus bônus e os de jogadores aliados, penalidades em inimigos e alguns feitiços que ela marca como nunca secretos (Exaustão, Saciado). Não vale para um bônus em uma criatura inimiga ou chefe, nem para a maioria das penalidades em você: nesses casos o feitiço continua aparecendo."
L["Auras_HideList"] = "Feitiços ocultos: %s."
L["Auras_HideListEmpty"] = "Feitiços ocultos: nenhum, então não há nada para mostrar de novo."
L["Auras_HideNoSpell"] = "não existe um feitiço com o ID %d"
L["Auras_HideNoText"] = "digite o ID de um feitiço, um número"
L["Auras_HideNotSpellID"] = "\"%s\" não é o ID de um feitiço: digite o número, por exemplo 57723"
L["Auras_HideSpellID"] = "Feitiço %d"
L["Auras_HideSpellUnknown"] = "feitiço desconhecido"
L["Auras_HideTracked"] = "Deixar de fora bônus do Gerenciador de Recarga"
L["Auras_HideTrackedDesc"] = "A fileira dos seus bônus acima do quadro do jogador pula os bônus que o seu Gerenciador de Recarga acompanha (Bônus rastreados e Barras rastreadas), para que cada um apareça em um só lugar. Enquanto vale, a fileira mostra primeiro os seus próprios bônus, depois os de outros jogadores, e pode ter até o dobro do \"Número de ícones\". A lista segue a sua especialização e o que você escolhe nas configurações do Gerenciador de Recarga, depois que aquela janela é fechada, e é atualizada fora de combate. Não faz nada quando o Gerenciador de Recarga está desligado, quando os bônus ficam no canto (os quadros da Blizzard mostram todos) ou quando o RealUI não consegue ler o layout do seu Gerenciador de Recarga. Bônus de um visualizador que não esteja como \"Sempre visível\" no Modo de Edição continuam na fileira. Vale para todos os personagens."
L["Auras_HideUndo"] = "Mostrar de novo"
L["Auras_HideUndoDesc"] = "Escolha um feitiço oculto para mostrá-lo de novo nesta fileira."
L["Auras_IconSize"] = "Tamanho do ícone"
L["Auras_IconSizeDesc"] = "Mudar o tamanho refaz a fileira. Não é preciso recarregar."
L["Auras_LayoutNote"] = "Opções do layout %s. O outro layout mantém as próprias."
L["Auras_MaxDuration"] = "Ocultar se durar mais de"
L["Auras_MaxDurationDesc"] = "Segundos. 0 mostra tudo. Qualquer outro valor também oculta auras permanentes."
L["Auras_NoArrangement"] = "Esta unidade não tem disposição das fileiras."
L["Auras_NoRows"] = "Esmaecido porque o RealUI não desenha fileiras de auras: os quadros de unidade do HuD estão desligados (página \"Quadros de unidade\")."
L["Auras_NotEnabled"] = "RealUI_Auras não está ligado. Ligue-o na lista de addons e recarregue."
L["Auras_NotLoaded"] = "RealUI_Auras não está carregado ou não está ligado."
L["Auras_Offset"] = "Deslocamento ao longo da borda"
L["Auras_OffsetDesc"] = "Para a direita acima e abaixo do quadro, para cima ao lado dele."
L["Auras_Placement"] = "Seus bônus e penalidades"
L["Auras_PlacementAfterCombat"] = "o lugar onde seus bônus e penalidades aparecem muda quando o combate terminar."
L["Auras_PlacementCorner"] = "Quadros da Blizzard no canto superior direito"
L["Auras_PlacementDesc"] = "Acima do quadro do jogador: o RealUI desenha suas penalidades e seus bônus acima do quadro do jogador, e o quadro da Blizzard de cada tipo no canto superior direito fica invisível enquanto a fileira dele na aba do jogador estiver ligada (os ícones dele ainda mostram um tooltip e aceitam clique direito ali). Quadros da Blizzard: eles mostram suas auras no canto superior direito e as duas fileiras da aba do jogador não são desenhadas. Vale para todos os personagens, na hora; em combate, quando o combate terminar."
L["Auras_PlacementHuD"] = "Acima do quadro do jogador"
L["Auras_Presets"] = "Reaplicar layouts de recarga (todas as espec.)"
L["Auras_PresetsAdded"] = "|cff30d0ffRealUI Auras|r: %d layouts de recarga adicionados. Eles aparecem depois de recarregar."
L["Auras_PresetsDesc"] = "Adiciona o layout do Gerenciador de Recarga do RealUI para cada especialização da sua classe em que ele falta, torna-o o layout ativo dessa especialização e liga o Gerenciador de Recarga. Um layout chamado \"RealUI - ...\" que ainda exista fica como está: para ter de volta a versão do RealUI, exclua-o antes no Gerenciador de Recarga. É preciso recarregar."
L["Auras_PresetsFailed"] = "[RealUI_Auras] Falha ao aplicar os layouts de recarga:"
L["Auras_PresetsMergeError"] = "|cffff4444[RealUI_Auras]|r Erro ao adicionar os layouts de recarga de todas as especializações: %s"
L["Auras_PresetsNothing"] = "|cff30d0ffRealUI Auras|r: todas as especializações já têm o layout de recarga do RealUI."
L["Auras_PresetsPrompt"] = "O RealUI tem layouts de recarga prontos para a sua especialização. Aplicar agora?"
L["Auras_PresetsReload"] = "Layouts de recarga aplicados. Recarregar a interface agora para ativá-los?"
L["Auras_PresetsReloadLater"] = "Mais tarde"
L["Auras_PresetsReloadNow"] = "Recarregar"
L["Auras_PresetsSkip"] = "Pular"
L["Auras_PreviewFromLeft"] = "desenhada cheia, da esquerda"
L["Auras_PreviewFromRight"] = "desenhada cheia, da direita"
L["Auras_PreviewHung"] = "%s vazia: começa\nna base dela"
L["Auras_PreviewUnder"] = "desenhada cheia; %s começa\nno topo real desta"
L["Auras_Private"] = "Auras privadas"
L["Auras_PrivateDesc"] = "Mostra as auras que a Blizzard mantém privadas (mecânicas de chefes) em uma fileira de seis abaixo do quadro do jogador. A Blizzard as desenha; o RealUI só as posiciona. Vale onde quer que seus bônus e penalidades apareçam. Vale para todos os personagens, na hora; em combate, quando o combate terminar."
L["Auras_Reset"] = "Redefinir esta fileira"
L["Auras_ResetConfirm"] = "Voltar a fileira %s: %s ao padrão no layout %s?"
L["Auras_ResetDesc"] = "Volta todas as opções desta caixa ao padrão, inclusive os feitiços ocultos, só no layout %s. O outro layout e as outras fileiras mantêm as próprias."
L["Auras_ResetLocked"] = "Redefinir fica esmaecido: esta fileira já está no padrão neste layout."
L["Auras_ResetNothing"] = "Esta fileira já está no padrão neste layout."
L["Auras_RowsNotDrawn"] = "No momento, os quadros de bônus e penalidades da Blizzard no canto superior direito mostram suas auras. Estas fileiras só são desenhadas quando \"Seus bônus e penalidades\" (aba \"Todas as fileiras\") está em \"Acima do quadro do jogador\"."
L["Auras_Sort"] = "Ordenar por"
L["Auras_SortDesc"] = "\"Tempo restante\": primeiro a aura mais próxima de acabar, por último as sem duração.\n\nPrimeiro as minhas: as suas auras antes das de todos os outros, depois a ordem indicada."
L["Auras_SortMineName"] = "Primeiro as minhas, depois por nome"
L["Auras_SortMineTime"] = "Primeiro as minhas, depois por tempo restante"
L["Auras_SortReverse"] = "Ordem inversa"
L["Auras_SortReverseDesc"] = "Inverte toda a ordem: com \"Primeiro as minhas\", as auras de todos os outros vêm então primeiro, e as sem duração ficam na frente."
L["Auras_SortTime"] = "Tempo restante"
L["Auras_SpacingDesc"] = "O espaço entre as bordas de dois ícones."
L["Auras_TargetOfTarget"] = "Alvo do alvo"
L["Auras_TextClassic"] = "Em cima à direita e embaixo no centro"
L["Auras_TextCorners"] = "Nos cantos (acúmulos em cima à esquerda, tempo embaixo à direita)"
L["Auras_TextPlacement"] = "Acúmulos e tempo"
L["Auras_TextPlacementDesc"] = "Onde ficam os números nos ícones de cada fileira de auras, em todas as abas de unidade e nos dois layouts, e nos tempos dos totens. Nos cantos: os acúmulos em cima à esquerda e o tempo embaixo à direita, os dois colados no canto, para que mais do ícone apareça. Em cima à direita e embaixo no centro: os acúmulos em cima à direita e o tempo embaixo no centro, como nas versões anteriores. Vale para todos os personagens, na hora; em combate, para as fileiras de auras quando o combate terminar."
L["Auras_UnitFramesOff"] = "Os quadros de unidade do HuD estão desligados, então o RealUI não desenha fileiras de auras."
L["Auras_WizardDesc"] = "Aplica os layouts de recarga recomendados pelo RealUI para a sua especialização."
L["Auras_WizardFailed"] = "|cffff4444[RealUI_Auras]|r Falha ao aplicar os layouts de recarga: %s"
L["Auras_WizardTitle"] = "Layouts de recarga"
L["Auras_WrapWidth"] = "Largura da linha"
L["Auras_WrapWidthDesc"] = "Além desta largura, os ícones começam uma nova linha. 0 quebra na largura do quadro."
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
L["CastBars_ShowSwingGCD"] = "Marca da recarga global"
L["CastBars_ShowSwingGCDDesc"] = "Uma marca branca no cronômetro de golpes, uma recarga global antes de o golpe acertar. Uma habilidade usada antes da marca já saiu da recarga global quando você golpeia. Sem marca em um golpe mais curto que a recarga global. Vale a partir do próximo golpe."
L["CastBars_ShowSwingWindows"] = "Mostrar janela do Tiro Automático"
L["CastBars_ShowSwingWindowsDesc"] = "Uma zona vermelha no fim do cronômetro de ataque à distância: o último meio segundo antes de o Tiro Automático disparar. Fique parado enquanto a barra estiver nela, pois mover-se atrasa o tiro. Fora dela você pode se mover. Lançar Tiro Certeiro não atrasa o Tiro Automático. Sem zona se o intervalo for de meio segundo ou menos. Entra em vigor no próximo tiro."
L["Chat_Blizzard"] = "Configurações de chat do próprio jogo"
L["Chat_BlizzardNote"] = "O RealUI não guarda cópia destas duas. Elas são do jogo e só mudam quando você as muda."
L["Chat_ChannelNames"] = "Nomes dos canais"
L["Chat_ChannelNamesDesc"] = "Como Geral, Comércio e os outros canais numerados aparecem antes de uma mensagem. Uma linha já encurtada continua curta. [Guilda], [Grupo] e [Raide] ficam como no jogo."
L["Chat_ChannelNamesFull"] = "[2. Comércio - Cidade]"
L["Chat_ChannelNamesNumber"] = "[2]"
L["Chat_ChannelNamesShort"] = "[2. Comércio]"
L["Chat_ClassColors"] = "Nomes com as cores das classes"
L["Chat_ClassColorsAlways"] = "Em todo o chat"
L["Chat_ClassColorsDesc"] = "Colore os nomes dos jogadores no chat conforme a classe."
L["Chat_ClassColorsNever"] = "Nunca"
L["Chat_ClassColorsPerType"] = "Conforme definido para cada tipo de chat"
L["Chat_CopyBoxHint"] = "Ctrl+C para copiar, Esc para fechar"
L["Chat_CopyBoxTitle"] = "Endereço da web"
L["Chat_FontFaceDesc"] = "|cffffcc00default|r segue a fonte do chat da página Aparência."
L["Chat_FontNote"] = "Só para as janelas de chat. O tamanho vem da configuração de tela e da escala da fonte, ou do menu de uma aba do chat."
L["Chat_FontOutline"] = "Contorno"
L["Chat_FontOutlineDefault"] = "Padrão"
L["Chat_WebLinks"] = "Links da web"
L["Chat_WebLinksDesc"] = "Clique em um endereço da web no chat para copiá-lo de uma pequena caixa. O RealUI nunca abre um endereço. Endereços em mensagens que o jogo mantém em segredo, como em uma luta contra chefe, continuam texto comum."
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
L["Components_ActionBarsDesc"] = "As barras de ação do RealUI. Ao desligar, ficam as barras padrão da Blizzard."
L["Components_AurasDesc"] = "Desenha bônus e penalidades nos quadros de unidade (jogador, alvo, foco, alvo do alvo, chefe, arena) e aplica os layouts prontos do Gerenciador de Recarga. Ao desligar, os quadros de unidade ficam sem auras; os quadros da Blizzard no canto superior direito ainda mostram as suas."
L["Components_ChatDesc"] = "Links da web, nomes de canal curtos e uma fonte para as janelas de chat. O botão de copiar o chat faz parte do próprio RealUI."
L["Components_CombatTextDesc"] = "O texto de combate rolante do RealUI. Desligá-lo não traz de volta o texto de combate flutuante da Blizzard: esse fica como definido na página \"Combat Text\", desligado por padrão."
L["Components_Intro"] = "Cada componente é um addon separado do pacote RealUI. Desligar um aqui é o mesmo que desmarcá-lo na lista de addons para este personagem, e tem efeito depois de recarregar a interface."
L["Components_InventoryDesc"] = "As bolsas divididas por categoria. Ao desligar, voltam as bolsas da Blizzard."
L["Components_NameplatesDesc"] = "As placas de nome do RealUI. Ao desligar, voltam as da Blizzard."
L["Components_PageDesc"] = "Liga ou desliga os addons opcionais do RealUI."
L["Components_TooltipsDesc"] = "Visual dos tooltips e informações extras."
L["Components_TrackerDesc"] = "Os recursos extras do RealUI para o rastreador de objetivos."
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
L["CooldownCount_Expiring"] = "Duração perto do fim"
L["CooldownCount_ExpiringDesc"] = "O número máximo de segundos restantes para que uma recarga apareça no formato de fim de duração."
L["CooldownCount_MinDuration"] = "Duração mínima"
L["CooldownCount_MinDurationDesc"] = "O número mínimo de segundos que uma recarga precisa durar para mostrar o texto."
--[[Translation missing --]]
--[[ L["Currency_Cycle"] = "<Click> Open currency list, <Alt+Click> Cycle displayed currency"--]] 
--[[Translation missing --]]
--[[ L["Currency_EraseData"] = "<Alt+Click> Erase highlighted character data"--]] 
--[[Translation missing --]]
--[[ L["Currency_TotalMoney"] = "Total money on realm: "--]] 
--[[Translation missing --]]
--[[ L["Currency_UpdatedAbbr"] = "Upd."--]] 
L["DisplaySetup"] = "Configuração de tela"
L["DisplaySetup_Desc"] = "Predefinições para a sua tela: escala da interface, escala da fonte e HDR."
--[[Translation missing --]]
--[[ L["DoReloadUI"] = "You need to Reload the UI for changes to take effect. Reload Now?"--]] 
L["DragFramesDesc"] = "Permite mover livremente as janelas padrão da interface. Para desligar, é preciso recarregar a interface."
L["EditMode_CharacterCopies"] = "Os layouts da conta"
L["EditMode_CharacterDefaults"] = "Os padrões do RealUI"
L["EditMode_CharacterPrompt"] = "De onde devem partir os layouts do Modo de Edição próprios deste personagem?\n\nCópias mantêm tudo onde está agora. Depois disso, as mudanças no Modo de Edição ficam só neste personagem."
L["EditMode_Intro"] = "O RealUI gerencia os layouts do Modo de Edição da Blizzard para posicionar os quadros do sistema (minimapa, bônus, chat, rastreador de objetivos etc.) de acordo com a predefinição de tela e a sua função."
L["EditMode_NotReady"] = "Os layouts do Modo de Edição do RealUI |cffff4444não estão prontos|r, então os dois controles abaixo ficam esmaecidos. Recarregue a interface para tentar de novo."
L["EditMode_Page"] = "Modo de Edição"
L["EditMode_PageDesc"] = "Gerencia os layouts do Modo de Edição do RealUI."
L["EditMode_PerCharacter"] = "Layouts próprios do personagem"
L["EditMode_PerCharacterDesc"] = "Dá a este personagem os próprios layouts RealUI do Modo de Edição, em vez dos que a conta toda compartilha. Você escolhe se eles começam como cópias dos layouts da conta ou dos padrões do RealUI.\n\nAo desligar, os dois deste personagem são excluídos e voltam os da conta."
L["EditMode_Reapply"] = "Reaplicar layout do RealUI"
L["EditMode_ReapplyDesc"] = "Torna ativo de novo o layout RealUI do Modo de Edição da sua função atual. Se faltar, ele é criado antes; se já existir, é usado como está."
L["EditMode_Status"] = "|cff88ccffLayout ativo:|r %s\n|cff88ccffTipo de layout:|r %s"
L["EditMode_TypeAccount"] = "Conta"
L["EditMode_TypeCharacter"] = "Personagem"
L["EventNotifier_Calendar"] = "Convites do calendário"
L["EventNotifier_Desc"] = "Mostra avisos de eventos (convites pendentes do calendário, surgimento de inimigos raros etc.)"
L["EventNotifier_EnabledDesc"] = "Mostra avisos de convites do calendário, eventos da guilda e inimigos raros no minimapa. Ao ligar aqui, o calendário só é verificado depois da próxima tela de carregamento."
L["EventNotifier_Events"] = "Eventos"
L["EventNotifier_Guild"] = "Eventos da guilda"
L["Extras_InstantLoot"] = "Saque instantâneo"
L["Extras_InstantLootDesc"] = "Saqueia tudo na hora quando o saque automático está ligado, sem mostrar a janela de saque.\n\nItens que não podem ser saqueados (bolsas cheias, espaços bloqueados) ficam na janela e um som é tocado."
L["Extras_LootMissing"] = "\"Saque instantâneo\" fica esmaecido porque o módulo de saque do RealUI não foi carregado."
L["FarmList"] = "Lista de farm"
L["FarmList_Added"] = "%s está na lista de farm. A lista aparece no modo Farm do minimapa."
L["FarmList_Desc"] = "Mostra uma pequena lista ao lado do minimapa no modo Farm: os itens que você quer e quantos há nas suas bolsas. Solte um item nela para adicioná-lo ou digite /farmlist."
L["FarmList_Empty"] = "Solte um item aqui"
L["FarmList_Hint"] = "Solte um item aqui e digite quantos você quer. Para um item que você ainda não tem, digite /farmlist, o link ou o ID do item e a quantidade. Só contam as suas bolsas, não o banco."
L["FarmList_Removed"] = "%s saiu da lista de farm."
L["FarmList_RowHint"] = "Clique para mudar a quantidade, clique direito para remover. Solte outro item aqui para adicioná-lo."
L["FarmList_Unknown"] = "Nenhum item encontrado para \"%s\". Use o link ou o ID dele."
L["FarmList_Usage"] = "/farmlist <link, ID ou nome do item> <quantidade>. Uma quantidade de 0 tira o item da lista."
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
L["FrameMover_Desc"] = "Reposiciona quadros diversos da interface que o Modo de Edição não gerencia."
L["FrameMover_DisabledNoMove"] = "|cff888888Desativado enquanto mover este quadro não estiver ligado.|r"
L["FrameMover_FrameHeader"] = "Frame Mover - Quadros da interface - %s"
L["FrameMover_Frames"] = "Quadros"
L["FrameMover_Help"] = "|cffffcc00Sistemas de posição dos quadros|r\n\n|cff88ccffModo de Edição|r: o editor de layout do próprio WoW agora gerencia as posições de todos os quadros da Blizzard (minimapa, bônus, chat, rastreador de objetivos, durabilidade, assentos de veículo etc.). Use-o para mover esses quadros.\n\n|cff88ccffFrame Mover|r: cuida só de quadros diversos que não fazem parte do Modo de Edição: texto da zona, status do chamado de suporte e mensagens de erro."
L["FrameMover_UIFrames"] = "Quadros da interface"
L["General_AccountDefaultUsed"] = "\"Use the account default\" fica esmaecido porque o padrão da conta já está em uso."
L["General_Anchor"] = "Âncora"
L["General_AnchorFrom"] = "Ancorar de"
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
L["General_DisabledByModule"] = "|cff888888Desativado enquanto o módulo %s não estiver ligado.|r"
L["General_Down"] = "Para baixo"
--[[Translation missing --]]
--[[ L["General_Enabled"] = "Enabled"--]] 
--[[Translation missing --]]
--[[ L["General_EnabledDesc"] = "Enable/Disable %s"--]] 
L["General_EnabledModuleDesc"] = "Liga/desliga o módulo %s."
--[[Translation missing --]]
--[[ L["General_InvalidParent"] = "The parent frame set for %s does not exist. Type /realadv and go to %s -> %s to set a new parent."--]] 
L["General_Left"] = "Esquerda"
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
L["General_OtherLockedBy"] = "\"%s\" fica esmaecido enquanto \"%s\" estiver desligado."
--[[Translation missing --]]
--[[ L["General_Position"] = "Position"--]] 
--[[Translation missing --]]
--[[ L["General_Positions"] = "Positions"--]] 
L["General_Right"] = "Direita"
L["General_Size"] = "Tamanho"
--[[Translation missing --]]
--[[ L["General_Tristatefalse"] = "|cffff0000Ignored|r - Single - Multiple"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatenil"] = "Ignored - Single - |cff00ff00Multiple|r"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatetrue"] = "Ignored - |cff00ff00Single|r - Multiple"--]] 
L["General_Up"] = "Para cima"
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
L["Hearthstone"] = "Pedra de Regresso"
L["Hearthstone_AstralRecall"] = "Regresso Astral (Xamã)"
L["Hearthstone_BrewfestReveler"] = "Pedra de Regresso do Folião da CervaFest"
L["Hearthstone_BrokerMatrix"] = "Matriz de Translocação dos Corretores"
L["Hearthstone_Cosmic"] = "Pedra de Regresso Cósmica"
L["Hearthstone_CypherOfRelocation"] = "Cifra de Realocação"
L["Hearthstone_Dalaran"] = "Pedra de Regresso de Dalaran"
L["Hearthstone_DarkPortal"] = "Portal Negro"
L["Hearthstone_DeepdwellerEarthen"] = "Pedra de Regresso Terrana do Habitante das Profundezas"
L["Hearthstone_Dominated"] = "Pedra de Regresso Dominada"
L["Hearthstone_Enlightened"] = "Pedra de Regresso Iluminada"
L["Hearthstone_EternalTraveler"] = "Pedra de Regresso do Viajante Eterno"
L["Hearthstone_EtherealPortal"] = "Portal Etéreo"
L["Hearthstone_FireEater"] = "Pedra de Regresso do Engolidor de Fogo"
L["Hearthstone_Flame"] = "Pedra de Regresso da Chama"
L["Hearthstone_FlightMasterWhistle"] = "Apito do Mestre de Voo"
L["Hearthstone_Garrison"] = "Pedra de Regresso da Guarnição"
L["Hearthstone_GreatfatherWinter"] = "Pedra de Regresso do Vovô Inverno"
L["Hearthstone_HeadlessHorseman"] = "Pedra de Regresso do Cavaleiro Sem Cabeça"
L["Hearthstone_Holographic"] = "Pedra de Regresso de Digitalização Holográfica"
L["Hearthstone_InnkeepersDaughter"] = "A Filha do Estalajadeiro"
L["Hearthstone_Kyrian"] = "Pedra de Regresso dos Kyrianos"
L["Hearthstone_LunarElder"] = "Pedra de Regresso do Ancião Lunar"
L["Hearthstone_Necrolord"] = "Pedra de Regresso dos Necrolordes"
L["Hearthstone_NightFae"] = "Pedra de Regresso dos Feéricos Noturnos"
L["Hearthstone_NobleGardener"] = "Pedra de Regresso do Nobre Jardineiro"
L["Hearthstone_NotoriousThread"] = "Pedra de Regresso do Fio Notório"
L["Hearthstone_OhnirWindsage"] = "Pedra de Regresso do Sábio do Vento Ohn'ir"
L["Hearthstone_PathOfTheNaaru"] = "Caminho dos Naarus"
L["Hearthstone_Peddlefeet"] = "Adorável Pedra de Regresso de Peddlefeet"
L["Hearthstone_Primary"] = "Pedra de Regresso principal"
L["Hearthstone_PrimaryDesc"] = "Escolha qual Pedra de Regresso usar com o clique esquerdo"
L["Hearthstone_Secondary"] = "Pedra de Regresso secundária"
L["Hearthstone_SecondaryDesc"] = "Escolha qual Pedra de Regresso usar com o clique direito"
L["Hearthstone_Settings"] = "Opções da Pedra de Regresso"
L["Hearthstone_StoneOfTheHearth"] = "Pedra do Lar"
L["Hearthstone_Timewalker"] = "Pedra de Regresso do Andarilho do Tempo"
L["Hearthstone_TownPortal"] = "Tomo de Portal da Cidade"
L["Hearthstone_Venthyr"] = "Pedra do Pecado Venthyr"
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
L["Infobar_Blocks"] = "Blocos"
L["Infobar_BlocksOther"] = "Blocos de outros addons"
L["Infobar_BlocksRealUI"] = "Blocos do RealUI"
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_DisabledNoBlock"] = "|cff888888Desativado enquanto este bloco não estiver ligado.|r"
L["Infobar_DisabledNoProgress"] = "|cff888888Desativado enquanto o bloco de progresso não estiver ligado.|r"
L["Infobar_FontDesc"] = "A fonte usada no texto da Infobar.\n\n|cffffcc00default|r segue a fonte do chat da página \"Aparência\", que é o comportamento original."
L["Infobar_FontSizeDesc"] = "Tamanho do texto em pontos.\n\n|cffffcc000|r significa igual à fonte do chat, que segue as opções do chat e \"Escala da fonte\" na página \"Aparência\". O tamanho é limitado à altura da barra para que o texto não seja cortado."
L["Infobar_Lock"] = "Travar a Infobar"
L["Infobar_LockDesc"] = "Desmarque para mover os blocos da Infobar com o mouse. Não é salvo: após recarregar, ela volta a ficar travada."
L["Infobar_NoProgress"] = "As duas opções das barras de status ficam esmaecidas enquanto o bloco de progresso abaixo estiver desligado."
L["Infobar_PageDesc"] = "Barra de informações e botões."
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
L["Inventory_DisabledNoFilter"] = "|cff888888Desativado enquanto este filtro não estiver ligado.|r"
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
L["Minimap_AutoHide"] = "Ocultar/mostrar automaticamente"
L["Minimap_AutoHideArenas"] = "Arenas"
L["Minimap_AutoHideIn"] = "Ocultar em.."
L["Minimap_Clickthrough"] = "Ignorar cliques"
L["Minimap_ClickthroughDesc"] = "No modo Farm, o minimapa deixa os cliques passarem (não responde ao mouse)."
L["Minimap_Desc"] = "Minimapa avançado e minimalista."
L["Minimap_DisabledNoAutoHide"] = "|cff888888Desativado enquanto \"Ocultar/mostrar automaticamente\" não estiver ligado.|r"
L["Minimap_DisabledNoPOI"] = "|cff888888Desativado enquanto a exibição de PDIs não estiver ligada.|r"
L["Minimap_FarmMode"] = "Modo Farm"
L["Minimap_GapDesc"] = "O espaço entre os elementos de informação."
L["Minimap_Gatherer"] = "Alternar o Gatherer"
L["Minimap_GathererDesc"] = "Se você tem o Gatherer instalado, o MinimapAdv desliga automaticamente o HUD e os ícones dele no minimapa fora do modo Farm e os liga no modo Farm.\n\n|cff888888Desativado se o Gatherer não estiver instalado.|r"
L["Minimap_GathererMissing"] = "\"Alternar o Gatherer\" fica esmaecido porque o addon Gatherer não está instalado."
L["Minimap_HideAddonBox"] = "Ocultar a caixa de addons"
L["Minimap_HideAddonBoxDesc"] = "Oculta a caixa de addons do minimapa enquanto o bloco de addons da Infobar estiver ligado. Desmarque para ver os dois."
L["Minimap_HideButtons"] = "Ocultar os botões"
L["Minimap_HideButtonsDesc"] = "Move para baixo do minimapa os botões presos a ele e os mostra ao passar o mouse."
L["Minimap_HideDiel"] = "Ocultar o indicador de dia e noite"
L["Minimap_HideDielDesc"] = "Oculta o indicador de dia e noite do minimapa enquanto o relógio da Infobar o mostrar como ícone. Desmarque para ver os dois."
L["Minimap_HidePOI"] = "Ocultar os ícones de PDI"
L["Minimap_Information"] = "Informações"
L["Minimap_Location"] = "Nome do local"
L["Minimap_LocationDesc"] = "Mostra embaixo do minimapa o nome do local em que você está."
L["Minimap_MoveToEditMode"] = "Usar o Modo de Edição"
L["Minimap_PlacedByEditMode"] = "O Modo de Edição posiciona e dimensiona o minimapa. Abra o Modo de Edição, clique na caixa do minimapa, arraste-a e defina o tamanho. O lugar e o tamanho pertencem ao layout ativo do Modo de Edição, então um layout que não é do RealUI posiciona o minimapa do jeito dele."
L["Minimap_PlacedByRealUI"] = "O RealUI posiciona o minimapa com as opções abaixo. O Modo de Edição pode assumir isso: ele passa a posicionar e dimensionar o minimapa, e estas opções somem."
L["Minimap_POI"] = "PDI"
L["Minimap_POIEnabledDesc"] = "Liga/desliga os ícones de pontos de interesse (PDI) no minimapa."
L["Minimap_POIFade"] = "Desvanecer na borda"
L["Minimap_POIFadeDesc"] = "Desvanece os ícones quando eles passam da borda do minimapa."
L["Minimap_POIGeneral"] = "Opções gerais"
L["Minimap_POIIcons"] = "Opções dos ícones"
L["Minimap_POIWatched"] = "Só rastreadas"
L["Minimap_POIWatchedDesc"] = "Mostra só os ícones das missões rastreadas."
L["Minimap_PositionScope"] = "Escopo da posição"
L["Minimap_PositionScopeDesc"] = "\"Por personagem\" salva uma posição separada para cada personagem. \"Todos os personagens\" usa uma só posição em toda a conta."
L["Minimap_QueueEye"] = "Olho da fila"
L["Minimap_QueueEyeBlizzard"] = "Blizzard (Modo de Edição)"
L["Minimap_QueueEyeCorner"] = "Canto do minimapa"
L["Minimap_QueueEyeDesc"] = "Onde fica o olho do localizador de grupos. \"Canto do minimapa\": encaixado no canto interno do minimapa. \"Blizzard\": o lugar do próprio jogo, que você pode mover no Modo de Edição."
L["Minimap_ScopeAll"] = "Todos os personagens"
L["Minimap_ScopeCharacter"] = "Por personagem"
L["Minimap_ShowTracking"] = "Rastreamento no modo Farm"
L["Minimap_SizeDesc"] = "Nota: o minimapa se ajusta ao novo tamanho quando o jogador se move."
L["MirrorBar"] = "Barra de fôlego"
L["MirrorBar_Desc"] = "Mostra fôlego, fadiga e Fingir de Morto."
L["MirrorBar_EnabledDesc"] = "Substitui as barras de fôlego, fadiga e Fingir de Morto da Blizzard pelas do RealUI. Ao desligar, é preciso recarregar a interface para as barras da Blizzard voltarem."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "Ajusta o tamanho dos alertas de feitiço ao redor do seu personagem."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Overview_AddonControlDesc"] = "A quais outros addons o RealUI pode dar o perfil dele, e botões para redefini-los."
L["Overview_Intro"] = "Cada opção do RealUI tem a sua página na lista à esquerda. As páginas ao redor do seu personagem também têm um botão na barra que |cff88ccff/realui|r faz deslizar no topo da tela. |cff88ccff/realadv|r abre esta página."
L["Overview_MovedWithMouse"] = "|cffffcc00Movidos com o mouse, não aqui|r\n\nOs blocos da Infobar enquanto ela estiver destravada, as bolsas ao arrastá-las, as janelas da Blizzard ao arrastá-las, e o botão do item de missão com o botão direito do mouse."
L["Overview_PageActionBars"] = "as barras e como elas se empilham"
L["Overview_PageAppearance"] = "cores, fontes, escala da interface e o visual das janelas"
L["Overview_PageAuras"] = "bônus e penalidades nos quadros de unidade; Gerenciador de Recarga"
L["Overview_PageCastBars"] = "a sua barra de lançamento e as do seu alvo e foco"
L["Overview_PageChat"] = "links da web, nomes dos canais, fonte do chat, horários e cores de classe"
L["Overview_PageClassResource"] = "pontos de combo, runas e outros recursos de classe"
L["Overview_PageCombatText"] = "os números rolantes de dano e cura"
L["Overview_PageComponents"] = "liga ou desliga os addons do próprio RealUI"
L["Overview_PageExtras"] = "números de recarga, avisos de eventos, barras de fôlego e de poderes especiais, protetor de tela, saque instantâneo"
L["Overview_PageFrames"] = "layout do Modo de Edição, janelas arrastáveis, texto da zona e mensagens de erro"
L["Overview_PageHuD"] = "layout, tamanho e lugar do que fica ao redor do seu personagem; alertas de feitiço"
L["Overview_PageInfobar"] = "a barra com relógio, durabilidade, moedas e outros blocos"
L["Overview_PageInventory"] = "bolsas, banco e os filtros deles"
L["Overview_PageMinimap"] = "o minimapa e o que fica ao redor dele"
L["Overview_PageNameplates"] = "as barras sobre inimigos e aliados no mundo"
L["Overview_PageProfiles"] = "quais opções pertencem a cada especialização; exportar e importar"
L["Overview_PageSystems"] = "estado dos módulos, desempenho e diagnóstico"
L["Overview_PageTooltips"] = "o que os tooltips mostram e onde eles abrem"
L["Overview_PageTracker"] = "desvanecimento do rastreador de objetivos, contagem de missões e o botão do item de missão"
L["Overview_PageUnitFrames"] = "quadros de jogador, alvo, foco, grupo, raide, chefe e arena"
L["Overview_Scope"] = "|cffffcc00Para quem uma opção é salva|r\n\n|cff88ccffPor layout|r: DPS/Tank e Healing mantêm cada um as próprias, para todos os personagens que usam o layout. A sua especialização escolhe o layout. HuD, Quadros de unidade, Cast Bars, Barras de ação, as fileiras de Auras, Infobar, Minimapa, Frame Mover e a maior parte de Extras funcionam assim. Um módulo desligado em um layout continua ligado no outro.\n|cff88ccffPor classe|r: Class Resource.\n|cff88ccffPor personagem|r: Componentes, Rastreador de objetivos, os layouts do Modo de Edição, qual layout está em uso e o lugar das bolsas. O lugar do minimapa é por personagem ou para todos, como você escolher na página dele.\n|cff88ccffTodos os personagens|r: Placas de nome, Tooltips, Combat Text, Inventory, Link Layouts, arrastar janelas, o saque instantâneo, e Aparência, a menos que você vincule o perfil dela ao layout na página \"Perfis\"."
L["Overview_WhatIsWhere"] = "|cffffcc00O que fica onde|r"
L["Pages_AroundCharacter"] = "Ao redor do seu personagem"
L["Pages_Auras"] = "Auras"
L["Pages_AurasOff"] = "Os quadros de bônus e penalidades da Blizzard, no canto superior direito da tela, mostram os seus. Os quadros de alvo, foco, alvo do alvo, chefe e arena não mostram auras."
L["Pages_BuildError"] = "Não foi possível criar esta página por causa de um erro em %s."
L["Pages_Components"] = "Componentes"
L["Pages_Extras"] = "Extras"
L["Pages_Frames"] = "Quadros e posições"
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "Placas de nome"
L["Pages_NotInstalled"] = "%s não está instalado."
L["Pages_Off"] = "%s está desligado. Ligue-o na página \"Componentes\" ou na lista de addons e recarregue."
L["Pages_OffCharacter"] = "%s está desligado neste personagem. Ligue-o na página \"Componentes\" e recarregue."
L["Pages_OpenComponents"] = "Abrir Componentes"
L["Pages_Overview"] = "Visão geral"
L["Pages_Profiles"] = "Perfis"
L["Pages_RealUI"] = "O próprio RealUI"
L["Pages_RestOfScreen"] = "O resto da tela"
L["Pages_StandingDown"] = "%s está em espera porque outro addon faz o trabalho dele. Desligue esse addon na lista de addons e recarregue para usá-lo."
L["Pages_Systems"] = "Sistemas"
L["Pages_Tracker"] = "Rastreador de objetivos"
--[[Translation missing --]]
--[[ L["Patch_DoApply"] = "A patch has been applied, the UI must be reloaded for the changes to take affect."--]] 
--[[Translation missing --]]
--[[ L["Patch_MiniPatch"] = "RealUI Mini Patch"--]] 
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_BarsScope"] = "Escopo de perfil: Barras de ação"
L["Profiles_BarsScopeDesc"] = "|cff88ccffEscopo de perfil: Barras de ação|r\n\nO RealUI_ActionBars guarda os próprios perfis em RealUI_ActionBarsDB. Quando este escopo está vinculado, o perfil das barras troca junto com os escopos Core e Skins em cada troca coordenada.\n\nClique no botão abaixo para abrir a configuração das barras de ação, com as opções de cada barra."
L["Profiles_BarsScopeWarning"] = "|cffff8800Os perfis são gerenciados pela página de perfis do RealUI. Não crie nem troque perfis por aqui: use a página \"Perfis\" na lista à esquerda.|r"
L["Profiles_Coordinated"] = "Troca de perfil coordenada"
L["Profiles_CoordinatedDesc"] = "|cffffcc00Trocar todos os escopos vinculados|r\nEscolha um perfil e clique em \"Trocar todos\" para mudar os perfis Core, Skins e Barras de ação de uma vez. Só participam os escopos com o vínculo ligado."
L["Profiles_CoreScope"] = "Escopo de perfil: Core"
L["Profiles_CoreScopeDesc"] = "|cff88ccffEscopo de perfil: Core|r\n\nControla o perfil AceDB principal do RealUI (RealUI_ConfigDB). Inclui as opções da Infobar, as posições do Frame Mover, as opções dos módulos, a configuração do HuD e todas as outras opções básicas.\n\nCom a LibDualSpec, o perfil pode trocar automaticamente quando você muda de especialização."
L["Profiles_Create"] = "Criar novo perfil"
L["Profiles_CreateDesc"] = "Digite um nome e pressione Enter para criar um novo perfil em todos os escopos vinculados."
L["Profiles_Delete"] = "Excluir perfil"
L["Profiles_DeleteConfirm"] = "Tem certeza de que quer excluir este perfil em todos os escopos?"
L["Profiles_Deleted"] = "|cff00ff00Perfis do RealUI:|r perfil excluído: '%s'%s."
L["Profiles_DeleteDesc"] = "Escolha um perfil para excluir. Ele é excluído em todos os escopos que o têm (Core, Barras de ação e Skins). Os perfis integrados RealUI e RealUI-Healing não podem ser excluídos, nem um perfil que esteja ativo em algum escopo."
L["Profiles_ExportAll"] = "Exportar todos os vinculados"
L["Profiles_ExportAllDesc"] = "Exporta os perfis de todos os escopos vinculados em um único texto."
L["Profiles_ExportBars"] = "Exportar Barras de ação"
L["Profiles_ExportBarsDesc"] = "Exporta o perfil ativo das barras de ação em um texto que pode ser copiado."
L["Profiles_ExportCore"] = "Exportar Core"
L["Profiles_ExportCoreDesc"] = "Exporta o perfil Core ativo em um texto que pode ser copiado."
L["Profiles_ExportFailed"] = "Falha ao exportar: %s"
L["Profiles_ExportImport"] = "Exportar / Importar"
L["Profiles_ExportImportDesc"] = "|cffffcc00Exportar e importar perfis|r\n\nExporte os dados do seu perfil em um texto para compartilhar ou importe o perfil de outro jogador. Os textos usam AceSerializer-3.0 com codificação base64 e podem ser colados sem problemas em chat, fóruns ou Discord."
L["Profiles_ExportSkins"] = "Exportar Skins"
L["Profiles_ExportSkinsDesc"] = "Exporta o perfil Skins ativo em um texto que pode ser copiado."
L["Profiles_ExportString"] = "Texto de exportação"
L["Profiles_ExportStringDesc"] = "Copie este texto para compartilhar o seu perfil. Clique em um dos botões de exportar acima para gerá-lo."
L["Profiles_Import"] = "Importar"
L["Profiles_ImportDesc"] = "Verifica o texto colado e o importa para o perfil atual.\nCole o texto e primeiro clique fora da caixa de texto, depois clique em \"Importar\"."
L["Profiles_ImportDone"] = "|cff00ff00Perfis do RealUI:|r importação concluída. Escopos importados: %s"
L["Profiles_ImportEmpty"] = "|cffff4444Perfis do RealUI:|r nenhum texto para importar. Cole um texto, clique fora da caixa de texto e depois clique em \"Importar\"."
L["Profiles_ImportError"] = "|cffff4444Perfis do RealUI:|r erro na importação: %s"
L["Profiles_ImportFailed"] = "|cffff4444Perfis do RealUI:|r falha na importação: %s"
L["Profiles_ImportString"] = "Texto para importar"
L["Profiles_ImportStringDesc"] = "Cole aqui um texto de exportação do RealUI e clique em \"Importar\" para aplicá-lo."
L["Profiles_LinkActionBars"] = "Vincular o escopo Barras de ação"
L["Profiles_LinkActionBarsDesc"] = "Quando ligado, os perfis das barras de ação (RealUI_ActionBars) trocam junto com os perfis Core nas trocas coordenadas.\n\nPadrão: ligado (as barras de ação costumam mudar com a especialização)."
L["Profiles_LinkSkins"] = "Vincular o escopo Skins"
L["Profiles_LinkSkinsDesc"] = "Quando ligado, os perfis Skins trocam junto com os perfis Core nas trocas coordenadas.\n\nPadrão: desligado (o visual costuma ser o mesmo em todas as especializações)."
L["Profiles_NothingToDelete"] = "\"Excluir perfil\" fica esmaecido porque não há perfil para excluir: RealUI, RealUI-Healing e os perfis em uso são sempre mantidos."
L["Profiles_OpenBars"] = "Configurar as barras de ação"
L["Profiles_OpenBarsDesc"] = "Abre a configuração do RealUI ActionBars."
L["Profiles_Profile"] = "Perfil"
L["Profiles_ProfileDesc"] = "Escolha o perfil de destino para todos os escopos vinculados."
L["Profiles_ScopeLinks"] = "Vínculos dos escopos"
L["Profiles_ScopeLinksDesc"] = "Decide quais escopos participam da troca de perfil coordenada e das trocas feitas pelo DualSpec."
L["Profiles_SkinsScope"] = "Escopo de perfil: Skins"
L["Profiles_SkinsScopeDesc"] = "|cff88ccffEscopo de perfil: Skins|r\n\nControla as opções de aparência salvas em RealUI_SkinsDB: cor dos quadros, cor dos botões, fontes, escala da interface e o visual dos addons.\n\nOs perfis Skins costumam ser compartilhados entre as especializações, porque as preferências de aparência raramente mudam de uma para outra."
L["Profiles_SkinsScopeMissing"] = "|cff88ccffEscopo de perfil: Skins|r\n\nRealUI_Skins não está carregado no momento. O gerenciamento dos perfis Skins não está disponível."
L["Profiles_SpecMapping"] = "Atribuição DualSpec"
L["Profiles_SpecMappingAssign"] = "Atribui um perfil Core a %s (%s)."
L["Profiles_SpecMappingDesc"] = "|cffffcc00Especialização → perfil|r\n\nAtribua um perfil Core a cada uma das suas especializações. Quando você muda de especialização, o RealUI passa para o perfil atribuído."
L["Profiles_SwitchAll"] = "Trocar todos"
L["Profiles_SwitchAllDesc"] = "Troca todos os escopos vinculados para o perfil escolhido."
L["Queue"] = "Fila"
L["Queue_InQueue"] = "Na fila"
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
L["Repair_AskAbove"] = "Perguntar acima de (ouro)"
L["Repair_AskAboveDesc"] = "Pergunta antes de reparar quando a conta passa desta quantia de ouro. Com 0, nunca pergunta só pelo valor; uma conta que pareça um erro sempre é perguntada."
L["Repair_Automatic"] = "Reparar automaticamente"
L["Repair_AutomaticDesc"] = "Repara todo o seu equipamento quando você fala com um comerciante que faz reparos."
L["Repair_GuildFunds"] = "Usar fundos da guilda"
L["Repair_GuildFundsDesc"] = "Repara com o banco da guilda quando o seu limite de saque cobre o custo; caso contrário, usa o seu próprio dinheiro."
L["Repair_Header"] = "Reparo automático"
L["Repair_MammothAlliance"] = "Mamute da Tundra do Viajante (Aliança)"
L["Repair_MammothHorde"] = "Mamute da Tundra do Viajante (Horda)"
L["Repair_Mount"] = "Montaria de reparo"
L["Repair_MountDesc"] = "Escolha qual montaria de reparo evocar com o clique direito no bloco de durabilidade"
L["Repair_Settings"] = "Opções de durabilidade"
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
L["Scope_AccountWide"] = "Para toda a conta."
L["Scope_Appearance"] = "o perfil Skins em uso. Todos os personagens compartilham um, a menos que você o vincule ao layout na página \"Perfis\". As opções salvas em outro lugar avisam."
L["Scope_Auras"] = "todos os personagens desta conta. As fileiras na aba de cada unidade são salvas separadamente para os layouts DPS/Tank e Healing."
L["Scope_Character"] = "este personagem."
L["Scope_Class"] = "todos os seus personagens desta classe, nos dois layouts. \"Enabled\" é salvo somente para o layout %s."
L["Scope_ControlAccount"] = "Salvo para todos os personagens."
L["Scope_ControlCharacter"] = "Salvo somente para este personagem."
L["Scope_ControlMinimap"] = "Salvo conforme \"Escopo da posição\", acima."
L["Scope_ControlPerLayout"] = "Salvo por layout."
L["Scope_Extras"] = "o layout %s, para cada personagem que o usa. O outro layout mantém os próprios. As opções marcadas como \"Para toda a conta\" são salvas para todos os personagens."
L["Scope_Frames"] = "Frame Mover: o layout %s, para cada personagem que o usa. Modo de Edição: este personagem. Draggable Frames: todos os personagens."
L["Scope_HuD"] = "o layout %s, para cada personagem que o usa. O outro layout mantém os próprios. O layout e os dois layouts do Modo de Edição são salvos para este personagem; \"Link Layouts\", para todos."
L["Scope_Inventory"] = "todos os personagens desta conta, nos dois layouts. O lugar para onde você arrasta as bolsas é salvo para este personagem."
L["Scope_Layout"] = "o layout %s, para cada personagem que o usa. O outro layout mantém os próprios."
L["Scope_LayoutMixed"] = "o layout %s, para cada personagem que o usa. O outro layout mantém os próprios. As opções salvas em outro lugar avisam."
L["Scope_Minimap"] = "o layout %s, para cada personagem que o usa. O outro layout mantém os próprios. O lugar do minimapa é salvo à parte: veja a aba \"Position\"."
L["Scope_Overview"] = "nada aqui. Todas as outras páginas começam com uma linha como esta; o significado das palavras está mais abaixo."
L["Scope_Profiles"] = "os perfis são compartilhados por todos os personagens. O perfil usado por cada especialização e as opções de vínculo são salvos para este personagem."
L["Scope_SavedFor"] = "|cffffcc00Salvo para:|r %s"
L["Scope_Systems"] = "opções dos módulos e monitor de desempenho: o layout %s, para cada personagem que o usa. Modo da GC: com o perfil Skins, para todos os personagens, a menos que esteja vinculado ao layout."
L["ScreenSaver"] = "Protetor de tela"
L["ScreenSaver_CombatWarning"] = "Aviso de combate"
L["ScreenSaver_CombatWarningDesc"] = "Toca um som de aviso se você entrar em combate enquanto estiver LDT."
L["ScreenSaver_Desc"] = "Escurece a tela quando você está LDT."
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
L["Systems_Actions"] = "Ações"
L["Systems_Compatibility"] = "Compatibilidade"
L["Systems_CompatibilityCheck"] = "Verificação de compatibilidade"
L["Systems_CompatibilityManager"] = "Gerenciador de compatibilidade"
L["Systems_CompatibilityNone"] = "Nenhum problema de compatibilidade encontrado"
L["Systems_CompatibilityRun"] = "Verificar compatibilidade"
L["Systems_Deployment"] = "Instalação"
L["Systems_DeploymentValidator"] = "Verificador da instalação"
L["Systems_Desc"] = "Configura os sistemas avançados do RealUI: módulos, monitor de desempenho, perfis e layouts."
L["Systems_DisplayCurrent"] = "Tela atual"
L["Systems_DisplayNone"] = "Tela: %dx%d\nNenhuma predefinição de tela escolhida"
L["Systems_DisplayOpen"] = "Abrir Configuração de tela"
L["Systems_DisplayOpenDesc"] = "Abre a escolha de predefinições de tela para mudar resolução, escala e HDR"
L["Systems_DisplayText"] = "Tela: %dx%d\nPredefinição: %s\nModo de cor: %s\nEscala: %.2g  |  Fonte: %.2g"
L["Systems_GCCombat"] = "Pausa em combate — para a GC durante o combate e limpa depois. Arriscada com muita memória"
L["Systems_GCDefault"] = "Padrão — comportamento normal da GC do Lua, pode causar pausas longas de vez em quando"
L["Systems_GCDesc"] = "Controla como funciona a coleta de lixo do Lua, a limpeza da memória. Isso afeta as microtravadas causadas por essa limpeza. As mudanças têm efeito na hora e ficam salvas entre sessões."
L["Systems_GCHeader"] = "Ajuste da coleta de lixo"
L["Systems_GCMemory"] = "Memória atual dos addons: %.1f MB"
L["Systems_GCMode"] = "Modo da GC"
L["Systems_GCModeDesc"] = "Suave: passagens de GC menores e mais frequentes (melhor para a maioria).\nPadrão: comportamento normal do Lua, pode causar travadas de 30-80 ms com muita memória.\nPausa em combate: para a GC por completo durante o combate — nenhuma travada de GC em combate, mas a memória cresce sem limite. Use com cuidado acima de 500MB de memória de addons."
L["Systems_GCNote"] = "|cffffcc00Nota:|r se você usa muitos addons (500MB+), 'Suave' é o recomendado. 'Pausa em combate' pode causar uma travada grande quando o combate termina, porque toda a memória adiada é limpa de uma vez."
L["Systems_GCShared"] = "|cffffcc00Opção compartilhada:|r este modo da GC é salvo na configuração compartilhada (AuroraConfig.gcMode). Se depois você passar a usar o Aurora sozinho, a opção é mantida automaticamente."
L["Systems_GCSmooth"] = "Suave (recomendado) — passagens de GC pequenas e frequentes, reduz as travadas grandes"
L["Systems_GCTuning"] = "Ajuste da GC"
L["Systems_Header"] = "Configuração avançada dos sistemas"
L["Systems_LayoutCurrent"] = "Layout atual"
L["Systems_LayoutDPSTank"] = "Layout DPS/Tank"
L["Systems_LayoutHealing"] = "Layout Healing"
L["Systems_LayoutManager"] = "Gerenciador de layouts"
L["Systems_LayoutSwitch"] = "Trocar layout"
L["Systems_LayoutText"] = "Layout: %d - %s"
L["Systems_LayoutToggle"] = "Alternar layout"
L["Systems_ModuleActionBars"] = "Layout das barras de ação"
L["Systems_ModuleCooldownCount"] = "Contagem de recarga"
L["Systems_ModuleCounts"] = "Inicializado: %s\nTotal de módulos: %d\nLigados: %d\nDesligados: %d"
L["Systems_ModuleEventNotifier"] = "Avisos de eventos"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleFramework"] = "Estrutura de módulos"
L["Systems_ModuleList"] = "Módulos registrados"
L["Systems_ModuleLoot"] = "Janelas de saque"
L["Systems_ModuleOff"] = "%s: desligado. Mude em %s."
L["Systems_ModuleOn"] = "%s: ligado. Mude em %s."
L["Systems_ModuleSpellAlerts"] = "Alertas de feitiço"
L["Systems_ModuleState"] = "Tipo: %s\nEstado: %s"
L["Systems_ModuleWorldMarker"] = "Botões de marcadores de mundo"
L["Systems_OpenPage"] = "Abrir a página"
L["Systems_PerformanceMonitor"] = "Monitor de desempenho"
L["Systems_Profiles"] = "Sistema de perfis"
L["Systems_ProfilesMoved"] = "|cffffcc00O gerenciamento de perfis mudou de lugar|r\n\nAgora todos os perfis são gerenciados em uma única página.\n\nAbra a página |cff88ccffPerfis|r para gerenciar os perfis Core, Skins e Barras de ação, as atribuições DualSpec, os vínculos dos escopos e a exportação e importação."
L["Systems_Statistics"] = "Estatísticas atuais"
L["Systems_StatisticsNone"] = "Dados de desempenho indisponíveis"
L["Systems_StatisticsText"] = "Memória: %.2f MB (pico: %.2f MB)\nCPU: %.2f ms (pico: %.2f ms)\nTaxa de quadros: %.1f FPS (mín.: %.1f FPS)"
L["Systems_Validation"] = "Estado da verificação"
L["Systems_ValidationFailed"] = "Falha na verificação:"
L["Systems_ValidationPassed"] = "Verificação aprovada!"
L["Systems_ValidationRun"] = "Executar verificação"
L["Systems_ValidationText"] = "Verificado: %s\nAprovado: %s\nErros: %d\nAvisos: %d"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorAnchor"] = "Ancorar no cursor"
L["Tooltips_CursorAnchorDesc"] = "O tooltip padrão segue o cursor do mouse: unidades e objetos no mundo, quadros de unidade e botões de ação (enquanto a opção UberTooltips do jogo estiver ligada, que é o padrão dela). Tooltips que se posicionam sozinhos, como os marcadores do mapa e os itens das bolsas, ficam onde estão.\n\n|cff888888Desligado, mantém a posição padrão do tooltip, definida por \"HUD Tooltip\" no Modo de Edição.|r"
L["Tooltips_CursorOff"] = "\"Lado\" e os deslocamentos ficam esmaecidos enquanto \"Ancorar no cursor\" estiver desligado."
L["Tooltips_CursorSide"] = "Lado"
L["Tooltips_CursorSideDesc"] = "De que lado do cursor o tooltip abre."
L["Tooltips_CursorXDesc"] = "Deslocamento horizontal em relação ao cursor."
L["Tooltips_CursorYDesc"] = "Deslocamento vertical em relação ao cursor."
L["Tooltips_EnemyForces"] = "Forças inimigas"
--[[Translation missing --]]
--[[ L["Tooltips_ShowIDs"] = "Show object IDs"--]] 
L["Tooltips_ShowIDsDesc"] = "O ID de itens, feitiços, auras e criaturas, e de missões no mapa, no registro de missões e no rastreador de objetivos. Fica de fora onde o jogo o oculta."
--[[Translation missing --]]
--[[ L["Tooltips_ShowRealm"] = "Show realm names"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_ShowTitles"] = "Show player titles"--]] 
L["Tracker_BossFade"] = "Desvanecer em lutas contra chefes"
L["Tracker_BossFadeDesc"] = "Desvanece o rastreador do começo ao fim do encontro, em qualquer instância ou no mundo aberto. Não durante uma pedra-chave Mítica+, em que o rastreador traz o cronômetro."
L["Tracker_CombatFade"] = "Desvanecer conforme o combate"
L["Tracker_CombatFadeDesc"] = "Dá ao rastreador as opacidades abaixo, conforme combate, alvo e vida."
L["Tracker_Conflict"] = "|cffff6600RealUI Tracker:|r desativado — em conflito com %s. Desinstale-o para usar o RealUI Tracker."
L["Tracker_Context"] = "Contexto"
L["Tracker_Desc"] = "Desvanece o rastreador de objetivos da Blizzard em combate, em lutas contra chefes e nos tipos de instância escolhidos, adiciona um botão de item de missão e mostra a contagem de missões, a capacidade do registro e as missões prontas para entregar.\n\nDefinidos em outro lugar: o lugar e a altura do rastreador no Modo de Edição da Blizzard, o visual com \"Visual do rastreador de objetivos\" na página \"Aparência\", e a tecla do botão em Atalhos de teclado > Addons > RealUI Tracker."
L["Tracker_Display"] = "Exibição"
L["Tracker_FadeFriendly"] = "Alvo amistoso"
L["Tracker_FadeHostile"] = "Alvo hostil"
L["Tracker_FadeHurt"] = "Ferido / pouco poder"
L["Tracker_Hide"] = "Ocultar em instâncias"
L["Tracker_HideDesc"] = "Oculta o rastreador automaticamente nos tipos de instância escolhidos abaixo."
L["Tracker_HideIn"] = "Ocultar o rastreador em:"
L["Tracker_HideNote"] = "O rastreador some por completo nesses tipos de instância e volta quando você sai. Ele continua clicável onde está, inclusive os botões de itens de missão."
L["Tracker_ItemButton"] = "Botão do item"
L["Tracker_ItemButtonBinding"] = "Usar o item da missão mais próxima"
L["Tracker_ItemButtonDrag"] = "Arraste com o direito para mover"
L["Tracker_ItemButtonNote"] = "O clique esquerdo ou a tecla de atalho usa o item. Arrastar com o botão direito move o botão. Defina a tecla em Atalhos de teclado > Addons > RealUI Tracker. Mudanças feitas em combate valem quando o combate terminar."
L["Tracker_ItemButtonResetDesc"] = "Coloca o botão de volta no lugar padrão."
L["Tracker_ItemButtonShow"] = "Mostrar o botão do item"
L["Tracker_ItemButtonShowDesc"] = "Mostra um botão para o item utilizável da missão mais próxima, ou da missão em destaque no mapa quando ela tem um."
L["Tracker_Mouseover"] = "Ao passar o mouse"
L["Tracker_MouseoverOpacity"] = "Opacidade desvanecida"
L["Tracker_MouseoverReveal"] = "Revelar ao passar o mouse"
L["Tracker_MouseoverRevealDesc"] = "Fora de combate, mantém o rastreador desvanecido até o mouse passar sobre ele."
L["Tracker_QuestCapacity"] = "Capacidade do registro"
L["Tracker_QuestCapacityDesc"] = "Mostra o quanto o registro de missões está cheio no cabeçalho superior do rastreador, por exemplo 12/35. Laranja a três ou menos do limite, vermelho quando cheio."
L["Tracker_QuestCount"] = "Contagem de missões"
L["Tracker_QuestCountDesc"] = "Mostra o número de itens rastreados no cabeçalho de cada seção."
L["Tracker_QuestNumber"] = "Missão %d"
L["Tracker_TurnInColor"] = "Cor de entrega"
L["Tracker_TurnInColorDesc"] = "Mostra em verde os títulos das missões prontas para entregar."
L["Tracker_Wowhead"] = "Link do Wowhead"
L["Tracker_WowheadDesc"] = "Adiciona \"Link do Wowhead\" ao menu de clique direito das missões no rastreador e no registro de missões."
L["Tracker_WowheadHint"] = "Ctrl+C para copiar, Esc para fechar"
L["Tracker_WowheadMenu"] = "Link do Wowhead"
L["Tutorial_Components"] = "Componentes modulares"
L["Tutorial_ComponentsText"] = "O RealUI é feito de addons separados: barras de ação, placas de identificação, bolsas, dicas, rastreador de missões e mais.\n\n• Ative ou desative cada um em |cffffcc00/realadv|r > Componentes.\n• Desative um deles se preferir outro addon para a mesma função.\n• Uma mudança ali exige recarregar a interface."
L["Tutorial_Finish"] = "Tutorial concluído!"
L["Tutorial_FinishText"] = "Algumas coisas que vale a pena experimentar primeiro:\n\n• Marque \"%s\" na barra do |cffffcc00/realui|r para arrastar os quadros do HuD. Desmarque quando terminar.\n• |cffffcc00/rab bind|r: aponte para um botão de ação e pressione uma tecla para atribuí-la.\n• |cffffcc00/realui display|r: escala da interface e tamanho do texto para a sua tela.\n\n|cffffcc00/tutorial|r abre esta janela de novo, |cffffcc00/tutorial help|r mostra mais comandos."
L["Tutorial_Help"] = "Dicas de configuração"
L["Tutorial_HelpText"] = "• |cffffcc00/realui setup|r: refazer a configuração inicial.\n• |cffffcc00/realui display|r: escala da interface e tamanho do texto para a sua tela.\n• |cffffcc00/realui newdefaults|r: ver os padrões que mudaram e escolher os que você quer.\n• |cffffcc00/realui editmode reset|r: recriar os dois layouts do RealUI no Modo de Edição.\n• |cffffcc00/realui reset|r: começar do zero; pergunta o que redefinir.\n• |cffffcc00/rab|r e |cffffcc00/rnp|r: opções das barras de ação e das placas de identificação.\n• |cffffcc00/rab bind|r: atalhos de teclado, apontando para um botão.\n• |cffffcc00/rl|r: recarregar a interface."
L["Tutorial_Interface"] = "Visão geral da interface"
L["Tutorial_InterfaceText"] = "• O HuD em volta do seu personagem mostra você e o seu alvo: vida, recurso, barras de lançamento, bônus e penalidades.\n• As barras de ação ficam abaixo do HuD e na lateral da tela.\n• A barra de informações acompanha a borda inferior: relógio, durabilidade, moedas e mais. Aponte para um bloco para ver os detalhes.\n• O minimapa fica no canto superior esquerdo."
L["Tutorial_Layouts"] = "Layouts"
L["Tutorial_LayoutsText"] = "O RealUI tem dois layouts: %s e %s.\n\n• O layout muda com a sua especialização.\n• Cada layout guarda as próprias posições e tamanhos, então ajuste o que você está usando.\n• |cffffcc00/layoutswitch 1|r e |cffffcc00/layoutswitch 2|r trocam manualmente."
L["Tutorial_Welcome"] = "Boas-vindas ao RealUI!"
L["Tutorial_WelcomeText"] = "O RealUI substitui a maior parte da interface do jogo. Dois comandos abrem as opções:\n\n• |cffffcc00/realui|r abre a barra de opções. Cada ícone abre a sua página.\n• |cffffcc00/realadv|r abre a janela com todas as opções. A página \"Visão geral\" diz onde fica cada coisa.\n\nA maioria das mudanças aparece na hora. Se alguma exigir recarregar, o RealUI pergunta quando você fecha a janela."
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
