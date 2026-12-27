///Filtering ratio for high amounts of gas
#define HIGH_FILTERING_RATIO 0.01
///Filtering ratio for min amount of gas
#define LOW_FILTERING_RATIO 0.0025
///Min amount of high filtering gases for high filtering ratio
#define HIGH_FILTERING_MOLES 0.001
///Min amount of mid filtering gases for high filtering ratio
#define MID_FILTERING_MOLES 0.0025
///Min amount of low filtering gases for high filtering ratio
#define LOW_FILTERING_MOLES 0.005
///Min amount of wear that the filter gets when used
#define FILTERS_CONSTANT_WEAR 0.025

/obj/item/gas_filter
	name = "atmospheric gas filter"
	desc = "Кусок фильтрующей ткани, используемый вместе с атмосферными и аварийными газовыми масками."
	icon = 'icons/obj/clothing/masks.dmi'
	icon_state = "gas_atmos_filter"
	w_class = WEIGHT_CLASS_TINY
	materials = list(MAT_METAL = SMALL_MATERIAL_AMOUNT)
	///Amount of filtering points available
	var/filter_status = 100
	///strength of the filter against high filtering gases
	var/filter_strength_high = 10
	///strength of the filter against mid filtering gases
	var/filter_strength_mid = 8
	///strength of the filter against low filtering gases
	var/filter_strength_low = 5
	///General efficiency of the filter (between 0 and 1)
	var/filter_efficiency = 0.5

	///List of gases with high filter priority
	var/list/high_filtering_gases = list(
		/datum/gas/plasma,
		/datum/gas/carbon_dioxide,
		/datum/gas/nitrous_oxide,
	)
	///List of gases with medium filter priority
	var/list/mid_filtering_gases = list(
		/datum/gas/nitrium,
		/datum/gas/freon,
		/datum/gas/hypernoblium,
		/datum/gas/bz,
		/datum/gas/miasma,
	)
	///List of gases with low filter priority
	var/list/low_filtering_gases = list(
		/datum/gas/healium,
		/datum/gas/proto_nitrate,
		/datum/gas/halon,
		/datum/gas/tritium,
		/datum/gas/zauker,
	)

/obj/item/gas_filter/get_ru_names()
	return alist(
		NOMINATIVE = "атмосферный газовый фильтр",
		GENITIVE = "атмосферного газового фильтра",
		DATIVE = "атмосферному газовому фильтру",
		ACCUSATIVE = "атмосферный газовый фильтр",
		INSTRUMENTAL = "атмосферным газовым фильтром",
		PREPOSITIONAL = "атмосферном газовом фильтре",
	)

/obj/item/gas_filter/Initialize(mapload)
	if(high_filtering_gases)
		high_filtering_gases = string_list(high_filtering_gases)

	if(mid_filtering_gases)
		mid_filtering_gases = string_list(mid_filtering_gases)

	if(low_filtering_gases)
		low_filtering_gases = string_list(low_filtering_gases)
	return ..()

/obj/item/gas_filter/examine(mob/user)
	. = ..()
	. += span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] имеет <b>[filter_status]%</b> прочности.")

/**
 * called by the gas mask where the filter is installed, lower the filter_status depending on the breath gas composition and by the strength of the filter
 * returns the modified breath gas mixture
 *
 * Arguments:
 * * breath - the current gas mixture of the breathed air
 *
 */
/obj/item/gas_filter/proc/reduce_filter_status(datum/gas_mixture/breath)

	var/danger_points = 0

	for(var/gas_id, amount in breath.moles)
		if(gas_id in high_filtering_gases)
			if(amount > HIGH_FILTERING_MOLES)
				breath.set_gas(gas_id, max(amount - filter_strength_high * filter_efficiency * HIGH_FILTERING_RATIO, 0))
				danger_points += 1
				continue
			breath.set_gas(gas_id, max(amount - filter_strength_high * filter_efficiency * LOW_FILTERING_RATIO, 0))
			danger_points += 0.2
			continue
		if(gas_id in mid_filtering_gases)
			if(amount > MID_FILTERING_MOLES)
				breath.set_gas(gas_id, max(amount - filter_strength_mid * filter_efficiency * HIGH_FILTERING_RATIO, 0))
				danger_points += 1.25
				continue
			breath.set_gas(gas_id, max(amount - filter_strength_mid * filter_efficiency * LOW_FILTERING_RATIO, 0))
			danger_points += 0.25
			continue
		if(gas_id in low_filtering_gases)
			if(amount > LOW_FILTERING_MOLES)
				breath.set_gas(gas_id, max(amount - filter_strength_low * filter_efficiency * HIGH_FILTERING_RATIO, 0))
				danger_points += 1.5
				continue
			breath.set_gas(gas_id, max(amount - filter_strength_low * filter_efficiency * LOW_FILTERING_RATIO, 0))
			danger_points += 0.5
			continue

	filter_status = max(filter_status - danger_points - FILTERS_CONSTANT_WEAR, 0)
	return breath

/obj/item/gas_filter/damaged
	name = "damaged gas filter"
	desc = "Кусок фильтрующей ткани, используемый вместе с атмосферными и аварийными газовыми масками. Выглядит повреждённым."
	filter_status = 50 //override on initialize

/obj/item/gas_filter/damaged/Initialize(mapload)
	. = ..()
	filter_status = rand(35, 65)

/obj/item/gas_filter/damaged/get_ru_names()
	return alist(
		NOMINATIVE = "повреждённый газовый фильтр",
		GENITIVE = "повреждённого газового фильтра",
		DATIVE = "повреждённому газовому фильтру",
		ACCUSATIVE = "повреждённый газовый фильтр",
		INSTRUMENTAL = "повреждённым газовым фильтром",
		PREPOSITIONAL = "повреждённом газовом фильтре",
	)

/obj/item/gas_filter/plasmaman
	name = "plasmaman atmospheric gas filter"
	high_filtering_gases = list(
		/datum/gas/oxygen,
		/datum/gas/carbon_dioxide,
		/datum/gas/nitrous_oxide,
	)

/obj/item/gas_filter/plasmaman/get_ru_names()
	return alist(
		NOMINATIVE = "атмосферный газовый фильтр(плазмочеловек)",
		GENITIVE = "атмосферного газового фильтра(плазмочеловек)",
		DATIVE = "атмосферному газовому фильтру(плазмочеловек)",
		ACCUSATIVE = "атмосферный газовый фильтр(плазмочеловек)",
		INSTRUMENTAL = "атмосферным газовым фильтром(плазмочеловек)",
		PREPOSITIONAL = "атмосферном газовом фильтре(плазмочеловек)",
	)

/obj/item/gas_filter/vox
	name = "vox atmospheric gas filter"
	high_filtering_gases = list(
		/datum/gas/oxygen,
		/datum/gas/carbon_dioxide,
		/datum/gas/nitrous_oxide,
		/datum/gas/plasma,
	)

/obj/item/gas_filter/vox/get_ru_names()
	return alist(
		NOMINATIVE = "атмосферный газовый фильтр(вокс)",
		GENITIVE = "атмосферного газового фильтра(вокс",
		DATIVE = "атмосферному газовому фильтру(вокс",
		ACCUSATIVE = "атмосферный газовый фильтр(вокс",
		INSTRUMENTAL = "атмосферным газовым фильтром(вокс)",
		PREPOSITIONAL = "атмосферном газовом фильтре(вокс)",
	)

#undef HIGH_FILTERING_MOLES
#undef HIGH_FILTERING_RATIO
#undef LOW_FILTERING_MOLES
#undef LOW_FILTERING_RATIO
#undef MID_FILTERING_MOLES
#undef FILTERS_CONSTANT_WEAR
