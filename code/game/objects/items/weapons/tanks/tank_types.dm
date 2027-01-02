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
	desc = "A tank of oxygen, this one is blue."
	icon_state = "oxygen"
	tank_holder_icon_state = "holder_oxygen"
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
	force = 10
	dog_fashion = /datum/dog_fashion/back

/obj/item/tank/internals/oxygen/populate_gas()
	air_contents.set_gas(/datum/gas/oxygen, (6 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/oxygen/yellow
	desc = "A tank of oxygen, this one is yellow."
	icon_state = "oxygen_f"
	tank_holder_icon_state = "holder_oxygen_f"
	dog_fashion = null

/obj/item/tank/internals/oxygen/red
	desc = "Красный кислородный баллон."
	icon_state = "oxygen_fr"
	tank_holder_icon_state = "holder_oxygen_fr"
	dog_fashion = null

/obj/item/tank/internals/oxygen/red/get_ru_names()
	return alist(
		NOMINATIVE = "красный баллон кислорода",
		GENITIVE = "красного баллона кислорода",
		DATIVE = "красному баллону кислорода",
		ACCUSATIVE = "красный баллон кислорода",
		INSTRUMENTAL = "красным баллоном кислорода",
		PREPOSITIONAL = "красном баллоне кислорода",
	)

/obj/item/tank/internals/oxygen/empty/populate_gas()
	return
/*
 * Anesthetic
 */

/obj/item/tank/internals/anesthetic
	name = "anesthetic tank"
	desc = "A tank with an N2O/O2 gas mix."
	icon_state = "anesthetic"
	item_state = "an_tank"
	tank_holder_icon_state = "holder_anesthetic"
	force = 10

/obj/item/tank/internals/anesthetic/populate_gas()
	air_contents.set_gas(/datum/gas/oxygen, (3 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C) * O2STANDARD)
	air_contents.set_gas(/datum/gas/nitrous_oxide, (3 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C) * N2STANDARD)

/*
 * Plasma
 */

/obj/item/tank/internals/plasma
	name = "plasma tank"
	desc = "Contains dangerous plasma. Do not inhale. Warning: extremely flammable."
	icon_state = "plasma"
	tank_holder_icon_state = null
	slot_flags = NONE	//they have no straps!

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
	desc = "Предназначен для чрезвычайных ситуаций. Кислорода в нём совсем немного, поэтому берегите запас."
	icon_state = "emergency"
	tank_holder_icon_state = "holder_emergency"
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL
	force = 4
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
	volume = 3 //Tiny. Real life equivalents only have 21 breaths of oxygen in them. They're EMERGENCY tanks anyway -errorage (dangercon 2011)

/// Delegate differently named variants to inherited declensions instead of forcing this fixed name.
/obj/item/tank/internals/emergency_oxygen/get_ru_names()
	if(initial(name) != /obj/item/tank/internals/emergency_oxygen::name)
		return ..()
	return alist(
		NOMINATIVE = "аварийный баллон кислорода",
		GENITIVE = "аварийного баллона кислорода",
		DATIVE = "аварийному баллону кислорода",
		ACCUSATIVE = "аварийный баллон кислорода",
		INSTRUMENTAL = "аварийным баллоном кислорода",
		PREPOSITIONAL = "аварийном баллоне кислорода",
	)

/obj/item/tank/internals/emergency_oxygen/populate_gas()
	air_contents.set_gas(/datum/gas/oxygen, (10 * ONE_ATMOSPHERE) * volume / (R_IDEAL_GAS_EQUATION * T20C))

/obj/item/tank/internals/emergency_oxygen/empty/populate_gas()
	return

/obj/item/tank/internals/emergency_oxygen/engi
	name = "extended-capacity emergency oxygen tank"
	desc = "Аварийный баллон повышенной ёмкости."
	icon_state = "emergency_engi"
	tank_holder_icon_state = "holder_emergency_engi"
	volume = 6 // should last 24 minutes if full

/// Delegate differently named variants to inherited declensions instead of forcing this fixed name.
/obj/item/tank/internals/emergency_oxygen/engi/get_ru_names()
	if(initial(name) != /obj/item/tank/internals/emergency_oxygen/engi::name)
		return ..()
	return alist(
		NOMINATIVE = "аварийный баллон кислорода увеличенной ёмкости",
		GENITIVE = "аварийного баллона кислорода увеличенной ёмкости",
		DATIVE = "аварийному баллону кислорода увеличенной ёмкости",
		ACCUSATIVE = "аварийный баллон кислорода увеличенной ёмкости",
		INSTRUMENTAL = "аварийным баллоном кислорода увеличенной ёмкости",
		PREPOSITIONAL = "аварийном баллоне кислорода увеличенной ёмкости",
	)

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
	icon_state = "emergency_double"
	tank_holder_icon_state = "holder_emergency_engi"
	volume = 12 //If it's double of the above, shouldn't it be double the volume??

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
