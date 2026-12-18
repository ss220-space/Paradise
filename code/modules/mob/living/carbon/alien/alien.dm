#define ALIEN_BURN_MOD 1.25
#define ALIEN_BRUTE_MOD 0.75

/mob/living/carbon/alien
	name = "alien"
	voice_name = "alien"
	speak_emote = list("шипит")
	tts_seed = "Ladyvashj"
	bubble_icon = "alien"
	icon = 'icons/mob/alien.dmi'
	gender = NEUTER
	dna = null
	ventcrawler_trait = TRAIT_VENTCRAWLER_ALIEN
	abstract_type = /mob/living/carbon/alien
	blocks_emissive = EMISSIVE_BLOCK_UNIQUE
	var/nightvision_enabled = FALSE
	nightvision = 4
	rotate_on_lying = 0

	verb_say = "шипит"
	verb_ask = "вопросительно шипит"
	verb_exclaim = "рычит"
	verb_yell = "ревёт"

	blood_color = BLOOD_COLOR_XENO
	looting_icon_mode = LOOT_ICON_ICON_TO_HTML

	var/obj/item/card/id/wear_id = null // Fix for station bounced radios -- Skie
	var/has_fine_manipulation = FALSE
	var/move_delay_add = 0 // movement delay to add
	var/caste_movement_delay = 0

	status_flags = CANPARALYSE |CANPUSH| CANUNCONSCIOUS

	var/attack_damage = 25
	var/armour_penetration = 20
	var/disarm_stamina_damage = 30
	var/obj_damage = 60
	/// Durability damage dealt to a shield when it parries this alien's unarmed attack.
	var/shield_damage = 120
	var/devour_time = 3 SECONDS
	var/environment_smash = ENVIRONMENT_SMASH_STRUCTURES
	var/time_to_open_doors = 5 SECONDS

	var/large = FALSE
	var/heat_protection = 0.5
	dirslash_enabled = TRUE

	var/antag_datum_type = /datum/antagonist/xenomorph
	var/role_text = ""

	var/can_evolve = FALSE
	var/evolution_points = 0
	var/max_evolution_points = 200

	/// See [/proc/genderize_decode] for more info.
	var/death_message = "изда%(ет,ют)% тихий гортанный звук, зелёная кровь пузырится из %(его,её,его,их)% пасти..."
	var/death_sound = 'sound/voice/hiss6.ogg'

	var/list/speech_sounds = list('sound/creatures/alien/xeno_talk.ogg', 'sound/creatures/alien/xeno_talk2.ogg', 'sound/creatures/alien/xeno_talk3.ogg')

	var/datum/action/innate/alien/thermal_toogle/thermal_toogle
	var/static/praetorian_count = 0
	var/static/queen_count = 0
	var/static/queen_maximum = 0

	var/datum/action/innate/alien/toggle_queen_arrow/queen_arrow
	var/datum/action/innate/alien/sprite_toggle/sprite_toggle
	/// Delay before a speed penalty outside the resin.
	var/off_resin_grace = 8 SECONDS
	var/off_resin_timer_id
	/// Is the speed penalty active outside of resin?
	var/off_resin_slowed = FALSE

/mob/living/carbon/alien/Initialize(mapload)
	. = ..()
	create_reagents(1000)
	ASSIGN_GAME_VERB(src, /mob/living, mob_sleep)
	thermal_toogle = new
	thermal_toogle.Grant(src)

	for(var/organ_path in get_caste_organs())
		new organ_path(src)

	if(caste_movement_delay)
		update_alien_speed()

	if(!isalienqueen(src) && !istype(src, /mob/living/carbon/alien/larva) && !istype(src, /mob/living/carbon/alien/humanoid/empress))
		queen_arrow = new
		queen_arrow.Grant(src)

	if(!istype(src, /mob/living/carbon/alien/larva))
		sprite_toggle = new
		sprite_toggle.Grant(src)

	GLOB.aliens_list += src

/mob/living/carbon/alien/Destroy()
	clear_off_resin_slow()
	if(thermal_toogle)
		thermal_toogle.Remove(src)
		thermal_toogle = null
	if(queen_arrow)
		queen_arrow.Remove(src)
		queen_arrow = null
	if(sprite_toggle)
		sprite_toggle.Remove(src)
		sprite_toggle = null
	GLOB.aliens_list -= src
	return ..()

/mob/living/carbon/alien/proc/update_datum()
	var/datum/old_datum = mind.has_antag_datum(/datum/antagonist/xenomorph)
	if(old_datum)
		if(old_datum.type != antag_datum_type)
			mind.remove_antag_datum(old_datum)
		else
			return
	mind.add_antag_datum(antag_datum_type, /datum/team/xenomorph)

/**
 * Returns the list of type paths of the organs that we need to insert into this particular xeno upon its creation
 */
/mob/living/carbon/alien/proc/get_caste_organs()
	RETURN_TYPE(/list/obj/item/organ/internal)
	return list(
		/obj/item/organ/internal/brain/xeno,
		/obj/item/organ/internal/xenos/hivenode,
		/obj/item/organ/internal/ears
	)

/mob/living/carbon/alien/get_status_tab_items()
	var/list/status_tab_data = ..()
	. = status_tab_data
	status_tab_data[++status_tab_data.len] = list("Намерение:", "[a_intent]")
	status_tab_data[++status_tab_data.len] = list("Режим передвижения:", "[m_intent]")
	if(can_evolve)
		status_tab_data[++status_tab_data.len] = list("Evolution progress:", "[evolution_points]/[max_evolution_points]")

/mob/living/carbon/alien/get_default_language()
	if(default_language)
		return default_language
	return GLOB.all_languages[LANGUAGE_XENOS]

/mob/living/carbon/alien/say_quote(message, datum/language/speaking = null)
	var/ending = copytext(message, length(message))

	if(speaking && (speaking.name != "Galactic Common"))						//this is so adminbooze xenos speaking common have their custom verbs,
		return genderize_decode(src, speaking.get_spoken_verb(ending))          //and use normal verbs for their own languages and non-common languages
	else
		return ..()

/mob/living/carbon/alien/say/(message, verb = "говор[PLUR_IT_YAT(src)]", sanitize = TRUE, ignore_speech_problems = FALSE, ignore_atmospherics = FALSE, ignore_languages = FALSE, ignore_emotes = FALSE)
	. = ..()
	playsound(get_turf(src), pick(speech_sounds), 20, TRUE)

/mob/living/carbon/alien/adjustToxLoss(
	amount = 0,
	updating_health = TRUE,
	blocked = 0,
	forced = FALSE,
	used_weapon = null,
)
	return STATUS_UPDATE_NONE

/mob/living/carbon/alien/get_incoming_damage_modifier(
	damage = 0,
	damagetype = BRUTE,
	def_zone = null,
	sharp = FALSE,
	used_weapon = null,
)
	. = ..()

	switch(damagetype)
		if(BRUTE)
			. *= ALIEN_BRUTE_MOD
		if(BURN)
			. *= ALIEN_BURN_MOD
	if(is_on_alien_weeds())
		. *= 0.9
	if(has_status_effect(/datum/status_effect/xeno_pheromone/warding))
		. *= 0.9
	if(has_status_effect(/datum/status_effect/xeno_fruit_protection))
		. *= 0.85

/mob/living/carbon/alien/check_eye_prot()
	return FLASH_PROTECTION_WELDER

/mob/living/carbon/alien/handle_environment(datum/gas_mixture/readonly_environment)
	if(!readonly_environment)
		return

	var/loc_temp = get_temperature(readonly_environment)

//	to_chat(world, "Loc temp: [loc_temp] - Body temp: [bodytemperature] - Fireloss: [getFireLoss()] - Fire protection: [heat_protection] - Location: [loc] - src: [src]")

	// Aliens are now weak to fire.

	//After then, it reacts to the surrounding atmosphere based on your thermal protection
	if(!on_fire) // If you're on fire, ignore local air temperature
		if(loc_temp > bodytemperature)
			//Place is hotter than we are
			var/thermal_protection = heat_protection //This returns a 0 - 1 value, which corresponds to the percentage of protection based on what you're wearing and what you're exposed to.
			if(thermal_protection < 1)
				adjust_bodytemperature((1-thermal_protection) * ((loc_temp - bodytemperature) / BODYTEMP_HEAT_DIVISOR))
		else
			adjust_bodytemperature(1 * ((loc_temp - bodytemperature) / BODYTEMP_HEAT_DIVISOR))
		//	bodytemperature -= max((loc_temp - bodytemperature / BODYTEMP_AUTORECOVERY_DIVISOR), BODYTEMP_AUTORECOVERY_MINIMUM)

	// +/- 50 degrees from 310.15K is the 'safe' zone, where no damage is dealt.
	if(bodytemperature > 360.15)
		//Body temperature is too hot.
		throw_alert("alien_fire", /atom/movable/screen/alert/alien_fire)
		switch(bodytemperature)
			if(360 to 400)
				apply_damage(HEAT_DAMAGE_LEVEL_1, BURN)
			if(400 to 460)
				apply_damage(HEAT_DAMAGE_LEVEL_2, BURN)
			if(460 to INFINITY)
				if(on_fire)
					apply_damage(HEAT_DAMAGE_LEVEL_3, BURN)
				else
					apply_damage(HEAT_DAMAGE_LEVEL_2, BURN)
	else
		clear_alert("alien_fire")

/mob/living/carbon/alien/IsAdvancedToolUser()
	return has_fine_manipulation

/mob/living/carbon/alien/Weaken(amount, ignore_canweaken)
	. = ..()
	if(. && check_incapacitating_immunity(CANWEAKEN, ignore_canweaken) && amount && !large)
		// add some movement delay
		move_delay_add = min(move_delay_add + round(amount / 5), 10)
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/alien_stun_delay, multiplicative_slowdown = move_delay_add)

/mob/living/carbon/alien/SetWeakened(amount, ignore_canweaken)
	. = ..()
	if(. && check_incapacitating_immunity(CANWEAKEN, ignore_canweaken) && amount && !large)
		// add some movement delay
		move_delay_add = min(move_delay_add + round(amount / 5), 10)
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/alien_stun_delay, multiplicative_slowdown = move_delay_add)
	else if(amount == 0)
		move_delay_add = 0
		remove_movespeed_modifier(/datum/movespeed_modifier/alien_stun_delay)

/mob/living/carbon/alien/update_stamina()
	return

/mob/living/carbon/alien/lying_angle_on_movement(direct)
	return

/mob/living/carbon/alien/on_lying_down(new_lying_angle)
	. = ..()
	update_icons()

/mob/living/carbon/alien/on_standing_up()
	. = ..()
	update_icons()

/mob/living/carbon/alien/proc/update_alien_speed()
	add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/alien_speed, multiplicative_slowdown = caste_movement_delay)

/mob/living/carbon/alien/proc/is_off_resin_slow_exempt()
	if(istype(src, /mob/living/carbon/alien/larva))
		return TRUE
	if(isalienhunter(src))
		return TRUE
	return FALSE

/mob/living/carbon/alien/proc/handle_resin_movement()
	if(stat == DEAD || is_off_resin_slow_exempt() || is_on_alien_weeds())
		clear_off_resin_slow()
		return
	if(off_resin_slowed || off_resin_timer_id)
		return
	off_resin_timer_id = addtimer(CALLBACK(src, PROC_REF(apply_off_resin_slow)), off_resin_grace, TIMER_UNIQUE | TIMER_STOPPABLE)

/mob/living/carbon/alien/proc/apply_off_resin_slow()
	off_resin_timer_id = null
	if(QDELETED(src) || stat == DEAD || is_off_resin_slow_exempt() || is_on_alien_weeds())
		return
	off_resin_slowed = TRUE
	add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/alien_off_resin, multiplicative_slowdown = 0.25)
	apply_status_effect(/datum/status_effect/xeno_off_resin)

/mob/living/carbon/alien/proc/clear_off_resin_slow()
	if(off_resin_timer_id)
		deltimer(off_resin_timer_id)
		off_resin_timer_id = null
	if(off_resin_slowed)
		off_resin_slowed = FALSE
		remove_movespeed_modifier(/datum/movespeed_modifier/alien_off_resin)
	remove_status_effect(/datum/status_effect/xeno_off_resin)

/mob/living/carbon/alien/getDNA()
	return null

/mob/living/carbon/alien/setDNA()
	return

/mob/living/carbon/alien/proc/nightvisiontoggle()
	if(!nightvision_enabled)
		lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
		nightvision = 8
		nightvision_enabled = TRUE
		usr.hud_used.nightvisionicon.icon_state = "nightvision1"
	else if(nightvision_enabled)
		lighting_alpha = initial(lighting_alpha)
		nightvision_enabled = FALSE
		usr.hud_used.nightvisionicon.icon_state = "nightvision0"

	update_sight()
	if(is_ventcrawling(src))
		update_pipe_vision()

/mob/living/carbon/alien/assess_threat(mob/living/simple_animal/bot/secbot/judgebot, lasercolor)
	if(judgebot.emagged == 2)
		return 10 //Everyone is a criminal!
	var/threatcount = 0

	//Securitrons can't identify aliens
	if(!lasercolor && judgebot.idcheck)
		threatcount += 4

	//Lasertag bullshit
	if(lasercolor)
		if(lasercolor == "b")//Lasertag turrets target the opposing team, how great is that? -Sieve
			if((istype(r_hand,/obj/item/gun/energy/laser/tag/red)) || (istype(l_hand,/obj/item/gun/energy/laser/tag/red)))
				threatcount += 4

		if(lasercolor == "r")
			if((istype(r_hand,/obj/item/gun/energy/laser/tag/blue)) || (istype(l_hand,/obj/item/gun/energy/laser/tag/blue)))
				threatcount += 4

		return threatcount

	//Check for weapons
	if(judgebot.weaponscheck)
		if(judgebot.check_for_weapons(l_hand))
			threatcount += 4
		if(judgebot.check_for_weapons(r_hand))
			threatcount += 4

	//Mindshield implants imply trustworthyness
	if(ismindshielded(src))
		threatcount -= 1

	return threatcount

/*----------------------------------------
Proc: AddInfectionImages()
Des: Gives the client of the alien an image on each infected mob.
----------------------------------------*/
/mob/living/carbon/alien/proc/AddInfectionImages()
	if(client)
		for(var/mob/living/C in GLOB.mob_list)
			if(HAS_TRAIT(C, TRAIT_XENO_HOST))
				var/obj/item/organ/internal/body_egg/alien_embryo/A = C.get_int_organ(/obj/item/organ/internal/body_egg/alien_embryo)
				if(A)
					var/I = image('icons/mob/alien.dmi', loc = C, icon_state = "infected[A.stage]")
					client.images += I
	return

/*----------------------------------------
Proc: RemoveInfectionImages()
Des: Removes all infected images from the alien.
----------------------------------------*/
/mob/living/carbon/alien/proc/RemoveInfectionImages()
	if(client)
		for(var/image/I in client.images)
			if(dd_hasprefix_case(I.icon_state, "infected"))
				qdel(I)
	return

/mob/living/carbon/proc/get_plasma()
	var/obj/item/organ/internal/xenos/plasmavessel/vessel = get_int_organ(/obj/item/organ/internal/xenos/plasmavessel)
	if(!vessel)
		return FALSE

	return vessel.stored_plasma

/**
 * Adjust_alien_plasma just requires the plasma amount, so admins can easily varedit it and stuff.
 * Updates the spell's actions on use as well, so they know when they can or can't use their powers.
 */
/mob/living/carbon/proc/adjust_alien_plasma(amount)
	var/obj/item/organ/internal/xenos/plasmavessel/vessel = get_int_organ(/obj/item/organ/internal/xenos/plasmavessel)
	if(!vessel)
		return
	vessel.stored_plasma = clamp(vessel.stored_plasma + amount, 0, vessel.max_plasma)
	for(var/datum/action/cooldown/spell/action in mob_spell_list)
		action.UpdateButtonIcon()

/**
 * Although this is on the carbon level, we only want this proc'ing for aliens that do have this hud.
 * Only humanoid aliens do at the moment, so we have a check and carry the owner just to make sure.
 */
/mob/living/carbon/proc/update_plasma_display(mob/owner, update_buttons = FALSE)
	if(update_buttons)
		for(var/datum/action/cooldown/spell/action in mob_spell_list)
			action.UpdateButtonIcon()

	if(!hud_used || !isalien(owner)) //clientless aliens or non aliens
		return

	hud_used.alien_plasma_display.maptext = "<div align='center' valign='middle' style='position:relative; top:0px; left:6px'> <font face='Small Fonts' color='magenta'>[get_plasma()]</font></div>"
	hud_used.alien_plasma_display.maptext_x = -3

/mob/living/carbon/alien/larva/update_plasma_display(mob/owner, update_buttons = FALSE)
	return

/mob/living/carbon/alien/getTrail()
	if(getBruteLoss() < 200)
		return pick("xltrails_1", "xltrails_2")
	else
		return pick("xttrails_1", "xttrails_2")

/mob/living/carbon/alien/update_sight()
	if(!client)
		return
	if(stat == DEAD)
		grant_death_vision()
		return

	set_invis_see(initial(see_invisible))
	set_sight(SEE_MOBS)
	if(nightvision_enabled)
		lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	else
		lighting_alpha = initial(lighting_alpha)

	if(client.eye != src)
		var/atom/A = client.eye
		if(A.update_remote_sight(src)) //returns 1 if we override all other sight updates.
			return

	for(var/obj/item/organ/internal/cyberimp/eyes/cyber_eyes in internal_organs)
		add_sight(cyber_eyes.vision_flags)
		if(cyber_eyes.see_in_dark)
			nightvision = max(nightvision, cyber_eyes.see_in_dark)
		if(cyber_eyes.see_invisible)
			set_invis_see(min(see_invisible, cyber_eyes.see_invisible))
		if(!isnull(cyber_eyes.lighting_alpha))
			lighting_alpha = min(lighting_alpha, cyber_eyes.lighting_alpha)

	SEND_SIGNAL(src, COMSIG_MOB_UPDATE_SIGHT)
	sync_lighting_plane_alpha()

/mob/living/carbon/alien/can_be_pulled(atom/movable/puller, grab_state, force, supress_message)
	if(isalien(puller))
		return TRUE
	if(stat != DEAD)
		return FALSE
	return ..(puller, grab_state, INFINITY, supress_message)

#undef ALIEN_BURN_MOD
#undef ALIEN_BRUTE_MOD
