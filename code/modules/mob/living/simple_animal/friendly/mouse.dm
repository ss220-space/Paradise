#define SNIFF 1
#define SHAKE 2
#define SCRATCH 3
#define WASHUP 4

/mob/living/simple_animal/mouse
	name = "mouse"
	real_name = "mouse"
	desc = "Это мелкий грызун, кишащий болезнями."
	gender = FEMALE
	icon_state = "mouse_gray"
	icon_living = "mouse_gray"
	icon_dead = "mouse_gray_dead"
	icon_resting = "mouse_gray_sleep"
	speak = list("Squeek!","SQUEEK!","Squeek?")
	speak_emote = list("пищит", "попискивает")
	emote_hear = list("пищит", "попискивает")
	emote_see = list("бегает кругами", "трясётся", "осматривается")
	var/squeak_sound = 'sound/creatures/mouse_squeak.ogg'
	talk_sound = list('sound/creatures/rat_talk.ogg')
	damaged_sound = list('sound/creatures/rat_wound.ogg')
	death_sound = 'sound/creatures/rat_death.ogg'
	faction = list("neutral", "rodent")
	tts_seed = "Gyro"
	speak_chance = 1
	turns_per_move = 5
	nightvision = 6
	maxHealth = 5
	health = 5
	blood_volume = BLOOD_VOLUME_SURVIVE
	butcher_results = list(/obj/item/reagent_containers/food/snacks/meat/mouse = 1)
	response_help = "гладит"
	response_disarm = "мягко отодвигает"
	response_harm = "топчет"
	density = FALSE
	ventcrawler_trait = TRAIT_VENTCRAWLER_ALWAYS
	pass_flags = PASSTABLE | PASSGRILLE | PASSMOB
	mobility_flags = MOBILITY_FLAGS_REST_CAPABLE_DEFAULT
	mob_size = MOB_SIZE_TINY
	maxbodytemp = 323
	minbodytemp = 223
	atmos_requirements = list("min_oxy" = 16, "max_oxy" = 0, "min_plas" = 0, "max_plas" = 1, "min_co2" = 0, "max_co2" = 5, "min_n2" = 0, "max_n2" = 0)
	can_hide = TRUE
	pass_door_while_hidden = TRUE
	holder_type = /obj/item/holder/mouse
	can_collar = TRUE
	gold_core_spawnable = FRIENDLY_SPAWN
	var/chew_probability = 1
	var/obj/item/mouse_jetpack/jetpack
	var/static/list/animated_mouses = list(
			/mob/living/simple_animal/mouse,
			/mob/living/simple_animal/mouse/brown,
			/mob/living/simple_animal/mouse/white,
			/mob/living/simple_animal/mouse/blobinfected)

/mob/living/simple_animal/mouse/get_ru_names()
	return alist(
		NOMINATIVE = "мышь",
		GENITIVE = "мыши",
		DATIVE = "мыши",
		ACCUSATIVE = "мышь",
		INSTRUMENTAL = "мышью",
		PREPOSITIONAL = "мыши",
	)

/mob/living/simple_animal/mouse/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list(squeak_sound), 100, extrarange = SHORT_RANGE_SOUND_EXTRARANGE, dead_check = TRUE) //as quiet as a mouse or whatever
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

/mob/living/simple_animal/mouse/add_strippable_element()
	AddElement(/datum/element/strippable, GLOB.strippable_mouse_items)

/mob/living/simple_animal/mouse/death(gibbed)
	if(jetpack)
		remove_from_back(null)
	. = ..()

/mob/living/simple_animal/mouse/handle_automated_action()
	if(prob(chew_probability) && isturf(loc))
		var/turf/simulated/floor/our_floor = get_turf(src)
		if(!istype(our_floor))
			return
		var/obj/structure/cable/thing_to_eat = locate() in our_floor
		if(!(thing_to_eat && !HAS_TRAIT(thing_to_eat, TRAIT_UNDERFLOOR) && prob(15)))
			return
		if(thing_to_eat.avail())
			visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] прогрызает [thing_to_eat.declent_ru(ACCUSATIVE)]. [GEND_HIM_HER(src)] конец!"))
			playsound(src, 'sound/effects/sparks2.ogg', 100, TRUE)
			toast() // mmmm toasty.
		else
			visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] прогрызает [thing_to_eat.declent_ru(ACCUSATIVE)]."))
		investigate_log("was chewed through by a mouse at [COORD(our_floor)]", INVESTIGATE_WIRES)
		thing_to_eat.deconstruct()

/mob/living/simple_animal/mouse/handle_automated_speech()
	..()
	if(prob(speak_chance) && !incapacitated)
		playsound(src, squeak_sound, 100, TRUE)

/mob/living/simple_animal/mouse/handle_automated_movement()
	. = ..()
	if(resting)
		if(prob(1))
			set_resting(FALSE, instant = TRUE)
			if(is_available_for_anim())
				do_idle_animation(pick(SNIFF, SCRATCH, SHAKE, WASHUP))
		else if(prob(5))
			custom_emote(EMOTE_AUDIBLE, "соп%(ит,ят)%.")
	else if(prob(0.5))
		set_resting(TRUE, instant = TRUE)

/mob/living/simple_animal/mouse/proc/do_idle_animation(anim)
	ADD_TRAIT(src, TRAIT_IMMOBILIZED, "mouse_animation_trait_[anim]")
	flick("[initial(icon_state)]_idle[anim]",src)
	addtimer(CALLBACK(src, PROC_REF(animation_end), anim), 2 SECONDS)

/mob/living/simple_animal/mouse/proc/animation_end(anim)
	REMOVE_TRAIT(src, TRAIT_IMMOBILIZED, "mouse_animation_trait_[anim]")

/mob/living/simple_animal/mouse/proc/is_available_for_anim()
	. = FALSE
	if(is_type_in_list(src, animated_mouses, FALSE))
		return TRUE

/mob/living/simple_animal/mouse/Initialize(mapload)
	. = ..()
	pixel_x = base_pixel_x + rand(-6, 6)
	pixel_y = base_pixel_y + rand(0, 10)

/mob/living/simple_animal/mouse/update_icons()
	if(!jetpack)
		..()
		return

	icon_state = "[initial(icon_state)]_jet"
	regenerate_icons()

/mob/living/simple_animal/mouse/attack_hand(mob/living/carbon/human/M)
	if(M.a_intent == INTENT_HELP)
		get_scooped(M)
	..()

/mob/living/simple_animal/mouse/bullet_act(obj/projectile/Proj) // No more mouse blocking projectiles
	if(!Proj)
		return -1

	if(Proj?.original == src || (Proj.firer && Proj.firer.a_intent == INTENT_HARM))
		return ..()

	return -1

/mob/living/simple_animal/mouse/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/mouse_jetpack)) // fly me to the moon
		add_fingerprint(user)
		if(place_on_back(I, user))
			return ATTACK_CHAIN_BLOCKED_ALL
		return ATTACK_CHAIN_PROCEED

	return ..()

/mob/living/simple_animal/mouse/proc/place_on_back(obj/item/item_to_add, mob/living/user)
	if(stat != CONSCIOUS)
		to_chat(user, span_warning("У [declent_ru(GENITIVE)] проблемы со здоровьем."))
		return FALSE
	if(jetpack)
		return FALSE
	if(!mind || !is_available_for_anim())
		to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)], похоже, никак не реагирует."))
		return FALSE
	if(!user.drop_transfer_item_to_loc(item_to_add, src))
		return FALSE

	jetpack = item_to_add
	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] надева[PLUR_YOT_YUT(user)] что-то на [declent_ru(ACCUSATIVE)]."),
		span_notice("Вы надеваете на [declent_ru(ACCUSATIVE)] джетпак! Круто!"),
		span_italics("Вы слышите рёв небольшого двигателя.")
	)

	RegisterSignal(src, COMSIG_MOB_GHOSTIZE, PROC_REF(remove_from_back))
	update_icons()
	update_move_type(item_to_add)
	return TRUE

/mob/living/simple_animal/mouse/proc/delayed_jetpack_remove()
	to_chat(src, span_notice("Вы начинаете стягивать джетпак со спины."))
	if(do_after(src, 3 SECONDS, src, NONE))
		remove_from_back(null)

/mob/living/simple_animal/mouse/proc/remove_from_back(mob/living/user)
	SIGNAL_HANDLER

	if(!jetpack || QDELETED(jetpack))
		return

	drop_item_ground(jetpack)

	if(user)
		user.put_in_hands(jetpack, ignore_anim = FALSE)
	else if(prob(85))
		step_rand(jetpack)

	var/removed_item = jetpack
	jetpack = null

	UnregisterSignal(src, COMSIG_MOB_GHOSTIZE)
	update_icons()
	update_move_type(removed_item)

/mob/living/simple_animal/mouse/Process_Spacemove(movement_dir = NONE, continuous_move = FALSE)
	return jetpack ? TRUE : ..()

/mob/living/simple_animal/mouse/proc/update_move_type(obj/item/mouse_jetpack/jetpack)
	if(src.jetpack)
		if(resting)
			set_resting(FALSE, instant = TRUE)

		if(can_hide)
			for(var/datum/action/innate/hide/hide in actions)
				if(layer == hide.layer_to_change_to)
					hide.Activate()
				hide.Remove(src)

		var/datum/action/innate/drop_jetpack/dropjet = new()
		dropjet.Grant(src)

		add_movespeed_modifier(/datum/movespeed_modifier/mouse_jetpack)
		REMOVE_TRAIT(src, initial(ventcrawler_trait), INNATE_TRAIT)
		ADD_TRAIT(src, TRAIT_FORCED_STANDING, UNIQUE_TRAIT_SOURCE(src.jetpack))
	else
		for(var/datum/action/innate/drop_jetpack/dropjet in actions)
			dropjet.Remove(src)

		if(can_hide)
			var/datum/action/innate/hide/hide = new()
			hide.Grant(src)

		remove_movespeed_modifier(/datum/movespeed_modifier/mouse_jetpack)
		ADD_TRAIT(src, initial(ventcrawler_trait), INNATE_TRAIT)
		REMOVE_TRAIT(src, TRAIT_FORCED_STANDING, UNIQUE_TRAIT_SOURCE(jetpack))

/mob/living/simple_animal/mouse/attack_animal(mob/living/simple_animal/M)
	if(iscat(M))
		var/mob/living/simple_animal/pet/cat/C = M
		if(C.friendly && C.eats_mice && C.a_intent == INTENT_HARM)
			apply_damage(15, BRUTE)
			visible_message(span_danger("[M.declent_ru(NOMINATIVE)] [M.attacktext] [declent_ru(ACCUSATIVE)]!"), \
							span_userdanger("[M.declent_ru(NOMINATIVE)] [M.attacktext] [declent_ru(ACCUSATIVE)]!"))
			return
	. = ..()

/mob/living/simple_animal/mouse/pull_constraint(atom/movable/pulled_atom, state, supress_message = FALSE) //Prevents mouse from pulling things
	if(istype(pulled_atom, /obj/item/reagent_containers/food/snacks/cheesewedge))
		return TRUE // Get dem
	if(!supress_message)
		to_chat(src, span_warning("Вы слишком малы, чтобы тащить что-либо, кроме сыра."))
	return FALSE

/mob/living/simple_animal/mouse/proc/on_entered(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER

	mouse_crossed(arrived)

/mob/living/simple_animal/mouse/proc/mouse_crossed(atom/movable/arrived)
	if(!stat && ishuman(arrived))
		to_chat(arrived, span_notice("[get_examine_icon(arrived)] Squeek!"))

/mob/living/simple_animal/mouse/ratvar_act()
	new/mob/living/simple_animal/mouse/clockwork(loc)
	gib()

/mob/living/simple_animal/mouse/proc/toast()
	add_atom_colour("#3A3A3A", FIXED_COLOUR_PRIORITY)
	desc = "Кажется, [GEND_HE_SHE(src)] слегка подгорел[GEND_A_O_I(src)]."
	death()

/mob/living/simple_animal/mouse/proc/splat(obj/item/item, mob/living/user)
	var/temp_state = initial(icon_state)
	icon_dead = "[temp_state]_splat"
	icon_state = "[temp_state]_splat"

	if(prob(50))
		var/turf/location = get_turf(src)
		add_splatter_floor(location)
		if(item)
			item.add_mob_blood(src)
		if(user)
			user.add_mob_blood(src)

/mob/living/simple_animal/mouse/death(gibbed)
	if(gibbed)
		make_remains()

	// Only execute the below if we successfully died
	. = ..(gibbed)
	if(!.)
		return FALSE
	layer = MOB_LAYER

/mob/living/simple_animal/mouse/proc/make_remains()
	var/obj/effect/decal/remains = new /obj/effect/decal/remains/mouse(src.loc)
	remains.pixel_x = pixel_x
	remains.pixel_y = pixel_y

/datum/emote/living/simple_animal/mouse/idle
	name = "Понюхать (мышь)"
	key = "msniff"
	key_third_person = "msniffs"
	message = "нюха%(ет,ют)%!"
	emote_type = EMOTE_AUDIBLE
	muzzled_noises = list("гортанные", "громкие")
	cooldown = 1 MINUTES
	audio_cooldown = 1 MINUTES
	var/anim_type = SNIFF
	volume = 1

/datum/emote/living/simple_animal/mouse/idle/run_emote(mob/living/simple_animal/mouse/user, params, type_override, intentional)
	if(user.jetpack)
		INVOKE_ASYNC(user, TYPE_PROC_REF(/mob/living/simple_animal/mouse, delayed_jetpack_remove))
		return FALSE
	else
		INVOKE_ASYNC(user, TYPE_PROC_REF(/mob/living/simple_animal/mouse, do_idle_animation), anim_type)
		return ..()

/datum/emote/living/simple_animal/mouse/idle/get_sound(mob/living/simple_animal/mouse/user)
	return user.squeak_sound

/datum/emote/living/simple_animal/mouse/idle/shake
	name = "Дрожать (мышь)"
	key = "mshake"
	key_third_person = "mshakes"
	message = "дрож%(ит,ат)%!"
	anim_type = SHAKE

/datum/emote/living/simple_animal/mouse/idle/scratch
	name = "Почесаться (мышь)"
	key = "mscratch"
	key_third_person = "mscratches"
	message = "чеш%(ет,ут)%ся!"
	anim_type = SCRATCH

/datum/emote/living/simple_animal/mouse/idle/washup
	name = "Умыться"
	key = "mwashup"
	key_third_person = "mwashesup"
	message = "умыва%(ет,ют)%ся!"
	anim_type = WASHUP

/*
 * Mouse types
 */

/mob/living/simple_animal/mouse/white
	icon_state = "mouse_white"
	icon_living = "mouse_white"
	icon_dead = "mouse_white_dead"
	icon_resting = "mouse_white_sleep"
	tts_seed = "Meepo"

/mob/living/simple_animal/mouse/white/get_ru_names()
	return alist(
		NOMINATIVE = "белая мышь",
		GENITIVE = "белой мыши",
		DATIVE = "белой мыши",
		ACCUSATIVE = "белую мышь",
		INSTRUMENTAL = "белой мышью",
		PREPOSITIONAL = "белой мыши",
	)

/mob/living/simple_animal/mouse/brown
	icon_state = "mouse_brown"
	icon_living = "mouse_brown"
	icon_dead = "mouse_brown_dead"
	icon_resting = "mouse_brown_sleep"
	tts_seed = "Clockwerk"

/mob/living/simple_animal/mouse/brown/get_ru_names()
	return alist(
		NOMINATIVE = "коричневая мышь",
		GENITIVE = "коричневой мыши",
		DATIVE = "коричневой мыши",
		ACCUSATIVE = "коричневую мышь",
		INSTRUMENTAL = "коричневой мышью",
		PREPOSITIONAL = "коричневой мыши",
	)

//TOM IS ALIVE! SQUEEEEEEEE~K :)
/mob/living/simple_animal/mouse/brown/Tom
	name = "Tom"
	desc = "Кот Джерри не в восторге."
	response_harm   = "splats"
	unique_pet = TRUE
	gold_core_spawnable = NO_SPAWN
	tts_seed = "Arthas"
	maxHealth = 10
	health = 10

/mob/living/simple_animal/mouse/brown/Tom/get_ru_names()
	return alist(
		NOMINATIVE = "Том",
		GENITIVE = "Тома",
		DATIVE = "Тому",
		ACCUSATIVE = "Тома",
		INSTRUMENTAL = "Томом",
		PREPOSITIONAL = "Томе",
	)

/mob/living/simple_animal/mouse/blobinfected
	maxHealth = 100
	health = 100
	minbodytemp = 0
	atmos_requirements = null
	gold_core_spawnable = NO_SPAWN

/mob/living/simple_animal/mouse/blobinfected/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(get_mind)), MOUSE_REVOTE_TIME)

/mob/living/simple_animal/mouse/blobinfected/get_scooped(mob/living/carbon/grabber)
	to_chat(grabber, span_warning("Вы пытаетесь поднять [declent_ru(ACCUSATIVE)], но [GEND_HE_SHE(src)] выскальзывает из ваших рук!"))
	to_chat(src, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] пыта[PLUR_ET_YUT(src)]ся поднять вас, но вы вырываетесь из хватки!"))

/mob/living/simple_animal/mouse/blobinfected/proc/get_mind()
	if(mind || !SSticker || !SSticker.mode)
		return
	var/list/candidates = SSghost_spawns.poll_candidates("Вы хотите сыграть за мышь, зараженную Блобом?", ROLE_BLOB, TRUE, source = /mob/living/simple_animal/mouse/blobinfected)

	if(QDELETED(src))
		return

	if(!length(candidates))
		log_and_message_admins("There were no players willing to play as a mouse infected with a blob.")
		return

	var/mob/M = pick(candidates)
	possess_by_player(M.key)
	var/datum_type = mind.get_blob_infected_type()
	var/datum/antagonist/blob_infected/blob_datum = new datum_type()
	blob_datum.time_to_burst_hight = TIME_TO_BURST_MOUSE_HIGHT
	blob_datum.time_to_burst_low = TIME_TO_BURST_MOUSE_LOW
	mind.add_antag_datum(blob_datum)
	to_chat(src, span_userdanger("Теперь вы мышь, заражённая спорами Блоба. Найдите какое-нибудь укромное место до того, как вы взорветесь и станете Блобом! Вы можете перемещаться по вентиляции, нажав Alt+ЛКМ на вентиляционном отверстии."))
	log_game("[key] has become blob infested mouse.")
	notify_ghosts("Заражённая мышь появилась в [get_area(src)].", source = src, action = NOTIFY_FOLLOW)

/mob/living/simple_animal/mouse/fluff/clockwork
	name = "Chip"
	real_name = "Chip"
	icon_state = "mouse_clockwork"
	icon_living = "mouse_clockwork"
	icon_dead = "mouse_clockwork_dead"
	icon_resting = "mouse_clockwork_sleep"
	gold_core_spawnable = NO_SPAWN
	can_collar = FALSE
	butcher_results = list(/obj/item/stack/sheet/metal = 1)
	maxHealth = 20
	health = 20

/mob/living/simple_animal/mouse/fluff/clockwork/get_ru_names()
	return alist(
		NOMINATIVE = "Чип",
		GENITIVE = "Чипа",
		DATIVE = "Чипу",
		ACCUSATIVE = "Чипа",
		INSTRUMENTAL = "Чипом",
		PREPOSITIONAL = "Чипе",
	)

/mob/living/simple_animal/mouse/decompile_act(obj/item/matter_decompiler/C, mob/user)
	if(!isdrone(user))
		user.visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] засасыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] в свой декомпилятор. Раздаётся ужасный хруст."))
		new/obj/effect/decal/cleanable/blood/splatter(get_turf(src))
		C.stored_comms["wood"] += 2
		C.stored_comms["glass"] += 2
		qdel(src)
		return TRUE
	return ..()

/mob/living/simple_animal/mouse/rat
	name = "rat"
	real_name = "rat"
	desc = "Серая крыса. Не самый яркий представитель своего вида."
	squeak_sound = 'sound/creatures/rat_squeak.ogg'
	icon_state		= "rat_gray"
	icon_living	= "rat_gray"
	icon_dead		= "rat_gray_dead"
	icon_resting	= "rat_gray_sleep"
	maxHealth = 15
	health = 15
	mob_size = MOB_SIZE_SMALL
	butcher_results = list(/obj/item/reagent_containers/food/snacks/meat/mouse = 2)

/mob/living/simple_animal/mouse/rat/get_ru_names()
	return alist(
		NOMINATIVE = "крыса",
		GENITIVE = "крысы",
		DATIVE = "крысе",
		ACCUSATIVE = "крысу",
		INSTRUMENTAL = "крысой",
		PREPOSITIONAL = "крысе",
	)

/mob/living/simple_animal/mouse/rat/gray
	name = "gray rat"
	real_name = "gray rat"

/mob/living/simple_animal/mouse/rat/gray/get_ru_names()
	return alist(
		NOMINATIVE = "серая крыса",
		GENITIVE = "серой крысы",
		DATIVE = "серой крысе",
		ACCUSATIVE = "серую крысу",
		INSTRUMENTAL = "серой крысой",
		PREPOSITIONAL = "серой крысе",
	)

/mob/living/simple_animal/mouse/rat/white
	name = "white rat"
	real_name = "white rat"
	desc = "Типичный представитель лабораторных крыс."
	icon_state		= "rat_white"
	icon_living	= "rat_white"
	icon_dead		= "rat_white_dead"
	icon_resting	= "rat_white_sleep"

/mob/living/simple_animal/mouse/rat/white/get_ru_names()
	return alist(
		NOMINATIVE = "белая крыса",
		GENITIVE = "белой крысы",
		DATIVE = "белой крысе",
		ACCUSATIVE = "белую крысу",
		INSTRUMENTAL = "белой крысой",
		PREPOSITIONAL = "белой крысе",
	)

/mob/living/simple_animal/mouse/rat/irish
	name = "irish rat"		//Да, я знаю что это вид. Это каламбурчик.
	real_name = "irish rat"
	desc = "Ирландская крыса. На космической станции?! На этот раз им точно некуда бежать!"
	icon_state		= "rat_irish"
	icon_living	= "rat_irish"
	icon_dead		= "rat_irish_dead"
	icon_resting	= "rat_irish_sleep"

/mob/living/simple_animal/mouse/rat/irish/get_ru_names()
	return alist(
		NOMINATIVE = "ирландская крыса",
		GENITIVE = "ирландской крысы",
		DATIVE = "ирландской крысе",
		ACCUSATIVE = "ирландскую крысу",
		INSTRUMENTAL = "ирландской крысой",
		PREPOSITIONAL = "ирландской крысе",
	)

#define MAX_WOOLY_MOUSE 50
GLOBAL_VAR_INIT(wooly_mouse_count, 0)

/mob/living/simple_animal/mouse/wooly
	name = "wooly mouse"
	real_name = "лохматая мышь"
	desc = "Милая лохматая мышка, много людей заводят их как домашних питомцев."
	icon_state = "wooly_mouse"
	icon_living = "wooly_mouse"
	icon_dead = "wooly_mouse_dead"
	icon_resting = "wooly_mouse_rest"
	gender = MALE
	speak_chance = 0
	childtype = list(/mob/living/simple_animal/mouse/wooly/baby)
	animal_species = /mob/living/simple_animal/mouse/wooly
	holder_type = /obj/item/holder/wooly_mouse
	maxHealth = 10
	health = 10 // kokok

/mob/living/simple_animal/mouse/wooly/get_ru_names()
	return alist(
		NOMINATIVE = "шерстистая мышь",
		GENITIVE = "шерстистой мыши",
		DATIVE = "шерстистой мыши",
		ACCUSATIVE = "шерстистую мышь",
		INSTRUMENTAL = "шерстистой мышью",
		PREPOSITIONAL = "шерстистой мыши",
	)

/mob/living/simple_animal/mouse/wooly/update_desc(updates)
	. = ..()	// We get initial desc here.
	desc += gender == MALE ? " Самец!" : " Самочка! Ох... Нет..."

/mob/living/simple_animal/mouse/wooly/Initialize(mapload)
	. = ..()
	GLOB.wooly_mouse_count++
	gender = prob(80) ? MALE : FEMALE
	update_appearance(UPDATE_DESC)

/mob/living/simple_animal/mouse/wooly/Destroy()
	GLOB.wooly_mouse_count--
	. = ..()

/mob/living/simple_animal/mouse/wooly/death(gibbed)
	if(!gibbed)
		GLOB.wooly_mouse_count--
	. = ..()

/mob/living/simple_animal/mouse/wooly/pull_constraint(atom/movable/pulled_atom, state, supress_message = FALSE)
	return TRUE

/mob/living/simple_animal/mouse/wooly/Life(seconds, times_fired)
	..()
	if(GLOB.wooly_mouse_count < MAX_WOOLY_MOUSE)
		make_babies()

/mob/living/simple_animal/mouse/wooly/baby
	name = "wooly mouse baby"
	real_name = "лохматая мышка"
	desc = "Очень миленькая и пушистая мышка!"
	tts_seed = "Meepo"
	turns_per_move = 2
	response_help  = "полапал"
	response_disarm = "аккуратно отодвинул"
	response_harm   = "наступил на"
	attacktext = "толкается"
	transform = matrix(0.7, 0, 0, 0, 0.7, 0)
	health = 3
	maxHealth = 3
	var/amount_grown = 0
	can_collar = FALSE

/mob/living/simple_animal/mouse/wooly/baby/get_ru_names()
	return alist(
		NOMINATIVE = "пушистый мышонок",
		GENITIVE = "пушистого мышонка",
		DATIVE = "пушистому мышонку",
		ACCUSATIVE = "пушистого мышонка",
		INSTRUMENTAL = "пушистым мышонком",
		PREPOSITIONAL = "пушистом мышонке",
	)

/mob/living/simple_animal/mouse/wooly/baby/start_pulling(atom/movable/pulled_atom, state, force = pull_force, supress_message = FALSE)
	if(!supress_message)
		to_chat(src, span_warning("Вы слишком малы, чтобы что-то тащить."))
	return FALSE

/mob/living/simple_animal/mouse/wooly/baby/Life(seconds, times_fired)
	. =..()
	if(!.)
		return .

	amount_grown++
	if(amount_grown < 100)
		return .

	var/mob/living/simple_animal/A = new /mob/living/simple_animal/mouse/wooly(loc)
	if(mind)
		mind.transfer_to(A)
	qdel(src)

/mob/living/simple_animal/mouse/wooly/baby/mouse_crossed(atom/movable/arrived)
	if(!stat && ishuman(arrived))
		to_chat(arrived, span_notice("[get_examine_icon(arrived)] раздавл[GEND_EN_NA_NO_NY(src)]!"))
		death()
		splat(user = arrived)

#undef MAX_WOOLY_MOUSE

#undef SNIFF
#undef SHAKE
#undef SCRATCH
#undef WASHUP
