/datum/species/nucleation
	name = SPECIES_NUCLEATION
	name_plural = "Nucleations"
	ru_genitive = "нуклеации"
	icobase = 'icons/mob/human_races/r_nucleation.dmi'
	blacklisted = TRUE
	blurb = "A sub-race of unfortunates who have been exposed to too much supermatter radiation. As a result, \
	supermatter crystal clusters have begun to grow across their bodies. Research to find a cure for this ailment \
	has been slow, and so this is a common fate for veteran engineers. The supermatter crystals produce oxygen, \
	negating the need for the individual to breathe. Their massive change in biology, however, renders most medicines \
	obselete. Ionizing radiation seems to cause resonance in some of their crystals, which seems to encourage regeneration \
	and produces a calming effect on the individual. Nucleations are highly stigmatized, and are treated much in the same \
	way as lepers were back on Earth."
	language = LANGUAGE_SOL_COMMON
	blood_color = BLOOD_COLOR_NUCLEATION
	burn_mod = 4 // holy shite, poor guys wont survive half a second cooking smores
	brute_mod = 2 // damn, double wham, double dam

	inherent_traits = list(
		TRAIT_NO_BLOOD,
		TRAIT_HAS_LIPS,
		TRAIT_NO_BREATH,
		TRAIT_NO_SCAN,
		TRAIT_NO_PAIN,
		TRAIT_NO_PAIN_HUD,
		TRAIT_NO_RADIATION_EFFECTS,
		TRAIT_VIRUSIMMUNE,
		TRAIT_NO_GERMS,
		TRAIT_IGNOREDAMAGESLOWDOWN,
		TRAIT_SUPERMATTER_IMMUNE,
		TRAIT_LIVERLESS_METABOLISM,
		TRAIT_RAD_HEAL,
	)
	bodyflags = HAS_BODY_MARKINGS
	dies_at_threshold = TRUE
	ignore_critical_condition = TRUE // Nucleations do not suffer from complex critical condition
	var/touched_supermatter = FALSE
	var/core_flickering = FALSE
	var/shattering = FALSE
	max_radiation = NUCLEATION_MAX_RADIATION

	speciesbox = /obj/item/storage/box/survival/species/nucleation

	//Default styles for created mobs.
	default_hair = "Nucleation Crystals"

	reagent_tag = ORGANIC
	has_organ = list(
		INTERNAL_ORGAN_HEART = /obj/item/organ/internal/heart,
		INTERNAL_ORGAN_BRAIN = /obj/item/organ/internal/brain/crystal,
		INTERNAL_ORGAN_EYES = /obj/item/organ/internal/eyes/luminescent_crystal, //Standard darksight of 2.
		INTERNAL_ORGAN_EARS = /obj/item/organ/internal/ears,
		INTERNAL_ORGAN_STRANGE_CRYSTAL = /obj/item/organ/internal/nucleation/strange_crystal,
		INTERNAL_ORGAN_RESONANT_CRYSTAL = /obj/item/organ/internal/nucleation/resonant_crystal,
	)

	meat_type = /obj/item/reagent_containers/food/snacks/meat/humanoid/nucleation

	age_sheet = list(
		SPECIES_AGE_MIN = 18,
		SPECIES_AGE_MAX = 230,
		JOB_MIN_AGE_HIGH_ED = 30,
		JOB_MIN_AGE_COMMAND = 30,
	)

	max_select_skills = list(
		/datum/skill/general/cooking = 1,
		/datum/skill/medical/surgery = 1,
		/datum/skill/medical/heal = 1,
		/datum/skill/medical/genetic = 0,
		/datum/skill/medical/virusology = 0,
	)
	bonus_skill_free_points = 2

/datum/species/nucleation/on_species_gain(mob/living/carbon/human/H)
	. = ..()
	H.light_color = COLOR_NUCLEATION_LIGHT
	H.set_light_range(NUCLEATION_LIGHT_RANGE)
	H.set_light_on(TRUE)
	H.AddElement(/datum/element/radiation_healing)

/datum/species/nucleation/on_species_loss(mob/living/carbon/human/H)
	. = ..()
	H.light_color = null
	H.set_light_on(FALSE) // turn off light after species loss
	H.RemoveElement(/datum/element/radiation_healing)

/datum/species/nucleation/handle_death(gibbed, mob/living/carbon/human/human)
	if(human.uses_crystal_trauma())
		core_flickering = FALSE
		human.set_light_on(FALSE)
		return
	if(human.health <= HEALTH_THRESHOLD_DEAD) // Needed to prevent brain gib on surgery debrain
		death_explosion(human)
		return

	human.adjustBruteLoss(15)
	human.do_jitter_animation(1000, 8)

/datum/species/nucleation/proc/death_explosion(mob/living/carbon/human/human)
	if(QDELETED(human))
		return
	var/turf/turf = get_turf(human)

	human.visible_message(span_warning("Тело [human] взрывается, оставляя после себя множество микроскопических кристаллов!"))
	explosion(turf, devastation_range = 0, heavy_impact_range = 0, light_impact_range = 3, flash_range = 6, cause = human) // Create a small explosion burst upon death

	qdel(human)

/mob/living/carbon/human/proc/uses_crystal_trauma()
	return isnucleation(src)

/// The two damage channels describe one local crack. Only the part of a fresh impact that crosses the shell reaches an organ.
/obj/item/organ/external/proc/take_crystal_impact(brute, burn, transferred)
	var/old_depth = brute_dam + burn_dam
	var/impact = brute + burn
	var/room = clamp(max_damage - old_depth, 0, impact)
	var/retained_brute = round(room * brute / impact, DAMAGE_PRECISION)
	brute_dam += retained_brute
	burn_dam += room - retained_brute
	update_wound_disability()
	if(transferred)
		return
	var/penetrating = max(0, impact - max(0, max_damage * 0.5 - old_depth))
	if(limb_zone == BODY_ZONE_HEAD && penetrating > 0)
		owner.adjustBrainLoss(penetrating, forced = TRUE)
	if(limb_zone == BODY_ZONE_CHEST)
		var/obj/item/organ/internal/core = owner.get_organ_slot(INTERNAL_ORGAN_STRANGE_CRYSTAL)
		if(penetrating > 0 && core && !core.is_dead())
			core.internal_receive_damage(penetrating, silent = TRUE)
		var/datum/species/nucleation/species = owner.dna.species
		species.update_core_light(owner)

/// Levels correspond to the six limb silhouettes already displayed on the health doll.
/obj/item/organ/external/proc/crystal_crack_level()
	if(is_robotic() || !max_damage)
		return 0
	var/depth = (brute_dam + burn_dam) / max_damage
	if(depth >= 1)
		return 5
	if(depth >= 0.75)
		return 4
	if(depth >= 0.5)
		return 3
	if(depth >= 0.25)
		return 2
	return depth > 0

/mob/living/carbon/human/proc/crystal_vital_integrity()
	var/obj/item/organ/internal/core = get_organ_slot(INTERNAL_ORGAN_STRANGE_CRYSTAL)
	if(!core || core.is_dead())
		return 0
	return clamp(min(1 - getBrainLoss() / 120, 1 - core.damage / core.max_damage), 0, 1)

/// Spend a single repair budget on local cracks, including cracks caused by a mixture of heat and impact.
/mob/living/carbon/human/proc/repair_crystal_cracks(amount)
	var/list/damaged = get_damaged_organs(TRUE, TRUE, AFFECT_ORGANIC_EXTERNAL_PARTS)
	var/icon_changed = FALSE
	while(amount > 0 && length(damaged))
		var/obj/item/organ/external/part = pick_n_take(damaged)
		var/brute = min(amount, part.brute_dam)
		var/burn = min(amount - brute, part.burn_dam)
		icon_changed |= part.heal_damage(brute, burn, updating_health = FALSE)
		amount -= brute + burn
	if(icon_changed)
		UpdateDamageIcon()

/datum/species/nucleation/handle_life(mob/living/carbon/human/human)
	if(!human.uses_crystal_trauma())
		return ..()
	update_core_light(human, pulse = TRUE)

/datum/species/nucleation/proc/update_core_light(mob/living/carbon/human/human, pulse = FALSE)
	if(human.stat == DEAD || shattering)
		return
	var/obj/item/organ/internal/core = human.get_organ_slot(INTERNAL_ORGAN_STRANGE_CRYSTAL)
	var/obj/item/organ/external/chest = human.get_organ(BODY_ZONE_CHEST)
	var/unstable = core && (core.damage >= core.max_damage * 0.5 || chest?.crystal_crack_level() >= 3)
	if(unstable && core_flickering && !pulse)
		return
	if(unstable && !core_flickering)
		human.visible_message(span_warning("Свечение в груди [human.declent_ru(GENITIVE)] начинает мерцать сквозь трещины."), span_userdanger("Свет в вашей груди мерцает. Грудной кристалл под угрозой!"))
	core_flickering = unstable
	human.set_light_on(!unstable || (pulse && !(human.life_tick % 2)))

/datum/species/nucleation/proc/shatter(mob/living/carbon/human/human)
	if(shattering || HAS_TRAIT(human, TRAIT_GODMODE))
		return
	if(human.stat != DEAD && !human.death())
		return
	shattering = TRUE
	// Let the damaging hit finish updating its limb before the explosion deletes the body.
	addtimer(CALLBACK(src, PROC_REF(death_explosion), human), 0)
