#define CRYO_DESTROY 0
#define CRYO_PRESERVE 1
#define CRYO_OBJECTIVE 2

/*
 * Cryogenic refrigeration unit. Basically a despawner.
 * Stealing a lot of concepts/code from sleepers due to massive laziness.
 * The despawn tick will only fire if it's been more than time_till_despawned ticks
 * since time_entered, which is world.time when the occupant moves in.
 * ~ Zuhayr
 */

//Main cryopod console.

/obj/machinery/computer/cryopod
	name = "cryogenic oversight console"
	gender = FEMALE
	desc = "Интерфейс управления системой контроля за криогенным хранилищем."
	icon = 'icons/obj/machines/cryogenic2.dmi'
	icon_state = "cellconsole"
	circuit = /obj/item/circuitboard/cryopodcontrol
	density = FALSE
	interact_offline = 1
	req_access = list(ACCESS_HEADS, ACCESS_ARMORY) //Heads of staff or the warden can go here to claim recover items from their department that people went were cryodormed with.
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	obj_flags = NODECONSTRUCT
	var/mode = null

	//Used for logging people entering cryosleep and important items they are carrying.
	var/list/frozen_crew = list()
	var/list/frozen_items = list()

	// Used for containing rare items traitors need to steal, so it's not
	// game-over if they get iced
	var/list/objective_items = list()
	// A cache of theft datums so you don't have to re-create them for
	// each item check
	var/list/theft_cache = list()

	var/storage_type = "crewmembers"
	var/storage_name = "Cryogenic Oversight Control"
	var/allow_items = 1

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/machinery/computer/cryopod/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Delegate differently named variants to inherited declensions instead of forcing this fixed name.
/obj/machinery/computer/cryopod/get_ru_names()
	if(initial(name) != /obj/machinery/computer/cryopod::name)
		return ..()
	return alist(
		NOMINATIVE = "консоль управления криохранилищем",
		GENITIVE = "консоли управления криохранилищем",
		DATIVE = "консоли управления криохранилищем",
		ACCUSATIVE = "консоль управления криохранилищем",
		INSTRUMENTAL = "консолью управления криохранилищем",
		PREPOSITIONAL = "консоли управления криохранилищем",
	)

/obj/machinery/computer/cryopod/Initialize(mapload)
	. = ..()
	for(var/T in GLOB.potential_theft_objectives + GLOB.potential_theft_objectives_hard + GLOB.potential_theft_objectives_medium /*+ GLOB.potential_theft_objectives_collect*/)
		theft_cache += new T

/obj/machinery/computer/cryopod/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/computer/cryopod/attack_ghost(mob/user)
	ui_interact(user)

/obj/machinery/computer/cryopod/attack_hand(mob/user)
	if(..())
		return TRUE
	add_fingerprint(user)
	ui_interact(user)

	user.set_machine(src)
	add_fingerprint(usr)

/obj/machinery/computer/cryopod/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "CryopodConsole", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/machinery/computer/cryopod/ui_data(mob/user)
	var/list/data = list()
	data["allow_items"] = allow_items
	data["frozen_crew"] = frozen_crew
	data["frozen_items"] = list()

	if(allow_items)
		data["frozen_items"] = frozen_items

	if(!ishuman(user))
		return data

	var/obj/item/card/id/id_card
	var/mob/living/carbon/human/person = user

	id_card = person.get_id_card()
	if(id_card?.registered_name)
		data["account_name"] = id_card.registered_name

	return data

/obj/machinery/computer/cryopod/ui_act(action, params, datum/tgui/ui)
	if(..())
		return

	if(stat & (NOPOWER|BROKEN))
		return

	var/mob/user = ui.user

	add_fingerprint(user)

	if(!allowed(user))
		to_chat(user, span_warning("Доступ запрещён."))
		return

	if(!allow_items)
		return

	switch(action)
		if("one_item")
			if(!params["item"])
				return

			var/obj/item/item = locateUID(params["item"])
			if(!item|| item.loc != src)
				to_chat(user, span_notice("Этого предмета больше нет в хранилище."))
				return

			visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] радостно пищит и выдаёт [item.declent_ru(ACCUSATIVE)]."))
			dispense_item(item)

		if("all_items")
			visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] радостно пищит и выдаёт запрошенные предметы."))

			for(var/list/frozen_item in frozen_items)
				var/obj/item/item = locateUID(frozen_item["uid"])
				dispense_item(item)

	return TRUE

/obj/machinery/computer/cryopod/proc/freeze_item(obj/item/I, preserve_status)
	var/list/item = list()
	item["uid"] = I.UID()
	item["name"] = I.name
	if(I.declent_ru(NOMINATIVE) != I.name)
		item["display_name"] = DECLENT_RU_CAP(I, NOMINATIVE)

	frozen_items += list(item)
	if(preserve_status == CRYO_OBJECTIVE)
		objective_items += I
	I.forceMove(src)
	RegisterSignal(I, COMSIG_MOVABLE_MOVED, PROC_REF(item_got_removed))

/obj/machinery/computer/cryopod/proc/item_got_removed(obj/item/I)
	objective_items -= I
	for(var/list/sublist in frozen_items)
		if(sublist["uid"] != I.UID())
			continue
		frozen_items -= list(sublist)
	UnregisterSignal(I, COMSIG_MOVABLE_MOVED)

/obj/machinery/computer/cryopod/proc/dispense_item(obj/item/I)
	I.forceMove(get_turf(src)) // Will call item_got_removed due to the signal being registered to COMSIG_MOVABLE_MOVED

/obj/machinery/computer/cryopod/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(!length(objective_items))
		visible_message(span_warning("Консоль недовольно гудит."))
		playsound(src, 'sound/machines/buzz-sigh.ogg', 30, TRUE)
		return TRUE
	visible_message(span_warning("Консоль искрит, и из неё выпадают предметы!"))
	do_sparks(5, TRUE, src)
	for(var/obj/item/I in objective_items)
		dispense_item(I)
	return TRUE

/obj/item/circuitboard/cryopodcontrol
	board_name = "Cryogenic Oversight Console"
	build_path = "/obj/machinery/computer/cryopod"
	origin_tech = "programming=1"

/obj/item/circuitboard/robotstoragecontrol
	board_name = "Robotic Storage Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = "/obj/machinery/computer/cryopod/robot"
	origin_tech = "programming=1"

// Decorative structures to go alongside cryopods.
/obj/structure/cryofeed
	name = "cryogenic feed"
	gender = MALE
	desc = "Замысловатое переплетение механизмов и труб."
	icon = 'icons/obj/machines/cryogenic2.dmi'
	icon_state = "cryo_rear"
	anchored = TRUE
	var/orient_right = FALSE // Flips the sprite.

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/structure/cryofeed/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Delegate differently named variants to inherited declensions instead of forcing this fixed name.
/obj/structure/cryofeed/get_ru_names()
	if(initial(name) != /obj/structure/cryofeed::name)
		return ..()
	return alist(
		NOMINATIVE = "блок криогенной системы",
		GENITIVE = "блока криогенной системы",
		DATIVE = "блоку криогенной системы",
		ACCUSATIVE = "блок криогенной системы",
		INSTRUMENTAL = "блоком криогенной системы",
		PREPOSITIONAL = "блоке криогенной системы",
	)

/obj/structure/cryofeed/right
	orient_right = TRUE
	icon_state = "cryo_rear-r"

/obj/structure/cryofeed/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_ICON_STATE)

/obj/structure/cryofeed/update_icon_state()
	icon_state = "cryo_rear[orient_right ? "-r" : ""]"

// Cryopods themselves.
/obj/machinery/cryopod
	name = "cryogenic freezer"
	desc = "Капсула в человеческий рост для погружения в анабиоз."
	icon = 'icons/obj/machines/cryogenic2.dmi'
	icon_state = "bodyscanner-open"
	density = TRUE
	anchored = TRUE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	obj_flags = NODECONSTRUCT
	base_icon_state = "bodyscanner-open"
	var/occupied_icon_state = "bodyscanner"
	var/on_store_message = "помещён в криохранилище."
	var/on_store_name = "Система криохранения"
	var/on_enter_occupant_message = "Вас окутывает прохладный воздух. Тело немеет, и ощущения постепенно притупляются."
	var/allow_occupant_types = list(/mob/living/carbon/human)

	var/mob/living/occupant = null       // Person waiting to be despawned.
	/// Suffix added when the current occupant enters.
	var/occupant_name_suffix
	/// Original instance forms, before adding the occupant.
	var/alist/unoccupied_ru_names
	/// Localized name generated for the current occupant, separate from explicit renames.
	var/alist/occupied_ru_names
	// 15 minutes-ish safe period before being despawned.
	var/time_till_despawn = 9000 // This is reduced by 90% if a player manually enters cryo
	var/willing_time_divisor = 10
	var/time_entered = 0          // Used to keep track of the safe period.
	var/syndicate = FALSE // Silent

	var/obj/machinery/computer/cryopod/control_computer
	var/last_no_computer_message = 0

	// These items are preserved when the process() despawn proc occurs.
	var/static/list/preserve_items = list(
		/obj/item/hand_tele,
		/obj/item/card/id/captains_spare,
		/obj/item/aicard,
		/obj/item/mmi,
		/obj/item/paicard,
		/obj/item/gun,
		/obj/item/pinpointer,
		/obj/item/clothing/shoes/magboots,
		/obj/item/areaeditor/blueprints,
		/obj/item/clothing/head/helmet/space,
		/obj/item/clothing/suit/space,
		/obj/item/clothing/suit/armor,
		/obj/item/defibrillator/compact,
		/obj/item/defibrillator/compact/advanced,
		/obj/item/reagent_containers/hypospray/CMO,
		/obj/item/clothing/accessory/medal/gold/captain,
		/obj/item/clothing/gloves/color/black/krav_maga/sec,
		/obj/item/clothing/gloves/color/black/forensics,
		/obj/item/spacepod_equipment/key,
		/obj/item/nullrod,
		/obj/item/key,
		/obj/item/door_remote,
		/obj/item/stamp,
		/obj/item/sensor_device/advanced,
		/obj/item/qm_quest_tablet,
		/obj/item/mod/control,
		/obj/item/autopsy_scanner,
		/obj/item/storage/belt/rapier,
	)
	// These items will NOT be preserved
	var/static/list/do_not_preserve_items = list (
		/obj/item/mmi/robotic_brain
	)

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/machinery/cryopod/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/machinery/cryopod/get_ru_names()
	if(initial(name) != /obj/machinery/cryopod::name)
		return ..()
	return alist(
		NOMINATIVE = "криогенный морозильник",
		GENITIVE = "криогенного морозильника",
		DATIVE = "криогенному морозильнику",
		ACCUSATIVE = "криогенный морозильник",
		INSTRUMENTAL = "криогенным морозильником",
		PREPOSITIONAL = "криогенном морозильнике",
	)

//////
//Syndie cryopod.

/obj/machinery/cryopod/syndie
	icon_state = "cryo_s"
	base_icon_state = "cryo_s-open"
	occupied_icon_state = "cryo_s"
	dir = WEST
	syndicate = TRUE

/obj/machinery/cryopod/offstation
	// Won't announce when used for cryoing.
	syndicate = TRUE

/obj/machinery/cryopod/Initialize(mapload)
	. = ..()
	icon_state = base_icon_state
	set_light(1, 1, COLOR_GREEN)
	find_control_computer()

/obj/machinery/cryopod/update_icon_state()
	icon_state = occupant ? occupied_icon_state : base_icon_state

/obj/machinery/cryopod/proc/find_control_computer(urgent=0)
	var/area/A = get_area(src)
	for(var/obj/machinery/computer/cryopod/C in A.contents)
		control_computer = C
		break

	// Don't send messages unless we *need* the computer, and less than five minutes have passed since last time we messaged
	if(!control_computer && urgent && last_no_computer_message + 5*60*10 < world.time)
		log_and_message_admins("Cryopod in [COORD(src)] could not find control computer!")
		last_no_computer_message = world.time

	return control_computer != null

// So the user can use movement keys to get out of the cryopod
/obj/machinery/cryopod/relaymove(mob/user)
	if(user.incapacitated)
		return FALSE
	go_out()

/obj/machinery/cryopod/proc/check_occupant_allowed(mob/M)
	var/correct_type = 0
	for(var/type in allow_occupant_types)
		if(istype(M, type))
			correct_type = 1
			break

	if(!correct_type) return 0

	return 1

//Lifted from Unity stasis.dm and refactored. ~Zuhayr
/obj/machinery/cryopod/process()
	if(occupant)
		// Eject dead people
		if(occupant.stat == DEAD)
			discard_occupant()
			return

		// Allow a gap between entering the pod and actually despawning.
		if(world.time - time_entered < time_till_despawn)
			return

		if(!occupant.client && occupant.stat<2) //Occupant is living and has no client.
			if(!control_computer)
				if(!find_control_computer(urgent=1))
					return

			despawn_occupant()

/obj/machinery/cryopod/proc/should_preserve_item(obj/item/I)
	for(var/datum/theft_objective/T in control_computer.theft_cache)
		if(istype(I, T.typepath) && T.check_special_completion(I))
			return CRYO_OBJECTIVE
	for(var/T in preserve_items)
		if(istype(I, T) && !(I.type in do_not_preserve_items))
			return CRYO_PRESERVE
	if(is_id_card(I))
		SEND_SIGNAL(I, COMSIG_FREEZE_LINKED_ACCOUNT)
	return CRYO_DESTROY

/obj/machinery/cryopod/proc/handle_contents(obj/item/I)
	if(length(I.contents)) //Make sure we catch anything not handled by qdel() on the items.
		if(should_preserve_item(I) != CRYO_DESTROY) // Don't remove the contents of things that need preservation
			return
		for(var/obj/item/O in I.contents)
			if(istype(O, /obj/item/tank)) //Stop eating pockets, you fuck!
				continue
			handle_contents(O)
			O.forceMove(src)

// This function can not be undone; do not call this unless you are sure
// Also make sure there is a valid control computer
/obj/machinery/cryopod/proc/despawn_occupant()
	//Drop all items into the pod.
	for(var/obj/item/I in occupant)
		occupant.drop_item_ground(I)
		if(QDELETED(I))
			continue
		I.forceMove(src)
		handle_contents(I)

	for(var/obj/machinery/computer/cloning/cloner in SSmachines.get_by_type(/obj/machinery/computer/cloning))
		for(var/datum/dna2/record/R in cloner.records)
			if(occupant.mind == R.mind.resolve())
				cloner.records.Remove(R)

	//Delete all items not on the preservation list.
	occupant.move_to_null_space()
	var/list/items = contents

	for(var/obj/item/I in items)
		if(is_pda(I))
			var/obj/item/pda/P = I
			QDEL_NULL(P.id)
			qdel(P)
			continue
		if(ismodstorage(I))
			var/obj/item/storage/backpack/modstorage/our_storage = I
			our_storage.forceMove(our_storage.source)
			continue

		var/preserve = should_preserve_item(I)
		if(preserve == CRYO_DESTROY)
			qdel(I)
		else if(control_computer?.allow_items)
			control_computer.freeze_item(I, preserve)
		else
			I.forceMove(loc)

	// Log antag special role and objectives
	if(SSticker?.score && occupant.mind?.special_role)
		SSticker.score.save_antag_info(occupant.mind)

	// Find a new sacrifice target if needed, if unable allow summoning
	if(is_sacrifice_target(occupant.mind))
		if(!SSticker.mode.cult_objs.find_new_sacrifice_target())
			SSticker.mode.cult_objs.ready_to_summon()

	// We should track when taipan players get despawned
	if(occupant.mind in GLOB.taipan_players_active)
		GLOB.taipan_players_active -= occupant.mind

	// Update any existing objectives involving this mob.
	if(occupant.mind)
		for(var/datum/objective/O in GLOB.all_objectives)
			if(O.target != occupant.mind)
				continue
			O.on_target_cryo()
		occupant.mind.remove_all_antag_datums()

	if(occupant.mind && occupant.mind.assigned_role)
		// Handle job slot/tater cleanup.
		var/job = occupant.mind.assigned_role

		if(istype(src, /obj/machinery/cryopod/syndie))
			free_taipan_role(job)

		SSjobs.FreeRole(job)

		if(length(occupant.mind.objectives))
			occupant.mind.objectives.Cut()
			occupant.mind.special_role = null

	// Delete them from datacore.

	var/announce_rank = null
	if(length(GLOB.PDA_Manifest))
		GLOB.PDA_Manifest.Cut()
	for(var/datum/data/record/R in GLOB.data_core.medical)
		if(R.fields["name"] == occupant.real_name)
			qdel(R)
	for(var/datum/data/record/T in GLOB.data_core.security)
		if(T.fields["name"] == occupant.real_name)
			qdel(T)
	for(var/datum/data/record/G in GLOB.data_core.general)
		if(G.fields["name"] == occupant.real_name)
			announce_rank = G.fields["rank"]
			qdel(G)

	// Make an announcement and log the person entering storage + their rank
	var/list/crew_member = list()
	crew_member["name"] = occupant.real_name
	if(announce_rank)
		crew_member["rank"] = announce_rank
	else
		crew_member["rank"] = "N/A"

	control_computer.frozen_crew += list(crew_member)

	if(!syndicate)
		var/list/ailist = list()
		for(var/thing in GLOB.ai_list)
			var/mob/living/silicon/ai/AI = thing
			if(AI.stat)
				continue
			ailist += AI
		if(length(ailist))
			var/mob/living/silicon/ai/announcer = pick(ailist)
			if(announce_rank)
				announcer.say(";[issilicon(occupant) ? "Юнит" : "Сотрудник"] [occupant.real_name] ([announce_rank]) [on_store_message]")
			else
				announcer.say(";[issilicon(occupant) ? "Юнит" : "Сотрудник"] [occupant.real_name] [on_store_message]")
		else
			if(announce_rank)
				radio_announce("[issilicon(occupant) ? "Юнит" : "Сотрудник"] [occupant.real_name] ([announce_rank]) [on_store_message]", "[on_store_name]", PUB_FREQ, follow_target_override = src)
			else
				radio_announce("[issilicon(occupant) ? "Юнит" : "Сотрудник"] [occupant.real_name] [on_store_message]", "[on_store_name]", PUB_FREQ, follow_target_override = src)
		visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] с характерным жужжанием и шипением перемещает [occupant.real_name] в хранилище."))

	SEND_SIGNAL(SSshuttle, COMSIG_CRYOPOD_DESPAWN, src, occupant)

	// Ghost and delete the mob.
	if(!occupant.get_ghost(TRUE))
		if(TOO_EARLY_TO_GHOST)
			occupant.ghostize(FALSE) // Players despawned too early may not re-enter the game
		else
			occupant.ghostize(TRUE)

	QDEL_NULL(occupant)
	update_icon(UPDATE_ICON_STATE)
	clear_occupant_name()

/obj/machinery/cryopod/proc/discard_occupant()
	playsound(src, 'sound/machines/buzz-sigh.ogg', HALFWAY_SOUND_VOLUME, use_reverb = TRUE)
	go_out()
	balloon_alert_to_viewers("субъект отклонён")

/obj/machinery/cryopod/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = ..()
	if(grabber.grab_state < GRAB_AGGRESSIVE || !isliving(grabbed_thing))
		return FALSE
	var/mob/living/target = grabbed_thing
	if(occupant)
		to_chat(grabber, span_notice("Хранилище занято."))
		return FALSE
	if(target.stat == DEAD)
		to_chat(grabber, span_notice("Погружать мёртвых в криосон нельзя."))
		return FALSE
	if(target.has_buckled_mobs()) //mob attached to us
		to_chat(grabber, span_warning("Не удастся поместить [target.declent_ru(ACCUSATIVE)] в хранилище: на голове закрепился слайм."))
		return FALSE
	if(!check_occupant_allowed(target))
		return FALSE

	var/willing = null //We don't want to allow people to be forced into despawning.
	time_till_despawn = initial(time_till_despawn)
	if(target.client)
		if(tgui_alert(target, "Желаете отправиться в долговременное криохранение?", "Криосон", list("Да", "Нет")) == "Да")
			if(!target || !grabber || grabber.pulling != target || !grabber.Adjacent(src))
				return FALSE
			willing = willing_time_divisor
	else
		willing = 1

	if(!willing)
		return FALSE

	visible_message("[DECLENT_RU_CAP(grabber, NOMINATIVE)] начина[PLUR_ET_YUT(grabber)] помещать [target.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)].")
	if(!do_after(grabber, 2 SECONDS, target))
		to_chat(grabber, span_notice("Вы прекращаете помещать [target.declent_ru(ACCUSATIVE)] в хранилище."))
		return FALSE

	if(!target || !grabber || grabber.pulling != target || !grabber.Adjacent(src))
		return FALSE

	if(occupant || target.stat == DEAD || target.has_buckled_mobs())
		return FALSE

	add_fingerprint(grabber)
	take_occupant(target, willing)
	return TRUE

/obj/machinery/cryopod/mouse_drop_receive(atom/movable/O, mob/user, params)
	if(O.loc == user) //no you can't pull things out of your ass
		return
	if(user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED)) //are you cuffed, dying, lying, stunned or other
		return
	if(get_dist(user, src) > 1 || get_dist(user, O) > 1 || user.contents.Find(src)) // is the mob anchored, too far away from you, or are you too far away from the source
		return
	if(!ismob(O)) //humans only
		return
	if(!check_occupant_allowed(O))
		return
	if(!ishuman(user) && !isrobot(user)) //No ghosts or mice putting people into the sleeper
		return
	if(user.loc==null) // just in case someone manages to get a closet into the blue light dimension, as unlikely as that seems
		return
	if(!isturf(user.loc) || !isturf(O.loc)) // are you in a container/closet/pod/etc?
		return
	if(occupant)
		to_chat(user, span_boldnotice("Хранилище уже занято!"))
		return

	var/mob/living/L = O
	if(!istype(L) || L.buckled)
		return

	if(L.stat == DEAD)
		to_chat(user, span_notice("Погружать мёртвых в криосон нельзя."))
		return

	if(!L.mind)
		to_chat(user, span_notice("Нельзя отправлять в криосон тех, кто находится в кататонии."))
		return

	if(L.has_buckled_mobs()) //mob attached to us
		to_chat(user, span_warning("Не удастся поместить [L.declent_ru(ACCUSATIVE)] в хранилище: на голове закрепился слайм."))
		return

	INVOKE_ASYNC(src, TYPE_PROC_REF(/obj/machinery/cryopod, put_in), user, L)

/obj/machinery/cryopod/proc/put_in(mob/user, mob/living/L) // need this proc to use INVOKE_ASYNC in other proc. You're not recommended to use that one
	var/willing = null //We don't want to allow people to be forced into despawning.
	time_till_despawn = initial(time_till_despawn)

	if(L.client)
		if(tgui_alert(L, "Желаете погрузиться в криосон?", "Криосон", list("Да", "Нет")) == "Да")
			if(!L)
				return
			willing = willing_time_divisor
	else
		willing = 1

	if(willing)
		if(!Adjacent(L) && !Adjacent(user))
			to_chat(user, span_boldnotice("Вы слишком далеко от хранилища."))
			return
		if(L == user)
			visible_message("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] забираться в [declent_ru(ACCUSATIVE)].")
		else
			visible_message("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] помещать [L.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)].")
		if(do_after(user, 2 SECONDS, L))
			if(!L)
				return
			if(occupant)
				to_chat(user, span_boldnotice("Хранилище занято."))
				return
			take_occupant(L, willing)
		else
			to_chat(user, span_notice("Вы прекращаете [L == user ? "забираться в хранилище." : "помещать [L.declent_ru(ACCUSATIVE)] в хранилище."]"))

/obj/machinery/cryopod/proc/take_occupant(mob/living/carbon/E, willing_factor = 1)
	if(occupant)
		return
	if(!E)
		return
	E.forceMove(src)
	time_till_despawn = initial(time_till_despawn) / willing_factor
	to_chat(E, span_notice("[on_enter_occupant_message]"))
	to_chat(E, span_boldnotice("Если вы сейчас станете призраком, выйдете из игры или закроете клиент, ваш персонаж вскоре будет окончательно удалён из текущего раунда."))
	occupant = E
	update_icon(UPDATE_ICON_STATE)
	var/datum/component/label/tag = GetComponent(/datum/component/label)
	if(tag)
		tag.remove_label()
	occupant_name_suffix = " ([occupant.name])"
	var/alist/names = ru_names || get_ru_names_cached()
	unoccupied_ru_names = ru_names
	if(length(names))
		ru_names = names.Copy()
		for(var/case_id in NOMINATIVE to PREPOSITIONAL)
			if(ru_names[case_id])
				ru_names[case_id] += occupant_name_suffix
		occupied_ru_names = ru_names
	name += occupant_name_suffix
	if(tag)
		tag.apply_label()
	time_entered = world.time
	if(findtext("[E.key]","@",1,2))
		var/FT = replacetext(E.key, "@", "")
		for(var/mob/dead/observer/Gh in GLOB.respawnable_list) //this may not be foolproof but it seemed like a better option than 'in world'
			if(Gh.key == FT)
				if(Gh.client && Gh.client.holder) //just in case someone has a byond name with @ at the start, which I don't think is even possible but whatever
					to_chat(Gh, "<span style='color: #800080;font-weight: bold;font-size:4;'>Warning: Your body has entered cryostorage.</span>")
	log_admin(span_notice("[key_name_log(E)] entered a stasis pod."))
	message_admins("[key_name_admin(E)] entered a stasis pod. [ADMIN_JMP(src)]")
	add_fingerprint(E)

/obj/machinery/cryopod/proc/go_out()
	if(!occupant)
		return

	occupant.forceMove(get_turf(src))
	occupant = null
	update_icon(UPDATE_ICON_STATE)
	clear_occupant_name()

/// Remove the label first so changing the occupant cannot affect its text or cached original forms.
/obj/machinery/cryopod/proc/clear_occupant_name()
	var/datum/component/label/tag = GetComponent(/datum/component/label)
	if(tag)
		tag.remove_label()

	if(occupant_name_suffix)
		name = strip_occupant_suffix(name)
		if(ru_names == occupied_ru_names)
			ru_names = unoccupied_ru_names
		else if(length(ru_names))
			ru_names = ru_names.Copy()
			for(var/case_id in NOMINATIVE to PREPOSITIONAL)
				if(ru_names[case_id])
					ru_names[case_id] = strip_occupant_suffix(ru_names[case_id])
	else
		name = initial(name)

	occupant_name_suffix = null
	unoccupied_ru_names = null
	occupied_ru_names = null
	if(tag)
		tag.apply_label()

/// Only remove our trailing suffix, never a matching substring inside another name.
/obj/machinery/cryopod/proc/strip_occupant_suffix(current_name)
	var/suffix_start = length(current_name) - length(occupant_name_suffix) + 1
	if(suffix_start > 0 && copytext(current_name, suffix_start) == occupant_name_suffix)
		return copytext(current_name, 1, suffix_start)
	return current_name

//Attacks/effects.
/obj/machinery/cryopod/blob_act()
	return //Sorta gamey, but we don't really want these to be destroyed.

/obj/machinery/computer/cryopod/robot
	name = "robotic storage console"
	desc = "Интерфейс управления системой контроля за робо-хранилищем."
	icon = 'icons/obj/machines/robot_storage.dmi'
	icon_state = "console"
	circuit = /obj/item/circuitboard/robotstoragecontrol

	storage_type = "cyborgs"
	storage_name = "Robotic Storage Control"
	allow_items = 0

/obj/machinery/computer/cryopod/robot/get_ru_names()
	return alist(
		NOMINATIVE = "консоль робохранилища",
		GENITIVE = "консоли робохранилища",
		DATIVE = "консоли робохранилища",
		ACCUSATIVE = "консоль робохранилища",
		INSTRUMENTAL = "консолью робохранилища",
		PREPOSITIONAL = "консоли робохранилища",
	)

/obj/machinery/cryopod/robot
	name = "robotic storage unit"
	gender = NEUTER
	desc = "Капсула для хранения роботов."
	icon = 'icons/obj/machines/robot_storage.dmi'
	icon_state = "pod_0"
	base_icon_state = "pod_0"
	occupied_icon_state = "pod_1"
	on_store_message = "помещён в робохранилище."
	on_store_name = "Система робохранилища"
	on_enter_occupant_message = "Хранилище передаёт вам сигнал перехода в спящий режим. Ваши системы отключаются, и вы переходите в режим низкого энергопотребления."
	allow_occupant_types = list(/mob/living/silicon/robot)

/obj/machinery/cryopod/robot/get_ru_names()
	return alist(
		NOMINATIVE = "робохранилище",
		GENITIVE = "робохранилища",
		DATIVE = "робохранилищу",
		ACCUSATIVE = "робохранилище",
		INSTRUMENTAL = "робохранилищем",
		PREPOSITIONAL = "робохранилище",
	)

/obj/machinery/cryopod/robot/despawn_occupant()
	var/mob/living/silicon/robot/R = occupant
	if(!istype(R))
		return ..()
	if(R.shell)
		discard_occupant()
		return ..()

	R.contents -= R.mmi
	qdel(R.mmi)
	for(var/obj/item/I in R.module) // the tools the borg has; metal, glass, guns etc
		for(var/obj/item/O in I) // the things inside the tools, if anything; mainly for janiborg trash bags
			O.loc = R
		qdel(I)
	if(R.module)
		R.module.remove_subsystems_and_actions(R)
		qdel(R.module)

	return ..()

/proc/cryo_ssd(mob/living/carbon/person_to_cryo)
	if(istype(person_to_cryo.loc, /obj/machinery/cryopod))
		return 0
	if(isobj(person_to_cryo.loc))
		var/obj/O = person_to_cryo.loc
		O.force_eject_occupant(person_to_cryo)
	var/list/free_cryopods = list()
	var/list/free_syndie_cryopods = list()
	for(var/obj/machinery/cryopod/P in SSmachines.get_by_type(/obj/machinery/cryopod))
		if(!P.occupant && istype(get_area(P), /area/syndicate/unpowered/syndicate_space_base) && istype(P, /obj/machinery/cryopod/syndie))
			free_syndie_cryopods += P
		else if(!P.occupant && istype(get_area(P), /area/station/commons/sleep))
			free_cryopods += P
	var/obj/machinery/cryopod/target_cryopod = null
	if(length(free_cryopods))
		if(person_to_cryo.find_taipan_hud_number_by_job()) //Если вернёт хоть что то значит тайпановец. Иначе вернёт null
			target_cryopod = safepick(free_syndie_cryopods)
		else
			target_cryopod = safepick(free_cryopods)
		if(target_cryopod.check_occupant_allowed(person_to_cryo))
			var/turf/T = get_turf(person_to_cryo)
			var/obj/effect/portal/SP = new /obj/effect/portal(T, null, null, 4 SECONDS, null, FALSE)
			SP.name = "NT SSD Teleportation Portal"
			target_cryopod.take_occupant(person_to_cryo, 1)
			return 1
	return 0

/proc/force_cryo_human(mob/living/carbon/person_to_cryo)
	if(!istype(person_to_cryo))
		return
	if(!istype(person_to_cryo.loc, /obj/machinery/cryopod))
		cryo_ssd(person_to_cryo)
	if(istype(person_to_cryo.loc, /obj/machinery/cryopod))
		var/obj/machinery/cryopod/P = person_to_cryo.loc
		P.despawn_occupant()

#undef CRYO_DESTROY
#undef CRYO_PRESERVE
#undef CRYO_OBJECTIVE
