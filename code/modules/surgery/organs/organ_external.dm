/// Threshold needed to have a chance of hurting internal bits with something sharp
#define LIMB_SHARP_THRESH_INT_DMG 5
/// Threshold needed to have a chance of hurting internal bits
#define LIMB_THRESH_INT_DMG 10
/// Probability of taking internal damage from sufficient force, while otherwise healthy
#define LIMB_DMG_PROB 5
/// Threshold needed to have a chance of inflicting bone crack
#define LIMB_BONE_CRACK_MIN_DMG 10
/// Threshold needed to have a chance of inflicting closed fracture
#define LIMB_CLOSED_FRACTURE_MIN_DMG 20
/// Threshold needed to have a chance of inflicting open fracture
#define LIMB_OPEN_FRACTURE_MIN_DMG 40
/// Threshold needed to have a chance of inflicting internal bleeding
#define LIMB_INT_BLEEDING_MIN_DMG 15
/// Threshold needed to have a chance of inflicting arterial bleeding
#define LIMB_ARTERIAL_BLEEDING_MIN_DMG 15
/// Chance for arterial bleeding based on inflicting damage
#define LIMB_ARTERIAL_BLEEDING_CHANCE_MOD 0.5
/// Arterial bleeding size
#define LIMB_ARTERIAL_BLEEDING_SIZE 15

// MARK: External organs

/obj/item/organ/external
	COOLDOWN_DECLARE(drive_reboot)
	name = "external"
	max_damage = 0
	light_system = OVERLAY_LIGHT
	light_on = FALSE

	/// External body part zone
	var/limb_zone
	var/list/parent_zones
	/// Used to calculate protection from armor
	var/limb_body_flag = NONE
	/// Bodypart parent
	var/obj/item/organ/external/parent
	/// Lazy list of bodypart children
	var/list/children
	/// Child bodyparts in this list will be robotized with the parent
	var/list/convertable_children
	/// Lazy list of internal organs of this bodypart.
	var/list/internal_organs

	/// Bitflag for icon position (LEFT or RIGHT), used to correctly render bodyparts position
	var/icon_position = NONE
	/// Icon state used to render bodypart
	var/icon_name
	/// Bodypart model, used for robotic parts visualization
	var/model
	/// Icon override used for wings/tails
	var/force_icon
	/// Default organ icons set
	var/icobase = 'icons/mob/human_races/r_human.dmi'
	/// Mutated organ icons set
	var/deform = 'icons/mob/human_races/r_def_human.dmi'
	/// String code used to apply and check bodypart visual damage
	var/damage_state = "00"
	/// Default icon used by dismembered bodypart
	var/icon/mob_icon
	/// If set to `TRUE` bodypart will use genderized bodypart icon if available
	var/gendered_icon = FALSE
	/// Visual bodypart color tone
	var/s_tone
	/// Visual bodypart color override. If this is instantiated, it should be a hex value
	var/s_col
	/// Lazy list of children bodyparts icons
	var/list/child_icons

	/// Brute modifier allpied to received damage
	var/brute_mod = 1
	/// Burn modifier allpied to received damage
	var/burn_mod = 1
	/// Curent bodypart brute damage
	var/brute_dam = 0
	/// Curent bodypart burn damage
	var/burn_dam = 0
	/// Damage equal to brute damage after bodypart breaks. Used to calculate bodypart overall damage
	var/perma_injury = 0
	/// Fracture type
	var/datum/fracture_type/fracture = null

	/// Whether bodypart can be amputated
	var/cannot_amputate = FALSE
	/// Whether bodypart can be broken
	var/cannot_break = FALSE
	/// Whether bodypart can have internal bleeding
	var/cannot_internal_bleed = FALSE
	/// Whether bodypart can have arterial bleeding
	var/cannot_arterial_bleed = FALSE
	/// Whether bodypart will drop if maximum damage is reached
	var/dismember_at_max_damage = FALSE
	// Does the organ take reduce damage from EMPs? IPC limbs get this by default
	var/emp_resistant = FALSE
	/// Whether this bodypart can be used for grasping
	var/can_grasp = FALSE

	/// Time when this organ was last splinted
	var/splinted_count = 0
	/// Lazy list of all embedded objects inside the bodypart
	var/list/embedded_objects

	/// Whether bodypart has an open incision from surgery
	var/open = ORGAN_CLOSED
	/// Whether bodypart needs to be opened with a saw to access the internal organs. Can be a string with encasing description
	var/encased = FALSE
	/// Reference to item hidden in this bodypart after cavity surgery
	var/obj/item/hidden
	/// Fluff fracture description
	var/broken_description
	/// Descriptive string used in amputation
	var/amputation_point
	/// If the organ has been properly attached or not. Limbs on mobs and robotic ones
	var/properly_attached = FALSE

	/// How many bleeding stopped
	var/bleedsuppress = 0
	/// Timer for stop blood loss
	var/bleedsuppress_timer = null
	/// Bleeding mod
	var/bleeding_mod = 1
	var/obj/item/internal_vessel_clamp
	var/obj/item/arterial_vessel_clamp
	/// Applied tourniquet suppresses bleeding and distal perfusion.
	var/obj/item/tourniquet/tourniquet = null

	/// The body zone of this part in english ("chest", "left arm", etc) without the species attached to it
	var/plaintext_zone

	var/fracture_recovery = 0
	var/internal_clot_progress = 0
	var/internal_bleed_severity = 1
	var/datum/weakref/assistant_applying_pressure

	/// Effort of the most recent step or action that loaded this limb.
	var/last_pain_effort = 0
	COOLDOWN_DECLARE(recent_pain_load)

	/// Wound used to access this part while operating.
	var/datum/field_wound/field_incision
	var/list/datum/field_wound/field_wounds
	var/field_wounds_initialized = FALSE
	/// Accumulated biological seconds of restricted limb perfusion, retained through removal of the band.
	var/limb_ischemia = 0
	/// Wound currently preventing use of the limb.
	var/disabling_wound_type

/obj/item/organ/external/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	if(convertable_children)
		convertable_children = string_list(convertable_children)

	if(parent_zones)
		parent_zones = string_list(parent_zones)

	if(dna?.species)
		icobase = dna.species.icobase
		deform = dna.species.deform

	apply_species_name()

	if(ishuman(loc))
		replaced(loc, special)
		sync_colour_to_human(loc)
		properly_attached = TRUE

	if(is_robotic())
		// These can just be slapped on.
		properly_attached = TRUE

	get_icon()

	// so you can just smack the limb onto a guy to start the "surgery"
	var/application_surgery
	if(!is_robotic())
		application_surgery = /datum/surgery/reattach
	else
		application_surgery = /datum/surgery/reattach_synth

	AddComponent(/datum/component/surgery_initiator/limb, forced_surgery = application_surgery)

/obj/item/organ/external/Destroy()
	clear_field_wounds()
	clear_assisted_pressure()
	if(parent)
		LAZYREMOVE(parent.children, src)
		parent = null

	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		if(owner)
			var/atom/movable/thing = organ.remove(owner, ORGAN_MANIPULATION_NOEFFECT)
			if(!QDELETED(thing))
				qdel(thing)
		else
			LAZYREMOVE(internal_organs, organ)
			qdel(organ)

	for(var/obj/item/organ/external/childpart as anything in children)
		if(owner)
			var/atom/movable/thing = childpart.remove(owner, ORGAN_MANIPULATION_NOEFFECT)
			if(!QDELETED(thing))
				qdel(thing)
		else
			qdel(childpart)

	if(owner)
		owner.bodyparts_by_name[limb_zone] = null
		LAZYREMOVE(owner.splinted_limbs, src)
		owner.bleeding_bodyparts -= src

	QDEL_LIST(embedded_objects)
	QDEL_NULL(hidden)

	if(tourniquet && !QDELETED(tourniquet))
		QDEL_NULL(tourniquet)

	tourniquet = null
	fracture = null

	if(owner && !owner.has_embedded_objects())
		owner.clear_alert(ALERT_EMBEDDED)

	return ..()

/obj/item/organ/external/replaced(mob/living/carbon/human/target, special = ORGAN_MANIPULATION_DEFAULT)
	owner = target

	forceMove(owner)
	if(iscarbon(owner))
		SEND_SIGNAL(owner, COMSIG_CARBON_GAIN_ORGAN, src)

	if(LAZYLEN(embedded_objects))
		owner.throw_alert(ALERT_EMBEDDED, /atom/movable/screen/alert/embeddedobject)

	if(!ishuman(owner))
		return

	var/obj/item/organ/external/replaced = owner.bodyparts_by_name[limb_zone]

	if(!isnull(replaced))
		replaced.remove(target, ORGAN_MANIPULATION_NOEFFECT)

	owner.bodyparts_by_name[limb_zone] = src
	owner.bodyparts |= src
	if(field_wounds_initialized)
		sync_field_wound_bleeding()
		if(owner.uses_field_trauma())
			owner.using_field_wounds = TRUE
		else
			export_field_wounds()
	disabling_wound_type = get_disabling_wound_type()
	if(surface_bleeding() > 0 || has_internal_bleeding() || LAZYLEN(embedded_objects) || open)
		owner.bleeding_bodyparts |= src

	for(var/atom/movable/thing in src)
		thing.attempt_become_organ(src, owner, special, check_parents_zones = TRUE)

	if(parent_organ_zone)
		parent = owner.bodyparts_by_name[parent_organ_zone]
		if(parent)
			LAZYOR(parent.children, src)

/obj/item/organ/external/remove(mob/living/user, special = ORGAN_MANIPULATION_DEFAULT, ignore_children = FALSE)
	if(!owner)
		return

	var/mob/living/carbon/human/organ_owner = owner	// we need to have a reference since its nullified in parent proc

	COOLDOWN_RESET(src, recent_pain_load)
	clear_assisted_pressure()
	remove_splint(silent = TRUE)
	remove_all_embedded_objects()
	remove_tourniquet()
	owner.bleeding_bodyparts -= src

	. = ..()

	// Grab all the internal giblets.
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		var/atom/movable/thing = organ.remove(organ_owner, special)
		if(!QDELETED(thing))
			thing.forceMove(src)

	// Attached organs also fly off.
	if(!ignore_children)
		for(var/obj/item/organ/external/childpart as anything in children)
			var/atom/movable/thing = childpart.remove(organ_owner, special)
			if(!QDELETED(thing))
				thing.forceMove(src)

	release_restraints(organ_owner)
	organ_owner.bodyparts -= src
	organ_owner.bodyparts_by_name[limb_zone] = null	// Remove from owner's vars.

	// Must happen after bodyparts cleanup
	if(!ignore_children)
		organ_owner.updatehealth("limb remove")

	//Robotic limbs explode if emagged.
	if(is_robotic() && (obj_flags & EMAGGED) && !special)
		organ_owner.visible_message(
			span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] [organ_owner] взрыва[PLUR_ET_YUT(src)]ся!"),
			span_danger("Ваш[GEND_A_E_I(src)] [declent_ru(NOMINATIVE)] взрыва[PLUR_ET_YUT(src)]ся!"),
			span_danger("Вы слышите взрыв!"),
		)
		explosion(get_turf(organ_owner), devastation_range = -1, heavy_impact_range = -1, light_impact_range = 2, flash_range = 3, cause = "Organ Sabotage")
		do_sparks(5, FALSE, organ_owner)
		qdel(src)

/obj/item/organ/external/attempt_become_organ(obj/item/organ/external/parent, mob/living/carbon/human/target, special = ORGAN_MANIPULATION_DEFAULT, check_parents_zones = FALSE)
	if(parent_organ_zone != parent.limb_zone)
		if(!check_parents_zones || !(parent_organ_zone in parent.parent_zones))
			return FALSE
	replaced(target, special)
	return TRUE

/obj/item/organ/external/update_health()
	damage = min(max_damage, (brute_dam + burn_dam))

// MARK: Damage procs

/**
 * Applies damage to external organs.
 *
 * Arguments:
 * * brute - Amount of brute damage to apply.
 * * burn - Amount of burn damage to apply.
 * * blocked - Percent modifier to damage. 100 = 100% less damage dealt, 50% = 50% less damage dealt.
 * * sharp - Sharpness of the weapon.
 * * used_weapon - Item that is attacking [src].
 * * forbidden_limbs - Mostly for local usage, required to properly spread incoming damage. Proc will ignore any owner's bodyparts in this list.
 * * forced - "Force" exactly the damage dealt. This means it skips any damage modifiers. Also will not apply fractures or internal bleedings.
 * * updating_health - If TRUE calls update health on success.
 * * silent - If TRUE will not spam red messages in chat.
 *
 * Returns `TRUE` if bodypart damage state was changed, `FALSE` otherwise
 */
/obj/item/organ/external/proc/external_receive_damage(
	brute = 0,
	burn = 0,
	blocked = 0,
	sharp = FALSE,
	used_weapon = null,
	list/forbidden_limbs = null,
	forced = FALSE,
	updating_health = TRUE,
	silent = FALSE,
	transferred = FALSE,
	direct_impact = FALSE,
	defer_pain = FALSE,
)
	if(owner && HAS_TRAIT(owner, TRAIT_GODMODE))
		return FALSE

	var/field_trauma = !is_robotic() && owner?.uses_field_trauma()
	var/crystal_trauma = !is_robotic() && owner?.uses_crystal_trauma()
	var/prosthesis = is_field_prosthesis()
	var/ipc_part = is_robotic() && owner?.uses_machine_trauma()
	var/localized_hit = field_trauma && direct_impact && !transferred
	var/obj/projectile/solid_projectile = isprojectile(used_weapon) ? used_weapon : null
	var/localized_blunt = localized_hit && !sharp && !solid_projectile?.causes_puncture
	var/local_puncture = localized_hit && solid_projectile?.causes_puncture
	var/thoracic_puncture = local_puncture && limb_zone == BODY_ZONE_CHEST
	var/thoracic_cut = localized_hit && sharp && !solid_projectile && limb_zone == BODY_ZONE_CHEST
	if(field_trauma)
		import_field_wounds()
	else if(field_wounds_initialized)
		export_field_wounds()
	var/basic_brute = brute
	var/brute_was = brute_dam
	var/burn_was = burn_dam

	if(!forced)
		if(tough)
			brute = max(0, brute - 2)
			burn = max(0, burn - 2)

		if(brute <= 0 && burn <= 0)
			return FALSE

		brute *= brute_mod
		burn *= burn_mod
		brute *= ((100 - clamp(blocked + (owner?.get_blocking_resistance(brute, BRUTE, src, sharp, used_weapon) || 0), 0, 100)) / 100)
		burn *= ((100 - clamp(blocked + (owner?.get_blocking_resistance(burn, BURN, src, sharp, used_weapon) || 0), 0, 100)) / 100)
		if(owner)
			brute *= owner.get_incoming_damage_modifier(brute, BRUTE, limb_zone, sharp, used_weapon)
			burn *= owner.get_incoming_damage_modifier(burn, BURN, limb_zone, sharp, used_weapon)

		// High brute damage or sharp objects may damage internal organs; distributed damage doesn't inflict it
		var/pass_internal_organ_damage = field_trauma ? (brute > 0 && has_deep_field_wound()) : brute_dam >= max_damage
		pass_internal_organ_damage = pass_internal_organ_damage || (prob(LIMB_DMG_PROB) && ((sharp && brute >= LIMB_SHARP_THRESH_INT_DMG) || brute >= LIMB_THRESH_INT_DMG))
		pass_internal_organ_damage = pass_internal_organ_damage || (has_fracture() && fracture.pass_internal_organ_damage)
		pass_internal_organ_damage = pass_internal_organ_damage && LAZYLEN(internal_organs)
		if(!prosthesis && !ipc_part && !crystal_trauma && pass_internal_organ_damage && !localized_blunt && !thoracic_puncture && !thoracic_cut && !(local_puncture && limb_zone == BODY_ZONE_HEAD && (owner.get_organ_slot(INTERNAL_ORGAN_BRAIN) in internal_organs)))
			var/obj/item/organ/internal/internal_organ = pick(internal_organs)
			// Pass full damage if an internal organ is dead
			var/internal_damage = min(internal_organ.max_damage - internal_organ.damage, brute * 0.5)
			if(internal_damage && !(local_puncture && internal_organ.slot == INTERNAL_ORGAN_BRAIN))
				internal_organ.internal_receive_damage(internal_damage)
				brute -= internal_damage

	brute = round(brute, DAMAGE_PRECISION)
	burn = round(burn, DAMAGE_PRECISION)
	if(brute <= 0 && burn <= 0)
		return FALSE

	var/original_brute = brute
	var/original_burn = burn

	// Sample this site before the new wound, fracture or loss of a splint changes its pain.
	if(field_trauma && !silent && !defer_pain && !transferred)
		var/prior_pain = current_wound_pain()
		if(prior_pain)
			owner.voice_field_pain(prior_pain * owner.pain_sensitivity(), reinjury = TRUE)

	if(!silent && brute && has_fracture() && owner?.has_pain() && prob(40))
		if(!field_trauma)
			INVOKE_ASYNC(owner, TYPE_PROC_REF(/mob, emote), "scream")
	else if(brute && prob((brute + burn) * 4))
		remove_splint(splint_break = TRUE, silent = silent)	// Taking damage to splinted limbs removes the splints

	if(used_weapon)
		if(isobj(used_weapon))
			var/obj/weapon_obj = used_weapon
			used_weapon = weapon_obj.declent_ru(NOMINATIVE)
		add_autopsy_data("[used_weapon]", brute + burn)
	else
		add_autopsy_data(null, brute + burn)

	if(prosthesis || ipc_part)
		if(brute + burn <= 0)
			return FALSE
		var/old_damage = brute_dam + burn_dam
		var/retained = clamp(max_damage - brute_dam - burn_dam, 0, brute + burn)
		var/retained_brute = round(retained * brute / (brute + burn), DAMAGE_PRECISION)
		brute_dam += retained_brute
		burn_dam += retained - retained_brute
		if(ipc_part && !transferred)
			damage_ipc_modules(brute + burn, old_damage)
		update_wound_disability()
		if((prosthesis || limb_zone == BODY_ZONE_HEAD) && !forced && !transferred && direct_impact && dismember_at_max_damage && !cannot_amputate && brute_dam + burn_dam >= max_damage && brute >= max_damage * 0.6)
			droplimb(clean = FALSE, silent = silent)
			return TRUE
		if(updating_health)
			owner.updatehealth("prosthesis damage")
		return update_state()

	if(crystal_trauma)
		take_crystal_impact(brute, burn, transferred)
		if(updating_health)
			owner.updatehealth("crystal impact")
		return update_state()

	if(!forced && owner && !localized_blunt)
		// See if internal bleeding/fracture has place; distributed damage doesn't inflict it
		// A chest projectile resolves vessels and internal organs together at the rolled wound site.
		if(!thoracic_puncture && !thoracic_cut)
			try_internal_bleeding(brute, silent)
			try_arterial_bleeding(brute, sharp || (field_trauma && solid_projectile?.causes_puncture), silent)
		var/bone_load = brute
		if(field_trauma)
			if((sharp && !solid_projectile) || thoracic_puncture)
				bone_load *= 0.6
			if(has_fracture() && !is_splinted())
				bone_load *= 1.4
		try_fracture(bone_load, silent)

	// Need to update health, but need a reference in case the below checks cuts off a limb.
	var/mob/living/carbon/organ_owner = owner

	if(field_trauma)
		var/catastrophic = max(brute, burn) >= max_damage || (has_deep_field_wound() && max(brute, burn) >= max_damage * 0.5)
		record_field_wound(brute, burn, !transferred && sharp, transferred ? null : solid_projectile, silent, localized_hit, forced, defer_pain)
		if(!forced && brute > 0 && catastrophic && !cannot_amputate && (dismember_at_max_damage || (sharp && prob(brute / 2))))
			droplimb(clean = FALSE, disintegrate = burn > brute ? DROPLIMB_BURN : DROPLIMB_SHARP, silent = silent)
			return TRUE
		if(updating_health)
			organ_owner.updatehealth("field wound")
		return update_state()

	var/remaining_health = max_damage - (brute_dam + burn_dam)
	// Make sure we don't exceed the maximum damage a limb can take before dismembering
	if((brute_dam + burn_dam + brute + burn) < max_damage)
		brute_dam = round(brute_dam + brute, DAMAGE_PRECISION)
		burn_dam = round(burn_dam + burn, DAMAGE_PRECISION)
	else
		// If we can't inflict the full amount of damage, spread the damage in other ways
		// How much damage can we actually cause?
		if(remaining_health)
			if(brute > 0)
				// Inflict all brute damage we can
				brute_dam = round(min(brute_dam + brute, brute_dam + remaining_health), DAMAGE_PRECISION)
				var/temp = remaining_health
				// How much more damage can we inflict
				remaining_health = max(0, remaining_health - brute)
				// How much brute damage is left to inflict
				brute = max(0, brute - temp)

			if(burn > 0 && remaining_health)
				// Inflict all burn damage we can
				burn_dam = round(min(burn_dam + burn, burn_dam + remaining_health), DAMAGE_PRECISION)
				// How much burn damage is left to inflict
				burn = max(0, burn - remaining_health)

		// If there are still hurties to dispense
		if(burn || brute)
			// List organs we can pass it to
			var/list/obj/item/organ/external/possible_points = list()
			if(parent)
				possible_points += parent

			if(LAZYLEN(children))
				var/all_children_forbidden = TRUE
				for(var/obj/item/organ/external/childpart as anything in children)
					if(!LAZYIN(forbidden_limbs, childpart))
						all_children_forbidden = FALSE
						possible_points += childpart
				if(all_children_forbidden)
					LAZYOR(forbidden_limbs, src)
			else
				LAZYOR(forbidden_limbs, src)

			if(LAZYLEN(forbidden_limbs))
				possible_points -= forbidden_limbs

			// If everything is damaged, no damage
			var/can_distribute = TRUE
			if(owner && LAZYLEN(forbidden_limbs) == length(owner.bodyparts_by_name))
				can_distribute = FALSE

			// Return damage to upper body if nothing is available
			if(parent && !length(possible_points))
				possible_points += parent

			if(can_distribute && length(possible_points))
				// And pass the pain around
				var/obj/item/organ/external/picked_part = pick(possible_points)
				// If the damage was reduced before, don't reduce it again
				picked_part.external_receive_damage(brute, burn, blocked, sharp, used_weapon, forbidden_limbs, TRUE, FALSE, silent, transferred = TRUE)

			// We've ensured all damage to the mob is retained, now let's drop it, if necessary
			var/limb_dropped = FALSE
			if(dismember_at_max_damage && limb_zone != BODY_ZONE_CHEST && limb_zone != BODY_ZONE_PRECISE_GROIN)
				// Clean loss, just drop the limb and be done
				droplimb(clean = TRUE, silent = silent)
				limb_dropped = TRUE

			// If limb took enough damage, try to cut or tear it off.
			if(!limb_dropped && sharp && owner && loc == owner && !cannot_amputate)
				if(original_brute && prob(original_brute / 2))
					droplimb(clean = FALSE, disintegrate = DROPLIMB_SHARP, silent = silent)
					limb_dropped = TRUE
				if(!limb_dropped && original_burn && prob(original_burn / 2))
					droplimb(clean = FALSE, disintegrate = DROPLIMB_BURN, silent = silent)
	if(!field_trauma && burn >= MIN_BURN_DAMAGE_FOR_STOP_BLEEDING)
		if(bleeding_amount > 0 && !has_arterial_bleeding()) //can not stop arterial bleeding
			var/bleeding_heal = min(bleeding_amount, burn * BURN_DAMAGE_STOP_BLEEDING_MOD)
			bleeding_amount = round(bleeding_amount - bleeding_heal, BLEEDING_PRECISION)

	if(!field_trauma)
		calculate_take_bleeding(brute, burn, basic_brute, sharp, remaining_health)

	if(updating_health && (QDELETED(src) || loc != organ_owner || brute_dam != brute_was || burn_dam != burn_was))
		organ_owner?.updatehealth("limb receive damage")

	return update_state()

/obj/item/organ/external/proc/calculate_take_bleeding(brute, burn, basic_brute, sharp, remaining_health)
	//no allowed bleeding for robotic bodyparts
	if(is_robotic())
		return

	if(owner && HAS_TRAIT(owner, TRAIT_NO_BLOOD))
		return

	if(has_arterial_bleeding())
		return //has arterial bleeding, no more bleedings

	if(basic_brute >= MIN_BRUTE_DAMAGE_FOR_BLEEDING || sharp || brute_dam > BRUTE_DAMAGE_FOR_GARANT_BLEEDING)
		var/basic_chance = 25 + basic_brute * 2.5
		var/already_bleeding_chance = bleeding_amount > 0 ? 25 : 0
		var/total_brute_chance = brute_dam >= remaining_health ? 25 : 0
		var/bleeding_probe = min(100, basic_chance + already_bleeding_chance + total_brute_chance)

		if(sharp || prob(bleeding_probe))
			var/bleeding = brute * BRUTE_DAMAGE_TO_BLEEDING_MOD
			if(sharp)
				bleeding = bleeding * 2

			bleeding_amount += round(bleeding, BLEEDING_PRECISION)
			bleeding_amount = min(bleeding_amount, max_bleeding_amount)
			owner?.add_bleeding_bodypart(src)

/obj/item/organ/external/proc/heal_damage(brute, burn, internal = FALSE, robo_repair = FALSE, updating_health = TRUE)
	if(is_robotic() && !robo_repair)
		return FALSE

	var/brute_was = brute_dam
	var/burn_was = burn_dam

	if(!is_robotic() && owner?.uses_field_trauma())
		owner.treat_field_tissue(brute, burn, src)
		if(internal)
			mend_fracture()
			stop_internal_bleeding()
			if(updating_health)
				owner.updatehealth("field wound healing")
			return update_state()
		// Treatment takes effect on the next recovery step. The icon is unchanged now.
		return FALSE
	if(field_wounds_initialized)
		export_field_wounds()
	if(brute > 0 && bleeding_amount > 0)
		var/bleeding_heal = brute * HEAL_DAMAGE_TO_BLEEDING_MOD
		bleeding_amount -= round(bleeding_heal, BLEEDING_PRECISION)
		bleeding_amount = max(bleeding_amount, 0)
		var/min_brute_from_bleeding = bleeding_amount * MIN_DAMAGE_FROM_BLEEDING_MOD
		if(brute_dam - brute < min_brute_from_bleeding)
			// can not full heal bleeding bodypart
			brute = max(0, brute_dam - min_brute_from_bleeding)

	brute_dam = max(round(brute_dam - brute, DAMAGE_PRECISION), 0)
	burn_dam  = max(round(burn_dam - burn, DAMAGE_PRECISION), 0)
	if(is_field_prosthesis() || (owner?.uses_crystal_trauma() && !is_robotic()))
		update_wound_disability()
	if(brute_dam == brute_was && burn_dam == burn_was)
		updating_health = FALSE

	if(internal)
		mend_fracture()
		stop_internal_bleeding()

	brute = HEAL_DAMAGE_TO_BLEEDING_MOD

	if(updating_health)
		owner.updatehealth("limb heal damage")

	return update_state()

/obj/item/organ/external/blob_act()
	external_receive_damage(max_damage, forced = TRUE)

/obj/item/organ/external/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF || !is_robotic())
		return .
	if(emp_shielded(severity))
		. |= EMP_PROTECT_SELF
		return .
	if(is_field_prosthesis() && owner.uses_machine_trauma() && (severity == EMP_HEAVY || severity == EMP_LIGHT))
		COOLDOWN_START(src, drive_reboot, max(COOLDOWN_TIMELEFT(src, drive_reboot), severity == EMP_HEAVY ? 6 SECONDS : 3 SECONDS))
		update_wound_disability()
	if(tough) // Augmented limbs (remember they take -5 brute/-4 burn damage flat so any value below is compensated)
		switch(severity)
			if(EMP_HEAVY)
				// 44 total burn damage with 11 augmented limbs
				if(owner)
					owner.apply_damage(8 * owner.emp_damage_multiplier_external, BURN, def_zone = src)
				else
					external_receive_damage(0, 8)
			if(EMP_LIGHT)
				// 22 total burn damage with 11 augmented limbs
				if(owner)
					owner.apply_damage(6 * owner.emp_damage_multiplier_external, BURN, def_zone = src)
				else
					external_receive_damage(0, 6)
	else if(emp_resistant) // IPC limbs
		switch(severity)
			if(1)
				// 5.28 (9 * 0.66 burn_mod) burn damage, 65.34 damage with 11 limbs.
				if(owner)
					owner.apply_damage(9 * owner.emp_damage_multiplier_external, BURN, def_zone = src)
				else
					external_receive_damage(0, 9)
			if(2)
				// 3.63 (5 * 0.66 burn_mod) burn damage, 39.93 damage with 11 limbs.
				if(owner)
					owner.apply_damage(5.5 * owner.emp_damage_multiplier_external, BURN, def_zone = src)
				else
					external_receive_damage(0, 5.5)
	else // Basic prosthetic limbs
		switch(severity)
			if(1)
				if(owner)
					owner.apply_damage(20 * owner.emp_damage_multiplier_external, BURN, def_zone = src)
				else
					external_receive_damage(0, 20)
			if(2)
				if(owner)
					owner.apply_damage(7 * owner.emp_damage_multiplier_external, BURN, def_zone = src)
				else
					external_receive_damage(0, 7)
	return .

/*
This function completely restores a damaged organ to perfect condition.
*/
/obj/item/organ/external/rejuvenate()
	limb_ischemia = 0
	COOLDOWN_RESET(src, drive_reboot)
	clear_field_wounds()
	fracture_recovery = 0
	internal_clot_progress = 0
	damage_state = "00"
	surgeryize()
	heal_status_wounds(ALL)
	germ_level = 0
	perma_injury = 0
	brute_dam = 0
	burn_dam = 0
	update_wound_disability()
	bleeding_amount = 0
	bleedsuppress = 0
	if(!HAS_TRAIT(src, TRAIT_I_WANT_BRAINS_ORGAN)) // zombies's wounds don't close. Because thats cool.
		open = ORGAN_CLOSED //Closing all wounds.
	fracture = null

	// handle internal organs
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		organ.rejuvenate()

	for(var/obj/item/organ/external/childpart as anything in children)
		childpart.rejuvenate()

	if(owner)
		owner.updatehealth("limb rejuvenate")
	update_state()
	if(!owner)
		START_PROCESSING(SSobj, src)

/obj/item/organ/external/proc/heal_status_wounds(flags_to_heal = ALL)
	if(is_robotic())
		status = ORGAN_ROBOT
		return
	if(HAS_TRAIT(src, TRAIT_I_WANT_BRAINS_ORGAN))
		status = ORGAN_DEAD
		return
	if(flags_to_heal & ORGAN_MUTATED)
		unmutate()
	if(flags_to_heal & ORGAN_DEAD)
		unnecrotize()
	if(flags_to_heal & ORGAN_BROKEN)
		mend_fracture()
	if(flags_to_heal & ORGAN_INT_BLEED)
		stop_internal_bleeding()
	if(flags_to_heal & ORGAN_DISFIGURED)
		undisfigure()

// MARK: Processing & Updating

//Determines if we even need to process this organ.
/obj/item/organ/external/process()
	if(owner)
		//Chem traces slowly vanish
		if(owner.life_tick % 10 == 0)
			for(var/chemID in trace_chemicals)
				trace_chemicals[chemID] = trace_chemicals[chemID] - 1
				if(trace_chemicals[chemID] <= 0)
					trace_chemicals.Remove(chemID)

		if(!has_fracture())
			perma_injury = 0

	if(..())
		if(owner.germ_level > germ_level && infection_check())
			//Open wounds can become infected
			germ_level++

//Updating germ levels. Handles organ germ levels and necrosis.
/*
The INFECTION_LEVEL values defined in setup.dm control the time it takes to reach the different
infection levels. Since infection growth is exponential, you can adjust the time it takes to get
from one germ_level to another using the rough formula:

desired_germ_level = initial_germ_level*e^(desired_time_in_seconds/1000)

So if I wanted it to take an average of 15 minutes to get from level one (100) to level two
I would set INFECTION_LEVEL_TWO to 100*e^(15*60/1000) = 245. Note that this is the average time,
the actual time is dependent on RNG.

INFECTION_LEVEL_ONE		below this germ level nothing happens, and the infection doesn't grow
INFECTION_LEVEL_TWO		above this germ level the infection will start to spread to internal and adjacent organs
INFECTION_LEVEL_THREE	above this germ level the player will take additional toxin damage per second, and will die in minutes without
						antitox..

Note that amputating the affected organ does in fact remove the infection from the player's body.
*/
/obj/item/organ/external/handle_germs()

	if(germ_level < INFECTION_LEVEL_TWO)
		return ..()

	var/germs_amount = 1 * (owner.dna.species.germs_growth_mod * owner.physiology.germs_growth_mod)

	if(germ_level >= INFECTION_LEVEL_TWO)
		//spread the infection to internal organs
		var/obj/item/organ/internal/target_organ = null	//make internal organs become infected one at a time instead of all at once
		for(var/obj/item/organ/internal/organ as anything in internal_organs)
			if(organ.germ_level > 0 && organ.germ_level < min(germ_level, INFECTION_LEVEL_TWO) && (!target_organ || organ.germ_level > target_organ.germ_level))	//once the organ reaches whatever we can give it, or level two, switch to a different one, choosing the organ with the highest germ_level
				target_organ = organ

		if(!target_organ)
			//figure out which organs we can spread germs to and pick one at random
			var/list/candidate_organs = list()
			for(var/obj/item/organ/internal/organ as anything in internal_organs)
				if(organ.germ_level < germ_level)
					candidate_organs += organ

			target_organ = safepick(candidate_organs)

		if(target_organ)
			target_organ.germ_level += germs_amount

		//spread the infection to child and parent organs
		for(var/obj/item/organ/external/childpart as anything in children)
			if(childpart.germ_level < germ_level && !childpart.is_robotic() && (childpart.germ_level < INFECTION_LEVEL_ONE * 2 || prob(30)))
				childpart.germ_level += germs_amount

		if(parent && parent.germ_level < germ_level && !parent.is_robotic() && (parent.germ_level < INFECTION_LEVEL_ONE * 2 || prob(30)))
			parent.germ_level += germs_amount

	if(germ_level >= INFECTION_LEVEL_THREE)
		necrotize()
		germ_level += germs_amount
		owner.adjustToxLoss(1)


/obj/item/organ/external/proc/try_fracture(inflicted_damage, silent = FALSE)
	if(inflicted_damage < LIMB_BONE_CRACK_MIN_DMG)
		return FALSE //too low damage - no fracture

	var/structural_load = field_impact_load(inflicted_damage)
	if(structural_load <= min_broken_damage)
		return FALSE //bodypart is not damaged enough - no fracture

	if(!prob(inflicted_damage * owner.dna.species.bonefragility * owner.physiology.bone_fragility))
		return FALSE // bad luck - no fracture

	var/fracture
	if(inflicted_damage >= LIMB_OPEN_FRACTURE_MIN_DMG)
		fracture = FRACTURE_TYPE_OPEN
	else if(inflicted_damage >= LIMB_CLOSED_FRACTURE_MIN_DMG)
		fracture = FRACTURE_TYPE_CLOSED
	else
		fracture = FRACTURE_TYPE_CRACK

	if(fracture(silent, fracture))
		add_attack_logs(owner, null, "Suffered fracture to [src](Damage: [inflicted_damage], Organ HP: [max_damage - (brute_dam + burn_dam) ])")
		return TRUE
	return FALSE

/obj/item/organ/external/proc/try_internal_bleeding(inflicted_damage, silent = FALSE)
	if(inflicted_damage <= LIMB_INT_BLEEDING_MIN_DMG)
		return FALSE
	if(field_impact_load(inflicted_damage) <= min_internal_bleeding_damage)
		return FALSE
	if(!prob(inflicted_damage))
		return FALSE
	if(internal_bleeding(silent))
		if(owner.uses_field_trauma())
			internal_bleed_severity = clamp(inflicted_damage / 25, 1, 3)
		add_attack_logs(owner, null, "Suffered internal bleeding to [src](Damage: [inflicted_damage], Organ HP: [max_damage - (brute_dam + burn_dam) ])")
		return TRUE
	return FALSE

/obj/item/organ/external/proc/try_arterial_bleeding(inflicted_damage, sharp = FALSE, silent = FALSE)
	if(inflicted_damage <= LIMB_ARTERIAL_BLEEDING_MIN_DMG)
		return FALSE

	if(field_impact_load(inflicted_damage) <= min_arterial_bleeding_damage)
		return FALSE

	var/chance = inflicted_damage * LIMB_ARTERIAL_BLEEDING_CHANCE_MOD
	if(!sharp && owner?.uses_field_trauma())
		chance *= 0.25
	if(!prob(chance))
		return FALSE

	if(arterial_bleeding(silent))
		add_attack_logs(owner, null, "Suffered arterial bleeding to [src](Damage: [inflicted_damage], Organ HP: [max_damage - (brute_dam + burn_dam) ])")
		return TRUE

	return FALSE

// new damage icon system
// returns just the brute/burn damage code
/obj/item/organ/external/proc/damage_state_text()
	var/tburn = 0
	var/tbrute = 0

	if(burn_dam ==0)
		tburn =0
	else if(burn_dam < (max_damage * 0.25 / 2))
		tburn = 1
	else if(burn_dam < (max_damage * 0.75 / 2))
		tburn = 2
	else
		tburn = 3

	if(brute_dam == 0)
		tbrute = 0
	else if(brute_dam < (max_damage * 0.25 / 2))
		tbrute = 1
	else if(brute_dam < (max_damage * 0.75 / 2))
		tbrute = 2
	else
		tbrute = 3
	return "[tbrute][tburn]"

// MARK: Dismemberment

/obj/item/organ/external/proc/droplimb(clean = FALSE, disintegrate = DROPLIMB_SHARP, ignore_children = FALSE, nodamage = FALSE, silent = FALSE)
	if(!owner || cannot_amputate)
		return

	if(HAS_TRAIT(owner, TRAIT_GODMODE))
		return

	if(HAS_TRAIT(owner, TRAIT_I_WANT_BRAINS) && !clean)
		fracture()
		return

	if(!silent)
		switch(disintegrate)
			if(DROPLIMB_SHARP)
				if(!clean)
					var/gore_sound = "[is_robotic() ? "скрежета металла" : "разрывающейся на куски плоти"]"
					owner.visible_message(
						span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] [owner] отрыва[PLUR_ET_YUT(src)]ся!"),
						span_userdanger("Ваш[GEND_A_E_I(src)] [declent_ru(NOMINATIVE)] отрыва[PLUR_ET_YUT(src)]ся!"),
						span_hear("Вы слышите звук [gore_sound]!"),
					)
			if(DROPLIMB_BURN)
				var/gore_sound = "[is_robotic() ? "бульканья расплавленного металла" : "шипения горящей плоти"]"
				owner.visible_message(
					span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] [owner] испепеля[PLUR_ET_YUT(src)]ся!"),
					span_userdanger("Ваш[GEND_A_E_I(src)] [declent_ru(NOMINATIVE)] испепеля[PLUR_ET_YUT(src)]ся!"),
					span_hear("Вы слышите звук [gore_sound]!"),
				)
			if(DROPLIMB_BLUNT)
				var/gore = "[is_robotic() ? "брызги масла и куски скомканного металла": "брызги крови и ошмётки плоти"]"
				var/gore_sound = "[is_robotic() ? "разламывающегося металла" : "отрываемой плоти"]"
				owner.visible_message(
					span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] [owner] отрыва[PLUR_ET_YUT(src)]ся, оставляя после себя [gore]!"),
					span_userdanger("Ваш[GEND_A_E_I(src)] [declent_ru(NOMINATIVE)] отрыва[PLUR_ET_YUT(src)]ся, оставляя после себя [gore]!"),
					span_hear("Вы слышите звук [gore_sound]!")
				)

	var/mob/living/carbon/human/victim = owner //Keep a reference for post-removed().
	var/prosthesis = is_field_prosthesis()
	var/ipc_part = victim?.uses_machine_trauma()
	// Let people make limbs become fun things when removed
	var/atom/movable/dropped_part = remove(victim, ignore_children = ignore_children)

	if(!QDELETED(src) && parent)
		LAZYREMOVE(parent.children, src)
		if(prosthesis)
			if(!nodamage && !clean && !parent.is_robotic())
				parent.import_field_wounds()
				parent.record_field_wound(12, 0, TRUE, silent = silent)
		else if(!nodamage && victim?.uses_field_trauma() && !is_robotic() && !parent.is_robotic())
			// The detached limb keeps its own wounds. A traumatic amputation creates a new source on the stump.
			if(!clean)
				parent.import_field_wounds()
				parent.record_field_wound(18, 0, TRUE, silent = silent)
				parent.arterial_bleeding(silent)
		else if(!nodamage && !ipc_part && !victim?.uses_crystal_trauma() && !parent.is_field_prosthesis())
			var/total_brute = brute_dam
			var/total_burn = burn_dam
			for(var/obj/item/organ/external/childpart as anything in children) //Factor in the children's brute and burn into how much will transfer
				total_brute += childpart.brute_dam
				total_burn += childpart.burn_dam
			parent.external_receive_damage(total_brute, total_burn, forced = TRUE, updating_health = FALSE, silent = silent, transferred = TRUE) //Transfer the full damage to the parent, bypass limb damage reduction.
		parent = null
		setDir(SOUTH)

	if(victim)
		victim.updatehealth("droplimb")
		victim.regenerate_icons()

	switch(disintegrate)
		if(DROPLIMB_SHARP)
			if(!QDELETED(src))
				compile_icon()
				if(!field_wounds_initialized && !prosthesis && !ipc_part)
					brute_dam = 0
					burn_dam = 0  //Reset the damage on the limb; the damage should have transferred to the parent; we don't want extra damage being re-applied when then limb is re-attached

			if(!clean && !QDELETED(dropped_part))	// we need to separate this in case [remove()] returned smth else but our src
				dropped_part.add_mob_blood(victim)
				var/matrix/new_transform = matrix(dropped_part.transform)
				new_transform.Turn(rand(180))
				dropped_part.transform = new_transform
				// Throw limb around.
				if(isturf(dropped_part.loc))
					dropped_part.throw_at(get_edge_target_turf(dropped_part, pick(GLOB.alldirs)), rand(1, 3), 30)
				dropped_part.dir = SOUTH

			return dropped_part

		else
			if(!QDELETED(src))
				qdel(src) // If you flashed away to ashes, YOU FLASHED AWAY TO ASHES

			return null

/obj/item/organ/external/proc/disembowel(spillage_zone = BODY_ZONE_CHEST, silent = FALSE)
	if(!owner)
		return FALSE

	var/mob/living/carbon/human/organ_owner = owner

	if(!iscarbon(organ_owner))
		return FALSE

	var/organ_spilled = FALSE
	var/owner_turf = get_turf(organ_owner)
	if(!silent)
		organ_owner.add_splatter_floor(owner_turf)
		playsound(owner_turf, 'sound/effects/splat.ogg', 25, TRUE)

	for(var/obj/item/organ/organ as anything in organ_owner.internal_organs)
		var/organ_zone = check_zone(organ.parent_organ_zone)
		if(organ_zone == spillage_zone)
			var/atom/movable/thing = organ.remove(organ_owner)
			if(!QDELETED(thing))
				organ_spilled = TRUE
				thing.forceMove(drop_location())

	if(organ_spilled && !silent)
		organ_owner.visible_message(
			span_danger("Внутренности [organ_owner] выпадают на землю со шлёпающим звуком!"),
			span_userdanger("Ваши внутренности выпадают на землю со шлёпающим звуком!")
		)

	open = ORGAN_ORGANIC_OPEN
	owner.add_bleeding_bodypart(src)
	return TRUE

/obj/item/organ/external/chest/droplimb(clean = FALSE, disintegrate = DROPLIMB_SHARP, ignore_children = FALSE, nodamage = FALSE, silent = FALSE)
	return disembowel(BODY_ZONE_CHEST, silent)

/obj/item/organ/external/groin/droplimb(clean = FALSE, disintegrate = DROPLIMB_SHARP, ignore_children = FALSE, nodamage = FALSE, silent = FALSE)
	return disembowel(BODY_ZONE_PRECISE_GROIN, silent)

/obj/item/organ/external/attackby(obj/item/I, mob/user, params)
	if(I.sharp)
		add_fingerprint(user)
		if(!length(contents))
			balloon_alert(user, "внутри ничего нет!")
			return ATTACK_CHAIN_PROCEED
		playsound(loc, 'sound/weapons/slice.ogg', 50, TRUE, -1)
		user.visible_message(
			span_warning("[user] начина[PLUR_ET_YUT(user)] вырезать внутренности из [declent_ru(GENITIVE)]."),
			span_notice("Вы начинаете вырезать внутренности из [declent_ru(GENITIVE)]."),
		)
		if(!do_after(user, 5 SECONDS, src, category = DA_CAT_SURGERY) || !length(contents))
			return ATTACK_CHAIN_PROCEED
		playsound(loc, 'sound/weapons/slice.ogg', 50, TRUE, -1)
		user.visible_message(
			span_warning("[user] выреза[PLUR_ET_YUT(user)] внутренности из [declent_ru(GENITIVE)]."),
			span_notice("Вы вырезаете внутренности из [declent_ru(GENITIVE)]."),
		)
		drop_organs()
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/**
 * Empties the bodypart from its organs and other things inside it.
 */
/obj/item/organ/external/proc/drop_organs(atom/drop_loc, special = ORGAN_MANIPULATION_DEFAULT, ignore_children = FALSE, silent = FALSE)
	drop_loc = drop_loc ? drop_loc : drop_location()
	var/mob/living/carbon/human/organ_owner = owner

	var/need_compile = !ignore_children && LAZYLEN(children)

	remove_all_embedded_objects()

	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		if(organ_owner)
			var/atom/movable/thing = organ.remove(organ_owner, special)
			if(!QDELETED(thing))
				thing.forceMove(drop_loc)
		else
			LAZYREMOVE(internal_organs, organ)
			organ.forceMove(drop_loc)

	if(!ignore_children)
		for(var/obj/item/organ/external/childpart as anything in children)
			if(organ_owner)
				if(childpart.limb_zone == BODY_ZONE_PRECISE_GROIN)
					for(var/obj/item/organ/external/groinpart as anything in childpart.children)
						groinpart.compile_icon()
						if(!groinpart.field_wounds_initialized)
							groinpart.brute_dam = 0
							groinpart.burn_dam = 0
						var/atom/movable/groin_thing = groinpart.remove(organ_owner, special)
						if(!QDELETED(groin_thing))
							groin_thing.forceMove(drop_loc)
					continue
				childpart.compile_icon()
				if(!childpart.field_wounds_initialized)
					childpart.brute_dam = 0
					childpart.burn_dam = 0
				var/atom/movable/thing = childpart.remove(organ_owner, special)
				if(!QDELETED(thing))
					thing.forceMove(drop_loc)
			else
				childpart.compile_icon()
				LAZYREMOVE(children, childpart)
				childpart.parent = null
				childpart.forceMove(drop_loc)
				childpart.dir = SOUTH

	for(var/obj/item/thing in contents)
		if(isexternalorgan(thing))
			continue
		thing.forceMove(drop_loc)

	if(organ_owner)
		organ_owner.updatehealth("drop_organs")
		organ_owner.UpdateDamageIcon()
		organ_owner.regenerate_icons()

	if(!silent && !is_robotic())
		playsound(drop_loc, 'sound/effects/splat.ogg', 25, TRUE)

	if(need_compile)
		compile_icon()

// MARK: Helpers

/obj/item/organ/external/proc/release_restraints(mob/living/carbon/human/holder, silent = FALSE)
	if(!holder)
		holder = owner
	if(!holder)
		return
	if(holder.handcuffed && (limb_zone in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)))
		if(!silent)
			holder.visible_message(
				span_warning("[capitalize(holder.handcuffed.declent_ru(NOMINATIVE))] спадыва[PLUR_ET_YUT(holder.handcuffed)] с [holder.name]."),
				span_warning("[capitalize(holder.handcuffed.declent_ru(NOMINATIVE))] спадыва[PLUR_ET_YUT(holder.handcuffed)] с вас.")
			)
		holder.drop_item_ground(holder.handcuffed)

	if(holder.legcuffed && (limb_zone in list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)))
		if(!silent)
			holder.visible_message(
				span_warning("[capitalize(holder.legcuffed.declent_ru(NOMINATIVE))] спадыва[PLUR_ET_YUT(holder.legcuffed)] с [holder.name]."),
				span_warning("[capitalize(holder.legcuffed.declent_ru(NOMINATIVE))] спадыва[PLUR_ET_YUT(holder.legcuffed)] с вас.")
			)
		holder.drop_item_ground(holder.legcuffed)

/obj/item/organ/external/proc/internal_bleeding(silent = FALSE)
	if(owner)
		if(HAS_TRAIT(owner, TRAIT_GODMODE))
			return FALSE
		if(HAS_TRAIT(owner, TRAIT_NO_BLOOD))
			return FALSE
	if(is_robotic())
		return FALSE
	if(has_internal_bleeding() || cannot_internal_bleed)
		return FALSE

	internal_clot_progress = 0
	internal_bleed_severity = 1
	status |= ORGAN_INT_BLEED
	owner.add_bleeding_bodypart(src)
	if(!silent && !owner.uses_field_trauma())
		INVOKE_ASYNC(owner, TYPE_PROC_REF(/mob, emote), "scream")

	if(owner && !silent)
		owner.custom_pain("Вы чувствуете, как что-то разорвалось внутри [GEND_YOURS(src)] [declent_ru(GENITIVE)]!")

	return TRUE

/obj/item/organ/external/proc/has_internal_bleeding()
	return (status & ORGAN_INT_BLEED)

/obj/item/organ/external/proc/stop_internal_bleeding()
	if(owner && HAS_TRAIT(owner, TRAIT_NO_BLOOD))
		return FALSE
	if(is_robotic())
		return FALSE
	if(!has_internal_bleeding())
		return FALSE

	status &= ~ORGAN_INT_BLEED
	release_vessel_clamp(FALSE)

	return TRUE

/obj/item/organ/external/proc/arterial_bleeding(silent = FALSE)
	if(owner && (HAS_TRAIT(owner, TRAIT_GODMODE) || HAS_TRAIT(owner, TRAIT_NO_BLOOD)))
		return FALSE

	if(is_robotic())
		return FALSE

	if(has_arterial_bleeding() || cannot_arterial_bleed)
		return FALSE

	bleeding_amount = LIMB_ARTERIAL_BLEEDING_SIZE
	owner.add_bleeding_bodypart(src)
	if(!silent && !owner.uses_field_trauma())
		INVOKE_ASYNC(owner, TYPE_PROC_REF(/mob, emote), "scream")

	if(owner && !silent)
		owner.custom_pain("Из ваш[GEND_HIS_HER(src)] [declent_ru(GENITIVE)] хлещет кровь!")
		owner.visible_message(span_warning("Из [declent_ru(GENITIVE)] [owner.declent_ru(PREPOSITIONAL)] хлещет кровь!"))

	return TRUE


/obj/item/organ/external/proc/has_arterial_bleeding()
	return bleeding_amount > max_bleeding_amount

/obj/item/organ/external/proc/has_heavy_bleeding()
	return surface_bleeding() > 0.5 * max_bleeding_amount

/obj/item/organ/external/proc/stop_arterial_bleeding()
	if(owner && HAS_TRAIT(owner, TRAIT_NO_BLOOD))
		return FALSE

	if(is_robotic())
		return FALSE

	if(!has_arterial_bleeding())
		return FALSE

	release_vessel_clamp(TRUE)
	bleeding_amount = 0.1 * max_bleeding_amount //low bleeding exists after stop arterial bleed
	return TRUE

/obj/item/organ/external/proc/stop_bleeding()
	bleeding_amount = 0
	for(var/datum/field_wound/wound as anything in field_wounds)
		wound.clotted = TRUE

/obj/item/organ/external/proc/fracture(silent = FALSE, datum/fracture_type/new_fracture = FRACTURE_TYPE_CLOSED)
	if(!CONFIG_GET(flag/bones_can_break))
		return FALSE
	if(owner && HAS_TRAIT(owner, TRAIT_GODMODE))
		return FALSE
	if(is_robotic() || cannot_break)
		return FALSE
	if(has_fracture() && fracture.power >= new_fracture.power)
		return FALSE

	if(owner && !silent)
		owner.custom_pain("Вы чувствуете, как что-то сломалось внутри [GEND_YOURS(src)] [declent_ru(GENITIVE)]!")
		owner.visible_message(
			span_warning("Вы слышите громкий хруст, исходящий от [owner]."),
			null,
			span_hear("Вы слышите громкий хруст."),
		)

		playsound(owner, SFX_BONEBREAK, 150, TRUE)

		if(owner.has_pain() && !owner.uses_field_trauma())
			INVOKE_ASYNC(owner, TYPE_PROC_REF(/mob, emote), "scream")

	fracture_recovery = 0
	if(new_fracture.is_open)
		remove_splint(silent = TRUE)
		owner?.add_bleeding_bodypart(src)
	fracture = new_fracture
	status |= ORGAN_BROKEN
	broken_description = fracture.description
	perma_injury = brute_dam
	owner.apply_status_effect(/datum/status_effect/ignore_fracture, 10 SECONDS)

	// Fractures have a chance of getting you out of restraints
	if(prob(25))
		release_restraints(silent = silent)

	SEND_SIGNAL(owner, COMSIG_CARBON_RECEIVE_FRACTURE, fracture)
	return TRUE

/obj/item/organ/external/proc/has_fracture()
	return (status & ORGAN_BROKEN) && fracture != null

/obj/item/organ/external/proc/mend_fracture()
	if(is_robotic())
		return FALSE
	if(!has_fracture())
		return FALSE

	status &= ~ORGAN_BROKEN
	fracture = null
	perma_injury = 0
	remove_splint()

	return TRUE

/obj/item/organ/external/proc/apply_splint()
	if(is_splinted())
		return FALSE
	if(!has_fracture())
		return FALSE

	if(!fracture.can_splint)
		balloon_alert(usr, "наложение шины невозможно!")
		return FALSE

	status |= ORGAN_SPLINTED
	if(owner)
		LAZYOR(owner.splinted_limbs, src)
		splinted_count = owner.step_count

	return TRUE

/obj/item/organ/external/proc/is_splinted()
	return (status & ORGAN_SPLINTED)

/obj/item/organ/external/proc/remove_splint(splint_break = FALSE, silent = FALSE)
	if(!is_splinted())
		return FALSE

	status &= ~ORGAN_SPLINTED
	splinted_count = 0
	if(owner)
		LAZYREMOVE(owner.splinted_limbs, src)
		if(splint_break)
			owner.Stun(4 SECONDS)
			if(owner.has_pain() && !silent)
				INVOKE_ASYNC(owner, TYPE_PROC_REF(/mob, emote), "scream")
				owner.visible_message(
					span_danger("Шина спадает с [declent_ru(GENITIVE)] [owner], заставляя [GEND_HIS_HER(owner)] кричать от боли!"),
					span_userdanger("Шина спадает с [GEND_YOURS(src)] [declent_ru(GENITIVE)], заставляя вас кричать от боли!"),
					span_hear("Вы слышите глухой звук падения чего-то, сопровождающийся громким криком!")
				)
			else if(!silent)
				owner.visible_message(
					span_danger("Шина на [declent_ru(PREPOSITIONAL)] [owner] распутывается и спадает!"),
					span_userdanger("Шина на ваш[GEND_EM_EI_EM_IH(src)] [declent_ru(PREPOSITIONAL)] распутывается и спадает!"),
				)

	return TRUE

/obj/item/organ/external/proc/has_fracture_or_splint()
	return (status & (ORGAN_BROKEN|ORGAN_SPLINTED))

/obj/item/organ/external/robotize(make_tough = FALSE, company, convert_all = TRUE)
	. = ..()

	clear_field_wounds()
	fracture_recovery = 0
	internal_clot_progress = 0
	status &= ~ORGAN_INT_BLEED
	bleeding_amount = 0
	status &= ~ORGAN_SPLINTED
	status &= ~ORGAN_DEAD
	status &= ~ORGAN_MUTATED
	perma_injury = 0
	splinted_count = 0

	//robot limbs take reduced damage
	if(make_tough)
		tough = TRUE
	else
		dismember_at_max_damage = TRUE

	// Robot parts also lack bones
	// This is so surgery isn't kaput, let's see how this does
	encased = null

	SEND_SIGNAL(src, COMSIG_EXTERNAL_ORGAN_ROBOTIZED)

	if(istext(company))
		set_company(company)

	cannot_break = TRUE
	get_icon()

	for(var/obj/item/organ/external/bodypart as anything in children)
		if(convert_all || (convertable_children && (bodypart.type in convertable_children)))
			bodypart.robotize(make_tough, company, convert_all)

/obj/item/organ/external/necrotize(silent = FALSE, ignore_vital_death = FALSE)
	if(status & (ORGAN_ROBOT|ORGAN_DEAD))
		return
	. = is_usable()
	status |= ORGAN_DEAD
	if(dead_icon)
		icon_state = dead_icon
	if(owner)
		owner.update_body()
		if(!silent)
			owner.balloon_alert(owner, "конечность не двигается!")
			to_chat(owner, span_danger("Вы перестаёте чувствовать [GEND_YOUR(src)] [declent_ru(ACCUSATIVE)]!"))
		if(vital && !ignore_vital_death)
			owner.death()

/obj/item/organ/external/unnecrotize()
	if(!is_dead())
		return
	. = is_usable()
	status &= ~ORGAN_DEAD
	if(owner)
		owner.update_body()

/obj/item/organ/external/proc/mutate(silent = FALSE)
	if(owner && HAS_TRAIT(owner, TRAIT_GODMODE))
		return
	if(is_robotic())
		return
	if(is_mutated())
		return
	. = is_usable()
	status |= ORGAN_MUTATED
	if(owner)
		owner.update_body(rebuild_base = TRUE) //Forces all bodyparts to update in order to correctly render the deformed sprite.
		if(!silent)
			to_chat(owner, span_warning("Ваш[GEND_A_E_I(src)] [declent_ru(NOMINATIVE)] ощуща[PLUR_ET_YUT(src)]ся неествественным[PLUR_I(src)] и чужеродным[PLUR_I(src)]."))

/obj/item/organ/external/proc/unmutate(silent = FALSE)
	if(!is_mutated())
		return
	if(is_robotic())
		return
	. = is_usable()
	status &= ~ORGAN_MUTATED
	if(owner)
		owner.update_body(rebuild_base = TRUE) //Forces all bodyparts to update in order to correctly return them to normal.
		if(!silent)
			to_chat(owner, span_warning("Ваш[GEND_A_E_I(src)] [declent_ru(NOMINATIVE)] приход[PLUR_IT_YAT(src)] в норму, а чувство неествественности уходит."))

/obj/item/organ/external/proc/is_mutated()
	return (status & ORGAN_MUTATED)

/obj/item/organ/external/proc/get_damage()	//returns total damage
	return max(brute_dam + burn_dam - perma_injury, perma_injury)	//could use health?

/obj/item/organ/external/proc/has_infected_wound()
	if(germ_level > INFECTION_LEVEL_ONE)
		return TRUE
	return FALSE

/obj/item/organ/external/proc/is_usable()
	if(wound_prevents_use())
		return FALSE
	if(is_robotic() && !tough && get_damage() >= max_damage && !is_field_prosthesis())
		return FALSE
	if(owner && HAS_TRAIT(owner, TRAIT_I_WANT_BRAINS))
		return TRUE
	return !(status & (ORGAN_MUTATED|ORGAN_DEAD))

/obj/item/organ/external/proc/is_malfunctioning()
	if(is_field_prosthesis())
		var/wear = (brute_dam + burn_dam) / max_damage
		return wear >= PROSTHETIC_DRIVE_WEAR && wear < PROSTHETIC_FAILURE && prob(5 + 30 * (wear - PROSTHETIC_DRIVE_WEAR))
	return (is_robotic() && (brute_dam + burn_dam) >= 10 && prob(brute_dam + burn_dam) && !tough)

/obj/item/organ/external/proc/is_field_prosthesis()
	return is_robotic() && (limb_body_flag & (ARMS|HANDS|LEGS|FEET)) && (owner?.uses_field_trauma() || owner?.uses_machine_trauma())

/// Extra effort when a worn but functioning drive is actively loaded.
/obj/item/organ/external/proc/prosthetic_drive_load()
	if(!is_robotic() || wound_prevents_use())
		return 0
	var/wear = (brute_dam + burn_dam) / max_damage
	return wear >= PROSTHETIC_DRIVE_WEAR ? wear : 0

/// A stalled drive needs access from inside. A temporary EMP reboot is not a broken drive.
/obj/item/organ/external/proc/needs_panel_repair()
	return max(brute_dam, burn_dam) > ROBOLIMB_SELF_REPAIR_CAP || (is_field_prosthesis() && brute_dam + burn_dam >= max_damage * PROSTHETIC_FAILURE)

/obj/item/organ/external/proc/plating_description()
	var/list/lines = list()
	if(brute_dam)
		lines += "Деформация корпуса"
	if(burn_dam)
		lines += "Повреждение проводки"
	if(SEND_SIGNAL(src, COMSIG_CHECK_NANITE_COATING) & COMPONENT_NANITES_ACTIVE)
		lines += "Наниты восстанавливают участок"
	else if(needs_panel_repair() && !open)
		lines += "Повреждены внутренние элементы корпуса"
	return lines.Join("\n")

/obj/item/organ/external/proc/can_patch_chassis(mob/living/user, obj/item/tool)
	if(!owner || !tool || !is_robotic() || open || needs_panel_repair() || HAS_TRAIT(owner, TRAIT_REPAIRING_LIMB))
		return FALSE
	if(tool.tool_behaviour == TOOL_WELDER)
		return brute_dam && tool.tool_use_check(user, 1, silent = TRUE)
	var/obj/item/stack/cable_coil/cable = tool
	return istype(cable) && burn_dam && cable.get_amount()

/// Use exactly the part clicked, not the user's current aim or a neighbouring segment.
/obj/item/organ/external/proc/patch_chassis(mob/living/user, obj/item/tool)
	var/mob/living/carbon/human/patient = owner
	if(!patient || user.get_active_hand() != tool || !user.Adjacent(patient) || !patient.IsReachableBy(user))
		return FALSE
	if(!can_patch_chassis(user, tool))
		if(needs_panel_repair() || open)
			user.balloon_alert(user, "откройте техпанель!")
		else
			user.balloon_alert(user, "ремонт недоступен!")
		return FALSE
	var/welding = tool.tool_behaviour == TOOL_WELDER
	var/delay = user == patient ? patient.robotic_limb_repair_time : 0
	ADD_TRAIT(patient, TRAIT_REPAIRING_LIMB, UNIQUE_TRAIT_SOURCE(user))
	var/finished = welding ? tool.use_tool(patient, user, delay, amount = 1, volume = tool.tool_volume) : (!delay || do_after(user, delay, patient, NONE))
	REMOVE_TRAIT(patient, TRAIT_REPAIRING_LIMB, UNIQUE_TRAIT_SOURCE(user))
	if(!finished || QDELETED(src) || QDELETED(patient) || QDELETED(tool) || owner != patient || user.get_active_hand() != tool || !user.Adjacent(patient) || !patient.IsReachableBy(user) || open || !is_robotic() || needs_panel_repair())
		return FALSE
	if(welding)
		heal_damage(HEALPERWELD, 0, robo_repair = TRUE)
		if(ismachineperson(patient))
			patient.bleed_rate = 0
		if(patient.IgniteMob())
			add_attack_logs(user, patient, "set on fire with [tool]")
	else
		var/obj/item/stack/cable_coil/cable = tool
		if(!cable.patch_wiring(src))
			return FALSE
	user.visible_message(span_notice("[user] ремонтиру[PLUR_ET_YUT(user)] [welding ? "корпус" : "проводку"] [declent_ru(GENITIVE)] [patient]."))
	patient.UpdateDamageIcon()
	SEND_SIGNAL(patient, COMSIG_HUMAN_SURFACE_CHANGED)
	return TRUE

/obj/item/organ/external/proc/prosthesis_finding()
	if(!COOLDOWN_FINISHED(src, drive_reboot))
		return "перезапуск привода после ЭМИ"
	var/wear = (brute_dam + burn_dam) / max_damage
	if(wear >= PROSTHETIC_FAILURE)
		return "отказ привода протеза"
	if(wear >= PROSTHETIC_DRIVE_WEAR)
		return "привод протеза работает с перебоями"
	if(wear > 0)
		return burn_dam > brute_dam ? "термическое повреждение протеза" : "вмятины на корпусе протеза"

/obj/item/organ/external/proc/disfigure(silent = FALSE)
	if(is_disfigured() || is_robotic())
		return FALSE

	if(owner)
		if(HAS_TRAIT(owner, TRAIT_GODMODE))
			return FALSE

		if(!silent)
			owner.visible_message(
				span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] [owner] превраща[PLUR_ET_YUT(src)]ся в кровавую кашу, издавая тошнотворный звук!"),
				span_userdanger("Ваш[GEND_A_E_I(src)] [declent_ru(NOMINATIVE)] превраща[PLUR_ET_YUT(src)]ся в кровавую кашу!"),
				span_hear("Вы слышите тошнотворный звук.")
			)
		owner.update_hud_set()

	status |= ORGAN_DISFIGURED

	return TRUE

/obj/item/organ/external/proc/is_disfigured()
	return (status & ORGAN_DISFIGURED)

/obj/item/organ/external/proc/undisfigure()
	if(is_robotic())
		return FALSE

	if(!is_disfigured())
		return FALSE

	status &= ~ORGAN_DISFIGURED
	owner.update_hud_set()

	return TRUE

/obj/item/organ/external/proc/infection_check()
	if(owner && HAS_TRAIT(owner, TRAIT_GODMODE))
		return FALSE
	var/total_damage = brute_dam + burn_dam
	if(total_damage)
		if(total_damage < 10) //small amounts of damage aren't infectable
			return FALSE

		if(owner && !owner.bleed_rate && total_damage < 25)
			return FALSE

		var/dam_coef = round(total_damage / 10)
		return prob(dam_coef * 10)
	return FALSE

/obj/item/organ/external/serialize()
	var/list/data = ..()
	if(is_robotic())
		data["company"] = model
	// If we wanted to store wound information, here is where it would go
	return data

/obj/item/organ/external/deserialize(list/data)
	var/company = data["company"]
	if(company && istext(company))
		set_company(company)
	..() // Parent call loads in the DNA
	if(data["dna"])
		sync_colour_to_dna()

/obj/item/organ/external/proc/set_company(company)
	model = company
	var/datum/robolimb/R = GLOB.all_robolimbs[company]
	if(R)
		force_icon = R.icon
		name = "[R.company] [initial(name)]"
		if(ru_names)
			for(var/i = 1; i <= 6; i++)
				ru_names[i] = "[initial(ru_names[i])] [R.company]"
		desc = "[R.desc]"

/obj/item/organ/external/proc/remove_all_embedded_objects(atom/drop_loc, clear_alert = TRUE)
	. = 0
	if(!LAZYLEN(embedded_objects))
		return .
	drop_loc = drop_loc ? drop_loc : drop_location()
	for(var/obj/item/thing as anything in embedded_objects)
		LAZYREMOVE(embedded_objects, thing)
		thing.forceMove(drop_loc)
		.++
	if(clear_alert && owner && !owner.has_embedded_objects())
		owner.clear_alert(ALERT_EMBEDDED)
	return .

/obj/item/organ/external/proc/remove_embedded_object(obj/item/thing, atom/drop_loc, clear_alert = TRUE)
	if(!LAZYIN(embedded_objects, thing))
		return FALSE
	LAZYREMOVE(embedded_objects, thing)
	thing.forceMove(drop_loc ? drop_loc : drop_location())
	if(clear_alert && owner && !owner.has_embedded_objects())
		owner.clear_alert(ALERT_EMBEDDED)
	return TRUE

/obj/item/organ/external/proc/add_embedded_object(obj/item/thing, throw_alert = TRUE)
	LAZYOR(embedded_objects, thing)
	owner?.add_bleeding_bodypart(src)
	thing.forceMove(src)
	if(throw_alert)
		owner?.throw_alert(ALERT_EMBEDDED, /atom/movable/screen/alert/embeddedobject)

/obj/item/organ/external/proc/remove_tourniquet(atom/drop_loc)
	if(!tourniquet)
		return

	var/obj/item/tourniquet/band = tourniquet
	band.detach()
	band.forceMove(drop_loc ? drop_loc : drop_location())

#undef LIMB_SHARP_THRESH_INT_DMG
#undef LIMB_THRESH_INT_DMG
#undef LIMB_DMG_PROB
#undef LIMB_INT_BLEEDING_MIN_DMG
#undef LIMB_ARTERIAL_BLEEDING_MIN_DMG
#undef LIMB_ARTERIAL_BLEEDING_CHANCE_MOD
#undef LIMB_ARTERIAL_BLEEDING_SIZE
#undef LIMB_BONE_CRACK_MIN_DMG
#undef LIMB_CLOSED_FRACTURE_MIN_DMG
#undef LIMB_OPEN_FRACTURE_MIN_DMG
