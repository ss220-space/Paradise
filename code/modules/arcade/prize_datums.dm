GLOBAL_DATUM_INIT(global_prizes, /datum/prizes, new())

/datum/prizes
	var/list/prizes = list()

/datum/prizes/New()
	for(var/itempath in subtypesof(/datum/prize_item))
		prizes += new itempath()

/datum/prizes/proc/PlaceOrder(obj/machinery/prize_counter/prize_counter, itemID)
	if(!prize_counter.Adjacent(usr))
		to_chat(usr, span_warning("Подойдите ближе!"))
		return
	if(!prize_counter)
		return 0
	var/datum/prize_item/item = GLOB.global_prizes.prizes[itemID]
	if(!item)
		return 0
	if(prize_counter.tickets >= item.cost)
		new item.typepath(prize_counter.loc)
		prize_counter.tickets -= item.cost
		prize_counter.visible_message(span_notice("Наслаждайтесь призом!"))
		return 1
	else
		prize_counter.visible_message(span_warning("Недостаточно билетов!"))
		return 0

//////////////////////////////////////
//			prize_item datum		//
//////////////////////////////////////

/datum/prize_item
	var/name = "Приз"
	var/desc = "Это не должно отображаться..."
	var/typepath = /obj/item/toy/prizeball
	var/cost = 0

//////////////////////////////////////
//			    Prizes		   	//
//////////////////////////////////////

/datum/prize_item/balloon
	name = "Водяной шарик"
	desc = "Воздушный шарик, наполняемый водой. Можно кинуть в другого человека!"
	typepath = /obj/item/toy/balloon
	cost = 10

/datum/prize_item/spinningtoy
	name = "Игрушечная сингулярность"
	desc = "Выглядит прям как Сингулярность!"
	typepath = /obj/item/toy/spinningtoy
	cost = 15

/datum/prize_item/foam_darts
	name = "Упаковка поролоновых дротиков"
	desc = "Безвредный боезапас для донксофт оружия."
	typepath = /obj/item/ammo_box/foambox
	cost = 20

/datum/prize_item/snappops
	name = "Коробка хлопушек Snap-Pops"
	desc = "Коробка взрывоопасных фейерверков Snap-Pops."
	typepath = /obj/item/storage/box/snappops
	cost = 20

/datum/prize_item/cards
	name = "Колода карт"
	desc = "Кто-нибудь хочет сыграть в дурака на 52 карты?"
	typepath = /obj/item/deck/cards
	cost = 25

/datum/prize_item/eight_ball
	name = "Бильярдный шар-восьмёрка"
	desc = "Мистический шар, способный предсказывать будущее!"
	typepath = /obj/item/toy/eight_ball
	cost = 40

/datum/prize_item/unum
	name = "Колода карт UNUM!"
	desc = "Всеми любимая карточная игра!"
	typepath = /obj/item/deck/unum
	cost = 45

/datum/prize_item/wallet
	name = "Цветной кошелёк"
	desc = "Стильный цветной кошелек для хранения вашей ID карты."
	typepath = /obj/item/storage/wallet/color
	cost = 50

/datum/prize_item/id_sticker
	name = "Наклейка на ID-карту \"Заключённый\""
	desc = "Наклейка, которая сделает любую ID-карту похожей на ID-карту заключенного."
	typepath = /obj/item/id_decal/prisoner
	cost = 50

/datum/prize_item/id_sticker/silver
	name = "Серебряная наклейка для ID-карты"
	desc = "Наклейка, которая сделает любую ID серебряной."
	typepath = /obj/item/id_decal/silver

/datum/prize_item/id_sticker/gold
	name = "Золотая наклейка для ID-карты"
	desc = "Наклейка, которая сделает любую ID золотой."
	typepath = /obj/item/id_decal/gold

/datum/prize_item/id_sticker/centcom
	name = "Наклейка ID-карты Центкома"
	desc = "Наклейка, которая сделает любую ID карту похожей на ID Центрального командования."
	typepath = /obj/item/id_decal/centcom

/datum/prize_item/id_sticker/emag
	name = "Подозрительная наклейка для ID-карты"
	desc = "Наклейка, которая превращает вашу ID карту в нечто подозрительное..."
	typepath = /obj/item/id_decal/emag

/datum/prize_item/flash
	name = "Игрушечный флешер"
	desc = "ААААА! МОИ ГЛАЗА!!!"
	typepath = /obj/item/toy/flash
	cost = 50

/datum/prize_item/minimeteor
	name = "Мини-метеор"
	desc = "Обнаружены метеоры, идущие на столкновение с вашим весёлым временем!"
	typepath = /obj/item/toy/minimeteor
	cost = 50

/datum/prize_item/minigibber
	name = "Миниатюрная мясорубка"
	desc = "Миниатюрная копия кухонного гибера. Наверное, не стоит совать в это пальцы."
	typepath = /obj/item/toy/minigibber
	cost = 60

/datum/prize_item/confetti
	name = "Граната с конфетти"
	desc = "Время тусовок!"
	typepath = /obj/item/grenade/confetti
	cost = 50

/datum/prize_item/paint_box
	name = "Коробка красок"
	desc = "Коробка со случайной краской для покраски мостика в более веселый цвет."
	typepath = /obj/item/random_paint_box
	cost = 75

/datum/prize_item/AI
	name = "Игрушечный ИИ"
	desc = "1. Доставьте максимум удовольствия экипажу."
	typepath = /obj/item/toy/AI
	cost = 75

/datum/prize_item/mech_toy
	name = "Случайная фигурка экзоскелета"
	desc = "Случайная фигурка мехов!"
	typepath = /obj/item/toy/prizeball/mech
	cost = 75

/datum/prize_item/capgun
	name = "Игрушечный револьвер с пистонами"
	desc = "Ты, наверное, думаешь, что тебе выпало .357 карат невезения?"
	typepath = /obj/item/gun/projectile/revolver/capgun
	cost = 75

/datum/prize_item/codex_gigas
	name = "Поддельный Кодекс Гигас"
	desc = "Книга, способная хранить имена самых ужасных демонов в галактике. Стоит записать в неё имя вашего клоуна."
	typepath = /obj/item/toy/codex_gigas/
	cost = 75

/datum/prize_item/rubberducky
	name = "Резиновая уточка"
	desc = "Ваш любимый друг во время купания, лучшая пищялка-крякалка для ванной."
	typepath = /obj/item/bikehorn/rubberducky
	cost = 80

/datum/prize_item/spacesuit
	name = "Коробка с копией скафандра и шлема"
	desc = "Реплика скафандра \"Синдиката\". Не пригоден для использования в космосе."
	typepath = /obj/item/storage/box/fakesyndiesuit
	cost = 90

/datum/prize_item/spraytan
	name = "Спрей-автозагар"
	desc = "Спрей-автозагар. Не попадите в глаза!"
	typepath = /obj/item/reagent_containers/spray/spraytan
	cost = 100

/datum/prize_item/owl
	name = "Фигурка Совы"
	desc = "Помните: герои не становятся ГРИФонами!"
	typepath = /obj/item/toy/owl
	cost = 100

/datum/prize_item/griffin
	name = "Фигурка Грифона"
	desc = "Если вы не можете быть лучшим, вы всегда можете быть ХУДШИМ."
	typepath = /obj/item/toy/griffin
	cost = 100

/datum/prize_item/fakespell
	name = "Бутафорская книга заклинаний"
	desc = "Абсолютно настоящая магия дезинтеграции человека на мелкие кусочки!"
	typepath = /obj/item/spellbook/oneuse/fake_gib
	cost = 100

/datum/prize_item/fakefingergun
	name = "Пособие по пантомиме: пальцевый пистолет"
	desc = "..."
	typepath = /obj/item/spellbook/oneuse/mime/fingergun/fake
	cost = 100

/datum/prize_item/magic_conch
	name = "Волшебная раковина"
	desc = "Если приложить к уху, то можно услышать космо-море!"
	typepath = /obj/item/toy/eight_ball/conch
	cost = 100

/datum/prize_item/foamblade
	name = "Игрушечный армблейд"
	desc = "Идеально подходит для воспроизведения голо-фильмов ужасов."
	typepath = /obj/item/toy/foamblade
	cost = 100

/datum/prize_item/redbutton
	name = "Большая красная кнопка"
	desc = "НАЖМИ НА ЭТО!"
	typepath = /obj/item/toy/redbutton
	cost = 100

/datum/prize_item/nuke
	name = "Игрушечная ядерная боеголовка"
	desc = "Помнит кто коды для активации?"
	typepath = /obj/item/toy/nuke
	cost = 100

/datum/prize_item/blobhat
	name = "Шапка-блоб"
	desc = "У тебя... Что-то... На голове..."
	typepath = /obj/item/clothing/head/blob
	cost = 125

/datum/prize_item/esword
	name = "Игрушечный меч"
	desc = "Пластиковая копия энергетического клинка."
	typepath = /obj/item/toy/sword
	cost = 150

/datum/prize_item/fakespace
	name = "Космическое ковровое покрытие"
	desc = "Стопка напольных плиток с ковровым покрытием, напоминающих космос."
	typepath = /obj/item/stack/tile/fakespace/loaded
	cost = 150

/datum/prize_item/arcadecarpet
	name = "Ковровое покрытие игрового зала"
	desc = "Стопка настоящих аркадных ковровых плиток с подлинными пятнами от прохладительных напитков!"
	typepath = /obj/item/stack/tile/arcade_carpet/loaded
	cost = 150

/datum/prize_item/tommygun
	name = "Игрушечный автомат Томпсона"
	desc = "Реплика Томми-гана, стреляющего дротиками из пенопласта."
	typepath = /obj/item/gun/projectile/shotgun/toy/tommygun
	cost = 175

/datum/prize_item/chainsaw
	name = "Игрушечная бензопила"
	desc = "Полноразмерная модель бензопилы, основанная на той самой Техасской космо-резне бензопилой."
	typepath = /obj/item/twohanded/toy/chainsaw
	cost = 200

/datum/prize_item/headpat
	name = "Перчатки для поглаживаний"
	desc = "Перчатки, которые наполняют вас непреодолимым желанием погладить кого нибудь по голове."
	typepath = /obj/item/clothing/gloves/fingerless/rapid/headpat
	cost = 150

/datum/prize_item/rubbertoolbox
	name = "Резиновый ящик для инструментов"
	desc = "Тренируйте свой робаст!"
	typepath = /obj/item/toy/toolbox
	cost = 200

/datum/prize_item/crossbow
	name = "Игрушечный энергетический арбалет"
	desc = "Игрушечное оружие, сделанное из тагерного пистолета со стильным дизайном контрабандного арбалета."
	typepath = /obj/item/gun/energy/kinetic_accelerator/crossbow/toy
	cost = 300

/datum/prize_item/enforce
	name = "Пистолет Foam Force \"Блюститель\""
	desc = "Точная копия стандартного вооружения службы безопасности НТ."
	typepath = /obj/item/gun/projectile/automatic/toy/pistol/enforcer
	cost = 350

/datum/prize_item/shotgun
	name = "Дробовик Foam Force"
	desc = "Помповый донксофт дробовик со скользящим цевьём для быстрой стрельбы."
	typepath = /obj/item/gun/projectile/shotgun/toy
	cost = 400

/datum/prize_item/bike
	name = "Крутой байк!"
	desc = "Я прикупил огромный байк..."
	typepath = /obj/vehicle/ridden/motorcycle
	cost = 2500

/datum/prize_item/speedbike
	name = "Крутой спидбайк!"
	desc = "Спорим, что вы не сможете его купить? XD"
	typepath =/obj/vehicle/ridden/speedbike/red
	cost = 10000
