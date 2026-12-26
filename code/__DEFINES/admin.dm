//A set of constants used to determine which type of mute an admin wishes to apply:
//Please read and understand the muting/automuting stuff before changing these. MUTE_IC_AUTO etc = (MUTE_IC << 1)
//Therefore there needs to be a gap between the flags for the automute flags
#define MUTE_IC (1<<0)
#define MUTE_OOC (1<<1)
#define MUTE_PRAY (1<<2)
#define MUTE_ADMINHELP (1<<3)
#define MUTE_DEADCHAT (1<<4)
#define MUTE_TTS (1<<5)
#define MUTE_EMOTE (1<<6)
#define MUTE_INTERNET_REQUEST (1<<7)
#define MUTE_ALL ALL

/// Maximum ckey length accepted for OOC bans, matching the SQL schema column.
#define OOC_BAN_CKEY_MAX_LENGTH 32

/// Number of identical messages required before the spam-prevention will warn you to stfu
#define SPAM_TRIGGER_WARNING 5
/// Number of identical messages required before the spam-prevention will automute you
#define SPAM_TRIGGER_AUTOMUTE 10

//Some constants for DB_Ban
#define BANTYPE_PERMA 1
#define BANTYPE_TEMP 2
#define BANTYPE_JOB_PERMA 3
#define BANTYPE_JOB_TEMP 4
/// Used to locate stuff to unban.
#define BANTYPE_ANY_FULLBAN 5
#define BANTYPE_APPEARANCE 6
#define BANTYPE_ADMIN_PERMA 7
#define BANTYPE_ADMIN_TEMP 8

//Admin Permissions
/// Used for signifying that all admins can use this regardless of actual permissions
#define R_NONE NONE
#define R_BUILDMODE (1<<0)
#define R_ADMIN (1<<1)
#define R_BAN (1<<2)
#define R_EVENT (1<<3)
#define R_SERVER (1<<4)
#define R_DEBUG (1<<5)
#define R_POSSESS (1<<6)
#define R_PERMISSIONS (1<<7)
#define R_STEALTH (1<<8)
#define R_REJUVINATE (1<<9)
#define R_VAREDIT (1<<10)
#define R_SOUNDS (1<<11)
#define R_SPAWN (1<<12)
#define R_MOD (1<<13)
#define R_MENTOR (1<<14)
#define R_PROCCALL (1<<15)
#define R_VIEWRUNTIMES (1<<16)
#define R_SKINS (1<<17) // To access sex skins for robots

/// This holds the maximum value for a permission. It is used in iteration, so keep it updated.
#define R_MAXPERMISSION (1<<17)

/// Sum of all permissions to allow easy setting.
#define R_HOST (~0)

#define R_BUILDMODE_NAME "+BUILDMODE"
#define R_ADMIN_NAME "+ADMIN"
#define R_BAN_NAME "+BAN"
#define R_EVENT_NAME "+EVENT"
#define R_SERVER_NAME "+SERVER"
#define R_DEBUG_NAME "+DEBUG"
#define R_POSSESS_NAME "+POSSESS"
#define R_PERMISSIONS_NAME "+PERMISSIONS"
#define R_STEALTH_NAME "+STEALTH"
#define R_REJUVINATE_NAME "+REJUVINATE"
#define R_VAREDIT_NAME "+VAREDIT"
#define R_SOUNDS_NAME "+SOUND"
#define R_SPAWN_NAME "+SPAWN"
#define R_MOD_NAME "+MODERATOR"
#define R_MENTOR_NAME "+MENTOR"
#define R_PROCCALL_NAME "+PROCCALL"
#define R_VIEWRUNTIMES_NAME "+VIEWRUNTIMES"
#define R_SKINS_NAME "+SKINS"

#define DELETED_RANK "Удален"

/// Delay between retries of the database admin load after it failed
#define ADMIN_SQL_RETRY_DELAY (1 MINUTES)
/// Retries of the database admin load before admins are asked to use Reload Admins
#define ADMIN_SQL_RETRY_LIMIT 10
/// A failed connect that took longer than this ends the retries: the host doesn't answer, and each try would freeze the server as long
#define ADMIN_SQL_SLOW_CONNECT (5 SECONDS)

#define PLAYER_RANK "Игрок"

#define NONE_SELECT "*none*"

#define ADMIN_QUE(user,display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];adminmoreinfo=[user.UID()]'>[display]</a>"
#define ADMIN_FLW(user,display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];adminplayerobservefollow=[user.UID()]'>[display]</a>"
#define ADMIN_PP(user,display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];adminplayeropts=[user.UID()]'>[display]</a>"
#define ADMIN_VV(atom,display) "<a href='byond://?_src_=vars;[HrefToken(forceGlobal = TRUE)];Vars=[atom.UID()]'>[display]</a>"
#define ADMIN_SM(user,display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];subtlemessage=[user.UID()]'>[display]</a>"
#define ADMIN_TP(user,display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];traitor=[user.UID()]'>[display]</a>"
#define ADMIN_KICK(user) "(<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];boot2=[user.UID()]'>KICK</a>)"
#define ADMIN_OBS(user, display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];observeinventory=[user.UID()]'>[display]</a>"
#define ADMIN_ALERT(user, display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];adminalert=[user.UID()]'>[display]</a>"
#define ADMIN_BSA(user,display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];BlueSpaceArtillery=[user.UID()]'>[display]</a>"
#define ADMIN_CENTCOM_REPLY(user,display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];CentcommReply=[user.UID()]'>[display]</a>"
#define ADMIN_SYNDICATE_REPLY(user,display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];SyndicateReply=[user.UID()]'>[display]</a>"
#define ADMIN_SC(user,display) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];adminspawncookie=[user.UID()]'>[display]</a>"
/// Displays "(PLAY)" in the chat, when clicked it tries to play internet sounds from the request.
#define ADMIN_PLAY_INTERNET(text, credit) "(<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];play_internet=[url_encode(text)];credit=[url_encode(credit)]'>PLAY</a>)"
#define ADMIN_LOOKUP(user) "[key_name_admin(user)]([ADMIN_QUE(user,"?")])"
#define ADMIN_LOOKUPFLW(user) "[key_name_admin(user)]([ADMIN_QUE(user,"?")]) ([ADMIN_FLW(user,"FLW")])"
#define ADMIN_FULLMONTY_NONAME(user) "([ADMIN_QUE(user,"?")]) ([ADMIN_PP(user,"PP")]) ([ADMIN_VV(user,"VV")]) ([ADMIN_SM(user,"SM")]) ([ADMIN_FLW(user,"FLW")]) ([ADMIN_TP(user,"TP")])"
#define ADMIN_FULLMONTY(user) "[key_name_admin(user)] [ADMIN_FULLMONTY_NONAME(user)]"
#define ADMIN_JMP(src) "(<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];adminplayerobservecoodjump=1;X=[src.x];Y=[src.y];Z=[src.z]'>JMP</a>)"
#define COORD(src) "[src ? "([src.x],[src.y],[src.z])" : "nonexistent location"]"
#define AREACOORD(src) "[src ? "[get_area_name(src, TRUE)] [COORD(src)]" : "nonexistent location" ]"
#define ADMIN_COORDJMP(src) "[src ? "[COORD(src)] [ADMIN_JMP(src)]" : "nonexistent location"]"
#define ADMIN_VERBOSEJMP(src) "[src ? "[AREACOORD(src)] [ADMIN_JMP(src)]" : "nonexistent location"]"
#define ADMIN_SHOWDETAILS(mask, content) "<a href='byond://?_src_=holder;[HrefToken(forceGlobal = TRUE)];showdetails=[html_encode(content)]'>[mask]</a>"
#define ADMIN_TAG(datum) "(<a href='byond://?src=[UID_of(src)];[HrefToken(forceGlobal = TRUE)];tag_datum=[UID_of(datum)]'>TAG</a>)"

#define BAN_HOURS * 60
#define BAN_DAYS BAN_HOURS * 24

/// Used in logging uses of admin verbs (and sometimes some non-admin or debug verbs) to the blackbox.
/// Only pass it a string key, the verb being used.
#define BLACKBOX_LOG_ADMIN_VERB(the_verb) SSblackbox.record_feedback("tally", "admin_verb", 1, the_verb)
#define BLACKBOX_LOG_VUAP(the_verb) SSblackbox.record_feedback("tally", "VUAP", 1, the_verb)

/// How many things you can spawn at once with spawn verb/create panel
#define ADMIN_SPAWN_CAP 100

// LOG BROWSE TYPES
#define BROWSE_ROOT_ALL_LOGS 1
#define BROWSE_ROOT_CURRENT_LOGS 2
/// The most files "Download Folder" sends at once
#define BROWSE_FOLDER_DOWNLOAD_MAX_FILES 50
