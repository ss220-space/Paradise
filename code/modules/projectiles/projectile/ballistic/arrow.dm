/obj/projectile/bullet/reusable/arrow //only for wooden bow!
	name = "arrow"
	icon_state = "arrow"
	ammo_type = /obj/item/ammo_casing/caseless/arrow
	range = 10
	damage = 25
	flag = MELEE
	miss_sound = SFX_ARROW_MISS
	var/faction_bonus_damage = 13
	var/nemesis_factions = MINING_FACTIONS
	var/nemesis_faction = FALSE

/obj/projectile/bullet/reusable/arrow/get_ru_names()
	return alist(
		NOMINATIVE = "стрела",
		GENITIVE = "стрелы",
		DATIVE = "стреле",
		ACCUSATIVE = "стрелу",
		INSTRUMENTAL = "стрелой",
		PREPOSITIONAL = "стреле",
	)

/obj/projectile/bullet/reusable/arrow/prehit(atom/target)
	var/mob/living/H = target

	if(!ismob(H) || !LAZYLEN(nemesis_factions))
		return

	for(var/faction in H.faction)
		if(faction in nemesis_factions)
			nemesis_faction = TRUE
			damage += faction_bonus_damage
			break

	return ..()

/obj/projectile/bullet/reusable/arrow/apply_effect_on_hit(mob/living/target, blocked, hit_zone)
	var/obj/item/arrow_type = ammo_type
	if(!blocked && !HAS_TRAIT(target, TRAIT_EMBEDIMMUNE) && prob(arrow_type.embed_chance))
		target.embed_item_inside(new arrow_type(loc), hit_zone)
		dropped = TRUE
	return..()

/obj/projectile/bullet/reusable/arrow/bone //A fully upgraded normal arrow; it's got the stats to show. Still *less* damage than a slug, slower, and with negative AP. Only for bone bow!
	name = "bone-tipped arrow"
	icon_state = "bone_arrow"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/bone_tipped
	range = 12
	damage = 45
	armour_penetration = -10
	faction_bonus_damage = 23

/obj/projectile/bullet/reusable/arrow/jagged //alternative arrow, made from fishing
	name = "jagged-tipped arrow"
	icon_state = "jagged_arrow"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/jagged
	range = 12
	damage = 50
	armour_penetration = -30
	faction_bonus_damage = 60

/obj/projectile/bullet/reusable/arrow/modern
	name = "modern arrow"
	icon_state = "arrow_modern"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/modern
	range = 15
	damage = 30
	armour_penetration = 10

/obj/projectile/bullet/reusable/arrow/homemade
	name = "homemade arrow"
	icon_state = "arrow_homemade"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/homemade
	range = 8

/obj/projectile/bullet/reusable/arrow/gibtonite_arrow
	name = "gibtonite rod"
	icon = 'icons/obj/weapons/guns/projectiles.dmi'
	icon_state = "gibtonite_arrow"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/gibtonite_arrow
	range = 12
	damage = 50
	armour_penetration = 10
	faction_bonus_damage = 200
	damage_type = BURN
	flag = BOMB
	ricochets_max = 0
	immolate = 3
	can_hit_turfs = TRUE

/obj/projectile/bullet/reusable/arrow/gibtonite_arrow/on_hit(atom/target, blocked, hit_zone)
	explosion(loc, devastation_range = -1, heavy_impact_range = -1, light_impact_range = 3, flame_range = 3, flash_range = 3, cause = src)
