#define OP_COMPUTER_COOLDOWN 60

/obj/machinery/computer/operating
	name = "operating computer"
	desc = "Высокотехнологичный медицинский компьютер, используемый для контролирования процесса хиругических операций."
	icon_keyboard = "med_key"
	icon_screen = "crew"
	circuit = /obj/item/circuitboard/operating
	light_color = LIGHT_COLOR_BLUE
	var/obj/machinery/optable/table
	var/datum/cardiac_monitor/pulse_monitor
	var/list/vital_history = list()
	var/mob/living/carbon/human/trend_patient
	var/verbose = TRUE //general speaker toggle
	var/oxyAlarm = 30 //oxy damage at which the computer will beep
	var/choice = FALSE //just for going into and out of the options menu
	var/healthAnnounce = TRUE //healther announcer toggle
	var/crit = TRUE //crit beeping toggle
	var/nextTick = OP_COMPUTER_COOLDOWN
	var/healthAlarm = 50
	var/oxy = TRUE //oxygen beeping toggle
	/// Who is on the Operating Table connected to the respective Operating Computer?
	/// Only used to see if it changed from the previous occupant. If you want any actual information
	/// about the mob - use `table.patient` instead.
	var/mob/living/carbon/currentPatient
	var/patientStatusHolder //Hold the last instance of table.patient.status. When table.patient.status no longer matches this variable, the computer should tell the doctor

/obj/machinery/computer/operating/get_ru_names()
	return alist(
		NOMINATIVE = "операционный компьютер",
		GENITIVE = "операционного компьютера",
		DATIVE = "операционному компьютеру",
		ACCUSATIVE = "операционный компьютер",
		INSTRUMENTAL = "операционным компьютером",
		PREPOSITIONAL = "операционном компьютере",
	)

/obj/machinery/computer/operating/Initialize(mapload)
	. = ..()
	for(dir in list(NORTH,EAST,SOUTH,WEST))
		table = locate(/obj/machinery/optable, get_step(src, dir))
		if(table)
			table.computer = src
			refresh_pulse_monitor()
			break

/obj/machinery/computer/operating/proc/refresh_pulse_monitor()
	var/mob/living/carbon/human/patient = table?.patient
	if(!ishuman(patient) || !patient.uses_field_trauma() || (stat & (NOPOWER|BROKEN)))
		patient = null
	if(trend_patient != patient)
		trend_patient = patient
		vital_history.Cut()
	if(trend_patient)
		sample_vitals()
	patient = table?.patient
	if(QDELETED(patient) || !ishuman(patient) || QDELETED(table) || table.computer != src || !verbose || (stat & (NOPOWER|BROKEN)))
		QDEL_NULL(pulse_monitor)
		return
	if(pulse_monitor?.patient == patient)
		return
	QDEL_NULL(pulse_monitor)
	pulse_monitor = new(src, patient)

/obj/machinery/computer/operating/proc/sample_vitals()
	var/list/last = length(vital_history) ? vital_history[length(vital_history)] : null
	if(last && world.time - last["time"] < 5 SECONDS)
		return
	while(length(vital_history))
		var/list/oldest = vital_history[1]
		if(world.time - oldest["time"] <= 1 MINUTES)
			break
		vital_history.Cut(1, 2)
	var/list/sample = trend_patient.field_scan_vitals(FALSE)
	sample["time"] = world.time
	sample["pulse"] = trend_patient.field_heart_rate(reading = TRUE)
	vital_history += list(sample)

/obj/machinery/computer/operating/power_change(forced = FALSE)
	. = ..()
	refresh_pulse_monitor()

/obj/machinery/computer/operating/set_broken()
	. = ..()
	refresh_pulse_monitor()

/obj/machinery/computer/operating/Destroy()
	QDEL_NULL(pulse_monitor)
	trend_patient = null
	vital_history.Cut()
	if(table && table.computer == src)
		table.computer = null
		table = null
	if(currentPatient)
		currentPatient = null
	return ..()

/obj/machinery/computer/operating/attack_ai(mob/user)
	add_fingerprint(user)
	if(stat & (BROKEN|NOPOWER))
		return
	ui_interact(user)

/obj/machinery/computer/operating/attack_hand(mob/user)
	if(..(user))
		return

	if(stat & (NOPOWER|BROKEN))
		return

	add_fingerprint(user)
	ui_interact(user)

/obj/machinery/computer/operating/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/simple/trauma_doll))

/obj/machinery/computer/operating/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "OperatingComputer", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/machinery/computer/operating/ui_data(mob/user)
	var/list/data = list()
	var/mob/living/carbon/occupant
	if(table)
		occupant = table.patient
	data["hasOccupant"] = occupant ? 1 : 0
	var/occupantData[0]

	if(occupant)
		occupantData["name"] = occupant.name
		occupantData["stat"] = occupant.stat
		occupantData["health"] = occupant.health
		occupantData["maxHealth"] = occupant.maxHealth
		occupantData["minHealth"] = HEALTH_THRESHOLD_DEAD
		occupantData["bruteLoss"] = occupant.getBruteLoss()
		occupantData["oxyLoss"] = occupant.getOxyLoss()
		occupantData["toxLoss"] = occupant.getToxLoss()
		occupantData["fireLoss"] = occupant.getFireLoss()
		occupantData["paralysis"] = occupant.AmountParalyzed()
		occupantData["hasBlood"] = 0
		occupantData["bodyTemperature"] = occupant.bodytemperature
		occupantData["maxTemp"] = 1000 // If you get a burning vox armalis into the sleeper, congratulations
		// Because we can put simple_animals in here, we need to do something tricky to get things working nice
		occupantData["temperatureSuitability"] = 0 // 0 is the baseline
		if(ishuman(occupant) && occupant.dna.species)
			var/datum/species/sp = occupant.dna.species
			if(occupant.bodytemperature < sp.cold_level_3)
				occupantData["temperatureSuitability"] = -3
			else if(occupant.bodytemperature < sp.cold_level_2)
				occupantData["temperatureSuitability"] = -2
			else if(occupant.bodytemperature < sp.cold_level_1)
				occupantData["temperatureSuitability"] = -1
			else if(occupant.bodytemperature > sp.heat_level_3)
				occupantData["temperatureSuitability"] = 3
			else if(occupant.bodytemperature > sp.heat_level_2)
				occupantData["temperatureSuitability"] = 2
			else if(occupant.bodytemperature > sp.heat_level_1)
				occupantData["temperatureSuitability"] = 1
		else if(isanimal(occupant))
			var/mob/living/simple_animal/silly = occupant
			var/datum/component/animal_temperature/temp = silly.GetComponent(/datum/component/animal_temperature)
			if(silly.bodytemperature < temp?.minbodytemp)
				occupantData["temperatureSuitability"] = -3
			else if(silly.bodytemperature > temp?.maxbodytemp)
				occupantData["temperatureSuitability"] = 3
		// Blast you, imperial measurement system
		occupantData["btCelsius"] = occupant.bodytemperature - T0C
		occupantData["btFaren"] = ((occupant.bodytemperature - T0C) * (9.0/5.0))+ 32

		if(ishuman(occupant) && !HAS_TRAIT(occupant, TRAIT_NO_BLOOD))
			var/mob/living/carbon/human/H = occupant
			occupantData["pulse"] = occupant.get_pulse(GETPULSE_TOOL)
			occupantData["hasBlood"] = 1
			occupantData["bloodLevel"] = round(occupant.blood_volume)
			occupantData["bloodMax"] = H.max_blood
			occupantData["bloodPercent"] = round(100*(occupant.blood_volume/H.max_blood), 0.01) //copy pasta ends here

			occupantData["bloodType"] = occupant.dna.blood_type
		var/mob/living/carbon/human/subject = table.scan_patient()
		if(subject && table.computer == src)
			occupantData["patientId"] = subject.UID()
			occupantData["traumaDoll"] = subject.inspection_data(user, TRAUMA_SCAN_FULL, TRUE)
		if(occupant == trend_patient && length(vital_history))
			occupantData["current"] = vital_history[length(vital_history)]
			occupantData["history"] = vital_history.Copy()
			occupantData["cardiacAdvice"] = trend_patient.field_cardiac_guidance()
			occupantData["condition"] = trend_patient.field_condition_text()
			occupantData["patientId"] = occupant.UID()
			occupantData["ventilating"] = table.ventilating
			occupantData["gasSupply"] = table.air_tank ? table.air_tank.declent_ru(NOMINATIVE) : "воздух помещения"
			occupantData["ventilatorBlocker"] = table.ventilator_blocker()
			var/obj/item/organ/external/chest/chest = trend_patient.get_organ(BODY_ZONE_CHEST)
			if(istype(chest) && chest.attached_drain?.is_connected(chest))
				occupantData["drain"] = "[round(chest.attached_drain.collected_blood, 0.1)] ед. в сборнике. [chest.attached_drain.flow_description()]"
		if(length(occupant.surgeries))
			occupantData["inSurgery"] = 1
			occupantData["surgeries"] = list()
			for(var/datum/surgery/procedure in occupant.surgeries)
				var/datum/surgery_step/surgery_step = procedure.get_surgery_step()
				var/list/surgery_desc = list("[capitalize(surgery_step.get_step_information(procedure))]")
				if(surgery_step.repeatable)
					var/datum/surgery_step/next = procedure.get_surgery_next_step()
					if(next)
						surgery_desc += " или [capitalize(next.get_step_information(procedure))]"
				var/obj/item/organ/organ
				if(ishuman(occupant))
					var/mob/living/carbon/human/H = occupant
					organ = H.bodyparts_by_name[procedure.location]
				occupantData["surgeries"] += list(list(
					"bodypartName" = capitalize(organ?.declent_ru(NOMINATIVE) || procedure.location),
					"surgeryName" = capitalize(procedure.name),
					"stepName" = surgery_desc.Join("")
				))

	data["occupant"] = occupantData
	data["verbose"] = verbose
	data["oxyAlarm"] = oxyAlarm
	data["choice"] = choice
	data["health"] = healthAnnounce
	data["crit"] = crit
	data["healthAlarm"] = healthAlarm
	data["oxy"] = oxy

	return data

/obj/machinery/computer/operating/ui_act(action, params)
	if(..())
		return
	if(stat & (NOPOWER|BROKEN))
		return

	if((usr.contents.Find(src) || (in_range(src, usr) && isturf(src.loc))) || (issilicon(usr)))
		usr.set_machine(src)

	. = TRUE
	switch(action)
		if("output", "window", "treat")
			var/mob/living/carbon/human/subject = table?.scan_patient()
			if(!subject || table.computer != src || subject.UID() != params["patient"])
				return FALSE
			if(action == "treat")
				return subject.treat_from_doll(usr, params["part"], params["target"], TRAUMA_SCAN_FULL)
			subject.show_trauma_report(usr, action == "window")
		if("ventilator")
			if(!table?.patient || table.patient.UID() != params["patient"] || table.computer != src)
				return FALSE
			if(table.ventilating)
				table.stop_ventilator()
			else
				table.ventilating = table.ventilator_breath()
		if("verboseOn")
			verbose = TRUE
			refresh_pulse_monitor()
		if("verboseOff")
			verbose = FALSE
			refresh_pulse_monitor()
		if("healthOn")
			healthAnnounce = TRUE
		if("healthOff")
			healthAnnounce = FALSE
		if("critOn")
			crit = TRUE
		if("critOff")
			crit = FALSE
		if("oxyOn")
			oxy = TRUE
		if("oxyOff")
			oxy = FALSE
		if("oxy_adj")
			oxyAlarm = clamp(text2num(params["new"]), -100, 100)
		if("choiceOn")
			choice = TRUE
		if("choiceOff")
			choice = FALSE
		if("health_adj")
			healthAlarm = clamp(text2num(params["new"]), -100, 100)
		else
			return FALSE

/obj/machinery/computer/operating/process()
	refresh_pulse_monitor()
	if(stat & (NOPOWER|BROKEN))
		return
	if(!table) //Does this Operating Computer have an Operating Table connected to it?
		return
	if(!verbose) //Are the speakers on?
		return
	if(!table.patient) //Is there a patient on the table?
		currentPatient = null
		return
	var/patientStatus // Tell the computer what to say based on the status of the patient on the table.
	var/isNewPatient = (table.patient != currentPatient) //Is this a new Patient?

	if(table.patient.stat == DEAD || HAS_TRAIT(table.patient, TRAIT_FAKEDEATH))
		patientStatus = "зафиксирована смерть"
	else if(table.patient.stat == CONSCIOUS)
		patientStatus = "в сознании"
	else if(table.patient.stat == UNCONSCIOUS)
		patientStatus = "без сознания"

	if(isNewPatient)
		atom_say("Обнаружен новый пациент, загрузка показаний.", use_tts = FALSE)
		var/blood_type_msg
		if(ishuman(table.patient))
			blood_type_msg = table.patient.dna.blood_type
		else
			blood_type_msg = "\[ОШИБКА: НЕИЗВЕСТНО\]"
		atom_say("[table.patient], группа крови [blood_type_msg], [patientStatus].", use_tts = FALSE)
		SStgui.update_uis(src)
		patientStatusHolder = table.patient.stat
		currentPatient = table.patient

	if(nextTick < world.time)
		nextTick=world.time + OP_COMPUTER_COOLDOWN
		if(trend_patient)
			if(crit && (trend_patient.undergoing_cardiac_arrest() || trend_patient.field_condition_band() >= 4))
				playsound(src, 'sound/machines/defib_success.ogg', 50, FALSE)
			if(oxy && !HAS_TRAIT(trend_patient, TRAIT_NO_BREATH) && 100 * trend_patient.field_ventilation() <= oxyAlarm)
				playsound(src, 'sound/machines/defib_saftyoff.ogg', 50, FALSE)
			if(healthAnnounce && 100 * trend_patient.field_perfusion_pressure() <= healthAlarm)
				atom_say("[trend_patient.field_condition_text()]. Перфузия [round(100 * trend_patient.field_perfusion_pressure())] %.", use_tts = FALSE)
		else
			if(crit && table.patient.health <= -50)
				playsound(src, 'sound/machines/defib_success.ogg', 50, FALSE)
			if(oxy && table.patient.getOxyLoss() > oxyAlarm)
				playsound(src, 'sound/machines/defib_saftyoff.ogg', 50, FALSE)
			if(healthAnnounce && table.patient.health <= healthAlarm)
				atom_say("Оценка здоровья пациента: [round(table.patient.health)] %.", use_tts = FALSE)
		if(table.patient.stat != patientStatusHolder)
			atom_say("Состояние пациента: [patientStatus].", use_tts = FALSE)
			patientStatusHolder = table.patient.stat

/obj/machinery/computer/operating/old_frame
	icon = 'icons/obj/machines/computer3.dmi'
	icon_screen = "med_oldframe"
	icon_state = "frame-med"
	icon_keyboard = "kb5"

#undef OP_COMPUTER_COOLDOWN
