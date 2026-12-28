local _, ns = ...
local locale = GetLocale()
local aliases = { esMX="esES", ptPT="ptBR" }
locale = aliases[locale] or locale
-- Category names follow the ids in Catalog.lua. Emote commands come from WoW.
local titles = {
    frFR="Salutations|Bonjour|Départ|Politesse|Éloges|Loisirs|Rires|Fête|Blagues|Animaux|Affection|Romance|Proximité|Soutien|Timidité|Émotions|Joie|Surprise|Tristesse|Peur|Dépit|Dialogue|Réponses|Paroles|Pensées|Regards|Demandes|Groupe|Attaque|Défense|Ordres|Voyage|Conflit|Menaces|Moqueries|Bagarre|Colère|Actions|Postures|Gestes|Repas|Santé|Fatigue|Manies",
    esES="Saludos|Hola|Despedida|Cortesía|Elogios|Diversión|Risas|Fiesta|Bromas|Animales|Afecto|Romance|Cercanía|Apoyo|Timidez|Emociones|Alegría|Sorpresa|Tristeza|Miedo|Disgusto|Diálogo|Respuestas|Hablar|Ideas|Miradas|Peticiones|Grupo|Ataque|Defensa|Órdenes|Viaje|Conflicto|Amenazas|Burlas|Pelea|Enfado|Acciones|Posturas|Gestos|Comida|Salud|Cansancio|Hábitos",
    itIT="Saluti|Ciao|Congedo|Cortesia|Elogi|Svago|Risate|Festa|Scherzi|Animali|Affetto|Amore|Vicinanza|Sostegno|Timidezza|Emozioni|Gioia|Sorpresa|Tristezza|Paura|Disagio|Dialogo|Risposte|Parole|Pensieri|Sguardi|Richieste|Gruppo|Attacco|Difesa|Ordini|Viaggio|Conflitto|Minacce|Scherzi|Rissa|Rabbia|Azioni|Pose|Gesti|Cibo|Salute|Stanchezza|Abitudini",
    ptBR="Saudações|Olá|Despedida|Cortesia|Elogios|Diversão|Risadas|Festa|Piadas|Animais|Afeto|Romance|Carinho|Apoio|Timidez|Emoções|Alegria|Surpresa|Tristeza|Medo|Desgosto|Conversa|Respostas|Fala|Ideias|Olhares|Pedidos|Grupo|Ataque|Defesa|Ordens|Viagem|Conflito|Ameaças|Provocar|Briga|Raiva|Ações|Poses|Gestos|Comida|Saúde|Cansaço|Hábitos",
    ruRU="Приветствия|Встреча|Прощание|Вежливость|Похвала|Веселье|Смех|Праздник|Шутки|Животные|Симпатия|Романтика|Близость|Поддержка|Смущение|Эмоции|Радость|Удивление|Грусть|Страх|Досада|Общение|Ответы|Речь|Мысли|Взгляды|Просьбы|Группа|Атака|Защита|Команды|Путь|Конфликт|Угрозы|Насмешки|Драка|Гнев|Действия|Позы|Жесты|Еда|Здоровье|Усталость|Привычки",
    koKR="인사|만남|작별|예의|칭찬|재미|웃음|축하|농담|동물|애정|사랑|친밀감|위로|수줍음|감정|기쁨|놀람|슬픔|두려움|불만|대화|대답|말하기|생각|시선|부탁|파티|공격|방어|지시|여행|갈등|위협|도발|다툼|분노|행동|자세|손짓|음식|건강|피로|습관",
    zhCN="问候|见面|告别|礼貌|赞扬|娱乐|笑声|庆祝|玩笑|动物|亲密|浪漫|亲近|安慰|害羞|情绪|喜悦|惊讶|悲伤|恐惧|不满|交谈|回答|说话|思考|眼神|请求|队伍|进攻|防御|指挥|旅行|冲突|威胁|嘲弄|打闹|愤怒|动作|姿势|手势|饮食|健康|疲劳|习惯",
    zhTW="問候|見面|告別|禮貌|讚揚|娛樂|笑聲|慶祝|玩笑|動物|親密|浪漫|親近|安慰|害羞|情緒|喜悅|驚訝|悲傷|恐懼|不滿|交談|回答|說話|思考|眼神|請求|隊伍|進攻|防禦|指揮|旅行|衝突|威脅|嘲弄|打鬧|憤怒|動作|姿勢|手勢|飲食|健康|疲勞|習慣",
}
local labels = {
    enUS={"Toggle emote wheel","Back","Close","More","Left click to open • Drag to move","Right click to hide • /ew map to restore"},
    deDE={"Emote-Rad öffnen/schließen","Zurück","Schließen","Weitere","Linksklick öffnet das Rad • Ziehen verschiebt das Symbol","Rechtsklick blendet es aus • /ew map blendet es ein"},
    frFR={"Afficher/masquer la roue","Retour","Fermer","Autres","Clic gauche pour ouvrir • Glisser pour déplacer","Clic droit pour masquer • /ew map pour afficher"},
    esES={"Alternar rueda de gestos","Volver","Cerrar","Más","Clic izquierdo para abrir • Arrastra para mover","Clic derecho para ocultar • /ew map para mostrar"},
    itIT={"Mostra/nascondi ruota","Indietro","Chiudi","Altro","Clic sinistro per aprire • Trascina per spostare","Clic destro per nascondere • /ew map per mostrare"},
    ptBR={"Alternar roda de gestos","Voltar","Fechar","Mais","Clique esquerdo para abrir • Arraste para mover","Clique direito para ocultar • /ew map para exibir"},
    ruRU={"Открыть/закрыть колесо","Назад","Закрыть","Ещё","ЛКМ открывает • Перетащите для перемещения","ПКМ скрывает • /ew map возвращает"},
    koKR={"감정표현 휠 열기/닫기","뒤로","닫기","기타","왼쪽 클릭으로 열기 • 드래그로 이동","오른쪽 클릭으로 숨기기 • /ew map으로 표시"},
    zhCN={"开关表情轮盘","返回","关闭","更多","左键打开 • 拖动移动","右键隐藏 • /ew map 显示"},
    zhTW={"開關表情輪盤","返回","關閉","更多","左鍵開啟 • 拖曳移動","右鍵隱藏 • /ew map 顯示"},
}
ns.L = labels[locale] or labels.enUS
BINDING_HEADER_EMOTEWHEEL = "EmoteWheel"
BINDING_NAME_EMOTEWHEEL_TOGGLE = ns.L[1]
local names = {}
for name in (titles[locale] or ""):gmatch("[^|]+") do names[#names+1] = name end
function ns.title(group)
    return names[group.id] or (locale=="deDE" and group.de) or group.en
end

local laughter = {
    LAUGH="Lachen", SMILE="Lächeln", GIGGLE="Kichern", CHUCKLE="Schmunzeln",
    ROFL="ROFL", GUFFAW="Prusten", CACKLE="Gackern", SNICKER="Feixen",
}
function ns.emoteLabel(token, command)
    if locale=="deDE" and laughter[token] then return laughter[token] end
    return (command or token:lower()):gsub("^%l",string.upper)
end

local favorites = {
    enUS={"Favorites","Shift-click an emote to pin it","Shift-click to unpin","All 8 slots are full. Unpin an emote first."},
    deDE={"Favoriten","Umschalt + Klick auf ein Emote zum Anheften","Umschalt + Klick zum Entfernen","Alle 8 Plätze sind belegt. Entferne zuerst einen Favoriten."},
    frFR={"Favoris","Maj + clic sur une émote pour l’épingler","Maj + clic pour retirer","8 favoris sur 8. Retirez d’abord une émote."},
    esES={"Favoritos","Mayús + clic en un gesto para fijarlo","Mayús + clic para quitar","8 de 8. Quita un favorito primero."},
    itIT={"Preferiti","Maiusc + clic su un gesto per aggiungerlo","Maiusc + clic per rimuovere","8 su 8. Rimuovi prima un preferito."},
    ptBR={"Favoritos","Shift + clique em um gesto para fixar","Shift + clique para remover","8 de 8. Remova um favorito primeiro."},
    ruRU={"Избранное","Shift + щелчок по эмоции для добавления","Shift + щелчок для удаления","Заняты все 8 мест. Сначала удалите эмоцию."},
    koKR={"즐겨찾기","Shift + 클릭으로 감정표현 추가","Shift + 클릭으로 제거","8칸이 모두 찼습니다. 먼저 하나를 제거하세요."},
    zhCN={"收藏","Shift + 点击表情即可收藏","Shift + 点击取消收藏","8个位置已满，请先取消一个收藏。"},
    zhTW={"收藏","Shift + 點擊表情即可收藏","Shift + 點擊取消收藏","8個位置已滿，請先取消一個收藏。"},
}
ns.favText = favorites[locale] or favorites.enUS

local dragHints = {
    enUS="Drag to move or swap favorites",
    deDE="Ziehen zum Verschieben oder Tauschen",
    frFR="Faites glisser pour déplacer ou échanger des favoris",
    esES="Arrastra para mover o intercambiar favoritos",
    itIT="Trascina per spostare o scambiare i preferiti",
    ptBR="Arraste para mover ou trocar favoritos",
    ruRU="Перетащите, чтобы переместить или поменять местами",
    koKR="드래그하여 즐겨찾기 이동 또는 위치 교환",
    zhCN="拖动以移动或交换收藏位置",
    zhTW="拖曳以移動或交換收藏位置",
}
ns.dragHint=dragHints[locale] or dragHints.enUS
