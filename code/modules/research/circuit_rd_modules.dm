/obj/item/circuit_component/rd_base
	abstract_type = /obj/item/circuit_component/rd_base
	circuit_flags = CIRCUIT_FLAG_INPUT_SIGNAL | CIRCUIT_FLAG_OUTPUT_SIGNAL
	var/datum/weakref/attached_console_ref

/obj/item/circuit_component/rd_base/Destroy()
	disconnect_console()
	return ..()

/obj/item/circuit_component/rd_base/register_usb_parent(atom/movable/shell)
	. = ..()
	if(istype(shell, /obj/machinery/computer/rdconsole))
		connect_console(shell)

/obj/item/circuit_component/rd_base/unregister_usb_parent(atom/movable/shell)
	disconnect_console()
	return ..()

/obj/item/circuit_component/rd_base/proc/get_console()
	var/obj/machinery/computer/rdconsole/console = attached_console_ref?.resolve()
	if(QDELETED(console))
		attached_console_ref = null
		return null
	return console

/obj/item/circuit_component/rd_base/proc/connect_console(obj/machinery/computer/rdconsole/console)
	disconnect_console()
	if(!QDELETED(console))
		attached_console_ref = WEAKREF(console)

/obj/item/circuit_component/rd_base/proc/disconnect_console()
	attached_console_ref = null

/obj/item/circuit_component/rd_base/proc/ensure_console()
	var/obj/machinery/computer/rdconsole/console = get_console()
	if(!console && istype(loc, /obj/machinery/computer/rdconsole))
		connect_console(loc)
		console = get_console()
	return !QDELETED(console)

/obj/item/circuit_component/rd_search
	parent_type = /obj/item/circuit_component/rd_base
	display_name = "Интерфейс Поиска НИО"
	desc = "Модуль для удаленного поиска чертежей на консоли НИО через USB-соединение."

	var/datum/port/input/input_id
	var/datum/port/input/input_search

	var/datum/port/output/output_found
	var/datum/port/output/output_error
	var/datum/port/output/output_design
	var/datum/port/output/output_all_designs
	COOLDOWN_DECLARE(search_cooldown)

/obj/item/circuit_component/rd_search/populate_ports()
	input_id = add_input_port("ID Чертежа", PORT_TYPE_STRING)
	input_search = add_input_port("Поиск", PORT_TYPE_SIGNAL, trigger = PROC_REF(execute_search))

	output_found = add_output_port("Чертеж найден", PORT_TYPE_SIGNAL)
	output_error = add_output_port("Ошибка поиска", PORT_TYPE_SIGNAL)
	output_design = add_output_port("Выход чертежа", PORT_TYPE_DATUM)
	output_all_designs = add_output_port("Список доступных чертежей", PORT_TYPE_LIST(PORT_TYPE_STRING))

/obj/item/circuit_component/rd_search/input_received(datum/port/input/port, list/return_values)
	execute_search(port)

/obj/item/circuit_component/rd_search/proc/execute_search(datum/port/input/port)
	if(port == input_search && !input_search.value)
		return
	if(!COOLDOWN_FINISHED(src, search_cooldown))
		output_error.set_output(COMPONENT_SIGNAL)
		return
	COOLDOWN_START(src, search_cooldown, 0.5 SECONDS)

	output_design.set_output(null)
	output_found.set_output(null)
	output_error.set_output(null)

	if(!ensure_console())
		output_error.set_output(COMPONENT_SIGNAL)
		return

	var/obj/machinery/computer/rdconsole/console = get_console()
	output_all_designs.set_output(console.usb_get_all_designs())

	var/search_query = input_id.value
	if(!search_query)
		output_error.set_output(COMPONENT_SIGNAL)
		return

	var/datum/design/found_design = console.usb_find_design(search_query)
	if(found_design)
		output_design.set_output(found_design)
		output_found.set_output(COMPONENT_SIGNAL)
	else
		output_error.set_output(COMPONENT_SIGNAL)

/obj/item/circuit_component/rd_lathe
	parent_type = /obj/item/circuit_component/rd_base
	display_name = "Интерфейс Печати НИО"
	desc = "Модуль автоматической печати чертежей на подключенном оборудовании НИО."

	var/datum/port/input/input_design
	var/datum/port/input/input_print
	var/datum/port/input/input_eject

	var/datum/port/output/output_printed
	var/datum/port/output/output_error
	var/datum/port/output/output_item
	var/datum/port/output/output_missing_resources

	var/obj/item/held_item
	var/datum/design/last_printed_design

/obj/item/circuit_component/rd_lathe/populate_ports()
	input_design = add_input_port("Вход чертежа", PORT_TYPE_DATUM)
	input_print = add_input_port("Печать", PORT_TYPE_SIGNAL, trigger = PROC_REF(execute_print))
	input_eject = add_input_port("Выброс", PORT_TYPE_SIGNAL, trigger = PROC_REF(execute_eject))

	output_printed = add_output_port("Предмет распечатан", PORT_TYPE_SIGNAL)
	output_error = add_output_port("Ошибка печати", PORT_TYPE_SIGNAL)
	output_item = add_output_port("Предмет хранения", PORT_TYPE_DATUM)
	output_missing_resources = add_output_port("Нехватка ресурсов", PORT_TYPE_STRING)

/obj/item/circuit_component/rd_lathe/Destroy()
	eject_held_item()
	last_printed_design = null
	return ..()

/obj/item/circuit_component/rd_lathe/connect_console(obj/machinery/computer/rdconsole/console)
	. = ..()
	var/obj/machinery/computer/rdconsole/current_console = get_console()
	if(current_console)
		RegisterSignal(current_console, COMSIG_CIRCUIT_RND_PRINT_COMPLETE, PROC_REF(on_print_finished))

/obj/item/circuit_component/rd_lathe/disconnect_console()
	eject_held_item()
	var/obj/machinery/computer/rdconsole/current_console = get_console()
	if(current_console)
		UnregisterSignal(current_console, COMSIG_CIRCUIT_RND_PRINT_COMPLETE)
	return ..()

/obj/item/circuit_component/rd_lathe/proc/clear_held_item()
	if(held_item)
		UnregisterSignal(held_item, COMSIG_QDELETING)
		held_item = null
	output_item.set_output(null)
	desc = initial(desc)

/obj/item/circuit_component/rd_lathe/proc/on_held_item_qdel(datum/source)
	SIGNAL_HANDLER
	held_item = null
	output_item.set_output(null)
	desc = initial(desc)

/obj/item/circuit_component/rd_lathe/proc/eject_held_item()
	if(!held_item)
		return FALSE

	var/obj/machinery/computer/rdconsole/console = get_console()
	if(!QDELETED(held_item) && console && held_item.loc == console)
		var/obj/machinery/r_n_d/target_machine = console.linked_lathe
		if(last_printed_design && (last_printed_design.build_type & IMPRINTER))
			target_machine = console.linked_imprinter
		var/atom/drop_location = target_machine ? target_machine.loc : console.loc
		held_item.forceMove(drop_location)

	clear_held_item()
	return TRUE

/obj/item/circuit_component/rd_lathe/input_received(datum/port/input/port, list/return_values)
	if(input_eject.value)
		execute_eject(port)
	else
		execute_print(port)

/obj/item/circuit_component/rd_lathe/proc/execute_print(datum/port/input/port)
	if(port == input_print && !input_print.value)
		return

	output_printed.set_output(null)
	output_error.set_output(null)
	output_missing_resources.set_output(null)

	if(!ensure_console())
		output_error.set_output(COMPONENT_SIGNAL)
		return

	var/datum/design/target_design = input_design.value
	if(!istype(target_design))
		output_error.set_output(COMPONENT_SIGNAL)
		return

	var/obj/machinery/computer/rdconsole/console = get_console()
	var/obj/machinery/r_n_d/target_machine = console.linked_lathe
	if(target_design.build_type & IMPRINTER)
		target_machine = console.linked_imprinter

	if(QDELETED(target_machine) || target_machine.busy)
		output_error.set_output(COMPONENT_SIGNAL)
		return

	var/missing = console.usb_get_missing_resources(target_machine, target_design)
	if(missing)
		output_missing_resources.set_output(missing)
		output_error.set_output(COMPONENT_SIGNAL)
		return

	eject_held_item()
	last_printed_design = target_design
	if(!console.start_machine(target_machine, target_design.id, 1, null) && !target_machine.busy)
		output_error.set_output(COMPONENT_SIGNAL)

/obj/item/circuit_component/rd_lathe/proc/execute_eject(datum/port/input/port)
	if(port == input_eject && !input_eject.value)
		return

	output_error.set_output(null)

	if(!ensure_console() || !eject_held_item())
		output_error.set_output(COMPONENT_SIGNAL)

/obj/item/circuit_component/rd_lathe/proc/on_print_finished(datum/source, obj/item/printed_result)
	SIGNAL_HANDLER
	if(!printed_result)
		output_error.set_output(COMPONENT_SIGNAL)
		return

	eject_held_item()
	held_item = printed_result
	RegisterSignal(held_item, COMSIG_QDELETING, PROC_REF(on_held_item_qdel))
	output_item.set_output(held_item)
	desc = "Модуль печати. Хранящийся предмет: [held_item.name]"
	output_printed.set_output(COMPONENT_SIGNAL)

/obj/item/circuit_component/rd_destructor
	parent_type = /obj/item/circuit_component/rd_base
	display_name = "Интерфейс Деконструктора НИО"
	desc = "Модуль автоматической разборки предметов, повышающий уровень технологий НИО."

	var/datum/port/input/input_item
	var/datum/port/input/input_recycle

	var/datum/port/output/output_tech_up
	var/datum/port/output/output_error
	var/datum/port/output/output_item_inserted

	var/datum/weakref/tracked_destroyer_ref

/obj/item/circuit_component/rd_destructor/Destroy()
	disconnect_console()
	return ..()

/obj/item/circuit_component/rd_destructor/populate_ports()
	input_item = add_input_port("Предмет разбора", PORT_TYPE_DATUM)
	input_recycle = add_input_port("Разбор объекта", PORT_TYPE_SIGNAL, trigger = PROC_REF(execute_recycle))

	output_tech_up = add_output_port("Повышение технологий", PORT_TYPE_SIGNAL)
	output_error = add_output_port("Провал изучений", PORT_TYPE_SIGNAL)
	output_item_inserted = add_output_port("Предмет загружен", PORT_TYPE_SIGNAL)

/obj/item/circuit_component/rd_destructor/proc/get_tracked_destroyer()
	var/obj/machinery/r_n_d/destructive_analyzer/destroyer = tracked_destroyer_ref?.resolve()
	if(QDELETED(destroyer))
		tracked_destroyer_ref = null
		return null
	return destroyer

/obj/item/circuit_component/rd_destructor/proc/update_destroyer_tracking()
	var/obj/machinery/computer/rdconsole/console = get_console()
	var/obj/machinery/r_n_d/destructive_analyzer/current_destroyer = console?.linked_destroy
	var/obj/machinery/r_n_d/destructive_analyzer/old_destroyer = get_tracked_destroyer()
	if(old_destroyer == current_destroyer)
		return
	if(old_destroyer)
		UnregisterSignal(old_destroyer, COMSIG_ATOM_ENTERED)
		tracked_destroyer_ref = null
	if(!QDELETED(current_destroyer))
		tracked_destroyer_ref = WEAKREF(current_destroyer)
		RegisterSignal(current_destroyer, COMSIG_ATOM_ENTERED, PROC_REF(on_destroyer_entered))

/obj/item/circuit_component/rd_destructor/ensure_console()
	. = ..()
	if(.)
		update_destroyer_tracking()

/obj/item/circuit_component/rd_destructor/connect_console(obj/machinery/computer/rdconsole/console)
	. = ..()
	var/obj/machinery/computer/rdconsole/current_console = get_console()
	if(current_console)
		RegisterSignal(current_console, COMSIG_CIRCUIT_RND_DESTROYER_CHANGED, PROC_REF(on_destroyer_changed))
	update_destroyer_tracking()

/obj/item/circuit_component/rd_destructor/disconnect_console()
	var/obj/machinery/computer/rdconsole/current_console = get_console()
	if(current_console)
		UnregisterSignal(current_console, COMSIG_CIRCUIT_RND_DESTROYER_CHANGED)
	var/obj/machinery/r_n_d/destructive_analyzer/old_destroyer = get_tracked_destroyer()
	if(old_destroyer)
		UnregisterSignal(old_destroyer, COMSIG_ATOM_ENTERED)
	tracked_destroyer_ref = null
	return ..()

/obj/item/circuit_component/rd_destructor/proc/on_destroyer_changed(datum/source)
	SIGNAL_HANDLER
	update_destroyer_tracking()

/obj/item/circuit_component/rd_destructor/input_received(datum/port/input/port, list/return_values)
	execute_recycle(port)

/obj/item/circuit_component/rd_destructor/proc/execute_recycle(datum/port/input/port)
	if(port == input_recycle && !input_recycle.value)
		return

	output_tech_up.set_output(null)
	output_error.set_output(null)

	if(!ensure_console())
		output_error.set_output(COMPONENT_SIGNAL)
		return

	var/raw_item = input_item.value
	var/obj/item/item_to_recycle = null
	if(!isnull(raw_item))
		if(!isitem(raw_item))
			output_error.set_output(COMPONENT_SIGNAL)
			return
		item_to_recycle = raw_item

	var/obj/machinery/computer/rdconsole/console = get_console()
	var/result = console.usb_recycle_item(item_to_recycle)
	if(result)
		output_tech_up.set_output(COMPONENT_SIGNAL)
	else
		output_error.set_output(COMPONENT_SIGNAL)

/obj/item/circuit_component/rd_destructor/proc/on_destroyer_entered(datum/source, atom/movable/arrived)
	SIGNAL_HANDLER
	if(!isitem(arrived))
		return
	var/obj/machinery/computer/rdconsole/console = get_console()
	if(!console?.linked_destroy)
		return
	if(console.linked_destroy.busy && console.linked_destroy.loaded_item)
		return
	addtimer(CALLBACK(src, PROC_REF(trigger_item_inserted), WEAKREF(arrived), 0), 1.1 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)

/obj/item/circuit_component/rd_destructor/proc/trigger_item_inserted(datum/weakref/arrived_ref, attempts = 0)
	var/obj/item/arrived = arrived_ref?.resolve()
	var/obj/machinery/computer/rdconsole/console = get_console()
	if(QDELETED(arrived) || !console?.linked_destroy)
		return
	if(console.linked_destroy.busy)
		if(attempts < 5)
			addtimer(CALLBACK(src, PROC_REF(trigger_item_inserted), arrived_ref, attempts + 1), 0.3 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)
		return
	if(console.linked_destroy.loaded_item != arrived)
		return
	output_item_inserted.set_output(COMPONENT_SIGNAL)
