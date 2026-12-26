/obj/item/ammo_box/magazine/internal/bow
	name = "bow internal magazine"
	ammo_type = /obj/item/ammo_casing/caseless/arrow
	caliber = CALIBER_ARROW
	max_ammo = 1
	start_empty = TRUE
	replacing_sound = list(
		'sound/weapons/bows/arrow_insert1.ogg',
		'sound/weapons/bows/arrow_insert2.ogg',
	)
	remove_sound = list(
		'sound/weapons/bows/arrow_remove1.ogg',
		'sound/weapons/bows/arrow_remove2.ogg',
	)
	insert_sound = list(
		'sound/weapons/bows/arrow_insert1.ogg',
		'sound/weapons/bows/arrow_insert2.ogg',
	)
	load_sound = list(
		'sound/weapons/bows/arrow_remove1.ogg',
		'sound/weapons/bows/arrow_remove2.ogg',
	) //all these sounds are too good to be true

/obj/item/ammo_box/magazine/internal/bow/magmite
	name = "magmite bow internal magazine"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/gibtonite_arrow
	caliber = CALIBER_GIBTONITE_ARROW
