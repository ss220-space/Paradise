/turf/simulated/floor/engine/hull
	name = "exterior hull plating"
	desc = "Прочная внешняя обшивка корпуса, отделяющая вас от равнодушного вакуума космоса."
	icon_state = "regular_hull"
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/engine/hull/get_ru_names()
	return alist(
		NOMINATIVE = "внешняя обшивка корпуса",
		GENITIVE = "внешней обшивки корпуса",
		DATIVE = "внешней обшивке корпуса",
		ACCUSATIVE = "внешнюю обшивку корпуса",
		INSTRUMENTAL = "внешней обшивкой корпуса",
		PREPOSITIONAL = "внешней обшивке корпуса",
	)

/turf/simulated/floor/engine/hull/rcd_deconstruct_act(mob/user, obj/item/rcd/our_rcd)
	balloon_alert(user, "нельзя деконструировать!")
	return RCD_ACT_FAILED

/// RCD-immune plating generated only by shuttle code for shuttle ceilings on multi-z maps, should not be mapped in or creatable in any other way
/turf/simulated/floor/engine/hull/ceiling
	name = "shuttle ceiling plating"
	var/old_turf_type = /turf/simulated/openspace // set to this one, if getting oldtype got ruined somehow

/turf/simulated/floor/engine/hull/ceiling/get_ru_names()
	return alist(
		NOMINATIVE = "обшивка потолка шаттла",
		GENITIVE = "обшивки потолка шаттла",
		DATIVE = "обшивке потолка шаттла",
		ACCUSATIVE = "обшивку потолка шаттла",
		INSTRUMENTAL = "обшивкой потолка шаттла",
		PREPOSITIONAL = "обшивке потолка шаттла",
	)

/turf/simulated/floor/engine/hull/ceiling/AfterChange(flags, oldType)
	old_turf_type = oldType
	return ..()

/turf/simulated/floor/engine/hull/reinforced
	name = "exterior reinforced hull plating"
	desc = "Чрезвычайно прочная внешняя обшивка корпуса, отделяющая вас от равнодушного вакуума космоса."
	explosion_vertical_block = 3
	icon_state = "reinforced_hull"

/turf/simulated/floor/engine/hull/reinforced/get_ru_names()
	return alist(
		NOMINATIVE = "внешняя укреплённая обшивка корпуса",
		GENITIVE = "внешней укреплённой обшивки корпуса",
		DATIVE = "внешней укреплённой обшивке корпуса",
		ACCUSATIVE = "внешнюю укреплённую обшивку корпуса",
		INSTRUMENTAL = "внешней укреплённой обшивкой корпуса",
		PREPOSITIONAL = "внешней укреплённой обшивке корпуса",
	)
