/obj/item/clothing/under/rank/bartender
	desc = "Кажется, ей не помешало бы добавить немного изящества."
	name = "bartender's uniform"
	gender = FEMALE
	icon_state = "ba_suit"
	item_state = "ba_suit"
	item_color = "ba_suit"

/obj/item/clothing/under/rank/bartender/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/bartender::name)
		return ..()
	return alist(
		NOMINATIVE = "униформа бармена",
		GENITIVE = "униформы бармена",
		DATIVE = "униформе бармена",
		ACCUSATIVE = "униформу бармена",
		INSTRUMENTAL = "униформой бармена",
		PREPOSITIONAL = "униформе бармена",
	)

/obj/item/clothing/under/rank/bartender/skirt
	name = "bartender's skirt"
	icon_state = "ba_suitf"
	item_state = "ba_suitf"
	item_color = "ba_suitf"

/obj/item/clothing/under/rank/bartender/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "форма бармена с юбкой",
		GENITIVE = "формы бармена с юбкой",
		DATIVE = "форме бармена с юбкой",
		ACCUSATIVE = "форму бармена с юбкой",
		INSTRUMENTAL = "формой бармена с юбкой",
		PREPOSITIONAL = "форме бармена с юбкой",
	)

/obj/item/clothing/under/rank/captain //Alright, technically not a 'civilian' but its better then giving a .dm file for a single define.
	desc = "Синий комбинезон с золотыми знаками различия капитана."
	name = "captain's jumpsuit"
	icon_state = "captain"
	item_state = "caparmor"
	item_color = "captain"

/obj/item/clothing/under/rank/captain/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон капитана",
		GENITIVE = "комбинезона капитана",
		DATIVE = "комбинезону капитана",
		ACCUSATIVE = "комбинезон капитана",
		INSTRUMENTAL = "комбинезоном капитана",
		PREPOSITIONAL = "комбинезоне капитана",
	)

/obj/item/clothing/under/rank/cargo
	name = "quartermaster's jumpsuit"
	desc = "Комбинезон квартирмейстера. Специально разработан для защиты спины от травм при перекладывании бумаг."
	icon_state = "qm"
	item_state = "lb_suit"
	item_color = "qm"

/obj/item/clothing/under/rank/cargo/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/cargo::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон квартирмейстера",
		GENITIVE = "комбинезона квартирмейстера",
		DATIVE = "комбинезону квартирмейстера",
		ACCUSATIVE = "комбинезон квартирмейстера",
		INSTRUMENTAL = "комбинезоном квартирмейстера",
		PREPOSITIONAL = "комбинезоне квартирмейстера",
	)

/obj/item/clothing/under/rank/cargo/alt
	name = "quartermaster's dress"
	gender = NEUTER
	desc = "Стильное деловое платье для бюрократической работы и управления снабжением. Удобное и строгое одновременно."
	icon_state = "qm_new"
	item_state = "clb_suit"
	item_color = "qm_new"

/obj/item/clothing/under/rank/cargo/alt/get_ru_names()
	return alist(
		NOMINATIVE = "платье квартирмейстера",
		GENITIVE = "платья квартирмейстера",
		DATIVE = "платью квартирмейстера",
		ACCUSATIVE = "платье квартирмейстера",
		INSTRUMENTAL = "платьем квартирмейстера",
		PREPOSITIONAL = "платье квартирмейстера",
	)

/obj/item/clothing/under/rank/cargo/skirt
	name = "quartermaster's jumpskirt"
	desc = "Комбинезон-юбка квартирмейстера защищает спину при повседневном перекладывании бумаг."
	icon_state = "qmf"
	item_color = "qmf"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS

/obj/item/clothing/under/rank/cargo/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка квартирмейстера",
		GENITIVE = "комбинезона-юбки квартирмейстера",
		DATIVE = "комбинезону-юбке квартирмейстера",
		ACCUSATIVE = "комбинезон-юбку квартирмейстера",
		INSTRUMENTAL = "комбинезоном-юбкой квартирмейстера",
		PREPOSITIONAL = "комбинезоне-юбке квартирмейстера",
	)

/obj/item/clothing/under/rank/cargo/official
	name = "quartermaster uniform"
	gender = FEMALE
	desc = "Стильная официальная форма отдела снабжения \"Нанотрейзен\". Ваш запрос готов к рассмотрению."
	icon_state = "qmu"
	item_state = "qmu"
	item_color = "qmu"

/obj/item/clothing/under/rank/cargo/official/get_ru_names()
	return alist(
		NOMINATIVE = "официальная униформа квартирмейстера",
		GENITIVE = "официальной униформы квартирмейстера",
		DATIVE = "официальной униформе квартирмейстера",
		ACCUSATIVE = "официальную униформу квартирмейстера",
		INSTRUMENTAL = "официальной униформой квартирмейстера",
		PREPOSITIONAL = "официальной униформе квартирмейстера",
	)

/obj/item/clothing/under/rank/cargotech
	name = "cargo technician's jumpsuit"
	desc = "Шо-о-орты! В них так удобно и легко работать."
	icon_state = "cargo"
	item_state = "lb_suit"

/obj/item/clothing/under/rank/cargotech/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/cargotech::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон грузчика",
		GENITIVE = "комбинезона грузчика",
		DATIVE = "комбинезону грузчика",
		ACCUSATIVE = "комбинезон грузчика",
		INSTRUMENTAL = "комбинезоном грузчика",
		PREPOSITIONAL = "комбинезоне грузчика",
	)

/obj/item/clothing/under/rank/cargotech/skirt
	name = "cargo technician's jumpskirt"
	desc = "Ю-ю-юбки! В них так удобно и легко работать."
	icon_state = "cargof"
	item_color = "cargof"

/obj/item/clothing/under/rank/cargotech/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка грузчика",
		GENITIVE = "комбинезона-юбки грузчика",
		DATIVE = "комбинезону-юбке грузчика",
		ACCUSATIVE = "комбинезон-юбку грузчика",
		INSTRUMENTAL = "комбинезоном-юбкой грузчика",
		PREPOSITIONAL = "комбинезоне-юбке грузчика",
	)

/obj/item/clothing/under/rank/cargotech/alt
	name = "cargo technician's dress"
	gender = NEUTER
	desc = "Удобное рабочее платье сотрудника отдела снабжения."
	icon_state = "cargotech_new"
	item_state = "clb_suit"
	item_color = "cargotech_new"

/obj/item/clothing/under/rank/cargotech/alt/get_ru_names()
	return alist(
		NOMINATIVE = "платье грузчика",
		GENITIVE = "платья грузчика",
		DATIVE = "платью грузчика",
		ACCUSATIVE = "платье грузчика",
		INSTRUMENTAL = "платьем грузчика",
		PREPOSITIONAL = "платье грузчика",
	)

/obj/item/clothing/under/rank/chaplain
	desc = "Чёрный комбинезон, который часто носят религиозные деятели."
	name = "chaplain's jumpsuit"
	icon_state = "chaplain"
	item_state = "bl_suit"

/obj/item/clothing/under/rank/chaplain/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/chaplain::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон священника",
		GENITIVE = "комбинезона священника",
		DATIVE = "комбинезону священника",
		ACCUSATIVE = "комбинезон священника",
		INSTRUMENTAL = "комбинезоном священника",
		PREPOSITIONAL = "комбинезоне священника",
	)

/obj/item/clothing/under/rank/chaplain/skirt
	desc = "Чёрный комбинезон-юбка, который часто носят религиозные деятели."
	name = "chaplain's jumpskirt"
	icon_state = "chaplain_skirt"
	over_shoes = TRUE

/obj/item/clothing/under/rank/chaplain/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка священника",
		GENITIVE = "комбинезона-юбки священника",
		DATIVE = "комбинезону-юбке священника",
		ACCUSATIVE = "комбинезон-юбку священника",
		INSTRUMENTAL = "комбинезоном-юбкой священника",
		PREPOSITIONAL = "комбинезоне-юбке священника",
	)

/obj/item/clothing/under/rank/chaplain/sensor
	sensor_mode = SENSOR_COORDS
	random_sensor = FALSE

/obj/item/clothing/under/rank/chef
	desc = "Такой фартук выдаётся лишь самым <b>суровым</b> поварам космоса."
	name = "chef's uniform"
	gender = FEMALE
	icon_state = "chef"
	item_color = "chef"

/obj/item/clothing/under/rank/chef/get_ru_names()
	return alist(
		NOMINATIVE = "униформа повара",
		GENITIVE = "униформы повара",
		DATIVE = "униформе повара",
		ACCUSATIVE = "униформу повара",
		INSTRUMENTAL = "униформой повара",
		PREPOSITIONAL = "униформе повара",
	)

/obj/item/clothing/under/rank/clown
	name = "clown suit"
	desc = "<i>ХОНК!</i>"
	icon_state = "clown"
	item_state = "clown"
	item_color = "clown"

/obj/item/clothing/under/rank/clown/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/clown::name)
		return ..()
	return alist(
		NOMINATIVE = "костюм клоуна",
		GENITIVE = "костюма клоуна",
		DATIVE = "костюму клоуна",
		ACCUSATIVE = "костюм клоуна",
		INSTRUMENTAL = "костюмом клоуна",
		PREPOSITIONAL = "костюме клоуна",
	)

/obj/item/clothing/under/rank/clown/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/items/bikehorn.ogg'), 50, falloff_exponent = 20) //die off quick please

/obj/item/clothing/under/rank/clown/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(ishuman(loc))
		var/mob/living/carbon/human/H = loc
		if(H.mind && H.mind.assigned_role == JOB_TITLE_CLOWN)
			SSticker.score.score_clown_abuse++
	return ..()

/obj/item/clothing/under/rank/clown/sexy
	name = "sexy-clown suit"
	desc = "Делает Вас привлекательным объектом для хонков!"
	icon_state = "sexyclown"
	item_state = "sexyclown"
	item_color = "sexyclown"

/obj/item/clothing/under/rank/clown/sexy/get_ru_names()
	return alist(
		NOMINATIVE = "откровенный костюм клоуна",
		GENITIVE = "откровенного костюма клоуна",
		DATIVE = "откровенному костюму клоуна",
		ACCUSATIVE = "откровенный костюм клоуна",
		INSTRUMENTAL = "откровенным костюмом клоуна",
		PREPOSITIONAL = "откровенном костюме клоуна",
	)

/obj/item/clothing/under/rank/clown/clussy
	name = "pink clown suit"
	desc = "Делает Вас особенно привлекательным объектом для хонков!"
	icon_state = "clussy_clown"
	item_state = "clussy_clown"
	item_color = "clussy_clown"

/obj/item/clothing/under/rank/clown/clussy/get_ru_names()
	return alist(
		NOMINATIVE = "розовый костюм клоуна",
		GENITIVE = "розового костюма клоуна",
		DATIVE = "розовому костюму клоуна",
		ACCUSATIVE = "розовый костюм клоуна",
		INSTRUMENTAL = "розовым костюмом клоуна",
		PREPOSITIONAL = "розовом костюме клоуна",
	)

/obj/item/clothing/under/rank/clown/nodrop

/obj/item/clothing/under/rank/clown/nodrop/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/under/rank/head_of_personnel
	desc = "Форма сотрудника, занимающего должность главы персонала."
	name = "head of personnel's jumpsuit"
	icon_state = "hop"
	item_state = "b_suit"
	item_color = "hop"

/obj/item/clothing/under/rank/head_of_personnel/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон главы персонала",
		GENITIVE = "комбинезона главы персонала",
		DATIVE = "комбинезону главы персонала",
		ACCUSATIVE = "комбинезон главы персонала",
		INSTRUMENTAL = "комбинезоном главы персонала",
		PREPOSITIONAL = "комбинезоне главы персонала",
	)

/obj/item/clothing/under/rank/head_of_personnel_whimsy
	desc = "Синий пиджак, красный галстук и красные манжеты в тон. Стильно! В этом костюме Вы чувствуете себя важнее, чем позволяет должность."
	name = "head of personnel's suit"
	icon_state = "hopwhimsy"
	item_state = "hopwhimsy"
	item_color = "hopwhimsy"

/obj/item/clothing/under/rank/head_of_personnel_whimsy/get_ru_names()
	return alist(
		NOMINATIVE = "костюм главы персонала",
		GENITIVE = "костюма главы персонала",
		DATIVE = "костюму главы персонала",
		ACCUSATIVE = "костюм главы персонала",
		INSTRUMENTAL = "костюмом главы персонала",
		PREPOSITIONAL = "костюме главы персонала",
	)

/obj/item/clothing/under/rank/head_of_personnel_alt
	name = "head of personnel's suit"
	desc = "Костюм сотрудника, занимающего должность главы персонала."
	icon_state = "hop_alt"
	item_state = "hop_alt"
	item_color = "hop_alt"

/obj/item/clothing/under/rank/head_of_personnel_alt/get_ru_names()
	return alist(
		NOMINATIVE = "костюм главы персонала",
		GENITIVE = "костюма главы персонала",
		DATIVE = "костюму главы персонала",
		ACCUSATIVE = "костюм главы персонала",
		INSTRUMENTAL = "костюмом главы персонала",
		PREPOSITIONAL = "костюме главы персонала",
	)

/obj/item/clothing/under/rank/head_of_personnel_f
	name = "head of personnel's skirt"
	gender = FEMALE
	desc = "Юбочная форма сотрудника, занимающего должность главы персонала."
	icon_state = "hop_skirt"
	item_state = "hop_skirt"
	item_color = "hop_skirt"

/obj/item/clothing/under/rank/head_of_personnel_f/get_ru_names()
	return alist(
		NOMINATIVE = "форма главы персонала с юбкой",
		GENITIVE = "формы главы персонала с юбкой",
		DATIVE = "форме главы персонала с юбкой",
		ACCUSATIVE = "форму главы персонала с юбкой",
		INSTRUMENTAL = "формой главы персонала с юбкой",
		PREPOSITIONAL = "форме главы персонала с юбкой",
	)

/obj/item/clothing/under/rank/hydroponics
	desc = "Рабочая одежда, обеспечивающая небольшую защиту от опасных растений."
	name = "botanist's jumpsuit"
	icon_state = "hydroponics"
	item_state = "g_suit"
	item_color = "hydroponics"
	permeability_coefficient = 0.50

/obj/item/clothing/under/rank/hydroponics/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/hydroponics::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон ботаника",
		GENITIVE = "комбинезона ботаника",
		DATIVE = "комбинезону ботаника",
		ACCUSATIVE = "комбинезон ботаника",
		INSTRUMENTAL = "комбинезоном ботаника",
		PREPOSITIONAL = "комбинезоне ботаника",
	)

/obj/item/clothing/under/rank/hydroponics/skirt
	desc = "Комбинезон-юбка, обеспечивающий небольшую защиту от опасных растений."
	name = "botanist's jumpskirt"
	icon_state = "hydroponicsf"
	item_color = "hydroponicsf"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
	)

/obj/item/clothing/under/rank/hydroponics/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка ботаника",
		GENITIVE = "комбинезона-юбки ботаника",
		DATIVE = "комбинезону-юбке ботаника",
		ACCUSATIVE = "комбинезон-юбку ботаника",
		INSTRUMENTAL = "комбинезоном-юбкой ботаника",
		PREPOSITIONAL = "комбинезоне-юбке ботаника",
	)

/obj/item/clothing/under/rank/lawyer
	desc = "Строгая профессиональная одежда адвоката. Воротничок <i>безупречно</i> накрахмален."
	name = "lawyer uniform"
	gender = FEMALE
	icon_state = "internalaffairs"
	item_state = "internalaffairs"
	item_color = "internalaffairs"

/obj/item/clothing/under/rank/lawyer/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/lawyer::name)
		return ..()
	return alist(
		NOMINATIVE = "униформа адвоката",
		GENITIVE = "униформы адвоката",
		DATIVE = "униформе адвоката",
		ACCUSATIVE = "униформу адвоката",
		INSTRUMENTAL = "униформой адвоката",
		PREPOSITIONAL = "униформе адвоката",
	)

/obj/item/clothing/under/rank/lawyer/skirt
	name = "lawyer uniform with skirt"
	icon_state = "internalaffairsf"
	item_state = "internalaffairsf"
	item_color = "internalaffairsf"

/obj/item/clothing/under/rank/lawyer/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "форма адвоката с юбкой",
		GENITIVE = "формы адвоката с юбкой",
		DATIVE = "форме адвоката с юбкой",
		ACCUSATIVE = "форму адвоката с юбкой",
		INSTRUMENTAL = "формой адвоката с юбкой",
		PREPOSITIONAL = "форме адвоката с юбкой",
	)

/obj/item/clothing/under/rank/ntrep
	desc = "Хорошо отглаженная рубашка с чёрными брюками в тон."
	name = "dress shirt"
	gender = FEMALE
	icon_state = "internalaffairs"
	item_state = "internalaffairs"
	item_color = "internalaffairs"

/obj/item/clothing/under/rank/ntrep/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/ntrep::name)
		return ..()
	return alist(
		NOMINATIVE = "рубашка представителя",
		GENITIVE = "рубашки представителя",
		DATIVE = "рубашке представителя",
		ACCUSATIVE = "рубашку представителя",
		INSTRUMENTAL = "рубашкой представителя",
		PREPOSITIONAL = "рубашке представителя",
	)

/obj/item/clothing/under/rank/ntrep/skirt
	desc = "Чёрный низ, белый верх."
	name = "representative skirt"
	icon_state = "ntrepf"
	item_state = "ntrepf"
	item_color = "ntrepf"

/obj/item/clothing/under/rank/ntrep/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "форма представителя с юбкой",
		GENITIVE = "формы представителя с юбкой",
		DATIVE = "форме представителя с юбкой",
		ACCUSATIVE = "форму представителя с юбкой",
		INSTRUMENTAL = "формой представителя с юбкой",
		PREPOSITIONAL = "форме представителя с юбкой",
	)

/obj/item/clothing/under/rank/janitor
	desc = "Официальная рабочая форма уборщика станции. Обеспечивает небольшую защиту от биологических загрязнений."
	name = "janitor's jumpsuit"
	icon_state = "janitor"
	item_color = "janitor"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 10, FIRE = 0, ACID = 0)

/obj/item/clothing/under/rank/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон уборщика",
		GENITIVE = "комбинезона уборщика",
		DATIVE = "комбинезону уборщика",
		ACCUSATIVE = "комбинезон уборщика",
		INSTRUMENTAL = "комбинезоном уборщика",
		PREPOSITIONAL = "комбинезоне уборщика",
	)

/obj/item/clothing/under/lawyer
	name = "Lawyer suit"
	desc = "Элегантная деловая одежда."

/obj/item/clothing/under/lawyer/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/lawyer::name)
		return ..()
	return alist(
		NOMINATIVE = "костюм адвоката",
		GENITIVE = "костюма адвоката",
		DATIVE = "костюму адвоката",
		ACCUSATIVE = "костюм адвоката",
		INSTRUMENTAL = "костюмом адвоката",
		PREPOSITIONAL = "костюме адвоката",
	)

/obj/item/clothing/under/lawyer/black
	name = "black lawyer suit"
	icon_state = "lawyer_black"
	item_state = "lawyer_black"
	item_color = "lawyer_black"

/obj/item/clothing/under/lawyer/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный костюм адвоката",
		GENITIVE = "чёрного костюма адвоката",
		DATIVE = "чёрному костюму адвоката",
		ACCUSATIVE = "чёрный костюм адвоката",
		INSTRUMENTAL = "чёрным костюмом адвоката",
		PREPOSITIONAL = "чёрном костюме адвоката",
	)

/obj/item/clothing/under/lawyer/female
	name = "female lawyer suit"
	icon_state = "black_suit_fem"
	item_state = "black_suit_fem"
	item_color = "black_suit_fem"

/obj/item/clothing/under/lawyer/female/get_ru_names()
	return alist(
		NOMINATIVE = "женский костюм адвоката",
		GENITIVE = "женского костюма адвоката",
		DATIVE = "женскому костюму адвоката",
		ACCUSATIVE = "женский костюм адвоката",
		INSTRUMENTAL = "женским костюмом адвоката",
		PREPOSITIONAL = "женском костюме адвоката",
	)

/obj/item/clothing/under/lawyer/red
	name = "red lawyer suit"
	icon_state = "lawyer_red"
	item_state = "lawyer_red"
	item_color = "lawyer_red"

/obj/item/clothing/under/lawyer/red/get_ru_names()
	return alist(
		NOMINATIVE = "красный костюм адвоката",
		GENITIVE = "красного костюма адвоката",
		DATIVE = "красному костюму адвоката",
		ACCUSATIVE = "красный костюм адвоката",
		INSTRUMENTAL = "красным костюмом адвоката",
		PREPOSITIONAL = "красном костюме адвоката",
	)

/obj/item/clothing/under/lawyer/blue
	name = "blue lawyer suit"
	icon_state = "lawyer_blue"
	item_state = "lawyer_blue"
	item_color = "lawyer_blue"

/obj/item/clothing/under/lawyer/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синий костюм адвоката",
		GENITIVE = "синего костюма адвоката",
		DATIVE = "синему костюму адвоката",
		ACCUSATIVE = "синий костюм адвоката",
		INSTRUMENTAL = "синим костюмом адвоката",
		PREPOSITIONAL = "синем костюме адвоката",
	)

/obj/item/clothing/under/lawyer/bluesuit
	name = "Blue Suit"
	desc = "Элегантный костюм с галстуком."
	icon_state = "bluesuit"
	item_state = "bluesuit"
	item_color = "bluesuit"

/obj/item/clothing/under/lawyer/bluesuit/get_ru_names()
	return alist(
		NOMINATIVE = "синий костюм",
		GENITIVE = "синего костюма",
		DATIVE = "синему костюму",
		ACCUSATIVE = "синий костюм",
		INSTRUMENTAL = "синим костюмом",
		PREPOSITIONAL = "синем костюме",
	)

/obj/item/clothing/under/lawyer/purpsuit
	name = "Purple Suit"
	icon_state = "lawyer_purp"
	item_state = "lawyer_purp"
	item_color = "lawyer_purp"

/obj/item/clothing/under/lawyer/purpsuit/get_ru_names()
	return alist(
		NOMINATIVE = "фиолетовый костюм адвоката",
		GENITIVE = "фиолетового костюма адвоката",
		DATIVE = "фиолетовому костюму адвоката",
		ACCUSATIVE = "фиолетовый костюм адвоката",
		INSTRUMENTAL = "фиолетовым костюмом адвоката",
		PREPOSITIONAL = "фиолетовом костюме адвоката",
	)

/obj/item/clothing/under/lawyer/oldman
	name = "Old Man's Suit"
	desc = "Классический костюм пожилого джентльмена со встроенной поддержкой спины."
	icon_state = "oldman"
	item_state = "oldman"
	item_color = "oldman"
	dying_key = DYE_REGISTRY_UNDER

/obj/item/clothing/under/lawyer/oldman/get_ru_names()
	return alist(
		NOMINATIVE = "старомодный костюм",
		GENITIVE = "старомодного костюма",
		DATIVE = "старомодному костюму",
		ACCUSATIVE = "старомодный костюм",
		INSTRUMENTAL = "старомодным костюмом",
		PREPOSITIONAL = "старомодном костюме",
	)

/obj/item/clothing/under/librarian
	name = "sensible suit"
	desc = "Очень... благоразумный костюм."
	icon_state = "red_suit"
	item_state = "red_suit"
	item_color = "red_suit"

/obj/item/clothing/under/librarian/get_ru_names()
	return alist(
		NOMINATIVE = "костюм библиотекаря",
		GENITIVE = "костюма библиотекаря",
		DATIVE = "костюму библиотекаря",
		ACCUSATIVE = "костюм библиотекаря",
		INSTRUMENTAL = "костюмом библиотекаря",
		PREPOSITIONAL = "костюме библиотекаря",
	)

/obj/item/clothing/under/mime
	name = "mime's outfit"
	desc = "Цветовым разнообразием не отличается."
	icon_state = "mime"
	item_state = "mime"
	item_color = "mime"
	dying_key = DYE_REGISTRY_UNDER

/obj/item/clothing/under/mime/get_ru_names()
	return alist(
		NOMINATIVE = "костюм мима",
		GENITIVE = "костюма мима",
		DATIVE = "костюму мима",
		ACCUSATIVE = "костюм мима",
		INSTRUMENTAL = "костюмом мима",
		PREPOSITIONAL = "костюме мима",
	)

/obj/item/clothing/under/mime/nodrop

/obj/item/clothing/under/mime/nodrop/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/under/rank/miner
	name = "shaft miner's jumpsuit"
	desc = "Стильный комбинезон с прочными подкладками. Покрыты тонким слоем грязи и пепла, \
			который, видимо, уже никогда не смоется."
	icon_state = "miner"
	item_state = "miner"
	item_color = "miner"

/obj/item/clothing/under/rank/miner/get_ru_names()
	return alist(
		NOMINATIVE = "шахтёрский комбинезон",
		GENITIVE = "шахтёрского комбинезона",
		DATIVE = "шахтёрскому комбинезону",
		ACCUSATIVE = "шахтёрский комбинезон",
		INSTRUMENTAL = "шахтёрским комбинезоном",
		PREPOSITIONAL = "шахтёрском комбинезоне"
	)

/obj/item/clothing/under/rank/miner/alt
	name = "shaft miner's sweater"
	desc = "Уютный рабочий свитер в старомодном стиле."
	icon_state = "miner_alt"
	item_state = "miner_alt"
	item_color = "miner_alt"

/obj/item/clothing/under/rank/miner/alt/get_ru_names()
	return alist(
		NOMINATIVE = "шахтёрский свитер",
		GENITIVE = "шахтёрского свитера",
		DATIVE = "шахтёрскому свитеру",
		ACCUSATIVE = "шахтёрский свитер",
		INSTRUMENTAL = "шахтёрским свитером",
		PREPOSITIONAL = "шахтёрском свитере"
	)

/obj/item/clothing/under/rank/miner/lavaland
	desc = "Зелёная униформа, созданная для работы в опасных условиях."
	icon_state = "explorer"
	item_state = "explorer"
	item_color = "explorer"

/obj/item/clothing/under/barber
	desc = "Рабочая форма парикмахера."
	name = "barber's uniform"
	gender = FEMALE
	icon_state = "barber"
	item_state = "barber"
	item_color = "barber"

/obj/item/clothing/under/barber/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/barber::name)
		return ..()
	return alist(
		NOMINATIVE = "униформа парикмахера",
		GENITIVE = "униформы парикмахера",
		DATIVE = "униформе парикмахера",
		ACCUSATIVE = "униформу парикмахера",
		INSTRUMENTAL = "униформой парикмахера",
		PREPOSITIONAL = "униформе парикмахера",
	)

/obj/item/clothing/under/barber/skirt
	desc = "Рабочая форма парикмахера с юбкой."
	name = "barber's skirt"
	icon_state = "barberf"
	item_state = "barberf"
	item_color = "barberf"
	over_shoes = TRUE

/obj/item/clothing/under/barber/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "форма парикмахера с юбкой",
		GENITIVE = "формы парикмахера с юбкой",
		DATIVE = "форме парикмахера с юбкой",
		ACCUSATIVE = "форму парикмахера с юбкой",
		INSTRUMENTAL = "формой парикмахера с юбкой",
		PREPOSITIONAL = "форме парикмахера с юбкой",
	)

/obj/item/clothing/under/artist
	desc = "Парадная форма с застёжкой сбоку."
	name = "parade chef's uniform"
	gender = FEMALE
	icon_state = "artist"
	item_state = "artist"
	item_color = "artist"

/obj/item/clothing/under/artist/get_ru_names()
	return alist(
		NOMINATIVE = "парадная униформа повара",
		GENITIVE = "парадной униформы повара",
		DATIVE = "парадной униформе повара",
		ACCUSATIVE = "парадную униформу повара",
		INSTRUMENTAL = "парадной униформой повара",
		PREPOSITIONAL = "парадной униформе повара",
	)
