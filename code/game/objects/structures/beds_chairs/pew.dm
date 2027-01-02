/obj/structure/chair/sofa/pew
	name = "pew"
	desc = "Жёсткая и неудобная — как раз то, что нужно, чтобы оставаться бодрым и собранным."
	icon_state = "pewmiddle"
	buildstacktype = /obj/item/stack/sheet/wood
	comfort = 0.2

/obj/structure/chair/sofa/pew/get_ru_names()
	return alist(
		NOMINATIVE = "скамья",
		GENITIVE = "скамьи",
		DATIVE = "скамье",
		ACCUSATIVE = "скамью",
		INSTRUMENTAL = "скамьёй",
		PREPOSITIONAL = "скамье",
	)

/obj/structure/chair/sofa/pew/left
	icon_state = "pewend_left"

/obj/structure/chair/sofa/pew/right
	icon_state = "pewend_right"
