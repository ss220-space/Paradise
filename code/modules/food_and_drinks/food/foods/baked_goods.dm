
//////////////////////
//		Cakes		//
//////////////////////

/obj/item/reagent_containers/food/snacks/sliceable/carrotcake
	name = "carrot cake"
	gender = MALE
	desc = "Любимый десерт одного ушастого хитреца. И это не ложь."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "carrotcake"
	slice_path = /obj/item/reagent_containers/food/snacks/carrotcakeslice
	slices_num = 5
	bitesize = 3
	filling_color = "#FFD675"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/medicine/oculine = 10, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 5, "сладости" = 2, "моркови" = 1)
	foodtype = SUGAR | GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/sliceable/carrotcake/get_ru_names()
	return alist(
		NOMINATIVE = "морковный торт",
		GENITIVE = "морковного торта",
		DATIVE = "морковному торту",
		ACCUSATIVE = "морковный торт",
		INSTRUMENTAL = "морковным тортом",
		PREPOSITIONAL = "морковном торте",
	)

/obj/item/reagent_containers/food/snacks/carrotcakeslice
	name = "carrot cake slice"
	gender = MALE
	desc = "Говорят, морковь полезна для глаз. И это тоже не ложь."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "carrotcake_slice"
	trash = /obj/item/trash/plate
	filling_color = "#FFD675"
	tastes = list("торта" = 5, "сладости" = 2, "моркови" = 1)
	foodtype = SUGAR | GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/carrotcakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок морковного торта",
		GENITIVE = "куска морковного торта",
		DATIVE = "куску морковного торта",
		ACCUSATIVE = "кусок морковного торта",
		INSTRUMENTAL = "куском морковного торта",
		PREPOSITIONAL = "куске морковного торта",
	)

/obj/item/reagent_containers/food/snacks/sliceable/braincake
	name = "brain cake"
	gender = MALE
	desc = "Мягкое и подозрительно податливое подобие торта."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "braincake"
	slice_path = /obj/item/reagent_containers/food/snacks/braincakeslice
	slices_num = 5
	filling_color = "#E6AEDB"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 10, /datum/reagent/consumable/nutriment = 10, /datum/reagent/medicine/mannitol = 10, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 5, "сладости" = 2, "мозгов" = 1)
	foodtype = SUGAR | GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/sliceable/braincake/get_ru_names()
	return alist(
		NOMINATIVE = "торт из мозгов",
		GENITIVE = "торта из мозгов",
		DATIVE = "торту из мозгов",
		ACCUSATIVE = "торт из мозгов",
		INSTRUMENTAL = "тортом из мозгов",
		PREPOSITIONAL = "торте из мозгов",
	)

/obj/item/reagent_containers/food/snacks/braincakeslice
	name = "brain cake slice"
	gender = MALE
	desc = "Кто бы мог подумать, что мозги такие вкусные?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "braincakeslice"
	trash = /obj/item/trash/plate
	filling_color = "#E6AEDB"
	tastes = list("торта" = 5, "сладости" = 2, "мозгов" = 1)
	foodtype = SUGAR | GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/braincakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок торта из мозгов",
		GENITIVE = "куска торта из мозгов",
		DATIVE = "куску торта из мозгов",
		ACCUSATIVE = "кусок торта из мозгов",
		INSTRUMENTAL = "куском торта из мозгов",
		PREPOSITIONAL = "куске торта из мозгов",
	)

/obj/item/reagent_containers/food/snacks/sliceable/cheesecake
	name = "cheese cake"
	gender = MALE
	desc = "Опасно высокая концентрация сыра."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "cheesecake"
	slice_path = /obj/item/reagent_containers/food/snacks/cheesecakeslice
	slices_num = 5
	filling_color = "#FAF7AF"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 4, "сливочного сыра" = 3)
	foodtype = SUGAR | GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/sliceable/cheesecake/get_ru_names()
	return alist(
		NOMINATIVE = "чизкейк",
		GENITIVE = "чизкейка",
		DATIVE = "чизкейку",
		ACCUSATIVE = "чизкейк",
		INSTRUMENTAL = "чизкейком",
		PREPOSITIONAL = "чизкейке",
	)

/obj/item/reagent_containers/food/snacks/cheesecakeslice
	name = "cheese cake slice"
	gender = MALE
	desc = "Сплошное сырное удовольствие."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "cheesecake_slice"
	trash = /obj/item/trash/plate
	filling_color = "#FAF7AF"
	tastes = list("торта" = 4, "сливочного сыра" = 3)
	foodtype = SUGAR | GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/cheesecakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок чизкейка",
		GENITIVE = "куска чизкейка",
		DATIVE = "куску чизкейка",
		ACCUSATIVE = "кусок чизкейка",
		INSTRUMENTAL = "куском чизкейка",
		PREPOSITIONAL = "куске чизкейка",
	)

/obj/item/reagent_containers/food/snacks/sliceable/plaincake
	name = "vanilla cake"
	gender = MALE
	desc = "Простой торт. И вовсе не ложь."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "plaincake"
	slice_path = /obj/item/reagent_containers/food/snacks/plaincakeslice
	slices_num = 5
	bitesize = 3
	filling_color = "#F7EDD5"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 5, "ванили" = 1, "сладости" = 2)
	foodtype = SUGAR | GRAIN

/obj/item/reagent_containers/food/snacks/sliceable/plaincake/get_ru_names()
	return alist(
		NOMINATIVE = "ванильный торт",
		GENITIVE = "ванильного торта",
		DATIVE = "ванильному торту",
		ACCUSATIVE = "ванильный торт",
		INSTRUMENTAL = "ванильным тортом",
		PREPOSITIONAL = "ванильном торте",
	)

/obj/item/reagent_containers/food/snacks/plaincakeslice
	name = "vanilla cake slice"
	gender = MALE
	desc = "Простой кусок торта. Всем хватит."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "plaincake_slice"
	trash = /obj/item/trash/plate
	filling_color = "#F7EDD5"
	tastes = list("торта" = 5, "ванили" = 1, "сладости" = 2)
	foodtype = SUGAR | GRAIN

/obj/item/reagent_containers/food/snacks/plaincakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок ванильного торта",
		GENITIVE = "куска ванильного торта",
		DATIVE = "куску ванильного торта",
		ACCUSATIVE = "кусок ванильного торта",
		INSTRUMENTAL = "куском ванильного торта",
		PREPOSITIONAL = "куске ванильного торта",
	)

/obj/item/reagent_containers/food/snacks/sliceable/orangecake
	name = "orange cake"
	gender = MALE
	desc = "Коржи с ярким ароматом апельсина."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "orangecake"
	slice_path = /obj/item/reagent_containers/food/snacks/orangecakeslice
	slices_num = 5
	bitesize = 3
	filling_color = "#FADA8E"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 5, "сладости" = 2, "апельсинов" = 2)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/sliceable/orangecake/get_ru_names()
	return alist(
		NOMINATIVE = "апельсиновый торт",
		GENITIVE = "апельсинового торта",
		DATIVE = "апельсиновому торту",
		ACCUSATIVE = "апельсиновый торт",
		INSTRUMENTAL = "апельсиновым тортом",
		PREPOSITIONAL = "апельсиновом торте",
	)

/obj/item/reagent_containers/food/snacks/orangecakeslice
	name = "orange cake slice"
	gender = MALE
	desc = "Пахнет свежим апельсином."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "orangecake_slice"
	trash = /obj/item/trash/plate
	filling_color = "#FADA8E"
	tastes = list("торта" = 5, "сладости" = 2, "апельсинов" = 2)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/orangecakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок апельсинового торта",
		GENITIVE = "куска апельсинового торта",
		DATIVE = "куску апельсинового торта",
		ACCUSATIVE = "кусок апельсинового торта",
		INSTRUMENTAL = "куском апельсинового торта",
		PREPOSITIONAL = "куске апельсинового торта",
	)

/obj/item/reagent_containers/food/snacks/sliceable/bananacake
	name = "banana cake"
	gender = MALE
	desc = "В коржи добавлены бананы."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "bananacake"
	slice_path = /obj/item/reagent_containers/food/snacks/bananacakeslice
	slices_num = 5
	bitesize = 3
	filling_color = "#FADA8E"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 5, "сладости" = 2, "банана" = 2)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/sliceable/bananacake/get_ru_names()
	return alist(
		NOMINATIVE = "банановый торт",
		GENITIVE = "бананового торта",
		DATIVE = "банановому торту",
		ACCUSATIVE = "банановый торт",
		INSTRUMENTAL = "банановым тортом",
		PREPOSITIONAL = "банановом торте",
	)

/obj/item/reagent_containers/food/snacks/bananacakeslice
	name = "banana cake slice"
	gender = MALE
	desc = "Кусок торта с нежной банановой начинкой."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "bananacake_slice"
	trash = /obj/item/trash/plate
	filling_color = "#FADA8E"
	tastes = list("торта" = 5, "сладости" = 2, "банана" = 2)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/bananacakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок бананового торта",
		GENITIVE = "куска бананового торта",
		DATIVE = "куску бананового торта",
		ACCUSATIVE = "кусок бананового торта",
		INSTRUMENTAL = "куском бананового торта",
		PREPOSITIONAL = "куске бананового торта",
	)

/obj/item/reagent_containers/food/snacks/sliceable/limecake
	name = "lime cake"
	gender = MALE
	desc = "Торт с приятной кислинкой лайма."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "limecake"
	bitesize = 3
	slice_path = /obj/item/reagent_containers/food/snacks/limecakeslice
	slices_num = 5
	filling_color = "#CBFA8E"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 5, "сладости" = 2, "невыносимой кислятины" = 2)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/sliceable/limecake/get_ru_names()
	return alist(
		NOMINATIVE = "лаймовый торт",
		GENITIVE = "лаймового торта",
		DATIVE = "лаймовому торту",
		ACCUSATIVE = "лаймовый торт",
		INSTRUMENTAL = "лаймовым тортом",
		PREPOSITIONAL = "лаймовом торте",
	)

/obj/item/reagent_containers/food/snacks/limecakeslice
	name = "lime cake slice"
	gender = MALE
	desc = "Кусок торта с лаймом."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "limecake_slice"
	trash = /obj/item/trash/plate
	filling_color = "#CBFA8E"
	tastes = list("торта" = 5, "сладости" = 2, "невыносимой кислятины" = 2)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/limecakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок лаймового торта",
		GENITIVE = "куска лаймового торта",
		DATIVE = "куску лаймового торта",
		ACCUSATIVE = "кусок лаймового торта",
		INSTRUMENTAL = "куском лаймового торта",
		PREPOSITIONAL = "куске лаймового торта",
	)

/obj/item/reagent_containers/food/snacks/sliceable/lemoncake
	name = "lemon cake"
	gender = MALE
	desc = "В тесто добавлен лимон."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "lemoncake"
	slice_path = /obj/item/reagent_containers/food/snacks/lemoncakeslice
	slices_num = 5
	bitesize = 3
	filling_color = "#FAFA8E"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 5, "сладости" = 2, "кислинки" = 2)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/sliceable/lemoncake/get_ru_names()
	return alist(
		NOMINATIVE = "лимонный торт",
		GENITIVE = "лимонного торта",
		DATIVE = "лимонному торту",
		ACCUSATIVE = "лимонный торт",
		INSTRUMENTAL = "лимонным тортом",
		PREPOSITIONAL = "лимонном торте",
	)

/obj/item/reagent_containers/food/snacks/lemoncakeslice
	name = "lemon cake slice"
	gender = MALE
	desc = "Кусок ароматного торта с лимоном."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "lemoncake_slice"
	trash = /obj/item/trash/plate
	filling_color = "#FAFA8E"
	tastes = list("торта" = 5, "сладости" = 2, "кислинки" = 2)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/lemoncakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок лимонного торта",
		GENITIVE = "куска лимонного торта",
		DATIVE = "куску лимонного торта",
		ACCUSATIVE = "кусок лимонного торта",
		INSTRUMENTAL = "куском лимонного торта",
		PREPOSITIONAL = "куске лимонного торта",
	)

/obj/item/reagent_containers/food/snacks/sliceable/chocolatecake
	name = "chocolate cake"
	gender = MALE
	desc = "Всё становится лучше, если добавить шоколад."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "chocolatecake"
	slice_path = /obj/item/reagent_containers/food/snacks/chocolatecakeslice
	slices_num = 5
	bitesize = 3
	filling_color = "#805930"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 5, "сладости" = 1, "шоколада" = 4)
	foodtype = SUGAR | GRAIN

/obj/item/reagent_containers/food/snacks/sliceable/chocolatecake/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадный торт",
		GENITIVE = "шоколадного торта",
		DATIVE = "шоколадному торту",
		ACCUSATIVE = "шоколадный торт",
		INSTRUMENTAL = "шоколадным тортом",
		PREPOSITIONAL = "шоколадном торте",
	)

/obj/item/reagent_containers/food/snacks/chocolatecakeslice
	name = "chocolate cake slice"
	gender = MALE
	desc = "Шоколада хватит на всех."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "chocolatecake_slice"
	trash = /obj/item/trash/plate
	filling_color = "#805930"
	tastes = list("торта" = 5, "сладости" = 1, "шоколада" = 4)
	foodtype = SUGAR | GRAIN

/obj/item/reagent_containers/food/snacks/chocolatecakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок шоколадного торта",
		GENITIVE = "куска шоколадного торта",
		DATIVE = "куску шоколадного торта",
		ACCUSATIVE = "кусок шоколадного торта",
		INSTRUMENTAL = "куском шоколадного торта",
		PREPOSITIONAL = "куске шоколадного торта",
	)

/obj/item/reagent_containers/food/snacks/sliceable/chocolatecake/liarscake
	desc = "Торт — это ложь."
	icon_state = "liars_cake"
	slice_path = /obj/item/reagent_containers/food/snacks/chocolatecakeslice/liarsslice

/obj/item/reagent_containers/food/snacks/chocolatecakeslice/liarsslice
	desc = "Торт — это ложь."
	icon_state = "liars_slice"

/obj/item/reagent_containers/food/snacks/sliceable/birthdaycake
	name = "birthday cake"
	gender = MALE
	desc = "С днём рождения!"
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "birthdaycake"
	slice_path = /obj/item/reagent_containers/food/snacks/birthdaycakeslice
	slices_num = 5
	filling_color = "#FFD6D6"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/sprinkles = 10, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 5, "сладости" = 1)
	foodtype = SUGAR | GRAIN

/obj/item/reagent_containers/food/snacks/sliceable/birthdaycake/get_ru_names()
	return alist(
		NOMINATIVE = "праздничный торт",
		GENITIVE = "праздничного торта",
		DATIVE = "праздничному торту",
		ACCUSATIVE = "праздничный торт",
		INSTRUMENTAL = "праздничным тортом",
		PREPOSITIONAL = "праздничном торте",
	)

/obj/item/reagent_containers/food/snacks/birthdaycakeslice
	name = "birthday cake slice"
	gender = MALE
	desc = "Маленький кусочек праздника."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "birthdaycakeslice"
	trash = /obj/item/trash/plate
	filling_color = "#FFD6D6"
	tastes = list("торта" = 5, "сладости" = 1)
	foodtype = SUGAR | GRAIN

/obj/item/reagent_containers/food/snacks/birthdaycakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок праздничного торта",
		GENITIVE = "куска праздничного торта",
		DATIVE = "куску праздничного торта",
		ACCUSATIVE = "кусок праздничного торта",
		INSTRUMENTAL = "куском праздничного торта",
		PREPOSITIONAL = "куске праздничного торта",
	)

/obj/item/reagent_containers/food/snacks/sliceable/applecake
	name = "apple cake"
	gender = MALE
	desc = "В середине прячется яблоко."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "applecake"
	slice_path = /obj/item/reagent_containers/food/snacks/applecakeslice
	slices_num = 5
	bitesize = 3
	filling_color = "#EBF5B8"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("торта" = 5, "сладости" = 1, "яблока" = 1)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/sliceable/applecake/get_ru_names()
	return alist(
		NOMINATIVE = "яблочный торт",
		GENITIVE = "яблочного торта",
		DATIVE = "яблочному торту",
		ACCUSATIVE = "яблочный торт",
		INSTRUMENTAL = "яблочным тортом",
		PREPOSITIONAL = "яблочном торте",
	)

/obj/item/reagent_containers/food/snacks/applecakeslice
	name = "apple cake slice"
	gender = MALE
	desc = "Райский кусочек яблочного торта."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "applecakeslice"
	trash = /obj/item/trash/plate
	filling_color = "#EBF5B8"
	tastes = list("торта" = 5, "сладости" = 1, "яблока" = 1)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/applecakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок яблочного торта",
		GENITIVE = "куска яблочного торта",
		DATIVE = "куску яблочного торта",
		ACCUSATIVE = "кусок яблочного торта",
		INSTRUMENTAL = "куском яблочного торта",
		PREPOSITIONAL = "куске яблочного торта",
	)

/obj/item/reagent_containers/food/snacks/sliceable/slimepie
	name = "slime pie"
	gender = MALE
	desc = "Бульк, хлюп, шмяк. Можно нарезать."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "slimepie"
	slice_path = /obj/item/reagent_containers/food/snacks/slimepieslice
	slices_num = 5
	bitesize = 3
	filling_color = "#00d9ff"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("слизи" = 5, "сладости" = 1, "желе" = 1)
	foodtype = SUGAR | MEAT | FRUIT

/obj/item/reagent_containers/food/snacks/sliceable/slimepie/get_ru_names()
	return alist(
		NOMINATIVE = "слизневый пирог",
		GENITIVE = "слизневого пирога",
		DATIVE = "слизневому пирогу",
		ACCUSATIVE = "слизневый пирог",
		INSTRUMENTAL = "слизневым пирогом",
		PREPOSITIONAL = "слизневом пироге",
	)

/obj/item/reagent_containers/food/snacks/slimepieslice
	name = "slime pie slice"
	gender = MALE
	desc = "Бульк, хлюп, шмяк."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "slimepieslice"
	trash = /obj/item/trash/plate
	filling_color = "#00d9ff"
	tastes = list("слизи" = 5, "сладости" = 1, "желе" = 1)
	foodtype = SUGAR | MEAT | FRUIT

/obj/item/reagent_containers/food/snacks/slimepieslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок слизневого пирога",
		GENITIVE = "куска слизневого пирога",
		DATIVE = "куску слизневого пирога",
		ACCUSATIVE = "кусок слизневого пирога",
		INSTRUMENTAL = "куском слизневого пирога",
		PREPOSITIONAL = "куске слизневого пирога",
	)

/obj/item/reagent_containers/food/snacks/sliceable/choccherrycake
	name = "Chocolate - cherry cake"
	gender = MALE
	desc = "Ещё один торт. Зато с вишней и шоколадом."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "choccherrycake"
	slice_path = /obj/item/reagent_containers/food/snacks/choccherrycakeslice
	slices_num = 6
	bitesize = 3
	filling_color = "#5e1706"
	tastes = list("вишни" = 5, "сладости" = 1, /datum/reagent/consumable/chocolate = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/sugar = 35, /datum/reagent/consumable/cocoa = 4)
	foodtype = SUGAR | FRUIT | GRAIN

/obj/item/reagent_containers/food/snacks/sliceable/choccherrycake/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадно-вишнёвый торт",
		GENITIVE = "шоколадно-вишнёвого торта",
		DATIVE = "шоколадно-вишнёвому торту",
		ACCUSATIVE = "шоколадно-вишнёвый торт",
		INSTRUMENTAL = "шоколадно-вишнёвым тортом",
		PREPOSITIONAL = "шоколадно-вишнёвом торте",
	)

/obj/item/reagent_containers/food/snacks/choccherrycakeslice
	name = "Chocolate - cherry cake's slice"
	gender = MALE
	desc = "Кусок того самого торта. Погодите, какого?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "choccherrycake_s"
	trash = /obj/item/trash/plate
	filling_color = "#5e1706"
	foodtype = SUGAR | FRUIT | GRAIN

/obj/item/reagent_containers/food/snacks/choccherrycakeslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок шоколадно-вишнёвого торта",
		GENITIVE = "куска шоколадно-вишнёвого торта",
		DATIVE = "куску шоколадно-вишнёвого торта",
		ACCUSATIVE = "кусок шоколадно-вишнёвого торта",
		INSTRUMENTAL = "куском шоколадно-вишнёвого торта",
		PREPOSITIONAL = "куске шоколадно-вишнёвого торта",
	)

/obj/item/reagent_containers/food/snacks/sliceable/noel
	name = "Buche de Noel"
	desc = "Французский рождественский рулет в виде полена."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "noel"
	trash = /obj/item/trash/tray
	slice_path = /obj/item/reagent_containers/food/snacks/noelslice
	slices_num = 5
	filling_color = "#5e1706"
	tastes = list("шоколада" = 3, "сладости" = 2, "яйца" = 1, "ягод" = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/plantmatter = 2, /datum/reagent/consumable/cocoa = 2, /datum/reagent/consumable/drink/milk/cream = 3, /datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/berryjuice = 3)
	foodtype = SUGAR | FRUIT | GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/sliceable/noel/get_ru_names()
	return alist(
		NOMINATIVE = "рождественское полено",
		GENITIVE = "рождественского полена",
		DATIVE = "рождественскому полену",
		ACCUSATIVE = "рождественское полено",
		INSTRUMENTAL = "рождественским поленом",
		PREPOSITIONAL = "рождественском полене",
	)

/obj/item/reagent_containers/food/snacks/noelslice
	name = "Noel's slice"
	gender = MALE
	desc = "Ломтик праздничного рулета."
	icon_state = "noel_s"
	trash = /obj/item/trash/plate
	filling_color = "#5e1706"
	foodtype = SUGAR | FRUIT | GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/noelslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок рождественского полена",
		GENITIVE = "куска рождественского полена",
		DATIVE = "куску рождественского полена",
		ACCUSATIVE = "кусок рождественского полена",
		INSTRUMENTAL = "куском рождественского полена",
		PREPOSITIONAL = "куске рождественского полена",
	)

//////////////////////
//		Cookies		//
//////////////////////

/obj/item/reagent_containers/food/snacks/cookie
	name = "cookie"
	desc = "Печенье!"
	icon_state = "COOKIE!!!"
	bitesize = 1
	filling_color = "#DBC94F"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 1, /datum/reagent/consumable/hot_coco = 5 )
	tastes = list("печенья" = 1, "хрустящего шоколада" = 1)
	foodtype = SUGAR | GRAIN

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/item/reagent_containers/food/snacks/cookie/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/reagent_containers/food/snacks/cookie/get_ru_names()
	return alist(
		NOMINATIVE = "печенье",
		GENITIVE = "печенья",
		DATIVE = "печенью",
		ACCUSATIVE = "печенье",
		INSTRUMENTAL = "печеньем",
		PREPOSITIONAL = "печенье",
	)

/obj/item/reagent_containers/food/snacks/cookie/empty
	list_reagents = list()

/obj/item/reagent_containers/food/snacks/fortunecookie
	name = "fortune cookie"
	desc = "В каждом печенье — настоящее пророчество!"
	icon_state = "fortune_cookie"
	filling_color = "#E8E79E"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	trash = /obj/item/paper/fortune
	tastes = list("печенья" = 1)
	foodtype = SUGAR | GRAIN

/obj/item/reagent_containers/food/snacks/fortunecookie/get_ru_names()
	return alist(
		NOMINATIVE = "печенье с предсказанием",
		GENITIVE = "печенья с предсказанием",
		DATIVE = "печенью с предсказанием",
		ACCUSATIVE = "печенье с предсказанием",
		INSTRUMENTAL = "печеньем с предсказанием",
		PREPOSITIONAL = "печенье с предсказанием",
	)

/obj/item/reagent_containers/food/snacks/sugarcookie
	name = "sugar cookie"
	desc = "Точно такое пекла ваша младшая сестра."
	icon_state = "sugarcookie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 3)
	tastes = list("сладости" = 1)
	foodtype = SUGAR | GRAIN

/obj/item/reagent_containers/food/snacks/sugarcookie/get_ru_names()
	return alist(
		NOMINATIVE = "сахарное печенье",
		GENITIVE = "сахарного печенья",
		DATIVE = "сахарному печенью",
		ACCUSATIVE = "сахарное печенье",
		INSTRUMENTAL = "сахарным печеньем",
		PREPOSITIONAL = "сахарном печенье",
	)

/obj/item/reagent_containers/food/snacks/gingercookie
	name = "ginger cookie"
	desc = "Почти как у бабушки."
	icon_state = "ginger_man"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 3)
	tastes = list("сладости" = 1)
	foodtype = SUGAR | GRAIN

/obj/item/reagent_containers/food/snacks/gingercookie/get_ru_names()
	return alist(
		NOMINATIVE = "имбирное печенье",
		GENITIVE = "имбирного печенья",
		DATIVE = "имбирному печенью",
		ACCUSATIVE = "имбирное печенье",
		INSTRUMENTAL = "имбирным печеньем",
		PREPOSITIONAL = "имбирном печенье",
	)

/obj/item/reagent_containers/food/snacks/gingercookie/ball
	icon_state = "ginger_ball"

/obj/item/reagent_containers/food/snacks/gingercookie/heart
	icon_state = "ginger_heart"

/obj/item/reagent_containers/food/snacks/gingercookie/home
	icon_state = "ginger_home"

/obj/item/reagent_containers/food/snacks/gingercookie/tree
	icon_state = "ginger_tree"

/obj/item/reagent_containers/food/snacks/gingercookie/cane
	icon_state = "ginger_cane"

/obj/item/reagent_containers/food/snacks/gingercookie/mitten
	icon_state = "ginger_mitten"

//////////////////////
//		Pies		//
//////////////////////

/obj/item/reagent_containers/food/snacks/pie
	name = "banana cream pie"
	gender = MALE
	desc = "Совсем как дома, на планете клоунов. Хонк!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "pie"
	trash = /obj/item/trash/plate
	filling_color = "#FBFFB8"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/drink/banana = 5, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("пирога" = 1)
	foodtype = SUGAR | GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/pie/get_ru_names()
	return alist(
		NOMINATIVE = "банановый кремовый пирог",
		GENITIVE = "бананового кремового пирога",
		DATIVE = "банановому кремовому пирогу",
		ACCUSATIVE = "банановый кремовый пирог",
		INSTRUMENTAL = "банановым кремовым пирогом",
		PREPOSITIONAL = "банановом кремовом пироге",
	)

/obj/item/reagent_containers/food/snacks/pie/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	..()
	new/obj/effect/decal/cleanable/pie_smudge(loc)
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] шлёпается с чавканьем."),span_warning("Слышен влажный шлепок."))
	qdel(src)

/obj/item/reagent_containers/food/snacks/meatpie
	name = "meat-pie"
	gender = MALE
	icon_state = "meatpie"
	desc = "По старинному рецепту одного цирюльника. Очень вкусно!"
	w_class = WEIGHT_CLASS_SMALL
	trash = /obj/item/trash/plate
	filling_color = "#948051"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("пирога" = 1, "мяса" = 1)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/meatpie/get_ru_names()
	return alist(
		NOMINATIVE = "пирог с мясом",
		GENITIVE = "пирога с мясом",
		DATIVE = "пирогу с мясом",
		ACCUSATIVE = "пирог с мясом",
		INSTRUMENTAL = "пирогом с мясом",
		PREPOSITIONAL = "пироге с мясом",
	)

/obj/item/reagent_containers/food/snacks/meatpie/human
	list_reagents = list(/datum/reagent/consumable/nutriment = 9, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("пирога" = 2, "солёного мяса" = 1, "запаха человечины" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/vulpkanin
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/protein = 5)
	tastes = list("пирога" = 2, "солёного мяса" = 2, "запаха мяса вульпканина" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/tajaran
	list_reagents = list(/datum/reagent/consumable/nutriment = 9, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("пирога" = 2, "солёного мяса" = 1, "запаха мяса таярана" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/unathi
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/medicine/zessulblood = 1)
	tastes = list("пирога" = 2, "курятины" = 1, "запаха мяса унатха" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/drask
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/drink/cold/ice = 2)
	tastes = list("пирога" = 2, "солёного мяса" = 1, "запаха мяса драска" = 1, "льда" = 2)

/obj/item/reagent_containers/food/snacks/meatpie/grey
	list_reagents = list(/datum/reagent/consumable/nutriment = 9, /datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/medicine/mannitol = 1)
	tastes = list("пирога" = 2, "солёного мяса" = 1, "запаха мяса серого" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/skrell
	list_reagents = list(/datum/reagent/consumable/nutriment = 9, /datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/water = 1)
	tastes = list("пирога" = 2, "водянистого мяса" = 1, "запаха мяса скрелла" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/vox
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/toxin = 1)
	tastes = list("пирога" = 2, "курятины" = 1, "запаха мяса вокса" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/slime
	list_reagents = list(/datum/reagent/consumable/sugar = 4, /datum/reagent/slimejelly = 8)
	tastes = list("пирога" = 2, "сладкого желе" = 1, "запаха слизневого желе" = 1)
	foodtype = GRAIN | MEAT | SUGAR

/obj/item/reagent_containers/food/snacks/meatpie/wryn
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 1, /datum/reagent/consumable/sugar = 3)
	tastes = list("пирога" = 2, "сладковатого мяса" = 1, "запаха мяса врина" = 1)
	foodtype = GRAIN | MEAT | SUGAR

/obj/item/reagent_containers/food/snacks/meatpie/kidan
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/blood = 1)
	tastes = list("пирога" = 2, "запаха насекомых" = 1, "запаха мяса кидана" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/nian
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 1, /datum/reagent/phosphorus = 3)
	tastes = list("пирога" = 2, "запаха насекомых" = 1, "запаха мяса луам" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/diona
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 5, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("пирога" = 2, "овощей" = 1, "палочки" = 1, "запаха дионы" = 1)
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/meatpie/monkey
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("пирога" = 2, "солёного мяса" = 1, "запаха обезьянятины" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/farwa
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/protein = 1)
	tastes = list("пирога" = 2, "солёного мяса" = 1, "запаха мяса фарвы" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/wolpin
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("пирога" = 2, "солёного мяса" = 1, "запаха мяса вульпина" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/neara
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/protein = 1, /datum/reagent/water = 2)
	tastes = list("пирога" = 2, "водянистого мяса" = 1, "запаха мяса неары" = 1)

/obj/item/reagent_containers/food/snacks/meatpie/stok
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/medicine/zessulblood = 1)
	tastes = list("пирога" = 2, "солёного мяса" = 1, "курятины" = 1, "запаха мяса стока" = 1)

/obj/item/reagent_containers/food/snacks/tofupie
	name = "tofu-pie"
	gender = MALE
	icon_state = "meatpie"
	w_class = WEIGHT_CLASS_SMALL
	desc = "Сытный пирог с нежной начинкой из тофу."
	trash = /obj/item/trash/plate
	filling_color = "#FFFEE0"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("пирога" = 1, "тофу" = 1)
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/tofupie/get_ru_names()
	return alist(
		NOMINATIVE = "пирог с тофу",
		GENITIVE = "пирога с тофу",
		DATIVE = "пирогу с тофу",
		ACCUSATIVE = "пирог с тофу",
		INSTRUMENTAL = "пирогом с тофу",
		PREPOSITIONAL = "пироге с тофу",
	)

/obj/item/reagent_containers/food/snacks/amanita_pie
	name = "amanita pie"
	gender = MALE
	desc = "Сладкий и вкусный пирог с ядовитой начинкой."
	icon_state = "amanita_pie"
	filling_color = "#FFCCCC"
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/amanitin = 3, /datum/reagent/psilocybin = 1, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("пирога" = 1, "гриба" = 1)
	foodtype = GRAIN | VEGETABLES
	log_eating = TRUE

/obj/item/reagent_containers/food/snacks/amanita_pie/get_ru_names()
	return alist(
		NOMINATIVE = "пирог с мухоморами",
		GENITIVE = "пирога с мухоморами",
		DATIVE = "пирогу с мухоморами",
		ACCUSATIVE = "пирог с мухоморами",
		INSTRUMENTAL = "пирогом с мухоморами",
		PREPOSITIONAL = "пироге с мухоморами",
	)

/obj/item/reagent_containers/food/snacks/plump_pie
	name = "plump pie"
	gender = MALE
	desc = "Для тех, кто обожает толстошлемники в любом виде."
	icon_state = "plump_pie"
	filling_color = "#B8279B"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("пирога" = 1, "гриба" = 1)
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/plump_pie/get_ru_names()
	return alist(
		NOMINATIVE = "пирог с толстошлемником",
		GENITIVE = "пирога с толстошлемником",
		DATIVE = "пирогу с толстошлемником",
		ACCUSATIVE = "пирог с толстошлемником",
		INSTRUMENTAL = "пирогом с толстошлемником",
		PREPOSITIONAL = "пироге с толстошлемником",
	)

/obj/item/reagent_containers/food/snacks/plump_pie/Initialize(mapload)
	. = ..()
	if(prob(10))
		name = "exceptional plump pie"
		set_ru_names_suffix(" высшего качества")
		desc = "На микроволновку нашло вдохновение! Такого пирога с толстошлемником вы ещё не пробовали." // What
		reagents.add_reagent(/datum/reagent/medicine/omnizine, 5)

/obj/item/reagent_containers/food/snacks/xemeatpie
	name = "xeno-pie"
	gender = MALE
	icon_state = "xenomeatpie"
	w_class = WEIGHT_CLASS_SMALL
	desc = "Вкусный мясной пирог. Вероятно, еретический."
	trash = /obj/item/trash/plate
	filling_color = "#43DE18"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("пирога" = 1, "мяса" = 1, "кислоты" = 1)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/xemeatpie/get_ru_names()
	return alist(
		NOMINATIVE = "пирог с ксеномясом",
		GENITIVE = "пирога с ксеномясом",
		DATIVE = "пирогу с ксеномясом",
		ACCUSATIVE = "пирог с ксеномясом",
		INSTRUMENTAL = "пирогом с ксеномясом",
		PREPOSITIONAL = "пироге с ксеномясом",
	)

/obj/item/reagent_containers/food/snacks/applepie
	name = "apple pie"
	gender = MALE
	desc = "Внутри сладкая любовь... или всё-таки яблоки."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "applepie"
	filling_color = "#E0EDC5"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("пирога" = 1, "яблока" = 1)
	foodtype = GRAIN | FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/applepie/get_ru_names()
	return alist(
		NOMINATIVE = "яблочный пирог",
		GENITIVE = "яблочного пирога",
		DATIVE = "яблочному пирогу",
		ACCUSATIVE = "яблочный пирог",
		INSTRUMENTAL = "яблочным пирогом",
		PREPOSITIONAL = "яблочном пироге",
	)

/obj/item/reagent_containers/food/snacks/cherrypie
	name = "cherry pie"
	gender = MALE
	desc = "Такой вкусный, что можно прослезиться."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "cherrypie"
	filling_color = "#FF525A"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("пирога" = 1, "вишен" = 1)
	foodtype = GRAIN | FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/cherrypie/get_ru_names()
	return alist(
		NOMINATIVE = "вишнёвый пирог",
		GENITIVE = "вишнёвого пирога",
		DATIVE = "вишнёвому пирогу",
		ACCUSATIVE = "вишнёвый пирог",
		INSTRUMENTAL = "вишнёвым пирогом",
		PREPOSITIONAL = "вишнёвом пироге",
	)

/obj/item/reagent_containers/food/snacks/sliceable/pumpkinpie
	name = "pumpkin pie"
	gender = MALE
	desc = "Лучшее угощение для осеннего вечера."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "pumpkinpie"
	slice_path = /obj/item/reagent_containers/food/snacks/pumpkinpieslice
	slices_num = 5
	bitesize = 3
	filling_color = "#F5B951"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("пирога" = 1, "тыквы" = 1)
	foodtype = GRAIN | VEGETABLES | SUGAR

/obj/item/reagent_containers/food/snacks/sliceable/pumpkinpie/get_ru_names()
	return alist(
		NOMINATIVE = "тыквенный пирог",
		GENITIVE = "тыквенного пирога",
		DATIVE = "тыквенному пирогу",
		ACCUSATIVE = "тыквенный пирог",
		INSTRUMENTAL = "тыквенным пирогом",
		PREPOSITIONAL = "тыквенном пироге",
	)

/obj/item/reagent_containers/food/snacks/pumpkinpieslice
	name = "pumpkin pie slice"
	gender = MALE
	desc = "Сверху облачко взбитых сливок. Идеально."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "pumpkinpieslice"
	trash = /obj/item/trash/plate
	filling_color = "#F5B951"
	tastes = list("пирога" = 1, "тыквы" = 1)
	foodtype = GRAIN | VEGETABLES | SUGAR

/obj/item/reagent_containers/food/snacks/pumpkinpieslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок тыквенного пирога",
		GENITIVE = "куска тыквенного пирога",
		DATIVE = "куску тыквенного пирога",
		ACCUSATIVE = "кусок тыквенного пирога",
		INSTRUMENTAL = "куском тыквенного пирога",
		PREPOSITIONAL = "куске тыквенного пирога",
	)

//////////////////////
//		Donuts		//
//////////////////////

/obj/item/reagent_containers/food/snacks/donut
	name = "donut"
	gender = MALE
	desc = "Особенно хорош с чашкой крепкого кофе."
	icon_state = "donut1"
	bitesize = 5
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 10)
	var/extra_reagent = null
	filling_color = "#D2691E"
	var/randomized_sprinkles = 1
	var/donut_sprite_type = "regular"
	tastes = list("пончика" = 1)
	foodtype = JUNKFOOD

/obj/item/reagent_containers/food/snacks/donut/get_ru_names()
	return alist(
		NOMINATIVE = "пончик",
		GENITIVE = "пончика",
		DATIVE = "пончику",
		ACCUSATIVE = "пончик",
		INSTRUMENTAL = "пончиком",
		PREPOSITIONAL = "пончике",
	)

/obj/item/reagent_containers/food/snacks/donut/Initialize(mapload)
	. = ..()
	if(randomized_sprinkles && prob(30))
		switch(rand(1,4))
			if(1)
				name = "chocolate donut"
				set_ru_names_suffix(" с шоколадом")
				icon_state = "donut5"
				reagents.add_reagent(/datum/reagent/consumable/cocoa, 2)
				filling_color = "#2e1300"
				donut_sprite_type = "chocolate"
			if(2)
				name = "vanilla donut"
				set_ru_names_suffix(" с ванилью")
				icon_state = "donut4"
				reagents.add_reagent(/datum/reagent/consumable/vanilla, 2)
				filling_color = "#dcd8b0"
				donut_sprite_type = "vanilla"
			if(3)
				name = "berry donut"
				set_ru_names_suffix(" с ягодами")
				icon_state = "donut3"
				reagents.add_reagent(/datum/reagent/consumable/drink/berryjuice, 2)
				filling_color = "#82e4ed"
				donut_sprite_type = "berry"
			if(4)
				icon_state = "donut2"
				name = "frosted donut"
				set_ru_names_suffix(" с глазурью")
				reagents.add_reagent(/datum/reagent/consumable/sprinkles, 2)
				donut_sprite_type = "frosted"
				filling_color = "#FF69B4"

/obj/item/reagent_containers/food/snacks/donut/update_icon_state()
	return

/obj/item/reagent_containers/food/snacks/donut/sprinkles
	name = "frosted donut"
	icon_state = "donut2"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 10)
	filling_color = "#FF69B4"
	donut_sprite_type = "frosted"
	randomized_sprinkles = 0

/obj/item/reagent_containers/food/snacks/donut/sprinkles/get_ru_names()
	return alist(
		NOMINATIVE = "пончик с глазурью",
		GENITIVE = "пончика с глазурью",
		DATIVE = "пончику с глазурью",
		ACCUSATIVE = "пончик с глазурью",
		INSTRUMENTAL = "пончиком с глазурью",
		PREPOSITIONAL = "пончике с глазурью",
	)

/obj/item/reagent_containers/food/snacks/donut/sprinkles/Initialize(mapload)
	. = ..()
	var/flavor = "глазурью"
	switch(rand(1,4))
		if(1)
			name = "chocolate donut"
			flavor = "шоколадом"
			icon_state = "donut5"
			reagents.add_reagent(/datum/reagent/consumable/cocoa, 2)
			filling_color = "#2e1300"
			donut_sprite_type = "chocolate"
		if(2)
			name = "vanilla donut"
			flavor = "ванилью"
			icon_state = "donut4"
			reagents.add_reagent(/datum/reagent/consumable/vanilla, 2)
			filling_color = "#dcd8b0"
			donut_sprite_type = "vanilla"
		if(3)
			name = "berry donut"
			flavor = "ягодами"
			icon_state = "donut3"
			reagents.add_reagent(/datum/reagent/consumable/drink/berryjuice, 2)
			filling_color = "#82e4ed"
			donut_sprite_type = "berry"
		if(4)
			reagents.add_reagent(/datum/reagent/consumable/sprinkles, 2)
	ru_names = alist(
		NOMINATIVE = "пончик с [flavor]",
		GENITIVE = "пончика с [flavor]",
		DATIVE = "пончику с [flavor]",
		ACCUSATIVE = "пончик с [flavor]",
		INSTRUMENTAL = "пончиком с [flavor]",
		PREPOSITIONAL = "пончике с [flavor]",
	)


/obj/item/reagent_containers/food/snacks/donut/chaos
	name = "chaos donut"
	desc = "Как и жизнь, он каждый раз разный на вкус."
	bitesize = 10
	tastes = list("пончика" = 3, "хаоса" = 1)
	log_eating = TRUE
	randomized_sprinkles = 0

/obj/item/reagent_containers/food/snacks/donut/chaos/get_ru_names()
	return alist(
		NOMINATIVE = "пончик хаоса",
		GENITIVE = "пончика хаоса",
		DATIVE = "пончику хаоса",
		ACCUSATIVE = "пончик хаоса",
		INSTRUMENTAL = "пончиком хаоса",
		PREPOSITIONAL = "пончике хаоса",
	)

/obj/item/reagent_containers/food/snacks/donut/chaos/Initialize(mapload)
	. = ..()
	extra_reagent = pick(/datum/reagent/consumable/nutriment, /datum/reagent/consumable/capsaicin, /datum/reagent/consumable/frostoil, /datum/reagent/krokodil, /datum/reagent/plasma, /datum/reagent/consumable/cocoa, /datum/reagent/slimejelly, /datum/reagent/consumable/drink/banana, /datum/reagent/consumable/drink/berryjuice, /datum/reagent/medicine/omnizine)
	reagents.add_reagent(extra_reagent, 3)
	if(prob(30))
		switch(rand(1,4))
			if(1)
				name = "chocolate chaos donut"
				set_ru_names_suffix(" с шоколадом")
				icon_state = "donut5"
				reagents.add_reagent(/datum/reagent/consumable/cocoa, 2)
				filling_color = "#2e1300"
				donut_sprite_type = "chocolate"
			if(2)
				name = "vanilla chaos donut"
				set_ru_names_suffix(" с ванилью")
				icon_state = "donut4"
				reagents.add_reagent(/datum/reagent/consumable/vanilla, 2)
				filling_color = "#dcd8b0"
				donut_sprite_type = "vanilla"
			if(3)
				name = "berry chaos donut"
				set_ru_names_suffix(" с ягодами")
				icon_state = "donut3"
				reagents.add_reagent(/datum/reagent/consumable/drink/berryjuice, 2)
				filling_color = "#82e4ed"
				donut_sprite_type = "berry"
			if(4)
				icon_state = "donut2"
				name = "frosted chaos donut"
				set_ru_names_suffix(" с глазурью")
				reagents.add_reagent(/datum/reagent/consumable/sprinkles, 2)
				donut_sprite_type = "frosted"
				filling_color = "#FF69B4"

/obj/item/reagent_containers/food/snacks/donut/jelly
	name = "jelly donut"
	desc = "Завидуете начинке?"
	icon_state = "jdonut1"
	extra_reagent = /datum/reagent/consumable/drink/berryjuice
	donut_sprite_type = "jelly"
	randomized_sprinkles = 0
	tastes = list("желе" = 1, "пончика" = 10)

/obj/item/reagent_containers/food/snacks/donut/jelly/get_ru_names()
	return alist(
		NOMINATIVE = "пончик с джемом",
		GENITIVE = "пончика с джемом",
		DATIVE = "пончику с джемом",
		ACCUSATIVE = "пончик с джемом",
		INSTRUMENTAL = "пончиком с джемом",
		PREPOSITIONAL = "пончике с джемом",
	)

/obj/item/reagent_containers/food/snacks/donut/jelly/Initialize(mapload)
	. = ..()
	if(extra_reagent)
		reagents.add_reagent(extra_reagent, 3)
	if(prob(30))
		switch(rand(1,4))
			if(1)
				name = "chocolate jelly donut"
				set_ru_names_suffix(" и шоколадом")
				icon_state = "jdonut5"
				reagents.add_reagent(/datum/reagent/consumable/cocoa, 2)
				filling_color = "#2e1300"
				donut_sprite_type = "chocolatejelly"
			if(2)
				name = "vanilla jelly donut"
				set_ru_names_suffix(" и ванилью")
				icon_state = "jdonut4"
				reagents.add_reagent(/datum/reagent/consumable/vanilla, 2)
				filling_color = "#dcd8b0"
				donut_sprite_type = "vanillajelly"
			if(3)
				name = "berry jelly donut"
				set_ru_names_suffix(" и ягодами")
				icon_state = "jdonut3"
				reagents.add_reagent(/datum/reagent/consumable/drink/berryjuice, 2)
				filling_color = "#82e4ed"
				donut_sprite_type = "berryjelly"
			if(4)
				icon_state = "jdonut2"
				name = "frosted jelly donut"
				set_ru_names_suffix(" и глазурью")
				reagents.add_reagent(/datum/reagent/consumable/sprinkles, 2)
				donut_sprite_type = "frostedjelly"
				filling_color = "#FF69B4"

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly
	name = "slimejelly donut"
	extra_reagent = /datum/reagent/slimejelly
	foodtype = TOXIC

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/get_ru_names()
	return alist(
		NOMINATIVE = "пончик со слизневым желе",
		GENITIVE = "пончика со слизневым желе",
		DATIVE = "пончику со слизневым желе",
		ACCUSATIVE = "пончик со слизневым желе",
		INSTRUMENTAL = "пончиком со слизневым желе",
		PREPOSITIONAL = "пончике со слизневым желе",
	)

/obj/item/reagent_containers/food/snacks/donut/jelly/cherryjelly
	extra_reagent = /datum/reagent/consumable/cherryjelly

//////////////////////
//		Pancakes	//
//////////////////////

/obj/item/reagent_containers/food/snacks/pancake
	name = "pancake"
	gender = MALE
	desc = "Обычный блин без начинки."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "pancake"
	filling_color = "#E7D8AB"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 10)
	foodtype = GRAIN | SUGAR

/obj/item/reagent_containers/food/snacks/pancake/get_ru_names()
	return alist(
		NOMINATIVE = "блин",
		GENITIVE = "блина",
		DATIVE = "блину",
		ACCUSATIVE = "блин",
		INSTRUMENTAL = "блином",
		PREPOSITIONAL = "блине",
	)

/obj/item/reagent_containers/food/snacks/pancake/berry_pancake
	name = "berry pancake"
	desc = "Блин с щедрой горстью ягод."
	icon_state = "berry_pancake"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 10, /datum/reagent/consumable/drink/berryjuice = 3)
	foodtype = GRAIN | SUGAR | FRUIT

/obj/item/reagent_containers/food/snacks/pancake/berry_pancake/get_ru_names()
	return alist(
		NOMINATIVE = "блин с ягодами",
		GENITIVE = "блина с ягодами",
		DATIVE = "блину с ягодами",
		ACCUSATIVE = "блин с ягодами",
		INSTRUMENTAL = "блином с ягодами",
		PREPOSITIONAL = "блине с ягодами",
	)

/obj/item/reagent_containers/food/snacks/pancake/choc_chip_pancake
	name = "choc-chip pancake"
	desc = "В тесте полно кусочков шоколада."
	icon_state = "choc_chip_pancake"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 10, /datum/reagent/consumable/cocoa = 3)

/obj/item/reagent_containers/food/snacks/pancake/choc_chip_pancake/get_ru_names()
	return alist(
		NOMINATIVE = "блин с шоколадной крошкой",
		GENITIVE = "блина с шоколадной крошкой",
		DATIVE = "блину с шоколадной крошкой",
		ACCUSATIVE = "блин с шоколадной крошкой",
		INSTRUMENTAL = "блином с шоколадной крошкой",
		PREPOSITIONAL = "блине с шоколадной крошкой",
	)

//////////////////////
//		Misc		//
//////////////////////

/obj/item/reagent_containers/food/snacks/muffin
	name = "muffin"
	gender = MALE
	desc = "Маленький пышный кекс."
	icon_state = "muffin"
	filling_color = "#E0CF9B"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("маффина" = 1)
	foodtype = GRAIN | SUGAR

/obj/item/reagent_containers/food/snacks/muffin/get_ru_names()
	return alist(
		NOMINATIVE = "маффин",
		GENITIVE = "маффина",
		DATIVE = "маффину",
		ACCUSATIVE = "маффин",
		INSTRUMENTAL = "маффином",
		PREPOSITIONAL = "маффине",
	)

/obj/item/reagent_containers/food/snacks/berryclafoutis
	name = "berry clafoutis"
	gender = MALE
	desc = "Ни одного чёрного дрозда внутри. Добрый знак."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "berryclafoutis"
	trash = /obj/item/trash/plate
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/drink/berryjuice = 5, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("пирога" = 1, "ежевики" = 1)
	foodtype = GRAIN | SUGAR | FRUIT

/obj/item/reagent_containers/food/snacks/berryclafoutis/get_ru_names()
	return alist(
		NOMINATIVE = "ягодный клафути",
		GENITIVE = "ягодного клафути",
		DATIVE = "ягодному клафути",
		ACCUSATIVE = "ягодный клафути",
		INSTRUMENTAL = "ягодным клафути",
		PREPOSITIONAL = "ягодном клафути",
	)

/obj/item/reagent_containers/food/snacks/poppypretzel
	name = "poppy pretzel"
	gender = MALE
	desc = "Здоровенный мягкий крендель, весь в маке."
	icon_state = "poppypretzel"
	filling_color = "#916E36"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("кренделя" = 1)
	foodtype = GRAIN | SUGAR

/obj/item/reagent_containers/food/snacks/poppypretzel/get_ru_names()
	return alist(
		NOMINATIVE = "крендель с маком",
		GENITIVE = "кренделя с маком",
		DATIVE = "кренделю с маком",
		ACCUSATIVE = "крендель с маком",
		INSTRUMENTAL = "кренделем с маком",
		PREPOSITIONAL = "кренделе с маком",
	)

/obj/item/reagent_containers/food/snacks/plumphelmetbiscuit
	name = "plump helmet biscuit"
	gender = MALE
	desc = "Мелко рубленный толстошлемник и гномья пшеничная мука тонкого помола."
	icon_state = "phelmbiscuit"
	filling_color = "#CFB4C4"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("гриба" = 1, "бисквита" = 1)
	foodtype = GRAIN | SUGAR | VEGETABLES

/obj/item/reagent_containers/food/snacks/plumphelmetbiscuit/get_ru_names()
	return alist(
		NOMINATIVE = "бисквит с толстошлемником",
		GENITIVE = "бисквита с толстошлемником",
		DATIVE = "бисквиту с толстошлемником",
		ACCUSATIVE = "бисквит с толстошлемником",
		INSTRUMENTAL = "бисквитом с толстошлемником",
		PREPOSITIONAL = "бисквите с толстошлемником",
	)

/obj/item/reagent_containers/food/snacks/plumphelmetbiscuit/Initialize(mapload)
	. = ..()
	if(prob(10))
		name = "exceptional plump helmet biscuit"
		set_ru_names_suffix(" высшего качества")
		desc = "На микроволновку нашло вдохновение! Этот бисквит с толстошлемником — настоящий шедевр." // Is this a reference?
		reagents.add_reagent(/datum/reagent/medicine/omnizine, 5)

/obj/item/reagent_containers/food/snacks/appletart
	name = "golden apple streusel tart"
	gender = MALE
	desc = "Вкусный десерт, с которым не пройти через металлоискатель."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "gappletart"
	trash = /obj/item/trash/plate
	filling_color = "#FFFF00"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/gold = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("пирога" = 1, "яблока" = 1, "драгоценного металла" = 1)
	foodtype = GRAIN | SUGAR | FRUIT

/obj/item/reagent_containers/food/snacks/appletart/get_ru_names()
	return alist(
		NOMINATIVE = "тарт с золотым яблоком",
		GENITIVE = "тарта с золотым яблоком",
		DATIVE = "тарту с золотым яблоком",
		ACCUSATIVE = "тарт с золотым яблоком",
		INSTRUMENTAL = "тартом с золотым яблоком",
		PREPOSITIONAL = "тарте с золотым яблоком",
	)

/obj/item/reagent_containers/food/snacks/cracker
	name = "cracker"
	gender = MALE
	desc = "Хрустящий солёный крекер."
	icon_state = "cracker"
	bitesize = 1
	filling_color = "#F5DEB8"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	tastes = list("крекера" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/cracker/get_ru_names()
	return alist(
		NOMINATIVE = "крекер",
		GENITIVE = "крекера",
		DATIVE = "крекеру",
		ACCUSATIVE = "крекер",
		INSTRUMENTAL = "крекером",
		PREPOSITIONAL = "крекере",
	)

/obj/item/reagent_containers/food/snacks/sundae
	name = "Sundae"
	gender = MALE
	desc = "Чистое сливочное удовольствие."
	icon_state = "sundae"
	filling_color = "#F5DEB8"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/plantmatter = 2, /datum/reagent/consumable/drink/banana = 4, /datum/reagent/consumable/drink/milk/cream = 3)
	tastes = list("банана" = 1, "вишни" = 1, "сливок" = 1)
	bitesize = 5
	foodtype = GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/sundae/get_ru_names()
	return alist(
		NOMINATIVE = "сливочный пломбир",
		GENITIVE = "сливочного пломбира",
		DATIVE = "сливочному пломбиру",
		ACCUSATIVE = "сливочный пломбир",
		INSTRUMENTAL = "сливочным пломбиром",
		PREPOSITIONAL = "сливочном пломбире",
	)

/obj/item/reagent_containers/food/snacks/croissant
	name = "croissant"
	desc = "Когда-то эта изысканная слоёная выпечка была доступна только состоятельным людям, но теперь она стала частью вашего повседневного меню."
	icon_state = "croissant"
	bitesize = 4
	filling_color = "#ecb54f"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 2)
	tastes = list("круассана" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/croissant/get_ru_names()
	return alist(
		NOMINATIVE = "круассан",
		GENITIVE = "круассана",
		DATIVE = "круассану",
		ACCUSATIVE = "круассан",
		INSTRUMENTAL = "круассаном",
		PREPOSITIONAL = "круассане",
	)

/obj/item/reagent_containers/food/snacks/croissant/throwing
	throwforce = 20
	throw_range = 9 //now with extra throwing action
	tastes = list("круассана" = 2, "сливочного масла" = 1, "металла" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 2, /datum/reagent/iron = 1)

/obj/item/reagent_containers/food/snacks/croissant/throwing/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/boomerang, throw_range, TRUE)
