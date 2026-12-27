/obj/item/clothing/shoes/magboots
	desc = "Магбутсы для работы в открытом космосе. Помогают удерживаться на поверхности."
	name = "magboots"
	icon_state = "magboots0"
	origin_tech = "materials=3;magnets=4;engineering=4"
	base_icon_state = "magboots"
	actions_types = list(/datum/action/item_action/toggle)
	strip_delay = 70
	put_on_delay = 70
	resistance_flags = FIRE_PROOF
	pickup_sound = 'sound/items/handling/pickup/boots_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/boots_drop.ogg'
	/// Fluff name for our magpulse system.
	var/magpulse_name = "магнитную систему сцепления"
	/// Whether the magpulse system is active
	var/magpulse = FALSE
	/// Slowdown applied when magpulse is inactive.
	var/slowdown_passive = SHOES_SLOWDOWN
	/// Slowdown applied when magpulse is active. This is added onto slowdown_passive
	var/slowdown_active = 2
	/// A list of traits we apply when we get activated
	var/list/active_traits = list(TRAIT_NEGATES_GRAVITY, TRAIT_NO_SLIP_WATER, TRAIT_NO_SLIP_SLIDE)

/// Returns magboot case forms for the default name and defers differently named variants to the parent lookup.
/obj/item/clothing/shoes/magboots/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/magboots::name)
		return ..()
	return alist(
		NOMINATIVE = "магбутсы",
		GENITIVE = "магбутсов",
		DATIVE = "магбутсам",
		ACCUSATIVE = "магбутсы",
		INSTRUMENTAL = "магбутсами",
		PREPOSITIONAL = "магбутсах",
	)

/obj/item/clothing/shoes/magboots/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Переключить [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/shoes/magboots/atmos
	desc = "Модель магбутсов для работы в условиях сильных порывов космического ветра."
	name = "atmospheric magboots"
	icon_state = "atmosmagboots0"
	base_icon_state = "atmosmagboots"
	active_traits = list(TRAIT_NEGATES_GRAVITY, TRAIT_NO_SLIP_WATER, TRAIT_NO_SLIP_SLIDE, TRAIT_GUSTPROTECTION)

/obj/item/clothing/shoes/magboots/atmos/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/magboots/atmos::name)
		return ..()
	return alist(
		NOMINATIVE = "магбутсы атмосферного техника",
		GENITIVE = "магбутсов атмосферного техника",
		DATIVE = "магбутсам атмосферного техника",
		ACCUSATIVE = "магбутсы атмосферного техника",
		INSTRUMENTAL = "магбутсами атмосферного техника",
		PREPOSITIONAL = "магбутсах атмосферного техника",
	)

/obj/item/clothing/shoes/magboots/security
	name = "combat magboots"
	desc = "Магбутсы службы безопасности \"Нанотрейзен\" для работы в открытом космосе."
	icon_state = "cmagboots0"
	base_icon_state = "cmagboots"
	armor = list(MELEE = 30, BULLET = 20, LASER = 25, ENERGY = 25, BOMB = 60, BIO = 30, FIRE = 90, ACID = 50)
	slowdown_active = 1

/obj/item/clothing/shoes/magboots/security/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/magboots/security::name)
		return ..()
	return alist(
		NOMINATIVE = "боевые магбутсы",
		GENITIVE = "боевых магбутсов",
		DATIVE = "боевым магбутсам",
		ACCUSATIVE = "боевые магбутсы",
		INSTRUMENTAL = "боевыми магбутсами",
		PREPOSITIONAL = "боевых магбутсах",
	)

/obj/item/clothing/shoes/magboots/security/captain
	name = "captain's greaves"
	desc = "Декоративные поножи старинного образца с системой сцепления."
	icon_state = "capboots0"
	base_icon_state = "capboots"
	magpulse_name = "фиксирующие шипы"
	slowdown_active = 2

/obj/item/clothing/shoes/magboots/security/captain/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/magboots/security/captain::name)
		return ..()
	return alist(
		NOMINATIVE = "поножи капитана",
		GENITIVE = "поножей капитана",
		DATIVE = "поножам капитана",
		ACCUSATIVE = "поножи капитана",
		INSTRUMENTAL = "поножами капитана",
		PREPOSITIONAL = "поножах капитана",
	)

/obj/item/clothing/shoes/magboots/update_icon_state()
	icon_state = "[base_icon_state][magpulse]"

/obj/item/clothing/shoes/magboots/attack_self(mob/user)
	toggle_magpulse(user)

/obj/item/clothing/shoes/magboots/dropped(mob/living/user, slot, silent)
	. = ..()
	if(!ishuman(user) || slot != ITEM_SLOT_FEET)
		return .

	if(!magpulse)
		return

	toggle_magpulse(user, silent = TRUE)

/obj/item/clothing/shoes/magboots/proc/toggle_magpulse(mob/user, silent = FALSE)
	magpulse = !magpulse
	if(magpulse)
		START_PROCESSING(SSobj, src) //Gravboots
		attach_clothing_traits(active_traits)
		slowdown = slowdown_active
	else
		STOP_PROCESSING(SSobj, src)
		detach_clothing_traits(active_traits)
		slowdown = slowdown_passive
	update_icon(UPDATE_ICON_STATE)
	if(!silent)
		to_chat(user, "Вы [magpulse ? "включаете" : "выключаете"] [magpulse_name].")
	update_equipped_item()

/obj/item/clothing/shoes/magboots/examine(mob/user)
	. = ..()
	. += span_notice("Сцепление с поверхностью: [magpulse ? "включено" : "выключено"].")

/obj/item/clothing/shoes/magboots/advance
	desc = "Улучшенная модель магбутсов с облегчённым магнитным притяжением."
	name = "advanced magboots"
	icon_state = "advmag0"
	base_icon_state = "advmag"
	active_traits = list(TRAIT_NEGATES_GRAVITY, TRAIT_NO_SLIP_WATER, TRAIT_NO_SLIP_SLIDE, TRAIT_GUSTPROTECTION)
	slowdown_active = SHOES_SLOWDOWN
	origin_tech = null
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/shoes/magboots/advance/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/magboots/advance::name)
		return ..()
	return alist(
		NOMINATIVE = "улучшенные магбутсы",
		GENITIVE = "улучшенных магбутсов",
		DATIVE = "улучшенным магбутсам",
		ACCUSATIVE = "улучшенные магбутсы",
		INSTRUMENTAL = "улучшенными магбутсами",
		PREPOSITIONAL = "улучшенных магбутсах",
	)

/obj/item/clothing/shoes/magboots/advance/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/high_value_item)

/obj/item/clothing/shoes/magboots/syndie
	desc = "Магбутсы жутковатого вида. Собственность мародёров Горлекса."
	name = "blood-red magboots"
	icon_state = "syndiemag0"
	base_icon_state = "syndiemag"
	armor = list(MELEE = 40, BULLET = 30, LASER = 25, ENERGY = 25, BOMB = 50, BIO = 30, FIRE = 90, ACID = 50)
	origin_tech = "magnets=4;syndicate=2"

/obj/item/clothing/shoes/magboots/syndie/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/magboots/syndie::name)
		return ..()
	return alist(
		NOMINATIVE = "кроваво-красные магбутсы",
		GENITIVE = "кроваво-красных магбутсов",
		DATIVE = "кроваво-красным магбутсам",
		ACCUSATIVE = "кроваво-красные магбутсы",
		INSTRUMENTAL = "кроваво-красными магбутсами",
		PREPOSITIONAL = "кроваво-красных магбутсах",
	)

/obj/item/clothing/shoes/magboots/syndie/advance //For the Syndicate Strike Team and Nuclear operative
	desc = "Облегчённая модель магбутсов мародёров Горлекса."
	name = "advanced blood-red magboots"
	icon_state = "advsyndiemag0"
	base_icon_state = "advsyndiemag"
	slowdown_active = SHOES_SLOWDOWN
	active_traits = list(TRAIT_NEGATES_GRAVITY, TRAIT_NO_SLIP_ALL, TRAIT_NO_SLIP_SLIDE, TRAIT_GUSTPROTECTION)

/obj/item/clothing/shoes/magboots/syndie/advance/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/magboots/syndie/advance::name)
		return ..()
	return alist(
		NOMINATIVE = "улучшенные кроваво-красные магбутсы",
		GENITIVE = "улучшенных кроваво-красных магбутсов",
		DATIVE = "улучшенным кроваво-красным магбутсам",
		ACCUSATIVE = "улучшенные кроваво-красные магбутсы",
		INSTRUMENTAL = "улучшенными кроваво-красными магбутсами",
		PREPOSITIONAL = "улучшенных кроваво-красных магбутсах",
	)

/obj/item/clothing/shoes/magboots/clown
	name = "clown shoes"
	desc = "Это обычные башмаки клоуна. Чёрт возьми, они такие огромные! Сбоку мигает красная лампочка."
	icon_state = "clownmag0"
	base_icon_state = "clownmag"
	item_state = "clown_shoes"
	slowdown = SHOES_SLOWDOWN + 1
	slowdown_active = SHOES_SLOWDOWN + 1
	slowdown_passive = SHOES_SLOWDOWN + 1
	magpulse_name = "хонковую систему сцепления"
	item_color = "clown"
	origin_tech = "magnets=4;syndicate=2"
	pickup_sound = 'sound/items/handling/pickup/shoes_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/shoes_drop.ogg'
	var/enabled_waddle = TRUE

/obj/item/clothing/shoes/magboots/clown/get_ru_names()
	return alist(
		NOMINATIVE = "клоунские башмаки",
		GENITIVE = "клоунских башмаков",
		DATIVE = "клоунским башмакам",
		ACCUSATIVE = "клоунские башмаки",
		INSTRUMENTAL = "клоунскими башмаками",
		PREPOSITIONAL = "клоунских башмаках",
	)

/obj/item/clothing/shoes/magboots/clown/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/effects/clownstep1.ogg', 'sound/effects/clownstep2.ogg'), 50, falloff_exponent = 20) //die off quick please

/obj/item/clothing/shoes/magboots/clown/equipped(mob/user, slot, initial)
	. = ..()
	if(slot == ITEM_SLOT_FEET && enabled_waddle)
		user.AddElement(/datum/element/waddling)

/obj/item/clothing/shoes/magboots/clown/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	if(slot == ITEM_SLOT_FEET && enabled_waddle)
		user.RemoveElement(/datum/element/waddling)

/obj/item/clothing/shoes/magboots/clown/CtrlClick(mob/living/user)
	if(!isliving(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	if(user.get_active_hand() != src)
		balloon_alert(user, "нужно держать в руках!")
		return
	if(!enabled_waddle)
		balloon_alert(user, "развалочка включена")
		enabled_waddle = TRUE
	else
		balloon_alert(user, "развалочка выключена")
		enabled_waddle = FALSE

/obj/item/clothing/shoes/magboots/wizard //bundled with the wiz hardsuit
	name = "boots of gripping"
	desc = "Волшебные ботинки, помогающие удерживаться на поверхности."
	icon_state = "wizmag0"
	base_icon_state = "wizmag"
	slowdown_active = SHOES_SLOWDOWN //wiz hardsuit already slows you down, no need to double it
	magpulse_name = "способность сцепления"
	magical = TRUE
	light_system = OVERLAY_LIGHT
	light_on = FALSE
	light_range = 2
	clothing_flags = CASTING_CLOTHES

/obj/item/clothing/shoes/magboots/wizard/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/magboots/wizard::name)
		return ..()
	return alist(
		NOMINATIVE = "ботинки сцепления",
		GENITIVE = "ботинок сцепления",
		DATIVE = "ботинкам сцепления",
		ACCUSATIVE = "ботинки сцепления",
		INSTRUMENTAL = "ботинками сцепления",
		PREPOSITIONAL = "ботинках сцепления",
	)

/obj/item/clothing/shoes/magboots/wizard/toggle_magpulse(mob/user, silent = FALSE)
	if(!user || !user.mind)
		return

	if(user.mind in SSticker.mode.wizards)
		if(magpulse) //faint blue light when shoes are turned on gives a reason to turn them off when not needed in maint
			set_light_on(FALSE)
		else
			set_light_on(TRUE)
		..()
		return

	if(!silent)
		to_chat(user, span_notice("Вы касаетесь самоцвета на обуви. Ничего не происходит."))
