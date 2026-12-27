// Banana
/obj/item/seeds/banana
	name = "pack of banana seeds"
	packet_contents = "семян банана"
	desc = "Из этих семян вырастает банановое дерево. Держите урожай подальше от клоуна."
	icon_state = "seed-banana"
	species = "banana"
	plantname = "Banana Tree"
	plant_name_ru = "банановое дерево"
	product = /obj/item/reagent_containers/food/snacks/grown/banana
	lifespan = 50
	endurance = 30
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_dead = "banana-dead"
	genes = list(/datum/plant_gene/trait/slip, /datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/banana/mime, /obj/item/seeds/banana/bluespace)
	reagents_add = list(/datum/reagent/consumable/drink/banana = 0.1, /datum/reagent/potassium = 0.1, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.02)

/obj/item/reagent_containers/food/snacks/grown/banana
	seed = /obj/item/seeds/banana
	name = "banana"
	gender = MALE
	desc = "Лучший реквизит для клоуна."
	icon_state = "banana"
	trash = /obj/item/grown/bananapeel
	filling_color = "#FFFF00"
	bitesize = 5
	distill_reagent = /datum/reagent/consumable/drink/bananahonk
	tastes = list("banana" = 1)

/obj/item/reagent_containers/food/snacks/grown/banana/get_ru_names()
	return alist(
		NOMINATIVE = "банан",
		GENITIVE = "банана",
		DATIVE = "банану",
		ACCUSATIVE = "банан",
		INSTRUMENTAL = "бананом",
		PREPOSITIONAL = "банане",
	)

/obj/item/reagent_containers/food/snacks/grown/banana/throw_impact(mob/living/simple_animal/hostile/gorilla/hit_gorilla, datum/thrownthing/throwingdatum)
	if(istype(hit_gorilla))
		if(!hit_gorilla.can_befriend || hit_gorilla.is_on_cooldown())
			return ..()
		var/mob/thrower = locateUID(thrownby)
		hit_gorilla.start_action_cooldown()
		if(hit_gorilla.master && hit_gorilla.master != thrower)
			if(hit_gorilla.master in view(hit_gorilla))
				hit_gorilla.face_atom(hit_gorilla.master)
				hit_gorilla.custom_emote(EMOTE_VISIBLE, "кос%(ит,ят)%ся на банан, а затем моляще смотр%(ит,ят)% на [hit_gorilla.master].", intentional = TRUE)
			else
				hit_gorilla.custom_emote(EMOTE_VISIBLE, "броса%(ет,ют)% беглый взгляд на банан, а затем оглядыва%(ет,ют)%ся в поисках [hit_gorilla.master].", intentional = TRUE)
			return ..()
		hit_gorilla.eat_banana(src, thrower, throw_impact = TRUE)
	else
		return ..()

/obj/item/reagent_containers/food/snacks/grown/banana/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] направля[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на себя! Похоже на попытку самоубийства."))
	playsound(loc, 'sound/items/bikehorn.ogg', 50, TRUE, -1)
	sleep(25)
	if(!user)
		return OXYLOSS
	user.say("BANG!")
	sleep(25)
	if(!user)
		return OXYLOSS
	user.visible_message("<b>[user]</b> задыха[PLUR_ET_YUT(user)]ся от смеха!")
	return OXYLOSS

/obj/item/grown/bananapeel
	seed = /obj/item/seeds/banana
	name = "banana peel"
	desc = "A peel from a banana."
	icon_state = "banana_peel"
	item_state = "banana_peel"
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3

/obj/item/grown/bananapeel/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] намеренно поскальзыва[PLUR_ET_YUT(user)]ся на [declent_ru(PREPOSITIONAL)]! Похоже на попытку самоубийства."))
	playsound(loc, 'sound/misc/slip.ogg', 50, TRUE, -1)
	return BRUTELOSS

// Mimana - invisible sprites are totally a feature!
/obj/item/seeds/banana/mime
	name = "pack of mimana seeds"
	packet_contents = "семян мимана"
	desc = "Из этих семян вырастает мимановое дерево. Держите урожай подальше от мима."
	icon_state = "seed-mimana"
	species = "mimana"
	plantname = "Mimana Tree"
	plant_name_ru = "мимановое дерево"
	product = /obj/item/reagent_containers/food/snacks/grown/banana/mime
	growthstages = 4
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/drink/nothing = 0.1, /datum/reagent/capulettium_plus = 0.1, /datum/reagent/consumable/nutriment = 0.02)
	rarity = 15

/obj/item/reagent_containers/food/snacks/grown/banana/mime
	seed = /obj/item/seeds/banana/mime
	name = "mimana"
	desc = "Лучший реквизит для мима."
	icon_state = "mimana"
	trash = /obj/item/grown/bananapeel/mimanapeel
	filling_color = "#FFFFEE"
	distill_reagent = /datum/reagent/consumable/drink/silencer

/obj/item/reagent_containers/food/snacks/grown/banana/mime/get_ru_names()
	return alist(
		NOMINATIVE = "миман",
		GENITIVE = "мимана",
		DATIVE = "миману",
		ACCUSATIVE = "миман",
		INSTRUMENTAL = "миманом",
		PREPOSITIONAL = "мимане",
	)

/obj/item/grown/bananapeel/mimanapeel
	seed = /obj/item/seeds/banana/mime
	name = "mimana peel"
	desc = "A mimana peel."
	icon_state = "mimana_peel"

// Bluespace Banana
/obj/item/seeds/banana/bluespace
	name = "pack of bluespace banana seeds"
	packet_contents = "семян блюспейс-банана"
	desc = "Из этих семян вырастает блюспейс-банановое дерево. Держите урожай подальше от блюспейс-клоуна."
	icon_state = "seed-banana-blue"
	species = "bluespacebanana"
	icon_grow = "banana-grow"
	plantname = "Bluespace Banana Tree"
	plant_name_ru = "блюспейс-банановое дерево"
	product = /obj/item/reagent_containers/food/snacks/grown/banana/bluespace
	mutatelist = list()
	genes = list(/datum/plant_gene/trait/slip, /datum/plant_gene/trait/teleport, /datum/plant_gene/trait/repeated_harvest)
	reagents_add = list(/datum/reagent/consumable/ethanol/singulo = 0.2, /datum/reagent/consumable/drink/banana = 0.1, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.02)
	rarity = 30

/obj/item/reagent_containers/food/snacks/grown/banana/bluespace
	seed = /obj/item/seeds/banana/bluespace
	name = "bluespace banana"
	icon_state = "banana_blue"
	trash = /obj/item/grown/bananapeel/bluespace
	filling_color = "#0000FF"
	origin_tech = "biotech=3;bluespace=5"
	wine_power = 0.6
	wine_flavor = "slippery hypercubes"

/obj/item/reagent_containers/food/snacks/grown/banana/bluespace/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс-банан",
		GENITIVE = "блюспейс-банана",
		DATIVE = "блюспейс-банану",
		ACCUSATIVE = "блюспейс-банан",
		INSTRUMENTAL = "блюспейс-бананом",
		PREPOSITIONAL = "блюспейс-банане",
	)

/obj/item/grown/bananapeel/bluespace
	seed = /obj/item/seeds/banana/bluespace
	name = "bluespace banana peel"
	desc = "A peel from a bluespace banana."
	icon_state = "banana_peel_blue"

// Other
/obj/item/grown/bananapeel/specialpeel     //used by /obj/item/clothing/shoes/clown_shoes/banana_shoes
	name = "synthesized banana peel"
	desc = "A synthetic banana peel."

/obj/item/grown/bananapeel/specialpeel/Initialize(mapload)
	. = ..()
	// The reason this AddComponent is here and not in ComponentInitialize() is because if it's put there, it will be ran before the parent New proc for /grown types.
	// And then be overriden by the generic component placed onto it by the `/datum/plant_gene/trait/slip`
	AddComponent(/datum/component/slippery, 4 SECONDS, 0, NONE, CALLBACK(src, PROC_REF(after_slip)))

/obj/item/grown/bananapeel/specialpeel/proc/after_slip()
	qdel(src)
