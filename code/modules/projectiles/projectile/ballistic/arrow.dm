/obj/projectile/bullet/reusable/arrow //only for wooden bow!
	name = "arrow"
	causes_puncture = TRUE
	icon_state = "arrow"
	ammo_type = /obj/item/ammo_casing/caseless/arrow
	range = 10
	damage = 25
	miss_sound = SFX_ARROW_MISS
	kinetic_force = 120
	armour_penetration = 10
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

// The reusable arrow embeds its own item when it penetrates.
/obj/projectile/bullet/reusable/arrow/roll_lodging(zone)
	return FALSE

/obj/projectile/bullet/reusable/arrow/apply_effect_on_hit(mob/living/target, blocked, hit_zone)
	var/obj/item/arrow_type = ammo_type
	if(!blocked && !HAS_TRAIT(target, TRAIT_EMBEDIMMUNE) && prob(zone_lodging_chance(arrow_type.embed_chance, hit_zone)))
		target.embed_item_inside(new arrow_type(loc), hit_zone)
		dropped = TRUE
	return..()

/obj/projectile/bullet/reusable/arrow/bone //A fully upgraded normal arrow; it's got the stats to show. Still *less* damage than a slug, slower, and with negative AP. Only for bone bow!
	name = "bone-tipped arrow"
	icon_state = "bone_arrow"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/bone_tipped
	range = 12
	damage = 45
	faction_bonus_damage = 23
	kinetic_force = 310

/obj/projectile/bullet/reusable/arrow/jagged //alternative arrow, made from fishing
	name = "jagged-tipped arrow"
	icon_state = "jagged_arrow"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/jagged
	range = 12
	damage = 50
	armour_penetration = -10
	faction_bonus_damage = 60

/obj/projectile/bullet/reusable/arrow/modern
	name = "modern arrow"
	icon_state = "arrow_modern"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/modern
	range = 15
	damage = 30
	armour_penetration = 20
	kinetic_force = 300

/obj/projectile/bullet/reusable/arrow/homemade
	name = "homemade arrow"
	icon_state = "arrow_homemade"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/homemade
	range = 8
