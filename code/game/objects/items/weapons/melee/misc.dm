/obj/item/melee
	needs_permit = TRUE
	abstract_type = /obj/item/melee
	lefthand_file = 'icons/mob/inhands/melee_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/melee_righthand.dmi'

/obj/item/melee/energy/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_MELEE_WEAPON, ROUNDSTART_TRAIT)

/obj/item/melee/proc/check_martial_counter(mob/living/carbon/human/target, mob/living/carbon/human/user)
	var/message = span_danger("[target.name] blocks [src] and twists [user]'s arm behind [user.p_their()] back!")
	var/self_message = span_userdanger("You block the attack!")
	if(target.check_martial_art_defense(target, user, src, message, self_message))
		user.Stun(4 SECONDS)
		return TRUE

/obj/item/melee/chainofcommand
	name = "chain of command"
	desc = "A tool used by great men to placate the frothing masses."
	icon_state = "chain"
	item_state = "chain"
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BELT
	force = 10
	throwforce = 7
	origin_tech = "combat=5"
	attack_verb = list("выпорол", "хлестнул", "стегнул", "проучил")
	hitsound = 'sound/weapons/slash.ogg' //pls replace

/obj/item/melee/chainofcommand/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		swing_speed_mod = 1, \
		afterswing_slowdown = 0, \
		swing_sound = SFX_GENERIC_SWING_LIGHT \
	)

/obj/item/melee/chainofcommand/suicide_act(mob/user)
	to_chat(viewers(user), span_suicide("[user] is strangling [user.p_them()]self with the [src.name]! It looks like [user.p_theyre()] trying to commit suicide."))
	return OXYLOSS

/obj/item/melee/rapier
	name = "rapier"
	desc = "If you see this, it means there's a bug."
	icon_state = "rods-1"
	item_state = "rods"
	flags = CONDUCT
	force = 15
	throwforce = 10
	w_class = WEIGHT_CLASS_BULKY
	block_type = MELEE_ATTACKS
	armour_penetration = 75
	sharp = TRUE
	origin_tech = "combat=5"
	attack_verb = list("полоснул", "уколол")
	pickup_sound = 'sound/items/handling/pickup/knife_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/knife_drop.ogg'
	hitsound = 'sound/weapons/rapierhit.ogg'
	materials = list(MAT_METAL = 1000)
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF // Theft targets should be hard to destroy

/obj/item/melee/rapier/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.5, _parryable_attack_types = NON_PROJECTILE_ATTACKS)

/obj/item/melee/rapier/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		swing_speed_mod = 1, \
		afterswing_slowdown = -0.25, \
		slowdown_duration = 0.5 SECONDS, \
		swing_sound = SFX_RAPIER_SWING \
	)

/obj/item/melee/rapier/captain
	name = "captain's rapier"
	desc = "An elegant weapon, for a more civilized age."
	icon_state = "rapier"
	item_state = "rapier"

/obj/item/melee/rapier/captain/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/high_value_item)

/obj/item/melee/rapier/syndie
	name = "plastitanium rapier"
	desc = "A thin blade made of plastitanium with a diamond tip. It appears to be coated in a persistent layer of an unknown substance."
	icon_state = "syndie_rapier"
	item_state = "syndie_rapier"
	origin_tech = "combat=5;biotech=5;syndicate=4"
	force = 22
	materials = null
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/melee/rapier/syndie/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/after_attack/attack_effect_sleep, 45, 5 SECONDS)

/obj/item/melee/rapier/centcomm
	name = "centcomm plastitanium rapier"
	desc = "Симбиоз непозволительной роскоши и статуса с титановым лезвием на вашем поясе, обладатель этого шедевра оружейного дела может похвастаться тем, что постиг корпоративную вершину."
	icon_state = "centcomm_rapier"
	item_state = "centcomm_rapier"
	origin_tech = "combat=5;biotech=5;syndicate=4"
	materials = null
	force = 25
	throwforce = 20
	armour_penetration = 100
	actions_types = list(/datum/action/item_action/toggle_rapier_nodrop)

/obj/item/melee/rapier/centcomm/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 0.5, _stamina_coefficient = 0.1, _parryable_attack_types = ALL_ATTACK_TYPES)

/obj/item/melee/rapier/centcomm/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/after_attack/attack_effect_sleep, 100, 10 SECONDS)

/obj/item/melee/rapier/centcomm/attack_self(mob/user)
	. = ..()

	if(!usr.is_in_hands(src))
		return .

	if(HAS_TRAIT_FROM(src, TRAIT_NODROP, CENTCOMM_RAPIER_TRAIT))
		REMOVE_TRAIT(src, TRAIT_NODROP, CENTCOMM_RAPIER_TRAIT)
		to_chat(usr, span_warning("Вы расслабляете руку и отпускаете рукоятку [src]."))
	else
		ADD_TRAIT(src, TRAIT_NODROP, CENTCOMM_RAPIER_TRAIT)
		to_chat(usr, span_warning("Вы сжимаете рукоятку [src] со всей силы. Теперь ничто не может выбить у вас оружие из рук!"))

/obj/item/melee/mantisblade
	name = "Gorlex mantis blade"
	desc = "A blade designed to be hidden just beneath the skin. The brain is directly linked to this bad boy, allowing it to spring into action."
	icon_state = "syndie_mantis"
	item_state = "syndie_mantis"
	force = 25
	throwforce = 20
	armour_penetration = 40
	sharp = TRUE
	item_flags = NOSHARPENING
	origin_tech = "combat=5"
	attack_verb = list("полоснул", "уколол", "рубанул")
	hitsound = 'sound/weapons/bladeslice.ogg'
	materials = list(MAT_METAL = 1000)
	/// Whether we are currently performing double attack
	var/attack_in_progress = FALSE

/obj/item/melee/mantisblade/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 180, \
		afterswing_slowdown = -0.25, \
		slowdown_duration = 2 SECONDS, \
		swing_sound = SFX_KATANA_SWING \
	)

	AddElement(/datum/element/lunge_attack, 1.4, 4, 6 SECONDS, TRUE)

/obj/item/melee/mantisblade/equipped(mob/user, slot, initial = FALSE)
	. = ..()

	if(slot == ITEM_SLOT_HAND_LEFT)
		transform = null
	else
		transform = matrix(-1, 0, 0, 0, 1, 0)

/obj/item/melee/mantisblade/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()

	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || attack_in_progress || user.a_intent != INTENT_HARM)
		return .

	var/obj/item/melee/mantisblade/secondsword = user.get_inactive_hand()
	if(!istype(secondsword, /obj/item/melee/mantisblade))
		return .

	addtimer(CALLBACK(secondsword, PROC_REF(mantis_attack), target, user, params, def_zone), 0.2 SECONDS)

/obj/item/melee/mantisblade/proc/mantis_attack(mob/living/target, mob/living/user, params, def_zone)
	if(QDELETED(src) || QDELETED(target) || !user.is_in_hands(src) || !user.Adjacent(target))
		return

	attack_in_progress = TRUE
	attack(target, user, params, def_zone)
	attack_in_progress = FALSE

/obj/item/melee/mantisblade/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()

	if(!proximity_flag)
		return

	if(prob(25))
		do_sparks(rand(1, 6), TRUE, loc)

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

/obj/item/melee/mantisblade/shellguard
	name = "Shellguard mantis blade"
	force = 15
	armour_penetration = 20
	icon_state = "mantis"
	item_state = "mantis"

/obj/item/melee/mantisblade/shellguard/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		swing_speed_mod = 2, \
		afterswing_slowdown = -0.15, \
		slowdown_duration = 1 SECONDS, \
		swing_sound = SFX_KATANA_SWING \
	)

/obj/item/melee/icepick
	name = "ice pick"
	desc = "Used for chopping ice. Also excellent for mafia esque murders."
	icon_state = "icepick"
	//item_state = "icepick"
	force = 15
	throwforce = 10
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("порезал", "уколол", "обледенил")

/obj/item/melee/candy_sword
	name = "candy cane sword"
	desc = "A large candy cane with a sharpened point. Definitely too dangerous for schoolchildren."
	icon_state = "candy_sword"
	item_state = "candy_sword"
	force = 10
	throwforce = 7
	attack_verb = list("полоснул", "уколол", "ударил")

/obj/item/melee/flyswatter
	name = "flyswatter"
	gender = FEMALE
	desc = "Прихлопывает насекомых любого размера."
	icon_state = "flyswatter"
	item_state = "flyswatter"
	force = 1
	throwforce = 1
	attack_verb = list("прихлопнул", "шлёпнул")
	hitsound = 'sound/effects/snap.ogg'
	w_class = WEIGHT_CLASS_SMALL
	//Things in this list will be instantly splatted.  Flyman weakness is handled in the flyman species weakness proc.
	var/list/strong_against

/obj/item/melee/flyswatter/get_ru_names()
	return alist(
		NOMINATIVE = "мухобойка",
		GENITIVE = "мухобойки",
		DATIVE = "мухобойке",
		ACCUSATIVE = "мухобойку",
		INSTRUMENTAL = "мухобойкой",
		PREPOSITIONAL = "мухобойке",
	)

/obj/item/melee/flyswatter/Initialize(mapload)
	. = ..()
	strong_against = typecacheof(list(
					/mob/living/simple_animal/hostile/poison/bees/,
					/mob/living/simple_animal/butterfly,
					/mob/living/basic/cockroach,
					/obj/item/queen_bee
	))

/obj/item/melee/flyswatter/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		swing_speed_mod = 1, \
		afterswing_slowdown = 0, \
		no_multi_hit = TRUE \
	)

/obj/item/melee/flyswatter/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()
	if(proximity_flag)
		if(is_type_in_typecache(target, strong_against))
			new /obj/effect/decal/cleanable/insectguts(target.drop_location())
			to_chat(user, span_warning("Вы с лёгкостью прихлопываете [target.declent_ru(ACCUSATIVE)]."))
			if(isliving(target))
				var/mob/living/bug = target
				bug.death(TRUE)
			else
				qdel(target)

/obj/item/melee/bigiron
	name = "Big Iron"
	desc = "It is a very old rusty and racist iron. Used to beat the living shit out of these filthy xenos."
	force = 8
	throwforce = 8
	var/bonus_damage = 10
	icon_state = "big_iron"
	item_state = "big_iron"
	attack_verb = list("опалил", "задоминировал", "заробастил")

/obj/item/melee/bigiron/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()

	if(!proximity_flag || ATTACK_CHAIN_CANCEL_CHECK(status))
		return

	if(ishuman(target))
		if(!ishumanbasic(target))
			var/mob/living/victim = target
			victim.apply_damage(bonus_damage, BURN)

