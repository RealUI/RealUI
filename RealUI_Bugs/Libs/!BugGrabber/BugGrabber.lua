
local _G = _G
local type, table, tostring, tonumber, print = type, table, tostring, tonumber, print
local GetTime, time = GetTime, time
local playerName = UnitNameUnmodified("player")
local playerGUID = UnitGUID("player")

-----------------------------------------------------------------------
-- Check if we already exist in the global space
-- If we do - bail out early, there's no version checks.
if _G.BugGrabber then return end

-- Disable outdated/conflicting addons
C_AddOns.DisableAddOn("!Swatter")
C_AddOns.DisableAddOn("!ImprovedErrorFrame")

-----------------------------------------------------------------------
-- If we're embedded we create a .BugGrabber object on the addons
-- table, unless we find a standalone !BugGrabber addon.

local bugGrabberParentAddon, parentAddonTable = ...
local STANDALONE_NAME = "!BugGrabber"
if bugGrabberParentAddon ~= STANDALONE_NAME then
	local enabled = C_AddOns.GetAddOnEnableState(STANDALONE_NAME, playerGUID)
	-- RealUI PATCH (re-apply on every BugGrabber update): on WoW Forever the
	-- enable-state lookup answered "All" by name even when the standalone was
	-- disabled, so this bailed with nobody left to define BugGrabber. Upstream
	-- asks by GUID now (and whether it is loadable), which is not yet seen on
	-- Forever. The standalone sorts first and loads at login, so if it is going
	-- to provide BugGrabber it already has (caught at the top of this file);
	-- only defer when it is actually loaded.
	if enabled == 2 and C_AddOns.IsAddOnLoaded(STANDALONE_NAME) then return end -- Bail out
end
if not parentAddonTable.BugGrabber then parentAddonTable.BugGrabber = {} end
local addon = parentAddonTable.BugGrabber

-----------------------------------------------------------------------
-- Global config variables
--

MAX_BUGGRABBER_ERRORS = 500

-- If we get more errors than this per second, we stop all capturing
BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE = 10

-----------------------------------------------------------------------
-- Localization
--

local L = {
	ADDON_CALL_PROTECTED = "[%s] AddOn '%s' tried to call the protected function '%s'.",
	BUGGRABBER_STOPPED = "|cffffff00There are too many errors in your UI. As a result, your game experience may be degraded. Disable or update the failing addons if you don't want to see this message again.|r",
	ERROR_DETECTED = "%s |cffffff00captured, click the link for more information.|r",
	ERROR_UNABLE = "|cffffff00!BugGrabber is unable to retrieve errors from other players by itself. Please install BugSack or a similar display addon that might give you this functionality.|r",
	NO_DISPLAY_1 = "|cffffff00You seem to be running !BugGrabber with no display addon to go along with it. Although a slash command is provided for accessing error reports, a display can help you manage these errors in a more convenient way.|r",
	NO_DISPLAY_2 = "|cffffff00The standard display is called BugSack, and can probably be found on the same site where you found !BugGrabber.|r",
	NO_DISPLAY_STOP = "|cffffff00If you don't want to be reminded about this again, run /stopnag.|r",
	NO_ERRORS = "|cffffff00No errors have been recorded.|r",
	STOP_NAG = "|cffffff00!BugGrabber will not nag about missing a display addon again until next patch.|r",
	USAGE = "|cffffff00Usage: /buggrabber <1-%d>.|r",
}

do
	local locale = GetLocale()
	if locale == "koKR" then
		L.ADDON_CALL_PROTECTED = "[%s] 애드온 '%s'(이)가 보호된 함수 '%s' 호출을 시도했습니다."
		L.BUGGRABBER_STOPPED = "|cffffff00UI에 오류가 너무 많습니다. 결과적으로 게임 경험이 저하될 수 있습니다. 이 메시지를 다시 보지 않으려면 오류가 있는 애드온을 사용 중지하거나 업데이트하세요.|r"
		L.ERROR_DETECTED = "%s |cffffff00수집됨, 자세한 정보는 링크를 클릭하세요.|r"
		L.ERROR_UNABLE = "|cffffff00!BugGrabber는 혼자서 다른 플레이어의 오류를 가져올 수 없습니다. 이 기능을 제공할 수 있는 BugSack이나 비슷한 표시 애드온을 설치해 주세요.|r"
		L.NO_DISPLAY_1 = "|cffffff00당신은 !BugGrabber를 표시 애드온 없이 실행한 것 같습니다. !BugGrabber는 게임 오류 확인을 위한 슬래시 명령어를 제공하고 있지만, 표시 애드온은 당신이 더 편리한 방법으로 이러한 오류를 관리할 수 있게 도와줍니다.|r"
		L.NO_DISPLAY_2 = "|cffffff00표준 표시 애드온은 BugSack이라고 하며, 아마도 !BugGrabber를 구한 동일 사이트에서 찾을 수 있습니다.|r"
		L.NO_DISPLAY_STOP = "|cffffff00만약 이에 대해 다시 알림을 받고 싶지 않다면, /stopnag를 실행하세요.|r"
		L.NO_ERRORS = "|cffffff00기록된 오류가 없습니다.|r"
		L.STOP_NAG = "|cffffff00다음 패치 때까지 !BugGrabber는 표시 애드온이 없다는 알림을 다시 표시하지 않습니다.|r"
		L.USAGE = "|cffffff00사용법: /buggrabber <1-%d>.|r"
	elseif locale == "deDE" then
		L.ADDON_CALL_PROTECTED = "[%s] AddOn '%s' hat versucht, die geschützte Funktion '%s' aufzurufen."
		L.BUGGRABBER_STOPPED = "|cffffff00In deinem UI treten zu viele Fehler auf. Als Folge davon könnte dein Spiel langsamer laufen. Deaktiviere oder aktualisiere die fehlerhaften Addons, wenn du diese Meldung nicht mehr sehen willst.|r"
		L.ERROR_DETECTED = "%s |cffffff00gefangen, klicke auf den Link für mehr Informationen.|r"
		L.ERROR_UNABLE = "|cffffff00!BugGrabber kann selbst keine Fehler von anderen Spielern anzeigen. Bitte installiere BugSack oder ein vergleichbares Display-Addon, das dir diese Funktionalität bietet.|r"
		L.NO_DISPLAY_1 = "|cffffff00Anscheinend benutzt du !BugGrabber ohne dazugehöriges Display-Addon. Zwar bietet !BugGrabber Slash-Befehle, um auf die Fehler zuzugreifen, mit einem Display-Addon wäre die Fehlerverwaltung aber bequemer.|r"
		L.NO_DISPLAY_2 = "|cffffff00Die Standardanzeige heißt BugSack und kann vermutlich auf der Seite gefunden werden, wo du auch !BugGrabber gefunden hast.|r"
		L.NO_DISPLAY_STOP = "|cffffff00Wenn du diesen Hinweis nicht mehr sehen willst, gib /stopnag ein.|r"
		L.NO_ERRORS = "|cffffff00Es wurden keine Fehler aufgezeichnet.|r"
		L.STOP_NAG = "|cffffff00!BugGrabber wird bis zum nächsten Patch nicht mehr auf ein fehlendes Display-Addon hinweisen.|r"
		L.USAGE = "|cffffff00Benutzung: /buggrabber <1-%d>.|r"
	elseif locale == "esES" then
		L.ADDON_CALL_PROTECTED = "[%s] El addon '%s' ha intentado llamar a la función protegida '%s'."
		L.BUGGRABBER_STOPPED = "|cffffff00¡Hay demasiados errores en la interfaz! Esto puede afectar negativamente el rendimiento del juego. Desactiva o actualiza los addons que están causando los errores si no deseas ver este mensaje nunca más.|r"
		L.ERROR_DETECTED = "%s |cffffff00capturado. Haz clic en el vínculo para más información.|r"
		L.ERROR_UNABLE = "|cffffff00!BugGrabber no puede recibir errores de otros jugadores por sí mismo. Instala BugSack o un addon similar que proporcione esta función.|r"
		L.NO_DISPLAY_1 = "|cffffff00Parece que estás usando !BugGrabber sin un addon de visualización para acompañarlo. Aunque !BugGrabber proporciona un comando para ver los errores, un addon de visualización puede proporcionar una interfaz más conveniente.|r"
		L.NO_DISPLAY_2 = "|cffffff00El addon estándar de visualización para !BugGrabber es |r|cff44ff44BugSack|r|cffffff00. Puedes descargarlo desde el mismo lugar donde descargaste !BugGrabber.|r"
		L.NO_DISPLAY_STOP = "|cffffff00Si no quieres ver este mensaje nunca más, ejecuta el comando |r|cff44ff44/stopnag|r|cffffff00.|r"
		L.NO_ERRORS = "|cffffff00No se han registrado errores.|r"
		L.STOP_NAG = "|cffffff00!BugGrabber no te recordará más sobre la falta de un addon de visualización hasta el próximo parche.|r"
		L.USAGE = "|cffffff00Uso: /buggrabber <1-%d>.|r"
	elseif locale == "zhTW" then
		L.ADDON_CALL_PROTECTED = "[%s] 插件 '%s' 嘗試呼叫受保護的函式 '%s'。"
		L.BUGGRABBER_STOPPED = "|cffffff00你的UI有太多的錯誤。這可能導致糟糕的遊戲體驗。如果你不想再次看到這個訊息，請停用或是更新發生錯誤的插件。|r"
		L.ERROR_DETECTED = "%s |cffffff00已捕捉，點擊連結以獲得更多訊息。|r"
		L.ERROR_UNABLE = "|cffffff00!BugGrabber 本身無法取得其他玩家的錯誤。請安裝 BugSack 或類似的錯誤顯示插件來提供這項功能。|r"
		L.NO_DISPLAY_1 = "|cffffff00你似乎沒有搭配 !BugGrabber 執行的錯誤顯示插件。雖然提供了斜線指令來查看錯誤報告，但錯誤顯示插件可以更方便地幫助你管理這些錯誤。|r"
		L.NO_DISPLAY_2 = "|cffffff00標準的錯誤顯示插件名叫 BugSack，可以在找到 !BugGrabber 的網站上找到它。|r"
		L.NO_DISPLAY_STOP = "|cffffff00如果你不希望再次被提醒，請輸入 /stopnag。|r"
		L.NO_ERRORS = "|cffffff00沒有記錄任何錯誤。|r"
		L.STOP_NAG = "|cffffff00在下個版本發佈前，!BugGrabber 將不再提示缺少錯誤顯示插件。|r"
		L.USAGE = "|cffffff00用法：/buggrabber <1-%d>。|r"
	elseif locale == "zhCN" then
		L.ADDON_CALL_PROTECTED = "[%s] 插件 '%s' 尝试调用受保护的函数 '%s'。"
		L.BUGGRABBER_STOPPED = "|cffffff00用户界面有太多的错误。所以，游戏体验会被降低。如不想再看到此信息，请禁用或更新出错的插件。|r"
		L.ERROR_DETECTED = "%s |cffffff00已抓取，点击链接获取更多信息。|r"
		L.ERROR_UNABLE = "|cffffff00!BugGrabber 本身无法获取其他玩家的错误。请安装 BugSack 或类似的错误显示插件来提供此功能。|r"
		L.NO_DISPLAY_1 = "|cffffff00似乎没有与 !BugGrabber 一起运行的错误显示插件。虽然提供了斜线命令来查看错误报告，但错误显示插件可以更便捷地帮助你管理这些错误。|r"
		L.NO_DISPLAY_2 = "|cffffff00标准的错误显示插件名叫 BugSack，可以在找到 !BugGrabber 的网站上找到它。|r"
		L.NO_DISPLAY_STOP = "|cffffff00如果你不希望再次被提醒，请输入 /stopnag。|r"
		L.NO_ERRORS = "|cffffff00没有记录任何错误。|r"
		L.STOP_NAG = "|cffffff00在下个版本发布前，!BugGrabber 将不再提示缺少错误显示插件。|r"
		L.USAGE = "|cffffff00用法：/buggrabber <1-%d>。|r"
	elseif locale == "ruRU" then
		L.ADDON_CALL_PROTECTED = "[%s] Модификация '%s' пыталась вызвать защищенную функцию '%s'."
		L.BUGGRABBER_STOPPED = "|cffffff00Слишком много ошибок в вашем UI (пользовательском интерфейсе). В результате этого может снизиться играбельность. Отключите или обновите модификации, вызывающие сбои, если больше не хотите видеть это сообщение.|r"
		L.ERROR_DETECTED = "%s |cffffff00перехвачен, нажмите на ссылку для получения дополнительной информации.|r"
		L.ERROR_UNABLE = "|cffffff00!BugGrabber не может самостоятельно получить ошибки от других игроков. Пожалуйста, установите BugSack или аналогичные модификации, которые могли бы дать вам эту функциональность.|r"
		L.NO_DISPLAY_1 = "|cffffff00Кажется, !BugGrabber запущен без модификации для отображения информации. Хотя !BugGrabber предоставляет слеш-команды для доступа к внутриигровым ошибкам, модификация, выводящая информацию на экран, может показать их в более удобной форме.|r"
		L.NO_DISPLAY_2 = "|cffffff00Стандартная модификация для вывода информации называется BugSack и может быть найдена там же, где вы нашли !BugGrabber.|r"
		L.NO_DISPLAY_STOP = "|cffffff00Если вам не нравятся напоминания об этом, наберите /stopnag.|r"
		L.NO_ERRORS = "|cffffff00Ошибок не зафиксировано.|r"
		L.STOP_NAG = "|cffffff00!BugGrabber не будет напоминать об отсутствующей модификации, выводящей информацию, до следующего патча.|r"
		L.USAGE = "|cffffff00Использование: /buggrabber <1-%d>.|r"
	elseif locale == "frFR" then
		L.ADDON_CALL_PROTECTED = "[%s] L’AddOn '%s' a tenté d’appeler la fonction protégée '%s'."
		L.BUGGRABBER_STOPPED = "|cffffff00Il y a trop d’erreurs dans votre interface utilisateur. En conséquence, votre expérience de jeu pourrait être dégradée. Désactivez ou mettez à jour les AddOns défaillants si vous ne souhaitez plus voir ce message.|r"
		L.ERROR_DETECTED = "%s |cffffff00capturé, cliquez sur le lien pour plus d’informations.|r"
		L.ERROR_UNABLE = "|cffffff00!BugGrabber ne peut pas récupérer les erreurs des autres joueurs par lui-même. Veuillez installer BugSack ou un autre AddOn d’affichage offrant cette fonctionnalité.|r"
		L.NO_DISPLAY_1 = "|cffffff00Il semble que vous utilisiez !BugGrabber sans AddOn d’affichage associé. Bien qu’une commande slash soit disponible pour consulter les erreurs, un affichage dédié vous permet de les gérer plus facilement.|r"
		L.NO_DISPLAY_2 = "|cffffff00L’affichage standard s’appelle BugSack et peut probablement être trouvé sur le même site que celui où vous avez téléchargé !BugGrabber.|r"
		L.NO_DISPLAY_STOP = "|cffffff00Si vous ne souhaitez plus recevoir ce rappel, utilisez la commande /stopnag.|r"
		L.NO_ERRORS = "|cffffff00Aucune erreur n’a été enregistrée.|r"
		L.STOP_NAG = "|cffffff00!BugGrabber ne vous rappellera plus l’absence d’un AddOn d’affichage jusqu’au prochain patch.|r"
		L.USAGE = "|cffffff00Utilisation : /buggrabber <1-%d>.|r"
	elseif locale == "esMX" then
		L.ADDON_CALL_PROTECTED = "[%s] El addon '%s' ha intentado llamar a la función protegida '%s'."
		L.BUGGRABBER_STOPPED = "|cffffff00¡Hay demasiados errores en la interfaz! Esto puede afectar negativamente el rendimiento del juego. Desactiva o actualiza los addons que están causando los errores si no deseas ver este mensaje nunca más.|r"
		L.ERROR_DETECTED = "%s |cffffff00capturado. Haz clic en el vínculo para más información.|r"
		L.ERROR_UNABLE = "|cffffff00!BugGrabber no puede recibir errores de otros jugadores por sí mismo. Instala BugSack o un addon similar que proporcione esta función.|r"
		L.NO_DISPLAY_1 = "|cffffff00Parece que estás usando !BugGrabber sin un addon de visualización para acompañarlo. Aunque !BugGrabber proporciona un comando para ver los errores, un addon de visualización puede proporcionar una interfaz más conveniente.|r"
		L.NO_DISPLAY_2 = "|cffffff00El addon estándar de visualización para !BugGrabber es |r|cff44ff44BugSack|r|cffffff00. Puedes descargarlo desde el mismo lugar donde descargaste !BugGrabber.|r"
		L.NO_DISPLAY_STOP = "|cffffff00Si no quieres ver este mensaje nunca más, ejecuta el comando |r|cff44ff44/stopnag|r|cffffff00.|r"
		L.NO_ERRORS = "|cffffff00No se han registrado errores.|r"
		L.STOP_NAG = "|cffffff00!BugGrabber no te recordará más sobre la falta de un addon de visualización hasta el próximo parche.|r"
		L.USAGE = "|cffffff00Uso: /buggrabber <1-%d>.|r"
	elseif locale == "ptBR" then
		L.ADDON_CALL_PROTECTED = "[%s] O Addon '%s' tentou chamar a função protegida '%s'."
		L.BUGGRABBER_STOPPED = "|cffffff00Existem muitos erros na sua interface. Como resultado, a experiência com o jogo pode ser desagradável. Desative ou atualize os Addons com falhas, se você não quiser ver essa mensagem novamente.|r"
		L.ERROR_DETECTED = "%s |cffffff00capturado, clique no link para mais informações.|r"
		L.ERROR_UNABLE = "|cffffff00!BugGrabber, por si só, é incapaz de receber erros de outros jogadores. Por favor, instale o BugSack ou um addon de exibição semelhante que ofereça esta funcionalidade.|r"
		L.NO_DISPLAY_1 = "|cffffff00Parece que você está usando o !BugGrabber sem nenhum addon de exibição. Embora haja um comando interno para acessar os relatórios de erros, um addon de exibição pode ajudar a gerenciar esses erros de forma mais conveniente.|r"
		L.NO_DISPLAY_2 = "|cffffff00O addon de exibição padrão se chama BugSack, e provavelmente você o encontrará no mesmo site onde encontrou o !BugGrabber.|r"
		L.NO_DISPLAY_STOP = "|cffffff00Se você não quiser ser lembrado disto novamente, utilize o comando /stopnag.|r"
		L.NO_ERRORS = "|cffffff00Nenhum erro foi registrado.|r"
		L.STOP_NAG = "|cffffff00!BugGrabber não lembrará novamente sobre a ausência de um addon de exibição até o próximo patch.|r"
		L.USAGE = "|cffffff00Uso: /buggrabber <1-%d>.|r"
	elseif locale == "itIT" then
		L.ADDON_CALL_PROTECTED = "[%s] AddOn '%s' ha cercato di chiamare la funzione protetta '%s'."
		L.BUGGRABBER_STOPPED = "|cffffff00Ci sono troppi errori nella tua UI. Di conseguenza, la tua esperienza di gioco potrebbe essere non completamente appagante. Disattiva o aggiorna gli addon che generano questi errori se non vuoi più vedere questo messaggio.|r"
		L.ERROR_DETECTED = "%s |cffffff00catturato, clicca sul link per maggiori informazioni.|r"
		L.ERROR_UNABLE = "|cffffff00!BugGrabber non è capace di recuperare errori da altri giocatori da solo. Per favore, installa BugSack o un addon equivalente per poter visualizzare anche questo tipo di errori.|r"
		L.NO_DISPLAY_1 = "|cffffff00Sembra che tu stia eseguendo !BugGrabber senza alcun addon che ne visualizzi gli errori. Anche se !BugGrabber ha un comando per visualizzarli nella chat, un addon aggiuntivo per visualizzarli potrebbe esserti utile.|r"
		L.NO_DISPLAY_2 = "|cffffff00L'addon standard per la visualizzazione degli errori catturati da !BugGrabber si chiama BugSack, e molto probabilmente lo puoi trovare sullo stesso sito dove hai trovato !BugGrabber.|r"
		L.NO_DISPLAY_STOP = "|cffffff00Se non vuoi visualizzare più questo messaggio, esegui il comando /stopnag.|r"
		L.NO_ERRORS = "|cffffff00Nessun errore è stato registrato.|r"
		L.STOP_NAG = "|cffffff00!BugGrabber non ti ricorderà più la mancanza di un addon di visualizzazione fino alla prossima patch.|r"
		L.USAGE = "|cffffff00Uso: /buggrabber <1-%d>.|r"
	end
end

-----------------------------------------------------------------------
-- Locals
--

-- Should implement :FormatError(errorTable).
local displayObjectName = nil
for i = 1, C_AddOns.GetNumAddOns() do
	local meta = C_AddOns.GetAddOnMetadata(i, "X-BugGrabber-Display")
	if meta then
		local enabled = C_AddOns.GetAddOnEnableState(i, playerGUID)
		if enabled == 2 and C_AddOns.IsAddOnLoadable(i, playerGUID) then
			displayObjectName = meta
			break
		end
	end
end

-- Shorthand to BugGrabberDB.errors
local db = nil

local paused = false
local msgsAllowed = BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE
local msgsAllowedLastTime = GetTime()
local badAddons = {}
local isDisplayRegistered = nil

-----------------------------------------------------------------------
-- Callbacks
--

do
	local tbl = {}
	local function callback()
		isDisplayRegistered = true
	end
	EventRegistry:RegisterCallback("BugGrabber.DisplayRegistered", callback, tbl)
end

-- RealUI PATCH (re-apply on every BugGrabber update, with its three calls of
-- announceError below; upstream calls EventRegistry:TriggerEvent there): a
-- grabbed error is told to RealUI's listeners through this list. TriggerEvent
-- writes the event into Blizzard's shared EventRegistry from the error
-- handler, in whatever execution failed. It now runs only when some other
-- addon has registered for the event.
local announceError
do
	local listeners = {}
	function addon:AddListener(owner, func)
		listeners[owner] = func
		isDisplayRegistered = true
	end

	local EVENT = "BugGrabber.BugGrabbed"
	function announceError(tableID)
		for _, func in next, listeners do
			securecallfunction(func, tableID)
		end
		local ok, wanted = pcall(EventRegistry.HasRegistrantsForEvent, EventRegistry, EVENT)
		if ok and wanted then
			EventRegistry:TriggerEvent(EVENT, tableID)
		end
	end
end

-----------------------------------------------------------------------
-- Utility
--

local function fetchFromDatabase(database, target)
	for i = #database, 1, -1 do
		local err = database[i]
		if type(err) == "table" and not err.source and err.message == target then
			-- This error already exists
			return err, i
		end
	end
end

local function printErrorObject(err)
	local found = nil
	if displayObjectName and _G[displayObjectName] then
		local display = _G[displayObjectName]
		if type(display) == "table" and type(display.FormatError) == "function" then
			found = true
			local formatted = display:FormatError(err)
			print(formatted)
		end
	end
	if not found then
		print(err.message)
		if err.stack then
			print(err.stack)
		end
		if err.locals then
			print(err.locals)
		end
	end
end

local function StoreError(errorObject)
	local newCount = #db + 1
	db[newCount] = errorObject
	-- Save only the last MAX_BUGGRABBER_ERRORS errors (otherwise the SV gets too big)
	if newCount > MAX_BUGGRABBER_ERRORS then
		table.remove(db, 1)
	end
end

-----------------------------------------------------------------------
-- Slash handler
--

local function slashHandler(index)
	local count = #db
	if count == 0 then
		print(L.NO_ERRORS)
		return
	end
	index = tonumber(index)
	local err = type(index) == "number" and db[index] or nil
	if not index or not err or type(err) ~= "table" or type(err.message) ~= "string" then
		local msg = L.USAGE:format(count)
		print(msg)
		return
	end
	printErrorObject(err)
end

-----------------------------------------------------------------------
-- API
--

function addon:StoreError(errorObject) -- XXX remove me eventually
	StoreError(errorObject)
end

do
	EventRegistry:RegisterCallback("SetItemRef", function(_, link)
		local player, tableId = link:match("^addon:buggrabber:([^:]+):(table: [^:]+):")
		if player and tableId then
			addon:HandleBugLink(player, tableId)
		end
	end)

	local chatLinkFormat = "|Haddon:buggrabber:%s:%s:|h|cffff0000[Error %s]|r|h"
	function addon:GetChatLink(errorObject)
		local tableId = tostring(errorObject)
		local tableIdTrimmed = tableId:sub(8) -- Trim away "table: "
		return chatLinkFormat:format(playerName, tableId, tableIdTrimmed)
	end
end

function addon:GetErrorByPlayerAndID(player, tableId)
	if player == playerName then return addon:GetErrorByID(tableId) end
	print(L.ERROR_UNABLE)
end

function addon:GetErrorByID(tableID)
	for i = #db, 1, -1 do
		local err = db[i]
		if tostring(err) == tableID then
			return err
		end
	end
end

function addon:Reset()
	if BugGrabberDB then
		db = {}
		BugGrabberDB.errors = db
		BugGrabberDB.session = 1
		badAddons = {}
	end
end
function addon:GetDB() return db end
function addon:GetSessionId() return BugGrabberDB and BugGrabberDB.session or -1 end
function addon:IsPaused()
	if paused then
		local currentAllowed = msgsAllowed + (GetTime() - msgsAllowedLastTime) * BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE
		if currentAllowed >= 1 then
			paused = false
		end
	end
	return paused
end

function addon:HandleBugLink(player, tableId)
	local errorObject = addon:GetErrorByPlayerAndID(player, tableId)
	if errorObject then
		printErrorObject(errorObject)
	end
end

-----------------------------------------------------------------------
-- Initialization
--

do
	-- Persist defaults and make sure we have sane SavedVariables
	if type(BugGrabberDB) ~= "table" then BugGrabberDB = {} end
	local sv = BugGrabberDB
	if type(sv.session) ~= "number" then sv.session = 0 end
	if type(sv.errors) ~= "table" then sv.errors = {} end

	-- From now on we can persist errors. Create a new session.
	sv.session = sv.session + 1

	-- Determine the correct database
	db = BugGrabberDB.errors -- db is a file-local variable
	-- Cut down on the nr of errors if it is over the MAX_BUGGRABBER_ERRORS
	while #db > MAX_BUGGRABBER_ERRORS do
		table.remove(db, 1)
	end

	if sv.lastSanitation ~= 3 then
		for i = #db, 1, -1 do
			if type(db[i]) ~= "table" or type(db[i].message) == "table" then
				table.remove(db, i)
			end
		end
		sv.lastSanitation = 3
	end

	-- Only warn about missing display if we're running standalone.
	if not displayObjectName and bugGrabberParentAddon == STANDALONE_NAME then
		local _, _, _, currentInterface = GetBuildInfo()
		if type(currentInterface) ~= "number" then currentInterface = 0 end
		if type(sv.stopnag) ~= "number" or sv.stopnag < currentInterface then
			print(L.NO_DISPLAY_1)
			print(L.NO_DISPLAY_2)
			print(L.NO_DISPLAY_STOP)
			_G.SlashCmdList.BugGrabberStopNag = function()
				print(L.STOP_NAG)
				sv.stopnag = currentInterface
			end
			_G.SLASH_BugGrabberStopNag1 = "/stopnag"
		end
	end
end

-----------------------------------------------------------------------
-- Error Handler (12.2+)
--

if C_ScriptErrors then
	local issecretvalue = issecretvalue
	local debugstack, debuglocals = debugstack, debuglocals

	local lastWarningTime = 0

	local function grabError(errorMessage, stack, locals, isLuaError)
		-- Flood protection --
		local curGetTime = GetTime()
		msgsAllowed = msgsAllowed + (curGetTime - msgsAllowedLastTime) * BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE
		msgsAllowedLastTime = curGetTime
		if msgsAllowed < 1 then
			if not paused then
				if bugGrabberParentAddon == STANDALONE_NAME then
					if curGetTime > lastWarningTime + 10 then
						print(L.BUGGRABBER_STOPPED)
						lastWarningTime = curGetTime
					end
				end
				paused = true
			end
			return
		end
		paused = false
		if msgsAllowed > BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE then
			msgsAllowed = BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE
		end
		msgsAllowed = msgsAllowed - 1

		if issecretvalue(errorMessage) then
			print("|cffffff00BugGrabber|r:", errorMessage)
			return
		end
		errorMessage = tostring(errorMessage)
		if isLuaError and errorMessage:find("BugGrabber", nil, true) then
			print("|cffffff00BugGrabber|r:", errorMessage)
			return
		end

		if issecretvalue(stack) then
			stack = "debugstack() returned secrets."
		elseif stack == "" then
			stack = nil
		end

		if issecretvalue(locals) then
			locals = "debuglocals() returned secrets."
		elseif locals == "" then
			locals = nil
		end

		-- Insert the error into the database if it's not there
		-- already. If it is, just increment the counter.
		local errorObject, positionInDatabase = fetchFromDatabase(db, errorMessage)

		if not errorObject then -- New error
			errorObject = {
				message = errorMessage,
				session = addon:GetSessionId(),
				time = time(),
				counter = 1,
				stack = stack,
				locals = locals,
			}
			StoreError(errorObject)
			if not isDisplayRegistered and not displayObjectName then
				local link = addon:GetChatLink(errorObject)
				local msg = L.ERROR_DETECTED:format(link)
				print(msg)
			end
		else -- Old error
			errorObject.counter = (type(errorObject.counter) == "number" and errorObject.counter or 0) + 1
			local session = addon:GetSessionId()
			if errorObject.session ~= session then -- Error from a different session, update it
				-- Do not re-arrange this error in the DB unless it's from an older session
				table.remove(db, positionInDatabase)
				StoreError(errorObject)
				errorObject.time = time()

				errorObject.session = session
				if stack then
					errorObject.stack = stack
					errorObject.locals = locals
				end

				if not isDisplayRegistered and not displayObjectName then
					local link = addon:GetChatLink(errorObject)
					local msg = L.ERROR_DETECTED:format(link)
					print(msg)
				end
			else
				local curTime = time()
				local elapsed = type(errorObject.time) == "number" and (curTime - errorObject.time) or 0
				errorObject.time = curTime
				if elapsed > 10 then
					-- Do not re-arrange this error in the DB unless 10 seconds have elapsed since the last time the error occured (timer will reset if the error is spamming)
					table.remove(db, positionInDatabase)
					StoreError(errorObject)

					if elapsed > 30 then
						-- Throttle the print
						if not isDisplayRegistered and not displayObjectName then
							local link = addon:GetChatLink(errorObject)
							local msg = L.ERROR_DETECTED:format(link)
							print(msg)
						end

						if stack and elapsed > 120 then
							-- More than 2 minutes, update the stack again
							errorObject.stack = stack
							errorObject.locals = locals
						end
					end
				end
			end
		end

		local tableID = tostring(errorObject)
		announceError(tableID)
	end

	ScriptErrorsEventFrame:UnregisterAllEvents() -- Mute Blizz error handler
	ScriptErrorsFrame:Hide()

	local events = {}
	do
		function events:ADDON_ACTION_FORBIDDEN(event, addonName, addonFunc)
			local name = (addonName and addonName ~= "") and addonName or "<name>"
			if not badAddons[name] then
				badAddons[name] = true
				local func = (addonFunc and addonFunc ~= "") and addonFunc or "<func>"
				local msg = L.ADDON_CALL_PROTECTED:format(event, name, func)
				local stack = debugstack(3)
				if not issecretvalue(stack) and not stack then
					stack = "debugstack() returned nil."
				end
				local locals = debuglocals(4)
				grabError(msg, stack, locals, true)
				if paused then
					badAddons[name] = nil
				end
			end
		end
		events.ADDON_ACTION_BLOCKED = events.ADDON_ACTION_FORBIDDEN
		if GameEvent and GameEvent.UnregisterInternalEvent then
			GameEvent.UnregisterInternalEvent("ADDON_ACTION_BLOCKED")
			GameEvent.UnregisterInternalEvent("ADDON_ACTION_FORBIDDEN")
		else
			UIParent:UnregisterEvent("ADDON_ACTION_FORBIDDEN")
			UIParent:UnregisterEvent("ADDON_ACTION_BLOCKED")
		end
	end

	do
		local errorTypePrefixes = {
			[Enum.ScriptErrorType.Xml] = "XML_ERROR: ",
			[Enum.ScriptErrorType.Toc] = "TOC_ERROR: ",
			[Enum.ScriptErrorType.Runtime] = "RUNTIME_ERROR: ",
		}
		local luaErrorType = Enum.ScriptErrorType.Lua
		function events:SCRIPT_ERROR(_, errorType, errorText, stack, locals)
			if issecretvalue(errorText) then
				grabError(errorText)
				return
			end
			if not errorText then
				errorText = ""
			end
			local prefix = errorTypePrefixes[errorType]
			if prefix then
				errorText = prefix .. errorText
			end
			grabError(errorText, stack, locals, errorType == luaErrorType)
		end
	end

	do
		local frame = CreateFrame("Frame")
		frame:SetScript("OnEvent", function(_, event, ...) events[event](events, event, ...) end)
		frame:RegisterEvent("ADDON_ACTION_BLOCKED")
		frame:RegisterEvent("ADDON_ACTION_FORBIDDEN")
		frame:RegisterEvent("SCRIPT_ERROR")
		local function noop() end -- Prevent abusive addons
		frame.RegisterEvent = noop
		frame.UnregisterEvent = noop
		frame.UnregisterAllEvents = noop
		frame.SetScript = noop
	end

	function seterrorhandler() end
end

-----------------------------------------------------------------------
-- Error Handler (Legacy)
--

if not C_ScriptErrors then
	local real_seterrorhandler = seterrorhandler
	local issecretvalue = issecretvalue
	local lastWarningTime = 0

	local grabError
	do
		local GetErrorStack
		do
			local GetCallstackHeight, GetErrorCallstackHeight, debugstack = GetCallstackHeight, GetErrorCallstackHeight, debugstack
			function GetErrorStack() -- This code is lifted from Blizzard's error handler, and adapted to compensate for GetErrorCallstackHeight sometimes being nil
				local currentStackHeight = GetCallstackHeight()
				local errorCallStackHeight = GetErrorCallstackHeight()
				if errorCallStackHeight then
					local errorStackOffset = errorCallStackHeight - 1
					local debugStackLevel = currentStackHeight - errorStackOffset

					local stack = debugstack(debugStackLevel)
					if issecretvalue(stack) then
						return "debugstack() returned secrets.", debugStackLevel
					elseif stack == "" then
						return nil, debugStackLevel
					elseif stack then
						return stack, debugStackLevel
					else
						return "debugstack() returned nil.", debugStackLevel
					end
				else
					local stack = debugstack(3)
					if issecretvalue(stack) then
						return "debugstack() returned secrets.", 3
					elseif stack == "" then
						return nil, 3
					elseif stack then
						return stack, 3
					else
						return "debugstack() returned nil.", 3
					end
				end
			end
		end

		local GetErrorLocals
		do
			local debuglocals = debuglocals
			function GetErrorLocals(level)
				local locals = debuglocals(level)
				if issecretvalue(locals) then
					return "debuglocals() returned secrets."
				elseif locals == "" then
					return nil
				else
					return locals
				end
			end
		end

		function grabError(errorMessage)
			-- Flood protection --
			local curGetTime = GetTime()
			msgsAllowed = msgsAllowed + (curGetTime - msgsAllowedLastTime) * BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE
			msgsAllowedLastTime = curGetTime
			if msgsAllowed < 1 then
				if not paused then
					if bugGrabberParentAddon == STANDALONE_NAME then
						if curGetTime > lastWarningTime + 10 then
							print(L.BUGGRABBER_STOPPED)
							lastWarningTime = curGetTime
						end
					end
					paused = true
				end
				return
			end
			paused = false
			if msgsAllowed > BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE then
				msgsAllowed = BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE
			end
			msgsAllowed = msgsAllowed - 1

			if issecretvalue(errorMessage) then
				print("|cffffff00BugGrabber|r:", errorMessage)
				return
			end
			errorMessage = tostring(errorMessage)
			if issecretvalue(errorMessage) or errorMessage:find("BugGrabber", nil, true) then
				print("|cffffff00BugGrabber|r:", errorMessage)
				return
			end

			-- Insert the error into the database if it's not there
			-- already. If it is, just increment the counter.
			local errorObject, positionInDatabase = fetchFromDatabase(db, errorMessage)

			if not errorObject then -- New error
				errorObject = {
					message = errorMessage,
					session = addon:GetSessionId(),
					time = time(),
					counter = 1,
				}
				StoreError(errorObject) -- Always store the error before checking stack/locals incase something goes wrong whilst calling them
				local stack, level = GetErrorStack()
				errorObject.stack = stack
				errorObject.locals = GetErrorLocals(level)
				if not isDisplayRegistered and not displayObjectName then
					local link = addon:GetChatLink(errorObject)
					local msg = L.ERROR_DETECTED:format(link)
					print(msg)
				end
			else -- Old error
				errorObject.counter = (type(errorObject.counter) == "number" and errorObject.counter or 0) + 1
				local session = addon:GetSessionId()
				if errorObject.session ~= session then -- Error from a different session, update it
					-- Do not re-arrange this error in the DB unless it's from an older session
					table.remove(db, positionInDatabase)
					StoreError(errorObject)
					errorObject.time = time()

					errorObject.session = session
					local stack, level = GetErrorStack()
					errorObject.stack = stack
					errorObject.locals = GetErrorLocals(level)

					if not isDisplayRegistered and not displayObjectName then
						local link = addon:GetChatLink(errorObject)
						local msg = L.ERROR_DETECTED:format(link)
						print(msg)
					end
				else
					local curTime = time()
					local elapsed = type(errorObject.time) == "number" and (curTime - errorObject.time) or 0
					errorObject.time = curTime
					if elapsed > 10 then
						-- Do not re-arrange this error in the DB unless 10 seconds have elapsed since the last time the error occured (timer will reset if the error is spamming)
						table.remove(db, positionInDatabase)
						StoreError(errorObject)

						if elapsed > 30 then
							-- Throttle the print
							if not isDisplayRegistered and not displayObjectName then
								local link = addon:GetChatLink(errorObject)
								local msg = L.ERROR_DETECTED:format(link)
								print(msg)
							end

							if elapsed > 120 then
								-- More than 2 minutes, update the stack again
								local stack, level = GetErrorStack()
								errorObject.stack = stack
								errorObject.locals = GetErrorLocals(level)
							end
						end
					end
				end
			end

			local tableID = tostring(errorObject)
			announceError(tableID)
		end
	end

	local function grabEvent(errorMessage, stack, locals, checkSelf)
		-- Flood protection --
		local curGetTime = GetTime()
		msgsAllowed = msgsAllowed + (curGetTime - msgsAllowedLastTime) * BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE
		msgsAllowedLastTime = curGetTime
		if msgsAllowed < 1 then
			if not paused then
				if bugGrabberParentAddon == STANDALONE_NAME then
					if curGetTime > lastWarningTime + 10 then
						print(L.BUGGRABBER_STOPPED)
						lastWarningTime = curGetTime
					end
				end
				paused = true
			end
			return
		end
		paused = false
		if msgsAllowed > BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE then
			msgsAllowed = BUGGRABBER_ERRORS_PER_SEC_BEFORE_THROTTLE
		end
		msgsAllowed = msgsAllowed - 1

		if issecretvalue(errorMessage) then
			print("|cffffff00BugGrabber|r:", errorMessage)
			return
		end
		errorMessage = tostring(errorMessage)
		if issecretvalue(errorMessage) or (checkSelf and errorMessage:find("BugGrabber", nil, true)) then
			print("|cffffff00BugGrabber|r:", errorMessage)
			return
		end

		if issecretvalue(stack) then
			stack = "debugstack() returned secrets."
		elseif stack == "" then
			stack = nil
		end

		if issecretvalue(locals) then
			locals = "debuglocals() returned secrets."
		elseif locals == "" then
			locals = nil
		end

		-- Insert the error into the database if it's not there
		-- already. If it is, just increment the counter.
		local errorObject, positionInDatabase = fetchFromDatabase(db, errorMessage)

		if not errorObject then -- New error
			errorObject = {
				message = errorMessage,
				session = addon:GetSessionId(),
				time = time(),
				counter = 1,
				stack = stack,
				locals = locals,
			}
			StoreError(errorObject)
			if not isDisplayRegistered and not displayObjectName then
				local link = addon:GetChatLink(errorObject)
				local msg = L.ERROR_DETECTED:format(link)
				print(msg)
			end
		else -- Old error
			errorObject.counter = (type(errorObject.counter) == "number" and errorObject.counter or 0) + 1
			local session = addon:GetSessionId()
			if errorObject.session ~= session then -- Error from a different session, update it
				-- Do not re-arrange this error in the DB unless it's from an older session
				table.remove(db, positionInDatabase)
				StoreError(errorObject)
				errorObject.time = time()

				errorObject.session = session
				if stack then
					errorObject.stack = stack
					errorObject.locals = locals
				end

				if not isDisplayRegistered and not displayObjectName then
					local link = addon:GetChatLink(errorObject)
					local msg = L.ERROR_DETECTED:format(link)
					print(msg)
				end
			else
				local curTime = time()
				local elapsed = type(errorObject.time) == "number" and (curTime - errorObject.time) or 0
				errorObject.time = curTime
				if elapsed > 10 then
					-- Do not re-arrange this error in the DB unless 10 seconds have elapsed since the last time the error occured (timer will reset if the error is spamming)
					table.remove(db, positionInDatabase)
					StoreError(errorObject)

					if elapsed > 30 then
						-- Throttle the print
						if not isDisplayRegistered and not displayObjectName then
							local link = addon:GetChatLink(errorObject)
							local msg = L.ERROR_DETECTED:format(link)
							print(msg)
						end

						if stack and elapsed > 120 then
							-- More than 2 minutes, update the stack again
							errorObject.stack = stack
							errorObject.locals = locals
						end
					end
				end
			end
		end

		local tableID = tostring(errorObject)
		announceError(tableID)
	end

	local events = {}
	do
		local debugstack, debuglocals = debugstack, debuglocals
		function events:ADDON_ACTION_FORBIDDEN(event, addonName, addonFunc)
			local name = (addonName and addonName ~= "") and addonName or "<name>"
			if not badAddons[name] then
				badAddons[name] = true
				local func = (addonFunc and addonFunc ~= "") and addonFunc or "<func>"
				local msg = L.ADDON_CALL_PROTECTED:format(event, name, func)
				local stack = debugstack(3)
				if not issecretvalue(stack) and not stack then
					stack = "debugstack() returned nil."
				end
				local locals = debuglocals(4)
				grabEvent(msg, stack, locals, true)
				if paused then
					badAddons[name] = nil
				end
			end
		end
		events.ADDON_ACTION_BLOCKED = events.ADDON_ACTION_FORBIDDEN
		UIParent:UnregisterEvent("ADDON_ACTION_FORBIDDEN")
		UIParent:UnregisterEvent("ADDON_ACTION_BLOCKED")
		if GameEvent and GameEvent.UnregisterInternalEvent then -- XXX UIParent events are moved to GameEvent in WoW 12.1
			GameEvent.UnregisterInternalEvent("ADDON_ACTION_BLOCKED")
			GameEvent.UnregisterInternalEvent("ADDON_ACTION_FORBIDDEN")
		end
	end

	function events:LUA_WARNING(_, warningText)
		if not warningText then warningText = "" end
		warningText = "LUA_WARNING: " .. warningText
		grabEvent(warningText)
	end
	ScriptErrorsFrame:UnregisterEvent("LUA_WARNING")

	do
		local frame = CreateFrame("Frame")
		frame:SetScript("OnEvent", function(_, event, ...) events[event](events, event, ...) end)
		frame:RegisterEvent("ADDON_ACTION_BLOCKED")
		frame:RegisterEvent("ADDON_ACTION_FORBIDDEN")
		frame:RegisterEvent("LUA_WARNING")
		local function noop() end -- Prevent abusive addons
		frame.RegisterEvent = noop
		frame.UnregisterEvent = noop
		frame.UnregisterAllEvents = noop
		frame.SetScript = noop
	end

	real_seterrorhandler(grabError)
	function seterrorhandler() end
end

-- Set up slash command
SlashCmdList.BugGrabber = slashHandler
SLASH_BugGrabber1 = "/buggrabber"
BugGrabber = setmetatable({}, { __index = addon, __newindex = function() end, __metatable = false })
