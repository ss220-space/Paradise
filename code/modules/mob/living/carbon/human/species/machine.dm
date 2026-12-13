/datum/species/machine
	var/assembling_chassis = FALSE
	name = SPECIES_MACHINEPERSON
	name_plural = "Machines"
	ru_genitive = "машины"

	blurb = "Positronic intelligence really took off in the 26th century, and it is not uncommon to see independant, free-willed \
	robots on many human stations, particularly in fringe systems where standards are slightly lax and public opinion less relevant \
	to corporate operations. IPCs (Integrated Positronic Chassis) are a loose category of self-willed robots with a humanoid form, \
	generally self-owned after being 'born' into servitude; they are reliable and dedicated workers, albeit more than slightly \
	inhuman in outlook and perspective."

	icobase = 'icons/mob/human_races/r_machine.dmi'
	deform = 'icons/mob/human_races/r_machine.dmi'
	language = LANGUAGE_TRINARY
	remains_type = /obj/effect/decal/remains/robot
	skinned_type = /obj/item/stack/sheet/metal // Let's grind up IPCs for station resources!

	eyes = "blank_eyes"
	tox_mod = 0
	clone_mod = 0
	death_message = "изда%(ёт,ют)% резкие пронзительные звуки и, конвульсивно подёргивая шасси, окончательно отключа%(ет,ют)%ся."
	death_sounds = list('sound/voice/borg_deathsound.ogg') //I've made this a list in the event we add more sounds for dead robots.

	inherent_traits = list(
		TRAIT_NO_BLOOD,
		TRAIT_NO_BREATH,
		TRAIT_NO_DNA,
		TRAIT_NO_SCAN,
		TRAIT_NO_PAIN,
		TRAIT_NO_INTORGANS,
		TRAIT_RADIMMUNE,
		TRAIT_VIRUSIMMUNE,
		TRAIT_NO_GERMS,
		TRAIT_NO_DECAY,	// computers that don't decay? What a lie!
		TRAIT_NO_NUTRITION_EFFECTS,
		TRAIT_TOXIMMUNE,
	)
	clothing_flags = HAS_UNDERWEAR | HAS_UNDERSHIRT | HAS_SOCKS
	bodyflags = HAS_SKIN_COLOR | HAS_HEAD_MARKINGS | HAS_HEAD_ACCESSORY | ALL_RPARTS
	taste_sensitivity = TASTE_SENSITIVITY_NO_TASTE
	blood_color = BLOOD_COLOR_MACHINE
	flesh_color = "#AAAAAA"

	//Default styles for created mobs.
	default_hair = "Blue IPC Screen"
	dies_at_threshold = TRUE
	can_revive_by_healing = 1
	has_gender = FALSE
	reagent_tag = SYNTHETIC
	male_scream_sound = list('sound/goonstation/voice/robot_scream.ogg')
	female_scream_sound = list('sound/goonstation/voice/robot_scream.ogg')
	male_cough_sounds = list('sound/effects/mob_effects/m_machine_cougha.ogg','sound/effects/mob_effects/m_machine_coughb.ogg', 'sound/effects/mob_effects/m_machine_coughc.ogg')
	female_cough_sounds = list('sound/effects/mob_effects/f_machine_cougha.ogg','sound/effects/mob_effects/f_machine_coughb.ogg')
	male_sneeze_sound = list('sound/effects/mob_effects/machine_sneeze.ogg')
	female_sneeze_sound = list('sound/effects/mob_effects/f_machine_sneeze.ogg')
	butt_sprite = "machine"
	hunger_type = "machine"

	has_organ = list(
		INTERNAL_ORGAN_BRAIN = /obj/item/organ/internal/brain/mmi_holder/posibrain,
		INTERNAL_ORGAN_HEART = /obj/item/organ/internal/cell,
		INTERNAL_ORGAN_DRIVE_CONTROLLER = /obj/item/organ/internal/drive_controller,
		INTERNAL_ORGAN_EYES = /obj/item/organ/internal/eyes/optical_sensor, //Default darksight of 2.
		INTERNAL_ORGAN_EARS = /obj/item/organ/internal/ears/microphone, //Default darksight of 2.
		INTERNAL_ORGAN_R_ARM_DEVICE = /obj/item/organ/internal/cyberimp/arm/power_cord,
	)

	meat_type = /obj/item/reagent_containers/food/snacks/meat/humanoid/machine

	has_limbs = list(
		BODY_ZONE_CHEST = list("path" = /obj/item/organ/external/chest/ipc),
		BODY_ZONE_PRECISE_GROIN = list("path" = /obj/item/organ/external/groin/ipc),
		BODY_ZONE_HEAD = list("path" = /obj/item/organ/external/head/ipc),
		BODY_ZONE_L_ARM = list("path" = /obj/item/organ/external/arm/ipc),
		BODY_ZONE_R_ARM = list("path" = /obj/item/organ/external/arm/right/ipc),
		BODY_ZONE_L_LEG = list("path" = /obj/item/organ/external/leg/ipc),
		BODY_ZONE_R_LEG = list("path" = /obj/item/organ/external/leg/right/ipc),
		BODY_ZONE_PRECISE_L_HAND = list("path" = /obj/item/organ/external/hand/ipc),
		BODY_ZONE_PRECISE_R_HAND = list("path" = /obj/item/organ/external/hand/right/ipc),
		BODY_ZONE_PRECISE_L_FOOT = list("path" = /obj/item/organ/external/foot/ipc),
		BODY_ZONE_PRECISE_R_FOOT = list("path" = /obj/item/organ/external/foot/right/ipc),
	)

	suicide_messages = list(
		"is powering down!",
		"is smashing their own monitor!",
		"is twisting their own neck!",
		"is downloading extra RAM!",
		"is frying their own circuits!",
		"is blocking their ventilation port!")

	speciesbox = /obj/item/storage/box/survival/species/machine

	liked_food = NONE
	disliked_food = NONE
	toxic_food = NONE

	age_sheet = list(
		SPECIES_AGE_MIN = 1,
		SPECIES_AGE_MAX = 58,
		JOB_MIN_AGE_HIGH_ED = 15,
		JOB_MIN_AGE_COMMAND = 15,
	)

	max_select_skills = list(
		/datum/skill/general/mech_drive = 3,
		/datum/skill/general/cooking = 1,
		/datum/skill/service/drink_mixing = 1,
		/datum/skill/service/botany = 0,
		/datum/skill/service/cleaning = 1,
		/datum/skill/engineering/construction = 3,
		/datum/skill/engineering/electrician = 4,
		/datum/skill/medical/genetic = 0,
		/datum/skill/medical/virusology = 0,
		/datum/skill/research/research = 3,
		/datum/skill/research/protolathe = 3,
		/datum/skill/research/robotics = 3,
		/datum/skill/research/xenobiology = 1,
	)

/datum/species/machine/create_organs(mob/living/carbon/human/target, list/bodyparts_to_omit, list/additional_organs)
	assembling_chassis = TRUE
	. = ..()
	assembling_chassis = FALSE
	if(target.uses_machine_trauma())
		target.updatehealth("IPC chassis assembled")

/datum/species/machine/on_species_gain(mob/living/carbon/human/human)
	. = ..()
	var/datum/action/innate/change_monitor/monitor = locate() in human.actions

	if(!monitor)
		monitor = new
		monitor.Grant(human)

	var/datum/atom_hud/data/human/medical/advanced/medhud = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	medhud.remove_atom_from_hud(human)

/datum/species/machine/gain_muscles(mob/living/target, default, max_level, can_become_stronger)
	..(target, default, max_level, FALSE)

/datum/species/machine/on_species_loss(mob/living/carbon/human/human)
	. = ..()
	var/datum/action/innate/change_monitor/monitor = locate() in human.actions
	monitor?.Remove(human)

	var/datum/atom_hud/data/human/medical/advanced/medhud = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	medhud.add_atom_to_hud(human)

/datum/species/machine/is_allowed_hair_style(mob/living/carbon/human/human, datum/robolimb/robohead, datum/sprite_accessory/style)
	. = ..()

	if(!.)
		return

	if(!robohead.is_monitor || !(style.models_allowed && (robohead.company in style.models_allowed)) && style.models_allowed)
		return FALSE

	else if(robohead.is_monitor || !(SPECIES_HUMAN in style.species_allowed))
		return FALSE

// Allows IPC's to change their monitor display
/datum/action/innate/change_monitor
	name = "Изменить монитор"
	check_flags = AB_CHECK_CONSCIOUS|AB_CHECK_INCAPACITATED|AB_CHECK_HANDS_BLOCKED
	button_icon_state = "scan_mode"

/datum/action/innate/change_monitor/Activate()
	var/mob/living/carbon/human/H = owner
	var/obj/item/organ/external/head/head_organ = H.get_organ(BODY_ZONE_HEAD)

	if(!head_organ) //If the rock'em-sock'em robot's head came off during a fight, they shouldn't be able to change their screen/optics.
		to_chat(H, span_warning("Куда делась голова? Невозможно сменить дисплей без неё."))
		return

	var/datum/robolimb/robohead = GLOB.all_robolimbs[head_organ.model]
	if(!head_organ)
		return
	if(!robohead.is_monitor) //If they've got a prosthetic head and it isn't a monitor, they've no screen to adjust. Instead, let them change the colour of their optics!
		var/optic_colour = tgui_input_color(H, "Выберите цвет оптики", H.m_colours["head"])
		if(INCAPACITATED_IGNORING(H, INCAPABLE_RESTRAINTS|INCAPABLE_GRAB))
			to_chat(H, span_warning("Ваша попытка сменить отображаемый цвет была прервана."))
			return
		if(!isnull(optic_colour))
			H.change_markings(optic_colour, "head")

	else if(robohead.is_monitor) //Means that the character's head is a monitor (has a screen). Time to customize.
		var/list/hair = list()
		for(var/key, value in SSaccessories.hairstyles_list)
			var/datum/sprite_accessory/hair/tmp_hair = value
			if((head_organ.dna.species.name in tmp_hair.species_allowed) && (robohead.company in tmp_hair.models_allowed)) //Populate the list of available monitor styles only with styles that the monitor-head is allowed to use.
				hair += key

		var/file = file2text("config/custom_sprites.txt")		//Pulls up the custom_sprites list
		var/lines = splittext(file, "\n")

		for(var/line in lines)									// Looks for lines set up as screen:ckey:screen_name
			var/list/Entry = splittext(line, ":")				// split lines
			for(var/i = 1 to length(Entry))
				Entry[i] = trim(Entry[i])						// Cleans up lines
				if(length(Entry) != 3 || Entry[1] != "screen")		// Ignore entries that aren't for screens
					continue
				if(Entry[2] == H.ckey)							// They're in the list? Custom sprite time, var and icon change required
					hair += Entry[3]							// Adds custom screen to list

		var/new_style = tgui_input_list(H, "Выберите изображение", "Изменить монитор", hair, head_organ.h_style)
		if(!new_style)
			return
		var/new_color = tgui_input_color(usr, "Выберите цвет", "Цвет монитора", head_organ.hair_colour)

		if(INCAPACITATED_IGNORING(H, INCAPABLE_RESTRAINTS|INCAPABLE_GRAB))
			to_chat(H, span_warning("Ваша попытка сменить изображения на дисплее была прервана."))
			return

		if(new_style)
			H.change_hair(new_style, 1)							// The 1 is to enable custom sprites
		if(new_color)
			H.change_hair_color(new_color)

/datum/species/machine/get_emote_pitch(mob/living/carbon/human/H, tolerance)
	return 1 + (0.01*rand(-tolerance,tolerance))

/datum/species/machine/job_pre_equip(mob/living/carbon/human/human)
	var/exoframe_path = GLOB.exoframe_types[human.client?.prefs.exoframe_type]
	if(exoframe_path)
		var/obj/item/organ/internal/cyberimp/chest/exoframe/exoframe = new exoframe_path
		exoframe.insert(human)

	return ..()

/datum/species/machine/compressor_grind(location)
	new /obj/item/stack/sheet/mineral/titanium(location)

/mob/living/carbon/human/proc/uses_machine_trauma()
	return ismachineperson(src)

/mob/living/carbon/human/proc/burn_out_ipc_core()
	var/obj/item/organ/internal/brain/mmi_holder/core = get_organ_slot(INTERNAL_ORGAN_BRAIN)
	if(!istype(core) || (!core.burned_out && core.damage < core.max_damage))
		return FALSE
	core.burned_out = TRUE
	core.damage = core.max_damage
	return TRUE

/// A power outage is reversible. The stored mind is lost only when its own module fails.
/mob/living/carbon/human/proc/ipc_shutdown_reason()
	var/obj/item/organ/internal/brain/core = get_organ_slot(INTERNAL_ORGAN_BRAIN)
	if(!core)
		return "Позитронный модуль отсутствует"
	if(core.is_dead() || core.damage >= core.max_damage)
		return "Позитронный модуль разрушен"
	var/obj/item/organ/internal/cell/cell = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(!istype(cell))
		return "Микробатарея отсутствует"
	if(cell.damage >= cell.max_damage * PROSTHETIC_FAILURE)
		return "Обрыв цепи питания микробатареи"
	if(nutrition <= 0)
		return "Батарея разряжена"
	if(!COOLDOWN_FINISHED(cell, power_reboot))
		return "Перезапуск контроллера питания"

/// Only fresh damage reaching past the local casing can hit the hardware mounted here.
/obj/item/organ/external/proc/damage_ipc_modules(impact, old_damage)
	var/transmitted = max(0, impact - max(0, max_damage * 0.5 - old_damage))
	if(!transmitted)
		return
	for(var/obj/item/organ/internal/module as anything in internal_organs)
		switch(module.slot)
			if(INTERNAL_ORGAN_BRAIN)
				owner.adjustBrainLoss(transmitted * 0.65, updating_health = FALSE, forced = TRUE)
			if(INTERNAL_ORGAN_HEART)
				module.internal_receive_damage(transmitted * 0.4, silent = TRUE)
			if(INTERNAL_ORGAN_L_ARM_DEVICE, INTERNAL_ORGAN_R_ARM_DEVICE)
				if(istype(module, /obj/item/organ/internal/cyberimp/arm/power_cord))
					module.internal_receive_damage(transmitted * 0.5, silent = TRUE)
			if(INTERNAL_ORGAN_EYES, INTERNAL_ORGAN_EARS, INTERNAL_ORGAN_DRIVE_CONTROLLER)
				module.internal_receive_damage(transmitted * 0.5, silent = TRUE)

/datum/species/machine/handle_life(mob/living/carbon/human/human)
	if(!human.uses_machine_trauma())
		return ..()
	human.updatehealth("IPC diagnostics")
	if(human.stat == DEAD || HAS_TRAIT(human, TRAIT_STASIS))
		return
	for(var/obj/item/organ/external/part as anything in human.bodyparts)
		if(part.is_robotic())
			part.update_wound_disability()
	if(human.last_weightbearing_step >= 0)
		human.update_field_gait()
	var/obj/item/organ/internal/optic = human.get_organ_slot(INTERNAL_ORGAN_EYES)
	var/obj/item/organ/internal/audio = human.get_organ_slot(INTERNAL_ORGAN_EARS)
	if(!optic || optic.is_traumatized())
		human.EyeBlind(3 SECONDS)
	else if(optic.is_bruised())
		human.EyeBlurry(3 SECONDS)
	if(!audio || audio.is_traumatized() || (audio.is_bruised() && !(human.life_tick % 3)))
		human.Deaf(3 SECONDS)
	var/obj/item/organ/internal/brain/core = human.get_organ_slot(INTERNAL_ORGAN_BRAIN)
	if(human.stat == CONSCIOUS && core && core.damage >= core.max_damage * 0.5 && !(human.life_tick % 6))
		to_chat(human, span_warning("Сбой обработки команд. Позитронный модуль повторно синхронизирует приводы."))
		human.Stun(2 SECONDS)

/obj/item/organ/external/proc/ipc_doll_level()
	if(wound_prevents_use())
		return 5
	var/wear = (brute_dam + burn_dam) / max_damage
	if(limb_zone == BODY_ZONE_CHEST && owner?.ipc_shutdown_reason())
		return 5
	if(limb_zone == BODY_ZONE_PRECISE_GROIN && !owner?.get_organ_slot(INTERNAL_ORGAN_DRIVE_CONTROLLER))
		return 5
	if(limb_zone == BODY_ZONE_HEAD && (!owner?.get_organ_slot(INTERNAL_ORGAN_EYES) || !owner.get_organ_slot(INTERNAL_ORGAN_EARS)))
		return 5
	for(var/obj/item/organ/internal/module as anything in internal_organs)
		if(module.is_robotic() && module.max_damage)
			if(module.crit_fail)
				return 5
			wear = max(wear, module.damage / module.max_damage)
	return clamp(CEILING(wear * 4, 1), 0, 4)

/mob/living/carbon/human/proc/ipc_power_readout()
	var/reason = ipc_shutdown_reason()
	var/power = reason ? "Шасси отключено. [reason]" : "Шасси под питанием"
	if(!istype(get_organ_slot(INTERNAL_ORGAN_HEART), /obj/item/organ/internal/cell))
		return power
	return "[power] · Заряд батареи — [clamp(round(nutrition * 100 / (NUTRITION_LEVEL_FULL - 1)), 0, 100)]%"

/mob/living/carbon/human/proc/add_missing_ipc_modules(list/chart)
	for(var/slot in dna.species.has_organ)
		if(get_organ_slot(slot))
			continue
		var/obj/item/organ/internal/module = dna.species.has_organ[slot]
		var/zone = initial(module.parent_organ_zone)
		if(!bodyparts_by_name[zone])
			continue
		var/description
		switch(slot)
			if(INTERNAL_ORGAN_BRAIN)
				description = "Нет позитронного модуля"
			if(INTERNAL_ORGAN_HEART)
				description = "Нет микробатареи · Питание отключено"
			if(INTERNAL_ORGAN_DRIVE_CONTROLLER)
				description = "Нет контроллера приводов · Аварийный режим движений"
			if(INTERNAL_ORGAN_EYES)
				description = "Нет оптического датчика · Нет изображения"
			if(INTERNAL_ORGAN_EARS)
				description = "Нет микрофонов · Нет звука"
			if(INTERNAL_ORGAN_R_ARM_DEVICE)
				description = "Нет зарядного разъёма · Используйте зарядную станцию"
		trauma_mark(chart, zone, "implant", description)

/mob/living/carbon/human/proc/ipc_diagnostics()
	var/list/lines = list(ipc_power_readout())
	var/obj/item/organ/internal/cyberimp/chest/exoframe/frame = get_organ_slot(INTERNAL_ORGAN_CHEST_EXOFRAME)
	lines += istype(frame) ? "[DECLENT_RU_CAP(frame, NOMINATIVE)]. [frame.plating_readout()]" : "Каркас экзоскелета отсутствует."
	for(var/zone in dna.species.has_limbs)
		var/obj/item/organ/external/part = bodyparts_by_name[zone]
		if(!part)
			lines += "[trauma_zone_label(zone)] — отсутствует."
		else if(part.get_damage() || part.wound_prevents_use())
			var/finding = part.is_field_prosthesis() ? part.prosthesis_finding() : part.plating_description()
			lines += "[capitalize(part.declent_ru_base(NOMINATIVE))] — [finding || "отказ привода выше по цепи"]."
	append_robotic_module_report(lines)
	var/list/missing = list()
	add_missing_ipc_modules(missing)
	for(var/zone in missing)
		lines += "[trauma_zone_label(zone)] — [replacetext(missing[zone]["implant"], "\n", " · ")]."
	return lines

/mob/living/carbon/human/proc/append_robotic_module_report(list/lines)
	var/has_modules = FALSE
	for(var/obj/item/organ/internal/module as anything in internal_organs)
		if(!module.is_robotic())
			continue
		if(!has_modules)
			lines += "<b>Внутренние компоненты</b>"
			has_modules = TRUE
		var/description = html_encode(module.module_description())
		if(module.damage || module.is_dead() || module.crit_fail)
			description = span_warning(description)
		lines += "[trauma_zone_label(module.parent_organ_zone)] — [description]."

/obj/item/organ/internal/proc/module_description()
	var/label = capitalize(declent_ru(NOMINATIVE))
	if(!damage && !is_dead())
		return "[label] · [crit_fail ? "Устройство недоступно" : "Исправно"] · 0 из [max_damage]"
	var/state = "[label] · Повреждение [round(damage, 0.1)] из [max_damage] ([round(100 * damage / max(1, max_damage), 0.1)]%)"
	if(is_dead())
		return "[state] · Устройство разрушено, восстановление невозможно"
	if(crit_fail)
		if(istype(src, /obj/item/organ/internal/cyberimp/arm/power_cord))
			return "[state] · Зарядка через разъём невозможна"
		return "[state] · Отказ устройства"
	if(istype(src, /obj/item/organ/internal/brain/mmi_holder) && damage >= max_damage * 0.5)
		return "[state] · Сбои обработки команд"
	if(istype(src, /obj/item/organ/internal/cell))
		if(damage >= max_damage * PROSTHETIC_FAILURE)
			return "[state] · Обрыв цепи питания"
		if(damage >= max_damage * PROSTHETIC_DRIVE_WEAR)
			return "[state] · Повышенный расход заряда"
	if(istype(src, /obj/item/organ/internal/drive_controller) && is_bruised())
		return "[state] · [is_traumatized() ? "Аварийный режим движений" : "Рассинхронизация приводов"]"
	if(istype(src, /obj/item/organ/internal/eyes/optical_sensor) && is_bruised())
		return "[state] · [is_traumatized() ? "Нет изображения" : "Помехи изображения"]"
	if(istype(src, /obj/item/organ/internal/ears/microphone) && is_bruised())
		return "[state] · [is_traumatized() ? "Нет звука" : "Перебои звука"]"
	return state
