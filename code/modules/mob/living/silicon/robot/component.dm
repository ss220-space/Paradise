// TODO: remove the robot.mmi and robot.cell variables and completely rely on the robot component system

/datum/robot_component
	var/name = "Component"
	var/installed = FALSE
	var/powered = 1
	var/toggled = 1
	var/brute_damage = 0
	var/electronics_damage = 0
	var/max_damage = 30
	var/component_disabled = 0
	var/mob/living/silicon/robot/owner
	var/external_type = null // The actual device object that has to be installed for this.
	var/obj/item/wrapped = null // The wrapped device(e.g. radio), only set if external_type isn't null

/datum/robot_component/New(mob/living/silicon/robot/R)
	owner = R

// Should only ever be destroyed when a borg gets destroyed
/datum/robot_component/Destroy(force)
	owner = null
	QDEL_NULL(wrapped)
	return ..()

/datum/robot_component/proc/install(obj/item/installed_item, update_health = TRUE)
	wrapped = installed_item
	installed = TRUE
	go_online()
	if(update_health)
		owner.updatehealth("component '[src]' installed")

/datum/robot_component/proc/uninstall()
	wrapped = null
	installed = FALSE
	go_offline()
	owner.updatehealth("component '[src]' removed")

/datum/robot_component/proc/destroy()
	if(wrapped)
		qdel(wrapped)
	uninstall()
	wrapped = new/obj/item/broken_device

/datum/robot_component/proc/take_damage(brute, electronics, sharp, updating_health = TRUE)
	if(!installed)
		return STATUS_UPDATE_NONE

	var/old_brute = brute_damage
	var/old_electronics = electronics_damage

	if((brute_damage + electronics_damage + brute + electronics) < max_damage)
		brute_damage = round(brute_damage + brute, DAMAGE_PRECISION)
		electronics_damage = round(electronics_damage + electronics, DAMAGE_PRECISION)
	else
		var/remaining_health = max_damage - (brute_damage + electronics_damage)
		if(brute > 0)
			brute_damage = round(min(brute_damage + brute, brute_damage + remaining_health), DAMAGE_PRECISION)
			remaining_health = max(0, remaining_health - brute)
		if(electronics > 0 && remaining_health)
			electronics_damage = round(min(electronics_damage + electronics, electronics_damage + remaining_health), DAMAGE_PRECISION)
		// we will not spread leftover damage for borgs, i'm sorry

	if(old_brute != brute_damage || old_electronics != electronics_damage)
		. = STATUS_UPDATE_HEALTH
		if(owner && updating_health)
			owner.updatehealth("component '[src]' take damage")

	if(brute_damage + electronics_damage >= max_damage)
		destroy()

	SStgui.update_uis(owner.self_diagnosis)

/datum/robot_component/proc/heal_damage(brute, electronics, updating_health = TRUE)
	if(!installed)
		// If it's not installed, can't repair it.
		return STATUS_UPDATE_NONE

	var/old_brute = brute_damage
	var/old_electronics = electronics_damage

	brute_damage = round(max(brute_damage - brute, 0), DAMAGE_PRECISION)
	electronics_damage  = round(max(electronics_damage - electronics, 0), DAMAGE_PRECISION)

	if(old_brute != brute_damage || old_electronics != electronics_damage)
		. = STATUS_UPDATE_HEALTH
		if(owner && updating_health)
			owner.updatehealth("component '[src]' heal damage")

	SStgui.update_uis(owner.self_diagnosis)

/datum/robot_component/proc/is_powered()
	return installed && (brute_damage + electronics_damage < max_damage) && (powered)

/datum/robot_component/proc/is_destroyed()
	return istype(wrapped, /obj/item/broken_device)

/datum/robot_component/proc/is_missing()
	return isnull(wrapped)

/datum/robot_component/proc/consume_power()
	if(toggled == 0)
		powered = 0
		return
	powered = 1

	SStgui.update_uis(owner.self_diagnosis)

/datum/robot_component/proc/disable()
	if(!component_disabled)
		go_offline()
	component_disabled++

/datum/robot_component/proc/enable()
	component_disabled--
	if(!component_disabled)
		go_online()

/datum/robot_component/proc/toggle()
	toggled = !toggled
	if(toggled)
		go_online()
	else
		go_offline()

	SStgui.update_uis(owner.self_diagnosis)

/datum/robot_component/proc/go_online()
	return

/datum/robot_component/proc/go_offline()
	return

/datum/robot_component/armour
	name = "armour plating"
	external_type = /obj/item/robot_parts/robot_component/armour
	max_damage = 100

/datum/robot_component/actuator
	name = "actuator"
	external_type = /obj/item/robot_parts/robot_component/actuator
	max_damage = 50

/datum/robot_component/actuator/go_online()
	. = ..()
	owner.update_incapacitated()

/datum/robot_component/actuator/go_offline()
	. = ..()
	owner.update_incapacitated()

/datum/robot_component/cell
	name = "power cell"
	max_damage = 50

/datum/robot_component/cell/install(obj/item/stock_parts/cell/C)
	external_type = C.type // Update the cell component's `external_type` to the path of new cell
	owner.cell = C
	..()

/datum/robot_component/cell/uninstall()
	..()
	owner.cell = null

/datum/robot_component/cell/is_powered()
	return ..() && owner.cell

/datum/robot_component/cell/Destroy(force)
	owner.cell = null
	return ..()

/datum/robot_component/cell/destroy()
	..()
	owner.cell = null

/datum/robot_component/radio
	name = "radio"
	external_type = /obj/item/robot_parts/robot_component/radio
	max_damage = 40

/datum/robot_component/binary_communication
	name = "binary communication device"
	external_type = /obj/item/robot_parts/robot_component/binary_communication_device

/datum/robot_component/camera
	name = "camera"
	external_type = /obj/item/robot_parts/robot_component/camera
	max_damage = 40

/datum/robot_component/camera/go_online()
	owner.update_blind_effects()
	owner.update_sight()

/datum/robot_component/camera/go_offline()
	owner.update_blind_effects()
	owner.update_sight()

/datum/robot_component/diagnosis_unit
	name = "self-diagnosis unit"
	external_type = /obj/item/robot_parts/robot_component/diagnosis_unit

/mob/living/silicon/robot/proc/initialize_components()
	// This only initializes the components, it doesn't set them to installed.

	components["actuator"] = new/datum/robot_component/actuator(src)
	components["radio"] = new/datum/robot_component/radio(src)
	components["power cell"] = new/datum/robot_component/cell(src)
	components["diagnosis unit"] = new/datum/robot_component/diagnosis_unit(src)
	components["camera"] = new/datum/robot_component/camera(src)
	components["comms"] = new/datum/robot_component/binary_communication(src)
	components["armour"] = new/datum/robot_component/armour(src)

/mob/living/silicon/robot/proc/is_component_functioning(module_name)
	var/datum/robot_component/C = components[module_name]
	return C && C.installed && C.toggled && C.is_powered() && !C.component_disabled

/mob/living/silicon/robot/proc/disable_component(module_name, duration)
	var/datum/robot_component/D = get_component(module_name)
	D.disable()
	addtimer(CALLBACK(D, TYPE_PROC_REF(/datum/robot_component, enable)), duration)

// Returns component by it's string name
/mob/living/silicon/robot/proc/get_component(component_name)
	var/datum/robot_component/C = components[component_name]
	return C

/obj/item/broken_device
	name = "broken component"
	icon = 'icons/obj/robot_component.dmi'
	icon_state = "broken"

/obj/item/robot_parts/robot_component
	icon = 'icons/obj/robot_component.dmi'
	icon_state = "working"
	var/brute = 0
	var/burn = 0

/obj/item/robot_parts/robot_component/binary_communication_device
	name = "binary communication device"
	gender = NEUTER
	icon_state = "binary_translator"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/robot_component/binary_communication_device/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/robot_component/binary_communication_device::name)
		return ..()
	return alist(
		NOMINATIVE = "устройство двоичной связи робота",
		GENITIVE = "устройства двоичной связи робота",
		DATIVE = "устройству двоичной связи робота",
		ACCUSATIVE = "устройство двоичной связи робота",
		INSTRUMENTAL = "устройством двоичной связи робота",
		PREPOSITIONAL = "устройстве двоичной связи робота",
	)

/obj/item/robot_parts/robot_component/actuator
	name = "actuator"
	gender = MALE
	icon_state = "actuator"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/robot_component/actuator/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/robot_component/actuator::name)
		return ..()
	return alist(
		NOMINATIVE = "привод робота",
		GENITIVE = "привода робота",
		DATIVE = "приводу робота",
		ACCUSATIVE = "привод робота",
		INSTRUMENTAL = "приводом робота",
		PREPOSITIONAL = "приводе робота",
	)

/obj/item/robot_parts/robot_component/armour
	name = "armour plating"
	gender = FEMALE
	icon_state = "armor_plating"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/robot_component/armour/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/robot_component/armour::name)
		return ..()
	return alist(
		NOMINATIVE = "бронепластина робота",
		GENITIVE = "бронепластины робота",
		DATIVE = "бронепластине робота",
		ACCUSATIVE = "бронепластину робота",
		INSTRUMENTAL = "бронепластиной робота",
		PREPOSITIONAL = "бронепластине робота",
	)

/obj/item/robot_parts/robot_component/camera
	name = "camera"
	gender = FEMALE
	icon_state = "camera"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/robot_component/camera/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/robot_component/camera::name)
		return ..()
	return alist(
		NOMINATIVE = "камера робота",
		GENITIVE = "камеры робота",
		DATIVE = "камере робота",
		ACCUSATIVE = "камеру робота",
		INSTRUMENTAL = "камерой робота",
		PREPOSITIONAL = "камере робота",
	)

/obj/item/robot_parts/robot_component/diagnosis_unit
	name = "diagnosis unit"
	gender = MALE
	icon_state = "diagnosis_unit"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/robot_component/diagnosis_unit/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/robot_component/diagnosis_unit::name)
		return ..()
	return alist(
		NOMINATIVE = "диагностический блок робота",
		GENITIVE = "диагностического блока робота",
		DATIVE = "диагностическому блоку робота",
		ACCUSATIVE = "диагностический блок робота",
		INSTRUMENTAL = "диагностическим блоком робота",
		PREPOSITIONAL = "диагностическом блоке робота",
	)

/obj/item/robot_parts/robot_component/radio
	name = "radio"
	gender = NEUTER
	icon_state = "radio"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/robot_component/radio/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/robot_component/radio::name)
		return ..()
	return alist(
		NOMINATIVE = "радио робота",
		GENITIVE = "радио робота",
		DATIVE = "радио робота",
		ACCUSATIVE = "радио робота",
		INSTRUMENTAL = "радио робота",
		PREPOSITIONAL = "радио робота",
	)

////////////////////////////////////////
// MARK:	Cyborg analyzer
////////////////////////////////////////
/obj/item/robotanalyzer
	name = "cyborg analyzer"
	gender = MALE
	icon = 'icons/obj/device.dmi'
	icon_state = "robotanalyzer"
	item_state = "analyzer"
	desc = "Ручной сканер для диагностики повреждений механических компонентов."
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BELT
	throwforce = 3
	w_class = WEIGHT_CLASS_SMALL
	throw_speed = 5
	throw_range = 10
	origin_tech = "magnets=1;biotech=1"
	var/mode = 1

/// Returns the six default Russian case forms.
/obj/item/robotanalyzer/get_ru_names()
	return alist(
		NOMINATIVE = "анализатор киборгов",
		GENITIVE = "анализатора киборгов",
		DATIVE = "анализатору киборгов",
		ACCUSATIVE = "анализатор киборгов",
		INSTRUMENTAL = "анализатором киборгов",
		PREPOSITIONAL = "анализаторе киборгов",
	)

/obj/item/robotanalyzer/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED_SUCCESS
	if(HAS_TRAIT(user, TRAIT_CLUMSY) && prob(50) || !user.check_brain_for_complex_interactions())
		user.visible_message(
			span_warning("[user] has analyzed the floor's vitals!"),
			span_notice("You try to analyze the floor's vitals!"),
		)
		to_chat(user, span_notice("Analyzing Results for The floor:\n\t Overall Status: Healthy"))
		to_chat(user, span_notice("\t Damage Specifics: [0]-[0]-[0]-[0]"))
		to_chat(user, span_notice("Key: Suffocation/Toxin/Burns/Brute"))
		to_chat(user, span_notice("Body Temperature: ???"))
		return .

	user.visible_message(
		span_warning("[user] has analyzed [target]'s components."),
		span_notice("You have analyzed [target]'s components."),
	)
	robot_healthscan(user, target)
	add_fingerprint(user)

/proc/robot_healthscan(mob/user, mob/living/M)
	var/scan_type
	var/list/msgs = list()
	if(isrobot(M))
		scan_type = "robot"
	else if(ishuman(M))
		scan_type = "prosthetics"
	else
		to_chat(user, span_warning("You can't analyze non-robotic things!"))
		return

	switch(scan_type)
		if("robot")
			var/BU = M.getFireLoss() > 50	?	"<b>[M.getFireLoss()]</b>"		: M.getFireLoss()
			var/BR = M.getBruteLoss() > 50	?	"<b>[M.getBruteLoss()]</b>"	: M.getBruteLoss()
			msgs += (span_notice("Analyzing Results for [M]:\n\t Overall Status: [M.stat > 1 ? "fully disabled" : "[M.health]% functional"]"))
			msgs += ("\t Key: <font color='#FFA500'>Electronics</font>/<font color='red'>Brute</font>")
			msgs += ("\t Damage Specifics: <font color='#FFA500'>[BU]</font> - <font color='red'>[BR]</font>")
			if(M.timeofdeath && M.stat == DEAD)
				msgs += (span_notice("Time of Disable: [station_time_timestamp("hh:mm:ss", M.timeofdeath)]"))
			var/mob/living/silicon/robot/H = M
			var/list/damaged = H.get_damaged_components(TRUE, TRUE, TRUE) // Get all except the missing ones
			var/list/missing = H.get_missing_components()
			msgs += (span_notice("Localized Damage:"))
			if(!LAZYLEN(damaged) && !LAZYLEN(missing))
				msgs += (span_notice("\t Components are OK."))
			else
				if(LAZYLEN(damaged))
					for(var/datum/robot_component/org in damaged)
						msgs += text("<span class='notice'>\t []: [][] - [] - [] - []</span>",	\
						capitalize(org.name),					\
						(org.is_destroyed())	?	"<font color='red'><b>DESTROYED</b></font> "							:"",\
						(org.electronics_damage > 0)	?	"<font color='#FFA500'>[org.electronics_damage]</font>"	:0,	\
						(org.brute_damage > 0)	?	"<font color='red'>[org.brute_damage]</font>"							:0,		\
						(org.toggled)	?	"Toggled ON"	:	"<font color='red'>Toggled OFF</font>",\
						(org.powered)	?	"Power ON"		:	"<font color='red'>Power OFF</font>")
				if(LAZYLEN(missing))
					for(var/datum/robot_component/org in missing)
						msgs += span_warning("\t [capitalize(org.name)]: MISSING")

			if(H.emagged && prob(5))
				msgs += (span_warning("\t ERROR: INTERNAL SYSTEMS COMPROMISED"))

		if("prosthetics")
			var/mob/living/carbon/human/H = M
			msgs += (span_notice("Analyzing Results for \the [H]:"))
			msgs += ("Key: <font color='#FFA500'>Electronics</font>/<font color='red'>Brute</font>")

			msgs += (span_notice("External prosthetics:"))
			var/organ_found = FALSE
			for(var/obj/item/organ/external/bodypart as anything in H.bodyparts)
				if(!bodypart.is_robotic())
					continue
				organ_found = TRUE
				msgs += ("[bodypart.name]: <font color='red'>[bodypart.brute_dam]</font> <font color='#FFA500'>[bodypart.burn_dam]</font>")
			if(!organ_found)
				msgs += (span_warning("No prosthetics located."))
			msgs += ("<hr>")
			msgs += (span_notice("Internal prosthetics:"))
			organ_found = FALSE
			for(var/obj/item/organ/internal/organ as anything in H.internal_organs)
				if(!organ.is_robotic())
					continue
				organ_found = TRUE
				msgs += ("[capitalize(organ.name)]: <font color='red'>[organ.damage]</font>")
			if(!organ_found)
				msgs += (span_warning("No prosthetics located."))

	to_chat(user, custom_boxed_message("blue_box", msgs.Join("<br>")))
