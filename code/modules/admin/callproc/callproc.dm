GLOBAL_DATUM_INIT(AdminProcCallHandler, /mob/proccall_handler, new())
GLOBAL_PROTECT(AdminProcCallHandler)

/// Used to handle proccalls called indirectly by an admin (e.g. tgs, circuits).
/// Has to be a mob because IsAdminAdvancedProcCall() checks usr, which is a mob variable.
/// So usr is set to this for any proccalls that don't have any usr mob/client to refer to.
/mob/proccall_handler
	abstract_type = /mob/proccall_handler
	name = "ProcCall Handler"
	desc = "If you are seeing this, tell a coder."

	var/list/callers = list()

	invisibility = INVISIBILITY_ABSTRACT
	density = FALSE

/// Adds a caller.
/mob/proccall_handler/proc/add_caller(caller_name)
	callers += caller_name
	name = "[initial(name)] ([callers.Join(") (")])"

/// Removes a caller.
/mob/proccall_handler/proc/remove_caller(caller_name)
	callers -= caller_name
	name = "[initial(name)] ([callers.Join(") (")])"

/mob/proccall_handler/Initialize(mapload)
	. = ..()
	if(GLOB.AdminProcCallHandler && GLOB.AdminProcCallHandler != src)
		return INITIALIZE_HINT_QDEL
	GLOB.AdminProcCallHandler = src

/mob/proccall_handler/vv_edit_var(var_name, var_value)
	if(GLOB.AdminProcCallHandler != src)
		return ..()
	return FALSE

/mob/proccall_handler/vv_do_topic(list/href_list)
	if(GLOB.AdminProcCallHandler != src)
		return ..()
	return FALSE

/mob/proccall_handler/CanProcCall(procname)
	if(GLOB.AdminProcCallHandler != src)
		return ..()
	return FALSE

// Shit will break if this is allowed to be deleted
/mob/proccall_handler/Destroy(force)
	if(GLOB.AdminProcCallHandler != src)
		return ..()
	if(!force)
		stack_trace("Attempted deletion on [type] - [name], aborting.")
		return QDEL_HINT_LETMELIVE
	return ..()

/**
 * Handles a userless proccall, used by circuits.
 *
 * Arguments:
 * * user - a string used to identify the user
 * * target - the target to proccall on
 * * proc - the proc to call
 * * arguments - any arguments
 */
/proc/HandleUserlessProcCall(user, datum/target, procname, list/arguments)
	if(IsAdminAdvancedProcCall())
		return
	var/mob/proccall_handler/handler = GLOB.AdminProcCallHandler
	handler.add_caller(user)
	var/lastusr = usr
	usr = handler
	. = WrapAdminProcCall(target, procname, arguments)
	usr = lastusr
	handler.remove_caller(user)

/proc/is_admin_denied_global_proc(procname)
	// A static list, so View Variables and SDQL2 can't reach or edit it.
	var/static/list/denied_global_procs = list(
		"get_web_sound_info",
		"download_web_sound",
		"apply_sound_effect",
		"web_sound",
		"jobban_savebanfile",
		"appearance_savebanfile",
		"update_byond_admin_configs",
		"load_admins",
		"load_admin_ranks",
		"load_configuration",
		// Calls any proc without the checks above.
		"call_async",
	)
	return (procname in denied_global_procs)

/**
 * Finds a datum that an admin proc call would delete although its `can_vv_delete()` refuses, as View Variables' delete does.
 *
 * Arguments:
 * * target - the datum the proc is called on, or `GLOBAL_PROC`
 * * procname - the proc to call
 * * arguments - the call's arguments, positional and named
 *
 * Returns the protected datum, or null when the call deletes none.
 */
/proc/admin_proccall_protected_deletion(datum/target, procname, list/arguments)
	if(target != GLOBAL_PROC)
		var/static/list/self_deleting_procs = list(
			"Destroy",
			"selfdelete",
			"signal_qdel",
		)
		if((procname in self_deleting_procs) && isdatum(target) && !target.can_vv_delete())
			return target
		// The datum version deletes its argument, not itself; it exists in REFERENCE_TRACKING builds only.
		if(procname == "qdel_and_find_ref_if_fail")
			return admin_proccall_protected_argument(arguments)
		// Every SSgarbage proc that takes a datum queues or hard-deletes it.
		if(istype(target, /datum/controller/subsystem/garbage))
			return admin_proccall_protected_argument(arguments)
		return null
	var/static/list/deleting_global_procs = list(
		"______qdel_list_wrapper",
		"qdel",
		"qdel_and_find_ref_if_fail",
	)
	if(!(procname in deleting_global_procs))
		return null
	return admin_proccall_protected_argument(arguments)

/**
 * Finds a datum among a proc call's arguments, or among the elements of a list argument, whose `can_vv_delete()` refuses.
 *
 * Arguments:
 * * arguments - the call's arguments, positional and named
 *
 * Returns the protected datum, or null when there is none.
 */
/proc/admin_proccall_protected_argument(list/arguments)
	for(var/argument in arguments)
		// Named arguments are keys; a number key would index the list instead.
		var/candidate = istext(argument) ? arguments[argument] : argument
		var/list/candidates = islist(candidate) ? candidate : list(candidate)
		for(var/datum/element in candidates)
			if(!element.can_vv_delete())
				return element
	return null

/**
 * Handles a userless sdql, used by circuits and tgs.
 *
 * Arguments:
 * * user - a string used to identify the user
 * * query_text - the query text
 */
/proc/HandleUserlessSDQL(user, query_text)
	if(IsAdminAdvancedProcCall())
		return
	var/mob/proccall_handler/handler = GLOB.AdminProcCallHandler
	handler.add_caller(user)
	var/lastusr = usr
	usr = handler
	. = world.SDQL2_query(query_text, user, user)
	usr = lastusr
	handler.remove_caller(user)

ADMIN_VERB(advanced_proc_call, R_DEBUG|R_PROCCALL, "Advanced ProcCall", "Call a proc on any datum in the server.", ADMIN_CATEGORY_DEBUG)
	user.callproc_blocking()

/client/proc/callproc_blocking(list/get_retval)
	if(!check_rights(R_DEBUG|R_PROCCALL))
		return

	var/datum/target
	var/targetselected = FALSE
	var/returnval

	switch(alert(usr, "Proc owned by something?", "", "Yes", "No"))
		if("Yes")
			targetselected = TRUE
			var/list/value = vv_get_value(default_class = VV_ATOM_REFERENCE, classes = list(VV_ATOM_REFERENCE, VV_DATUM_REFERENCE, VV_MOB_REFERENCE, VV_CLIENT, VV_MARKED_DATUM, VV_TEXT_LOCATE, VV_PROCCALL_RETVAL))
			if(!value["class"] || !value["value"])
				return
			target = value["value"]
			if(!istype(target))
				to_chat(usr, span_danger("Invalid target."), confidential = TRUE)
				return
		if("No")
			target = null
			targetselected = FALSE

		else
			return

	var/procpath = tgui_input_text(usr, "Proc path, eg: /proc/fake_blood", "Path:")
	if(!procpath)
		return

	//strip away everything but the proc name
	var/list/proclist = splittext(procpath, "/")
	if(!length(proclist))
		return

	var/procname = proclist[length(proclist)]
	var/proctype = ("verb" in proclist) ? "verb" :"proc"

	if(targetselected)
		if(!hascall(target, procname))
			to_chat(usr, span_warning("Error: callproc(): type [target.type] has no [proctype] named [procpath]."), confidential = TRUE)
			return
	else
		procpath = "/[proctype]/[procname]"
		if(!text2path(procpath))
			to_chat(usr, span_warning("Error: callproc(): [procpath] does not exist."), confidential = TRUE)
			return

	var/list/lst = get_callproc_args()
	if(!lst)
		return

	if(targetselected)
		if(!target)
			to_chat(usr, "<font color='red'>Error: callproc(): owner of proc no longer exists.</font>", confidential = TRUE)
			return
		var/msg = "[key_name(src)] called [target]'s [procname]() with [length(lst) ? "the arguments [list2params(lst)]":"no arguments"]."
		log_admin(msg)
		message_admins(msg) //Proccall announce removed.
		returnval = WrapAdminProcCall(target, procname, lst) // Pass the lst as an argument list to the proc
	else
		//this currently has no hascall protection. wasn't able to get it working.
		log_admin("[key_name(src)] called [procname]() with [length(lst) ? "the arguments [list2params(lst)]":"no arguments"].")
		message_admins("[key_name(src)] called [procname]() with [length(lst) ? "the arguments [list2params(lst)]":"no arguments"].") //Proccall announce removed.
		returnval = WrapAdminProcCall(GLOBAL_PROC, procname, lst) // Pass the lst as an argument list to the proc
	BLACKBOX_LOG_ADMIN_VERB("Advanced ProcCall")
	if(get_retval)
		if(islist(returnval))
			get_retval += list(returnval) // Wrap to stop BYOND from concat-ing the lists
		else
			get_retval += returnval
	. = get_callproc_returnval(returnval, procname)
	if(.)
		to_chat(usr, ., confidential = TRUE)

// All these vars are related to proc call protection
// If you add more of these, for the love of fuck, protect them

/// Who is currently calling procs
GLOBAL_VAR(AdminProcCaller)
GLOBAL_PROTECT(AdminProcCaller)
/// How many procs have been called
GLOBAL_VAR_INIT(AdminProcCallCount, 0)
GLOBAL_PROTECT(AdminProcCallCount)
/// UID of the admin who last called
GLOBAL_VAR(LastAdminCalledTargetUID)
GLOBAL_PROTECT(LastAdminCalledTargetUID)
/// Last target to have a proc called on it
GLOBAL_VAR(LastAdminCalledTarget)
GLOBAL_PROTECT(LastAdminCalledTarget)
/// Last proc called
GLOBAL_VAR(LastAdminCalledProc)
GLOBAL_PROTECT(LastAdminCalledProc)
/// List to handle proc call spam prevention
GLOBAL_LIST_EMPTY(AdminProcCallSpamPrevention)
GLOBAL_PROTECT(AdminProcCallSpamPrevention)

/// Wrapper for proccalls where the datum is flagged as vareditted
/proc/WrapAdminProcCall(datum/target, procname, list/arguments)
	if(target && procname == "Del")
		to_chat(usr, "Calling Del() is not allowed", confidential = TRUE)
		return

	if(target != GLOBAL_PROC && !target.CanProcCall(procname))
		to_chat(usr, "Proccall on [target.type]/proc/[procname] is disallowed!", confidential = TRUE)
		return

	if(is_admin_denied_global_proc(procname))
		to_chat(usr, "Calling [procname] is not allowed", confidential = TRUE)
		return

	var/datum/protected = admin_proccall_protected_deletion(target, procname, arguments)
	if(protected)
		var/protected_name = html_encode("[protected]")
		to_chat(usr, "Calling [procname] on [protected_name] is not allowed: it rejects deletion.", confidential = TRUE)
		message_admins("[key_name_admin(usr)] attempted to delete [protected_name] ([protected.type]) with a proc call to [procname]")
		log_admin("[key_name(usr)] attempted to delete [protected_name] ([protected.type]) with a proc call to [procname]")
		return

	var/static/list/denied_deferred_procs = list(
		"RegisterSignal",
		"RegisterSignals",
		"ui_modal_message",
		"ui_modal_input",
		"ui_modal_choice",
		"ui_modal_bento",
		"ui_modal_boolean",
		"ui_modal_new",
	)
	if(procname in denied_deferred_procs)
		to_chat(usr, "Proccall on [procname] is disallowed!", confidential = TRUE)
		message_admins("[key_name_admin(usr)] attempted a blocked proc call: [procname]")
		log_admin("[key_name(usr)] attempted a blocked proc call: [procname] on [target == GLOBAL_PROC ? "global" : target.type] with arguments: [english_list(arguments)]")
		return
	var/current_caller = GLOB.AdminProcCaller
	var/user_identifier = usr ? usr.client?.ckey : GLOB.AdminProcCaller
	var/is_remote_handler = usr == GLOB.AdminProcCallHandler
	if(is_remote_handler)
		user_identifier = GLOB.AdminProcCallHandler.name

	if(!user_identifier)
		CRASH("WrapAdminProcCall with no ckey: [target] [procname] [english_list(arguments)]")

	if(!is_remote_handler && current_caller && current_caller != user_identifier)
		to_chat(usr, span_adminnotice("Another set of admin called procs are still running. Try again later."), confidential = TRUE)
		return

	GLOB.LastAdminCalledProc = procname
	if(target != GLOBAL_PROC)
		GLOB.LastAdminCalledTargetUID = UID_of(target)

	if(!is_remote_handler)
		GLOB.AdminProcCaller = user_identifier //if this runtimes, too bad for you
		++GLOB.AdminProcCallCount
		. = world.WrapAdminProcCall(target, procname, arguments)
		GLOB.AdminProcCallCount--
		if(GLOB.AdminProcCallCount == 0)
			GLOB.AdminProcCaller = null
	else
		. = world.WrapAdminProcCall(target, procname, arguments)

//adv proc call this, ya nerds
/world/proc/WrapAdminProcCall(datum/target, procname, list/arguments)
	if(target == GLOBAL_PROC)
		return call("/proc/[procname]")(arglist(arguments))
	else if(target != world)
		return call(target, procname)(arglist(arguments))
	else
		to_chat(usr, span_boldannounceooc("Call to world/proc/[procname] blocked: Advanced ProcCall detected."), confidential = TRUE)
		message_admins("[key_name(usr)] attempted to call world/proc/[procname] with arguments: [english_list(arguments)]")
		log_admin("[key_name(usr)] attempted to call world/proc/[procname] with arguments: [english_list(arguments)]l")

/**
 * Refuses a delete that an admin proc call reaches: logs it and tells the admins.
 *
 * For datums whose `can_vv_delete()` is FALSE: their `Destroy()` returns `QDEL_HINT_LETMELIVE` when this returns TRUE,
 * and `qdel()` calls it for a forced delete. Any proc an admin calls may delete its arguments, so a list of proc names
 * can't keep such datums alive. Calls admin_proccall_running(), not IsAdminAdvancedProcCall(), which is stubbed to FALSE in
 * test builds.
 *
 * Arguments:
 * * target - the datum about to be deleted
 *
 * Returns TRUE while an admin proc call runs, so the caller keeps `target`.
 */
/proc/refuse_admin_proccall_delete(datum/target)
	if(!admin_proccall_running())
		return FALSE
	message_admins("[key_name_admin(usr)] attempted to delete [html_encode("[target]")] ([target.type]) through an admin proc call")
	log_admin("[key_name(usr)] attempted to delete [html_encode("[target]")] ([target.type]) through an admin proc call")
	return TRUE

/proc/IsAdminAdvancedProcCall()
#if defined(UNIT_TESTS) || defined(MAP_TESTS) || defined(TESTING)
	return FALSE
#else
	return admin_proccall_running()
#endif

/// Returns TRUE while `usr` runs an admin proc call or SDQL query: an admin's own, or one through the proc call handler.
/proc/admin_proccall_running()
	return (GLOB.AdminProcCaller && GLOB.AdminProcCaller == usr?.client?.ckey) || (GLOB.AdminProcCallHandler && usr == GLOB.AdminProcCallHandler)

ADMIN_VERB_ONLY_CONTEXT_MENU(call_proc_datum, R_DEBUG|R_PROCCALL, "Atom ProcCall", /datum)
	VERB_ARG_TYPED(thing, VERB_ARG_TYPE_AREA | VERB_ARG_TYPE_OBJ | VERB_ARG_TYPE_TURF | VERB_ARG_TYPE_MOB, VERB_ARG_SOURCE_WORLD, /datum)
	var/procname = tgui_input_text(user, "Proc name, eg: fake_blood", "Proc:")
	if(!procname)
		return
	if(!hascall(thing, procname))
		to_chat(user, "<font color='red'>Error: callproc_datum(): type [thing.type] has no proc named [procname].</font>", confidential = TRUE)
		return
	var/list/lst = user.get_callproc_args()
	if(!lst)
		return

	if(!thing || !is_valid_src(thing))
		to_chat(user, span_warning("Error: callproc_datum(): owner of proc no longer exists."), confidential = TRUE)
		return
	log_admin("[key_name(user)] called [thing]'s [procname]() with [length(lst) ? "the arguments [list2params(lst)]":"no arguments"].")
	message_admins("[key_name(user)] called [thing]'s [procname]() with [length(lst) ? "the arguments [list2params(lst)]":"no arguments"].")
	BLACKBOX_LOG_ADMIN_VERB("Atom ProcCall")

	var/returnval = WrapAdminProcCall(thing, procname, lst) // Pass the lst as an argument list to the proc
	. = user.get_callproc_returnval(returnval, procname)
	if(.)
		to_chat(user, ., confidential = TRUE)

/client/proc/get_callproc_args()
	var/argnum = tgui_input_number(usr, "Number of arguments", "Number:")
	if(isnull(argnum))
		return

	. = list()
	var/list/named_args = list()
	while(argnum--)
		var/named_arg = tgui_input_text(usr, "Leave blank for positional argument. Positional arguments will be considered as if they were added first.", "Named argument")
		var/value = vv_get_value(restricted_classes = list(VV_RESTORE_DEFAULT))
		if(!value["class"])
			return
		if(named_arg)
			named_args[named_arg] = value["value"]
		else
			. += LIST_VALUE_WRAP_LISTS(value["value"])
	if(LAZYLEN(named_args))
		. += named_args

/client/proc/get_callproc_returnval(returnval, procname)
	. = ""
	if(islist(returnval))
		var/list/returnedlist = returnval
		. = "<font color='blue'>"
		if(length(returnedlist))
			var/assoc_check = returnedlist[1]
			if(istext(assoc_check) && (returnedlist[assoc_check] != null))
				. += "[procname] returned an associative list:"
				for(var/key in returnedlist)
					. += "\n[key] = [returnedlist[key]]"

			else
				. += "[procname] returned a list:"
				for(var/elem in returnedlist)
					. += "\n[elem]"
		else
			. = "[procname] returned an empty list"
		. += "</font>"

	else
		. = "<font color='blue'>[procname] returned: [!isnull(returnval) ? html_encode(returnval) : "null"]</font>"
