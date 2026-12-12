/obj/item/melee/energy
	abstract_type = /obj/item/melee/energy
	stealthy_audio = TRUE //Most of these are antag weps so we dont want them to be /too/ overt.
	w_class = WEIGHT_CLASS_SMALL
	hitsound = 'sound/weapons/blade1.ogg' // Probably more appropriate than the previous hitsound. -- Dave
	usesound = 'sound/weapons/blade1.ogg'
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 30)
	resistance_flags = FIRE_PROOF
	item_flags = NOSHARPENING
	light_power = 2
	light_range = 2
	light_system = OVERLAY_LIGHT
	light_on = FALSE
	heat = T3500K
	kinetic_force = 18
	var/force_on = 30 //force when active
	var/throwforce_on = 20
	var/faction_bonus_force = 0 //Bonus force dealt against certain factions
	var/list/nemesis_factions //Any mob with a faction that exists in this list will take bonus damage/effects
	var/w_class_on = WEIGHT_CLASS_BULKY
	var/icon_state_on
	var/list/attack_verb_on = list("атаковал", "полоснул", "уколол", "поранил", "порезал")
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

/obj/item/melee/energy/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	var/nemesis_faction = FALSE
	if(LAZYLEN(nemesis_factions))
		for(var/faction in target.faction)
			if(faction in nemesis_factions)
				nemesis_faction = TRUE
				force += faction_bonus_force
				nemesis_effects(user, target)
				break
	. = ..()
	if(nemesis_faction)
		force -= faction_bonus_force

/obj/item/melee/energy/suicide_act(mob/user)
	user.visible_message(pick(span_suicide("[user] is slitting [user.p_their()] stomach open with the [name]! It looks like [user.p_theyre()] trying to commit seppuku."), \
						span_suicide("[user] is falling on the [name]! It looks like [user.p_theyre()] trying to commit suicide.")))
	return BRUTELOSS|FIRELOSS

/obj/item/melee/energy/update_icon_state()
	if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
		icon_state = initial(icon_state)
		set_light_on(FALSE)
		return
	if(icon_state_on)
		icon_state = icon_state_on
		set_light_on(TRUE)
		set_light_color(light_color == item_color ? colormap[item_color] : null)
	else
		icon_state = "sword[item_color]"
		set_light_on(TRUE)
		set_light_color(colormap[item_color])
	update_equipped_item(update_speedmods = FALSE)

/obj/item/melee/energy/attack_self(mob/living/carbon/user)
	if(HAS_TRAIT(user, TRAIT_CLUMSY) && prob(50))
		to_chat(user, span_warning("You accidentally cut yourself with [src], like a doofus!"))
		user.take_organ_damage(5,5)
	if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
		ADD_TRAIT(src, TRAIT_ITEM_ACTIVE, GENERIC_TRAIT)
		force = force_on
		throwforce = throwforce_on
		hitsound = 'sound/weapons/blade1.ogg'
		throw_speed = 4
		w_class = w_class_on
		playsound(user, 'sound/weapons/saberon.ogg', 35, TRUE) //changed it from 50% volume to 35% because deafness
		to_chat(user, span_notice("[src] is now active."))
	else
		REMOVE_TRAIT(src, TRAIT_ITEM_ACTIVE, GENERIC_TRAIT)
		force = initial(force)
		throwforce = initial(throwforce)
		hitsound = initial(hitsound)
		throw_speed = initial(throw_speed)
		if(length(attack_verb_on))
			attack_verb = list()
		w_class = initial(w_class)
		playsound(user, 'sound/weapons/saberoff.ogg', 35, TRUE)  //changed it from 50% volume to 35% because deafness
		to_chat(user, span_notice("[src] can now be concealed."))
	add_fingerprint(user)
	update_icon(UPDATE_ICON_STATE)

/obj/item/melee/energy/get_temperature()
	if(HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
		return 3500
	return 0

/obj/item/melee/energy/axe
	name = "energy axe"
	desc = "An energised battle axe."
	icon_state = "axe0"
	icon_state_on = "axe1"
	force = 40
	force_on = 150
	throwforce = 25
	throwforce_on = 30
	throw_speed = 3
	throw_range = 5
	w_class = WEIGHT_CLASS_NORMAL
	w_class_on = WEIGHT_CLASS_HUGE
	hitsound = 'sound/weapons/bladeslice.ogg'
	flags = CONDUCT
	armour_penetration = 100
	origin_tech = "combat=4;magnets=3"
	attack_verb = list("атаковал", "рубанул", "поранил", "порезал")
	attack_verb_on = list()
	sharp = 1
	kinetic_force = 640

/obj/item/melee/energy/axe/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		swing_sound = SFX_CHOP_SWING_LIGHT \
	)

/obj/item/melee/energy/axe/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] swings the [name] towards [user.p_their()] head! It looks like [user.p_theyre()] trying to commit suicide."))
	return BRUTELOSS|FIRELOSS

/obj/item/melee/energy/sword
	name = "energy sword"
	desc = "May the force be within you."
	icon_state = "sword0"
	throw_speed = 3
	throw_range = 5
	hitsound = SFX_SWING_HIT
	embed_chance = 0
	armour_penetration = 35
	kinetic_reference_force = 3
	origin_tech = "combat=3;magnets=4;syndicate=4"
	sharp = TRUE
	var/hacked = FALSE

/obj/item/melee/energy/sword/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		afterswing_slowdown = 0, \
		swing_sound = SFX_ENERGY_SWORD_SWING \
	)

/obj/item/melee/energy/sword/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.5, _parryable_attack_types = ALL_ATTACK_TYPES, _requires_activation = TRUE)

/obj/item/melee/energy/sword/Initialize(mapload)
	. = ..()
	if(item_color == null)
		item_color = pick("red", "blue", "green", "purple", "yellow", "pink", "darkblue", "orange")

/obj/item/melee/energy/sword/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
		return ..()
	return HIT_RESULT_FAILED

/obj/item/melee/energy/sword/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()

	if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE) || !throwingdatum || !ishuman(hit_atom))
		return

	var/mob/living/carbon/human/victim = hit_atom
	var/mob/thrower = throwingdatum.get_thrower()
	if(!thrower)
		return

	var/force_user = istype(thrower.mind?.martial_art, /datum/martial_art/force)
	if(!force_user || thrower == hit_atom)
		return

	var/zone = throwingdatum.target_zone
	var/static/list/vital_zones = list(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH)
	if(zone in vital_zones)
		var/static/list/no_vital_zones = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAIL, BODY_ZONE_WING, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
		zone = pick(no_vital_zones)

	var/obj/item/organ/external/limb = victim.get_organ(zone)
	if(!limb || limb.cannot_amputate || !prob(FORCE_THROW_DROPLIMB_CHANCE))
		return

	limb.droplimb()

/obj/item/melee/energy/sword/cyborg
	var/hitcost = 50

/obj/item/melee/energy/sword/cyborg/attack(mob/living/target, mob/living/silicon/robot/user, params, def_zone, skip_attack_anim = FALSE)
	if(!user.cell)
		return ATTACK_CHAIN_PROCEED
	if(HAS_TRAIT(src, TRAIT_ITEM_ACTIVE) && !user.cell.use(hitcost))
		attack_self(user)
		to_chat(user, span_warning("It's out of charge!"))
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/melee/energy/sword/cyborg/saw //Used by medical Syndicate cyborgs
	name = "energy saw"
	desc = "For heavy duty cutting. It has a carbon-fiber blade in addition to a toggleable hard-light edge to dramatically increase sharpness."
	force = 18 //About as much as a spear
	hitsound = 'sound/weapons/circsawhit.ogg'
	icon = 'icons/obj/surgery.dmi'
	icon_state = "esaw_0"
	icon_state_on = "esaw_1"
	hitcost = 75 //Costs more than a standard cyborg esword
	item_color = null
	w_class = WEIGHT_CLASS_NORMAL
	tool_behaviour = TOOL_SAW
	kinetic_force = 180

/obj/item/melee/energy/sword/cyborg/saw/Initialize(mapload)
	. = ..()
	item_color = null

/obj/item/melee/energy/sword/cyborg/saw/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	return HIT_RESULT_FAILED

/obj/item/melee/energy/sword/saber

/obj/item/melee/energy/sword/saber/blue
	item_color = "blue"

/obj/item/melee/energy/sword/saber/purple
	item_color = "purple"

/obj/item/melee/energy/sword/saber/green
	item_color = "green"

/obj/item/melee/energy/sword/saber/red
	item_color = "red"

/obj/item/melee/energy/sword/saber/darkblue
	item_color = "darkblue"

/obj/item/melee/energy/sword/saber/orange
	item_color = "orange"

/obj/item/melee/energy/sword/saber/pink
	item_color = "pink"

/obj/item/melee/energy/sword/saber/yellow
	item_color = "yellow"

/obj/item/melee/energy/sword/saber/attackby(obj/item/I, mob/living/user, params)
	if(istype(I, /obj/item/melee/energy/sword/saber))
		add_fingerprint(user)
		if(I == src)
			to_chat(user, span_warning("You try to attach the end of the plastic sword to... itself. You're not very smart, are you?"))
			user.apply_damage(10, BRAIN)
			return ATTACK_CHAIN_PROCEED
		if(loc == user && !user.can_unEquip(src))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ATTACK_CHAIN_PROCEED
		to_chat(user,  span_notice("You attach the ends of the two energy swords, making a single double-bladed weapon! You're cool."))
		var/obj/item/twohanded/dualsaber/dual_saber = new(drop_location())
		if(hacked) // That's right, we'll only check the "original" esword.
			dual_saber.hacked = TRUE
			dual_saber.blade_color = "rainbow"
		user.temporarily_remove_item_from_inventory(src)
		user.put_in_hands(dual_saber, ignore_anim = FALSE)
		qdel(I)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/melee/energy/sword/saber/multitool_act(mob/living/user, obj/item/I)
	. = TRUE
	if(hacked)
		to_chat(user, span_warning("It's already fabulous!"))
		return .
	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .
	hacked = TRUE
	item_color = "rainbow"
	to_chat(user, span_warning("RNBW_ENGAGE"))
	update_icon(UPDATE_ICON_STATE)

/obj/item/melee/energy/sword/saber/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
		return HIT_RESULT_FAILED
	. = ..()
	if(!.) // they did not block the attack
		return
	if(isprojectile(hitby))
		var/obj/projectile/P = hitby
		if(P.reflectability == REFLECTABILITY_NEVER) //only 1 magic spell does this, but hey, needed
			owner.visible_message(span_danger("[owner] blocks [attack_text] with [src]!"))
			playsound(src, 'sound/weapons/effects/ric3.ogg', 100, TRUE)
			return HIT_RESULT_SUCCESS
		owner.visible_message(span_danger("[owner] parries [attack_text] with [src]!"))
		add_attack_logs(P.firer, src, "hit by [P.type] but got parried by [src]")
		return HIT_RESULT_REFLECY_BACK
	return HIT_RESULT_SUCCESS

/obj/item/melee/energy/sword/pirate
	name = "energy cutlass"
	desc = "Arrrr matey."
	icon_state = "cutlass0"
	icon_state_on = "cutlass1"
	light_color = COLOR_SOFT_RED

/obj/item/melee/energy/blade
	name = "energy blade"
	desc = "A concentrated beam of energy in the shape of a blade. Very stylish... and lethal."
	icon_state = "blade"
	force = 30	//Normal attacks deal esword damage
	throwforce = 1//Throwing or dropping the item deletes it.
	throw_speed = 3
	throw_range = 1
	w_class = WEIGHT_CLASS_BULKY //So you can't hide it in your pocket or some such.
	sharp = 1

/obj/item/melee/energy/blade/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		afterswing_slowdown = 0, \
		swing_sound = SFX_ENERGY_SWORD_SWING \
	)

/obj/item/melee/energy/blade/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_ITEM_ACTIVE, ROUNDSTART_TRAIT)

/obj/item/melee/energy/blade/attack_self(mob/user)
	return

/obj/item/melee/energy/blade/hardlight
	name = "hardlight blade"
	desc = "An extremely sharp blade made out of hard light. Packs quite a punch."
	icon_state = "lightblade"
	item_state = "lightblade"

/obj/item/melee/energy/proc/nemesis_effects(mob/living/user, mob/living/target)
	return

/obj/item/melee/energy/cleaving_saw
	name = "cleaving saw"
	desc = "This saw, effective at drawing the blood of beasts, transforms into a long cleaver that makes use of centrifugal force."
	force = 12
	force_on = 20 //force when active
	throwforce = 20
	icon = 'icons/obj/lavaland/artefacts.dmi'
	lefthand_file = 'icons/mob/inhands/64x64_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/64x64_righthand.dmi'
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	icon_state = "cleaving_saw"
	icon_state_on = "cleaving_saw_open"
	slot_flags = ITEM_SLOT_BELT
	var/attack_verb_off = list("атаковал", "пропилил", "поранил", "порезал")
	attack_verb_on = list("рубанул", "полоснул")
	hitsound = 'sound/weapons/bladeslice.ogg'
	w_class = WEIGHT_CLASS_BULKY
	sharp = TRUE
	faction_bonus_force = 30
	nemesis_factions = list("mining", "boss")
	var/transform_cooldown
	var/swiping = FALSE

/obj/item/melee/energy/cleaving_saw/nemesis_effects(mob/living/user, mob/living/target)
	if(istype(target, /mob/living/simple_animal/hostile/asteroid/elite)) // you get the bonus damage, but the bleed buildup is too much.
		return
	var/datum/status_effect/saw_bleed/B = target.has_status_effect(STATUS_EFFECT_SAWBLEED)
	if(!B)
		if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE)) //This isn't in the above if-check so that the else doesn't care about active
			target.apply_status_effect(STATUS_EFFECT_SAWBLEED)
	else
		B.add_bleed(B.bleed_buildup)

/obj/item/melee/energy/cleaving_saw/attack_self(mob/living/carbon/user)
	transform_weapon(user)

/obj/item/melee/energy/cleaving_saw/proc/transform_weapon(mob/living/user, supress_message_text)
	if(transform_cooldown > world.time)
		return FALSE

	transform_cooldown = world.time + (attack_speed * 0.5)
	user.changeNext_move(attack_speed * 0.25)

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(HAS_TRAIT(H, TRAIT_CLUMSY) && prob(50))
			to_chat(H, span_warning("You accidentally cut yourself with [src], like a doofus!"))
			H.take_organ_damage(10,10)
	if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
		ADD_TRAIT(src, TRAIT_ITEM_ACTIVE, GENERIC_TRAIT)
		force = force_on
		throwforce = throwforce_on
		hitsound = 'sound/weapons/bladeslice.ogg'
		throw_speed = 4
		if(length(attack_verb_on))
			attack_verb = attack_verb_on
		w_class = w_class_on
		playsound(user, 'sound/magic/fellowship_armory.ogg', 35, TRUE, frequency = 90000 - (HAS_TRAIT(src, TRAIT_ITEM_ACTIVE) * 30000))
		to_chat(user, span_notice("You open [src]. It will now cleave enemies in a wide arc and deal additional damage to fauna."))
	else
		REMOVE_TRAIT(src, TRAIT_ITEM_ACTIVE, GENERIC_TRAIT)
		force = initial(force)
		throwforce = initial(throwforce)
		hitsound = initial(hitsound)
		throw_speed = initial(throw_speed)
		if(length(attack_verb_on))
			attack_verb = list()
		w_class = initial(w_class)
		playsound(user, 'sound/magic/fellowship_armory.ogg', 35, TRUE)  //changed it from 50% volume to 35% because deafness
		to_chat(user, span_notice("You close [src]. It will now attack rapidly and cause fauna to bleed."))
	update_icon(UPDATE_ICON_STATE)
	add_fingerprint(user)

/obj/item/melee/energy/cleaving_saw/examine(mob/user)
	. = ..()
	. += "<span class='notice'>It is [HAS_TRAIT(src, TRAIT_ITEM_ACTIVE) ? "open, will cleave enemies in a wide arc and deal additional damage to fauna":"closed, and can be used for rapid consecutive attacks that cause fauna to bleed"].<br>\
	Both modes will build up existing bleed effects, doing a burst of high damage if the bleed is built up high enough.<br>\
	Transforming it immediately after an attack causes the next attack to come out faster.</span>"

/obj/item/melee/energy/cleaving_saw/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] is [HAS_TRAIT(src, TRAIT_ITEM_ACTIVE) ? "closing [src] on [user.p_their()] neck" : "opening [src] into [user.p_their()] chest"]! It looks like [user.p_theyre()] trying to commit suicide!"))
	transform_cooldown = 0
	transform_weapon(user, TRUE)
	return BRUTELOSS

/obj/item/melee/energy/cleaving_saw/attack(mob/living/target, mob/living/user, list/modifiers, def_zone, skip_attack_anim = FALSE)
	var/turf/user_turf = get_turf(user)
	var/turf/target_turf = get_turf(target)
	if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE) || swiping || user_turf == target_turf)
		if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
			user.changeNext_move(attack_speed * 0.5)	//when closed, it attacks very rapidly
			faction_bonus_force = 0
		. = ..()
		if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
			faction_bonus_force = initial(faction_bonus_force)
		return .

	var/dir_to_target = get_dir(user_turf, target_turf)
	swiping = TRUE
	var/static/list/cleaving_saw_cleave_angles = list(0, -45, 45) //so that the animation animates towards the target clicked and not towards a side target
	for(var/i in cleaving_saw_cleave_angles)
		var/turf/check_turf = get_step(user_turf, turn(dir_to_target, i))
		for(var/mob/living/mob in check_turf)
			if(user.Adjacent(mob) && mob.body_position == STANDING_UP)
				melee_attack_chain(user, mob, modifiers)
	swiping = FALSE
	return ATTACK_CHAIN_BLOCKED_ALL

