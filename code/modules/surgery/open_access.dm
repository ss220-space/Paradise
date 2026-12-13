#define ACCESS_SHELL_OPEN -1
#define ACCESS_SKIN_CLOSED 0
#define ACCESS_INCISED 1
#define ACCESS_RETRACTED 2
#define ACCESS_BONE_SAWN 3
#define ACCESS_CAVITY 4
#define ACCESS_BONE_REPLACED 5
#define NEURAL_DEBRIDED 1
#define NEURAL_RECONNECTED 2
#define NEURAL_MITO_COST 5

/datum/surgery/open_access
	name = "Открытый хирургический доступ"
	abstract = TRUE
	ignore_clothes = FALSE
	steps = list(/datum/surgery_step/open_access_work)
	var/access_depth = ACCESS_SKIN_CLOSED
	/// Kidan and wryn have chitin outside the soft tissues.
	var/outer_shell = FALSE
	var/bone_progress = 0
	var/clamped = FALSE
	var/cavity_prepared = FALSE
	var/necrosis_excised = FALSE
	/// A surgical cut through intact bone must not prevent fitting an augment.
	var/surgical_fracture = FALSE
	/// Precise mouth/eye targeting shares the head's access and lock.
	var/working_zone
	var/current_action
	/// Only the exact wound selected when opening the track may be enlarged.
	var/datum/weakref/selected_site
	/// Only valid while the same brain is exposed in this operation.
	var/datum/weakref/prepared_brain
	var/neural_stage = 0

/obj/item/organ/external/proc/current_access()
	for(var/datum/surgery/open_access/access in owner?.surgeries)
		if(access.organ_to_manipulate == src)
			return access

/datum/surgery/open_access/proc/can_finish_access(mob/living/user, obj/item/tool)
	if(QDELETED(target) || QDELETED(user) || user.get_active_hand() != tool || (user == target && !self_operable))
		return FALSE
	if(!user.Adjacent(target) || !target.IsReachableBy(user) || (lying_required && !on_operable_surface(target)) || target.has_status_effect(STATUS_EFFECT_SUMMONEDGHOST))
		return FALSE
	return target.get_organ(location) == organ_to_manipulate && get_location_accessible(target, working_zone || location)

/obj/item/organ/external/proc/can_start_blunt_action(obj/item/tool, zone)
	if(open)
		return FALSE
	if(is_robotic())
		return istype(tool, /obj/item/coin) || tool.tool_behaviour == TOOL_SCREWDRIVER
	if(!properly_attached || zone == BODY_ZONE_PRECISE_MOUTH)
		return TRUE
	if(tool.tool_behaviour in list(TOOL_SAW, TOOL_SCALPEL, TOOL_WIRECUTTER))
		return TRUE
	return istype(tool, /obj/item/circular_saw_blade) || istype(tool, /obj/item/primitive_saw) || istype(tool, /obj/item/hatchet)

/// A sharp item, a non-cutting tool and a click on the doll all use the same opening actions.
/mob/living/carbon/human/proc/use_surgical_tool(mob/living/user, obj/item/tool)
	if(!tool || user.get_active_hand() != tool || user.a_intent != INTENT_HELP || !user.Adjacent(src) || !IsReachableBy(user) || has_status_effect(STATUS_EFFECT_SUMMONEDGHOST))
		return FALSE
	var/zone = user.zone_selected
	var/obj/item/organ/external/part = get_organ(zone)
	if(!part)
		return attach_missing_limb(user, tool, zone)
	if(user == src || !on_operable_surface(src))
		return FALSE
	var/datum/surgery/open_access/access = part.current_access()
	if(access)
		return access.next_step(user, src)
	if(part.is_robotic())
		return part.start_panel_access(user)
	if(part.open)
		return FALSE
	var/step_type = part.initial_access_step(user, tool, zone)
	if(!step_type)
		return FALSE
	return part.begin_access(user, tool, step_type, zone)

/obj/item/organ/external/proc/initial_access_step(mob/living/user, obj/item/tool, zone, datum/field_wound/site)
	var/list/options = list()
	if(!site && zone == BODY_ZONE_PRECISE_MOUTH)
		var/obj/item/organ/external/head/head = src
		if(!istype(head) || !owner.check_has_mouth())
			return
		options += head.dental_slot_ready ? /datum/surgery_step/insert_pill : /datum/surgery_step/generic/drill
	if(!site && !properly_attached)
		options += /datum/surgery_step/limb/connect
	if(encased && (iskidan(owner) || iswryn(owner)))
		if(zone == limb_zone)
			options += /datum/surgery_step/open_encased/saw
	else
		if(!site && zone == limb_zone && !cannot_amputate && limb_zone != BODY_ZONE_CHEST && tool.tool_behaviour != TOOL_SCALPEL)
			options += /datum/surgery_step/generic/amputate
		options += /datum/surgery_step/generic/cut_open
	for(var/step_type in options)
		var/datum/surgery_step/step = new step_type
		var/valid = step.is_valid_tool(user, tool)
		qdel(step)
		if(valid)
			return step_type

/obj/item/organ/external/proc/begin_access(mob/living/user, obj/item/tool, step_type, zone, datum/field_wound/site)
	if(!step_type || !owner || open || current_access() || !get_location_accessible(owner, zone))
		user.balloon_alert(user, "нет доступа к этой области!")
		return TRUE
	var/mob/living/carbon/human/patient = owner
	var/datum/surgery/open_access/access = new(patient, limb_zone, src)
	access.working_zone = zone
	access.outer_shell = encased && (iskidan(patient) || iswryn(patient))
	if(site)
		access.selected_site = WEAKREF(site)
	var/datum/surgery_step/step = new step_type
	step.try_op(user, patient, limb_zone, tool, access)
	qdel(step)
	if(!QDELETED(access) && !open)
		qdel(access)
	if(!QDELETED(patient))
		SEND_SIGNAL(patient, COMSIG_HUMAN_SURFACE_CHANGED)
	return TRUE

/datum/surgery/open_access/proc/open_track()
	var/obj/item/organ/external/part = organ_to_manipulate
	var/datum/field_wound/site = selected_site?.resolve()
	if(selected_site && (!site || !(site in part.field_wounds)))
		return FALSE
	if(!site)
		part.import_field_wounds()
		// Incisions never reroll a random impact slot or merge with a neighbouring cut.
		site = new /datum/field_wound/cut(4)
		site.doll_site = part.free_doll_site(1)
		site.name = "хирургический разрез"
		if(HAS_TRAIT(target, TRAIT_NO_BLOOD))
			site.open_rate = 0
		LAZYADD(part.field_wounds, site)
	site.closed = FALSE
	site.cauterized = FALSE
	site.covered = FALSE
	site.clotted = FALSE
	site.clamped = FALSE
	site.operating = TRUE
	part.field_incision = site
	part.refresh_wound_estimates()
	return TRUE

/// A forceps pass follows the selected track. A separate incision needs
/// retraction to reach a different wound's fragment.
/datum/surgery/open_access/proc/accessible_object(focus)
	var/obj/item/organ/external/part = organ_to_manipulate
	for(var/obj/item/thing as anything in part.embedded_objects)
		var/obj/item/embedded/lodged_bullet/fragment = thing
		var/datum/field_wound/channel = istype(fragment) ? fragment.wound_channel?.resolve() : null
		if(focus == "fragment" && !istype(fragment))
			continue
		if(channel && channel != part.field_incision && (selected_site || access_depth < ACCESS_RETRACTED))
			continue
		return thing

/datum/surgery/open_access/proc/matches_site(step, focus, obj/item/tool)
	if(step == /datum/surgery_step/field_source/neural/restore)
		return (!focus || (focus in list("organ", "incision", "limb"))) && istype(tool, /obj/item/reagent_containers/syringe) && tool.reagents?.has_reagent(/datum/reagent/medicine/mitocholide, NEURAL_MITO_COST)
	// Legacy suture steps also accept heat. Offer the actual cautery step only once.
	if(step == /datum/surgery_step/generic/suture && !istype(tool, /obj/item/stack))
		return FALSE
	if(focus == "mouth" || focus == "eyes")
		if(step in list(/datum/surgery_step/generic/retract_skin, /datum/surgery_step/generic/clamp_bleeders, /datum/surgery_step/generic/cauterize, /datum/surgery_step/generic/suture))
			return TRUE
		if(step == /datum/surgery_step/internal/manipulate_organs/implant)
			var/obj/item/organ/internal/implant = tool
			return istype(implant) && implant.parent_organ_zone == (focus == "mouth" ? BODY_ZONE_PRECISE_MOUTH : BODY_ZONE_PRECISE_EYES)
		if(step == /datum/surgery_step/internal/manipulate_organs/extract)
			return TRUE
		return focus == "mouth" && (step in list(/datum/surgery_step/tune_vocal_cords, /datum/surgery_step/screwdriver_use, /datum/surgery_step/internal/manipulate_translator/install, /datum/surgery_step/internal/manipulate_translator/uninstall))
	if(step == /datum/surgery_step/generic/amputate)
		return !focus || focus == "limb"
	if(step == /datum/surgery_step/augment)
		var/obj/item/robot_parts/prosthesis = tool
		return (!focus || focus == "limb" || focus == "incision") && istype(prosthesis) && LAZYIN(prosthesis.part, location)
	if(step == /datum/surgery_step/cavity/place_item && !organ_to_manipulate.can_hide_item(tool))
		return FALSE
	if(step == /datum/surgery_step/internal/manipulate_organs/implant && istype(tool, /obj/item/organ/internal/heart/gland))
		return FALSE
	if(step == /datum/surgery_step/internal/manipulate_organs/mend)
		// A spray click opens the doll. Only a selected organ should trigger a repair.
		if(istype(tool, /obj/item/stack/medical/bruise_pack/membrane))
			return focus == "organ"
		if(!istype(tool, /obj/item/stack/nanopaste))
			return FALSE
	if(step == /datum/surgery_step/remove_object)
		return (!focus || focus == "fragment" || focus == "limb" || focus == "incision") && accessible_object(focus)
	switch(focus)
		if("organ")
			return step == /datum/surgery_step/internal/manipulate_organs/mend
		if("fragment", "foreign")
			return FALSE
		if("vessel")
			return step in list(/datum/surgery_step/field_source/clamp/arterial, /datum/surgery_step/field_source/release/arterial, /datum/surgery_step/field_source/repair/arterial, /datum/surgery_step/fix_vein)
		if("internal")
			return step in list(/datum/surgery_step/field_source/clamp, /datum/surgery_step/field_source/release, /datum/surgery_step/field_source/repair, /datum/surgery_step/fix_vein)
		if("bone", "openbone", "crack")
			return ispath(step, /datum/surgery_step/glue_bone) || ispath(step, /datum/surgery_step/set_bone) || step == /datum/surgery_step/finish_bone
		if("pneumo", "tension", "hemo")
			return step == /datum/surgery_step/field_source/seal_leak
		if("hematoma")
			return step == /datum/surgery_step/field_source/evacuate
	return !focus || (focus in list("limb", "incision", "cut", "puncture", "burn", "bruise", "dressing"))

/obj/item/organ/external/proc/can_use_doll_organ(mob/living/carbon/human/helper, obj/item/organ/internal/organ)
	if(is_robotic())
		return can_perform_doll_surgery(helper, null, "organ", organ)
	var/datum/surgery/open_access/access = current_access()
	if(!access || access.step_in_progress || helper == owner || !(organ in internal_organs))
		return
	if(!on_operable_surface(owner) || !get_location_accessible(owner, limb_zone) || owner.has_status_effect(STATUS_EFFECT_SUMMONEDGHOST))
		return
	if(organ.slot == INTERNAL_ORGAN_BRAIN && access.matches_site(/datum/surgery_step/field_source/neural/restore, "organ", helper.get_active_hand()) && (/datum/surgery_step/field_source/neural/restore in access.available_steps()))
		return TRUE
	if(!organ.accepts_field_repair(helper.get_active_hand()))
		return
	if(!(/datum/surgery_step/internal/manipulate_organs/mend in access.available_steps()))
		return
	return TRUE

/obj/item/organ/external/proc/can_cauterize(datum/field_wound/wound)
	return !QDELETED(wound) && (wound in field_wounds) && !wound.operating && !wound.covered && wound.can_suture()

/// Use the normal surgical delay, pain and success checks without first cutting a new track.
/datum/surgery_step/generic/cauterize/surface
	allowed_tools = list(TOOL_CAUTERY = 100)

/datum/surgery_step/generic/cauterize/surface/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/open_access/surgery)
	var/obj/item/organ/external/part = surgery.organ_to_manipulate
	var/datum/field_wound/wound = surgery.selected_site?.resolve()
	if(part.open || !part.can_cauterize(wound))
		return SURGERY_STEP_INCOMPLETE
	wound.suture(TRUE)
	if(!part.surface_bleeding())
		part.clear_assisted_pressure()
	target.visible_message(span_notice("[user] прижигает края раны на [part.declent_ru(PREPOSITIONAL)] [target]."))
	return SURGERY_STEP_CONTINUE

/obj/item/cautery/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(user.a_intent != INTENT_HELP || !ishuman(target) || !ishuman(user))
		return ..()
	var/mob/living/carbon/human/patient = target
	var/obj/item/organ/external/part = patient.get_organ(def_zone || user.zone_selected)
	if(!patient.uses_field_trauma() || !part || part.is_robotic() || part.open)
		return ..()
	var/list/options = list()
	for(var/datum/field_wound/wound as anything in part.field_wounds)
		if(part.can_cauterize(wound))
			options["[length(options) + 1]. [wound.describe(part)]"] = wound
	if(!length(options))
		balloon_alert(user, "нет открытой раны!")
		return ATTACK_CHAIN_BLOCKED_ALL
	var/key = options[1]
	if(length(options) > 1 && user.client)
		key = tgui_input_list(user, "Выберите рану", "Прижигание", options)
	if(key && !QDELETED(patient) && user.get_active_hand() == src && patient.can_use_doll_action(user, part) && patient.IsReachableBy(user))
		var/datum/field_wound/site = options[key]
		if(!part.can_cauterize(site) || !part.perform_doll_surgery(user, site, site.doll_icon))
			balloon_alert(user, "нет хирургического доступа!")
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/organ/external/proc/can_perform_doll_surgery(mob/living/carbon/human/helper, datum/field_wound/wound, focus, obj/item/organ/internal/module)
	var/obj/item/tool = helper.get_active_hand()
	if(!tool || helper == owner || !on_operable_surface(owner) || !get_location_accessible(owner, limb_zone) || owner.has_status_effect(STATUS_EFFECT_SUMMONEDGHOST))
		return
	var/datum/surgery/open_access/access = current_access()
	if(is_robotic())
		if(!access)
			if(!(focus in list("limb", "plating", "implant")))
				return
			return can_start_panel_access(helper)
		if(!istype(access, /datum/surgery/open_access/mechanical))
			return
		if(module)
			if(open != ORGAN_SYNTHETIC_OPEN || module.owner != owner || !(module in internal_organs))
				return
			if(tool.tool_behaviour == TOOL_MULTITOOL ? module.unremovable : !module.accepts_field_repair(tool))
				return
	else if(wound && !owner.uses_field_trauma())
		return
	if(!access)
		var/surface_cautery = tool.tool_behaviour == TOOL_CAUTERY && can_cauterize(wound)
		if(open)
			return
		if(!surface_cautery)
			if(!wound && focus != "limb")
				return
			var/step_type = initial_access_step(helper, tool, limb_zone, wound)
			if(!step_type)
				return
			if(step_type in list(/datum/surgery_step/generic/amputate, /datum/surgery_step/open_encased/saw, /datum/surgery_step/limb/connect))
				return TRUE
		for(var/datum/surgery/other in owner.surgeries)
			if(other.location == limb_zone)
				return
		return TRUE
	if(access.step_in_progress || (wound && wound != field_incision && wound != access.selected_site?.resolve()))
		return
	for(var/step_type in access.available_steps(helper, focus))
		if(!access.matches_site(step_type, focus, tool))
			continue
		var/datum/surgery_step/candidate = new step_type
		var/usable = candidate.is_valid_tool(helper, tool)
		qdel(candidate)
		if(usable)
			return TRUE

/// Resolve the tool and access again at click time. A stale preview grants no access.
/obj/item/organ/external/proc/perform_doll_surgery(mob/living/carbon/human/helper, datum/field_wound/wound, focus)
	if(!can_perform_doll_surgery(helper, wound, focus))
		return FALSE
	var/datum/surgery/open_access/access = current_access()
	if(access)
		return access.next_step(helper, owner, TRUE, focus)
	if(is_robotic())
		return start_panel_access(helper)
	var/obj/item/tool = helper.get_active_hand()
	var/step_type = tool.tool_behaviour == TOOL_CAUTERY ? /datum/surgery_step/generic/cauterize/surface : initial_access_step(helper, tool, limb_zone, wound)
	return begin_access(helper, tool, step_type, limb_zone, wound)

/// Actions shared by an exposed organic site and an open maintenance panel.
/datum/surgery/open_access/proc/add_special_actions(list/options, mob/living/user, focus, deep, mechanical = FALSE)
	var/mob/living/carbon/human/patient = target
	var/obj/item/organ/external/part = organ_to_manipulate
	if(location == BODY_ZONE_HEAD)
		if(focus == "eyes")
			return
		if(focus == "mouth")
			if(mechanical || patient.check_has_mouth())
				options += mechanical ? /datum/surgery_step/tune_vocal_cords/ipc : /datum/surgery_step/tune_vocal_cords
			var/obj/item/organ/internal/cyberimp/mouth/translator/translator = patient.get_organ_slot(INTERNAL_ORGAN_SPEECH_TRANSLATOR)
			if(translator)
				options += /datum/surgery_step/screwdriver_use
				if(translator.open)
					options += /datum/surgery_step/internal/manipulate_translator/install
					if(translator.stored_upgrade || length(translator.stored_chips))
						options += /datum/surgery_step/internal/manipulate_translator/uninstall
			return
		options += mechanical ? /datum/surgery_step/reshape_face_robotics : /datum/surgery_step/reshape_face
	if(!(location in list(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_PRECISE_GROIN)))
		return
	if(is_thrall(patient) && (patient.get_int_organ(/obj/item/organ/internal/brain) in part.internal_organs))
		options += /datum/surgery_step/internal/dethrall
	if(!deep)
		return
	if(location == BODY_ZONE_CHEST)
		if(locate(/obj/item/implant) in patient)
			options += mechanical ? /datum/surgery_step/extract_implant/synth : /datum/surgery_step/extract_implant
		if(user && (isabductor(user) || (locate(/obj/item/implant/abductor) in user)))
			if(patient.get_organ_slot(INTERNAL_ORGAN_HEART))
				options += mechanical ? /datum/surgery_step/internal/extract_organ/synth : /datum/surgery_step/internal/extract_organ
			else
				options += /datum/surgery_step/internal/gland_insert
	if(!cavity_prepared)
		options += /datum/surgery_step/cavity/make_space
	else
		options += /datum/surgery_step/cavity/close_space
		if(part.cavity_item())
			options += /datum/surgery_step/cavity/remove_item
		else
			options += /datum/surgery_step/cavity/place_item

/datum/surgery/open_access/proc/can_augment()
	if(!(location in list(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAIL, BODY_ZONE_WING)))
		return FALSE
	if(cavity_prepared || HAS_TRAIT(target, TRAIT_NO_ROBOPARTS) || (organ_to_manipulate.has_fracture() && !surgical_fracture))
		return FALSE
	return !organ_to_manipulate.vessel_clamp(TRUE) && !organ_to_manipulate.vessel_clamp(FALSE)

/datum/surgery/open_access/proc/available_steps(mob/living/user, focus)
	var/list/options = list()
	if(access_depth == ACCESS_SKIN_CLOSED && outer_shell)
		return list(/datum/surgery_step/open_encased/saw)
	if(access_depth == ACCESS_SKIN_CLOSED || access_depth == ACCESS_SHELL_OPEN)
		options += /datum/surgery_step/generic/cut_open
		if(access_depth == ACCESS_SHELL_OPEN && location != BODY_ZONE_CHEST && !organ_to_manipulate.cannot_amputate)
			options += /datum/surgery_step/generic/amputate
		return options
	if(access_depth >= ACCESS_INCISED && !clamped)
		options += /datum/surgery_step/generic/clamp_bleeders
	if(access_depth == ACCESS_INCISED)
		options += /datum/surgery_step/generic/retract_skin
	if(access_depth == ACCESS_RETRACTED && organ_to_manipulate.encased)
		options += /datum/surgery_step/open_encased/saw
	if(access_depth == ACCESS_BONE_SAWN)
		options += /datum/surgery_step/open_encased/retract
	if(access_depth == ACCESS_CAVITY && !cavity_prepared && !organ_to_manipulate.vessel_clamp(FALSE))
		options += /datum/surgery_step/open_encased/close
	if(access_depth == ACCESS_BONE_REPLACED)
		options += /datum/surgery_step/open_encased/mend

	if(access_depth >= ACCESS_RETRACTED)
		var/mob/living/carbon/human/patient = target
		var/deep = !organ_to_manipulate.encased || access_depth == ACCESS_CAVITY
		if(access_depth == ACCESS_RETRACTED || access_depth == ACCESS_CAVITY)
			add_special_actions(options, user, focus, deep)
			if(focus == "mouth" || focus == "eyes")
				deep = TRUE
		if(patient.uses_field_trauma())
			if(organ_to_manipulate.vessel_clamp(TRUE))
				options += /datum/surgery_step/field_source/release/arterial
			if(organ_to_manipulate.vessel_clamp(FALSE))
				options += /datum/surgery_step/field_source/release
			if(organ_to_manipulate.has_arterial_bleeding())
				if(!organ_to_manipulate.vessel_clamp(TRUE))
					options += /datum/surgery_step/field_source/clamp/arterial
				options += /datum/surgery_step/field_source/repair/arterial
			if(access_depth == ACCESS_CAVITY || !organ_to_manipulate.encased)
				if(organ_to_manipulate.has_internal_bleeding())
					if(!organ_to_manipulate.vessel_clamp(FALSE))
						options += /datum/surgery_step/field_source/clamp
					options += /datum/surgery_step/field_source/repair
				var/obj/item/organ/external/chest/chest = organ_to_manipulate
				if(istype(chest) && chest.pleural_leak > 0)
					options += /datum/surgery_step/field_source/seal_leak
				var/obj/item/organ/internal/brain/brain = patient.get_organ_slot(INTERNAL_ORGAN_BRAIN)
				if(brain?.parent_organ_zone == location)
					if(patient.stat != DEAD && !brain.is_robotic() && !brain.requires_neural_repair())
						options += /datum/surgery_step/field_source/neural/restore
					if(brain.intracranial_blood > 0)
						options += /datum/surgery_step/field_source/evacuate
					else if(patient.stat == DEAD && brain.requires_neural_repair() && !organ_to_manipulate.has_internal_bleeding() && !organ_to_manipulate.has_arterial_bleeding())
						switch(prepared_brain?.resolve() == brain ? neural_stage : 0)
							if(0)
								options += /datum/surgery_step/field_source/neural/debride
							if(NEURAL_DEBRIDED)
								options += /datum/surgery_step/field_source/neural/reconnect
							if(NEURAL_RECONNECTED)
								options += /datum/surgery_step/field_source/neural/restore
		else if(organ_to_manipulate.has_internal_bleeding() || organ_to_manipulate.has_arterial_bleeding())
			options += /datum/surgery_step/fix_vein
		if(organ_to_manipulate.has_fracture())
			switch(bone_progress)
				if(0)
					options += isplasmaman(target) ? /datum/surgery_step/glue_bone/plasma : /datum/surgery_step/glue_bone
				if(1)
					options += location == BODY_ZONE_HEAD ? /datum/surgery_step/set_bone/mend_skull : /datum/surgery_step/set_bone
				if(2)
					options += /datum/surgery_step/finish_bone
		if(deep)
			if(organ_to_manipulate.is_dead())
				options += necrosis_excised ? /datum/surgery_step/treat_necrosis : /datum/surgery_step/fix_dead_tissue
			if(can_augment())
				options += /datum/surgery_step/augment
			var/organ_zone = location
			if(focus == "mouth")
				organ_zone = BODY_ZONE_PRECISE_MOUTH
			else if(focus == "eyes")
				organ_zone = BODY_ZONE_PRECISE_EYES
			for(var/obj/item/organ/internal/organ as anything in organ_to_manipulate.internal_organs)
				if(!organ.unremovable && organ.parent_organ_zone == organ_zone)
					options |= /datum/surgery_step/internal/manipulate_organs/extract
				if(organ.germ_level >= INFECTION_LEVEL_ONE / 2 || (organ.is_dead() && !organ.is_robotic() && organ.slot != INTERNAL_ORGAN_BRAIN))
					options |= /datum/surgery_step/internal/manipulate_organs/clean
			if(length(organ_to_manipulate.internal_organs))
				options += /datum/surgery_step/internal/manipulate_organs/mend
			options += /datum/surgery_step/internal/manipulate_organs/implant
	if(!organ_to_manipulate.properly_attached)
		options += /datum/surgery_step/limb/connect
	if(!organ_to_manipulate.encased && !organ_to_manipulate.cannot_amputate && location != BODY_ZONE_CHEST && location != BODY_ZONE_HEAD)
		options += /datum/surgery_step/generic/amputate
	if(accessible_object())
		options += /datum/surgery_step/remove_object

	if(!cavity_prepared && access_depth <= ACCESS_RETRACTED && (!outer_shell || access_depth == ACCESS_RETRACTED) && !organ_to_manipulate.vessel_clamp(TRUE) && !organ_to_manipulate.vessel_clamp(FALSE))
		options += /datum/surgery_step/generic/cauterize
		options += /datum/surgery_step/generic/suture
	return options

/datum/surgery/open_access/next_step(mob/user, mob/living/carbon/patient, from_doll = FALSE, focus, obj/item/organ/internal/repair_site)
	var/zone = from_doll ? location : user.zone_selected
	if(!organ_to_manipulate || patient != target || patient.get_organ(zone) != organ_to_manipulate)
		return FALSE
	if(zone == BODY_ZONE_PRECISE_MOUTH)
		focus = "mouth"
	else if(zone == BODY_ZONE_PRECISE_EYES)
		focus = "eyes"
	else if(zone != location)
		return FALSE
	if(step_in_progress)
		user.balloon_alert(user, "здесь уже работает хирург!")
		return TRUE
	if(user == patient || !user.Adjacent(patient) || !on_operable_surface(patient) || !patient.IsReachableBy(user) || patient.has_status_effect(STATUS_EFFECT_SUMMONEDGHOST))
		return FALSE
	var/obj/item/tool = user.get_active_hand()
	var/list/choices = list()
	for(var/step_type in available_steps(user, focus))
		if(!matches_site(step_type, focus, tool))
			continue
		var/datum/surgery_step/candidate = new step_type
		if(candidate.is_valid_tool(user, tool))
			choices[candidate.name] = step_type
		qdel(candidate)
	if(length(choices))
		var/choice = choices[1]
		var/asked = length(choices) > 1 && user.client
		if(asked)
			choice = tgui_input_list(user, "Что вы хотите сделать этим инструментом?", "Операционное поле", choices)
		if(!choice || QDELETED(src) || QDELETED(patient) || QDELETED(user) || step_in_progress || !(src in patient.surgeries) || (!from_doll && zone != user.zone_selected) || !user.Adjacent(patient) || !on_operable_surface(patient) || tool != user.get_active_hand())
			return TRUE
		var/selected = choices[choice]
		working_zone = zone
		if(!get_location_accessible(patient, zone))
			user.balloon_alert(user, "часть тела чем-то закрыта!")
			return TRUE
		if(!asked || ((selected in available_steps(user, focus)) && matches_site(selected, focus, tool)))
			var/datum/surgery_step/step = new selected
			if(repair_site && istype(step, /datum/surgery_step/internal/manipulate_organs/mend))
				var/datum/surgery_step/internal/manipulate_organs/mend/repair = step
				repair.repair_site = WEAKREF(repair_site)
			if(repair_site && istype(step, /datum/surgery_step/robotics/manipulate_robotic_organs/extract))
				var/datum/surgery_step/robotics/manipulate_robotic_organs/extract/removal = step
				removal.I = repair_site
			if(istype(step, /datum/surgery_step/remove_object))
				var/datum/surgery_step/remove_object/extraction = step
				var/obj/item/chosen = accessible_object(focus)
				extraction.chosen_object = WEAKREF(chosen)
			step.try_op(user, patient, location, tool, src)
			qdel(step)
			if(!QDELETED(patient))
				SEND_SIGNAL(patient, COMSIG_HUMAN_SURFACE_CHANGED)
		return TRUE
	if(tool && (HAS_TRAIT(tool, TRAIT_SURGICAL) || HAS_TRAIT(tool, TRAIT_SURGERY_INITIATOR)))
		user.balloon_alert(user, "инструмент не подходит для этого слоя!")
		return TRUE
	return FALSE

/datum/surgery/open_access/advance_step(datum/surgery_step/step, skipped = FALSE)
	if(skipped)
		return
	if(istype(step, /datum/surgery_step/augment) || istype(step, /datum/surgery_step/generic/amputate))
		complete(target)
		return
	if(istype(step, /datum/surgery_step/generic/cauterize) || istype(step, /datum/surgery_step/generic/suture))
		var/datum/field_wound/track = organ_to_manipulate.field_incision
		if(track)
			if(track.can_suture())
				track.suture(istype(step, /datum/surgery_step/generic/cauterize))
			track.operating = FALSE
			track.clamped = FALSE
			organ_to_manipulate.field_incision = null
		organ_to_manipulate.open = ORGAN_CLOSED
		target.UpdateDamageIcon()
		complete(target)
		return
	switch(step.type)
		if(/datum/surgery_step/generic/drill, /datum/surgery_step/insert_pill)
			var/obj/item/organ/external/head/head = organ_to_manipulate
			head.dental_slot_ready = step.type == /datum/surgery_step/generic/drill
		if(/datum/surgery_step/cavity/make_space, /datum/surgery_step/cavity/close_space)
			cavity_prepared = step.type == /datum/surgery_step/cavity/make_space
		if(/datum/surgery_step/fix_dead_tissue, /datum/surgery_step/treat_necrosis)
			necrosis_excised = step.type == /datum/surgery_step/fix_dead_tissue
		if(/datum/surgery_step/generic/cut_open)
			access_depth = ACCESS_INCISED
		if(/datum/surgery_step/generic/clamp_bleeders)
			clamped = TRUE
			if(organ_to_manipulate.field_incision)
				organ_to_manipulate.field_incision.clamped = TRUE
				if(!organ_to_manipulate.surface_bleeding())
					organ_to_manipulate.clear_assisted_pressure()
		if(/datum/surgery_step/generic/retract_skin)
			access_depth = outer_shell ? ACCESS_CAVITY : ACCESS_RETRACTED
		if(/datum/surgery_step/open_encased/saw)
			access_depth = ACCESS_BONE_SAWN
		if(/datum/surgery_step/open_encased/retract)
			access_depth = outer_shell ? ACCESS_SHELL_OPEN : ACCESS_CAVITY
		if(/datum/surgery_step/open_encased/close)
			prepared_brain = null
			neural_stage = 0
			access_depth = ACCESS_BONE_REPLACED
		if(/datum/surgery_step/open_encased/mend)
			access_depth = ACCESS_RETRACTED
			bone_progress = 0
		if(/datum/surgery_step/glue_bone)
			bone_progress = 1
		if(/datum/surgery_step/set_bone, /datum/surgery_step/set_bone/mend_skull)
			bone_progress = 2
		if(/datum/surgery_step/finish_bone, /datum/surgery_step/glue_bone/plasma)
			bone_progress = 0

/datum/surgery/open_access/proc/field_findings(include_advice = TRUE)
	var/list/findings = list()
	if(access_depth < ACCESS_RETRACTED)
		return findings
	if(organ_to_manipulate.has_arterial_bleeding())
		findings += organ_to_manipulate.vessel_clamp(TRUE) ? "артерия пережата зажимом" : "из артерии толчками бьёт кровь"
	if(organ_to_manipulate.encased && access_depth != ACCESS_CAVITY)
		return findings
	if(organ_to_manipulate.has_internal_bleeding())
		findings += organ_to_manipulate.vessel_clamp(FALSE) ? "внутренний сосуд под зажимом" : "из повреждённого сосуда в полость поступает кровь"
	var/obj/item/organ/external/chest/chest = organ_to_manipulate
	if(istype(chest) && chest.pleural_leak)
		findings += "в повреждённом участке видна утечка воздуха"
	var/obj/item/organ/internal/brain/brain = target.get_organ_slot(INTERNAL_ORGAN_BRAIN)
	if(brain?.parent_organ_zone == location)
		if(brain.intracranial_blood)
			findings += "скопление крови сдавливает мозг"
		if(brain.requires_neural_repair())
			findings += include_advice ? "обнаружен некроз мозга. Для восстановления устраните кровотечение и гематому, затем используйте скальпель, гель для сосудов FixOVein и шприц с [NEURAL_MITO_COST] ед. митоколида" : "обнаружен некроз мозга"
	if(!length(findings))
		findings += "свежего кровотечения или скопления, требующего удаления, не видно"
	return findings

/datum/surgery_step/open_access_work
	name = "работа в открытом разрезе"

/datum/surgery_step/open_access_work/get_step_information(datum/surgery/surgery)
	var/datum/surgery/open_access/access = surgery
	if(access.step_in_progress && access.current_action)
		return access.current_action
	var/list/actions = list()
	for(var/step_type in access.available_steps())
		var/datum/surgery_step/step = step_type
		actions += initial(step.name)
	return actions.Join(", ")

/obj/item/organ/external/proc/vessel_clamp(arterial)
	var/obj/item/tool = arterial ? arterial_vessel_clamp : internal_vessel_clamp
	return (!QDELETED(tool) && tool.loc == src) ? tool : null

/obj/item/organ/external/proc/release_vessel_clamp(arterial)
	var/obj/item/tool = vessel_clamp(arterial)
	if(arterial)
		arterial_vessel_clamp = null
	else
		internal_vessel_clamp = null
	tool?.forceMove(get_turf(owner || src))

/datum/surgery/open_access/Destroy()
	if(organ_to_manipulate?.field_incision)
		organ_to_manipulate.field_incision.operating = FALSE
		organ_to_manipulate.field_incision.clamped = FALSE
		organ_to_manipulate.field_incision = null
	organ_to_manipulate?.release_vessel_clamp(FALSE)
	organ_to_manipulate?.release_vessel_clamp(TRUE)
	return ..()

/datum/surgery_step/field_source
	var/arterial = FALSE
	time = 3 SECONDS
	blood_level = SURGERY_BLOODSPREAD_HANDS
	can_infect = TRUE

/datum/surgery_step/field_source/end_step(mob/living/user, mob/living/carbon/human/patient, zone, obj/item/tool, datum/surgery/open_access/access)
	if(QDELETED(access) || patient.get_organ(zone) != access.organ_to_manipulate || !(type in access.available_steps()))
		return SURGERY_STEP_INCOMPLETE
	if(!treat_source(user, patient, access.organ_to_manipulate, tool))
		return SURGERY_STEP_INCOMPLETE
	to_chat(user, span_notice("Выполнено: [name]."))
	return SURGERY_STEP_CONTINUE

/datum/surgery_step/field_source/proc/treat_source(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/part, obj/item/tool)
	return FALSE

/datum/surgery_step/field_source/clamp
	name = "пережатие кровоточащего сосуда в полости"
	allowed_tools = list(TOOL_HEMOSTAT = 100)
	time = 2 SECONDS

/datum/surgery_step/field_source/clamp/arterial
	name = "пережатие пульсирующей артерии"
	arterial = TRUE

/datum/surgery_step/field_source/clamp/treat_source(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/part, obj/item/tool)
	if(!user.transfer_item_to_loc(tool, part))
		return FALSE
	if(arterial)
		part.arterial_vessel_clamp = tool
	else
		part.internal_vessel_clamp = tool
	return TRUE

/datum/surgery_step/field_source/release
	name = "снятие зажима с сосуда в полости"
	accept_hand = TRUE
	time = 1 SECONDS

/datum/surgery_step/field_source/release/arterial
	name = "снятие зажима с артерии"
	arterial = TRUE

/datum/surgery_step/field_source/release/treat_source(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/part, obj/item/tool)
	var/obj/item/clamp = part.vessel_clamp(arterial)
	part.release_vessel_clamp(arterial)
	user.put_in_hands(clamp)
	return TRUE

/datum/surgery_step/field_source/repair
	name = "ушивание повреждённого сосуда в полости"
	allowed_tools = list(TOOL_FIXOVEIN = 100, /obj/item/stack/cable_coil = 90, /obj/item/stack/sheet/sinew = 90)

/datum/surgery_step/field_source/repair/arterial
	name = "ушивание повреждённой артерии"
	arterial = TRUE

/datum/surgery_step/field_source/repair/treat_source(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/part, obj/item/tool)
	if(arterial)
		part.stop_arterial_bleeding()
	else
		part.stop_internal_bleeding()
	part.release_vessel_clamp(arterial)
	return TRUE

/datum/surgery_step/field_source/seal_leak
	name = "герметизация участка утечки воздуха"
	allowed_tools = list(TOOL_FIXOVEIN = 100)
	time = 4 SECONDS

/datum/surgery_step/field_source/seal_leak/treat_source(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/chest/part, obj/item/tool)
	part.pleural_leak = 0
	return TRUE

/datum/surgery_step/field_source/evacuate
	name = "удаление внутричерепной гематомы"
	allowed_tools = list(TOOL_HEMOSTAT = 100)
	time = 5 SECONDS

/datum/surgery_step/field_source/evacuate/treat_source(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/part, obj/item/tool)
	var/obj/item/organ/internal/brain/brain = patient.get_organ_slot(INTERNAL_ORGAN_BRAIN)
	brain.intracranial_blood = 0
	patient.update_stat("cranial decompression")
	return TRUE

/// Keep the occupied brain in place. A successful reconstruction gives the team a
/// living, unconscious patient in arrest. Circulation and gas exchange still need care.
/datum/surgery_step/field_source/neural
	time = 6 SECONDS
	var/datum/weakref/operated_brain

/datum/surgery_step/field_source/neural/begin_step(mob/living/user, mob/living/carbon/human/patient, zone, obj/item/tool, datum/surgery/open_access/access)
	var/obj/item/organ/internal/brain/brain = patient.get_organ_slot(INTERNAL_ORGAN_BRAIN)
	if(!brain || !(type in access.available_steps()))
		return SURGERY_BEGINSTEP_SKIP
	operated_brain = WEAKREF(brain)
	return ..()

/datum/surgery_step/field_source/neural/end_step(mob/living/user, mob/living/carbon/human/patient, zone, obj/item/tool, datum/surgery/open_access/access)
	var/obj/item/organ/internal/brain/brain = operated_brain?.resolve()
	if(!brain || brain != patient.get_organ_slot(INTERNAL_ORGAN_BRAIN) || QDELETED(tool) || QDELETED(access) || access.target != patient)
		return SURGERY_STEP_INCOMPLETE
	. = ..()
	if(. != SURGERY_STEP_CONTINUE)
		return
	access.prepared_brain = operated_brain
	switch(type)
		if(/datum/surgery_step/field_source/neural/debride)
			access.neural_stage = NEURAL_DEBRIDED
		if(/datum/surgery_step/field_source/neural/reconnect)
			access.neural_stage = NEURAL_RECONNECTED
		if(/datum/surgery_step/field_source/neural/restore)
			access.prepared_brain = null
			access.neural_stage = 0

/datum/surgery_step/field_source/neural/treat_source(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/part, obj/item/tool)
	return TRUE

/datum/surgery_step/field_source/neural/debride
	name = "удаление нежизнеспособной ткани мозга скальпелем"
	allowed_tools = list(TOOL_SCALPEL = 100)

/datum/surgery_step/field_source/neural/reconnect
	name = "восстановление сосудов мозга гелем FixOVein"
	allowed_tools = list(TOOL_FIXOVEIN = 100)

/datum/surgery_step/field_source/neural/restore
	name = "введение митоколида в мозг"
	allowed_tools = list(/obj/item/reagent_containers/syringe = 100)

/datum/surgery_step/field_source/neural/restore/treat_source(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/part, obj/item/tool)
	if(!tool.reagents?.has_reagent(/datum/reagent/medicine/mitocholide, NEURAL_MITO_COST))
		user.balloon_alert(user, "нужно [NEURAL_MITO_COST] ед. митоколида!")
		return FALSE
	var/revive = patient.stat == DEAD
	if(revive && (patient.suiciding || !patient.ghost_can_reenter() || (patient.mind && !patient.mind.is_revivable())))
		user.balloon_alert(user, "нейронный отклик отсутствует!")
		return FALSE
	var/obj/item/organ/internal/brain/brain = patient.get_organ_slot(INTERNAL_ORGAN_BRAIN)
	tool.reagents.remove_reagent(/datum/reagent/medicine/mitocholide, NEURAL_MITO_COST)
	brain.hypoxia_protected_until = world.time + 5 MINUTES
	if(!revive)
		brain.field_injury_remainder = 0
		brain.heal_internal_damage(max(0, brain.damage - 20))
		patient.update_stat("mitocholide injection")
		to_chat(user, span_notice("Мозг защищён от кислородного голодания на пять минут."))
		return TRUE
	brain.reconstruct_neurons(20)
	patient.perfusion_unconscious = TRUE
	patient.recovery_seconds = 0
	patient.update_revive(restart_heart = FALSE)
	patient.grab_ghost()
	to_chat(user, span_warning("Нервная ткань восстановлена. Мозг защищён от гипоксии на пять минут. Проверьте пульс и дыхание!"))
	return TRUE

#undef NEURAL_DEBRIDED
#undef NEURAL_RECONNECTED
#undef NEURAL_MITO_COST
#undef ACCESS_SHELL_OPEN
#undef ACCESS_SKIN_CLOSED
#undef ACCESS_INCISED
#undef ACCESS_RETRACTED
#undef ACCESS_BONE_SAWN
#undef ACCESS_CAVITY
#undef ACCESS_BONE_REPLACED
