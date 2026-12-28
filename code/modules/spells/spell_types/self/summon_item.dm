/datum/action/cooldown/spell/summon_item
	name = "Мгновенные призывы"
	english_name = "Instant Summons"
	desc = "Это заклинание возвращает ранее отмеченный предмет в вашу руку из любой точки вселенной."
	school = SCHOOL_PSYCHIC
	cooldown_time = 10 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC
	invocation = "GAR YOK"
	invocation_type = INVOCATION_WHISPER
	spell_max_level = 0 //cannot be improved

	var/obj/marked_item
	/// List of objects which will result in the spell stopping with the recursion search
	var/static/list/blacklisted_summons = list(/obj/machinery/computer/cryopod = TRUE, /obj/machinery/atmospherics = TRUE, /obj/structure/disposalholder = TRUE, /obj/machinery/disposal = TRUE)
	button_icon_state	 = "summons"

/datum/action/cooldown/spell/summon_item/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/target = cast_on
	var/list/hand_items = list(target.get_active_hand(), target.get_inactive_hand())
	var/message

	if(!marked_item) //linking item to the spell
		message = "<span class='notice'>"
		for(var/obj/item in hand_items)
			if(is_internal_organ_brain(item)) //Yeah, sadly this doesn't work due to the organ system.
				break
			if(isitem(item))
				var/obj/item/I = item
				if(I.item_flags & ABSTRACT)
					continue
			if(HAS_TRAIT(item, TRAIT_NODROP))
				message += "Это кажется совершенно излишним, но вы всё равно это делаете.<br>"
			marked_item =		item
			message += "Вы отмечаете [item.declent_ru(ACCUSATIVE)] для призыва.</span>"
			name = "Вызов [item.declent_ru(GENITIVE)]"
			break

		if(!marked_item)
			if(hand_items)
				message = span_caution("Вы не держите ничего, что можно отметить для призыва.")
			else
				message = span_notice("Вы должны держать нужный предмет в руках, чтобы отметить его для призыва.")

	else if(marked_item && (marked_item in hand_items)) //unlinking item to the spell
		message = span_notice("Вы снимаете метку с [marked_item.declent_ru(GENITIVE)], чтобы использовать её в другом месте.")
		name = "Мгновенные призывы"
		marked_item =		null

	else if(marked_item && !marked_item.loc) //the item was destroyed at some point
		message = span_warning("Вы чувствуете, что отмеченный предмет уничтожен!")
		name = "Мгновенные призывы"
		marked_item = null

	else	//Getting previously marked item
		var/obj/item_to_retrieve = marked_item
		var/infinite_recursion = 0 //I don't want to know how someone could put something inside itself but these are wizards so let's be safe

		while(!isturf(item_to_retrieve.loc) && infinite_recursion < 10) //if it's in something you get the whole thing.
			if(ismob(item_to_retrieve.loc)) //If its on someone, properly drop it
				var/mob/M = item_to_retrieve.loc

				if(issilicon(M) || !M.drop_item_ground(item_to_retrieve)) //Items in silicons warp the whole silicon
					var/turf/target_turf = get_turf(target)
					if(!target_turf)
						return

					M.visible_message(span_warning("[M] внезапно исчезает!"), span_danger("Какая-то сила внезапно увлекает вас!"))
					M.forceMove(target_turf)
					M.loc.visible_message(span_caution("[M] внезапно появляется!"))
					item_to_retrieve = null
					break

				if(ishuman(M)) //Edge case housekeeping
					var/mob/living/carbon/human/human = M
					if(human.remove_embedded_object(item_to_retrieve))
						to_chat(human, span_warning("Предмет, застрявший в вас, таинственно исчез. Какая удача!"))

			else
				if(istype(item_to_retrieve.loc,/obj/machinery/portable_atmospherics/)) //Edge cases for moved machinery
					var/obj/machinery/portable_atmospherics/P = item_to_retrieve.loc
					P.disconnect()
					P.update_icon()
				if(is_type_in_typecache(item_to_retrieve.loc, blacklisted_summons))
					break
				item_to_retrieve = item_to_retrieve.loc
				if(ismodstorage(item_to_retrieve))
					var/obj/item/storage/backpack/modstorage/bag = item_to_retrieve
					if(bag.source && bag.source.mod)
						item_to_retrieve = bag.source.mod //Grab the modsuit.

			infinite_recursion += 1

		if(!item_to_retrieve)
			return

		var/turf/target_turf = get_turf(target)
		if(!target_turf)
			return

		item_to_retrieve.loc.visible_message(span_warning("[DECLENT_RU_CAP(item_to_retrieve, NOMINATIVE)] внезапно исчезает!"))
		playsound(target_turf, 'sound/magic/summonitems_generic.ogg', 50, TRUE)

		if(!target.put_in_active_hand(item_to_retrieve) && !target.put_in_inactive_hand(item_to_retrieve))
			item_to_retrieve.loc = target_turf
			item_to_retrieve.loc.visible_message(span_caution("[DECLENT_RU_CAP(item_to_retrieve, NOMINATIVE)] внезапно появляется!"))
		else
			item_to_retrieve.loc.visible_message(span_caution("[DECLENT_RU_CAP(item_to_retrieve, NOMINATIVE)] внезапно появляется в руке [target]!"))

	if(message)
		to_chat(target, message)
