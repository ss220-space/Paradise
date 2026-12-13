//Medbot
/mob/living/simple_animal/bot/medbot
	name = "Medibot"
	desc = "Маленький медицинский робот. Выглядит несколько подавленным."
	icon_state = "medibot0"
	density = FALSE
	pass_flags = PASSMOB|PASSFLAPS

	radio_channel = MED_FREQ_NAME

	bot_type = MED_BOT
	bot_filter = RADIO_MEDBOT
	model = "Medibot"
	bot_purpose = "найти раненых членов экипажа и проследить, чтобы они были исцелены"
	bot_core_type = /obj/machinery/bot_core/medbot
	window_id = "automed"
	window_name = "Автоматическая Медицинская Единица v1.1"
	path_image_color = "#DDDDFF"
	data_hud_type = DATA_HUD_MEDICAL_ADVANCED

	/// Can be set to draw from this for reagents.
	var/obj/item/reagent_containers/cup/reagent_glass = null
	/// Set to "tox", "ointment" or "o2" for the other two firstaid kits.
	var/skin = null
	var/mob/living/carbon/patient = null
	var/mob/living/carbon/oldpatient = null
	var/oldloc = null
	var/last_found = 0
	var/last_warning = 0
	/// Don't spam the "HEY I'M COMING" messages
	var/last_newpatient_speak = 0
	/// How much reagent do we inject at a time?
	var/injection_amount = 15
	/// Start healing when they have this much damage in a category
	var/heal_threshold = 10
	/// Use reagents in beaker instead of default treatment agents.
	var/use_beaker = FALSE
	/// If active, the bot will transmit a critical patient alert to MedHUD users.
	var/declare_crit = TRUE
	/// Prevents spam of critical patient alerts.
	var/declare_cooldown = FALSE
	/// If enabled, the Medibot will not move automatically.
	var/stationary_mode = FALSE
	///Setting which reagents to use to treat what by default. By id.
	var/treatment_brute = /datum/reagent/medicine/salglu_solution
	var/treatment_oxy = /datum/reagent/medicine/salbutamol
	var/treatment_fire = /datum/reagent/medicine/salglu_solution
	var/treatment_tox = /datum/reagent/medicine/charcoal
	var/treatment_virus = /datum/reagent/medicine/spaceacillin
	/// If on, the bot will attempt to treat viral infections, curing them if possible.
	var/treat_virus = TRUE
	/// Self explanatory :)
	var/shut_up = FALSE
	/// Will it only treat operatives?
	var/syndicate_aligned = FALSE
	var/drops_parts = TRUE

/mob/living/simple_animal/bot/medbot/get_ru_names()
	return alist(
		NOMINATIVE = "медбот",
		GENITIVE = "медбота",
		DATIVE = "медботу",
		ACCUSATIVE = "медбота",
		INSTRUMENTAL = "медботом",
		PREPOSITIONAL = "медботе",
	)

/mob/living/simple_animal/bot/medbot/tox
	skin = "tox"

/mob/living/simple_animal/bot/medbot/o2
	skin = "o2"

/mob/living/simple_animal/bot/medbot/brute
	skin = "brute"

/mob/living/simple_animal/bot/medbot/fire
	skin = "ointment"

/mob/living/simple_animal/bot/medbot/adv
	skin = "adv"

/mob/living/simple_animal/bot/medbot/fish
	skin = "fish"

/mob/living/simple_animal/bot/medbot/machine
	skin = "machine"

/mob/living/simple_animal/bot/medbot/paramed
	skin = "paramed"

/mob/living/simple_animal/bot/medbot/mysterious
	name = "Mysterious Medibot"
	desc = "Загадочный медбот. От него веет тайнами..."
	skin = "bezerk"
	treatment_oxy = /datum/reagent/medicine/perfluorodecalin
	treatment_brute = /datum/reagent/medicine/bicaridine
	treatment_fire = /datum/reagent/medicine/kelotane

/mob/living/simple_animal/bot/medbot/mysterious/get_ru_names()
	return alist(
		NOMINATIVE = "загадочный медбот",
		GENITIVE = "загадочного медбота",
		DATIVE = "загадочному медботу",
		ACCUSATIVE = "загадочного медбота",
		INSTRUMENTAL = "загадочным медботом",
		PREPOSITIONAL = "загадочном медботе",
	)

/mob/living/simple_animal/bot/medbot/syndicate
	name = "Suspicious Medibot"
	desc = "Вам лучше быть застрахованным!"
	skin = "bezerk"
	faction = list("syndicate")
	treatment_oxy = /datum/reagent/medicine/perfluorodecalin
	treatment_brute = /datum/reagent/medicine/bicaridine
	treatment_fire = /datum/reagent/medicine/kelotane
	syndicate_aligned = TRUE
	bot_core_type = /obj/machinery/bot_core/medbot/syndicate
	control_freq = BOT_FREQ + 1000 // make it not show up on lists
	radio_channel = SYND_FREQ_NAME
	radio_config = list(PUB_FREQ_NAME = 1, MED_FREQ_NAME = 1, SYND_FREQ_NAME = 1)

/mob/living/simple_animal/bot/medbot/syndicate/get_ru_names()
	return alist(
		NOMINATIVE = "подозрительный медбот",
		GENITIVE = "подозрительного медбота",
		DATIVE = "подозрительному медботу",
		ACCUSATIVE = "подозрительного медбота",
		INSTRUMENTAL = "подозрительным медботом",
		PREPOSITIONAL = "подозрительном медботе",
	)

/mob/living/simple_animal/bot/medbot/syndicate/Initialize(mapload, new_skin)
	. = ..()
	Radio.syndiekey = new /obj/item/encryptionkey/syndicate

/mob/living/simple_animal/bot/medbot/syndicate/emagged
	emagged = 2
	declare_crit = FALSE
	drops_parts = FALSE

/mob/living/simple_animal/bot/medbot/update_icon_state()
	if(!on)
		icon_state = "medibot0"
		return
	if(mode == BOT_HEALING)
		icon_state = "medibots[stationary_mode]"
		return
	else if(stationary_mode) //Bot has yellow light to indicate stationary mode.
		icon_state = "medibot2"
	else
		icon_state = "medibot1"

/mob/living/simple_animal/bot/medbot/update_overlays()
	. = ..()
	if(skin)
		. += "medskin_[skin]"

/mob/living/simple_animal/bot/medbot/Initialize(mapload, new_skin)
	. = ..()
	var/datum/job/medical/doctor/J = new /datum/job/medical/doctor
	access_card.access += J.get_access()
	prev_access = access_card.access
	qdel(J)

	if(new_skin)
		skin = new_skin
	update_icon()
	if(HAS_TRAIT(SSstation, STATION_TRAIT_MEDBOT_MANIA) && is_station_level(z))
		treatment_brute = /datum/reagent/medicine/bicaridine
		treatment_fire = /datum/reagent/medicine/kelotane
		treatment_oxy = /datum/reagent/medicine/perfluorodecalin
		treatment_tox = /datum/reagent/medicine/pen_acid

/mob/living/simple_animal/bot/medbot/bot_reset()
	..()
	patient = null
	oldpatient = null
	oldloc = null
	last_found = world.time
	declare_cooldown = FALSE
	update_icon()

/mob/living/simple_animal/bot/medbot/proc/soft_reset() //Allows the medibot to still actively perform its medical duties without being completely halted as a hard reset does.
	path = list()
	patient = null
	mode = BOT_IDLE
	last_found = world.time
	update_icon()

/mob/living/simple_animal/bot/medbot/set_custom_texts()
	text_hack = "Вы взломали микросхемы синтезатора реагентов [declent_ru(GENITIVE)]."
	text_dehack = "Вы восстановили микросхемы синтезатора реагентов [declent_ru(GENITIVE)]."
	text_dehack_fail = "[DECLENT_RU_CAP(src, NOMINATIVE)] выглядит повреждённым и не может быть перепрограммирован!"

/mob/living/simple_animal/bot/medbot/get_controls(mob/user)
	var/dat
	dat += hack(user)
	dat += showpai(user)
	dat += "<tt><b>Панель управления медицинским роботом v1.1</b></tt><br><br>"
	dat += "Состояние: <a href='byond://?src=[UID()];power=1'>[on ? "Включён" : "Выключен"]</a><br>"
	dat += "Панель технического обслуживания [open ? "открыта" : "закрыта"]<br>"
	dat += "Ёмкость: "
	if(reagent_glass)
		dat += "<a href='byond://?src=[UID()];eject=1'>Установлена \[[reagent_glass.reagents.total_volume]/[reagent_glass.reagents.maximum_volume]\]</a>"
	else
		dat += "Не установлена"
	dat += "<br>Управление поведением [locked ? "заблокировано" : "разблокировано"]<hr>"
	if(!locked || issilicon(user) || user.can_admin_interact())
		dat += "<tt>Порог лечения: "
		dat += "<a href='byond://?src=[UID()];adj_threshold=-10'>--</a> "
		dat += "<a href='byond://?src=[UID()];adj_threshold=-5'>-</a> "
		dat += "[heal_threshold] "
		dat += "<a href='byond://?src=[UID()];adj_threshold=5'>+</a> "
		dat += "<a href='byond://?src=[UID()];adj_threshold=10'>++</a>"
		dat += "</tt><br>"

		dat += "<tt>Объём инъекции: "
		dat += "<a href='byond://?src=[UID()];adj_inject=-5'>-</a> "
		dat += "[injection_amount] "
		dat += "<a href='byond://?src=[UID()];adj_inject=5'>+</a> "
		dat += "</tt><br>"

		dat += "Источник реагентов: "
		dat += "<a href='byond://?src=[UID()];use_beaker=1'>[use_beaker ? "Установленная ёмкость (Если доступна)" : "Внутренний синтезатор"]</a><br>"

		dat += "Лечить вирусные инфекции: <a href='byond://?src=[UID()];virus=1'>[treat_virus ? "Да" : "Нет"]</a><br>"
		dat += "Динамик [shut_up ? "выключен" : "включён"]. <a href='byond://?src=[UID()];togglevoice=[1]'>Переключить</a><br>"
		dat += "Оповещать о тяжелораненых: <a href='byond://?src=[UID()];critalerts=1'>[declare_crit ? "Да" : "Нет"]</a><br>"
		dat += "Режим патрулирования: <a href='byond://?src=[UID()];operation=patrol'>[auto_patrol ? "Да" : "Нет"]</a><br>"
		dat += "Стационарный режим: <a href='byond://?src=[UID()];stationary=1'>[stationary_mode ? "Да" : "Нет"]</a><br>"

	return dat

/mob/living/simple_animal/bot/medbot/Topic(href, href_list)
	if(..())
		return TRUE

	if(href_list["adj_threshold"])
		var/adjust_num = text2num(href_list["adj_threshold"])
		heal_threshold += adjust_num
		if(heal_threshold < 5)
			heal_threshold = 5
		if(heal_threshold > 75)
			heal_threshold = 75

	else if(href_list["adj_inject"])
		var/adjust_num = text2num(href_list["adj_inject"])
		injection_amount += adjust_num
		if(injection_amount < 5)
			injection_amount = 5
		if(injection_amount > 15)
			injection_amount = 15

	else if(href_list["use_beaker"])
		use_beaker = !use_beaker

	else if(href_list["eject"] && (!isnull(reagent_glass)))
		if(ishuman(usr))
			usr.put_in_active_hand(reagent_glass, ignore_anim = FALSE)
		else
			reagent_glass.forceMove(get_turf(src))
		reagent_glass = null
		balloon_alert(usr, "ёмкость извлечена")

	else if(href_list["togglevoice"])
		shut_up = !shut_up

	else if(href_list["critalerts"])
		declare_crit = !declare_crit

	else if(href_list["stationary"])
		stationary_mode = !stationary_mode
		path = list()
		update_icon()

	else if(href_list["virus"])
		treat_virus = !treat_virus

	update_controls()

/mob/living/simple_animal/bot/medbot/attackby(obj/item/I, mob/user, params)
	var/current_health = health
	if(user.a_intent == INTENT_HARM)
		current_health = health
		. = ..()
		if(ATTACK_CHAIN_CANCEL_CHECK(.) || health >= current_health)
			return .
		step_to(src, (get_step_away(src, user)))	//if medbot took some damage
		return .

	if(iscup(I))
		add_fingerprint(user)
		if(locked)
			balloon_alert(user, "техпанель заблокирована!")
			return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK
		if(reagent_glass)
			balloon_alert(user, "слот для ёмкости занят!")
			return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..() | ATTACK_CHAIN_NO_AFTERATTACK
		reagent_glass = I
		balloon_alert(user, "ёмкость установлена")
		show_controls(user)
		return ATTACK_CHAIN_PROCEED_SUCCESS|ATTACK_CHAIN_NO_AFTERATTACK

	current_health = health
	. = ..()
	if(ATTACK_CHAIN_CANCEL_CHECK(.) || health >= current_health)
		return .
	step_to(src, (get_step_away(src, user)))	//if medbot took some damage

/mob/living/simple_animal/bot/medbot/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(!. || emagged != 2)
		return .
	declare_crit = FALSE
	audible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] странно жужжит."))
	flick("medibot_spark", src)
	if(user)
		oldpatient = user
		to_chat(user, span_notice("Вы замыкаете микросхемы синтеза реагентов [declent_ru(GENITIVE)]."))
	return TRUE

/mob/living/simple_animal/bot/medbot/process_scan(mob/living/carbon/human/H)
	if(buckled)
		if((last_warning + 30 SECONDS) < world.time)
			speak(span_danger("Движение невозможно! Режим ожидания."))
			playsound(loc, 'sound/machines/buzz-two.ogg', 50, FALSE)
			last_warning = world.time
		return
	if(H.stat == DEAD)
		return

	if((H == oldpatient) && (world.time < last_found + 20 SECONDS))

		return

	if(assess_patient(H))
		last_found = world.time
		if((last_newpatient_speak + 30 SECONDS) < world.time) //Don't spam these messages!
			var/list/messagevoice = list("Эй, [H.name]! Держись, я уже иду!" = 'sound/voice/mcoming.ogg',
										"Подожди, [H.name]! Я спешу на помощь!" = 'sound/voice/mhelp.ogg',
										"[H.name], кажется, вы ранены!" = 'sound/voice/minjured.ogg')
			var/message = pick(messagevoice)
			speak(message)
			playsound(loc, messagevoice[message], 50, FALSE)
			last_newpatient_speak = world.time
		return H

/mob/living/simple_animal/bot/medbot/handle_automated_action()
	if(!..())
		return

	if(mode == BOT_HEALING)
		return

	if(frustration > 8)
		oldpatient = patient
		soft_reset()

	if(!patient)
		if(!shut_up && prob(1))
			var/list/messagevoice = list("Ты, надень свою маску!" = 'sound/voice/mradar.ogg',
										"Что-то всегда идёт не так, но я справлюсь." = 'sound/voice/mcatch.ogg',
										"А ведь я мог бы стать пластическим хирургом..." = 'sound/voice/msurgeon.ogg',
										"Что это за медотсек? Все мрут, словно мухи." = 'sound/voice/mflies.ogg')
			var/message = pick(messagevoice)
			speak(message)
			playsound(loc, messagevoice[message], 50, FALSE)
		var/scan_range = (stationary_mode ? 1 : DEFAULT_SCAN_RANGE) //If in stationary mode, scan range is limited to adjacent patients.
		patient = scan(/mob/living/carbon/human, oldpatient, scan_range)
		oldpatient = patient

	if(patient && (get_dist(src,patient) <= 1)) //Patient is next to us, begin treatment!
		if(mode != BOT_HEALING)
			mode = BOT_HEALING
			update_icon()
			frustration = 0
			medicate_patient(patient)
		return

	//Patient has moved away from us!
	else if(patient && length(path) && (get_dist(patient,path[length(path)]) > 2))
		path = list()
		mode = BOT_IDLE
		last_found = world.time

	else if(stationary_mode && patient) //Since we cannot move in this mode, ignore the patient and wait for another.
		soft_reset()
		return

	if(patient && !length(path) && (get_dist(src,patient) > 1))
		path = get_path_to(src, patient, max_distance = 30, access = access_card.GetAccess())
		mode = BOT_MOVING
		if(!length(path)) //try to get closer if you can't reach the patient directly
			path = get_path_to(src, patient, max_distance = 30, mintargetdist = 1, access = access_card.GetAccess())
			if(!length(path)) //Do not chase a patient we cannot reach.
				soft_reset()

	if(length(path) && patient)
		if(!bot_move(path[length(path)]))
			oldpatient = patient
			soft_reset()
		return

	if(length(path) > 8 && patient)
		frustration++

	if(auto_patrol && !stationary_mode && !patient)
		if(mode == BOT_IDLE || mode == BOT_START_PATROL)
			start_patrol()

		if(mode == BOT_PATROL)
			bot_patrol()

/mob/living/simple_animal/bot/medbot/proc/assess_beaker_injection(mob/living/carbon/C)
	//If we have and are using a medicine beaker, return any reagent the patient is missing
	if(use_beaker && reagent_glass?.reagents.total_volume)
		for(var/datum/reagent/R in reagent_glass.reagents.reagent_list)
			if(!C.reagents.has_reagent(R.type))
				return R.type

/mob/living/simple_animal/bot/medbot/proc/assess_viruses(mob/living/carbon/C)
	. = FALSE

	if(!treat_virus)
		return

	for(var/datum/disease/D as anything in C.diseases)
		if(!(D.visibility_flags & HIDDEN_HUD) && D.discovered && D.severity != DISEASE_SEVERITY_POSITIVE)
			return TRUE //Medbots see viruses if they displayed on HUD, ignoring safe viruses

/mob/living/simple_animal/bot/medbot/proc/select_medication(mob/living/carbon/C, beaker_injection)
	var/treatable_virus = assess_viruses(C)
	var/mob/living/carbon/human/patient_human = C
	var/field = istype(patient_human) && patient_human.uses_field_trauma()
	var/treatable_brute = FALSE
	var/treatable_fire = FALSE
	var/treatable_oxy = C.medical_hypoxia(heal_threshold + 15)
	var/treatable_tox = C.getToxLoss() >= heal_threshold
	var/bleeding = FALSE
	if(field)
		var/brute = 0
		var/burn = 0
		for(var/obj/item/organ/external/part as anything in patient_human.bodyparts)
			if(part.is_robotic())
				continue
			bleeding ||= part.has_internal_bleeding() || part.surface_bleeding() > 0
			if(!part.accepts_tissue_treatment())
				continue
			for(var/datum/field_wound/wound as anything in part.field_wounds)
				if(!wound.treatment_capacity())
					continue
				if(istype(wound, /datum/field_wound/burn))
					burn += wound.remaining_impact()
				else
					brute += wound.remaining_impact()
		treatable_brute = brute >= heal_threshold
		treatable_fire = burn >= heal_threshold
		bleeding = bleeding && !HAS_TRAIT(C, TRAIT_NO_BLOOD)
	else
		treatable_brute = C.getBruteLoss() >= heal_threshold
		treatable_fire = C.getFireLoss() >= heal_threshold

	if(((!field && !C.has_organic_damage()) || !(bleeding || treatable_brute || treatable_fire || treatable_oxy || treatable_tox)) && !treatable_virus)
		return //No organic damage or injuries aren't severe enough, and no virus to treat; abort mission

	if(beaker_injection)
		return beaker_injection //Custom beaker injections have priority

	if(field && treatable_oxy && !C.reagents.has_reagent(treatment_oxy))
		return treatment_oxy
	if(bleeding && !C.reagents.has_reagent(/datum/reagent/medicine/traneksam_acid))
		return /datum/reagent/medicine/traneksam_acid
	if(treatable_virus && !C.reagents.has_reagent(treatment_virus))
		return treatment_virus
	if(treatable_brute && !C.reagents.has_reagent(treatment_brute))
		return treatment_brute
	if(treatable_fire && !C.reagents.has_reagent(treatment_fire))
		return treatment_fire
	if(treatable_oxy && !C.reagents.has_reagent(treatment_oxy))
		return treatment_oxy
	if(treatable_tox && !C.reagents.has_reagent(treatment_tox))
		return treatment_tox

/mob/living/simple_animal/bot/medbot/proc/assess_patient(mob/living/carbon/C, expected_reagent = null)
	//Time to see if they need medical help!
	if(C.stat == DEAD)
		return FALSE //welp too late for them!

	if(C.suiciding)
		return FALSE //Kevorkian school of robotic medical assistants.

	// is secretly a silicon
	if(ishuman(C))
		var/mob/living/carbon/human/H = C
		if(H.dna.species && H.dna.species.reagent_tag == SYNTHETIC)
			return FALSE

	if(emagged == 2 || hijacked) //Everyone needs our medicine. (Our medicine is toxins)
		return TRUE

	if(syndicate_aligned && !("syndicate" in C.faction))
		return FALSE

	if(declare_crit && C.medical_crisis()) //Critical condition! Call for help!
		declare(C)

	var/medication = select_medication(C, assess_beaker_injection(C))
	return !isnull(medication) && (!expected_reagent || medication == expected_reagent)

/mob/living/simple_animal/bot/medbot/OnUnarmedAttack(atom/A, proximity_flag, list/modifiers)
	if(iscarbon(A))
		var/mob/living/carbon/C = A
		patient = C
		mode = BOT_HEALING
		update_icon()
		medicate_patient(C)
		update_icon()
	else
		..()

/mob/living/simple_animal/bot/medbot/examinate(atom/A as mob|obj|turf in view(client.maxview(), client.eye))
	..()
	if(has_vision(information_only = TRUE))
		chemscan(src, A)

/mob/living/simple_animal/bot/medbot/proc/medicate_patient(mob/living/carbon/C)
	if(!on)
		return

	if(!istype(C))
		oldpatient = patient
		soft_reset()
		return

	if(C.stat == DEAD || HAS_TRAIT(C, TRAIT_FAKEDEATH))
		var/list/messagevoice = list("Нет, не оставляй меня!" = 'sound/voice/mno.ogg',
									"Живи, чёрт возьми! ЖИВИ!" = 'sound/voice/mlive.ogg',
									"Я... Я ещё не терял пациента. Не сегодня, имею ввиду." = 'sound/voice/mlost.ogg')
		var/message = pick(messagevoice)
		speak(message)
		playsound(loc, messagevoice[message], 50, FALSE)
		oldpatient = patient
		soft_reset()
		return

	var/reagent_id
	var/beaker_injection //If and what kind of beaker reagent needs to be injected

	if(emagged == 2 || hijacked) //Emagged! Time to poison everybody.
		reagent_id = /datum/reagent/pancuronium
	else
		beaker_injection = assess_beaker_injection(C)
		reagent_id = select_medication(C, beaker_injection)

	if(!reagent_id) //If they don't need any of that they're probably cured!
		var/list/messagevoice = list("Как новенький!" = 'sound/voice/mpatchedup.ogg',
									"Кто яблоко в день съедает, у того [declent_ru(NOMINATIVE)] не бывает!" = 'sound/voice/mapple.ogg',
									"Скоро полегчает!" = 'sound/voice/mfeelbetter.ogg')
		var/message = pick(messagevoice)
		speak(message)
		playsound(loc, messagevoice[message], 50, FALSE)
		bot_reset()
		return
	else
		if(!emagged && !hijacked && check_overdose(patient, reagent_id, injection_amount))
			soft_reset()
			return
		C.visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] пытается сделать укол [patient]!"),
									span_userdanger("[DECLENT_RU_CAP(src, NOMINATIVE)] пытается сделать вам укол!"))

		addtimer(CALLBACK(src, PROC_REF(do_inject), C, !isnull(beaker_injection), reagent_id), 3 SECONDS)

/mob/living/simple_animal/bot/medbot/proc/do_inject(mob/living/carbon/C, inject_beaker, reagent_id)
	if(QDELETED(src) || QDELETED(C))
		return
	// A delayed injection must still match this patient and the current indication.
	var/can_inject = patient == C && in_range(src, C) && on && assess_patient(C, reagent_id)
	if(can_inject && !emagged && !hijacked && !inject_beaker)
		can_inject = !check_overdose(C, reagent_id, injection_amount)
	if(can_inject)
		if(inject_beaker)
			if(use_beaker && reagent_glass?.reagents.total_volume)
				var/fraction = min(injection_amount/reagent_glass.reagents.total_volume, 1)
				reagent_glass.reagents.reaction(patient, REAGENT_INGEST, fraction)
				reagent_glass.reagents.trans_to(patient, injection_amount) //Inject from beaker instead.
		else
			patient.reagents.add_reagent(reagent_id, injection_amount)

		C.visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] сделал укол [patient] своим шприцем!"),
						span_userdanger("[DECLENT_RU_CAP(src, NOMINATIVE)] сделал вам укол своим шприцем!"))
	else
		visible_message("[DECLENT_RU_CAP(src, NOMINATIVE)] убирает свой шприц.")

	update_icon()
	soft_reset()

/mob/living/simple_animal/bot/medbot/proc/check_overdose(mob/living/carbon/patient, reagent_id, injection_amount)
	var/datum/reagent/R  = GLOB.chemical_reagents_list[reagent_id]
	if(!R.overdose_threshold)
		return FALSE
	var/current_volume = patient.reagents.get_reagent_amount(reagent_id)
	if(current_volume + injection_amount > R.overdose_threshold)
		return TRUE
	return FALSE

/mob/living/simple_animal/bot/medbot/explode()
	on = FALSE
	visible_message(span_userdanger("[DECLENT_RU_CAP(src, NOMINATIVE)] разлетается на части!"))
	var/turf/Tsec = get_turf(src)

	if(drops_parts)
		switch(skin)
			if("ointment")
				new /obj/item/storage/firstaid/fire/empty(Tsec)
			if("tox")
				new /obj/item/storage/firstaid/toxin/empty(Tsec)
			if("o2")
				new /obj/item/storage/firstaid/o2/empty(Tsec)
			if("brute")
				new /obj/item/storage/firstaid/brute/empty(Tsec)
			if("adv")
				new /obj/item/storage/firstaid/adv/empty(Tsec)
			if("bezerk")
				var/obj/item/storage/firstaid/tactical/empty/T = new(Tsec)
				T.syndicate_aligned = syndicate_aligned //This is a special case since Syndicate medibots and the mysterious medibot look the same; we also dont' want crew building Syndicate medibots if the mysterious medibot blows up.
			if("fish")
				new /obj/item/storage/firstaid/aquatic_kit(Tsec)
			if("machine")
				new /obj/item/storage/firstaid/machine/empty(Tsec)
			if("paramed")
				new /obj/item/storage/firstaid/paramed/empty(Tsec)
			else
				new /obj/item/storage/firstaid(Tsec)

		new /obj/item/assembly/prox_sensor(Tsec)

		new /obj/item/healthanalyzer(Tsec)

		if(prob(50))
			drop_part(robot_arm, Tsec)

	if(reagent_glass)
		reagent_glass.forceMove(Tsec)
		reagent_glass = null

	if(emagged && prob(25))
		playsound(loc, 'sound/voice/minsult.ogg', 50, FALSE)

	do_sparks(3, TRUE, src)
	return ..()

/mob/living/simple_animal/bot/medbot/proc/declare(crit_patient)
	if(declare_cooldown)
		return
	if(syndicate_aligned)
		return
	var/area/location = get_area(src)
	speak("Нужна срочная медицинская помощь! [crit_patient ? "<b>[crit_patient]</b>" : "Пациент"] в тяжёлом состоянии в локации [location]!", radio_channel)
	declare_cooldown = TRUE
	spawn(200) //Twenty seconds
		declare_cooldown = FALSE

/obj/machinery/bot_core/medbot
	req_access = list(ACCESS_MEDICAL, ACCESS_ROBOTICS)

/obj/machinery/bot_core/medbot/syndicate
	req_access = list(ACCESS_SYNDICATE)
