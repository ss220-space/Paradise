
/// Slime Extracts ///

/obj/item/slime_extract
	name = "slime extract"
	gender = MALE
	desc = "Слизь, извлечённая из слайма. По легендам, она обладает \"магическими свойствами\"."
	icon = 'icons/mob/slimes.dmi'
	icon_state = "grey slime extract"
	force = 1
	w_class = WEIGHT_CLASS_TINY
	container_type = INJECTABLE | DRAWABLE
	throw_speed = 3
	throw_range = 6
	origin_tech = "biotech=3"
	var/Uses = 1 // uses before it goes inert

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/slime_extract/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/slime_extract/get_ru_names()
	if(initial(name) != /obj/item/slime_extract::name)
		return ..()
	return alist(
		NOMINATIVE = "экстракт слайма",
		GENITIVE = "экстракта слайма",
		DATIVE = "экстракту слайма",
		ACCUSATIVE = "экстракт слайма",
		INSTRUMENTAL = "экстрактом слайма",
		PREPOSITIONAL = "экстракте слайма",
	)

/obj/item/slime_extract/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/slimepotion/enhancer))
		add_fingerprint(user)
		if(Uses >= 5)
			to_chat(user, span_warning("Этот экстракт больше нельзя усилить."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		to_chat(user, span_notice("Вы применяете усилитель к экстракту слайма. Теперь его можно использовать ещё один раз."))
		Uses++
		qdel(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/slime_extract/Initialize(mapload)
	. = ..()
	create_reagents(100)

/obj/item/slime_extract/grey
	name = "grey slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/grey/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт серого слайма",
		GENITIVE = "экстракта серого слайма",
		DATIVE = "экстракту серого слайма",
		ACCUSATIVE = "экстракт серого слайма",
		INSTRUMENTAL = "экстрактом серого слайма",
		PREPOSITIONAL = "экстракте серого слайма",
	)

/obj/item/slime_extract/gold
	name = "gold slime extract"
	icon_state = "gold slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/gold/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт золотого слайма",
		GENITIVE = "экстракта золотого слайма",
		DATIVE = "экстракту золотого слайма",
		ACCUSATIVE = "экстракт золотого слайма",
		INSTRUMENTAL = "экстрактом золотого слайма",
		PREPOSITIONAL = "экстракте золотого слайма",
	)

/obj/item/slime_extract/silver
	name = "silver slime extract"
	icon_state = "silver slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/silver/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт серебряного слайма",
		GENITIVE = "экстракта серебряного слайма",
		DATIVE = "экстракту серебряного слайма",
		ACCUSATIVE = "экстракт серебряного слайма",
		INSTRUMENTAL = "экстрактом серебряного слайма",
		PREPOSITIONAL = "экстракте серебряного слайма",
	)

/obj/item/slime_extract/metal
	name = "metal slime extract"
	icon_state = "metal slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/metal/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт металлического слайма",
		GENITIVE = "экстракта металлического слайма",
		DATIVE = "экстракту металлического слайма",
		ACCUSATIVE = "экстракт металлического слайма",
		INSTRUMENTAL = "экстрактом металлического слайма",
		PREPOSITIONAL = "экстракте металлического слайма",
	)

/obj/item/slime_extract/purple
	name = "purple slime extract"
	icon_state = "purple slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/purple/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт фиолетового слайма",
		GENITIVE = "экстракта фиолетового слайма",
		DATIVE = "экстракту фиолетового слайма",
		ACCUSATIVE = "экстракт фиолетового слайма",
		INSTRUMENTAL = "экстрактом фиолетового слайма",
		PREPOSITIONAL = "экстракте фиолетового слайма",
	)

/obj/item/slime_extract/darkpurple
	name = "dark purple slime extract"
	icon_state = "dark purple slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/darkpurple/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт тёмно-фиолетового слайма",
		GENITIVE = "экстракта тёмно-фиолетового слайма",
		DATIVE = "экстракту тёмно-фиолетового слайма",
		ACCUSATIVE = "экстракт тёмно-фиолетового слайма",
		INSTRUMENTAL = "экстрактом тёмно-фиолетового слайма",
		PREPOSITIONAL = "экстракте тёмно-фиолетового слайма",
	)

/obj/item/slime_extract/orange
	name = "orange slime extract"
	icon_state = "orange slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/orange/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт оранжевого слайма",
		GENITIVE = "экстракта оранжевого слайма",
		DATIVE = "экстракту оранжевого слайма",
		ACCUSATIVE = "экстракт оранжевого слайма",
		INSTRUMENTAL = "экстрактом оранжевого слайма",
		PREPOSITIONAL = "экстракте оранжевого слайма",
	)

/obj/item/slime_extract/yellow
	name = "yellow slime extract"
	icon_state = "yellow slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/yellow/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт жёлтого слайма",
		GENITIVE = "экстракта жёлтого слайма",
		DATIVE = "экстракту жёлтого слайма",
		ACCUSATIVE = "экстракт жёлтого слайма",
		INSTRUMENTAL = "экстрактом жёлтого слайма",
		PREPOSITIONAL = "экстракте жёлтого слайма",
	)

/obj/item/slime_extract/red
	name = "red slime extract"
	icon_state = "red slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/red/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт красного слайма",
		GENITIVE = "экстракта красного слайма",
		DATIVE = "экстракту красного слайма",
		ACCUSATIVE = "экстракт красного слайма",
		INSTRUMENTAL = "экстрактом красного слайма",
		PREPOSITIONAL = "экстракте красного слайма",
	)

/obj/item/slime_extract/blue
	name = "blue slime extract"
	icon_state = "blue slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/blue/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт синего слайма",
		GENITIVE = "экстракта синего слайма",
		DATIVE = "экстракту синего слайма",
		ACCUSATIVE = "экстракт синего слайма",
		INSTRUMENTAL = "экстрактом синего слайма",
		PREPOSITIONAL = "экстракте синего слайма",
	)

/obj/item/slime_extract/darkblue
	name = "dark blue slime extract"
	icon_state = "dark blue slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/darkblue/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт тёмно-синего слайма",
		GENITIVE = "экстракта тёмно-синего слайма",
		DATIVE = "экстракту тёмно-синего слайма",
		ACCUSATIVE = "экстракт тёмно-синего слайма",
		INSTRUMENTAL = "экстрактом тёмно-синего слайма",
		PREPOSITIONAL = "экстракте тёмно-синего слайма",
	)

/obj/item/slime_extract/pink
	name = "pink slime extract"
	icon_state = "pink slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/pink/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт розового слайма",
		GENITIVE = "экстракта розового слайма",
		DATIVE = "экстракту розового слайма",
		ACCUSATIVE = "экстракт розового слайма",
		INSTRUMENTAL = "экстрактом розового слайма",
		PREPOSITIONAL = "экстракте розового слайма",
	)

/obj/item/slime_extract/green
	name = "green slime extract"
	icon_state = "green slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/green/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт зелёного слайма",
		GENITIVE = "экстракта зелёного слайма",
		DATIVE = "экстракту зелёного слайма",
		ACCUSATIVE = "экстракт зелёного слайма",
		INSTRUMENTAL = "экстрактом зелёного слайма",
		PREPOSITIONAL = "экстракте зелёного слайма",
	)

/obj/item/slime_extract/lightpink
	name = "light pink slime extract"
	icon_state = "light pink slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/lightpink/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт светло-розового слайма",
		GENITIVE = "экстракта светло-розового слайма",
		DATIVE = "экстракту светло-розового слайма",
		ACCUSATIVE = "экстракт светло-розового слайма",
		INSTRUMENTAL = "экстрактом светло-розового слайма",
		PREPOSITIONAL = "экстракте светло-розового слайма",
	)

/obj/item/slime_extract/black
	name = "black slime extract"
	icon_state = "black slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/black/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт чёрного слайма",
		GENITIVE = "экстракта чёрного слайма",
		DATIVE = "экстракту чёрного слайма",
		ACCUSATIVE = "экстракт чёрного слайма",
		INSTRUMENTAL = "экстрактом чёрного слайма",
		PREPOSITIONAL = "экстракте чёрного слайма",
	)

/obj/item/slime_extract/oil
	name = "oil slime extract"
	icon_state = "oil slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/oil/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт масляного слайма",
		GENITIVE = "экстракта масляного слайма",
		DATIVE = "экстракту масляного слайма",
		ACCUSATIVE = "экстракт масляного слайма",
		INSTRUMENTAL = "экстрактом масляного слайма",
		PREPOSITIONAL = "экстракте масляного слайма",
	)

/obj/item/slime_extract/oil/blob_vore_act(obj/structure/blob/special/core/voring_core)
	obj_destruction(MELEE)

/obj/item/slime_extract/adamantine
	name = "adamantine slime extract"
	icon_state = "adamantine slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/adamantine/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт адамантиевого слайма",
		GENITIVE = "экстракта адамантиевого слайма",
		DATIVE = "экстракту адамантиевого слайма",
		ACCUSATIVE = "экстракт адамантиевого слайма",
		INSTRUMENTAL = "экстрактом адамантиевого слайма",
		PREPOSITIONAL = "экстракте адамантиевого слайма",
	)

/obj/item/slime_extract/bluespace
	name = "bluespace slime extract"
	icon_state = "bluespace slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/bluespace/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт блюспейс-слайма",
		GENITIVE = "экстракта блюспейс-слайма",
		DATIVE = "экстракту блюспейс-слайма",
		ACCUSATIVE = "экстракт блюспейс-слайма",
		INSTRUMENTAL = "экстрактом блюспейс-слайма",
		PREPOSITIONAL = "экстракте блюспейс-слайма",
	)

/obj/item/slime_extract/pyrite
	name = "pyrite slime extract"
	icon_state = "pyrite slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/pyrite/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт пиритового слайма",
		GENITIVE = "экстракта пиритового слайма",
		DATIVE = "экстракту пиритового слайма",
		ACCUSATIVE = "экстракт пиритового слайма",
		INSTRUMENTAL = "экстрактом пиритового слайма",
		PREPOSITIONAL = "экстракте пиритового слайма",
	)

/obj/item/slime_extract/cerulean
	name = "cerulean slime extract"
	icon_state = "cerulean slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/cerulean/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт лазурного слайма",
		GENITIVE = "экстракта лазурного слайма",
		DATIVE = "экстракту лазурного слайма",
		ACCUSATIVE = "экстракт лазурного слайма",
		INSTRUMENTAL = "экстрактом лазурного слайма",
		PREPOSITIONAL = "экстракте лазурного слайма",
	)

/obj/item/slime_extract/sepia
	name = "sepia slime extract"
	icon_state = "sepia slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/sepia/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт слайма цвета сепии",
		GENITIVE = "экстракта слайма цвета сепии",
		DATIVE = "экстракту слайма цвета сепии",
		ACCUSATIVE = "экстракт слайма цвета сепии",
		INSTRUMENTAL = "экстрактом слайма цвета сепии",
		PREPOSITIONAL = "экстракте слайма цвета сепии",
	)

/obj/item/slime_extract/rainbow
	name = "rainbow slime extract"
	icon_state = "rainbow slime extract"

/// Returns the six default Russian case forms.
/obj/item/slime_extract/rainbow/get_ru_names()
	return alist(
		NOMINATIVE = "экстракт радужного слайма",
		GENITIVE = "экстракта радужного слайма",
		DATIVE = "экстракту радужного слайма",
		ACCUSATIVE = "экстракт радужного слайма",
		INSTRUMENTAL = "экстрактом радужного слайма",
		PREPOSITIONAL = "экстракте радужного слайма",
	)

////Slime-derived potions///

/obj/item/slimepotion
	name = "slime potion"
	var/id
	desc = "Плотная желеобразная капсула, выделенная слаймом, с загадочными веществами внутри."
	w_class = WEIGHT_CLASS_TINY
	origin_tech = "biotech=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/slimepotion/get_ru_names()
	if(initial(name) != /obj/item/slimepotion::name)
		return ..()
	return alist(
		NOMINATIVE = "слаймовое зелье",
		GENITIVE = "слаймового зелья",
		DATIVE = "слаймовому зелью",
		ACCUSATIVE = "слаймовое зелье",
		INSTRUMENTAL = "слаймовым зельем",
		PREPOSITIONAL = "слаймовом зелье",
	)

/obj/item/slimepotion/afterattack(obj/item/reagent_containers/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	if(istype(target))
		to_chat(user, span_notice("Нельзя перелить [declent_ru(ACCUSATIVE)] в [target.declent_ru(ACCUSATIVE)]! Похоже, зелье нужно дать непосредственно слайму.")) // le fluff faec
		return

/obj/item/slimepotion/slime/docility
	name = "docility potion"
	desc = "Состав, подавляющий голод слайма и делающий его послушным."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle19"
	var/being_used = FALSE

/// Returns the six default Russian case forms.
/obj/item/slimepotion/slime/docility/get_ru_names()
	return alist(
		NOMINATIVE = "зелье послушания",
		GENITIVE = "зелья послушания",
		DATIVE = "зелью послушания",
		ACCUSATIVE = "зелье послушания",
		INSTRUMENTAL = "зельем послушания",
		PREPOSITIONAL = "зелье послушания",
	)

/obj/item/slimepotion/slime/docility/attack(mob/living/simple_animal/slime/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED
	if(!isslime(target))
		to_chat(user, span_warning("Зелье действует только на слаймов!"))
		return .
	if(target.stat)
		to_chat(user, span_warning("Слайм мёртв!"))
		return .
	if(being_used)
		to_chat(user, span_warning("Вы уже используете это зелье на другом слайме!"))
		return .
	if(!user.drop_transfer_item_to_loc(src, target))
		return .
	if(target.rabid) //Stops being rabid, but doesn't become truly docile.
		to_chat(target, span_warning("Вы поглощаете зелье, и бешеный голод сменяется обычным желанием поесть."))
		to_chat(user, span_notice("Вы даёте слайму зелье, и его ярость стихает."))
		target.rabid = FALSE
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL
	target.docile = TRUE
	target.set_nutrition(700)
	to_chat(target, span_warning("Вы поглощаете зелье и чувствуете, как желание питаться исчезает."))
	to_chat(user, span_notice("Вы даёте слайму зелье, утоляя его голод и успокаивая его."))
	being_used = TRUE
	var/newname = tgui_input_text(user, "Хотите дать слайму имя?", "Имя питомца", "слайм-питомец", MAX_NAME_LEN, TRUE)
	if(!newname)
		newname = "слайм-питомец"
	target.name = newname
	target.real_name = newname
	qdel(src)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/slimepotion/sentience
	name = "sentience potion"
	id = "Sentience"
	desc = "Чудодейственный состав, повышающий интеллект существ до уровня человеческого."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle19"
	origin_tech = "biotech=6"
	var/list/not_interested = list()
	var/being_used = FALSE
	var/sentience_type = SENTIENCE_ORGANIC

/// Returns the six default Russian case forms.
/obj/item/slimepotion/sentience/get_ru_names()
	return alist(
		NOMINATIVE = "зелье разума",
		GENITIVE = "зелья разума",
		DATIVE = "зелью разума",
		ACCUSATIVE = "зелье разума",
		INSTRUMENTAL = "зельем разума",
		PREPOSITIONAL = "зелье разума",
	)

/obj/item/slimepotion/sentience/afterattack(mob/living/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return

	if(being_used || !ismob(target))
		return

	if(!isanimal(target) && !is_monkeybasic(target))
		to_chat(user, span_warning("Эта цель не является животным или примитивной формой жизни!"))
		return ..()

	if(istype(target, /mob/living/simple_animal/hostile/poison/giant_spider/nurse))
		to_chat(user, span_warning("Неизвестная сила мешает Вам применить зелье разума к [target.declent_ru(DATIVE)]!"))
		return ..()

	if(isairmob(target))
		to_chat(user, span_warning("[target.declent_ru(NOMINATIVE)] не является формой жизни и не может обрести разум."))
		return ..()

	if(target.stat)
		to_chat(user, span_warning("Цель мертва!"))
		return ..()

	if(target.ckey && isanimal(target)) //giving sentience to simple mobs under player control
		var/mob/living/simple_animal/SM = target
		if(SM.sentience_type != sentience_type)
			to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] не подействует на [SM.declent_ru(ACCUSATIVE)]."))
			return ..()

		if(SM.master_commander)
			to_chat(user, span_warning("[SM.name] уже имеет хозяина!"))
			return

		being_used = TRUE
		var/response = alert(SM, "Желаете стать питомцем [user.name] и обрести разум подобный человеческому?","Зелье Разума!", "Да","Нет")

		if(response == "Нет")
			to_chat(user, span_warning("[SM.name] отказался от зелья!"))
			being_used = FALSE
			return
		else
			if(!src)
				return

			SM.mind.madeby_sentience_potion = TRUE
			SM.universal_speak = TRUE
			SM.faction = user.faction
			SM.master_commander = user
			SM.set_can_collar(TRUE)
			to_chat(SM, span_warning("Внезапно всё обретает смысл: Вы осознаёте себя и своё место в мире! Теперь Вы обладаете самосознанием!"))
			to_chat(SM, span_userdanger("Вы благодарны [user.declent_ru(DATIVE)] за обретённое самосознание. Служите [user.declent_ru(DATIVE)] и любой ценой помогайте в достижении целей!"))
			if(SM.flags & HOLOGRAM) //Check to see if it's a holodeck creature
				to_chat(SM, span_userdanger("Вы с огорчением осознаёте, что не являетесь настоящим существом, а лишь голограммой. Ваше существование ограничено возможностями голопалубы."))
			to_chat(user, span_notice("Цель принимает зелье и внезапно обретает разум. Сработало!"))
			after_success(user, SM)
			qdel(src)

			var/new_name = tgui_input_text(user, "Назовите вашего питомца, или нажмите \"Закрыть\" чтобы оставить расовое имя.", "Именование", SM.name, max_length = MAX_NAME_LEN)
			if(new_name)
				to_chat(user, span_notice("Имя питомца - <b>\"[new_name]\"</b>!"))
				to_chat(SM, span_notice("Ваше новое имя - <b>\"[new_name]\"</b>!"))
				SM.real_name = new_name
				SM.name = new_name
				if(isslime(SM))
					var/mob/living/simple_animal/slime/SM_slime = SM
					SM_slime.is_renamed = TRUE

			SM.mind.store_memory("<b>Мой хозяин [user.name], выполню [GEND_HIS_HER(user)] цели любой ценой!</b>")
			add_game_logs("стал питомцем игрока [key_name_log(user)]", SM)
			return

	if(isanimal(target))
		var/mob/living/simple_animal/SM = target

		if(SM.sentience_type != sentience_type)
			to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] не подействует на [SM.declent_ru(ACCUSATIVE)]."))
			return ..()

		var/reason_text = tgui_input_text(user, "Укажите причину дарования разума.", "Зелье разума")
		if(!reason_text)
			return

		to_chat(user, span_notice("Вы предлагаете [declent_ru(ACCUSATIVE)] [SM.declent_ru(DATIVE)]..."))
		being_used = TRUE

		var/ghostmsg = "Сыграть за [SM.declent_ru(ACCUSATIVE)], питомца [user.declent_ru(GENITIVE)]?[reason_text? "\nПричина: [reason_text]\n":""]"
		var/list/candidates = SSghost_spawns.poll_candidates(ghostmsg, ROLE_SENTIENT, FALSE, 10 SECONDS, source = target, reason = reason_text)

		if(QDELETED(src) || QDELETED(SM))
			return

		if(length(candidates))
			var/mob/C = pick(candidates)
			SM.possess_by_player(C.ckey)
			SM.universal_speak = TRUE
			SM.faction = user.faction
			SM.master_commander = user
			SM.sentience_act()
			SM.set_can_collar(TRUE)
			SM.mind.madeby_sentience_potion = TRUE
			to_chat(SM, span_warning("Внезапно всё обретает смысл: Вы осознаёте себя и своё место в мире! Теперь Вы обладаете самосознанием!"))
			to_chat(SM, span_userdanger("Вы благодарны [user.declent_ru(DATIVE)] за обретённое самосознание. Служите [user.declent_ru(DATIVE)] и любой ценой помогайте в достижении целей!"))
			if(SM.flags & HOLOGRAM) //Check to see if it's a holodeck creature
				to_chat(SM, span_userdanger("Вы с огорчением осознаёте, что не являетесь настоящим существом, а лишь голограммой. Ваше существование ограничено возможностями голопалубы."))
			to_chat(user, span_notice("Цель принимает [declent_ru(ACCUSATIVE)] и внезапно обретает разум. Сработало!"))
			after_success(user, SM)
			qdel(src)

			var/new_name = tgui_input_text(user, "Назовите вашего питомца, или нажмите \"Закрыть\" чтобы оставить расовое имя.", "Именование", SM.name, max_length = MAX_NAME_LEN)
			if(new_name)
				to_chat(user, span_notice("Имя питомца - <b>\"[new_name]\"</b>!"))
				to_chat(SM, span_notice("Ваше имя - <b>\"[new_name]\"</b>!"))
				SM.real_name = new_name
				SM.name = new_name
				if(isslime(SM))
					var/mob/living/simple_animal/slime/SM_slime = SM
					SM_slime.is_renamed = TRUE

			SM.mind.store_memory("<b>Мой хозяин [user.name], выполню [GEND_HIS_HER(user)] цели любой ценой!</b>")
			add_game_logs("стал питомцем игрока [key_name(user)]", SM)
		else
			to_chat(user, span_notice("Цель на мгновение проявляет интерес, но затем отворачивается. Возможно, стоит попробовать позже."))
			being_used = FALSE
			..()

		return

	if(is_monkeybasic(target) && !target.ckey)
		var/mob/living/carbon/human/lesser/monkey/LF = target

		if(LF.sentience_type != sentience_type)
			to_chat(user, span_warning("[LF] совершенно безразлично смотрит на [src.name] в ваших руках."))
			return ..()

		var/reason_text = tgui_input_text(user, "Укажите причину дарования разума.", "Зелье разума")
		if(!reason_text)
			return

		to_chat(user, span_notice("Вы предлагаете [src] [LF]... Он[GEND_A_O_I(LF)] осторожно осматрива[PLUR_ET_YUT(LF)] его"))
		being_used = TRUE

		var/ghostmsg = "Сыграть за [LF.declent_ru(ACCUSATIVE)], питомца [user.declent_ru(GENITIVE)]?[reason_text? "\nПричина: [reason_text]\n":""]"
		var/list/candidates = SSghost_spawns.poll_candidates(ghostmsg, ROLE_SENTIENT, FALSE, 10 SECONDS, source = target, reason = reason_text)

		if(QDELETED(src) || QDELETED(LF))
			return

		if(length(candidates))
			var/mob/C = pick(candidates)
			LF.possess_by_player(C.key)
			LF.faction = user.faction
			LF.master_commander = user
			LF.mind.madeby_sentience_potion = TRUE
			to_chat(LF, span_warning("Труд из обезьяны сделал человека! А зелье разума сделало вас осознающим себя в этом мире. Вы по прежнему являетесь обезьяной и вашего ограниченного ума не хватает чтобы осознать всей окружающей вас аппаратуры и продвинутого окружения. Вы знаете что оно как-то работает у людей и вам этого хватает. Ваши желания просты и примитивны, как и вы сами. Но что точно вы знаете лучше всей своей жизни..."))
			to_chat(LF, span_userdanger("Вы самоосознались благодаря [user.name]. В качестве благодарности, теперь вы служите [user.name], и помогаете [GEND_HIM_HER(user)] в выполнении [GEND_HIS_HER(user)] целей любой ценой!"))
			to_chat(user, span_notice("[target] бер[PLUR_ET_UT(LF)] зелье и дела[PLUR_ET_YUT(LF)] глоток. Он[GEND_A_O_I(LF)] смотр[PLUR_IT_YAT(LF)] на вас грустными и понимающими глазами. Сработало!"))
			qdel(src)

			var/new_name = tgui_input_text(user, "Назовите вашего питомца, или нажмите \"Закрыть\" чтобы оставить расовое имя.", "Именование", LF.name, max_length = MAX_NAME_LEN)
			if(new_name)
				to_chat(user, span_notice("Имя питомца - <b>\"[new_name]\"</b>!"))
				to_chat(LF, span_notice("Ваше имя - <b>\"[new_name]\"</b>!"))
				LF.real_name = new_name
				LF.name = new_name

			LF.mind.store_memory("<b>Мой хозяин [user.name], выполню [GEND_HIS_HER(user)] цели любой ценой!</b>")
			add_game_logs("стал питомцем игрока [key_name(user)]", LF)
		else
			to_chat(user, span_notice("[target] выглядел заинтересованым и даже потянулся к зелью, но его резко что-то отвлекло. Стоит попробовать снова попозже."))
			being_used = FALSE
			. = ..()

		return

/obj/item/slimepotion/sentience/proc/after_success(mob/living/user, mob/living/simple_animal/SM)
	return

/obj/item/slimepotion/transference
	name = "consciousness transference potion"
	id = "Transference"
	desc = "Странное вещество наподобие слизи. При использовании позволяет перенести сознание в менее развитое существо."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle19"
	origin_tech = "biotech=6"
	var/prompted = FALSE
	var/animal_type = SENTIENCE_ORGANIC

/obj/item/slimepotion/transference/get_ru_names()
	return alist(
		NOMINATIVE = "зелье переноса сознания",
		GENITIVE = "зелья переноса сознания",
		DATIVE = "зелью переноса сознания",
		ACCUSATIVE = "зелье переноса сознания",
		INSTRUMENTAL = "зельем переноса сознания",
		PREPOSITIONAL = "зелье переноса сознания"
	)

/obj/item/slimepotion/transference/afterattack(mob/living/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	if(prompted || !ismob(target))
		return
	if(!isanimal(target) || target.ckey) //much like sentience, these will not work on something that is already player controlled
		balloon_alert(user, "слишком разумно!")
		return ..()
	if(target.stat)
		balloon_alert(user, "цель мёртва!")
		return ..()
	var/mob/living/simple_animal/SM = target
	if(SM.sentience_type != animal_type)
		balloon_alert(user, "невозможно!") //no controlling machines
		return ..()
	if(jobban_isbanned(user, ROLE_SENTIENT))
		to_chat(user, span_warning("Ваш разум отвергает идею стать более тупым существом, чем вы!"))
		return

	prompted = TRUE
	if(tgui_alert(user, "Данное действие перманентно переместит ваш разум в [SM.declent_ru(ACCUSATIVE)]. Вы уверены, что хотите этого?", "Перенос сознания", list("Да", "Нет")) != "Да")
		prompted = FALSE
		return

	if(QDELETED(SM) || !in_range(SM, user) || SM.stat || user.stat)
		prompted = FALSE
		balloon_alert(user, "невозможно!")
		return

	to_chat(user, span_notice("Вы выпиваете зелье, а затем кладете свои руки на [SM.declent_ru(ACCUSATIVE)]..."))
	add_attack_logs(user, SM, "mind transference potion")
	user.mind.transfer_to(SM)
	SM.universal_speak = TRUE
	SM.faction = user.faction
	SM.sentience_act() //Same deal here as with sentience
	SM.set_can_collar(TRUE)
	user.death()
	to_chat(SM, span_notice("Вы моментально чувствуете как ваше сознание перетекло в [SM.declent_ru(ACCUSATIVE)]!"))
	to_chat(SM, span_warning("Отныне вы [SM.declent_ru(NOMINATIVE)]. Ваши роли, союзники и те, кому вы подчиняетесь, остались такими же, как были до переноса сознания."))
	SM.name = "[SM.name] как [user.real_name]"
	if(istype(SM, /mob/living/simple_animal/hostile/lightgeist))
		if(!GLOB.med_hud_users.Find(SM))
			var/datum/atom_hud/medsensor = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
			medsensor.show_to(SM)
	qdel(src)

/obj/item/slimepotion/slime/steroid
	name = "slime steroid"
	gender = MALE
	desc = "Состав, стимулирующий образование дополнительного ядра у молодого слайма."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle16"

/// Returns the six default Russian case forms.
/obj/item/slimepotion/slime/steroid/get_ru_names()
	return alist(
		NOMINATIVE = "слаймовый стероид",
		GENITIVE = "слаймового стероида",
		DATIVE = "слаймовому стероиду",
		ACCUSATIVE = "слаймовый стероид",
		INSTRUMENTAL = "слаймовым стероидом",
		PREPOSITIONAL = "слаймовом стероиде",
	)

/obj/item/slimepotion/slime/steroid/attack(mob/living/simple_animal/slime/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED
	if(!isslime(target))//If target is not a slime.
		to_chat(user, span_warning("Стероид действует только на молодых слаймов!"))
		return .
	if(target.age_state.age != SLIME_BABY) //Can't steroidify adults
		to_chat(user, span_warning("Стероид можно применить только к молодым слаймам!"))
		return .
	if(target.stat)
		to_chat(user, span_warning("Слайм мёртв!"))
		return .
	if(target.cores >= 5)
		to_chat(user, span_warning("В слайме уже содержится максимальное количество экстракта!"))
		return .
	if(!user.drop_transfer_item_to_loc(src, target))
		return .
	to_chat(user, span_notice("Вы даёте слайму стероид. Теперь из него можно будет получить ещё один экстракт."))
	target.cores++
	qdel(src)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/slimepotion/enhancer
	name = "extract enhancer"
	gender = MALE
	id = "Enhancer"
	desc = "Состав, позволяющий использовать экстракт слайма ещё один раз."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle17"

/// Returns the six default Russian case forms.
/obj/item/slimepotion/enhancer/get_ru_names()
	return alist(
		NOMINATIVE = "усилитель экстракта",
		GENITIVE = "усилителя экстракта",
		DATIVE = "усилителю экстракта",
		ACCUSATIVE = "усилитель экстракта",
		INSTRUMENTAL = "усилителем экстракта",
		PREPOSITIONAL = "усилителе экстракта",
	)

/obj/item/slimepotion/slime/stabilizer
	name = "slime stabilizer"
	gender = MALE
	id = "Stabilizer"
	desc = "Состав, уменьшающий вероятность мутации слайма."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle15"

/// Returns the six default Russian case forms.
/obj/item/slimepotion/slime/stabilizer/get_ru_names()
	return alist(
		NOMINATIVE = "слаймовый стабилизатор",
		GENITIVE = "слаймового стабилизатора",
		DATIVE = "слаймовому стабилизатору",
		ACCUSATIVE = "слаймовый стабилизатор",
		INSTRUMENTAL = "слаймовым стабилизатором",
		PREPOSITIONAL = "слаймовом стабилизаторе",
	)

/obj/item/slimepotion/slime/stabilizer/attack(mob/living/simple_animal/slime/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED
	if(!isslime(target))
		to_chat(user, span_warning("Стабилизатор действует только на слаймов!"))
		return .
	if(target.stat)
		to_chat(user, span_warning("Слайм мёртв!"))
		return .
	if(target.mutation_chance == 0)
		to_chat(user, span_warning("Вероятность мутации этого слайма уже равна нулю!"))
		return .
	if(!user.drop_transfer_item_to_loc(src, target))
		return .
	to_chat(user, span_notice("Вы даёте слайму стабилизатор. Теперь вероятность его мутации ниже."))
	target.mutation_chance = clamp(target.mutation_chance-15,0,100)
	qdel(src)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/slimepotion/slime/mutator
	name = "slime mutator"
	gender = MALE
	id = "Mutator"
	desc = "Состав, повышающий вероятность мутации слайма."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle3"

/// Returns the six default Russian case forms.
/obj/item/slimepotion/slime/mutator/get_ru_names()
	return alist(
		NOMINATIVE = "слаймовый мутатор",
		GENITIVE = "слаймового мутатора",
		DATIVE = "слаймовому мутатору",
		ACCUSATIVE = "слаймовый мутатор",
		INSTRUMENTAL = "слаймовым мутатором",
		PREPOSITIONAL = "слаймовом мутаторе",
	)

/obj/item/slimepotion/slime/mutator/attack(mob/living/simple_animal/slime/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED
	if(!isslime(target))
		to_chat(user, span_warning("Мутатор действует только на слаймов!"))
		return .
	if(target.stat)
		to_chat(user, span_warning("Слайм мёртв!"))
		return .
	if(target.mutator_used)
		to_chat(user, span_warning("Этот слайм уже принял мутатор. Повторное применение сделает его слишком нестабильным!"))
		return .
	if(target.mutation_chance >= 100)
		to_chat(user, span_warning("Этот слайм уже гарантированно мутирует!"))
		return .
	if(!user.drop_transfer_item_to_loc(src, target))
		return .
	to_chat(user, span_notice("Вы даёте слайму мутатор. Теперь вероятность его мутации выше."))
	target.mutation_chance = clamp(target.mutation_chance+12,0,100)
	target.mutator_used = TRUE
	qdel(src)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/slimepotion/speed
	name = "slime speed potion"
	id = "Speed"
	desc = "Состав, уменьшающий замедление от предметов."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle3"
	origin_tech = "biotech=5"

/// Returns the six default Russian case forms.
/obj/item/slimepotion/speed/get_ru_names()
	return alist(
		NOMINATIVE = "зелье скорости",
		GENITIVE = "зелья скорости",
		DATIVE = "зелью скорости",
		ACCUSATIVE = "зелье скорости",
		INSTRUMENTAL = "зельем скорости",
		PREPOSITIONAL = "зелье скорости",
	)

/obj/item/slimepotion/speed/afterattack(obj/target, mob/user, proximity_flag, list/modifiers, status, drop = FALSE)
	if(!proximity_flag || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	..()
	if(!istype(target))
		to_chat(user, span_warning("Это зелье можно применять только к предметам!"))
		return
	if(SEND_SIGNAL(target, COMSIG_SPEED_POTION_APPLIED, src, user) & SPEED_POTION_STOP)
		return
	if(isitem(target))
		var/obj/item/I = target
		if(I.slowdown <= 0 || (I.item_flags & IGNORE_SLOWDOWN) || (I.item_flags & SPEEDPOTION_APPLIED))
			to_chat(user, span_warning("Нельзя сильнее ускорить [I.declent_ru(ACCUSATIVE)]!"))
			return ..()
		if(isclothing(target))
			var/obj/item/clothing/cloth = target
			if(cloth.clothing_flags & FIXED_SLOWDOWN)
				to_chat(user, span_warning("Нельзя сильнее ускорить [I.declent_ru(ACCUSATIVE)]!"))
				return
		if(ismodcontrol(target))
			var/obj/item/mod/control/C = target
			if(C.active)
				balloon_alert(user, "сначала выключите костюм!")
				return
		I.slowdown /= 2
		I.item_flags |= SPEEDPOTION_APPLIED
		I.update_equipped_item()

	if(isvehicle(target)) //simple solution
		return

	else if(!drop && issmartfridge(target))
		// apply speed potion to smart fridge only if the potions drag'n'drop onto it
		return ..()

	target.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
	target.add_atom_colour(COLOR_RED, WASHABLE_COLOUR_PRIORITY)
	to_chat(user, span_notice("Вы покрываете [target.declent_ru(ACCUSATIVE)] красной слизью. Предмет становится быстрее."))
	qdel(src)

/obj/item/slimepotion/speed/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(is_screen_atom(over_object))
		return

	if(over_object == user || loc != user || !ishuman(user))
		return

	afterattack(over_object, user, TRUE, params2list(params), drop = TRUE)

/obj/item/slimepotion/clothing
	/// Reason why the coating cannot be applied, displayed after a colon.
	var/inapplicable_caption = "покрытие не даст эффекта"
	var/applied_caption
	var/applied_color
	/// Adjective in the accusative case describing the slime colour.
	var/color_name
	/// Description of the effect conferred by the coating.
	var/effect_caption
	var/uses = 1

/obj/item/slimepotion/clothing/examine(mob/user)
	. = ..()
	if(uses > 1)
		. += "Осталось применений: [uses]."

/obj/item/slimepotion/clothing/proc/can_apply()
	return FALSE

/obj/item/slimepotion/clothing/proc/apply_effect(obj/item/clothing/C)
	C.armor = C.armor.attachArmor(armor)

/obj/item/slimepotion/clothing/proc/cancel_effect(obj/item/clothing/C)
	C.armor = C.armor.detachArmor(armor)

/obj/item/slimepotion/clothing/afterattack(obj/item/clothing/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	if(!uses)
		qdel(src)
		return
	if(!istype(target))
		to_chat(user, span_warning("Это зелье можно применять только к одежде!"))
		return
	if(istype(target, /obj/item/clothing/neck) || isaccessory(target))
		to_chat(user, span_warning("К этому предмету нельзя применить зелье!"))
		return
	if(!can_apply(target))
		to_chat(user, span_warning("Не удаётся применить зелье к [target.declent_ru(DATIVE)]: [inapplicable_caption]!"))
		return
	if(target.applied_slime_potion)
		target.applied_slime_potion.cancel_effect(target)
		to_chat(user, span_warning("На [target.declent_ru(PREPOSITIONAL)] уже было нанесено другое зелье. Вы смываете предыдущее покрытие."))

	to_chat(user, span_notice("Вы наносите [color_name] слизь на [target.declent_ru(ACCUSATIVE)]. [effect_caption]"))
	target.applied_slime_potion = locate(src.type) in GLOB.slime_potions
	target.name = "[applied_caption] [initial(target.name)]"
	target.add_atom_colour(applied_color, WASHABLE_COLOUR_PRIORITY)
	apply_effect(target)
	uses -= 1
	if(!uses)
		qdel(src)

/obj/item/slimepotion/clothing/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(is_screen_atom(over_object))
		return
	if(over_object == user || loc != user || !ishuman(user))
		return
	afterattack(over_object, user, TRUE, params2list(params))

/obj/item/slimepotion/clothing/fireproof
	name = "slime chill potion"
	id = "Fire Resistance"
	desc = "Состав, придающий одежде огнестойкость."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle17"
	origin_tech = "biotech=5"

	inapplicable_caption = "предмет уже огнестоек"
	applied_caption = "fireproof"
	applied_color = "#000080"
	color_name = "синюю"
	effect_caption = "Предмет становится огнестойким."
	uses = 3

/// Returns the six default Russian case forms.
/obj/item/slimepotion/clothing/fireproof/get_ru_names()
	return alist(
		NOMINATIVE = "зелье охлаждения",
		GENITIVE = "зелья охлаждения",
		DATIVE = "зелью охлаждения",
		ACCUSATIVE = "зелье охлаждения",
		INSTRUMENTAL = "зельем охлаждения",
		PREPOSITIONAL = "зелье охлаждения",
	)

/obj/item/slimepotion/clothing/fireproof/can_apply(obj/item/clothing/C)
	return C.max_heat_protection_temperature < FIRE_IMMUNITY_MAX_TEMP_PROTECT

/obj/item/slimepotion/clothing/fireproof/apply_effect(obj/item/clothing/C)
	C.max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	C.heat_protection = C.body_parts_covered
	C.resistance_flags |= FIRE_PROOF

/obj/item/slimepotion/clothing/fireproof/cancel_effect(obj/item/clothing/C)
	C.max_heat_protection_temperature = initial(C.max_heat_protection_temperature)
	C.heat_protection = initial(C.heat_protection)
	C.resistance_flags &= ~FIRE_PROOF

/obj/item/slimepotion/clothing/acidproof
	name = "slime acidproof potion"
	id = "Acid Proof"
	desc = "Состав, повышающий устойчивость одежды к кислоте."
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 25)
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle8"
	origin_tech = "biotech=5"

	inapplicable_caption = "устойчивость предмета к кислоте уже максимальна"
	applied_caption = "acidproof"
	applied_color = "#022202"
	color_name = "тёмно-зелёную"
	effect_caption = "Устойчивость предмета к кислоте повышается."

/// Returns the six default Russian case forms.
/obj/item/slimepotion/clothing/acidproof/get_ru_names()
	return alist(
		NOMINATIVE = "зелье защиты от кислоты",
		GENITIVE = "зелья защиты от кислоты",
		DATIVE = "зелью защиты от кислоты",
		ACCUSATIVE = "зелье защиты от кислоты",
		INSTRUMENTAL = "зельем защиты от кислоты",
		PREPOSITIONAL = "зелье защиты от кислоты",
	)

/obj/item/slimepotion/clothing/acidproof/can_apply(obj/item/clothing/C)
	return C.armor.acid < 100

/obj/item/slimepotion/clothing/acidproof/apply_effect(obj/item/clothing/C)
	. = ..()
	C.resistance_flags |= ACID_PROOF

/obj/item/slimepotion/clothing/acidproof/cancel_effect(obj/item/clothing/C)
	. = ..()
	C.resistance_flags &= ~ACID_PROOF

/obj/item/slimepotion/clothing/laserresistance
	name = "laser resistance slime potion"
	id = "Laser Resistance"
	armor = list(MELEE = 0, BULLET = 0, LASER = 5,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	desc = "Состав, повышающий устойчивость одежды к лазерному излучению."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle4"
	origin_tech = "biotech=5"

	inapplicable_caption = "защита предмета от лазеров уже максимальна"
	applied_caption = "laserproof"
	applied_color = "#91723a"
	color_name = "бежевую"
	effect_caption = "Защита предмета от лазеров повышается."

/// Returns the six default Russian case forms.
/obj/item/slimepotion/clothing/laserresistance/get_ru_names()
	return alist(
		NOMINATIVE = "зелье защиты от лазеров",
		GENITIVE = "зелья защиты от лазеров",
		DATIVE = "зелью защиты от лазеров",
		ACCUSATIVE = "зелье защиты от лазеров",
		INSTRUMENTAL = "зельем защиты от лазеров",
		PREPOSITIONAL = "зелье защиты от лазеров",
	)

/obj/item/slimepotion/clothing/laserresistance/can_apply(obj/item/clothing/C)
	return C.armor.laser < 100

/obj/item/slimepotion/clothing/bio
	name = "bio resistance slime potion"
	id = "Bio Resistance"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 40, FIRE = 0, ACID = 0)
	desc = "Состав, повышающий биологическую защиту одежды."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle7"
	origin_tech = "biotech=5"

	inapplicable_caption = "биологическая защита предмета уже максимальна"
	applied_caption = "bioproof"
	applied_color = "#068a06"
	color_name = "зелёную"
	effect_caption = "Биологическая защита предмета повышается."

/// Returns the six default Russian case forms.
/obj/item/slimepotion/clothing/bio/get_ru_names()
	return alist(
		NOMINATIVE = "зелье защиты от биоугроз",
		GENITIVE = "зелья защиты от биоугроз",
		DATIVE = "зелью защиты от биоугроз",
		ACCUSATIVE = "зелье защиты от биоугроз",
		INSTRUMENTAL = "зельем защиты от биоугроз",
		PREPOSITIONAL = "зелье защиты от биоугроз",
	)

/obj/item/slimepotion/clothing/bio/can_apply(obj/item/clothing/C)
	return C.armor.bio < 100

/obj/item/slimepotion/clothing/explosionresistencte
	name = "explosion resistance slime potion"
	id = "Explosion Resistance"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 15, BIO = 0, FIRE = 0, ACID = 0)
	desc = "Состав, повышающий устойчивость одежды к взрывам."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle9"
	origin_tech = "biotech=5"

	inapplicable_caption = "устойчивость предмета к взрывам уже максимальна"
	applied_caption = "explosionproof"
	applied_color = "#2b2b2a"
	color_name = "тёмно-серую"
	effect_caption = "Устойчивость предмета к взрывам повышается."

/// Returns the six default Russian case forms.
/obj/item/slimepotion/clothing/explosionresistencte/get_ru_names()
	return alist(
		NOMINATIVE = "зелье защиты от взрывов",
		GENITIVE = "зелья защиты от взрывов",
		DATIVE = "зелью защиты от взрывов",
		ACCUSATIVE = "зелье защиты от взрывов",
		INSTRUMENTAL = "зельем защиты от взрывов",
		PREPOSITIONAL = "зелье защиты от взрывов",
	)

/obj/item/slimepotion/clothing/explosionresistencte/can_apply(obj/item/clothing/C)
	return C.armor.bomb < 100

/obj/item/slimepotion/clothing/teleportation
	name = "teleportation slime potion"
	id = "Teleportation Resistance"
	desc = "Состав, дающий небольшой шанс телепортации при получении повреждений."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle5"
	origin_tech = "biotech=5"

	inapplicable_caption = "на предмете уже есть эффект телепортации"
	applied_caption = "teleportational"
	applied_color = "#def1de"
	color_name = "белую"
	effect_caption = "Теперь при получении повреждений возможна телепортация носителя."

/// Returns the six default Russian case forms.
/obj/item/slimepotion/clothing/teleportation/get_ru_names()
	return alist(
		NOMINATIVE = "зелье телепортации",
		GENITIVE = "зелья телепортации",
		DATIVE = "зелью телепортации",
		ACCUSATIVE = "зелье телепортации",
		INSTRUMENTAL = "зельем телепортации",
		PREPOSITIONAL = "зелье телепортации",
	)

/obj/item/slimepotion/clothing/teleportation/can_apply(obj/item/clothing/C)
	return !C.teleportation

/obj/item/slimepotion/clothing/teleportation/apply_effect(obj/item/clothing/C)
	C.teleportation = TRUE

/obj/item/slimepotion/clothing/teleportation/cancel_effect(obj/item/clothing/C)
	C.teleportation = initial(C.teleportation)

/obj/item/stack/tile/bluespace
	name = "bluespace floor tile"
	gender = FEMALE
	singular_name = "floor tile"
	desc = "Благодаря микротелепортациям на этих плитках можно двигаться с невероятной скоростью."
	icon_state = "tile-bluespace"
	force = 6
	materials = list(MAT_METAL=500)
	throwforce = 10
	throw_speed = 3
	throw_range = 7
	turf_type = /turf/simulated/floor/bluespace

/// Returns the six default Russian case forms.
/obj/item/stack/tile/bluespace/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс-плитка",
		GENITIVE = "блюспейс-плитки",
		DATIVE = "блюспейс-плитке",
		ACCUSATIVE = "блюспейс-плитку",
		INSTRUMENTAL = "блюспейс-плиткой",
		PREPOSITIONAL = "блюспейс-плитке",
	)

/turf/simulated/floor/bluespace
	slowdown = -1
	icon_state = "bluespace"
	desc = "Благодаря микротелепортациям на этих плитках можно двигаться с невероятной скоростью."
	floor_tile = /obj/item/stack/tile/bluespace

/obj/item/stack/tile/sepia
	name = "sepia floor tile"
	gender = FEMALE
	singular_name = "floor tile"
	desc = "Кажется, время рядом с этими плитками течёт очень медленно."
	icon_state = "tile-sepia"
	force = 6
	materials = list(MAT_METAL=500)
	throwforce = 10
	throw_speed = 3
	throw_range = 7
	turf_type = /turf/simulated/floor/sepia

/// Returns the six default Russian case forms.
/obj/item/stack/tile/sepia/get_ru_names()
	return alist(
		NOMINATIVE = "плитка цвета сепии",
		GENITIVE = "плитки цвета сепии",
		DATIVE = "плитке цвета сепии",
		ACCUSATIVE = "плитку цвета сепии",
		INSTRUMENTAL = "плиткой цвета сепии",
		PREPOSITIONAL = "плитке цвета сепии",
	)

/turf/simulated/floor/sepia
	slowdown = 2
	icon_state = "sepia"
	desc = "Кажется, время рядом с этими плитками течёт очень медленно."
	floor_tile = /obj/item/stack/tile/sepia
