/obj/effect/spawner/lootdrop
	icon = 'icons/effects/mapping_helpers.dmi'
	icon_state = "standart"
	var/lootcount = 1		//how many items will be spawned
	var/lootdoubles = TRUE		//if the same item can be spawned twice
	var/list/loot		//a list of possible items to spawn e.g. list(/obj/item, /obj/structure, /obj/effect)

/obj/effect/spawner/lootdrop/Initialize(mapload)
	. = ..()
	spawn_loot()
	return INITIALIZE_HINT_QDEL

/obj/effect/spawner/lootdrop/proc/spawn_loot()
	var/list/weighted_loot = fill_with_ones(loot)
	while(lootcount)
		var/lootspawn = pickweight(weighted_loot)
		if(lootspawn)
			new lootspawn(get_turf(src))
			if(!lootdoubles)
				loot.Remove(lootspawn)
		lootcount--

/obj/effect/spawner/lootdrop/maintenance
	name = "maintenance loot spawner"
	icon_state = "x1"

	//How to balance this table
	//-------------------------
	//The total added weight of all the entries should be (roughly) equal to the total number of lootdrops
	//(take in account those that spawn more than one object!)
	//
	//While this is random, probabilities tells us that item distribution will have a tendency to look like
	//the content of the weighted table that created them.
	//The less lootdrops, the less even the distribution.
	//
	//If you want to give items a weight <1 you can multiply all the weights by 10
	//
	//the "" entry will spawn nothing, if you increase this value,
	//ensure that you balance it with more spawn points

	//table data:
	//-----------
	//aft maintenance:		24 items, 18 spots 2 extra (28/08/2014)
	//asmaint:				16 items, 11 spots 0 extra (08/08/2014)
	//asmaint2:				36 items, 26 spots 2 extra (28/08/2014)
	//fpmaint:				5  items,  4 spots 0 extra (08/08/2014)
	//fpmaint2:				12 items, 11 spots 2 extra (28/08/2014)
	//fsmaint:				0  items,  0 spots 0 extra (08/08/2014)
	//fsmaint2:				40 items, 27 spots 5 extra (28/08/2014)
	//maintcentral:			2  items,  2 spots 0 extra (08/08/2014)
	//port:					5  items,  5 spots 0 extra (08/08/2014)
	loot = list(
		/obj/item/bodybag = 10,
		/obj/item/clothing/glasses/meson = 20,
		/obj/item/clothing/glasses/sunglasses = 10,
		/obj/item/clothing/gloves/color/yellow/fake = 15,
		/obj/item/clothing/gloves/color/fyellow = 10,
		/obj/item/clothing/gloves/color/yellow = 5,
		/obj/item/clothing/gloves/color/black = 20,
		/obj/item/clothing/head/hardhat = 10,
		/obj/item/clothing/head/hardhat/red = 10,
		/obj/item/clothing/head/that = 10,
		/obj/item/clothing/head/ushanka = 10,
		/obj/item/clothing/head/welding = 10,
		/obj/item/clothing/mask/gas = 10,
		/obj/item/clothing/suit/storage/hazardvest = 10,
		/obj/item/clothing/under/rank/vice = 10,
		/obj/item/assembly/prox_sensor = 40,
		/obj/item/assembly/timer = 30,
		/obj/item/flashlight = 40,
		/obj/item/flashlight/pen = 10,
		/obj/item/multitool = 20,
		/obj/item/radio/off = 20,
		/obj/item/t_scanner = 60,
		/obj/item/stack/cable_coil = 40,
		/obj/item/stack/cable_coil{amount = 5} = 60,
		/obj/item/stack/medical/bruise_pack/advanced = 10,
		/obj/item/stack/rods{amount = 10} = 80,
		/obj/item/stack/rods{amount = 23} = 20,
		/obj/item/stack/rods{amount = 50} = 10,
		/obj/item/stack/sheet/cardboard = 20,
		/obj/item/stack/sheet/metal{amount = 20} = 10,
		/obj/item/stack/sheet/mineral/plasma{layer = 2.9} = 10,
		/obj/item/stack/sheet/rglass = 10,
		/obj/item/book/manual/engineering_construction = 10,
		/obj/item/book/manual/engineering_hacking = 10,
		/obj/item/clothing/head/cone = 10,
		/obj/item/coin/silver = 10,
		/obj/item/coin/twoheaded = 10,
		/obj/item/poster/random_contraband = 10,
		/obj/item/crowbar = 10,
		/obj/item/crowbar/red = 10,
		/obj/item/crowbar/small = 10,
		/obj/item/restraints/handcuffs/toy = 5,
		/obj/item/extinguisher = 90,
		/obj/item/storage/box/fakesyndiesuit = 3,
		//obj/item/gun/projectile/revolver/russian = 1, //disabled until lootdrop is a proper world proc.
		/obj/item/hand_labeler = 10,
		/obj/item/paper/crumpled = 10,
		/obj/item/pen = 10,
		/obj/item/cultivator = 10,
		/obj/item/reagent_containers/spray/pestspray = 10,
		/obj/item/stock_parts/cell = 30,
		/obj/item/storage/belt/utility = 20,
		/obj/item/storage/box = 20,
		/obj/item/storage/box/cups = 10,
		/obj/item/storage/box/donkpockets = 10,
		/obj/item/storage/box/lights/mixed = 30,
		/obj/item/storage/fancy/cigarettes/dromedaryco = 10,
		/obj/item/storage/toolbox/mechanical = 10,
		/obj/item/screwdriver = 30,
		/obj/item/tank/internals/emergency_oxygen = 20,
		/obj/item/tank/internals/emergency_oxygen/engi = 10,
		/obj/item/vending_refill/cola = 10,
		/obj/item/weldingtool = 30,
		/obj/item/wirecutters = 10,
		/obj/item/wrench = 40,
		/obj/item/relic = 35,
		/obj/item/weaponcrafting/revolverbarrel = 3,
		/obj/item/weaponcrafting/revolverbarrel/steel = 2,
		/obj/item/ammo_box/magazine/internal/cylinder/improvised/steel = 2,
		/obj/item/weaponcrafting/receiver = 2,
		/obj/item/clothing/gloves/knuckles = 1,
		/obj/item/clothing/shoes/color/brown = 30,
		/obj/item/seeds/ambrosia/deus = 10,
		/obj/item/seeds/ambrosia = 20,
		/obj/item/clothing/under/color/black = 30,
		/obj/item/stack/tape_roll = 10,
		/obj/item/storage/bag/plasticbag = 20,
		/obj/item/caution = 10,
		/obj/item/clothing/head/helmet/biker = 2,
		/obj/item/mod/construction/broken_core = 4,
		/obj/effect/spawner/random_spawners/mod/maint = 10,
		/obj/item/tripod/camera = 1,
		/obj/item/book/skill_manual/random = 4,
		/obj/item/craft_blueprints/sunglasses = 15,
		/obj/item/craft_blueprints/knifesurvival = 10,
		/obj/item/craft_blueprints/knifecombat = 7,
		/obj/item/craft_blueprints/multitoolindustrial = 10,
		/obj/item/craft_blueprints/pinkcuffs = 5,
		/obj/item/craft_blueprints/screwdriverpower = 10,
		/obj/item/craft_blueprints/binoculars = 10,
		////////////////CONTRABAND STUFF//////////////////
		/obj/item/grenade/clown_grenade = 3,
		/obj/item/seeds/ambrosia/cruciatus = 3,
		/obj/item/gun/projectile/automatic/pistol/aps/scarecrow = 1,
		/obj/item/ammo_box/magazine/m10mm = 4,
		/obj/item/implanter/fake_mindshield = 1,
		/obj/item/soap/syndie = 7,
		/obj/item/stack/tape_roll/thick = 7,
		/obj/item/gun/syringe/syndicate = 2,
		/obj/item/gun_module/muzzle/suppressor = 4,
		/obj/item/clothing/under/chameleon = 2,
		/obj/item/stamp/chameleon = 2,
		/obj/item/clothing/shoes/chameleon/noslip = 5,
		/obj/item/clothing/mask/chameleon = 2,
		/obj/item/dnascrambler = 1,
		/obj/item/storage/backpack/satchel_flat = 2,
		/obj/item/storage/toolbox/syndicate = 2,
		/obj/item/storage/backpack/duffel/syndie/surgery_fake = 2,
		/obj/item/storage/belt/military/traitor = 2,
		/obj/item/storage/box/syndie_kit/space = 2,
		/obj/item/multitool/ai_detect = 2,
		/obj/item/implanter/storage = 1,
		/obj/item/storage/box/syndie_kit/dangertray = 2,
		/obj/item/deck/cards/syndicate = 2,
		/obj/item/storage/secure/briefcase/syndie = 2,
		/obj/item/storage/fancy/cigarettes/cigpack_syndicate = 2,
		/obj/item/storage/pill_bottle/fakedeath = 2,
		/obj/item/storage/box/syndie_kit/mr_chang_technique = 1,
		/obj/item/clothing/glasses/chameleon/meson = 7,
		/obj/item/book/skill_manual/combat/random = 3,
		/obj/item/craft_blueprints/bombplet = 1,
		"" = 70,
	)

/obj/effect/spawner/lootdrop/maintenance/spawn_loot()
	if(HAS_TRAIT(SSstation, STATION_TRAIT_EMPTY_MAINT))
		return
	if(HAS_TRAIT(SSstation, STATION_TRAIT_FILLED_MAINT))
		lootcount = FLOOR(lootcount * 1.5, 1)
	return ..()

/obj/effect/spawner/lootdrop/maintenance/double
	icon_state = "x2"
	lootcount = 2

/obj/effect/spawner/lootdrop/maintenance/tripple
	icon_state = "x3"
	lootcount = 3

/obj/effect/spawner/lootdrop/trade_sol/
	name = "trader item spawner"
	lootcount = 6
	color = "#00FFFF"

//У нас не используется
/obj/effect/spawner/lootdrop/trade_sol/civ
	name = "1. Civilian gear"
	loot = list(
		// General utility gear
		/obj/item/storage/belt/utility/full/multitool = 150,
		/obj/item/clothing/gloves/combat = 100,
		/obj/item/clothing/glasses/welding = 50,
		/obj/item/reagent_containers/spray/cleaner = 100,
		/obj/item/clothing/shoes/magboots = 50,
		/obj/item/soap = 50,
		/obj/item/clothing/under/syndicate/combat = 50,
		/obj/item/soap/syndie = 50,
		/obj/item/lighter/zippo/gonzofist = 50,
		/obj/item/stack/nanopaste = 50,
		/obj/item/clothing/under/psyjump = 50,
		/obj/item/immortality_talisman = 50,
		/obj/item/grenade/clusterbuster/smoke = 50,
		/obj/item/clothing/mask/holo_cigar = 50,
	)

/obj/effect/spawner/lootdrop/trade_sol/serv
	name = "1. Service gear"
	lootcount = 8
	loot = list(
		/obj/item/storage/box/beakers/bluespace = 50,
		/obj/item/storage/box/monkeycubes = 100,
		/obj/item/storage/box/stockparts/deluxe = 50,
		/obj/item/storage/box/rndboards = 50,
		/obj/item/reagent_containers/spray/cleaner = 50,
		/obj/item/soap = 50,
		/obj/item/clothing/under/syndicate/combat = 50,
		/obj/item/soap/syndie = 50,
		/obj/item/lighter/zippo/gonzofist = 50,
		/obj/item/clothing/under/psyjump = 50,
		/obj/item/immortality_talisman = 50,
		/obj/item/t_scanner/adv_mining_scanner = 50,
		/obj/item/storage/box/bartender_rare_ingredients_kit = 50,
		/obj/item/storage/box/chef_rare_ingredients_kit = 50,
		/obj/item/grenade/clusterbuster/cleaner = 50,
		/obj/item/mining_voucher = 50,
		/obj/item/gun/energy/kinetic_accelerator/experimental = 50,
		/obj/item/borg/upgrade/modkit/aoe/turfs/andmobs = 50,
		/obj/item/seeds/random/labelled = 150,
		/obj/item/grenade/clusterbuster/honk = 50,
		/obj/item/bikehorn/golden = 50,
	)

/obj/effect/spawner/lootdrop/trade_sol/minerals
	name = "2. Minerals"
	loot = list(
		// Common stuff you get from mining which isn't already present on the station
		// Note that plasma and derived hybrid materials are NOT included in this list because plasma is the trader's objective!
		/obj/item/stack/sheet/mineral/silver = 50,
		/obj/item/stack/sheet/mineral/gold = 50,
		/obj/item/stack/sheet/mineral/uranium = 50,
		/obj/item/stack/sheet/mineral/diamond = 50,
		/obj/item/stack/sheet/mineral/titanium = 50,
		/obj/item/stack/sheet/plasteel = 50,
		// Hybrid stuff you could in theory get from mining
		/obj/item/stack/sheet/titaniumglass = 50,
		// Rare stuff you can't get from mining
		/obj/item/stack/sheet/mineral/tranquillite = 50,
		/obj/item/stack/sheet/mineral/bananium = 50,
		/obj/item/stack/sheet/wood = 50,
		/obj/item/stack/sheet/plastic = 50,
		/obj/item/stack/sheet/mineral/sandstone = 50,
	)

/obj/effect/spawner/lootdrop/trade_sol/minerals/Initialize(mapload)
	while(lootcount)
		var/lootspawn = pickweight(loot)
		var/obj/item/stack/sheet/S = new lootspawn(get_turf(src))
		S.amount = 25
		lootcount--
	. = ..()

/obj/effect/spawner/lootdrop/trade_sol/donksoft
	name = "3. Donksoft gear"
	lootcount = 8
	loot = list(
		/obj/item/gun/projectile/automatic/smg/c20r/toy = 150,
		/obj/item/gun/projectile/automatic/l6_saw/toy = 100,
		/obj/item/gun/projectile/automatic/toy/pistol = 200,
		/obj/item/gun/projectile/automatic/toy/pistol/enforcer/riot = 100,
		/obj/item/gun/projectile/shotgun/toy = 100,
		/obj/item/gun/projectile/shotgun/toy/crossbow = 100,
		/obj/item/gun/projectile/shotgun/toy/tommygun = 100,
		/obj/item/gun/projectile/automatic/sniper_rifle/toy = 100,
		/obj/item/ammo_box/foambox/sniper = 50,
		/obj/item/ammo_box/foambox = 150,
		/obj/item/ammo_box/foambox/riot = 100,
		/obj/item/ammo_box/foambox/sniper/riot = 50,
		/obj/item/twohanded/toy/chainsaw = 50,
		/obj/item/twohanded/dualsaber/toy = 50,
	)

/obj/effect/spawner/lootdrop/trade_sol/sci
	name = "4. Science gear"
	lootcount = 8
	loot = list(
		/obj/item/mmi/robotic_brain = 50,
		/obj/item/assembly/signaler/core/tier2 = 50,
		/obj/item/mecha_parts/mecha_equipment/weapon/energy/xray = 50,
		/obj/item/mecha_parts/mecha_equipment/teleporter/precise = 50,
		/obj/item/autoimplanter/old = 50,
		/obj/item/paper/researchnotes = 100,
		/obj/item/slimepotion/clothing/fireproof = 50,
		/obj/item/slimepotion/speed = 50,
		/obj/item/slimepotion/enhancer = 50,
		/obj/item/slimepotion/slime/mutator = 50,
		/obj/item/slimepotion/transference = 50,
		/obj/item/slimepotion/slime/steroid = 50,
		/obj/item/slimepotion/slime/stabilizer = 50,
		/obj/item/slimepotion/slime/docility = 50,
		/obj/item/slime_extract/bluespace = 50,
		/obj/item/slime_extract/adamantine = 50,
		/obj/item/slime_extract/rainbow = 50,
		/obj/item/slime_extract/sepia = 50,
		/obj/item/assembly/signaler/core/vortex/tier2 = 50,
		/obj/item/assembly/signaler/core/bluespace/tier2 = 50,
		/obj/item/assembly/signaler/core/energetic/tier2 = 50,
		/obj/item/assembly/signaler/core/gravitational/tier2 = 50,
		/obj/item/assembly/signaler/core/atmospheric/tier2 = 50,
		/obj/item/t_scanner/science = 50,
		/obj/item/mod/construction/plating/research = 25,
		/obj/item/t_scanner/experimental = 5,
	)

/obj/effect/spawner/lootdrop/trade_sol/med
	name = "5. Medical gear"
	lootcount = 8
	loot = list(
		/obj/item/storage/fancy/cigarettes/cigpack_med = 50,
		/obj/item/stack/nanopaste = 50,
		/obj/item/storage/pill_bottle/random_meds/labelled = 50,
		/obj/item/reagent_containers/cup/bottle/reagent/omnizine = 50,
		/obj/item/reagent_containers/cup/bottle/reagent/strange_reagent = 50,
		/obj/item/scalpel/laser/manager = 50,
		/obj/item/organ/internal/heart/gland/ventcrawling = 50,
		/obj/item/organ/internal/heart/gland/heals = 50,
		/obj/item/dnainjector/regenerate = 50,
		/obj/item/dnainjector/nobreath = 50,
		/obj/item/dnainjector/telemut = 50,
		/obj/item/reagent_containers/cup/bottle/regeneration = 50,
		/obj/item/reagent_containers/cup/bottle/sensory_restoration = 50,
		/obj/item/autopsy_scanner = 50,
		/obj/item/organ/internal/cyberimp/eyes/hud/medical = 50,
		/obj/item/gun/medbeam = 50,
		/obj/item/reagent_containers/applicator/dual/syndi = 50,
		/obj/item/reagent_containers/cup/bottle/retrovirus = 50,
		/obj/item/reagent_containers/cup/bottle/reagent/strange_reagent = 50,
		/obj/item/reagent_containers/cup/bottle/tuberculosiscure = 50,
		/obj/item/reagent_containers/cup/bottle/gbs = 50,
		/obj/item/mod/construction/plating/rescue = 25,
		/obj/item/bodyanalyzer/advanced = 50,
		/obj/item/organ/internal/cyberimp/arm/surgery = 50,
		/obj/item/organ/internal/cyberimp/arm/janitorial = 50,
		/obj/item/organ/internal/cyberimp/arm/advmop = 50,
		/obj/item/organ/internal/cyberimp/mouth/breathing_tube = 50,
		/obj/item/organ/internal/cyberimp/arm/medibeam = 5,
	)

/obj/effect/spawner/lootdrop/trade_sol/sec
	name = "6. Security gear"
	lootcount = 10
	loot = list(
		/obj/item/clothing/gloves/combat = 50,
		/obj/item/grenade/clusterbuster/smoke = 50,
		/obj/item/clothing/suit/armor/laserproof = 50,
		/obj/item/clothing/suit/armor/vest/combat = 150,
		/obj/item/kitchen/knife/combat = 150,
		/obj/item/fluff/desolate_baton_kit = 50,
		/obj/item/storage/belt/military/assault = 150,
		/obj/item/clothing/mask/gas/sechailer/swat = 100,
		/obj/item/clothing/suit/space/swat = 100,
		/obj/item/clothing/glasses/thermal = 50,
		/obj/item/storage/box/enforcer_rubber = 100,
		/obj/item/storage/box/enforcer_lethal = 50,
		/obj/item/melee/baton/telescopic = 100,
		/obj/item/gun/projectile/shotgun/automatic/combat = 150,
		/obj/item/gun/projectile/shotgun/automatic/dual_tube = 100,
		/obj/item/ammo_box/shotgun/buck = 150,
		/obj/item/ammo_box/speedloader/shotgun/buck = 100,
		/obj/item/grenade/clusterbuster = 100,
		/obj/item/grenade/clusterbuster/teargas = 50,
		/obj/item/mod/construction/plating/safeguard_mk_one = 25,
		/obj/item/mod/construction/plating/safeguard_mk_two = 25,
		/obj/item/mod/module/power_kick = 50,
		/obj/item/grenade/clusterbuster/n2o = 50,
		/obj/item/organ/internal/cyberimp/brain/anti_stun = 50,
		/obj/item/organ/internal/cyberimp/brain/anti_sleep = 50,
		/obj/item/organ/internal/cyberimp/brain/anti_drop = 50,
		/obj/item/organ/internal/cyberimp/arm/razorwire = 30,
		/obj/item/organ/internal/cyberimp/arm/shell_launcher = 30,
		/obj/item/organ/internal/cyberimp/arm/telebaton = 25,
		/obj/item/organ/internal/cyberimp/arm/flash = 50,
		/obj/item/organ/internal/cyberimp/arm/esword = 10,
		/obj/item/organ/internal/cyberimp/arm/gun/laser = 10,
	)

/obj/effect/spawner/lootdrop/trade_sol/eng
	name = "7. Eng gear"
	lootcount = 8
	loot = list(
		/obj/item/pickaxe/drill/jackhammer = 50,
		/obj/item/storage/belt/utility/chief/full = 50,
		/obj/item/clothing/glasses/welding = 50,
		/obj/item/storage/belt/utility/full/multitool = 50,
		/obj/item/clothing/shoes/magboots = 50,
		/obj/item/rcd/combat = 50,
		/obj/item/rpd/bluespace = 50,
		/obj/item/storage/backpack/holding = 50,
		/obj/item/clothing/glasses/meson/night = 50,
		/obj/item/clothing/glasses/material = 50,
		/obj/item/grenade/clusterbuster/metalfoam = 50,
		/obj/item/crowbar/power = 50,
		/obj/item/screwdriver/power = 50,
		/obj/item/organ/internal/cyberimp/arm/toolset = 50,
		/obj/item/organ/internal/cyberimp/arm/toolset_abductor = 30,
		/obj/item/t_scanner/advanced = 50,
		/obj/item/mod/construction/plating/advanced = 25,
		/obj/item/borg/upgrade/abductor_engi = 50,
	)

/obj/effect/spawner/lootdrop/trade_sol/largeitem
	name = "8. Largeitem"
	lootcount = 1
	loot = list(
		/obj/machinery/floodlight = 50,
		/obj/machinery/jukebox/disco = 50,
		/obj/mecha/combat/durand/old = 50,
		/obj/machinery/snow_machine = 50,
	)

/obj/effect/spawner/lootdrop/trade_sol/vehicle
	name = "9. Vehicle"
	loot = list(
		/obj/vehicle/ridden/motorcycle = 50,
		/obj/vehicle/ridden/snowmobile/key = 50,
		/obj/vehicle/ridden/snowmobile/blue/key = 50,
		/obj/vehicle/ridden/speedbike/red = 50,
		/obj/vehicle/ridden/speedbike = 50,
	)

/obj/effect/spawner/lootdrop/trade_sol/vehicle/Initialize(mapload)
	while(lootcount)
		var/lootspawn = pickweight(loot)
		var/obj/vehicle/V = new lootspawn(get_turf(src))
		if(V.key_type)
			V.inserted_key = new V.key_type(V)
		lootcount--
	. = ..()

/obj/effect/spawner/lootdrop/three_course_meal
	name = "three course meal spawner"
	lootcount = 3
	lootdoubles = FALSE
	var/soups = list(
		/obj/item/reagent_containers/food/snacks/soup/beetsoup,
		/obj/item/reagent_containers/food/snacks/soup/stew,
		/obj/item/reagent_containers/food/snacks/soup/hotchili,
		/obj/item/reagent_containers/food/snacks/soup/nettlesoup,
		/obj/item/reagent_containers/food/snacks/soup/meatballsoup,
	)
	var/salads = list(
		/obj/item/reagent_containers/food/snacks/herbsalad,
		/obj/item/reagent_containers/food/snacks/validsalad,
		/obj/item/reagent_containers/food/snacks/aesirsalad,
	)
	var/mains = list(
		/obj/item/reagent_containers/food/snacks/enchiladas,
		/obj/item/reagent_containers/food/snacks/soup/stewedsoymeat,
		/obj/item/reagent_containers/food/snacks/bigbiteburger,
		/obj/item/reagent_containers/food/snacks/superbiteburger,
	)

/obj/effect/spawner/lootdrop/three_course_meal/Initialize(mapload)
	loot = list(pick(soups) = 1,pick(salads) = 1,pick(mains) = 1)
	. = ..()

/obj/effect/spawner/lootdrop/officetoys
	icon_state = "office_toy"
	name = "Office desk toy spawner"
	loot = list(
		/obj/item/toy/desk/officetoy,
		/obj/item/toy/desk/dippingbird,
		/obj/item/toy/desk/newtoncradle,
		/obj/item/toy/desk/fan,
		/obj/item/hourglass,
	)

/obj/effect/spawner/lootdrop/marrow_weaver
	name = "40% marrow weaver spawner"
	icon = 'icons/mob/lavaland/lavaland_monsters.dmi'
	icon_state = "weaver"
	lootdoubles = FALSE
	loot = list(
		/mob/living/simple_animal/hostile/asteroid/marrowweaver = 40,
		/mob/living/simple_animal/hostile/asteroid/marrowweaver/frost = 20,
		"" = 40,
	)

/obj/effect/spawner/lootdrop/bouquet_spawner
	name = "50% bouquet spawner"
	icon_state = "bouquet"
	lootdoubles = FALSE
	loot = list(
		/obj/item/decorations/bouquets/random = 50,
		"" = 50,
	)
