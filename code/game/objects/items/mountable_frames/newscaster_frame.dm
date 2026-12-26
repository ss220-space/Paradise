/obj/item/mounted/frame/newscaster_frame
	name = "newscaster frame"
	desc = "Используется для сборки новостников. Просто закрепите на стене."
	icon_state = "newscaster"
	item_state = "syringe_kit"
	materials = list(MAT_METAL = 6000, MAT_GLASS = 2000)
	mount_requirements = MOUNTED_FRAME_SIMFLOOR | MOUNTED_FRAME_NOSPACE
	metal_sheets_refunded = 3
	glass_sheets_refunded = 1

/obj/item/mounted/frame/newscaster_frame/get_ru_names()
	 return alist(
		NOMINATIVE = "каркас новостника",
		GENITIVE = "каркаса новостника",
		DATIVE = "каркасу новостника",
		ACCUSATIVE = "каркас новостника",
		INSTRUMENTAL = "каркасом новостника",
		PREPOSITIONAL = "каркасе новостника",
	)

/obj/item/mounted/frame/newscaster_frame/do_build(turf/on_wall, mob/user)
	var/obj/machinery/newscaster/newscaster = new /obj/machinery/newscaster(get_turf(src), get_dir(on_wall, user), 1)
	newscaster.pixel_y -= (loc.y - on_wall.y) * 32
	newscaster.pixel_x -= (loc.x - on_wall.x) * 32
	newscaster.add_fingerprint(user)
	qdel(src)
