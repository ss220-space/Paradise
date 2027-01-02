/datum/emote/living
	abstract_type = /datum/emote/living
	mob_type_allowed_typecache = /mob/living
	mob_type_blacklist_typecache = list(
		/mob/living/carbon/brain,	// nice try
		/mob/living/captive_brain,
		/mob/living/silicon,
		/mob/living/simple_animal/bot,
		/mob/living/simple_animal/slime,
	)
	message_postfix = " на %t."

/datum/emote/living/should_play_sound(mob/user, intentional)
	if(user.mind && HAS_MIND_TRAIT(user, TRAIT_MIMING))
		return FALSE  // shh
	return ..()

/datum/emote/living/blush
	name = "Краснеть"
	key = "blush"
	key_third_person = "blushes"
	message = "красне%(ет,ют)%."

/datum/emote/living/bow
	name = "Поклониться"
	key = "bow"
	key_third_person = "bows"
	message = "кланя%(ет,ют)%ся."
	message_postfix = " %t."
	message_param = EMOTE_PARAM_USE_POSTFIX

/datum/emote/living/burp
	name = "Рыгнуть"
	key = "burp"
	key_third_person = "burps"
	message = "отрыгива%(ет,ют)%."
	message_mime = "довольно противно открыва%(ет,ют)% рот."
	emote_type = EMOTE_AUDIBLE
	muzzled_noises = list("своеобразные")

/datum/emote/living/choke
	name = "Подавиться"
	key = "choke"
	key_third_person = "chokes"
	message = "подавил%(ся,ась,ось,ись)%!"
	message_mime = "отчаянно хвата%(ет,ют)%ся за горло!"
	emote_type = EMOTE_AUDIBLE
	muzzled_noises = list("гортанные", "громкие")
	age_based = TRUE
	cooldown = 5 SECONDS

/datum/emote/living/choke/get_sound(mob/living/carbon/human/user)
	if(ishuman(user) && user.dna?.species)
		if(user.gender == FEMALE)
			. = safepick(user.dna.species.female_choke_sound)
		else
			. = safepick(user.dna.species.male_choke_sound)
	if(!.)
		return ..()

/datum/emote/living/collapse
	name = "Рухнуть"
	key = "collapse"
	key_third_person = "collapses"
	message = "пада%(ет,ют)% без сознания!"

/datum/emote/living/collapse/run_emote(mob/living/user, params, type_override, intentional)
	. = ..()
	if(.)
		user.Paralyse(4 SECONDS)

/datum/emote/living/dance
	name = "Танцевать"
	key = "dance"
	key_third_person = "dances"
	message = "радостно танцу%(ет,ют)%."
	hands_use_check = TRUE
	cooldown = 5 SECONDS
	var/dance_time = 3 SECONDS

/datum/emote/living/dance/run_emote(mob/living/user, params, type_override, intentional)
	. = ..()
	if(. && istype(user))
		var/obj/structure/table/table = locate() in user.loc
		if(table)
			table.clumse_stuff(user)

		user.spin(dance_time, pick(0.1 SECONDS, 0.2 SECONDS))
		user.do_jitter_animation(rand(8 SECONDS, 16 SECONDS), dance_time / 4)

/datum/emote/living/jump
	name = "Прыгать"
	key = "jump"
	key_third_person = "jumps"
	message = "прыга%(ет,ют)%!"
	audio_cooldown = EMOTE_COOLDOWN
	muzzle_ignore = TRUE
	hands_use_check = TRUE

/datum/emote/living/jump/run_emote(mob/user, params, type_override, intentional)
	. = ..()
	jump_animation(user)

/datum/emote/living/jump/proc/jump_animation(mob/user)
	var/original_transform = user.transform
	animate(user, transform = user.transform.Translate(0, 4), time = 0.1 SECONDS, flags = ANIMATION_PARALLEL)
	animate(transform = original_transform, time = 0.1 SECONDS)

/datum/emote/living/jump/get_sound(mob/user)
	return 'sound/weapons/thudswoosh.ogg'

/datum/emote/living/jump/can_run_emote(mob/user, status_check = TRUE, intentional)
	. = ..()
	if(. && ishuman(user) && !check_legs(user))
		return FALSE

/datum/emote/living/proc/check_legs(mob/living/carbon/human/human_for_check, leg_amount = 1)
	if(!human_for_check.get_organ(BODY_ZONE_PRECISE_R_FOOT) && !human_for_check.get_organ(BODY_ZONE_PRECISE_L_FOOT)) // At least 1 foot required
		return FALSE
	return TRUE

/datum/emote/living/deathgasp
	name = "Предсмертный вздох"
	key = "deathgasp"
	key_third_person = "deathgasps"
	emote_type = EMOTE_AUDIBLE|EMOTE_VISIBLE  // make sure deathgasp gets runechatted regardless
	age_based = TRUE
	cooldown = 60 SECONDS
	volume = 40
	unintentional_stat_allowed = DEAD
	muzzle_ignore = TRUE // makes sure that sound is played upon death
	bypass_unintentional_cooldown = TRUE  // again, this absolutely MUST play when a user dies, if it can.
	message = "замира%(ет,ют)% с пустым, безжизненным взглядом..."
	message_robot = "вздрагива%(ет,ют)% и гас%(нет,нут)%..."
	message_AI = "мерца%(ет,ют)% и замолка%(ет,ют)%..."
	message_alien = "изда%(ёт,ют)% хрип и истека%(ет,ют)% зелёной кровью..."
	message_larva = "шип%(ит,ят)% и обмяка%(ет,ют)%..."
	message_monkey = "визж%(ит,ят)% и затиха%(ет,ют)%..."
	message_simple = "переста%(ёт,ют)% двигаться..."

	mob_type_blacklist_typecache = list(
		/mob/living/carbon/brain,
		/mob/living/captive_brain,
	)

/datum/emote/living/deathgasp/select_message_type(mob/user, msg, intentional)
	if(ishuman(user))
		. = user.dna?.species?.death_message
	else if(isalien(user))
		var/mob/living/carbon/alien/alien = user
		. = alien.death_message
	else if(is_simple_animal(user))
		var/mob/living/simple_animal/animal = user
		. = animal.deathmessage	// TODO: translate all death messages
	if(!.)
		return ..()

/datum/emote/living/deathgasp/should_play_sound(mob/user, intentional)
	if(user.is_muzzled() && intentional)
		return FALSE
	return ..()

/datum/emote/living/deathgasp/get_sound(mob/living/user)
	if(ishuman(user) && user.dna?.species)
		var/mob/living/carbon/human/human = user
		. = safepick(human.dna.species.death_sounds)

	else if(isalien(user))
		var/mob/living/carbon/alien/alien = user
		. = alien.death_sound

	else if(issilicon(user))
		var/mob/living/silicon/silicon = user
		. = silicon.death_sound

	else if(is_simple_animal(user))
		var/mob/living/simple_animal/animal = user
		. = animal.death_sound

	if(!.)
		return ..()

/datum/emote/living/deathgasp/play_sound_effect(mob/living/carbon/human/user, intentional, sound_path, sound_volume)
	if(!ishuman(user))
		return ..()
	// special handling here: we don't want monkeys' gasps to sound through walls so you can actually walk past xenobio
	playsound(user.loc, sound_path, sound_volume, TRUE, -8, frequency = user.get_age_pitch(), ignore_walls = !isnull(user.mind))

/datum/emote/living/drool
	name = "Нести чепуху"
	key = "drool"
	key_third_person = "drools"
	message = "нес%(ёт,ут)% чепуху."
	unintentional_stat_allowed = UNCONSCIOUS

/datum/emote/living/quiver
	name = "Трепетать"
	key = "quiver"
	key_third_person = "quivers"
	message = "трепещ%(ет,ут)%."
	unintentional_stat_allowed = UNCONSCIOUS

/datum/emote/living/frown
	name = "Хмуриться"
	key = "frown"
	key_third_person = "frowns"
	message = "хмур%(ит,ят)%ся."
	message_postfix = ", смотря на %t."
	message_param = EMOTE_PARAM_USE_POSTFIX

/datum/emote/living/gag
	name = "Выворачивать наизнанку"
	key = "gag"
	key_third_person = "gags"
	message = "выворачивает."
	message_mime = "кажется выворачивает."
	message_param = EMOTE_PARAM_USE_POSTFIX
	emote_type = EMOTE_AUDIBLE
	muzzled_noises = list("рвотные", "громкие")

/datum/emote/living/glare
	name = "Свирепо смотреть"
	key = "glare"
	key_third_person = "glares"
	message = "свирепо смотр%(ит,ят)%."
	message_param = EMOTE_PARAM_USE_POSTFIX

/datum/emote/living/grin
	name = "Оскалиться в улыбке"
	key = "grin"
	key_third_person = "grins"
	message = "скал%(ит,ят)%ся в улыбке."
	message_postfix = ", смотря на %t."
	message_param = EMOTE_PARAM_USE_POSTFIX

/datum/emote/living/grimace
	name = "Гримасничать"
	key = "grimace"
	key_third_person = "grimaces"
	message = "гримаснича%(ет,ют)%."

/datum/emote/living/look
	name = "Смотреть"
	key = "look"
	key_third_person = "looks"
	message = "смотр%(ит,ят)%."
	message_param = EMOTE_PARAM_USE_POSTFIX

/datum/emote/living/bshake
	name = "Трястись"
	key = "bshake"
	key_third_person = "bshakes"
	message = "тряс%(ёт,ут)%ся."
	unintentional_stat_allowed = UNCONSCIOUS

/datum/emote/living/bshake/run_emote(mob/living/user, params, type_override, intentional)
	. = ..()
	if(!.)
		return FALSE
	user.Jitter(5 SECONDS)

/datum/emote/living/shudder
	name = "Содрогнуться"
	key = "shudder"
	key_third_person = "shudders"
	message = "содрога%(ет,ют)%ся."
	unintentional_stat_allowed = UNCONSCIOUS

/datum/emote/living/point
	name = "Указать пальцем"
	key = "point"
	key_third_person = "points"
	message = "указыва%(ет,ют)%."
	message_param = EMOTE_PARAM_USE_POSTFIX
	hands_use_check = TRUE

/datum/emote/living/point/act_on_target(mob/user, target)
	if(!target)
		return
	user.pointed(target)

/datum/emote/living/point/run_emote(mob/living/carbon/human/user, params, type_override, intentional)
	// again, /tg/ has some flavor when pointing (like if you only have one leg) that applies debuffs
	// but it's so common that seems unnecessary here
	message_param = initial(message_param) // reset
	if(ishuman(user) && user.usable_hands == 0)
		if(user.usable_legs != 0)	// MY LEEEG!
			message_param = "пыта%(ет,ют)%ся указать ногой на %t."
		else
			// nugget
			message_param = "[span_userdanger("ударя%(ет,ют)%ся головой об пол")], пытаясь указать на %t."
	return ..()

/datum/emote/living/pout
	name = "Надуть губы"
	key = "pout"
	key_third_person = "pouts"
	message = "надува%(ет,ют)% губы."

/datum/emote/living/scream
	name = "Кричать"
	key = "scream"
	key_third_person = "screams"
	message = "крич%(ит,ат)%!"
	message_mime = "делает вид, что крич%(ит,ат)%!"
	message_simple = "скул%(ит,ят)%."
	message_alien = "рыч%(ит,ат)%!"
	emote_type = EMOTE_AUDIBLE|EMOTE_MOUTH
	mob_type_blacklist_typecache = list(
		// Humans and silicons get specialized scream.
		/mob/living/carbon/human,
		/mob/living/silicon,
		/mob/living/captive_brain,
		/mob/living/simple_animal/slime,
	)
	vary = TRUE
	volume = 80
	use_sound_tokens = TRUE

/datum/emote/living/scream/get_sound(mob/living/user)
	if(isalien(user))
		return 'sound/voice/hiss5.ogg'
	return ..()

/datum/emote/living/shake
	name = "Трясти головой"
	key = "shake"
	key_third_person = "shakes"
	message = "тряс%(ёт,ут)% головой."

/datum/emote/living/shiver
	name = "Дрожать"
	key = "shiver"
	key_third_person = "shivers"
	message = "дрож%(ит,ат)%."
	unintentional_stat_allowed = UNCONSCIOUS

/datum/emote/living/sigh
	name = "Вздохнуть"
	key = "sigh"
	key_third_person = "sighs"
	message = "вздыха%(ет,ют)%."
	message_mime = "кажется вздыха%(ет,ют)%."
	muzzled_noises = list("тихие")
	emote_type = EMOTE_AUDIBLE|EMOTE_MOUTH
	age_based = TRUE
	volume = 70

/datum/emote/living/sigh/get_sound(mob/living/carbon/human/user)
	if(ishuman(user) && user.dna?.species)
		if(user.gender == FEMALE)
			. = safepick(user.dna.species.female_sigh_sound)
		else
			. = safepick(user.dna.species.male_sigh_sound)
	if(!.)
		return ..()

/datum/emote/living/sigh/happy
	name = "Удовлетворённо вздохнуть"
	key = "hsigh"
	key_third_person = "hsighs"
	message = "удовлетворённо вздыха%(ет,ют)%."
	message_mime = "кажется удовлетворённо вздыха%(ет,ют)%."
	muzzled_noises = list("довольные", "удовлетворённые")

/datum/emote/living/sit
	name = "Сесть"
	key = "sit"
	key_third_person = "sits"
	message = "сад%(ит,ят)%ся."

/datum/emote/living/smile
	name = "Улыбнуться"
	key = "smile"
	key_third_person = "smiles"
	message = "улыба%(ет,ют)%ся."
	message_postfix = ", смотря на %t."
	message_param = EMOTE_PARAM_USE_POSTFIX
	species_type_blacklist_typecache = list(/datum/species/skrell)	// they got their own

/datum/emote/living/wsmile
	name = "Слабо улыбнуться"
	key = "wsmile"
	key_third_person = "wsmiles"
	message = "слабо улыба%(ет,ют)%ся."
	message_postfix = ", смотря на %t."
	message_param = EMOTE_PARAM_USE_POSTFIX
	species_type_blacklist_typecache = list(/datum/species/skrell)

/datum/emote/living/smug
	name = "Ухмыльнуться"
	key = "smug"
	key_third_person = "smugs"
	message = "самодовольно ухмыля%(ет,ют)%ся."
	message_postfix = ", смотря на %t."
	message_param = EMOTE_PARAM_USE_POSTFIX

/datum/emote/living/sniff
	name = "Нюхать"
	key = "sniff"
	key_third_person = "sniffs"
	message = "нюха%(ет,ют)%."
	message_mime = "бесшумно втягива%(ет,ют)% воздух."
	emote_type = EMOTE_AUDIBLE
	unintentional_stat_allowed = UNCONSCIOUS
	vary = TRUE
	age_based = TRUE
	volume = 30

/datum/emote/living/sniff/get_sound(mob/living/user)
	if(user.gender == FEMALE)
		return 'sound/voice/sniff_female.ogg'
	return 'sound/voice/sniff_male.ogg'

/datum/emote/living/snore
	name = "Храпеть"
	key = "snore"
	key_third_person = "snores"
	message = "храп%(ит,ят)%."
	message_mime = "крепко сп%(ит,ят)%."
	message_simple = "вороча%(ет,ют)%ся во сне."
	message_robot = "грез%(ит,ят)% об электроовцах..."
	emote_type = EMOTE_AUDIBLE|EMOTE_MOUTH
	volume = 70
	age_based = TRUE

/datum/emote/living/snore/get_sound(mob/living/carbon/human/user)
	if(ishuman(user) && user.dna?.species)
		if(user.gender == FEMALE)
			. = safepick(user.dna.species.female_snore_sound)
		else
			. = safepick(user.dna.species.male_snore_sound)
	if(!.)
		return ..()

/datum/emote/living/nightmare
	name = "Ночной кошмар"
	key = "nightmare"
	message = "содрога%(ет,ют)%ся во сне."
	stat_allowed = UNCONSCIOUS
	max_stat_allowed = UNCONSCIOUS
	unintentional_stat_allowed = UNCONSCIOUS
	max_unintentional_stat_allowed = UNCONSCIOUS

/datum/emote/living/nightmare/run_emote(mob/user, params, type_override, intentional)
	. = ..()
	if(!.)
		return FALSE
	user.dir = pick(GLOB.cardinal)

/datum/emote/living/stare
	name = "Пялиться"
	key = "stare"
	key_third_person = "stares"
	message = "пял%(ит,ят)%ся."
	message_param = EMOTE_PARAM_USE_POSTFIX

/datum/emote/living/strech
	name = "Размять конечности"
	key = "stretch"
	key_third_person = "stretches"
	message = "размина%(ет,ют)% конечности."
	message_robot = "проверя%(ет,ют)% приводы."

/datum/emote/living/sulk
	name = "Дуться"
	key = "sulk"
	key_third_person = "sulks"
	message = "ду%(ет,ют)%ся."

/datum/emote/living/sway
	name = "Кружиться"
	key = "sway"
	key_third_person = "sways"
	message = "умопомрачительно круж%(ит,ат)%ся."

/datum/emote/living/swear
	name = "Ругаться"
	key = "swear"
	key_third_person = "swears"
	message = "руга%(ет,ют)%ся!"
	message_mime = "дела%(ет,ют)% непристойный жест!"
	message_simple = "изда%(ёт,ют)% сердитый шум!"
	message_robot = "изда%(ёт,ют)% серию исключительно оскорбительных сигналов!"
	message_postfix = " в сторону %t!"
	message_param = EMOTE_PARAM_USE_POSTFIX
	emote_type = EMOTE_AUDIBLE|EMOTE_MOUTH
	mob_type_blacklist_typecache = list(
		/mob/living/carbon/brain,
		/mob/living/captive_brain,
		/mob/living/simple_animal/slime,
	)

/datum/emote/living/tilt
	name = "Наклонить голову на бок"
	key = "tilt"
	key_third_person = "tilts"
	message = "наклоня%(ет,ют)% голову на бок."

/datum/emote/living/tremble
	name = "Дрожать в ужасе"
	key = "tremble"
	key_third_person = "trembles"
	message = "дрож%(ит,ат)% в ужасе!"

/datum/emote/living/twitch
	name = "Дёргаться (сильно)"
	key = "twitch"
	key_third_person = "twitches"
	message = "сильно дёрга%(ет,ют)%ся."
	unintentional_stat_allowed = UNCONSCIOUS

/datum/emote/living/twitch_s
	name = "Дёргаться"
	key = "twitch_s"
	message = "дёрга%(ет,ют)%ся."
	unintentional_stat_allowed = UNCONSCIOUS

/datum/emote/living/whimper
	name = "Хныкать"
	key = "whimper"
	key_third_person = "whimpers"
	message = "хныч%(ет,ут)%."
	message_mime = "каж%(ет,ут)%ся ранен%(ым,ой,ым,ыми)%."
	emote_type = EMOTE_AUDIBLE|EMOTE_MOUTH
	muzzled_noises = list("тихие", "жалкие")

/datum/emote/living/surrender
	name = "Сдаться"
	key = "surrender"
	key_third_person = "surrenders"
	message = "поднима%(ет,ют)% руки вверх и сда%(ёт,ют)%ся!"
	emote_type = EMOTE_VISIBLE | EMOTE_AUDIBLE

/datum/emote/living/surrender/run_emote(mob/user, params, type_override, intentional)
	. = ..()
	if(isliving(user))
		var/mob/living/living = user
		living.apply_status_effect(STATUS_EFFECT_CAPITULATED)
		living.remove_status_effect(/datum/status_effect/grouped/surrender)
		SEND_SIGNAL(living, COMSIG_LIVING_GUNPOINT_CANCEL)

/datum/emote/living/custom
	name = "Пользовательская эмоция"
	key = "me"
	key_third_person = "custom"
	message = null
	mob_type_blacklist_typecache = list(
		/mob/living/carbon/brain,	// nice try
		/mob/living/captive_brain,
	)

	// Custom emotes should be able to be forced out regardless of context.
	// It falls on the caller to determine whether or not it should actually be called.
	unintentional_stat_allowed = DEAD

/datum/emote/living/custom/proc/check_invalid(mob/user, input)
	var/static/regex/stop_bad_mime = regex(@"says|exclaims|yells|asks")
	if(stop_bad_mime.Find(input, 1, 1))
		to_chat(user, span_danger("Недопустимая эмоция."))
		return TRUE
	return FALSE

/datum/emote/living/custom/run_emote(mob/user, params, type_override = null, intentional = FALSE)
	var/custom_emote
	var/custom_emote_type

	if(QDELETED(user))
		return FALSE
	else if(user.client && check_mute(user.client.ckey, MUTE_IC))
		to_chat(user, span_boldwarning("Вы не можете отправлять IC сообщения (мут)."), confidential = TRUE)
		return FALSE
	else if(!params)
		// Until the player closes the window, all that the mob says would count as written by staff
		if(user.staff_speech)
			return FALSE
		custom_emote = tgui_input_text(user, "Выберите эмоцию для отображения", "Настройка эмоции")
		if(custom_emote && !check_invalid(user, custom_emote))
			var/type = tgui_alert(user, "Эта эмоция видимая или слышимая?", "Тип эмоции", list("Видимая", "Слышимая"))
			switch(type)
				if("Видимая")
					custom_emote_type = EMOTE_VISIBLE
				if("Слышимая")
					custom_emote_type = EMOTE_AUDIBLE
				else
					to_chat(user, span_warning("Невозможно использовать эту эмоцию — она должна быть либо слышимой, либо видимой."))
					return
	else
		custom_emote = params
		if(type_override)
			custom_emote_type = type_override

	message = custom_emote
	emote_type = custom_emote_type
	. = ..()
	message = initial(message)
	emote_type = initial(emote_type)
