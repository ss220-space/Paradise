#define ANALYZER_MODE_SURROUNDINGS 0
#define ANALYZER_MODE_TARGET 1
#define ANALYZER_HISTORY_SIZE 30
#define ANALYZER_HISTORY_MODE_KPA "kpa"
#define ANALYZER_HISTORY_MODE_MOL "mol"

/obj/item/analyzer
<<<<<<< Updated upstream
	desc = "Ручной газоанализатор для мониторинга уровня загазованности."
=======
	desc = "Ручной газоанализатор для мониторинга уровня газов."
>>>>>>> Stashed changes
	name = "analyzer"
	icon = 'icons/obj/device.dmi'
	icon_state = "atmos"
	item_state = "analyzer"
	w_class = WEIGHT_CLASS_SMALL
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BELT
	throw_speed = 3
	materials = list(MAT_METAL = 30, MAT_GLASS = 20)
	origin_tech = "magnets=1;engineering=1"
	tool_behaviour = TOOL_ANALYZER
	/// Boolean whether this has a CD
	var/cooldown = FALSE
	/// The time in deciseconds
	var/cooldown_time = 25 SECONDS
	/// 0 is best accuracy
	var/barometer_accuracy
	/// Cached gasmix data from ui_interact
	var/list/last_gasmix_data
	var/datum/weakref/last_scanned
	var/scan_range = 1
	var/auto_updating = TRUE
	var/target_mode = ANALYZER_MODE_SURROUNDINGS
	var/atom/scan_target
	/// Max scan distance
	var/ranged_scan_distance = 5

/obj/item/analyzer/get_ru_names()
	 return alist(
        NOMINATIVE = "анализатор",
        GENITIVE = "анализатора",
        DATIVE = "анализатору",
        ACCUSATIVE = "анализатор",
        INSTRUMENTAL = "анализатором",
        PREPOSITIONAL = "анализаторе",
    )

/obj/item/analyzer/examine(mob/user)
	. = ..()
	. += span_notice("Right-click [src] to open the gas reference.")
	. += span_notice("Alt-click [src] to activate the barometer function.")

/obj/item/analyzer/suicide_act(mob/living/carbon/user)
	user.visible_message(span_suicide("[user] begins to analyze [user.p_them()]self with [src]! The display shows that [user.p_theyre()] dead!"))
	return BRUTELOSS

/obj/item/analyzer/click_alt(mob/living/user) //Barometer output for measuring when the next storm happens
	if(cooldown)
		to_chat(user, span_warning("[src]'s barometer function is prepraring itself."))
		return CLICK_ACTION_BLOCKING

	var/turf/T = get_turf(user)
	if(!T)
		return NONE

	playsound(src, 'sound/effects/pop.ogg', 100)
	var/area/user_area = T.loc
	var/datum/weather/ongoing_weather = null

	if(!user_area.outdoors)
		to_chat(user, span_warning("[src]'s barometer function won't work indoors!"))
		return CLICK_ACTION_BLOCKING

	for(var/V in SSweather.processing)
		var/datum/weather/W = V
		if(W.barometer_predictable && (T.z in W.impacted_z_levels) && W.area_type == user_area.type && !(W.stage == END_STAGE))
			ongoing_weather = W
			break

	if(ongoing_weather)
		if((ongoing_weather.stage == MAIN_STAGE) || (ongoing_weather.stage == WIND_DOWN_STAGE))
			to_chat(user, span_warning("[src]'s barometer function can't trace anything while the storm is [ongoing_weather.stage == MAIN_STAGE ? "already here!" : "winding down."]"))
			return CLICK_ACTION_BLOCKING

		to_chat(user, span_warning("The next [ongoing_weather] will hit in [butchertime(ongoing_weather.next_hit_time - world.time)]."))
		if(ongoing_weather.aesthetic)
			to_chat(user, span_warning("[src]'s barometer function says that the next storm will breeze on by."))

	else
		var/next_hit = SSweather.next_hit_by_zlevel["[T.z]"]
		var/fixed = next_hit ? next_hit - world.time : -1
		if(fixed < 0)
			to_chat(user, span_warning("[src]'s barometer function was unable to trace any weather patterns."))
		else
			to_chat(user, span_warning("[src]'s barometer function says a storm will land in approximately [butchertime(fixed)]."))

	cooldown = TRUE
	addtimer(CALLBACK(src, TYPE_PROC_REF(/obj/item/analyzer, ping)), cooldown_time)
	return CLICK_ACTION_SUCCESS

/obj/item/analyzer/proc/ping()
	if(isliving(loc))
		var/mob/living/L = loc
		to_chat(L, span_notice("[src]'s barometer function is ready!"))
	playsound(src, 'sound/machines/click.ogg', 100)
	cooldown = FALSE

/// Applies the barometer inaccuracy to the gas reading.
/obj/item/analyzer/proc/butchertime(amount)
	if(!amount)
		return
	if(barometer_accuracy)
		var/inaccurate = round(barometer_accuracy * (1 / 3))
		if(prob(50))
			amount -= inaccurate
		if(prob(50))
			amount += inaccurate
	return DisplayTimeText(max(1, amount))

/obj/item/analyzer/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "GasAnalyzer", name)
		ui.open()

/obj/item/analyzer/ui_data(mob/user)
	var/obj/item/last_scanned_real = last_scanned?.resolve()
	if(auto_updating && !QDELETED(last_scanned_real) && user.can_see(last_scanned_real, ranged_scan_distance))
		collect_scan_info(last_scanned_real) // updates last_gasmix_data as long as we're in range

	return list(
		"gasmixes" = last_gasmix_data,
		"autoUpdating" = auto_updating,
	)

/obj/item/analyzer/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	switch(action)
		if("autoscantoggle")
			auto_updating = !auto_updating
			return TRUE

/// Checks if we can use the analyzer at all
/obj/item/analyzer/proc/can_use(mob/user)
	if(!user.can_read(src))
		return FALSE
	return TRUE

/obj/item/analyzer/ui_status(mob/user)
	return can_use(user) ? ..() : UI_CLOSE

/obj/item/analyzer/ui_static_data(mob/user)
	return return_atmos_handbooks()

/obj/item/analyzer/attack_self(mob/user, modifiers)
	scan_atom(get_turf(src), user)
	ui_interact(user)
	return TRUE

/obj/item/analyzer/attack_self_secondary(mob/user, modifiers)
	ui_interact(user)
	return TRUE

/obj/item/analyzer/ranged_interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(user.can_see(interacting_with, ranged_scan_distance))
		interact_with_atom(interacting_with, user, modifiers)
		return ITEM_INTERACT_SUCCESS
	return NONE

/obj/item/analyzer/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(/*!HAS_TRAIT(interacting_with, TRAIT_COMBAT_MODE_SKIP_INTERACTION) &&*/ user.can_see(interacting_with, ranged_scan_distance))
		scan_atom(interacting_with.return_analyzable_air() ? interacting_with : get_turf(interacting_with), user)
		ui_interact(user)
	return NONE // Non-blocking

/obj/item/analyzer/proc/scan_atom(atom/target, mob/living/user)
	if(!can_use(user))
		return

	atmos_scan(user, target, silent = FALSE)
	collect_scan_info(target)

/obj/item/analyzer/proc/collect_scan_info(atom/target)
	var/mixture = target.return_analyzable_air()
	if(!mixture)
		return

	var/list/airs = islist(mixture) ? mixture : list(mixture)
	var/list/new_gasmix_data = list()
	for(var/datum/gas_mixture/air as anything in airs)
		var/mix_name = capitalize(LOWER_TEXT(target.name))
		if(length(airs) != 1) //not a unary gas mixture
			mix_name += " - Узел [airs.Find(air)]"
		var/list/parser_data = gas_mixture_parser(air, mix_name)
		parser_data["heat_capacity"] = air.heat_capacity()
		new_gasmix_data += list(parser_data)
	last_gasmix_data = new_gasmix_data
	last_scanned = WEAKREF(target)

/// Called when our analyzer is used on something
/obj/item/analyzer/proc/on_analyze(datum/source, atom/target)
	SIGNAL_HANDLER
	collect_scan_info(target)

/**
 * Outputs a message to the user describing the target's gasmixes.
 *
 * Gets called by analyzer_act, which in turn is called by tool_act.
 * Also used in other chat-based gas scans.
 */
/proc/atmos_scan(mob/user, atom/target, silent = FALSE, print = TRUE, milla_turf_details = FALSE)
	var/datum/gas_mixture/mixture
	var/list/milla = null
	if(milla_turf_details && isturf(target))
		milla = new/list(MILLA_TILE_SIZE)
		get_tile_atmos(target, milla)
		mixture = new()
		mixture.copy_from_milla(milla)
	else
		mixture = target.return_analyzable_air()
		if(!mixture)
			return FALSE

	if(!mixture)
		return FALSE

	var/icon = target
	var/list/message = list()
	if(!silent && isliving(user))
		playsound(user, SFX_INDUSTRIAL_SCAN, 20, TRUE, -2, TRUE, FALSE)
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] использу[PLUR_ET_YUT(user)] анализатор на [icon2html(icon, viewers(icon))] [target.declent_ru(PREPOSITIONAL)]."),
			span_notice("Вы используете анализатор на [icon2html(icon, user)] [target.declent_ru(PREPOSITIONAL)]"),
		)
	message += span_boldnotice("Результат анализа [icon2html(icon, user)] [target.declent_ru(GENITIVE)].")

	if(!print)
		return TRUE

	var/list/airs = islist(mixture) ? mixture : list(mixture)

	for(var/datum/gas_mixture/air as anything in airs)
		var/mix_name = capitalize(LOWER_TEXT(target.name))
		if(length(airs) > 1) //not a unary gas mixture
			var/mix_number = airs.Find(air)
			message += span_boldnotice("Узел [mix_number]")
			mix_name += " - Узел [mix_number]"

		var/total_moles = air.total_moles()
		var/pressure = air.return_pressure()
		var/volume = air.return_volume() //could just do mixture.volume... but safety, I guess?
		var/temperature = air.temperature()
		var/heat_capacity = air.heat_capacity()
		var/thermal_energy = air.thermal_energy()


		if(total_moles > 0)
			message += span_notice("Общее кол-во газа: [round(total_moles, 0.01)] моль")
			var/list/cached_gas_name = GAS_META[META_GAS_NAME]
			var/list/cached_gas_colors = GAS_META[META_GAS_PRIMARY_COLOR]
			for(var/id, amount in air.moles)
				var/gas_concentration = (amount / total_moles)
				var/concentration_check = gas_concentration > 0.01
				if(!milla_turf_details && !concentration_check)
					continue
				gas_concentration = round(gas_concentration * 100, 0.01)
				var/percentage_text = (gas_concentration > 0.01) ? " ([gas_concentration] %)" : ""
				message += span_color("  [cached_gas_name[id]]: [round(amount, 0.01)] моль[percentage_text]", cached_gas_colors[id])

			message += span_notice("Температура: [round(temperature - T0C)] &deg;C ([round(temperature)] K)")
			message += span_notice("Объём: [round(volume)] Л")
			message += span_notice("Давление: [round(pressure, 0.1)] кПА")
			message += span_notice("Теплоёмкость: [heat_capacity] Дж/К")
			message += span_notice("Энергия: [thermal_energy]")
		else
			message += span_notice("В [target.declent_ru(DATIVE)] нет газов!")
			message += span_notice("Volume: [round(volume)] Л") // don't want to change the order volume appears in, suck it

	if(milla)
		// Values from milla/src/lib.rs, +1 due to array indexing difference.
		message += span_notice("Airtight N/E/S/W: [(milla[MILLA_INDEX_AIRTIGHT_DIRECTIONS] & MILLA_NORTH) ? "yes" : "no"]/[(milla[MILLA_INDEX_AIRTIGHT_DIRECTIONS] & MILLA_EAST) ? "yes" : "no"]/[(milla[MILLA_INDEX_AIRTIGHT_DIRECTIONS] & MILLA_SOUTH) ? "yes" : "no"]/[(milla[MILLA_INDEX_AIRTIGHT_DIRECTIONS] & MILLA_WEST) ? "yes" : "no"]")
		switch(milla[MILLA_INDEX_ATMOS_MODE])
			// These are enum values, so they don't get increased.
			if(0)
				message += span_notice("Atmos Mode: Space")
			if(1)
				message += span_notice("Atmos Mode: Sealed")
			if(2)
				message += span_notice("Atmos Mode: Exposed to Environment (ID: [milla[MILLA_INDEX_ENVIRONMENT_ID]])")
			else
				message += span_notice("Atmos Mode: Unknown ([milla[MILLA_INDEX_ATMOS_MODE]]), contact a coder.")

		message += span_notice("Superconductivity N/E/S/W: [milla[MILLA_INDEX_SUPERCONDUCTIVITY_NORTH]]/[milla[MILLA_INDEX_SUPERCONDUCTIVITY_EAST]]/[milla[MILLA_INDEX_SUPERCONDUCTIVITY_SOUTH]]/[milla[MILLA_INDEX_SUPERCONDUCTIVITY_WEST]]")
		message += span_notice("Turf's Innate Heat Capacity: [milla[MILLA_INDEX_INNATE_HEAT_CAPACITY]]")
		message += span_notice("Hotspot: [floor(milla[MILLA_INDEX_HOTSPOT_TEMPERATURE]-T0C)] &deg;C ([floor(milla[MILLA_INDEX_HOTSPOT_TEMPERATURE])] K), [round(milla[MILLA_INDEX_HOTSPOT_VOLUME] * CELL_VOLUME, 1)] Liters ([milla[MILLA_INDEX_HOTSPOT_VOLUME]]x)")
		message += span_notice("Wind: ([round(milla[MILLA_INDEX_WIND_X], 0.001)], [round(milla[MILLA_INDEX_WIND_Y], 0.001)])")
		message += span_notice("Fuel burnt last tick: [milla[MILLA_INDEX_FUEL_BURNT]] moles")

	// we let the join apply newlines so we do need handholding
	to_chat(user, boxed_message((jointext(message, "\n"))), type = MESSAGE_TYPE_INFO)
	return TRUE

#undef ANALYZER_MODE_SURROUNDINGS
#undef ANALYZER_MODE_TARGET
#undef ANALYZER_HISTORY_SIZE
#undef ANALYZER_HISTORY_MODE_KPA
#undef ANALYZER_HISTORY_MODE_MOL
