//CONTAINS: Suit fibers and Detective's Scanning Computer

#define MAX_TOUCH_RECORDS 20

/**
 * Records a touch in a list of touch pairs (`fingerprints_time`, `time_of_touch`): the station time as a number, then the print or fibre text.
 * Keeps the last MAX_TOUCH_RECORDS touches, oldest first.
 */
/proc/add_touch_record(list/touches, touch_text)
	touches += station_time(world.time, TRUE)
	touches += touch_text
	trim_touch_records(touches)

/// Drops the oldest touches from a list of touch pairs until at most MAX_TOUCH_RECORDS remain.
/proc/trim_touch_records(list/touches)
	var/excess = length(touches) - MAX_TOUCH_RECORDS * 2
	if(excess > 0)
		touches.Cut(1, excess + 1)

/// Turns a list of touch pairs into "hh:mm:ss — text" lines, oldest first.
/proc/touch_records_to_text(list/touches)
	. = list()
	for(var/i in 1 to length(touches) step 2)
		. += "[time2text(touches[i], "hh:mm:ss")] — [touches[i + 1]]"

/atom/proc/add_fibers(mob/living/carbon/human/M)
	if(M.gloves && isclothing(M.gloves))
		var/obj/item/clothing/gloves/G = M.gloves
		if(G.transfer_blood > 1) //bloodied gloves transfer blood to touched objects
			if(add_blood(G.blood_DNA, G.blood_color)) //only reduces the bloodiness of our gloves if the item wasn't already bloody
				G.transfer_blood--
	else if(M.bloody_hands > 1)
		if(add_blood(M.blood_DNA, M.hand_blood_color))
			M.bloody_hands--
	if(!suit_fibers) suit_fibers = list()
	if(!time_of_touch) time_of_touch = list()
	var/fibertext
	var/item_multiplier = isitem(src)?1.2:1
	if(M.wear_suit)
		fibertext = "Material from \a [M.wear_suit]."
		if(prob(10*item_multiplier) && M.wear_suit.can_leave_fibers)
			//log_world("Added fibertext: [fibertext]")
			if(!(fibertext in suit_fibers))
				suit_fibers += fibertext
			add_touch_record(time_of_touch, fibertext)
		if(!(M.wear_suit.body_parts_covered & UPPER_TORSO))
			if(M.w_uniform)
				fibertext = "Fibers from \a [M.w_uniform]."
				if(prob(12*item_multiplier) && M.w_uniform.can_leave_fibers) //Wearing a suit means less of the uniform exposed.
					//log_world("Added fibertext: [fibertext]")
					if(!(fibertext in suit_fibers))
						suit_fibers += fibertext
					add_touch_record(time_of_touch, fibertext)
		if(!(M.wear_suit.body_parts_covered & HANDS))
			if(M.gloves)
				fibertext = "Material from a pair of [M.gloves.name]."
				if(prob(20*item_multiplier) && M.gloves.can_leave_fibers)
					//log_world("Added fibertext: [fibertext]")
					if(!(fibertext in suit_fibers))
						suit_fibers += fibertext
					add_touch_record(time_of_touch, fibertext)
	else if(M.w_uniform)
		fibertext = "Fibers from \a [M.w_uniform]."
		if(prob(15*item_multiplier) && M.w_uniform.can_leave_fibers)
			// "Added fibertext: [fibertext]"
			if(!(fibertext in suit_fibers))
				suit_fibers += fibertext
			add_touch_record(time_of_touch, fibertext)
		if(M.gloves)
			fibertext = "Material from a pair of [M.gloves.name]."
			if(prob(20*item_multiplier) && M.gloves.can_leave_fibers)
				//log_world("Added fibertext: [fibertext]")
				if(!(fibertext in suit_fibers))
					suit_fibers += fibertext
				add_touch_record(time_of_touch, fibertext)
	else if(M.gloves)
		fibertext = "Material from a pair of [M.gloves.name]."
		if(prob(20*item_multiplier) && M.gloves.can_leave_fibers)
			//log_world("Added fibertext: [fibertext]")
			if(!(fibertext in suit_fibers))
				suit_fibers += fibertext
			add_touch_record(time_of_touch, fibertext)

#undef MAX_TOUCH_RECORDS
