// Citrus - base type
/obj/item/reagent_containers/food/snacks/grown/citrus
	seed = /obj/item/seeds/lime
	name = "citrus"
	gender = MALE
	desc = "Такой кислый, что лицо само скривится."
	icon_state = "lime"
	bitesize_mod = 2
	wine_power = 0.3

/obj/item/reagent_containers/food/snacks/grown/citrus/get_ru_names()
	return alist(
		NOMINATIVE = "цитрус",
		GENITIVE = "цитруса",
		DATIVE = "цитрусу",
		ACCUSATIVE = "цитрус",
		INSTRUMENTAL = "цитрусом",
		PREPOSITIONAL = "цитрусе",
	)

// Lime
/obj/item/seeds/lime
	name = "pack of lime seeds"
	packet_contents = "семян лайма"
	desc = "Очень кислые семена."
	icon_state = "seed-lime"
	species = "lime"
	plantname = "Lime Tree"
	plant_name_ru = "лаймовое дерево"
	product = /obj/item/reagent_containers/food/snacks/grown/citrus/lime
	lifespan = 55
	endurance = 50
	yield = 4
	potency = 15
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/orange)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/citrus/lime
	name = "lime"
	filling_color = "#00FF00"
	tastes = list("lime" = 1)

/obj/item/reagent_containers/food/snacks/grown/citrus/lime/get_ru_names()
	return alist(
		NOMINATIVE = "лайм",
		GENITIVE = "лайма",
		DATIVE = "лайму",
		ACCUSATIVE = "лайм",
		INSTRUMENTAL = "лаймом",
		PREPOSITIONAL = "лайме",
	)

// Orange
/obj/item/seeds/orange
	name = "pack of orange seeds"
	packet_contents = "семян апельсина"
	desc = "Кислые семена."
	icon_state = "seed-orange"
	species = "orange"
	plantname = "Orange Tree"
	plant_name_ru = "апельсиновое дерево"
	product = /obj/item/reagent_containers/food/snacks/grown/citrus/orange
	lifespan = 60
	endurance = 50
	yield = 5
	potency = 20
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "lime-grow"
	icon_dead = "lime-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/lime, /obj/item/seeds/orange_3d)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/citrus/orange
	seed = /obj/item/seeds/orange
	name = "orange"
	desc = "Сочный фрукт с приятной кислинкой."
	icon_state = "orange" // Sprite created by https://github.com/binarysudoku for Goonstation, They have relicensed it for our use.
	tastes = list("orange" = 1)
	filling_color = "#FFA500"
	distill_reagent = "triple_sec"

/obj/item/reagent_containers/food/snacks/grown/citrus/orange/get_ru_names()
	return alist(
		NOMINATIVE = "апельсин",
		GENITIVE = "апельсина",
		DATIVE = "апельсину",
		ACCUSATIVE = "апельсин",
		INSTRUMENTAL = "апельсином",
		PREPOSITIONAL = "апельсине",
	)

// Lemon
/obj/item/seeds/lemon
	name = "pack of lemon seeds"
	packet_contents = "семян лимона"
	desc = "Кислые семена."
	icon_state = "seed-lemon"
	species = "lemon"
	plantname = "Lemon Tree"
	plant_name_ru = "лимонное дерево"
	product = /obj/item/reagent_containers/food/snacks/grown/citrus/lemon
	lifespan = 55
	endurance = 45
	yield = 4
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "lime-grow"
	icon_dead = "lime-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/firelemon)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/citrus/lemon
	seed = /obj/item/seeds/lemon
	name = "lemon"
	desc = "Если жизнь подсовывает Вам лимоны, сделайте лимонад."
	icon_state = "lemon"
	tastes = list("lemonade" = 1)
	filling_color = "#FFD700"

/obj/item/reagent_containers/food/snacks/grown/citrus/lemon/get_ru_names()
	return alist(
		NOMINATIVE = "лимон",
		GENITIVE = "лимона",
		DATIVE = "лимону",
		ACCUSATIVE = "лимон",
		INSTRUMENTAL = "лимоном",
		PREPOSITIONAL = "лимоне",
	)

// Combustible lemon
/obj/item/seeds/firelemon //combustible lemon is too long so firelemon
	name = "pack of combustible lemon seeds"
	packet_contents = "семян горючего лимона"
	desc = "Если жизнь подсовывает Вам лимоны, не делайте лимонад. Пусть забирает их обратно! Разозлитесь! Не нужны мне Ваши чёртовы лимоны!"
	icon_state = "seed-firelemon"
	species = "firelemon"
	plantname = "Combustible Lemon Tree"
	plant_name_ru = "дерево горючих лимонов"
	product = /obj/item/reagent_containers/food/snacks/grown/firelemon
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "lime-grow"
	icon_dead = "lime-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	lifespan = 55
	endurance = 45
	yield = 4
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/firelemon
	seed = /obj/item/seeds/firelemon
	name = "Combustible Lemon"
	gender = MALE
	desc = "Лимон, с которым шутки плохи."
	icon_state = "firelemon"
	bitesize_mod = 2
	wine_power = 0.7
	tastes = list("burning lemon" = 1)
	wine_flavor = "fire"

/obj/item/reagent_containers/food/snacks/grown/firelemon/get_ru_names()
	return alist(
		NOMINATIVE = "горючий лимон",
		GENITIVE = "горючего лимона",
		DATIVE = "горючему лимону",
		ACCUSATIVE = "горючий лимон",
		INSTRUMENTAL = "горючим лимоном",
		PREPOSITIONAL = "горючем лимоне",
	)

/obj/item/reagent_containers/food/snacks/grown/firelemon/attack_self(mob/living/user)
	user.visible_message(span_warning("[user] активиру[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]!"), span_userdanger("Вы активировали [declent_ru(ACCUSATIVE)]!"))
	investigate_log("[key_name_log(user)] primed a combustible lemon for detonation at [COORD(user)].", INVESTIGATE_BOMB)
	add_attack_logs(user, src, "primed a combustible lemon for detonation", ATKLOG_FEW)
	if(iscarbon(user))
		var/mob/living/carbon/C = user
		C.throw_mode_on()
	icon_state = "firelemon_active"
	playsound(loc, 'sound/weapons/armbomb.ogg', 75, TRUE, -3)
	addtimer(CALLBACK(src, PROC_REF(prime)), rand(10, 60))

/obj/item/reagent_containers/food/snacks/grown/firelemon/burn()
	prime()
	..()

/obj/item/reagent_containers/food/snacks/grown/firelemon/proc/update_mob()
	if(ismob(loc))
		var/mob/M = loc
		M.drop_item_ground(src)

/obj/item/reagent_containers/food/snacks/grown/firelemon/ex_act(severity, target)
	qdel(src) //Ensuring that it's deleted by its own explosion

/obj/item/reagent_containers/food/snacks/grown/firelemon/proc/prime()
	switch(seed.potency) //Combustible lemons are alot like IEDs, lots of flame, very little bang.
		if(0 to 30)
			update_mob()
			explosion(loc, devastation_range = -1, heavy_impact_range = -1, light_impact_range = 2, flame_range = 1, cause = src)
			qdel(src)
		if(31 to 50)
			update_mob()
			explosion(loc, devastation_range = -1, heavy_impact_range = -1, light_impact_range = 2, flame_range = 2, cause = src)
			qdel(src)
		if(51 to 70)
			update_mob()
			explosion(loc, devastation_range = -1, heavy_impact_range = -1, light_impact_range = 2, flame_range = 3, cause = src)
			qdel(src)
		if(71 to 90)
			update_mob()
			explosion(loc, devastation_range = -1, heavy_impact_range = -1, light_impact_range = 2, flame_range = 4, cause = src)
			qdel(src)
		else
			update_mob()
			explosion(loc, devastation_range = -1, heavy_impact_range = -1, light_impact_range = 2, flame_range = 5, cause = src)
			qdel(src)

//3D Orange
/obj/item/seeds/orange_3d
	name = "pack of extradimensional orange seeds"
	packet_contents = "семян межпространственного апельсина"
	desc = "У этих семян хорошо видны полигоны."
	icon_state = "seed-orange"
	species = "orange"
	plantname = "Extradimensional Orange Tree"
	plant_name_ru = "межпространственное апельсиновое дерево"
	product = /obj/item/reagent_containers/food/snacks/grown/citrus/orange_3d
	lifespan = 60
	endurance = 50
	yield = 5
	potency = 20
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "lime-grow"
	icon_dead = "lime-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment = 0.05, /datum/reagent/formaldehyde = 0.15)

/obj/item/reagent_containers/food/snacks/grown/citrus/orange_3d
	seed = /obj/item/seeds/orange_3d
	name = "extradimensional orange"
	desc = "Его форму трудно даже представить."
	icon_state = "orang"
	filling_color = "#FFA500"
	distill_reagent = /datum/reagent/lsd
	tastes = list("polygons" = 1, "oranges" = 1)
	var/big_icon = TRUE

/obj/item/reagent_containers/food/snacks/grown/citrus/orange_3d/get_ru_names()
	return alist(
		NOMINATIVE = "межпространственный апельсин",
		GENITIVE = "межпространственного апельсина",
		DATIVE = "межпространственному апельсину",
		ACCUSATIVE = "межпространственный апельсин",
		INSTRUMENTAL = "межпространственным апельсином",
		PREPOSITIONAL = "межпространственном апельсине",
	)

/obj/item/reagent_containers/food/snacks/grown/citrus/orange_3d/equipped(mob/user, slot, initial = FALSE)
	big_icon = FALSE
	update_icon(UPDATE_ICON_STATE)
	. = ..()

/obj/item/reagent_containers/food/snacks/grown/citrus/orange_3d/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	big_icon = TRUE
	update_icon(UPDATE_ICON_STATE)

/obj/item/reagent_containers/food/snacks/grown/citrus/orange_3d/update_icon_state()
	icon_state = big_icon ? "orang" : "orange"

/obj/item/reagent_containers/food/snacks/grown/citrus/tangerine
	name = "tangerine"
	desc = "Очень ароматный, вкусный и полезный фрукт. Жаль, что достать его можно только в новогодние праздники."
	icon_state = "tangerine"
	filling_color = "#FFA500"
	tastes = list("нового года" = 1)
	list_reagents = list(/datum/reagent/medicine/adminordrazine = 1, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/drink/orangejuice = 5, /datum/reagent/consumable/nutriment = 5)
	antable = FALSE
	bitecount = 3

/obj/item/reagent_containers/food/snacks/grown/citrus/tangerine/get_ru_names()
	return alist(
		NOMINATIVE = "мандарин",
		GENITIVE = "мандарина",
		DATIVE = "мандарину",
		ACCUSATIVE = "мандарин",
		INSTRUMENTAL = "мандарином",
		PREPOSITIONAL = "мандарине",
	)
