/obj/structure/reagent_dispensers
	name = "Dispenser"
	desc = "..."
	icon = 'icons/obj/medicine/chemical_tanks.dmi'
	icon_state = "water_tank"
	density = TRUE
	pressure_resistance = 2*ONE_ATMOSPHERE
	container_type = DRAINABLE | AMOUNT_VISIBLE
	cares_about_temperature = TRUE
	/// In units, how much the dispenser can hold
	var/tank_volume = 1000
	/// The ID of the reagent that the dispenser uses
	var/reagent_id = /datum/reagent/water
	/// The last person to rig this fuel tank - Stored with the object. Only the last person matters for investigation
	var/lastrigger = ""
	/// If the dispenser is being blown up already. Used to avoid multiple boom calls due to itself exploding etc
	var/went_boom = FALSE
	/// is it climbable? some of our wall-mounted dispensers should not have this
	var/climbable = FALSE

/obj/structure/reagent_dispensers/ComponentInitialize()
	. = ..()
	if(!climbable)
		return
	AddElement(/datum/element/climbable, climb_time = 4 SECONDS, climb_stun = 4 SECONDS)
	AddElement(/datum/element/elevation, pixel_shift = 14)

/obj/structure/reagent_dispensers/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir)
	. = ..()
	if(. && obj_integrity > 0)
		if(tank_volume && (damage_flag == BULLET || damage_flag == LASER))
			boom(FALSE, TRUE)

/obj/structure/reagent_dispensers/attackby(obj/item/I, mob/user, params)
	if(I.is_refillable())
		return ATTACK_CHAIN_PROCEED //so we can refill them via their afterattack.
	return ..()

/obj/structure/reagent_dispensers/Initialize(mapload)
	. = ..()
	create_reagents(tank_volume)
	reagents.add_reagent(reagent_id, tank_volume)

/obj/structure/reagent_dispensers/temperature_expose(exposed_temperature, exposed_volume)
	..()
	for(var/i in 1 to 8)
		if(reagents)
			reagents.temperature_reagents(exposed_temperature)

/obj/structure/reagent_dispensers/proc/boom(rigtrigger = FALSE, log_attack = FALSE)
	if(went_boom)
		return
	went_boom = TRUE
	visible_message(span_danger("[src] ruptures!"))
	chem_splash(loc, 5, list(reagents))
	qdel(src)

/obj/structure/reagent_dispensers/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		if(!disassembled)
			boom(FALSE, TRUE)
	else
		qdel(src)

//Dispensers
/obj/structure/reagent_dispensers/watertank
	name = "water tank"
	desc = "A water tank."

/obj/structure/reagent_dispensers/watertank/high
	name = "high-capacity water tank"
	desc = "A highly-pressurized water tank made to hold gargantuan amounts of water.."
	icon_state = "water_high_tank" //I was gonna clean my room...
	tank_volume = 100000

/obj/structure/reagent_dispensers/holywatertank
	name = "holy water tank"
	desc = "Бак, заполненный святой водой."
	tank_volume = 3000
	reagent_id = /datum/reagent/holywater
	icon_state = "holywater_tank"

/obj/structure/reagent_dispensers/holywatertank/get_ru_names()
	return alist(
		NOMINATIVE = "бак святой воды",
		GENITIVE = "бака святой воды",
		DATIVE = "баку святой воды",
		ACCUSATIVE = "бак святой воды",
		INSTRUMENTAL = "баком святой воды",
		PREPOSITIONAL = "баке святой воды",
	)

/obj/structure/reagent_dispensers/oil
	name = "oil tank"
	desc = "Бак с маслом. Робототехники используют его для устранения утечек у КПБ и смазывания заржавевших деталей."
	gender = MALE
	icon_state = "oil_tank"
	reagent_id = /datum/reagent/oil
	tank_volume = 3000

/// Returns the six default Russian case forms.
/obj/structure/reagent_dispensers/oil/get_ru_names()
	return alist(
		NOMINATIVE = "бак с маслом",
		GENITIVE = "бака с маслом",
		DATIVE = "баку с маслом",
		ACCUSATIVE = "бак с маслом",
		INSTRUMENTAL = "баком с маслом",
		PREPOSITIONAL = "баке с маслом",
	)

/obj/structure/reagent_dispensers/fueltank
	name = "fuel tank"
	desc = "A tank full of industrial welding fuel. Do not consume."
	icon_state = "fuel_tank"
	reagent_id = /datum/reagent/fuel
	tank_volume = 4000
	var/icon/rigged_olay
	var/obj/item/assembly_holder/rig = null
	var/accepts_rig = TRUE

/obj/structure/reagent_dispensers/fueltank/Initialize(mapload)
	. = ..()
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/structure/reagent_dispensers/fueltank/Destroy()
	QDEL_NULL(rig)
	QDEL_NULL(rigged_olay)
	return ..()

/obj/structure/reagent_dispensers/fueltank/bullet_act(obj/projectile/P)
	var/will_explode = !QDELETED(src) && !P.nodamage && (P.damage_type == BURN || P.damage_type == BRUTE)

	if(will_explode) // Log here while you have the information needed
		add_attack_logs(P.firer, src, "shot with [P.name]", ATKLOG_FEW)
		investigate_log("[key_name_log(P.firer)] triggered a fueltank explosion with [P.name]", INVESTIGATE_BOMB)
	..()

/obj/structure/reagent_dispensers/fueltank/boom(rigtrigger = FALSE, log_attack = FALSE) // Prevent case where someone who rigged the tank is blamed for the explosion when the rig isn't what triggered the explosion
	if(rigtrigger) // If the explosion is triggered by an assembly holder
		add_attack_logs(lastrigger, src, "rigged fuel tank exploded", ATKLOG_FEW)
		investigate_log("A fueltank, last rigged by [lastrigger]", INVESTIGATE_BOMB)
	if(log_attack)
		add_attack_logs(usr, src, "blew up", ATKLOG_FEW)
	if(reagents)
		reagents.set_reagent_temp(1000) //uh-oh
	qdel(src)

/obj/structure/reagent_dispensers/fueltank/blob_act(obj/structure/blob/B)
	boom()

/obj/structure/reagent_dispensers/fueltank/ex_act()
	boom()

/obj/structure/reagent_dispensers/fueltank/fire_act(exposed_temperature, exposed_volume)
	..()
	boom()

/obj/structure/reagent_dispensers/fueltank/zap_act(power, zap_flags)
	. = ..() //extend the zap
	if(ZAP_OBJ_DAMAGE & zap_flags)
		boom()

/obj/structure/reagent_dispensers/fueltank/examine(mob/user)
	. = ..()
	if(get_dist(user, src) <= 2 && rig)
		. += span_notice("There is some kind of device rigged to the tank.")

/obj/structure/reagent_dispensers/fueltank/attack_hand()
	if(rig)
		usr.visible_message(span_notice("[usr] begins to detach [rig] from [src]."), span_notice("You begin to detach [rig] from [src]."))
		if(do_after(usr, 2 SECONDS, src))
			add_fingerprint(usr)
			usr.visible_message(span_notice("[usr] detaches [rig] from [src]."), span_notice("You detach [rig] from [src]."))
			rig.forceMove(get_turf(usr))
			rig = null
			lastrigger = null
			QDEL_NULL(rigged_olay)
			update_icon(UPDATE_OVERLAYS)

/obj/structure/reagent_dispensers/fueltank/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/weldingtool/sword))
		if(I.tool_enabled)
			boom(FALSE, TRUE)
			return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/assembly_holder))
		add_fingerprint(user)
		var/obj/item/assembly_holder/assembly = I
		if(!accepts_rig)
			to_chat(user, span_warning("The [name] is incompatible with [I]."))
			return ATTACK_CHAIN_PROCEED
		if(rig)
			to_chat(user, span_warning("There is another device in the way."))
			return ATTACK_CHAIN_PROCEED
		if(isigniter(assembly.a_left) && !isigniter(assembly.a_right))
			to_chat(user, span_warning("The [assembly.name] is incompatible with [src]."))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_warning("[user] starts rigging [assembly] to [src]."),
			span_notice("You start rigging [assembly] to [src]..."),
		)
		if(!do_after(user, 2 SECONDS, src, category = DA_CAT_TOOL) || rig || (isigniter(assembly.a_left) && !isigniter(assembly.a_right)))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(assembly, src))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_warning("[user] has rigged [assembly] to [src]."),
			span_notice("You have rigged [assembly] to [src]."),
		)
		add_attack_logs(user, src, "rigged fuel tank with [assembly.name] for explosion", ATKLOG_FEW)
		investigate_log("[key_name_log(user)] rigged [name] with [assembly.name] for explosion", INVESTIGATE_BOMB)
		lastrigger = "[key_name_log(user)]"
		rig = assembly
		rigged_olay = getFlatIcon(assembly)
		rigged_olay.Shift(NORTH, 1)
		rigged_olay.Shift(EAST, 6)
		update_icon(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/reagent_dispensers/fueltank/update_overlays()
	. = ..()
	if(rigged_olay)
		. += rigged_olay

/obj/structure/reagent_dispensers/fueltank/welder_act(mob/user, obj/item/I)
	. = TRUE
	if(!reagents.has_reagent(/datum/reagent/fuel))
		to_chat(user, span_warning("[src] is out of fuel!"))
		return
	if(I.tool_enabled && I.use_tool(src, user, volume = I.tool_volume)) //check it's enabled first to prevent duplicate messages when refuelling
		user.visible_message(span_danger("[user] catastrophically fails at refilling [user.p_their()] [I]!"), span_userdanger("That was stupid of you."))
		add_attack_logs(user, src, "hit with lit welder")
		investigate_log("[key_name(user)] triggered a fueltank explosion", INVESTIGATE_BOMB)
		boom()
	else
		I.refill(user, src, reagents.get_reagent_amount(/datum/reagent/fuel)) //Try dump all fuel into the welder

/obj/structure/reagent_dispensers/fueltank/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	. = ..()
	if(rig)
		rig.process_movement()

/obj/structure/reagent_dispensers/fueltank/HasProximity(atom/movable/AM)
	if(rig)
		rig.HasProximity(AM)

/obj/structure/reagent_dispensers/fueltank/proc/on_entered(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER

	if(rig)
		rig.assembly_crossed(arrived, old_loc)

/obj/structure/reagent_dispensers/fueltank/hear_talk(mob/living/M, list/message_pieces)
	. = ..()
	if(rig)
		rig.hear_talk(M, message_pieces)

/obj/structure/reagent_dispensers/fueltank/hear_message(mob/living/M, msg)
	. = ..()
	if(rig)
		rig.hear_message(M, msg)

/obj/structure/reagent_dispensers/fueltank/Bump(atom/bumped_atom)
	. = ..()
	if(. || !rig)
		return .
	rig.process_movement()

/obj/structure/reagent_dispensers/peppertank
	name = "pepper spray refiller"
	desc = "Contains condensed capsaicin for use in law \"enforcement.\""
	icon_state = "pepper_wall"
	anchored = TRUE
	density = FALSE
	reagent_id = /datum/reagent/consumable/condensedcapsaicin

/obj/structure/reagent_dispensers/water_cooler
	name = "liquid cooler"
	desc = "A machine that dispenses liquid to drink."
	icon_state = "water_cooler"
	anchored = TRUE
	tank_volume = 500
	var/paper_cups = 25 //Paper cups left from the cooler

/obj/structure/reagent_dispensers/water_cooler/examine(mob/user)
	. = ..()
	if(get_dist(user, src) <= 2)
		. += span_notice("There are [paper_cups ? paper_cups : "no"] paper cups left.")

/obj/structure/reagent_dispensers/water_cooler/attack_hand(mob/living/user)
	if(!paper_cups)
		to_chat(user, span_warning("There aren't any cups left!"))
		return
	add_fingerprint(user)
	user.visible_message(span_notice("[user] takes a cup from [src]."), span_notice("You take a paper cup from [src]."))
	var/obj/item/reagent_containers/cup/glass/sillycup/S = new(get_turf(src))
	user.put_in_hands(S, ignore_anim = FALSE)
	paper_cups--

/obj/structure/reagent_dispensers/water_cooler/wrench_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	default_unfasten_wrench(user, I, 40)

/obj/structure/reagent_dispensers/beerkeg
	name = "beer keg"
	desc = "Beer is liquid bread, it's good for you..."
	icon_state = "beer"
	reagent_id = /datum/reagent/consumable/ethanol/beer
	var/has_lid = TRUE

/obj/structure/reagent_dispensers/beerkeg/blob_act(obj/structure/blob/B)
	explosion(loc, devastation_range = 0, heavy_impact_range = 3, light_impact_range = 5, flash_range = 7, flame_range = 10, cause = "[src.name] got blobbed")
	if(!QDELETED(src))
		qdel(src)

/obj/structure/reagent_dispensers/beerkeg/proc/add_lid()
		container_type = DRAINABLE | AMOUNT_VISIBLE
		has_lid = TRUE

/obj/structure/reagent_dispensers/beerkeg/proc/remove_lid()
		container_type = REFILLABLE | AMOUNT_VISIBLE
		has_lid = FALSE

/obj/structure/reagent_dispensers/beerkeg/attack_hand(mob/user)
	add_fingerprint(user)
	if(has_lid)
		to_chat(usr, span_notice("You take the lid off [src]."))
		remove_lid()
	else
		to_chat(usr, span_notice("You put the lid on [src]."))
		add_lid()

/obj/structure/reagent_dispensers/beerkeg/nuke
	name = "Nanotrasen-brand nuclear fission explosive"
	desc = "One of the more successful achievements of the Nanotrasen Corporate Warfare Division, their nuclear fission explosives are renowned for being cheap \
	to produce and devestatingly effective. Signs explain that though this is just a model, every Nanotrasen station is equipped with one, just in case. \
	All Captains carefully guard the disk needed to detonate them - at least, the sign says they do. There seems to be a tap on the back."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "nuclearbomb0"

/obj/structure/reagent_dispensers/virusfood
	name = "virus food dispenser"
	desc = "A dispenser of low-potency virus mutagenic."
	icon_state = "virus_food_wall"
	anchored = TRUE
	density = FALSE
	reagent_id = /datum/reagent/consumable/virus_food

/obj/structure/reagent_dispensers/spacecleanertank
	name = "space cleaner refiller"
	desc = "Refills space cleaner bottles."
	icon_state = "cleaner_wall"
	anchored = TRUE
	density = FALSE
	tank_volume = 5000
	reagent_id = /datum/reagent/space_cleaner

/obj/structure/reagent_dispensers/fueltank/chem
	icon_state = "fuel_wall"
	anchored = TRUE
	density = FALSE
	accepts_rig = 0
	tank_volume = 1000
