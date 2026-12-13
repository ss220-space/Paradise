/**
 * Whether or not a mob can feel pain.
 *
 * Returns TRUE if the mob can feel pain, FALSE otherwise
 */
/mob/proc/has_pain()
	if(stat)
		return FALSE

	return TRUE

/mob/living/carbon/has_pain()
	return ..() && pain_sensitivity() > 0

/mob/living/carbon/proc/pain_sensitivity(reduction = shock_reduction())
	if(HAS_TRAIT(src, TRAIT_NO_PAIN))
		return 0
	return clamp(1 - reduction / MIN_SHOCK_REDUCTION, 0, 1)

// partname is the name of a body part
// amount is a num from 1 to 100
/mob/living/carbon/proc/pain(partname, amount, analgesia_applied = FALSE)
	if(!client?.prefs)
		return
	if(!analgesia_applied)
		var/mob/living/carbon/human/patient = src
		if(istype(patient) && patient.uses_field_trauma())
			amount = round(amount * pain_sensitivity())
			if(!amount)
				return
		else if(reagents.has_reagent(/datum/reagent/medicine/sal_acid))
			return

	if(!has_pain())
		return

	if(!COOLDOWN_FINISHED(src, pain_cd))
		return

	var/msg
	switch(amount)
		if(1 to 10)
			msg = span_userdanger("<b>Вы чувствуете боль в [partname].</b>")

		if(11 to 90)
			msg = span_userdanger(span_bold(span_fontsize2("<b>Вы чувствуете сильную боль в [partname]!")))

		if(91 to INFINITY)
			msg = span_userdanger(span_bold(span_fontsize3("Ох чёрт! Вы чувствуете невыносимую боль в [partname]!")))

	if(msg && (msg != last_pain_message || prob(10)))
		last_pain_message = msg
		if(client.prefs.toggles3 & PREFTOGGLE_3_PAIN_BLURB)
			pain_blurb(msg)
		else
			to_chat(src, msg)

	COOLDOWN_START(src, pain_cd, (client.prefs.toggles3 & PREFTOGGLE_3_PAIN_BLURB ? 30 SECONDS : 10 SECONDS) - amount)

// message is the custom message to be displayed
/mob/living/carbon/proc/custom_pain(message)
	if(!client?.prefs || !has_pain())
		return

	if(client.prefs.toggles3 & PREFTOGGLE_3_PAIN_BLURB && !COOLDOWN_FINISHED(src, pain_cd))
		return

	// Anti message spam checks
	if(!message || message == last_pain_message && !COOLDOWN_FINISHED(src, pain_cd))
		COOLDOWN_START(src, pain_cd, (client.prefs.toggles3 & PREFTOGGLE_3_PAIN_BLURB ? 30 SECONDS : 10 SECONDS))
		return

	last_pain_message = message
	if(client.prefs.toggles3 & PREFTOGGLE_3_PAIN_BLURB)
		pain_blurb(message)
	else
		to_chat(src, span_userdanger("[message]"))

	COOLDOWN_START(src, pain_cd, client.prefs.toggles3 & PREFTOGGLE_3_PAIN_BLURB ? 30 SECONDS : 10 SECONDS)

/obj/item/organ/proc/can_signal_pain()
	return !hidden_pain && !(status & (ORGAN_DEAD|ORGAN_ROBOT))

/mob/living/carbon/human/proc/handle_pain()
	// not when sleeping

	if(stat != CONSCIOUS)
		return

	var/maxdam = 0
	var/sensitivity = pain_sensitivity()
	if(!sensitivity)
		return
	var/field_profile = uses_field_trauma()
	var/obj/item/organ/external/damaged_organ = null
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(!bodypart.can_signal_pain())
			continue

		var/dam = field_profile ? round(bodypart.wound_pain() * sensitivity) : bodypart.get_damage()
		// make the choice of the organ depend on damage,
		// but also sometimes use one of the less damaged ones
		if(dam > maxdam && (maxdam == 0 || prob(70)))
			damaged_organ = bodypart
			maxdam = dam

	if(damaged_organ)
		pain(damaged_organ.declent_ru_base(PREPOSITIONAL), maxdam, analgesia_applied = field_profile)

	// Damage to internal organs hurts a lot.
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		if(!organ.can_signal_pain())
			continue

		if(organ.damage < 2 || !prob(2))
			continue

		var/obj/item/organ/external/parent = get_organ(organ.parent_organ_zone)
		if(!parent)
			continue
		custom_pain("Вы чувствуете острую боль в [parent.declent_ru(PREPOSITIONAL)].")
