/*
 * Job related
 */
//Paramedic
/obj/item/clothing/suit/storage/paramedic
	name = "paramedic vest"
	desc = "Сигнальный жилет, который носят при эвакуации пострадавших."
	icon_state = "paramedic-vest"
	item_state = "paramedic-vest"
	allowed = list(
		/obj/item/analyzer,
		/obj/item/autopsy_scanner,
		/obj/item/bodyanalyzer,
		/obj/item/dnainjector,
		/obj/item/dna_notepad,
		/obj/item/flashlight/pen,
		/obj/item/gun/syringe,
		/obj/item/handheld_defibrillator,
		/obj/item/healthanalyzer,
		/obj/item/paper,
		/obj/item/pinpointer/crew,
		/obj/item/rad_laser,
		/obj/item/reagent_containers/applicator,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/food/pill,
		/obj/item/reagent_containers/cup/beaker,
		/obj/item/reagent_containers/cup/bottle,
		/obj/item/reagent_containers/hypospray,
		/obj/item/reagent_containers/iv_bag,
		/obj/item/reagent_containers/spray/cleaner,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_scanner,
		/obj/item/roller/holo,
		/obj/item/sensor_device,
		/obj/item/soap,
		/obj/item/stack/medical,
		/obj/item/storage/bag/bio,
		/obj/item/storage/bag/chemistry,
		/obj/item/storage/pill_bottle,
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/tourniquet,
	)
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 10, fire = 50, acid = 50)
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
	)

/obj/item/clothing/suit/storage/paramedic/get_ru_names()
	return alist(
		NOMINATIVE = "жилет парамедика",
		GENITIVE = "жилета парамедика",
		DATIVE = "жилету парамедика",
		ACCUSATIVE = "жилет парамедика",
		INSTRUMENTAL = "жилетом парамедика",
		PREPOSITIONAL = "жилете парамедика",
	)

/obj/item/clothing/suit/storage/paramedic_jacket
	name = "paramedic jacket"
	gender = FEMALE
	desc = "Стандартная рабочая куртка парамедика с яркими светоотражающими полосами."
	blood_overlay_type = "armor"
	icon_state = "paramedic_jacket_open"
	item_state = "paramedic_jacket_open"
	allowed = list(
		/obj/item/analyzer,
		/obj/item/autopsy_scanner,
		/obj/item/bodyanalyzer,
		/obj/item/dnainjector,
		/obj/item/dna_notepad,
		/obj/item/flashlight/pen,
		/obj/item/gun/syringe,
		/obj/item/handheld_defibrillator,
		/obj/item/healthanalyzer,
		/obj/item/paper,
		/obj/item/pinpointer/crew,
		/obj/item/rad_laser,
		/obj/item/reagent_containers/applicator,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/food/pill,
		/obj/item/reagent_containers/cup/beaker,
		/obj/item/reagent_containers/cup/bottle,
		/obj/item/reagent_containers/hypospray,
		/obj/item/reagent_containers/iv_bag,
		/obj/item/reagent_containers/spray/cleaner,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_scanner,
		/obj/item/roller/holo,
		/obj/item/sensor_device,
		/obj/item/soap,
		/obj/item/stack/medical,
		/obj/item/storage/bag/bio,
		/obj/item/storage/bag/chemistry,
		/obj/item/storage/pill_bottle,
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/tourniquet,
	)
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 10, fire = 50, acid = 50)
	ignore_suitadjust = FALSE
	adjust_flavour = "unbutton"

/obj/item/clothing/suit/storage/paramedic_jacket/get_ru_names()
	return alist(
		NOMINATIVE = "куртка парамедика",
		GENITIVE = "куртки парамедика",
		DATIVE = "куртке парамедика",
		ACCUSATIVE = "куртку парамедика",
		INSTRUMENTAL = "курткой парамедика",
		PREPOSITIONAL = "куртке парамедика",
	)

/obj/item/clothing/suit/storage/paramedic_jacket/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

//Brig Physician
/obj/item/clothing/suit/storage/brigdoc
	name = "brig physician vest"
	desc = "Жилет врача, занимающегося заключёнными."
	icon_state = "brigphysician-vest"
	item_state = "brigphysician-vest"
	allowed = list(
		/obj/item/analyzer,
		/obj/item/autopsy_scanner,
		/obj/item/bodyanalyzer,
		/obj/item/dnainjector,
		/obj/item/dna_notepad,
		/obj/item/flashlight/pen,
		/obj/item/gun/syringe,
		/obj/item/handheld_defibrillator,
		/obj/item/healthanalyzer,
		/obj/item/paper,
		/obj/item/pinpointer/crew,
		/obj/item/rad_laser,
		/obj/item/reagent_containers/applicator,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/food/pill,
		/obj/item/reagent_containers/cup/beaker,
		/obj/item/reagent_containers/cup/bottle,
		/obj/item/reagent_containers/hypospray,
		/obj/item/reagent_containers/iv_bag,
		/obj/item/reagent_containers/spray/cleaner,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_scanner,
		/obj/item/roller/holo,
		/obj/item/sensor_device,
		/obj/item/soap,
		/obj/item/stack/medical,
		/obj/item/storage/bag/bio,
		/obj/item/storage/bag/chemistry,
		/obj/item/storage/pill_bottle,
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/tourniquet,
	)
	armor = list(melee = 10, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 10, fire = 50, acid = 50)

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/brigdoc/get_ru_names()
	return alist(
		NOMINATIVE = "жилет бриг-медика",
		GENITIVE = "жилета бриг-медика",
		DATIVE = "жилету бриг-медика",
		ACCUSATIVE = "жилет бриг-медика",
		INSTRUMENTAL = "жилетом бриг-медика",
		PREPOSITIONAL = "жилете бриг-медика",
	)

//Botanist
/obj/item/clothing/suit/apron
	name = "apron"
	desc = "Простой синий фартук."
	icon_state = "apron"
	item_state = "apron"
	blood_overlay_type = "armor"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	allowed = list(/obj/item/reagent_containers/spray/plantbgone,/obj/item/plant_analyzer,/obj/item/seeds,/obj/item/reagent_containers/cup/bottle, /obj/item/reagent_containers/cup/beaker, /obj/item/cultivator,/obj/item/reagent_containers/spray/pestspray,/obj/item/hatchet,/obj/item/storage/bag/plants)

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/apron/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/apron::name)
		return ..()
	return alist(
		NOMINATIVE = "синий фартук",
		GENITIVE = "синего фартука",
		DATIVE = "синему фартуку",
		ACCUSATIVE = "синий фартук",
		INSTRUMENTAL = "синим фартуком",
		PREPOSITIONAL = "синем фартуке",
	)

//Captain
/obj/item/clothing/suit/captunic
	name = "captain's parade tunic"
	desc = "Позволяет капитану продемонстрировать свой статус."
	icon_state = "captunic"
	item_state = "bio_suit"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	flags_inv = HIDEJUMPSUIT
	allowed = list(/obj/item/disk, /obj/item/stamp, /obj/item/reagent_containers/cup/glass/flask, /obj/item/melee, /obj/item/storage/lockbox/medal, /obj/item/flash, /obj/item/storage/box/matches, /obj/item/lighter, /obj/item/clothing/mask/cigarette, /obj/item/storage/fancy/cigarettes, /obj/item/tank/internals/emergency_oxygen)

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/captunic/get_ru_names()
	return alist(
		NOMINATIVE = "парадный китель капитана",
		GENITIVE = "парадного кителя капитана",
		DATIVE = "парадному кителю капитана",
		ACCUSATIVE = "парадный китель капитана",
		INSTRUMENTAL = "парадным кителем капитана",
		PREPOSITIONAL = "парадном кителе капитана",
	)

/obj/item/clothing/suit/captunic/coat
	name = "captain fur coat"
	gender = FEMALE
	desc = "Изготовлена из натурального меха."
	item_state = "cap_coat"
	icon_state = "cap_coat"
	flags_inv_transparent = HIDEJUMPSUIT

/obj/item/clothing/suit/captunic/coat/get_ru_names()
	return alist(
		NOMINATIVE = "шуба капитана",
		GENITIVE = "шубы капитана",
		DATIVE = "шубе капитана",
		ACCUSATIVE = "шубу капитана",
		INSTRUMENTAL = "шубой капитана",
		PREPOSITIONAL = "шубе капитана",
	)

/obj/item/clothing/suit/captunic/parade
	name = "captain's parade jacket"
	gender = FEMALE
	icon_state = "cap_jacket_black_open"
	item_state = "cap_jacket_black_open"
	ignore_suitadjust = FALSE
	flags_inv_transparent = HIDEJUMPSUIT
	adjust_flavour = "unbutton"

/obj/item/clothing/suit/captunic/parade/get_ru_names()
	return alist(
		NOMINATIVE = "парадная куртка капитана",
		GENITIVE = "парадной куртки капитана",
		DATIVE = "парадной куртке капитана",
		ACCUSATIVE = "парадную куртку капитана",
		INSTRUMENTAL = "парадной курткой капитана",
		PREPOSITIONAL = "парадной куртке капитана",
	)

/obj/item/clothing/suit/captunic/parade/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/suit/captunic/parade/alt
	icon_state = "dress_capjacket_black_open"
	item_state = "dress_capjacket_black_open"

/obj/item/clothing/suit/captunic/jacket
	name = "captain's jacket"
	gender = FEMALE
	icon_state = "cap_jacket_open"
	item_state = "cap_jacket_open"
	ignore_suitadjust = FALSE
	flags_inv_transparent = HIDEJUMPSUIT
	adjust_flavour = "unbutton"

/obj/item/clothing/suit/captunic/jacket/get_ru_names()
	return alist(
		NOMINATIVE = "куртка капитана",
		GENITIVE = "куртки капитана",
		DATIVE = "куртке капитана",
		ACCUSATIVE = "куртку капитана",
		INSTRUMENTAL = "курткой капитана",
		PREPOSITIONAL = "куртке капитана",
	)

/obj/item/clothing/suit/captunic/jacket/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/suit/captunic/bomber
	name = "captain's bomber jacket"
	icon_state = "bomber_captain_open"
	item_state = "bomber_captain_open"
	ignore_suitadjust = FALSE
	flags_inv_transparent = HIDEJUMPSUIT
	adjust_flavour = "unbutton"

/obj/item/clothing/suit/captunic/bomber/get_ru_names()
	return alist(
		NOMINATIVE = "бомбер капитана",
		GENITIVE = "бомбера капитана",
		DATIVE = "бомберу капитана",
		ACCUSATIVE = "бомбер капитана",
		INSTRUMENTAL = "бомбером капитана",
		PREPOSITIONAL = "бомбере капитана",
	)

/obj/item/clothing/suit/captunic/bomber/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

//Chaplain
/obj/item/clothing/suit/hooded/chaplain_hoodie
	name = "chaplain hoodie"
	gender = FEMALE
	desc = "Всё в этой одежде словно призывает к тишине."
	icon_state = "chaplain_hoodie"
	item_state = "chaplain_hoodie"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	hoodtype = /obj/item/clothing/head/hooded/chaplain_hood
	allowed = list(/obj/item/storage/bible, /obj/item/nullrod, /obj/item/reagent_containers/cup/glass/bottle/holywater, /obj/item/storage/fancy/candle_box, /obj/item/candle, /obj/item/tank/internals/emergency_oxygen)

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/hooded/chaplain_hoodie/get_ru_names()
	return alist(
		NOMINATIVE = "ряса священника",
		GENITIVE = "рясы священника",
		DATIVE = "рясе священника",
		ACCUSATIVE = "рясу священника",
		INSTRUMENTAL = "рясой священника",
		PREPOSITIONAL = "рясе священника",
	)

/obj/item/clothing/suit/hooded/chaplain_hoodie/no_name
	name = "dark hoodie"
	desc = "Устрашающее тёмное одеяние из плотной ткани."
	hoodtype = /obj/item/clothing/head/hooded/chaplain_hood/no_name

/obj/item/clothing/suit/hooded/chaplain_hoodie/no_name/get_ru_names()
	return alist(
		NOMINATIVE = "тёмная ряса",
		GENITIVE = "тёмной рясы",
		DATIVE = "тёмной рясе",
		ACCUSATIVE = "тёмную рясу",
		INSTRUMENTAL = "тёмной рясой",
		PREPOSITIONAL = "тёмной рясе",
	)

//Chaplain
/obj/item/clothing/suit/hooded/nun
	name = "nun robe"
	gender = FEMALE
	desc = "Вершина благочестия в этой звёздной системе."
	icon_state = "nun"
	item_state = "nun"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS|HANDS
	flags_inv = HIDESHOES|HIDEJUMPSUIT
	hoodtype = /obj/item/clothing/head/hooded/nun_hood
	allowed = list(/obj/item/storage/bible, /obj/item/nullrod, /obj/item/reagent_containers/cup/glass/bottle/holywater, /obj/item/storage/fancy/candle_box, /obj/item/candle, /obj/item/tank/internals/emergency_oxygen)

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/hooded/nun/get_ru_names()
	return alist(
		NOMINATIVE = "ряса монахини",
		GENITIVE = "рясы монахини",
		DATIVE = "рясе монахини",
		ACCUSATIVE = "рясу монахини",
		INSTRUMENTAL = "рясой монахини",
		PREPOSITIONAL = "рясе монахини",
	)

//Chaplain
/obj/item/clothing/suit/hooded/monk
	name = "monk robe"
	gender = FEMALE
	desc = "Деревянная дощечка в комплект не входит."
	icon_state = "monkrobe"
	item_state = "monkrobe"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS|HANDS
	flags_inv = HIDEJUMPSUIT
	hoodtype = /obj/item/clothing/head/hooded/monk_hood
	allowed = list(/obj/item/storage/bible, /obj/item/nullrod, /obj/item/reagent_containers/cup/glass/bottle/holywater, /obj/item/storage/fancy/candle_box, /obj/item/candle, /obj/item/tank/internals/emergency_oxygen)

/obj/item/clothing/suit/hooded/monk/get_ru_names()
	return alist(
		NOMINATIVE = "ряса монаха",
		GENITIVE = "рясы монаха",
		DATIVE = "рясе монаха",
		ACCUSATIVE = "рясу монаха",
		INSTRUMENTAL = "рясой монаха",
		PREPOSITIONAL = "рясе монаха",
	)

/obj/item/clothing/suit/witchhunter
	name = "witchhunter garb"
	gender = NEUTER
	desc = "Весит не столько, сколько утка."
	icon_state = "witchhunter"
	item_state = "witchhunter"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	allowed = list(/obj/item/storage/bible, /obj/item/nullrod, /obj/item/reagent_containers/cup/glass/bottle/holywater, /obj/item/storage/fancy/candle_box, /obj/item/candle, /obj/item/tank/internals/emergency_oxygen)

/obj/item/clothing/suit/witchhunter/get_ru_names()
	return alist(
		NOMINATIVE = "одеяние охотника на ведьм",
		GENITIVE = "одеяния охотника на ведьм",
		DATIVE = "одеянию охотника на ведьм",
		ACCUSATIVE = "одеяние охотника на ведьм",
		INSTRUMENTAL = "одеянием охотника на ведьм",
		PREPOSITIONAL = "одеянии охотника на ведьм",
	)

//Chef
/obj/item/clothing/suit/chef
	name = "chef's apron"
	desc = "Фартук повара высшего класса."
	icon_state = "chef"
	item_state = "chef"
	gas_transfer_coefficient = 0.90
	permeability_coefficient = 0.50
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	allowed = list (/obj/item/kitchen/knife)

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/chef/get_ru_names()
	return alist(
		NOMINATIVE = "фартук шеф-повара",
		GENITIVE = "фартука шеф-повара",
		DATIVE = "фартуку шеф-повара",
		ACCUSATIVE = "фартук шеф-повара",
		INSTRUMENTAL = "фартуком шеф-повара",
		PREPOSITIONAL = "фартуке шеф-повара",
	)

//Chef
/obj/item/clothing/suit/chef/classic
	name = "classic chef's apron"
	desc = "Простой белый поварской фартук."
	icon_state = "apronchef"
	item_state = "apronchef"
	blood_overlay_type = "armor"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	allowed = list(/obj/item/kitchen/knife)

/obj/item/clothing/suit/chef/classic/get_ru_names()
	return alist(
		NOMINATIVE = "классический фартук повара",
		GENITIVE = "классического фартука повара",
		DATIVE = "классическому фартуку повара",
		ACCUSATIVE = "классический фартук повара",
		INSTRUMENTAL = "классическим фартуком повара",
		PREPOSITIONAL = "классическом фартуке повара",
	)

//Detective
/obj/item/clothing/suit/storage/det_suit
	name = "coat"
	desc = "Универсальный тренч XVIII века. Его владелец явно настроен серьёзно."
	icon_state = "detective"
	item_state = "det_suit"
	blood_overlay_type = "coat"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	allowed = list(/obj/item/tank/internals/emergency_oxygen, /obj/item/reagent_containers/spray/pepper, /obj/item/flashlight, /obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/detective_scanner, /obj/item/taperecorder)
	armor = list(MELEE = 25, BULLET = 10, LASER = 25, ENERGY = 10, BOMB = 0, BIO = 0, FIRE = 0, ACID = 45)
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/det_suit/get_ru_names()
	return alist(
		NOMINATIVE = "плащ детектива",
		GENITIVE = "плаща детектива",
		DATIVE = "плащу детектива",
		ACCUSATIVE = "плащ детектива",
		INSTRUMENTAL = "плащом детектива",
		PREPOSITIONAL = "плаще детектива",
	)

/obj/item/clothing/suit/storage/det_suit/black
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
	)
	icon_state = "detective_black"

//Forensics
/obj/item/clothing/suit/storage/det_suit/forensics
	name = "jacket"
	gender = FEMALE
	desc = "Рабочая куртка криминалиста."
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	cold_protection = UPPER_TORSO|LOWER_TORSO|ARMS
	heat_protection = UPPER_TORSO|LOWER_TORSO|ARMS

/obj/item/clothing/suit/storage/det_suit/forensics/get_ru_names()
	return alist(
		NOMINATIVE = "куртка криминалиста",
		GENITIVE = "куртки криминалиста",
		DATIVE = "куртке криминалиста",
		ACCUSATIVE = "куртку криминалиста",
		INSTRUMENTAL = "курткой криминалиста",
		PREPOSITIONAL = "куртке криминалиста",
	)

/obj/item/clothing/suit/storage/det_suit/forensics/red
	name = "red jacket"
	desc = "Красная рабочая куртка криминалиста."
	icon_state = "forensics_red"

/obj/item/clothing/suit/storage/det_suit/forensics/red/get_ru_names()
	return alist(
		NOMINATIVE = "красная куртка криминалиста",
		GENITIVE = "красной куртки криминалиста",
		DATIVE = "красной куртке криминалиста",
		ACCUSATIVE = "красную куртку криминалиста",
		INSTRUMENTAL = "красной курткой криминалиста",
		PREPOSITIONAL = "красной куртке криминалиста",
	)

/obj/item/clothing/suit/storage/det_suit/forensics/blue
	name = "blue jacket"
	desc = "Синяя рабочая куртка криминалиста."
	icon_state = "forensics_blue"

/obj/item/clothing/suit/storage/det_suit/forensics/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синяя куртка криминалиста",
		GENITIVE = "синей куртки криминалиста",
		DATIVE = "синей куртке криминалиста",
		ACCUSATIVE = "синюю куртку криминалиста",
		INSTRUMENTAL = "синей курткой криминалиста",
		PREPOSITIONAL = "синей куртке криминалиста",
	)

/obj/item/clothing/suit/storage/det_suit/forensics/blaser
	name = "black jacket"
	gender = MALE
	desc = "Чёрный пиджак криминалиста."
	icon_state = "dec_blazer_black"
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK =  'icons/mob/clothing/species/drask/suit.dmi',
	)

/obj/item/clothing/suit/storage/det_suit/forensics/blaser/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный пиджак криминалиста",
		GENITIVE = "чёрного пиджака криминалиста",
		DATIVE = "чёрному пиджаку криминалиста",
		ACCUSATIVE = "чёрный пиджак криминалиста",
		INSTRUMENTAL = "чёрным пиджаком криминалиста",
		PREPOSITIONAL = "чёрном пиджаке криминалиста",
	)

/obj/item/clothing/suit/storage/det_suit/forensics/blaser/brown
	name = "brown jacket"
	desc = "Коричневый пиджак криминалиста."
	icon_state = "dec_blazer_brown"

/obj/item/clothing/suit/storage/det_suit/forensics/blaser/brown/get_ru_names()
	return alist(
		NOMINATIVE = "коричневый пиджак криминалиста",
		GENITIVE = "коричневого пиджака криминалиста",
		DATIVE = "коричневому пиджаку криминалиста",
		ACCUSATIVE = "коричневый пиджак криминалиста",
		INSTRUMENTAL = "коричневым пиджаком криминалиста",
		PREPOSITIONAL = "коричневом пиджаке криминалиста",
	)

/obj/item/clothing/suit/storage/det_suit/forensics/blaser/grey
	name = "grey jacket"
	desc = "Серый пиджак криминалиста."
	icon_state = "dec_blazer_grey"

/obj/item/clothing/suit/storage/det_suit/forensics/blaser/grey/get_ru_names()
	return alist(
		NOMINATIVE = "серый пиджак криминалиста",
		GENITIVE = "серого пиджака криминалиста",
		DATIVE = "серому пиджаку криминалиста",
		ACCUSATIVE = "серый пиджак криминалиста",
		INSTRUMENTAL = "серым пиджаком криминалиста",
		PREPOSITIONAL = "сером пиджаке криминалиста",
	)
//Blueshield
/obj/item/clothing/suit/storage/blueshield
	name = "blueshield coat"
	gender = NEUTER
	desc = "Дорогая вещь от НТ. Наконец-то у вас есть собственное пальто."
	icon_state = "blueshieldcoat"
	item_state = "blueshieldcoat"
	blood_overlay_type = "coat"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	allowed = list(/obj/item/gun/energy,/obj/item/reagent_containers/spray/pepper,/obj/item/gun/projectile,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/flashlight/seclite)
	armor = list(melee = 25, bullet = 10, laser = 25, energy = 10, bomb = 0, bio = 0, fire = 0, acid = 45)
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/blueshield/get_ru_names()
	return alist(
		NOMINATIVE = "пальто офицера \"Синий Щит\"",
		GENITIVE = "пальто офицера \"Синий Щит\"",
		DATIVE = "пальто офицера \"Синий Щит\"",
		ACCUSATIVE = "пальто офицера \"Синий Щит\"",
		INSTRUMENTAL = "пальто офицера \"Синий Щит\"",
		PREPOSITIONAL = "пальто офицера \"Синий Щит\"",
	)

/obj/item/clothing/suit/storage/blueshield/srt
	name = "SRT coat"
	desc = "Тёмно-синее бронированное пальто. Хорошо защищает от большинства видов повреждений."
	armor = list(melee = 45, bullet = 35, laser = 35, energy = 20, bomb = 50, fire = 40, acid = 90)

/obj/item/clothing/suit/storage/blueshield/srt/get_ru_names()
	return alist(
		NOMINATIVE = "пальто SRT",
		GENITIVE = "пальто SRT",
		DATIVE = "пальто SRT",
		ACCUSATIVE = "пальто SRT",
		INSTRUMENTAL = "пальто SRT",
		PREPOSITIONAL = "пальто SRT",
	)

//Engineering
/obj/item/clothing/suit/storage/hazardvest
	name = "hazard vest"
	desc = "Светоотражающий жилет для работы в опасных зонах."
	icon_state = "hazard"
	item_state = "hazard"
	blood_overlay_type = "armor"
	allowed = list (/obj/item/flashlight, /obj/item/t_scanner, /obj/item/tank/internals/emergency_oxygen, /obj/item/rcd, /obj/item/rpd)
	resistance_flags = NONE

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/hazardvest/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/storage/hazardvest::name)
		return ..()
	return alist(
		NOMINATIVE = "сигнальный жилет",
		GENITIVE = "сигнального жилета",
		DATIVE = "сигнальному жилету",
		ACCUSATIVE = "сигнальный жилет",
		INSTRUMENTAL = "сигнальным жилетом",
		PREPOSITIONAL = "сигнальном жилете",
	)

/obj/item/clothing/suit/storage/hazardvest/beltdonor
	name = "hazard belt"
	gender = FEMALE
	desc = "Хорошо заметная ременная система для работы в опасных зонах. Изготовлена из высококачественных материалов."
	icon_state = "hazard_belt"
	item_state = "hazard_belt"

	sprite_sheets = list(
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
	)

/obj/item/clothing/suit/storage/hazardvest/beltdonor/get_ru_names()
	return alist(
		NOMINATIVE = "сигнальная разгрузка",
		GENITIVE = "сигнальной разгрузки",
		DATIVE = "сигнальной разгрузке",
		ACCUSATIVE = "сигнальную разгрузку",
		INSTRUMENTAL = "сигнальной разгрузкой",
		PREPOSITIONAL = "сигнальной разгрузке",
	)

/obj/item/clothing/suit/storage/hazardvest/beltdonor/atmos
	name = "atmospherics hazard belt"
	icon_state = "atmos_belt"
	item_state = "atmos_belt"

/obj/item/clothing/suit/storage/hazardvest/beltdonor/atmos/get_ru_names()
	return alist(
		NOMINATIVE = "атмосферная сигнальная разгрузка",
		GENITIVE = "атмосферной сигнальной разгрузки",
		DATIVE = "атмосферной сигнальной разгрузке",
		ACCUSATIVE = "атмосферную сигнальную разгрузку",
		INSTRUMENTAL = "атмосферной сигнальной разгрузкой",
		PREPOSITIONAL = "атмосферной сигнальной разгрузке",
	)

//Lawyer
/obj/item/clothing/suit/storage/lawyer
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/lawyer/blackjacket
	name = "black suit jacket"
	desc = "Элегантный классический пиджак."
	icon_state = "suitjacket_black_open"
	item_state = "suitjacket_black_open"
	blood_overlay_type = "coat"
	body_parts_covered = UPPER_TORSO|ARMS
	ignore_suitadjust = FALSE
	adjust_flavour = "unbutton"

/obj/item/clothing/suit/storage/lawyer/blackjacket/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный пиджак",
		GENITIVE = "чёрного пиджака",
		DATIVE = "чёрному пиджаку",
		ACCUSATIVE = "чёрный пиджак",
		INSTRUMENTAL = "чёрным пиджаком",
		PREPOSITIONAL = "чёрном пиджаке",
	)

/obj/item/clothing/suit/storage/lawyer/blackjacket/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/suit/storage/lawyer/bluejacket
	name = "blue suit jacket"
	desc = "Элегантный классический пиджак."
	icon_state = "suitjacket_blue_open"
	item_state = "suitjacket_blue_open"
	blood_overlay_type = "coat"
	body_parts_covered = UPPER_TORSO|ARMS
	ignore_suitadjust = FALSE
	adjust_flavour = "unbutton"

/obj/item/clothing/suit/storage/lawyer/bluejacket/get_ru_names()
	return alist(
		NOMINATIVE = "синий пиджак",
		GENITIVE = "синего пиджака",
		DATIVE = "синему пиджаку",
		ACCUSATIVE = "синий пиджак",
		INSTRUMENTAL = "синим пиджаком",
		PREPOSITIONAL = "синем пиджаке",
	)

/obj/item/clothing/suit/storage/lawyer/bluejacket/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/suit/storage/lawyer/purpjacket
	name = "purple suit jacket"
	desc = "Элегантный классический пиджак."
	icon_state = "suitjacket_purp"
	item_state = "suitjacket_purp"
	blood_overlay_type = "coat"
	body_parts_covered = UPPER_TORSO|ARMS

/obj/item/clothing/suit/storage/lawyer/purpjacket/get_ru_names()
	return alist(
		NOMINATIVE = "фиолетовый пиджак",
		GENITIVE = "фиолетового пиджака",
		DATIVE = "фиолетовому пиджаку",
		ACCUSATIVE = "фиолетовый пиджак",
		INSTRUMENTAL = "фиолетовым пиджаком",
		PREPOSITIONAL = "фиолетовом пиджаке",
	)

/obj/item/clothing/suit/storage/qm
	name = "quartermaster jacket"
	gender = FEMALE
	desc = "Удобная рабочая куртка с дополнительными карманами."
	icon_state = "qm_jacket_open"
	item_state = "qm_jacket_open"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	flags_inv = HIDEJUMPSUIT
	flags_inv_transparent = HIDEJUMPSUIT
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/storage/fancy/cigarettes, /obj/item/clothing/mask/cigarette, /obj/item/lighter, /obj/item/rcs, /obj/item/stack/packageWrap, /obj/item/stack/wrapping_paper, /obj/item/destTagger, /obj/item/pen, /obj/item/paper, /obj/item/stamp, /obj/item/qm_quest_tablet, /obj/item/gun/projectile/shotgun)
	ignore_suitadjust = FALSE
	adjust_flavour = "unbutton"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/qm/get_ru_names()
	return alist(
		NOMINATIVE = "куртка квартирмейстера",
		GENITIVE = "куртки квартирмейстера",
		DATIVE = "куртке квартирмейстера",
		ACCUSATIVE = "куртку квартирмейстера",
		INSTRUMENTAL = "курткой квартирмейстера",
		PREPOSITIONAL = "куртке квартирмейстера",
	)

/obj/item/clothing/suit/storage/qm/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

//Lawyer ex Internal Affairs
/obj/item/clothing/suit/storage/internalaffairs
	name = "Lawyer jacket"
	desc = "Гладкий чёрный пиджак."
	icon_state = "ia_jacket_open"
	item_state = "ia_jacket_open"
	blood_overlay_type = "coat"
	body_parts_covered = UPPER_TORSO|ARMS
	ignore_suitadjust = FALSE
	adjust_flavour = "unbutton"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/internalaffairs/get_ru_names()
	return alist(
		NOMINATIVE = "пиджак юриста",
		GENITIVE = "пиджака юриста",
		DATIVE = "пиджаку юриста",
		ACCUSATIVE = "пиджак юриста",
		INSTRUMENTAL = "пиджаком юриста",
		PREPOSITIONAL = "пиджаке юриста",
	)

/obj/item/clothing/suit/storage/internalaffairs/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/suit/storage/ntrep
	name = "Nanotrasen Representative jacket"
	desc = "Изысканный чёрный пиджак, который выдают представителям \"Нанотрейзен\"."
	icon_state = "ntrep"
	item_state = "ntrep"
	blood_overlay_type = "coat"
	body_parts_covered = UPPER_TORSO|ARMS
	adjust_flavour = "unbutton"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/ntrep/get_ru_names()
	return alist(
		NOMINATIVE = "пиджак представителя НТ",
		GENITIVE = "пиджака представителя НТ",
		DATIVE = "пиджаку представителя НТ",
		ACCUSATIVE = "пиджак представителя НТ",
		INSTRUMENTAL = "пиджаком представителя НТ",
		PREPOSITIONAL = "пиджаке представителя НТ",
	)

/obj/item/clothing/suit/storage/ntrep/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

//Medical
/obj/item/clothing/suit/storage/fr_jacket
	name = "first responder jacket"
	gender = FEMALE
	desc = "Яркая медицинская куртка для оказания первой помощи."
	icon_state = "fr_jacket_open"
	item_state = "fr_jacket"
	blood_overlay_type = "armor"
	allowed = list(
		/obj/item/analyzer,
		/obj/item/autopsy_scanner,
		/obj/item/bodyanalyzer,
		/obj/item/dnainjector,
		/obj/item/dna_notepad,
		/obj/item/flashlight/pen,
		/obj/item/gun/syringe,
		/obj/item/handheld_defibrillator,
		/obj/item/healthanalyzer,
		/obj/item/paper,
		/obj/item/pinpointer/crew,
		/obj/item/rad_laser,
		/obj/item/reagent_containers/applicator,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/food/pill,
		/obj/item/reagent_containers/cup/beaker,
		/obj/item/reagent_containers/cup/bottle,
		/obj/item/reagent_containers/hypospray,
		/obj/item/reagent_containers/iv_bag,
		/obj/item/reagent_containers/spray/cleaner,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_scanner,
		/obj/item/roller/holo,
		/obj/item/sensor_device,
		/obj/item/soap,
		/obj/item/stack/medical,
		/obj/item/storage/bag/bio,
		/obj/item/storage/bag/chemistry,
		/obj/item/storage/pill_bottle,
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/tourniquet,
	)
	ignore_suitadjust = FALSE
	adjust_flavour = "unbutton"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/fr_jacket/get_ru_names()
	return alist(
		NOMINATIVE = "куртка первичного реагирования",
		GENITIVE = "куртки первичного реагирования",
		DATIVE = "куртке первичного реагирования",
		ACCUSATIVE = "куртку первичного реагирования",
		INSTRUMENTAL = "курткой первичного реагирования",
		PREPOSITIONAL = "куртке первичного реагирования",
	)

/obj/item/clothing/suit/storage/fr_jacket/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

//Suspenders
/obj/item/clothing/suit/suspenders
	name = "suspenders"
	gender = PLURAL
	desc = "Две эластичные ленты, удерживающие брюки. Для детективов из нуарных фильмов. Теперь доступны в любом цвете!"
	icon = 'icons/obj/clothing/belts.dmi'
	icon_state = "suspenders"
	blood_overlay_type = "armor" //it's the less thing that I can put here
	var/paintable = TRUE

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
	)

/obj/item/clothing/suit/suspenders/get_ru_names()
	return alist(
		NOMINATIVE = "подтяжки",
		GENITIVE = "подтяжек",
		DATIVE = "подтяжкам",
		ACCUSATIVE = "подтяжки",
		INSTRUMENTAL = "подтяжками",
		PREPOSITIONAL = "подтяжках",
	)

/obj/item/clothing/suit/suspenders/Initialize(mapload)
	. = ..()
	if(!color && paintable)
		color = "#a30e22"
	update_icon(UPDATE_OVERLAYS)

/obj/item/clothing/suit/suspenders/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/toy/crayon/spraycan))
		var/obj/item/toy/crayon/spraycan/can = I
		if(!paintable)
			to_chat(user, span_warning("Эти подтяжки нельзя покрасить."))
			return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK
		if(can.capped)
			to_chat(user, span_warning("Крышка баллончика с краской закрыта."))
			return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK
		to_chat(user, span_notice("Вы окрашиваете подтяжки."))
		playsound(user.loc, 'sound/effects/spray.ogg', 20, TRUE)
		color = can.colour
		update_icon(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_PROCEED_SUCCESS|ATTACK_CHAIN_NO_AFTERATTACK

	return ..()

/obj/item/clothing/suit/suspenders/update_overlays()
	. = ..()
	if(color)
		var/mutable_appearance/suspenders_overlay = mutable_appearance(icon='icons/obj/clothing/belts.dmi', icon_state = "suspenders_overlay")
		. += suspenders_overlay
		var/mutable_appearance/suspenders_clips = mutable_appearance(icon='icons/obj/clothing/belts.dmi', icon_state = "suspenders_clips", appearance_flags = RESET_COLOR)
		. += suspenders_clips

/obj/item/clothing/suit/suspenders/nodrop

/obj/item/clothing/suit/suspenders/nodrop/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

// Surgeon
/obj/item/clothing/suit/apron/surgical
	name = "surgical apron"
	desc = "Стерильный хирургический фартук синего цвета, предназначенный для ношения хирургами в операционных. \
			Изготовлен из многослойного материала с антисептической пропиткой, оборудован креплениями для хирургических инструментов."
	icon_state = "surgical"
	item_state = "surgical"
	allowed = list(/obj/item/scalpel, /obj/item/surgical_drapes, /obj/item/cautery, /obj/item/hemostat, /obj/item/retractor)

/obj/item/clothing/suit/apron/surgical/get_ru_names()
	return alist(
		NOMINATIVE = "хирургический фартук",
		GENITIVE = "хирургического фартука",
		DATIVE = "хирургическому фартуку",
		ACCUSATIVE = "хирургический фартук",
		INSTRUMENTAL = "хирургическим фартуком",
		PREPOSITIONAL = "хирургическом фартуке",
	)

/obj/item/clothing/suit/hop_jacket
	name = "head of personnel's jacket"
	gender = FEMALE
	desc = "Форменная куртка главы персонала."
	icon_state = "suitjacket_hop_open"
	item_state = "suitjacket_hop_open"
	blood_overlay_type = "coat"
	body_parts_covered = UPPER_TORSO|ARMS
	ignore_suitadjust = FALSE
	adjust_flavour = "unbutton"

/obj/item/clothing/suit/hop_jacket/get_ru_names()
	return alist(
		NOMINATIVE = "куртка главы персонала",
		GENITIVE = "куртки главы персонала",
		DATIVE = "куртке главы персонала",
		ACCUSATIVE = "куртку главы персонала",
		INSTRUMENTAL = "курткой главы персонала",
		PREPOSITIONAL = "куртке главы персонала",
	)

/obj/item/clothing/suit/hop_jacket/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/suit/hop_jacket/female
	icon_state = "suitjacket_hop_fem_open"
	item_state = "suitjacket_hop_fem_open"

//Culinary Artist
/obj/item/clothing/suit/storage/chefbluza
	name = "deluxe chef suit"
	desc = "Дорогая и качественная одежда шеф-повара."
	icon_state = "bluza"
	item_state = "bluza"
	allowed = list(/obj/item/kitchen/utensil,/obj/item/kitchen/knife,/obj/item/kitchen/rollingpin,/obj/item/kitchen/mould,/obj/item/kitchen/sushimat,/obj/item/kitchen/cutter,/obj/item/assembly/mousetrap,/obj/item/reagent_containers/spray/pestspray,/obj/item/reagent_containers/cup/glass/flask,/obj/item/reagent_containers/cup/glass/drinkingglass,/obj/item/reagent_containers/cup/glass/bottle,/obj/item/reagent_containers/cup/soda_cans,/obj/item/reagent_containers/cup/glass/shaker,/obj/item/reagent_containers/food/snacks,/obj/item/reagent_containers/condiment,/obj/item/reagent_containers/cup/beaker,/obj/item/radio)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	armor = list(melee = 5, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 10, fire = 10, acid = 10)

/obj/item/clothing/suit/storage/chefbluza/get_ru_names()
	return alist(
		NOMINATIVE = "китель шеф-повара",
		GENITIVE = "кителя шеф-повара",
		DATIVE = "кителю шеф-повара",
		ACCUSATIVE = "китель шеф-повара",
		INSTRUMENTAL = "кителем шеф-повара",
		PREPOSITIONAL = "кителе шеф-повара",
	)

// Cargotech
/obj/item/clothing/suit/storage/cargotech
	name = "cargo overalls"
	desc = "Прочный рабочий полукомбинезон. Надевается поверх формы, предназначен для тяжёлого физического труда."
	icon_state = "overalls_cargo"
	item_state = "overalls_cargo"
	allowed = list(/obj/item/flashlight, /obj/item/t_scanner, /obj/item/tank/internals/emergency_oxygen, /obj/item/rcd, /obj/item/rpd, /obj/item/storage/fancy/cigarettes, /obj/item/clothing/mask/cigarette, /obj/item/lighter, /obj/item/rcs, /obj/item/stack/packageWrap, /obj/item/stack/wrapping_paper, /obj/item/destTagger, /obj/item/pen, /obj/item/paper, /obj/item/stamp, /obj/item/qm_quest_tablet)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS
	armor = list(melee = 10, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 0, fire = 30, acid = 30)
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/cargotech/get_ru_names()
	return alist(
		NOMINATIVE = "полукомбинезон грузчика",
		GENITIVE = "полукомбинезона грузчика",
		DATIVE = "полукомбинезону грузчика",
		ACCUSATIVE = "полукомбинезон грузчика",
		INSTRUMENTAL = "полукомбинезоном грузчика",
		PREPOSITIONAL = "полукомбинезоне грузчика",
	)
