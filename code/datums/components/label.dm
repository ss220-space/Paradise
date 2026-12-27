/**
 * The label component.
 *
 * This component is used to manage labels applied by the hand labeler.
 *
 * Atoms can only have one instance of this component, and therefore only one label at a time.
 * This is to avoid having names like "Backpack (label1) (label2) (label3)". This is annoying and abnoxious to read.
 *
 * When a player clicks the atom with a hand labeler to apply a label, this component gets applied to it.
 * If the labeler is off, the component will be removed from it, and the label will be removed from its name.
 */
/datum/component/label
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS
	/// The name of the label the player is applying to the parent.
	var/label_name
	/// The instance forms before labeling, including a null fallback to the type cache.
	var/alist/previous_ru_names
	/// Snapshot of the forms added by the label.
	var/alist/labeled_ru_names

/datum/component/label/Initialize(_label_name)
	if(!isatom(parent))
		return COMPONENT_INCOMPATIBLE

	label_name = _label_name
	apply_label()

/datum/component/label/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ATOM_ATTACKBY, PROC_REF(OnAttackby))
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(Examine))

/datum/component/label/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_ATOM_ATTACKBY, COMSIG_ATOM_EXAMINE))

/**
 * This proc will fire after the parent is hit by a hand labeler which is trying to apply another label.
 * Since the parent already has a label, it will remove the old one from the parent's name, and apply the new one.
 */
/datum/component/label/InheritComponent(datum/component/label/new_comp , i_am_original, _label_name)
	remove_label()
	if(new_comp)
		label_name = new_comp.label_name
	else
		label_name = _label_name
	apply_label()

/**
 * This proc will trigger when any object is used to attack the parent.
 *
 * If the attacking object is not a hand labeler, it will return.
 * If the attacking object is a hand labeler it will restore the name of the parent to what it was before this component was added to it, and the component will be deleted.
 *
 * Arguments:
 * * source: The parent.
 * * attacker: The object that is hitting the parent.
 * * user: The mob who is wielding the attacking object.
 */
/datum/component/label/proc/OnAttackby(datum/source, obj/item/attacker, mob/user)
	// If the attacking object is not a hand labeler or its mode is 1 (has a label ready to apply), return.
	// The hand labeler should be off (mode is 0), in order to remove a label.
	var/obj/item/hand_labeler/labeler = attacker
	if(!istype(labeler) || labeler.mode)
		return

	remove_label()
	playsound(parent, 'sound/items/poster_ripped.ogg', 20, TRUE)
	to_chat(user, span_warning("You remove the label from [parent]."))
	qdel(src) // Remove the component from the object.

/**
 * This proc will trigger when someone examines the parent.
 * It will attach the text found in the body of the proc to the `examine_list` and display it to the player examining the parent.
 *
 * Arguments:
 * * source: The parent.
 * * user: The mob exmaining the parent.
 * * examine_list: The current list of text getting passed from the parent's normal examine() proc.
 */
/datum/component/label/proc/Examine(datum/source, mob/user, list/examine_list)
	examine_list += span_notice("It has a label with some words written on it. Use a hand labeler to remove it.")

/// Applies a label to the name of the parent in the format of: "parent_name (label)"
/datum/component/label/proc/apply_label()
	var/atom/owner = parent
	var/alist/names = owner.ru_names || owner.get_ru_names_cached()
	owner.name += " ([label_name])"
	if(!length(names))
		previous_ru_names = null
		labeled_ru_names = null
		return

	previous_ru_names = owner.ru_names
	owner.ru_names = names.Copy()
	for(var/case_id in NOMINATIVE to PREPOSITIONAL)
		if(owner.ru_names[case_id])
			owner.ru_names[case_id] += " ([label_name])"
	labeled_ru_names = owner.ru_names.Copy()

/// Removes the label from the parent's name
/datum/component/label/proc/remove_label()
	var/atom/owner = parent
	owner.name = strip_label(owner.name)
	var/unchanged = length(labeled_ru_names) && length(owner.ru_names) == length(labeled_ru_names)
	if(unchanged)
		for(var/case_id in NOMINATIVE to PREPOSITIONAL)
			if(owner.ru_names[case_id] != labeled_ru_names[case_id])
				unchanged = FALSE
				break

	if(unchanged)
		owner.ru_names = previous_ru_names
	else if(length(owner.ru_names))
		// Preserve changes made by other code while the label was attached.
		owner.ru_names = owner.ru_names.Copy()
		for(var/case_id in NOMINATIVE to PREPOSITIONAL)
			if(owner.ru_names[case_id])
				owner.ru_names[case_id] = strip_label(owner.ru_names[case_id])

	previous_ru_names = null
	labeled_ru_names = null

/// Remove one appended label, leaving matching text in the original name intact.
/datum/component/label/proc/strip_label(current_name)
	var/suffix = " ([label_name])"
	var/position = findlasttextEx(current_name, suffix)
	if(!position)
		return current_name
	return copytext(current_name, 1, position) + copytext(current_name, position + length(suffix))
