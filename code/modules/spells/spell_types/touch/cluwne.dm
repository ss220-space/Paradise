/datum/action/cooldown/spell/touch/cluwne
	name = "Проклятие клувни"
	english_name = "Curse of the Cluwne"
	desc = "Превращает цель в толстую проклятую карикатуру клоуна."
	hand_path = /obj/item/melee/touch_attack/cluwne
	invocation = "NWOLC EGNEVER"
	school = SCHOOL_TRANSMUTATION
	sound = 'sound/misc/sadtrombone.ogg'
	cooldown_time = 1 MINUTES
	cooldown_reduction_per_rank = 10 SECONDS
	button_icon_state  = "cluwne"

/obj/item/melee/touch_attack/cluwne
	name = "cluwne touch"
	desc = "It's time to start clowning around."
	icon_state = "cluwnecurse"
	item_state = "cluwnecurse"

/datum/action/cooldown/spell/touch/cluwne/is_valid_target(atom/cast_on)
	if(!ishuman(cast_on))
		return FALSE
	var/mob/living/carbon/human/target = cast_on
	if(target.can_block_magic(antimagic_flags))
		return FALSE
	return TRUE

/datum/action/cooldown/spell/touch/cluwne/cast_on_hand_hit(obj/item/melee/touch_attack/hand, atom/victim, mob/living/carbon/caster)
	var/mob/living/carbon/human/H = victim
	if(iswizard(H))
		to_chat(caster, span_warning("The spell has no effect on [victim]."))
		return

	if(!H.mind)
		return FALSE

	if(H.mind.assigned_role != "Cluwne")
		H.makeCluwne()
	else
		H.makeAntiCluwne()
	var/datum/effect_system/fluid_spread/smoke/s = new
	s.set_up(amount = 5, location = H)
	s.start()
	return TRUE


/mob/living/carbon/human/proc/makeCluwne()
	if(!get_int_organ(/obj/item/organ/internal/brain/cluwne))
		var/obj/item/organ/internal/brain/cluwne/idiot_brain = new
		internal_organs |= idiot_brain	//Well, everything's for recursion prevention.
		idiot_brain.insert(src, special = ORGAN_MANIPULATION_NOEFFECT, make_cluwne = FALSE)
		idiot_brain.dna = dna.Clone(share_species = TRUE)
	else
		return
	to_chat(src, span_danger("You feel funny."))
	setBrainLoss(80)
	set_nutrition(9000)
	overeatduration = 9000
	Confused(60 SECONDS)
	if(mind)
		mind.assigned_role = "Cluwne"

	var/obj/item/organ/internal/honktumor/cursed/tumor = new
	tumor.insert(src)
	force_gene_block(GLOB.nervousblock, TRUE)
	rename_character(newname = "cluwne")

	drop_item_ground(w_uniform, force = TRUE)
	drop_item_ground(shoes, force = TRUE)
	drop_item_ground(gloves, force = TRUE)
	if(!istype(wear_mask, /obj/item/clothing/mask/cursedclown)) //Infinite loops otherwise
		drop_item_ground(wear_mask, force = TRUE)
	equip_to_slot_or_del(new /obj/item/clothing/under/miscellaneous/cursedclown, ITEM_SLOT_CLOTH_INNER)
	equip_to_slot_or_del(new /obj/item/clothing/gloves/cursedclown, ITEM_SLOT_GLOVES)
	equip_to_slot_or_del(new /obj/item/clothing/mask/cursedclown, ITEM_SLOT_MASK)
	equip_to_slot_or_del(new /obj/item/clothing/shoes/cursedclown, ITEM_SLOT_FEET)
	grant_mimicking()

/mob/living/carbon/human/proc/makeAntiCluwne()
	to_chat(src, span_danger("You don't feel very funny."))
	adjustBrainLoss(-120)
	set_nutrition(NUTRITION_LEVEL_STARVING)
	overeatduration = 0
	SetConfused(0)
	SetJitter(0)
	if(mind)
		mind.assigned_role = "Lawyer"

	var/obj/item/organ/internal/honktumor/cursed/tumor = get_int_organ(/obj/item/organ/internal/honktumor/cursed)
	if(tumor)
		tumor.remove(src)
	else
		force_gene_block(GLOB.comicblock, FALSE)
		force_gene_block(GLOB.clumsyblock, FALSE)
	force_gene_block(GLOB.nervousblock, FALSE)

	var/obj/item/clothing/under/U = w_uniform
	drop_item_ground(w_uniform, force = TRUE)
	if(U)
		qdel(U)

	var/obj/item/clothing/shoes/S = shoes
	drop_item_ground(shoes, force = TRUE)
	if(S)
		qdel(S)

	if(istype(wear_mask, /obj/item/clothing/mask/cursedclown))
		drop_item_ground(wear_mask, force = TRUE)

	if(istype(gloves, /obj/item/clothing/gloves/cursedclown))
		var/obj/item/clothing/gloves/G = gloves
		drop_item_ground(gloves, force = TRUE)
		qdel(G)

	equip_to_slot_or_del(new /obj/item/clothing/under/rank/procedure/lawyer/black, ITEM_SLOT_CLOTH_INNER)
	equip_to_slot_or_del(new /obj/item/clothing/shoes/color/black, ITEM_SLOT_FEET)

