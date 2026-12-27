/datum/crafting_recipe/sandwich
	name = "Сэндвич"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meatsteak = 1,
		/obj/item/reagent_containers/food/snacks/breadslice = 2,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sandwich
	category = CAT_FOOD
	subcategory = CAT_SANDWICH

/datum/crafting_recipe/slimesandwich
	name = "Сэндвич со слизневым желе"
	reqs = list(
		/datum/reagent/slimejelly = 5,
		/obj/item/reagent_containers/food/snacks/breadslice = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/jellysandwich/slime
	category = CAT_FOOD
	subcategory = CAT_SANDWICH

/datum/crafting_recipe/cherrysandwich
	name = "Сэндвич с вишнёвым джемом"
	reqs = list(
		/datum/reagent/consumable/cherryjelly = 5,
		/obj/item/reagent_containers/food/snacks/breadslice = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/jellysandwich/cherry
	category = CAT_FOOD
	subcategory = CAT_SANDWICH

/datum/crafting_recipe/slimeburger
	name = "Бургер со слизневым желе"
	reqs = list(
		/datum/reagent/slimejelly = 5,
		/obj/item/reagent_containers/food/snacks/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/jellyburger/slime
	category = CAT_FOOD
	subcategory = CAT_SANDWICH

/datum/crafting_recipe/jellyburger
	name = "Бургер с вишнёвым джемом"
	reqs = list(
		/datum/reagent/consumable/cherryjelly = 5,
		/obj/item/reagent_containers/food/snacks/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/jellyburger/cherry
	category = CAT_FOOD
	subcategory = CAT_SANDWICH

/datum/crafting_recipe/baseballburger
	name = "Бейсбольный бургер"
	reqs = list(
		/obj/item/melee/baseball_bat = 1,
		/obj/item/reagent_containers/food/snacks/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/baseballburger
	category = CAT_FOOD
	subcategory = CAT_SANDWICH

/datum/crafting_recipe/notasandwich
	name = "Лжесэндвич"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/breadslice = 2,
		/obj/item/clothing/mask/fakemoustache = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/notasandwich
	category = CAT_FOOD
	subcategory = CAT_SANDWICH

/datum/crafting_recipe/pickles
	name = "Солёные огурцы"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/cucumber = 3,
		/datum/reagent/water = 10,
		/datum/reagent/consumable/sodiumchloride = 10,
	)
	result = /obj/item/reagent_containers/food/snacks/pickles
	category = CAT_FOOD
	subcategory = CAT_MISCFOOD

/datum/crafting_recipe/sushi_Ebi
	name = "Суши эби"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/boiled_shrimp = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_Ebi
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/Ebi_maki
	name = "Ролл эби-маки"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/boiled_shrimp = 4,
	)
	pathtools = list(/obj/item/kitchen/sushimat)
	result = /obj/item/reagent_containers/food/snacks/sliceable/Ebi_maki
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/sushi_Ikura
	name = "Суши икура"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/fish_eggs/salmon = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_Ikura
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/Ikura_maki
	name = "Ролл икура-маки"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/fish_eggs/salmon = 4,
	)
	pathtools = list(/obj/item/kitchen/sushimat)
	result = /obj/item/reagent_containers/food/snacks/sliceable/Ikura_maki
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/sushi_Inari
	name = "Суши инари"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/fried_tofu = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_Inari
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/Inari_maki
	name = "Ролл инари-маки"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/fried_tofu = 4,
	)
	pathtools = list(/obj/item/kitchen/sushimat)
	result = /obj/item/reagent_containers/food/snacks/sliceable/Inari_maki
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/sushi_Sake
	name = "Суши сякэ"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/salmonmeat = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_Sake
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/Sake_maki
	name = "Ролл сякэ-маки"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/salmonmeat = 4,
	)
	pathtools = list(/obj/item/kitchen/sushimat)
	result = /obj/item/reagent_containers/food/snacks/sliceable/Sake_maki
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/sushi_SmokedSalmon
	name = "Суши с копчёным лососем"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/salmonsteak = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_SmokedSalmon
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/SmokedSalmon_maki
	name = "Ролл с копчёным лососем"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/salmonsteak = 4,
	)
	pathtools = list(/obj/item/kitchen/sushimat)
	result = /obj/item/reagent_containers/food/snacks/sliceable/SmokedSalmon_maki
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/sushi_Masago
	name = "Суши масаго"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/fish_eggs/goldfish = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_Masago
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/Masago_maki
	name = "Ролл масаго-маки"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/fish_eggs/goldfish = 4,
	)
	pathtools = list(/obj/item/kitchen/sushimat)
	result = /obj/item/reagent_containers/food/snacks/sliceable/Masago_maki
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/sushi_Tobiko
	name = "Суши тобико"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/fish_eggs/shark = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_Tobiko
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/Tobiko_maki
	name = "Ролл тобико-маки"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/fish_eggs/shark = 4,
	)
	pathtools = list(/obj/item/kitchen/sushimat)
	result = /obj/item/reagent_containers/food/snacks/sliceable/Tobiko_maki
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/sushi_TobikoEgg
	name = "Суши тобико с яйцом"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sushi_Tobiko = 1,
		/obj/item/reagent_containers/food/snacks/egg = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_TobikoEgg
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/TobikoEgg_maki
	name = "Ролл тобико-маки с яйцом"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sushi_Tobiko = 4,
		/obj/item/reagent_containers/food/snacks/egg = 4,
	)
	pathtools = list(/obj/item/kitchen/sushimat)
	result = /obj/item/reagent_containers/food/snacks/sliceable/TobikoEgg_maki
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/sushi_Tai
	name = "Суши тай"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/catfishmeat = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_Tai
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/Tai_maki
	name = "Ролл тай-маки"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/catfishmeat = 4,
	)
	pathtools = list(/obj/item/kitchen/sushimat)
	result = /obj/item/reagent_containers/food/snacks/sliceable/Tai_maki
	category = CAT_FOOD
	subcategory = CAT_SUSHI

/datum/crafting_recipe/food

/datum/crafting_recipe/food/New()
	parts |= reqs

/datum/crafting_recipe/food/cak
	name = "Живой кот-торт"
	reqs = list(
		/obj/item/organ/internal/brain = 1,
		/obj/item/organ/internal/heart = 1,
		/obj/item/reagent_containers/food/snacks/sliceable/birthdaycake  = 1,
		/obj/item/reagent_containers/food/snacks/meat  = 3,
		/datum/reagent/blood = 30,
		/datum/reagent/consumable/sprinkles = 5,
		/datum/reagent/teslium = 1,
	)
	result = /mob/living/simple_animal/pet/cat/cak
	category = CAT_FOOD
	subcategory = CAT_CAKE //Cat! Haha, get it? CAT? GET IT? We get it - Love Felines -Foxes are better

/datum/crafting_recipe/food/liarscake
	name = "Шоколадный торт со свечкой"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/chocolatecake = 1,
		/obj/item/candle = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/chocolatecake/liarscake
	category = CAT_FOOD
	subcategory = CAT_CAKE
