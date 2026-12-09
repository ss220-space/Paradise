
//This proc is the most basic of the procs. All it does is make a new mob on the same tile and transfer over a few variables.
//Returns the new mob
//Note that this proc does NOT do MMI related stuff!
/mob/proc/change_mob_type(new_type = null, turf/location = null, new_name = null as text, delete_old_mob = 0 as num, forcekey = 0)

	if(isnewplayer(src))
		to_chat(usr, span_warning("cannot convert players who have not entered yet."))
		return

	if(!new_type)
		new_type = tgui_input_text(usr, "Mob type path:", "Mob type")

	if(istext(new_type))
		new_type = text2path(new_type)

	if(!ispath(new_type))
		to_chat(usr, "Invalid type path (new_type = [new_type]) in change_mob_type(). Contact a coder.")
		return

	if(new_type == /mob/new_player)
		to_chat(usr, span_warning("cannot convert into a new_player mob type."))
		return

	if(SEND_SIGNAL(src, COMSIG_PRE_MOB_CHANGED_TYPE) & COMPONENT_BLOCK_MOB_CHANGE)
		return

	var/mob/M
	if(isturf(location))
		M = new new_type( location )
	else
		M = new new_type( src.loc )

	if(!M || !ismob(M))
		to_chat(usr, "Type path is not a mob (new_type = [new_type]) in change_mob_type(). Contact a coder.")
		qdel(M)
		return

	if(istext(new_name))
		M.name = new_name
		M.real_name = new_name
	else
		M.name = src.name
		M.real_name = src.real_name

	if(src.dna)
		if(ishuman(M))
			// The species the new type gave the mob already ran on_species_gain() on it and must stay to run its loss.
			var/mob/living/carbon/human/new_human = M
			var/datum/dna/copy = src.dna.Clone(share_species = TRUE)
			copy.species = new_human.dna.species
			// Clone() shares this list with the old mob, which may outlive the change.
			copy.default_blocks = LAZYLISTDUPLICATE(copy.default_blocks)
			// Genes the old species forced on itself would stay as permanent mutations on a mob of another species.
			var/list/old_species_genes = src.dna.species.default_genes
			var/list/new_species_genes = copy.species.default_genes
			for(var/datum/dna/gene/gene as anything in GLOB.dna_genes)
				if(!LAZYIN(old_species_genes, gene.type) || LAZYIN(new_species_genes, gene.type))
					continue
				copy.SetSEState(gene.block, FALSE)
				LAZYREMOVE(copy.default_blocks, gene.block)
			// The new species marked its genes innate when the mob was made; handle_dna() below finds them active and marks nothing.
			for(var/block in new_human.dna.default_blocks)
				LAZYOR(copy.default_blocks, block)
			// The monkey block follows the species, or the next gene check would turn the mob into a monkey or out of one.
			copy.SetSEState(GLOB.monkeyblock, new_human.dna.GetSEState(GLOB.monkeyblock))
			new_human.dna = copy
			new_human.dna.species.handle_dna(new_human)
		else
			M.dna = src.dna.Clone()

	if((mind && isliving(M)) && !forcekey)
		mind.transfer_to(M)
	else
		M.possess_by_player(key)

	SEND_SIGNAL(src, COMSIG_MOB_CHANGED_TYPE, M)

	if(delete_old_mob)
		spawn(1)
			qdel(src)
	return M
