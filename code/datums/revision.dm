/// Written by the deploy tool into every release; a server started from a git checkout doesn't have it
#define RELEASE_FILE "release.json"

GLOBAL_DATUM_INIT(revision_info, /datum/code_revision, new)
GLOBAL_PROTECT(revision_info) // Dont mess with this

/**
 * Code Revision Datum
 *
 * Allows the server code to be aware of the Git environment it is running in, and lets commit hash be viewed
 */
/datum/code_revision
	/// Current commit hash the server is running
	var/commit_hash
	/// Date that this commit was made
	var/commit_date
	// git rev-parse origin/master220
	var/originmastercommit
	// repo name
	var/repo = "ss220-space/Paradise"

/datum/code_revision/New(release_file = RELEASE_FILE)
	if(load_release(release_file))
		return
	commit_hash = rustg_git_revparse("HEAD")
	if(commit_hash)
		commit_date = rustg_git_commit_date(commit_hash)
	originmastercommit = rustg_git_revparse("origin/master220")

/**
 * Takes the revision from a release's manifest, because a release has no git data
 *
 * Changes nothing and returns FALSE when the file is missing or doesn't name a commit and its date.
 *
 * Arguments:
 * * path - the manifest's path
 */
/datum/code_revision/proc/load_release(path)
	if(!fexists(path))
		return FALSE
	var/list/release = safe_json_decode(file2text(path))
	if(!islist(release) || !istext(release["sha"]) || !istext(release["commit_date"]))
		return FALSE
	if(!length(release["sha"]) || !length(release["commit_date"]))
		return FALSE
	commit_hash = release["sha"]
	commit_date = copytext(release["commit_date"], 1, length("YYYY-MM-DD") + 1)
	originmastercommit = istext(release["base_sha"]) ? release["base_sha"] : null
	return TRUE

/**
 * Code Revision Logging Helper
 *
 * Small proc to simplify logging all this stuff
 */
/datum/code_revision/proc/log_info()
	// Put revision info in the world log
	var/logmsg
	if(commit_hash && commit_date)
		logmsg = "Running ParaCode commit: [commit_hash] (Date: [commit_date])"
	else
		logmsg = "Unable to determine revision info! Code may not be running in a git repository."

	// Log it in all these
	log_world(logmsg)
	log_runtime_txt(logmsg)
	log_runtime_summary(logmsg)

GAME_VERB_DESC(/client, get_revision_info, "Show Server Revision", "Retrieve technical information about the server", VERB_CATEGORY_OOC)

	var/list/msg = list()
	// Round ID first
	msg += "<b>Round ID:</b> [GLOB.round_id ? GLOB.round_id : "NULL"]"

	// Commit info
	if(GLOB.revision_info.commit_hash && GLOB.revision_info.commit_date)
		msg += "<b>Server Commit:</b> <a href='[CONFIG_GET(string/githuburl)]/commit/[GLOB.revision_info.commit_hash]'>[GLOB.revision_info.commit_hash]</a> (Date: [GLOB.revision_info.commit_date])"
	else
		msg += "<b>Server Commit:</b> <i>Unable to determine</i>"

	// Show server BYOND version
	msg += "<b>Server BYOND Version:</b> [world.byond_version].[world.byond_build]"
	// And the clients for good measure
	msg += "<b>Client (your) BYOND Version:</b> [byond_version].[byond_build]"

	to_chat(usr, fieldset_block(span_notice("Server Revision Info"), msg.Join("<br>"), "boxed_message"))

#undef RELEASE_FILE
