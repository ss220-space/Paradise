// MARK: 5.56x45mm
/obj/projectile/bullet/heavybullet
	causes_puncture = TRUE
	damage = 36
	kinetic_force = 744
	armour_penetration = 66

// MARK: 4.6x30mm
/obj/projectile/bullet/weakbullet3/foursix
	damage = 15
	kinetic_force = 190
	armour_penetration = 10

/obj/projectile/bullet/weakbullet3/foursix/ap
	damage = 10
	armour_penetration = 70

/obj/projectile/bullet/weakbullet3/foursix/tox
	damage = 10
	damage_type = TOX
	armour_penetration = 30

/obj/projectile/bullet/incendiary/foursix
	damage = 15
	damage_type = BURN
	armour_penetration = 10
	kinetic_force = 15

// MARK: 5.45x39mm - Fusty
/obj/projectile/bullet/f545
	causes_puncture = TRUE
	name = "Fusty FMJ 5.45 bullet"
	damage = 20
	stamina = 6
	kinetic_force = 520

/obj/projectile/bullet/f545/get_ru_names()
	return alist(
		NOMINATIVE = "старая пуля FMJ 5,45x39 мм",
		GENITIVE = "старой пули FMJ 5,45x39 мм",
		DATIVE = "старой пуле FMJ 5,45x39 мм",
		ACCUSATIVE = "старую пулю FMJ 5,45x39 мм",
		INSTRUMENTAL = "старой пулей FMJ 5,45x39 мм",
		PREPOSITIONAL = "старой пуле FMJ 5,45x39 мм",
	)
