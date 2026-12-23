local _, private = ...

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L

if RealUI.locale == "esES" then

-- cf-localization: locale="esES", format="lua_additive_table", handle-unlocalized="comment"
L["ActionBars_ActionBarsDesc"] = "Modifica la posición y tamaño de las barras de acción."
L["ActionBars_BarPlacementDesc"] = "|cffffcc00HuD Layout|r: las barras 1-5 se colocan con \"Centro\", \"Lados\", \"Invertir el orden de las barras\" y \"Barras superiores: vertical\", y siguen al HuD.\n\n|cffffcc00Free|r: colocas tú cada una de las barras 1-5 y se quedan donde las pongas. El primer cambio a \"Free\" deja cada barra donde está; al volver, regresan a \"HuD Layout\" y se guardan tus posiciones para el próximo cambio a \"Free\"."
L["ActionBars_BarsOff"] = "Atenuado porque RealUI ActionBars no está en ejecución, así que no hay barras que colocar."
L["ActionBars_Center"] = "Centro"
L["ActionBars_CenterDesc"] = "Ajusta la posición centrada de las tres barras de acción."
L["ActionBars_CenterOption"] = "%d centro - %d abajo"
L["ActionBars_EAB"] = "Botón de acción extra"
L["ActionBars_FreeLayoutNote"] = "\"Centro\", \"Lados\", \"Invertir el orden de las barras\" y \"Barras superiores: vertical\" conservan sus valores y se aplican de nuevo cuando \"Bar Placement\" vuelve a \"HuD Layout\"."
L["ActionBars_FreeOnly"] = "Los botones de restablecer y copiar están atenuados mientras \"Bar Placement\" sea \"HuD Layout\": actúan sobre las posiciones de \"Free\"."
L["ActionBars_Move"] = "Mover"
L["ActionBars_MoveDesc"] = [=[
Marque para permitir que RealUI controle la posición del %s.]=]
L["ActionBars_NagaBar"] = "Barra 6 (Razer Naga)"
L["ActionBars_NagaBarDesc"] = "Activa o desactiva la barra de acción 6 en ambos diseños: 12 botones en 4 filas de 3, para un Razer Naga u otro ratón con muchos botones laterales. Está justo a la derecha de las barras de acción centrales hasta que la muevas. Las barras 7 y 8 son barras adicionales con su propio interruptor en esta página."
L["ActionBars_NagaBarElsewhere"] = "Se activa o desactiva con \"%s\" en la pestaña \"Diseño\"."
L["ActionBars_NagaBarWizard"] = "%s, 4 filas de 3 botones"
L["ActionBars_OrderDown"] = "Barras 1-2-3"
L["ActionBars_OrderUp"] = "Barras 3-2-1"
L["ActionBars_Pet"] = "Barra de mascota"
L["ActionBars_ReverseOrder"] = "Invertir el orden de las barras"
L["ActionBars_ReverseOrderDesc"] = "Apila las barras principales como 3-2-1 desde arriba, con la barra 1 abajo del todo, en lugar de 1-2-3."
L["ActionBars_ShowDoodads"] = "Mostrar Dooads"
L["ActionBars_ShowDoodadsDesc"] = "Mostrar Dooads para indicar la posicion de la mascota y las barras de estancia"
L["ActionBars_Sides"] = "Lados"
L["ActionBars_SidesDesc"] = "Ajustar la localización de las dos barras de acciones laterales"
L["ActionBars_SidesOption"] = "%d Izquierda - %d Derecha"
L["ActionBars_Stance"] = "Barra de estados"
L["ActionBars_TopVertical"] = "Barras superiores: vertical"
L["Alert_CantOpenInCombat"] = "No se puede abrir la configuración de RealUI mientras estés en combate."
L["Alert_CombatLockdown"] = "Bloquear en combate"
--[[Translation missing --]]
--[[ L["Alert_WaitCombatLockdown"] = "Combat restrictions are active. The UI will be updated when out of combat."--]] 
L["Appearance_AddonMissing"] = "Un aspecto está atenuado cuando su addon no está instalado."
L["Appearance_ButtonColor"] = "Color del botón"
L["Appearance_ClassColorHealth"] = "Colorear Salud por Clase"
L["Appearance_ClassColorNames"] = "Colorear Nombres por Clase"
L["Appearance_ColorMode"] = "Modo de color"
L["Appearance_ColorModeHDR"] = "Modo de color: HDR"
L["Appearance_ColorUnchanged"] = "Restablecer está atenuado en un color que no has cambiado: ya sigue el modo de color."
L["Appearance_ConfigBar"] = "la barra que abre /realui"
L["Appearance_FrameColor"] = "Color del frame"
L["Appearance_HighRes"] = "Sube resolución"
L["Appearance_HighResDesc"] = "Esto dobla la actual scala del UI para hacer que los elementos de la interfaz sean más fáciles de ver.\\n\\nNota: Solo se recomienda cuando se utiliza una pantalla con una resolución vertical de 1440 px o más."
L["Appearance_ModScale"] = "Escala de la barra de información y la de configuración"
L["Appearance_ModScaleDesc"] = "El tamaño de estas dos, además de la escala de la interfaz. No cambia nada más.\n\n%s"
L["Appearance_Pixel"] = "Pixel perfecto"
L["Appearance_PixelDesc"] = "Establece la escala de la interfaz de usuario para que un píxel del juego coincida con los píxeles de la pantalla física."
L["Appearance_PixelLocksScale"] = "\"Escalado Personalizado de la Interfaz de Usuario\" está atenuado mientras \"Pixel perfecto\" esté activado, porque entonces la escala se calcula a partir de tu pantalla."
L["Appearance_Skins"] = "Diseños"
L["Appearance_StripeOpacity"] = "Opacidad de la línea"
L["Appearance_UIScale"] = "Escalado Personalizado de la Interfaz de Usuario"
L["Appearance_UIScaleDesc"] = "Establece una escala de interfaz de usuario personalizada (% .2f -% .2f). Nota: los elementos de la interfaz de usuario pueden perder nitidez."
L["Appearance_WorldMapSkin"] = "Aplicar aspecto al mapa del mundo"
L["Appearance_WorldMapSkinDesc"] = "Dibuja el mapa del mundo con el estilo de RealUI. Desmárcalo si ves errores de los marcadores del mapa (\"acción bloqueada\", SetPassThroughButtons): el mapa de Blizzard no los tiene. Las coordenadas se muestran en ambos casos."
--[[Translation missing --]]
--[[ L["BindingsReminder"] = "Bindings Reminder"--]] 
--[[Translation missing --]]
--[[ L["BindingsReminderDesc"] = "Shows a visual reminder of what actions are bound to each key."--]] 
L["CastBars"] = "Barras de casteo"
L["CastBars_Bottom"] = "Debajo"
L["CastBars_BottomDesc"] = "El Nombre y la duración se muestran debajo de las barras de casteo."
L["CastBars_CenterHorizontally"] = "Centrar horizontalmente"
L["CastBars_CenterHorizontallyDesc"] = "Ancla esta barra de casteo a la pantalla, centrada de izquierda a derecha. Su altura no cambia."
L["CastBars_Inside"] = "Dentro"
L["CastBars_InsideDesc"] = "El nombre y la duración se muestran a la izquierda para el jugador y a la derecha para el objetivo."
L["CastBars_ShowGCD"] = "Mostrar el tiempo de reutilización global"
L["CastBars_ShowGCDDesc"] = "Muestra el tiempo de reutilización global en la barra de casteo."
L["CastBars_ShowSwing"] = "Mostrar el temporizador de golpes"
L["CastBars_ShowSwingDesc"] = "Muestra el temporizador de tus golpes cuerpo a cuerpo (y a distancia, para cazadores) como barras finas junto a la barra de casteo. Sustituye al temporizador de Blizzard mientras esté activado."
--[[Translation missing --]]
--[[ L["Chat"] = "Chat"--]] 
--[[Translation missing --]]
--[[ L["Chat_ClassColor"] = "Class colored names"--]] 
--[[Translation missing --]]
--[[ L["Chat_ClassColorDesc"] = "Show player names in their class color."--]] 
L["Clock_CalenderInvites"] = "Invitaciones pendientes:"
L["Clock_Date"] = "Fecha"
L["Clock_ShowCalendar"] = "<Click> Abrir calendario"
L["Clock_ShowTimer"] = "<Alt+Click> Abre ajustes del reloj"
L["CombatFade"] = "Desvanecimiento en combate"
L["CombatFade_Desc"] = "Cambia automáticamente la opacidad de un frame basandose en el estado de combate, salud y estado del objetivo."
L["CombatFade_HarmTarget"] = "Objetivo atacable"
L["CombatFade_Hurt"] = "Herir"
L["CombatFade_InCombat"] = "En combate"
L["CombatFade_NoCombat"] = "Fuera de combate"
L["CombatFade_Off"] = "Los controles de opacidad están atenuados mientras el desvanecimiento en combate esté desactivado."
L["CombatFade_Target"] = "Objetivo seleccionado"
--[[Translation missing --]]
--[[ L["CombatText"] = "Combat Text"--]] 
L["CombatText_Blizzard"] = "Texto de combate flotante de Blizzard"
L["CombatText_BlizzardDamage"] = "Números de daño sobre tu objetivo"
L["CombatText_BlizzardDamageDesc"] = "Muestra los números de Blizzard del daño que haces, sobre la unidad que golpeas."
L["CombatText_BlizzardHealing"] = "Números de sanación sobre tu objetivo"
L["CombatText_BlizzardHealingDesc"] = "Muestra los números de Blizzard de la sanación que haces, sobre la unidad que sanas."
L["CombatText_BlizzardNameplates"] = "Números de daño en las placas de nombre"
L["CombatText_BlizzardNameplatesDesc"] = "Muestra los números de daño grandes de Blizzard en las placas de nombre enemigas."
L["CombatText_BlizzardNote"] = "El texto de combate flotante integrado de Blizzard. Desactívalos para ver solo el texto de combate de RealUI."
L["CombatText_BlizzardSelf"] = "Texto de combate sobre tu personaje"
L["CombatText_BlizzardSelfDesc"] = "Muestra el texto de Blizzard del daño y la sanación que recibes, sobre tu personaje."
L["CombatText_FontFace"] = "Fuente"
L["CombatText_FontSize"] = "Tamaño de la fuente"
--[[Translation missing --]]
--[[ L["CombatText_MergeHits"] = " [%d Hits]"--]] 
L["Control_AddonControl"] = "Controlar AddOn"
L["Control_Layout"] = "Controlar diseño"
L["Control_LayoutDesc"] = "Permite a RealUI controlar las opciones de diseño de %s."
L["Control_Position"] = "Controlar posición"
L["Control_PositionDesc"] = "Permite a RealUI controlar la posición de %s."
L["Currency_Cycle"] = "<Click> Abrir lista actual, <Alt+Click> Ciclo de moneda mostrada"
L["Currency_EraseData"] = "<Alt+Click>Borrar datos de caracteres resaltados"
L["Currency_TotalMoney"] = "Dinero total en el reino:"
L["Currency_UpdatedAbbr"] = "Act."
L["DoReloadUI"] = "Es necesario recargar el UI para que los cambios se hagan efectivos. ¿Recargar ahora?"
L["DragFramesDesc"] = "Permite mover libremente las ventanas estándar de la interfaz. Para desactivarlo hay que recargar la interfaz."
L["EditMode_NotReady"] = "Los diseños del modo Edición de RealUI |cffff4444no están listos|r, así que los dos controles de abajo están atenuados. Recarga la interfaz para volver a intentarlo."
L["EventNotifier_EnabledDesc"] = "Muestra avisos de invitaciones del calendario, eventos de hermandad y enemigos raros en el minimapa. Al activarlo aquí, el calendario se comprueba por primera vez tras la próxima pantalla de carga."
L["Extras_LootMissing"] = "\"Instant loot\" está atenuado porque el módulo de botín de RealUI no se ha cargado."
L["Fonts"] = "Fuentes"
L["Fonts_Chat"] = "Fuente del chat"
L["Fonts_ChatDesc"] = "Esta fuente se utiliza para la ventana de chat y ocasionalmente números."
L["Fonts_Crit"] = "Fuente de críticos y avisos"
L["Fonts_Header"] = "Fuente del encabezado"
L["Fonts_HeaderDesc"] = "Esta fuente se utiliza principalmente para títulos y encabezados."
L["Fonts_Normal"] = "Fuente normal"
L["Fonts_NormalDesc"] = "Esta fuente se utiliza para la mayoría de la UI, como descripciones emegergentes, misiones y objetivos."
L["General_AccountDefaultUsed"] = "\"Use the account default\" está atenuado porque ya se usa el valor predeterminado de la cuenta."
--[[Translation missing --]]
--[[ L["General_AnchorPoint"] = "Anchor Point"--]] 
L["General_AnchorTo"] = "Anclar a"
L["General_AnchorToCastBarDesc"] = "Ancla esta barra de casteo a la pantalla o fíjala a un marco de unidad para que lo siga.\n\nCuando está fijada, los desplazamientos de abajo se miden desde el marco de unidad y no desde la pantalla."
L["General_AnchorToResourceDesc"] = "Ancla el recurso de clase a la pantalla o fíjalo a un marco de unidad para que lo siga.\n\nCuando está fijado, los desplazamientos de abajo se miden desde el marco de unidad y no desde la pantalla."
L["General_AnchorToScreen"] = "Pantalla"
L["General_AnchorToUnitDesc"] = "Fija este marco a un marco de unidad para que lo siga, o déjalo en la pantalla.\n\nSugerido: |cff00ff00%s|r.\n\nEste marco ya empieza colocado respecto a %s, pero ese vínculo se pierde en cuanto se arrastra. Fijarlo lo recupera de forma permanente: el desplazamiento se guarda respecto al ancla, así que el marco la sigue se mueva el que se mueva.\n\nCuando está fijado, los desplazamientos X/Y de arriba dejan de aplicarse. Arrastra el marco para afinar; se guarda como un desplazamiento desde el ancla."
L["General_Debug"] = "Depuración"
L["General_DebugDesc"] = "Proporciona información adicional de depuración"
L["General_Enabled"] = "Habilitado"
L["General_EnabledDesc"] = "Habilita/Deshabilita %s"
L["General_InvalidParent"] = "El marco principal establecido para %s no existe. Escriba /realadv y vaya a %s -> %s para establecer un nuevo padre."
L["General_Lock"] = "Bloqueado"
L["General_LockDesc"] = "Desmárcalo para moverlo con el ratón. No se guarda: tras recargar vuelve a estar bloqueado."
L["General_LockedBy"] = "Atenuado mientras \"%s\" esté desactivado."
L["General_LockedByPage"] = "Atenuado mientras %s esté desactivado. Marca \"Habilitado\" en la parte superior de esta página para activarlo."
L["General_NeedsReload"] = "Requiere recargar la interfaz para que surta efecto."
L["General_NoteParent"] = "Para encontrar el nombre de un marco, escriba / fstack y desplace el mouse sobre el marco que desea adjuntar. Use ALT para ciclar el área resaltada en verde"
L["General_NoteReload"] = "Nota: será necesario recargar la UI (/rl) para que los cambios surtan efecto."
L["General_NothingDragged"] = "\"%s\" está atenuado porque este marco no se ha movido a mano."
L["General_Position"] = "Posición"
L["General_Positions"] = "Posiciones"
L["General_Tristatefalse"] = "|cffff0000Ignorado|r - Único - Varios"
L["General_Tristatenil"] = "Ignorado - Único - |cff00ff00Varios|r"
L["General_Tristatetrue"] = "Ignorado - |cff00ff00Único|r - Varios"
L["General_XOffset"] = "Desplazamiento X"
L["General_XOffsetDesc"] = "Desplazamiento en la dirección X (horizontal) desde el punto de anclaje dado."
L["General_YOffset"] = "Desplazamiento Y"
L["General_YOffsetDesc"] = "Desplazamiento en dirección Y (vertical) desde el punto de anclaje dado."
L["GuildFriend_WhisperInvite"] = "<Click> Enviar susurro, <Alt+Click> %s"
L["HuD_AlertHuDChangeSize"] = "Cambiar el tamaño de HuD puede alterar las posiciones de algunos elementos, por lo tanto, se recomienda verificar las posiciones de los elementos de la UI una vez aplicados los cambios."
L["HuD_EditModeDPSTank"] = "Diseño del modo Edición: DPS/Tanque"
L["HuD_EditModeDPSTankDesc"] = "El diseño del modo Edición que RealUI mantiene activo para las especializaciones de DPS y tanque. Predeterminado: RealUI."
L["HuD_EditModeHealing"] = "Diseño del modo Edición: Sanación"
L["HuD_EditModeHealingDesc"] = "El diseño del modo Edición que RealUI mantiene activo para las especializaciones de sanación. Predeterminado: RealUI-Healing."
L["HuD_Height"] = "Alto"
L["HuD_Horizontal"] = "HuD: horizontal"
L["HuD_HorizontalDesc"] = "Ajusta la posición horizontal de los marcos de unidad y de lo que esté fijado a ellos. Las barras de acción y los marcos de jefe y arena se quedan donde están."
L["HuD_ReattachDesc"] = "Los elementos que has arrastrado a mano dejan de seguir los controles \"HuD: vertical\" y \"Anchura de anclaje\" — se quedan donde los soltaste. Esto borra esas posiciones en el diseño actual para que los controles vuelvan a moverlos.\n\nNo afecta a las barras de casteo ni a los recursos de clase fijados a un marco de unidad, ni a las anclas de grupo y banda."
L["HuD_ReattachDone"] = "|cff30d0ffRealUI|r: %d elemento(s) del HuD vinculado(s) de nuevo a los controles de posición."
L["HuD_ReattachUndone"] = "|cff30d0ffRealUI|r: %d posición(es) puesta(s) a mano restaurada(s)."
L["HuD_ReverseBars"] = "Dirección de la barra inversa"
L["HuD_ShowElements"] = "Vista previa de los marcos"
L["HuD_Uninterruptible"] = "Ininterrumpible"
L["HuD_UseLarge"] = "Usar HuD grande"
L["HuD_UseLargeDesc"] = "Aumenta el tamaño de los elementos clave del HuD (Marcos de unidades, etc)."
L["HuD_Vertical"] = "HuD: vertical"
L["HuD_VerticalDesc"] = "Ajusta la posición vertical de todo el HuD"
L["HuD_Width"] = "Ancho"
L["Infobar"] = "Barra de información"
--[[Translation missing --]]
--[[ L["Infobar_AllBlocks"] = "All Blocks"--]] 
L["Infobar_BackgroundOpacity"] = "Opacidad del fondo"
L["Infobar_BackgroundOpacityDesc"] = "Lo opaco que es el fondo de la barra de información."
L["Infobar_BlockGap"] = "Interespaciado"
L["Infobar_BlockGapDesc"] = "Cantidad de espacio entre cada bloque."
L["Infobar_BlockLocked"] = "\"Mostrar etiqueta\" y \"Mostrar icono\" están atenuados en un bloque que está desactivado."
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_Lock"] = "Bloquear la barra de información"
L["Infobar_LockDesc"] = "Desmárcalo para mover los bloques de la barra de información con el ratón. No se guarda: tras recargar vuelve a estar bloqueada."
L["Infobar_NoProgress"] = "Los dos interruptores de las barras de estado están atenuados mientras el bloque de progreso de abajo esté desactivado."
L["Infobar_ShowIcon"] = "Mostrar icono"
L["Infobar_ShowLabel"] = "Mostrar etiqueta"
L["Infobar_ShowStatusBar"] = "Mostrar barra de estado"
--[[Translation missing --]]
--[[ L["Infobar_ShowStatusBarDesc"] = "Show the progress watch status bars."--]] 
L["Install"] = "PULSE PARA INSTALAR"
--[[Translation missing --]]
--[[ L["Install_UseHighRes"] = "Enable high resolution scaling"--]] 
--[[Translation missing --]]
--[[ L["Install_UseHighResDec"] = "Set up RealUI using 2x UI Scaling so that UI elements are easier to see on a high resolution display."--]] 
L["Install_WizardMayReset"] = "|cffffcc00⚠|r El asistente de instalación puede restablecer este ajuste durante la primera configuración o una actualización."
--[[Translation missing --]]
--[[ L["Inventory"] = "Inventory"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilter"] = "Create a new filter bag"--]] 
--[[Translation missing --]]
--[[ L["Inventory_AddFilterDesc"] = "New filter bags cannot share a name with an existing one. They are not case sensitive."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Duplicate"] = "A filter with this name already exists."--]] 
L["Inventory_FilterLocked"] = "La posición de un filtro y sus botones para subirlo y bajarlo están atenuados mientras ese filtro esté desactivado."
--[[Translation missing --]]
--[[ L["Inventory_MaxHeight"] = "Max Height"--]] 
--[[Translation missing --]]
--[[ L["Inventory_MaxHeightDesc"] = "The height at which Inventory will create a new column, as a percentage of screen height."--]] 
--[[Translation missing --]]
--[[ L["Inventory_Restack"] = "Re-stack Items"--]] 
--[[Translation missing --]]
--[[ L["Inventory_SellJunk"] = "Auto Sell Junk"--]] 
L["Inventory_SellJunkDesc"] = "Vende lo que hay en la bolsa de basura cuando hablas con un comerciante."
L["Layout_ApplyOOC"] = "El diseño cambiará cuando dejes de estar en combate."
L["Layout_DPSTank"] = "DPS/Tanque"
L["Layout_Healing"] = "Sanación"
L["Layout_Layout"] = "Diseño"
L["Layout_Link"] = "Diseño de los enlaces"
L["Layout_LinkDesc"] = "Mantiene iguales el lugar y el tamaño del HuD en los diseños DPS/Tanque y Sanación: \"HuD: vertical\" y \"HuD: horizontal\", \"Barras superiores: vertical\" de las barras de acción, la \"Anchura de anclaje\" de los marcos de unidad, la posición de los marcos de jefe y el tamaño del HuD. Al activarlo se copian todas las posiciones guardadas del diseño actual al otro. Todo lo demás sigue siendo de cada diseño.\n\n|cffffcc00Toda la cuenta:|r este ajuste se aplica a todos los personajes, porque comparten los dos perfiles de diseño en los que escribe. |cff808080/realui resetchar|r no lo borra."
L["Minimap_GathererMissing"] = "\"Gatherer toggle\" está atenuado porque el addon Gatherer no está instalado."
L["Minimap_HideAddonBox"] = "Ocultar el cuadro de addons"
L["Minimap_HideAddonBoxDesc"] = "Oculta el cuadro de addons del minimapa mientras el bloque de addons de la barra de información esté activado. Desmárcalo para ver ambos."
L["Minimap_HideDiel"] = "Ocultar el indicador de día y noche"
L["Minimap_HideDielDesc"] = "Oculta el indicador de día y noche del minimapa mientras el reloj de la barra de información lo muestre como icono. Desmárcalo para ver ambos."
L["MirrorBar_EnabledDesc"] = "Sustituye las barras de respiración, cansancio y fingir muerte de Blizzard por las de RealUI. Al desactivarlo hay que recargar la interfaz para recuperar las barras de Blizzard."
L["Misc_SpellAlertsDesc"] = "Modificar la posición y el tamaño de las alertas de hechizo."
L["Misc_SpellAlertsScaleDesc"] = "Ajusta el tamaño de las alertas de hechizo alrededor de tu personaje."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Pages_AroundCharacter"] = "Alrededor de tu personaje"
L["Pages_Auras"] = "Auras"
L["Pages_AurasOff"] = "Los marcos de beneficios y perjuicios de Blizzard, arriba a la derecha de la pantalla, muestran los tuyos. Los marcos de objetivo, foco, objetivo del objetivo, jefe y arena no muestran auras."
L["Pages_BuildError"] = "No se ha podido crear esta página por un error en %s."
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "Placas de nombre"
L["Pages_NotInstalled"] = "%s no está instalado."
L["Pages_Off"] = "%s está desactivado. Actívalo en la página \"Components\" o en la lista de addons y recarga."
L["Pages_RealUI"] = "El propio RealUI"
L["Pages_RestOfScreen"] = "El resto de la pantalla"
L["Pages_StandingDown"] = "%s se mantiene al margen porque otro addon hace su trabajo. Desactiva ese addon en la lista de addons y recarga para usarlo."
L["Pages_Tracker"] = "Seguimiento de objetivos"
L["Patch_DoApply"] = "Se ha aplicado un parche, la interfaz de usuario debe volver a cargarse para que los cambios surtan efecto."
L["Patch_MiniPatch"] = "Mini parche RealUI"
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_NothingToDelete"] = "\"Delete Profile\" está atenuado porque no hay ningún perfil que borrar: RealUI, RealUI-Healing y los perfiles en uso se conservan siempre."
L["Progress"] = "Indicador de progreso"
L["Progress_Cycle"] = "<Alt+Click> Pantalla de ciclo"
L["Progress_OpenArt"] = "<Click> Abrir artefacto equipado"
L["Progress_OpenHonor"] = "<Click> Abrir talentos de honor"
L["Progress_OpenRep"] = "<Click> Abrir lista de facción"
L["Raid_30Width"] = "Ancho de 30 jugadores"
L["Raid_40Width"] = "Ancho de 40 jugadores"
L["Raid_LargeGroup"] = "Grupos grandes"
L["Raid_LargeGroupDesc"] = "Usa grupos horizontales mientras estés en grupos grandes como bandas o campos de batalla."
L["Raid_ShowSolo"] = "Mostrar cuando estés solo"
L["Raid_SmallGroup"] = "Grupos pequeños"
L["Raid_SmallGroupDesc"] = "Usa grupos horizontales en pequeños grupos como mazmorras o arenas"
L["Reset_Confirm"] = "¿Estás seguro de que deseas reiniciar RealUI?"
L["Reset_SettingsLost"] = "Se perderán todos los ajustes del usuario."
L["Resource"] = "Recurso de clase"
L["Resource_Gap"] = "Espaciado"
L["Resource_GapDesc"] = "La distancia entre cada %s."
--[[Translation missing --]]
--[[ L["Resource_HeightDesc"] = "Adjust the height of the resource anchor."--]] 
L["Resource_HideUnused"] = "Esconder %s sin usar"
L["Resource_HideUnusedDesc"] = "Mostrar solo las %s que tienes."
L["Resource_Reverse"] = "Orientación inversa"
L["Resource_ReverseDesc"] = "Invertir la orientación de la pantalla %s."
--[[Translation missing --]]
--[[ L["Resource_WidthDesc"] = "Adjust the width of the resource anchor."--]] 
L["Scope_Account"] = "todos los personajes de esta cuenta, en ambos diseños."
L["Scope_Appearance"] = "el perfil de Skins en uso. Todos los personajes comparten uno, salvo que lo vincules al diseño en la página \"Profiles\". Los ajustes que se guardan en otro sitio lo indican."
L["Scope_Character"] = "este personaje."
L["Scope_Class"] = "todos tus personajes de esta clase, en ambos diseños. \"Habilitado\" se guarda solo para el diseño %s."
L["Scope_ControlAccount"] = "Se guarda para todos los personajes."
L["Scope_ControlCharacter"] = "Se guarda solo para este personaje."
L["Scope_ControlMinimap"] = "Se guarda según indica \"Position Scope\", más arriba."
L["Scope_ControlPerLayout"] = "Se guarda por diseño."
L["Scope_Extras"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. Los interruptores marcados como \"Account-wide\" se guardan para todos los personajes."
L["Scope_Frames"] = "Frame Mover: el diseño %s, para todos los personajes que lo usan. Modo Edición: este personaje. Marcos arrastrables: todos los personajes."
L["Scope_HuD"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. El diseño y los dos diseños del modo Edición se guardan para este personaje; la vinculación de diseños, para todos."
L["Scope_Inventory"] = "todos los personajes de esta cuenta, en ambos diseños. El lugar al que arrastras las bolsas se guarda para este personaje."
L["Scope_Layout"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos."
L["Scope_LayoutMixed"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. Los ajustes que se guardan en otro sitio lo indican."
L["Scope_Minimap"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. El lugar del minimapa se guarda aparte: consulta la pestaña \"Position\"."
L["Scope_Overview"] = "aquí, nada. Todas las demás páginas empiezan con una línea como esta; más abajo se explica qué significan las palabras."
L["Scope_Profiles"] = "todos los personajes comparten los perfiles. El perfil que usa cada especialización y los interruptores de vínculo se guardan para este personaje."
L["Scope_SavedFor"] = "|cffffcc00Se guarda para:|r %s"
L["Scope_Systems"] = "interruptores de módulos y monitor de rendimiento: el diseño %s, para todos los personajes que lo usan. GC Mode: con el perfil de Skins, para todos los personajes salvo que esté vinculado al diseño."
L["Slash_Profile"] = "|cFFBB0000¡El perfil de la CPU está habilitado!|r Para deshabilitarlo teclee: |cFF8080FF/cpuProfiling|r"
L["Slash_RealUI"] = "Escriba %s para configurar el estilo de la interfaz de usuario, las posiciones y la configuración."
L["Slash_Taint"] = "|cFFBB0000¡El log taint está habilitado!|r Para deshabilitarlo teclee: |cFF8080FF/taintLogging|r"
--[[Translation missing --]]
--[[ L["Spec_ChangeGear"] = "<Right+Click> Cycle equip sets, <Alt+Right+Click> Unassign equip set"--]] 
L["Spec_ChangeSpec"] = "<Click> Cambiar especialización, <Alt+Click> cambiar especialización de botín\\n<Right+Click> rotar conjuntos de equipo, <Alt+Right+Click> desasignar conjuntos de equipo"
L["Spec_Open"] = "<Click> Abre la ventana de talentos"
--[[Translation missing --]]
--[[ L["Spec_SpecChanger"] = "Spec Changer"--]] 
L["Start"] = "Iniciar"
L["Start_Config"] = "Configuración de RealUI"
L["Sys_AverageAbbr"] = "Med"
L["Sys_CurrentAbbr"] = "Act"
L["Sys_Stat"] = "Estadística"
L["Sys_SysInfo"] = "Información del sistema"
L["Systems_ModuleActionBars"] = "Diseño de las barras de acción"
L["Systems_ModuleCooldownCount"] = "Contador de reutilización"
L["Systems_ModuleEventNotifier"] = "Avisos de eventos"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleLoot"] = "Ventanas de botín"
L["Systems_ModuleSpellAlerts"] = "Alertas de hechizo"
L["Systems_ModuleWorldMarker"] = "Botones de marcadores del mundo"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorOff"] = "\"Side\" y los desplazamientos están atenuados mientras \"Anchor to Cursor\" esté desactivado."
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
L["Tweaks_UITweaks"] = "Ajustes de UI"
L["Tweaks_UITweaksDesc"] = "Pequeños ajustes funcionales para la interfaz de usuario predeterminada"
L["UnitFrames_AltBarStyle"] = "Estilo de barra alternativo"
L["UnitFrames_AltBarStyleDesc"] = "Usa un primer plano oscuro que se encoge y deja ver una barra de fondo de color. Si está desactivado, las barras usan el relleno normal de color sólido."
L["UnitFrames_AnchorWidth"] = "Anchura de anclaje"
L["UnitFrames_AnchorWidthDesc"] = "La cantidad de espacio entre el marco del jugador y el marco del objetivo."
L["UnitFrames_AnnounceChatDesc"] = "Canal de chat usado para los mensajes de abalorio."
L["UnitFrames_AnnounceTrink"] = "Mensajes de avalorio"
L["UnitFrames_AnnounceTrinkDesc"] = "Mostrar los mensajes de abalorio enemigos en el chat."
L["UnitFrames_AurasElsewhere"] = "Los beneficios y perjuicios de este marco se configuran en la página \"Auras\"."
L["UnitFrames_BackgroundColor"] = "Color del fondo"
L["UnitFrames_BackgroundOpacity"] = "Opacidad del fondo"
L["UnitFrames_BarStyle"] = "Estilo de barra"
L["UnitFrames_BossAltPowerOnly"] = "Barra de poder solo con poder alternativo"
L["UnitFrames_BossAltPowerOnlyDesc"] = "Oculta la barra de poder del jefe salvo que el encuentro use poder alternativo. Si está desactivado, el maná del jefe sigue visible en combates de drenaje o interrupción."
L["UnitFrames_BossArenaHorizontal"] = "Jefe y arena: horizontal"
L["UnitFrames_BossArenaVertical"] = "Jefe y arena: vertical"
L["UnitFrames_BossCastBars"] = "Mostrar barras de casteo"
L["UnitFrames_BossCastBarsDesc"] = "Una barra de casteo bajo cada marco de jefe. Se tiñe de rojo oscuro mientras el hechizo no se pueda interrumpir."
L["UnitFrames_BossHighlight"] = "Resaltar el objetivo actual"
L["UnitFrames_BossHighlightDesc"] = "Un borde alrededor del marco del jefe que tengas como objetivo."
L["UnitFrames_BossNearTarget"] = "Los dos controles están atenuados porque los marcos están junto al marco de tu objetivo. Funcionan con \"Screen edge\"."
L["UnitFrames_BossNothingDragged"] = "\"Reset position\" está atenuado porque no has arrastrado estos marcos."
L["UnitFrames_BossUseDefaultDesc"] = "Borra la elección hecha arriba en este perfil, para que los marcos de jefe y arena sigan el valor predeterminado de la cuenta. Atenuado mientras no se elija nada aquí."
--[[Translation missing --]]
--[[ L["UnitFrames_BuffCount"] = "Buff Count"--]] 
L["UnitFrames_CellHeight"] = "Altura de la celda"
L["UnitFrames_CellWidth"] = "Anchura de la celda"
L["UnitFrames_ClassColorBackground"] = "Color de clase en el fondo"
L["UnitFrames_ClassColorForeground"] = "Color de clase en primer plano"
--[[Translation missing --]]
--[[ L["UnitFrames_DebuffCount"] = "Debuff Count"--]] 
L["UnitFrames_DebuffType"] = "Color por tipo de perjuicio"
L["UnitFrames_DebuffTypeDesc"] = "Un cuadradito en la esquina superior izquierda, coloreado según el tipo de perjuicio (magia, maldición, enfermedad, veneno), para cualquier perjuicio de esos tipos, no solo los que puedes disipar."
L["UnitFrames_DispelIcon"] = "Icono de perjuicio disipable"
L["UnitFrames_ForegroundColor"] = "Color del primer plano"
L["UnitFrames_ForegroundOpacity"] = "Opacidad del primer plano"
L["UnitFrames_FrameSize"] = "Tamaño del marco"
L["UnitFrames_Gap"] = "Interespaciado"
L["UnitFrames_GapDesc"] = "Distancia vertical entre cada unidad."
L["UnitFrames_Grid2"] = "Grid2 se encarga de los marcos de grupo. Los marcos de banda y grupo de RealUI están inactivos mientras esté activado, así que sus ajustes están atenuados."
L["UnitFrames_GroupNothingDragged"] = "\"Reset position\" está atenuado porque no has arrastrado estos marcos en este diseño."
L["UnitFrames_GroupPositionDesc"] = "Con las barras de acción: los marcos de banda y grupo quedan centrados entre tus barras de acción, las siguen cuando se mueven y crecen hacia ambos lados con la banda. Lado izquierdo: en el borde izquierdo de la pantalla. Se aplica al diseño actual. Una posición que hayas arrastrado a mano prevalece sobre esta elección hasta que la restablezcas."
L["UnitFrames_GroupsEnabledDesc"] = "Muestra los marcos de grupo y banda de RealUI."
L["UnitFrames_GroupSharedNote"] = "Los marcos de grupo y banda comparten estos ajustes de celda. Cada uno tiene su propia ancla: marca \"Vista previa de los marcos\" en la barra de /realui para arrastrarlos. Cada diseño conserva sus propias posiciones."
L["UnitFrames_GroupsOff"] = "Los controles de posición están atenuados mientras \"Habilitado\", más abajo, esté desactivado: no hay marcos de banda ni de grupo que colocar."
L["UnitFrames_GroupUseDefaultDesc"] = "Borra la elección hecha arriba en el diseño actual, para que los marcos de banda y grupo sigan el valor predeterminado de la cuenta. Atenuado mientras no se elija nada aquí."
L["UnitFrames_HealthBarColors"] = "Colores de las barras de salud (jugador, objetivo y jefe)"
L["UnitFrames_HealthPrediction"] = "Predicción de salud"
L["UnitFrames_HealthPredictionDesc"] = "Muestra las sanaciones entrantes, la absorción de daño y la absorción de sanación en las barras de salud."
L["UnitFrames_HealthTextColor"] = "Color del texto de salud"
L["UnitFrames_HealthTextColorReset"] = "Restablecer el color del texto de salud"
L["UnitFrames_HoTsOnly"] = "Solo HoTs y escudos"
L["UnitFrames_HoTsOnlyDesc"] = "Limita los iconos de la izquierda a una lista seleccionada de sanaciones en el tiempo y escudos, en lugar de todos tus beneficios."
--[[Translation missing --]]
--[[ L["UnitFrames_ModifierKey"] = "Modifier Key"--]] 
L["UnitFrames_MyBuffsCount"] = "Mis beneficios mostrados"
L["UnitFrames_MyBuffsCountDesc"] = "El máximo de tus beneficios que muestra una celda."
L["UnitFrames_MyBuffsIcon"] = "Icono de mis beneficios"
L["UnitFrames_NameTextColor"] = "Color del texto del nombre"
L["UnitFrames_NameTextColorReset"] = "Restablecer el color del texto del nombre"
L["UnitFrames_NPCAuras"] = "Mostrar auras de NPC"
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAurasDesc"] = "Show Buffs/Debuffs cast by NPCs."--]] 
L["UnitFrames_OutOfRangeOpacity"] = "Opacidad fuera de alcance"
L["UnitFrames_OutOfRangeOpacityDesc"] = "Lo opaca que es la celda de un jugador que está fuera de tu alcance."
L["UnitFrames_PartyRow"] = "Marcos de grupo en fila"
L["UnitFrames_PartyRowDesc"] = "Coloca los marcos de grupo en una fila en lugar de una columna, en ambos diseños (y en el perfil personalizado en uso, si lo hay)."
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAuras"] = "Show Player Auras"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_PlayerAurasDesc"] = "Show Buffs/Debuffs cast by you."--]] 
L["UnitFrames_PowerTextColor"] = "Color del texto de poder"
L["UnitFrames_PowerTextColorReset"] = "Restablecer el color del texto de poder"
L["UnitFrames_ReverseFillDesc"] = "Invierte la dirección de relleno de las barras de este marco."
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocus"] = "Click to set Focus"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_SetFocusDesc"] = "Set focus by click+modifier on a Unit Frame."--]] 
L["UnitFrames_Spacing"] = "Separación"
L["UnitFrames_StatusTextOutline"] = "Contorno del texto de estado"
L["UnitFrames_StatusTextOutline_Outline"] = "Contorno"
L["UnitFrames_StatusTextOutline_Shadow"] = "Sombra"
L["UnitFrames_StatusTextOutline_Thick"] = "Contorno grueso"
L["UnitFrames_StatusTextOutlineDesc"] = "Elige el contorno del texto de salud y poder."
L["UnitFrames_TextColors"] = "Colores del texto"
--[[Translation missing --]]
--[[ L["UnitFrames_Units"] = "Units"--]] 
L["Version"] = "Versión"
--[[Translation missing --]]
--[[ L["WorldMarker"] = "World Marker"--]] 
--[[Translation missing --]]
--[[ L["WorldMarker_Show"] = "Show the World Marker in..."--]] 
--[[Translation missing --]]
--[[ L["WorldMarkerDesc"] = "Quick access to World Markers"--]] 
-- cf-localization end
end
