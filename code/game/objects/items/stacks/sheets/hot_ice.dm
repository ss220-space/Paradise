/obj/item/stack/sheet/hot_ice
	name = "hot ice"
	desc = "Необычный лёд, выделяющий плазму при нагревании."
	gender = MALE
	icon_state = "hot-ice"
	item_state = "hot-ice"
	materials = list(MAT_PLASMA = 200)

/obj/item/stack/sheet/hot_ice/get_ru_names()
	return alist(
		NOMINATIVE = "горячий лёд",
		GENITIVE = "горячего льда",
		DATIVE = "горячему льду",
		ACCUSATIVE = "горячий лёд",
		INSTRUMENTAL = "горячим льдом",
		PREPOSITIONAL = "горячем льде",
	)

/obj/item/stack/sheet/hot_ice/suicide_act(mob/living/carbon/user)
	user.visible_message(span_suicide("[user] начина[PLUR_ET_YUT(user)] лизать [declent_ru(ACCUSATIVE)]! Похоже на попытку самоубийства!"))
	return FIRELOSS//dont you kids know that stuff is toxic?

/obj/item/stack/sheet/hot_ice/fire_act(exposed_temperature, exposed_volume)
	if(exposed_temperature > 300)
		hot_ice_melt()

/obj/item/stack/sheet/hot_ice/attackby(obj/item/thing, mob/user, params)
	if(thing.get_temperature())
		hot_ice_melt(user)
		return ATTACK_CHAIN_BLOCKED
	. = ..()

/obj/item/stack/sheet/hot_ice/proc/hot_ice_melt(mob/user)
	var/turf/location = get_turf(src)
	atmos_spawn_air(ATMOS_GAS_SPAWN(GAS_PLASMA, amount * 50, amount * 20 + T300K))
	if(user)
		message_admins("Hot Ice ignited by [ADMIN_LOOKUPFLW(user)] in [ADMIN_VERBOSEJMP(location)]")
	log_game("Hot Ice ignited by [key_name(user)] in [AREACOORD(location)]")
	qdel(src)

