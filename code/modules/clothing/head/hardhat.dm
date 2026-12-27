
/obj/item/clothing/head/hardhat
	name = "yellow hard hat"
	gender = FEMALE
	desc = "Защитная каска для опасных условий работы, оснащённая встроенным фонарём."
	icon_state = "hardhat0_yellow"
	item_state = "hardhat0_yellow"
	var/on = FALSE
	light_on = FALSE
	light_range = 4
	light_system = OVERLAY_LIGHT_DIRECTIONAL
	item_color = "yellow" //Determines used sprites: hardhat[on]_[color] and hardhat[on]_[color]2 (lying down sprite)
	armor = list(MELEE = 15, BULLET = 5, LASER = 20, ENERGY = 10, BOMB = 20, BIO = 10, FIRE = 100, ACID = 50)
	clothing_flags = parent_type::clothing_flags|STACKABLE_HELMET_EXEMPT
	resistance_flags = FIRE_PROOF
	dog_fashion = /datum/dog_fashion/head/hardhat
	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/hardhat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/hardhat::name)
		return alist()
	return alist(
		NOMINATIVE = "жёлтая каска",
		GENITIVE = "жёлтой каски",
		DATIVE = "жёлтой каске",
		ACCUSATIVE = "жёлтую каску",
		INSTRUMENTAL = "жёлтой каской",
		PREPOSITIONAL = "жёлтой каске",
	)

/obj/item/clothing/head/hardhat/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Переключить фонарик")

/obj/item/clothing/head/hardhat/attack_self()
	toggle_helmet_light()

/obj/item/clothing/head/hardhat/proc/toggle_helmet_light()
	on = !on
	if(on)
		turn_on()
	else
		turn_off()
	update_icon(UPDATE_ICON_STATE)

/obj/item/clothing/head/hardhat/update_icon_state()
	icon_state = "hardhat[on]_[item_color]"
	item_state = "hardhat[on]_[item_color]"
	update_equipped_item(update_speedmods = FALSE)

/obj/item/clothing/head/hardhat/proc/turn_on()
	set_light_on(TRUE)

/obj/item/clothing/head/hardhat/proc/turn_off()
	set_light_on(FALSE)

/obj/item/clothing/head/hardhat/emp_act(severity)
	. = ..()
	extinguish_light()

/obj/item/clothing/head/hardhat/extinguish_light(force = FALSE)
	if(on)
		on = FALSE
		turn_off()
		update_icon()
		visible_message(span_danger("Встроенный фонарь [declent_ru(GENITIVE)] меркнет и гаснет."))

/obj/item/clothing/head/hardhat/orange
	name = "orange hard hat"
	icon_state = "hardhat0_orange"
	item_state = "hardhat0_orange"
	item_color = "orange"
	dog_fashion = null

/obj/item/clothing/head/hardhat/orange/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/hardhat/orange::name)
		return alist()
	return alist(
		NOMINATIVE = "оранжевая каска",
		GENITIVE = "оранжевой каски",
		DATIVE = "оранжевой каске",
		ACCUSATIVE = "оранжевую каску",
		INSTRUMENTAL = "оранжевой каской",
		PREPOSITIONAL = "оранжевой каске",
	)

/obj/item/clothing/head/hardhat/red
	name = "red hard hat"
	gender = MALE
	desc = "Защитный шлем красного цвета со встроенным фонарём. Предназначен для работы в условиях высоких температур."
	icon_state = "hardhat0_red"
	item_state = "hardhat0_red"
	item_color = "red"
	dog_fashion = null
	name = "firefighter helmet"
	clothing_flags = STOPSPRESSUREDAMAGE
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_HELM_MAX_TEMP_PROTECT
	cold_protection = HEAD
	min_cold_protection_temperature = FIRE_HELM_MIN_TEMP_PROTECT

/obj/item/clothing/head/hardhat/red/get_ru_names()
	return alist(
		NOMINATIVE = "шлем пожарного",
		GENITIVE = "шлема пожарного",
		DATIVE = "шлему пожарного",
		ACCUSATIVE = "шлем пожарного",
		INSTRUMENTAL = "шлемом пожарного",
		PREPOSITIONAL = "шлеме пожарного",
	)

/obj/item/clothing/head/hardhat/white
	name = "white hard hat"
	icon_state = "hardhat0_white"
	item_state = "hardhat0_white"
	item_color = "white"
	clothing_flags = STOPSPRESSUREDAMAGE
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_HELM_MAX_TEMP_PROTECT
	cold_protection = HEAD
	min_cold_protection_temperature = FIRE_HELM_MIN_TEMP_PROTECT

/obj/item/clothing/head/hardhat/white/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/hardhat/white::name)
		return alist()
	return alist(
		NOMINATIVE = "белая каска",
		GENITIVE = "белой каски",
		DATIVE = "белой каске",
		ACCUSATIVE = "белую каску",
		INSTRUMENTAL = "белой каской",
		PREPOSITIONAL = "белой каске",
	)

/obj/item/clothing/head/hardhat/dblue
	name = "dark blue hard hat"
	icon_state = "hardhat0_dblue"
	item_state = "hardhat0_dblue"
	item_color = "dblue"
	dog_fashion = null

/obj/item/clothing/head/hardhat/dblue/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/hardhat/dblue::name)
		return alist()
	return alist(
		NOMINATIVE = "тёмно-синяя каска",
		GENITIVE = "тёмно-синей каски",
		DATIVE = "тёмно-синей каске",
		ACCUSATIVE = "тёмно-синюю каску",
		INSTRUMENTAL = "тёмно-синей каской",
		PREPOSITIONAL = "тёмно-синей каске",
	)

/obj/item/clothing/head/hardhat/atmos
	icon_state = "hardhat0_atmos"
	item_state = "hardhat0_atmos"
	item_color = "atmos"
	name = "atmospheric technician's firefighting helmet"
	gender = MALE
	desc = "Шлем пожарного, который помогает сохранять голову холодной даже при высокой температуре."
	clothing_flags = STOPSPRESSUREDAMAGE
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	cold_protection = HEAD
	min_cold_protection_temperature = FIRE_HELM_MIN_TEMP_PROTECT
	dog_fashion = null
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/hardhat/atmos/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/hardhat/atmos::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем атмосферного техника",
		GENITIVE = "шлема атмосферного техника",
		DATIVE = "шлему атмосферного техника",
		ACCUSATIVE = "шлем атмосферного техника",
		INSTRUMENTAL = "шлемом атмосферного техника",
		PREPOSITIONAL = "шлеме атмосферного техника",
	)
