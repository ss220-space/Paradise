/obj/structure/closet/crate/large
	name = "large crate"
	desc = "Тяжёлый деревянный ящик. Чтобы его вскрыть, понадобится лом."
	icon_state = "largecrate"
	base_icon_state = "largecrate"
	pass_flags_self = PASSSTRUCTURE
	material_drop = /obj/item/stack/sheet/wood
	material_drop_amount = 4
	integrity_failure = 0
	elevation = 22
	/// What animal type this crate contains
	var/animal_type

/obj/structure/closet/crate/large/get_ru_names()
	if(initial(name) != /obj/structure/closet/crate/large::name)
		return alist()
	return alist(
		NOMINATIVE = "большой ящик",
		GENITIVE = "большого ящика",
		DATIVE = "большому ящику",
		ACCUSATIVE = "большой ящик",
		INSTRUMENTAL = "большим ящиком",
		PREPOSITIONAL = "большом ящике",
	)

/obj/structure/closet/crate/large/Destroy()
	var/turf/current_turf = get_turf(src)
	for(var/atom/movable/thing as anything in contents)
		thing.forceMove(current_turf)
	return ..()

/obj/structure/closet/crate/large/add_debris_element()
	generate_debris_handler(DEBRIS_WOOD, -40, 5)

/obj/structure/closet/crate/large/update_overlays()
	. = ..()
	if(manifest)
		. += "manifest"

/obj/structure/closet/crate/large/attack_hand(mob/user, list/modifiers)
	add_fingerprint(user)
	if(manifest)
		tear_manifest(user)
	else
		to_chat(user, span_warning("Чтобы вскрыть ящик, нужен лом!"))

/obj/structure/closet/crate/large/crowbar_act(mob/living/user, obj/item/item)
	. = TRUE
	if(!item.use_tool(src, user, volume = item.tool_volume))
		return

	if(manifest)
		tear_manifest(user)

	if(!open(user))
		return FALSE

	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] вскрыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."),
		span_notice("Вы вскрываете [declent_ru(ACCUSATIVE)]."),
		span_hear("Слышен треск дерева."),
	)
	playsound(loc, 'sound/weapons/slashmiss.ogg', 75, TRUE)

	var/turf/current_turf = get_turf(src)
	for(var/i in 1 to material_drop_amount)
		new material_drop(src)

	for(var/atom/movable/thing as anything in contents)
		thing.forceMove(current_turf)

	if(animal_type)
		new animal_type(current_turf)

	qdel(src)

/obj/structure/closet/crate/large/attackby(obj/item/item, mob/user, params)
	if(user.a_intent != INTENT_HARM)
		attack_hand(user)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/structure/closet/crate/large/mule

/obj/structure/closet/crate/large/lisa
	icon_state = "lisacrate"
	animal_type = /mob/living/simple_animal/pet/dog/corgi/Lisa

/obj/structure/closet/crate/large/cow
	name = "cow crate"
	icon_state = "lisacrate"
	animal_type = /mob/living/simple_animal/cow

/obj/structure/closet/crate/large/cow/get_ru_names()
	return alist(
		NOMINATIVE = "ящик для коровы",
		GENITIVE = "ящика для коровы",
		DATIVE = "ящику для коровы",
		ACCUSATIVE = "ящик для коровы",
		INSTRUMENTAL = "ящиком для коровы",
		PREPOSITIONAL = "ящике для коровы",
	)

/obj/structure/closet/crate/large/goat
	name = "goat crate"
	icon_state = "lisacrate"
	animal_type = /mob/living/simple_animal/hostile/retaliate/goat

/obj/structure/closet/crate/large/goat/get_ru_names()
	return alist(
		NOMINATIVE = "ящик для козы",
		GENITIVE = "ящика для козы",
		DATIVE = "ящику для козы",
		ACCUSATIVE = "ящик для козы",
		INSTRUMENTAL = "ящиком для козы",
		PREPOSITIONAL = "ящике для козы",
	)

/obj/structure/closet/crate/large/cat
	name = "cat crate"
	icon_state = "lisacrate"
	animal_type = /mob/living/simple_animal/pet/cat

/obj/structure/closet/crate/large/cat/get_ru_names()
	return alist(
		NOMINATIVE = "ящик для кошки",
		GENITIVE = "ящика для кошки",
		DATIVE = "ящику для кошки",
		ACCUSATIVE = "ящик для кошки",
		INSTRUMENTAL = "ящиком для кошки",
		PREPOSITIONAL = "ящике для кошки",
	)

/obj/structure/closet/crate/large/chick
	name = "chicken crate"
	icon_state = "lisacrate"

/obj/structure/closet/crate/large/chick/get_ru_names()
	return alist(
		NOMINATIVE = "ящик для цыплёнка",
		GENITIVE = "ящика для цыплёнка",
		DATIVE = "ящику для цыплёнка",
		ACCUSATIVE = "ящик для цыплёнка",
		INSTRUMENTAL = "ящиком для цыплёнка",
		PREPOSITIONAL = "ящике для цыплёнка",
	)

/obj/structure/closet/crate/large/chick/crowbar_act(mob/living/user, obj/item/item)
	var/atom/current_turf = get_turf(src)
	. = ..()
	for(var/i in 1 to rand(4, 6))
		new /mob/living/simple_animal/chick(current_turf)

