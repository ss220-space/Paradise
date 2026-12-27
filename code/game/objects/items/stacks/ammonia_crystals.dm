/obj/item/stack/ammonia_crystals
	name = "ammonia crystals"
	desc = "Аммиак в твёрдой кристаллической форме."
	gender = PLURAL
	singular_name = "ammonia crystal"
	icon_state = "ammonia_crystal"
	w_class = WEIGHT_CLASS_TINY
	resistance_flags = FLAMMABLE
	merge_type = /obj/item/stack/ammonia_crystals
	logistics_count_amount = TRUE

/obj/item/stack/ammonia_crystals/get_ru_names()
	return alist(
		NOMINATIVE = "кристаллы аммиака",
		GENITIVE = "кристаллов аммиака",
		DATIVE = "кристаллам аммиака",
		ACCUSATIVE = "кристаллы аммиака",
		INSTRUMENTAL = "кристаллами аммиака",
		PREPOSITIONAL = "кристаллах аммиака",
	)
