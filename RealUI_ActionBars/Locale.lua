local _, private = ...

-- This addon also runs without RealUI, so it has texts of its own (RealUI.L may
-- not be there) and leaves RealUI.locale alone. The English lines come first and
-- a language overrides them: a missing translation reads in English.
local L = {}
private.L = L

local locale = _G.GAME_LOCALE or _G.GetLocale()

L["Flyout_Title"] = "Gear sets"
L["Flyout_NoSets"] = "No gear sets saved yet."
L["Flyout_NoneWorn"] = "No whole set is worn."
L["Flyout_Worn"] = "Worn"
L["Flyout_Options"] = "Gear set flyouts"
L["Flyout_OptionsDesc"] = "Tick a button to make it a flyout of your character's gear sets: click it, or press its key, to open them, and click a set to put it on. The button's own action is kept and comes back when you untick it.\n\n|cffffcc00Saved for this character|r, for every specialization and both HuD layouts."
L["Flyout_Off"] = "gear set flyouts are off because a safety check failed. All buttons keep their own action."
L["Flyout_ButtonOff"] = "bar %d, button %d could not be made a gear set flyout. It keeps its own action."

if locale == "deDE" then

-- cf-localization: locale="deDE", format="lua_additive_table", handle-unlocalized="comment", namespace="ActionBars"
-- ActionBars
L["Flyout_Title"] = "Ausrüstungssets"
L["Flyout_NoSets"] = "Noch keine Ausrüstungssets gespeichert."
L["Flyout_NoneWorn"] = "Kein vollständiges Set angelegt."
L["Flyout_Worn"] = "Angelegt"
L["Flyout_Options"] = "Flyouts für Ausrüstungssets"
L["Flyout_OptionsDesc"] = "Hake eine Taste an, um sie zu einem Flyout mit den Ausrüstungssets deines Charakters zu machen: Ein Klick darauf oder ihre Tastenbelegung öffnet die Sets, ein Klick auf ein Set legt es an. Die eigene Aktion der Taste bleibt erhalten und ist wieder da, wenn du den Haken entfernst.\n\n|cffffcc00Gilt für diesen Charakter|r, in jeder Spezialisierung und beiden HuD-Layouts."
L["Flyout_Off"] = "Die Flyouts für Ausrüstungssets sind aus, weil eine Sicherheitsprüfung fehlgeschlagen ist. Alle Tasten behalten ihre eigene Aktion."
L["Flyout_ButtonOff"] = "Leiste %d, Taste %d konnte nicht zu einem Flyout für Ausrüstungssets gemacht werden. Sie behält ihre eigene Aktion."
-- cf-localization end
elseif locale == "esES" then

-- cf-localization: locale="esES", format="lua_additive_table", handle-unlocalized="comment", namespace="ActionBars"
-- ActionBars
L["Flyout_Title"] = "Conjuntos de equipo"
L["Flyout_NoSets"] = "Aún no hay conjuntos de equipo guardados."
L["Flyout_NoneWorn"] = "No llevas ningún conjunto completo."
L["Flyout_Worn"] = "Equipado"
L["Flyout_Options"] = "Desplegables de conjuntos de equipo"
L["Flyout_OptionsDesc"] = "Marca un botón para convertirlo en un desplegable con los conjuntos de equipo de tu personaje: haz clic en él o pulsa su tecla para abrirlos y haz clic en un conjunto para ponértelo. La acción propia del botón se conserva y vuelve cuando lo desmarcas.\n\n|cffffcc00Se guarda para este personaje|r, en todas sus especializaciones y en los dos diseños del HuD."
L["Flyout_Off"] = "los desplegables de conjuntos de equipo están desactivados porque ha fallado una comprobación de seguridad. Todos los botones conservan su acción."
L["Flyout_ButtonOff"] = "barra %d, botón %d: no se ha podido convertir en un desplegable de conjuntos de equipo. Conserva su acción."
-- cf-localization end
elseif locale == "esMX" then

-- cf-localization: locale="esMX", format="lua_additive_table", handle-unlocalized="comment", namespace="ActionBars"
-- ActionBars
L["Flyout_Title"] = "Conjuntos de equipo"
L["Flyout_NoSets"] = "Aún no hay conjuntos de equipo guardados."
L["Flyout_NoneWorn"] = "No llevas ningún conjunto completo."
L["Flyout_Worn"] = "Equipado"
L["Flyout_Options"] = "Desplegables de conjuntos de equipo"
L["Flyout_OptionsDesc"] = "Marca un botón para convertirlo en un desplegable con los conjuntos de equipo de tu personaje: haz clic en él o presiona su tecla para abrirlos y haz clic en un conjunto para ponértelo. La acción propia del botón se conserva y vuelve cuando lo desmarcas.\n\n|cffffcc00Se guarda para este personaje|r, en todas sus especializaciones y en los dos diseños del HuD."
L["Flyout_Off"] = "los desplegables de conjuntos de equipo están desactivados porque falló una comprobación de seguridad. Todos los botones conservan su acción."
L["Flyout_ButtonOff"] = "barra %d, botón %d: no se pudo convertir en un desplegable de conjuntos de equipo. Conserva su acción."
-- cf-localization end
elseif locale == "frFR" then

-- cf-localization: locale="frFR", format="lua_additive_table", handle-unlocalized="comment", namespace="ActionBars"
-- ActionBars
L["Flyout_Title"] = "Ensembles d'équipement"
L["Flyout_NoSets"] = "Aucun ensemble d'équipement enregistré."
L["Flyout_NoneWorn"] = "Aucun ensemble complet n'est porté."
L["Flyout_Worn"] = "Équipé"
L["Flyout_Options"] = "Menus d'ensembles d'équipement"
L["Flyout_OptionsDesc"] = "Cochez un bouton pour en faire un menu déroulant des ensembles d'équipement de votre personnage : cliquez dessus ou appuyez sur sa touche pour les ouvrir, puis cliquez sur un ensemble pour l'enfiler. L'action du bouton est conservée et revient quand vous le décochez.\n\n|cffffcc00Enregistré pour ce personnage|r, dans toutes ses spécialisations et les deux dispositions du HuD."
L["Flyout_Off"] = "les menus d'ensembles d'équipement sont désactivés, car un contrôle de sécurité a échoué. Tous les boutons gardent leur action."
L["Flyout_ButtonOff"] = "barre %d, bouton %d : impossible d'en faire un menu d'ensembles d'équipement. Il garde son action."
-- cf-localization end
elseif locale == "itIT" then

-- cf-localization: locale="itIT", format="lua_additive_table", handle-unlocalized="comment", namespace="ActionBars"
-- ActionBars
L["Flyout_Title"] = "Completi d'equipaggiamento"
L["Flyout_NoSets"] = "Nessun completo d'equipaggiamento salvato."
L["Flyout_NoneWorn"] = "Nessun completo indossato per intero."
L["Flyout_Worn"] = "Indossato"
L["Flyout_Options"] = "Menu dei completi d'equipaggiamento"
L["Flyout_OptionsDesc"] = "Spunta un pulsante per farne un menu a comparsa con i completi d'equipaggiamento del tuo personaggio: fai clic sul pulsante o premi il suo tasto per aprirli e fai clic su un completo per indossarlo. L'azione del pulsante viene conservata e torna quando togli la spunta.\n\n|cffffcc00Salvato per questo personaggio|r, in ogni specializzazione e in entrambi i layout dell'HuD."
L["Flyout_Off"] = "i menu dei completi d'equipaggiamento sono disattivati perché un controllo di sicurezza non è riuscito. Tutti i pulsanti mantengono la propria azione."
L["Flyout_ButtonOff"] = "barra %d, pulsante %d: impossibile farne un menu dei completi d'equipaggiamento. Mantiene la propria azione."
-- cf-localization end
elseif locale == "koKR" then

-- cf-localization: locale="koKR", format="lua_additive_table", handle-unlocalized="comment", namespace="ActionBars"
-- ActionBars
L["Flyout_Title"] = "장비 구성"
L["Flyout_NoSets"] = "저장된 장비 구성이 없습니다."
L["Flyout_NoneWorn"] = "완전히 착용한 구성이 없습니다."
L["Flyout_Worn"] = "착용 중"
L["Flyout_Options"] = "장비 구성 펼침 메뉴"
L["Flyout_OptionsDesc"] = "단축 버튼을 선택하면 캐릭터의 장비 구성을 보여 주는 펼침 메뉴가 됩니다. 버튼을 클릭하거나 단축키를 누르면 열리고, 구성을 클릭하면 착용합니다. 버튼에 원래 있던 행동은 그대로 보관되며 선택을 해제하면 돌아옵니다.\n\n|cffffcc00이 캐릭터에만 저장됩니다|r. 모든 전문화와 두 HuD 레이아웃에 적용됩니다."
L["Flyout_Off"] = "안전 검사에 실패하여 장비 구성 펼침 메뉴를 사용하지 않습니다. 모든 버튼은 원래 행동을 유지합니다."
L["Flyout_ButtonOff"] = "행동 단축바 %d, 버튼 %d: 장비 구성 펼침 메뉴로 만들지 못했습니다. 원래 행동을 유지합니다."
-- cf-localization end
elseif locale == "ptBR" then

-- cf-localization: locale="ptBR", format="lua_additive_table", handle-unlocalized="comment", namespace="ActionBars"
-- ActionBars
L["Flyout_Title"] = "Conjuntos de equipamento"
L["Flyout_NoSets"] = "Nenhum conjunto de equipamento salvo ainda."
L["Flyout_NoneWorn"] = "Nenhum conjunto completo equipado."
L["Flyout_Worn"] = "Equipado"
L["Flyout_Options"] = "Menus de conjuntos de equipamento"
L["Flyout_OptionsDesc"] = "Marque um botão para transformá-lo em um menu com os conjuntos de equipamento do seu personagem: clique nele ou pressione sua tecla para abri-los e clique em um conjunto para equipá-lo. A ação do próprio botão é mantida e volta quando você o desmarca.\n\n|cffffcc00Salvo para este personagem|r, em todas as especializações e nos dois layouts do HuD."
L["Flyout_Off"] = "os menus de conjuntos de equipamento estão desativados porque uma verificação de segurança falhou. Todos os botões mantêm a própria ação."
L["Flyout_ButtonOff"] = "barra %d, botão %d: não foi possível transformá-lo em um menu de conjuntos de equipamento. Ele mantém a própria ação."
-- cf-localization end
elseif locale == "ruRU" then

-- cf-localization: locale="ruRU", format="lua_additive_table", handle-unlocalized="comment", namespace="ActionBars"
-- ActionBars
L["Flyout_Title"] = "Комплекты экипировки"
L["Flyout_NoSets"] = "Сохраненных комплектов экипировки пока нет."
L["Flyout_NoneWorn"] = "Ни один комплект не надет полностью."
L["Flyout_Worn"] = "Надето"
L["Flyout_Options"] = "Меню комплектов экипировки"
L["Flyout_OptionsDesc"] = "Отметьте кнопку, чтобы превратить ее в раскрывающееся меню комплектов экипировки персонажа: щелкните по ней или нажмите ее клавишу, чтобы открыть меню, и щелкните по комплекту, чтобы надеть его. Собственное действие кнопки сохраняется и возвращается, когда вы снимаете отметку.\n\n|cffffcc00Сохраняется для этого персонажа|r, для всех специализаций и обеих раскладок HuD."
L["Flyout_Off"] = "меню комплектов экипировки отключены: не пройдена проверка безопасности. Все кнопки сохраняют свои действия."
L["Flyout_ButtonOff"] = "панель %d, кнопка %d: не удалось превратить в меню комплектов экипировки. Кнопка сохраняет свое действие."
-- cf-localization end
elseif locale == "zhCN" then

-- cf-localization: locale="zhCN", format="lua_additive_table", handle-unlocalized="comment", namespace="ActionBars"
-- ActionBars
L["Flyout_Title"] = "装备方案"
L["Flyout_NoSets"] = "尚未保存任何装备方案。"
L["Flyout_NoneWorn"] = "当前没有穿着完整的装备方案。"
L["Flyout_Worn"] = "已装备"
L["Flyout_Options"] = "装备方案弹出菜单"
L["Flyout_OptionsDesc"] = "勾选一个按钮，将其变为角色装备方案的弹出菜单：点击该按钮或按下它的快捷键即可打开，点击一个方案即可换上。按钮原有的动作会保留，取消勾选后恢复。\n\n|cffffcc00仅为此角色保存|r，适用于所有专精和两种HuD布局。"
L["Flyout_Off"] = "安全检查未通过，装备方案弹出菜单已停用。所有按钮保留原有动作。"
L["Flyout_ButtonOff"] = "动作条 %d 的按钮 %d 无法变为装备方案弹出菜单，将保留原有动作。"
-- cf-localization end
elseif locale == "zhTW" then

-- cf-localization: locale="zhTW", format="lua_additive_table", handle-unlocalized="comment", namespace="ActionBars"
-- ActionBars
L["Flyout_Title"] = "裝備設定"
L["Flyout_NoSets"] = "尚未儲存任何裝備設定。"
L["Flyout_NoneWorn"] = "目前沒有完整穿著的裝備設定。"
L["Flyout_Worn"] = "已裝備"
L["Flyout_Options"] = "裝備設定彈出選單"
L["Flyout_OptionsDesc"] = "勾選一個按鈕，將其變為角色裝備設定的彈出選單：點擊該按鈕或按下它的快捷鍵即可開啟，點擊一組設定即可換上。按鈕原有的動作會保留，取消勾選後恢復。\n\n|cffffcc00僅為此角色儲存|r，適用於所有專精和兩種HuD版面。"
L["Flyout_Off"] = "安全檢查未通過，裝備設定彈出選單已停用。所有按鈕保留原有動作。"
L["Flyout_ButtonOff"] = "快捷列 %d 的按鈕 %d 無法變為裝備設定彈出選單，將保留原有動作。"
-- cf-localization end
end
