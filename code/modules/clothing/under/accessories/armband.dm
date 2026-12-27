/obj/item/clothing/accessory/armband
	name = "red armband"
	gender = FEMALE
	desc = "Нарядная красная нарукавная повязка."
	icon_state = "red"
	slot = ACCESSORY_SLOT_ARMBAND

/obj/item/clothing/accessory/armband/get_ru_names()
	if(initial(name) != /obj/item/clothing/accessory/armband::name)
		return ..()
	return alist(
		NOMINATIVE = "красная повязка",
		GENITIVE = "красной повязки",
		DATIVE = "красной повязке",
		ACCUSATIVE = "красную повязку",
		INSTRUMENTAL = "красной повязкой",
		PREPOSITIONAL = "красной повязке",
	)

/obj/item/clothing/accessory/armband/sec
	name = "security armband"
	desc = "Бело-красная нарукавная повязка, обозначающая принадлежность к службе безопасности."
	icon_state = "whitered"

/obj/item/clothing/accessory/armband/sec/get_ru_names()
	return alist(
		NOMINATIVE = "повязка службы безопасности",
		GENITIVE = "повязки службы безопасности",
		DATIVE = "повязке службы безопасности",
		ACCUSATIVE = "повязку службы безопасности",
		INSTRUMENTAL = "повязкой службы безопасности",
		PREPOSITIONAL = "повязке службы безопасности",
	)

/obj/item/clothing/accessory/armband/yb
	name = "blue-yellow armband"
	desc = "Нарядная сине-жёлтая нарукавная повязка."
	icon_state = "solblue"

/obj/item/clothing/accessory/armband/yb/get_ru_names()
	return alist(
		NOMINATIVE = "сине-жёлтая повязка",
		GENITIVE = "сине-жёлтой повязки",
		DATIVE = "сине-жёлтой повязке",
		ACCUSATIVE = "сине-жёлтую повязку",
		INSTRUMENTAL = "сине-жёлтой повязкой",
		PREPOSITIONAL = "сине-жёлтой повязке",
	)

/obj/item/clothing/accessory/armband/cargo
	name = "cargo armband"
	desc = "Коричневая нарукавная повязка. Позволяет определить, к какому отделу приписан сотрудник."
	icon_state = "cargo"

/obj/item/clothing/accessory/armband/cargo/get_ru_names()
	return alist(
		NOMINATIVE = "повязка снабжения",
		GENITIVE = "повязки снабжения",
		DATIVE = "повязке снабжения",
		ACCUSATIVE = "повязку снабжения",
		INSTRUMENTAL = "повязкой снабжения",
		PREPOSITIONAL = "повязке снабжения",
	)

/obj/item/clothing/accessory/armband/engine
	name = "engineering armband"
	desc = "Оранжевая нарукавная повязка со светоотражающей полосой, обозначающая принадлежность к инженерному отделу."
	icon_state = "engie"

/obj/item/clothing/accessory/armband/engine/get_ru_names()
	return alist(
		NOMINATIVE = "повязка инженерного отдела",
		GENITIVE = "повязки инженерного отдела",
		DATIVE = "повязке инженерного отдела",
		ACCUSATIVE = "повязку инженерного отдела",
		INSTRUMENTAL = "повязкой инженерного отдела",
		PREPOSITIONAL = "повязке инженерного отдела",
	)

/obj/item/clothing/accessory/armband/science
	name = "science armband"
	desc = "Фиолетовая нарукавная повязка, обозначающая принадлежность к научному отделу."
	icon_state = "rnd"

/obj/item/clothing/accessory/armband/science/get_ru_names()
	return alist(
		NOMINATIVE = "повязка научного отдела",
		GENITIVE = "повязки научного отдела",
		DATIVE = "повязке научного отдела",
		ACCUSATIVE = "повязку научного отдела",
		INSTRUMENTAL = "повязкой научного отдела",
		PREPOSITIONAL = "повязке научного отдела",
	)

/obj/item/clothing/accessory/armband/hydro
	name = "hydroponics armband"
	desc = "Сине-зелёная нарукавная повязка, обозначающая принадлежность к ботанике."
	icon_state = "hydro"

/obj/item/clothing/accessory/armband/hydro/get_ru_names()
	return alist(
		NOMINATIVE = "повязка ботаника",
		GENITIVE = "повязки ботаника",
		DATIVE = "повязке ботаника",
		ACCUSATIVE = "повязку ботаника",
		INSTRUMENTAL = "повязкой ботаника",
		PREPOSITIONAL = "повязке ботаника",
	)

/obj/item/clothing/accessory/armband/med
	name = "medical armband"
	desc = "Белая нарукавная повязка, обозначающая принадлежность к медицинскому отделу."
	icon_state = "med"
	item_state = "med"

/obj/item/clothing/accessory/armband/med/get_ru_names()
	return alist(
		NOMINATIVE = "повязка медицинского отдела",
		GENITIVE = "повязки медицинского отдела",
		DATIVE = "повязке медицинского отдела",
		ACCUSATIVE = "повязку медицинского отдела",
		INSTRUMENTAL = "повязкой медицинского отдела",
		PREPOSITIONAL = "повязке медицинского отдела",
	)

/obj/item/clothing/accessory/armband/medgreen
	name = "EMT armband"
	desc = "Бело-зелёная нарукавная повязка, обозначающая принадлежность к службе неотложной помощи."
	icon_state = "medgreen"
	item_state = "medgreen"

/obj/item/clothing/accessory/armband/medgreen/get_ru_names()
	return alist(
		NOMINATIVE = "повязка парамедика",
		GENITIVE = "повязки парамедика",
		DATIVE = "повязке парамедика",
		ACCUSATIVE = "повязку парамедика",
		INSTRUMENTAL = "повязкой парамедика",
		PREPOSITIONAL = "повязке парамедика",
	)
