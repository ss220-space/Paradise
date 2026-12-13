/// One injury on one external organ. Healing is time spent with sufficiently stable tissue.
/datum/field_wound
	var/name = "ушиб"
	var/doll_icon = "bruise"
	var/grade = 1
	/// Stable local site for this kind of mechanical injury, reusable once healed.
	var/site = 0
	/// Unique within the limb even when different injury types roll the same anatomical site.
	var/doll_site = 0
	var/covered = FALSE
	var/closed = FALSE
	var/cauterized = FALSE
	/// An open surgical track is kept accessible until the edges are closed.
	var/operating = FALSE
	var/clamped = FALSE
	var/clotted = FALSE
	var/clot_seconds = 0
	var/recovery = 0
	/// Extra seconds of healing already paid for by treatment. Spent on the physiology clock.
	var/treatment_seconds = 0
	/// Only allocated while this injury actually carries a local drug.
	var/datum/reagents/wound/reagents
	var/healing_time
	/// Estimate for older numeric damage readers and healing calls.
	var/initial_estimate
	/// Very small exposures affect only a fraction of a superficial wound.
	var/extent = 1
	var/rest_pain = 4
	var/load_factor = 2
	var/open_rate = 0
	/// How much of the chest wall this injury prevents from moving at full depth.
	var/chest_restriction = 0

/datum/field_wound/cut
	name = "порез"
	doll_icon = "cut"
	rest_pain = 8
	load_factor = 1.8
	open_rate = 1.5

/datum/field_wound/puncture
	name = "проникающая рана"
	doll_icon = "puncture"
	rest_pain = 6
	load_factor = 1.8
	open_rate = 1
	/// Air that can enter the pleura through this particular open chest wound.
	var/external_air_leak = 0

/datum/field_wound/burn
	name = "ожог"
	doll_icon = "burn"
	rest_pain = 11.5
	load_factor = 1.5
	/// Percentage of the body's surface occupied by this patch.
	var/surface = 0

/datum/field_wound/New(impact)
	set_severity(impact)

/datum/field_wound/Destroy()
	QDEL_NULL(reagents)
	return ..()

/datum/field_wound/proc/set_severity(impact)
	initial_estimate = impact
	grade = impact >= 35 ? 3 : (impact >= 15 ? 2 : 1)
	extent = min(1, impact / 8)
	healing_time = (grade == 1 ? 80 : (grade == 2 ? 180 : 360)) * extent
	if(impact >= 65 && !istype(src, /datum/field_wound/burn))
		grade = 4
		healing_time = 600

/datum/field_wound/proc/remaining_impact()
	return initial_estimate * (1 - recovery / healing_time)

/datum/field_wound/proc/reinjure(impact)
	set_severity(remaining_impact() + impact)
	recovery = 0
	treatment_seconds = 0
	QDEL_NULL(reagents)
	covered = FALSE
	closed = FALSE
	cauterized = FALSE
	clotted = FALSE
	clot_seconds = 0

/datum/field_wound/proc/pain(loaded)
	var/severity = grade >= 3 ? 2 * grade : grade
	var/relief = covered || closed ? 0.55 : 1
	return rest_pain * extent * severity * relief * (1 - recovery / healing_time) * (loaded ? load_factor : 1)

/datum/field_wound/proc/can_suture()
	return !closed && (istype(src, /datum/field_wound/cut) || istype(src, /datum/field_wound/puncture))

/datum/field_wound/proc/suture(by_heat = FALSE)
	cauterized = by_heat
	closed = TRUE
	covered = FALSE
	clamped = FALSE
	operating = FALSE

/datum/field_wound/proc/bleeding()
	if(operating && !clamped)
		return max(0.4, open_rate * grade * extent)
	return (covered || closed || clamped || clotted) ? 0 : open_rate * grade * extent

/datum/field_wound/proc/is_stabilized()
	return !operating && (!open_rate || covered || closed || (grade == 1 && clotted))

/datum/field_wound/burn/is_stabilized()
	return !operating && (grade == 1 || covered)

/datum/field_wound/proc/can_heal_unaided()
	return grade == 1 && is_stabilized()

/datum/field_wound/proc/has_treatment()
	return !!reagents || (treatment_seconds > 0 && is_stabilized())

/datum/field_wound/proc/describe(obj/item/organ/external/part)
	var/list/signs = list()
	if(istype(src, /datum/field_wound/puncture))
		var/fragments = 0
		for(var/obj/item/embedded/lodged_bullet/bullet in part.embedded_objects)
			if(bullet.wound_channel?.resolve() == src)
				fragments++
		if(fragments)
			signs += fragments == 1 ? "пуля внутри" : "фрагментов внутри — [fragments]"
	if(closed)
		signs += cauterized ? "края прижжены" : "края сведены швами"
	if(covered)
		signs += "под повязкой"
	if(bleeding())
		signs += "кровоточит"
	else if(open_rate && clotted && !covered && !closed)
		signs += "сгусток"
	if(recovery >= healing_time / 2)
		signs += "видны следы заживления"
	var/static/list/severities = list("лёгкая", "умеренная", "тяжёлая", "крайне тяжёлая")
	var/injury_name = name
	if(type == /datum/field_wound && grade >= 3)
		injury_name = grade == 3 ? "глубокий ушиб" : "размозжение тканей"
	return "[injury_name] ([severities[grade]] степень[length(signs) ? ", [signs.Join(", ")]" : ""])"

/datum/field_wound/burn/describe(obj/item/organ/external/part)
	var/depth = grade == 1 ? "I степени, поверхностный" : (grade == 2 ? "II степени, частичный" : "III степени, полнослойный")
	return "ожог [depth], около [round(surface, 0.1)]% поверхности тела[covered ? ", под повязкой" : ""][recovery > 0 ? ", частично зажил" : ""]"

/obj/item/organ/external/proc/clear_field_wounds()
	field_incision = null
	COOLDOWN_RESET(src, recent_pain_load)
	QDEL_LIST(field_wounds)
	update_wound_disability()
	field_wounds_initialized = FALSE

/obj/item/organ/external/proc/export_field_wounds()
	if(!field_wounds_initialized)
		return
	// Preserve open bleeding without promoting multiple small wounds to a ruptured artery.
	bleeding_amount = max(bleeding_amount, min(max_bleeding_amount, surface_bleeding()))
	clear_field_wounds()

/// Scale ordinary soft-tissue sources only. Arterial loss and open fractures
/// have separate rates, so neither receives this reduction.
/obj/item/organ/external/proc/field_wound_bleed_factor()
	if(owner && HAS_TRAIT(owner, TRAIT_NO_BLOOD))
		return 0
	return (limb_body_flag & (ARMS|LEGS|HANDS|FEET)) ? 0.65 : 1

/// A transferred wound bleeds according to the body now supplying the limb.
/obj/item/organ/external/proc/sync_field_wound_bleeding()
	var/factor = field_wound_bleed_factor()
	for(var/datum/field_wound/wound as anything in field_wounds)
		wound.open_rate = initial(wound.open_rate) * factor
	if(!factor)
		bleeding_amount = 0
		status &= ~ORGAN_INT_BLEED

/obj/item/organ/external/proc/body_surface_share()
	switch(limb_zone)
		if(BODY_ZONE_CHEST)
			return 24
		if(BODY_ZONE_PRECISE_GROIN)
			return 13
		if(BODY_ZONE_HEAD)
			return 9
		if(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
			return 15
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
			return 7
		if(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
			return 3
		if(BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
			return 2
	return 1

/obj/item/organ/external/proc/add_field_wound(wound_type, impact, focused_heat = FALSE)
	if(wound_type == /datum/field_wound/burn)
		var/datum/field_wound/burn/burn = locate() in field_wounds
		var/remaining_surface = 0
		if(burn)
			// Only unhealed tissue contributes to a repeat exposure in the same zone.
			remaining_surface = burn.surface * (1 - burn.recovery / burn.healing_time)
			burn.reinjure(impact)
		else
			burn = new(impact)
			burn.doll_site = free_doll_site(1)
			LAZYADD(field_wounds, burn)
		// A focused beam can deepen a burn while affecting less of the chest wall than broad heat.
		var/part_surface = body_surface_share()
		var/new_surface = part_surface * impact / max(1, max_damage) * (focused_heat ? 0.4 : 1)
		burn.surface = min(part_surface, remaining_surface + new_surface)
		if(limb_zone == BODY_ZONE_CHEST)
			burn.chest_restriction = burn.surface / body_surface_share() * (burn.grade == 3 ? 1 : 0.25)
		update_wound_disability()
		return burn
	var/site = rand(1, (limb_body_flag & (HANDS|FEET)) ? 2 : 3)
	var/datum/field_wound/wound
	for(var/datum/field_wound/existing as anything in field_wounds)
		if(existing.type == wound_type && existing.site == site)
			wound = existing
			break
	if(wound)
		wound.reinjure(impact)
	else
		wound = new wound_type(impact)
		wound.site = site
		wound.doll_site = free_doll_site(site)
		LAZYADD(field_wounds, wound)
	wound.open_rate = initial(wound.open_rate) * field_wound_bleed_factor()
	update_wound_disability()
	return wound

/obj/item/organ/external/proc/chest_ventilation()
	var/restriction = 0
	for(var/datum/field_wound/wound as anything in field_wounds)
		var/remaining = 1 - wound.recovery / wound.healing_time
		restriction += wound.chest_restriction * remaining * (wound.covered || wound.closed ? 0.55 : 1)
	// Small isolated wounds leave enough reserve for a full breath.
	return 1 - 0.85 * clamp((restriction - 0.30) / 0.70, 0, 1)

/obj/item/organ/external/proc/wound_prevents_use()
	if(disabling_wound_type)
		return TRUE
	if(!owner || !(limb_body_flag & (HANDS|FEET)))
		return FALSE
	var/obj/item/organ/external/proximal = owner.bodyparts_by_name[parent_organ_zone]
	return proximal?.disabling_wound_type

/mob/living/carbon/human/put_in_hand_check(obj/item/item, hand_id)
	if(!..())
		return FALSE
	var/obj/item/organ/external/hand_part = get_organ(hand_id == ITEM_SLOT_HAND_LEFT ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
	return !hand_part?.wound_prevents_use()

/obj/item/organ/external/proc/get_disabling_wound_type()
	if(!(limb_body_flag & (ARMS|HANDS|LEGS|FEET|WING)))
		return
	if(is_field_prosthesis())
		if(!COOLDOWN_FINISHED(src, drive_reboot))
			return "drive reboot"
		return brute_dam + burn_dam >= max_damage * PROSTHETIC_FAILURE ? "prosthetic drive" : null
	if(owner?.uses_crystal_trauma())
		return crystal_crack_level() == 5 ? "crystal fracture" : null
	if(limb_ischemia >= 120)
		return "limb ischemia"
	for(var/datum/field_wound/wound as anything in field_wounds)
		if(wound.recovery < wound.healing_time / 2 && (wound.grade == 4 || (istype(wound, /datum/field_wound/burn) && wound.grade == 3)))
			return wound.type

/// A hand or foot contributes to its owner's usable limb count once, even if both segments are damaged.
/obj/item/organ/external/proc/update_wound_disability()
	var/cause = get_disabling_wound_type()
	if(cause == disabling_wound_type)
		return
	if(!owner || (limb_body_flag & WING))
		disabling_wound_type = cause
		return
	var/obj/item/organ/external/distal = src
	if(limb_body_flag & (ARMS|LEGS))
		distal = owner.get_affecting_limb_bodypart(src)
	var/was_usable = distal?.is_usable()
	disabling_wound_type = cause
	if(!distal || distal.owner != owner || was_usable == distal.is_usable())
		return
	var/change = was_usable ? -1 : 1
	if(distal.limb_body_flag & HANDS)
		if(cause)
			var/obj/item/organ/internal/cyberimp/arm/device = owner.get_organ_slot(distal.limb_zone == BODY_ZONE_PRECISE_L_HAND ? INTERNAL_ORGAN_L_ARM_DEVICE : INTERNAL_ORGAN_R_ARM_DEVICE)
			if(istype(device))
				device.Retract(TRUE)
			owner.drop_item_ground(distal.limb_zone == BODY_ZONE_PRECISE_L_HAND ? owner.l_hand : owner.r_hand, force = TRUE)
		owner.set_usable_hands(owner.usable_hands + change, hand_index = distal.limb_zone)
	else
		owner.set_usable_legs(owner.usable_legs + change)
	if(owner.stat == CONSCIOUS)
		to_chat(owner, span_warning("[capitalize(distal.declent_ru_base(NOMINATIVE))] [cause ? "перестаёт слушаться" : "снова слушается"]."))

/// Import existing damage once, e.g. when a previously injured limb enters the human profile.
/obj/item/organ/external/proc/import_field_wounds()
	if(field_wounds_initialized)
		return
	if(owner)
		owner.using_field_wounds = TRUE
	field_wounds_initialized = TRUE
	if(brute_dam > 0)
		add_field_wound(/datum/field_wound, brute_dam)
	if(burn_dam > 0)
		add_field_wound(/datum/field_wound/burn, burn_dam)

/obj/item/organ/external/proc/refresh_wound_estimates()
	brute_dam = 0
	burn_dam = 0
	for(var/datum/field_wound/wound as anything in field_wounds)
		var/remaining = wound.remaining_impact()
		if(istype(wound, /datum/field_wound/burn))
			burn_dam += remaining
		else
			brute_dam += remaining
	brute_dam = round(brute_dam, DAMAGE_PRECISION)
	burn_dam = round(burn_dam, DAMAGE_PRECISION)

/obj/item/organ/external/proc/surface_bleeding()
	. = (has_arterial_bleeding() && vessel_clamp(TRUE)) ? 0 : bleeding_amount
	for(var/datum/field_wound/wound as anything in field_wounds)
		. += wound.bleeding()

/// Sites share the same local tissue. Stabilizing one site only reduces its own contribution.
/obj/item/organ/external/proc/field_tissue_disruption()
	var/disruption = 0
	for(var/datum/field_wound/wound as anything in field_wounds)
		var/stabilized = wound.closed || wound.covered
		disruption += wound.remaining_impact() * (stabilized ? 0.60 : 1)
	return disruption / max(1, max_damage)

/obj/item/organ/external/proc/exposed_burn_surface()
	. = 0
	for(var/datum/field_wound/burn/burn in field_wounds)
		if(!burn.covered)
			. += burn.surface * (1 - burn.recovery / burn.healing_time) * (burn.grade == 1 ? 0.2 : 1)
	return min(body_surface_share(), .)

/// A local pulse or elapsed biological time advances only wounds that are ready to heal.
/obj/item/organ/external/proc/advance_field_wounds(seconds = 0, clotting = 1, cryo_pulse = FALSE, recovery_rate = 1, regenerate_brute = 0, regenerate_burn = 0)
	var/changed = FALSE
	for(var/index = length(field_wounds), index >= 1, index--)
		var/datum/field_wound/wound = field_wounds[index]
		if(cryo_pulse && !wound.covered && !wound.closed)
			continue
		var/healing_seconds = seconds
		if(wound.operating)
			continue
		if(seconds && clotting && wound.bleeding() && wound.grade == 1 && !owner?.reagents?.has_reagent(/datum/reagent/heparin))
			wound.clot_seconds += seconds * clotting
			if(wound.clot_seconds >= 120)
				wound.clotted = TRUE
				if(owner)
					SEND_SIGNAL(owner, COMSIG_HUMAN_SURFACE_CHANGED)
				healing_seconds = (wound.clot_seconds - 120) / clotting
		var/is_burn = istype(wound, /datum/field_wound/burn)
		var/regen_fraction = is_burn ? regenerate_burn : regenerate_brute
		// Cryoxadone provides its own treatment. A dry dressing alone only stabilizes a deep wound.
		var/topical = 0
		if(wound.reagents && seconds && recovery_rate && !cryo_pulse && accepts_tissue_treatment())
			topical = wound.metabolize_topicals(seconds * recovery_rate)
			if(!wound.reagents && owner && topical + wound.recovery + 0.001 < wound.healing_time)
				SEND_SIGNAL(owner, COMSIG_HUMAN_SURFACE_CHANGED)
		var/missing = wound.healing_time - wound.recovery
		var/passive = cryo_pulse || (!tourniquet && wound.can_heal_unaided())
		var/advance = max(topical, passive ? healing_seconds * recovery_rate : 0) + regen_fraction * missing
		// Systemic medicine is a finite, independent course. Never spend it on a device pulse.
		if(wound.treatment_seconds && healing_seconds && !cryo_pulse && wound.is_stabilized() && accepts_tissue_treatment())
			var/bonus = min(wound.treatment_seconds, 3 * healing_seconds * recovery_rate)
			wound.treatment_seconds -= bonus
			advance += bonus
		if(advance <= 0)
			continue
		changed = TRUE
		apply_wound_recovery(wound, advance)
	if(changed)
		update_wound_disability()
		refresh_wound_estimates()
	return changed

/obj/item/organ/external/proc/apply_wound_recovery(datum/field_wound/wound, advance)
	wound.recovery += advance
	if(wound.recovery + 0.001 < wound.healing_time)
		return
	LAZYREMOVE(field_wounds, wound)
	qdel(wound)
	if(owner)
		SEND_SIGNAL(owner, COMSIG_HUMAN_SURFACE_CHANGED)

/// A stimulator spends medicine already present at the selected site. It cannot
/// advance natural healing, clotting, systemic drug effects or fracture repair.
/obj/item/organ/external/proc/stimulate_topicals(seconds, datum/field_wound/selected)
	if(seconds <= 0 || !can_stimulate_topicals(selected))
		return FALSE
	var/effective_seconds = seconds * owner.wound_recovery_rate()
	if(istype(owner.buckled, /obj/structure/bed/medical_stasis))
		effective_seconds /= MEDICAL_STASIS_FACTOR
	if(effective_seconds <= 0)
		return FALSE
	var/changed = FALSE
	for(var/index = length(field_wounds), index >= 1, index--)
		var/datum/field_wound/wound = field_wounds[index]
		if((selected && selected != wound) || wound.operating || !wound.reagents)
			continue
		var/advance = wound.metabolize_topicals(effective_seconds)
		if(advance <= 0)
			continue
		changed = TRUE
		apply_wound_recovery(wound, advance)
		if(selected)
			break
	if(!changed)
		return FALSE
	update_wound_disability()
	refresh_wound_estimates()
	owner.updatehealth("local wound treatment")
	if(update_state())
		owner.UpdateDamageIcon()
	SEND_SIGNAL(owner, COMSIG_HUMAN_SURFACE_CHANGED)
	return TRUE

/obj/item/organ/external/proc/has_deep_field_wound()
	for(var/datum/field_wound/wound as anything in field_wounds)
		if(wound.grade >= 2 && wound.recovery < wound.healing_time / 2)
			return TRUE
	return FALSE

/obj/item/organ/external/proc/field_impact_load(impact)
	if(!owner?.uses_field_trauma() || is_robotic())
		return brute_dam + burn_dam + impact
	return has_deep_field_wound() ? impact * 1.5 : impact

/obj/item/organ/external/proc/can_stimulate_topicals(datum/field_wound/selected)
	if(!owner || !owner.uses_field_trauma() || owner.stat == DEAD || HAS_TRAIT(owner, TRAIT_STASIS) || owner.field_cryo_suppressed() || !accepts_tissue_treatment())
		return FALSE
	if(selected)
		return (selected in field_wounds) && !selected.operating && !!selected.reagents
	for(var/datum/field_wound/wound as anything in field_wounds)
		if(!wound.operating && wound.reagents)
			return TRUE
	return FALSE

/obj/item/organ/external/proc/distal_perfusion_finding()
	if(is_robotic() || (!limb_ischemia && !tourniquet))
		return
	if(is_dead())
		return "ткани нежизнеспособны"
	if(limb_ischemia >= 120)
		return "ткани холодные, активное движение утрачено"
	if(limb_ischemia >= 45)
		return "кожа холодная и бледная, чувствительность снижена"
	return tourniquet ? "периферический пульс не определяется" : "кровоснабжение восстанавливается"
