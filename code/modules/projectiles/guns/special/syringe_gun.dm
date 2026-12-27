/obj/item/gun/syringe
	name = "syringe gun"
	desc = "A spring loaded rifle designed to fit syringes, used to incapacitate unruly patients from a distance."
	icon_state = "syringegun"
	item_state = "syringegun"
	origin_tech = "combat=2;biotech=3"
	throw_range = 7
	force = 4
	materials = list(MAT_METAL=2000)
	clumsy_check = 0
	fire_sound = 'sound/items/syringeproj.ogg'
	var/list/syringes = list()
	var/max_syringes = 1

/obj/item/gun/syringe/Initialize(mapload)
	. = ..()
	chambered = new /obj/item/ammo_casing/syringegun(src)

/obj/item/gun/syringe/handle_chamber()
	if(!length(syringes) || chambered.BB)
		return

	var/obj/item/reagent_containers/syringe/S = syringes[1]
	if(!S)
		return

	chambered.BB = new S.projectile_type(src)
	S.reagents.trans_to(chambered.BB, S.reagents.total_volume)
	chambered.BB.name = S.name

	syringes.Remove(S)
	qdel(S)

/obj/item/gun/syringe/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(target == loc)
		return
	..()

/obj/item/gun/syringe/examine(mob/user)
	. = ..()
	var/num_syringes = length(syringes) + (chambered.BB ? 1 : 0)
	. += span_notice("Can hold [max_syringes] syringe\s. Has [num_syringes] syringe\s remaining.")

/obj/item/gun/syringe/attack_self(mob/living/user)
	if(!length(syringes) && !chambered.BB)
		balloon_alert(user, "уже разряжено!")
		return FALSE

	var/obj/item/reagent_containers/syringe/S
	if(chambered.BB) // Remove the chambered syringe first
		S = new()
		chambered.BB.reagents.trans_to(S, chambered.BB.reagents.total_volume)
		qdel(chambered.BB)
		chambered.BB = null
	else
		S = syringes[length(syringes)]

	user.put_in_hands(S)
	syringes.Remove(S)
	process_chamber()
	balloon_alert(user, "шприц разряжен!")
	return TRUE

/obj/item/gun/syringe/attackby(obj/item/I, mob/user, params)
	if(issyringe(I))
		add_fingerprint(user)
		var/in_clip = length(syringes) + (chambered.BB ? 1 : 0)
		if(in_clip >= max_syringes)
			balloon_alert(user, "недостаточно места!")
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		balloon_alert(user, "заряжено!")
		syringes += I
		process_chamber() // chamber the syringe if none is already
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/gun/syringe/rapidsyringe
	name = "rapid syringe gun"
	gender = MALE
	desc = "Модифицированный шприцемёт с вращающимся барабаном, вмещающим до шести шприцев."
	icon_state = "rapidsyringegun"
	max_syringes = 6

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/gun/syringe/rapidsyringe/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/gun/syringe/rapidsyringe/get_ru_names()
	if(initial(name) != /obj/item/gun/syringe/rapidsyringe::name)
		return ..()
	return alist(
		NOMINATIVE = "барабанный шприцемёт",
		GENITIVE = "барабанного шприцемёта",
		DATIVE = "барабанному шприцемёту",
		ACCUSATIVE = "барабанный шприцемёт",
		INSTRUMENTAL = "барабанным шприцемётом",
		PREPOSITIONAL = "барабанном шприцемёте",
	)

/obj/item/gun/syringe/syndicate
	name = "dart pistol"
	desc = "A small spring-loaded sidearm that functions identically to a syringe gun."
	icon_state = "syringe_pistol"
	item_state = "gun" //Smaller inhand
	w_class = WEIGHT_CLASS_SMALL
	origin_tech = "combat=2;syndicate=2;biotech=3"
	force = 2 //Also very weak because it's smaller
	suppressed = 1 //Softer fire sound
	can_unsuppress = 0 //Permanently silenced

/obj/item/gun/syringe/blowgun
	name = "blowgun"
	desc = "Fire syringes at a short distance."
	icon_state = "blowgun"
	item_state = "blowgun"
	fire_sound = 'sound/items/blowgunproj.ogg'

/obj/item/gun/syringe/blowgun/process_fire(zone_override, secondary_fire = FALSE)
	var/mob/living/user = gun_user
	visible_message(span_danger("[user] starts aiming with a blowgun!"))
	if(do_after(user, 1.5 SECONDS, src))
		user.apply_damages(oxy = 20, stamina = 20)
		return ..()

