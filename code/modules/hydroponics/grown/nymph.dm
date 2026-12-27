/obj/item/seeds/nymph
	name = "pack of diona nymph seeds"
	packet_contents = "семян нимфы дионы"
	desc = "Из этих семян вырастают нимфы дионы."
	icon_state = "seed-replicapod"
	species = "replicapod"
	plantname = "Nymph Pod"
	plant_name_ru = "стручок нимфы"
	product = /obj/item/reagent_containers/food/snacks/grown/nymph_pod
	lifespan = 50
	endurance = 8
	maturation = 10
	production = 1
	yield = 1
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/nymph_pod
	seed = /obj/item/seeds/nymph
	name = "nymph pod"
	gender = MALE
	desc = "Внутри шевелится взрослая нимфа. Раскройте стручок, чтобы выпустить её."
	icon_state = "mushy"
	bitesize_mod = 2

/obj/item/reagent_containers/food/snacks/grown/nymph_pod/get_ru_names()
	return alist(
		NOMINATIVE = "стручок нимфы",
		GENITIVE = "стручка нимфы",
		DATIVE = "стручку нимфы",
		ACCUSATIVE = "стручок нимфы",
		INSTRUMENTAL = "стручком нимфы",
		PREPOSITIONAL = "стручке нимфы",
	)

/obj/item/reagent_containers/food/snacks/grown/nymph_pod/attack_self(mob/user)
	new /mob/living/simple_animal/diona(get_turf(user))
	to_chat(user, span_notice("Вы раскрыли [declent_ru(ACCUSATIVE)] и выпустили нимфу."))
	user.temporarily_remove_item_from_inventory(src)
	qdel(src)
