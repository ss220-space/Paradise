/obj/item/key
	name = "key"
	desc = "A small grey key."
	icon = 'icons/obj/vehicles/vehicles.dmi'
	icon_state = "key"
	w_class = WEIGHT_CLASS_TINY

/obj/item/key/atv
	name = "ATV key"
	desc = "A small grey key for starting and operating ATVs."

/obj/item/key/ambulance
	name = "ambulance key"
	desc = "A keyring with a small steel key, and tag with a red cross on it."
	icon_state = "keydoc"

/obj/item/key/janitor
	gender = MALE
	desc = "Маленький стальной ключ на кольце. На розовом брелоке надпись: \"Кискомобиль\"."
	icon_state = "keyjanitor"

/obj/item/key/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "ключ от уборочной машины",
		GENITIVE = "ключа от уборочной машины",
		DATIVE = "ключу от уборочной машины",
		ACCUSATIVE = "ключ от уборочной машины",
		INSTRUMENTAL = "ключом от уборочной машины",
		PREPOSITIONAL = "ключе от уборочной машины",
	)

/obj/item/key/janitor/Initialize(mapload)
	. = ..()
	GLOB.janitorial_equipment += src

/obj/item/key/janitor/Destroy()
	GLOB.janitorial_equipment -= src
	return ..()

/obj/item/key/security
	desc = "A keyring with a small steel key, and a rubber stun baton accessory."
	icon_state = "keysec"

/obj/item/key/snowmobile
	name = "snowmobile key"
	desc = "A keyring with a small steel key, and tag with a red cross on it; clearly it's not implying you're going to the hospital for this..."

/obj/item/key/motorbike
	name = "motorbike key"
	desc = "A small steel key for starting and operating motorbikes."

	icon_state = "keydoc" //get a better icon, sometime

/obj/item/key/motorbike/get_ru_names()
	return alist(
		NOMINATIVE = "ключ от мотоцикла",
		GENITIVE = "ключа от мотоцикла",
		DATIVE = "ключу от мотоцикла",
		ACCUSATIVE = "ключ от мотоцикла",
		INSTRUMENTAL = "ключом от мотоцикла",
		PREPOSITIONAL = "ключе от мотоцикла",
	)
