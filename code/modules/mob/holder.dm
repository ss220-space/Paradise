//Helper object for picking dionaea (and other creatures) up.
/obj/item/holder
	name = "holder"
	desc = "You shouldn't ever see this."
	icon = 'icons/obj/objects.dmi'
	lefthand_file = 'icons/mob/inhands/mobs_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/mobs_righthand.dmi'
	slot_flags = ITEM_SLOT_HEAD
	origin_tech = "biotech=2"
	holder_flags = HUMAN_HOLDER

/obj/item/holder/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/holder/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/holder/process()

	if(isturf(loc) || !(length(contents)))

		for(var/mob/M in contents)

			var/atom/movable/mob_container
			mob_container = M
			mob_container.forceMove(get_turf(src))

		qdel(src)

/obj/item/holder/attackby(obj/item/I, mob/user, params)
	for(var/mob/living/animal in contents)
		return animal.attackby(I, user, params)
	return ..()

/obj/item/holder/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(target == user && ishuman(user))	//eating holder
		for(var/mob/living/mob in contents)
			if(mob.devoured(user))
				qdel(src)
				return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/// Passes a message on to the mobs inside. `confidential` is TRUE if a staff member wrote the text.
/obj/item/holder/proc/show_message(message, m_type, chat_message_type, confidential = FALSE)
	for(var/mob/living/M in contents)
		M.show_message(message, m_type, chat_message_type, confidential = confidential)

/obj/item/holder/emp_act(intensity)
	. = ..()
	for(var/mob/living/M in contents)
		M.emp_act(intensity)

/obj/item/holder/ex_act(intensity)
	for(var/mob/living/M in contents)
		M.ex_act(intensity)

/obj/item/holder/container_resist_act(mob/living/L)
	var/mob/M = src.loc                      //Get our mob holder (if any).

	if(istype(M))
		M.drop_item_ground(src)
		to_chat(M, "[src.name] вырывается из вашей хватки!")
		to_chat(L, "Вы вырываетесь из хвата [M.name]!")
	else if(isitem(loc))
		to_chat(L, "Вы выбираетесь из [loc].")
		forceMove(get_turf(src))

	if(istype(M))
		for(var/atom/A in M.contents)
			if(isborer(A) || istype(A,/obj/item/holder))
				return
		M.status_flags &= ~PASSEMOTES

/mob/living/simple_animal/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	var/mob/living/carbon/human_to_ask = over_object

	if(!istype(human_to_ask) || !holder_type)
		return

	var/obj/item/holder = holder_type
	var/holder_flags = holder.holder_flags

	if(!(holder_flags & ALIEN_HOLDER && isalien(human_to_ask)) && !(holder_flags & HUMAN_HOLDER && ishuman(human_to_ask)))
		return

	if(user != src)
		return

	switch(tgui_alert(human_to_ask, "[src] wants you to pick [p_them()] up. Do it?", "Ask pick up.", list("Yes", "No")))
		if("Yes")
			if(!human_to_ask.IsReachableBy(src))
				to_chat(src, span_warning("You need to stay in reaching distance to be picked up."))
				return
			pick_up_mob(human_to_ask)
		if("No")
			to_chat(src, span_warning("[human_to_ask] decided not to pick you up."))

/mob/living/simple_animal/proc/pick_up_mob(mob/living/carbon/human_to_ask)
	get_scooped(human_to_ask)

/mob/living/proc/get_scooped(mob/living/carbon/grabber)
	if(!holder_type)
		return

	var/obj/item/holder/H = new holder_type(loc)
	src.forceMove(H)
	H.name = name
	H.icon = icon
	H.icon_state = icon_state
	if(desc)
		H.desc = desc
	H.attack_hand(grabber)
	to_chat(grabber, "<span class='notice'>Вы подняли [src.name].")
	to_chat(src, span_notice("[grabber.name] поднял[GEND_A_O_I(grabber)] вас."))
	grabber.status_flags |= PASSEMOTES

	switch(mob_size)
		if(MOB_SIZE_TINY)
			H.w_class = WEIGHT_CLASS_TINY
		if(MOB_SIZE_SMALL)
			H.w_class = WEIGHT_CLASS_SMALL
		if(MOB_SIZE_HUMAN)
			H.w_class = WEIGHT_CLASS_NORMAL
		if(MOB_SIZE_LARGE)
			H.w_class = WEIGHT_CLASS_HUGE

	return H

/obj/item/holder/humanoid
	slot_flags = NONE
	var/mob/living/carbon/human/passenger

/obj/item/holder/humanoid/proc/take_passenger(mob/living/carbon/human/target)
	passenger = target
	target.pulledby?.stop_pulling()
	target.stop_pulling()
	target.forceMove(src)
	RegisterSignals(target, list(
		COMSIG_CARBON_APPLY_OVERLAY,
		COMSIG_CARBON_REMOVE_OVERLAY,
		COMSIG_HUMAN_REGENERATE_ICONS,
		COMSIG_MOB_UPDATE_HELD_ITEMS,
	), PROC_REF(queue_appearance_update))
	update_passenger_appearance()

/obj/item/holder/humanoid/proc/queue_appearance_update()
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(update_passenger_appearance)), 0, TIMER_UNIQUE)

/obj/item/holder/humanoid/proc/update_passenger_appearance()
	if(QDELETED(passenger))
		return
	name = passenger.name
	desc = passenger.desc
	icon = passenger.icon
	icon_state = passenger.icon_state
	copy_overlays(passenger, TRUE)
	dir = SOUTH
	var/mob/living/carbon/carrier = loc
	if(istype(carrier) && carrier.is_in_hands(src))
		carrier.update_held_items()

/obj/item/holder/humanoid/build_worn_icon(
	default_layer,
	default_icon_file,
	isinhands,
	override_state,
	override_file,
	use_item_state,
	mob/living/carbon/wearer = loc
)
	if(!isinhands || !iscarbon(loc))
		return ..()
	var/mob/living/carbon/carrier = loc
	var/mutable_appearance/held = mutable_appearance(icon, icon_state, layer = -default_layer, appearance_flags = KEEP_TOGETHER)
	held.overlays += overlays
	held.transform = matrix().Scale(0.75, 0.75)
	held.pixel_x = carrier.r_hand == src ? -5 : 5
	held.pixel_z = 4
	return held

/obj/item/holder/humanoid/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == passenger && !QDELETED(src))
		qdel(src)

/obj/item/holder/humanoid/Destroy()
	if(!QDELETED(passenger))
		passenger.clear_alert("pickupable_container")
		if(isstorage(loc) && passenger.s_active == loc)
			passenger.s_active.close(passenger)
		if(passenger.loc == src)
			var/turf/ground = get_turf(src)
			if(ground)
				passenger.forceMove(ground)
			else
				passenger.move_to_null_space()
	passenger = null
	return ..()

/obj/item/holder/humanoid/process()
	if(QDELETED(passenger) || (isturf(loc) && !throwing))
		qdel(src)

/obj/item/holder/humanoid/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	if(ismob(old_loc))
		var/mob/carrier = old_loc
		if(!(locate(/obj/item/holder) in carrier) && !(locate(/mob/living/simple_animal/borer) in carrier))
			carrier.status_flags &= ~PASSEMOTES
	if(QDELETED(passenger))
		return
	if(isstorage(old_loc))
		passenger.clear_alert("pickupable_container")
		if(passenger.s_active == old_loc)
			passenger.s_active.close(passenger)
	if(isstorage(loc))
		passenger.throw_alert("pickupable_container", /atom/movable/screen/alert/pickupable_container, new_master = loc)
	else if(ismob(loc))
		var/mob/carrier = loc
		carrier.status_flags |= PASSEMOTES
	else if(isturf(loc) && !throwing)
		addtimer(CALLBACK(src, PROC_REF(release_if_dropped)), 0, TIMER_UNIQUE)

/obj/item/holder/humanoid/proc/release_if_dropped()
	if(isturf(loc) && !throwing)
		qdel(src)

/obj/item/holder/humanoid/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	if(QDELETED(src) || !isturf(loc))
		return
	var/mob/living/carbon/human/released = passenger
	var/direction = throwingdatum?.init_dir
	qdel(src)
	if(direction && !QDELETED(released))
		released.newtonian_move(direction)

/obj/item/holder/humanoid/container_resist_act(mob/living/user)
	if(user == passenger)
		qdel(src)
		user.set_resting(FALSE, instant = TRUE)

/obj/item/holder/humanoid/drop_location()
	return get_turf(src)

/obj/item/holder/humanoid/can_enter_storage(obj/item/storage/container, mob/user)
	return !contains(container) && container.accepts_small_humanoids() && ..()

/obj/item/holder/humanoid/attack_hand(mob/user, pickupfireoverride = FALSE)
	if(user == passenger)
		return TRUE
	return ..()

/mob/proc/get_occupied_storage()
	var/obj/item/holder/humanoid/holder = loc
	if(istype(holder) && holder.passenger == src && isstorage(holder.loc))
		return holder.loc

/obj/item/storage/proc/accepts_small_humanoids()
	var/static/list/restricted = typecacheof(list(
		/obj/item/storage/backpack/holding,
		/obj/item/storage/lockbox,
		/obj/item/storage/secure,
	))
	for(var/atom/container = src, container && !isturf(container), container = container.loc)
		if(is_type_in_typecache(container, restricted) || (ismob(container) && HAS_TRAIT(container, TRAIT_SMALL_MOB)))
			return FALSE
	return TRUE

/obj/item/proc/contains_small_humanoid()
	if(istype(src, /obj/item/holder/humanoid))
		return TRUE
	if(!isstorage(src))
		return FALSE
	for(var/obj/item/item in contents)
		if(item.contains_small_humanoid())
			return TRUE
	return FALSE

//Mob specific holders.

/obj/item/holder/diona
	name = "diona nymph"
	desc = "It's a tiny plant critter."
	icon_state = "nymph"
	origin_tech = "biotech=5"

/obj/item/holder/drone
	name = "maintenance drone"
	desc = "It's a small maintenance robot."
	icon_state = "drone"
	origin_tech = "materials=3;programming=4;powerstorage=3;engineering=4"

/obj/item/holder/drone/emagged
	icon_state = "drone-emagged"
	origin_tech = "materials=3;programming=4;powerstorage=3;engineering=4;syndicate=3"

/obj/item/holder/cogscarab
	name = "cogscarab"
	desc = "A strange, drone-like machine. It constantly emits the hum of gears."
	icon_state = "cogscarab"
	origin_tech = "materials=3;magnets=4;powerstorage=9;bluespace=4"

/obj/item/holder/pai
	name = "pAI"
	desc = "It's a little robot."
	icon_state = "pai-repairbot"
	origin_tech = "materials=3;programming=4;engineering=4"

/obj/item/holder/mouse
	name = "mouse"
	desc = "It's a small, disease-ridden rodent."
	icon = 'icons/mob/animal.dmi'
	icon_state = "mouse_gray"

/obj/item/holder/monkey
	name = "monkey"
	desc = "It's a monkey"
	icon_state = "monkey"
	origin_tech = "biotech=3"

/obj/item/holder/farwa
	name = "farwa"
	desc = "It's a farwa"
	icon_state = "farwa"
	origin_tech = "biotech=3"

/obj/item/holder/stok
	name = "stok"
	desc = "It's a stok"
	icon_state = "stok"
	origin_tech = "biotech=3"

/obj/item/holder/neara
	name = "neara"
	desc = "It's a neara"
	icon_state = "neara"
	origin_tech = "biotech=3"

/obj/item/holder/corgi
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "corgi"

/obj/item/holder/lisa
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "lisa"

/obj/item/holder/old_corgi
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "old_corgi"

/obj/item/holder/borgi
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "borgi"

/obj/item/holder/void_puppy
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "void_puppy"
	origin_tech = "biotech=4;bluespace=5"

/obj/item/holder/slime_puppy
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "slime_puppy"
	origin_tech = "biotech=6"

/obj/item/holder/narsian
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "narsian"
	slot_flags = null
	origin_tech = "bluespace=10"

/obj/item/holder/pug
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "pug"

/obj/item/holder/fox
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "fox"
	slot_flags = ITEM_SLOT_NECK

/obj/item/holder/sloth
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "sloth"
	slot_flags = null

/obj/item/holder/cat
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "cat"

/obj/item/holder/crusher
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "crusher"

/obj/item/holder/cat2
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "cat2"

/obj/item/holder/cak
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "cak"
	origin_tech = "biotech=5"

/obj/item/holder/original
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "original"

/obj/item/holder/spacecat
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "spacecat"

/obj/item/holder/fatcat
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/iriska.dmi'
	icon_state = "iriska"
	slot_flags = null

/obj/item/holder/bullterrier
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "bullterrier"
	slot_flags = null

/obj/item/holder/crab
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/animal.dmi'
	icon_state = "crab"

/obj/item/holder/evilcrab
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/animal.dmi'
	icon_state = "evilcrab"

/obj/item/holder/snake
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/animal.dmi'
	icon_state = "snake"
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_NECK

/obj/item/holder/parrot
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/animal.dmi'
	icon_state = "parrot_fly"

/obj/item/holder/axolotl
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/animal.dmi'
	icon_state = "axolotl"

/obj/item/holder/lizard
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/animal.dmi'
	icon_state = "lizard"

/obj/item/holder/chick
	name = "pet"
	desc = "It's a small chicken"
	icon = 'icons/mob/animal.dmi'
	icon_state = "chick"

/obj/item/holder/chicken
	name = "pet"
	desc = "It's a chicken"
	icon = 'icons/mob/animal.dmi'
	icon_state = "chicken_red"
	slot_flags = null

/obj/item/holder/cock
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/animal.dmi'
	icon_state = "cock"
	slot_flags = null

/obj/item/holder/wooly_mouse
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/animal.dmi'
	icon_state = "wooly_mouse"

/obj/item/holder/mouse_rep
	name = "Господин Мышкин"
	desc = "Самый уважаемый грызун во вселенной."
	icon = 'icons/mob/animal.dmi'
	icon_state = "mouse_rep"

/obj/item/holder/fennec
	name = "fennec"
	desc = "It's a fennec. Yiff!"
	icon_state = "fennec"
	origin_tech = "biotech=4"

/obj/item/holder/mothroach
	name = "mothroach"
	desc = "Bzzzz"
	icon = 'icons/mob/pets.dmi'
	icon_state = "mothroach"
	origin_tech = "biotech=4"

/obj/item/holder/moth
	name = "moth"
	desc = "Bzzzz"
	icon = 'icons/mob/animal.dmi'
	icon_state = "moth"
	origin_tech = "biotech=4"

/obj/item/holder/headslug
	name = "headslug"
	desc = "It's a headslug. Ewwww..."
	icon = 'icons/mob/mob.dmi'
	icon_state = "headslug"
	origin_tech = "biotech=6"

/obj/item/holder/possum
	name = "possum"
	desc = "It's a possum. Ewwww..."
	icon = 'icons/mob/pets.dmi'
	icon_state = "possum"
	origin_tech = "biotech=3"

/obj/item/holder/possum/poppy
	name = "poppy"
	desc = "It's a possum Poppy. Ewwww..."
	icon_state = "possum_poppy"

/obj/item/holder/frog
	name = "frog"
	desc = "It's a wednesday, my dudes."
	icon = 'icons/mob/animal.dmi'
	icon_state = "frog"

/obj/item/holder/frog/toxic
	name = "rare frog"
	desc = "It's a toxic wednesday, my dudes."
	icon_state = "rare_frog"

/obj/item/holder/snail
	name = "snail"
	desc = "Slooooow"
	icon = 'icons/mob/animal.dmi'
	icon_state = "snail"
	slot_flags = null

/obj/item/holder/turtle
	name = "yeeslow"
	desc = "Slooooow"
	icon = 'icons/mob/animal.dmi'
	icon_state = "yeeslow"
	slot_flags = null

/obj/item/holder/clowngoblin
	name = "clowngoblin"
	desc = "Honk honk"
	icon = 'icons/mob/animal.dmi'
	icon_state = "clowngoblin"

/obj/item/holder/library_owl
	name = "pet"
	desc = "It's a pet"
	icon = 'icons/mob/pets.dmi'
	icon_state = "library_owl"

/obj/item/holder/alice
	name = "Alisa"
	desc = "fox with beret"
	icon = 'icons/mob/pets.dmi'
	icon_state = "alisa"
	slot_flags = ITEM_SLOT_NECK
