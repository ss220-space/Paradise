#define CUSTOM_OUTFIT_ACTION_LOAD_DATA "load_data"
#define CUSTOM_OUTFIT_ACTION_SAVE_ACK "save_ack"
#define CUSTOM_OUTFIT_ACTION_SAVE "save"
#define CUSTOM_OUTFIT_ACTION_APPLY "apply"
#define CUSTOM_OUTFIT_ACTION_ADD_IMPLANT "add_implant"
#define CUSTOM_OUTFIT_ACTION_REMOVE_IMPLANT "remove_implant"
#define CUSTOM_OUTFIT_ACTION_ADD_BACKPACK_ITEM "add_backpack_item"
#define CUSTOM_OUTFIT_ACTION_REMOVE_BACKPACK_ITEM "remove_backpack_item"
#define CUSTOM_OUTFIT_ACTION_ADD_BELT_ITEM "add_belt_item"
#define CUSTOM_OUTFIT_ACTION_REMOVE_BELT_ITEM "remove_belt_item"
#define CUSTOM_OUTFIT_ACTION_ADD_STORAGE_ITEM "add_storage_item"
#define CUSTOM_OUTFIT_ACTION_REMOVE_STORAGE_ITEM "remove_storage_item"
#define CUSTOM_OUTFIT_ACTION_ADD_AUGMENTATION "add_augmentation"
#define CUSTOM_OUTFIT_ACTION_REMOVE_AUGMENTATION "remove_augmentation"
#define CUSTOM_OUTFIT_ACTION_DENTAL_IMPLANT "dental_implant"
#define CUSTOM_OUTFIT_ACTION_CLICK "click"
#define CUSTOM_OUTFIT_ACTION_CLEAR "clear"
#define CUSTOM_OUTFIT_ACTION_EDIT_ID "edit_id"
#define CUSTOM_OUTFIT_ACTION_EDIT_MOD "edit_mod"

#define CUSTOM_OUTFIT_CHOICE_USE_ANYWAY "Use anyway"
#define CUSTOM_OUTFIT_CHOICE_CANCEL "Cancel"

#define CUSTOM_OUTFIT_DEFAULT_COMPANY "Cybernetic"

#define CUSTOM_OUTFIT_EXTRA_RANKS list("Deathsquad Officer")

#define CUSTOM_OUTFIT_SLOT_UNIFORM "uniform"
#define CUSTOM_OUTFIT_SLOT_SUIT "suit"
#define CUSTOM_OUTFIT_SLOT_BACK "back"
#define CUSTOM_OUTFIT_SLOT_BELT "belt"
#define CUSTOM_OUTFIT_SLOT_GLOVES "gloves"
#define CUSTOM_OUTFIT_SLOT_SHOES "shoes"
#define CUSTOM_OUTFIT_SLOT_HEAD "head"
#define CUSTOM_OUTFIT_SLOT_MASK "mask"
#define CUSTOM_OUTFIT_SLOT_NECK "neck"
#define CUSTOM_OUTFIT_SLOT_L_EAR "l_ear"
#define CUSTOM_OUTFIT_SLOT_R_EAR "r_ear"
#define CUSTOM_OUTFIT_SLOT_GLASSES "glasses"
#define CUSTOM_OUTFIT_SLOT_ID "id"
#define CUSTOM_OUTFIT_SLOT_PDA "pda"
#define CUSTOM_OUTFIT_SLOT_L_POCKET "l_pocket"
#define CUSTOM_OUTFIT_SLOT_R_POCKET "r_pocket"
#define CUSTOM_OUTFIT_SLOT_SUIT_STORE "suit_store"
#define CUSTOM_OUTFIT_SLOT_L_HAND "l_hand"
#define CUSTOM_OUTFIT_SLOT_R_HAND "r_hand"

#define CUSTOM_OUTFIT_SIMPLE_EQUIP_SLOTS (ITEM_SLOT_CLOTH_INNER|ITEM_SLOT_CLOTH_OUTER|ITEM_SLOT_HEAD|ITEM_SLOT_MASK|ITEM_SLOT_EYES|ITEM_SLOT_FEET|ITEM_SLOT_GLOVES|ITEM_SLOT_NECK|ITEM_SLOT_BACK|ITEM_SLOT_EARS)

/**
 * Stores and edits a custom outfit for a human mob.
 *
 * This datum manages outfit slots, equipment contents, augmentations,
 * ID card data and serialized custom outfit files.
 */
/datum/custom_outfit
	var/mob/target_mob
	var/datum/outfit/edited_outfit
	var/list/external_augmentations = list()
	var/list/internal_augmentations = list()
	var/list/arm_implant_sides = list()
	var/list/reagent_volumes = list()
	var/list/id_card_data = null
	var/body_dirty = FALSE
	var/backpack_dirty = FALSE
	var/dental_dirty = FALSE
	var/obj/item/reagent_containers/food/pill/dental_holder
	var/datum/reagents_editor/custom_outfit_dental/dental_editor
	var/datum/custom_outfit_id_editor/id_card_editor
	var/pending_save_json
	var/pending_save_name
	var/preview_dirty = TRUE
	var/preview_pending = FALSE
	var/atom/movable/screen/map_view/character_preview/preview_view
	// Clean dummy human used by item_fits_species for can_equip checks.
	var/mob/living/carbon/human/check_dummy
	var/check_dummy_species_type
	var/list/fit_cache = list()
	// Cache of storage preset contents (list(path = count)), keyed by storage path.
	var/list/preset_storage_cache = list()
	/// Cache of MOD control unit bag preset contents (path = count).
	var/list/preset_mod_cache = list()
	/// Installed MOD module type paths.
	var/list/mod_module_paths = list()
	/// Module type paths that should be turned on when the suit is applied.
	var/list/mod_active_modules = list()
	/// Part type paths that should be deployed when the suit is applied.
	var/list/mod_deployed_parts = list()
	/// If the suit should be powered on when the outfit is applied.
	var/mod_suit_active = FALSE
	/// Suit path the current module configuration was built for, so switching
	/// suits restores the new suit's own defaults instead of carrying modules over.
	var/mod_configured_for
	/// Cache of MOD suit part type paths, keyed by MOD control unit path.
	var/list/mod_part_path_cache = list()
	/// Cache of engine-built MOD suit defaults, keyed by MOD control unit path.
	var/list/mod_defaults_cache = list()
	/// Editor window used to configure the MODsuit.
	var/datum/custom_outfit_mod_editor/mod_editor
	// Belt contents (list(path = count)) being edited, mirrors the backpack list.
	var/list/belt_contents = list()
	var/belt_dirty = FALSE
	var/list/nested_storage_contents = list(CUSTOM_OUTFIT_CONTAINER_BACKPACK = list(), CUSTOM_OUTFIT_CONTAINER_BELT = list())

	var/static/list/slot_to_human_var = list(
		CUSTOM_OUTFIT_SLOT_UNIFORM = "w_uniform",
		CUSTOM_OUTFIT_SLOT_SUIT = "wear_suit",
		CUSTOM_OUTFIT_SLOT_BACK = "back",
		CUSTOM_OUTFIT_SLOT_BELT = "belt",
		CUSTOM_OUTFIT_SLOT_GLOVES = "gloves",
		CUSTOM_OUTFIT_SLOT_SHOES = "shoes",
		CUSTOM_OUTFIT_SLOT_HEAD = "head",
		CUSTOM_OUTFIT_SLOT_MASK = "wear_mask",
		CUSTOM_OUTFIT_SLOT_NECK = "neck",
		CUSTOM_OUTFIT_SLOT_L_EAR = "l_ear",
		CUSTOM_OUTFIT_SLOT_R_EAR = "r_ear",
		CUSTOM_OUTFIT_SLOT_GLASSES = "glasses",
		CUSTOM_OUTFIT_SLOT_ID = "wear_id",
		CUSTOM_OUTFIT_SLOT_PDA = "wear_pda",
		CUSTOM_OUTFIT_SLOT_L_POCKET = "l_store",
		CUSTOM_OUTFIT_SLOT_R_POCKET = "r_store",
		CUSTOM_OUTFIT_SLOT_SUIT_STORE = "s_store",
		CUSTOM_OUTFIT_SLOT_L_HAND = "l_hand",
		CUSTOM_OUTFIT_SLOT_R_HAND = "r_hand",
	)

	var/static/list/slot_to_item_flag = list(
		CUSTOM_OUTFIT_SLOT_UNIFORM = ITEM_SLOT_CLOTH_INNER,
		CUSTOM_OUTFIT_SLOT_SUIT = ITEM_SLOT_CLOTH_OUTER,
		CUSTOM_OUTFIT_SLOT_BACK = ITEM_SLOT_BACK,
		CUSTOM_OUTFIT_SLOT_BELT = ITEM_SLOT_BELT,
		CUSTOM_OUTFIT_SLOT_GLOVES = ITEM_SLOT_GLOVES,
		CUSTOM_OUTFIT_SLOT_SHOES = ITEM_SLOT_FEET,
		CUSTOM_OUTFIT_SLOT_HEAD = ITEM_SLOT_HEAD,
		CUSTOM_OUTFIT_SLOT_MASK = ITEM_SLOT_MASK,
		CUSTOM_OUTFIT_SLOT_NECK = ITEM_SLOT_NECK,
		CUSTOM_OUTFIT_SLOT_L_EAR = ITEM_SLOT_EAR_LEFT,
		CUSTOM_OUTFIT_SLOT_R_EAR = ITEM_SLOT_EAR_RIGHT,
		CUSTOM_OUTFIT_SLOT_GLASSES = ITEM_SLOT_EYES,
		CUSTOM_OUTFIT_SLOT_ID = ITEM_SLOT_ID,
		CUSTOM_OUTFIT_SLOT_PDA = ITEM_SLOT_PDA,
		CUSTOM_OUTFIT_SLOT_L_POCKET = ITEM_SLOT_POCKET_LEFT,
		CUSTOM_OUTFIT_SLOT_R_POCKET = ITEM_SLOT_POCKET_RIGHT,
		CUSTOM_OUTFIT_SLOT_SUIT_STORE = ITEM_SLOT_SUITSTORE,
		CUSTOM_OUTFIT_SLOT_L_HAND = ITEM_SLOT_HAND_LEFT,
		CUSTOM_OUTFIT_SLOT_R_HAND = ITEM_SLOT_HAND_RIGHT,
	)

	var/static/list/slot_holders = list(
		CUSTOM_OUTFIT_SLOT_UNIFORM,
		CUSTOM_OUTFIT_SLOT_SUIT,
		CUSTOM_OUTFIT_SLOT_BACK,
		CUSTOM_OUTFIT_SLOT_BELT,
	)

	var/static/list/slot_dependents = list(
		CUSTOM_OUTFIT_SLOT_UNIFORM = list(
			CUSTOM_OUTFIT_SLOT_L_POCKET,
			CUSTOM_OUTFIT_SLOT_R_POCKET,
			CUSTOM_OUTFIT_SLOT_ID,
			CUSTOM_OUTFIT_SLOT_PDA,
			CUSTOM_OUTFIT_SLOT_BELT,
		),
		CUSTOM_OUTFIT_SLOT_SUIT = list(
			CUSTOM_OUTFIT_SLOT_SUIT_STORE,
		),
	)

	var/static/list/external_body_zones = list(
		BODY_ZONE_HEAD,
		BODY_ZONE_CHEST,
		BODY_ZONE_PRECISE_GROIN,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
		BODY_ZONE_PRECISE_L_HAND,
		BODY_ZONE_PRECISE_R_HAND,
		BODY_ZONE_PRECISE_L_FOOT,
		BODY_ZONE_PRECISE_R_FOOT,
	)

	var/static/list/limb_status_options = list(
		"Ампутировано" = CUSTOM_OUTFIT_LIMB_STATUS_AMPUTATED,
		"Протез" = CUSTOM_OUTFIT_LIMB_STATUS_PROSTHETIC,
		"Аугментация" = CUSTOM_OUTFIT_LIMB_STATUS_AUGMENTED,
	)

	var/static/list/no_amputate_zones = list(
		BODY_ZONE_HEAD,
		BODY_ZONE_CHEST,
		BODY_ZONE_PRECISE_GROIN,
	)

	var/static/list/limb_amputation_dependents = list(
		BODY_ZONE_L_ARM = BODY_ZONE_PRECISE_L_HAND,
		BODY_ZONE_R_ARM = BODY_ZONE_PRECISE_R_HAND,
		BODY_ZONE_L_LEG = BODY_ZONE_PRECISE_L_FOOT,
		BODY_ZONE_R_LEG = BODY_ZONE_PRECISE_R_FOOT,
	)

	var/static/list/slot_base_type = list(
		CUSTOM_OUTFIT_SLOT_HEAD = /obj/item/clothing/head,
		CUSTOM_OUTFIT_SLOT_GLASSES = /obj/item/clothing/glasses,
		CUSTOM_OUTFIT_SLOT_L_EAR = /obj/item/radio/headset,
		CUSTOM_OUTFIT_SLOT_R_EAR = /obj/item/radio/headset,
		CUSTOM_OUTFIT_SLOT_NECK = /obj/item/clothing/neck,
		CUSTOM_OUTFIT_SLOT_MASK = /obj/item/clothing/mask,
		CUSTOM_OUTFIT_SLOT_UNIFORM = /obj/item/clothing/under,
		CUSTOM_OUTFIT_SLOT_SUIT = /obj/item/clothing/suit,
		CUSTOM_OUTFIT_SLOT_GLOVES = /obj/item/clothing/gloves,
		CUSTOM_OUTFIT_SLOT_SHOES = /obj/item/clothing/shoes,
		CUSTOM_OUTFIT_SLOT_BELT = /obj/item/storage/belt,
		CUSTOM_OUTFIT_SLOT_ID = /obj/item/card/id,
		CUSTOM_OUTFIT_SLOT_PDA = /obj/item/pda,
		CUSTOM_OUTFIT_SLOT_BACK = /obj/item/storage/backpack,
	)

	var/static/list/slot_any_item = list(
		CUSTOM_OUTFIT_SLOT_SUIT_STORE,
		CUSTOM_OUTFIT_SLOT_L_HAND,
		CUSTOM_OUTFIT_SLOT_R_HAND,
		CUSTOM_OUTFIT_SLOT_L_POCKET,
		CUSTOM_OUTFIT_SLOT_R_POCKET,
	)

	var/static/list/internal_organ_options = list(
		"Глаза" = /obj/item/organ/internal/eyes/cybernetic,
		"Уши" = /obj/item/organ/internal/ears/cybernetic,
		"Сердце" = /obj/item/organ/internal/heart/cybernetic,
		"Лёгкие" = /obj/item/organ/internal/lungs/cybernetic,
		"Печень" = /obj/item/organ/internal/liver/cybernetic,
		"Почки" = /obj/item/organ/internal/kidneys/cybernetic,
	)

	var/static/list/head_appearance_vars = list(
		"h_style",
		"f_style",
		"hair_colour",
		"facial_colour",
		"h_grad_style",
		"h_grad_colour",
		"sec_hair_colour",
	)

	var/static/list/reagent_option_cache = list()
	var/static/list/slot_option_cache = list()

/datum/custom_outfit/New(mob/target_mob)
	src.target_mob = target_mob
	edited_outfit = new /datum/outfit
	edited_outfit.name = CUSTOM_OUTFIT_DEFAULT_NAME
	if(!ishuman(target_mob))
		return
	var/mob/living/carbon/human/human_target = target_mob
	capture_current_outfit(human_target)

/datum/custom_outfit/Destroy()
	target_mob = null
	QDEL_NULL(preview_view)
	QDEL_NULL(check_dummy)
	check_dummy_species_type = null
	fit_cache.Cut()
	preset_storage_cache.Cut()
	preset_mod_cache.Cut()
	belt_contents.Cut()
	nested_storage_contents.Cut()
	QDEL_NULL(dental_editor)
	QDEL_NULL(dental_holder)
	QDEL_NULL(id_card_editor)
	QDEL_NULL(mod_editor)
	LAZYCLEARLIST(mod_module_paths)
	LAZYCLEARLIST(mod_active_modules)
	LAZYCLEARLIST(mod_deployed_parts)
	LAZYCLEARLIST(mod_part_path_cache)
	LAZYCLEARLIST(mod_defaults_cache)
	QDEL_NULL(edited_outfit)
	LAZYCLEARLIST(external_augmentations)
	LAZYCLEARLIST(internal_augmentations)
	LAZYCLEARLIST(arm_implant_sides)
	LAZYCLEARLIST(reagent_volumes)
	return ..()

/datum/custom_outfit/ui_close(mob/user)
	. = ..()
	qdel(src)

/datum/custom_outfit/ui_state(mob/user)
	return ADMIN_STATE(R_EVENT)

/datum/custom_outfit/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "CustomOutfit")
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/custom_outfit/ui_static_data(mob/user)
	. = ..()
	.["access_regions"] = get_accesslist_static_data(REGION_GENERAL, REGION_TAIPAN)
	.["joblist"] = get_joblist_for_tgui()

/datum/custom_outfit/ui_data(mob/user, datum/tgui/ui = null)
	var/list/data = list()
	data["outfit"] = serialize_outfit()

	data["backpack_items"] = serialize_backpack()
	data["belt_items"] = serialize_belt()
	data["implants"] = serialize_implants()
	data["augmentations"] = serialize_augmentations()
	data["dental_reagents"] = serialize_reagents()
	data["has_dental_implant"] = length(reagent_volumes) > 0
	if(pending_save_json)
		data["save_file_json"] = pending_save_json
		data["save_file_name"] = pending_save_name
	if(!QDELETED(target_mob) && ishuman(target_mob))
		var/mob/living/carbon/human/human_target = target_mob
		data["target_name"] = human_target.name
		data["target_valid"] = TRUE
		data["backpack_is_storage"] = !!get_back_content_storage(human_target.back)
		if(preview_dirty)
			if(!preview_pending)
				preview_pending = TRUE
				addtimer(CALLBACK(src, PROC_REF(regenerate_preview_dummy)), 1)
		if(QDELETED(preview_view))
			preview_view = new /atom/movable/screen/map_view/character_preview
			preview_view.generate_view("custom_outfit_preview_[UID()]")
		preview_view.update_body()
		data["character_preview_view"] = preview_view.assigned_map
		ensure_preview_view(user, ui?.window)
	else
		data["target_name"] = null
		data["target_valid"] = FALSE
		data["backpack_is_storage"] = FALSE
	return data

/datum/custom_outfit/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	. = FALSE
	var/mob/user = ui.user
	if(!user)
		return TRUE

	switch(action)
		if(CUSTOM_OUTFIT_ACTION_LOAD_DATA)
			. = load_from_json(user, params["json"])

		if(CUSTOM_OUTFIT_ACTION_SAVE)
			save_to_client(user)
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_SAVE_ACK)
			clear_pending_save()
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_APPLY)
			apply_outfit(user)
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_ADD_IMPLANT)
			if(choose_implant(user))
				body_dirty = TRUE
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_ADD_BACKPACK_ITEM)
			if(choose_backpack_item(user))
				backpack_dirty = TRUE
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_ADD_BELT_ITEM)
			if(choose_belt_item(user))
				belt_dirty = TRUE
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_REMOVE_BELT_ITEM)
			if(remove_belt_item(user, get_path_param(params)))
				belt_dirty = TRUE
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_ADD_STORAGE_ITEM)
			if(choose_storage_item(user, params["container"], params["parent"]))
				mark_container_dirty(params["container"])
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_REMOVE_STORAGE_ITEM)
			if(remove_nested_storage_item(user, params["container"], params["parent"], get_path_param(params)))
				mark_container_dirty(params["container"])
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_REMOVE_IMPLANT)
			var/implant_path = get_path_param(params)
			if(implant_path && ((implant_path in edited_outfit.implants) || (implant_path in edited_outfit.cybernetic_implants)))
				edited_outfit.implants -= implant_path
				edited_outfit.cybernetic_implants -= implant_path
				arm_implant_sides -= implant_path
				body_dirty = TRUE
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_REMOVE_BACKPACK_ITEM)
			if(remove_backpack_item(user, get_path_param(params)))
				backpack_dirty = TRUE
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_ADD_AUGMENTATION)
			if(choose_augmentation(user))
				body_dirty = TRUE
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_REMOVE_AUGMENTATION)
			if(remove_augmentation(params["zone"]))
				body_dirty = TRUE
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_DENTAL_IMPLANT)
			if(length(reagent_volumes))
				if(!QDELETED(dental_holder) && dental_holder.reagents)
					dental_holder.reagents.clear_reagents()
				reagent_volumes = list()
				dental_dirty = TRUE
			else
				open_dental_editor(user)
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_CLICK)
			choose_item(user, params["slot"])
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_CLEAR)
			clear_slot(params["slot"])
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_EDIT_ID)
			ensure_id_card_data()
			open_id_card_editor(user)
			. = TRUE

		if(CUSTOM_OUTFIT_ACTION_EDIT_MOD)
			open_mod_editor(user)
			. = TRUE

	if(. && !QDELETED(ui))
		preview_dirty = TRUE
		SStgui.try_update_ui(user, src, ui)
	return .

/datum/custom_outfit/proc/regenerate_preview_dummy()
	preview_pending = FALSE
	if(QDELETED(src) || QDELETED(preview_view))
		return
	preview_view.rebuild_dummy(src)
	preview_dirty = FALSE
	SStgui.update_uis(src)

/datum/custom_outfit/proc/get_path_param(list/params)
	var/path_text = params["path"]
	if(!path_text)
		path_text = params["ref"]
	return text2path(path_text)

/datum/custom_outfit/proc/get_joblist_for_tgui()
	. = list()
	for(var/job_title in GLOB.joblist)
		. += job_title
	. += "Custom"
	return .

/datum/custom_outfit/proc/get_ranklist_for_tgui()
	. = list()
	for(var/job_title in GLOB.joblist)
		var/datum/job/job_datum = GLOB.joblist[job_title]
		if(job_datum && job_datum.admin_only)
			continue
		. += job_title
	for(var/rank in CUSTOM_OUTFIT_EXTRA_RANKS)
		. += rank
	return .

/datum/custom_outfit/proc/is_valid_item_entry(item_path, count)
	return CUSTOM_OUTFIT_IS_VALID_ITEM_ENTRY(item_path, count)

/datum/custom_outfit/proc/get_slot_options(base_type)
	. = slot_option_cache[base_type]
	if(.)
		return
	. = list()
	for(var/item_path in valid_subtypesof(base_type))
		var/obj/item/item_ref = item_path
		var/item_name = initial(item_ref.name)
		if(!item_name)
			continue
		.["[item_name] ([item_path])"] = item_path
	slot_option_cache[base_type] = .

/datum/custom_outfit/proc/capture_current_outfit(mob/living/carbon/human/human_target)
	for(var/outfit_slot, human_slot in slot_to_human_var)
		var/obj/item/equipped_item = human_target.vars[human_slot]
		if(!equipped_item)
			continue
		if(is_mod_part(equipped_item, human_target))
			continue
		edited_outfit.vars[outfit_slot] = equipped_item.type
	capture_id_card_data(human_target)
	capture_dental(human_target)
	capture_backpack(human_target)
	capture_belt(human_target)
	capture_implants(human_target)
	capture_augmentations(human_target)
	capture_mod_suit(human_target)

/datum/custom_outfit/proc/capture_id_card_data(mob/living/carbon/human/human_target)
	var/obj/item/id_slot = human_target.wear_id
	if(!id_slot)
		id_card_data = null
		return
	var/obj/item/card/id/id_card = id_slot.GetID()
	if(!is_id_card(id_card))
		id_card_data = null
		return
	id_card_data = list(
		"name" = id_card.registered_name,
		"assignment" = id_card.assignment,
		"rank" = id_card.rank,
		"access" = id_card.access.Copy(),
		"sex" = id_card.sex,
		"age" = id_card.age,
		"blood_type" = id_card.blood_type,
		"dna_hash" = id_card.dna_hash,
		"fingerprint_hash" = id_card.fingerprint_hash,
		"associated_account_number" = id_card.associated_account_number,
		"mining_points" = id_card.mining_points,
		"untrackable" = id_card.untrackable,
	)

/datum/custom_outfit/proc/is_valid_back_item(item_path)
	return ispath(item_path, /obj/item/storage/backpack) || CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(item_path)

/datum/custom_outfit/proc/get_back_content_storage(obj/item/back_item)
	if(QDELETED(back_item))
		return null
	if(isstorage(back_item))
		return back_item
	if(CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(back_item.type))
		var/obj/item/mod/control/mod_control = back_item
		return mod_control.bag
	return null

/// Returns the MOD control unit type path currently configured in the back slot.
/datum/custom_outfit/proc/get_mod_suit_path()
	return edited_outfit.vars[CUSTOM_OUTFIT_SLOT_BACK]

/// Returns TRUE if the back slot holds a MOD control unit.
/datum/custom_outfit/proc/has_mod_suit()
	return CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(get_mod_suit_path())

/// Returns the type paths of the parts the given MOD control unit type is built from. Reads the theme directly so no suit has to be spawned.
/datum/custom_outfit/proc/get_mod_part_paths(suit_path)
	. = list()
	if(!CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(suit_path))
		return
	if(suit_path in mod_part_path_cache)
		return mod_part_path_cache[suit_path]
	var/obj/item/mod/control/mod_ref = suit_path
	var/theme_path = initial(mod_ref.theme)
	if(!theme_path)
		return
	var/datum/mod_theme/theme = GLOB.mod_themes[theme_path]
	if(isnull(theme))
		return
	var/skin = initial(mod_ref.skin) || theme.default_skin
	if(ispath(suit_path, /obj/item/mod/control/pre_equipped))
		var/obj/item/mod/control/pre_equipped/pre_ref = suit_path
		skin = initial(pre_ref.applied_skin) || skin
	var/variants = theme.variants[skin]
	if(!variants)
		variants = theme.variants[theme.default_skin]
	if(!islist(variants))
		return
	for(var/part_path in variants)
		if(ispath(part_path, /obj/item))
			. += part_path
	mod_part_path_cache[suit_path] = .
	return .

/datum/custom_outfit/proc/reset_mod_configuration(suit_path = null)
	mod_suit_active = FALSE
	LAZYCLEARLIST(mod_module_paths)
	LAZYCLEARLIST(mod_active_modules)
	LAZYCLEARLIST(mod_deployed_parts)
	if(isnull(suit_path))
		if(!has_mod_suit())
			return
		suit_path = get_mod_suit_path()
	if(!CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(suit_path))
		return
	for(var/module_path in get_mod_suit_defaults(suit_path))
		mod_module_paths += module_path
	mod_active_modules = mod_module_paths.Copy()
	mod_configured_for = suit_path

/// Returns the module type paths the given MOD suit type is built with. The
/// engine installs them in Initialize, so a temporary suit is spawned and read
/// instead of inspecting the type, and the result is cached per suit type.
/// Arguments:
/// * suit_path - type path of the MOD control unit.
/datum/custom_outfit/proc/get_mod_suit_defaults(suit_path)
	. = list()
	if(!CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(suit_path))
		return
	if(suit_path in mod_defaults_cache)
		return mod_defaults_cache[suit_path]
	var/obj/item/mod/control/temporary_suit = new suit_path
	for(var/obj/item/mod/module/module as anything in temporary_suit.modules)
		. += module.type
	qdel(temporary_suit)
	mod_defaults_cache[suit_path] = .
	return .

/// Restores the suit defaults when the configured suit differs from the one the
/// current module setup was built for. Safe to call on every apply.
/datum/custom_outfit/proc/ensure_mod_configuration()
	if(!has_mod_suit())
		reset_mod_configuration()
		return
	if(mod_configured_for == get_mod_suit_path())
		return
	reset_mod_configuration()

/// Reads the current MOD configuration off the given human.
/datum/custom_outfit/proc/capture_mod_suit(mob/living/carbon/human/human_target)
	reset_mod_configuration()
	var/obj/item/back_item = human_target.back
	if(!CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(back_item?.type))
		return
	var/obj/item/mod/control/mod_control = back_item
	mod_suit_active = mod_control.active
	for(var/obj/item/mod/module/module as anything in mod_control.modules)
		if(module.type in mod_module_paths)
			continue
		mod_module_paths += module.type
	mod_active_modules = mod_module_paths.Copy()
	for(var/obj/item/part as anything in mod_control.get_parts())
		if(part.loc != mod_control)
			mod_deployed_parts += part.type
	mod_configured_for = back_item.type

/datum/custom_outfit/proc/apply_mod_suit(mob/living/carbon/human/human_target)
	var/obj/item/back_item = human_target.back
	if(!CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(back_item?.type))
		return
	var/obj/item/mod/control/mod_control = back_item
	ensure_mod_configuration()
	mod_control.open = TRUE
	apply_mod_modules(mod_control)
	mod_control.open = FALSE
	if(mod_suit_active && !mod_control.active)
		mod_control.quick_activation()
	if(!mod_suit_active && mod_control.active)
		mod_control.control_activation(is_on = FALSE)
	pin_mod_modules(mod_control, human_target)
	apply_mod_deployed_parts(mod_control)

/datum/custom_outfit/proc/pin_mod_modules(obj/item/mod/control/mod_control, mob/living/carbon/human/wearer)
	for(var/obj/item/mod/module/module as anything in mod_control.modules)
		if(module.pinned_to[wearer.UID()])
			continue
		module.pin(wearer)

//// Returns TRUE if the given type path is present in a list of type paths.
/// Arguments:
/// * path - type path to look for.
/// * paths - list of type paths to search.
/datum/custom_outfit/proc/is_path_configured(path, list/paths)
	for(var/configured_path in paths)
		if(configured_path == path)
			return TRUE
	return FALSE

/datum/custom_outfit/proc/apply_mod_deployed_parts(obj/item/mod/control/mod_control)
	for(var/obj/item/part as anything in mod_control.get_parts())
		var/should_deploy = is_path_configured(part.type, mod_deployed_parts)
		var/is_deployed = part.loc != mod_control
		if(!should_deploy)
			if(is_deployed)
				mod_control.retract(null, part, instant = TRUE)
			continue
		if(!is_deployed)
			mod_control.deploy(null, part, instant = TRUE)
			continue
		if(mod_control.active && !mod_control.get_part_datum(part).sealed)
			mod_control.seal_part(part, is_sealed = TRUE)

/datum/custom_outfit/proc/apply_mod_modules(obj/item/mod/control/mod_control)
	for(var/obj/item/mod/module/module as anything in mod_control.modules.Copy())
		if(module.type in mod_module_paths)
			continue
		mod_control.uninstall(module)
		qdel(module)
	for(var/module_path in mod_module_paths)
		if(!CUSTOM_OUTFIT_IS_MOD_MODULE_PATH(module_path))
			continue
		if(get_installed_module(mod_control, module_path))
			continue
		mod_control.install(new module_path)

/// Returns the installed module of the given type on the suit, if any.
/datum/custom_outfit/proc/get_installed_module(obj/item/mod/control/mod_control, module_path)
	for(var/obj/item/mod/module/module as anything in mod_control.modules)
		if(module.type == module_path)
			return module
	return null

/// Opens the MODsuit editor window for the given user.
/datum/custom_outfit/proc/open_mod_editor(mob/user)
	if(!has_mod_suit())
		tgui_alert(user, "В слоте спины нет МЭК-костюма.")
		return FALSE
	ensure_mod_configuration()
	if(QDELETED(mod_editor))
		mod_editor = new /datum/custom_outfit_mod_editor(src)
	mod_editor.ui_interact(user)
	return TRUE

/// Returns the list of all installable MOD module type paths keyed by a display label.
/datum/custom_outfit/proc/get_mod_module_options()
	var/list/module_options = list()
	for(var/module_path in subtypesof(/obj/item/mod/module))
		if(!CUSTOM_OUTFIT_IS_MOD_MODULE_PATH(module_path))
			continue
		var/obj/item/mod/module/module_ref = module_path
		var/module_name = initial(module_ref.name)
		if(!module_name)
			continue
		module_options["[module_name] ([module_path])"] = module_path
	return module_options

/// Reads the current dental implant contents off the given human.
/datum/custom_outfit/proc/capture_dental(mob/living/carbon/human/human_target)
	reagent_volumes = list()
	for(var/obj/item/reagent_containers/food/pill/dental_implant/pill in human_target.contents)
		if(QDELETED(pill) || !pill.reagents)
			continue
		for(var/datum/reagent/reagent_instance in pill.reagents.reagent_list)
			if(reagent_instance.volume > 0)
				reagent_volumes[reagent_instance.type] = reagent_instance.volume

/datum/custom_outfit/proc/capture_backpack(mob/living/carbon/human/human_target)
	var/obj/item/back_storage = get_back_content_storage(human_target.back)
	if(!back_storage)
		return
	for(var/obj/item/backpack_item in back_storage.contents)
		edited_outfit.backpack_contents[backpack_item.type] = (edited_outfit.backpack_contents[backpack_item.type] || 0) + 1
		if(isstorage(backpack_item))
			capture_nested_contents(backpack_item, CUSTOM_OUTFIT_CONTAINER_BACKPACK)

/// Returns the preset contents of a storage item type - populate_contents() as a list(path = count).
/// Arguments:
/// * storage_path - type path of the storage item to inspect.
/datum/custom_outfit/proc/get_preset_storage_contents(storage_path)
	if(storage_path in preset_storage_cache)
		return preset_storage_cache[storage_path]
	var/obj/item/storage/sample = new storage_path(null)
	var/list/preset = list()
	for(var/obj/item/preset_item in sample.contents)
		preset[preset_item.type] = (preset[preset_item.type] || 0) + 1
	QDEL_LIST(sample.contents)
	qdel(sample)
	preset_storage_cache[storage_path] = preset
	return preset

/// Adds the preset contents of a storage item type to the outfit backpack
/datum/custom_outfit/proc/merge_backpack_presets(storage_path)
	var/list/preset = get_preset_storage_contents(storage_path)
	for(var/item_path, count in preset)
		edited_outfit.backpack_contents[item_path] = (edited_outfit.backpack_contents[item_path] || 0) + count

/// Adds the preset bag contents of a MOD control unit type to the outfit backpack list (path = count).
/datum/custom_outfit/proc/get_preset_mod_back_contents(mod_path)
	if(mod_path in preset_mod_cache)
		return preset_mod_cache[mod_path]
	var/list/preset = list()
	var/obj/item/mod/control/sample = new mod_path(null)
	if(sample.bag)
		for(var/obj/item/preset_item in sample.bag.contents)
			preset[preset_item.type] = (preset[preset_item.type] || 0) + 1
		QDEL_LIST(sample.bag.contents)
	qdel(sample)
	preset_mod_cache[mod_path] = preset
	return preset

/// Adds the preset bag contents of a MOD control unit type to the outfit backpack
/datum/custom_outfit/proc/merge_mod_backpack_presets(mod_path)
	var/list/preset = get_preset_mod_back_contents(mod_path)
	for(var/item_path, count in preset)
		edited_outfit.backpack_contents[item_path] = (edited_outfit.backpack_contents[item_path] || 0) + count

/// Adds the preset contents of a storage item type to the belt list
/// Arguments:
/// * storage_path - type path of the storage item
/datum/custom_outfit/proc/merge_belt_presets(storage_path)
	var/list/preset = get_preset_storage_contents(storage_path)
	for(var/item_path, count in preset)
		belt_contents[item_path] = (belt_contents[item_path] || 0) + count

/datum/custom_outfit/proc/capture_belt(mob/living/carbon/human/human_target)
	if(!isstorage(human_target.belt))
		return
	for(var/obj/item/belt_item in human_target.belt.contents)
		belt_contents[belt_item.type] = (belt_contents[belt_item.type] || 0) + 1
		if(isstorage(belt_item))
			capture_nested_contents(belt_item, CUSTOM_OUTFIT_CONTAINER_BELT)

/// Captures the contents of a storage item already worn (inside backpack/belt)
/// into the nested storage map so it can be edited in the UI.
/// Arguments:
/// * parent_storage - the storage item inside the container.
/// * container_key - "backpack" or "belt".
/datum/custom_outfit/proc/capture_nested_contents(obj/item/storage/parent_storage, container_key)
	var/parent_key = "[parent_storage.type]"
	var/list/parent_nested = nested_storage_contents[container_key]
	var/list/children = parent_nested[parent_key] || list()
	for(var/obj/item/child_item in parent_storage.contents)
		children[child_item.type] = (children[child_item.type] || 0) + 1
	parent_nested[parent_key] = children

/// Initializes the nested contents of a storage item added to a container from
/// its own preset (populate_contents) items, so the box's contents can be
/// viewed and edited right away. Only seeds the entry once per box path.
/// Arguments:
/// * container_key - "backpack" or "belt".
/// * storage_path - the storage item's type path.
/datum/custom_outfit/proc/ensure_nested_presets(container_key, storage_path)
	var/parent_key = "[storage_path]"
	var/list/container_nested = nested_storage_contents[container_key]
	if(parent_key in container_nested)
		return
	var/list/preset = get_preset_storage_contents(storage_path)
	if(!preset)
		return
	var/list/children = list()
	for(var/item_path, count in preset)
		children[item_path] = count
	container_nested[parent_key] = children

/// Marks the given container's contents as changed so the next Apply resyncs
/// them (used after editing nested storage contents).
/// Arguments:
/// * container_key - "backpack" or "belt".
/datum/custom_outfit/proc/mark_container_dirty(container_key)
	switch(container_key)
		if(CUSTOM_OUTFIT_CONTAINER_BACKPACK)
			backpack_dirty = TRUE
		if(CUSTOM_OUTFIT_CONTAINER_BELT)
			belt_dirty = TRUE

/datum/custom_outfit/proc/capture_implants(mob/living/carbon/human/human_target)
	for(var/obj/item/implant/implant in human_target.contents)
		if(!(implant.type in edited_outfit.implants))
			edited_outfit.implants += implant.type
	for(var/obj/item/organ/internal/cyberimp/cyberimp_organ in human_target.internal_organs)
		if(!(cyberimp_organ.type in edited_outfit.cybernetic_implants))
			edited_outfit.cybernetic_implants += cyberimp_organ.type
		if(is_arm_cyberimp_path(cyberimp_organ.type))
			arm_implant_sides[cyberimp_organ.type] = cyberimp_organ.parent_organ_zone
/datum/custom_outfit/proc/capture_augmentations(mob/living/carbon/human/human_target)
	for(var/body_zone in external_body_zones)
		var/obj/item/organ/external/limb = human_target.get_organ(body_zone)
		if(!limb)
			external_augmentations[body_zone] = list(
				"status" = CUSTOM_OUTFIT_LIMB_STATUS_AMPUTATED,
				"company" = null,
			)
			continue
		if(limb.is_robotic())
			external_augmentations[body_zone] = list(
				"status" = limb.tough ? CUSTOM_OUTFIT_LIMB_STATUS_AUGMENTED : CUSTOM_OUTFIT_LIMB_STATUS_PROSTHETIC,
				"company" = limb.model || CUSTOM_OUTFIT_DEFAULT_COMPANY,
			)
	for(var/obj/item/organ/internal/organ in human_target.internal_organs)
		if(istype(organ, /obj/item/organ/internal/cyberimp))
			continue
		if(organ.is_robotic())
			internal_augmentations[organ.type] = TRUE

/datum/custom_outfit/proc/serialize_outfit()
	var/list/outfit_data = edited_outfit.get_json_data()
	. = list()
	for(var/slot, slot_path in outfit_data)
		.[slot] = entry(slot_path)
	if(edited_outfit.vars[CUSTOM_OUTFIT_SLOT_ID])
		var/list/id_entry = .[CUSTOM_OUTFIT_SLOT_ID]
		if(islist(id_entry) && id_card_data)
			id_entry["id_card"] = serialize_id_card_data()
	var/list/back_entry = .[CUSTOM_OUTFIT_SLOT_BACK]
	if(islist(back_entry))
		back_entry["is_mod"] = has_mod_suit()

/datum/custom_outfit/proc/serialize_backpack()
	return serialize_container(CUSTOM_OUTFIT_CONTAINER_BACKPACK, edited_outfit.backpack_contents)

/datum/custom_outfit/proc/serialize_belt()
	return serialize_container(CUSTOM_OUTFIT_CONTAINER_BELT, belt_contents)

/// Builds the UI item list for a storage container, embedding each nested
/// storage item's own contents (one level deep).
/// Arguments:
/// * container_key - "backpack" or "belt".
/// * contents - the container's flat list(path = count).
/datum/custom_outfit/proc/serialize_container(container_key, list/contents)
	. = list()
	for(var/item_path, count in contents)
		if(!CUSTOM_OUTFIT_IS_VALID_ITEM_ENTRY(item_path, count))
			continue
		var/list/item_data = entry(item_path)
		if(!islist(item_data))
			continue
		item_data["count"] = count
		if(CUSTOM_OUTFIT_IS_STORAGE_PATH(item_path))
			item_data["is_storage"] = TRUE
			item_data["storage_items"] = serialize_nested(container_key, "[item_path]")
		. += list(item_data)

/// Serializes the contents of a single nested storage item as a UI item list.
/// Arguments:
/// * container_key - "backpack" or "belt".
/// * parent_path - the parent storage item's type path in string form.
/datum/custom_outfit/proc/serialize_nested(container_key, parent_path)
	. = list()
	var/list/container_nested = nested_storage_contents[container_key]
	var/list/children = container_nested ? container_nested[parent_path] : null
	if(!children)
		return .
	for(var/item_path, child_count in children)
		if(!CUSTOM_OUTFIT_IS_VALID_ITEM_ENTRY(item_path, child_count))
			continue
		var/list/item_data = entry(item_path)
		if(!islist(item_data))
			continue
		item_data["count"] = child_count
		. += list(item_data)

/datum/custom_outfit/proc/serialize_implants()
	. = list()
	for(var/implant_path in edited_outfit.implants)
		. += list(entry(implant_path))
	for(var/cyberimp_path in edited_outfit.cybernetic_implants)
		. += list(entry(cyberimp_path))

/datum/custom_outfit/proc/serialize_augmentations()
	. = list()
	for(var/body_zone, limb_data in external_augmentations)
		var/status = limb_data["status"]
		var/company = limb_data["company"]
		var/status_name
		switch(status)
			if(CUSTOM_OUTFIT_LIMB_STATUS_AMPUTATED)
				status_name = "Ампутировано"
			if(CUSTOM_OUTFIT_LIMB_STATUS_PROSTHETIC)
				status_name = "Протез"
			if(CUSTOM_OUTFIT_LIMB_STATUS_AUGMENTED)
				status_name = "Аугментация"
		. += list(list(
			"zone" = body_zone,
			"zone_name" = parse_zone(body_zone),
			"status" = status,
			"status_name" = status_name,
			"company" = company,
			"kind" = "external",
		))
	for(var/organ_path in internal_augmentations)
		if(!CUSTOM_OUTFIT_IS_INTERNAL_ORGAN_PATH(organ_path))
			continue
		var/obj/item/organ/internal/organ_ref = organ_path
		. += list(list(
			"zone" = "[organ_path]",
			"zone_name" = initial(organ_ref.name),
			"model" = null,
			"company" = CUSTOM_OUTFIT_DEFAULT_COMPANY,
			"kind" = "internal",
		))

/datum/custom_outfit/proc/serialize_reagents()
	. = list()
	for(var/reagent_path, amount in reagent_volumes)
		if(!CUSTOM_OUTFIT_IS_VALID_REAGENT_VOLUME(reagent_path, amount))
			continue
		var/datum/reagent/reagent_ref = reagent_path
		. += list(list(
			"name" = initial(reagent_ref.name),
			"amount" = amount,
		))

/datum/custom_outfit/proc/entry(data)
	if(CUSTOM_OUTFIT_IS_ITEM_PATH(data))
		var/obj/item/item_path = data
		return list(
			"path" = "[item_path]",
			"name" = initial(item_path.name),
			"desc" = initial(item_path.desc),
			"icon" = initial(item_path.icon),
			"icon_state" = initial(item_path.icon_state),
		)
	return data

/datum/custom_outfit/proc/initialize_id_card_data(id_card_path)
	if(!CUSTOM_OUTFIT_IS_ID_CARD_PATH(id_card_path))
		id_card_data = null
		return
	var/obj/item/card/id/id_card_ref = id_card_path
	var/list/initial_access = initial(id_card_ref.access)
	id_card_data = list(
		"name" = initial(id_card_ref.registered_name),
		"assignment" = initial(id_card_ref.assignment),
		"rank" = initial(id_card_ref.rank),
		"access" = islist(initial_access) ? initial_access.Copy() : list(),
		"sex" = initial(id_card_ref.sex),
		"age" = initial(id_card_ref.age),
		"blood_type" = initial(id_card_ref.blood_type),
		"dna_hash" = initial(id_card_ref.dna_hash),
		"fingerprint_hash" = initial(id_card_ref.fingerprint_hash),
		"associated_account_number" = initial(id_card_ref.associated_account_number),
		"mining_points" = initial(id_card_ref.mining_points),
		"untrackable" = initial(id_card_ref.untrackable),
	)

/datum/custom_outfit/proc/ensure_id_card_data()
	if(!id_card_data)
		id_card_data = list(
			"name" = null,
			"assignment" = null,
			"rank" = null,
			"access" = list(),
			"sex" = null,
			"age" = null,
			"blood_type" = null,
			"dna_hash" = null,
			"fingerprint_hash" = null,
			"associated_account_number" = null,
			"mining_points" = null,
			"untrackable" = FALSE,
		)

/datum/custom_outfit/proc/serialize_id_card_data()
	if(!id_card_data)
		return
	. = list(
		"name" = id_card_data["name"],
		"assignment" = id_card_data["assignment"],
		"rank" = id_card_data["rank"],
		"access" = id_card_data["access"],
		"sex" = id_card_data["sex"],
		"age" = id_card_data["age"],
		"blood_type" = id_card_data["blood_type"],
		"dna_hash" = id_card_data["dna_hash"],
		"fingerprint_hash" = id_card_data["fingerprint_hash"],
		"associated_account_number" = id_card_data["associated_account_number"],
		"mining_points" = id_card_data["mining_points"],
		"untrackable" = id_card_data["untrackable"],
	)

/datum/custom_outfit/proc/apply_id_card_data(mob/living/carbon/human/human_target)
	if(!id_card_data)
		return
	var/obj/item/id_slot = human_target.wear_id
	if(!id_slot)
		return
	var/obj/item/card/id/id_card = id_slot.GetID()
	if(!is_id_card(id_card))
		return
	if(!isnull(id_card_data["name"]))
		id_card.registered_name = id_card_data["name"]
	if(!isnull(id_card_data["assignment"]))
		id_card.assignment = id_card_data["assignment"]
	if(islist(id_card_data["access"]))
		var/list/access_to_apply = id_card_data["access"]
		id_card.access = access_to_apply.Copy()
	if(!isnull(id_card_data["sex"]))
		id_card.sex = id_card_data["sex"]
	if(isnum(id_card_data["age"]))
		id_card.age = id_card_data["age"]
	if(!isnull(id_card_data["blood_type"]))
		id_card.blood_type = id_card_data["blood_type"]
	if(!isnull(id_card_data["dna_hash"]))
		id_card.dna_hash = id_card_data["dna_hash"]
	if(!isnull(id_card_data["fingerprint_hash"]))
		id_card.fingerprint_hash = id_card_data["fingerprint_hash"]
	if(isnum(id_card_data["associated_account_number"]))
		id_card.associated_account_number = id_card_data["associated_account_number"]
	if(isnum(id_card_data["mining_points"]))
		id_card.mining_points = id_card_data["mining_points"]
	if(!isnull(id_card_data["untrackable"]))
		id_card.untrackable = id_card_data["untrackable"]
	if(!isnull(id_card_data["rank"]))
		id_card.rank = id_card_data["rank"]
	else if(!isnull(id_card_data["assignment"]))
		id_card.rank = id_card_data["assignment"]
	var/obj/item/pda/worn_pda = human_target.wear_pda
	if(istype(worn_pda))
		worn_pda.ownjob = id_card.assignment
		worn_pda.ownrank = id_card.rank
	id_card.update_label()
	id_card.RebuildHTML()
	human_target.sec_hud_set_ID()

/datum/custom_outfit/proc/grant_access_in_region(region_id)
	ensure_id_card_data()
	var/list/region_accesses = get_region_accesses(region_id)
	if(islist(region_accesses))
		for(var/access in region_accesses)
			if(isnum(access) && !(access in id_card_data["access"]))
				id_card_data["access"] += access
	return TRUE

/datum/custom_outfit/proc/deny_access_in_region(region_id)
	ensure_id_card_data()
	var/list/region_accesses = get_region_accesses(region_id)
	if(islist(region_accesses))
		for(var/access in region_accesses)
			if(isnum(access))
				id_card_data["access"] -= access
	return TRUE

/datum/custom_outfit/proc/make_final_outfit(preserve_implants = FALSE)
	var/datum/outfit/final_outfit = new edited_outfit.type
	final_outfit.copy_from(edited_outfit)
	if(!preserve_implants)
		final_outfit.implants.Cut()
		final_outfit.cybernetic_implants.Cut()
	return final_outfit

/// Returns TRUE if the item can be equipped (can_equip).
/datum/custom_outfit/proc/item_fits_species(obj/item/item_path, slot_flag, mob/living/carbon/human/human)
	if(!CUSTOM_OUTFIT_IS_CLOTHING_PATH(item_path) || !ishuman(human) || !human.dna?.species)
		return TRUE
	if(human.is_general_slot(slot_flag))
		return TRUE
	if(slot_flag & CUSTOM_OUTFIT_SIMPLE_EQUIP_SLOTS)
		return item_fits_species_can_equip(item_path, slot_flag, human)
	return item_restricted_for_species(item_path, human)

/datum/custom_outfit/proc/item_fits_species_can_equip(obj/item/item_path, slot_flag, mob/living/carbon/human/human)
	ensure_check_dummy(human)
	var/datum/species/species = human.dna.species
	var/cache_key = "[species.type]_[item_path]_[slot_flag]"
	if(cache_key in fit_cache)
		return fit_cache[cache_key]
	var/obj/item/item_instance = new item_path(null)
	. = species.can_equip(item_instance, slot_flag, check_dummy, disable_warning = TRUE, bypass_obscured = TRUE, bypass_equip_delay_self = TRUE, bypass_incapacitated = TRUE)
	qdel(item_instance)
	fit_cache[cache_key] = .
	return .

/datum/custom_outfit/proc/item_restricted_for_species(obj/item/item_path, mob/living/carbon/human/human)
	var/obj/item/clothing/cloth_template = item_path
	var/list/restricted = initial(cloth_template.species_restricted)
	if(!restricted)
		return TRUE
	var/species_name = human.dna.species.name
	var/wearable = ("exclude" in restricted) ? !(species_name in restricted) : (species_name in restricted)
	if(wearable && human.dna.species.is_monkeybasic && ("lesser form" in restricted))
		wearable = FALSE
	return wearable

/// Ensures a clean dummy human of the given human's species exists for
/// can_equip-based checks.
/datum/custom_outfit/proc/ensure_check_dummy(mob/living/carbon/human/human)
	var/species_type = human.dna.species.type
	if(!QDELETED(check_dummy) && check_dummy_species_type == species_type)
		return
	QDEL_NULL(check_dummy)
	check_dummy = new human.type
	check_dummy_species_type = species_type
	check_dummy.set_species(species_type, skip_same_check = TRUE)
	fit_cache.Cut()

/// Returns TRUE if an internal organ can be implanted into the given human
/// (i.e. the parent body zone exists and can hold it).
/datum/custom_outfit/proc/organ_fits_species(organ_path, mob/living/carbon/human/human)
	if(!CUSTOM_OUTFIT_IS_INTERNAL_ORGAN_PATH(organ_path) || !ishuman(human))
		return TRUE
	var/obj/item/organ/organ_template = organ_path
	var/parent_zone = check_zone(initial(organ_template.parent_organ_zone))
	if(!parent_zone)
		return TRUE
	return !!human.get_organ(parent_zone)

/datum/custom_outfit/proc/apply_outfit(mob/user)
	if(QDELETED(target_mob) || !ishuman(target_mob))
		tgui_alert(user, "Target is no longer valid.")
		return
	var/mob/living/carbon/human/human_target = target_mob
	if(!human_target.dna || !human_target.dna.species)
		tgui_alert(user, "Target has no valid DNA or species.")
		return

	var/datum/outfit/final_outfit = make_final_outfit(preserve_implants = body_dirty)
	var/list/new_backpack_contents = edited_outfit.backpack_contents.Copy()
	var/list/new_belt_contents = belt_contents.Copy()
	var/list/stashed_items = list()
	var/list/to_delete = list()
	prepare_equipment(human_target, final_outfit, stashed_items, to_delete)
	delete_replaced_equipment(human_target, to_delete)

	if(body_dirty)
		remove_existing_implants(human_target)
		remove_existing_cyberimplants(human_target)
		human_target.dna.species.create_organs(human_target)
		apply_internal_augmentations(human_target)
		apply_external_augmentations(human_target)

	var/list/fitting_cyber = list()
	for(var/organ_path in final_outfit.cybernetic_implants)
		if(is_arm_cyberimp_path(organ_path))
			continue
		if(organ_fits_species(organ_path, human_target))
			fitting_cyber += organ_path
	final_outfit.cybernetic_implants = fitting_cyber

	human_target.equipOutfit(final_outfit)
	restore_stashed_items(human_target, stashed_items)
	apply_id_card_data(human_target)
	if(has_mod_suit())
		apply_mod_suit(human_target)
	else
		cleanup_orphan_mod_parts(human_target)

	if(backpack_dirty && get_back_content_storage(human_target.back))
		sync_existing_backpack(human_target, new_backpack_contents)
	if(belt_dirty && isstorage(human_target.belt))
		sync_belt_contents(human_target, new_belt_contents)

	if(dental_dirty)
		sync_dental_reagents()
		apply_reagent_pill(human_target)

	body_dirty = FALSE
	backpack_dirty = FALSE
	belt_dirty = FALSE
	dental_dirty = FALSE

	human_target.regenerate_icons()
	log_and_message_admins("[key_name_admin(user)] changed equipment of [key_name_admin(human_target)] via Custom Outfit.")

/datum/custom_outfit/proc/prepare_equipment(mob/living/carbon/human/human_target, datum/outfit/final_outfit, list/stashed_items, list/to_delete)
	var/kept_existing_back = FALSE
	var/list/replaced_holders = list()

	for(var/outfit_slot, human_slot in slot_to_human_var)
		var/obj/item/current_item = human_target.vars[human_slot]
		if(!current_item)
			continue

		var/outfit_path = final_outfit.vars[outfit_slot]

		// MOD suit parts occupy normal clothing slots but belong to the suit in
		// the back slot, so they are never treated as replaced equipment.
		if(is_mod_part(current_item, human_target))
			continue

		if(outfit_path && current_item.type == outfit_path)
			final_outfit.vars[outfit_slot] = null
			if(outfit_slot == CUSTOM_OUTFIT_SLOT_BACK)
				kept_existing_back = TRUE
				final_outfit.box = null
				final_outfit.backpack_contents = list()
			continue

		to_delete += outfit_slot

		if(outfit_slot == CUSTOM_OUTFIT_SLOT_BACK)
			if(!outfit_path || !is_valid_back_item(outfit_path))
				final_outfit.backpack_contents = list()

		if(outfit_slot in slot_holders)
			replaced_holders += outfit_slot

	for(var/holder_slot in replaced_holders)
		var/list/dependents = slot_dependents[holder_slot]
		if(!dependents)
			continue
		var/holder_removed = !final_outfit.vars[holder_slot]
		for(var/dependent_slot in dependents)
			var/obj/item/dependent_item = human_target.vars[slot_to_human_var[dependent_slot]]
			if(QDELETED(dependent_item))
				continue
			var/dependent_path = edited_outfit.vars[dependent_slot]
			if(holder_removed || !dependent_path || dependent_item.type != dependent_path)
				if(!(dependent_slot in to_delete))
					to_delete += dependent_slot
				continue
			human_target.temporarily_remove_item_from_inventory(dependent_item, force = TRUE)
			dependent_item.move_to_null_space()
			stashed_items[dependent_slot] = dependent_item

	return kept_existing_back

/datum/custom_outfit/proc/delete_replaced_equipment(mob/living/carbon/human/human_target, list/to_delete)
	for(var/outfit_slot in to_delete)
		if(outfit_slot in slot_holders)
			continue
		delete_slot_item(human_target, outfit_slot)
	for(var/holder_slot in slot_holders)
		if(holder_slot in to_delete)
			delete_slot_item(human_target, holder_slot)

/// Returns TRUE if the type is one of the parts a MOD suit is built from.
/// Arguments:
/// * item - the item to check.
/datum/custom_outfit/proc/is_mod_part_type(obj/item/item)
	if(!item)
		return FALSE
	return is_mod_part_type_path(item.type)

/// Returns TRUE if the type path is one of the parts a MOD suit is built from.
/// Arguments:
/// * path - the type path to check.
/datum/custom_outfit/proc/is_mod_part_type_path(path)
	if(!path)
		return FALSE
	return ispath(path, /obj/item/clothing/head/mod) || ispath(path, /obj/item/clothing/gloves/mod) \
		|| ispath(path, /obj/item/clothing/shoes/mod) || ispath(path, /obj/item/clothing/suit/mod)

/// Returns TRUE if the item is one of the parts of the MOD suit the given
/// human is wearing. Parts carry no control ref of their own, so the suit's
/// own get_part_datums() is the source of truth.
/// Arguments:
/// * item - the item to check.
/// * human_target - the wearer whose suit is checked.
/datum/custom_outfit/proc/is_mod_part(obj/item/item, mob/living/carbon/human/human_target = null)
	if(!is_mod_part_type(item))
		return FALSE
	var/obj/item/mod/control/mod_control
	if(ishuman(human_target))
		mod_control = human_target.back
	if(!CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(mod_control?.type))
		return FALSE
	for(var/datum/mod_part/part_datum as anything in mod_control.get_part_datums())
		if(part_datum.part_item == item)
			return TRUE
	return FALSE

/datum/custom_outfit/proc/delete_slot_item(mob/living/carbon/human/human_target, outfit_slot)
	var/obj/item/current_item = human_target.vars[slot_to_human_var[outfit_slot]]
	if(QDELETED(current_item))
		return
	// Parts of a MOD suit are managed by the suit itself. Deleting one would
	// trigger on_part_destruction() and take the whole suit apart with it.
	if(is_mod_part(current_item, human_target))
		return
	if(outfit_slot == CUSTOM_OUTFIT_SLOT_BACK && isstorage(current_item))
		QDEL_LIST(current_item.contents)
	qdel(current_item)

/// Removes MOD suit parts left on the wearer when their suit is gone.
/// Parts are matched by type, since the engine never fills in the part's
/// control ref, and the owning suit is found through its part datums.
/// Arguments:
/// * human_target - the wearer to check.
/datum/custom_outfit/proc/cleanup_orphan_mod_parts(mob/living/carbon/human/human_target)
	if(CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(human_target.back?.type))
		return
	for(var/obj/item/part as anything in human_target.contents)
		if(!is_mod_part_type(part))
			continue
		qdel(part)

/datum/custom_outfit/proc/restore_stashed_items(mob/living/carbon/human/human_target, list/stashed_items)
	for(var/outfit_slot, human_slot in slot_to_human_var)
		var/obj/item/stashed_item = stashed_items[outfit_slot]
		if(QDELETED(stashed_item))
			continue
		if(human_target.vars[human_slot])
			continue
		human_target.equip_to_slot(stashed_item, slot_to_item_flag[outfit_slot], TRUE)
		if(human_target.vars[human_slot] != stashed_item)
			stashed_item.forceMove(human_target.loc)

/datum/custom_outfit/proc/sync_existing_backpack(mob/living/carbon/human/human_target, list/new_backpack_contents)
	var/obj/item/back_storage = get_back_content_storage(human_target.back)
	if(!back_storage)
		return
	QDEL_LIST(back_storage.contents)
	for(var/item_path, count in new_backpack_contents)
		if(!CUSTOM_OUTFIT_IS_VALID_ITEM_ENTRY(item_path, count))
			continue
		for(var/iteration in 1 to count)
			var/obj/item/spawned_item = new item_path(back_storage)
			if(isstorage(spawned_item))
				apply_nested_contents(spawned_item, CUSTOM_OUTFIT_CONTAINER_BACKPACK, "[item_path]")

/datum/custom_outfit/proc/sync_belt_contents(mob/living/carbon/human/human_target, list/new_belt_contents)
	if(!isstorage(human_target.belt))
		return
	QDEL_LIST(human_target.belt.contents)
	for(var/item_path, count in new_belt_contents)
		if(!CUSTOM_OUTFIT_IS_VALID_ITEM_ENTRY(item_path, count))
			continue
		for(var/iteration in 1 to count)
			var/obj/item/spawned_item = new item_path(human_target.belt)
			if(isstorage(spawned_item))
				apply_nested_contents(spawned_item, CUSTOM_OUTFIT_CONTAINER_BELT, "[item_path]")

/// Fills an in-world storage item with the edited contents configured for it,
/// replacing any preset (populate_contents) items. Does nothing if the box has
/// no explicitly configured contents, so untouched boxes keep their presets.
/// Arguments:
/// * parent_storage - the storage item instance just spawned.
/// * container_key - "backpack" or "belt".
/// * parent_path - the storage item's type path in string form.
/datum/custom_outfit/proc/apply_nested_contents(obj/item/storage/parent_storage, container_key, parent_path)
	var/list/container_nested = nested_storage_contents[container_key]
	var/list/children = container_nested ? container_nested[parent_path] : null
	if(!children)
		return
	QDEL_LIST(parent_storage.contents)
	for(var/item_path, count in children)
		if(!CUSTOM_OUTFIT_IS_VALID_ITEM_ENTRY(item_path, count))
			continue
		for(var/iteration in 1 to count)
			new item_path(parent_storage)

/datum/custom_outfit/proc/remove_existing_implants(mob/living/carbon/human/human_target)
	for(var/obj/item/implant/implant in human_target.contents.Copy())
		implant.removed(human_target)
		qdel(implant)

/datum/custom_outfit/proc/remove_existing_cyberimplants(mob/living/carbon/human/human_target)
	for(var/obj/item/organ/internal/cyberimp/cyberimp_organ in human_target.internal_organs.Copy())
		var/parent_zone = check_zone(cyberimp_organ.parent_organ_zone)
		if(parent_zone && !human_target.get_organ(parent_zone))
			human_target.internal_organs -= cyberimp_organ
			if(human_target.internal_organs_slot[cyberimp_organ.slot] == cyberimp_organ)
				human_target.internal_organs_slot[cyberimp_organ.slot] = null
			qdel(cyberimp_organ)
			continue
		cyberimp_organ.remove(human_target, ORGAN_MANIPULATION_NOEFFECT)
		qdel(cyberimp_organ)

/datum/custom_outfit/proc/apply_external_augmentations(mob/living/carbon/human/human_target)
	for(var/body_zone, limb_data in external_augmentations)
		var/status = limb_data["status"]
		var/company = limb_data["company"]
		var/obj/item/organ/external/limb = human_target.get_organ(body_zone)

		switch(status)
			if(CUSTOM_OUTFIT_LIMB_STATUS_AMPUTATED)
				if(limb)
					qdel(limb.remove(human_target))

			if(CUSTOM_OUTFIT_LIMB_STATUS_PROSTHETIC)
				if(limb && (!limb.is_robotic() || limb.model != company))
					limb.robotize(company = company, convert_all = FALSE)

			if(CUSTOM_OUTFIT_LIMB_STATUS_AUGMENTED)
				if(limb)
					limb.robotize(make_tough = TRUE, company = company, convert_all = FALSE)

/datum/custom_outfit/proc/apply_internal_augmentations(mob/living/carbon/human/human_target)
	var/list/paths_to_apply = list()
	var/list/seen_arm_slots = list()
	var/chosen_side
	for(var/organ_path in internal_augmentations)
		paths_to_apply += organ_path
	for(var/cyberimp_path in edited_outfit.cybernetic_implants)
		if(is_arm_cyberimp_path(cyberimp_path))
			paths_to_apply += cyberimp_path
	for(var/organ_path in paths_to_apply)
		if(!CUSTOM_OUTFIT_IS_INTERNAL_ORGAN_PATH(organ_path))
			continue
		var/obj/item/organ/organ_template = organ_path
		if(is_arm_cyberimp_path(organ_path))
			chosen_side = get_arm_implant_side(organ_path)
			if(chosen_side in seen_arm_slots)
				continue
			seen_arm_slots += chosen_side
		var/parent_zone = check_zone(initial(organ_template.parent_organ_zone))
		if(parent_zone && !human_target.get_organ(parent_zone))
			continue
		var/obj/item/organ/internal/new_organ = new organ_path
		if(is_arm_cyberimp_path(organ_path))
			new_organ.parent_organ_zone = chosen_side
			new_organ.slot = chosen_side + "_device"
		if(!new_organ.can_insert(null, human_target))
			qdel(new_organ)
			continue
		if(human_target.get_organ_slot(new_organ.slot))
			qdel(new_organ)
			continue
		new_organ.insert(human_target, ORGAN_MANIPULATION_NOEFFECT)

/datum/custom_outfit/proc/apply_reagent_pill(mob/living/carbon/human/human_target)
	for(var/obj/item/reagent_containers/food/pill/dental_implant/old_pill in human_target.contents)
		qdel(old_pill)
	if(!length(reagent_volumes))
		return
	var/list/validated_reagents = list()
	var/total_volume = 0
	for(var/reagent_path, amount in reagent_volumes)
		if(!CUSTOM_OUTFIT_IS_VALID_REAGENT_VOLUME(reagent_path, amount))
			continue
		validated_reagents[reagent_path] = amount
		total_volume += amount
	if(!total_volume)
		return
	var/obj/item/reagent_containers/food/pill/dental_implant/pill = new /obj/item/reagent_containers/food/pill/dental_implant(human_target)
	if(total_volume > pill.reagents.maximum_volume)
		pill.reagents.maximum_volume = total_volume
	for(var/reagent_path, amount in validated_reagents)
		pill.reagents.add_reagent(reagent_path, amount)
	var/datum/action/item_action/hands_free/activate_pill/pill_action = new(pill, pill.icon, pill.icon_state)
	pill_action.name = "Раскусить [pill.declent_ru(ACCUSATIVE)]"
	pill_action.Grant(human_target)

/datum/custom_outfit/proc/ensure_preview_view(mob/viewer, datum/tgui_window/tgui_window)
	if(QDELETED(preview_view))
		preview_view = new /atom/movable/screen/map_view/character_preview
		preview_view.generate_view("custom_outfit_preview_[UID()]")
	if(viewer && !QDELETED(viewer))
		preview_view.display_to(viewer, tgui_window)
	return preview_view.assigned_map

/datum/custom_outfit/proc/prompt_item_amount(mob/user, message, current_count = 0)
	var/prompt = message
	if(current_count > 0)
		prompt = "[message] (сейчас: [current_count])"
	var/amount = tgui_input_number(user, prompt, "Количество", default = 1, max_value = CUSTOM_OUTFIT_MAX_ITEM_COUNT, min_value = 1)
	if(QDELETED(src) || QDELETED(user) || isnull(amount))
		return
	amount = round(amount)
	if(amount < 1)
		amount = 1
	if(amount > CUSTOM_OUTFIT_MAX_ITEM_COUNT)
		amount = CUSTOM_OUTFIT_MAX_ITEM_COUNT
	return amount

/datum/custom_outfit/proc/choose_backpack_item(mob/user)
	if(QDELETED(target_mob) || !ishuman(target_mob))
		tgui_alert(user, "Target is no longer valid.")
		return FALSE
	var/mob/living/carbon/human/human_target = target_mob
	if(!human_target.back || !is_valid_back_item(human_target.back.type))
		tgui_alert(user, "Target does not have a storage back item.")
		return FALSE
	var/obj/item/chosen_path = pick_closest_path(FALSE)
	if(QDELETED(src) || QDELETED(user) || QDELETED(target_mob) || !ishuman(target_mob))
		return FALSE
	if(!CUSTOM_OUTFIT_IS_ITEM_PATH(chosen_path))
		return FALSE
	var/current_count = edited_outfit.backpack_contents[chosen_path] || 0
	var/amount = prompt_item_amount(user, "Сколько предметов добавить в рюкзак?", current_count)
	if(isnull(amount))
		return FALSE
	edited_outfit.backpack_contents[chosen_path] = current_count + amount
	if(CUSTOM_OUTFIT_IS_STORAGE_PATH(chosen_path))
		ensure_nested_presets(CUSTOM_OUTFIT_CONTAINER_BACKPACK, chosen_path)
	return TRUE

/datum/custom_outfit/proc/choose_belt_item(mob/user)
	if(QDELETED(target_mob) || !ishuman(target_mob))
		tgui_alert(user, "Target is no longer valid.")
		return FALSE
	var/mob/living/carbon/human/human_target = target_mob
	if(!isstorage(human_target.belt))
		tgui_alert(user, "Target does not have a storage belt item.")
		return FALSE
	var/obj/item/chosen_path = pick_closest_path(FALSE)
	if(QDELETED(src) || QDELETED(user) || QDELETED(target_mob) || !ishuman(target_mob))
		return FALSE
	if(!CUSTOM_OUTFIT_IS_ITEM_PATH(chosen_path))
		return FALSE
	var/current_count = belt_contents[chosen_path] || 0
	var/amount = prompt_item_amount(user, "Сколько предметов добавить на пояс?", current_count)
	if(isnull(amount))
		return FALSE
	belt_contents[chosen_path] = current_count + amount
	if(CUSTOM_OUTFIT_IS_STORAGE_PATH(chosen_path))
		ensure_nested_presets(CUSTOM_OUTFIT_CONTAINER_BELT, chosen_path)
	return TRUE

/// Removes the given amount of items of a path from a path = count list.
/// Returns FALSE when the item is not stored or the amount is not positive.
/// Arguments:
/// * storage_list - list(path = count) to remove from.
/// * item_path - type path of the item to remove.
/// * amount - how many to remove.
/datum/custom_outfit/proc/decrement_list_entry(list/storage_list, item_path, amount = 1)
	if(!item_path || !(item_path in storage_list))
		return FALSE
	if(!isnum(amount) || amount < 1)
		return FALSE
	var/count = storage_list[item_path]
	if(!isnum(count))
		storage_list -= item_path
		return TRUE
	count -= amount
	if(count <= 0)
		storage_list -= item_path
	else
		storage_list[item_path] = count
	return TRUE

/datum/custom_outfit/proc/remove_backpack_item(mob/user, item_path)
	var/current_count = edited_outfit.backpack_contents[item_path]
	if(!isnum(current_count))
		return FALSE
	var/amount = prompt_item_amount(user, "Сколько предметов убрать из рюкзака?", current_count)
	if(isnull(amount))
		return FALSE
	var/removed = decrement_list_entry(edited_outfit.backpack_contents, item_path, amount)
	if(removed && CUSTOM_OUTFIT_IS_STORAGE_PATH(item_path))
		forget_nested_contents(CUSTOM_OUTFIT_CONTAINER_BACKPACK, "[item_path]")
	return removed

/datum/custom_outfit/proc/remove_belt_item(mob/user, item_path)
	var/current_count = belt_contents[item_path]
	if(!isnum(current_count))
		return FALSE
	var/amount = prompt_item_amount(user, "Сколько предметов убрать с пояса?", current_count)
	if(isnull(amount))
		return FALSE
	var/removed = decrement_list_entry(belt_contents, item_path, amount)
	if(removed && CUSTOM_OUTFIT_IS_STORAGE_PATH(item_path))
		forget_nested_contents(CUSTOM_OUTFIT_CONTAINER_BELT, "[item_path]")
	return removed

/// Removes the nested contents entry for a storage item that was just removed
/// from a container.
/// Arguments:
/// * container_key - "backpack" or "belt".
/// * parent_path - the removed storage item's type path in string form.
/datum/custom_outfit/proc/forget_nested_contents(container_key, parent_path)
	var/list/container_nested = nested_storage_contents[container_key]
	if(container_nested)
		container_nested -= parent_path

// Adds a new item to the contents of a nested storage (a box inside the
// backpack or belt), prompted by the admin.
// Arguments:
// * container_key - "backpack" or "belt".
// * parent_path - the parent storage item's type path in string form.
/datum/custom_outfit/proc/choose_storage_item(mob/user, container_key, parent_path)
	if(QDELETED(target_mob) || !ishuman(target_mob))
		tgui_alert(user, "Target is no longer valid.")
		return FALSE
	var/obj/item/chosen_path = pick_closest_path(FALSE)
	if(QDELETED(src) || QDELETED(user) || QDELETED(target_mob) || !ishuman(target_mob))
		return FALSE
	if(!CUSTOM_OUTFIT_IS_ITEM_PATH(chosen_path))
		return FALSE
	var/list/container_nested = nested_storage_contents[container_key]
	var/list/children = container_nested[parent_path] || list()
	var/current_count = children[chosen_path] || 0
	var/amount = prompt_item_amount(user, "Сколько предметов добавить в контейнер?", current_count)
	if(isnull(amount))
		return FALSE
	children[chosen_path] = current_count + amount
	container_nested[parent_path] = children
	return TRUE

/// Removes one item from the contents of a nested storage.
/// Arguments:
/// * container_key - "backpack" or "belt".
/// * parent_path - the parent storage item's type path in string form.
/// * item_path - the item type path to remove.
/datum/custom_outfit/proc/remove_nested_storage_item(mob/user, container_key, parent_path, item_path)
	var/list/container_nested = nested_storage_contents[container_key]
	var/list/children = container_nested ? container_nested[parent_path] : null
	if(!children)
		return FALSE
	var/current_count = children[item_path]
	if(!isnum(current_count))
		return FALSE
	var/amount = prompt_item_amount(user, "Сколько предметов убрать из контейнера?", current_count)
	if(isnull(amount))
		return FALSE
	var/removed = decrement_list_entry(children, item_path, amount)
	if(!removed)
		return FALSE
	if(!length(children))
		container_nested -= parent_path
	return TRUE

/datum/custom_outfit/proc/choose_implant(mob/user)
	var/list/implant_types = list(
		"Кибер-имплант" = /obj/item/organ/internal/cyberimp,
		"Био-имплант" = /obj/item/implant,
	)
	var/type_choice = tgui_input_list(user, "Выберите тип импланта", "Имплант", implant_types)
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(!type_choice)
		return FALSE
	return add_implant_of_type(user, implant_types[type_choice])

/datum/custom_outfit/proc/build_named_type_list(list/type_paths)
	. = list()
	for(var/type_path in type_paths)
		var/atom/typed_ref = type_path
		var/type_name = initial(typed_ref.name)
		if(!type_name)
			continue
		.["[type_name] ([type_path])"] = type_path

/datum/custom_outfit/proc/add_implant_of_type(mob/user, base_path)
	var/list/all_options = build_named_type_list(valid_subtypesof(base_path))
	var/list/options = list()
	for(var/label in all_options)
		var/implant_type = all_options[label]
		if(base_path == /obj/item/organ/internal/cyberimp && !organ_fits_species(implant_type, target_mob))
			continue
		if(base_path == /obj/item/organ/internal/cyberimp && is_arm_cyberimp_path(implant_type) && copytext("[implant_type]", -2) == "/l")
			continue
		options[label] = implant_type
	if(!length(options))
		to_chat(user, span_warning("No implants found."), confidential = TRUE)
		return FALSE
	var/choice = tgui_input_list(user, "Выберит имплант", "Custom Outfit", options)
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(isnull(choice))
		return FALSE
	var/implant_path = options[choice]
	if(!ispath(implant_path, base_path))
		return FALSE
	if(base_path == /obj/item/organ/internal/cyberimp && is_arm_cyberimp_path(implant_path))
		return add_arm_cyberimp(user, implant_path)
	var/list/destination = (base_path == /obj/item/organ/internal/cyberimp) ? edited_outfit.cybernetic_implants : edited_outfit.implants
	if(implant_path in destination)
		return FALSE
	destination += implant_path
	return TRUE

/datum/custom_outfit/proc/is_arm_cyberimp_path(implant_path)
	return ispath(implant_path, /obj/item/organ/internal/cyberimp/arm)

/datum/custom_outfit/proc/add_arm_cyberimp(mob/user, implant_path)
	var/side_options = list(
		"Правая рука" = BODY_ZONE_R_ARM,
		"Левая рука" = BODY_ZONE_L_ARM,
	)
	var/side_choice = tgui_input_list(user, "В какую руку установить имплант?", "Имплант", side_options)
	if(QDELETED(src) || QDELETED(user) || !side_choice)
		return FALSE
	var/side = side_options[side_choice]
	if(!(side in list(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM)))
		return FALSE
	var/occupied_path
	for(var/existing_path in edited_outfit.cybernetic_implants)
		if(!is_arm_cyberimp_path(existing_path))
			continue
		if(get_arm_implant_side(existing_path) == side)
			occupied_path = existing_path
			break
	if(occupied_path)
		var/replace_options = list(
			"Отменить добавление" = FALSE,
			"Заменить старый имплант" = TRUE,
		)
		var/replace_choice = tgui_input_list(user, "В выбранной руке уже установлен имплант", "Конфликт имплантов", replace_options)
		if(QDELETED(src) || QDELETED(user) || !replace_choice)
			return FALSE
		if(!replace_options[replace_choice])
			return FALSE
		remove_arm_cyberimp(occupied_path)
	if(implant_path in edited_outfit.cybernetic_implants)
		return FALSE
	edited_outfit.cybernetic_implants += implant_path
	arm_implant_sides[implant_path] = side
	return TRUE

/datum/custom_outfit/proc/get_arm_implant_side(implant_path)
	var/side = arm_implant_sides[implant_path]
	if(side in list(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM))
		return side
	var/obj/item/organ/internal/organ_ref = implant_path
	return organ_ref.parent_organ_zone

/// Drops an arm implant and its stored side from the outfit.
/// Arguments:
/// * implant_path - type path of the arm implant.
/datum/custom_outfit/proc/remove_arm_cyberimp(implant_path)
	edited_outfit.cybernetic_implants -= implant_path
	arm_implant_sides -= implant_path

/datum/custom_outfit/proc/choose_augmentation(mob/user)
	var/list/type_options = list(
		"Внешняя часть",
		"Внутренний орган",
	)
	var/type_choice = tgui_input_list(user, "Выберите тип аугментации", "Аугментация", type_options)
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(!type_choice)
		return FALSE
	if(type_choice == "Внешняя часть")
		return choose_external_augmentation(user)
	return choose_internal_augmentation(user)

/datum/custom_outfit/proc/choose_external_augmentation(mob/user)
	var/list/zone_options = list()
	for(var/body_zone in external_body_zones)
		zone_options[parse_zone(body_zone)] = body_zone
	if(!length(zone_options))
		return FALSE
	var/zone_choice = tgui_input_list(user, "Выберите часть тела", "Аугментация", zone_options)
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(!zone_choice)
		return FALSE
	var/body_zone = zone_options[zone_choice]
	if(!body_zone)
		return FALSE

	var/list/status_options = limb_status_options.Copy()
	if(body_zone in no_amputate_zones)
		status_options -= "Ампутировано"
	var/status_choice = tgui_input_list(user, "Выберите состояние части тела", "Аугментация", status_options)
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(!status_choice)
		return FALSE
	var/status = status_options[status_choice]

	var/company = null
	if(status != CUSTOM_OUTFIT_LIMB_STATUS_AMPUTATED)
		var/list/companies = list()
		for(var/company_name in GLOB.all_robolimbs)
			var/datum/robolimb/robolimb = GLOB.all_robolimbs[company_name]
			if(!robolimb.has_subtypes)
				continue
			if(!(body_zone in robolimb.parts))
				continue
			companies[company_name] = robolimb
		if(!length(companies))
			tgui_alert(user, "Для этой части тела недоступно никаких вариантов для аугментации.")
			return FALSE
		var/company_choice = tgui_input_list(user, "Выберите фирму-изготовителя", "Аугментация", companies)
		if(QDELETED(src) || QDELETED(user))
			return FALSE
		if(!company_choice)
			return FALSE
		var/datum/robolimb/selected_limb = companies[company_choice]
		if(!selected_limb)
			return FALSE
		company = selected_limb.company

	external_augmentations[body_zone] = list(
		"status" = status,
		"company" = company,
	)

	if(status == CUSTOM_OUTFIT_LIMB_STATUS_AMPUTATED)
		var/dependent_zone = limb_amputation_dependents[body_zone]
		if(dependent_zone)
			external_augmentations[dependent_zone] = list(
				"status" = CUSTOM_OUTFIT_LIMB_STATUS_AMPUTATED,
				"company" = null,
			)
	return TRUE

/datum/custom_outfit/proc/choose_internal_augmentation(mob/user)
	if(!length(internal_organ_options))
		return FALSE
	var/organ_choice = tgui_input_list(user, "Выберите орган", "Аугментация", internal_organ_options)
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(!organ_choice)
		return FALSE
	var/cyber_base_path = internal_organ_options[organ_choice]
	if(!CUSTOM_OUTFIT_IS_INTERNAL_ORGAN_PATH(cyber_base_path))
		return FALSE
	var/list/organ_paths = list()
	for(var/organ_path in typesof(cyber_base_path))
		var/obj/item/organ/internal/organ_ref = organ_path
		var/organ_name = initial(organ_ref.name)
		if(!organ_name || (copytext("[organ_path]", -2) == "/l"))
			continue
		if(!organ_fits_species(organ_path, target_mob))
			continue
		organ_paths["[organ_name] ([organ_path])"] = organ_path
	if(!length(organ_paths))
		tgui_alert(user, "Для этого органа не обнаружено кибернетических вариантов.")
		return FALSE
	var/variant_choice = tgui_input_list(user, "Выберите вариант", "Аугментация", organ_paths)
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(!variant_choice)
		return FALSE
	var/organ_path = organ_paths[variant_choice]
	if(!organ_path)
		return FALSE
	if(ispath(organ_path, /obj/item/organ/internal/cyberimp/arm))
		var/side_options = list(
			"Правая рука" = BODY_ZONE_R_ARM,
			"Левая рука" = BODY_ZONE_L_ARM,
		)
		var/side_choice = tgui_input_list(user, "В какую руку установить имплант?", "Имплант", side_options)
		if(QDELETED(src) || QDELETED(user) || !side_choice)
			return FALSE
		var/side = side_options[side_choice]
		var/occupied_path
		for(var/existing_path in internal_augmentations)
			if(arm_implant_sides[existing_path] == side && ispath(existing_path, /obj/item/organ/internal/cyberimp/arm))
				occupied_path = existing_path
				break
		if(occupied_path)
			var/replace_options = list(
				"Отменить добавление" = FALSE,
				"Заменить старый имплант" = TRUE,
			)
			var/replace_choice = tgui_input_list(user, "В выбранной руке уже установлен имплант", "Конфликт имплантов", replace_options)
			if(QDELETED(src) || QDELETED(user) || !replace_choice)
				return FALSE
			if(!replace_options[replace_choice])
				return FALSE
			internal_augmentations -= occupied_path
			arm_implant_sides -= occupied_path
		arm_implant_sides[organ_path] = side
	internal_augmentations[organ_path] = TRUE
	return TRUE

/datum/custom_outfit/proc/remove_augmentation(zone_text)
	if(!zone_text)
		return FALSE
	var/organ_path = text2path(zone_text)
	if(organ_path && (organ_path in internal_augmentations))
		internal_augmentations -= organ_path
		return TRUE
	if(zone_text in external_augmentations)
		external_augmentations -= zone_text
		return TRUE
	return FALSE

/datum/custom_outfit/proc/get_reagent_options()
	if(length(reagent_option_cache))
		return reagent_option_cache
	var/list/options = list()
	for(var/datum/reagent/reagent_path as anything in valid_subtypesof(/datum/reagent))
		var/datum/reagent/reagent_ref = reagent_path
		var/reagent_name = initial(reagent_ref.name)
		if(!reagent_name)
			continue
		options["[reagent_name] ([reagent_path])"] = reagent_path
	reagent_option_cache = options
	return reagent_option_cache

/datum/custom_outfit/proc/choose_item(mob/user, slot)
	if(!(slot in slot_to_human_var))
		return FALSE
	if(slot in slot_any_item)
		return choose_any_item(user, slot)
	var/base_type = slot_base_type[slot]
	if(!base_type)
		return choose_any_item(user, slot)
	var/datum/custom_outfit_item_picker/picker = new(src, slot)
	picker.ui_interact(user)
	return TRUE

/datum/custom_outfit/proc/choose_any_item(mob/user, slot)
	var/obj/item/chosen_path = pick_closest_path(FALSE)
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	return set_item(user, slot, chosen_path)

/datum/custom_outfit/proc/set_item(mob/user, slot, obj/item/choice)
	if(!(slot in slot_to_human_var))
		return FALSE
	if(!CUSTOM_OUTFIT_IS_ITEM_PATH(choice))
		if(choice)
			tgui_alert(user, "Invalid item", "Custom Outfit", list("OK"))
		return FALSE
	var/base_type = slot_base_type[slot]
	if(base_type && !(slot in slot_any_item) && !ispath(choice, base_type) && !(slot == CUSTOM_OUTFIT_SLOT_BACK && is_valid_back_item(choice)))
		var/confirm_choice = tgui_alert(user, "Этот предмет может не поместиться в выбранный слот.", "Custom Outfit", list(CUSTOM_OUTFIT_CHOICE_USE_ANYWAY, CUSTOM_OUTFIT_CHOICE_CANCEL))
		if(QDELETED(src) || QDELETED(user))
			return FALSE
		if(confirm_choice != CUSTOM_OUTFIT_CHOICE_USE_ANYWAY)
			return FALSE
	if(CUSTOM_OUTFIT_IS_HARDSUIT_HELMET_PATH(choice))
		// Hardsuit helmets can only exist attached to their suit; spawning one
		// standalone throws a runtime.
		tgui_alert(user, "Этот шлем является частью скафандра. Вместо этого выберите сам скафандр.", "Custom Outfit", list("OK"))
		return FALSE
	if(!item_fits_species(choice, slot_to_item_flag[slot], target_mob))
		var/restriction_hint = ""
		if(ishuman(target_mob) && target_mob.dna?.species)
			var/obj/item/clothing/cloth_template = choice
			var/list/restricted = initial(cloth_template.species_restricted)
			if(restricted)
				restriction_hint = " Цель: [target_mob.dna.species.name], эта вещь доступна: [english_list(restricted)]."
		tgui_alert(user, "Эта вещь не подходит выбранной расе персонажа. [restriction_hint]", "Custom Outfit", list("OK"))
		return FALSE
	if(initial(choice.icon_state) == null)
		var/confirm_choice = tgui_alert(user, "Предупреждение: значение icon_state этого элемента равно null, что указывает на высокую вероятность того, что он не является пригодным для использования.", "Custom Outfit", list(CUSTOM_OUTFIT_CHOICE_USE_ANYWAY, CUSTOM_OUTFIT_CHOICE_CANCEL))
		if(QDELETED(src) || QDELETED(user))
			return FALSE
		if(confirm_choice != CUSTOM_OUTFIT_CHOICE_USE_ANYWAY)
			return FALSE
	var/previous_back_path = edited_outfit.vars[CUSTOM_OUTFIT_SLOT_BACK]
	var/previous_belt_path = edited_outfit.vars[CUSTOM_OUTFIT_SLOT_BELT]
	edited_outfit.vars[slot] = choice
	if(slot == CUSTOM_OUTFIT_SLOT_ID)
		initialize_id_card_data(choice)
	if(slot == CUSTOM_OUTFIT_SLOT_BACK)
		backpack_dirty = TRUE
		if(CUSTOM_OUTFIT_IS_STORAGE_PATH(choice))
			if(previous_back_path != choice)
				merge_backpack_presets(choice)
		else if(CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(choice))
			if(previous_back_path != choice)
				merge_mod_backpack_presets(choice)
		else
			edited_outfit.backpack_contents.Cut()
		if(previous_back_path != choice)
			reset_mod_configuration()
	if(slot == CUSTOM_OUTFIT_SLOT_BELT)
		belt_dirty = TRUE
		if(CUSTOM_OUTFIT_IS_STORAGE_PATH(choice))
			if(previous_belt_path != choice)
				merge_belt_presets(choice)
		else
			belt_contents.Cut()
	return TRUE

/datum/custom_outfit/proc/clear_slot(slot)
	if(!(slot in slot_to_human_var))
		return FALSE
	edited_outfit.vars[slot] = null
	if(slot == CUSTOM_OUTFIT_SLOT_ID)
		id_card_data = null
	if(slot == CUSTOM_OUTFIT_SLOT_BACK)
		backpack_dirty = TRUE
		edited_outfit.backpack_contents.Cut()
		reset_mod_configuration()
	return TRUE

/datum/custom_outfit/proc/copy_appearance(mob/living/carbon/human/source, mob/living/carbon/human/dummy)
	if(source.dna.species.type != dummy.dna.species.type)
		dummy.set_species(source.dna.species.type, save_appearance = TRUE)

	dummy.real_name = source.real_name
	dummy.gender = source.gender

	if(source.dna && dummy.dna)
		if(islist(source.dna.UI))
			dummy.dna.UI = source.dna.UI.Copy()
		if(islist(source.dna.SE))
			dummy.dna.SE = source.dna.SE.Copy()
		dummy.dna.uni_identity = source.dna.uni_identity
		dummy.dna.struc_enzymes = source.dna.struc_enzymes
		dummy.dna.blood_type = source.dna.blood_type

	if("s_tone" in source.vars)
		dummy.vars["s_tone"] = source.vars["s_tone"]

	var/list/source_styles = source.vars["m_styles"]
	if(islist(source_styles))
		dummy.vars["m_styles"] = source_styles.Copy()

	var/list/source_colours = source.vars["m_colours"]
	if(islist(source_colours))
		dummy.vars["m_colours"] = source_colours.Copy()

	var/obj/item/organ/external/head/source_head = source.get_organ(BODY_ZONE_HEAD)
	var/obj/item/organ/external/head/dummy_head = dummy.get_organ(BODY_ZONE_HEAD)
	if(source_head && dummy_head)
		for(var/head_var in head_appearance_vars)
			if(head_var in source_head.vars)
				dummy_head.vars[head_var] = source_head.vars[head_var]

	var/obj/item/organ/internal/eyes/source_eyes = source.get_int_organ(/obj/item/organ/internal/eyes)
	var/obj/item/organ/internal/eyes/dummy_eyes = dummy.get_int_organ(/obj/item/organ/internal/eyes)
	if(source_eyes && dummy_eyes && ("eye_colour" in source_eyes.vars))
		dummy_eyes.vars["eye_colour"] = source_eyes.vars["eye_colour"]

	if(dummy.dna && dummy_eyes)
		dummy.dna.write_eyes_attributes(dummy_eyes)

	dummy.update_body()
	dummy.update_hair()
	dummy.update_eyes()
	dummy.regenerate_icons()

/datum/custom_outfit/proc/build_appearance_key(mob/living/carbon/human/human_target)
	var/obj/item/organ/external/head/head_organ = human_target.get_organ(BODY_ZONE_HEAD)
	var/obj/item/organ/internal/eyes/eyes_organ = human_target.get_int_organ(/obj/item/organ/internal/eyes)
	var/list/key_parts = list(
		human_target.type,
		human_target.dna?.species?.name,
		human_target.gender,
		human_target.vars["s_tone"],
		eyes_organ ? eyes_organ.vars["eye_colour"] : null,
		json_encode(human_target.dna?.UI),
		json_encode(human_target.vars["m_styles"]),
		json_encode(human_target.vars["m_colours"]),
	)
	for(var/head_var in head_appearance_vars)
		key_parts += head_organ ? head_organ.vars[head_var] : null
	return key_parts.Join("|")

/datum/custom_outfit/proc/open_dental_editor(mob/user)
	if(QDELETED(dental_holder))
		dental_holder = new /obj/item/reagent_containers/food/pill/dental_implant
		dental_holder.create_reagents(CUSTOM_OUTFIT_MAX_REAGENT_AMOUNT)
		for(var/reagent_path, volume in reagent_volumes)
			dental_holder.reagents.add_reagent(reagent_path, volume)
	if(QDELETED(dental_editor))
		dental_editor = new /datum/reagents_editor/custom_outfit_dental(dental_holder, src)
	dental_editor.ui_interact(user)

/datum/custom_outfit/proc/open_id_card_editor(mob/user)
	if(QDELETED(id_card_editor))
		id_card_editor = new /datum/custom_outfit_id_editor(src)
	id_card_editor.ui_interact(user)

/datum/custom_outfit/proc/on_dental_editor_closed()
	sync_dental_reagents()
	dental_dirty = TRUE
	SStgui.update_uis(src)

/datum/custom_outfit/proc/sync_dental_reagents()
	reagent_volumes = list()
	if(QDELETED(dental_holder) || !dental_holder.reagents)
		return
	for(var/datum/reagent/reagent_instance in dental_holder.reagents.reagent_list)
		if(reagent_instance.volume > 0)
			reagent_volumes[reagent_instance.type] = reagent_instance.volume

/obj/item/reagent_containers/food/pill/dental_implant
	name = "зубной имплант"

/datum/reagents_editor/custom_outfit_dental
	var/datum/custom_outfit/linked_outfit

/datum/reagents_editor/custom_outfit_dental/New(atom/target, datum/custom_outfit/owner)
	. = ..(target)
	linked_outfit = owner

/datum/reagents_editor/custom_outfit_dental/Destroy()
	if(linked_outfit)
		linked_outfit.dental_editor = null
		linked_outfit = null
	return ..()

/datum/reagents_editor/custom_outfit_dental/ui_close(mob/user)
	. = ..()
	if(linked_outfit)
		linked_outfit.on_dental_editor_closed()

/datum/custom_outfit_id_editor
	var/datum/custom_outfit/linked_outfit

/datum/custom_outfit_id_editor/New(datum/custom_outfit/owner)
	linked_outfit = owner

/datum/custom_outfit_id_editor/Destroy()
	if(linked_outfit)
		linked_outfit.id_card_editor = null
		linked_outfit = null
	return ..()

/datum/custom_outfit_id_editor/ui_state(mob/user)
	return ADMIN_STATE(R_EVENT)

/datum/custom_outfit_id_editor/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "CustomOutfitID", "Редактор ID-карты")
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/custom_outfit_id_editor/ui_close(mob/user)
	qdel(src)

/datum/custom_outfit_id_editor/ui_static_data(mob/user)
	if(QDELETED(linked_outfit))
		return
	var/list/data = list()
	data["access_regions"] = get_accesslist_static_data(REGION_GENERAL, REGION_TAIPAN)
	data["joblist"] = linked_outfit.get_joblist_for_tgui()
	data["ranklist"] = linked_outfit.get_ranklist_for_tgui()
	return data

/datum/custom_outfit_id_editor/ui_data(mob/user)
	if(QDELETED(linked_outfit))
		return
	var/list/data = list()
	var/list/id_data = linked_outfit.id_card_data
	if(islist(id_data))
		data["id_card"] = linked_outfit.serialize_id_card_data()
	else
		data["id_card"] = null
	return data

/datum/custom_outfit_id_editor/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(QDELETED(linked_outfit))
		return FALSE
	. = TRUE
	var/mob/user = ui.user
	if(!user)
		return TRUE
	linked_outfit.ensure_id_card_data()
	var/list/id_data = linked_outfit.id_card_data

	switch(action)
		if("set_id_name")
			var/new_name = reject_bad_name(params["name"], allow_numbers = TRUE)
			if(new_name)
				id_data["name"] = new_name
			else
				. = FALSE

		if("set_id_assignment")
			var/new_assignment = params["assignment"]
			if(istext(new_assignment))
				id_data["assignment"] = new_assignment
			else
				. = FALSE

		if("set_id_rank")
			var/new_rank = params["rank"]
			if(istext(new_rank))
				id_data["rank"] = new_rank
			else
				. = FALSE

		if("set_id_sex")
			var/new_sex = params["sex"]
			if(new_sex in list("Мужской", "Женский"))
				id_data["sex"] = new_sex
			else
				. = FALSE

		if("set_id_age")
			var/new_age = text2num(params["age"])
			if(isnum(new_age) && new_age >= 17 && new_age <= 120)
				id_data["age"] = new_age
			else
				. = FALSE

		if("set_id_blood_type")
			var/new_blood_type = params["blood_type"]
			if(istext(new_blood_type))
				id_data["blood_type"] = new_blood_type
			else
				. = FALSE

		if("set_id_dna_hash")
			var/new_dna_hash = params["dna_hash"]
			if(istext(new_dna_hash))
				id_data["dna_hash"] = new_dna_hash
			else
				. = FALSE

		if("set_id_fingerprint_hash")
			var/new_fingerprint_hash = params["fingerprint_hash"]
			if(istext(new_fingerprint_hash))
				id_data["fingerprint_hash"] = new_fingerprint_hash
			else
				. = FALSE

		if("set_id_account")
			var/new_account = text2num(params["account"])
			if(isnum(new_account) && new_account >= 0)
				id_data["associated_account_number"] = new_account
			else
				. = FALSE

		if("set_id_mining_points")
			var/new_mining_points = text2num(params["mining_points"])
			if(isnum(new_mining_points) && new_mining_points >= 0)
				id_data["mining_points"] = new_mining_points
			else
				. = FALSE

		if("set_id_untrackable")
			id_data["untrackable"] = text2num(params["untrackable"]) ? TRUE : FALSE

		if("toggle_id_access")
			var/access = text2num(params["access"])
			if(!isnum(access))
				. = FALSE
			else if(access in id_data["access"])
				id_data["access"] -= access
			else
				id_data["access"] += access

		if("grant_id_all_access")
			id_data["access"] = get_all_accesses()

		if("clear_id_access")
			id_data["access"] = list()

		if("grant_region_access")
			var/region_id = text2num(params["region"])
			if(!isnum(region_id))
				. = FALSE
			else
				linked_outfit.grant_access_in_region(region_id)

		if("clear_region_access")
			var/region_id = text2num(params["region"])
			if(!isnum(region_id))
				. = FALSE
			else
				linked_outfit.deny_access_in_region(region_id)

	if(. && !QDELETED(ui))
		linked_outfit.preview_dirty = TRUE
		SStgui.try_update_ui(user, src, ui)
		SStgui.update_uis(linked_outfit)
	return .

/// Editor window used to configure a MODsuit placed in the back slot of an outfit.
/datum/custom_outfit_mod_editor
	var/datum/custom_outfit/linked_outfit

/datum/custom_outfit_mod_editor/New(datum/custom_outfit/owner)
	src.linked_outfit = owner

/datum/custom_outfit_mod_editor/Destroy()
	if(!QDELETED(linked_outfit))
		linked_outfit.mod_editor = null
	return ..()

/datum/custom_outfit_mod_editor/ui_state(mob/user)
	return GLOB.always_state

/datum/custom_outfit_mod_editor/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "CustomOutfitMod", "Редактор МЭК-костюма")
		ui.open()
		ui.set_autoupdate(FALSE)

/datum/custom_outfit_mod_editor/ui_close(mob/user)
	qdel(src)

/datum/custom_outfit_mod_editor/ui_data(mob/user)
	var/data = list()
	data["active"] = linked_outfit.mod_suit_active
	var/list/module_info = list()
	for(var/module_path in linked_outfit.mod_module_paths)
		if(!CUSTOM_OUTFIT_IS_MOD_MODULE_PATH(module_path))
			continue
		var/module_entry = linked_outfit.entry(module_path)
		if(!islist(module_entry))
			continue
		module_entry["path"] = "[module_path]"
		module_entry["active"] = (module_path in linked_outfit.mod_active_modules)
		module_info += list(module_entry)
	data["module_info"] = module_info
	var/list/available = list()
	for(var/label, path in linked_outfit.get_mod_module_options())
		if(path in linked_outfit.mod_module_paths)
			continue
		available += list(list("label" = label, "path" = "[path]"))
	data["available_modules"] = available
	data["part_info"] = list()
	data["deployed_parts"] = list()
	for(var/part_path in linked_outfit.get_mod_part_paths(linked_outfit.get_mod_suit_path()))
		if(!ispath(part_path, /obj/item))
			continue
		var/obj/item/part_ref = part_path
		var/part_name = initial(part_ref.name)
		if(!part_name)
			continue
		data["part_info"] += list(list("name" = part_name, "path" = "[part_path]"))
		if(part_path in linked_outfit.mod_deployed_parts)
			data["deployed_parts"] += "[part_path]"
	return data

/datum/custom_outfit_mod_editor/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || QDELETED(linked_outfit))
		return
	var/handled = TRUE
	switch(action)
		if("toggle_active")
			linked_outfit.mod_suit_active = !linked_outfit.mod_suit_active

		if("add_module")
			var/module_path = text2path(params["path"])
			if(CUSTOM_OUTFIT_IS_MOD_MODULE_PATH(module_path) && !(module_path in linked_outfit.mod_module_paths))
				linked_outfit.mod_module_paths += module_path
				linked_outfit.mod_active_modules = linked_outfit.mod_module_paths.Copy()
			else
				handled = FALSE

		if("remove_module")
			var/module_path = text2path(params["path"])
			if(module_path in linked_outfit.mod_module_paths)
				linked_outfit.mod_module_paths -= module_path
				linked_outfit.mod_active_modules = linked_outfit.mod_module_paths.Copy()
			else
				handled = FALSE

		if("toggle_part")
			var/part_path = text2path(params["path"])
			if(part_path in linked_outfit.mod_deployed_parts)
				linked_outfit.mod_deployed_parts -= part_path
			else
				linked_outfit.mod_deployed_parts += part_path

		if("deploy_all_parts")
			LAZYCLEARLIST(linked_outfit.mod_deployed_parts)
			for(var/part_path in linked_outfit.get_mod_part_paths(linked_outfit.get_mod_suit_path()))
				linked_outfit.mod_deployed_parts += part_path

		if("retract_all_parts")
			LAZYCLEARLIST(linked_outfit.mod_deployed_parts)

	if(handled)
		SStgui.try_update_ui(ui.user, src, ui)
	SStgui.update_uis(linked_outfit)
	return handled

/datum/custom_outfit_item_picker
	var/datum/custom_outfit/owner_outfit
	var/picked_slot
	var/list/skin_to_path = list()
	/// Reverse map (item path -> skin key) for highlighting the current selection.
	var/list/path_to_skin = list()
	/// Reverse map (item path -> display name) used to build the UI skin list.
	var/list/path_to_name = list()
	/// Reverse map (item path -> icon) used to build the UI skin list.
	var/list/path_to_icon = list()
	/// Reverse map (item path -> icon state) used to build the UI skin list.
	var/list/path_to_icon_state = list()

/datum/custom_outfit_item_picker/New(datum/custom_outfit/owner, slot)
	owner_outfit = owner
	picked_slot = slot
	var/base_type = owner.slot_base_type[slot]
	var/slot_flag = owner.slot_to_item_flag[slot]
	var/list/base_types = valid_subtypesof(base_type)
	if(slot == CUSTOM_OUTFIT_SLOT_BACK)
		base_types += valid_subtypesof(/obj/item/mod/control) - /obj/item/mod/control
	for(var/item_path in base_types)
		register_skin_item(owner, item_path, slot_flag)

/datum/custom_outfit_item_picker/proc/register_skin_item(datum/custom_outfit/owner, item_path, slot_flag)
	var/obj/item/item_ref = item_path
	var/item_name = initial(item_ref.name)
	if(!item_name)
		return
	// Hide items the target species cannot wear (same rules as can_equip).
	if(!owner.item_fits_species(item_path, slot_flag, owner.target_mob))
		return
	var/item_icon = initial(item_ref.icon)
	var/icon_state_text = initial(item_ref.icon_state) || ""
	if(CUSTOM_OUTFIT_IS_MOD_CONTROL_PATH(item_path))
		var/obj/item/mod/control/pre_equipped/mod_ref = item_path
		var/datum/mod_theme/mod_theme = GLOB.mod_themes[initial(mod_ref.theme)]
		if(mod_theme)
			var/skin_name = initial(mod_ref.applied_skin) || mod_theme.default_skin
			var/list/used_skin = mod_theme.variants[skin_name]
			if(used_skin)
				item_icon = used_skin[MOD_ICON_OVERRIDE] || 'icons/obj/clothing/modsuit/mod_clothing.dmi'
			icon_state_text = "[skin_name]-[initial(mod_ref.base_icon_state)]"
	path_to_icon["[item_path]"] = item_icon
	path_to_icon_state["[item_path]"] = icon_state_text
	var/skin_key = "[item_name]_[icon_state_text]"
	if(skin_key in skin_to_path)
		var/suffix = "[item_path]"
		suffix = copytext(suffix, findlasttext(suffix, "/") + 1)
		var/display_name = "[item_name] ([suffix])"
		skin_key = "[display_name]_[icon_state_text]"
		if(skin_key in skin_to_path)
			return
		item_name = display_name
	skin_to_path[skin_key] = item_path
	path_to_skin["[item_path]"] = skin_key
	path_to_name["[item_path]"] = item_name

/datum/custom_outfit_item_picker/Destroy()
	owner_outfit = null
	skin_to_path.Cut()
	path_to_skin.Cut()
	path_to_name.Cut()
	path_to_icon.Cut()
	path_to_icon_state.Cut()
	return ..()

/datum/custom_outfit_item_picker/ui_state(mob/user)
	return ADMIN_STATE(R_EVENT)

/datum/custom_outfit_item_picker/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Chameleon", "Выбор предмета")
		ui.open()
		ui.set_autoupdate(FALSE)

/datum/custom_outfit_item_picker/ui_close(mob/user)
	qdel(src)

/datum/custom_outfit_item_picker/ui_static_data(mob/user, datum/tgui/ui = null)
	var/list/data = list()
	var/list/chameleon_skins = list()
	for(var/skin_key, item_path in skin_to_path)
		chameleon_skins.Add(list(list(
			"icon" = path_to_icon["[item_path]"],
			"icon_state" = path_to_icon_state["[item_path]"],
			"name" = path_to_name["[item_path]"],
		)))
	data["ui_theme"] = "admin"
	data["chameleon_skins"] = chameleon_skins
	return data

/datum/custom_outfit_item_picker/ui_data(mob/user)
	var/list/data = list()
	var/current_path = owner_outfit ? owner_outfit.edited_outfit.vars[picked_slot] : null
	data["selected_appearance"] = path_to_skin["[current_path]"]
	return data

/datum/custom_outfit_item_picker/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(QDELETED(owner_outfit))
		return FALSE
	switch(action)
		if("change_appearance")
			var/item_path = skin_to_path[params["new_appearance"]]
			if(!item_path)
				return FALSE
			. = owner_outfit.set_item(ui.user, picked_slot, item_path)
			if(.)
				owner_outfit.preview_dirty = TRUE
				SStgui.update_uis(owner_outfit)
				ui.close()

#undef CUSTOM_OUTFIT_ACTION_LOAD_DATA
#undef CUSTOM_OUTFIT_ACTION_SAVE_ACK
#undef CUSTOM_OUTFIT_ACTION_SAVE
#undef CUSTOM_OUTFIT_ACTION_APPLY
#undef CUSTOM_OUTFIT_ACTION_ADD_IMPLANT
#undef CUSTOM_OUTFIT_ACTION_REMOVE_IMPLANT
#undef CUSTOM_OUTFIT_ACTION_ADD_BACKPACK_ITEM
#undef CUSTOM_OUTFIT_ACTION_REMOVE_BACKPACK_ITEM
#undef CUSTOM_OUTFIT_ACTION_ADD_BELT_ITEM
#undef CUSTOM_OUTFIT_ACTION_REMOVE_BELT_ITEM
#undef CUSTOM_OUTFIT_ACTION_ADD_STORAGE_ITEM
#undef CUSTOM_OUTFIT_ACTION_REMOVE_STORAGE_ITEM
#undef CUSTOM_OUTFIT_ACTION_ADD_AUGMENTATION
#undef CUSTOM_OUTFIT_ACTION_REMOVE_AUGMENTATION
#undef CUSTOM_OUTFIT_ACTION_DENTAL_IMPLANT
#undef CUSTOM_OUTFIT_ACTION_CLICK
#undef CUSTOM_OUTFIT_ACTION_CLEAR
#undef CUSTOM_OUTFIT_ACTION_EDIT_ID
#undef CUSTOM_OUTFIT_ACTION_EDIT_MOD

#undef CUSTOM_OUTFIT_CHOICE_USE_ANYWAY
#undef CUSTOM_OUTFIT_CHOICE_CANCEL

#undef CUSTOM_OUTFIT_DEFAULT_COMPANY
#undef CUSTOM_OUTFIT_EXTRA_RANKS

#undef CUSTOM_OUTFIT_SLOT_UNIFORM
#undef CUSTOM_OUTFIT_SLOT_SUIT
#undef CUSTOM_OUTFIT_SLOT_BACK
#undef CUSTOM_OUTFIT_SLOT_BELT
#undef CUSTOM_OUTFIT_SLOT_GLOVES
#undef CUSTOM_OUTFIT_SLOT_SHOES
#undef CUSTOM_OUTFIT_SLOT_HEAD
#undef CUSTOM_OUTFIT_SLOT_MASK
#undef CUSTOM_OUTFIT_SLOT_NECK
#undef CUSTOM_OUTFIT_SLOT_L_EAR
#undef CUSTOM_OUTFIT_SLOT_R_EAR
#undef CUSTOM_OUTFIT_SLOT_GLASSES
#undef CUSTOM_OUTFIT_SLOT_ID
#undef CUSTOM_OUTFIT_SLOT_PDA
#undef CUSTOM_OUTFIT_SLOT_L_POCKET
#undef CUSTOM_OUTFIT_SLOT_R_POCKET
#undef CUSTOM_OUTFIT_SLOT_SUIT_STORE
#undef CUSTOM_OUTFIT_SLOT_L_HAND
#undef CUSTOM_OUTFIT_SLOT_R_HAND
#undef CUSTOM_OUTFIT_SIMPLE_EQUIP_SLOTS
