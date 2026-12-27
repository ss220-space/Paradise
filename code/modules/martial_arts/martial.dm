#define HAS_COMBOS LAZYLEN(combos)
#define COMBO_ALIVE_TIME 5 SECONDS // How long the combo stays alive when no new attack is done

/datum/martial_art
	var/name = "Martial Art"
	var/streak = ""
	// var/max_streak_length = 6
	var/temporary = FALSE
	var/owner_UID
	/// The permanent style.
	var/datum/martial_art/base = null
	/// Chance to deflect projectiles while on throw mode.
	var/deflection_chance = 0
	var/can_deflect = FALSE
	/// Can it reflect projectiles in a random direction?
	var/reroute_deflection = FALSE
	///Chance to block melee attacks using items
	var/block_chance = 0
	//Chance to reflect projectiles but NINJA!
	var/reflection_chance = 0
	var/can_reflect = FALSE
	var/help_verb = null
	/// Set to TRUE to prevent users of this style from using guns (sleeping carp, highlander). They can still pick them up, but not fire them.
	var/no_guns = FALSE
	/// Message to tell the style user if they try and use a gun while no_guns = TRUE (DISHONORABRU!)
	var/no_guns_message = ""

	/// If the martial art has it's own explaination verb.
	var/has_explaination_verb = FALSE

	/// If the martial art gives dirslash
	var/has_dirslash = TRUE

	/// What combos can the user do? List of combo types.
	var/list/combos = list()
	/// What combos are currently (possibly) being performed.
	var/list/datum/martial_art/current_combos = list()
	/// When the last hit happened.
	// var/last_hit = 0
	/// Stores the timer_id for the combo timeout timer
	var/combo_timer
	/// If the user is preparing a martial arts stance.
	var/in_stance = FALSE
	/// The priority of which martial art is picked from all the ones someone knows, the higher the number, the higher the priority.
	var/weight = 0
	/// If provided, this overrides default time (in deciseconds) required to reinforce aggressive/neck grab to the next state.
	var/grab_speed
	/// If provided, this list will override victim's default resist chances for any grab state.
	/// Examples: list(MARTIAL_GRAB_AGGRESSIVE = 60, MARTIAL_GRAB_NECK = 40, MARTIAL_GRAB_KILL = 5) or list(MARTIAL_GRAB_NECK = 5)
	var/list/grab_resist_chances
	/// Set to TRUE to prevent users of this style from using stun batons (and stunprods)
	var/no_baton = FALSE
	/// Message displayed when someone uses a baton when its forbidden by a martial art
	var/no_baton_reason = span_warning_alt("Из-за занятий по боевым искусствам вы не можете крепко схватиться за станбатон!")
	/// Whether or not you can grab someone while horizontal with this Martial Art
	var/can_horizontally_grab = TRUE
	/// If falce, doesn't change strength and strength limit.
	var/change_musculs = TRUE

/datum/martial_art/New()
	. = ..()
	reset_combos()

/datum/martial_art/proc/disarm_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	return act(MARTIAL_COMBO_STEP_DISARM, A, D)

/datum/martial_art/proc/harm_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	return act(MARTIAL_COMBO_STEP_HARM, A, D)

/datum/martial_art/proc/grab_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	return act(MARTIAL_COMBO_STEP_GRAB, A, D)

/datum/martial_art/proc/help_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	return act(MARTIAL_COMBO_STEP_HELP, A, D)

/datum/martial_art/proc/can_use(mob/living/carbon/human/human)
	return !HAS_TRAIT(human, TRAIT_PACIFISM) && !HAS_TRAIT(human, TRAIT_MARTIAL_ARTS_SUPPRESSED)

/// Whether this style can use the rapid attack speed from Polar Star gloves and clockwork FASTPUNCH gauntlets.
/datum/martial_art/proc/can_use_rapid_gloves()
	return FALSE

/// Whether the mob can use the rapid attack speed from Polar Star gloves and clockwork FASTPUNCH gauntlets.
/mob/living/proc/can_use_rapid_gloves()
	var/datum/martial_art/martial_art = mind?.martial_art
	return !martial_art || martial_art.can_use_rapid_gloves()

/datum/martial_art/proc/act(step, mob/living/carbon/human/user, mob/living/carbon/human/target, could_start_new_combo = TRUE)
	if(!can_use(user))
		return MARTIAL_ARTS_CANNOT_USE
/*
	if(last_hit + COMBO_ALIVE_TIME < world.time)
		reset_combos()
	last_hit = world.time
*/
	if(HAS_COMBOS)
		if(combo_timer)
			deltimer(combo_timer)
		combo_timer = addtimer(CALLBACK(src, PROC_REF(reset_combos)), COMBO_ALIVE_TIME, TIMER_UNIQUE | TIMER_STOPPABLE)
		streak += intent_to_streak(step)
		var/mob/living/carbon/human/owner = locateUID(owner_UID)
		if(istype(owner) && !QDELETED(owner))
			owner.hud_used.combo_display.update_icon(ALL, streak)
			return check_combos(step, user, target, could_start_new_combo)
	return FALSE

/datum/martial_art/proc/reset_combos(mob/living/carbon/human/human)
	current_combos.Cut()
	streak = ""
	var/mob/living/carbon/human/owner
	if(human)
		owner = human
	else
		owner = locateUID(owner_UID)
	if(istype(owner) && !QDELETED(owner))
		owner.hud_used.combo_display.update_icon(ALL, streak)
	for(var/combo_type in combos)
		current_combos.Add(new combo_type())

/datum/martial_art/proc/check_combos(step, mob/living/carbon/human/user, mob/living/carbon/human/target, could_start_new_combo = TRUE)
	. = FALSE
	for(var/thing in current_combos)
		var/datum/martial_combo/combo = thing
		if(!combo.check_combo(step, target))
			current_combos -= combo
		else
			switch(combo.progress_combo(user, target, src))
				if(MARTIAL_COMBO_FAIL)
					current_combos -= combo
				if(MARTIAL_COMBO_DONE_NO_CLEAR)
					. = TRUE
					current_combos -= combo
				if(MARTIAL_COMBO_DONE)
					reset_combos()
					return TRUE
				if(MARTIAL_COMBO_DONE_BASIC_HIT)
					basic_hit(user, target)
					reset_combos()
					return TRUE
				if(MARTIAL_COMBO_DONE_CLEAR_COMBOS)
					combos.Cut()
					reset_combos()
					return TRUE
	if(!LAZYLEN(current_combos))
		reset_combos()
		if(HAS_COMBOS && could_start_new_combo)
			act(step, user, target, could_start_new_combo = FALSE)

/datum/martial_art/proc/basic_hit(mob/living/carbon/human/A, mob/living/carbon/human/D)

	var/damage = rand((A.dna.species.punchdamagelow + A.physiology.punch_damage_low) * A.physiology.punch_damage_low_mod, (A.dna.species.punchdamagehigh + A.physiology.punch_damage_high) * A.physiology.punch_damage_high_mod)
	var/datum/unarmed_attack/attack = A.get_unarmed_attack()

	var/atk_verb = "[pick(attack.attack_verb)]"
	if(D.body_position == LYING_DOWN)
		atk_verb = "kick"

	switch(atk_verb)
		if("kick")
			A.do_attack_animation(D, ATTACK_EFFECT_KICK)
		else
			A.do_attack_animation(D, attack.animation_type)

	if(!damage)
		playsound(D.loc, attack.miss_sound, 25, TRUE, -1)
		D.visible_message(span_warning("[A] has attempted to [atk_verb] [D]!"))
		return FALSE

	var/obj/item/organ/external/affecting = D.get_organ(ran_zone(A.zone_selected))
	var/armor_block = D.run_armor_check(affecting, MELEE)

	playsound(D.loc, attack.attack_sound, 25, TRUE, -1)
	D.visible_message(span_danger("[A] has [atk_verb] [D]!"), \
								span_userdanger("[A] has [atk_verb] [D]!"))

	D.apply_damage(damage, BRUTE, affecting, armor_block)
	objective_damage(A, D, damage, BRUTE)

	add_attack_logs(A, D, "Melee attacked with martial-art [src]", (damage > 0) ? null : ATKLOG_ALL)

	if((D.stat != DEAD) && damage >= (A.dna.species.punchstunthreshold + A.physiology.punch_stun_threshold))
		D.visible_message(span_danger("[A] has weakened [D]!!"), \
								span_userdanger("[A] has weakened [D]!"))
		D.apply_effect(4 SECONDS, KNOCKDOWN, armor_block)
		D.force_say(GLOB.hit_appends)
	else if(D.body_position == LYING_DOWN)
		D.force_say(GLOB.hit_appends)
	return TRUE

/datum/martial_art/proc/attack_reaction(mob/living/carbon/human/defender, mob/living/carbon/human/attacker, obj/item/I, visible_message, self_message)
	if(can_use(defender) && defender.in_throw_mode && !INCAPACITATED_IGNORING(defender, INCAPABLE_GRAB))
		if(prob(block_chance))
			if(visible_message || self_message)
				defender.visible_message(visible_message, self_message)
			else
				defender.visible_message(span_warning("[defender] blocks [I]!"))
			return TRUE

/datum/martial_art/proc/user_hit_by(atom/movable/AM, mob/living/carbon/human/human)
	return FALSE

/datum/martial_art/proc/objective_damage(mob/living/user, mob/living/target, damage, damage_type)
	var/all_objectives = user?.mind?.get_all_objectives()
	if(target.mind && all_objectives)
		for(var/datum/objective/pain_hunter/objective in all_objectives)
			if(target.mind == objective.target)
				objective.take_damage(damage, damage_type)

/datum/martial_art/proc/teach(mob/living/carbon/human/human, make_temporary = FALSE)
	if(!human.mind)
		return FALSE

	for(var/datum/martial_art/art in human.mind.known_martial_arts)
		if(istype(art, src))
			return FALSE

	temporary = make_temporary

	if(change_musculs && HASBIT(SEND_SIGNAL(human, COMSIG_CAN_CHANGE_STRENGTH), COMPONENT_CAN_CHANGE_STRENGTH))
		ADD_TRAIT(human, TRAIT_STRONG_MUSCLES, UNIQUE_TRAIT_SOURCE(src))

		if(!temporary)
			SEND_SIGNAL(human, COMSIG_STRENGTH_LEVEL_UP, 4)

		human.update_body(TRUE)

	if(no_baton)
		if(isbaton(human.get_item_by_slot(ITEM_SLOT_HAND_LEFT)))
			human.drop_l_hand()
		if(isbaton(human.get_item_by_slot(ITEM_SLOT_HAND_RIGHT)))
			human.drop_r_hand()

	add_martial_art_verbs(human)

	human.mind.known_martial_arts.Add(src)
	human.mind.martial_art = get_highest_weight(human)
	owner_UID = human.UID()

	return TRUE

/datum/martial_art/proc/remove(mob/living/carbon/human/human)
	var/datum/martial_art/MA = src
	if(!human.mind)
		return FALSE

	if(human.hud_used)
		reset_combos()

	deltimer(combo_timer)
	human.mind.known_martial_arts.Remove(MA)
	human.mind.martial_art = get_highest_weight(human)
	remove_martial_art_verbs(human)
	REMOVE_TRAIT(human, TRAIT_STRONG_MUSCLES, UNIQUE_TRAIT_SOURCE(src))
	if(human.mind.martial_art)
		human.mind.martial_art.add_martial_art_verbs(human)
	human.update_body(TRUE)
	return TRUE

/datum/martial_art/proc/remove_martial_art_verbs(mob/living/carbon/human/old_human)
	UNASSIGN_GAME_VERB(old_human, /mob/living/carbon/human, martial_arts_help)
	UNASSIGN_GAME_VERB(old_human, /mob/living/carbon/human, dirslash_enabling)
	if(istype(old_human))
		old_human.dirslash_enabled = initial(old_human.dirslash_enabled)
	return TRUE

/datum/martial_art/proc/add_martial_art_verbs(mob/living/carbon/human/human)
	if(!ishuman(human))
		return

	if(has_explaination_verb)
		ASSIGN_GAME_VERB(human, /mob/living/carbon/human, martial_arts_help)

	if(has_dirslash)
		ASSIGN_GAME_VERB(human, /mob/living/carbon/human, dirslash_enabling)
		human.dirslash_enabled = TRUE

///	Returns the martial art with the highest weight from all the ones someone knows.
/datum/martial_art/proc/get_highest_weight(mob/living/carbon/human/human)
	var/datum/martial_art/highest_weight = null
	for(var/datum/martial_art/MA in human.mind.known_martial_arts)
		if(!highest_weight || MA.weight > highest_weight.weight)
			highest_weight = MA
	return highest_weight

GAME_VERB_PROC_DESC(/mob/living/carbon/human, martial_arts_help, "Информацию о БИ", "Gives information about the martial arts you know.", VERB_CATEGORY_MARTIALARTS)
	var/mob/living/carbon/human/human = usr
	if(!istype(human))
		to_chat(usr, span_warning("You shouldn't have access to this verb. Report this as a bug to the github please."))
		return
	human.mind.martial_art.give_explaination(human)

GAME_VERB_PROC_DESC(/mob/living/carbon/human, dirslash_enabling, "Атака по направлению", "If direction slash is enabled, you can attack mobs, by clicking behind their backs", VERB_CATEGORY_MARTIALARTS)

	dirslash_enabled = !dirslash_enabled
	to_chat(src, span_notice("Directrion slash is [dirslash_enabled? "enabled" : "disabled"] now."))

/datum/martial_art/proc/give_explaination(user = usr)
	explaination_header(user)
	explaination_combos(user)
	explaination_footer(user)
	explaination_notice(user)

// Put after the header and before the footer in the explaination text
/datum/martial_art/proc/explaination_combos(user)
	var/mob/living/carbon/human/human = user
	if(HAS_TRAIT(human, TRAIT_MARTIAL_ARTS_SUPPRESSED))
		to_chat(user, span_warning("Что-то подавляет ваши боевые навыки... Вы не можете вспомнить техники."))
		return

	if(HAS_COMBOS)
		for(var/combo_type in combos)
			var/datum/martial_combo/MC = new combo_type()
			MC.give_explaination(user)

// Put on top of the explaination text
/datum/martial_art/proc/explaination_header(user)
	return

// Put below the combos in the explaination text
/datum/martial_art/proc/explaination_footer(user)
	return

/datum/martial_art/proc/try_deflect(mob/user)
	if(HAS_TRAIT(user, TRAIT_MARTIAL_ARTS_SUPPRESSED))
		return FALSE
	return prob(deflection_chance)

/datum/martial_art/proc/explaination_notice(user)
	return to_chat(user, "<b><i>Combo steps can be provided only with empty hand!</b></i>")

/datum/martial_art/proc/intent_to_streak(intent)
	switch(intent)
		if(MARTIAL_COMBO_STEP_HARM)
			return "E" // these hands are rated E for everyone
		if(MARTIAL_COMBO_STEP_DISARM)
			return "D"
		if(MARTIAL_COMBO_STEP_GRAB)
			return "G"
		if(MARTIAL_COMBO_STEP_HELP)
			return "human"

/// Returns martial art grab resist chance for passed grab state.
/datum/martial_art/proc/get_resist_chance(grab_state)
	if(!grab_resist_chances)
		return null
	switch(grab_state)
		if(GRAB_AGGRESSIVE)
			if(!isnull(grab_resist_chances[MARTIAL_GRAB_AGGRESSIVE]))	// can be 0 its a vaild number
				return grab_resist_chances[MARTIAL_GRAB_AGGRESSIVE]
		if(GRAB_NECK)
			if(!isnull(grab_resist_chances[MARTIAL_GRAB_NECK]))
				return grab_resist_chances[MARTIAL_GRAB_NECK]
		if(GRAB_KILL)
			if(!isnull(grab_resist_chances[MARTIAL_GRAB_KILL]))
				return grab_resist_chances[MARTIAL_GRAB_KILL]

//ITEMS

/obj/item/clothing/gloves/boxing
	name = "boxing gloves"
	desc = "Будто вам нужен был ещё один повод боксировать с коллегами."
	icon_state = "boxing"
	item_state = "boxing"
	put_on_delay = 60

	var/datum/martial_art/boxing/style

/obj/item/clothing/gloves/boxing/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/boxing::name)
		return ..()
	return alist(
		NOMINATIVE = "боксёрские перчатки",
		GENITIVE = "боксёрских перчаток",
		DATIVE = "боксёрским перчаткам",
		ACCUSATIVE = "боксёрские перчатки",
		INSTRUMENTAL = "боксёрскими перчатками",
		PREPOSITIONAL = "боксёрских перчатках",
	)

/obj/item/clothing/gloves/boxing/Initialize(mapload)
	. = ..()
	style = new()

/obj/item/clothing/gloves/boxing/Destroy()
	QDEL_NULL(style)

	return ..()

/obj/item/clothing/gloves/boxing/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(!ishuman(user) || slot != ITEM_SLOT_GLOVES)
		return .
	style.teach(user, TRUE)

/obj/item/clothing/gloves/boxing/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	if(!ishuman(user) || slot != ITEM_SLOT_GLOVES)
		return .
	style.remove(user)

/obj/item/storage/belt/champion/wrestling
	name = "Wrestling Belt"
	var/datum/martial_art/wrestling/style

/obj/item/storage/belt/champion/wrestling/Initialize(mapload)
	. = ..()
	style = new()

/obj/item/storage/belt/champion/wrestling/Destroy()
	QDEL_NULL(style)

	return ..()

/obj/item/storage/belt/champion/wrestling/true
	name = "Пояс Истинного Чемпиона"
	desc = "Вы — лучший! и Вы это знаете!"

/obj/item/storage/belt/champion/wrestling/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(!ishuman(user) || slot != ITEM_SLOT_BELT)
		return .
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_warning("In spite of the grandiosity of the belt, you don't feel like getting into any fights."))
		return .
	style.teach(user, TRUE)
	to_chat(user, span_sciradio("You have an urge to flex your muscles and get into a fight. You have the knowledge of a thousand wrestlers before you. You can remember more by using the show info verb in the martial arts tab."))

/obj/item/storage/belt/champion/wrestling/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	if(!ishuman(user) || slot != ITEM_SLOT_BELT)
		return .
	style.remove(user)
	to_chat(user, span_sciradio("You no longer have an urge to flex your muscles."))

/obj/item/plasma_fist_scroll
	name = "frayed scroll"
	desc = "An aged and frayed scrap of paper written in shifting runes. There are hand-drawn illustrations of pugilism."
	icon = 'icons/obj/wizard.dmi'
	icon_state ="scroll2"
	var/used = FALSE

/obj/item/plasma_fist_scroll/update_icon_state()
	icon_state = used ? "blankscroll" : initial(icon_state)

/obj/item/plasma_fist_scroll/update_name(updates = ALL)
	. = ..()
	name = used ? "empty scroll" : initial(name)

/obj/item/plasma_fist_scroll/update_desc(updates = ALL)
	. = ..()
	desc = used ? "It's completely blank." : initial(desc)

/obj/item/plasma_fist_scroll/attack_self(mob/user as mob)
	if(!ishuman(user))
		return

	if(!used)
		var/mob/living/carbon/human/human = user
		var/datum/martial_art/plasma_fist/F = new/datum/martial_art/plasma_fist(null)
		F.teach(human)
		to_chat(human, span_boldannounceic("You have learned the ancient martial art of Plasma Fist."))
		used = TRUE
		update_appearance(UPDATE_ICON_STATE|UPDATE_NAME|UPDATE_DESC)

/obj/item/sleeping_carp_scroll
	name = "загадочный свиток"
	desc = "Свиток исписанный загадочными символами. Похоже, в нём описаны техники какого-то боевого искусства."
	icon = 'icons/obj/wizard.dmi'
	icon_state = "scroll2"

/obj/item/sleeping_carp_scroll/attack_self(mob/living/carbon/human/user)
	if(!istype(user) || !user)
		return
	if(user.mind && (ischangeling(user) || isvampire(user))) //Prevents changelings and vampires from being able to learn it
		if(ischangeling(user)) //Changelings
			to_chat(user, span_warning("Мы пытаемся много раз, но всё же не способны понять содержимое свитка!"))
			return
		else //Vampires
			to_chat(user, span_warning("Твоя жажда крови не даёт тебе сконцентрироваться на изучении свитка!"))
			return

	if(istype(user.mind.martial_art, /datum/martial_art/the_sleeping_carp))
		to_chat(user, span_warning("Ты уже изучил техники Спящего Карпа. Прочтение свитка ничего не даст."))
		return

	var/datum/martial_art/the_sleeping_carp/theSleepingCarp = new(null)
	theSleepingCarp.teach(user)
	user.temporarily_remove_item_from_inventory(src)
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] подхватыва[PLUR_ET_YUT(src)] огонь и быстро сгора[PLUR_ET_YUT(src)] до тла."))
	new /obj/effect/decal/cleanable/ash(get_turf(src))
	qdel(src)

/obj/item/CQC_manual
	name = "old manual"
	desc = "Небольшая книжка чёрного цвета. Это подробное руководство по тактике рукопашного боя."
	icon = 'icons/obj/library.dmi'
	icon_state = "cqcmanual"
	item_state = "cqcmanual"

/obj/item/CQC_manual/get_ru_names()
	return alist(
		NOMINATIVE = "старое руководство",
		GENITIVE = "старого руководства",
		DATIVE = "старому руководству",
		ACCUSATIVE = "старое руководство",
		INSTRUMENTAL = "старым руководством",
		PREPOSITIONAL = "старом руководстве",
	)

/obj/item/CQC_manual/attack_self(mob/living/carbon/human/user)
	if(!istype(user) || !user)
		return

	if(user.mind) //Prevents changelings and vampires from being able to learn it
		if(ischangeling(user))
			to_chat(user, span_warning("Как бы мы не пытались, у нас не получается понять даже основы CQC!"))
			return
		else if(isvampire(user)) //Vampires
			to_chat(user, span_warning("Ваша жажда крови отвлекает вас от изучения CQC!"))
			return
		else if(HAS_TRAIT(user, TRAIT_PACIFISM))
			to_chat(user, span_warning("От одной мысли о драке, не говоря уже о CQC, ваша голова идёт кругом!"))
			return

	to_chat(user, span_boldannounceic("Вы быстро пробегаетесь глазами по страницам книги, запоминая основы CQC."))

	var/datum/martial_art/cqc/CQC = new(null)
	CQC.teach(user)
	user.temporarily_remove_item_from_inventory(src)
	visible_message(span_warning("[declent_ru(NOMINATIVE)] зловеще пищит, после чего вспыхивает ярким пламенем!"))
	new /obj/effect/decal/cleanable/ash(get_turf(src))
	qdel(src)

/obj/item/CQC_manual/chef
	name = "CQC Upgrade implant"
	desc = "Небольшой шприц, содержащий в себе имплант. Даёт вам запомнить то, что вы всегда забываете."
	gender = MALE
	icon = 'icons/obj/items.dmi'
	icon_state = "implanter1"
	item_state = "syringe_0"

/obj/item/CQC_manual/chef/get_ru_names()
	return alist(
		NOMINATIVE = "имплант улучшения CQC",
		GENITIVE = "импланта улучшения CQC",
		DATIVE = "импланту улучшения CQC",
		ACCUSATIVE = "имплант улучшения CQC",
		INSTRUMENTAL = "имплантом улучшения CQC",
		PREPOSITIONAL = "импланте улучшения CQC",
	)

/obj/item/CQC_manual/chef/attack_self(mob/living/carbon/human/user)
	if(!istype(user))
		return

	if(!(user.mind && user.mind.assigned_role == JOB_TITLE_CHEF))
		to_chat(user, span_notice("Вы имплантируете себя, но наноботы не могут найти свою цель. Вы чувствуете острую головную боль!"))
		if(isliving(user))
			var/mob/living/L = user
			L.apply_damages(burn = 20, brain = 20, spread_damage = TRUE)
		use_implant(user)
		return

	if(ischangeling(user))
		to_chat(user, span_warning("Мы имплантируем себя, но наноботы не успевают достичь своей цели и разрушаются."))
		use_implant(user)
		return

	if(isvampire(user))
		to_chat(user, span_warning("Вы имплантируете себя, но ваша кровь разрушает наноботов быстрее, чем они достигают своей цели."))
		use_implant(user)
		return

	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_warning("От одной мысли о драке, не говоря уже о CQC, голова идёт кругом! Вы не решаетесь вколоть в себя имплант."))
		return

	to_chat(user, span_boldannounceic("Вы полностью запоминаете основы CQC."))
	var/datum/martial_art/cqc/CQC = new(null)
	CQC.teach(user)
	use_implant(user)

/obj/item/CQC_manual/chef/proc/use_implant(mob/living/carbon/human/user)
	user.temporarily_remove_item_from_inventory(src)
	visible_message(span_warning("[declent_ru(NOMINATIVE)] зловеще пищит, после чего взрывается!"))
	playsound(get_turf(src),'sound/effects/explosion2.ogg', 100, TRUE)
	new /obj/effect/decal/cleanable/ash(get_turf(src))
	qdel(src)

/obj/item/mr_chang_technique
	name = "\"Aggressive Marketing Technique\""
	desc = "Лишь беглый взгляд по обложке этого журнала принёс вам 23 кредита чистой прибыли! О как!"
	gender = MALE
	icon = 'icons/obj/library.dmi'
	icon_state = "mr_cheng_manual"
	item_state = "mr_cheng_manual"

/obj/item/mr_chang_technique/get_ru_names()
	return alist(
		NOMINATIVE = "журнал \"Техника Агрессивного Маркетинга\"",
		GENITIVE = "журнала \"Техника Агрессивного Маркетинга\"",
		DATIVE = "журналу \"Техника Агрессивного Маркетинга\"",
		ACCUSATIVE = "журнал \"Техника Агрессивного Маркетинга\"",
		INSTRUMENTAL = "журналом \"Техника Агрессивного Маркетинга\"",
		PREPOSITIONAL = "журнале \"Техника Агрессивного Маркетинга\"",
	)

/obj/item/mr_chang_technique/attack_self(mob/living/carbon/human/user)
	if(!istype(user) || !user)
		return
	to_chat(user, span_boldannounceic("You remember the basics of Aggressive Marketing Technique."))

	var/datum/martial_art/mr_chang/mr_chang = new(null)
	mr_chang.teach(user)
	user.temporarily_remove_item_from_inventory(src)
	visible_message(span_warning("[src] beeps ominously, and a moment later it bursts up in flames."))
	new /obj/effect/decal/cleanable/ash(get_turf(src))
	qdel(src)

/obj/item/throwing_manual
	name = "Commandos knife techniques manual"
	desc = "Тонкая чёрная книжка. На обложке изображён мужчина с ножами в руках. \nСодержит руководство по изучению техники владения ножами с наглядной демонстрацией применения приёмов."
	gender = MALE
	icon = 'icons/obj/library.dmi'
	icon_state = "throwingknives"
	item_state = "throwingknives"

/obj/item/throwing_manual/get_ru_names()
	return alist(
		NOMINATIVE = "мануал \"Курс Техники метания ножей молодого Десантника\"",
		GENITIVE = "мануала \"Курс Техники метания ножей молодого Десантника\"",
		DATIVE = "мануалу \"Курс Техники метания ножей молодого Десантника\"",
		ACCUSATIVE = "мануал \"Курс Техники метания ножей молодого Десантника\"",
		INSTRUMENTAL = "Мануалом \"Курс Техники метания ножей молодого Десантника\"",
		PREPOSITIONAL = "Мануале \"Курс Техники метания ножей молодого Десантника\"",
	)

/obj/item/throwing_manual/attack_self(mob/living/carbon/human/user)
	if(!istype(user) || !user)
		return
	to_chat(user, span_boldannounceic("You remember the basics of knife throwing."))

	var/datum/martial_art/throwing/MA = new
	MA.teach(user)
	user.temporarily_remove_item_from_inventory(src)
	visible_message(span_warning("[src] beeps ominously, and a moment later it bursts up in flames."))
	new /obj/effect/decal/cleanable/ash(get_turf(src))
	qdel(src)

/obj/item/twohanded/bostaff
	name = "bo staff"
	desc = "A long, tall staff made of polished wood. Traditionally used in ancient old-Earth martial arts. Can be wielded to both kill and incapacitate."
	force = 10
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	force_unwielded = 10
	force_wielded = 24
	throwforce = 20
	attack_verb = list("сокрушил", "ударил", "огрел")
	icon_state = "bostaff0"

/obj/item/twohanded/bostaff/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.5, _parryable_attack_types = ALL_ATTACK_TYPES)

/obj/item/twohanded/bostaff/update_icon_state()
	icon_state = "bostaff[HAS_TRAIT(src, TRAIT_WIELDED)]"

/obj/item/twohanded/bostaff/attack(mob/living/carbon/human/target, mob/living/carbon/human/user, params, def_zone, skip_attack_anim = FALSE)
	if(HAS_TRAIT(user, TRAIT_CLUMSY) && prob(50))
		to_chat(user, span_warning("You club yourself over the head with [src]."))
		user.Knockdown(6 SECONDS)
		if(ishuman(user))
			user.apply_damage(2 * force, BRUTE, BODY_ZONE_HEAD)
		else
			user.take_organ_damage(2 * force)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(isrobot(target) || !ishuman(target) || user.a_intent != INTENT_DISARM || !HAS_TRAIT(src, TRAIT_WIELDED))
		return ..()

	. = ATTACK_CHAIN_PROCEED

	if(target.stat)
		to_chat(user, span_warning("It would be dishonorable to attack a foe while [target.p_they()] cannot retaliate."))
		return .

	if(HAS_TRAIT(user, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
		to_chat(user, span_warning("You feel violence is not the answer."))
		return .

	. |= ATTACK_CHAIN_SUCCESS

	var/list/fluffmessages = list(
		"[user] clubs [target] with [src]!",
		"[user] smacks [target] with the butt of [src]!",
		"[user] broadsides [target] with [src]!",
		"[user] smashes [target]'s head with [src]!",
		"[user] beats [target] with front of [src]!",
		"[user] twirls and slams [target] with [src]!",
	)

	target.visible_message(
		span_warning("[pick(fluffmessages)]"),
		span_userdanger("[pick(fluffmessages)]"),
	)
	playsound(loc, 'sound/effects/woodhit.ogg', 75, TRUE, -1)
	target.apply_damage(rand(13, 20), STAMINA)

	if(prob(10))
		target.visible_message(
			span_warning("[target] collapses!"),
			span_userdanger("Your legs give out!"),
		)
		target.Knockdown(8 SECONDS)

	else if(target.staminaloss && !target.IsSleeping())
		var/total_health = (target.health - target.staminaloss)
		if(total_health <= HEALTH_THRESHOLD_CRIT && !target.stat)
			target.visible_message(
				span_warning("[user] delivers a heavy hit to [target]'s head, knocking [target.p_them()] out cold!"),
				span_userdanger("[user] knocks you unconscious!"),
			)
			target.SetSleeping(60 SECONDS)
			target.apply_damage(25, BRAIN)

/obj/item/twohanded/bostaff/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(HAS_TRAIT(src, TRAIT_WIELDED))
		return ..()
	return HIT_RESULT_FAILED

/atom/movable/screen/combo
	icon_state = ""
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	screen_loc = ui_combo
	layer = ABOVE_HUD_LAYER
	var/streak

/atom/movable/screen/combo/Destroy()
	if(hud)
		hud.combo_display = null
	. = ..()

/atom/movable/screen/combo/proc/clear_streak()
	cut_overlays()
	streak = ""
	icon_state = ""

/atom/movable/screen/combo/update_icon(updates, _streak)
	streak = _streak
	return ..()

/atom/movable/screen/combo/update_overlays()
	. = list()
	for(var/i in 1 to length(streak))
		var/intent_text = copytext(streak, i, i + 1)
		var/image/intent_icon = image(icon, src, "combo_[intent_text]")
		intent_icon.pixel_w = 16 * (i - 1) - 8 * length(streak)
		. += intent_icon

/atom/movable/screen/combo/update_icon_state()
	icon_state = ""
	if(!streak)
		return
	icon_state = "combo"

/obj/item/midichlorian_injector
	name = "midichlorian injector"
	desc = "Странный автоинъектор, наполненный странной светящейся жидкостью. Да прибудет с тобой сила."
	icon = 'icons/obj/ninjaobjects.dmi'
	icon_state = "injector"
	var/used = FALSE

/obj/item/midichlorian_injector/get_ru_names()
	return alist(
		NOMINATIVE = "инъектор мидихлориан",
		GENITIVE = "инъектора мидихлориан",
		DATIVE = "инъектору мидихлориан",
		ACCUSATIVE = "инъектор мидихлориан",
		INSTRUMENTAL = "инъектором мидихлориан",
		PREPOSITIONAL = "инъекторе мидихлориан",
	)

/obj/item/midichlorian_injector/update_icon_state()
	icon_state = used ? "injector-used" : "injector"

/obj/item/midichlorian_injector/update_desc(updates = ALL)
	. = ..()
	desc = used ? "Пустой автоинъектор." : initial(desc)

/obj/item/midichlorian_injector/attack_self(mob/living/carbon/human/user)
	if(!istype(user))
		return TRUE

	if(used)
		to_chat(user, span_warning("В [declent_ru(PREPOSITIONAL)] больше ничего не осталось."))
		return TRUE

	user.visible_message(
		span_warning("[user] вкалывает себе что-то [declent_ru(INSTRUMENTAL)]."),
		span_warning("Вы вводите себе содержимое [declent_ru(GENITIVE)].")
	)

	var/datum/martial_art/force/force_art = new
	force_art.teach(user)

	used = TRUE
	update_appearance(UPDATE_ICON_STATE|UPDATE_DESC)
	return FALSE

#undef HAS_COMBOS
#undef COMBO_ALIVE_TIME
