
// Drill, Diamond drill, Mining scanner

#define DRILL_BASIC 1
#define DRILL_HARDENED 2

/obj/item/mecha_parts/mecha_equipment/drill
	name = "exosuit drill"
	gender = MALE
	desc = "Оборудование инженерных и боевых экзоскелетов. Этот бур пронзит небеса!"
	icon_state = "mecha_drill"
	equip_cooldown = 1.5 SECONDS
	energy_drain = 10
	force = 15
	harmful = TRUE
	sharp = TRUE
	module_type = MECH_EQUIPMENT_WORKING | MECH_EQUIPMENT_COMBAT
	var/drill_delay = 7
	var/drill_level = DRILL_BASIC

/obj/item/mecha_parts/mecha_equipment/drill/action_checks(atom/target)
	. = ..()
	if(!.)
		return

	return chassis.Adjacent(target)

/obj/item/mecha_parts/mecha_equipment/drill/action(atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(isspaceturf(target))
		return FALSE
	if(isobj(target))
		var/obj/target_obj = target
		if(target_obj.resistance_flags & UNACIDABLE)
			return FALSE
	target.visible_message(
		span_warning("[chassis] starts to drill [target]."),
		span_userdanger("[chassis] starts to drill [target]..."),
		span_italics("You hear drilling.")
	)
	if(do_after_cooldown(target))
		set_ready_state(FALSE)
		if(isturf(target))
			var/turf/T = target
			T.drill_act(src)
			set_ready_state(TRUE)
			return TRUE
		while(do_after_mecha(target, drill_delay))
			if(isliving(target))
				var/mob/living/living_target = target
				var/health_before = living_target.health
				var/gibbed = drill_mob(living_target, chassis.occupant)
				playsound(src, 'sound/weapons/drill.ogg', 40, TRUE)
				// A pass can still take a limb off a human whose health it doesn't change.
				if(gibbed || QDELETED(living_target) || (living_target.stat == DEAD && !ishuman(living_target) && living_target.health == health_before))
					break
			else if(isobj(target))
				var/obj/O = target
				O.take_damage(15, BRUTE, 0, FALSE, get_dir(chassis, target))
				playsound(src, 'sound/weapons/drill.ogg', 40, TRUE)
				// Some objects keep their own health instead of obj_integrity, so integrity can't show whether a pass did damage.
				if(QDELETED(O) || (O.resistance_flags & INDESTRUCTIBLE))
					break
			else
				set_ready_state(TRUE)
				return TRUE
		set_ready_state(TRUE)

/turf/proc/drill_act(obj/item/mecha_parts/mecha_equipment/drill/drill)
	return

/turf/simulated/wall/drill_act(obj/item/mecha_parts/mecha_equipment/drill/drill)
	if(drill.do_after_mecha(src, 60 / drill.drill_level))
		dismantle_wall(TRUE, FALSE)

/turf/simulated/wall/r_wall/drill_act(obj/item/mecha_parts/mecha_equipment/drill/drill)
	if(drill.drill_level >= DRILL_HARDENED)
		if(drill.do_after_mecha(src, 120 / drill.drill_level))
			dismantle_wall(TRUE, FALSE)
	else
		drill.occupant_message(span_danger("[src] is too durable to drill through."))

/turf/simulated/mineral/drill_act(obj/item/mecha_parts/mecha_equipment/drill/drill)
	for(var/turf/simulated/mineral/M in range(drill.chassis, 1))
		if(get_dir(drill.chassis, M) & drill.chassis.dir)
			M.attempt_drill()
	drill.move_ores()

/turf/simulated/floor/plating/asteroid/drill_act(obj/item/mecha_parts/mecha_equipment/drill/drill)
	for(var/turf/simulated/floor/plating/asteroid/M in range(1, drill.chassis))
		if((get_dir(drill.chassis, M) & drill.chassis.dir) && !M.dug)
			M.getDug()
	drill.move_ores()

/obj/item/mecha_parts/mecha_equipment/drill/proc/move_ores()
	if((locate(/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp) in chassis.equipment) && istype(chassis, /obj/mecha/working))
		var/obj/mecha/working/R = chassis //we could assume that it's a ripley because it has a clamp, but that's ~unsafe~ and ~bad practice~
		R.collect_ore()

/**
 * Runs one drill pass on `target` for `user`: damages it, or gibs or butchers it once it is dead and mangled.
 *
 * Returns TRUE when the pass gibbed or butchered `target`. A gibbed body can stay in place until its delayed deletion.
 */
/obj/item/mecha_parts/mecha_equipment/drill/proc/drill_mob(mob/living/target, mob/user)
	target.visible_message(
		span_danger("[chassis] is drilling [target] with [src]!"),
		span_userdanger("[chassis] is drilling you with [src]!")
	)
	add_attack_logs(user, target, "DRILLED with [src] ([uppertext(user.a_intent)]) ([uppertext(damtype)])")
	if(target.stat == DEAD && target.getBruteLoss() >= 200)
		add_attack_logs(user, target, "gibbed")
		if(LAZYLEN(target.butcher_results) || is_monkeybasic(target))
			target.harvest(chassis) // Butcher the mob with our drill.
		else
			target.gib()
		return TRUE
	else
		var/splatter_angle = get_angle(chassis, target)
		if(ishuman(target))
			var/mob/living/carbon/human/target_human = target
			var/obj/item/organ/external/target_part = target_human.get_organ(ran_zone(BODY_ZONE_CHEST))
			target_human.apply_damage(10, BRUTE, BODY_ZONE_CHEST, target_human.run_armor_check(target_part, MELEE))

			//blood splatters
			var/splatter_color = target_human.get_blood_color()
			if(splatter_color)
				new /obj/effect/temp_visual/dir_setting/bloodsplatter(target_human.drop_location(), splatter_angle, splatter_color)

			//organs go everywhere
			if(target_part && prob(10 * drill_level))
				target_part.droplimb()
		else
			target.adjustBruteLoss(10)
			if(isalien(target))
				var/splatter_color = target.get_blood_color()
				if(splatter_color)
					new /obj/effect/temp_visual/dir_setting/bloodsplatter/xenosplatter(target.drop_location(), splatter_angle, splatter_color)

/obj/item/mecha_parts/mecha_equipment/drill/diamonddrill
	name = "diamond-tipped exosuit drill"
	desc = "Оборудование инженерных и боевых экзоскелетов. Улучшенная версия бура, который пронзит небеса!"
	icon_state = "mecha_diamond_drill"
	origin_tech = "materials=4;engineering=4"
	equip_cooldown = 1 SECONDS
	drill_delay = 4
	drill_level = DRILL_HARDENED

/obj/item/mecha_parts/mecha_equipment/drill/giga
	name = "Old giant steel drill"
	desc = "Time-tested giant diamond-coated steel drill. This giant will drill anything!"
	icon_state = "mech_gigadrill"
	equip_cooldown = 0.5 SECONDS
	drill_delay = 2
	drill_level = DRILL_HARDENED
	integrated = TRUE

/obj/item/mecha_parts/mecha_equipment/mining_scanner
	name = "exosuit mining scanner"
	gender = MALE
	desc = "Оборудование инженерных и боевых экзоскелетов. Автоматически сканирует окружающую породу на наличие полезных ископаемых."
	icon_state = "mecha_analyzer"
	equip_cooldown = 1.5 SECONDS

/obj/item/mecha_parts/mecha_equipment/mining_scanner/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/mecha_parts/mecha_equipment/mining_scanner/attach_act(obj/mecha/mech)
	START_PROCESSING(SSobj, src)

/obj/item/mecha_parts/mecha_equipment/mining_scanner/detach_act(obj/mecha/mech)
	STOP_PROCESSING(SSobj, src)

/obj/item/mecha_parts/mecha_equipment/mining_scanner/process()
	if(!chassis)
		STOP_PROCESSING(SSobj, src)
		return TRUE
	if(!action_checks(src))
		return FALSE
	if(istype(loc, /obj/mecha/working))
		var/obj/mecha/working/mecha = loc
		if(!mecha.occupant)
			return FALSE
		mineral_scan_pulse(get_turf(src))
		start_cooldown()
		return TRUE

/obj/item/mecha_parts/mecha_equipment/mining_scanner/action(atom/target, list/modifiers)
	melee_attack_chain(chassis.occupant, target, modifiers)
	return TRUE

#undef DRILL_BASIC
#undef DRILL_HARDENED

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/drill/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/drill/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/drill::name)
		return ..()
	return alist(
		NOMINATIVE = "бур экзоскелета",
		GENITIVE = "бура экзоскелета",
		DATIVE = "буру экзоскелета",
		ACCUSATIVE = "бур экзоскелета",
		INSTRUMENTAL = "буром экзоскелета",
		PREPOSITIONAL = "буре экзоскелета",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/drill/diamonddrill/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/drill/diamonddrill/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/drill/diamonddrill::name)
		return ..()
	return alist(
		NOMINATIVE = "алмазный бур экзоскелета",
		GENITIVE = "алмазного бура экзоскелета",
		DATIVE = "алмазному буру экзоскелета",
		ACCUSATIVE = "алмазный бур экзоскелета",
		INSTRUMENTAL = "алмазным буром экзоскелета",
		PREPOSITIONAL = "алмазном буре экзоскелета",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/mining_scanner/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/mining_scanner/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/mining_scanner::name)
		return ..()
	return alist(
		NOMINATIVE = "шахтёрский сканер экзоскелета",
		GENITIVE = "шахтёрского сканера экзоскелета",
		DATIVE = "шахтёрскому сканеру экзоскелета",
		ACCUSATIVE = "шахтёрский сканер экзоскелета",
		INSTRUMENTAL = "шахтёрским сканером экзоскелета",
		PREPOSITIONAL = "шахтёрском сканере экзоскелета",
	)
