//Cloaks. No, not THAT kind of cloak.

/obj/item/clothing/neck/cloak //We need this "White" for better color adjustment.
	name = "cloak"
	gender = MALE
	desc = "Плащ неброского цвета, застёгивается на шее."
	icon_state = "cloak"
	item_state = "syndcapt"
	body_parts_covered = UPPER_TORSO | ARMS
	var/colour = null

/obj/item/clothing/neck/cloak/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ",
		GENITIVE = "плаща",
		DATIVE = "плащу",
		ACCUSATIVE = "плащ",
		INSTRUMENTAL = "плащом",
		PREPOSITIONAL = "плаще",
	)

/obj/item/clothing/neck/cloak/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/spraycan_paintable)
	add_atom_colour(colour, FIXED_COLOUR_PRIORITY)

/obj/item/clothing/neck/cloak/grey
	colour = "#535353"

/obj/item/clothing/neck/cloak/head_of_security
	name = "head of security's cloak"
	desc = "Плащ правителя Бригстона, держащего станцию в железном кулаке."
	icon_state = "hoscloak"

/obj/item/clothing/neck/cloak/head_of_security/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/head_of_security::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ главы службы безопасности",
		GENITIVE = "плаща главы службы безопасности",
		DATIVE = "плащу главы службы безопасности",
		ACCUSATIVE = "плащ главы службы безопасности",
		INSTRUMENTAL = "плащом главы службы безопасности",
		PREPOSITIONAL = "плаще главы службы безопасности",
	)

/obj/item/clothing/neck/cloak/security
	name = "security officer's cloak"
	desc = "Плащ офицеров службы безопасности."
	icon_state = "seccloak"

/obj/item/clothing/neck/cloak/security/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/security::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ офицера СБ",
		GENITIVE = "плаща офицера СБ",
		DATIVE = "плащу офицера СБ",
		ACCUSATIVE = "плащ офицера СБ",
		INSTRUMENTAL = "плащом офицера СБ",
		PREPOSITIONAL = "плаще офицера СБ",
	)

/obj/item/clothing/neck/cloak/quartermaster
	name = "quartermaster's cloak"
	desc = "Плащ бога-императора Каргонии, снабжающего станцию всем необходимым."
	icon_state = "qmcloak"

/obj/item/clothing/neck/cloak/quartermaster/get_ru_names()
	return alist(
		NOMINATIVE = "плащ квартирмейстера",
		GENITIVE = "плаща квартирмейстера",
		DATIVE = "плащу квартирмейстера",
		ACCUSATIVE = "плащ квартирмейстера",
		INSTRUMENTAL = "плащом квартирмейстера",
		PREPOSITIONAL = "плаще квартирмейстера",
	)

/obj/item/clothing/neck/cloak/chief_medical_officer
	name = "chief medical officer's cloak"
	desc = "Плащ предводителя Медистана, где доблестные врачи сдерживают болезни."
	icon_state = "cmocloak"

/obj/item/clothing/neck/cloak/chief_medical_officer/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/chief_medical_officer::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ главного врача",
		GENITIVE = "плаща главного врача",
		DATIVE = "плащу главного врача",
		ACCUSATIVE = "плащ главного врача",
		INSTRUMENTAL = "плащом главного врача",
		PREPOSITIONAL = "плаще главного врача",
	)

/obj/item/clothing/neck/cloak/chief_engineer
	name = "chief engineer's white cloak"
	desc = "Плащ повелителя Атмосии и Деламистана, обладателя безграничной мощи."
	icon_state = "cecloak"

/obj/item/clothing/neck/cloak/chief_engineer/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/chief_engineer::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ главного инженера",
		GENITIVE = "плаща главного инженера",
		DATIVE = "плащу главного инженера",
		ACCUSATIVE = "плащ главного инженера",
		INSTRUMENTAL = "плащом главного инженера",
		PREPOSITIONAL = "плаще главного инженера",
	)

/obj/item/clothing/neck/cloak/chief_engineer/white
	desc = "Плащ повелителя Атмосии и Деламистана, обладателя безграничной мощи. Этот — белый."
	icon_state = "cecloak_white"

/obj/item/clothing/neck/cloak/chief_engineer/white/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/chief_engineer/white::name)
		return ..()
	return alist(
		NOMINATIVE = "белый плащ главного инженера",
		GENITIVE = "белого плаща главного инженера",
		DATIVE = "белому плащу главного инженера",
		ACCUSATIVE = "белый плащ главного инженера",
		INSTRUMENTAL = "белым плащом главного инженера",
		PREPOSITIONAL = "белом плаще главного инженера",
	)

/obj/item/clothing/neck/cloak/research_director
	name = "research director's cloak"
	desc = "Плащ предводителя Наукопии, исследователя внезапной самопроизвольной разборки."
	icon_state = "rdcloak"

/obj/item/clothing/neck/cloak/research_director/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/research_director::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ директора исследований",
		GENITIVE = "плаща директора исследований",
		DATIVE = "плащу директора исследований",
		ACCUSATIVE = "плащ директора исследований",
		INSTRUMENTAL = "плащом директора исследований",
		PREPOSITIONAL = "плаще директора исследований",
	)

/obj/item/clothing/neck/cloak/captain
	name = "captain's cloak"
	desc = "Плащ верховного руководителя NSS Cyberiad."
	icon_state = "capcloak"

/obj/item/clothing/neck/cloak/captain/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/captain::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ капитана",
		GENITIVE = "плаща капитана",
		DATIVE = "плащу капитана",
		ACCUSATIVE = "плащ капитана",
		INSTRUMENTAL = "плащом капитана",
		PREPOSITIONAL = "плаще капитана",
	)

/obj/item/clothing/neck/cloak/captain/Initialize(mapload)
	. = ..()
	desc = "Плащ верховного руководителя станции [station_name()]."

/obj/item/clothing/neck/cloak/head_of_personnel
	name = "head of personnel's cloak"
	desc = "Плащ главы персонала. Слегка отдаёт бюрократией."
	icon_state = "hopcloak"

/obj/item/clothing/neck/cloak/head_of_personnel/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/head_of_personnel::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ главы персонала",
		GENITIVE = "плаща главы персонала",
		DATIVE = "плащу главы персонала",
		ACCUSATIVE = "плащ главы персонала",
		INSTRUMENTAL = "плащом главы персонала",
		PREPOSITIONAL = "плаще главы персонала",
	)

/obj/item/clothing/neck/cloak/nanotrasen_representative
	name = "Nanotrasen Representative's cloak"
	desc = "Из-под этого плаща будто слышен шёпот доносчика. Носится представителем \"Нанотрейзен\"."
	icon_state = "ntrcloak"

/obj/item/clothing/neck/cloak/nanotrasen_representative/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/nanotrasen_representative::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ представителя \"Нанотрейзен\"",
		GENITIVE = "плаща представителя \"Нанотрейзен\"",
		DATIVE = "плащу представителя \"Нанотрейзен\"",
		ACCUSATIVE = "плащ представителя \"Нанотрейзен\"",
		INSTRUMENTAL = "плащом представителя \"Нанотрейзен\"",
		PREPOSITIONAL = "плаще представителя \"Нанотрейзен\"",
	)

/obj/item/clothing/neck/cloak/blueshield
	name = "Blueshield's cloak"
	desc = "Плащ офицера Синего Щита, верного своему долгу."
	icon_state = "blueshieldcloak"

/obj/item/clothing/neck/cloak/blueshield/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/blueshield::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ офицера \"Синий Щит\"",
		GENITIVE = "плаща офицера \"Синий Щит\"",
		DATIVE = "плащу офицера \"Синий Щит\"",
		ACCUSATIVE = "плащ офицера \"Синий Щит\"",
		INSTRUMENTAL = "плащом офицера \"Синий Щит\"",
		PREPOSITIONAL = "плаще офицера \"Синий Щит\"",
	)

/obj/item/clothing/neck/cloak/healer
	name = "healer's cloak"
	desc = "Плащ искусных целителей, знатоков медицинских принадлежностей и лекарств."
	icon_state = "healercloak"

/obj/item/clothing/neck/cloak/healer/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/healer::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ целителя",
		GENITIVE = "плаща целителя",
		DATIVE = "плащу целителя",
		ACCUSATIVE = "плащ целителя",
		INSTRUMENTAL = "плащом целителя",
		PREPOSITIONAL = "плаще целителя",
	)

/obj/item/clothing/neck/cloak/toggle/owlwings
	name = "owl cloak"
	desc = "Мягкий коричневый плащ из искусственных перьев. Приятен на ощупь; размах крыльев в два метра сведёт дам с ума."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "owl_wings"
	actions_types = list(/datum/action/item_action/toggle_wings)

/obj/item/clothing/neck/cloak/toggle/owlwings/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/toggle/owlwings::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ совы",
		GENITIVE = "плаща совы",
		DATIVE = "плащу совы",
		ACCUSATIVE = "плащ совы",
		INSTRUMENTAL = "плащом совы",
		PREPOSITIONAL = "плаще совы",
	)

/obj/item/clothing/neck/cloak/toggle/owlwings/griffinwings
	name = "griffon cloak"
	desc = "Мягкий белый плащ из искусственных перьев. Приятен на ощупь; размах крыльев в два метра сведёт пленников с ума."
	icon_state = "griffin_wings"
	item_state = "griffin_wings"

/obj/item/clothing/neck/cloak/toggle/owlwings/griffinwings/get_ru_names()
	return alist(
		NOMINATIVE = "плащ грифона",
		GENITIVE = "плаща грифона",
		DATIVE = "плащу грифона",
		ACCUSATIVE = "плащ грифона",
		INSTRUMENTAL = "плащом грифона",
		PREPOSITIONAL = "плаще грифона",
	)

/obj/item/clothing/neck/cloak/bishop
	name = "bishop's cloak"
	desc = "Станьте космическим папой."
	icon_state = "bishopcloak"
	item_state = "bishopcloak"

/obj/item/clothing/neck/cloak/bishop/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/bishop::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ епископа",
		GENITIVE = "плаща епископа",
		DATIVE = "плащу епископа",
		ACCUSATIVE = "плащ епископа",
		INSTRUMENTAL = "плащом епископа",
		PREPOSITIONAL = "плаще епископа",
	)

/obj/item/clothing/neck/cloak/bishopblack
	name = "black bishop cloak"
	desc = "Станьте космическим папой."
	icon_state = "blackbishopcloak"
	item_state = "blackbishopcloak"

/obj/item/clothing/neck/cloak/bishopblack/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/bishopblack::name)
		return ..()
	return alist(
		NOMINATIVE = "чёрный плащ епископа",
		GENITIVE = "чёрного плаща епископа",
		DATIVE = "чёрному плащу епископа",
		ACCUSATIVE = "чёрный плащ епископа",
		INSTRUMENTAL = "чёрным плащом епископа",
		PREPOSITIONAL = "чёрном плаще епископа",
	)

/obj/item/clothing/neck/cloak/syndiecap
	name = "syndicate captain's cloak"
	desc = "Плащ прославленных капитанов Синдиката. Вызывает страх у сотрудников \"Нанотрейзен\"."
	icon_state = "syndcapt"

/obj/item/clothing/neck/cloak/syndiecap/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/syndiecap::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ капитана Синдиката",
		GENITIVE = "плаща капитана Синдиката",
		DATIVE = "плащу капитана Синдиката",
		ACCUSATIVE = "плащ капитана Синдиката",
		INSTRUMENTAL = "плащом капитана Синдиката",
		PREPOSITIONAL = "плаще капитана Синдиката",
	)

/obj/item/clothing/neck/cloak/syndiecap/comms
	name = "syndicate officer's cloak"
	desc = "Плащ прославленных офицеров Синдиката. Вызывает страх у сотрудников \"Нанотрейзен\"."

/obj/item/clothing/neck/cloak/syndiecap/comms/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/syndiecap/comms::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ офицера Синдиката",
		GENITIVE = "плаща офицера Синдиката",
		DATIVE = "плащу офицера Синдиката",
		ACCUSATIVE = "плащ офицера Синдиката",
		INSTRUMENTAL = "плащом офицера Синдиката",
		PREPOSITIONAL = "плаще офицера Синдиката",
	)

/obj/item/clothing/neck/cloak/syndieadm
	name = "syndicate admiral's cloak"
	desc = "Тёмно-красный плащ прославленных адмиралов Синдиката. Если вы его видите, вам, вероятно, осталось смотреть недолго."
	icon_state = "syndadmiral"
	item_state = "syndadmiral"

/// Preserves mapped officer cloak names instead of assigning the admiral designation.
/obj/item/clothing/neck/cloak/syndieadm/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/neck/cloak/syndieadm/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/syndieadm::name)
		return ..()
	return alist(
		NOMINATIVE = "плащ адмирала Синдиката",
		GENITIVE = "плаща адмирала Синдиката",
		DATIVE = "плащу адмирала Синдиката",
		ACCUSATIVE = "плащ адмирала Синдиката",
		INSTRUMENTAL = "плащом адмирала Синдиката",
		PREPOSITIONAL = "плаще адмирала Синдиката",
	)

/obj/item/clothing/neck/cloak/spacecloak
	name = "space cloak"
	desc = "Дыра! Чёрная дыра прямо у вас на спине!"
	icon_state = "spacecloak"
	item_state = "spacecloak"

/obj/item/clothing/neck/cloak/spacecloak/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/cloak/spacecloak::name)
		return ..()
	return alist(
		NOMINATIVE = "космический плащ",
		GENITIVE = "космического плаща",
		DATIVE = "космическому плащу",
		ACCUSATIVE = "космический плащ",
		INSTRUMENTAL = "космическим плащом",
		PREPOSITIONAL = "космическом плаще",
	)

/obj/item/clothing/neck/cloak/civil_cape
	name = "standard cape cloak"
	gender = FEMALE
	desc = "Тёмная, почти чёрная накидка из плотной ткани. По краям — глубокие синие вставки. Застёгивается на два металлические заклепки. Известна тем, что при намокании начинает источать слабый запах формальдегида — производственный брак, который так и не исправили.."
	icon_state = "civil_cape"
	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/neck.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/neck.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/neck.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/neck.dmi',
		SPECIES_STOK = 'icons/mob/clothing/neck.dmi',
		SPECIES_PLASMAMAN = 'icons/mob/clothing/neck.dmi',
	)

/obj/item/clothing/neck/cloak/civil_cape/get_ru_names()
	return alist(
		NOMINATIVE = "стандартная накидка",
		GENITIVE = "стандартной накидки",
		DATIVE = "стандартной накидке",
		ACCUSATIVE = "стандартную накидку",
		INSTRUMENTAL = "стандартной накидкой",
		PREPOSITIONAL = "стандартной накидке",
	)

/obj/item/clothing/neck/cloak/commander_cape
	name = "commander cape cloak"
	gender = FEMALE
	desc = "Тёмно-антрацитовая накидка с крупными синими вставками. По синему фону идёт аккуратная золотая вышивка. Застёжки титановые, с чернёным золотом. Изнутри подкладка темно-синего цвета с вышитой золотом надписью \"Per aspera ad astra\"."
	icon_state = "commander_cape"
	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/neck.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/neck.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/neck.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/neck.dmi',
		SPECIES_STOK = 'icons/mob/clothing/neck.dmi',
		SPECIES_PLASMAMAN = 'icons/mob/clothing/neck.dmi',
	)


/obj/item/clothing/neck/cloak/commander_cape/get_ru_names()
	return alist(
		NOMINATIVE = "командная накидка",
		GENITIVE = "командной накидки",
		DATIVE = "командной накидке",
		ACCUSATIVE = "командную накидку",
		INSTRUMENTAL = "командной накидкой",
		PREPOSITIONAL = "командной накидке"
	)

/obj/item/clothing/neck/cloak/sec_cape
	name = "security officer cape cloak"
	gender = FEMALE
	desc = "Тёмная вытянутая накидка из армированной ткани с красной окантовкой. На заклёпке виднеется логотип НТ. Красная окантовка выполнена из материала, что темнеет при контакте с кровью...правда вы всё равно этого не заметите покуда будете ходить в крови с ног до головы."
	icon_state = "sec_cape"
	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/neck.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/neck.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/neck.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/neck.dmi',
		SPECIES_STOK = 'icons/mob/clothing/neck.dmi',
		SPECIES_PLASMAMAN = 'icons/mob/clothing/neck.dmi',
	)

/obj/item/clothing/neck/cloak/sec_cape/get_ru_names()
	return alist(
		NOMINATIVE = "офицерская накидка",
		GENITIVE = "офицерской накидки",
		DATIVE = "офицерской накидке",
		ACCUSATIVE = "офицерскую накидку",
		INSTRUMENTAL = "офицерской накидкой",
		PREPOSITIONAL = "офицерской накидке"
	)

/obj/item/clothing/neck/cloak/hos_cape
	name = "marine cape cloak"
	gender = FEMALE
	desc = "Накидка из матовой ткани, почти не отражающая свет. Заклёпка выглядит как медаль за проявленный героизм. Края накидки у ног выглядят так будто их выжигали кислотой. Пахнет напалмом. Изнутри накидки золотыми нитями вышито \"Gloria dei T.S.F.\"."
	icon_state = "hos_cape"
	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/neck.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/neck.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/neck.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/neck.dmi',
		SPECIES_STOK = 'icons/mob/clothing/neck.dmi',
		SPECIES_PLASMAMAN = 'icons/mob/clothing/neck.dmi',
	)

/obj/item/clothing/neck/cloak/hos_cape/get_ru_names()
	return alist(
		NOMINATIVE = "накидка морпехов",
		GENITIVE = "накидки морпехов",
		DATIVE = "накидке морпехов",
		ACCUSATIVE = "накидку морпехов",
		INSTRUMENTAL = "накидкой морпехов",
		PREPOSITIONAL = "накидке морпехов"
	)
