/// How many faults the previous shift leaves
#define HANDOVER_FAULTS 2
/// Pressure, in kPa, a wrongly set pump of the second line is left at
#define HANDOVER_WRONG_PRESSURE 50

/// Every fault that can be on the station when the round starts
GLOBAL_LIST_EMPTY_TYPED(atmos_faults, /obj/effect/landmark/atmos_fault)

/**
 * Marks a machine of the air plant that the previous shift may have left in the wrong state.
 *
 * Stands on the machine's tile. Does nothing until the handover note picks it.
 * Only for machines the station's air supply does not depend on: the second supply line, the reserves and the waste line.
 */
/obj/effect/landmark/atmos_fault
	name = "atmospherics fault"
	/// What the handover note says about the fault
	var/note

/obj/effect/landmark/atmos_fault/Initialize(mapload)
	. = ..()
	GLOB.atmos_faults += src

/obj/effect/landmark/atmos_fault/Destroy()
	GLOB.atmos_faults -= src
	return ..()

/// Puts the machine in the wrong state. Returns TRUE when it was in the right state before and is in the wrong one now.
/obj/effect/landmark/atmos_fault/proc/apply()
	return FALSE

/// The shutoff valve of the second line is closed
/obj/effect/landmark/atmos_fault/closed_valve
	name = "atmospherics fault (closed valve)"
	note = "Отсечной вентиль второй линии закрыт. Он должен быть открыт."

/obj/effect/landmark/atmos_fault/closed_valve/apply()
	var/obj/machinery/atmospherics/binary/valve/open/second_line/valve = locate() in loc
	if(!valve?.open)
		return FALSE
	valve.close()
	return TRUE

/// The pump of the second line is set too low to move anything
/obj/effect/landmark/atmos_fault/wrong_pressure
	name = "atmospherics fault (wrong pressure)"

/obj/effect/landmark/atmos_fault/wrong_pressure/Initialize(mapload)
	. = ..()
	note = "Насос второй линии выставлен на [HANDOVER_WRONG_PRESSURE] кПа. Верните [MAX_OUTPUT_PRESSURE] кПа."

/obj/effect/landmark/atmos_fault/wrong_pressure/apply()
	var/obj/machinery/atmospherics/binary/pump/on/second_line/pump = locate() in loc
	if(!pump || pump.target_pressure <= HANDOVER_WRONG_PRESSURE)
		return FALSE
	pump.target_pressure = HANDOVER_WRONG_PRESSURE
	return TRUE

/// The carbon dioxide filter of the waste line takes nothing, so carbon dioxide passes its tank
/obj/effect/landmark/atmos_fault/wrong_filter
	name = "atmospherics fault (wrong filter)"
	note = "Фильтр углекислого газа на линии отходов ничего не отбирает. Настройте его на углекислый газ."

/obj/effect/landmark/atmos_fault/wrong_filter/apply()
	var/obj/machinery/atmospherics/trinary/filter/filter = locate() in loc
	if(!filter || !filter.filter_type[/datum/gas/carbon_dioxide])
		return FALSE
	filter.filter_type = list()
	return TRUE

/// A section of the second line lies unwrenched on its tile
/obj/effect/landmark/atmos_fault/loose_pipe
	name = "atmospherics fault (loose pipe)"
	note = "Секция трубы второй линии откручена и лежит на своём месте. Прикрутите её гаечным ключом."

/obj/effect/landmark/atmos_fault/loose_pipe/apply()
	for(var/obj/machinery/atmospherics/pipe/simple/pipe in loc)
		// Level 1 pipes are the station's own, under the floor.
		if(pipe.level == 1 || !pipe.can_unwrench)
			continue
		pipe.deconstruct(TRUE)
		return TRUE
	return FALSE

/// The pressure tank of the second line is empty
/obj/effect/landmark/atmos_fault/empty_tank
	name = "atmospherics fault (empty tank)"
	note = "Резервный бак второй линии пуст. Он наполнится, когда вторая линия заработает."

/obj/effect/landmark/atmos_fault/empty_tank/apply()
	var/obj/machinery/atmospherics/unary/tank/tank = locate() in loc
	if(!tank || !tank.air_contents.total_moles())
		return FALSE
	var/list/datum/gas_mixture/airs = list(tank.air_contents)
	var/list/datum/pipeline/nets = list(tank.parent)
	// The pipes next to the tank, and those past open valves, would fill it again. The list grows while it is walked.
	for(var/i = 1, i <= length(nets), i++)
		var/datum/pipeline/net = nets[i]
		if(QDELETED(net))
			continue
		airs += net.air
		airs += net.other_airs
		for(var/obj/machinery/atmospherics/machine as anything in net.reconcile_machinery)
			machine.add_reconcile_air(net, nets, airs)
	for(var/datum/gas_mixture/air as anything in airs)
		if(air.total_moles())
			air.remove_ratio(1)
	return TRUE

/// The waste line leads to space past the filters
/obj/effect/landmark/atmos_fault/waste_to_space
	name = "atmospherics fault (waste to space)"
	note = "Вентиль обхода фильтров открыт, и отходы уходят в космос. Он должен быть закрыт."

/obj/effect/landmark/atmos_fault/waste_to_space/apply()
	var/obj/machinery/atmospherics/binary/valve/digital/waste_bypass/valve = locate() in loc
	if(!valve || valve.open)
		return FALSE
	valve.open()
	return TRUE

/**
 * The note the previous shift leaves to the atmospheric technicians.
 *
 * When the round starts, the note of the station's map picks HANDOVER_FAULTS random faults, applies them and lists them.
 */
/obj/item/paper/atmos_handover
	name = "atmospherics shift handover note"
	desc = "Записка от прошлой смены атмосферного отдела."

/obj/item/paper/atmos_handover/get_ru_names()
	return alist(
		NOMINATIVE = "записка о передаче смены",
		GENITIVE = "записки о передаче смены",
		DATIVE = "записке о передаче смены",
		ACCUSATIVE = "записку о передаче смены",
		INSTRUMENTAL = "запиской о передаче смены",
		PREPOSITIONAL = "записке о передаче смены",
	)

/obj/item/paper/atmos_handover/Initialize(mapload)
	. = ..()
	write_note()
	if(mapload && is_station_level(z))
		RegisterSignal(SSticker, COMSIG_TICKER_ROUND_STARTING, PROC_REF(leave_faults))

/// Applies random faults and writes them down
/obj/item/paper/atmos_handover/proc/leave_faults()
	SIGNAL_HANDLER
	write_note(apply_faults(GLOB.atmos_faults))

/// Applies up to HANDOVER_FAULTS random faults of different kinds from the list; skips those whose machine is missing. Returns the applied ones.
/obj/item/paper/atmos_handover/proc/apply_faults(list/obj/effect/landmark/atmos_fault/candidates)
	var/list/obj/effect/landmark/atmos_fault/applied = list()
	var/list/used_kinds = list()
	for(var/obj/effect/landmark/atmos_fault/fault as anything in shuffle(candidates))
		if(length(applied) >= HANDOVER_FAULTS)
			break
		if(used_kinds[fault.type] || !fault.apply())
			continue
		used_kinds[fault.type] = TRUE
		applied += fault
	return applied

/// Writes the list of work, with the given faults
/obj/item/paper/atmos_handover/proc/write_note(list/obj/effect/landmark/atmos_fault/faults)
	var/list/text = list(
		"<center><b>Передача смены: атмосферный отдел</b></center><br>",
		"Станция получает воздух по первой линии. Вторая линия построена, но выключена. С ней воздуха будет вдвое больше.<br><br>",
		"<b>Как запустить вторую линию:</b><ol>",
		"<li>Откройте главный вентиль второй линии. Если их два, откройте оба.</li>",
		"<li>Включите второй выпуск на консоли хранилища азота и на консоли хранилища дыхательной смеси.</li>",
		"<li>Поднимите давление насоса, который подаёт дыхательную смесь на станцию, до 500 кПа.</li></ol>",
	)
	if(length(faults))
		text += "<b>Не успели исправить:</b><ul>"
		for(var/obj/effect/landmark/atmos_fault/fault as anything in faults)
			text += "<li>[fault.note]</li>"
		text += "</ul>"
	info = text.Join()
	update_paper()

#undef HANDOVER_FAULTS
#undef HANDOVER_WRONG_PRESSURE
