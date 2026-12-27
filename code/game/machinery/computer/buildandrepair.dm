/obj/item/circuitboard
	/// Use `board_name` instead of this.
	name = "circuit board"
	icon = 'icons/obj/module.dmi'
	icon_state = "circuit_map"
	item_state = "electronic"
	origin_tech = "programming=2"
	w_class = WEIGHT_CLASS_SMALL
	materials = list(MAT_GLASS=200)
	usesound = 'sound/items/deconstruct.ogg'
	greyscale_colors = CIRCUIT_COLOR_GENERIC
	greyscale_config = /datum/greyscale_config/circuit
	flags = /obj/item::flags | NO_NEW_GAGS_PREVIEW
	abstract_type = /obj/item/circuitboard
	/// Use this instead of `name`. Formats as: `circuit board ([board_name])`
	var/board_name = null
	var/build_path = null
	var/board_type = "computer"
	var/list/req_components = null

/obj/item/circuitboard/computer
	name = "Generic"
	abstract_type = /obj/item/circuitboard/computer

/obj/item/circuitboard/machine
	board_type = "machine"
	abstract_type = /obj/item/circuitboard/machine

/obj/item/circuitboard/drone
	board_type = "drone"
	abstract_type = /obj/item/circuitboard/drone
	var/tech_to_give

/obj/item/circuitboard/Initialize(mapload)
	. = ..()
	format_board_name()

/obj/item/circuitboard/drone/Initialize(mapload)
	. = ..()
	if(!tech_to_give)
		return
	origin_tech = "[tech_to_give]=[rand(3, 6)]"

/obj/item/circuitboard/proc/format_board_name()
	// Keep the raw formatted name for IDs, construction and English search.
	if(get_ru_board_default_suffix())
		gender = FEMALE
		localize_board_description()

	if(board_name) // Should always have this, but just in case.
		name = "[initial(name)] ([board_name])"
	else
		name = "[initial(name)]"

/obj/item/circuitboard/examine(mob/user)
	. = ..()
	if(LAZYLEN(req_components))
		var/localized_board = get_ru_board_default_suffix()
		var/list/nice_list = list()
		for(var/B in req_components)
			var/atom/A = B
			if(!ispath(A))
				continue
			if(localized_board)
				nice_list += "[req_components[A]] × [get_crafting_ru_name(A)]"
			else
				nice_list += list("[req_components[A]] [initial(A.name)]\s")
		if(localized_board)
			. += span_notice("Необходимые компоненты: [russian_list(nice_list)].")
		else
			. += span_notice("Required components: [english_list(nice_list)].")

/// Exact board types supported by the localized catalogue; unknown and foreign boards fall back unchanged.
/obj/item/circuitboard/proc/get_ru_board_default_suffix()
	var/static/list/board_suffixes = list(
		/obj/item/circuitboard/HONKputer = "компьютера HONKputer",
		/obj/item/circuitboard/HolodeckControl = "компьютера управления голопалубой",
		/obj/item/circuitboard/advanced_roboquest_pad = "улучшенной квантовой платформы запросов робототехники",
		/obj/item/circuitboard/aicore = "ядра ИИ",
		/obj/item/circuitboard/aifixer = "восстановителя целостности ИИ",
		/obj/item/circuitboard/air_management = "атмосферного монитора",
		/obj/item/circuitboard/aiupload = "консоли загрузки законов ИИ",
		/obj/item/circuitboard/anomaly_generator = "генератора аномалий",
		/obj/item/circuitboard/arcade/battle = "боевого игрового автомата",
		/obj/item/circuitboard/arcade/orion_trail = "игрового автомата The Orion Trail",
		/obj/item/circuitboard/arcade/slotmachine = "игрового автомата",
		/obj/item/circuitboard/atmos_alert = "консоли атмосферных тревог",
		/obj/item/circuitboard/atmoscontrol = "центрального атмосферного компьютера",
		/obj/item/circuitboard/bci_implanter = "камеры манипуляций НКИ",
		/obj/item/circuitboard/biogenerator = "биогенератора",
		/obj/item/circuitboard/bodyscanner = "медицинского сканера",
		/obj/item/circuitboard/borgupload = "консоли загрузки законов роботов",
		/obj/item/circuitboard/brigcells = "консоли управления камерами брига",
		/obj/item/circuitboard/brs_portable_scanner = "портативного сканера разлома",
		/obj/item/circuitboard/brs_server = "сервера сканирования разлома",
		/obj/item/circuitboard/brs_stationary_scanner = "стационарного сканера разлома",
		/obj/item/circuitboard/camera = "консоли камер наблюдения",
		/obj/item/circuitboard/camera/engineering = "инженерного монитора камер",
		/obj/item/circuitboard/camera/mining = "монитора камер аванпоста",
		/obj/item/circuitboard/camera/telescreen = "телеэкрана",
		/obj/item/circuitboard/camera/telescreen/entertainment = "развлекательного монитора",
		/obj/item/circuitboard/camera/telescreen/nfr = "телеэкрана реактора NFR",
		/obj/item/circuitboard/camera/telescreen/prison = "монитора тюрьмы",
		/obj/item/circuitboard/camera/telescreen/research = "монитора НИО",
		/obj/item/circuitboard/camera/telescreen/singularity = "телеэкрана двигателя сингулярности",
		/obj/item/circuitboard/camera/telescreen/test_chamber = "телеэкрана испытательной камеры",
		/obj/item/circuitboard/camera/telescreen/toxin_chamber = "телеэкрана отдела токсинов",
		/obj/item/circuitboard/camera/wooden_tv = "деревянного телевизора",
		/obj/item/circuitboard/candy_maker = "конфетного автомата",
		/obj/item/circuitboard/card = "консоли кадрового управления",
		/obj/item/circuitboard/card/centcom = "консоли кадрового управления ЦК",
		/obj/item/circuitboard/card/minor = "консоли кадрового управления отдела",
		/obj/item/circuitboard/card/minor/ce = "консоли кадрового управления инженерного отдела",
		/obj/item/circuitboard/card/minor/cmo = "консоли кадрового управления медицинского отдела",
		/obj/item/circuitboard/card/minor/hos = "консоли кадрового управления СБ",
		/obj/item/circuitboard/card/minor/qm = "консоли кадрового управления отдела снабжения",
		/obj/item/circuitboard/card/minor/rd = "консоли кадрового управления НИО",
		/obj/item/circuitboard/cell_charger = "зарядного устройства для батарей",
		/obj/item/circuitboard/chem_dispenser = "химического раздатчика",
		/obj/item/circuitboard/chem_dispenser/beer = "раздатчика алкоголя",
		/obj/item/circuitboard/chem_dispenser/botanical = "ботанического раздатчика",
		/obj/item/circuitboard/chem_dispenser/soda = "раздатчика напитков",
		/obj/item/circuitboard/chem_heater = "химического нагревателя",
		/obj/item/circuitboard/chem_master = "ХимМастера 3000",
		/obj/item/circuitboard/chem_master/condi_master = "КондиМастера 3000",
		/obj/item/circuitboard/circuit_imprinter = "принтера плат",
		/obj/item/circuitboard/clawgame = "игрового автомата с клешнёй",
		/obj/item/circuitboard/clonepod = "капсулы клонирования",
		/obj/item/circuitboard/clonescanner = "ДНК-модификатора",
		/obj/item/circuitboard/cloning = "консоли капсулы клонирования",
		/obj/item/circuitboard/coffeemaker/impressa = "кофемашины \"Импресса Моделло 5\"",
		/obj/item/circuitboard/coffeemaker/standard = "кофемашины \"Моделло 3\"",
		/obj/item/circuitboard/communications = "консоли связи",
		/obj/item/circuitboard/computer/addition_goals = "консоли управления дополнительными целями смены",
		/obj/item/circuitboard/computer/bsa_control = "консоли управления БСА",
		/obj/item/circuitboard/computer/sat_control = "контроллера сети спутников",
		/obj/item/circuitboard/computer/skill_manuals = "консоли магазина руководств",
		/obj/item/circuitboard/crew = "консоли наблюдения за экипажем",
		/obj/item/circuitboard/cryo_tube = "криогенной капсулы",
		/obj/item/circuitboard/cryopodcontrol = "консоли управления криохранилищем",
		/obj/item/circuitboard/cyborgrecharger = "станции зарядки роботов",
		/obj/item/circuitboard/deepfryer = "фритюрницы",
		/obj/item/circuitboard/destructive_analyzer = "деструктивного анализатора",
		/obj/item/circuitboard/dnaforensics = "анализатора ДНК",
		/obj/item/circuitboard/drone_control = "консоли управления дронами",
		/obj/item/circuitboard/electrolyzer = "газового электролизёра",
		/obj/item/circuitboard/emitter = "эмиттера",
		/obj/item/circuitboard/experimentor = "установки \"Э.К.С.П.Е.Р.И-МЕНТОР\"",
		/obj/item/circuitboard/explorer_shuttle = "консоли управления шаттлом исследователей",
		/obj/item/circuitboard/ferry = "консоли управления транспортным паромом",
		/obj/item/circuitboard/ferry/request = "консоли вызова транспортного парома",
		/obj/item/circuitboard/fission_monitor = "консоли мониторинга NGCR",
		/obj/item/circuitboard/gameboard = "виртуальной игровой доски",
		/obj/item/circuitboard/gibber = "мясорубки",
		/obj/item/circuitboard/grill = "гриля",
		/obj/item/circuitboard/grounding_rod = "заземляющего стержня",
		/obj/item/circuitboard/holopad = "голопада ИИ",
		/obj/item/circuitboard/hydroponics = "гидропонного лотка",
		/obj/item/circuitboard/injector_control = "консоли управления инжектором",
		/obj/item/circuitboard/labor_shuttle = "консоли управления шаттлом каторги",
		/obj/item/circuitboard/labor_shuttle/one_way = "консоли управления шаттлом заключённых",
		/obj/item/circuitboard/large_tank_control = "консоли управления газовым резервуаром",
		/obj/item/circuitboard/logistics_core = "консоли ядра логистики",
		/obj/item/circuitboard/machine/HFR_core = "ядра HFR",
		/obj/item/circuitboard/machine/HFR_corner = "углового блока HFR",
		/obj/item/circuitboard/machine/HFR_fuel_input = "впуска топлива HFR",
		/obj/item/circuitboard/machine/HFR_interface = "интерфейса HFR",
		/obj/item/circuitboard/machine/HFR_moderator_input = "впуска замедлителя HFR",
		/obj/item/circuitboard/machine/HFR_waste_output = "вывода отходов HFR",
		/obj/item/circuitboard/machine/bfl_emitter = "излучателя ОБЛ",
		/obj/item/circuitboard/machine/bfl_receiver = "приёмника ОБЛ",
		/obj/item/circuitboard/machine/bluespace_tap = "блюспейс-сборщика",
		/obj/item/circuitboard/machine/bsa/back = "генератора блюспейс-артиллерии",
		/obj/item/circuitboard/machine/bsa/front = "ускорителя блюспейс-артиллерии",
		/obj/item/circuitboard/machine/bsa/middle = "фузора блюспейс-артиллерии",
		/obj/item/circuitboard/machine/crematorium = "крематория",
		/obj/item/circuitboard/machine/crystallizer = "кристаллизатора",
		/obj/item/circuitboard/machine/dna_vault = "ДНК-хранилища",
		/obj/item/circuitboard/machine/reactor_chamber = "камеры размещения стержней",
		/obj/item/circuitboard/machine/reactor_gas_node = "впуска газа реактора",
		/obj/item/circuitboard/machine/reactor_moderator_gas_node = "газового модератора реактора",
		/obj/item/circuitboard/machine/station_map = "голокарты станции",
		/obj/item/circuitboard/machine/station_map/engineering = "инженерной голокарты станции",
		/obj/item/circuitboard/machine/station_map/security = "голокарты станции СБ",
		/obj/item/circuitboard/mech_bay_power_console = "консоли управления питанием отсека экзоскелетов",
		/obj/item/circuitboard/mech_recharger = "зарядной станции экзоскелетов",
		/obj/item/circuitboard/mecha/clarke/main = "центрального модуля управления экзоскелетом \"Кларк\"",
		/obj/item/circuitboard/mecha/clarke/peripherals = "модуля управления периферией экзоскелета \"Кларк\"",
		/obj/item/circuitboard/mecha/durand/main = "центрального модуля управления экзоскелетом \"Дюран\"",
		/obj/item/circuitboard/mecha/durand/peripherals = "модуля управления периферией экзоскелета \"Дюран\"",
		/obj/item/circuitboard/mecha/durand/targeting = "модуля управления вооружением и прицеливанием экзоскелета \"Дюран\"",
		/obj/item/circuitboard/mecha/gygax/main = "центрального модуля управления экзоскелетом \"Гигакс\"",
		/obj/item/circuitboard/mecha/gygax/peripherals = "модуля управления периферией экзоскелета \"Гигакс\"",
		/obj/item/circuitboard/mecha/gygax/targeting = "модуля управления вооружением и прицеливанием экзоскелета \"Гигакс\"",
		/obj/item/circuitboard/mecha/honker/main = "центрального модуля управления экзоскелетом \"Х.О.Н.К.\"",
		/obj/item/circuitboard/mecha/honker/peripherals = "модуля управления периферией экзоскелета \"Х.О.Н.К.\"",
		/obj/item/circuitboard/mecha/honker/targeting = "модуля управления вооружением и прицеливанием экзоскелета \"Х.О.Н.К.\"",
		/obj/item/circuitboard/mecha/odysseus/main = "центрального модуля управления экзоскелетом \"Одиссей\"",
		/obj/item/circuitboard/mecha/odysseus/peripherals = "модуля управления периферией экзоскелета \"Одиссей\"",
		/obj/item/circuitboard/mecha/phazon/main = "центрального модуля управления экзоскелетом \"Фазон\"",
		/obj/item/circuitboard/mecha/phazon/peripherals = "модуля управления периферией экзоскелета \"Фазон\"",
		/obj/item/circuitboard/mecha/phazon/targeting = "модуля управления вооружением и прицеливанием экзоскелета \"Фазон\"",
		/obj/item/circuitboard/mecha/reticence/main = "центрального модуля управления экзоскелетом \"Молчун\"",
		/obj/item/circuitboard/mecha/reticence/peripherals = "модуля управления периферией экзоскелета \"Молчун\"",
		/obj/item/circuitboard/mecha/reticence/targeting = "модуля управления вооружением и прицеливанием экзоскелета \"Молчун\"",
		/obj/item/circuitboard/mecha/ripley/main = "центрального модуля управления экзоскелетом \"Рипли\"",
		/obj/item/circuitboard/mecha/ripley/peripherals = "модуля управления периферией экзоскелета \"Рипли\"",
		/obj/item/circuitboard/mecha_control = "консоли управления экзоскелетами",
		/obj/item/circuitboard/mechfab = "фабрикатора экзоскелетов",
		/obj/item/circuitboard/med_data = "консоли медицинских записей",
		/obj/item/circuitboard/merch = "торгового компьютера",
		/obj/item/circuitboard/message_monitor = "консоли мониторинга сообщений",
		/obj/item/circuitboard/microscope = "электронного микроскопа",
		/obj/item/circuitboard/microwave = "микроволновки",
		/obj/item/circuitboard/minesweeper = "игрового автомата \"Сапёр\"",
		/obj/item/circuitboard/mining_equipment_vendor = "раздатчика шахтёрского снаряжения",
		/obj/item/circuitboard/mining_equipment_vendor/golem = "раздатчика снаряжения големов",
		/obj/item/circuitboard/mining_equipment_vendor/labor = "раздатчика снаряжения каторги",
		/obj/item/circuitboard/mining_shuttle = "консоли управления шахтёрским шаттлом",
		/obj/item/circuitboard/monkey_recycler = "утилизатора обезьян",
		/obj/item/circuitboard/nuclear_centrifuge = "центрифуги обогащения топлива",
		/obj/item/circuitboard/nuclear_rod_fabricator = "фабрикатора ядерных стержней",
		/obj/item/circuitboard/olddoor = "компьютера управления DoorMex",
		/obj/item/circuitboard/operating = "операционного компьютера",
		/obj/item/circuitboard/ordercomp = "публичной консоли оформления заказов",
		/obj/item/circuitboard/ore_redemption = "печи для руды",
		/obj/item/circuitboard/ore_redemption/golem = "печи для руды големов",
		/obj/item/circuitboard/ore_redemption/labor = "печи для руды трудового лагеря",
		/obj/item/circuitboard/oven = "духовки",
		/obj/item/circuitboard/pacman = "портативного генератора \"Пакман\"",
		/obj/item/circuitboard/pacman/mrs = "портативного генератора \"Миссис Пакман\"",
		/obj/item/circuitboard/pacman/super = "портативного генератора \"Суперпакман\"",
		/obj/item/circuitboard/pandemic = "аппарата \"ПАНДЕМИК 2200\"",
		/obj/item/circuitboard/plantgenes = "манипулятора ДНК растений",
		/obj/item/circuitboard/plantgenes/vault = "манипулятора ДНК растений",
		/obj/item/circuitboard/pod = "консоли управления масс-драйвером",
		/obj/item/circuitboard/pod/deathsquad = "консоли управления масс-драйвером эскадрона смерти",
		/obj/item/circuitboard/pod_locater = "консоли отслеживания челноков",
		/obj/item/circuitboard/podfab = "фабрикатора челноков",
		/obj/item/circuitboard/portagrav = "портативного гравигенератора",
		/obj/item/circuitboard/portrait_printer = "принтера портретов",
		/obj/item/circuitboard/power_compressor = "компрессора",
		/obj/item/circuitboard/power_turbine = "генератора газовой турбины",
		/obj/item/circuitboard/powermonitor = "консоли мониторинга электросети",
		/obj/item/circuitboard/powermonitor/secret = "устаревшей консоли мониторинга электросети",
		/obj/item/circuitboard/prisoner = "консоли управления заключёнными каторги",
		/obj/item/circuitboard/prize_counter = "автомата выдачи призов",
		/obj/item/circuitboard/processor = "кухонного комбайна",
		/obj/item/circuitboard/protolathe = "протолата",
		/obj/item/circuitboard/quantumpad = "квантовой платформы",
		/obj/item/circuitboard/quantumpad/syndiepad = "квантовой платформы Синдиката",
		/obj/item/circuitboard/questcons = "монитора запросов на поставку",
		/obj/item/circuitboard/rdconsole = "главной консоли НИО",
		/obj/item/circuitboard/rdconsole/cargo = "консоли НИО отдела снабжения",
		/obj/item/circuitboard/rdconsole/experiment = "консоли НИО (Э.К.С.П.Е.Р.И-МЕНТОР)",
		/obj/item/circuitboard/rdconsole/mechanics = "консоли НИО мастерской челноков",
		/obj/item/circuitboard/rdconsole/public = "публичной консоли НИО",
		/obj/item/circuitboard/rdconsole/robotics = "робототехнической консоли НИО",
		/obj/item/circuitboard/rdserver = "сервера НИО",
		/obj/item/circuitboard/rdservercontrol = "консоли управления серверами НИО",
		/obj/item/circuitboard/reagentgrinder = "универсального блендера",
		/obj/item/circuitboard/recharger = "зарядного устройства",
		/obj/item/circuitboard/recycler = "переработчика",
		/obj/item/circuitboard/roboquest = "консоли запросов робототехники",
		/obj/item/circuitboard/roboquest_pad = "квантовой платформы запросов робототехники",
		/obj/item/circuitboard/robotics = "консоли управления робототехникой",
		/obj/item/circuitboard/robotstoragecontrol = "консоли хранения роботов",
		/obj/item/circuitboard/ruins_civil_shuttle = "консоли управления гражданским шаттлом",
		/obj/item/circuitboard/ruins_transport_shuttle = "консоли управления транспортным шаттлом",
		/obj/item/circuitboard/scan_consolenew = "консоли управления ДНК-модификатором",
		/obj/item/circuitboard/secure_data = "консоли записей СБ",
		/obj/item/circuitboard/seed_extractor = "извлекателя семян",
		/obj/item/circuitboard/shuttle = "консоли управления шаттлом",
		/obj/item/circuitboard/shuttle/golem_ship = "консоли управления кораблём големов",
		/obj/item/circuitboard/shuttle/nt/drop_pod = "консоли управления аварийной капсулой \"Нанотрейзен\"",
		/obj/item/circuitboard/shuttle/syndicate = "консоли управления шаттлом Синдиката",
		/obj/item/circuitboard/shuttle/syndicate/drop_pod = "консоли управления десантной капсулой Синдиката",
		/obj/item/circuitboard/shuttle/syndicate/recall = "терминала отзыва шаттла Синдиката",
		/obj/item/circuitboard/sleeper = "слипера",
		/obj/item/circuitboard/sleeper/survival = "слипера спасательной капсулы",
		/obj/item/circuitboard/sleeper/syndicate = "слипера Синдиката",
		/obj/item/circuitboard/sm_monitor = "консоли мониторинга суперматерии",
		/obj/item/circuitboard/smart_container = "умного контейнера",
		/obj/item/circuitboard/smartfridge = "холодильника SmartFridge",
		/obj/item/circuitboard/smes = "СКАН",
		/obj/item/circuitboard/smes/vintage = "СКАН",
		/obj/item/circuitboard/snow_machine = "снегогенератора",
		/obj/item/circuitboard/solar_control = "консоли управления солнечными панелями",
		/obj/item/circuitboard/stationalert = "консоли станционных тревог",
		/obj/item/circuitboard/stationalert_engineering = "инженерной консоли станционных тревог",
		/obj/item/circuitboard/supplycomp = "консоли оформления заказов",
		/obj/item/circuitboard/supplyquest = "консоли запросов на поставку",
		/obj/item/circuitboard/swfdoor = "компьютера управления Magix",
		/obj/item/circuitboard/syndicate_teleporter = "консоли редспейс-телепорта Синдиката",
		/obj/item/circuitboard/syndicatedoor = "компьютера управления ProComp Executive",
		/obj/item/circuitboard/syndicatesupplycomp = "консоли платформы снабжения Синдиката",
		/obj/item/circuitboard/syndicatesupplycomp/public = "публичной консоли снабжения Синдиката",
		/obj/item/circuitboard/tcomms/core = "ядра телекоммуникаций",
		/obj/item/circuitboard/tcomms/relay = "реле телекоммуникаций",
		/obj/item/circuitboard/teleporter = "консоли управления телепортацией",
		/obj/item/circuitboard/teleporter_hub = "узла телепортации",
		/obj/item/circuitboard/teleporter_perma = "постоянного телепортера",
		/obj/item/circuitboard/teleporter_station = "станции телепортации",
		/obj/item/circuitboard/telesci_console = "консоли управления телепадом",
		/obj/item/circuitboard/telesci_pad = "телепада",
		/obj/item/circuitboard/tesla_coil = "катушки Теслы",
		/obj/item/circuitboard/thermomachine = "охладителя",
		/obj/item/circuitboard/turbine_computer = "консоли управления газовой турбиной",
		/obj/item/circuitboard/white_ship = "консоли управления Белым кораблём",
		/obj/item/circuitboard/xenobiology = "консоли управления слаймами",
	)
	return board_suffixes[type]

/// True for the existing quantum pad conversion, which changes name and build_path but not board_name.
/obj/item/circuitboard/proc/has_syndicate_quantum_label()
	return type == /obj/item/circuitboard/quantumpad && (obj_flags & EMAGGED) && build_path == /obj/machinery/syndiepad && name == "circuit board (Syndicate Quantum Pad)"

/// Resolve the device in the genitive case, including the supported boards with switchable settings.
/obj/item/circuitboard/proc/get_ru_board_suffix()
	var/suffix = get_ru_board_default_suffix()
	if(!suffix)
		return null
	if(board_name == initial(board_name) && build_path == initial(build_path))
		return suffix

	if(type == /obj/item/circuitboard/smartfridge)
		var/static/list/fridge_modes = list(
			"SmartFridge" = list(/obj/machinery/smartfridge, "холодильника SmartFridge"),
			"Seed Storage" = list(/obj/machinery/smartfridge/seeds, "хранилища семян"),
			"Refrigerated Medicine Storage" = list(/obj/machinery/smartfridge/medbay, "холодильника для медикаментов"),
			"Slime Extract Storage" = list(/obj/machinery/smartfridge/secure/extract, "хранилища экстрактов слаймов"),
			"Secure Refrigerated Medicine Storage" = list(/obj/machinery/smartfridge/secure/medbay/organ, "защищённого медицинского холодильника"),
			"Smart Chemical Storage" = list(/obj/machinery/smartfridge/secure/chemistry, "умного хранилища химических веществ"),
			"Smart Virus Storage" = list(/obj/machinery/smartfridge/secure/chemistry/virology, "умного хранилища вирусов"),
			"Drink Showcase" = list(/obj/machinery/smartfridge/drinks, "витрины напитков"),
			"Disk Storage" = list(/obj/machinery/smartfridge/disks, "хранилища дискет"),
			"Dish Showcase" = list(/obj/machinery/smartfridge/dish, "витрины блюд"),
		)
		var/list/mode = fridge_modes[board_name]
		if(mode && build_path == mode[1])
			return mode[2]
		return null

	if(type == /obj/item/circuitboard/thermomachine && board_name == "Heater" && build_path != initial(build_path))
		return "нагревателя"

	if(has_syndicate_quantum_label())
		return "квантовой платформы Синдиката"

	return null

/// Returns the genitive device name for the selected research console mode, or null for mismatched settings.
/obj/item/circuitboard/rdconsole/get_ru_board_suffix()
	var/suffix = ..()
	if(suffix || !get_ru_board_default_suffix())
		return suffix
	var/static/list/research_modes = list(
		"RD Console" = list(/obj/machinery/computer/rdconsole/core, "главной консоли НИО"),
		"RD Console - Robotics" = list(/obj/machinery/computer/rdconsole/robotics, "робототехнической консоли НИО"),
		"RD Console - E.X.P.E.R.I-MENTOR" = list(/obj/machinery/computer/rdconsole/experiment, "консоли НИО (Э.К.С.П.Е.Р.И-МЕНТОР)"),
		"RD Console - Mechanics" = list(/obj/machinery/computer/rdconsole/mechanics, "консоли НИО мастерской челноков"),
		"RD Console - Public" = list(/obj/machinery/computer/rdconsole/public, "публичной консоли НИО"),
		"RD Console - Cargo" = list(/obj/machinery/computer/rdconsole/cargo, "консоли НИО отдела снабжения"),
	)
	var/list/mode = research_modes[board_name]
	if(mode && build_path == mode[1])
		return mode[2]
	return null

/// Keep custom instance names, and never cache a reconfigured board's declensions by type.
/obj/item/circuitboard/get_ru_names_cached()
	if(!get_ru_board_default_suffix())
		return ..()

	var/formatted_name = board_name ? "[initial(name)] ([board_name])" : initial(name)
	if(!length(ru_names) && name != formatted_name)
		// The thermomachine retains its original raw name when switched to heating.
		var/heater_kept_name = type == /obj/item/circuitboard/thermomachine && board_name == "Heater" && build_path != initial(build_path) && name == "[initial(name)] ([initial(board_name)])"
		if(!heater_kept_name && !has_syndicate_quantum_label())
			return null

	if(board_name != initial(board_name) || build_path != initial(build_path))
		return get_ru_names()

	return ..()

/// Build the six shared declensions for the current supported board setting.
/obj/item/circuitboard/get_ru_names()
	var/suffix = get_ru_board_suffix()
	if(!suffix)
		return ..()
	return alist(
		NOMINATIVE = "печатная плата [suffix]",
		GENITIVE = "печатной платы [suffix]",
		DATIVE = "печатной плате [suffix]",
		ACCUSATIVE = "печатную плату [suffix]",
		INSTRUMENTAL = "печатной платой [suffix]",
		PREPOSITIONAL = "печатной плате [suffix]",
	)

/// Provide the board description without replacing existing custom or already translated descriptions.
/obj/item/circuitboard/proc/localize_board_description()
	if(!desc)
		desc = "Печатная плата для сборки указанного устройства."
		return
	var/static/list/description_ru = list(
		"Use screwdriver to switch between heating and cooling modes." = "Отвёрткой можно переключить режим нагрева и охлаждения.",
		"Swipe a Scientist level ID or higher to reconfigure." = "Для перенастройки приложите ID-карту учёного или сотрудника с более высоким доступом.",
		"A virtual map of the surrounding station. Also shows any active fire and atmos alarms." = "Виртуальная карта станции. Также показывает действующие пожарные и атмосферные тревоги.",
		"Be cautious, when emitter will be done it move up by one step" = "Будьте осторожны: после сборки излучатель сместится на одну клетку вверх.",
		"Must be built in the middle of the deposit" = "Приёмник должен быть установлен посреди месторождения.",
	)
	if(description_ru[desc])
		desc = description_ru[desc]

/obj/item/circuitboard/drone/motherboard
	name = "Drone CPU motherboard"
	tech_to_give = "programming"

/obj/item/circuitboard/drone/interface
	name = "Drone neural interface"
	tech_to_give = "biotech"

/obj/item/circuitboard/drone/processor
	name = "Drone suspension processor"
	tech_to_give = "magnets"

/obj/item/circuitboard/drone/controller
	name = "Drone shielding controller"
	tech_to_give = "bluespace"

/obj/item/circuitboard/drone/capacitor
	name = "Drone power capacitor"
	tech_to_give = "powerstorage"

/obj/item/circuitboard/drone/reinforcer
	name = "Drone hull reinforcer"
	tech_to_give = "materials"

/obj/item/circuitboard/drone/system
	name = "Drone auto-repair system"
	tech_to_give = "engineering"

/obj/item/circuitboard/drone/counter
	name = "Drone plasma overcharge counter"
	tech_to_give = "plasmatech"

/obj/item/circuitboard/drone/targetting
	name = "Drone targetting circuitboard"
	tech_to_give = "combat"

/obj/item/circuitboard/drone/core
	name = "Corrupted drone morality core"
	tech_to_give = "syndicate"

/obj/item/circuitboard/message_monitor
	board_name = "Message Monitor"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/message_monitor

/obj/item/circuitboard/camera
	board_name = "Camera Monitor"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/security
	origin_tech = "programming=2;combat=2"

/obj/item/circuitboard/camera/telescreen
	board_name = "Telescreen"
	greyscale_colors = CIRCUIT_COLOR_GENERIC
	build_path = /obj/machinery/computer/security/telescreen

/obj/item/circuitboard/camera/telescreen/singularity
	board_name = "Telescreen_Singularity"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/security/telescreen/singularity

/obj/item/circuitboard/camera/telescreen/nfr
	board_name = "Telescreen_NFR"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/security/telescreen/nfr

/obj/item/circuitboard/camera/telescreen/toxin_chamber
	board_name = "Toxins Telescreen"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/security/telescreen/toxin_chamber

/obj/item/circuitboard/camera/telescreen/test_chamber
	board_name = "Test Chamber Telescreen"
	build_path = /obj/machinery/computer/security/telescreen/test_chamber

/obj/item/circuitboard/camera/telescreen/research
	board_name = "Research Monitor"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/security/telescreen/research

/obj/item/circuitboard/camera/telescreen/prison
	board_name = "Prison Monitor"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/security/telescreen/prison

/obj/item/circuitboard/camera/telescreen/entertainment
	board_name = "Entertainment Monitor"
	greyscale_colors = CIRCUIT_COLOR_SERVICE
	build_path = /obj/machinery/computer/security/telescreen/entertainment

/obj/item/circuitboard/camera/wooden_tv
	board_name = "Wooden TV"
	greyscale_colors = CIRCUIT_COLOR_SERVICE
	build_path = /obj/machinery/computer/security/wooden_tv

/obj/item/circuitboard/camera/mining
	board_name = "Outpost Camera Monitor"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/security/mining

/obj/item/circuitboard/camera/engineering
	board_name = "Engineering Camera Monitor"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/security/engineering

/obj/item/circuitboard/xenobiology
	board_name = "Xenobiology Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/camera_advanced/xenobio
	origin_tech = "programming=3;biotech=3"

/obj/item/circuitboard/aicore
	board_name = "AI Core"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	origin_tech = "programming=3"
	board_type = "other"

/obj/item/circuitboard/aiupload
	board_name = "AI Upload"
	greyscale_colors = CIRCUIT_COLOR_COMMAND
	build_path = /obj/machinery/computer/aiupload
	origin_tech = "programming=4;engineering=4"

/obj/item/circuitboard/borgupload
	board_name = "Cyborg Upload"
	greyscale_colors = CIRCUIT_COLOR_COMMAND
	build_path = /obj/machinery/computer/aiupload/cyborg
	origin_tech = "programming=4;engineering=4"

/obj/item/circuitboard/med_data
	board_name = "Medical Records"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/med_data
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/pandemic
	board_name = "PanD.E.M.I.C. 2200"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/pandemic
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/scan_consolenew
	board_name = "DNA Machine"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/scan_consolenew
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/communications
	board_name = "Communications Console"
	greyscale_colors = CIRCUIT_COLOR_COMMAND
	build_path = /obj/machinery/computer/communications
	origin_tech = "programming=3;magnets=3"

/obj/item/circuitboard/card
	board_name = "ID Computer"
	greyscale_colors = CIRCUIT_COLOR_COMMAND
	build_path = /obj/machinery/computer/card
	origin_tech = "programming=3"

/obj/item/circuitboard/card/minor
	board_name = "Dept ID Computer"
	build_path = /obj/machinery/computer/card/minor
	var/target_dept = TARGET_DEPT_GENERIC

/obj/item/circuitboard/card/minor/hos
	board_name = "Sec ID Computer"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/card/minor/hos
	target_dept = TARGET_DEPT_SEC

/obj/item/circuitboard/card/minor/cmo
	board_name = "Medical ID Computer"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/card/minor/cmo
	target_dept = TARGET_DEPT_MED

/obj/item/circuitboard/card/minor/qm
	board_name = "Supply ID Computer"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/card/minor/qm
	target_dept = TARGET_DEPT_SUP

/obj/item/circuitboard/card/minor/rd
	board_name = "Science ID Computer"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/card/minor/rd
	target_dept = TARGET_DEPT_SCI

/obj/item/circuitboard/card/minor/ce
	board_name = "Engineering ID Computer"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/card/minor/ce
	target_dept = TARGET_DEPT_ENG

/obj/item/circuitboard/card/centcom
	board_name = "CentComm ID Computer"
	build_path = /obj/machinery/computer/card/centcom

/obj/item/circuitboard/teleporter
	board_name = "Teleporter Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/teleporter
	origin_tech = "programming=3;bluespace=3;plasmatech=3"

/obj/item/circuitboard/secure_data
	board_name = "Security Records"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/secure_data
	origin_tech = "programming=2;combat=2"

/obj/item/circuitboard/stationalert_engineering
	board_name = "Station Alert Console - Engineering"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/station_alert

/obj/item/circuitboard/stationalert
	board_name = "Station Alert Console"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/station_alert

/obj/item/circuitboard/atmos_alert
	board_name = "Atmospheric Alert Computer"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/atmos_alert

/obj/item/circuitboard/atmoscontrol
	board_name = "Central Atmospherics Computer"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/atmoscontrol

/obj/item/circuitboard/air_management
	board_name = "Atmospheric Monitor"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/general_air_control

/obj/item/circuitboard/injector_control
	board_name = "Injector Control"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/general_air_control/fuel_injection

/obj/item/circuitboard/pod
	board_name = "Massdriver Control"
	build_path = /obj/machinery/computer/pod

/obj/item/circuitboard/pod/deathsquad
	board_name = "Deathsquad Massdriver Control"
	build_path = /obj/machinery/computer/pod/deathsquad

/obj/item/circuitboard/robotics
	board_name = "Robotics Control Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/robotics
	origin_tech = "programming=3"

/obj/item/circuitboard/drone_control
	board_name = "Drone Control"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/drone_control
	origin_tech = "programming=3"

/obj/item/circuitboard/cloning
	board_name = "Biomass Pod Console"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/cloning
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/arcade/battle
	board_name = "Arcade Battle"
	build_path = /obj/machinery/computer/arcade/battle
	origin_tech = "programming=1"

/obj/item/circuitboard/arcade/orion_trail
	board_name = "Orion Trail"
	build_path = /obj/machinery/computer/arcade/orion_trail
	origin_tech = "programming=1"

/obj/item/circuitboard/arcade/slotmachine
	board_name = "Slotmachine"
	build_path = /obj/machinery/computer/slot_machine
	origin_tech = "programming=1"

/obj/item/circuitboard/solar_control
	board_name = "Solar Control"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/power/solar_control
	origin_tech = "programming=2;powerstorage=2"

/obj/item/circuitboard/powermonitor
	board_name = "Power Monitor"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/monitor
	origin_tech = "programming=2;powerstorage=2"

/obj/item/circuitboard/powermonitor/secret
	board_name = "Outdated Power Monitor"
	build_path = /obj/machinery/computer/monitor/secret

/obj/item/circuitboard/olddoor
	board_name = "DoorMex"
	build_path = /obj/machinery/computer/pod/old

/obj/item/circuitboard/syndicatedoor
	board_name = "ProComp Executive"
	build_path = /obj/machinery/computer/pod/old/syndicate

/obj/item/circuitboard/swfdoor
	board_name = "Magix"
	build_path = /obj/machinery/computer/pod/old/swf

/obj/item/circuitboard/prisoner
	board_name = "Prisoner Management"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/prisoner

/obj/item/circuitboard/brigcells
	board_name = "Brig Cell Control"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/brigcells

/obj/item/circuitboard/sm_monitor
	board_name = "Supermatter Monitoring Console"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/sm_monitor
	origin_tech = "programming=2;powerstorage=2"

/obj/item/circuitboard/fission_monitor
	board_name = "NGCR Monitoring Console"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/fission_monitor
	origin_tech = "programming=2;powerstorage=2"

// RD console circuits, so that de/reconstructing one of the special consoles doesn't ruin everything forever
/obj/item/circuitboard/rdconsole
	board_name = "RD Console"
	desc = "Swipe a Scientist level ID or higher to reconfigure."
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/rdconsole/core
	req_access = list(ACCESS_TOX) // This is for adjusting the type of computer we're building - in case something messes up the pre-existing robotics or mechanics consoles
	var/list/access_types = list("R&D Core", "Robotics", "E.X.P.E.R.I-MENTOR", "Mechanics", "Public", "Cargo")

/obj/item/circuitboard/rdconsole/robotics
	board_name = "RD Console - Robotics"
	build_path = /obj/machinery/computer/rdconsole/robotics

/obj/item/circuitboard/rdconsole/experiment
	board_name = "RD Console - E.X.P.E.R.I-MENTOR"
	build_path = /obj/machinery/computer/rdconsole/experiment

/obj/item/circuitboard/rdconsole/mechanics
	board_name = "RD Console - Mechanics"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/rdconsole/mechanics

/obj/item/circuitboard/rdconsole/public
	board_name = "RD Console - Public"
	build_path = /obj/machinery/computer/rdconsole/public

/obj/item/circuitboard/rdconsole/cargo
	name = "RD Console - Cargo"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/rdconsole/cargo

/obj/item/circuitboard/roboquest
	board_name = "Robotics Request Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/roboquest

/obj/item/circuitboard/mecha_control
	board_name = "Exosuit Control Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/mecha

/obj/item/circuitboard/pod_locater
	board_name = "Pod Location Console"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/podtracker

/obj/item/circuitboard/rdservercontrol
	board_name = "RD Server Control"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/rdservercontrol

/obj/item/circuitboard/crew
	board_name = "Crew Monitoring Computer"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/crew
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/mech_bay_power_console
	board_name = "Mech Bay Power Control Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/mech_bay_power_console
	origin_tech = "programming=3;powerstorage=3"

/obj/item/circuitboard/ordercomp
	board_name = "Supply Ordering Console"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/supplycomp/public
	origin_tech = "programming=3"

/obj/item/circuitboard/supplycomp
	board_name = "Supply Shuttle Console"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/supplycomp
	origin_tech = "programming=3"
	var/contraband_enabled = 0

/obj/item/circuitboard/supplyquest
	board_name = "Supply Quest Console"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/supplyquest
	origin_tech = "programming=3"

/obj/item/circuitboard/questcons
	board_name = "Supply Quest Monitor"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/supplyquest/workers
	origin_tech = "programming=3"

/obj/item/circuitboard/syndicatesupplycomp
	board_name = "Syndicate Supply Pad Console"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/syndie_supplycomp
	origin_tech = "programming=3;syndicate=3"

/obj/item/circuitboard/syndicatesupplycomp/public
	board_name = "Syndicate Public Supply Pad Console"
	build_path = /obj/machinery/computer/syndie_supplycomp/public

/obj/item/circuitboard/syndicate_teleporter
	board_name = "Syndicate Redspace Teleporter"
	icon_state = "syndicate_circuit"
	greyscale_config = null
	build_path = /obj/machinery/computer/syndicate_depot/teleporter/taipan
	origin_tech = "programming=6;bluespace=5;syndicate=8"

/obj/item/circuitboard/operating
	board_name = "Operating Computer"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/operating
	origin_tech = "programming=2;biotech=3"

/obj/item/circuitboard/shuttle
	board_name = "Shuttle"
	build_path = /obj/machinery/computer/shuttle
	var/shuttleId
	var/possible_destinations = ""

/obj/item/circuitboard/labor_shuttle
	board_name = "Labor Shuttle"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/shuttle/labor

/obj/item/circuitboard/labor_shuttle/one_way
	board_name = "Prisoner Shuttle Console"
	build_path = /obj/machinery/computer/shuttle/labor/one_way

/obj/item/circuitboard/ferry
	board_name = "Transport Ferry"
	build_path = /obj/machinery/computer/shuttle/ferry

/obj/item/circuitboard/ferry/request
	board_name = "Transport Ferry Console"
	build_path = /obj/machinery/computer/shuttle/ferry/request

/obj/item/circuitboard/mining_shuttle
	board_name = "Mining Shuttle"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/shuttle/mining

/obj/item/circuitboard/explorer_shuttle
	board_name = "Explorer Shuttle"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/shuttle/explorer

/obj/item/circuitboard/ruins_transport_shuttle
	board_name = "Transport Shuttle"
	build_path = /obj/machinery/computer/shuttle/ruins_transport_shuttle

/obj/item/circuitboard/ruins_civil_shuttle
	board_name = "Regular Civilian Shuttle"
	build_path = /obj/machinery/computer/shuttle/ruins_civil_shuttle

/obj/item/circuitboard/white_ship
	board_name = "White Ship"
	build_path = /obj/machinery/computer/shuttle/white_ship

/obj/item/circuitboard/shuttle/syndicate
	board_name = "Syndicate Shuttle"
	build_path = /obj/machinery/computer/shuttle/syndicate

/obj/item/circuitboard/shuttle/syndicate/recall
	board_name = "Syndicate Shuttle Recall Terminal"
	build_path = /obj/machinery/computer/shuttle/syndicate/recall

/obj/item/circuitboard/shuttle/syndicate/drop_pod
	board_name = "Syndicate Drop Pod"
	build_path = /obj/machinery/computer/shuttle/syndicate/drop_pod

/obj/item/circuitboard/shuttle/nt/drop_pod
	board_name = "Nanotrasen Drop Pod"
	build_path = /obj/machinery/computer/shuttle/nt/drop_pod

/obj/item/circuitboard/shuttle/golem_ship
	board_name = "Golem Ship"
	build_path = /obj/machinery/computer/shuttle/golem_ship

/obj/item/circuitboard/HolodeckControl
	board_name = "Holodeck Control"
	build_path = /obj/machinery/computer/HolodeckControl
	origin_tech = "programming=4"

/obj/item/circuitboard/aifixer
	board_name = "AI Integrity Restorer"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/aifixer
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/telesci_console
	board_name = "Telepad Control Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/telescience
	origin_tech = "programming=3;bluespace=3;plasmatech=4"

/obj/item/circuitboard/large_tank_control
	board_name = "Atmospheric Tank Control"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/general_air_control/large_tank_control
	origin_tech = "programming=2;engineering=3;materials=2"

/obj/item/circuitboard/turbine_computer
	board_name = "Turbine Computer"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/turbine_computer
	origin_tech = "programming=4;engineering=4;powerstorage=4"

/obj/item/circuitboard/portrait_printer
	board_name = "Portrait Printer"
	greyscale_colors = CIRCUIT_COLOR_SERVICE
	build_path = /obj/machinery/computer/portrait_printer

/obj/item/circuitboard/HONKputer
	board_name = "HONKputer"
	build_path = /obj/machinery/computer/HONKputer
	icon = 'icons/obj/machines/HONKputer.dmi'
	icon_state = "bananium_board"
	greyscale_config = null
	board_type = "HONKputer"

/obj/item/circuitboard/broken
	board_name = "Broken curcuit"
	build_path = null

/obj/item/circuitboard/supplycomp/multitool_act(mob/living/user, obj/item/I)
	. = TRUE
	var/catastasis // Why is it called this
	var/opposite_catastasis
	if(contraband_enabled)
		catastasis = "BROAD"
		opposite_catastasis = "STANDARD"
	else
		catastasis = "STANDARD"
		opposite_catastasis = "BROAD"

	var/choice = tgui_alert(user, "Current receiver spectrum is set to: [catastasis]", "Multitool-Circuitboard interface", list("Switch to [opposite_catastasis]", "Cancel"))
	if(!choice || choice == "Cancel")
		return

	contraband_enabled = !contraband_enabled
	playsound(src, 'sound/effects/pop.ogg', 50)

/obj/item/circuitboard/rdconsole/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(I.GetID() || is_pda(I))
		add_fingerprint(user)
		if(!allowed(user))
			to_chat(user, span_warning("Access Denied"))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] waves [user.p_their()] ID past [src]'s access protocol scanner."),
			span_notice("You swipe your ID past [src]'s access protocol scanner."),
		)
		var/console_choice = tgui_input_list(user, "What do you want to configure the access to?", "Access Modification", access_types)
		if(!console_choice || !Adjacent(user) || QDELETED(I) || I.loc != user)
			return ATTACK_CHAIN_BLOCKED_ALL
		switch(console_choice)
			if("R&D Core")
				board_name = "RD Console"
				build_path = /obj/machinery/computer/rdconsole/core
			if("Robotics")
				board_name = "RD Console - Robotics"
				build_path = /obj/machinery/computer/rdconsole/robotics
			if("E.X.P.E.R.I-MENTOR")
				board_name = "RD Console - E.X.P.E.R.I-MENTOR"
				build_path = /obj/machinery/computer/rdconsole/experiment
			if("Mechanics")
				board_name = "RD Console - Mechanics"
				build_path = /obj/machinery/computer/rdconsole/mechanics
			if("Public")
				board_name = "RD Console - Public"
				build_path = /obj/machinery/computer/rdconsole/public
			if("Cargo")
				board_name = "RD Console - Cargo"
				build_path = /obj/machinery/computer/rdconsole/cargo
		format_board_name()
		to_chat(user, span_notice("Access protocols set to '[console_choice]'."))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

// Construction | Deconstruction
#define STATE_EMPTY 1 // Add a circuitboard | Weld to destroy
#define STATE_CIRCUIT 2 // Screwdriver the cover closed | Crowbar the circuit
#define STATE_NOWIRES 3 // Add wires | Screwdriver the cover open
#define STATE_WIRES 4 // Add glass | Remove wires
#define STATE_GLASS 5 // Screwdriver to complete | Crowbar glass out

/obj/structure/computerframe
	name = "computer frame"
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "comp_frame_1"
	density = TRUE
	anchored = TRUE
	max_integrity = 100
	var/state = STATE_EMPTY
	var/obj/item/circuitboard/circuit = null
	interaction_flags_click = NEED_HANDS | ALLOW_RESTING | NEED_DEXTERITY

/obj/structure/computerframe/Initialize(mapload, obj/item/circuitboard/circuit)
	. = ..()

	if(circuit)
		src.circuit = new circuit(src)
		state = STATE_GLASS	// Spawned during completed computer Init, so it's completed.

/obj/structure/computerframe/examine(mob/user)
	. = ..()
	. += span_notice("It is [anchored ? "<b>bolted</b> to the floor" : "<b>unbolted</b>"].")
	switch(state)
		if(STATE_EMPTY)
			. += span_notice("The frame is <b>welded together</b>, but it is missing a <i>circuit board</i>.")
		if(STATE_CIRCUIT)
			. += span_notice("A circuit board is <b>firmly connected</b>, but the cover is <i>unscrewed and open</i>.")
		if(STATE_NOWIRES)
			. += span_notice("The cover is <b>screwed shut</b>, but the frame is missing <i>wiring</i>.")
		if(STATE_WIRES)
			. += span_notice("The frame is <b>wired</b>, but the <i>glass</i> is missing.")
		if(STATE_GLASS)
			. += span_notice("The glass is <b>loosely connected</b> and needs to be <i>screwed into place</i>.")
	if(!anchored)
		. += span_notice("Alt-Click to rotate it.")

/obj/structure/computerframe/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		var/location = drop_location()
		drop_computer_materials(location)

		if(circuit)
			circuit.forceMove(location)

		if(state >= STATE_WIRES)
			new /obj/item/stack/cable_coil(location, 5)

		if(state == STATE_GLASS)
			new /obj/item/stack/sheet/glass(location, 2)

	state = STATE_EMPTY
	circuit = null

	return ..() // will qdel the frame

/obj/structure/computerframe/Destroy()
	if(istype(circuit))
		qdel(circuit)

	circuit = null

	return ..()

/obj/structure/computerframe/click_alt(mob/user)
	if(anchored)
		to_chat(user, span_warning("The frame is anchored to the floor!"))
		return CLICK_ACTION_BLOCKING
	setDir(turn(dir, 90))
	return CLICK_ACTION_SUCCESS

/obj/structure/computerframe/obj_break(damage_flag)
	deconstruct()

/obj/structure/computerframe/proc/drop_computer_materials(location)
	new /obj/item/stack/sheet/metal(location, 5)

/obj/structure/computerframe/update_icon_state()
	icon_state = "comp_frame_[state]"

/obj/structure/computerframe/welder_act(mob/user, obj/item/I)
	if(state != STATE_EMPTY)
		return FALSE
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return .
	WELDER_ATTEMPT_SLICING_MESSAGE
	if(!I.use_tool(src, user, 5 SECONDS, volume = I.tool_volume))
		return .
	WELDER_SLICING_SUCCESS_MESSAGE
	deconstruct(TRUE)

/obj/structure/computerframe/wrench_act(mob/living/user, obj/item/I)
	. = TRUE
	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
	if(!I.use_tool(src, user, 2 SECONDS * construction_mod, volume = I.tool_volume))
		return .
	set_anchored(!anchored)
	to_chat(user, span_notice("You [anchored ? "fasten the frame into place" : "unfasten the frame"]."))

/obj/structure/computerframe/crowbar_act(mob/living/user, obj/item/I)
	if(state != STATE_CIRCUIT && state != STATE_GLASS)
		return FALSE
	. = TRUE

	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .

	switch(state)
		if(STATE_CIRCUIT)
			to_chat(user, span_notice("You remove the circuit board."))
			state = STATE_EMPTY
			name = initial(name)
			circuit.forceMove_turf()
			circuit = null
			update_icon(UPDATE_ICON_STATE)
		if(STATE_GLASS)
			to_chat(user, span_notice("You remove the glass panel."))
			state = STATE_WIRES
			new /obj/item/stack/sheet/glass(drop_location(), 2)
			update_icon(UPDATE_ICON_STATE)

/obj/structure/computerframe/screwdriver_act(mob/living/user, obj/item/I)
	if(state != STATE_CIRCUIT && state != STATE_NOWIRES && state != STATE_GLASS)
		return FALSE

	. = TRUE

	if(!I.use_tool(src, user, volume = I.tool_volume))
		return

	switch(state)
		if(STATE_CIRCUIT)
			to_chat(user, span_notice("You screw the circuit board into place."))
			state = STATE_NOWIRES
			update_icon(UPDATE_ICON_STATE)

		if(STATE_NOWIRES)
			to_chat(user, span_notice("You unfasten the circuit board."))
			state = STATE_CIRCUIT
			update_icon(UPDATE_ICON_STATE)

		if(STATE_GLASS)
			if(!anchored)
				to_chat(user, span_warning("Monitor can't be properly connected to the unfastened frame!"))
				return

			to_chat(user, span_notice("You connect the monitor."))
			if(circuit.build_path)
				new circuit.build_path(get_turf(src), src)
			else
				to_chat(user, span_warning("You connect the monitor, but it doesn't work. Maybe the circuit is broken?"))

/obj/structure/computerframe/wirecutter_act(mob/living/user, obj/item/I)
	if(state != STATE_WIRES)
		return FALSE
	. = TRUE
	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .
	to_chat(user, span_notice("You remove the cables."))
	new /obj/item/stack/cable_coil(drop_location(), 5)
	state = STATE_NOWIRES
	update_icon(UPDATE_ICON_STATE)

/obj/structure/computerframe/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	switch(state)
		if(STATE_EMPTY)
			if(!istype(I, /obj/item/circuitboard))
				return ..()

			add_fingerprint(user)

			if(!circuit_compatibility_check(I))
				to_chat(user, span_warning("[src] does not accept circuit boards of this type!"))
				return ATTACK_CHAIN_PROCEED

			if(!user.drop_transfer_item_to_loc(I, src))
				return ..()

			var/obj/item/circuitboard/new_circuit = I
			new_circuit.play_tool_sound(src)
			to_chat(user, span_notice("You place [new_circuit] inside [src]."))
			name += " ([new_circuit.board_name])"
			state = STATE_CIRCUIT
			circuit = new_circuit
			update_icon(UPDATE_ICON_STATE)
			return ATTACK_CHAIN_BLOCKED_ALL

		if(STATE_NOWIRES)
			if(!iscoil(I))
				return ..()
			add_fingerprint(user)
			var/obj/item/stack/cable_coil/coil = I
			if(coil.get_amount() < 5)
				to_chat(user, span_warning("You need five lengths of cable to wire the frame."))
				return ATTACK_CHAIN_PROCEED
			coil.play_tool_sound(src)
			to_chat(user, span_notice("You start to add cables to the frame..."))
			CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
			if(!do_after(user, 2 SECONDS * coil.toolspeed * construction_mod, src, category = DA_CAT_TOOL) || state != STATE_NOWIRES || QDELETED(coil))
				return ATTACK_CHAIN_PROCEED
			if(!coil.use(5))
				to_chat(user, span_warning("At some point during construction you lost some cable. Make sure you have five lengths before trying again."))
				return ATTACK_CHAIN_PROCEED
			state = STATE_WIRES
			update_icon(UPDATE_ICON_STATE)
			to_chat(user, span_notice("You add cables to the frame."))
			return ATTACK_CHAIN_PROCEED_SUCCESS

		if(STATE_WIRES)
			if(!istype(I, /obj/item/stack/sheet/glass))
				return ..()
			add_fingerprint(user)
			var/obj/item/stack/sheet/glass/glass = I
			if(glass.get_amount() < 2)
				to_chat(user, span_warning("You need two sheets of glass for this."))
				return ATTACK_CHAIN_PROCEED
			glass.play_tool_sound(src)
			to_chat(user, span_notice("You start to add the glass panel to the frame..."))
			CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
			if(!do_after(user, 2 SECONDS * glass.toolspeed * construction_mod, src, category = DA_CAT_TOOL) || state != STATE_WIRES || QDELETED(glass))
				return ATTACK_CHAIN_PROCEED
			if(!glass.use(2))
				to_chat(user, span_warning("At some point during construction you lost some glass. Make sure you have two sheets before trying again."))
				return ATTACK_CHAIN_PROCEED
			to_chat(user, span_notice("You put in the glass panel."))
			state = STATE_GLASS
			update_icon(UPDATE_ICON_STATE)
			return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/structure/computerframe/proc/on_construction(obj/machinery/computer/computer)
	forceMove(computer)

/obj/structure/computerframe/proc/circuit_compatibility_check(obj/item/circuitboard/circuit)
	return circuit.board_type == "computer"

/obj/structure/computerframe/HONKputer
	name = "Bananium Computer-frame"
	icon = 'icons/obj/machines/HONKputer.dmi'

/obj/structure/computerframe/HONKputer/drop_computer_materials(location)
	new /obj/item/stack/sheet/mineral/bananium(location, 20)

/obj/structure/computerframe/HONKputer/circuit_compatibility_check(obj/item/circuitboard/circuit)
	return circuit.board_type == "HONKputer"

/obj/structure/computerframe/abductor
	icon_state = "comp_frame_alien1"

/obj/structure/computerframe/abductor/update_icon_state()
	icon_state = "comp_frame_alien[state]"

/obj/structure/computerframe/abductor/on_construction(obj/machinery/computer/computer)
	..()
	computer.abductor = TRUE
	computer.max_integrity = 400
	computer.update_integrity(400)

/obj/structure/computerframe/abductor/drop_computer_materials(location)
	new /obj/item/stack/sheet/mineral/abductor(location, 4)

/obj/structure/computerframe/cargo
	name = "cargo R&D console frame"
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "cargocomp_unscrewed"

#undef STATE_EMPTY
#undef STATE_CIRCUIT
#undef STATE_NOWIRES
#undef STATE_WIRES
#undef STATE_GLASS
