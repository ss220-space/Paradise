/obj/effect/mine
	name = "dummy mine"
	desc = "I Better stay away from that thing."
	icon = 'icons/obj/items.dmi'
	icon_state = "uglyminearmed"
	var/triggered = 0
	var/faction = "syndicate"
	var/destroy_on_ex = TRUE
	var/list/mobtypes_bonus_damage

/obj/effect/mine/Initialize(mapload)
	. = ..()
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
	)
	if(mobtypes_bonus_damage)
		mobtypes_bonus_damage = string_assoc_list(mobtypes_bonus_damage)
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/effect/mine/proc/mineEffect(mob/living/victim)
	set waitfor = FALSE
	to_chat(victim, span_danger("*click*"))

/obj/effect/mine/proc/on_entered(datum/source, mob/living/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER

	if(!isliving(arrived))
		return

	if(arrived.anchored || HAS_TRAIT(arrived, TRAIT_WALLMOUNTED))
		return

	if(arrived.movement_type & MOVETYPES_NOT_TOUCHING_GROUND)
		return

	if(faction && (faction in arrived.faction) || HAS_TRAIT(arrived, TRAIT_MINE_TRIGGERER))
		return

	triggermine(arrived)

/obj/effect/mine/proc/triggermine(mob/living/victim)
	if(triggered)
		return
	visible_message(span_danger("[victim] sets off [get_examine_icon(viewers(src))] [src]!"))
	do_sparks(3, TRUE, src)
	mineEffect(victim)
	triggered = TRUE
	var/damage = 0
	for(var/mob_type, mob_damage in mobtypes_bonus_damage)
		if(istype(victim, mob_type))
			damage += mob_damage
	victim.adjustBruteLoss(damage)
	mark_mine_triggerer(victim, src)
	SEND_SIGNAL(src, COMSIG_MINE_TRIGGERED, victim)
	qdel(src)

/proc/mark_mine_triggerer(mob/living/victim, atom/source)
	ADD_TRAIT(victim, TRAIT_MINE_TRIGGERER, UNIQUE_TRAIT_SOURCE(source))
	addtimer(TRAIT_CALLBACK_REMOVE(victim, TRAIT_MINE_TRIGGERER, UNIQUE_TRAIT_SOURCE(source)), 0.5 SECONDS)

/obj/effect/mine/ex_act(severity, target)
	// Necessary because, as effects, they have infinite health, and wouldn't be destroyed otherwise.
	// Also, they're pressure-sensitive mines, it makes sense that an explosion (wave of pressure) triggers/destroys them.
	if(!destroy_on_ex)
		return
	qdel(src)

/obj/effect/mine/explosive
	name = "explosive mine"
	var/range_devastation = 0
	var/range_heavy = 1
	var/range_light = 2
	var/range_flash = 3

/obj/effect/mine/explosive/mineEffect(mob/living/victim)
	add_attack_logs(victim, src, "Stepped on")
	explosion(loc, devastation_range = range_devastation, heavy_impact_range = range_heavy, light_impact_range = range_light, flash_range = range_flash)

/obj/effect/mine/explosive/lavaland
	icon_state = "landmine"
	level = 1
	invisibility = INVISIBILITY_ANOMALY
	destroy_on_ex = FALSE
	range_heavy = 0
	mobtypes_bonus_damage = list(
		/mob/living/simple_animal = 10,
		/mob/living/basic = 10,
		/mob/living/simple_animal/hostile/asteroid = 30,
		/mob/living/simple_animal/hostile/asteroid/goliath = 120,
	)
	hud_possible = list(MINE_HUD)

/obj/effect/mine/explosive/lavaland/ComponentInitialize()
	AddComponent(/datum/component/pellet_cloud, projectile_type = /obj/projectile/shrapnel/mine, magnitude = 1)
	return ..()

/obj/effect/mine/explosive/lavaland/Initialize(mapload)
	prepare_huds()
	var/datum/atom_hud/mines/aura_hud = GLOB.huds[MINE_HUD]
	aura_hud.add_atom_to_hud(src)
	set_hud_image_state(MINE_HUD, "hudlandmine")
	set_hud_image_active(MINE_HUD)
	return ..()

/obj/effect/mine/explosive/lavaland/Destroy(force)
	var/datum/atom_hud/mines/aura_hud = GLOB.huds[MINE_HUD]
	aura_hud.remove_atom_from_hud(src)
	set_hud_image_state(MINE_HUD, "")
	set_hud_image_inactive(MINE_HUD)
	return ..()

/obj/effect/mine/explosive/lavaland/mineEffect(mob/living/victim)
	. = ..()
	if(victim?.mind && (victim.mind.assigned_role in GLOB.supply_positions))
		victim.client?.give_award(/datum/award/achievement/jobs/watch_your_steps, victim)

/obj/effect/mine/stun
	name = "stun mine"
	var/stun_time = 16 SECONDS

/obj/effect/mine/stun/mineEffect(mob/living/victim)
	if(isliving(victim))
		victim.Weaken(stun_time)

/obj/effect/mine/depot
	name = "sentry mine"

/obj/effect/mine/depot/mineEffect(mob/living/victim)
	var/area/syndicate_depot/core/depotarea = get_area(src)
	if(istype(depotarea))
		if(depotarea.mine_triggered(victim))
			explosion(loc, devastation_range = 1, heavy_impact_range = 0, light_impact_range = 0, flash_range = 1) // devastate the tile you are on, but leave everything else untouched

/obj/effect/mine/dnascramble
	name = "Radiation Mine"
	var/radiation_amount

/obj/effect/mine/dnascramble/mineEffect(mob/living/victim)
	SSradiation.irradiate(victim)
	if(HAS_TRAIT(victim, TRAIT_NO_DNA))
		return
	randmutb(victim)
	victim.check_genes()

/obj/effect/mine/gas
	name = "oxygen mine"
	var/gas_amount = 360
	var/gas_type = GAS_O2
	var/gas_temperature = T20C

/obj/effect/mine/gas/mineEffect(mob/living/victim)
	atmos_spawn_air(ATMOS_GAS_SPAWN(gas_type, gas_amount, gas_temperature))

/obj/effect/mine/gas/plasma
	name = "plasma mine"
	gas_type = GAS_PLASMA
	gas_temperature = PLASMA_HEAT_TEMP

/obj/effect/mine/gas/n2o
	name = "N2O mine"
	gas_type = GAS_N2O

/obj/effect/mine/sound
	name = "honkblaster 1000"
	var/sound = 'sound/items/bikehorn.ogg'

/obj/effect/mine/sound/mineEffect(mob/living/victim)
	playsound(loc, sound, 100, TRUE)

/obj/effect/mine/sound/bwoink
	name = "bwoink mine"
	sound = 'sound/effects/adminhelp.ogg'

/obj/effect/mine/pickup
	name = "pickup"
	desc = "pick me up"
	icon = 'icons/effects/effects.dmi'
	icon_state = "electricity2"
	var/duration = 0

/obj/effect/mine/pickup/Initialize(mapload)
	. = ..()
	animate(src, pixel_y = 4, time = 20, loop = -1)

/obj/effect/mine/pickup/triggermine(mob/living/victim)
	if(triggered)
		return
	triggered = 1
	invisibility = INVISIBILITY_ABSTRACT
	mineEffect(victim)
	qdel(src)

/obj/effect/mine/pickup/bloodbath
	name = "Red Orb"
	desc = "You feel angry just looking at it."
	duration = 1200 //2min
	color = "red"

/obj/effect/mine/pickup/bloodbath/mineEffect(mob/living/carbon/victim)
	if(!istype(victim) || !victim.client)
		return
	to_chat(victim, span_redtext(span_reallybig("RIP AND TEAR")))
	SEND_SOUND(victim, sound('sound/misc/e1m1.ogg'))
	var/old_color = victim.client.color
	var/red_splash = list(1,0,0,0.8,0.2,0, 0.8,0,0.2,0.1,0,0)
	var/pure_red = list(0,0,0,0,0,0,0,0,0,1,0,0)

	spawn(0)
		victim.cause_hallucination(/datum/hallucination/delusion/preset/demon, "mine hallucination", duration = duration, skip_nearby = FALSE)

	var/obj/item/twohanded/chainsaw_handmade/doomslayer/chainsaw = new(victim.loc)
	ADD_TRAIT(chainsaw, TRAIT_NODROP, CURSED_ITEM_TRAIT(chainsaw.type))
	chainsaw.item_flags |= DROPDEL
	victim.drop_l_hand()
	victim.drop_r_hand()
	victim.put_in_hands(chainsaw)
	chainsaw.attack_self(victim)
	victim.mode()	// Same as wielded
	victim.reagents.add_reagent(/datum/reagent/medicine/adminordrazine, 25)

	victim.client.color = pure_red
	animate(victim.client,color = red_splash, time = 10, easing = SINE_EASING|EASE_OUT)
	spawn(10)
		animate(victim.client,color = old_color, time = duration)//, easing = SINE_EASING|EASE_OUT)
	spawn(duration)
		to_chat(victim, span_notice("Your bloodlust seeps back into the bog of your subconscious and you regain self control."))
		qdel(chainsaw)
		qdel(src)

/obj/effect/mine/pickup/healing
	name = "Blue Orb"
	desc = "You feel better just looking at it."
	color = "blue"

/obj/effect/mine/pickup/healing/mineEffect(mob/living/carbon/victim)
	if(!victim.client || !istype(victim))
		return
	to_chat(victim, span_notice("You feel great!"))
	victim.revive()

/obj/effect/mine/pickup/speed
	name = "Yellow Orb"
	desc = "You feel faster just looking at it."
	color = "yellow"
	duration = 30 SECONDS

/obj/effect/mine/pickup/speed/mineEffect(mob/living/carbon/victim)
	if(!victim.client || !istype(victim))
		return

	victim.add_movespeed_modifier(/datum/movespeed_modifier/yellow_orb)
	to_chat(victim, span_notice("You feel fast!"))

	addtimer(CALLBACK(src, PROC_REF(mine_effect_callback), victim), duration, TIMER_UNIQUE | TIMER_OVERRIDE | TIMER_NO_HASH_WAIT)

/obj/effect/mine/pickup/speed/proc/mine_effect_callback(mob/living/carbon/victim)
	if(!QDELETED(victim))
		victim.remove_movespeed_modifier(/datum/movespeed_modifier/yellow_orb)
		to_chat(victim, span_notice("You slow down."))
