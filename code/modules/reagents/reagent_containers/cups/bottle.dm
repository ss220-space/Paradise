//Not to be confused with /obj/item/reagent_containers/cup/glass/bottle

/obj/item/reagent_containers/cup/bottle
	name = "bottle"
	desc = "Небольшая стеклянная бутылочка."
	gender = FEMALE
	icon_state = "bottle"
	item_state = "bottle"
	possible_transfer_amounts = list(5, 10, 15, 30)
	volume = 30
	can_lid = TRUE
	assembly_pixel_y = 4
	materials = list(MAT_GLASS = 1000)
	custom_price = PAYCHECK_MIN * 0.6
	fill_icon_thresholds = list(1, 10, 25, 50, 75, 80, 100)
	is_glass = TRUE

/obj/item/reagent_containers/cup/bottle/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка",
		GENITIVE = "бутылки",
		DATIVE = "бутылке",
		ACCUSATIVE = "бутылку",
		INSTRUMENTAL = "бутылкой",
		PREPOSITIONAL = "бутылке",
	)

/obj/item/reagent_containers/cup/bottle/Initialize(mapload)
	. = ..()
	if(!icon_state)
		icon_state = "bottle"
	update_appearance()

/obj/item/reagent_containers/cup/bottle/decompile_act(obj/item/matter_decompiler/C, mob/user)
	if(!reagents.total_volume)
		C.stored_comms["glass"] += 3
		qdel(src)
		return TRUE
	return ..()

/obj/item/reagent_containers/cup/bottle/toxin
	name = "toxin bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится сильный токсин."
	list_reagents = list(/datum/reagent/toxin = 30)

/obj/item/reagent_containers/cup/bottle/toxin/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Токсины)",
		GENITIVE = "бутылки (Токсины)",
		DATIVE = "бутылке (Токсины)",
		ACCUSATIVE = "бутылку (Токсины)",
		INSTRUMENTAL = "бутылкой (Токсины)",
		PREPOSITIONAL = "бутылке (Токсины)",
	)

/obj/item/reagent_containers/cup/bottle/atropine
	name = "atropine bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится атропин."
	list_reagents = list(/datum/reagent/medicine/atropine = 30)
	custom_price = PAYCHECK_MIN

/obj/item/reagent_containers/cup/bottle/atropine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Атропин)",
		GENITIVE = "бутылки (Атропин)",
		DATIVE = "бутылке (Атропин)",
		ACCUSATIVE = "бутылку (Атропин)",
		INSTRUMENTAL = "бутылкой (Атропин)",
		PREPOSITIONAL = "бутылке (Атропин)",
	)

/obj/item/reagent_containers/cup/bottle/saline
	name = "saline-glucose bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится физиологический раствор."
	list_reagents = list(/datum/reagent/medicine/salglu_solution = 30)

/obj/item/reagent_containers/cup/bottle/saline/get_short_name()
	return "Физраствор"

/obj/item/reagent_containers/cup/bottle/saline/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Физраствор)",
		GENITIVE = "бутылки (Физраствор)",
		DATIVE = "бутылке (Физраствор)",
		ACCUSATIVE = "бутылку (Физраствор)",
		INSTRUMENTAL = "бутылкой (Физраствор)",
		PREPOSITIONAL = "бутылке (Физраствор)",
	)

/obj/item/reagent_containers/cup/bottle/salicylic
	name = "salicylic acid bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится салициловая кислота."
	list_reagents = list(/datum/reagent/medicine/sal_acid = 30)

/obj/item/reagent_containers/cup/bottle/salicylic/get_short_name()
	return "Сал. кислота"

/obj/item/reagent_containers/cup/bottle/salicylic/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Салициловая кислота)",
		GENITIVE = "бутылки (Салициловая кислота)",
		DATIVE = "бутылке (Салициловая кислота)",
		ACCUSATIVE = "бутылку (Салициловая кислота)",
		INSTRUMENTAL = "бутылкой (Салициловая кислота)",
		PREPOSITIONAL = "бутылке (Салициловая кислота)",
	)

/obj/item/reagent_containers/cup/bottle/cyanide
	name = "cyanide bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится очень токсичный цианид."
	list_reagents = list(/datum/reagent/cyanide = 30)

/obj/item/reagent_containers/cup/bottle/cyanide/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Цианид)",
		GENITIVE = "бутылки (Цианид)",
		DATIVE = "бутылке (Цианид)",
		ACCUSATIVE = "бутылку (Цианид)",
		INSTRUMENTAL = "бутылкой (Цианид)",
		PREPOSITIONAL = "бутылке (Цианид)",
	)

/obj/item/reagent_containers/cup/bottle/mutagen
	name = "unstable mutagen bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится нестабильный мутаген."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/mutagen = 30)

/obj/item/reagent_containers/cup/bottle/mutagen/get_short_name()
	return "Нестаб. мутаген"

/obj/item/reagent_containers/cup/bottle/mutagen/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Нестабильный мутаген)",
		GENITIVE = "бутылки (Нестабильный мутаген)",
		DATIVE = "бутылке (Нестабильный мутаген)",
		ACCUSATIVE = "бутылку (Нестабильный мутаген)",
		INSTRUMENTAL = "бутылкой (Нестабильный мутаген)",
		PREPOSITIONAL = "бутылке (Нестабильный мутаген)",
	)

/obj/item/reagent_containers/cup/bottle/ammonia
	name = "ammonia bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится аммиак."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/ammonia = 30)

/obj/item/reagent_containers/cup/bottle/ammonia/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Аммиак)",
		GENITIVE = "бутылки (Аммиак)",
		DATIVE = "бутылке (Аммиак)",
		ACCUSATIVE = "бутылку (Аммиак)",
		INSTRUMENTAL = "бутылкой (Аммиак)",
		PREPOSITIONAL = "бутылке (Аммиак)",
	)

/obj/item/reagent_containers/cup/bottle/diethylamine
	name = "diethylamine bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится диэтиламин."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/diethylamine = 30)

/obj/item/reagent_containers/cup/bottle/diethylamine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Диэтиламин)",
		GENITIVE = "бутылки (Диэтиламин)",
		DATIVE = "бутылке (Диэтиламин)",
		ACCUSATIVE = "бутылку (Диэтиламин)",
		INSTRUMENTAL = "бутылкой (Диэтиламин)",
		PREPOSITIONAL = "бутылке (Диэтиламин)",
	)

/obj/item/reagent_containers/cup/bottle/facid
	name = "Fluorosulfuric Acid Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится фторсерная кислота."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/acid/facid = 30)

/obj/item/reagent_containers/cup/bottle/facid/get_short_name()
	return "Фторсер. кислота"

/obj/item/reagent_containers/cup/bottle/facid/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Фторсерная кислота)",
		GENITIVE = "бутылки (Фторсерная кислота)",
		DATIVE = "бутылке (Фторсерная кислота)",
		ACCUSATIVE = "бутылку (Фторсерная кислота)",
		INSTRUMENTAL = "бутылкой (Фторсерная кислота)",
		PREPOSITIONAL = "бутылке (Фторсерная кислота)",
	)

/obj/item/reagent_containers/cup/bottle/adminordrazine
	name = "Adminordrazine Bottle"
	desc = "Небольшая стеклянная бутылочка, содержащая в себе божественную эссенцию."
	icon = 'icons/obj/drinks.dmi'
	icon_state = "holyflask"
	list_reagents = list(/datum/reagent/medicine/adminordrazine = 30)

/obj/item/reagent_containers/cup/bottle/adminordrazine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Админордразин)",
		GENITIVE = "бутылки (Админордразин)",
		DATIVE = "бутылке (Админордразин)",
		ACCUSATIVE = "бутылку (Админордразин)",
		INSTRUMENTAL = "бутылкой (Админордразин)",
		PREPOSITIONAL = "бутылке (Админордразин)",
	)

/obj/item/reagent_containers/cup/bottle/capsaicin
	name = "Capsaicin Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится капсаицин, получаемый из перца чили."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/consumable/capsaicin = 30)

/obj/item/reagent_containers/cup/bottle/capsaicin/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Капсаицин)",
		GENITIVE = "бутылки (Капсаицин)",
		DATIVE = "бутылке (Капсаицин)",
		ACCUSATIVE = "бутылку (Капсаицин)",
		INSTRUMENTAL = "бутылкой (Капсаицин)",
		PREPOSITIONAL = "бутылке (Капсаицин)",
	)

/obj/item/reagent_containers/cup/bottle/frostoil
	name = "Frost Oil Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится ледяное масло, получаемое из ледяного перца чили."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/consumable/frostoil = 30)

/obj/item/reagent_containers/cup/bottle/frostoil/get_short_name()
	return "Лед. масло"

/obj/item/reagent_containers/cup/bottle/frostoil/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Ледяное масло)",
		GENITIVE = "бутылки (Ледяное масло)",
		DATIVE = "бутылке (Ледяное масло)",
		ACCUSATIVE = "бутылку (Ледяное масло)",
		INSTRUMENTAL = "бутылкой (Ледяное масло)",
		PREPOSITIONAL = "бутылке (Ледяное масло)",
	)

/obj/item/reagent_containers/cup/bottle/morphine
	name = "Morphine Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится морфин."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/medicine/morphine = 30)
	custom_price = PAYCHECK_MIN

/obj/item/reagent_containers/cup/bottle/morphine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Морфин)",
		GENITIVE = "бутылки (Морфин)",
		DATIVE = "бутылке (Морфин)",
		ACCUSATIVE = "бутылку (Морфин)",
		INSTRUMENTAL = "бутылкой (Морфин)",
		PREPOSITIONAL = "бутылке (Морфин)",
	)

/obj/item/reagent_containers/cup/bottle/ether
	name = "Ether Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится эфир."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/medicine/ether = 30)

/obj/item/reagent_containers/cup/bottle/ether/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Эфир)",
		GENITIVE = "бутылки (Эфир)",
		DATIVE = "бутылке (Эфир)",
		ACCUSATIVE = "бутылку (Эфир)",
		INSTRUMENTAL = "бутылкой (Эфир)",
		PREPOSITIONAL = "бутылке (Эфир)",
	)

/obj/item/reagent_containers/cup/bottle/charcoal
	name = "Charcoal Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится активированный уголь."
	icon_state = "wide_bottle"
	item_state = "wide_bottle"
	list_reagents = list(/datum/reagent/medicine/charcoal = 30)

/obj/item/reagent_containers/cup/bottle/charcoal/get_short_name()
	return "Акт. уголь"

/obj/item/reagent_containers/cup/bottle/charcoal/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Активированный уголь)",
		GENITIVE = "бутылки (Активированный уголь)",
		DATIVE = "бутылке (Активированный уголь)",
		ACCUSATIVE = "бутылку (Активированный уголь)",
		INSTRUMENTAL = "бутылкой (Активированный уголь)",
		PREPOSITIONAL = "бутылке (Активированный уголь)",
	)

/obj/item/reagent_containers/cup/bottle/epinephrine
	name = "Epinephrine Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится эпинефрин."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/medicine/epinephrine = 30)

/obj/item/reagent_containers/cup/bottle/epinephrine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Эпинефрин)",
		GENITIVE = "бутылки (Эпинефрин)",
		DATIVE = "бутылке (Эпинефрин)",
		ACCUSATIVE = "бутылку (Эпинефрин)",
		INSTRUMENTAL = "бутылкой (Эпинефрин)",
		PREPOSITIONAL = "бутылке (Эпинефрин)",
	)

/obj/item/reagent_containers/cup/bottle/pancuronium
	name = "Pancuronium Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится панкуроний."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/pancuronium = 30)

/obj/item/reagent_containers/cup/bottle/pancuronium/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Панкуроний)",
		GENITIVE = "бутылки (Панкуроний)",
		DATIVE = "бутылке (Панкуроний)",
		ACCUSATIVE = "бутылку (Панкуроний)",
		INSTRUMENTAL = "бутылкой (Панкуроний)",
		PREPOSITIONAL = "бутылке (Панкуроний)",
	)

/obj/item/reagent_containers/cup/bottle/sulfonal
	name = "Sulfonal Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится сульфонал."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/sulfonal = 30)

/obj/item/reagent_containers/cup/bottle/sulfonal/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Сульфонал)",
		GENITIVE = "бутылки (Сульфонал)",
		DATIVE = "бутылке (Сульфонал)",
		ACCUSATIVE = "бутылку (Сульфонал)",
		INSTRUMENTAL = "бутылкой (Сульфонал)",
		PREPOSITIONAL = "бутылке (Сульфонал)",
	)

/obj/item/reagent_containers/cup/bottle/plasma
	name = "plasma dust bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится плазменная пыль."
	icon_state = "wide_bottle"
	item_state = "wide_bottle"
	list_reagents = list(/datum/reagent/plasma_dust = 30)

/obj/item/reagent_containers/cup/bottle/plasma/get_short_name()
	return "Плазм. пыль"

/obj/item/reagent_containers/cup/bottle/plasma/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Плазменная пыль)",
		GENITIVE = "бутылки (Плазменная пыль)",
		DATIVE = "бутылке (Плазменная пыль)",
		ACCUSATIVE = "бутылку (Плазменная пыль)",
		INSTRUMENTAL = "бутылкой (Плазменная пыль)",
		PREPOSITIONAL = "бутылке (Плазменная пыль)",
	)

/obj/item/reagent_containers/cup/bottle/diphenhydramine
	name = "diphenhydramine bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится дифенгидрамин."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/medicine/diphenhydramine = 30)

/obj/item/reagent_containers/cup/bottle/diphenhydramine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Дифенгидрамин)",
		GENITIVE = "бутылки (Дифенгидрамин)",
		DATIVE = "бутылке (Дифенгидрамин)",
		ACCUSATIVE = "бутылку (Дифенгидрамин)",
		INSTRUMENTAL = "бутылкой (Дифенгидрамин)",
		PREPOSITIONAL = "бутылке (Дифенгидрамин)",
	)

/obj/item/reagent_containers/cup/bottle/oculine
	name = "oculine bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится окулин."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/medicine/oculine = 30)
	custom_price = PAYCHECK_MIN * 2

/obj/item/reagent_containers/cup/bottle/oculine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Окулин)",
		GENITIVE = "бутылки (Окулин)",
		DATIVE = "бутылке (Окулин)",
		ACCUSATIVE = "бутылку (Окулин)",
		INSTRUMENTAL = "бутылкой (Окулин)",
		PREPOSITIONAL = "бутылке (Окулин)",
	)

/obj/item/reagent_containers/cup/bottle/potassium_iodide
	name = "potassium iodide bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится иодид калия."
	icon_state = "wide_bottle"
	item_state = "wide_bottle"
	list_reagents = list(/datum/reagent/medicine/potass_iodide = 30)

/obj/item/reagent_containers/cup/bottle/potassium_iodide/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Иодид калия)",
		GENITIVE = "бутылки (Иодид калия)",
		DATIVE = "бутылке (Иодид калия)",
		ACCUSATIVE = "бутылку (Иодид калия)",
		INSTRUMENTAL = "бутылкой (Иодид калия)",
		PREPOSITIONAL = "бутылке (Иодид калия)",
	)

/**
 * MARK: Reagent bottle
 */

/obj/item/reagent_containers/cup/bottle/reagent
	name = "Reagent Bottle"
	icon_state = "reagent_bottle"
	item_state = "reagent_bottle"
	possible_transfer_amounts = list(5, 10, 15, 25, 50)
	volume = 50

/obj/item/reagent_containers/cup/bottle/reagent/oil
	name = "Oil Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится масло."
	list_reagents = list(/datum/reagent/oil = 50)
	pixel_x = -4
	pixel_y = 6

/obj/item/reagent_containers/cup/bottle/reagent/oil/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Масло)",
		GENITIVE = "бутылки (Масло)",
		DATIVE = "бутылке (Масло)",
		ACCUSATIVE = "бутылку (Масло)",
		INSTRUMENTAL = "бутылкой (Масло)",
		PREPOSITIONAL = "бутылке (Масло)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/phenol
	name = "Phenol Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится фенол."
	list_reagents = list(/datum/reagent/phenol = 50)
	pixel_x = 6
	pixel_y = 6

/obj/item/reagent_containers/cup/bottle/reagent/phenol/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Фенол)",
		GENITIVE = "бутылки (Фенол)",
		DATIVE = "бутылке (Фенол)",
		ACCUSATIVE = "бутылку (Фенол)",
		INSTRUMENTAL = "бутылкой (Фенол)",
		PREPOSITIONAL = "бутылке (Фенол)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/acetone
	name = "Acetone Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится ацетон."
	list_reagents = list(/datum/reagent/acetone = 50)
	pixel_x = -4

/obj/item/reagent_containers/cup/bottle/reagent/acetone/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Ацетон)",
		GENITIVE = "бутылки (Ацетон)",
		DATIVE = "бутылке (Ацетон)",
		ACCUSATIVE = "бутылку (Ацетон)",
		INSTRUMENTAL = "бутылкой (Ацетон)",
		PREPOSITIONAL = "бутылке (Ацетон)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/ammonia
	name = "Ammonia Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится аммиак."
	list_reagents = list(/datum/reagent/ammonia = 50)
	pixel_x = 6

/obj/item/reagent_containers/cup/bottle/reagent/ammonia/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Аммиак)",
		GENITIVE = "бутылки (Аммиак)",
		DATIVE = "бутылке (Аммиак)",
		ACCUSATIVE = "бутылку (Аммиак)",
		INSTRUMENTAL = "бутылкой (Аммиак)",
		PREPOSITIONAL = "бутылке (Аммиак)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/diethylamine
	name = "Diethylamine Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится диэтиламин."
	list_reagents = list(/datum/reagent/diethylamine = 50)
	pixel_x = -4
	pixel_y = -6

/obj/item/reagent_containers/cup/bottle/reagent/diethylamine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Диэтиламин)",
		GENITIVE = "бутылки (Диэтиламин)",
		DATIVE = "бутылке (Диэтиламин)",
		ACCUSATIVE = "бутылку (Диэтиламин)",
		INSTRUMENTAL = "бутылкой (Диэтиламин)",
		PREPOSITIONAL = "бутылке (Диэтиламин)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/acid
	name = "Acid Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится серная кислота."
	list_reagents = list(/datum/reagent/acid = 50)
	pixel_x = 6
	pixel_y = -6

/obj/item/reagent_containers/cup/bottle/reagent/acid/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Серная кислота)",
		GENITIVE = "бутылки (Серная кислота)",
		DATIVE = "бутылке (Серная кислота)",
		ACCUSATIVE = "бутылку (Серная кислота)",
		INSTRUMENTAL = "бутылкой (Серная кислота)",
		PREPOSITIONAL = "бутылке (Серная кислота)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/formaldehyde
	name = "Formaldehyde Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится формальдегид."
	list_reagents = list(/datum/reagent/formaldehyde = 50)

/obj/item/reagent_containers/cup/bottle/reagent/formaldehyde/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Формальдегид)",
		GENITIVE = "бутылки (Формальдегид)",
		DATIVE = "бутылке (Формальдегид)",
		ACCUSATIVE = "бутылку (Формальдегид)",
		INSTRUMENTAL = "бутылкой (Формальдегид)",
		PREPOSITIONAL = "бутылке (Формальдегид)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/synaptizine
	name = "Synaptizine Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится синаптизин."
	list_reagents = list(/datum/reagent/medicine/synaptizine = 50)

/obj/item/reagent_containers/cup/bottle/reagent/synaptizine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Синаптизин)",
		GENITIVE = "бутылки (Синаптизин)",
		DATIVE = "бутылке (Синаптизин)",
		ACCUSATIVE = "бутылку (Синаптизин)",
		INSTRUMENTAL = "бутылкой (Синаптизин)",
		PREPOSITIONAL = "бутылке (Синаптизин)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/morphine
	name = "Morphine Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится морфин."
	list_reagents = list(/datum/reagent/medicine/morphine = 50)

/obj/item/reagent_containers/cup/bottle/reagent/morphine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Морфин)",
		GENITIVE = "бутылки (Морфин)",
		DATIVE = "бутылке (Морфин)",
		ACCUSATIVE = "бутылку (Морфин)",
		INSTRUMENTAL = "бутылкой (Морфин)",
		PREPOSITIONAL = "бутылке (Морфин)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/insulin
	name = "Insulin Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится инсулин."
	list_reagents = list(/datum/reagent/medicine/insulin = 50)

/obj/item/reagent_containers/cup/bottle/reagent/insulin/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Инсулин)",
		GENITIVE = "бутылки (Инсулин)",
		DATIVE = "бутылке (Инсулин)",
		ACCUSATIVE = "бутылку (Инсулин)",
		INSTRUMENTAL = "бутылкой (Инсулин)",
		PREPOSITIONAL = "бутылке (Инсулин)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/hairgrownium
	name = "Hair Grow Gel"
	desc = "Небольшая стеклянная бутылочка, внутри находится власорост."
	list_reagents = list(/datum/reagent/hairgrownium = 50)

/obj/item/reagent_containers/cup/bottle/reagent/hairgrownium/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Власорост)",
		GENITIVE = "бутылки (Власорост)",
		DATIVE = "бутылке (Власорост)",
		ACCUSATIVE = "бутылку (Власорост)",
		INSTRUMENTAL = "бутылкой (Власорост)",
		PREPOSITIONAL = "бутылке (Власорост)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/hair_dye
	name = "Quantum Hair Dye Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится квантовая краска для волос."
	list_reagents = list(/datum/reagent/hair_dye = 50)

/obj/item/reagent_containers/cup/bottle/reagent/hair_dye/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Квантовая краска для волос)",
		GENITIVE = "бутылки (Квантовая краска для волос)",
		DATIVE = "бутылке (Квантовая краска для волос)",
		ACCUSATIVE = "бутылку (Квантовая краска для волос)",
		INSTRUMENTAL = "бутылкой (Квантовая краска для волос)",
		PREPOSITIONAL = "бутылке (Квантовая краска для волос)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/omnizine
	name = "Omnizine Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится омнизин."
	list_reagents = list(/datum/reagent/medicine/omnizine = 50)

/obj/item/reagent_containers/cup/bottle/reagent/omnizine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Омнизин)",
		GENITIVE = "бутылки (Омнизин)",
		DATIVE = "бутылке (Омнизин)",
		ACCUSATIVE = "бутылку (Омнизин)",
		INSTRUMENTAL = "бутылкой (Омнизин)",
		PREPOSITIONAL = "бутылке (Омнизин)",
	)

/obj/item/reagent_containers/cup/bottle/reagent/strange_reagent
	name = "Strange Reagent Bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится странный реагент."
	list_reagents = list(/datum/reagent/medicine/strange_reagent = 30)

/obj/item/reagent_containers/cup/bottle/reagent/strange_reagent/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Странный реагент)",
		GENITIVE = "бутылки (Странный реагент)",
		DATIVE = "бутылке (Странный реагент)",
		ACCUSATIVE = "бутылку (Странный реагент)",
		INSTRUMENTAL = "бутылкой (Странный реагент)",
		PREPOSITIONAL = "бутылке (Странный реагент)",
	)

/**
 * MARK: Traitor poison bottle
 */

/obj/item/reagent_containers/cup/bottle/traitor
	desc = "На ней изображён маленький череп и скрещённые кости. О-о-о!"
	possible_transfer_amounts = list(5, 10, 15, 25, 30, 40)
	volume = 40

/obj/item/reagent_containers/cup/bottle/traitor/Initialize(mapload)
	. = ..()
	var/reagent_id = pick_list(CHEMISTRY_TOOLS_FILE, "traitor_poison_bottle")
	var/datum/reagent/reagent = find_chemical_reagent_by_id(reagent_id)
	reagents.add_reagent(reagent.type, 40)

/**
 * MARK: Vuric cultures
 */

/obj/item/reagent_containers/cup/bottle/cold
	name = "Rhinovirus culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Простуда\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/cold

/obj/item/reagent_containers/cup/bottle/cold/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Простуда)",
		GENITIVE = "вирусной культуры (Простуда)",
		DATIVE = "вирусной культуре (Простуда)",
		ACCUSATIVE = "вирусную культуру (Простуда)",
		INSTRUMENTAL = "вирусной культурой (Простуда)",
		PREPOSITIONAL = "вирусной культуре (Простуда)",
	)

/obj/item/reagent_containers/cup/bottle/flu
	name = "Flu virion culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Грипп\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/flu

/obj/item/reagent_containers/cup/bottle/flu/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Грипп)",
		GENITIVE = "вирусной культуры (Грипп)",
		DATIVE = "вирусной культуре (Грипп)",
		ACCUSATIVE = "вирусную культуру (Грипп)",
		INSTRUMENTAL = "вирусной культурой (Грипп)",
		PREPOSITIONAL = "вирусной культуре (Грипп)",
	)

/obj/item/reagent_containers/cup/bottle/sneezing
	name = "Sneezing symptom bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Чихание\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/sneezing

/obj/item/reagent_containers/cup/bottle/sneezing/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Чихание)",
		GENITIVE = "вирусной культуры (Чихание)",
		DATIVE = "вирусной культуре (Чихание)",
		ACCUSATIVE = "вирусную культуру (Чихание)",
		INSTRUMENTAL = "вирусной культурой (Чихание)",
		PREPOSITIONAL = "вирусной культуре (Чихание)",
	)

/obj/item/reagent_containers/cup/bottle/cough
	name = "Cough symptom bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Кашель\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/cough

/obj/item/reagent_containers/cup/bottle/cough/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Кашель)",
		GENITIVE = "вирусной культуры (Кашель)",
		DATIVE = "вирусной культуре (Кашель)",
		ACCUSATIVE = "вирусную культуру (Кашель)",
		INSTRUMENTAL = "вирусной культурой (Кашель)",
		PREPOSITIONAL = "вирусной культуре (Кашель)",
	)

/obj/item/reagent_containers/cup/bottle/epiglottis_virion
	name = "Epiglottis virion culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Надгортанник\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/voice_change

/obj/item/reagent_containers/cup/bottle/epiglottis_virion/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Надгортанник)",
		GENITIVE = "вирусной культуры (Надгортанник)",
		DATIVE = "вирусной культуре (Надгортанник)",
		ACCUSATIVE = "вирусную культуру (Надгортанник)",
		INSTRUMENTAL = "вирусной культурой (Надгортанник)",
		PREPOSITIONAL = "вирусной культуре (Надгортанник)",
	)

/obj/item/reagent_containers/cup/bottle/liver_enhance_virion
	name = "Liver enhancement virion culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Укрепление печени\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/heal

/obj/item/reagent_containers/cup/bottle/liver_enhance_virion/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Укрепление печени)",
		GENITIVE = "вирусной культуры (Укрепление печени)",
		DATIVE = "вирусной культуре (Укрепление печени)",
		ACCUSATIVE = "вирусную культуру (Укрепление печени)",
		INSTRUMENTAL = "вирусной культурой (Укрепление печени)",
		PREPOSITIONAL = "вирусной культуре (Укрепление печени)",
	)

/obj/item/reagent_containers/cup/bottle/hullucigen_virion
	name = "Hullucigen virion culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Галлюцинации\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/hullucigen

/obj/item/reagent_containers/cup/bottle/hullucigen_virion/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Галлюцинации)",
		GENITIVE = "вирусной культуры (Галлюцинации)",
		DATIVE = "вирусной культуре (Галлюцинации)",
		ACCUSATIVE = "вирусную культуру (Галлюцинации)",
		INSTRUMENTAL = "вирусной культурой (Галлюцинации)",
		PREPOSITIONAL = "вирусной культуре (Галлюцинации)",
	)

/obj/item/reagent_containers/cup/bottle/pierrot_throat
	name = "Pierrot's Throat culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Горло Пьеро\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/pierrot_throat

/obj/item/reagent_containers/cup/bottle/pierrot_throat/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Горло Пьеро)",
		GENITIVE = "вирусной культуры (Горло Пьеро)",
		DATIVE = "вирусной культуре (Горло Пьеро)",
		ACCUSATIVE = "вирусную культуру (Горло Пьеро)",
		INSTRUMENTAL = "вирусной культурой (Горло Пьеро)",
		PREPOSITIONAL = "вирусной культуре (Горло Пьеро)",
	)

/obj/item/reagent_containers/cup/bottle/mind_restoration
	name = "Reality Purifier culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Восстановление сознания\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/mind_restoration

/obj/item/reagent_containers/cup/bottle/mind_restoration/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Восстановление сознания)",
		GENITIVE = "вирусной культуры (Восстановление сознания)",
		DATIVE = "вирусной культуре (Восстановление сознания)",
		ACCUSATIVE = "вирусную культуру (Восстановление сознания)",
		INSTRUMENTAL = "вирусной культурой (Восстановление сознания)",
		PREPOSITIONAL = "вирусной культуре (Восстановление сознания)",
	)

/obj/item/reagent_containers/cup/bottle/advanced_regeneration
	name = "Advanced Neogenesis culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Улучшенная регенерация\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/advanced_regeneration

/obj/item/reagent_containers/cup/bottle/advanced_regeneration/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Улучшенная регенерация)",
		GENITIVE = "вирусной культуры (Улучшенная регенерация)",
		DATIVE = "вирусной культуре (Улучшенная регенерация)",
		ACCUSATIVE = "вирусную культуру (Улучшенная регенерация)",
		INSTRUMENTAL = "вирусной культурой (Улучшенная регенерация)",
		PREPOSITIONAL = "вирусной культуре (Улучшенная регенерация)",
	)

/obj/item/reagent_containers/cup/bottle/stealth_necrosis
	name = "Necroeyrosis culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Некроз\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/stealth_necrosis

/obj/item/reagent_containers/cup/bottle/stealth_necrosis/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Некроз)",
		GENITIVE = "вирусной культуры (Некроз)",
		DATIVE = "вирусной культуре (Некроз)",
		ACCUSATIVE = "вирусную культуру (Некроз)",
		INSTRUMENTAL = "вирусной культурой (Некроз)",
		PREPOSITIONAL = "вирусной культуре (Некроз)",
	)

/obj/item/reagent_containers/cup/bottle/pre_kingstons
	name = "Neverlasting Stranger culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Синдром Кингстона\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/pre_kingstons

/obj/item/reagent_containers/cup/bottle/pre_kingstons/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Синдром Кингстона)",
		GENITIVE = "вирусной культуры (Синдром Кингстона)",
		DATIVE = "вирусной культуре (Синдром Кингстона)",
		ACCUSATIVE = "вирусную культуру (Синдром Кингстона)",
		INSTRUMENTAL = "вирусной культурой (Синдром Кингстона)",
		PREPOSITIONAL = "вирусной культуре (Синдром Кингстона)",
	)

/obj/item/reagent_containers/cup/bottle/love
	name = "love"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Любовь\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/love

/obj/item/reagent_containers/cup/bottle/love/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Любовь)",
		GENITIVE = "вирусной культуры (Любовь)",
		DATIVE = "вирусной культуре (Любовь)",
		ACCUSATIVE = "вирусную культуру (Любовь)",
		INSTRUMENTAL = "вирусной культурой (Любовь)",
		PREPOSITIONAL = "вирусной культуре (Любовь)",
	)

/obj/item/reagent_containers/cup/bottle/aggression
	name = "aggression"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Агрессия\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/aggression

/obj/item/reagent_containers/cup/bottle/aggression/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Агрессия)",
		GENITIVE = "вирусной культуры (Агрессия)",
		DATIVE = "вирусной культуре (Агрессия)",
		ACCUSATIVE = "вирусную культуру (Агрессия)",
		INSTRUMENTAL = "вирусной культурой (Агрессия)",
		PREPOSITIONAL = "вирусной культуре (Агрессия)",
	)

/obj/item/reagent_containers/cup/bottle/obsession
	name = "obsession"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Одержимость\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/obsession

/obj/item/reagent_containers/cup/bottle/obsession/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Одержимость)",
		GENITIVE = "вирусной культуры (Одержимость)",
		DATIVE = "вирусной культуре (Одержимость)",
		ACCUSATIVE = "вирусную культуру (Одержимость)",
		INSTRUMENTAL = "вирусной культурой (Одержимость)",
		PREPOSITIONAL = "вирусной культуре (Одержимость)",
	)

/obj/item/reagent_containers/cup/bottle/confusion
	name = "confusion"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Замешательство\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/confusion

/obj/item/reagent_containers/cup/bottle/confusion/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Замешательство)",
		GENITIVE = "вирусной культуры (Замешательство)",
		DATIVE = "вирусной культуре (Замешательство)",
		ACCUSATIVE = "вирусную культуру (Замешательство)",
		INSTRUMENTAL = "вирусной культурой (Замешательство)",
		PREPOSITIONAL = "вирусной культуре (Замешательство)",
	)

/obj/item/reagent_containers/cup/bottle/bones
	name = "bones"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Кости\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/bones

/obj/item/reagent_containers/cup/bottle/bones/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Кости)",
		GENITIVE = "вирусной культуры (Кости)",
		DATIVE = "вирусной культуре (Кости)",
		ACCUSATIVE = "вирусную культуру (Кости)",
		INSTRUMENTAL = "вирусной культурой (Кости)",
		PREPOSITIONAL = "вирусной культуре (Кости)",
	)

/obj/item/reagent_containers/cup/bottle/limb_throw
	name = "limb_throw"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Отстреливание конечностей\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/limb_throw

/obj/item/reagent_containers/cup/bottle/limb_throw/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Отстреливание конечностей)",
		GENITIVE = "вирусной культуры (Отстреливание конечностей)",
		DATIVE = "вирусной культуре (Отстреливание конечностей)",
		ACCUSATIVE = "вирусную культуру (Отстреливание конечностей)",
		INSTRUMENTAL = "вирусной культурой (Отстреливание конечностей)",
		PREPOSITIONAL = "вирусной культуре (Отстреливание конечностей)",
	)

/obj/item/reagent_containers/cup/bottle/laugh
	name = "laugh"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Смех\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/laugh

/obj/item/reagent_containers/cup/bottle/laugh/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Смех)",
		GENITIVE = "вирусной культуры (Смех)",
		DATIVE = "вирусной культуре (Смех)",
		ACCUSATIVE = "вирусную культуру (Смех)",
		INSTRUMENTAL = "вирусной культурой (Смех)",
		PREPOSITIONAL = "вирусной культуре (Смех)",
	)

/obj/item/reagent_containers/cup/bottle/moan
	name = "moan"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Стоны\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/moan

/obj/item/reagent_containers/cup/bottle/moan/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Стоны)",
		GENITIVE = "вирусной культуры (Стоны)",
		DATIVE = "вирусной культуре (Стоны)",
		ACCUSATIVE = "вирусную культуру (Стоны)",
		INSTRUMENTAL = "вирусной культурой (Стоны)",
		PREPOSITIONAL = "вирусной культуре (Стоны)",
	)

/obj/item/reagent_containers/cup/bottle/infection
	name = "infection"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Инфекция\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/infection

/obj/item/reagent_containers/cup/bottle/infection/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Инфекция)",
		GENITIVE = "вирусной культуры (Инфекция)",
		DATIVE = "вирусной культуре (Инфекция)",
		ACCUSATIVE = "вирусную культуру (Инфекция)",
		INSTRUMENTAL = "вирусной культурой (Инфекция)",
		PREPOSITIONAL = "вирусной культуре (Инфекция)",
	)

/obj/item/reagent_containers/cup/bottle/loyalty
	name = "loyalty"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Преданность\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/loyalty

/obj/item/reagent_containers/cup/bottle/loyalty/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Преданность)",
		GENITIVE = "вирусной культуры (Преданность)",
		DATIVE = "вирусной культуре (Преданность)",
		ACCUSATIVE = "вирусную культуру (Преданность)",
		INSTRUMENTAL = "вирусной культурой (Преданность)",
		PREPOSITIONAL = "вирусной культуре (Преданность)",
	)

/obj/item/reagent_containers/cup/bottle/pre_loyalty
	name = "pre_loyalty"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Пре-преданность\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/pre_loyalty

/obj/item/reagent_containers/cup/bottle/pre_loyalty/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Пре-преданность)",
		GENITIVE = "вирусной культуры (Пре-преданность)",
		DATIVE = "вирусной культуре (Пре-преданность)",
		ACCUSATIVE = "вирусную культуру (Пре-преданность)",
		INSTRUMENTAL = "вирусной культурой (Пре-преданность)",
		PREPOSITIONAL = "вирусной культуре (Пре-преданность)",
	)

/obj/item/reagent_containers/cup/bottle/retrovirus
	name = "Retrovirus culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Ретровирус\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/dna_retrovirus

/obj/item/reagent_containers/cup/bottle/retrovirus/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Ретровирус)",
		GENITIVE = "вирусной культуры (Ретровирус)",
		DATIVE = "вирусной культуре (Ретровирус)",
		ACCUSATIVE = "вирусную культуру (Ретровирус)",
		INSTRUMENTAL = "вирусной культурой (Ретровирус)",
		PREPOSITIONAL = "вирусной культуре (Ретровирус)",
	)

/obj/item/reagent_containers/cup/bottle/gbs
	name = "GBS culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"ГБС+\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	amount_per_transfer_from_this = 5
	spawned_disease = /datum/disease/virus/gbs

/obj/item/reagent_containers/cup/bottle/gbs/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (ГБС+)",
		GENITIVE = "вирусной культуры (ГБС+)",
		DATIVE = "вирусной культуре (ГБС+)",
		ACCUSATIVE = "вирусную культуру (ГБС+)",
		INSTRUMENTAL = "вирусной культурой (ГБС+)",
		PREPOSITIONAL = "вирусной культуре (ГБС+)",
	)

/obj/item/reagent_containers/cup/bottle/fake_gbs
	name = "GBS culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"ГБС-\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/fake_gbs

/obj/item/reagent_containers/cup/bottle/fake_gbs/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (ГБС-)",
		GENITIVE = "вирусной культуры (ГБС-)",
		DATIVE = "вирусной культуре (ГБС-)",
		ACCUSATIVE = "вирусную культуру (ГБС-)",
		INSTRUMENTAL = "вирусной культурой (ГБС-)",
		PREPOSITIONAL = "вирусной культуре (ГБС-)",
	)

/obj/item/reagent_containers/cup/bottle/brainrot
	name = "Brainrot culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Мозговая гниль\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/brainrot

/obj/item/reagent_containers/cup/bottle/brainrot/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Мозговая гниль)",
		GENITIVE = "вирусной культуры (Мозговая гниль)",
		DATIVE = "вирусной культуре (Мозговая гниль)",
		ACCUSATIVE = "вирусную культуру (Мозговая гниль)",
		INSTRUMENTAL = "вирусной культурой (Мозговая гниль)",
		PREPOSITIONAL = "вирусной культуре (Мозговая гниль)",
	)

/obj/item/reagent_containers/cup/bottle/magnitis
	name = "Magnitis culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Магнитис\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/magnitis

/obj/item/reagent_containers/cup/bottle/magnitis/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Магнитис)",
		GENITIVE = "вирусной культуры (Магнитис)",
		DATIVE = "вирусной культуре (Магнитис)",
		ACCUSATIVE = "вирусную культуру (Магнитис)",
		INSTRUMENTAL = "вирусной культурой (Магнитис)",
		PREPOSITIONAL = "вирусной культуре (Магнитис)",
	)

/obj/item/reagent_containers/cup/bottle/wizarditis
	name = "Wizarditis culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Визардис\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/wizarditis

/obj/item/reagent_containers/cup/bottle/wizarditis/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Визардис)",
		GENITIVE = "вирусной культуры (Визардис)",
		DATIVE = "вирусной культуре (Визардис)",
		ACCUSATIVE = "вирусную культуру (Визардис)",
		INSTRUMENTAL = "вирусной культурой (Визардис)",
		PREPOSITIONAL = "вирусной культуре (Визардис)",
	)

/obj/item/reagent_containers/cup/bottle/anxiety
	name = "Severe Anxiety culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Сильное беспокойство\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/anxiety

/obj/item/reagent_containers/cup/bottle/anxiety/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Сильное беспокойство)",
		GENITIVE = "вирусной культуры (Сильное беспокойство)",
		DATIVE = "вирусной культуре (Сильное беспокойство)",
		ACCUSATIVE = "вирусную культуру (Сильное беспокойство)",
		INSTRUMENTAL = "вирусной культурой (Сильное беспокойство)",
		PREPOSITIONAL = "вирусной культуре (Сильное беспокойство)",
	)

/obj/item/reagent_containers/cup/bottle/beesease
	name = "Beesease culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Пчелораза\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/beesease

/obj/item/reagent_containers/cup/bottle/beesease/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Пчелораза)",
		GENITIVE = "вирусной культуры (Пчелораза)",
		DATIVE = "вирусной культуре (Пчелораза)",
		ACCUSATIVE = "вирусную культуру (Пчелораза)",
		INSTRUMENTAL = "вирусной культурой (Пчелораза)",
		PREPOSITIONAL = "вирусной культуре (Пчелораза)",
	)

/obj/item/reagent_containers/cup/bottle/fluspanish
	name = "Spanish flu culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Испанский Грипп\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/fluspanish

/obj/item/reagent_containers/cup/bottle/fluspanish/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Испанский Грипп)",
		GENITIVE = "вирусной культуры (Испанский Грипп)",
		DATIVE = "вирусной культуре (Испанский Грипп)",
		ACCUSATIVE = "вирусную культуру (Испанский Грипп)",
		INSTRUMENTAL = "вирусной культурой (Испанский Грипп)",
		PREPOSITIONAL = "вирусной культуре (Испанский Грипп)",
	)

/obj/item/reagent_containers/cup/bottle/tuberculosis
	name = "Fungal Tuberculosis culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Грибковый туберкулёз\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/tuberculosis

/obj/item/reagent_containers/cup/bottle/tuberculosis/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Грибковый туберкулёз)",
		GENITIVE = "вирусной культуры (Грибковый туберкулёз)",
		DATIVE = "вирусной культуре (Грибковый туберкулёз)",
		ACCUSATIVE = "вирусную культуру (Грибковый туберкулёз)",
		INSTRUMENTAL = "вирусной культурой (Грибковый туберкулёз)",
		PREPOSITIONAL = "вирусной культуре (Грибковый туберкулёз)",
	)

/obj/item/reagent_containers/cup/bottle/regeneration
	name = "Regeneration culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Восстановление\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/heal

/obj/item/reagent_containers/cup/bottle/regeneration/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Восстановление)",
		GENITIVE = "вирусной культуры (Восстановление)",
		DATIVE = "вирусной культуре (Восстановление)",
		ACCUSATIVE = "вирусную культуру (Восстановление)",
		INSTRUMENTAL = "вирусной культурой (Восстановление)",
		PREPOSITIONAL = "вирусной культуре (Восстановление)",
	)

/obj/item/reagent_containers/cup/bottle/sensory_restoration
	name = "Sensory Restoration culture bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится вирусная культура \"Сенсорное восстановление\"."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	spawned_disease = /datum/disease/virus/advance/preset/sensory_restoration

/obj/item/reagent_containers/cup/bottle/sensory_restoration/get_ru_names()
	return alist(
		NOMINATIVE = "вирусная культура (Сенсорное восстановление)",
		GENITIVE = "вирусной культуры (Сенсорное восстановление)",
		DATIVE = "вирусной культуре (Сенсорное восстановление)",
		ACCUSATIVE = "вирусную культуру (Сенсорное восстановление)",
		INSTRUMENTAL = "вирусной культурой (Сенсорное восстановление)",
		PREPOSITIONAL = "вирусной культуре (Сенсорное восстановление)",
	)

/obj/item/reagent_containers/cup/bottle/tuberculosiscure
	name = "BVAK bottle"
	desc = "Небольшая стеклянная бутылочка, внутри находится смесь лекарственных веществ для лечения био-вирусов."
	icon_state = "wide_bottle"
	item_state = "wide_bottle"
	list_reagents = list(/datum/reagent/medicine/atropine = 5, /datum/reagent/medicine/epinephrine = 5, /datum/reagent/medicine/salbutamol = 10, /datum/reagent/medicine/spaceacillin = 10)

/obj/item/reagent_containers/cup/bottle/tuberculosiscure/get_short_name()
	return "Антидот"

/obj/item/reagent_containers/cup/bottle/tuberculosiscure/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Био-вирусный антидот)",
		GENITIVE = "бутылки (Био-вирусный антидот)",
		DATIVE = "бутылке (Био-вирусный антидот)",
		ACCUSATIVE = "бутылку (Био-вирусный антидот)",
		INSTRUMENTAL = "бутылкой (Био-вирусный антидот)",
		PREPOSITIONAL = "бутылке (Био-вирусный антидот)",
	)

/obj/item/reagent_containers/cup/bottle/zombiecure1
	name = "Anti-Plague Sequence Alpha bottle"
	desc = "Небольшой флакон, содержащий 50 единиц противовирусной сыворотки Альфа. Предотвращает заражение, лечит заражение 1-го уровня."
	list_reagents = list(/datum/reagent/zombie_cure = 50)

/obj/item/reagent_containers/cup/bottle/zombiecure1/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Противовирусная сыворотка Альфа)",
		GENITIVE = "бутылки (Противовирусная сыворотка Альфа)",
		DATIVE = "бутылке (Противовирусная сыворотка Альфа)",
		ACCUSATIVE = "бутылку (Противовирусная сыворотка Альфа)",
		INSTRUMENTAL = "бутылкой (Противовирусная сыворотка Альфа)",
		PREPOSITIONAL = "бутылке (Противовирусная сыворотка Альфа)",
	)

/obj/item/reagent_containers/cup/bottle/zombiecure2
	name = "Anti-Plague Sequence Beta bottle"
	desc = "Небольшой флакон, содержащий 50 единиц противовирусной сыворотки Бета. Ослабляет зомби, лечит слабые заражения."
	list_reagents = list(/datum/reagent/zombie_cure/second = 50)

/obj/item/reagent_containers/cup/bottle/zombiecure2/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Противовирусная сыворотка Бета)",
		GENITIVE = "бутылки (Противовирусная сыворотка Бета)",
		DATIVE = "бутылке (Противовирусная сыворотка Бета)",
		ACCUSATIVE = "бутылку (Противовирусная сыворотка Бета)",
		INSTRUMENTAL = "бутылкой (Противовирусная сыворотка Бета)",
		PREPOSITIONAL = "бутылке (Противовирусная сыворотка Бета)",
	)

/obj/item/reagent_containers/cup/bottle/zombiecure3
	name = "Anti-Plague Sequence Gamma bottle"
	desc = "Небольшой флакон, содержащий 50 единиц противовирусной сыворотки Гамма. Снижает исцеление зомби. Лечит заражение 5-й стадии и замедляет заражение 6-й стадии."
	list_reagents = list(/datum/reagent/zombie_cure/third = 50)

/obj/item/reagent_containers/cup/bottle/zombiecure3/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Противовирусная сыворотка Гамма)",
		GENITIVE = "бутылки (Противовирусная сыворотка Гамма)",
		DATIVE = "бутылке (Противовирусная сыворотка Гамма)",
		ACCUSATIVE = "бутылку (Противовирусная сыворотка Гамма)",
		INSTRUMENTAL = "бутылкой (Противовирусная сыворотка Гамма)",
		PREPOSITIONAL = "бутылке (Противовирусная сыворотка Гамма)",
	)

/obj/item/reagent_containers/cup/bottle/zombiecure4
	name = "Anti-Plague Sequence Omega bottle"
	desc = "Небольшой флакон, содержащий 50 единиц противовирусной сыворотки Омега. Лечит все случаи некротизирующей чумы. Также исцеляет мёртвые конечности."
	list_reagents = list(/datum/reagent/zombie_cure/fourth = 50)

/obj/item/reagent_containers/cup/bottle/zombiecure4/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Противовирусная сыворотка Омега)",
		GENITIVE = "бутылки (Противовирусная сыворотка Омега)",
		DATIVE = "бутылке (Противовирусная сыворотка Омега)",
		ACCUSATIVE = "бутылку (Противовирусная сыворотка Омега)",
		INSTRUMENTAL = "бутылкой (Противовирусная сыворотка Омега)",
		PREPOSITIONAL = "бутылке (Противовирусная сыворотка Омега)",
	)

/obj/item/reagent_containers/cup/bottle/monkeylangue
	name = "bottle of monkey language potion"
	desc = "Небольшая стеклянная бутылочка, внутри находится вещество, заставляющее выпившего выучить обезьяний язык. Удивительно."
	icon_state = "round_bottle"
	item_state = "round_bottle"
	list_reagents = list(/datum/reagent/monkeylanguage = 30)

/obj/item/reagent_containers/cup/bottle/monkeylangue/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка (Обезьяний язык)",
		GENITIVE = "бутылки (Обезьяний язык)",
		DATIVE = "бутылке (Обезьяний язык)",
		ACCUSATIVE = "бутылку (Обезьяний язык)",
		INSTRUMENTAL = "бутылкой (Обезьяний язык)",
		PREPOSITIONAL = "бутылке (Обезьяний язык)",
	)

// MARK: Syrup bottles
// Basically an unspillable cup that transfers reagents upon clicking on it with a cup
/obj/item/reagent_containers/cup/bottle/syrup_bottle
	name = "syrup bottle"
	desc = "Стеклянная бутылка для сиропа, предназначенного для добавления в кофе. Оснащена удобным дозатором."
	icon = 'icons/obj/food/containers.dmi'
	icon_state = "syrup"
	base_icon_state = "syrup"
	possible_transfer_amounts = list(5, 10)
	volume = 50
	amount_per_transfer_from_this = 5
	materials = list(MAT_GLASS = 500)
	can_lid = FALSE
	fill_icon_thresholds = list(20, 40, 60, 80, 100)

/obj/item/reagent_containers/cup/bottle/syrup_bottle/Initialize(mapload)
	. = ..()
	// this is not done via initial_reagent_flags because it represents state
	update_container_flags(SEALED_CONTAINER | TRANSPARENT)

/obj/item/reagent_containers/cup/bottle/syrup_bottle/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка для сиропа",
		GENITIVE = "бутылки для сиропа",
		DATIVE = "бутылке для сиропа",
		ACCUSATIVE = "бутылку для сиропа",
		INSTRUMENTAL = "бутылкой для сиропа",
		PREPOSITIONAL = "бутылке для сиропа"
	)

/obj/item/reagent_containers/cup/bottle/syrup_bottle/examine(mob/user)
	. = ..()
	. += span_notice("Используйте [EXAMINE_HINT("ALT+ЛКМ")], чтобы [is_open_container() ? "надеть" : "снять"] крышку-дозатор.")
	. += span_notice("Используйте контейнер на [declent_ru(PREPOSITIONAL)], чтобы переместить в него содержимое бутылки.")

/obj/item/reagent_containers/cup/bottle/syrup_bottle/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	. = ..()

	context[SCREENTIP_CONTEXT_ALT_LMB] = is_open_container() ? "Надеть крышку-дозатор" : "Снять крышку-дозатор"
	if(!is_open_container() && held_item?.is_refillable())
		context[SCREENTIP_CONTEXT_LMB] = "Использовать дозатор"

	return CONTEXTUAL_SCREENTIP_SET

//when you attack the syrup bottle with a container it refills it
/obj/item/reagent_containers/cup/bottle/syrup_bottle/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!is_open_container() && tool.is_refillable())
		return refillable_act(user, tool)
	return ..()

/obj/item/reagent_containers/cup/bottle/syrup_bottle/proc/refillable_act(mob/user, obj/item/tool)
	if(!reagents.total_volume)
		balloon_alert(user, "пусто!")
		return ITEM_INTERACT_BLOCKING
	if(tool.reagents.holder_full())
		balloon_alert(user, "контейнер полон!")
		return ITEM_INTERACT_BLOCKING

	var/transfer_amount = round(reagents.trans_to(tool, amount_per_transfer_from_this), CHEMICAL_VOLUME_ROUNDING)
	if(transfer_amount)
		balloon_alert(user, "перемещено [transfer_amount] единиц[DECL_A_Y_0(transfer_amount)] вещества")
	flick("syrup_anim", src)
	tool.update_appearance()
	update_appearance()
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/bottle/syrup_bottle/update_icon_state()
	. = ..()
	if(is_open_container())
		icon_state = "syrup_open"
	else
		icon_state = "syrup"

/obj/item/reagent_containers/cup/bottle/syrup_bottle/click_alt(mob/user)
	if(is_open_container())
		balloon_alert(user, "крышка-дозатор надета")
		update_container_flags(SEALED_CONTAINER | TRANSPARENT)
	else
		balloon_alert(user, "крышка-дозатор снята")
		reset_container_flags()

	update_appearance()
	return CLICK_ACTION_SUCCESS


//types of syrups

/obj/item/reagent_containers/cup/bottle/syrup_bottle/caramel
	name = "bottle of caramel syrup"
	desc = "Стеклянная бутылка для сиропа, предназначенного для добавления в кофе. Оснащена удобным дозатором. \
			Содержит карамелизированный сахар, также известный как карамель. Очень липкий."
	list_reagents = list(/datum/reagent/consumable/caramel = 50)

/obj/item/reagent_containers/cup/bottle/syrup_bottle/caramel/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка для сиропа (Карамель)",
		GENITIVE = "бутылки для сиропа (Карамель)",
		DATIVE = "бутылке для сиропа (Карамель)",
		ACCUSATIVE = "бутылку для сиропа (Карамель)",
		INSTRUMENTAL = "бутылкой для сиропа (Карамель)",
		PREPOSITIONAL = "бутылке для сиропа (Карамель)"
	)

/obj/item/reagent_containers/cup/bottle/syrup_bottle/liqueur
	name = "bottle of coffee liqueur syrup"
	desc = "Стеклянная бутылка для сиропа, предназначенного для добавления в кофе. Оснащена удобным дозатором. \
			Содержит мексиканский ликёр \"Калуа\". В производстве с 1936 года!"
	list_reagents = list(/datum/reagent/consumable/ethanol/kahlua = 50)

/obj/item/reagent_containers/cup/bottle/syrup_bottle/liqueur/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка для сиропа (Калуа)",
		GENITIVE = "бутылки для сиропа (Калуа)",
		DATIVE = "бутылке для сиропа (Калуа)",
		ACCUSATIVE = "бутылку для сиропа (Калуа)",
		INSTRUMENTAL = "бутылкой для сиропа (Калуа)",
		PREPOSITIONAL = "бутылке для сиропа (Калуа)"
	)
