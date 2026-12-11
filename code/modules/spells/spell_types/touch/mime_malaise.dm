/datum/action/cooldown/spell/touch/mime_malaise
	name = "Мимическое недомогание"
	english_name = "Mime Malaise"
	desc = "Заклинание, популярное у магов-театралов и студентов-шутников: оно надевает на цель костюм мима, \
		оглушает, давая время поразмыслить об искусстве, и лишает дара речи. \
		Внимание: на не-магах эффект остаётся навсегда."
	hand_path = /obj/item/melee/touch_attack/mime_malaise
	school = SCHOOL_MIME
	invocation = ""
	cooldown_time = 30 SECONDS
	cooldown_reduction_per_rank = 5 SECONDS //50 deciseconds reduction per rank
	sound = null
	button_icon_state = "mime_curse"

/obj/item/melee/touch_attack/mime_malaise
	name = "mime hand"
	desc = "..."
	icon_state = "fleshtostone"
	item_state = "fleshtostone"

/datum/action/cooldown/spell/touch/mime_malaise/is_valid_target(atom/cast_on)
	if(!ishuman(cast_on))
		return FALSE
	var/mob/living/carbon/human/target = cast_on
	if(target.can_block_magic(antimagic_flags))
		return FALSE
	return TRUE

/datum/action/cooldown/spell/touch/mime_malaise/cast_on_hand_hit(obj/item/melee/touch_attack/hand, atom/victim, mob/living/carbon/caster)
	var/datum/effect_system/fluid_spread/smoke/s = new
	s.set_up(amount = 5, location = victim)
	s.start()
	var/mob/living/carbon/human/H = victim
	H.mimetouched()
	return TRUE

/mob/living/carbon/human/proc/mimetouched()
	Weaken(14 SECONDS)
	if(iswizard(src) || (mind && mind.special_role == SPECIAL_ROLE_WIZARD_APPRENTICE)) //Wizards get non-cursed mime outfit. Replace with mime robes if we add those.
		drop_item_ground(wear_mask, force = TRUE)
		drop_item_ground(w_uniform, force = TRUE)
		drop_item_ground(wear_suit, force = TRUE)
		equip_to_slot_or_del(new /obj/item/clothing/mask/gas/mime, ITEM_SLOT_MASK)
		equip_to_slot_or_del(new /obj/item/clothing/under/rank/service/mime, ITEM_SLOT_CLOTH_INNER)
		equip_to_slot_or_del(new /obj/item/clothing/suit/suspenders, ITEM_SLOT_CLOTH_OUTER)
		Silence(14 SECONDS)
	else
		qdel(wear_mask)
		qdel(w_uniform)
		qdel(wear_suit)
		equip_to_slot_or_del(new /obj/item/clothing/mask/gas/mime/nodrop, ITEM_SLOT_MASK)
		equip_to_slot_or_del(new /obj/item/clothing/under/rank/service/mime/nodrop, ITEM_SLOT_CLOTH_INNER)
		equip_to_slot_or_del(new /obj/item/clothing/suit/suspenders/nodrop, ITEM_SLOT_CLOTH_OUTER)
		force_gene_block(GLOB.muteblock, TRUE, TRUE)

