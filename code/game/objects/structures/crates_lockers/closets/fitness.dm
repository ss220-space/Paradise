/obj/structure/closet/athletic_mixed
	name = "athletic wardrobe"
	desc = "Шкафчик для хранения спортивной одежды."
	custom_door_overlay = "mixed"

/obj/structure/closet/athletic_mixed/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик со спортивной одеждой",
		GENITIVE = "шкафчика со спортивной одеждой",
		DATIVE = "шкафчику со спортивной одеждой",
		ACCUSATIVE = "шкафчик со спортивной одеждой",
		INSTRUMENTAL = "шкафчиком со спортивной одеждой",
		PREPOSITIONAL = "шкафчике со спортивной одеждой",
	)

/obj/structure/closet/athletic_mixed/populate_contents()
	new /obj/item/clothing/under/shorts/grey(src)
	new /obj/item/clothing/under/shorts/black(src)
	new /obj/item/clothing/under/shorts/red(src)
	new /obj/item/clothing/under/shorts/blue(src)
	new /obj/item/clothing/under/shorts/green(src)
	new /obj/item/clothing/under/swimsuit/red(src)
	new /obj/item/clothing/under/swimsuit/black(src)
	new /obj/item/clothing/under/swimsuit/blue(src)
	new /obj/item/clothing/under/swimsuit/green(src)
	new /obj/item/clothing/under/swimsuit/purple(src)

/obj/structure/closet/boxinggloves
	name = "boxing gloves"
	desc = "Шкафчик для хранения перчаток, используемых на боксёрском ринге."

/obj/structure/closet/boxinggloves/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик с боксёрскими перчатками",
		GENITIVE = "шкафчика с боксёрскими перчатками",
		DATIVE = "шкафчику с боксёрскими перчатками",
		ACCUSATIVE = "шкафчик с боксёрскими перчатками",
		INSTRUMENTAL = "шкафчиком с боксёрскими перчатками",
		PREPOSITIONAL = "шкафчике с боксёрскими перчатками",
	)

/obj/structure/closet/boxinggloves/populate_contents()
	new /obj/item/clothing/gloves/boxing/blue(src)
	new /obj/item/clothing/gloves/boxing/green(src)
	new /obj/item/clothing/gloves/boxing/yellow(src)
	new /obj/item/clothing/gloves/boxing(src)

/obj/structure/closet/masks
	name = "mask closet"
	desc = "Шкафчик для масок лучадоров. ОЛЕ!"

/obj/structure/closet/masks/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик с масками лучадоров",
		GENITIVE = "шкафчика с масками лучадоров",
		DATIVE = "шкафчику с масками лучадоров",
		ACCUSATIVE = "шкафчик с масками лучадоров",
		INSTRUMENTAL = "шкафчиком с масками лучадоров",
		PREPOSITIONAL = "шкафчике с масками лучадоров",
	)

/obj/structure/closet/masks/populate_contents()
	new /obj/item/clothing/mask/luchador(src)
	new /obj/item/clothing/mask/luchador/rudos(src)
	new /obj/item/clothing/mask/luchador/tecnicos(src)

/obj/structure/closet/lasertag/red
	name = "red laser tag equipment"
	desc = "Шкафчик для хранения экипировки красной команды в лазертаге."
	custom_door_overlay = "red"

/obj/structure/closet/lasertag/red/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик красной команды для лазертага",
		GENITIVE = "шкафчика красной команды для лазертага",
		DATIVE = "шкафчику красной команды для лазертага",
		ACCUSATIVE = "шкафчик красной команды для лазертага",
		INSTRUMENTAL = "шкафчиком красной команды для лазертага",
		PREPOSITIONAL = "шкафчике красной команды для лазертага",
	)

/obj/structure/closet/lasertag/red/populate_contents()
	new /obj/item/gun/energy/laser/tag/red(src)
	new /obj/item/gun/energy/laser/tag/red(src)
	new /obj/item/gun/energy/laser/tag/red(src)
	new /obj/item/clothing/suit/redtag(src)
	new /obj/item/clothing/suit/redtag(src)
	new /obj/item/clothing/suit/redtag(src)
	new /obj/item/clothing/head/helmet/redtaghelm(src)

/obj/structure/closet/lasertag/blue
	name = "blue laser tag equipment"
	desc = "Шкафчик для хранения экипировки синей команды в лазертаге."
	custom_door_overlay = "blue"

/obj/structure/closet/lasertag/blue/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик синей команды для лазертага",
		GENITIVE = "шкафчика синей команды для лазертага",
		DATIVE = "шкафчику синей команды для лазертага",
		ACCUSATIVE = "шкафчик синей команды для лазертага",
		INSTRUMENTAL = "шкафчиком синей команды для лазертага",
		PREPOSITIONAL = "шкафчике синей команды для лазертага",
	)

/obj/structure/closet/lasertag/blue/populate_contents()
	new /obj/item/gun/energy/laser/tag/blue(src)
	new /obj/item/gun/energy/laser/tag/blue(src)
	new /obj/item/gun/energy/laser/tag/blue(src)
	new /obj/item/clothing/suit/bluetag(src)
	new /obj/item/clothing/suit/bluetag(src)
	new /obj/item/clothing/suit/bluetag(src)
	new /obj/item/clothing/head/helmet/bluetaghelm(src)
