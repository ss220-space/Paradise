/datum/computer_file/program/signal_commander
	filename = "signaler"
	filedesc = "Радиосигналер"
	downloader_category = PROGRAM_CATEGORY_EQUIPMENT
	program_open_overlay = "signal"
	extended_desc = "Передача радиосигнала с заданной частотой и кодом."
	size = 2
	tgui_id = "NtosSignaler"
	program_icon = "satellite-dish"
	can_run_on_flags = PROGRAM_PDA | PROGRAM_LAPTOP
	/// Local transmitter owned by the installed copy.
	var/obj/item/integrated_radio/signal/radio

/datum/computer_file/program/signal_commander/on_install(datum/computer_file/source, obj/item/modular_computer/computer_installing, mob/user)
	SIGNAL_HANDLER
	. = ..()
	QDEL_NULL(radio)
	radio = new(computer_installing)

/datum/computer_file/program/signal_commander/Destroy()
	QDEL_NULL(radio)
	return ..()

/datum/computer_file/program/signal_commander/ui_data(mob/user)
	return list(
		"frequency" = radio?.frequency,
		"code" = radio?.code,
		"minFrequency" = PUBLIC_LOW_FREQ,
		"maxFrequency" = PUBLIC_HIGH_FREQ,
	)

/datum/computer_file/program/signal_commander/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(QDELETED(radio) || radio.loc != computer)
		return FALSE
	switch(action)
		if("freq")
			var/frequency = params["freq"]
			if(!isnum(frequency) || frequency < PUBLIC_LOW_FREQ / 10 || frequency > PUBLIC_HIGH_FREQ / 10)
				return FALSE
			radio.set_frequency(sanitize_frequency(round(frequency * 10)))
		if("code")
			var/signal_code = params["code"]
			if(!isnum(signal_code) || signal_code < 1 || signal_code > 100)
				return FALSE
			radio.code = round(signal_code)
		if("signal")
			if(!usr || usr != ui.user || !radio.radio_connection || !get_turf(computer))
				return FALSE
			radio.send_signal()
		else
			return FALSE
	return TRUE
