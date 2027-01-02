////////////////////////////////
// Multitool menu UI
////////////////////////////////
/datum/multitool_menu_host
	/// The multitool
	var/obj/item/multitool/multitool
	/// multitool_menu of an attached object
	var/datum/multitool_menu/attached_menu

/datum/multitool_menu_host/New(obj/item/multitool/multitool)
	..()
	if(!istype(multitool))
		CRASH("My multitool is null/the wrong type!")
	src.multitool = multitool

/datum/multitool_menu_host/Destroy()
	disconnect()
	multitool = null
	return ..()

/datum/multitool_menu_host/proc/disconnect()
	if(attached_menu)
		attached_menu.multitool = null
	attached_menu = null

/datum/multitool_menu_host/proc/get_menu_id(mob/user)
	/*!
	Which menu should be opened for the currently attached object
	*/
	if(!attached_menu)
		// No thing to configure
		return "default_no_machine"
	if(get_dist(user, attached_menu.holder) > 1)
		// User is too far away from the thing
		disconnect()
		return "default_no_machine"
	if(attached_menu.inoperable())
		disconnect()
		return "default_no_machine"
	if(multitool.allowed(user))
		return attached_menu.menu_id
	else
		return "access_denied"

/datum/multitool_menu_host/proc/interact(mob/user, datum/multitool_menu/attached_menu)
	src.attached_menu = attached_menu
	ui_interact(user)

/datum/multitool_menu_host/proc/notify_if_no_access(mob/user)
	if(!multitool.allowed(user))
		user.balloon_alert(user, "доступ запрещён")
		return TRUE
	return FALSE

/datum/multitool_menu_host/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Multitool", multitool.name)
		ui.set_autoupdate(TRUE)
		ui.open()

/datum/multitool_menu_host/ui_act(action, list/params)
	if(..())
		return
	if(notify_if_no_access(usr))
		return
	. = TRUE
	switch(action)
		if("buffer_add")
			if(attached_menu && attached_menu.holder != multitool.buffer)
				multitool.buffer = attached_menu.holder
		if("buffer_flush")
			multitool.buffer = null
		else
			return attached_menu?._ui_act(usr, action, params)

/datum/multitool_menu_host/ui_data(mob/user)
	var/list/data = list()
	// Multitool data
	data["buffer"] = multitool.buffer ? TRUE : FALSE
	data["bufferName"] = multitool.buffer?.name
	data["bufferTag"] = multitool.buffer?.multitool_menu?.get_tag()
	data["canBufferHaveTag"] = istype(multitool.buffer?.multitool_menu, /datum/multitool_menu/idtag)
	// Other object's data
	var/menu_id = get_menu_id(user)
	data["multitoolMenuId"] = menu_id
	data["attachedName"] = attached_menu?.holder.name
	data["isAttachedAlreadyInBuffer"] = attached_menu && attached_menu.holder == multitool.buffer
	if(menu_id == "access_denied" || menu_id == "default_no_machine")
		return data
	var/list/menu_data = attached_menu?._ui_data()
	if(menu_data)
		data.Add(menu_data)
	return data

/datum/multitool_menu_host/ui_close(mob/user)
	disconnect()
	return ..()

/datum/multitool_menu_host/ui_host()
	return multitool

////////////////////////////////
// Multitool menu
//  ABSTRACT
////////////////////////////////
/datum/multitool_menu
	/// The object the state of which can be changed via the multitool menu.
	var/obj/holder
	/// The holder type; used to make sure that the holder is the correct type.
	var/holder_type
	/// Which menu should be opened for the holder. For example "default_no_machine".
	var/menu_id
	/// The multitool that is currently attached to the object.
	/// Do not apply any changes while this is null.
	var/obj/item/multitool/multitool

/datum/multitool_menu/New(obj/holder)
	..()
	if(!istype(holder, holder_type))
		CRASH("My holder is null/the wrong type!")
	src.holder = holder

/datum/multitool_menu/Destroy()
	multitool?.menu.disconnect()
	multitool = null
	holder = null
	return ..()

/datum/multitool_menu/proc/inoperable()
	if(!ismachinery(holder))
		return FALSE
	var/obj/machinery/my_holder = holder
	return !my_holder.is_operational

/datum/multitool_menu/proc/interact(mob/user, obj/item/multitool/multitool)
	if(!menu_id)
		return
	if(!istype(user))
		return
	if(!istype(multitool))
		return
	holder.add_fingerprint(user)
	if(inoperable())
		to_chat(user,  span_warning("You attach [multitool] to [holder], but nothing happens. [holder] seems to be inoperable."))
		return
	src.multitool = multitool
	src.multitool.menu.interact(user, src)

/datum/multitool_menu/proc/_ui_act(mob/user, action, list/params)
	return FALSE

/datum/multitool_menu/proc/_ui_data()
	return

/datum/multitool_menu/proc/get_tag()
	return

/datum/multitool_menu/proc/notify_if_cannot_apply(mob/user)
	/*!
	Used to check if we still need to apply changes (returns true if we don't), e.g. after input() call.
	*/
	if(!multitool)
		to_chat(user, span_warning("You are unable to reach [holder ? holder : "the thing"]."))
		return TRUE
	return FALSE

/datum/multitool_menu/proc/service_message(txt, class="warning")
	multitool?.visible_message("<span class=[class]>[multitool] beeps: [txt]</span>")

////////////////////////////////
// Multitool menu "tag_only"
//  ABSTRACT
////////////////////////////////
/datum/multitool_menu/idtag
	menu_id = "tag_only"

/datum/multitool_menu/idtag/_ui_data()
	var/list/data = list()
	. = ..()
	if(.)
		data.Add(.)
	data["attachedTag"] = get_tag()
	return data

/datum/multitool_menu/idtag/_ui_act(mob/user, action, list/params)
	. = TRUE
	switch(action)
		if("set_tag")
			var/new_tag = enter_new_tag(user)
			if(!new_tag || notify_if_cannot_apply(user))
				return FALSE
			set_tag(new_tag)
		if("clear_tag")
			set_tag(null)
		else
			return ..()

/datum/multitool_menu/idtag/proc/set_tag(new_tag)
	return

/datum/multitool_menu/idtag/proc/enter_new_tag(mob/user)
	var/title = "ID Tag"
	var/message = "Enter an ID tag"
	var/current_tag = get_tag()
	var/default = current_tag ? current_tag : ""
	return reject_bad_text(tgui_input_text(user, message, title, default))

////////////////////////////////
// Mass driver
////////////////////////////////
/datum/multitool_menu/idtag/mass_driver
	holder_type = /obj/machinery/mass_driver

/datum/multitool_menu/idtag/mass_driver/get_tag()
	var/obj/machinery/mass_driver/my_holder = holder
	return my_holder.id_tag

/datum/multitool_menu/idtag/mass_driver/set_tag(new_tag)
	var/obj/machinery/mass_driver/my_holder = holder
	if(my_holder.id_tag == new_tag)
		return
	my_holder.id_tag = new_tag

////////////////////////////////
// Mass driver button
////////////////////////////////
/datum/multitool_menu/idtag/driver_button
	holder_type = /obj/machinery/driver_button

/datum/multitool_menu/idtag/driver_button/get_tag()
	var/obj/machinery/driver_button/my_holder = holder
	return my_holder.id_tag

/datum/multitool_menu/idtag/driver_button/set_tag(new_tag)
	var/obj/machinery/driver_button/my_holder = holder
	if(my_holder.id_tag == new_tag)
		return
	my_holder.id_tag = new_tag

////////////////////////////////
// Airlock electronics
////////////////////////////////
/datum/multitool_menu/idtag/airlock_electronics
	holder_type = /obj/item/airlock_electronics

/datum/multitool_menu/idtag/airlock_electronics/get_tag()
	var/obj/item/airlock_electronics/my_holder = holder
	return my_holder.id

/datum/multitool_menu/idtag/airlock_electronics/set_tag(new_tag)
	var/obj/item/airlock_electronics/my_holder = holder
	if(my_holder.id == new_tag)
		return
	my_holder.id = new_tag

////////////////////////////////
// Multitool menu "multiple_tags"
//  ABSTRACT
////////////////////////////////
/datum/multitool_menu/idtag/multiple_tags
	menu_id = "multiple_tags"

/datum/multitool_menu/idtag/multiple_tags/_ui_data()
	var/list/data = list()
	. = ..()
	if(.)
		data.Add(.)
	data["attachedTags"] = get_tags()
	return data

/datum/multitool_menu/idtag/multiple_tags/_ui_act(mob/user, action, list/params)
	. = TRUE
	switch(action)
		if("add_tag")
			var/new_tag = enter_new_tag(user)
			if(!new_tag || notify_if_cannot_apply(user))
				return FALSE
			add_tag(new_tag)
		if("remove_tag")
			var/tag_index = text2num(params["tag_index"])
			var/dm_tag_index = tag_index + 1
			remove_tag(dm_tag_index)
		else
			return ..()

/datum/multitool_menu/idtag/multiple_tags/proc/get_tags()
	return

/datum/multitool_menu/idtag/multiple_tags/proc/add_tag(new_tag)
	return

/datum/multitool_menu/idtag/multiple_tags/proc/remove_tag(tag_index)
	return

////////////////////////////////
// Door control
////////////////////////////////
/datum/multitool_menu/idtag/multiple_tags/door_control
	holder_type = /obj/item/assembly/control

/datum/multitool_menu/idtag/multiple_tags/door_control/get_tags()
	var/obj/item/assembly/control/my_holder = holder
	return my_holder.ids

/datum/multitool_menu/idtag/multiple_tags/door_control/add_tag(new_tag)
	if(notify_if_restricted_tag(new_tag))
		return
	var/obj/item/assembly/control/my_holder = holder
	if(new_tag in my_holder.ids)
		return
	my_holder.ids.Add(new_tag)

/datum/multitool_menu/idtag/multiple_tags/door_control/remove_tag(tag_index)
	var/obj/item/assembly/control/my_holder = holder
	if(notify_if_restricted_tag(my_holder.ids[tag_index]))
		return
	my_holder.ids.Cut(tag_index, tag_index + 1)

/datum/multitool_menu/idtag/multiple_tags/door_control/proc/notify_if_restricted_tag(new_tag)
	if(new_tag in GLOB.restricted_door_tags)
		service_message("Настройка тега \"[new_tag]\" ограничена протоколами безопасности. Попробуйте ввести другой тег.")
		return TRUE
	return FALSE

////////////////////////////////
// air_sensor
////////////////////////////////
/datum/multitool_menu/air_sensor
	holder_type = /obj/machinery/air_sensor
	menu_id = "air_sensor"

/datum/multitool_menu/air_sensor/_ui_data()
	var/list/data = list()
	. = ..()
	if(.)
		data.Add(.)
	var/obj/machinery/air_sensor/my_holder = holder
	data["bolts"] = my_holder.bolts
	data["pressureCheck"] = my_holder.output & SENSOR_SCAN_PRESSURE
	data["temperatureCheck"] = my_holder.output & SENSOR_SCAN_TEMPERATURE
	data["gasses"] = my_holder.output_gasses
	return data

/datum/multitool_menu/air_sensor/_ui_act(mob/user, action, list/params)
	. = TRUE
	switch(action)
		if("toggle_bolts")
			toggle_bolts()
		if("toggle_flag")
			var/bitflag = text2num(params["bitflag"])
			toggle_out_flag(bitflag)
		if("toggle_gas")
			var/gas = text2path(params["bitflag"])
			toggle_out_gas(gas)
		else
			return ..()

/datum/multitool_menu/air_sensor/proc/toggle_out_flag(bitflag_value)
	var/obj/machinery/air_sensor/my_holder = holder
	my_holder.toggle_out_flag(bitflag_value)

/datum/multitool_menu/air_sensor/proc/toggle_out_gas(gas_value)
	var/obj/machinery/air_sensor/my_holder = holder
	my_holder.toggle_out_gas(gas_value)

/datum/multitool_menu/air_sensor/proc/toggle_bolts()
	var/obj/machinery/air_sensor/my_holder = holder
	my_holder.toggle_bolts()
