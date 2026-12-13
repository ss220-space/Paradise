#define PAIN_SLOWDOWN_THRESHOLD 25
#define PAIN_ADRENALINE_THRESHOLD 50
#define PAIN_COLLAPSE_THRESHOLD 55
#define PAIN_BLACKOUT_THRESHOLD 82
#define ENDOGENOUS_ADRENALINE_LIMIT 2
#define LIMB_LOAD_DURATION (3 SECONDS)

/obj/item/organ/external/proc/wound_pain(loaded = FALSE)
	if(!can_signal_pain())
		return 0
	var/bone = has_fracture() ? fracture.power * (is_splinted() ? 2 : 8) : 0
	var/pain = loaded ? bone * 2.5 : bone
	for(var/datum/field_wound/wound as anything in field_wounds)
		pain += wound.pain(loaded)
	var/retained = 0
	for(var/obj/item/embedded/lodged_bullet/bullet in embedded_objects)
		retained++
	pain += min(28, retained * 4)
	return min(100, pain)

/obj/item/organ/external/proc/current_wound_pain()
	var/resting = wound_pain()
	if(COOLDOWN_FINISHED(src, recent_pain_load))
		return resting
	return max(resting, wound_pain(TRUE) * last_pain_effort)

/// Sprite intensity for the owner's pain map. Reading it must never load the limb.
/obj/item/organ/external/proc/pain_doll_level(sensitivity, field_profile)
	if(!sensitivity || !can_signal_pain())
		return 0
	var/pain
	if(field_profile)
		pain = current_wound_pain()
	else
		// Other humanoids still use this local stimulus in handle_pain().
		pain = get_damage()
	pain *= sensitivity
	if(pain >= PAIN_BLACKOUT_THRESHOLD)
		return 5
	if(pain >= PAIN_COLLAPSE_THRESHOLD)
		return 4
	if(pain >= PAIN_SLOWDOWN_THRESHOLD)
		return 3
	if(pain >= 12)
		return 2
	return pain > 0

/mob/living/carbon/human/pain_sensitivity(reduction = shock_reduction())
	return ..() * (1 + pain_sensitization)

/mob/living/carbon/human/proc/voice_field_pain(intensity, reinjury = FALSE)
	if(intensity < (reinjury ? PAIN_COLLAPSE_THRESHOLD : PAIN_ADRENALINE_THRESHOLD))
		return FALSE
	if(reinjury ? !COOLDOWN_FINISHED(src, pain_scream) : !COOLDOWN_FINISHED(src, pain_voice))
		return FALSE
	if(stat != CONSCIOUS || !has_pain() || HAS_TRAIT(src, TRAIT_STASIS) || HAS_TRAIT(src, TRAIT_GODMODE) || !field_respiratory_rate())
		return FALSE
	var/reaction = intensity >= PAIN_BLACKOUT_THRESHOLD ? "moan" : "groan"
	if(reinjury)
		reaction = "scream"
		COOLDOWN_START(src, pain_scream, 5 SECONDS)
	COOLDOWN_START(src, pain_voice, 16 SECONDS)
	return emote(IsVocal() ? reaction : "wince")

/mob/living/carbon/human/shock_reduction()
	. = ..()
	var/adrenaline = reagents?.get_reagent_amount(/datum/reagent/medicine/adrenaline)
	if(adrenaline > 0 && uses_field_trauma())
		// Adrenaline attenuates the pain left after medication. A mild analgesic
		// plus the stress response must not become complete anaesthesia.
		. += min(30, adrenaline * 8) * clamp(1 - . / MIN_SHOCK_REDUCTION, 0, 1)

/mob/living/carbon/human/proc/refresh_field_analgesia()
	if(QDELETED(src) || stat == DEAD || !uses_field_trauma())
		return
	update_pain_impairment(total_wound_pain())
	if(!systemic_pain)
		pain_exposure = 0
	if(healthdoll)
		update_pain_doll()

/mob/living/carbon/human/proc/total_wound_pain()
	var/summed = 0
	var/worst = 0
	for(var/obj/item/organ/external/part as anything in bodyparts)
		if(!length(part.field_wounds) && !part.has_fracture() && !length(part.embedded_objects))
			continue
		var/pain = part.current_wound_pain()
		summed += pain
		worst = max(worst, pain)
	return min(150, worst * 1.25 + (summed - worst) * 1.1)

/// Injuries impair movement immediately. Only the physiology tick advances hormone release or fainting.
/mob/living/carbon/human/proc/update_pain_impairment(raw_pain)
	var/previous = systemic_pain
	systemic_pain = min(150, raw_pain * pain_sensitivity())
	if(client && round(previous) != round(systemic_pain))
		update_damage_hud()
	if(systemic_pain > PAIN_SLOWDOWN_THRESHOLD && !HAS_TRAIT(src, TRAIT_IGNOREDAMAGESLOWDOWN))
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/wound_pain/systemic, multiplicative_slowdown = (systemic_pain - PAIN_SLOWDOWN_THRESHOLD) / 18)
	else
		remove_movespeed_modifier(/datum/movespeed_modifier/wound_pain/systemic)

/mob/living/carbon/human/proc/process_systemic_pain(raw_pain, seconds)
	if(!raw_pain && !systemic_pain && !pain_sensitization && !pain_exposure && !pain_blackout && !pain_faint_recovery && adrenaline_reserve >= initial(adrenaline_reserve))
		return FALSE
	var/stimulus = raw_pain * pain_sensitivity()
	if(stimulus > 20)
		pain_sensitization = min(0.4, pain_sensitization + seconds * clamp((stimulus - 20) / 2500, 0, 0.025))
	else
		pain_sensitization = max(0, pain_sensitization - seconds * 0.05)
	var/adrenaline = reagents.get_reagent_amount(/datum/reagent/medicine/adrenaline)
	if(raw_pain * pain_sensitivity() >= PAIN_ADRENALINE_THRESHOLD && adrenaline < ENDOGENOUS_ADRENALINE_LIMIT && adrenaline_reserve > 0 && !undergoing_cardiac_arrest())
		var/release = min(adrenaline_reserve, ENDOGENOUS_ADRENALINE_LIMIT - adrenaline, seconds * 0.35)
		reagents.add_reagent(/datum/reagent/medicine/adrenaline, release, reagtemp = bodytemperature)
		var/absorbed = max(0, reagents.get_reagent_amount(/datum/reagent/medicine/adrenaline) - adrenaline)
		adrenaline_reserve = max(0, adrenaline_reserve - absorbed)
	else if(adrenaline_reserve < initial(adrenaline_reserve) && raw_pain < PAIN_SLOWDOWN_THRESHOLD && oxygen_delivery() >= 0.6)
		adrenaline_reserve = min(initial(adrenaline_reserve), adrenaline_reserve + seconds * 0.04)

	update_pain_impairment(raw_pain)
	voice_field_pain(systemic_pain)

	if(pain_blackout > 0)
		pain_blackout = max(0, pain_blackout - seconds)
		if(!pain_blackout)
			pain_faint_recovery = 20
			return TRUE
		return FALSE

	pain_faint_recovery = max(0, pain_faint_recovery - seconds)
	if(systemic_pain < PAIN_COLLAPSE_THRESHOLD || stat != CONSCIOUS || pain_faint_recovery)
		pain_exposure = max(0, pain_exposure - seconds * 2)
		return FALSE
	var/old_exposure = pain_exposure
	pain_exposure = min(18, pain_exposure + seconds * clamp((systemic_pain - 40) / 28, 0, 3))
	if(old_exposure < 6 && pain_exposure >= 6 && body_position == STANDING_UP && !buckled)
		to_chat(src, span_userdanger("Боль подкашивает ноги!"))
		Knockdown(4 SECONDS)
	if(systemic_pain >= PAIN_BLACKOUT_THRESHOLD && pain_exposure >= 16)
		to_chat(src, span_userdanger("Боль захлёстывает вас, сознание меркнет."))
		pain_blackout = 6
		pain_exposure = 0
		return TRUE
	return FALSE

/mob/living/carbon/human/proc/most_painful_limb(list/zones)
	var/obj/item/organ/external/worst
	var/highest = 0
	for(var/zone in zones)
		var/obj/item/organ/external/limb = bodyparts_by_name[zone]
		var/pain = limb?.wound_pain(TRUE)
		if(pain > highest)
			highest = pain
			worst = limb
	return worst

/mob/living/carbon/human/proc/load_pain(obj/item/organ/external/limb, effort = 1, notify = FALSE)
	if(!limb || stat != CONSCIOUS || HAS_TRAIT(src, TRAIT_STASIS) || HAS_TRAIT(src, TRAIT_GODMODE))
		return 0
	var/pain = min(100, limb.wound_pain(TRUE) * effort * pain_sensitivity())
	if(notify && pain > 0)
		limb.last_pain_effort = effort
		COOLDOWN_START(limb, recent_pain_load, LIMB_LOAD_DURATION)
		voice_field_pain(pain)
	if(notify && pain >= 12 && COOLDOWN_FINISHED(src, load_pain_message))
		var/message = pain >= 40 ? "При нагрузке [limb.declent_ru_base(ACCUSATIVE)] пронзает резкая боль!" : "При движении ноет [limb.declent_ru_base(NOMINATIVE)]."
		custom_pain(message)
		COOLDOWN_START(src, load_pain_message, 10 SECONDS)
	return pain

/mob/living/carbon/human/proc/working_hand_pain(notify = FALSE)
	var/static/list/left = list(BODY_ZONE_L_ARM, BODY_ZONE_PRECISE_L_HAND)
	var/static/list/right = list(BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_R_HAND)
	return load_pain(most_painful_limb(hand == ACTIVE_HAND_LEFT ? left : right), notify = notify)

/mob/living/carbon/human/proc/pain_work_penalty(notify = FALSE)
	var/pain = max(working_hand_pain(notify), max(0, systemic_pain - 30) / 1.4)
	return pain / 100 + max(0, pain - 40) / 50

/mob/living/carbon/human/get_actionspeed_by_category(category)
	. = ..()
	if((category & DA_CAT_TOOL) && (uses_field_trauma() || uses_machine_trauma()) && !ismecha(loc))
		return field_work_delay(.)

/// Physical impairment from a broken bone persists under analgesia. Only the working side is loaded.
/mob/living/carbon/human/proc/field_work_delay(base_delay)
	var/left = hand == ACTIVE_HAND_LEFT
	var/obj/item/organ/external/arm = get_organ(left ? BODY_ZONE_L_ARM : BODY_ZONE_R_ARM)
	var/obj/item/organ/external/palm = get_organ(left ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
	if(!HAS_TRAIT(src, TRAIT_IGNORE_FRACTURE))
		if(arm?.has_fracture() && !arm.is_splinted())
			base_delay += arm.fracture.workspeed_mod
		if(palm?.has_fracture() && !palm.is_splinted())
			base_delay += palm.fracture.workspeed_mod
	var/obj/item/organ/internal/brain/brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
	var/drive_penalty = max(arm?.prosthetic_drive_load(), palm?.prosthetic_drive_load())
	if(uses_machine_trauma())
		drive_penalty = max(drive_penalty, ipc_drive_penalty())
	return base_delay * (1 + drive_penalty + pain_work_penalty() + min(0.3, brain?.concussion_remaining / 200))

/// Only physical actions with a recovery delay load the active hand. Looking and changing hands stay available.
/mob/living/carbon/human/changeNext_move(num)
	if(num > 0 && uses_field_trauma() && !ismecha(loc) && !HAS_TRAIT(src, TRAIT_HANDS_BLOCKED))
		num *= 1 + pain_work_penalty(TRUE)
	return ..(num)

/datum/movespeed_modifier/wound_pain
	variable = TRUE
	blacklisted_movetypes = (FLYING | FLOATING)

/datum/movespeed_modifier/wound_pain/systemic
	blacklisted_movetypes = NONE

/mob/living/carbon/human/proc/update_field_gait(taking_step = FALSE)
	var/weightbearing = stat == CONSCIOUS && body_position == STANDING_UP && !buckled && !throwing && !pulledby && !(movement_type & (FLYING | FLOATING)) && has_gravity()
	var/at_rest = !taking_step && world.time - last_weightbearing_step >= LIMB_LOAD_DURATION
	if(!weightbearing || at_rest || HAS_TRAIT(src, TRAIT_STASIS) || (HAS_TRAIT(src, TRAIT_IGNOREDAMAGESLOWDOWN) && !uses_machine_trauma()))
		last_weightbearing_step = -1
		remove_movespeed_modifier(/datum/movespeed_modifier/wound_pain)
		return
	var/static/list/legs = list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
	if(taking_step && m_intent == MOVE_INTENT_RUN && COOLDOWN_FINISHED(src, concussion_dizziness))
		var/obj/item/organ/internal/brain/brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
		if(brain?.concussion_remaining > 0)
			to_chat(src, span_warning("От бега снова закружилась голова."))
			EyeBlurry(2 SECONDS)
			COOLDOWN_START(src, concussion_dizziness, 15 SECONDS)
	var/effort = m_intent == MOVE_INTENT_RUN ? 1.25 : 0.75
	if(get_crutches())
		effort *= 0.55
	var/pain = load_pain(most_painful_limb(legs), effort, taking_step)
	var/drive_penalty = 0
	for(var/foot_zone in list(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT))
		var/obj/item/organ/external/foot = bodyparts_by_name[foot_zone]
		if(foot?.is_usable())
			drive_penalty = max(drive_penalty, foot.prosthetic_drive_load(), foot.parent?.prosthetic_drive_load())
	if(uses_machine_trauma())
		drive_penalty = max(drive_penalty, ipc_drive_penalty())
	drive_penalty *= effort
	if(pain >= 6 || drive_penalty)
		if(taking_step)
			var/repeated_step = last_weightbearing_step >= 0 && world.time - last_weightbearing_step < LIMB_LOAD_DURATION
			last_weightbearing_step = world.time
			if(repeated_step && m_intent == MOVE_INTENT_RUN && pain >= PAIN_COLLAPSE_THRESHOLD && COOLDOWN_FINISHED(src, pain_stumble))
				to_chat(src, span_userdanger("Вы пытаетесь бежать, но больная нога подламывается!"))
				COOLDOWN_START(src, pain_stumble, 12 SECONDS)
				Knockdown(2 SECONDS)
		// Whole-body pain already slows every step. Add only the extra cost of loading this leg.
		var/datum/movespeed_modifier/systemic = has_movespeed_modifier(/datum/movespeed_modifier/wound_pain/systemic)
		var/stride_penalty = max(drive_penalty, pain / 45 - systemic?.multiplicative_slowdown)
		if(stride_penalty > 0)
			add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/wound_pain, multiplicative_slowdown = stride_penalty)
		else
			remove_movespeed_modifier(/datum/movespeed_modifier/wound_pain)
	else
		last_weightbearing_step = -1
		remove_movespeed_modifier(/datum/movespeed_modifier/wound_pain)

/mob/living/carbon/human/proc/set_presyncope(stage)
	if(stage == presyncope_stage)
		return
	var/previous = presyncope_stage
	presyncope_stage = stage
	if(!stage)
		if(stat == CONSCIOUS)
			to_chat(src, span_notice("Зрение проясняется, дурнота отступает."))
		return
	if(stage == 2)
		to_chat(src, span_userdanger("Зрение застилает белая пелена, звуки отдаляются. Кажется, вы вот-вот потеряете сознание!"))
	else if(!previous)
		to_chat(src, span_warning("Кружится голова, по краям белеет в глазах."))

/mob/living/carbon/human/proc/update_field_oxygen_overlay(delivery)
	var/severity = clamp(CEILING((0.65 - delivery) / 0.65 * 7, 1), 0, 7)
	if(stat == CONSCIOUS && severity)
		overlay_fullscreen("presyncope", /atom/movable/screen/fullscreen/oxy/hypoperfusion, severity)
	else
		clear_fullscreen("presyncope")

/mob/living/carbon/human/proc/field_heartbeat_interval()
	var/rate = field_heart_rate()
	if(!rate || (rate >= 60 && rate <= 100))
		return 0
	var/slowdown = istype(buckled, /obj/structure/bed/medical_stasis) ? MEDICAL_STASIS_FACTOR : 1
	return max(world.tick_lag, slowdown * (1 MINUTES) / rate)

/mob/living/carbon/human/proc/field_brain_dead()
	var/obj/item/organ/internal/brain/brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
	return !brain || brain.is_dead() || brain.damage >= 120

/// Five HUD bands describe the most compromised vital function. Limb pain has its own doll.
/mob/living/carbon/human/proc/field_condition_band()
	var/rate = field_electrical_rate()
	var/flow = effective_blood_flow(rate)
	var/reserve = min(oxygen_delivery(flow), field_perfusion_pressure(flow), 1 - getBrainLoss() / 120, 1 - metabolic_acid_load)
	if(!HAS_TRAIT(src, TRAIT_NO_BREATH))
		reserve = min(reserve, field_ventilation(), field_organ_function(INTERNAL_ORGAN_LUNGS))
	if(reserve < 0.30)
		return 4
	if(reserve < 0.55 || stat == UNCONSCIOUS)
		return 3
	if(reserve < 0.75)
		return 2
	if(reserve < 0.90 || field_heart_rate(electrical_rate = rate) > 110 || field_respiratory_rate() > 20)
		return 1
	return 0

/mob/living/carbon/human/proc/field_condition_text(band = null)
	if(HAS_TRAIT(src, TRAIT_FAKEDEATH))
		return "Признаки жизни отсутствуют"
	if(field_brain_dead())
		return "Смерть мозга"
	if(stat == DEAD || undergoing_cardiac_arrest())
		return "Остановка кровообращения"
	var/static/list/labels = list("Стабильное состояние", "Компенсированная нагрузка", "Нарушение жизненных функций", "Тяжёлое состояние", "Критическое состояние")
	return labels[(isnull(band) ? field_condition_band() : band) + 1]

/mob/living/carbon/human/proc/sync_field_arrest()
	var/arrest = undergoing_cardiac_arrest()
	if(field_arrest_visible == arrest)
		return
	field_arrest_visible = arrest
	update_unconscious_overlay()
	SEND_SIGNAL(src, COMSIG_HUMAN_SURFACE_CHANGED)
	if(arrest && field_beat_timer)
		deltimer(field_beat_timer)
		field_beat_timer = null
		SEND_SOUND(src, sound(null, channel = CHANNEL_HEARTBEAT))
	if(arrest && stat != DEAD && deathgasp_on_death && !HAS_TRAIT(src, TRAIT_NO_BREATH))
		INVOKE_ASYNC(src, PROC_REF(emote), "deathgasp")
	med_hud_set_health()
	med_hud_set_status()
	update_health_hud()

/mob/living/carbon/human/proc/play_field_heartbeat()
	field_beat_timer = null
	if(!client || !(client.prefs.sound & SOUND_HEARTBEAT) || stat == DEAD || !uses_field_trauma() || HAS_TRAIT(src, TRAIT_STASIS))
		return
	var/interval = field_heartbeat_interval()
	if(!interval)
		return
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	SEND_SOUND(src, sound(heart.is_robotic() ? 'sound/effects/electheart.ogg' : 'sound/effects/singlebeat.ogg', channel = CHANNEL_HEARTBEAT, volume = 45))
	field_beat_timer = addtimer(CALLBACK(src, PROC_REF(play_field_heartbeat)), interval, TIMER_STOPPABLE)

/mob/living/carbon/human/proc/clear_field_symptoms()
	hemorrhage_tachycardia = 0
	cardiac_warning_stage = 0
	if(field_beat_timer)
		deltimer(field_beat_timer)
		field_beat_timer = null
	pain_sensitization = 0
	COOLDOWN_RESET(src, pain_voice)
	COOLDOWN_RESET(src, pain_scream)
	COOLDOWN_RESET(src, laboured_breath)
	systemic_pain = 0
	pain_exposure = 0
	pain_blackout = 0
	pain_faint_recovery = 0
	remove_movespeed_modifier(/datum/movespeed_modifier/wound_pain/systemic)
	presyncope_stage = 0
	clear_fullscreen("presyncope", FALSE)
	last_weightbearing_step = -1
	remove_movespeed_modifier(/datum/movespeed_modifier/wound_pain)
	COOLDOWN_RESET(src, load_pain_message)
	COOLDOWN_RESET(src, pain_stumble)
	COOLDOWN_RESET(src, concussion_dizziness)

/// Swelling can reduce local brain perfusion even with an intact pump and lungs.
/obj/item/organ/internal/brain/proc/advance_cerebral_swelling(seconds)
	if(intracranial_blood)
		var/obj/item/organ/external/head = owner?.get_organ(BODY_ZONE_HEAD)
		if(!head?.has_internal_bleeding())
			intracranial_blood = max(0, intracranial_blood - 0.025 * seconds)
	if(!cerebral_contusion && !cerebral_swelling)
		return
	cerebral_swelling += clamp(cerebral_contusion - cerebral_swelling, -0.001 * seconds, 0.018 * seconds)
	cerebral_contusion = max(0, cerebral_contusion - 0.0006 * seconds)

/obj/item/organ/internal/brain/proc/concuss(impact)
	if(impact < 12 || is_dead() || is_robotic() || !ishuman(owner) || owner.stat == DEAD)
		return
	var/mob/living/carbon/human/patient = owner
	var/repeated = concussion_remaining >= 15
	concussion_remaining = min(120, concussion_remaining + impact * 1.5)
	if(impact >= 30 || (repeated && impact >= 18))
		concussion_blackout = max(concussion_blackout, clamp(round(impact / 6), 3, 8))
	if(patient.stat == CONSCIOUS)
		to_chat(patient, span_warning("В голове звенит, на мгновение теряется ориентация."))
		patient.EyeBlurry(3 SECONDS)
	if(concussion_blackout)
		patient.update_stat("concussion")

/obj/item/organ/internal/brain/proc/recover_concussion(seconds, adequate_delivery)
	if(concussion_remaining <= 0 || !adequate_delivery)
		return FALSE
	var/was_out = concussion_blackout > 0
	concussion_blackout = max(0, concussion_blackout - seconds)
	concussion_remaining = max(0, concussion_remaining - seconds * (owner.body_position == LYING_DOWN ? 1 : 0.5))
	if(was_out && !concussion_blackout)
		return TRUE
	if(!concussion_remaining && owner.stat == CONSCIOUS)
		to_chat(owner, span_notice("Голова прояснилась."))
	return FALSE

/obj/item/organ/internal/brain
	/// Follows the treated brain through transplantation. Surgery uses real time, including on a stasis bed.
	var/hypoxia_protected_until = 0

/// A dead brain cannot be repaired as an ordinary internal organ, even after extraction.
/obj/item/organ/internal/brain/proc/requires_neural_repair()
	return !is_robotic() && (is_dead() || damage >= 120)

/obj/item/organ/internal/brain/heal_internal_damage(amount, robo_repair = FALSE)
	if(requires_neural_repair())
		return
	return ..()

/// Preserve contusion, swelling and any other unresolved causes of brain injury.
/obj/item/organ/internal/brain/proc/reconstruct_neurons(residual_damage)
	var/old_damage = damage
	unnecrotize()
	germ_level = 0
	field_injury_remainder = 0
	damage = residual_damage
	update_damage_overlay(old_damage)

/obj/item/organ/internal/brain/rejuvenate()
	hypoxia_protected_until = 0
	intracranial_blood = 0
	concussion_remaining = 0
	concussion_blackout = 0
	cerebral_contusion = 0
	cerebral_swelling = 0
	return ..()

#undef PAIN_SLOWDOWN_THRESHOLD
#undef PAIN_ADRENALINE_THRESHOLD
#undef PAIN_COLLAPSE_THRESHOLD
#undef PAIN_BLACKOUT_THRESHOLD
#undef ENDOGENOUS_ADRENALINE_LIMIT
#undef LIMB_LOAD_DURATION
