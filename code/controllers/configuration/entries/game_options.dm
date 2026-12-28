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

// The air settings are read by SSair at the start of each air cycle, so an edit works at once. MILLA clamps the first three to the same ranges (AIR_BREACH_MIN and the like in rust/src/milla/constants.rs).

/// How fast a hole to space empties its room, as a multiple of MILLA's vent conductance.
/datum/config_entry/number/air_breach_speed
	default = 0.5
	integer = FALSE
	min_val = 0.25
	max_val = 3.65

/// How fast air moves between tiles and rooms, as a multiple of MILLA's tile conductance.
/datum/config_entry/number/air_spread
	default = 1
	integer = FALSE
	min_val = 0.25
	max_val = 1.5

/// How fast gases mix in still air, as a multiple of MILLA's mixing rate.
/datum/config_entry/number/air_mixing_scale
	default = 1
	integer = FALSE
	min_val = 0
	max_val = 1

/// Game time between the starts of two air cycles, in seconds; SSair also keeps it at one server tick or more. The top is SSair's milla_max_tick_time, the bottom the shortest tick MILLA takes.
/datum/config_entry/number/air_cycle_wait
	default = 0.1
	integer = FALSE
	min_val = 0.05
	max_val = 0.25

/// How hard moving air drags people and objects: multiplies the wind push force, and nothing else.
/datum/config_entry/number/air_pull
	default = 1
	integer = FALSE
	min_val = 0
	max_val = 2

/// Wind push force scale at AIR_PULL 1: F = scale * q, q = |flow|^2 * MOLES_CELLSTANDARD / moles the dynamic pressure of the wind MILLA reports. Read by SSair at the start of each air cycle.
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
