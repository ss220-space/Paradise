// MARK: 9mm
/obj/projectile/bullet/weakbullet3
	causes_puncture = TRUE
	damage = 23
	ricochet_chance = 10
	kinetic_force = 390
	armour_penetration = 22

/obj/projectile/bullet/toxinbullet
	damage = 15
	armour_penetration = 10
	kinetic_force = 270
	damage_type = TOX

/obj/projectile/bullet/incendiary/firebullet
	damage = 10
	armour_penetration = 10
	kinetic_force = 270

/obj/projectile/bullet/armourpiercing
	causes_puncture = TRUE
	damage = 18
	armour_penetration = 41
	kinetic_force = 390

/obj/projectile/bullet/weakbullet4
	name = "rubber bullet"
	damage = 5
	kinetic_force = 5
	stamina = 30
	icon_state = "bullet-r"
	ricochet_chance = 20

// MARK: 10mm
/obj/projectile/bullet/midbullet3
	causes_puncture = TRUE
	damage = 33
	ricochet_chance = 10
	kinetic_force = 450
	armour_penetration = 30

/obj/projectile/bullet/midbullet3/hp
	kinetic_force = 50
	damage = 50
	armour_penetration = -50
	ricochets_max = 0

/obj/projectile/bullet/midbullet3/hp/on_hit(atom/target, blocked, hit_zone)
	if(..(target, blocked))
		var/mob/living/target_mob = target
		target_mob.Slowed(2 SECONDS, 2)

/obj/projectile/bullet/midbullet3/ap
	damage = 27
	armour_penetration = 40


/obj/projectile/bullet/midbullet3/fire
	immolate = 1

// MARK: .40 N&R
/obj/projectile/bullet/weakbullet3/fortynr
	damage = 28
	stamina = 20
	armour_penetration = 30
	kinetic_force = 520

/obj/projectile/bullet/weakbullet3/fortynr/get_ru_names()
	return alist(
		NOMINATIVE = "пуля",
		GENITIVE = "пули",
		DATIVE = "пуле",
		ACCUSATIVE = "пулю",
		INSTRUMENTAL = "пулей",
		PREPOSITIONAL = "пуле",
	)

/obj/projectile/bullet/weakbullet4/get_ru_names()
	return alist(
		NOMINATIVE = "резиновая пуля",
		GENITIVE = "резиновой пули",
		DATIVE = "резиновой пуле",
		ACCUSATIVE = "резиновую пулю",
		INSTRUMENTAL = "резиновой пулей",
		PREPOSITIONAL = "резиновой пуле",
	)

// MARK: .45
/obj/projectile/bullet/midbullet
	causes_puncture = TRUE
	damage = 23
	stamina = 33 //four rounds from the c20r knocks people down
	armour_penetration = 30
	kinetic_force = 690

/obj/projectile/bullet/midbullet_AC2S
	causes_puncture = TRUE
	damage = 23
	stamina = 40 //three rounds from the AC 2 Special knocks people down
	armour_penetration = 45
	kinetic_force = 880

/obj/projectile/bullet/midbullet_r
	damage = 5
	kinetic_force = 5
	stamina = 33 //Still four rounds to knock people down
	ricochet_chance = 20

// MARK: .45 N&R
/obj/projectile/bullet/weakbullet4/c45nr
	causes_puncture = TRUE
	name = "45 N&R"
	damage = 15
	kinetic_force = 15
	stamina = 10
	ricochet_chance = 10

// MARK: .45 Colt
/obj/projectile/bullet/c45colt
	causes_puncture = TRUE
	damage = 26
	armour_penetration = 32
	kinetic_force = 530

/obj/projectile/bullet/c45colt/hp
	kinetic_force = 35
	damage = 35
	armour_penetration = -50

/obj/projectile/bullet/c45colt/ap
	damage = 18
	armour_penetration = 40

/obj/projectile/bullet/rubber45colt
	name = "rubber bullet"
	damage = 5
	kinetic_force = 5
	stamina = 33
	icon_state = "bullet-r"
	ricochet_chance = 20

//MARK: 12.7x55
/obj/projectile/bullet/c12_dot_7X55
	causes_puncture = TRUE
	damage = 75
	ricochet_chance = 33
	speed = 1
	kinetic_force = 1630
	armour_penetration = 40


// MARK: .50AE
/obj/projectile/bullet/desert_eagle
	causes_puncture = TRUE
	stamina = 33
	ricochet_chance = 10
	kinetic_force = 1420
	armour_penetration = 34

// MARK: 7.62x25mm
/obj/projectile/bullet/ftt762
	causes_puncture = TRUE
	name = "Fusty FMJ 7.62x25mm TT bullet"
	damage = 9
	stamina = 1
	armour_penetration = 15
	ricochet_chance = 10
	kinetic_force = 170

/obj/projectile/bullet/ftt762/get_ru_names()
	return alist(
		NOMINATIVE = "старая пуля FMJ 7,62x25 мм TT",
		GENITIVE = "старой пули FMJ 7,62x25 мм TT",
		DATIVE = "старой пуле FMJ 7,62x25 мм TT",
		ACCUSATIVE = "старую пулю FMJ 7,62x25 мм TT",
		INSTRUMENTAL = "старой пулей FMJ 7,62x25 мм TT",
		PREPOSITIONAL = "старой пуле FMJ 7,62x25 мм TT",
	)
