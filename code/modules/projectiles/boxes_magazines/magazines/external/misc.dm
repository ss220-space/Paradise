// MARK: .75 Gyro pistol
/obj/item/ammo_box/magazine/m75
	gun_name = "ракетного пистолета"
	icon_state = "75"
	ammo_type = /obj/item/ammo_casing/caseless/a75
	caliber = CALIBER_DOT_75
	multiple_sprites = 2
	max_ammo = 8

// MARK: Gauss rifle
/obj/item/ammo_box/magazine/gauss
	name = "gauss rifle magazine"
	desc = "Съёмный магазин для гаусс-винтовки."
	gun_name = "гаусс-винтовки"
	icon_state = "gaussmag"
	ammo_type = /obj/item/ammo_casing/gauss
	caliber = CALIBER_GAUSS
	max_ammo = 50
	w_class = WEIGHT_CLASS_SMALL

/obj/item/ammo_box/magazine/gauss/get_ru_names()
	return alist(
		NOMINATIVE = "магазин гаусс-винтовки",
		GENITIVE = "магазина гаусс-винтовки",
		DATIVE = "магазину гаусс-винтовки",
		ACCUSATIVE = "магазин гаусс-винтовки",
		INSTRUMENTAL = "магазином гаусс-винтовки",
		PREPOSITIONAL = "магазине гаусс-винтовки",
	)
