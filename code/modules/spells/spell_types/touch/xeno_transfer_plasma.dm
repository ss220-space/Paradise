/datum/action/cooldown/spell/touch/transfer_plasma
	name = "Передача плазмы"
	desc = "Передать плазму другому ксеноморфу."
	hand_path = /obj/item/melee/touch_attack/transfer_plasma
	button_icon_state = "alien_transfer"
	background_icon_state = "bg_alien"
	active_background_icon_state = "bg_alien"
	background_icon_state_active = "bg_alien"
	invocation_type = INVOCATION_NONE
	invocation = ""
	draw_message = span_noticealien_alt("Вы срыгиваете немного плазмы в руку и готовитесь её передать.")
	drop_message = span_noticealien_alt("Вы решаете пока не тратить плазму...")
	spell_requirements = NONE
	check_flags = AB_CHECK_CONSCIOUS
	var/plasma_amount

/datum/action/cooldown/spell/touch/transfer_plasma/create_new_handler()
	var/datum/spell_handler/alien/handler = new(src)
	return handler

/datum/action/cooldown/spell/touch/transfer_plasma/is_valid_target(atom/cast_on)
	if(!..() || !iscarbon(cast_on))
		return FALSE
	var/mob/living/carbon/carbon_cast = cast_on
	return !!carbon_cast.get_int_organ(/obj/item/organ/internal/xenos/plasmavessel)

/datum/action/cooldown/spell/touch/transfer_plasma/PreActivate(atom/target)
	var/mob/living/carbon/user = owner
	if(!user)
		return
	plasma_amount = tgui_input_number(user, "Количество:", "Сколько плазмы передать?")
	if(!plasma_amount)
		return
	plasma_amount = abs(round(plasma_amount))
	if(!plasma_amount)
		return
	if(user.get_plasma() < plasma_amount)
		to_chat(owner, span_warning("У вас нет столько плазмы!"))
		return
	return ..()

/datum/action/cooldown/spell/touch/transfer_plasma/cast_on_hand_hit(obj/item/melee/touch_attack/hand, atom/victim, mob/living/carbon/caster)
	if(!iscarbon(victim))
		return FALSE
	var/mob/living/carbon/transfering_to = victim
	if(!transfering_to.get_int_organ(/obj/item/organ/internal/xenos/plasmavessel))
		to_chat(caster, span_warning("[DECLENT_RU_CAP(transfering_to, NOMINATIVE)] не может принимать плазму!"))
		return FALSE
	if(caster.get_plasma() < plasma_amount)
		to_chat(caster, span_warning("У вас нет столько плазмы!"))
		return FALSE
	caster.adjust_alien_plasma(-plasma_amount)
	transfering_to.adjust_alien_plasma(plasma_amount)
	to_chat(caster, span_noticealien("Вы передали [plasma_amount] плазм[DECL_U_Y_Y(plasma_amount)]. Получатель: [transfering_to.declent_ru(NOMINATIVE)]."))
	to_chat(transfering_to, span_noticealien("[DECLENT_RU_CAP(caster, NOMINATIVE)] передал вам [plasma_amount] плазм[DECL_U_Y_Y(plasma_amount)]!"))
	plasma_amount = 0
	return TRUE

/datum/action/cooldown/spell/touch/transfer_plasma/on_hand_dropped(datum/source, mob/living/dropper)
	plasma_amount = 0
	return ..()

/obj/item/melee/touch_attack/transfer_plasma
	name = "Передача плазмы"
	desc = "Передать плазму другому ксеноморфу."
	icon_state = "alien_transfer"

/obj/item/melee/touch_attack/transfer_plasma/Initialize(mapload, datum/action/cooldown/spell/spell)
	. = ..()
	var/datum/action/cooldown/spell/touch/transfer_plasma/transfer_spell = spell_which_made_us?.resolve()
	if(transfer_spell)
		name = "[initial(name)] ([(transfer_spell.plasma_amount)])"
		update_appearance(UPDATE_NAME)
