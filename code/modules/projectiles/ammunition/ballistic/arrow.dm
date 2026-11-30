/obj/item/ammo_casing/caseless/arrow
	name = "arrow"
	desc = "Используется для стрельбы из лука. Самый примитивный вариант."
	ammo_marking = "\"деревянная стрела\""
	icon_state = "arrow"
	item_state = "arrow"
	force = 10
	sharp = TRUE
	projectile_type = /obj/projectile/bullet/reusable/arrow
	muzzle_flash_effect = null
	caliber = CALIBER_ARROW
	no_update_names = TRUE
	no_update_desc = TRUE

/obj/item/ammo_casing/caseless/arrow/get_ru_names()
	return alist(
		NOMINATIVE = "деревянная стрела",
		GENITIVE = "деревянной стрелы",
		DATIVE = "деревянной стреле",
		ACCUSATIVE = "деревянную стрелу",
		INSTRUMENTAL = "деревянной стрелой",
		PREPOSITIONAL = "деревянной стреле",
	)

/obj/item/ammo_casing/caseless/arrow/bone_tipped
	name = "bone-tipped arrow"
	desc = "Используется для стрельбы из лука. Выполнена из кости, дерева и сухожилий. Прочная и острая."
	ammo_marking = "\"костяная стрела\""
	icon_state = "bone_arrow"
	item_state = "bone_arrow"
	force = 12
	projectile_type = /obj/projectile/bullet/reusable/arrow/bone

/obj/item/ammo_casing/caseless/arrow/bone_tipped/get_ru_names()
	return alist(
		NOMINATIVE = "костяная стрела",
		GENITIVE = "костяной стрелы",
		DATIVE = "костяной стреле",
		ACCUSATIVE = "костяную стрелу",
		INSTRUMENTAL = "костяной стрелой",
		PREPOSITIONAL = "костяной стреле",
	)

/obj/item/ammo_casing/caseless/arrow/jagged
	name = "jagged-tipped arrow"
	desc = "Используется для стрельбы из лука. Выполнена из зубов хищной рыбы. Невероятно острая и крепкая."
	ammo_marking = "\"зазубренная стрела\""
	icon_state = "jagged_arrow"
	force = 16
	projectile_type = /obj/projectile/bullet/reusable/arrow/jagged

/obj/item/ammo_casing/caseless/arrow/jagged/get_ru_names()
	return alist(
		NOMINATIVE = "зазубренная стрела",
		GENITIVE = "зазубренной стрелы",
		DATIVE = "зазубренной стреле",
		ACCUSATIVE = "зазубренную стрелу",
		INSTRUMENTAL = "зазубренной стрелой",
		PREPOSITIONAL = "зазубренной стреле",
	)

/obj/item/ammo_casing/caseless/arrow/gibtonite_arrow
	name = "gibtonite rod"
	desc = "Металлический прут, полая сердцевина которого заполнена гибтонитом и плазмой."
	ammo_marking = "\"гибтонитовый стержень\""
	icon_state = "gibtonite_arrow"
	item_state = "gibtonite_arrow"
	force = 10
	sharp = TRUE
	projectile_type = /obj/projectile/bullet/reusable/arrow/gibtonite_arrow
	caliber = CALIBER_GIBTONITE_ARROW
	var/burning = FALSE

/obj/item/ammo_casing/caseless/arrow/gibtonite_arrow/get_ru_names()
	return alist(
		NOMINATIVE = "гибтонитовый стержень",
		GENITIVE = "гибтонитового стержня",
		DATIVE = "гибтонитовому стержню",
		ACCUSATIVE = "гибтонитовый стержень",
		INSTRUMENTAL = "гибтонитоым стержнем",
		PREPOSITIONAL = "гибтонитовом стержне",
	)

/obj/item/ammo_casing/caseless/arrow/gibtonite_arrow/fire_act(exposed_temperature, exposed_volume)
	handle_fire()
	return ..()

/obj/item/ammo_casing/caseless/arrow/gibtonite_arrow/obj_destruction(damage_flag)
	handle_fire()

/obj/item/ammo_casing/caseless/arrow/gibtonite_arrow/attack_hand(mob/user)
	if(burning)
		to_chat(user, span_danger("[src] is on fire and might explode!"))
		return
	return ..()

/obj/item/ammo_casing/caseless/arrow/gibtonite_arrow/proc/handle_fire()
	if(burning || QDELETED(src))
		return
	visible_message(span_warning("[src] catches on fire and starts cooking off! It's gonna blow!"))
	burning = TRUE
	anchored = TRUE
	var/datum/effect_system/spark_spread/sparks = new()
	sparks.set_up(number = 10, location = loc)
	sparks.start()
	new /obj/effect/warning/explosive(loc, 5 SECONDS)

	addtimer(CALLBACK(src, PROC_REF(explode)), 5 SECONDS)
	QDEL_IN(src, 5.5 SECONDS)

/obj/item/ammo_casing/caseless/arrow/gibtonite_arrow/proc/explode()
	explosion(get_turf(src), devastation_range = -1, heavy_impact_range = -1, light_impact_range = 3, flame_range = 3, flash_range = 3)

/obj/item/ammo_casing/caseless/arrow/modern
	name = "modern arrow"
	desc = "Используется для стрельбы из лука. Стрела из высококачественных композитных материалов."
	ammo_marking = "\"композитная стрела\""
	icon_state = "arrow_modern"
	item_state = "arrow_modern"
	force = 16
	projectile_type = /obj/projectile/bullet/reusable/arrow/modern

/obj/item/ammo_casing/caseless/arrow/modern/get_ru_names()
	return alist(
		NOMINATIVE = "композитная стрела",
		GENITIVE = "композитной стрелы",
		DATIVE = "композитной стреле",
		ACCUSATIVE = "композитную стрелу",
		INSTRUMENTAL = "композитной стрелой",
		PREPOSITIONAL = "композитной стреле",
	)

/obj/item/ammo_casing/caseless/arrow/homemade
	name = "homemade arrow"
	desc = "Используется для стрельбы из лука. Подобие стрелы из куска арматуры с ближайшей кучи мусора. Как этим вообще можно стрелять?"
	ammo_marking = "\"самодельная стрела\""
	icon_state = "arrow_homemade"
	item_state = "arrow_homemade"
	projectile_type = /obj/projectile/bullet/reusable/arrow/homemade

/obj/item/ammo_casing/caseless/arrow/homemade/get_ru_names()
	return alist(
		NOMINATIVE = "самодельная стрела",
		GENITIVE = "самодельной стрелы",
		DATIVE = "самодельной стреле",
		ACCUSATIVE = "самодельную стрелу",
		INSTRUMENTAL = "самодельной стрелой",
		PREPOSITIONAL = "самодельной стреле",
	)
