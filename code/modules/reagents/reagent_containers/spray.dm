/obj/item/reagent_containers/spray
	name = "spray bottle"
	desc = "Бутылка с распылителем, с отвинчивающейся крышкой. Пшик-пшик."
	gender = MALE
	icon = 'icons/obj/janitor.dmi'
	icon_state = "cleaner"
	item_state = "cleaner"
	belt_icon = "cleaner"
	item_flags = NOBLUDGEON
	container_type = OPENCONTAINER | NO_SPLASH
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL
	throw_speed = 3
	/// Flag for clean setup (if TRUE - use range 1, FALSE - use maxrange)
	var/close_clean_mode = FALSE
	/// max spray distance mod
	var/spray_maxrange_mod = 1
	volume = 250
	has_variable_transfer_amount = FALSE
	var/delay = CLICK_CD_RANGE * 2
	var/spray_maxrange = 3 //what the sprayer will set spray_currentrange to in the attack_self.
	var/spray_currentrange = 3 //the range of tiles the sprayer will reach when in fixed mode.
	var/spray_sound = 'sound/effects/spray2.ogg'

/obj/item/reagent_containers/spray/get_ru_names()
	return alist(
		NOMINATIVE = "распылитель",
		GENITIVE = "распылителя",
		DATIVE = "распылителю",
		ACCUSATIVE = "распылитель",
		INSTRUMENTAL = "распылителем",
		PREPOSITIONAL = "распылителе",
	)

/obj/item/reagent_containers/spray/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/reagents_item_heatable)

/obj/item/reagent_containers/spray/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(isstorage(target) || istable(target) || istype(target, /obj/structure/rack) || iscloset(target) \
	|| is_reagent_container(target) || istype(target, /obj/structure/sink) || istype(target, /obj/structure/janitorialcart) || istype(target, /obj/machinery/hydroponics))
		return

	if(is_reagent_dispenser(target) && get_dist(src, target) <= 1) //this block copypasted from reagent_containers/glass, for lack of a better solution
		if(!target.reagents.total_volume && target.reagents)
			balloon_alert(user, "пусто!")
			return

		if(reagents.total_volume >= reagents.maximum_volume)
			balloon_alert(user, "нет места!")
			return

		var/trans = target.reagents.trans_to(src, 50) //This is a static amount, otherwise, it'll take forever to fill.
		to_chat(user, span_notice("Вы заполняете [declent_ru(ACCUSATIVE)] [trans] единиц[DECL_YEJ_AMI_AMI(trans)] содержимого [target.declent_ru(GENITIVE)]."))
		return

	if(reagents.total_volume < amount_per_transfer_from_this)
		balloon_alert(user, "пусто!")
		return

	var/contents_log = reagents.reagent_list.Join(", ")
	INVOKE_ASYNC(src, PROC_REF(spray), user, target)

	playsound(loc, spray_sound, 50, TRUE, -6)
	user.changeNext_move(delay)
	user.newtonian_move(get_dir(target, user))

	var/attack_log_type = ATKLOG_ALMOSTALL

	if(reagents.chem_temp > 300 || reagents.chem_temp < 280)	//harmful temperature
		attack_log_type = ATKLOG_MOST

	if(length(reagents.reagent_list) == 1 && reagents.has_reagent(/datum/reagent/space_cleaner)) // Only create space cleaner logs if it's burning people from being too hot or cold
		if(attack_log_type == ATKLOG_ALMOSTALL)
			return

	//commonly used for griefing or just very annoying and dangerous
	if(reagents.has_reagent(/datum/reagent/acid) || reagents.has_reagent(/datum/reagent/acid/facid) || reagents.has_reagent(/datum/reagent/lube))
		attack_log_type = ATKLOG_FEW

	add_attack_logs(user, target, "Used a spray bottle. Contents: [contents_log] - Temperature: [reagents.chem_temp]K", attack_log_type)
	return

/obj/item/reagent_containers/spray/proc/spray(mob/user, atom/target)
	var/obj/effect/decal/chempuff/puff_decal = new /obj/effect/decal/chempuff(get_turf(src))
	puff_decal.create_reagents(amount_per_transfer_from_this)
	CALCULATE_SKILL_MOD(user, CLEANING_DISTANCE, cleaning_skill_mod)
	var/spray_currentrange = close_clean_mode ? 1 : max(1, round(spray_maxrange_mod * cleaning_skill_mod, 1))
	reagents.trans_to(puff_decal, amount_per_transfer_from_this, 1/spray_currentrange)
	puff_decal.color = mix_color_from_reagents(puff_decal.reagents.reagent_list)
	var/turf/target_turf = get_turf(target)
	for(var/i in 1 to spray_currentrange)
		var/turf/current_turf = get_turf(puff_decal)
		if(current_turf != target_turf && !step_towards(puff_decal, target_turf))
			if(get_dist(current_turf, target_turf) == 1 && target_turf.density && current_turf.Adjacent(target_turf))
				puff_decal.reagents.reaction(target_turf)
				for(var/atom/content_atom as anything in target_turf)
					puff_decal.reagents.reaction(content_atom)
			break
		current_turf = get_turf(puff_decal)
		puff_decal.reagents.reaction(current_turf)
		for(var/atom/atom_on_turf as anything in current_turf)
			puff_decal.reagents.reaction(atom_on_turf)
		sleep(3)
	qdel(puff_decal)

/obj/item/reagent_containers/spray/attack_self(mob/user)
	amount_per_transfer_from_this = (amount_per_transfer_from_this == 10 ? 5 : 10)
	close_clean_mode = !close_clean_mode
	user.balloon_alert(user, "насадка на [amount_per_transfer_from_this] ед")

/obj/item/reagent_containers/spray/examine(mob/user)
	. = ..()
	if(get_dist(user, src) && user == loc)
		. += span_notice("Внутри остал[DECL_A_O_O(reagents.total_volume)]сь примерно [round(reagents.total_volume)] единиц[DECL_A_Y_0(reagents.total_volume)] вещества.")

//space cleaner
/obj/item/reagent_containers/spray/cleaner
	name = "space cleaner"
	desc = "Распылитель, заполненный непенящимся средством для очистки поверхностей. Произведено компанией \"BLAM!\"."
	list_reagents = list(/datum/reagent/space_cleaner = 250)
	amount_per_transfer_from_this = 10

/obj/item/reagent_containers/spray/cleaner/get_ru_names()
	return alist(
		NOMINATIVE = "распылитель",
		GENITIVE = "распылителя",
		DATIVE = "распылителю",
		ACCUSATIVE = "распылитель",
		INSTRUMENTAL = "распылителем",
		PREPOSITIONAL = "распылителе",
	)

/obj/item/reagent_containers/spray/cleaner/brig
	name = "brig cleaner"
	desc = "Распылитель, заполненный непенящимся средством для очистки поверхностей. Идеально подойдёт для уборки брига после очередного допроса клоуна."
	icon_state = "cleaner_brig"
	item_state = "cleaner_brig"

/obj/item/reagent_containers/spray/cleaner/brig/get_ru_names()
	return alist(
		NOMINATIVE = "распылитель СБ",
		GENITIVE = "распылителя СБ",
		DATIVE = "распылителю СБ",
		ACCUSATIVE = "распылитель СБ",
		INSTRUMENTAL = "распылителем СБ",
		PREPOSITIONAL = "распылителе СБ",
	)

/obj/item/reagent_containers/spray/cleaner/brig/empty
	list_reagents = list()

/obj/item/reagent_containers/spray/cleaner/chemical
	name = "chemical cleaner"
	desc = "Нет ничего безопаснее, чем смывать пролитый калий водой."
	icon_state = "cleaner_chemical"
	item_state = "cleaner_medchem"

/obj/item/reagent_containers/spray/cleaner/chemical/get_ru_names()
	return alist(
		NOMINATIVE = "химический распылитель",
		GENITIVE = "химическего распылителя",
		DATIVE = "химическому распылителю",
		ACCUSATIVE = "химический распылитель",
		INSTRUMENTAL = "химическим распылителем",
		PREPOSITIONAL = "химическом распылителе",
	)

/obj/item/reagent_containers/spray/cleaner/chemical/empty
	list_reagents = list()

/obj/item/reagent_containers/spray/cleaner/janitor
	name = "janitorial cleaner"
	desc = "Распылитель, заполненный непенящимся средством для очистки поверхностей. Стильный дизайн, специально для самого продуктивного работника станции!"
	icon_state = "cleaner_janitor"
	item_state = "cleaner_jan"
	spray_maxrange_mod = 1.5

/obj/item/reagent_containers/spray/cleaner/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "распылитель уборщика",
		GENITIVE = "распылителя уборщика",
		DATIVE = "распылителю уборщика",
		ACCUSATIVE = "распылитель уборщика",
		INSTRUMENTAL = "распылителем уборщика",
		PREPOSITIONAL = "распылителе уборщика",
	)

/obj/item/reagent_containers/spray/cleaner/janitor/empty
	list_reagents = list()

/obj/item/reagent_containers/spray/cleaner/medical
	name = "medical cleaner"
	desc = "Распылитель, заполненный непенящимся средством для очистки поверхностей. Дезинфицирующее средство для рук, пола и халата Главного Врача."
	icon_state = "cleaner_medical"
	item_state = "cleaner_med"

/obj/item/reagent_containers/spray/cleaner/medical/get_ru_names()
	return alist(
		NOMINATIVE = "медицинский распылитель",
		GENITIVE = "медицинского распылителя",
		DATIVE = "медицинскому распылителю",
		ACCUSATIVE = "медицинский распылитель",
		INSTRUMENTAL = "медицинским распылителем",
		PREPOSITIONAL = "медицинском распылителе",
	)

/obj/item/reagent_containers/spray/cleaner/medical/empty
	list_reagents = list()

/obj/item/reagent_containers/spray/cleaner/tactical
	name = "Tactical cleaner"
	desc = "Бутылочка из прочнейшего тёмно-синего пластика, наверху которой прикреплён распылитель, оборудованный коллиматорным прицелом и глушителем. Разработано Уборочно-Силовыми Структурами \"Нанотрейзен\" для ЗАЧИСТКИ и контроля грязи в помещениях. Порадуйте своего внутреннего тактикульщика!"
	icon_state = "cleaner_tactical"
	item_state = "cleaner_tactical"
	spray_maxrange_mod = 1.25

/obj/item/reagent_containers/spray/cleaner/tactical/get_ru_names()
	return alist(
		NOMINATIVE = "тактический распылитель",
		GENITIVE = "тактическего распылителя",
		DATIVE = "тактическому распылителю",
		ACCUSATIVE = "тактический распылитель",
		INSTRUMENTAL = "тактическим распылителем",
		PREPOSITIONAL = "тактическом распылителе",
	)

/obj/item/reagent_containers/spray/blue_cleaner
	name = "bluespace cleaner"
	desc = "Распылитель с увеличенным объёмом, изготовленный с использованием блюспейс-технологий. Оно точно того стоило?"
	icon_state = "cleaner_bluespace"
	item_state = "cleaner_bs"
	volume = 450

/obj/item/reagent_containers/spray/blue_cleaner/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс распылитель",
		GENITIVE = "блюспейс распылителя",
		DATIVE = "блюспейс распылителю",
		ACCUSATIVE = "блюспейс распылитель",
		INSTRUMENTAL = "блюспейс распылителем",
		PREPOSITIONAL = "блюспейс распылителе",
	)

/obj/item/reagent_containers/spray/cleaner/safety
	desc = "Распылитель, заполненный непенящимся средством для очистки поверхностей. Эта модель принимает внутрь только космочист и ничего более."

/obj/item/reagent_containers/spray/cleaner/safety/on_reagent_change()
	for(var/filth in reagents.reagent_list)
		var/datum/reagent/R = filth
		if(R.type != /datum/reagent/space_cleaner) //all chems other than space cleaner are filthy.
			reagents.del_reagent(R.type)
			if(ismob(loc))
				to_chat(loc, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] определяет и удаляет недопустимое вещество."))
			else
				visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] определяет и удаляет недопустимое вещество."))

/obj/item/reagent_containers/spray/mitocholide
	name = "mitocholide spray"
	desc = "Специализированный герметичный распылитель с митоколидом для восстановления некротических тканей и органов."
	icon_state = "cleaner_medical"
	item_state = "cleaner_med"
	container_type = TRANSPARENT | NO_SPLASH
	volume = 100
	close_clean_mode = TRUE
	list_reagents = list(/datum/reagent/medicine/mitocholide = 100)

/obj/item/reagent_containers/spray/mitocholide/get_ru_names()
	return alist(
		NOMINATIVE = "распылитель митоколида",
		GENITIVE = "распылителя митоколида",
		DATIVE = "распылителю митоколида",
		ACCUSATIVE = "распылитель митоколида",
		INSTRUMENTAL = "распылителем митоколида",
		PREPOSITIONAL = "распылителе митоколида",
	)

/obj/item/reagent_containers/spray/mitocholide/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(is_reagent_dispenser(target) && get_dist(src, target) <= 1)
		balloon_alert(user, "ёмкость герметична!")
		return
	return ..()

/// Sealed for every standard transfer path, so a foreign reagent can only appear here by bypassing them.
/obj/item/reagent_containers/spray/mitocholide/on_reagent_change()
	for(var/datum/reagent/reagent as anything in reagents.reagent_list.Copy())
		if(reagent.type != /datum/reagent/medicine/mitocholide)
			reagents.del_reagent(reagent.type)

//spray tan
/obj/item/reagent_containers/spray/spraytan
	name = "spray tan"
	volume = 50
	desc = "Спрей-автозагар от бренда \"Gyaro\". Не попадите в глаза!"
	list_reagents = list(/datum/reagent/spraytan = 50)

/obj/item/reagent_containers/spray/spraytan/get_ru_names()
	return alist(
		NOMINATIVE = "спрей для авто-загара",
		GENITIVE = "спрея для авто-загара",
		DATIVE = "спрею для авто-загара",
		ACCUSATIVE = "спрей для авто-загара",
		INSTRUMENTAL = "спреем для авто-загара",
		PREPOSITIONAL = "спрее для авто-загара",
	)

//pepperspray
/obj/item/reagent_containers/spray/pepper
	name = "pepperspray"
	desc = "Небольшая ёмкость с распылителем, заполненная жгучей смесью на основе перца. Используется для несмертельного обезвреживания \
			противников. Нюхать не рекомендуется."
	icon = 'icons/obj/items.dmi'
	icon_state = "pepperspray"
	item_state = "pepperspray"
	belt_icon = "pepperspray"
	volume = 40
	spray_maxrange_mod = 2
	list_reagents = list(/datum/reagent/consumable/condensedcapsaicin = 40)

/obj/item/reagent_containers/spray/pepper/get_ru_names()
	return alist(
		NOMINATIVE = "перцовый баллончик",
		GENITIVE = "перцового баллончика",
		DATIVE = "перцовому баллончику",
		ACCUSATIVE = "перцовый баллончик",
		INSTRUMENTAL = "перцовым баллончиком",
		PREPOSITIONAL = "перцовом баллончике",
	)

//water flower
/obj/item/reagent_containers/spray/waterflower
	name = "water flower"
	desc = "Невинный на первый взгляд подсолнух... с изюминкой."
	icon = 'icons/obj/hydroponics/harvest.dmi'
	icon_state = "sunflower"
	item_state = "sunflower"
	amount_per_transfer_from_this = 1
	volume = 10
	list_reagents = list(/datum/reagent/water = 10)

/obj/item/reagent_containers/spray/waterflower/get_ru_names()
	return alist(
		NOMINATIVE = "водяной подсолнух",
		GENITIVE = "водяного подсолнуха",
		DATIVE = "водяному подсолнуху",
		ACCUSATIVE = "водяной подсолнух",
		INSTRUMENTAL = "водяным подсолнухом",
		PREPOSITIONAL = "водяном подсолнухе",
	)

/obj/item/reagent_containers/spray/waterflower/attack_self(mob/user) //Don't allow changing how much the flower sprays
	return

//chemsprayer
/obj/item/reagent_containers/spray/chemsprayer
	name = "chem sprayer"
	desc = "Инструмент, используемый для распыления большого количества веществ в заданной области."
	icon = 'icons/obj/weapons/projectile.dmi'
	icon_state = "chemsprayer"
	item_state = "chemsprayer"
	w_class = WEIGHT_CLASS_NORMAL
	amount_per_transfer_from_this = 10
	volume = 600
	origin_tech = "combat=3;materials=3;engineering=3"

/obj/item/reagent_containers/spray/chemsprayer/get_ru_names()
	return alist(
		NOMINATIVE = "химический распылитель веществ",
		GENITIVE = "химическего распылителя веществ",
		DATIVE = "химическому распылителю веществ",
		ACCUSATIVE = "химический распылитель веществ",
		INSTRUMENTAL = "химическим распылителем веществ",
		PREPOSITIONAL = "химическом распылителе веществ",
	)

/obj/item/reagent_containers/spray/chemsprayer/spray(atom/A)
	var/list/Sprays = new/list(3)
	for(var/i in 1 to 3) // intialize sprays
		if(reagents.total_volume < 1)
			break
		var/obj/effect/decal/chempuff/D = new/obj/effect/decal/chempuff(get_turf(src))
		D.create_reagents(amount_per_transfer_from_this)
		reagents.trans_to(D, amount_per_transfer_from_this)

		D.color = mix_color_from_reagents(D.reagents.reagent_list)

		Sprays[i] = D

	var/direction = get_dir(src, A)
	var/turf/T = get_turf(A)
	var/turf/T1 = get_step(T,turn(direction, 90))
	var/turf/T2 = get_step(T,turn(direction, -90))
	var/list/the_targets = list(T,T1,T2)
	var/spray_currentrange = close_clean_mode ? 1 : 7

	for(var/i in 1 to length(Sprays))
		spawn()
			var/obj/effect/decal/chempuff/D = Sprays[i]
			if(!D)
				continue

			// Spreads the sprays a little bit
			var/turf/my_target = pick(the_targets)
			the_targets -= my_target

			for(var/j in 0 to spray_currentrange)
				step_towards(D, my_target)
				D.reagents.reaction(get_turf(D))
				for(var/atom/t in get_turf(D))
					D.reagents.reaction(t)
				sleep(2)
			qdel(D)

/obj/item/reagent_containers/spray/chemsprayer/attack_self(mob/user)
	amount_per_transfer_from_this = (amount_per_transfer_from_this == 10 ? 5 : 10)
	to_chat(user, span_notice("Вы настраиваете объём распыления. Теперь вы будете распылять по [amount_per_transfer_from_this] единиц[DECL_YE_Y_0(amount_per_transfer_from_this)] содержимого за раз."))

// Plant-B-Gone
/obj/item/reagent_containers/spray/plantbgone // -- Skie
	name = "Plant-B-Gone"
	desc = "Распылитель гербицидов для уничтожения этих надоедливых сорняков!"
	icon = 'icons/obj/hydroponics/equipment.dmi'
	icon_state = "plantbgone"
	item_state = "plantbgone"
	volume = 100
	list_reagents = list(/datum/reagent/glyphosate = 100)

/obj/item/reagent_containers/spray/plantbgone/get_ru_names()
	return alist(
		NOMINATIVE = "распылитель гербицидов \"Plant-B-Gone\"",
		GENITIVE = "распылителя гербицидов \"Plant-B-Gone\"",
		DATIVE = "распылителю гербицидов \"Plant-B-Gone\"",
		ACCUSATIVE = "распылитель гербицидов \"Plant-B-Gone\"",
		INSTRUMENTAL = "распылителем гербицидов \"Plant-B-Gone\"",
		PREPOSITIONAL = "распылителе гербицидов \"Plant-B-Gone\"",
	)
