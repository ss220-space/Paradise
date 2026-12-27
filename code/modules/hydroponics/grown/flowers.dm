// Poppy
/obj/item/seeds/poppy
	name = "pack of poppy seeds"
	packet_contents = "семян мака"
	desc = "Из этих семян вырастает мак."
	icon_state = "seed-poppy"
	species = "poppy"
	plantname = "Poppy Plants"
	plant_name_ru = "мак"
	product = /obj/item/reagent_containers/food/snacks/grown/poppy
	endurance = 10
	maturation = 8
	yield = 6
	potency = 20
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	icon_grow = "poppy-grow"
	icon_dead = "poppy-dead"
	reagents_add = list(/datum/reagent/medicine/bicaridine = 0.2, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/poppy
	seed = /obj/item/seeds/poppy
	name = "poppy"
	gender = MALE
	desc = "Издавна служит символом покоя, мира и смерти."
	icon_state = "poppy"
	slot_flags = ITEM_SLOT_HEAD
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("poppy" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/vermouth

/obj/item/reagent_containers/food/snacks/grown/poppy/get_ru_names()
	return alist(
		NOMINATIVE = "мак",
		GENITIVE = "мака",
		DATIVE = "маку",
		ACCUSATIVE = "мак",
		INSTRUMENTAL = "маком",
		PREPOSITIONAL = "маке",
	)

// Lily
/obj/item/seeds/lily
	name = "pack of lily seeds"
	packet_contents = "семян лилии"
	desc = "Из этих семян вырастает лилия."
	icon_state = "seed-lily"
	species = "lily"
	plantname = "Lily Plants"
	plant_name_ru = "лилия"
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	icon_grow = "lily-grow"
	icon_dead = "lily-dead"
	icon_harvest = "lily-harvest"
	endurance = 10
	maturation = 8
	yield = 6
	potency = 20
	growthstages = 3
	product = /obj/item/reagent_containers/food/snacks/grown/lily
	mutatelist = list()

/obj/item/reagent_containers/food/snacks/grown/lily
	seed = /obj/item/seeds/lily
	name = "lily"
	gender = FEMALE
	desc = "Красивый белый цветок. В одних культурах символизирует нежность и любовь, в других — чистоту и невинность."
	icon_state = "lily"
	slot_flags = ITEM_SLOT_HEAD
	tastes = list("lily" = 1)
	filling_color = "#FFA500"

/obj/item/reagent_containers/food/snacks/grown/lily/get_ru_names()
	return alist(
		NOMINATIVE = "лилия",
		GENITIVE = "лилии",
		DATIVE = "лилии",
		ACCUSATIVE = "лилию",
		INSTRUMENTAL = "лилией",
		PREPOSITIONAL = "лилии",
	)

// Geranium
/obj/item/seeds/geranium
	name = "pack of geranium seeds"
	packet_contents = "семян герани"
	desc = "Из этих семян вырастает герань."
	icon_state = "seed-geranium"
	species = "geranium"
	plantname = "Geranium Plants"
	plant_name_ru = "герань"
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	icon_grow = "geranium-grow"
	icon_dead = "geranium-dead"
	icon_harvest = "geranium-harvest"
	growthstages = 3
	endurance = 30
	maturation = 5
	yield = 4
	potency = 25
	product = /obj/item/reagent_containers/food/snacks/grown/geranium
	mutatelist = list(/obj/item/seeds/geranium/forgetmenot)
	reagents_add = list(/datum/reagent/medicine/bicaridine = 0.2, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/geranium
	seed = /obj/item/seeds/geranium
	name = "geranium"
	gender = FEMALE
	desc = "Кисть мелких фиолетовых цветков. Герань дарят в знак дружбы и с пожеланиями здоровья и счастья."
	icon_state = "geranium"
	slot_flags = ITEM_SLOT_HEAD
	tastes = list("geranium" = 1)
	filling_color = "#008B8B"

/obj/item/reagent_containers/food/snacks/grown/geranium/get_ru_names()
	return alist(
		NOMINATIVE = "герань",
		GENITIVE = "герани",
		DATIVE = "герани",
		ACCUSATIVE = "герань",
		INSTRUMENTAL = "геранью",
		PREPOSITIONAL = "герани",
	)

// Forget-me-not
/obj/item/seeds/geranium/forgetmenot
	name = "pack of forget-me-not seeds"
	packet_contents = "семян незабудки"
	desc = "Из этих семян вырастает незабудка."
	icon_state = "seed-forget_me_not"
	species = "forget_me_not"
	plantname = "Forget-me-not Plants"
	plant_name_ru = "незабудка"
	icon_grow = "forget_me_not-grow"
	icon_dead = "forget_me_not-dead"
	icon_harvest = "forget_me_not-harvest"
	product = /obj/item/reagent_containers/food/snacks/grown/geranium/forgetmenot
	reagents_add = list(/datum/reagent/medicine/kelotane = 0.2, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/geranium/forgetmenot
	name = "forget-me-not"
	desc = "Крохотные голубые цветки символизируют память, уважение и верность."
	icon_state = "forget_me_not"
	tastes = list("forget-me-not" = 1)
	filling_color = "#4466ff"

/obj/item/reagent_containers/food/snacks/grown/geranium/forgetmenot/get_ru_names()
	return alist(
		NOMINATIVE = "незабудка",
		GENITIVE = "незабудки",
		DATIVE = "незабудке",
		ACCUSATIVE = "незабудку",
		INSTRUMENTAL = "незабудкой",
		PREPOSITIONAL = "незабудке",
	)

// Moonlight
/obj/item/seeds/moonlight
	name = "pack of moonlight seeds"
	packet_contents = "семян лунного света"
	desc = "Из этих семян вырастает лунный свет."
	icon_state = "seed-moonlight"
	species = "moonlight"
	plantname = "Moonlight Plants"
	plant_name_ru = "лунный свет"
	product = /obj/item/reagent_containers/food/snacks/grown/moonlight
	lifespan = 45
	endurance = 40
	maturation = 8
	production = 5
	genes = list(/datum/plant_gene/trait/glow)
	icon_grow = "moonlight-grow"
	icon_dead = "moonlight-dead"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.02, /datum/reagent/consumable/nutriment/vitamin = 0.03, /datum/reagent/moonlin = 0.1)

/obj/item/reagent_containers/food/snacks/grown/moonlight
	seed = /obj/item/seeds/moonlight
	name = "moonlight"
	gender = MALE
	desc = "Красивый мерцающий цветок."
	origin_tech = "biotech=4"
	icon_state = "moonlight"
	tastes = list("moonlin" = 1)
	filling_color = "#46fdfd"
	slot_flags = ITEM_SLOT_HEAD

/obj/item/reagent_containers/food/snacks/grown/moonlight/get_ru_names()
	return alist(
		NOMINATIVE = "лунный свет",
		GENITIVE = "лунного света",
		DATIVE = "лунному свету",
		ACCUSATIVE = "лунный свет",
		INSTRUMENTAL = "лунным светом",
		PREPOSITIONAL = "лунном свете",
	)

// Harebell
/obj/item/seeds/harebell
	name = "pack of harebell seeds"
	packet_contents = "семян колокольчика"
	desc = "Из этих семян вырастают изящные маленькие колокольчики."
	icon_state = "seed-harebell"
	species = "harebell"
	plantname = "Harebells"
	plant_name_ru = "колокольчик"
	product = /obj/item/reagent_containers/food/snacks/grown/harebell
	lifespan = 100
	endurance = 20
	maturation = 7
	production = 1
	yield = 2
	potency = 30
	growthstages = 4
	genes = list(/datum/plant_gene/trait/plant_type/weed_hardy)
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.04)

/obj/item/reagent_containers/food/snacks/grown/harebell
	seed = /obj/item/seeds/harebell
	name = "harebell"
	gender = MALE
	desc = "Нежный голубой цветок на тонком стебле. Поэты сравнивали цвет его лепестков с голубизной вен."
	icon_state = "harebell"
	slot_flags = ITEM_SLOT_HEAD
	filling_color = "#E6E6FA"
	tastes = list("harebell" = 1)
	bitesize_mod = 3
	distill_reagent = /datum/reagent/consumable/ethanol/vermouth

/obj/item/reagent_containers/food/snacks/grown/harebell/get_ru_names()
	return alist(
		NOMINATIVE = "колокольчик",
		GENITIVE = "колокольчика",
		DATIVE = "колокольчику",
		ACCUSATIVE = "колокольчик",
		INSTRUMENTAL = "колокольчиком",
		PREPOSITIONAL = "колокольчике",
	)

// Sunflower
/obj/item/seeds/sunflower
	name = "pack of sunflower seeds"
	packet_contents = "семян подсолнечника"
	desc = "Из этих семян вырастает подсолнечник."
	icon_state = "seed-sunflower"
	species = "sunflower"
	plantname = "Sunflowers"
	plant_name_ru = "подсолнечник"
	product = /obj/item/grown/sunflower
	endurance = 20
	production = 2
	yield = 2
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	icon_grow = "sunflower-grow"
	icon_dead = "sunflower-dead"
	mutatelist = list(/obj/item/seeds/sunflower/moonflower, /obj/item/seeds/sunflower/novaflower)
	reagents_add = list(/datum/reagent/consumable/cornoil = 0.08, /datum/reagent/consumable/nutriment/plantmatter = 0.04)

/obj/item/grown/sunflower // FLOWER POWER!
	seed = /obj/item/seeds/sunflower
	name = "sunflower"
	gender = MALE
	desc = "Красавец! Только не вздумайте топтать подсолнухи: кое-кто за это до смерти забьёт."
	icon_state = "sunflower"
	damtype = "fire"
	slot_flags = ITEM_SLOT_HEAD
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3

/obj/item/grown/sunflower/get_ru_names()
	return alist(
		NOMINATIVE = "подсолнечник",
		GENITIVE = "подсолнечника",
		DATIVE = "подсолнечнику",
		ACCUSATIVE = "подсолнечник",
		INSTRUMENTAL = "подсолнечником",
		PREPOSITIONAL = "подсолнечнике",
	)

/obj/item/grown/sunflower/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	to_chat(target, "[span_notice("[user] ударя[PLUR_ET_YUT(user)] вас подсолнухом!")] [span_boldnotice("СИЛА ЦВЕТОВ!")]")
	to_chat(user, "Вы бьёте [target.declent_ru(ACCUSATIVE)] подсолнухом. [span_boldnotice("СИЛА ЦВЕТОВ!")]")
	return ATTACK_CHAIN_PROCEED_SUCCESS

// Moonflower
/obj/item/seeds/sunflower/moonflower
	name = "pack of moonflower seeds"
	packet_contents = "семян луноцвета"
	desc = "Из этих семян вырастает луноцвет."
	icon_state = "seed-moonflower"
	species = "moonflower"
	plantname = "Moonflowers"
	plant_name_ru = "луноцвет"
	icon_grow = "moonflower-grow"
	product = /obj/item/reagent_containers/food/snacks/grown/moonflower
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/ethanol/moonshine = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.02, /datum/reagent/consumable/nutriment/plantmatter = 0.02)
	rarity = 15

/obj/item/reagent_containers/food/snacks/grown/moonflower
	seed = /obj/item/seeds/sunflower/moonflower
	name = "moonflower"
	gender = MALE
	desc = "Хранить не ближе пятидесяти ярдов от оборотней."
	icon_state = "moonflower"
	slot_flags = ITEM_SLOT_HEAD
	filling_color = "#E6E6FA"
	bitesize_mod = 2
	tastes = list("moonflower" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/absinthe  //It's made from flowers.

/obj/item/reagent_containers/food/snacks/grown/moonflower/get_ru_names()
	return alist(
		NOMINATIVE = "луноцвет",
		GENITIVE = "луноцвета",
		DATIVE = "луноцвету",
		ACCUSATIVE = "луноцвет",
		INSTRUMENTAL = "луноцветом",
		PREPOSITIONAL = "луноцвете",
	)

// Novaflower
/obj/item/seeds/sunflower/novaflower
	name = "pack of novaflower seeds"
	packet_contents = "семян цветка сверхновой"
	desc = "Из этих семян вырастает цветок сверхновой."
	icon_state = "seed-novaflower"
	species = "novaflower"
	plantname = "Novaflowers"
	plant_name_ru = "цветок сверхновой"
	icon_grow = "novaflower-grow"
	product = /obj/item/grown/novaflower
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/condensedcapsaicin = 0.25, /datum/reagent/consumable/capsaicin = 0.3, /datum/reagent/consumable/nutriment/plantmatter = 0)
	rarity = 20

/obj/item/grown/novaflower
	seed = /obj/item/seeds/sunflower/novaflower
	name = "novaflower"
	gender = MALE
	desc = "Лепестки пахнут дымом летнего костра."
	icon_state = "novaflower"
	damtype = "fire"
	slot_flags = ITEM_SLOT_HEAD
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3
	attack_verb = list("обжарил", "опалил", "ужалил")

/obj/item/grown/novaflower/get_ru_names()
	return alist(
		NOMINATIVE = "цветок сверхновой",
		GENITIVE = "цветка сверхновой",
		DATIVE = "цветку сверхновой",
		ACCUSATIVE = "цветок сверхновой",
		INSTRUMENTAL = "цветком сверхновой",
		PREPOSITIONAL = "цветке сверхновой",
	)

/obj/item/grown/novaflower/add_juice()
	..()
	force = round((5 + seed.potency / 5), 1)

/obj/item/grown/novaflower/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.))
		return .

	to_chat(target, span_danger("Вы вспыхиваете от жара [declent_ru(GENITIVE)]!"))
	target.adjust_fire_stacks(seed.potency / 20)
	if(target.IgniteMob())
		add_attack_logs(user, target, "set on fire", ATKLOG_FEW)

/obj/item/grown/novaflower/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag)
		return
	if(force > 0)
		force -= rand(1, (force / 3) + 1)
	else
		to_chat(usr, span_warning("От ударов с [declent_ru(GENITIVE)] осыпались все лепестки!"))
		usr.temporarily_remove_item_from_inventory(src)
		qdel(src)

/obj/item/grown/novaflower/pickup(mob/living/carbon/human/user)
	. = ..()
	if(!user.gloves)
		to_chat(user, span_danger("Вы обожгли голую руку о [declent_ru(ACCUSATIVE)]!"))
		user.adjustFireLoss(rand(1, 5))
//Shavel
/obj/item/seeds/shavel
	name = "pack of shavel seeds"
	packet_contents = "семян щавеля"
	desc = "Из этих семян вырастает щавель."
	icon_state = "seed-shavel"
	species = "shavel"
	plantname = "Shavel Plants"
	plant_name_ru = "щавель"
	product = /obj/item/reagent_containers/food/snacks/grown/shavel
	lifespan = 60
	endurance = 65
	potency = 15
	production = 2
	yield = 7
	growthstages = 3
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	icon_grow = "shavel-grow"
	icon_dead = "shavel-dead"
	icon_harvest = "shavel-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.04, /datum/reagent/consumable/nutriment/vitamin = 0.15)

/obj/item/reagent_containers/food/snacks/grown/shavel
	seed = /obj/item/seeds/shavel
	name = "shavel"
	gender = MALE
	desc = "Свежий лист щавеля."
	origin_tech = "biotech=2"
	icon_state = "shavel"
	tastes = list("sour weed" = 1)
	filling_color = "#177025"

/obj/item/reagent_containers/food/snacks/grown/shavel/get_ru_names()
	return alist(
		NOMINATIVE = "лист щавеля",
		GENITIVE = "листа щавеля",
		DATIVE = "листу щавеля",
		ACCUSATIVE = "лист щавеля",
		INSTRUMENTAL = "листом щавеля",
		PREPOSITIONAL = "листе щавеля",
	)

//Red flower
/obj/item/seeds/redflower
	name = "pack of red flower seeds"
	packet_contents = "семян красного цветка"
	desc = "Из этих семян вырастает красный цветок."
	icon_state = "seed-redflower"
	species = "redflower"
	plantname = "Red flowers"
	plant_name_ru = "красный цветок"
	product = /obj/item/reagent_containers/food/snacks/grown/redflower
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	icon_dead = "redflower-dead"
	icon_harvest = "redflower-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	endurance = 10
	maturation = 8
	yield = 6
	potency = 20
	growthstages = 3
	icon_grow = "redflower-grow"

/obj/item/reagent_containers/food/snacks/grown/redflower
	seed = /obj/item/seeds/redflower
	name = "red flower"
	gender = MALE
	desc = "Яркий красный цветок."
	icon_state = "redflower"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/redflower/get_ru_names()
	return alist(
		NOMINATIVE = "красный цветок",
		GENITIVE = "красного цветка",
		DATIVE = "красному цветку",
		ACCUSATIVE = "красный цветок",
		INSTRUMENTAL = "красным цветком",
		PREPOSITIONAL = "красном цветке",
	)

//Flowerlamp
/obj/item/seeds/flowerlamp
	name = "pack of flowerlamp seeds"
	packet_contents = "семян цветка-лампы"
	desc = "Из этих семян вырастает цветок-лампа."
	icon_state = "seed-flowerlamp"
	species = "flowerlamp"
	plantname = "Flowerlamp"
	plant_name_ru = "цветок-лампа"
	product = /obj/item/reagent_containers/food/snacks/grown/flowerlamp
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	icon_dead = "flowerlamp-dead"
	icon_harvest = "flowerlamp-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	endurance = 10
	maturation = 8
	yield = 6
	potency = 20
	growthstages = 3
	icon_grow = "flowerlamp-grow"

/obj/item/reagent_containers/food/snacks/grown/flowerlamp
	seed = /obj/item/seeds/flowerlamp
	name = "flowerlamp"
	gender = MALE
	desc = "Цветок, похожий на маленький светильник."
	icon_state = "flowerlamp"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/flowerlamp/get_ru_names()
	return alist(
		NOMINATIVE = "цветок-лампа",
		GENITIVE = "цветка-лампы",
		DATIVE = "цветку-лампе",
		ACCUSATIVE = "цветок-лампу",
		INSTRUMENTAL = "цветком-лампой",
		PREPOSITIONAL = "цветке-лампе",
	)

//White Carnation
/obj/item/seeds/carnation
	name = "pack of white carnation seeds"
	packet_contents = "семян белой гвоздики"
	desc = "Из этих семян вырастает белая гвоздика."
	icon_state = "seed-whitecarnation"
	species = "whitecarnation"
	plantname = "white carnation"
	plant_name_ru = "белая гвоздика"
	product = /obj/item/reagent_containers/food/snacks/grown/whitecarnation
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	icon_dead = "whitecarnation-dead"
	icon_harvest = "whitecarnation-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	endurance = 10
	maturation = 8
	yield = 6
	potency = 20
	growthstages = 3
	icon_grow = "whitecarnation-grow"
	mutatelist = list(/obj/item/seeds/carnation/red)

/obj/item/reagent_containers/food/snacks/grown/whitecarnation
	seed = /obj/item/seeds/carnation
	name = "white carnation"
	gender = FEMALE
	desc = "Гвоздика с белыми лепестками."
	icon_state = "whitecarnation"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/whitecarnation/get_ru_names()
	return alist(
		NOMINATIVE = "белая гвоздика",
		GENITIVE = "белой гвоздики",
		DATIVE = "белой гвоздике",
		ACCUSATIVE = "белую гвоздику",
		INSTRUMENTAL = "белой гвоздикой",
		PREPOSITIONAL = "белой гвоздике",
	)

//Red carnation
/obj/item/seeds/carnation/red
	name = "pack of red carnation seeds"
	packet_contents = "семян красной гвоздики"
	desc = "Из этих семян вырастает красная гвоздика."
	icon_state = "seed-redcarnation"
	species = "redcarnation"
	plantname = "red carnation"
	plant_name_ru = "красная гвоздика"
	product = /obj/item/reagent_containers/food/snacks/grown/redcarnation
	icon_dead = "redcarnation-dead"
	icon_harvest = "redcarnation-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	icon_grow = "redcarnation-grow"

/obj/item/reagent_containers/food/snacks/grown/redcarnation
	seed = /obj/item/seeds/carnation/red
	name = "red carnation"
	gender = FEMALE
	desc = "Гвоздика с красными лепестками."
	icon_state = "redcarnation"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/redcarnation/get_ru_names()
	return alist(
		NOMINATIVE = "красная гвоздика",
		GENITIVE = "красной гвоздики",
		DATIVE = "красной гвоздике",
		ACCUSATIVE = "красную гвоздику",
		INSTRUMENTAL = "красной гвоздикой",
		PREPOSITIONAL = "красной гвоздике",
	)

//White tulp
/obj/item/seeds/tulp
	name = "pack of white tulp seeds"
	packet_contents = "семян белого тюльпана"
	desc = "Из этих семян вырастает белый тюльпан."
	icon_state = "seed-whitetulp"
	species = "whitetulp"
	plantname = "white tulp"
	plant_name_ru = "белый тюльпан"
	product = /obj/item/reagent_containers/food/snacks/grown/whitetulp
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	icon_dead = "whitetulp-dead"
	icon_harvest = "whitetulp-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	endurance = 10
	maturation = 8
	yield = 6
	potency = 20
	growthstages = 3
	icon_grow = "whitetulp-grow"
	mutatelist = list(/obj/item/seeds/tulp/yellow, /obj/item/seeds/tulp/pink)

/obj/item/reagent_containers/food/snacks/grown/whitetulp
	seed = /obj/item/seeds/tulp
	name = "white tulp"
	gender = MALE
	desc = "Тюльпан с белыми лепестками."
	icon_state = "whitetulp"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/whitetulp/get_ru_names()
	return alist(
		NOMINATIVE = "белый тюльпан",
		GENITIVE = "белого тюльпана",
		DATIVE = "белому тюльпану",
		ACCUSATIVE = "белый тюльпан",
		INSTRUMENTAL = "белым тюльпаном",
		PREPOSITIONAL = "белом тюльпане",
	)

//Yellow tulp
/obj/item/seeds/tulp/yellow
	name = "pack of yellow tulp seeds"
	packet_contents = "семян жёлтого тюльпана"
	desc = "Из этих семян вырастает жёлтый тюльпан."
	icon_state = "seed-yellowtulp"
	species = "yellowtulp"
	plantname = "yellow tulp"
	plant_name_ru = "жёлтый тюльпан"
	product = /obj/item/reagent_containers/food/snacks/grown/yellowtulp
	icon_dead = "yellowtulp-dead"
	icon_harvest = "yellowtulp-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	icon_grow = "yellowtulp-grow"

/obj/item/reagent_containers/food/snacks/grown/yellowtulp
	seed = /obj/item/seeds/tulp/yellow
	name = "yellow tulp"
	gender = MALE
	desc = "Тюльпан с жёлтыми лепестками."
	icon_state = "yellowtulp"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/yellowtulp/get_ru_names()
	return alist(
		NOMINATIVE = "жёлтый тюльпан",
		GENITIVE = "жёлтого тюльпана",
		DATIVE = "жёлтому тюльпану",
		ACCUSATIVE = "жёлтый тюльпан",
		INSTRUMENTAL = "жёлтым тюльпаном",
		PREPOSITIONAL = "жёлтом тюльпане",
	)

//Pink tulp
/obj/item/seeds/tulp/pink
	name = "pack of pink tulp seeds"
	packet_contents = "семян розового тюльпана"
	desc = "Из этих семян вырастает розовый тюльпан."
	icon_state = "seed-pinktulp"
	species = "pinktulp"
	plantname = "pink tulp"
	plant_name_ru = "розовый тюльпан"
	product = /obj/item/reagent_containers/food/snacks/grown/pinktulp
	icon_dead = "pinktulp-dead"
	icon_harvest = "pinktulp-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	icon_grow = "pinktulp-grow"

/obj/item/reagent_containers/food/snacks/grown/pinktulp
	seed = /obj/item/seeds/tulp/pink
	name = "pink tulp"
	gender = MALE
	desc = "Тюльпан с розовыми лепестками."
	icon_state = "pinktulp"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/pinktulp/get_ru_names()
	return alist(
		NOMINATIVE = "розовый тюльпан",
		GENITIVE = "розового тюльпана",
		DATIVE = "розовому тюльпану",
		ACCUSATIVE = "розовый тюльпан",
		INSTRUMENTAL = "розовым тюльпаном",
		PREPOSITIONAL = "розовом тюльпане",
	)

//Chamomile
/obj/item/seeds/chamomile
	name = "pack of chamomile seeds"
	packet_contents = "семян ромашки"
	desc = "Из этих семян вырастает ромашка."
	icon_state = "seed-chamomile"
	species = "chamomile"
	plantname = "chamomile"
	plant_name_ru = "ромашка"
	product = /obj/item/reagent_containers/food/snacks/grown/chamomile
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	icon_dead = "chamomile-dead"
	icon_harvest = "chamomile-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	endurance = 10
	maturation = 8
	yield = 6
	potency = 20
	growthstages = 3
	icon_grow = "chamomile-grow"
	mutatelist = list(/obj/item/seeds/chamomile/red)

/obj/item/reagent_containers/food/snacks/grown/chamomile
	seed = /obj/item/seeds/chamomile
	name = "chamomile"
	gender = FEMALE
	desc = "Нежная ромашка с белыми лепестками."
	icon_state = "chamomile"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/chamomile/get_ru_names()
	return alist(
		NOMINATIVE = "ромашка",
		GENITIVE = "ромашки",
		DATIVE = "ромашке",
		ACCUSATIVE = "ромашку",
		INSTRUMENTAL = "ромашкой",
		PREPOSITIONAL = "ромашке",
	)

//Red chamomile
/obj/item/seeds/chamomile/red
	name = "pack of red chamomile seeds"
	packet_contents = "семян красной ромашки"
	desc = "Из этих семян вырастает красная ромашка."
	icon_state = "seed-redchamomile"
	species = "redchamomile"
	plantname = "red chamomile"
	plant_name_ru = "красная ромашка"
	product = /obj/item/reagent_containers/food/snacks/grown/redchamomile
	icon_dead = "redchamomile-dead"
	icon_harvest = "redchamomile-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	icon_grow = "redchamomile-grow"

/obj/item/reagent_containers/food/snacks/grown/redchamomile
	seed = /obj/item/seeds/chamomile/red
	name = "red chamomile"
	gender = FEMALE
	desc = "Ромашка с красными лепестками."
	icon_state = "redchamomile"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/redchamomile/get_ru_names()
	return alist(
		NOMINATIVE = "красная ромашка",
		GENITIVE = "красной ромашки",
		DATIVE = "красной ромашке",
		ACCUSATIVE = "красную ромашку",
		INSTRUMENTAL = "красной ромашкой",
		PREPOSITIONAL = "красной ромашке",
	)

//White rose
/obj/item/seeds/rose
	name = "pack of white rose seeds"
	packet_contents = "семян белой розы"
	desc = "Из этих семян вырастает белая роза."
	icon_state = "seed-whiterose"
	species = "whiterose"
	plantname = "white rose"
	plant_name_ru = "белая роза"
	product = /obj/item/reagent_containers/food/snacks/grown/whiterose
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	icon_dead = "whiterose-dead"
	icon_harvest = "whiterose-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	endurance = 10
	maturation = 8
	yield = 6
	potency = 20
	growthstages = 3
	icon_grow = "whiterose-grow"
	mutatelist = list(/obj/item/seeds/rose/red)
	genes = list(/datum/plant_gene/trait/stinging)

/obj/item/reagent_containers/food/snacks/grown/whiterose
	seed = /obj/item/seeds/rose
	name = "white rose"
	gender = FEMALE
	desc = "Роза с белыми лепестками."
	icon_state = "whiterose"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/whiterose/get_ru_names()
	return alist(
		NOMINATIVE = "белая роза",
		GENITIVE = "белой розы",
		DATIVE = "белой розе",
		ACCUSATIVE = "белую розу",
		INSTRUMENTAL = "белой розой",
		PREPOSITIONAL = "белой розе",
	)

//Red rose
/obj/item/seeds/rose/red
	name = "pack of red rose seeds"
	packet_contents = "семян красной розы"
	desc = "Из этих семян вырастает красная роза."
	icon_state = "seed-redrose"
	species = "redrose"
	plantname = "red rose"
	plant_name_ru = "красная роза"
	product = /obj/item/reagent_containers/food/snacks/grown/redrose
	icon_dead = "redrose-dead"
	icon_harvest = "redrose-harvest"
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.05)
	icon_grow = "redrose-grow"
	genes = list(/datum/plant_gene/trait/stinging)

/obj/item/reagent_containers/food/snacks/grown/redrose
	seed = /obj/item/seeds/rose/red
	name = "red rose"
	gender = FEMALE
	desc = "Роза с красными лепестками."
	icon_state = "redrose"
	filling_color = "#FF6347"
	bitesize_mod = 3
	tastes = list("flower" = 1)

/obj/item/reagent_containers/food/snacks/grown/redrose/get_ru_names()
	return alist(
		NOMINATIVE = "красная роза",
		GENITIVE = "красной розы",
		DATIVE = "красной розе",
		ACCUSATIVE = "красную розу",
		INSTRUMENTAL = "красной розой",
		PREPOSITIONAL = "красной розе",
	)
