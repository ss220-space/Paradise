// A very special plant, deserving it's own file.

/obj/item/seeds/kudzu
	name = "pack of kudzu seeds"
	packet_contents = "семян кудзу"
	desc = "Из этих семян вырастает сорняк, который разрастается с невероятной скоростью."
	icon_state = "seed-kudzu"
	species = "kudzu"
	plantname = "Kudzu"
	plant_name_ru = "кудзу"
	product = /obj/item/reagent_containers/food/snacks/grown/kudzupod
	genes = list(/datum/plant_gene/trait/repeated_harvest, /datum/plant_gene/trait/plant_type/weed_hardy)
	lifespan = 20
	endurance = 10
	yield = 4
	growthstages = 4
	rarity = 30
	var/list/mutations = list()
	reagents_add = list(/datum/reagent/medicine/charcoal = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.02)

/obj/item/seeds/kudzu/Copy()
	var/obj/item/seeds/kudzu/S = ..()
	S.mutations = mutations.Copy()
	return S

/obj/item/seeds/kudzu/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] проглатыва[PLUR_ET_YUT(user)] пакет семян кудзу! Похоже на попытку самоубийства."))
	plant(user)
	return BRUTELOSS

/obj/item/seeds/kudzu/proc/plant(mob/user)
	var/turf/user_turf = user.loc
	if(!isturf(user_turf) || isspaceturf(user_turf) || !is_location_within_transition_boundaries(user_turf))
		return FALSE
	message_admins("Kudzu planted by [ADMIN_LOOKUPFLW(user)] at [ADMIN_COORDJMP(user_turf)]")
	investigate_log("was planted by [key_name_log(user)] at [COORD(user_turf)]", INVESTIGATE_BOTANY)
	new /obj/structure/spacevine_controller(user_turf, mutations, potency, production)
	user.temporarily_remove_item_from_inventory(src)
	qdel(src)
	return TRUE

/obj/item/seeds/kudzu/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/seeds/kudzu))
		var/obj/item/seeds/kudzu/AttackerSeed = I
		mutations |= AttackerSeed.mutations

		add_fingerprint(user)
		qdel(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/seeds/kudzu/attack_self(mob/user)
	if(plant(user))
		to_chat(user, span_notice("Вы посадили кудзу. Ну Вы и чудовище."))

/obj/item/seeds/kudzu/get_analyzer_text()
	var/text = ..()
	var/text_string = ""
	for(var/datum/spacevine_mutation/SM in mutations)
		text_string += "[(text_string == "") ? "" : ", "][SM.name]"
	text += "\n- Мутации растения: [(text_string == "") ? "нет" : text_string]"
	return text

/obj/item/seeds/kudzu/on_chem_reaction(datum/reagents/S)
	var/list/temp_mut_list = list()

	if(S.has_reagent(/datum/reagent/medicine/sterilizine, 5))
		for(var/datum/spacevine_mutation/SM in mutations)
			if(SM.quality == NEGATIVE)
				temp_mut_list += SM
		if(prob(20) && length(temp_mut_list))
			mutations.Remove(pick(temp_mut_list))
		temp_mut_list.Cut()

	if(S.has_reagent(/datum/reagent/fuel, 5))
		for(var/datum/spacevine_mutation/SM in mutations)
			if(SM.quality == POSITIVE)
				temp_mut_list += SM
		if(prob(20) && length(temp_mut_list))
			mutations.Remove(pick(temp_mut_list))
		temp_mut_list.Cut()

	if(S.has_reagent(/datum/reagent/phenol, 5))
		for(var/datum/spacevine_mutation/SM in mutations)
			if(SM.quality == MINOR_NEGATIVE)
				temp_mut_list += SM
		if(prob(20) && length(temp_mut_list))
			mutations.Remove(pick(temp_mut_list))
		temp_mut_list.Cut()

	if(S.has_reagent(/datum/reagent/blood, 15))
		adjust_production(rand(15, -5))

	if(S.has_reagent(/datum/reagent/amanitin, 5))
		adjust_production(rand(5, -15))

	if(S.has_reagent(/datum/reagent/plasma, 5))
		adjust_potency(rand(5, -15))

	if(S.has_reagent(/datum/reagent/holywater, 10))
		adjust_potency(rand(15, -5))

/obj/item/reagent_containers/food/snacks/grown/kudzupod
	seed = /obj/item/seeds/kudzu
	name = "kudzu pod"
	gender = MALE
	desc = "<i>Pueraria Virallis</i>. Лоза быстро расползается и обвивает всё, чего касается."
	icon_state = "kudzupod"
	filling_color = "#6B8E23"
	bitesize_mod = 2
	tastes = list("kudzu" = 1)
	wine_power = 0.2

/obj/item/reagent_containers/food/snacks/grown/kudzupod/get_ru_names()
	return alist(
		NOMINATIVE = "стручок кудзу",
		GENITIVE = "стручка кудзу",
		DATIVE = "стручку кудзу",
		ACCUSATIVE = "стручок кудзу",
		INSTRUMENTAL = "стручком кудзу",
		PREPOSITIONAL = "стручке кудзу",
	)
