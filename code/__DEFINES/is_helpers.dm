// simple is_type and similar inline helpers
#define in_range(source, user) (get_dist(source, user) <= 1 && (get_step(source, 0)?:z) == (get_step(user, 0)?:z))

/// Within given range, but not counting z-levels
#define IN_GIVEN_RANGE(source, other, given_range) (get_dist(source, other) <= given_range && (get_step(source, 0)?:z) == (get_step(other, 0)?:z))

/// Checks if potential_weakref is a weakref of thing.
#define IS_WEAKREF_OF(thing, potential_weakref) (isdatum(thing) && !isnull(potential_weakref) && thing.weak_reference == potential_weakref)

// Atoms
#define isatom(A) (isloc(A))

#define isdatum(thing) (istype(thing, /datum))

#define is_screen_atom(A) istype(A, /atom/movable/screen)

#define isweakref(D) (istype(D, /datum/weakref))

#define isimage(thing) (istype(thing, /image))

GLOBAL_VAR_INIT(magic_appearance_detecting_image, new /image) // appearances are awful to detect safely, but this seems to be the best way ~ninjanomnom
#define isappearance(thing) (!isimage(thing) && !ispath(thing) && istype(GLOB.magic_appearance_detecting_image, thing))

// The filters list has the same ref type id as a filter, but isnt one and also isnt a list, so we have to check if the thing has Cut() instead
GLOBAL_VAR_INIT(refid_filter, TYPEID(filter(type="angular_blur")))
#define isfilter(thing) (!hascall(thing, "Cut") && TYPEID(thing) == GLOB.refid_filter)

#define isgenerator(A) (istype(A, /generator))

#define isalist(A) (istype(A, /alist))

// Mobs

#define ismegafauna(A) istype(A, /mob/living/simple_animal/hostile/megafauna)

#define isliving(A) (istype(A, /mob/living))

#define isbrain(A) (istype(A, /mob/living/carbon/brain))

// basic mobs
#define isbasicmob(A) (istype(A, /mob/living/basic))

// Carbon mobs
#define iscarbon(A) (istype(A, /mob/living/carbon))

#define ishuman(A) (istype(A, /mob/living/carbon/human))

#define isdummy(A) (istype(A, /mob/living/carbon/human/dummy))

#define isalien(A) (istype(A, /mob/living/carbon/alien))

#define isdevil(A) (istype(A, /mob/living/carbon/true_devil))

#define isascendeddevil(A) (istype(A, /mob/living/carbon/true_devil/ascended))

#define iskrampus(A) (istype(A, /mob/living/carbon/true_devil/krampus))

#define islarva(A) (istype(A, /mob/living/carbon/alien/larva))

#define isalienadult(A) (istype(A, /mob/living/carbon/alien/humanoid))

#define isalienhunter(A) (istype(A, /mob/living/carbon/alien/humanoid/hunter))

#define isaliensentinel(A) (istype(A, /mob/living/carbon/alien/humanoid/sentinel))

#define isalienqueen(A) (istype(A, /mob/living/carbon/alien/humanoid/queen))
#define isfacehugger(A) (istype(A, /mob/living/simple_animal/hostile/facehugger))
#define isfacehugger_mask(A) (istype(A, /obj/item/clothing/mask/facehugger) && !istype(A, /obj/item/clothing/mask/facehugger/toy))

// Simple animals
#define is_simple_animal(A) (istype(A, /mob/living/simple_animal))

#define is_lavaland_fauna(A) (istype(A, /mob/living/simple_animal/hostile/asteroid))

#define isshade(A) (istype(A, /mob/living/simple_animal/shade))

#define isconstruct(A) (istype(A, /mob/living/simple_animal/hostile/construct))

#define isslime(A) (istype(A, /mob/living/simple_animal/slime))

#define ispulsedemon(A) (istype(A, /mob/living/simple_animal/demon/pulse_demon))

#define isvampireanimal(A) (istype(A, /mob/living/simple_animal/hostile/vampire))

#define isbingle(A) (istype(A, /mob/living/simple_animal/hostile/bingle))

#define is_binglelord(A) (istype(A, /mob/living/simple_animal/hostile/bingle/lord))

// Objects
#define isobj(A) (istype(A, /obj)) //override the byond proc because it returns true on children of /atom/movable that aren't objs

#define isitem(A) (istype(A, /obj/item))

#define isstack(A) (istype(A, /obj/item/stack))

#define isstorage(A) (istype(A, /obj/item/storage))

#define isgrenade(A) (istype(A, /obj/item/grenade))

#define islandmine(A) (istype(A, /obj/effect/mine))

#define iscrayon(A) (istype(A, /obj/item/toy/crayon))

#define issoap(A) (istype(A, /obj/item/soap))

#define issupplypod(A) (istype(A, /obj/structure/closet/supplypod))

#define iscloset(A) (istype(A, /obj/structure/closet))

#define ismortarcasing(A) (istype(A, /obj/item/mortar_shell))

#define isammocasing(A) (istype(A, /obj/item/ammo_casing))

#define isammobox(A) (istype(A, /obj/item/ammo_box))

#define ismachinery(A) (istype(A, /obj/machinery))

#define isapc(A) (istype(A, /obj/machinery/power/apc))

#define ismecha(A) (istype(A, /obj/mecha))

#define isvampirecoffin(A) (istype(A, /obj/structure/closet/coffin/vampire))

#define isspacepod(A) (istype(A, /obj/spacepod))

#define iseffect(A) (istype(A, /obj/effect))

#define isvehicle(A) (istype(A, /obj/vehicle))

#define isprojectile(A) (istype(A, /obj/projectile))

#define isgun(A) (istype(A, /obj/item/gun))

#define isenergygun(A) (istype(A, /obj/item/gun/energy))

#define isspeedloader(A) (istype(A, /obj/item/ammo_box/speedloader))

#define is_energygun(A) (istype(A, /obj/item/gun/energy))

#define is_projectilegun(A) (istype(A, /obj/item/gun/projectile))

#define is_swarmerprojectile(A) (istype(A, /obj/projectile/beam/disabler/swarmer))

#define isbaton(A) (istype(A, /obj/item/melee/baton))

#define is_pen(W) (istype(W, /obj/item/pen))

#define is_pda(W) (istype(W, /obj/item/pda))

#define is_id_card(W) (istype(W, /obj/item/card/id))

#define isradio(A) (istype(A, /obj/item/radio))

#define isflower(A) (istype(A, /obj/item/twohanded/required/kirbyplants))

#define isclothing(A) (istype(A, /obj/item/clothing))

#define is_internal_organ(A) (istype(A, /obj/item/organ/internal))
#define is_internal_organ_brain(A) (istype(A, /obj/item/organ/internal/brain))

#define is_organ(A) (istype(A, /obj/item/organ))

#define isbluespacecrystal(A) (istype(A, /obj/item/stack/ore/bluespace_crystal))

#define issyringe(A) (istype(A, /obj/item/reagent_containers/syringe))

#define iscup(A) (istype(A, /obj/item/reagent_containers/cup))

#define is_spectercell(A) (istype(A, /obj/item/weapon_cell/specter))

#define is_energy_gun_cell(A) (istype(A, /obj/item/weapon_cell/energy_gun))

#define is_cash(A) (istype(A, /obj/item/coin) || istype(A, /obj/item/stack/spacecash))

#define isvoxcash(W) (istype(W, /obj/item/stack/vox_cash))

#define is_door(A) (istype(A, /obj/machinery/door))

#define is_airlock(A) (istype(A, /obj/machinery/door/airlock))

#define is_camera(A) (istype(A, /obj/item/camera))

#define is_module_circuit(A) (istype(A, /obj/item/circuit_component/module))

#define is_integrated_circuit(A) (istype(A, /obj/item/integrated_circuit))

#define is_circuit(A) (is_module_circuit(A) || is_integrated_circuit(A))

#define is_circuit_component(A) (istype(A, /obj/item/circuit_component))

#define is_circuit_multitool(A) (istype(A, /obj/item/multitool/circuit))

#define is_bci(A) (istype(A, /obj/item/organ/internal/cyberimp/brain/bci))

#define is_module_output(A) (istype(A, /obj/item/circuit_component/module_output))

#define is_module_input(A) (istype(A, /obj/item/circuit_component/module_input))

#define is_mmi(A) (istype(A, /obj/item/mmi))

#define isdisposalunit(A) (istype(A, /obj/machinery/disposal))

#define is_syndi_camera_bug(A) (istype(A, /obj/item/camera_bug/syndicate))

#define is_laser_modification_case(A) (istype(A, /obj/item/laser_modification_case))

#define issmartfridge(A) (istype(A, /obj/machinery/smartfridge))

GLOBAL_LIST_INIT(pointed_types, typecacheof(list(
	/obj/item/pen,
	/obj/item/screwdriver,
	/obj/item/reagent_containers/syringe,
	/obj/item/kitchen/utensil/fork,
)))

#define is_pointed(W) (is_type_in_typecache(W, GLOB.pointed_types))

/// For objects that should embed, but make no sense being sharp or is_pointed e.g: rods
GLOBAL_LIST_INIT(can_embed_types, typecacheof(list(
	/obj/item/stack/rods,
	/obj/item/pipe,
)))

#define can_embed(item) (item?.sharp || is_pointed(item) || is_type_in_typecache(item, GLOB.can_embed_types))

GLOBAL_LIST_INIT(glass_sheet_types, typecacheof(list(
	/obj/item/stack/sheet/glass,
	/obj/item/stack/sheet/rglass,
	/obj/item/stack/sheet/plasmaglass,
	/obj/item/stack/sheet/plasmarglass,
	/obj/item/stack/sheet/titaniumglass,
	/obj/item/stack/sheet/plastitaniumglass,
	/obj/item/stack/sheet/abductorglass,
)))

#define is_glass_sheet(O) (is_type_in_typecache(O, GLOB.glass_sheet_types))

// Assembly
#define isassembly(O) (istype(O, /obj/item/assembly))
#define isigniter(O) (istype(O, /obj/item/assembly/igniter))
#define isinfared(O) (istype(O, /obj/item/assembly/infra))
#define isprox(O) (istype(O, /obj/item/assembly/prox_sensor))
#define issignaler(O) (istype(O, /obj/item/assembly/signaler))
#define istimer(O) (istype(O, /obj/item/assembly/timer))
#define iscoret1(O) (istype(O, /obj/item/assembly/signaler/core) && O.tier == 1)
#define iscoret2(O) (istype(O, /obj/item/assembly/signaler/core) && O.tier == 2)
#define iscoret3(O) (istype(O, /obj/item/assembly/signaler/core) && O.tier == 3)
#define iscell(O) (istype(O, /obj/item/stock_parts/cell)) // Not assembly, but neaely.

#define iscyborgmobilitymodule(O) (istype(O, /obj/item/borg/destroyer/mobility))

//Turfs
#define issimulatedturf(A) (istype(A, /turf/simulated))

#define isspaceturf(A) (istype(A, /turf/space))

#define isnearstation(A) (istype(A, /area/space/nearstation))

#define iscordon(A) (istype(A, /turf/cordon))

#define isopenspaceturf(A) (istype(A, /turf/simulated/openspace) || istype(A, /turf/space/openspace))

#define istransparentturf(A) (HAS_TRAIT(A, TURF_Z_TRANSPARENT_TRAIT))

#define is_space_or_openspace(A) (isopenspaceturf(A) || isspaceturf(A))

#define isfloorturf(A) (istype(A, /turf/simulated/floor))

#define isplasteelfloor(A) (istype(A, /turf/simulated/floor/plasteel))

#define iswallturf(A) (istype(A, /turf/simulated/wall))

#define isreinforcedwallturf(A) (istype(A, /turf/simulated/wall/r_wall))

#define ismineralturf(A) (istype(A, /turf/simulated/mineral))

#define islava(A) (istype(A, /turf/simulated/floor/lava))

#define ischasm(A) (istype(A, /turf/simulated/floor/chasm))

#define issingularity(atom) (istype(atom, /obj/singularity))

/// Not really closed, but the meaning is the same.
#define isclosedturf(A) (iswallturf(A) || ismineralturf(A))

//Structures
#define isstructure(A) (istype(A, /obj/structure))
#define istable(A) (istype(A, /obj/structure/table))

// Misc
#define isclient(A) (istype(A, /client))

#define ispill(A) (istype(A, /obj/item/reagent_containers/food/pill))

#define isthrowingmatart(A) (istype(A, /datum/martial_art/throwing))

// Modsuits
#define ismodcontrol(A) istype(A, /obj/item/mod/control)

#define ismodstorage(A) istype(A, /obj/item/storage/backpack/modstorage)

#define ismodhelmet(A) istype(A, /obj/item/clothing/head/mod)

#define ismodgloves(A) istype(A, /obj/item/clothing/gloves/mod)

#define ismodshoes(A) istype(A, /obj/item/clothing/shoes/mod)

#define ismodchestplate(A) istype(A, /obj/item/clothing/suit/mod)

#define ismodcore(A) istype(A, /obj/item/mod/core)

GLOBAL_LIST_INIT(turfs_without_ground, typecacheof(list(
	/turf/simulated/floor/beach/water,
	/turf/simulated/floor/chasm,
	/turf/simulated/floor/lava,
	/turf/simulated/openspace,
	/turf/space,
	/turf/space/openspace,
)))

#define isgroundlessturf(A) (is_type_in_typecache(A, GLOB.turfs_without_ground))

#define is_ventcrawler(A) (HAS_TRAIT(A, TRAIT_VENTCRAWLER_NUDE) || HAS_TRAIT(A, TRAIT_VENTCRAWLER_ALWAYS) || HAS_TRAIT(A, TRAIT_VENTCRAWLER_ITEM_BASED) || HAS_TRAIT(A, TRAIT_VENTCRAWLER_ALIEN))

#define is_multi_tile_object(atom) (atom.bound_width > ICON_SIZE_X || atom.bound_height > ICON_SIZE_Y)

#define is_light(A) (istype(A, /atom/movable/lighting_object))

#define ischest(A) (istype(A, /obj/item/organ/external/chest))

#define isgroin(A) (istype(A, /obj/item/organ/external/groin))

#define ishead(A) (istype(A, /obj/item/organ/external/head))

/// in some situations we can't rely on dynamic typing and use if(statement)
#define istrue(statement) (statement == TRUE)

#define isbeachwater(A) (istype(A, /turf/simulated/floor/beach/water))
#define isbeachwater_i(A) (istype(A, /turf/simulated/floor/indestructible/beach/water))

#define isanimal(A) (istype(A, /mob/living/simple_animal) || istype(A, /mob/living/basic))
#define iscat(A) (istype(A, /mob/living/simple_animal/pet/cat))
#define isdog(A) (istype(A, /mob/living/simple_animal/pet/dog))
#define iscorgi(A) (istype(A, /mob/living/simple_animal/pet/dog/corgi))
#define ismouse(A) (istype(A, /mob/living/simple_animal/mouse))
#define isbot(A) (istype(A, /mob/living/simple_animal/bot))
#define isswarmer(A) (istype(A, /mob/living/simple_animal/hostile/swarmer))
#define is_basicswarmer(A) (istype(A, /mob/living/simple_animal/hostile/swarmer/basic))
#define is_roverswarmer(A) (istype(A, /mob/living/simple_animal/hostile/swarmer/rover))
#define is_builderswarmer(A) (istype(A, /mob/living/simple_animal/hostile/swarmer/builder))
#define isguardian(A) (istype(A, /mob/living/simple_animal/hostile/guardian))
#define isnymph(A) (istype(A, /mob/living/simple_animal/diona))
#define ishostile(A) (istype(A, /mob/living/simple_animal/hostile))
#define isterrorspider(A) (istype(A, /mob/living/simple_animal/hostile/poison/terror_spider))
#define isslaughterdemon(A) (istype(A, /mob/living/simple_animal/demon/slaughter))
#define isdemon(A) (istype(A, /mob/living/simple_animal/demon))
#define ismorph(A) (istype(A, /mob/living/simple_animal/hostile/morph))
#define isborer(A) (istype(A, /mob/living/simple_animal/borer))
#define isairmob(A) (istype(A, /mob/living/simple_animal/hostile/airmob))
#define isancientrobot(A) (istype(A, /mob/living/simple_animal/hostile/megafauna/ancient_robot))
#define isancientrobotleg(A) (istype(A, /mob/living/simple_animal/hostile/ancient_robot_leg))
#define ismarauder(A) (istype(A, /mob/living/simple_animal/hostile/clockwork/marauder))

#define issilicon(A) (istype(A, /mob/living/silicon))
#define isAI(A) (istype(A, /mob/living/silicon/ai))
#define isrobot(A) (istype(A, /mob/living/silicon/robot))
#define ispAI(A) (istype(A, /mob/living/silicon/pai))
#define isdrone(A) (istype(A, /mob/living/silicon/robot/drone))
#define iscogscarab(A) (istype(A, /mob/living/silicon/robot/cogscarab))

// For the tcomms monitor
#define ispathhuman(A) (ispath(A, /mob/living/carbon/human))
#define ispathbrain(A) (ispath(A, /mob/living/carbon/brain))
#define ispathslime(A) (ispath(A, /mob/living/simple_animal/slime))
#define ispathbot(A) (ispath(A, /mob/living/simple_animal/bot))
#define ispathsilicon(A) (ispath(A, /mob/living/silicon))
#define ispathanimal(A) (ispath(A, /mob/living/simple_animal))
#define is_circuit_drone(A) (istype(A, /mob/living/simple_animal/circuit_drone))

#define isAIEye(A) (istype(A, /mob/camera/aiEye))
#define isovermind(A) (istype(A, /mob/camera/blob))

#define isminion(A) (istype(A, /mob/living/simple_animal/hostile/blob_minion))
#define isblobbernaut(M) (istype((M), /mob/living/simple_animal/hostile/blob_minion/blobbernaut))

#define isdead(A) (istype(A, /mob/dead))

#define isobserver(A) (istype(A, /mob/dead/observer))

#define isnewplayer(A) (istype(A, /mob/new_player))

#define isexternalorgan(A) (istype(A, /obj/item/organ/external))

#define is_admin(user) (check_rights(R_ADMIN, FALSE, (user)) != 0)

#define is_developer(user) (check_rights(R_VIEWRUNTIMES, FALSE, user))

// Locations
#define is_ventcrawling(A) (istype(A.loc, /obj/machinery/atmospherics))
#define is_mecha_occupant(A) (istype(A.loc, /obj/mecha))

//Human sub-species
#define isshadowling(A) (is_species(A, /datum/species/shadow/ling))
#define isshadowlinglesser(A) (is_species(A, /datum/species/shadow/ling/lesser))
#define isabductor(A) (is_species(A, /datum/species/abductor))
#define isgolem(A) (is_species(A, /datum/species/golem))
#define ismonkey(A) (is_species(A, /datum/species/monkey))
#define isfarwa(A) (is_species(A, /datum/species/monkey/tajaran))
#define iswolpin(A) (is_species(A, /datum/species/monkey/vulpkanin))
#define isneara(A) (is_species(A, /datum/species/monkey/skrell))
#define isstok(A) (is_species(A, /datum/species/monkey/unathi))
#define isplasmaman(A) (is_species(A, /datum/species/plasmaman))
#define isshadowperson(A) (is_species(A, /datum/species/shadow))
#define isskeleton(A) (is_species(A, /datum/species/skeleton))
#define ishumanbasic(A) (is_species(A, /datum/species/human))
#define isunathi(A) (is_species(A, /datum/species/unathi))
#define isashwalker(A) (is_species(A, /datum/species/unathi/ashwalker))
#define isashwalkershaman(A) (is_species(A, /datum/species/unathi/ashwalker/shaman))
#define isdraconid(A) (is_species(A, /datum/species/unathi/draconid))
#define istajaran(A) (is_species(A, /datum/species/tajaran))
#define isvulpkanin(A) (is_species(A, /datum/species/vulpkanin))
#define isskrell(A) (is_species(A, /datum/species/skrell))
#define isvox(A) (is_species(A, /datum/species/vox))
#define isvoxarmalis(A) (is_species(A, /datum/species/vox/armalis))
#define iskidan(A) (is_species(A, /datum/species/kidan))
#define isslimeperson(A) (is_species(A, /datum/species/slime))
#define isnucleation(A) (is_species(A, /datum/species/nucleation))
#define isgrey(A) (is_species(A, /datum/species/grey))
#define isdiona(A) (is_species(A, /datum/species/diona))
#define ismachineperson(A) (is_species(A, /datum/species/machine))
#define isdrask(A) (is_species(A, /datum/species/drask))
#define iswryn(A) (is_species(A, /datum/species/wryn))
#define ismoth(A) (is_species(A, /datum/species/moth))

// Antag
#define IS_CHANGELING(A) (A?.mind?.has_antag_datum(/datum/antagonist/changeling))
#define IS_MINDFLAYER(A) (A?.mind?.has_antag_datum(/datum/antagonist/mindflayer))

#define is_esword(A) (istype(A, /obj/item/melee/energy/sword))
#define is_dualsaber(A) (istype(A, /obj/item/twohanded/dualsaber))

#define is_clown_job(job_type) (istype(job_type, /datum/job/service/clown))

#define iswelder(A) (istype(A, /obj/item/weldingtool))

#define iswirecutter(A) (istype(A, /obj/item/wirecutters))

#define ismultitool(A) (istype(A, /obj/item/multitool))

#define iswrench(A) (istype(A, /obj/item/wrench))

#define iscoil(A) (istype(A, /obj/item/stack/cable_coil))

#define ispowertool(A) (istype(A, /obj/item/crowbar/power) || istype(A, /obj/item/mecha_parts/mecha_equipment/medical/rescue_jaw))

#define is_surgery_tool(W) (istype(W, /obj/item) && (W.tool_behaviour in GLOB.surgery_tool_behaviors))

#define isspacearea(A) (istype(A, /area/space))

#define isrelic(A) (istype(A, /obj/item/relic))

#define is_window(A) (istype(A, /obj/structure/window))

#define ishandcuffs(A) (istype(A, /obj/item/restraints/handcuffs))

#define isstraightjacket(A) (istype(A, /obj/item/clothing/suit/straight_jacket))

#define isanomaly(A) (istype(A, /obj/effect/anomaly))
#define iscoreatmos(A) (istype(A, /obj/item/assembly/signaler/core/atmospheric))
#define iscorebluespace(A) (istype(A, /obj/item/assembly/signaler/core/bluespace))
#define iscoregrav(A) (istype(A, /obj/item/assembly/signaler/core/gravitational))
#define iscorevortex(A) (istype(A, /obj/item/assembly/signaler/core/vortex))
#define iscoreflux(A) (istype(A, /obj/item/assembly/signaler/core/energetic))
#define iscore(A) (istype(A, /obj/item/assembly/signaler/core))

#define is_job(A) (istype(A, /datum/job))
#define is_money_account(A) (istype(A, /datum/money_account))
#define isorgan(A) (istype(A, /obj/item/organ))

#define isaccessory(A) (istype(A, /obj/item/clothing/accessory))

#define is_cargo_shelf(A) (istype(A, /obj/structure/cargo_shelf))
#define is_crate(A) (istype(A, /obj/structure/closet/crate))

#define is_closet(A) (istype(A, /obj/structure/closet))
#define is_secure_closet(A) (istype(A, /obj/structure/closet/secure_closet))

#define is_area_nearby_station(checked_area) (istype(checked_area, /area/space) || istype(checked_area, /area/space/nearstation) || istype(checked_area, /area/centcom/asteroid))
#define is_area_shuttle(checked_area) (istype(checked_area, /area/shuttle))

#define is_reagent_container(O) (istype(O, /obj/item/reagent_containers))
#define is_reagent_dispenser(O) (istype(O, /obj/structure/reagent_dispensers))

#define is_mining_spear_core(A) (istype(A, /obj/item/mining_spear_core))

#define is_swarmer_object(A) (istype(A, /obj/structure/swarmer) || istype(A, /obj/machinery/porta_turret/swarmer))
