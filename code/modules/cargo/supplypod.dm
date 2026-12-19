//The "pod_landingzone" temp visual is created by anything that "launches" a supplypod. This is what animates the pod and makes the pod forcemove to the station.
//------------------------------------SUPPLY POD-------------------------------------//
/obj/structure/closet/supplypod
	flags = NONE
	name = "supply pod" //Names and descriptions are normally created with the setStyle() proc during initialization, but we have these default values here as a failsafe
	desc = "Капсула снабжения \"Нанотрейзен\"."
	gender = FEMALE
	icon = 'icons/obj/supplypods.dmi'
	icon_state = "pod" //This is a common base sprite shared by a number of pods
	pixel_x = SUPPLYPOD_X_OFFSET //2x2 sprite
	layer = BELOW_OBJ_LAYER //So that the crate inside doesn't appear underneath
	can_weld_shut = FALSE
	armor = list(MELEE = 30, BULLET = 50, LASER = 50, ENERGY = 100, BOMB = 100, BIO = 0, FIRE = 100, ACID = 80)
	anchored = TRUE //So it cant slide around after landing
	density = FALSE
	ignore_shoves = TRUE
	no_throw_opens = TRUE
	anchorable = FALSE
	///List of bitflags for supply pods, see: code\__DEFINES\obj_flags.dm
	var/pod_flags = NONE

	//*****NOTE*****: Many of these comments are similarly described in centcom_podlauncher.dm. If you change them here, please consider doing so in the centcom podlauncher code as well!
	var/adminNamed = FALSE //Determines whether or not the pod has been named by an admin. If true, the pod's name will not get overridden when the style of the pod changes (changing the style of the pod normally also changes the name+desc)
	var/bluespace = FALSE //If true, the pod deletes (in a shower of sparks) after landing
	var/delays = list(POD_TRANSIT = 30, POD_FALLING = 4, POD_OPENING = 30, POD_LEAVING = 30)
	var/reverse_delays = list(POD_TRANSIT = 30, POD_FALLING = 4, POD_OPENING = 30, POD_LEAVING = 30)
	var/custom_rev_delay = FALSE
	var/damage = 0 //Damage that occurs to any mob under the pod when it lands.
	var/effectStun = FALSE //If true, stuns anyone under the pod when it launches until it lands, forcing them to get hit by the pod. Devilish!
	var/effectLimb = FALSE //If true, pops off a limb (if applicable) from anyone caught under the pod when it lands
	var/effectOrgans = FALSE //If true, yeets out every limb and organ from anyone caught under the pod when it lands
	var/effectGib = FALSE //If true, anyone under the pod will be gibbed when it lands
	var/effectStealth = FALSE //If true, a target icon isn't displayed on the turf where the pod will land
	var/effectQuiet = FALSE //The female sniper. If true, the pod makes no noise (including related explosions, opening sounds, etc)
	var/effectMissile = FALSE //If true, the pod deletes the second it lands. If you give it an explosion, it will act like a missile exploding as it hits the ground
	var/effectCircle = FALSE //If true, allows the pod to come in at any angle. Bit of a weird feature but whatever its here
	var/datum/pod_style/style = /datum/pod_style //Style is a variable that keeps track of what the pod is supposed to look like. Only stores a path, type is set for ease of var access
	var/reversing = FALSE //If true, the pod will not send any items. Instead, after opening, it will close again (picking up items/mobs) and fly back to centcom
	var/list/reverse_dropoff_coords //Turf that the reverse pod will drop off its newly-acquired cargo to
	var/fallingSoundLength = 11
	var/fallingSound = 'sound/weapons/mortar_long_whistle.ogg'//Admin sound to play before the pod lands
	var/landingSound //Admin sound to play when the pod lands
	var/openingSound //Admin sound to play when the pod opens
	var/leavingSound //Admin sound to play when the pod leaves
	var/soundVolume = 80 //Volume to play sounds at. Ignores the cap
	var/list/explosionSize = list(0,0,2,3)
	var/ignore_explosion_cap = FALSE
	var/stay_after_drop = FALSE
	var/specialised = FALSE // It's not a general use pod for cargo/admin use
	var/rubble_type //Rubble effect associated with this supplypod
	var/decal = "default" //What kind of extra decals we add to the pod to make it look nice
	var/door = "pod_door"
	var/fin_mask = "topfin"
	var/obj/effect/supplypod_rubble/rubble
	var/obj/effect/engineglow/glow_effect
	var/effectShrapnel = FALSE
	var/shrapnel_type = /obj/projectile/shrapnel
	var/shrapnel_magnitude = 3
	var/list/reverse_option_list = list(MOB_OPTION=FALSE, UNANCHORED_OPTION=FALSE, ANCHORED_OPTION=FALSE, MECHA_OPTION=FALSE)

/obj/structure/closet/supplypod/get_ru_names()
	return alist(
		NOMINATIVE = "капсула снабжения",
		GENITIVE = "капсулы снабжения",
		DATIVE = "капсуле снабжения",
		ACCUSATIVE = "капсулу снабжения",
		INSTRUMENTAL = "капсулой снабжения",
		PREPOSITIONAL = "капсуле снабжения",
	)

/obj/structure/closet/supplypod/bluespacepod
	style = /datum/pod_style/advanced
	bluespace = TRUE
	explosionSize = list(0, 0, 1, 2)

/obj/structure/closet/supplypod/bluespacepod/airdrop
	style = /datum/pod_style/seethrough
	explosionSize = list(0, 0, 0, 0)
	delays = list(POD_TRANSIT = 30 SECONDS, POD_FALLING = 10 SECONDS, POD_OPENING = 1 SECONDS, POD_LEAVING = 0)

/obj/structure/closet/supplypod/bluespacepod/airdrop_guard
	style = /datum/pod_style/syndicate
	explosionSize = list(0, 0, 0, 0)
	delays = list(POD_TRANSIT = 30 SECONDS, POD_FALLING = 10 SECONDS, POD_OPENING = 1 SECONDS, POD_LEAVING = 0)

//type used for one drop spawning items. doesn't have a style as style is set by the helper that creates this
/obj/structure/closet/supplypod/podspawn
	bluespace = TRUE
	explosionSize = list(0,0,0,0)

/obj/structure/closet/supplypod/podspawn/deathmatch
	desc = "Десантная капсула в кроваво-красном стиле."
	specialised = TRUE

/obj/structure/closet/supplypod/podspawn/deathmatch/preOpen()
	for(var/mob/living/critter in contents)
		critter.faction = list("hostile") //No infighting, but also KILL!!
	return ..()

/obj/structure/closet/supplypod/extractionpod
	name = "Syndicate Extraction Pod"
	desc = "Специализированная капсула кроваво-красного цвета для эвакуации ценных целей из зон активных задач. <b>Для правильной доставки цель должна быть помещена в капсулу вручную.</b>"
	specialised = TRUE
	style = /datum/pod_style/contractor
	bluespace = TRUE
	explosionSize = list(0, 0, 1, 0)
	effectLimb = TRUE
	damage = 70
	delays = list(POD_TRANSIT = 25, POD_FALLING = 4, POD_OPENING = 30, POD_LEAVING = 30)
	reversing = TRUE
	stay_after_drop = TRUE
	leavingSound = 'sound/effects/podwoosh.ogg'
	reverse_option_list = list(MOB_OPTION = FALSE, UNANCHORED_OPTION = FALSE, ANCHORED_OPTION = FALSE, MECHA_OPTION = FALSE)

/obj/structure/closet/supplypod/extractionpod/get_ru_names()
	return alist(
		NOMINATIVE = "капсула эвакуации \"Синдиката\"",
		GENITIVE = "капсулы эвакуации \"Синдиката\"",
		DATIVE = "капсуле эвакуации \"Синдиката\"",
		ACCUSATIVE = "капсулу эвакуации \"Синдиката\"",
		INSTRUMENTAL = "капсулой эвакуации \"Синдиката\"",
		PREPOSITIONAL = "капсуле эвакуации \"Синдиката\"",
	)

/obj/structure/closet/supplypod/centcompod
	style = /datum/pod_style/centcom
	bluespace = TRUE
	ignore_explosion_cap = TRUE
	explosionSize = list(0,0,0,0)
	delays = list(POD_TRANSIT = 5 SECONDS, POD_FALLING = 1 SECONDS, POD_OPENING = 30, POD_LEAVING = 30)
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

/obj/structure/closet/supplypod/centcompod/sisyphus
	delays = list(POD_TRANSIT = 0, POD_FALLING = 0, POD_OPENING = 0, POD_LEAVING = 0.2)
	reverse_delays = list(POD_TRANSIT = 0, POD_FALLING = 1.5 SECONDS, POD_OPENING = 0.6 SECONDS, POD_LEAVING = 0)
	custom_rev_delay = TRUE
	effectStealth = TRUE
	reversing = TRUE
	reverse_option_list = list(
		MOB_OPTION = TRUE,
		UNANCHORED_OPTION = FALSE,
		ANCHORED_OPTION = FALSE,
		MECHA_OPTION = TRUE,
	)

/obj/structure/closet/supplypod/centcompod/prison_warp
	delays = list(POD_TRANSIT = 1 SECONDS, POD_FALLING = 1 SECONDS, POD_OPENING = 0, POD_LEAVING = 0.2)
	reverse_delays = list(POD_TRANSIT = 10 SECONDS, POD_FALLING = 1.5 SECONDS, POD_OPENING = 0.6 SECONDS, POD_LEAVING = 0)
	custom_rev_delay = TRUE
	effectStealth = TRUE
	effectStun = TRUE
	reversing = TRUE
	reverse_option_list = list(
		MOB_OPTION = TRUE,
		UNANCHORED_OPTION = FALSE,
		ANCHORED_OPTION = FALSE,
		MECHA_OPTION = TRUE,
	)
	var/mob/target
	var/security = FALSE

/obj/structure/closet/supplypod/centcompod/prison_warp/close(atom/movable/holder)
	target.forceMove(get_turf(src))
	. = ..()

/obj/structure/closet/supplypod/centcompod/prison_warp/insertion_allowed(atom/to_insert)
	return to_insert == target

/obj/structure/closet/supplypod/centcompod/prison_warp/handleReturnAfterDeparting(atom/movable/holder)
	. = ..()
	if(security)
		to_chat(target, span_warning("Вас перевели на тюремную станцию!"))
		return ..()
	GLOB.prisonwarped += target
	var/obj/structure/closet/secure_closet/brig/locker = new /obj/structure/closet/secure_closet/brig(holder)
	locker.opened = FALSE
	locker.locked = TRUE

	for(var/obj/item/item in target)
		target.drop_transfer_item_to_loc(item, locker)
	target.update_icons()

	if(ishuman(target))
		var/mob/living/carbon/human/prisoner = target

		if(isplasmaman(prisoner))
			prisoner.equipOutfit(/datum/outfit/prisoner/plasmamen)
		else if(isvox(prisoner) || isvoxarmalis(prisoner))
			prisoner.equipOutfit(/datum/outfit/prisoner/vox)
		else
			prisoner.equipOutfit(/datum/outfit/prisoner)

	to_chat(target, span_warning("Вы были этапированы на тюремную станцию!"))

/obj/structure/closet/supplypod/back_to_station
	name = "blood-red supply pod"
	desc = "Устрашающая капсула снабжения, покрытая кроваво-красными отметинами."
	bluespace = TRUE
	explosionSize = list(0, 0, 1, 0)
	effectGib = TRUE
	delays = list(POD_TRANSIT = 0, POD_FALLING = 4, POD_OPENING = 1 SECONDS, POD_LEAVING = 0)
	style = /datum/pod_style/syndicate
	specialised = TRUE

/obj/structure/closet/supplypod/back_to_station/get_ru_names()
	return alist(
		NOMINATIVE = "кроваво-красная капсула снабжения",
		GENITIVE = "кроваво-красной капсулы снабжения",
		DATIVE = "кроваво-красной капсуле снабжения",
		ACCUSATIVE = "кроваво-красную капсулу снабжения",
		INSTRUMENTAL = "кроваво-красной капсулой снабжения",
		PREPOSITIONAL = "кроваво-красной капсуле снабжения",
	)

/obj/structure/closet/supplypod/deadmatch_missile
	name = "cruise missile"
	desc = "Огромная ракета, вероятно, запущенная из какой-то далёкой ракетной шахты в дальнем космосе."
	style = /datum/pod_style/missile/syndicate
	explosionSize = list(0, 1, 2, 2)
	effectShrapnel = TRUE
	specialised = TRUE
	delays = list(POD_TRANSIT = 2.6 SECONDS, POD_FALLING = 0.4 SECONDS)
	effectMissile = TRUE

/obj/structure/closet/supplypod/deadmatch_missile/get_ru_names()
	return alist(
		NOMINATIVE = "крылатая ракета",
		GENITIVE = "крылатой ракеты",
		DATIVE = "крылатой ракете",
		ACCUSATIVE = "крылатую ракету",
		INSTRUMENTAL = "крылатой ракете",
		PREPOSITIONAL = "крылатой ракетой",
	)

/obj/structure/closet/supplypod/deadmatch_missile/endgame
	explosionSize = list(80, 100, 120, 0)
	ignore_explosion_cap = TRUE
	delays = list(POD_TRANSIT = 1.5 MINUTES, POD_FALLING = 5 SECONDS)

/obj/structure/closet/supplypod/deadmatch_missile/endgame/Initialize(mapload, customStyle)
	SSsecurity_level.set_level(SEC_LEVEL_DELTA_ROCKET)
	return ..()

/obj/structure/closet/supplypod/deadmatch_missile/endgame/preOpen()
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(nuke_effect), z)
	return ..()

/proc/launch_endgame_missile()
	new /obj/effect/pod_landingzone(pick(GLOB.airdrops_points), new /obj/structure/closet/supplypod/deadmatch_missile/endgame())

/proc/nuke_effect(z)
	for(var/mob/living as anything in GLOB.mob_list)
		var/turf/turf = get_turf(living)

		if(!turf || (turf.z != z) || isnewplayer(living) || istype(living.loc, /obj/structure/closet/secure_closet/freezer))
			continue

		living.ghostize()
		living.dust() //no mercy
		CHECK_TICK

	for(var/core in GLOB.blob_cores)
		var/turf/turf = get_turf(core)

		if(!(turf && (turf.z == z)))
			continue

		qdel(core)
		CHECK_TICK

	GLOB.enter_allowed = 0
	SSticker.mode.station_was_nuked = TRUE
	to_chat(world, span_bold("Станция уничтожена взрывом ядерной ракеты!"))

/obj/structure/closet/supplypod/swarmer
	style = /datum/pod_style/swarmer
	bluespace = TRUE
	explosionSize = list(0, 0, 0, 0)
	delays = list(POD_TRANSIT = 0 SECONDS, POD_FALLING = 10 SECONDS, POD_OPENING = 3 SECONDS, POD_LEAVING = 0 SECONDS)
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	specialised = TRUE

/obj/structure/closet/supplypod/Initialize(mapload, customStyle = FALSE)
	. = ..()
	if(!loc)
		var/shippingLane = GLOB.areas_by_type[/area/centcom/central_command_areas/supplypod/supplypod_temp_holding] //temporary holder for supplypods mid-transit
		forceMove(shippingLane)
	if(customStyle)
		style = customStyle
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
		COMSIG_ATOM_EXITED = PROC_REF(on_exited),
	)
	AddElement(/datum/element/connect_loc, loc_connections)
	setStyle(style) //Upon initialization, give the supplypod an iconstate, name, and description based on the "style" variable. This system is important for the centcom_podlauncher to function correctly

/obj/structure/closet/supplypod/proc/on_entered(datum/source, mob/living/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER
	SEND_SIGNAL(src, COMSIG_SUPPLYPOD_ENTERED, arrived, old_loc, old_locs)

/obj/structure/closet/supplypod/proc/on_exited(datum/source, mob/living/exited, direction)
	SIGNAL_HANDLER
	SEND_SIGNAL(src, COMSIG_SUPPLYPOD_EXITED, exited, direction)

/obj/structure/closet/supplypod/proc/setStyle(datum/pod_style/chosen_style) //Used to give the sprite an icon state, name, and description.
	style = chosen_style
	if(!(style in GLOB.pod_styles_by_type))
		GLOB.pod_styles_by_type[chosen_style] = new chosen_style
	chosen_style = GLOB.pod_styles_by_type[chosen_style]
	icon_state = chosen_style.icon_state
	decal = chosen_style.decal_icon
	rubble_type = chosen_style.rubble_type
	if(!adminNamed && !specialised) //We dont want to name it ourselves if it has been specifically named by an admin using the centcom_podlauncher datum
		name = chosen_style.name
		desc = chosen_style.desc
		ru_names = chosen_style.ru_names
	if(chosen_style.has_door)
		door = "[icon_state]_door"
	else
		door = FALSE
	update_appearance()

/obj/structure/closet/supplypod/proc/SetReverseIcon()
	fin_mask = "bottomfin"
	if(style::shape == POD_SHAPE_NORMAL)
		icon_state = style::icon_state + "_reverse"
	pixel_x = initial(pixel_x)
	transform = matrix()
	update_appearance()

/obj/structure/closet/supplypod/proc/backToNonReverseIcon()
	fin_mask = initial(fin_mask)
	if(style::shape == POD_SHAPE_NORMAL)
		icon_state = style::icon_state
	pixel_x = initial(pixel_x)
	transform = matrix()
	update_appearance()

/obj/structure/closet/supplypod/update_overlays()
	. = ..()
	if(ispath(style, /datum/pod_style/invisible))
		return

	if(rubble)
		. += rubble.getForeground(src)

	if(ispath(style, /datum/pod_style/seethrough))
		for(var/atom/A in contents)
			var/mutable_appearance/itemIcon = new(A)
			itemIcon.transform = matrix().Translate(-1 * SUPPLYPOD_X_OFFSET, 0)
			. += itemIcon
		return

	if(opened) //We're opened means all we have to worry about is masking a decal if we have one
		if(!decal) //We don't have a decal to mask
			return
		if(!door) //We have a decal but no door, so let's just add the decal
			. += decal
			return
		var/icon/masked_decal = new(icon, decal) //The decal we want to apply
		var/icon/door_masker = new(icon, door) //The door shape we want to 'cut out' of the decal
		door_masker.MapColors(0,0,0,1, 0,0,0,1, 0,0,0,1, 1,1,1,0, 0,0,0,1)
		door_masker.SwapColor("#ffffffff", null)
		door_masker.Blend(COLOR_BLACK, ICON_SUBTRACT)
		masked_decal.Blend(door_masker, ICON_ADD)
		. += masked_decal
		return

	//If we're closed
	if(!door) //We have no door, lets see if we have a decal. If not, theres nothing we need to do
		if(decal)
			. += decal
		return
	else if(style::shape != POD_SHAPE_NORMAL) //If we're not a normal pod shape (aka, if we don't have fins), just add the door without masking
		. += door
	else
		var/icon/masked_door = new(icon, door) //The door we want to apply
		var/icon/fin_masker = new(icon, "mask_[fin_mask]") //The fin shape we want to 'cut out' of the door
		fin_masker.MapColors(0,0,0,1, 0,0,0,1, 0,0,0,1, 1,1,1,0, 0,0,0,1)
		fin_masker.SwapColor("#ffffffff", null)
		fin_masker.Blend(COLOR_BLACK, ICON_SUBTRACT)
		masked_door.Blend(fin_masker, ICON_ADD)
		. += masked_door
	if(decal)
		. += decal

/obj/structure/closet/supplypod/tool_act(mob/living/user, obj/item/tool, list/modifiers)
	if(bluespace) //We dont want to worry about interacting with bluespace pods, as they are due to delete themselves soon anyways.
		return FALSE
	else
		..()

/obj/structure/closet/supplypod/ex_act() //Explosions dont do SHIT TO US! This is because supplypods create explosions when they land.
	return FALSE

/obj/structure/closet/supplypod/contents_explosion() //Supplypods also protect their contents from the harmful effects of fucking exploding.
	return

/obj/structure/closet/supplypod/toggle(mob/living/user)
	return

///Called by the drop pods that return captured crewmembers from the ninja den.
/obj/structure/closet/supplypod/proc/return_from_capture(mob/living/victim, turf/destination = get_safe_random_station_turf())
	if(isnull(destination)) //Uuuuh, something went wrong. This is gonna hurt.
		to_chat(victim, span_holoparasite("Миллион голосов эхом звучит в вашей голове... «Похоже, там, куда вас отправили, не могут справиться с нашей капсулой...\
		как будто мы хотели, чтобы пассажир выжил. Держись, корпоративная собака»"))
		explosionSize = list(0, 1, 1, 1)
		destination = get_random_station_turf()

	do_sparks(8, FALSE, victim)
	victim.visible_message(span_notice("[victim] исчеза[PLUR_ET_YUT(victim)]..."))

	victim.forceMove(src)

	new /obj/effect/pod_landingzone(destination, src)

/obj/structure/closet/supplypod/proc/handleReturnAfterDeparting(atom/movable/holder = src)
	reversing = FALSE //Now that we're done reversing, we set this to false (otherwise we would get stuck in an infinite loop of calling the close proc at the bottom of open_pod() )
	bluespace = TRUE //Make it so that the pod doesn't stay in centcom forever
	pod_flags &= ~FIRST_SOUNDS //Make it so we play sounds now
	if(!effectQuiet && !ispath(style, /datum/pod_style/seethrough))
		audible_message(
			span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] шипит, закрываясь и улетая прочь от станции."),
			span_notice("Земля вибрирует, и вы слышите звук работающих двигателей.")
		)
	stay_after_drop = FALSE
	holder.pixel_z = initial(holder.pixel_z)
	holder.alpha = initial(holder.alpha)
	if(holder != src)
		contents |= holder.contents
		qdel(holder)
	var/shippingLane = GLOB.areas_by_type[/area/centcom/central_command_areas/supplypod/supplypod_temp_holding]
	forceMove(shippingLane) //Move to the centcom-z-level until the pod_landingzone says we can drop back down again
	if(custom_rev_delay)
		delays = reverse_delays
	backToNonReverseIcon()
	var/turf/return_turf = locate(reverse_dropoff_coords[1], reverse_dropoff_coords[2], reverse_dropoff_coords[3])
	new /obj/effect/pod_landingzone(return_turf, src)

/obj/structure/closet/supplypod/proc/preOpen() //Called before the open_pod() proc. Handles anything that occurs right as the pod lands.
	var/turf/turf_underneath = get_turf(src)
	var/list/B = explosionSize //Mostly because B is more readable than explosionSize :p
	resistance_flags = initial(resistance_flags)
	set_density(TRUE) //Density is originally false so the pod doesn't block anything while it's still falling through the air
	if(effectShrapnel)
		AddComponent(/datum/component/pellet_cloud, projectile_type = shrapnel_type, magnitude = shrapnel_magnitude)
	SEND_SIGNAL(src, COMSIG_SUPPLYPOD_LANDED)
	for(var/mob/living/target_living in turf_underneath)
		if(iscarbon(target_living)) //If effectLimb is true (which means we pop limbs off when we hit people):
			if(effectLimb && !effectOrgans && ishuman(target_living))
				var/mob/living/carbon/human/human_target_mob = target_living
				var/obj/item/organ/external/bodypart
				var/list/possible_organs = list()
				for(var/bp in human_target_mob.bodyparts)
					bodypart = bp
					if(bodypart.limb_zone != BODY_ZONE_HEAD && bodypart.limb_zone != BODY_ZONE_CHEST \
						&& bodypart.limb_zone != BODY_ZONE_PRECISE_GROIN && !(bodypart.cannot_amputate))//we dont want to kill him, just teach em a lesson!
						possible_organs |= bp
				if(length(possible_organs))
					bodypart = pick(possible_organs)
					bodypart.droplimb()

			if(effectOrgans) //effectOrgans means remove every organ in our mob
				var/mob/living/carbon/carbon_target_mob = target_living
				for(var/obj/item/organ/internal/organ_to_yeet as anything in carbon_target_mob.internal_organs)
					var/destination = get_edge_target_turf(turf_underneath, pick(GLOB.alldirs)) //Pick a random direction to toss them in
					organ_to_yeet.remove(carbon_target_mob) //Note that this isn't the same proc as for lists
					organ_to_yeet.forceMove(turf_underneath) //Move the organ outta the body
					organ_to_yeet.throw_at(destination, 2, 3) //Thow the organ at a random tile 3 spots away
				if(!ishuman(carbon_target_mob))
					continue
				var/mob/living/carbon/human/human_target_mob = carbon_target_mob
				for(var/bp in human_target_mob.bodyparts) //Look at the bodyparts in our poor mob beneath our pod as it lands
					var/obj/item/organ/external/bodypart = bp
					var/destination = get_edge_target_turf(turf_underneath, pick(GLOB.alldirs))
					if(!(bodypart.cannot_amputate))
						bodypart.droplimb()//Using the power of flextape i've sawed this man's bodypart in half!
						bodypart.throw_at(destination, 2, 3)

		if(effectGib) //effectGib is on, that means whatever's underneath us better be fucking oof'd on
			target_living.adjustBruteLoss(5000) //THATS A LOT OF DAMAGE (called just in case gib() doesnt work on em)
			if(!QDELETED(target_living))
				target_living.gib() //After adjusting the fuck outta that brute loss we finish the job with some satisfying gibs
		else
			target_living.adjustBruteLoss(damage)
	var/explosion_sum = B[1] + B[2] + B[3] + B[4]
	if(explosion_sum != 0) //If the explosion list isn't all zeroes, call an explosion
		explosion(turf_underneath, devastation_range = B[1], heavy_impact_range = B[2], light_impact_range = B[3], flame_range = B[4], silent = effectQuiet, ignorecap = ignore_explosion_cap, cause = src) //less advanced equipment than bluespace pod, so larger explosion when landing
	else if(!effectQuiet && !(pod_flags & FIRST_SOUNDS)) //If our explosion list IS all zeroes, we still make a nice explosion sound (unless the effectQuiet var is true)
		playsound(src, SFX_EXPLOSION, landingSound ? soundVolume * 0.25 : soundVolume, TRUE)
	if(landingSound)
		playsound(turf_underneath, landingSound, soundVolume, FALSE, FALSE)
	if(effectMissile) //If we are acting like a missile, then right after we land and finish fucking shit up w explosions, we should delete
		opened = TRUE //We set opened to TRUE to avoid spending time trying to open (due to being deleted) during the Destroy() proc
		qdel(src)
		return
	if(ispath(style, /datum/pod_style/gondola)) //Checks if we are supposed to be a gondola pod. If so, create a gondolapod mob, and move this pod to nullspace. I'd like to give a shout out, to my man oranges
		var/mob/living/simple_animal/pet/gondola/gondolapod/benis = new(turf_underneath, src)
		benis.contents |= contents //Move the contents of this supplypod into the gondolapod mob.
		for(var/mob/living/mob_in_pod in benis.contents)
			mob_in_pod.reset_perspective(null)
		moveToNullspace()
		addtimer(CALLBACK(src, PROC_REF(open_pod), benis), delays[POD_OPENING]) //After the opening delay passes, we use the open proc from this supplyprod while referencing the contents of the "holder", in this case the gondolapod mob
	else if(ispath(style, /datum/pod_style/seethrough))
		open_pod(src)
	else
		addtimer(CALLBACK(src, PROC_REF(open_pod), src), delays[POD_OPENING]) //After the opening delay passes, we use the open proc from this supplypod, while referencing this supplypod's contents

/obj/structure/closet/supplypod/proc/open_pod(atom/movable/holder, broken = FALSE, forced = FALSE) //The holder var represents an atom whose contents we will be working with
	if(!holder)
		return
	if(opened) //This is to ensure we don't open something that has already been opened
		return
	holder.set_opened()
	SEND_SIGNAL(holder, COMSIG_SUPPLYPOD_OPENED)
	var/turf/turf_underneath = get_turf(holder) //Get the turf of whoever's contents we're talking about
	if(ismob(holder)) //Allows mobs to assume the role of the holder, meaning we look at the mob's contents rather than the supplypod's contents. Typically by this point the supplypod's contents have already been moved over to the mob's contents
		var/mob/holder_as_mob = holder
		if(holder_as_mob.key && !forced && !broken) //If we are player controlled, then we shouldn't open unless the opening is manual, or if it is due to being destroyed (represented by the "broken" parameter)
			return
	if(openingSound)
		playsound(get_turf(holder), openingSound, soundVolume, FALSE, FALSE) //Special admin sound to play
	for(var/cargo in holder.contents)
		var/atom/movable/movable_cargo = cargo
		movable_cargo.forceMove(turf_underneath)
	if(!effectQuiet && !openingSound && !ispath(style, /datum/pod_style/seethrough) && !(pod_flags & FIRST_SOUNDS)) //If we aren't being quiet, play the default pod open sound
		playsound(get_turf(holder), open_sound, 15, TRUE, -3)
	if(broken) //If the pod is opening because it's been destroyed, we end here
		return
	if(ispath(style, /datum/pod_style/seethrough))
		startExitSequence(src)
	else
		if(reversing)
			addtimer(CALLBACK(src, PROC_REF(SetReverseIcon)), delays[POD_LEAVING]/2) //Finish up the pod's duties after a certain amount of time
		if(!stay_after_drop) // Departing should be handled manually
			addtimer(CALLBACK(src, PROC_REF(startExitSequence), holder), delays[POD_LEAVING]*(4/5)) //Finish up the pod's duties after a certain amount of time

/obj/structure/closet/supplypod/proc/startExitSequence(atom/movable/holder)
	if(leavingSound)
		playsound(get_turf(holder), leavingSound, soundVolume, FALSE, FALSE)
	if(reversing) //If we're reversing, we call the close proc. This sends the pod back up to centcom
		close(holder)
	else if(bluespace) //If we're a bluespace pod, then delete ourselves (along with our holder, if a separate holder exists)
		deleteRubble()
		if(!effectQuiet && !ispath(style, /datum/pod_style/invisible) && !ispath(style, /datum/pod_style/seethrough))
			do_sparks(5, TRUE, holder) //Create some sparks right before closing
		qdel(src) //Delete ourselves and the holder
		if(holder != src)
			qdel(holder)

/obj/structure/closet/supplypod/close(atom/movable/holder) //Closes the supplypod and sends it back to centcom. Should only ever be called if the "reversing" variable is true
	if(!holder)
		return
	take_contents(holder)
	playsound(holder, close_sound, soundVolume * 0.75, TRUE, -3)
	holder.set_closed()
	addtimer(CALLBACK(src, PROC_REF(preReturn), holder), delays[POD_LEAVING] * 0.2) //Start to leave a bit after closing for cinematic effect

/obj/structure/closet/supplypod/take_contents(atom/movable/holder)
	var/turf/turf_underneath = holder.drop_location()
	for(var/atom_to_check in turf_underneath)
		if(atom_to_check != src && !insert(atom_to_check, holder)) // Can't insert that
			continue
	insert(turf_underneath, holder)

/obj/structure/closet/supplypod/proc/insert(atom/to_insert, atom/movable/holder)
	if(insertion_allowed(to_insert))
		var/atom/movable/movable_to_insert = to_insert
		movable_to_insert.forceMove(holder)
		return TRUE
	else
		return FALSE

/obj/structure/closet/supplypod/proc/insertion_allowed(atom/to_insert)
	if(to_insert.invisibility == INVISIBILITY_ABSTRACT)
		return FALSE
	if(ismob(to_insert))
		if(!reverse_option_list[MOB_OPTION])
			return FALSE
		if(!isliving(to_insert)) //let's not put ghosts or camera mobs inside
			return FALSE
		var/mob/living/mob_to_insert = to_insert
		if(mob_to_insert.anchored || mob_to_insert.incorporeal_move)
			return FALSE
		mob_to_insert.stop_pulling()

	else if(isobj(to_insert))
		var/obj/obj_to_insert = to_insert
		if(issupplypod(obj_to_insert))
			return FALSE
		if(istype(obj_to_insert, /obj/effect/supplypod_smoke))
			return FALSE
		if(istype(obj_to_insert, /obj/effect/pod_landingzone))
			return FALSE
		if(istype(obj_to_insert, /obj/effect/supplypod_rubble))
			return FALSE
		if(istype(obj_to_insert, /obj/machinery/light))
			return FALSE

		if(!obj_to_insert.anchored && reverse_option_list[UNANCHORED_OPTION])
			return TRUE
		if(obj_to_insert.anchored && !ismecha(obj_to_insert) && reverse_option_list[ANCHORED_OPTION]) //Mecha are anchored but there is a separate option for them
			return TRUE
		if(ismecha(obj_to_insert) && reverse_option_list[MECHA_OPTION])
			return TRUE
		return FALSE

	else if(isturf(to_insert))
		return FALSE
	return TRUE

/obj/structure/closet/supplypod/proc/preReturn(atom/movable/holder)
	deleteRubble()
	SEND_SIGNAL(src, COMSIG_SUPPLYPOD_PRE_RETURN)
	animate(holder, alpha = 0, time = 8, easing = QUAD_EASING|EASE_IN, flags = ANIMATION_PARALLEL)
	animate(holder, pixel_z = 400, time = 10, easing = QUAD_EASING|EASE_IN, flags = ANIMATION_PARALLEL) //Animate our rising pod
	addtimer(CALLBACK(src, PROC_REF(handleReturnAfterDeparting), holder), 15) //Finish up the pod's duties after a certain amount of time

/obj/structure/closet/supplypod/extractionpod/preReturn(atom/movable/holder)
	// Double ensure we're loaded, this SHOULD be here by now but you never know
	var/turf/picked_turf = pick(GLOB.syndieprisonwarp)
	reverse_dropoff_coords = list(picked_turf.x, picked_turf.y, picked_turf.z)
	return ..()

/obj/structure/closet/supplypod/mouse_drop_receive(atom/movable/target_movable, mob/living/user, params)
	if(!(SEND_SIGNAL(src, COMSIG_SUPPLYPOD_CLIMB_CHECK, target_movable, user) & COMPONENT_CLIMB))
		return ..()

	balloon_alert(user, "заталкивание...")
	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] начинает запихивать [target_movable.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
		span_notice("Вы начинаете запихивать [target_movable.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
	)

	if(!do_after(user, 5 SECONDS, src))
		return

	target_movable.forceMove(get_turf(src))

/obj/structure/closet/supplypod/set_opened() //Proc exists here, as well as in any atom that can assume the role of a "holder" of a supplypod. Check the open_pod() proc for more details
	opened = TRUE
	set_density(FALSE)
	update_appearance()
	after_open(null, FALSE)

/obj/structure/closet/supplypod/extractionpod/set_opened()
	opened = TRUE
	set_density(TRUE)
	update_appearance()
	after_open(null, FALSE)

/obj/structure/closet/supplypod/open(mob/living/user, force = FALSE)
	return

/obj/structure/closet/supplypod/set_closed() //Ditto
	opened = FALSE
	set_density(TRUE)
	update_appearance()

/obj/structure/closet/supplypod/proc/tryMakeRubble(turf/T) //Ditto
	if(rubble_type == RUBBLE_NONE)
		return
	if(rubble)
		return
	if(effectMissile)
		return
	if(isspaceturf(T) || iswallturf(T) || ismineralturf(T))
		return
	rubble = new /obj/effect/supplypod_rubble(T)
	rubble.setStyle(rubble_type, src)
	update_appearance()

/obj/structure/closet/supplypod/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	deleteRubble()
	return ..()

/obj/structure/closet/supplypod/proc/deleteRubble()
	rubble?.fadeAway()
	rubble = null
	update_appearance()

/obj/structure/closet/supplypod/proc/addGlow()
	if(style::shape != POD_SHAPE_NORMAL)
		return
	glow_effect = new(src)
	glow_effect.icon_state = "pod_glow_" + style::glow_color
	vis_contents += glow_effect
	glow_effect.layer = GASFIRE_LAYER
	SET_PLANE_EXPLICIT(glow_effect, ABOVE_GAME_PLANE, src)
	RegisterSignal(glow_effect, COMSIG_QDELETING, PROC_REF(remove_glow))

/obj/structure/closet/supplypod/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	if(same_z_layer)
		return
	if(glow_effect)
		SET_PLANE_EXPLICIT(glow_effect, ABOVE_GAME_PLANE, src)

/obj/structure/closet/supplypod/proc/endGlow()
	if(!glow_effect)
		return
	glow_effect.layer = LOW_ITEM_LAYER
	glow_effect.fadeAway(delays[POD_OPENING])
	//Trust the signals

/obj/structure/closet/supplypod/proc/remove_glow()
	SIGNAL_HANDLER
	UnregisterSignal(glow_effect, COMSIG_QDELETING)
	vis_contents -= glow_effect
	glow_effect = null

/obj/structure/closet/supplypod/Destroy()
	deleteRubble()
	//Trust the signals even harder
	qdel(glow_effect)
	open_pod(src, broken = TRUE) //Lets dump our contents by opening up
	return ..()

//------------------------------------TEMPORARY_VISUAL-------------------------------------//
/obj/effect/supplypod_smoke //Falling pod smoke
	name = ""
	icon = 'icons/obj/supplypods_32x32.dmi'
	icon_state = "smoke"
	desc = ""
	layer = PROJECTILE_HIT_THRESHOLD_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	alpha = 0

/obj/effect/engineglow //Falling pod smoke
	name = ""
	icon = 'icons/obj/supplypods.dmi'
	icon_state = "pod_glow_green"
	desc = ""
	layer = GASFIRE_LAYER
	plane = ABOVE_GAME_PLANE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/engineglow/proc/fadeAway(leaveTime)
	var/duration = min(leaveTime, 25)
	animate(src, alpha=0, time = duration)
	QDEL_IN(src, duration + 5)

/obj/effect/supplypod_smoke/proc/drawSelf(amount)
	alpha = max(0, 255-(amount*20))

/obj/effect/supplypod_rubble
	name = "debris"
	desc = "Небольшой кратер из обломков. При ближайшем рассмотрении выясняется, что обломки состоят в основном из фрагментов металла. Вы почти уверены, что они скоро рассеется."
	icon = 'icons/obj/supplypods.dmi'
	layer = PROJECTILE_HIT_THRESHOLD_LAYER // We want this to go right below the layer of supplypods and supplypod_rubble's forground.
	icon_state = "rubble_bg"
	pixel_x = SUPPLYPOD_X_OFFSET
	var/foreground = "rubble_fg"
	var/verticle_offset = 0

/obj/effect/supplypod_rubble/get_ru_names()
	return alist(
		NOMINATIVE = "обломки",
		GENITIVE = "обломков",
		DATIVE = "обломкам",
		ACCUSATIVE = "обломки",
		INSTRUMENTAL = "обломками",
		PREPOSITIONAL = "обломках",
	)

/obj/effect/supplypod_rubble/proc/getForeground(obj/structure/closet/supplypod/pod)
	var/mutable_appearance/rubble_overlay = mutable_appearance('icons/obj/supplypods.dmi', foreground)
	rubble_overlay.appearance_flags = KEEP_APART|RESET_TRANSFORM
	rubble_overlay.transform = matrix().Translate(SUPPLYPOD_X_OFFSET - pod.pixel_x, verticle_offset)
	return rubble_overlay

/obj/effect/supplypod_rubble/proc/fadeAway()
	animate(src, alpha=0, time = 30)
	QDEL_IN(src, 35)

/obj/effect/supplypod_rubble/proc/setStyle(type, obj/structure/closet/supplypod/pod)
	if(type == RUBBLE_WIDE)
		icon_state += "_wide"
		foreground += "_wide"
	if(type == RUBBLE_THIN)
		icon_state += "_thin"
		foreground += "_thin"
	if(ispath(pod.style, /datum/pod_style/box))
		verticle_offset = -2
	else
		verticle_offset = initial(verticle_offset)

	pixel_y = verticle_offset

/obj/effect/pod_landingzone_effect
	name = ""
	desc = ""
	icon = 'icons/obj/supplypods_32x32.dmi'
	icon_state = "LZ_Slider"
	layer = PROJECTILE_HIT_THRESHOLD_LAYER

/obj/effect/pod_landingzone_effect/Initialize(mapload, obj/structure/closet/supplypod/pod)
	. = ..()
	if(!pod)
		stack_trace("Pod landingzone effect created with no pod")
		return INITIALIZE_HINT_QDEL
	transform = matrix() * 1.5
	animate(src, transform = matrix()*0.01, time = pod.delays[POD_TRANSIT]+pod.delays[POD_FALLING])

/obj/effect/pod_landingzone //This is the object that forceMoves the supplypod to its location
	name = "Landing Zone Indicator"
	desc = "Голографическая проекция, обозначающая зону приземления чего-либо. Наверное, лучше стоять в стороне."
	icon = 'icons/obj/supplypods_32x32.dmi'
	icon_state = "LZ"
	layer = PROJECTILE_HIT_THRESHOLD_LAYER
	light_range = 2
	alpha = 0
	var/obj/structure/closet/supplypod/pod //The supplyPod that will be landing ontop of this pod_landingzone
	var/obj/effect/pod_landingzone_effect/helper
	var/list/smoke_effects = new /list(13)

/obj/effect/pod_landingzone/get_ru_names()
	return alist(
		NOMINATIVE = "индикатор зоны приземления",
		GENITIVE = "индикатора зоны приземления",
		DATIVE = "индикатору зоны приземления",
		ACCUSATIVE = "индикатор зоны приземления",
		INSTRUMENTAL = "индикатором зоны приземления",
		PREPOSITIONAL = "индикаторе зоны приземления",
	)

/obj/effect/pod_landingzone/Initialize(mapload, podParam, single_order = null, clientman)
	. = ..()
	if(!podParam)
		stack_trace("Pod landingzone created with no pod")
		return INITIALIZE_HINT_QDEL
	if(ispath(podParam)) //We can pass either a path for a pod (as expressconsoles do), or a reference to an instantiated pod (as the centcom_podlauncher does)
		podParam = new podParam() //If its just a path, instantiate it
	pod = podParam
	pod.resistance_flags |= (INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF)
	if(!pod.effectStealth)
		helper = new (drop_location(), pod)
		alpha = 255
	animate(src, transform = matrix().Turn(90), time = pod.delays[POD_TRANSIT]+pod.delays[POD_FALLING])
	if(single_order)
		if(istype(single_order, /datum/supply_order))
			var/datum/supply_order/SO = single_order
			if(SO.object.containertype)
				SO.createObject(pod)
		else if(istype(single_order, /atom/movable))
			var/atom/movable/O = single_order
			O.forceMove(pod)
	for(var/mob/living/mob_in_pod in pod) //If there are any mobs in the supplypod, we want to set their view to the pod_landingzone. This is so that they can see where they are about to land
		mob_in_pod.reset_perspective(src)
	if(pod.effectStun) //If effectStun is true, stun any mobs caught on this pod_landingzone until the pod gets a chance to hit them
		for(var/mob/living/target_living in get_turf(src))
			target_living.AdjustWeakened(pod.delays[POD_TRANSIT] + 3 SECONDS, TRUE)//you ain't goin nowhere, kid.
			target_living.AdjustStunned(pod.delays[POD_TRANSIT] + 3 SECONDS, TRUE)
	if(pod.delays[POD_TRANSIT] + pod.delays[POD_FALLING] < pod.fallingSoundLength)
		pod.fallingSoundLength = 3 //The default falling sound is a little long, so if the landing time is shorter than the default falling sound, use a special, shorter default falling sound
		pod.fallingSound = 'sound/weapons/mortar_whistle.ogg'
	var/soundStartTime = pod.delays[POD_TRANSIT] - pod.fallingSoundLength + pod.delays[POD_FALLING]
	if(soundStartTime < 0)
		soundStartTime = 1
	if(!pod.effectQuiet && !(pod.pod_flags & FIRST_SOUNDS))
		addtimer(CALLBACK(src, PROC_REF(playFallingSound)), soundStartTime)
	addtimer(CALLBACK(src, PROC_REF(beginLaunch), pod.effectCircle), pod.delays[POD_TRANSIT])

/obj/effect/pod_landingzone/proc/playFallingSound()
	playsound(src, pod.fallingSound, pod.soundVolume, TRUE, 6)

/obj/effect/pod_landingzone/proc/beginLaunch(effectCircle) //Begin the animation for the pod falling. The effectCircle param determines whether the pod gets to come in from any descent angle
	pod.addGlow()
	pod.update_appearance()
	pod.forceMove(drop_location())
	for(var/mob/living/M in pod) //Remember earlier (initialization) when we moved mobs into the pod_landingzone so they wouldnt get lost in nullspace? Time to get them out
		M.reset_perspective(null)
	var/angle = effectCircle ? rand(0,360) : rand(70,110) //The angle that we can come in from
	pod.pixel_x = cos(angle)*32*length(smoke_effects) //Use some ADVANCED MATHEMATICS to set the animated pod's position to somewhere on the edge of a circle with the center being the pod_landingzone
	pod.pixel_z = sin(angle)*32*length(smoke_effects)
	var/rotation = delta_to_angle(pod.pixel_x, pod.pixel_z) //CUSTOM HOMEBREWED proc that is just arctan with extra steps
	setupSmoke(rotation)
	pod.transform = matrix().Turn(rotation)
	pod.layer = FLY_LAYER
	SET_PLANE_EXPLICIT(pod, ABOVE_GAME_PLANE, src)
	if(!ispath(pod.style, /datum/pod_style/invisible))
		animate(pod, pixel_z = -1 * abs(sin(rotation))*4, pixel_x = SUPPLYPOD_X_OFFSET + (sin(rotation) * 20), time = pod.delays[POD_FALLING], easing = LINEAR_EASING) //Make the pod fall! At an angle!
	addtimer(CALLBACK(src, PROC_REF(endLaunch)), pod.delays[POD_FALLING], TIMER_CLIENT_TIME) //Go onto the last step after a very short falling animation

/obj/effect/pod_landingzone/proc/setupSmoke(rotation)
	if(ispath(pod.style, /datum/pod_style/invisible) || ispath(pod.style, /datum/pod_style/seethrough))
		return
	var/turf/our_turf = get_turf(drop_location())
	for(var/i in 1 to length(smoke_effects))
		var/obj/effect/supplypod_smoke/smoke_part = new (drop_location())
		if(i == 1)
			smoke_part.layer = FLY_LAYER
			SET_PLANE(smoke_part, ABOVE_GAME_PLANE, our_turf)
			smoke_part.icon_state = "smoke_start"
		smoke_part.transform = matrix().Turn(rotation)
		smoke_effects[i] = smoke_part
		smoke_part.pixel_x = sin(rotation)*32 * i
		smoke_part.pixel_y = abs(cos(rotation))*32 * i
		smoke_part.add_filter("smoke_blur", 1, gauss_blur_filter(size = 4))
		var/time = (pod.delays[POD_FALLING] / length(smoke_effects))*(length(smoke_effects)-i)
		addtimer(CALLBACK(smoke_part, TYPE_PROC_REF(/obj/effect/supplypod_smoke/, drawSelf), i), time, TIMER_CLIENT_TIME) //Go onto the last step after a very short falling animation
		QDEL_IN(smoke_part, pod.delays[POD_FALLING] + 35)

/obj/effect/pod_landingzone/proc/drawSmoke()
	if(ispath(pod.style, /datum/pod_style/invisible) || ispath(pod.style, /datum/pod_style/seethrough))
		return
	for(var/obj/effect/supplypod_smoke/smoke_part in smoke_effects)
		animate(smoke_part, alpha = 0, time = 20, flags = ANIMATION_PARALLEL)
		animate(smoke_part.get_filter("smoke_blur"), size = 6, time = 15, easing = CUBIC_EASING|EASE_OUT, flags = ANIMATION_PARALLEL)
	smoke_effects = null

/obj/effect/pod_landingzone/ex_act(severity, target)
	return FALSE

/obj/effect/pod_landingzone/proc/endLaunch()
	var/turf/our_turf = get_turf(drop_location())
	pod.tryMakeRubble(drop_location())
	pod.layer = initial(pod.layer)
	SET_PLANE(pod, initial(pod.plane), our_turf)
	pod.endGlow()
	QDEL_NULL(helper)
	pod.preOpen() //Begin supplypod open procedures. Here effects like explosions, damage, and other dangerous (and potentially admin-caused, if the centcom_podlauncher datum was used) memes will take place
	drawSmoke()
	pod = null
	qdel(src) //The pod_landingzone's purpose is complete. It can rest easy now
