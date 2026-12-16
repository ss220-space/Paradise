/obj/effect/decal/cleanable
	abstract_type = /obj/effect/decal/cleanable
	layer = CLEANABLES_LAYER
	flags = UNPAINTABLE
	/// The type of cleaning required to clean the decal. See __DEFINES/cleaning.dm for the options
	var/clean_type = CLEAN_TYPE_LIGHT_DECAL
	var/list/random_icon_states = list()
	var/bloodiness = 0 //0-100, amount of blood in this decal, used for making footprints and affecting the alpha of bloody footprints
	var/mergeable_decal = TRUE //when two of these are on a same tile or do we need to merge them into just one?
	/// If TRUE, gains TRAIT_MOPABLE on init - thus this cleanable will cleaned if its turf is cleaned
	/// Set to FALSE for things that hang high on the walls or things which generally shouldn't be mopped up
	var/is_mopped = TRUE
	/// If TRUE, this decal can be gradually washed away by rain and similar cleaning weathers.
	/// Set to FALSE for decals that should never be cleaned by weather (ritual circles, permanent stains, etc).
	var/washable_by_rain = TRUE
	/// Internal guard: TRUE while fade_and_disappear() is playing, so SSweather skips this decal.
	var/cleaning_animation = FALSE
	/// Area this decal is bucketed under in SSweather.cleanables_by_area; kept in sync on move.
	var/area/cleanable_area

/obj/effect/decal/cleanable/Initialize(mapload)
	. = ..()
	if(length(random_icon_states))
		icon_state = pick(random_icon_states)
		base_icon_state = icon_state

	if(isturf(loc))
		var/my_type = src.type
		for(var/obj/effect/decal/cleanable/other in loc)
			if(other != src && other.type == my_type && !QDELETED(other) && replace_decal(other))
				return INITIALIZE_HINT_QDEL

	if(smooth)
		QUEUE_SMOOTH(src)
		QUEUE_SMOOTH_NEIGHBORS(src)

	if(is_mopped)
		ADD_TRAIT(src, TRAIT_MOPABLE, INNATE_TRAIT)

	var/turf/our_turf = get_turf(src)
	if(our_turf && is_station_level(our_turf.z))
		SSblackbox.record_feedback("tally", "station_mess_created", 1, name)

	SSweather.register_cleanable(src)

/obj/effect/decal/cleanable/Destroy()
	SSweather.unregister_cleanable(src)

	var/turf/our_turf = get_turf(src)
	if(our_turf && is_station_level(our_turf.z))
		SSblackbox.record_feedback("tally", "station_mess_destroyed", 1, name)

	if(smooth)
		QUEUE_SMOOTH_NEIGHBORS(src)

	return ..()

/obj/effect/decal/cleanable/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	// Keep the SSweather area bucket in sync if the decal is moved (shuttle moves, admin edits).
	SSweather.register_cleanable(src)

/// Check if we should give up in favor of the pre-existing decal
/obj/effect/decal/cleanable/proc/replace_decal(obj/effect/decal/cleanable/other)
	if(mergeable_decal)
		return TRUE

/obj/effect/decal/cleanable/proc/can_bloodcrawl_in()
	return FALSE

/obj/effect/decal/cleanable/is_cleanable()
	return TRUE

/obj/effect/decal/cleanable/wash_tg(clean_types)
	. = ..()
	if(. || clean_types & clean_type)
		qdel(src)
		. |= COMPONENT_CLEANED|COMPONENT_CLEANED_GAIN_XP

/obj/effect/decal/cleanable/proc/fade_and_disappear()
	if(cleaning_animation)
		return
	cleaning_animation = TRUE
	var/fade_time = rand(3, 7) SECONDS
	animate(src, alpha = 0, time = fade_time)
	QDEL_IN(src, fade_time + 1)
