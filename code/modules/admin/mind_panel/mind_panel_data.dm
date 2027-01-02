/// Critical items owned by the mind, in the shape used by the mind panel.
/datum/mind_panel/proc/build_critical_items()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	return get_mind_critical_items(mind)

/// Objectives in a form the panel can render without parsing administrator HTML.
/datum/mind_panel/proc/build_objectives()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	for(var/datum/objective/objective as anything in mind.get_all_objectives())
		. += list(list(
			"ref" = objective.UID(),
			"text" = objective.explanation_text,
			"completed" = objective.completed,
		))

/// Uplink controls are shown only for minds that can have a syndicate uplink.
/datum/mind_panel/proc/build_uplink(mob/user)
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(!ishuman(mind.current))
		return .
	if(!((mind in SSticker.mode.head_revolutionaries) || mind.has_antag_datum(/datum/antagonist/traitor) || mind.has_antag_datum(/datum/antagonist/nuclear_operative)))
		return .

	var/list/parts = list(text_part("Uplink:"), button_part("give", "common", "uplink"))
	var/obj/item/uplink/hidden/suplink = mind.find_syndicate_uplink()
	if(suplink)
		parts += list(button_part("take", "common", "takeuplink"))
		parts += list(text_part(", "))
		if(user.client?.holder?.rights & (R_SERVER|R_EVENT))
			parts += list(button_part("[suplink.uses] crystals", "common", "crystals"))
		else
			parts += list(text_part("[suplink.uses] crystals"))
	add_line(., parts)
	if(suplink)
		var/list/code_parts = build_uplink_code(suplink)
		if(length(code_parts))
			add_line(., code_parts)

/// Returns the line parts with the passcode or frequency that unlocks the hidden uplink, or an empty list when there is none.
/datum/mind_panel/proc/build_uplink_code(obj/item/uplink/hidden/uplink)
	var/atom/holder = uplink.loc
	if(is_pda(holder))
		var/obj/item/pda/pda_holder = holder
		if(pda_holder.lock_code)
			return list(text_part("Uplink code: [pda_holder.lock_code]"))
	else if(isradio(holder))
		var/obj/item/radio/radio_holder = holder
		if(radio_holder.traitor_frequency)
			return list(text_part("Uplink frequency: [format_frequency(radio_holder.traitor_frequency)]"))
	return list()

/datum/mind_panel/proc/build_implant()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	var/mob/living/carbon/human/H = mind.current
	if(isertmindshielded(H))
		return list(line(list(
			text_part("ERT Mindshield Implant:"),
			button_part("Remove", "implant", "ertremove"),
			text_part("ERT Implanted", "success"),
		)))
	if(ismindshielded(H))
		return list(line(list(
			text_part("Mindshield Implant:"),
			button_part("Remove", "implant", "remove"),
			text_part("Implanted", "success"),
		)))
	return list(line(list(
		text_part("Mindshield Implant:"),
		text_part("No Implant", "muted"),
		button_part("Implant [H.p_them()]!", "implant", "add"),
		text_part("or"),
		button_part("ERT implant [H.p_them()]!", "implant", "ertadd"),
	)))

/datum/mind_panel/proc/build_revolution()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	var/mob/living/carbon/human/H = mind.current
	. = list()
	if(mind in SSticker.mode.head_revolutionaries)
		var/list/parts = list(
			button_part("no", "revolution", "clear"),
			text_part("HEADREV", "danger"),
			button_part("rev", "revolution", "rev"),
			button_part("Reequip", "revolution", "reequip"),
			text_part("(gives security HUD and spray can).", "muted"),
		)
		add_line(., parts)
		if(!length(mind.objectives))
			add_line(., list(text_part("Objectives are empty!", "warning"), button_part("Set to kill all heads", "revolution", "autoobjectives")))
	else if(mind in SSticker.mode.revolutionaries)
		add_line(., list(
			button_part("no", "revolution", "clear"),
			button_part("headrev", "revolution", "headrev"),
			text_part("REV", "danger"),
		))
	else if(ismindshielded(H))
		add_line(., list(text_part("NO", "muted"), text_part("headrev"), text_part("rev")))
	else
		add_line(., list(
			text_part("NO", "muted"),
			button_part("headrev", "revolution", "headrev"),
			button_part("rev", "revolution", "rev"),
		))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_REV)))

/datum/mind_panel/proc/build_cult()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(mind in SSticker.mode.cult)
		add_line(., list(
			button_part("no", "cult", "clear"),
			text_part("CULTIST", "danger"),
		))
		add_line(., list(
			text_part("Give"),
			button_part("dagger", "cult", "dagger"),
			button_part("runedmetal", "cult", "runedmetal"),
		))
	else
		add_line(., list(text_part("NO", "muted"), button_part("cultist", "cult", "cultist")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_CULTIST)))

/datum/mind_panel/proc/build_clockwork()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(mind in SSticker.mode.clockwork_cult)
		add_line(., list(
			button_part("no", "clock", "clear"),
			text_part("CLOCKER", "danger"),
		))
		add_line(., list(
			text_part("Give"),
			button_part("clockslab", "clock", "clockslab"),
			button_part("brassmetal", "clock", "brassmetal"),
		))
	else
		add_line(., list(text_part("NO", "muted"), button_part("clocker", "clock", "clocker")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_CLOCKER)))

/datum/mind_panel/proc/build_siliclock()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(isrobot(mind.current))
		if(mind in SSticker.mode.clockwork_cult)
			add_line(., list(
				button_part("no", "siliclock", "clearrobot"),
				text_part("CLOCKER", "danger"),
			))
		else
			add_line(., list(text_part("NO", "muted"), button_part("clocker", "siliclock", "clockrobot")))
	else if(isAI(mind.current))
		if(mind in SSticker.mode.clockwork_cult)
			add_line(., list(text_part("no", "muted"), text_part("CLOCKER", "danger")))
		else
			add_line(., list(text_part("NO", "muted"), button_part("clocker", "siliclock", "clockai")))
			add_line(., list(text_part("By making AI clocker, all its slave cyborgs will also become clockers! The process cannot be undone!", "danger")))

/datum/mind_panel/proc/build_wizard()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/button_row = list(
		button_part("To lair", "wizard", "lair"),
		button_part("undress", "common", "undress"),
		button_part("dress up", "wizard", "dressup"),
		button_part("let choose name", "wizard", "name"),
	)
	if(mind in SSticker.mode.wizards)
		add_line(., list(
			text_part("WIZARD", "danger"),
			button_part("no", "wizard", "clear"),
		))
		add_line(., button_row)
		if(!length(mind.objectives))
			add_line(., list(text_part("Objectives are empty!", "warning"), button_part("Randomize!", "wizard", "autoobjectives")))
	else if(mind in SSticker.mode.apprentices)
		add_line(., list(
			text_part("WIZARD APPRENTICE", "danger"),
			button_part("no", "wizard", "clear"),
		))
		add_line(., button_row)
		if(!length(mind.objectives))
			add_line(., list(text_part("Objectives are empty!", "warning"), button_part("Randomize!", "wizard", "autoobjectives")))
	else
		add_line(., list(
			text_part("NO", "muted"),
			button_part("wizard", "wizard", "wizard"),
			button_part("apprentice", "wizard", "apprentice"),
		))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_WIZARD)))

/datum/mind_panel/proc/build_changeling()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/datum/antagonist/changeling/cling = mind.has_antag_datum(/datum/antagonist/changeling)
	if(cling)
		add_line(., list(
			text_part("CHANGELING", "danger"),
			button_part("no", "changeling", "clear"),
		))
		if(!length(cling.objectives))
			add_line(., list(text_part("Objectives are empty!", "warning"), button_part("Randomize!", "changeling", "autoobjectives")))
		if(length(cling.absorbed_dna))
			var/datum/dna/DNA = cling.absorbed_dna[1]
			if(mind.current.real_name != DNA.real_name)
				add_line(., list(button_part("Transform to initial appearance.", "changeling", "initialdna")))
	else
		add_line(., list(button_part("changeling", "changeling", "changeling"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_CHANGELING)))

/datum/mind_panel/proc/build_vampire()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/datum/antagonist/vampire/vamp = mind.has_antag_datum(/datum/antagonist/vampire)
	if(vamp)
		add_line(., list(
			text_part(is_goon_vampire(mind) ? "GOON VAMPIRE" : "VAMPIRE", "danger"),
			button_part("no", "vampire", "clear"),
		))
		add_line(., list(
			text_part("Usable blood:"),
			button_part("[vamp.bloodusable]", "vampire", "edit_usable_blood"),
			text_part("Total blood:"),
			button_part("[vamp.bloodtotal]", "vampire", "edit_total_blood"),
		))
		var/has_subclass = !QDELETED(vamp.subclass)
		add_line(., list(
			text_part("Subclass:"),
			button_part(has_subclass ? capitalize(vamp.subclass.name) : "None", "vampire", "change_subclass"),
		))
		add_line(., list(
			text_part("Diablerie level:"),
			button_part(vamp.diablerie ? "[vamp.diablerie.diablerie_count]" : "Нет", "vampire", "diablerie_level"),
		))
		if(has_subclass)
			add_line(., list(
				text_part("Force full power:"),
				button_part(vamp.subclass.full_power_override ? "Yes" : "No", "vampire", "full_power_override"),
			))
			if(istype(vamp.subclass, /datum/vampire_subclass/bestia) || istype(vamp.subclass, /datum/vampire_subclass/ancient))
				add_line(., list(
					text_part("Hearts:"),
					button_part("[vamp.subclass.trophies[INTERNAL_ORGAN_HEART]]", "vampire", "edit_hearts"),
					text_part("Lungs:"),
					button_part("[vamp.subclass.trophies[INTERNAL_ORGAN_LUNGS]]", "vampire", "edit_lungs"),
					text_part("Livers:"),
					button_part("[vamp.subclass.trophies[INTERNAL_ORGAN_LIVER]]", "vampire", "edit_livers"),
					text_part("Kidneys:"),
					button_part("[vamp.subclass.trophies[INTERNAL_ORGAN_KIDNEYS]]", "vampire", "edit_kidneys"),
					text_part("Eyes:"),
					button_part("[vamp.subclass.trophies[INTERNAL_ORGAN_EYES]]", "vampire", "edit_eyes"),
					text_part("Ears:"),
					button_part("[vamp.subclass.trophies[INTERNAL_ORGAN_EARS]]", "vampire", "edit_ears"),
				))
		if(!length(vamp.objectives))
			add_line(., list(text_part("Objectives are empty!", "warning"), button_part("Randomize!", "vampire", "autoobjectives")))
	else
		var/list/parts = list(
			button_part("vampire", "vampire", "vampire"),
			button_part("goon vampire", "vampire", "goonvampire"),
			text_part("NO", "muted"),
		)
		if(mind.current.HasDisease(/datum/disease/virus/blood_plague))
			parts += list(button_part("dis-infect", "vampire", "vampirevirusno", "danger"))
		else
			parts += list(button_part("infect", "vampire", "vampirevirus"))
		add_line(., parts)
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_VAMPIRE)))
	if(mind.has_antag_datum(/datum/antagonist/mindslave/thrall))
		add_line(., list(text_part("Enthralled:"), text_part("THRALL", "danger"), button_part("no", "vampthrall", "clear")))
	else
		add_line(., list(text_part("Enthralled:"), text_part("thrall", "muted"), text_part("NO", "muted")))

/datum/mind_panel/proc/build_nuclear()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(mind.has_antag_datum(/datum/antagonist/nuclear_operative))
		add_line(., list(
			text_part("OPERATIVE", "danger"),
			button_part("no", "nuclear", "clear"),
		))
		add_line(., list(
			button_part("To shuttle", "nuclear", "lair"),
			button_part("undress", "common", "undress"),
			button_part("dress up", "nuclear", "dressup"),
		))
		var/code = GLOB.nuke_codes[/obj/machinery/nuclearbomb/syndicate]
		if(code)
			add_line(., list(text_part("Syndicate Code is [code].")))
	else
		add_line(., list(button_part("operative", "nuclear", "nuclear"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_OPERATIVE)))

/datum/mind_panel/proc/build_shadowling()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(mind in SSticker.mode.shadows)
		add_line(., list(
			text_part("SHADOWLING", "danger"),
			text_part("thrall", "muted"),
			button_part("no", "shadowling", "clear"),
		))
	else if(mind in SSticker.mode.shadowling_thralls)
		add_line(., list(
			text_part("Shadowling", "muted"),
			text_part("THRALL", "danger"),
			button_part("no", "shadowling", "clear"),
		))
	else
		add_line(., list(
			button_part("shadowling", "shadowling", "shadowling"),
			button_part("thrall", "shadowling", "thrall"),
			text_part("NO", "muted"),
		))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_SHADOWLING)))

/datum/mind_panel/proc/build_abductor()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(mind in SSticker.mode.abductors)
		add_line(., list(
			text_part("ABDUCTOR", "danger"),
			button_part("no", "abductor", "clear"),
			button_part("undress", "common", "undress"),
			button_part("equip", "abductor", "equip"),
		))
	else
		add_line(., list(button_part("abductor", "abductor", "abductor"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_ABDUCTOR)))

/datum/mind_panel/proc/build_ninja()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/datum/antagonist/ninja/ninja_datum = mind.has_antag_datum(/datum/antagonist/ninja)
	if(ninja_datum)
		add_line(., list(
			text_part("Ninja", "danger"),
			button_part("no", "ninja", "clear"),
		))
		add_line(., list(
			button_part("To dojo", "ninja", "dojo"),
			button_part("undress", "common", "undress"),
			button_part("dress up", "ninja", "dressup"),
			button_part("let choose name", "ninja", "name"),
		))
		if(!length(ninja_datum.objectives))
			add_line(., list(text_part("Objectives are empty!", "warning"), button_part("Randomize!", "ninja", "autoobjectives")))
	else
		add_line(., list(button_part("ninja", "ninja", "ninja"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_NINJA)))

/datum/mind_panel/proc/build_devil()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/datum/antagonist/devil/devilinfo = mind.has_antag_datum(/datum/antagonist/devil)
	if(devilinfo)
		add_line(., list(
			text_part("DEVIL", "danger"),
			button_part("no", "devil", "clear"),
		))
		add_line(., list(button_part("Devil panel", "devil", "panel")))
		add_line(., list(button_part("Increase rank", "devil", "rank")))
	else if(mind.has_antag_datum(/datum/antagonist/sintouched))
		add_line(., list(text_part("SINTOUCHED", "danger"), button_part("no", "devil", "clear")))
	else
		add_line(., list(button_part("devil", "devil", "devil"), button_part("sintouched", "devil", "sintouched")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_DEVIL)))

/datum/mind_panel/proc/build_space_dragon()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(mind.has_antag_datum(/datum/antagonist/space_dragon))
		add_line(., list(text_part("SPACE DRAGON", "danger"), button_part("no", "space_dragon", "clear")))
	else
		add_line(., list(button_part("space dragon", "space_dragon", "space_dragon"), text_part("NO", "muted")))

/datum/mind_panel/proc/build_eventmisc()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	if(mind in SSticker.mode.eventmiscs)
		return list(line(list(text_part("YES", "success"), button_part("no", "eventmisc", "clear"))))
	return list(line(list(button_part("Event Role", "eventmisc", "eventmisc"), text_part("NO", "muted"))))

/datum/mind_panel/proc/build_blob()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(isblobinfected(mind))
		add_line(., list(
			text_part("BLOB", "danger"),
			button_part("deblobize", "blob", "clear"),
			button_part("burst blob", "blob", "burst"),
		))
	else if(isblobovermind(mind))
		var/mob/camera/blob/blob_overmind = mind.current
		if(istype(blob_overmind))
			add_line(., list(text_part("BLOB Overmind", "danger")))
			add_line(., list(
				text_part("Total points:"),
				button_part("[blob_overmind.blob_points]", "blob", "set_points"),
				text_part("/[blob_overmind.max_blob_points]"),
			))
			add_line(., list(text_part("Infinity points:"), button_part(blob_overmind.is_infinity ? "ON" : "OFF", "blob", "inf_points")))
			add_line(., list(text_part("Blob strain:"), button_part(blob_overmind.blobstrain ? blob_overmind.blobstrain.name : "None", "blob", "select_strain")))
	else if(isblobminion(mind))
		add_line(., list(text_part("BLOB Minion", "danger")))
	else if(mind.current.can_be_blob())
		add_line(., list(button_part("blobize", "blob", "blob"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_BLOB)))

/datum/mind_panel/proc/build_terrors()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/datum/antagonist/terror_spider/spider_datum = mind.has_antag_datum(/datum/antagonist/terror_spider)
	if(spider_datum)
		add_line(., list(text_part("[spider_datum.spider_category]", "danger")))
	else
		add_line(., list(button_part("datumise", "terror", "datumise"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_TERROR_SPIDER)))

/datum/mind_panel/proc/build_swarmers()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/datum/antagonist/swarmer/swarmer_datum = mind.has_antag_datum(/datum/antagonist/swarmer)
	if(swarmer_datum)
		add_line(., list(text_part("Свармер", "danger")))
	else
		add_line(., list(button_part("datumise", "swarmer", "datumise"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_SWARMER)))

/datum/mind_panel/proc/build_xenomorphs()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/datum/antagonist/xenomorph/xeno_datum = mind.has_antag_datum(/datum/antagonist/xenomorph)
	if(xeno_datum)
		add_line(., list(text_part("[xeno_datum.antag_menu_name]", "danger")))
	else
		add_line(., list(button_part("datumise", "xenomorph", "datumise"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_ALIEN)))

/datum/mind_panel/proc/build_traitor()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/datum/antagonist/traitor/traitor_datum = mind.has_antag_datum(/datum/antagonist/traitor)
	if(traitor_datum)
		add_line(., list(
			text_part("TRAITOR", "danger"),
			button_part("no", "traitor", "clear"),
		))
		if(!length(traitor_datum.objectives))
			add_line(., list(text_part("Objectives are empty!", "warning"), button_part("Randomize!", "traitor", "autoobjectives")))
	else
		add_line(., list(button_part("traitor", "traitor", "traitor"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_TRAITOR)))
	. += build_contractor(traitor_datum)
	var/list/parts = list(text_part("mindslaved:"))
	if(mind.has_antag_datum(/datum/antagonist/mindslave, FALSE))
		parts += list(text_part("MINDSLAVE", "danger"), button_part("no", "mindslave", "clear"))
	else
		parts += list(text_part("mindslave", "muted"), text_part("NO", "muted"))
	add_line(., parts)

/datum/mind_panel/proc/build_contractor(datum/antagonist/traitor/traitor_datum)
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	add_line(., list(text_part("contractor:")))
	var/datum/antagonist/contractor/C = mind.has_antag_datum(/datum/antagonist/contractor)
	if(traitor_datum?.contractor_pending)
		var/status
		var/status_tone
		var/obj/item/contractor_uplink/contractor_uplink = C?.contractor_uplink_ref?.resolve()
		if(contractor_uplink)
			status = "CONTRACTOR"
			status_tone = "danger"
		else if(world.time >= traitor_datum.contractor_pending.offer_deadline)
			status = "CONTRACTOR (EXPIRED)"
			status_tone = "warning"
		else
			status = "CONTRACTOR (PENDING)"
			status_tone = "warning"
		add_line(., list(text_part(status, status_tone), button_part("no", "contractor", "clear")))
		if(contractor_uplink)
			if(contractor_uplink.hub.contracts)
				var/count = 1
				for(var/co in contractor_uplink.hub.contracts)
					var/datum/syndicate_contract/CO = co
					var/list/extra = list("cuid" = CO.UID())
					var/list/parts = list(
						text_part("Contract #[count++]:"),
						button_part(CO.contract.target?.name || "Invalid target!", "contractor", "target", null, extra),
						button_part("locations", "contractor", "locations", null, extra),
						button_part("more", "contractor", "other", null, extra),
					)
					switch(CO.status)
						if(CONTRACT_STATUS_INVALID)
							parts += list(text_part("INVALID", "danger"))
						if(CONTRACT_STATUS_INACTIVE)
							parts += list(text_part("inactive", "muted"))
						if(CONTRACT_STATUS_ACTIVE)
							parts += list(
								text_part("ACTIVE", "warning"),
								button_part("interrupt", "contractor", "interrupt", null, extra),
								button_part("fail", "contractor", "fail", "danger", extra),
							)
						if(CONTRACT_STATUS_COMPLETED)
							parts += list(text_part("COMPLETED", "success"))
						if(CONTRACT_STATUS_FAILED)
							parts += list(text_part("FAILED", "danger"))
					add_line(., parts)
				add_line(., list(button_part("Add Contract", "contractor", "add")))
				add_line(., list(text_part("Claimable TC:"), button_part("[contractor_uplink.hub.reward_tc_available]", "contractor", "tc")))
				add_line(., list(text_part("Available Rep:"), button_part("[contractor_uplink.hub.rep]", "contractor", "rep")))
			else
				add_line(., list(text_part("Has not logged in to contractor uplink", "muted")))
	else if(traitor_datum)
		if(mind.find_syndicate_uplink())
			add_line(., list(button_part("contractor", "contractor", "contractor"), text_part("NO", "muted")))
		else
			add_line(., list(text_part("contractor", "muted"), text_part("NO", "muted"), text_part("No Uplink", "muted")))
	else
		add_line(., list(text_part("contractor", "muted"), text_part("NO", "muted")))

/datum/mind_panel/proc/build_malf_ai()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/datum/antagonist/malf_ai/malf_datum = mind.has_antag_datum(/datum/antagonist/malf_ai)
	if(malf_datum)
		add_line(., list(
			text_part("MALF AI", "danger"),
			button_part("no", "malf_ai", "clear"),
		))
		if(!length(malf_datum.objectives))
			add_line(., list(text_part("Objectives are empty!", "warning"), button_part("Randomize!", "malf_ai", "autoobjectives")))
	else
		add_line(., list(button_part("malf AI", "malf_ai", "malf_ai"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_MALF_AI)))

/datum/mind_panel/proc/build_thief()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/datum/antagonist/thief/thief_datum = mind.has_antag_datum(/datum/antagonist/thief)
	if(thief_datum)
		var/list/parts = list(text_part("THIEF", "danger"), button_part("no", "thief", "clear"))
		if(ishuman(mind.current))
			parts += list(button_part("Equip", "thief", "equip"))
		add_line(., parts)
		if(!length(thief_datum.objectives))
			add_line(., list(text_part("Objectives are empty!", "warning"), button_part("Randomize!", "thief", "autoobjectives")))
	else
		add_line(., list(button_part("thief", "thief", "thief"), text_part("NO", "muted")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_THIEF)))

/datum/mind_panel/proc/build_silicon()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	var/mob/living/silicon/silicon = mind.current
	add_line(., list(
		text_part("Current Laws:"),
		text_part(silicon.laws.name, "muted"),
		button_part("Law Manager", "silicon", "lawmanager"),
	))
	var/mob/living/silicon/robot/robot = mind.current
	if(istype(robot))
		add_line(., list(
			text_part("Cyborg Module:"),
			text_part(robot.module ? "[robot.module]" : "None", "muted"),
			button_part("Borg Panel", "silicon", "borgpanel"),
		))
		if(robot.emagged)
			add_line(., list(text_part("Cyborg: Is emagged!", "danger"), button_part("Unemag!", "silicon", "unemag")))
		if(robot.laws.zeroth_law)
			add_line(., list(text_part("0th law: [robot.laws.zeroth_law?.law]")))
	var/mob/living/silicon/ai/ai = mind.current
	if(istype(ai) && length(ai.connected_robots))
		var/n_e_robots = 0
		for(var/mob/living/silicon/robot/R in ai.connected_robots)
			if(R.emagged)
				n_e_robots++
		add_line(., list(
			text_part("[n_e_robots] of [length(ai.connected_robots)] slaved cyborgs are emagged."),
			button_part("Unemag", "silicon", "unemagcyborgs"),
		))

/datum/mind_panel/proc/build_vox_raider()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(mind.has_antag_datum(/datum/antagonist/vox_raider))
		add_line(., list(text_part("VOX RAIDER", "danger"), button_part("Remove", "vox_raider", "clear")))
		add_line(., list(button_part("To Vox Base", "vox_raider", "landmark")))
		add_line(., list(button_part("Equip", "vox_raider", "equip")))
		add_line(., list(button_part("Transform body", "vox_raider", "body")))
	else
		add_line(., list(button_part("Make Vox Raider", "vox_raider", "make")))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_VOX_RAIDER)))

/datum/mind_panel/proc/build_zombie()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()
	. = list()
	if(mind.has_antag_datum(/datum/antagonist/zombie))
		add_line(., list(button_part("no", "zombie", "clear"), text_part("ZOMBIE", "danger")))
		return .
	if(mind.current.HasDisease(/datum/disease/virus/zombie))
		add_line(., list(
			text_part("NO", "muted"),
			button_part("zombie", "zombie", "zombie"),
			button_part("dis-infect", "zombie", "zombievirusno", "danger"),
		))
	else
		add_line(., list(
			text_part("NO", "muted"),
			button_part("zombie", "zombie", "zombie"),
			button_part("infect", "zombie", "zombievirus"),
		))
	add_line(., list(text_part("Prefs:"), role_preference_part(ROLE_ZOMBIE)))

/// Returns TRUE if the target mind currently holds the antagonist role, for highlighting its tab.
/datum/mind_panel/proc/is_revolution_active()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return FALSE
	var/datum/game_mode/mode = SSticker.mode
	return mode && ((mind in mode.head_revolutionaries) || (mind in mode.revolutionaries))

/datum/mind_panel/proc/is_cult_active()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return FALSE
	var/datum/game_mode/mode = SSticker.mode
	return mode && (mind in mode.cult)

/datum/mind_panel/proc/is_clockwork_active()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return FALSE
	var/datum/game_mode/mode = SSticker.mode
	return mode && (mind in mode.clockwork_cult)

/datum/mind_panel/proc/is_wizard_active()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return FALSE
	var/datum/game_mode/mode = SSticker.mode
	return mode && ((mind in mode.wizards) || (mind in mode.apprentices))

/datum/mind_panel/proc/is_changeling_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/changeling)

/datum/mind_panel/proc/is_vampire_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/vampire)

/datum/mind_panel/proc/is_nuclear_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/nuclear_operative)

/datum/mind_panel/proc/is_traitor_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/traitor)

/datum/mind_panel/proc/is_ninja_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/ninja)

/datum/mind_panel/proc/is_thief_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/thief)

/datum/mind_panel/proc/is_malf_ai_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/malf_ai)

/datum/mind_panel/proc/is_blob_active()
	var/datum/mind/mind = resolve_mind()
	return mind && (isblobinfected(mind) || isblobovermind(mind) || isblobminion(mind))

/datum/mind_panel/proc/is_shadowling_active()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return FALSE
	var/datum/game_mode/mode = SSticker.mode
	return mode && ((mind in mode.shadows) || (mind in mode.shadowling_thralls))

/datum/mind_panel/proc/is_abductor_active()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return FALSE
	var/datum/game_mode/mode = SSticker.mode
	return mode && (mind in mode.abductors)

/datum/mind_panel/proc/is_vox_raider_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/vox_raider)

/datum/mind_panel/proc/is_zombie_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/zombie)

/datum/mind_panel/proc/is_devil_active()
	var/datum/mind/mind = resolve_mind()
	return mind && (mind.has_antag_datum(/datum/antagonist/devil) || mind.has_antag_datum(/datum/antagonist/sintouched))

/datum/mind_panel/proc/is_space_dragon_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/space_dragon)

/datum/mind_panel/proc/is_eventmisc_active()
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return FALSE
	var/datum/game_mode/mode = SSticker.mode
	return mode && (mind in mode.eventmiscs)

/datum/mind_panel/proc/is_terror_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/terror_spider)

/datum/mind_panel/proc/is_swarmer_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/swarmer)

/datum/mind_panel/proc/is_xenomorph_active()
	var/datum/mind/mind = resolve_mind()
	return mind?.has_antag_datum(/datum/antagonist/xenomorph)
