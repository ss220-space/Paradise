/datum/action/cooldown/spell/flayer/surveillance_monitor
	name = "Жучок-камера"
	desc = "Позволяет нам взламывать камеры. Щелкните правой кнопкой мыши на способности, чтобы получить доступ ко всем взломанным камерам."
	power_type = FLAYER_PURCHASABLE_POWER
	category = FLAYER_CATEGORY_INTRUDER
	cooldown_time = 1 SECONDS
	button_icon = 'icons/obj/device.dmi'
	button_icon_state = "camera_bug"
	base_cost = 50
	static_upgrade_increase = 15
	max_level = 4
	upgrade_info = "Улучшение увеличивает количество камер, которые вы можете взломать, на 6."
	/// An internal camera bug
	var/obj/item/camera_bug/internal_camera
	/// How many computers can we have hacked at most?
	var/maximum_hacked_computers = 6
	/// List of references to the bugs inside the computers that we hacked
	var/list/active_bugs = list()
	click_to_activate = TRUE
	unset_after_click = TRUE

/datum/action/cooldown/spell/flayer/surveillance_monitor/Destroy(force, ...)
	. = ..()
	QDEL_LIST_CONTENTS(active_bugs)
	if(!QDELETED(internal_camera))
		QDEL_NULL(internal_camera)

/datum/action/cooldown/spell/flayer/surveillance_monitor/is_valid_target(atom/cast_on)
	return istype(cast_on, /obj/machinery/computer)

/datum/action/cooldown/spell/flayer/surveillance_monitor/Trigger(mob/clicker, trigger_flags, atom/target)
	if(trigger_flags & TRIGGER_SECONDARY_ACTION)
		if(!internal_camera)
			internal_camera = new /obj/item/camera_bug(clicker)
			internal_camera.integrated_console.network = list("camera_bug[internal_camera.UID()]")
		internal_camera.ui_interact(clicker)
		return CLICK_ACTION_SUCCESS
	return ..()

/datum/action/cooldown/spell/flayer/surveillance_monitor/cast(atom/cast_on)
	var/mob/living/user = owner
	if(!internal_camera)
		internal_camera = new /obj/item/camera_bug(owner)

	if(length(active_bugs) >= maximum_hacked_computers)
		var/to_destroy = tgui_input_list(user, "Выберите активную камеру, которую нужно уничтожить.", "Достигнут максимальный лимит камер.", active_bugs)
		if(to_destroy)
			active_bugs -= to_destroy
			QDEL_NULL(to_destroy)
		return TRUE

	var/obj/machinery/computer/target = cast_on
	if(!target)
		return FALSE
	var/obj/item/wall_bug/computer_bug/nanobot = new /obj/item/wall_bug/computer_bug(target)
	nanobot.name += " - [get_area_name(target)]"
	nanobot.link_to_camera(internal_camera)
	active_bugs += nanobot
	cling.send_swarm_message("Блок наблюдения [internal_camera.connections] развёрнут.")
	return TRUE

/datum/action/cooldown/spell/flayer/surveillance_monitor/on_apply()
	..()
	maximum_hacked_computers += 6
