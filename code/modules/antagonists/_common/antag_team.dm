GLOBAL_LIST_EMPTY(antagonist_teams)

/**
 * # Antagonist Team
 *
 * Datum used by team antagonists to track it's members and objectives the team needs to complete.
 */
/datum/team
	/// The name of the team.
	var/name = "Generic Team Name"
	/// A list of [minds][/datum/mind] who belong to this team.
	var/list/members
	/// A list of objectives which all team members share.
	var/list/objectives
	/// A list of special objectives which some team members have.
	var/list/special_objectives
	/// Type of antag datum members of this team have. Also given to new members added by admins.
	var/antag_datum_type
	/// Is antag hud need to see this team in orbit
	var/need_antag_hud = TRUE

/datum/team/New(list/starting_members)
	..()
	members = list()
	objectives = list()
	if(starting_members && !islist(starting_members))
		starting_members = list(starting_members)
	for(var/datum/mind/M as anything in starting_members)
		add_member(M)
	GLOB.antagonist_teams[type] = src

/datum/team/Destroy(force = FALSE)
	for(var/datum/mind/member as anything in members)
		remove_member(member)
	QDEL_LIST(objectives)
	members.Cut()
	GLOB.antagonist_teams -= type
	return ..()

/**
 * Adds `new_member` to this team.
 *
 * Generally this should ONLY be called by `add_antag_datum()` to ensure proper order of operations.
 */
/datum/team/proc/add_member(datum/mind/new_member, add_objectives = TRUE)
	SHOULD_CALL_PARENT(TRUE)
	var/datum/antagonist/team_antag = get_antag_datum_from_member(new_member)
	members |= new_member
	if(add_objectives && team_antag)
		for(var/datum/objective/objective as anything in objectives)
			objective.on_add_objective(new_member)
		team_antag.objectives |= objectives

/**
 * Return count of alife `members`.
 */
/datum/team/proc/alife_members_count()
	var/count = 0
	for(var/datum/mind/mind in members)
		if(!QDELETED(mind?.current) && mind.current.stat != DEAD)
			count++
	return count

/**
 * Removes `member` from this team.
 */
/datum/team/proc/remove_member(datum/mind/member)
	SHOULD_CALL_PARENT(TRUE)
	var/datum/antagonist/A = get_antag_datum_from_member(member)
	members -= member
	for(var/datum/objective/objective as anything in objectives)
		objective.on_remove_objective(member)
	A.objectives -= objectives

/**
 * Adds a new member to this team from a list of players in the round.
 */
/datum/team/proc/admin_add_member(mob/user)
	var/list/valid_minds = list()
	for(var/mob/player in GLOB.player_list)
		if(!player.mind || (player.mind in members))
			continue
		valid_minds[player.real_name] = player.mind

	var/name = tgui_input_list(user, "Choose a player to add to this team", "Add Team Member", valid_minds)
	if(!name)
		to_chat(user, span_warning("No suitable humanoid targets found!"), confidential = TRUE)
		return

	var/datum/mind/new_member = valid_minds[name]
	add_member(new_member)

/**
 * Adds a team objective to each member's matching antag datum.
 */
/datum/team/proc/add_objective_to_members(datum/objective/objective, list/member_blacklist)
	for(var/datum/mind/member as anything in (members - member_blacklist))
		var/datum/antagonist/antag = get_antag_datum_from_member(member)
		objective.on_add_objective(member)
		antag.objectives |= objective
	objectives |= objective

/**
 * Remove a team objective from each member's matching antag datum.
 */
/datum/team/proc/remove_objective_from_members(datum/objective/objective)
	for(var/datum/mind/member as anything in members)
		var/datum/antagonist/antag = get_antag_datum_from_member(member)
		objective.on_remove_objective(member)
		antag.objectives -= objective
	objectives -= objective
	qdel(objective)

/**
 * Return an antag datum from a member which is linked with this team.
 */
/datum/team/proc/get_antag_datum_from_member(datum/mind/member)
	for(var/datum/antagonist/antag as anything in member.antag_datums)
		if(antag.get_team() != src)
			continue
		return antag

	// If no matching antag datum was found, give them one.
	if(antag_datum_type)
		return member.add_antag_datum(antag_datum_type, src)

/**
 * Allows admins to send a message to all members of this team.
 */
/datum/team/proc/admin_communicate(mob/user)
	var/message = tgui_input_text(user, "Enter a message to send to the team:", "Team Message")
	if(!message)
		return

	for(var/datum/mind/member as anything in members)
		to_chat(member.current, "<font color='#d6000b'>[span_bold("Admin Team Message ([user.key]): ")][span_notice("[message]")]", confidential = TRUE)

	message_admins("Team Message: [key_name(user)] -> '[name]' team. Message: [message]")
	log_admin("Team Message: [key_name(user)] -> '[name]' team. Message: [message]")

/**
 * Allows admins to add a team objective.
 */
/datum/team/proc/admin_add_objective(mob/user)
	var/selected = tgui_input_list(usr, "Select an objective type:", "Objective Type", GLOB.admin_objective_list)
	if(!selected)
		return

	var/objective_type = GLOB.admin_objective_list[selected]
	var/datum/objective/objective = new objective_type(team_to_join = src)
	objective.find_target(members) // Blacklist any team members from being the target.
	objectives |= objective
	add_objective_to_members(objective)

	message_admins("[key_name_admin(user)] added objective [objective.type] to the team '[name]'.")
	log_admin("[key_name(user)] added objective [objective.type] to the team '[name]'.")

/**
 * Allows admins to remove a team objective.
 */
/datum/team/proc/admin_remove_objective(mob/user, datum/objective/objective)
	remove_objective_from_members(objective)
	message_admins("[key_name_admin(user)] removed objective [objective.type] from the team '[name]'.")
	log_admin("[key_name(user)] removed objective [objective.type] from the team '[name]'.")

/**
 * Allows admins to rename the team.
 */
/datum/team/proc/admin_rename_team(mob/user)
	var/team_name = tgui_input_text(user, "Enter a new name for the team:", "Rename Team")
	if(!team_name)
		return

	message_admins("[key_name_admin(user)] renamed the '[name]' team to '[team_name]'.")
	log_admin("[key_name(user)] renamed the '[name]' team to '[team_name]'.")
	name = team_name

/**
 * Allows admins to remove a team member.
 */
/datum/team/proc/admin_remove_member(mob/user, datum/mind/member)
	message_admins("[key_name_admin(user)] removed [key_name_admin(member)] from the team '[name]'.")
	log_admin("[key_name(user)] removed [key_name(member)] from the team '[name]'.")
	remove_member(member)

/datum/team/proc/set_scoreboard_vars()
	return

/datum/team/proc/get_scoreboard_stats()
	return ""

/**
 * Used for running team specific admin commands.
 */
/datum/team/Topic(href, href_list)
	if(!check_rights(R_ADMIN) || !usr.client.holder.CheckAdminHref(href, href_list))
		return

	var/commands = get_admin_commands()
	for(var/admin_command in commands)
		if(href_list["command"] == admin_command)
			var/datum/callback/c_back = commands[admin_command]
			c_back.Invoke(usr)
			return

	admin_topic(href_list["team_command"])

/**
 * A list of team-specific admin commands for this team. Should be in the form of `"command" = CALLBACK(x, PROC_REF(some_proc))`.
 */
/datum/team/proc/get_admin_commands()
	return list()

/datum/team/proc/get_admin_texts()
	return list()

/datum/team/proc/admin_topic(command)
	return
/**
 * Opens a window which lists the teams for the round.
 */
/datum/admins/proc/check_teams()
	if(!SSticker.HasRoundStarted())
		to_chat(usr, span_warning("The game hasn't started yet!"), confidential = TRUE)
		return

	var/datum/browser/popup = new(usr, "teams", "Team List", 500, 500)
	popup.set_content(list_teams())
	popup.open()

/**
 * Returns HTML content for the "check teams" window.
 */
/datum/admins/proc/list_teams()
	var/list/content = list()
	if(!length(GLOB.antagonist_teams))
		content += "There are currently no antag teams."

	for(var/team_type in GLOB.antagonist_teams)
		var/datum/team/check_team = GLOB.antagonist_teams[team_type]
		content += "<h3>[check_team.name] - [check_team.type]</h3>"
		content += "<a href='byond://?_src_=holder;[HrefToken()];team_command=rename_team;team=[check_team.UID()]'>Rename Team</a>"
		content += "<a href='byond://?_src_=holder;[HrefToken()];team_command=delete_team;team=[check_team.UID()]'>Delete Team</a>"
		content += "<a href='byond://?_src_=holder;[HrefToken()];team_command=communicate;team=[check_team.UID()]'>Message Team</a>"

		for(var/command in check_team.get_admin_commands())
			// _src_ is T.UID() so it points to `/datum/team/Topic` instead of `/datum/admins/Topic`.
			content += "<a href='byond://?_src_=holder;[HrefToken()];command=[command]'>[command]</a>"
		for(var/text in check_team.get_admin_texts())
			content += text
		content += "<br><br>Objectives:<br><ol>"

		for(var/datum/objective/objective as anything in check_team.special_objectives)
			content += "<li>[objective.explanation_text]</li>"

		for(var/datum/objective/objective as anything in check_team.objectives)
			content += "<li>[objective.explanation_text] - <a href='byond://?_src_=holder;[HrefToken()];team_command=remove_objective;team=[check_team.UID()];objective=[objective.UID()]'>Remove</a></li>"

		content += "</ol><a href='byond://?_src_=holder;[HrefToken()];team_command=add_objective;team=[check_team.UID()]'>Add Objective</a><br><br>"
		content += "Members: <br><ol>"

		for(var/datum/mind/member as anything in check_team.members)
			content += "<li>[member.name] - <a href='byond://?_src_=holder;[HrefToken()];team_command=view_member;team=[check_team.UID()];member=[member.UID()]'>Show Player Panel</a>"
			content += "<a href='byond://?_src_=holder;[HrefToken()];team_command=remove_member;team=[check_team.UID()];member=[member.UID()]'>Remove Member</a></li>"
		content += "</ol><a href='byond://?_src_=holder;[HrefToken()];team_command=admin_add_member;team=[check_team.UID()]'>Add Member</a><hr>"
		content += "<hr>"
	return content.Join()

/datum/team/proc/pre_declare_completion()
	return

/datum/team/proc/declare_completion()
	return

/datum/team/proc/get_member_ckeys()
	var/list/member_ckeys = list()
	for(var/datum/mind/member as anything in members)
		if(!member.current)
			continue

		member_ckeys += member.current.ckey

	return member_ckeys
