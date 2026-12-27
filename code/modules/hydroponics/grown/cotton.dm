/obj/item/seeds/cotton
	name = "pack of cotton seeds"
	packet_contents = "семян хлопчатника"
	desc = "Из этих семян вырастает хлопчатник. Если понадобятся бесплатные рабочие руки, вспомните об ассистентах."
	icon_state = "seed-cotton"
	species = "cotton"
	plantname = "Cotton"
	plant_name_ru = "хлопчатник"
	icon_harvest = "cotton-harvest"
	product = /obj/item/grown/cotton
	lifespan = 35
	endurance = 25
	maturation = 15
	production = 1
	yield = 2
	potency = 50
	growthstages = 3
	icon_dead = "cotton-dead"
	mutatelist = list(/obj/item/seeds/cotton/durathread)

/obj/item/grown/cotton
	seed = /obj/item/seeds/cotton
	name = "cotton bundle"
	gender = MALE
	desc = "Пушистый комок хлопковых волокон."
	icon_state = "cotton"
	w_class = WEIGHT_CLASS_TINY
	throw_range = 3
	attack_verb = list("тыкнул")
	var/cotton_type = /obj/item/stack/sheet/cotton
	var/cotton_name = "хлопок-сырец"

/obj/item/grown/cotton/get_ru_names()
	return alist(
		NOMINATIVE = "пучок хлопка",
		GENITIVE = "пучка хлопка",
		DATIVE = "пучку хлопка",
		ACCUSATIVE = "пучок хлопка",
		INSTRUMENTAL = "пучком хлопка",
		PREPOSITIONAL = "пучке хлопка",
	)

/obj/item/grown/cotton/attack_self(mob/user)
	user.show_message(span_notice("Вы вытягиваете из [declent_ru(GENITIVE)] волокна. Получено: [cotton_name]."), 1)
	var/seed_modifier = 0
	if(seed)
		seed_modifier = round(seed.potency / 25)
	new cotton_type(user.loc, 1 + seed_modifier)
	var/new_amount = 0
	for(var/obj/item/stack/sheet/G in user.loc)
		if(!istype(G, cotton_type))
			continue
		if(G.amount >= G.max_amount)
			continue
		new_amount += G.amount
	if(new_amount > 1)
		to_chat(user, span_notice("Вы добавляете волокна в стопку. Материал: [cotton_name]. Всего: [new_amount]."))
	qdel(src)

//reinforced mutated variant
/obj/item/seeds/cotton/durathread
	name = "pack of durathread seeds"
	packet_contents = "семян дюраткани"
	desc = "Растение даёт на редкость крепкую нить. При правильном плетении ткань из неё соперничает с пласталью."
	icon_state = "seed-durathread"
	species = "durathread"
	plantname = "Durathread"
	plant_name_ru = "дюраткань"
	icon_harvest = "durathread-harvest"
	product = /obj/item/grown/cotton/durathread
	lifespan = 80
	endurance = 50
	mutatelist = list()

/obj/item/grown/cotton/durathread
	seed = /obj/item/seeds/cotton/durathread
	name = "durathread bundle"
	desc = "Попробуйте распутать эти крепкие волокна!"
	icon_state = "durathread"
	force = 5
	throwforce = 5
	w_class = WEIGHT_CLASS_NORMAL
	attack_verb = list("ударил", "огрел")
	cotton_type = /obj/item/stack/sheet/cotton/durathread
	cotton_name = "необработанные волокна дюраткани"

/obj/item/grown/cotton/durathread/get_ru_names()
	return alist(
		NOMINATIVE = "пучок волокон дюраткани",
		GENITIVE = "пучка волокон дюраткани",
		DATIVE = "пучку волокон дюраткани",
		ACCUSATIVE = "пучок волокон дюраткани",
		INSTRUMENTAL = "пучком волокон дюраткани",
		PREPOSITIONAL = "пучке волокон дюраткани",
	)
