/* Two-handed Weapons
 * Contains:
 *		Twohanded
 *		Fireaxe
 *		Double-Bladed Energy Swords
 *		Spears
 *		Kidan spear
 *		Chainsaw
 *		Singularity hammer
 *		Mjolnnir
 *		Knighthammer
 *      Pyro Claws
 */

/*##################################################################
##################### TWO HANDED WEAPONS BE HERE~ -Agouri :3 ########
####################################################################*/

//Rewrote TwoHanded weapons stuff and put it all here. Just copypasta fireaxe to make new ones ~Carn
//This rewrite means we don't have two variables for EVERY item which are used only by a few weapons.
//It also tidies stuff up elsewhere.
//
//										ALL TWOHANDED WEAPONS ARE BASED ON COMPONENT FROM NOW ON
//												SEE TWOHANDED.DM FOR DOCUMENTATION
//

/*
 * Twohanded
 */
/obj/item/twohanded
	//All these vars used only for component initialization (twohanded.dm)
	//`wielded` is actually changed in component, because i'm too lazy to replace it everywhere. At least for now.
	//But you can use HAS_TRAIT(src, TRAIT_WIELDED) to emulate same behavior.
	var/wielded = FALSE
	var/force_unwielded = 0
	var/force_wielded = 0
	var/wieldsound = FALSE
	var/unwieldsound = FALSE
	var/sharp_when_wielded = FALSE

	lefthand_file = 'icons/mob/inhands/twohanded_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/twohanded_righthand.dmi'

/obj/item/twohanded/Initialize(mapload)
	. = ..()
	apply_twohanded_component()
	ADD_TRAIT(src, TRAIT_MELEE_WEAPON, ROUNDSTART_TRAIT)

/**
 * Proc handles adding component during Initialize()
 *
 * Applies general twohanded component based on item vars. You can easily override this proc for child items to avoid inheritance.
 * Component is flexible and will rewrite old initial values to new ones if needed.
 */
/obj/item/twohanded/proc/apply_twohanded_component()
	AddComponent(/datum/component/two_handed, \
		force_unwielded = src.force_unwielded, \
		force_wielded = src.force_wielded, \
		wieldsound = src.wieldsound, \
		unwieldsound = src.unwieldsound, \
		sharp_when_wielded = src.sharp_when_wielded, \
		wield_callback = CALLBACK(src, PROC_REF(wield)), \
		unwield_callback = CALLBACK(src, PROC_REF(unwield)) \
	)

/**
 * Generic CALLBACK when twohanded item get `wielded`. Avoid inheritance unless you know what you are doing.
 *
 * Parameters actually useless since you can use `src` and `usr` already.
 */
/obj/item/twohanded/proc/wield(obj/item/source, mob/living/carbon/user)
	return

/**
 * Generic CALLBACK when twohanded item get `UNwielded`. Avoid inheritance unless you know what you are doing.
 *
 * Parameters actually useless since you can use `src` and `usr` already.
 */
/obj/item/twohanded/proc/unwield(obj/item/source, mob/living/carbon/user)
	return

/obj/item/twohanded/proc/update_damage(force_wielded = src.force_wielded, force_unwielded = src.force_unwielded, force_multiplier)
	src.force_wielded = force_wielded
	src.force_unwielded = force_unwielded
	force = wielded ? force_wielded : force_unwielded
	SEND_SIGNAL(src, COMSIG_UPDATE_TWOHANDED_DAMAGE, force_wielded, force_unwielded, force_multiplier)

///////////Two hand required objects///////////////
//This is for objects that require two hands to even pick up
/obj/item/twohanded/required
	w_class = WEIGHT_CLASS_HUGE

//We are adding new parameter to old component
/obj/item/twohanded/required/apply_twohanded_component()
	..()
	AddComponent(/datum/component/two_handed, require_twohands = TRUE)

/*
 * Fireaxe
 */
/obj/item/twohanded/fireaxe  // DEM AXES MAN, marker -Agouri
	icon_state = "fireaxe0"
	name = "fire axe"
	desc = "Truly, the weapon of a madman. Who would think to fight fire with an axe?"
	base_icon_state = "fireaxe"
	gender = MALE
	force = 5
	throwforce = 15
	sharp = TRUE
	embed_chance = 25
	embedded_ignore_throwspeed_threshold = TRUE
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	force_unwielded = 5
	force_wielded = 24
	toolspeed = 0.25
	attack_verb = list("атаковал", "рубанул", "поранил", "порезал")
	hitsound = 'sound/weapons/bladeslice.ogg'
	usesound = 'sound/items/crowbar.ogg'
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 30)
	resistance_flags = FIRE_PROOF

/obj/item/twohanded/fireaxe/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 180, \
		swing_speed_mod = 2, \
		afterswing_slowdown = 0.25, \
		slowdown_duration = 1 SECONDS, \
		requires_wielded = TRUE, \
		no_multi_hit = TRUE, \
		swing_sound = SFX_CHOP_SWING_HEAVY \
	)

/obj/item/twohanded/fireaxe/update_icon_state()  //Currently only here to fuck with the on-mob icons.
	icon_state = "[base_icon_state][HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/fireaxe/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()
	if(!proximity_flag)
		return
	if(HAS_TRAIT(src, TRAIT_WIELDED)) //destroys windows and grilles in one hit
		if(is_window(target) || istype(target, /obj/structure/grille))
			var/obj/structure/W = target
			W.obj_destruction("fireaxe")

/obj/item/twohanded/fireaxe/boneaxe  // Blatant imitation of the fireaxe, but made out of bone.
	icon_state = "bone_axe0"
	name = "bone axe"
	desc = "Большой и мощный топор, созданный из нескольких остро заточенных костяных пластин, грубо связанных вместе. Создан из монстров, путём убийства монстров, для убийства монстров."
	base_icon_state = "bone_axe"
	force_wielded = 30
	throwforce = 20
	sharp = TRUE
	needs_permit = TRUE

/obj/item/twohanded/fireaxe/boneaxe/get_ru_names()
	return alist(
		NOMINATIVE = "костяной топор",
		GENITIVE = "костяного топора",
		DATIVE = "костяному топору",
		ACCUSATIVE = "костяной топор",
		INSTRUMENTAL = "костяным топором",
		PREPOSITIONAL = "костяном топоре",
	)

/obj/item/twohanded/fireaxe/boneaxe/guillotine
	name = "guillotine"
	desc = "Массивный, грозно выглядящий пилотопор, созданный с использованием костяного нароста ослеплённого жнеца. Идеален для убийства и последующей разделки чудовищ."
	icon_state = "guillotine0"
	base_icon_state = "guillotine"
	hitsound = 'sound/weapons/circsawhit.ogg'
	force_unwielded = 14
	force_wielded = 36
	throwforce = 25
	sharp = TRUE
	lefthand_file = 'icons/mob/inhands/lavaland/lava_items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/lavaland/lava_items_righthand.dmi'
	has_speed_harvest = TRUE

/obj/item/twohanded/fireaxe/boneaxe/guillotine/get_ru_names()
	return alist(
		NOMINATIVE = "гильотина",
		GENITIVE = "гильотины",
		DATIVE = "гильотине",
		ACCUSATIVE = "гильотину",
		INSTRUMENTAL = "гильотиной",
		PREPOSITIONAL = "гильотине",
	)

/obj/item/twohanded/fireaxe/boneaxe/guillotine/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 180, \
		swing_speed_mod = 2, \
		afterswing_slowdown = 0.25, \
		slowdown_duration = 1 SECONDS, \
		requires_wielded = TRUE, \
		swing_sound = SFX_CHOP_SWING_HEAVY \
	)

/obj/item/twohanded/fireaxe/boneaxe/guillotine/magmite_axe
	name = "magmite axe"
	desc = "Массивный, грозно выглядящий топор, созданный с использованием магмита. Лезвие сильно раскалено, при взмахе способно высвободить смертоносную волну огня."
	icon_state = "magmite_axe0"
	base_icon_state = "magmite_axe"
	hitsound = 'sound/effects/wounds/sizzle2.ogg'
	force_unwielded = 14
	force_wielded = 36
	throwforce = 25
	damtype = "fire"
	sharp = TRUE
	lefthand_file = 'icons/mob/inhands/lavaland/lava_items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/lavaland/lava_items_righthand.dmi'
	resistance_flags = FIRE_PROOF | LAVA_PROOF
	var/obj/projectile/magmite_blast/magmiteblast = /obj/projectile/magmite_blast

/obj/item/twohanded/fireaxe/boneaxe/guillotine/magmite_axe/get_ru_names()
	return alist(
		NOMINATIVE = "магмитовый топор",
		GENITIVE = "магмитового топора",
		DATIVE = "магмитовому топору",
		ACCUSATIVE = "магмитовый топор",
		INSTRUMENTAL = "магмитовым топором",
		PREPOSITIONAL = "магмитовом топоре",
	)

/obj/item/twohanded/fireaxe/boneaxe/guillotine/ComponentInitialize()
	return

/*obj/item/twohanded/magmite_axe/update_icon_state()
	icon_state = "[base_icon_state][HAS_TRAIT(src, TRAIT_WIELDED)]"

obj/item/twohanded/magmite_axe/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()
	if(!proximity_flag)
		return
	if(HAS_TRAIT(src, TRAIT_WIELDED)) //destroys windows and grilles in one hit
		if(is_window(target) || istype(target, /obj/structure/grille))
			var/obj/structure/W = target
			W.obj_destruction("fireaxe")
*/
/obj/item/twohanded/fireaxe/boneaxe/guillotine/magmite_axe/interact_with_atom_secondary(atom/interacting_with, mob/living/user, list/modifiers)
	if(!HAS_TRAIT(src, TRAIT_WIELDED))
		balloon_alert(user, "нужен двуручный хват!")
		return ITEM_INTERACT_BLOCKING
	if(interacting_with == user)
		return ITEM_INTERACT_BLOCKING
	fire_magma_blast(interacting_with, user, modifiers)
	user.changeNext_move(4 SECONDS)
	return ITEM_INTERACT_SUCCESS

/obj/item/twohanded/fireaxe/boneaxe/guillotine/magmite_axe/ranged_interact_with_atom_secondary(atom/interacting_with, mob/living/user, list/modifiers)
	return interact_with_atom_secondary(interacting_with, user, modifiers)

/obj/item/twohanded/fireaxe/boneaxe/guillotine/magmite_axe/proc/fire_magma_blast(atom/target, mob/living/user, list/modifiers)
	var/turf/proj_turf = user.loc

	if(!isturf(proj_turf))
		return

	var/obj/projectile/magmite_blast/magmite_blast = new magmiteblast(proj_turf)
	SEND_SIGNAL(src, COMSIG_ITEM_ATTACK_SECONDARY, target, user, magmite_blast)
	magmite_blast.preparePixelProjectile(target, user, modifiers)
	magmite_blast.firer = user
	magmite_blast.firer_source_atom = src
	playsound(user, 'sound/magic/fireball.ogg', 160, TRUE)
	magmite_blast.fire()

/obj/item/twohanded/fireaxe/boneaxe/guillotine/magmite_axe/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()

	if(!proximity_flag)
		return

	if(is_airlock(target))
		var/obj/machinery/door/airlock/A = target

		if(!A.requiresID() || A.allowed(user))
			return

		if(A.locked)
			to_chat(user, span_notice("The airlock's bolts prevent it from being forced."))
			return

		if(A.arePowerSystemsOn())
			user.visible_message(
				span_warning("[user] jams [user.p_their()] [name] into the airlock and starts prying it open!"),
				span_warning("You start forcing the airlock open."),
				span_warning("You hear a metal screeching sound.")
			)
			playsound(A, 'sound/machines/airlock_alien_prying.ogg', 150, TRUE)
			if(!do_after(user, 2.5 SECONDS, A))
				return
		user.visible_message(
			span_warning("[user] forces the airlock open with [user.p_their()] [name]!"),
			span_warning("You force open the airlock."),
			span_warning("You hear a metal screeching sound.")
		)
		A.open(TRUE)

/obj/item/twohanded/fireaxe/energized
	desc = "Someone with a love for fire axes decided to turn this one into a high-powered energy weapon. Seems excessive."
	force_wielded = 30
	armour_penetration = 20
	var/charge = 30
	var/max_charge = 30

/obj/item/twohanded/fireaxe/energized/update_icon_state()
	if(HAS_TRAIT(src, TRAIT_WIELDED))
		icon_state = "fireaxe2"
	else
		icon_state = "fireaxe0"

/obj/item/twohanded/fireaxe/energized/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/twohanded/fireaxe/energized/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 180, \
		swing_speed_mod = 2, \
		afterswing_slowdown = 0.25, \
		slowdown_duration = 1 SECONDS, \
		requires_wielded = TRUE, \
		swing_sound = SFX_CHOP_SWING_HEAVY \
	)

/obj/item/twohanded/fireaxe/energized/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/twohanded/fireaxe/energized/process()
	charge = min(charge + 1, max_charge)

/obj/item/twohanded/fireaxe/energized/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !HAS_TRAIT(src, TRAIT_WIELDED) || charge != max_charge)
		return .

	charge = 0
	playsound(loc, 'sound/magic/lightningbolt.ogg', 5, TRUE)
	user.visible_message(
		span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] со всей силы вгоня[PLUR_ET_YUT(user)] заряженный топор в [target.declent_ru(ACCUSATIVE)]!"),
		span_warning("Вы со всей мощи вгоняете заряженный топор в [target.declent_ru(ACCUSATIVE)]!")
	)
	do_sparks(1, TRUE, src)
	target.Weaken(6 SECONDS)
	var/atom/throw_target = get_edge_target_turf(target, get_dir(src, get_step_away(target, src)))
	INVOKE_ASYNC(target, TYPE_PROC_REF(/atom/movable, throw_at), throw_target, 5, 1)

/obj/item/twohanded/fireaxe/metal_h2_axe
	name = "metallic hydrogen axe"
	desc = "A lightweight crowbar with an extreme sharp fire axe head attached. It trades its heft as a weapon by making it easier to carry around when holstered to suits without having to sacrifice your backpack."
	icon_state = "metalh2_axe0"
	base_icon_state = "metalh2_axe"
	//icon_angle = -45
	force_wielded = 15
	throwforce = 30
	//demolition_mod = 2
	tool_behaviour = TOOL_CROWBAR
	toolspeed = 1

/*
 * Double-Bladed Energy Swords - Cheridan
 */
/obj/item/twohanded/dualsaber
	var/hacked = FALSE
	var/blade_color
	icon_state = "dualsaber0"
	name = "double-bladed energy sword"
	desc = "Handle with care."
	force = 3
	throwforce = 5
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	var/w_class_on = WEIGHT_CLASS_BULKY
	item_flags = NOSHARPENING
	force_unwielded = 3
	force_wielded = 34
	wieldsound = 'sound/weapons/saberon.ogg'
	unwieldsound = 'sound/weapons/saberoff.ogg'
	armour_penetration = 35
	origin_tech = "magnets=4;syndicate=5"
	attack_verb = list("атаковал", "полоснул", "уколол", "поранил", "порезал")
	sharp_when_wielded = TRUE // only sharp when wielded
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 70)
	resistance_flags = FIRE_PROOF
	light_power = 2
	light_range = 2
	light_on = FALSE
	light_system = OVERLAY_LIGHT
	needs_permit = TRUE
	var/static/alist/colormap = alist(
		"red" = COLOR_SOFT_RED,
		"blue" = LIGHT_COLOR_BLUE,
		"green" = LIGHT_COLOR_GREEN,
		"purple" = LIGHT_COLOR_PURPLE,
		"yellow" = LIGHT_COLOR_BRIGHT_YELLOW,
		"pink" = LIGHT_COLOR_PURPLE,
		"orange" = LIGHT_COLOR_ORANGE,
		"darkblue" = LIGHT_COLOR_BLUE,
		"rainbow" = LIGHT_COLOR_DEFAULT,
	)

/obj/item/twohanded/dualsaber/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_TWOHANDED_WIELD, PROC_REF(on_wield))	//We need to listen for item wield
	if(!blade_color)
		blade_color = pick("red", "blue", "green", "purple", "yellow", "pink", "orange", "darkblue", "rainbow")

/obj/item/twohanded/dualsaber/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.25, _parryable_attack_types = ALL_ATTACK_TYPES, _parry_cooldown = (1 / 3) SECONDS, _requires_two_hands = TRUE) // 0.3333 seconds of cooldown for 75% uptime

/obj/item/twohanded/dualsaber/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 360, \
		swing_speed_mod = 2, \
		afterswing_slowdown = 0, \
		requires_wielded = TRUE, \
		swing_sound = SFX_DOUBLE_ENERGY_SWING \
	)

/obj/item/twohanded/dualsaber/proc/on_wield(obj/item/source, mob/living/carbon/user)
	if(HAS_TRAIT(user, TRAIT_HULK))
		to_chat(user, span_warning("Вам не хватает ловкости для этого!"))
		return COMPONENT_TWOHANDED_BLOCK_WIELD

//Specific wield () hulk checks due to reflection chance for balance
/obj/item/twohanded/dualsaber/wield(obj/item/source, mob/living/carbon/user)
	hitsound = 'sound/weapons/blade1.ogg'
	w_class = w_class_on

/obj/item/twohanded/dualsaber/unwield(obj/item/source, mob/living/carbon/user)
	hitsound = SFX_SWING_HIT
	w_class = initial(w_class)

/obj/item/twohanded/dualsaber/IsReflect()
	if(HAS_TRAIT(src, TRAIT_WIELDED))
		return REFLECT_NORMAL

/obj/item/twohanded/dualsaber/update_icon_state()
	if(HAS_TRAIT(src, TRAIT_WIELDED))
		icon_state = "dualsaber[blade_color]1"
		set_light_on(TRUE)
		set_light_color(colormap[blade_color])
	else
		icon_state = "dualsaber0"
		set_light_on(FALSE)

/obj/item/twohanded/dualsaber/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !HAS_TRAIT(src, TRAIT_WIELDED))
		return .

	if(HAS_TRAIT(user, TRAIT_CLUMSY) && prob(40))
		to_chat(user, span_warning("Вы крутитесь на месте, теряете равновесие и напарываетесь на [declent_ru(ACCUSATIVE)]!"))
		user.take_organ_damage(20, 25)
		return .

	if(prob(50))
		INVOKE_ASYNC(src, GLOBAL_PROC_REF(jedi_spin), user)

/proc/jedi_spin(mob/living/user)
	for(var/i in list(NORTH, SOUTH, EAST, WEST, EAST, SOUTH, NORTH, SOUTH, EAST, WEST, EAST, SOUTH))
		user.setDir(i)
		if(i == WEST)
			user.SpinAnimation(7, 1)
		sleep(1)

/obj/item/twohanded/dualsaber/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "атакует", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(HAS_TRAIT(src, TRAIT_WIELDED))
		return ..()
	return HIT_RESULT_FAILED

/obj/item/twohanded/dualsaber/green
	blade_color = "green"

/obj/item/twohanded/dualsaber/red
	blade_color = "red"

/obj/item/twohanded/dualsaber/purple
	blade_color = "purple"

/obj/item/twohanded/dualsaber/blue
	blade_color = "blue"

/obj/item/twohanded/dualsaber/orange
	blade_color = "orange"

/obj/item/twohanded/dualsaber/darkblue
	blade_color = "darkblue"

/obj/item/twohanded/dualsaber/pink
	blade_color = "pink"

/obj/item/twohanded/dualsaber/yellow
	blade_color = "yellow"

/obj/item/twohanded/dualsaber/multitool_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	if(!hacked)
		hacked = TRUE
		to_chat(user, span_warning("2XRNBW_ENGAGE"))
		blade_color = "rainbow"
		update_icon()
	else
		to_chat(user, span_warning("Похоже на тройную радугу... хотя нет, показалось."))

//spears
/obj/item/twohanded/spear
	icon_state = "spearglass0"
	name = "spear"
	desc = "Оружие древней конструкции, хоть и изготовленное небрежно, но всё ещё остаётся смертоносным."
	force = 10
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	force_unwielded = 10
	force_wielded = 18
	throwforce = 20
	throw_speed = 4
	armour_penetration = 10
	materials = list(MAT_METAL = 1150, MAT_GLASS = 2075)
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("атаковал", "ткнул", "уколол", "поранил", "пронзил")
	sharp = TRUE
	embed_chance = 50
	embedded_ignore_throwspeed_threshold = TRUE
	no_spin_thrown = TRUE
	var/obj/item/grenade/explosive = null
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 50, ACID = 30)
	needs_permit = TRUE
	var/icon_prefix = "spearglass"

/obj/item/twohanded/spear/get_ru_names()
	return alist(
		NOMINATIVE = "копьё",
		GENITIVE = "копья",
		DATIVE = "копью",
		ACCUSATIVE = "копьё",
		INSTRUMENTAL = "копьём",
		PREPOSITIONAL = "копье",
	)

/obj/item/twohanded/spear/update_icon_state()
	icon_state = "[icon_prefix][HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/spear/CheckParts(list/parts_list)
	var/obj/item/shard/tip = locate() in parts_list
	if(istype(tip, /obj/item/shard/plasma))
		force_wielded = 19
		force_unwielded = 11
		throwforce = 21
		icon_prefix = "spearplasma"
	update_icon()
	qdel(tip)
	..()

/obj/item/twohanded/spear/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()
	if(!proximity_flag)
		return
	if(isturf(target)) //So you can actually melee with it
		return
	if(explosive && HAS_TRAIT(src, TRAIT_WIELDED))
		explosive.forceMove(target)
		explosive.prime()
		qdel(src)

/obj/item/twohanded/spear/throw_impact(atom/target, datum/thrownthing/throwingdatum)
	. = ..()
	if(explosive)
		explosive.prime()
		qdel(src)

/obj/item/twohanded/spear/bonespear	//Blatant imitation of spear, but made out of bone. Not valid for explosive modification.
	icon_state = "bone_spear0"
	name = "bone spear"
	desc = "Небрежно изготовленное, но смертоносное оружие. Венец современных технологий."
	force = 11
	force_unwielded = 11
	force_wielded = 20					//I have no idea how to balance
	throwforce = 22
	armour_penetration = 15				//Enhanced armor piercing
	icon_prefix = "bone_spear"

/obj/item/twohanded/spear/bonespear/get_ru_names()
	return alist(
		NOMINATIVE = "костяное копьё",
		GENITIVE = "костяного копья",
		DATIVE = "костяному копью",
		ACCUSATIVE = "костяное копьё",
		INSTRUMENTAL = "костяным копьём",
		PREPOSITIONAL = "костяном копье",
	)

/obj/item/twohanded/spear/bonespear/chitinspear //like a mix of a bone spear and bone axe, but more like a bone spear. And better.
	icon_state = "chitin_spear0"
	name = "chitin spear"
	desc = "Тщательно изготовленное копьё с острым краем, похожее на нагинату, отлично подходит как для рубящих ударов, так и для метания."
	force = 14
	force_unwielded = 14
	force_wielded = 24 // I have no idea about balance too
	armour_penetration = 20	
	throwforce = 26
	icon_prefix = "chitin_spear"

/obj/item/twohanded/spear/bonespear/chitinspear/get_ru_names()
	return alist(
		NOMINATIVE = "хитиновое копьё",
		GENITIVE = "хитинового копья",
		DATIVE = "хитиновому копью",
		ACCUSATIVE = "хитиновое копьё",
		INSTRUMENTAL = "хитиновым копьём",
		PREPOSITIONAL = "хитиновом копье",
	)

/obj/item/twohanded/spear/bonespear/magmite_spear //like a mix of a bone spear and bone axe, but more like a bone spear. And better.
	name = "magmite spear"
	desc = "Тщательно изготовленное копьё, сделанное из магмита. Оружие само тянет своего владельца вперед, позволяя совершать смертоносный рывок."
	hitsound = 'sound/effects/wounds/sizzle2.ogg'
	force = 16
	force_unwielded = 16
	force_wielded = 24
	armour_penetration = 20		
	damtype = "fire"
	throwforce = 45
	icon_state = "magmite_spear0"
	icon_prefix = "magmite_spear"
	lefthand_file = 'icons/mob/inhands/lavaland/lava_items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/lavaland/lava_items_righthand.dmi'
	resistance_flags = FIRE_PROOF | LAVA_PROOF

/obj/item/twohanded/spear/bonespear/magmite_spear/get_ru_names()
	return alist(
		NOMINATIVE = "магмитовое копьё",
		GENITIVE = "магмитового копья",
		DATIVE = "магмитовому копью",
		ACCUSATIVE = "магмитовое копьё",
		INSTRUMENTAL = "магмитовым копьём",
		PREPOSITIONAL = "магмитовом копье",
	)

/obj/item/twohanded/spear/bonespear/magmite_spear/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/lunge_attack, 1.4, 5, 6 SECONDS, FALSE)

/obj/item/twohanded/spear/bonespear/magmite_spear/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !HAS_TRAIT(src, TRAIT_WIELDED))
		return .

	if(ishuman(target))
		if(target.stat != DEAD)
			target.reagents.add_reagent(/datum/reagent/liquid_magmite, 3)

/obj/item/twohanded/spear/bonespear/her_biting_embrace
	name = "her biting embrace"
	desc = "Качественно созданное копьё, украшенное церемониальными узорами и использующее хвост донного угря в качестве наконечника. Настоящее произведение первобытного оружейного искусства."
	icon_state = "her_biting_embrace0"
	icon_prefix = "her_biting_embrace"
	lefthand_file = 'icons/mob/inhands/lavaland/lava_items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/lavaland/lava_items_righthand.dmi'
	force = 16
	force_unwielded = 16
	force_wielded = 24 // I have no idea about balance too
	armour_penetration = 20	
	throwforce = 45

/obj/item/twohanded/spear/bonespear/her_biting_embrace/get_ru_names()
	return alist(
		NOMINATIVE = "копьё \"Её Обжигающие Объятия\"",
		GENITIVE = "копья \"Её Обжигающие Объятия\"",
		DATIVE = "копью \"Её Обжигающие Объятия\"",
		ACCUSATIVE = "копьё \"Её Обжигающие Объятия\"",
		INSTRUMENTAL = "копьём \"Её Обжигающие Объятия\"",
		PREPOSITIONAL = "копьё \"Её Обжигающие Объятия\"",
	)

/obj/item/twohanded/spear/bonespear/her_biting_embrace/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !HAS_TRAIT(src, TRAIT_WIELDED))
		return .
	var/datum/status_effect/saw_bleed/bloodshed/A = target.has_status_effect(STATUS_EFFECT_BLOODSHED)
	if(!A)
		target.apply_status_effect(STATUS_EFFECT_BLOODSHED)
	else
		A.add_bleed(3)

/obj/item/twohanded/spear/plasma
	name = "plasma spear"
	icon_state = "spearplasma0"
	force = 11
	force_wielded = 19
	force_unwielded = 11
	throwforce = 21
	icon_prefix = "spearplasma"

//GREY TIDE
/obj/item/twohanded/spear/grey_tide
	name = "Grey Tide"
	desc = "Recovered from the aftermath of a revolt aboard Defense Outpost Theta Aegis, in which a seemingly endless tide of Assistants caused heavy casualities among Nanotrasen military forces."
	force_unwielded = 15
	force_wielded = 25

/obj/item/twohanded/spear/grey_tide/afterattack(atom/target, mob/living/user, proximity_flag, list/modifiers, status)
	. = ..()
	if(!proximity_flag)
		return
	user.faction |= "greytide([user.UID()])"
	if(isliving(target))
		var/mob/living/L = target
		if(istype (L, /mob/living/simple_animal/hostile/illusion))
			return
		if(!L.stat && prob(50))
			var/mob/living/simple_animal/hostile/illusion/M = new(user.loc)
			M.faction = user.faction.Copy()
			M.attack_sound = hitsound
			M.Copy_Parent(user, 100, user.health / 2.5, 12, 30)
			M.GiveTarget(L)

/obj/item/twohanded/spear/attackby(obj/item/I, mob/living/user, params)
	if(ishead(I))	//Putting heads on spears
		add_fingerprint(user)
		if(loc == user && !user.can_unEquip(src))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		user.visible_message(
			span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] насажива[PLUR_ET_YUT(user)] [I.declent_ru(ACCUSATIVE)] на копьё перед собой!"),
			span_notice("Вы насаживаете [I.declent_ru(ACCUSATIVE)] на копьё и устанавливаете его вертикально.")
		)
		var/obj/structure/headspear/trophy = new(get_turf(src))
		trophy.add_fingerprint(user)
		I.transform = matrix()
		var/image/head_olay = image(I.icon, I.icon_state)
		head_olay.copy_overlays(I)
		trophy.add_overlay(head_olay)
		I.forceMove(trophy)
		if(loc == user)
			user.temporarily_remove_item_from_inventory(src)
		forceMove(trophy)
		trophy.mounted_head = I
		trophy.contained_spear = src
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/headspear
	name = "head on a spear"
	desc = "Какое варварство."
	icon_state = "headspear"
	anchored = TRUE
	var/obj/item/organ/external/head/mounted_head = null
	var/obj/item/twohanded/spear/contained_spear = null

/obj/structure/headspear/get_ru_names()
	return alist(
		NOMINATIVE = "голова на копье",
		GENITIVE = "головы на копье",
		DATIVE = "голове на копье",
		ACCUSATIVE = "голову на копье",
		INSTRUMENTAL = "головой на копье",
		PREPOSITIONAL = "голове на копье",
	)

/obj/structure/headspear/Destroy()
	if(!obj_integrity)
		mounted_head.forceMove(loc)
		mounted_head = null
	else
		QDEL_NULL(mounted_head)
	QDEL_NULL(contained_spear)
	return ..()

/obj/structure/headspear/attack_hand(mob/living/user)
	user.visible_message(
		span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] сбива[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] ногой!"),
		span_danger("Вы с пинаете [declent_ru(ACCUSATIVE)], опрокидывая его!")
	)
	playsound(src, 'sound/weapons/genhit.ogg', 50, TRUE)
	var/turf/T = get_turf(src)
	if(contained_spear)
		contained_spear.forceMove(T)
		contained_spear = null
	if(mounted_head)
		mounted_head.forceMove(T)
		mounted_head = null
	qdel(src)

// DIY CHAINSAW
/obj/item/twohanded/chainsaw_handmade
	name = "chainsaw"
	desc = "A versatile power tool. Useful for limbing trees and delimbing humans."
	icon_state = "chainsaw_handmade0"
	flags = CONDUCT
	w_class = WEIGHT_CLASS_BULKY
	force = 13
	force_unwielded = 13
	force_wielded = 24
	throwforce = 13
	throw_range = 4
	materials = list(MAT_METAL = 13000)
	origin_tech = "materials=3;engineering=4;combat=2"
	attack_verb = list("пропилил", "порезал", "покромсал", "рубанул")
	hitsound = SFX_SWING_HIT
	sharp = TRUE
	embed_chance = 10
	embedded_ignore_throwspeed_threshold = TRUE
	actions_types = list(/datum/action/item_action/startchainsaw)
	var/datum/looping_sound/chainsaw/soundloop

/obj/item/twohanded/chainsaw_handmade/Initialize(mapload)
	. = ..()
	soundloop = new(src)

/obj/item/twohanded/chainsaw_handmade/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		swing_speed_mod = 2, \
		afterswing_slowdown = 0.3, \
		slowdown_duration = 1 SECONDS, \
		requires_wielded = TRUE, \
		no_multi_hit = TRUE, \
		swing_sound = SFX_CHAINSAW_SWING \
	)

/obj/item/twohanded/chainsaw_handmade/Destroy(force)
	QDEL_NULL(soundloop)
	return ..()

/obj/item/twohanded/chainsaw_handmade/wield(obj/item/source, mob/living/carbon/user)
	soundloop.start()
	hitsound = 'sound/weapons/chainsaw.ogg'
	to_chat(user, "Дёргая стартовый шнур [declent_ru(GENITIVE)], вы слышите нарастающее гудение.")

/obj/item/twohanded/chainsaw_handmade/unwield(obj/item/source, mob/living/carbon/user)
	soundloop.stop()
	hitsound = SFX_SWING_HIT
	to_chat(user, "Вы заглушаете [declent_ru(ACCUSATIVE)], и цепь останавливается.")

/obj/item/twohanded/chainsaw/update_icon_state()
	icon_state = "chainsaw_handmade[HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/chainsaw_handmade/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !HAS_TRAIT(src, TRAIT_WIELDED))
		return .

/obj/item/twohanded/chainsaw_handmade/doomslayer
	name = "OOOH BABY"
	desc = span_warning_alt("VRRRRRRR!!!")
	armour_penetration = 100
	force_wielded = 30

/obj/item/twohanded/chainsaw_handmade/doomslayer/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "атакует", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(attack_type == PROJECTILE_ATTACK)
		owner.visible_message(span_danger("Дальние атаки только сильнее злят [owner.declent_ru(ACCUSATIVE)]!"))
		playsound(src, SFX_BULLET_MISS_ALT, 75, 1)
		return HIT_RESULT_SUCCESS
	return HIT_RESULT_FAILED

///CHAINSAW///
/obj/item/twohanded/chainsaw
	icon_state = "chainsaw0"
	name = "Chainsaw"
	desc = "Идеально чтобы рубить деревья или ваших коллег."
	force = 15
	throwforce = 15
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_BULKY // can't fit in backpacks
	force_unwielded = 15 //still pretty robust
	force_wielded = 40  //you'll gouge their eye out! Or a limb...maybe even their entire body!
	armour_penetration = 35
	origin_tech = "materials=6;syndicate=4"
	attack_verb = list("пропилил", "порезал", "покромсал", "рубанул")
	sharp = TRUE
	embed_chance = 10
	embedded_ignore_throwspeed_threshold = TRUE
	var/datum/looping_sound/chainsaw/soundloop
	COOLDOWN_DECLARE(revs_cooldown)

/obj/item/twohanded/chainsaw/get_ru_names()
	return alist(
		NOMINATIVE = "бензопила",
		GENITIVE = "бензопилы",
		DATIVE = "бензопиле",
		ACCUSATIVE = "бензопилу",
		INSTRUMENTAL = "бензопилой",
		PREPOSITIONAL = "бензопиле",
	)

/obj/item/twohanded/chainsaw/Initialize(mapload)
	. = ..()
	soundloop = new(src)
	RegisterSignal(src, COMSIG_ITEM_SWAP_BLOCKED, PROC_REF(on_swap_blocked))

/obj/item/twohanded/chainsaw/proc/on_swap_blocked()
	SIGNAL_HANDLER

	if(!COOLDOWN_FINISHED(src, revs_cooldown))
		return

	COOLDOWN_START(src, revs_cooldown, 10 SECONDS)
	playsound(src, 'sound/weapons/chainsawrevs.ogg', 75, FALSE)

/obj/item/twohanded/chainsaw/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 180, \
		swing_speed_mod = 2.5, \
		afterswing_slowdown = 0.3, \
		slowdown_duration = 1 SECONDS, \
		requires_wielded = TRUE, \
		swing_sound = SFX_CHAINSAW_SWING \
	)

/obj/item/twohanded/chainsaw/Destroy(force)
	UnregisterSignal(src, COMSIG_ITEM_SWAP_BLOCKED)
	QDEL_NULL(soundloop)
	return ..()

/obj/item/twohanded/chainsaw/wield(obj/item/source, mob/living/carbon/user)
	soundloop.start()
	hitsound = 'sound/weapons/chainsaw.ogg'
	to_chat(user, "Дёргая стартовый шнур [declent_ru(GENITIVE)], вы слышите нарастающее гудение.")
	ADD_TRAIT(src, TRAIT_NODROP, CHAINSAW_TRAIT)

/obj/item/twohanded/chainsaw/unwield(obj/item/source, mob/living/carbon/user)
	soundloop.stop()
	hitsound = SFX_SWING_HIT
	to_chat(user, "Вы заглушаете [declent_ru(ACCUSATIVE)], и цепь останавливается.")
	REMOVE_TRAIT(src, TRAIT_NODROP, CHAINSAW_TRAIT)

/obj/item/twohanded/chainsaw/update_icon_state()
	icon_state = "chainsaw[HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/chainsaw/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !HAS_TRAIT(src, TRAIT_WIELDED))
		return .

	if(!isrobot(target))
		target.Knockdown(2 SECONDS)
	if(!ishuman(target))
		return
	var/mob/living/carbon/human/amputee = target
	var/obj/item/organ/external/target_limb = amputee.get_organ(user.zone_selected)
	var/damage_cap = 60
	if(target_limb == BODY_ZONE_HEAD)
		damage_cap = 85
	if(!(target_limb?.brute_dam >= damage_cap))
		return
	target_limb.droplimb()

// SINGULOHAMMER
/obj/item/twohanded/singularityhammer
	name = "singularity hammer"
	desc = "The pinnacle of close combat technology, the hammer harnesses the power of a miniaturized singularity to deal crushing blows."
	icon_state = "mjollnir0"
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BACK
	force = 5
	force_unwielded = 5
	force_wielded = 20
	throwforce = 15
	throw_range = 1
	w_class = WEIGHT_CLASS_HUGE
	armor = list(MELEE = 50, BULLET = 50, LASER = 50, ENERGY = 0, BOMB = 50, BIO = 0, FIRE = 100, ACID = 100)
	resistance_flags = FIRE_PROOF | ACID_PROOF
	var/charged = 5
	origin_tech = "combat=4;bluespace=4;plasmatech=7"

/obj/item/twohanded/singularityhammer/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/twohanded/singularityhammer/ComponentInitialize()
	. = ..()
	// hammer, but multi hit allowed for it is a MAGIC weapon
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 360, \
		swing_speed_mod = 2.5, \
		afterswing_slowdown = 0.3, \
		slowdown_duration = 1 SECONDS, \
		requires_wielded = TRUE, \
		swing_sound = SFX_BLUNT_SWING_HEAVY \
	)

/obj/item/twohanded/singularityhammer/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/twohanded/singularityhammer/process()
	if(charged < 5)
		charged++

/obj/item/twohanded/singularityhammer/update_icon_state()  //Currently only here to fuck with the on-mob icons.
	icon_state = "mjollnir[HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/singularityhammer/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()
	if(!proximity_flag || charged < 5 || !HAS_TRAIT(src, TRAIT_WIELDED))
		return

	charged = 0
	var/turf/target_turf = get_turf(target)
	playsound(target_turf, 'sound/weapons/marauder.ogg', 50, TRUE)

	if(isliving(target))
		var/mob/living/victim = target
		victim.take_organ_damage(20)

	for(var/atom/pulled_thing as anything in (orange(5, target_turf) - user))
		pulled_thing.singularity_hammer_act(target_turf)

/atom/proc/singularity_hammer_act(turf/pull)
	return

/atom/movable/singularity_hammer_act(turf/pull)
	if(anchored)
		return

	unbuckle_all_mobs()

	for(var/a in 1 to 3)
		if(!step_towards(src, pull))
			return

/mob/dead/observer/singularity_hammer_act(turf/pull)
	return

/mob/living/singularity_hammer_act(turf/pull)
	if(HAS_TRAIT(src, TRAIT_NEGATES_GRAVITY))
		return

	buckled?.unbuckle_mob(src)
	Weaken(2 SECONDS)
	..()

/obj/item/twohanded/mjollnir
	name = "Mjolnir"
	desc = "A weapon worthy of a god, able to strike with the force of a lightning bolt. It crackles with barely contained energy."
	icon_state = "mjollnir0"
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BACK
	force = 5
	force_unwielded = 5
	force_wielded = 25
	throwforce = 30
	w_class = WEIGHT_CLASS_HUGE
	//var/charged = 5
	origin_tech = "combat=4;powerstorage=7"

/obj/item/twohanded/mjollnir/ComponentInitialize()
	. = ..()
	// no multi hits since this is pretty much strong weapon already
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 180, \
		swing_speed_mod = 2.5, \
		afterswing_slowdown = 0.3, \
		slowdown_duration = 1 SECONDS, \
		requires_wielded = TRUE, \
		no_multi_hit = TRUE, \
		swing_sound = SFX_BLUNT_SWING_HEAVY \
	)

/obj/item/twohanded/mjollnir/proc/yeet_shock(mob/living/target)
	target.Stun(4 SECONDS)
	do_sparks(5, TRUE, target.loc)
	target.visible_message(
		span_danger("[DECLENT_RU_CAP(target, NOMINATIVE)] поражён[GEND_A_O_Y(target)] разрядом [declent_ru(GENITIVE)]!"),
		span_userdanger("Мощный разряд пронзает ваше тело, отбрасывая вас!"),
		span_hear("Раздаётся оглушительный электрический треск!")
	)
	var/atom/throw_target = get_edge_target_turf(target, get_dir(src, get_step_away(target, src)))
	INVOKE_ASYNC(target, TYPE_PROC_REF(/atom/movable, throw_at), throw_target, 200, 4)

/obj/item/twohanded/mjollnir/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !HAS_TRAIT(src, TRAIT_WIELDED))
		return .
	yeet_shock(target)

/obj/item/twohanded/mjollnir/throw_impact(atom/target, datum/thrownthing/throwingdatum)
	. = ..()
	if(!QDELETED(target) && isliving(target))
		yeet_shock(target)

/obj/item/twohanded/mjollnir/update_icon_state()  //Currently only here to fuck with the on-mob icons.
	icon_state = "mjollnir[HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/knighthammer
	name = "singuloth knight's hammer"
	desc = "A hammer made of sturdy metal with a golden skull adorned with wings on either side of the head. <br>This weapon causes devastating damage to those it hits due to a power field sustained by a mini-singularity inside of the hammer."
	icon_state = "knighthammer0"
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BACK
	force = 5
	force_unwielded = 5
	force_wielded = 30
	throwforce = 15
	throw_range = 1
	w_class = WEIGHT_CLASS_HUGE
	var/charged = 5
	origin_tech = "combat=5;bluespace=4"

/obj/item/twohanded/knighthammer/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/twohanded/knighthammer/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 180, \
		swing_speed_mod = 2.5, \
		afterswing_slowdown = 0.3, \
		slowdown_duration = 1 SECONDS, \
		requires_wielded = TRUE, \
		no_multi_hit = TRUE, \
		swing_sound = SFX_BLUNT_SWING_HEAVY \
	)

/obj/item/twohanded/knighthammer/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/twohanded/knighthammer/process()
	if(charged < 5)
		charged++

/obj/item/twohanded/knighthammer/update_icon_state()  //Currently only here to fuck with the on-mob icons.
	icon_state = "knighthammer[HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/knighthammer/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()
	if(!proximity_flag)
		return
	if(charged == 5)
		charged = 0
		if(isliving(target))
			var/mob/living/Z = target
			if(Z.health >= 1)
				Z.visible_message(
					span_danger("[DECLENT_RU_CAP(Z, NOMINATIVE)] отброшен[GEND_A_O_Y(Z)] сокрушительным ударом [declent_ru(GENITIVE)]!"),
					span_userdanger("Мощный удар разрывает ваше тело и отшвыривает вас!"),
					span_danger("Слышен глухой удар и хлюпающий звук разрыва плоти!")
				)
				var/atom/throw_target = get_edge_target_turf(Z, get_dir(src, get_step_away(Z, src)))
				Z.throw_at(throw_target, 200, 4)
				playsound(user, 'sound/weapons/marauder.ogg', 50, TRUE)
			else if(HAS_TRAIT(src, TRAIT_WIELDED) && Z.health < 1)
				Z.visible_message(
					span_danger("[DECLENT_RU_CAP(Z, NOMINATIVE)] разрыва[PLUR_ET_YUT(Z)]ся на куски силой [declent_ru(GENITIVE)]!"),
					span_userdanger("Вы чувствуете, как ваше тело разрывается на куски!"),
					span_danger("Слышен мощный удар и звук разрывающейся плоти!")
				)
				Z.gib()
				playsound(user, 'sound/weapons/marauder.ogg', 50, TRUE)
		if(HAS_TRAIT(src, TRAIT_WIELDED))
			if(iswallturf(target))
				var/turf/simulated/wall/Z = target
				Z.ex_act(EXPLODE_HEAVY)
				charged = 3
				playsound(user, 'sound/weapons/marauder.ogg', 50, TRUE)
			else if(isstructure(target) || ismecha(target))
				var/obj/Z = target
				Z.ex_act(EXPLODE_HEAVY)
				charged = 3
				playsound(user, 'sound/weapons/marauder.ogg', 50, TRUE)

/obj/item/twohanded/pitchfork
	icon_state = "pitchfork0"
	name = "pitchfork"
	desc = "A simple tool used for moving hay."
	force = 7
	throwforce = 15
	w_class = WEIGHT_CLASS_BULKY
	force_unwielded = 7
	force_wielded = 15
	attack_verb = list("атаковал", "пронзил", "проколол")
	hitsound = 'sound/weapons/bladeslice.ogg'
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 30)
	resistance_flags = FIRE_PROOF

/obj/item/twohanded/pitchfork/demonic
	name = "demonic pitchfork"
	desc = "Красные вилы. Похоже, это инструмент дьявола."
	force = 19
	throwforce = 24
	force_unwielded = 19
	force_wielded = 25
	block_type = MELEE_ATTACKS
	light_system = OVERLAY_LIGHT
	light_range = 3
	light_power = 6
	siemens_coefficient = 0
	light_color = LIGHT_COLOR_FLARE
	gender = PLURAL

/obj/item/twohanded/pitchfork/demonic/get_ru_names()
	return alist(
		NOMINATIVE = "демонические вилы",
		GENITIVE = "демонических вил",
		DATIVE = "демоническим вилам",
		ACCUSATIVE = "демонические вилы",
		INSTRUMENTAL = "демоническими вилами",
		PREPOSITIONAL = "демонических вилах",
	)

/obj/item/twohanded/pitchfork/demonic/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.5, _parryable_attack_types = NON_PROJECTILE_ATTACKS, _requires_two_hands = TRUE)

/obj/item/twohanded/pitchfork/demonic/greater
	force = 24
	throwforce = 50
	force_unwielded = 24
	force_wielded = 34

/obj/item/twohanded/pitchfork/demonic/ascended
	force = 100
	throwforce = 100
	force_unwielded = 100
	force_wielded = 500000 // Kills you DEAD.

/obj/item/twohanded/pitchfork/demonic/greater/krampus/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag || !HAS_TRAIT(src, TRAIT_WIELDED))
		return

	if(is_airlock(target))
		var/obj/machinery/door/airlock/airlock = target
		user.visible_message(span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] разрушает [target.declent_ru(ACCUSATIVE)] с помощью [declent_ru(INSTRUMENTAL)]"))
		playsound(target, 'sound/magic/Disintegrate.ogg', 100, TRUE)
		airlock.deconstruct()
		return TRUE
	return ..()

/obj/item/twohanded/pitchfork/update_icon_state()
	icon_state = "pitchfork[HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/pitchfork/suicide_act(mob/user)
	user.visible_message(span_suicide("[DECLENT_RU_CAP(user, NOMINATIVE)] пронза[PLUR_ET_YUT(user)] свой живот [declent_ru(INSTRUMENTAL)]! Похоже, [GEND_HE_SHE(user)] пытается покончить с собой..."))
	return BRUTELOSS

/obj/item/twohanded/pitchfork/demonic/pickup(mob/user)
	. = ..()
	if(!isliving(user))
		return

	var/mob/living/living_user = user

	if(living_user.mind?.has_antag_datum(/datum/antagonist/devil) || living_user.mind.soulOwner != living_user.mind || isdevil(living_user)) //Burn hands unless they are a devil or have sold their soul
		return

	living_user.visible_message(span_warning("Когда [living_user.declent_ru(NOMINATIVE)] поднима[PLUR_ET_YUT(living_user)] [declent_ru(ACCUSATIVE)], [GEND_HIS_HER(living_user)] руки на мгновение загораются."), \
					span_warning("Когда вы поднимаете [declent_ru(ACCUSATIVE)], ваши руки воспламеняются, напоминая вам обо всех ваших прошлых грехах."))

	if(!ishuman(living_user))
		living_user.adjustFireLoss(rand(living_user.health / 4, force))
		return

	var/mob/living/carbon/human/human = living_user
	human.apply_damage(rand(living_user.health / 4, living_user.health / 2), BURN, pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))

/obj/item/twohanded/pitchfork/demonic/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()

	if(!ATTACK_CHAIN_SUCCESS_CHECK(.))
		return .

	if(user.mind?.has_antag_datum(/datum/antagonist/devil) || (user.mind.soulOwner != user.mind) || isdevil(user))
		return .

	to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] пылают в ваших руках!"))
	user.apply_damage(rand(user.health / 2, force), BURN, pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))

// It's no fun being the lord of all hell if you can't get out of a simple room
/obj/item/twohanded/pitchfork/demonic/ascended/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag || !HAS_TRAIT(src, TRAIT_WIELDED))
		return

	if(iswallturf(target))
		var/turf/simulated/wall/wall = target
		user.visible_message(span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] разрушает [target.declent_ru(ACCUSATIVE)] с помощью [declent_ru(INSTRUMENTAL)]"))
		playsound(target, 'sound/magic/Disintegrate.ogg', 100, TRUE)
		wall.dismantle_wall(TRUE)
		return TRUE

	if(ismineralturf(target))
		var/turf/simulated/mineral/mineral = target
		user.visible_message(span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] разрушает [target.declent_ru(ACCUSATIVE)] с помощью [declent_ru(INSTRUMENTAL)]"))
		playsound(target, 'sound/magic/Disintegrate.ogg', 100, TRUE)
		mineral.gets_drilled(user)
		return TRUE

	..()

/obj/item/twohanded/bamboospear
	icon_state = "bamboo_spear0"
	name = "bamboo spear"
	desc = "A haphazardly-constructed bamboo stick with a sharpened tip, ready to poke holes into unsuspecting people."
	force = 10
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	force_unwielded = 10
	force_wielded = 18
	throwforce = 22
	throw_speed = 4
	armour_penetration = 10
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("атаковал", "ткнул", "уколол", "пронзил")
	sharp = TRUE
	embed_chance = 50
	embedded_ignore_throwspeed_threshold = TRUE

/obj/item/twohanded/bamboospear/update_icon_state()
	icon_state = "bamboo_spear[HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/sechammer
	name = "tactical sledgehammer"
	desc = "Тяжёлая кувалда, используемая силовыми структурами \"Нанотрейзен\". Удобная эргономичная рукоятка обеспечивает надёжный хват, а боёк кувалды увеличенной массы позволяет наносить мощные и точные удары, что делает её отличным инструментом для разрушения препятствий и создания брешей в стенах. Хотя конструкция и является слишком неудобной для эффективного использования в качестве оружия, силы удара достаточно, чтобы раздробить любую кость в теле гуманоида."
	gender = FEMALE
	icon_state = "sechammer0"
	throwforce = 20
	throw_range = 2
	w_class = WEIGHT_CLASS_BULKY
	attack_speed = 1.6 SECONDS
	force_unwielded = 15
	force_wielded = 35
	armour_penetration = 40
	attack_verb = list("атаковал", "ударил", "шибанул", "долбанул", "припечатал")
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 50)
	resistance_flags = FIRE_PROOF
	item_flags = SLOWS_WHILE_IN_HAND

	var/wall_damage = 35
	var/extra_girder_damage = 65
	var/extra_door_damage = 25

	var/stamina_drain = 8
	var/max_stamina_damage = 40

/obj/item/twohanded/sechammer/get_ru_names()
	return alist(
		NOMINATIVE = "тактическая кувалда",
		GENITIVE = "тактической кувалды",
		DATIVE = "тактической кувалде",
		ACCUSATIVE = "тактическую кувалду",
		INSTRUMENTAL = "тактической кувалдой",
		PREPOSITIONAL = "тактической кувалде",
	)

/obj/item/twohanded/sechammer/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 180, \
		swing_speed_mod = 1.75, \
		afterswing_slowdown = 0.3, \
		slowdown_duration = 1 SECONDS, \
		requires_wielded = TRUE, \
		no_multi_hit = TRUE, \
		swing_sound = SFX_BLUNT_SWING_HEAVY \
	)

/obj/item/twohanded/sechammer/update_icon_state()
	icon_state = "sechammer[HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/sechammer/wield(obj/item/source, mob/living/carbon/user)
	slowdown = 0.5

/obj/item/twohanded/sechammer/unwield(obj/item/source, mob/living/carbon/user)
	slowdown = 0

/obj/item/twohanded/sechammer/pre_attackby(atom/target, mob/living/user, params)
	. = ..()
	if(user.getStaminaLoss() >= max_stamina_damage)
		balloon_alert(user, "вы слишком устали!")
		return .|ATTACK_CHAIN_BLOCKED

/obj/item/twohanded/sechammer/afterattack(atom/target, mob/living/user, proximity_flag, list/modifiers, status)
	. = ..()
	if(!proximity_flag || !HAS_TRAIT(src, TRAIT_WIELDED))
		return
	if(iswallturf(target))
		var/turf/simulated/wall/W = target
		user.changeNext_move(attack_speed)
		user.do_attack_animation(src)
		playsound(src, 'sound/weapons/smash.ogg', 50, TRUE)
		W.take_damage(wall_damage)
	if(user.getStaminaLoss() < max_stamina_damage)
		if(istype(target, /obj/structure/girder))
			var/obj/structure/G = target
			G.take_damage(extra_girder_damage)
		else if(is_door(target))
			var/obj/machinery/D = target
			D.take_damage(extra_door_damage)
	user.adjustStaminaLoss(stamina_drain)
