/obj/structure/bed/mattress
	name = "mattress"
	desc = "Голый матрас. Выглядит не очень удобным, но может быть лучше чем лежать на полу."
	icon = 'icons/obj/mattress.dmi'
	icon_state = "mattress"
	anchored = FALSE
	comfort = 1

/obj/structure/bed/mattress/get_ru_names()
	return alist(
		NOMINATIVE = "матрас",
		GENITIVE = "матраса",
		DATIVE = "матрасу",
		ACCUSATIVE = "матрас",
		INSTRUMENTAL = "матрасом",
		PREPOSITIONAL = "матрасе",
	)

/obj/structure/bed/mattress/dirty
	name = "dirty mattress"
	desc = "Грязный, вонючий матрас, заляпанный различными жидкостями. Здесь не то что прилечь нельзя, к этому вовсе прикасаться не хочется..."
	icon_state = "dirty_mattress"
	comfort = 0

/obj/structure/bed/mattress/dirty/get_ru_names()
	return alist(
		NOMINATIVE = "грязный матрас",
		GENITIVE = "грязного матраса",
		DATIVE = "грязному матрасу",
		ACCUSATIVE = "грязный матрас",
		INSTRUMENTAL = "грязным матрасом",
		PREPOSITIONAL = "грязном матрасе",
	)
