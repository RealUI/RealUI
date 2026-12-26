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
L["AltPowerBar"] = "Barra potere alternativo"
L["AltPowerBar_Desc"] = "Sostituisce la barra del potere alternativo di Blizzard."
L["Appearance_AddonMissing"] = "Un aspetto è in grigio quando il suo addon non è installato."
L["Appearance_ButtonColor"] = "Colore dei pulsanti"
L["Appearance_ButtonColorDesc"] = "Finché resta predefinito, il colore dei pulsanti segue la modalità colore. Una volta cambiato, resta lo stesso in ogni modalità finché non lo ripristini."
L["Appearance_ButtonColorResetDesc"] = "Lascia di nuovo decidere il colore dei pulsanti alla modalità colore."
L["Appearance_ButtonGradient"] = "Sfumatura dei pulsanti"
L["Appearance_ButtonGradientDesc"] = "Usa una sfumatura sui pulsanti"
L["Appearance_ClassColorHealth"] = "Salute con colore di classe"
L["Appearance_ClassColorNames"] = "Nome con colore di classe"
L["Appearance_ColorMode"] = "Modalità colore"
L["Appearance_ColorModeDesc"] = "La tavolozza di tutte le finestre con l'aspetto di RealUI. HDR rende più profondi i neri e più luminosi i bordi e i colori di classe. Le tre modalità per daltonici spostano i colori di evidenziazione perché restino distinguibili con deuteranopia, protanopia e tritanopia.\n\nAnche la casella HDR in \"Configurazione schermo\" la imposta."
L["Appearance_ColorModeHDR"] = "Modalità colore: HDR"
L["Appearance_ColorUnchanged"] = "Il ripristino è in grigio per un colore che non hai cambiato: segue già la modalità colore."
L["Appearance_ConfigBar"] = "la barra aperta da /realui"
L["Appearance_FontScale"] = "Scala dei caratteri"
L["Appearance_FontScaleDesc"] = "Moltiplicatore applicato alla dimensione dei caratteri della chat e dei tooltip.\n\nNon dipende dalla scala dell'interfaccia e si può regolare dopo aver scelto una configurazione dello schermo."
L["Appearance_FrameColor"] = "Colore dei bordi"
L["Appearance_FrameColorDesc"] = "Colore e opacità dello sfondo dei riquadri di RealUI. Il canale alfa regola qui l'opacità dello sfondo.\n\nFinché resta predefinito, il colore segue la modalità colore. Una volta cambiato, resta lo stesso in ogni modalità finché non lo ripristini."
L["Appearance_FrameColorResetDesc"] = "Lascia di nuovo decidere il colore dei riquadri alla modalità colore."
L["Appearance_HeroTalents"] = "Sposta i talenti eroici"
L["Appearance_HeroTalentsBalanced"] = "Bilanciata (50, -4)"
L["Appearance_HeroTalentsCenter"] = "Al centro (0, 0)"
L["Appearance_HeroTalentsCompact"] = "Compatta (38, -18)"
L["Appearance_HeroTalentsDesc"] = "Usa una posizione alternativa per i talenti eroici nella finestra dei talenti.\n\n|cff888888Se disattivato, resta la posizione predefinita di Blizzard.|r"
L["Appearance_HeroTalentsLeft"] = "Spostata a sinistra (30, -4)"
L["Appearance_HeroTalentsLowered"] = "Abbassata (50, -28)"
L["Appearance_HeroTalentsPreset"] = "Ancoraggio dei talenti eroici"
L["Appearance_HeroTalentsPresetDesc"] = "Scegli una posizione predefinita per il riquadro dei talenti eroici."
L["Appearance_HeroTalentsTop"] = "In alto al centro (0, -4)"
L["Appearance_Highlight"] = "Evidenziazione personalizzata"
L["Appearance_HighlightColor"] = "Colore di evidenziazione"
L["Appearance_HighlightColorDesc"] = "Colore di evidenziazione personalizzato.\n\n|cff888888Disattivato finché \"Evidenziazione personalizzata\" non è attiva.|r"
L["Appearance_HighlightDesc"] = "Usa un colore di evidenziazione personalizzato"
L["Appearance_HighRes"] = "Alta risoluzione"
L["Appearance_HighResConfirm"] = "\"Alta risoluzione\" raddoppia la scala dell'interfaccia da %.2f a %.2f e rende tutto grande circa il doppio. È pensata per avere pixel perfetti su uno schermo 4K (le configurazioni 4K). Per l'aspetto di un 1440p su uno schermo 4K, usa la configurazione \"Desktop 1440p\" con \"Alta risoluzione\" disattivata.\n\nAttivarla comunque?"
L["Appearance_HighResDesc"] = "Questo raddoppierà la scala corrente della UI per semplificare la visualizzazione degli elementi dell'interfaccia. \\n\\nNote: E' consigliabile solo quando si utilizza un display con una risoluzione verticale di 1440 px o superiore."
L["Appearance_HighResPresetNote"] = "|cffffcc00Nota:|r scegliere una configurazione in \"Configurazione schermo\" imposta anche questo."
L["Appearance_ModScale"] = "Scala della Infobar e della barra di configurazione"
L["Appearance_ModScaleDesc"] = "La dimensione di queste due, oltre alla scala dell'interfaccia. Non cambia nient'altro.\n\n%s"
L["Appearance_Pixel"] = "Pixel perfetto"
L["Appearance_PixelDesc"] = "Imposta la scala dell'interfaccia utente in modo che un pixel di gioco corrisponda ai pixel dello schermo fisico."
L["Appearance_PixelLocksScale"] = "\"Scala UI personalizzata\" è in grigio finché \"Pixel perfetto\" è attivo, perché la scala viene allora calcolata dal tuo schermo."
L["Appearance_PixelNote"] = "|cffffcc00Nota:|r quando è attivo, \"Scala UI personalizzata\" è bloccata e il suo valore viene calcolato automaticamente."
L["Appearance_ScaleHelp"] = "Come funzionano insieme le impostazioni della scala:"
L["Appearance_ScaleHelp1"] = "1. |cff00ff00Configurazione schermo|r — Scegliendo lì una configurazione si impostano tutte e quattro le voci qui sotto. Poi puoi cambiarle qui."
L["Appearance_ScaleHelp2"] = "2. |cff00ff00%s|r — Calcola la scala in base al tuo schermo e blocca \"%s\"."
L["Appearance_ScaleHelp3"] = "3. |cff00ff00%s|r — Un valore scelto da te, usato quando \"%s\" è disattivato."
L["Appearance_ScaleHelp4"] = "4. |cff00ff00%s|r — Raddoppia la scala del punto 2 o 3."
L["Appearance_ScaleHelp5"] = "5. |cff00ff00%s|r — Cambia la scala solo di queste due, in aggiunta al resto."
L["Appearance_SkinFeatures"] = "Aspetto per elemento"
L["Appearance_SkinFeaturesDesc"] = "Attiva o disattiva l'aspetto di RealUI per i singoli elementi dell'interfaccia."
L["Appearance_SkinNotInstalled"] = "%s non è installato. Installa l'addon per attivare questo aspetto."
L["Appearance_Skins"] = "Skins"
L["Appearance_SkinStyle"] = "Stile dell'aspetto"
L["Appearance_SkinStyleDesc"] = "Regola lo stile degli elementi dell'interfaccia con l'aspetto di RealUI."
L["Appearance_SkinTracker"] = "Aspetto del tracciamento obiettivi"
L["Appearance_SkinTrackerDesc"] = "Applica l'aspetto di RealUI al riquadro di obiettivi e missioni.\n\n|cff888888Se disattivato, torna l'aspetto predefinito di Blizzard.|r"
L["Appearance_StripeOpacity"] = "Opacità delle banda"
L["Appearance_TalentArt"] = "Sfondo artistico dei talenti"
L["Appearance_TalentArtDesc"] = "Mostra dietro l'albero dei talenti l'illustrazione di Blizzard per la tua classe.\n\n|cff888888Se disattivato, l'illustrazione è nascosta e si vede uno sfondo scuro uniforme.|r"
L["Appearance_UIScale"] = "Scala UI personalizzata"
L["Appearance_UIScaleDesc"] = [=[
Imposta una scala dell'interfaccia utente personalizzata (%.2f - %.2f). Nota: gli elementi della UI potrebbero perdere la loro nitidezza.]=]
L["Appearance_UIScaleNote"] = "|cffffcc00Nota:|r questo valore non conta quando \"Pixel perfetto\" è attivo (la scala viene calcolata automaticamente). Anche scegliere una configurazione in \"Configurazione schermo\" lo imposta."
L["Appearance_UIScaleNumber"] = "Il valore deve essere un numero"
L["Appearance_UIScaleRange"] = "Il valore deve essere compreso tra %.2f e %.2f"
L["Appearance_WorldMapSkin"] = "Applica l'aspetto alla mappa del mondo"
L["Appearance_WorldMapSkinDesc"] = "Disegna la mappa del mondo nello stile di RealUI. Toglilo se vedi errori causati dai segnaposto della mappa (\"azione bloccata\", SetPassThroughButtons): la mappa di Blizzard non li ha. Le coordinate si vedono in entrambi i casi."
L["Auras_AfterCombat"] = "|cff30d0ffRealUI Auras|r: la modifica avrà effetto alla fine del combattimento."
L["Auras_AllRows"] = "Tutte le righe"
L["Auras_AnchorBottomLeft"] = "Sotto, da sinistra"
L["Auras_AnchorBottomRight"] = "Sotto, da destra"
L["Auras_AnchorColumnDesc"] = "Dove la riga è agganciata al riquadro. Lato interno: verso il riquadro del bersaglio quando i riquadri gli stanno accanto, verso il centro dello schermo quando sono al bordo dello schermo. Lato esterno: l'altro lato, solo accanto al bersaglio; al bordo dello schermo la riga va sul lato interno, accanto all'altra."
L["Auras_AnchorDesc"] = "Dove la riga è agganciata al riquadro."
L["Auras_AnchorLeft"] = "A sinistra, al centro"
L["Auras_AnchorLeftBottom"] = "A sinistra, in basso"
L["Auras_AnchorLeftTop"] = "A sinistra, in alto"
L["Auras_AnchorRight"] = "A destra, al centro"
L["Auras_AnchorRightBottom"] = "A destra, in basso"
L["Auras_AnchorRightTop"] = "A destra, in alto"
L["Auras_AnchorSideInner"] = "Accanto al riquadro, lato interno"
L["Auras_AnchorSideOuter"] = "Accanto al riquadro, lato esterno"
L["Auras_AnchorTopLeft"] = "Sopra, da sinistra"
L["Auras_AnchorTopRight"] = "Sopra, da destra"
L["Auras_Arrangement"] = "Disposizione delle righe"
L["Auras_ArrangementBuffsFirst"] = "Benefici più vicini al riquadro, penalità sopra"
L["Auras_ArrangementBuffsFirstDesc"] = "La riga dei benefici sta sul bordo superiore del riquadro; quella delle penalità le sta sopra e sale di una linea a ogni linea di benefici."
L["Auras_ArrangementCustom"] = "Personalizzata (impostata nelle righe qui sotto)"
L["Auras_ArrangementDesc"] = "Come stanno sopra il riquadro la riga delle penalità e quella dei benefici. Una sopra l'altra, la riga più in alto sale di una linea per ogni linea riempita da quella più in basso. Affiancate, entrambe partono dal bordo superiore del riquadro e vanno a capo alla sua larghezza, quindi con più di 7 icone in tutto (8 in Healing) si sovrappongono. Vale solo per questo layout. Scegliendone una si impostano \"Ancoraggio\", \"Crescita orizzontale\" e \"Crescita verticale\" delle due righe qui sotto; cambiandoli lì cambia anche questa."
L["Auras_ArrangementSideBySide"] = "Affiancate: penalità da sinistra, benefici da destra"
L["Auras_ArrangementSideBySideDesc"] = "Entrambe le righe partono dal bordo superiore del riquadro, le penalità da sinistra e i benefici da destra, e vanno a capo alla sua larghezza. Con più di 7 icone in tutto (8 in Healing) si sovrappongono."
L["Auras_ArrangementStacked"] = "Penalità più vicine al riquadro, benefici sopra"
L["Auras_ArrangementStackedDesc"] = "La riga delle penalità sta sul bordo superiore del riquadro; quella dei benefici le sta sopra e sale di una linea a ogni linea di penalità."
L["Auras_BuffCountdown"] = "Timer sulle icone dei benefici"
L["Auras_BuffCountdownDesc"] = "Mostra i numeri del conto alla rovescia sul tracciamento dei benefici (BuffIconCooldownViewer). Blizzard di norma non li mostra."
L["Auras_Buffs"] = "Benefici"
L["Auras_CooldownManager"] = "Gestione dei recuperi"
L["Auras_CooldownManagerMissing"] = "Il pulsante è in grigio perché la Gestione dei recuperi di Blizzard non è disponibile per questo personaggio."
L["Auras_CornerPlacement"] = "I tuoi benefici e le tue penalità sono mostrati dai riquadri di Blizzard in alto a destra. Queste righe vengono disegnate solo con \"Sopra il riquadro del giocatore\" (Aure, scheda \"Tutte le righe\")."
L["Auras_Count"] = "Numero di icone"
L["Auras_CountDesc"] = "0 non ne mostra nessuna, come faceva il cursore dell'HuD; l'interruttore di attivazione spegne la riga."
L["Auras_Debuffs"] = "Penalità"
L["Auras_Distance"] = "Distanza dal riquadro"
L["Auras_DistanceBuffsDesc"] = "Dal riquadro. Finché la riga dei benefici è attiva e ha lo stesso ancoraggio, questa riga è invece agganciata a quella, a %s di distanza."
L["Auras_DistanceBuffsSideDesc"] = "Dal riquadro. Finché la riga dei benefici è attiva e sullo stesso lato del riquadro (al bordo dello schermo entrambi gli ancoraggi \"Accanto al riquadro\" sono sul lato interno), questa riga è invece agganciata a quella, a %s di distanza."
L["Auras_DistanceDebuffsDesc"] = "Dal riquadro. Finché la riga delle penalità è attiva e ha lo stesso ancoraggio, questa riga è invece agganciata a quella, a %s di distanza."
L["Auras_DistanceDebuffsSideDesc"] = "Dal riquadro. Finché la riga delle penalità è attiva e sullo stesso lato del riquadro (al bordo dello schermo entrambi gli ancoraggi \"Accanto al riquadro\" sono sul lato interno), questa riga è invece agganciata a quella, a %s di distanza."
L["Auras_DistanceDesc"] = "Dal bordo del riquadro."
L["Auras_EnableColumnDesc"] = "Mostra questa riga, una su ciascuno dei cinque riquadri."
L["Auras_EnableDesc"] = "Mostra questa riga."
L["Auras_Filter"] = "Mostra"
L["Auras_FilterAll"] = "Tutto"
L["Auras_FilterBuffsDesc"] = "Quali benefici compaiono."
L["Auras_FilterClassImportant"] = "Mie, importanti per la mia classe"
L["Auras_FilterCrowdControl"] = "Effetti di controllo"
L["Auras_FilterDebuffsDesc"] = "Quali penalità compaiono."
L["Auras_FilterDesc"] = "\"Mie, importanti per la mia classe\" tiene gli incantesimi che Blizzard ritiene degni di nota per la tua classe e scarta le attivazioni minori."
L["Auras_FilterDispellable"] = "Dissipabili"
L["Auras_FilterImportant"] = "Importanti"
L["Auras_FilterMine"] = "Lanciate da me"
L["Auras_FilterNotMine"] = "Non lanciate da me"
L["Auras_GreyOthers"] = "In grigio le aure non lanciate da me"
L["Auras_GreyOthersDesc"] = "Prima le tue, poi quelle di tutti gli altri in grigio. Non fa nulla quando \"Mostra\" sceglie già le tue o quelle degli altri giocatori."
L["Auras_GreyOthersLocked"] = "Questa opzione è in grigio: \"Mostra\" sceglie già le tue aure o quelle degli altri giocatori."
L["Auras_GrowthX"] = "Crescita orizzontale"
L["Auras_GrowthXDesc"] = "\"Accanto al riquadro\" cresce sempre allontanandosi dal riquadro."
L["Auras_GrowthXLocked"] = "\"Crescita orizzontale\" è in grigio: una riga accanto al riquadro cresce sempre allontanandosi da esso."
L["Auras_GrowthY"] = "Crescita verticale"
L["Auras_GrowthYDesc"] = "Dove va la seconda linea di icone, sopra o sotto la prima."
L["Auras_Hide"] = "Nascondi un incantesimo"
L["Auras_HideBuffDesc"] = "Scrivi l'ID di un incantesimo e premi Invio (o incolla il link di un incantesimo): quel beneficio non compare più in questa riga."
L["Auras_HideDebuffDesc"] = "Scrivi l'ID di un incantesimo e premi Invio (o incolla il link di un incantesimo): quella penalità non compare più in questa riga."
L["Auras_HideDesc"] = "Le altre righe non cambiano. Blizzard lascia che un addon nasconda un incantesimo solo dove può riconoscerlo: i benefici tuoi e dei giocatori amici, le penalità sui nemici e alcuni incantesimi che considera mai segreti (Spossatezza, Sazietà). Non un beneficio su una creatura nemica o un boss, e nemmeno la maggior parte delle penalità che hai addosso: lì l'incantesimo si vede ancora."
L["Auras_HideList"] = "Incantesimi nascosti: %s."
L["Auras_HideListEmpty"] = "Incantesimi nascosti: nessuno, quindi non c'è nulla da mostrare di nuovo."
L["Auras_HideNoSpell"] = "non esiste un incantesimo con l'ID %d"
L["Auras_HideNoText"] = "scrivi l'ID di un incantesimo, un numero"
L["Auras_HideNotSpellID"] = "\"%s\" non è l'ID di un incantesimo: scrivi il numero, per esempio 57723"
L["Auras_HideSpellID"] = "Incantesimo %d"
L["Auras_HideSpellUnknown"] = "incantesimo sconosciuto"
L["Auras_HideTracked"] = "Escludi i benefici già nella Gestione dei recuperi"
L["Auras_HideTrackedDesc"] = "La riga dei tuoi benefici sopra il riquadro del giocatore salta i benefici seguiti dalla tua Gestione dei recuperi (Benefici tracciati e Barre tracciate), così ciascuno compare in un posto solo. Finché vale, la riga mostra prima i tuoi benefici, poi quelli degli altri giocatori, e può contenere fino al doppio del suo \"Numero di icone\". L'elenco segue la tua specializzazione e ciò che scegli nelle impostazioni della Gestione dei recuperi, una volta chiusa quella finestra, e si aggiorna fuori dal combattimento. Non fa nulla quando la Gestione dei recuperi è disattivata, quando i benefici stanno nell'angolo (i riquadri di Blizzard li mostrano tutti) o quando RealUI non può leggere il layout della tua Gestione dei recuperi. I benefici di un visualizzatore che nella modalità Modifica non è impostato su \"Sempre visibile\" restano nella riga. Vale per tutti i personaggi."
L["Auras_HideUndo"] = "Mostra di nuovo"
L["Auras_HideUndoDesc"] = "Scegli un incantesimo nascosto per mostrarlo di nuovo in questa riga."
L["Auras_IconSize"] = "Dimensione delle icone"
L["Auras_IconSizeDesc"] = "Cambiare la dimensione ricostruisce la riga. Non serve ricaricare."
L["Auras_LayoutNote"] = "Impostazioni del layout %s. L'altro layout conserva le proprie."
L["Auras_MaxDuration"] = "Nascondi se durano più di"
L["Auras_MaxDurationDesc"] = "Secondi. 0 mostra tutto. Qualsiasi altro valore nasconde anche le aure permanenti."
L["Auras_NoArrangement"] = "Questa unità non ha una disposizione delle righe."
L["Auras_NoRows"] = "In grigio perché RealUI non disegna righe di aure: i riquadri unità dell'HuD sono disattivati (pagina \"Riquadri unità\")."
L["Auras_NotEnabled"] = "RealUI_Auras non è attivo. Attivalo nell'elenco degli addon e ricarica."
L["Auras_NotLoaded"] = "RealUI_Auras non è caricato o non è attivo."
L["Auras_Offset"] = "Scostamento lungo il bordo"
L["Auras_OffsetDesc"] = "Verso destra sopra e sotto il riquadro, verso l'alto accanto a esso."
L["Auras_Placement"] = "I tuoi benefici e le tue penalità"
L["Auras_PlacementAfterCombat"] = "il posto in cui compaiono i tuoi benefici e le tue penalità cambia alla fine del combattimento."
L["Auras_PlacementCorner"] = "Riquadri di Blizzard in alto a destra"
L["Auras_PlacementDesc"] = "Sopra il riquadro del giocatore: RealUI disegna le tue penalità e i tuoi benefici sopra il riquadro del giocatore, e il riquadro di Blizzard di ciascun tipo in alto a destra diventa invisibile finché la sua riga nella scheda del giocatore è attiva (lì le sue icone mostrano ancora un tooltip e rispondono al clic destro). Riquadri di Blizzard: mostrano le tue aure in alto a destra e le due righe della scheda del giocatore non vengono disegnate. Vale per tutti i personaggi, subito; in combattimento, alla fine del combattimento."
L["Auras_PlacementHuD"] = "Sopra il riquadro del giocatore"
L["Auras_Presets"] = "Riapplica i layout dei recuperi (tutte le spec.)"
L["Auras_PresetsAdded"] = "|cff30d0ffRealUI Auras|r: %d layout dei recuperi aggiunti. Si vedono dopo un ricaricamento."
L["Auras_PresetsDesc"] = "Aggiunge il layout della Gestione dei recuperi di RealUI per ogni specializzazione della tua classe in cui manca, lo rende il layout attivo di quella specializzazione e attiva la Gestione dei recuperi. Un layout chiamato \"RealUI - ...\" che c'è ancora resta com'è: per riavere la versione di RealUI, eliminalo prima nella Gestione dei recuperi. Richiede un ricaricamento."
L["Auras_PresetsFailed"] = "[RealUI_Auras] Applicazione dei layout dei recuperi non riuscita:"
L["Auras_PresetsMergeError"] = "|cffff4444[RealUI_Auras]|r Errore nell'aggiunta dei layout dei recuperi per tutte le specializzazioni: %s"
L["Auras_PresetsNothing"] = "|cff30d0ffRealUI Auras|r: ogni specializzazione ha già il suo layout dei recuperi di RealUI."
L["Auras_PresetsPrompt"] = "RealUI ha layout dei recuperi già pronti per la tua specializzazione. Applicarli ora?"
L["Auras_PresetsReload"] = "Layout dei recuperi applicati. Ricaricare ora l'interfaccia per attivarli?"
L["Auras_PresetsReloadLater"] = "Più tardi"
L["Auras_PresetsReloadNow"] = "Ricarica"
L["Auras_PresetsSkip"] = "Salta"
L["Auras_PreviewFromLeft"] = "disegnata piena, da sinistra"
L["Auras_PreviewFromRight"] = "disegnata piena, da destra"
L["Auras_PreviewHung"] = "%s vuota: parte\ndal suo fondo"
L["Auras_PreviewUnder"] = "disegnata piena; %s parte\ndalla cima reale di questa"
L["Auras_Private"] = "Aure private"
L["Auras_PrivateDesc"] = "Mostra le aure che Blizzard tiene private (meccaniche dei boss) in una riga di sei sotto il riquadro del giocatore. Le disegna Blizzard; RealUI le posiziona soltanto. Vale ovunque compaiano i tuoi benefici e le tue penalità. Vale per tutti i personaggi, subito; in combattimento, alla fine del combattimento."
L["Auras_Reset"] = "Ripristina questa riga"
L["Auras_ResetConfirm"] = "Riportare la riga %s: %s ai valori predefiniti nel layout %s?"
L["Auras_ResetDesc"] = "Riporta ogni impostazione di questo riquadro al valore predefinito, incantesimi nascosti compresi, solo nel layout %s. L'altro layout e le altre righe conservano le proprie."
L["Auras_ResetLocked"] = "Il ripristino è in grigio: questa riga ha già i valori predefiniti in questo layout."
L["Auras_ResetNothing"] = "Questa riga ha già i valori predefiniti in questo layout."
L["Auras_RowsNotDrawn"] = "Ora sono i riquadri di benefici e penalità di Blizzard in alto a destra a mostrare le tue aure. Queste righe vengono disegnate solo quando \"I tuoi benefici e le tue penalità\" (scheda \"Tutte le righe\") è impostato su \"Sopra il riquadro del giocatore\"."
L["Auras_Sort"] = "Ordina per"
L["Auras_SortDesc"] = "\"Tempo rimanente\": prima l'aura più vicina alla fine, per ultime quelle senza durata.\n\nPrima le mie: le tue aure prima di quelle di tutti gli altri, poi l'ordine indicato."
L["Auras_SortMineName"] = "Prima le mie, poi per nome"
L["Auras_SortMineTime"] = "Prima le mie, poi per tempo rimanente"
L["Auras_SortReverse"] = "Ordine inverso"
L["Auras_SortReverseDesc"] = "Inverte tutto l'ordine: con \"Prima le mie\" vengono allora prima le aure di tutti gli altri, e quelle senza durata stanno in testa."
L["Auras_SortTime"] = "Tempo rimanente"
L["Auras_SpacingDesc"] = "Lo spazio tra i bordi di due icone."
L["Auras_TargetOfTarget"] = "Bersaglio del bersaglio"
L["Auras_TextClassic"] = "In alto a destra e in basso al centro"
L["Auras_TextCorners"] = "Negli angoli (accumuli in alto a sinistra, timer in basso a destra)"
L["Auras_TextPlacement"] = "Accumuli e timer"
L["Auras_TextPlacementDesc"] = "Dove stanno i numeri sulle icone di ogni riga di aure, in ogni scheda delle unità e in entrambi i layout, e sui timer dei totem. Negli angoli: gli accumuli in alto a sinistra e il timer in basso a destra, entrambi a filo dell'angolo, così si vede di più dell'icona. In alto a destra e in basso al centro: gli accumuli in alto a destra e il timer in basso al centro, come nelle versioni precedenti. Vale per tutti i personaggi, subito; in combattimento, per le righe di aure alla fine del combattimento."
L["Auras_UnitFramesOff"] = "I riquadri unità dell'HuD sono disattivati, quindi RealUI non disegna righe di aure."
L["Auras_WizardDesc"] = "Applica i layout dei recuperi consigliati da RealUI per la tua specializzazione."
L["Auras_WizardFailed"] = "|cffff4444[RealUI_Auras]|r Applicazione dei layout dei recuperi non riuscita: %s"
L["Auras_WizardTitle"] = "Layout dei recuperi"
L["Auras_WrapWidth"] = "Larghezza della linea"
L["Auras_WrapWidthDesc"] = "Oltre questa larghezza le icone iniziano una nuova linea. 0 va a capo alla larghezza del riquadro."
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
L["CastBars_ShowSwingGCD"] = "Segno del recupero globale"
L["CastBars_ShowSwingGCDDesc"] = "Un segno bianco sul timer dei colpi, un tempo di recupero globale prima che il colpo vada a segno. Un'abilità usata prima del segno ha finito il recupero globale quando colpisci. Nessun segno per un colpo più breve del recupero globale. Ha effetto dal colpo successivo."
L["CastBars_ShowSwingWindows"] = "Mostra finestra di Tiro Automatico"
L["CastBars_ShowSwingWindowsDesc"] = "Una zona rossa alla fine del timer degli attacchi a distanza: l'ultimo mezzo secondo prima che parta Tiro Automatico. Resta fermo finché la barra è nella zona, perché muoverti ritarda il tiro. Fuori dalla zona puoi muoverti. Lanciare Tiro Mirato non ritarda Tiro Automatico. Nessuna zona se l'intervallo è di mezzo secondo o meno. Ha effetto dal tiro successivo."
L["Chat_Blizzard"] = "Impostazioni della chat del gioco"
L["Chat_BlizzardNote"] = "RealUI non conserva una copia di queste due. Sono del gioco e cambiano solo quando le cambi tu."
L["Chat_ChannelNames"] = "Nomi dei canali"
L["Chat_ChannelNamesDesc"] = "Come vengono scritti Generale, Commercio e gli altri canali numerati davanti a un messaggio. Una riga già accorciata resta corta. [Gilda], [Gruppo] e [Incursione] restano come nel gioco."
L["Chat_ChannelNamesFull"] = "[2. Commercio - Città]"
L["Chat_ChannelNamesNumber"] = "[2]"
L["Chat_ChannelNamesShort"] = "[2. Commercio]"
L["Chat_ClassColors"] = "Nomi con i colori delle classi"
L["Chat_ClassColorsAlways"] = "In tutta la chat"
L["Chat_ClassColorsDesc"] = "Colora i nomi dei giocatori nella chat in base alla classe."
L["Chat_ClassColorsNever"] = "Mai"
L["Chat_ClassColorsPerType"] = "Come impostato per ogni tipo di chat"
L["Chat_CopyBoxHint"] = "Ctrl+C per copiare, Esc per chiudere"
L["Chat_CopyBoxTitle"] = "Indirizzo web"
L["Chat_FontFaceDesc"] = "|cffffcc00default|r segue il carattere della chat della pagina Aspetto."
L["Chat_FontNote"] = "Solo per le finestre della chat. La dimensione viene dalla configurazione dello schermo e dalla scala dei caratteri, o dal menu di una scheda della chat."
L["Chat_FontOutline"] = "Contorno"
L["Chat_FontOutlineDefault"] = "Predefinito"
L["Chat_WebLinks"] = "Link web"
L["Chat_WebLinksDesc"] = "Fai clic su un indirizzo web nella chat per copiarlo da un piccolo riquadro. RealUI non apre mai un indirizzo. Gli indirizzi nei messaggi che il gioco tiene segreti, come durante uno scontro con un boss, restano testo semplice."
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
L["Components_ActionBarsDesc"] = "Le barre delle azioni di RealUI. Se le disattivi restano le barre predefinite di Blizzard."
L["Components_AurasDesc"] = "Disegna benefici e penalità sui riquadri unità (giocatore, bersaglio, focus, bersaglio del bersaglio, boss, arena) e applica i layout pronti per la Gestione dei recuperi. Se lo disattivi, i riquadri unità restano senza aure; i riquadri di Blizzard in alto a destra mostrano ancora le tue."
L["Components_ChatDesc"] = "Link web, nomi brevi dei canali e un carattere per le finestre della chat. Il pulsante per copiare la chat fa parte di RealUI stesso."
L["Components_CombatTextDesc"] = "Il testo di combattimento scorrevole di RealUI. Disattivarlo non fa tornare il testo di combattimento fluttuante di Blizzard: quello resta com'è impostato nella pagina \"Combat Text\", di norma disattivato."
L["Components_Intro"] = "Ogni componente è un addon separato del pacchetto RealUI. Disattivarne uno qui equivale a togliergli la spunta nell'elenco degli addon per questo personaggio, e ha effetto dopo aver ricaricato l'interfaccia."
L["Components_InventoryDesc"] = "Le borse divise per categorie. Se le disattivi tornano le borse di Blizzard."
L["Components_NameplatesDesc"] = "Le barre dei nomi di RealUI. Se le disattivi tornano quelle di Blizzard."
L["Components_PageDesc"] = "Attiva o disattiva gli addon facoltativi di RealUI."
L["Components_TooltipsDesc"] = "Aspetto dei tooltip e informazioni aggiuntive."
L["Components_TrackerDesc"] = "Le aggiunte di RealUI al tracciamento obiettivi."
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
L["CooldownCount_Expiring"] = "Durata in scadenza"
L["CooldownCount_ExpiringDesc"] = "Il numero massimo di secondi rimanenti di un recupero perché venga mostrato nel formato in scadenza."
L["CooldownCount_MinDuration"] = "Durata minima"
L["CooldownCount_MinDurationDesc"] = "Il numero minimo di secondi che un recupero deve durare perché compaia il testo."
--[[Translation missing --]]
--[[ L["Currency_Cycle"] = "<Click> Open currency list, <Alt+Click> Cycle displayed currency"--]] 
--[[Translation missing --]]
--[[ L["Currency_EraseData"] = "<Alt+Click> Erase highlighted character data"--]] 
--[[Translation missing --]]
--[[ L["Currency_TotalMoney"] = "Total money on realm: "--]] 
--[[Translation missing --]]
--[[ L["Currency_UpdatedAbbr"] = "Upd."--]] 
L["DisplaySetup"] = "Configurazione schermo"
L["DisplaySetup_Desc"] = "Configurazioni pronte per il tuo schermo: scala dell'interfaccia, scala dei caratteri e HDR."
--[[Translation missing --]]
--[[ L["DoReloadUI"] = "You need to Reload the UI for changes to take effect. Reload Now?"--]] 
L["DragFramesDesc"] = "Permette di spostare liberamente le finestre standard dell'interfaccia. Per disattivarlo occorre ricaricare l'interfaccia."
L["EditMode_CharacterCopies"] = "I layout dell'account"
L["EditMode_CharacterDefaults"] = "I predefiniti di RealUI"
L["EditMode_CharacterPrompt"] = "Da cosa devono partire i layout della modalità Modifica propri di questo personaggio?\n\nLe copie lasciano tutto dov'è adesso. Da lì in poi, le modifiche nella modalità Modifica restano su questo personaggio."
L["EditMode_Intro"] = "RealUI gestisce i layout della modalità Modifica di Blizzard per posizionare i riquadri di sistema (minimappa, benefici, chat, tracciamento obiettivi ecc.) in base alla configurazione dello schermo e al tuo ruolo."
L["EditMode_NotReady"] = "I layout della modalità Modifica di RealUI |cffff4444non sono pronti|r, quindi i due controlli qui sotto sono in grigio. Ricarica l'interfaccia per riprovare."
L["EditMode_Page"] = "Modalità Modifica"
L["EditMode_PageDesc"] = "Gestisce i layout della modalità Modifica di RealUI."
L["EditMode_PerCharacter"] = "Layout propri del personaggio"
L["EditMode_PerCharacterDesc"] = "Dà a questo personaggio i propri layout RealUI della modalità Modifica, al posto di quelli condivisi da tutto l'account. Scegli tu se partono come copie dei layout dell'account o dai predefiniti di RealUI.\n\nDisattivandolo si eliminano i due di questo personaggio e si torna a quelli dell'account."
L["EditMode_Reapply"] = "Riapplica il layout di RealUI"
L["EditMode_ReapplyDesc"] = "Rende di nuovo attivo il layout RealUI della modalità Modifica per il tuo ruolo attuale. Se manca viene prima creato; se c'è viene usato così com'è."
L["EditMode_Status"] = "|cff88ccffLayout attivo:|r %s\n|cff88ccffTipo di layout:|r %s"
L["EditMode_TypeAccount"] = "Account"
L["EditMode_TypeCharacter"] = "Personaggio"
L["EventNotifier_Calendar"] = "Inviti del calendario"
L["EventNotifier_Desc"] = "Mostra avvisi per gli eventi (inviti del calendario in sospeso, comparsa di nemici rari ecc.)"
L["EventNotifier_EnabledDesc"] = "Mostra avvisi per inviti del calendario, eventi di gilda e nemici rari sulla minimappa. Attivandolo qui, il calendario viene controllato la prima volta dopo la prossima schermata di caricamento."
L["EventNotifier_Events"] = "Eventi"
L["EventNotifier_Guild"] = "Eventi di gilda"
L["Extras_InstantLoot"] = "Bottino istantaneo"
L["Extras_InstantLootDesc"] = "Raccoglie subito tutto quando la raccolta automatica è attiva, senza mostrare la finestra del bottino.\n\nGli oggetti che non si possono raccogliere (borse piene, spazi bloccati) restano nella finestra e viene riprodotto un suono."
L["Extras_LootMissing"] = "\"Bottino istantaneo\" è in grigio perché il modulo del bottino di RealUI non è stato caricato."
L["FarmList"] = "Lista di farm"
L["FarmList_Added"] = "%s è nella lista di farm. La lista si vede nella modalità Farm della minimappa."
L["FarmList_Desc"] = "Mostra una piccola lista accanto alla minimappa in modalità Farm: gli oggetti che vuoi e quanti ne hai nelle borse. Trascinaci sopra un oggetto per aggiungerlo, o scrivi /farmlist."
L["FarmList_Empty"] = "Trascina qui un oggetto"
L["FarmList_Hint"] = "Trascina qui un oggetto e scrivi quanti ne vuoi. Per un oggetto che non hai ancora, scrivi /farmlist, il link o l'ID dell'oggetto e la quantità. Contano solo le borse, non la banca."
L["FarmList_Removed"] = "%s non è più nella lista di farm."
L["FarmList_RowHint"] = "Clic per cambiare la quantità, clic destro per togliere. Trascina qui un altro oggetto per aggiungerlo."
L["FarmList_Unknown"] = "Nessun oggetto trovato per \"%s\". Usa il suo link o il suo ID."
L["FarmList_Usage"] = "/farmlist <link, ID o nome dell'oggetto> <quantità>. Una quantità di 0 toglie l'oggetto dalla lista."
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
L["FrameMover_Desc"] = "Sposta vari riquadri dell'interfaccia non gestiti dalla modalità Modifica."
L["FrameMover_DisabledNoMove"] = "|cff888888Disattivato finché lo spostamento di questo riquadro non è attivo.|r"
L["FrameMover_FrameHeader"] = "Frame Mover - Riquadri dell'interfaccia - %s"
L["FrameMover_Frames"] = "Riquadri"
L["FrameMover_Help"] = "|cffffcc00Sistemi per posizionare i riquadri|r\n\n|cff88ccffModalità Modifica|r: l'editor dei layout integrato in WoW ora gestisce le posizioni di tutti i riquadri di Blizzard (minimappa, benefici, chat, tracciamento obiettivi, integrità, posti dei veicoli ecc.). Usala per spostare questi riquadri.\n\n|cff88ccffFrame Mover|r: si occupa solo di vari riquadri che non fanno parte della modalità Modifica: testo della zona, stato delle richieste di assistenza e messaggi d'errore."
L["FrameMover_UIFrames"] = "Riquadri dell'interfaccia"
L["General_AccountDefaultUsed"] = "\"Use the account default\" è in grigio perché l'impostazione predefinita dell'account è già in uso."
L["General_Anchor"] = "Ancoraggio"
L["General_AnchorFrom"] = "Ancora da"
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
L["General_DisabledByModule"] = "|cff888888Disattivato finché il modulo %s non è attivo.|r"
L["General_Down"] = "Giù"
--[[Translation missing --]]
--[[ L["General_Enabled"] = "Enabled"--]] 
--[[Translation missing --]]
--[[ L["General_EnabledDesc"] = "Enable/Disable %s"--]] 
L["General_EnabledModuleDesc"] = "Attiva/disattiva il modulo %s."
--[[Translation missing --]]
--[[ L["General_InvalidParent"] = "The parent frame set for %s does not exist. Type /realadv and go to %s -> %s to set a new parent."--]] 
L["General_Left"] = "Sinistra"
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
L["General_OtherLockedBy"] = "\"%s\" è in grigio finché \"%s\" è disattivato."
--[[Translation missing --]]
--[[ L["General_Position"] = "Position"--]] 
--[[Translation missing --]]
--[[ L["General_Positions"] = "Positions"--]] 
L["General_Right"] = "Destra"
L["General_Size"] = "Dimensione"
--[[Translation missing --]]
--[[ L["General_Tristatefalse"] = "|cffff0000Ignored|r - Single - Multiple"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatenil"] = "Ignored - Single - |cff00ff00Multiple|r"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatetrue"] = "Ignored - |cff00ff00Single|r - Multiple"--]] 
L["General_Up"] = "Su"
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
L["Hearthstone"] = "Pietra del Ritorno"
L["Hearthstone_AstralRecall"] = "Richiamo Astrale (Sciamano)"
L["Hearthstone_BrewfestReveler"] = "Pietra del Ritorno del Festaiolo della Festa della Birra"
L["Hearthstone_BrokerMatrix"] = "Matrice di Traslocazione dei Mediatori"
L["Hearthstone_Cosmic"] = "Pietra del Ritorno Cosmica"
L["Hearthstone_CypherOfRelocation"] = "Cifra del Ricollocamento"
L["Hearthstone_Dalaran"] = "Pietra del Ritorno di Dalaran"
L["Hearthstone_DarkPortal"] = "Portale Oscuro"
L["Hearthstone_DeepdwellerEarthen"] = "Pietra del Ritorno Terrigena dell'Abitatore delle Profondità"
L["Hearthstone_Dominated"] = "Pietra del Ritorno Dominata"
L["Hearthstone_Enlightened"] = "Pietra del Ritorno Illuminata"
L["Hearthstone_EternalTraveler"] = "Pietra del Ritorno del Viaggiatore Eterno"
L["Hearthstone_EtherealPortal"] = "Portale Etereo"
L["Hearthstone_FireEater"] = "Pietra del Ritorno del Mangiafuoco"
L["Hearthstone_Flame"] = "Pietra del Ritorno della Fiamma"
L["Hearthstone_FlightMasterWhistle"] = "Fischietto del Maestro di Volo"
L["Hearthstone_Garrison"] = "Pietra del Ritorno della Guarnigione"
L["Hearthstone_GreatfatherWinter"] = "Pietra del Ritorno del Grande Padre Inverno"
L["Hearthstone_HeadlessHorseman"] = "Pietra del Ritorno del Cavaliere Senza Testa"
L["Hearthstone_Holographic"] = "Pietra del Ritorno a Digitalizzazione Olografica"
L["Hearthstone_InnkeepersDaughter"] = "La Figlia del Locandiere"
L["Hearthstone_Kyrian"] = "Pietra del Ritorno dei Kyrian"
L["Hearthstone_LunarElder"] = "Pietra del Ritorno dell'Anziano Lunare"
L["Hearthstone_Necrolord"] = "Pietra del Ritorno dei Necrosignori"
L["Hearthstone_NightFae"] = "Pietra del Ritorno dei Silfi della Notte"
L["Hearthstone_NobleGardener"] = "Pietra del Ritorno del Nobile Giardiniere"
L["Hearthstone_NotoriousThread"] = "Pietra del Ritorno del Filo Famigerato"
L["Hearthstone_OhnirWindsage"] = "Pietra del Ritorno del Saggio del Vento Ohn'ir"
L["Hearthstone_PathOfTheNaaru"] = "Via dei Naaru"
L["Hearthstone_Peddlefeet"] = "Amabile Pietra del Ritorno di Peddlefeet"
L["Hearthstone_Primary"] = "Pietra del Ritorno principale"
L["Hearthstone_PrimaryDesc"] = "Scegli quale Pietra del Ritorno usare con il clic sinistro"
L["Hearthstone_Secondary"] = "Pietra del Ritorno secondaria"
L["Hearthstone_SecondaryDesc"] = "Scegli quale Pietra del Ritorno usare con il clic destro"
L["Hearthstone_Settings"] = "Impostazioni della Pietra del Ritorno"
L["Hearthstone_StoneOfTheHearth"] = "Pietra del Focolare"
L["Hearthstone_Timewalker"] = "Pietra del Ritorno del Viaggiatore del Tempo"
L["Hearthstone_TownPortal"] = "Tomo del Portale Cittadino"
L["Hearthstone_Venthyr"] = "Pietra dei Peccati dei Venthyr"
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
L["Infobar_Blocks"] = "Blocchi"
L["Infobar_BlocksOther"] = "Blocchi di altri addon"
L["Infobar_BlocksRealUI"] = "Blocchi di RealUI"
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_DisabledNoBlock"] = "|cff888888Disattivato finché questo blocco non è attivo.|r"
L["Infobar_DisabledNoProgress"] = "|cff888888Disattivato finché il blocco del progresso non è attivo.|r"
L["Infobar_FontDesc"] = "Il carattere usato dal testo della Infobar.\n\n|cffffcc00default|r segue il carattere della chat della pagina \"Aspetto\", come di fabbrica."
L["Infobar_FontSizeDesc"] = "Dimensione del testo in punti.\n\n|cffffcc000|r vuol dire uguale al carattere della chat, che segue le impostazioni della chat e \"Scala dei caratteri\" nella pagina \"Aspetto\". La dimensione è limitata all'altezza della barra, così il testo non viene tagliato."
L["Infobar_Lock"] = "Blocca la Infobar"
L["Infobar_LockDesc"] = "Togli la spunta per spostare i blocchi della Infobar con il mouse. Non viene salvato: dopo un ricaricamento è di nuovo bloccata."
L["Infobar_NoProgress"] = "I due interruttori delle barre di stato sono in grigio finché il blocco del progresso qui sotto è disattivato."
L["Infobar_PageDesc"] = "Barra di informazioni e pulsanti."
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
L["Inventory_DisabledNoFilter"] = "|cff888888Disattivato finché questo filtro non è attivo.|r"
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
L["Minimap_AutoHide"] = "Nascondi/mostra automaticamente"
L["Minimap_AutoHideArenas"] = "Arene"
L["Minimap_AutoHideIn"] = "Nascondi in.."
L["Minimap_Clickthrough"] = "Ignora i clic"
L["Minimap_ClickthroughDesc"] = "In modalità Farm la minimappa lascia passare i clic (non risponde al mouse)."
L["Minimap_Desc"] = "Minimappa avanzata e minimalista."
L["Minimap_DisabledNoAutoHide"] = "|cff888888Disattivato finché \"Nascondi/mostra automaticamente\" non è attivo.|r"
L["Minimap_DisabledNoPOI"] = "|cff888888Disattivato finché la visualizzazione dei PDI non è attiva.|r"
L["Minimap_FarmMode"] = "Modalità Farm"
L["Minimap_GapDesc"] = "Lo spazio tra gli elementi delle informazioni."
L["Minimap_Gatherer"] = "Attiva/disattiva Gatherer"
L["Minimap_GathererDesc"] = "Se hai installato Gatherer, MinimapAdv ne disattiva automaticamente l'HUD e le icone sulla minimappa fuori dalla modalità Farm e li attiva quando sei in modalità Farm.\n\n|cff888888Disattivato se Gatherer non è installato.|r"
L["Minimap_GathererMissing"] = "\"Attiva/disattiva Gatherer\" è in grigio perché l'addon Gatherer non è installato."
L["Minimap_HideAddonBox"] = "Nascondi il riquadro degli addon"
L["Minimap_HideAddonBoxDesc"] = "Nasconde il riquadro degli addon della minimappa finché il blocco degli addon della Infobar è attivo. Togli la spunta per vederli entrambi."
L["Minimap_HideButtons"] = "Nascondi i pulsanti"
L["Minimap_HideButtonsDesc"] = "Sposta sotto la minimappa i pulsanti che vi sono fissati e li mostra al passaggio del mouse."
L["Minimap_HideDiel"] = "Nascondi l'indicatore giorno/notte"
L["Minimap_HideDielDesc"] = "Nasconde l'indicatore giorno/notte della minimappa finché l'orologio della Infobar lo mostra come icona. Togli la spunta per vederli entrambi."
L["Minimap_HidePOI"] = "Nascondi le icone dei PDI"
L["Minimap_Information"] = "Informazioni"
L["Minimap_Location"] = "Nome del luogo"
L["Minimap_LocationDesc"] = "Mostra sotto la minimappa il nome del luogo in cui ti trovi."
L["Minimap_MoveToEditMode"] = "Usa la modalità Modifica"
L["Minimap_PlacedByEditMode"] = "Posizione e dimensione della minimappa sono gestite dalla modalità Modifica. Apri la modalità Modifica, fai clic sul riquadro della minimappa, trascinalo e impostane la dimensione. Il posto e la dimensione appartengono al layout attivo della modalità Modifica, quindi un layout che non è di RealUI posiziona la minimappa a modo suo."
L["Minimap_PlacedByRealUI"] = "RealUI posiziona la minimappa con le opzioni qui sotto. Può occuparsene la modalità Modifica: allora ne gestisce posizione e dimensione, e queste opzioni spariscono."
L["Minimap_POI"] = "PDI"
L["Minimap_POIEnabledDesc"] = "Attiva/disattiva le icone dei punti di interesse (PDI) sulla minimappa."
L["Minimap_POIFade"] = "Dissolvi sul bordo"
L["Minimap_POIFadeDesc"] = "Dissolve le icone quando escono dal bordo della minimappa."
L["Minimap_POIGeneral"] = "Impostazioni generali"
L["Minimap_POIIcons"] = "Impostazioni delle icone"
L["Minimap_POIWatched"] = "Solo tracciate"
L["Minimap_POIWatchedDesc"] = "Mostra solo le icone delle missioni tracciate."
L["Minimap_PositionScope"] = "Ambito della posizione"
L["Minimap_PositionScopeDesc"] = "\"Per personaggio\" salva una posizione diversa per ogni personaggio. \"Tutti i personaggi\" usa una sola posizione per tutto l'account."
L["Minimap_QueueEye"] = "Occhio della coda"
L["Minimap_QueueEyeBlizzard"] = "Blizzard (modalità Modifica)"
L["Minimap_QueueEyeCorner"] = "Angolo della minimappa"
L["Minimap_QueueEyeDesc"] = "Dove sta l'occhio della ricerca gruppo. \"Angolo della minimappa\": agganciato all'angolo interno della minimappa. \"Blizzard\": il posto previsto dal gioco, che puoi spostare nella modalità Modifica."
L["Minimap_ScopeAll"] = "Tutti i personaggi"
L["Minimap_ScopeCharacter"] = "Per personaggio"
L["Minimap_ShowTracking"] = "Tracciamento in modalità Farm"
L["Minimap_SizeDesc"] = "Nota: la minimappa si adatta alla nuova dimensione quando il giocatore si muove."
L["MirrorBar"] = "Barra del respiro"
L["MirrorBar_Desc"] = "Mostra respiro, affaticamento e Finta Morte."
L["MirrorBar_EnabledDesc"] = "Sostituisce le barre di respiro, affaticamento e Finta Morte di Blizzard con quelle di RealUI. Dopo averlo disattivato, le barre di Blizzard tornano solo ricaricando l'interfaccia."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "Regola la dimensione degli avvisi degli incantesimi intorno al tuo personaggio."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Overview_AddonControlDesc"] = "A quali altri addon RealUI può assegnare il proprio profilo, e i pulsanti per ripristinarli."
L["Overview_Intro"] = "Ogni impostazione di RealUI ha la sua pagina nell'elenco a sinistra. Le pagine intorno al tuo personaggio hanno anche un pulsante sulla barra che |cff88ccff/realui|r fa scorrere in cima allo schermo. |cff88ccff/realadv|r apre questa pagina."
L["Overview_MovedWithMouse"] = "|cffffcc00Si spostano con il mouse, non qui|r\n\nI blocchi della Infobar quando la Infobar è sbloccata, le borse trascinandole, le finestre di Blizzard trascinandole, e il pulsante dell'oggetto della missione con il tasto destro del mouse."
L["Overview_PageActionBars"] = "le barre e come sono impilate"
L["Overview_PageAppearance"] = "colori, caratteri, scala dell'interfaccia e aspetto delle finestre"
L["Overview_PageAuras"] = "benefici e penalità sui riquadri unità; Gestione dei recuperi"
L["Overview_PageCastBars"] = "la tua barra di cast e quelle del bersaglio e del focus"
L["Overview_PageChat"] = "link web, nomi dei canali, carattere della chat, orari e colori di classe"
L["Overview_PageClassResource"] = "punti combo, rune e altre risorse di classe"
L["Overview_PageCombatText"] = "i numeri scorrevoli di danni e cure"
L["Overview_PageComponents"] = "attiva o disattiva gli addon di RealUI"
L["Overview_PageExtras"] = "numeri dei recuperi, avvisi degli eventi, barre del respiro e dei poteri speciali, salvaschermo, bottino istantaneo"
L["Overview_PageFrames"] = "layout della modalità Modifica, finestre da trascinare, testo della zona e messaggi d'errore"
L["Overview_PageHuD"] = "layout, dimensione e posto di ciò che sta intorno al tuo personaggio; avvisi degli incantesimi"
L["Overview_PageInfobar"] = "la barra con orologio, integrità, valute e altri blocchi"
L["Overview_PageInventory"] = "borse, banca e i loro filtri"
L["Overview_PageMinimap"] = "la minimappa e ciò che le sta intorno"
L["Overview_PageNameplates"] = "le barre sopra nemici e amici nel mondo"
L["Overview_PageProfiles"] = "quali impostazioni spettano a ogni specializzazione; esportazione e importazione"
L["Overview_PageSystems"] = "stato dei moduli, prestazioni e diagnostica"
L["Overview_PageTooltips"] = "cosa mostrano i tooltip e dove si aprono"
L["Overview_PageTracker"] = "dissolvenza del tracciamento obiettivi, conteggio delle missioni e pulsante dell'oggetto della missione"
L["Overview_PageUnitFrames"] = "riquadri di giocatore, bersaglio, focus, gruppo, incursione, boss e arena"
L["Overview_Scope"] = "|cffffcc00Per chi viene salvata un'impostazione|r\n\n|cff88ccffPer layout|r: DPS/Tank e Healing conservano ciascuno le proprie, per tutti i personaggi che usano il layout. È la tua specializzazione a scegliere il layout. Funzionano così HuD, Riquadri unità, Barra di Cast, Barre delle azioni, le righe di Aure, Infobar, Minimappa, Frame Mover e gran parte di Extra. Un modulo disattivato in un layout resta attivo nell'altro.\n|cff88ccffPer classe|r: Class Resource.\n|cff88ccffPer personaggio|r: Componenti, Tracciamento obiettivi, i layout della modalità Modifica, il layout in uso e il posto delle borse. Il posto della minimappa vale per personaggio o per tutti, come scegli nella sua pagina.\n|cff88ccffTutti i personaggi|r: Barre dei nomi, Tooltips, Combat Text, Inventory, Link Layouts, lo spostamento delle finestre, il bottino istantaneo, e Aspetto, a meno che tu non ne colleghi il profilo al layout nella pagina \"Profili\"."
L["Overview_WhatIsWhere"] = "|cffffcc00Cosa si trova dove|r"
L["Pages_AroundCharacter"] = "Intorno al tuo personaggio"
L["Pages_Auras"] = "Aure"
L["Pages_AurasOff"] = "I riquadri di benefici e penalità di Blizzard, in alto a destra, mostrano i tuoi. I riquadri di bersaglio, focus, bersaglio del bersaglio, boss e arena non mostrano aure."
L["Pages_BuildError"] = "Impossibile creare questa pagina a causa di un errore in %s."
L["Pages_Components"] = "Componenti"
L["Pages_Extras"] = "Extra"
L["Pages_Frames"] = "Riquadri e posizioni"
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "Barre dei nomi"
L["Pages_NotInstalled"] = "%s non è installato."
L["Pages_Off"] = "%s è disattivato. Attivalo nella pagina \"Componenti\" o nell'elenco degli addon e ricarica."
L["Pages_OffCharacter"] = "%s è disattivato per questo personaggio. Attivalo nella pagina \"Componenti\" e ricarica."
L["Pages_OpenComponents"] = "Apri Componenti"
L["Pages_Overview"] = "Panoramica"
L["Pages_Profiles"] = "Profili"
L["Pages_RealUI"] = "RealUI stesso"
L["Pages_RestOfScreen"] = "Il resto dello schermo"
L["Pages_StandingDown"] = "%s si fa da parte perché un altro addon svolge il suo compito. Disattiva quell'addon nell'elenco degli addon e ricarica per usarlo."
L["Pages_Systems"] = "Sistemi"
L["Pages_Tracker"] = "Tracciamento obiettivi"
--[[Translation missing --]]
--[[ L["Patch_DoApply"] = "A patch has been applied, the UI must be reloaded for the changes to take affect."--]] 
--[[Translation missing --]]
--[[ L["Patch_MiniPatch"] = "RealUI Mini Patch"--]] 
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_BarsScope"] = "Ambito profilo: Barre delle azioni"
L["Profiles_BarsScopeDesc"] = "|cff88ccffAmbito profilo: Barre delle azioni|r\n\nRealUI_ActionBars conserva i propri profili in RealUI_ActionBarsDB. Quando questo ambito è collegato, il profilo delle barre cambia insieme agli ambiti Core e Skins a ogni cambio coordinato.\n\nIl pulsante qui sotto apre la configurazione delle barre delle azioni, con le impostazioni di ogni barra."
L["Profiles_BarsScopeWarning"] = "|cffff8800I profili sono gestiti dalla pagina dei profili di RealUI. Non creare o cambiare profili da qui: usa la pagina \"Profili\" nell'elenco a sinistra.|r"
L["Profiles_Coordinated"] = "Cambio di profilo coordinato"
L["Profiles_CoordinatedDesc"] = "|cffffcc00Cambia tutti gli ambiti collegati|r\nScegli un profilo e fai clic su \"Cambia tutti\" per cambiare in una volta i profili Core, Skins e Barre delle azioni. Partecipano solo gli ambiti il cui collegamento è attivo."
L["Profiles_CoreScope"] = "Ambito profilo: Core"
L["Profiles_CoreScopeDesc"] = "|cff88ccffAmbito profilo: Core|r\n\nControlla il profilo AceDB principale di RealUI (RealUI_ConfigDB). Comprende le impostazioni della Infobar, le posizioni di Frame Mover, gli interruttori dei moduli, la configurazione dell'HuD e tutte le altre impostazioni di base.\n\nGrazie a LibDualSpec il profilo può cambiare automaticamente quando cambi specializzazione."
L["Profiles_Create"] = "Crea un nuovo profilo"
L["Profiles_CreateDesc"] = "Scrivi un nome e premi Invio per creare un nuovo profilo in tutti gli ambiti collegati."
L["Profiles_Delete"] = "Elimina profilo"
L["Profiles_DeleteConfirm"] = "Vuoi davvero eliminare questo profilo in ogni ambito?"
L["Profiles_Deleted"] = "|cff00ff00Profili RealUI:|r eliminato il profilo '%s'%s."
L["Profiles_DeleteDesc"] = "Scegli un profilo da eliminare. Viene eliminato in ogni ambito che lo contiene (Core, Barre delle azioni e Skins). I profili integrati RealUI e RealUI-Healing non possono essere eliminati, e nemmeno un profilo attivo in un ambito qualsiasi."
L["Profiles_ExportAll"] = "Esporta tutti i collegati"
L["Profiles_ExportAllDesc"] = "Esporta i profili di tutti gli ambiti collegati in un'unica stringa di testo."
L["Profiles_ExportBars"] = "Esporta Barre delle azioni"
L["Profiles_ExportBarsDesc"] = "Esporta il profilo attivo delle barre delle azioni in una stringa di testo da copiare."
L["Profiles_ExportCore"] = "Esporta Core"
L["Profiles_ExportCoreDesc"] = "Esporta il profilo Core attivo in una stringa di testo da copiare."
L["Profiles_ExportFailed"] = "Esportazione non riuscita: %s"
L["Profiles_ExportImport"] = "Esporta / Importa"
L["Profiles_ExportImportDesc"] = "|cffffcc00Esportazione e importazione dei profili|r\n\nEsporta i dati del tuo profilo in una stringa di testo da condividere, o importa il profilo di un altro giocatore. Le stringhe usano AceSerializer-3.0 con codifica base64 e si possono incollare senza problemi in chat, forum o Discord."
L["Profiles_ExportSkins"] = "Esporta Skins"
L["Profiles_ExportSkinsDesc"] = "Esporta il profilo Skins attivo in una stringa di testo da copiare."
L["Profiles_ExportString"] = "Stringa di esportazione"
L["Profiles_ExportStringDesc"] = "Copia questa stringa per condividere il tuo profilo. Fai clic su uno dei pulsanti di esportazione qui sopra per generarla."
L["Profiles_Import"] = "Importa"
L["Profiles_ImportDesc"] = "Controlla la stringa incollata e la importa nel profilo attuale.\nIncolla la stringa e fai prima clic fuori dalla casella di testo, poi fai clic su \"Importa\"."
L["Profiles_ImportDone"] = "|cff00ff00Profili RealUI:|r importazione riuscita. Ambiti importati: %s"
L["Profiles_ImportEmpty"] = "|cffff4444Profili RealUI:|r nessuna stringa da importare. Incolla una stringa, fai clic fuori dalla casella di testo, poi fai clic su \"Importa\"."
L["Profiles_ImportError"] = "|cffff4444Profili RealUI:|r errore di importazione: %s"
L["Profiles_ImportFailed"] = "|cffff4444Profili RealUI:|r importazione non riuscita: %s"
L["Profiles_ImportString"] = "Stringa da importare"
L["Profiles_ImportStringDesc"] = "Incolla qui una stringa di esportazione di RealUI, poi fai clic su \"Importa\" per applicarla."
L["Profiles_LinkActionBars"] = "Collega l'ambito Barre delle azioni"
L["Profiles_LinkActionBarsDesc"] = "Se attivo, i profili delle barre delle azioni (RealUI_ActionBars) cambiano insieme ai profili Core nei cambi coordinati.\n\nPredefinito: attivo (di solito le barre delle azioni cambiano con la specializzazione)."
L["Profiles_LinkSkins"] = "Collega l'ambito Skins"
L["Profiles_LinkSkinsDesc"] = "Se attivo, i profili Skins cambiano insieme ai profili Core nei cambi coordinati.\n\nPredefinito: disattivato (di solito l'aspetto è lo stesso per tutte le specializzazioni)."
L["Profiles_NothingToDelete"] = "\"Elimina profilo\" è in grigio perché non c'è alcun profilo da eliminare: RealUI, RealUI-Healing e i profili in uso restano sempre."
L["Profiles_OpenBars"] = "Configura le barre delle azioni"
L["Profiles_OpenBarsDesc"] = "Apre la configurazione di RealUI ActionBars."
L["Profiles_Profile"] = "Profilo"
L["Profiles_ProfileDesc"] = "Scegli il profilo di destinazione per tutti gli ambiti collegati."
L["Profiles_ScopeLinks"] = "Collegamenti degli ambiti"
L["Profiles_ScopeLinksDesc"] = "Decide quali ambiti partecipano al cambio di profilo coordinato e ai cambi avviati da DualSpec."
L["Profiles_SkinsScope"] = "Ambito profilo: Skins"
L["Profiles_SkinsScopeDesc"] = "|cff88ccffAmbito profilo: Skins|r\n\nControlla le impostazioni dell'aspetto salvate in RealUI_SkinsDB: colore dei riquadri, colore dei pulsanti, caratteri, scala dell'interfaccia e aspetto degli addon.\n\nDi solito i profili Skins sono condivisi tra le specializzazioni, perché le preferenze sull'aspetto cambiano di rado dall'una all'altra."
L["Profiles_SkinsScopeMissing"] = "|cff88ccffAmbito profilo: Skins|r\n\nRealUI_Skins non è caricato al momento. La gestione dei profili Skins non è disponibile."
L["Profiles_SpecMapping"] = "Assegnazione DualSpec"
L["Profiles_SpecMappingAssign"] = "Assegna un profilo Core a %s (%s)."
L["Profiles_SpecMappingDesc"] = "|cffffcc00Specializzazione → profilo|r\n\nAssegna un profilo Core a ciascuna delle tue specializzazioni. Quando cambi specializzazione, RealUI passa al profilo assegnato."
L["Profiles_SwitchAll"] = "Cambia tutti"
L["Profiles_SwitchAllDesc"] = "Porta tutti gli ambiti collegati al profilo scelto."
L["Queue"] = "Coda"
L["Queue_InQueue"] = "In coda"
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
L["Repair_AskAbove"] = "Chiedi oltre (oro)"
L["Repair_AskAboveDesc"] = "Chiede conferma prima di riparare quando il conto supera questa quantità d'oro. Con 0 non chiede mai per l'importo; un conto che sembra un errore viene sempre chiesto."
L["Repair_Automatic"] = "Ripara automaticamente"
L["Repair_AutomaticDesc"] = "Ripara tutto il tuo equipaggiamento quando parli con un mercante che offre riparazioni."
L["Repair_GuildFunds"] = "Usa i fondi della gilda"
L["Repair_GuildFundsDesc"] = "Ripara con la banca di gilda quando il tuo limite di prelievo copre il costo; altrimenti usa il tuo denaro."
L["Repair_Header"] = "Riparazione automatica"
L["Repair_MammothAlliance"] = "Mammut della Tundra del Viaggiatore (Alleanza)"
L["Repair_MammothHorde"] = "Mammut della Tundra del Viaggiatore (Orda)"
L["Repair_Mount"] = "Cavalcatura per riparare"
L["Repair_MountDesc"] = "Scegli quale cavalcatura per le riparazioni evocare con il clic destro sul blocco dell'integrità"
L["Repair_Settings"] = "Impostazioni dell'integrità"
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
L["Scope_AccountWide"] = "Per tutto l'account."
L["Scope_Appearance"] = "il profilo Skins in uso. Tutti i personaggi ne condividono uno, a meno che tu non lo colleghi al layout nella pagina \"Profili\". Le impostazioni salvate altrove lo dicono."
L["Scope_Auras"] = "tutti i personaggi di questo account. Le righe nella scheda di ogni unità sono salvate separatamente per i layout DPS/Tank e Healing."
L["Scope_Character"] = "questo personaggio."
L["Scope_Class"] = "tutti i tuoi personaggi di questa classe, in entrambi i layout. \"Enabled\" viene salvato solo per il layout %s."
L["Scope_ControlAccount"] = "Salvato per tutti i personaggi."
L["Scope_ControlCharacter"] = "Salvato solo per questo personaggio."
L["Scope_ControlMinimap"] = "Salvato come indica \"Ambito della posizione\", qui sopra."
L["Scope_ControlPerLayout"] = "Salvato per layout."
L["Scope_Extras"] = "il layout %s, per ogni personaggio che lo usa. L'altro layout conserva i propri. Gli interruttori indicati come \"Per tutto l'account\" sono salvati per tutti i personaggi."
L["Scope_Frames"] = "Frame Mover: il layout %s, per ogni personaggio che lo usa. Modalità Modifica: questo personaggio. Draggable Frames: tutti i personaggi."
L["Scope_HuD"] = "il layout %s, per ogni personaggio che lo usa. L'altro layout conserva i propri. Il layout e i due layout della modalità Modifica sono salvati per questo personaggio, \"Link Layouts\" per tutti i personaggi."
L["Scope_Inventory"] = "tutti i personaggi di questo account, in entrambi i layout. Il punto in cui trascini le borse è salvato per questo personaggio."
L["Scope_Layout"] = "il layout %s, per ogni personaggio che lo usa. L'altro layout conserva i propri."
L["Scope_LayoutMixed"] = "il layout %s, per ogni personaggio che lo usa. L'altro layout conserva i propri. Le impostazioni salvate altrove lo dicono."
L["Scope_Minimap"] = "il layout %s, per ogni personaggio che lo usa. L'altro layout conserva i propri. Il posto della minimappa è salvato a parte: vedi la scheda \"Position\"."
L["Scope_Overview"] = "qui niente. Ogni altra pagina inizia con una riga come questa; il significato delle parole è spiegato più in basso."
L["Scope_Profiles"] = "i profili sono condivisi da tutti i personaggi. Il profilo usato da ogni specializzazione e gli interruttori di collegamento sono salvati per questo personaggio."
L["Scope_SavedFor"] = "|cffffcc00Salvato per:|r %s"
L["Scope_Systems"] = "interruttori dei moduli e monitor delle prestazioni: il layout %s, per ogni personaggio che lo usa. Modalità GC: con il profilo Skins, per tutti i personaggi a meno che non sia collegato al layout."
L["ScreenSaver"] = "Salvaschermo"
L["ScreenSaver_CombatWarning"] = "Avviso di combattimento"
L["ScreenSaver_CombatWarningDesc"] = "Riproduce un suono di avviso se entri in combattimento mentre sei AFK."
L["ScreenSaver_Desc"] = "Oscura lo schermo quando sei AFK."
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
L["Systems_Actions"] = "Azioni"
L["Systems_Compatibility"] = "Compatibilità"
L["Systems_CompatibilityCheck"] = "Controllo di compatibilità"
L["Systems_CompatibilityManager"] = "Gestione della compatibilità"
L["Systems_CompatibilityNone"] = "Nessun problema di compatibilità rilevato"
L["Systems_CompatibilityRun"] = "Controlla la compatibilità"
L["Systems_Deployment"] = "Installazione"
L["Systems_DeploymentValidator"] = "Verifica dell'installazione"
L["Systems_Desc"] = "Configura i sistemi avanzati di RealUI: moduli, controllo delle prestazioni, profili e layout."
L["Systems_DisplayCurrent"] = "Schermo attuale"
L["Systems_DisplayNone"] = "Schermo: %dx%d\nNessuna configurazione dello schermo scelta"
L["Systems_DisplayOpen"] = "Apri Configurazione schermo"
L["Systems_DisplayOpenDesc"] = "Apre la scelta della configurazione dello schermo per cambiare risoluzione, scala e HDR"
L["Systems_DisplayText"] = "Schermo: %dx%d\nConfigurazione: %s\nModalità colore: %s\nScala: %.2g  |  Carattere: %.2g"
L["Systems_GCCombat"] = "Pausa in combattimento — ferma la GC in combattimento e ripulisce dopo. Rischiosa con molta memoria"
L["Systems_GCDefault"] = "Predefinita — comportamento standard della GC di Lua, può causare a volte lunghe pause"
L["Systems_GCDesc"] = "Regola come lavora la garbage collection di Lua, cioè la pulizia della memoria. Incide sui microscatti causati da quella pulizia. Le modifiche hanno effetto subito e restano salvate tra una sessione e l'altra."
L["Systems_GCHeader"] = "Regolazione della garbage collection"
L["Systems_GCMemory"] = "Memoria attuale degli addon: %.1f MB"
L["Systems_GCMode"] = "Modalità GC"
L["Systems_GCModeDesc"] = "Fluida: passaggi di GC più piccoli e frequenti (la scelta migliore per quasi tutti).\nPredefinita: comportamento standard di Lua, può causare blocchi di 30-80 ms con molta memoria.\nPausa in combattimento: ferma del tutto la GC in combattimento — nessuno scatto dovuto alla GC, ma la memoria cresce senza limiti. Da usare con cautela oltre i 500MB di memoria degli addon."
L["Systems_GCNote"] = "|cffffcc00Nota:|r se usi molti addon (500MB+), è consigliata la modalità 'Fluida'. 'Pausa in combattimento' può causare un forte scatto alla fine del combattimento, perché tutta la memoria in sospeso viene ripulita in una volta."
L["Systems_GCShared"] = "|cffffcc00Impostazione condivisa:|r questa modalità GC è salvata nella configurazione condivisa (AuroraConfig.gcMode). Se in futuro passi a usare Aurora da solo, l'impostazione viene mantenuta automaticamente."
L["Systems_GCSmooth"] = "Fluida (consigliata) — passaggi di GC piccoli e frequenti, riduce gli scatti più forti"
L["Systems_GCTuning"] = "Regolazione GC"
L["Systems_Header"] = "Configurazione avanzata dei sistemi"
L["Systems_LayoutCurrent"] = "Layout attuale"
L["Systems_LayoutDPSTank"] = "Layout DPS/Tank"
L["Systems_LayoutHealing"] = "Layout Healing"
L["Systems_LayoutManager"] = "Gestione dei layout"
L["Systems_LayoutSwitch"] = "Cambia layout"
L["Systems_LayoutText"] = "Layout: %d - %s"
L["Systems_LayoutToggle"] = "Alterna layout"
L["Systems_ModuleActionBars"] = "Layout delle barre delle azioni"
L["Systems_ModuleCooldownCount"] = "Conteggio dei recuperi"
L["Systems_ModuleCounts"] = "Inizializzato: %s\nModuli totali: %d\nAttivi: %d\nDisattivati: %d"
L["Systems_ModuleEventNotifier"] = "Avvisi degli eventi"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleFramework"] = "Struttura dei moduli"
L["Systems_ModuleList"] = "Moduli registrati"
L["Systems_ModuleLoot"] = "Finestre del bottino"
L["Systems_ModuleOff"] = "%s: disattivato. Si cambia in %s."
L["Systems_ModuleOn"] = "%s: attivo. Si cambia in %s."
L["Systems_ModuleSpellAlerts"] = "Avvisi degli incantesimi"
L["Systems_ModuleState"] = "Tipo: %s\nStato: %s"
L["Systems_ModuleWorldMarker"] = "Pulsanti dei segnali a terra"
L["Systems_OpenPage"] = "Apri la sua pagina"
L["Systems_PerformanceMonitor"] = "Monitor delle prestazioni"
L["Systems_Profiles"] = "Sistema dei profili"
L["Systems_ProfilesMoved"] = "|cffffcc00La gestione dei profili si è spostata|r\n\nOra tutti i profili si gestiscono in un'unica pagina.\n\nApri la pagina |cff88ccffProfili|r per gestire i profili Core, Skins e Barre delle azioni, le assegnazioni DualSpec, i collegamenti degli ambiti e l'esportazione e l'importazione."
L["Systems_Statistics"] = "Statistiche attuali"
L["Systems_StatisticsNone"] = "Dati sulle prestazioni non disponibili"
L["Systems_StatisticsText"] = "Memoria: %.2f MB (picco: %.2f MB)\nCPU: %.2f ms (picco: %.2f ms)\nFrequenza: %.1f FPS (min: %.1f FPS)"
L["Systems_Validation"] = "Stato della verifica"
L["Systems_ValidationFailed"] = "Verifica non riuscita:"
L["Systems_ValidationPassed"] = "Verifica superata!"
L["Systems_ValidationRun"] = "Esegui la verifica"
L["Systems_ValidationText"] = "Verificato: %s\nSuperato: %s\nErrori: %d\nAvvisi: %d"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorAnchor"] = "Ancora al cursore"
L["Tooltips_CursorAnchorDesc"] = "Il tooltip predefinito segue il cursore del mouse: unità e oggetti nel mondo, riquadri unità e pulsanti delle azioni (finché l'impostazione UberTooltips del gioco è attiva, come di norma). I tooltip che si posizionano da soli, come i segnaposto della mappa e gli oggetti nelle borse, restano dove sono.\n\n|cff888888Se disattivato, resta la posizione predefinita del tooltip, impostata da \"HUD Tooltip\" nella modalità Modifica.|r"
L["Tooltips_CursorOff"] = "\"Lato\" e gli scostamenti sono in grigio finché \"Ancora al cursore\" è disattivato."
L["Tooltips_CursorSide"] = "Lato"
L["Tooltips_CursorSideDesc"] = "Da quale lato del cursore si apre il tooltip."
L["Tooltips_CursorXDesc"] = "Scostamento orizzontale dal cursore."
L["Tooltips_CursorYDesc"] = "Scostamento verticale dal cursore."
L["Tooltips_EnemyForces"] = "Forze nemiche"
--[[Translation missing --]]
--[[ L["Tooltips_ShowIDs"] = "Show object IDs"--]] 
L["Tooltips_ShowIDsDesc"] = "L'ID di oggetti, incantesimi, aure e creature, e delle missioni sulla mappa, nel diario delle missioni e nel tracciamento obiettivi. Manca dove il gioco lo nasconde."
--[[Translation missing --]]
--[[ L["Tooltips_ShowRealm"] = "Show realm names"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_ShowTitles"] = "Show player titles"--]] 
L["Tracker_BossFade"] = "Dissolvi negli scontri con i boss"
L["Tracker_BossFadeDesc"] = "Dissolve il tracciamento obiettivi dall'inizio alla fine dell'incontro, in qualsiasi istanza o nel mondo aperto. Non durante una chiave Mitica+, dove contiene il timer."
L["Tracker_CombatFade"] = "Dissolvi in base al combattimento"
L["Tracker_CombatFadeDesc"] = "Dà al tracciamento obiettivi le opacità qui sotto, in base a combattimento, bersaglio e salute."
L["Tracker_Conflict"] = "|cffff6600RealUI Tracker:|r disattivato — in conflitto con %s. Disinstallalo per usare RealUI Tracker."
L["Tracker_Context"] = "Contesto"
L["Tracker_Desc"] = "Dissolve il tracciamento obiettivi di Blizzard in combattimento, negli scontri con i boss e nei tipi di istanza scelti, aggiunge un pulsante per l'oggetto della missione e mostra il conteggio delle missioni, la capienza del diario e le missioni pronte da consegnare.\n\nSi impostano altrove: posto e altezza nella modalità Modifica di Blizzard, l'aspetto con \"Aspetto del tracciamento obiettivi\" nella pagina \"Aspetto\", e il tasto del pulsante in Assegnazione tasti > Addon > RealUI Tracker."
L["Tracker_Display"] = "Visualizzazione"
L["Tracker_FadeFriendly"] = "Bersaglio amichevole"
L["Tracker_FadeHostile"] = "Bersaglio ostile"
L["Tracker_FadeHurt"] = "Ferito / potere basso"
L["Tracker_Hide"] = "Nascondi nelle istanze"
L["Tracker_HideDesc"] = "Nasconde automaticamente il tracciamento obiettivi nei tipi di istanza scelti qui sotto."
L["Tracker_HideIn"] = "Nascondi in:"
L["Tracker_HideNote"] = "In questi tipi di istanza il tracciamento obiettivi si dissolve del tutto e torna quando esci. Resta cliccabile dove si trova, compresi i pulsanti degli oggetti delle missioni."
L["Tracker_ItemButton"] = "Pulsante dell'oggetto"
L["Tracker_ItemButtonBinding"] = "Usa l'oggetto della missione più vicina"
L["Tracker_ItemButtonDrag"] = "Trascina col destro per spostare"
L["Tracker_ItemButtonNote"] = "Il clic sinistro o il tasto assegnato usa l'oggetto. Trascinando con il tasto destro si sposta il pulsante. Imposta il tasto in Assegnazione tasti > Addon > RealUI Tracker. Le modifiche fatte in combattimento hanno effetto alla fine del combattimento."
L["Tracker_ItemButtonResetDesc"] = "Rimette il pulsante nel suo posto predefinito."
L["Tracker_ItemButtonShow"] = "Mostra il pulsante dell'oggetto"
L["Tracker_ItemButtonShowDesc"] = "Mostra un pulsante per l'oggetto utilizzabile della missione più vicina, o della missione evidenziata sulla mappa quando ne ha uno."
L["Tracker_Mouseover"] = "Al passaggio del mouse"
L["Tracker_MouseoverOpacity"] = "Opacità da dissolto"
L["Tracker_MouseoverReveal"] = "Mostra al passaggio del mouse"
L["Tracker_MouseoverRevealDesc"] = "Fuori dal combattimento, tiene dissolto il tracciamento obiettivi finché il mouse non ci passa sopra."
L["Tracker_QuestCapacity"] = "Capienza del diario"
L["Tracker_QuestCapacityDesc"] = "Mostra quanto è pieno il diario delle missioni nell'intestazione in alto del tracciamento obiettivi, per esempio 12/35. Arancione a tre o meno dal limite, rosso quando è pieno."
L["Tracker_QuestCount"] = "Conteggio delle missioni"
L["Tracker_QuestCountDesc"] = "Mostra il numero di voci tracciate nell'intestazione di ogni sezione."
L["Tracker_QuestNumber"] = "Missione %d"
L["Tracker_TurnInColor"] = "Colore per la consegna"
L["Tracker_TurnInColorDesc"] = "Mostra in verde i titoli delle missioni pronte da consegnare."
L["Tracker_Wowhead"] = "Link a Wowhead"
L["Tracker_WowheadDesc"] = "Aggiunge \"Link a Wowhead\" al menu del clic destro delle missioni nel tracciamento obiettivi e nel diario delle missioni."
L["Tracker_WowheadHint"] = "Ctrl+C per copiare, Esc per chiudere"
L["Tracker_WowheadMenu"] = "Link a Wowhead"
L["Tutorial_Components"] = "Componenti modulari"
L["Tutorial_ComponentsText"] = "RealUI è formato da addon separati: barre delle azioni, barre dei nomi, borse, descrizioni, tracciamento delle missioni e altro.\n\n• Attiva o disattiva ognuno in |cffffcc00/realadv|r > Componenti.\n• Disattivane uno se preferisci un altro addon per lo stesso compito.\n• Una modifica qui richiede di ricaricare l'interfaccia."
L["Tutorial_Finish"] = "Tutorial completato!"
L["Tutorial_FinishText"] = "Alcune cose da provare per prime:\n\n• Spunta \"%s\" sulla barra di |cffffcc00/realui|r per trascinare i riquadri dell'HuD. Togli la spunta quando hai finito.\n• |cffffcc00/rab bind|r: punta un pulsante d'azione e premi un tasto per assegnarlo.\n• |cffffcc00/realui display|r: scala dell'interfaccia e dimensione del testo per il tuo schermo.\n\n|cffffcc00/tutorial|r riapre questa finestra, |cffffcc00/tutorial help|r mostra altri comandi."
L["Tutorial_Help"] = "Consigli per la configurazione"
L["Tutorial_HelpText"] = "• |cffffcc00/realui setup|r: ripetere la configurazione iniziale.\n• |cffffcc00/realui display|r: scala dell'interfaccia e dimensione del testo per il tuo schermo.\n• |cffffcc00/realui newdefaults|r: vedere i valori predefiniti cambiati e scegliere quelli che vuoi.\n• |cffffcc00/realui editmode reset|r: ricreare i due layout di RealUI della modalità Modifica.\n• |cffffcc00/realui reset|r: ricominciare da capo; chiede che cosa ripristinare.\n• |cffffcc00/rab|r e |cffffcc00/rnp|r: impostazioni delle barre delle azioni e delle barre dei nomi.\n• |cffffcc00/rab bind|r: assegnare i tasti puntando un pulsante.\n• |cffffcc00/rl|r: ricaricare l'interfaccia."
L["Tutorial_Interface"] = "Panoramica dell'interfaccia"
L["Tutorial_InterfaceText"] = "• L'HuD attorno al tuo personaggio mostra te e il tuo bersaglio: salute, risorsa, barre di lancio, benefici e penalità.\n• Le barre delle azioni sono sotto l'HuD e sul lato dello schermo.\n• La barra informativa corre lungo il bordo inferiore: orologio, integrità, valute e altro. Punta un blocco per vedere i dettagli.\n• La minimappa è nell'angolo in alto a sinistra."
L["Tutorial_Layouts"] = "Layout"
L["Tutorial_LayoutsText"] = "RealUI ha due layout: %s e %s.\n\n• Il layout cambia con la tua specializzazione.\n• Ogni layout conserva le proprie posizioni e dimensioni, quindi regola quello che stai usando.\n• |cffffcc00/layoutswitch 1|r e |cffffcc00/layoutswitch 2|r lo cambiano a mano."
L["Tutorial_Welcome"] = "Ti diamo il benvenuto in RealUI!"
L["Tutorial_WelcomeText"] = "RealUI sostituisce gran parte dell'interfaccia di gioco. Due comandi ne aprono le impostazioni:\n\n• |cffffcc00/realui|r apre la barra delle impostazioni. Ogni icona apre la sua pagina.\n• |cffffcc00/realadv|r apre la finestra con tutte le impostazioni. La pagina \"Panoramica\" dice dove si trova ogni cosa.\n\nQuasi tutte le modifiche si vedono subito. Se una richiede di ricaricare, RealUI lo chiede quando chiudi la finestra."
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
