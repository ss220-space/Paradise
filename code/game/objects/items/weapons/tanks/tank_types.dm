/* Types of tanks!
 * Contains:
 *		Oxygen
 *		Anesthetic
 *		Air
 *		Plasma
 *		Emergency Oxygen
 *		Generic
 */

/*
 * Oxygen
 */
/obj/item/tank/internals/oxygen
	name = "oxygen tank"
	desc = "Синий баллон кислорода."
	icon_state = "oxygen"
	tank_holder_icon_state = "holder_oxygen"
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
	force = 10
	dog_fashion = /datum/dog_fashion/back

/// Returns the six default Russian case forms.
/obj/item/tank/internals/oxygen/get_ru_names()
	return alist(
		NOMINATIVE = "баллон кислорода",
		GENITIVE = "баллона кислорода",
		DATIVE = "баллону кислорода",
		ACCUSATIVE = "баллон кислорода",
		INSTRUMENTAL = "баллоном кислорода",
		PREPOSITIONAL = "баллоне кислорода",
	)

/obj/item/tank/internals/oxygen/populate_gas()
	air_contents.set_gas(/datum/gas/oxygen, (6 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/oxygen/yellow
	desc = "A tank of oxygen, this one is yellow."
	icon_state = "oxygen_f"
	tank_holder_icon_state = "holder_oxygen_f"
	dog_fashion = null

/obj/item/tank/internals/oxygen/red
	desc = "A tank of oxygen, this one is red."
	icon_state = "oxygen_fr"
	tank_holder_icon_state = "holder_oxygen_fr"
	dog_fashion = null

/obj/item/tank/internals/oxygen/empty/populate_gas()
	return
/*
 * Anesthetic
 */

/obj/item/tank/internals/anesthetic
	name = "anesthetic tank"
	desc = "Баллон со смесью закиси азота и кислорода."
	icon_state = "anesthetic"
	item_state = "an_tank"
	tank_holder_icon_state = "holder_anesthetic"
	force = 10

/// Returns the six default Russian case forms.
/obj/item/tank/internals/anesthetic/get_ru_names()
	return alist(
		NOMINATIVE = "баллон для анестезии",
		GENITIVE = "баллона для анестезии",
		DATIVE = "баллону для анестезии",
		ACCUSATIVE = "баллон для анестезии",
		INSTRUMENTAL = "баллоном для анестезии",
		PREPOSITIONAL = "баллоне для анестезии",
	)

/obj/item/tank/internals/anesthetic/populate_gas()
	air_contents.set_gas(/datum/gas/oxygen, (3 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C) * O2STANDARD)
	air_contents.set_gas(/datum/gas/nitrous_oxide, (3 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C) * N2STANDARD)

/*
 * Plasma
 */

/obj/item/tank/internals/plasma
	name = "plasma tank"
	desc = "Содержит опасную плазму. Не вдыхать. Внимание: чрезвычайно огнеопасно."
	icon_state = "plasma"
	tank_holder_icon_state = null
	slot_flags = NONE	//they have no straps!

/// Returns the six default Russian case forms.
/obj/item/tank/internals/plasma/get_ru_names()
	return alist(
		NOMINATIVE = "баллон плазмы",
		GENITIVE = "баллона плазмы",
		DATIVE = "баллону плазмы",
		ACCUSATIVE = "баллон плазмы",
		INSTRUMENTAL = "баллоном плазмы",
		PREPOSITIONAL = "баллоне плазмы",
	)

/obj/item/tank/internals/plasma/populate_gas()
	air_contents.set_gas(/datum/gas/plasma, (3 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/plasma/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/flamethrower))
		add_fingerprint(user)
		var/obj/item/flamethrower/flamethrower = I
		if(loc == user && !user.can_unEquip(src))
			return ATTACK_CHAIN_PROCEED
		if(flamethrower.ptank)
			flamethrower.ptank.forceMove_turf()
			to_chat(user, span_notice("You swap the plasma tank in [flamethrower]."))
		else
			to_chat(user, span_notice("You have installed new plasma tank in [flamethrower]."))
		if(loc == user)
			user.temporarily_remove_item_from_inventory(src)
		forceMove(flamethrower)
		master = flamethrower
		flamethrower.ptank = src
		flamethrower.update_icon()
		return ATTACK_CHAIN_PROCEED_SUCCESS|ATTACK_CHAIN_NO_AFTERATTACK
	return ..()

/obj/item/tank/internals/plasma/full/populate_gas()
	air_contents.set_gas(/datum/gas/plasma, (10 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/plasma/empty/populate_gas()
	return
/*
 * Plasmaman Plasma Tank
 */
/obj/item/tank/internals/plasmaman
	name = "plasma internals tank"
	desc = "A tank of plasma gas designed specifically for use as internals, particularly for plasma-based lifeforms. If you're not a Plasmaman, you probably shouldn't use this."
	icon_state = "plasma_fr"
	item_state = "plasma_fr"
	tank_holder_icon_state = null
	force = 10
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE

/obj/item/tank/internals/plasmaman/populate_gas()
	air_contents.set_gas(/datum/gas/plasma, (3 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/plasmaman/full/populate_gas()
	air_contents.set_gas(/datum/gas/plasma, (10 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/plasmaman/belt
	icon_state = "plasmaman_tank_belt"
	item_state = "plasmaman_tank_belt"
	tank_holder_icon_state = null
	slot_flags = ITEM_SLOT_BELT
	force = 5
	volume = 35
	w_class = WEIGHT_CLASS_SMALL

/obj/item/tank/internals/plasmaman/belt/full/populate_gas()
	air_contents.set_gas(/datum/gas/plasma, (10 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/plasmaman/belt/empty/populate_gas()
	return

/obj/item/tank/internals/emergency_oxygen/plasma
	name = "emergency plasma tank"
	desc = "An emergency tank designed specifically for Plasmamen."
	icon_state = "emergency_p"

/obj/item/tank/internals/emergency_oxygen/plasma/populate_gas()
	air_contents.set_gas(/datum/gas/plasma, (10 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/*
 * Emergency Oxygen
 */
/obj/item/tank/internals/emergency_oxygen
	name = "emergency oxygen tank"
	desc = "Used for emergencies. Contains very little oxygen, so try to conserve it until you actually need it."
	icon_state = "emergency"
	tank_holder_icon_state = "holder_emergency"
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL
	force = 4
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
	volume = 3 //Tiny. Real life equivalents only have 21 breaths of oxygen in them. They're EMERGENCY tanks anyway -errorage (dangercon 2011)

/obj/item/tank/internals/emergency_oxygen/populate_gas()
	air_contents.set_gas(/datum/gas/oxygen, (10 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/emergency_oxygen/empty/populate_gas()
	return

/obj/item/tank/internals/emergency_oxygen/engi
	name = "extended-capacity emergency oxygen tank"
	icon_state = "emergency_engi"
	tank_holder_icon_state = "holder_emergency_engi"
	volume = 6 // should last 24 minutes if full

/obj/item/tank/internals/emergency_oxygen/engi/empty/populate_gas()
	return

/obj/item/tank/internals/emergency_oxygen/engi/syndi
	name = "suspicious emergency oxygen tank"
	icon_state = "emergency_syndi"
	desc = "A dark emergency oxygen tank. The label on the back reads \"Original Oxygen Tank Design, Do Not Steal.\""

/obj/item/tank/internals/emergency_oxygen/engi/sec
	name = "security extended-capacity emergency oxygen tank"
	icon_state = "emergency_sec"
	desc = "A black-red emergency oxygen tank. Used by corporate security departments."

/obj/item/tank/internals/emergency_oxygen/double
	name = "double emergency oxygen tank"
	desc = "Сдвоенный баллон с запасом кислорода на случай чрезвычайных ситуаций."
	icon_state = "emergency_double"
	tank_holder_icon_state = "holder_emergency_engi"
	volume = 12 //If it's double of the above, shouldn't it be double the volume??

/// Keep differently named nitrogen variants from inheriting oxygen declensions.
/obj/item/tank/internals/emergency_oxygen/double/get_ru_names()
	if(initial(name) != /obj/item/tank/internals/emergency_oxygen/double::name)
		return ..()
	return alist(
		NOMINATIVE = "сдвоенный аварийный баллон кислорода",
		GENITIVE = "сдвоенного аварийного баллона кислорода",
		DATIVE = "сдвоенному аварийному баллону кислорода",
		ACCUSATIVE = "сдвоенный аварийный баллон кислорода",
		INSTRUMENTAL = "сдвоенным аварийным баллоном кислорода",
		PREPOSITIONAL = "сдвоенном аварийном баллоне кислорода",
	)

/obj/item/tank/internals/emergency_oxygen/double/empty/populate_gas()
	return

/*
 * Nitrogen
 */
/obj/item/tank/internals/nitrogen
	name = "nitrogen tank"
	desc = "A tank of nitrogen."
	icon_state = "oxygen_fr"
	tank_holder_icon_state = "holder_oxygen_fr"
	sprite_sheets = list(SPECIES_VOX_ARMALIS = 'icons/mob/clothing/species/armalis/back.dmi') //Do it for Big Bird.
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE

/obj/item/tank/internals/nitrogen/populate_gas()
	air_contents.set_gas(/datum/gas/nitrogen, (6 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/emergency_oxygen/nitrogen
	name = "emergency nitrogen tank"
	desc = "An emergency tank designed specifically for Vox."
	icon_state = "emergency_nitrogen"

/obj/item/tank/internals/emergency_oxygen/nitrogen/populate_gas()
	air_contents.set_gas(/datum/gas/nitrogen, (10 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/emergency_oxygen/double/vox
	name = "vox specialized nitrogen tank"
	desc = "A high-tech nitrogen tank designed specifically for Vox."
	icon_state = "emergency_vox"
	sprite_sheets = list(SPECIES_VOX_ARMALIS = 'icons/mob/clothing/species/armalis/belt.dmi') //Do it for Big Bird.
	volume = 35

/obj/item/tank/internals/emergency_oxygen/double/vox/populate_gas()
	air_contents.set_gas(/datum/gas/nitrogen, (10 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/*
 * Air Mix
 */
/obj/item/tank/internals/air
	name = "air tank"
	desc = "Mixed anyone?"
	icon_state = "air"
	item_state = "air"

/obj/item/tank/internals/air/populate_gas()
	air_contents.set_gas(/datum/gas/oxygen, (3 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C) * O2STANDARD)
	air_contents.set_gas(/datum/gas/nitrogen, (3 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C) * N2STANDARD)

/*
 * Generic
 */
/obj/item/tank/internals/generic
	name = "gas tank"
	desc = "A generic tank used for storing and transporting gasses. Can be used for internals."
	icon_state = "generic"
	item_state = "generic"
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
	force = 10
	dog_fashion = /datum/dog_fashion/back

/obj/item/tank/internals/generic/populate_gas()
	return

/*
 * Ninja
 */

/obj/item/tank/internals/oxygen/ninja
	desc = "A tank of oxygen, this one looks kinda cool!."
	icon = 'icons/obj/ninjaobjects.dmi'
	lefthand_file = 'icons/mob/inhands/antag/ninja_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/antag/ninja_righthand.dmi'
	icon_state = "oxygen_ninja"
	dog_fashion = null
	actions_types = list(/datum/action/item_action/set_internals_ninja)

/obj/item/tank/internals/emergency_oxygen/ninja
	desc = "Used for \"emergencies\". Contains very little oxygen, so try to conserve it until you actually need it. Looks kinda cool!"
	icon = 'icons/obj/ninjaobjects.dmi'
	lefthand_file = 'icons/mob/inhands/antag/ninja_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/antag/ninja_righthand.dmi'
	icon_state = "oxygen_ninja_emergency"
	dog_fashion = null
	actions_types = list(/datum/action/item_action/set_internals_ninja)

/obj/item/tank/internals/emergency_oxygen/ninja/empty/populate_gas()
	return

/obj/item/tank/internals/emergency_oxygen/double/ninja
	desc = "Used for \"emergencies\", it actually contains a fair amount of oxygen. Looks kinda cool!"
	icon = 'icons/obj/ninjaobjects.dmi'
	lefthand_file = 'icons/mob/inhands/antag/ninja_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/antag/ninja_righthand.dmi'
	icon_state = "oxygen_ninja_emergency_double"
	dog_fashion = null
	actions_types = list(/datum/action/item_action/set_internals_ninja)

/obj/item/tank/internals/emergency_oxygen/double/ninja/empty/populate_gas()
	return
