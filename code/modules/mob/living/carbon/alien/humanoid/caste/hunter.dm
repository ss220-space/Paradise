/mob/living/carbon/alien/humanoid/hunter
	name = "alien hunter"
	desc = "Мощный, быстрый ксеноморф с острыми когтями."
	maxHealth = 240
	health = 240
	devour_time = 2 SECONDS
	icon = 'icons/mob/xeno/hunter.dmi'
	icon_state = "hunter"
	caste_icon_prefix = "hunter"
	caste_movement_delay = -0.8
	role_text = "Вы — Охотник. Ваша основная задача — добыча носителей для заражения их грудоломами."
	base_pixel_x = -8
	pixel_x = -8
	/// Whether the hunter is currently invisible while walking.
	var/invisibility_active = FALSE
	/// Alpha value applied to the hunter while invisible.
	var/invisibility_alpha = 20
	/// Plasma drained per Life tick while invisible.
	var/invisibility_plasma_cost = 5

/mob/living/carbon/alien/humanoid/hunter/get_ru_names()
	return alist(
		NOMINATIVE = "ксеноморф-охотник",
		GENITIVE = "ксеноморфа-охотника",
		DATIVE = "ксеноморфу-охотнику",
		ACCUSATIVE = "ксеноморфа-охотника",
		INSTRUMENTAL = "ксеноморфом-охотником",
		PREPOSITIONAL = "ксеноморфе-охотнике",
	)

/mob/living/carbon/alien/humanoid/hunter/Initialize(mapload)
	. = ..()

	if(name == "alien hunter")
		name = text("alien hunter ([rand(1, 1000)])")
	real_name = name

	AddSpell(new /datum/action/cooldown/spell/pointed/break_vent)
	RegisterSignal(src, COMSIG_MOB_STATCHANGE, PROC_REF(on_invisibility_condition_change))
	RegisterSignal(src, COMSIG_LIVING_RESTING, PROC_REF(on_invisibility_condition_change))

/mob/living/carbon/alien/humanoid/hunter/Destroy()
	deactivate_invisibility()
	return ..()

/mob/living/carbon/alien/humanoid/hunter/death(gibbed)
	deactivate_invisibility()
	return ..(gibbed)

/mob/living/carbon/alien/humanoid/hunter/toggle_move_intent(new_move_intent)
	. = ..()
	update_walk_invisibility()

/mob/living/carbon/alien/humanoid/hunter/Life(seconds, times_fired)
	. = ..()
	update_walk_invisibility()
	if(!invisibility_active)
		return
	adjust_alien_plasma(-invisibility_plasma_cost)
	update_walk_invisibility()

/// Rechecks stealth when consciousness, rest or knockdown changes so the hunter cannot stay invisible with no way to toggle it.
/mob/living/carbon/alien/humanoid/hunter/proc/on_invisibility_condition_change(datum/source)
	SIGNAL_HANDLER
	update_walk_invisibility()

/mob/living/carbon/alien/humanoid/hunter/on_floored_start()
	. = ..()
	update_walk_invisibility()

/// Toggles invisibility according to the hunter's current state, intent and plasma.
/mob/living/carbon/alien/humanoid/hunter/proc/update_walk_invisibility()
	if(stat != CONSCIOUS || resting || body_position == LYING_DOWN || HAS_TRAIT(src, TRAIT_FLOORED) || m_intent != MOVE_INTENT_WALK)
		deactivate_invisibility()
		return
	if(get_plasma() < invisibility_plasma_cost)
		deactivate_invisibility()
		return
	activate_invisibility()

/// Makes the hunter invisible. Does nothing if already invisible.
/mob/living/carbon/alien/humanoid/hunter/proc/activate_invisibility()
	if(invisibility_active)
		return
	invisibility_active = TRUE
	alpha = invisibility_alpha

/// Restores the hunter's default alpha. Does nothing if not invisible.
/mob/living/carbon/alien/humanoid/hunter/proc/deactivate_invisibility()
	if(!invisibility_active)
		return
	invisibility_active = FALSE
	alpha = initial(alpha)

/mob/living/carbon/alien/humanoid/hunter/get_caste_organs()
	. = ..()
	. += /obj/item/organ/internal/xenos/plasmavessel/hunter
