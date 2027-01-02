/obj/structure/closet/l3closet
	name = "level-3 biohazard suit closet"
	desc = "Шкафчик для снаряжения защиты от биологических угроз третьего уровня."
	icon_state = "bio"

/obj/structure/closet/l3closet/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик биологической защиты третьего уровня",
		GENITIVE = "шкафчика биологической защиты третьего уровня",
		DATIVE = "шкафчику биологической защиты третьего уровня",
		ACCUSATIVE = "шкафчик биологической защиты третьего уровня",
		INSTRUMENTAL = "шкафчиком биологической защиты третьего уровня",
		PREPOSITIONAL = "шкафчике биологической защиты третьего уровня",
	)

/obj/structure/closet/l3closet/populate_contents()
	new /obj/item/storage/bag/bio( src )
	new /obj/item/clothing/suit/bio_suit/general( src )
	new /obj/item/clothing/head/bio_hood/general( src )

/obj/structure/closet/l3closet/general

/obj/structure/closet/l3closet/general/populate_contents()
	new /obj/item/clothing/suit/bio_suit/general( src )
	new /obj/item/clothing/head/bio_hood/general( src )

/obj/structure/closet/l3closet/virology
	icon_state = "bio_virology"

/obj/structure/closet/l3closet/virology/populate_contents()
	new /obj/item/storage/bag/bio( src )
	new /obj/item/clothing/suit/bio_suit/virology( src )
	new /obj/item/clothing/head/bio_hood/virology( src )
	new /obj/item/clothing/mask/breath(src)
	new /obj/item/tank/internals/oxygen(src)

/obj/structure/closet/l3closet/security
	icon_state = "bio_security"

/obj/structure/closet/l3closet/security/populate_contents()
	new /obj/item/clothing/suit/bio_suit/security( src )
	new /obj/item/clothing/head/bio_hood/security( src )

/obj/structure/closet/l3closet/janitor
	icon_state = "bio_janitor"

/obj/structure/closet/l3closet/janitor/populate_contents()
	new /obj/item/clothing/suit/bio_suit/janitor( src )
	new /obj/item/clothing/head/bio_hood/janitor( src )

/obj/structure/closet/l3closet/scientist
	icon_state = "bio_scientist"

/obj/structure/closet/l3closet/scientist/populate_contents()
	new /obj/item/storage/bag/bio( src )
	new /obj/item/clothing/suit/bio_suit/scientist( src )
	new /obj/item/clothing/head/bio_hood/scientist( src )
