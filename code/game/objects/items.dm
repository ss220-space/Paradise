GLOBAL_DATUM_INIT(fire_overlay, /mutable_appearance, mutable_appearance('icons/goonstation/effects/fire.dmi', "fire"))
/// Item type -> the `onmob_sheets` list every item of that type starts with, shared (see `/obj/item/proc/set_onmob_sheet()`).
GLOBAL_LIST_EMPTY(onmob_sheets_by_type)

/// Anything you can pick up and hold.
/obj/item
	name = "item"
	icon = 'icons/obj/items.dmi'
	abstract_type = /obj/item
	blocks_emissive = EMISSIVE_BLOCK_GENERIC
	pass_flags_self = PASSITEM
	pass_flags = PASSTABLE
	interaction_flags_click = NEED_HANDS | ALLOW_RESTING
	interaction_flags_atom = INTERACT_ATOM_UI_INTERACT

	/// Set in the Initialise depending on the item size. Unless it's overriden by a specific item
	move_resist = null

	max_integrity = 200

	suicidal_hands = TRUE

	obj_flags = IGNORE_HITS
	scatter_distance = 5

	// Item flags
	/// Flags only used with items.
	var/item_flags = NONE
	/// This is used to determine on which slots an item can fit.
	var/slot_flags = NONE
	/// Additional slot flags, mostly used by humans.
	var/slot_flags_2 = NONE
	/// This flag is used to determine when items in someone's inventory cover others. IE helmets making it so you can't see glasses, etc.
	var/flags_inv = NONE
	var/holder_flags = NONE
	/// These flags will be added/removed (^=) to/from flags_inv in [/proc/check_obscured_slots()]
	/// if check_transparent argument is set to `TRUE`. Used in carbon's update icons shenanigans.
	/// Example: you can see someone's mask through their transparent visor, but you cannot reach it
	var/flags_inv_transparent = NONE
	/// Special cover flags used for protection calculations.
	var/flags_cover = NONE

	/// Used as the dye color source in the washing machine only (at the moment). Can be a hex color or a key corresponding to a registry entry, see washing_machine.dm
	var/dye_color
	/// Whether the item is unaffected by standard dying.
	var/undyeable = FALSE
	/// Chameleon items never take this item's look, for items that cannot be built on their own
	var/chameleon_forbidden = FALSE
	/// What dye registry should be looked at when dying this item; see washing_machine.dm
	var/dying_key

	/// Used in obj/item/examine to give additional notes on what the weapon does, separate from the predetermined output variables
	var/offensive_notes
	/// Used in obj/item/examine to determines whether or not to detail an item's statistics even if it does not meet the force requirements
	var/override_notes = FALSE

	/// The click cooldown given after attacking. Lower numbers means faster attacks
	var/attack_speed = CLICK_CD_MELEE

	/// The click cooldown on secondary attacks. Lower numbers mean faster attacks. Will use attack_speed if undefined.
	var/secondary_attack_speed

	/// Used in attackby() to say how something was attacked "[x] [z.attack_verb][GEND_A_O_Y(x)] [y.declent_ru(ACCUSATIVE)], используя [z.declent_ru(ACCUSATIVE)]."
	var/list/attack_verb
	/// Sound played when you hit something with the item.
	var/hitsound
	/// Used for hit sound cooldown
	COOLDOWN_DECLARE(sound_cooldown)
	/// Played when the item is used, for example tools.
	var/usesound
	/// Used when yate into a mob.
	var/mob_throw_hit_sound
	/// Sound used when equipping the item into a valid slot. May contain a list of sounds to pick from instead of a single path.
	var/equip_sound
	/// Sound used when picking the item up (into your hands). May contain a list of sounds to pick from instead of a single path.
	var/pickup_sound
	/// Sound used when dropping the item. May contain a list of sounds to pick from instead of a single path.
	var/drop_sound
	/// Sound used when throwing the item and it lands on a turf.
	var/throw_drop_sound
	/// Whether or not item handling sounds vary in pitch.
	var/sound_vary = FALSE
	/// Whether or not we use stealthy audio levels for this item's attack sounds
	var/stealthy_audio = FALSE
	var/w_class = WEIGHT_CLASS_NORMAL
	pressure_resistance = 4
	/// This var exists as a weird proxy "owner" ref
	/// It's used in a few places. Stop using it, and optimially replace all uses please
	var/obj/item/master = null

	/// Price of an item in a vending machine, overriding the base vending machine price. Define in terms of PAYCHECK defines as opposed to raw numbers.
	var/custom_price
	/// Price of an item in a vending machine, overriding the base premium vending machine price. Define in terms of PAYCHECK defines as opposed to raw numbers.
	var/custom_premium_price

	/// flags which determine which body parts are protected from heat. Use the HEAD, UPPER_TORSO, LOWER_TORSO, etc. flags. See setup.dm
	var/heat_protection = 0
	/// flags which determine which body parts are protected from cold. Use the HEAD, UPPER_TORSO, LOWER_TORSO, etc. flags. See setup.dm
	var/cold_protection = 0
	/// Set this variable to determine up to which temperature (IN KELVIN) the item protects against heat damage. Keep at null to disable protection. Only protects areas set by heat_protection flags
	var/max_heat_protection_temperature
	/// Set this variable to determine down to which temperature (IN KELVIN) the item protects against cold damage. 0 is NOT an acceptable number due to if(varname) tests!! Keep at null to disable protection. Only protects areas set by cold_protection flags
	var/min_cold_protection_temperature
	/// list of /datum/action's that this item has.
	var/list/actions = null
	/// list of paths of action datums to give to the item on New().
	var/list/actions_types = null
	/// list of icons-sheets for a given action to override the icon.
	var/list/action_icon = null
	/// list of icon states for a given action to override the icon_state.
	var/list/action_icon_state = null

	var/list/materials = null
	var/materials_coeff = 1
	var/item_color = null

	/// if you want to color icon in hands, but not a icon of item
	var/item_state_color
	var/item_state_alpha

	/// see setup.dm for appropriate bit flags
	var/body_parts_covered = 0
	/// 0 prevents all transfers, 1 is invisible
	//var/heat_transfer_coefficient = 1
	/// for leaking gas from turf to mask and vice-versa (for masks right now, but at some point, i'd like to include space helmets)
	var/gas_transfer_coefficient = 1
	/// for chemicals/diseases
	var/permeability_coefficient = 1
	/// for electrical admittance/conductance (electrocution checks and shit)
	var/siemens_coefficient = 1
	/// How much clothing is slowing you down. Negative values speeds you up
	var/slowdown = 0
	/// percentage of armour effectiveness to remove
	var/armour_penetration = 0
	/// amount by which block_chance decreases
	var/shields_penetration = 0
	/// Allows you to override the attack animation with an attack effect
	var/attack_effect_override
	/// suit storage stuff.
	var/list/allowed = null
	/// All items can have an uplink hidden inside, just remember to add the triggers.
	var/obj/item/uplink/hidden/hidden_uplink = null
	var/heat = 0

	/// Used by security bots to determine if this item is safe for public use.
	var/needs_permit = FALSE

	var/strip_delay = DEFAULT_ITEM_STRIP_DELAY
	var/put_on_delay = DEFAULT_ITEM_PUTON_DELAY
	var/breakout_time = 0
	/// Flags, that used in breakout do_after
	var/breakout_flags = DEFAULT_DOAFTER_IGNORE|DA_IGNORE_HELD_ITEM

	var/block_type = ALL
	/// If you want to have something unrelated to blocking/armour piercing etc. Maybe not needed, but trying to think ahead/allow more freedom
	var/hit_reaction_chance = 0

	// Needs to be in /obj/item because corgis can wear a lot of
	// non-clothing items
	var/datum/dog_fashion/dog_fashion = null
	var/datum/muhtar_fashion/muhtar_fashion = null
	var/datum/snake_fashion/snake_fashion = null

	/// UID of a /mob that threw the item.
	var/datum/weakref/thrownby = null

	/// So items can have custom embedd values
	/// Because customisation is king
	var/embed_chance = EMBED_CHANCE
	var/embedded_fall_chance = EMBEDDED_ITEM_FALLOUT
	var/embedded_pain_chance = EMBEDDED_PAIN_CHANCE
	/// The coefficient of multiplication for the damage this item does while embedded (this*w_class)
	var/embedded_pain_multiplier = EMBEDDED_PAIN_MULTIPLIER
	/// The coefficient of multiplication for the damage this item does when falling out of a limb (this*w_class)
	var/embedded_fall_pain_multiplier = EMBEDDED_FALL_PAIN_MULTIPLIER
	/// The coefficient of multiplication for the damage this item does when first embedded (this*w_class)
	var/embedded_impact_pain_multiplier = EMBEDDED_IMPACT_PAIN_MULTIPLIER
	/// The coefficient of multiplication for the damage removing this without surgery causes (this*w_class)
	var/embedded_unsafe_removal_pain_multiplier = EMBEDDED_UNSAFE_REMOVAL_PAIN_MULTIPLIER
	/// A time in ticks, multiplied by the w_class.
	var/embedded_unsafe_removal_time = EMBEDDED_UNSAFE_REMOVAL_TIME
	var/embedded_ignore_throwspeed_threshold = FALSE
	/// If our item actually embeds into human
	var/can_actually_embed = TRUE

	/// What kind of tool are we?
	var/tool_behaviour = NONE
	/// If we can turn on or off, are we currently active? Mostly for welders and this will normally be TRUE
	var/tool_enabled = TRUE
	/// How loud are we when we use our tool?
	var/tool_volume = 50
	/// If this item is a tool, the speed multiplier
	var/toolspeed = 1
	/// For tools that have an extra mode.
	var/tool_mode = NONE
	/// For tools that can be used from toolbox via radial menu
	var/toolbox_radial_menu_compatibility = FALSE

	/* Species-specific sprites, concept stolen from Paradise//vg/.
	ex:
	sprite_sheets = list(
		SPECIES_TAJARAN = 'icons/cat/are/bad',
	)
	If index term exists and icon_override is not set, this sprite sheet will be used.
	*/
	/// Sprite sheets to render species clothing, takes priority over "onmob_sheets" var, but only takes one dmi
	var/list/sprite_sheets = null
	/// Used to override inhand items. Use a single .dmi and suffix the icon states inside with _l and _r for each hand.
	var/list/sprite_sheets_inhand = null

	/// Sprite sheets used to render clothing, if none of sprite_sheets are used. Shared by the items of a type from `Initialize()`:
	/// change it only through `set_onmob_sheet()`.
	var/list/onmob_sheets = list(
		ITEM_SLOT_EAR_LEFT_STRING = DEFAULT_ICON_LEFT_EAR,
		ITEM_SLOT_EAR_RIGHT_STRING = DEFAULT_ICON_RIGHT_EAR,
		ITEM_SLOT_BELT_STRING = DEFAULT_ICON_BELT,
		ITEM_SLOT_BACK_STRING = DEFAULT_ICON_BACK,
		ITEM_SLOT_CLOTH_OUTER_STRING = DEFAULT_ICON_OUTER_SUIT,
		ITEM_SLOT_CLOTH_INNER_STRING = DEFAULT_ICON_JUMPSUIT,
		ITEM_SLOT_MASK_STRING = DEFAULT_ICON_WEAR_MASK,
		ITEM_SLOT_HEAD_STRING = DEFAULT_ICON_HEAD,
		ITEM_SLOT_FEET_STRING = DEFAULT_ICON_SHOES,
		ITEM_SLOT_ID_STRING = DEFAULT_ICON_WEAR_ID,
		ITEM_SLOT_NECK_STRING = DEFAULT_ICON_NECK,
		ITEM_SLOT_EYES_STRING = DEFAULT_ICON_GLASSES,
		ITEM_SLOT_GLOVES_STRING = DEFAULT_ICON_GLOVES,
		ITEM_SLOT_SUITSTORE_STRING = DEFAULT_ICON_SUITSTORE,
		ITEM_SLOT_HANDCUFFED_STRING = DEFAULT_ICON_HANDCUFFED,
		ITEM_SLOT_LEGCUFFED_STRING = DEFAULT_ICON_LEGCUFFED,
		ITEM_SLOT_ACCESSORY_STRING = DEFAULT_ICON_ACCESSORY,
		ITEM_SLOT_COLLAR_STRING = DEFAULT_ICON_COLLAR
	)
	/// The `onmob_sheets` list this item owns and may change; any other list there is shared.
	var/list/owned_onmob_sheets
	var/belt_icon = null
	var/item_state = null
	///Dimensions of the icon file used when this item is worn, eg: hats.dmi (32x32 sprite, 64x64 sprite, etc.). Allows inhands/worn sprites to be of any size, but still centered on a mob properly
	var/worn_x_dimension = 32
	///Dimensions of the icon file used when this item is worn, eg: hats.dmi (32x32 sprite, 64x64 sprite, etc.). Allows inhands/worn sprites to be of any size, but still centered on a mob properly
	var/worn_y_dimension = 32
	///Same as for [worn_x_dimension][/obj/item/var/worn_x_dimension] but for inhands, uses the lefthand_ and righthand_ file vars
	var/inhand_x_dimension = 32
	///Same as for [worn_y_dimension][/obj/item/var/worn_y_dimension] but for inhands, uses the lefthand_ and righthand_ file vars
	var/inhand_y_dimension = 32
	var/lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	var/righthand_file = 'icons/mob/inhands/items_righthand.dmi'

	///The config type to use for greyscaled worn sprites. Both this and greyscale_colors must be assigned to work.
	var/list/greyscale_config_worn
	///The config type to use for greyscaled worn sprites. Both this and greyscale_colors must be assigned to work.
	var/list/greyscale_config_worn_species
	///The config type to use for greyscaled left inhand sprites. Both this and greyscale_colors must be assigned to work.
	var/greyscale_config_inhand_left
	///The config type to use for greyscaled right inhand sprites. Both this and greyscale_colors must be assigned to work.
	var/greyscale_config_inhand_right
	///The config type to use for greyscaled belt overlays. Both this and greyscale_colors must be assigned to work.
	var/greyscale_config_belt

	//Tooltip vars
	var/tip_timer = 0

	// item hover FX
	/// Holder var for the item outline filter, null when no outline filter on the item.
	var/outline_filter

	//Clockwork enchantment
	/// What's the type on enchantment on it? 0
	var/enchant_type = NO_SPELL
	/// List(datum)
	var/list/enchants = null

	/// In deciseconds, how long an item takes to equip/unequip; counts only for normal clothing slots, not pockets, hands etc.
	var/equip_delay_self = 0 SECONDS

	/// Datum used in item pixel shift TGUI
	var/datum/ui_module/item_pixel_shift/item_pixel_shift

	/// Used in butchering of animals, set to TRUE for near instant butchering
	var/has_speed_harvest = FALSE

	/// How much to offset the item randomly either way alongside X visually
	var/ground_offset_x = 0
	/// How much to offset the item randomly either way alongside Y visually
	var/ground_offset_y = 0
	/// Width in space oriented storages
	var/storage_display_width = 32

	/// Available skins list (empty for default)
	var/list/skins = null
	/// The skin choice if we had a reskin
	var/current_skin
	/// Exists change skin
	var/exists_skin_change = FALSE
	//can you put this item in closets
	var/can_put_in_closet = TRUE
	/// Colored belt appearance for adding it as a belt overlay
	var/icon/colored_belt_appearance

	// Clothing vars moved from item/clothing to item because we can wear fucking items (papers, animals) and it runtimes

	/// Special flags applied to clothing items only
	var/clothing_flags = NONE
	/// In tiles, how far this weapon can reach; 1 for adjacent, which is default
	var/reach = 1

/obj/item/Initialize(mapload)
	// Before the parent call: `update_greyscale()` writes worn sheets from `/atom/Initialize()`.
	var/list/type_sheets = GLOB.onmob_sheets_by_type[type]
	if(!type_sheets && islist(onmob_sheets))
		type_sheets = string_assoc_list(onmob_sheets)
		GLOB.onmob_sheets_by_type[type] = type_sheets
	if(type_sheets)
		onmob_sheets = type_sheets
	. = ..()

	/// marks all items in storage as being such
	if(isstorage(loc))
		item_flags |= IN_STORAGE

	var/list/attack_verb_cached = attack_verb

	if(islist(attack_verb_cached))
		attack_verb = string_list(attack_verb_cached)

	if(!hitsound)
		if(damtype == FIRE)
			hitsound = 'sound/items/welder.ogg'

		if(damtype == BRUTE)
			hitsound = SFX_SWING_HIT

	// Handle adding item associated actions
	for(var/path in actions_types)
		add_item_action(path)
	actions_types = null

	if(!move_resist)
		determine_move_resist()

	add_eatable_component()
	add_parry_component()
	scatter_item()

/obj/item/proc/add_parry_component()
	return

/obj/item/proc/add_eatable_component()
	AddElement(/datum/element/eatable)

/obj/item/proc/get_equip_sound()
	return islist(equip_sound) ? pick(equip_sound) : (equip_sound || SFX_EQUIP)

/obj/item/proc/get_pickup_sound()
	return islist(pickup_sound) ? pick(pickup_sound) : (pickup_sound || SFX_PICK_UP)

/obj/item/proc/get_drop_sound()
	return islist(drop_sound) ? pick(drop_sound) : (drop_sound || SFX_DROP)

/* sound procs, made so they can be overriden on subtypes */

/// Executed when this item is thrown and hits a mob
/obj/item/proc/mob_throw_hit_sound_chain(target, volume)
	if(play_mob_throw_hit_sound(target, volume))
		return TRUE
	if(play_hit_sound(target, volume))
		return TRUE
	playsound(target, 'sound/weapons/genhit.ogg', volume, TRUE, -1)
	return TRUE

/// Executed when this item is thrown and lands on a turf
/obj/item/proc/throw_drop_sound_chain(volume)
	if(play_throw_drop_sound(volume))
		return TRUE
	if(play_drop_sound(volume))
		return TRUE
	return FALSE

/// Plays the needed sound. Returns `TRUE` if playing was successful, `FALSE` if not.
/obj/item/proc/sound_chain(sound_to_play, volume = HALFWAY_SOUND_VOLUME, target = src, channel = 0)
	sound_to_play = islist(sound_to_play) ? pick(sound_to_play) : sound_to_play
	if(sound_to_play)
		playsound(target, sound_to_play, volume, sound_vary, channel = channel, ignore_walls = FALSE)
		return TRUE
	return FALSE

/// Plays the pickup sound of this item.
/obj/item/proc/play_pickup_sound(volume = PICKUP_SOUND_VOLUME)
	return sound_chain(get_pickup_sound(), volume, channel = CHANNEL_INTERACTION_SOUNDS)

/// Plays the drop sound
/obj/item/proc/play_drop_sound(volume = DROP_SOUND_VOLUME)
	return sound_chain(get_drop_sound(), volume, channel = CHANNEL_INTERACTION_SOUNDS)

/// Plays the throw drop sound
/obj/item/proc/play_throw_drop_sound(volume = YEET_SOUND_VOLUME)
	return sound_chain(throw_drop_sound, volume)

/// Plays the mob throw hit sound
/obj/item/proc/play_mob_throw_hit_sound(target, volume = DROP_SOUND_VOLUME)
	return sound_chain(mob_throw_hit_sound, volume, target)

/// Plays when a mob is hit with this item
/obj/item/proc/play_hit_sound(target, volume = HALFWAY_SOUND_VOLUME)
	return sound_chain(hitsound, volume, target)

/obj/item/proc/play_equip_sound(volume = EQUIP_SOUND_VOLUME)
	return sound_chain(get_equip_sound(), volume, channel = CHANNEL_INTERACTION_SOUNDS)

/* sound procs over */

/obj/item/proc/determine_move_resist()
	switch(w_class)
		if(WEIGHT_CLASS_TINY)
			move_resist = MOVE_FORCE_EXTREMELY_WEAK
		if(WEIGHT_CLASS_SMALL)
			move_resist = MOVE_FORCE_VERY_WEAK
		if(WEIGHT_CLASS_NORMAL)
			move_resist = MOVE_FORCE_WEAK
		if(WEIGHT_CLASS_BULKY)
			move_resist = MOVE_FORCE_NORMAL
		if(WEIGHT_CLASS_HUGE)
			move_resist = MOVE_FORCE_NORMAL
		if(WEIGHT_CLASS_GIGANTIC)
			move_resist = MOVE_FORCE_NORMAL

/obj/item/Destroy(force)
	item_flags &= ~DROPDEL	//prevent reqdels
	QDEL_NULL(hidden_uplink)

	if(ismob(loc))
		var/mob/M = loc
		M.drop_item_ground(src, TRUE)
	else
		remove_item_from_storage(get_turf(src))

	// Handle cleaning up our actions list
	for(var/datum/action/action as anything in actions)
		remove_item_action(action)

	QDEL_NULL(item_pixel_shift)

	return ..()


/// Called when an action associated with our item is deleted
/obj/item/proc/on_action_deleted(datum/source)
	SIGNAL_HANDLER

	if(!(source in actions))
		CRASH("An action ([source.type]) was deleted that was associated with an item ([src]), but was not found in the item's actions list.")

	LAZYREMOVE(actions, source)

/// Adds an item action to our list of item actions.
/// Item actions are actions linked to our item, that are granted to mobs who equip us.
/// This also ensures that the actions are properly tracked in the actions list and removed if they're deleted.
/// Can be be passed a typepath of an action or an instance of an action.
/obj/item/proc/add_item_action(action_or_action_type)

	var/datum/action/action
	if(ispath(action_or_action_type, /datum/action))
		action = new action_or_action_type(src)
	else if(istype(action_or_action_type, /datum/action))
		action = action_or_action_type
	else
		CRASH("item add_item_action got a type or instance of something that wasn't an action.")

	LAZYADD(actions, action)
	RegisterSignal(action, COMSIG_QDELETING, PROC_REF(on_action_deleted))
	grant_action_to_bearer(action)
	return action

/// Grant the action to anyone who has this item equipped to an appropriate slot
/obj/item/proc/grant_action_to_bearer(datum/action/action)
	if(!ismob(loc))
		return
	var/mob/holder = loc
	give_item_action(action, holder, holder.get_slot_by_item(src))

/// Removes an instance of an action from our list of item actions.
/obj/item/proc/remove_item_action(datum/action/action)
	if(!action)
		return

	UnregisterSignal(action, COMSIG_QDELETING)
	LAZYREMOVE(actions, action)
	qdel(action)

/// Adds the weapon_description element, which shows the 'warning label' for especially dangerous objects.
/// Override this for item types with special notes.
/obj/item/proc/add_weapon_description()
	AddElement(/datum/element/weapon_description)

/**
 * Checks if an item is allowed to be used on an atom/target
 * Returns TRUE if allowed.
 *
 * Args:
 * target_self - Whether we will check if we (src) are in target, preventing people from using items on themselves.
 * not_inside - Whether target (or target's loc) has to be a turf.
 */
/obj/item/proc/check_allowed_items(atom/target, not_inside = FALSE, target_self = FALSE)
	if(!target_self && (src in target))
		return FALSE
	if(not_inside && !isturf(target.loc) && !isturf(target))
		return FALSE
	return TRUE

/obj/item/blob_act(obj/structure/blob/B)
	if(B && B.loc == loc && !QDELETED(src) && !(obj_flags & IGNORE_BLOB_ACT))
		obj_destruction(MELEE)

/obj/item/blob_vore_act(obj/structure/blob/special/core/voring_core)
	. = ..()
	if(QDELETED(src))
		return FALSE
	forceMove(voring_core)

/obj/item/examine(mob/user)
	// lazily initialize the weapon description element if it hasn't been already
	if(!(item_flags & WEAPON_DESCRIPTION_INITIALIZED))
		add_weapon_description()
		item_flags |= WEAPON_DESCRIPTION_INITIALIZED
	return ..()

/obj/item/examine_tags(mob/user)
	var/list/parent_tags = ..()
	parent_tags.Insert(1, weight_class_to_text(w_class)) // To make size display first, otherwise it looks goofy
	. = parent_tags
	.[weight_class_to_text(w_class)] = weight_class_to_tooltip(w_class)

	if(siemens_coefficient == 0)
		.["изолирующ[genderize_examine_descriptor("ий", "яя", "ее", "ие")]"] = "Сделано из хорошо изолированного материала, блокирующего прохождение любого электрического тока."
	else if(siemens_coefficient <= 0.5)
		.["частично изолирующ[genderize_examine_descriptor("ий", "яя", "ее", "ие")]"] = "Сделано из плохо изолированного материала, который лишь ослабит, но не заблокирует прохождение электрического тока."

/obj/item/examine_descriptor(mob/user)
	return "предмет"

/obj/item/examine_more(mob/user)
	. = ..()

	if(user.research_scanner || user.check_smart_brain())
		var/msg = "*--------* <br>"

		if(origin_tech)
			msg += span_notice("Тестирование потенциалов:<br>")
			var/list/techlvls = params2list(origin_tech)
			/// This needs to use the better names.
			for(var/tech_level in techlvls)
				msg += "Технология: [CallTechName(tech_level)] | Уровень: [techlvls[tech_level]] <br>"
		else
			msg += span_danger("Технологические источники не обнаружены.<br>")

		if(length(materials))
			msg += span_notice("Извлекаемые материалы:<br>")
			for(var/mat in materials)
				/// Capitize first word, remove the "$"
				msg += "[CallMaterialName(mat)]<br>"
		else
			msg += span_danger("Пригодные материалы отсутствуют.<br>")
		msg += "*--------*"
		. += msg

	if(isclocker(user) && enchant_type)
		if(enchant_type == CASTING_SPELL)
			. += span_notice("Предыдущее заклинание еще активно!<br>")
		for(var/datum/spell_enchant/S in enchants)
			if(S.enchantment == enchant_type)
				. += span_notice("Обнаружено запечатанное заклинание \"[S.name]\" внутри.<br>")
				break

	if(exists_skin_change)
		. += span_notice("Используйте <b>Alt+ЛКМ</b>, чтобы выбрать скин.")

/obj/item/Topic(href, href_list)
	. = ..()
	SEND_SIGNAL(src, COMSIG_TOPIC, usr, href_list)

/obj/item/burn()
	if(!QDELETED(src))
		var/turf/T = get_turf(src)
		var/obj/effect/decal/cleanable/ash/A = new(T)
		A.desc += "\nПохоже, когда-то это было [declent_ru(INSTRUMENTAL)]."
		..()

/obj/item/acid_melt()
	if(!QDELETED(src))
		var/turf/T = get_turf(src)
		var/obj/effect/decal/cleanable/molten_object/MO = new(T)
		MO.pixel_x = rand(-16,16)
		MO.pixel_y = rand(-16,16)
		MO.desc = "Похоже, когда-то это было [declent_ru(INSTRUMENTAL)]."
		..()

/obj/item/proc/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	SEND_SIGNAL(src, COMSIG_ITEM_AFTERATTACK, target, user, proximity_flag, modifiers, status)

/obj/item/attack_hand(mob/user, pickupfireoverride = FALSE)
	. = ..()
	if(.)
		return TRUE

	if(!user)
		return

	if((resistance_flags & ON_FIRE) && !pickupfireoverride)
		var/mob/living/carbon/human/H = user
		if(istype(H))
			if(H.gloves && (H.gloves.max_heat_protection_temperature > 360))
				extinguish()
				to_chat(user, span_notice("Вы тушите пламя на [declent_ru(PREPOSITIONAL)]."))
				balloon_alert(user, "потушено")
			else
				to_chat(user, span_warning("Вы обжигаете руку о [declent_ru(ACCUSATIVE)]!"))
				balloon_alert(user, "горячо!")
				H.apply_damage(5, BURN, def_zone = H.hand ? BODY_ZONE_L_ARM : BODY_ZONE_R_ARM)	// 5 burn damage
				return
		else
			extinguish()

	if(acid_level > 20 && !ismob(loc))	// so we can still remove the clothes on us that have acid.
		var/mob/living/carbon/human/H = user
		if(istype(H))
			if(!H.gloves || (!(H.gloves.resistance_flags & (UNACIDABLE|ACID_PROOF))))
				to_chat(user, span_warning("Кислота на [declent_ru(PREPOSITIONAL)] прожигает вашу руку!"))
				H.apply_damage(5, BURN, def_zone = H.hand ? BODY_ZONE_L_ARM : BODY_ZONE_R_ARM)	// 5 burn damage

	if(throwing)
		throwing.finalize()

	//if(anchored)
	//	return

	if(!can_pickup(user))
		return

	. = pickup(user)

	if(. && !user.put_in_active_hand(src, ignore_anim = FALSE))
		user.drop_item_ground(src)
		return FALSE

	add_fingerprint(user)

/obj/item/proc/can_pickup(mob/user)
	if(HAS_TRAIT(user, TRAIT_I_WANT_BRAINS))
		return FALSE

	if(loc == user)
		if(!allow_attack_hand_drop(user))
			return FALSE

		// inventory unequip delay
		if(equip_delay_self > 0 && !user.is_general_slot(user.get_slot_by_item(src)))
			user.visible_message(
				span_notice("[user] начинает снимать [declent_ru(ACCUSATIVE)]..."),
				span_notice("Вы начинаете снимать [declent_ru(ACCUSATIVE)]..."),
			)
			if(!do_after(user, equip_delay_self, user, timed_action_flags = (DA_IGNORE_LYING|DA_IGNORE_USER_LOC_CHANGE), max_interact_count = 1, cancel_on_max = TRUE, cancel_message = span_warning("Снятие [declent_ru(GENITIVE)] было прервано!")))
				return FALSE

		if(!user.temporarily_remove_item_from_inventory(src, silent = FALSE))
			return FALSE

	else if(isliving(loc))
		return FALSE

	return TRUE

/**
 * If we want to stop manual unequipping of item by hands, but only for user himself (almost NODROP)
 */
/obj/item/proc/allow_attack_hand_drop(mob/user)
	return TRUE

/**
 * If xenos can manipulate with this item.
 */
/obj/item/proc/allowed_for_alien()
	return FALSE

/obj/item/attack_alien(mob/user)
	var/mob/living/carbon/alien/A = user

	if(!A.has_fine_manipulation)
		to_chat(user, span_warning("Ваши когти не способны к такой точной работе!"))
		return

	if(!allowed_for_alien())
		to_chat(user, span_warning("Похоже, [declent_ru(NOMINATIVE)] мне бесполезен!"))
		return

	attack_hand(A)

/obj/item/attack_ai(mob/user as mob)
	if(istype(src.loc, /obj/item/robot_module))
		//If the item is part of a cyborg module, equip it
		if(!isrobot(user))
			return
		var/mob/living/silicon/robot/R = user
		if(!R.low_power_mode) //can't equip modules with an empty cell.
			R.activate_module(src)
			R.hud_used.update_robot_modules_display()

// Due to storage type consolidation this should get used more now.
// I have cleaned it up a little, but it could probably use more.  -Sayu
/obj/item/attackby(obj/item/item, mob/living/user, list/modifiers)
	if(isstorage(item))
		var/obj/item/storage/storage = item
		if(!storage.use_to_pickup)
			return ..()
		if(storage.pickup_all_on_tile) //Mode is set to collect all items on a tile and we clicked on a valid one.
			if(!isturf(loc))
				return ..()
			var/success = FALSE
			var/failure = FALSE
			for(var/obj/item/item_in_loc as anything in loc)
				if(!storage.can_be_inserted(item_in_loc, stop_messages = TRUE))
					failure = TRUE
					continue
				success = TRUE
				item_in_loc.do_pickup_animation(user)
				storage.handle_item_insertion(item_in_loc, prevent_warning = TRUE)
			if(success && !failure)
				playsound(loc, 'sound/items/handling/pickup/generic_pickup3.ogg', PICKUP_SOUND_VOLUME, channel = CHANNEL_INTERACTION_SOUNDS, ignore_walls = FALSE)
				to_chat(user, span_notice("Вы [pick(list("помещаете", "складываете", "кладёте"))] все в [storage.declent_ru(ACCUSATIVE)]."))
				return ATTACK_CHAIN_BLOCKED_ALL
			if(success)
				playsound(loc, 'sound/items/handling/pickup/generic_pickup3.ogg', PICKUP_SOUND_VOLUME, channel = CHANNEL_INTERACTION_SOUNDS, ignore_walls = FALSE)
				to_chat(user, span_notice("Вы [pick(list("помещаете", "складываете", "кладёте"))] что-то в [storage.declent_ru(ACCUSATIVE)]."))
				return ATTACK_CHAIN_BLOCKED_ALL
			to_chat(user, span_notice("Вам не удалось ничего взять с помощью [storage.declent_ru(GENITIVE)]."))
			return ATTACK_CHAIN_PROCEED

		if(storage.can_be_inserted(src))
			item.do_pickup_animation(user)
			storage.handle_item_insertion(src)
			return ATTACK_CHAIN_BLOCKED_ALL

		return ATTACK_CHAIN_PROCEED

	if(istype(item, /obj/item/stack/tape_roll))
		if(isstorage(src)) //Don't tape the bag if we can put the duct tape inside it instead
			var/obj/item/storage/bag = src
			if(bag.can_be_inserted(item))
				return ..()
		var/obj/item/stack/tape_roll/tape = item
		var/x_offset = text2num(LAZYACCESS(modifiers, ICON_X))
		var/y_offset = text2num(LAZYACCESS(modifiers, ICON_Y))
		add_fingerprint(user)
		if(GetComponent(/datum/component/ducttape))
			to_chat(user, span_notice("На [declent_ru(PREPOSITIONAL)] уже есть изолента!"))
			return ATTACK_CHAIN_PROCEED
		if(!tape.use(1))
			to_chat(user, span_notice("У вас недостаточно изоленты!"))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы прикрепляете изоленту к [declent_ru(DATIVE)]."))
		AddComponent(/datum/component/ducttape, x_offset, y_offset)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/proc/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "атаку", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(!block_type || !(block_type & attack_type))
		final_block_chance = 0
	var/signal_result = SEND_SIGNAL(src, COMSIG_ITEM_HIT_REACT, owner, hitby, damage, attack_type)
	var/block_successful = (signal_result & COMPONENT_BLOCK_SUCCESSFUL) || prob(final_block_chance)
	if((signal_result & COMPONENT_BLOCK_PERFECT) && attack_type == ITEM_ATTACK)
		owner.visible_message(span_danger("[owner] контратаку[PLUR_ET_YUT(owner)] [attack_text] с помощью [declent_ru(GENITIVE)]!"))
		return HIT_RESULT_PARRY
	if(block_successful)
		owner.visible_message(span_danger("[owner] блокиру[PLUR_ET_YUT(owner)] [attack_text] с помощью [declent_ru(GENITIVE)]!"))
		return signal_result || block_successful
	return HIT_RESULT_FAILED

// Generic use proc. Depending on the item, it uses up fuel, charges, sheets, etc.
// Returns TRUE on success, FALSE on failure.
/obj/item/proc/use(used)
	return !used

//Generic refill proc. Transfers something (e.g. fuel, charge) from an atom to our tool. returns TRUE if it was successful, FALSE otherwise
//Not sure if there should be an argument that indicates what exactly is being refilled
/obj/item/proc/refill(mob/user, atom/A, amount)
	return FALSE

/obj/item/proc/talk_into(mob/M, text, channel=null)
	return

/**
 * When item is officially left user
 */
/obj/item/proc/dropped(mob/user, slot, silent = FALSE)
	SHOULD_CALL_PARENT(TRUE)

	// Remove any item actions we temporary gave out
	for(var/datum/action/action_item_has as anything in actions)
		action_item_has.Remove(user)

	if((item_flags & DROPDEL) && !QDELETED(src))
		qdel(src)

	item_flags &= ~IN_INVENTORY
	mouse_opacity = initial(mouse_opacity)
	remove_outline()

	SEND_SIGNAL(src, COMSIG_ITEM_DROPPED, user, slot)
	if(!silent && !(item_flags & ABSTRACT))
		play_drop_sound(DROP_SOUND_VOLUME)
	return TRUE

/**
 * Called just as an item is picked up (loc is not yet changed)
 */
/obj/item/proc/pickup(mob/user)
	SHOULD_CALL_PARENT(TRUE)
	SEND_SIGNAL(src, COMSIG_ITEM_PICKUP, user)

	item_flags |= IN_INVENTORY

	return TRUE

/**
 * Called when this item is removed from a storage item, which is passed on as S.
 * The loc variable is already set to the new destination before this is called.
 */
/obj/item/proc/on_exit_storage(obj/item/storage/S as obj)
	item_flags &= ~IN_STORAGE

	do_drop_animation(S)

/**
 * Called when this item is added into a storage item, which is passed on as S.
 * The loc variable is already set to the storage item.
 */
/obj/item/proc/on_enter_storage(obj/item/storage/S as obj)
	item_flags |= IN_STORAGE

/**
 * Called to check if this item can be put into a storage item.
 *
 * Return `FALSE` if `src` can't be inserted, and `TRUE` if it can.
 * Arguments:
 * * S - The [/obj/item/storage] that `src` is being inserted into.
 * * user - The mob trying to insert the item.
 */
/obj/item/proc/can_enter_storage(obj/item/storage/S, mob/user)
	return TRUE

/**
 * Called when "found" in pockets and storage items. Returns 1 if the search should end.
 */
/obj/item/proc/on_found(mob/finder as mob)
	return

/**
 * Called when the giver gives it to the receiver.
 */
/obj/item/proc/on_give(mob/living/carbon/giver, mob/living/carbon/receiver)
	return

/**
 * Called after an item is placed in an equipment slot.
 * Note that hands count as slots.
 *
 * Arguments:
 * * user - is mob that equipped it
 * * slot - uses the slot_X defines found in setup.dm for items that can be placed in multiple slots
 * * initial - is used to indicate whether or not this is the initial equipment (job datums etc) or just a player doing it
 */
/obj/item/proc/equipped(mob/user, slot, initial = FALSE)
	SHOULD_CALL_PARENT(TRUE)

	// Give out actions our item has to people who equip it.
	for(var/datum/action/action as anything in actions)
		give_item_action(action, user, slot)

	mouse_opacity = MOUSE_OPACITY_OPAQUE
	item_flags |= IN_INVENTORY

	if(!initial && !(item_flags & ABSTRACT))
		if(!user.is_general_slot(slot))
			play_equip_sound()
		else if(slot & ITEM_SLOT_POCKETS)
			playsound(src, 'sound/items/handling/equip/generic_equip3.ogg', EQUIP_SOUND_VOLUME, channel = CHANNEL_INTERACTION_SOUNDS, ignore_walls = FALSE)
		else if(slot & ITEM_SLOT_HANDS)
			play_pickup_sound()

	user.update_equipment_speed_mods()
	SEND_SIGNAL(src, COMSIG_ITEM_EQUIPPED, user, slot)
	SEND_SIGNAL(user, COMSIG_MOB_EQUIPPED_ITEM, src, slot)
	return TRUE

/// Gives one of our item actions to a mob, when equipped to a certain slot
/obj/item/proc/give_item_action(datum/action/action, mob/to_who, slot)
	// Some items only give their actions buttons when in a specific slot.
	if(!item_action_slot_check(slot, to_who, action) || SEND_SIGNAL(src, COMSIG_ITEM_UI_ACTION_SLOT_CHECKED, to_who, action, slot) & COMPONENT_ITEM_ACTION_SLOT_INVALID)
		// There is a chance we still have our item action currently,
		// and are moving it from a "valid slot" to an "invalid slot".
		// So call Remove() here regardless, even if excessive.
		action.Remove(to_who)
		return

	action.Grant(to_who)


/**
 * Some items only give their actions buttons when in a specific slot.
 */
/obj/item/proc/item_action_slot_check(slot, mob/user, datum/action/action)
	//these aren't true slots, so avoid granting actions there
	if(slot & (ITEM_SLOT_BACKPACK|ITEM_SLOT_LEGCUFFED|ITEM_SLOT_HANDCUFFED))
		return FALSE
	return TRUE

/**
 * Returns `TRUE` if the item is equipped by a mob, `FALSE` otherwise.
 * This might need some error trapping, not sure if get_equipped_items() is safe for non-human mobs.
 */
/obj/item/proc/is_equipped(include_flags = NONE)
	if(!ismob(loc))
		return FALSE

	var/mob/M = loc
	if(src in M.get_equipped_items(include_flags))
		return TRUE
	else
		return FALSE

/**
 * This proc is called whenever mob's client presses 'drop_held_object' hotkey
 * Not for robots since they have their own key in [keybindinds/robot.dm]
 * You can easily overriride it for different behavior on other items.
 */
/obj/item/proc/run_drop_held_item(mob/user)
	user.drop_from_active_hand()

/**
* Puts item into best inventory slot.
* If all slots are filled, item attempts to move in storage: container in offhand, belt, backpack.
* Proc is a real action after mob's client quick_equip hotkey is pressed. You can override it for diferent behavior.
*
* Arguments:
* * 'force' - set to `TRUE` if you want to ignore equip delay and clothing obscuration.
* * 'drop_on_fail' - set to `TRUE` if item should be dropped on equip fail.
* * 'qdel_on_fail' - set to `TRUE` if item should be deleted on equip fail.
* * 'silent' - set to `TRUE` if you want no warning messages on fail.
*/
/obj/item/proc/equip_to_best_slot(mob/user, force = FALSE, drop_on_fail = FALSE, qdel_on_fail = FALSE, silent = FALSE)

	if(user.equip_to_appropriate_slot(src, force, silent = TRUE))
		return TRUE

	if(equip_delay_self > 0)
		if(!silent)
			to_chat(user, span_warning("Вы должны экипировать [declent_ru(ACCUSATIVE)] вручную!"))
		return FALSE

	//If storage is active - insert there
	if(user.s_active && user.s_active.can_be_inserted(src, TRUE))
		user.s_active.handle_item_insertion(src)
		return TRUE

	//Checking for storage item in offhand, then belt, then backpack
	var/list/possible = list( \
		user.get_inactive_hand(), \
		user.get_item_by_slot(ITEM_SLOT_BELT), \
		user.get_item_by_slot(ITEM_SLOT_BACK) \
	)

	for(var/obj/item/storage/container in possible)
		if(!container)
			continue
		if(container.can_be_inserted(src, TRUE))
			return container.handle_item_insertion(src)

	for(var/obj/item/mod/control/control in possible)
		if(control.can_be_inserted(src, TRUE))
			return control.handle_item_insertion(src)

	if(drop_on_fail)
		if(src in user.get_equipped_items(INCLUDE_POCKETS | INCLUDE_HELD))
			user.drop_item_ground(src)
		else
			forceMove(drop_location())

	else if(qdel_on_fail)
		if(src in user.get_equipped_items(INCLUDE_POCKETS | INCLUDE_HELD))
			user.temporarily_remove_item_from_inventory(src, force = TRUE)
		qdel(src)

	if(!silent)
		to_chat(user, span_warning("Вы не можете надеть [declent_ru(ACCUSATIVE)]!"))

	return FALSE

/**
 * Additional can equip checks when equipping is done by the user, and not by the code: [/mob/verb/quick_equip]
 */
/obj/item/proc/user_can_equip(mob/user, silent = FALSE)
	// if an item is already on user you cannot reequip it anywhere if it has NODROP trait
	if(loc == user && HAS_TRAIT(src, TRAIT_NODROP))
		if(!silent)
			to_chat(user, span_warning("Неведомая сила не позволяет Вам надеть [declent_ru(ACCUSATIVE)]."))
		return FALSE
	return TRUE

/**
 * Mob 'M' is attempting to equip this item into the slot passed through as 'slot'. Return `TRUE` if it can do this and `FALSE` if it can't.
 * IF this is being done by a mob other than M, it will include the mob equipper, who is trying to equip the item to mob M. equipper will be null otherwise.
 * If you are making custom procs but would like to retain partial or complete functionality of this one, include a 'return ..()' to where you want this to happen.
 *
 * Arguments:
 * * 'disable_warning' set to `TRUE` if you wish no text outputs
 * * 'slot' is the slot we are trying to equip to
 * * 'bypass_equip_delay_self' for whether we want to bypass the equip delay
 * * 'bypass_obscured' for whether we want to ignore clothing obscuration
 * * 'bypass_incapacitated' wheter we are ignoring user's incapacitated status (uded only for hands currently)
 */
/obj/item/proc/mob_can_equip(mob/M, slot, disable_warning = FALSE, bypass_equip_delay_self = FALSE, bypass_obscured = FALSE, bypass_incapacitated = FALSE)
	return M.can_equip(src, slot, disable_warning, bypass_equip_delay_self, bypass_obscured, bypass_incapacitated)

GAME_VERB_SRC(/obj/item, verb_pickup, oview(1), "Pick up", VERB_CATEGORY_HIDDEN)

	if(usr.incapacitated || !isturf(loc) || !Adjacent(usr))
		return
	if(!iscarbon(usr))
		to_chat(usr, span_warning("Вы не можете поднимать предметы!"))
		return
	usr.UnarmedAttack(src)

/**
 * This proc is executed when someone clicks the on-screen UI button.
 * The default action is attack_self().
 * Checks before we get to here are: mob is alive, mob is not restrained, paralyzed, asleep, resting, laying, item is on the mob.
 */
/obj/item/proc/ui_action_click(mob/user, datum/action/action, leftclick = TRUE)
	if(SEND_SIGNAL(src, COMSIG_ITEM_UI_ACTION_CLICK, user, action, leftclick) & COMPONENT_ACTION_HANDLED)
		return
	attack_self(user)

/**
 * This proc determines if and at what% an object will reflect energy projectiles if it's in l_hand,r_hand or wear_suit
 */
/obj/item/proc/IsReflect(def_zone)
	return REFLECT_NOTHING

/obj/item/proc/get_loc_turf()
	var/atom/L = loc
	while(L && !isturf(L))
		L = L.loc
	return loc

/obj/item/proc/eyestab(mob/living/carbon/human/target, mob/living/user)
	. = ATTACK_CHAIN_PROCEED

	if(isalien(target) || isslime(target))//Aliens don't have eyes. slimes also don't have eyes!
		to_chat(user, span_warning("Вы не можете найти глаз у этого существа!"))
		return .

	var/target_is_human = ishuman(target)

	if(target_is_human && \
		(target.head && target.head.flags_cover & HEADCOVERSEYES) || \
		(target.wear_mask && target.wear_mask.flags_cover & MASKCOVERSEYES) || \
		(target.glasses && target.glasses.flags_cover & GLASSESCOVERSEYES))
		// you can't stab someone in the eyes wearing a mask!
		to_chat(user, span_danger("Сначала нужно снять маску/шлем/очки!"))
		return .

	. |= ATTACK_CHAIN_SUCCESS

	if(!iscarbon(user))
		target.LAssailant = null
	else
		target.LAssailant = WEAKREF(user)

	add_fingerprint(user)
	playsound(loc, hitsound, 30, TRUE, -1)
	user.do_attack_animation(target)

	if(target != user)
		target.visible_message(
			span_danger("[user] вонза[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] в глаз [target]!"),
			span_userdanger("[user] вонзает [declent_ru(ACCUSATIVE)] вам в глаз!"),
		)
	else
		user.visible_message(
			span_danger("[user] вонза[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] себе в глаза!"),
			span_userdanger("Вы вонзаете [declent_ru(ACCUSATIVE)] себе в глаза!"),
		)

	add_attack_logs(user, target, "Eye-stabbed with [src] ([uppertext(user.a_intent)])")

	if(target_is_human)
		var/obj/item/organ/internal/eyes/eyes = target.get_int_organ(/obj/item/organ/internal/eyes)
		if(!eyes) // should still get stabbed in the head
			target.apply_damage(rand(10, 14), def_zone = BODY_ZONE_HEAD)
			return .

		eyes.internal_receive_damage(rand(3, 4), silent = TRUE)

		if(eyes.damage >= eyes.min_bruised_damage)
			if(target.stat != DEAD && !eyes.is_robotic())	//robot eyes bleeding might be a bit silly
				to_chat(target, span_danger("Из ваших глаз начинает хлестать кровь!"))
			if(prob(50))
				if(target.stat != DEAD)
					to_chat(target, span_danger("Вы роняете предметы и хватаетесь за глаза!"))
				target.AdjustEyeBlurry(20 SECONDS)
				target.Paralyse(2 SECONDS)
			if(eyes.damage >= eyes.min_broken_damage && target.stat != DEAD)
				to_chat(target, span_danger("Вы слепнете!"))

		target.apply_damage(7, def_zone = BODY_ZONE_HEAD)
		target.AdjustEyeBlurry(rand(6 SECONDS, 8 SECONDS))

	else
		target.apply_damage(7)

/obj/item/singularity_pull(atom/singularity, current_size)
	..()
	if(current_size >= STAGE_FOUR)
		throw_at(singularity, 14, 3, spin = 0)
	else
		return

/obj/item/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(QDELETED(hit_atom))
		return

	var/signal_result = SEND_SIGNAL(src, COMSIG_MOVABLE_IMPACT, hit_atom, throwingdatum)
	if(signal_result & COMPONENT_MOVABLE_IMPACT_NEVERMIND)
		return

	var/itempush = TRUE
	if(w_class < WEIGHT_CLASS_BULKY)
		itempush = FALSE // too light to push anything

	var/volume = get_volume_by_throwforce_and_or_w_class()
	var/impact_throwforce = throwforce

	. = hit_atom.hitby(src, FALSE, itempush, throwingdatum = throwingdatum)

	if(isliving(hit_atom)) //Living mobs handle hit sounds differently.
		var/mob/living/living = hit_atom
		var/item_catched = FALSE
		if(. && living.is_in_hands(src))
			item_catched = TRUE

		if(get_temperature() && !item_catched)
			living.IgniteMob()

		if(impact_throwforce > 0 && !item_catched)
			mob_throw_hit_sound_chain(living, volume)
		else
			playsound(living, 'sound/weapons/throwtap.ogg', volume, TRUE, -1)

	else
		throw_drop_sound_chain(YEET_SOUND_VOLUME)

/obj/item/throw_at(atom/target, range, speed, mob/thrower, spin = TRUE, diagonals_first = FALSE, datum/callback/callback, force, dodgeable)
	thrownby = thrower?.UID()
	callback = CALLBACK(src, PROC_REF(after_throw), callback) //replace their callback with our own
	. = ..(target, range, speed, thrower, spin, diagonals_first, callback, force, dodgeable)

/obj/item/proc/after_throw(datum/callback/callback)
	if(callback) //call the original callback
		. = callback.Invoke()
	throw_speed = initial(throw_speed) //explosions change this.
	item_flags &= ~IN_INVENTORY

/obj/item/proc/pwr_drain()
	return FALSE // Process Kill

/// please use this if you're going to snowflake an item out of a obj/item/storage
/obj/item/proc/remove_item_from_storage(atom/newLoc)
	if(!newLoc)
		return FALSE
	if(isstorage(loc))
		var/obj/item/storage/S = loc
		S.remove_from_storage(src,newLoc)
		return TRUE
	return FALSE

/// Returns an effectiveness of an item as a crunch, which allow mobs to stand if they are missing a leg/foot?
/obj/item/proc/is_crutch()
	return 0

// Return true if you don't want regular throw handling
/obj/item/proc/override_throw(mob/user, atom/target)
	return FALSE

/obj/item/hitby(atom/movable/AM, skipcatch, hitpush, blocked, datum/thrownthing/throwingdatum)
	return SEND_SIGNAL(src, COMSIG_ATOM_HITBY, AM, skipcatch, hitpush, blocked, throwingdatum)

/obj/item/attack_animal(mob/living/simple_animal/M)
	if(!(obj_flags & IGNORE_HITS))
		return ..()
	return FALSE

/obj/item/attack_basic_mob(mob/living/basic/user)
	if(obj_flags & IGNORE_HITS)
		return ..()
	return FALSE

/obj/item/mech_melee_attack(obj/mecha/mech)
	return FALSE

/obj/item/proc/openTip(location, control, params, user)
	openToolTip(user, src, params, title = name, content = "[desc]", theme = "")

/obj/item/MouseEntered(location, control, params)
	. = ..()
	if(item_flags & (IN_INVENTORY|IN_STORAGE))
		var/mob/user = usr
		if(!(user.client.prefs.toggles2 & PREFTOGGLE_2_HIDE_ITEM_TOOLTIPS))
			tip_timer = addtimer(CALLBACK(src, PROC_REF(openTip), location, control, params, user), 0.8 SECONDS, TIMER_STOPPABLE)

		if(QDELETED(src))
			return

		if(!(user.client.prefs.toggles2 & PREFTOGGLE_2_SEE_ITEM_OUTLINES))
			return

		var/mob/living/living_user = user
		if(istype(living_user) && living_user.incapacitated)
			apply_outline(living_user, COLOR_RED_GRAY) //if they're dead or handcuffed, let's show the outline as red to indicate that they can't interact with that right now
		else
			apply_outline(living_user) //if the player's alive and well we send the command with no color set, so it uses the theme's color

/obj/item/MouseExited()
	deltimer(tip_timer) //delete any in-progress timer if the mouse is moved off the item before it finishes
	closeToolTip(usr)
	remove_outline()

/obj/item/mouse_drop_receive(atom/dropping, mob/user, params)
	if(!user || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || src == dropping)
		return

	if(loc && dropping.loc == loc && isstorage(loc) && loc.Adjacent(user)) // Are we trying to swap two items in the storage?
		var/obj/item/storage/S = loc
		S.swap_items(src, dropping, user)
		return
	remove_outline() //get rid of the hover effect in case the mouse exit isn't called if someone drags and drops an item and somthing goes wrong

/obj/item/proc/apply_outline(mob/user, outline_color = null)
	if(!(item_flags & (IN_INVENTORY|IN_STORAGE)) || QDELETED(src) || isobserver(user)) //cancel if the item isn't in an inventory, is being deleted, or if the person hovering is a ghost (so that people spectating you don't randomly make your items glow)
		return
	var/theme = user.client.prefs.UI_style
	if(!outline_color) //if we weren't provided with a color, take the theme's color
		switch(theme) //yeah it kinda has to be this way
			if(UI_THEME_MIDNIGHT)
				outline_color = COLOR_THEME_MIDNIGHT
			if(UI_THEME_PLASMAFIRE)
				outline_color = COLOR_THEME_PLASMAFIRE
			if(UI_THEME_RETRO)
				outline_color = COLOR_THEME_RETRO //just as garish as the rest of this theme
			if(UI_THEME_SLIMECORE)
				outline_color = COLOR_THEME_SLIMECORE
			if(UI_THEME_OPERATIVE)
				outline_color = COLOR_THEME_OPERATIVE
			if(UI_THEME_CLOCKWORK)
				outline_color = COLOR_THEME_CLOCKWORK //if you want free gbp go fix the fact that clockwork's tooltip css is glass'
			if(UI_THEME_GLASS)
				outline_color = COLOR_THEME_GLASS
			else //this should never happen, hopefully
				outline_color = COLOR_WHITE
	if(color)
		outline_color = COLOR_WHITE //if the item is recolored then the outline will be too, let's make the outline white so it becomes the same color instead of some ugly mix of the theme and the tint
	if(outline_filter)
		filters -= outline_filter
	outline_filter = filter(type = "outline", size = 1, color = outline_color)
	filters += outline_filter

/obj/item/proc/remove_outline()
	if(outline_filter)
		filters -= outline_filter
		outline_filter = null

// Returns a numeric value for sorting items used as parts in machines, so they can be replaced by the rped
/obj/item/proc/get_part_rating()
	return 0

/obj/item/proc/update_equipped_item(update_buttons = TRUE, update_speedmods = TRUE)
	if(!ismob(loc) || QDELETED(src) || QDELETED(loc))
		return

	var/mob/owner = loc
	var/slot = owner.get_slot_by_item(src)

	switch(slot)
		if(ITEM_SLOT_CLOTH_OUTER)
			owner.wear_suit_update(src)
		if(ITEM_SLOT_CLOTH_INNER)
			owner.update_worn_undersuit()
		if(ITEM_SLOT_GLOVES)
			owner.update_worn_gloves()
		if(ITEM_SLOT_NECK)
			owner.update_worn_neck()
		if(ITEM_SLOT_EYES)
			owner.wear_glasses_update(src)
		if(ITEM_SLOT_HEAD)
			owner.update_head(src)
		if(ITEM_SLOT_EAR_LEFT, ITEM_SLOT_EAR_RIGHT)
			owner.update_worn_ears()
		if(ITEM_SLOT_FEET)
			owner.update_worn_shoes()
		if(ITEM_SLOT_BELT)
			owner.update_worn_belt()
		if(ITEM_SLOT_MASK)
			owner.wear_mask_update(src)
		if(ITEM_SLOT_ID)
			if(ishuman(owner))
				var/mob/living/carbon/human/h_owner = owner
				h_owner.update_hud_set()
			owner.update_worn_id()
		if(ITEM_SLOT_PDA)
			owner.update_worn_pda()
		if(ITEM_SLOT_POCKET_LEFT, ITEM_SLOT_POCKET_RIGHT)
			owner.update_pockets()
		if(ITEM_SLOT_SUITSTORE)
			owner.update_suit_storage()
		if(ITEM_SLOT_BACK)
			owner.update_worn_back()
		if(ITEM_SLOT_HAND_LEFT, ITEM_SLOT_HAND_RIGHT)
			owner.update_held_items()
		if(ITEM_SLOT_HANDCUFFED)
			owner.update_worn_handcuffs()
		if(ITEM_SLOT_LEGCUFFED)
			owner.update_worn_legcuffs()

	if(update_speedmods)
		owner.update_equipment_speed_mods()

	if(update_buttons)
		for(var/datum/action/action as anything in actions)
			action.UpdateButtonIcon()

/obj/item/proc/update_materials_coeff(new_coeff)
	if(new_coeff <= 1)
		materials_coeff = new_coeff
	else
		materials_coeff = 1 / new_coeff
	for(var/material in materials)
		materials[material] *= materials_coeff

/obj/item/proc/deplete_spell()
	enchant_type = NO_SPELL
	var/enchant_action = locate(/datum/action/item_action/activate/enchant) in actions
	if(enchant_action)
		qdel(enchant_action)
	update_icon()

/obj/item/proc/add_enchant()
	return

/obj/item/update_atom_colour()
	. = ..()
	update_equipped_item()

/// Sets the worn sprite sheet for one slot. `onmob_sheets` starts as the list shared by every item of the type, so it is
/// copied before this item's first change.
/obj/item/proc/set_onmob_sheet(slot, sheet)
	if(!owned_onmob_sheets || onmob_sheets != owned_onmob_sheets)
		owned_onmob_sheets = LAZYCOPY(onmob_sheets)
		onmob_sheets = owned_onmob_sheets
	owned_onmob_sheets[slot] = sheet

/// Checks if this atom uses the GAS system and if so updates the worn and inhand icons
/obj/item/update_greyscale()
	. = ..()
	if(!greyscale_colors)
		return
	if(greyscale_config_worn)
		for(var/config in greyscale_config_worn)
			set_onmob_sheet(config, SSgreyscale.get_colored_icon_by_type(greyscale_config_worn[config], greyscale_colors))
	if(greyscale_config_worn_species)
		for(var/config in greyscale_config_worn_species)
			sprite_sheets[config] = SSgreyscale.get_colored_icon_by_type(greyscale_config_worn_species[config], greyscale_colors)
	if(greyscale_config_inhand_left)
		lefthand_file = SSgreyscale.get_colored_icon_by_type(greyscale_config_inhand_left, greyscale_colors)
	if(greyscale_config_inhand_right)
		righthand_file = SSgreyscale.get_colored_icon_by_type(greyscale_config_inhand_right, greyscale_colors)
	if(greyscale_config_belt)
		colored_belt_appearance = SSgreyscale.get_colored_icon_by_type(greyscale_config_belt, greyscale_colors)
	return

/obj/item/proc/add_tape()
	return

/obj/item/proc/remove_tape()
	return

/*
/obj/item/doMove(atom/destination)
	if(!ismob(loc))
		return ..()

	var/mob/user = loc
	user.drop_item_ground(src, force = TRUE)
	return ..()
*/

/**
 * Simple helper we need to call before putting any item in hands, to allow fancy animation.
 * Item will be forceMoved() to turf below its holder.
 */
/obj/item/proc/forceMove_turf()
	var/turf/newloc = get_turf(src)
	if(!newloc)
		CRASH("Item holder is not in turf contents.")
	forceMove(newloc)

/**
 * Proc that checks if item is on user
 */
/obj/item/proc/is_on_user(mob/living/user)
	return user = get(src, /mob/living)

/obj/item/proc/do_pickup_animation(atom/target)
	if(!CONFIG_GET(flag/item_animations_enabled))
		return

	if(!isturf(loc) || !target)
		return

	if(get_turf(src) == get_turf(target))	// No need for pickup animation if item is on user or on the same turf
		return

	SEND_SIGNAL(src, COMSIG_ITEM_BEFORE_PICKUP_ANIMATION)
	var/image/transfer_animation = image(icon = src, layer = ABOVE_MOB_LAYER)
	SET_PLANE(transfer_animation, GAME_PLANE, loc)
	transfer_animation.transform.Scale(0.75)
	transfer_animation.appearance_flags = APPEARANCE_UI_IGNORE_ALPHA

	var/target_x = target.pixel_x
	var/target_y = target.pixel_y
	var/direction = get_dir(get_turf(src), target)

	if(direction & NORTH)
		target_y += 32
	else if(direction & SOUTH)
		target_y -= 32
	if(direction & EAST)
		target_x += 32
	else if(direction & WEST)
		target_x -= 32
	if(!direction)
		target_y += 10
		transfer_animation.pixel_w += 6 * (prob(50) ? 1 : -1)

	var/atom/movable/flick_visual/pickup = src.loc.flick_overlay_view(transfer_animation, 0.4 SECONDS)
	var/matrix/animation_matrix = new(pickup.transform)
	animation_matrix.Turn(pick(-30, 30))
	animation_matrix.Scale(0.65)

	animate(pickup, alpha = 175, pixel_x = target_x, pixel_y = target_y, time = 0.3 SECONDS, transform = animation_matrix, easing = CUBIC_EASING)
	animate(alpha = 0, transform = matrix().Scale(0.7), time = 0.1 SECONDS)

/obj/item/proc/do_drop_animation(atom/moving_from)

	if(!CONFIG_GET(flag/item_animations_enabled))
		return

	if(!isturf(loc) || !istype(moving_from))
		return

	SEND_SIGNAL(src, COMSIG_ITEM_BEFORE_DROP_ANIMATION)
	var/from_x = moving_from.pixel_x
	var/from_y = moving_from.pixel_y
	var/direction = get_dir(moving_from, get_turf(src))

	if(direction & NORTH)
		from_y -= 32
	else if(direction & SOUTH)
		from_y += 32
	if(direction & EAST)
		from_x -= 32
	else if(direction & WEST)
		from_x += 32
	if(!direction)
		from_y += 10
		from_x += 6 * (prob(50) ? 1 : -1) //6 to the right or left, helps break up the straight upward move

	//We're moving from these chords to our current ones
	var/old_x = pixel_x
	var/old_y = pixel_y
	var/old_alpha = alpha
	var/matrix/old_transform = transform
	var/matrix/animation_matrix = new(old_transform)
	animation_matrix.Turn(pick(-30, 30))
	animation_matrix.Scale(0.7) // Shrink to start, end up normal sized

	pixel_x = from_x
	pixel_y = from_y
	alpha = 0
	transform = animation_matrix

	SEND_SIGNAL(src, COMSIG_ATOM_TEMPORARY_ANIMATION_START, 3)
	// This is instant on byond's end, but to our clients this looks like a quick drop
	animate(src, alpha = old_alpha, pixel_x = old_x, pixel_y = old_y, transform = old_transform, time = 3, easing = CUBIC_EASING)

/// Default item sharpening effect.
/// Return `FALSE` to stop sharpening.
/obj/item/proc/sharpen_act(obj/item/whetstone/whetstone, mob/user)
	desc = "[initial(desc)] [span_boldwarning("[whetstone.prefix]!")]"
	force = clamp(force + whetstone.increment, 0, whetstone.max)
	throwforce = clamp(throwforce + whetstone.increment, 0, whetstone.max)
	set_sharpness(TRUE)
	return TRUE

/// Called on [/datum/element/openspace_item_click_handler/proc/on_afterattack]. Check the relative file for information.
/obj/item/proc/handle_openspace_click(turf/target, mob/user, list/modifiers)
	stack_trace("Undefined handle_openspace_click() behaviour. Ascertain the openspace_item_click_handler element has been attached to the right item and that its proc override doesn't call parent.")

/obj/item/hit_by_thrown_mob(mob/living/throwned_mob, datum/thrownthing/throwingdatum, damage, mob_hurt, self_hurt)
	return

/// Conditional proc that allows ventcrawling with an item, if it has trait TRAIT_VENTCRAWLER_ITEM_BASED.
/obj/item/proc/used_for_ventcrawling(mob/living/user, provide_feedback = TRUE)
	return FALSE

/obj/item/proc/canStrip(mob/stripper, mob/owner)
	SHOULD_CALL_PARENT(TRUE)
	SHOULD_BE_PURE(TRUE)
	return !HAS_TRAIT(src, TRAIT_NODROP) && !(item_flags & ABSTRACT)

/// Called by the carbon throw_item() proc. Returns null if the item negates the throw, or a reference to the thing to suffer the throw else.
/obj/item/proc/on_thrown(mob/living/carbon/user, atom/target)
	if((item_flags & ABSTRACT) || HAS_TRAIT(src, TRAIT_NODROP))
		return
	user.drop_item_ground(src, silent = TRUE)
	if(throwforce && HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(src, span_notice("Вы осторожно опускаете [declent_ru(ACCUSATIVE)] на землю."))
		return
	return src

/obj/item/proc/scatter_item()
	if(!pixel_x && !pixel_y)
		pixel_x = rand(-ground_offset_x, ground_offset_x)
		pixel_y = rand(-ground_offset_y, ground_offset_y)

/**
 * Global item proc for all of your unique item skin needs. Works with any
 * item, and will change the skin to whatever you specify here. You can also
 * manually override the icon with a unique skin if wanted, for the outlier
 * cases. Override_icon_state should be a list. Generally requires NO_GAMEMODE_SKIN
 * to not be set for changes to be applied.
 *
 * Returns whether changes were applied.
 */
/obj/item/proc/select_skin(new_skin)
	return

/obj/item/proc/get_final_force(mob/attacker)
	var/delta = 0
	var/list/deltas = list()
	SEND_SIGNAL(attacker, COMSIG_GET_MELEE_DAMAGE_DELTAS, deltas, src)
	for(var/addition in deltas)
		delta += addition

	var/final_force = force + delta
	if(!HAS_TRAIT(attacker, TRAIT_MELEE_WEAPON))
		return final_force

	CALCULATE_SKILL_MOD(attacker, MELEE_DAMAGE_MOD, skill_mod)
	return final_force * skill_mod

/// Returns the icon used for overlaying the object on a belt
/obj/item/proc/get_belt_overlay()
	var/icon_state_to_use = belt_icon || icon_state
	if(colored_belt_appearance)
		return mutable_appearance(colored_belt_appearance, icon_state_to_use)
	return mutable_appearance('icons/obj/clothing/belt_overlays.dmi', icon_state_to_use)

/// Returns the sharpness of src. If you want to get the sharpness of an item use this.
/obj/item/proc/get_sharpness()
	return sharp//ness

/// If an object can successfully be used as a fire starter it will return a message
/obj/item/proc/ignition_effect(atom/target, mob/user)
	if(get_temperature() >= FIRE_MINIMUM_TEMPERATURE_TO_EXIST)
		return span_notice("[user] lights [target] with [src].")

///Returns the temperature of src. If you want to know if an item is hot use this proc.
/obj/item/proc/get_temperature()
	if(resistance_flags & ON_FIRE)
		return max(heat, BURNING_ITEM_MINIMUM_TEMPERATURE)
	return heat

/**
 * Updates all action buttons associated with this item
 *
 * Arguments:
 * * update_flags - Which flags of the action should we update
 * * force - Force buttons update even if the given button icon state has not changed
 */
/obj/item/proc/update_item_action_buttons(update_flags = ALL, force = FALSE)
	for(var/datum/action/current_action as anything in actions)
		current_action.build_all_button_icons(update_flags, force)

/// What item does if activated when attached to tripwire
/obj/item/proc/on_tripwire_trigger(obj/item/tripwire/base, mob/user)
	SIGNAL_HANDLER
	return

/obj/item/vv_get_header()
	. = ..()
	. += {"
		<br><font size='1'>
			DAMTYPE: <font size='1'><a href='byond://?_src_=vars;[HrefToken()];item_to_tweak=[UID_of(src)];var_tweak=damtype' id='damtype'>[uppertext(damtype)]</a>
			FORCE: <font size='1'><a href='byond://?_src_=vars;[HrefToken()];item_to_tweak=[UID_of(src)];var_tweak=force' id='force'>[force]</a>
		</font>
	"}

/// Common proc used by painting tools like spraycans and palettes that can access the entire 24 bits color space.
/obj/item/proc/pick_painting_tool_color(mob/user, default_color)
	var/chosen_color = tgui_input_color(user, "Pick new color", "[src]", default_color)
	if(!chosen_color || QDELETED(src) || IS_DEAD_OR_INCAP(user) || !user.is_in_hands(src))
		return
	set_painting_tool_color(chosen_color)

/obj/item/proc/set_painting_tool_color(chosen_color)
	SEND_SIGNAL(src, COMSIG_PAINTING_TOOL_SET_COLOR, chosen_color)

// Update icons if this is being carried by a mob
/obj/item/wash_tg(clean_types)
	. = ..()

	if((clean_types & CLEAN_TYPE_BLOOD) && initial(icon) && initial(icon_state))
		if(remove_filter("blood_splatter"))
			. |= COMPONENT_CLEANED

	if(!.) // we don't need mob updates when the item was already clean
		return

	if(ismob(loc))
		var/mob/mob_loc = loc
		mob_loc.update_clothing(slot_flags)

/obj/item/proc/on_human_ebedded(/mob/living/carbon/human/our_target)
	return

/// Checks if this container is valid for use with chemistry machinery.
/obj/item/proc/is_chem_container()
	return FALSE
