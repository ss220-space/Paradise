/datum/species
	/// Species name
	var/name
	/// Pluralized name (since "[name]s" is not always valid)
	var/name_plural
	/// the "a" or "an" in "a Vulpkanin" or "an Abductor", use with singular version
	var/a = "a"
	/// Russian name of the species in the genitive case.
	/// Appended to bodypart names, so a severed limb reads "левая нога человека" rather
	/// than a bare "левая нога".
	var/ru_genitive

	/// Normal icon set.
	var/icobase = 'icons/mob/human_races/r_human.dmi'
	/// Mutated icon set.
	var/deform = 'icons/mob/human_races/r_def_human.dmi'

	// Damage overlay and masks.
	var/damage_overlays = 'icons/mob/human_races/masks/dam_human.dmi'
	var/damage_mask = 'icons/mob/human_races/masks/dam_mask_human.dmi'
	var/blood_mask = 'icons/mob/human_races/masks/blood_human.dmi'

	/// Species blood's name
	var/blood_species
	var/can_be_pale = FALSE

	/// Icon for eyes.
	var/eyes = "eyes_s"
	/// A brief lore summary for use in the chargen screen.
	var/blurb = "A completely nondescript species."
	var/butt_sprite = "human"

	/// Lesser form, if any (ie. monkey for humans)
	var/datum/species/primitive_form = null
	/// Greater form, if any, ie. human for monkeys.
	var/datum/species/greater_form = null

	var/roundstart = TRUE
	var/id = null

	/// Name of tail image in species effects icon file.
	var/tail
	/// like tail but wings
	var/wing

	/// For empty hand harm-intent attack
	var/datum/unarmed_attack/unarmed
	var/unarmed_type = /datum/unarmed_attack
	/// Stops step noises
	var/silent_steps = 0

	var/cold_level_1 = 260 //! Cold damage level 1 below this point.
	var/cold_level_2 = 200 //! Cold damage level 2 below this point.
	var/cold_level_3 = 120 //! Cold damage level 3 below this point.

	var/heat_level_1 = 360 //! Heat damage level 1 above this point.
	var/heat_level_2 = 400 //! Heat damage level 2 above this point.
	var/heat_level_3 = 460 //! Heat damage level 3 above this point; used for body temperature

	var/bodytemp_normal = BODYTEMP_NORMAL //!non-IS_SYNTHETIC species will try to stabilize at this temperature. (also affects temperature processing)
	var/reagent_tag //Used for metabolizing reagents.

	var/digestion_ratio = 1 //!How quickly the species digests/absorbs reagents.
	var/taste_sensitivity = TASTE_SENSITIVITY_NORMAL //!the most widely used factor; humans use a different one

	var/hunger_type = "default" //! Used to pick nutrition bar icon for HUD

	var/hazard_high_pressure = HAZARD_HIGH_PRESSURE //! Dangerously high pressure.
	var/warning_high_pressure = WARNING_HIGH_PRESSURE //! High pressure warning.
	var/warning_low_pressure = WARNING_LOW_PRESSURE //! Low pressure warning.
	var/hazard_low_pressure = HAZARD_LOW_PRESSURE //! Dangerously low pressure.

	// DO NOT CHANGE THESE VARS OUTSIDE OF OVERRIDING BY OTHER SPECIES, USE PHYSIOLOGY DATUM, OR I WILL FIND YOU .\_/.
	// [/code/mob/living/carbon/human/physiology.dm]

	/// Flat modifier on all damage taken from any source.
	/// IE: 10 = 10% less damage taken.
	var/damage_resistance = 0
	/// Physical damage reduction/amplification
	var/brute_mod = 1
	/// Burn damage reduction/amplification
	var/burn_mod = 1
	/// Toxin damage reduction/amplification
	var/tox_mod = 1
	/// Oxy damage reduction/amplification
	var/oxy_mod = 1
	/// Clone damage reduction/amplification
	var/clone_mod = 1
	/// Brain damage reduction/amplification
	var/brain_mod = 1
	/// Stamina damage reduction/amplification
	var/stamina_mod = 1
	/// If a species is more/less impacated by incapacitated effects (stun/weaken/knockdown/paralysis/sleeping)
	var/stun_mod = 1
	/// Hunder drain reduction/amplification
	var/hunger_drain_mod = 1
	/// Lowest possible punch damage
	var/punchdamagelow = 0
	/// Highest possible punch damage
	var/punchdamagehigh = 9
	/// Damage at which punches from this race will stun
	var/punchstunthreshold = 9
	/// Damage for punching objects
	var/obj_damage = 0
	/// Fractures chance reduction/amplification
	var/bonefragility = 1
	/// Damage multiplier for being in a hot environment
	var/heatmod = 1
	/// Damage multiplier for being in a cold environment
	var/coldmod = 1
	/// Base electrocution coefficient
	var/siemens_coeff = 1
	/// How quickly germs are growing
	var/germs_growth_mod = 1
	///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

	/// Maximum health of this species
	var/total_health = 100
	/// Maximum stamina of this species, MUST be lower than MAX_STAMINA_LOSS
	var/total_stamina = BASE_MAX_STAMINA
	/// Species default genes
	var/list/default_genes
	/// Species movement speed. Positive numbers make it move slower, negative numbers make it move faster
	var/speed_mod = 0

	var/has_fine_manipulation = 1 // Can use small items.
	var/fingers_count = 10

	///Sounds to override barefeet walking
	var/list/special_step_sounds

	var/list/allowed_consumed_mobs = list() //If a species can consume mobs, put the type of mobs it can consume here.

	/// Generic traits tied to having the species.
	var/list/inherent_traits

	/// Bitflags of all the disabilities blacklisted for this species in character creation screen
	var/blacklisted_disabilities = DISABILITY_FLAG_WINGDINGS

	var/clothing_flags = 0 //! Underwear and socks.
	var/exotic_blood
	var/skinned_type
	var/list/no_equip = list()	//! slots the race can't equip stuff to
	var/nojumpsuit = 0	//! this is sorta... weird. it basically lets you equip stuff that usually needs jumpsuits without one, like belts and pockets and ids
	var/can_craft = TRUE //! Can this mob using crafting or not?

	var/bodyflags = 0

	var/blood_color = BLOOD_COLOR_RED
	var/flesh_color = "#d1aa2e" //Gold.
	var/single_gib_type = /obj/effect/decal/cleanable/blood/gibs
	var/remains_type = /obj/effect/decal/remains/human //What sort of remains is left behind when the species dusts
	var/base_color	  //Used when setting species.
	var/list/inherent_factions

	//Used in icon caching.
	var/race_key = 0
	/// TRUE on the shared prototype in `GLOB.species_prototypes`, which organ DNA of every creature of this species holds; such an instance refuses variable edits and deletion
	var/shared_prototype = FALSE
	var/icon/icon_template

	/// Indicates that this species belongs to lesser human forms.
	var/is_monkeybasic = FALSE
	var/show_ssd = 1
	var/forced_heartattack = FALSE //Some species have blood, but we still want them to have heart attacks
	var/dies_at_threshold = FALSE // Do they die or get knocked out at specific thresholds, or do they go through complex crit?
	var/can_revive_by_healing				// Determines whether or not this species can be revived by simply healing them
	var/has_gender = TRUE
	var/blacklisted = FALSE
	var/dangerous_existence = FALSE
	var/ignore_critical_condition = FALSE // If true, this species will not be affected by complex critical condition

	/// Death vars. See [/proc/genderize_decode] for more info.
	var/death_message = "цепене%(ет,ют)% и расслабля%(ет,ют)%ся, %(его,её,его,их)% взгляд становится пустым и безжизненным..."
	var/list/suicide_messages = list(
		"пытается откусить себе язык!",
		"выдавливает свои глазницы большими пальцами!",
		"сворачивает себе шею!",
		"задерживает дыхание!")

	// Language/culture vars.
	var/default_language = LANGUAGE_GALACTIC_COMMON //! Default language is used when 'say' is used without modifiers.
	var/language = LANGUAGE_GALACTIC_COMMON //! Default racial language, if any.
	var/secondary_langs = list() //! The keys of secondary languages that are available to this species.
	var/list/speech_sounds //! A list of sounds to potentially play when speaking.
	var/list/speech_chance //! The likelihood of a speech sound playing.
	var/scream_verb = "крич%(ит,ат)%" //! Special symbols used to apply correct gender. See [/proc/genderize_decode] for more info.
	var/female_giggle_sound = list('sound/voice/giggle_female_1.ogg','sound/voice/giggle_female_2.ogg','sound/voice/giggle_female_3.ogg')
	var/male_giggle_sound = list('sound/voice/giggle_male_1.ogg','sound/voice/giggle_male_2.ogg')
	var/male_scream_sound = list('sound/goonstation/voice/male_scream.ogg')
	var/female_scream_sound = list('sound/goonstation/voice/female_scream.ogg')
	var/female_laugh_sound = list('sound/voice/laugh_female_1.ogg','sound/voice/laugh_female_2.ogg','sound/voice/laugh_female_3.ogg')
	var/male_laugh_sound = list('sound/voice/laugh_male_1.ogg','sound/voice/laugh_male_2.ogg','sound/voice/laugh_male_3.ogg')
	var/list/death_sounds = list('sound/goonstation/voice/deathgasp_1.ogg', 'sound/goonstation/voice/deathgasp_2.ogg')
	var/list/male_dying_gasp_sounds = list('sound/goonstation/voice/male_dying_gasp_1.ogg', 'sound/goonstation/voice/male_dying_gasp_2.ogg', 'sound/goonstation/voice/male_dying_gasp_3.ogg', 'sound/goonstation/voice/male_dying_gasp_4.ogg', 'sound/goonstation/voice/male_dying_gasp_5.ogg', 'sound/voice/gasp_male1.ogg','sound/voice/gasp_male2.ogg','sound/voice/gasp_male3.ogg','sound/voice/gasp_male4.ogg','sound/voice/gasp_male5.ogg','sound/voice/gasp_male6.ogg','sound/voice/gasp_male7.ogg')
	var/list/female_dying_gasp_sounds = list('sound/goonstation/voice/female_dying_gasp_1.ogg', 'sound/goonstation/voice/female_dying_gasp_2.ogg', 'sound/goonstation/voice/female_dying_gasp_3.ogg', 'sound/goonstation/voice/female_dying_gasp_4.ogg', 'sound/goonstation/voice/female_dying_gasp_5.ogg', 'sound/voice/gasp_female1.ogg','sound/voice/gasp_female2.ogg','sound/voice/gasp_female3.ogg','sound/voice/gasp_female4.ogg','sound/voice/gasp_female5.ogg','sound/voice/gasp_female6.ogg','sound/voice/gasp_female7.ogg')
	var/gasp_sound = list('sound/goonstation/voice/gasp.ogg')
	var/male_cough_sounds = list('sound/effects/mob_effects/m_cougha.ogg','sound/effects/mob_effects/m_coughb.ogg', 'sound/effects/mob_effects/m_coughc.ogg')
	var/female_cough_sounds = list('sound/effects/mob_effects/f_cougha.ogg','sound/effects/mob_effects/f_coughb.ogg')
	var/male_sneeze_sound = list('sound/effects/mob_effects/sneeze.ogg')
	var/female_sneeze_sound = list('sound/effects/mob_effects/f_sneeze.ogg')
	var/female_cry_sound = list('sound/voice/cry_female_1.ogg','sound/voice/cry_female_2.ogg','sound/voice/cry_female_3.ogg')
	var/male_cry_sound = list('sound/voice/cry_male_1.ogg','sound/voice/cry_male_2.ogg')
	var/female_grumble_sound = list()
	var/male_grumble_sound = list()
	var/female_moan_sound = list('sound/voice/moan_female_1.ogg','sound/voice/moan_female_2.ogg','sound/voice/moan_female_3.ogg')
	var/male_moan_sound = list('sound/voice/moan_male_1.ogg','sound/voice/moan_male_2.ogg','sound/voice/moan_male_3.ogg')
	var/female_sigh_sound = list('sound/voice/sigh_female.ogg')
	var/male_sigh_sound = list('sound/voice/sigh_male.ogg')
	var/female_choke_sound = list('sound/voice/gasp_female1.ogg','sound/voice/gasp_female2.ogg','sound/voice/gasp_female3.ogg','sound/voice/gasp_female4.ogg','sound/voice/gasp_female5.ogg','sound/voice/gasp_female6.ogg','sound/voice/gasp_female7.ogg')
	var/male_choke_sound = list('sound/voice/gasp_male1.ogg','sound/voice/gasp_male2.ogg','sound/voice/gasp_male3.ogg','sound/voice/gasp_male4.ogg','sound/voice/gasp_male5.ogg','sound/voice/gasp_male6.ogg','sound/voice/gasp_male7.ogg')
	var/female_snore_sound = list('sound/voice/snore_1.ogg', 'sound/voice/snore_2.ogg','sound/voice/snore_3.ogg', 'sound/voice/snore_4.ogg','sound/voice/snore_5.ogg', 'sound/voice/snore_6.ogg','sound/voice/snore_7.ogg')
	var/male_snore_sound = list('sound/voice/snore_1.ogg', 'sound/voice/snore_2.ogg','sound/voice/snore_3.ogg', 'sound/voice/snore_4.ogg','sound/voice/snore_5.ogg', 'sound/voice/snore_6.ogg','sound/voice/snore_7.ogg')
	var/whistle_sound = list('sound/voice/whistle.ogg')

	//Default hair/headacc style vars.
	var/default_hair //!Default hair style for newly created humans unless otherwise set.
	var/default_hair_colour
	var/default_fhair //!Default facial hair style for newly created humans unless otherwise set.
	var/default_fhair_colour
	var/default_headacc //!Default head accessory style for newly created humans unless otherwise set.
	var/default_headacc_colour
	/// Name of default body accessory if any.
	var/default_bodyacc
	/// Defining lists of icon skin tones for species that have them.
	var/alist/icon_skin_tones = alist()

	/// Determines internal organs that the species spawns with and which required-organ checks are conducted.
	var/list/has_organ = list(
		INTERNAL_ORGAN_HEART = /obj/item/organ/internal/heart,
		INTERNAL_ORGAN_LUNGS = /obj/item/organ/internal/lungs,
		INTERNAL_ORGAN_LIVER = /obj/item/organ/internal/liver,
		INTERNAL_ORGAN_KIDNEYS = /obj/item/organ/internal/kidneys,
		INTERNAL_ORGAN_BRAIN = /obj/item/organ/internal/brain,
		INTERNAL_ORGAN_APPENDIX = /obj/item/organ/internal/appendix,
		INTERNAL_ORGAN_EYES = /obj/item/organ/internal/eyes,
		INTERNAL_ORGAN_EARS = /obj/item/organ/internal/ears,
	)

	var/meat_type = /obj/item/reagent_containers/food/snacks/meat/humanoid

	var/list/has_limbs = list(
		BODY_ZONE_CHEST = list("path" = /obj/item/organ/external/chest),
		BODY_ZONE_PRECISE_GROIN = list("path" = /obj/item/organ/external/groin),
		BODY_ZONE_HEAD = list("path" = /obj/item/organ/external/head),
		BODY_ZONE_L_ARM = list("path" = /obj/item/organ/external/arm),
		BODY_ZONE_R_ARM = list("path" = /obj/item/organ/external/arm/right),
		BODY_ZONE_L_LEG = list("path" = /obj/item/organ/external/leg),
		BODY_ZONE_R_LEG = list("path" = /obj/item/organ/external/leg/right),
		BODY_ZONE_PRECISE_L_HAND = list("path" = /obj/item/organ/external/hand),
		BODY_ZONE_PRECISE_R_HAND = list("path" = /obj/item/organ/external/hand/right),
		BODY_ZONE_PRECISE_L_FOOT = list("path" = /obj/item/organ/external/foot),
		BODY_ZONE_PRECISE_R_FOOT = list("path" = /obj/item/organ/external/foot/right),
	)

	// Species specific boxes
	var/speciesbox
	/// Whether the presence of a body accessory on this species is optional or not.
	var/optional_body_accessory = TRUE

	/// Flat bonus to various tool handling
	/// Value of 0.1 adds 10% time delay to all performed actions in tool's category, -0.1 vice versa
	/// READ ONLY!
	var/toolspeedmod = 0
	/// Same as above, used for surgery modifiers
	var/surgeryspeedmod = 0

	var/toxic_food = TOXIC
	var/disliked_food = GROSS
	var/liked_food = FRIED | JUNKFOOD | SUGAR
	/// Here are going material types. If material type in your diet, and item has eatable component - you will eat it.
	var/special_diet = NONE

	var/list/autohiss_basic_map = null
	var/list/autohiss_extra_map = null
	var/list/autohiss_exempt = null

	/// Contains info for all age related preferences.
	var/list/age_sheet

	/// List of all possible blood overlays for current race blood_mask. Init automaticly, don't force any value
	var/static/list/blood_overlays

	var/max_radiation = CARBON_MAX_RADIATION //! Maximum radiation species can hold

	/// How many free skill points can be select for specific skill
	var/list/max_select_skills = list(
		/datum/skill/general/carrying = 2,
		/datum/skill/general/mech_drive = 2,
		/datum/skill/general/mod_use = 2,
		/datum/skill/general/cooking = 2,
		/datum/skill/service/drink_mixing = 2,
		/datum/skill/service/botany = 2,
		/datum/skill/service/cleaning = 2,
		/datum/skill/combat/accuracy = 2,
		/datum/skill/combat/guns = 2,
		/datum/skill/combat/melee = 2,
		/datum/skill/combat/fists = 2,
		/datum/skill/engineering/building = 2,
		/datum/skill/engineering/construction = 2,
		/datum/skill/engineering/electrician = 2,
		/datum/skill/engineering/atmos = 2,
		/datum/skill/medical/surgery = 2,
		/datum/skill/medical/heal = 2,
		/datum/skill/medical/chemistry = 2,
		/datum/skill/medical/genetic = 2,
		/datum/skill/medical/virusology = 2,
		/datum/skill/research/research = 2,
		/datum/skill/research/protolathe = 2,
		/datum/skill/research/robotics = 2,
		/datum/skill/research/xenobiology = 2,
	)
	var/bonus_skill_free_points = 0

	/**
	 * Was on_species_gain ever actually called?
	 * Species code is really odd...
	 **/
	var/properly_gained = FALSE

/datum/species/New()
	unarmed = new unarmed_type()

/datum/species/vv_edit_var(var_name, var_value)
	if(shared_prototype)
		if(usr)
			to_chat(usr, span_warning("Это общий прототип вида: его разделяют органы всех существ этого вида и настройки персонажей. Редактируйте вид самого существа."))
		return FALSE
	return ..()

/datum/species/can_vv_delete()
	if(shared_prototype)
		return FALSE
	return ..()

/datum/species/proc/get_random_name(gender)
	var/datum/language/species_language = GLOB.all_languages[language]
	return species_language.get_random_name(gender)

/datum/species/proc/is_allowed_hair_style(mob/living/carbon/human/human, datum/robolimb/robohead, datum/sprite_accessory/style)
	return TRUE

/**
 * Returns the species name in the genitive case, ready to be appended to a bodypart name.
 *
 * The result is already spaced, so it can be passed straight into
 * [/atom/proc/set_ru_names_suffix].
 *
 * Returns:
 * * `string` - " человека", or null if the species shouldn't be named in bodypart names.
 */
/datum/species/proc/get_bodypart_name_suffix()
	if(!ru_genitive)
		return null
	return " [ru_genitive]"

/proc/get_age_limits(datum/species/species, list/tags)
	if(!islist(tags))
		tags = list(tags)

	var/list/result = list()
	for(var/tag in tags)
		if(species)
			result[tag] = LAZYACCESS(species.age_sheet, tag)

		if(!isnum(result[tag]))
			result[tag] = AGE_SHEET[tag]

	return length(result) > 1 ? result : result[tags[1]]

/proc/get_rand_age(datum/species/species)
	var/age_limits = get_age_limits(species, list(JOB_MIN_AGE_COMMAND, SPECIES_AGE_MAX))
	return rand(age_limits[JOB_MIN_AGE_COMMAND], age_limits[SPECIES_AGE_MAX])

/**
 * Handles creation of mob organs.
 *
 * Arguments:
 * * target - The human to create organs inside of
 * * bodyparts_to_omit - Any bodyparts in this list (and organs within them) should not be added.
 * * additional_organs - List of organ paths, used to generate additional organs.
 */
/datum/species/proc/create_organs(mob/living/carbon/human/target, list/bodyparts_to_omit, list/additional_organs)
	QDEL_LIST(target.internal_organs)
	QDEL_LIST(target.bodyparts)

	LAZYREINITLIST(target.bodyparts)
	LAZYREINITLIST(target.bodyparts_by_name)
	LAZYREINITLIST(target.internal_organs)
	LAZYREINITLIST(target.internal_organs_slot)

	for(var/limb_zone in has_limbs)
		if(limb_zone in bodyparts_to_omit)
			target.bodyparts_by_name[limb_zone] = null  // Null it out, but leave the name here so it's still "there"
			continue

		var/list/organ_data = has_limbs[limb_zone]
		var/limb_path = organ_data["path"]
		var/obj/item/organ/new_organ = new limb_path(target)
		organ_data["descriptor"] = new_organ.name

	for(var/organ_slot in has_organ)
		var/obj/item/organ/internal/organ_path = has_organ[organ_slot]
		if((initial(organ_path.parent_organ_zone) in bodyparts_to_omit) || (organ_slot in bodyparts_to_omit))
			target.internal_organs_slot[organ_slot] = null
			continue

		// heads up for any brave future coders:
		// it's essential that a species' internal organs are intialized with the mob, instead of just creating them and calling insert() separately.
		// not doing so (as of now) causes weird issues for some organs like posibrains, which need a mob on init or they'll qdel themselves.
		// for the record: this caused every single IPC's brain to be deleted randomly throughout a round, killing them instantly.

		new organ_path(target)

	for(var/obj/item/organ/internal/organ_path as anything in additional_organs)
		var/organ_slot = initial(organ_path.slot)
		if((initial(organ_path.parent_organ_zone) in bodyparts_to_omit) || (organ_slot in bodyparts_to_omit))
			target.internal_organs_slot[organ_slot] = null
			continue

		new organ_path(target)

	// and now we need to recheck our limbs conditions
	target.recalculate_limbs_status()
	// also we need to recheck for no scan trait, if the brain was changed
	target.on_no_scan()

/datum/species/proc/on_species_gain(mob/living/carbon/human/target) //Handles anything not already covered by basic species assignment.
	SHOULD_CALL_PARENT(TRUE)

	if(speed_mod)
		target.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/species_speedmod, multiplicative_slowdown = speed_mod)

	if(toolspeedmod)
		target.add_or_update_variable_actionspeed_modifier(/datum/actionspeed_modifier/species_tool_mod, multiplicative_slowdown = toolspeedmod)

	if(surgeryspeedmod)
		target.add_or_update_variable_actionspeed_modifier(/datum/actionspeed_modifier/species_surgery_mod, multiplicative_slowdown = surgeryspeedmod)

	if(length(inherent_traits))
		target.add_traits(inherent_traits, SPECIES_TRAIT)

	if(inherent_factions)
		for(var/i in inherent_factions)
			target.faction += i //Using +=/-= for this in case you also gain the faction from a different source.

	for(var/obj/item/item as anything in target.get_equipped_items())
		if(QDELETED(item) || item.loc != target)	// was deleted or dropped already
			continue

		var/item_slot = target.get_slot_by_item(item)
		if(item_slot in no_equip)
			target.drop_item_ground(item, force = TRUE)
			continue

		if(isclothing(item) && !target.is_general_slot(item_slot))
			var/obj/item/clothing/cloth_item = item
			// faction based cloth
			if(cloth_item.faction_restricted && faction_check(cloth_item.faction_restricted, target.faction))
				target.drop_item_ground(cloth_item, force = TRUE)
				continue

			// species restricted cloth
			var/list/rectricted = cloth_item.species_restricted
			if(!rectricted)
				continue

			var/wearable = ("exclude" in rectricted) ? !(name in rectricted) : (name in rectricted)

			if(wearable && ("lesser form" in rectricted) && is_monkeybasic)
				wearable = FALSE

			if(!wearable)
				target.drop_item_ground(cloth_item, force = TRUE)

	if(!target.w_uniform)
		target.drop_item_ground(target.r_store, force = TRUE)
		target.drop_item_ground(target.l_store, force = TRUE)
		target.drop_item_ground(target.wear_id, force = TRUE)
		target.drop_item_ground(target.belt, force = TRUE)
		target.drop_item_ground(target.wear_pda, force = TRUE)

	if(!target.wear_suit)
		target.drop_item_ground(target.s_store, force = TRUE)

	target.hud_used?.update_locked_slots()
	gain_muscles(target, STRENGTH_LEVEL_DEFAULT, STRENGTH_LEVEL_MAXDEFAULT, TRUE)
	target.update_body(TRUE)

	properly_gained = TRUE

/datum/species/proc/gain_muscles(mob/living/carbon/human/target, default, max_level, can_become_stronger = TRUE)
	target.AddComponent(/datum/component/muscles, max_level, default, can_become_stronger)

/datum/species/proc/on_species_loss(mob/living/carbon/human/human)
	SHOULD_CALL_PARENT(TRUE)

	if(speed_mod)
		human.remove_movespeed_modifier(/datum/movespeed_modifier/species_speedmod)

	if(toolspeedmod)
		human.remove_actionspeed_modifier(/datum/actionspeed_modifier/species_tool_mod)

	if(surgeryspeedmod)
		human.remove_actionspeed_modifier(/datum/actionspeed_modifier/species_surgery_mod)

	if(length(inherent_traits))
		human.remove_traits(inherent_traits, SPECIES_TRAIT)

	human.meatleft = initial(human.meatleft)

	human.hud_used?.update_locked_slots()

	if(inherent_factions)
		for(var/i in inherent_factions)
			human.faction -= i

	qdel(human?.GetComponent(/datum/component/muscles))

/datum/species/proc/updatespeciescolor(mob/living/carbon/human/H) //Handles changing icobase for species that have multiple skin colors.
	return

/**
 * Do species-specific reagent handling here
 * Return 1 if it should do normal processing too
 * Return the parent value if processing does not explicitly stop
 * Return 0 if it shouldn't deplete and do its normal effect
 * Other return values will cause weird badness
 */
/datum/species/proc/handle_reagents(mob/living/carbon/human/H, datum/reagent/R)
	return TRUE

// For special snowflake species effects
// (Slime People changing color based on the reagents they consume)
/datum/species/proc/handle_life(mob/living/carbon/human/H)
	var/regenerate = TRUE
	if(HAS_TRAIT(H, TRAIT_NO_BREATH) && H.health <= HEALTH_THRESHOLD_CRIT)
		regenerate = FALSE
		H.adjustBruteLoss(1)

	if(regenerate && (H.blood_volume > BLOOD_VOLUME_REGENERATION) && HAS_TRAIT(H, TRAIT_HAS_REGENERATION) && (H.getBruteLoss() || H.getFireLoss()))
		H.heal_overall_damage(0.1, 0.1)

/**
 * Handles DNA mutations, as that doesn't work at init.
 */
/datum/species/proc/handle_dna(mob/living/carbon/human/H, remove)
	return

/datum/species/proc/handle_death(gibbed, mob/living/carbon/human/H) //Handles any species-specific death events (such as dionaea nymph spawns).
	return

/datum/species/proc/spec_stun(mob/living/carbon/human/user, duration)
	. = duration
	if(!user.frozen) //admin freeze has no breaks
		. = duration * stun_mod * user.physiology.stun_mod

/datum/species/proc/spec_electrocute_act(mob/living/carbon/human/affected, shock_damage, atom/source, siemens_coeff, flags, jitter_time, stutter_time, stun_duration)
	return

/datum/species/proc/help(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	if(attacker_style && attacker_style.help_act(user, target) == TRUE)//adminfu only...
		return TRUE
	if(target.health >= HEALTH_THRESHOLD_CRIT && !HAS_TRAIT(target, TRAIT_FAKEDEATH) || user == target)
		target.help_shake_act(user)
		return TRUE
	else
		user.do_cpr(target)

/datum/species/proc/grab(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	var/message = span_warning("[target.declent_ru(NOMINATIVE)] блокиру[PLUR_ET_YUT(target)] попытку захвата [user.declent_ru(GENITIVE)]!")
	if(target.check_martial_art_defense(target, user, null, message))
		return FALSE

	var/datum/antagonist/vampire/vampire = user.mind?.has_antag_datum(/datum/antagonist/vampire)
	if(vampire?.get_ability(/datum/vampire_passive/upgraded_grab) && vampire.grab_act(user, target))
		return TRUE

	if(attacker_style && attacker_style.grab_act(user, target) == TRUE)
		return TRUE
	else
		target.grabbedby(user)
		return TRUE

/datum/species/proc/try_self_supress_bleeding(mob/living/carbon/human/user)
	if(HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return

	if(user.get_active_hand())
		user.balloon_alert(user, "рука занята!")
		return FALSE

	var/obj/item/organ/external/hand/hand = user.get_organ(user.hand == ACTIVE_HAND_LEFT ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
	if(!hand || !hand.is_usable())
		user.balloon_alert(user, "рука не работает!")
		return FALSE

	var/obj/item/organ/external/target_limb = user.get_organ(user.zone_selected)
	if(target_limb.bleeding_amount <= 0)
		user.balloon_alert(user, "кровотечения нет!")
		return

	user.balloon_alert_to_viewers("зажима[PLUR_ET_YUT(user)] рану на [target_limb.declent_ru_base(PREPOSITIONAL)]", "зажатие раны на [target_limb.declent_ru_base(PREPOSITIONAL)]");

	if(user.hand == ACTIVE_HAND_LEFT)
		user.left_hand_bleed_suppress_lib = target_limb
	else
		user.right_hand_bleed_suppress_lib = target_limb

	user.update_hands_HUD()


/datum/species/proc/harm(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	if(HAS_TRAIT(user, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
		to_chat(user, span_warning("Вы не хотите навредить [target.declent_ru(DATIVE)]!"))
		return FALSE


	// Mindflayer harvest code
	var/datum/antagonist/mindflayer/flayer = user?.mind?.has_antag_datum(/datum/antagonist/mindflayer)
	if(flayer && !flayer.harvesting && target != user && !user.get_active_hand())
		var/obj/item/organ/internal/brain/victims_brain = target.get_int_organ(/obj/item/organ/internal/brain)
		if(victims_brain && user.zone_selected == victims_brain.parent_organ_zone)
			if(!flayer.check_valid_harvest(target))
				return TRUE

			flayer.handle_harvest(target)
			add_attack_logs(user, target, "flayerdrain")
			return TRUE

	//Vampire code
	var/datum/antagonist/vampire/vamp = user?.mind?.has_antag_datum(/datum/antagonist/vampire)
	if(vamp && !vamp.draining && user.zone_selected == BODY_ZONE_HEAD && target != user)
		var/datum/antagonist/vampire/is_victim_vampire = target.mind?.has_antag_datum(/datum/antagonist/vampire)
		if(!is_victim_vampire && (HAS_TRAIT(target, TRAIT_NO_BLOOD) || HAS_TRAIT(target, TRAIT_EXOTIC_BLOOD) || !target.blood_volume))
			to_chat(user, span_warning("Отсутствует кровь!"))
			return

		if(HAS_TRAIT(target, TRAIT_SKELETON))
			to_chat(user, span_warning("В скелете нет ни капли крови!"))
			return

		//we're good to suck the blood, blaah
		if(is_victim_vampire)
			to_chat(user, span_warning("Вы чувствуете, что [target.declent_ru(NOMINATIVE)] — ваш сородич."))

		if(target.mind && (target.mind.has_antag_datum(/datum/antagonist/mindslave/thrall)))
			to_chat(user, span_warning("Вы чувствуете на [target.declent_ru(PREPOSITIONAL)] метку другого вампира и понимаете, что это тралл."))

		vamp.handle_bloodsucking(target)
		add_attack_logs(user, target, "vampirebit")
		return

	var/message = span_warning("[target.declent_ru(NOMINATIVE)] блокиру[PLUR_ET_YUT(target)] атаку [user.declent_ru(GENITIVE)]!")
	if(target.check_martial_art_defense(target, user, null, message))
		return FALSE

	if(SEND_SIGNAL(target, COMSIG_HUMAN_ATTACKED, user) & COMPONENT_CANCEL_ATTACK_CHAIN)
		return FALSE

	if(attacker_style && attacker_style.harm_act(user, target) == TRUE)
		return TRUE
	else
		var/datum/unarmed_attack/attack = user.get_unarmed_attack()
		var/attack_species = pick(attack.attack_verb)

		//вносим проверку что это не диона, ведь у дионы свои атаки
		//вносим проверку на тип атаки, иначе рвущие атаки будут рвать кулаками, а дионы хлестать кулаками.
		switch(user.dna.species.unarmed_type)
			if(/datum/unarmed_attack/diona) attack_species += ""
			if(/datum/unarmed_attack/claws) attack_species += "[GEND_A_O_I(user)] когтями"
			if(/datum/unarmed_attack) attack_species += "[GEND_A_O_I(user)] кулаком"

		user.do_attack_animation(target, attack.animation_type)
		if(attack.harmless)
			playsound(target.loc, attack.attack_sound, 25, TRUE, -1)
			target.visible_message(span_danger("[user.declent_ru(NOMINATIVE)] [attack_species] [target.declent_ru(ACCUSATIVE)]!"))
			return FALSE
		add_attack_logs(user, target, "Melee attacked with fists")

		if(!iscarbon(user))
			target.LAssailant = null
		else
			target.LAssailant = WEAKREF(user)

		target.lastattacker = user.real_name
		target.lastattackerckey = user.ckey

		var/damage_type = BRUTE
		var/damage = rand((user.dna.species.punchdamagelow + user.physiology.punch_damage_low) * user.physiology.punch_damage_low_mod, (user.dna.species.punchdamagehigh + user.physiology.punch_damage_high) * user.physiology.punch_damage_high_mod)
		CALCULATE_SKILL_MOD(user, FISTS_DAMAGE_MOD, skill_mod)
		damage *= skill_mod

		var/delta = 0
		var/list/deltas = list()
		SEND_SIGNAL(user, COMSIG_GET_MELEE_DAMAGE_DELTAS, deltas, null)
		for(var/addition in deltas)
			delta += addition
		damage += delta

		damage += attack.damage
		if(!damage)
			playsound(target.loc, attack.miss_sound, 25, TRUE, -1)
			target.visible_message(span_danger("[user.declent_ru(NOMINATIVE)] [attack_species] [target.declent_ru(ACCUSATIVE)], но промахива[PLUR_ET_YUT(user)]ся!"))
			return FALSE

		var/obj/item/organ/external/affecting = target.get_organ(ran_zone(user.zone_selected))
		var/armor_block = target.run_armor_check(affecting, MELEE)

		// Contract diseases

		//user beats target, check target's defense in selected zone
		for(var/datum/disease/virus/V in user.diseases)
			var/is_infected = FALSE
			if(attack.is_bite && (V.spread_flags & BITES))
				is_infected = V.Contract(target, act_type = BITES|CONTACT, need_protection_check = TRUE, zone = affecting)
			if(!is_infected && (V.spread_flags & CONTACT))
				V.Contract(target, act_type = CONTACT, need_protection_check = TRUE, zone = affecting)

		//check user's defense in attacking zone (hands or mouth)
		for(var/datum/disease/virus/V in target.diseases)
			var/is_infected = FALSE
			if(attack.is_bite && (V.spread_flags & ~NON_CONTAGIOUS))
				//infected blood contacts with mouth, ignore protection & spread_flags
				is_infected = V.Contract(user, need_protection_check = FALSE)
			if(!is_infected && (V.spread_flags & CONTACT))
				V.Contract(user, act_type = CONTACT, need_protection_check = TRUE, zone = user.hand ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)

		playsound(target.loc, attack.attack_sound, 25, TRUE, -1)

		target.visible_message(span_danger("[user.declent_ru(NOMINATIVE)] [attack_species] [target.declent_ru(ACCUSATIVE)]!"))

		var/all_objectives = user?.mind?.get_all_objectives()
		if(target.mind && all_objectives)
			for(var/datum/objective/pain_hunter/objective in all_objectives)
				if(target.mind == objective.target)
					objective.take_damage(damage, damage_type)

		target.apply_damage(damage, damage_type, affecting, armor_block, sharp = attack?.sharp) //moving this back here means Armalis are going to knock you down  70% of the time, but they're pure adminbus anyway.
		if((target.stat != DEAD) && damage >= (user.dna.species.punchstunthreshold + user.physiology.punch_stun_threshold))
			target.visible_message(
				span_danger("[user.declent_ru(NOMINATIVE)] ослабля[PLUR_ET_YUT(user)] [target.declent_ru(ACCUSATIVE)]!"), \
				span_userdanger("[user.declent_ru(NOMINATIVE)] ослабля[PLUR_ET_YUT(user)] [target.declent_ru(ACCUSATIVE)]!")
			)
			target.apply_effect(4 SECONDS, KNOCKDOWN, armor_block)
			target.force_say(GLOB.hit_appends)
		else if(target.body_position == LYING_DOWN)
			target.force_say(GLOB.hit_appends)

/datum/species/proc/disarm(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	if(user == target)
		return FALSE

	if(SEND_SIGNAL(target, COMSIG_HUMAN_ATTACKED, user) & COMPONENT_CANCEL_ATTACK_CHAIN)
		return FALSE

	var/message = span_warning("[target.declent_ru(NOMINATIVE)] блокиру[PLUR_ET_YUT(target)] попытку обезоруживания [user.declent_ru(GENITIVE)]!")
	if(target.check_martial_art_defense(target, user, null, message))
		return FALSE

	if(attacker_style && attacker_style.disarm_act(user, target) == TRUE)
		return TRUE

	if(IS_HORIZONTAL(user))
		to_chat(user, span_warning("Вы не можете толкать в положении лёжа!"))
		return TRUE

	add_attack_logs(user, target, "Disarmed", ATKLOG_ALL)
	user.do_attack_animation(target, ATTACK_EFFECT_DISARM)
	if(target.w_uniform)
		target.w_uniform.add_fingerprint(user)
	var/obj/item/organ/external/affecting = target.get_organ(ran_zone(user.zone_selected))
	var/randn = rand(1, 100)
	var/extra_knock_chance = 0
	if(user.gloves)
		if(istype(user.gloves, /obj/item/clothing/gloves))
			var/obj/item/clothing/gloves/gloves = user.gloves
			extra_knock_chance = gloves.extra_knock_chance
	var/knockdown_chance = 5 + extra_knock_chance
	CALCULATE_SKILL_MOD(user, FISTS_DISARM_MOD, disarm_skill_mod)
	if(randn <= knockdown_chance * disarm_skill_mod)
		target.apply_effect(4 SECONDS, KNOCKDOWN, target.run_armor_check(affecting, MELEE))
		playsound(target.loc, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)
		target.visible_message(span_danger("[user.declent_ru(NOMINATIVE)] толка[PLUR_ET_YUT(user)] [target.declent_ru(ACCUSATIVE)]!"))
		add_attack_logs(user, target, "Pushed over", ATKLOG_ALL)
		if(!iscarbon(user))
			target.LAssailant = null
		else
			target.LAssailant = WEAKREF(user)
		return

	user.do_attack_animation(target, ATTACK_EFFECT_DISARM)
	if(target.move_resist > user.pull_force)
		return FALSE
	if(!(target.status_flags & CANPUSH) || HAS_TRAIT(target, TRAIT_PUSHIMMUNE))
		return FALSE
	if(target.anchored)
		return FALSE
	if(target.buckled)
		target.buckled.unbuckle_mob(target)

	var/shove_dir = get_dir(user.loc, target.loc)
	var/turf/shove_to = get_step(target.loc, shove_dir)
	playsound(shove_to, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)

	if(shove_to == user.loc)
		return FALSE

	//Directional checks to make sure that we're not shoving through a windoor or something like that
	var/directional_blocked = FALSE
	var/target_turf = get_turf(target)
	if(shove_dir in list(NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST)) // if we are moving diagonially, we need to check if there are dense walls either side of us
		var/turf/T = get_step(target.loc, turn(shove_dir, 45)) // check to the left for a dense turf
		if(T.density)
			directional_blocked = TRUE
		else
			T = get_step(target.loc, turn(shove_dir, -45)) // check to the right for a dense turf
			if(T.density)
				directional_blocked = TRUE

	if(!directional_blocked)
		for(var/obj/obj_content in target_turf) // check the tile we are on for border
			if(obj_content.flags & ON_BORDER && obj_content.dir & shove_dir && obj_content.density)
				directional_blocked = TRUE
				break
	if(!directional_blocked)
		for(var/obj/obj_content in shove_to) // check tile we are moving to for borders
			if(obj_content.flags & ON_BORDER && obj_content.dir & turn(shove_dir, 180) && obj_content.density)
				directional_blocked = TRUE
				break

	if(!directional_blocked)
		for(var/atom/movable/AM in shove_to)
			if(AM.shove_impact(target, user)) // check for special interactions EG. tabling someone
				return TRUE

	var/moved = TRUE
	var/shove_move_chance = 25 * disarm_skill_mod
	if(target.a_intent == INTENT_HELP || prob(shove_move_chance)) // Chance to move with shove
		moved = target.Move(shove_to, shove_dir)

	SEND_SIGNAL(target, COMSIG_HUMAN_DISARM_HIT, user, target)
	if(!moved) //they got pushed into a dense object
		var/wall_hit_disarm_chance = 75 * disarm_skill_mod
		if(prob(wall_hit_disarm_chance)) // Chance to knockdown on wall hit
			add_attack_logs(user, target, "Disarmed into a dense object", ATKLOG_ALL)
			target.visible_message(
				span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] толка[PLUR_ET_YUT(user)] [target.declent_ru(ACCUSATIVE)]"),
				span_userdanger("Вы врезаетесь в препятствие из-за [user.declent_ru(NOMINATIVE)]!"),
				span_hear("Раздаётся глухой удар."),
			)
			if(!HAS_TRAIT(target, TRAIT_FLOORED))
				target.Knockdown(3 SECONDS)
				addtimer(CALLBACK(target, TYPE_PROC_REF(/mob/living/carbon, SetKnockdown), 0), 3 SECONDS) // so you cannot chain stun someone
			else if(!user.IsStunned())
				target.Stun(0.5 SECONDS)
	else
		var/obj/item/I = target.get_active_hand()
		var/disarm_chance = 40 * disarm_skill_mod
		if(I && prob(disarm_chance)) // Chance to disarm target item
			target.drop_from_active_hand()
			add_attack_logs(user, target, "Disarmed object out of hand", ATKLOG_ALL)
		else
			if(I)
				to_chat(target, span_warning("Ваша хватка на [I.declent_ru(NOMINATIVE)] ослабевает!"))
			add_attack_logs(user, target, "Disarmed, shoved back", ATKLOG_ALL)
	target.stop_pulling()

/datum/species/proc/spec_attack_hand(mob/living/carbon/human/M, mob/living/carbon/human/H, datum/martial_art/attacker_style) //Handles any species-specific attackhand events.
	if(!istype(M))
		return

	if(istype(M))
		var/obj/item/organ/external/temp = M.bodyparts_by_name[BODY_ZONE_PRECISE_R_HAND]
		if(M.hand)
			temp = M.bodyparts_by_name[BODY_ZONE_PRECISE_L_HAND]
		if(!temp || !temp.is_usable())
			to_chat(M, span_warning("Вы не можете пользоваться своей рукой."))
			return

	if(M.mind)
		attacker_style = M.mind.martial_art

	if((M != H) && M.a_intent != INTENT_HELP && H.check_shields(M, 0, M.name, attack_type = UNARMED_ATTACK))
		add_attack_logs(M, H, "Melee attacked with fists (miss/block)")
		H.visible_message(span_warning("[M.declent_ru(NOMINATIVE)] пыта[PLUR_ET_YUT(M)]ся коснуться [H.declent_ru(ACCUSATIVE)]!"))
		return FALSE

	if(SEND_SIGNAL(M, COMSIG_HUMAN_UNARMED_ATTACK, H) & COMPONENT_CANCEL_ATTACK_CHAIN)
		return FALSE

	switch(M.a_intent)
		if(INTENT_HELP)
			help(M, H, attacker_style)

		if(INTENT_GRAB)
			grab(M, H, attacker_style)

		if(INTENT_HARM)
			harm(M, H, attacker_style)

		if(INTENT_DISARM)
			disarm(M, H, attacker_style)

/datum/species/proc/say_filter(mob/M, message, datum/language/speaking)
	return message

/datum/species/proc/before_equip_job(datum/job/J, mob/living/carbon/human/H, visualsOnly = FALSE)
	return

/datum/species/proc/after_equip_job(datum/job/J, mob/living/carbon/human/H, visualsOnly = FALSE)
	return

/datum/species/proc/can_understand(mob/other)
	return

// Called in life() when the mob has no client.
/datum/species/proc/handle_npc(mob/living/carbon/human/H)
	return

//Species unarmed attacks

/datum/unarmed_attack
	var/attack_verb = list("ударил", "вмазал", "стукнул", "вдарил", "влепил")	// Empty hand hurt intent verb.
	var/damage = 0						// How much flat bonus damage an attack will do. This is a *bonus* guaranteed damage amount on top of the random damage attacks do.
	var/attack_sound = SFX_PUNCH
	var/miss_sound = 'sound/weapons/punchmiss.ogg'
	var/sharp = FALSE
	var/animation_type = ATTACK_EFFECT_PUNCH
	var/harmless = FALSE //if set to true, attacks won't be admin logged and punches will "hit" for no damage
	var/is_bite = FALSE

/datum/unarmed_attack/diona
	attack_verb = list("охлестал", "тяжело стукнул", "лозой хлестанул", "ветвью щелкнул")

/datum/unarmed_attack/claws
	attack_verb = list("царапнул", "разорвал", "искромсал", "надорвал", "порвал", "полоснул") //, "полоснул когтями", "искромсал когтями", "царапнул когтями", "разорвал когтями", "надорвал когтями", "порвал когтями"
	attack_sound = 'sound/weapons/slice.ogg'
	miss_sound = 'sound/weapons/slashmiss.ogg'
	sharp = TRUE
	animation_type = ATTACK_EFFECT_CLAW

/datum/unarmed_attack/bite
	attack_verb = list("укусил")
	attack_sound = 'sound/weapons/bite.ogg'
	sharp = TRUE
	animation_type = ATTACK_EFFECT_BITE
	is_bite = TRUE

/datum/unarmed_attack/claws/armalis
	attack_verb = list("хлестнул", "искромсал", "разорвал") //армалисами почти никто не пользуется. Зачем вносить пол вырезаной расе которой никогда не будет в игре?
	damage = 6

/datum/unarmed_attack/claws/shadowlings
	attack_verb = list("хлестнул", "искромсал", "разорвал")

/datum/species/proc/can_equip(obj/item/I, slot, mob/living/carbon/human/user, disable_warning = FALSE, bypass_equip_delay_self = FALSE, bypass_obscured = FALSE, bypass_incapacitated = FALSE)
	var/disable_warning_sound = sound('sound/machines/chime.ogg')
	if(slot in no_equip)
		return FALSE

	if(!user.has_organ_for_slot(slot))
		return FALSE

	if(!bypass_obscured && (slot & user.check_obscured_slots()))
		if(!disable_warning)
			to_chat(user, span_warning("Вы не можете надеть [I.declent_ru(ACCUSATIVE)], слот закрыт другой одеждой."))
		return FALSE

	// this check prevents us from equipping something to a slot it doesn't support,
	// WITH the exceptions of hands and storage slots (pockets, suit storage, and backpack)
	// we don't require having those slots defined in the item's slot_flags,
	// so we'll rely on their own checks further down
	if(!(I.slot_flags & slot))
		var/excused = FALSE
		if((slot & ITEM_SLOT_POCKETS) && !(I.slot_flags_2 & ITEM_FLAG_POCKET_DENY) && (I.w_class <= WEIGHT_CLASS_SMALL || (I.slot_flags_2 & ITEM_FLAG_POCKET_LARGE)))
			excused = TRUE
		else if(slot & (ITEM_SLOT_HANDS|ITEM_SLOT_SUITSTORE|ITEM_SLOT_BACKPACK))
			excused = TRUE
		if(!excused)
			return FALSE

	if(isclothing(I) && !user.is_general_slot(slot))
		var/obj/item/clothing/cloth = I
		var/list/rectricted = cloth.species_restricted

		if(rectricted)
			var/wearable = ("exclude" in rectricted) ? !(name in rectricted) : (name in rectricted)

			if(wearable && is_monkeybasic && ("lesser form" in rectricted))
				wearable = FALSE

			if(!wearable)
				if(!disable_warning)
					to_chat(user, span_warning("Вы [name], и не можете использовать [I.declent_ru(ACCUSATIVE)]."))
				return FALSE

	switch(slot)
		// HANDS
		if(ITEM_SLOT_HAND_LEFT)
			if(user.l_hand)
				return FALSE
			if(!bypass_incapacitated && user.incapacitated)
				return FALSE
			return TRUE

		if(ITEM_SLOT_HAND_RIGHT)
			if(user.r_hand)
				return FALSE
			if(!bypass_incapacitated && user.incapacitated)
				return FALSE
			return TRUE

		// MASK SLOT
		if(ITEM_SLOT_MASK)
			if(user.wear_mask)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// BACK SLOT
		if(ITEM_SLOT_BACK)
			if(user.back)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// SUIT SLOT
		if(ITEM_SLOT_CLOTH_OUTER)
			if(user.wear_suit)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// GLOVES SLOT
		if(ITEM_SLOT_GLOVES)
			if(user.gloves)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// SHOES SLOT
		if(ITEM_SLOT_FEET)
			if(user.shoes)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// NECK SLOT
		if(ITEM_SLOT_NECK)
			if(user.neck)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// BELT SLOT
		if(ITEM_SLOT_BELT)
			if(user.belt)
				return FALSE

			var/obj/item/organ/external/chest = user.get_organ(BODY_ZONE_CHEST)
			if(!user.w_uniform && !nojumpsuit && (!chest || !chest.is_robotic()))
				if(!disable_warning)
					to_chat(user, span_warning("Вам нужен комбинезон перед тем как вы сможете прикрепить [I.declent_ru(ACCUSATIVE)]."))
				return FALSE

			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// GLASSES SLOT
		if(ITEM_SLOT_EYES)
			if(user.glasses)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// HEAD SLOT
		if(ITEM_SLOT_HEAD)
			if(user.head)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// EARS SLOTS
		if(ITEM_SLOT_EAR_LEFT)
			if(user.l_ear)
				return FALSE
			if((I.slot_flags_2 & ITEM_FLAG_TWOEARS) && user.r_ear)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		if(ITEM_SLOT_EAR_RIGHT)
			if(user.r_ear)
				return FALSE
			if((I.slot_flags_2 & ITEM_FLAG_TWOEARS) && user.l_ear)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// UNIFORM SLOT
		if(ITEM_SLOT_CLOTH_INNER)
			if(user.w_uniform)
				return FALSE
			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// ID CARD SLOT
		if(ITEM_SLOT_ID)
			if(user.wear_id)
				return FALSE

			var/obj/item/organ/external/chest = user.get_organ(BODY_ZONE_CHEST)
			if(!user.w_uniform && !nojumpsuit && (!chest || !chest.is_robotic()))
				if(!disable_warning)
					to_chat(user, span_warning("Вам нужен комбинезон перед тем как вы сможете прикрепить [I.declent_ru(ACCUSATIVE)]."))
				return FALSE

			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// PDA SLOT
		if(ITEM_SLOT_PDA)
			if(user.wear_pda)
				return FALSE

			var/obj/item/organ/external/chest = user.get_organ(BODY_ZONE_CHEST)
			if(!user.w_uniform && !nojumpsuit && (!chest || !chest.is_robotic()))
				if(!disable_warning)
					to_chat(user, span_warning("Вам нужен комбинезон перед тем как вы сможете прикрепить [I.declent_ru(ACCUSATIVE)]."))
				return FALSE

			return bypass_equip_delay_self || I.equip_delay_self <= 0 || equip_delay_self_check(I, slot, user)

		// POCKETS
		if(ITEM_SLOT_POCKET_LEFT)
			if(user.l_store)
				return FALSE

			var/obj/item/organ/external/limb = user.get_organ(BODY_ZONE_L_LEG)
			if(!user.w_uniform && !nojumpsuit && (!limb || !limb.is_robotic()))
				if(!disable_warning)
					to_chat(user, span_warning("Вам нужен комбинезон перед тем как вы сможете прикрепить [I.declent_ru(ACCUSATIVE)]."))
				return FALSE

			return TRUE

		if(ITEM_SLOT_POCKET_RIGHT)
			if(user.r_store)
				return FALSE

			var/obj/item/organ/external/limb = user.get_organ(BODY_ZONE_R_LEG)
			if(!user.w_uniform && !nojumpsuit && (!limb || !limb.is_robotic()))
				if(!disable_warning)
					to_chat(user, span_warning("Вам нужен комбинезон перед тем как вы сможете прикрепить [I.declent_ru(ACCUSATIVE)]."))
				return FALSE

			return TRUE

		// SUIT STORE SLOT
		if(ITEM_SLOT_SUITSTORE)
			if(user.s_store)
				return FALSE
			if(!user.wear_suit)
				if(!disable_warning)
					to_chat(user, span_warning("Вам нужен костюм перед тем как вы сможете прикрепить [I.declent_ru(ACCUSATIVE)]."))
				return FALSE
			if(!user.wear_suit.can_store_weighted(I))
				if(!disable_warning)
					to_chat(user, span_warning("Размер [I.declent_ru(GENITIVE)] слишком большой."))
				return FALSE

			if(is_pda(I) || is_pen(I) || is_type_in_list(I, user.wear_suit.allowed))
				return TRUE

			if(!user.wear_suit.allowed)
				if(!disable_warning)
					SEND_SOUND(user, disable_warning_sound) // I don't know why he added that, but okay.
					to_chat(user, span_danger("Откуда у Вас этот костюм? Срочно сообщите о находке в высшие инстанции!"))
				return FALSE

			return FALSE

		// HANDCUFFS SLOT
		if(ITEM_SLOT_HANDCUFFED)
			return !user.handcuffed

		// LEGCUFFS SLOT
		if(ITEM_SLOT_LEGCUFFED)
			return !user.legcuffed

		// PLACING ITEM IN BACKPACK
		if(ITEM_SLOT_BACKPACK)
			if(user.back && istype(user.back, /obj/item/storage/backpack))
				var/obj/item/storage/backpack/backpack = user.back
				if(length(backpack.contents) < backpack.storage_slots && I.w_class <= backpack.max_w_class)
					return TRUE
			else if(user.back && ismodcontrol(user.back))
				var/obj/item/mod/control/control = user.back
				if(!control.bag)
					return FALSE
				var/obj/item/storage/backpack/backpack = control.bag
				if(length(backpack.contents) < backpack.storage_slots && I.w_class <= backpack.max_w_class)
					return TRUE
			return FALSE

		// UNIFORM ACCESORIES
		if(ITEM_SLOT_ACCESSORY)
			if(!user.w_uniform)
				if(!disable_warning)
					to_chat(user, span_warning("Вам нужен комбинезон перед тем как вы сможете прикрепить [I.declent_ru(ACCUSATIVE)]."))
				return FALSE

			var/obj/item/clothing/under/uniform = user.w_uniform
			if(!uniform.can_attach_accessory(I, user))
				if(!disable_warning)
					to_chat(user, span_warning("У вас уже есть аксессуар этого типа на [uniform.declent_ru(PREPOSITIONAL)]."))
				return FALSE

			return TRUE

	return FALSE //Unsupported slot

/**
 * Proc that provide delayed item equip. Returns `TRUE` on success.
 */
/datum/species/proc/equip_delay_self_check(obj/item/I, slot, mob/living/carbon/human/user)
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_UT(user)] надевать [I.declent_ru(ACCUSATIVE)]..."),
		span_notice("Вы начинаете надевать [I.declent_ru(ACCUSATIVE)]...")
	)
	return do_after(user, I.equip_delay_self, user, timed_action_flags = (DA_IGNORE_LYING|DA_IGNORE_USER_LOC_CHANGE))

/datum/species/proc/update_health_hud(mob/living/carbon/human/H)
	return FALSE

/*
Returns the path corresponding to the corresponding organ
It'll return null if the organ doesn't correspond, so include null checks when using this!
*/
//Fethas Todo:Do i need to redo this?
/datum/species/proc/return_organ(organ_slot)
	if(!(organ_slot in has_organ))
		return null
	return has_organ[organ_slot]

/datum/species/proc/update_sight(mob/living/carbon/human/human)
	human.set_sight(initial(human.sight))

	var/obj/item/organ/internal/eyes/eyes = human.get_int_organ(/obj/item/organ/internal/eyes)
	if(eyes)
		human.add_sight(eyes.vision_flags)
		human.nightvision = eyes.see_in_dark
		human.set_invis_see(eyes.see_invisible)
		human.lighting_alpha = eyes.lighting_alpha
	else
		human.nightvision = initial(human.nightvision)
		human.set_invis_see(initial(human.see_invisible))
		human.lighting_alpha = initial(human.lighting_alpha)

	if(human.client && human.client.eye != human)
		var/atom/atom = human.client.eye
		if(atom && atom.update_remote_sight(human)) //returns 1 if we override all other sight updates.
			return

	var/datum/antagonist/vampire/vamp = human.mind?.has_antag_datum(/datum/antagonist/vampire)
	if(vamp)
		if(vamp.get_ability(/datum/vampire_passive/xray))
			human.add_sight(SEE_TURFS|SEE_MOBS|SEE_OBJS)
			human.nightvision += 8
			human.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
		else if(vamp.get_ability(/datum/vampire_passive/full))
			human.add_sight(SEE_MOBS)
			human.nightvision += 8
			human.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
		else if(vamp.get_ability(/datum/vampire_passive/vision))
			human.add_sight(SEE_MOBS)
			human.nightvision += 1 // base of 2, 2+1 is 3
			human.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE

	for(var/obj/item/organ/internal/cyberimp/eyes/cyber_eyes in human.internal_organs)
		human.add_sight(cyber_eyes.vision_flags)
		if(cyber_eyes.see_in_dark)
			human.nightvision = max(human.nightvision, cyber_eyes.see_in_dark)
		if(cyber_eyes.see_invisible)
			human.set_invis_see(min(human.see_invisible, cyber_eyes.see_invisible))
		if(cyber_eyes.lighting_alpha)
			human.lighting_alpha = min(human.lighting_alpha, cyber_eyes.lighting_alpha)

	// my glasses, I can't see without my glasses
	if(human.glasses)
		var/obj/item/clothing/glasses/glasses = human.glasses
		human.add_sight(glasses.vision_flags)
		human.nightvision = max(glasses.see_in_dark, human.nightvision)

		human.set_invis_see(min(glasses.invis_view, human.see_invisible))

		if(!isnull(glasses.lighting_alpha))
			human.lighting_alpha = min(glasses.lighting_alpha, human.lighting_alpha)

	// better living through hat trading
	if(human.head)
		if(istype(human.head, /obj/item/clothing/head))
			var/obj/item/clothing/head/hat = human.head
			human.add_sight(hat.vision_flags)
			human.nightvision = max(hat.see_in_dark, human.nightvision)

			if(!isnull(hat.lighting_alpha))
				human.lighting_alpha = min(hat.lighting_alpha, human.lighting_alpha)

	if(human.vision_type)
		human.add_sight(human.vision_type.sight_flags)
		human.nightvision = max(human.nightvision, human.vision_type.see_in_dark)

		if(!isnull(human.vision_type.lighting_alpha))
			human.lighting_alpha = min(human.vision_type.lighting_alpha, human.lighting_alpha)

		if(human.vision_type.light_sensitive)
			human.weakeyes = TRUE

	if(HAS_TRAIT(human, TRAIT_MESON_VISION))
		human.add_sight(SEE_TURFS)
		human.lighting_alpha = min(human.lighting_alpha, LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE)

	if(HAS_TRAIT(human, TRAIT_THERMAL_VISION))
		human.add_sight(SEE_MOBS)
		human.lighting_alpha = min(human.lighting_alpha, LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE)

	if(HAS_TRAIT(human, TRAIT_XRAY_VISION))
		human.add_sight(SEE_TURFS|SEE_MOBS|SEE_OBJS)

	if(HAS_TRAIT(human, TRAIT_NIGHT_VISION))
		human.nightvision = max(human.nightvision, 8)
		human.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE

	if(HAS_TRAIT(human, TRAIT_XRAY))
		human.add_sight((SEE_TURFS|SEE_MOBS|SEE_OBJS))

	if(HAS_TRAIT(human, TRAIT_MESON_VISION))
		human.add_sight(SEE_TURFS)
		human.lighting_alpha = min(human.lighting_alpha, LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE)

	if(human.has_status_effect(STATUS_EFFECT_SUMMONEDGHOST))
		human.set_invis_see(SEE_INVISIBLE_OBSERVER)

	human.sync_lighting_plane_alpha()

#define MAX_WATER_TEMPERATURE_CHANGE 10
#define MIN_TEMPERATURE_DIFF 10
#define BASE_WATER_VOLUME 1

/datum/species/proc/water_act(mob/living/carbon/human/M, volume, temperature, source, method = REAGENT_TOUCH)
	var/temperature_diff = temperature - M.bodytemperature
	var/temperature_diff_abs = abs(temperature_diff)

	if(temperature_diff_abs <= MIN_TEMPERATURE_DIFF)
		return

	var/effectiveness = min(volume / BASE_WATER_VOLUME, 1)
	var/final_change = min(min(temperature_diff_abs, MAX_WATER_TEMPERATURE_CHANGE) * effectiveness, temperature_diff_abs)

	final_change = (temperature_diff > 0)? final_change : -final_change
	M.adjust_bodytemperature(final_change)

#undef MAX_WATER_TEMPERATURE_CHANGE
#undef MIN_TEMPERATURE_DIFF
#undef BASE_WATER_VOLUME

/datum/species/proc/bullet_act(obj/projectile/P, mob/living/carbon/human/H) //return TRUE if hit, FALSE if stopped/reflected/etc
	return TRUE

/datum/species/proc/spec_hitby(atom/movable/AM, mob/living/carbon/human/H)
	SEND_SIGNAL(H, COMSIG_SPECIES_HITBY, AM)

/datum/species/proc/spec_proceed_attack_results(obj/item/I, mob/living/carbon/human/defender, mob/living/attacker, obj/item/organ/external/affecting)
	return ATTACK_CHAIN_PROCEED

/proc/get_random_species(species_name = FALSE)	// Returns a random non black-listed or hazardous species, either as a string or datum
	var/static/list/random_species = list()
	if(!length(random_species))
		for(var/thing  in subtypesof(/datum/species))
			var/datum/species/S = thing
			if(!initial(S.dangerous_existence) && !initial(S.blacklisted))
				random_species += initial(S.name)
	var/picked_species = pick(random_species)
	var/datum/species/selected_species = GLOB.all_species[picked_species]
	return species_name ? picked_species : selected_species.type

/datum/species/proc/has_vision(mob/living/carbon/human/user, information_only = FALSE)
	if(information_only && user.stat == DEAD)
		return TRUE
	if(user.AmountBlinded() || HAS_TRAIT(user, TRAIT_BLIND) || user.stat)
		return FALSE
	var/obj/item/organ/vision = get_vision_organ(user)
	return vision && (vision == NO_VISION_ORGAN || !vision.is_traumatized())

/datum/species/proc/get_vision_organ(mob/living/carbon/human/user)
	return user.get_organ_slot(INTERNAL_ORGAN_EYES)

/datum/species/proc/spec_Process_Spacemove(mob/living/carbon/human/user, movement_dir, continuous_move = FALSE)
	return FALSE

/datum/species/proc/spec_thunk(mob/living/carbon/human/H)
	return FALSE

/**
 * Species-specific runechat colour handler
 *
 * Checks the species datum flags and returns the appropriate colour
 * Can be overridden on subtypes to short-circuit these checks (Example: Grey colour is eye colour)
 * Arguments:
 * * H - The human who this DNA belongs to
 */
/datum/species/proc/get_species_runechat_color(mob/living/carbon/human/H)
	if(bodyflags & HAS_SKIN_COLOR)
		return H.skin_colour
	else
		var/obj/item/organ/external/head/HD = H.get_organ(BODY_ZONE_HEAD)
		return HD.hair_colour

/datum/species/proc/get_emote_pitch(mob/living/carbon/human/H, tolerance)
	var/age_limits = get_age_limits(src, list(SPECIES_AGE_MIN, SPECIES_AGE_MAX))
	return 1 + 0.5 * (age_limits[SPECIES_AGE_MIN] + 10 - H.age) / age_limits[SPECIES_AGE_MAX] + (0.01 * rand(-tolerance, tolerance))

/datum/species/proc/job_pre_equip(mob/living/carbon/human/human)
	return

/datum/species/proc/get_blood_overlays()
	if(isnull(blood_overlays))
		blood_overlays = icon_states(blood_mask)

	return blood_overlays

/datum/species/proc/compressor_grind(location)
	return

/**
 * Species based handling for irradiation
 *
 * Arguments:
 * - [source][/mob/living/carbon/human]: The mob requesting handling
 * - time_since_irradiated: The amount of time since the mob was first irradiated
 * - seconds_per_tick: The amount of time that has passed since the last tick
 */
/datum/species/proc/handle_radiation(mob/living/carbon/human/source, time_since_irradiated, seconds_per_tick)
	if(time_since_irradiated > RAD_MOB_KNOCKDOWN && SPT_PROB(RAD_MOB_KNOCKDOWN_PROB, seconds_per_tick))
		if(!source.IsParalyzed())
			source.emote("collapse")
		source.Paralyse(RAD_MOB_KNOCKDOWN_AMOUNT)
		to_chat(source, span_danger("Вы чувствуете слабость в мышцах."))

	if(time_since_irradiated > RAD_MOB_VOMIT && SPT_PROB(RAD_MOB_VOMIT_PROB, seconds_per_tick))
		source.vomit(vomit_flags = VOMIT_CATEGORY_BLOOD, lost_nutrition = 10)

	if(time_since_irradiated > RAD_MOB_MUTATE && SPT_PROB(RAD_MOB_MUTATE_PROB, seconds_per_tick))
		to_chat(source, span_danger("Вы мутируете!"))
		randmutb(source)
		source.emote("gasp")
		source.check_genes()

	if(time_since_irradiated > RAD_MOB_HAIRLOSS && SPT_PROB(RAD_MOB_HAIRLOSS_PROB, seconds_per_tick))
		var/obj/item/organ/external/head/head = source.get_bodypart(BODY_ZONE_HEAD)
		if(!(head.h_style == "Bald")) // && (head?.head_flags & (HEAD_HAIR|HEAD_FACIAL_HAIR)))
			to_chat(source, span_danger("Ваши волосы начинают выпадать клочьями..."))
			addtimer(CALLBACK(src, PROC_REF(go_bald), source), 5 SECONDS)

/datum/species/proc/go_bald(mob/living/carbon/human/target)
	if(QDELETED(target))	//may be called from a timer
		return

	var/obj/item/organ/external/head/head_organ = target.get_organ(BODY_ZONE_HEAD)
	if(!head_organ)
		return

	head_organ.f_style = "Shaved"
	head_organ.h_style = "Bald"
	target.update_hair()
	target.update_fhair()

/datum/species/dump_harddel_info()
	if(harddel_deets_dumped)
		return
	harddel_deets_dumped = TRUE
	return "Gained / Owned: [properly_gained ? "Yes" : "No"]"

/**
 * Returns what type of gas this species breathes
 */
/datum/species/proc/get_breath_type()
	var/obj/item/organ/internal/lungs/mutantlungs = has_organ[INTERNAL_ORGAN_LUNGS]
	if(isnull(mutantlungs))
		return null

	if(mutantlungs::safe_plasma_min > 0)
		return GAS_PLASMA

	if(mutantlungs::safe_oxygen_min > 0)
		return GAS_O2

	if(mutantlungs::safe_nitro_min > 0)
		return GAS_N2

	stack_trace("Unsupported breath type for species with [mutantlungs]")
	return null

//////////////////////////
// ENVIRONMENT HANDLERS //
//////////////////////////

/**
 * Environment handler for species
 *
 * vars:
 * * environment (required) The environment gas mix
 * * humi (required)(type: /mob/living/carbon/human) The mob we will target
 */
/datum/species/proc/handle_environment(mob/living/carbon/human/humi, datum/gas_mixture/environment, seconds_per_tick)
	handle_environment_pressure(humi, environment, seconds_per_tick)
	handle_gas_interaction(humi, environment, seconds_per_tick)

/**
 * Body temperature handler for species
 *
 * These procs manage body temp, bamage, and alerts
 * Some of these will still fire when not alive to balance body temp to the room temp.
 * vars:
 * * humi (required)(type: /mob/living/carbon/human) The mob we will target
 */
/datum/species/proc/handle_body_temperature(mob/living/carbon/human/humi, seconds_per_tick)
	// When in a cryo unit we suspend all natural body regulation
	if(istype(humi.loc, /obj/machinery/atmospherics/unary/cryo_cell))
		return
	// Handle temperature/pressure differences between body and environment
	var/datum/gas_mixture/readonly_environment = astype(humi.loc, /obj)?.return_obj_air()

	if(isnull(readonly_environment))
		var/turf/location = get_turf(humi)
		if(!isnull(location))
			readonly_environment = location.get_air()
	// Only stabilise core temp when alive and not in statis
	if(humi.stat != DEAD && !HAS_TRAIT(humi, TRAIT_STASIS) && !HAS_TRAIT(humi, TRAIT_COLD_BLOODED))
		body_temperature_core(humi, seconds_per_tick)

	// Dead bodies cool down to the room no matter what they wear, like other carbons do.
	// Without this the core of an insulated corpse never loses heat, the skin just gets it back from the core every tick.
	else if(humi.stat == DEAD && !humi.on_fire)
		var/area_temp = humi.get_temperature(readonly_environment)
		if(area_temp < humi.bodytemperature)
			humi.adjust_bodytemperature(area_temp - humi.bodytemperature, use_insulation = FALSE, use_steps = TRUE)
		if(area_temp < humi.coretemperature)
			humi.adjust_coretemperature(max((area_temp - humi.coretemperature) / BODYTEMP_COLD_DIVISOR, BODYTEMP_COOLING_MAX), area_temp)

	// These do run in statis
	body_temperature_skin(humi, readonly_environment, seconds_per_tick)
	body_temperature_alerts(humi, seconds_per_tick)

	// Do not cause more damage in statis
	if(!HAS_TRAIT(humi, TRAIT_STASIS))
		body_temperature_damage(humi, seconds_per_tick)

/**
 * Used to stabilize the core temperature back to normal on living mobs
 *
 * The metabolisim heats up the core of the mob trying to keep it at the normal body temp
 * vars:
 * * humi (required) The mob we will stabilize
 */
/datum/species/proc/body_temperature_core(mob/living/carbon/human/humi, seconds_per_tick)
	var/natural_change = get_temp_change_amount(humi.get_body_temp_normal() - humi.coretemperature, BODYTEMP_CORE_CHANGE_RATE * seconds_per_tick)
	humi.adjust_coretemperature(humi.metabolism_efficiency * natural_change)

/**
 * Used to normalize the skin temperature on living mobs
 *
 * The core temp effects the skin, then the enviroment effects the skin, then we refect that back to the core.
 * This happens even when dead so bodies revert to room temp over time.
 * vars:
 * * humi (required) The mob we will targeting
 * - seconds_per_tick: The amount of time that is considered as elapsing
 * - times_fired: The number of times SSmobs has fired
 */
/datum/species/proc/body_temperature_skin(mob/living/carbon/human/humi, datum/gas_mixture/readonly_environment, seconds_per_tick)

	// change the core based on the skin temp
	var/skin_core_diff = humi.bodytemperature - humi.coretemperature
	// change rate of slightly below area to skin change rate and still having a solid curve
	var/skin_core_change = get_temp_change_amount(skin_core_diff, BODYTEMP_SKIN_CORE_CHANGE_RATE * seconds_per_tick)

	humi.adjust_coretemperature(skin_core_change)

	// get the enviroment details of where the mob is standing
	var/datum/gas_mixture/environment = readonly_environment
	if(!environment) // if there is no environment (nullspace) drop out here.
		return

	// Get the temperature of the environment for area
	var/area_temp = humi.get_temperature(environment)

	// Get the insulation value based on the area's temp
	var/thermal_protection = humi.get_insulation_protection(area_temp)

	// Changes to the skin temperature based on the area
	var/area_skin_diff = area_temp - humi.bodytemperature
	if(!humi.on_fire || area_skin_diff > 0)
		// change rate near full speed as area temp has large impact on the surface
		var/area_skin_change = get_temp_change_amount(area_skin_diff, BODYTEMP_AREA_SKIN_CHANGE_RATE * seconds_per_tick)

		// We need to apply the thermal protection of the clothing when applying area to surface change
		// If the core bodytemp goes over the normal body temp you are overheating and becom sweaty
		// This will cause the insulation value of any clothing to reduced in effect (70% normal rating)
		// we add 10 degree over normal body temp before triggering as thick insulation raises body temp
		if(humi.get_body_temp_normal(apply_change = FALSE) + 10 < humi.coretemperature)
			// we are overheating and sweaty insulation is not as good reducing thermal protection
			area_skin_change = (1 - (thermal_protection * 0.7)) * area_skin_change
		else
			area_skin_change = (1 - thermal_protection) * area_skin_change

		humi.adjust_bodytemperature(QUANTIZE(area_skin_change) )

	// Core to skin temp transfer, when not on fire
	if(!humi.on_fire)
		// Get the changes to the skin from the core temp
		var/core_skin_diff = humi.coretemperature - humi.bodytemperature
		// change rate to reflect temp back to the skin at a slightly higher rate than skin to core
		var/core_skin_change = (1 + thermal_protection) * get_temp_change_amount(core_skin_diff, BODYTEMP_CORE_SKIN_CHANGE_RATE * seconds_per_tick)

		// We do not want to over shoot after using protection
		if(core_skin_diff > 0)
			core_skin_change = min(core_skin_change, core_skin_diff)
		else
			core_skin_change = max(core_skin_change, core_skin_diff)

		humi.adjust_bodytemperature(QUANTIZE(core_skin_change))

/**
 * Used to set alerts and debuffs based on body temperature
 * vars:
 * * humi (required) The mob we will targeting
 */
/datum/species/proc/body_temperature_alerts(mob/living/carbon/human/humi)
	var/old_bodytemp = humi.old_bodytemperature
	var/bodytemp = humi.bodytemperature
	// Body temperature is too hot, and we do not have resist traits
	if(bodytemp > heat_level_1 && !HAS_TRAIT(humi, TRAIT_RESIST_HEAT))
		// Clear cold mood and apply hot mood
		//humi.clear_mood_event("cold")
		//humi.add_mood_event("hot", /datum/mood_event/hot)

		//Remove any slowdown from the cold.
		humi.remove_movespeed_modifier(/datum/movespeed_modifier/cold)
		// display alerts based on how hot it is
		// Can't be a switch due to http://www.byond.com/forum/post/2750423
		if(bodytemp in heat_level_1 to heat_level_2)
			humi.throw_alert(ALERT_TEMPERATURE, /atom/movable/screen/alert/hot, 1)
		else if(bodytemp in heat_level_2 to heat_level_3)
			humi.throw_alert(ALERT_TEMPERATURE, /atom/movable/screen/alert/hot, 2)
		else
			humi.throw_alert(ALERT_TEMPERATURE, /atom/movable/screen/alert/hot, 3)

	// Body temperature is too cold, and we do not have resist traits
	else if(bodytemp < cold_level_1 && !HAS_TRAIT(humi, TRAIT_RESIST_COLD))
		// clear any hot moods and apply cold mood
		//humi.clear_mood_event("hot")
		//humi.add_mood_event("cold", /datum/mood_event/cold)
		// Apply cold slow down
		humi.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/cold, multiplicative_slowdown = ((cold_level_1 - humi.bodytemperature) / COLD_SLOWDOWN_FACTOR))
		// Display alerts based how cold it is
		// Can't be a switch due to http://www.byond.com/forum/post/2750423
		if(bodytemp in cold_level_2 to cold_level_1)
			humi.throw_alert(ALERT_TEMPERATURE, /atom/movable/screen/alert/cold, 1)
		else if(bodytemp in cold_level_3 to cold_level_2)
			humi.throw_alert(ALERT_TEMPERATURE, /atom/movable/screen/alert/cold, 2)
		else
			humi.throw_alert(ALERT_TEMPERATURE, /atom/movable/screen/alert/cold, 3)

	// We are not to hot or cold, remove status and moods
	// Optimization here, we check these things based off the old temperature to avoid unneeded work
	// We're not perfect about this, because it'd just add more work to the base case, and resistances are rare
	else if(old_bodytemp > heat_level_1 || old_bodytemp < cold_level_1)
		humi.clear_alert(ALERT_TEMPERATURE)
		humi.remove_movespeed_modifier(/datum/movespeed_modifier/cold)
		//humi.clear_mood_event("cold")
		//humi.clear_mood_event("hot")

	// Store the old bodytemp for future checking
	humi.old_bodytemperature = bodytemp

/**
 * Used to apply wounds and damage based on core/body temp
 * vars:
 * * humi (required) The mob we will targeting
 */
/datum/species/proc/body_temperature_damage(mob/living/carbon/human/humi, seconds_per_tick)

	//If the body temp is above the wound limit start adding exposure stacks
	if(humi.bodytemperature > BODYTEMP_HEAT_WOUND_LIMIT)
		humi.heat_exposure_stacks = min(humi.heat_exposure_stacks + (0.5 * seconds_per_tick), 40)
	else //When below the wound limit, reduce the exposure stacks fast.
		humi.heat_exposure_stacks = max(humi.heat_exposure_stacks - (2 * seconds_per_tick), 0)

	//when exposure stacks are greater then 10 + rand20 try to apply wounds and reset stacks
	if(humi.heat_exposure_stacks > (10 + rand(0, 20)))
		//apply_burn_wounds(humi, seconds_per_tick)
		humi.heat_exposure_stacks = 0

	// Body temperature is too hot, and we do not have resist traits
	// Apply some burn damage to the body
	if(humi.coretemperature > heat_level_1 && !HAS_TRAIT(humi, TRAIT_RESIST_HEAT))
		var/firemodifier = humi.fire_stacks / 50
		if(!humi.on_fire) // We are not on fire, reduce the modifier
			firemodifier = min(firemodifier, 0)

		// this can go below 5 at log 2.5
		var/burn_damage = max(log(2 - firemodifier, (humi.coretemperature - humi.get_body_temp_normal(apply_change = FALSE))) - 5, 0)

		// Apply species and physiology modifiers to heat damage
		burn_damage = burn_damage * humi.physiology.heat_mod * humi.dna.species.heatmod * 0.5 * seconds_per_tick

		// 40% for level 3 damage on humans to scream in pain
		if(humi.stat != UNCONSCIOUS && (prob(burn_damage) * 10) / 4)
			INVOKE_ASYNC(humi, TYPE_PROC_REF(/mob, emote), "scream")

		// Apply the damage to all body parts
		humi.apply_damage(burn_damage, BURN, spread_damage = TRUE)

	// For cold damage, we cap at the threshold if you're dead
	if(humi.getFireLoss() >= abs(HEALTH_THRESHOLD_DEAD) && humi.stat == DEAD)
		return

	// Apply some burn / brute damage to the body (Dependent if the person is hulk or not)
	var/is_hulk = HAS_TRAIT(humi, TRAIT_HULK)

	var/cold_damage_limit = cold_level_1 + (is_hulk ? BODYTEMP_HULK_COLD_DAMAGE_LIMIT_MODIFIER : 0)

	if(humi.coretemperature < cold_damage_limit && !HAS_TRAIT(humi, TRAIT_RESIST_COLD))
		var/damage_type = is_hulk ? BRUTE : BURN // Why?
		var/damage_mod = humi.physiology.cold_mod * humi.dna.species.coldmod
		var/damage_level = 0
		// Can't be a switch due to http://www.byond.com/forum/post/2750423
		if(humi.coretemperature in cold_level_2 to cold_damage_limit)
			damage_level = COLD_DAMAGE_LEVEL_1
		else if(humi.coretemperature in cold_level_3 to cold_level_2)
			damage_level = COLD_DAMAGE_LEVEL_2
		else
			damage_level = COLD_DAMAGE_LEVEL_3
		if(!damage_level || !damage_mod)
			return
		if(damage_mod > 0)
			humi.apply_damage(damage_level * damage_mod * seconds_per_tick, damage_type)
		else
			humi.heal_damage_type(damage_level * damage_mod * seconds_per_tick, damage_type)

/// Handle the air pressure of the environment
/datum/species/proc/handle_environment_pressure(mob/living/carbon/human/human, datum/gas_mixture/environment, seconds_per_tick)
	var/pressure = environment.return_pressure()
	var/adjusted_pressure = human.calculate_affecting_pressure(pressure)
	var/datum/physiology/physiology = human.physiology

	// Set alerts and apply damage based on the amount of pressure
	if(adjusted_pressure >= hazard_high_pressure)
	// Very high pressure, show an alert and take damage
		if(HAS_TRAIT(human, TRAIT_RESIST_HEAT))
			human.clear_alert(ALERT_PRESSURE)
		else
			var/pressure_damage = min(((adjusted_pressure / hazard_high_pressure) - 1) * PRESSURE_DAMAGE_COEFFICIENT, MAX_HIGH_PRESSURE_DAMAGE) * seconds_per_tick
			pressure_damage *= physiology.pressure_mod * physiology.brute_mod
			human.take_overall_damage(brute = pressure_damage, used_weapon = "High Pressure")
			human.throw_alert(ALERT_PRESSURE, /atom/movable/screen/alert/highpressure, 2)

	else if(adjusted_pressure >= warning_high_pressure)
		// High pressure, show an alert
		human.throw_alert(ALERT_PRESSURE, /atom/movable/screen/alert/highpressure, 1)

	else if(adjusted_pressure >= warning_low_pressure)
		// No pressure issues here clear pressure alerts
		human.clear_alert(ALERT_PRESSURE)
		human.seconds_in_low_pressure = 0

	else if(adjusted_pressure >= hazard_low_pressure)
		// Low pressure here, show an alert
		// We have low pressure resit trait, clear alerts
		if(HAS_TRAIT(human, TRAIT_RESIST_COLD))
			human.clear_alert(ALERT_PRESSURE)
		else
			human.throw_alert(ALERT_PRESSURE, /atom/movable/screen/alert/lowpressure, 1)
		human.seconds_in_low_pressure = 0

	else
		// Very low pressure, show an alert and take damage
		// We have low pressure resit trait, clear alerts
		if(HAS_TRAIT(human, TRAIT_RESIST_COLD))
			human.clear_alert(ALERT_PRESSURE)
		else
			var/pressure_damage = min(round(1 + (human.seconds_in_low_pressure / 40 SECONDS), 0.05) * BASE_LOW_PRESSURE_DAMAGE, MAX_LOW_PRESSURE_DAMAGE) * seconds_per_tick
			pressure_damage *= physiology.pressure_mod * physiology.brute_mod
			human.take_overall_damage(brute = pressure_damage, used_weapon = "Low Pressure")
			human.throw_alert(ALERT_PRESSURE, /atom/movable/screen/alert/lowpressure, 2)
		human.seconds_in_low_pressure += seconds_per_tick

/**
 *	Handles exposure to the skin of various gases.
 */
/datum/species/proc/handle_gas_interaction(mob/living/carbon/human/human, datum/gas_mixture/environment, seconds_per_tick)
	/// Some non-clothing items may end up in these slots, e.g. flowers worn on the head, so we should consider clothing_flags as potentially nonexistant as a var.
	/// Otherwise we will get a very spammy runtime.
	var/suit_flags = astype(human?.wear_suit, /obj/item/clothing)?.clothing_flags
	var/head_flags = astype(human?.head, /obj/item/clothing)?.clothing_flags

	if((suit_flags & STOPSPRESSUREDAMAGE) && (head_flags & STOPSPRESSUREDAMAGE))
		return

	var/antinoblium_moles = environment.moles[/datum/gas/antinoblium]
	if(antinoblium_moles >= MOLES_GAS_VISIBLE && SPT_PROB(1, antinoblium_moles * seconds_per_tick))
		SSradiation.irradiate(human)

