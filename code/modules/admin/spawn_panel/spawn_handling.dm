/**
 * Handles spawning an atom. See the call examples for the proper spawn parameters fetching.
 */
/datum/spawnpanel/proc/spawn_atom(list/spawn_params, mob/user)
	if(!check_rights(R_SPAWN) || !spawn_params)
		return

	var/atom/atom_to_spawn = spawn_params["selected_atom"]

	if(!atom_to_spawn || (!ispath(atom_to_spawn, /obj) && !ispath(atom_to_spawn, /turf) && !ispath(atom_to_spawn, /mob)))
		to_chat(user, span_warning("Некорректный тип для спавна."), confidential = TRUE)
		return

	var/amount = clamp(text2num(spawn_params["atom_amount"]), 1, ADMIN_SPAWN_CAP)

	var/X = offset["X"] || 0
	var/Y = offset["Y"] || 0
	var/Z = offset["Z"] || 0

	var/atom_dir = text2num(spawn_params["atom_dir"]) || 1
	var/atom_name = sanitize(spawn_params["atom_name"])

	var/where_target_type = spawn_params["where_target_type"]
	var/atom/target = null

	if(where_target_type == WHERE_MOB_HAND || where_target_type == WHERE_TARGETED_MOB_HAND)
		target = (where_target_type == WHERE_TARGETED_MOB_HAND ? spawn_params["target"] : user)

		if(!target)
			to_chat(user, span_warning("Цель не выбрана."), confidential = TRUE)
			return

		if(!ismob(target))
			to_chat(user, span_warning("Выбранный объект не является мобом."), confidential = TRUE)
			return

		if(!iscarbon(target) && !isrobot(target))
			to_chat(user, span_warning("Создавать объекты в руках возможно только для карбонов (гуманоидных мобов) и роботов. Объект будет создан на полу под целью."), confidential = TRUE)
			where_target_type = WHERE_FLOOR_BELOW_MOB
			target = get_turf(target)
			if(!target)
				return

	else if(where_target_type == WHERE_MARKED_OBJECT || where_target_type == WHERE_IN_MARKED_OBJECT)
		if(!user.client.holder.marked_datum)
			to_chat(user, span_warning("Вы не отмечали какой-либо объект."), confidential = TRUE)
			return
		else if(!istype(user.client.holder.marked_datum, /atom))
			to_chat(user, span_warning("Отмеченный объект не подходит в качестве цели. Цель должна быть типа /atom."), confidential = TRUE)
			return
		else
			target = (where_target_type == WHERE_MARKED_OBJECT ? get_turf(user.client.holder.marked_datum) : user.client.holder.marked_datum)

	else if(where_target_type == WHERE_TARGETED_LOCATION || where_target_type == WHERE_TARGETED_LOCATION_POD)
		target = spawn_params["target"]
	else
		switch(spawn_params["offset_type"])
			if(OFFSET_ABSOLUTE)
				target = locate(X, Y, Z)

			if(OFFSET_RELATIVE)
				var/turf/relative_turf
				var/atom/user_loc = user.loc

				if(user_loc)
					relative_turf = get_turf(user_loc)

				if(!relative_turf)
					if(isobserver(user))
						var/mob/dead/observer/user_observer = user
						relative_turf = get_turf(user_observer.client?.eye) || get_turf(user_observer)
					if(!relative_turf)
						relative_turf = locate(1, 1, 1)

				if(!relative_turf)
					to_chat(user, span_warning("Не удалось вычислить корректную относительную локацию."), confidential = TRUE)
					return

				target = locate(relative_turf.x + X, relative_turf.y + Y, relative_turf.z + Z)

	if(!target)
		return

	var/use_droppod = where_target_type == WHERE_SUPPLY_BELOW_MOB || where_target_type == WHERE_TARGETED_LOCATION_POD

	var/obj/structure/closet/supplypod/centcompod/pod
	if(use_droppod)
		pod = new()

	for(var/i in 1 to amount)
		if(ispath(atom_to_spawn, /turf))
			var/turf/target_turf = get_turf(target)
			if(!target_turf)
				continue
			if(pod)
				// A turf can't ride inside a pod, so replace it once the pod lands and opens.
				addtimer(CALLBACK(src, PROC_REF(replace_turf), target_turf.x, target_turf.y, target_turf.z, atom_to_spawn, atom_name, pod), pod.delays[POD_TRANSIT] + pod.delays[POD_FALLING] + pod.delays[POD_OPENING])
			else
				replace_turf(target_turf.x, target_turf.y, target_turf.z, atom_to_spawn, atom_name)
			continue

		if(pod)
			// Create it when the pod opens, not inside it: an atom that isn't on a turf has x/y/z = 0, which breaks multitile machines.
			var/turf/drop_turf = get_turf(target)
			if(drop_turf)
				addtimer(CALLBACK(src, PROC_REF(spawn_after_pod), atom_to_spawn, drop_turf.x, drop_turf.y, drop_turf.z, spawn_params, atom_dir, atom_name, pod), pod.delays[POD_TRANSIT] + pod.delays[POD_FALLING] + pod.delays[POD_OPENING])
			continue

		var/atom/created_atom = new atom_to_spawn(target)

		if(QDELETED(created_atom))
			return

		setup_spawned_atom(created_atom, spawn_params, atom_dir, atom_name)


		if((where_target_type == WHERE_MOB_HAND || where_target_type == WHERE_TARGETED_MOB_HAND) && isliving(target) && isitem(created_atom))
			var/mob/living/living_target = target
			var/obj/item/created_item = created_atom
			living_target.put_in_hands(created_item)

			if(isrobot(living_target))
				var/mob/living/silicon/robot/target_robot = living_target
				if(target_robot.module)
					target_robot.module.add_module(created_item)
					target_robot.activate_module(created_item)

	if(pod)
		new /obj/effect/pod_landingzone(target, pod)

	log_admin("[key_name(user)] created [amount == 1 ? "an instance" : "[amount] instances"] of [atom_to_spawn.type]")
	message_admins("[key_name_admin(user)] created [amount == 1 ? "an instance" : "[amount] instances"] of [atom_to_spawn.type]")

/**
 * Replaces the turf at the given coordinates with a new one.
 * Called directly, or from a timer when the spawn is delivered by a pod (a turf can't ride inside one).
 * The turf is resolved with locate() at call time, because the original may have been replaced meanwhile.
 *
 * Arguments:
 * * pos_x, pos_y, pos_z - coordinates of the turf to replace
 * * turf_type - typepath of the new turf
 * * turf_name - optional name for the new turf
 * * source_pod - optional pod delivering this; if it was deleted before opening, nothing is replaced
 */
/datum/spawnpanel/proc/replace_turf(pos_x, pos_y, pos_z, turf_type, turf_name, obj/structure/closet/supplypod/source_pod)
	if(source_pod && QDELETED(source_pod))
		return
	var/turf/current_turf = locate(pos_x, pos_y, pos_z)
	if(!current_turf)
		return
	var/turf/created_turf = current_turf.ChangeTurf(turf_type)
	if(created_turf && turf_name)
		created_turf.name = turf_name

/**
 * Creates an atom once its delivery pod has opened, instead of creating it inside the pod.
 * An atom whose loc isn't a turf has x/y/z = 0, which breaks multitile machines (the reactor).
 * The drop turf is resolved with locate() at call time. Does nothing if the pod was deleted before opening.
 *
 * Arguments:
 * * atom_to_spawn - typepath to create
 * * pos_x, pos_y, pos_z - coordinates of the drop turf
 * * spawn_params, atom_dir, atom_name - passed through to setup_spawned_atom()
 * * source_pod - the pod that was delivering it
 */
/datum/spawnpanel/proc/spawn_after_pod(atom_to_spawn, pos_x, pos_y, pos_z, list/spawn_params, atom_dir, atom_name, obj/structure/closet/supplypod/source_pod)
	if(QDELETED(source_pod))
		return
	var/turf/drop_turf = locate(pos_x, pos_y, pos_z)
	if(!drop_turf)
		return
	var/atom/created_atom = new atom_to_spawn(drop_turf)
	if(QDELETED(created_atom))
		return
	setup_spawned_atom(created_atom, spawn_params, atom_dir, atom_name)

/**
 * Applies the panel's settings to a freshly created atom: ADMIN_SPAWNED flag, icon override,
 * mob size, direction and name. Also queues icon smoothing for the atom and its neighbours
 * (structures created before the round starts are never queued by their own Initialize).
 *
 * Arguments:
 * * created_atom - the atom that was just created
 * * spawn_params - the spawn parameters list from create-atom-action
 * * atom_dir, atom_name - direction and name to apply (falsy = leave as is)
 */
/datum/spawnpanel/proc/setup_spawned_atom(atom/created_atom, list/spawn_params, atom_dir, atom_name)
	created_atom.flags |= ADMIN_SPAWNED

	if(spawn_params["apply_icon_override"])
		if(spawn_params["selected_atom_icon"])
			created_atom.icon = file(spawn_params["selected_atom_icon"])

		if(spawn_params["selected_atom_icon_state"])
			created_atom.icon_state = spawn_params["selected_atom_icon_state"]

	if(spawn_params["atom_icon_size"])
		if(ismob(created_atom))
			var/mob/living/created_mob = created_atom
			created_mob.current_size = spawn_params["atom_icon_size"] / 100

	if(atom_dir)
		created_atom.setDir(atom_dir)

	if(atom_name)
		created_atom.name = atom_name
		if(ismob(created_atom))
			var/mob/created_mob = created_atom
			created_mob.real_name = atom_name

	if(created_atom.smooth && isturf(created_atom.loc))
		QUEUE_SMOOTH(created_atom)
		QUEUE_SMOOTH_NEIGHBORS(created_atom)
