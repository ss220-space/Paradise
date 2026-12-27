/mob/living/simple_animal/pet
	icon = 'icons/mob/pets.dmi'
	mob_size = MOB_SIZE_SMALL
	blood_volume = BLOOD_VOLUME_NORMAL
	can_collar = TRUE
	attacktext = "кусает"
	attack_sound = 'sound/weapons/bite.ogg'

/mob/living/simple_animal/pet/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/newspaper))
		add_fingerprint(user)
		if(stat != CONSCIOUS)
			to_chat(user, span_warning("У [declent_ru(GENITIVE)] проблемы со здоровьем."))
			return ATTACK_CHAIN_PROCEED
		user.do_attack_animation(src)
		playsound(loc, 'sound/items/handling/drop/paper_drop.ogg', 100, TRUE)
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] шлёпа[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] свёрнутой газетой по носу."),
			span_notice("Вы шлёпаете [declent_ru(ACCUSATIVE)] свёрнутой газетой по носу."),
		)
		spin(12, 1)
		return ATTACK_CHAIN_PROCEED

	return ..()

