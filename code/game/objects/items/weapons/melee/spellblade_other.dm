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
	/// Extra force against mobs of nemesis_factions, so the blade is not useless against fauna.
	var/faction_bonus_force = 75
	/// Factions that take faction_bonus_force on top of the normal hit.
	var/list/nemesis_factions = list("mining", "boss")
	/// The shared enchantment instance (see GLOB.spellblade_enchantments) that gives the blade its on-hit effects.
	var/datum/enchantment/enchant = null
	/// Multiplier for the effective power and cooldown of the enchantment, see /datum/enchantment/proc/get_power and get_cooldown.
	var/power = 1
	/// Cooldown between activations of the enchantment. Enchantments are shared, so the state lives on the blade.
	COOLDOWN_DECLARE(enchant_cooldown)
	/// Whether the traits of the enchantment are currently applied to the holder.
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
	enchant?.on_lose(src)
	enchant = null // shared instance, it must not be deleted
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

	var/static/list/options
	var/static/list/options_to_type
	if(!options)
		options = list()
		options_to_type = list()
		for(var/enchant_type in GLOB.spellblade_enchantments)
			var/datum/enchantment/enchantment = GLOB.spellblade_enchantments[enchant_type]
			options[enchantment.name] = image(icon = enchantment.menu_icon, icon_state = enchantment.menu_icon_state)
			options_to_type[enchantment.name] = enchant_type
	var/choice = show_radial_menu(user, src, options)
	if(!choice)
		return
	if(!user.is_in_hands(src))
		to_chat(user, span_warning("Вы должны держать меч в руке!"))
		return
	add_enchantment(options_to_type[choice], user)

/// Gives the blade the enchantment of the given type path, replacing the current one. A user holding the blade gets its traits.
/obj/item/melee/spellblade/other/proc/add_enchantment(enchant_type, mob/living/user, intentional = TRUE)
	enchant?.on_lose(src)
	var/datum/enchantment/enchant_datum = GLOB.spellblade_enchantments[enchant_type]
	enchant = enchant_datum
	enchant_datum.on_gain(src, user)
	if(intentional)
		SSblackbox.record_feedback("nested tally", "spellblade_enchants", 1, list("[enchant_datum.name]"))

/obj/item/melee/spellblade/other/examine(mob/user)
	. = ..()
	if(enchant && (iswizard(user) || iscultist(user))) // only wizards and cultists understand runes
		. += "Надписи на рунах вдоль клинка гласят; [enchant.desc]."

/// Shared enchantment instances keyed by type path, one per subtype of /datum/enchantment. They hold only configuration, all mutable state lives on the blade.
GLOBAL_LIST_INIT(spellblade_enchantments, init_subtypes_w_path_keys(/datum/enchantment))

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
	/// Traits granted to the holder of the blade while this enchantment is active.
	var/list/granted_traits = list()

/// Effective power for the given blade (base power scaled by the blade's multiplier).
/datum/enchantment/proc/get_power(obj/item/melee/spellblade/other/blade)
	return power * blade.power

/// Effective cooldown for the given blade, in deciseconds. Override for per-enchant scaling.
/datum/enchantment/proc/get_cooldown(obj/item/melee/spellblade/other/blade)
	return cooldown

/// Returns TRUE if the enchantment may activate on this target: the blade is off cooldown and the target is a living mob that is not dead. Overrides apply the effect and start the cooldown.
/datum/enchantment/proc/on_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/blade)
	if(!COOLDOWN_FINISHED(blade, enchant_cooldown) || !istype(target) || target.stat == DEAD)
		return FALSE
	return TRUE

/// Same as on_hit, but for a target out of melee reach. Only enchantments with ranged = TRUE activate.
/datum/enchantment/proc/pre_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/blade)
	if(!ranged || !COOLDOWN_FINISHED(blade, enchant_cooldown) || !istype(target) || target.stat == DEAD)
		return FALSE
	return TRUE

/// Attaches the enchantment to the blade. If it grants traits, they follow the blade's holder, and user gets them right away.
/datum/enchantment/proc/on_gain(obj/item/melee/spellblade/other/blade, mob/living/user)
	if(!length(granted_traits))
		return
	RegisterSignals(blade, list(COMSIG_ITEM_PICKUP, COMSIG_ITEM_DROPPED), PROC_REF(toggle_traits))
	if(user)
		toggle_traits(blade, user)

/// Detaches the enchantment from the blade and takes the granted traits off the holder.
/datum/enchantment/proc/on_lose(obj/item/melee/spellblade/other/blade)
	if(!length(granted_traits))
		return
	UnregisterSignal(blade, list(COMSIG_ITEM_PICKUP, COMSIG_ITEM_DROPPED))
	if(blade.enchant_traits_applied && isliving(blade.loc))
		toggle_traits(blade, blade.loc)

/// Applies the granted traits to the user, or removes them if the blade has them applied already.
/datum/enchantment/proc/toggle_traits(obj/item/melee/spellblade/other/blade, mob/living/user)
	if(!length(granted_traits) || !user)
		return
	var/source = UNIQUE_TRAIT_SOURCE(blade)
	if(blade.enchant_traits_applied)
		for(var/trait in granted_traits)
			REMOVE_TRAIT(user, trait, source)
		blade.enchant_traits_applied = FALSE
	else
		for(var/trait in granted_traits)
			ADD_TRAIT(user, trait, source)
		blade.enchant_traits_applied = TRUE

/datum/enchantment/lightning
	name = "Молния"
	desc = "этот клинок проводит арканную энергию, которая перескакивает от одной жертвы к другой. Также он делает владельца невосприимчивым к электрическим разрядам"
	power = 20 // the damage of the first lightning arc, before blade scaling.
	cooldown = 3 SECONDS
	menu_icon_state = "red_lightning"
	granted_traits = list(TRAIT_SHOCKIMMUNE)

/datum/enchantment/lightning/on_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/blade)
	. = ..()
	if(.)
		zap(target, user, list(user), get_power(blade))
		COOLDOWN_START(blade, enchant_cooldown, get_cooldown(blade))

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

	for(var/mob/living/nearby_mob in oview(7, get_turf(source)))
		if(nearby_mob in protected_mobs)
			continue
		zap(nearby_mob, source, protected_mobs, voltage)
		break

/datum/enchantment/fire
	name = "Огонь"
	desc = "при попадании по противнику клинок вспыхивает, выпуская огненный шар. Также он делает владельца невосприимчивым к огню"
	cooldown = 8 SECONDS
	menu_icon = 'icons/effects/fire.dmi'
	menu_icon_state = "red_2"
	granted_traits = list(TRAIT_NO_FIRE, TRAIT_RESIST_HEAT)

/datum/enchantment/fire/on_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/blade)
	. = ..()
	if(.)
		fireflash_s(target, 4, 8000 * get_power(blade), 500)
		COOLDOWN_START(blade, enchant_cooldown, get_cooldown(blade))

/datum/enchantment/forcewall
	name = "Силовое поле"
	desc = "после удара по противнику клинок на короткое время частично защищает владельца от атак и оглушения."
	cooldown = 4 SECONDS
	/// divisor applied to the base cooldown (a value of 2 halves it), also scaled by the blade's power
	power = 2
	menu_icon_state = "shield-cult"

/datum/enchantment/forcewall/get_cooldown(obj/item/melee/spellblade/other/blade)
	return cooldown / (power * blade.power)

/datum/enchantment/forcewall/on_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/blade)
	. = ..()
	if(.)
		user.apply_status_effect(/datum/status_effect/force_shield)
		COOLDOWN_START(blade, enchant_cooldown, get_cooldown(blade))

/datum/enchantment/bluespace
	name = "Блюспейс"
	desc = "этот клинок прорезает ткань пространства, телепортируя владельца на средние расстояния для атаки противников."
	cooldown = 2.5 SECONDS
	ranged = TRUE
	/// stun duration in deciseconds applied by the teleport strike
	power = 5
	menu_icon_state = "sendbeam"

/datum/enchantment/bluespace/get_cooldown(obj/item/melee/spellblade/other/blade)
	return cooldown / blade.power

/datum/enchantment/bluespace/pre_hit(mob/living/target, mob/living/user, obj/item/melee/spellblade/other/blade)
	. = ..()
	if(.)
		var/turf/user_turf = get_turf(user)
		var/turf/target_turf = get_turf(target)
		if(!user_turf || !target_turf || user_turf.z != target_turf.z)
			return
		if(get_dist(user_turf, target_turf) > 9) // blocks cameras without blocking xray or thermals
			return
		if(!((target in view(9, user)) || user.sight & SEE_MOBS))
			return
		var/list/turfs = list()
		for(var/turf/candidate_turf in orange(1, target_turf))
			if(candidate_turf.is_blocked_turf(exclude_mobs = TRUE))
				continue
			turfs += candidate_turf
		if(!length(turfs))
			return
		var/turf/landing_turf = pick(turfs)
		if(!landing_turf || !is_teleport_allowed(landing_turf.z))
			return
		user_turf.Beam(landing_turf, "sendbeam", time = 0.5 SECONDS)
		user.forceMove(landing_turf)
		blade.melee_attack_chain(user, target)
		if(!(HAS_TRAIT(user, TRAIT_PACIFISM) || GLOB.pacifism_after_gt))
			target.Weaken(get_power(blade))
		COOLDOWN_START(blade, enchant_cooldown, get_cooldown(blade))

/obj/item/melee/spellblade/other/random
	power = 0.5

/obj/item/melee/spellblade/other/random/Initialize(mapload)
	. = ..()
	add_enchantment(pick(GLOB.spellblade_enchantments), intentional = FALSE)
