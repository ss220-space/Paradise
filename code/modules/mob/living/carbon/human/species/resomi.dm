/datum/species/resomi
	name = SPECIES_RESOMI
	name_plural = SPECIES_RESOMI
	ru_genitive = "резоми"
	icobase = 'icons/mob/human_races/r_resomi.dmi'
	deform = 'icons/mob/human_races/r_def_resomi.dmi'
	blood_mask = 'icons/mob/human_races/masks/blood_resomi.dmi'
	primitive_form = null
	greater_form = null
	language = LANGUAGE_RESOMI
	unarmed_type = /datum/unarmed_attack/claws
	tail = "tajtail"
	eyes = "eyes_resomi"
	eyes_icon = 'icons/mob/sprite_accessories/resomi/resomi_eyes.dmi'

	blurb = "Резоми — это небольшие пернатые рапторы, приспособленные к жизни в холоде. \
	Они быстро передвигаются, обладают ускоренным метаболизмом и настолько легки, что их можно переносить в руках как обычный предмет."

	toolspeedmod = -0.2
	hunger_drain_mod = 2
	max_blood = 330
	blood_regen_mod = 2.5
	inhand_sprite_offset_y = -4
	inhand_sprite_scale = 0.8

	cold_level_1 = 180
	cold_level_2 = 130
	cold_level_3 = 70

	heat_level_1 = 320
	heat_level_2 = 370
	heat_level_3 = 600

	bodytemp_normal = 314.15
	taste_sensitivity = TASTE_SENSITIVITY_SHARP

	total_health = 75

	clothing_flags = HAS_UNDERWEAR|HAS_UNDERSHIRT|HAS_SOCKS
	bodyflags = HAS_SKIN_COLOR|HAS_BODY_MARKINGS|HAS_HEAD_MARKINGS|HAS_TAIL|HAS_HAIR
	default_hair = "Resomi Ears"
	default_bodyacc = "Spiky tail"
	optional_body_accessory = FALSE
	inherent_traits = list(
		TRAIT_HAS_LIPS,
		TRAIT_HAS_REGENERATION,
		TRAIT_DWARF,
		TRAIT_NO_ROBOPARTS,
		TRAIT_SMALL_MOB,
	)

	blood_species = SPECIES_RESOMI
	blood_color = "#d514f7"
	flesh_color = "#5f7bb0"
	base_color = "#001144"
	reagent_tag = ORGANIC
	scream_verb = "визж%(ит,ат)%"
	male_scream_sound = list('sound/voice/resomiscream.ogg')
	female_scream_sound = list('sound/voice/resomiscream.ogg')
	male_laugh_sound = list('sound/voice/resomilaugh.ogg')
	female_laugh_sound = list('sound/voice/resomilaugh.ogg')
	male_cough_sounds = list('sound/voice/resomicough.ogg')
	female_cough_sounds = list('sound/voice/resomicough.ogg')
	male_sneeze_sound = list('sound/voice/resomisneeze.ogg')
	female_sneeze_sound = list('sound/voice/resomisneeze.ogg')
	female_giggle_sound = list('sound/voice/cackle.ogg')
	male_giggle_sound = list('sound/voice/cackle.ogg')
	butt_sprite = "resomi"

	disliked_food = VEGETABLES|FRUIT|GRAIN
	liked_food = MEAT|RAW|EGG

	has_organ = list(
		INTERNAL_ORGAN_HEART = /obj/item/organ/internal/heart/resomi,
		INTERNAL_ORGAN_LUNGS = /obj/item/organ/internal/lungs/resomi,
		INTERNAL_ORGAN_LIVER = /obj/item/organ/internal/liver/resomi,
		INTERNAL_ORGAN_KIDNEYS = /obj/item/organ/internal/kidneys/resomi,
		INTERNAL_ORGAN_BRAIN = /obj/item/organ/internal/brain/resomi,
		INTERNAL_ORGAN_APPENDIX = /obj/item/organ/internal/appendix/resomi,
		INTERNAL_ORGAN_EYES = /obj/item/organ/internal/eyes/resomi,
		INTERNAL_ORGAN_EARS = /obj/item/organ/internal/ears/resomi,
	)
	has_limbs = list(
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
		BODY_ZONE_TAIL = list("path" = /obj/item/organ/external/tail),
	)

	var/previous_holder_type
	var/previous_size
	var/previous_passtable

/datum/species/resomi/on_species_gain(mob/living/carbon/human/target)
	. = ..()
	RegisterSignal(target, COMSIG_MOB_MOVE_INTENT_TOGGLED, PROC_REF(update_speed))
	update_speed(target)
	previous_holder_type = target.holder_type
	previous_size = target.mob_size
	previous_passtable = target.pass_flags & PASSTABLE
	target.mob_size = MOB_SIZE_SMALL
	target.holder_type = /obj/item/holder/humanoid
	target.pass_flags |= PASSTABLE
	for(var/obj/item/item in target)
		if(item.contains_small_humanoid())
			target.drop_item_ground(item, force = TRUE)
	for(var/mob/living/rider in target.buckled_mobs)
		if(HAS_TRAIT(rider, TRAIT_SMALL_MOB))
			target.unbuckle_mob(rider, force = TRUE)

/datum/species/resomi/on_species_loss(mob/living/carbon/human/target)
	. = ..()
	if(!properly_gained)
		return
	UnregisterSignal(target, COMSIG_MOB_MOVE_INTENT_TOGGLED)
	target.remove_movespeed_modifier(/datum/movespeed_modifier/species_speedmod)
	if(istype(target.loc, /obj/item/holder/humanoid))
		qdel(target.loc)
	if(ishuman(target.buckled))
		target.buckled.unbuckle_mob(target, force = TRUE)
	target.mob_size = previous_size
	target.holder_type = previous_holder_type
	if(!previous_passtable)
		target.pass_flags &= ~PASSTABLE

/datum/species/resomi/proc/update_speed(mob/living/carbon/human/target)
	SIGNAL_HANDLER
	var/intent_delay = target.m_intent == MOVE_INTENT_WALK ? CONFIG_GET(number/movedelay/walk_delay) : CONFIG_GET(number/movedelay/run_delay)
	var/base_delay = target.get_config_multiplicative_speed() + intent_delay
	target.add_or_update_variable_movespeed_modifier(
		/datum/movespeed_modifier/species_speedmod,
		multiplicative_slowdown = base_delay / 1.2 - base_delay,
	)

/datum/species/resomi/gain_muscles(mob/living/target, default, max_level, can_become_stronger)
	..(target, STRENGTH_LEVEL_WEAK, STRENGTH_LEVEL_STRONG, can_become_stronger)

/datum/species/resomi/get_worn_sheet(sheet, state = null)
	if(!sheet)
		return sheet
	var/static/list/sheets = list(
		DEFAULT_ICON_BACK = 'icons/mob/clothing/species/resomi/back.dmi',
		DEFAULT_ICON_BELT = 'icons/mob/clothing/species/resomi/belt.dmi',
		DEFAULT_ICON_SUITSTORE = 'icons/mob/clothing/species/resomi/belt_mirror.dmi',
		DEFAULT_ICON_COLLAR = 'icons/mob/clothing/species/resomi/collar.dmi',
		DEFAULT_ICON_LEFT_EAR = 'icons/mob/clothing/species/resomi/ears.dmi',
		DEFAULT_ICON_GLASSES = 'icons/mob/clothing/species/resomi/eyes.dmi',
		DEFAULT_ICON_SHOES = 'icons/mob/clothing/species/resomi/feet.dmi',
		DEFAULT_ICON_GLOVES = 'icons/mob/clothing/species/resomi/hands.dmi',
		DEFAULT_ICON_HEAD = 'icons/mob/clothing/species/resomi/head.dmi',
		'icons/mob/clothing/jewelry.dmi' = 'icons/mob/clothing/species/resomi/jewelry.dmi',
		DEFAULT_ICON_WEAR_MASK = 'icons/mob/clothing/species/resomi/mask.dmi',
		DEFAULT_ICON_NECK = 'icons/mob/clothing/species/resomi/neck.dmi',
		DEFAULT_ICON_OUTER_SUIT = 'icons/mob/clothing/species/resomi/suit.dmi',
		DEFAULT_ICON_ACCESSORY = 'icons/mob/clothing/species/resomi/ties.dmi',
		'icons/mob/clothing/underwear.dmi' = 'icons/mob/clothing/species/resomi/underwear.dmi',
		DEFAULT_ICON_JUMPSUIT = 'icons/mob/clothing/species/resomi/uniform.dmi',
		'icons/mob/clothing/modsuit/mod_clothing.dmi' = 'icons/mob/clothing/modsuit/species/resomi/mod_clothing.dmi',
		'icons/goonstation/mob/clothing/feet.dmi' = 'icons/goonstation/mob/clothing/species/resomi/feet.dmi',
		'icons/goonstation/mob/clothing/mask.dmi' = 'icons/goonstation/mob/clothing/species/resomi/mask.dmi',
		'icons/goonstation/mob/clothing/uniform.dmi' = 'icons/goonstation/mob/clothing/species/resomi/uniform.dmi',
		DEFAULT_ICON_WEAR_ID = 'icons/mob/clothing/species/resomi/restraints.dmi',
		'icons/obj/custom_items.dmi' = 'icons/mob/clothing/species/resomi/uniform.dmi',
		'icons/obj/ninjaobjects.dmi' = 'icons/mob/clothing/species/resomi/restraints.dmi',
	)
	var/fitted = sheets[sheet]
	if(!fitted || (!isnull(state) && !icon_exists(fitted, state)))
		return sheet
	return fitted
