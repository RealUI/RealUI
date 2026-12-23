local _, private = ...

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L

if RealUI.locale == "itIT" then

-- cf-localization: locale="itIT", format="lua_additive_table", handle-unlocalized="comment"
L["ActionBars_ActionBarsDesc"] = "Modifica la posizione e la dimensione delle Barre delle Azioni."
L["ActionBars_BarPlacementDesc"] = "|cffffcc00HuD Layout|r: le barre 1-5 sono posizionate da \"Centra\", \"Laterali\", \"Inverti l'ordine delle barre\" e \"Barre superiori: verticale\", e seguono l'HuD.\n\n|cffffcc00Free|r: posizioni tu ciascuna delle barre 1-5, e restano dove le metti. Il primo passaggio a \"Free\" lascia ogni barra dov'è; tornando indietro rientrano in \"HuD Layout\" e le tue posizioni sono conservate per il prossimo passaggio a \"Free\"."
L["ActionBars_BarsOff"] = "In grigio perché RealUI ActionBars non è attivo: non ci sono barre da posizionare."
L["ActionBars_Center"] = "Centra"
L["ActionBars_CenterDesc"] = "Aggiusta al centro la posizione delle tre Barre delle Azioni."
L["ActionBars_CenterOption"] = "%d Centra - %d Sotto"
L["ActionBars_EAB"] = "Extra Action Button"
L["ActionBars_FreeLayoutNote"] = "\"Centra\", \"Laterali\", \"Inverti l'ordine delle barre\" e \"Barre superiori: verticale\" mantengono i loro valori e tornano a valere quando \"Bar Placement\" torna su \"HuD Layout\"."
L["ActionBars_FreeOnly"] = "I pulsanti di ripristino e copia sono in grigio finché \"Bar Placement\" è su \"HuD Layout\": agiscono sulle posizioni di \"Free\"."
L["ActionBars_Move"] = "Sposta %s"
L["ActionBars_MoveDesc"] = [=[
Selezionare per consentire a RealUI di controllare la posizione di %s.]=]
L["ActionBars_NagaBar"] = "Barra 6 (Razer Naga)"
L["ActionBars_NagaBarDesc"] = "Attiva o disattiva la barra delle azioni 6, in entrambi i layout: 12 pulsanti in 4 file da 3, per un Razer Naga o un altro mouse con molti pulsanti laterali. Sta subito a destra delle barre centrali finché non la sposti. Le barre 7 e 8 sono barre aggiuntive con il proprio interruttore in questa pagina."
L["ActionBars_NagaBarElsewhere"] = "Si attiva o disattiva con \"%s\" nella scheda \"Layout\"."
L["ActionBars_NagaBarWizard"] = "%s, 4 file da 3 pulsanti"
L["ActionBars_OrderDown"] = "Barre 1-2-3"
L["ActionBars_OrderUp"] = "Barre 3-2-1"
L["ActionBars_Pet"] = "Barra dei Pet"
L["ActionBars_ReverseOrder"] = "Inverti l'ordine delle barre"
L["ActionBars_ReverseOrderDesc"] = "Impila le barre principali come 3-2-1 dall'alto, con la barra 1 più in basso, invece di 1-2-3."
L["ActionBars_ShowDoodads"] = "Mostra le decorazioni"
L["ActionBars_ShowDoodadsDesc"] = "Visualizza le decorazioni per indicare la posizione del pet e le barre di posizione."
L["ActionBars_Sides"] = "Laterali"
L["ActionBars_SidesDesc"] = "Regola la posizione delle due barre delle azioni laterali."
L["ActionBars_SidesOption"] = "%d Sinistra - %d Destra"
L["ActionBars_Stance"] = "Barra ella posizione"
L["ActionBars_TopVertical"] = "Barre superiori: verticale"
L["Alert_CantOpenInCombat"] = "Impossibile aprire la configurazione RealUI mentre si è in combattimento."
L["Alert_CombatLockdown"] = "Blocco del Combattimento"
--[[Translation missing --]]
--[[ L["Alert_WaitCombatLockdown"] = "Combat restrictions are active. The UI will be updated when out of combat."--]] 
L["Appearance_AddonMissing"] = "Un aspetto è in grigio quando il suo addon non è installato."
L["Appearance_ButtonColor"] = "Colore dei pulsanti"
L["Appearance_ClassColorHealth"] = "Salute con colore di classe"
L["Appearance_ClassColorNames"] = "Nome con colore di classe"
L["Appearance_ColorMode"] = "Modalità colore"
L["Appearance_ColorModeHDR"] = "Modalità colore: HDR"
L["Appearance_ColorUnchanged"] = "Il ripristino è in grigio per un colore che non hai cambiato: segue già la modalità colore."
L["Appearance_ConfigBar"] = "la barra aperta da /realui"
L["Appearance_FrameColor"] = "Colore dei bordi"
L["Appearance_HighRes"] = "Alta risoluzione"
L["Appearance_HighResDesc"] = "Questo raddoppierà la scala corrente della UI per semplificare la visualizzazione degli elementi dell'interfaccia. \\n\\nNote: E' consigliabile solo quando si utilizza un display con una risoluzione verticale di 1440 px o superiore."
L["Appearance_ModScale"] = "Scala della Infobar e della barra di configurazione"
L["Appearance_ModScaleDesc"] = "La dimensione di queste due, oltre alla scala dell'interfaccia. Non cambia nient'altro.\n\n%s"
L["Appearance_Pixel"] = "Pixel perfetto"
L["Appearance_PixelDesc"] = "Imposta la scala dell'interfaccia utente in modo che un pixel di gioco corrisponda ai pixel dello schermo fisico."
L["Appearance_PixelLocksScale"] = "\"Scala UI personalizzata\" è in grigio finché \"Pixel perfetto\" è attivo, perché la scala viene allora calcolata dal tuo schermo."
L["Appearance_Skins"] = "Skins"
L["Appearance_StripeOpacity"] = "Opacità delle banda"
L["Appearance_UIScale"] = "Scala UI personalizzata"
L["Appearance_UIScaleDesc"] = [=[
Imposta una scala dell'interfaccia utente personalizzata (%.2f - %.2f). Nota: gli elementi della UI potrebbero perdere la loro nitidezza.]=]
L["Appearance_WorldMapSkin"] = "Applica l'aspetto alla mappa del mondo"
L["Appearance_WorldMapSkinDesc"] = "Disegna la mappa del mondo nello stile di RealUI. Toglilo se vedi errori causati dai segnaposto della mappa (\"azione bloccata\", SetPassThroughButtons): la mappa di Blizzard non li ha. Le coordinate si vedono in entrambi i casi."
--[[Translation missing --]]
--[[ L["BindingsReminder"] = "Bindings Reminder"--]] 
--[[Translation missing --]]
--[[ L["BindingsReminderDesc"] = "Shows a visual reminder of what actions are bound to each key."--]] 
L["CastBars"] = "Barra di Cast"
L["CastBars_Bottom"] = "parte inferiore"
L["CastBars_BottomDesc"] = "Nome e durata sono visualizzati sotto le barre di cast."
L["CastBars_CenterHorizontally"] = "Centra orizzontalmente"
L["CastBars_CenterHorizontallyDesc"] = "Ancora questa barra di cast allo schermo, centrata da sinistra a destra. La sua altezza non cambia."
L["CastBars_Inside"] = "Dentro"
L["CastBars_InsideDesc"] = "Nome e durata sono visualizzati a sinistra per il giocatore e a destra per il bersaglio."
L["CastBars_ShowGCD"] = "Mostra il tempo di recupero globale"
L["CastBars_ShowGCDDesc"] = "Mostra il tempo di recupero globale sulla barra di cast."
L["CastBars_ShowSwing"] = "Mostra il timer dei colpi"
L["CastBars_ShowSwingDesc"] = "Mostra il timer dei tuoi colpi in mischia (e a distanza, per i cacciatori) come barre sottili accanto alla barra di cast. Sostituisce quello di Blizzard finché è attivo."
--[[Translation missing --]]
--[[ L["Chat"] = "Chat"--]] 
--[[Translation missing --]]
--[[ L["Chat_ClassColor"] = "Class colored names"--]] 
--[[Translation missing --]]
--[[ L["Chat_ClassColorDesc"] = "Show player names in their class color."--]] 
L["Clock_CalenderInvites"] = "Inviti in pendenza:"
L["Clock_Date"] = "Data"
L["Clock_ShowCalendar"] = "<Click> Apri calendario"
L["Clock_ShowTimer"] = "Alt+Click> Apri le impostazioni dell'orologio"
L["CombatFade"] = "Dissolvenza in combattimento"
--[[Translation missing --]]
--[[ L["CombatFade_Desc"] = "Automatically change the opacity of a frame based on combat state, health, and target status."--]] 
L["CombatFade_HarmTarget"] = "Bersaglio attaccabile"
L["CombatFade_Hurt"] = "Dolore"
L["CombatFade_InCombat"] = "In combattimento"
L["CombatFade_NoCombat"] = "Fuori dal combattimento"
L["CombatFade_Off"] = "I cursori dell'opacità sono in grigio finché la dissolvenza in combattimento è disattivata."
--[[Translation missing --]]
--[[ L["CombatFade_Target"] = "Target Selected"--]] 
--[[Translation missing --]]
--[[ L["CombatText"] = "Combat Text"--]] 
L["CombatText_Blizzard"] = "Testo di combattimento fluttuante di Blizzard"
L["CombatText_BlizzardDamage"] = "Numeri del danno sopra il bersaglio"
L["CombatText_BlizzardDamageDesc"] = "Mostra i numeri di Blizzard per il danno che infliggi, sopra l'unità colpita."
L["CombatText_BlizzardHealing"] = "Numeri delle cure sopra il bersaglio"
L["CombatText_BlizzardHealingDesc"] = "Mostra i numeri di Blizzard per le cure che effettui, sopra l'unità curata."
L["CombatText_BlizzardNameplates"] = "Numeri del danno sulle barre dei nomi"
L["CombatText_BlizzardNameplatesDesc"] = "Mostra i numeri grandi del danno di Blizzard sulle barre dei nomi nemiche."
L["CombatText_BlizzardNote"] = "Il testo di combattimento fluttuante integrato di Blizzard. Disattiva queste voci per vedere solo il testo di combattimento di RealUI."
L["CombatText_BlizzardSelf"] = "Testo di combattimento sopra il tuo personaggio"
L["CombatText_BlizzardSelfDesc"] = "Mostra il testo di Blizzard per il danno e le cure che ricevi, sopra il tuo personaggio."
L["CombatText_FontFace"] = "Carattere"
L["CombatText_FontSize"] = "Dimensione del carattere"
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
L["DragFramesDesc"] = "Permette di spostare liberamente le finestre standard dell'interfaccia. Per disattivarlo occorre ricaricare l'interfaccia."
L["EditMode_NotReady"] = "I layout della modalità Modifica di RealUI |cffff4444non sono pronti|r, quindi i due controlli qui sotto sono in grigio. Ricarica l'interfaccia per riprovare."
L["EventNotifier_EnabledDesc"] = "Mostra avvisi per inviti del calendario, eventi di gilda e nemici rari sulla minimappa. Attivandolo qui, il calendario viene controllato la prima volta dopo la prossima schermata di caricamento."
L["Extras_LootMissing"] = "\"Instant loot\" è in grigio perché il modulo del bottino di RealUI non è stato caricato."
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts_Chat"] = "Chat Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_ChatDesc"] = "This font is used for the chat box and occasionally numbers."--]] 
L["Fonts_Crit"] = "Carattere per critici e notifiche"
--[[Translation missing --]]
--[[ L["Fonts_Header"] = "Header Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_HeaderDesc"] = "This font is used primarily for titles and headers."--]] 
--[[Translation missing --]]
--[[ L["Fonts_Normal"] = "Normal Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_NormalDesc"] = "This font is used for most of the UI such as tooltips, quests, and objectives."--]] 
L["General_AccountDefaultUsed"] = "\"Use the account default\" è in grigio perché l'impostazione predefinita dell'account è già in uso."
--[[Translation missing --]]
--[[ L["General_AnchorPoint"] = "Anchor Point"--]] 
L["General_AnchorTo"] = "Ancora a"
L["General_AnchorToCastBarDesc"] = "Ancora questa barra di cast allo schermo, oppure fissala a un riquadro unità perché lo segua.\n\nQuando è fissata, gli scostamenti qui sotto si misurano dal riquadro unità invece che dallo schermo."
L["General_AnchorToResourceDesc"] = "Ancora la risorsa di classe allo schermo, oppure fissala a un riquadro unità perché lo segua.\n\nQuando è fissata, gli scostamenti qui sotto si misurano dal riquadro unità invece che dallo schermo."
L["General_AnchorToScreen"] = "Schermo"
L["General_AnchorToUnitDesc"] = "Fissa questo riquadro a un riquadro unità perché lo segua, oppure lascialo sullo schermo.\n\nConsigliato: |cff00ff00%s|r.\n\nQuesto riquadro parte già posizionato rispetto a %s, ma il legame si perde appena lo trascini. Fissarlo lo ripristina in modo permanente: lo scostamento viene salvato rispetto all'ancora, quindi il riquadro la segue chiunque dei due si muova.\n\nQuando è fissato, gli scostamenti X/Y qui sopra non valgono più. Trascina il riquadro per rifinire; lo spostamento viene salvato come scostamento dall'ancora."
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
L["General_LockDesc"] = "Togli la spunta per spostarlo con il mouse. Non viene salvato: dopo un ricaricamento è di nuovo bloccato."
L["General_LockedBy"] = "In grigio finché \"%s\" è disattivato."
L["General_LockedByPage"] = "In grigio finché %s è disattivato. Spunta \"Enabled\" in cima a questa pagina per attivarlo."
L["General_NeedsReload"] = "Richiede di ricaricare l'interfaccia per avere effetto."
--[[Translation missing --]]
--[[ L["General_NoteParent"] = "To find the name of a frame, type /fstack and hover over the frame you want to attach to. Use ALT to cycle the green highlight area"--]] 
--[[Translation missing --]]
--[[ L["General_NoteReload"] = "Note: You will need to reload the UI (/rl) for changes to take effect."--]] 
L["General_NothingDragged"] = "\"%s\" è in grigio perché questo riquadro non è stato spostato a mano."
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
L["HuD_EditModeDPSTank"] = "Layout della modalità Modifica: DPS/Tank"
L["HuD_EditModeDPSTankDesc"] = "Il layout della modalità Modifica che RealUI tiene attivo per le specializzazioni DPS e Tank. Predefinito: RealUI."
L["HuD_EditModeHealing"] = "Layout della modalità Modifica: Healing"
L["HuD_EditModeHealingDesc"] = "Il layout della modalità Modifica che RealUI tiene attivo per le specializzazioni di cura. Predefinito: RealUI-Healing."
--[[Translation missing --]]
--[[ L["HuD_Height"] = "Height"--]] 
L["HuD_Horizontal"] = "HuD: orizzontale"
L["HuD_HorizontalDesc"] = "Regola la posizione orizzontale dei riquadri unità e di ciò che vi è fissato. Le barre delle azioni e i riquadri di boss e arena restano dove sono."
L["HuD_ReattachDesc"] = "Gli elementi che hai trascinato a mano smettono di seguire i cursori \"HuD: verticale\" e \"Anchor Width\" — restano dove li hai lasciati. Questo cancella quelle posizioni per il layout attuale, così i cursori tornano a controllarli.\n\nLe barre di cast e le risorse di classe fissate a un riquadro unità non cambiano, e nemmeno le ancore di gruppo e incursione."
L["HuD_ReattachDone"] = "|cff30d0ffRealUI|r: %d elemento/i dell'HuD ricollegato/i ai cursori di posizione."
L["HuD_ReattachUndone"] = "|cff30d0ffRealUI|r: %d posizione/i impostata/e a mano ripristinata/e."
--[[Translation missing --]]
--[[ L["HuD_ReverseBars"] = "Colored when full"--]] 
L["HuD_ShowElements"] = "Anteprima dei riquadri"
--[[Translation missing --]]
--[[ L["HuD_Uninterruptible"] = "Uninterruptible"--]] 
--[[Translation missing --]]
--[[ L["HuD_UseLarge"] = "Use Large HuD"--]] 
--[[Translation missing --]]
--[[ L["HuD_UseLargeDesc"] = "Increases size of key HuD elements (Unit Frames, etc)."--]] 
L["HuD_Vertical"] = "HuD: verticale"
--[[Translation missing --]]
--[[ L["HuD_VerticalDesc"] = "Adjust the vertical position of the entire HuD."--]] 
--[[Translation missing --]]
--[[ L["HuD_Width"] = "Width"--]] 
--[[Translation missing --]]
--[[ L["Infobar"] = "Infobar"--]] 
--[[Translation missing --]]
--[[ L["Infobar_AllBlocks"] = "All Blocks"--]] 
L["Infobar_BackgroundOpacity"] = "Opacità dello sfondo"
L["Infobar_BackgroundOpacityDesc"] = "Quanto è opaco lo sfondo della Infobar."
--[[Translation missing --]]
--[[ L["Infobar_BlockGap"] = "Block Gap"--]] 
--[[Translation missing --]]
--[[ L["Infobar_BlockGapDesc"] = "The amount of space between each block."--]] 
L["Infobar_BlockLocked"] = "\"Show label\" e \"Show icon\" sono in grigio per un blocco disattivato."
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_Lock"] = "Blocca la Infobar"
L["Infobar_LockDesc"] = "Togli la spunta per spostare i blocchi della Infobar con il mouse. Non viene salvato: dopo un ricaricamento è di nuovo bloccata."
L["Infobar_NoProgress"] = "I due interruttori delle barre di stato sono in grigio finché il blocco del progresso qui sotto è disattivato."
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
L["Install_WizardMayReset"] = "|cffffcc00⚠|r La procedura di installazione può ripristinare questa impostazione alla prima configurazione o a un aggiornamento."
--[[Translation missing --]]
--[[ L["Inventory"] = "Inventory"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilter"] = "Create a new filter bag"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilterDesc"] = "New filter bags cannot share a name with an existing one. They are not case sensitive."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Duplicate"] = "A filter with this name already exists."--]] 
L["Inventory_FilterLocked"] = "La posizione di un filtro e i pulsanti per spostarlo su e giù sono in grigio finché quel filtro è disattivato."
--[[Translation missing --]]
--[[ L["Inventory_MaxHeight"] = "Max Height"--]] 
--[[Translation missing --]]
--[[ L["Inventory_MaxHeightDesc"] = "The height at which Inventory will create a new column, as a percentage of screen height."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Restack"] = "Re-stack Items"--]] 
--[[Translation missing --]]
--[[ L["Inventory_SellJunk"] = "Auto Sell Junk"--]] 
L["Inventory_SellJunkDesc"] = "Vende il contenuto della borsa delle cianfrusaglie quando parli con un mercante."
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
L["Layout_LinkDesc"] = "Mantiene uguali posto e dimensione dell'HuD nei layout DPS/Tank e Healing: \"HuD: verticale\" e \"HuD: orizzontale\", \"Barre superiori: verticale\" delle barre delle azioni, \"Anchor Width\" dei riquadri unità, la posizione dei riquadri boss e la dimensione dell'HuD. Attivandolo si copiano tutte le posizioni salvate dal layout attuale all'altro. Tutto il resto rimane separato per layout.\n\n|cffffcc00Per tutto l'account:|r questa impostazione vale per ogni personaggio, perché tutti condividono i due profili di layout in cui scrive. |cff808080/realui resetchar|r non la cancella."
L["Minimap_GathererMissing"] = "\"Gatherer toggle\" è in grigio perché l'addon Gatherer non è installato."
L["Minimap_HideAddonBox"] = "Nascondi il riquadro degli addon"
L["Minimap_HideAddonBoxDesc"] = "Nasconde il riquadro degli addon della minimappa finché il blocco degli addon della Infobar è attivo. Togli la spunta per vederli entrambi."
L["Minimap_HideDiel"] = "Nascondi l'indicatore giorno/notte"
L["Minimap_HideDielDesc"] = "Nasconde l'indicatore giorno/notte della minimappa finché l'orologio della Infobar lo mostra come icona. Togli la spunta per vederli entrambi."
L["MirrorBar_EnabledDesc"] = "Sostituisce le barre di respiro, affaticamento e Finta Morte di Blizzard con quelle di RealUI. Dopo averlo disattivato, le barre di Blizzard tornano solo ricaricando l'interfaccia."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "Regola la dimensione degli avvisi degli incantesimi intorno al tuo personaggio."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Pages_AroundCharacter"] = "Intorno al tuo personaggio"
L["Pages_Auras"] = "Aure"
L["Pages_AurasOff"] = "I riquadri di benefici e penalità di Blizzard, in alto a destra, mostrano i tuoi. I riquadri di bersaglio, focus, bersaglio del bersaglio, boss e arena non mostrano aure."
L["Pages_BuildError"] = "Impossibile creare questa pagina a causa di un errore in %s."
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "Barre dei nomi"
L["Pages_NotInstalled"] = "%s non è installato."
L["Pages_Off"] = "%s è disattivato. Attivalo nella pagina \"Components\" o nell'elenco degli addon e ricarica."
L["Pages_RealUI"] = "RealUI stesso"
L["Pages_RestOfScreen"] = "Il resto dello schermo"
L["Pages_StandingDown"] = "%s si fa da parte perché un altro addon svolge il suo compito. Disattiva quell'addon nell'elenco degli addon e ricarica per usarlo."
L["Pages_Tracker"] = "Tracciamento obiettivi"
--[[Translation missing --]]
--[[ L["Patch_DoApply"] = "A patch has been applied, the UI must be reloaded for the changes to take affect."--]] 
--[[Translation missing --]]
--[[ L["Patch_MiniPatch"] = "RealUI Mini Patch"--]] 
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_NothingToDelete"] = "\"Delete Profile\" è in grigio perché non c'è alcun profilo da eliminare: RealUI, RealUI-Healing e i profili in uso restano sempre."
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
L["Scope_Account"] = "tutti i personaggi di questo account, in entrambi i layout."
L["Scope_Appearance"] = "il profilo Skins in uso. Tutti i personaggi ne condividono uno, a meno che tu non lo colleghi al layout nella pagina \"Profiles\". Le impostazioni salvate altrove lo dicono."
L["Scope_Character"] = "questo personaggio."
L["Scope_Class"] = "tutti i tuoi personaggi di questa classe, in entrambi i layout. \"Enabled\" viene salvato solo per il layout %s."
L["Scope_ControlAccount"] = "Salvato per tutti i personaggi."
L["Scope_ControlCharacter"] = "Salvato solo per questo personaggio."
L["Scope_ControlMinimap"] = "Salvato come indica \"Position Scope\", qui sopra."
L["Scope_ControlPerLayout"] = "Salvato per layout."
L["Scope_Extras"] = "il layout %s, per ogni personaggio che lo usa. L'altro layout conserva i propri. Gli interruttori indicati come \"Account-wide\" sono salvati per tutti i personaggi."
L["Scope_Frames"] = "Frame Mover: il layout %s, per ogni personaggio che lo usa. Modalità Modifica: questo personaggio. Draggable Frames: tutti i personaggi."
L["Scope_HuD"] = "il layout %s, per ogni personaggio che lo usa. L'altro layout conserva i propri. Il layout e i due layout della modalità Modifica sono salvati per questo personaggio, \"Link Layouts\" per tutti i personaggi."
L["Scope_Inventory"] = "tutti i personaggi di questo account, in entrambi i layout. Il punto in cui trascini le borse è salvato per questo personaggio."
L["Scope_Layout"] = "il layout %s, per ogni personaggio che lo usa. L'altro layout conserva i propri."
L["Scope_LayoutMixed"] = "il layout %s, per ogni personaggio che lo usa. L'altro layout conserva i propri. Le impostazioni salvate altrove lo dicono."
L["Scope_Minimap"] = "il layout %s, per ogni personaggio che lo usa. L'altro layout conserva i propri. Il posto della minimappa è salvato a parte: vedi la scheda \"Position\"."
L["Scope_Overview"] = "qui niente. Ogni altra pagina inizia con una riga come questa; il significato delle parole è spiegato più in basso."
L["Scope_Profiles"] = "i profili sono condivisi da tutti i personaggi. Il profilo usato da ogni specializzazione e gli interruttori di collegamento sono salvati per questo personaggio."
L["Scope_SavedFor"] = "|cffffcc00Salvato per:|r %s"
L["Scope_Systems"] = "interruttori dei moduli e monitor delle prestazioni: il layout %s, per ogni personaggio che lo usa. GC Mode: con il profilo Skins, per tutti i personaggi a meno che non sia collegato al layout."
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
L["Systems_ModuleActionBars"] = "Layout delle barre delle azioni"
L["Systems_ModuleCooldownCount"] = "Conteggio dei recuperi"
L["Systems_ModuleEventNotifier"] = "Avvisi degli eventi"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleLoot"] = "Finestre del bottino"
L["Systems_ModuleSpellAlerts"] = "Avvisi degli incantesimi"
L["Systems_ModuleWorldMarker"] = "Pulsanti dei segnali a terra"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorOff"] = "\"Side\" e gli scostamenti sono in grigio finché \"Anchor to Cursor\" è disattivato."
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
L["UnitFrames_AltBarStyle"] = "Stile barra alternativo"
L["UnitFrames_AltBarStyleDesc"] = "Usa un primo piano scuro che si restringe e rivela una barra di sfondo colorata. Se disattivato, le barre usano il normale riempimento a tinta unita."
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
L["UnitFrames_AurasElsewhere"] = "Benefici e penalità di questo riquadro si impostano nella pagina \"Aure\"."
L["UnitFrames_BackgroundColor"] = "Colore dello sfondo"
L["UnitFrames_BackgroundOpacity"] = "Opacità dello sfondo"
L["UnitFrames_BarStyle"] = "Stile barra"
L["UnitFrames_BossAltPowerOnly"] = "Barra del potere solo con potere alternativo"
L["UnitFrames_BossAltPowerOnlyDesc"] = "Nasconde la barra del potere del boss a meno che l'incontro non usi un potere alternativo. Se disattivato, il mana del boss resta visibile negli scontri con prosciugamenti o interruzioni."
L["UnitFrames_BossArenaHorizontal"] = "Boss e arena: orizzontale"
L["UnitFrames_BossArenaVertical"] = "Boss e arena: verticale"
L["UnitFrames_BossCastBars"] = "Mostra le barre di cast"
L["UnitFrames_BossCastBarsDesc"] = "Una barra di cast sotto ogni riquadro boss. Tinta di rosso scuro finché il lancio non può essere interrotto."
L["UnitFrames_BossHighlight"] = "Evidenzia il bersaglio attuale"
L["UnitFrames_BossHighlightDesc"] = "Un bordo intorno al riquadro del boss che hai come bersaglio."
L["UnitFrames_BossNearTarget"] = "I due cursori sono in grigio perché i riquadri stanno accanto a quello del tuo bersaglio. Funzionano con \"Screen edge\"."
L["UnitFrames_BossNothingDragged"] = "\"Reset position\" è in grigio perché non hai trascinato questi riquadri."
L["UnitFrames_BossUseDefaultDesc"] = "Cancella la scelta fatta qui sopra in questo profilo, così i riquadri di boss e arena seguono l'impostazione predefinita dell'account. In grigio finché qui non è scelto nulla."
--[[Translation missing --]]
--[[ L["UnitFrames_BuffCount"] = "Buff Count"--]] 
L["UnitFrames_CellHeight"] = "Altezza della cella"
L["UnitFrames_CellWidth"] = "Larghezza della cella"
L["UnitFrames_ClassColorBackground"] = "Colore di classe sullo sfondo"
L["UnitFrames_ClassColorForeground"] = "Colore di classe in primo piano"
--[[Translation missing --]]
--[[ L["UnitFrames_DebuffCount"] = "Debuff Count"--]] 
L["UnitFrames_DebuffType"] = "Colore del tipo di penalità"
L["UnitFrames_DebuffTypeDesc"] = "Un quadratino nell'angolo in alto a sinistra, colorato in base al tipo di penalità (magia, maledizione, malattia, veleno), per ogni penalità di quei tipi, non solo quelle che puoi dissipare."
L["UnitFrames_DispelIcon"] = "Icona della penalità dissipabile"
L["UnitFrames_ForegroundColor"] = "Colore del primo piano"
L["UnitFrames_ForegroundOpacity"] = "Opacità del primo piano"
L["UnitFrames_FrameSize"] = "Dimensione del riquadro"
--[[Translation missing --]]
--[[ L["UnitFrames_Gap"] = "Gap"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_GapDesc"] = "Vertical distance between each unit."--]] 
L["UnitFrames_Grid2"] = "Grid2 gestisce i riquadri di gruppo. I riquadri di incursione e gruppo di RealUI sono inattivi finché è attivo, quindi le loro impostazioni sono in grigio."
L["UnitFrames_GroupNothingDragged"] = "\"Reset position\" è in grigio perché non hai trascinato questi riquadri in questo layout."
L["UnitFrames_GroupPositionDesc"] = "Con le barre delle azioni: i riquadri di incursione e gruppo stanno centrati tra le barre delle azioni, le seguono quando si muovono e crescono su entrambi i lati con l'incursione. Lato sinistro: sul bordo sinistro dello schermo. Vale per il layout attuale. Una posizione trascinata a mano prevale su questa scelta finché non la ripristini."
L["UnitFrames_GroupsEnabledDesc"] = "Mostra i riquadri di gruppo e incursione di RealUI."
L["UnitFrames_GroupSharedNote"] = "I riquadri di gruppo e incursione condividono queste impostazioni delle celle. Ognuno ha la propria ancora: spunta \"Anteprima dei riquadri\" sulla barra di /realui per trascinarli. Ogni layout conserva le proprie posizioni."
L["UnitFrames_GroupsOff"] = "I controlli della posizione sono in grigio finché \"Enabled\", qui sotto, è disattivato: non ci sono riquadri di incursione o gruppo da posizionare."
L["UnitFrames_GroupUseDefaultDesc"] = "Cancella la scelta fatta qui sopra nel layout attuale, così i riquadri di incursione e gruppo seguono l'impostazione predefinita dell'account. In grigio finché qui non è scelto nulla."
L["UnitFrames_HealthBarColors"] = "Colori delle barre della salute (giocatore, bersaglio e boss)"
L["UnitFrames_HealthPrediction"] = "Previsione della salute"
L["UnitFrames_HealthPredictionDesc"] = "Mostra le cure in arrivo, gli assorbimenti di danno e quelli di cure sulle barre della salute."
L["UnitFrames_HealthTextColor"] = "Colore del testo della salute"
L["UnitFrames_HealthTextColorReset"] = "Ripristina il colore del testo della salute"
L["UnitFrames_HoTsOnly"] = "Solo HoT e scudi"
L["UnitFrames_HoTsOnlyDesc"] = "Limita le icone a sinistra a un elenco scelto di cure nel tempo e scudi, invece di tutti i tuoi benefici."
--[[Translation missing --]]
--[[ L["UnitFrames_ModifierKey"] = "Modifier Key"--]] 
L["UnitFrames_MyBuffsCount"] = "Miei benefici mostrati"
L["UnitFrames_MyBuffsCountDesc"] = "Il numero massimo di tuoi benefici mostrati da una cella."
L["UnitFrames_MyBuffsIcon"] = "Icona dei miei benefici"
L["UnitFrames_NameTextColor"] = "Colore del testo del nome"
L["UnitFrames_NameTextColorReset"] = "Ripristina il colore del testo del nome"
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAuras"] = "Show NPC Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAurasDesc"] = "Show Buffs/Debuffs cast by NPCs."--]] 
L["UnitFrames_OutOfRangeOpacity"] = "Opacità fuori portata"
L["UnitFrames_OutOfRangeOpacityDesc"] = "Quanto è opaca la cella di un giocatore fuori dalla tua portata."
L["UnitFrames_PartyRow"] = "Riquadri di gruppo in fila"
L["UnitFrames_PartyRowDesc"] = "Dispone i riquadri di gruppo in fila invece che in colonna, in entrambi i layout (e nel profilo personalizzato in uso, se c'è)."
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAuras"] = "Show Player Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAurasDesc"] = "Show Buffs/Debuffs cast by you."--]] 
L["UnitFrames_PowerTextColor"] = "Colore del testo del potere"
L["UnitFrames_PowerTextColorReset"] = "Ripristina il colore del testo del potere"
L["UnitFrames_ReverseFillDesc"] = "Inverte la direzione di riempimento delle barre di questo riquadro."
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocus"] = "Click to set Focus"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocusDesc"] = "Set focus by click+modifier on a Unit Frame."--]] 
L["UnitFrames_Spacing"] = "Spaziatura"
L["UnitFrames_StatusTextOutline"] = "Contorno del testo di stato"
L["UnitFrames_StatusTextOutline_Outline"] = "Contorno"
L["UnitFrames_StatusTextOutline_Shadow"] = "Ombra"
L["UnitFrames_StatusTextOutline_Thick"] = "Contorno spesso"
L["UnitFrames_StatusTextOutlineDesc"] = "Scegli il contorno del testo di salute e potere."
L["UnitFrames_TextColors"] = "Colori del testo"
--[[Translation missing --]]
--[[ L["UnitFrames_Units"] = "Units"--]] 
L["Version"] = "Versione"
--[[Translation missing --]]
--[[ L["WorldMarker"] = "World Marker"--]] 
--[[Translation missing --]]
--[[ L["WorldMarker_Show"] = "Show the World Marker in..."--]] 
--[[Translation missing --]]
--[[ L["WorldMarkerDesc"] = "Quick access to World Markers"--]] 
-- cf-localization end
end
