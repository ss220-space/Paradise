/* First aid storage
 * Contains:
 *		First Aid Kits
 *		Pill Bottles
 *		Dice Pack (in a pill bottle)
 */

/*
 * MARK: First Aid Kits
 */
/obj/item/storage/firstaid
	name = "first-aid kit"
	desc = "Если вы видите это, напишите сообщение об ошибке, что-то пошло не так!"
	gender = FEMALE
	icon = 'icons/obj/storage/boxes.dmi'
	icon_state = "firstaid"
	item_state = "medkit"
	righthand_file = 'icons/mob/inhands/storage_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/storage_lefthand.dmi'
	drop_sound = 'sound/items/handling/drop/plasticbox_drop.ogg'
	pickup_sound =  'sound/items/handling/pickup/plasticbox_pickup.ogg'
	use_sound = 'sound/items/handling/plasticbox_open.ogg'
	throw_range = 8
	req_access = list(ACCESS_MEDICAL, ACCESS_ROBOTICS) //Access and treatment are utilized for medbots.
	var/treatment_brute = /datum/reagent/medicine/salglu_solution
	var/treatment_oxy = /datum/reagent/medicine/salbutamol
	var/treatment_fire = /datum/reagent/medicine/salglu_solution
	var/treatment_tox = /datum/reagent/medicine/charcoal
	var/treatment_virus = /datum/reagent/medicine/spaceacillin
	var/med_bot_skin = null
	var/syndicate_aligned = FALSE

/obj/item/storage/firstaid/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи",
		GENITIVE = "аптечки первой помощи",
		DATIVE = "аптечке первой помощи",
		ACCUSATIVE = "аптечку первой помощи",
		INSTRUMENTAL = "аптечкой первой помощи",
		PREPOSITIONAL = "аптечке первой помощи",
	)

/obj/item/storage/firstaid/fire
	name = "fire first-aid kit"
	desc = "Это аптечка для экстренной первой помощи при серьёзных термических повреждениях."
	icon_state = "ointment"
	item_state = "medkit_burn"
	med_bot_skin = "ointment"

/obj/item/storage/firstaid/fire/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи (Терм.)",
		GENITIVE = "аптечки первой помощи (Терм.)",
		DATIVE = "аптечке первой помощи (Терм.)",
		ACCUSATIVE = "аптечку первой помощи (Терм.)",
		INSTRUMENTAL = "аптечкой первой помощи (Терм.)",
		PREPOSITIONAL = "аптечке первой помощи (Терм.)",
	)

/obj/item/storage/firstaid/fire/Initialize(mapload)
	. = ..()

	icon_state = pick("ointment", "firefirstaid")

/obj/item/storage/firstaid/fire/populate_contents()
	new /obj/item/reagent_containers/applicator/burn(src)
	new /obj/item/reagent_containers/food/pill/patch/silver_sulf/small(src)
	new /obj/item/healthanalyzer(src)
	new /obj/item/reagent_containers/hypospray/autoinjector(src)
	new /obj/item/reagent_containers/food/pill/salicylic(src)

/obj/item/storage/firstaid/fire/empty/populate_contents()
	return

/obj/item/storage/firstaid/regular
	desc = "Это аптечка общего назначения для экстренной первой помощи."

/obj/item/storage/firstaid/regular/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи (Общая)",
		GENITIVE = "аптечки первой помощи (Общая)",
		DATIVE = "аптечке первой помощи (Общая)",
		ACCUSATIVE = "аптечку первой помощи (Общая)",
		INSTRUMENTAL = "аптечкой первой помощи (Общая)",
		PREPOSITIONAL = "аптечке первой помощи (Общая)",
	)

/obj/item/storage/firstaid/regular/populate_contents()
	new /obj/item/reagent_containers/food/pill/patch/styptic(src)
	new /obj/item/reagent_containers/food/pill/patch/styptic(src)
	new /obj/item/reagent_containers/food/pill/salicylic(src)
	new /obj/item/reagent_containers/food/pill/patch/silver_sulf(src)
	new /obj/item/reagent_containers/food/pill/patch/silver_sulf(src)
	new /obj/item/healthanalyzer(src)
	new /obj/item/reagent_containers/hypospray/autoinjector(src)

/obj/item/storage/firstaid/regular/empty/populate_contents()
	return

/obj/item/storage/firstaid/doctor
	desc = "Это аптечка для экстренной первой помощи при повреждениях, улучшенная версия."

/obj/item/storage/firstaid/doctor/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи (Общая+)",
		GENITIVE = "аптечки первой помощи (Общая+)",
		DATIVE = "аптечке первой помощи (Общая+)",
		ACCUSATIVE = "аптечку первой помощи (Общая+)",
		INSTRUMENTAL = "аптечкой первой помощи (Общая+)",
		PREPOSITIONAL = "аптечке первой помощи (Общая+)",
	)

/obj/item/storage/firstaid/doctor/populate_contents()
	new /obj/item/reagent_containers/applicator/brute(src)
	new /obj/item/reagent_containers/applicator/burn(src)
	new /obj/item/reagent_containers/food/pill/patch/styptic(src)
	new /obj/item/reagent_containers/food/pill/patch/silver_sulf(src)
	new /obj/item/reagent_containers/food/pill/salicylic(src)
	new /obj/item/healthanalyzer/advanced(src)
	new /obj/item/reagent_containers/hypospray/autoinjector(src)

/obj/item/storage/firstaid/doctor/empty/populate_contents()
	return

/obj/item/storage/firstaid/toxin
	name = "toxin first aid kit"
	desc = "Это аптечка для экстренной первой помощи при отравлениях."
	icon_state = "antitoxin"
	item_state = "medkit_tox"
	med_bot_skin = "tox"

/obj/item/storage/firstaid/toxin/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи (Отравления)",
		GENITIVE = "аптечки первой помощи (Отравления)",
		DATIVE = "аптечке первой помощи (Отравления)",
		ACCUSATIVE = "аптечку первой помощи (Отравления)",
		INSTRUMENTAL = "аптечкой первой помощи (Отравления)",
		PREPOSITIONAL = "аптечке первой помощи (Отравления)",
	)

/obj/item/storage/firstaid/toxin/Initialize(mapload)
	. = ..()
	icon_state = pick("antitoxin", "antitoxfirstaid")

/obj/item/storage/firstaid/toxin/populate_contents()
	new /obj/item/reagent_containers/syringe/charcoal(src)
	new /obj/item/reagent_containers/syringe/charcoal(src)
	new /obj/item/reagent_containers/syringe/charcoal(src)
	new /obj/item/reagent_containers/food/pill/charcoal(src)
	new /obj/item/reagent_containers/food/pill/charcoal(src)
	new /obj/item/reagent_containers/food/pill/charcoal(src)
	new /obj/item/healthanalyzer(src)

/obj/item/storage/firstaid/toxin/empty/populate_contents()
	return

/obj/item/storage/firstaid/o2
	name = "oxygen deprivation first aid kit"
	desc = "Это аптечка для экстренной первой помощи при удушьях."
	icon_state = "o2"
	item_state = "medkit_oxy"
	med_bot_skin = "o2"

/obj/item/storage/firstaid/o2/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи (Удушье)",
		GENITIVE = "аптечки первой помощи (Удушье)",
		DATIVE = "аптечке первой помощи (Удушье)",
		ACCUSATIVE = "аптечку первой помощи (Удушье)",
		INSTRUMENTAL = "аптечкой первой помощи (Удушье)",
		PREPOSITIONAL = "аптечке первой помощи (Удушье)",
	)

/obj/item/storage/firstaid/o2/populate_contents()
	new /obj/item/reagent_containers/food/pill/salbutamol(src)
	new /obj/item/reagent_containers/food/pill/salbutamol(src)
	new /obj/item/reagent_containers/food/pill/salbutamol(src)
	new /obj/item/reagent_containers/food/pill/salbutamol(src)
	new /obj/item/healthanalyzer(src)

/obj/item/storage/firstaid/o2/empty/populate_contents()
	return

/obj/item/storage/firstaid/brute
	name = "brute trauma treatment kit"
	desc = "Это аптечка для экстренной первой помощи при серьёзных механических повреждениях."
	icon_state = "brute"
	item_state = "medkit_brute"
	med_bot_skin = "brute"

/obj/item/storage/firstaid/brute/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи (Мех.)",
		GENITIVE = "аптечки первой помощи (Мех.)",
		DATIVE = "аптечке первой помощи (Мех.)",
		ACCUSATIVE = "аптечку первой помощи (Мех.)",
		INSTRUMENTAL = "аптечкой первой помощи (Мех.)",
		PREPOSITIONAL = "аптечке первой помощи (Мех.)",
	)

/obj/item/storage/firstaid/brute/Initialize(mapload)
	. = ..()

	icon_state = pick("brute", "brute2")

/obj/item/storage/firstaid/brute/populate_contents()
	new /obj/item/reagent_containers/applicator/brute(src)
	new /obj/item/reagent_containers/food/pill/patch/styptic/small(src)
	new /obj/item/healthanalyzer(src)
	new /obj/item/reagent_containers/hypospray/autoinjector(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/traneksam(src)
	new /obj/item/stack/medical/bruise_pack(src)

/obj/item/storage/firstaid/brute/empty/populate_contents()
	return

/obj/item/storage/firstaid/adv
	name = "advanced first-aid kit"
	desc = "Это аптечка для экстренной первой помощи, продвинутая версия."
	icon_state = "advfirstaid"
	item_state = "medkit_advanced"
	med_bot_skin = "adv"

/obj/item/storage/firstaid/adv/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи (Продвинутая)",
		GENITIVE = "аптечки первой помощи (Продвинутая)",
		DATIVE = "аптечке первой помощи (Продвинутая)",
		ACCUSATIVE = "аптечку первой помощи (Продвинутая)",
		INSTRUMENTAL = "аптечкой первой помощи (Продвинутая)",
		PREPOSITIONAL = "аптечке первой помощи (Продвинутая)",
	)

/obj/item/storage/firstaid/adv/populate_contents()
	new /obj/item/stack/medical/bruise_pack(src)
	new /obj/item/stack/medical/bruise_pack/advanced(src)
	new /obj/item/stack/medical/bruise_pack/advanced(src)
	new /obj/item/stack/medical/ointment/advanced(src)
	new /obj/item/stack/medical/ointment/advanced(src)
	new /obj/item/reagent_containers/hypospray/autoinjector(src)
	new /obj/item/healthanalyzer(src)

/obj/item/storage/firstaid/adv/empty/populate_contents()
	return

/obj/item/storage/firstaid/premium
	name = "premium first-aid kit"
	desc = "Это аптечка для экстренной первой помощи, премиальная версия."
	icon_state = "advfirstaid"
	item_state = "medkit_advanced"
	med_bot_skin = "adv"

/obj/item/storage/firstaid/premium/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи (Премиум)",
		GENITIVE = "аптечки первой помощи (Премиум)",
		DATIVE = "аптечке первой помощи (Премиум)",
		ACCUSATIVE = "аптечку первой помощи (Премиум)",
		INSTRUMENTAL = "аптечкой первой помощи (Премиум)",
		PREPOSITIONAL = "аптечке первой помощи (Премиум)",
	)

/obj/item/storage/firstaid/premium/populate_contents()
	new /obj/item/stack/medical/bruise_pack/extended(src)
	new /obj/item/stack/medical/bruise_pack/extended(src)
	new /obj/item/stack/medical/ointment/extended(src)
	new /obj/item/stack/medical/ointment/extended(src)
	new /obj/item/stack/medical/suture/advanced(src)
	new /obj/item/stack/medical/suture/advanced(src)
	new /obj/item/stack/medical/splint(src)

/obj/item/storage/firstaid/premium/empty/populate_contents()
	return

/obj/item/storage/firstaid/paramed
	name = "paramed first-aid kit"
	desc = "Это аптечка для экстренной первой помощи при, специализированная версия для Парамедика."
	icon_state = "firstaid_paramed"
	item_state = "medkit_paramed"
	med_bot_skin = "paramed"

/obj/item/storage/firstaid/paramed/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи (Парамедик)",
		GENITIVE = "аптечки первой помощи (Парамедик)",
		DATIVE = "аптечке первой помощи (Парамедик)",
		ACCUSATIVE = "аптечку первой помощи (Парамедик)",
		INSTRUMENTAL = "аптечкой первой помощи (Парамедик)",
		PREPOSITIONAL = "аптечке первой помощи (Парамедик)",
	)

/obj/item/storage/firstaid/paramed/populate_contents()
	new /obj/item/reagent_containers/hypospray/autoinjector(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/salbutamol(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/charcoal(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/traneksam(src)
	new /obj/item/stack/medical/bruise_pack/synthflesh_kit(src)
	new /obj/item/stack/medical/bruise_pack/synthflesh_kit(src)
	new /obj/item/stack/medical/suture/advanced(src)

/obj/item/storage/firstaid/paramed/empty/populate_contents()
	return

/obj/item/storage/firstaid/machine
	name = "machine repair kit"
	desc = "Это набор для полевого ремонта синтетических форм жизни при повреждениях."
	gender = MALE
	icon_state = "machinefirstaid"
	item_state = "medkit_mechanical"
	med_bot_skin = "machine"

/obj/item/storage/firstaid/machine/get_ru_names()
	return alist(
		NOMINATIVE = "ремонтный набор (Синт.)",
		GENITIVE = "ремонтного набора (Синт.)",
		DATIVE = "ремонтному набору (Синт.)",
		ACCUSATIVE = "ремонтный набор (Синт.)",
		INSTRUMENTAL = "ремонтным набором (Синт.)",
		PREPOSITIONAL = "ремонтном наборе (Синт.)",
	)

/obj/item/storage/firstaid/machine/populate_contents()
	new /obj/item/weldingtool(src)
	new /obj/item/stack/cable_coil(src)
	new /obj/item/stack/cable_coil(src)
	new /obj/item/stack/cable_coil(src)
	new /obj/item/robotanalyzer(src)

/obj/item/storage/firstaid/machine/empty/populate_contents()
	return

/obj/item/storage/firstaid/tactical
	name = "NT first-aid kit"
	desc = "Тактическая аптечка, содержащая в себе всё самое необходимое для лечения в пылу боя."
	icon_state = "NTfirstaid"
	item_state = "medkit_ert"
	max_w_class = WEIGHT_CLASS_NORMAL
	treatment_oxy = /datum/reagent/medicine/perfluorodecalin
	treatment_brute = /datum/reagent/medicine/bicaridine
	treatment_fire = /datum/reagent/medicine/kelotane
	req_access = list(ACCESS_SYNDICATE)
	med_bot_skin = "bezerk"

/obj/item/storage/firstaid/tactical/get_ru_names()
	return alist(
		NOMINATIVE = "тактическая аптечка НТ",
		GENITIVE = "тактической аптечки НТ",
		DATIVE = "тактической аптечке НТ",
		ACCUSATIVE = "тактическую аптечку НТ",
		INSTRUMENTAL = "тактической аптечкой НТ",
		PREPOSITIONAL = "тактической аптечке НТ",
	)

/obj/item/storage/firstaid/tactical/sst
	desc = "Тактическая аптечка, содержащая в себе всё самое необходимое для лечения в пылу боя. Узкоспециализированная версия для бойцов элитных сил."
	syndicate_aligned = TRUE

/obj/item/storage/firstaid/tactical/sst/get_ru_names()
	return alist(
		NOMINATIVE = "продвинутая тактическая аптечка",
		GENITIVE = "продвинутой тактической аптечки",
		DATIVE = "продвинутой тактической аптечке",
		ACCUSATIVE = "продвинутую тактическую аптечку",
		INSTRUMENTAL = "продвинутой тактической аптечкой",
		PREPOSITIONAL = "продвинутой тактической аптечке",
	)

/obj/item/storage/firstaid/tactical/populate_contents()
	new /obj/item/defibrillator/compact/loaded(src)
	new /obj/item/reagent_containers/applicator/dual/syndi(src) // Because you ain't got no time to look at what damage dey taking yo
	new /obj/item/reagent_containers/hypospray/combat(src)
	new /obj/item/clothing/glasses/hud/health/night(src)
	new /obj/item/stack/medical/bruise_pack/military(src)
	new /obj/item/stack/medical/bruise_pack/military(src)

/obj/item/storage/firstaid/tactical/empty/populate_contents()
	return

/obj/item/storage/firstaid/ertm
	name = "NT ert-aid kit"
	desc = "Тактическая аптечка, содержащая в себе всё самое необходимое для лечения в пылу боя. Продвинутая версия."
	icon_state = "NTeraid"
	item_state = "medkit_ert2"
	max_w_class = WEIGHT_CLASS_NORMAL
	treatment_oxy = /datum/reagent/medicine/perfluorodecalin
	treatment_brute = /datum/reagent/medicine/bicaridine
	treatment_fire = /datum/reagent/medicine/kelotane
	med_bot_skin = "bezerk"

/obj/item/storage/firstaid/ertm/get_ru_names()
	return alist(
		NOMINATIVE = "продвинутая тактическая аптечка НТ",
		GENITIVE = "продвинутой тактической аптечки НТ",
		DATIVE = "продвинутой тактической аптечке НТ",
		ACCUSATIVE = "продвинутую тактическую аптечку НТ",
		INSTRUMENTAL = "продвинутой тактической аптечкой НТ",
		PREPOSITIONAL = "продвинутой тактической аптечке НТ",
	)

/obj/item/storage/firstaid/ertm/populate_contents()
	new /obj/item/reagent_containers/hypospray/ertm/hydrocodone(src)
	new /obj/item/reagent_containers/hypospray/ertm/perfluorodecalin(src)
	new /obj/item/reagent_containers/hypospray/ertm/pentic_acid(src)
	new /obj/item/reagent_containers/hypospray/ertm/epinephrine(src)
	new	/obj/item/reagent_containers/hypospray/ertm/mannitol(src)
	new /obj/item/reagent_containers/hypospray/ertm/oculine(src)
	new /obj/item/reagent_containers/hypospray/ertm/omnisal(src)
	new /obj/item/stack/medical/bruise_pack/military(src)
	new /obj/item/stack/medical/bruise_pack/military(src)

/obj/item/storage/firstaid/syndie
	name = "first-aid tacticool kit"
	desc = "Тактическая аптечка, содержащая в себе всё самое необходимое для лечения в пылу боя. Узкоспециализированная версия."
	icon_state = "bezerk"
	item_state = "medkit_bezerk"
	max_w_class = WEIGHT_CLASS_NORMAL
	treatment_oxy = /datum/reagent/medicine/perfluorodecalin
	treatment_brute = /datum/reagent/medicine/bicaridine
	treatment_fire = /datum/reagent/medicine/kelotane
	req_access = list(ACCESS_SYNDICATE)
	med_bot_skin = "bezerk"
	syndicate_aligned = TRUE

/obj/item/storage/firstaid/syndie/get_ru_names()
	return alist(
		NOMINATIVE = "тактическая аптечка",
		GENITIVE = "тактической аптечки",
		DATIVE = "тактической аптечке",
		ACCUSATIVE = "тактическую аптечку",
		INSTRUMENTAL = "тактической аптечкой",
		PREPOSITIONAL = "тактической аптечке",
	)

/obj/item/storage/firstaid/syndie/populate_contents()
	new /obj/item/reagent_containers/hypospray/combat(src)
	new /obj/item/healthanalyzer/advanced(src)
	new /obj/item/reagent_containers/applicator/dual/syndi(src)
	new /obj/item/clothing/glasses/hud/health/night(src)
	new /obj/item/stack/medical/bruise_pack/military(src)
	new /obj/item/stack/medical/bruise_pack/military(src)

/obj/item/storage/firstaid/syndie/empty/populate_contents()
	return

/obj/item/storage/firstaid/surgery
	name = "field surgery kit"
	desc = "Тактическая версия спортивной сумки с медицинскими опознавательными знаками. Содержит в себе набор инструментов для полевой хирургии."
	gender = MALE
	icon = 'icons/obj/storage.dmi'
	icon_state = "duffel-med"
	lefthand_file = 'icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/clothing_righthand.dmi'
	pickup_sound = 'sound/items/handling/pickup/backpack_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/backpack_drop.ogg'
	max_w_class = WEIGHT_CLASS_BULKY
	max_combined_w_class = 21
	storage_slots = 10
	can_hold = list(/obj/item/roller,/obj/item/bonesetter,/obj/item/bonegel, /obj/item/scalpel, /obj/item/hemostat,
		/obj/item/cautery, /obj/item/retractor, /obj/item/FixOVein, /obj/item/surgicaldrill, /obj/item/circular_saw)

/obj/item/storage/firstaid/surgery/get_ru_names()
	return alist(
		NOMINATIVE = "набор полевой хирургии",
		GENITIVE = "набора полевой хирургии",
		DATIVE = "набору полевой хирургии",
		ACCUSATIVE = "набор полевой хирургии",
		INSTRUMENTAL = "набором полевой хирургии",
		PREPOSITIONAL = "наборе полевой хирургии",
	)

/obj/item/storage/firstaid/surgery/populate_contents()
	new /obj/item/roller(src)
	new /obj/item/bonesetter(src)
	new /obj/item/bonegel(src)
	new /obj/item/scalpel(src)
	new /obj/item/hemostat(src)
	new /obj/item/cautery(src)
	new /obj/item/retractor(src)
	new /obj/item/FixOVein(src)
	new /obj/item/surgicaldrill(src)
	new /obj/item/circular_saw(src)

/obj/item/storage/firstaid/crew
	name = "crewmember first aid kit"
	desc = "Небольшого размера подсумок, содержащий в себе минимальный набор медикаментов для экстренных ситуаций. Выдаётся сотрудникам \"Нанотрейзен\" в обязательным порядке."
	icon_state = "blue_medpack"
	item_state = "blue_medpack"
	w_class = WEIGHT_CLASS_SMALL
	can_hold = list(
		/obj/item/reagent_containers/hypospray/autoinjector,
		/obj/item/reagent_containers/food/pill,
		/obj/item/stack/medical/bruise_pack,
		/obj/item/stack/medical/ointment,
		/obj/item/stack/medical/suture,
		/obj/item/tourniquet,
	)
	storage_slots = 9

/obj/item/storage/firstaid/crew/get_ru_names()
	return alist(
		NOMINATIVE = "экстренная аптечка",
		GENITIVE = "экстренной аптечки",
		DATIVE = "экстренной аптечке",
		ACCUSATIVE = "экстренную аптечку",
		INSTRUMENTAL = "экстренной аптечкой",
		PREPOSITIONAL = "экстренной аптечке",
	)

/obj/item/storage/firstaid/crew/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/item_skins, item_path = /obj/item/storage/firstaid/crew, key = COMSIG_CLICK_ALT_SECONDARY)

/obj/item/storage/firstaid/crew/full

/obj/item/storage/firstaid/crew/full/populate_contents()
	new /obj/item/reagent_containers/hypospray/autoinjector(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/salbutamol(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/charcoal(src)
	new /obj/item/reagent_containers/food/pill/patch/styptic(src)
	new	/obj/item/reagent_containers/food/pill/patch/silver_sulf(src)
	new /obj/item/stack/medical/bruise_pack(src)
	new /obj/item/stack/medical/ointment(src)

/obj/item/storage/firstaid/crew/nucleation
	name = "nucleation first aid kit"
	desc = "Небольшого размера подсумок, содержащий в себе минимальный набор медикаментов для экстренных ситуаций. Специализированная версия для сотрудников НТ, подвергшихся «синдрому суперматериальной дисплазии»."

/obj/item/storage/firstaid/crew/nucleation/get_ru_names()
	return alist(
		NOMINATIVE = "экстренная аптечка (Нуклеация)",
		GENITIVE = "экстренной аптечки (Нуклеация)",
		DATIVE = "экстренной аптечке (Нуклеация)",
		ACCUSATIVE = "экстренную аптечку (Нуклеация)",
		INSTRUMENTAL = "экстренной аптечкой (Нуклеация)",
		PREPOSITIONAL = "экстренной аптечке (Нуклеация)",
	)

/obj/item/storage/firstaid/crew/nucleation/populate_contents()
	new /obj/item/reagent_containers/hypospray/autoinjector/radium(src)
	new /obj/item/reagent_containers/hypospray/autoinjector(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/charcoal(src)
	new /obj/item/reagent_containers/food/pill/patch/styptic(src)
	new	/obj/item/reagent_containers/food/pill/patch/silver_sulf(src)
	new /obj/item/stack/medical/bruise_pack(src)
	new /obj/item/stack/medical/ointment(src)

/obj/item/storage/firstaid/crew/unathi
	name = "unathi first aid kit"
	desc = "Небольшого размера подсумок, содержащий в себе минимальный набор медикаментов для экстренных ситуаций. Специализированная версия для сотрудников НТ, чья кожа слишком толстая для использования патчей."

/obj/item/storage/firstaid/crew/unathi/get_ru_names()
	return alist(
		NOMINATIVE = "экстренная аптечка (Унати)",
		GENITIVE = "экстренной аптечки (Унати)",
		DATIVE = "экстренной аптечке (Унати)",
		ACCUSATIVE = "экстренную аптечку (Унати)",
		INSTRUMENTAL = "экстренной аптечкой (Унати)",
		PREPOSITIONAL = "экстренной аптечке (Унати)"
	)

/obj/item/storage/firstaid/crew/unathi/populate_contents()
	new /obj/item/reagent_containers/hypospray/autoinjector(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/salbutamol(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/charcoal(src)
	new /obj/item/reagent_containers/food/pill/bicaridine(src)
	new	/obj/item/reagent_containers/food/pill/kelotane(src)
	new /obj/item/stack/medical/bruise_pack(src)
	new /obj/item/stack/medical/ointment(src)

/obj/item/storage/firstaid/doctor/mining_medic
	name = "mining first-aid kit"
	desc = "Это аптечка для экстренной первой помощи, используемая шахтёрским врачом."
	icon_state = "mining_medic_firstaid"
	item_state = "medkit_mining"

/obj/item/storage/firstaid/doctor/mining_medic/get_ru_names()
	return alist(
		NOMINATIVE = "аптечка первой помощи (Шахтёрский Врач)",
		GENITIVE = "аптечки первой помощи (Шахтёрский Врач)",
		DATIVE = "аптечке первой помощи (Шахтёрский Врач)",
		ACCUSATIVE = "аптечку первой помощи (Шахтёрский Врач)",
		INSTRUMENTAL = "аптечкой первой помощи (Шахтёрский Врач)",
		PREPOSITIONAL = "аптечке первой помощи (Шахтёрский Врач)",
	)

/*
 * MARK: Pill Bottles
 */

/obj/item/storage/pill_bottle
	name = "pill bottle"
	desc = "Герметичный стеклянный флакон, предназначенный для хранения таблеток."
	gender = MALE
	icon_state = "pill_canister"
	icon = 'icons/obj/chemical.dmi'
	item_state = "pill_canister"
	belt_icon = "pill_bottle"
	w_class = WEIGHT_CLASS_SMALL
	can_hold = list(/obj/item/reagent_containers/food/pill)
	cant_hold = list(/obj/item/reagent_containers/food/pill/patch)
	allow_quick_gather = TRUE
	use_to_pickup = TRUE
	storage_slots = 50
	max_combined_w_class = 50
	display_contents_with_number = TRUE
	use_sound = SFX_PILLBOTTLE
	pickup_sound = 'sound/items/handling/pickup/pillbottle_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/pillbottle_drop.ogg'
	interaction_flags_mouse_drop = NEED_HANDS
	var/base_name = ""
	var/label_text = ""
	var/applying_meds = FALSE //To Prevent spam clicking and generating runtimes from apply a deleting pill multiple times.
	/// Whether to render a coloured wrapper overlay on the icon.
	var/allow_wrap = TRUE
	/// The color of the wrapper overlay.
	var/wrapper_color = null
	/// The icon state of the wrapper overlay.
	var/wrapper_state = "pill_bottle_wrap"

/obj/item/storage/pill_bottle/get_ru_names()
	return alist(
		NOMINATIVE = "пузырёк для таблеток",
		GENITIVE = "пузырька для таблеток",
		DATIVE = "пузырьку для таблеток",
		ACCUSATIVE = "пузырёк для таблеток",
		INSTRUMENTAL = "пузырьком для таблеток",
		PREPOSITIONAL = "пузырьке для таблеток",
	)

/obj/item/storage/pill_bottle/Initialize(mapload)
	. = ..()
	base_name = name
	if(allow_wrap)
		apply_wrap()

/obj/item/storage/pill_bottle/proc/apply_wrap()
	update_icon(UPDATE_OVERLAYS)

/obj/item/storage/pill_bottle/update_overlays()
	. = ..()
	if(!wrapper_color)
		return
	var/mutable_appearance/wrap = mutable_appearance(icon, wrapper_state)
	wrap.color = wrapper_color
	. += wrap

/obj/item/storage/pill_bottle/defile()
	name = /obj/item/storage/pill_bottle::name
	desc = /obj/item/storage/pill_bottle::desc
	icon_state = /obj/item/storage/pill_bottle::icon_state
	update_appearance(UPDATE_NAME|UPDATE_DESC|UPDATE_ICON_STATE)

/obj/item/storage/pill_bottle/attack(mob/living/carbon/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!iscarbon(target) || !length(contents))
		return ..()

	. = ATTACK_CHAIN_PROCEED

	// we pick random pill/patch and try to feed it
	var/obj/item/reagent_containers/food/pill/pill = locate() in contents
	if(pill)
		return pill.attack(target, user, params, def_zone, skip_attack_anim)

/obj/item/storage/pill_bottle/ert
	wrapper_color = COLOR_MAROON

/obj/item/storage/pill_bottle/ert/populate_contents()
	new /obj/item/reagent_containers/food/pill/salicylic(src)
	new /obj/item/reagent_containers/food/pill/salicylic(src)
	new /obj/item/reagent_containers/food/pill/salicylic(src)
	new /obj/item/reagent_containers/food/pill/charcoal(src)
	new /obj/item/reagent_containers/food/pill/charcoal(src)
	new /obj/item/reagent_containers/food/pill/charcoal(src)

/obj/item/storage/pill_bottle/filled/populate_contents()
	for(var/i in 1 to 5)
		new /obj/item/reagent_containers/food/pill/mannitol(src)
	for(var/i in 1 to 5)
		new /obj/item/reagent_containers/food/pill/salbutamol(src)
	for(var/i in 1 to 3)
		new /obj/item/reagent_containers/food/pill/charcoal(src)

/obj/item/storage/pill_bottle/proc/get_use_start_message(mob/user)
	return user.visible_message(span_danger("[user] открыва[PLUR_ET_YUT(user)] крышку [declent_ru(GENITIVE)] и начина[PLUR_ET_YUT(user)] глотать содержимое!"))

/obj/item/storage/pill_bottle/proc/get_use_end_message(mob/user)
	return user.visible_message(span_danger("[user] проглатыва[PLUR_ET_YUT(user)] всё содержимое [declent_ru(GENITIVE)] за раз!"))

/obj/item/storage/pill_bottle/on_mouse_drop_dragged(atom/source, atom/over_object, mob/user)
	if(!iscarbon(user) || src != user.get_active_hand() || over_object != user)
		return ..()

	if(!length(contents))
		balloon_alert(user, "пусто!")
		return

	get_use_start_message(user)
	INVOKE_ASYNC(src, PROC_REF(use_pills), over_object, user)
	return COMPONENT_CANCEL_MOUSEDROP_ONTO

/obj/item/storage/pill_bottle/proc/use_pills(atom/over_object, mob/user)
	for(var/obj/item/reagent_containers/food/pill/pill in src)
		if(!do_after(user, 2 SECONDS, user, NONE) || src != user.get_active_hand())
			return
		pill.attack(user, user)

	get_use_end_message(user)

/obj/item/storage/pill_bottle/attackby(obj/item/I, mob/user, params)
	if(is_pen(I) || istype(I, /obj/item/flashlight/pen))
		rename_interactive(user, I)
		return ATTACK_CHAIN_PROCEED_SUCCESS
	return ..()

/obj/item/storage/pill_bottle/patch_pack
	name = "patch pack"
	desc = "Небольшой коробок, предназначенный для хранения медицинских пластырей."
	icon_state = "patch_pack"
	item_state = "patch_pack"
	belt_icon = "patch_pack"
	pickup_sound = 'sound/items/handling/pickup/generic_pickup1.ogg'
	drop_sound = 'sound/items/handling/drop/generic_drop1.ogg'
	use_sound = SFX_PATCHPACK
	can_hold = list(/obj/item/reagent_containers/food/pill/patch)
	cant_hold = list()
	wrapper_state = "patch_pack_wrap"

/obj/item/storage/pill_bottle/patch_pack/get_ru_names()
	return alist(
		NOMINATIVE = "коробок для пластырей",
		GENITIVE = "коробка для пластырей",
		DATIVE = "коробку для пластырей",
		ACCUSATIVE = "коробок для пластырей",
		INSTRUMENTAL = "коробком для пластырей",
		PREPOSITIONAL = "коробке для пластырей",
	)

/obj/item/storage/pill_bottle/patch_pack/filled/populate_contents()
	for(var/i in 1 to 10)
		new /obj/item/reagent_containers/food/pill/patch/silver_sulf(src)

	for(var/i in 1 to 10)
		new /obj/item/reagent_containers/food/pill/patch/styptic(src)

/obj/item/storage/pill_bottle/patch_pack/get_use_start_message(mob/user)
	return user.visible_message(span_danger("[user] откиды[PLUR_ET_YUT(user)] крышку [declent_ru(GENITIVE)] и начина[PLUR_ET_YUT(user)] стремительно клеить пластыри оттуда на свою кожу!"))

/obj/item/storage/pill_bottle/patch_pack/get_use_end_message(mob/user)
	return user.visible_message(span_danger("[user] обклеива[PLUR_ET_YUT(user)] себя всеми пластырями, которые были в [declent_ru(PREPOSITIONAL)]!"))

/obj/item/storage/pill_bottle/bluespace
	name = "advanced drug storage"
	desc = "Технологичное устройство на основе блюспейс-технологий, предназначенное для хранения пластырей и таблеток."
	gender = NEUTER
	storage_slots = 100
	max_combined_w_class = 100
	can_hold = list(/obj/item/reagent_containers/food/pill)
	cant_hold = list()
	icon_state = "adv_drug_storage"
	item_state = "adv_drug_storage"
	belt_icon = null
	allow_wrap = FALSE
	origin_tech = "materials=2;bluespace=1;biotech=1;plasmatech=1"

/obj/item/storage/pill_bottle/bluespace/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс-хранилище для лекарств",
		GENITIVE = "блюспейс-хранилищя для лекарств",
		DATIVE = "блюспейс-хранилищу для лекарств",
		ACCUSATIVE = "блюспейс-хранилище для лекарств",
		INSTRUMENTAL = "блюспейс-хранилищем для лекарств",
		PREPOSITIONAL = "блюспейс-хранилище для лекарств",
	)

/obj/item/storage/pill_bottle/charcoal
	name = "Pill bottle (Charcoal)"
	desc = "Герметичный стеклянный флакон, предназначенный для хранения таблеток. Заполнен таблетками с активированным углём."
	wrapper_color = COLOR_GREEN

/obj/item/storage/pill_bottle/charcoal/get_ru_names()
	return alist(
		NOMINATIVE = "пузырёк для таблеток (Активированный уголь)",
		GENITIVE = "пузырька для таблеток (Активированный уголь)",
		DATIVE = "пузырьку для таблеток (Активированный уголь)",
		ACCUSATIVE = "пузырёк для таблеток (Активированный уголь)",
		INSTRUMENTAL = "пузырьком для таблеток (Активированный уголь)",
		PREPOSITIONAL = "пузырьке для таблеток (Активированный уголь)",
	)

/obj/item/storage/pill_bottle/charcoal/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/reagent_containers/food/pill/charcoal(src)

/obj/item/storage/pill_bottle/painkillers
	name = "Pill Bottle (Salicylic Acid)"
	desc = "Герметичный стеклянный флакон, предназначенный для хранения таблеток. Заполнен таблетками с салициловой кислотой."
	wrapper_color = COLOR_RED

/obj/item/storage/pill_bottle/painkillers/get_ru_names()
	return alist(
		NOMINATIVE = "пузырёк для таблеток (Салициловая кислота)",
		GENITIVE = "пузырька для таблеток (Салициловая кислота)",
		DATIVE = "пузырьку для таблеток (Салициловая кислота)",
		ACCUSATIVE = "пузырёк для таблеток (Салициловая кислота)",
		INSTRUMENTAL = "пузырьком для таблеток (Салициловая кислота)",
		PREPOSITIONAL = "пузырьке для таблеток (Салициловая кислота)",
	)

/obj/item/storage/pill_bottle/painkillers/populate_contents()
	for(var/I in 1 to 8)
		new /obj/item/reagent_containers/food/pill/salicylic(src)

/obj/item/storage/pill_bottle/fakedeath
	allow_wrap = FALSE

/obj/item/storage/pill_bottle/fakedeath/populate_contents()
	for(var/I in 1 to 3)
		new /obj/item/reagent_containers/food/pill/fakedeath(src)
