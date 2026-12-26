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
L["AltPowerBar"] = "Barra de poder alternativo"
L["AltPowerBar_Desc"] = "Reemplaza la barra de poder alternativo predeterminada."
L["Appearance_AddonMissing"] = "Un aspecto está atenuado cuando su addon no está instalado."
--[[Translation missing --]]
--[[ L["Appearance_ButtonColor"] = "Button Color"--]] 
L["Appearance_ButtonColorDesc"] = "Mientras tenga su valor predeterminado, el color de los botones sigue el modo de color. Una vez cambiado, se conserva en todos los modos hasta que presiones Restablecer."
L["Appearance_ButtonColorResetDesc"] = "Deja que el modo de color vuelva a decidir el color de los botones."
L["Appearance_ButtonGradient"] = "Degradado en los botones"
L["Appearance_ButtonGradientDesc"] = "Usa un degradado en los botones"
--[[Translation missing --]]
--[[ L["Appearance_ClassColorHealth"] = "Class Colored Health"--]] 
--[[Translation missing --]]
--[[ L["Appearance_ClassColorNames"] = "Class Colored Names"--]] 
L["Appearance_ColorMode"] = "Modo de color"
L["Appearance_ColorModeDesc"] = "La paleta de todas las ventanas con aspecto de RealUI. HDR oscurece los negros y aviva los bordes y los colores de clase. Los tres modos para daltonismo cambian los colores de resaltado para que se distingan con visión rojo-verde, con poca sensibilidad al rojo y con visión azul-amarillo.\n\nLa casilla HDR de \"Configuración de pantalla\" también lo ajusta."
L["Appearance_ColorModeHDR"] = "Modo de color: HDR"
L["Appearance_ColorUnchanged"] = "Restablecer está atenuado en un color que no has cambiado: ya sigue el modo de color."
L["Appearance_ConfigBar"] = "la barra que abre /realui"
L["Appearance_FontScale"] = "Escala de la fuente"
L["Appearance_FontScaleDesc"] = "Multiplicador del tamaño de la fuente del chat y de las descripciones emergentes.\n\nEs independiente de la escala de la interfaz y se puede ajustar después de elegir un preajuste de pantalla."
--[[Translation missing --]]
--[[ L["Appearance_FrameColor"] = "Frame Color"--]] 
L["Appearance_FrameColorDesc"] = "Color y transparencia del fondo de los marcos de RealUI. El canal alfa de aquí controla la opacidad de ese fondo.\n\nMientras tenga su valor predeterminado, el color sigue el modo de color. Una vez cambiado, se conserva en todos los modos hasta que presiones Restablecer."
L["Appearance_FrameColorResetDesc"] = "Deja que el modo de color vuelva a decidir el color de los marcos."
L["Appearance_HeroTalents"] = "Posición propia de los talentos de héroe"
L["Appearance_HeroTalentsBalanced"] = "Equilibrada (50, -4)"
L["Appearance_HeroTalentsCenter"] = "Centrada en el medio (0, 0)"
L["Appearance_HeroTalentsCompact"] = "Compacta (38, -18)"
L["Appearance_HeroTalentsDesc"] = "Usa otra posición para el bloque de talentos de héroe en la ventana de talentos.\n\n|cff888888Si está desactivado, se conserva la posición predeterminada de Blizzard.|r"
L["Appearance_HeroTalentsLeft"] = "Hacia la izquierda (30, -4)"
L["Appearance_HeroTalentsLowered"] = "Más abajo (50, -28)"
L["Appearance_HeroTalentsPreset"] = "Anclaje de los talentos de héroe"
L["Appearance_HeroTalentsPresetDesc"] = "Elige una posición de anclaje predefinida para el bloque de talentos de héroe."
L["Appearance_HeroTalentsTop"] = "Centrada arriba (0, -4)"
L["Appearance_Highlight"] = "Resaltado personalizado"
L["Appearance_HighlightColor"] = "Color de resaltado"
L["Appearance_HighlightColorDesc"] = "Color de resaltado personalizado.\n\n|cff888888Desactivado mientras \"Resaltado personalizado\" no esté activado.|r"
L["Appearance_HighlightDesc"] = "Usa un color de resaltado personalizado"
--[[Translation missing --]]
--[[ L["Appearance_HighRes"] = "High Resolution"--]] 
L["Appearance_HighResConfirm"] = "HiDPI duplica la escala de la interfaz de %.2f a %.2f, con lo que todo se ve más o menos el doble de grande. Está pensado para la escala de píxel perfecto en una pantalla 4K (los preajustes 4K). Para el aspecto de 1440p en una pantalla 4K, usa el preajuste Desktop 1440p con HiDPI desactivado.\n\n¿Activar HiDPI de todos modos?"
--[[Translation missing --]]
--[[ L["Appearance_HighResDesc"] = "This will double the current UI Scale to make interface elements easier to see.\\n\\nNote: This is only recommended when using a display with a vertical resolution of 1440 px or larger."--]] 
L["Appearance_HighResPresetNote"] = "|cffffcc00Nota:|r elegir un preajuste en \"Configuración de pantalla\" también cambia esto."
L["Appearance_ModScale"] = "Escala de la Infobar y la de configuración"
L["Appearance_ModScaleDesc"] = "El tamaño de estas dos, además de la escala de la interfaz. No cambia nada más.\n\n%s"
--[[Translation missing --]]
--[[ L["Appearance_Pixel"] = "Pixel Perfect"--]] 
--[[Translation missing --]]
--[[ L["Appearance_PixelDesc"] = "Sets the scale of the UI so that an in-game pixel matches your physical screen's pixels."--]] 
L["Appearance_PixelLocksScale"] = "\"Custom UI Scale\" está atenuado mientras \"Pixel Perfect\" esté activado, porque entonces la escala se calcula a partir de tu pantalla."
L["Appearance_PixelNote"] = "|cffffcc00Nota:|r mientras esté activado, el campo de la escala personalizada está bloqueado y su valor se calcula automáticamente."
L["Appearance_ScaleHelp"] = "Cómo funcionan juntos los ajustes de escala:"
L["Appearance_ScaleHelp1"] = "1. |cff00ff00Configuración de pantalla|r — Elegir allí un preajuste cambia los cuatro ajustes de abajo. Después puedes modificarlos aquí."
L["Appearance_ScaleHelp2"] = "2. |cff00ff00%s|r — Calcula la escala a partir de tu pantalla y bloquea %s."
L["Appearance_ScaleHelp3"] = "3. |cff00ff00%s|r — Tu propio valor, que se usa cuando %s está desactivado."
L["Appearance_ScaleHelp4"] = "4. |cff00ff00%s|r — Duplica la escala del punto 2 o del 3."
L["Appearance_ScaleHelp5"] = "5. |cff00ff00%s|r — Escala solo esas dos, además de todo lo anterior."
L["Appearance_SkinFeatures"] = "Elementos con aspecto propio"
L["Appearance_SkinFeaturesDesc"] = "Activa o desactiva el aspecto de RealUI en cada elemento de la interfaz."
L["Appearance_SkinNotInstalled"] = "%s no está instalado. Instala el addon para activar este aspecto."
--[[Translation missing --]]
--[[ L["Appearance_Skins"] = "Skins"--]] 
L["Appearance_SkinStyle"] = "Estilo del aspecto"
L["Appearance_SkinStyleDesc"] = "Ajusta el estilo visual de los elementos con aspecto de RealUI."
L["Appearance_SkinTracker"] = "Aplicar aspecto al seguimiento de objetivos"
L["Appearance_SkinTrackerDesc"] = "Aplica el aspecto de RealUI al marco de seguimiento de objetivos y misiones.\n\n|cff888888Al desactivarlo vuelve el aspecto predeterminado de Blizzard.|r"
--[[Translation missing --]]
--[[ L["Appearance_StripeOpacity"] = "Stripe Opacity"--]] 
L["Appearance_TalentArt"] = "Fondo ilustrado de los talentos"
L["Appearance_TalentArtDesc"] = "Muestra la ilustración de clase de Blizzard detrás del árbol de talentos.\n\n|cff888888Al desactivarlo se oculta la ilustración y se ve un fondo oscuro liso.|r"
--[[Translation missing --]]
--[[ L["Appearance_UIScale"] = "Custom UI Scale"--]] 
--[[Translation missing --]]
--[[ L["Appearance_UIScaleDesc"] = "Set a custom UI scale (%.2f - %.2f). Note: UI elements may lose their sharp appearance."--]] 
L["Appearance_UIScaleNote"] = "|cffffcc00Nota:|r este valor no se usa mientras \"Pixel Perfect\" esté activado (la escala se calcula automáticamente). Elegir un preajuste en \"Configuración de pantalla\" también lo cambia."
L["Appearance_UIScaleNumber"] = "El valor debe ser un número"
L["Appearance_UIScaleRange"] = "El valor debe estar entre %.2f y %.2f"
L["Appearance_WorldMapSkin"] = "Aplicar aspecto al mapa del mundo"
L["Appearance_WorldMapSkinDesc"] = "Dibuja el mapa del mundo con el estilo de RealUI. Desmárcalo si ves errores de los marcadores del mapa (\"acción bloqueada\", SetPassThroughButtons): el mapa de Blizzard no los tiene. Las coordenadas se muestran en ambos casos."
L["Auras_AfterCombat"] = "|cff30d0ffRealUI Auras|r: el cambio se aplicará cuando termine el combate."
L["Auras_AllRows"] = "Todas las filas"
L["Auras_AnchorBottomLeft"] = "Debajo, desde la izquierda"
L["Auras_AnchorBottomRight"] = "Debajo, desde la derecha"
L["Auras_AnchorColumnDesc"] = "Dónde se sujeta la fila al marco. Lado interior: hacia el marco del objetivo cuando los marcos están junto a él, hacia el centro de la pantalla en el borde de la pantalla. Lado exterior: el lado contrario, solo junto al objetivo; en el borde de la pantalla la fila va en el lado interior, junto a la otra fila."
L["Auras_AnchorDesc"] = "Dónde se sujeta la fila al marco."
L["Auras_AnchorLeft"] = "Izquierda, en el medio"
L["Auras_AnchorLeftBottom"] = "Izquierda, abajo"
L["Auras_AnchorLeftTop"] = "Izquierda, arriba"
L["Auras_AnchorRight"] = "Derecha, en el medio"
L["Auras_AnchorRightBottom"] = "Derecha, abajo"
L["Auras_AnchorRightTop"] = "Derecha, arriba"
L["Auras_AnchorSideInner"] = "Junto al marco, lado interior"
L["Auras_AnchorSideOuter"] = "Junto al marco, lado exterior"
L["Auras_AnchorTopLeft"] = "Encima, desde la izquierda"
L["Auras_AnchorTopRight"] = "Encima, desde la derecha"
L["Auras_Arrangement"] = "Disposición de las filas"
L["Auras_ArrangementBuffsFirst"] = "Beneficios pegados al marco, perjuicios encima"
L["Auras_ArrangementBuffsFirstDesc"] = "La fila de beneficios se apoya en la parte superior del marco; la de perjuicios va sobre ella y sube una línea con cada línea de beneficios."
L["Auras_ArrangementCustom"] = "Personalizada (se ajusta en las filas de abajo)"
L["Auras_ArrangementDesc"] = "Cómo se colocan las filas de perjuicios y beneficios encima del marco. Una sobre otra: la fila de más arriba sube una línea con cada línea que llena la de abajo. Lado a lado: ambas empiezan en la parte superior del marco y cada una salta de línea al llegar al ancho completo del marco, así que con más de 7 iconos entre las dos (8 en Healing) se superponen. Solo para este diseño. Al elegir una se ajustan \"Anclaje\", \"Crecimiento horizontal\" y \"Crecimiento vertical\" en las dos filas de abajo; si los cambias allí, esto también cambia."
L["Auras_ArrangementSideBySide"] = "Lado a lado: perjuicios desde la izquierda, beneficios desde la derecha"
L["Auras_ArrangementSideBySideDesc"] = "Ambas filas empiezan en la parte superior del marco, los perjuicios desde la izquierda y los beneficios desde la derecha, y cada una salta de línea al llegar al ancho completo del marco. Con más de 7 iconos entre las dos (8 en Healing) se superponen."
L["Auras_ArrangementStacked"] = "Perjuicios pegados al marco, beneficios encima"
L["Auras_ArrangementStackedDesc"] = "La fila de perjuicios se apoya en la parte superior del marco; la de beneficios va sobre ella y sube una línea con cada línea de perjuicios."
L["Auras_BuffCountdown"] = "Cuenta regresiva en los iconos de beneficios"
L["Auras_BuffCountdownDesc"] = "Muestra números de cuenta regresiva en el rastreador de beneficios (BuffIconCooldownViewer). Blizzard los omite de forma predeterminada."
L["Auras_Buffs"] = "Beneficios"
L["Auras_CooldownManager"] = "Administrador de habilidades"
L["Auras_CooldownManagerMissing"] = "El botón está atenuado porque el administrador de habilidades de Blizzard no está disponible en este personaje."
L["Auras_CornerPlacement"] = "Tus beneficios y perjuicios los muestran los marcos de Blizzard, arriba a la derecha. Estas filas solo se dibujan con \"Encima del marco del jugador\" (Auras, pestaña \"Todas las filas\")."
L["Auras_Count"] = "Número de iconos"
L["Auras_CountDesc"] = "0 no muestra ninguno, como hacía el control del HuD; para quitar la fila, desmarca su casilla."
L["Auras_Debuffs"] = "Perjuicios"
L["Auras_Distance"] = "Distancia al marco"
L["Auras_DistanceBuffsDesc"] = "Desde el marco. Mientras la fila de beneficios esté activada y tenga el mismo anclaje, esta fila se sujeta a ella, a %s de distancia."
L["Auras_DistanceBuffsSideDesc"] = "Desde el marco. Mientras la fila de beneficios esté activada y en el mismo lado del marco (en el borde de la pantalla, los dos anclajes \"Junto al marco\" están en el lado interior), esta fila se sujeta a ella, a %s de distancia."
L["Auras_DistanceDebuffsDesc"] = "Desde el marco. Mientras la fila de perjuicios esté activada y tenga el mismo anclaje, esta fila se sujeta a ella, a %s de distancia."
L["Auras_DistanceDebuffsSideDesc"] = "Desde el marco. Mientras la fila de perjuicios esté activada y en el mismo lado del marco (en el borde de la pantalla, los dos anclajes \"Junto al marco\" están en el lado interior), esta fila se sujeta a ella, a %s de distancia."
L["Auras_DistanceDesc"] = "Desde el borde del marco."
L["Auras_EnableColumnDesc"] = "Muestra esta fila, una en cada uno de los cinco marcos."
L["Auras_EnableDesc"] = "Muestra esta fila."
L["Auras_Filter"] = "Mostrar"
L["Auras_FilterAll"] = "Todo"
L["Auras_FilterBuffsDesc"] = "Qué beneficios aparecen."
L["Auras_FilterClassImportant"] = "Los míos, importantes para mi clase"
L["Auras_FilterCrowdControl"] = "Control de masas"
L["Auras_FilterDebuffsDesc"] = "Qué perjuicios aparecen."
L["Auras_FilterDesc"] = "\"Los míos, importantes para mi clase\" conserva los hechizos que Blizzard marca como dignos de seguimiento para tu clase y descarta los efectos menores."
L["Auras_FilterDispellable"] = "Disipables"
L["Auras_FilterImportant"] = "Importantes"
L["Auras_FilterMine"] = "Lanzados por mí"
L["Auras_FilterNotMine"] = "No lanzados por mí"
L["Auras_GreyOthers"] = "Mostrar en gris las auras ajenas"
L["Auras_GreyOthersDesc"] = "Primero las tuyas y luego las de los demás, en gris. No hace nada si \"Mostrar\" ya elige solo las tuyas o solo las de otros jugadores."
L["Auras_GreyOthersLocked"] = "\"Mostrar en gris las auras ajenas\" está atenuado: \"Mostrar\" ya elige solo tus auras o solo las de otros jugadores."
L["Auras_GrowthX"] = "Crecimiento horizontal"
L["Auras_GrowthXDesc"] = "\"Junto al marco\" siempre crece alejándose del marco."
L["Auras_GrowthXLocked"] = "\"Crecimiento horizontal\" está atenuado: una fila junto al marco siempre crece alejándose de él."
L["Auras_GrowthY"] = "Crecimiento vertical"
L["Auras_GrowthYDesc"] = "Dónde va la segunda línea de iconos: encima o debajo de la primera."
L["Auras_Hide"] = "Ocultar un hechizo"
L["Auras_HideBuffDesc"] = "Escribe el ID de un hechizo y presiona Entrar (o pega el vínculo de un hechizo): ese beneficio dejará de mostrarse en esta fila."
L["Auras_HideDebuffDesc"] = "Escribe el ID de un hechizo y presiona Entrar (o pega el vínculo de un hechizo): ese perjuicio dejará de mostrarse en esta fila."
L["Auras_HideDesc"] = "No afecta a las demás filas. Blizzard solo permite que un addon oculte un hechizo donde puede identificarlo: tus beneficios y los de jugadores amistosos, los perjuicios en enemigos y unos pocos hechizos que marca como nunca secretos (Agotamiento, Saciado). No sirve para un beneficio en una criatura o un jefe enemigo ni para la mayoría de tus propios perjuicios: ahí el hechizo se sigue mostrando."
L["Auras_HideList"] = "Hechizos ocultos: %s."
L["Auras_HideListEmpty"] = "Hechizos ocultos: ninguno, así que no hay nada que volver a mostrar."
L["Auras_HideNoSpell"] = "no hay ningún hechizo con el ID %d"
L["Auras_HideNoText"] = "escribe el ID de un hechizo, un número"
L["Auras_HideNotSpellID"] = "\"%s\" no es el ID de un hechizo: escribe el número, por ejemplo 57723"
L["Auras_HideSpellID"] = "Hechizo %d"
L["Auras_HideSpellUnknown"] = "hechizo desconocido"
L["Auras_HideTracked"] = "Omitir los beneficios que muestra el administrador de habilidades"
L["Auras_HideTrackedDesc"] = "Tu fila de beneficios encima del marco del jugador omite los beneficios que sigue tu administrador de habilidades (sus beneficios y barras en seguimiento), para que cada uno se muestre en un solo lugar. Mientras se aplica, la fila muestra primero tus propios beneficios y luego los de otros jugadores, y puede contener hasta el doble de su \"Número de iconos\". La lista sigue tu especialización y lo que elijas en la configuración del administrador, una vez cerrada esa ventana, y se actualiza fuera de combate. No hace nada mientras el administrador esté desactivado, si tus beneficios están en la esquina (los marcos de Blizzard los muestran todos) o cuando RealUI no puede leer el diseño de tu administrador. Los beneficios de un visor que no esté siempre visible en el modo Edición se quedan en la fila. Se aplica a todos los personajes."
L["Auras_HideUndo"] = "Volver a mostrar"
L["Auras_HideUndoDesc"] = "Elige un hechizo oculto para volver a mostrarlo en esta fila."
L["Auras_IconSize"] = "Tamaño del icono"
L["Auras_IconSizeDesc"] = "Al cambiar el tamaño se reconstruye la fila. No es necesario recargar."
L["Auras_LayoutNote"] = "Ajustes para el diseño %s. El otro diseño conserva los suyos."
L["Auras_MaxDuration"] = "Ocultar las que duren más de"
L["Auras_MaxDurationDesc"] = "En segundos. 0 muestra todo. Cualquier otro valor oculta también las auras permanentes."
L["Auras_NoArrangement"] = "Esta unidad no tiene disposición de filas."
L["Auras_NoRows"] = "Atenuado porque RealUI no dibuja filas de auras: los marcos de unidad del HuD están desactivados (página \"Marcos de unidad\")."
L["Auras_NotEnabled"] = "RealUI_Auras no está activado. Actívalo en la lista de addons y recarga."
L["Auras_NotLoaded"] = "RealUI_Auras no está cargado o no está activado."
L["Auras_Offset"] = "Desplazamiento por el borde"
L["Auras_OffsetDesc"] = "Hacia la derecha encima y debajo del marco, hacia arriba a sus lados."
L["Auras_Placement"] = "Tus beneficios y perjuicios"
L["Auras_PlacementAfterCombat"] = "el lugar donde se muestran tus beneficios y perjuicios cambiará cuando termine el combate."
L["Auras_PlacementCorner"] = "Marcos de Blizzard, arriba a la derecha"
L["Auras_PlacementDesc"] = "Encima del marco del jugador: RealUI dibuja tus perjuicios y beneficios encima del marco del jugador, y el marco de Blizzard de cada tipo, arriba a la derecha, se vuelve invisible mientras su fila de la pestaña \"Jugador\" esté activada (sus iconos siguen mostrando allí la descripción emergente y aceptan el clic derecho). Marcos de Blizzard: muestran tus auras arriba a la derecha y las dos filas de la pestaña \"Jugador\" no se dibujan. Se aplica a todos los personajes, de inmediato; en combate, cuando este termine."
L["Auras_PlacementHuD"] = "Encima del marco del jugador"
L["Auras_Presets"] = "Reaplicar preajustes de reutilización (todas las espec.)"
L["Auras_PresetsAdded"] = "|cff30d0ffRealUI Auras|r: se agregaron %d diseños de reutilización. Se mostrarán tras recargar."
L["Auras_PresetsDesc"] = "Agrega el diseño de RealUI para el administrador de habilidades en cada especialización de tu clase donde falte, lo convierte en el diseño activo de esa especialización y activa el administrador. Si ya hay un diseño llamado \"RealUI - ...\", se deja como está: bórralo antes en el administrador para recuperar la versión de RealUI. Hay que recargar la interfaz."
L["Auras_PresetsFailed"] = "[RealUI_Auras] No se pudo aplicar el preajuste:"
L["Auras_PresetsMergeError"] = "|cffff4444[RealUI_Auras]|r Error al combinar los diseños de reutilización de todas las especializaciones: %s"
L["Auras_PresetsNothing"] = "|cff30d0ffRealUI Auras|r: todas las especializaciones ya tienen su diseño de reutilización de RealUI."
L["Auras_PresetsPrompt"] = "RealUI tiene diseños de reutilización predefinidos para tu especialización. ¿Aplicarlos ahora?"
L["Auras_PresetsReload"] = "Diseños de reutilización aplicados. ¿Recargar la interfaz ahora para activarlos?"
L["Auras_PresetsReloadLater"] = "Más tarde"
L["Auras_PresetsReloadNow"] = "Recargar"
L["Auras_PresetsSkip"] = "Omitir"
L["Auras_PreviewFromLeft"] = "llena, desde la izquierda"
L["Auras_PreviewFromRight"] = "llena, desde la derecha"
L["Auras_PreviewHung"] = "%s vacía: empieza en\nla base de ese cuadro"
L["Auras_PreviewUnder"] = "llena; %s empieza en\nel borde real de esta"
L["Auras_Private"] = "Auras privadas"
L["Auras_PrivateDesc"] = "Muestra las auras que Blizzard mantiene privadas (mecánicas de jefes) en una fila de seis debajo del marco del jugador. Las dibuja Blizzard; RealUI solo las coloca. Funciona con las dos ubicaciones. Se aplica a todos los personajes, de inmediato; en combate, cuando este termine."
L["Auras_Reset"] = "Restablecer esta fila"
L["Auras_ResetConfirm"] = "¿Devolver la fila \"%s: %s\" a sus valores predeterminados en el diseño %s?"
L["Auras_ResetDesc"] = "Devuelve todos los ajustes de este cuadro a sus valores predeterminados, incluidos los hechizos ocultos, solo en el diseño %s. El otro diseño y las demás filas conservan los suyos."
L["Auras_ResetLocked"] = "\"Restablecer esta fila\" está atenuado: esta fila ya tiene sus valores predeterminados en este diseño."
L["Auras_ResetNothing"] = "Esta fila ya tiene sus valores predeterminados en este diseño."
L["Auras_RowsNotDrawn"] = "Ahora tus auras las muestran los marcos de beneficios y perjuicios de Blizzard, arriba a la derecha. Estas filas solo se dibujan cuando \"Tus beneficios y perjuicios\" (pestaña \"Todas las filas\") está en \"Encima del marco del jugador\"."
L["Auras_Sort"] = "Ordenar por"
L["Auras_SortDesc"] = "Tiempo restante: primero el aura más próxima a terminar; al final, las que no tienen tiempo.\n\nPrimero las mías: tus propias auras antes que las de los demás y, después, el orden indicado."
L["Auras_SortMineName"] = "Primero las mías, luego por nombre"
L["Auras_SortMineTime"] = "Primero las mías, luego por tiempo restante"
L["Auras_SortReverse"] = "Invertir el orden"
L["Auras_SortReverseDesc"] = "Invierte todo el orden: con \"Primero las mías\", las auras de los demás pasan adelante, y las que no tienen tiempo van al principio."
L["Auras_SortTime"] = "Tiempo restante"
L["Auras_SpacingDesc"] = "El espacio entre los bordes de dos iconos."
L["Auras_TargetOfTarget"] = "Objetivo del objetivo"
L["Auras_TextClassic"] = "Arriba a la derecha y abajo en el centro"
L["Auras_TextCorners"] = "En las esquinas (acumulaciones arriba a la izquierda, tiempo abajo a la derecha)"
L["Auras_TextPlacement"] = "Acumulaciones y tiempo"
L["Auras_TextPlacementDesc"] = "Dónde van los números en los iconos de todas las filas de auras, en todas las pestañas de unidad y en ambos diseños, y en los temporizadores de tótems. En las esquinas: las acumulaciones arriba a la izquierda y el tiempo abajo a la derecha, pegados a la esquina para que se vea más el icono. Arriba a la derecha y abajo en el centro: las acumulaciones arriba a la derecha y el tiempo abajo en el centro, como en versiones anteriores. Se aplica a todos los personajes, de inmediato; en combate, las filas de auras cambian cuando este termine."
L["Auras_UnitFramesOff"] = "Los marcos de unidad del HuD están desactivados, así que RealUI no dibuja filas de auras."
L["Auras_WizardDesc"] = "Aplica los diseños de seguimiento de reutilización que RealUI recomienda para tu especialización."
L["Auras_WizardFailed"] = "|cffff4444[RealUI_Auras]|r No se pudo aplicar el preajuste de reutilización: %s"
L["Auras_WizardTitle"] = "Diseños de reutilización"
L["Auras_WrapWidth"] = "Ancho de línea"
L["Auras_WrapWidthDesc"] = "A partir de este ancho, los iconos empiezan una línea nueva. Con 0, el límite es el ancho del marco."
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
L["CastBars_ShowSwingGCD"] = "Mostrar la marca de reutilización global"
L["CastBars_ShowSwingGCDDesc"] = "Una marca blanca en el temporizador de golpes, un tiempo de reutilización global antes de que llegue el golpe. Si usas una habilidad antes de la marca, su reutilización global ya terminó cuando golpeas. No hay marca si el golpe dura menos que el tiempo de reutilización global. Surte efecto en el próximo golpe."
L["CastBars_ShowSwingWindows"] = "Mostrar la ventana de Disparo automático"
L["CastBars_ShowSwingWindowsDesc"] = "Una zona roja al final del temporizador de ataque a distancia: el último medio segundo antes de que salga Disparo automático. Quédate quieto mientras la barra esté en ella, porque moverte retrasa el disparo. Fuera de ella puedes moverte. Lanzar Disparo de puntería no retrasa Disparo automático. No hay zona si el intervalo es de medio segundo o menos. Se aplica con el siguiente disparo."
L["Chat_Blizzard"] = "Ajustes de chat del propio juego"
L["Chat_BlizzardNote"] = "RealUI no guarda copia de estos dos. Son del juego y solo cambian cuando tú los cambias."
L["Chat_ChannelNames"] = "Nombres de los canales"
L["Chat_ChannelNamesDesc"] = "Cómo se escriben General, Comercio y los demás canales numerados delante de un mensaje. Una línea ya acortada se queda corta. [Hermandad], [Grupo] y [Banda] quedan como en el juego."
L["Chat_ChannelNamesFull"] = "[2. Comercio - Ciudad]"
L["Chat_ChannelNamesNumber"] = "[2]"
L["Chat_ChannelNamesShort"] = "[2. Comercio]"
L["Chat_ClassColors"] = "Nombres con colores de clase"
L["Chat_ClassColorsAlways"] = "En todo el chat"
L["Chat_ClassColorsDesc"] = "Colorea los nombres de los jugadores en el chat según su clase."
L["Chat_ClassColorsNever"] = "Nunca"
L["Chat_ClassColorsPerType"] = "Según lo elegido para cada tipo de chat"
L["Chat_CopyBoxHint"] = "Ctrl+C para copiar, Esc para cerrar"
L["Chat_CopyBoxTitle"] = "Dirección web"
L["Chat_FontFaceDesc"] = "|cffffcc00default|r sigue la fuente del chat de la página Apariencia."
L["Chat_FontNote"] = "Solo para las ventanas de chat. El tamaño viene de la configuración de pantalla y la escala de fuente, o del menú de una pestaña de chat."
L["Chat_FontOutline"] = "Contorno"
L["Chat_FontOutlineDefault"] = "Predeterminado"
L["Chat_WebLinks"] = "Vínculos web"
L["Chat_WebLinksDesc"] = "Haz clic en una dirección web del chat para copiarla desde un pequeño cuadro. RealUI nunca abre una dirección. Las direcciones de los mensajes que el juego mantiene en secreto, como en un combate contra un jefe, quedan como texto normal."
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
L["Components_ActionBarsDesc"] = "El sistema de barras de acción de RealUI. Si lo desactivas, te quedan las barras predeterminadas de Blizzard."
L["Components_AurasDesc"] = "Dibuja los beneficios y perjuicios en los marcos de unidad (jugador, objetivo, foco, objetivo del objetivo, jefe y arena) y aplica los preajustes del administrador de habilidades. Si lo desactivas, los marcos de unidad se quedan sin auras; los marcos de Blizzard, arriba a la derecha, siguen mostrando las tuyas."
L["Components_ChatDesc"] = "Vínculos web, nombres de canal cortos y una fuente para las ventanas de chat. El botón para copiar el chat forma parte del propio RealUI."
L["Components_CombatTextDesc"] = "El texto de combate de RealUI. Desactivarlo no recupera el texto de combate flotante de Blizzard: ese se queda como esté en la página \"Combat Text\", desactivado de forma predeterminada."
L["Components_Intro"] = "Cada componente es un addon independiente del conjunto de RealUI. Desactivar uno aquí equivale a desmarcarlo en la lista de addons para este personaje, y surte efecto al recargar la interfaz."
L["Components_InventoryDesc"] = "El sistema de bolsas por categorías. Si lo desactivas, vuelven las bolsas de Blizzard."
L["Components_NameplatesDesc"] = "Las placas de nombre de RealUI. Si las desactivas, vuelven las de Blizzard."
L["Components_PageDesc"] = "Activa o desactiva los addons opcionales que componen RealUI."
L["Components_TooltipsDesc"] = "Estilo de las descripciones emergentes e información adicional en ellas."
L["Components_TrackerDesc"] = "Las mejoras de RealUI para el seguimiento de objetivos."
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
L["CooldownCount_Expiring"] = "Duración a punto de terminar"
L["CooldownCount_ExpiringDesc"] = "Segundos que deben quedar, como máximo, para que un tiempo de reutilización se muestre con el formato de a punto de terminar."
L["CooldownCount_MinDuration"] = "Duración mínima"
L["CooldownCount_MinDurationDesc"] = "Segundos que debe durar, como mínimo, un tiempo de reutilización para mostrar texto."
--[[Translation missing --]]
--[[ L["Currency_Cycle"] = "<Click> Open currency list, <Alt+Click> Cycle displayed currency"--]] 
--[[Translation missing --]]
--[[ L["Currency_EraseData"] = "<Alt+Click> Erase highlighted character data"--]] 
--[[Translation missing --]]
--[[ L["Currency_TotalMoney"] = "Total money on realm: "--]] 
--[[Translation missing --]]
--[[ L["Currency_UpdatedAbbr"] = "Upd."--]] 
L["DisplaySetup"] = "Configuración de pantalla"
L["DisplaySetup_Desc"] = "Preajustes para tu pantalla: escala de la interfaz, escala de la fuente y HDR."
--[[Translation missing --]]
--[[ L["DoReloadUI"] = "You need to Reload the UI for changes to take effect. Reload Now?"--]] 
L["DragFramesDesc"] = "Permite mover libremente las ventanas estándar de la interfaz. Para desactivarlo hay que recargar la interfaz."
L["EditMode_CharacterCopies"] = "Los diseños de la cuenta"
L["EditMode_CharacterDefaults"] = "Los predeterminados de RealUI"
L["EditMode_CharacterPrompt"] = "¿De qué deben partir los diseños del modo Edición propios de este personaje?\n\nLas copias dejan todo donde está ahora. A partir de ahí, los cambios en el modo Edición se quedan en este personaje."
L["EditMode_Intro"] = "RealUI administra los diseños del modo Edición de Blizzard para colocar los marcos del sistema (minimapa, beneficios, chat, seguimiento de objetivos, etc.) según tu preajuste de pantalla y tu función."
L["EditMode_NotReady"] = "Los diseños del modo Edición de RealUI |cffff4444no están listos|r, así que los dos controles de abajo están atenuados. Recarga la interfaz para volver a intentarlo."
L["EditMode_Page"] = "Modo Edición"
L["EditMode_PageDesc"] = "Administra la integración de los diseños de RealUI con el modo Edición."
L["EditMode_PerCharacter"] = "Usar un diseño del modo Edición por personaje"
L["EditMode_PerCharacterDesc"] = "Da a este personaje sus propios diseños de RealUI en el modo Edición, en lugar de los que comparte toda la cuenta. Tú eliges si empiezan como copias de los diseños de la cuenta o con los valores predeterminados de RealUI.\n\nAl desactivarlo se borran los dos de este personaje y se vuelve a los de la cuenta."
L["EditMode_Reapply"] = "Volver a aplicar el diseño de RealUI"
L["EditMode_ReapplyDesc"] = "Vuelve a activar el diseño de RealUI del modo Edición que corresponde a tu función actual. Si falta, primero se crea; si ya existe, se usa tal como está."
L["EditMode_Status"] = "|cff88ccffDiseño activo:|r %s\n|cff88ccffTipo de diseño:|r %s"
L["EditMode_TypeAccount"] = "Cuenta"
L["EditMode_TypeCharacter"] = "Personaje"
L["EventNotifier_Calendar"] = "Invitaciones del calendario"
L["EventNotifier_Desc"] = "Muestra avisos de eventos (eventos pendientes del calendario, aparición de enemigos raros, etc.)"
L["EventNotifier_EnabledDesc"] = "Muestra avisos de invitaciones del calendario, eventos de hermandad y enemigos raros en el minimapa. Al activarlo aquí, el calendario se comprueba por primera vez tras la próxima pantalla de carga."
L["EventNotifier_Events"] = "Eventos"
L["EventNotifier_Guild"] = "Eventos de hermandad"
L["Extras_InstantLoot"] = "Botín instantáneo"
L["Extras_InstantLootDesc"] = "Recoge todo el botín al instante cuando el botín automático está activado, sin mostrar la ventana de botín.\n\nLos objetos que no se pueden recoger (bolsas llenas, casillas bloqueadas) se quedan en la ventana y suena un aviso."
L["Extras_LootMissing"] = "\"Botín instantáneo\" está atenuado porque el módulo de botín de RealUI no se ha cargado."
L["FarmList"] = "Lista de recolección"
L["FarmList_Added"] = "%s está en la lista de recolección. La lista se muestra en el modo recolección del minimapa."
L["FarmList_Desc"] = "Muestra una pequeña lista junto al minimapa en el modo recolección: los objetos que quieres y cuántos llevas en las bolsas. Suelta un objeto en ella para agregarlo o escribe /farmlist."
L["FarmList_Empty"] = "Suelta un objeto aquí"
L["FarmList_Hint"] = "Suelta un objeto aquí y escribe cuántos quieres. Para un objeto que aún no tienes, escribe /farmlist, el vínculo o el ID del objeto y la cantidad. Solo cuentan tus bolsas, no el banco."
L["FarmList_Removed"] = "%s ya no está en la lista de recolección."
L["FarmList_RowHint"] = "Haz clic para cambiar la cantidad, clic derecho para quitarlo. Suelta otro objeto aquí para agregarlo."
L["FarmList_Unknown"] = "No se encontró ningún objeto para \"%s\". Usa su vínculo o su ID."
L["FarmList_Usage"] = "/farmlist <vínculo, ID o nombre del objeto> <cantidad>. Una cantidad de 0 quita el objeto de la lista."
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
L["FrameMover_Desc"] = "Cambia de lugar diversos marcos de la interfaz que el modo Edición no administra."
L["FrameMover_DisabledNoMove"] = "|cff888888Desactivado mientras no se permita mover este marco de la interfaz.|r"
L["FrameMover_FrameHeader"] = "Frame Mover - Marcos de la interfaz - %s"
L["FrameMover_Frames"] = "Marcos"
L["FrameMover_Help"] = "|cffffcc00Sistemas para colocar marcos|r\n\n|cff88ccffModo Edición|r: el editor de diseños integrado en WoW ahora administra la posición de todos los marcos de Blizzard (minimapa, beneficios, chat, seguimiento de objetivos, durabilidad, asientos de vehículo, etc.). Usa el modo Edición para cambiarlos de lugar.\n\n|cff88ccffFrame Mover|r: se encarga solo de diversos marcos de la interfaz que no forman parte del modo Edición: texto de zona, estado de las consultas y mensajes de error."
L["FrameMover_UIFrames"] = "Marcos de la interfaz"
L["General_AccountDefaultUsed"] = "\"Use the account default\" está atenuado porque ya se usa el valor predeterminado de la cuenta."
L["General_Anchor"] = "Anclaje"
L["General_AnchorFrom"] = "Anclar desde"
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
L["General_DisabledByModule"] = "|cff888888Desactivado mientras el módulo %s no esté activado.|r"
L["General_Down"] = "Abajo"
--[[Translation missing --]]
--[[ L["General_Enabled"] = "Enabled"--]] 
--[[Translation missing --]]
--[[ L["General_EnabledDesc"] = "Enable/Disable %s"--]] 
L["General_EnabledModuleDesc"] = "Activa o desactiva el módulo %s."
--[[Translation missing --]]
--[[ L["General_InvalidParent"] = "The parent frame set for %s does not exist. Type /realadv and go to %s -> %s to set a new parent."--]] 
L["General_Left"] = "Izquierda"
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
L["General_OtherLockedBy"] = "\"%s\" está atenuado mientras \"%s\" esté desactivado."
--[[Translation missing --]]
--[[ L["General_Position"] = "Position"--]] 
--[[Translation missing --]]
--[[ L["General_Positions"] = "Positions"--]] 
L["General_Right"] = "Derecha"
L["General_Size"] = "Tamaño"
--[[Translation missing --]]
--[[ L["General_Tristatefalse"] = "|cffff0000Ignored|r - Single - Multiple"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatenil"] = "Ignored - Single - |cff00ff00Multiple|r"--]] 
--[[Translation missing --]]
--[[ L["General_Tristatetrue"] = "Ignored - |cff00ff00Single|r - Multiple"--]] 
L["General_Up"] = "Arriba"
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
L["Hearthstone"] = "Piedra de hogar"
L["Hearthstone_AstralRecall"] = "Regreso astral (chamán)"
L["Hearthstone_BrewfestReveler"] = "Piedra de hogar del juerguista de la Fiesta de la Cerveza"
L["Hearthstone_BrokerMatrix"] = "Matriz de traslado de negociante"
L["Hearthstone_Cosmic"] = "Piedra de hogar cósmica"
L["Hearthstone_CypherOfRelocation"] = "Clave de reubicación"
L["Hearthstone_Dalaran"] = "Piedra de hogar de Dalaran"
L["Hearthstone_DarkPortal"] = "Portal Oscuro"
L["Hearthstone_DeepdwellerEarthen"] = "Piedra de hogar terránea del cavafosas"
L["Hearthstone_Dominated"] = "Piedra de hogar dominada"
L["Hearthstone_Enlightened"] = "Piedra de hogar iluminada"
L["Hearthstone_EternalTraveler"] = "Piedra de hogar del viajero eterno"
L["Hearthstone_EtherealPortal"] = "Portal etéreo"
L["Hearthstone_FireEater"] = "Piedra de hogar del tragafuegos"
L["Hearthstone_Flame"] = "Piedra de hogar de la llama"
L["Hearthstone_FlightMasterWhistle"] = "Silbato del maestro de vuelo"
L["Hearthstone_Garrison"] = "Piedra de hogar de la fortaleza"
L["Hearthstone_GreatfatherWinter"] = "Piedra de hogar de Gran Padre Invierno"
L["Hearthstone_HeadlessHorseman"] = "Piedra de hogar del Jinete decapitado"
L["Hearthstone_Holographic"] = "Piedra de hogar de digitalización holográfica"
L["Hearthstone_InnkeepersDaughter"] = "La hija del tabernero"
L["Hearthstone_Kyrian"] = "Piedra de hogar kyriana"
L["Hearthstone_LunarElder"] = "Piedra de hogar de ancestro lunar"
L["Hearthstone_Necrolord"] = "Piedra de hogar de necroseñor"
L["Hearthstone_NightFae"] = "Piedra de hogar de los noctifeéricos"
L["Hearthstone_NobleGardener"] = "Piedra de hogar del jardinero noble"
L["Hearthstone_NotoriousThread"] = "Piedra de hogar del hilo notorio"
L["Hearthstone_OhnirWindsage"] = "Piedra de hogar de sabio de los vientos ohn'ir"
L["Hearthstone_PathOfTheNaaru"] = "Senda de los Naaru"
L["Hearthstone_Peddlefeet"] = "Piedra de hogar encantadora de Pies rápidos"
L["Hearthstone_Primary"] = "Piedra de hogar principal"
L["Hearthstone_PrimaryDesc"] = "Elige qué piedra de hogar se usa con el clic izquierdo"
L["Hearthstone_Secondary"] = "Piedra de hogar secundaria"
L["Hearthstone_SecondaryDesc"] = "Elige qué piedra de hogar se usa con el clic derecho"
L["Hearthstone_Settings"] = "Ajustes de la piedra de hogar"
L["Hearthstone_StoneOfTheHearth"] = "Piedra del hogar"
L["Hearthstone_Timewalker"] = "Piedra de hogar de caminante del tiempo"
L["Hearthstone_TownPortal"] = "Tomo del portal del pueblo"
L["Hearthstone_Venthyr"] = "Piedra de pecados venthyriana"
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
L["Infobar_Blocks"] = "Bloques"
L["Infobar_BlocksOther"] = "Bloques de terceros"
L["Infobar_BlocksRealUI"] = "Bloques de RealUI"
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltips"] = "In Combat Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Infobar_CombatTooltipsDesc"] = "Show tooltips while in combat."--]] 
--[[Translation missing --]]
--[[ L["Infobar_Desc"] = "LDB supported data display"--]] 
L["Infobar_DisabledNoBlock"] = "|cff888888Desactivado mientras este bloque no esté activado.|r"
L["Infobar_DisabledNoProgress"] = "|cff888888Desactivado mientras el bloque de progreso no esté activado.|r"
L["Infobar_FontDesc"] = "Qué fuente usa el texto de la Infobar.\n\n|cffffcc00default|r sigue la fuente del chat de la página \"Apariencia\", que es el comportamiento de fábrica."
L["Infobar_FontSizeDesc"] = "Tamaño del texto en puntos.\n\n|cffffcc000|r significa igual que la fuente del chat, que sigue tus ajustes del chat y la \"Escala de la fuente\" de la página \"Apariencia\". El tamaño se limita a la altura de la barra para que el texto no se corte."
L["Infobar_Lock"] = "Bloquear la Infobar"
L["Infobar_LockDesc"] = "Desmárcalo para mover los bloques de la Infobar con el ratón. No se guarda: tras recargar vuelve a estar bloqueada."
L["Infobar_NoProgress"] = "Los dos interruptores de las barras de estado están atenuados mientras el bloque de progreso de abajo esté desactivado."
L["Infobar_PageDesc"] = "Muestra información y botones."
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
L["Inventory_DisabledNoFilter"] = "|cff888888Desactivado mientras este filtro no esté activado.|r"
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
L["Minimap_AutoHide"] = "Ocultar/mostrar automáticamente"
L["Minimap_AutoHideArenas"] = "Arenas"
L["Minimap_AutoHideIn"] = "Ocultar en.."
L["Minimap_Clickthrough"] = "Ignorar los clics"
L["Minimap_ClickthroughDesc"] = "Los clics atraviesan el minimapa (no responde al ratón) mientras esté en el modo recolección."
L["Minimap_Desc"] = "Un minimapa avanzado y minimalista."
L["Minimap_DisabledNoAutoHide"] = "|cff888888Desactivado mientras \"Ocultar/mostrar automáticamente\" no esté activado.|r"
L["Minimap_DisabledNoPOI"] = "|cff888888Desactivado mientras no se muestren los puntos de interés.|r"
L["Minimap_FarmMode"] = "Modo recolección"
L["Minimap_GapDesc"] = "Espacio entre los elementos de información."
L["Minimap_Gatherer"] = "Alternar Gatherer"
L["Minimap_GathererDesc"] = "Si tienes instalado Gatherer, MinimapAdv desactiva automáticamente sus iconos del minimapa y su HUD fuera del modo recolección, y los activa dentro de él.\n\n|cff888888Desactivado mientras Gatherer no esté instalado.|r"
L["Minimap_GathererMissing"] = "\"Alternar Gatherer\" está atenuado porque el addon Gatherer no está instalado."
L["Minimap_HideAddonBox"] = "Ocultar el cuadro de addons"
L["Minimap_HideAddonBoxDesc"] = "Oculta el cuadro de addons del minimapa mientras el bloque de addons de la Infobar esté activado. Desmárcalo para ver ambos."
L["Minimap_HideButtons"] = "Ocultar los botones del minimapa"
L["Minimap_HideButtonsDesc"] = "Lleva debajo del minimapa los botones que tiene alrededor y los muestra al pasar el ratón por encima."
L["Minimap_HideDiel"] = "Ocultar el indicador de día y noche"
L["Minimap_HideDielDesc"] = "Oculta el indicador de día y noche del minimapa mientras el reloj de la Infobar lo muestre como icono. Desmárcalo para ver ambos."
L["Minimap_HidePOI"] = "Ocultar los puntos de interés"
L["Minimap_Information"] = "Información"
L["Minimap_Location"] = "Nombre del lugar"
L["Minimap_LocationDesc"] = "Muestra debajo del minimapa el nombre del lugar donde estás."
L["Minimap_MoveToEditMode"] = "Colocar el minimapa con el modo Edición"
L["Minimap_PlacedByEditMode"] = "El modo Edición coloca el minimapa y ajusta su tamaño. Abre el modo Edición, haz clic en el cuadro del minimapa, arrástralo y ajusta su tamaño. El lugar y el tamaño pertenecen al diseño activo del modo Edición, así que un diseño que no sea de RealUI coloca el minimapa a su manera."
L["Minimap_PlacedByRealUI"] = "RealUI coloca el minimapa con las opciones de abajo. El modo Edición puede encargarse de ello: entonces coloca el minimapa y ajusta su tamaño, y estas opciones desaparecen."
L["Minimap_POI"] = "Puntos de interés"
L["Minimap_POIEnabledDesc"] = "Activa o desactiva los iconos de puntos de interés en el minimapa."
L["Minimap_POIFade"] = "Desvanecer en el borde"
L["Minimap_POIFadeDesc"] = "Desvanece los iconos cuando se salen del borde del minimapa."
L["Minimap_POIGeneral"] = "Ajustes generales"
L["Minimap_POIIcons"] = "Ajustes de los iconos"
L["Minimap_POIWatched"] = "Solo las misiones en seguimiento"
L["Minimap_POIWatchedDesc"] = "Muestra solo los puntos de interés de las misiones en seguimiento."
L["Minimap_PositionScope"] = "Alcance de la posición"
L["Minimap_PositionScopeDesc"] = "\"Por personaje\" guarda una posición distinta para cada personaje. \"Todos los personajes\" comparte una sola posición en toda la cuenta."
L["Minimap_QueueEye"] = "Ojo del buscador de grupos"
L["Minimap_QueueEyeBlizzard"] = "Blizzard (modo Edición)"
L["Minimap_QueueEyeCorner"] = "Esquina del minimapa"
L["Minimap_QueueEyeDesc"] = "Dónde está el ojo del buscador de grupos. Esquina del minimapa: acoplado a la esquina interior del minimapa. Blizzard: el lugar que le da el juego, que puedes cambiar en el modo Edición."
L["Minimap_ScopeAll"] = "Todos los personajes"
L["Minimap_ScopeCharacter"] = "Por personaje"
L["Minimap_ShowTracking"] = "Mostrar el rastreo en el modo recolección"
L["Minimap_SizeDesc"] = "Nota: el minimapa se adapta al nuevo tamaño cuando el jugador se mueve."
L["MirrorBar"] = "Barra de respiración y cansancio"
L["MirrorBar_Desc"] = "Muestra la respiración, el cansancio y fingir muerte."
L["MirrorBar_EnabledDesc"] = "Sustituye las barras de respiración, cansancio y fingir muerte de Blizzard por las de RealUI. Al desactivarlo hay que recargar la interfaz para recuperar las barras de Blizzard."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsDesc"] = "Modify the position and size of the Spell Alerts."--]] 
L["Misc_SpellAlertsScaleDesc"] = "Ajusta el tamaño de las alertas de hechizo alrededor de tu personaje."
--[[Translation missing --]]
--[[ L["Misc_SpellAlertsWidthDesc"] = "Adjust the distance between the left and right Spell Alert Overlays."--]] 
L["Overview_AddonControlDesc"] = "A qué otros addons puede dar RealUI su perfil, con botones para restablecerlos."
L["Overview_Intro"] = "Cada ajuste de RealUI tiene su página en la lista de la izquierda. Las páginas de lo que rodea a tu personaje tienen además un botón en la barra que |cff88ccff/realui|r despliega en la parte superior de la pantalla. |cff88ccff/realadv|r abre esta página."
L["Overview_MovedWithMouse"] = "|cffffcc00Se mueve con el ratón, no aquí|r\n\nLos bloques de la Infobar mientras esté desbloqueada, las bolsas arrastrándolas, las ventanas de Blizzard arrastrándolas y el botón de objeto de misión con el botón derecho del ratón."
L["Overview_PageActionBars"] = "las barras y cómo se apilan"
L["Overview_PageAppearance"] = "colores, fuentes, escala de la interfaz y aspecto de las ventanas"
L["Overview_PageAuras"] = "beneficios y perjuicios en los marcos de unidad; administrador de habilidades"
L["Overview_PageCastBars"] = "tu barra de casteo y las de tu objetivo y tu foco"
L["Overview_PageChat"] = "vínculos web, nombres de canal, fuente del chat, marcas de tiempo y colores de clase"
L["Overview_PageClassResource"] = "puntos de combo, runas y otros recursos de clase"
L["Overview_PageCombatText"] = "números de daño y sanación en movimiento"
L["Overview_PageComponents"] = "activar o desactivar los addons propios de RealUI"
L["Overview_PageExtras"] = "números de reutilización, avisos de eventos, barras de respiración y de poder especial, protector de pantalla, botín instantáneo"
L["Overview_PageFrames"] = "diseño del modo Edición, arrastre de ventanas, texto de zona y mensajes de error"
L["Overview_PageHuD"] = "diseño, tamaño y lugar de lo que rodea a tu personaje; alertas de hechizo"
L["Overview_PageInfobar"] = "la barra con el reloj, la durabilidad, la moneda y otros bloques"
L["Overview_PageInventory"] = "bolsas, banco y sus filtros"
L["Overview_PageMinimap"] = "el minimapa y lo que tiene alrededor"
L["Overview_PageNameplates"] = "las barras sobre enemigos y aliados en el mundo"
L["Overview_PageProfiles"] = "qué ajustes corresponden a cada especialización; exportar e importar"
L["Overview_PageSystems"] = "estado de los módulos, rendimiento y diagnóstico"
L["Overview_PageTooltips"] = "qué muestran las descripciones emergentes y dónde se abren"
L["Overview_PageTracker"] = "desvanecimiento del seguimiento de misiones, recuento de misiones y botón de objeto de misión"
L["Overview_PageUnitFrames"] = "marcos de jugador, objetivo, foco, grupo, banda, jefe y arena"
L["Overview_Scope"] = "|cffffcc00Para quién se guarda un ajuste|r\n\n|cff88ccffPor diseño|r: DPS/Tank y Healing conservan cada uno los suyos, para todos los personajes que usan el diseño. Tu especialización determina el diseño. Así funcionan HuD, Marcos de unidad, Cast Bars, Barras de acción, las filas de Auras, Infobar, Minimapa, Frame Mover y casi todo Extras. Un módulo desactivado en un diseño sigue activado en el otro.\n|cff88ccffPor clase|r: Class Resource.\n|cff88ccffPor personaje|r: Componentes, Seguimiento de objetivos, los diseños del modo Edición, qué diseño está en uso y el lugar de las bolsas. El lugar del minimapa es por personaje o para todos, según elijas en su página.\n|cff88ccffTodos los personajes|r: Placas de nombre, Tooltips, Combat Text, Inventory, \"Link Layouts\", el arrastre de ventanas, el botín instantáneo y Apariencia, salvo que vincules su perfil al diseño en la página \"Perfiles\"."
L["Overview_WhatIsWhere"] = "|cffffcc00Dónde está cada cosa|r"
L["Pages_AroundCharacter"] = "Alrededor de tu personaje"
L["Pages_Auras"] = "Auras"
L["Pages_AurasOff"] = "Los marcos de beneficios y perjuicios de Blizzard, arriba a la derecha de la pantalla, muestran los tuyos. Los marcos de objetivo, foco, objetivo del objetivo, jefe y arena no muestran auras."
L["Pages_BuildError"] = "No se ha podido crear esta página por un error en %s."
L["Pages_Components"] = "Componentes"
L["Pages_Extras"] = "Extras"
L["Pages_Frames"] = "Marcos y posiciones"
L["Pages_HuD"] = "HuD"
L["Pages_Nameplates"] = "Placas de nombre"
L["Pages_NotInstalled"] = "%s no está instalado."
L["Pages_Off"] = "%s está desactivado. Actívalo en la página \"Componentes\" o en la lista de addons y recarga."
L["Pages_OffCharacter"] = "%s está desactivado en este personaje. Actívalo en la página \"Componentes\" y recarga."
L["Pages_OpenComponents"] = "Abrir \"Componentes\""
L["Pages_Overview"] = "Resumen"
L["Pages_Profiles"] = "Perfiles"
L["Pages_RealUI"] = "El propio RealUI"
L["Pages_RestOfScreen"] = "El resto de la pantalla"
L["Pages_StandingDown"] = "%s se mantiene al margen porque otro addon hace su trabajo. Desactiva ese addon en la lista de addons y recarga para usarlo."
L["Pages_Systems"] = "Sistemas"
L["Pages_Tracker"] = "Seguimiento de objetivos"
--[[Translation missing --]]
--[[ L["Patch_DoApply"] = "A patch has been applied, the UI must be reloaded for the changes to take affect."--]] 
--[[Translation missing --]]
--[[ L["Patch_MiniPatch"] = "RealUI Mini Patch"--]] 
--[[Translation missing --]]
--[[ L["Patch_UpdateAddonSettings"] = "The default settings for %s have been updated. Would you like to apply these changes?"--]] 
L["Profiles_BarsScope"] = "Ámbito de perfiles de las barras de acción"
L["Profiles_BarsScopeDesc"] = "|cff88ccffÁmbito de perfiles de las barras de acción|r\n\nRealUI_ActionBars guarda sus propios perfiles en RealUI_ActionBarsDB. Cuando este ámbito está vinculado, el perfil de las barras cambia junto con los ámbitos Core y Skins en cada cambio coordinado.\n\nHaz clic en el botón de abajo para abrir la configuración de las barras de acción, con los ajustes de cada barra."
L["Profiles_BarsScopeWarning"] = "|cffff8800Los perfiles se administran en la página unificada de perfiles de RealUI. No crees ni cambies perfiles desde aquí — usa esa página (\"Perfiles\", en la lista de la izquierda).|r"
L["Profiles_Coordinated"] = "Cambio de perfil coordinado"
L["Profiles_CoordinatedDesc"] = "|cffffcc00Cambiar todos los ámbitos vinculados|r\nElige un perfil y haz clic en \"Cambiar todos\" para cambiar de una vez los perfiles de Core, Skins y las barras de acción. Solo participan los ámbitos que tengan activado su interruptor de vínculo."
L["Profiles_CoreScope"] = "Ámbito de perfiles Core"
L["Profiles_CoreScopeDesc"] = "|cff88ccffÁmbito de perfiles Core|r\n\nControla el perfil AceDB principal de RealUI (RealUI_ConfigDB). Incluye los ajustes de la Infobar, las posiciones de Frame Mover, los interruptores de módulos, la configuración del HuD y todos los demás ajustes principales.\n\nLa integración con LibDualSpec permite cambiar de perfil automáticamente al cambiar de especialización."
L["Profiles_Create"] = "Crear un perfil nuevo"
L["Profiles_CreateDesc"] = "Escribe un nombre y presiona Entrar para crear un perfil nuevo en todos los ámbitos vinculados."
L["Profiles_Delete"] = "Borrar perfil"
L["Profiles_DeleteConfirm"] = "¿Seguro que quieres borrar este perfil en todos los ámbitos?"
L["Profiles_Deleted"] = "|cff00ff00RealUI Profiles:|r perfil borrado: '%s'%s."
L["Profiles_DeleteDesc"] = "Elige un perfil para borrarlo. Se borra en todos los ámbitos que lo tengan (Core, barras de acción y Skins). Los perfiles integrados RealUI y RealUI-Healing no se pueden borrar, ni tampoco un perfil que esté activo en algún ámbito."
L["Profiles_ExportAll"] = "Exportar todo lo vinculado"
L["Profiles_ExportAllDesc"] = "Exporta los perfiles de todos los ámbitos vinculados en una sola cadena de texto."
L["Profiles_ExportBars"] = "Exportar barras de acción"
L["Profiles_ExportBarsDesc"] = "Exporta el perfil activo de las barras de acción como una cadena de texto que se puede copiar."
L["Profiles_ExportCore"] = "Exportar Core"
L["Profiles_ExportCoreDesc"] = "Exporta el perfil activo de Core como una cadena de texto que se puede copiar."
L["Profiles_ExportFailed"] = "La exportación falló: %s"
L["Profiles_ExportImport"] = "Exportar / importar"
L["Profiles_ExportImportDesc"] = "|cffffcc00Exportar e importar perfiles|r\n\nExporta los datos de tu perfil como una cadena de texto que puedes compartir, o importa el perfil de otro usuario. Las cadenas de exportación usan AceSerializer-3.0 con codificación base64 y se pueden pegar sin problema en el chat, en foros o en Discord."
L["Profiles_ExportSkins"] = "Exportar Skins"
L["Profiles_ExportSkinsDesc"] = "Exporta el perfil activo de Skins como una cadena de texto que se puede copiar."
L["Profiles_ExportString"] = "Cadena de exportación"
L["Profiles_ExportStringDesc"] = "Copia esta cadena para compartir tu perfil. Haz clic en uno de los botones de exportar de arriba para generarla."
L["Profiles_Import"] = "Importar"
L["Profiles_ImportDesc"] = "Verifica la cadena de exportación pegada y la importa en el perfil actual.\nPrimero pega la cadena y haz clic fuera del cuadro de texto; después haz clic en \"Importar\"."
L["Profiles_ImportDone"] = "|cff00ff00RealUI Profiles:|r importación correcta. Ámbitos importados: %s"
L["Profiles_ImportEmpty"] = "|cffff4444RealUI Profiles:|r no hay ninguna cadena que importar. Pega una cadena, haz clic fuera del cuadro de texto y después haz clic en \"Importar\"."
L["Profiles_ImportError"] = "|cffff4444RealUI Profiles:|r error al importar: %s"
L["Profiles_ImportFailed"] = "|cffff4444RealUI Profiles:|r la importación falló: %s"
L["Profiles_ImportString"] = "Cadena para importar"
L["Profiles_ImportStringDesc"] = "Pega aquí una cadena de exportación de RealUI y haz clic en \"Importar\" para aplicarla."
L["Profiles_LinkActionBars"] = "Vincular el ámbito de las barras de acción"
L["Profiles_LinkActionBarsDesc"] = "Si está activado, los perfiles de las barras de acción (RealUI_ActionBars) cambian junto con los de Core en los cambios coordinados.\n\nPredeterminado: activado (las barras de acción suelen cambiar con la especialización)."
L["Profiles_LinkSkins"] = "Vincular el ámbito Skins"
L["Profiles_LinkSkinsDesc"] = "Si está activado, los perfiles de Skins cambian junto con los de Core en los cambios coordinados.\n\nPredeterminado: desactivado (la apariencia suele ser la misma en todas las especializaciones)."
L["Profiles_NothingToDelete"] = "\"Borrar perfil\" está atenuado porque no hay ningún perfil que borrar: RealUI, RealUI-Healing y los perfiles en uso se conservan siempre."
L["Profiles_OpenBars"] = "Abrir la configuración de las barras de acción"
L["Profiles_OpenBarsDesc"] = "Abre la configuración de RealUI ActionBars."
L["Profiles_Profile"] = "Perfil"
L["Profiles_ProfileDesc"] = "Elige el perfil de destino para todos los ámbitos vinculados."
L["Profiles_ScopeLinks"] = "Interruptores de vínculo de los ámbitos"
L["Profiles_ScopeLinksDesc"] = "Controla qué ámbitos de perfiles participan en el cambio de perfil coordinado y en los cambios que provoca DualSpec."
L["Profiles_SkinsScope"] = "Ámbito de perfiles Skins"
L["Profiles_SkinsScopeDesc"] = "|cff88ccffÁmbito de perfiles Skins|r\n\nControla los ajustes de apariencia guardados en RealUI_SkinsDB: color de los marcos, color de los botones, fuentes, escala de la interfaz y aspectos de los addons.\n\nLos perfiles de Skins suelen compartirse entre especializaciones, porque las preferencias de apariencia rara vez cambian de una a otra."
L["Profiles_SkinsScopeMissing"] = "|cff88ccffÁmbito de perfiles Skins|r\n\nRealUI_Skins no está cargado en este momento. La administración de los perfiles de Skins no está disponible."
L["Profiles_SpecMapping"] = "Asignación DualSpec"
L["Profiles_SpecMappingAssign"] = "Asigna un perfil de Core a %s (%s)."
L["Profiles_SpecMappingDesc"] = "|cffffcc00Asignación especialización → perfil|r\n\nAsigna un perfil de Core a cada una de tus especializaciones. Cuando cambias de especialización, RealUI cambia al perfil asignado."
L["Profiles_SwitchAll"] = "Cambiar todos"
L["Profiles_SwitchAllDesc"] = "Cambia todos los ámbitos vinculados al perfil elegido."
L["Queue"] = "Cola"
L["Queue_InQueue"] = "En cola"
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
L["Repair_AskAbove"] = "Preguntar a partir de (oro)"
L["Repair_AskAboveDesc"] = "Pregunta antes de reparar cuando el costo supera esta cantidad de oro. Con 0 nunca pregunta solo por el monto; un costo que parezca erróneo siempre se pregunta."
L["Repair_Automatic"] = "Reparar automáticamente"
L["Repair_AutomaticDesc"] = "Repara todo tu equipo cuando hablas con un comerciante que ofrece reparaciones."
L["Repair_GuildFunds"] = "Usar los fondos de la hermandad"
L["Repair_GuildFundsDesc"] = "Repara con el banco de hermandad cuando tu asignación de la hermandad cubre el costo; si no, se usa tu propio dinero."
L["Repair_Header"] = "Reparación automática"
L["Repair_MammothAlliance"] = "Mamut de tundra de viajero (Alianza)"
L["Repair_MammothHorde"] = "Mamut de tundra de viajero (Horda)"
L["Repair_Mount"] = "Montura de reparación"
L["Repair_MountDesc"] = "Elige qué montura de reparación se invoca con el clic derecho en el bloque de durabilidad"
L["Repair_Settings"] = "Ajustes de durabilidad"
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
L["Scope_AccountWide"] = "Para toda la cuenta."
L["Scope_Appearance"] = "el perfil de Skins en uso. Todos los personajes comparten uno, salvo que lo vincules al diseño en la página \"Perfiles\". Los ajustes que se guardan en otro sitio lo indican."
L["Scope_Auras"] = "todos los personajes de esta cuenta. Las filas de la pestaña de cada unidad se guardan por separado para los diseños DPS/Tank y Healing."
L["Scope_Character"] = "este personaje."
L["Scope_Class"] = "todos tus personajes de esta clase, en ambos diseños. \"Enabled\" se guarda solo para el diseño %s."
L["Scope_ControlAccount"] = "Se guarda para todos los personajes."
L["Scope_ControlCharacter"] = "Se guarda solo para este personaje."
L["Scope_ControlMinimap"] = "Se guarda según indica \"Alcance de la posición\", más arriba."
L["Scope_ControlPerLayout"] = "Se guarda por diseño."
L["Scope_Extras"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. Los interruptores marcados como \"Para toda la cuenta\" se guardan para todos los personajes."
L["Scope_Frames"] = "Frame Mover: el diseño %s, para todos los personajes que lo usan. Modo Edición: este personaje. Draggable Frames: todos los personajes."
L["Scope_HuD"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. El diseño y los dos diseños del modo Edición se guardan para este personaje; \"Link Layouts\", para todos."
L["Scope_Inventory"] = "todos los personajes de esta cuenta, en ambos diseños. El lugar al que arrastras las bolsas se guarda para este personaje."
L["Scope_Layout"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos."
L["Scope_LayoutMixed"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. Los ajustes que se guardan en otro sitio lo indican."
L["Scope_Minimap"] = "el diseño %s, para todos los personajes que lo usan. El otro diseño conserva los suyos. El lugar del minimapa se guarda aparte: consulta la pestaña \"Position\"."
L["Scope_Overview"] = "aquí, nada. Todas las demás páginas empiezan con una línea como esta; más abajo se explica qué significan las palabras."
L["Scope_Profiles"] = "todos los personajes comparten los perfiles. El perfil que usa cada especialización y los interruptores de vínculo se guardan para este personaje."
L["Scope_SavedFor"] = "|cffffcc00Se guarda para:|r %s"
L["Scope_Systems"] = "interruptores de módulos y monitor de rendimiento: el diseño %s, para todos los personajes que lo usan. Modo de GC: con el perfil de Skins, para todos los personajes salvo que esté vinculado al diseño."
L["ScreenSaver"] = "Protector de pantalla"
L["ScreenSaver_CombatWarning"] = "Aviso de combate"
L["ScreenSaver_CombatWarningDesc"] = "Reproduce un sonido de aviso si entras en combate mientras estás ausente."
L["ScreenSaver_Desc"] = "Oscurece la pantalla mientras estás ausente."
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
L["Systems_Actions"] = "Acciones"
L["Systems_Compatibility"] = "Compatibilidad"
L["Systems_CompatibilityCheck"] = "Verificación de compatibilidad"
L["Systems_CompatibilityManager"] = "Administrador de compatibilidad"
L["Systems_CompatibilityNone"] = "No se detectaron problemas de compatibilidad"
L["Systems_CompatibilityRun"] = "Verificar compatibilidad"
L["Systems_Deployment"] = "Instalación"
L["Systems_DeploymentValidator"] = "Validador de la instalación"
L["Systems_Desc"] = "Configura los sistemas avanzados de RealUI: módulos, monitor de rendimiento, perfiles y diseños."
L["Systems_DisplayCurrent"] = "Pantalla actual"
L["Systems_DisplayNone"] = "Pantalla: %dx%d\nNo hay ningún preajuste de pantalla configurado"
L["Systems_DisplayOpen"] = "Abrir la configuración de pantalla"
L["Systems_DisplayOpenDesc"] = "Abre el selector de preajustes de pantalla para cambiar la resolución, la escala y los ajustes de HDR"
L["Systems_DisplayText"] = "Pantalla: %dx%d\nPreajuste: %s\nModo de color: %s\nEscala: %.2g  |  Fuente: %.2g"
L["Systems_GCCombat"] = "Pausa en combate — desactiva el GC durante el combate y limpia después. Arriesgado con mucha memoria en uso"
L["Systems_GCDefault"] = "Predeterminado — comportamiento normal del GC de Lua, puede causar alguna pausa larga"
L["Systems_GCDesc"] = "Controla cómo funciona el recolector de basura (GC) de Lua. Influye en los microtirones que causa la limpieza de memoria. Los cambios surten efecto de inmediato y se conservan entre sesiones."
L["Systems_GCHeader"] = "Ajuste de la recolección de basura"
L["Systems_GCMemory"] = "Memoria actual de los addons: %.1f MB"
L["Systems_GCMode"] = "Modo de GC"
L["Systems_GCModeDesc"] = "Suave: pasadas del GC más pequeñas y frecuentes (lo mejor para la mayoría).\nPredeterminado: comportamiento normal de Lua, puede causar pausas de 30-80 ms con mucha memoria en uso.\nPausa en combate: detiene el GC por completo durante el combate — ningún tirón por el GC en combate, pero la memoria crece sin control. Úsalo con cuidado por encima de 500 MB de memoria de addons."
L["Systems_GCNote"] = "|cffffcc00Nota:|r si usas muchos addons (más de 500 MB), se recomienda \"Suave\". \"Pausa en combate\" puede causar un tirón grande al terminar el combate, porque toda la basura pendiente se recolecta de una sola vez."
L["Systems_GCShared"] = "|cffffcc00Ajuste compartido:|r este modo de GC se guarda en la configuración compartida (AuroraConfig.gcMode). Si más adelante pasas a usar Aurora por separado, este ajuste se mantiene automáticamente."
L["Systems_GCSmooth"] = "Suave (recomendado) — pasadas del GC pequeñas y frecuentes, reduce los tirones grandes"
L["Systems_GCTuning"] = "Ajuste del GC"
L["Systems_Header"] = "Configuración avanzada del sistema"
L["Systems_LayoutCurrent"] = "Diseño actual"
L["Systems_LayoutDPSTank"] = "Diseño DPS/Tank"
L["Systems_LayoutHealing"] = "Diseño Healing"
L["Systems_LayoutManager"] = "Administrador de diseños"
L["Systems_LayoutSwitch"] = "Cambiar de diseño"
L["Systems_LayoutText"] = "Diseño: %d - %s"
L["Systems_LayoutToggle"] = "Alternar diseño"
L["Systems_ModuleActionBars"] = "Diseño de las barras de acción"
L["Systems_ModuleCooldownCount"] = "Contador de reutilización"
L["Systems_ModuleCounts"] = "Inicializado: %s\nMódulos en total: %d\nActivados: %d\nDesactivados: %d"
L["Systems_ModuleEventNotifier"] = "Avisos de eventos"
L["Systems_ModuleFrameMover"] = "Frame Mover"
L["Systems_ModuleFramework"] = "Sistema de módulos"
L["Systems_ModuleList"] = "Módulos registrados"
L["Systems_ModuleLoot"] = "Ventanas de botín"
L["Systems_ModuleOff"] = "%s: desactivado. Se cambia en %s."
L["Systems_ModuleOn"] = "%s: activado. Se cambia en %s."
L["Systems_ModuleSpellAlerts"] = "Alertas de hechizo"
L["Systems_ModuleState"] = "Tipo: %s\nEstado: %s"
L["Systems_ModuleWorldMarker"] = "Botones de marcadores del mundo"
L["Systems_OpenPage"] = "Abrir su página"
L["Systems_PerformanceMonitor"] = "Monitor de rendimiento"
L["Systems_Profiles"] = "Sistema de perfiles"
L["Systems_ProfilesMoved"] = "|cffffcc00La administración de perfiles cambió de lugar|r\n\nAhora todos los perfiles se administran en la página unificada de perfiles.\n\nAbre la página |cff88ccffPerfiles|r para administrar los perfiles de Core, Skins y las barras de acción, las asignaciones DualSpec, los interruptores de vínculo de los ámbitos y la exportación e importación."
L["Systems_Statistics"] = "Estadísticas actuales"
L["Systems_StatisticsNone"] = "Datos de rendimiento no disponibles"
L["Systems_StatisticsText"] = "Memoria: %.2f MB (máx.: %.2f MB)\nCPU: %.2f ms (máx.: %.2f ms)\nCuadros: %.1f FPS (mín.: %.1f FPS)"
L["Systems_Validation"] = "Estado de la validación"
L["Systems_ValidationFailed"] = "La validación falló:"
L["Systems_ValidationPassed"] = "¡Validación superada!"
L["Systems_ValidationRun"] = "Ejecutar la validación"
L["Systems_ValidationText"] = "Validado: %s\nSuperado: %s\nErrores: %d\nAdvertencias: %d"
--[[Translation missing --]]
--[[ L["Tooltips"] = "Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursor"] = "At Cursor"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_AtCursorDesc"] = "Position the tooltip at the cursor by default."--]] 
L["Tooltips_CursorAnchor"] = "Anclar al cursor"
L["Tooltips_CursorAnchorDesc"] = "La descripción emergente predeterminada sigue al cursor del ratón: unidades y objetos del mundo, marcos de unidad y botones de acción (mientras el ajuste UberTooltips del juego esté activado, como viene de forma predeterminada). Las descripciones que se colocan por su cuenta, como las de los marcadores del mapa y los objetos de las bolsas, se quedan donde están.\n\n|cff888888Si está desactivado, se conserva la posición predeterminada, que se ajusta en el modo Edición con la descripción emergente del HUD.|r"
L["Tooltips_CursorOff"] = "\"Lado\" y los desplazamientos están atenuados mientras \"Anclar al cursor\" esté desactivado."
L["Tooltips_CursorSide"] = "Lado"
L["Tooltips_CursorSideDesc"] = "A qué lado del cursor se abre la descripción emergente."
L["Tooltips_CursorXDesc"] = "Desplazamiento horizontal desde el cursor."
L["Tooltips_CursorYDesc"] = "Desplazamiento vertical desde el cursor."
L["Tooltips_EnemyForces"] = "Fuerzas enemigas"
--[[Translation missing --]]
--[[ L["Tooltips_ShowIDs"] = "Show object IDs"--]] 
L["Tooltips_ShowIDsDesc"] = "El ID de objetos, hechizos, auras y criaturas, y de las misiones en el mapa, en el registro de misiones y en el seguimiento de objetivos. Se omite donde el juego lo oculta."
--[[Translation missing --]]
--[[ L["Tooltips_ShowRealm"] = "Show realm names"--]] 
--[[Translation missing --]]
--[[ L["Tooltips_ShowTitles"] = "Show player titles"--]] 
L["Tracker_BossFade"] = "Desvanecer en los combates con jefes"
L["Tracker_BossFadeDesc"] = "Desvanece el seguimiento desde que empieza el combate con un jefe hasta que termina el encuentro, en cualquier instancia o en el mundo abierto. No durante una piedra angular mítica+, donde el seguimiento contiene el temporizador."
L["Tracker_CombatFade"] = "Desvanecer según el combate"
L["Tracker_CombatFadeDesc"] = "Da al seguimiento las opacidades de abajo, según el combate, el objetivo y la salud."
L["Tracker_Conflict"] = "|cffff6600RealUI Tracker:|r desactivado — entra en conflicto con %s. Desinstálalo para usar RealUI Tracker."
L["Tracker_Context"] = "Contexto"
L["Tracker_Desc"] = "Desvanece el seguimiento de objetivos de Blizzard en combate, en los combates con jefes y en los tipos de instancia que elijas, agrega un botón de objeto de misión y muestra el recuento de misiones, la capacidad del registro de misiones y las misiones listas para entregar.\n\nSe ajustan en otro lugar: la posición y la altura del seguimiento, en el modo Edición de Blizzard; su aspecto, con \"Aplicar aspecto al seguimiento de objetivos\" en la página \"Apariencia\"; y la tecla del botón de objeto, en Asignación de teclas > Accesorios (AddOns) > RealUI Tracker."
L["Tracker_Display"] = "Visualización"
L["Tracker_FadeFriendly"] = "Objetivo amistoso"
L["Tracker_FadeHostile"] = "Objetivo hostil"
L["Tracker_FadeHurt"] = "Herido / poder bajo"
L["Tracker_Hide"] = "Ocultar en instancias"
L["Tracker_HideDesc"] = "Oculta el seguimiento automáticamente en los tipos de instancia elegidos abajo."
L["Tracker_HideIn"] = "Ocultar el seguimiento en:"
L["Tracker_HideNote"] = "El seguimiento se desvanece por completo en estos tipos de instancia y vuelve cuando sales. Sigue respondiendo a los clics en su lugar, incluidos los botones de objetos de misión."
L["Tracker_ItemButton"] = "Botón de objeto"
L["Tracker_ItemButtonBinding"] = "Usar el objeto de la misión más cercana"
L["Tracker_ItemButtonDrag"] = "Arrastra con el botón derecho para mover"
L["Tracker_ItemButtonNote"] = "El clic izquierdo o la tecla asignada usan el objeto. Arrastra con el botón derecho para mover el botón. La tecla se asigna en Asignación de teclas > Accesorios (AddOns) > RealUI Tracker. Los cambios hechos en combate se aplican cuando este termina."
L["Tracker_ItemButtonResetDesc"] = "Devuelve el botón a su lugar predeterminado."
L["Tracker_ItemButtonShow"] = "Mostrar el botón de objeto de misión"
L["Tracker_ItemButtonShowDesc"] = "Muestra un botón para el objeto utilizable de la misión más cercana, o de la misión marcada en el mapa si tiene uno."
L["Tracker_Mouseover"] = "Mostrar al pasar el ratón"
L["Tracker_MouseoverOpacity"] = "Opacidad al desvanecer"
L["Tracker_MouseoverReveal"] = "Revelar al pasar el ratón"
L["Tracker_MouseoverRevealDesc"] = "Fuera de combate, mantiene desvanecido el seguimiento hasta que el ratón esté sobre él."
L["Tracker_QuestCapacity"] = "Capacidad del registro de misiones"
L["Tracker_QuestCapacityDesc"] = "Muestra qué tan lleno está el registro de misiones en el encabezado superior del seguimiento, p. ej. 12/35. En naranja a tres o menos del límite, en rojo cuando está lleno."
L["Tracker_QuestCount"] = "Recuento de misiones"
L["Tracker_QuestCountDesc"] = "Muestra el número de elementos en seguimiento en el encabezado de cada módulo."
L["Tracker_QuestNumber"] = "Misión %d"
L["Tracker_TurnInColor"] = "Color de entrega"
L["Tracker_TurnInColorDesc"] = "Muestra en verde los títulos de las misiones listas para entregar."
L["Tracker_Wowhead"] = "Vínculo a Wowhead"
L["Tracker_WowheadDesc"] = "Agrega \"Vínculo a Wowhead\" al menú del clic derecho de las misiones en el seguimiento y en el registro de misiones."
L["Tracker_WowheadHint"] = "Ctrl+C para copiar, Esc para cerrar"
L["Tracker_WowheadMenu"] = "Vínculo a Wowhead"
L["Tutorial_Components"] = "Componentes modulares"
L["Tutorial_ComponentsText"] = "RealUI se compone de addons separados: barras de acción, placas de nombre, bolsas, descripciones emergentes, seguimiento de misiones y más.\n\n• Activa o desactiva cada uno en |cffffcc00/realadv|r > Componentes.\n• Desactiva uno si prefieres usar otro addon para lo mismo.\n• Un cambio ahí necesita recargar la interfaz."
L["Tutorial_Finish"] = "¡Tutorial completado!"
L["Tutorial_FinishText"] = "Algunas cosas que vale la pena probar primero:\n\n• Marca \"%s\" en la barra de |cffffcc00/realui|r para arrastrar los marcos del HuD. Desmárcalo cuando termines.\n• |cffffcc00/rab bind|r: apunta a un botón de acción y presiona una tecla para asignarla.\n• |cffffcc00/realui display|r: escala de la interfaz y tamaño del texto para tu pantalla.\n\n|cffffcc00/tutorial|r vuelve a abrir esta ventana y |cffffcc00/tutorial help|r muestra más comandos."
L["Tutorial_Help"] = "Consejos de configuración"
L["Tutorial_HelpText"] = "• |cffffcc00/realui setup|r: volver a hacer la configuración inicial.\n• |cffffcc00/realui display|r: escala de la interfaz y tamaño del texto para tu pantalla.\n• |cffffcc00/realui newdefaults|r: ver los valores predeterminados que han cambiado y elegir los que quieras.\n• |cffffcc00/realui editmode reset|r: rehacer los dos diseños de RealUI del modo Edición.\n• |cffffcc00/realui reset|r: empezar de cero; pregunta qué restablecer.\n• |cffffcc00/rab|r y |cffffcc00/rnp|r: ajustes de las barras de acción y de las placas de nombre.\n• |cffffcc00/rab bind|r: asignar teclas apuntando a un botón.\n• |cffffcc00/rl|r: recargar la interfaz."
L["Tutorial_Interface"] = "La interfaz de un vistazo"
L["Tutorial_InterfaceText"] = "• El HuD alrededor de tu personaje muestra tus datos y los de tu objetivo: salud, recurso, barras de lanzamiento, beneficios y perjuicios.\n• Las barras de acción están debajo del HuD y a un lado de la pantalla.\n• La barra de información recorre el borde inferior: reloj, durabilidad, monedas y más. Apunta a un bloque para ver los detalles.\n• El minimapa está en la esquina superior izquierda."
L["Tutorial_Layouts"] = "Diseños"
L["Tutorial_LayoutsText"] = "RealUI tiene dos diseños: %s y %s.\n\n• El diseño cambia con tu especialización.\n• Cada diseño guarda sus propias posiciones y tamaños, así que ajusta el que estés usando.\n• |cffffcc00/layoutswitch 1|r y |cffffcc00/layoutswitch 2|r lo cambian a mano."
L["Tutorial_Welcome"] = "¡Te damos la bienvenida a RealUI!"
L["Tutorial_WelcomeText"] = "RealUI sustituye la mayor parte de la interfaz del juego. Dos comandos abren sus ajustes:\n\n• |cffffcc00/realui|r abre la barra de ajustes. Cada icono abre su página.\n• |cffffcc00/realadv|r abre la ventana con todos los ajustes. La página \"Resumen\" dice qué hay en cada sitio.\n\nLa mayoría de los cambios se ven al momento. Si alguno necesita recargar, RealUI te pregunta al cerrar la ventana."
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
