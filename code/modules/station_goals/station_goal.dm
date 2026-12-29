//TODO
// Admin button to override with your own
// Sabotage objective for tators
// Multiple goals with less impact but more department focused
#define STATION_GOAL_DEFAULT_BOUNTY 30000

/datum/station_goal
	var/name = "Generic Goal"
	/// Whether a staff member wrote the name and the report.
	var/is_written_by_staff = FALSE
	var/weight = 1 //In case of multiple goals later.
	var/required_crew = 10
	var/list/gamemode_blacklist = list()
	var/completed = FALSE
	var/report_message = "Complete this goal."
	var/list/obj/item/paper/papers_list = list()
	var/list/datum/supply_packs/supply_list = list()

	var/station_bounty = STATION_GOAL_DEFAULT_BOUNTY
	var/list/personal_reward = list(
		JOB_TITLE_ENGINEER = 1000,
		JOB_TITLE_ENGINEER_TRAINEE = 1000,
		JOB_TITLE_ATMOSTECH = 1000,
		JOB_TITLE_SPACEPOD_TECHNICIAN = 1000,
		JOB_TITLE_CHIEF_ENGINEER = 1500
	)

/datum/station_goal/proc/can_gain()
	return TRUE

/datum/station_goal/proc/send_report()
	on_report()
	var/directive = "Директива \"Нанотрейзен\" [pick(GLOB.phonetic_alphabet)] \Roman[rand(1,50)]"
	GLOB.minor_announcement.announce(
		message = "Поступила приоритетная директива \"Нанотрейзен\". Отправлены подробности проекта \"[html_decode(name)]\".",
		new_title = ANNOUNCE_PRIORITY_RU,
		new_sound = SSstation.announcer.get_rand_report_sound(),
		confidential = is_written_by_staff,
	)
	print_command_report("<div style='text-align:center;'><img src = ntlogo.png>" + "<h3>[directive]</h3></div><hr>" + get_report(), "[directive]", FALSE, src)

/datum/station_goal/proc/on_report()
	//Additional unlocks/changes go here
	return

/datum/station_goal/proc/get_report()
	return report_message

/datum/station_goal/proc/check_completion()
	return completed

/datum/station_goal/proc/print_result()
	if(check_completion())
		to_chat(world, "<b>Station Goal</b>: [name]:  [span_greenannounce("Completed!")]")
	else
		to_chat(world, "<b>Station Goal</b>: [name]: [span_boldannounceooc("Failed!")]")

/datum/station_goal/Destroy()
	SSticker.mode.station_goals -= src
	QDEL_LIST(papers_list)
	for(var/datum/supply_packs/P in supply_list)
		P.special_enabled = FALSE
	. = ..()

/datum/station_goal/Topic(href, href_list)
	..()

	if(!check_rights(R_EVENT) || !usr.client.holder.CheckAdminHref(href, href_list))
		return

	if(href_list["announce"])
		send_report()
	else if(href_list["remove"])
		qdel(src)

#undef STATION_GOAL_DEFAULT_BOUNTY
