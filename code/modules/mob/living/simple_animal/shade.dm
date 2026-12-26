/mob/living/simple_animal/shade
	name = "Shade"
	real_name = "Shade"
	desc = "A bound spirit"
	icon = 'icons/mob/mob.dmi'
	icon_state = "shade"
	icon_living = "shade"
	icon_dead = "shade_dead"
	maxbodytemp = 4000
	minbodytemp = 0
	maxHealth = 50
	health = 50
	speak_emote = list("шипит")
	emote_hear = list("воет", "визжит")
	tts_seed = "Kelthuzad"
	response_help  = "протягивает руку сквозь"
	response_disarm = "размахивает перед"
	response_harm   = "бьёт кулаком по"
	melee_damage_lower = 5
	melee_damage_upper = 15
	attacktext = "опустошает"
	atmos_requirements = null
	speed = -1
	stop_automated_movement = TRUE
	status_flags = 0
	pull_force = 0
	universal_speak = TRUE
	faction = list("cult")
	loot = list(/obj/item/reagent_containers/food/snacks/ectoplasm)
	del_on_death = TRUE
	deathmessage = "издаёт довольный вздох, пока его форма распадается."
	var/holy = FALSE

/mob/living/simple_animal/shade/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_CULT_VEIL_SIGHT, INNATE_TRAIT)

/mob/living/simple_animal/shade/death(gibbed)
	. = ..()
	SSticker.mode.remove_cultist(mind, FALSE)

/mob/living/simple_animal/shade/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/soulstone))
		var/obj/item/soulstone/soulstone = I
		soulstone.transfer_soul("SHADE", src, user)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/mob/living/simple_animal/shade/update_icon_state()
	icon_state = holy ? "shade_angelic" : "shade"

/mob/living/simple_animal/shade/Process_Spacemove(movement_dir = NONE, continuous_move = FALSE)
	return TRUE

/mob/living/simple_animal/shade/cult/Initialize(mapload)
	. = ..()
	icon_state = SSticker.cultdat?.shade_icon_state
	ADD_TRAIT(src, TRAIT_HEALS_FROM_CULT_PYLONS, INNATE_TRAIT)
	AddElement(/datum/element/simple_flying)

/mob/living/simple_animal/shade/holy
	holy = TRUE
	icon_state = "shade_angelic"

/mob/living/simple_animal/shade/sword
	faction = list("neutral")

/mob/living/simple_animal/shade/sword/Initialize(mapload)
	.=..()
	ADD_TRAIT(src, TRAIT_GODMODE, INNATE_TRAIT)

/mob/living/simple_animal/shade/talisman
	faction = list("neutral")
	tts_seed = "Alextraza_echo"
	nightvision = 8
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	/// Weak reference to the master's mind, independent of the body it occupies.
	var/datum/weakref/master_mind_ref
	/// Healing spell owned by the spirit.
	var/datum/action/cooldown/spell/hierophant_talisman_heal/spell_heal
	/// Teleportation spell owned by the spirit.
	var/datum/action/cooldown/spell/pointed/hierophant_talisman_teleport/spell_teleport
	/// Telepathy spell owned by the spirit.
	var/datum/action/cooldown/spell/pointed/hierophant_talisman_message/spell_message

/mob/living/simple_animal/shade/talisman/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_GODMODE, INNATE_TRAIT)
	var/datum/atom_hud/medsensor = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	medsensor.show_to(src)
	spell_heal = new
	spell_teleport = new
	spell_message = new

/mob/living/simple_animal/shade/talisman/Destroy()
	QDEL_NULL(spell_heal)
	QDEL_NULL(spell_teleport)
	QDEL_NULL(spell_message)
	master_mind_ref = null
	return ..()

/// Binds the spirit to the mind currently occupying new_master. Returns FALSE without changing the existing binding if invalid.
/mob/living/simple_animal/shade/talisman/proc/set_master(mob/living/new_master)
	if(!ishuman(new_master) || QDELETED(new_master) || QDELETED(new_master.mind) || new_master.mind.current != new_master)
		return FALSE
	master_mind_ref = WEAKREF(new_master.mind)
	return TRUE

/// Returns the bound mind's current human body, including a corpse, or null if unavailable.
/mob/living/simple_animal/shade/talisman/proc/get_master_mob()
	var/datum/mind/master_mind = master_mind_ref?.resolve()
	var/mob/living/carbon/human/master_mob = master_mind?.current
	if(!ishuman(master_mob) || QDELETED(master_mob) || master_mob.mind != master_mind)
		return null
	return master_mob

/// Grants the talisman spells to the spirit. Called once a player possesses it, so the buttons land on their hud.
/mob/living/simple_animal/shade/talisman/proc/grant_talisman_spells()
	AddSpell(spell_heal)
	AddSpell(spell_teleport)
	AddSpell(spell_message)

/// Returns TRUE if the talisman is worn on the master's uniform slot.
/mob/living/simple_animal/shade/talisman/proc/talisman_worn_by_master()
	var/mob/living/carbon/human/master_mob = get_master_mob()
	if(!master_mob)
		return FALSE
	var/obj/item/clothing/accessory/necklace/hierophant_talisman/talisman = loc
	if(!istype(talisman))
		return FALSE
	return talisman.has_suit && master_mob.w_uniform == talisman.has_suit
