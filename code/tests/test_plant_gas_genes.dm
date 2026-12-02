/// A gene inserted with the gene modder is the copy in the seed's gene list, hooked to that seed.
/// Guards `/obj/machinery/plantgenes/proc/gene_insert()` against hooking a second copy the seed doesn't hold.
/datum/unit_test/room_test/gene_modder_insert_hooks_seed

/datum/unit_test/room_test/gene_modder_insert_hooks_seed/Run()
	var/obj/machinery/plantgenes/modder = allocate(/obj/machinery/plantgenes)
	// The modder deletes its seed and disk when it is deleted.
	var/obj/item/seeds/starthistle/seed = new(modder)
	var/obj/item/disk/plantgene/disk = new(modder)
	modder.seed = seed
	modder.disk = disk
	disk.gene = new /datum/plant_gene/trait/gas_production()
	TEST_ASSERT_NULL(seed.get_gene(/datum/plant_gene/trait/gas_production), "a plain starthistle seed already has gas production")

	modder.gene_insert()

	var/datum/plant_gene/trait/gas_production/inserted = seed.get_gene(/datum/plant_gene/trait/gas_production)
	TEST_ASSERT_NOTNULL(inserted, "the gene was not inserted")
	TEST_ASSERT(inserted != disk.gene, "the seed holds the disk's own gene, not a copy")
	TEST_ASSERT_EQUAL(inserted.stinky_seed?.resolve(), seed, "the inserted gene is not hooked to the seed")

/// A dead corpse flower gives off no miasma: its gas gene stops processing.
/// Guards the dead-plant check in `/datum/plant_gene/trait/gas_production/process()`.
/datum/unit_test/room_test/dead_corpse_flower_stops_gas

/datum/unit_test/room_test/dead_corpse_flower_stops_gas/Run()
	var/obj/machinery/hydroponics/constructable/tray = allocate(/obj/machinery/hydroponics/constructable)
	// The tray deletes its seed when it is deleted.
	var/obj/item/seeds/starthistle/corpse_flower/seed = new(tray)
	tray.myseed = seed
	var/datum/plant_gene/trait/gas_production/gene = seed.get_gene(/datum/plant_gene/trait/gas_production)
	TEST_ASSERT_NOTNULL(gene, "the corpse flower seed has no gas production gene")
	gene.on_plant_in_tray(tray, seed)
	tray.dead = TRUE

	START_PROCESSING(SSobj, gene)
	gene.process(1)
	var/still_processing = (gene in SSobj.processing)
	STOP_PROCESSING(SSobj, gene)
	TEST_ASSERT(!still_processing, "a dead corpse flower keeps producing gas")

/// The kudzu gas-eater callback does nothing for a vine deleted before MILLA runs it.
/// Guards the deleted-vine check in `/datum/milla_safe/vine_gas_eater/on_run()`.
/datum/unit_test/vine_gas_eater_deleted_vine

/datum/unit_test/vine_gas_eater_deleted_vine/Run()
	var/obj/structure/spacevine/vine = allocate(/obj/structure/spacevine)
	qdel(vine)
	var/datum/milla_safe/vine_gas_eater/eater = new()
	// Called directly: a deleted vine returns before any air is read, so no MILLA-safe context is needed.
	eater.on_run(vine, /datum/gas/oxygen)
