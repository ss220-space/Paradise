/datum/config_entry/flag/bones_can_break
	default = TRUE

/datum/config_entry/flag/revival_cloning
	default = TRUE

/datum/config_entry/number/revival_brain_life
	default = -1
	integer = FALSE
	min_val = -1

/datum/config_entry/number/revival_pod_plants
	default = 1

/datum/config_entry/flag/auto_toggle_ooc_during_round

/datum/config_entry/number/shuttle_refuel_delay
	default = 12000
	integer = FALSE
	min_val = 0

/// How fast a hull breach vents in MILLA's flux air model: the conductance from a tile to space per game second. Read once when SSair starts. MILLA clamps it to 230-840; 840 vents a 10x10 room to 10 % pressure in about 0.75 s, 230 in about 1.5 s.
/datum/config_entry/number/milla_vent_conductance
	default = 230
	integer = FALSE

/// Wind push force scale: F = scale * q, q = |flow|^2 * MOLES_CELLSTANDARD / moles the dynamic pressure of the wind MILLA reports. Read by SSair at the start of each air cycle.
/datum/config_entry/number/air_push_force_scale
	default = AIR_PUSH_FORCE_SCALE_DEFAULT
	integer = FALSE
	min_val = 0

/// Wind push: the force ratio r = F / R at which a mob hears the wind.
/datum/config_entry/number/air_push_r_sound
	default = AIR_PUSH_R_SOUND_DEFAULT
	integer = FALSE
	min_val = 0

/// Wind push: the force ratio r at which a movable staggers one step.
/datum/config_entry/number/air_push_r_stagger
	default = AIR_PUSH_R_STAGGER_DEFAULT
	integer = FALSE
	min_val = 0

/// Wind push: the force ratio r at which a movable slips.
/datum/config_entry/number/air_push_r_slip
	default = AIR_PUSH_R_SLIP_DEFAULT
	integer = FALSE
	min_val = 0

/// Wind push: the force ratio r at which a movable is thrown.
/datum/config_entry/number/air_push_r_throw
	default = AIR_PUSH_R_THROW_DEFAULT
	integer = FALSE
	min_val = 0

/// Wind push: the most wind throws per game second on the whole server; the rest slip instead.
/datum/config_entry/number/air_push_throw_cap
	default = AIR_PUSH_THROW_CAP_DEFAULT
	min_val = 0

/datum/config_entry/keyed_list/multiplicative_movespeed
	restart_to_unset = TRUE
	key_mode = KEY_MODE_TYPE
	value_mode = VALUE_MODE_NUM

/datum/config_entry/keyed_list/multiplicative_movespeed/ValidateAndSet()
	. = ..()
	if(.)
		update_config_movespeed_type_lookup(update_mobs = TRUE)

/datum/config_entry/keyed_list/multiplicative_movespeed/vv_edit_var(var_name, var_value)
	. = ..()
	if(. && (var_name == NAMEOF(src, config_entry_value)))
		update_config_movespeed_type_lookup(update_mobs = TRUE)

/datum/config_entry/number/movedelay //Used for modifying movement speed for mobs.
	restart_to_unset = TRUE
	abstract_type = /datum/config_entry/number/movedelay

/datum/config_entry/number/movedelay/ValidateAndSet()
	. = ..()
	if(.)
		update_mob_config_movespeeds()

/datum/config_entry/number/movedelay/vv_edit_var(var_name, var_value)
	. = ..()
	if(. && (var_name == NAMEOF(src, config_entry_value)))
		update_mob_config_movespeeds()

/datum/config_entry/number/movedelay/run_delay
	integer = FALSE

/datum/config_entry/number/movedelay/run_delay/ValidateAndSet()
	. = ..()
	var/datum/movespeed_modifier/config_walk_run/M = get_cached_movespeed_modifier(/datum/movespeed_modifier/config_walk_run/run)
	M.sync()

/datum/config_entry/number/movedelay/walk_delay
	integer = FALSE

/datum/config_entry/number/movedelay/walk_delay/ValidateAndSet()
	. = ..()
	var/datum/movespeed_modifier/config_walk_run/M = get_cached_movespeed_modifier(/datum/movespeed_modifier/config_walk_run/walk)
	M.sync()

/datum/config_entry/flag/allow_ai // allow ai job
	default = TRUE

/datum/config_entry/flag/reactionary_explosions //If we use reactionary explosions, explosions that react to walls and doors

/datum/config_entry/flag/allow_random_events // Enables random events mid-round when set

/datum/config_entry/flag/forbid_station_traits

/datum/config_entry/number/traitor_objectives_amount
	default = 2
	min_val = 0

/datum/config_entry/flag/humans_need_surnames

/datum/config_entry/number/bombcap
	restart_to_unset = TRUE
	default = 14
	min_val = 4

/datum/config_entry/number/bombcap/ValidateAndSet(str_val)
	. = ..()
	if(.)
		GLOB.max_ex_devastation_range = round(config_entry_value / 4)
		GLOB.max_ex_heavy_range = round(config_entry_value / 2)
		GLOB.max_ex_light_range = config_entry_value
		GLOB.max_ex_flash_range = config_entry_value
		GLOB.max_ex_flame_range = config_entry_value

/datum/config_entry/number/cubemonkey_cap
	default = 20
	min_val = 0

/datum/config_entry/number/overflow_cap
	default = 20
	min_val = -1
