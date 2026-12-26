/// Config entries holding keys, webhook tokens, contact data or the topic whitelist can't be read or changed through VV,
/// and the localhost admin switch can't be changed. No `usr` here, as for an admin without R_PERMISSIONS.
/datum/unit_test/config_secrets_hidden

/datum/unit_test/config_secrets_hidden/Run()
	var/static/list/hidden_types = list(
		/datum/config_entry/string/comms_password,
		/datum/config_entry/string/topic_vv_key,
		/datum/config_entry/string/ipintel_email,
		/datum/config_entry/string/centcom_ban_db_url,
		/datum/config_entry/str_list/discord_main_webhook_urls,
		/datum/config_entry/str_list/discord_mentor_webhook_urls,
		/datum/config_entry/str_list/discord_admin_webhook_urls,
		/datum/config_entry/str_list/discord_requests_webhook_urls,
		// Hidden as well as locked: the VV list window edits a list without asking its owner.
		/datum/config_entry/str_list/topic_filtering_whitelist,
	)
	for(var/entry_type in hidden_types)
		var/datum/config_entry/entry = config.entries_by_type[entry_type]
		TEST_ASSERT(entry, "No config entry [entry_type]")
		TEST_ASSERT(!entry.can_vv_get(NAMEOF(entry, config_entry_value)), "[entry_type] value can be read through VV")
		TEST_ASSERT(!entry.can_vv_get(NAMEOF(entry, default)), "[entry_type] default can be read through VV")
		check_locked(entry)

	var/static/list/locked_types = list(
		/datum/config_entry/flag/disable_localhost_admin,
		/datum/config_entry/string/ipintel_domain,
		/datum/config_entry/string/discord_admin_role_id,
	)
	for(var/entry_type in locked_types)
		var/datum/config_entry/entry = config.entries_by_type[entry_type]
		TEST_ASSERT(entry, "No config entry [entry_type]")
		check_locked(entry)

/// Fails if a VV edit of the entry's value is allowed or changes it. The value is put back before the asserts, which return on failure.
/datum/unit_test/config_secrets_hidden/proc/check_locked(datum/config_entry/entry)
	var/old_value = entry.config_entry_value
	var/list/old_list = islist(old_value) ? old_value : null
	var/list/old_list_copy = old_list?.Copy()
	var/edit_allowed = entry.vv_edit_var(NAMEOF(entry, config_entry_value), "config_secrets_test")
	var/changed = entry.config_entry_value != old_value || (old_list && old_list ~! old_list_copy)
	if(old_list)
		old_list.Cut()
		old_list += old_list_copy
	entry.config_entry_value = old_value
	TEST_ASSERT(!edit_allowed, "[entry.type] value can be changed through VV")
	TEST_ASSERT(!changed, "[entry.type] value changed on a refused VV edit")

/// A secret string entry refuses the placeholder that tracked config files show, so a copied example line leaves its feature off
/// (IPINTEL_EMAIL would send player IPs, COMMS_PASSWORD would authorise world/Topic with a public key).
/datum/unit_test/config_secret_placeholder

/datum/unit_test/config_secret_placeholder/Run()
	var/checked = 0
	for(var/entry_type in subtypesof(/datum/config_entry/string))
		var/datum/config_entry/string/entry = config.entries_by_type[entry_type]
		if(!entry || (entry.protection & CONFIG_ENTRY_SECRET) != CONFIG_ENTRY_SECRET)
			continue
		checked++
		var/datum/config_entry/string/fresh = new entry_type
		var/accepted = fresh.ValidateAndSet(" [CONFIG_SECRET_PLACEHOLDER] ")
		var/changed = fresh.config_entry_value != fresh.default
		qdel(fresh)
		TEST_ASSERT(!accepted, "[entry_type] accepts the placeholder [CONFIG_SECRET_PLACEHOLDER]")
		TEST_ASSERT(!changed, "[entry_type] changed on a refused placeholder")
	TEST_ASSERT(checked >= 2, "Found [checked] secret string entries, expected IPINTEL_EMAIL and COMMS_PASSWORD at least")
	var/datum/config_entry/string/ipintel_email/ipintel = new
	TEST_ASSERT(!ipintel.ValidateAndSet("ch@nge.me"), "IPINTEL_EMAIL accepts the old placeholder ch@nge.me")
	qdel(ipintel)
	var/datum/config_entry/string/topic_vv_key/vv_key = new
	var/vv_key_accepted = vv_key.ValidateAndSet(CONFIG_SECRET_PLACEHOLDER)
	qdel(vv_key)
	TEST_ASSERT(!vv_key_accepted, "TOPIC_VV_KEY accepts the placeholder [CONFIG_SECRET_PLACEHOLDER]")
