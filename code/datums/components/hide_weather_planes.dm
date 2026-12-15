/**
 * Component that manages a list of plane masters that are dependent on weather
 * Force hides/shows them depending on the weather activity of their z stack
 * Transparency is achieved by manipulating the alpha of the planes that are visible
 * Applied to the plane master group that owns them
 */
/datum/component/hide_weather_planes
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS
	var/list/datum/weather/active_weather = list()
	var/list/atom/movable/screen/plane_master/plane_masters = list()

/datum/component/hide_weather_planes/Initialize(atom/movable/screen/plane_master/care_about)
	if(!istype(parent, /datum/plane_master_group))
		return COMPONENT_INCOMPATIBLE
	var/datum/plane_master_group/home = parent
	plane_masters += care_about
	RegisterSignal(care_about, COMSIG_QDELETING, PROC_REF(plane_master_deleted))

	var/list/starting_signals = list()
	var/list/ending_signals = list()
	for(var/datum/weather/weather_type as anything in typesof(/datum/weather))
		starting_signals += COMSIG_WEATHER_TELEGRAPH(weather_type)
		ending_signals += COMSIG_WEATHER_END(weather_type)

	RegisterSignals(SSdcs, starting_signals, PROC_REF(weather_started))
	RegisterSignals(SSdcs, ending_signals, PROC_REF(weather_finished))

	if(home.our_hud)
		attach_hud(home.our_hud)
	else
		RegisterSignal(home, COMSIG_GROUP_HUD_CHANGED, PROC_REF(new_hud_attached))

/datum/component/hide_weather_planes/Destroy(force)
	hide_planes()
	active_weather = null
	plane_masters = null
	return ..()

/datum/component/hide_weather_planes/InheritComponent(datum/component/new_comp, i_am_original, atom/movable/screen/plane_master/care_about)
	if(!i_am_original)
		return

	var/datum/plane_master_group/home = parent
	var/mob/our_lad = home.our_hud?.mymob
	var/atom/perspective = our_lad?.client?.eye || our_lad
	var/our_offset = GET_TURF_PLANE_OFFSET(perspective)
	plane_masters += care_about
	RegisterSignal(care_about, COMSIG_QDELETING, PROC_REF(plane_master_deleted))
	if(!length(active_weather))
		care_about.hide_plane(our_lad)
		return

	//If there's weather to care about we unhide our new plane and adjust its alpha
	care_about.disable_alpha()
	care_about.unhide_plane(our_lad)
	if(care_about.offset >= our_offset)
		care_about.enable_alpha()
	else
		care_about.disable_alpha()
	if(istype(care_about, /atom/movable/screen/plane_master/weather))
		var/atom/movable/screen/plane_master/weather/weather_plate = care_about
		weather_plate.update_state()
	else if(istype(care_about, /atom/movable/screen/plane_master/weather_glow))
		var/atom/movable/screen/plane_master/weather_glow/glow_plate = care_about
		glow_plate.update_state()

/datum/component/hide_weather_planes/proc/new_hud_attached(datum/source, datum/hud/old_hud, datum/hud/new_hud)
	SIGNAL_HANDLER
	if(old_hud)
		UnregisterSignal(old_hud, COMSIG_HUD_Z_CHANGED, PROC_REF(z_changed))
		if(old_hud.mymob)
			UnregisterSignal(old_hud.mymob, COMSIG_MOB_HUD_REFRESHED)
	attach_hud(new_hud)

/datum/component/hide_weather_planes/proc/attach_hud(datum/hud/new_hud)
	if(!new_hud)
		return
	RegisterSignal(new_hud, COMSIG_HUD_Z_CHANGED, PROC_REF(z_changed))
	if(new_hud.mymob)
		RegisterSignal(new_hud.mymob, COMSIG_MOB_HUD_REFRESHED, PROC_REF(hud_refreshed))
	var/mob/eye = new_hud.mymob?.client?.eye
	var/turf/eye_location = get_turf(eye)
	z_changed(new_hud, eye_location?.z)

/// Re-evaluate visibility after a full HUD rebuild (login, ghost re-entry, HUD refresh).
/datum/component/hide_weather_planes/proc/hud_refreshed(datum/source, datum/hud/refreshed)
	SIGNAL_HANDLER
	var/datum/plane_master_group/home = parent
	var/mob/our_lad = home?.our_hud?.mymob
	var/atom/perspective = our_lad?.client?.eye || our_lad
	var/turf/viewing_from = get_turf(perspective)
	if(!viewing_from)
		return
	z_changed(null, viewing_from.z)

/datum/component/hide_weather_planes/proc/plane_master_deleted(atom/movable/screen/plane_master/source)
	SIGNAL_HANDLER
	plane_masters -= source

/**
 * Unhides the relevant planes for the weather to be visible and manipulated.
 * Also updates the alpha of the planes so enabled planes are either fully opaque or fully transparent
 */
/datum/component/hide_weather_planes/proc/display_planes()
	var/datum/plane_master_group/home = parent
	var/mob/our_lad = home.our_hud?.mymob
	var/atom/perspective = our_lad?.client?.eye || our_lad
	var/our_offset = GET_TURF_PLANE_OFFSET(perspective)
	// The glow layer is only meaningful next to the particle weather, so do not let the offset pass
	// switch it back on for clients that turned particles off. Their own update_state() re-applies it.
	var/allow_glow = client_wants_particle_weather(our_lad?.canon_client)
	for(var/atom/movable/screen/plane_master/weather_concious as anything in plane_masters)
		weather_concious.unhide_plane(our_lad)
		if(weather_concious.offset >= our_offset && (allow_glow || !istype(weather_concious, /atom/movable/screen/plane_master/weather_glow)))
			weather_concious.enable_alpha()
		else
			weather_concious.disable_alpha()
		// Pref-sensitive planes must re-apply their alpha after the offset pass.
		if(istype(weather_concious, /atom/movable/screen/plane_master/weather))
			var/atom/movable/screen/plane_master/weather/weather_plate = weather_concious
			weather_plate.update_state()
		else if(istype(weather_concious, /atom/movable/screen/plane_master/weather_glow))
			var/atom/movable/screen/plane_master/weather_glow/glow_plate = weather_concious
			glow_plate.update_state()

///Hides the planes from the mob when no weather is occuring
/datum/component/hide_weather_planes/proc/hide_planes()
	var/datum/plane_master_group/home = parent
	var/mob/our_lad = home.our_hud?.mymob
	for(var/atom/movable/screen/plane_master/weather_concious as anything in plane_masters)
		weather_concious.hide_plane(our_lad)

/datum/component/hide_weather_planes/proc/z_changed(datum/source, new_z)
	SIGNAL_HANDLER
	active_weather = list()
	if(!SSmapping.initialized)
		return

	var/list/connected_levels = SSmapping.get_connected_levels(new_z)
	for(var/datum/weather/active as anything in SSweather.processing)
		if(length(connected_levels & active.impacted_z_levels))
			active_weather += WEAKREF(active)

	if(length(active_weather))
		display_planes()
	else
		hide_planes()

/// Forgets weather datums that were deleted without sending COMSIG_WEATHER_END, so they cannot pin the planes on forever.
/datum/component/hide_weather_planes/proc/prune_active_weather()
	var/list/still_active = list()
	for(var/datum/weakref/weather_ref as anything in active_weather)
		var/datum/weather/still_alive = weather_ref.resolve()
		if(QDELETED(still_alive))
			continue
		still_active += weather_ref
	active_weather = still_active

/datum/component/hide_weather_planes/proc/weather_started(datum/source, datum/weather/starting)
	SIGNAL_HANDLER
	prune_active_weather()
	var/datum/plane_master_group/home = parent
	var/mob/eye = home.our_hud?.mymob?.client?.eye
	var/turf/viewing_from = get_turf(eye)
	if(!viewing_from)
		return

	var/list/connected_levels = SSmapping.get_connected_levels(viewing_from)
	if(length(connected_levels & starting.impacted_z_levels))
		active_weather += WEAKREF(starting)

	if(!length(active_weather))
		hide_planes()
		return
	display_planes()

/datum/component/hide_weather_planes/proc/weather_finished(datum/source, datum/weather/stopping)
	SIGNAL_HANDLER
	// WEAKREF() returns null for a datum that is already being deleted, which is exactly the case when this
	// signal comes from Destroy(). Reuse the reference we stored instead of making a new one.
	var/datum/weakref/stopping_ref = stopping.weak_reference
	if(stopping_ref)
		active_weather -= stopping_ref
	prune_active_weather()

	if(length(active_weather))
		return
	hide_planes()
