// MARK: OTHER SPELLBLADE
/obj/item/melee/spellblade/other
	name = "Иной спелблеид"
	desc = "Зачарованный клинок, от которого исходит странная магия."
	icon = 'icons/obj/weapons/magic.dmi'
	icon_state = "other_spellblade"
	hitsound = 'sound/weapons/rapierhit.ogg'
	resistance_flags = LAVA_PROOF | FIRE_PROOF
	w_class = WEIGHT_CLASS_BULKY
	force = 25
	armour_penetration = 50
	sharp = TRUE
	attack_verb = list("полоснул", "уколол", "рубанул")
	var/faction_bonus_force = 75 // I didn’t like that Spellblade was useless junk against fauna, so this is, in a way, a buff for it.
	var/nemesis_factions = list("mining", "boss")
	///enchantment holder, gives it unique on hit effects.
	var/datum/enchantment/enchant = null
	///the cooldown and power of enchantments are multiplied by this var when its applied
	var/power = 1
	/// runtime cooldown state for the current enchantment (state belongs to the blade, not the datum)
	COOLDOWN_DECLARE(enchant_cooldown)
	/// whether the enchantment's traits are currently applied to the current holder
	var/enchant_traits_applied = FALSE

/obj/item/melee/spellblade/other/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.5, _parryable_attack_types = ALL_ATTACK_TYPES)

/obj/item/melee/spellblade/other/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	var/nemesis_faction = FALSE
	if(LAZYLEN(nemesis_factions))
		for(var/faction in target.faction)
			if(faction in nemesis_factions)
				nemesis_faction = TRUE
				force += faction_bonus_force
				break
	. = ..()
	if(nemesis_faction)
		force -= faction_bonus_force

/obj/item/melee/spellblade/other/Destroy()
	// enchant is a shared singleton; do not delete it here
	enchant = null
	return ..()

/obj/item/melee/spellblade/other/ranged_interact_with_atom(atom/target, mob/living/user, list/modifiers)
	enchant?.pre_hit(target, user, src)

/obj/item/melee/spellblade/other/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	enchant?.on_hit(target, user, src)

/obj/item/melee/spellblade/other/attack_self(mob/user)
	if(..())
		return
	if(enchant)
		return

 // Build the radial options straight from the enchantment datums — no duplicated lists.
	var/static/list/enchant_types = list(
		/datum/enchantment/lightning,
		/datum/enchantment/fire,
		/datum/enchantment/bluespace,
		/datum/enchantment/forcewall,
	)
	var/list/options = list()
	var/list/options_to_type = list()
	for(var/enchant_type in enchant_types)
		var/datum/enchantment/prototype = get_spellblade_enchantment(enchant_type)
		options[prototype.name] = image(icon = prototype.menu_icon, icon_state = prototype.menu_icon_state)
		options_to_type[prototype.name] = enchant_type
	var/choice = show_radial_menu(user, src, options)
	if(!choice)
		return
	if(!user.is_in_hands(src))
		to_chat(user, span_warning("Вы должны держать меч в руке!"))
		return
	add_enchantment(options_to_type[choice], user)

/obj/item/melee/spellblade/other/proc/add_enchantment(new_enchant, mob/living/user, intentional = TRUE)
	var/datum/enchantment/enchant_datum = get_spellblade_enchantment(new_enchant)
	enchant = enchant_datum
	enchant_datum.on_gain(src, user)
	if(intentional)
		SSblackbox.record_feedback("nested tally", "spellblade_enchants", 1, list("[enchant_datum.name]"))

/obj/item/melee/spellblade/other/examine(mob/user)
	. = ..()
	if(enchant && (iswizard(user) || iscultist(user))) // only wizards and cultists understand runes
		. += "Надписи на рунах вдоль клинка гласят; [enchant.desc]."

/*
 * Returns the shared singleton instance for the given enchantment type path.
 * Enchantments hold only immutable configuration; all mutable state
 * (cooldowns, applied traits) lives on the blade.
 */
/proc/get_spellblade_enchantment(enchant_typepath)
	var/static/list/enchantment_singletons = list()
	. = enchantment_singletons[enchant_typepath]
	if(!.)
		. = new enchant_typepath
		enchantment_singletons[enchant_typepath] = .

/datum/enchantment
	/// used for blackbox logging and radial menu labels
	var/name = "You shouldn't be seeing this, file an issue report."
	/// used for wizards/cultists examining the runes on the blade
	var/desc = "Someone messed up, file an issue report."
	/// base damage/effect value, scaled by the blade's power via get_power()
	var/power = 1
	/// whether the enchant procs despite not being in proximity
	var/ranged = FALSE
	/// base cooldown between activations, in deciseconds. Scaled per blade via get_cooldown().
	var/cooldown = 0
	/// icon file used in the radial selection menu
	var/menu_icon = 'icons/effects/effects.dmi'
	/// icon state used in the radial selection menu
	var/menu_icon_state = null

/// Effective power for the given blade (base power scaled by the blade's multiplier).
/datum/enchantment/proc/get_power(obj/item/melee/spellblade/other/S)
	return power * S.power

/// Effective cooldown for the given blade, in deciseconds. Override for per-enchant scaling.
/datum/enchantment/proc/get_cooldown(obj/item/melee/spellblade/other/S)
	return cooldown

/datum/enchantment/proc/on_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/S)
	if(!COOLDOWN_FINISHED(S, enchant_cooldown) || !istype(target) || target.stat == DEAD)
		return FALSE
	return TRUE

/datum/enchantment/proc/pre_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/S)
	if(!ranged || !COOLDOWN_FINISHED(S, enchant_cooldown) || !istype(target) || target.stat == DEAD)
		return FALSE
	return TRUE

/datum/enchantment/proc/on_gain(obj/item/melee/spellblade/other/S, mob/living/user)
	if(length(get_traits()))
		RegisterSignals(S, list(COMSIG_ITEM_PICKUP, COMSIG_ITEM_DROPPED), PROC_REF(toggle_traits))
		if(user)
			toggle_traits(S, user)

/// Traits granted to the current holder while this enchantment is active.
/datum/enchantment/proc/get_traits()
	return list()

/// Traits granted to the current holder while this enchantment is active.
/datum/enchantment/proc/toggle_traits(obj/item/melee/spellblade/other/S, mob/living/user)
	var/list/traits = get_traits()
	if(!length(traits) || !user)
		return
	var/source = UNIQUE_TRAIT_SOURCE(S)
	if(S.enchant_traits_applied)
		for(var/trait in traits)
			REMOVE_TRAIT(user, trait, source)
		S.enchant_traits_applied = FALSE
	else
		for(var/trait in traits)
			ADD_TRAIT(user, trait, source)
		S.enchant_traits_applied = TRUE

/datum/enchantment/lightning
	name = "Молния"
	desc = "этот клинок проводит арканную энергию, которая перескакивает от одной жертвы к другой. Также он делает владельца невосприимчивым к электрическим разрядам"
	power = 20 // the damage of the first lightning arc, before blade scaling.
	cooldown = 3 SECONDS
	menu_icon_state = "red_lightning"

/datum/enchantment/lightning/get_traits()
	return list(TRAIT_SHOCKIMMUNE)

/datum/enchantment/lightning/on_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/S)
	. = ..()
	if(.)
		zap(target, user, list(user), get_power(S))
		COOLDOWN_START(S, enchant_cooldown, get_cooldown(S))

/datum/enchantment/lightning/proc/zap(mob/living/target, mob/living/source, protected_mobs, voltage)
	source.Beam(target, "lightning[rand(1,12)]", 'icons/effects/effects.dmi', time = 2 SECONDS, maxdistance = 7, beam_type = /obj/effect/ebeam/chain)
	if(!target.electrocute_act(voltage, "lightning", flags = SHOCK_TESLA)) // if it fails to shock someone, break the chain
		return
	protected_mobs += target
	addtimer(CALLBACK(src, PROC_REF(arc), target, voltage, protected_mobs), 2.5 SECONDS)

/datum/enchantment/lightning/proc/arc(mob/living/source, voltage, protected_mobs)
	voltage = voltage - 4
	if(voltage <= 0)
		return

	for(var/mob/living/L in oview(7, get_turf(source)))
		if(L in protected_mobs)
			continue
		zap(L, source, protected_mobs, voltage)
		break

/datum/enchantment/fire
	name = "Огонь"
	desc = "при попадании по противнику клинок вспыхивает, выпуская огненный шар. Также он делает владельца невосприимчивым к огню"
	cooldown = 8 SECONDS
	menu_icon = 'icons/effects/fire.dmi'
	menu_icon_state = "red_2"

/datum/enchantment/fire/get_traits()
	return list(TRAIT_NO_FIRE, TRAIT_RESIST_HEAT)

/datum/enchantment/fire/on_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/S)
	. = ..()
	if(.)
		fireflash_s(target, 4, 8000 * get_power(S), 500)
		COOLDOWN_START(S, enchant_cooldown, get_cooldown(S))

/datum/enchantment/forcewall
	name = "Силовое поле"
	desc = "после удара по противнику клинок на короткое время частично защищает владельца от атак и оглушения."
	cooldown = 4 SECONDS
	/// divisor applied to the base cooldown (a value of 2 halves it), also scaled by the blade's power
	power = 2
	menu_icon_state = "shield-cult"

/datum/enchantment/forcewall/get_cooldown(obj/item/melee/spellblade/other/S)
	return cooldown / (power * S.power)

/datum/enchantment/forcewall/on_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/S)
	. = ..()
	if(.)
		user.apply_status_effect(/datum/status_effect/force_shield)
		COOLDOWN_START(S, enchant_cooldown, get_cooldown(S))

/datum/enchantment/bluespace
	name = "Блюспейс"
	desc = "этот клинок прорезает ткань пространства, телепортируя владельца на средние расстояния для атаки противников."
	cooldown = 2.5 SECONDS
	ranged = TRUE
	/// stun duration in deciseconds applied by the teleport strike
	power = 5
	menu_icon_state = "sendbeam"

/datum/enchantment/bluespace/get_cooldown(obj/item/melee/spellblade/other/S)
	return cooldown / S.power

/datum/enchantment/bluespace/pre_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/S)
	. = ..()
	if(.)
		var/turf/user_turf = get_turf(user)
		if(get_dist(user_turf, get_turf(target)) > 9) // blocks cameras without blocking xray or thermals
			return
		if(!((target in view(9, user)) || user.sight & SEE_MOBS))
			return
		var/list/turfs = list()
		for(var/turf/T in orange(1, get_turf(target)))
			if(T.is_blocked_turf(exclude_mobs = TRUE))
				continue
			turfs += T
		if(!length(turfs))
			return
		var/target_turf = pick(turfs)
		user_turf.Beam(target_turf, "sendbeam", time = 0.5 SECONDS)
		user.forceMove(target_turf)
		S.melee_attack_chain(user, target)
		if(!(HAS_TRAIT(user, TRAIT_PACIFISM) || GLOB.pacifism_after_gt))
			target.Weaken(get_power(S))
		COOLDOWN_START(S, enchant_cooldown, get_cooldown(S))

/obj/item/melee/spellblade/other/random
	power = 0.5

/obj/item/melee/spellblade/other/random/Initialize(mapload)
	. = ..()
	var/static/list/options = list(
		/datum/enchantment/lightning,
		/datum/enchantment/fire,
		/datum/enchantment/forcewall,
		/datum/enchantment/bluespace,
	)

	add_enchantment(pick(options), intentional = FALSE)
