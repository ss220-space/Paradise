/mob/living/simple_animal
	name = "animal"
	icon = 'icons/mob/animal.dmi'
	health = 20
	maxHealth = 20
	gender = MALE // Placeholder.

	universal_understand = 1
	status_flags = CANPUSH

	hud_type = /datum/hud/simple_animal
	abstract_type = /mob/living/simple_animal
	interaction_flags_mouse_drop = NEED_HANDS
	var/icon_living = ""
	var/icon_dead = ""
	var/icon_resting = ""
	/// We only try to show a gibbing animation if this exists.
	var/icon_gib = null
	/// Flip the sprite upside down on death. Mostly here for things lacking custom dead sprites.
	var/flip_on_death = FALSE

	/// Whether we can apply unconscious effects on this mob (Sleeping, Paralyse etc.)
	var/allows_unconscious = FALSE

	/// List of phrases randomly spoken (e.g. list("Beep!", "Status update?"))
	var/list/speak = list()
	var/speak_chance = 0
	/// List of audible emotes/sounds (e.g. list("growls", "hisses")). Heard by nearby players.
	var/list/emote_hear = list()
	/// Unlike speak_emote, the list of things in this variable only show by themselves with no spoken text. IE: Ian barks, Ian yaps.
	var/list/emote_see = list()
	tts_seed = "Kleiner"
	/// The sound played when talk.
	var/list/talk_sound = null

	var/turns_per_move = 1
	var/turns_since_move = 0
	/// Use this to temporarely stop random movement or to if you write special movement code for animals.
	var/stop_automated_movement = 0
	/// Does the mob wander around when idle?
	var/wander = 1
	/// When set to 1 this stops the animal from moving when someone is pulling it.
	var/stop_automated_movement_when_pulled = 1

	// Interactions
	var/response_help   = "тычет"
	var/response_disarm = "толкает"
	var/response_harm   = "бъёт"
	var/harm_intent_damage = 3
	/// Minimum force required to deal any damage.
	var/force_threshold = 0

	/// If the mob can catch fire
	var/can_be_on_fire = FALSE
	/// Damage the mob will take if it is on fire
	var/fire_damage = 2

	/// Healable by medical stacks? Defaults to yes.
	var/healable = TRUE

	/// Minimal body temperature without receiving damage
	var/minbodytemp = NPC_DEFAULT_MIN_TEMP
	/// Maximal body temperature without receiving damage
	var/maxbodytemp = NPC_DEFAULT_MAX_TEMP
	/// This damage is taken when the body temp is too cold. Set both this and unsuitable_heat_damage to 0 to avoid adding the body_temp_sensitive element.
	var/unsuitable_cold_damage = 1
	/// This damage is taken when the body temp is too hot. Set both this and unsuitable_cold_damage to 0 to avoid adding the body_temp_sensitive element.
	var/unsuitable_heat_damage = 1

	/// Atmos effect - Yes, you can make creatures that require plasma or co2 to survive. N2O is a trace gas and handled separately, hence why it isn't here. It'd be hard to add it. Hard and me don't mix (Yes, yes make all the dick jokes you want with that.) - Errorage
	var/list/atmos_requirements = list("min_oxy" = 5, "max_oxy" = 0, "min_plas" = 0, "max_plas" = 1, "min_co2" = 0, "max_co2" = 5, "min_n2" = 0, "max_n2" = 0) // Leaving something at 0 means it's off - has no maximum.
	/// Brute damage per second taken while the atmos doesn't fit all the requirements above.
	var/unsuitable_atmos_damage = 1

	/// LETTING SIMPLE ANIMALS ATTACK? WHAT COULD GO WRONG. Defaults to zero so Ian can still be cuddly.
	var/melee_damage_lower = 0
	var/melee_damage_upper = 0
	/// How much damage this simple animal does to objects, if any.
	var/obj_damage = 0
	/// How much armour they ignore, as a flat reduction from the targets armour value.
	var/armour_penetration = 0
	/// Damage type of a simple mob's melee attack, should it do damage.
	var/melee_damage_type = BRUTE
	/// 1 for full damage , 0 for none , -1 for 1:1 heal from that source
	var/list/damage_coeff = list(BRUTE = 1, BURN = 1, TOX = 1, CLONE = 1, STAMINA = 0, OXY = 1)
	var/attacktext = "атакует"
	var/attack_sound = null
	/// If the mob does no damage with it's attack
	var/friendly = "утыкается носом в"
	/// Set to 1 to allow breaking of crates,lockers,racks,tables; 2 for walls; 3 for Rwalls
	var/environment_smash = ENVIRONMENT_SMASH_NONE

	/// Higher speed is slower, negative speed is faster.
	var/speed = 1 //LETS SEE IF item CAN SET SPEEDS FOR SIMPLE MOBS WITHOUT DESTROYING EVERYTHING.
	var/can_hide = FALSE
	var/hidden = FALSE

	/// Allows a mob to pass unbolted doors while hidden
	var/pass_door_while_hidden = FALSE

	var/obj/item/clothing/accessory/petcollar/pcollar = null
	/// If the mob has collar sprites, define them.
	var/collar_type
	/// If the mob can be renamed.
	var/unique_pet = FALSE
	/// Can add collar to mob or not, use the set_can_collar if you want to change this on runtime.
	var/can_collar = FALSE

	/// Hot simple_animal baby making vars.
	var/list/childtype = null
	var/next_scan_time = 0
	/// Sorry, no spider+corgi buttbabies.
	var/animal_species

	/// In the event that you want to have a buffing effect on the mob, but don't want it to stack with other effects, any outside force that applies a buff to a simple mob should at least set this to 1, so we have something to check against.
	var/buffed = 0
	/// If the mob can be spawned with a gold slime core. HOSTILE_SPAWN are spawned with plasma, FRIENDLY_SPAWN are spawned with blood.
	var/gold_core_spawnable = NO_SPAWN

	/// Holding var for determining who own/controls a sentient simple animal (for sentience potions).
	var/mob/living/carbon/human/master_commander = null

	var/datum/component/spawner/nest

	/// Sentience type, for slime potions.
	var/sentience_type = SENTIENCE_ORGANIC

	/// List of things spawned at mob's loc when it dies.
	var/list/loot = list()
	/// Causes mob to be deleted on death, useful for mobs that spawn lootable corpses.
	var/del_on_death = 0
	/// See [/proc/genderize_decode] for more info.
	var/deathmessage = ""
	/// The sound played on death.
	var/death_sound = null
	var/list/damaged_sound = null

	var/allow_movement_on_non_turfs = FALSE

	var/attacked_sound = SFX_PUNCH

	/// The Status of our AI, can be set to AI_ON (On, usual processing), AI_IDLE (Will not process, but will return to AI_ON if an enemy comes near), AI_OFF (Off, Not processing ever).
	var/AIStatus = AI_ON
	/// Once we have become sentient, we can never go back.
	var/can_have_ai = TRUE
	/// Convenience var for forcibly waking up an idling AI on next check.
	var/shouldwakeup = FALSE
	/// SSnpcpool will add random delay to the next mob's move or action, taking this var's value into account.
	/// Lower the delay faster the mob can response.
	/// Set this to zero for critical mobs, like megafauna.
	var/AI_delay_max = 3 SECONDS
	/// Current delay for the next mob's move/action. Used by SSnpcpool and SSidlenpcpool.
	var/AI_delay_current

	/// Domestication.
	var/tame = FALSE
	/// What the mob eats, typically used for taming or animal husbandry.
	var/list/food_type
	/// Starting success chance for taming.
	var/tame_chance
	/// Added success chance after every failed tame attempt.
	var/bonus_tame_chance

	/// Item don't want to confuse this with client registered_z.
	var/my_z
	/// What kind of footstep this mob should have. Null if it shouldn't have any.
	var/footstep_type

	/// Determines if the AI loop is activated.
	var/AIproc = 0
	/// Attack cooldown.
	var/Atkcool = 0
	/// Temporary temperature stuns.
	var/Tempstun = 0
	/// If a slime has been hit with a freeze gun, or wrestled/attacked off a human, they become disciplined and don't attack anymore for a while.
	var/Discipline = 0
	/// Stun variable.
	var/SStun = 0

	var/list/low_priority_targets = list()

	/// Autodust on a big distance.
	var/atom/leash
	var/leash_radius = 10

	/// Health of the mob before being admin-frozen, restored afterwards
	var/admin_prev_health = null

	var/temperature_normalization_speed = 5

/mob/living/simple_animal/Initialize(mapload)
	. = ..()
	GLOB.simple_animals[AIStatus] += src
	if(gender == PLURAL)
		gender = pick(MALE, FEMALE)
	if(!real_name)
		real_name = name
	if(!loc)
		stack_trace("Simple animal being instantiated in nullspace")
	update_simplemob_varspeed()
	if(can_hide)
		var/datum/action/innate/hide/hide = new()
		hide.Grant(src)
	if(pcollar)
		pcollar = new(src)
		regenerate_icons()
	if(LAZYLEN(speak))
		speak = string_list(speak)
	if(LAZYLEN(speak_emote))
		speak_emote = string_list(speak_emote)
	if(LAZYLEN(emote_hear))
		emote_hear = string_list(emote_hear)
	if(LAZYLEN(emote_see))
		emote_see = string_list(emote_see)
	if(LAZYLEN(loot))
		loot = string_list(loot)
	damage_coeff = string_assoc_list(damage_coeff)
	if(footstep_type)
		AddElement(/datum/element/footstep, footstep_type)
	add_strippable_element()

// #ifdef TEST_RUNNER
// 	// We need to wait for SSair to be initialized before we can check atmos/temp requirements.
// 	if(mapload && !SSair.initialized)
// 		RegisterSignal(SSair, COMSIG_SUBSYSTEM_POST_INITIALIZE, PROC_REF(on_ssair_init))
// 		return
// #endif

	init_atmos_temp_requirement(mapload)

// /mob/living/simple_animal/proc/on_ssair_init(datum/source)
// 	SIGNAL_HANDLER
// 	UnregisterSignal(SSair, COMSIG_SUBSYSTEM_POST_INITIALIZE)
// 	init_atmos_temp_requirement(TRUE)

/mob/living/simple_animal/proc/init_atmos_temp_requirement(mapload)
	if(atmos_requirements && unsuitable_atmos_damage)
		atmos_requirements = string_assoc_list(atmos_requirements)
		AddElement(/datum/element/atmos_requirements, atmos_requirements, unsuitable_atmos_damage, mapload)
	if((unsuitable_cold_damage || unsuitable_heat_damage) && (minbodytemp > 0 || maxbodytemp < INFINITY))
		AddElement(/datum/element/body_temp_sensitive, minbodytemp, maxbodytemp, unsuitable_cold_damage, unsuitable_heat_damage, mapload)

/mob/living/simple_animal/Destroy()
	QDEL_NULL(pcollar)
	master_commander = null
	GLOB.simple_animals[AIStatus] -= src
	SSnpcpool.currentrun -= src
	SSidlenpcpool.currentrun -= src
	walk(src, NONE)

	if(nest)
		nest.spawned_mobs -= src
		nest = null

	var/turf/our_turf = get_turf(src)
	if(our_turf && AIStatus == AI_Z_OFF)
		SSidlenpcpool.idle_mobs_by_zlevel[our_turf.z] -= src

	return ..()

///Extra effects to add when the mob is tamed, such as adding a riding or whatever.
/mob/living/simple_animal/proc/tamed(whomst)
	return

/mob/living/simple_animal/handle_atom_del(atom/A)
	if(A == pcollar)
		pcollar = null
	return ..()

/mob/living/simple_animal/examine(mob/user)
	. = ..()
	if(stat == DEAD)
		. += span_deadsay("При ближайшем рассмотрении, [GEND_HE_SHE(user)] выгляд[PLUR_IT_YAT(user)] мёртв[GEND_YM_OI_YM_YMI(user)].")
		return
	if(IsSleeping())
		. += span_notice("При ближайшем рассмотрении, [GEND_HE_SHE(user)] выгляд[PLUR_IT_YAT(user)] спящ[GEND_IM_EI_IM_IMI(user)].")

/mob/living/simple_animal/updatehealth(reason = "none given", should_log = FALSE)
	. = ..()
	set_health(clamp(health, 0, maxHealth))
	med_hud_set_health()

/mob/living/simple_animal/on_lying_down(new_lying_angle)
	. = ..()
	ADD_TRAIT(src, TRAIT_IMMOBILIZED, RESTING_TRAIT)
	update_icons()

/mob/living/simple_animal/on_standing_up()
	. = ..()
	REMOVE_TRAIT(src, TRAIT_IMMOBILIZED, RESTING_TRAIT)
	update_icons()

/mob/living/simple_animal/update_icons()
	if(stat == DEAD)
		icon_state = icon_dead || initial(icon_state)
		regenerate_icons()
		return
	if(resting || body_position == LYING_DOWN)
		icon_state = icon_resting || initial(icon_state)
		if(collar_type)
			collar_type = "[initial(collar_type)]_rest"
	else
		icon_state = icon_living || initial(icon_state)
		if(collar_type)
			collar_type = initial(collar_type)
	regenerate_icons()

/mob/living/simple_animal/update_stat(reason = "none given", should_log = FALSE)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return ..()
	if(stat != DEAD)
		if(health <= 0)
			death()
		else if(allows_unconscious && HAS_TRAIT(src, TRAIT_KNOCKEDOUT))
			set_stat(UNCONSCIOUS)
		else
			set_stat(CONSCIOUS)
	return ..()

/mob/living/simple_animal/update_layer()
	if(pulledby && loc == pulledby.loc)
		layer = (pulledby.dir & NORTH) ? pulledby.layer - 0.001 : pulledby.layer + 0.001
		return
	layer = hidden? (/datum/action/innate/hide::layer_to_change_to) : (body_position == LYING_DOWN) ? LYING_MOB_LAYER : initial(layer)

/mob/living/simple_animal/proc/handle_automated_action()
	set waitfor = FALSE
	return

/mob/living/simple_animal/proc/handle_automated_movement()
	set waitfor = FALSE
	if(stop_automated_movement || !wander)
		return
	if(!isturf(loc) && !allow_movement_on_non_turfs)
		return
	if(!(mobility_flags & MOBILITY_MOVE))
		return TRUE

	turns_since_move++
	if(turns_since_move < turns_per_move)
		return TRUE
	if(stop_automated_movement_when_pulled && pulledby) //Some animals don't move when pulled
		return TRUE
	var/anydir = pick(GLOB.cardinal)
	if(Process_Spacemove(anydir))
		step_with_glide(direction = anydir)
		turns_since_move = 0
	return TRUE

/// Returns whether staff wrote a phrase from `speak`.
/mob/living/simple_animal/proc/is_staff_phrase(phrase)
	return FALSE

/mob/living/simple_animal/proc/handle_automated_speech(override)
	set waitfor = FALSE
	if(speak_chance)
		if(prob(speak_chance) || override)
			if(speak && length(speak))
				if((emote_hear && length(emote_hear)) || (emote_see && length(emote_see)))
					var/length = speak.len
					if(emote_hear && length(emote_hear))
						length += emote_hear.len
					if(emote_see && length(emote_see))
						length += emote_see.len
					var/randomValue = rand(1,length)
					if(randomValue <= length(speak))
						say(pick(speak))
					else
						randomValue -= speak.len
						if(emote_see && randomValue <= length(emote_see))
							custom_emote(EMOTE_VISIBLE, pick(emote_see))
						else
							custom_emote(EMOTE_AUDIBLE, pick(emote_hear))
				else
					say(pick(speak))
			else
				if(!(emote_hear && length(emote_hear)) && (emote_see && length(emote_see)))
					custom_emote(EMOTE_VISIBLE, pick(emote_see))
				if((emote_hear && length(emote_hear)) && !(emote_see && length(emote_see)))
					custom_emote(EMOTE_AUDIBLE, pick(emote_hear))
				if((emote_hear && length(emote_hear)) && (emote_see && length(emote_see)))
					var/length = length(emote_hear) + emote_see.len
					var/pick = rand(1,length)
					if(pick <= length(emote_see))
						custom_emote(EMOTE_VISIBLE, pick(emote_see))
					else
						custom_emote(EMOTE_AUDIBLE, pick(emote_hear))

/mob/living/simple_animal/handle_environment(datum/gas_mixture/readonly_environment)
	if(leash)
		var/dist = get_dist(src, leash)
		if(dist > leash_radius)
			src.dust()
			return
	. = ..()

/mob/living/simple_animal/get_temp_devisor()
	return temperature_normalization_speed

/mob/living/simple_animal/gib()
	if(icon_gib)
		flick(icon_gib, src)
	if(butcher_results)
		var/atom/Tsec = drop_location()
		for(var/path in butcher_results)
			for(var/i in 1 to butcher_results[path])
				new path(Tsec)
	if(pcollar)
		pcollar.forceMove(drop_location())
		pcollar = null
	..()

/mob/living/simple_animal/say_quote(message)
	if(length(speak_emote))
		return get_verb(speak_emote)
	return ..()

/mob/living/simple_animal/proc/set_varspeed(var_value)
	speed = var_value
	update_simplemob_varspeed()

/mob/living/simple_animal/proc/update_simplemob_varspeed()
	if(speed == 0)
		remove_movespeed_modifier(/datum/movespeed_modifier/simplemob_varspeed)
	add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/simplemob_varspeed, multiplicative_slowdown = speed)

/mob/living/simple_animal/get_status_tab_items()
	var/list/status_tab_data = ..()
	. = status_tab_data
	status_tab_data[++status_tab_data.len] = list("Здоровье:", "[round((health / maxHealth) * 100)]%")

/mob/living/simple_animal/proc/drop_loot()
	if(!length(loot))
		return
	for(var/item in loot)
		new item(drop_location())
	loot = null

/mob/living/simple_animal/death(gibbed)
	// Only execute the below if we successfully died
	. = ..()
	if(!.)
		return FALSE
	if(nest)
		nest.spawned_mobs -= src
		nest = null
	drop_loot()
	if(!gibbed)
		if(death_sound)
			playsound(get_turf(src),death_sound, 200, TRUE)
		if(deathmessage)
			visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] [genderize_decode(src, deathmessage)]"))
		else if(!del_on_death)
			visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] перестаёт двигаться..."))
	if(del_on_death)
		//Prevent infinite loops if the mob Destroy() is overridden in such
		//a manner as to cause a call to death() again
		del_on_death = FALSE
		ghostize()
		qdel(src)
	else
		set_health(0)
		update_icons()
		if(flip_on_death)
			transform = transform.Turn(180)
		ADD_TRAIT(src, TRAIT_UNDENSE, SIMPLE_MOB_DEATH_TRAIT)

/mob/living/simple_animal/proc/CanAttack(atom/the_target)
	if(!isatom(the_target))
		stack_trace("Invalid target in CanAttack(): [the_target]")
		return FALSE
	if(see_invisible < the_target.invisibility)
		return FALSE
	if(ismob(the_target))
		var/mob/mob = the_target
		if(HAS_TRAIT(mob, TRAIT_GODMODE))
			return FALSE
	if(isliving(the_target))
		var/mob/living/L = the_target
		if(L.stat != CONSCIOUS)
			return FALSE
		if(L.incorporeal_move)
			return FALSE
	if(ismecha(the_target))
		var/obj/mecha/M = the_target
		if(M.occupant)
			return FALSE
	if(isspacepod(the_target))
		var/obj/spacepod/S = the_target
		if(S.pilot)
			return FALSE
	return TRUE

/mob/living/simple_animal/handle_fire()
	if(!can_be_on_fire)
		return FALSE
	. = ..()
	if(!.)
		return
	adjustFireLoss(fire_damage) // Slowly start dying from being on fire

/mob/living/simple_animal/IgniteMob()
	if(!can_be_on_fire)
		return FALSE
	return ..()

/mob/living/simple_animal/ExtinguishMob()
	if(!can_be_on_fire)
		return
	return ..()

/mob/living/simple_animal/update_fire()
	if(!can_be_on_fire)
		return
	var/static/simple_mob_fire_olay = mutable_appearance('icons/mob/OnFire.dmi', "human_generic_burn")
	cut_overlay(simple_mob_fire_olay)
	if(on_fire)
		add_overlay(simple_mob_fire_olay)

/mob/living/simple_animal/revive()
	..()
	health = maxHealth
	icon = initial(icon)
	update_icons()
	REMOVE_TRAIT(src, TRAIT_UNDENSE, SIMPLE_MOB_DEATH_TRAIT)

/mob/living/simple_animal/proc/check_if_child(mob/possible_child)
	for(var/childpath in childtype)
		if(istype(possible_child, childpath))
			return TRUE
	return FALSE

/mob/living/simple_animal/proc/make_babies() // <3 <3 <3
	if(gender != FEMALE || stat || next_scan_time > world.time || !childtype || !animal_species || !SSticker.IsRoundInProgress())
		return FALSE

	if(check_if_child(src)) // Children aren't fertile enough
		return FALSE
	next_scan_time = world.time + 40 SECONDS

	var/alone = TRUE
	var/mob/living/simple_animal/partner
	var/children = 0

	for(var/mob/M in oview(7, src))
		if(M.stat != CONSCIOUS) //Check if it's conscious FIRST.
			continue
		else if(check_if_child(M)) //Check for children SECOND.
			children++
		else if(istype(M, animal_species))
			if(M.ckey)
				continue
			else if(!check_if_child(M) && M.gender == MALE) //Better safe than sorry ;_;
				partner = M
		else if(isliving(M) && !faction_check_mob(M)) //shyness check. we're not shy in front of things that share a faction with us.
			return //we never mate when not alone, so just abort early

	if(alone && partner && children < 3)
		var/childspawn = pickweight(childtype)
		var/turf/target = get_turf(loc)
		if(target)
			var/mob/living/simple_animal/child = new childspawn(target)
			if(!QDELETED(child))
				SEND_SIGNAL(src, COMSIG_SIMPLE_ANIMAL_GAVE_BIRTH, child)
			return child

/mob/living/simple_animal/get_item_by_slot(slot_id)
	switch(slot_id)
		if(ITEM_SLOT_NECK)
			return pcollar
	. = ..()

/mob/living/simple_animal/can_equip(obj/item/item, slot, disable_warning = FALSE, bypass_equip_delay_self = FALSE, bypass_obscured = FALSE, bypass_incapacitated = FALSE)
	// . = ..() // Do not call parent. We do not want animals using their hand slots.
	switch(slot)
		if(ITEM_SLOT_NECK)
			if(pcollar)
				return FALSE
			if(!can_collar)
				return FALSE
			if(!istype(item, /obj/item/clothing/accessory/petcollar))
				return FALSE
			return TRUE

/mob/living/simple_animal/equip_to_slot(obj/item/item, slot, initial)
	if(!istype(item))
		return FALSE

	if(!slot)
		return FALSE

	. = TRUE

	item.pixel_x = initial(item.pixel_x)
	item.pixel_y = initial(item.pixel_y)
	item.layer = ABOVE_HUD_LAYER
	SET_PLANE_EXPLICIT(item, ABOVE_HUD_PLANE, src)
	item.forceMove(src)

	switch(slot)
		if(ITEM_SLOT_NECK)
			add_collar(item)

/mob/living/simple_animal/do_unEquip(obj/item/item, force = FALSE, atom/newloc, no_move = FALSE, invdrop = TRUE, silent = FALSE)
	. = ..()
	if(!. || !item)
		return .

	if(item == pcollar)
		pcollar = null
		if(!QDELETED(src))
			regenerate_icons()

/mob/living/simple_animal/get_access()
	. = ..()
	if(pcollar)
		. |= pcollar.GetAccess()

/mob/living/simple_animal/proc/sentience_act() //Called when a simple animal gains sentience via gold slime potion
	toggle_ai(AI_OFF)
	can_have_ai = FALSE

/mob/living/simple_animal/grant_death_vision()
	add_sight(SEE_TURFS|SEE_MOBS|SEE_OBJS)
	nightvision = 8
	set_invis_see(SEE_INVISIBLE_OBSERVER)
	..()

/mob/living/simple_animal/update_sight()
	if(!client)
		return

	if(stat == DEAD)
		grant_death_vision()
		return

	set_invis_see(initial(see_invisible))
	nightvision = initial(nightvision)
	set_sight(initial(sight))

	if(client.eye != src)
		var/atom/A = client.eye
		if(A.update_remote_sight(src)) //returns 1 if we override all other sight updates.
			return

	overlay_fullscreen("see_through_darkness", /atom/movable/screen/fullscreen/see_through_darkness)
	SEND_SIGNAL(src, COMSIG_MOB_UPDATE_SIGHT)
	sync_lighting_plane_alpha()
	return ..()

/mob/living/simple_animal/proc/toggle_ai(togglestatus)
	if(AIStatus == togglestatus)
		return
	if(!can_have_ai && (togglestatus != AI_OFF))
		return
	if(HAS_TRAIT(src, TRAIT_AI_PAUSED))
		AIStatus = AI_OFF
		return
	var/turf/our_turf = get_turf(src)
	if(QDELETED(src) || !our_turf)
		return
	if(togglestatus < AI_ON || togglestatus > AI_Z_OFF)
		stack_trace("Something attempted to set simple animals AI to an invalid state: [togglestatus]")
		return
	if(togglestatus == AI_Z_OFF || AIStatus == AI_Z_OFF)
		if(AIStatus == AI_Z_OFF)
			SSidlenpcpool.idle_mobs_by_zlevel[our_turf.z] -= src
		else
			SSidlenpcpool.idle_mobs_by_zlevel[our_turf.z] += src
	GLOB.simple_animals[AIStatus] -= src
	GLOB.simple_animals[togglestatus] += src
	AIStatus = togglestatus
	AI_delay_current = world.time

/mob/living/simple_animal/proc/lose_target()
	return

/mob/living/simple_animal/proc/consider_wakeup()
	if(pulledby || shouldwakeup)
		toggle_ai(AI_ON)

/mob/living/simple_animal/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents = TRUE)
	..()
	if(old_turf && AIStatus == AI_Z_OFF)
		SSidlenpcpool.idle_mobs_by_zlevel[old_turf.z] -= src
		toggle_ai(initial(AIStatus))

/mob/living/simple_animal/proc/add_collar(obj/item/clothing/accessory/petcollar/P, mob/user)
	if(!istype(P) || QDELETED(P) || pcollar)
		return FALSE
	if(user && !user.drop_transfer_item_to_loc(P, src))
		return FALSE
	pcollar = P
	regenerate_icons()
	if(user)
		visible_message(
			span_warning(span_notice("Вы надеваете [P.declent_ru(ACCUSATIVE)] на шею [declent_ru(GENITIVE)].")),
			span_warning(span_notice("[user.declent_ru(NOMINATIVE)] надева[PLUR_ET_YUT(user)] [P.declent_ru(ACCUSATIVE)] вам на шею [declent_ru(GENITIVE)]."))
		)
	if(P.tagname && !unique_pet)
		name = P.tagname
		real_name = P.tagname
	P.equipped(src)
	return TRUE

/mob/living/simple_animal/proc/remove_collar(atom/new_loc, mob/user)
	if(!pcollar)
		return

	var/obj/old_collar = pcollar

	if(!drop_item_ground(pcollar))
		return

	if(user)
		user.put_in_hands(old_collar)

	return old_collar

/mob/living/simple_animal/regenerate_icons()
	cut_overlays()
	if(pcollar && collar_type)
		add_overlay("[collar_type]collar")
		add_overlay("[collar_type]tag")

	update_fire()

/mob/living/simple_animal/Login()
	..()
	GLOB.move_manager.stop_looping(src) // if mob is moving under ai control, then stop AI movement
	toggle_ai(AI_OFF)

/mob/living/simple_animal/Logout()
	. = ..()
	toggle_ai(AI_ON)

/mob/living/simple_animal/say(message, verb = "говор[PLUR_IT_YAT(src)]", sanitize = TRUE, ignore_speech_problems = FALSE, ignore_atmospherics = FALSE, ignore_languages = FALSE, ignore_emotes = FALSE)
	. = ..()
	if(. && length(talk_sound))
		playsound(src, pick(talk_sound), 75, TRUE)

/mob/living/simple_animal/proceed_attack_results(obj/item/item, mob/living/user, params, def_zone)
	if(item.force && (item.get_final_force(user) < force_threshold || item.damtype == STAMINA))
		visible_message(
			span_warning("[user.declent_ru(NOMINATIVE)] пытается ударить [declent_ru(ACCUSATIVE)] [item.declent_ru(INSTRUMENTAL)], но удар безвредно отскакивает!"),
			span_warning("[user.declent_ru(NOMINATIVE)] пытается ударить вас [item.declent_ru(INSTRUMENTAL)], но удар безвредно отскакивает!"),
			ignored_mobs = user,
		)
		to_chat(user, span_danger("Это оружие неэффективно — оно не наносит урона!"))
		return ATTACK_CHAIN_BLOCKED

	. = ..()
	if(ATTACK_CHAIN_SUCCESS_CHECK(.) && item.force && length(damaged_sound))
		playsound(loc, pick(damaged_sound), 40, TRUE)

/mob/living/simple_animal/attack_hand(mob/living/carbon/human/M)
	. = ..()
	if(. && length(src.damaged_sound))
		playsound(src, pick(src.damaged_sound), 40, TRUE)

/mob/living/simple_animal/attack_animal(mob/living/simple_animal/M)
	. = ..()
	if(. && length(src.damaged_sound))
		playsound(src, pick(src.damaged_sound), 40, TRUE)

/mob/living/simple_animal/attack_alien(mob/living/carbon/alien/humanoid/M)
	. = ..()
	if(. && length(src.damaged_sound))
		playsound(src, pick(src.damaged_sound), 40, TRUE)

/mob/living/simple_animal/attack_larva(mob/living/carbon/alien/larva/L)
	. = ..()
	if(. && length(src.damaged_sound))
		playsound(src, pick(src.damaged_sound), 40, TRUE)

/mob/living/simple_animal/attack_slime(mob/living/simple_animal/slime/M)
	. = ..()
	if(. && length(src.damaged_sound))
		playsound(src, pick(src.damaged_sound), 40, TRUE)

/mob/living/simple_animal/attack_robot(mob/living/user)
	. = ..()
	if(. && length(src.damaged_sound))
		playsound(src, pick(src.damaged_sound), 40, TRUE)

/mob/living/simple_animal/start_pulling(atom/movable/pulled_atom, state, force = pull_force, supress_message = FALSE)
	if(pull_constraint(pulled_atom, state, supress_message))
		return ..()
	return FALSE

/mob/living/simple_animal/proc/pull_constraint(atom/movable/pulled_atom, state, supress_message = FALSE)
	return TRUE

/mob/living/simple_animal/update_movespeed()
	. = ..()
	if(cached_multiplicative_slowdown > END_GLIDE_SPEED)
		ADD_TRAIT(src, TRAIT_NO_GLIDE, SPEED_TRAIT)
	else
		REMOVE_TRAIT(src, TRAIT_NO_GLIDE, SPEED_TRAIT)

/mob/living/simple_animal/proc/step_with_glide(atom/newloc, direction, speed_override)
	if(client)
		return FALSE
	if(!direction && !newloc)
		return FALSE
	if(!direction)
		direction = get_dir(src, newloc)
	else if(!newloc)
		newloc = get_step(src, direction)
		if(!newloc)
			return FALSE
	var/adjusted_delay = isnull(speed_override) ? cached_multiplicative_slowdown : speed_override
	if(ISDIAGONALDIR(direction))
		adjusted_delay *= sqrt(2)
	. = Move(newloc, direction)
	if(adjusted_delay <= END_GLIDE_SPEED)
		set_glide_size(DELAY_TO_GLIDE_SIZE(adjusted_delay))
	else if(glide_size != DEFAULT_GLIDE_SIZE)
		set_glide_size(DEFAULT_GLIDE_SIZE)

/mob/living/simple_animal/proc/set_can_collar(new_value)
	can_collar = (new_value ? TRUE : FALSE)
	if(can_collar)
		add_strippable_element()
		return
	remove_collar(drop_location())
	RemoveElement(/datum/element/strippable)

/mob/living/simple_animal/proc/add_strippable_element()
	if(!can_collar)
		return
	AddElement(/datum/element/strippable, create_strippable_list(list(/datum/strippable_item/pet_collar)))

/mob/living/simple_animal/proc/set_leash(atom/A, radius)
	leash = A
	leash_radius = radius

/mob/living/simple_animal/deadchat_plays(mode = DEADCHAT_ANARCHY_MODE, cooldown = 12 SECONDS)
	. = AddComponent(/datum/component/deadchat_control/cardinal_movement, mode, list(), cooldown, CALLBACK(src, PROC_REF(stop_deadchat_plays)))

	if(. == COMPONENT_INCOMPATIBLE)
		return

	stop_automated_movement = TRUE

/mob/living/simple_animal/proc/stop_deadchat_plays()
	stop_automated_movement = FALSE

/mob/living/simple_animal/can_use_machinery(obj/machinery/mach)
	return

/mob/living/simple_animal/get_body_temp_heat_damage_limit()
	return maxbodytemp

/mob/living/simple_animal/get_body_temp_cold_damage_limit()
	return minbodytemp
