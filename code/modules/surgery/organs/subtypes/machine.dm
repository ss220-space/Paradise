// IPC limbs.
/obj/item/organ/external/head/ipc
	species_type = /datum/species/machine
	can_intake_reagents = 0
	max_damage = 50 //made same as arm, since it is not vital
	min_broken_damage = 30
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/external/head/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/obj/item/organ/external/chest/ipc
	species_type = /datum/species/machine
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/external/chest/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/obj/item/organ/external/groin/ipc
	species_type = /datum/species/machine
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/external/groin/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/obj/item/organ/external/arm/ipc
	species_type = /datum/species/machine
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/external/arm/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/obj/item/organ/external/arm/right/ipc
	species_type = /datum/species/machine
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE

/obj/item/organ/external/arm/right/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/obj/item/organ/external/leg/ipc
	species_type = /datum/species/machine
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/external/leg/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/obj/item/organ/external/leg/right/ipc
	species_type = /datum/species/machine
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE

/obj/item/organ/external/leg/right/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/obj/item/organ/external/foot/ipc
	species_type = /datum/species/machine
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/external/foot/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/obj/item/organ/external/foot/right/ipc
	species_type = /datum/species/machine
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE

/obj/item/organ/external/foot/right/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/obj/item/organ/external/hand/ipc
	species_type = /datum/species/machine
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/external/hand/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/obj/item/organ/external/hand/right/ipc
	species_type = /datum/species/machine
	encased = null
	status = ORGAN_ROBOT
	emp_resistant = TRUE

/obj/item/organ/external/hand/right/ipc/Initialize(mapload, special = ORGAN_MANIPULATION_NOEFFECT)
	. = ..()

	robotize(company = "Morpheus Cyberkinetics")

/// Loss of the shared controller leaves local drives in a slow fallback mode.
/obj/item/organ/internal/drive_controller
	name = "drive controller"
	desc = "Синхронизирует работу приводов рук и ног КПБ. При потере связи конечности переходят на локальное управление."
	species_type = /datum/species/machine
	species_restrictions = list(SPECIES_MACHINEPERSON)
	slot = INTERNAL_ORGAN_DRIVE_CONTROLLER
	parent_organ_zone = BODY_ZONE_PRECISE_GROIN
	status = ORGAN_ROBOT
	icon = 'icons/obj/robot_component.dmi'
	icon_state = "actuator"
	min_bruised_damage = 15
	min_broken_damage = 40
	max_damage = 60

/obj/item/organ/internal/drive_controller/get_ru_names()
	return alist(
		NOMINATIVE = "контроллер приводов",
		GENITIVE = "контроллера приводов",
		DATIVE = "контроллеру приводов",
		ACCUSATIVE = "контроллер приводов",
		INSTRUMENTAL = "контроллером приводов",
		PREPOSITIONAL = "контроллере приводов"
	)

/mob/living/carbon/human/proc/ipc_drive_penalty()
	var/obj/item/organ/internal/controller = get_organ_slot(INTERNAL_ORGAN_DRIVE_CONTROLLER)
	if(!controller || controller.is_traumatized())
		return 0.8
	return controller.is_bruised() ? 0.3 : 0

/obj/item/organ/internal/cell
	COOLDOWN_DECLARE(power_reboot)
	species_type = /datum/species/machine
	name = "microbattery"
	desc = "Маленькая, но мощная батарея, используемая для питания роботизированных систем. Такие устанавливаются в КПБ."
	gender = FEMALE
	icon = 'icons/obj/engines_and_power/power.dmi'
	icon_state = "scell"
	slot = INTERNAL_ORGAN_HEART
	vital = TRUE
	status = ORGAN_ROBOT
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/internal/cell/proc/power_drain_multiplier()
	if(damage >= max_damage * PROSTHETIC_FAILURE)
		return 0
	return damage >= max_damage * PROSTHETIC_DRIVE_WEAR ? 1.5 : 1

/obj/item/organ/internal/cell/emp_act(severity)
	. = ..()
	if(!(. & EMP_PROTECT_SELF) && (severity == EMP_HEAVY || severity == EMP_LIGHT) && owner?.uses_machine_trauma())
		COOLDOWN_START(src, power_reboot, max(COOLDOWN_TIMELEFT(src, power_reboot), severity == EMP_HEAVY ? 6 SECONDS : 3 SECONDS))
		owner.updatehealth("IPC power reboot")

/obj/item/organ/internal/cell/internal_receive_damage(amount = 0, silent = FALSE)
	. = ..()
	if(owner?.uses_machine_trauma())
		owner.updatehealth("IPC power damage")

/obj/item/organ/internal/cell/surgeryize()
	. = ..()
	if(owner?.uses_machine_trauma())
		owner.updatehealth("IPC connector repaired")

/obj/item/organ/internal/cell/heal_internal_damage(amount, robo_repair = FALSE)
	. = ..()
	if(owner?.uses_machine_trauma() && robo_repair)
		owner.updatehealth("IPC power repair")

/obj/item/organ/internal/cell/get_ru_names()
	return alist(
		NOMINATIVE = "микробатарея",
		GENITIVE = "микробатареи",
		DATIVE = "микробатарее",
		ACCUSATIVE = "микробатарею",
		INSTRUMENTAL = "микробатареей",
		PREPOSITIONAL = "микробатарее",
	)

/obj/item/organ/internal/eyes/optical_sensor
	species_type = /datum/species/machine
	name = "optical sensor"
	desc = "Сенсор, оснащённый светочувствительной матрицей, выполняет зрительную функцию. Такие устанавливаются в КПБ."
	gender = MALE
	icon = 'icons/obj/robot_component.dmi'
	icon_state = "camera"
	status = ORGAN_ROBOT
//	dead_icon = "camera_broken"
	weld_proof = 1
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/internal/eyes/optical_sensor/emp_act(severity)
	. = ..()
	if(!(. & EMP_PROTECT_SELF) && (severity == EMP_HEAVY || severity == EMP_LIGHT) && owner?.uses_machine_trauma())
		owner.EyeBlind(severity == EMP_HEAVY ? 6 SECONDS : 3 SECONDS)

/obj/item/organ/internal/eyes/optical_sensor/get_ru_names()
	return alist(
		NOMINATIVE = "оптический сенсор",
		GENITIVE = "оптического сенсора",
		DATIVE = "оптическому сенсору",
		ACCUSATIVE = "оптический сенсор",
		INSTRUMENTAL = "оптическим сенсором",
		PREPOSITIONAL = "оптическом сенсоре",
	)

/obj/item/organ/internal/eyes/optical_sensor/remove(mob/living/user, special = ORGAN_MANIPULATION_DEFAULT)
	if(!special)
		to_chat(owner, span_userdanger("Ошибка #404: ОПТИЧЕСКИЙ СЕНСОР — не обнаружено."))

	. = ..()

/obj/item/organ/internal/brain/mmi_holder/posibrain
	species_type = /datum/species/machine
	name = "positronic brain"
	desc = "Компьютер, обладающий огромной вычислительной мощностью, содержит внутри себя синтетический разум. Именно здесь и находится сознание КПБ."
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/internal/brain/mmi_holder/posibrain/get_ru_names()
	return alist(
		NOMINATIVE = "позитронный мозг",
		GENITIVE = "позитронного мозга",
		DATIVE = "позитронному мозгу",
		ACCUSATIVE = "позитронный мозг",
		INSTRUMENTAL = "позитронным мозгом",
		PREPOSITIONAL = "позитронном мозге",
	)

/obj/item/organ/internal/brain/mmi_holder/posibrain/Initialize(mapload)
	. = ..()
	stored_mmi = new /obj/item/mmi/robotic_brain/positronic(src)
	if(!owner)
		stored_mmi.forceMove(get_turf(src))
		return INITIALIZE_HINT_QDEL

/obj/item/organ/internal/brain/mmi_holder/posibrain/remove(mob/living/user, special = ORGAN_MANIPULATION_DEFAULT)
	if(stored_mmi && dna)
		stored_mmi.name = "[initial(name)] ([dna.real_name])"
		if(stored_mmi.ru_names)
			for(var/i = 1; i <=6; i++)
				stored_mmi.ru_names[i] = initial(ru_names[i]) + " [dna.real_name]"
		stored_mmi.brainmob.real_name = dna.real_name
		stored_mmi.brainmob.name = stored_mmi.brainmob.real_name
		stored_mmi.icon_state = "posibrain-occupied"
		if(!stored_mmi.brainmob.dna)
			stored_mmi.brainmob.dna = dna.Clone()
	. = ..()

/obj/item/organ/internal/ears/microphone
	species_type = /datum/species/machine
	name = "microphone"
	desc = "Пара микрофонов. Используются для получения аудиальной информации об окружающей среде. Такие устанавливаются в КПБ."
	icon = 'icons/obj/device.dmi'
	icon_state = "taperecorder_idle"
	status = ORGAN_ROBOT
	dead_icon = "taperecorder_empty"
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/internal/ears/microphone/emp_act(severity)
	. = ..()
	if(!(. & EMP_PROTECT_SELF) && (severity == EMP_HEAVY || severity == EMP_LIGHT) && owner?.uses_machine_trauma())
		owner.Deaf(severity == EMP_HEAVY ? 6 SECONDS : 3 SECONDS)

/obj/item/organ/internal/ears/microphone/get_ru_names()
	return alist(
		NOMINATIVE = "парные микрофоны",
		GENITIVE = "парных микрофонов",
		DATIVE = "парным микрофонам",
		ACCUSATIVE = "парные микрофоны",
		INSTRUMENTAL = "парными микрофонами",
		PREPOSITIONAL = "парных микрофонах",
	)

/obj/item/organ/internal/ears/microphone/remove(mob/living/user, special = ORGAN_MANIPULATION_DEFAULT)
	if(!special)
		to_chat(owner, span_userdanger("Ошибка #406: МИКРОФОН — не обнаружено."))
	. = ..()
