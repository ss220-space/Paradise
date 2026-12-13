// The chat panel and medical windows share the same 10 × 5 atlas.
/datum/asset/simple/trauma_doll
#ifdef TRAUMA_SPRITES_HD
	assets = list("trauma-atlas.png" = 'icons/ui_icons/tgui/trauma_hd.dmi')
#else
	assets = list("trauma-atlas.png" = 'icons/ui_icons/tgui/trauma_32.dmi')
#endif

/proc/trauma_mark(list/chart, zone, symbol, description)
	if(!description)
		return
	if(!zone)
		zone = "general"
	var/list/markers = chart[zone]
	if(!markers)
		markers = list()
		chart[zone] = markers
	if(markers[symbol])
		markers[symbol] += "\n[description]"
	else
		markers[symbol] = description

/// Carbons without external organs have no per-limb data. Do not invent a location.
/mob/living/carbon/proc/external_trauma_chart()
	var/list/chart = list()
	if(getBruteLoss() > 0)
		trauma_mark(chart, "general", "bruise", "Видны следы повреждений")
	if(getFireLoss() > 0)
		trauma_mark(chart, "general", "burn", "Видны ожоги")
	return chart

/mob/living/carbon/human/external_trauma_chart()
	var/list/chart = list()
	var/field = uses_field_trauma()
	var/crystal = uses_crystal_trauma()
	for(var/zone in dna.species.has_limbs)
		var/obj/item/organ/external/part = bodyparts_by_name[zone]
		if(!part)
			trauma_mark(chart, zone, "missing", "Часть тела отсутствует")
			continue
		part.add_surface_signs(chart, field, crystal)
	return chart

/// This path is shared by self-check and close examination. Never call wound.describe()
/// here: it identifies fragments retained deep inside the wound.
/obj/item/organ/external/proc/add_surface_signs(list/chart, field, crystal)
	if(status & ORGAN_MUTATED)
		trauma_mark(chart, limb_zone, "mutation", "Неестественная форма")
	if(!properly_attached)
		trauma_mark(chart, limb_zone, "loose", "Едва держится")
	if(open && !field_incision)
		var/panel = open == ORGAN_SYNTHETIC_LOOSENED ? "Крепления отвинчены" : "Техпанель открыта"
		trauma_mark(chart, limb_zone, "incision", is_robotic() ? panel : "Открытый разрез")
	if(is_robotic())
		if(brute_dam || burn_dam)
			trauma_mark(chart, limb_zone, "plating", plating_description())
		if(open == ORGAN_SYNTHETIC_OPEN)
			for(var/obj/item/organ/internal/module as anything in internal_organs)
				if(module.is_robotic())
					trauma_mark(chart, limb_zone, "organ", module.field_repair_description())
	else if(crystal)
		var/depth = crystal_crack_level()
		if(depth)
			trauma_mark(chart, limb_zone, "crystal", depth == 5 ? "Раздроблено" : (depth >= 3 ? "Глубокие трещины" : "Мелкие трещины"))
	else if(length(field_wounds))
		var/swollen = FALSE
		for(var/datum/field_wound/wound as anything in field_wounds)
			if(wound.covered)
				chart_dressing(chart)
				continue
			var/label = wound.external_description()
			if(wound.closed && !wound.cauterized)
				trauma_mark(chart, limb_zone, "suture", "Наложены швы")
			if(wound.type == /datum/field_wound && wound.remaining_impact() >= 15)
				swollen = TRUE
			trauma_mark(chart, limb_zone, wound.doll_icon, label)
		if(swollen)
			trauma_mark(chart, limb_zone, "swelling", limb_zone == BODY_ZONE_PRECISE_GROIN ? "Живот вздут" : "Выраженная припухлость")
	else if(!field)
		if(brute_dam)
			trauma_mark(chart, limb_zone, "bruise", brute_dam >= 40 ? "Обширное повреждение тканей" : "Ушиб")
		if(burn_dam)
			trauma_mark(chart, limb_zone, "burn", burn_dam >= 40 ? "Глубокий ожог" : "Ожог")
	if(has_fracture() && fracture.is_open)
		trauma_mark(chart, limb_zone, "openbone", "Открытый перелом")
	if(is_splinted())
		trauma_mark(chart, limb_zone, "splint", "Наложена шина")
	if(bleedsuppress > 0)
		chart_dressing(chart)
	if(tourniquet?.applied_bodypart == src)
		trauma_mark(chart, limb_zone, "tourniquet", "Наложен жгут")
	if(!HAS_TRAIT(owner, TRAIT_NO_BLOOD) && SSblood.external_bleed_rate(src, field, has_assisted_pressure()) > 0)
		trauma_mark(chart, limb_zone, "bleed", has_arterial_bleeding() ? "Кровь бьёт струёй" : (has_heavy_bleeding() ? "Обильное кровотечение" : "Кровотечение"))
	for(var/obj/item/item as anything in embedded_objects)
		if(!istype(item, /obj/item/embedded/lodged_bullet))
			trauma_mark(chart, limb_zone, "foreign", "Видно инородное тело")
			break

/obj/item/organ/external/proc/chart_dressing(list/chart)
	if(!chart[limb_zone]?["dressing"])
		trauma_mark(chart, limb_zone, "dressing", "Наложена повязка")

/mob/living/carbon/human/proc/clinical_trauma_chart(clinical = TRUE)
	var/list/chart = external_trauma_chart()
	var/field = uses_field_trauma()
	for(var/obj/item/organ/external/part as anything in bodyparts)
		if(field || part.is_robotic())
			part.add_clinical_signs(chart)
		if(!part.scans_tissue(clinical))
			part.mask_tissue_findings(chart)
		// Implants have their own diagnostic interface, independent of the surrounding tissue.
		for(var/obj/item/organ/internal/organ as anything in part.internal_organs)
			if(part.is_robotic() && part.open == ORGAN_SYNTHETIC_OPEN && organ.is_robotic())
				continue
			if(clinical == TRAUMA_SCAN_FULL || organ.field_repair_needed() || organ.is_dead())
				if(clinical == TRAUMA_SCAN_ROBOTIC && !organ.is_robotic())
					trauma_mark(chart, part.limb_zone, "unknown", "Неизвестно")
				else
					trauma_mark(chart, part.limb_zone, "organ", organ.field_repair_description())
	if(clinical == TRAUMA_SCAN_FULL)
		// Standalone implants are removed through the chest and have no organ slot.
		for(var/obj/item/implant/device in src)
			if(device.implanted)
				trauma_mark(chart, BODY_ZONE_CHEST, "installed_device", "Имплант · [device.declent_ru(NOMINATIVE)]")
	if(field)
		if(clinical == TRAUMA_SCAN_ROBOTIC)
			// Only independent lesions need extra sites. Skip vital signs and symptoms
			// already accounted for by the underlying organ injury or fracture.
			var/list/findings = list()
			add_clinical_signs(findings)
			for(var/zone in findings)
				for(var/symbol in findings[zone])
					if(symbol in list("hematoma", "concussion", "pneumo", "tension", "hemo"))
						trauma_mark(chart, zone, "unknown", "Неизвестно")
		else
			add_clinical_signs(chart)
	if(uses_machine_trauma())
		add_missing_ipc_modules(chart)
	return chart

/obj/item/organ/external/proc/scans_tissue(clinical)
	if(clinical == TRAUMA_SCAN_MEDICAL)
		return !is_robotic()
	if(clinical == TRAUMA_SCAN_ROBOTIC)
		return !!is_robotic()
	return TRUE

/// Count actual sites, not the dressing, bleeding and other signs of the same injury.
/obj/item/organ/external/proc/mask_tissue_findings(list/chart)
	var/list/markers = chart[limb_zone]
	if(!length(markers))
		return
	chart -= limb_zone
	if(markers["organ"])
		trauma_mark(chart, limb_zone, "organ", markers["organ"])
	if(is_robotic() && markers["incision"])
		// An open maintenance panel is visible even if its casing is undamaged.
		trauma_mark(chart, limb_zone, "incision", markers["incision"])
		markers -= "incision"
	var/count = is_robotic() ? 0 : length(field_wounds)
	if(count)
		markers -= list("bruise", "cut", "puncture", "burn", "suture", "swelling", "disabled", "bleed")
	if(markers["plating"])
		markers -= "implant"
	markers -= list("organ", "dressing", "splint", "tourniquet")
	count += length(markers)
	for(var/i in 1 to count)
		trauma_mark(chart, limb_zone, "unknown", "Неизвестно")

/obj/item/organ/external/proc/add_clinical_signs(list/chart)
	if(is_robotic())
		if(is_field_prosthesis())
			trauma_mark(chart, limb_zone, "implant", prosthesis_finding())
		return
	// Replace the abbreviated external labels with full findings, including covered wounds.
	var/list/markers = chart[limb_zone]
	if(markers)
		markers -= list("bruise", "cut", "puncture", "burn")
	for(var/datum/field_wound/wound as anything in field_wounds)
		trauma_mark(chart, limb_zone, wound.doll_icon, wound.describe(src))
	if(disabling_wound_type && disabling_wound_type != "limb ischemia")
		trauma_mark(chart, limb_zone, "disabled", disabling_wound_type == /datum/field_wound/burn ? "Утрата функции из-за ожога" : "Утрата функции из-за разрушения тканей")
	trauma_mark(chart, limb_zone, "ischemia", distal_perfusion_finding())
	if(has_arterial_bleeding())
		trauma_mark(chart, limb_zone, "vessel", "Повреждение крупного сосуда")
	if(has_internal_bleeding())
		trauma_mark(chart, limb_zone, "internal", "Внутреннее кровотечение")
	if(germ_level >= INFECTION_LEVEL_ONE)
		trauma_mark(chart, limb_zone, "infection", "Признаки инфекции")
	if(has_fracture() && !fracture.is_open)
		trauma_mark(chart, limb_zone, fracture == FRACTURE_TYPE_CRACK ? "crack" : "bone", fracture.description)
	if(locate(/obj/item/embedded/lodged_bullet) in embedded_objects)
		trauma_mark(chart, limb_zone, "fragment", "Инородное металлическое тело")

/mob/living/carbon/human/proc/field_trauma_report(list/chart)
	if(isnull(chart))
		chart = clinical_trauma_chart()
	var/list/lines = list()
	for(var/zone in chart)
		var/list/markers = chart[zone]
		var/list/descriptions = list()
		for(var/symbol in markers)
			descriptions += replacetext(markers[symbol], "\n", ", ")
		lines += "[trauma_zone_label(zone)] — [descriptions.Join(", ")]"
	return lines

/proc/trauma_zone_label(zone)
	if(zone == "general")
		return "Общие признаки"
	return capitalize(GLOB.body_zone[zone][NOMINATIVE])


/datum/field_wound/proc/external_description()
	if(operating)
		return clamped ? "Операционный разрез · сосуды пережаты" : "Операционный разрез"
	if(covered)
		return "Наложена повязка"
	var/static/list/grades = list("I", "II", "III", "IV")
	var/label = "[capitalize(name)] · [grades[grade]] ст."
	if(closed)
		label += cauterized ? ", края прижжены" : ", наложены швы"
	else if(clotted && open_rate)
		label += ", сгусток"
	if(recovery >= healing_time / 2)
		label += ", видны следы заживления"
	return label

/mob/living/carbon/human/proc/visible_injury_summary()
	var/visible = 0
	for(var/zone in dna.species.has_limbs)
		var/obj/item/organ/external/part = bodyparts_by_name[zone]
		if(!part || !part.properly_attached || (part.has_fracture() && part.fracture.is_open))
			visible = 60
			break
		visible += part.visible_tissue_damage()
		if(part.open || part.bleeding_amount || part.bleedsuppress || part.is_splinted() || part.tourniquet)
			visible = max(visible, 1)
		if(visible >= 60)
			break
	if(!visible)
		return
	var/severity = visible >= 60 ? "серьёзные" : (visible >= 30 ? "умеренные" : "незначительные")
	return "У н[GEND_HIS_HER(src)] [severity] [ismachineperson(src) ? "повреждения" : "травмы"]."

/obj/item/organ/external/proc/visible_tissue_damage()
	if(!length(field_wounds) || is_robotic())
		return brute_dam + burn_dam
	. = 0
	for(var/datum/field_wound/wound as anything in field_wounds)
		. += wound.remaining_impact()

/// run_examinate sends the result as its own chat message. Do not build it for a link preview.
/mob/living/carbon/examine_more(mob/user, preview = FALSE)
	. = ..()
	if(user == src || user.is_blind() || !user.Adjacent(src))
		return
	if(preview)
		. += TRUE
		return
	. += span_notice("Вы тщательно осматриваете [declent_ru(ACCUSATIVE)].")
	. += external_trauma_doll(user)

/mob/living/carbon/human/examine_more(mob/user, preview = FALSE)
	. = ..()
	if(preview || user == src || user.is_blind() || !user.Adjacent(src))
		return
	for(var/datum/surgery/open_access/access in surgeries)
		if(get_location_accessible(src, access.location))
			var/list/findings = access.field_findings()
			if(length(findings))
				. += span_notice("Операционное поле ([access.organ_to_manipulate.declent_ru(NOMINATIVE)]) — [findings.Join(", ")].")
	if(hasHUD(user, EXAMINE_HUD_MEDICAL) && !HAS_TRAIT(src, TRAIT_NO_BLOOD) && blood_volume < max_blood)
		var/blood_volume_text
		if(blood_volume >= BLOOD_VOLUME_PALE)
			blood_volume_text = span_warning("Пониженный уровень крови.")
		else if(blood_volume >= BLOOD_VOLUME_BAD)
			blood_volume_text = span_warning("Низкий уровень крови.")
		else
			blood_volume_text = span_warning("Критический уровень крови!")
		. += blood_volume_text


/// Sites 1..3 correspond to the impact roll. Mixed wound types can share a roll,
/// so reserve a separate point for each new wound and keep it until that wound heals.
/obj/item/organ/external/proc/free_doll_site(preferred)
	var/occupied = 0
	for(var/datum/field_wound/wound as anything in field_wounds)
		occupied |= 1 << wound.doll_site
	if(!(occupied & (1 << preferred)))
		return preferred
	var/slot = 1
	while(occupied & (1 << slot))
		slot++
	return slot

/mob/living/carbon/human/proc/can_use_doll_action(mob/helper, obj/item/organ/external/part)
	if(!ishuman(helper) || QDELETED(part) || part.owner != src || get_organ(part.limb_zone) != part)
		return FALSE
	return !helper.incapacitated && !HAS_TRAIT(helper, TRAIT_HANDS_BLOCKED) && (helper == src || (!helper.is_blind() && helper.Adjacent(src)))

/obj/item/organ/external/proc/can_press_from_doll(mob/living/carbon/human/patient, mob/living/carbon/human/helper)
	if(!patient.can_use_doll_action(helper, src) || patient.stat == DEAD || HAS_TRAIT(patient, TRAIT_NO_BLOOD))
		return FALSE
	if(helper.pressure_hand_error())
		return FALSE
	var/field = patient.uses_field_trauma()
	var/assisted = has_assisted_pressure()
	if(helper != patient && (!field || assisted))
		return FALSE
	return SSblood.external_bleed_rate(src, field, assisted, surface_only = TRUE) > 0

/mob/living/carbon/human/proc/watch_trauma_doll(mob/living/carbon/patient, list/marks, list/data)
	QDEL_NULL(trauma_watch)
	if(ishuman(patient) && (length(marks) || data))
		trauma_watch = new(src, patient, marks, data)
		trauma_watch.publish()
	return trauma_watch

/datum/trauma_doll_watch
	var/mob/living/carbon/human/viewer
	var/mob/living/carbon/human/patient
	/// Most zones only have field wounds. Other signs (fracture, tourniquet,
	/// exposed object, etc.) still need the surface examination's visibility rules.
	var/list/zones = list()
	var/list/other_signs = list()
	var/list/positions = list()
	var/in_reach
	var/queued = FALSE
	var/states
	var/has_ready_actions = FALSE
	var/list/snapshot
	var/redraw = FALSE
	var/clinical = FALSE
	var/advanced = FALSE

/datum/trauma_doll_watch/New(mob/living/carbon/human/viewer, mob/living/carbon/human/patient, list/marks, list/data)
	src.viewer = viewer
	src.patient = patient
	in_reach = viewer == patient || (viewer.Adjacent(patient) && patient.IsReachableBy(viewer))
	clinical = data?["clinical"]
	advanced = data?["advanced"]
	if(data)
		data["signature"] = card_signature(data)
	set_snapshot(data, marks)

	RegisterSignals(viewer, list(COMSIG_QDELETING, COMSIG_MOB_LOGOUT), PROC_REF(stop_watching))
	RegisterSignals(viewer, list(
		COMSIG_MOB_SWAP_HANDS, COMSIG_MOB_EQUIPPED_ITEM, COMSIG_MOB_UNEQUIPPED_ITEM,
		COMSIG_MOB_INCAPACITATE_CHANGED, SIGNAL_ADDTRAIT(TRAIT_HANDS_BLOCKED), SIGNAL_REMOVETRAIT(TRAIT_HANDS_BLOCKED),
		SIGNAL_ADDTRAIT(TRAIT_BLIND), SIGNAL_REMOVETRAIT(TRAIT_BLIND),
	), PROC_REF(queue_refresh))
	RegisterSignals(patient, list(COMSIG_HUMAN_SURFACE_CHANGED, COMSIG_MOB_STATCHANGE, COMSIG_CARBON_LOSE_ORGAN, COMSIG_CARBON_GAIN_ORGAN, COMSIG_CARBON_RECEIVE_FRACTURE), PROC_REF(invalidate))
	if(clinical)
		RegisterSignal(patient, COMSIG_LIVING_LIFE, PROC_REF(refresh_clinical))
	if(viewer != patient)
		RegisterSignal(patient, COMSIG_QDELETING, PROC_REF(stop_watching))
		RegisterSignals(patient, list(COMSIG_MOB_EQUIPPED_ITEM, COMSIG_MOB_UNEQUIPPED_ITEM), PROC_REF(queue_refresh))
		RegisterSignal(patient, COMSIG_MOVABLE_MOVED, PROC_REF(check_range))
		RegisterSignal(viewer, COMSIG_MOVABLE_MOVED, PROC_REF(check_range))

/// ECG and other internal findings can change without any surface injury.
/datum/trauma_doll_watch/proc/refresh_clinical()
	SIGNAL_HANDLER
	if(in_reach && !viewer.incapacitated && !viewer.is_blind())
		queue_refresh()

/// Static scanner windows do not need a digest. Hand changes only update the links.
/datum/trauma_doll_watch/proc/card_signature(list/data)
	var/list/content = list(json_encode(data["limbs"]), json_encode(data["robotic"]), json_encode(data["parts"]), json_encode(data["extra"]))
	for(var/list/mark as anything in data["marks"])
		content += "[mark["target"]]|[mark["symbol"]]|[mark["site"]]|[mark["tone"]]|[mark["badge"]]|[mark["title"]]"
	return md5(content.Join("\n"))

/datum/trauma_doll_watch/proc/set_snapshot(list/data, list/marks)
	snapshot = data
	zones.Cut()
	positions.Cut()
	other_signs.Cut()
	var/list/ready = list()
	for(var/list/mark as anything in marks)
		if(!mark["href"])
			continue
		var/zone = mark["zone"]
		var/obj/item/organ/external/part = patient.bodyparts_by_name[zone]
		zones[zone] = part.UID()
		if(!mark["wound_id"])
			other_signs[zone] = TRUE
		positions[mark["wound_id"] || mark["href"]] = length(positions) + 1
		ready += (in_reach && mark["ready"] ? "1" : "0")
	return set_availability(ready)

/datum/trauma_doll_watch/proc/invalidate()
	SIGNAL_HANDLER
	redraw = TRUE
	if(in_reach || has_ready_actions)
		queue_refresh()

/datum/trauma_doll_watch/proc/rebuild()
	var/list/data = patient.inspection_data(viewer, clinical, advanced)
	data["signature"] = card_signature(data)
	var/changed = !snapshot || data["signature"] != snapshot["signature"]
	var/actions_changed = set_snapshot(data, data["marks"])
	if(changed || actions_changed)
		publish(changed ? patient.render_trauma_card(data, UID()) : null)

/datum/trauma_doll_watch/Destroy()
	SStgui.close_uis(src)
	snapshot = null
	if(viewer?.trauma_watch == src)
		viewer.trauma_watch = null
	viewer?.client?.tgui_panel?.window?.send_message("chat/trauma", list("card" = UID(), "closed" = TRUE))
	viewer = null
	patient = null
	return ..()

/datum/trauma_doll_watch/proc/stop_watching()
	SIGNAL_HANDLER
	qdel(src)

/datum/trauma_doll_watch/proc/check_range()
	SIGNAL_HANDLER
	// No chart work, timer or network traffic while walking outside reach.
	if(!in_reach && (viewer.z != patient.z || get_dist(viewer, patient) > 1))
		return
	var/near = viewer.Adjacent(patient) && patient.IsReachableBy(viewer)
	if(near == in_reach)
		return
	in_reach = near
	redraw = TRUE
	if(!near && !has_ready_actions)
		SStgui.update_uis(src)
		return
	queue_refresh()

/datum/trauma_doll_watch/proc/queue_refresh()
	SIGNAL_HANDLER
	if(queued || (!in_reach && !has_ready_actions))
		return
	queued = TRUE
	// Inventory signals can arrive before a transfer finishes. Collapse all
	// changes in the same tick and read the final active hand.
	addtimer(CALLBACK(src, PROC_REF(refresh)), world.tick_lag)

/// One flag per link. Changing tools only repaints the outlines that changed.
/datum/trauma_doll_watch/proc/set_availability(list/ready)
	var/current = ready.Join("")
	if(current == states)
		return FALSE
	states = current
	has_ready_actions = !!findtext(states, "1")
	return TRUE

/datum/trauma_doll_watch/proc/refresh()
	queued = FALSE
	var/obj/item/current = viewer.get_active_hand()
	if(snapshot && in_reach && !viewer.incapacitated && (viewer == patient || !viewer.is_blind()) && (redraw || clinical || length(patient.surgeries) || current?.tool_behaviour == TOOL_CAUTERY || istype(current, /obj/item/scalpel) || istype(current, /obj/item/circular_saw)))
		redraw = FALSE
		rebuild()
		return
	var/list/ready = list()
	ready.len = length(positions)
	for(var/i in 1 to length(ready))
		ready[i] = "0"
	if(in_reach && !viewer.incapacitated && !HAS_TRAIT(viewer, TRAIT_HANDS_BLOCKED))
		var/field = patient.uses_field_trauma()
		var/crystal = patient.uses_crystal_trauma()
		var/obj/item/held = viewer.get_active_hand()
		for(var/zone in zones)
			var/obj/item/organ/external/part = patient.bodyparts_by_name[zone]
			if(!patient.can_use_doll_action(viewer, part) || part.UID() != zones[zone])
				continue
			if(other_signs[zone])
				var/list/chart = list()
				part.add_surface_signs(chart, field, crystal)
				if(!length(chart[zone]))
					continue
				for(var/list/mark as anything in part.doll_marks(chart[zone], viewer, FALSE))
					var/key = istype(mark["subject"], /datum/field_wound) ? trauma_doll_key(mark) : part.doll_href(mark)
					var/index = positions[key]
					if(index && part.can_act_on_doll_mark(viewer, mark, preview = TRUE))
						ready[index] = "1"
				continue
			// No labels, locations or HTML need to be rebuilt for wound-only zones.
			if(crystal || part.is_robotic() || (!held && !part.can_press_from_doll(patient, viewer)))
				continue
			for(var/datum/field_wound/wound as anything in part.field_wounds)
				var/index = positions[wound.UID()]
				if(!index)
					continue
				var/symbol = wound.covered ? "dressing" : wound.doll_icon
				if(held ? held.can_use_on_doll(viewer, part, wound, symbol, preview = TRUE) : wound.bleeding())
					ready[index] = "1"
	if(set_availability(ready))
		publish()
	else if(redraw)
		SStgui.update_uis(src)
	redraw = FALSE

/// Announce the ID before SSchat delivers the HTML. Rebuilt or restored chat
/// history may contain many cards, but only this one may show live actions.
/datum/trauma_doll_watch/proc/publish(html)
	var/list/payload = list("card" = UID(), "states" = states)
	if(html)
		payload["html"] = html
	viewer.client?.tgui_panel?.window?.send_message("chat/trauma", payload)
	SStgui.update_uis(src)

/datum/trauma_doll_watch/ui_state(mob/user)
	return GLOB.always_state

/datum/trauma_doll_watch/ui_host(mob/user)
	return viewer

/datum/trauma_doll_watch/ui_status(mob/user, datum/ui_state/state)
	return user == viewer && viewer.trauma_watch == src && !QDELETED(patient) ? UI_INTERACTIVE : UI_CLOSE

/datum/trauma_doll_watch/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/simple/trauma_doll))

/datum/trauma_doll_watch/ui_interact(mob/user, datum/tgui/ui = null)
	if(user != viewer || !snapshot)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "TraumaStatus")
		ui.open()

/datum/trauma_doll_watch/ui_data(mob/user)
	if(user != viewer || !snapshot)
		return list()
	var/list/marks = snapshot["marks"]
	var/position = 0
	for(var/list/mark as anything in marks)
		if(!mark["href"])
			continue
		mark["ready"] = states[++position] == "1"
	var/list/result = list("snapshot" = snapshot, "near" = in_reach, "name" = patient.name)
	if(in_reach && !viewer.incapacitated && (viewer == patient || !viewer.is_blind()))
		result["summary"] = patient.inspection_summary(clinical, advanced)
	return result

/datum/trauma_doll_watch/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..() || usr != viewer || action != "treat" || !in_reach)
		return
	return patient.treat_from_doll(viewer, params["part"], params["target"], clinical)

/mob/living/carbon/human/proc/treat_from_doll(mob/living/carbon/human/helper, part_id, key, clinical = FALSE)
	if(!ishuman(helper) || !istext(part_id) || !istext(key))
		return FALSE
	var/obj/item/organ/external/part = locateUID(part_id)
	if(!use_doll_target(helper, part, key, clinical))
		to_chat(helper, span_warning("Вы смотрите на рану и понимаете, что это явно нехорошо"))
	else
		helper.trauma_watch?.invalidate()
	return TRUE

/// A link identifies the original site, never an item or an action.
/proc/trauma_doll_key(list/mark)
	var/datum/subject = mark["subject"]
	return subject ? subject.UID() : mark["symbol"]

/obj/item/organ/external/proc/can_act_on_doll_mark(mob/living/carbon/human/helper, list/mark, preview = FALSE)
	var/obj/item/held = helper.get_active_hand()
	var/datum/field_wound/wound = mark["subject"]
	if(!istype(wound))
		wound = null
	if(is_internal_organ(mark["subject"]))
		return held && open && can_use_doll_organ(helper, mark["subject"])
	if(held)
		if(mark["symbol"] == "foreign" && held.tool_behaviour == TOOL_HEMOSTAT)
			return TRUE
		if(open || held.tool_behaviour == TOOL_CAUTERY || HAS_TRAIT(held, TRAIT_SURGERY_INITIATOR) || can_start_blunt_action(held, limb_zone))
			if(can_perform_doll_surgery(helper, wound, mark["symbol"]))
				return TRUE
		if(mark["symbol"] == "plating" && can_patch_chassis(helper, held))
			return TRUE
		return held.can_use_on_doll(helper, src, wound, mark["symbol"], preview)
	switch(mark["symbol"])
		if("openbone")
			GET_SKILL_LEVEL(helper, /datum/skill/medical/heal, heal_skill_level)
			if(fracture == FRACTURE_TYPE_OPEN && heal_skill_level >= SKILL_LEVEL_BEGINNER)
				return TRUE
		if("tourniquet")
			return TRUE
		if("foreign")
			var/obj/item/thing = mark["subject"]
			if(thing?.loc == src)
				return TRUE
	return (mark["symbol"] == "bleed" || (wound && mark["badge"] == "bleed")) && can_press_from_doll(owner, helper)

/obj/item/organ/external/proc/doll_href(list/mark)
	return "byond://?src=[owner.UID()];doll_limb=[UID()];doll_target=[trauma_doll_key(mark)]"

/obj/item/organ/external/proc/inspection_link(list/mark, mob/helper, reachable)
	if(ishuman(helper) && owner)
		mark["href"] = doll_href(mark)
		mark["target"] = trauma_doll_key(mark)
		if(istype(mark["subject"], /datum/field_wound))
			mark["wound_id"] = trauma_doll_key(mark)
		if(reachable && owner.can_use_doll_action(helper, src) && can_act_on_doll_mark(helper, mark, preview = TRUE))
			mark["ready"] = TRUE
	mark -= "subject"

/// A vanished site must never retarget a similar wound or a replacement limb.
/mob/living/carbon/human/proc/use_doll_target(mob/living/carbon/human/helper, obj/item/organ/external/part, key, clinical = FALSE)
	if(!istype(helper) || !istype(part) || !key || !can_use_doll_action(helper, part) || !IsReachableBy(helper))
		return FALSE
	if(helper.next_move > world.time)
		return TRUE
	if(key == "limb")
		var/obj/item/field_medical/cardiac_pump/pump = helper.get_active_hand()
		if(istype(pump) && pump.can_use_on_doll(helper, part))
			helper.changeNext_move(pump.attack_speed)
			pump.use_on_doll(helper, part)
			return TRUE
		if(!part.can_perform_doll_surgery(helper, null, key))
			return FALSE
		helper.changeNext_move(CLICK_CD_MELEE)
		return part.perform_doll_surgery(helper, null, key)
	var/list/chart = clinical ? clinical_trauma_chart(clinical) : list()
	if(!clinical)
		part.add_surface_signs(chart, uses_field_trauma(), uses_crystal_trauma())
	var/list/markers = chart[part.limb_zone]
	if(!length(markers))
		return FALSE
	for(var/list/mark as anything in part.doll_marks(markers, helper, clinical))
		if(mark["symbol"] == "unknown" || trauma_doll_key(mark) != key)
			continue
		var/obj/item/held = helper.get_active_hand()
		helper.changeNext_move(held ? held.attack_speed : CLICK_CD_MELEE)
		if(!part.can_act_on_doll_mark(helper, mark))
			return FALSE
		if(held)
			var/datum/field_wound/wound = mark["subject"]
			if(!istype(wound))
				wound = null
			if(is_internal_organ(mark["subject"]))
				var/datum/surgery/open_access/access = part.current_access()
				return !!access?.next_step(helper, src, TRUE, "organ", mark["subject"])
			if(mark["symbol"] == "foreign" && held.tool_behaviour == TOOL_HEMOSTAT)
				extract_doll_object(helper, part, mark["subject"], held)
				return TRUE
			if(part.perform_doll_surgery(helper, wound, mark["symbol"]))
				return TRUE
			if(mark["symbol"] == "plating" && part.can_patch_chassis(helper, held))
				part.patch_chassis(helper, held)
				return TRUE
			if(!held.can_use_on_doll(helper, part, wound, mark["symbol"]))
				return FALSE
			held.use_on_doll(helper, part, wound)
			return TRUE
		switch(mark["symbol"])
			if("foreign")
				extract_doll_object(helper, part, mark["subject"])
			if("tourniquet")
				part.tourniquet.remove_from_bodypart(helper)
			if("openbone")
				reduce_doll_fracture(helper, part)
			else
				return dna.species.try_suppress_bleeding(helper, src, part)
		return TRUE
	return FALSE

/// Opt in only tools with a medical interaction. An ordinary item must not
/// fall through to a hit, harvest, surgery or another unrelated interaction.
/obj/item/proc/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	return FALSE

/obj/item/proc/use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound)
	attack(part.owner, helper, def_zone = part.limb_zone)

/mob/living/carbon/human/proc/extract_doll_object(mob/living/carbon/human/helper, obj/item/organ/external/bodypart, obj/item/thing, obj/item/forceps)
	var/time_taken = forceps ? 2 SECONDS : thing.embedded_unsafe_removal_time * thing.w_class

	helper.visible_message(
		span_warning("[helper] пыта[PLUR_ET_YUT(helper)]ся извлечь [thing.declent_ru(ACCUSATIVE)] из [GLOB.body_zone[bodypart.limb_zone][GENITIVE]]."),
		span_warning("Вы пытаетесь извлечь [thing.declent_ru(ACCUSATIVE)] из [GLOB.body_zone[bodypart.limb_zone][GENITIVE]]."),
	)

	if(do_after(helper, time_taken, src))
		if(helper.get_active_hand() != forceps || !IsReachableBy(helper) || QDELETED(thing) || QDELETED(bodypart) || !can_use_doll_action(helper, bodypart) || thing.loc != bodypart || !LAZYIN(bodypart.embedded_objects, thing))
			return
		bodypart.remove_embedded_object(thing)
		if(!forceps)
			apply_damage(thing.embedded_unsafe_removal_pain_multiplier * thing.w_class, def_zone = bodypart)	//It hurts to rip it out, get surgery you dingus.
		helper.put_in_hands(thing)
		if(!forceps && bodypart.can_signal_pain() && has_pain())
			emote("scream")
		helper.visible_message(
			span_warning("[helper] с усилием извлека[PLUR_ET_YUT(helper)] [thing.declent_ru(ACCUSATIVE)] из [GLOB.body_zone[bodypart.limb_zone][GENITIVE]]!"),
			span_notice("Вы успешно извлекаете [thing.declent_ru(ACCUSATIVE)] из [GLOB.body_zone[bodypart.limb_zone][GENITIVE]]."),
		)
	return

/mob/living/carbon/human/proc/reduce_doll_fracture(mob/living/carbon/human/helper, obj/item/organ/external/bodypart)
	GET_SKILL_LEVEL(helper, /datum/skill/medical/heal, heal_skill_level)
	if(heal_skill_level < SKILL_LEVEL_BEGINNER)
		balloon_alert(helper, "проблема с навыками")
		return
	// level 2 - 20%, levl 3 - 40%, level 4 - 60%, level 5 - 80%, level 6,7 - 100%
	var/reattach_chance = min(100, 20 * (heal_skill_level - SKILL_LEVEL_NONE))
	if(helper != src) // double chance
		reattach_chance = min(100, reattach_chance * 2)
	if(!do_after(helper, 10 SECONDS, src, max_interact_count = 1))
		return
	if(!istype(bodypart) || !can_use_doll_action(helper, bodypart) || bodypart.fracture != FRACTURE_TYPE_OPEN)
		return
	bodypart.owner.emote("scream")
	if(prob(reattach_chance)) //success
		bodypart.fracture = FRACTURE_TYPE_CLOSED
		bodypart.broken_description = bodypart.fracture.description
		bodypart.fracture_recovery = 0
		balloon_alert(helper, "кость вправлена")
		return
	bodypart.owner.custom_pain("Ваш[GEND_A_E_I(bodypart)] [bodypart.declent_ru_base(NOMINATIVE)] горит огнем!")
	bodypart.external_receive_damage(brute = bodypart.fracture.reattach_fail_damage)
	if(!bodypart.has_arterial_bleeding())
		bodypart.bleeding_amount = min(bodypart.bleeding_amount + 1, bodypart.max_bleeding_amount)
		add_bleeding_bodypart(bodypart)
	return

/obj/item/organ/external/proc/doll_damage_level()
	var/impact = visible_tissue_damage()
	if(has_fracture() && fracture.is_open)
		impact = max(impact, 0.65 * max_damage)
	if(open || !properly_attached || bleeding_amount)
		impact = max(impact, 1)
	return clamp(CEILING(impact * 5 / max(1, max_damage), 1), 0, 5)

/proc/trauma_sign_tone(symbol)
	switch(symbol)
		if("unknown")
			return "unknown"
		if("dressing", "suture", "splint", "tourniquet")
			return "treated"
		if("openbone", "loose", "vessel", "internal", "ischemia", "shock", "cardiac", "edema", "hematoma", "tension", "hemo", "breath", "acidosis", "kidneys", "liver")
			return "danger"
	return "warning"

/proc/trauma_doll_mark(zone, symbol, description)
	return list("zone" = zone, "symbol" = symbol, "title" = "[trauma_zone_label(zone)] — [replacetext(description, "\n", " · ")]", "tone" = trauma_sign_tone(symbol))

/obj/item/organ/internal/proc/field_repair_description()
	if(is_robotic())
		return module_description()
	var/state = is_dead() ? "отказ органа" : "повреждение [round(damage, 0.1)] из [max_damage]"
	if(!is_dead() && !damage)
		state = field_repair_needed() ? "нарушение функции" : "без повреждений"
	return "[capitalize(declent_ru(NOMINATIVE))] · [state]"

/obj/item/organ/internal/brain/field_repair_description()
	. = ..()
	if(hypoxia_protected_until > world.time)
		. += " · защита от гипоксии ещё [ceil((hypoxia_protected_until - world.time) / (1 SECONDS))] сек."

/obj/item/organ/internal/proc/field_repair_symbol()
	if(is_robotic())
		return "implant"
	switch(slot)
		if(INTERNAL_ORGAN_BRAIN)
			return "brain"
		if(INTERNAL_ORGAN_HEART)
			return "cardiac"
		if(INTERNAL_ORGAN_LUNGS)
			return "lung"
		if(INTERNAL_ORGAN_LIVER)
			return "liver"
		if(INTERNAL_ORGAN_KIDNEYS)
			return "kidneys"
	return "internal"

/// Use only the visible finding. A dressing or an unknown mark must not reveal what it hides.
/obj/item/organ/external/proc/doll_consequence(symbol, datum/field_wound/wound)
	switch(symbol)
		if("incision")
			if(!is_robotic())
				return wound?.clamped ? "Пока разрез открыт, его края не срастаются." : "Открытые сосуды могут привести к значительной кровопотере."
		if("cut")
			return wound?.is_stabilized() ? "При нагрузке боль может усилиться." : "Глубокий порез может вызвать сильное кровотечение."
		if("puncture")
			if(limb_zone == BODY_ZONE_CHEST)
				return "Воздух или кровь могут сдавить лёгкое и затруднить дыхание."
			return "В глубине раневого канала могут быть повреждены сосуды и ткани."
		if("bruise")
			return wound?.grade >= 3 ? "Разрушение тканей может привести к утрате функции этой части тела." : "Возможны припухлость и боль при движении."
		if("burn")
			return wound?.grade >= 3 ? "Ткани могут утратить функцию. Дальнейший нагрев может повредить лежащие глубже органы." : "Возможна сильная боль. При обширных ожогах может ухудшиться кровообращение."
		if("openbone")
			return "Отломки кости могут повредить сосуды и усилить кровотечение."
		if("bone", "crack")
			return "При нагрузке боль может усилиться, а кость может сместиться."
		if("fragment", "foreign")
			return "Движение инородного тела может вызывать боль и повреждать ткани."
		if("bleed", "vessel", "internal")
			return "При большой потере крови возможны потеря сознания и остановка сердца."
		if("tourniquet", "ischemia")
			return "Длительное нарушение кровотока может привести к отмиранию тканей."
		if("pneumo", "hemo")
			return "Лёгкое хуже расправляется. Организму может не хватать кислорода."
		if("tension")
			return "Рост давления в груди может привести к остановке сердца."
		if("hematoma", "edema")
			return "Сдавление мозга может привести к потере сознания и гибели нервной ткани."
		if("concussion")
			return "Возможна кратковременная потеря сознания."
		if("plating")
			return "При сильном повреждении возможен отказ привода."

/obj/item/organ/external/proc/doll_marks(list/markers, mob/examiner, clinical)
	var/list/marks = list()
	var/list/other = markers.Copy()
	var/surface_loss = markers["bleed"] && SSblood.external_bleed_rate(src, owner.uses_field_trauma(), has_assisted_pressure(), surface_only = TRUE)
	var/arterial = surface_loss && has_arterial_bleeding() && !vessel_clamp(TRUE)
	if(markers["bleed"] && !surface_loss)
		other -= "bleed"
	var/occupied = 0
	var/panel_open = is_robotic() && open == ORGAN_SYNTHETIC_OPEN
	// An applicator can only expose repair targets that the surgeon can reach right now.
	var/spray = !clinical && open && !is_robotic() && ishuman(examiner) && istype(examiner.get_active_hand(), /obj/item/stack/medical/bruise_pack/membrane) && owner.can_use_doll_action(examiner, src)
	if(spray || ((clinical || panel_open) && other["organ"]))
		other -= "organ"
		for(var/obj/item/organ/internal/organ as anything in internal_organs)
			if(spray)
				if(!can_use_doll_organ(examiner, organ))
					continue
			else if(clinical == TRAUMA_SCAN_ROBOTIC && !organ.is_robotic())
				continue
			else if(clinical != TRAUMA_SCAN_FULL && !(panel_open && organ.is_robotic()) && !(clinical && (organ.field_repair_needed() || organ.is_dead())))
				continue
			var/list/mark = trauma_doll_mark(limb_zone, organ.field_repair_symbol(), organ.field_repair_description())
			if(organ.is_dead() || organ.crit_fail || organ.damage >= organ.max_damage * 0.5)
				mark["tone"] = "danger"
			else
				mark["tone"] = organ.field_repair_needed() ? "warning" : "treated"
			if(examiner)
				mark["subject"] = organ
			marks += list(mark)
	if(other["installed_device"])
		for(var/description in splittext(other["installed_device"], "\n"))
			var/list/mark = trauma_doll_mark(limb_zone, "implant", description)
			mark["tone"] = "treated"
			marks += list(mark)
		other -= "installed_device"
	if(other["unknown"])
		var/count = length(splittext(other["unknown"], "\n"))
		other -= "unknown"
		for(var/i in 1 to count)
			var/list/mark = trauma_doll_mark(limb_zone, "unknown", "Неизвестно")
			if(!is_robotic() && i <= length(field_wounds))
				var/datum/field_wound/wound = field_wounds[i]
				mark["site"] = wound.doll_site
				occupied |= 1 << wound.doll_site
			marks += list(mark)
	if(length(field_wounds) && !is_robotic() && scans_tissue(clinical))
		other -= list("bruise", "cut", "puncture", "burn", "suture", "swelling")
		for(var/datum/field_wound/wound as anything in field_wounds)
			var/symbol = wound.operating ? "incision" : (wound.covered && !clinical ? "dressing" : wound.doll_icon)
			var/list/mark = trauma_doll_mark(limb_zone, symbol, clinical ? wound.describe(src) : wound.external_description())
			if(wound.operating)
				var/datum/surgery/open_access/access = current_access()
				mark["title"] = "[trauma_zone_label(limb_zone)] — [wound.external_description()]"
				if(access)
					var/list/findings = access.field_findings(include_advice = FALSE)
					if(length(findings))
						mark["title"] += " · [findings.Join(" · ")]"
			if(wound.covered || wound.closed || wound.clamped)
				mark["tone"] = "treated"
				if(wound.covered)
					other -= "dressing"
				if(symbol != "dressing" && !wound.clamped && !wound.cauterized)
					mark["badge"] = wound.closed ? "suture" : "dressing"
			else
				var/loss = surface_loss ? wound.bleeding() : 0
				var/heavy = wound.grade >= 2 && loss > 0.5 * max_bleeding_amount
				if(wound.grade >= 3 || (loss && wound.grade >= 2))
					mark["tone"] = "danger"
				if(loss)
					mark["badge"] = "bleed"
					mark["title"] += heavy ? " · Обильное кровотечение" : " · Кровотечение"
					if(!arterial)
						other -= "bleed"
				else if(wound.type == /datum/field_wound && wound.remaining_impact() >= 15)
					mark["badge"] = "swelling"
					mark["title"] += " · [markers["swelling"]]"
			var/consequence = doll_consequence(symbol, wound)
			if(consequence)
				mark["title"] += " · [consequence]"
			if(examiner)
				mark["subject"] = wound
			mark["site"] = wound.doll_site
			occupied |= 1 << wound.doll_site
			marks += list(mark)
	if(other["foreign"])
		for(var/obj/item/item as anything in embedded_objects)
			if(istype(item, /obj/item/embedded/lodged_bullet))
				continue
			var/list/mark = trauma_doll_mark(limb_zone, "foreign", "Инородное тело — [item.declent_ru(NOMINATIVE)]")
			if(markers["bleed"] && bleedsuppress > 0)
				mark["badge"] = "bleed"
				mark["title"] += " · Кровотечение"
			mark["title"] += " · [doll_consequence("foreign")]"
			if(examiner)
				mark["subject"] = item
			marks += list(mark)
		other -= "foreign"
	for(var/symbol in other)
		var/list/mark = trauma_doll_mark(limb_zone, symbol, other[symbol])
		if(markers["bleed"] && ((symbol == "openbone" && fracture == FRACTURE_TYPE_OPEN && !is_splinted()) || symbol == "incision"))
			mark["badge"] = "bleed"
			mark["title"] += " · Кровотечение"
		if(symbol == "bleed" && (has_heavy_bleeding() || arterial))
			mark["tone"] = "danger"
		var/consequence = doll_consequence(symbol)
		if(consequence)
			mark["title"] += " · [consequence]"
		if(examiner && symbol == "tourniquet")
			mark["subject"] = tourniquet
		marks += list(mark)
	var/next = 1
	for(var/list/mark as anything in marks)
		if(mark["site"])
			continue
		while(next <= 10 && (occupied & (1 << next)))
			next++
		mark["site"] = next++
	return marks

/// Pixel coordinates on the 36 by 84 silhouette in common/trauma/doll.scss.
/// X is relative to the centre. Right limbs face the left side of the screen.
/proc/trauma_doll_points(zone)
	var/static/list/head = list(list(-3,5),list(3,6),list(0,10),list(0,3),list(-3,9),list(3,10),list(0,7),list(-5,7),list(5,4),list(2.5,3))
	var/static/list/chest = list(list(-4,18),list(4,19),list(-2,25),list(2,23),list(0,16),list(-1,21),list(5,25),list(-5,22),list(5,16),list(1,26))
	var/static/list/groin = list(list(-4,31),list(4,32),list(0,37),list(0,30),list(-4,36),list(4,37),list(0,34),list(-2.5,33),list(2.5,35),list(3,29))
	var/static/list/arm = list(list(11,19),list(13,29),list(15,38),list(12,24),list(14,33),list(10,16),list(15,41),list(12,21),list(13,26),list(14,36))
	var/static/list/hand = list(list(16.5,44),list(15,46.5),list(16.5,49),list(12.5,46.5),list(17.5,46.5),list(14,49),list(13.5,44))
	var/static/list/leg = list(list(5,46),list(4,59),list(5,71),list(4,52),list(5,65),list(5,75),list(5,42),list(5,55),list(4,62),list(5,68))
	var/static/list/foot = list(list(5,79),list(7.5,79.5),list(2.5,82),list(5,82),list(2.5,79),list(7.5,82),list(9.75,82))
	var/static/list/tail = list(list(-10,53),list(-11,59),list(-10,64),list(-10,48),list(-9,44),list(-8,41),list(-11,56),list(-10,62),list(-9,66),list(-11,51))
	var/static/list/wing = list(list(-12,9),list(12,9),list(-15,12),list(15,12),list(-9,13),list(9,13),list(-15,7),list(15,7),list(-12,13),list(12,13))
	switch(zone)
		if(BODY_ZONE_HEAD)
			return head
		if(BODY_ZONE_CHEST)
			return chest
		if(BODY_ZONE_PRECISE_GROIN)
			return groin
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
			return arm
		if(BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
			return hand
		if(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
			return leg
		if(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
			return foot
		if(BODY_ZONE_TAIL)
			return tail
		if(BODY_ZONE_WING)
			return wing

/// Place either single icons or whole body regions in anatomical order.
/// Each item's span includes the space for its outline or its heading.
/proc/trauma_insert_row(list/column, list/item)
	var/rank = length(column) + 1
	while(rank > 1 && column[rank - 1]["y"] > item["y"])
		rank--
	column.Insert(rank, list(item))

/// Average two non-overlapping layouts so neighbours spread both up and down.
/proc/trauma_place_rows(list/column, height, used)
	var/top = -height / 2
	var/spare = height - used
	for(var/list/item as anything in column)
		var/span = item["span"]
		var/start = top + span / 2
		item["row"] = clamp(item["y"], start, start + spare)
		var/shift = item["row"] - start
		spare -= shift
		top += span + shift
	var/bottom = height / 2
	spare = height - used
	for(var/i = length(column), i >= 1, i--)
		var/list/item = column[i]
		var/span = item["span"]
		var/end = bottom - span / 2
		var/row = clamp(item["y"], end - spare, end)
		item["row"] = (item["row"] + row) / 2
		var/shift = end - row
		spare -= shift
		bottom -= span + shift

/proc/trauma_region_marks(list/marks)
	var/list/urgent = list()
	var/list/untreated = list()
	var/list/treated = list()
	for(var/list/mark as anything in marks)
		if(mark["tone"] == "danger" || mark["badge"] == "bleed" || mark["symbol"] == "bleed")
			urgent += list(mark)
		else if(mark["tone"] == "treated")
			treated += list(mark)
		else
			untreated += list(mark)
	return urgent + untreated + treated

/mob/living/carbon/proc/trauma_doll_data(list/chart, mob/examiner, clinical = FALSE)
	var/list/limbs = list()
	var/list/robotic = list()
	var/list/parts = list()
	var/reachable = ishuman(examiner) && (examiner == src || IsReachableBy(examiner))
	var/list/by_zone = list()
	var/list/extra = list()
	var/mob/living/carbon/human/patient = src
	if(istype(patient))
		for(var/zone in patient.dna.species.has_limbs)
			var/obj/item/organ/external/part = patient.bodyparts_by_name[zone]
			if(!part)
				limbs[zone] = -1
				continue
			limbs[zone] = part.scans_tissue(clinical) ? part.doll_damage_level() : 0
			if(part.is_robotic())
				robotic[zone] = TRUE
			if(ishuman(examiner))
				parts[zone] = part.UID()
	var/left_count = 0
	var/right_count = 0
	var/dense = FALSE
	for(var/zone in chart)
		var/list/markers = chart[zone]
		var/obj/item/organ/external/part = istype(patient) ? patient.bodyparts_by_name[zone] : null
		var/list/points = trauma_doll_points(zone)
		if(!part || !points)
			for(var/symbol in markers)
				if(symbol != "missing" || !points)
					extra += list(trauma_doll_mark(zone, symbol, markers[symbol]))
			continue
		var/mirror = (zone in list(BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_R_FOOT))
		var/list/marks = part.doll_marks(markers, examiner, clinical)
		if(!length(marks))
			continue
		by_zone[zone] = marks
		if(length(marks) >= 6)
			dense = TRUE
		for(var/list/mark as anything in marks)
			if(examiner && mark["symbol"] != "unknown")
				part.inspection_link(mark, examiner, reachable)
			var/index = mark["site"]
			if(!index || index > length(points))
				// A finding without a free point still belongs to this region.
				dense = TRUE
				continue
			var/list/point = points[index]
			mark["x"] = mirror ? -point[1] : point[1]
			mark["y"] = (point[2] - 42) * 4
			if(mark["x"] > 0)
				right_count++
			else
				left_count++
	dense ||= max(left_count, right_count) > 8 || left_count + right_count > 14

	var/list/left = list()
	var/list/right = list()
	var/left_height = 0
	var/right_height = 0
	for(var/zone in by_zone)
		var/list/marks = by_zone[zone]
		if(!dense)
			for(var/list/mark as anything in marks)
				mark["span"] = 32
				if(mark["x"] > 0)
					trauma_insert_row(right, mark)
					right_height += 32
				else
					trauma_insert_row(left, mark)
					left_height += 32
			continue
		var/list/points = trauma_doll_points(zone)
		var/y = (points[2][2] - 42) * 4
		var/span = 20 + 28 * CEILING(length(marks) / 3, 1)
		var/list/region = list("zone" = zone, "y" = y, "span" = span)
		if(zone in list(BODY_ZONE_L_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_L_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_CHEST, BODY_ZONE_WING))
			trauma_insert_row(right, region)
			right_height += span
		else
			trauma_insert_row(left, region)
			left_height += span

	var/height = max(336, left_height, right_height)
	trauma_place_rows(left, height, left_height)
	trauma_place_rows(right, height, right_height)
	var/list/data = list("limbs" = limbs, "robotic" = robotic, "parts" = parts, "extra" = extra, "height" = height)
	if(!dense)
		data["marks"] = left + right
		return data

	var/list/headings = list()
	var/list/arranged = list()
	for(var/list/column as anything in list(left, right))
		var/side = column == left ? -1 : 1
		for(var/list/region as anything in column)
			var/zone = region["zone"]
			var/top = region["row"] - region["span"] / 2
			var/label = trauma_zone_label(zone)
			var/short_label = replacetext(replacetext(label, "Правая ", "П. "), "Левая ", "Л. ")
			headings += list(list("zone" = zone, "side" = side, "row" = top + 10, "short" = short_label))
			var/list/marks = trauma_region_marks(by_zone[zone])
			for(var/i in 1 to length(marks))
				var/list/mark = marks[i]
				var/slot = (i - 1) % 3
				var/row_size = min(3, length(marks) - i + 1 + slot)
				mark["side"] = side
				mark["slot"] = slot - (row_size - 1) / 2
				mark["row"] = top + 34 + 28 * round((i - 1) / 3)
				arranged += list(mark)
	data["regions"] = headings
	data["marks"] = arranged
	return data

/proc/trauma_doll_icon(list/mark)
	var/symbol = mark["symbol"]
	var/title = html_encode(mark["title"])
	var/badge = mark["badge"] ? "<span class='TraumaDoll__badge icon--[mark["badge"]]'></span>" : ""
	var/content = "<span class='TraumaDoll__glyph icon--[symbol]'></span>[badge]<span class='TraumaDoll__fallback'>[title] </span>"
	var/classes = "TraumaDoll__icon TraumaDoll--[mark["tone"]]"
	if(mark["ready"])
		classes += " TraumaDoll--ready"
	if(mark["href"])
		return "<a class='[classes]' href='[mark["href"]]' title='[title]'>[content]</a>"
	return "<span class='[classes]' title='[title]'>[content]</span>"

/mob/living/carbon/proc/inspection_data(mob/examiner, clinical = FALSE, advanced = FALSE, list/readout)
	var/mob/living/carbon/human/patient = src
	var/list/chart = clinical && istype(patient) ? patient.clinical_trauma_chart(clinical) : external_trauma_chart()
	if(clinical && clinical != TRAUMA_SCAN_ROBOTIC && istype(patient) && patient.uses_field_trauma())
		var/list/vitals = patient.field_scan_vitals(advanced, chart)
		if(readout)
			readout["vitals"] = vitals
			readout["condition"] = patient.field_condition_text()
	var/list/data = trauma_doll_data(chart, examiner, clinical)
	data["clinical"] = clinical
	data["advanced"] = advanced
	return data

/mob/living/carbon/human/proc/inspection_summary(clinical, advanced, list/readout)
	if(clinical == TRAUMA_SCAN_MEDICAL && ismachineperson(src))
		return "КПБ · Для диагностики шасси нужен робоанализатор"
	if(clinical == TRAUMA_SCAN_ROBOTIC && !uses_machine_trauma())
		return "Диагностика протезов и имплантов"
	if(clinical && uses_machine_trauma())
		return ipc_power_readout()
	if(!clinical || !uses_field_trauma())
		var/summary = HAS_TRAIT(src, TRAIT_NO_BLOOD) ? visible_injury_summary() : "Пульс — [get_pulse(GETPULSE_HAND)]"
		return cardiac_pump ? "[summary] · [cardiac_pump.readout()]" : summary
	var/list/lines = list(readout?["condition"] || field_condition_text(), "Пульс — [get_pulse(GETPULSE_TOOL)] уд/мин")
	var/list/vitals = readout?["vitals"] || field_scan_vitals(advanced)
	if(vitals["ecg"])
		lines += vitals["ecg"]
	if(!isnull(vitals["saturation"]))
		lines += "[vitals["saturationLabel"]] — [vitals["saturation"]]%"
	if(vitals["cardiacAdvice"])
		lines += vitals["cardiacAdvice"]
	return lines.Join(" · ")

/mob/living/carbon/proc/external_trauma_doll(mob/examiner, clinical = FALSE, advanced = FALSE, window_only = FALSE)
	var/list/data = inspection_data(examiner, clinical, advanced)
	var/datum/trauma_doll_watch/watch
	if(ishuman(examiner) && (window_only || examiner.client?.tgui_panel))
		var/mob/living/carbon/human/viewer = examiner
		watch = viewer.watch_trauma_doll(src, data["marks"], data)
	if(window_only && watch)
		if(examiner.client)
			watch.ui_interact(examiner)
		return
	return render_trauma_card(data, watch?.UID())

/mob/living/carbon/proc/render_trauma_card(list/data, card_id)
	var/list/regions = data["regions"]
	var/layout = length(regions) ? " TraumaDoll--dense" : ""
	var/card_attr = card_id ? " data-trauma-card='[card_id]'" : ""
	var/list/html = list("<span class='TraumaDoll[layout]'[card_attr]><span class='TraumaDoll__body' style='height:[data["height"]]px'>")
	for(var/zone in data["limbs"])
		var/level = data["limbs"][zone]
		var/label = html_encode(trauma_zone_label(zone))
		if(level == -1)
			label += " — отсутствует"
		var/part_id = data["parts"][zone]
		var/robotic = data["robotic"]?[zone]
		if(robotic)
			label += " — механическая часть"
		var/attrs = "class='TraumaDoll__part part--[zone] level--[level][robotic ? " part--robotic" : ""]' title='[label]'"
		html += part_id ? "<a [attrs] href='byond://?src=[UID()];doll_limb=[part_id];doll_target=limb'></a>" : "<span [attrs]></span>"
	for(var/list/region as anything in regions)
		var/label = html_encode(trauma_zone_label(region["zone"]))
		html += "<span class='TraumaDoll__region' title='[label]' data-short='[html_encode(region["short"])]' style='--side:[region["side"]];--row:[region["row"]]px'>[label]</span>"
	for(var/list/mark as anything in data["marks"])
		var/side = length(regions) ? mark["side"] : (mark["x"] > 0 ? 1 : -1)
		var/pos = "--row:[mark["row"]]px;--side:[side]"
		if(length(regions))
			pos += ";--slot:[mark["slot"]]"
		var/point = ""
		if(!isnull(mark["x"]))
			pos += ";--x:[mark["x"]];--y:[mark["y"]]px"
			var/point_attrs = "class='TraumaDoll__point icon--[mark["symbol"]]' title='[html_encode(mark["title"])]'"
			point = mark["href"] ? "<a [point_attrs] href='[mark["href"]]' tabindex='-1'></a>" : "<span [point_attrs]></span>"
		html += "<span class='TraumaDoll__site TraumaDoll--[mark["tone"]]' style='[pos]'>[point][trauma_doll_icon(mark)]</span>"
	html += "</span>"
	if(length(data["extra"]))
		html += "<span class='TraumaDoll__extra'>"
		for(var/list/mark as anything in data["extra"])
			html += trauma_doll_icon(mark)
		html += "</span>"
	if(card_id)
		html += "<a class='TraumaDoll__window' href='byond://?src=[UID()];doll_window=[card_id]'>Открыть в окне</a>"
	html += "</span>"
	return html.Join("")
