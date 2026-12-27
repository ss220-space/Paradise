
/obj/item/reagent_containers/food/snacks/carpmeat
	name = "carp fillet"
	desc = "Филе, срезанное с космического карпа."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "fishfillet"
	filling_color = "#FFDEFE"
	bitesize = 6
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/carpotoxin = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("белой рыбы" = 1)
	foodtype = MEAT | TOXIC
	log_eating = TRUE

/obj/item/reagent_containers/food/snacks/carpmeat/get_ru_names()
	return alist(
		NOMINATIVE = "филе космического карпа",
		GENITIVE = "филе космического карпа",
		DATIVE = "филе космического карпа",
		ACCUSATIVE = "филе космического карпа",
		INSTRUMENTAL = "филе космического карпа",
		PREPOSITIONAL = "филе космического карпа",
	)

/obj/item/reagent_containers/food/snacks/salmonmeat
	name = "raw salmon"
	desc = "Сырое филе лосося."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "fishfillet"
	filling_color = "#FFDEFE"
	bitesize = 6
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("сырого лосося" = 1)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/salmonmeat/get_ru_names()
	return alist(
		NOMINATIVE = "филе лосося",
		GENITIVE = "филе лосося",
		DATIVE = "филе лосося",
		ACCUSATIVE = "филе лосося",
		INSTRUMENTAL = "филе лосося",
		PREPOSITIONAL = "филе лосося",
	)

/obj/item/reagent_containers/food/snacks/salmonmeat/snailmeat
	name = "snail meat"
	desc = "Сырая космо-улитка в собственном соку."
	filling_color = "#6bb4a8"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 5, /datum/reagent/consumable/nutriment/vitamin = 5)

/obj/item/reagent_containers/food/snacks/salmonmeat/snailmeat/get_ru_names()
	return alist(
		NOMINATIVE = "мясо космической улитки",
		GENITIVE = "мяса космической улитки",
		DATIVE = "мясу космической улитки",
		ACCUSATIVE = "мясо космической улитки",
		INSTRUMENTAL = "мясом космической улитки",
		PREPOSITIONAL = "мясе космической улитки",
	)

/obj/item/reagent_containers/food/snacks/salmonmeat/turtlemeat
	name = "snail meat"
	desc = "Сырое мясо космической черепахи."
	filling_color = "#2fa24c"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 10, /datum/reagent/consumable/nutriment/vitamin = 8)

/obj/item/reagent_containers/food/snacks/salmonmeat/turtlemeat/get_ru_names()
	return alist(
		NOMINATIVE = "мясо космической черепахи",
		GENITIVE = "мяса космической черепахи",
		DATIVE = "мясу космической черепахи",
		ACCUSATIVE = "мясо космической черепахи",
		INSTRUMENTAL = "мясом космической черепахи",
		PREPOSITIONAL = "мясе космической черепахи",
	)

/obj/item/reagent_containers/food/snacks/salmonsteak
	name = "salmon steak"
	gender = MALE
	desc = "Филе лосося, только что снятое с гриля."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "salmonsteak"
	trash = /obj/item/trash/plate
	filling_color = "#7A3D11"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("жареного лосося" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/salmonsteak/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из лосося",
		GENITIVE = "стейка из лосося",
		DATIVE = "стейку из лосося",
		ACCUSATIVE = "стейк из лосося",
		INSTRUMENTAL = "стейком из лосося",
		PREPOSITIONAL = "стейке из лосося",
	)

/obj/item/reagent_containers/food/snacks/catfishmeat
	name = "raw catfish"
	desc = "Сырое филе сома."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "fishfillet"
	filling_color = "#FFDEFE"
	bitesize = 6
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("сома" = 1)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/catfishmeat/get_ru_names()
	return alist(
		NOMINATIVE = "филе сома",
		GENITIVE = "филе сома",
		DATIVE = "филе сома",
		ACCUSATIVE = "филе сома",
		INSTRUMENTAL = "филе сома",
		PREPOSITIONAL = "филе сома",
	)

/obj/item/reagent_containers/food/snacks/fishfingers
	name = "fish fingers"
	gender = PLURAL
	desc = "Кусочки рыбы в хрустящей панировке."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "fishfingers"
	filling_color = "#FFDEFE"
	bitesize = 1
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("рыбы" = 1, "хлеба" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/fishfingers/get_ru_names()
	return alist(
		NOMINATIVE = "рыбные палочки",
		GENITIVE = "рыбных палочек",
		DATIVE = "рыбным палочкам",
		ACCUSATIVE = "рыбные палочки",
		INSTRUMENTAL = "рыбными палочками",
		PREPOSITIONAL = "рыбных палочках",
	)

/obj/item/reagent_containers/food/snacks/fishburger
	name = "Fillet-O-Carp sandwich"
	gender = MALE
	desc = "Где-то вдали будто кричит карп: верните филе!"
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "fishburger"
	filling_color = "#FFDEFE"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "рыбы" = 4)
	foodtype = MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/fishburger/get_ru_names()
	return alist(
		NOMINATIVE = "сэндвич \"Филе-о-карп\"",
		GENITIVE = "сэндвича \"Филе-о-карп\"",
		DATIVE = "сэндвичу \"Филе-о-карп\"",
		ACCUSATIVE = "сэндвич \"Филе-о-карп\"",
		INSTRUMENTAL = "сэндвичем \"Филе-о-карп\"",
		PREPOSITIONAL = "сэндвиче \"Филе-о-карп\"",
	)

/obj/item/reagent_containers/food/snacks/cubancarp
	name = "cuban carp"
	gender = MALE
	desc = "Сначала язык горит, а потом немеет. И всё это в одном сэндвиче."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "cubancarp"
	trash = /obj/item/trash/plate
	filling_color = "#E9ADFF"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/capsaicin = 1)
	tastes = list("рыбы" = 4, "кляра" = 1, "жгучего перца" = 1)
	foodtype = MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/cubancarp/get_ru_names()
	return alist(
		NOMINATIVE = "карп по-кубински",
		GENITIVE = "карпа по-кубински",
		DATIVE = "карпу по-кубински",
		ACCUSATIVE = "карп по-кубински",
		INSTRUMENTAL = "карпом по-кубински",
		PREPOSITIONAL = "карпе по-кубински",
	)

/obj/item/reagent_containers/food/snacks/fishandchips
	name = "fish and chips"
	gender = FEMALE
	desc = "Весьма недурно, старина. Весьма!"
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "fishandchips"
	filling_color = "#E3D796"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("рыбы" = 1, "чипсов" = 1)
	foodtype = MEAT | GRAIN | FRIED

/obj/item/reagent_containers/food/snacks/fishandchips/get_ru_names()
	return alist(
		NOMINATIVE = "рыба с картофелем фри",
		GENITIVE = "рыбы с картофелем фри",
		DATIVE = "рыбе с картофелем фри",
		ACCUSATIVE = "рыбу с картофелем фри",
		INSTRUMENTAL = "рыбой с картофелем фри",
		PREPOSITIONAL = "рыбе с картофелем фри",
	)

/obj/item/reagent_containers/food/snacks/sashimi
	name = "carp sashimi"
	desc = "Пережили нападение космического карпа? Самое время отметить это визитом в медотсек."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sashimi"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/capsaicin = 5)
	tastes = list("сырого карпа" = 1, "жгучего перца" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sashimi/get_ru_names()
	return alist(
		NOMINATIVE = "сашими из карпа",
		GENITIVE = "сашими из карпа",
		DATIVE = "сашими из карпа",
		ACCUSATIVE = "сашими из карпа",
		INSTRUMENTAL = "сашими из карпа",
		PREPOSITIONAL = "сашими из карпа",
	)

/obj/item/reagent_containers/food/snacks/fried_shrimp
	name = "fried shrimp"
	gender = FEMALE
	desc = "Всего лишь один из множества способов приготовить креветку."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "shrimp_fried"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("креветок" = 1, "панировочных сухарей" = 1)
	foodtype = MEAT | FRIED

/obj/item/reagent_containers/food/snacks/fried_shrimp/get_ru_names()
	return alist(
		NOMINATIVE = "жареная креветка",
		GENITIVE = "жареной креветки",
		DATIVE = "жареной креветке",
		ACCUSATIVE = "жареную креветку",
		INSTRUMENTAL = "жареной креветкой",
		PREPOSITIONAL = "жареной креветке",
	)

/obj/item/reagent_containers/food/snacks/boiled_shrimp
	name = "boiled shrimp"
	gender = FEMALE
	desc = "Один из простейших способов приготовить креветку."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "shrimp_cooked"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("креветок" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/boiled_shrimp/get_ru_names()
	return alist(
		NOMINATIVE = "варёная креветка",
		GENITIVE = "варёной креветки",
		DATIVE = "варёной креветке",
		ACCUSATIVE = "варёную креветку",
		INSTRUMENTAL = "варёной креветкой",
		PREPOSITIONAL = "варёной креветке",
	)

/obj/item/reagent_containers/food/snacks/shrimp_skewer
	name = "shrimp skewer"
	gender = MALE
	desc = "Четыре креветки, слегка подрумяненные на шпажке."
	trash = /obj/item/stack/rods
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "shrimpskewer"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("креветок" = 4)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/shrimp_skewer/get_ru_names()
	return alist(
		NOMINATIVE = "шашлычок из креветок",
		GENITIVE = "шашлычка из креветок",
		DATIVE = "шашлычку из креветок",
		ACCUSATIVE = "шашлычок из креветок",
		INSTRUMENTAL = "шашлычком из креветок",
		PREPOSITIONAL = "шашлычке из креветок",
	)

/obj/item/reagent_containers/food/snacks/fish_skewer
	name = "fish skewer"
	gender = FEMALE
	desc = "Целая рыба в кляре, обжаренная на шпажке. Надеемся, Вы голодны!"
	trash = /obj/item/stack/rods
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "fishskewer"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("креветок" = 1, "кляра" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/fish_skewer/get_ru_names()
	return alist(
		NOMINATIVE = "рыба на шпажке",
		GENITIVE = "рыбы на шпажке",
		DATIVE = "рыбе на шпажке",
		ACCUSATIVE = "рыбу на шпажке",
		INSTRUMENTAL = "рыбой на шпажке",
		PREPOSITIONAL = "рыбе на шпажке",
	)

/obj/item/reagent_containers/food/snacks/sliceable/Ebi_maki
	name = "ebi maki roll"
	gender = MALE
	desc = "Целый ролл с варёной креветкой, ещё не разрезанный на кусочки."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "Ebi_maki"
	slice_path = /obj/item/reagent_containers/food/snacks/sushi_Ebi
	slices_num = 4
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("креветок" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sliceable/Ebi_maki/get_ru_names()
	return alist(
		NOMINATIVE = "ролл эби-маки",
		GENITIVE = "ролла эби-маки",
		DATIVE = "роллу эби-маки",
		ACCUSATIVE = "ролл эби-маки",
		INSTRUMENTAL = "роллом эби-маки",
		PREPOSITIONAL = "ролле эби-маки",
	)

/obj/item/reagent_containers/food/snacks/sushi_Ebi
	name = "ebi sushi"
	gender = PLURAL
	desc = "Суши из риса с варёной креветкой."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_Ebi"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("креветок" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sushi_Ebi/get_ru_names()
	return alist(
		NOMINATIVE = "суши эби",
		GENITIVE = "суши эби",
		DATIVE = "суши эби",
		ACCUSATIVE = "суши эби",
		INSTRUMENTAL = "суши эби",
		PREPOSITIONAL = "суши эби",
	)

/obj/item/reagent_containers/food/snacks/sliceable/Ikura_maki
	name = "ikura maki roll"
	gender = MALE
	desc = "Целый ролл с лососёвой икрой, ещё не разрезанный на кусочки."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "Ikura_maki"
	slice_path = /obj/item/reagent_containers/food/snacks/sushi_Ikura
	slices_num = 4
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 4)
	tastes = list("икры лосося" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/sliceable/Ikura_maki/get_ru_names()
	return alist(
		NOMINATIVE = "ролл икура-маки",
		GENITIVE = "ролла икура-маки",
		DATIVE = "роллу икура-маки",
		ACCUSATIVE = "ролл икура-маки",
		INSTRUMENTAL = "роллом икура-маки",
		PREPOSITIONAL = "ролле икура-маки",
	)

/obj/item/reagent_containers/food/snacks/sushi_Ikura
	name = "ikura sushi"
	gender = PLURAL
	desc = "Суши с икрой лосося."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_Ikura"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/protein = 1)
	tastes = list("икры лосося" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/sushi_Ikura/get_ru_names()
	return alist(
		NOMINATIVE = "суши икура",
		GENITIVE = "суши икура",
		DATIVE = "суши икура",
		ACCUSATIVE = "суши икура",
		INSTRUMENTAL = "суши икура",
		PREPOSITIONAL = "суши икура",
	)

/obj/item/reagent_containers/food/snacks/sliceable/Sake_maki
	name = "sake maki roll"
	gender = MALE
	desc = "Целый ролл с лососем, ещё не разрезанный на кусочки."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "Sake_maki"
	slice_path = /obj/item/reagent_containers/food/snacks/sushi_Sake
	slices_num = 4
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("сырого лосося" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sliceable/Sake_maki/get_ru_names()
	return alist(
		NOMINATIVE = "ролл сякэ-маки",
		GENITIVE = "ролла сякэ-маки",
		DATIVE = "роллу сякэ-маки",
		ACCUSATIVE = "ролл сякэ-маки",
		INSTRUMENTAL = "роллом сякэ-маки",
		PREPOSITIONAL = "ролле сякэ-маки",
	)

/obj/item/reagent_containers/food/snacks/sushi_Sake
	name = "sake sushi"
	gender = PLURAL
	desc = "Суши с ломтиком сырого лосося."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_Sake"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("сырого лосося" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sushi_Sake/get_ru_names()
	return alist(
		NOMINATIVE = "суши сякэ",
		GENITIVE = "суши сякэ",
		DATIVE = "суши сякэ",
		ACCUSATIVE = "суши сякэ",
		INSTRUMENTAL = "суши сякэ",
		PREPOSITIONAL = "суши сякэ",
	)

/obj/item/reagent_containers/food/snacks/sliceable/SmokedSalmon_maki
	name = "smoked salmon maki roll"
	gender = MALE
	desc = "Целый ролл с копчёным лососем, ещё не разрезанный на кусочки."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "SmokedSalmon_maki"
	slice_path = /obj/item/reagent_containers/food/snacks/sushi_SmokedSalmon
	slices_num = 4
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("копчёного лосося" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sliceable/SmokedSalmon_maki/get_ru_names()
	return alist(
		NOMINATIVE = "ролл с копчёным лососем",
		GENITIVE = "ролла с копчёным лососем",
		DATIVE = "роллу с копчёным лососем",
		ACCUSATIVE = "ролл с копчёным лососем",
		INSTRUMENTAL = "роллом с копчёным лососем",
		PREPOSITIONAL = "ролле с копчёным лососем",
	)

/obj/item/reagent_containers/food/snacks/sushi_SmokedSalmon
	name = "smoked salmon sushi"
	gender = PLURAL
	desc = "Суши с ломтиком копчёного лосося."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_SmokedSalmon"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("копчёного лосося" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sushi_SmokedSalmon/get_ru_names()
	return alist(
		NOMINATIVE = "суши с копчёным лососем",
		GENITIVE = "суши с копчёным лососем",
		DATIVE = "суши с копчёным лососем",
		ACCUSATIVE = "суши с копчёным лососем",
		INSTRUMENTAL = "суши с копчёным лососем",
		PREPOSITIONAL = "суши с копчёным лососем",
	)

/obj/item/reagent_containers/food/snacks/sliceable/Tamago_maki
	name = "tamago maki roll"
	gender = MALE
	desc = "Целый ролл с яичным омлетом, ещё не разрезанный на кусочки."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "Tamago_maki"
	slice_path = /obj/item/reagent_containers/food/snacks/sushi_Tamago
	slices_num = 4
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("яйца" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sliceable/Tamago_maki/get_ru_names()
	return alist(
		NOMINATIVE = "ролл тамаго-маки",
		GENITIVE = "ролла тамаго-маки",
		DATIVE = "роллу тамаго-маки",
		ACCUSATIVE = "ролл тамаго-маки",
		INSTRUMENTAL = "роллом тамаго-маки",
		PREPOSITIONAL = "ролле тамаго-маки",
	)

/obj/item/reagent_containers/food/snacks/sushi_Tamago
	name = "tamago sushi"
	gender = PLURAL
	desc = "Суши с ломтиком омлета."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_Tamago"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("яйца" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sushi_Tamago/get_ru_names()
	return alist(
		NOMINATIVE = "суши тамаго",
		GENITIVE = "суши тамаго",
		DATIVE = "суши тамаго",
		ACCUSATIVE = "суши тамаго",
		INSTRUMENTAL = "суши тамаго",
		PREPOSITIONAL = "суши тамаго",
	)

/obj/item/reagent_containers/food/snacks/sliceable/Inari_maki
	name = "inari maki roll"
	gender = MALE
	desc = "Целый ролл с жареным тофу, ещё не разрезанный на кусочки."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "Inari_maki"
	slice_path = /obj/item/reagent_containers/food/snacks/sushi_Inari
	slices_num = 4
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("жареного тофу" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/sliceable/Inari_maki/get_ru_names()
	return alist(
		NOMINATIVE = "ролл инари-маки",
		GENITIVE = "ролла инари-маки",
		DATIVE = "роллу инари-маки",
		ACCUSATIVE = "ролл инари-маки",
		INSTRUMENTAL = "роллом инари-маки",
		PREPOSITIONAL = "ролле инари-маки",
	)

/obj/item/reagent_containers/food/snacks/sushi_Inari
	name = "inari sushi"
	gender = PLURAL
	desc = "Карман из жареного тофу с рисом внутри."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_Inari"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("жареного тофу" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/sushi_Inari/get_ru_names()
	return alist(
		NOMINATIVE = "суши инари",
		GENITIVE = "суши инари",
		DATIVE = "суши инари",
		ACCUSATIVE = "суши инари",
		INSTRUMENTAL = "суши инари",
		PREPOSITIONAL = "суши инари",
	)

/obj/item/reagent_containers/food/snacks/sliceable/Masago_maki
	name = "masago maki roll"
	gender = MALE
	desc = "Целый ролл с икрой золотой рыбки, ещё не разрезанный на кусочки."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "Masago_maki"
	slice_path = /obj/item/reagent_containers/food/snacks/sushi_Masago
	slices_num = 4
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 4)
	tastes = list("икры золотой рыбки" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/sliceable/Masago_maki/get_ru_names()
	return alist(
		NOMINATIVE = "ролл масаго-маки",
		GENITIVE = "ролла масаго-маки",
		DATIVE = "роллу масаго-маки",
		ACCUSATIVE = "ролл масаго-маки",
		INSTRUMENTAL = "роллом масаго-маки",
		PREPOSITIONAL = "ролле масаго-маки",
	)

/obj/item/reagent_containers/food/snacks/sushi_Masago
	name = "masago sushi"
	gender = PLURAL
	desc = "Суши с мелкой икрой золотой рыбки."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_Masago"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/protein = 1)
	tastes = list("икры золотой рыбки" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/sushi_Masago/get_ru_names()
	return alist(
		NOMINATIVE = "суши масаго",
		GENITIVE = "суши масаго",
		DATIVE = "суши масаго",
		ACCUSATIVE = "суши масаго",
		INSTRUMENTAL = "суши масаго",
		PREPOSITIONAL = "суши масаго",
	)

/obj/item/reagent_containers/food/snacks/sliceable/Tobiko_maki
	name = "tobiko maki roll"
	gender = MALE
	desc = "Целый ролл с акульей икрой, ещё не разрезанный на кусочки."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "Tobiko_maki"
	slice_path = /obj/item/reagent_containers/food/snacks/sushi_Tobiko
	slices_num = 4
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 4)
	tastes = list("акульей икры" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/sliceable/Tobiko_maki/get_ru_names()
	return alist(
		NOMINATIVE = "ролл тобико-маки",
		GENITIVE = "ролла тобико-маки",
		DATIVE = "роллу тобико-маки",
		ACCUSATIVE = "ролл тобико-маки",
		INSTRUMENTAL = "роллом тобико-маки",
		PREPOSITIONAL = "ролле тобико-маки",
	)

/obj/item/reagent_containers/food/snacks/sushi_Tobiko
	name = "tobiko sushi"
	gender = PLURAL
	desc = "Суши с акульей икрой."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_Masago"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/protein = 1)
	tastes = list("акульей икры" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/sushi_Tobiko/get_ru_names()
	return alist(
		NOMINATIVE = "суши тобико",
		GENITIVE = "суши тобико",
		DATIVE = "суши тобико",
		ACCUSATIVE = "суши тобико",
		INSTRUMENTAL = "суши тобико",
		PREPOSITIONAL = "суши тобико",
	)

/obj/item/reagent_containers/food/snacks/sliceable/TobikoEgg_maki
	name = "tobiko and egg maki roll"
	gender = MALE
	desc = "Целый ролл с акульей икрой и яйцом, ещё не разрезанный на кусочки."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "TobikoEgg_maki"
	slice_path = /obj/item/reagent_containers/food/snacks/sushi_TobikoEgg
	slices_num = 4
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 4)
	tastes = list("акульей икры" = 1, "риса" = 1, "яйца" = 1, "водорослей" = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/sliceable/TobikoEgg_maki/get_ru_names()
	return alist(
		NOMINATIVE = "ролл тобико-маки с яйцом",
		GENITIVE = "ролла тобико-маки с яйцом",
		DATIVE = "роллу тобико-маки с яйцом",
		ACCUSATIVE = "ролл тобико-маки с яйцом",
		INSTRUMENTAL = "роллом тобико-маки с яйцом",
		PREPOSITIONAL = "ролле тобико-маки с яйцом",
	)

/obj/item/reagent_containers/food/snacks/sushi_TobikoEgg
	name = "tobiko and egg sushi"
	gender = PLURAL
	desc = "Суши с акульей икрой и яйцом."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_TobikoEgg"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/protein = 1)
	tastes = list("акульей икры" = 1, "риса" = 1, "яйца" = 1, "водорослей" = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/sushi_TobikoEgg/get_ru_names()
	return alist(
		NOMINATIVE = "суши тобико с яйцом",
		GENITIVE = "суши тобико с яйцом",
		DATIVE = "суши тобико с яйцом",
		ACCUSATIVE = "суши тобико с яйцом",
		INSTRUMENTAL = "суши тобико с яйцом",
		PREPOSITIONAL = "суши тобико с яйцом",
	)

/obj/item/reagent_containers/food/snacks/sliceable/Tai_maki
	name = "tai maki roll"
	gender = MALE
	desc = "Целый ролл с сомом, ещё не разрезанный на кусочки."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "Tai_maki"
	slice_path = /obj/item/reagent_containers/food/snacks/sushi_Tai
	slices_num = 4
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("сома" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sliceable/Tai_maki/get_ru_names()
	return alist(
		NOMINATIVE = "ролл тай-маки",
		GENITIVE = "ролла тай-маки",
		DATIVE = "роллу тай-маки",
		ACCUSATIVE = "ролл тай-маки",
		INSTRUMENTAL = "роллом тай-маки",
		PREPOSITIONAL = "ролле тай-маки",
	)

/obj/item/reagent_containers/food/snacks/sushi_Tai
	name = "tai sushi"
	gender = PLURAL
	desc = "Суши с ломтиком сома."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_Tai"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("сома" = 1, "риса" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sushi_Tai/get_ru_names()
	return alist(
		NOMINATIVE = "суши тай",
		GENITIVE = "суши тай",
		DATIVE = "суши тай",
		ACCUSATIVE = "суши тай",
		INSTRUMENTAL = "суши тай",
		PREPOSITIONAL = "суши тай",
	)

/obj/item/reagent_containers/food/snacks/sushi_Unagi
	name = "unagi sushi"
	gender = PLURAL
	desc = "Суши с кусочком угря."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "sushi_Hokki"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("жареного угря" = 1, "водорослей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sushi_Unagi/get_ru_names()
	return alist(
		NOMINATIVE = "суши унаги",
		GENITIVE = "суши унаги",
		DATIVE = "суши унаги",
		ACCUSATIVE = "суши унаги",
		INSTRUMENTAL = "суши унаги",
		PREPOSITIONAL = "суши унаги",
	)

/obj/item/reagent_containers/food/snacks/crayfish_raw_small
	name = "small raw crayfish"
	gender = MALE
	desc = "Небольшой сырой рак."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state  = "crayfish_raw_small"
	item_state = "crayfish_raw"
	filling_color = "#2e2b2eff"
	bitesize = 0.2	// its pretty hard to peel a crayfish, requires a lot of finess!
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 1.5, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("сырого рака" = 1)
	foodtype = MEAT|RAW

/obj/item/reagent_containers/food/snacks/crayfish_raw_small/get_ru_names()
	return alist(
		NOMINATIVE = "маленький речной рак",
		GENITIVE = "маленького речного рака",
		DATIVE = "маленькому речному раку",
		ACCUSATIVE = "маленького речного рака",
		INSTRUMENTAL = "маленьким речным раком",
		PREPOSITIONAL = "маленьком речном раке",
	)

/obj/item/reagent_containers/food/snacks/crayfish_raw
	name = "raw crayfish"
	gender = MALE
	desc = "Рак грозно щёлкает клешнями, не сводя с Вас глаз."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "crayfish_raw"
	item_state = "crayfish_raw"
	filling_color = "#2e2b2eff"
	bitesize = 0.3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("сырого рака" = 1)
	foodtype = MEAT|RAW
	///Cooldown timestamp for pinching.
	COOLDOWN_DECLARE(pinch_cooldown)

/obj/item/reagent_containers/food/snacks/crayfish_raw/get_ru_names()
	return alist(
		NOMINATIVE = "речной рак",
		GENITIVE = "речного рака",
		DATIVE = "речному раку",
		ACCUSATIVE = "речного рака",
		INSTRUMENTAL = "речным раком",
		PREPOSITIONAL = "речном раке",
	)

/obj/item/reagent_containers/food/snacks/crayfish_raw/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!COOLDOWN_FINISHED(src, pinch_cooldown))
		return ..()

	. = ATTACK_CHAIN_PROCEED_SUCCESS
	COOLDOWN_START(src, pinch_cooldown, 5 SECONDS)

	user.do_attack_animation(target)

	target.visible_message(
		span_warning("Рак яростно хватает клешнями [target.declent_ru(ACCUSATIVE)] в ответ на попытку его съесть!"),
		span_warning("Рак хватает Вас клешнями и не даёт откусить от него!"),
	)

	playsound(target, 'sound/items/wirecutter.ogg', 100, TRUE)

	if(target.has_pain())
		target.emote("scream")

	target.apply_damage(5, BRUTE, def_zone)

/obj/item/reagent_containers/food/snacks/crayfish_cooked_small
	name = "cooked small crayfish"
	gender = MALE
	desc = "Ароматный рак со специями. А пиво где?"
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "crayfish_cooked_small"
	item_state = "crayfish_cooked"
	filling_color = "#751717"
	bitesize = 0.4	// but cooked one is easier!
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("рака" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/crayfish_cooked_small/get_ru_names()
	return alist(
		NOMINATIVE = "маленький варёный рак",
		GENITIVE = "маленького варёного рака",
		DATIVE = "маленькому варёному раку",
		ACCUSATIVE = "маленького варёного рака",
		INSTRUMENTAL = "маленьким варёным раком",
		PREPOSITIONAL = "маленьком варёном раке",
	)

/obj/item/reagent_containers/food/snacks/crayfish_cooked_small/mr_chang
	name = "spicy small lobster"
	desc = "Лобстером здесь и не пахнет, зато добавка мистера Чана на месте."
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/msg = 2, /datum/reagent/consumable/sugar = 1)
	foodtype = MEAT|FRIED

/obj/item/reagent_containers/food/snacks/crayfish_cooked_small/mr_chang/get_ru_names()
	return alist(
		NOMINATIVE = "маленький острый лобстер",
		GENITIVE = "маленького острого лобстера",
		DATIVE = "маленькому острому лобстеру",
		ACCUSATIVE = "маленького острого лобстера",
		INSTRUMENTAL = "маленьким острым лобстером",
		PREPOSITIONAL = "маленьком остром лобстере",
	)

/obj/item/reagent_containers/food/snacks/crayfish_cooked
	name = "cooked crayfish"
	gender = MALE
	desc = "Ароматный варёный рак со специями. А пиво где?"
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "crayfish_cooked"
	item_state = "crayfish_cooked"
	filling_color = "#751717"
	bitesize = 0.5
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("рака" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/crayfish_cooked/get_ru_names()
	return alist(
		NOMINATIVE = "варёный рак",
		GENITIVE = "варёного рака",
		DATIVE = "варёному раку",
		ACCUSATIVE = "варёного рака",
		INSTRUMENTAL = "варёным раком",
		PREPOSITIONAL = "варёном раке",
	)

/obj/item/reagent_containers/food/snacks/crayfish_cooked/mr_chang
	name = "spicy lobster"
	desc = "Постойте, это же вовсе не лобстер! Но с фирменной добавкой мистера Чана всё равно вкусно."
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/msg = 4, /datum/reagent/consumable/sugar = 2)
	foodtype = MEAT|FRIED

/obj/item/reagent_containers/food/snacks/crayfish_cooked/mr_chang/get_ru_names()
	return alist(
		NOMINATIVE = "острый лобстер",
		GENITIVE = "острого лобстера",
		DATIVE = "острому лобстеру",
		ACCUSATIVE = "острого лобстера",
		INSTRUMENTAL = "острым лобстером",
		PREPOSITIONAL = "остром лобстере",
	)
