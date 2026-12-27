// Tomato
/obj/item/seeds/tomato
	name = "pack of tomato seeds"
	packet_contents = "семян томата"
	desc = "Из этих семян вырастает томат."
	icon_state = "seed-tomato"
	species = "tomato"
	plantname = "Tomato Plants"
	plant_name_ru = "томат"
	product = /obj/item/reagent_containers/food/snacks/grown/tomato
	maturation = 8
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "tomato-grow"
	icon_dead = "tomato-dead"
	genes = list(/datum/plant_gene/trait/squash, /datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/tomato/blue, /obj/item/seeds/tomato/blood)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/tomato
	seed = /obj/item/seeds/tomato
	name = "tomato"
	gender = MALE
	desc = "Кто-то говорит \"томат\", а кто-то — \"помидор\"."
	icon_state = "tomato"
	splat_type = /obj/effect/decal/cleanable/tomato_smudge
	filling_color = "#FF6347"
	tastes = list("tomato" = 1)
	bitesize_mod = 2
	distill_reagent = /datum/reagent/consumable/enzyme

/obj/item/reagent_containers/food/snacks/grown/tomato/get_ru_names()
	return alist(
		NOMINATIVE = "помидор",
		GENITIVE = "помидора",
		DATIVE = "помидору",
		ACCUSATIVE = "помидор",
		INSTRUMENTAL = "помидором",
		PREPOSITIONAL = "помидоре",
	)

// Blood Tomato
/obj/item/seeds/tomato/blood
	name = "pack of blood-tomato seeds"
	packet_contents = "семян кровавого томата"
	desc = "Из этих семян вырастает кровавый томат."
	icon_state = "seed-bloodtomato"
	species = "bloodtomato"
	plantname = "Blood-Tomato Plants"
	plant_name_ru = "кровавый томат"
	product = /obj/item/reagent_containers/food/snacks/grown/tomato/blood
	mutatelist = list(/obj/item/seeds/tomato/killer)
	reagents_add = list(/datum/reagent/blood/synthetic/oxy = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)
	rarity = 20

/obj/item/reagent_containers/food/snacks/grown/tomato/blood
	seed = /obj/item/seeds/tomato/blood
	name = "blood-tomato"
	desc = "Крови-то сколько... Слишком много крови... А-А-А!"
	icon_state = "bloodtomato"
	splat_type = /obj/effect/gibspawner/generic
	filling_color = "#FF0000"
	tastes = list("tomato" = 1, "blood" = 2)
	origin_tech = "biotech=5"
	distill_reagent = /datum/reagent/consumable/ethanol/bloody_mary

/obj/item/reagent_containers/food/snacks/grown/tomato/blood/get_ru_names()
	return alist(
		NOMINATIVE = "кровавый помидор",
		GENITIVE = "кровавого помидора",
		DATIVE = "кровавому помидору",
		ACCUSATIVE = "кровавый помидор",
		INSTRUMENTAL = "кровавым помидором",
		PREPOSITIONAL = "кровавом помидоре",
	)

/obj/item/seeds/tomato/debug
	name = "pack of debugo-tomato seeds"
	packet_contents = "семян отладочного томата"
	desc = "Из этих семян вырастает кровавый томат."
	icon_state = "seed-bloodtomato"
	species = "bloodtomato"
	plantname = "Blood-Tomato Plants"
	plant_name_ru = "кровавый томат"
	product = /obj/item/reagent_containers/food/snacks/grown/tomato/debug
	genes = list(
		/datum/plant_gene/trait/squash,
		/datum/plant_gene/trait/repeated_harvest,
		/datum/plant_gene/trait/maxchem,
		/datum/plant_gene/trait/smoke,
		/datum/plant_gene/trait/noreact,
		/datum/plant_gene/trait/slip,
		/datum/plant_gene/trait/glow/berry,
		/datum/plant_gene/trait/stinging,
	)
	mutatelist = list()
	reagents_add = list(/datum/reagent/plasma = 0.1, /datum/reagent/acid = 0.5, /datum/reagent/phosphorus = 0.1, /datum/reagent/acid/facid = 0.5)
	rarity = 20

/obj/item/reagent_containers/food/snacks/grown/tomato/debug
	seed = /obj/item/seeds/tomato/debug
	name = "debugo-tomato"
	desc = "Крови-то сколько... Слишком много крови... А-А-А!"
	icon_state = "bloodtomato"
	splat_type = /obj/effect/gibspawner/generic
	filling_color = "#FF0000"
	tastes = list("tomato" = 1, "blood" = 2)
	origin_tech = "biotech=5"
	distill_reagent = /datum/reagent/consumable/ethanol/bloody_mary

/obj/item/reagent_containers/food/snacks/grown/tomato/debug/get_ru_names()
	return alist(
		NOMINATIVE = "отладочный помидор",
		GENITIVE = "отладочного помидора",
		DATIVE = "отладочному помидору",
		ACCUSATIVE = "отладочный помидор",
		INSTRUMENTAL = "отладочным помидором",
		PREPOSITIONAL = "отладочном помидоре",
	)

// Blue Tomato
/obj/item/seeds/tomato/blue
	name = "pack of blue-tomato seeds"
	packet_contents = "семян синего томата"
	desc = "Из этих семян вырастает синий томат."
	icon_state = "seed-bluetomato"
	species = "bluetomato"
	plantname = "Blue-Tomato Plants"
	plant_name_ru = "синий томат"
	product = /obj/item/reagent_containers/food/snacks/grown/tomato/blue
	yield = 2
	icon_grow = "bluetomato-grow"
	mutatelist = list(/obj/item/seeds/tomato/blue/bluespace)
	genes = list(/datum/plant_gene/trait/slip, /datum/plant_gene/trait/repeated_harvest)
	reagents_add = list(/datum/reagent/lube = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)
	rarity = 20

/obj/item/reagent_containers/food/snacks/grown/tomato/blue
	seed = /obj/item/seeds/tomato/blue
	name = "blue-tomato"
	desc = "Кто-то говорит \"синий томат\", а кто-то — \"синий помидор\"."
	icon_state = "bluetomato"
	tastes = list("bluemato" = 1)
	splat_type = /obj/effect/decal/cleanable/blood/oil
	filling_color = "#0000FF"

/obj/item/reagent_containers/food/snacks/grown/tomato/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синий помидор",
		GENITIVE = "синего помидора",
		DATIVE = "синему помидору",
		ACCUSATIVE = "синий помидор",
		INSTRUMENTAL = "синим помидором",
		PREPOSITIONAL = "синем помидоре",
	)

// Bluespace Tomato
/obj/item/seeds/tomato/blue/bluespace
	name = "pack of bluespace tomato seeds"
	packet_contents = "семян блюспейс-томата"
	desc = "Из этих семян вырастает блюспейс-томат."
	icon_state = "seed-bluespacetomato"
	species = "bluespacetomato"
	plantname = "Bluespace Tomato Plants"
	plant_name_ru = "блюспейс-томат"
	product = /obj/item/reagent_containers/food/snacks/grown/tomato/blue/bluespace
	mutatelist = list()
	genes = list(/datum/plant_gene/trait/squash, /datum/plant_gene/trait/slip, /datum/plant_gene/trait/teleport, /datum/plant_gene/trait/repeated_harvest)
	reagents_add = list(/datum/reagent/lube = 0.2, /datum/reagent/consumable/ethanol/singulo = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)
	rarity = 50

/obj/item/reagent_containers/food/snacks/grown/tomato/blue/bluespace
	seed = /obj/item/seeds/tomato/blue/bluespace
	name = "bluespace tomato"
	desc = "До того скользкий, что можно проскользнуть сквозь пространство и время."
	icon_state = "bluespacetomato"
	tastes = list("bluemato" = 1, "taste bud dislocation" = 1)
	origin_tech = "biotech=4;bluespace=5"
	distill_reagent = null
	wine_power = 0.8

/obj/item/reagent_containers/food/snacks/grown/tomato/blue/bluespace/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс-помидор",
		GENITIVE = "блюспейс-помидора",
		DATIVE = "блюспейс-помидору",
		ACCUSATIVE = "блюспейс-помидор",
		INSTRUMENTAL = "блюспейс-помидором",
		PREPOSITIONAL = "блюспейс-помидоре",
	)

// Killer Tomato
/obj/item/seeds/tomato/killer
	name = "pack of killer-tomato seeds"
	packet_contents = "семян томата-убийцы"
	desc = "Из этих семян вырастает томат-убийца."
	icon_state = "seed-killertomato"
	species = "killertomato"
	plantname = "Killer-Tomato Plants"
	plant_name_ru = "томат-убийца"
	product = /obj/item/reagent_containers/food/snacks/grown/tomato/killer
	yield = 2
	genes = list(/datum/plant_gene/trait/squash)
	growthstages = 2
	icon_grow = "killertomato-grow"
	icon_harvest = "killertomato-harvest"
	icon_dead = "killertomato-dead"
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/protein = 0.1)
	rarity = 30

/obj/item/reagent_containers/food/snacks/grown/tomato/killer
	seed = /obj/item/seeds/tomato/killer
	name = "killer-tomato"
	desc = "Кто-то говорит \"томат\", а кто-то... О БОЖЕ, ОН ЖРЁТ МОИ НОГИ!"
	icon_state = "killertomato"
	var/awakening = 0
	filling_color = "#FF0000"
	origin_tech = "biotech=4;combat=5"
	distill_reagent = /datum/reagent/consumable/ethanol/demonsblood

/obj/item/reagent_containers/food/snacks/grown/tomato/killer/get_ru_names()
	return alist(
		NOMINATIVE = "помидор-убийца",
		GENITIVE = "помидора-убийцы",
		DATIVE = "помидору-убийце",
		ACCUSATIVE = "помидор-убийцу",
		INSTRUMENTAL = "помидором-убийцей",
		PREPOSITIONAL = "помидоре-убийце",
	)

/obj/item/reagent_containers/food/snacks/grown/tomato/killer/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(awakening)
		to_chat(user, span_warning("Помидор так дёргается, что откусить от него не удаётся."))
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/reagent_containers/food/snacks/grown/tomato/killer/attack_self(mob/user)
	if(awakening || isspaceturf(user.loc))
		return
	to_chat(user, span_notice("Вы начинаете пробуждать помидор-убийцу..."))
	awakening = 1

	spawn(30)
		if(!QDELETED(src))
			var/turf/T = get_turf(user)
			var/mob/living/simple_animal/hostile/killertomato/K = new /mob/living/simple_animal/hostile/killertomato(T)
			K.maxHealth += round(seed.endurance / 3)
			K.melee_damage_lower += round(seed.potency / 10)
			K.melee_damage_upper += round(seed.potency / 10)
			K.move_to_delay -= round(seed.production / 50)
			K.health = K.maxHealth
			K.visible_message(span_notice("Помидор-убийца внезапно просыпается и рычит."))
			if(user)
				user.temporarily_remove_item_from_inventory(src)
			message_admins("[key_name_admin(user)] released a killer tomato at [ADMIN_COORDJMP(T)]")
			add_game_logs("released a killer tomato at [COORD(T)]", user)
			qdel(src)
