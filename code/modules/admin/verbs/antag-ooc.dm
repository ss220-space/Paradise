ADMIN_VERB(aooc, R_ADMIN, "AOOC", "Antagonist OOC", VERB_CATEGORY_OOC)
	VERB_ARG(msg, VERB_ARG_TYPE_TEXT, VERB_ARG_SOURCE_INPUT)
	msg = sanitize(msg)
	if(!msg)
		return

	var/display_name = user.key
	if(user.holder && user.holder.fakekey)
		display_name = user.holder.fakekey

	for(var/mob/M in GLOB.mob_list)
		if((M.mind && M.mind.special_role && M.client) || (M.client && M.client.holder && (M.client.holder.rights & R_ADMIN)))
			to_chat(M, "<font color='#960018'>[span_ooc("<span class='prefix'>AOOC:")] <em>[display_name]:</em> [span_message("[msg]")]</span></font>", confidential = TRUE)

	log_aooc(msg, user)
