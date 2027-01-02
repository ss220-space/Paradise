#define PLANT_LAYER OBJ_LAYER + 0.01
#define LID_LAYER OBJ_LAYER + 0.02

// Floragun
/// Maximum value after which GAMMA mode (/energy/floragun) does not work
#define MAX_MATURATION_SPEED 15

/obj/machinery/hydroponics
	name = "hydroponics tray"
	desc = "Лоток для выращивания растений с запасом воды и питательных веществ."
	icon = 'icons/obj/hydroponics/equipment.dmi'
	icon_state = "hydrotray"
	density = TRUE
	anchored = TRUE
	pass_flags_self = PASSMACHINE|PASSTABLE|LETPASSTHROW
	pixel_y = 4
	var/waterlevel = 100	//The amount of water in the tray (max 100)
	var/maxwater = 100		//The maximum amount of water in the tray
	var/nutrilevel = 10		//The amount of nutrient in the tray (max 10)
	var/maxnutri = 10		//The maximum nutrient of water in the tray
	var/pestlevel = 0		//The amount of pests in the tray (max 10)
	var/weedlevel = 0		//The amount of weeds in the tray (max 10)
	var/yieldmod = 1		//Nutriment's effect on yield
	var/mutmod = 1			//Nutriment's effect on mutations
	var/toxic = 0			//Toxicity in the tray?
	var/age = 0				//Current age
	var/dead = FALSE		//Is it dead?
	var/plant_health		//Its health
	var/lastproduce = 0		//Last time it was harvested
	var/lastcycle = 0		//Used for timing of cycles.
	var/cycledelay = 200	//About 10 seconds / cycle
	/// Growth rate (set when plant seed, depends on botany skill. Higher value - faster loops calls)
	var/growth_rate = 1
	var/harvest = 0			//Ready to harvest?
	var/obj/item/seeds/myseed = null	//The currently planted seed
	var/rating = 1
	var/wrenchable = 1
	var/lid_closed = FALSE
	var/recent_bee_visit = FALSE //Have we been visited by a bee recently, so bees dont overpollinate one plant
	var/using_irrigation = FALSE //If the tray is connected to other trays via irrigation hoses
	var/self_sufficiency_req = 20 //Required total dose to make a self-sufficient hydro tray. 1:1 with earthsblood.
	var/self_sufficiency_progress = 0
	var/self_sustaining = FALSE //If the tray generates nutrients and water on its own
	var/weed_pulling = FALSE
	hud_possible = list (PLANT_NUTRIENT_HUD, PLANT_WATER_HUD, PLANT_STATUS_HUD, PLANT_HEALTH_HUD, PLANT_TOXIN_HUD, PLANT_PEST_HUD, PLANT_WEED_HUD)

/obj/machinery/hydroponics/get_ru_names()
	return alist(
		NOMINATIVE = "гидропонный лоток",
		GENITIVE = "гидропонного лотка",
		DATIVE = "гидропонному лотку",
		ACCUSATIVE = "гидропонный лоток",
		INSTRUMENTAL = "гидропонным лотком",
		PREPOSITIONAL = "гидропонном лотке",
	)

/obj/machinery/hydroponics/Initialize(mapload)
	. = ..()
	var/datum/atom_hud/data/hydroponic/hydro_hud = GLOB.huds[DATA_HUD_HYDROPONIC]
	prepare_huds()
	hydro_hud.add_atom_to_hud(src)
	plant_hud_set_nutrient()
	plant_hud_set_water()
	plant_hud_set_status()
	plant_hud_set_health()
	plant_hud_set_toxin()
	plant_hud_set_pest()
	plant_hud_set_weed()

/obj/machinery/hydroponics/constructable
	icon_state = "hydrotray3"

/obj/machinery/hydroponics/constructable/Initialize(mapload)
	. = ..()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/hydroponics(null)
	component_parts += new /obj/item/stock_parts/matter_bin(null)
	component_parts += new /obj/item/stock_parts/matter_bin(null)
	component_parts += new /obj/item/stock_parts/manipulator(null)
	component_parts += new /obj/item/stack/sheet/glass(null)
	RefreshParts()

/obj/machinery/hydroponics/constructable/RefreshParts()
	var/tmp_capacity = 0
	for(var/obj/item/stock_parts/matter_bin/M in component_parts)
		tmp_capacity += M.rating
	for(var/obj/item/stock_parts/manipulator/M in component_parts)
		rating = M.rating
	maxwater = tmp_capacity * 50 // Up to 500
	maxnutri = tmp_capacity * 5 // Up to 50
	waterlevel = maxwater
	nutrilevel = 3
	plant_hud_set_nutrient()
	plant_hud_set_water()

/obj/machinery/hydroponics/Destroy()
	remove_from_all_data_huds()
	QDEL_NULL(myseed)
	return ..()

/obj/machinery/hydroponics/constructable/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(exchange_parts(user, I))
		return ATTACK_CHAIN_PROCEED_SUCCESS
	return ..()

/obj/machinery/hydroponics/constructable/screwdriver_act(mob/living/user, obj/item/I)
	return default_deconstruction_screwdriver(user, "hydrotray3", "hydrotray3", I)

/obj/machinery/hydroponics/constructable/crowbar_act(mob/user, obj/item/I)

	if(using_irrigation)
		to_chat(user, span_warning("Сначала отсоедините шланги!"))
		return TRUE
	if(default_deconstruction_crowbar(user, I, 1))
		return TRUE

/obj/machinery/hydroponics/proc/FindConnected()
	var/list/connected = list()
	var/list/processing_atoms = list(src)

	while(length(processing_atoms))
		var/atom/a = processing_atoms[1]
		for(var/step_dir in GLOB.cardinal)
			var/obj/machinery/hydroponics/h = locate() in get_step(a, step_dir)
			// Soil plots aren't dense
			if(h?.using_irrigation && h.density && !(h in connected) && !(h in processing_atoms))
				processing_atoms += h

		processing_atoms -= a
		connected += a

	return connected

/obj/machinery/hydroponics/click_alt(mob/living/user)
	toggle_lid(user)
	return CLICK_ACTION_SUCCESS

/obj/machinery/hydroponics/proc/toggle_lid(mob/living/user)
	if(!wrenchable || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return

	lid_closed = !lid_closed
	to_chat(user, span_notice("Вы [lid_closed ? "закрываете" : "открываете"] крышку лотка."))
	update_state()

/obj/machinery/hydroponics/bullet_act(obj/projectile/Proj) //Works with the Somatoray to modify plant variables.
	if(!myseed)
		return ..()
	if(istype(Proj, /obj/projectile/energy/floragamma))
		make_grow()
	else if(istype(Proj, /obj/projectile/energy/florabeta))
		myseed.on_floragun_beta_act()
	else if(istype(Proj, /obj/projectile/energy/floraalpha) && !lid_closed)
		plantdies()
	else
		return ..()

/obj/machinery/hydroponics/process()
	var/needs_update = 0 // Checks if the icon needs updating so we don't redraw empty trays every time

	if(myseed && (myseed.loc != src))
		myseed.forceMove(src)

	if(self_sustaining)
		adjustNutri(1)
		adjustWater(rand(3,5))
		adjustWeeds(-2)
		adjustPests(-2)
		adjustToxic(-2)

	if(world.time > (lastcycle + (cycledelay / growth_rate)))
		lastcycle = world.time
		if(myseed && !dead)
			// Advance age
			age++
			if(age < myseed.maturation)
				lastproduce = age

			needs_update = 1

//Nutrients//////////////////////////////////////////////////////////////
			// Nutrients deplete slowly
			if(prob(50))
				adjustNutri(-1 / rating)

			// Lack of nutrients hurts non-weeds
			if(nutrilevel <= 0 && !myseed.get_gene(/datum/plant_gene/trait/plant_type/weed_hardy))
				adjustHealth(-rand(1,3))

//Photosynthesis/////////////////////////////////////////////////////////
			// Lack of light hurts non-mushrooms
			if(isturf(loc))
				var/turf/currentTurf = loc
				var/lightAmt = currentTurf.get_lumcount() * 10
				if(myseed.get_gene(/datum/plant_gene/trait/plant_type/fungal_metabolism))
					if(lightAmt < 2)
						adjustHealth(-1 / rating)
				else // Non-mushroom
					if(lightAmt < 4)
						adjustHealth(-2 / rating)

//Water//////////////////////////////////////////////////////////////////
			// Drink random amount of water
			adjustWater(-rand(1,6) / rating)

			// If the plant is dry, it loses health pretty fast, unless mushroom
			if(waterlevel <= 10 && !myseed.get_gene(/datum/plant_gene/trait/plant_type/fungal_metabolism))
				adjustHealth(-rand(0,1) / rating)
				if(waterlevel <= 0)
					adjustHealth(-rand(0,2) / rating)

			// Sufficient water level and nutrient level = plant healthy but also spawns weeds
			else if(waterlevel > 10 && nutrilevel > 0)
				adjustHealth(rand(1,2) / rating)
				if(myseed && prob(myseed.weed_chance))
					adjustWeeds(myseed.weed_rate)
				else if(prob(5))  //5 percent chance the weed population will increase
					adjustWeeds(1 / rating)

//Toxins/////////////////////////////////////////////////////////////////

			// Too much toxins cause harm, but when the plant drinks the contaiminated water, the toxins disappear slowly
			if(toxic >= 40 && toxic < 80)
				adjustHealth(-1 / rating)
				adjustToxic(-rand(1,10) / rating)
			else if(toxic >= 80) // I don't think it ever gets here tbh unless above is commented out
				adjustHealth(-3)
				adjustToxic(-rand(1,10) / rating)

//Pests & Weeds//////////////////////////////////////////////////////////

			else if(pestlevel >= 5)
				adjustHealth(-1 / rating)

			// If it's a weed, it doesn't stunt the growth
			if(weedlevel >= 5 && !myseed.get_gene(/datum/plant_gene/trait/plant_type/weed_hardy))
				adjustHealth(-1 / rating)

//Health & Age///////////////////////////////////////////////////////////

			// Plant dies if plant_health <= 0
			if(plant_health <= 0)
				plantdies()
				adjustWeeds(1 / rating) // Weeds flourish

			// If the plant is too old, lose health fast
			if(age > myseed.lifespan)
				adjustHealth(-rand(1,5) / rating)

			// Harvest code
			if(age > myseed.production && (age - lastproduce) > myseed.production && (!harvest && !dead))
				nutrimentMutation()
				if(myseed && myseed.yield != -1) // Unharvestable shouldn't be harvested
					harvest = 1
					plant_hud_set_status()
				else
					lastproduce = age
			if(prob(5))  // On each tick, there's a 5 percent chance the pest population will increase
				adjustPests(1 / rating)
		else
			if(waterlevel > 10 && nutrilevel > 0 && prob(10))  // If there's no plant, the percentage chance is 10%
				adjustWeeds(1 / rating)

		// Weeeeeeeeeeeeeeedddssss
		if(weedlevel >= 10 && prob(50)) // At this point the plant is kind of fucked. Weeds can overtake the plant spot.
			if(myseed)
				if(!myseed.get_gene(/datum/plant_gene/trait/plant_type/weed_hardy) && !myseed.get_gene(/datum/plant_gene/trait/plant_type/fungal_metabolism)) // If a normal plant
					weedinvasion()
			else
				weedinvasion() // Weed invasion into empty tray
			needs_update = 1
		if(needs_update)
			update_state()
		if(myseed && !dead)
			SEND_SIGNAL(myseed, COMSIG_SEED_ON_GROW, src)
	return

/obj/machinery/hydroponics/proc/nutrimentMutation()
	if(mutmod == 0)
		return
	if(mutmod == 1)
		if(prob(80))		//80%
			mutate()
		else if(prob(75))	//15%
			hardmutate()
		return
	if(mutmod == 2)
		if(prob(50))		//50%
			mutate()
		else if(prob(50))	//25%
			hardmutate()
		else if(prob(50))	//12.5%
			mutatespecie()

/obj/machinery/hydroponics/proc/update_state()
	//Refreshes the icon and sets the luminosity
	if(self_sustaining)
		if(istype(src, /obj/machinery/hydroponics/soil))
			color = rgb(255, 175, 0)
		set_light(3, l_on = TRUE)
	else
		if(myseed && myseed.get_gene(/datum/plant_gene/trait/glow))
			var/datum/plant_gene/trait/glow/G = myseed.get_gene(/datum/plant_gene/trait/glow)
			set_light(G.glow_range(myseed), G.glow_power(myseed), G.glow_color, l_on = TRUE)
		else
			set_light_on(FALSE)

	update_appearance()

/obj/machinery/hydroponics/update_overlays()
	. = ..()
	if(self_sustaining && !istype(src, /obj/machinery/hydroponics/soil))
		. += "gaia_blessing"

	if(myseed)
		. += update_icon_plant()
		. += update_icon_lights()

	if(lid_closed)
		. += image(icon='icons/obj/hydroponics/equipment.dmi', icon_state = "hydrocover", layer = LID_LAYER)

/obj/machinery/hydroponics/update_icon_state()
	var/n = 0
	for(var/Dir in GLOB.cardinal)
		var/obj/machinery/hydroponics/t = locate() in get_step(src,Dir)
		if(t?.using_irrigation && using_irrigation)
			n += Dir

	icon_state = "hoses-[n]"

/obj/machinery/hydroponics/proc/update_icon_plant()
	var/image/I
	if(dead)
		I = image(icon = myseed.growing_icon, icon_state = myseed.icon_dead)
	else if(harvest)
		if(!myseed.icon_harvest)
			I = image(icon = myseed.growing_icon, icon_state = "[myseed.icon_grow][myseed.growthstages]")
		else
			I = image(icon = myseed.growing_icon, icon_state = myseed.icon_harvest)
	else
		var/t_growthstate = clamp(round((age / myseed.maturation) * myseed.growthstages), 1, myseed.growthstages)
		I = image(icon = myseed.growing_icon, icon_state = "[myseed.icon_grow][t_growthstate]")
	I.layer = PLANT_LAYER
	return I

/obj/machinery/hydroponics/proc/update_icon_lights()
	. = list()
	if(waterlevel <= 10)
		. += "over_lowwater3"
	if(nutrilevel <= 2)
		. += "over_lownutri3"
	if(plant_health <= (myseed.endurance / 2))
		. += "over_lowhealth3"
	if(weedlevel >= 5 || pestlevel >= 5 || toxic >= 40)
		. += "over_alert3"
	if(harvest)
		. += "over_harvest3"

/obj/machinery/hydroponics/examine(mob/user)
	. = ..()
	if(myseed)
		if(myseed.variant)
			. += span_notice("Текущая культура: [span_name("[myseed.get_short_name()]")], сорт: [span_name("[myseed.variant]")].")
		else
			. += span_notice("Текущая культура: [span_name("[myseed.get_short_name()]")].")
		if(hasHUD(user, EXAMINE_HUD_BOTANY) || isobserver(user))
			. += myseed.get_analyzer_text()
			. += span_notice("Сорняки: [weedlevel] / 10")
			. += span_notice("Вредители: [pestlevel] / 10")
			. += span_notice("Токсичность: [toxic] / 100")
		if(dead)
			. += span_warning("Растение погибло!")
		else if(harvest)
			. += span_notice("Пора собирать урожай.")
		else if(plant_health <= (myseed.endurance / 2))
			. += span_warning("Растение выглядит нездоровым.")
	else
		. += span_notice("Здесь ничего не растёт.")

	if(!self_sustaining)
		. += span_notice("Вода: [waterlevel] / [maxwater]")
		. += span_notice("Питательные вещества: [nutrilevel] / [maxnutri]")
		if(self_sufficiency_progress > 0)
			var/percent_progress = round(self_sufficiency_progress * 100 / self_sufficiency_req)
			. += span_notice("Подготовка к автономному росту завершена на [percent_progress]%.")
	else
		. += span_notice("Полив и подкормка больше не нужны.")

	if(weedlevel >= 5)
		. += span_warning("Всё заросло сорняками!")
	if(pestlevel >= 5)
		. += span_warning("Повсюду кишат мелкие черви!")
	. += "" // Empty line for readability.

/obj/machinery/hydroponics/proc/weedinvasion() // If a weed growth is sufficient, this happens.
	dead = 0
	var/oldPlantName
	if(myseed) // In case there's nothing in the tray beforehand
		oldPlantName = myseed.get_short_name()
		QDEL_NULL(myseed)
	else
		oldPlantName = "пусто"
	var/new_type
	switch(rand(1,18))		// randomly pick predominative weed
		if(16 to 18)
			new_type = /obj/item/seeds/reishi
		if(14 to 15)
			new_type = /obj/item/seeds/nettle
		if(12 to 13)
			new_type = /obj/item/seeds/harebell
		if(10 to 11)
			new_type = /obj/item/seeds/amanita
		if(8 to 9)
			new_type = /obj/item/seeds/chanter
		if(6 to 7)
			new_type = /obj/item/seeds/tower
		if(4 to 5)
			new_type = /obj/item/seeds/plump
		else
			new_type = /obj/item/seeds/starthistle
	set_seed(new new_type(src))
	growth_rate = 1
	adjustWeeds(-10) // Reset
	adjustPests(-10) // Reset
	visible_message(span_warning("Место в [declent_ru(PREPOSITIONAL)] занимает новая культура: [myseed.get_short_name()]. Прежде здесь было: [oldPlantName]."))

/obj/machinery/hydroponics/proc/make_grow()
	if(!myseed || harvest || dead)
		return
	if(myseed.maturation < MAX_MATURATION_SPEED)
		age += myseed.maturation
		update_state()

/obj/machinery/hydroponics/proc/mutate(lifemut = 2, endmut = 5, productmut = 1, yieldmut = 2, potmut = 25, wrmut = 2, wcmut = 5, traitmut = 0) // Mutates the current seed
	if(!myseed)
		return
	myseed.mutate(lifemut, endmut, productmut, yieldmut, potmut, wrmut, wcmut, traitmut)

/obj/machinery/hydroponics/proc/hardmutate()
	mutate(4, 10, 2, 4, 50, 4, 10, 3)

///Sets a new value for the myseed variable, which is the seed of the plant that's growing inside the tray.
/obj/machinery/hydroponics/proc/set_seed(obj/item/seeds/new_seed, delete_old_seed = TRUE)
	var/obj/item/seeds/old_seed = myseed
	myseed = new_seed
	for(var/datum/plant_gene/trait/gene in old_seed?.genes)
		gene.on_unplanted_from_tray(src, old_seed)
	if(old_seed && delete_old_seed)
		qdel(old_seed)
	if(myseed && myseed.loc != src)
		myseed.forceMove(src)
	SEND_SIGNAL(src, COMSIG_HYDROTRAY_SET_SEED, new_seed)
	for(var/datum/plant_gene/trait/gene in myseed?.genes)
		gene.on_plant_in_tray(src, myseed)
	dead = FALSE
	age = 0
	harvest = 0
	plant_health = myseed.endurance
	lastcycle = world.time
	plant_hud_set_health()
	plant_hud_set_status()
	update_state()

/obj/machinery/hydroponics/proc/mutatespecie() // Mutagent produced a new plant!
	if(!myseed || dead)
		return

	var/oldPlantName = myseed.get_short_name()
	if(!length(myseed.mutatelist))
		return

	var/mutantseed = pick(myseed.mutatelist)
	set_seed(new mutantseed(src))

	hardmutate()
	growth_rate = 1
	plant_health = myseed.endurance
	plant_hud_set_health()
	adjustWeeds(-10) // Reset

	sleep(5) // Wait a while
	update_state()
	visible_message(span_warning("Внезапная мутация! Было: [oldPlantName]. Стало: [myseed.get_short_name()]."))

/obj/machinery/hydroponics/proc/mutateweed() // If the weeds gets the mutagent instead. Mind you, this pretty much destroys the old plant
	if(weedlevel > 5)
		var/newWeed = pick(/obj/item/seeds/liberty, /obj/item/seeds/angel, /obj/item/seeds/nettle/death, /obj/item/seeds/kudzu)
		set_seed(new newWeed(src))
		hardmutate()
		plant_health = myseed.endurance
		growth_rate = 1
		plant_hud_set_health()
		adjustWeeds(-10) // Reset
		visible_message(span_warning("Сорняки в [declent_ru(PREPOSITIONAL)] мутируют! Теперь здесь растёт [myseed.get_short_name()]."))
	else
		to_chat(usr, span_warning("Немногочисленные сорняки в [declent_ru(PREPOSITIONAL)] на миг оживают..."))

/obj/machinery/hydroponics/proc/plantdies() // OH NOES!!!!! I put this all in one function to make things easier
	plant_health = 0
	harvest = 0
	adjustPests(-10) // Pests die
	if(!dead)
		dead = TRUE
		update_state()
	plant_hud_set_health()
	plant_hud_set_status()

/obj/machinery/hydroponics/proc/mutatepest(mob/user)
	if(pestlevel > 5)
		message_admins("[ADMIN_LOOKUPFLW(user)] caused spiderling pests to spawn in a hydro tray")
		add_game_logs("caused spiderling pests to spawn in a hydro tray", user)
		visible_message(span_warning("Вредители ведут себя странно..."))
		for(var/i in 1 to 3)
			var/obj/structure/spider/spiderling/S = new(get_turf(src))
			S.grow_as = /mob/living/simple_animal/hostile/poison/giant_spider/hunter
	else
		to_chat(user, span_warning("Вредители ведут себя странно, но быстро успокаиваются..."))

/obj/machinery/hydroponics/proc/applyChemicals(datum/reagents/S, mob/user)
	if(myseed)
		myseed.on_chem_reaction(S) //In case seeds have some special interactions with special chems, currently only used by vines

	// Requires 5 mutagen to possibly change species.// Poor man's mutagen.
	if(S.has_reagent(/datum/reagent/mutagen, 5) || S.has_reagent(/datum/reagent/radium, 10) || S.has_reagent(/datum/reagent/uranium, 10))
		switch(rand(100))
			if(91 to 100)
				adjustHealth(-10)
				to_chat(user, span_warning("Растение сморщивается и сгорает."))
			if(81 to 90)
				mutatespecie()
			if(66 to 80)
				hardmutate()
			if(41 to 65)
				mutate()
			if(21 to 40)
				to_chat(user, span_notice("Растения, похоже, никак не реагируют..."))
			if(11 to 20)
				mutateweed()
			if(1 to 10)
				mutatepest(user)
			else
				to_chat(user, span_notice("Ничего не происходит..."))

	// 2 or 1 units is enough to change the yield and other stats.// Can change the yield and other stats, but requires more than mutagen
	else if(S.has_reagent(/datum/reagent/mutagen, 2) || S.has_reagent(/datum/reagent/radium, 5) || S.has_reagent(/datum/reagent/uranium, 5))
		hardmutate()
	else if(S.has_reagent(/datum/reagent/mutagen, 1) || S.has_reagent(/datum/reagent/radium, 2) || S.has_reagent(/datum/reagent/uranium, 2))
		mutate()

	// After handling the mutating, we now handle the damage from adding crude radioactives...
	if(S.has_reagent(/datum/reagent/uranium, 1))
		adjustHealth(-round(S.get_reagent_amount(/datum/reagent/uranium) * 1))
		adjustToxic(round(S.get_reagent_amount(/datum/reagent/uranium) * 2))
	if(S.has_reagent(/datum/reagent/radium, 1))
		adjustHealth(-round(S.get_reagent_amount(/datum/reagent/radium) * 1))
		adjustToxic(round(S.get_reagent_amount(/datum/reagent/radium) * 3)) // Radium is harsher (OOC: also easier to produce)

	// Nutriments
	if(S.has_reagent(/datum/reagent/plantnutriment/eznutriment, 1))
		yieldmod = 1
		mutmod = 1
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/plantnutriment/eznutriment) * 1))

	if(S.has_reagent(/datum/reagent/plantnutriment/left4zednutriment, 1))
		yieldmod = 0
		mutmod = 2
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/plantnutriment/left4zednutriment) * 1))

	if(S.has_reagent(/datum/reagent/plantnutriment/robustharvestnutriment, 1))
		yieldmod = 1.3
		mutmod = 0
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/plantnutriment/robustharvestnutriment) * 1))

	// FEED ME
	if(S.has_reagent(/datum/reagent/blood, 1))
		if(S.has_blood_species("Diona"))
			yieldmod = 1.5
			mutmod = 1.5
			adjustNutri(round(S.get_reagent_amount(/datum/reagent/blood) * 1.5))
		else
			adjustPests(rand(2,4))
			adjustNutri(round(S.get_reagent_amount(/datum/reagent/blood) * 1))

	//Fish Water is both an excellent fertilizer and waters
	if(S.has_reagent(/datum/reagent/fishwater, 1))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/fishwater) * 0.75))
		adjustWater(round(S.get_reagent_amount(/datum/reagent/fishwater) * 1))

	// Ambrosia Gaia produces earthsblood.
	if(S.has_reagent(/datum/reagent/medicine/earthsblood))
		self_sufficiency_progress += S.get_reagent_amount(/datum/reagent/medicine/earthsblood)
		if(self_sufficiency_progress >= self_sufficiency_req)
			become_self_sufficient()
		else if(!self_sustaining)
			to_chat(user, span_notice("От [declent_ru(GENITIVE)] веет теплом, как от земли весенним днём под настоящим солнцем."))

	// Antitoxin binds shit pretty well. So the tox goes significantly down
	if(S.has_reagent(/datum/reagent/medicine/charcoal, 1))
		adjustToxic(-round(S.get_reagent_amount(/datum/reagent/medicine/charcoal) * 2))

	// BRO, YOU JUST WENT ON FULL STUPID.
	if(S.has_reagent(/datum/reagent/toxin, 1))
		adjustToxic(round(S.get_reagent_amount(/datum/reagent/toxin) * 2))

	// Milk is good for humans, but bad for plants. The sugars canot be used by plants, and the milk fat fucks up growth. Not shrooms though. I can't deal with this now...
	if(S.has_reagent(/datum/reagent/consumable/drink/milk, 1))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/consumable/drink/milk) * 0.1))
		adjustWater(round(S.get_reagent_amount(/datum/reagent/consumable/drink/milk) * 0.9))

	// Beer is a chemical composition of alcohol and various other things. It's a shitty nutrient but hey, it's still one. Also alcohol is bad, mmmkay?
	if(S.has_reagent(/datum/reagent/consumable/ethanol/beer, 1))
		adjustHealth(-round(S.get_reagent_amount(/datum/reagent/consumable/ethanol/beer) * 0.05))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/consumable/ethanol/beer) * 0.25))
		adjustWater(round(S.get_reagent_amount(/datum/reagent/consumable/ethanol/beer) * 0.7))

	// You're an idiot for thinking that one of the most corrosive and deadly gasses would be beneficial
	if(S.has_reagent(/datum/reagent/fluorine, 1))
		adjustHealth(-round(S.get_reagent_amount(/datum/reagent/fluorine) * 2))
		adjustToxic(round(S.get_reagent_amount(/datum/reagent/fluorine) * 2.5))
		adjustWater(-round(S.get_reagent_amount(/datum/reagent/fluorine) * 0.5))
		adjustWeeds(-rand(1,4))

	// You're an idiot for thinking that one of the most corrosive and deadly gasses would be beneficial
	if(S.has_reagent(/datum/reagent/chlorine, 1))
		adjustHealth(-round(S.get_reagent_amount(/datum/reagent/chlorine) * 1))
		adjustToxic(round(S.get_reagent_amount(/datum/reagent/chlorine) * 1.5))
		adjustWater(-round(S.get_reagent_amount(/datum/reagent/chlorine) * 0.5))
		adjustWeeds(-rand(1,3))

	// White Phosphorous + water -> phosphoric acid. That's not a good thing really.
	// Phosphoric salts are beneficial though. And even if the plant suffers, in the long run the tray gets some nutrients. The benefit isn't worth that much.
	if(S.has_reagent(/datum/reagent/phosphorus, 1))
		adjustHealth(-round(S.get_reagent_amount(/datum/reagent/phosphorus) * 0.75))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/phosphorus) * 0.1))
		adjustWater(-round(S.get_reagent_amount(/datum/reagent/phosphorus) * 0.5))
		adjustWeeds(-rand(1,2))

	// Plants should not have sugar, they can't use it and it prevents them getting water/ nutients, it is good for mold though...
	if(S.has_reagent(/datum/reagent/consumable/sugar, 1))
		adjustWeeds(rand(1,2))
		adjustPests(rand(1,2))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/consumable/sugar) * 0.1))

	// It is water!
	if(S.has_reagent(/datum/reagent/water, 1))
		adjustWater(round(S.get_reagent_amount(/datum/reagent/water) * 1))

	// Holy water. Mostly the same as water, it also heals the plant a little with the power of the spirits~
	if(S.has_reagent(/datum/reagent/holywater, 1))
		adjustWater(round(S.get_reagent_amount(/datum/reagent/holywater) * 1))
		adjustHealth(round(S.get_reagent_amount(/datum/reagent/holywater) * 0.1))

	// A variety of nutrients are dissolved in club soda, without sugar.
	// These nutrients include carbon, oxygen, hydrogen, phosphorous, potassium, sulfur and sodium, all of which are needed for healthy plant growth.
	if(S.has_reagent(/datum/reagent/consumable/drink/cold/sodawater, 1))
		adjustWater(round(S.get_reagent_amount(/datum/reagent/consumable/drink/cold/sodawater) * 1))
		adjustHealth(round(S.get_reagent_amount(/datum/reagent/consumable/drink/cold/sodawater) * 0.1))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/consumable/drink/cold/sodawater) * 0.1))

	// Man, you guys are daft
	if(S.has_reagent(/datum/reagent/acid, 1))
		adjustHealth(-round(S.get_reagent_amount(/datum/reagent/acid) * 1))
		adjustToxic(round(S.get_reagent_amount(/datum/reagent/acid) * 1.5))
		adjustWeeds(-rand(1,2))

	// SERIOUSLY
	if(S.has_reagent(/datum/reagent/acid/facid, 1))
		adjustHealth(-round(S.get_reagent_amount(/datum/reagent/acid/facid) * 2))
		adjustToxic(round(S.get_reagent_amount(/datum/reagent/acid/facid) * 3))
		adjustWeeds(-rand(1,4))

	// Glyphosate is just as bad
	if(S.has_reagent(/datum/reagent/glyphosate, 1))
		adjustHealth(-round(S.get_reagent_amount(/datum/reagent/glyphosate) * 5))
		adjustToxic(round(S.get_reagent_amount(/datum/reagent/glyphosate) * 6))
		adjustWeeds(-rand(4,8))

	// why, just why
	if(S.has_reagent(/datum/reagent/napalm, 1))
		if(!(myseed.resistance_flags & FIRE_PROOF))
			adjustHealth(-round(S.get_reagent_amount(/datum/reagent/napalm) * 6))
			adjustToxic(round(S.get_reagent_amount(/datum/reagent/napalm) * 7))
		adjustWeeds(-rand(5, 9)) //At least give them a small reward if they bother

	//Weed Spray
	if(S.has_reagent(/datum/reagent/glyphosate/atrazine, 1))
		adjustToxic(round(S.get_reagent_amount(/datum/reagent/glyphosate/atrazine) * 0.5))
		//old toxicity was 4, each spray is default 10 (minimal of 5) so 5 and 2.5 are the new ammounts
		adjustWeeds(-rand(1,2))

	//Pest Spray
	if(S.has_reagent(/datum/reagent/pestkiller, 1))
		adjustToxic(round(S.get_reagent_amount(/datum/reagent/pestkiller) * 0.5))
		adjustPests(-rand(1,2))

	// Healing
	if(S.has_reagent(/datum/reagent/medicine/cryoxadone, 1))
		adjustHealth(round(S.get_reagent_amount(/datum/reagent/medicine/cryoxadone) * 3))
		adjustToxic(-round(S.get_reagent_amount(/datum/reagent/medicine/cryoxadone) * 3))

	// Ammonia is bad ass.
	if(S.has_reagent(/datum/reagent/ammonia, 1))
		adjustHealth(round(S.get_reagent_amount(/datum/reagent/ammonia) * 0.5))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/ammonia) * 1))
		if(myseed)
			myseed.adjust_yield(round(S.get_reagent_amount(/datum/reagent/ammonia) * 0.01))

	// Saltpetre is used for gardening IRL, to simplify highly, it speeds up growth and strengthens plants
	if(S.has_reagent(/datum/reagent/saltpetre, 1))
		var/salt = S.get_reagent_amount(/datum/reagent/saltpetre)
		adjustHealth(round(salt * 0.25))
		if(myseed)
			myseed.adjust_production(-round(salt/100)-prob(salt%100))
			myseed.adjust_potency(round(salt*0.50))
	// Ash is also used IRL in gardening, as a fertilizer enhancer and weed killer
	if(S.has_reagent(/datum/reagent/ash, 1))
		adjustHealth(round(S.get_reagent_amount(/datum/reagent/ash) * 0.25))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/ash) * 0.5))
		adjustWeeds(-1)

	// This is more bad ass, and pests get hurt by the corrosive nature of it, not the plant.
	if(S.has_reagent(/datum/reagent/diethylamine, 1))
		adjustHealth(round(S.get_reagent_amount(/datum/reagent/diethylamine) * 1))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/diethylamine) * 2))
		if(myseed)
			myseed.adjust_yield(round(S.get_reagent_amount(/datum/reagent/diethylamine) * 0.02))
		adjustPests(-rand(1,2))

	// Compost, effectively
	if(S.has_reagent(/datum/reagent/consumable/nutriment, 1))
		adjustHealth(round(S.get_reagent_amount(/datum/reagent/consumable/nutriment) * 0.5))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/consumable/nutriment) * 1))

	if(S.has_reagent(/datum/reagent/consumable/nutriment/plantmatter, 1))
		adjustHealth(round(S.get_reagent_amount(/datum/reagent/consumable/nutriment/plantmatter) * 0.5))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/consumable/nutriment/plantmatter) * 1))

	// Compost for EVERYTHING
	if(S.has_reagent(/datum/reagent/consumable/virus_food, 1))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/consumable/virus_food) * 0.5))
		adjustHealth(-round(S.get_reagent_amount(/datum/reagent/consumable/virus_food) * 0.5))

	// FEED ME SEYMOUR
	if(S.has_reagent(/datum/reagent/medicine/strange_reagent, 1))
		spawnplant()

	// The best stuff there is. For testing/debugging.
	if(S.has_reagent(/datum/reagent/medicine/adminordrazine, 1))
		adjustWater(round(S.get_reagent_amount(/datum/reagent/medicine/adminordrazine) * 1))
		adjustHealth(round(S.get_reagent_amount(/datum/reagent/medicine/adminordrazine) * 1))
		adjustNutri(round(S.get_reagent_amount(/datum/reagent/medicine/adminordrazine) * 1))
		adjustPests(-rand(1,5))
		adjustWeeds(-rand(1,5))
	if(S.has_reagent(/datum/reagent/medicine/adminordrazine, 5))
		switch(rand(100))
			if(66  to 100)
				mutatespecie()
			if(33	to 65)
				mutateweed()
			if(1   to 32)
				mutatepest(user)
			else
				to_chat(user, span_warning("Ничего не происходит..."))

/obj/machinery/hydroponics/attackby(obj/item/I, mob/user, params)
	var/is_reagent_container = is_reagent_container(I)
	if(user.a_intent == INTENT_HARM)
		if(is_reagent_container)
			return ..() | ATTACK_CHAIN_NO_AFTERATTACK
		return ..()

	if(is_reagent_container(I))  // Syringe stuff (and other reagent containers now too)
		add_fingerprint(user)
		var/obj/item/reagent_containers/reagent_source = I
		var/is_syringe = issyringe(reagent_source)
		if(is_syringe)
			var/obj/item/reagent_containers/syringe/syringe = reagent_source
			if(syringe.mode != 1)
				to_chat(user, span_warning("Из этого растения не удаётся получить экстракт."))		//That. Gives me an idea...
				return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK

		if(!reagent_source.reagents.total_volume)
			to_chat(user, span_warning("В [reagent_source.declent_ru(PREPOSITIONAL)] ничего нет."))
			return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK

		if(iscup(reagent_source) && !reagent_source.is_open_container() && !reagent_source.is_drainable()) //if theres a LID then cannot transfer reagents.
			to_chat(user, span_warning("Сначала откройте [reagent_source.declent_ru(ACCUSATIVE)]."))
			return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK

		var/list/trays = list(src)//makes the list just this in cases of syringes and compost etc
		var/target = myseed ? "растение \"[myseed.get_short_name()]\"" : declent_ru(ACCUSATIVE)
		var/visi_msg = ""
		var/irrigate = FALSE	//How am I supposed to irrigate pill contents?
		var/transfer_amount

		var/is_snack = istype(reagent_source, /obj/item/reagent_containers/food/snacks)
		var/is_pill = ispill(reagent_source)
		if(is_snack || is_pill)
			visi_msg = "[user] внос[PLUR_IT_YAT(user)] компост из [reagent_source.declent_ru(GENITIVE)] под [target]"
			transfer_amount = reagent_source.reagents.total_volume
		else
			transfer_amount = reagent_source.amount_per_transfer_from_this
			if(is_syringe)
				var/obj/item/reagent_containers/syringe/syringe = reagent_source
				visi_msg = "[user] ввод[PLUR_IT_YAT(user)] раствор из [syringe.declent_ru(GENITIVE)] в [target]"
				if(syringe.reagents.total_volume <= syringe.amount_per_transfer_from_this)
					syringe.mode = 0
			else if(istype(reagent_source, /obj/item/reagent_containers/spray))
				visi_msg = "[user] распыля[PLUR_ET_YUT(user)] содержимое [reagent_source.declent_ru(GENITIVE)] на [target]"
				playsound(loc, 'sound/effects/spray3.ogg', 50, TRUE, -6)
				irrigate = TRUE
			else if(transfer_amount) // Droppers, cans, beakers, what have you.
				visi_msg = "[user] обрабатыва[PLUR_ET_YUT(user)] [target] с помощью [reagent_source.declent_ru(GENITIVE)]"
				irrigate = TRUE
			// Beakers, bottles, buckets, etc.
			if(reagent_source.is_drainable())
				playsound(loc, 'sound/effects/slosh.ogg', 25, TRUE)

		if(irrigate && transfer_amount > 30 && reagent_source.reagents.total_volume >= 30 && using_irrigation)
			trays = FindConnected()
			if(length(trays) > 1)
				visi_msg += "; срабатывает система орошения"

		if(visi_msg)
			visible_message(span_notice("[visi_msg]."))

		var/split = round(transfer_amount / length(trays))

		for(var/obj/machinery/hydroponics/hydroponics in trays)
		//cause I don't want to feel like im juggling 15 tamagotchis and I can get to my real work of ripping flooring apart in hopes of validating my life choices of becoming a space-gardener

			//This is a strange way, but I don't know of a better one so I can't fix it at the moment...
			var/datum/reagents/temp_holder = new(reagent_source.reagents.maximum_volume)
			temp_holder.my_atom = hydroponics

			reagent_source.reagents.trans_to(temp_holder, split)
			if(is_snack || is_pill)
				qdel(reagent_source)

			hydroponics.applyChemicals(temp_holder, user)

			temp_holder.clear_reagents()
			qdel(temp_holder)
			hydroponics.update_state()

		if(!QDELETED(reagent_source)) // If the source wasn't composted and destroyed
			reagent_source.update_icon()

		return ATTACK_CHAIN_PROCEED_SUCCESS|ATTACK_CHAIN_NO_AFTERATTACK

	if(istype(I, /obj/item/seeds) && !istype(I, /obj/item/seeds/sample))
		add_fingerprint(user)
		if(myseed)
			to_chat(user, span_warning("Здесь уже посажена культура: [myseed.get_short_name()]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		if(istype(I, /obj/item/seeds/kudzu))
			investigate_log("had Kudzu [span_warning("planted")] in it by [key_name_log(user)]", INVESTIGATE_BOTANY)
		to_chat(user, span_notice("Вы сеете семена из [I.declent_ru(GENITIVE)] в [declent_ru(PREPOSITIONAL)]."))
		set_seed(I, delete_old_seed = FALSE)
		CALCULATE_SKILL_MOD(user, PLANT_GROWTH_RATE, skill_growth_rate)
		growth_rate = skill_growth_rate
		SEND_SIGNAL(I, COMSIG_SEED_ON_PLANTED, src)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/plant_analyzer))
		add_fingerprint(user)
		send_plant_details(user)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/cultivator))
		add_fingerprint(user)
		if(weed_pulling)
			to_chat(user, span_warning("Кто-то уже пропалывает сорняки."))
			return ATTACK_CHAIN_PROCEED
		if(weedlevel <= 0)
			to_chat(user, span_warning("Здесь нет сорняков. Прополка не нужна."))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] начина[PLUR_ET_YUT(user)] пропалывать сорняки в [declent_ru(PREPOSITIONAL)]."),
			span_notice("Вы начинаете прополку..."),
		)
		weed_pulling = TRUE
		CALCULATE_SKILL_MOD(user, HYDROPONIC_CULTIVATION_MOD, cultivation_skill_mod)
		while(do_after(user, 2 SECONDS * I.toolspeed * cultivation_skill_mod, src, category = DA_CAT_TOOL, max_interact_count = 1))
			if(weedlevel <= 0)
				break
			adjustWeeds(-2)
		weed_pulling = FALSE
		if(weedlevel > 0)
			user.visible_message(
				span_notice("[user] прекраща[PLUR_ET_YUT(user)] прополку."),
				span_notice("Вы прекращаете прополку."),
			)
		else
			user.visible_message(
				span_notice("[user] заканчива[PLUR_ET_YUT(user)] прополку."),
				span_notice("Вы закончили прополку."),
			)
		update_state()
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/storage/bag/plants))
		add_fingerprint(user)
		attempt_harvest(user)
		var/obj/item/storage/bag/plants/bag = I
		for(var/obj/item/reagent_containers/food/snacks/grown/grown in user.loc)
			if(!bag.can_be_inserted(grown))
				continue
			bag.handle_item_insertion(grown, TRUE)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/shovel/spade))
		add_fingerprint(user)
		if(!myseed && !weedlevel)
			to_chat(user, span_warning("Здесь нечего выкапывать."))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] начина[PLUR_ET_YUT(user)] выкапывать растения из [declent_ru(GENITIVE)]."),
			span_notice("Вы начинаете выкапывать растения из [declent_ru(GENITIVE)]..."),
		)
		I.play_tool_sound(src)
		CALCULATE_SKILL_MOD(user, HYDROPONIC_CULTIVATION_MOD, shovel_skill_mod)
		if(!do_after(user, 2.5 SECONDS * I.toolspeed * shovel_skill_mod, src, category = DA_CAT_TOOL, max_interact_count = 1) || (!myseed && !weedlevel))
			return ATTACK_CHAIN_PROCEED
		I.play_tool_sound(src)
		user.visible_message(
			span_notice("[user] выкапыва[PLUR_ET_YUT(user)] все растения из [declent_ru(GENITIVE)]."),
			span_notice("Вы выкопали все растения из [declent_ru(GENITIVE)]."),
		)
		if(myseed) //Could be that they're just using it as a de-weeder
			age = 0
			plant_health = 0
			if(harvest)
				harvest = FALSE //To make sure they can't just put in another seed and insta-harvest it
			QDEL_NULL(myseed)
			plant_hud_set_health()
			plant_hud_set_status()
		adjustWeeds(-10) //Has a side effect of cleaning up those nasty weeds
		update_state()
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(is_pen(I) && myseed)
		add_fingerprint(user)
		myseed.variant_prompt(user, src)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/conductive_organ))
		add_fingerprint(user)
		if(!myseed)
			balloon_alert(user, "внутри нет семян!")
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		user.visible_message(
			span_notice("[user] аккуратно втира[PLUR_ET_YUT(user)] [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
			span_notice("Вы аккуратно втираете [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
		)
		yieldmod = 1.7
		waterlevel = maxwater
		nutrilevel = maxnutri
		plant_hud_set_nutrient()
		plant_hud_set_water()
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/machinery/hydroponics/wirecutter_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	else if(wrenchable)
		using_irrigation = !using_irrigation
		user.visible_message(span_notice("[user] [using_irrigation ? "подсоединя" : "отсоединя"][PLUR_ET_YUT(user)] оросительные шланги [declent_ru(GENITIVE)]."), \
		span_notice("Вы [using_irrigation ? "подсоединяете" : "отсоединяете"] оросительные шланги [declent_ru(GENITIVE)]."))
		for(var/obj/machinery/hydroponics/h in range(1,src))
			h.update_state()

/obj/machinery/hydroponics/wrench_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_start_check(src, user, 0))
		return
	if(wrenchable)
		if(using_irrigation)
			to_chat(user, span_warning("Сначала отсоедините шланги!"))
			return

		if(!anchored && !isinspace())
			user.visible_message("[user] начина[PLUR_ET_YUT(user)] закреплять [declent_ru(ACCUSATIVE)].", span_notice("Вы начинаете закреплять [declent_ru(ACCUSATIVE)]..."))
			if(I.use_tool(src, user, 20, volume = I.tool_volume))
				if(anchored)
					return
				set_anchored(TRUE)
				user.visible_message("[user] закрепля[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)].", \
									span_notice("Вы закрепили [declent_ru(ACCUSATIVE)]."))
		else if(anchored)
			user.visible_message("[user] начина[PLUR_ET_YUT(user)] откручивать крепления [declent_ru(GENITIVE)].", \
								span_notice("Вы начинаете откручивать крепления [declent_ru(GENITIVE)]..."))
			if(I.use_tool(src, user, 20, volume = I.tool_volume))
				if(!anchored)
					return
				set_anchored(FALSE)
				user.visible_message("[user] откручива[PLUR_ET_YUT(user)] крепления [declent_ru(GENITIVE)].", \
									span_notice("Вы открутили крепления [declent_ru(GENITIVE)]."))

/obj/machinery/hydroponics/proc/attempt_harvest(mob/user)
	if(lid_closed)
		to_chat(user, span_warning("Крышка мешает дотянуться до растения."))
		return
	if(harvest)
		add_fingerprint(user)
		CALCULATE_SKILL_MOD(user, HYDROPONIC_HARVEST_MOD, harvest_skill_mod)
		if(do_after(user, 2 SECONDS * harvest_skill_mod, src, max_interact_count = 1))
			if(!harvest)
				to_chat(user, span_warning("Растения больше нет в [declent_ru(PREPOSITIONAL)]!"))
				return
			myseed.harvest(user)
	else if(dead)
		add_fingerprint(user)
		dead = 0
		to_chat(user, span_notice("Вы убираете погибшее растение из [declent_ru(GENITIVE)]."))
		QDEL_NULL(myseed)
		update_state()
		plant_hud_set_status()
		plant_hud_set_health()
	else
		examine(user)

/obj/machinery/hydroponics/attack_hand(mob/user)
	if(issilicon(user) && !istype(user.get_active_hand(), /obj/item/gripper))
		return

	attempt_harvest(user)

/obj/machinery/hydroponics/proc/update_tray(mob/user = usr)
	harvest = 0
	lastproduce = age
	if(istype(myseed,/obj/item/seeds/replicapod))
		to_chat(user, span_notice("Вы собираете урожай. Культура: [myseed.get_short_name()]."))
	else if(myseed.getYield() <= 0)
		to_chat(user, span_warning("Ничего полезного собрать не удалось!"))
	else
		to_chat(user, span_notice("Вы собираете урожай. Культура: [myseed.get_short_name()]. Собрано: [myseed.getYield()]."))
	if(!myseed.get_gene(/datum/plant_gene/trait/repeated_harvest))
		QDEL_NULL(myseed)
		dead = 0
	plant_hud_set_status()
	plant_hud_set_health()
	update_state()

/// Tray Setters - The following procs adjust the tray or plants variables, and make sure that the stat doesn't go out of bounds.///
/obj/machinery/hydroponics/proc/adjustNutri(adjustamt)
	nutrilevel = clamp(nutrilevel + adjustamt, 0, maxnutri)
	plant_hud_set_nutrient()

/obj/machinery/hydroponics/proc/adjustWater(adjustamt)
	waterlevel = clamp(waterlevel + adjustamt, 0, maxwater)
	plant_hud_set_water()
	if(adjustamt>0)
		adjustToxic(-round(adjustamt/4))//Toxicity dilutation code. The more water you put in, the lesser the toxin concentration.

/obj/machinery/hydroponics/proc/adjustHealth(adjustamt)
	if(myseed && !dead)
		plant_health = clamp(plant_health + adjustamt, 0, myseed.endurance)
		plant_hud_set_health()

/obj/machinery/hydroponics/proc/adjustToxic(adjustamt)
	toxic = clamp(toxic + adjustamt, 0, 100)
	plant_hud_set_toxin()

/obj/machinery/hydroponics/proc/adjustPests(adjustamt)
	pestlevel = clamp(pestlevel + adjustamt, 0, 10)
	plant_hud_set_pest()

/obj/machinery/hydroponics/proc/adjustWeeds(adjustamt)
	weedlevel = clamp(weedlevel + adjustamt, 0, 10)
	plant_hud_set_weed()

/obj/machinery/hydroponics/proc/spawnplant() // why would you put strange reagent in a hydro tray you monster I bet you also feed them blood
	var/list/livingplants = list(/mob/living/simple_animal/hostile/tree, /mob/living/simple_animal/hostile/killertomato)
	var/chosen = pick(livingplants)
	var/mob/living/simple_animal/hostile/C = new chosen(get_turf(src))
	C.faction = list("plants")

/obj/machinery/hydroponics/proc/become_self_sufficient() // Ambrosia Gaia effect
	visible_message(span_boldnotice("[DECLENT_RU_CAP(src, NOMINATIVE)] начинает красиво светиться!"))
	self_sustaining = TRUE
	update_state()

///Diona Nymph Related Procs///

/obj/machinery/hydroponics/attack_animal(mob/living/user)
	if(isnymph(user))
		if(weedlevel > 0)
			user.adjust_nutrition(weedlevel * 15)
			adjustWeeds(-10)
			update_state()
			visible_message(span_danger("[user] ро[PLUR_ET_YUT(user)]ся в [declent_ru(PREPOSITIONAL)], с шумом поедая вырванные сорняки."),span_danger("Вы роетесь в [declent_ru(PREPOSITIONAL)] и с шумом поедаете вырванные сорняки."))
		else if(nutrilevel < 10)
			user.adjust_nutrition(-((10 - nutrilevel) * 5))
			adjustNutri(10)
			update_state()
			visible_message(span_danger("[user] выделя[PLUR_ET_YUT(user)] из хвоста зелёную жидкость, пополняя запас питательных веществ в [declent_ru(PREPOSITIONAL)]."),span_danger("Вы выделяете из хвоста зелёную жидкость, пополняя запас питательных веществ в [declent_ru(PREPOSITIONAL)]."))
	else
		return ..()

///////////////////////////////////////////////////////////////////////////////
/obj/machinery/hydroponics/soil //Not actually hydroponics at all! Honk!
	name = "soil"
	gender = FEMALE
	desc = "Участок рыхлой земли для посадки растений."
	icon_state = "soil"
	density = FALSE
	use_power = NO_POWER_USE
	wrenchable = 0

/obj/machinery/hydroponics/soil/get_ru_names()
	return alist(
		NOMINATIVE = "грядка",
		GENITIVE = "грядки",
		DATIVE = "грядке",
		ACCUSATIVE = "грядку",
		INSTRUMENTAL = "грядкой",
		PREPOSITIONAL = "грядке",
	)

/obj/machinery/hydroponics/soil/update_icon_state()
	return // Has no hoses

/obj/machinery/hydroponics/soil/update_icon_lights()
	return // Has no lights

/obj/machinery/hydroponics/soil/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/shovel) && !istype(I, /obj/item/shovel/spade)) //Doesn't include spades because of uprooting plants
		I.play_tool_sound(src)
		to_chat(user, span_notice("Вы разровняли землю."))
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

#undef PLANT_LAYER
#undef LID_LAYER

/obj/machinery/hydroponics/proc/send_plant_details(mob/user)
	var/list/msg = list()
	if(myseed)
		msg += "*** <b>[myseed.get_short_name()]</b> ***" //Carn: now reports the plants growing, not the seeds.
		msg += "- Возраст растения: [span_notice("[age]")]"
		var/list/text_string = myseed.get_analyzer_text()
		if(text_string)
			msg += text_string
	else
		msg += "<b>Растений не обнаружено.</b>"
	msg += "- Сорняки: [span_notice("[weedlevel] / 10")]"
	msg += "- Вредители: [span_notice("[pestlevel] / 10")]"
	msg += "- Токсичность: [span_notice("[toxic] / 100")]"
	msg += "- Вода: [span_notice("[waterlevel] / [maxwater]")]"
	msg += "- Питательные вещества: [span_notice("[nutrilevel] / [maxnutri]")]"
	to_chat(user, boxed_message(msg.Join("\n")))

/obj/machinery/hydroponics/attack_ghost(mob/dead/observer/user)
	if(!istype(user)) // Make sure user is actually an observer. Revenents also use attack_ghost, but do not have the toggle plant analyzer var.
		return
	if(user.plant_analyzer)
		send_plant_details(user)

#undef MAX_MATURATION_SPEED
