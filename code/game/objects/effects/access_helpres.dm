/obj/effect/mapping_helpers/airlock/access // by default, this doors need only one access
	name = "one of access"
	icon = 'icons/effects/access_helpers.dmi'
	icon_state = "access_helper"
	abstract_type = /obj/effect/mapping_helpers/airlock/access

/obj/effect/mapping_helpers/airlock/access/payload(obj/machinery/door/airlock/airlock)
	if(!is_airlock(airlock) || !istype(airlock, /obj/machinery/door/window))
		return
/* Not in the codebase
	if(airlock.req_all_access != null)
		log_world("### MAP WARNING, [src] access at [AREACOORD(src)] failed to apply (cannot mix any/all access helpers: all existed, any failed)")
		return
*/
	var/list/access_list = get_access()
	airlock.req_access += access_list
	return TRUE

/obj/effect/mapping_helpers/airlock/access/proc/get_access()
	var/list/access = list()
	return access

/obj/effect/mapping_helpers/airlock/access/all
	name = "all of accesses"
	abstract_type = /obj/effect/mapping_helpers/airlock/access/all

/obj/effect/mapping_helpers/airlock/access/all/payload(obj/machinery/door/airlock/airlock)
	. = ..()
	if(!.)
		return

	airlock.check_one_access = FALSE

// Helpers to not do more things

// Helper that does door requiring one of it's access
#define HELPER_BY_ITSELF(path_name, icon_name, what_to_give)\
/obj/effect/mapping_helpers/airlock/access/##path_name {\
	icon_state = icon_name; \
} \
/obj/effect/mapping_helpers/airlock/access/##path_name/get_access() {\
	var/list/access_list = ..(); \
	access_list += what_to_give;\
	return access_list; \
}
// Helper that does door requiring all of it's access
#define ALL_HELPER_BY_ITSELF(path_name, icon_name, what_to_give) HELPER_BY_ITSELF(all/##path_name, ##icon_name, ##what_to_give)
// Helper that makes both
#define ALL_AND_ONE_HELPER(path_name, icon_name, what_to_give) \
	HELPER_BY_ITSELF(##path_name, ##icon_name, ##what_to_give);\
	ALL_HELPER_BY_ITSELF(##path_name, ##icon_name, ##what_to_give);

// MARK: """VERY""" SERIOUS HELPERS, DEFINETLY WILL BE USED
ALL_AND_ONE_HELPER(whole_station, "rainbow", get_all_accesses())
ALL_AND_ONE_HELPER(other_world, "rainbow", get_all_misc_access())
ALL_AND_ONE_HELPER(whole_world, "rainbow", get_absolutely_all_accesses())

// MARK: Command access helpers
ALL_AND_ONE_HELPER(region/command, "command", get_region_accesses(REGION_COMMAND))
ALL_AND_ONE_HELPER(command/change_ids, "command", ACCESS_CHANGE_IDS)
ALL_AND_ONE_HELPER(command/ai_upload, "command", ACCESS_AI_UPLOAD)
ALL_AND_ONE_HELPER(command/teleporter, "teleporter", ACCESS_TELEPORTER)
ALL_AND_ONE_HELPER(command/eva, "eva", ACCESS_EVA)
ALL_AND_ONE_HELPER(command/heads, "command", ACCESS_HEADS)
ALL_AND_ONE_HELPER(command/captain, "command", ACCESS_CAPTAIN)
ALL_AND_ONE_HELPER(command/personal_lockers, "command", ACCESS_ALL_PERSONAL_LOCKERS)
ALL_AND_ONE_HELPER(command/rd, "rd", ACCESS_RD)
ALL_AND_ONE_HELPER(command/cmo, "cmo", ACCESS_CMO)
ALL_AND_ONE_HELPER(command/qm, "command", ACCESS_QM)
ALL_AND_ONE_HELPER(command/vault, "command", ACCESS_HEADS_VAULT)
ALL_AND_ONE_HELPER(command/ce, "command", ACCESS_CE)
ALL_AND_ONE_HELPER(command/hop, "hop", ACCESS_HOP)
ALL_AND_ONE_HELPER(command/hos, "command", ACCESS_HOS)
ALL_AND_ONE_HELPER(command/rc_announcement, "command", ACCESS_RC_ANNOUNCE)
ALL_AND_ONE_HELPER(command/keycard, "command", ACCESS_KEYCARD_AUTH)
ALL_AND_ONE_HELPER(command/telecomms, "command", ACCESS_TCOMSAT)
ALL_AND_ONE_HELPER(command/gateway, "command", ACCESS_GATEWAY)
ALL_AND_ONE_HELPER(command/blueshield, "command", ACCESS_BLUESHIELD)
ALL_AND_ONE_HELPER(command/ntrep, "command", ACCESS_NTREP)
ALL_AND_ONE_HELPER(command/magistrate, "command", ACCESS_MAGISTRATE)

// MARK: Security access helpers
// god, give me strength to resist the urge to put clown here
ALL_AND_ONE_HELPER(region/security, "security", get_region_accesses(REGION_SECURITY))
ALL_AND_ONE_HELPER(security/security, "security", ACCESS_SECURITY)
ALL_AND_ONE_HELPER(security/brig, "security", ACCESS_BRIG)
ALL_AND_ONE_HELPER(security/armory, "security", ACCESS_ARMORY)
ALL_AND_ONE_HELPER(security/forensics_lockers, "security", ACCESS_FORENSICS_LOCKERS)
ALL_AND_ONE_HELPER(security/court, "security", ACCESS_COURT)
ALL_AND_ONE_HELPER(security/sec_doors, "security", ACCESS_SEC_DOORS)
ALL_AND_ONE_HELPER(security/pilot, "security", ACCESS_PILOT)
ALL_AND_ONE_HELPER(security/weapons, "security", ACCESS_WEAPONS)

// MARK: Medical access helpers
ALL_AND_ONE_HELPER(region/medical, "medical", get_region_accesses(REGION_MEDBAY))
ALL_AND_ONE_HELPER(medical/medical, "medical", ACCESS_MEDICAL)
ALL_AND_ONE_HELPER(medical/morgue, "medical", ACCESS_MORGUE)
ALL_AND_ONE_HELPER(medical/genetics, "med_sci", ACCESS_GENETICS)
ALL_AND_ONE_HELPER(medical/chemistry, "medical", ACCESS_CHEMISTRY)
ALL_AND_ONE_HELPER(medical/virology, "medical", ACCESS_VIROLOGY)
ALL_AND_ONE_HELPER(medical/surgery, "medical", ACCESS_SURGERY)
ALL_AND_ONE_HELPER(medical/psychiatrist, "medical", ACCESS_PSYCHIATRIST)
ALL_AND_ONE_HELPER(medical/paramedic, "medical", ACCESS_PARAMEDIC)

// MARK: Science access helpers
ALL_AND_ONE_HELPER(region/medical, "science", get_region_accesses(REGION_RESEARCH))
ALL_AND_ONE_HELPER(science/toxin, "science", ACCESS_TOX)
ALL_AND_ONE_HELPER(science/toxin_storage, "science", ACCESS_TOX_STORAGE)
ALL_AND_ONE_HELPER(science/robotics, "science", ACCESS_ROBOTICS)
ALL_AND_ONE_HELPER(science/research, "science", ACCESS_RESEARCH)
ALL_AND_ONE_HELPER(science/xenobiology, "science", ACCESS_XENOBIOLOGY)
ALL_AND_ONE_HELPER(science/xenoarcheology, "science", ACCESS_XENOARCH)
ALL_AND_ONE_HELPER(science/netowrk, "science", ACCESS_NETWORK)

// MARK: Engineering access helpers
ALL_AND_ONE_HELPER(region/engineer, "engineer", get_region_accesses(REGION_RESEARCH))
ALL_AND_ONE_HELPER(engineer/engineer, "engineer", ACCESS_ENGINE)
ALL_AND_ONE_HELPER(engineer/engineer_equipment, "eng_equipment", ACCESS_ENGINE_EQUIP)
ALL_AND_ONE_HELPER(engineer/maint_tunnels, "maint_tunnels", ACCESS_MAINT_TUNNELS)
ALL_AND_ONE_HELPER(engineer/external_airlocks, "external", ACCESS_EXTERNAL_AIRLOCKS)
ALL_AND_ONE_HELPER(engineer/emergency_storage, "emergency_storage", ACCESS_EMERGENCY_STORAGE)
ALL_AND_ONE_HELPER(engineer/tech_storage, "tech_storage", ACCESS_TECH_STORAGE)
ALL_AND_ONE_HELPER(engineer/atmospherics, "atmos", ACCESS_ATMOSPHERICS)
ALL_AND_ONE_HELPER(engineer/construction, "construction", ACCESS_CONSTRUCTION)
ALL_AND_ONE_HELPER(engineer/mechanic, "sci_eng", ACCESS_MECHANIC)
ALL_AND_ONE_HELPER(engineer/minisat, "minisat", ACCESS_MINISAT)

// MARK: Supply access helpers
ALL_AND_ONE_HELPER(region/supply, "supply", get_region_accesses(REGION_SUPPLY))
ALL_AND_ONE_HELPER(supply/cargo, "supply", ACCESS_CARGO)
ALL_AND_ONE_HELPER(supply/cargo_bot, "supply", ACCESS_CARGO_BOT)
ALL_AND_ONE_HELPER(supply/mining, "mining", ACCESS_MINING)
ALL_AND_ONE_HELPER(supply/mining_office, "supply", ACCESS_MINING_OFFICE)
ALL_AND_ONE_HELPER(supply/mailsorting, "mail", ACCESS_MAILSORTING)
ALL_AND_ONE_HELPER(supply/mining_station, "mine_station", ACCESS_MINING_STATION)
ALL_AND_ONE_HELPER(supply/mineral_storage, "supply", ACCESS_MINERAL_STOREROOM)

// MARK: Service access helpers
ALL_AND_ONE_HELPER(region/service, "service", get_region_accesses(REGION_GENERAL))
ALL_AND_ONE_HELPER(service/chapel_office, "service", ACCESS_CHAPEL_OFFICE)
ALL_AND_ONE_HELPER(service/bar, "service", ACCESS_BAR)
ALL_AND_ONE_HELPER(service/janitor, "service", ACCESS_JANITOR)
ALL_AND_ONE_HELPER(service/crematorium, "service", ACCESS_CREMATORIUM)
ALL_AND_ONE_HELPER(service/kitchen, "service", ACCESS_KITCHEN)
ALL_AND_ONE_HELPER(service/hydroponics, "service", ACCESS_HYDROPONICS)
ALL_AND_ONE_HELPER(service/library, "service", ACCESS_LIBRARY)
ALL_AND_ONE_HELPER(service/lawyer, "service", ACCESS_LAWYER)
ALL_AND_ONE_HELPER(service/clown, "service", ACCESS_CLOWN)
ALL_AND_ONE_HELPER(service/mime, "service", ACCESS_MIME)
ALL_AND_ONE_HELPER(service/theatre, "service", ACCESS_THEATRE)
ALL_AND_ONE_HELPER(service/investor, "service", ACCESS_INVESTOR)

// MARK: CentComm access helpers
ALL_AND_ONE_HELPER(region/centcomm, "rainbow", get_all_centcom_access())
ALL_AND_ONE_HELPER(centcomm/general, "rainbow", ACCESS_CENT_GENERAL)
ALL_AND_ONE_HELPER(centcomm/living, "rainbow", ACCESS_CENT_LIVING)
ALL_AND_ONE_HELPER(centcomm/medical, "rainbow", ACCESS_CENT_MEDICAL)
ALL_AND_ONE_HELPER(centcomm/security, "rainbow", ACCESS_CENT_SECURITY)
ALL_AND_ONE_HELPER(centcomm/storage, "rainbow", ACCESS_CENT_STORAGE)
ALL_AND_ONE_HELPER(centcomm/shuttles, "rainbow", ACCESS_CENT_SHUTTLES)
ALL_AND_ONE_HELPER(centcomm/telecomms, "rainbow", ACCESS_CENT_TELECOMMS)
ALL_AND_ONE_HELPER(centcomm/teleporter, "rainbow", ACCESS_CENT_TELEPORTER)
ALL_AND_ONE_HELPER(centcomm/specops, "rainbow", ACCESS_CENT_SPECOPS)
ALL_AND_ONE_HELPER(centcomm/specops_commander, "rainbow", ACCESS_CENT_SPECOPS_COMMANDER)
ALL_AND_ONE_HELPER(centcomm/blackops, "rainbow", ACCESS_CENT_BLACKOPS)
ALL_AND_ONE_HELPER(centcomm/thunderdome, "rainbow", ACCESS_CENT_THUNDER)
ALL_AND_ONE_HELPER(centcomm/bridge, "rainbow", ACCESS_CENT_BRIDGE)
ALL_AND_ONE_HELPER(centcomm/commander, "rainbow", ACCESS_CENT_COMMANDER)

// MARK: USSP access helpers
ALL_AND_ONE_HELPER(region/ussp, "rainbow", get_all_ussp_access())
ALL_AND_ONE_HELPER(ussp/tourist, "rainbow", ACCESS_USSP_TOURIST)
ALL_AND_ONE_HELPER(ussp/conscript, "rainbow", ACCESS_USSP_CONSCRIPT)
ALL_AND_ONE_HELPER(ussp/soldier, "rainbow", ACCESS_USSP_SOLDIER)
ALL_AND_ONE_HELPER(ussp/officer, "rainbow", ACCESS_USSP_OFFICER)
ALL_AND_ONE_HELPER(ussp/marine, "rainbow", ACCESS_USSP_MARINE)
ALL_AND_ONE_HELPER(ussp/marine_captain, "rainbow", ACCESS_USSP_MARINE_CAPTAIN)
ALL_AND_ONE_HELPER(ussp/marine_admiral, "rainbow", ACCESS_USSP_MARINE_ADMIRAL)
ALL_AND_ONE_HELPER(ussp/medical, "away", ACCESS_USSP_MEDICAL)
ALL_AND_ONE_HELPER(ussp/security, "away", ACCESS_USSP_SECURITY)
ALL_AND_ONE_HELPER(ussp/command, "away", ACCESS_USSP_COMAND)
ALL_AND_ONE_HELPER(ussp/engineer, "away", ACCESS_USSP_ENGINEERING)
ALL_AND_ONE_HELPER(ussp/scientist, "away", ACCESS_USSP_SCIENTIST)

// MARK: Syndicate access helpers
ALL_AND_ONE_HELPER(region/syndicate, "syndicate", get_all_syndicate_access())
ALL_AND_ONE_HELPER(syndicate/general, "syndicate", ACCESS_SYNDICATE)
ALL_AND_ONE_HELPER(syndicate/leader, "syndicate", ACCESS_SYNDICATE_LEADER)
ALL_AND_ONE_HELPER(syndicate/vox, "syndicate", ACCESS_VOX)
ALL_AND_ONE_HELPER(syndicate/command, "rainbow", ACCESS_SYNDICATE_COMMAND) //rainbow means admin
ALL_AND_ONE_HELPER(syndicate/comms, "syndicate", ACCESS_SYNDICATE_COMMS_OFFICER)
ALL_AND_ONE_HELPER(syndicate/rd, "syndicate", ACCESS_SYNDICATE_RESEARCH_DIRECTOR)
ALL_AND_ONE_HELPER(syndicate/scientist, "syndicate", ACCESS_SYNDICATE_SCIENTIST)
ALL_AND_ONE_HELPER(syndicate/cargo, "syndicate", ACCESS_SYNDICATE_CARGO)
ALL_AND_ONE_HELPER(syndicate/kitchen, "syndicate", ACCESS_SYNDICATE_CARGO)
ALL_AND_ONE_HELPER(syndicate/engineer, "syndicate", ACCESS_SYNDICATE_ENGINE)
ALL_AND_ONE_HELPER(syndicate/medical, "syndicate", ACCESS_SYNDICATE_MEDICAL)
ALL_AND_ONE_HELPER(syndicate/botany, "syndicate", ACCESS_SYNDICATE_BOTANY)
ALL_AND_ONE_HELPER(syndicate/cash, "syndicate", ACCESS_SYNDICATE_CONTAINER)

// MARK: Non-station access helpers
ALL_AND_ONE_HELPER(others/golems, "ghosts", ACCESS_FREE_GOLEMS)
ALL_AND_ONE_HELPER(others/sol_traders, "ghosts", ACCESS_TRADE_SOL)

// MARK: Special access helpers
ALL_AND_ONE_HELPER(others/away_mission1, "away", ACCESS_AWAY01)
ALL_AND_ONE_HELPER(others/away_mission2, "away", ACCESS_AWAY02)
ALL_AND_ONE_HELPER(others/away_mission3, "away", ACCESS_AWAY03)
ALL_AND_ONE_HELPER(others/away_mission4, "away", ACCESS_AWAY04)
ALL_AND_ONE_HELPER(others/devil, "away", ACCESS_DEVIL)
ALL_AND_ONE_HELPER(others/de_two_captain, "away", ACCESS_CAPTAIN_REAL)
ALL_AND_ONE_HELPER(others/de_two_armory, "away", ACCESS_ARMORY_REAL)

// MARK: Who are you? access helpers
// Not used currently, nor have idea what they were doing
// Move them to other categories when used
ALL_AND_ONE_HELPER(others/cash, "away", ACCESS_CRATE_CASH)
ALL_AND_ONE_HELPER(others/manufacturing, "away", ACCESS_MANUFACTURING)
ALL_AND_ONE_HELPER(others/mint, "away", ACCESS_MINT)
ALL_AND_ONE_HELPER(others/mint_vault, "away", ACCESS_MINT_VAULT)
ALL_AND_ONE_HELPER(others/salvage, "away", ACCESS_SALVAGE_CAPTAIN)

// MARK: Mixed access helpers
// If you need to use them - no, you do not
ALL_AND_ONE_HELPER(mixed/research_maint, "sci_eng", list(ACCESS_RESEARCH, ACCESS_MAINT_TUNNELS))
ALL_AND_ONE_HELPER(mixed/virology_atmos, "med_eng", list(ACCESS_VIROLOGY, ACCESS_ATMOSPHERICS))
ALL_AND_ONE_HELPER(mixed/medical_atmos, "med_eng", list(ACCESS_MEDICAL, ACCESS_ATMOSPHERICS))
ALL_AND_ONE_HELPER(mixed/medical_maint, "med_eng", list(ACCESS_MEDICAL, ACCESS_MAINT_TUNNELS))
ALL_AND_ONE_HELPER(mixed/engine_maint, /*"eng_eng"*/ "engineer", list(ACCESS_ENGINE, ACCESS_MAINT_TUNNELS))


#undef ALL_AND_ONE_HELPER
#undef ALL_HELPER_BY_ITSELF
#undef HELPER_BY_ITSELF
