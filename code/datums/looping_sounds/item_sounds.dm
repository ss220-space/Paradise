/datum/looping_sound/tape_recorder_hiss
	mid_sounds = list('sound/items/taperecorder/taperecorder_hiss_mid.ogg' = 1)
	start_sound = list('sound/items/taperecorder/taperecorder_hiss_start.ogg' = 1)
	volume = 10

/datum/looping_sound/ambulance_alarm/justice
	mid_length = 1.5 SECONDS
	falloff_distance = 4
	falloff_exponent = 4
	volume = 40

/datum/looping_sound/chainsaw
	start_sound = list('sound/weapons/chainsaw_start.ogg' = 1)
	start_length = 0.85 SECONDS
	mid_sounds = list('sound/weapons/chainsaw_loop.ogg' = 1)
	mid_length = 0.85 SECONDS
	end_sound = list('sound/weapons/chainsaw_stop.ogg' = 1)
	end_volume = 35
	volume = 40
	ignore_walls = FALSE
	use_sound_tokens = TRUE

/datum/looping_sound/tesla_cannon
	start_sound = list('sound/weapons/gun/tesla/tesla_start.ogg' = 1)
	start_volume = 100
	start_length = 200 MILLISECONDS
	mid_sounds = list('sound/weapons/gun/tesla/tesla_loop.ogg' = 1)
	mid_length = 3.8 SECONDS
	end_sound = list('sound/weapons/gun/tesla/power_breaker_fan.ogg' = 1)
	end_volume = 15
	ignore_walls = FALSE
	reserve_random_channel = TRUE
	use_sound_tokens = TRUE

/datum/looping_sound/fpv_drone
	mid_sounds = list('sound/items/drone_fly.ogg' = 1)
	mid_length = 5 SECONDS
	volume = 40
	use_sound_tokens = TRUE
