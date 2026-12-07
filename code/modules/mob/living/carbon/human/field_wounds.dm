/// One injury on one external organ. Healing is time spent with sufficiently stable tissue.
/datum/field_wound
	var/name = "ушиб"
	var/grade = 1
	/// Stable local site for this kind of mechanical injury, reusable once healed.
	var/site = 0
	var/covered = FALSE
	var/closed = FALSE
	var/clotted = FALSE
	var/clot_seconds = 0
	var/recovery = 0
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
	rest_pain = 8
	load_factor = 1.8
	open_rate = 1.5

/datum/field_wound/puncture
	name = "проникающая рана"
	rest_pain = 6
	load_factor = 1.8
	open_rate = 1

/datum/field_wound/burn
	name = "ожог"
	rest_pain = 11.5
	load_factor = 1.5
	/// Percentage of the body's surface occupied by this patch.
	var/surface = 0

/datum/field_wound/New(impact)
	set_severity(impact)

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
	covered = FALSE
	closed = FALSE
	clotted = FALSE
	clot_seconds = 0

/datum/field_wound/proc/pain(loaded)
	var/severity = grade >= 3 ? 2 * grade : grade
	var/relief = covered || closed ? 0.55 : 1
	return rest_pain * extent * severity * relief * (1 - recovery / healing_time) * (loaded ? load_factor : 1)

/datum/field_wound/proc/bleeding()
	return (covered || closed || clotted) ? 0 : open_rate * grade * extent

/datum/field_wound/proc/can_heal()
	return !open_rate || covered || closed || (grade == 1 && clotted)

/datum/field_wound/burn/can_heal()
	return grade == 1 || covered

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
		signs += "края сведены швами"
	if(covered)
		signs += "под повязкой"
	if(bleeding())
		signs += "кровоточит"
	else if(clotted && !covered && !closed)
		signs += "сгусток"
	if(recovery >= healing_time / 2)
		signs += "заживает"
	var/static/list/severities = list("лёгкая", "умеренная", "тяжёлая", "крайне тяжёлая")
	var/injury_name = name
	if(type == /datum/field_wound && grade >= 3)
		injury_name = grade == 3 ? "глубокий ушиб" : "размозжение тканей"
	return "[injury_name] ([severities[grade]] степень[length(signs) ? ", [signs.Join(", ")]" : ""])"

/datum/field_wound/burn/describe(obj/item/organ/external/part)
	var/depth = grade == 1 ? "I степени, поверхностный" : (grade == 2 ? "II степени, частичный" : "III степени, полнослойный")
	return "ожог [depth], около [round(surface, 0.1)]% поверхности тела[covered ? ", под повязкой" : ""][recovery > 0 ? ", заживает" : ""]"

/obj/item/organ/external
	var/list/datum/field_wound/field_wounds
	var/field_wounds_initialized = FALSE
	/// Cause of loss of support or grip on this segment.
	var/disabling_wound_type

/mob/living/carbon/human
	/// True while the current body has limbs managed by the field wound model.
	var/using_field_wounds = FALSE

/obj/item/organ/external/proc/clear_field_wounds()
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

/obj/item/organ/external/proc/add_field_wound(wound_type, impact)
	if(wound_type == /datum/field_wound/burn)
		var/datum/field_wound/burn/burn = locate() in field_wounds
		if(burn)
			// Only unhealed tissue contributes to a repeat exposure in the same zone.
			burn.reinjure(impact)
		else
			burn = new(impact)
			LAZYADD(field_wounds, burn)
		burn.surface = body_surface_share() * min(1, burn.initial_estimate / max(1, max_damage))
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
		LAZYADD(field_wounds, wound)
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

/// A hand or foot contributes to its owner's usable limb count once, even if both segments are burned.
/obj/item/organ/external/proc/update_wound_disability()
	if(!(limb_body_flag & (ARMS|HANDS|LEGS|FEET)))
		return
	var/cause
	for(var/datum/field_wound/wound as anything in field_wounds)
		if(wound.recovery < wound.healing_time / 2 && (wound.grade == 4 || (istype(wound, /datum/field_wound/burn) && wound.grade == 3)))
			cause = wound.type
			break
	if(cause == disabling_wound_type)
		return
	if(!owner)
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
	. = bleeding_amount
	for(var/datum/field_wound/wound as anything in field_wounds)
		. += wound.bleeding()

/obj/item/organ/external/proc/exposed_burn_surface()
	. = 0
	for(var/datum/field_wound/burn/burn in field_wounds)
		if(!burn.covered)
			. += burn.surface * (1 - burn.recovery / burn.healing_time) * (burn.grade == 1 ? 0.2 : 1)
	return min(body_surface_share(), .)

/// Compatibility healing spends its budget once on eligible tissue. Dressings use the selected wound directly.
/obj/item/organ/external/proc/advance_field_wounds(seconds = 0, brute_heal = 0, burn_heal = 0, clotting = 1)
	var/changed = FALSE
	for(var/index = length(field_wounds), index >= 1, index--)
		var/datum/field_wound/wound = field_wounds[index]
		var/healing_seconds = seconds
		if(seconds && clotting && wound.bleeding() && wound.grade == 1 && !owner?.reagents?.has_reagent(/datum/reagent/heparin))
			wound.clot_seconds += seconds * clotting
			if(wound.clot_seconds >= 120)
				wound.clotted = TRUE
				healing_seconds = (wound.clot_seconds - 120) / clotting
		if(!wound.can_heal())
			if(wound.grade != 1 || brute_heal <= 0)
				continue
			healing_seconds = 0
		var/is_burn = istype(wound, /datum/field_wound/burn)
		var/budget = is_burn ? burn_heal : brute_heal
		var/missing = wound.healing_time - wound.recovery
		var/spent = min(budget, wound.initial_estimate * missing / wound.healing_time)
		if(is_burn)
			burn_heal -= spent
		else
			brute_heal -= spent
		var/advance = healing_seconds + spent * wound.healing_time / wound.initial_estimate
		if(advance <= 0)
			continue
		changed = TRUE
		if(advance + 0.001 >= missing)
			LAZYREMOVE(field_wounds, wound)
			qdel(wound)
		else
			wound.recovery += advance
	if(changed)
		update_wound_disability()
		refresh_wound_estimates()
	return changed

/obj/item/organ/external/proc/has_deep_field_wound()
	for(var/datum/field_wound/wound as anything in field_wounds)
		if(wound.grade >= 2 && wound.recovery < wound.healing_time / 2)
			return TRUE
	return FALSE

/obj/item/organ/external/proc/field_impact_load(impact)
	if(!owner?.uses_field_trauma() || is_robotic())
		return brute_dam + burn_dam + impact
	return has_deep_field_wound() ? impact * 1.5 : impact
