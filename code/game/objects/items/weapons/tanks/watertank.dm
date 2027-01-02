//Hydroponics tank and base code
/obj/item/watertank
	name = "backpack water tank"
	desc = "A S.U.N.S.H.I.N.E. brand watertank backpack with nozzle to water plants."
	icon = 'icons/obj/watertank.dmi'
	icon_state = "waterbackpack"
	item_state = "waterbackpack"
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	slowdown = 1
	actions_types = list(/datum/action/item_action/toggle_mister)
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 30)
	resistance_flags = FIRE_PROOF
	interaction_flags_mouse_drop = ALLOW_RESTING

	var/obj/item/noz
	var/on = 0
	var/volume = 500

/obj/item/watertank/Initialize(mapload)
	. = ..()
	create_reagents(volume)
	noz = make_noz()

/obj/item/watertank/Destroy()
	remove_noz()
	QDEL_NULL(noz)
	return ..()

/obj/item/watertank/ui_action_click(mob/user, datum/action/action, leftclick)
	toggle_mister()

/obj/item/watertank/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot == ITEM_SLOT_BACK)
		return TRUE

/obj/item/watertank/proc/toggle_mister()
	on = !on

	var/mob/living/carbon/human/user = usr
	if(on)
		if(noz == null)
			noz = make_noz()

		//Detach the nozzle into the user's hands
		if(!user.put_in_hands(noz))
			on = 0
			to_chat(user, span_notice("Чтобы взять насадку, нужна свободная рука."))
			return
		noz.loc = user
	else
		//Remove from their hands and put back "into" the tank
		remove_noz()
	return

/obj/item/watertank/proc/make_noz()
	return new /obj/item/reagent_containers/spray/mister(src)

/obj/item/watertank/equipped(mob/user, slot, initial)
	. = ..()

	if(slot != ITEM_SLOT_BACK)
		remove_noz()

/obj/item/watertank/proc/remove_noz()
	if(ismob(noz.loc))
		var/mob/user = noz.loc
		user.drop_item_ground(noz, force = TRUE)

/obj/item/watertank/attack_hand(mob/user)
	if(loc == user)
		ui_action_click()
		return
	return ..()

/obj/item/watertank/attackby(obj/item/I, mob/user, params)
	if(I == noz)
		remove_noz()
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

// This mister item is intended as an extension of the watertank and always attached to it.
// Therefore, it's designed to be "locked" to the player's hands or extended back onto
// the watertank backpack. Allowing it to be placed elsewhere or created without a parent
// watertank object will likely lead to weird behaviour or runtimes.
/obj/item/reagent_containers/spray/mister
	name = "water mister"
	desc = "Распылитель на шланге ранцевого бака."
	icon = 'icons/obj/watertank.dmi'
	icon_state = "mister"
	item_state = "mister"
	w_class = WEIGHT_CLASS_BULKY
	amount_per_transfer_from_this = 50
	possible_transfer_amounts = list(25,50,100)
	volume = 500

	var/obj/item/watertank/tank

/obj/item/reagent_containers/spray/mister/get_ru_names()
	return alist(
		NOMINATIVE = "распылитель для полива",
		GENITIVE = "распылителя для полива",
		DATIVE = "распылителю для полива",
		ACCUSATIVE = "распылитель для полива",
		INSTRUMENTAL = "распылителем для полива",
		PREPOSITIONAL = "распылителе для полива",
	)

/obj/item/reagent_containers/spray/mister/Initialize(mapload)
	if(!check_tank_exists(loc, usr, src))
		return INITIALIZE_HINT_QDEL
	tank = loc
	reagents = tank.reagents	//This mister is really just a proxy for the tank's reagents
	return ..()

/obj/item/reagent_containers/spray/mister/Destroy()
	if(tank)
		tank.remove_noz()
		tank.noz = null
	tank = null
	reagents = null // Unset, this is the tanks reagents
	return ..()

/obj/item/reagent_containers/spray/mister/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	to_chat(user, span_notice("Насадка возвращается на крепление бака."))
	tank.on = 0
	loc = tank

/obj/item/reagent_containers/spray/mister/attack_self()
	return

/proc/check_tank_exists(parent_tank, mob/living/carbon/M, obj/O)
	if(!parent_tank || !istype(parent_tank, /obj/item/watertank))	//To avoid weird issues from admin spawns
		return FALSE
	else
		return TRUE

/obj/item/reagent_containers/spray/mister/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	. = ..()
	if(loc != tank.loc)
		forceMove(tank.loc)

/obj/item/reagent_containers/spray/mister/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(target.loc == loc || target == tank) //Safety check so you don't fill your mister with mutagen or something and then blast yourself in the face with it putting it away
		return
	..()

//Janitor tank
/obj/item/watertank/janitor
	gender = MALE
	desc = "Ранцевый бак с распылителем космочиста. Отмывает грязь и граффити."
	icon_state = "waterbackpackjani"
	item_state = "waterbackpackjani"

/obj/item/watertank/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "ранцевый бак уборщика",
		GENITIVE = "ранцевого бака уборщика",
		DATIVE = "ранцевому баку уборщика",
		ACCUSATIVE = "ранцевый бак уборщика",
		INSTRUMENTAL = "ранцевым баком уборщика",
		PREPOSITIONAL = "ранцевом баке уборщика",
	)

/obj/item/watertank/janitor/Initialize(mapload)
	. = ..()
	reagents.add_reagent(/datum/reagent/space_cleaner, 500)

/obj/item/reagent_containers/spray/mister/janitor
	name = "janitor spray nozzle"
	gender = FEMALE
	desc = "Насадка на шланге ранцевого бака. С таким напором можно отмыть целый коридор."
	icon_state = "misterjani"
	item_state = "misterjani"
	amount_per_transfer_from_this = 5

/obj/item/reagent_containers/spray/mister/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "моющая насадка",
		GENITIVE = "моющей насадки",
		DATIVE = "моющей насадке",
		ACCUSATIVE = "моющую насадку",
		INSTRUMENTAL = "моющей насадкой",
		PREPOSITIONAL = "моющей насадке",
	)

/obj/item/watertank/janitor/make_noz()
	return new /obj/item/reagent_containers/spray/mister/janitor(src)

/obj/item/reagent_containers/spray/mister/janitor/attack_self(mob/user)
	amount_per_transfer_from_this = (amount_per_transfer_from_this == 10 ? 5 : 10)
	to_chat(user, span_notice("Вы [amount_per_transfer_from_this == 10 ? "снимаете" : "закрепляете"] наконечник. Расход за одно распыление: [amount_per_transfer_from_this] ед."))

//ATMOS FIRE FIGHTING BACKPACK

#define EXTINGUISHER 0
#define NANOFROST 1
#define METAL_FOAM 2

/obj/item/watertank/atmos
	name = "backpack firefighter tank"
	desc = "A refridgerated and pressurized backpack tank with extinguisher nozzle, intended to fight fires. Swaps between extinguisher, nanofrost launcher, and metal foam dispenser for breaches. Nanofrost converts plasma in the air to nitrogen, but only if it is combusting at the time."
	icon_state = "waterbackpackatmos"
	item_state = "waterbackpackatmos"
	volume = 200

/obj/item/watertank/atmos/Initialize(mapload)
	. = ..()
	reagents.add_reagent(/datum/reagent/water, 200)

/obj/item/watertank/atmos/make_noz()
	return new /obj/item/extinguisher/mini/nozzle(src)

/obj/item/watertank/atmos/update_icon_state()
	var/obj/item/extinguisher/mini/nozzle/our_noz = noz
	switch(our_noz.nozzle_mode)
		if(EXTINGUISHER)
			icon_state = "waterbackpackatmos_0"
		if(NANOFROST)
			icon_state = "waterbackpackatmos_1"
		if(METAL_FOAM)
			icon_state = "waterbackpackatmos_2"
		else
			icon_state = "waterbackpackatmos"

/obj/item/watertank/atmos/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	if(!noz)
		return
	var/obj/item/extinguisher/mini/nozzle/our_noz = noz
	our_noz.nozzle_mode = NONE
	update_icon(UPDATE_ICON_STATE)

/obj/item/extinguisher/mini/nozzle
	name = "extinguisher nozzle"
	desc = "A heavy duty nozzle attached to a firefighter's backpack tank."
	icon = 'icons/obj/watertank.dmi'
	icon_state = "atmos_nozzle"
	item_state = "nozzleatmos"
	safety = 0
	max_water = 200
	power = 8
	precision = 1
	cooling_power = 5
	w_class = WEIGHT_CLASS_HUGE
	var/obj/item/watertank/atmos/tank
	var/nozzle_mode = NONE
	var/metal_synthesis_cooldown = 0
	var/nanofrost_cooldown = 0

/obj/item/extinguisher/mini/nozzle/Initialize(mapload)
	if(!check_tank_exists(loc, usr, src))
		return INITIALIZE_HINT_QDEL
	tank = loc
	reagents = tank.reagents
	max_water = tank.volume
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)
	return ..()

/obj/item/extinguisher/mini/nozzle/Destroy()
	tank = null
	reagents = null
	return ..()

/obj/item/extinguisher/mini/nozzle/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	. = ..()
	if(tank && loc != tank.loc)
		forceMove(tank)

/obj/item/extinguisher/mini/nozzle/attack_self(mob/user)
	switch(nozzle_mode)
		if(EXTINGUISHER)
			nozzle_mode = NANOFROST
			to_chat(user, "Swapped to nanofrost launcher")

		if(NANOFROST)
			nozzle_mode = METAL_FOAM
			to_chat(user, "Swapped to metal foam synthesizer")

		if(METAL_FOAM)
			nozzle_mode = EXTINGUISHER
			to_chat(user, "Swapped to water extinguisher")

	tank.update_icon(UPDATE_ICON_STATE)

/obj/item/extinguisher/mini/nozzle/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	to_chat(user, span_notice("The nozzle snaps back onto the tank!"))
	tank.on = 0
	loc = tank

/obj/item/extinguisher/mini/nozzle/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(nozzle_mode == EXTINGUISHER)
		..()
		return
	var/Adj = user.Adjacent(target)
	if(Adj)
		AttemptRefill(target, user)
	if(nozzle_mode == NANOFROST)
		if(Adj)
			return //Safety check so you don't blast yourself trying to refill your tank
		var/datum/reagents/R = reagents
		if(R.total_volume < 100)
			to_chat(user, "You need at least 100 units of water to use the nanofrost launcher!")
			return
		if(nanofrost_cooldown)
			to_chat(user, "Nanofrost launcher is still recharging")
			return
		nanofrost_cooldown = 1
		R.remove_any(100)
		var/obj/effect/nanofrost_container/A = new /obj/effect/nanofrost_container(get_turf(src))
		add_game_logs("used Nanofrost at [AREACOORD(user)].", user)
		playsound(src,'sound/items/syringeproj.ogg',40, TRUE)
		for(var/a=0, a<5, a++)
			step_towards(A, target)
			sleep(2)
		A.Smoke()
		spawn(100)
			if(src)
				nanofrost_cooldown = 0
		return
	if(nozzle_mode == METAL_FOAM)
		if(!Adj|| !isturf(target))
			return
		if(metal_synthesis_cooldown < 5)
			var/datum/effect_system/fluid_spread/foam/metal/s = new()
			s.set_up(amount = 0, location = get_turf(target))
			s.start()
			metal_synthesis_cooldown++
			spawn(100)
				if(src)
					metal_synthesis_cooldown--
		else
			to_chat(user, "Metal foam mix is still being synthesized.")
			return

/obj/effect/nanofrost_container
	name = "nanofrost container"
	desc = "A frozen shell of ice containing nanofrost that freezes the surrounding area after activation."
	icon_state = "frozen_smoke_capsule"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	pass_flags = PASSTABLE

/obj/effect/nanofrost_container/proc/Smoke()
	var/datum/effect_system/fluid_spread/smoke/freezing/smoke = new
	smoke.set_up(amount = 6, location = loc, range = 2)
	smoke.start()
	var/obj/effect/decal/cleanable/flour/F = new /obj/effect/decal/cleanable/flour(src.loc)
	F.color = "#B2FFFF"
	F.name = "nanofrost residue"
	F.desc = "Residue left behind from a nanofrost detonation. Perhaps there was a fire here?"
	playsound(src,'sound/effects/bamf.ogg',100, TRUE)
	qdel(src)

#undef EXTINGUISHER
#undef NANOFROST
#undef METAL_FOAM
