/obj/structure/blob/special/core
	name = "blob core"
	icon_state = "blank_blob"
	desc = "Огромная пульсирующая желтая масса."
	max_integrity = BLOB_CORE_MAX_HP
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 80, ACID = 90)
	explosion_block = 6
	explosion_vertical_block = 5
	point_return = BLOB_REFUND_CORE_COST
	fire_resist = BLOB_CORE_FIRE_RESIST
	health_regen = BLOB_CORE_HP_REGEN
	resistance_flags = LAVA_PROOF
	strong_reinforce_range = BLOB_CORE_STRONG_REINFORCE_RANGE
	claim_range = BLOB_CORE_CLAIM_RANGE
	pulse_range = BLOB_CORE_PULSE_RANGE
	expand_range = BLOB_CORE_EXPAND_RANGE
	ignore_syncmesh_share = TRUE
	COOLDOWN_DECLARE(overmind_get_delay)
	var/is_offspring = null
	var/selecting = 0

/obj/structure/blob/special/core/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/stationloving, FALSE, TRUE)

/obj/structure/blob/special/core/Initialize(mapload, client/new_overmind = null, offspring)
	GLOB.blob_cores += src
	AddElement(/datum/element/antagonist_critical_item, /datum/antagonist/blob_overmind)
	if(SSticker?.mode?.blob_stage >= BLOB_STAGE_FIRST)
		SSshuttle?.add_hostile_environment(src)
	START_PROCESSING(SSobj, src)
	GLOB.poi_list |= src
	update_blob() //so it atleast appears
	create_overmind(new_overmind)
	is_offspring = offspring
	if(overmind)
		overmind.blobstrain.on_gain()
		update_blob()
	return ..()

/obj/structure/blob/special/core/link_to_overmind(mob/camera/blob/owner_overmind)
	. = ..()
	owner_overmind.blob_core = src
	if(owner_overmind.mind)
		set_antagonist_critical_item_owner(src, owner_overmind.mind)

/obj/structure/blob/special/core/Destroy(force)
	GLOB.blob_cores -= src
	SSshuttle?.remove_hostile_environment(src)
	if(overmind)
		overmind.blob_core = null
		QDEL_NULL(overmind)
	SSticker?.mode?.blob_died()
	STOP_PROCESSING(SSobj, src)
	GLOB.poi_list.Remove(src)
	var/turf/core_location = get_turf(src)
	var/list/dirs = GLOB.alldirs
	for(var/atom/movable/atom as anything in contents)
		if(QDELETED(atom))
			continue
		atom.forceMove(core_location)
		atom.throw_at(get_edge_target_turf(src, pick(dirs)), 6, 5, src, TRUE, FALSE, null, 3)
	return ..()

/obj/structure/blob/special/core/scannerreport()
	return "Управляет расширением блоба, постепенно расширяется и поддерживает близлежащие споры и блобернаутов."

/obj/structure/blob/special/core/update_overlays()
	. = ..()
	var/mutable_appearance/blob_overlay = mutable_appearance('icons/mob/blob.dmi', "blob")
	if(overmind)
		blob_overlay.color = overmind.blobstrain.color
	. += blob_overlay
	. += mutable_appearance('icons/mob/blob.dmi', "blob_core_overlay")

/obj/structure/blob/special/core/update_icon()
	. = ..()
	color = null

/obj/structure/blob/special/core/ex_act(severity, target)
	var/damage = 10 * (severity + 1) //remember, the core takes half brute damage, so this is 20/15/10 damage based on severity
	take_damage(damage, BRUTE, BOMB, 0)
	return TRUE

/obj/structure/blob/special/core/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir, overmind_reagent_trigger = 1)
	. = ..()
	if(obj_integrity <= 0)
		return

	if(overmind) //we should have an overmind, but...
		overmind.update_health_hud()

/obj/structure/blob/special/core/RegenHealth()
	return // Don't regen, we handle it in Life()

/obj/structure/blob/special/core/process(seconds_per_tick)
	if(QDELETED(src))
		return
	if(!overmind)
		create_overmind()
	if(overmind)
		overmind.blobstrain.core_process()
		overmind.update_health_hud()
	pulse_area(overmind, claim_range, pulse_range, expand_range)
	reinforce_area(seconds_per_tick)
	..()

/obj/structure/blob/special/core/proc/create_overmind(client/new_overmind, override_delay)
	if(!COOLDOWN_FINISHED(src, overmind_get_delay) && !override_delay)
		return

	COOLDOWN_START(src, overmind_get_delay, 5 MINUTES)

	if(overmind && new_overmind)
		QDEL_NULL(overmind)

	if(new_overmind)
		complete_overmind(new_overmind)
	else
		INVOKE_ASYNC(src, PROC_REF(get_new_overmind))

/obj/structure/blob/special/core/proc/get_new_overmind()
	var/mob/candidate = null
	var/list/candidates = list()
	// sendit
	if(is_offspring)
		candidates = SSghost_spawns.poll_candidates("Вы хотите поиграть за потомка блоба?", ROLE_BLOB, TRUE, source = src)
	else
		candidates = SSghost_spawns.poll_candidates("Вы хотите поиграть за блоба?", ROLE_BLOB, TRUE, source = src)

	if(length(candidates))
		candidate = pick(candidates)

	complete_overmind(candidate?.client)

/obj/structure/blob/special/core/proc/complete_overmind(client/new_overmind)
	if(!new_overmind || QDELETED(src))
		return
	var/mob/camera/blob/blob_overmind = new(loc, src)
	blob_overmind.mind_initialize()
	blob_overmind.possess_by_player(new_overmind.key)
	link_to_overmind(blob_overmind)
	blob_overmind.is_offspring = is_offspring
	addtimer(CALLBACK(src, PROC_REF(add_datum_if_not_exist)), TIME_TO_ADD_OM_DATUM)
	log_game("[blob_overmind.key] has become Blob [is_offspring ? "offspring" : ""]")

/obj/structure/blob/special/core/proc/add_datum_if_not_exist()
	if(!overmind.mind.has_antag_datum(/datum/antagonist/blob_overmind))
		var/datum/antagonist/blob_overmind/overmind_datum = new
		overmind_datum.add_to_mode = TRUE
		overmind_datum.is_offspring = is_offspring
		if(overmind.blobstrain)
			overmind_datum.strain_ref = WEAKREF(overmind.blobstrain)
		overmind.mind.add_antag_datum(overmind_datum)

/obj/structure/blob/special/core/proc/lateblobtimer()
	addtimer(CALLBACK(src, PROC_REF(lateblobcheck)), 50)

/obj/structure/blob/special/core/proc/lateblobcheck()
	if(overmind)
		overmind.add_points(BLOB_BONUS_POINTS)
		if(!overmind.mind)
			log_debug("/obj/structure/blob/core/proc/lateblobcheck: Blob core lacks a overmind.mind.")
	else
		log_debug("/obj/structure/blob/core/proc/lateblobcheck: Blob core lacks an overmind.")

/obj/structure/blob/special/core/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer)
	if(overmind && is_station_level(new_turf?.z))
		overmind.forceMove(get_turf(src))
	return ..()
