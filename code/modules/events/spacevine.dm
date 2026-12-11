#define SPACEVINE_SPAWN_THRESHOLD 5

/datum/event/spacevine
	announceWhen = 120
	var/obj/structure/spacevine_controller/SC

/datum/event/spacevine/Destroy(force)
	SC = null
	return ..()

/datum/event/spacevine/start()
	var/player_count = num_station_players()
	if(player_count >= SPACEVINE_SPAWN_THRESHOLD)
		// It is necessary to wrap this to avoid the event triggering repeatedly.
		INVOKE_ASYNC(src, PROC_REF(wrapped_start))
		return

	log_and_message_admins("Random event attempted to spawn a spacevine, but there were only [player_count]/[SPACEVINE_SPAWN_THRESHOLD] players.")
	var/datum/event_container/event_container = SSevents.event_containers[EVENT_LEVEL_MODERATE]
	event_container.next_event_time = world.time + (60 * 10)

/datum/event/spacevine/proc/wrapped_start()
	var/list/turfs = list() //list of all the empty floor turfs in the hallway areas

	var/obj/structure/spacevine/SV = new()

	for(var/area/station/hallway/A in GLOB.areas)
		for(var/turf/F in A)
			if(F.Enter(SV))
				turfs += F

	qdel(SV)

	if(length(turfs)) //Pick a turf to spawn at if we can
		var/turf/T = pick(turfs)
		SC = new /obj/structure/spacevine_controller/event(T, null, rand(30, 70), rand(5, 2)) // spawn a controller at turf

		// Make the event start fun - give the vine a random hostile mutation
		if(length(SC.vines))
			SV = SC.vines[1]
			var/list/mutations = SC.mutations_list.Copy()
			while(length(mutations))
				var/datum/spacevine_mutation/SM = pick_n_take(mutations)
				if(SM.quality == NEGATIVE && !SM.nofun)
					SM.add_mutation_to_vinepiece(SV)
					break
			mutations.Cut()
			mutations = null

/datum/event/spacevine/announce(false_alarm)
	if((false_alarm || LAZYLEN(SC?.vines)) && (LAZYLEN(GLOB.player_list) < 20))
		GLOB.minor_announcement.announce(
			message = "Биосканеры фиксируют рост космической лозы в [get_area(SC.loc)]. Избавьтесь от неё, прежде чем она нанесёт ущерб станции.",
			new_title = ANNOUNCE_BIOHAZARD_RU
		)

/datum/spacevine_mutation
	var/name = ""
	var/severity = 1
	var/hue
	var/quality
	// For stuff that isn't fun as a random-event vine
	var/nofun = FALSE

/datum/spacevine_mutation/proc/add_mutation_to_vinepiece(obj/structure/spacevine/holder)
	holder.mutations |= src
	holder.color = hue

/datum/spacevine_mutation/proc/remove_mutation_from_vinepiece(obj/structure/spacevine/holder)
	holder.mutations -= src
	var/datum/spacevine_mutation/oldmutation
	if(length(holder.mutations))
		oldmutation = pick(holder.mutations)
		holder.color = oldmutation.hue
	else
		holder.color = ""

/datum/spacevine_mutation/proc/process_mutation(obj/structure/spacevine/holder)
	return

/datum/spacevine_mutation/proc/process_temperature(obj/structure/spacevine/holder, temp, volume)
	return

/datum/spacevine_mutation/proc/on_birth(obj/structure/spacevine/holder)
	return

/datum/spacevine_mutation/proc/on_grow(obj/structure/spacevine/holder)
	return

/datum/spacevine_mutation/proc/on_death(obj/structure/spacevine/holder)
	return

/datum/spacevine_mutation/proc/on_deletion(obj/structure/spacevine/holder)
	return

/datum/spacevine_mutation/proc/on_hit(obj/structure/spacevine/holder, mob/hitter, obj/item/item, expected_damage)
	. = expected_damage

/datum/spacevine_mutation/proc/on_cross(obj/structure/spacevine/holder, mob/crosser)
	return

/datum/spacevine_mutation/proc/on_chem(obj/structure/spacevine/holder, datum/reagent/R)
	return

/datum/spacevine_mutation/proc/on_eat(obj/structure/spacevine/holder, mob/living/eater)
	return

/datum/spacevine_mutation/proc/on_spread(obj/structure/spacevine/holder, turf/target)
	return

/datum/spacevine_mutation/proc/on_buckle(obj/structure/spacevine/holder, mob/living/buckled)
	return

/datum/spacevine_mutation/proc/on_explosion(severity, obj/structure/spacevine/holder)
	return

/datum/spacevine_mutation/proc/on_search(severity, obj/structure/spacevine/holder)
	return

/turf/simulated/floor/vines
	color = "#aa77aa"
	icon_state = "vinefloor"
	footstep = FOOTSTEP_GRASS
	barefootstep = FOOTSTEP_GRASS
	clawfootstep = FOOTSTEP_GRASS

/turf/simulated/floor/vines/broken_states()
	return list()

//All of this shit is useless for vines

/turf/simulated/floor/vines/attackby(obj/item/item, mob/user, params)
	return ATTACK_CHAIN_BLOCKED_ALL

/turf/simulated/floor/vines/burn_tile()
	return

/turf/simulated/floor/vines/break_tile()
	return

/turf/simulated/floor/vines/make_plating()
	return

/turf/simulated/floor/vines/break_tile_to_plating()
	return

/turf/simulated/floor/vines/ex_act(severity, target)
	if(severity > EXPLODE_LIGHT)
		ChangeTurf(baseturf)

/turf/simulated/floor/vines/narsie_act()
	if(prob(20))
		ChangeTurf(baseturf) //nar sie eats this shit

/turf/simulated/floor/vines/singularity_pull(atom/singularity, current_size)
	if(current_size >= STAGE_FIVE)
		if(prob(50))
			ChangeTurf(baseturf)

/turf/simulated/floor/vines/ChangeTurf(turf/simulated/floor/T, defer_change = FALSE, keep_icon = TRUE, after_flags = NONE, copy_existing_baseturf = TRUE)
	. = ..()
	//Do this *after* the turf has changed as qdel in spacevines will call changeturf again if it hasn't
	for(var/obj/structure/spacevine/SV in src)
		SV.wither()

/datum/spacevine_mutation/space_covering
	name = "space protective"
	hue = "#aa77aa"
	quality = POSITIVE
	var/static/list/coverable_turfs

/datum/spacevine_mutation/space_covering/New()
	. = ..()
	if(!coverable_turfs)
		coverable_turfs = typecacheof(list(
			/turf/space
		))
		coverable_turfs -= typecacheof(list(
			/turf/space/transit
		))

/datum/spacevine_mutation/space_covering/on_grow(obj/structure/spacevine/holder)
	process_mutation(holder)

/datum/spacevine_mutation/space_covering/on_spread(obj/structure/spacevine/holder, turf/target)
	if(isspaceturf(target) && !(locate(/obj/structure/spacevine) in target) && is_location_within_transition_boundaries(target))
		holder.master.spawn_spacevine_piece(target, holder)
		. = TRUE

/datum/spacevine_mutation/space_covering/process_mutation(obj/structure/spacevine/holder)
	var/turf/T = get_turf(holder)
	if(is_type_in_typecache(T, coverable_turfs) && !is_hyperspace_turf(T))
		var/currtype = T.type
		T.ChangeTurf(/turf/simulated/floor/vines)
		T.baseturf = currtype

/datum/spacevine_mutation/space_covering/on_deletion(obj/structure/spacevine/holder)
	var/turf/T = get_turf(holder)
	if(istype(T, /turf/simulated/floor/vines))
		T.ChangeTurf(T.baseturf)

/datum/spacevine_mutation/bluespace
	name = "bluespace"
	hue = "#3333ff"
	quality = MINOR_NEGATIVE

/datum/spacevine_mutation/bluespace/on_spread(obj/structure/spacevine/holder, turf/target)
	if(holder.energy > 1 && !(locate(/obj/structure/spacevine) in target) && is_location_within_transition_boundaries(target))
		// Lose bluespace upon piercing a single tile, and drop it from our own mutations too
		// Representing a loss in "high potential"
		// also conveniently prevents this from spreading too crazily
		remove_mutation_from_vinepiece(holder)
		holder.master.spawn_spacevine_piece(target, holder)
		playsound(holder, 'sound/misc/interference.ogg', 50, TRUE)
		. = TRUE

/datum/spacevine_mutation/light
	name = "light"
	hue = "#ffff00"
	quality = POSITIVE
	severity = 4

/datum/spacevine_mutation/light/on_grow(obj/structure/spacevine/holder)
	if(holder.energy)
		holder.set_light(severity)

/datum/spacevine_mutation/toxicity
	name = "toxic"
	hue = "#ff00ff"
	severity = 10
	quality = NEGATIVE

/datum/spacevine_mutation/toxicity/on_cross(obj/structure/spacevine/holder, mob/living/crosser)
	if(issilicon(crosser))
		return
	if(prob(severity) && istype(crosser) && !isvineimmune(crosser))
		to_chat(crosser, span_alert("Вы чувствуете лёгкое онемение, когда случайно касаетесь лозы."))
		crosser.apply_damage(5, TOX)

/datum/spacevine_mutation/toxicity/on_eat(obj/structure/spacevine/holder, mob/living/eater)
	if(!isvineimmune(eater))
		eater.apply_damage(5, TOX)

/datum/spacevine_mutation/explosive  //OH SHIT IT CAN CHAINREACT RUN!!!
	name = "explosive"
	hue = "#ff0000"
	quality = NEGATIVE
	severity = 2
	// kaboom events aren't fun
	nofun = TRUE

/datum/spacevine_mutation/explosive/on_explosion(explosion_severity, obj/structure/spacevine/holder)
	if(explosion_severity >= 3)
		addtimer(CALLBACK(holder, TYPE_PROC_REF(/obj/structure/spacevine, wither)), 5)
		return 1

	if(QDELETED(holder))
		return

	qdel(holder)

/datum/spacevine_mutation/explosive/on_death(obj/structure/spacevine/holder, mob/hitter, obj/item/item)
	explosion(holder.loc, devastation_range = 0, heavy_impact_range = 0, light_impact_range = severity, flash_range = 0, adminlog = FALSE)

/datum/spacevine_mutation/fire_proof
	name = "fire proof"
	hue = "#ff8888"
	quality = MINOR_NEGATIVE

/datum/spacevine_mutation/fire_proof/process_temperature(obj/structure/spacevine/holder, temp, volume)
	return 1

/datum/spacevine_mutation/fire_proof/on_hit(obj/structure/spacevine/holder, mob/hitter, obj/item/item, expected_damage)
	if(item && item.damtype == BURN)
		. = 0
	else
		. = expected_damage

/datum/spacevine_mutation/vine_eating
	name = "vine eating"
	hue = "#ff7700"
	quality = MINOR_NEGATIVE

/datum/spacevine_mutation/vine_eating/on_spread(obj/structure/spacevine/holder, turf/target)
	var/obj/structure/spacevine/prey = locate() in target
	if(prey && !prey.mutations.Find(src))  //Eat all vines that are not of the same origin
		prey.wither()
		. = TRUE

/datum/spacevine_mutation/aggressive_spread  //very OP, but im out of other ideas currently
	name = "aggressive spreading"
	hue = "#333333"
	severity = 3
	quality = NEGATIVE

/datum/spacevine_mutation/aggressive_spread/on_spread(obj/structure/spacevine/holder, turf/target)
	if(isreinforcedwallturf(target))
		// Too tough to pierce - should lead to interesting spread patterns
		return
	// Bust through windows or other stuff blocking the way
	if(!target.Enter(holder))
		for(var/atom/movable/AM in target)
			if(istype(AM, /obj/structure/spacevine) || !AM.density)
				continue
			AM.ex_act(severity)
	target.ex_act(severity) // vine immunity handled at /mob/ex_act
	. = TRUE

/datum/spacevine_mutation/aggressive_spread/on_buckle(obj/structure/spacevine/holder, mob/living/buckled)
	buckled.ex_act(severity)

/datum/spacevine_mutation/transparency
	name = "transparent"
	hue = ""
	quality = POSITIVE

/datum/spacevine_mutation/transparency/on_grow(obj/structure/spacevine/holder)
	holder.set_opacity(0)
	holder.alpha = 125

/datum/spacevine_mutation/thorns
	name = "thorny"
	hue = "#666666"
	severity = 10
	quality = NEGATIVE

/datum/spacevine_mutation/thorns/on_cross(obj/structure/spacevine/holder, mob/living/crosser)
	if(prob(severity) && istype(crosser) && !isvineimmune(holder))
		var/mob/living/M = crosser
		M.adjustBruteLoss(5)
		to_chat(M, span_alert("You cut yourself on the thorny vines."))

/datum/spacevine_mutation/thorns/on_hit(obj/structure/spacevine/holder, mob/living/hitter, obj/item/item, expected_damage)
	if(prob(severity) && istype(hitter) && !isvineimmune(holder))
		var/mob/living/M = hitter
		M.adjustBruteLoss(5)
		to_chat(M, span_alert("You cut yourself on the thorny vines."))
	. =	expected_damage

/datum/spacevine_mutation/woodening
	name = "hardened"
	hue = "#997700"
	quality = NEGATIVE

/datum/spacevine_mutation/woodening/on_grow(obj/structure/spacevine/holder)
	if(holder.energy)
		holder.set_density(TRUE)
	holder.max_integrity = 100
	holder.update_integrity(holder.max_integrity)

/datum/spacevine_mutation/woodening/on_hit(obj/structure/spacevine/holder, mob/living/hitter, obj/item/item, expected_damage)
	if(!item.sharp)
		. = expected_damage * 0.5
	else
		. = expected_damage

/datum/spacevine_mutation/flowering
	name = "flowering"
	hue = "#0A480D"
	quality = NEGATIVE
	severity = 10

/datum/spacevine_mutation/flowering/on_grow(obj/structure/spacevine/holder)
	if(holder.energy == 2 && prob(severity) && !locate(/obj/structure/alien/resin/flower_bud_enemy) in range(5,holder))
		new /obj/structure/alien/resin/flower_bud_enemy(get_turf(holder))

/datum/spacevine_mutation/flowering/on_cross(obj/structure/spacevine/holder, mob/living/crosser)
	if(prob(25))
		holder.entangle(crosser)

/datum/spacevine_mutation/virulent_spread
	name = "virulently spreading"
	hue = "#FF8080"
	quality = MINOR_NEGATIVE

/datum/spacevine_mutation/virulent_spread/on_search(obj/structure/spacevine/holder)
	return 1

/datum/spacevine_mutation/gas_eater
	abstract_type = /datum/spacevine_mutation/gas_eater
	/// Type of gas consumed by this mutation
	var/datum/gas/gas_type = null

/datum/spacevine_mutation/gas_eater/process_mutation(obj/structure/spacevine/vine)
	if(isnull(gas_type))
		stack_trace("gas_type not set for gas_eater mutation [type]")
		return

	var/turf/simulated/floor/turf = vine.loc
	if(!istype(turf))
		return

	var/datum/gas_mixture/gas_mix = turf.get_air()
	if(!gas_mix.moles[gas_type])
		return

	var/datum/milla_safe/vine_gas_eater/milla = new()
	milla.invoke_async(vine, gas_type)

/datum/milla_safe/vine_gas_eater

/datum/milla_safe/vine_gas_eater/on_run(obj/structure/spacevine/vine, gas_type)
	// The vine can be destroyed between the mutation's process and this callback.
	if(QDELETED(vine))
		return
	var/turf/tile = get_turf(vine)
	var/datum/gas_mixture/environment = get_turf_air(tile)
	if(!environment.moles[gas_type])
		return
	environment.set_gas(gas_type, max(environment.moles[gas_type] - GAS_MUTATION_REMOVAL_MULTIPLIER * vine.energy, 0))
	environment.garbage_collect()

/datum/spacevine_mutation/gas_eater/oxy_eater
	name = "Oxygen consuming"
	hue = "#28B5B5"
	severity = 4
	quality = NEGATIVE
	gas_type = /datum/gas/oxygen

/datum/spacevine_mutation/gas_eater/nitro_eater
	name = "Nitrogen consuming"
	hue = "#FF7B54"
	severity = 4
	quality = NEGATIVE
	gas_type = /datum/gas/nitrogen

/datum/spacevine_mutation/gas_eater/carbondioxide_eater
	name = "CO2 consuming"
	hue = "#798777"
	severity = 2
	quality = POSITIVE
	gas_type = /datum/gas/carbon_dioxide

/datum/spacevine_mutation/gas_eater/plasma_eater
	name = "Plasma consuming"
	hue = "#9074b6"
	severity = 4
	quality = POSITIVE
	gas_type = /datum/gas/plasma

// Sure, let's encourage crew members to deliberately breed a highly dangerous
// threat. What could *possibly* go wrong? ;)
/datum/spacevine_mutation/mineral
	name = "metallic"
	hue = "#444444"
	quality = POSITIVE
	severity = 3
	var/drop_rate = 40
	var/list/mineral_results = list(
		/obj/item/stack/sheet/metal = 1,
	)

/datum/spacevine_mutation/mineral/on_death(obj/structure/spacevine/holder)
	if(!prob(drop_rate))
		return
	var/itemtype = pickweight(mineral_results)
	var/turf/pos = get_turf(holder)
	new itemtype(pos, severity)

/datum/spacevine_mutation/mineral/valuables
	name = "glimmering"
	hue = "#888800"
	drop_rate = 20
	mineral_results = list(
		/obj/item/stack/sheet/mineral/silver = 4,
		/obj/item/stack/sheet/mineral/gold = 2,
		/obj/item/stack/sheet/mineral/diamond = 1,
	)

/datum/spacevine_mutation/mineral/glass
	name = "glassy"
	hue = "#8888FF"
	mineral_results = list(
		/obj/item/stack/sheet/glass = 1,
	)

/datum/spacevine_mutation/mineral/plastic
	name = "plasticine"
	hue = "#222288"
	mineral_results = list(
		/obj/item/stack/sheet/plastic = 1,
	)

/datum/spacevine_mutation/mineral/wood
	name = "wooden"
	hue = "#442200"
	mineral_results = list(
		/obj/item/stack/sheet/wood = 1,
	)

// SPACE VINES (Note that this code is very similar to Biomass code)
/obj/structure/spacevine
	name = "space vines"
	desc = "An extremely expansionistic species of vine."
	icon = 'icons/effects/spacevines.dmi'
	icon_state = "Light1"
	anchored = TRUE
	layer = SPACEVINE_LAYER
	mouse_opacity = MOUSE_OPACITY_OPAQUE //Clicking anywhere on the turf is good enough
	pass_flags = PASSTABLE | PASSGRILLE
	max_integrity = 50
	cares_about_temperature = TRUE
	var/energy = 0
	var/obj/structure/spacevine_controller/master = null
	var/list/mutations = list()

/obj/structure/spacevine/Initialize(mapload)
	. = ..()
	color = "#ffffff"
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
	)
	AddElement(/datum/element/connect_loc, loc_connections)
	RegisterSignal(src, COMSIG_ATOM_CLEAVE_ATTACK, PROC_REF(on_cleave_attack))

/obj/structure/spacevine/proc/on_cleave_attack()
	return ATOM_ALLOW_CLEAVE_ATTACK // vines don't have density but should still be cleavable

/obj/structure/spacevine/Destroy()
	for(var/datum/spacevine_mutation/SM in mutations)
		SM.on_deletion(src)
	if(master)
		master.vines -= src
		master.growth_queue -= src
		if(!length(master.vines))
			var/obj/item/seeds/kudzu/KZ = new(loc)
			KZ.mutations |= mutations
			KZ.set_potency(10 ** sqrt(master.mutativeness))
			KZ.set_production(10 - (master.spread_cap / 10))
			qdel(master)
	master = null
	mutations.Cut()
	set_opacity(FALSE)
	if(has_buckled_mobs())
		unbuckle_all_mobs(force = TRUE)
	UnregisterSignal(src, COMSIG_ATOM_CLEAVE_ATTACK)
	return ..()

/obj/structure/spacevine/examine(mob/user)
	. = ..()
	var/text = "This one is a"
	if(length(mutations))
		for(var/A in mutations)
			var/datum/spacevine_mutation/SM = A
			text += " [SM.name]"
	else
		text += " normal"
	text += " vine."
	. += span_notice("[text]")

/obj/structure/spacevine/proc/wither()
	for(var/datum/spacevine_mutation/SM in mutations)
		SM.on_death(src)

	if(QDELETED(src))
		return

	qdel(src)

/obj/structure/spacevine/has_prints()
	return FALSE

/obj/structure/spacevine/proc/add_mutation(datum/spacevine_mutation/mutation)
	mutations |= mutation
	color = mutation.hue

/obj/structure/spacevine/proc/on_chem_effect(datum/reagent/R)
	var/override = 0
	for(var/datum/spacevine_mutation/SM in mutations)
		override += SM.on_chem(src, R)
	if(!override && istype(R, /datum/reagent/glyphosate))
		if(prob(50))
			wither()

/obj/structure/spacevine/proc/eat(mob/eater)
	var/override = 0
	for(var/datum/spacevine_mutation/SM in mutations)
		override += SM.on_eat(src, eater)
	if(!override)
		if(prob(10))
			eater.say("Nom")
		wither()

/obj/structure/spacevine/proceed_attack_results(obj/item/item, mob/living/user, params, def_zone)
	. = ATTACK_CHAIN_PROCEED_SUCCESS
	if(!item.force)
		user.visible_message(
			span_warning("[user] gently pokes [src] with [item]."),
			span_warning("You gently poke [src] with [item]."),
		)
		return .
	user.visible_message(
		span_danger("[user] has hit [src] with [item]!"),
		span_danger("You have hit [src] with [item]!"),
	)
	var/damage_dealt = item.get_final_force(user)
	var/obj/item/scythe/scythe = item
	//so folded telescythes won't get damage boosts / insta-clears (they instead will be treated like non-scythes)
	if(istype(item, /obj/item/scythe) && scythe.extend)
		damage_dealt *= 4
		for(var/obj/structure/spacevine/spacevine in range(1, src))
			for(var/datum/spacevine_mutation/mutation as anything in spacevine.mutations)
				//on_hit now takes override damage as arg and returns new value for other mutations to permutate further
				damage_dealt = mutation.on_hit(src, user, item, damage_dealt)
			//this only is going to occur for woodening mutation vines (increased health) or if we nerf scythe damage/multiplier
			if(spacevine.obj_integrity > damage_dealt)
				spacevine.take_damage(damage_dealt, item.damtype, MELEE, TRUE, get_dir(user, spacevine), item.armour_penetration)
			else
				spacevine.wither()
		if(QDELETED(src))
			return ATTACK_CHAIN_BLOCKED_ALL
		return .

	if(item.sharp || item.damtype == BURN)
		damage_dealt *= 4

	for(var/datum/spacevine_mutation/mutation as anything in mutations)
		damage_dealt = mutation.on_hit(src, user, item, damage_dealt)

	take_damage(damage_dealt, item.damtype, MELEE, TRUE, get_dir(user, src), item.armour_penetration)
	if(QDELETED(src))
		return ATTACK_CHAIN_BLOCKED_ALL

/obj/structure/spacevine/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	switch(damage_type)
		if(BRUTE)
			if(damage_amount)
				playsound(src, 'sound/weapons/slash.ogg', 50, TRUE)
			else
				playsound(src, 'sound/weapons/tap.ogg', 50, TRUE)
		if(BURN)
			playsound(src.loc, 'sound/items/welder.ogg', 100, TRUE)

/obj/structure/spacevine/obj_destruction()
	wither()

/obj/structure/spacevine/proc/on_entered(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER

	if(isliving(arrived))
		for(var/datum/spacevine_mutation/mutation in mutations)
			mutation.on_cross(src, arrived)

/obj/structure/spacevine/attack_hand(mob/user)
	for(var/datum/spacevine_mutation/SM in mutations)
		SM.on_hit(src, user)
	user_unbuckle_mob(user, user)

/obj/structure/spacevine/attack_alien(mob/living/user)
	eat(user)

/obj/structure/spacevine_controller
	invisibility = INVISIBILITY_ABSTRACT
	var/list/obj/structure/spacevine/vines = list()
	var/list/growth_queue = list()
	var/spread_multiplier = 5
	var/spread_cap = 30
	var/list/mutations_list = list()
	var/mutativeness = 0
	var/mutmod = 1
	var/spreads_per_process = 1
	var/vines_per_spread = 1

/obj/structure/spacevine_controller/event
	mutmod = 1.2
	spreads_per_process = 3
	vines_per_spread = 3

/obj/structure/spacevine_controller/Initialize(mapload, list/muts, potency, production)
	. = ..()
	color = "#ffffff"
	spawn_spacevine_piece(loc, null, muts)
	START_PROCESSING(SSobj, src)
	init_subtypes(/datum/spacevine_mutation/, mutations_list)
	// 1 mutativeness at 10 potency
	// 4 mutativeness at 100 potency
	if(potency)
		var/potency_log10 = log(10, potency)
		mutativeness = POW2(potency_log10)

	if(production != null)
		// 1 production is crazy powerful
		var/spread_value = max(10 - production, 1)
		// 40 at 6 production
		// 90 at 1 production
		spread_cap = spread_value * 10
		// 6 vines/spread at 6 production
		// ~2.5 vines/spread at 1 production
		spread_multiplier /= spread_value / 5

/obj/structure/spacevine_controller/ex_act() //only killing all vines will end this suffering
	return

/obj/structure/spacevine_controller/singularity_act()
	return

/obj/structure/spacevine_controller/singularity_pull(atom/singularity, current_size)
	return

/obj/structure/spacevine_controller/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/structure/spacevine_controller/has_prints()
	return FALSE

/obj/structure/spacevine_controller/proc/spawn_spacevine_piece(turf/location, obj/structure/spacevine/parent, list/muts)
	var/obj/structure/spacevine/SV = new(location)
	growth_queue += SV
	vines += SV
	SV.master = src
	if(muts && length(muts))
		for(var/datum/spacevine_mutation/M in muts)
			M.add_mutation_to_vinepiece(SV)
		return
	if(parent)
		SV.mutations |= parent.mutations
		SV.color = parent.color
		if(prob(mutativeness * mutmod))
			var/list/random_mutations_picked = mutations_list - SV.mutations
			if(length(random_mutations_picked))
				var/datum/spacevine_mutation/randmut = pick(random_mutations_picked)
				randmut.add_mutation_to_vinepiece(SV)

	for(var/datum/spacevine_mutation/SM in SV.mutations)
		SM.on_birth(SV)

/obj/structure/spacevine_controller/process()
	if(!vines || !length(vines))
		qdel(src) //space vines exterminated. Remove the controller
		return
	if(!growth_queue)
		qdel(src) //Sanity check
		return

	var/length = 0

	length = min( spread_cap , max( 1 , length(vines) / spread_multiplier ) )
	var/i = 0
	var/list/obj/structure/spacevine/queue_end = list()

	for(var/obj/structure/spacevine/SV in growth_queue)
		if(QDELETED(SV))
			continue
		i++
		queue_end += SV
		growth_queue -= SV
		for(var/datum/spacevine_mutation/SM in SV.mutations)
			SM.process_mutation(SV)
		if(SV.energy < 2) //If tile isn't fully grown
			if(prob(20))
				SV.grow()
		else //If tile is fully grown
			SV.entangle_mob()

		//if(prob(25))
		var/spreads = spreads_per_process
		while(spreads > 0)
			SV.spread()
			spreads--

		if(i >= length)
			break

	growth_queue = growth_queue + queue_end

/obj/structure/spacevine/proc/grow()
	if(!energy)
		icon_state = pick("Med1", "Med2", "Med3")
		energy = 1
		set_opacity(TRUE)
	else
		icon_state = pick("Hvy1", "Hvy2", "Hvy3")
		energy = 2

	for(var/datum/spacevine_mutation/SM in mutations)
		SM.on_grow(src)

/obj/structure/spacevine/proc/entangle_mob()
	if(!has_buckled_mobs() && prob(25))
		for(var/mob/living/V in loc)
			entangle(V)
			if(has_buckled_mobs())
				break //only capture one mob at a time

/obj/structure/spacevine/proc/entangle(mob/living/V)
	if(!V || isvineimmune(V))
		return
	for(var/datum/spacevine_mutation/SM in mutations)
		SM.on_buckle(src, V)
	if((V.stat != DEAD) && (V.buckled != src)) //not dead or captured
		to_chat(V, span_danger("The vines [pick("wind", "tangle", "tighten")] around you!"))
		buckle_mob(V, 1)

/obj/structure/spacevine/proc/spread()
	var/list/dir_list = GLOB.cardinal.Copy()
	var/spread_search = FALSE // Whether to exhaustive search all 4 cardinal dirs for an open direction
	for(var/datum/spacevine_mutation/SM in mutations)
		spread_search |= SM.on_search(src)

	var/remaining_spreads = master.vines_per_spread
	while(length(dir_list))
		var/direction = pick_n_take(dir_list)
		var/turf/stepturf = get_step(src, direction)
		if(!stepturf)
			continue
		var/spread_success = FALSE
		for(var/datum/spacevine_mutation/SM in mutations)
			spread_success |= SM.on_spread(src, stepturf) // If this returns 1, spreading succeeded
		if(!locate(/obj/structure/spacevine, stepturf))
			// snowflake for space turf, but space turf is super common and a big deal
			if(!isspaceturf(stepturf) && stepturf.Enter(src) && is_location_within_transition_boundaries(stepturf))
				master?.spawn_spacevine_piece(stepturf, src)
				spread_success = TRUE

		remaining_spreads -= spread_success
		if(remaining_spreads == 0 || !spread_search)
			break

/obj/structure/spacevine/ex_act(severity, target)
	var/i
	for(var/datum/spacevine_mutation/SM in mutations)
		i += SM.on_explosion(severity, src)
	if(!i && prob(100/severity))
		wither()

/obj/structure/spacevine/temperature_expose(exposed_temperature, exposed_volume)
	..()
	var/override = 0
	for(var/datum/spacevine_mutation/SM in mutations)
		override += SM.process_temperature(src, exposed_temperature, exposed_volume)
	if(!override)
		wither()

/obj/structure/spacevine/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(isvineimmune(mover))
		return TRUE

/proc/isvineimmune(atom/A)
	. = FALSE
	if(isliving(A))
		var/mob/living/M = A
		if(("vines" in M.faction) || ("plants" in M.faction))
			. = TRUE

#undef SPACEVINE_SPAWN_THRESHOLD
