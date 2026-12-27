// Starthistle
/obj/item/seeds/starthistle
	name = "pack of starthistle seeds"
	packet_contents = "семян василька колючего"
	desc = "Живучий сорняк: часто прорастает даже сквозь трещины в покрытии стоянок космических кораблей."
	icon_state = "seed-starthistle"
	species = "starthistle"
	plantname = "Starthistle"
	plant_name_ru = "василёк колючий"
	lifespan = 70
	endurance = 50 // damm pesky weeds
	maturation = 5
	production = 1
	yield = 2
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_flowers.dmi'
	genes = list(/datum/plant_gene/trait/plant_type/weed_hardy)
	mutatelist = list(/obj/item/seeds/starthistle/corpse_flower)

/obj/item/seeds/starthistle/harvest(mob/user)
	var/obj/machinery/hydroponics/parent = loc
	var/seed_count = yield
	if(prob(getYield() * 20))
		seed_count++
		var/output_loc = parent.Adjacent(user) ? user.loc : parent.loc
		for(var/i in 1 to seed_count)
			var/obj/item/seeds/starthistle/harvestseeds = Copy()
			harvestseeds.forceMove(output_loc)

	parent.update_tray()

// Corpse flower
/obj/item/seeds/starthistle/corpse_flower
	name = "corpse flower seed pack"
	desc = "Вид растения, испускающий ужасный запах. В тяжёлых атмосферных условиях запах перестаёт вырабатываться."
	icon_state = "seed-corpse-flower"
	species = "corpse-flower"
	plantname = "Трупный цветок"
	plant_name_ru = "трупный цветок"
	production = 2
	genes = list(/datum/plant_gene/trait/gas_production)
	mutatelist = list()
	reagents_add = list(/datum/reagent/formaldehyde = 0.1, /datum/reagent/fluorine = 0.1)

/obj/item/seeds/starthistle/corpse_flower/get_ru_names()
	return alist(
		NOMINATIVE = "пакет семян трупного цветка",
		GENITIVE = "пакета семян трупного цветка",
		DATIVE = "пакету семян трупного цветка",
		ACCUSATIVE = "пакет семян трупного цветка",
		INSTRUMENTAL = "пакетом семян трупного цветка",
		PREPOSITIONAL = "пакете семян трупного цветка",
	)

// Cabbage
/obj/item/seeds/cabbage
	name = "pack of cabbage seeds"
	packet_contents = "семян капусты"
	desc = "Из этих семян вырастает капуста."
	icon_state = "seed-cabbage"
	species = "cabbage"
	plantname = "Cabbages"
	plant_name_ru = "капуста"
	product = /obj/item/reagent_containers/food/snacks/grown/cabbage
	lifespan = 50
	endurance = 25
	maturation = 3
	production = 5
	yield = 4
	growthstages = 1
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/replicapod)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/cabbage
	seed = /obj/item/seeds/cabbage
	name = "cabbage"
	gender = FEMALE
	desc = "Фу-у-у. Капуста."
	icon_state = "cabbage"
	filling_color = "#90EE90"
	bitesize_mod = 2
	tastes = list("cabbage" = 1)
	wine_power = 0.2

/obj/item/reagent_containers/food/snacks/grown/cabbage/get_ru_names()
	return alist(
		NOMINATIVE = "капуста",
		GENITIVE = "капусты",
		DATIVE = "капусте",
		ACCUSATIVE = "капусту",
		INSTRUMENTAL = "капустой",
		PREPOSITIONAL = "капусте",
	)

// Sugarcane
/obj/item/seeds/sugarcane
	name = "pack of sugarcane seeds"
	packet_contents = "семян сахарного тростника"
	desc = "Из этих семян вырастает сахарный тростник."
	icon_state = "seed-sugarcane"
	species = "sugarcane"
	plantname = "Sugarcane"
	plant_name_ru = "сахарный тростник"
	product = /obj/item/reagent_containers/food/snacks/grown/sugarcane
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	lifespan = 60
	endurance = 50
	maturation = 3
	yield = 4
	growthstages = 3
	reagents_add = list(/datum/reagent/consumable/sugar = 0.25)
	mutatelist = list(/obj/item/seeds/bamboo)

/obj/item/reagent_containers/food/snacks/grown/sugarcane
	seed = /obj/item/seeds/sugarcane
	name = "sugarcane"
	gender = MALE
	desc = "Приторно-сладкий стебель."
	icon_state = "sugarcane"
	filling_color = "#FFD700"
	bitesize_mod = 2
	tastes = list("sugarcane" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/rum

/obj/item/reagent_containers/food/snacks/grown/sugarcane/get_ru_names()
	return alist(
		NOMINATIVE = "сахарный тростник",
		GENITIVE = "сахарного тростника",
		DATIVE = "сахарному тростнику",
		ACCUSATIVE = "сахарный тростник",
		INSTRUMENTAL = "сахарным тростником",
		PREPOSITIONAL = "сахарном тростнике",
	)

// Gatfruit
/obj/item/seeds/gatfruit
	name = "pack of gatfruit seeds"
	packet_contents = "семян револьверного дерева"
	desc = "Из этих семян вырастает револьвер."
	icon_state = "seed-gatfruit"
	species = "gatfruit"
	plantname = "Gatfruit Tree"
	plant_name_ru = "револьверное дерево"
	product = /obj/item/reagent_containers/food/snacks/grown/shell/gatfruit
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	lifespan = 20
	endurance = 20
	maturation = 40
	production = 10
	yield = 2
	potency = 60
	growthstages = 2
	rarity = 60 // Obtainable only with xenobio+superluck.
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	reagents_add = list(/datum/reagent/sulfur = 0.1, /datum/reagent/carbon = 0.1, /datum/reagent/nitrogen = 0.07, /datum/reagent/potassium = 0.05)

/obj/item/reagent_containers/food/snacks/grown/shell/gatfruit
	seed = /obj/item/seeds/gatfruit
	name = "gatfruit"
	gender = MALE
	desc = "Пахнет гарью."
	icon_state = "gatfruit"
	origin_tech = "combat=6"
	trash = /obj/item/gun/projectile/revolver/peashooter
	tastes = list("2nd amendment" = 1, "freedom" = 1)
	bitesize_mod = 2
	wine_power = 0.9 //It burns going down, too.

/obj/item/reagent_containers/food/snacks/grown/shell/gatfruit/get_ru_names()
	return alist(
		NOMINATIVE = "револьверный плод",
		GENITIVE = "револьверного плода",
		DATIVE = "револьверному плоду",
		ACCUSATIVE = "револьверный плод",
		INSTRUMENTAL = "револьверным плодом",
		PREPOSITIONAL = "револьверном плоде",
	)

/obj/item/seeds/gatfruit/meme
	product = /obj/item/reagent_containers/food/snacks/grown/shell/gatfruit/meme

/obj/item/reagent_containers/food/snacks/grown/shell/gatfruit/meme
	trash = /obj/item/gun/projectile/revolver/peashooter/meme

/obj/item/reagent_containers/food/snacks/grown/shell/gatfruit/generate_trash(atom/location)
	//if you set this to anything but the revolver i will find you... and... downvote your pr...
	var/obj/item/gun/projectile/revolver/peashooter/gun = new trash(location || drop_location())
	var/potency_percentage = CLAMP01(seed.potency / 100)
	var/amount_to_trans = reagents.total_volume / gun.magazine.max_ammo
	for(var/obj/item/ammo_casing/pea/casing as anything in gun.magazine.stored_ammo)
		casing.damage = floor(max(5, LERP(5, casing.max_damage, potency_percentage)))
		if(reagents.total_volume)
			reagents.trans_to(casing, amount_to_trans)
	return gun

//Cherry Bombs
/obj/item/seeds/cherry/bomb
	name = "pack of cherry bomb pits"
	packet_contents = "косточек взрывной вишни"
	desc = "Один их вид навевает тревогу и раздражение."
	icon_state = "seed-cherry_bomb"
	species = "cherry_bomb"
	plantname = "Cherry Bomb Tree"
	plant_name_ru = "взрывная вишня"
	product = /obj/item/reagent_containers/food/snacks/grown/cherry_bomb
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.1, /datum/reagent/consumable/sugar = 0.1, /datum/reagent/blackpowder = 0.7)
	rarity = 60 //See above

/obj/item/reagent_containers/food/snacks/grown/cherry_bomb
	name = "cherry bombs"
	gender = PLURAL
	desc = "Если прислушаться, можно различить шипение крошечного фитиля."
	icon_state = "cherry_bomb"
	filling_color = rgb(20, 20, 20)
	seed = /obj/item/seeds/cherry/bomb
	bitesize_mod = 2
	tastes = list("cherry" = 1, "explosion" = 1)
	volume = 125 //Gives enough room for the black powder at max potency
	max_integrity = 40
	wine_power = 0.8

/obj/item/reagent_containers/food/snacks/grown/cherry_bomb/get_ru_names()
	return alist(
		NOMINATIVE = "взрывные вишни",
		GENITIVE = "взрывных вишен",
		DATIVE = "взрывным вишням",
		ACCUSATIVE = "взрывные вишни",
		INSTRUMENTAL = "взрывными вишнями",
		PREPOSITIONAL = "взрывных вишнях",
	)

/obj/item/reagent_containers/food/snacks/grown/cherry_bomb/attack_self(mob/living/user)
	user.visible_message(span_warning("[user] отрыва[PLUR_ET_YUT(user)] плодоножку у [declent_ru(GENITIVE)]!"), span_userdanger("Вы отрываете плодоножку у [declent_ru(GENITIVE)]. Раздаётся громкое шипение!"))
	message_admins("[ADMIN_LOOKUPFLW(user)] primed a cherry bomb for detonation at [ADMIN_COORDJMP(user)]")
	add_attack_logs(user, src, "primed cherry bomb")
	prime()
	if(iscarbon(user))
		var/mob/living/carbon/C = user
		C.throw_mode_on()

/obj/item/reagent_containers/food/snacks/grown/cherry_bomb/deconstruct(disassembled = TRUE)
	if(!disassembled)
		prime()
	if(!QDELETED(src))
		qdel(src)

/obj/item/reagent_containers/food/snacks/grown/cherry_bomb/ex_act(severity, target)
	qdel(src) //Ensuring that it's deleted by its own explosion. Also prevents mass chain reaction with piles of cherry bombs

/obj/item/reagent_containers/food/snacks/grown/cherry_bomb/proc/prime()
	icon_state = "cherry_bomb_lit"
	playsound(src, 'sound/goonstation/misc/fuse.ogg', seed.potency, FALSE)
	reagents.set_reagent_temp(1000) //Sets off the black powder
