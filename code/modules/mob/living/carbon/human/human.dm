/mob/living/carbon/human/Initialize(mapload, datum/species/new_species = /datum/species/human)
	icon = null // This is now handled by overlays -- we just keep an icon for the sake of the map editor.
	create_dna()

	// This needs to be called very very early in human init (before organs / species are created at the minimum)
	setup_organless_effects()

	. = ..()

	if(!tts_seed)
		tts_seed = SStts.get_random_seed(src)

	// Physiology needs to be created before species, as some species modify physiology
	physiology = new(src)

	setup_dna(new_species)
	special_check_for_transplantation()

	var/datum/atom_hud/data/diagnostic/diag_hud = GLOB.huds[DATA_HUD_DIAGNOSTIC]
	diag_hud.add_atom_to_hud(src)
	med_hud_set_health()	// Updating med huds is necessary after `setup_dna()` due to the fact that while
	med_hud_set_status()	// a human does not have a heart, the hud status is displayed incorrectly.

	create_reagents(330)

	handcrafting = new()
	AddElement(/datum/element/ridable, /datum/component/riding/creature/human)
	AddElement(/datum/element/footstep, FOOTSTEP_MOB_HUMAN, 1, -6)
	AddElement(/datum/element/strippable, GLOB.strippable_human_items,  TYPE_PROC_REF(/mob/living/carbon/human/, should_strip))
	UpdateAppearance()
	GLOB.human_list += src
	RegisterSignal(src, COMSIG_COMPONENT_CLEAN_FACE_ACT, PROC_REF(clean_face))
	GLOB.interaction_panel.register_mob(src)

/mob/living/carbon/human/Destroy()
	bleeding_bodyparts.Cut()
	QDEL_NULL(physiology)
	QDEL_LIST(bodyparts)
	SSmobs.cubemonkeys -= src
	GLOB.human_list -= src
	SEND_SIGNAL(src, COMSIG_HUMAN_DESTROYED)
	GLOB.interaction_panel.unregister_mob(src)
	return ..()

/// This proc is for holding effects applied when a mob is missing certain organs
/// It is called very, very early in human init because all humans innately spawn with no organs and gain them during init
/// Gaining said organs removes these effects
/mob/living/carbon/human/proc/setup_organless_effects()
	// And no ears, and get them via set species
	ADD_TRAIT(src, TRAIT_DEAF, NO_EARS)

/mob/living/carbon/human/OpenCraftingMenu()
	handcrafting.ui_interact(src)

/mob/living/carbon/human/prepare_data_huds()
	//...sec hud images...
	update_hud_set()
	sec_hud_set_implants()
	sec_hud_set_security_status()
	//...and display them.
	add_to_all_human_data_huds()

/mob/living/carbon/human/dummy
	real_name = "Тестовая кукла"
	status_flags = CANPUSH

/mob/living/carbon/human/dummy/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_GODMODE, INNATE_TRAIT)

/mob/living/carbon/human/skrell/Initialize(mapload)
	. = ..(mapload, /datum/species/skrell)

/mob/living/carbon/human/tajaran/Initialize(mapload)
	. = ..(mapload, /datum/species/tajaran)

/mob/living/carbon/human/vulpkanin/Initialize(mapload)
	. = ..(mapload, /datum/species/vulpkanin)

/mob/living/carbon/human/unathi/Initialize(mapload)
	. = ..(mapload, /datum/species/unathi)

/mob/living/carbon/human/unathi_draconid/Initialize(mapload)
	. = ..(mapload, /datum/species/unathi/draconid)

/mob/living/carbon/human/unathi_ashwalker/Initialize(mapload)
	. = ..(mapload, /datum/species/unathi/ashwalker)

/mob/living/carbon/human/unathi_ashwalker_shaman/Initialize(mapload)
	. = ..(mapload, /datum/species/unathi/ashwalker/shaman)

/mob/living/carbon/human/vox/Initialize(mapload)
	. = ..(mapload, /datum/species/vox)

/mob/living/carbon/human/voxarmalis/Initialize(mapload)
	. = ..(mapload, /datum/species/vox/armalis)

/mob/living/carbon/human/skeleton/Initialize(mapload)
	. = ..(mapload, /datum/species/skeleton)

/mob/living/carbon/human/kidan/Initialize(mapload)
	. = ..(mapload, /datum/species/kidan)

/mob/living/carbon/human/plasma/Initialize(mapload)
	. = ..(mapload, /datum/species/plasmaman)

/mob/living/carbon/human/slime/Initialize(mapload)
	. = ..(mapload, /datum/species/slime)

/mob/living/carbon/human/grey/Initialize(mapload)
	. = ..(mapload, /datum/species/grey)

/mob/living/carbon/human/abductor/Initialize(mapload)
	. = ..(mapload, /datum/species/abductor)

/mob/living/carbon/human/diona/Initialize(mapload)
	. = ..(mapload, /datum/species/diona)
	if(!tts_seed)
		tts_seed = "Priest"

/mob/living/carbon/human/pod_diona/Initialize(mapload)
	. = ..(mapload, /datum/species/diona/pod)
	if(!tts_seed)
		tts_seed = "Priest"

/mob/living/carbon/human/machine/Initialize(mapload)
	. = ..(mapload, /datum/species/machine)

/mob/living/carbon/human/machine/created
	name = "Комплексный роботизированный блок"
	deathgasp_on_death = FALSE

/mob/living/carbon/human/machine/created/Initialize(mapload)
	. = ..()
	rename_character(null, "Комплексный роботизированный блок [rand(1, 9999)]")
	update_dna()
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(ischest(bodypart) || isgroin(bodypart))
			continue
		qdel(bodypart)
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		qdel(organ)
	regenerate_icons()
	death()
	deathgasp_on_death = TRUE

/mob/living/carbon/human/shadow/Initialize(mapload)
	. = ..(mapload, /datum/species/shadow)

/mob/living/carbon/human/shadowling/Initialize(mapload)
	. = ..(mapload, /datum/species/shadow/ling)

/mob/living/carbon/human/golem/Initialize(mapload)
	. = ..(mapload, /datum/species/golem)

/mob/living/carbon/human/golem_random/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/random)

/mob/living/carbon/human/golem_adamantine/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/adamantine)

/mob/living/carbon/human/golem_plasma/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/plasma)

/mob/living/carbon/human/golem_diamond/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/diamond)

/mob/living/carbon/human/golem_gold/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/gold)

/mob/living/carbon/human/golem_silver/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/silver)

/mob/living/carbon/human/golem_plasteel/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/plasteel)

/mob/living/carbon/human/golem_titanium/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/titanium)

/mob/living/carbon/human/golem_plastitanium/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/plastitanium)

/mob/living/carbon/human/golem_alien_alloy/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/alloy)

/mob/living/carbon/human/golem_uranium/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/uranium)

/mob/living/carbon/human/golem_plastic/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/plastic)

/mob/living/carbon/human/golem_sand/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/sand)

/mob/living/carbon/human/golem_glass/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/glass)

/mob/living/carbon/human/golem_bluespace/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/bluespace)

/mob/living/carbon/human/golem_bananium/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/bananium)

/mob/living/carbon/human/golem_tranquillite/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/tranquillite)

/mob/living/carbon/human/golem_clockwork/Initialize(mapload)
	. = ..(mapload, /datum/species/golem/clockwork)

/mob/living/carbon/human/wryn/Initialize(mapload)
	. = ..(mapload, /datum/species/wryn)

/mob/living/carbon/human/resomi/Initialize(mapload)
	. = ..(mapload, /datum/species/resomi)

/mob/living/carbon/human/nucleation/Initialize(mapload)
	. = ..(mapload, /datum/species/nucleation)

/mob/living/carbon/human/drask/Initialize(mapload)
	. = ..(mapload, /datum/species/drask)

/mob/living/carbon/human/moth/Initialize(mapload)
	. = ..(mapload, /datum/species/moth)
	if(!body_accessory)
		change_body_accessory("Plain Wings")

/mob/living/carbon/human/get_status_tab_items()
	var/list/status_tab_data = ..()
	. = status_tab_data

	status_tab_data[++status_tab_data.len] = list("Намерение:", "[a_intent]")
	status_tab_data[++status_tab_data.len] = list("Режим передвижения:", "[m_intent]")

	var/total_user_contents = get_all_contents() // cache it
	if(locate(/obj/item/gps) in total_user_contents)
		var/turf/T = get_turf(src)
		status_tab_data[++status_tab_data.len] = list("GPS:", "[COORD(T)]")
	if(locate(/obj/item/assembly/health) in total_user_contents)
		status_tab_data[++status_tab_data.len] = list("Здоровье:", "[health]")
	if(internal)
		if(!internal.air_contents)
			qdel(internal)
		else
			status_tab_data[++status_tab_data.len] = list("Оборудование для дыхания:", "[internal.declent_ru(NOMINATIVE)]")
			status_tab_data[++status_tab_data.len] = list("Внутреннее давление:", "[internal.air_contents.return_pressure()]")
			status_tab_data[++status_tab_data.len] = list("Давление на выходе:", "[internal.distribute_pressure]")

	// I REALLY need to split up status panel things into datums
	var/mob/living/simple_animal/borer/borer = has_brain_worms()
	if(borer?.controlling)
		status_tab_data[++status_tab_data.len] = list("Объём химикатов:", borer.chemicals)
		status_tab_data[++status_tab_data.len] = list("Стадия:", borer.antag_datum.borer_rank.rankname)
		status_tab_data[++status_tab_data.len] = list("Очки эволюции:", borer.antag_datum.evo_points)

	if(mind)
		var/datum/antagonist/changeling/cling = mind.has_antag_datum(/datum/antagonist/changeling)
		if(cling)
			status_tab_data[++status_tab_data.len] = list("Объём химикатов:", "[cling.chem_charges]/[cling.chem_storage]")
			status_tab_data[++status_tab_data.len] = list("ДНК поглощено:", "[cling.absorbed_count]")

		var/datum/antagonist/vampire/vamp = mind.has_antag_datum(/datum/antagonist/vampire)
		if(vamp)
			status_tab_data[++status_tab_data.len] = list("Всего крови:", "[vamp.bloodtotal]")
			status_tab_data[++status_tab_data.len] = list("Доступная кровь:", "[vamp.bloodusable]")

		if(isclocker(mind.current))
			status_tab_data[++status_tab_data.len] = list("Заряд:", "[GLOB.clockwork_power]")

		var/datum/antagonist/ninja/ninja = mind?.has_antag_datum(/datum/antagonist/ninja)
		if(ninja?.my_suit)
			status_tab_data[++status_tab_data.len] = list("Заряд костюма:","[ninja.get_cell_charge()]")
			status_tab_data[++status_tab_data.len] = list("Заряд рывков:","[ninja.get_dash_charge()]")

	if(isspacepod(loc))
		var/obj/spacepod/S = loc
		status_tab_data[++status_tab_data.len] = list("Заряд челнока:", "[istype(S.battery) ? "[(S.battery.charge / S.battery.maxcharge) * 100]" : "Батарея отсутствует"]")
		status_tab_data[++status_tab_data.len] = list("Целостность челнока:", "[!S.health ? "0" : "[(S.health / initial(S.health)) * 100]"]%")

/// Define used for calculating explosve damage and effects upon humanoids. Result is >= 0
#define ex_armor_reduction(value, armor) (clamp(value * (1 - (armor / 100)), 0, INFINITY))

/mob/living/carbon/human/ex_act(severity, turf/epicenter)
	var/bruteloss = 0
	var/burnloss = 0

	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return FALSE

	var/armor = getarmor(attack_flag = BOMB)	//Average bomb protection
	var/limb_loss_reduction = floor(armor / 25) //It's guaranteed that every 25th armor point will protect from one delimb
	var/limbs_affected = 0

	switch(severity)
		if(EXPLODE_DEVASTATE)
			if(prob(ex_armor_reduction(100, armor)) && armor < 100)
				gib()
				return FALSE
			else
				bruteloss += 500
				limbs_affected = pick(2,3,4)

		if(EXPLODE_HEAVY)
			bruteloss += 60
			burnloss += 60
			limbs_affected = pick(1, 2, 3)

			if(check_ear_prot() < HEARING_PROTECTION_TOTAL)
				AdjustDeaf(ex_armor_reduction(120 SECONDS, armor))
				var/obj/item/organ/internal/ears/ears = get_int_organ(/obj/item/organ/internal/ears)
				if(istype(ears))
					ears.internal_receive_damage(ex_armor_reduction(30, armor))

		if(EXPLODE_LIGHT)
			bruteloss += 30
			limbs_affected = pick(0, 1)

			if(check_ear_prot() < HEARING_PROTECTION_TOTAL)
				AdjustDeaf(ex_armor_reduction(60 SECONDS, armor))

	limbs_affected = max(limbs_affected - limb_loss_reduction, 0)
	if(epicenter)
		var/throw_distance = round(severity + ex_armor_reduction(severity, armor), 1)
		var/throw_speed = severity * 4 - 2 + ex_armor_reduction(severity, armor)
		var/dir_if_centered = epicenter == get_turf(src) ? rand(0, 10) : null
		var/turf/turf_to_land
		if(!dir_if_centered)
			turf_to_land = get_turf_in_angle(get_angle(epicenter, src), get_turf(src), throw_distance)
		else
			turf_to_land = get_turf_in_angle(get_angle(epicenter, get_step(src, dir_if_centered)), get_turf(src), throw_distance)

		throw_at(turf_to_land, throw_distance, throw_speed)

	if(limbs_affected > 0)
		process_dismember(limbs_affected)
	bruteloss = ex_armor_reduction(bruteloss, armor)
	burnloss = ex_armor_reduction(burnloss, armor)
	take_overall_damage(bruteloss, burnloss, used_weapon = "Explosive Blast")

	return ..()

/mob/living/carbon/human/proc/process_dismember(limbs_affected)
	var/list/valid_limbs = bodyparts.Copy()

	while(limbs_affected && length(valid_limbs))
		var/obj/item/organ/external/processing_dismember = pick_n_take(valid_limbs)
		if(processing_dismember.limb_zone != BODY_ZONE_CHEST && processing_dismember.limb_zone != BODY_ZONE_HEAD && processing_dismember.limb_zone != BODY_ZONE_PRECISE_GROIN)
			processing_dismember.droplimb(TRUE, DROPLIMB_SHARP, FALSE, TRUE)
			limbs_affected--

#undef ex_armor_reduction

/mob/living/carbon/human/blob_act(obj/structure/blob/B)
	if(stat == DEAD)
		return
	SEND_SIGNAL(src, COMSIG_ATOM_BLOB_ACT, B)
	show_message(span_userdanger("Вас атакует блоб!"))
	var/dam_zone = list(
		BODY_ZONE_CHEST,
		BODY_ZONE_PRECISE_GROIN,
		BODY_ZONE_HEAD,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
		BODY_ZONE_PRECISE_L_HAND,
		BODY_ZONE_PRECISE_R_HAND,
		BODY_ZONE_PRECISE_L_FOOT,
		BODY_ZONE_PRECISE_R_FOOT,
	)
	var/obj/item/organ/external/affecting = get_organ(ran_zone(dam_zone))
	apply_damage(5, BRUTE, affecting, run_armor_check(affecting, MELEE))

/// Get rank from ID from hands, wear_id, pda, and then from uniform
/mob/living/carbon/human/proc/get_authentification_rank(if_no_id = "Без ID", if_no_job = "Без должности")
	var/obj/item/card/id/id = get_id_card()
	if(id)
		return id.rank ? id.rank : if_no_job
	return if_no_id

/// gets assignment from wear_id ID or PDA itself
/// Useful when player do something with computers
/mob/living/carbon/human/proc/get_assignment(if_no_id = "Без ID", if_no_job = "Без должности")
	if(!wear_id)
		return if_no_id
	var/obj/item/card/id/id = wear_id.GetID()
	if(istype(id))
		return id.assignment
	var/obj/item/pda/pda = wear_id
	if(istype(pda))
		return pda.ownjob
	return if_no_job

/// gets name from ID or ID inside PDA or PDA itself
/// Useful when player do something with computers
/mob/living/carbon/human/proc/get_authentification_name(if_no_id = UNKNOWN_NAME_RUS)
	var/name = if_no_id
	if(wear_id)
		if(wear_id.GetID())
			var/obj/item/card/id/id = wear_id.GetID()
			name = id.registered_name
		else if(is_pda(wear_id))
			var/obj/item/pda/pda = wear_id
			name = pda.owner
	return name

/// repurposed proc. Now it combines get_id_name() and get_face_name() to determine a mob's name variable. Made into a seperate proc as it'll be useful elsewhere
/mob/living/carbon/human/get_visible_name(add_id_name = TRUE)
	if(name_override)
		return name_override
	if(wear_mask && (wear_mask.flags_inv & HIDENAME))	//Wearing a mask which hides our face, use id-name if possible
		return get_id_name(UNKNOWN_NAME_RUS)
	if(head && (head.flags_inv & HIDENAME))
		return get_id_name(UNKNOWN_NAME_RUS)		//Likewise for hats
	var/face_name = get_face_name()
	var/id_name = get_id_name("")
	if(add_id_name && id_name && (id_name != face_name))
		return "[face_name] (как [id_name])"
	return face_name

/// Returns "Unknown" if facially disfigured and real_name if not. Useful for setting name when polyacided or when updating a human's name variable
/mob/living/carbon/human/proc/get_face_name()
	var/obj/item/organ/external/head_organ = get_organ(BODY_ZONE_HEAD)
	if(!head_organ || head_organ.is_disfigured() || cloneloss > 50 || !real_name || HAS_TRAIT(src, TRAIT_HUSK))	//disfigured. use id-name if possible
		return UNKNOWN_NAME_RUS
	return real_name

/**
 * Gets name from ID or PDA itself, ID inside PDA doesn't matter.
 * Useful when player is being seen by other mobs.
 *
 * Arguments:
 * * if_no_id - What to return if we have no ID or PDA
 */
/mob/living/carbon/human/proc/get_id_name(if_no_id = UNKNOWN_NAME_RUS)
	var/obj/item/card/id/id = wear_id?.GetID()
	if(istype(id))
		return id.registered_name

	if(is_pda(wear_id))
		var/obj/item/pda/pda = wear_id
		return pda.owner

	if(istype(wear_id, /obj/item/storage/wallet))
		var/obj/item/storage/wallet/wallet = wear_id
		return wallet.front_id ? wallet.front_id.registered_name : if_no_id

	return if_no_id	//to prevent null-names making the mob unclickable

/// Gets ID card object from hands only
/mob/living/carbon/human/proc/get_id_from_hands()
	var/obj/item/card/id/id = null
	var/obj/item/active_hand = get_active_hand()
	var/obj/item/inactive_hand = get_inactive_hand()
	if(istype(active_hand) && active_hand.GetID())
		id = active_hand.GetID()
	else if(istype(inactive_hand) && inactive_hand.GetID())
		id = inactive_hand.GetID()
	return id

/mob/living/carbon/human/update_sight()
	if(!client)
		return

	if(stat == DEAD)
		grant_death_vision()
		return

	dna.species.update_sight(src)
	SEND_SIGNAL(src, COMSIG_MOB_UPDATE_SIGHT)
	sync_lighting_plane_alpha()

/// Calculates the siemens coeff based on clothing and species, can also restart hearts.
/mob/living/carbon/human/electrocute_act(shock_damage, atom/source, siemens_coeff = 1, flags = NONE, jitter_time = 10 SECONDS, stutter_time = 6 SECONDS, stun_duration = 4 SECONDS)
	//Calculates the siemens coeff based on clothing. Completely ignores the arguments
	if(flags & SHOCK_TESLA) //I hate this entire block. This gets the siemens_coeff for tesla shocks
		if(gloves && gloves.siemens_coefficient <= 0)
			siemens_coeff -= 0.5
		if(wear_suit)
			if(wear_suit.siemens_coefficient == -1)
				siemens_coeff -= 1
			else if(wear_suit.siemens_coefficient <= 0)
				siemens_coeff -= 0.95
		siemens_coeff = max(siemens_coeff, 0)
	else if(!(flags & SHOCK_NOGLOVES)) //This gets the siemens_coeff for all non tesla shocks
		if(gloves)
			siemens_coeff *= gloves.siemens_coefficient
	siemens_coeff *= physiology.siemens_coeff
	siemens_coeff *= dna.species.siemens_coeff
	. = ..()
	//Don't go further if the shock was blocked/too weak.
	if(!.)
		return .
	if(!(flags & SHOCK_ILLUSION))
		if(shock_damage * siemens_coeff >= 5)
			INVOKE_ASYNC(src, PROC_REF(force_say))
		if(undergoing_cardiac_arrest() && (shock_damage * siemens_coeff >= 1) && prob(25))
			if(set_heartattack(FALSE) && stat == CONSCIOUS)
				to_chat(src, span_warning("Вы чувствуете, как ваше сердце вновь бьётся!"))

	if(!(flags & SHOCK_NO_HUMAN_ANIM))
		electrocution_animation(4 SECONDS, client_only = (flags & SHOCK_ILLUSION))

	dna.species.spec_electrocute_act(src, shock_damage, source, siemens_coeff, flags, jitter_time, stutter_time, stun_duration)

/// Flashes a skeleton overlay for the given duration, recoloring the mob only for a public animation.
/mob/living/carbon/human/proc/electrocution_animation(anim_duration, client_only = FALSE)
	if(client_only)
		illusory_electrocution_animation(anim_duration)
		return

	var/mutable_appearance/zap_appearance

	// If we have a species, we need to handle mutant parts and stuff
	if(dna?.species)
		add_atom_colour(COLOR_BLACK, TEMPORARY_COLOUR_PRIORITY)
		var/static/mutable_appearance/shock_animation_dna
		if(!shock_animation_dna)
			shock_animation_dna = mutable_appearance('icons/mob/human.dmi', "electrocuted_base")
			shock_animation_dna.appearance_flags |= RESET_COLOR|KEEP_APART
		zap_appearance = shock_animation_dna

	// Otherwise do a generic animation
	else
		var/static/mutable_appearance/shock_animation_generic
		if(!shock_animation_generic)
			shock_animation_generic = mutable_appearance('icons/mob/human.dmi', "electrocuted_generic")
			shock_animation_generic.appearance_flags |= RESET_COLOR|KEEP_APART
		zap_appearance = shock_animation_generic

	add_overlay(zap_appearance)
	addtimer(CALLBACK(src, PROC_REF(end_electrocution_animation), zap_appearance), anim_duration)

/mob/living/carbon/human/proc/illusory_electrocution_animation(anim_duration)
	if(!client)
		return

	var/skeleton_state = dna?.species ? "electrocuted_base" : "electrocuted_generic"
	var/image/skeleton = image('icons/mob/human.dmi', src, icon_state = skeleton_state, layer = ABOVE_MOB_LAYER)
	skeleton.appearance_flags |= RESET_COLOR|KEEP_APART
	SET_PLANE_EXPLICIT(skeleton, ABOVE_GAME_PLANE, src)
	flick_overlay(skeleton, list(client), anim_duration)

/mob/living/carbon/human/proc/end_electrocution_animation(mutable_appearance/zap_appearance)
	remove_atom_colour(TEMPORARY_COLOUR_PRIORITY, COLOR_BLACK)
	cut_overlay(zap_appearance)

/mob/living/carbon/human/Topic(href, href_list)
	if(in_range(src, usr) && !usr.incapacitated && !HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED))

		if(href_list["embedded_object"])
			var/obj/item/organ/external/bodypart = locateUID(href_list["embedded_limb"])

			if(QDELETED(bodypart) || !LAZYLEN(bodypart.embedded_objects))
				return

			var/obj/item/thing = locateUID(href_list["embedded_object"])
			if(QDELETED(thing) || thing.loc != bodypart) // no item, no limb, or item is not in limb or in the person anymore
				return

			var/time_taken = thing.embedded_unsafe_removal_time * thing.w_class

			usr.visible_message(
				span_warning("[usr] пыта[PLUR_ET_YUT(usr)]ся извлечь [thing.declent_ru(ACCUSATIVE)] из [GLOB.body_zone[bodypart.limb_zone][GENITIVE]]."),
				span_warning("Вы пытаетесь извлечь [thing.declent_ru(ACCUSATIVE)] из [GLOB.body_zone[bodypart.limb_zone][GENITIVE]]."),
			)

			if(do_after(usr, time_taken, src))
				if(QDELETED(thing) || QDELETED(bodypart) || thing.loc != bodypart || !LAZYIN(bodypart.embedded_objects, thing))
					return
				bodypart.remove_embedded_object(thing)
				apply_damage(thing.embedded_unsafe_removal_pain_multiplier * thing.w_class, def_zone = bodypart)	//It hurts to rip it out, get surgery you dingus.
				usr.put_in_hands(thing)
				if(ishuman(usr))
					var/mob/living/carbon/human/h_user = usr
					if(h_user.has_pain())
						h_user.emote("scream")
				usr.visible_message(
					span_warning("[usr] с усилием извлека[PLUR_ET_YUT(usr)] [thing.declent_ru(ACCUSATIVE)] из [GLOB.body_zone[bodypart.limb_zone][GENITIVE]]!"),
					span_notice("Вы успешно извлекаете [thing.declent_ru(ACCUSATIVE)] из [GLOB.body_zone[bodypart.limb_zone][GENITIVE]]."),
				)
			return

		if(href_list["tourniquet_object"])
			var/obj/item/organ/external/bodypart = locateUID(href_list["limb"])
			if(QDELETED(bodypart) || !bodypart.tourniquet)
				return
			bodypart.tourniquet.remove_from_bodypart(usr)
			return

		if(href_list["open_fracture_limb"])
			var/obj/item/organ/external/bodypart = locateUID(href_list["open_fracture_limb"])
			if(QDELETED(bodypart) || !bodypart.has_fracture() || bodypart.fracture != FRACTURE_TYPE_OPEN)
				return
			GET_SKILL_LEVEL(usr, /datum/skill/medical/heal, heal_skill_level)
			if(heal_skill_level < SKILL_LEVEL_BEGINNER)
				balloon_alert(usr, "проблема с навыками")
				return
			// level 2 - 20%, levl 3 - 40%, level 4 - 60%, level 5 - 80%, level 6,7 - 100%
			var/reattach_chance = min(100, 20 * (heal_skill_level - SKILL_LEVEL_NONE))
			if(usr != src) // double chance
				reattach_chance = min(100, reattach_chance * 2)
			if(!do_after(usr, 10 SECONDS, src, max_interact_count = 1))
				return
			if(QDELETED(bodypart) || !bodypart.has_fracture() || bodypart.fracture != FRACTURE_TYPE_OPEN)
				return
			bodypart.owner.emote("scream")
			if(prob(reattach_chance)) //success
				bodypart.fracture = FRACTURE_TYPE_CLOSED
				balloon_alert(usr, "кость вправлена")
				return
			bodypart.owner.custom_pain("Ваш[GEND_A_E_I(bodypart)] [bodypart.declent_ru_base(NOMINATIVE)] горит огнем!")
			bodypart.external_receive_damage(brute = bodypart.fracture.reattach_fail_damage)
			bodypart.bleeding_amount = min(bodypart.bleeding_amount, bodypart.max_bleeding_amount)
			return

	if(href_list["criminal"])
		if(hasHUD(usr, EXAMINE_HUD_SECURITY_WRITE))
			if(usr.incapacitated)
				return
			var/found_record = 0
			var/perpname = get_visible_name(add_id_name = FALSE)

			if(perpname != UNKNOWN_NAME_RUS)
				for(var/datum/data/record/E in GLOB.data_core.general)
					if(E.fields["name"] == perpname)
						for(var/datum/data/record/R in GLOB.data_core.security)
							if(R.fields["id"] == E.fields["id"])

								var/setcriminal = tgui_input_list(usr, "Выберите новый статус для выбранного гуманоида", "ИЛС службы безопасности", list(SEC_RECORD_STATUS_NONE, SEC_RECORD_STATUS_ARREST, SEC_RECORD_STATUS_SEARCH, SEC_RECORD_STATUS_MONITOR, SEC_RECORD_STATUS_DEMOTE, SEC_RECORD_STATUS_INCARCERATED, SEC_RECORD_STATUS_PAROLLED, SEC_RECORD_STATUS_RELEASED), R.fields["criminal"])
								if(!setcriminal)
									return
								var/t1 = tgui_input_text(usr, "Укажите причину", "ИЛС службы безопасности", null, max_length = MAX_MESSAGE_LEN)
								if(!t1)
									t1 = "(нет)"

								if(hasHUD(usr, EXAMINE_HUD_SECURITY_WRITE) && setcriminal != "Cancel")
									found_record = 1
									if(R.fields["criminal"] == SEC_RECORD_STATUS_EXECUTE)
										to_chat(usr, span_warning("Невозможно сменить охранный статус на гуманоиде с активным статусом \"Казнь\". Используйте стационарную консоль."))
										balloon_alert(usr, "смена статуса отменена!")
									else
										var/rank
										var/law_level = LAW_LEVEL_BASE
										if(ishuman(usr))
											var/mob/living/carbon/human/U = usr
											rank = U.get_assignment()
											var/obj/item/card/id/cart =  U.get_id_card()
											law_level = is_id_card(cart)? cart.law_level : LAW_LEVEL_BASE
										else if(isrobot(usr))
											var/mob/living/silicon/robot/U = usr
											rank = "[U.modtype?.name] [U.braintype]"
											law_level = LAW_LEVEL_BASE
										else if(isAI(usr))
											rank = JOB_TITLE_AI
											law_level = LAW_LEVEL_BASE
										set_criminal_status(usr, R, setcriminal, t1, rank, law_level = law_level)
								break // Git out of the securiy records loop!
						if(found_record)
							break // Git out of the general records

			if(!found_record)
				to_chat(usr, span_warning("Информация о выбранном гуманоиде отсутствует в базе данных."))

	if(href_list["secrecord"])
		if(hasHUD(usr, EXAMINE_HUD_SECURITY_READ))
			if(usr.incapacitated)
				return
			var/perpname = get_visible_name(add_id_name = FALSE)
			var/read = 0

			for(var/datum/data/record/E in GLOB.data_core.general)
				if(E.fields["name"] == perpname)
					for(var/datum/data/record/R in GLOB.data_core.security)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(usr, EXAMINE_HUD_SECURITY_READ))
								to_chat(usr, "<b>Name:</b> [R.fields["name"]]	<b>Criminal Status:</b> [R.fields["criminal"]]")
								to_chat(usr, "<b>Minor Crimes:</b> [R.fields["mi_crim"]]")
								to_chat(usr, "<b>Details:</b> [R.fields["mi_crim_d"]]")
								to_chat(usr, "<b>Major Crimes:</b> [R.fields["ma_crim"]]")
								to_chat(usr, "<b>Details:</b> [R.fields["ma_crim_d"]]")
								to_chat(usr, "<b>Notes:</b> [R.fields["notes"]]")
								to_chat(usr, "<a href='byond://?src=[UID()];secrecordComment=`'>\[View Comment Log\]</a>")
								read = 1

			if(!read)
				to_chat(usr, span_warning("Unable to locate a data core entry for this person."))

	if(href_list["secrecordComment"])
		if(hasHUD(usr, EXAMINE_HUD_SECURITY_READ))
			if(usr.incapacitated && !isobserver(usr)) //give the ghosts access to "View Comment Log" while they can't manipulate it
				return
			var/perpname = get_visible_name(add_id_name = FALSE)
			var/read = 0

			for(var/datum/data/record/E in GLOB.data_core.general)
				if(E.fields["name"] == perpname)
					for(var/datum/data/record/R in GLOB.data_core.security)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(usr, EXAMINE_HUD_SECURITY_READ))
								read = 1
								if(LAZYLEN(R.fields["comments"]))
									for(var/c in R.fields["comments"])
										to_chat(usr, c)
								else
									to_chat(usr, span_warning("No comments found"))
								if(hasHUD(usr, EXAMINE_HUD_SECURITY_WRITE))
									to_chat(usr, "<a href='byond://?src=[UID()];secrecordadd=`'>\[Add comment\]</a>")

			if(!read)
				to_chat(usr, span_warning("Unable to locate a data core entry for this person."))

	if(href_list["secrecordadd"])
		if(usr.incapacitated || HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED) || !hasHUD(usr, EXAMINE_HUD_SECURITY_WRITE))
			return
		var/raw_input = tgui_input_text(usr, "Add Comment:", "Security records", multiline = TRUE, encode = FALSE)
		var/sanitized = copytext(trim(sanitize(raw_input)), 1, MAX_MESSAGE_LEN)
		if(!sanitized || usr.incapacitated || HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED) || !hasHUD(usr,  EXAMINE_HUD_SECURITY_WRITE))
			return
		add_comment(usr, "security", sanitized)

	if(href_list["medical"])
		if(hasHUD(usr, EXAMINE_HUD_MEDICAL))
			if(usr.incapacitated)
				return
			var/modified = 0
			var/perpname = get_visible_name(add_id_name = FALSE)

			for(var/datum/data/record/E in GLOB.data_core.general)
				if(E.fields["name"] == perpname)
					for(var/datum/data/record/R in GLOB.data_core.general)
						if(R.fields["id"] == E.fields["id"])
							var/setmedical = tgui_input_list(usr, "Specify a new medical status for this person.", "Medical HUD", list("*SSD*", "*Deceased*", "Physically Unfit", "Active", "Disabled", "Cancel"), R.fields["p_stat"])

							if(hasHUD(usr, EXAMINE_HUD_MEDICAL))
								if(setmedical != "Cancel")
									R.fields["p_stat"] = setmedical
									modified = 1
									if(length(GLOB.PDA_Manifest))
										GLOB.PDA_Manifest.Cut()

									spawn()
										sec_hud_set_security_status()

			if(!modified)
				to_chat(usr, span_warning("Unable to locate a data core entry for this person."))

	if(href_list["medrecord"])
		if(hasHUD(usr, EXAMINE_HUD_MEDICAL))
			if(usr.incapacitated)
				return
			var/read = 0
			var/perpname = get_visible_name(add_id_name = FALSE)

			for(var/datum/data/record/E in GLOB.data_core.general)
				if(E.fields["name"] == perpname)
					for(var/datum/data/record/R in GLOB.data_core.medical)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(usr, EXAMINE_HUD_MEDICAL))
								to_chat(usr, "<b>Name:</b> [R.fields["name"]]	<b>Blood Type:</b> [R.fields["b_type"]]")
								to_chat(usr, "<b>DNA:</b> [R.fields["b_dna"]]")
								to_chat(usr, "<b>Minor Disabilities:</b> [R.fields["mi_dis"]]")
								to_chat(usr, "<b>Details:</b> [R.fields["mi_dis_d"]]")
								to_chat(usr, "<b>Major Disabilities:</b> [R.fields["ma_dis"]]")
								to_chat(usr, "<b>Details:</b> [R.fields["ma_dis_d"]]")
								to_chat(usr, "<b>Notes:</b> [R.fields["notes"]]")
								to_chat(usr, "<a href='byond://?src=[UID()];medrecordComment=`'>\[View Comment Log\]</a>")
								read = 1

			if(!read)
				to_chat(usr, span_warning("Unable to locate a data core entry for this person."))

	if(href_list["medrecordComment"])
		if(hasHUD(usr, EXAMINE_HUD_MEDICAL))
			if(usr.incapacitated)
				return
			var/perpname = get_visible_name(add_id_name = FALSE)
			var/read = FALSE

			for(var/datum/data/record/E in GLOB.data_core.general)
				if(E.fields["name"] == perpname)
					for(var/datum/data/record/R in GLOB.data_core.medical)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(usr, EXAMINE_HUD_MEDICAL))
								read = TRUE
								if(LAZYLEN(R.fields["comments"]))
									for(var/c in R.fields["comments"])
										to_chat(usr, c)
								else
									to_chat(usr, span_warning("No comment found"))
								to_chat(usr, "<a href='byond://?src=[UID()];medrecordadd=`'>\[Add comment\]</a>")

			if(!read)
				to_chat(usr, span_warning("Unable to locate a data core entry for this person."))

	if(href_list["medrecordadd"])
		if(usr.incapacitated || HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED) || !hasHUD(usr, EXAMINE_HUD_MEDICAL))
			return
		var/raw_input = tgui_input_text(usr, "Add Comment:", "Medical records", multiline = TRUE, encode = FALSE)
		var/sanitized = copytext(trim(sanitize(raw_input)), 1, MAX_MESSAGE_LEN)
		if(!sanitized || usr.incapacitated || HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED) || !hasHUD(usr,  EXAMINE_HUD_MEDICAL))
			return
		add_comment(usr, "medical", sanitized)

	if(href_list["employment_more"])
		if(hasHUD(usr, EXAMINE_HUD_SKILLS))
			if(usr.incapacitated && !isobserver(usr))
				return

			var/skills
			var/perpname = get_visible_name(add_id_name = FALSE)
			if(perpname)
				for(var/datum/data/record/E in GLOB.data_core.general)
					if(E.fields["name"] == perpname)
						skills = E.fields["notes"]
						break
				if(skills)
					to_chat(usr, "[span_deptradio("Employment records: [skills]")]\n")

	. = ..()

/// check_eye_prot()
/// Returns a number between -1 to 2
/mob/living/carbon/human/check_eye_prot()
	var/eye_prot = ..()
	if(istype(head, /obj/item/clothing/head))			//are they wearing something on their head
		var/obj/item/clothing/head/HFP = head			//if yes gets the flash protection value from that item
		eye_prot += HFP.flash_protect
	if(istype(glasses, /obj/item/clothing/glasses))		//glasses
		var/obj/item/clothing/glasses/GFP = glasses
		eye_prot += GFP.flash_protect
	if(istype(wear_mask, /obj/item/clothing/mask))		//mask
		var/obj/item/clothing/mask/MFP = wear_mask
		eye_prot += MFP.flash_protect
	for(var/obj/item/organ/internal/cyberimp/eyes/EFP in internal_organs)
		eye_prot += EFP.flash_protect
	return eye_prot

/mob/living/carbon/human/check_ear_prot()
	. = ..()
	if(.)
		return .
	if(HAS_TRAIT(src, TRAIT_DEAF))
		return HEARING_PROTECTION_TOTAL

	if(!(l_ear || r_ear || head))
		return

	if((head && head?.item_flags & HEARING_PROTECTION_TOTAL) || (l_ear && l_ear?.item_flags & HEARING_PROTECTION_TOTAL) || (r_ear && r_ear?.item_flags & HEARING_PROTECTION_TOTAL))
		return HEARING_PROTECTION_TOTAL

	if((head && head?.item_flags & BANGPROTECT_MINOR) || (l_ear && l_ear?.item_flags & BANGPROTECT_MINOR) || (r_ear && r_ear?.item_flags & BANGPROTECT_MINOR))
		return BANGPROTECT_MINOR

/mob/living/carbon/human/abiotic(full_body = FALSE)
	if(full_body && ((src.l_hand && !(src.l_hand.item_flags & ABSTRACT)) || (src.r_hand && !(src.r_hand.item_flags & ABSTRACT)) || (src.back || src.wear_mask || src.head || src.shoes || src.w_uniform || src.wear_suit || src.glasses || src.l_ear || src.r_ear || src.gloves)))
		return TRUE

	if((src.l_hand && !(src.l_hand.item_flags & ABSTRACT)) || (src.r_hand && !(src.r_hand.item_flags & ABSTRACT)))
		return TRUE

	return FALSE

/mob/living/carbon/human/proc/check_dna()
	dna.check_integrity(src)

/mob/living/carbon/human/proc/play_xylophone()
	if(!src.xylophone)
		visible_message(
			span_warning("[src] начина[PLUR_ET_YUT(src)] играть на своей грудной клетке, как на ксилофоне."),
			span_notice("Вы начинаете играть на своей грудной клетке, как на ксилофоне."),
			span_warning("Вы слышите звуки игры на ксилофоне, сильно напоминающие стук костей.")
		)
		var/song = pick('sound/effects/xylophone1.ogg','sound/effects/xylophone2.ogg','sound/effects/xylophone3.ogg')
		playsound(loc, song, 50, TRUE, -1)
		xylophone = 1
		spawn(1200)
			xylophone=0
	return

/mob/living/carbon/human/can_inject(mob/user, error_msg, target_zone, penetrate_thick = FALSE, ignore_pierceimmune = FALSE)
	. = TRUE

	if(!target_zone)
		if(!user)
			. = FALSE
			CRASH("can_inject() called on a human mob with neither a user nor a targeting zone selected.")
		else
			target_zone = user.zone_selected

	var/obj/item/organ/external/affecting = get_organ(target_zone)
	if(!affecting)
		. = FALSE
		balloon_alert(user, "конечность отсутствует!")
	else if(affecting.is_robotic())
		. = FALSE
		balloon_alert(user, "конечность неорганическая!")
	// affecting.open = ORGAN_ORGANIC_ENCASED_OPEN after scalpel->hemostat->retractor
	else if(!ignore_pierceimmune && affecting.open < ORGAN_ORGANIC_ENCASED_OPEN && HAS_TRAIT(src, TRAIT_PIERCEIMMUNE))
		. = FALSE
	else if(covered_with_thick_material(target_zone) && !penetrate_thick)
		. = FALSE
	if(!. && error_msg && user)
		balloon_alert(user, "закрыто чем-то плотным!")

/mob/living/carbon/human/check_obscured_slots(check_transparent)
	. = ..()

	var/hidden_flags = NONE

	for(var/obj/item/equipped_item as anything in get_equipped_items())
		var/item_flags = equipped_item.flags_inv
		if(check_transparent && equipped_item.flags_inv_transparent)
			item_flags ^= equipped_item.flags_inv_transparent
		hidden_flags |= item_flags

	if(hidden_flags & HIDEGLOVES)
		. |= ITEM_SLOT_GLOVES
	if(hidden_flags & HIDEJUMPSUIT)
		. |= ITEM_SLOT_CLOTH_INNER
	if(hidden_flags & HIDESHOES)
		. |= ITEM_SLOT_FEET
	if(hidden_flags & HIDEMASK)
		. |= ITEM_SLOT_MASK
	if(hidden_flags & HIDEGLASSES)
		. |= ITEM_SLOT_EYES
	if(hidden_flags & HIDEHEADSETS)
		. |= ITEM_SLOT_EARS

/mob/living/carbon/human/proc/check_has_mouth()
	// Todo, check stomach organ when implemented.
	var/obj/item/organ/external/head/H = get_organ(BODY_ZONE_HEAD)
	if(!H || !H.can_intake_reagents)
		return 0
	return 1

/mob/living/carbon/human/get_visible_gender()
	var/skipface = (wear_mask && (wear_mask.flags_inv & HIDENAME)) || (head && (head.flags_inv & HIDENAME))
	if(skipface && (check_obscured_slots() & ITEM_SLOT_CLOTH_INNER))
		return PLURAL
	return gender

/mob/living/carbon/human/get_visible_species()
	var/displayed_species = dna.species.name
	for(var/obj/item/clothing/C in src)			//Disguise checks
		if(C == head || C == wear_suit || C == wear_mask || C == w_uniform || C == belt || C == back)
			if(C.species_disguise)
				displayed_species = C.species_disguise
	return displayed_species

/mob/living/carbon/human/proc/increase_germ_level(n)
	if(gloves)
		gloves.germ_level += n
	else
		germ_level += n

/**
 * Regenerate missing limbs/organs with defined in species datum.
 */
/mob/living/carbon/human/proc/check_and_regenerate_organs()
	var/datum/species/species = dna?.species
	if(!species)
		return FALSE

	for(var/limb_zone in species.has_limbs)
		if(!bodyparts_by_name[limb_zone])
			var/list/organ_data = species.has_limbs[limb_zone]
			var/limb_path = organ_data["path"]
			var/obj/item/organ/new_organ = new limb_path(src)
			organ_data["descriptor"] = new_organ.name

	for(var/organ_slot in species.has_organ)
		if(!internal_organs_slot[organ_slot])
			var/organ_path = species.has_organ[organ_slot]
			new organ_path(src)

	recalculate_limbs_status()
	return TRUE

/mob/living/carbon/human/proc/is_lung_ruptured()
	var/obj/item/organ/internal/lungs/L = get_int_organ(/obj/item/organ/internal/lungs)
	if(!L)
		return 0

	return L.is_bruised()

/mob/living/carbon/human/proc/rupture_lung()
	var/obj/item/organ/internal/lungs/L = get_int_organ(/obj/item/organ/internal/lungs)
	if(!L)
		return 0

	if(!L.is_bruised())
		custom_pain("Вы чувствуете острую боль у себя в груди!")
		L.damage = L.min_bruised_damage

/mob/living/carbon/human/cuff_resist(obj/item/I, cuff_break = FALSE)
	if(HAS_TRAIT(src, TRAIT_HULK))
		say(pick(";РААААА!", ";УУУГГГГХХХ!", ";РЫЫЫЫЫЫ!", ";УААААААА!"))
		return ..(I, cuff_break = TRUE)
	return ..()

/mob/living/carbon/human/generate_name()
	name = dna.species.get_random_name(gender)
	real_name = name
	if(dna)
		dna.real_name = name
	return name

GAME_VERB_SRC(/mob/living/carbon/human, check_pulse, view(1), "Проверить пульс", VERB_CATEGORY_HIDDEN)
	var/self = 0

	if(!isliving(usr) || usr.incapacitated || HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED))
		return

	if(usr == src)
		self = 1
	if(!self)
		usr.visible_message(
			span_notice("[usr] склоня[PLUR_ET_YUT(usr)]ся над [declent_ru(INSTRUMENTAL)], нащупыва[PLUR_ET_YUT(usr)] у н[GEND_HIS_HER(src)] артерию и замира[PLUR_ET_YUT(usr)], будто бы что-то считая."),
			ignored_mobs = usr
		)
		balloon_alert(usr, "обнаружение пульса...")
	else
		usr.visible_message(
			span_notice("[usr] прижима[PLUR_ET_YUT(usr)] пальцы к артерии и замира[PLUR_ET_YUT(usr)], будто бы что-то считая."),
			ignored_mobs = usr
		)
		balloon_alert(usr, "обнаружение пульса...")

	sleep(10) // so balloon_alerts won't overlap each other
	if(src.pulse)
		balloon_alert(usr, "пульс есть, измерение...")
	else
		balloon_alert(usr, "пульса нет!")//it is REALLY UNLIKELY that a dead person would check his

		return

	var/time = world.time
	sleep(60)
	if(usr.l_move_time >= time)	//checks if our mob has moved during the sleep()
		balloon_alert(usr, "вы подвинулись во время измерения!")
	else
		to_chat(usr, span_notice("[self ? "Ваш пульс" : "Пульс [declent_ru(ACCUSATIVE)]"] – [src.get_pulse(GETPULSE_HAND)]."))
		balloon_alert(usr, "пульс замерен")

/**
 * Set up DNA and species.
 *
 * Arguments:
 * * new_species - The new species to assign.
 * * monkeybasic - If `TRUE` will skip randomization of the last SE block
 */
/mob/living/carbon/human/proc/setup_dna(datum/species/new_species, monkeybasic = FALSE)
	set_species(new_species, use_default_color = TRUE, delay_icon_update = TRUE, skip_same_check = TRUE)
	// Name
	real_name = dna.species.get_random_name(gender)
	name = real_name
	mind?.name = real_name

	// DNA ready
	dna.ready_dna(src, TRUE, monkeybasic)
	dna.real_name = real_name
	dna.tts_seed_dna = tts_seed
	sync_organ_dna()

/mob/living/carbon/human/proc/change_dna(datum/dna/new_dna, include_species_change = FALSE, keep_flavor_text = FALSE)
	if(include_species_change)
		set_species(new_dna.species.type, retain_damage = TRUE, transformation = FALSE, keep_missing_bodyparts = TRUE)
	copy_dna_keep_species(new_dna)
	real_name = new_dna.real_name
	check_genes(MUTCHK_FORCED) //Ensures species that get powers by the species proc handle_dna keep them
	if(!keep_flavor_text)
		flavor_text = ""
	dna.UpdateSE()
	dna.UpdateUI()
	sync_organ_dna()
	UpdateAppearance()
	update_hud_set()

/**
 * Writes the enzymes and identity of a crew record into the mob's own DNA. The species instance, the blood type and the
 * other DNA fields stay as they are; the DNA's real name becomes the mob's.
 *
 * Arguments:
 * * record - a record from `GLOB.data_core.locked`
 */
/mob/living/carbon/human/proc/apply_dna_record(datum/data/record/record)
	dna.unique_enzymes = record.fields["b_dna"]
	dna.real_name = real_name
	var/list/new_SE = record.fields["enzymes"]
	var/list/new_UI = record.fields["identity"]
	dna.SE = new_SE.Copy()
	dna.UpdateSE()
	UpdateAppearance(new_UI.Copy())

/**
 * Replaces the mob's DNA with a copy of `new_dna` and keeps the species instance that ran `on_species_gain()` on this mob,
 * so the same instance later runs `on_species_loss()` and no other instance stays registered on the mob.
 * When `new_dna` holds another species type, runs `set_species()` first; for a subtype with the same species name
 * (a diona and a pod diona) it only swaps the species instance and keeps the mob's organs, as `set_species()` treats
 * the two as one species.
 *
 * Arguments:
 * * new_dna - the DNA to copy; the mob never takes its species instance
 */
/mob/living/carbon/human/proc/copy_dna_keep_species(datum/dna/new_dna)
	var/datum/species/new_species_type = new_dna.species.type
	if(dna.species.type != new_species_type)
		if(dna.species.name == new_dna.species.name)
			// set_species() would rebuild every organ, losing organ state such as an alien embryo's stage.
			dna.species.on_species_loss(src)
			dna.species = new new_species_type()
			dna.species.on_species_gain(src)
		else
			set_species(new_species_type, skip_same_check = TRUE, retain_damage = TRUE, keep_missing_bodyparts = TRUE)
	take_dna_copy(new_dna)

/**
 * Replaces the mob's DNA with a copy of `new_dna` that holds the mob's current species instance, whatever species `new_dna` has.
 * The instance that ran `on_species_gain()` on this mob stays to run `on_species_loss()`; the caller runs `handle_dna()` when the genes need it.
 *
 * Arguments:
 * * new_dna - the DNA to copy; the mob never takes its species instance or its lists
 *
 * Returns the mob's new DNA.
 */
/mob/living/carbon/human/proc/take_dna_copy(datum/dna/new_dna)
	var/datum/dna/copy = new_dna.Clone(share_species = TRUE)
	copy.species = dna.species
	dna = copy
	return copy

/**
 * Change a mob's species.
 *
 * Arguments:
 * * new_species - The user's new species.
 * * use_default_color - If `TRUE`, use the species' default color for the new mob.
 * * delay_icon_update - If `TRUE`, UpdateAppearance() won't be called in this proc.
 * * skip_same_check - If `TRUE`, don't bail out early if we would be changing to our current species and run through everything anyway.
 * * retain_damage - If `TRUE`, damage on the mob will be re-applied post-transform. Otherwise, the mob will have its organs healed.
 * * transformation - If `TRUE`, don't apply new species traits to the mob. A false value should be used when creating a new mob instead of transforming into a new species.
 * * keep_missing_bodyparts - If `TRUE`, any bodyparts (legs, head, etc.) and racial internal organs (heart, liver, etc.) that were missing on the mob before species change will be missing post-change as well. Note that racial internal organs of new species (kidan lantern, wryn antennae, etc.) will be always created.
 * * transfer_special_internals - If `TRUE`, all special internal organs (implants, spider eggs, xeno embryos, etc.), will be present on the mob post-change. Does not affect racial internal organs (heart, liver, etc.).
 * * save_appearance - If `TRUE`, all bodyparts appearances (head hair style, body tattoos, tail type, etc.) will be transfered to new species.
 */
/mob/living/carbon/human/proc/set_species(datum/species/new_species, use_default_color = FALSE, delay_icon_update = FALSE, skip_same_check = FALSE, retain_damage = FALSE, transformation = FALSE, keep_missing_bodyparts = FALSE, transfer_special_internals = TRUE, save_appearance = FALSE)
	if(!skip_same_check && dna.species.name == initial(new_species.name))
		return

	var/datum/species/oldspecies = dna.species

	if(oldspecies)
		if(oldspecies.language)
			remove_language(oldspecies.language)

		if(oldspecies.default_language)
			remove_language(oldspecies.default_language)

		if(gender == PLURAL && oldspecies.has_gender)
			change_gender(pick(MALE, FEMALE))

		oldspecies.handle_dna(src, remove = TRUE) // Remove any genes that belong to the old species

		oldspecies.on_species_loss(src)

	dna.species = new new_species()

	tail = (save_appearance && oldspecies) ? oldspecies.tail : dna.species.tail

	wing = (save_appearance && oldspecies) ? oldspecies.wing : dna.species.wing

	var/old_max_health = maxHealth
	maxHealth = dna.species.total_health
	max_stamina = dna.species.total_stamina
	if(max_blood != dna.species.max_blood)
		var/blood_fraction = blood_volume / max_blood
		max_blood = dna.species.max_blood
		blood_regen_remainder = 0
		setBlood(max_blood * blood_fraction)

	if(dna.species.language)
		add_language(dna.species.language)

	if(dna.species.default_language)
		add_language(dna.species.default_language)

	digestion_ratio = dna.species.digestion_ratio

	if(dna.species.base_color && use_default_color)
		//Apply colour.
		skin_colour = dna.species.base_color
	else
		skin_colour = "#000000"

	if(!(dna.species.bodyflags & HAS_SKIN_TONE))
		s_tone = 0

	if(!transformation) //Distinguish between creating a mob and switching species
		dna.species.on_species_gain(src)

	var/list/missing_bodyparts = list()  // should line up here to pop out only what's missing
	if(keep_missing_bodyparts)
		if(!oldspecies)
			stack_trace("Keep missing bodypart argument set to true, [src] has no original species to compare.")

		for(var/limb_zone in dna.species.has_limbs)
			if(!(limb_zone in oldspecies.has_limbs))	// we are good with species specific new bodyparts (tail/wings etc.)
				continue
			if(isnull(bodyparts_by_name[limb_zone]))
				missing_bodyparts += limb_zone

		for(var/organ_slot in dna.species.has_organ)
			if(!(organ_slot in oldspecies.has_organ))	// species specific new internals are also fine
				continue
			if(isnull(internal_organs_slot[organ_slot]))
				missing_bodyparts += organ_slot

	var/list/additional_organs = list()
	if(transfer_special_internals)
		if(!oldspecies)
			stack_trace("Transfer special internals argument set to true, [src] has no original species to compare.")

		var/list/racial_organs = (oldspecies.has_organ|dna.species.has_organ)	// all internal organs, except racial, will be recreated
		for(var/obj/item/organ/internal/existing_organ as anything in internal_organs)
			var/organ_found = FALSE
			for(var/organ_slot in racial_organs)
				var/obj/item/organ/internal/racial_organ = racial_organs[organ_slot]
				organ_found = (existing_organ.slot == initial(racial_organ.slot))
				if(organ_found)
					break
			if(!organ_found)
				additional_organs += existing_organ.type

	var/list/old_bodyparts
	if(save_appearance)
		old_bodyparts = bodyparts_by_name.Copy()

	if(retain_damage)
		/// Create a list of body parts which are damaged by burn or brute and save them to apply after new organs are generated. First we just handle external organs.
		var/bodypart_damages = list()
		// /Loop through all external organs and save the damage states for brute and burn
		for(var/obj/item/organ/external/bodypart as anything in bodyparts)
			var/list/stats = list()
			stats["zone"] = bodypart.limb_zone
			stats["brute"] = bodypart.brute_dam
			stats["burn"] = bodypart.burn_dam
			stats["status"] = bodypart.status
			bodypart_damages += list(stats)

		//Now we do the same for internal organs via the same proceedure.
		var/internal_damages = list()
		for(var/obj/item/organ/internal/organ as anything in internal_organs)
			var/list/stats = list()
			stats["slot"] = organ.slot
			stats["damage"] = organ.damage
			stats["status"] = organ.status
			internal_damages += list(stats)

		//Create the new organs for the species change
		dna.species.create_organs(src, missing_bodyparts, additional_organs)

		//Apply relevant damages and variables to the new organs.
		var/should_update_health = FALSE
		for(var/obj/item/organ/external/bodypart as anything in bodyparts)
			for(var/stats in bodypart_damages)
				if(bodypart.limb_zone == stats["zone"])
					var/brute_dmg = stats["brute"]
					var/burn_dmg = stats["burn"]
					if(brute_dmg || burn_dmg)
						var/brute_was = bodypart.brute_dam
						var/burn_was = bodypart.burn_dam
						bodypart.external_receive_damage(brute_dmg, burn_dmg, forced = TRUE, updating_health = FALSE, silent = TRUE)
						if(bodypart.brute_dam != brute_was || bodypart.burn_dam != burn_was)
							should_update_health = TRUE
					var/status = stats["status"]
					if(status & ORGAN_INT_BLEED)
						bodypart.internal_bleeding(silent = TRUE)
					if(status & ORGAN_BROKEN)
						bodypart.fracture(silent = TRUE)
					if(status & ORGAN_SPLINTED)
						bodypart.apply_splint()
					if(status & ORGAN_DEAD)
						bodypart.necrotize(silent = TRUE)
					if(status & ORGAN_MUTATED)
						bodypart.mutate(silent = TRUE)
					break

		if(should_update_health)
			updatehealth("set_species damage retain")

		for(var/obj/item/organ/internal/organ as anything in internal_organs)
			for(var/stats in internal_damages)
				if(organ.slot == stats["slot"])
					var/damage = stats["damage"]
					if(damage)
						organ.internal_receive_damage(damage, silent = TRUE)
					if(stats["status"] & ORGAN_DEAD)
						organ.necrotize(silent = TRUE)
					break

	else
		dna.species.create_organs(src, missing_bodyparts, additional_organs)

	if(old_max_health != maxHealth)
		updatehealth()

	/// Handle hair/head accessories for created mobs.
	var/obj/item/organ/external/head/H = get_organ(BODY_ZONE_HEAD)
	if(H && save_appearance && old_bodyparts)
		var/obj/item/organ/external/head/old_head = old_bodyparts[BODY_ZONE_HEAD]
		if(istype(old_head))
			if(old_head.h_style)
				H.h_style = old_head.h_style
			if(old_head.f_style)
				H.f_style = old_head.f_style
			if(old_head.ha_style)
				H.ha_style = old_head.ha_style
			if(old_head.hair_colour)
				H.hair_colour = old_head.hair_colour
			if(old_head.facial_colour)
				H.facial_colour = old_head.facial_colour
			if(old_head.headacc_colour)
				H.headacc_colour = old_head.headacc_colour

	else if(H)
		if(dna.species.default_hair)
			H.h_style = dna.species.default_hair
		else
			H.h_style = "Bald"
		if(dna.species.default_fhair)
			H.f_style = dna.species.default_fhair
		else
			H.f_style = "Shaved"
		if(dna.species.default_headacc)
			H.ha_style = dna.species.default_headacc
		else
			H.ha_style = "None"

		if(dna.species.default_hair_colour)
			//Apply colour.
			H.hair_colour = dna.species.default_hair_colour
		else
			H.hair_colour = "#000000"
		if(dna.species.default_fhair_colour)
			H.facial_colour = dna.species.default_fhair_colour
		else
			H.facial_colour = "#000000"
		if(dna.species.default_headacc_colour)
			H.headacc_colour = dna.species.default_headacc_colour
		else
			H.headacc_colour = "#000000"

		m_styles = DEFAULT_MARKING_STYLES //Wipes out markings, setting them all to "None".
		m_colours = DEFAULT_MARKING_COLOURS //Defaults colour to #00000 for all markings.
		if(dna.species.bodyflags & HAS_BODY_ACCESSORY)
			body_accessory = GLOB.body_accessory_by_name[dna.species.default_bodyacc]
		else
			body_accessory = null

	dna.real_name = real_name

	dna.species.handle_dna(src) //Give them whatever special dna business they got.

	update_sight()
	update_client_colour(0)

	if(!delay_icon_update)
		UpdateAppearance()

	var/species_check = !!dna.species

	var/signal_result = SEND_SIGNAL(src, COMSIG_HUMAN_SPECIES_CHANGED, oldspecies)

	if(!HAS_TRAIT(src, TRAIT_NO_HUNGER) && !HAS_TRAIT(src, TRAIT_NO_NUTRITION_EFFECTS) \
		&& !(signal_result & COMPONENT_HAS_ELEMENT))
		AddElement(/datum/element/nutrition_effects)

	return species_check

/mob/living/carbon/human/get_default_language()
	if(HAS_TRAIT(src, TRAIT_I_WANT_BRAINS)) // you're not allowed to speak common
		return GLOB.all_languages[LANGUAGE_ZOMBIE]

	if(default_language)
		return default_language

	if(!dna.species)
		return null
	return dna.species.default_language ? GLOB.all_languages[dna.species.default_language] : null

GAME_VERB_PROC_DESC(/mob/living/carbon/human, bloody_doodle, "Рисовать кровью", "Используйте кровь на ваших руках, чтобы рисовать ею на полу и на стенах.", VERB_CATEGORY_IC)

	if(usr != src)
		return 0 //something is terribly wrong
	if(incapacitated)
		balloon_alert(src, "невозможно в данный момент!")
		return
	if(!bloody_hands)
		UNASSIGN_GAME_VERB(src, /mob/living/carbon/human, bloody_doodle)

	if(gloves)
		balloon_alert(src, "перчатки мешают!")
		return

	var/turf/simulated/T = loc
	if(!istype(T)) //to prevent doodling out of mechs and lockers
		balloon_alert(src, "достать до пола невозможно!")
		return

	var/turf/origin = T
	var/direction = tgui_input_list(src, "Выберите тайл для рисования", "Рисование кровью", list("Под вами", "Север", "Юг", "Восток", "Запад"))
	if(direction != "Под вами")
		T = get_step(T,text2dir_rus(direction))
	if(!istype(T))
		balloon_alert(src, "не подходит для рисования!")
		return

	var/num_doodles = 0
	for(var/obj/effect/decal/cleanable/blood/writing/W in T)
		num_doodles++

	if(num_doodles > 4)
		balloon_alert(src, "негде рисовать!")
		return

	/// tweeter style
	var/max_length = bloody_hands * 30

	var/message = tgui_input_text(src, "Напишите сообщение. Максимальная длина — [max_length] символ[DECL_0_A_OV(max_length)].", "Письмо кровью", max_length = max_length)
	if(origin != loc)
		balloon_alert(src, "не двигайтесь во время письма!")
		return
	if(message)
		var/used_blood_amount = round(length(message) / 30, 1)
		bloody_hands = max(0, bloody_hands - used_blood_amount) //use up some blood

		if(length(message) > max_length)
			message += "-"
			balloon_alert(src, "кровь закончилась!")
		else
			to_chat(src, span_notice("Вы размызываете кровь по [T.declent_ru(ACCUSATIVE)], получая надпись: <i><b>\"[message]\"</i></b>."))

		var/obj/effect/decal/cleanable/blood/writing/W = new(T)
		W.message = message
		W.add_fingerprint(src)

/mob/living/carbon/human/proc/get_eyecon()
	var/obj/item/organ/internal/eyes/eyes = get_int_organ(/obj/item/organ/internal/eyes)
	var/obj/item/organ/internal/cyberimp/eyes/eye_implant = get_int_organ(/obj/item/organ/internal/cyberimp/eyes)
	if(istype(dna.species) && dna.species.eyes)
		var/icon/eyes_icon
		if(eye_implant) //Eye implants override native DNA eye colo(u)r
			eyes_icon = eye_implant.generate_icon()
		else if(eyes)
			eyes_icon = eyes.generate_icon()
		else //Error 404: Eyes not found!
			eyes_icon = new(dna.species.eyes_icon, dna.species.eyes)
			eyes_icon.Blend("#800000", ICON_ADD)

		return eyes_icon

/// Referenced cult constructs for shining in the dark. Needs to be above lighting effects such as shading.
/mob/living/carbon/human/proc/get_eye_shine()
	var/obj/item/organ/external/head/head_organ = get_organ(BODY_ZONE_HEAD)
	if(!istype(head_organ))
		return
	var/datum/sprite_accessory/hair/hair_style = SSaccessories.hairstyles_list[head_organ.h_style]
	var/mutable_appearance/MA
	if(hair_style)
		var/icon/hair = new /icon("icon" = hair_style.icon, "icon_state" = "[hair_style.icon_state]_s")
		MA = mutable_appearance(get_icon_difference(get_eyecon(), hair), layer = ABOVE_LIGHTING_LAYER, offset_spokesman = src, plane = ABOVE_LIGHTING_PLANE)
	else
		MA = mutable_appearance(get_eyecon(), layer = ABOVE_LIGHTING_LAYER, offset_spokesman = src, plane = ABOVE_LIGHTING_PLANE)
	return MA //Cut the hair's pixels from the eyes icon so eyes covered by bangs stay hidden even while on a higher layer.

/*
Used to check if eyes should shine in the dark. Returns the image of the eyes on the layer where they will appear to shine.
Eyes need to have significantly high darksight to shine unless the mob has the XRAY vision mutation. Eyes will not shine if they are covered in any way.
*/
/mob/living/carbon/human/proc/eyes_shine()
	// Has xray shining
	if(HAS_TRAIT(src, TRAIT_XRAY) || HAS_TRAIT(src, TRAIT_HULK))
		return TRUE

	// Eyes covered by something
	if(!get_location_accessible(src, BODY_ZONE_PRECISE_EYES))
		return FALSE

	// Natural eyeshine
	var/obj/item/organ/internal/eyes/eyes = get_int_organ(/obj/item/organ/internal/eyes)
	if(istype(eyes) && eyes.shine())
		return TRUE

	// Implants shine
	var/obj/item/organ/internal/cyberimp/eyes/eye_implant = get_int_organ(/obj/item/organ/internal/cyberimp/eyes)
	if(istype(eye_implant))
		return TRUE

	return FALSE

/mob/living/carbon/human/assess_threat(mob/living/simple_animal/bot/secbot/judgebot, lasercolor)
	if(judgebot.emagged == 2)
		return 10 //Everyone is a criminal!

	var/threatcount = 0

	//Lasertag bullshit
	if(lasercolor)
		if(lasercolor == "b")//Lasertag turrets target the opposing team, how great is that? -Sieve
			if(istype(wear_suit, /obj/item/clothing/suit/redtag))
				threatcount += 4
			if((istype(r_hand,/obj/item/gun/energy/laser/tag/red)) || (istype(l_hand,/obj/item/gun/energy/laser/tag/red)))
				threatcount += 4
			if(istype(belt, /obj/item/gun/energy/laser/tag/red))
				threatcount += 2

		if(lasercolor == "r")
			if(istype(wear_suit, /obj/item/clothing/suit/bluetag))
				threatcount += 4
			if((istype(r_hand,/obj/item/gun/energy/laser/tag/blue)) || (istype(l_hand,/obj/item/gun/energy/laser/tag/blue)))
				threatcount += 4
			if(istype(belt, /obj/item/gun/energy/laser/tag/blue))
				threatcount += 2

		return threatcount

	//Check for ID
	if(judgebot.idcheck && !length(get_all_id_cards()))
		threatcount += 4

	//Check for weapons
	if(judgebot.weaponscheck && !(ACCESS_WEAPONS in get_access()))
		if(judgebot.check_for_weapons(l_hand))
			threatcount += 4
		if(judgebot.check_for_weapons(r_hand))
			threatcount += 4
		if(judgebot.check_for_weapons(belt))
			threatcount += 4
		if(judgebot.check_for_weapons(s_store))
			threatcount += 4

	//Check for arrest warrant
	if(judgebot.check_records)
		var/perpname = get_visible_name(add_id_name = FALSE)
		var/datum/data/record/R = find_record("name", perpname, GLOB.data_core.security)
		if(R && R.fields["criminal"])
			switch(R.fields["criminal"])
				if(SEC_RECORD_STATUS_EXECUTE)
					threatcount += 7
				if(SEC_RECORD_STATUS_ARREST)
					threatcount += 5
				if(SEC_RECORD_STATUS_INCARCERATED)
					threatcount += 2
				if(SEC_RECORD_STATUS_PAROLLED)
					threatcount += 2

	//Check for dresscode violations
	if(istype(head, /obj/item/clothing/head/wizard) || istype(head, /obj/item/clothing/head/helmet/space/hardsuit/wizard))
		threatcount += 2

	//Mindshield implants imply slight trustworthiness
	if(ismindshielded(src))
		threatcount -= 1

	//Agent cards lower threatlevel.
	if(locate(/obj/item/card/id/syndicate) in get_all_id_cards())
		threatcount -= 5

	return threatcount

// Overrides the point value that the mob is worth
/mob/living/carbon/human/singularity_act()
	. = 20
	switch(mind?.assigned_role)
		if(JOB_TITLE_ENGINEER, JOB_TITLE_CHIEF_ENGINEER)
			. = 100
		if(JOB_TITLE_ENGINEER_TRAINEE) // The stupider, the tastier
			. = 300
		if(JOB_TITLE_CLOWN)
			. = rand(-1000, 1000)
	..() // Called afterwards because getting the mind after getting gibbed is sketchy

/mob/living/carbon/human/singularity_pull(atom/singularity, current_size)
	..()
	if(current_size < STAGE_THREE)
		return
	var/list/handlist = list(l_hand, r_hand)
	for(var/obj/item/hand_item in handlist)
		if(!prob(current_size * 5) || hand_item.w_class < ((11 - current_size) / 2) || !drop_item_ground(hand_item))
			continue
		step_towards(hand_item, src)
		to_chat(src, span_warning("[singularity.declent_ru(NOMINATIVE)] вырывает [hand_item.declent_ru(ACCUSATIVE)] из вашей хватки!"))

/mob/living/carbon/human/narsie_act(obj/god/narsie)
	if(iswizard(src) && iscultist(src)) //Wizard cultists are immune to narsie because it would prematurely end the wiz round that's about to end by the automated shuttle call anyway
		return
	if(narsie)
		narsie.soul_devoured++
	return ..()

/mob/living/carbon/human/ratvar_act(weak, obj/god/ratvar)
	if(ratvar)
		ratvar.soul_devoured++
	return ..()

/mob/living/carbon/human/proc/do_cpr(mob/living/carbon/human/target_human)
	GET_SKILL_LEVEL(src, /datum/skill/medical/heal, heal_skill_level)
	if(heal_skill_level < SKILL_LEVEL_BASIC)
		return // skill issue
	if(target_human == src)
		balloon_alert(src, "слр на себе невозможна!")
		return
	if(target_human.stat == DEAD || HAS_TRAIT(target_human, TRAIT_FAKEDEATH))
		balloon_alert(src, "цель мертва!")
		return
	if(!check_has_mouth())
		balloon_alert(src, "у вас нет рта!")
		return
	if(!target_human.check_has_mouth())
		balloon_alert(src, "у цели нет рта!")
		return
	if((head && (head.flags_cover & HEADCOVERSMOUTH)) || (wear_mask && (wear_mask.flags_cover & MASKCOVERSMOUTH) && !wear_mask.up))
		balloon_alert(src, "ваш рот заблокирован!")
		return
	if((target_human.head && (target_human.head.flags_cover & HEADCOVERSMOUTH)) || (target_human.wear_mask && (target_human.wear_mask.flags_cover & MASKCOVERSMOUTH) && !target_human.wear_mask.up))
		balloon_alert(src, "рот цели заблокирован!")
		return
	if(target_human.receiving_cpr) // To prevent spam stacking
		balloon_alert(src, "на цели уже применяют слр!")
		return
	visible_message(
		span_danger("[src] пыта[PLUR_ET_YUT(src)]ся провести СЛР на [target_human.declent_ru(PREPOSITIONAL)]."),
		ignored_mobs = src
	)
	target_human.balloon_alert(src, "проведение слр...")
	target_human.receiving_cpr = TRUE
	var/cpr_power = max(0, heal_skill_level - SKILL_LEVEL_ADVANCED)
	var/cpr_logged = FALSE
	while(!QDELETED(target_human) && !QDELETED(src) && target_human.health <= HEALTH_THRESHOLD_CRIT)
		if(target_human.stat == DEAD || HAS_TRAIT(target_human, TRAIT_FAKEDEATH))
			break
		if(!do_after(src, 4 SECONDS, target_human, NONE))
			balloon_alert(src, "не двигайтесь во время слр!")
			break
		if(QDELETED(target_human) || QDELETED(src) || target_human.health > HEALTH_THRESHOLD_CRIT)
			break
		if(target_human.stat == DEAD || HAS_TRAIT(target_human, TRAIT_FAKEDEATH))
			break
		var/health_before = target_human.health
		target_human.heal_damage_type(15 + cpr_power * 5, OXY)
		target_human.SetLoseBreath(0)
		var/paralysis_reduction = (2 + cpr_power) SECONDS
		target_human.AdjustParalysis(-paralysis_reduction)
		visible_message(
			span_danger("[src] успешно провод[PLUR_IT_YAT(src)] СЛР на [target_human.declent_ru(PREPOSITIONAL)]."),
			ignored_mobs = src
		)
		target_human.balloon_alert(src, "слр проведена")
		to_chat(target_human, span_notice("Вы чувствуете поток свежего воздуха, идущего в ваши лёгкие."))
		if(!cpr_logged)
			add_attack_logs(src, target_human, "CPRed", ATKLOG_ALL)
			cpr_logged = TRUE
		target_human.try_cpr_status_cure(heal_skill_level)
		if(target_human.health <= health_before)
			break
	if(!QDELETED(target_human))
		target_human.receiving_cpr = FALSE
	return TRUE

/// remove random status effect
/mob/living/carbon/human/proc/try_cpr_status_cure(heal_skill_level)
	var/list/removable_effects = list()
	for(var/datum/status_effect/effect as anything in status_effects)
		if(istype(effect, /datum/status_effect/transient) || istype(effect, /datum/status_effect/incapacitating))
			removable_effects += effect
	if(!length(removable_effects))
		return FALSE
	var/cure_chance = max(1, heal_skill_level - SKILL_LEVEL_ADVANCED + 1)
	if(!prob(cure_chance))
		return FALSE
	var/datum/status_effect/effect_to_remove = pick(removable_effects)
	remove_status_effect(effect_to_remove.type)
	visible_message(
		span_notice("[GEND_HE_SHE_CAP(src)] приход[PLUR_IT_YAT(src)] в себя после СЛР."),
		span_notice("Вы приходите в себя после СЛР.")
	)
	return TRUE

/mob/living/carbon/human/has_mutated_organs()
	for(var/obj/item/organ/external/E as anything in bodyparts)
		if(E.status & ORGAN_MUTATED)
			return TRUE
	return FALSE

/mob/living/carbon/human/InCritical()
	return (health <= HEALTH_THRESHOLD_CRIT && stat == UNCONSCIOUS)

/mob/living/carbon/human/IsAdvancedToolUser()
	if(dna.species.has_fine_manipulation || ischangeling(src) || BorerControlling())
		return TRUE
	return FALSE

/mob/living/carbon/human/get_permeability_protection()
	var/list/prot = list("hands"=0, "chest"=0, "groin"=0, "legs"=0, "feet"=0, "arms"=0, "head"=0)
	for(var/obj/item/I in get_equipped_items())
		if(I.body_parts_covered & HANDS)
			prot["hands"] = max(1 - I.permeability_coefficient, prot["hands"])
		if(I.body_parts_covered & UPPER_TORSO)
			prot["chest"] = max(1 - I.permeability_coefficient, prot["chest"])
		if(I.body_parts_covered & LOWER_TORSO)
			prot["groin"] = max(1 - I.permeability_coefficient, prot["groin"])
		if(I.body_parts_covered & LEGS)
			prot["legs"] = max(1 - I.permeability_coefficient, prot["legs"])
		if(I.body_parts_covered & FEET)
			prot["feet"] = max(1 - I.permeability_coefficient, prot["feet"])
		if(I.body_parts_covered & ARMS)
			prot["arms"] = max(1 - I.permeability_coefficient, prot["arms"])
		if(I.body_parts_covered & HEAD)
			prot["head"] = max(1 - I.permeability_coefficient, prot["head"])
	var/protection = (prot["head"] + prot["arms"] + prot["feet"] + prot["legs"] + prot["groin"] + prot["chest"] + prot["hands"])/7
	return protection

/mob/living/carbon/human/proc/get_full_print()
	if(!dna || !dna.uni_identity)
		return
	return md5(dna.uni_identity)

/mob/living/carbon/human/can_see_reagents()
	return hasHUD(src, EXAMINE_HUD_SCIENCE)

/mob/living/carbon/human/can_see_food()
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		if(organ.can_see_food)
			return TRUE

/mob/living/carbon/human/selfFeed(obj/item/reagent_containers/food/toEat, fullness)
	if(!istype(toEat, /obj/item/reagent_containers/food/pill/patch) && !check_has_mouth())
		balloon_alert(src, "у вас нет рта!") //but I must scream
		return FALSE
	return ..()

/mob/living/carbon/human/forceFed(obj/item/reagent_containers/food/toEat, mob/user, fullness)
	if(!istype(toEat, /obj/item/reagent_containers/food/pill/patch) && !check_has_mouth())
		if(!((istype(toEat, /obj/item/reagent_containers/cup/glass) && (ismachineperson(src)))))
			balloon_alert(user, "у цели нет рта!")
			return FALSE
	return ..()

/mob/living/carbon/human/selfDrink(obj/item/reagent_containers/cup/glass/toDrink)
	if(!check_has_mouth())
		if(!ismachineperson(src))
			balloon_alert(src, "у вас нет рта!")
			return FALSE
		else
			to_chat(src, span_notice("Вы заливете часть содержимого [toDrink.declent_ru(GENITIVE)] в свой отсек для жидкостей."))
	else
		to_chat(src, span_notice("Вы делаете глоток из [toDrink.declent_ru(GENITIVE)]."))
	return TRUE

/mob/living/carbon/human/can_track(mob/living/user)
	if(wear_id)
		var/obj/item/card/id/id = wear_id
		if(istype(id) && id.is_untrackable())
			return FALSE
	if(wear_pda)
		var/obj/item/pda/pda = wear_pda
		if(istype(pda))
			var/obj/item/card/id/id = pda.id
			if(istype(id) && id.is_untrackable())
				return FALSE
	if(istype(head, /obj/item/clothing/head))
		var/obj/item/clothing/head/hat = head
		if(hat.blockTracking)
			return FALSE

	return ..()

/mob/living/carbon/human/proc/get_age_pitch(tolerance = 5)
	return dna?.species.get_emote_pitch(src, tolerance) || 1.0 + 0.5 * (30 - age) / 80 + (0.01 * rand(-tolerance, tolerance))

/mob/living/carbon/human/get_access_locations()
	. = ..()
	. |= list(wear_id, wear_pda, w_uniform)

/mob/living/carbon/human/is_mechanical()
	return ..() || (dna.species.bodyflags & ALL_RPARTS) != 0

/mob/living/carbon/human/can_use_guns(obj/item/gun/check_gun)
	if(get_occupied_storage())
		to_chat(src, span_warning("Слишком тесно для стрельбы."))
		return FALSE
	. = ..()

	if(check_gun.trigger_guard == TRIGGER_GUARD_NORMAL && HAS_TRAIT(src, TRAIT_NO_GUNS))
		balloon_alert(src, "слишком толстые пальцы!")
		return FALSE

	if(mind?.martial_art && mind.martial_art.no_guns) //great dishonor to famiry
		to_chat(src, "[mind.martial_art.no_guns_message]")
		return FALSE

	// ninjas will not use default ranged weapons
	var/datum/antagonist/ninja/ninja = mind?.has_antag_datum(/datum/antagonist/ninja)
	if(ninja && !ninja.allow_guns && !check_gun.ninja_weapon)
		to_chat(src, "[ninja.no_guns_message]")
		return FALSE

/mob/living/carbon/human/proc/change_icobase(new_icobase, new_deform, owner_sensitive)
	for(var/obj/item/organ/external/O as anything in bodyparts)
		O.change_organ_icobase(new_icobase, new_deform, owner_sensitive) //Change the icobase/deform of all our organs. If owner_sensitive is set, that means the proc won't mess with frankenstein limbs.

/// The key a worn item's data is saved under in a human's serialized `equip` list: text, so json_encode() keeps it.
#define SERIALIZED_SLOT_KEY(slot) "[slot]"

/mob/living/carbon/human/serialize()
	var/list/data = ..()
	var/list/limbs_list = list()
	var/list/organs_list = list()
	var/list/equip_list = list()
	data["limbs"] = limbs_list
	data["iorgans"] = organs_list
	data["equip"] = equip_list

	data["dna"] = dna.serialize()
	data["age"] = age

	// No being naked
	data["ushirt"] = undershirt
	data["socks"] = socks
	data["uwear"] = underwear

	// Limbs
	for(var/index in bodyparts_by_name)
		var/obj/item/organ/external/bodypart = bodyparts_by_name[index]
		if(!bodypart)
			limbs_list[index] = "missing"
			continue

		limbs_list[index] = bodypart.serialize()

	// Internal organs/augments
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		organs_list[organ.name] = organ.serialize()

	// Equipment
	for(var/bit in 0 to SLOT_HUD_AMOUNT - 1)
		var/slot = 1 << bit
		var/obj/item/thing = get_item_by_slot(slot)
		// Placeholders (a wielded item's offhand, two-ear headwear's off ear) are made again by the item they stand for
		if(!thing || (thing.item_flags & ABSTRACT) || istype(thing, /obj/item/clothing/ears/offear))
			continue
		equip_list[SERIALIZED_SLOT_KEY(slot)] = thing.serialize()

	return data

/mob/living/carbon/human/deserialize(list/data)
	var/list/limbs_list = data["limbs"]
	var/list/organs_list = data["iorgans"]
	var/list/equip_list = data["equip"]
	var/turf/T = get_turf(src)
	if(!islist(data["limbs"]))
		CRASH("Expected a limbs list, but found none")

	if(islist(data["dna"]))
		// The old species clears its genes from the blocks this body has now, before the saved blocks replace them
		set_species(serialized_dna_species(data["dna"]), skip_same_check = TRUE)
		var/datum/species/own_species = dna.species
		dna.deserialize(data["dna"])
		dna.species = own_species
		real_name = dna.real_name
		name = real_name
		// The saved blocks replaced the ones set_species() gave the new species' genes to
		own_species.handle_dna(src)
	age = data["age"]
	undershirt = data["ushirt"]
	underwear = data["uwear"]
	socks = data["socks"]
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		qdel(organ)

	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		qdel(bodypart)

	for(var/limb in limbs_list)
		// Missing means skip this part - it's missing
		if(limbs_list[limb] == "missing")
			continue
		// "New" code handles insertion and DNA sync'ing
		var/obj/item/organ/external/bodypart = list_to_object(limbs_list[limb], src)
		bodypart.sync_colour_to_dna()

	for(var/organ in organs_list)
		// As above, "New" code handles insertion, DNA sync
		list_to_object(organs_list[organ], src)

	UpdateAppearance()

	// The jumpsuit goes on first and the outer suit second: pockets, belt, ID and suit storage need them
	var/list/slot_order = list(ITEM_SLOT_CLOTH_INNER, ITEM_SLOT_CLOTH_OUTER)
	for(var/bit in 0 to SLOT_HUD_AMOUNT - 1)
		slot_order |= 1 << bit
	// The JSON comes from an admin: only keys that name a slot and entries that hold an item are used
	if(islist(equip_list))
		for(var/slot in slot_order)
			var/list/item_data = equip_list[SERIALIZED_SLOT_KEY(slot)]
			if(!islist(item_data))
				continue
			var/obj/item/item_path = text2path("[item_data["type"]]")
			if(!ispath(item_path, /obj/item) || (initial(item_path.item_flags) & ABSTRACT) || ispath(item_path, /obj/item/clothing/ears/offear))
				continue
			var/obj/item/item = list_to_object(item_data, T)
			equip_to_slot_if_possible(item, slot, qdel_on_fail = isnull(T), bypass_equip_delay_self = TRUE, bypass_obscured = TRUE, bypass_incapacitated = TRUE, disable_warning = TRUE, initial = TRUE)
	// After the equipment, as when a dressed body takes new DNA: a gene that drops items (monkey) must see the saved ones.
	// Forced, because the save already holds the gene state, which must not depend on activation chances or the body's resistances.
	check_genes(MUTCHK_FORCED)
	update_icons()

	..()

#undef SERIALIZED_SLOT_KEY

/mob/living/carbon/human/adjust_nutrition(change, forced)
	if(!forced && HAS_TRAIT(src, TRAIT_NO_HUNGER) && !isvampire(src))
		return FALSE
	. = ..()
	try_update_nutrition_level()

/mob/living/carbon/human/set_nutrition(change, forced)
	if(!forced && HAS_TRAIT(src, TRAIT_NO_HUNGER) && !isvampire(src))
		return FALSE
	. = ..()
	try_update_nutrition_level()

/mob/living/carbon/human/proc/try_update_nutrition_level()
	update_nutrition_hud()

	// If nutrition still in current level thresholds we do nothing
	if(current_nutrition_level && \
		nutrition > current_nutrition_level.level_decrease_threshold && \
		nutrition <= current_nutrition_level.level_increase_threshold)
		return

	for(var/nutrition_lvl in GLOB.nutrition_levels)
		var/datum/nutrition_level/nutrition_level = GLOB.nutrition_levels[nutrition_lvl]
		if(nutrition > nutrition_level.level_decrease_threshold && \
			nutrition <= nutrition_level.level_increase_threshold)
			current_nutrition_level = nutrition_level
			break

	// If our species shouldn't get bonuses/penalties from nutrition levels, besides default hunger slowdown, we dont interact with component further
	if(HAS_TRAIT(src, TRAIT_NO_NUTRITION_EFFECTS))
		update_nutrition_slowdown()
		return

	SEND_SIGNAL(src, COMSIG_HUMAN_NUTRITION_UPDATE)

/// Updates nutrition slowdown both for component users and species with TRAIT_NO_NUTRITION_EFFECTS
/mob/living/carbon/human/proc/update_nutrition_slowdown()
	if(!HAS_TRAIT(src, TRAIT_NO_NUTRITION_EFFECTS))
		SEND_SIGNAL(src, COMSIG_HUMAN_NUTRITION_UPDATE_SLOWDOWN)
		return

	if(nutrition <= 150)
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/hunger, multiplicative_slowdown = 3)
		return

	remove_movespeed_modifier(/datum/movespeed_modifier/hunger)

/mob/living/carbon/human/proc/special_post_clone_handling(transplantated = FALSE)
	special_check_for_transplantation()
	if(!mind)
		return
	if(mind.assigned_role == "Cluwne") //HUNKE your suffering never stops
		makeCluwne()
	if(LAZYIN(mind.curses, "high_rp")) // Probably need to make a new proc to handle curses in case if there will be new ones
		curse_high_rp()

/mob/living/carbon/human/proc/special_check_for_transplantation()
	var/obj/item/organ/internal/brain/brains = get_int_organ(/obj/item/organ/internal/brain)
	if(!brains || !istype(brains))
		return
	var/obj/item/organ/external/chest/self_chest = get_organ(BODY_ZONE_CHEST)
	if(!self_chest || !istype(self_chest))
		return
	var/body = brains.original_body?.resolve()
	if(body == self_chest)
		return
	if(body)
		//this is not original body for brain, apply brain transplantation disease
		var/datum/disease/brain_transplant_syndrome/disease = new
		disease.Contract(src)
	//now this body are original for brain
	brains.original_body = WEAKREF(self_chest)

/mob/living/carbon/human/is_literate()
	return check_brain_for_complex_interactions()

/mob/living/carbon/human/fakefire()
	ADD_TRAIT(src, TRAIT_FAKE_FIRE, FAKEFIRE_TRAIT)
	update_fire()

/mob/living/carbon/human/fakefireextinguish()
	REMOVE_TRAIT(src, TRAIT_FAKE_FIRE, FAKEFIRE_TRAIT)
	update_fire()

/mob/living/carbon/human/proc/cleanSE()	//remove all disabilities/powers
	for(var/block = 1; block <= DNA_SE_LENGTH; block++)
		force_gene_block(block, FALSE)

/mob/living/carbon/human/get_spooked()
	to_chat(src, span_whisper("[pick(GLOB.boo_phrases)]"))
	return TRUE

/mob/living/carbon/human/extinguish_light(force = FALSE)
	// Parent function handles stuff the human may be holding
	..()

	var/obj/item/organ/internal/lantern/O = get_int_organ(/obj/item/organ/internal/lantern)
	if(O?.glowing)
		O.toggle_biolum(TRUE)
		visible_message(
			span_danger("[src] растворя[PLUR_ET_YUT(src)]ся во тьме."),
			span_danger("Вы растворяетесь во тьме.")
		)

/mob/living/carbon/human/proc/get_perceived_trauma(shock_reduction)
	return min(health, maxHealth) + shock_reduction

/**
 * Helper to get the mobs runechat colour span
 *
 * Basically just a quick redirect to the DNA handler that gets the species-specific colour handler
 */
/mob/living/carbon/human/get_runechat_color()
	return dna.species.get_species_runechat_color(src)

/mob/living/carbon/human/limb_attack_self()
	var/obj/item/organ/external/arm = hand ? get_organ(BODY_ZONE_L_ARM) : get_organ(BODY_ZONE_R_ARM)
	if(arm)
		arm.attack_self(src)
	return ..()

GAME_VERB_DESC(/mob/living/carbon/human, pose, "Задать позу", "Устанавливает короткое описание отображаемое при омотре вас.", VERB_CATEGORY_IC)
	pose = tgui_input_text(usr, "Это [declent_ru(NOMINATIVE)]. [capitalize(GEND_HE_SHE(src))]...", "Выбор позы", pose)

GAME_VERB_DESC(/mob/living/carbon/human, set_flavor, "Описание внешности", "Устанавливает подробное описание внешности вашего персонажа.", VERB_CATEGORY_IC)
	update_flavor_text()

/mob/living/carbon/human/harvest(mob/living/user)
	if(QDELETED(src))
		return

	if(is_monkeybasic(src))
		while(meatleft > 0)
			new dna.species.meat_type(loc)
			meatleft--
		visible_message(span_notice("[user] разделыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."))
		gib()

/mob/living/carbon/human/proc/add_fracture_ignore_trait(source)
	ADD_TRAIT(src, TRAIT_IGNORE_FRACTURE, UNIQUE_TRAIT_SOURCE(source))
	update_fractures_effects()

/mob/living/carbon/human/proc/remove_fracture_ignore_trait(source)
	REMOVE_TRAIT(src, TRAIT_IGNORE_FRACTURE, UNIQUE_TRAIT_SOURCE(source))
	update_fractures_effects()

/mob/living/carbon/human/proc/update_fractures_effects()
	update_fractures_slowdown()
	update_fractures_workspeed()
	update_fractures_fall()

/mob/living/carbon/human/proc/update_fractures_slowdown()
	var/static/list/possible_limbs = list(
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
		BODY_ZONE_PRECISE_L_FOOT,
		BODY_ZONE_PRECISE_R_FOOT,
	)

	var/modifier = 0

	if(!HAS_TRAIT(src, TRAIT_IGNORE_FRACTURE))
		for(var/zone in possible_limbs)
			var/obj/item/organ/external/bodypart = bodyparts_by_name[zone]
			if(isnull(bodypart) || !bodypart.has_fracture() || bodypart.is_splinted())
				continue
			modifier += bodypart.fracture.slowdown_mod

	if(modifier)
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/fractures, multiplicative_slowdown = modifier)
	else
		remove_movespeed_modifier(/datum/movespeed_modifier/fractures)

/// Refresh the fracture action-speed penalty after a successful change of active hand.
/mob/living/carbon/human/swap_hand()
	. = ..()
	if(.)
		update_fractures_workspeed()

/// Sum unsplinted arm and hand fractures on the side selected by hand_selection.
/mob/living/carbon/human/proc/get_fractures_workspeed_for_hand(hand_selection)
	if(HAS_TRAIT(src, TRAIT_IGNORE_FRACTURE))
		return 0

	var/static/list/left_arm_zones = list(
		BODY_ZONE_L_ARM,
		BODY_ZONE_PRECISE_L_HAND,
	)
	var/static/list/right_arm_zones = list(
		BODY_ZONE_R_ARM,
		BODY_ZONE_PRECISE_R_HAND,
	)
	var/list/arm_zones = (hand_selection == ACTIVE_HAND_LEFT) ? left_arm_zones : right_arm_zones
	var/modifier = 0
	for(var/zone in arm_zones)
		var/obj/item/organ/external/bodypart = bodyparts_by_name[zone]
		if(isnull(bodypart) || !bodypart.has_fracture() || bodypart.is_splinted())
			continue
		modifier += bodypart.fracture.workspeed_mod
	return modifier

/mob/living/carbon/human/proc/update_fractures_workspeed()
	var/modifier = get_fractures_workspeed_for_hand(hand)
	if(modifier)
		add_or_update_variable_actionspeed_modifier(/datum/actionspeed_modifier/fractures, multiplicative_slowdown = modifier)
	else
		remove_actionspeed_modifier(/datum/actionspeed_modifier/fractures)

/// Replace the selected hand's fracture penalty when used_item is held in the other hand.
/mob/living/carbon/human/get_item_actionspeed_adjustment(obj/item/used_item)
	if(!used_item || used_item.loc != src || used_item != get_inactive_hand())
		return 0
	if(LAZYACCESS(actionspeed_mod_immunities, "[/datum/actionspeed_modifier/fractures]"))
		return 0

	var/datum/actionspeed_modifier/active_fracture = has_actionspeed_modifier(/datum/actionspeed_modifier/fractures)
	return get_fractures_workspeed_for_hand(!hand) - (active_fracture?.multiplicative_slowdown || 0)

/mob/living/carbon/human/proc/update_fractures_fall()
	var/static/list/possible_limbs = list(
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
		BODY_ZONE_PRECISE_L_FOOT,
		BODY_ZONE_PRECISE_R_FOOT,
	)

	var/exists_fracture  = FALSE

	if(!HAS_TRAIT(src, TRAIT_IGNORE_FRACTURE))
		for(var/zone in possible_limbs)
			var/obj/item/organ/external/bodypart = bodyparts_by_name[zone]
			if(isnull(bodypart) || !bodypart.has_fracture() || bodypart.is_splinted())
				continue
			exists_fracture  = TRUE
			break

	if(exists_fracture)
		ADD_TRAIT(src, TRAIT_FRACTURE_FALL, GENERIC_TRAIT)
	else
		REMOVE_TRAIT(src, TRAIT_FRACTURE_FALL, GENERIC_TRAIT)

/mob/living/carbon/human/can_pull(hand_to_check, supress_message = FALSE)
	if(pull_hand == PULL_WITHOUT_HANDS)
		return TRUE
	var/obj/item/organ/external/limb = get_organ((hand_to_check == ACTIVE_HAND_LEFT) ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
	if(!limb)
		if(!supress_message)
			balloon_alert(src, "[hand ? "левая рука" : "правая рука"] отсутствует!")
		return FALSE
	if(!limb.is_usable())
		if(!supress_message)
			balloon_alert(src, "[(hand_to_check == ACTIVE_HAND_LEFT) ? "левая рука" : "правая рука"] слишком травмирована!")
		return FALSE
	return ..()

/mob/living/carbon/human/mouse_buckle_handling(mob/living/M, mob/living/user)
	if(pulling != M || grab_state != GRAB_AGGRESSIVE || stat != CONSCIOUS)
		return FALSE
	if(user == src && ishuman(M) && try_pick_up_grabbed_mob(M))
		return TRUE
	//If you dragged them to you and you're aggressively grabbing try to fireman carry them
	if(can_be_firemanned(M))
		var/active_hand_available = can_pull(hand, supress_message = TRUE)
		var/inactive_hand_available = can_pull(!hand, supress_message = TRUE)
		if(!active_hand_available && !inactive_hand_available)
			return
		if(!active_hand_available && !swap_hand())
			to_chat(user, span_warning("руки заняты!"))
			return FALSE
		fireman_carry(M)
		return TRUE

/mob/living/carbon/human/proc/can_be_firemanned(mob/living/carbon/target)
	return ishuman(target) && target.body_position == LYING_DOWN

/mob/living/carbon/human/proc/fireman_carry(mob/living/carbon/target)
	if(!can_be_firemanned(target) || INCAPACITATED_IGNORING(src, INCAPABLE_GRAB))
		target.balloon_alert(src, "цель не лежит!")
		return
	/// if you have latex you are faster at grabbing
	var/carrydelay = 5 SECONDS
	if(HAS_TRAIT(src, TRAIT_QUICKER_CARRY))
		carrydelay -= 2 SECONDS
	else if(HAS_TRAIT(src, TRAIT_QUICK_CARRY))
		carrydelay -= 1 SECONDS

	visible_message(
		span_notice("[src] начина[PLUR_ET_YUT(src)] поднимать [target.declent_ru(ACCUSATIVE)] и закидывать на плечо."),
		ignored_mobs = src
	)
	target.balloon_alert(src, "взваливание на плечо...")
	if(!do_after(src, carrydelay, target))
		visible_message(
			span_warning("[declent_ru(DATIVE)] не удаётся взять [target.declent_ru(ACCUSATIVE)] в пожарный захват."),
			ignored_mobs = src
		)
		target.balloon_alert(src, "пожарный захват не удался!")
		return

	//Second check to make sure they're still valid to be carried
	if(!can_be_firemanned(target) || INCAPACITATED_IGNORING(src, INCAPABLE_GRAB) || target.buckled)
		visible_message(
			span_warning("[declent_ru(DATIVE)] не удаётся взять [target.declent_ru(ACCUSATIVE)] в пожарный захват."),
			ignored_mobs = src
		)
		target.balloon_alert(src, "пожарный захват не удался!")
		return

	return buckle_mob(target, TRUE, FALSE, CARRIER_NEEDS_ARM) //checkloc is false because we usually grab people from nearest tile

/mob/living/carbon/human/monkeybrain
	ai_controller = /datum/ai_controller/monkey

/mob/living/carbon/human/compressor_grind()
	dna.species.compressor_grind(loc)

/**
 * Called when this human should be washed
 */
/mob/living/carbon/human/wash_tg(clean_types)
	. = ..()

	if(!is_mouth_covered() && clean_lips())
		. |= COMPONENT_CLEANED

	// Wash hands if exposed
	if(!gloves && (clean_types & CLEAN_TYPE_BLOOD) && bloody_hands > 0 && !(covered_slots & HIDEGLOVES))
		bloody_hands = 0
		update_worn_gloves()
		. |= COMPONENT_CLEANED

/mob/living/carbon/human/clean_lips()
	if(!lip_style)
		return FALSE
	update_lips(null, null, update = TRUE)
	return TRUE

/mob/living/carbon/human/update_lips(new_style, new_color, apply_trait, update = TRUE)
	lip_style = new_style
	lip_color = new_color

	var/obj/item/organ/external/head/hopefully_a_head = get_bodypart(BODY_ZONE_HEAD)
	REMOVE_TRAITS_IN(src, LIPSTICK_TRAIT)
	if(hopefully_a_head)
		hopefully_a_head.stored_lipstick_trait = null
		hopefully_a_head.lip_style = new_style
		hopefully_a_head.lip_color = new_color
	if(new_style && apply_trait)
		ADD_TRAIT(src, apply_trait, LIPSTICK_TRAIT)
		hopefully_a_head?.stored_lipstick_trait = apply_trait

	if(update)
		update_body() // lips is done as a body layer

/**
 * Wash the hands, cleaning either the gloves if equipped and not obscured, otherwise the hands themselves if they're not obscured.
 *
 * Returns false if we couldn't wash our hands due to them being obscured, otherwise true
 */
/mob/living/carbon/human/proc/wash_hands(clean_types)
	if(covered_slots & HIDEGLOVES)
		return FALSE

	if(gloves)
		gloves.wash_tg(clean_types)
	else if((clean_types & CLEAN_TYPE_BLOOD) && bloody_hands > 0)
		bloody_hands = 0
		update_worn_gloves()

	return TRUE

/**
 * Called on the COMSIG_COMPONENT_CLEAN_FACE_ACT signal
 */
/mob/living/carbon/human/proc/clean_face(datum/source, clean_types)
	SIGNAL_HANDLER
	if(!is_mouth_covered() && clean_lips())
		. = TRUE

	if(glasses && !is_eyes_covered(ITEM_SLOT_MASK|ITEM_SLOT_HEAD) && glasses.wash_tg(clean_types))
		. = TRUE

	if(wear_mask && !(covered_slots & HIDEMASK) && wear_mask.wash_tg(clean_types))
		. = TRUE


/mob/living/carbon/human/get_lootpanel_cache_key()
	return "[generate_icon_render_key()] \
			[w_uniform?.icon] [w_uniform?.icon_state] \
			[wear_suit?.icon] [wear_suit?.icon_state] \
			[head?.icon] [head?.icon_state] \
			[shoes?.icon] [shoes?.icon_state] \
			[gloves?.icon] [gloves?.icon_state] \
			[glasses?.icon] [glasses?.icon_state] \
			[wear_mask?.icon] [wear_mask?.icon_state] \
			[back?.icon] [back?.icon_state] \
			[belt?.icon] [belt?.icon_state]"

/mob/living/carbon/human/proc/get_unarmed_attack()
	var/datum/antagonist/zombie/zombie = mind?.has_antag_datum(/datum/antagonist/zombie)
	if(!istype(zombie))
		return dna.species.unarmed
	return zombie.claw_attack

/**
 * Adjust the core temperature of a mob
 *
 * vars:
 * * amount The amount of degrees to change body temperature by
 * * min_temp (optional) The minimum body temperature after adjustment
 * * max_temp (optional) The maximum body temperature after adjustment
 */
/mob/living/carbon/human/proc/adjust_coretemperature(amount, min_temp = 0, max_temp = INFINITY)
	set_coretemperature(clamp(coretemperature + amount, min_temp, max_temp))

/mob/living/carbon/human/proc/set_coretemperature(value)
	SEND_SIGNAL(src, COMSIG_HUMAN_CORETEMP_CHANGE, coretemperature, value)
	coretemperature = value

/**
 * get_body_temperature Returns the body temperature with any modifications applied
 *
 * This applies the result from proc/get_body_temp_normal_change() against the bodytemp_normal
 * for the species and returns the result
 *
 * arguments:
 * * apply_change (optional) Default True This applies the changes to body temperature normal
 */
/mob/living/carbon/human/get_body_temp_normal(apply_change = TRUE)
	if(!apply_change)
		return dna.species.bodytemp_normal
	return dna.species.bodytemp_normal + get_body_temp_normal_change()

/mob/living/carbon/human/get_body_temp_heat_damage_limit()
	return dna.species.heat_level_1

/mob/living/carbon/human/get_body_temp_cold_damage_limit()
	return dna.species.cold_level_1

/mob/living/carbon/human/vomit(
	vomit_flags = VOMIT_CATEGORY_DEFAULT,
	vomit_type = /obj/effect/decal/cleanable/vomit/toxic,
	lost_nutrition = VOMIT_NUTRITION_LOSS,
	stun_base_time = VOMIT_STUN_TIME,
	distance = VOMIT_DISTANCE,
	purge_ratio = 0.1
)
	if(!((vomit_flags & MOB_VOMIT_BLOOD) && HAS_TRAIT(src, TRAIT_NO_BLOOD) && !HAS_TRAIT(src, TRAIT_TOXINLOVER)))
		return ..()

	if(vomit_flags & MOB_VOMIT_MESSAGE)
		visible_message(
			span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] содрога[PLUR_ET_YUT(src)]ся в рвотных позывах!"),
			span_userdanger("Вы пытаетесь вырвать, но в вашем желудке пусто!"),
		)
	if(vomit_flags & MOB_VOMIT_STUN)
		Stun(stun_base_time * 2)
	if(vomit_flags & MOB_VOMIT_KNOCKDOWN)
		Knockdown(stun_base_time * 2)

	return TRUE

/// Toggles the moth's wings between spread and folded. Does nothing if the wings are burnt or the organ is missing.
/mob/living/carbon/human/proc/toggle_wings()
	if(has_burnt_wings())
		return

	var/obj/item/organ/external/wing/wing_organ = get_organ(BODY_ZONE_WING)
	if(!wing_organ)
		return

	if(wing_organ.body_accessory != body_accessory)
		if(!istype(wing_organ.body_accessory, /datum/body_accessory/wing))
			return
		body_accessory = wing_organ.body_accessory
		update_body()

	if(istype(body_accessory, /datum/body_accessory/wing))
		if(HAS_TRAIT(src, TRAIT_WINGS_OPEN))
			REMOVE_TRAIT(src, TRAIT_WINGS_OPEN, TRAIT_WINGS_OPEN)
		else
			ADD_TRAIT(src, TRAIT_WINGS_OPEN, TRAIT_WINGS_OPEN)
		update_wing_layer()

/// TRUE if the moth's wings are currently burnt (burnt_wings effect present).
/mob/living/carbon/human/proc/has_burnt_wings()
	if(HAS_TRAIT(src, TRAIT_BURNT_WINGS))
		return TRUE
	var/obj/item/organ/external/wing/wing_organ = get_organ(BODY_ZONE_WING)
	return wing_organ && istype(wing_organ.body_accessory, /datum/body_accessory/wing/burnt_off)
