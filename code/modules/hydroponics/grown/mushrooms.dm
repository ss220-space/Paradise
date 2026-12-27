/obj/item/reagent_containers/food/snacks/grown/mushroom
	name = "mushroom"
	gender = MALE
	bitesize_mod = 2
	wine_power = 0.4

/obj/item/reagent_containers/food/snacks/grown/mushroom/get_ru_names()
	return alist(
		NOMINATIVE = "гриб",
		GENITIVE = "гриба",
		DATIVE = "грибу",
		ACCUSATIVE = "гриб",
		INSTRUMENTAL = "грибом",
		PREPOSITIONAL = "грибе",
	)

// Reishi
/obj/item/seeds/reishi
	name = "pack of reishi mycelium"
	packet_contents = "мицелия рейши"
	desc = "Из этого мицелия вырастает нечто целебное и успокаивающее."
	icon_state = "mycelium-reishi"
	species = "reishi"
	plantname = "Reishi"
	plant_name_ru = "рейши"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/reishi
	lifespan = 35
	endurance = 35
	maturation = 10
	production = 5
	yield = 4
	potency = 15
	growthstages = 4
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	growing_icon = 'icons/obj/hydroponics/growing_mushrooms.dmi'
	reagents_add = list(/datum/reagent/medicine/morphine = 0.35, /datum/reagent/medicine/charcoal = 0.35, /datum/reagent/consumable/nutriment = 0)

/obj/item/reagent_containers/food/snacks/grown/mushroom/reishi
	seed = /obj/item/seeds/reishi
	name = "reishi"
	desc = "<i>Ganoderma lucidum</i>. Этот гриб ценят за целебные и успокаивающие свойства."
	icon_state = "reishi"
	tastes = list("reishi" = 1)
	filling_color = "#FF4500"

/obj/item/reagent_containers/food/snacks/grown/mushroom/reishi/get_ru_names()
	return alist(
		NOMINATIVE = "гриб рейши",
		GENITIVE = "гриба рейши",
		DATIVE = "грибу рейши",
		ACCUSATIVE = "гриб рейши",
		INSTRUMENTAL = "грибом рейши",
		PREPOSITIONAL = "грибе рейши",
	)

// Fly Amanita
/obj/item/seeds/amanita
	name = "pack of fly amanita mycelium"
	packet_contents = "мицелия красного мухомора"
	desc = "Из этого мицелия вырастает нечто ужасное."
	icon_state = "mycelium-amanita"
	species = "amanita"
	plantname = "Fly Amanitas"
	plant_name_ru = "красный мухомор"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/amanita
	lifespan = 50
	endurance = 35
	maturation = 10
	production = 5
	yield = 4
	growthstages = 3
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	growing_icon = 'icons/obj/hydroponics/growing_mushrooms.dmi'
	mutatelist = list(/obj/item/seeds/angel)
	reagents_add = list(/datum/reagent/psilocybin = 0.04, /datum/reagent/amanitin = 0.35, /datum/reagent/consumable/nutriment = 0, /datum/reagent/growthserum = 0.1)

/obj/item/reagent_containers/food/snacks/grown/mushroom/amanita
	seed = /obj/item/seeds/amanita
	name = "fly amanita"
	desc = "<i>Amanita muscaria</i>. Собирайте только те грибы, которые хорошо знаете."
	icon_state = "amanita"
	tastes = list("amanita" = 1)
	filling_color = "#FF0000"
	log_eating = TRUE

/obj/item/reagent_containers/food/snacks/grown/mushroom/amanita/get_ru_names()
	return alist(
		NOMINATIVE = "красный мухомор",
		GENITIVE = "красного мухомора",
		DATIVE = "красному мухомору",
		ACCUSATIVE = "красный мухомор",
		INSTRUMENTAL = "красным мухомором",
		PREPOSITIONAL = "красном мухоморе",
	)

// Destroying Angel
/obj/item/seeds/angel
	name = "pack of destroying angel mycelium"
	packet_contents = "мицелия белой поганки"
	desc = "Из этого мицелия вырастает нечто губительное."
	icon_state = "mycelium-angel"
	species = "angel"
	plantname = "Destroying Angels"
	plant_name_ru = "белая поганка"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/angel
	lifespan = 50
	endurance = 35
	maturation = 12
	production = 5
	yield = 2
	potency = 35
	growthstages = 3
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	growing_icon = 'icons/obj/hydroponics/growing_mushrooms.dmi'
	reagents_add = list(/datum/reagent/psilocybin = 0.04, /datum/reagent/consumable/nutriment = 0, /datum/reagent/amanitin = 0.3)
	rarity = 30
	origin_tech = "biotech=5"

/obj/item/reagent_containers/food/snacks/grown/mushroom/angel
	seed = /obj/item/seeds/angel
	name = "destroying angel"
	gender = FEMALE
	desc = "<i>Amanita virosa</i>. Смертельно ядовитый гриб."
	icon_state = "angel"
	filling_color = "#C0C0C0"
	tastes = list("destroying angel" = 1)
	wine_power = 0.6
	log_eating = TRUE

/obj/item/reagent_containers/food/snacks/grown/mushroom/angel/get_ru_names()
	return alist(
		NOMINATIVE = "белая поганка",
		GENITIVE = "белой поганки",
		DATIVE = "белой поганке",
		ACCUSATIVE = "белую поганку",
		INSTRUMENTAL = "белой поганкой",
		PREPOSITIONAL = "белой поганке",
	)

// Liberty Cap
/obj/item/seeds/liberty
	name = "pack of liberty-cap mycelium"
	packet_contents = "мицелия колпака свободы"
	desc = "Из этого мицелия вырастают грибы с характерными остроконечными шляпками."
	icon_state = "mycelium-liberty"
	species = "liberty"
	plantname = "Liberty-Caps"
	plant_name_ru = "колпак свободы"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/libertycap
	maturation = 7
	production = 1
	yield = 5
	potency = 15
	growthstages = 3
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	growing_icon = 'icons/obj/hydroponics/growing_mushrooms.dmi'
	reagents_add = list(/datum/reagent/psilocybin = 0.25, /datum/reagent/consumable/nutriment = 0.02)

/obj/item/reagent_containers/food/snacks/grown/mushroom/libertycap
	seed = /obj/item/seeds/liberty
	name = "liberty-cap"
	desc = "<i>Psilocybe semilanceata</i>. Освободите разум!"
	icon_state = "libertycap"
	filling_color = "#DAA520"
	wine_power = 0.8
	tastes = list("liberty-cap" = 1)
	wine_flavor = "freedom"

/obj/item/reagent_containers/food/snacks/grown/mushroom/libertycap/get_ru_names()
	return alist(
		NOMINATIVE = "колпак свободы",
		GENITIVE = "колпака свободы",
		DATIVE = "колпаку свободы",
		ACCUSATIVE = "колпак свободы",
		INSTRUMENTAL = "колпаком свободы",
		PREPOSITIONAL = "колпаке свободы",
	)

// Plump Helmet
/obj/item/seeds/plump
	name = "pack of plump-helmet mycelium"
	packet_contents = "мицелия толстошлемника"
	desc = "Из этого мицелия вырастают шлемы... Наверное."
	icon_state = "mycelium-plump"
	species = "plump"
	plantname = "Plump-Helmet Mushrooms"
	plant_name_ru = "толстошлемник"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/plumphelmet
	maturation = 8
	production = 1
	yield = 4
	potency = 15
	growthstages = 3
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	growing_icon = 'icons/obj/hydroponics/growing_mushrooms.dmi'
	mutatelist = list(/obj/item/seeds/plump/walkingmushroom)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment = 0.1)

/obj/item/reagent_containers/food/snacks/grown/mushroom/plumphelmet
	seed = /obj/item/seeds/plump
	name = "plump-helmet"
	desc = "<i>Plumus Hellmus</i>. Пухлый, мягкий и такой манящий..."
	icon_state = "plumphelmet"
	filling_color = "#9370DB"
	tastes = list("plump helmet" = 1, "dwarven hardiness" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/manly_dorf

/obj/item/reagent_containers/food/snacks/grown/mushroom/plumphelmet/get_ru_names()
	return alist(
		NOMINATIVE = "толстошлемник",
		GENITIVE = "толстошлемника",
		DATIVE = "толстошлемнику",
		ACCUSATIVE = "толстошлемник",
		INSTRUMENTAL = "толстошлемником",
		PREPOSITIONAL = "толстошлемнике",
	)

// Walking Mushroom
/obj/item/seeds/plump/walkingmushroom
	name = "pack of walking mushroom mycelium"
	packet_contents = "мицелия ходячего гриба"
	desc = "Из этого мицелия вырастет нечто огромное!"
	icon_state = "mycelium-walkingmushroom"
	species = "walkingmushroom"
	plantname = "Walking Mushrooms"
	plant_name_ru = "ходячий гриб"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/walkingmushroom
	lifespan = 30
	endurance = 30
	maturation = 5
	yield = 1
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.05, /datum/reagent/consumable/nutriment = 0.15)
	rarity = 30

/obj/item/reagent_containers/food/snacks/grown/mushroom/walkingmushroom
	seed = /obj/item/seeds/plump/walkingmushroom
	name = "walking mushroom"
	desc = "<i>Plumus Locomotus</i>. Любое великое путешествие начинается с первого шага."
	icon_state = "walkingmushroom"
	filling_color = "#9370DB"
	origin_tech = "biotech=4;programming=5"
	tastes = list("walking mushroom" = 1, "motion" = 1)
	can_distill = FALSE

/obj/item/reagent_containers/food/snacks/grown/mushroom/walkingmushroom/get_ru_names()
	return alist(
		NOMINATIVE = "ходячий гриб",
		GENITIVE = "ходячего гриба",
		DATIVE = "ходячему грибу",
		ACCUSATIVE = "ходячий гриб",
		INSTRUMENTAL = "ходячим грибом",
		PREPOSITIONAL = "ходячем грибе",
	)

/obj/item/reagent_containers/food/snacks/grown/mushroom/walkingmushroom/attack_self(mob/user)
	if(isspaceturf(user.loc))
		return
	var/mob/living/simple_animal/hostile/mushroom/M = new /mob/living/simple_animal/hostile/mushroom(user.loc)
	M.maxHealth += round(seed.endurance / 4)
	M.melee_damage_lower += round(seed.potency / 20)
	M.melee_damage_upper += round(seed.potency / 20)
	M.move_to_delay -= round(seed.production / 50)
	M.health = M.maxHealth
	qdel(src)
	to_chat(user, span_notice("Вы посадили ходячий гриб."))

// Chanterelle
/obj/item/seeds/chanter
	name = "pack of chanterelle mycelium"
	packet_contents = "мицелия лисички"
	desc = "Из этого мицелия вырастают лисички."
	icon_state = "mycelium-chanter"
	species = "chanter"
	plantname = "Chanterelle Mushrooms"
	plant_name_ru = "лисичка"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/chanterelle
	lifespan = 35
	endurance = 20
	maturation = 7
	production = 1
	yield = 5
	potency = 15
	growthstages = 3
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	growing_icon = 'icons/obj/hydroponics/growing_mushrooms.dmi'
	reagents_add = list(/datum/reagent/consumable/nutriment = 0.1)

/obj/item/reagent_containers/food/snacks/grown/mushroom/chanterelle
	seed = /obj/item/seeds/chanter
	name = "chanterelle cluster"
	gender = FEMALE
	desc = "<i>Cantharellus cibarius</i>. Маленькие жёлтые грибы выглядят очень аппетитно."
	icon_state = "chanterelle"
	tastes = list("chanterelle" = 1)
	filling_color = "#FFA500"

/obj/item/reagent_containers/food/snacks/grown/mushroom/chanterelle/get_ru_names()
	return alist(
		NOMINATIVE = "горсть лисичек",
		GENITIVE = "горсти лисичек",
		DATIVE = "горсти лисичек",
		ACCUSATIVE = "горсть лисичек",
		INSTRUMENTAL = "горстью лисичек",
		PREPOSITIONAL = "горсти лисичек",
	)

// Glowshroom
/obj/item/seeds/glowshroom
	name = "pack of glowshroom mycelium"
	packet_contents = "мицелия светогриба"
	desc = "Этот мицелий сияет, даже не успев стать грибом!"
	icon_state = "mycelium-glowshroom"
	species = "glowshroom"
	plantname = "Glowshrooms"
	plant_name_ru = "светогриб"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom
	lifespan = 100 //ten times that is the delay
	endurance = 30
	maturation = 15
	production = 1
	potency = 30 //-> brightness
	growthstages = 4
	rarity = 20
	genes = list(/datum/plant_gene/trait/glow, /datum/plant_gene/trait/plant_type/fungal_metabolism)
	growing_icon = 'icons/obj/hydroponics/growing_mushrooms.dmi'
	mutatelist = list(/obj/item/seeds/glowshroom/glowcap, /obj/item/seeds/glowshroom/shadowshroom)
	reagents_add = list(/datum/reagent/radium = 0.1, /datum/reagent/phosphorus = 0.1, /datum/reagent/consumable/nutriment = 0.04)

/obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom
	seed = /obj/item/seeds/glowshroom
	name = "glowshroom cluster"
	gender = FEMALE
	desc = "<i>Mycena Bregprox</i>. Эти грибы светятся в темноте."
	icon_state = "glowshroom"
	filling_color = "#00FA9A"
	var/effect_path = /obj/structure/glowshroom
	origin_tech = "biotech=4;plasmatech=6"
	light_color = "#006622"
	tastes = list("warmth" = 1, "light" = 1, "glowshroom" = 1)
	wine_power = 0.5

/obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom/get_ru_names()
	return alist(
		NOMINATIVE = "гроздь светогрибов",
		GENITIVE = "грозди светогрибов",
		DATIVE = "грозди светогрибов",
		ACCUSATIVE = "гроздь светогрибов",
		INSTRUMENTAL = "гроздью светогрибов",
		PREPOSITIONAL = "грозди светогрибов",
	)

/obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom/attack_self(mob/user)
	if(isspaceturf(user.loc))
		return FALSE
	if(!isturf(user.loc))
		to_chat(user, span_warning("Для посадки [declent_ru(GENITIVE)] нужно больше места."))
		return FALSE
	var/count = 0
	var/maxcount = 1
	for(var/tempdir in GLOB.cardinal)
		var/turf/simulated/wall = get_step(user.loc, tempdir)
		if(istype(wall))
			maxcount++
	for(var/obj/structure/glowshroom/G in user.loc)
		count++
	if(count >= maxcount)
		to_chat(user, span_warning("Здесь и так слишком много грибов."))
		return FALSE
	new effect_path(user.loc, seed)
	investigate_log("was planted by [key_name_log(user)] at [COORD(user)]", INVESTIGATE_BOTANY)
	to_chat(user, span_notice("Вы посадили [declent_ru(ACCUSATIVE)]."))
	qdel(src)
	return TRUE

// Glowcap
/obj/item/seeds/glowshroom/glowcap
	name = "pack of glowcap mycelium"
	packet_contents = "мицелия энергошляпника"
	desc = "Этот мицелий так и искрит энергией!"
	icon_state = "mycelium-glowcap"
	species = "glowcap"
	icon_harvest = "glowcap-harvest"
	plantname = "Glowcaps"
	plant_name_ru = "энергошляпник"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom/glowcap
	genes = list(/datum/plant_gene/trait/glow/red, /datum/plant_gene/trait/cell_charge, /datum/plant_gene/trait/plant_type/fungal_metabolism)
	mutatelist = list()
	reagents_add = list(/datum/reagent/teslium = 0.1, /datum/reagent/consumable/nutriment = 0.04)
	rarity = 30

/obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom/glowcap
	seed = /obj/item/seeds/glowshroom/glowcap
	name = "glowcap cluster"
	desc = "<i>Mycena Ruthenia</i>. Грибы светятся в темноте и тёплые на ощупь, но дело вовсе не в биолюминесценции."
	icon_state = "glowcap"
	effect_path = /obj/structure/glowshroom/glowcap
	origin_tech = "biotech=4;powerstorage=6;plasmatech=4"
	light_color = "#8E0300"
	tastes = list("warmth" = 1, "light" = 1, "glowscap" = 1)
	wine_power = 0.6
	wine_flavor = "warmth"

/obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom/glowcap/get_ru_names()
	return alist(
		NOMINATIVE = "гроздь энергошляпников",
		GENITIVE = "грозди энергошляпников",
		DATIVE = "грозди энергошляпников",
		ACCUSATIVE = "гроздь энергошляпников",
		INSTRUMENTAL = "гроздью энергошляпников",
		PREPOSITIONAL = "грозди энергошляпников",
	)

// Fungus/Mold
/obj/item/seeds/fungus
	name = "pack of fungus spores"
	packet_contents = "грибных спор"
	desc = "Из этих спор вырастает грибок."
	icon_state = "mycelium-tower"
	species = "mold"
	plantname = "Fungus"
	plant_name_ru = "грибок"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/fungus
	yield = 4
	icon_grow = "mold-grow"
	icon_dead = "mold-dead"
	icon_harvest = "mold-harvest"
	growthstages = 3
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	reagents_add = list(/datum/reagent/fungus = 0.35)

/obj/item/reagent_containers/food/snacks/grown/mushroom/fungus
	seed = /obj/item/seeds/fungus
	name = "fungus"
	desc = "Подходит для получения антибактериальных веществ."
	icon_state = "angel"
	tastes = list("fungus" = 1)
	color = "#4f4331"

/obj/item/reagent_containers/food/snacks/grown/mushroom/fungus/get_ru_names()
	return alist(
		NOMINATIVE = "грибок",
		GENITIVE = "грибка",
		DATIVE = "грибку",
		ACCUSATIVE = "грибок",
		INSTRUMENTAL = "грибком",
		PREPOSITIONAL = "грибке",
	)

//Shadowshroom
/obj/item/seeds/glowshroom/shadowshroom
	name = "pack of shadowshroom mycelium"
	packet_contents = "мицелия тенегриба"
	desc = "Из этого мицелия вырастает нечто сумрачное."
	icon_state = "mycelium-shadowshroom"
	species = "shadowshroom"
	icon_grow = "shadowshroom-grow"
	icon_dead = "shadowshroom-dead"
	plantname = "Shadowshrooms"
	plant_name_ru = "тенегриб"
	product = /obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom/shadowshroom
	genes = list(/datum/plant_gene/trait/glow/shadow, /datum/plant_gene/trait/plant_type/fungal_metabolism)
	mutatelist = list()
	reagents_add = list(/datum/reagent/radium = 0.2, /datum/reagent/consumable/nutriment = 0.04)
	rarity = 30

/obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom/shadowshroom
	seed = /obj/item/seeds/glowshroom/shadowshroom
	name = "shadowshroom cluster"
	desc = "<i>Mycena Umbra</i>. Вместо света эти грибы излучают тень."
	icon_state = "shadowshroom"
	effect_path = /obj/structure/glowshroom/shadowshroom
	origin_tech = "biotech=4;plasmatech=4;magnets=4"
	tastes = list("strange coldness" = 1, "shadowshroom" = 1)
	wine_power = 0.6
	wine_flavor = "strange coldness"

/obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom/shadowshroom/get_ru_names()
	return alist(
		NOMINATIVE = "гроздь тенегрибов",
		GENITIVE = "грозди тенегрибов",
		DATIVE = "грозди тенегрибов",
		ACCUSATIVE = "гроздь тенегрибов",
		INSTRUMENTAL = "гроздью тенегрибов",
		PREPOSITIONAL = "грозди тенегрибов",
	)
