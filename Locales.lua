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
    enUS={"Open emote menu","Back","Close","More","Left click to open • Drag to move","Right click for settings"},
    deDE={"Emote-Menü öffnen","Zurück","Schließen","Weitere","Linksklick öffnet das Menü • Ziehen verschiebt das Symbol","Rechtsklick öffnet die Einstellungen"},
    frFR={"Ouvrir les émotes","Retour","Fermer","Autres","Clic gauche pour ouvrir • Glisser pour déplacer","Clic droit pour les réglages audio"},
    esES={"Abrir menú de gestos","Volver","Cerrar","Más","Clic izquierdo para abrir • Arrastra para mover","Clic derecho para ajustar el sonido"},
    itIT={"Apri menu gesti","Indietro","Chiudi","Altro","Clic sinistro per aprire • Trascina per spostare","Clic destro per le impostazioni audio"},
    ptBR={"Abrir menu de gestos","Voltar","Fechar","Mais","Clique esquerdo para abrir • Arraste para mover","Clique direito para configurar o som"},
    ruRU={"Открыть меню эмоций","Назад","Закрыть","Ещё","ЛКМ открывает • Перетащите для перемещения","ПКМ открывает настройки звука"},
    koKR={"감정표현 메뉴 열기","뒤로","닫기","기타","왼쪽 클릭으로 열기 • 드래그로 이동","오른쪽 클릭으로 소리 설정 열기"},
    zhCN={"打开表情菜单","返回","关闭","更多","左键打开 • 拖动移动","右键打开音效设置"},
    zhTW={"開啟表情選單","返回","關閉","更多","左鍵開啟 • 拖曳移動","右鍵開啟音效設定"},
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

local settings = {
    enUS={"Sound effects","Volume","Find sound or emote","Preview","No matches"},
    deDE={"Soundeffekte","Lautstärke","Sound oder Emote suchen","Anhören","Keine Treffer"},
    frFR={"Effets sonores","Volume","Chercher un son ou une émote","Écouter","Aucun résultat"},
    esES={"Efectos de sonido","Volumen","Buscar sonido o gesto","Escuchar","Sin resultados"},
    itIT={"Effetti sonori","Volume","Cerca suono o gesto","Ascolta","Nessun risultato"},
    ptBR={"Efeitos sonoros","Volume","Buscar som ou gesto","Ouvir","Sem resultados"},
    ruRU={"Звуковые эффекты","Громкость","Найти звук или эмоцию","Слушать","Нет совпадений"},
    koKR={"효과음","음량","소리 또는 감정표현 검색","미리 듣기","검색 결과 없음"},
    zhCN={"音效","音量","搜索声音或表情","试听","无匹配项"},
    zhTW={"音效","音量","搜尋聲音或表情","試聽","找不到結果"},
}
ns.settingsText=settings[locale] or settings.enUS

local soundNames = {
    enUS="Anvil|Bark|Birdsong|Boing|Boop|Breath|Breeze|Chirp|Applause|Fabric|Cough|Crackle|Bell|Droplet|Fart|Gasp|Gloom|Growl|Gulp|High five|Heartbeat|Hiccup|Horn|Magic|Meow|Moo|Backpack|Page turn|Pat|Pop|Punch|Purr|Question|Rumble|Scratch|Sparkle|Shock|Sigh|Slap|Slide whistle|Finger snap|Sneeze|Sniff|Snore|Snort|Squeak|Steel|Footsteps|Swish|Tap|Thud|Tickle",
    deDE="Amboss|Bellen|Vogelzwitschern|Federn|Stups|Atemzug|Windhauch|Piepsen|Applaus|Stoffrascheln|Husten|Knacken|Glocke|Tropfen|Furz|Schnappen nach Luft|Düstere Stimmung|Knurren|Schlucken|Abklatschen|Herzschlag|Schluckauf|Horn|Magie|Miauen|Muhen|Rucksack|Umblättern|Tätscheln|Plopp|Faustschlag|Schnurren|Frage|Grollen|Kratzen|Funkeln|Schreck|Seufzen|Ohrfeige|Zugpfeife|Fingerschnippen|Niesen|Schniefen|Schnarchen|Schnauben|Quietschen|Stahl|Schritte|Zischen|Klopfen|Aufprall|Kitzeln",
    frFR="Enclume|Aboiement|Chant d’oiseau|Ressort|Pichenette|Souffle|Brise|Pépiement|Applaudissements|Tissu|Toux|Craquement|Cloche|Goutte|Pet|Sursaut|Mélancolie|Grognement|Gorgée|Tape dans la main|Cœur|Hoquet|Cor|Magie|Miaulement|Meuglement|Sac à dos|Page tournée|Tapotement|Bulle|Coup de poing|Ronronnement|Question|Grondement|Grattement|Scintillement|Choc|Soupir|Gifle|Sifflet|Claquement de doigts|Éternuement|Reniflement|Ronflement|Ébrouement|Couinement|Acier|Pas|Sifflement|Coup léger|Chute|Chatouilles",
    esES="Yunque|Ladrido|Canto de ave|Resorte|Toque|Aliento|Brisa|Pío|Aplausos|Tela|Tos|Crujido|Campana|Gota|Pedo|Jadeo|Tristeza|Gruñido|Trago|Chocar manos|Latido|Hipo|Cuerno|Magia|Maullido|Mugido|Mochila|Pasar página|Palmadita|Burbuja|Puñetazo|Ronroneo|Pregunta|Retumbo|Rasguño|Destello|Susto|Suspiro|Bofetada|Silbato|Chasquido|Estornudo|Olfateo|Ronquido|Resoplido|Chirrido|Acero|Pasos|Silbido|Golpecito|Impacto|Cosquillas",
    itIT="Incudine|Abbaio|Canto di uccelli|Molla|Tocco|Respiro|Brezza|Cinguettio|Applausi|Tessuto|Tosse|Scricchiolio|Campana|Goccia|Peto|Sussulto|Malinconia|Ringhio|Sorso|Batti cinque|Battito|Singhiozzo|Corno|Magia|Miagolio|Muggito|Zaino|Volta pagina|Pacca|Bolla|Pugno|Fusa|Domanda|Rombo|Graffio|Scintillio|Spavento|Sospiro|Schiaffo|Fischietto|Schiocco di dita|Starnuto|Annusata|Russare|Sbuffo|Squittio|Acciaio|Passi|Sibilo|Colpetto|Tonfo|Solletico",
    ptBR="Bigorna|Latido|Canto de pássaro|Mola|Toque|Respiração|Brisa|Pio|Aplausos|Tecido|Tosse|Estalo|Sino|Gota|Pum|Suspiro de susto|Tristeza|Rosnado|Gole|Toca aqui|Batimento|Soluço|Corneta|Magia|Miado|Mugido|Mochila|Virar página|Tapinha|Bolha|Soco|Ronronar|Pergunta|Estrondo|Arranhão|Brilho|Susto|Suspiro|Tapa|Apito|Estalar dedos|Espirro|Farejar|Ronco|Bufar|Guincho|Aço|Passos|Assobio|Batida|Impacto|Cócegas",
    ruRU="Наковальня|Лай|Пение птиц|Пружина|Тычок|Дыхание|Ветерок|Чириканье|Аплодисменты|Шорох ткани|Кашель|Хруст|Колокольчик|Капля|Пук|Вскрик|Уныние|Рычание|Глоток|Дай пять|Сердцебиение|Икота|Рог|Магия|Мяуканье|Мычание|Рюкзак|Шелест страниц|Похлопывание|Хлопок|Удар кулаком|Мурлыканье|Вопрос|Грохот|Царапанье|Мерцание|Испуг|Вздох|Пощёчина|Свисток|Щелчок пальцами|Чихание|Шмыганье|Храп|Фырканье|Писк|Сталь|Шаги|Свист|Стук|Падение|Щекотка",
    koKR="모루|짖기|새소리|용수철|콕|숨소리|산들바람|짹짹|박수|옷 소리|기침|바삭거림|종|물방울|방귀|헉|우울|으르렁|꿀꺽|하이파이브|심장 박동|딸꾹질|나팔|마법|야옹|음매|배낭|책장 넘기기|토닥이기|톡|주먹질|가르랑|질문|우르릉|긁기|반짝임|충격|한숨|따귀|호루라기|손가락 튕기기|재채기|훌쩍임|코골이|콧방귀|삐걱|강철|발걸음|휙|두드리기|쿵|간지럼",
    zhCN="铁砧|狗叫|鸟鸣|弹簧|轻戳|呼吸|微风|啾啾|掌声|衣料声|咳嗽|咔嚓|铃声|水滴|放屁|吸气|忧郁|低吼|吞咽|击掌|心跳|打嗝|号角|魔法|猫叫|牛叫|背包|翻页|轻拍|气泡|拳击|呼噜|疑问|轰鸣|抓挠|闪光|惊吓|叹气|耳光|滑音哨|响指|喷嚏|吸鼻子|打鼾|喷鼻息|吱吱|钢铁|脚步|嗖|敲击|撞击|挠痒",
    zhTW="鐵砧|狗叫|鳥鳴|彈簧|輕戳|呼吸|微風|啾啾|掌聲|衣料聲|咳嗽|喀嚓|鈴聲|水滴|放屁|吸氣|憂鬱|低吼|吞嚥|擊掌|心跳|打嗝|號角|魔法|貓叫|牛叫|背包|翻頁|輕拍|氣泡|拳擊|呼嚕|疑問|轟鳴|抓撓|閃光|驚嚇|嘆氣|耳光|滑音哨|響指|噴嚏|吸鼻子|打鼾|噴鼻息|吱吱|鋼鐵|腳步|嗖|敲擊|撞擊|搔癢",
}
local ids="anvil bark bird boing boop breath breeze chirp clap cloth cough crack ding drop fart gasp gloom growl gulp hands heart hiccup horn magic meow moo pack page pat pop punch purr question rumble scratch shine shock sigh slap slide snap sneeze sniff snore snort squeak steel steps swish tap thud tickle"
ns.soundNames={}
local nextName=(soundNames[locale] or soundNames.enUS):gmatch("[^|]+")
for id in ids:gmatch("%S+") do ns.soundNames[id]=nextName() end

local keyText = {
    enUS={"Bind key","Click to assign • Right-click to clear","Press a key • Esc to cancel","Already bound to %s","Unavailable in combat","Key unavailable"},
    deDE={"Belegen","Klick zum Belegen • Rechtsklick zum Entfernen","Taste drücken • Esc zum Abbrechen","Bereits belegt durch %s","Im Kampf nicht verfügbar","Taste nicht verfügbar"},
    frFR={"Attribuer","Clic pour attribuer • Clic droit pour effacer","Appuyez sur une touche • Échap pour annuler","Déjà attribuée à %s","Indisponible en combat","Touche indisponible"},
    esES={"Asignar","Clic para asignar • Clic derecho para borrar","Pulsa una tecla • Esc para cancelar","Ya asignada a %s","No disponible en combate","Tecla no disponible"},
    itIT={"Assegna","Clic per assegnare • Clic destro per rimuovere","Premi un tasto • Esc per annullare","Già assegnato a %s","Non disponibile in combattimento","Tasto non disponibile"},
    ptBR={"Atribuir","Clique para atribuir • Clique direito para remover","Pressione uma tecla • Esc para cancelar","Já atribuída a %s","Indisponível em combate","Tecla indisponível"},
    ruRU={"Назначить","Щелчок для назначения • ПКМ для удаления","Нажмите клавишу • Esc для отмены","Уже назначено для %s","Недоступно в бою","Клавиша недоступна"},
    koKR={"지정","클릭하여 지정 • 우클릭하여 해제","키 입력 • Esc로 취소","이미 사용 중인 동작 %s","전투 중 사용 불가","사용할 수 없는 키"},
    zhCN={"绑定","点击绑定 • 右键清除","请按键 • Esc 取消","已绑定至 %s","战斗中不可用","按键不可用"},
    zhTW={"綁定","點擊綁定 • 右鍵清除","請按鍵 • Esc 取消","已綁定至 %s","戰鬥中無法使用","按鍵無法使用"},
}
ns.keyText=keyText[locale] or keyText.enUS

local wheelSize={
    enUS="Wheel size", deDE="Radgröße", frFR="Taille de la roue", esES="Tamaño de rueda",
    itIT="Dimensione ruota", ptBR="Tamanho da roda", ruRU="Размер колеса",
    koKR="휠 크기", zhCN="轮盘大小", zhTW="輪盤大小",
}
ns.wheelSizeLabel=wheelSize[locale] or wheelSize.enUS

local transparency={
    enUS="Transparency", deDE="Transparenz", frFR="Transparence", esES="Transparencia",
    itIT="Trasparenza", ptBR="Transparência", ruRU="Прозрачность", koKR="투명도",
    zhCN="透明度", zhTW="透明度",
}
local nativeHint={
    enUS="WoW sound • Nearby players can hear it",
    deDE="WoW-Ton • Spieler in der Nähe können ihn hören",
    frFR="Son de WoW • Audible par les joueurs proches",
    esES="Sonido de WoW • Los jugadores cercanos pueden oírlo",
    itIT="Suono di WoW • I giocatori vicini possono sentirlo",
    ptBR="Som do WoW • Jogadores próximos podem ouvir",
    ruRU="Звук WoW • Игроки поблизости могут его слышать",
    koKR="WoW 소리 • 근처 플레이어도 들을 수 있습니다",
    zhCN="游戏原声 • 附近的玩家也能听到",
    zhTW="遊戲原聲 • 附近的玩家也能聽到",
}
ns.transparencyLabel=transparency[locale] or transparency.enUS
ns.nativeHint=nativeHint[locale] or nativeHint.enUS

local listText={
    enUS={"List","Wheel","Search emotes","All categories","All groups","WoW sound","Reset"},
    deDE={"Liste","Rad","Emotes suchen","Alle Kategorien","Alle Untergruppen","WoW-Ton","Zurücksetzen"},
    frFR={"Liste","Roue","Chercher une émote","Catégories","Sous-groupes","Son WoW","Réinitialiser"},
    esES={"Lista","Rueda","Buscar gestos","Categorías","Subgrupos","Sonido WoW","Restablecer"},
    itIT={"Lista","Ruota","Cerca gesti","Categorie","Sottogruppi","Suono WoW","Ripristina"},
    ptBR={"Lista","Roda","Buscar gestos","Categorias","Subgrupos","Som do WoW","Redefinir"},
    ruRU={"Список","Колесо","Поиск эмоций","Все категории","Все группы","Звук WoW","Сброс"},
    koKR={"목록","휠","감정표현 검색","모든 분류","모든 그룹","WoW 소리","초기화"},
    zhCN={"列表","轮盘","搜索表情","所有分类","所有分组","游戏原声","重置"},
    zhTW={"清單","輪盤","搜尋表情","所有分類","所有群組","遊戲原聲","重設"},
}
ns.listText=listText[locale] or listText.enUS

local mapText={
    enUS={"Minimap icon","Left click to open","Show the minimap icon. Broker panels can still display EmoteWheel when it is hidden."},
    deDE={"Minimap-Symbol","Linksklick öffnet das Menü","Zeigt das Minimap-Symbol an. In Broker-Leisten bleibt EmoteWheel auch ohne dieses Symbol verfügbar."},
    frFR={"Icône minicarte","Clic gauche pour ouvrir","Affiche l’icône sur la minicarte sans modifier les barres de plugins."},
    esES={"Icono minimapa","Clic izquierdo para abrir","Muestra el icono del minimapa sin cambiar las barras de plugins."},
    itIT={"Icona minimappa","Clic sinistro per aprire","Mostra l’icona sulla minimappa senza modificare le barre dei plugin."},
    ptBR={"Ícone no minimapa","Clique esquerdo para abrir","Mostra o ícone no minimapa sem alterar as barras de plugins."},
    ruRU={"Значок миникарты","ЛКМ открывает меню","Показывает значок на миникарте, не меняя панели плагинов."},
    koKR={"미니맵 아이콘","왼쪽 클릭으로 열기","미니맵 아이콘을 표시합니다. 브로커 패널에는 영향을 주지 않습니다."},
    zhCN={"小地图图标","左键打开","显示小地图图标，不影响数据面板中的入口。"},
    zhTW={"小地圖圖示","左鍵開啟","顯示小地圖圖示，不影響資料面板中的入口。"},
}
ns.mapText=mapText[locale] or mapText.enUS

local playEmoteHint={
    enUS="Left click to perform this emote", deDE="Linksklick führt das Emote aus",
    frFR="Clic gauche pour jouer cette émote", esES="Clic izquierdo para realizar el gesto",
    itIT="Clic sinistro per eseguire il gesto", ptBR="Clique esquerdo para executar o gesto",
    ruRU="ЛКМ для выполнения эмоции", koKR="왼쪽 클릭으로 감정표현 사용",
    zhCN="左键使用此表情", zhTW="左鍵使用此表情",
}
ns.playEmoteHint=playEmoteHint[locale] or playEmoteHint.enUS

local moveHints={
    enUS="Drag to move • Shift-click to reset to cursor",
    deDE="Ziehen zum Verschieben • Umschalt + Klick öffnet das Rad wieder am Mauszeiger",
    frFR="Glisser pour déplacer • Maj + clic pour revenir au curseur",
    esES="Arrastra para mover • Mayús + clic para volver al cursor",
    itIT="Trascina per spostare • Maiusc + clic per tornare al cursore",
    ptBR="Arraste para mover • Shift + clique para voltar ao cursor",
    ruRU="Перетащите для перемещения • Shift + щелчок для возврата к курсору",
    koKR="드래그하여 이동 • Shift + 클릭으로 커서 위치에 열기",
    zhCN="拖动以移动 • Shift + 点击恢复在鼠标位置打开",
    zhTW="拖曳移動 • Shift + 點擊恢復在游標位置開啟",
}
ns.moveHint=moveHints[locale] or moveHints.enUS

local positionText={
    enUS={"Open wheel","At cursor","Saved position"},
    deDE={"Rad öffnen","Am Mauszeiger","Gespeicherte Position"},
    frFR={"Ouvrir la roue","Au curseur","Position enregistrée"},
    esES={"Abrir rueda","En el cursor","Posición guardada"},
    itIT={"Apri ruota","Al cursore","Posizione salvata"},
    ptBR={"Abrir roda","No cursor","Posição salva"},
    ruRU={"Открывать меню","У курсора","Сохранённая позиция"},
    koKR={"휠 열기","커서 위치","저장된 위치"},
    zhCN={"打开转盘","鼠标位置","已保存的位置"},
    zhTW={"開啟轉盤","游標位置","已儲存的位置"},
}
ns.positionText=positionText[locale] or positionText.enUS

local lockText={
    enUS="Lock wheel position and size",
    deDE="Position und Größe des Rads sperren",
    frFR="Verrouiller la position et la taille de la roue",
    esES="Bloquear la posición y el tamaño de la rueda",
    itIT="Blocca posizione e dimensioni della ruota",
    ptBR="Bloquear posição e tamanho da roda",
    ruRU="Закрепить положение и размер колеса",
    koKR="휠 위치 및 크기 잠금",
    zhCN="锁定转盘位置和大小",
    zhTW="鎖定轉盤位置與大小",
}
ns.lockText=lockText[locale] or lockText.enUS

local themes={
    enUS={"Theme","Original"}, deDE={"Design","Original"},
    frFR={"Thème","Original"}, esES={"Tema","Original"},
    itIT={"Tema","Originale"}, ptBR={"Tema","Original"},
    ruRU={"Оформление","Исходное"}, koKR={"테마","기존"},
    zhCN={"主题","原版"}, zhTW={"主題","原版"},
}
ns.themeText=themes[locale] or themes.enUS

local tabs={
    enUS={"General","Sounds","Settings"}, deDE={"Allgemein","Sounds","Einstellungen"},
    frFR={"Général","Sons","Paramètres"}, esES={"General","Sonidos","Ajustes"},
    itIT={"Generale","Suoni","Impostazioni"}, ptBR={"Geral","Sons","Configurações"},
    ruRU={"Общие","Звуки","Настройки"}, koKR={"일반","소리","설정"},
    zhCN={"常规","音效","设置"}, zhTW={"一般","音效","設定"},
}
local tabText=tabs[locale] or tabs.enUS
ns.settingsTabs={tabText[1],ns.themeText[1],tabText[2]}
BINDING_NAME_EMOTEWHEEL_SETTINGS=tabText[3]

local dragonNames={
    deDE="Drachenglut", frFR="Braise draconique", esES="Brasa de dragón",
    itIT="Brace di drago", ptBR="Brasa de dragão", ruRU="Пламя дракона",
    koKR="용의 불꽃", zhCN="龙焰", zhTW="龍焰",
}
ns.dragonName=dragonNames[locale] or "Dragonfire"
