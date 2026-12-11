// MARK: Magnetic spear
/obj/projectile/bullet/reusable/magspear
	name = "magnetic spear"
	desc = "БЕЛЫЙ КИТ, СВЯТОЙ ГРААЛЬ!"
	damage = 30 //takes 3 spears to kill a mega carp, one to kill a normal carp
	hitsound = 'sound/weapons/pierce.ogg'
	icon_state = "magspear"
	ammo_type = /obj/item/ammo_casing/caseless/magspear

/obj/projectile/bullet/reusable/magspear/get_ru_names()
	return alist(
		NOMINATIVE = "магнитное копье",
		GENITIVE = "магнитного копья",
		DATIVE = "магнитному копью",
		ACCUSATIVE = "магнитное копье",
		INSTRUMENTAL = "магнитным копьем",
		PREPOSITIONAL = "магнитном копье",
	)

// MARK: Gauss rifle
/obj/projectile/bullet/gauss
	name = "metal ball"
	icon_state = "gauss"
	speed = 0.4
	damage = 25
	armour_penetration = 5
	ricochet_chance = 25

/obj/projectile/bullet/gauss/get_ru_names()
	return alist(
		NOMINATIVE = "стальной шарик",
		GENITIVE = "стального шарика",
		DATIVE = "стальному шарику",
		ACCUSATIVE = "стальной шарик",
		INSTRUMENTAL = "стальным шариком",
		PREPOSITIONAL = "стальном шарике",
	)

/obj/projectile/bullet/gauss/burst
	icon_state = "gaussweak"
	damage = 8
	armour_penetration = 0
	ricochets_max = 3
	ricochet_chance = 50
