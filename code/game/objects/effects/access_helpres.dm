/obj/effect/mapping_helpers/airlock/access // by default, this doors need only one access
	icon = 'icons/effects/access_helpers.dmi'
	icon_state = "access_helper"
	abstract_type = /obj/effect/mapping_helpers/airlock/access

/obj/effect/mapping_helpers/airlock/access/payload(obj/machinery/door/airlock/airlock)
	if(!istype(airlock))
		return
	if(airlock.req_access != null)
		log_world("[src] access at [AREACOORD(src)] failed to apply (cannot mix any/all access helpers: all existed, any failed)")
		return

	var/list/access_list = get_access()
	airlock.req_access += access_list
	return TRUE

/obj/effect/mapping_helpers/airlock/access/proc/get_access()
	var/list/access = list()
	return access

/obj/effect/mapping_helpers/airlock/access/all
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
ALL_AND_ONE_HELPER(change_ids, "command", ACCESS_CHANGE_IDS)
ALL_AND_ONE_HELPER(ai_upload, "command", ACCESS_AI_UPLOAD)
ALL_AND_ONE_HELPER(teleporter, "command", ACCESS_TELEPORTER)
ALL_AND_ONE_HELPER(eva, "command", ACCESS_EVA)
ALL_AND_ONE_HELPER(heads, "command", ACCESS_HEADS)
ALL_AND_ONE_HELPER(captain, "command", ACCESS_CAPTAIN)
ALL_AND_ONE_HELPER(personal_lockers, "command", ACCESS_ALL_PERSONAL_LOCKERS)
ALL_AND_ONE_HELPER(rd, "command", ACCESS_RD)
ALL_AND_ONE_HELPER(cmo, "command", ACCESS_CMO)
ALL_AND_ONE_HELPER(qm, "command", ACCESS_QM)
ALL_AND_ONE_HELPER(ce, "command", ACCESS_CE)
ALL_AND_ONE_HELPER(hop, "command", ACCESS_HOP)
ALL_AND_ONE_HELPER(hos, "command", ACCESS_HOS)
ALL_AND_ONE_HELPER(rc_announcement, "command", ACCESS_RC_ANNOUNCE)
ALL_AND_ONE_HELPER(vault, "command", ACCESS_HEADS_VAULT)
ALL_AND_ONE_HELPER(keycard, "command", ACCESS_KEYCARD_AUTH)
ALL_AND_ONE_HELPER(telecomms, "command", ACCESS_TCOMSAT)
ALL_AND_ONE_HELPER(gateway, "command", ACCESS_GATEWAY)
ALL_AND_ONE_HELPER(blueshield, "command", ACCESS_BLUESHIELD)
ALL_AND_ONE_HELPER(ntrep, "command", ACCESS_NTREP)
ALL_AND_ONE_HELPER(magistrate, "command", ACCESS_MAGISTRATE)

// MARK: Security access helpers
// god, give me strength to resist the urge to put clown here
ALL_AND_ONE_HELPER(region/security, "security", get_region_accesses(REGION_SECURITY))
ALL_AND_ONE_HELPER(security, "security", ACCESS_SECURITY)
ALL_AND_ONE_HELPER(brig, "security", ACCESS_BRIG)
ALL_AND_ONE_HELPER(armory, "security", ACCESS_ARMORY)
ALL_AND_ONE_HELPER(forensics_lockers, "security", ACCESS_FORENSICS_LOCKERS)
ALL_AND_ONE_HELPER(court, "security", ACCESS_COURT)
ALL_AND_ONE_HELPER(sec_doors, "security", ACCESS_SEC_DOORS)
ALL_AND_ONE_HELPER(pilot, "security", ACCESS_PILOT)
ALL_AND_ONE_HELPER(weapons, "security", ACCESS_WEAPONS)

// MARK: Medical access helpers
ALL_AND_ONE_HELPER(region/medical, "medical", get_region_accesses(REGION_MEDBAY))
ALL_AND_ONE_HELPER(medical, "medical", ACCESS_MEDICAL)
ALL_AND_ONE_HELPER(morgue, "medical", ACCESS_MORGUE)
ALL_AND_ONE_HELPER(genetics, "med_sci", ACCESS_GENETICS)
ALL_AND_ONE_HELPER(chemistry, "medical", ACCESS_CHEMISTRY)
ALL_AND_ONE_HELPER(virology, "medical", ACCESS_VIROLOGY)
ALL_AND_ONE_HELPER(surgery, "medical", ACCESS_SURGERY)
ALL_AND_ONE_HELPER(psychiatrist, "medical", ACCESS_PSYCHIATRIST)
ALL_AND_ONE_HELPER(paramedic, "medical", ACCESS_PARAMEDIC)

// MARK: Science access helpers
ALL_AND_ONE_HELPER(region/medical, "science", get_region_accesses(REGION_RESEARCH))
ALL_AND_ONE_HELPER(toxin, "science", ACCESS_TOX)
ALL_AND_ONE_HELPER(toxin_storage, "science", ACCESS_TOX_STORAGE)
ALL_AND_ONE_HELPER(robotics, "science", ACCESS_ROBOTICS)
ALL_AND_ONE_HELPER(research, "science", ACCESS_RESEARCH)
ALL_AND_ONE_HELPER(xenobilogy, "science", ACCESS_XENOBIOLOGY)
ALL_AND_ONE_HELPER(xenoarcheology, "science", ACCESS_XENOARCH)
ALL_AND_ONE_HELPER(netowrk, "science", ACCESS_NETWORK)

// MARK: Engineering access helpers
ALL_AND_ONE_HELPER(region/engineer, "engineer", get_region_accesses(REGION_RESEARCH))
ALL_AND_ONE_HELPER(engineer, "engineer", ACCESS_ENGINE)
ALL_AND_ONE_HELPER(engineer_equipment, "engineer", ACCESS_ENGINE_EQUIP)
ALL_AND_ONE_HELPER(maint_tunnels, "engineer", ACCESS_MAINT_TUNNELS)
ALL_AND_ONE_HELPER(external_airlocks, "engineer", ACCESS_EXTERNAL_AIRLOCKS)
ALL_AND_ONE_HELPER(emergency_storage, "engineer", ACCESS_EMERGENCY_STORAGE)
ALL_AND_ONE_HELPER(tech_storage, "engineer", ACCESS_TECH_STORAGE)
ALL_AND_ONE_HELPER(atmospherics, "engineer", ACCESS_ATMOSPHERICS)
ALL_AND_ONE_HELPER(construction, "engineer", ACCESS_CONSTRUCTION)
ALL_AND_ONE_HELPER(mechanic, "sci_eng", ACCESS_MECHANIC)
ALL_AND_ONE_HELPER(minisat, "engineer", ACCESS_MINISAT)

// MARK: Supply access helpers
ALL_AND_ONE_HELPER(region/supply, "supply", get_region_accesses(REGION_SUPPLY))
ALL_AND_ONE_HELPER(cargo, "supply", ACCESS_CARGO)
ALL_AND_ONE_HELPER(cargo_bot, "supply", ACCESS_CARGO_BOT)
ALL_AND_ONE_HELPER(mining, "supply", ACCESS_MINING)
ALL_AND_ONE_HELPER(mining_office, "supply", ACCESS_MINING_OFFICE)
ALL_AND_ONE_HELPER(mailsorting, "supply", ACCESS_MAILSORTING)
ALL_AND_ONE_HELPER(mining_station, "supply", ACCESS_MINING_STATION)
ALL_AND_ONE_HELPER(mineral_storage, "supply", ACCESS_MINERAL_STOREROOM)

// MARK: Service access helpers
ALL_AND_ONE_HELPER(region/service, "service", get_region_accesses(REGION_GENERAL))
ALL_AND_ONE_HELPER(chapel_office, "service", ACCESS_CHAPEL_OFFICE)
ALL_AND_ONE_HELPER(bar, "service", ACCESS_BAR)
ALL_AND_ONE_HELPER(janitor, "service", ACCESS_JANITOR)
ALL_AND_ONE_HELPER(crematorium, "service", ACCESS_CREMATORIUM)
ALL_AND_ONE_HELPER(kitchen, "service", ACCESS_KITCHEN)
ALL_AND_ONE_HELPER(hydroponics, "service", ACCESS_HYDROPONICS)
ALL_AND_ONE_HELPER(library, "service", ACCESS_LIBRARY)
ALL_AND_ONE_HELPER(lawyer, "service", ACCESS_LAWYER)
ALL_AND_ONE_HELPER(clown, "service", ACCESS_CLOWN)
ALL_AND_ONE_HELPER(mime, "service", ACCESS_MIME)
ALL_AND_ONE_HELPER(theatre, "service", ACCESS_THEATRE)
ALL_AND_ONE_HELPER(investor, "service", ACCESS_INVESTOR)

// MARK: CentComm access helpers
ALL_AND_ONE_HELPER(region/centcomm, "away", get_all_centcom_access())
ALL_AND_ONE_HELPER(centcomm/general, "away", ACCESS_CENT_GENERAL)
ALL_AND_ONE_HELPER(centcomm/living, "away", ACCESS_CENT_LIVING)
ALL_AND_ONE_HELPER(centcomm/medical, "away", ACCESS_CENT_MEDICAL)
ALL_AND_ONE_HELPER(centcomm/security, "away", ACCESS_CENT_SECURITY)
ALL_AND_ONE_HELPER(centcomm/storage, "away", ACCESS_CENT_STORAGE)
ALL_AND_ONE_HELPER(centcomm/shuttles, "away", ACCESS_CENT_SHUTTLES)
ALL_AND_ONE_HELPER(centcomm/telecomms, "away", ACCESS_CENT_TELECOMMS)
ALL_AND_ONE_HELPER(centcomm/teleporter, "away", ACCESS_CENT_TELEPORTER)
ALL_AND_ONE_HELPER(centcomm/specops, "away", ACCESS_CENT_SPECOPS)
ALL_AND_ONE_HELPER(centcomm/specops_commander, "away", ACCESS_CENT_SPECOPS_COMMANDER)
ALL_AND_ONE_HELPER(centcomm/blackops, "away", ACCESS_CENT_BLACKOPS)
ALL_AND_ONE_HELPER(centcomm/thunderdome, "away", ACCESS_CENT_THUNDER)
ALL_AND_ONE_HELPER(centcomm/bridge, "away", ACCESS_CENT_BRIDGE)
ALL_AND_ONE_HELPER(centcomm/commander, "away", ACCESS_CENT_COMMANDER)

// MARK: USSP access helpers
ALL_AND_ONE_HELPER(region/ussp, "away", get_all_ussp_access())
ALL_AND_ONE_HELPER(ussp/tourist, "away", ACCESS_USSP_TOURIST)
ALL_AND_ONE_HELPER(ussp/conscript, "away", ACCESS_USSP_CONSCRIPT)
ALL_AND_ONE_HELPER(ussp/soldier, "away", ACCESS_USSP_SOLDIER)
ALL_AND_ONE_HELPER(ussp/officer, "away", ACCESS_USSP_OFFICER)
ALL_AND_ONE_HELPER(ussp/marine, "away", ACCESS_USSP_MARINE)
ALL_AND_ONE_HELPER(ussp/marine_captain, "away", ACCESS_USSP_MARINE_CAPTAIN)
ALL_AND_ONE_HELPER(ussp/marine_admiral, "away", ACCESS_USSP_MARINE_ADMIRAL)
ALL_AND_ONE_HELPER(ussp/medical, "away", ACCESS_USSP_MEDICAL)
ALL_AND_ONE_HELPER(ussp/security, "away", ACCESS_USSP_SECURITY)
ALL_AND_ONE_HELPER(ussp/command, "away", ACCESS_USSP_COMAND)
ALL_AND_ONE_HELPER(ussp/engineer, "away", ACCESS_USSP_ENGINEERING)
ALL_AND_ONE_HELPER(ussp/scientist, "away", ACCESS_USSP_SCIENTIST)

// MARK: Synducate access helpers
ALL_AND_ONE_HELPER(region/syndicate, "syndicate", get_all_syndicate_access())
ALL_AND_ONE_HELPER(syndicate_general, "syndicate", ACCESS_SYNDICATE)
ALL_AND_ONE_HELPER(syndicate_leader, "syndicate", ACCESS_SYNDICATE_LEADER)
ALL_AND_ONE_HELPER(vox, "syndicate", ACCESS_VOX)
ALL_AND_ONE_HELPER(syndicate_command, "rainbow", ACCESS_SYNDICATE_COMMAND) //rainbow means admin
ALL_AND_ONE_HELPER(syndicate_comms, "syndicate", ACCESS_SYNDICATE_COMMS_OFFICER)
ALL_AND_ONE_HELPER(syndicate_rd, "syndicate", ACCESS_SYNDICATE_RESEARCH_DIRECTOR)
ALL_AND_ONE_HELPER(syndicate_scientist, "syndicate", ACCESS_SYNDICATE_SCIENTIST)
ALL_AND_ONE_HELPER(syndicate_cargo, "syndicate", ACCESS_SYNDICATE_CARGO)
ALL_AND_ONE_HELPER(syndicate_kitchen, "syndicate", ACCESS_SYNDICATE_CARGO)
ALL_AND_ONE_HELPER(syndicate_engineer, "syndicate", ACCESS_SYNDICATE_ENGINE)
ALL_AND_ONE_HELPER(syndicate_medical, "syndicate", ACCESS_SYNDICATE_MEDICAL)
ALL_AND_ONE_HELPER(syndicate_botany, "syndicate", ACCESS_SYNDICATE_BOTANY)
ALL_AND_ONE_HELPER(syndicate_cash, "syndicate", ACCESS_SYNDICATE_CONTAINER)

// MARK: Non-station access helpers
ALL_AND_ONE_HELPER(golems, "ghosts", ACCESS_FREE_GOLEMS)
ALL_AND_ONE_HELPER(sol_traders, "ghosts", ACCESS_TRADE_SOL)

// MARK: Special access helpers
ALL_AND_ONE_HELPER(away_mission, "away", ACCESS_AWAY01)
ALL_AND_ONE_HELPER(de_two_captain, "away", ACCESS_CAPTAIN_REAL)
ALL_AND_ONE_HELPER(de_two_armory, "away", ACCESS_ARMORY_REAL)

// MARK: Who are you? access helpers
// Not used currently, nor have idea what they were doing
// Move them to other categories when used
ALL_AND_ONE_HELPER(cash, "away", ACCESS_CRATE_CASH)
ALL_AND_ONE_HELPER(manufacturing, "away", ACCESS_MANUFACTURING)
ALL_AND_ONE_HELPER(mint, "away", ACCESS_MINT)
ALL_AND_ONE_HELPER(mint_vault, "away", ACCESS_MINT_VAULT)
ALL_AND_ONE_HELPER(salvage, "away", ACCESS_SALVAGE_CAPTAIN)

#undef ALL_AND_ONE_HELPER
