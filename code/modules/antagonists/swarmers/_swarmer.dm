/// List containing all swarmer mobs.
GLOBAL_LIST_EMPTY(swarmers)

/// How many organic resources are given if the analyze was failed and we teleported a carbon mob
#define SWARMER_CARBON_MOB_TELEPORT_REWARD 5

/mob/living/simple_animal/hostile/swarmer
	abstract_type = /mob/living/simple_animal/hostile/swarmer
	name = "Swarmer"
	real_name = "Swarmer"
	desc = "Напишите баг-репорт, если увидили это."
	health = 35
	maxHealth = 35
	status_flags = CANPUSH|CANWEAKEN
	icon = 'icons/mob/swarmer.dmi'
	icon_state = "swarmer_old"
	icon_living = "swarmer_old"
	speak_emote = list("гудит")
	bubble_icon = "swarmer"
	mob_size = MOB_SIZE_SMALL
	melee_damage_type = STAMINA
	damage_coeff = list(BRUTE = 1, BURN = 1, TOX = 0, CLONE = 0, STAMINA = 0, OXY = 0)
	hud_possible = list(SPECIALROLE_HUD, DIAG_STAT_HUD, DIAG_HUD)
	obj_damage = 0
	friendly = "щипает"
	faction = list(ROLE_SWARMER)
	AIStatus = AI_OFF
	wander = 0
	attacktext = "бьёт током"
	attack_sound = 'sound/effects/empulse.ogg'
	deathmessage = "взрывается с резким хлопком!"
	del_on_death = 1
	loot = list(/obj/effect/decal/cleanable/blood/gibs/robot, /obj/item/stack/ore/bluespace_crystal)
	light_color = LIGHT_COLOR_CYAN
	light_range = 3
	light_on = FALSE
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	hud_type = /datum/hud/swarmer
	atmos_requirements = list("min_oxy" = 0, "max_oxy" = 0, "min_tox" = 0, "max_tox" = 0, "min_co2" = 0, "max_co2" = 0, "min_n2" = 0, "max_n2" = 0)
	unsuitable_atmos_damage = 0
	move_force = MOVE_FORCE_DEFAULT
	pull_force = PULL_FORCE_DEFAULT
	pressure_resistance = 100
	allows_unconscious = TRUE
	/// Text used in core tgui and sent to client to tell about current class abilities
	var/swarmer_class_info = "Вы не должны это видеть."
	/// How much time does it take to dismantle a machine
	var/dismantle_speed = NORMAL_SWARMER_DISMANTLE_DELAY
	/// How many items from a stack can we consume at once
	var/stack_extract_amount = 3
	/// How many resources does it require to swap to this class from an existing one
	var/swap_resource_cost = 0
	/// Can swarmers swap to this type in core?
	var/can_swap_to = FALSE
	/// Reference to swarmer team
	var/datum/team/swarmer_team/team
	/// Spark system (since we use them a lot)
	var/datum/effect_system/spark_spread/spark_system
	/// Mmi inside contents if this swarmer is from a cyborg
	var/obj/item/mmi/mmi

/mob/living/simple_animal/hostile/swarmer/Initialize(mapload)
	. = ..()
	GLOB.swarmers += src
	RegisterSignal(src, COMSIG_LIVING_UNARMED_ATTACK, PROC_REF(on_unarmed_attack))
	spark_system = new
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)
	add_language(LANGUAGE_HIVE_SWARMER)
	ADD_TRAIT(src, TRAIT_NEGATES_GRAVITY, INNATE_TRAIT)
	updatename()

	var/datum/atom_hud/data/diagnostic/diag_hud = GLOB.huds[DATA_HUD_DIAGNOSTIC]
	diag_hud.show_to(src)
	diag_hud.add_atom_to_hud(src)
	diag_hud_set_swarmerhealth()
	diag_hud_set_swarmerstat()

	grant_actions_by_list(GLOB.common_swarmer_actions)
	grant_actions_by_list(GLOB.swarmer_actions_by_type[type])

/mob/living/simple_animal/hostile/swarmer/ComponentInitialize()
	AddComponent( \
		/datum/component/animal_temperature, \
		maxbodytemp = INFINITY, \
		minbodytemp = 0, \
	)
	AddComponent(\
		/datum/component/ghost_direct_control, \
		ban_type = ROLE_SWARMER, \
		poll_candidates = FALSE, \
		after_assumed_control = CALLBACK(src, PROC_REF(add_datum_if_not_exist)), \
	)

/// Adds antag datum and updates team variable
/mob/living/simple_animal/hostile/swarmer/proc/add_datum_if_not_exist()
	if(mind && !mind.has_antag_datum(/datum/antagonist/swarmer))
		mind.add_antag_datum(/datum/antagonist/swarmer, /datum/team/swarmer_team)
	team = GLOB.antagonist_teams[/datum/team/swarmer_team]

/mob/living/simple_animal/hostile/swarmer/med_hud_set_health()
	return diag_hud_set_swarmerhealth()

/mob/living/simple_animal/hostile/swarmer/med_hud_set_status()
	return diag_hud_set_swarmerstat()

/mob/living/simple_animal/hostile/swarmer/proc/diag_hud_set_swarmerhealth()
	if(stat == DEAD)
		set_hud_image_state(DIAG_HUD, "huddiagdead")
	else
		set_hud_image_state(DIAG_HUD, "huddiag[RoundDiagBar(health/maxHealth)]")

/mob/living/simple_animal/hostile/swarmer/proc/diag_hud_set_swarmerstat()
	if(stat == DEAD)
		set_hud_image_state(DIAG_STAT_HUD, "huddead2")
	else if(stat == UNCONSCIOUS)
		set_hud_image_state(DIAG_STAT_HUD, "hudoffline")
	else
		set_hud_image_state(DIAG_STAT_HUD, "hudstat")

/mob/living/simple_animal/hostile/swarmer/Destroy()
	GLOB.swarmers -= src
	QDEL_NULL(spark_system)
	UnregisterSignal(src, COMSIG_LIVING_UNARMED_ATTACK)
	team = null
	handle_mmi_on_destroy()
	return ..()

/// Proc used on destroy if we have a mmi inside
/mob/living/simple_animal/hostile/swarmer/proc/handle_mmi_on_destroy()
	if(!mmi || !mind)
		return

	mind.remove_antag_datum(/datum/antagonist/swarmer)
	mind.transfer_to(mmi.brainmob)
	mmi.forceMove(get_turf(src))
	addtimer(CALLBACK(mmi.brainmob, TYPE_PROC_REF(/mob, offer_ghostize)), 10 SECONDS, TIMER_DELETE_ME)
	mmi = null

/// Just some sparks on death.
/mob/living/simple_animal/hostile/swarmer/death(gibbed)
	spark_system.start()
	return ..()

/mob/living/simple_animal/hostile/swarmer/get_ru_names()
	return alist(
		NOMINATIVE = "свармер",
		GENITIVE = "свармера",
		DATIVE = "свармеру",
		ACCUSATIVE = "свармера",
		INSTRUMENTAL = "свармером",
		PREPOSITIONAL = "свармере"
	)

/mob/living/simple_animal/hostile/swarmer/proc/updatename()
	real_name = "[name] [rand(100, 999)] — [pick(GLOB.greek_letters)]"
	name = real_name

/mob/living/simple_animal/hostile/swarmer/get_status_tab_items()
	var/list/status_tab_data = ..()
	. = status_tab_data
	status_tab_data[++status_tab_data.len] = list("Металлические ресурсы: ", team.metallic_resources)
	if(team.swarmer_core)
		status_tab_data[++status_tab_data.len] = list("Здоровье ядра: ", "[team.swarmer_core.obj_integrity]/[team.swarmer_core.max_integrity]")

/// Swarmers get damaged on emp
/mob/living/simple_animal/hostile/swarmer/emp_act(severity)
	..()
	adjustHealth(SWARMER_EMP_DAMAGE(severity), forced = TRUE)

/mob/living/simple_animal/hostile/swarmer/electrocute_act(shock_damage, atom/source, siemens_coeff = 1, flags = NONE, jitter_time = 10 SECONDS, stutter_time = 6 SECONDS, stun_duration = 4 SECONDS)
	if(!(flags & SHOCK_TESLA))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/swarmer/check_ear_prot()
	return HEARING_PROTECTION_TOTAL

/// Swarmer projectiles pass through swarmers
/mob/living/simple_animal/hostile/swarmer/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(is_swarmerprojectile(mover))
		return TRUE

// Handles dealing actual damage to non humans.
/mob/living/simple_animal/hostile/swarmer/AttackingTarget()
	if(isswarmer(target))
		return FALSE

	if(a_intent == INTENT_GRAB)
		pulled(target)
		return TRUE

	. = ..()
	if(!. || !isliving(target) || ishuman(target))
		return

	var/mob/living/difficult_target = target
	var/damage = rand(melee_damage_lower, melee_damage_upper)
	difficult_target.apply_damage(damage, BURN, blocked = difficult_target.getarmor(null, MELEE))

/**
 * Unarmed_Attack signal proc
 *
 * Redirects all attacks to be handled by swarmer_act return values
 */
/mob/living/simple_animal/hostile/swarmer/proc/on_unarmed_attack(datum/source, atom/movable/atom, proximity_flag, list/modifiers)
	SIGNAL_HANDLER
	return handle_swarmer_act(atom, proximity_flag, modifiers)

/**
 * Handles swarmer_act main flag returns and proc separation.
 *
 * Returns COMPONENT_CANCEL_ATTACK_CHAIN if we fully cancel the attack
 */
/mob/living/simple_animal/hostile/swarmer/proc/handle_swarmer_act(atom/movable/atom, proximity_flag, list/modifiers)
	. = COMPONENT_CANCEL_ATTACK_CHAIN
	var/swarmer_act_result = atom.swarmer_act(src)
	if(swarmer_act_result & SWARMER_ACT_RIGHT_CLICK_DEFAULT)
		if(LAZYACCESS(modifiers, RIGHT_CLICK))
			return FALSE

	if(swarmer_act_result & SWARMER_ACT_POSSIBLE)
		return handle_possible_swarmer_act(atom, swarmer_act_result, proximity_flag, modifiers)

	if(swarmer_act_result & SWARMER_ACT_IMPOSSIBLE)
		return handle_impossible_swarmer_act(atom, swarmer_act_result, proximity_flag, modifiers)

	stack_trace("Swarmer act was called without either of the two main flags. Atom called on: [atom.type], act return value: [swarmer_act_result].")

/**
 * Handles swarmer_act calls that returned SWARMER_ACT_IMPOSSIBLE flag.
 *
 * Returns COMPONENT_CANCEL_ATTACK_CHAIN if we fully cancel the attack
 */
/mob/living/simple_animal/hostile/swarmer/proc/handle_impossible_swarmer_act(atom/movable/atom, swarmer_act_result, proximity_flag, list/modifiers)
	. = COMPONENT_CANCEL_ATTACK_CHAIN
	if(swarmer_act_result & SWARMER_ACT_IMPOSSIBLE_REASON_DEFAULT)
		return FALSE

	changeNext_move(CLICK_CD_MELEE)
	if(swarmer_act_result == SWARMER_ACT_IMPOSSIBLE) // no reason specified
		balloon_alert(src, "нельзя!")
		return

	if(swarmer_act_result & SWARMER_ACT_IMPOSSIBLE_REASON_OVERRIDE)
		return

	if(swarmer_act_result & SWARMER_ACT_IMPOSSIBLE_REASON_ENERGY)
		balloon_alert(src, "повредит электроэнергию!")
	else if(swarmer_act_result & SWARMER_ACT_IMPOSSIBLE_REASON_LIVING)
		balloon_alert(src, "повредит жизни экипажа!")
	else if(swarmer_act_result & SWARMER_ACT_IMPOSSIBLE_REASON_ATMOS)
		balloon_alert(src, "повредит системе воздуха!")
	else if(swarmer_act_result & SWARMER_ACT_IMPOSSIBLE_REASON_TEAM)
		balloon_alert(src, "повредит команде!")

/**
 * Handles swarmer_act calls that returned SWARMER_ACT_POSSIBLE flag.
 *
 * Returns COMPONENT_CANCEL_ATTACK_CHAIN if we fully cancel the attack
 */
/mob/living/simple_animal/hostile/swarmer/proc/handle_possible_swarmer_act(atom/movable/atom, swarmer_act_result, proximity_flag, list/modifiers)
	. = COMPONENT_CANCEL_ATTACK_CHAIN
	if(swarmer_act_result == SWARMER_ACT_POSSIBLE)
		CRASH("Swarmer act returned only SWARMER_ACT_POSSIBLE flag, which should not happen. Atom: [atom.type].")

	changeNext_move(CLICK_CD_MELEE)
	if(atom.resistance_flags & INDESTRUCTIBLE)
		balloon_alert(src, "невозможно сломать!")
		return

	var/datum/callback/action_cb
	if(swarmer_act_result & SWARMER_ACT_POSSIBLE_ACTION_DAMAGE)
		action_cb = CALLBACK(src, PROC_REF(damage_object), atom)
	else if(swarmer_act_result & SWARMER_ACT_POSSIBLE_ACTION_CONSUME)
		action_cb = CALLBACK(src, PROC_REF(extract_resources), atom)
	else if(swarmer_act_result & SWARMER_ACT_POSSIBLE_ACTION_DISMANTLE)
		action_cb = CALLBACK(src, PROC_REF(dismantle_machine), atom)
	else if(swarmer_act_result & SWARMER_ACT_POSSIBLE_ACTION_DESTROY)
		action_cb = CALLBACK(src, PROC_REF(destroy_object), atom)

	if(!action_cb)
		CRASH("Swarmer act returned SWARMER_ACT_POSSIBLE flag with none of the correct flag combinations. Atom: [atom.type], flag: [swarmer_act_result]")

	if(isitem(atom)) // we can skip all checks if this is an item
		action_cb.Invoke()
		return

	// now we check if its atmos important (blocks air flow)
	var/blocks_air = !atom.CanAtmosPass(NORTH) || !atom.CanAtmosPass(WEST) || !atom.CanAtmosPass(EAST) || !atom.CanAtmosPass(SOUTH)
	if(!blocks_air)
		action_cb.Invoke()
		return

	// and if we are, check if its space nearby or supermatter
	var/turf/atom_turf = get_turf(atom)
	for(var/turf/turf as anything in atom_turf.AdjacentTurfs(cardinal_only = TRUE))
		if(isspaceturf(turf) || istype(get_area(turf), /area/station/engineering/supermatter))
			balloon_alert(src, "нельзя, опасная среда!")
			return

	action_cb.Invoke()

/**
 * Proc for organic processing.
 *
 * Handles do_after and tries to send the item to a processer.
 */
/mob/living/simple_animal/hostile/swarmer/proc/send_organic_processer_signal(obj/item, delay = 0)
	if(delay > 0)
		balloon_alert(src, "отправка...")
		var/atom/delay_target = item ? item : src // The item can be null intentionally
		if(!do_after(src, delay, delay_target, max_interact_count = 1))
			balloon_alert(src, "сбито!")
			return

	var/process_result = team.try_process_organic(item)
	if(process_result & SWARMER_PROCESS_FOUND)
		spark_system.start()
		balloon_alert(src, "успешно отправлено!")
		playsound(loc, 'sound/swarmer/swarmer_send.ogg', 100, TRUE)
		return

	if(process_result & SWARMER_PROCESS_NONE)
		balloon_alert(src, "нету переработчиков!")
	else if(process_result & SWARMER_PROCESS_BUSY)
		balloon_alert(src, "нету свободных обработчиков!")
	else
		CRASH("Swarmer team try_process_organic returned none of the supposed bitflags. Return value: [process_result]")

/**
 * Proc used to disperse of mobs.
 *
 * Handles do_after and tries to send the mob to an analyzer.
 * If there are no free analyzers, we teleport the target randomly.
 */
/mob/living/simple_animal/hostile/swarmer/proc/try_analyze(mob/living/target)
	balloon_alert(src, "отправка...")
	if(!do_after(src, SWARMER_SEND_ANALYZER_DELAY, target, max_interact_count = 1))
		balloon_alert(src, "сбито!")
		return

	var/analyze_result = team.try_analyze_mob(target)
	if(analyze_result & SWARMER_ANALYZE_FOUND)
		balloon_alert(src, "отправлено в анализатор!")
		playsound(loc, 'sound/swarmer/swarmer_send.ogg', 100, TRUE)
		spark_system.start()
		return

	if(analyze_result & SWARMER_ANALYZE_NONE)
		balloon_alert(src, "нету анализаторов, телепорт!")
	else if(analyze_result & SWARMER_ANALYZE_BUSY)
		balloon_alert(src, "анализаторы заняты, телепорт!")
	else
		CRASH("Swarmer team try_analyze_proc returned none of the supposed bitflags. Return value: [analyze_result]")

	spark_system.start()
	fail_disperse_teleport(target)

/**
 * Proc called if no free organic analyzers were found
 *
 * Puts restrains on target and teleports them randomly.
 */
/mob/living/simple_animal/hostile/swarmer/proc/fail_disperse_teleport(mob/living/target)
	var/turf/safe_turf = find_safe_turf(z, TRUE, TRUE)
	if(!safe_turf)
		return

	if(iscarbon(target))
		adjust_swarmer_organic_resources(SWARMER_CARBON_MOB_TELEPORT_REWARD)
		var/mob/living/carbon/carbon_target = target
		if(!carbon_target.handcuffed)
			carbon_target.apply_restraints(new /obj/item/restraints/handcuffs/energy/used(null), ITEM_SLOT_HANDCUFFED, TRUE)

	target.Sleeping(10 SECONDS)
	do_teleport(target, safe_turf)

/// Proc used to convert cyborgs to swarmers.
/mob/living/simple_animal/hostile/swarmer/proc/try_convert(mob/living/silicon/robot/target)
	if(!target.mind)
		balloon_alert(src, "не имеет разума!")
		return
	balloon_alert(src, "пересобираем...")
	if(!do_after(src, 15 SECONDS, target, max_interact_count = 1))
		balloon_alert(src, "сбито!")
		return
	var/mob/living/simple_animal/hostile/swarmer/combat/new_swarmer = new(get_turf(target))
	if(target.mmi)
		new_swarmer.mmi = target.mmi // Save a reference to mmi in src
		target.mmi.forceMove(new_swarmer) // Forcemove mmi into new swarmer
		target.mmi = null // Clean the reference to mmi in robot
	target.mind.transfer_to(new_swarmer)
	balloon_alert(src, "успех!")
	new_swarmer.spark_system.start()
	add_conversion_logs(target, "Converted into [new_swarmer.name].")
	qdel(target)

/// Proc called in swarmer_act to adjust resources and destroy target
/mob/living/simple_animal/hostile/swarmer/proc/extract_resources(atom/movable/target)
	var/resource_gain = target.integrate_amount()
	if(isnull(resource_gain))
		CRASH("[target.type] swarmer_act uses consume return value, yet integrate_amount() proc returned null.")

	if(!resource_gain)
		balloon_alert(src, "не совместимо!")
		return FALSE

	. = TRUE
	do_attack_animation(target, no_effect = TRUE)
	var/obj/effect/temp_visual/swarmer/integrate/integrate_effect = new(get_turf(target))
	integrate_effect.adjust_size(target)
	if(!isstack(target))
		adjust_swarmer_metallic_resources(resource_gain, TRUE)
		qdel(target)
		return

	var/obj/item/stack/stack_item = target
	var/stack_amount_consumed = min(stack_extract_amount, stack_item.amount)
	adjust_swarmer_metallic_resources(resource_gain * stack_amount_consumed, TRUE)
	stack_item.use(stack_amount_consumed)

/// Proc called in swarmer_act to damage target.
/mob/living/simple_animal/hostile/swarmer/proc/damage_object(atom/movable/target)
	do_attack_animation(target, no_effect = TRUE)
	var/obj/effect/temp_visual/swarmer/disintegration/disintegrate_effect = new(get_turf(target))
	disintegrate_effect.adjust_size(target)
	target.ex_act(EXPLODE_LIGHT) // This is what actually damages structures on swarmer_act

/// Proc called in swarmer_act to destroy the target.
/mob/living/simple_animal/hostile/swarmer/proc/destroy_object(atom/movable/target)
	do_attack_animation(target, no_effect = TRUE)
	var/obj/effect/temp_visual/swarmer/disintegration/disintegrate_effect = new(get_turf(target))
	disintegrate_effect.adjust_size(target)
	qdel(target)

/// Proc called in swarmer_act to dismantle machinery.
/mob/living/simple_animal/hostile/swarmer/proc/dismantle_machine(obj/machinery/target)
	do_attack_animation(target, no_effect = TRUE)
	balloon_alert(src, "разбор...")
	var/obj/effect/temp_visual/swarmer/dismantle/dismantle_effect = new(get_turf(target))
	dismantle_effect.adjust_size(target)
	if(!do_after(src, dismantle_speed, target, max_interact_count = 1))
		return
	balloon_alert(src, "успех!")
	target.deconstruct(TRUE)

/// Proc used to toggle light on hud
/mob/living/simple_animal/hostile/swarmer/proc/toggle_light()
	if(!light_on && is_ventcrawling(src))
		to_chat(src, span_warning("Нельзя переключить свет в вентиляции!"))
		return
	set_light_on(!light_on)

/// Proc used to communicate with other swarmers
/mob/living/simple_animal/hostile/swarmer/proc/contact_swarmers()
	var/message = tgui_input_text(src, "Передайте сообщение другим \"Свармерам\"", "Канал \"Свармеров\"")
	if(!message)
		return

	message = span_swarmeritalic("<b>[name]:</b> [message]")
	relay_to_list_and_observers(message, GLOB.swarmers, src, MESSAGE_TYPE_RADIO)
	add_say_logs(src, message, language = "SWARMER")

/// Constructs a swarmer catwalk on given turf
/mob/living/simple_animal/hostile/swarmer/proc/construct_catwalk(turf/target_turf)
	balloon_alert(src, "постройка...")
	if(!do_after(src, 3 SECONDS, max_interact_count = 1))
		balloon_alert(src, "провал!")
		return

	if(!adjust_swarmer_metallic_resources(-2))
		balloon_alert(src, "недостаточно ресурсов!")
		return

	balloon_alert(src, "успех!")
	new /obj/structure/lattice/catwalk/fireproof/swarmer_catwalk(target_turf)

#undef SWARMER_CARBON_MOB_TELEPORT_REWARD

/// Tries to send a mob to the processer, or teleport them randomly if none exist
/mob/living/attack_swarmer_secondary(mob/living/simple_animal/hostile/swarmer/user, list/modifiers)
	user.try_analyze(src)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/mob/living/simple_animal/hostile/swarmer/attack_swarmer_secondary(mob/living/simple_animal/hostile/swarmer/user, list/modifiers)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/// Tries to convert a cyborg into a swarmer
/mob/living/silicon/robot/attack_swarmer_secondary(mob/living/simple_animal/hostile/swarmer/user, list/modifiers)
	user.try_convert(src)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/effect/temp_visual/swarmer
	icon = 'icons/effects/swarmer.dmi'
	layer = BELOW_MOB_LAYER

/// Use this proc to adjust size according to target.
/obj/effect/temp_visual/swarmer/proc/adjust_size(atom/target)
	pixel_x = target.pixel_x
	pixel_y = target.pixel_y
	pixel_z = target.pixel_z

/obj/effect/temp_visual/swarmer/Initialize(mapload)
	. = ..()
	playsound(loc, SFX_SPARKS, 100, TRUE)

/obj/effect/temp_visual/swarmer/disintegration
	icon_state = "disintegrate"

/obj/effect/temp_visual/swarmer/dismantle
	icon_state = "dismantle"
	duration = 25

/obj/effect/temp_visual/swarmer/integrate
	icon_state = "integrate"
	duration = 5

