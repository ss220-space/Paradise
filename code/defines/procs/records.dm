/proc/CreateGeneralRecord()
	var/mob/living/carbon/human/dummy = new()
	dummy.mind = new()
	var/icon/front = new(get_id_photo(dummy), dir = SOUTH, frame = 1)
	var/icon/side = new(get_id_photo(dummy), dir = WEST, frame = 1)
	var/datum/data/record/G = new /datum/data/record()
	G.fields["name"] = "New Record"
	G.fields["id"] = text("[]", add_zero(num2hex(rand(1, SHORT_REAL_LIMIT), 2), 6))
	G.fields["rank"] = NOJOB_STATUS_RUS
	G.fields["real_rank"] = NOJOB_STATUS_RUS
	G.fields["sex"] = "Male"
	G.fields["age"] = UNKNOWN_STATUS_RUS
	G.fields["fingerprint"] = UNKNOWN_STATUS_RUS
	G.fields["p_stat"] = "Active"
	G.fields["m_stat"] = "Stable"
	G.fields["species"] = SPECIES_HUMAN
	G.fields["home_system"]	= UNKNOWN_STATUS_RUS
	G.fields["citizenship"]	= UNKNOWN_STATUS_RUS
	G.fields["faction"]		= UNKNOWN_STATUS_RUS
	G.fields["religion"]	= UNKNOWN_STATUS_RUS
	G.fields["photo_front"]	= front
	G.fields["photo_side"]	= side
	GLOB.data_core.general += G

	qdel(dummy)
	return G

/proc/CreateSecurityRecord(name as text, id as text)
	var/datum/data/record/R = new /datum/data/record()
	R.fields["name"] = name
	R.fields["id"] = id
	R.name = text("Security Record #[id]")
	R.fields["criminal"] = "None"
	R.fields["mi_crim"] = "None"
	R.fields["mi_crim_d"] = "No minor crime convictions."
	R.fields["ma_crim"] = "None"
	R.fields["ma_crim_d"] = "No major crime convictions."
	R.fields["notes"] = "No notes."
	LAZYINITLIST(R.fields["comments"])
	GLOB.data_core.security += R
	return R

/proc/find_security_record(field, value)
	return find_record(field, value, GLOB.data_core.security)

/proc/find_record(field, value, list/L)
	for(var/datum/data/record/R in L)
		if(R.fields[field] == value)
			return R
