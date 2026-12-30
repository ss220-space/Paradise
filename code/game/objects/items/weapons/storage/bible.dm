/obj/item/storage/bible
	name = "bible"
	desc = "Многократно прислоняйте к голове."
	gender = FEMALE
	lefthand_file = 'icons/mob/inhands/chaplain_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/chaplain_righthand.dmi'
	icon = 'icons/obj/library.dmi'
	icon_state ="bible"
	throw_speed = 1
	throw_range = 5
	resistance_flags = FIRE_PROOF
	drop_sound = 'sound/items/handling/drop/book_drop.ogg'
	pickup_sound =  'sound/items/handling/pickup/book_pickup.ogg'
	var/mob/affecting = null
	var/deity_name = "Господь-Бог"
	/// Is the sprite of this bible customisable
	var/customisable = FALSE
	var/god_punishment = 0 //used for diffrent abuse with bible (healing self is one of them)
	var/last_used = 0
	var/has_antimagic = TRUE
	/// If TRUE the bible is tracked as an antagonist critical item.
	var/tracks_critical_item = TRUE

	/// Associative list of accociative lists of bible variants, used for the radial menu
	var/static/list/bible_variants = list(
		"Библия" =				list("state" = "bible",		 			"inhand" = "bible"),
		"Коран" =				list("state" = "bible_koran",		 	"inhand" = "koran"),
		"Скрапбук" =			list("state" = "bible_scrapbook",	 	"inhand" = "scrapbook"),
		"Крипер" =				list("state" = "bible_creeper",	 		"inhand" = "creeper"),
		"Белая Библия" =		list("state" = "bible_white",		 	"inhand" = "white"),
		"Благодатный огонь" =	list("state" = "bible_holylight",	 	"inhand" = "somebiblebook"),
		"Красная обложка" =		list("state" = "bible_atheist",	  		"inhand" = "atheist"),
		"Том" =					list("state" = "bible_tome",		  	"inhand" = "somebiblebook"),
		"Король в Жёлтом" = 	list("state" = "bible_kingyellow",  	"inhand" = "kingyellow"),
		"Итакуа" =				list("state" = "bible_ithaqua",	  		"inhand" = "ithaqua"),
		"Саентология" =			list("state" = "bible_scientology", 	"inhand" = "scientology"),
		"Плавленная Библия" =	list("state" = "bible_melted",	  		"inhand" = "melted"),
		"Некрономикон" =	 	list("state" = "bible_necronomicon",	"inhand" = "necronomicon"),
		"Грин текст" =			list("state" = "bible_greentext",	  	"inhand" = "greentext"),
)

/obj/item/storage/bible/get_ru_names()
	return alist(
		NOMINATIVE = "Библия",
		GENITIVE = "Библии",
		DATIVE = "Библии",
		ACCUSATIVE = "Библию",
		INSTRUMENTAL = "Библией",
		PREPOSITIONAL = "Библии",
	)

/obj/item/storage/bible/Initialize(mapload)
	. = ..()
	if(tracks_critical_item)
		AddElement(/datum/element/antagonist_critical_item)

/obj/item/storage/bible/copy
	has_antimagic = FALSE
	tracks_critical_item = FALSE

/obj/item/storage/bible/ComponentInitialize()
	. = ..()
	if(!has_antimagic)
		return
	AddComponent(/datum/component/anti_magic, MAGIC_RESISTANCE_HOLY, inventory_flags = ITEM_SLOT_HANDS)

/obj/item/storage/bible/proc/bless_bible()
	if(has_antimagic)
		return
	AddComponent(/datum/component/anti_magic, \
		antimagic_flags = MAGIC_RESISTANCE_HOLY, \
		inventory_flags = ITEM_SLOT_HANDS, \
		charges = 2, \
		expiration = CALLBACK(src, PROC_REF(expire_antimagic)) \
	)
	has_antimagic = TRUE

/// When the plant our gene is hosted in is drained of all of its anti-magic charges.
/obj/item/storage/bible/proc/expire_antimagic(mob/user)
	to_chat(user, span_warning("[src] rapidly turns into ash!"))
	new /obj/effect/decal/cleanable/ash(drop_location())
	qdel(src)

/obj/item/storage/bible/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] смотр[PLUR_IT_YAT(user)] в [declent_ru(ACCUSATIVE)] и пыта[PLUR_ET_YUT(user)]ся превзойти собственное понимание Вселенной!"))
	user.dust()
	return OBLITERATION

/obj/item/storage/bible/fart_act(mob/living/user)
	if(QDELETED(user) || user.stat == DEAD)
		return FALSE
	user.visible_message(span_danger("[user] перд[PLUR_IT_YAT(user)] на [declent_ru(ACCUSATIVE)]!"))
	user.visible_message(span_userdanger("Загадочная сила поражает [user]!"))
	user.suiciding = TRUE
	do_sparks(3, TRUE, user)
	user.gib()
	return TRUE // Don't run the fart emote

/obj/item/storage/bible/booze

/obj/item/storage/bible/booze/get_ru_names()
	return alist(
		NOMINATIVE = "Библия",
		GENITIVE = "Библии",
		DATIVE = "Библии",
		ACCUSATIVE = "Библию",
		INSTRUMENTAL = "Библией",
		PREPOSITIONAL = "Библии",
	)

/obj/item/storage/bible/booze/populate_contents()
	new /obj/item/reagent_containers/cup/soda_cans/beer(src)
	new /obj/item/reagent_containers/cup/soda_cans/beer(src)
	new /obj/item/stack/spacecash(src)
	new /obj/item/stack/spacecash(src)
	new /obj/item/stack/spacecash(src)

//BS12 EDIT
// All cult functionality moved to Null Rod
/obj/item/storage/bible/proc/bless(mob/living/carbon/M)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		var/heal_amt = 10
		var/should_update_health = FALSE
		var/update_damage_icon = NONE
		for(var/obj/item/organ/external/affecting as anything in H.bodyparts)
			var/brute_was = affecting.brute_dam
			var/burn_was = affecting.burn_dam
			update_damage_icon |= affecting.heal_damage(heal_amt, heal_amt, updating_health = FALSE)
			if(affecting.brute_dam != brute_was || affecting.burn_dam != burn_was)
				should_update_health = TRUE
		if(should_update_health)
			M.updatehealth("bless heal")
		if(update_damage_icon)
			M.UpdateDamageIcon()

/obj/item/storage/bible/proc/god_forgive()
	god_punishment = max(0, god_punishment - round((world.time - last_used) / (30 SECONDS))) //forgive 1 sin every 30 seconds
	last_used = world.time

/obj/item/storage/bible/attack(mob/living/carbon/human/target, mob/living/carbon/human/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED

	if(!ishuman(user) || is_monkeybasic(user))
		to_chat(user, span_warning("Вам не хватит проворности, чтобы это сделать!"))
		return .

	god_forgive()

	if(!user.mind || !HAS_MIND_TRAIT(user, TRAIT_HOLY))
		to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] начинает шипеть в ваших руках."))
		add_attack_logs(user, target, "Hit themselves with [src]")
		user.take_organ_damage(0, 10)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(HAS_TRAIT(user, TRAIT_CLUMSY) && prob(50))
		to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] вылетает из ваших рук и падает на вашу голову."))
		add_attack_logs(user, target, "Hit themselves with [src]")
		user.take_organ_damage(10)
		user.Paralyse(40 SECONDS)
		return ATTACK_CHAIN_BLOCKED_ALL

	add_attack_logs(user, target, "Hit with [src]")

	if(iscarbon(user))
		target.LAssailant = WEAKREF(user)
	else
		target.LAssailant = null

	if(target.stat == DEAD)
		target.visible_message(
			span_danger("[user] ударя[PLUR_ET_YUT(user)]  безжизненное тело [target] [declent_ru(INSTRUMENTAL)]."),
			span_warning("Вы ударяете безжизненное тело [target].")
		)
		playsound(loc, SFX_PUNCH, 25, TRUE, -1)
		return .|ATTACK_CHAIN_SUCCESS

	if(!ishuman(target))
		return .

	. |= ATTACK_CHAIN_SUCCESS

	if(prob(60))
		bless(target)
		if(user == target)
			target.visible_message(
				span_danger("[user] излечива[PLUR_ET_YUT(user)] себя с силой Бога \"[deity_name]\"!"),
				span_danger("Да поможет вам Бог \"[deity_name]\", да побудит он вас к исцелению!"),
			)
		else
			target.visible_message(
				span_danger("[user] излечива[PLUR_ET_YUT(user)] [target] с силой Бога \"[deity_name]\"!"),
				span_danger("Да поможет вам Бог \"[deity_name]\", да побудит он вас к исцелению!"),
			)
		playsound(loc, SFX_PUNCH, 25, TRUE, -1)
	else
		if(!istype(target.head, /obj/item/clothing/head/helmet))
			target.apply_damage(10, BRAIN)
			to_chat(target, span_warning("Вы ощущаете себя глупее, чем раньше."))
		if(user == target)
			target.visible_message(
				span_danger("[user] огрева[PLUR_ET_YUT(user)] себя [declent_ru(INSTRUMENTAL)] по голове!"),
				span_danger("Вы огреваете себя [declent_ru(INSTRUMENTAL)] по голове!"),
			)
		else
			target.visible_message(
				span_danger("[user] огрева[PLUR_ET_YUT(user)] [target] [declent_ru(INSTRUMENTAL)] по голове!"),
				span_danger("Вы огреваете [target] [declent_ru(INSTRUMENTAL)] по голове!"),
			)
		playsound(loc, SFX_PUNCH, 25, TRUE, -1)

	if(target == user)
		god_punishment++

	if(god_punishment == 5)
		to_chat(user, span_danger("<h1>Вы злоупотребляете покровительством Бога \"[deity_name]\", остановитесь и подумайте.</h1>"))
	else if(god_punishment > 5) //lets apply punishment AFTER heal
		user.electrocute_act(5, src, flags = SHOCK_NOGLOVES)
		user.apply_damage(65, BURN)
		user.Knockdown(10 SECONDS)
		to_chat(user, span_userdanger("Вы злоупотребили волей Бога и были за это наказаны!"))

/obj/item/storage/bible/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag)
		return

	if(isfloorturf(target))
		to_chat(user, span_notice("Вы ударяете пол [declent_ru(INSTRUMENTAL)]."))
		if(user.mind && HAS_MIND_TRAIT(user, TRAIT_HOLY))
			for(var/obj/O in target)
				O.cult_reveal()
	if(is_airlock(target))
		to_chat(user, span_notice("Вы ударяете шлюз [declent_ru(INSTRUMENTAL)]."))
		if(user.mind && HAS_MIND_TRAIT(user, TRAIT_HOLY))
			var/obj/airlock = target
			airlock.cult_reveal()

	var/obj/item/storage/bible/bible = astype(target, /obj/item/storage/bible/copy)

	if(bible && HAS_MIND_TRAIT(user, TRAIT_HOLY))
		bible.bless_bible()

	if(user.mind && HAS_MIND_TRAIT(user, TRAIT_HOLY) && target.reagents)
		add_holy_water(user, target)

/obj/item/storage/bible/proc/add_holy_water(mob/user, atom/target)
	if(target.reagents.has_reagent(/datum/reagent/water)) //blesses all the water in the holder
		to_chat(user, span_notice("Вы освящаете [target.declent_ru(GENITIVE)]."))
		var/water2holy = target.reagents.get_reagent_amount(/datum/reagent/water)
		target.reagents.del_reagent(/datum/reagent/water)
		target.reagents.add_reagent(/datum/reagent/holywater, water2holy)

	if(target.reagents.has_reagent(/datum/reagent/fuel/unholywater)) //yeah yeah, copy pasted code - sue me
		to_chat(user, span_notice("Вы очищаете [target.declent_ru(GENITIVE)]."))
		var/unholy2clean = target.reagents.get_reagent_amount(/datum/reagent/fuel/unholywater)
		target.reagents.del_reagent(/datum/reagent/fuel/unholywater)
		target.reagents.add_reagent(/datum/reagent/holywater, unholy2clean)

/obj/item/storage/bible/attack_self(mob/user)
	. = ..()
	if(!customisable || !(HAS_MIND_TRAIT(user, TRAIT_HOLY)))
		return

	var/list/skins = list()
	for(var/I in bible_variants)
		var/icons = bible_variants[I] // Get the accociated list
		var/image/bible_image = image('icons/obj/library.dmi', icon_state = icons["state"])
		skins[I] = bible_image

	var/choice = show_radial_menu(user, src, skins, null, 40, CALLBACK(src, PROC_REF(radial_check), user), TRUE)
	if(!choice || !radial_check(user))
		return
	var/choice_icons = bible_variants[choice]

	icon_state = choice_icons["state"]
	item_state = choice_icons["inhand"]
	customisable = FALSE

	SSblackbox.record_feedback("text", "religion_book", 1, "[choice]", 1)

	if(SSticker)
		SSticker.Bible_name = name
		SSticker.Bible_icon_state = icon_state
		SSticker.Bible_item_state = item_state

/obj/item/storage/bible/proc/radial_check(mob/user)
	if(!HAS_MIND_TRAIT(user, TRAIT_HOLY) || !ishuman(user))
		return FALSE
	var/mob/living/carbon/human/H = user
	if(!src || !H.is_type_in_hands(src) || H.incapacitated)
		return FALSE
	return TRUE
