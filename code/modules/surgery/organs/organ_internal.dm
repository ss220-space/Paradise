#define ORGAN_ROTT_FILTER "organ_rott_overlay"
#define ORGAN_ROTT_FILTER_PRIORITY 2

GLOBAL_LIST_EMPTY(organ_rott_overlay_icons)

/obj/item/organ/internal
	origin_tech = "biotech=3"
	force = 1
	w_class = WEIGHT_CLASS_SMALL
	light_system = OVERLAY_LIGHT
	light_on = FALSE

	lefthand_file = 'icons/mob/inhands/organ_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/organ_righthand.dmi'
	/// Unique slot this organ occupies. See [combat.dm] for defines. DO NOT add slots with matching names to different zones - it will break internal_organs_slot list!
	var/slot = NONE
	/// Whether it shows up as an option to remove during surgery.
	var/unremovable = FALSE
	var/can_see_food = FALSE
	/// Empty list == all species allowed
	var/list/species_restrictions
	/// The icon file for the augment that shows outside the mob, if any.
	var/augment_icon = null
	/// The icon state for the augment that shows outside the mob, if any.
	var/augment_state = null
	/// Does this organ have a extra render mechanic?
	var/do_extra_render = FALSE
	/// Native organs acquire their permanent donor group on removal. A loose organ uses its own DNA.
	var/donor_blood_group
	var/rejection_seconds = 0

	/// Carry sub-precision doses with the organ so the dose per second is independent of tick length.
	var/field_injury_remainder = 0

/obj/item/organ/internal/Initialize(mapload)
	. = ..()

	if(iscarbon(loc))
		insert(loc, ORGAN_MANIPULATION_INITIALIZE)

	update_damage_overlay(0)

/obj/item/organ/internal/update_damage_overlay(old_damage)
	if(is_robotic() || !damage || !max_damage)
		remove_filter(ORGAN_ROTT_FILTER)
		return

	if(damage == old_damage)
		return

	var/falpha = round(damage / max_damage * 255)
	var/list/params = GLOB.organ_rott_overlay_icons["[falpha]"]

	if(!params)
		params = layering_filter(
			icon = icon('icons/obj/surgery.dmi', "rotten_organs_overlay"),
			color = rgb(255, 255, 255, falpha),
			blend_mode = BLEND_INSET_OVERLAY)
		GLOB.organ_rott_overlay_icons["[falpha]"] = params

	add_filter(ORGAN_ROTT_FILTER, ORGAN_ROTT_FILTER_PRIORITY, params)

// user = who operates on target. Optional for fail_message, can be null(silent check)
// target = the carbon we're testing for suitability
// fail_message = message that user will receive if the checks failed. FALSE make it quiet even with "user"
/obj/item/organ/internal/proc/can_insert(mob/living/user, mob/living/carbon/target, fail_message = "Данное существо не способно принять этот орган!")
	if(!LAZYLEN(species_restrictions))
		return TRUE

	if(!istype(target) && !target.dna?.species) // only carbons have species
		return FALSE

	if(target.dna.species.name in species_restrictions)
		return TRUE

	if(user && fail_message)
		to_chat(user, span_warning(fail_message))

	return FALSE

/obj/item/organ/internal/proc/insert(mob/living/carbon/target, special = ORGAN_MANIPULATION_DEFAULT)
	if(!iscarbon(target) || owner == target)
		return FALSE

	. = TRUE

	do_pickup_animation(src, target)

	var/obj/item/organ/internal/replaced = target.get_organ_slot(slot)

	if(replaced)
		replaced.remove(target, ORGAN_MANIPULATION_NOEFFECT)

	if(special != ORGAN_MANIPULATION_INITIALIZE && !is_robotic() && !donor_blood_group)
		donor_blood_group = dna?.blood_type
	owner = target
	target.internal_organs |= src
	target.internal_organs_slot[slot] = src

	if(ishuman(target))
		var/mob/living/carbon/human/h_target = target
		var/obj/item/organ/external/parent = h_target.get_organ(check_zone(parent_organ_zone))
		if(!istype(parent))
			stack_trace("[src] attempted to insert into a [parent_organ_zone], but [parent_organ_zone] wasn't an organ! [atom_loc_line(h_target)]")
		else
			LAZYOR(parent.internal_organs, src)

		h_target.update_int_organs()

	loc = null

	for(var/datum/action/action as anything in actions)
		action.Grant(target)

	if(vital)
		target.update_stat("Vital organ inserted")

	SEND_SIGNAL(src, COMSIG_ORGAN_IMPLANTED, target)

	STOP_PROCESSING(SSobj, src)

/**
 * Removes the given organ from its owner.
 * Returns the removed object, which is usually just itself.
 * However, you MUST set the object's positiion yourself when you call this!
 */
/obj/item/organ/internal/remove(mob/living/carbon/target, special = ORGAN_MANIPULATION_DEFAULT)
	if(!owner)
		stack_trace("\'remove\' called on [src] without an owner! Mob: [target], [atom_loc_line(target)]")
		return

	if(target != owner)
		return

	if(!is_robotic() && !donor_blood_group)
		donor_blood_group = owner.dna?.blood_type
	var/mob/living/carbon/organ_owner = target || owner
	var/send_signal = FALSE

	if(iscarbon(organ_owner))
		organ_owner.internal_organs -= src

		if(organ_owner.internal_organs_slot[slot] == src)
			organ_owner.internal_organs_slot[slot] = null

			if(!special)
				send_signal = TRUE

		if(vital && !special && organ_owner.stat != DEAD)
			if(istype(src, /obj/item/organ/internal/cell) && owner.uses_machine_trauma())
				owner.updatehealth("IPC battery removed")
			else
				organ_owner.death()

	if(ishuman(organ_owner))
		var/mob/living/carbon/human/h_owner = organ_owner
		var/obj/item/organ/external/parent = h_owner.get_organ(check_zone(parent_organ_zone))
		if(isexternalorgan(parent))
			LAZYREMOVE(parent.internal_organs, src)
		else
			stack_trace("[src] attempted to remove from a [parent_organ_zone], but [parent_organ_zone] didn't exist! [atom_loc_line(target)]")
		h_owner.update_int_organs()

	for(var/datum/action/action as anything in actions)
		action.Remove(organ_owner)

	if(send_signal)
		SEND_SIGNAL(organ_owner, COMSIG_CARBON_LOSE_ORGAN, src)
		SEND_SIGNAL(src, COMSIG_ORGAN_REMOVED, organ_owner)

	owner = null
	START_PROCESSING(SSobj, src)
	if(destroy_on_removal && !QDELETED(src))
		qdel(src)
		return
	return src

/obj/item/organ/internal/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF || !is_robotic())
		return .
	if(emp_shielded(severity))
		. |= EMP_PROTECT_SELF
		return .
	if(istype(src, /obj/item/organ/internal/cyberimp))
		return .
	switch(severity)
		if(EMP_HEAVY)
			internal_receive_damage(20 * (owner ? owner.emp_damage_multiplier_internal : 1), silent = TRUE)
		if(EMP_LIGHT)
			internal_receive_damage(7 * (owner ? owner.emp_damage_multiplier_internal : 1), silent = TRUE)
	return .

/obj/item/organ/internal/replaced(mob/living/carbon/human/target, special = ORGAN_MANIPULATION_DEFAULT)
	insert(target)

/obj/item/organ/internal/item_action_slot_check(slot, mob/user, datum/action/action)
	return FALSE

/obj/item/organ/internal/proc/on_find(mob/living/finder)
	return

/obj/item/organ/internal/proc/is_rejecting()
	if(!donor_blood_group || !owner || is_robotic() || HAS_TRAIT(owner, TRAIT_NO_BLOOD) || !owner.dna?.species.has_organ[slot])
		return FALSE
	return !(donor_blood_group in get_safe_blood(owner.dna.blood_type))

/obj/item/organ/internal/proc/advance_rejection(seconds)
	if(!is_rejecting())
		rejection_seconds = 0
		return
	if(is_dead() || seconds <= 0 || owner.stat == DEAD || HAS_TRAIT(owner, TRAIT_STASIS) || HAS_TRAIT(owner, TRAIT_GODMODE))
		return
	var/previous = rejection_seconds
	rejection_seconds += seconds
	if(previous < GRAFT_REJECTION_DELAY && rejection_seconds >= GRAFT_REJECTION_DELAY && owner.stat == CONSCIOUS)
		to_chat(owner, span_warning("Вас знобит. В области пересаженного органа нарастает дискомфорт."))
	var/active_seconds = clamp(rejection_seconds - GRAFT_REJECTION_DELAY, 0, seconds)
	if(active_seconds)
		apply_field_organ_injury(max_damage * active_seconds / 600)

/obj/item/organ/internal/examine(mob/user)
	. = ..()
	if(!is_robotic() && !owner && dna?.species.has_organ[slot])
		. += span_notice("Группа крови донора: [donor_blood_group || dna.blood_type].")

/obj/item/organ/internal/serialize()
	var/list/data = ..()
	if(donor_blood_group)
		data["donor_blood_group"] = donor_blood_group
		data["rejection_seconds"] = rejection_seconds
	return data

/obj/item/organ/internal/deserialize(list/data)
	. = ..()
	donor_blood_group = data["donor_blood_group"]
	if(!donor_blood_group && islist(data["dna"]) && !is_robotic())
		donor_blood_group = dna?.blood_type
	rejection_seconds = max(0, data["rejection_seconds"] || 0)

/obj/item/organ/internal/proc/on_life()
	return

//abstract proc called by carbon/death()
/obj/item/organ/internal/proc/on_owner_death()
	return

/obj/item/organ/internal/proc/prepare_eat()
	if(is_robotic())
		return //no eating cybernetic implants!

	var/obj/item/reagent_containers/food/snacks/organ/S = new
	S.name = name
	S.ru_names = ru_names
	S.desc = desc
	S.icon = icon
	S.icon_state = icon_state
	S.origin_tech = origin_tech
	S.w_class = w_class
	return S

/obj/item/organ/internal/attempt_become_organ(obj/item/organ/external/parent, mob/living/carbon/human/target, special = ORGAN_MANIPULATION_DEFAULT, check_parents_zones = FALSE)
	if(parent_organ_zone != parent.limb_zone)
		if(!check_parents_zones || !(parent_organ_zone in parent.parent_zones))
			return FALSE

	insert(target, special)
	return TRUE

// Rendering!
/obj/item/organ/internal/proc/render()
	if(!augment_state || !augment_icon || !owner)
		return FALSE
	var/obj/item/organ/external/our_parent = owner.get_organ(parent_organ_zone)
	if(!our_parent) // I don't know how you pulled that off, let us be safe.
		return FALSE
	var/mutable_appearance/default_appearance = mutable_appearance(augment_icon, augment_state, layer = -INTORGAN_LAYER)
	return default_appearance

// An extra render used in certain situations.
/obj/item/organ/internal/proc/extra_render()
	if(!augment_state || !augment_icon || !owner || !do_extra_render)
		return FALSE
	var/obj/item/organ/external/our_parent = owner.get_organ(parent_organ_zone)
	if(!our_parent) // I don't know how you pulled that off, let us be safe.
		return FALSE

	var/mutable_appearance/default_appearance = mutable_appearance(augment_icon, augment_state, layer = -INTORGAN_LAYER)
	return default_appearance

/****************************************************
				INTERNAL ORGANS DEFINES
****************************************************/

// Brain is defined in brain_item.dm.

/obj/item/organ/internal/robotize(make_tough = FALSE)
	if(!is_robotic())
		if(slot == INTERNAL_ORGAN_HEART && (icon_exists('icons/obj/surgery.dmi', "[slot]-c-on")) && (icon_exists('icons/obj/surgery.dmi', "[slot]-c-off"))) //Give the robotic heart its robotic heart icons if they exist.
			var/obj/item/organ/internal/heart/H = src
			H.icon = icon('icons/obj/surgery.dmi')
			H.icon_base = "[slot]-c"
			H.dead_icon = "[slot]-c-off"
			H.update_icon()

		else if(icon_exists('icons/obj/surgery.dmi', "[slot]-c")) //Give the robotic organ its robotic organ icons if they exist.
			icon = icon('icons/obj/surgery.dmi')
			icon_state = "[slot]-c"

		name = "cybernetic [slot]"
	..() //Go apply all the organ flags/robotic statuses.

/obj/item/organ/internal/appendix
	name = "appendix"
	desc = "Придаток слепой кишки. Является рудиментарным органом, поэтому не несёт полезной функции для организма."
	icon_state = "appendix"
	parent_organ_zone = BODY_ZONE_PRECISE_GROIN
	slot = INTERNAL_ORGAN_APPENDIX
	var/inflamed = FALSE

/obj/item/organ/internal/appendix/get_ru_names()
	return alist(
		NOMINATIVE = "аппендикс",
		GENITIVE = "аппендикса",
		DATIVE = "аппендиксу",
		ACCUSATIVE = "аппендикс",
		INSTRUMENTAL = "аппендиксом",
		PREPOSITIONAL = "аппендиксе",
	)

/obj/item/organ/internal/appendix/remove(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	for(var/datum/disease/appendicitis/A in M.diseases)
		A.cure()
		inflamed = TRUE

	update_icon()
	. = ..()

/obj/item/organ/internal/appendix/insert(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	..()

	if(inflamed)
		var/datum/disease/appendicitis/D = new
		D.Contract(M)

/obj/item/organ/internal/appendix/prepare_eat()
	var/obj/S = ..()

	if(inflamed)
		S.reagents.add_reagent(/datum/reagent/questionmark, 5)

	return S

//shadowling tumor
/obj/item/organ/internal/shadowtumor
	name = "black tumor"
	desc = "Небольшой чёрный сгусток с тянущимися щупальцами красного цвета. При воздействии на него света он сморщивается и сворачивается."
	gender = FEMALE
	icon_state = "blacktumor"
	origin_tech = "biotech=5"
	w_class = WEIGHT_CLASS_TINY
	parent_organ_zone = BODY_ZONE_HEAD
	slot = INTERNAL_ORGAN_BRAIN_TUMOR
	max_integrity = 3

/obj/item/organ/internal/shadowtumor/get_ru_names()
	return alist(
		NOMINATIVE = "чёрная опухоль",
		GENITIVE = "чёрной опухоли",
		DATIVE = "чёрной опухоли",
		ACCUSATIVE = "чёрную опухоль",
		INSTRUMENTAL = "чёрной опухолью",
		PREPOSITIONAL = "чёрной опухоли",
	)

/obj/item/organ/internal/shadowtumor/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/organ/internal/shadowtumor/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/organ/internal/shadowtumor/process()
	if(isturf(loc))
		var/turf/T = loc
		var/light_count = T.get_lumcount()*10
		if(light_count > 4 && obj_integrity > 0) //Die in the light
			update_integrity(obj_integrity - 1)

		else if(light_count < 2 && obj_integrity < max_integrity) //Heal in the dark
			repair_damage(1)

		if(obj_integrity <= 0)
			visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] расслаивается и распадается на множество крошечных кусочков."))
			qdel(src)

//debug and adminbus....

/obj/item/organ/internal/honktumor
	name = "banana tumor"
	desc = "Небольшой жёлтый сгусток, по форме напоминающий... банан?"
	gender = FEMALE
	icon_state = "honktumor"
	origin_tech = "biotech=1"
	w_class = WEIGHT_CLASS_TINY
	parent_organ_zone = BODY_ZONE_HEAD
	slot = INTERNAL_ORGAN_BRAIN_TUMOR
	destroy_on_removal = TRUE
	var/organhonked = 0
	var/suffering_delay = 900
	var/datum/component/squeak

/obj/item/organ/internal/honktumor/get_ru_names()
	return alist(
		NOMINATIVE = "банановая опухоль",
		GENITIVE = "банановой опухоли",
		DATIVE = "банановой опухоли",
		ACCUSATIVE = "банановую опухоль",
		INSTRUMENTAL = "банановой опухолью",
		PREPOSITIONAL = "банановой опухоли",
	)

/obj/item/organ/internal/honktumor/insert(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	..()

	M.force_gene_block(GLOB.clumsyblock, TRUE)
	M.force_gene_block(GLOB.comicblock, TRUE)
	organhonked = world.time
	M.AddElement(/datum/element/waddling)
	squeak = M.AddComponent(/datum/component/squeak, list('sound/items/bikehorn.ogg'), 50, falloff_exponent = 20)

/obj/item/organ/internal/honktumor/remove(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	M.force_gene_block(GLOB.clumsyblock, FALSE)
	M.force_gene_block(GLOB.comicblock, FALSE)
	M.RemoveElement(/datum/element/waddling)
	QDEL_NULL(squeak)
	return ..()

/obj/item/organ/internal/honktumor/on_life()
	if(organhonked < world.time)
		organhonked = world.time + suffering_delay
		to_chat(owner, "<font color='red' size='7'>ХОНК</font>")
		owner.SetSleeping(0)
		owner.Stuttering(40 SECONDS)
		owner.Deaf(60 SECONDS)
		owner.Weaken(6 SECONDS)
		SEND_SOUND(owner, sound('sound/items/airhorn.ogg'))
		if(prob(30))
			owner.Stun(20 SECONDS)
			owner.Paralyse(8 SECONDS)
		else
			owner.Jitter(1000 SECONDS)

		if(ishuman(owner))
			var/mob/living/carbon/human/H = owner
			if(isobj(H.shoes))
				var/thingy = H.shoes
				if(H.drop_item_ground(H.shoes))
					GLOB.move_manager.move_away(thingy, H, 15, 2, timeout = 2 SECONDS)

/obj/item/organ/internal/honktumor/cursed
	unremovable = TRUE

/obj/item/organ/internal/honktumor/cursed/on_life() //No matter what you do, no matter who you are, no matter where you go, you're always going to be a fat, stuttering dimwit.
	..()

	owner.setBrainLoss(80)
	owner.set_nutrition(9000)
	owner.overeatduration = 9000

/obj/item/organ/internal/honkbladder
	name = "honk bladder"
	desc = "Наполненный воздухом мешок, который издаёт звуки, напоминающие велосипедный гудок."
	icon_state = "honktumor"//Not making a new icon
	origin_tech = "biotech=1"
	w_class = WEIGHT_CLASS_TINY
	parent_organ_zone = BODY_ZONE_PRECISE_GROIN
	slot = INTERNAL_ORGAN_HONK_BLADDER
	destroy_on_removal = TRUE
	var/datum/component/squeak

/obj/item/organ/internal/honkbladder/get_ru_names()
	return alist(
		NOMINATIVE = "гудящий пузырь",
		GENITIVE = "гудящего пузыря",
		DATIVE = "гудящему пузырю",
		ACCUSATIVE = "гудящий пузырь",
		INSTRUMENTAL = "гудящим пузырём",
		PREPOSITIONAL = "гудящем пузыре",
	)

/obj/item/organ/internal/honkbladder/insert(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	squeak = M.AddComponent(/datum/component/squeak, list('sound/effects/clownstep1.ogg','sound/effects/clownstep2.ogg'), 50, falloff_exponent = 20)

/obj/item/organ/internal/honkbladder/remove(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	. = ..()

	QDEL_NULL(squeak)

/obj/item/organ/internal/beard
	name = "beard organ"
	desc = "Пусть те, кто достоин, носят бороду Торбьёрнсдоттир."
	icon_state = "liver"
	origin_tech = "biotech=1"
	w_class = WEIGHT_CLASS_TINY
	parent_organ_zone = BODY_ZONE_HEAD
	slot = INTERNAL_ORGAN_HAIR

/obj/item/organ/internal/beard/get_ru_names()
	return alist(
		NOMINATIVE = "бородатый орган",
		GENITIVE = "бородатого органа",
		DATIVE = "бородатому органу",
		ACCUSATIVE = "бородатый орган",
		INSTRUMENTAL = "бородатым органом",
		PREPOSITIONAL = "бородатом органе",
	)

/obj/item/organ/internal/beard/on_life()

	if(!owner)
		return

	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		var/obj/item/organ/external/head/head_organ = H.get_organ(BODY_ZONE_HEAD)

		if(!(head_organ.h_style == "Very Long Hair" || head_organ.h_style == "Mohawk"))
			if(prob(10))
				head_organ.h_style = "Mohawk"
			else
				head_organ.h_style = "Very Long Hair"

			head_organ.hair_colour = "#D8C078"
			H.update_hair()

		if(!(head_organ.f_style == "Very Long Beard"))
			head_organ.f_style = "Very Long Beard"
			head_organ.facial_colour = "#D8C078"
			H.update_fhair()

/obj/item/organ/internal/handle_germs()
	..()
	if(!ishuman(owner))
		return

	var/germs_mod = owner.dna.species.germs_growth_mod * owner.physiology.germs_growth_mod

	if(germ_level >= INFECTION_LEVEL_TWO && prob(3 * germs_mod))
		// big message from every 1 damage is not good. If germs growth rate is big, it will spam the chat.
		internal_receive_damage(1, silent = prob(30 * germs_mod))

/mob/living/carbon/human/proc/check_infections()
	var/list/infections = list()

	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		if(organ.germ_level > 0)
			infections.Add(organ)

	return infections

/mob/living/carbon/human/proc/check_damaged_organs()
	var/list/damaged = list()

	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		if(organ.damage > 0)
			damaged.Add(organ)

	return damaged

#undef ORGAN_ROTT_FILTER
#undef ORGAN_ROTT_FILTER_PRIORITY
