/// Metal sheets and sandstone bricks a sauna stove is built from
#define SAUNA_STOVE_METAL 5
#define SAUNA_STOVE_SANDSTONE 10
/// How long it takes to fix the stove to the floor or free it, and to take it apart
#define SAUNA_STOVE_WRENCH_TIME (2 SECONDS)
#define SAUNA_STOVE_CROWBAR_TIME (4 SECONDS)

/**
 * A wood stove with stones on top.
 *
 * The fire heats the stones, and the stones warm the air around the stove. Water poured on hot stones turns into vapor.
 * While the stones are hot, a small area around the stove keeps its heat, and people in its hot and humid air are in a sauna, see /datum/status_effect/sauna.
 */
/obj/structure/sauna_stove
	name = "sauna stove"
	desc = "Дровяная печь для бани. Огонь греет камни, а камни — воздух. Если плеснуть на раскалённые камни воды, пойдёт пар."
	icon = 'icons/obj/bonfire.dmi'
	icon_state = "brazier"
	base_icon_state = "brazier"
	density = TRUE
	resistance_flags = FIRE_PROOF
	light_color = LIGHT_COLOR_FIRE
	/// Whether the wood burns
	var/burning = FALSE
	/// Heat the wood in the stove still holds, in joules
	var/wood_heat = 0
	/// Heat of the stones counted from T20C, in joules
	var/stones_heat = 0
	/// world.time up to which the heat is worked out, null until the first pass after the stove was lit
	var/last_pass
	/// Whether the last pass left the stove cold, with nothing to give to the air
	var/at_rest = FALSE
	/// The area that keeps its heat for this stove
	var/area/heated_area
	/// The looping sound effect that is played while burning
	var/datum/looping_sound/burning/burning_loop

/obj/structure/sauna_stove/get_ru_names()
	return alist(
		NOMINATIVE = "банная печь",
		GENITIVE = "банной печи",
		DATIVE = "банной печи",
		ACCUSATIVE = "банную печь",
		INSTRUMENTAL = "банной печью",
		PREPOSITIONAL = "банной печи",
	)

/obj/structure/sauna_stove/Initialize(mapload)
	. = ..()
	burning_loop = new(src)
	RegisterSignal(src, COMSIG_EXIT_AREA, PROC_REF(on_exit_area))

/obj/structure/sauna_stove/Destroy()
	STOP_PROCESSING(SSobj, src)
	QDEL_NULL(burning_loop)
	set_heated_area(null)
	return ..()

/obj/structure/sauna_stove/update_icon_state()
	icon_state = "[base_icon_state][burning ? "_on_fire" : ""]"

/obj/structure/sauna_stove/examine(mob/user)
	. = ..()
	. += span_notice(burning ? "В топке горит огонь." : "Огонь не горит.")
	var/planks = CEILING(wood_heat / SAUNA_PLANK_HEAT, 1)
	. += span_notice(planks ? "Дров в топке: <b>[planks]</b> из [SAUNA_MAX_PLANKS]." : "В топке нет дров.")
	if(is_hot())
		. += span_warning("Камни раскалены примерно до <b>[round(stones_temperature() - T0C, 5)] °C</b>.")
	else
		. += span_notice("Камни не горячее <b>[CEILING(stones_temperature() - T0C, 5)] °C</b>.")
	if(!anchored)
		. += span_notice("Печь не прикручена к полу.")

/// Temperature of the stones, in kelvin
/obj/structure/sauna_stove/proc/stones_temperature()
	return T20C + stones_heat / SAUNA_STONES_CAPACITY

/// Whether the stones are too hot to work on the stove
/obj/structure/sauna_stove/proc/is_hot()
	return stones_temperature() > SAUNA_HOT_STONES

/// Whether the stove can be fixed, freed and taken apart
/obj/structure/sauna_stove/proc/is_cold()
	return !burning && !is_hot()

// MARK: Building

/obj/structure/sauna_stove/wrench_act(mob/living/user, obj/item/tool)
	. = ITEM_INTERACT_BLOCKING
	if(!can_wrench(user) || !tool.use_tool(src, user, SAUNA_STOVE_WRENCH_TIME, volume = tool.tool_volume) || !can_wrench(user))
		return
	set_anchored(!anchored)
	balloon_alert(user, anchored ? "прикручено" : "откручено")
	return ITEM_INTERACT_SUCCESS

/// Whether the stove can be fixed to the floor or freed. Tells the user why not.
/obj/structure/sauna_stove/proc/can_wrench(mob/living/user)
	if(!is_cold())
		balloon_alert(user, "сначала остудите!")
		return FALSE
	if(!anchored && !isfloorturf(loc))
		balloon_alert(user, "нужен пол!")
		return FALSE
	return TRUE

/obj/structure/sauna_stove/crowbar_act(mob/living/user, obj/item/tool)
	. = ITEM_INTERACT_BLOCKING
	if(!can_take_apart(user) || !tool.use_tool(src, user, SAUNA_STOVE_CROWBAR_TIME, volume = tool.tool_volume) || !can_take_apart(user))
		return
	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] разбира[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."),
		span_notice("Вы разбираете [declent_ru(ACCUSATIVE)]."),
	)
	deconstruct(TRUE)
	return ITEM_INTERACT_SUCCESS

/// Whether the stove can be taken apart. Tells the user why not.
/obj/structure/sauna_stove/proc/can_take_apart(mob/living/user)
	if(!is_cold())
		balloon_alert(user, "сначала остудите!")
		return FALSE
	if(anchored)
		balloon_alert(user, "сначала открутите!")
		return FALSE
	return TRUE

/obj/structure/sauna_stove/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		var/turf/place = drop_location()
		var/share = disassembled ? 1 : 0.5
		new /obj/item/stack/sheet/metal(place, round(SAUNA_STOVE_METAL * share))
		new /obj/item/stack/sheet/mineral/sandstone(place, round(SAUNA_STOVE_SANDSTONE * share))
		var/planks = round(wood_heat / SAUNA_PLANK_HEAT)
		if(disassembled && planks)
			new /obj/item/stack/sheet/wood(place, planks)
	return ..()

// MARK: Fire

/obj/structure/sauna_stove/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/stack/sheet/wood))
		return add_wood(user, tool)
	if(tool.reagents && tool.is_open_container())
		return splash(user, tool)
	if(tool.get_temperature())
		return light_with(user, tool)
	return ..()

/// Puts in as many planks as fit
/obj/structure/sauna_stove/proc/add_wood(mob/living/user, obj/item/stack/sheet/wood/wood)
	var/planks = min(wood.get_amount(), round(SAUNA_MAX_PLANKS - wood_heat / SAUNA_PLANK_HEAT))
	if(planks < 1)
		balloon_alert(user, "нет места!")
		return ITEM_INTERACT_BLOCKING
	if(!wood.use(planks))
		return ITEM_INTERACT_BLOCKING
	wood_heat += planks * SAUNA_PLANK_HEAT
	add_fingerprint(user)
	balloon_alert(user, "дрова подброшены")
	return ITEM_INTERACT_SUCCESS

/// Lights the wood with a hot object
/obj/structure/sauna_stove/proc/light_with(mob/living/user, obj/item/tool)
	var/problem
	if(burning)
		problem = "уже горит!"
	else if(!anchored)
		problem = "сначала прикрутите!"
	else if(wood_heat <= 0)
		problem = "нет дров!"
	if(problem)
		balloon_alert(user, problem)
		return ITEM_INTERACT_BLOCKING
	add_fingerprint(user)
	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] разжига[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."),
		span_notice("Вы разжигаете [declent_ru(ACCUSATIVE)]."),
	)
	add_misc_logs(user, "lit a sauna stove", src)
	ignite()
	return ITEM_INTERACT_SUCCESS

/// Lights the wood
/obj/structure/sauna_stove/proc/ignite()
	if(burning || wood_heat <= 0)
		return
	burning = TRUE
	at_rest = FALSE
	burning_loop.start()
	set_light(3, l_on = TRUE)
	update_icon(UPDATE_ICON_STATE)
	if(!(datum_flags & DF_ISPROCESSING))
		last_pass = null
		START_PROCESSING(SSobj, src)

/// Puts the fire out. The wood that is left stays in the stove, and the stones cool down by themselves.
/obj/structure/sauna_stove/extinguish()
	. = ..()
	if(!burning)
		return
	burning = FALSE
	burning_loop.stop()
	set_light_on(FALSE)
	update_icon(UPDATE_ICON_STATE)

// MARK: Heat

/obj/structure/sauna_stove/process()
	if(burning && wood_heat <= 0)
		extinguish()
	update_heated_area()
	if(at_rest)
		return PROCESS_KILL
	warm_people()
	var/datum/milla_safe/sauna_stove_pass/milla = new()
	milla.invoke_async(src)

/// One pass of a sauna stove over the air around it
/datum/milla_safe/sauna_stove_pass

/datum/milla_safe/sauna_stove_pass/on_run(obj/structure/sauna_stove/stove)
	if(QDELETED(stove))
		return
	var/list/airs = list()
	for(var/turf/tile as anything in stove.warmed_turfs())
		airs += get_turf_air(tile)
	stove.work_until_now(airs)

/// The stove's own turf and the turfs of the same area next to it that share its air
/obj/structure/sauna_stove/proc/warmed_turfs()
	. = list()
	var/turf/center = loc
	if(!isturf(center) || center.blocks_air)
		return
	. += center
	for(var/turf/neighbor as anything in center.GetAtmosAdjacentTurfs())
		if(neighbor.loc == center.loc)
			. += neighbor

/**
 * Works off the game time since the last pass over the air of the warmed turfs, `airs`.
 *
 * The first pass only starts the clock, so the time a stove stood cold doesn't count.
 */
/obj/structure/sauna_stove/proc/work_until_now(list/datum/gas_mixture/airs)
	if(isnull(last_pass))
		last_pass = world.time
		return
	var/elapsed = (world.time - last_pass) / (1 SECONDS)
	if(elapsed <= 0)
		return
	last_pass = world.time
	var/gave_heat = work(airs, elapsed)
	if(!burning && stones_heat > 0)
		stones_heat *= NUM_E ** (-elapsed / SAUNA_STONES_COOLING_TIME)
	at_rest = !gave_heat && is_cold()

/**
 * Burns wood and warms the air of the turfs, `airs`, for `seconds`. Returns FALSE, with no air changed, if the stones gave the air nothing.
 *
 * It goes in short steps, so that passes of any length come to the same result. The air is written once, at the end.
 */
/obj/structure/sauna_stove/proc/work(list/datum/gas_mixture/airs, seconds)
	var/air_count = length(airs)
	var/list/temperatures = list()
	var/list/capacities = list()
	var/list/gains = list()
	for(var/datum/gas_mixture/air as anything in airs)
		temperatures += air.temperature()
		capacities += air.heat_capacity()
		gains += 0

	var/steps = CEILING(seconds / SAUNA_HEAT_STEP, 1)
	var/step_length = seconds / steps
	var/conductance = air_count ? SAUNA_HEAT_TRANSFER * step_length / air_count : 0
	for(var/step in 1 to steps)
		burn_wood(step_length)
		var/stones = stones_temperature()
		var/given = 0
		for(var/i in 1 to air_count)
			var/capacity = capacities[i]
			var/temperature = temperatures[i]
			var/gap = stones - temperature
			if(capacity <= 0 || gap <= SAUNA_REST_TEMPERATURE || temperature >= SAUNA_AIR_LIMIT)
				continue
			// Thin air stops at the temperature of the stones or at the limit within a step.
			var/heat = min(conductance * gap, capacity * min(gap, SAUNA_AIR_LIMIT - temperature))
			gains[i] += heat
			temperatures[i] += heat / capacity
			given += heat
		stones_heat -= given

	. = FALSE
	for(var/i in 1 to air_count)
		if(!gains[i])
			continue
		var/datum/gas_mixture/air = airs[i]
		air.set_temperature(air.temperature() + gains[i] / capacities[i])
		. = TRUE

/// Burns wood for `seconds`, as far as there is any and the stones can take its heat
/obj/structure/sauna_stove/proc/burn_wood(seconds)
	if(!burning)
		return
	var/most_heat = SAUNA_STONES_CAPACITY * (SAUNA_STONES_LIMIT - T20C)
	var/heat = clamp(most_heat - stones_heat, 0, min(SAUNA_FIRE_POWER * seconds, wood_heat))
	stones_heat += heat
	wood_heat -= heat

// MARK: Steam

/// Pours one portion of a container on the stones. What doesn't boil stays in the container.
/obj/structure/sauna_stove/proc/splash(mob/living/user, obj/item/container)
	var/datum/reagents/holder = container.reagents
	var/water = holder.get_reagent_amount(/datum/reagent/water)
	var/problem
	if(!holder.total_volume)
		problem = "пусто!"
	else if(water != holder.total_volume)
		problem = "нужна чистая вода!"
	if(problem)
		balloon_alert(user, problem)
		return ITEM_INTERACT_BLOCKING
	var/obj/item/reagent_containers/portioned = container
	if(istype(portioned) && portioned.amount_per_transfer_from_this > 0)
		water = min(water, portioned.amount_per_transfer_from_this)
	var/boiled = boil(holder, water)
	if(!boiled)
		balloon_alert(user, "камни недостаточно горячие!")
		return ITEM_INTERACT_BLOCKING
	add_fingerprint(user)
	playsound(src, 'sound/effects/wounds/sizzle1.ogg', 50, TRUE)
	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] плеска[PLUR_ET_YUT(user)] воду на камни. Они шипят, и поднимается пар."),
		span_notice("Вы плескаете воду на камни. Они шипят, и поднимается пар."),
	)
	return ITEM_INTERACT_SUCCESS

/// Turns up to `units` of the water in `holder` into vapor, as much as the heat of the stones over the boiling point can. Returns the units boiled.
/obj/structure/sauna_stove/proc/boil(datum/reagents/holder, units)
	if(!length(warmed_turfs()))
		return 0
	var/spare_heat = (stones_temperature() - POOL_BOILING_TEMPERATURE) * SAUNA_STONES_CAPACITY
	var/heat_per_unit = POOL_LITRES_PER_UNIT * (POOL_MOLES_PER_LITRE * POOL_BOILING_HEAT + POOL_SPECIFIC_HEAT * (POOL_BOILING_TEMPERATURE - min(holder.chem_temp, POOL_BOILING_TEMPERATURE)))
	units = min(units, spare_heat / heat_per_unit)
	// A rest under 0.1 units would vanish from the container.
	var/rest = holder.total_volume - units
	if(rest > 0 && rest < 0.1)
		units = holder.total_volume - 0.11
	if(units < 0.1)
		return 0
	var/before = holder.total_volume
	holder.remove_reagent(/datum/reagent/water, units)
	. = before - holder.total_volume
	stones_heat -= . * heat_per_unit
	var/datum/milla_safe/sauna_steam/milla = new()
	milla.invoke_async(src, . * POOL_LITRES_PER_UNIT * POOL_MOLES_PER_LITRE)

/// Puts `moles` of vapor at the boiling temperature into the air around a sauna stove
/datum/milla_safe/sauna_steam

/datum/milla_safe/sauna_steam/on_run(obj/structure/sauna_stove/stove, moles)
	if(QDELETED(stove))
		return
	var/list/tiles = stove.warmed_turfs()
	for(var/turf/tile as anything in tiles)
		stove.add_steam(get_turf_air(tile), moles / length(tiles))

/// Mixes vapor at the boiling temperature into one tile's air
/obj/structure/sauna_stove/proc/add_steam(datum/gas_mixture/air, moles)
	var/temperature = air.temperature()
	air.set_gas(/datum/gas/water_vapor, air.get_gas(/datum/gas/water_vapor) + moles)
	air.set_temperature(temperature + SPECIFIC_HEAT_WATER_VAPOR * moles * (POOL_BOILING_TEMPERATURE - temperature) / air.heat_capacity())

// MARK: Room

/// Lets the stove's area keep its heat while the stones are hot and the area is small, and gives up the one it left
/obj/structure/sauna_stove/proc/update_heated_area()
	var/area/our_area = isturf(loc) ? loc.loc : null
	if(our_area && !(is_hot() && our_area.has_at_most_turfs(SAUNA_MAX_TURFS)))
		our_area = null
	set_heated_area(our_area)

/// Makes `new_area` keep its heat for this stove instead of the area that did, either can be null
/obj/structure/sauna_stove/proc/set_heated_area(area/new_area)
	if(heated_area == new_area)
		return
	heated_area?.remove_heat_keeper(src)
	heated_area = new_area
	heated_area?.add_heat_keeper(src)

/obj/structure/sauna_stove/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	update_heated_area()

/// The stove's turf has become part of another area
/obj/structure/sauna_stove/proc/on_exit_area(datum/source)
	SIGNAL_HANDLER
	update_heated_area()

/// Tells everyone in the sauna of this stove that they still are. An area too large to keep its heat is no sauna.
/obj/structure/sauna_stove/proc/warm_people()
	for(var/list/zlevel_turfs as anything in heated_area?.get_zlevel_turf_lists())
		for(var/turf/place as anything in zlevel_turfs)
			for(var/mob/living/carbon/person in place)
				var/strain = get_strain(person)
				if(!strain)
					continue
				var/datum/status_effect/sauna/effect = person.has_status_effect(/datum/status_effect/sauna) || person.apply_status_effect(/datum/status_effect/sauna)
				effect?.stay(strain)

/**
 * How much the sauna of this stove strains a person, 0 for someone who doesn't feel it.
 *
 * They feel it alive, on a turf of its area with hot and humid air, and with nothing that keeps the heat out. The hotter and the more humid the air, the greater the strain.
 */
/obj/structure/sauna_stove/proc/get_strain(mob/living/carbon/person)
	var/turf/place = person.loc
	if(!isturf(loc) || !isturf(place) || place.loc != loc.loc || person.stat == DEAD)
		return 0
	var/datum/gas_mixture/air = place.get_air()
	if(!air)
		return 0
	var/temperature = air.temperature()
	var/vapor = air.get_gas(/datum/gas/water_vapor)
	if(temperature <= SAUNA_PERSON_TEMPERATURE || vapor < SAUNA_PERSON_VAPOR)
		return 0
	// This is 1 for someone with TRAIT_RESIST_HEAT, whatever they wear.
	if(person.get_heat_protection(temperature) >= SAUNA_CLOTHES_PROTECTION)
		return 0
	return (temperature - SAUNA_PERSON_TEMPERATURE) / (SAUNA_STRAIN_TEMPERATURE - SAUNA_PERSON_TEMPERATURE) * (1 + (vapor - SAUNA_STRAIN_VAPOR) / SAUNA_STRAIN_DOUBLING_VAPOR)

#undef SAUNA_STOVE_METAL
#undef SAUNA_STOVE_SANDSTONE
#undef SAUNA_STOVE_WRENCH_TIME
#undef SAUNA_STOVE_CROWBAR_TIME
