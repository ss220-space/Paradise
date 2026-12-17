/obj/item/grenade/syndieminibomb
	desc = "A syndicate manufactured explosive used to sow destruction and chaos"
	name = "syndicate minibomb"
	icon_state = "syndicate"
	origin_tech = "materials=3;magnets=4;syndicate=2"
	block_arming_after_greentext = TRUE

/obj/item/grenade/syndieminibomb/prime()
	. = ..()
	update_mob()
	explosion(loc, devastation_range = 1, heavy_impact_range = 2, light_impact_range = 4, flame_range = 2, cause = src)
	qdel(src)
