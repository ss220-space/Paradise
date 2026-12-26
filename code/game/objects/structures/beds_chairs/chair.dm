/obj/structure/chair
	name = "chair"
	desc = "На этом сидят. По своей воле или по принуждению."
	icon = 'icons/obj/chairs.dmi'
	icon_state = "chair"
	can_buckle = TRUE
	buckle_lying = 0 // you sit in a chair, not lay
	max_integrity = 250
	integrity_failure = 25
	pull_push_slowdown = 1.5
	interaction_flags_click = NEED_HANDS | ALLOW_RESTING
	interaction_flags_mouse_drop = NEED_HANDS | ALLOW_RESTING
	var/buildstacktype = /obj/item/stack/sheet/metal
	var/buildstackamount = 1
	var/item_chair = /obj/item/chair // if null it can't be picked up
	var/movable = FALSE // For mobility checks
	var/propelled = FALSE // Check for fire-extinguisher-driven chairs
	var/comfort = 0.3
	var/flip_on_buckled_move = TRUE

/obj/structure/chair/get_ru_names()
	return alist(
		NOMINATIVE = "стул",
		GENITIVE = "стула",
		DATIVE = "стулу",
		ACCUSATIVE = "стул",
		INSTRUMENTAL = "стулом",
		PREPOSITIONAL = "стуле",
	)

/obj/structure/chair/narsie_act()
	if(prob(20))
		var/obj/structure/chair/wood/W = new/obj/structure/chair/wood(get_turf(src))
		W.setDir(dir)
		qdel(src)

/obj/structure/chair/ratvar_act()
	var/obj/structure/chair/brass/B = new(get_turf(src))
	B.setDir(dir)
	qdel(src)

/obj/structure/chair/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	. = ..()
	handle_rotation()
	if(flip_on_buckled_move && has_buckled_mobs() && item_chair)
		addtimer(CALLBACK(src, PROC_REF(flip_buckled_mobs)), 1)

/obj/structure/chair/proc/flip_buckled_mobs()
	var/flipped = TRUE
	for(var/mob/living/buckled_mob as anything in buckled_mobs)
		var/mob/living/carbon/carbon = buckled_mob
		if(istype(carbon) && carbon.handcuffed)
			flipped = FALSE
			continue
		buckled_mob.Weaken(1 SECONDS)
		unbuckle_mob(buckled_mob, force = TRUE)
	if(!flipped)
		return
	new item_chair(drop_location())
	qdel(src)

/obj/structure/chair/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/assembly/shock_kit))
		var/obj/item/assembly/shock_kit/shock_kit = I
		if(!shock_kit.status)
			to_chat(user, span_notice("[DECLENT_RU_CAP(shock_kit, NOMINATIVE)] ещё не готов к установке!"))
			return ATTACK_CHAIN_PROCEED
		if((loc == user && !user.can_unEquip(src)) || (I.loc == user && !user.can_unEquip(I)))
			return ..()
		if(loc == user)
			user.temporarily_remove_item_from_inventory(src)
		user.drop_transfer_item_to_loc(shock_kit, src)
		var/obj/structure/chair/e_chair/chair = new(loc, shock_kit)
		transfer_fingerprints_to(chair)
		chair.add_fingerprint(user)
		I.play_tool_sound(src)
		chair.setDir(dir)
		shock_kit.forceMove(chair)
		shock_kit.master = chair
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/chair/wrench_act(mob/user, obj/item/I)
	. = TRUE
	if(obj_flags & NODECONSTRUCT)
		to_chat(user, span_warning("Как ни старайся, вы не можете понять, как разобрать [declent_ru(ACCUSATIVE)]."))
		return
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	deconstruct(TRUE)

/obj/structure/chair/deconstruct()
	// If we have materials, and don't have the NOCONSTRUCT flag
	if(buildstacktype && (!(obj_flags & NODECONSTRUCT)))
		new buildstacktype(loc, buildstackamount)
	..()

/obj/structure/chair/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(over_object != user || !ishuman(user) || !item_chair || anchored || has_buckled_mobs())
		return

	if(flags & HOLOGRAM)
		to_chat(user, span_notice("Вы пытаетесь поднять [declent_ru(ACCUSATIVE)], но [declent_ru(NOMINATIVE)] исчезает!"))
		qdel(src)
		return

	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] хвата[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."),
		span_notice("Вы хватаете [declent_ru(ACCUSATIVE)]."),
	)

	var/new_chair = new item_chair(drop_location())
	transfer_fingerprints_to(new_chair)
	user.put_in_hands(new_chair, ignore_anim = FALSE)
	qdel(src)

/obj/structure/chair/attack_tk(mob/user)
	if(!anchored || has_buckled_mobs() || !isturf(user.loc))
		..()
	else
		rotate()

/obj/structure/chair/proc/handle_rotation(direction)
	handle_layer()
	if(has_buckled_mobs())
		for(var/mob/living/buckled_mob as anything in buckled_mobs)
			buckled_mob.setDir(dir)

/obj/structure/chair/proc/handle_layer()
	if(has_buckled_mobs() && dir == NORTH)
		layer = ABOVE_MOB_LAYER
	else
		layer = initial(layer)

/obj/structure/chair/post_buckle_mob(mob/living/target)
	handle_layer()

/obj/structure/chair/post_unbuckle_mob(mob/living/target)
	handle_layer()

/obj/structure/chair/setDir(newdir)
	. = ..()
	handle_rotation()

/obj/structure/chair/examine(mob/user)
	. = ..()
	. += span_notice("Вы можете <b>Alt-ЛКМ</b> по [declent_ru(DATIVE)] чтобы повернуть его.")

/obj/structure/chair/proc/rotate(mob/living/user)
	if(user)
		if(isobserver(user))
			if(!CONFIG_GET(flag/ghost_interaction))
				return FALSE
		else if(!isliving(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || !Adjacent(user))
			return FALSE

	setDir(turn(dir, 90))
	handle_rotation()
	return TRUE

/obj/structure/chair/click_alt(mob/living/user)
	rotate(user)
	return CLICK_ACTION_SUCCESS

// CHAIR TYPES

/obj/structure/chair/wood
	name = "wooden chair"
	desc = "Старое никогда не выходит из моды."
	icon_state = "wooden_chair"
	resistance_flags = FLAMMABLE
	max_integrity = 70
	buildstackamount = 3
	buildstacktype = /obj/item/stack/sheet/wood
	item_chair = /obj/item/chair/wood

/obj/structure/chair/wood/get_ru_names()
	return alist(
		NOMINATIVE = "деревянный стул",
		GENITIVE = "деревянного стула",
		DATIVE = "деревянному стулу",
		ACCUSATIVE = "деревянный стул",
		INSTRUMENTAL = "деревянным стулом",
		PREPOSITIONAL = "деревянном стуле",
	)

/obj/structure/chair/wood/narsie_act()
	return

/obj/structure/chair/wood/wings
	icon_state = "wooden_chair_wings"
	item_chair = /obj/item/chair/wood/wings

/obj/structure/chair/comfy
	name = "comfy chair"
	desc = "Выглядит уютно."
	icon_state = "comfychair"
	color = rgb(255, 255, 255)
	resistance_flags = FLAMMABLE
	max_integrity = 70
	buildstackamount = 2
	item_chair = null
	comfort = 0.6
	var/image/armrest = null
	flip_on_buckled_move = FALSE

/obj/structure/chair/comfy/get_ru_names()
	return alist(
		NOMINATIVE = "уютное кресло",
		GENITIVE = "уютного кресла",
		DATIVE = "уютному креслу",
		ACCUSATIVE = "уютное кресло",
		INSTRUMENTAL = "уютным креслом",
		PREPOSITIONAL = "уютном кресле",
	)

/obj/structure/chair/comfy/Initialize(mapload)
	armrest = GetArmrest()
	return ..()

/obj/structure/chair/comfy/proc/GetArmrest()
	var/mutable_appearance/comfy_armrest = mutable_appearance('icons/obj/chairs.dmi', "comfychair_armrest", ABOVE_MOB_LAYER, appearance_flags = KEEP_APART | RESET_COLOR)
	comfy_armrest.color = color
	return comfy_armrest

/obj/structure/chair/comfy/Destroy()
	QDEL_NULL(armrest)
	return ..()

/obj/structure/chair/comfy/post_buckle_mob(mob/living/target)
	. = ..()
	update_armrest()

/obj/structure/chair/comfy/post_unbuckle_mob(mob/living/target)
	. = ..()
	update_armrest()

/obj/structure/chair/comfy/proc/update_armrest()
	if(has_buckled_mobs())
		add_overlay(armrest)
	else
		cut_overlay(armrest)

/obj/structure/chair/comfy/brown
	color = COLOR_BROWNER_BROWN

/obj/structure/chair/comfy/red
	color = COLOR_DARK_RED

/obj/structure/chair/comfy/teal
	color = COLOR_DARK_CYAN

/obj/structure/chair/comfy/black
	color = COLOR_DARK

/obj/structure/chair/comfy/green
	color = COLOR_GREEN

/obj/structure/chair/comfy/purp
	color = COLOR_DARK_PURPLE

/obj/structure/chair/comfy/blue
	color = COLOR_COMMAND_BLUE

/obj/structure/chair/comfy/beige
	color = COLOR_BEIGE

/obj/structure/chair/comfy/lime
	color = COLOR_PALE_LIME

/obj/structure/chair/comfy/shuttle
	name = "shuttle seat"
	desc = "Удобное и надёжное кресло. Ремни выглядят прочнее — для более плавных полётов."
	icon_state = "shuttle_chair"
	anchored = TRUE

/obj/structure/chair/comfy/shuttle/get_ru_names()
	return alist(
		NOMINATIVE = "кресло шаттла",
		GENITIVE = "кресла шаттла",
		DATIVE = "креслу шаттла",
		ACCUSATIVE = "кресло шаттла",
		INSTRUMENTAL = "креслом шаттла",
		PREPOSITIONAL = "кресле шаттла",
	)

/obj/structure/chair/comfy/shuttle/GetArmrest()
	return mutable_appearance('icons/obj/chairs.dmi', "shuttle_chair_armrest", ABOVE_MOB_LAYER)

/obj/structure/chair/comfy/shuttle/dark
	icon_state = "shuttle_chair_dark"

/obj/structure/chair/comfy/shuttle/dark/GetArmrest()
	return mutable_appearance('icons/obj/chairs.dmi', "shuttle_chair_dark_armrest", ABOVE_MOB_LAYER)

/obj/structure/chair/office
	movable = TRUE
	item_chair = null
	pull_push_slowdown = 0.5
	flip_on_buckled_move = FALSE

/obj/structure/chair/office/Bump(atom/bumped_atom)
	. = ..()
	if(!propelled || !has_buckled_mobs())
		return .
	for(var/m in buckled_mobs)
		var/mob/living/buckled_mob = m
		unbuckle_mob(buckled_mob)
		buckled_mob.throw_at(bumped_atom, 3, propelled)
		buckled_mob.Weaken(12 SECONDS)
		buckled_mob.Stuttering(12 SECONDS)
		buckled_mob.take_organ_damage(10)
		playsound(loc, 'sound/weapons/punch1.ogg', 50, TRUE, -1)
		buckled_mob.visible_message(span_danger("[DECLENT_RU_CAP(buckled_mob, NOMINATIVE)] врезал[GEND_SYA_AS_OS_IS(buckled_mob)] в [bumped_atom.declent_ru(ACCUSATIVE)]!"))

/obj/structure/chair/office/light
	icon_state = "officechair_white"

/obj/structure/chair/office/dark
	icon_state = "officechair_dark"

/obj/structure/chair/barber
	icon_state = "barber_chair"
	item_chair = null
	anchored = TRUE

/obj/structure/chair/stool
	name = "stool"
	desc = "Приложите зад."
	icon_state = "stool"
	item_chair = /obj/item/chair/stool

/obj/structure/chair/stool/get_ru_names()
	return alist(
		NOMINATIVE = "табурет",
		GENITIVE = "табурета",
		DATIVE = "табурету",
		ACCUSATIVE = "табурет",
		INSTRUMENTAL = "табуретом",
		PREPOSITIONAL = "табурете",
	)

/obj/structure/chair/stool/post_buckle_mob(mob/living/target)
	target.add_offsets(type, z_add = 4)
	return ..()

/obj/structure/chair/stool/post_unbuckle_mob(mob/living/target)
	target.remove_offsets(type)
	return ..()

/obj/structure/chair/stool/bar
	name = "bar stool"
	desc = "На нём есть какие-то неприглядные пятна..."
	icon_state = "bar"
	item_chair = /obj/item/chair/stool/bar

/obj/structure/chair/stool/bar/get_ru_names()
	return alist(
		NOMINATIVE = "барный табурет",
		GENITIVE = "барного табурета",
		DATIVE = "барному табурету",
		ACCUSATIVE = "барный табурет",
		INSTRUMENTAL = "барным табуретом",
		PREPOSITIONAL = "барном табурете",
	)

/obj/structure/chair/stool/bar/post_buckle_mob(mob/living/target)
	target.add_offsets(type, z_add = 7)
	return ..()

/obj/structure/chair/stool/bar/dark
	icon_state = "bar_dark"
	item_chair = /obj/item/chair/stool/bar/dark

/obj/item/chair
	name = "chair"
	desc = "Неотъемлемый атрибут барной драки."
	icon = 'icons/obj/chairs.dmi'
	icon_state = "chair_toppled"
	item_state = "chair"
	lefthand_file = 'icons/mob/inhands/chairs_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/chairs_righthand.dmi'
	w_class = WEIGHT_CLASS_HUGE
	force = 8
	throwforce = 10
	throw_range = 3
	hitsound = 'sound/items/trayhit1.ogg'
	hit_reaction_chance = 50
	materials = list(MAT_METAL = 2000)
	var/break_chance = 5 //Likely hood of smashing the chair.
	var/obj/structure/chair/origin_type = /obj/structure/chair

/obj/item/chair/get_ru_names()
	return alist(
		NOMINATIVE = "стул",
		GENITIVE = "стула",
		DATIVE = "стулу",
		ACCUSATIVE = "стул",
		INSTRUMENTAL = "стулом",
		PREPOSITIONAL = "стуле",
	)

/obj/item/chair/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 3, _stamina_coefficient = 0.6, _parryable_attack_types = UNARMED_ATTACK, _parry_cooldown = (2 / 3) SECONDS ) // 0.666667 seconds for 60% uptime.

/obj/item/chair/stool
	name = "stool"
	icon_state = "stool_toppled"
	item_state = "stool"
	force = 10
	origin_type = /obj/structure/chair/stool
	break_chance = 0 //It's too sturdy.

/obj/item/chair/stool/get_ru_names()
	return alist(
		NOMINATIVE = "табурет",
		GENITIVE = "табурета",
		DATIVE = "табурету",
		ACCUSATIVE = "табурет",
		INSTRUMENTAL = "табуретом",
		PREPOSITIONAL = "табурете",
	)

/obj/item/chair/stool/bar
	name = "bar stool"
	icon_state = "bar_toppled"
	item_state = "stool_bar"
	origin_type = /obj/structure/chair/stool/bar

/obj/item/chair/stool/bar/get_ru_names()
	return alist(
		NOMINATIVE = "барный табурет",
		GENITIVE = "барного табурета",
		DATIVE = "барному табурету",
		ACCUSATIVE = "барный табурет",
		INSTRUMENTAL = "барным табуретом",
		PREPOSITIONAL = "барном табурете",
	)

/obj/item/chair/stool/bar/dark
	icon_state = "bar_toppled_dark"
	item_state = "stool_bar_dark"
	origin_type = /obj/structure/chair/stool/bar/dark

/obj/item/chair/attack_self(mob/user)
	plant(user)

/obj/item/chair/proc/plant(mob/user)
	if(QDELETED(src))
		return
	var/turf/T = get_turf(loc)
	if(density || isopenspaceturf(T))
		to_chat(user, span_warning("Чтобы это поставить, нужна земля!"))
		return

	for(var/obj/A in get_turf(T))
		if(istype(A, /obj/structure/chair))
			user.balloon_alert(user, "нет места!")
			return

	user.visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] став[PLUR_IT_YAT(user)] [declent_ru(ACCUSATIVE)] на место."), span_notice("Вы ставите [declent_ru(ACCUSATIVE)] на место."))
	var/obj/structure/chair/C = new origin_type(get_turf(loc))
	transfer_fingerprints_to(C)
	C.setDir(dir)
	qdel(src)

/obj/item/chair/proc/smash()
	var/stack_type = initial(origin_type.buildstacktype)
	if(!stack_type)
		return FALSE
	. = TRUE
	var/remaining_mats = initial(origin_type.buildstackamount)
	remaining_mats-- //Part of the chair was rendered completely unusable. It magically dissapears. Maybe make some dirt?
	if(remaining_mats)
		for(var/M=1 to remaining_mats)
			new stack_type(get_turf(loc))
	qdel(src)

/obj/item/chair/attack(mob/living/carbon/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !prob(break_chance))
		return .
	user.visible_message(span_combatdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] разбива[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] вдребезги о [target.declent_ru(ACCUSATIVE)]."))
	if(iscarbon(target) && target.health < target.maxHealth * 0.5)
		target.Knockdown(8 SECONDS)
		target.Stuttering(12 SECONDS)
		playsound(loc, 'sound/weapons/punch1.ogg', 50, TRUE, -1)
	if(smash())
		. |= ATTACK_CHAIN_BLOCKED_ALL

/obj/item/chair/attack_obj(obj/object, mob/living/user, params)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !prob(break_chance))
		return .
	user.visible_message(span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] разбива[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]  вдребезги о [object.declent_ru(ACCUSATIVE)]."))
	if(smash())
		. |= ATTACK_CHAIN_BLOCKED_ALL

/obj/item/chair/wood
	name = "wooden chair"
	icon_state = "wooden_chair_toppled"
	item_state = "woodenchair"
	resistance_flags = FLAMMABLE
	max_integrity = 70
	hitsound = 'sound/weapons/genhit1.ogg'
	origin_type = /obj/structure/chair/wood
	materials = null
	break_chance = 50

/obj/item/chair/wood/get_ru_names()
	return alist(
		NOMINATIVE = "деревянный стул",
		GENITIVE = "деревянного стула",
		DATIVE = "деревянному стулу",
		ACCUSATIVE = "деревянный стул",
		INSTRUMENTAL = "деревянным стулом",
		PREPOSITIONAL = "деревянном стуле",
	)

/obj/item/chair/wood/narsie_act()
	return

/obj/item/chair/wood/wings
	icon_state = "wooden_chair_wings_toppled"
	origin_type = /obj/structure/chair/wood/wings

// Brass chair
/obj/structure/chair/brass
	name = "brass chair"
	desc = "Вращающийся стул из латуни. Выглядит неудобным."
	icon_state = "brass_chair"
	max_integrity = 150
	buildstacktype = /obj/item/stack/sheet/brass
	item_chair = null
	comfort = 0.2
	var/turns = 0
	flip_on_buckled_move = FALSE

/obj/structure/chair/brass/get_ru_names()
	return alist(
		NOMINATIVE = "латунное кресло",
		GENITIVE = "латунного кресла",
		DATIVE = "латунному креслу",
		ACCUSATIVE = "латунное кресло",
		INSTRUMENTAL = "латунным креслом",
		PREPOSITIONAL = "латунном кресле",
	)

/obj/structure/chair/brass/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	. = ..()

/obj/structure/chair/brass/process()
	setDir(turn(dir, -90))
	playsound(src, 'sound/effects/servostep.ogg', 50, FALSE)
	turns++
	if(turns >= 8)
		STOP_PROCESSING(SSfastprocess, src)

/obj/structure/chair/brass/ratvar_act()
	return

/obj/structure/chair/brass/click_alt(mob/living/user)
	add_fingerprint(user)
	turns = 0
	if(!(datum_flags & DF_ISPROCESSING))
		user.visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] раскручива[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)], и ратварская технология заставляет его вращаться ВЕЧНО."), \
		span_notice("Автоматические вращающиеся стулья. Вершина ратварской технологии."))
		START_PROCESSING(SSfastprocess, src)
	else
		user.visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] останавлива[PLUR_ET_YUT(user)] неконтролируемое вращение [declent_ru(GENITIVE)]."), \
		span_notice("Вы хватаете [declent_ru(ACCUSATIVE)] и останавливаете его бешеное вращение."))
		STOP_PROCESSING(SSfastprocess, src)
	return CLICK_ACTION_SUCCESS

/obj/structure/chair/brass/fake
	desc = "Вращающийся стул из латуни. Выглядит неудобным. Совсем не магия!"
	buildstacktype = /obj/item/stack/sheet/brass_fake

/obj/structure/chair/comfy/abductor
	name = "alien chair"
	desc = "Инопланетный стул. Выглядит странно, но удобно."
	icon_state = "alien_chair"
	anchored = TRUE
	max_integrity = 375
	buildstacktype = /obj/item/stack/sheet/mineral/abductor

/obj/structure/chair/comfy/abductor/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетное кресло",
		GENITIVE = "инопланетного кресла",
		DATIVE = "инопланетному креслу",
		ACCUSATIVE = "инопланетное кресло",
		INSTRUMENTAL = "инопланетным креслом",
		PREPOSITIONAL = "инопланетном кресле",
	)

/obj/structure/chair/comfy/abductor/GetArmrest()
	return mutable_appearance('icons/obj/chairs.dmi', "alien_chair_armrest", ABOVE_MOB_LAYER)

/obj/structure/chair/comfy/mouse
	name = "Кресло Господина Мышкина"
	desc = "Очень дорогое красное кресло из натуральной кожи. Сделано специально по заказу Господина Мышкина."
	icon_state = "mouse_chair"
	anchored = TRUE
	max_integrity = 375
	buildstacktype = null

/obj/structure/chair/comfy/mouse/get_ru_names()
	return alist(
		NOMINATIVE = "кресло господина Мышкина",
		GENITIVE = "кресла господина Мышкина",
		DATIVE = "креслу господина Мышкина",
		ACCUSATIVE = "кресло господина Мышкина",
		INSTRUMENTAL = "креслом господина Мышкина",
		PREPOSITIONAL = "кресле господина Мышкина",
	)

/obj/structure/chair/comfy/mouse/GetArmrest()
	return mutable_appearance('icons/obj/chairs.dmi', "mouse_chair_armrest")

/obj/structure/chair/comfy/mouse/is_buckle_possible(mob/living/target, mob/living/user, force, check_loc)
	. = ..()
	if(!istype(target, /mob/living/simple_animal/mouse/wooly/rep))
		target.visible_message(
			span_warning("[DECLENT_RU_CAP(target, NOMINATIVE)] слишком велик для [declent_ru(GENITIVE)]!"),
			span_userdanger("[DECLENT_RU_CAP(src, NOMINATIVE)] слишком мало для вас!"),
		)
		return FALSE

/obj/structure/chair/comfy/mouse/wrench_act(mob/user, obj/item/I)
	. = TRUE
	to_chat(user, span_warning("Вы не можете осмелиться разобрать это дорогущее кресло!"))
	return
