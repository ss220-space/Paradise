// Hypo inventory and in-hand sprites by TerraGov Marine Corps contributors.
// https://github.com/tgstation/TerraGov-Marine-Corps/blob/f5ece047e0e751b5322daaa6d6ec5cc96c12aba5/icons/obj/items/syringe.dmi
// https://github.com/tgstation/TerraGov-Marine-Corps/tree/f5ece047e0e751b5322daaa6d6ec5cc96c12aba5/icons/mob/inhands/equipment
// https://github.com/tgstation/TerraGov-Marine-Corps/blob/f5ece047e0e751b5322daaa6d6ec5cc96c12aba5/README.md#licensing
/// A handheld contact device. It never creates a beam or supplies its own medicine.
/obj/item/tissue_stimulator
	name = "контактный медпистолет"
	desc = "Ускоряет действие препаратов на ранах выбранной части тела. Прижмите к пациенту и стойте неподвижно. Зелёная вспышка отмечает завершённый импульс."
	icon = 'icons/obj/medicine/tissue_stimulator.dmi'
	icon_state = "hypo"
	item_state = "hypo"
	lefthand_file = 'icons/obj/medicine/tissue_stimulator_left.dmi'
	righthand_file = 'icons/obj/medicine/tissue_stimulator_right.dmi'
	w_class = WEIGHT_CLASS_SMALL
	custom_price = 200
	var/channel_id = 0
	var/mob/living/contact_operator
	var/mob/living/carbon/human/current_target
	var/obj/item/organ/external/contact_part
	var/datum/field_wound/contact_wound
	var/mutable_appearance/treatment_glow

/obj/item/tissue_stimulator/get_ru_names()
	return alist(
		NOMINATIVE = "контактный медпистолет",
		GENITIVE = "контактного медпистолета",
		DATIVE = "контактному медпистолету",
		ACCUSATIVE = "контактный медпистолет",
		INSTRUMENTAL = "контактным медпистолетом",
		PREPOSITIONAL = "контактном медпистолете",
	)

/obj/item/tissue_stimulator/Destroy()
	stop_contact()
	return ..()

/obj/item/tissue_stimulator/dropped(mob/user, slot, silent = FALSE)
	stop_contact()
	return ..()

/obj/item/tissue_stimulator/equipped(mob/user, slot, initial = FALSE)
	stop_contact()
	return ..()

/obj/item/tissue_stimulator/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	return wound && part.can_stimulate_topicals(wound) && part.owner.wound_recovery_rate() > 0

/obj/item/tissue_stimulator/use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound)
	start_contact(helper, part.owner, part, wound)

/obj/item/tissue_stimulator/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!ishuman(target))
		return ATTACK_CHAIN_PROCEED
	var/mob/living/carbon/human/patient = target
	start_contact(user, patient, patient.get_organ(check_zone(def_zone || user.zone_selected)))
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/tissue_stimulator/proc/stop_contact()
	SIGNAL_HANDLER
	if(!contact_operator)
		return
	channel_id++
	UnregisterSignal(contact_operator, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
	if(current_target && current_target != contact_operator)
		UnregisterSignal(current_target, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
	if(treatment_glow)
		current_target?.cut_overlay(treatment_glow)
		treatment_glow = null
	contact_operator = null
	current_target = null
	contact_part = null
	contact_wound = null

/obj/item/tissue_stimulator/proc/start_contact(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/part, datum/field_wound/selected)
	if(user.get_active_hand() != src || !user.Adjacent(patient) || !patient.IsReachableBy(user) || !part || part.owner != patient)
		return FALSE
	if(contact_operator)
		var/toggle_off = contact_part == part && contact_wound == selected
		stop_contact()
		if(toggle_off)
			return FALSE
	if(!part.can_stimulate_topicals(selected))
		balloon_alert(user, "нет доступной раны с препаратом!")
		return FALSE
	if(!patient.wound_recovery_rate())
		balloon_alert(user, "недостаточное снабжение тканей!")
		return FALSE
	current_target = patient
	contact_operator = user
	contact_part = part
	contact_wound = selected
	RegisterSignals(user, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING), PROC_REF(stop_contact))
	if(patient != user)
		RegisterSignals(patient, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING), PROC_REF(stop_contact))
	INVOKE_ASYNC(src, PROC_REF(channel_treatment), user, patient, part, selected, ++channel_id)
	return TRUE

/obj/item/tissue_stimulator/proc/channel_treatment(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/part, datum/field_wound/selected, session)
	var/single_site = !!selected
	while(session == channel_id && !QDELETED(part) && part.owner == patient && user.get_active_hand() == src && user.Adjacent(patient))
		if(!do_after(user, 1 SECONDS, patient, DA_IGNORE_SLOWDOWNS) || session != channel_id)
			break
		if(QDELETED(part) || part.owner != patient || user.get_active_hand() != src || !patient.IsReachableBy(user))
			break
		if((single_site && QDELETED(selected)) || !part.stimulate_topicals(8, selected))
			break
		new /obj/effect/temp_visual/heal(get_turf(patient), "#65FF77")
		if((single_site && QDELETED(selected)) || !part.can_stimulate_topicals(selected))
			break
		if(!treatment_glow)
			treatment_glow = mutable_appearance(patient.dna.species.damage_mask, part.icon_name, ABOVE_MOB_LAYER)
			treatment_glow.color = "#65FF77"
			treatment_glow.alpha = 150
			patient.add_overlay(treatment_glow)
	if(session == channel_id)
		stop_contact()

// Three inventory states extracted from Aurorastation contributors' syringe.dmi (CC BY-SA 3.0).
// https://github.com/Aurorastation/Aurora.3/blob/4fbd553494bafaacab5c3415279996569ad7dc92/icons/obj/item/reagent_containers/syringe.dmi
/obj/item/reagent_containers/inhaler
	name = "дозированный ингалятор"
	desc = "Заполняется из ёмкости с реагентом. Используйте в руке, чтобы вдохнуть смесь, или приложите к лицу дышащего пациента."
	icon = 'icons/obj/medicine/field_airway.dmi'
	icon_state = "autoinhaler1"
	w_class = WEIGHT_CLASS_SMALL
	volume = 15
	amount_per_transfer_from_this = 3
	possible_transfer_amounts = null
	has_variable_transfer_amount = FALSE
	container_type = OPENCONTAINER | NO_SPLASH

/obj/item/reagent_containers/inhaler/pneumalin
	name = "ингалятор с пневмалином"
	list_reagents = list(/datum/reagent/medicine/pneumalin = 15)

/obj/item/reagent_containers/inhaler/update_icon_state()
	icon_state = reagents?.total_volume ? "autoinhaler0" : "autoinhaler1"

/obj/item/reagent_containers/inhaler/update_overlays()
	. = ..()
	if(reagents?.total_volume)
		var/mutable_appearance/fluid = mutable_appearance(icon, "autoinhaler_reagents")
		fluid.color = mix_color_from_reagents(reagents.reagent_list)
		. += fluid

/obj/item/reagent_containers/inhaler/proc/breath_fraction(mob/living/carbon/human/patient)
	var/obj/item/organ/internal/lungs/lungs = patient.get_organ_slot(INTERNAL_ORGAN_LUNGS)
	if(!istype(lungs) || lungs.is_dead() || !patient.cpr_airway_accessible() || HAS_TRAIT(patient, TRAIT_NO_BREATH) || patient.stat == DEAD || patient.AmountLoseBreath())
		return 0
	if(!patient.uses_field_trauma())
		return 1
	if(!patient.field_respiratory_rate())
		return 0
	return clamp(patient.field_ventilation(), 0, 1)

/obj/item/reagent_containers/inhaler/proc/deliver_breath(mob/living/carbon/human/patient, mob/living/user)
	var/dose = min(amount_per_transfer_from_this * breath_fraction(patient), reagents.total_volume, patient.reagents.maximum_volume - patient.reagents.total_volume)
	if(dose < 0.1)
		return FALSE
	add_attack_logs(user, patient, "Administered inhaled [reagents.log_list()] ([dose] units)")
	reagents.reaction(patient, REAGENT_INHALE, dose / reagents.total_volume)
	reagents.trans_to(patient, dose)
	return TRUE

/obj/item/reagent_containers/inhaler/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!ishuman(target))
		return ATTACK_CHAIN_PROCEED
	var/mob/living/carbon/human/patient = target
	if(!reagents.total_volume)
		balloon_alert(user, "ингалятор пуст!")
	else if(!breath_fraction(patient))
		balloon_alert(user, "пациент не может вдохнуть!")
	else if(do_after(user, 2 SECONDS, patient) && user.is_in_hands(src) && user.Adjacent(patient))
		if(deliver_breath(patient, user))
			patient.visible_message(span_notice("[patient] вдыхает аэрозоль."))
			return ATTACK_CHAIN_BLOCKED_ALL
		balloon_alert(user, "вдох не удался!")
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/reagent_containers/needle_ampoule
	abstract_type = /obj/item/reagent_containers/needle_ampoule
	name = "одноразовая шприц-ампула"
	desc = "Герметичная шприц-ампула. Одним нажатием вводит всю заводскую дозу — 10 единиц."
	icon = 'icons/goonstation/objects/needle_ampoule.dmi'
	icon_state = "ampoule"
	volume = 10
	amount_per_transfer_from_this = 10
	possible_transfer_amounts = null
	has_variable_transfer_amount = FALSE
	container_type = AMOUNT_VISIBLE
	var/spent = FALSE

/obj/item/reagent_containers/needle_ampoule/tranexamic
	name = "шприц-ампула с транексамовой кислотой"
	list_reagents = list(/datum/reagent/medicine/traneksam_acid = 10)

/obj/item/reagent_containers/needle_ampoule/morphine
	name = "шприц-ампула с морфином"
	list_reagents = list(/datum/reagent/medicine/morphine = 10)

/obj/item/reagent_containers/needle_ampoule/vars_to_save()
	return ..() + NAMEOF(src, spent)

/obj/item/reagent_containers/needle_ampoule/deserialize(list/data)
	. = ..()
	if(spent)
		reagents.clear_reagents()
		mark_spent()

/obj/item/reagent_containers/needle_ampoule/proc/mark_spent()
	spent = TRUE
	reagents.maximum_volume = 0
	name = "использованная шприц-ампула"

/obj/item/reagent_containers/needle_ampoule/update_overlays()
	. = ..()
	if(reagents?.total_volume)
		var/mutable_appearance/fluid = mutable_appearance(icon, "ampoule_liquid")
		fluid.color = mix_color_from_reagents(reagents.reagent_list)
		. += fluid

/obj/item/reagent_containers/needle_ampoule/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	var/mob/living/carbon/human/patient = part.owner
	return wound && !part.is_robotic() && !spent && reagents.total_volume >= volume && patient.reagents && patient.reagents.maximum_volume - patient.reagents.total_volume >= volume && patient.can_inject(helper, FALSE, part.limb_zone)

/obj/item/reagent_containers/needle_ampoule/attack(mob/living/patient, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(spent || reagents.total_volume < volume)
		balloon_alert(user, spent ? "ампула использована!" : "нет полной дозы!")
		return ATTACK_CHAIN_BLOCKED_ALL
	if(!user.is_in_hands(src) || !user.Adjacent(patient) || !patient.reagents || !patient.can_inject(user, TRUE, def_zone))
		return ATTACK_CHAIN_BLOCKED_ALL
	if(patient.reagents.maximum_volume - patient.reagents.total_volume < volume)
		balloon_alert(user, "доза не помещается!")
		return ATTACK_CHAIN_BLOCKED_ALL
	mark_spent()
	add_attack_logs(user, patient, "Injected with single-use ampoule containing [reagents.log_list()]")
	reagents.reaction(patient, REAGENT_INGEST)
	reagents.trans_to(patient, volume)
	balloon_alert(user, "доза введена")
	return ATTACK_CHAIN_BLOCKED_ALL

// field_thoracic.dmi: chest-tube by NuclearPhase and valvemask by Civ13 contributors (AGPL-3.0).
// https://github.com/NuPhase/NuclearPhase/blob/56afe12aa4fba63fd2e812b0df7af6ef972805c2/icons/obj/medical_kits.dmi
// https://github.com/Civ13/Civ13/blob/d2019468844a23ad10df8264794f9dc725421877/icons/obj/surgery.dmi
// Chest drain composed from SierraBay contributors' empty and dongle states (CC BY-SA 3.0).
// https://github.com/SierraBay/SierraBay12/blob/7ca015a2c2e11984b664ea363867a372dc185491/icons/obj/tools/bloodpack.dmi
/obj/item/field_medical
	abstract_type = /obj/item/field_medical
	icon = 'icons/obj/medicine/field_thoracic.dmi'
	w_class = WEIGHT_CLASS_SMALL
	var/application_delay = 2 SECONDS

/// Access to the chest is visible. A possible accumulation of air is only
/// checked by the actual procedure, never by the outline on a surface wound.
/obj/item/field_medical/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	return wound && can_apply(part.owner, helper, part.limb_zone, silent = TRUE)

/obj/item/field_medical/bag_mask/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	if(part.limb_zone != BODY_ZONE_HEAD && part.limb_zone != BODY_ZONE_CHEST)
		return FALSE
	if(preview)
		return part.owner.cpr_airway_accessible() && part.owner.stat != DEAD
	return can_apply(part.owner, helper, part.limb_zone, silent = TRUE)

/obj/item/field_medical/chest_drain/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	var/obj/item/organ/external/chest/chest = part
	return istype(chest) && !chest.attached_drain && !is_connected(connected_chest) && ..()

/obj/item/field_medical/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!ishuman(target))
		return ATTACK_CHAIN_PROCEED
	var/mob/living/carbon/human/patient = target
	var/zone = def_zone || user.zone_selected
	if(!can_apply(patient, user, zone))
		return ATTACK_CHAIN_BLOCKED_ALL
	if(do_after(user, application_delay, patient) && user.is_in_hands(src) && user.Adjacent(patient) && can_apply(patient, user, zone))
		apply_to(patient, user)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/field_medical/proc/can_apply(mob/living/carbon/human/patient, mob/living/user, zone, silent = FALSE)
	var/obj/item/organ/external/chest/chest = patient.get_organ(BODY_ZONE_CHEST)
	if(zone != BODY_ZONE_CHEST || !istype(chest) || !patient.uses_field_trauma() || !patient.dna.species.has_organ[INTERNAL_ORGAN_LUNGS] || patient.covered_with_thick_material(BODY_ZONE_CHEST))
		if(!silent)
			balloon_alert(user, "нужен доступ к грудной клетке!")
		return FALSE
	return TRUE

/obj/item/field_medical/proc/apply_to(mob/living/carbon/human/patient, mob/living/user)
	return

/// One independent minute of assisted circulation. The pump moves the patient's
/// own blood, does not deliver a breath, and never sets the heart's rhythm.
/obj/item/field_medical/cardiac_pump
	name = "нагрудный кардионасос"
	custom_price = 100
	desc = "Насос со сменной батареей. При остановке сердца закрепите его на груди. Поддерживает кровоток одну минуту. Нужна вентиляция."
	icon = 'icons/obj/medicine/cardiac_pump.dmi'
	icon_state = "pump"
	lefthand_file = 'icons/obj/medicine/cardiac_pump_left.dmi'
	righthand_file = 'icons/obj/medicine/cardiac_pump_right.dmi'
	var/const/charge_per_use = 5000
	var/obj/item/stock_parts/cell/cell
	var/mutable_appearance/chest_display
	var/mob/living/carbon/human/connected
	var/expires_at
	var/shutoff_timer

/obj/item/field_medical/cardiac_pump/Initialize(mapload)
	. = ..()
	cell = new /obj/item/stock_parts/cell/high/plus(src)
	update_icon(UPDATE_ICON_STATE)

/obj/item/field_medical/cardiac_pump/get_cell()
	return cell

/obj/item/field_medical/cardiac_pump/update_icon_state()
	if(connected)
		icon_state = "pump_active"
	else
		icon_state = cell?.charge >= charge_per_use ? "pump" : "pump_spent"
		if(ismob(loc))
			var/mob/holder = loc
			if(holder.is_in_hands(src))
				holder.update_held_items()

/obj/item/field_medical/cardiac_pump/examine(mob/user)
	. = ..()
	. += span_notice("На один запуск требуется [charge_per_use] ед. заряда.")
	if(!cell)
		. += span_warning("Батарейный отсек пуст. Вставьте батарею, нажав ею на насос.")
		return
	. += span_notice("Установлена [cell.declent_ru(NOMINATIVE)]. Заряд [cell.charge] из [cell.maxcharge] ед. Осталось запусков — [round(cell.charge / charge_per_use)].")
	. += span_notice("Чтобы извлечь батарею, нажмите Alt + ЛКМ по насосу.")

/obj/item/field_medical/cardiac_pump/attackby(obj/item/I, mob/user, params)
	if(!iscell(I))
		return ..()
	if(cell)
		balloon_alert(user, "сначала извлеките батарею!")
		return ATTACK_CHAIN_BLOCKED_ALL
	var/obj/item/stock_parts/cell/replacement = I
	if(replacement.maxcharge < charge_per_use)
		balloon_alert(user, "нужна ёмкость от [charge_per_use]!")
		return ATTACK_CHAIN_BLOCKED_ALL
	if(user.drop_transfer_item_to_loc(replacement, src))
		cell = replacement
		add_fingerprint(user)
		update_icon(UPDATE_ICON_STATE)
		balloon_alert(user, "батарея установлена")
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/field_medical/cardiac_pump/click_alt(mob/user)
	var/atom/target = connected || src
	if(!isliving(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || !user.Adjacent(target) || !target.IsReachableBy(user))
		return CLICK_ACTION_BLOCKING
	if(!cell)
		balloon_alert(user, "батарейный отсек пуст!")
		return CLICK_ACTION_BLOCKING
	if(!user.put_in_active_hand(cell) && !user.put_in_inactive_hand(cell))
		balloon_alert(user, "нужна свободная рука!")
		return CLICK_ACTION_BLOCKING
	add_fingerprint(user)
	return CLICK_ACTION_SUCCESS

/obj/item/field_medical/cardiac_pump/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone != cell)
		return
	cell = null
	if(connected)
		detach()
	else if(!QDELETED(src))
		update_icon(UPDATE_ICON_STATE)

/obj/item/field_medical/cardiac_pump/serialize()
	. = ..()
	.["pump_cell"] = cell ? "[cell.type]" : ""
	.["pump_charge"] = cell?.charge

/obj/item/field_medical/cardiac_pump/deserialize(list/data)
	. = ..()
	if(isnull(data["pump_cell"]))
		return
	QDEL_NULL(cell)
	var/cell_type = text2path(data["pump_cell"])
	if(ispath(cell_type, /obj/item/stock_parts/cell))
		cell = new cell_type(src)
		cell.charge = clamp(data["pump_charge"], 0, cell.maxcharge)
	update_icon(UPDATE_ICON_STATE)

/obj/item/field_medical/cardiac_pump/proc/show_on_chest()
	SIGNAL_HANDLER
	if(!connected)
		return
	if(!chest_display)
		chest_display = mutable_appearance(icon, "pump_mounted", ABOVE_MOB_LAYER, appearance_flags = RESET_COLOR)
	connected.add_overlay(chest_display)

/obj/item/field_medical/cardiac_pump/can_apply(mob/living/carbon/human/patient, mob/living/user, zone, silent = FALSE)
	if(!..())
		return FALSE
	var/obj/item/organ/internal/heart/heart = patient.get_organ_slot(INTERNAL_ORGAN_HEART)
	var/reason
	if(connected || patient.cardiac_pump)
		reason = "насос уже подключён!"
	else if(!cell)
		reason = "нет батареи!"
	else if(cell.charge < charge_per_use)
		reason = "нужно [charge_per_use] ед. заряда!"
	else if(patient.stat == DEAD || !heart || heart.is_dead() || heart.is_robotic() || heart.parent_organ_zone != zone)
		reason = "нет подходящего сердца!"
	else if(heart.beating)
		reason = "сердце уже работает!"
	if(reason && !silent)
		balloon_alert(user, reason)
	return !reason

/obj/item/field_medical/cardiac_pump/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	return part.limb_zone == BODY_ZONE_CHEST && can_apply(part.owner, helper, BODY_ZONE_CHEST, silent = TRUE)

/obj/item/field_medical/cardiac_pump/apply_to(mob/living/carbon/human/patient, mob/living/user)
	if(!can_apply(patient, user, BODY_ZONE_CHEST) || !user.drop_transfer_item_to_loc(src, patient))
		return FALSE
	// Pay once, after the installation delay and the item transfer both succeed.
	if(!cell?.use(charge_per_use))
		if(!QDELETED(src) && loc == patient)
			forceMove(get_turf(patient))
		return FALSE
	connected = patient
	connected.cardiac_pump = src
	connected.recovering_organs = FALSE
	expires_at = world.time + 1 MINUTES
	shutoff_timer = addtimer(CALLBACK(src, PROC_REF(detach)), 1 MINUTES, TIMER_STOPPABLE)
	RegisterSignals(patient, list(COMSIG_LIVING_DEATH, COMSIG_QDELETING), PROC_REF(detach))
	RegisterSignal(patient, COMSIG_CARBON_LOSE_ORGAN, PROC_REF(check_organ))
	RegisterSignal(patient, COMSIG_ATOM_EXAMINE, PROC_REF(examine_patient))
	RegisterSignal(patient, COMSIG_HUMAN_REGENERATE_ICONS, PROC_REF(show_on_chest))
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(check_connection))
	update_icon(UPDATE_ICON_STATE)
	show_on_chest()
	patient.visible_message(span_notice("На груди [patient.declent_ru(GENITIVE)] заработал кардионасос."))
	to_chat(user, span_notice("Насос подключён на минуту. Обеспечьте вентиляцию и проверьте состояние органов."))
	SEND_SIGNAL(patient, COMSIG_HUMAN_SURFACE_CHANGED)
	return TRUE

/obj/item/field_medical/cardiac_pump/proc/readout()
	return "Нагрудный насос работает. До отключения [max(0, CEILING((expires_at - world.time) / (1 SECONDS), 1))] с."

/obj/item/field_medical/cardiac_pump/proc/examine_patient(mob/living/carbon/human/patient, mob/viewer, list/lines)
	SIGNAL_HANDLER
	lines += span_notice(readout())
	if(viewer.Adjacent(patient))
		lines += span_notice("Чтобы отключить насос и извлечь батарею, выберите грудь и нажмите Alt + ЛКМ. При наружном кровотечении на груди это действие зажимает рану.")

/obj/item/field_medical/cardiac_pump/proc/check_organ(mob/living/carbon/human/patient, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(istype(organ, /obj/item/organ/internal/heart) || ischest(organ))
		detach()

/obj/item/field_medical/cardiac_pump/proc/check_connection()
	SIGNAL_HANDLER
	if(loc != connected)
		detach()

/obj/item/field_medical/cardiac_pump/proc/detach()
	SIGNAL_HANDLER
	var/mob/living/carbon/human/patient = connected
	if(!patient)
		return
	connected = null
	expires_at = null
	if(shutoff_timer)
		deltimer(shutoff_timer)
		shutoff_timer = null
	UnregisterSignal(src, COMSIG_MOVABLE_MOVED)
	UnregisterSignal(patient, list(COMSIG_LIVING_DEATH, COMSIG_QDELETING, COMSIG_CARBON_LOSE_ORGAN, COMSIG_ATOM_EXAMINE, COMSIG_HUMAN_REGENERATE_ICONS))
	if(!QDELETED(patient))
		patient.cut_overlay(chest_display)
	chest_display = null
	if(patient.cardiac_pump == src)
		patient.cardiac_pump = null
		// Pump assistance must not be banked as recent manual compressions.
		if(world.time - patient.last_compression >= 6 SECONDS)
			var/obj/item/organ/internal/heart/heart = patient.get_organ_slot(INTERNAL_ORGAN_HEART)
			if(heart)
				heart.resuscitation_seconds = 0
	if(!QDELETED(patient))
		SEND_SIGNAL(patient, COMSIG_HUMAN_SURFACE_CHANGED)
	if(QDELETED(src))
		return
	update_icon(UPDATE_ICON_STATE)
	if(loc == patient)
		forceMove(get_turf(patient))
		visible_message(span_warning("Нагрудный кардионасос отключается и падает на пол."))

/obj/item/field_medical/cardiac_pump/Destroy()
	detach()
	QDEL_NULL(cell)
	return ..()

/obj/item/field_medical/decompression_needle
	name = "декомпрессионная игла"
	desc = "Одноразовый инструмент для сброса скопившегося в груди воздуха."
	icon_state = "needle"
	w_class = WEIGHT_CLASS_TINY

/obj/item/field_medical/decompression_needle/apply_to(mob/living/carbon/human/patient, mob/living/user)
	var/obj/item/organ/external/chest/chest = patient.get_organ(BODY_ZONE_CHEST)
	if(!chest.pleural_air)
		balloon_alert(user, "скопления воздуха нет!")
		return
	chest.pleural_air = max(0, chest.pleural_air - 0.65)
	balloon_alert(user, "давление снижено")
	qdel(src)

/obj/item/field_medical/chest_drain
	name = "грудной дренаж"
	desc = "Постепенно отводит воздух и кровь, пока сборник рядом с пациентом. Используйте в руке, чтобы отсоединить."
	icon_state = "chest_drain"
	var/collected_blood = 0
	var/blood_flow = 0
	var/bubbling = FALSE
	var/obj/item/organ/external/chest/connected_chest

/obj/item/field_medical/chest_drain/proc/is_connected(obj/item/organ/external/chest/chest)
	var/mob/living/carbon/human/patient = chest?.owner
	var/turf/bag_turf = get_turf(src)
	var/turf/patient_turf = get_turf(patient)
	if(!patient || chest != connected_chest || patient.get_organ(BODY_ZONE_CHEST) != chest)
		return FALSE
	return (isturf(loc) || ismob(loc)) && bag_turf && patient_turf && bag_turf.Adjacent(patient_turf)

/obj/item/field_medical/chest_drain/proc/disconnect()
	if(connected_chest?.attached_drain == src)
		connected_chest.attached_drain = null
	connected_chest = null
	bubbling = FALSE
	blood_flow = 0

/obj/item/field_medical/chest_drain/apply_to(mob/living/carbon/human/patient, mob/living/user)
	var/obj/item/organ/external/chest/chest = patient.get_organ(BODY_ZONE_CHEST)
	if(connected_chest && !is_connected(connected_chest))
		disconnect()
	if(connected_chest || chest.attached_drain)
		balloon_alert(user, "дренаж уже подключён!")
		return
	connected_chest = chest
	chest.attached_drain = src
	balloon_alert(user, "дренаж подключён")

/obj/item/field_medical/chest_drain/attack_self(mob/user)
	if(connected_chest)
		disconnect()
		balloon_alert(user, "дренаж отсоединён")

/obj/item/field_medical/chest_drain/examine(mob/user)
	. = ..()
	. += span_notice("В сборнике [round(collected_blood, 0.1)] ед. крови.")
	if(is_connected(connected_chest))
		. += span_notice(flow_description())
		. += span_notice("Дренаж подключён к [connected_chest.owner.declent_ru(DATIVE)].")

/obj/item/field_medical/chest_drain/proc/flow_description()
	var/flow = blood_flow > 0.01 ? "Поступает кровь ([round(blood_flow * 60, 0.1)] ед/мин)." : "Притока крови не видно."
	return "[flow] [bubbling ? "В трубке видны пузырьки воздуха." : "Пузырьков воздуха нет."]"

/obj/item/field_medical/chest_drain/Destroy()
	disconnect()
	return ..()

/obj/item/field_medical/bag_mask
	name = "мешок Амбу"
	desc = "При каждом сжатии подаёт окружающий газ пациенту через лицевую маску."
	icon_state = "bag_mask"
	application_delay = 3 SECONDS

/obj/item/field_medical/bag_mask/can_apply(mob/living/carbon/human/patient, mob/living/user, zone, silent = FALSE)
	var/obj/item/organ/internal/lungs/lungs = patient.get_organ_slot(INTERNAL_ORGAN_LUNGS)
	if(!patient.uses_field_trauma() || patient.stat == DEAD || HAS_TRAIT(patient, TRAIT_NO_BREATH) || !patient.cpr_airway_accessible() || !istype(lungs) || lungs.is_dead())
		if(!silent)
			balloon_alert(user, "вентиляция невозможна!")
		return FALSE
	return TRUE

/obj/item/field_medical/bag_mask/apply_to(mob/living/carbon/human/patient, mob/living/user)
	var/obj/item/organ/internal/lungs/lungs = patient.get_organ_slot(INTERNAL_ORGAN_LUNGS)
	var/turf/location = get_turf(patient)
	lungs.sample_field_atmosphere(patient, location?.get_air(), assisted = TRUE)
	balloon_alert(user, "мешок сжат")
