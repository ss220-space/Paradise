/***************************************************************
**						Design Datums						  **
**	All the data for building stuff. **
***************************************************************/
/*
For the materials datum, it assumes you need reagents unless specified otherwise. To designate a material that isn't a reagent,
you use one of the material IDs below. These are NOT ids in the usual sense (they aren't defined in the object or part of a datum),
they are simply references used as part of a "has materials?" type proc. They all start with a $ to denote that they aren't reagents.
The currently supporting non-reagent materials:
- MAT_METAL (/obj/item/stack/metal).
- MAT_GLASS (/obj/item/stack/glass).
- MAT_PLASMA (/obj/item/stack/plasma).
- MAT_SILVER (/obj/item/stack/silver).
- MAT_GOLD (/obj/item/stack/gold).
- MAT_URANIUM (/obj/item/stack/uranium).
- MAT_DIAMOND (/obj/item/stack/diamond).
- MAT_BANANIUM (/obj/item/stack/bananium).
- MAT_TRANQUILLITE (/obj/item/stack/tranquillite).
(Insert new ones here)

Don't add new keyword/IDs if they are made from an existing one (such as rods which are made from metal). Only add raw materials.

Design Guidlines
- When adding new designs, check rdreadme.dm to see what kind of things have already been made and where new stuff is needed.
- A single sheet of anything is 2000 units of material. Materials besides metal/glass require help from other jobs (mining for
other types of metals and chemistry for reagents).
- Add the AUTOLATHE tag to

*/

// Datum for object designs, used in construction
/datum/design
	/// Name of the created object.
	var/name = "Name"
	/// Description of the created object.
	var/desc = "Desc"
	/// ID of the created object for easy refernece. Alphanumeric, lower-case, no symbols.
	var/id = "id"
	/// IDs of that techs the object originated from and the minimum level requirements. Leave 'null' here to block the design from appearing regularly in the R&D consoles.
	var/list/req_tech = list()
	/// Flag as to what kind machine the design is built in. See defines.
	var/build_type = null
	/// List of materials. Format: "id" = amount.
	var/list/materials = list()
	/// Amount of time required for building the object.
	var/construction_time
	/// The file path of the object that gets created.
	var/build_path = null
	/// Reagents produced. Format: "id" = amount. Currently only supported by the biogenerator.
	var/list/make_reagents = list()
	/// If true it will spawn inside a lockbox with currently sec access.
	var/locked = FALSE
	/// What special access requirements will the lockbox have? Defaults to armory.
	var/access_requirement = list(ACCESS_ARMORY)
	/// Primarily used for Mech Fabricators, but can be used for anything.
	var/category = null
	/// List of reagents. Format: "id" = amount.
	var/list/reagents_list = list()
	/// Max number of items in stack by build on the autolathe.
	var/maxstack = 1
	/// How many times faster than normal is this to build on the protolathe.
	var/lathe_time_factor = 1
	/// Name of the object that gets created.
	var/build_object_name
	/// Description of the object that gets created.
	var/build_object_desc

/datum/design/New()
	. = ..()

	if(!build_path)
		return

	var/design_name = GLOB.design_names_cached[id]
	var/design_desc = GLOB.design_descs_cached[id]

	if(design_name)
		build_object_name = design_name
	if(design_desc)
		build_object_desc = design_desc
	if(design_name && design_desc)
		return

	var/list/category_cached = category
	if(islist(category_cached))
		category = string_list(category_cached)

	var/obj/item/design_item = new build_path
	design_name = DECLENT_RU_CAP(design_item, NOMINATIVE)
	build_object_name = design_name
	build_object_desc = design_item.desc
	qdel(design_item)
	GLOB.design_names_cached[id] = design_name
	GLOB.design_descs_cached[id] = build_object_desc

/// Original item label for English searches, including the device named on a circuit board.
/datum/design/proc/get_raw_search_name()
	if(!ispath(build_path, /atom))
		return null
	var/atom/created_object = build_path
	if(ispath(build_path, /obj/item/circuitboard))
		var/obj/item/circuitboard/board = build_path
		var/board_name = initial(board.board_name)
		if(board_name)
			return "[initial(board.name)] ([board_name])"
	return initial(created_object.name)
