/**********************************************************************
						Cyborg Spec Items
***********************************************************************/
/obj/item/borg
	icon = 'icons/mob/robot_items.dmi'

	/// Percentage of power remaining required to run item
	var/powerneeded

/obj/item/borg/stun
	name = "electrically-charged arm"
	gender = FEMALE
	icon_state = "elecarm"
	var/charge_cost = 30

/// Returns the six default Russian case forms.
/obj/item/borg/stun/get_ru_names()
	return alist(
		NOMINATIVE = "электрически заряженная рука",
		GENITIVE = "электрически заряженной руки",
		DATIVE = "электрически заряженной руке",
		ACCUSATIVE = "электрически заряженную руку",
		INSTRUMENTAL = "электрически заряженной рукой",
		PREPOSITIONAL = "электрически заряженной руке",
	)

/obj/item/borg/stun/attack(mob/living/carbon/human/target, mob/living/silicon/robot/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED
	if(ishuman(target) && target.check_shields(src, 0, "[target]'s [name]", ITEM_ATTACK))
		playsound(target, 'sound/weapons/genhit.ogg', 50, TRUE)
		return .

	if(isrobot(user) && !user.cell.use(charge_cost))
		return .

	. |= ATTACK_CHAIN_SUCCESS
	user.do_attack_animation(target)
	target.Weaken(2 SECONDS)
	target.apply_effect(STUTTER, 10 SECONDS)
	target.apply_damage(20, STAMINA)

	target.visible_message(
		span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] бь[PLUR_YOT_YUT(user)] [target.declent_ru(ACCUSATIVE)] [declent_ru(INSTRUMENTAL)]!"),
		span_userdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] бь[PLUR_YOT_YUT(user)] вас [declent_ru(INSTRUMENTAL)]!"),
	)

	playsound(loc, 'sound/weapons/egloves.ogg', 50, TRUE, -1)
	add_attack_logs(user, target, "Stunned with [src] ([uppertext(user.a_intent)])")

/obj/item/borg/overdrive
	name = "Overdrive"
	gender = MALE
	icon = 'icons/obj/decals.dmi'
	icon_state = "shock"

/// Returns the six default Russian case forms.
/obj/item/borg/overdrive/get_ru_names()
	return alist(
		NOMINATIVE = "форсаж",
		GENITIVE = "форсажа",
		DATIVE = "форсажу",
		ACCUSATIVE = "форсаж",
		INSTRUMENTAL = "форсажем",
		PREPOSITIONAL = "форсаже",
	)
