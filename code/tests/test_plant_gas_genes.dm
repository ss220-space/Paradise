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
