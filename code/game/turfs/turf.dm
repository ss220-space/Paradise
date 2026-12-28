/turf
	icon = 'icons/turf/floors.dmi'
	abstract_type = /turf
	level = 1
	luminosity = 1
	light_height = LIGHTING_HEIGHT_FLOOR
	vis_flags = VIS_INHERIT_ID	// Important for interaction with and visualization of openspace.
	layer = MAP_EDITOR_TURF_LAYER
	/// Turf bitflags, see code/__DEFINES/flags.dm
	var/turf_flags = NONE

	var/intact = TRUE

	/// Can you interact or see underfloor things. Can be HIDDEN, VISIBLE and INTERACTABLE
	var/underfloor_accessibility = UNDERFLOOR_HIDDEN

	var/turf/baseturf = /turf/baseturf_bottom
	/// negative for faster, positive for slower
	var/slowdown = 0
	/// It's a check that determines if the turf is transparent to reveal the stuff(pipes, safe, cables and e.t.c.) without looking on intact
	var/transparent_floor = TURF_NONTRANSPARENT

	/// Set if the turf should appear on a different layer while in-game and map editing, otherwise use normal layer.
	var/real_layer = TURF_LAYER

	/**
	 * used for mapping and for breathing while in walls (because that's a thing that needs to be accounted for...)
	 * string parsed by /datum/gas/proc/copy_from_turf
	 * approximation of MOLES_O2STANDARD and MOLES_N2STANDARD pending byond allowing constant expressions to be embedded in constant strings
	 * If someone will place 0 of some gas there, SHIT WILL BREAK. Do not do that.
	**/
	var/initial_gas_mix = OPENTURF_DEFAULT_ATMOS

	var/heat_capacity = 1

	//Properties for both
	var/temperature = T20C

	//If set TRUE, won't init gas_mixture/air and shouldn't interact with atmos.
	var/blocks_air = FALSE
	// If this turf should initialize atmos adjacent turfs or not
	// Optimization, not for setting outside of initialize
	var/init_air = TRUE

	var/changing_turf = FALSE

	var/list/blueprint_data //for the station blueprints, images of objects eg: pipes

	var/footstep = null
	var/barefootstep = null
	var/clawfootstep = null
	var/heavyfootstep = null

	/// Lumcount added by sources other than lighting datum objects, such as the overlay lighting component.
	var/dynamic_lumcount = 0
	/// Which directions does this turf block the vision of, taking into account both the turf's opacity and the movable opacity_sources.
	var/directional_opacity = NONE
	/// Lazylist of movable atoms providing opacity sources.
	var/list/atom/movable/opacity_sources
	/// Bool, whether this turf will always be illuminated no matter what area it is in. Makes it look blue, be warned.
	var/space_lit = FALSE
	var/tmp/lighting_corners_initialised = FALSE
	/// Our lighting object.
	var/tmp/atom/movable/lighting_object/lighting_object
	// Lighting Corner datums.
	var/tmp/datum/lighting_corner/lighting_corner_NE
	var/tmp/datum/lighting_corner/lighting_corner_SE
	var/tmp/datum/lighting_corner/lighting_corner_SW
	var/tmp/datum/lighting_corner/lighting_corner_NW

	/// How pathing algorithm will check if this turf is passable by itself (not including content checks). By default it's just density check.
	/// WARNING: Currently to use a density shortcircuiting this does not support dense turfs with special allow through function
	var/pathing_pass_method = TURF_PATHING_PASS_DENSITY

	///whether or not this turf forces movables on it to have no gravity (unless they themselves have forced gravity)
	var/force_no_gravity = FALSE

	///Icon-smoothing variable to map a diagonal wall corner with a fixed underlay.
	var/list/fixed_underlay = null

	///what /mob/oranges_ear instance is already assigned to us as there should only ever be one.
	///used for guaranteeing there is only one oranges_ear per turf when assigned, speeds up view() iteration
	var/mob/oranges_ear/assigned_oranges_ear

	var/pressure_difference = 0
	var/pressure_direction = 0
	var/atmos_supeconductivity = 0

	/// The general behavior of atmos on this tile.
	var/atmos_mode = ATMOS_MODE_SEALED
	/// The external environment that this tile is exposed to for ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	var/atmos_environment

	var/datum/gas_mixture/bound_to_turf/bound_air

	/// The effect used to render a pressure overlay from this tile.
	var/obj/effect/abstract/pressure_overlay/pressure_overlay

	var/list/milla_data = list()

/turf/vv_edit_var(var_name, new_value)
	var/static/list/banned_edits = list(NAMEOF_STATIC(src, x), NAMEOF_STATIC(src, y), NAMEOF_STATIC(src, z))
	if(var_name in banned_edits)
		return FALSE
	return ..()

/**
 * Turf Initialize
 *
 * Doesn't call parent, see [/atom/proc/Initialize]
 * Please note, space tiles do not run this code.
 * This is done because it's called so often that any extra code just slows things down too much
 * If you add something relevant here add it there too
 * [/turf/space/Initialize]
 */
/turf/Initialize(mapload)
	SHOULD_CALL_PARENT(FALSE)
	if(flags & INITIALIZED)
		stack_trace("Warning: [src]([type]) initialized multiple times!")
	flags |= INITIALIZED

	if(layer == MAP_EDITOR_TURF_LAYER)
		layer = real_layer

	/// We do NOT use the shortcut here, because this is faster
	if(SSmapping.max_plane_offset)
		if(!SSmapping.plane_offset_blacklist["[plane]"])
			plane = plane - (PLANE_RANGE * SSmapping.z_level_to_plane_offset[z])
		var/turf/turf = GET_TURF_ABOVE(src)
		if(turf)
			turf.multiz_turf_new(src, DOWN)
		turf = GET_TURF_BELOW(src)
		if(turf)
			turf.multiz_turf_new(src, UP)

	// by default, vis_contents is inherited from the turf that was here before
	// Checking length(vis_contents) in a proc this hot has huge wins for performance.
	if(length(vis_contents))
		vis_contents.Cut()

	SETUP_SMOOTHING()

	levelupdate()
	if(smooth)
		QUEUE_SMOOTH(src)

	for(var/atom/movable/content as anything in src)
		Entered(content)

	var/area/our_area = loc
	if(!our_area.area_has_base_lighting && space_lit) //Only provide your own lighting if the area doesn't for you
		add_overlay(GLOB.starlight_overlays[GET_TURF_PLANE_OFFSET(src) + 1])

	if(light_power && light_range)
		update_light()

	if(opacity)
		directional_opacity = ALL_CARDINALS

	if(isspacearea(loc))
		force_no_gravity = TRUE

	ComponentInitialize()

	initialize_milla()

	return INITIALIZE_HINT_NORMAL

/turf/Destroy(force)
	. = QDEL_HINT_IWILLGC
	if(!changing_turf)
		stack_trace("Incorrect turf deletion")
	changing_turf = FALSE
	SSturfs_visualization.turfs_visualisation -= src

	if(GET_LOWEST_STACK_OFFSET(z))
		var/turf/T = GET_TURF_ABOVE(src)
		if(T)
			T.multiz_turf_del(src, DOWN)
		T = GET_TURF_BELOW(src)
		if(T)
			T.multiz_turf_del(src, UP)

	if(force)
		..()
		//this will completely wipe turf state
		var/turf/B = new world.turf(src)
		for(var/A in B.contents)
			qdel(A)
		return

	REMOVE_FROM_SMOOTH_QUEUE(src)

	LAZYCLEARLIST(blueprint_data)
	flags &= ~INITIALIZED
	bound_air = null
	..()

	if(length(vis_contents))
		vis_contents.Cut()

/// WARNING WARNING
/// Turfs DO NOT lose their signals when they get replaced, REMEMBER THIS
/// It's possible because turfs are fucked, and if you have one in a list and it's replaced with another one, the list ref points to the new turf
/// We do it because moving signals over was needlessly expensive, and bloated a very commonly used bit of code
/turf/_clear_signal_refs()
	return

/turf/attack_hand(mob/user)
	. = ..()
	if(!.)
		user.Move_Pulled(src)

/turf/attack_robot(mob/user)
	user.Move_Pulled(src)

/turf/ex_act(severity, target)
	return FALSE

/turf/proc/blob_consume()
	return

/turf/rpd_act(mob/user, obj/item/rpd/our_rpd, mode)//This is the default turf behaviour for the RPD; override it as required
	switch(mode)
		if(RPD_ATMOS_MODE)
			our_rpd.create_atmos_pipe(user, src)

		if(RPD_DISPOSALS_MODE)
			for(var/obj/machinery/door/airlock/A in src)
				if(!A.density)
					continue

				to_chat(user, span_warning("That type of pipe won't fit under [A]!"))
				return
			our_rpd.create_disposals_pipe(user, src)

		if(RPD_LOGISTICS_MODE)
			for(var/obj/machinery/door/airlock/airlock in src)
				if(!airlock.density)
					continue

				to_chat(user, span_warning("That type of pipe won't fit under [airlock]!"))
				return
			our_rpd.create_logistics_pipe(user, src)

		if(RPD_ROTATE_MODE)
			our_rpd.rotate_all_pipes(user, src)

		if(RPD_FLIP_MODE)
			our_rpd.flip_all_pipes(user, src)

		if(RPD_DELETE_MODE)
			our_rpd.delete_all_pipes(user, src)

/turf/bullet_act(obj/projectile/proj)
	if(istype(proj, /obj/projectile/bullet/gyro))
		explosion(src, devastation_range = -1, heavy_impact_range = 0, light_impact_range = 2, cause = "[proj.type] fired by [key_name(proj.firer)] (hit turf)")
	if(istype(proj, /obj/projectile/beam/pulse))
		ex_act(EXPLODE_HEAVY)
	..()
	return FALSE

// Enter, but hypothetical.
/turf/proc/can_enter(atom/movable/mover)
	var/atom/mover_loc = mover.loc
	var/border_dir = get_dir(src, mover)
	var/can_pass_self = CanPass(mover, border_dir)
	if(!can_pass_self)
		return FALSE

	for(var/atom/movable/obstacle as anything in contents)
		// Multi tile objects and moving out of other objects.
		if(obstacle == mover || obstacle == mover_loc)
			continue

		if(!obstacle.CanPass(mover, border_dir))
			return FALSE

	return TRUE

/turf/Enter(atom/movable/mover)
	// Do not call ..()
	// Byond's default turf/Enter() doesn't have the behaviour we want with Bump()
	// By default byond will call Bump() on the first dense object in contents
	// Here's hoping it doesn't stay like this for years before we finish conversion to step_

	// There's a lot of QDELETED() calls here if someone can figure out how to optimize this
	// but not runtime when something gets deleted by a Bump/CanPass/Cross call

	var/atom/mover_loc = mover.loc
	var/border_dir = get_dir(src, mover)
	var/can_pass_self = CanPass(mover, border_dir)
	var/atom/movable/tompost_bump
	if(can_pass_self)
		var/mover_is_phasing = (mover.movement_type & PHASING)
		for(var/atom/movable/obstacle as anything in contents)
			// Multi tile objects and moving out of other objects.
			if(obstacle == mover || obstacle == mover_loc)
				continue
			if(!obstacle.Cross(mover, border_dir))
				// Deleted from Cross() (CanPass is pure so it cant delete, Cross shouldnt be doing this either though, but it can happen).
				if(QDELETED(mover))
					return FALSE
				if(mover_is_phasing)
					mover.Bump(obstacle)
					// Deleted from Bump().
					if(QDELETED(mover))
						return FALSE
					continue
				else
					var/override = obstacle.tompost_bump_override(mover, border_dir)
					if(isatom(override))
						tompost_bump = override
						break
					// We are using layers to pick what we are bumping, always choosing obstacle with the highest one
					// its sufficient but not ideal method, separate variable is probably a better solution.
					if(!tompost_bump || ((obstacle.layer > tompost_bump.layer || obstacle.flags & ON_BORDER) && !(tompost_bump.flags & ON_BORDER)))
						tompost_bump = obstacle

	// Mover deleted from Cross/CanPass/Bump, do not proceed.
	if(QDELETED(mover))
		return FALSE
	// Even if mover is unstoppable they need to bump us.
	if(!can_pass_self)
		tompost_bump = src
	if(tompost_bump)
		mover.Bump(tompost_bump)
		return (mover.movement_type & PHASING)
	return TRUE

/turf/proc/levelupdate()
	for(var/obj/object in src)
		if(object.level == 1 && (object.flags & INITIALIZED)) // Only do this if the object has initialized
			SEND_SIGNAL(object, COMSIG_OBJ_HIDE, underfloor_accessibility)

// Removes all signs of lattice on the pos of the turf -Donkieyo
/turf/proc/RemoveLattice()
	var/obj/structure/lattice/lattice = locate() in src
	if(lattice && (lattice.flags & INITIALIZED))
		qdel(lattice)

/turf/proc/dismantle_wall(devastated = FALSE, explode = FALSE)
	return

//Creates a new turf
/turf/proc/ChangeTurf(path, defer_change = FALSE, keep_icon = TRUE, after_flags = NONE, copy_existing_baseturf = TRUE)
	switch(path)
		if(null)
			return
		if(/turf/baseturf_bottom)
			path = check_level_trait(z, ZTRAIT_BASETURF) || /turf/space
			if(!ispath(path))
				path = text2path(path)
				if(!ispath(path))
					warning("Z-level [z] has invalid baseturf '[check_level_trait(z, ZTRAIT_BASETURF)]'")
					path = /turf/space
		if(/turf/space/basic)
			// basic doesn't initialize and this will cause issues
			// no warning though because this can happen naturaly as a result of it being built on top of
			path = /turf/space

	if(!GLOB.use_preloader && path == type) // Don't no-op if the map loader requires it to be reconstructed
		return src

	var/old_lighting_object = lighting_object
	var/old_lighting_corner_NE = lighting_corner_NE
	var/old_lighting_corner_SE = lighting_corner_SE
	var/old_lighting_corner_SW = lighting_corner_SW
	var/old_lighting_corner_NW = lighting_corner_NW
	var/old_directional_opacity = directional_opacity
	var/old_dynamic_lumcount = dynamic_lumcount
	var/old_opacity = opacity
	// I'm so sorry brother
	// This is used for a starlight optimization
	var/old_light_on = light_on

	var/old_blueprint_data = blueprint_data

	// A burning or condensing tile rebuilt mid-window keeps its place in SSair's per-tile effect pace, so it takes no second pass in that window.
	var/turf/simulated/old_simulated = src
	var/old_air_effect_time = istype(old_simulated) ? old_simulated.air_effect_time : null
	var/old_hotspot_effect_time = istype(old_simulated) ? old_simulated.hotspot_effect_time : null
	var/old_condensation_effect_time = istype(old_simulated) ? old_simulated.condensation_effect_time : null

	BeforeChange()

	var/old_baseturf = baseturf
	var/old_type = type
	var/datum/weakref/old_ref = weak_reference
	weak_reference = null

	var/list/post_change_callbacks = list()
	SEND_SIGNAL(src, COMSIG_TURF_CHANGE, path, post_change_callbacks)

	changing_turf = TRUE
	qdel(src) //Just get the side effects and call Destroy
	//We do this here so anything that doesn't want to persist can clear itself
	var/list/old_listen_lookup = _listen_lookup?.Copy()
	var/list/old_signal_procs = _signal_procs?.Copy()
	var/carryover_turf_flags = (RESERVATION_TURF | UNUSED_RESERVATION_TURF) & turf_flags
	var/turf/new_turf = new path(src)
	new_turf.turf_flags |= carryover_turf_flags

	// WARNING WARNING
	// Turfs DO NOT lose their signals when they get replaced, REMEMBER THIS
	// It's possible because turfs are fucked, and if you have one in a list and it's replaced with another one, the list ref points to the new turf
	// Before _signal_procs: signals that the old turf took from itself are left out, the new type may not have their procs.
	new_turf.restore_listeners(old_listen_lookup)
	if(old_signal_procs)
		LAZYOR(new_turf._signal_procs, old_signal_procs)

	for(var/datum/callback/callback as anything in post_change_callbacks)
		callback.InvokeAsync(new_turf)

	if(copy_existing_baseturf)
		new_turf.baseturf = old_baseturf

	if(!defer_change)
		new_turf.AfterChange(after_flags, oldType = old_type)

	new_turf.blueprint_data = old_blueprint_data

	var/turf/simulated/new_simulated = new_turf
	if(istype(new_simulated))
		new_simulated.air_effect_time = old_air_effect_time
		new_simulated.hotspot_effect_time = old_hotspot_effect_time
		new_simulated.condensation_effect_time = old_condensation_effect_time

	lighting_corner_NE = old_lighting_corner_NE
	lighting_corner_SE = old_lighting_corner_SE
	lighting_corner_SW = old_lighting_corner_SW
	lighting_corner_NW = old_lighting_corner_NW

	dynamic_lumcount = old_dynamic_lumcount

	new_turf.weak_reference = old_ref

	if(SSlighting.initialized)
		// Space tiles should never have lighting objects
		if(!space_lit)
			if(old_lighting_object)
				lighting_object = old_lighting_object
				vis_contents += lighting_object
			// Should have a lighting object if we never had one
			else
				new /atom/movable/lighting_object(null, src, after_flags & CHANGETURF_DEFER_STARLIGHT)
		else if(old_lighting_object)
			qdel(old_lighting_object, force = TRUE)

		directional_opacity = old_directional_opacity
		recalculate_directional_opacity()

		if(lighting_object && !lighting_object.needs_update)
			lighting_object.update()

	if(!(after_flags & CHANGETURF_DEFER_STARLIGHT))
		// If we're space, then we're either lit, or not, and impacting our neighbors, or not
		if(isspaceturf(src))
			var/turf/space/lit_turf = src
			// This also counts as a removal, so we need to do a full rebuild
			if(!ispath(old_type, /turf/space))
				lit_turf.update_starlight()
				for(var/turf/space/space_tile in RANGE_TURFS(1, src) - src)
					space_tile.update_starlight()
			// Space to space doesn't change our neighbours, so we keep the starlight we had
			else if(old_light_on)
				lit_turf.enable_starlight()

		// If we're a cordon we count against a light, but also don't produce any ourselves
		else if(iscordon(src))
			// This counts as removing a source of starlight, so we need to update the space tile to inform it
			if(!ispath(old_type, /turf/space))
				for(var/turf/space/space_tile in RANGE_TURFS(1, src))
					space_tile.update_starlight()

		// If we're not either, but were formerly a space turf, then we want light
		else if(ispath(old_type, /turf/space))
			for(var/turf/space/space_tile in RANGE_TURFS(1, src))
				space_tile.enable_starlight()

	if(old_opacity != opacity && SSticker)
		GLOB.cameranet.bareMajorChunkChange(src)

	// We will only run this logic if the tile is not on the prime z layer, since we use area overlays to cover that
	if(SSmapping.z_level_to_plane_offset[z])
		var/area/our_area = new_turf.loc
		if(our_area.lighting_effects)
			new_turf.add_overlay(our_area.lighting_effects[SSmapping.z_level_to_plane_offset[z] + 1])

	// we need to refresh gravity for all living mobs to cover possible gravity change
	for(var/mob/living/mob in new_turf.contents)
		if(HAS_TRAIT(mob, TRAIT_NEGATES_GRAVITY))
			if(!isgroundlessturf(src))
				ADD_TRAIT(mob, TRAIT_IGNORING_GRAVITY, IGNORING_GRAVITY_NEGATION)
			else
				REMOVE_TRAIT(mob, TRAIT_IGNORING_GRAVITY, IGNORING_GRAVITY_NEGATION)
		mob.refresh_gravity()

	return new_turf

/turf/proc/BeforeChange()
	return

/**
 * Gives the turf the listeners that it had before ChangeTurf() replaced it.
 *
 * While the new turf initializes, it doesn't have them yet, so nothing can unregister from it. Listeners that were
 * deleted meanwhile, such as decals burnt by lava, are left out: a signal to them would runtime. One that unregistered
 * is left out too if the new turf already had listeners then: without them UnregisterSignal() does nothing.
 */
/turf/proc/restore_listeners(list/old_listen_lookup)
	PRIVATE_PROC(TRUE)
	for(var/signal_type in old_listen_lookup)
		var/list/listeners = old_listen_lookup[signal_type]
		if(!islist(listeners))
			listeners = list(listeners)
		for(var/datum/listener as anything in listeners)
			// One that is still in its Destroy() stays: it unregisters later, and UnregisterSignal() relies on it being in the list.
			if(QDELETED(listener) && !QDESTROYING(listener))
				continue
			if(!listener._signal_procs?[src]?[signal_type])
				continue
			var/list/lookup = (_listen_lookup ||= list())
			var/list/looked_up = lookup[signal_type]
			if(isnull(looked_up))
				lookup[signal_type] = listener
			else if(islist(looked_up))
				looked_up |= listener
			else if(looked_up != listener)
				lookup[signal_type] = list(looked_up, listener)

/turf/proc/is_safe()
	return FALSE

// I'm including `ignore_air` because BYOND lacks positional-only arguments
/// Called after a turf has been replaced in ChangeTurf()
/turf/proc/AfterChange(flags, oldType = null)
	levelupdate()
	initialize_milla()
	if(!(flags & CHANGETURF_SKIP_ATMOS_CONNECTIVITY))
		recalculate_atmos_connectivity()

	//update firedoor adjacency
	var/list/turfs_to_check = get_adjacent_open_turfs(src) | src
	for(var/turf/neighbor_turf in turfs_to_check)
		for(var/obj/machinery/door/firedoor/firedoor in neighbor_turf)
			firedoor.CalculateAffectingAreas()

	if(!(flags & CHANGETURF_KEEP_CABLING) && !can_have_cabling())
		for(var/obj/structure/cable/cable in contents)
			qdel(cable)

/turf/proc/ReplaceWithLattice()
	ChangeTurf(baseturf)
	new /obj/structure/lattice(locate(x, y, z))

/turf/proc/remove_plating(mob/user)
	return

/turf/proc/kill_creatures(mob/U = null)//Will kill people/creatures and damage mechs./N
//Useful to batch-add creatures to the list.
	for(var/mob/living/M in src)
		if(M == U)
			continue//Will not harm U. Since null != M, can be excluded to kill everyone.
		INVOKE_ASYNC(M, TYPE_PROC_REF(/mob, gib))
	for(var/obj/mecha/M in src)//Mecha are not gibbed but are damaged.
		INVOKE_ASYNC(M, TYPE_PROC_REF(/obj/mecha, take_damage), 100, "brute")

/turf/proc/Bless()
	turf_flags |= NOJAUNT

/turf/proc/burn_down()
	return

/////////////////////////////////////////////////////////////////////////
// Navigation procs
// Used for A-star pathfinding
////////////////////////////////////////////////////////////////////////

///////////////////////////
//Cardinal only movements
///////////////////////////

// Returns the surrounding cardinal turfs with open links
// Don't check for ID, doors passable only if open
/turf/proc/CardinalTurfs()
	var/list/L = new()
	var/turf/simulated/T

	for(var/dir in GLOB.cardinal)
		T = get_step(src, dir)
		if(istype(T) && !T.density)
			if(!CanAtmosPass(dir))
				L.Add(T)
	return L

///////////////////////////
//All directions movements
///////////////////////////

/// Returns the adjacent turfs. Can check for density or cardinal directions only instead of all 8, or just dense turfs entirely. dense_only takes precedence over open_only.
/turf/proc/AdjacentTurfs(open_only = FALSE, cardinal_only = FALSE, dense_only = FALSE)
	var/list/L = list()
	var/turf/T
	var/list/directions = cardinal_only ? GLOB.cardinal : GLOB.alldirs
	for(var/dir in directions)
		T = get_step(src, dir)
		if(!istype(T))
			continue
		if(dense_only && !T.density)
			continue
		if((open_only && T.density) && !dense_only)
			continue
		L.Add(T)
	return L

//////////////////////////////
//Distance procs
//////////////////////////////

//Distance associates with all directions movement
/turf/proc/Distance(turf/T)
	return get_dist(src, T)

//  This Distance proc assumes that only cardinal movement is
//  possible. It results in more efficient (CPU-wise) pathing
//  for bots and anything else that only moves in cardinal dirs.
/turf/proc/Distance_cardinal(turf/T)
	if(!src || !T)
		return 0
	return abs(src.x - T.x) + abs(src.y - T.y)

////////////////////////////////////////////////////

/turf/acid_act(acidpwr, acid_volume)
	. = TRUE
	var/acid_type = /obj/effect/acid
	if(acidpwr >= 200) //alien acid power
		acid_type = /obj/effect/acid/alien
	var/has_acid_effect = FALSE
	for(var/obj/O in src)
		if(intact && O.level == 1) //hidden under the floor
			continue
		if(istype(O, acid_type))
			var/obj/effect/acid/A = O
			A.acid_level = min(A.level + acid_volume * acidpwr, 12000)//capping acid level to limit power of the acid
			has_acid_effect = 1
			continue
		O.acid_act(acidpwr, acid_volume)
	if(!has_acid_effect)
		new acid_type(src, acidpwr, acid_volume)

/turf/proc/acid_melt()
	return

/turf/handle_fall(mob/living/carbon/faller)
	if(!no_gravity(src))
		playsound(src, SFX_BODYFALL, 50, TRUE)

	faller.drop_from_hands()

/turf/singularity_act()
	if(underfloor_accessibility < UNDERFLOOR_INTERACTABLE)
		for(var/obj/on_top in contents) //this is for deleting things like wires contained in the turf
			if(on_top.level != 1)
				continue
			if(HAS_TRAIT(on_top, TRAIT_UNDERFLOOR))
				on_top.singularity_act()
	ChangeTurf(baseturf)
	return 2

/turf/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/stack/pipe_cleaner_coil))
		add_fingerprint(user) // thats clowns rights
		var/obj/item/stack/pipe_cleaner_coil/pipe_c = tool
		pipe_c.place_turf(src, user)
		return ITEM_INTERACT_SUCCESS

	return ..()

/turf/attackby(obj/item/used, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !can_lay_cable())
		return .

	if(iscoil(used))
		add_fingerprint(user)
		var/obj/item/stack/cable_coil/coil = used
		coil.place_turf(src, user)
		. |= (ATTACK_CHAIN_BLOCKED_ALL)
		return .

	if(istype(used, /obj/item/twohanded/rcl))
		add_fingerprint(user)
		var/obj/item/twohanded/rcl/rcl = used
		if(!rcl.loaded)
			to_chat(user, span_warning("The [rcl.name] has no cable!"))
			return .
		rcl.loaded.place_turf(src, user)
		rcl.is_empty(user)
		. |= (ATTACK_CHAIN_BLOCKED_ALL)
		return .

/turf/proc/can_have_cabling()
	return TRUE

/turf/proc/can_lay_cable()
	return can_have_cabling() && underfloor_accessibility == UNDERFLOOR_INTERACTABLE

/turf/proc/get_smooth_underlay_icon(mutable_appearance/underlay_appearance, turf/asking_turf, adjacency_dir)
	underlay_appearance.icon = icon
	underlay_appearance.icon_state = icon_state
	underlay_appearance.dir = adjacency_dir
	return TRUE

/turf/proc/add_blueprints(atom/movable/AM)
	var/image/I = new
	I.appearance = AM.appearance
	SET_PLANE(I, GAME_PLANE, src)
	I.layer = GHOST_LAYER + AM.layer
	I.appearance_flags = RESET_COLOR|RESET_ALPHA|RESET_TRANSFORM
	I.loc = src
	I.setDir(AM.dir)
	I.alpha = 128
	LAZYADD(blueprint_data, I)

/turf/proc/add_blueprints_preround(atom/movable/AM)
	if(!SSticker || SSticker.current_state != GAME_STATE_PLAYING)
		add_blueprints(AM)

/turf/proc/empty(turf_type=/turf/space, list/ignore_typecache, flags)
	// Remove all atoms except observers, landmarks, docking ports
	var/static/list/ignored_atoms = typecacheof(list(/mob/dead, /obj/effect/landmark, /obj/docking_port))
	var/list/allowed_contents = typecache_filter_list_reverse(get_all_contents_ignoring(ignore_typecache), ignored_atoms)
	allowed_contents -= src
	for(var/i in 1 to length(allowed_contents))
		var/thing = allowed_contents[i]
		qdel(thing, force=TRUE)

	if(!turf_type)
		return

	ChangeTurf(turf_type, after_flags = flags)

/turf/AllowDrop()
	return TRUE

//The zpass procs exist to be overriden, not directly called
//use can_z_pass for that
///If we'd allow anything to travel into us
/turf/proc/zPassIn(direction)
	return FALSE

///If we'd allow anything to travel out of us
/turf/proc/zPassOut(direction)
	return FALSE

//direction is direction of travel of air
/turf/proc/zAirIn(direction)
	return FALSE

//direction is direction of travel of air
/turf/proc/zAirOut(direction)
	return FALSE

/turf/proc/multiz_turf_del(turf/T, dir)
	SEND_SIGNAL(src, COMSIG_TURF_MULTIZ_DEL, T, dir)

/turf/proc/multiz_turf_new(turf/T, dir)
	SEND_SIGNAL(src, COMSIG_TURF_MULTIZ_NEW, T, dir)
	// The new turf above or below may open or close our vertical air link. This also covers the turf it replaced:
	// a turf is only destroyed by ChangeTurf, whose new turf calls this right after.
	recalculate_atmos_connectivity()

///Called each time the target falls down a z level possibly making their trajectory come to a halt. see __DEFINES/movement.dm.
/turf/proc/zImpact(atom/movable/falling, levels = 1, turf/prev_turf, flags = NONE)
	var/list/falling_movables = falling.get_z_move_affected()
	var/list/falling_mov_names
	for(var/atom/movable/falling_mov as anything in falling_movables)
		falling_mov_names += falling_mov.name
	for(var/i in contents)
		var/atom/thing = i
		flags |= thing.intercept_zImpact(falling_movables, levels)
		if(flags & FALL_STOP_INTERCEPTING)
			break
	if(prev_turf && !(flags & FALL_NO_MESSAGE))
		for(var/mov_name in falling_mov_names)
			prev_turf.visible_message(span_danger("[mov_name] falls through [prev_turf]!"))
	if(!(flags & FALL_INTERCEPTED) && zFall(falling, levels + 1)) // Can we fall down? If so return false
		return FALSE
	for(var/atom/movable/falling_mov as anything in falling_movables)
		if(!(flags & FALL_RETAIN_PULL))
			falling_mov.stop_pulling()
		if(!(flags & FALL_INTERCEPTED))
			falling_mov.onZImpact(src, levels)
		if(falling_mov.pulledby && (falling_mov.z != falling_mov.pulledby.z || get_dist(falling_mov, falling_mov.pulledby) > 1))
			falling_mov.pulledby.stop_pulling()
	return TRUE

/// Precipitates a movable (plus whatever buckled to it) to lower z levels if possible and then calls zImpact()
/turf/proc/zFall(atom/movable/falling, levels = 1, force = FALSE, falling_from_move = FALSE)
	if(no_gravity())
		return FALSE

	// Yes, you can fall up.
	var/fall_dir = has_gravity() > 0 ? DOWN : UP

	var/turf/target = get_step_multiz(src, fall_dir)
	if(!target)
		return FALSE

	var/isliving = isliving(falling)
	if(!isliving && !isobj(falling))
		return FALSE

	var/atom/movable/living_buckled
	if(isliving)
		var/mob/living/falling_living = falling
		//relay this mess to whatever the mob is buckled to.
		if(falling_living.buckled)
			living_buckled = falling
			falling = falling_living.buckled

	if(!falling_from_move && falling.currently_z_moving)
		return FALSE

	if(!force && !falling.can_z_move(fall_dir, src, target, ZMOVE_FALL_FLAGS))
		falling.set_currently_z_moving(FALSE, TRUE)
		living_buckled?.set_currently_z_moving(FALSE, TRUE)
		return FALSE

	// So it doesn't trigger other zFall calls. Cleared on zMove.
	falling.set_currently_z_moving(CURRENTLY_Z_FALLING)
	living_buckled?.set_currently_z_moving(CURRENTLY_Z_FALLING)

	falling.zMove(null, target, ZMOVE_CHECK_PULLEDBY)
	target.zImpact(falling, levels, src)
	return TRUE

/**
 * Returns adjacent turfs to this turf that are reachable, in all cardinal directions
 *
 * Arguments:
 * * requester: The movable, if one exists, being used for mobility checks to see what tiles it can reach
 * * access: A list that decides if we can gain access to doors that would otherwise block a turf
 * * simulated_only: Do we only worry about turfs with simulated atmos, most notably things that aren't space?
 * * no_id: When true, doors with public access will count as impassible
*/
/turf/proc/reachableAdjacentTurfs(atom/movable/requester, list/access, simulated_only, no_id = FALSE)
	var/static/space_type_cache = typecacheof(/turf/space)
	. = list()

	var/datum/can_pass_info/pass_info = new(requester, access, no_id)
	for(var/iter_dir in GLOB.cardinal)
		var/turf/turf_to_check = get_step(src, iter_dir)
		if(!turf_to_check || (simulated_only && space_type_cache[turf_to_check.type]))
			continue
		if(turf_to_check.density || LinkBlockedWithAccess(turf_to_check, pass_info))
			continue
		. += turf_to_check

/**
 * Makes an image of up to 20 things on a turf + the turf.
 */
/turf/proc/photograph(limit = 20)
	var/image/I = new()
	I.add_overlay(src)
	for(var/V in contents)
		var/atom/A = V
		if(A.invisibility)
			continue
		I.add_overlay(A)
		if(limit)
			limit--
		else
			return I
	return I

/turf/hit_by_thrown_mob(mob/living/throwned_mob, datum/thrownthing/throwingdatum, damage, mob_hurt, self_hurt)
	if(mob_hurt || !density)
		return
	playsound(src, 'sound/weapons/punch1.ogg', 35, TRUE)

	throwned_mob.visible_message(
		span_danger("[DECLENT_RU_CAP(throwned_mob, NOMINATIVE)] с размаху вреза[PLUR_ET_UT(throwned_mob)]ся в [declent_ru(ACCUSATIVE)]!"),
		span_userdanger("Вы с размаху врезаетесь в [declent_ru(ACCUSATIVE)]!")
	)
	throwned_mob.take_organ_damage(damage)
	throwned_mob.Weaken(0.1 SECONDS)

/**
 * Check whether the specified turf is blocked by something dense inside it with respect to a specific atom.
 *
 * Returns `TRUE` if the turf is blocked because the turf itself is dense.
 * Returns `TRUE` if one of the turf's contents is dense and would block a source atom's movement.
 * Returns `FALSE` if the turf is not blocked.
 *
 * Arguments:
 * * exclude_mobs - If `TRUE`, ignores dense mobs on the turf.
 * * source_atom - If this is not null, will check whether any contents on the turf can block this atom specifically. Also ignores itself on the turf. Also if source atom is in turf contents proc will check if it can exit.
 * * ignore_atoms - Check will ignore any atoms in this list. Useful to prevent an atom from blocking itself on the turf.
 * * type_list - are we checking for types of atoms to ignore and not physical atoms
 */
/turf/proc/is_blocked_turf(exclude_mobs = FALSE, atom/source_atom = null, list/ignore_atoms, type_list = FALSE)
	if(density)
		return TRUE

	// Prevents jaunting onto the AI core cheese, AI should always block a turf due to being a dense mob even when unanchored
	if(locate(/mob/living/silicon/ai) in contents)
		return TRUE

	for(var/atom/movable/movable_content as anything in contents)
		// We don't want to block ourselves
		if(movable_content == source_atom)
			continue
		// dont consider ignored atoms or their types
		if(length(ignore_atoms))
			if(!type_list && (movable_content in ignore_atoms))
				continue
			else if(type_list && is_type_in_list(movable_content, ignore_atoms))
				continue

		// If the thing is dense AND we're including mobs or the thing isn't a mob AND if there's a source atom and
		// it cannot pass through the thing on the turf, we consider the turf blocked.
		if(movable_content.density && (!exclude_mobs || !ismob(movable_content)))
			if(source_atom && movable_content.CanPass(source_atom, get_dir(src, source_atom)))
				continue
			return TRUE

	return FALSE

/turf/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = ..()
	return grabber.Move_Pulled(src) || .

/// Generates a space underlay for a turf
/// This provides proper lighting support alongside just looking nice
/// Accepts the appearance to make "spaceish", and the turf we're doing this for
/proc/generate_space_underlay(mutable_appearance/underlay_appearance, turf/generate_for)
	underlay_appearance.icon = 'icons/turf/space.dmi'
	underlay_appearance.icon_state = "space"
	SET_PLANE(underlay_appearance, PLANE_SPACE, generate_for)
	if(!generate_for.render_target)
		generate_for.render_target = generate_for.UID()
	var/atom/movable/render_step/emissive_blocker/em_block = new(null, generate_for)
	underlay_appearance.overlays += em_block
	// We used it because it's convienient and easy, but it's gotta go now or it'll hang refs
	QDEL_NULL(em_block)
	// We're gonna build a light, and mask it with the base turf's appearance
	// grab a 32x32 square of it
	// I would like to use GLOB.starbright_overlays here
	// But that breaks down for... some? reason. I think receiving a render relay breaks keep_together or something
	// So we're just gonna accept  that this'll break with starlight color changing. hardly matters since this is really only for offset stuff, but I'd love to fix it someday
	var/mutable_appearance/light = new(GLOB.starlight_objects[GET_TURF_PLANE_OFFSET(generate_for) + 1])
	light.render_target = ""
	light.appearance_flags |= KEEP_TOGETHER
	// Now apply a copy of the turf, set to multiply
	// This will multiply against our light, so we only light up the bits that aren't "on" the wall
	var/mutable_appearance/mask = new(generate_for.appearance)
	mask.blend_mode = BLEND_MULTIPLY
	mask.render_target = ""
	mask.pixel_x = 0
	mask.pixel_y = 0
	mask.pixel_w = 0
	mask.pixel_z = 0
	mask.transform = null
	mask.underlays = list() // Begone foul lighting overlay
	SET_PLANE(mask, FLOAT_PLANE, generate_for)
	mask.layer = FLOAT_LAYER

	// Bump the opacity to full, will this work?
	mask.color = list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,255, 0,0,0,0)
	light.overlays += mask
	underlay_appearance.overlays += light

	// Now, we're going to make a copy of the mask. Instead of using it to multiply against our light
	// We're going to use it to multiply against the turf lighting plane. Going to mask away the turf light
	// And rely on LIGHTING_MASK_LAYER to ensure we mask ONLY that bit
	var/mutable_appearance/turf_mask = new(mask.appearance)
	SET_PLANE(turf_mask, LIGHTING_PLANE, generate_for)
	turf_mask.layer = LIGHTING_MASK_LAYER
	/// Any color becomes white. Anything else is black, and it's fully opaque
	/// Ought to work
	turf_mask.color = list(255,255,255,0, 255,255,255,0, 255,255,255,0, 0,0,0,0, 0,0,0,255)
	underlay_appearance.overlays += turf_mask

/proc/get_random_reachable_space_turf()
	var/list/datum/space_level/reachable_levels = levels_by_trait(REACHABLE)
	var/trys = 1000
	var/turf/target_space_turf
	while(trys > 0) {
		var/x = rand(1, world.maxx)
		var/y = rand(1, world.maxy)
		var/z = pick(reachable_levels)
		target_space_turf = locate(x, y, z)
		if(isspaceturf(target_space_turf))
			break

		trys--
	}

	return target_space_turf

/turf/proc/initialize_milla()
	if(!SSair.turfs_loaded)
		return
	var/datum/milla_safe/initialize_turf/milla = new()
	milla.invoke_async(src)

/datum/milla_safe/initialize_turf

/datum/milla_safe/initialize_turf/on_run(turf/T)
	if(!isnull(T))
		set_tile_atmos(T, atmos_mode = T.milla_atmos_mode(), environment_id = SSmapping.environments[T.atmos_environment], innate_heat_capacity = T.heat_capacity, temperature = T.temperature)
		// This writes straight to MILLA, so anything fetched from it before now may be out of date.
		SSair.watched_tiles = null

/// The mode MILLA should run this turf in: its own `atmos_mode`, but a sealed turf in an area that keeps its heat doesn't decay.
/turf/proc/milla_atmos_mode()
	if(atmos_mode != ATMOS_MODE_SEALED)
		return atmos_mode
	var/area/our_area = loc
	return our_area.keeps_heat ? ATMOS_MODE_NO_DECAY : ATMOS_MODE_SEALED

/turf/simulated/on_change_area(area/old_area, area/new_area)
	. = ..()
	if(old_area.keeps_heat == new_area.keeps_heat || !SSair.turfs_loaded)
		return
	var/datum/milla_safe/update_atmos_modes/milla = new()
	milla.invoke_async(list(src))

/// Tells MILLA the mode of each turf in `turfs` and leaves the rest of its tile alone
/datum/milla_safe/update_atmos_modes

/datum/milla_safe/update_atmos_modes/on_run(list/turfs)
	for(var/turf/tile as anything in turfs)
		set_tile_atmos(tile, atmos_mode = tile.milla_atmos_mode())

/turf/simulated/proc/update_hotspot(update_interval)
	// This is a horrible (but fast) way to do this. Don't copy it.
	// It's only used here because we know we're in safe code and this method is called a ton.
	var/datum/gas_mixture/air
	var/fuel_burnt = 0
	var/obj/effect/hotspot/current_hotspot = active_hotspot
	var/milla_tick = SSair.milla_tick
	if(QDELETED(current_hotspot))
		if(isnull(bound_air) || bound_air.lastread < milla_tick)
			air = get_air()
		else
			air = bound_air

		fuel_burnt = air.fuel_burnt()

		if(fuel_burnt < 0.001)
			return FALSE

		current_hotspot = new(src)
		active_hotspot = current_hotspot
		current_hotspot.update_interval = update_interval
		current_hotspot.update_tick = rand(0, update_interval - 1)

	if(current_hotspot.data_tick != milla_tick)
		if(!air)
			if(isnull(bound_air) || bound_air.lastread < milla_tick)
				air = get_air()
			else
				air = bound_air
			fuel_burnt = air.fuel_burnt()
		if(air.hotspot_volume() > 0)
			current_hotspot.temperature = air.hotspot_temperature()
			current_hotspot.volume = air.hotspot_volume() * CELL_VOLUME
		else
			current_hotspot.temperature = air.temperature()
			current_hotspot.volume = CELL_VOLUME
		current_hotspot.coldfire_possible = !!air.moles[/datum/gas/freon]
	else
		fuel_burnt = current_hotspot.fuel_burnt

	if(fuel_burnt < 0.001)
		// If it's old, delete it.
		if(current_hotspot.death_timer < SSair.machinery_tick)
			QDEL_NULL(active_hotspot)
			return FALSE
		else
			return TRUE

	// In SSair's hotspot stage these run later, while the MILLA tick runs (SSair.process_deferred_effects()).
	if(SSair.deferring_effects)
		SSair.deferred_exposures += current_hotspot
	else
		current_hotspot.perform_exposure()

	// Counted in machinery windows, so a burnt-out hotspot lingers the same game time however fast the air cycle runs.
	current_hotspot.death_timer = SSair.machinery_tick + 4

	if(current_hotspot.update_tick == 0)
		if(SSair.deferring_effects)
			SSair.deferred_visuals += current_hotspot
		else
			current_hotspot.update_visuals(current_hotspot.fuel_burnt)
		current_hotspot.update_interval = update_interval
	current_hotspot.update_tick = (current_hotspot.update_tick + 1) % update_interval
	return TRUE

/turf/simulated/proc/update_wind()
	if(wind_tick != SSair.milla_tick)
		if(!QDELETED(wind_effect))
			wind_effect.fade_out()
		wind_effect = null
		wind_tick = null
		return FALSE

	if(QDELETED(wind_effect))
		wind_effect = new(src)
	wind_effect.show_wind(wind_x, wind_y, SSair.air_push_force_scale * wind_strength)
	return TRUE

/// Do not call this directly. Use get_readonly_air or implement /datum/milla_safe.
/turf/proc/private_unsafe_get_air()
	RETURN_TYPE(/datum/gas_mixture)
	if(isnull(bound_air))
		SSair.bind_turf(src)
	return bound_air

/// Gets a read-only version of this tile's air. Do not use if you intend to modify the air later, implement /datum/milla_safe instead.
/turf/proc/get_air()
	RETURN_TYPE(/datum/gas_mixture)
	// This is one of two intended places to call this otherwise-unsafe proc.
	var/datum/gas_mixture/bound_to_turf/air = private_unsafe_get_air()
	// milla_tick counts spawned ticks, so while one runs, MILLA may still serve the air from before it. Such a read is stamped
	// half a tick back: further reads during the tick reuse it, and the first read after the tick fetches its result.
	var/read_tick = SSair.milla_idle ? SSair.milla_tick : SSair.milla_tick - 0.5
	if(air.lastread < read_tick)
		var/list/milla_tile = new/list(MILLA_TILE_SIZE)
		get_tile_atmos(src, milla_tile)
		air.lastread = read_tick
		air.copy_from_milla(milla_tile)
		air.dirty = FALSE
		air.synchronized = FALSE
	return air

/// Blindly releases air to this tile. Do not use if you care what the tile previously held, implement /datum/milla_safe instead.
/turf/proc/blind_release_air(datum/gas_mixture/air)
	var/datum/milla_safe/turf_blind_release/milla = new()
	milla.invoke_async(src, air)

/datum/milla_safe/turf_blind_release

/datum/milla_safe/turf_blind_release/on_run(turf/T, datum/gas_mixture/air)
	get_turf_air(T).merge(air)

// Blindly sets the air in this tile. Do not use if you care what the tile previously held, implement /datum/milla_safe instead.
/turf/proc/blind_set_air(datum/gas_mixture/air)
	var/datum/milla_safe/turf_blind_set/milla = new()
	milla.invoke_async(src, air)

/datum/milla_safe/turf_blind_set

/datum/milla_safe/turf_blind_set/on_run(turf/T, datum/gas_mixture/air)
	get_turf_air(T).copy_from(air)

/turf/return_analyzable_air()
	return get_air()

/obj/effect/abstract/pressure_overlay
	name = null
	icon = 'icons/effects/effects.dmi'
	icon_state = "nothing"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	// I'm really not sure this is the right var for this, but it's what the suply shuttle is using to determine if anything is blocking a tile, so let's not do that.
	simulated = FALSE

	layer = OBJ_LAYER
	invisibility = 0

	var/image/overlay

/obj/effect/abstract/pressure_overlay/Initialize(mapload)
	. = ..()
	overlay = new(icon, src, "white")
	overlay.alpha = 0
	overlay.plane = ABOVE_LIGHTING_PLANE
	overlay.blend_mode = BLEND_OVERLAY
	overlay.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM

/obj/effect/abstract/pressure_overlay/onShuttleMove(turf/oldT, turf/T1, rotation, mob/requester)
	// No, I don't think I will.
	return FALSE

/obj/effect/abstract/pressure_overlay/singularity_pull(atom/singularity, current_size)
	// I am not a physical object, you have no control over me!
	return

/obj/effect/abstract/pressure_overlay/singularity_act()
	// I don't taste good, either!
	return

/turf/proc/ensure_pressure_overlay()
	if(isnull(pressure_overlay))
		for(var/obj/effect/abstract/pressure_overlay/found_overlay in src)
			pressure_overlay = found_overlay
	if(isnull(pressure_overlay))
		pressure_overlay = new(src)

	if(isnull(pressure_overlay.loc))
		// Not sure how exactly this happens, but I've seen it happen, so fix it.
		pressure_overlay.forceMove(src)

	if(isnull(pressure_overlay.overlay))
		pressure_overlay.Initialize()

	return pressure_overlay
/**
 * Checks whether the specified turf is blocked by something dense inside it, but ignores anything with the climbable trait
 *
 * Works similar to is_blocked_turf(), but ignores climbables and has less options. Primarily added for jaunting checks
 */
/turf/proc/is_blocked_turf_ignore_climbable()
	if(density)
		return TRUE

	for(var/atom/movable/atom_content as anything in contents)
		if(atom_content.density && !(atom_content.flags & ON_BORDER) && !HAS_TRAIT(atom_content, TRAIT_CLIMBABLE))
			return TRUE
	return FALSE

/// Builds with rods. This doesn't exist to be overridden, just to remove duplicate logic for turfs that want
/// To support floor tile creation
/// I'd make it a component, but one of these things is space. So no.
/turf/proc/build_with_rods(obj/item/stack/rods/used_rods, mob/user)
	var/obj/structure/lattice/catwalk_bait = locate(/obj/structure/lattice, src)
	var/obj/structure/lattice/catwalk/existing_catwalk = locate(/obj/structure/lattice/catwalk, src)
	if(existing_catwalk)
		to_chat(user, span_warning("There is already a catwalk here!"))
		return

	if(catwalk_bait)
		if(!used_rods.use(1))
			to_chat(user, span_warning("You need two rods to build a catwalk!"))
			return

		to_chat(user, span_notice("You construct a catwalk."))
		playsound(src, 'sound/weapons/genhit.ogg', 50, TRUE)
		catwalk_bait.replace_with_catwalk()
		return

	if(!used_rods.use(1))
		to_chat(user, span_warning("You need one rod to build a lattice."))
		return
	to_chat(user, span_notice("You construct a lattice."))
	playsound(src, 'sound/weapons/genhit.ogg', 50, TRUE)
	ReplaceWithLattice()

/turf/proc/add_blob_consume_component()
	return

// When our turf is washed, we may wash everything on top of the turf
// By default we will only wash mopable things (like blood or vomit)
// but you may optionally pass in all_contents = TRUE to wash everything
/turf/wash_tg(clean_types, all_contents = FALSE)
	. = ..()
	for(var/atom/movable/to_clean as anything in src)
		if(all_contents || HAS_TRAIT(to_clean, TRAIT_MOPABLE))
			. |= to_clean.wash_tg(clean_types)

/turf/proc/on_atom_inited(datum/source, atom/movable/movable)
	SIGNAL_HANDLER
	return
