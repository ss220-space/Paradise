/obj/item/twohanded/staff
	name = "wizards staff"
	gender = MALE
	desc = "Судя по всему, посох волшебника."
	icon = 'icons/obj/wizard.dmi'
	icon_state = "staff"
	force = 3.0
	throwforce = 5.0
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	armour_penetration = 100
	attack_verb = list("огрел", "проучил")
	resistance_flags = FLAMMABLE

/// Accept the initial or canonical localized name, but keep unrelated custom names intact.
/obj/item/twohanded/staff/get_ru_names_cached()
	var/alist/names = ..()
	if(name != initial(name) && (!length(names) || name != names[NOMINATIVE]))
		return null
	return names

/// Only use generic declensions for types keeping this initial name; named variants keep their own names.
/obj/item/twohanded/staff/get_ru_names()
	if(initial(name) != /obj/item/twohanded/staff::name)
		return alist()
	return alist(
		NOMINATIVE = "посох волшебника",
		GENITIVE = "посоха волшебника",
		DATIVE = "посоху волшебника",
		ACCUSATIVE = "посох волшебника",
		INSTRUMENTAL = "посохом волшебника",
		PREPOSITIONAL = "посохе волшебника",
	)

/obj/item/twohanded/staff/broom
	name = "broom"
	gender = NEUTER
	desc = "Подходит и для уборки, и для полётов в ночи со зловещим хохотом. Чёрная кошка в комплект не входит."
	icon_state = "broom"
	item_state = "broom0"

/// Only use generic declensions for types keeping this initial name; named variants keep their own names.
/obj/item/twohanded/staff/broom/get_ru_names()
	if(initial(name) != /obj/item/twohanded/staff/broom::name)
		return alist()
	return alist(
		NOMINATIVE = "ведьмино помело",
		GENITIVE = "ведьминого помела",
		DATIVE = "ведьминому помелу",
		ACCUSATIVE = "ведьмино помело",
		INSTRUMENTAL = "ведьминым помелом",
		PREPOSITIONAL = "ведьмином помеле",
	)

/obj/item/twohanded/staff/broom/update_icon_state()
	item_state = "[initial(icon_state)][HAS_TRAIT(src, TRAIT_WIELDED)]"
	update_equipped_item(update_speedmods = FALSE)

/obj/item/twohanded/staff/broom/wield(obj/item/source, mob/living/carbon/user)
	force =  5
	attack_verb = list("огрел", "ударил", "пихнул")
	if(!user)
		return

	update_icon(UPDATE_ICON_STATE)
	if(user.mind && (user.mind in SSticker.mode.wizards))
		ADD_TRAIT(user, TRAIT_MOVE_FLYING, ITEM_BROOM_TRAIT)
		user.say("QUID 'ITCH")

	to_chat(user, span_notice("Вы зажимаете [declent_ru(ACCUSATIVE)] между ног."))

/obj/item/twohanded/staff/broom/unwield(obj/item/source, mob/living/carbon/user)
	force = 3
	attack_verb = list("огрел", "ударил")
	if(!user)
		return
	update_icon(UPDATE_ICON_STATE)
	REMOVE_TRAIT(user, TRAIT_MOVE_FLYING, ITEM_BROOM_TRAIT)

/obj/item/twohanded/staff/broom/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/clothing/mask/horsehead))
		if(loc == user && !user.can_unEquip(src))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		var/obj/item/twohanded/staff/broom/horsebroom/broom = new(drop_location())
		broom.add_fingerprint(user)
		qdel(I)
		qdel(src)
		user.put_in_hands(broom, ignore_anim = FALSE)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/twohanded/staff/broom/horsebroom
	name = "broomstick horse"
	desc = "Saddle up!"
	icon_state = "horsebroom"
	item_state = "horsebroom0"
