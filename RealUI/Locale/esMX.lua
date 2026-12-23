local _, private = ...

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L

if RealUI.locale == "esMX" then

-- cf-localization: locale="esMX", format="lua_additive_table", handle-unlocalized="comment"
L["ActionBars_ActionBarsDesc"] = "Modifica la posición y el tamaño de las barras de acción"
L["ActionBars_BarPlacementDesc"] = "|cffffcc00HuD Layout|r: las barras 1-5 se colocan con \"Centrar\", \"Side bars\", \"Invertir el orden de las barras\" y \"Barras superiores: vertical\", y siguen al HuD.\n\n|cffffcc00Free|r: colocas tú cada una de las barras 1-5 y se quedan donde las pongas. El primer cambio a \"Free\" deja cada barra donde está; al volver, regresan a \"HuD Layout\" y se guardan tus posiciones para el próximo cambio a \"Free\"."
L["ActionBars_BarsOff"] = "Atenuado porque RealUI ActionBars no está en ejecución, así que no hay barras que colocar."
L["ActionBars_Center"] = "Centrar"
L["ActionBars_CenterDesc"] = "Ajusta el lugar de las tres barras de acción centrales"
L["ActionBars_CenterOption"] = "%d Centro - %d Fondo"
L["ActionBars_EAB"] = "Botón de Acción Extra"
L["ActionBars_FreeLayoutNote"] = "\"Centrar\", \"Side bars\", \"Invertir el orden de las barras\" y \"Barras superiores: vertical\" conservan sus valores y se aplican de nuevo cuando \"Bar Placement\" vuelve a \"HuD Layout\"."
L["ActionBars_FreeOnly"] = "Los botones de restablecer y copiar están atenuados mientras \"Bar Placement\" sea \"HuD Layout\": actúan sobre las posiciones de \"Free\"."
L["ActionBars_Move"] = "Mover %s"
--[[Translation missing --]]
--[[ L["ActionBars_MoveDesc"] = "Check to allow RealUI to control the position of the %s."--]] 
L["ActionBars_NagaBar"] = "Barra 6 (Razer Naga)"
L["ActionBars_NagaBarDesc"] = "Activa o desactiva la barra de acción 6 en ambos diseños: 12 botones en 4 filas de 3, para un Razer Naga u otro ratón con muchos botones laterales. Está justo a la derecha de las barras de acción centrales hasta que la muevas. Las barras 7 y 8 son barras adicionales con su propio interruptor en esta página."
L["ActionBars_NagaBarElsewhere"] = "Se activa o desactiva con \"%s\" en la pestaña \"Layout\"."
L["ActionBars_NagaBarWizard"] = "%s, 4 filas de 3 botones"
L["ActionBars_OrderDown"] = "Barras 1-2-3"
L["ActionBars_OrderUp"] = "Barras 3-2-1"
--[[Translation missing --]]
--[[ L["ActionBars_Pet"] = "Pet Bar"--]] 
L["ActionBars_ReverseOrder"] = "Invertir el orden de las barras"
L["ActionBars_ReverseOrderDesc"] = "Apila las barras principales como 3-2-1 desde arriba, con la barra 1 abajo del todo, en lugar de 1-2-3."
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
L["Appearance_AddonMissing"] = "Un aspecto está atenuado cuando su addon no está instalado."
--[[Translation missing --]]
--[[ L["Appearance_ButtonColor"] = "Button Color"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorHealth"] = "Class Colored Health"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorNames"] = "Class Colored Names"--]] 
L["Appearance_ColorMode"] = "Modo de color"
L["Appearance_ColorModeHDR"] = "Modo de color: HDR"
L["Appearance_ColorUnchanged"] = "Restablecer está atenuado en un color que no has cambiado: ya sigue el modo de color."
L["Appearance_ConfigBar"] = "la barra que abre /realui"
--[[Translation missing --]]
--[[ L["Appearance_FrameColor"] = "Frame Color"--]] 
--[[Translation missing --]]
--[[ L["Appearance_HighRes"] = "High Resolution"--]] 
--[[Translation missing --]]
--[[ L["Appearance_HighResDesc"] = "This will double the current UI Scale to make interface elements easier to see.\\n\\nNote: This is only recommended when using a display with a vertical resolution of 1440 px or larger."--]] 
L["Appearance_ModScale"] = "Escala de la Infobar y la de configuración"
L["Appearance_ModScaleDesc"] = "El tamaño de estas dos, además de la escala de la interfaz. No cambia nada más.\n\n%s"
--[[Translation missing --]]
--[[ L["Appearance_Pixel"] = "Pixel Perfect"--]] 
--[[Translation missing --]]
--[[ L["Appearance_PixelDesc"] = "Sets the scale of the UI so that an in-game pixel matches your physical screen's pixels."--]] 
L["Appearance_PixelLocksScale"] = "\"Custom UI Scale\" está atenuado mientras \"Pixel Perfect\" esté activado, porque entonces la escala se calcula a partir de tu pantalla."
--[[Translation missing --]]
--[[ L["Appearance_Skins"] = "Skins"--]] 
--[[Translation missing --]]
--[[ L["Appearance_StripeOpacity"] = "Stripe Opacity"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScale"] = "Custom UI Scale"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScaleDesc"] = "Set a custom UI scale (%.2f - %.2f). Note: UI elements may lose their sharp appearance."--]] 
L["Appearance_WorldMapSkin"] = "Aplicar aspecto al mapa del mundo"
L["Appearance_WorldMapSkinDesc"] = "Dibuja el mapa del mundo con el estilo de RealUI. Desmárcalo si ves errores de los marcadores del mapa (\"acción bloqueada\", SetPassThroughButtons): el mapa de Blizzard no los tiene. Las coordenadas se muestran en ambos casos."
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
L["CastBars_CenterHorizontally"] = "Centrar horizontalmente"
L["CastBars_CenterHorizontallyDesc"] = "Ancla esta barra de casteo a la pantalla, centrada de izquierda a derecha. Su altura no cambia."
--[[Translation missing --]]
--[[ L["CastBars_Inside"] = "Inside"--]] 
--[[Translation missing --]]
--[[ L["CastBars_InsideDesc"] = "Name and duration are displayed on the left for the player and on the right for the target."--]] 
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
L["CombatFade_Off"] = "Los controles de opacidad están atenuados mientras \"Combat Fade\" esté desactivado."
--[[Translation missing --]]
--[[ L["CombatFade_Target"] = "Target Selected"--]] 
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
L["DragFramesDesc"] = "Permite mover libremente las ventanas estándar de la interfaz. Para desactivarlo hay que recargar la interfaz."
L["EditMode_NotReady"] = "Los diseños del modo Edición de RealUI |cffff4444no están listos|r, así que los dos controles de abajo están atenuados. Recarga la interfaz para volver a intentarlo."
L["EventNotifier_EnabledDesc"] = "Muestra avisos de invitaciones del calendario, eventos de hermandad y enemigos raros en el minimapa. Al activarlo aquí, el calendario se comprueba por primera vez tras la próxima pantalla de carga."
L["Extras_LootMissing"] = "\"Instant loot\" está atenuado porque el módulo de botín de RealUI no se ha cargado."
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts_Chat"] = "Chat Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_ChatDesc"] = "This font is used for the chat box and occasionally numbers."--]] 
L["Fonts_Crit"] = "Fuente de críticos y avisos"
--[[Translation missing --]]
--[[ L["Fonts_Header"] = "Header Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_HeaderDesc"] = "This font is used primarily for titles and headers."--]] 
--[[Translation missing --]]
--[[ L["Fonts_Normal"] = "Normal Font"--]] 
--[[Translation missing --]]
--[[ L["Fonts_NormalDesc"] = "This font is used for most of the UI such as tooltips, quests, and objectives."--]] 
L["General_AccountDefaultUsed"] = "\"Use the account default\" está atenuado porque ya se usa el valor predeterminado de la cuenta."
--[[Translation missing --]]
--[[ L["General_AnchorPoint"] = "Anchor Point"--]] 
L["General_AnchorTo"] = "Anclar a"
L["General_AnchorToCastBarDesc"] = "Ancla esta barra de casteo a la pantalla o fíjala a un marco de unidad para que lo siga.\n\nCuando está fijada, los desplazamientos de abajo se miden desde el marco de unidad y no desde la pantalla."
L["General_AnchorToResourceDesc"] = "Ancla el recurso de clase a la pantalla o fíjalo a un marco de unidad para que lo siga.\n\nCuando está fijado, los desplazamientos de abajo se miden desde el marco de unidad y no desde la pantalla."
L["General_AnchorToScreen"] = "Pantalla"
L["General_AnchorToUnitDesc"] = "Fija este marco a un marco de unidad para que lo siga, o déjalo en la pantalla.\n\nSugerido: |cff00ff00%s|r.\n\nEste marco ya empieza colocado respecto a %s, pero ese vínculo se pierde en cuanto se arrastra. Fijarlo lo recupera de forma permanente: el desplazamiento se guarda respecto al ancla, así que el marco la sigue se mueva el que se mueva.\n\nCuando está fijado, los desplazamientos X/Y de arriba dejan de aplicarse. Arrastra el marco para afinar; se guarda como un desplazamiento desde el ancla."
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
L["General_LockDesc"] = "Desmárcalo para moverlo con el ratón. No se guarda: tras recargar vuelve a estar bloqueado."
L["General_LockedBy"] = "Atenuado mientras \"%s\" esté desactivado."
L["General_LockedByPage"] = "Atenuado mientras %s esté desactivado. Marca \"Enabled\" en la parte superior de esta página para activarlo."
L["General_NeedsReload"] = "Requiere recargar la interfaz para que surta efecto."
--[[Translation missing --]]
--[[ L["General_NoteParent"] = "To find the name of a frame, type /fstack and hover over the frame you want to attach to. Use ALT to cycle the green highlight area"--]] 
--[[Translation missing --]]
--[[ L["General_NoteReload"] = "Note: You will need to reload the UI (/rl) for changes to take effect."--]] 
L["General_NothingDragged"] = "\"%s\" está atenuado porque este marco no se ha movido a mano."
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
L["HuD_EditModeDPSTank"] = "Diseño del modo Edición: DPS/Tanque"
L["HuD_EditModeDPSTankDesc"] = "El diseño del modo Edición que RealUI mantiene activo para las especializaciones de DPS y tanque. Predeterminado: RealUI."
L["HuD_EditModeHealing"] = "Diseño del modo Edición: Sanación"
L["HuD_EditModeHealingDesc"] = "El diseño del modo Edición que RealUI mantiene activo para las especializaciones de sanación. Predeterminado: RealUI-Healing."
--[[Translation missing --]]
--[[ L["HuD_Height"] = "Height"--]] 
L["HuD_Horizontal"] = "HuD: horizontal"
L["HuD_HorizontalDesc"] = "Ajusta la posición horizontal de los marcos de unidad y de lo que esté fijado a ellos. Las barras de acción y los marcos de jefe y arena se quedan donde están."
L["HuD_ReattachDesc"] = "Los elementos que has arrastrado a mano dejan de seguir los controles \"HuD: vertical\" y \"Anchor Width\" — se quedan donde los soltaste. Esto borra esas posiciones en el diseño actual para que los controles vuelvan a moverlos.\n\nNo afecta a las barras de casteo ni a los recursos de clase fijados a un marco de unidad, ni a las anclas de grupo y banda."
L["HuD_ReattachDone"] = "|cff30d0ffRealUI|r: %d elemento(s) del HuD vinculado(s) de nuevo a los controles de posición."
L["HuD_ReattachUndone"] = "|cff30d0ffRealUI|r: %d posición(es) puesta(s) a mano restaurada(s)."
--[[Translation missing --]]
--[[ L["HuD_ReverseBars"] = "Colored when full"--]] 
L["HuD_ShowElements"] = "Vista previa de los marcos"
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
L["Infobar_BackgroundOpacity"] = "Opacidad del fondo"
L["Infobar_BackgroundOpacityDesc"] = "Lo opaco que es el fondo de la Infobar."
--[[Translation missing --]]
--[[ L["Infobar_BlockGap"] = "Block Gap"--]] 
--[[Translation missing --]]
--[[ L["Infobar_BlockGapDesc"] = "The amount of space between each block."--]] 
L["Infobar_BlockLocked"] = "\"Show label\" y \"Show icon\" están atenuados en un bloque que está desactivado."
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_Lock"] = "Bloquear la Infobar"
L["Infobar_LockDesc"] = "Desmárcalo para mover los bloques de la Infobar con el ratón. No se guarda: tras recargar vuelve a estar bloqueada."
L["Infobar_NoProgress"] = "Los dos interruptores de las barras de estado están atenuados mientras el bloque de progreso de abajo esté desactivado."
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
L["Layout_LinkDesc"] = "Mantiene iguales el lugar y el tamaño del HuD en los diseños DPS/Tank y Healing: \"HuD: vertical\" y \"HuD: horizontal\", \"Barras superiores: vertical\" de las barras de acción, la \"Anchor Width\" de los marcos de unidad, la posición de los marcos de jefe y el tamaño del HuD. Al activarlo se copian todas las posiciones guardadas del diseño actual al otro. Todo lo demás sigue siendo de cada diseño.\n\n|cffffcc00Toda la cuenta:|r este ajuste se aplica a todos los personajes, porque comparten los dos perfiles de diseño en los que escribe. |cff808080/realui resetchar|r no lo borra."
L["Minimap_GathererMissing"] = "\"Gatherer toggle\" está atenuado porque el addon Gatherer no está instalado."
L["Minimap_HideAddonBox"] = "Ocultar el cuadro de addons"
L["Minimap_HideAddonBoxDesc"] = "Oculta el cuadro de addons del minimapa mientras el bloque de addons de la Infobar esté activado. Desmárcalo para ver ambos."
L["Minimap_HideDiel"] = "Ocultar el indicador de día y noche"
L["Minimap_HideDielDesc"] = "Oculta el indicador de día y noche del minimapa mientras el reloj de la Infobar lo muestre como icono. Desmárcalo para ver ambos."
L["MirrorBar_EnabledDesc"] = "Sustituye las barras de respiración, cansancio y fingir muerte de Blizzard por las de RealUI. Al desactivarlo hay que recargar la interfaz para recuperar las barras de Blizzard."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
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
--[[Translation missing --]]
--[[ L["Patch_DoApply"] = "A patch has been applied, the UI must be reloaded for the changes to take affect."--]] 
--[[Translation missing --]]
--[[ L["Patch_MiniPatch"] = "RealUI Mini Patch"--]] 
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_NothingToDelete"] = "\"Delete Profile\" está atenuado porque no hay ningún perfil que borrar: RealUI, RealUI-Healing y los perfiles en uso se conservan siempre."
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
L["Scope_Account"] = "todos los personajes de esta cuenta, en ambos diseños."
L["Scope_Appearance"] = "el perfil de Skins en uso. Todos los personajes comparten uno, salvo que lo vincules al diseño en la página \"Profiles\". Los ajustes que se guardan en otro sitio lo indican."
L["Scope_Character"] = "este personaje."
L["Scope_Class"] = "todos tus personajes de esta clase, en ambos diseños. \"Enabled\" se guarda solo para el diseño %s."
L["Scope_ControlAccount"] = "Se guarda para todos los personajes."
L["Scope_ControlCharacter"] = "Se guarda solo para este personaje."
L["Scope_ControlMinimap"] = "Se guarda según indica \"Position Scope\", más arriba."
L["Scope_ControlPerLayout"] = "Se guarda por diseño."
L["Scope_Extras"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. Los interruptores marcados como \"Account-wide\" se guardan para todos los personajes."
L["Scope_Frames"] = "Frame Mover: el diseño %s, para todos los personajes que lo usan. Modo Edición: este personaje. Draggable Frames: todos los personajes."
L["Scope_HuD"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. El diseño y los dos diseños del modo Edición se guardan para este personaje; \"Link Layouts\", para todos."
L["Scope_Inventory"] = "todos los personajes de esta cuenta, en ambos diseños. El lugar al que arrastras las bolsas se guarda para este personaje."
L["Scope_Layout"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos."
L["Scope_LayoutMixed"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. Los ajustes que se guardan en otro sitio lo indican."
L["Scope_Minimap"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. El lugar del minimapa se guarda aparte: consulta la pestaña \"Position\"."
L["Scope_Overview"] = "aquí, nada. Todas las demás páginas empiezan con una línea como esta; más abajo se explica qué significan las palabras."
L["Scope_Profiles"] = "todos los personajes comparten los perfiles. El perfil que usa cada especialización y los interruptores de vínculo se guardan para este personaje."
L["Scope_SavedFor"] = "|cffffcc00Se guarda para:|r %s"
L["Scope_Systems"] = "interruptores de módulos y monitor de rendimiento: el diseño %s, para todos los personajes que lo usan. GC Mode: con el perfil de Skins, para todos los personajes salvo que esté vinculado al diseño."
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
--[[Translation missing --]]
--[[ L["Tweaks_UITweaks"] = "UI Tweaks"--]] 
--[[Translation missing --]]
--[[ L["Tweaks_UITweaksDesc"] = "Minor functional tweaks for the default UI"--]] 
L["UnitFrames_AltBarStyle"] = "Estilo de barra alternativo"
L["UnitFrames_AltBarStyleDesc"] = "Usa un primer plano oscuro que se encoge y deja ver una barra de fondo de color. Si está desactivado, las barras usan el relleno normal de color sólido."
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
--[[Translation missing --]]
--[[ L["UnitFrames_Gap"] = "Gap"--]] 
--[[Translation missing --]]
--[[ L["UnitFrames_GapDesc"] = "Vertical distance between each unit."--]] 
L["UnitFrames_Grid2"] = "Grid2 se encarga de los marcos de grupo. Los marcos de banda y grupo de RealUI están inactivos mientras esté activado, así que sus ajustes están atenuados."
L["UnitFrames_GroupNothingDragged"] = "\"Reset position\" está atenuado porque no has arrastrado estos marcos en este diseño."
L["UnitFrames_GroupPositionDesc"] = "Con las barras de acción: los marcos de banda y grupo quedan centrados entre tus barras de acción, las siguen cuando se mueven y crecen hacia ambos lados con la banda. Lado izquierdo: en el borde izquierdo de la pantalla. Se aplica al diseño actual. Una posición que hayas arrastrado a mano prevalece sobre esta elección hasta que la restablezcas."
L["UnitFrames_GroupsEnabledDesc"] = "Muestra los marcos de grupo y banda de RealUI."
L["UnitFrames_GroupSharedNote"] = "Los marcos de grupo y banda comparten estos ajustes de celda. Cada uno tiene su propia ancla: marca \"Vista previa de los marcos\" en la barra de /realui para arrastrarlos. Cada diseño conserva sus propias posiciones."
L["UnitFrames_GroupsOff"] = "Los controles de posición están atenuados mientras \"Enabled\", más abajo, esté desactivado: no hay marcos de banda ni de grupo que colocar."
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
--[[Translation missing --]]
--[[ L["UnitFrames_NPCAuras"] = "Show NPC Auras"--]] 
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
