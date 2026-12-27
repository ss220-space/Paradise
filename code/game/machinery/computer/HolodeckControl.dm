/obj/machinery/computer/HolodeckControl
	name = "holodeck control computer"
	desc = "Компьютер, используемый для управления ближайшей голопалубой."
	icon_keyboard = "tech_key"
	icon_screen = "holocontrol"
	var/area/linkedholodeck = null
	var/area/target = null
	var/active = 0
	var/list/holographic_items = list()
	var/damaged = 0
	var/last_change = 0

	light_color = LIGHT_COLOR_CYAN

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/machinery/computer/HolodeckControl/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/machinery/computer/HolodeckControl/get_ru_names()
	return alist(
		NOMINATIVE = "компьютер управления голопалубой",
		GENITIVE = "компьютера управления голопалубой",
		DATIVE = "компьютеру управления голопалубой",
		ACCUSATIVE = "компьютер управления голопалубой",
		INSTRUMENTAL = "компьютером управления голопалубой",
		PREPOSITIONAL = "компьютере управления голопалубой",
	)

/obj/machinery/computer/HolodeckControl/attack_ai(mob/user as mob)
	return attack_hand(user)

/obj/machinery/computer/HolodeckControl/attack_hand(mob/user as mob)
	if(..())
		return 1

	user.set_machine(src)
	var/dat = ""

	dat += "<b>Holodeck Control System</b><br>"
	dat += "<hr>Current Loaded Programs:<br>"

	dat += "<a href='byond://?src=[UID()];emptycourt=1'>((Empty Court))</a><br>"
	dat += "<a href='byond://?src=[UID()];boxingcourt=1'>((Boxing Court))</a><br>"
	dat += "<a href='byond://?src=[UID()];basketball=1'>((Basketball Court))</br><br>"
	dat += "<a href='byond://?src=[UID()];thunderdomecourt=1'>((Thunderdome Court))</a><br>"
	dat += "<a href='byond://?src=[UID()];beach=1'>((Beach))</a><br>"
	dat += "<a href='byond://?src=[UID()];desert=1'>((Desert))</a><br>"
	dat += "<a href='byond://?src=[UID()];space=1'>((Space))</a><br>"
	dat += "<a href='byond://?src=[UID()];picnicarea=1'>((Picnic Area))</a><br>"
	dat += "<a href='byond://?src=[UID()];snowfield=1'>((Snow Field))</a><br>"
	dat += "<a href='byond://?src=[UID()];theatre=1'>((Theatre))</a><br>"
	dat += "<a href='byond://?src=[UID()];meetinghall=1'>((Meeting Hall))</a><br>"
	dat += "<a href='byond://?src=[UID()];knightarena=1'>((Knight Arena))</a><br>"
//		dat += "<a href='byond://?src=[UID()];turnoff=1'>((Shutdown System))</a><br>"

	dat += "Please ensure that only holographic weapons are used in the holodeck if a combat simulation has been loaded.<br>"

	if(obj_flags & EMAGGED)
/*			dat += "<a href='byond://?src=[UID()];burntest=1'>(<span style='color: red;' color=red>Begin Atmospheric Burn Simulation</span>)</a><br>"
		dat += "Ensure the holodeck is empty before testing.<br>"
		dat += "<br>"*/
		dat += "<a href='byond://?src=[UID()];wildlifecarp=1'>(<font color=red>Begin Wildlife Simulation</font>)</a><br>"
		dat += "Ensure the holodeck is empty before testing.<br>"
		dat += "<br>"
		if(issilicon(user))
			dat += "<a href='byond://?src=[UID()];AIoverride=1'>(<font color=green>Re-Enable Safety Protocols?</font>)</a><br>"
		dat += "Safety Protocols are <font color=red> DISABLED </font><br>"
	else
		if(issilicon(user))
			dat += "<a href='byond://?src=[UID()];AIoverride=1'>(<font color=red>Override Safety Protocols?</font>)</a><br>"
		dat += "<br>"
		dat += "Safety Protocols are <font color=green> ENABLED </font><br>"

	var/datum/browser/popup = new(user, "holodeck_computer", name, 400, 500)
	popup.set_content(dat)
	popup.open(TRUE)
	onclose(user, "holodeck_computer")
	return

/obj/machinery/computer/HolodeckControl/Topic(href, href_list)
	if(..())
		return 1

	if(href_list["emptycourt"])
		target = locate(/area/holodeck/source_emptycourt)
		if(target)
			loadProgram(target)

	else if(href_list["boxingcourt"])
		target = locate(/area/holodeck/source_boxingcourt)
		if(target)
			loadProgram(target)

	else if(href_list["basketball"])
		target = locate(/area/holodeck/source_basketball)
		if(target)
			loadProgram(target)

	else if(href_list["thunderdomecourt"])
		target = locate(/area/holodeck/source_thunderdomecourt)
		if(target)
			loadProgram(target)

	else if(href_list["beach"])
		target = locate(/area/holodeck/source_beach)
		if(target)
			loadProgram(target)

	else if(href_list["desert"])
		target = locate(/area/holodeck/source_desert)
		if(target)
			loadProgram(target)

	else if(href_list["space"])
		target = locate(/area/holodeck/source_space)
		if(target)
			loadProgram(target)

	else if(href_list["picnicarea"])
		target = locate(/area/holodeck/source_picnicarea)
		if(target)
			loadProgram(target)

	else if(href_list["snowfield"])
		target = locate(/area/holodeck/source_snowfield)
		if(target)
			loadProgram(target)

	else if(href_list["theatre"])
		target = locate(/area/holodeck/source_theatre)
		if(target)
			loadProgram(target)

	else if(href_list["meetinghall"])
		target = locate(/area/holodeck/source_meetinghall)
		if(target)
			loadProgram(target)

	else if(href_list["knightarena"])
		target = locate(/area/holodeck/source_knightarena)
		if(target)
			loadProgram(target)

	else if(href_list["turnoff"])
		target = locate(/area/holodeck/source_plating)
		if(target)
			loadProgram(target)
/*
	else if(href_list["burntest"])
		if(!emagged)	return
		target = locate(/area/holodeck/source_burntest)
		if(target)
			loadProgram(target)
*/
	else if(href_list["wildlifecarp"])
		if(!(obj_flags & EMAGGED))
			return
		target = locate(/area/holodeck/source_wildlife)
		if(target)
			loadProgram(target)

	else if(href_list["AIoverride"])
		if(!issilicon(usr))	return
		obj_flags ^= EMAGGED
		if(obj_flags & EMAGGED)
			message_admins("[key_name_admin(usr)] overrode the holodeck's safeties")
			add_game_logs("overrode the holodeck's safeties", usr)
		else
			message_admins("[key_name_admin(usr)] restored the holodeck's safeties")
			add_game_logs("restored the holodeck's safeties", usr)

	add_fingerprint(usr)
	updateUsrDialog()
	return

/obj/machinery/computer/HolodeckControl/attackby(obj/item/I, mob/user, params)
	return ATTACK_CHAIN_BLOCKED

/obj/machinery/computer/HolodeckControl/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	playsound(get_turf(src), SFX_SPARKS, 75, TRUE)
	updateUsrDialog()
	if(user)
		to_chat(user, span_warning("Вы многократно увеличиваете мощность проекторов с помощью считывателя и перезаписываете протоколы безопасности."))
		to_chat(user, span_danger("Внимание. Протоколы автоматического отключения и дематериализации повреждены. Пожалуйста, свяжитесь с инженерным отделом \"Нанотрейзен\" и воздержитесь от использования симулятора."))
	return TRUE

/obj/machinery/computer/HolodeckControl/Initialize(mapload)
	. = ..()
	linkedholodeck = locate(/area/holodeck/alphadeck)
	//if(linkedholodeck)
	//	target = locate(/area/holodeck/source_emptycourt)
	//	if(target)
	//		loadProgram(target)

//This could all be done better, but it works for now.
/obj/machinery/computer/HolodeckControl/Destroy()
	emergencyShutdown()
	return ..()

/obj/machinery/computer/HolodeckControl/emp_act(severity)
	emergencyShutdown()
	return ..()

/obj/machinery/computer/HolodeckControl/ex_act(severity, target)
	emergencyShutdown()
	return ..()

/obj/machinery/computer/HolodeckControl/blob_act(obj/structure/blob/B)
	emergencyShutdown()
	return ..()

/obj/machinery/computer/HolodeckControl/process()
	for(var/item in holographic_items) // do this first, to make sure people don't take items out when power is down.
		if(!(get_turf(item) in linkedholodeck))
			derez(item, 0)

	if(!..())
		return

	if(active)
		if(!checkInteg(linkedholodeck))
			damaged = 1
			target = locate(/area/holodeck/source_plating)
			if(target)
				loadProgram(target)
			active = 0
			for(var/mob/M in range(10,src))
				M.show_message("Перегрузка голопалубы!")

			for(var/turf/T in linkedholodeck)
				if(prob(30))
					do_sparks(2, TRUE, T)
				T.ex_act(EXPLODE_LIGHT)
				T.hotspot_expose(1000, 500)

/obj/machinery/computer/HolodeckControl/proc/derez(obj/obj , silent = 1)
	holographic_items.Remove(obj)

	if(obj == null)
		return

	if(isobj(obj))
		var/mob/M = obj.loc
		if(ismob(M))
			M.temporarily_remove_item_from_inventory(obj, force = TRUE) //Holoweapons should always drop.

	if(!silent)
		var/obj/oldobj = obj
		visible_message("[DECLENT_RU_CAP(oldobj, NOMINATIVE)] исчеза[PLUR_ET_YUT(oldobj)]!")
	qdel(obj)

/obj/machinery/computer/HolodeckControl/proc/checkInteg(area/A)
	for(var/turf/T in A)
		if(isspaceturf(T))
			return 0

	return 1

/obj/machinery/computer/HolodeckControl/proc/togglePower(toggleOn = 0)
	if(toggleOn)
		var/area/targetsource = locate(/area/holodeck/source_emptycourt)
		holographic_items = targetsource.copy_contents_to(linkedholodeck)
		active = 1
	else
		for(var/item in holographic_items)
			derez(item)
		var/area/targetsource = locate(/area/holodeck/source_plating)
		targetsource.copy_contents_to(linkedholodeck, TRUE)
		active = 0

/obj/machinery/computer/HolodeckControl/proc/loadProgram(area/A)

	if(world.time < (last_change + 25))
		if(world.time < (last_change + 15))//To prevent super-spam clicking, reduced process size and annoyance -Sieve
			return
		for(var/mob/M in range(3,src))
			M.show_message("<b>ОШИБКА. Повторная калибровка проекционной аппаратуры.</b>")
			last_change = world.time
			return

	last_change = world.time
	active = 1

	for(var/item in holographic_items)
		derez(item)

	for(var/obj/effect/decal/cleanable/blood/B in linkedholodeck)
		qdel(B)

	for(var/mob/living/simple_animal/hostile/carp/holocarp/C in linkedholodeck)
		qdel(C)

	holographic_items = A.copy_contents_to(linkedholodeck, TRUE)

	if(obj_flags & EMAGGED)
		for(var/obj/item/holo/H in linkedholodeck)
			H.damtype = BRUTE

	spawn(30)
		for(var/obj/effect/landmark/L in linkedholodeck)
			if(L.name=="Holocarp Spawn")
				new /mob/living/simple_animal/hostile/carp/holocarp(L.loc)

/obj/machinery/computer/HolodeckControl/proc/emergencyShutdown()
	//Get rid of any items
	for(var/item in holographic_items)
		derez(item)
	//Turn it back to the regular non-holographic room
	target = locate(/area/holodeck/source_plating)
	if(target)
		loadProgram(target)

	var/area/targetsource = locate(/area/holodeck/source_plating)
	targetsource.copy_contents_to(linkedholodeck, TRUE)
	active = 0

// Holographic Items!
/turf/simulated/floor/holofloor/
	icon_state = "plating"
/turf/simulated/floor/holofloor/grass
	name = "Lush Grass"
	icon_state = "grass1"
	floor_tile = /obj/item/stack/tile/grass

/turf/simulated/floor/holofloor/grass/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_icon), UPDATE_ICON_STATE), 0.1 SECONDS)

/turf/simulated/floor/holofloor/grass/update_icon_state()
	if(!(icon_state in list("grass1", "grass2", "grass3", "grass4", "sand")))
		icon_state = "grass[pick("1","2","3","4")]"

/turf/simulated/floor/holofloor/attackby(obj/item/I, mob/user, params)
	return ATTACK_CHAIN_BLOCKED
	// HOLOFLOOR DOES NOT GIVE A FUCK

/turf/simulated/floor/holofloor/space
	name = "\proper space"
	icon = 'icons/turf/space.dmi'
	icon_state = "0"
	plane = PLANE_SPACE

/turf/simulated/floor/holofloor/space/Initialize(mapload)
	icon_state = SPACE_ICON_STATE // so realistic
	. = ..()

/turf/simulated/floor/holofloor/space/get_smooth_underlay_icon(mutable_appearance/underlay_appearance, turf/asking_turf, adjacency_dir)
	underlay_appearance.icon = 'icons/turf/space.dmi'
	underlay_appearance.icon_state = SPACE_ICON_STATE
	SET_PLANE(underlay_appearance, PLANE_SPACE, src)
	return TRUE

/turf/simulated/floor/holofloor/burn_mix_floor
	name = "Burn-Mix Floor"
	icon_state = "engine"
	initial_gas_mix = BURNMIX_ATMOS

/obj/structure/table/holotable/has_prints()
	return FALSE

/obj/structure/table/holotable
	obj_flags = NODECONSTRUCT

/obj/structure/table/holotable/wood
	name = "wooden table"
	desc = "A square piece of wood standing on four wooden legs. It can not move."
	icon = 'icons/obj/smooth_structures/wood_table.dmi'
	icon_state = "wood_table"
	base_icon_state = "wood_table"
	canSmoothWith = SMOOTH_GROUP_WOOD_TABLES

/obj/structure/chair/stool/holostool/has_prints()
	return FALSE

/obj/structure/chair/stool/holostool
	obj_flags = NODECONSTRUCT
	item_chair = null

/obj/item/clothing/gloves/boxing/hologlove

/obj/structure/holowindow/has_prints()
	return FALSE

/obj/structure/holowindow
	name = "reinforced window"
	icon_state = "rwindow"
	desc = "A window."
	density = TRUE
	layer = 3.2//Just above doors
	pressure_resistance = 4*ONE_ATMOSPHERE
	anchored = TRUE
	flags = ON_BORDER

/obj/structure/rack/holorack/has_prints()
	return FALSE

/obj/structure/rack/holorack
	obj_flags = NODECONSTRUCT

/obj/item/holo
	damtype = STAMINA

/obj/item/holo/claymore
	name = "claymore"
	desc = "What are you standing around staring at this for? Get to killing!"
	icon_state = "claymore"
	item_state = "claymore"
	hitsound = 'sound/weapons/bladeslice.ogg'
	force = 40
	throwforce = 10
	w_class = WEIGHT_CLASS_BULKY
	attack_verb = list("атаковал", "полоснул", "уколол", "поранил", "порезал")

/obj/item/holo/claymore/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.5, _parryable_attack_types = NON_PROJECTILE_ATTACKS)

/obj/item/holo/claymore/blue
	icon_state = "claymoreblue"
	item_state = "claymoreblue"

/obj/item/holo/claymore/red
	icon_state = "claymorered"
	item_state = "claymorered"

/obj/item/holo/esword
	name = "Holographic Energy Sword"
	desc = "This looks like a real energy sword!"
	icon_state = "sword0"
	hitsound = SFX_SWING_HIT
	force = 3.0
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	armour_penetration = 50

/obj/item/holo/esword/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.5, _parryable_attack_types = NON_PROJECTILE_ATTACKS, _requires_activation = TRUE)

/obj/item/holo/esword/green/Initialize(mapload)
	. = ..()
	item_color = "green"

/obj/item/holo/esword/red/Initialize(mapload)
	. = ..()
	item_color = "red"

/obj/item/holo/esword/Initialize(mapload)
	. = ..()
	item_color = pick("red","blue","green","purple")

/obj/item/holo/esword/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
		return ..()
	return HIT_RESULT_FAILED

/obj/item/holo/esword/update_icon_state()
	icon_state = HAS_TRAIT(src, TRAIT_ITEM_ACTIVE) ? "sword[item_color]" : "sword0"

/obj/item/holo/esword/attack_self(mob/living/user)
	if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
		ADD_TRAIT(src, TRAIT_ITEM_ACTIVE, GENERIC_TRAIT)
		force = 30
		hitsound = 'sound/weapons/blade1.ogg'
		w_class = WEIGHT_CLASS_BULKY
		playsound(user, 'sound/weapons/saberon.ogg', 20, TRUE)
		to_chat(user, span_notice("[src] is now active."))
	else
		REMOVE_TRAIT(src, TRAIT_ITEM_ACTIVE, GENERIC_TRAIT)
		force = 3
		hitsound = SFX_SWING_HIT
		w_class = WEIGHT_CLASS_SMALL
		playsound(user, 'sound/weapons/saberoff.ogg', 20, TRUE)
		to_chat(user, span_notice("[src] can now be concealed."))
	update_icon(UPDATE_ICON_STATE)
	user.update_held_items()
	add_fingerprint(user)
	return

//BASKETBALL OBJECTS
/obj/item/beach_ball/holoball
	icon = 'icons/obj/basketball.dmi'
	icon_state = "basketball"
	name = "basketball"
	item_state = "basketball"
	gender = MALE
	desc = "Ваш шанс блистать на космической баскетбольной площадке."
	w_class = WEIGHT_CLASS_BULKY //Stops people from hiding it in their bags/pockets

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/item/beach_ball/holoball/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Delegate differently named variants to inherited declensions instead of forcing this fixed name.
/obj/item/beach_ball/holoball/get_ru_names()
	if(initial(name) != /obj/item/beach_ball/holoball::name)
		return ..()
	return alist(
		NOMINATIVE = "баскетбольный мяч",
		GENITIVE = "баскетбольного мяча",
		DATIVE = "баскетбольному мячу",
		ACCUSATIVE = "баскетбольный мяч",
		INSTRUMENTAL = "баскетбольным мячом",
		PREPOSITIONAL = "баскетбольном мяче",
	)

/obj/item/beach_ball/holoball/baseball
	icon_state = "baseball"
	name = "baseball"
	item_state = "baseball"
	desc = "Пора на бейсбол!"

/obj/item/beach_ball/holoball/baseball/get_ru_names()
	return alist(
		NOMINATIVE = "бейсбольный мяч",
		GENITIVE = "бейсбольного мяча",
		DATIVE = "бейсбольному мячу",
		ACCUSATIVE = "бейсбольный мяч",
		INSTRUMENTAL = "бейсбольным мячом",
		PREPOSITIONAL = "бейсбольном мяче",
	)

/obj/structure/holohoop
	name = "basketball hoop"
	desc = "Бум-шакалака!"
	icon = 'icons/obj/basketball.dmi'
	icon_state = "hoop"
	anchored = TRUE
	density = TRUE
	pass_flags_self = LETPASSTHROW
	damage_deflection = 7	// You can't just break it with da foking glass ashtray.

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/structure/holohoop/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/structure/holohoop/get_ru_names()
	return alist(
		NOMINATIVE = "баскетбольное кольцо",
		GENITIVE = "баскетбольного кольца",
		DATIVE = "баскетбольному кольцу",
		ACCUSATIVE = "баскетбольное кольцо",
		INSTRUMENTAL = "баскетбольным кольцом",
		PREPOSITIONAL = "баскетбольном кольце",
	)

/obj/structure/holohoop/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = ..()

	if(!isliving(grabbed_thing))
		return FALSE

	if(grabber.grab_state < GRAB_NECK)
		to_chat(grabber, span_warning("Для этого нужно покрепче схватить цель!"))
		return FALSE

	var/mob/living/target = grabbed_thing

	visible_message(span_warning("[DECLENT_RU_CAP(grabber, NOMINATIVE)] забрасыва[PLUR_ET_YUT(grabber)] [target.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]!"))
	target.forceMove(get_turf(src))
	target.Weaken(10 SECONDS)
	return TRUE

/obj/structure/holohoop/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)	// Players may use (DISARM|GRAB) intent for pushing each other.
		return ..()

	if(user.drop_transfer_item_to_loc(I, get_turf(src)))
		visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] забрасыва[PLUR_ET_YUT(user)] [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]!"))

	return ATTACK_CHAIN_BLOCKED

/obj/structure/holohoop/CanAllowThrough(atom/movable/mover, border_dir)
	if(!isitem(mover) || isprojectile(mover))
		return ..()
	var/mob/thrower_mob_resolved = mover.throwing.get_thrower()
	if((mover.throwing && mover.throwing.thrower && HAS_TRAIT(thrower_mob_resolved, TRAIT_BADASS)) || prob(50))
		mover.forceMove(get_turf(src))
		visible_message(span_notice("Вжух! [mover.declent_ru(NOMINATIVE)] приземляется в [declent_ru(ACCUSATIVE)]."))

	else
		visible_message(span_alert("[mover.declent_ru(NOMINATIVE)] отскакивает от края [declent_ru(GENITIVE)]!"))

	return FALSE

/obj/structure/holohoop/has_prints()
	return FALSE

/obj/structure/holohoop/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(!isitem(mover) || isprojectile(mover) || !mover.throwing || mover.pass_flags == PASSEVERYTHING)
		return

	if(prob(50))
		visible_message(span_alert("[mover.declent_ru(NOMINATIVE)] отскакивает от края [declent_ru(GENITIVE)]!"))
		return FALSE

	mover.forceMove(loc)
	visible_message(span_notice("Вжух! [mover.declent_ru(NOMINATIVE)] приземляется в [declent_ru(ACCUSATIVE)]."))
	return FALSE

/obj/structure/holohoop/hitby(atom/movable/AM, skipcatch, hitpush, blocked, datum/thrownthing/throwingdatum)
	if(!isitem(AM) || isprojectile(AM))
		return ..()

	var/mob/thrower_mob_resolved = throwingdatum.get_thrower()
	if(prob(50) && (!throwingdatum || !throwingdatum.thrower || !HAS_TRAIT(thrower_mob_resolved, TRAIT_BADASS)))
		visible_message(span_danger("[AM.declent_ru(NOMINATIVE)] отскакивает от края [declent_ru(GENITIVE)]!"))
		return ..()

	AM.forceMove(get_turf(src))
	visible_message(span_warning("Вжух! [AM.declent_ru(NOMINATIVE)] приземляется в [declent_ru(ACCUSATIVE)]."))
	SEND_SIGNAL(src, COMSIG_ATOM_HITBY, AM, skipcatch, hitpush, blocked, throwingdatum)
	return

/obj/machinery/readybutton
	name = "Ready Declaration Device"
	desc = "This device is used to declare ready. If all devices in an area are ready, the event will begin!"
	icon = 'icons/obj/machines/monitors.dmi'
	icon_state = "auth_off"
	var/ready = 0
	var/area/currentarea = null
	var/eventstarted = 0

	anchored = TRUE
	idle_power_usage = 2
	active_power_usage = 6
	power_channel = ENVIRON

/obj/machinery/readybutton/attack_ai(mob/user as mob)
	to_chat(user, "The station AI is not to interact with these devices.")
	return

/obj/machinery/readybutton/attackby(obj/item/I, mob/user, params)
	add_fingerprint(user)
	to_chat(user, "The device is a solid button, there's nothing you can do with it!")
	return ATTACK_CHAIN_BLOCKED

/obj/machinery/readybutton/attack_hand(mob/user as mob)
	if(user.stat || stat & (BROKEN))
		to_chat(user, "This device is not functioning.")
		return

	currentarea = get_area(src.loc)
	if(!currentarea)
		qdel(src)

	if(eventstarted)
		to_chat(usr, "The event has already begun!")
		return

	add_fingerprint(user)
	ready = !ready

	update_icon(UPDATE_ICON_STATE)

	var/numbuttons = 0
	var/numready = 0
	for(var/obj/machinery/readybutton/button in currentarea.machinery_cache)
		numbuttons++
		if(button.ready)
			numready++

	if(numbuttons == numready)
		begin_event()

/obj/machinery/readybutton/update_icon_state()
	icon_state = ready ? "auth_on" : "auth_off"

/obj/machinery/readybutton/proc/begin_event()
	eventstarted = 1

	for(var/obj/structure/holowindow/W in currentarea)
		qdel(W)

	for(var/mob/M in currentarea)
		to_chat(M, "FIGHT!")
