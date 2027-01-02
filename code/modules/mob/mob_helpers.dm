/mob/proc/get_screen_colour()
	return

/mob/proc/update_client_colour(time = 10) //Update the mob's client.color with an animation the specified time in length.
	if(!client) //No client_colour without client. If the player logs back in they'll be back through here anyway.
		return
	client.colour_transition(get_screen_colour(), time = time) //Get the colour matrix we're going to transition to depending on relevance (magic glasses first, eyes second).

/mob/living/carbon/human/get_screen_colour() //Fetch the colour matrix from wherever (e.g. eyes) so it can be compared to client.color.
	. = ..()
	if(.)
		return .

	var/obj/item/clothing/glasses/worn_glasses = glasses
	var/obj/item/organ/internal/eyes/eyes = get_int_organ(/obj/item/organ/internal/eyes)
	if(istype(worn_glasses) && worn_glasses.color_view) //Check to see if they got those magic glasses and they're augmenting the colour of what the wearer sees. If they're not, color_view should be null.
		return worn_glasses.color_view
	else if(eyes) //If they're not, check to see if their eyes got one of them there colour matrices. Will be null if eyes are robotic/the mob isn't colourblind and they have no default colour matrix.
		return eyes.get_colourmatrix()

/proc/ismindshielded(A) //Checks to see if the person contains a mindshield implant, then checks that the implant is actually inside of them
	for(var/obj/item/implant/mindshield/L in A)
		if(L?.implanted)
			return 1
	return 0

/proc/isertmindshielded(A) //Checks to see if the person contains a ert mindshield implant, then checks that the implant is actually inside of them
	for(var/obj/item/implant/mindshield/ert/L in A)
		if(L?.implanted)
			return 1
	return 0

/proc/isLivingSSD(mob/M)
	return istype(M) && !isnull(M.player_logged) && M.stat != DEAD

/proc/isAntag(A)
	if(isliving(A))
		var/mob/living/L = A
		if(L.mind?.special_role)
			return TRUE
	return FALSE

/proc/isNonCrewAntag(A)
	if(!isAntag(A))
		return 0

	var/mob/living/carbon/C = A
	var/special_role = C.mind.special_role
	var/list/crew_roles = list(
		SPECIAL_ROLE_BLOB,
		SPECIAL_ROLE_CULTIST,
		SPECIAL_ROLE_CHANGELING,
		SPECIAL_ROLE_ERT,
		SPECIAL_ROLE_HEAD_REV,
		SPECIAL_ROLE_REV,
		SPECIAL_ROLE_SHADOWLING,
		SPECIAL_ROLE_SHADOWLING_THRALL,
		SPECIAL_ROLE_TRAITOR,
		SPECIAL_ROLE_VAMPIRE,
		SPECIAL_ROLE_VAMPIRE_THRALL,
		SPECIAL_ROLE_THIEF,
		SPECIAL_ROLE_MALFAI
	)
	if(special_role in crew_roles)
		return 0

	return 1

/proc/cannotPossess(mob/dead/observer/ghost)
	return istype(ghost) && ghost.persistent_client?.antaghud_enabled && CONFIG_GET(flag/antag_hud_restricted)

/proc/iscuffed(A)
	if(iscarbon(A))
		var/mob/living/carbon/C = A
		if(C.handcuffed)
			return 1
	return 0

/proc/hassensorlevel(A, level)
	var/mob/living/carbon/human/H = A
	if(istype(H) && istype(H.w_uniform, /obj/item/clothing/under))
		var/obj/item/clothing/under/U = H.w_uniform
		return U.sensor_mode >= level
	return 0

/proc/getsensorlevel(A)
	var/mob/living/carbon/human/H = A
	if(istype(H) && istype(H.w_uniform, /obj/item/clothing/under))
		var/obj/item/clothing/under/U = H.w_uniform
		return U.sensor_mode
	return SUIT_SENSOR_OFF

/proc/offer_control(mob/offer_mob, hours, hide_role)
	if(HAS_TRAIT(offer_mob, TRAIT_BEING_OFFERED))
		return
	var/minhours
	ADD_TRAIT(offer_mob, TRAIT_BEING_OFFERED, ADMIN_OFFER_TRAIT)
	to_chat(offer_mob, span_warning("Призракам предложен контроль над вашим существом."))
	if(!hours)
		minhours = tgui_input_number(usr, "Минимальное количество часов, необходимое для игры на [offer_mob]?", "Установите число часов", 10)
	else
		minhours = hours
	if(isnull(minhours))
		return
	log_and_message_admins("has offered control of ([key_name_admin(offer_mob)]) to ghosts with [minhours] hrs playtime")
	var/question = "Вы хотите войти в раунд как [offer_mob.real_name ? offer_mob.real_name : offer_mob][offer_mob.job ? " ([offer_mob.job])" : ""]"
	if(isnull(hide_role))
		if(tgui_alert(usr, "Вы хотите показывать спец-роль существа?","Показывать спец-роль", list("Да","Нет")) == "Да")
			question += ", [offer_mob.mind?.special_role || "Нет спец-роли"]"
	else if(!hide_role)
		question += ", [offer_mob.mind?.special_role ? offer_mob.mind?.special_role : "Нет спец-роли"]"
	var/list/mob/dead/observer/candidates = SSghost_spawns.poll_candidates("[question]?", poll_time = 10 SECONDS, min_hours = minhours, source = offer_mob)
	var/mob/dead/observer/theghost = null

	if(QDELETED(offer_mob))
		return

	REMOVE_TRAIT(offer_mob, TRAIT_BEING_OFFERED, ADMIN_OFFER_TRAIT)

	if(LAZYLEN(candidates))
		theghost = pick(candidates)
		to_chat(offer_mob, span_notice("Контроль над вашим существом был передан призраку!"))
		message_admins("[key_name_admin(theghost)] has taken control of ([key_name_admin(offer_mob)])")
		log_game("[theghost.key] has taken control of [offer_mob] (ckey: [offer_mob.key])")
		offer_mob.ghostize()
		offer_mob.possess_by_player(theghost.key)
	else
		to_chat(offer_mob, span_notice("Не было призраков, желающих взять под свой контроль ваше существо."))
		log_game("No one decided to take control of [offer_mob] (ckey: [offer_mob.key])")
		message_admins("No ghosts were willing to take control of [key_name_admin(offer_mob)])")

/proc/check_zone(zone)
	if(!zone)
		return BODY_ZONE_CHEST
	switch(zone)
		if(BODY_ZONE_PRECISE_EYES)
			zone = BODY_ZONE_HEAD
		if(BODY_ZONE_PRECISE_MOUTH)
			zone = BODY_ZONE_HEAD
	return zone

// Returns zone with a certain probability.
// If the probability misses, returns "chest" instead.
// If "chest" was passed in as zone, then on a "miss" will return "head", "l_arm", or "r_arm"
// Do not use this if someone is intentionally trying to hit a specific body part.
// Use get_zone_with_miss_chance() for that.
/proc/ran_zone(zone, probability = 80)

	zone = check_zone(zone)

	if(probability > 0 && prob(probability))
		return zone

	switch(rand(1, 11))	// randomly pick a different zone, or maybe the same one
		if(1)
			return BODY_ZONE_HEAD
		if(2 to 3)
			return BODY_ZONE_CHEST
		if(4)
			return BODY_ZONE_L_ARM
		if(5)
			return BODY_ZONE_PRECISE_L_HAND
		if(6)
			return BODY_ZONE_R_ARM
		if(7)
			return BODY_ZONE_PRECISE_R_HAND
		if(8)
			return BODY_ZONE_L_LEG
		if(9)
			return BODY_ZONE_PRECISE_L_FOOT
		if(10)
			return BODY_ZONE_R_LEG
		if(11)
			return BODY_ZONE_PRECISE_R_FOOT
	return zone

/proc/above_neck(zone)
	var/list/zones = list(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_PRECISE_EYES)
	if(zones.Find(zone))
		return TRUE
	return FALSE

/proc/stars(text, probability = 25)
	return RUSTLIB_CALL(random_replace, text, probability, "*")

/proc/stars_all(list/message_pieces, probability = 25)
	for(var/datum/multilingual_say_piece/piece in message_pieces)
		piece.message = stars(trim_strip_html_properly(piece.message), probability)

/proc/slur(phrase, list/slurletters = ("'"))//use a different list as an input if you want to make robots slur with $#@%! characters
	phrase = html_decode(phrase)
	var/leng=length_char(phrase)
	var/counter=length_char(phrase)
	var/newphrase=""
	var/newletter=""
	while(counter>=1)
		newletter=copytext_char(phrase,(leng-counter)+1,(leng-counter)+2)
		if(rand(1,3)==3)
			if(lowertext(newletter)=="o")	newletter="u"
			if(lowertext(newletter)=="s")	newletter="ch"
			if(lowertext(newletter)=="a")	newletter="ah"
			if(lowertext(newletter)=="c")	newletter="k"
			if(lowertext(newletter)=="о")	newletter="у"
			if(lowertext(newletter)=="с")	newletter="ч"
			if(lowertext(newletter)=="а")	newletter="ах"
			if(lowertext(newletter)=="ц")	newletter="к"
			if(lowertext(newletter)=="э")	newletter="о"
			if(lowertext(newletter)=="г")	newletter="х"
		switch(rand(1,8))
			if(1,3,5,8)	newletter="[lowertext(newletter)]"
			if(2,4,6)	newletter="[uppertext(newletter)]"
			if(7)	newletter+=pick(slurletters)
			//if(9,10)	newletter="<b>[newletter]</b>"
			//if(11,12)	newletter="<big>[newletter]</big>"
			//if(13)	newletter="<small>[newletter]</small>"
		newphrase+="[newletter]"
		counter-=1
	return newphrase

/proc/stutter(n)
	var/te = html_decode(n)
	var/t = ""//placed before the message. Not really sure what it's for.
	n = length_char(n)//length of the entire word
	var/p = null
	p = 1//1 is the start of any word
	while(p <= n)//while P, which starts at 1 is less or equal to N which is the length.
		var/n_letter = copytext_char(te, p, p + 1)//copies text from a certain distance. In this case, only one letter at a time.
		if(prob(80) && (lowertext(n_letter) in list("b","c","d","f","g","h","j","k","l","m","n","p","q","r","s","t","v","w","x","y","z","б","в","г","д","ж","з","к","л","м","н","п","р","с","т","ф","х","ц","ч","ш","щ")))
			if(prob(10))
				n_letter = text("[n_letter]-[n_letter]-[n_letter]-[n_letter]")//replaces the current letter with this instead.
			else
				if(prob(20))
					n_letter = text("[n_letter]-[n_letter]-[n_letter]")
				else
					if(prob(5))
						n_letter = null
					else
						n_letter = text("[n_letter]-[n_letter]")
		t = text("[t][n_letter]")//since the above is ran through for each letter, the text just adds up back to the original word.
		p++//for each letter p is increased to find where the next letter will be.
	return sanitize(copytext_char(t,1,MAX_MESSAGE_LEN))

/proc/robostutter(n) //for robutts
	var/te = html_decode(n)
	var/t = ""//placed before the message. Not really sure what it's for.
	n = length_char(n)//length of the entire word
	var/p = null
	p = 1//1 is the start of any word
	while(p <= n)//while P, which starts at 1 is less or equal to N which is the length.
		var/robotletter = pick("@", "!", "#", "$", "%", "&", "?") //for beep boop
		var/n_letter = copytext_char(te, p, p + 1)//copies text from a certain distance. In this case, only one letter at a time.
		if(prob(80) && (lowertext(n_letter) in list("b","c","d","f","g","h","j","k","l","m","n","p","q","r","s","t","v","w","x","y","z","б","в","г","д","ж","з","к","л","м","н","п","р","с","т","ф","х","ц","ч","ш","щ")))
			if(prob(10))
				n_letter = text("[n_letter]-[robotletter]-[n_letter]-[n_letter]")//replaces the current letter with this instead.
			else
				if(prob(20))
					n_letter = text("[n_letter]-[robotletter]-[n_letter]")
				else
					if(prob(5))
						n_letter = robotletter
					else
						n_letter = text("[n_letter]-[n_letter]")
		t = text("[t][n_letter]")//since the above is ran through for each letter, the text just adds up back to the original word.
		p++//for each letter p is increased to find where the next letter will be.
	return sanitize(copytext_char(t,1,MAX_MESSAGE_LEN))

/proc/Gibberish(t, p)//t is the inputted message, and any value higher than 70 for p will cause letters to be replaced instead of added
	/* Turn text into complete gibberish! */
	var/returntext = ""
	for(var/i = 1, i <= length_char(t), i++)

		var/letter = copytext_char(t, i, i+1)
		if(prob(50))
			if(p >= 70)
				letter = ""

			for(var/j = 1, j <= rand(0, 2), j++)
				letter += pick("#","@","*","&","%","$","/", "<", ">", ";","*","*","*","*","*","*","*")

		returntext += letter

	return returntext

/proc/Gibberish_all(list/message_pieces, p)
	for(var/datum/multilingual_say_piece/S in message_pieces)
		S.message = Gibberish(S.message, p)

/proc/muffledspeech(phrase)
	phrase = html_decode(phrase)
	var/leng=length_char(phrase)
	var/counter=length_char(phrase)
	var/newphrase=""
	var/newletter=""
	while(counter>=1)
		newletter=copytext_char(phrase,(leng-counter)+1,(leng-counter)+2)
		if(newletter in list(" ", "!", "?", ".", ","))
			// Skip these
			counter -= 1
			continue
		else if(lowertext(newletter) in list("a", "e", "i", "o", "u", "y", "а", "е", "ё", "и", "о", "у", "ы", "э", "ю", "я"))
			newletter = "пф"
		else
			newletter = "м"
		newphrase += "[newletter]"
		counter -= 1
	return newphrase

/proc/bulbspeech(phrase)
	phrase = html_decode(phrase)
	var/leng = length_char(phrase)
	var/newphrase = ""
	var/prev_lower = " "
	var/static/list/word_boundaries = list(" ", "!", "?", ".", ",", "-", "\"", "(")
	var/static/list/m_chars = list("м", "m")
	var/static/list/rl_chars = list("р", "л", "r", "l")
	var/static/list/vowels_and_space = list("а", "о", "у", "э", "ы", "е", "ё", "и", "ю", "я", " ")

	for(var/i = 1 to leng)
		var/char = copytext_char(phrase, i, i + 1)
		var/lower = lowertext(char)
		var/is_upper = (char != lower)
		var/replacement = char

		var/is_word_start = (prev_lower in word_boundaries)

		switch(lower)
			if("м", "н", "л", "р", "в", "ф", "m", "n", "l", "r", "v", "f")
				if(is_word_start)
					replacement = "у"
				else if(lower in m_chars)
					replacement = "м"
				else if(lower in rl_chars)
					replacement = ""
				else
					replacement = "у"

			if("б", "b")
				replacement = "п"
			if("д", "d")
				replacement = "т"
			if("г", "g")
				replacement = "к"
			if("з", "ж", "z")
				replacement = "ш"

			if("ч", "ц", "щ", "с", "s")
				replacement = "ш"

			if("е", "ё", "и", "e", "i")
				replacement = "э"
			if("я", "ю", "y")
				if(prev_lower in vowels_and_space)
					replacement = "ъ" + (lower == "я" ? "а" : "у")
				else
					replacement = (lower == "я" ? "а" : "у")
			if("ы")
				replacement = "у"

		if(is_upper && length_char(replacement) > 0)
			var/first = uppertext(copytext_char(replacement, 1, 2))
			var/rest = copytext_char(replacement, 2)
			replacement = first + rest

		newphrase += replacement
		prev_lower = lower

	return newphrase

/proc/muffledspeech_all(list/message_pieces)
	for(var/datum/multilingual_say_piece/S in message_pieces)
		S.message = muffledspeech(S.message)

#define TILES_PER_SECOND 0.7
///Shake the camera of the person viewing the mob SO REAL!
///Takes the mob to shake, the time span to shake for, and the amount of tiles we're allowed to shake by in tiles
///Duration isn't taken as a strict limit, since we don't trust our coders to not make things feel shitty. So it's more like a soft cap.
/proc/shake_camera(mob/viewer, duration, strength = 1)
	if(!viewer || !viewer.client || duration < 1)
		return
	var/client/client = viewer.client
	var/oldx = client.pixel_x
	var/oldy = client.pixel_y
	var/max_x = strength * ICON_SIZE_X
	var/max_y = strength * ICON_SIZE_Y
	var/min_x = -(strength * ICON_SIZE_X)
	var/min_y = -(strength * ICON_SIZE_Y)

	//How much time to allot for each pixel moved
	var/time_scalar = (1 / ICON_SIZE_ALL) * TILES_PER_SECOND
	var/last_x = oldx
	var/last_y = oldy

	var/time_spent = 0
	while(time_spent < duration)
		//Get a random pos in our box
		var/x_pos = rand(min_x, max_x) + oldx
		var/y_pos = rand(min_y, max_y) + oldy

		//We take the smaller of our two distances so things still have the propencity to feel somewhat jerky
		var/time = round(max(min(abs(last_x - x_pos), abs(last_y - y_pos)) * time_scalar, 1))

		if(time_spent == 0)
			animate(client, pixel_x = x_pos, pixel_y=y_pos, time = time)
		else
			animate(pixel_x = x_pos, pixel_y = y_pos, time = time)

		last_x = x_pos
		last_y = y_pos
		//We go based on time spent, so there is a chance we'll overshoot our duration. Don't care
		time_spent += time

	animate(pixel_x = oldx, pixel_y = oldy, time = 3)

#undef TILES_PER_SECOND

/proc/findname(msg)
	for(var/mob/M in GLOB.mob_list)
		if(M.real_name == text("[msg]"))
			return 1
	return 0

/mob/proc/abiotic(full_body = FALSE)
	if(full_body && ((l_hand && !(l_hand.item_flags & ABSTRACT)) || (r_hand && !(r_hand.item_flags & ABSTRACT)) || (back || wear_mask)))
		return TRUE

	if((l_hand && !(l_hand.item_flags & ABSTRACT)) || (r_hand && !(r_hand.item_flags & ABSTRACT)))
		return TRUE

	return FALSE

//converts intent-strings into numbers and back
GLOBAL_LIST_INIT(intents, list(INTENT_HELP,INTENT_DISARM,INTENT_GRAB,INTENT_HARM))
/proc/intent_numeric(argument)
	if(istext(argument))
		switch(argument)
			if(INTENT_HELP)		return 0
			if(INTENT_DISARM)	return 1
			if(INTENT_GRAB)		return 2
			else			return 3
	else
		switch(argument)
			if(0)			return INTENT_HELP
			if(1)			return INTENT_DISARM
			if(2)			return INTENT_GRAB
			else			return INTENT_HARM

//change a mob's act-intent. Input the intent as a string such as "help" or use "right"/"left
/mob/proc/a_intent_change(input as text)
	if(can_change_intents)
		if(ishuman(src) || isalienadult(src) || isbrain(src) || isdevil(src) || isswarmer(src))
			switch(input)
				if(INTENT_HELP,INTENT_DISARM,INTENT_GRAB,INTENT_HARM)
					a_intent = input
				if("right")
					a_intent = intent_numeric((intent_numeric(a_intent)+1) % 4)
				if("left")
					a_intent = intent_numeric((intent_numeric(a_intent)+3) % 4)
			if(hud_used?.action_intent)
				hud_used.action_intent.icon_state = "[a_intent]"

		else if(isrobot(src) || islarva(src) || isanimal(src) || isAI(src))
			switch(input)
				if(INTENT_HELP)
					a_intent = INTENT_HELP
				if(INTENT_HARM)
					a_intent = INTENT_HARM
				if("right","left")
					a_intent = intent_numeric(intent_numeric(a_intent) - 3)
			if(hud_used?.action_intent)
				if(a_intent == INTENT_HARM)
					hud_used.action_intent.icon_state = "harm"
				else
					hud_used.action_intent.icon_state = "help"

GAME_VERB(/mob/living, mob_sleep, "Спать", VERB_CATEGORY_IC)

	if(IsSleeping())
		to_chat(src, span_notice("Вы уже спите."))
		return
	else
		if(tgui_alert(src, "You sure you want to sleep for a while?", "Sleep", list("Yes", "No")) == "Yes")
			SetSleeping(40 SECONDS) //Short nap

/proc/get_multitool(mob/user as mob)
	// Get tool
	var/obj/item/multitool/P
	if(isrobot(user) || ishuman(user))
		P = user.get_active_hand()
	else if(isAI(user))
		var/mob/living/silicon/ai/AI=user
		P = AI.aiMulti

	if(!istype(P))
		return null
	return P

/proc/get_both_hands(mob/living/carbon/M)
	return list(M.l_hand, M.r_hand)

//Direct dead say used both by emote and say
//It is somewhat messy. I don't know what to do.
//I know you can't see the change, but I rewrote the name code. It is significantly less messy now
/**
 * Shows a message in the dead chat to the dead, and to the staff who read that chat while alive.
 *
 * Arguments:
 * * message - The text after the name of the speaker
 * * subject - The mob that speaks; without it the message has no name
 * * confidential - TRUE if a staff member wrote the message. What staff see is marked confidential in any case, because it shows the key
 */
/proc/say_dead_direct(message, mob/subject = null, confidential = FALSE)
	confidential ||= IsAdminAdvancedProcCall()
	var/name
	var/keyname
	if(subject?.client)
		var/client/C = subject.client
		keyname = (C.holder && C.holder.fakekey) ? C.holder.fakekey : C.key
		if(C.mob) //Most of the time this is the dead/observer mob; we can totally use him if there is no better name
			var/mindname
			var/realname = C.mob.real_name
			if(C.mob.mind)
				mindname = C.mob.mind.name
				if(C.mob.mind.original_mob_name)
					realname = C.mob.mind.original_mob_name
			if(mindname && mindname != realname)
				name = "[realname] died as [mindname]"
			else
				name = realname

	for(var/mob/M in GLOB.player_list)
		if(M.client && ((!isnewplayer(M) && M.stat == DEAD) || check_rights(R_ADMIN|R_MOD, FALSE, M)) && M.get_preference(PREFTOGGLE_CHAT_DEAD))
			var/follow
			var/lname
			var/display = get_display_key(subject?.client)
			if(subject)
				if(subject != M)
					follow = "([ghost_follow_link(subject, ghost=M)]) "
				if(M.stat != DEAD && check_rights(R_ADMIN|R_MOD, FALSE, M))
					follow = "([admin_jump_link(subject)]) "
				var/mob/dead/observer/DM
				if(isobserver(subject))
					DM = subject
				if(check_rights(R_ADMIN|R_MOD, FALSE, M))							// What admins see
					lname = "[keyname][display == ANON_KEY ? "\[ANON\]" : ""] ([name])"
				else if(DM)									// Non-anons
					lname = "[display] ([name])"
				else 										// Everyone else (dead people who didn't ghost yet, etc.)
					lname = name
				lname = "[span_name("[lname]")] "
			to_chat(M, span_deadsay("[follow][lname][message]"), confidential = confidential || check_rights(R_ADMIN|R_MOD, FALSE, M))

/proc/notify_ghosts(message, ghost_sound = null, enter_link = null, title = null, atom/source = null, image/alert_overlay = null, flashwindow = TRUE, action = NOTIFY_JUMP) //Easy notification of ghosts.
	for(var/mob/dead/observer/ghost in GLOB.player_list)
		if(ghost.client)
			to_chat(ghost, span_ghostalert("[message][(enter_link) ? " [enter_link]" : ""]"))
			if(ghost_sound)
				SEND_SOUND(ghost, sound(ghost_sound))
			if(flashwindow)
				window_flash(ghost.client)
			if(source)
				var/atom/movable/screen/alert/notify_action/toast = ghost.throw_alert(
					category = "[source.UID()]_notify_action",
					type = /atom/movable/screen/alert/notify_action,
				)
				if(toast)
					if(ghost.client.prefs && ghost.client.prefs.UI_style)
						toast.icon = ui_style2icon(ghost.client.prefs.UI_style)
					if(title)
						toast.name = title
					toast.desc = message
					toast.action = action
					toast.target_ref = WEAKREF(source)
					if(!alert_overlay)
						var/old_layer = source.layer
						var/old_plane = source.plane
						source.layer = FLOAT_LAYER
						source.plane = FLOAT_PLANE
						toast.add_overlay(source)
						source.layer = old_layer
						source.plane = old_plane
					else
						alert_overlay.layer = FLOAT_LAYER
						alert_overlay.plane = FLOAT_PLANE
						toast.add_overlay(alert_overlay)

/**
 * Checks if a mob's ghost can reenter their body or not. Used to check for DNR or AntagHUD.
 *
 * Returns FALSE if there is a ghost, and it can't reenter the body. Returns TRUE otherwise.
 */
/mob/proc/ghost_can_reenter()
	var/mob/dead/observer/ghost = get_ghost(TRUE)
	if(ghost && !ghost.can_reenter_corpse)
		return FALSE
	return TRUE

/mob/proc/switch_to_camera(obj/machinery/camera/C)
	if(!C.can_use() || incapacitated || (get_dist(C, src) > 1 || machine != src || !has_vision()))
		return FALSE
	check_eye(src)
	return TRUE

/mob/proc/rename_character(oldname, newname)
	if(!newname)
		return 0
	real_name = newname
	name = newname
	if(mind)
		mind.name = newname
	if(dna)
		dna.real_name = real_name

	if(oldname)
		//update the datacore records! This is goig to be a bit costly.
		for(var/list/L in list(GLOB.data_core.general, GLOB.data_core.medical, GLOB.data_core.security, GLOB.data_core.locked))
			for(var/datum/data/record/R in L)
				if(R.fields["name"] == oldname)
					R.fields["name"] = newname
					if(length(R.fields["id"]) == 32)
						R.fields["id"] = md5("[newname][mind.assigned_role]")
					break

		//update our pda and id if we have them on our person
		var/list/searching = get_all_contents()
		var/search_id = 1
		var/search_pda = 1

		for(var/A in searching)
			if(search_id && is_id_card(A))
				var/obj/item/card/id/ID = A
				if(ID.registered_name == oldname)
					ID.registered_name = newname
					ID.update_label(newname)
					ID.RebuildHTML()
					if(!search_pda)	break
					search_id = 0

			else if(search_pda && is_pda(A))
				var/obj/item/pda/PDA = A
				if(PDA.owner == oldname)
					PDA.update_owner_name(newname)
					PDA.name = "PDA-[newname] ([PDA.ownjob])"
					if(!search_id)	break
					search_pda = 0

		//Fixes renames not being reflected in objective text
		var/length
		var/pos
		for(var/datum/objective/objective in GLOB.all_objectives)
			if(!mind || objective.target != mind)
				continue
			length = length_char(oldname)
			pos = findtextEx_char(objective.explanation_text, oldname)
			objective.explanation_text = copytext_char(objective.explanation_text, 1, pos)+newname+copytext_char(objective.explanation_text, pos+length)
	return 1

/mob/proc/rename_self(role, allow_numbers = FALSE, force = FALSE)
	spawn(0)
		var/oldname = real_name

		var/time_passed = world.time
		var/newname

		for(var/i=1,i<=3,i++)	//we get 3 attempts to pick a suitable name.
			if(force)
				newname = tgui_input_text(src, "Выберите новое имя.", "Смена имени", oldname)
			else
				newname = tgui_input_text(src, "Вы [role]. Не хотите поменять своё имя на другое? У вас есть 3 минуты для выбора нового имени.", "Смена имени", oldname, timeout = 3 MINUTES)
			if(((world.time - time_passed) > 1800) && !force)
				tgui_alert(src, "К сожалению, время для выбора имени кончилось. Если вы киборг, используйте команду «Namepick»; иначе — «Adminhelp».", "Смена имени")
				return	//took too long
			newname = reject_bad_name(newname,allow_numbers)	//returns null if the name doesn't meet some basic requirements. Tidies up a few other things like bad-characters.

			for(var/mob/living/M in GLOB.player_list)
				if(M == src)
					continue
				if(!newname || M.real_name == newname)
					newname = null
					break
			if(newname)
				break	//That's a suitable name!
			to_chat(src, "Извините, но это имя не подходит для роли «[role]». Возможно, оно слишком длинное или короткое, содержит неподходящие символы, либо уже занято.")

		if(!newname)	//we'll stick with the oldname then
			return

		rename_character(oldname, newname)

/proc/cultslur(n) // Inflicted on victims of a stun talisman
	var/phrase = html_decode(n)
	var/leng = length_char(phrase)
	var/counter=length_char(phrase)
	var/newphrase=""
	var/newletter=""
	while(counter>=1)
		newletter=copytext_char(phrase,(leng-counter)+1,(leng-counter)+2)
		if(rand(1,2)==2)
			if(lowertext(newletter)=="o")
				newletter="u"
			if(lowertext(newletter)=="t")
				newletter="ch"
			if(lowertext(newletter)=="a")
				newletter="ah"
			if(lowertext(newletter)=="u")
				newletter="oo"
			if(lowertext(newletter)=="c")
				newletter=" NAR "
			if(lowertext(newletter)=="s")
				newletter=" SIE "
			if(lowertext(newletter)=="о")
				newletter="у"
			if(lowertext(newletter)=="т")
				newletter="ч"
			if(lowertext(newletter)=="а")
				newletter="ах"
			if(lowertext(newletter)=="у")
				newletter="уу"
			if(lowertext(newletter)=="ц")
				newletter=" НАР "
			if(lowertext(newletter)=="с")
				newletter=" СИ "
		if(rand(1,4)==4)
			if(newletter==" ")
				newletter=" no hope... "
			if(newletter=="H")
				newletter=" IT COMES... "
			if(newletter=="Х")
				newletter=" ИДЁТ... "

		switch(rand(1,15))
			if(1)
				newletter="'"
			if(2)
				newletter+="agn"
			if(3)
				newletter="fth"
			if(4)
				newletter="nglu"
			if(5)
				newletter="glor"
			else
				pass()
		newphrase+="[newletter]";counter-=1
	return newphrase

/mob/proc/clockslur(n)
	var/phrase = html_decode(n)
	var/leng = length_char(phrase)
	var/counter=length_char(phrase)
	var/newphrase=""
	var/newletter=""
	while(counter>=1)
		newletter=copytext_char(phrase,(leng-counter)+1,(leng-counter)+2)
		if(rand(1,2)==2)
			if(lowertext(newletter)=="o")
				newletter="UL"
			if(lowertext(newletter)=="n")
				newletter="n-q"
			if(lowertext(newletter)=="a")
				newletter="aha"
			if(lowertext(newletter)=="u")
				newletter="u-"
			if(lowertext(newletter)=="i")
				newletter=" KI "
			if(lowertext(newletter)=="r")
				newletter=" RAT "
			if(lowertext(newletter)=="t")
				newletter=" TV "
			if(lowertext(newletter)=="v")
				newletter=" VAR "
			if(lowertext(newletter)=="о")
				newletter="УЛ"
			if(lowertext(newletter)=="н")
				newletter="н-к"
			if(lowertext(newletter)=="а")
				newletter="аха"
			if(lowertext(newletter)=="у")
				newletter="у-"
			if(lowertext(newletter)=="и")
				newletter=" КИ "
			if(lowertext(newletter)=="р")
				newletter=" РАТ "
			if(lowertext(newletter)=="т")
				newletter=" ТВ "
			if(lowertext(newletter)=="в")
				newletter=" ВАР "
		if(rand(1,4)==4)
			if(newletter==" ")
				newletter=" light... "
			if(newletter=="П")
				newletter=" ПРОСНИСЬ... "
			if(newletter=="К")
				newletter=" УВИДЬ... "
		switch(rand(1,15))
			if(1)
				newletter="'"
			if(2)
				newletter+="n-ta"
			if(3)
				newletter="sg-u"
			if(4)
				newletter="a'tyh"
			if(5)
				newletter="t,ybe"
			else
				pass()
		newphrase+="[newletter]";counter-=1
	return rot13(newphrase)

/mob/proc/get_preference(toggleflag)
	if(!client)
		return FALSE
	if(!client.prefs)
		. = FALSE
		CRASH("Mob '[src]', ckey '[ckey]' is missing a prefs datum on the client!")
	// Cast to 1/0
	return !!(client.prefs.toggles & toggleflag)

/**
 * Helper proc to determine if a mob can use emotes that make sound or not.
 */
/mob/proc/can_use_audio_emote(intentional)
	var/emote_status = intentional ? audio_emote_cd_status : audio_emote_unintentional_cd_status
	switch(emote_status)
		if(EMOTE_INFINITE)  // Spam those emotes
			return TRUE
		if(EMOTE_ADMIN_BLOCKED)  // Cooldown emotes were disabled by an admin, prevent use
			return FALSE
		if(EMOTE_ON_COOLDOWN)	// Already on CD, prevent use
			return FALSE
		if(EMOTE_READY)
			return TRUE

	CRASH("Invalid emote type")

/**
 * Start the cooldown for an emote that plays audio.
 *
 * Arguments:
 * * intentional - Whether or not the user deliberately triggered this emote.
 * * cooldown - The amount of time that should be waited before any other audio emote can fire.
 */
/mob/proc/start_audio_emote_cooldown(intentional, cooldown = AUDIO_EMOTE_COOLDOWN)
	if(!can_use_audio_emote(intentional))
		return FALSE

	var/cooldown_source = intentional ? audio_emote_cd_status : audio_emote_unintentional_cd_status

	if(cooldown_source == EMOTE_READY)
		// we do have to juggle between cooldowns a little bit, but this lets us keep them on separate cooldowns so
		// a user screaming every five seconds doesn't prevent them from sneezing.
		if(intentional)
			audio_emote_cd_status = EMOTE_ON_COOLDOWN	// Starting cooldown
		else
			audio_emote_unintentional_cd_status = EMOTE_ON_COOLDOWN
		addtimer(CALLBACK(src, PROC_REF(on_audio_emote_cooldown_end), intentional), cooldown)
	return TRUE  // proceed with emote

/mob/proc/on_audio_emote_cooldown_end(intentional)
	if(intentional)
		if(audio_emote_cd_status == EMOTE_ON_COOLDOWN)
			// only reset to ready if we're in a cooldown state
			audio_emote_cd_status = EMOTE_READY
	else
		if(audio_emote_unintentional_cd_status == EMOTE_ON_COOLDOWN)
			audio_emote_unintentional_cd_status = EMOTE_READY

/proc/stat_to_text(stat)
	switch(stat)
		if(CONSCIOUS)
			return "conscious"
		if(UNCONSCIOUS)
			return "unconscious"
		if(DEAD)
			return "dead"

// Used to make sure that a player has a valid job preference setup, used to knock players out of eligibility for anything if their prefs don't make sense.
// A "valid job preference setup" in this situation means at least having one job set to low, or not having "return to lobby" enabled
// Prevents "antag rolling" by setting antag prefs on, all jobs to never, and "return to lobby if preferences not availible"
// Doing so would previously allow you to roll for antag, then send you back to lobby if you didn't get an antag role
// This also does some admin notification and logging as well
/mob/proc/has_valid_preferences()
	if(!client)
		return FALSE //Not sure how this would get run without the mob having a client, but let's just be safe.
	if(client.prefs.alternate_option != RETURN_TO_LOBBY)
		return TRUE
	// If they have antags enabled, they're potentially doing this on purpose instead of by accident. Notify admins if so.
	var/has_antags = FALSE
	if(length(client.prefs.be_special) > 0)
		has_antags = TRUE
	if(!client.prefs.check_any_job())
		to_chat(src, span_danger("You have no jobs enabled, along with return to lobby if job is unavailable. This makes you ineligible for any round start role, please update your job preferences."))
		if(has_antags)
			log_admin("[src.ckey] just got booted back to lobby with no jobs, but antags enabled.")
			message_admins("[src.ckey] just got booted back to lobby with no jobs enabled, but antag rolling enabled. Likely antag rolling abuse.")
		return FALSE //This is the only case someone should actually be completely blocked from antag rolling as well
	return TRUE

/mob/proc/can_pass_adjacent(atom/adjacent, list/types_to_exclude)
	if(!isturf(loc))
		return FALSE
	if(!adjacent)
		return FALSE
	if(!isturf(adjacent))
		adjacent = get_turf(adjacent)
		if(!adjacent)
			return FALSE
	if(loc == adjacent)
		return TRUE
	if(!in_range(src, adjacent))
		return FALSE
	var/border_dir = get_dir(adjacent, src)
	if(!is_type_in_list(adjacent, types_to_exclude) && !adjacent.CanPass(src, border_dir))
		return FALSE
	for(var/atom/check_atom as anything in adjacent)
		if(is_type_in_list(check_atom, types_to_exclude))
			continue
		if(!check_atom.CanPass(src, border_dir))
			return FALSE
	return TRUE

/// Takes in an associated list (key `/datum/action` typepaths, value is the AI blackboard key) and handles granting the action and adding it to the mob's AI controller blackboard.
/// This is only useful in instances where you don't want to store the reference to the action on a variable on the mob.
/mob/proc/grant_actions_by_list(list/input)
	if(length(input) <= 0)
		return

	for(var/action in input)
		var/datum/action/ability = new action(src)
		ability.Grant(src)

/**
 * More or less ran_zone, but only returns bodyzones that the mob /actually/ has.
 *
 * * blacklisted_parts - allows you to specify zones that will not be chosen. eg: list(BODY_ZONE_CHEST, BODY_ZONE_R_LEG)
 * * * !!!! blacklisting BODY_ZONE_CHEST is really risky since it's the only bodypart guarunteed to ALWAYS exists  !!!!
 * * * !!!! Only do that if you're REALLY CERTAIN they have limbs, otherwise we'll CRASH() !!!!
 *
 * * ran_zone has a base prob(80) to return the base_zone (or if null, BODY_ZONE_CHEST) vs something in our generated list of limbs.
 * * this probability is overriden when either blacklisted_parts contains BODY_ZONE_CHEST and we aren't passed a base_zone (since the default fallback for ran_zone would be the chest in that scenario), or if even_weights is enabled.
 * * you can also manually adjust this probability by altering base_probability
 *
 * * even_weights - ran_zone has a 40% chance (after the prob(80) mentioned above) of picking a limb, vs the torso & head which have an additional 10% chance.
 * * Setting even_weight to TRUE will make it just a straight up pick() between all possible bodyparts.
 *
 */
/mob/proc/get_random_valid_zone(base_zone, base_probability = 80, list/blacklisted_parts, even_weights, bypass_warning)
	return BODY_ZONE_CHEST //even though they don't really have a chest, let's just pass the default of check_zone to be safe.

/mob/living/carbon/human/get_random_valid_zone(base_zone, base_probability = 80, list/blacklisted_parts, even_weights, bypass_warning)
	var/list/limbs = list()
	for(var/obj/item/organ/external/part as anything in bodyparts)
		var/limb_zone = part.limb_zone //cache the zone since we're gonna check it a ton.
		if(limb_zone in blacklisted_parts)
			continue
		if(even_weights)
			limbs[limb_zone] = 1
			continue
		if(limb_zone == BODY_ZONE_CHEST || limb_zone == BODY_ZONE_HEAD)
			limbs[limb_zone] = 1
		else
			limbs[limb_zone] = 4

	if(base_zone && !(check_zone(base_zone) in limbs))
		base_zone = null //check if the passed zone is infact valid

	var/chest_blacklisted
	if(BODY_ZONE_CHEST in blacklisted_parts)
		chest_blacklisted = TRUE
		if(bypass_warning && !length(limbs))
			CRASH("limbs is empty and the chest is blacklisted. this may not be intended!")
	return (((chest_blacklisted && !base_zone) || even_weights) ? pick_weight_classic(limbs) : ran_zone(base_zone, base_probability, limbs))
