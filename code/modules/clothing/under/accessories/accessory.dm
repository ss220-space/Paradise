/obj/item/clothing/accessory
	name = "tie"
	desc = "Галстук из неошёлка на зажиме."
	icon = 'icons/obj/clothing/ties.dmi'
	icon_state = "bluetie"
	item_state = ""	//no inhands
	slot_flags = ITEM_SLOT_ACCESSORY
	pickup_sound = 'sound/items/handling/pickup/accessory_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/accessory_drop.ogg'
	gender = MALE
	cares_about_temperature = TRUE
	var/slot = ACCESSORY_SLOT_DECOR
	/// the suit the tie may be attached to
	var/obj/item/clothing/under/has_suit
	/// Allow accessories of the same type.
	var/allow_duplicates = TRUE
	/// Overlay used when the accessory is attached to the clothing.
	var/mutable_appearance/acc_overlay

/obj/item/clothing/accessory/get_ru_names()
	if(initial(name) != /obj/item/clothing/accessory::name)
		return ..()
	return alist(
		NOMINATIVE = "галстук",
		GENITIVE = "галстука",
		DATIVE = "галстуку",
		ACCUSATIVE = "галстук",
		INSTRUMENTAL = "галстуком",
		PREPOSITIONAL = "галстуке",
	)

/obj/item/clothing/accessory/Initialize(mapload)
	. = ..()
	if(icon_exists('icons/obj/clothing/ties_overlay.dmi', icon_state))
		acc_overlay = mutable_appearance('icons/obj/clothing/ties_overlay.dmi', icon_state)

/obj/item/clothing/accessory/Destroy()
	on_removed()
	acc_overlay = null
	return ..()

/**
 * Accessory being attached to passed suit.
 *
 * Arguments:
 * * new_suit - suit we are attached onto
 * * attacher - mob who is trying to attach an accessory. Note that attacher is NOT a mob who wears the suit currently, but the one who is doing this action.
 *
 * Returns the suit we are attached to.
 */
/obj/item/clothing/accessory/proc/on_attached(obj/item/clothing/under/new_suit, mob/attacher)
	if(!istype(new_suit))
		return null

	has_suit = new_suit
	LAZYADD(has_suit.accessories, src)

	if(acc_overlay)
		has_suit.update_icon(UPDATE_OVERLAYS)

	if(loc != has_suit)
		forceMove(new_suit)

	if(actions)
		LAZYADD(has_suit.actions, actions)

	if(ismob(has_suit.loc))
		var/mob/wearer = has_suit.loc
		wearer.update_worn_undersuit()
		for(var/datum/action/action as anything in actions)
			action.Grant(wearer)

	// This proc can run before /obj/Initialize has run for U and src,
	// we have to check that the armor list has been transformed into a datum before we try to call a proc on it
	// This is safe to do as /obj/Initialize only handles setting up the datum if actually needed.
	if(islist(has_suit.armor) || isnull(has_suit.armor))
		has_suit.armor = getArmor(arglist(has_suit.armor))

	has_suit.armor = has_suit.armor.attachArmor(armor)
	return has_suit

/**
 * Accessory being removed from the suit.
 * But still stays inside it's contents. You need to forceMove it separetly.
 *
 * Arguments:
 * * new_suit - suit we are attached onto
 * * attacher - mob who is trying to detach an accessory. Note that detacher is NOT a mob who wears the suit currently, but the one who is doing this action.
 *
 * Returns the suit we were detached from.
 */
/obj/item/clothing/accessory/proc/on_removed(mob/detacher)
	if(!has_suit)
		return null

	LAZYREMOVE(has_suit.accessories, src)
	LAZYREMOVE(has_suit.actions, actions)

	if(acc_overlay)
		has_suit.update_icon(UPDATE_OVERLAYS)

	if(ismob(has_suit.loc))
		var/mob/wearer = has_suit.loc
		wearer.update_worn_undersuit()
		for(var/datum/action/action as anything in actions)
			action.Remove(wearer)

	has_suit.armor = has_suit.armor.detachArmor(armor)
	. = has_suit
	has_suit = null

/obj/item/clothing/accessory/attack(mob/living/carbon/human/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	// This code lets you put accessories on other people by attacking their sprite with the accessory
	if(!ishuman(target) || user == target)
		return ..()

	. = ATTACK_CHAIN_PROCEED

	if(!istype(target.w_uniform, /obj/item/clothing/under))
		to_chat(user, span_warning("[target] is not wearing anything to attach [src] to."))
		return .

	if(ITEM_SLOT_CLOTH_INNER & target.check_obscured_slots())
		to_chat(user, span_notice("[target]'s body is covered, and you cannot attach [src]."))
		return .

	var/obj/item/clothing/under/uniform = target.w_uniform
	if(uniform_check(target, user, uniform))
		to_chat(user, span_warning("На [uniform.declent_ru(PREPOSITIONAL)] может быть только одна нашивка!"))
		return .

	user.visible_message(
		span_notice("[user] is putting [name] on [target]'s [uniform.name]!"),
		span_notice("You start to put [name] on [target]'s [uniform.name]..."),
	)
	if(!do_after(user, 4 SECONDS, target, extra_checks = CALLBACK(src, PROC_REF(uniform_check), target, user, uniform), max_interact_count = 1))
		return .

	if(!uniform.attach_accessory(src, user, unequip = TRUE))
		return .

	. = ATTACK_CHAIN_BLOCKED_ALL
	user.visible_message(
		span_notice("[user] has put [name] on [target]'s [uniform.name]!"),
		span_notice("You have finished puting [name] on [target]'s [uniform.name]..."),
	)

/obj/item/clothing/accessory/proc/uniform_check(mob/living/carbon/human/target, mob/living/user, obj/item/clothing/under/uniform)
	SHOULD_CALL_PARENT(TRUE)
	if(target && (target.w_uniform != uniform))
		return FALSE
	return TRUE

/obj/item/clothing/accessory/attack_hand(mob/user)
	if(has_suit)
		return	//we aren't an object on the ground so don't call parent
	. = ..()

/// If we need to do something special when clothing with accessory is equipped by the user.
/obj/item/clothing/accessory/proc/attached_equip(mob/user)
	return

/// If we need to do something special when clothing with accessory is removed from the user
/obj/item/clothing/accessory/proc/attached_unequip(mob/user)
	return

/// Additional info when examine accessory on the suit
/obj/item/clothing/accessory/proc/attached_examine(mob/user, obj/item/clothing/under/uniform)
	return span_notice("К н[GEND_HIM_HER(uniform)] прикреплен[GEND_A_O_Y(src)] [get_examine_icon(user)] [declent_ru(NOMINATIVE)].")

/obj/item/clothing/accessory/blue
	name = "blue tie"

/obj/item/clothing/accessory/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синий галстук",
		GENITIVE = "синего галстука",
		DATIVE = "синему галстуку",
		ACCUSATIVE = "синий галстук",
		INSTRUMENTAL = "синим галстуком",
		PREPOSITIONAL = "синем галстуке",
	)

/obj/item/clothing/accessory/red
	name = "red tie"
	icon_state = "redtie"

/obj/item/clothing/accessory/red/get_ru_names()
	return alist(
		NOMINATIVE = "красный галстук",
		GENITIVE = "красного галстука",
		DATIVE = "красному галстуку",
		ACCUSATIVE = "красный галстук",
		INSTRUMENTAL = "красным галстуком",
		PREPOSITIONAL = "красном галстуке",
	)

/obj/item/clothing/accessory/black
	name = "black tie"
	icon_state = "blacktie"

/obj/item/clothing/accessory/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный галстук",
		GENITIVE = "чёрного галстука",
		DATIVE = "чёрному галстуку",
		ACCUSATIVE = "чёрный галстук",
		INSTRUMENTAL = "чёрным галстуком",
		PREPOSITIONAL = "чёрном галстуке",
	)

/obj/item/clothing/accessory/horrible
	name = "horrible tie"
	desc = "Галстук из неошёлка на зажиме. Просто отвратительный."
	icon_state = "horribletie"

/obj/item/clothing/accessory/horrible/get_ru_names()
	return alist(
		NOMINATIVE = "ужасный галстук",
		GENITIVE = "ужасного галстука",
		DATIVE = "ужасному галстуку",
		ACCUSATIVE = "ужасный галстук",
		INSTRUMENTAL = "ужасным галстуком",
		PREPOSITIONAL = "ужасном галстуке",
	)

/obj/item/clothing/accessory/waistcoat // No overlay
	name = "waistcoat"
	desc = "Для изысканного и смертоносного веселья."
	icon_state = "waistcoat"
	item_state = "waistcoat"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/waistcoat/get_ru_names()
	return alist(
		NOMINATIVE = "жилет",
		GENITIVE = "жилета",
		DATIVE = "жилету",
		ACCUSATIVE = "жилет",
		INSTRUMENTAL = "жилетом",
		PREPOSITIONAL = "жилете",
	)

/obj/item/clothing/accessory/stethoscope
	name = "stethoscope"
	desc = "An outdated medical apparatus for listening to the sounds of the human body. It also makes you look like you know what you're doing."
	icon_state = "stethoscope"

/obj/item/clothing/accessory/stethoscope/attack(mob/living/carbon/human/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!ishuman(target))
		return ..()

	. = ATTACK_CHAIN_PROCEED

	if(user == target)
		user.visible_message(
			"[user] places [src] against [user.p_their()] chest and listens attentively.",
			"You place [src] against your chest..."
		)
	else
		user.visible_message(
			"[user] places [src] against [target]'s chest and listens attentively.",
			"You place [src] against [target]'s chest..."
		)

	if(!do_after(user, 5 SECONDS, target, NONE, max_interact_count = 1))
		return .

	. |= ATTACK_CHAIN_SUCCESS

	var/obj/item/organ/internal/heart = target.get_int_organ(/obj/item/organ/internal/heart)
	var/obj/item/organ/internal/lungs = target.get_int_organ(/obj/item/organ/internal/lungs)
	var/msg = ""
	if(heart && target.pulse)
		var/color = "notice"
		var/heart_sound
		switch(heart.damage)
			if(0 to 1)
				heart_sound = "healthy"
			if(1 to 25)
				heart_sound = "offbeat"
			if(25 to 50)
				heart_sound = "uneven"
				color = "warning"
			if(50 to INFINITY)
				heart_sound = "weak, unhealthy"
				color = "warning"

		msg += "You hear <span class='[color]'>[heart_sound]</span> heart pulse"

	if(lungs && !HAS_TRAIT(target, TRAIT_NO_BREATH))
		var/color = "notice"
		var/lung_sound
		var/respiration = TRUE
		switch(lungs.damage)
			if(0 to 1)
				lung_sound = "healthy"
			if(1 to 25)
				lung_sound = "labored"
			if(25 to 50)
				lung_sound = "pained"
				color = "warning"
			if(50 to INFINITY)
				respiration = FALSE
				lung_sound = "gurgling"
				color = "warning"
		if(msg)
			msg += " and <span class='[color]'>[lung_sound]</span>[respiration ? " lungs respiration" : ""]"
		else
			msg += "You hear <span class='[color]'>[lung_sound]</span>[respiration ? " lungs respiration" : ""]"

	if(msg)
		to_chat(user, "[msg].")
	else
		to_chat(user, span_warning("You don't hear anything!"))

//Medals
/obj/item/clothing/accessory/medal
	name = "bronze medal"
	desc = "Бронзовая медаль."
	gender = FEMALE
	icon_state = "bronze"
	materials = list(MAT_METAL=1000)
	resistance_flags = FIRE_PROOF
	actions_types = list(/datum/action/item_action/sving_medal)
	/// Cooldown for displaying medal
	COOLDOWN_DECLARE(sving_cooldown)

/obj/item/clothing/accessory/medal/get_ru_names()
	return alist(
		NOMINATIVE = "бронзовая медаль",
		GENITIVE = "бронзовой медали",
		DATIVE = "бронзовой медали",
		ACCUSATIVE = "бронзовую медаль",
		INSTRUMENTAL = "бронзовой медалью",
		PREPOSITIONAL = "бронзовой медали"
	)

/obj/item/clothing/accessory/medal/attack_self(mob/user)
	sving_medal(user)

/obj/item/clothing/accessory/medal/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot == ITEM_SLOT_ACCESSORY)
		return TRUE

/obj/item/clothing/accessory/medal/proc/sving_medal(mob/user)
	if(!COOLDOWN_FINISHED(src, sving_cooldown))
		return
	user.custom_emote(EMOTE_VISIBLE, "щеголя[PLUR_ET_YUT(user)] [declent_ru(INSTRUMENTAL)].")
	playsound(src, 'sound/items/medal.ogg', 15, TRUE)
	COOLDOWN_START(src, sving_cooldown, 5 SECONDS)

// GOLD (awarded by centcom)
/obj/item/clothing/accessory/medal/gold
	name = "gold medal"
	desc = "Почётная золотая медаль."
	icon_state = "gold"
	materials = list(MAT_GOLD=1000)

/obj/item/clothing/accessory/medal/gold/get_ru_names()
	return alist(
		NOMINATIVE = "золотая медаль",
		GENITIVE = "золотой медали",
		DATIVE = "золотой медали",
		ACCUSATIVE = "золотую медаль",
		INSTRUMENTAL = "золотой медалью",
		PREPOSITIONAL = "золотой медали"
	)

/obj/item/clothing/accessory/medal/gold/captain
	name = "medal of captaincy"
	desc = "Эксклюзивная золотая медаль капитанского звания.\
Визуальное воплощение санкционированных \"Нанотрейзен\" полномочий и верховной власти Капитана над персоналом вверенного ему объекта."
	icon_state = "captaincy"
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/accessory/medal/gold/captain/get_ru_names()
	return alist(
		NOMINATIVE = "медаль капитанства",
		GENITIVE = "медали капитанства",
		DATIVE = "медали капитанства",
		ACCUSATIVE = "медаль капитанства",
		INSTRUMENTAL = "медалью капитанства",
		PREPOSITIONAL = "медали капитанства"
	)

/obj/item/clothing/accessory/medal/gold/captain/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/high_value_item)

/obj/item/clothing/accessory/medal/gold/heroism
	name = "medal of exceptional heroism"
	desc = "Невероятно редкая золотая медаль от Центрального Командования. Высшая награда, чья редкость говорит сама за себя."
	icon_state = "ion"

/obj/item/clothing/accessory/medal/gold/heroism/get_ru_names()
	return alist(
		NOMINATIVE = "медаль за исключительный героизм",
		GENITIVE = "медали за исключительный героизм",
		DATIVE = "медали за исключительный героизм",
		ACCUSATIVE = "медаль за исключительный героизм",
		INSTRUMENTAL = "медалью за исключительный героизм",
		PREPOSITIONAL = "медали за исключительный героизм"
	)

/obj/item/clothing/accessory/medal/gold/cargo
	name = "Медаль снабжения"
	desc = "Награда, учреждённая Квартирмейстером для отличившихся сотрудников Отдела снабжения. \
	Вручается за выдающиеся заслуги в области логистики и бесперебойного обеспечения станции всем необходимым для её функционирования."
	icon_state = "cargomedal"

/obj/item/clothing/accessory/medal/gold/cargo/get_ru_names()
	return alist(
		NOMINATIVE = "медаль снабжения",
		GENITIVE = "медали снабжения",
		DATIVE = "медали снабжения",
		ACCUSATIVE = "медаль снабжения",
		INSTRUMENTAL = "медалью снабжения",
		PREPOSITIONAL = "медали снабжения"
	)

// SILVER (awarded by Captain)

/obj/item/clothing/accessory/medal/silver
	name = "silver medal"
	desc = "Серебряная медаль."
	icon_state = "silver"
	materials = list(MAT_SILVER=1000)

/obj/item/clothing/accessory/medal/silver/get_ru_names()
	return alist(
		NOMINATIVE = "серебряная медаль",
		GENITIVE = "серебряной медали",
		DATIVE = "серебряной медали",
		ACCUSATIVE = "серебряную медаль",
		INSTRUMENTAL = "серебряной медалью",
		PREPOSITIONAL = "серебряной медали"
	)

/obj/item/clothing/accessory/medal/silver/valor
	name = "medal of valor"
	desc = "Награда, вручаемая Капитаном тем членам экипажа, чьи исключительные заслуги и преданность делу были отмечены высшим руководством объекта."
	icon_state = "valor"

/obj/item/clothing/accessory/medal/silver/valor/get_ru_names()
	return alist(
		NOMINATIVE = "медаль за отвагу",
		GENITIVE = "медали за отвагу",
		DATIVE = "медали за отвагу",
		ACCUSATIVE = "медаль за отвагу",
		INSTRUMENTAL = "медалью за отвагу",
		PREPOSITIONAL = "медали за отвагу"
	)

/obj/item/clothing/accessory/medal/silver/leadership
	name = "medal of command"
	desc = "Награда, вручаемая Капитаном тем главам отделов, которые отлично справились с управлением своим подразделением. Изготовлена из чистого серебра."
	icon_state = "leadership"

/obj/item/clothing/accessory/medal/silver/leadership/get_ru_names()
	return alist(
		NOMINATIVE = "медаль командования",
		GENITIVE = "медали командования",
		DATIVE = "медали командования",
		ACCUSATIVE = "медаль командования",
		INSTRUMENTAL = "медалью командования",
		PREPOSITIONAL = "медали командования"
	)

// BRONZE (awarded by heads of department, except for the bronze heart)

/obj/item/clothing/accessory/medal/security
	name = "medal name of \"Robert Aster\""
	desc = "Почётная награда, учреждённая в память о легендарном офицере безопасности Роберте Астере, известном своей непоколебимой стойкостью и принципиальностью при исполнении служебного долга.\
	Вручается сотрудникам Службы безопасности, проявившим исключительную доблесть и верность уставу."
	icon_state = "robust"

/obj/item/clothing/accessory/medal/security/get_ru_names()
	return alist(
		NOMINATIVE = "медаль имени \"Роберта Астера\"",
		GENITIVE = "медали имени \"Роберта Астера\"",
		DATIVE = "медали имени \"Роберта Астера\"",
		ACCUSATIVE = "медаль имени \"Роберта Астера\"",
		INSTRUMENTAL = "медалью имени \"Роберта Астера\"",
		PREPOSITIONAL = "медали имени \"Роберта Астера\""
	)

/obj/item/clothing/accessory/medal/science
	name = "smart science medal"
	desc = "Награда, вручаемая Директором исследований тем сотрудникам НИО, которые внесли неоценимый вклад в науку."
	icon_state = "science"

/obj/item/clothing/accessory/medal/science/get_ru_names()
	return alist(
		NOMINATIVE = "медаль научного прорыва",
		GENITIVE = "медали научного прорыва",
		DATIVE = "медали научного прорыва",
		ACCUSATIVE = "медаль научного прорыва",
		INSTRUMENTAL = "медалью научного прорыва",
		PREPOSITIONAL = "медали научного прорыва"
	)

/obj/item/clothing/accessory/medal/engineering
	name = "excellent engineering medal"
	desc = "Награда, вручаемая Главным инженером тем сотрудникам Инженерного отдела, чья преданность делу обеспечивает бесперебойную работу станции."
	icon_state = "engineering"

/obj/item/clothing/accessory/medal/engineering/get_ru_names()
	return alist(
		NOMINATIVE = "медаль инженерного мастерства",
		GENITIVE = "медали инженерного мастерства",
		DATIVE = "медали инженерного мастерства",
		ACCUSATIVE = "медаль инженерного мастерства",
		INSTRUMENTAL = "медалью инженерного мастерства",
		PREPOSITIONAL = "медали инженерного мастерства"
	)

/obj/item/clothing/accessory/medal/service
	name = "superior service medal"
	desc = "Награда, вручаемая Главой персонала тем сотрудникам Отдела обслуживания, которые выполняют свои обязанности выше всяких похвал."
	icon_state = "service"

/obj/item/clothing/accessory/medal/service/get_ru_names()
	return alist(
		NOMINATIVE = "медаль безупречного обслуживания",
		GENITIVE = "медали безупречного обслуживания",
		DATIVE = "медали безупречного обслуживания",
		ACCUSATIVE = "медаль безупречного обслуживания",
		INSTRUMENTAL = "медалью безупречного обслуживания",
		PREPOSITIONAL = "медали безупречного обслуживания"
	)

/obj/item/clothing/accessory/medal/medical
	name = "magnificient medical medal"
	desc = "Медаль для героев в белых халатах, превращающих неминуемую гибель в историю с хорошим концом. Вручается тем, чьи дефибрилляторы бьют точнее, а скальпели режут острее, чем самые злые языки на станции."
	icon_state = "medical"

/obj/item/clothing/accessory/medal/medical/get_ru_names()
	return alist(
		NOMINATIVE = "медаль медицинской доблести",
		GENITIVE = "медали медицинской доблести",
		DATIVE = "медали медицинской доблести",
		ACCUSATIVE = "медаль медицинской доблести",
		INSTRUMENTAL = "медалью медицинской доблести",
		PREPOSITIONAL = "медали медицинской доблести"
	)
/obj/item/clothing/accessory/medal/legal
	name = "meritous legal medal"
	desc = "Высшая юридическая награда для тех, кто знает устав \"Нанотрейзен\" лучше, чем своё имя. Вручается Магистратом тем, кто способен найти лазейку в любой обвинительной речи и превратить её в оправдательный приговор."

/obj/item/clothing/accessory/medal/legal/get_ru_names()
	return alist(
		NOMINATIVE = "медаль юридических заслуг",
		GENITIVE = "медали юридических заслуг",
		DATIVE = "медали юридических заслуг",
		ACCUSATIVE = "медаль юридических заслуг",
		INSTRUMENTAL = "медалью юридических заслуг",
		PREPOSITIONAL = "медали юридических заслуг"
	)

/obj/item/clothing/accessory/medal/heart
	name = "bronze heart medal"
	desc = "Высшая жертва, застывшая в бронзе. Посмертная награда тем, кто обменял биение собственного сердца на продолжение пульса экипажа объекта."
	icon_state = "bronze_heart"

/obj/item/clothing/accessory/medal/heart/get_ru_names()
	return alist(
		NOMINATIVE = "медаль \"Бронзовое сердце\"",
		GENITIVE = "медали \"Бронзовое сердце\"",
		DATIVE = "медали \"Бронзовое сердце\"",
		ACCUSATIVE = "медаль \"Бронзовое сердце\"",
		INSTRUMENTAL = "медалью \"Бронзовое сердце\"",
		PREPOSITIONAL = "медали \"Бронзовое сердце\""
	)

// Plasma, from NT research departments. For now, used by the HRD-MDE project for the moderate 2 fauna, drake and hierophant.
/obj/item/clothing/accessory/medal/plasma
	name = "plasma medal"
	desc = "Эксцентричная медаль, изготовленная из плазмы."
	icon_state = "plasma"
	materials = list(MAT_PLASMA = 1000)

/obj/item/clothing/accessory/medal/plasma/get_ru_names()
	return alist(
		NOMINATIVE = "плазменная медаль",
		GENITIVE = "плазменной медали",
		DATIVE = "плазменной медали",
		ACCUSATIVE = "плазменную медаль",
		INSTRUMENTAL = "плазменной медалью",
		PREPOSITIONAL = "плазменной медали"
	)

/obj/item/clothing/accessory/medal/plasma/temperature_expose(exposed_temperature, exposed_volume)
	..()
	if(exposed_temperature > T0C + 200)
		burn_up()

/obj/item/clothing/accessory/medal/plasma/fire_act(exposed_temperature, exposed_volume)
	. = ..()
	burn_up()

/obj/item/clothing/accessory/medal/plasma/proc/burn_up()
	var/turf/simulated/T = get_turf(src)
	if(istype(T))
		var/datum/gas_mixture/mix = new
		mix.set_gas(/datum/gas/plasma, 10)
		mix.set_gas(/datum/gas/oxygen, 10)
		mix.set_temperature(PLASMA_HEAT_TEMP)
		T.blind_release_air(mix) //Technically twice as much plasma as it should spawn but a little more never hurt anyone.
	visible_message(span_warning("[src] bursts into flame!"))
	qdel(src)

// Alloy, for the vetus speculator, or abductors I guess.

/obj/item/clothing/accessory/medal/alloy
	name = "alloy medal" //медаль из сплава свучит странно, у медали спрайт креста
	desc = "Таинственный крест, выкованный из сплава, которого не должно существовать по всем законам металлургии. Его поверхность мерцает, словно поглощая и переизлучая свет из иного измерения."
	gender = MALE
	icon_state = "alloy"
	materials = list(MAT_METAL = 500, MAT_PLASMA = 500)

/obj/item/clothing/accessory/medal/alloy/get_ru_names()
	return alist(
		NOMINATIVE = "крест",
		GENITIVE = "креста",
		DATIVE = "кресту",
		ACCUSATIVE = "крест",
		INSTRUMENTAL = "крестом",
		PREPOSITIONAL = "кресте"
	)

// Mostly mining medals past here

/obj/item/clothing/accessory/medal/gold/bubblegum
	name = "bubblegum HRD-MDE award"
	desc = "Награда за выдающийся вклад в проект HRD-MDE, связанный с исследованием Бубльгума и сопряжённого с ним редспейса."

/obj/item/clothing/accessory/medal/gold/bubblegum/get_ru_names()
	return alist(
		NOMINATIVE = "медаль HRD-MDE \"Бубльгум\"",
		GENITIVE = "медали HRD-MDE \"Бубльгум\"",
		DATIVE = "медали HRD-MDE \"Бубльгум\"",
		ACCUSATIVE = "медаль HRD-MDE \"Бубльгум\"",
		INSTRUMENTAL = "медалью HRD-MDE \"Бубльгум\"",
		PREPOSITIONAL = "медали HRD-MDE \"Бубльгум\""
	)

/obj/item/clothing/accessory/medal/gold/heroism/hardmode_full //Kill every hardmode boss. In a shift. Good luck.
	name = "medal of incredible dedication"
	desc = "Легендарная золотая награда, вручаемая только Центральным Командованием тем, кто бросил вызов всем богам Лазиса — и победил. Для Шахтёров, чья смена стала эпосом, а добыча — пантеоном поверженных титанов."

/obj/item/clothing/accessory/medal/gold/heroism/hardmode_full/get_ru_names()
	return alist(
		NOMINATIVE = "медаль убийцы богов",
		GENITIVE = "медали убийцы богов",
		DATIVE = "медали убийцы богов",
		ACCUSATIVE = "медаль убийцы богов",
		INSTRUMENTAL = "медалью убийцы богов",
		PREPOSITIONAL = "медали убийцы богов"
	)

/obj/item/clothing/accessory/medal/silver/colossus
	name = "colossus HRD-MDE award"
	desc = "Награда за значительный вклад в проект HRD-MDE, связанный с исследованием и анализом Колосса — одного из самых опасных существ Лазиса."
	icon_state = "alloy"

/obj/item/clothing/accessory/medal/silver/colossus/get_ru_names()
	return alist(
		NOMINATIVE = "медаль HRD-MDE \"Колосс\"",
		GENITIVE = "медали HRD-MDE \"Колосс\"",
		DATIVE = "медали HRD-MDE \"Колосс\"",
		ACCUSATIVE = "медаль HRD-MDE \"Колосс\"",
		INSTRUMENTAL = "медалью HRD-MDE \"Колосс\"",
		PREPOSITIONAL = "медали HRD-MDE \"Колосс\""
	)

/obj/item/clothing/accessory/medal/silver/legion
	name = "legion HRD-MDE award"
	desc = "Награда за анализ одного из самых противоестественных феноменов Лазиса. Вручается за исследование Легиона — коллективного организма, ставящего под сомнение саму концепцию индивидуальности в экосистеме планеты."

/obj/item/clothing/accessory/medal/silver/legion/get_ru_names()
	return alist(
		NOMINATIVE = "медаль HRD-MDE \"Легион\"",
		GENITIVE = "медали HRD-MDE \"Легион\"",
		DATIVE = "медали HRD-MDE \"Легион\"",
		ACCUSATIVE = "медаль HRD-MDE \"Легион\"",
		INSTRUMENTAL = "медалью HRD-MDE \"Легион\"",
		PREPOSITIONAL = "медали HRD-MDE \"Легион\""
	)
/obj/item/clothing/accessory/medal/blood_drunk
	name = "blood drunk HRD-MDE award"
	desc = "Награда за вклад в проект HRD-MDE по изучению и нейтрализации феномена \"Кровавого шахтёра\" — человека, превратившегося в смертоносную угрозу под влиянием Лазиса."

/obj/item/clothing/accessory/medal/blood_drunk/get_ru_names()
	return alist(
		NOMINATIVE = "медаль HRD-MDE \"Кровавый шахтёр\"",
		GENITIVE = "медали HRD-MDE \"Кровавый шахтёр\"",
		DATIVE = "медали HRD-MDE \"Кровавый шахтёр\"",
		ACCUSATIVE = "медаль HRD-MDE \"Кровавый шахтёр\"",
		INSTRUMENTAL = "медалью HRD-MDE \"Кровавый шахтёр\"",
		PREPOSITIONAL = "медали HRD-MDE \"Кровавый шахтёр\""
	)

/obj/item/clothing/accessory/medal/plasma/hierophant
	name = "hierophant HRD-MDE award"
	desc = "Награда для тех, кто осмелился изучать не просто существо, а явление. Иерофант не подчиняется привычным законам — он диктует свои, и эта медаль вручается тем, кто начал понимать его язык."

/obj/item/clothing/accessory/medal/plasma/hierophant/get_ru_names()
	return alist(
		NOMINATIVE = "медаль HRD-MDE \"Иерофант\"",
		GENITIVE = "медали HRD-MDE \"Иерофант\"",
		DATIVE = "медали HRD-MDE \"Иерофант\"",
		ACCUSATIVE = "медаль HRD-MDE \"Иерофант\"",
		INSTRUMENTAL = "медалью HRD-MDE \"Иерофант\"",
		PREPOSITIONAL = "медали HRD-MDE \"Иерофант\""
	)

/obj/item/clothing/accessory/medal/plasma/ash_drake
	name = "ash drake HRD-MDE award"
	desc = "Награда за значительный вклад в проект HRD-MDE, связанный с исследованием Пепельного дракона — древнего существа, чьё дыхание испепеляет скалы, а чешуя прочнее пластитана."

/obj/item/clothing/accessory/medal/plasma/ash_drake/get_ru_names()
	return alist(
		NOMINATIVE = "медаль HRD-MDE \"Пепельный дракон\"",
		GENITIVE = "медали HRD-MDE \"Пепельный дракон\"",
		DATIVE = "медали HRD-MDE \"Пепельный дракон\"",
		ACCUSATIVE = "медаль HRD-MDE \"Пепельный дракон\"",
		INSTRUMENTAL = "медалью HRD-MDE \"Пепельный дракон\"",
		PREPOSITIONAL = "медали HRD-MDE \"Пепельный дракон\""
	)

/obj/item/clothing/accessory/medal/alloy/vetus
	name = "vetus speculator HRD-MDE award"
	desc = "Награда за выдающийся вклад в проект HRD-MDE, связанный с исследованием Ветус Спекулятора — одного из самых загадочных и технологически сложных существ Лазиса."

/obj/item/clothing/accessory/medal/alloy/vetus/get_ru_names()
	return alist(
		NOMINATIVE = "медаль HRD-MDE \"Ветус Спекулятор\"",
		GENITIVE = "медали HRD-MDE \"Ветус Спекулятор\"",
		DATIVE = "медали HRD-MDE \"Ветус Спекулятор\"",
		ACCUSATIVE = "медаль HRD-MDE \"Ветус Спекулятор\"",
		INSTRUMENTAL = "медалью HRD-MDE \"Ветус Спекулятор\"",
		PREPOSITIONAL = "медали HRD-MDE \"Ветус Спекулятор\""
	)

/obj/item/clothing/accessory/medal/gold/nothing_award
	name = "награда \"Ничего Не Произошло\""
	desc = "Всегда ставьте на то, что ничего не случится."

/obj/item/clothing/accessory/medal/gold/nothing_award/get_ru_names()
	return alist(
		NOMINATIVE = "награда \"Ничего Не Произошло\"",
		GENITIVE = "медали \"Ничего Не Произошло\"",
		DATIVE = "медали \"Ничего Не Произошло\"",
		ACCUSATIVE = "медаль HRD-MDE \"Ничего Не Произошло\"",
		INSTRUMENTAL = "медалью HRD-MDE \"Ничего Не Произошло\"",
		PREPOSITIONAL = "медали HRD-MDE \"Ничего Не Произошло\""
	)

// Chocolate medal - wearable accessory (transformed from the candy version)
/obj/item/clothing/accessory/medal/choco_medal
	name = "Chocolate medal"
	desc = "Шоколадная медаль. Почти как настоящая! Её можно надеть на комбинезон."
	icon = 'icons/obj/food/candy.dmi'
	icon_state = "choco_medal"
	item_state = "choco_medal"

/obj/item/clothing/accessory/medal/choco_medal/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадная медаль",
		GENITIVE = "шоколадной медали",
		DATIVE = "шоколадной медали",
		ACCUSATIVE = "шоколадную медаль",
		INSTRUMENTAL = "шоколадной медалью",
		PREPOSITIONAL = "шоколадной медали",
	)

/obj/item/clothing/accessory/medal/choco_medal/on_removed(mob/detacher)
	. = ..()
	if(!.)
		return

	var/obj/item/reagent_containers/food/snacks/candy/choco_medal/medal = new(get_turf(.))
	medal.unwrapped = TRUE
	medal.update_icon(UPDATE_ICON_STATE)
	if(detacher)
		detacher.put_in_hands(medal)
	qdel(src)

/*
	Holobadges are worn on the belt or neck, and can be used to show that the holder is an authorized
	Security agent - the user details can be imprinted on the badge with a Security-access ID card,
	or they can be emagged to accept any ID for use in disguises.
*/

/obj/item/clothing/accessory/holobadge
	name = "holobadge"
	desc = "This glowing blue badge marks the holder as THE LAW."
	icon_state = "holobadge"
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_ACCESSORY
	actions_types = list(/datum/action/item_action/accessory/holobadge)
	var/stored_name = null

/obj/item/clothing/accessory/holobadge/cord
	icon_state = "holobadge-cord"

/obj/item/clothing/accessory/holobadge/detective
	name = "detective holobadge"
	desc = "This glowing yellow badge marks the holder as THE DETECTIVE."
	icon_state = "holobadge_dec"

/obj/item/clothing/accessory/holobadge/attack_self(mob/user)
	. = ..()
	if(.)
		return .

	if(!stored_name)
		to_chat(user, "Waving around a badge before swiping an ID would be pretty pointless.")
		return

	user.visible_message(
		span_userdanger("[user] displays [user.p_their()] Nanotrasen Internal Security Legal Authorization Badge.\nIt reads: [stored_name], NT Security."),
		span_userdanger("You display your Nanotrasen Internal Security Legal Authorization Badge.\nIt reads: [stored_name], NT Security."),
	)

/obj/item/clothing/accessory/holobadge/attack(mob/living/carbon/human/target, mob/living/user, def_zone, skip_attack_anim = FALSE)
	if(user == target)
		user.visible_message(
			span_userdanger("[user] starts thrusting [src] to [user.p_their()] own face! What a dumbass?"),
			span_userdanger("You start consistently thrusting [src] to your own face. You are the law!"),
		)
	else
		user.visible_message(
			span_userdanger("[user] invades [target]'s personal space, thrusting [src] to [target.p_their()] face insistently!"),
			span_userdanger("You invade [target]'s personal space, thrusting [src] to [target.p_their()] face insistently. You are the law!"),
		)
	return ATTACK_CHAIN_PROCEED_SUCCESS

/obj/item/clothing/accessory/holobadge/attackby(obj/item/I, mob/user, params)
	var/obj/item/card/id/id = I.GetID()
	if(id)
		add_fingerprint(user)
		if(!(ACCESS_SEC_DOORS in id.access) && !(obj_flags & EMAGGED))
			to_chat(user, span_warning("The [name] rejects your insufficient access rights."))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("You imprint your ID details onto the badge."))
		stored_name = id.registered_name
		update_appearance(UPDATE_NAME|UPDATE_DESC)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/clothing/accessory/holobadge/update_name(updates = ALL)
	. = ..()
	name = "[initial(name)][stored_name ? " ([stored_name])" : ""]"

/obj/item/clothing/accessory/holobadge/update_desc(updates = ALL)
	. = ..()
	desc = "[stored_name ? "This glowing blue badge marks [stored_name] as THE LAW." : "[initial(desc)]"]"

/obj/item/clothing/accessory/holobadge/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		if(user)
			to_chat(user, span_warning("[src] is already cracked."))
		return FALSE
	obj_flags |= EMAGGED
	if(user)
		to_chat(user, span_warning("You swipe the card and crack the holobadge security checks."))
	return TRUE

///////////
//SCARVES//
///////////

/obj/item/clothing/accessory/scarf // No overlay
	name = "scarf"
	desc = "Стильный шарф. Идеальный зимний аксессуар для ценителей моды и тех, кто не выносит холодного ветра."
	dog_fashion = /datum/dog_fashion/head

/// Returns null for custom scarf names without explicit instance forms.
/obj/item/clothing/accessory/scarf/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Uses the standard scarf forms only for the base raw name; delegates other subtypes.
/obj/item/clothing/accessory/scarf/get_ru_names()
	if(initial(name) != /obj/item/clothing/accessory/scarf::name)
		return ..()
	return alist(
		NOMINATIVE = "шарф",
		GENITIVE = "шарфа",
		DATIVE = "шарфу",
		ACCUSATIVE = "шарф",
		INSTRUMENTAL = "шарфом",
		PREPOSITIONAL = "шарфе",
	)

/obj/item/clothing/accessory/scarf/red
	name = "red scarf"
	icon_state = "redscarf"

/// Six grammatical case forms for the red scarf.
/obj/item/clothing/accessory/scarf/red/get_ru_names()
	return alist(
		NOMINATIVE = "красный шарф",
		GENITIVE = "красного шарфа",
		DATIVE = "красному шарфу",
		ACCUSATIVE = "красный шарф",
		INSTRUMENTAL = "красным шарфом",
		PREPOSITIONAL = "красном шарфе",
	)

/obj/item/clothing/accessory/scarf/green
	name = "green scarf"
	icon_state = "greenscarf"

/// Six grammatical case forms for the green scarf.
/obj/item/clothing/accessory/scarf/green/get_ru_names()
	return alist(
		NOMINATIVE = "зелёный шарф",
		GENITIVE = "зелёного шарфа",
		DATIVE = "зелёному шарфу",
		ACCUSATIVE = "зелёный шарф",
		INSTRUMENTAL = "зелёным шарфом",
		PREPOSITIONAL = "зелёном шарфе",
	)

/obj/item/clothing/accessory/scarf/darkblue
	name = "dark blue scarf"
	icon_state = "darkbluescarf"

/// Six grammatical case forms for the dark blue scarf.
/obj/item/clothing/accessory/scarf/darkblue/get_ru_names()
	return alist(
		NOMINATIVE = "тёмно-синий шарф",
		GENITIVE = "тёмно-синего шарфа",
		DATIVE = "тёмно-синему шарфу",
		ACCUSATIVE = "тёмно-синий шарф",
		INSTRUMENTAL = "тёмно-синим шарфом",
		PREPOSITIONAL = "тёмно-синем шарфе",
	)

/obj/item/clothing/accessory/scarf/purple
	name = "purple scarf"
	icon_state = "purplescarf"

/// Six grammatical case forms for the purple scarf.
/obj/item/clothing/accessory/scarf/purple/get_ru_names()
	return alist(
		NOMINATIVE = "фиолетовый шарф",
		GENITIVE = "фиолетового шарфа",
		DATIVE = "фиолетовому шарфу",
		ACCUSATIVE = "фиолетовый шарф",
		INSTRUMENTAL = "фиолетовым шарфом",
		PREPOSITIONAL = "фиолетовом шарфе",
	)

/obj/item/clothing/accessory/scarf/yellow
	name = "yellow scarf"
	icon_state = "yellowscarf"

/// Six grammatical case forms for the yellow scarf.
/obj/item/clothing/accessory/scarf/yellow/get_ru_names()
	return alist(
		NOMINATIVE = "жёлтый шарф",
		GENITIVE = "жёлтого шарфа",
		DATIVE = "жёлтому шарфу",
		ACCUSATIVE = "жёлтый шарф",
		INSTRUMENTAL = "жёлтым шарфом",
		PREPOSITIONAL = "жёлтом шарфе",
	)

/obj/item/clothing/accessory/scarf/orange
	name = "orange scarf"
	icon_state = "orangescarf"

/// Six grammatical case forms for the orange scarf.
/obj/item/clothing/accessory/scarf/orange/get_ru_names()
	return alist(
		NOMINATIVE = "оранжевый шарф",
		GENITIVE = "оранжевого шарфа",
		DATIVE = "оранжевому шарфу",
		ACCUSATIVE = "оранжевый шарф",
		INSTRUMENTAL = "оранжевым шарфом",
		PREPOSITIONAL = "оранжевом шарфе",
	)

/obj/item/clothing/accessory/scarf/lightblue
	name = "light blue scarf"
	icon_state = "lightbluescarf"

/// Six grammatical case forms for the light blue scarf.
/obj/item/clothing/accessory/scarf/lightblue/get_ru_names()
	return alist(
		NOMINATIVE = "голубой шарф",
		GENITIVE = "голубого шарфа",
		DATIVE = "голубому шарфу",
		ACCUSATIVE = "голубой шарф",
		INSTRUMENTAL = "голубым шарфом",
		PREPOSITIONAL = "голубом шарфе",
	)

/obj/item/clothing/accessory/scarf/white
	name = "white scarf"
	icon_state = "whitescarf"

/// Six grammatical case forms for the white scarf.
/obj/item/clothing/accessory/scarf/white/get_ru_names()
	return alist(
		NOMINATIVE = "белый шарф",
		GENITIVE = "белого шарфа",
		DATIVE = "белому шарфу",
		ACCUSATIVE = "белый шарф",
		INSTRUMENTAL = "белым шарфом",
		PREPOSITIONAL = "белом шарфе",
	)

/obj/item/clothing/accessory/scarf/black
	name = "black scarf"
	icon_state = "blackscarf"

/// Six grammatical case forms for the black scarf.
/obj/item/clothing/accessory/scarf/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный шарф",
		GENITIVE = "чёрного шарфа",
		DATIVE = "чёрному шарфу",
		ACCUSATIVE = "чёрный шарф",
		INSTRUMENTAL = "чёрным шарфом",
		PREPOSITIONAL = "чёрном шарфе",
	)

/obj/item/clothing/accessory/scarf/zebra
	name = "zebra scarf"
	icon_state = "zebrascarf"

/// Six grammatical case forms for the zebra-patterned scarf.
/obj/item/clothing/accessory/scarf/zebra/get_ru_names()
	return alist(
		NOMINATIVE = "шарф с узором зебры",
		GENITIVE = "шарфа с узором зебры",
		DATIVE = "шарфу с узором зебры",
		ACCUSATIVE = "шарф с узором зебры",
		INSTRUMENTAL = "шарфом с узором зебры",
		PREPOSITIONAL = "шарфе с узором зебры",
	)

/obj/item/clothing/accessory/scarf/christmas
	name = "christmas scarf"
	icon_state = "christmasscarf"

/// Six grammatical case forms for the Christmas scarf.
/obj/item/clothing/accessory/scarf/christmas/get_ru_names()
	return alist(
		NOMINATIVE = "рождественский шарф",
		GENITIVE = "рождественского шарфа",
		DATIVE = "рождественскому шарфу",
		ACCUSATIVE = "рождественский шарф",
		INSTRUMENTAL = "рождественским шарфом",
		PREPOSITIONAL = "рождественском шарфе",
	)

//The three following scarves don't have the scarf subtype
//This is because Ian can equip anything from that subtype
//However, these 3 don't have corgi versions of their sprites
/obj/item/clothing/accessory/stripedredscarf
	name = "striped red scarf"
	desc = "Стильный шарф. Идеальный зимний аксессуар для ценителей моды и тех, кто не выносит холодного ветра."
	icon_state = "stripedredscarf"

/// Six grammatical case forms for the striped red scarf.
/obj/item/clothing/accessory/stripedredscarf/get_ru_names()
	return alist(
		NOMINATIVE = "красный полосатый шарф",
		GENITIVE = "красного полосатого шарфа",
		DATIVE = "красному полосатому шарфу",
		ACCUSATIVE = "красный полосатый шарф",
		INSTRUMENTAL = "красным полосатым шарфом",
		PREPOSITIONAL = "красном полосатом шарфе",
	)

/obj/item/clothing/accessory/stripedgreenscarf
	name = "striped green scarf"
	desc = "Стильный шарф. Идеальный зимний аксессуар для ценителей моды и тех, кто не выносит холодного ветра."
	icon_state = "stripedgreenscarf"

/// Six grammatical case forms for the striped green scarf.
/obj/item/clothing/accessory/stripedgreenscarf/get_ru_names()
	return alist(
		NOMINATIVE = "зелёный полосатый шарф",
		GENITIVE = "зелёного полосатого шарфа",
		DATIVE = "зелёному полосатому шарфу",
		ACCUSATIVE = "зелёный полосатый шарф",
		INSTRUMENTAL = "зелёным полосатым шарфом",
		PREPOSITIONAL = "зелёном полосатом шарфе",
	)

/obj/item/clothing/accessory/stripedbluescarf
	name = "striped blue scarf"
	desc = "Стильный шарф. Идеальный зимний аксессуар для ценителей моды и тех, кто не выносит холодного ветра."
	icon_state = "stripedbluescarf"

/// Six grammatical case forms for the striped blue scarf.
/obj/item/clothing/accessory/stripedbluescarf/get_ru_names()
	return alist(
		NOMINATIVE = "синий полосатый шарф",
		GENITIVE = "синего полосатого шарфа",
		DATIVE = "синему полосатому шарфу",
		ACCUSATIVE = "синий полосатый шарф",
		INSTRUMENTAL = "синим полосатым шарфом",
		PREPOSITIONAL = "синем полосатом шарфе",
	)

//Necklaces
/obj/item/clothing/accessory/necklace
	name = "necklace"
	desc = "A simple necklace."
	icon_state = "necklace"
	item_state = "necklace"

/obj/item/clothing/accessory/necklace/dope
	name = "gold necklace"
	desc = "Damn, it feels good to be a gangster."
	icon_state = "bling"
	item_state = "bling"

/obj/item/clothing/accessory/necklace/skullcodpiece
	name = "skull codpiece"
	desc = "Украшение в виде черепа, которое предназначено для защиты самого важного в жизни."
	icon_state = "skull"
	item_state = "skull"
	armor = list(MELEE = 5, BULLET = 5, LASER = 5, ENERGY = 5, BOMB = 10, BIO = 10, FIRE = 0, ACID = 15)
	allow_duplicates = FALSE

/obj/item/clothing/accessory/necklace/skullcodpiece/get_ru_names()
	return alist(
		NOMINATIVE = "костяной гульфик",
		GENITIVE = "костяного гульфика",
		DATIVE = "костяному гульфику",
		ACCUSATIVE = "костяной гульфик",
		INSTRUMENTAL = "костяным гульфиком",
		PREPOSITIONAL = "костяном гульфике",
	)

/obj/item/clothing/accessory/necklace/talisman
	name = "bone talisman"
	desc = "Талисман охотника — многие верят, что он дарует защиту от старых богов тем, кто его носит."
	icon_state = "talisman"
	item_state = "talisman"
	armor = list(MELEE = 5, BULLET = 5, LASER = 5, ENERGY = 5, BOMB = 10, BIO = 10, FIRE = 0, ACID = 15)
	allow_duplicates = FALSE

/obj/item/clothing/accessory/necklace/talisman/get_ru_names()
	return alist(
		NOMINATIVE = "костяной талисман",
		GENITIVE = "костяного талисмана",
		DATIVE = "костяному талисману",
		ACCUSATIVE = "костяной талисман",
		INSTRUMENTAL = "костяным талисманом",
		PREPOSITIONAL = "костяном талисмане",
	)

/obj/item/clothing/accessory/necklace/locket
	name = "gold locket"
	desc = "A gold locket that seems to have space for a photo within."
	icon_state = "locket"
	item_state = "locket"
	/// Item inside locket.
	var/obj/item/held_item

/obj/item/clothing/accessory/necklace/locket/Destroy()
	QDEL_NULL(held_item)
	return ..()

/obj/item/clothing/accessory/necklace/locket/attack_self(mob/user)
	. = ..()
	if(.)
		return .

	up = !up
	update_icon(UPDATE_ICON_STATE)
	to_chat(user, span_notice("You flip [src] [up ? "open": "closed"][held_item ? " and [held_item] falls out!" : "."]"))
	if(up && held_item)
		held_item.forceMove(drop_location())
		held_item = null

/obj/item/clothing/accessory/necklace/locket/update_icon_state()
	icon_state = "[replacetext("[icon_state]", "_open", "")][up ? "_open" : ""]"

/obj/item/clothing/accessory/necklace/locket/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/paper) || istype(I, /obj/item/photo))
		add_fingerprint(user)
		if(!up)
			to_chat(user, span_warning("You have to open [src] first."))
			return ATTACK_CHAIN_PROCEED
		if(held_item)
			to_chat(user, span_warning("The [name] already has something inside it."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		held_item = I
		to_chat(user, span_notice("You slip [I] into [src]."))
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/clothing/accessory/ntrjacket
	name = "black light jacket"
	desc = "For the formidable guardians of work procedures. Looks like it can clip on to a uniform."
	icon_state = "jacket_ntrf"
	item_state = "jacket_ntrf"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

//Cowboy Shirts
/obj/item/clothing/accessory/cowboyshirt
	name = "black cowboy shirt"
	desc = "For a real western look. Looks like it can clip on to a uniform."
	icon_state = "cowboyshirt"
	item_state = "cowboyshirt"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/cowboyshirt/short_sleeved
	name = "shortsleeved black cowboy shirt"
	desc = "For when it's a hot day in the west. Looks like it can clip on to a uniform."
	icon_state = "cowboyshirt_s"
	item_state = "cowboyshirt_s"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/cowboyshirt/white
	name = "white cowboy shirt"
	desc = "For the rancher in us all. Looks like it can clip on to a uniform."
	icon_state = "cowboyshirt_white"
	item_state = "cowboyshirt_white"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/cowboyshirt/white/short_sleeved
	name = "short sleeved white cowboy shirt"
	desc = "Best for midday cattle tending. Looks like it can clip on to a uniform."
	icon_state = "cowboyshirt_whites"
	item_state = "cowboyshirt_whites"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/cowboyshirt/pink
	name = "pink cowboy shirt"
	desc = "For only the manliest of men, or girliest of girls. Looks like it can clip on to a uniform."
	icon_state = "cowboyshirt_pink"
	item_state = "cowboyshirt_pink"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/cowboyshirt/pink/short_sleeved
	name = "short sleeved pink cowboy shirt"
	desc = "For a real buckle bunny. Looks like it can clip on to a uniform."
	icon_state = "cowboyshirt_pinks"
	item_state = "cowboyshirt_pinks"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/cowboyshirt/navy
	name = "navy cowboy shirt"
	desc = "Now yer a real cowboy. Looks like it can clip on to a uniform."
	icon_state = "cowboyshirt_navy"
	item_state = "cowboyshirt_navy"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/cowboyshirt/navy/short_sleeved
	name = "short sleeved navy cowboy shirt"
	desc = "Sometimes ya need to roll up your sleeves. Looks like it can clip on to a uniform."
	icon_state = "cowboyshirt_navys"
	item_state = "cowboyshirt_navys"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/cowboyshirt/red
	name = "red cowboy shirt"
	desc = "It's high noon. Looks like it can clip on to a uniform."
	icon_state = "cowboyshirt_red"
	item_state = "cowboyshirt_red"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/cowboyshirt/red/short_sleeved
	name = "short sleeved red cowboy shirt"
	desc = "Life on the open range is quite dangeorus, you never know what to expect. Looks like it can clip on to a uniform."
	icon_state = "cowboyshirt_reds"
	item_state = "cowboyshirt_reds"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/corset
	name = "black corset"
	desc = "A black corset for those fancy nights out."
	icon_state = "corset"
	item_state = "corset"

/obj/item/clothing/accessory/corset/red
	name = "red corset"
	desc = "A red corset those fancy nights out."
	icon_state = "corset_red"
	item_state = "corset_red"

/obj/item/clothing/accessory/corset/blue
	name = "blue corset"
	desc = "A blue corset for those fancy nights out."
	icon_state = "corset_blue"
	item_state = "corset_blue"

/obj/item/clothing/accessory/petcollar
	name = "pet collar"
	desc = "Последняя новинка моды для Ваших любимых питомцев!"
	icon_state = "petcollar"
	actions_types = list(/datum/action/item_action/accessory/petcollar)
	var/tagname = null
	var/obj/item/card/id/access_id

/// Retains a custom collar name or tag unless explicit instance forms are supplied.
/obj/item/clothing/accessory/petcollar/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Default six case forms for an unnamed pet collar.
/obj/item/clothing/accessory/petcollar/get_ru_names()
	return alist(
		NOMINATIVE = "ошейник для питомца",
		GENITIVE = "ошейника для питомца",
		DATIVE = "ошейнику для питомца",
		ACCUSATIVE = "ошейник для питомца",
		INSTRUMENTAL = "ошейником для питомца",
		PREPOSITIONAL = "ошейнике для питомца",
	)

/obj/item/clothing/accessory/petcollar/Destroy()
	QDEL_NULL(access_id)
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/clothing/accessory/petcollar/proc/remove_id(mob/living/user)
	if(access_id)
		to_chat(user, span_notice("You unclip \the [access_id] from \the [src]."))
		access_id.forceMove(get_turf(user))
		user.put_in_hands(access_id)
		access_id = null
		return
	to_chat(user, span_notice("There is no ID card in \the [src]."))

/obj/item/clothing/accessory/petcollar/attack_self(mob/user)
	. = ..()
	if(.)
		return .
	remove_id(user)

/obj/item/clothing/accessory/petcollar/attackby(obj/item/I, mob/user, params)
	if(is_pen(I))
		if(istype(loc, /obj/item/clothing/under))
			return ..()
		var/new_tag = tgui_input_text(user, "Would you like to change the name on the tag?", "Name your new pet", tagname ? tagname : "Spot", MAX_NAME_LEN)
		if(!isnull(new_tag))
			update_appearance(UPDATE_NAME)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(is_id_card(I))
		add_fingerprint(user)
		if(access_id)
			to_chat(user, span_notice("There is already [access_id] clipped onto [src]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		access_id = I
		to_chat(user, span_notice("The [I.name] clips onto [src] snugly."))
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/clothing/accessory/petcollar/update_name(updates = ALL)
	. = ..()
	name = "[initial(name)][tagname ? " - [tagname]" : ""]"

/obj/item/clothing/accessory/petcollar/GetAccess()
	return access_id ? access_id.GetAccess() : ..()

/obj/item/clothing/accessory/petcollar/GetID()
	return access_id ? access_id : ..()

/obj/item/clothing/accessory/petcollar/examine(mob/user)
	. = ..()
	if(access_id)
		. += span_notice("There is [icon2html(access_id, user)] \a [access_id] clipped onto it.")

/obj/item/clothing/accessory/petcollar/equipped(mob/living/simple_animal/user, slot, initial = FALSE)
	. = ..()

	if(istype(user))
		START_PROCESSING(SSobj, src)

/obj/item/clothing/accessory/petcollar/dropped(mob/living/simple_animal/user, slot, silent = FALSE)
	STOP_PROCESSING(SSobj, src)
	. = ..()

/obj/item/clothing/accessory/petcollar/process()
	var/mob/living/simple_animal/M = loc
	// if it wasn't intentionally unequipped but isn't being worn, possibly gibbed
	if(istype(M) && src == M.pcollar && M.stat != DEAD)
		return
	var/announce_channel = PUB_FREQ			// Channel toggler for mobs, who dies in specific locations.
	var/area/t = get_area(M)
	if(M.z == level_name_to_num(RAMSS_TAIPAN))
		announce_channel = SYND_TAIPAN_FREQ		// Taipan channel for Руж.
	else if(istype(t, /area/centcom))
		announce_channel = ERT_FREQ	// For animals who dare to infiltrate CC.
	else if(istype(t, /area/centcom/syndicate_base) || istype(t, /area/shuttle/syndicate_elite) || istype(t, /area/shuttle/syndicate_sit))
		announce_channel = SYNDTEAM_FREQ		// Just to be sure ...
	else if(istype(t, /area/centcom/ninja))
		announce_channel = NINJA_FREQ	// Even ninja may have a little pet.
	else if(istype(t, /area/centcom/ussp))
		announce_channel = SOV_FREQ			// MISHA, FU!
	else if((M.z == level_name_to_num(CENTCOMM) || z == level_name_to_num(ADMIN_ZONE)) && SSticker.current_state != GAME_STATE_FINISHED)
		radio_announce("[M] подверг[GEND_SYA_AS_OS_IS(M)] вандализму в космосе", "Оповещение о смерти [M]", PUB_FREQ, src)	// For the rest of CC map locations like Abductors UFO, Vox home or TSF home.
		STOP_PROCESSING(SSobj, src)
		return
	radio_announce("[M] подверг[GEND_SYA_AS_OS_IS(M)] вандализму в [t.name]!", "Оповещение о смерти [M]", announce_channel, src)
	STOP_PROCESSING(SSobj, src)

/proc/accessory_list(obj/item/clothing/under/uniform)
	if(!istype(uniform) || !LAZYLEN(uniform.accessories))
		return
	var/list/A = uniform.accessories
	var/total = A.len
	if(total == 1)
		return "[A[1]]"
	else if(total == 2)
		return "[A[1]] и [A[2]]"
	else
		var/output = ""
		var/index = 1
		var/comma_text = ", "
		while(index < total)
			output += "[A[index]][comma_text]"
			index++

		return "[output]и [A[index]]"

/obj/item/clothing/accessory/medal/smile
	name = "smiling pin"
	desc = "Позолоченный значок с улыбающейся рожецей. Символ невиданной гордости самим собой!"
	icon_state = "smile"
	materials = list(MAT_METAL = 300, MAT_GOLD = 200)
	w_class = WEIGHT_CLASS_TINY

/obj/item/clothing/accessory/medal/smile/attack_self(mob/user)
	. = ..()
	if(.)
		return .
	if(prob(5))
		user.emote("smile")

/obj/item/clothing/accessory/medal/smile/examine(mob/user)
	. = ..()
	user.emote("smile")

/obj/item/clothing/accessory/wristwatch
	name = "wrist watch"
	desc = "Недорогие наручные часы. Показывают текущее время."
	icon_state = "wristwatch"
	actions_types = list(/datum/action/item_action/watch_time)
	COOLDOWN_DECLARE(watch_time_cooldown)

/obj/item/clothing/accessory/wristwatch/get_ru_names()
	return alist(
		NOMINATIVE = "наручные часы",
		GENITIVE = "наручных часов",
		DATIVE = "наручным часам",
		ACCUSATIVE = "наручные часы",
		INSTRUMENTAL = "наручными часами",
		PREPOSITIONAL = "наручных часах",
	)

/obj/item/clothing/accessory/wristwatch/attack_self(mob/user)
	. = ..()
	if(.)
		return .
	ui_action_click(user, null, TRUE)

/obj/item/clothing/accessory/wristwatch/ui_action_click(mob/user, datum/action/action, state)
	watch_time(user)

/obj/item/clothing/accessory/wristwatch/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot == ITEM_SLOT_ACCESSORY)
		return TRUE

/obj/item/clothing/accessory/wristwatch/proc/watch_time(mob/user)
	if(!COOLDOWN_FINISHED(src, watch_time_cooldown))
		return
	user.custom_emote(EMOTE_VISIBLE, "смотрит на часы")
	to_chat(span_notice("Текущее время: [station_time_timestamp()]"))
	COOLDOWN_START(src, watch_time_cooldown, 15 SECONDS)
