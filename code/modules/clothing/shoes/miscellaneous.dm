/obj/item/clothing/shoes/mime
	name = "mime shoes"
	desc = "Пара аккуратных туфель мима."
	icon_state = "mime"
	item_color = "mime"

/obj/item/clothing/shoes/mime/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/mime::name)
		return ..()
	return alist(
		NOMINATIVE = "туфли мима",
		GENITIVE = "туфель мима",
		DATIVE = "туфлям мима",
		ACCUSATIVE = "туфли мима",
		INSTRUMENTAL = "туфлями мима",
		PREPOSITIONAL = "туфлях мима",
	)

/obj/item/clothing/shoes/combat //basic syndicate combat boots for nuke ops and mob corpses
	name = "combat boots"
	desc = "Прочные боевые ботинки."
	w_class = WEIGHT_CLASS_NORMAL
	can_cut_open = 1
	icon_state = "jackboots"
	item_state = "jackboots"
	armor = list(MELEE = 25, BULLET = 25, LASER = 25, ENERGY = 25, BOMB = 50, BIO = 10, FIRE = 70, ACID = 50)
	strip_delay = 70
	resistance_flags = NONE
	pickup_sound = 'sound/items/handling/pickup/boots_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/boots_drop.ogg'

/obj/item/clothing/shoes/combat/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/combat::name)
		return ..()
	return alist(
		NOMINATIVE = "боевые ботинки",
		GENITIVE = "боевых ботинок",
		DATIVE = "боевым ботинкам",
		ACCUSATIVE = "боевые ботинки",
		INSTRUMENTAL = "боевыми ботинками",
		PREPOSITIONAL = "боевых ботинках",
	)

/obj/item/clothing/shoes/combat/riot
	name = "riot boots"
	desc = "Ботинки службы безопасности для борьбы с беспорядками."
	can_cut_open = FALSE
	icon_state = "riotboots"
	item_state = "riotboots"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/shoes.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/shoes.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/shoes.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/shoes.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/shoes.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/shoes.dmi',
	)

/obj/item/clothing/shoes/combat/riot/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/combat/riot::name)
		return ..()
	return alist(
		NOMINATIVE = "противобунтовые ботинки",
		GENITIVE = "противобунтовых ботинок",
		DATIVE = "противобунтовым ботинкам",
		ACCUSATIVE = "противобунтовые ботинки",
		INSTRUMENTAL = "противобунтовыми ботинками",
		PREPOSITIONAL = "противобунтовых ботинках",
	)

/obj/item/clothing/shoes/combat/swat //overpowered boots for death squads
	name = "SWAT shoes"
	desc = "Ботинки спецназа."
	permeability_coefficient = 0.01
	armor = list(MELEE = 40, BULLET = 30, LASER = 25, ENERGY = 25, BOMB = 50, BIO = 30, FIRE = 90, ACID = 50)
	clothing_traits = list(TRAIT_NO_SLIP_WATER, TRAIT_NO_SLIP_ICE)

/// Special Reaction Team locker loadouts reuse this type under a mapped SRT name.
/obj/item/clothing/shoes/combat/swat/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/shoes/combat/swat/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/combat/swat::name)
		return ..()
	return alist(
		NOMINATIVE = "ботинки спецназа",
		GENITIVE = "ботинок спецназа",
		DATIVE = "ботинкам спецназа",
		ACCUSATIVE = "ботинки спецназа",
		INSTRUMENTAL = "ботинками спецназа",
		PREPOSITIONAL = "ботинках спецназа",
	)

/obj/item/clothing/shoes/sandal
	desc = "Пара простых деревянных сандалий."
	name = "sandals"
	icon_state = "wizard"
	strip_delay = 50
	put_on_delay = 50
	magical = TRUE
	clothing_flags = CASTING_CLOTHES

/obj/item/clothing/shoes/sandal/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/sandal::name)
		return ..()
	return alist(
		NOMINATIVE = "деревянные сандалии",
		GENITIVE = "деревянных сандалий",
		DATIVE = "деревянным сандалиям",
		ACCUSATIVE = "деревянные сандалии",
		INSTRUMENTAL = "деревянными сандалиями",
		PREPOSITIONAL = "деревянных сандалиях",
	)

/obj/item/clothing/shoes/sandal/marisa
	desc = "Пара волшебных чёрных туфель."
	name = "magic shoes"
	icon = 'icons/map_icons/clothing/shoes.dmi'
	icon_state = "/obj/item/clothing/shoes/color"
	post_init_icon_state = "sneakers"
	resistance_flags = FIRE_PROOF |  ACID_PROOF

/obj/item/clothing/shoes/sandal/marisa/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/sandal/marisa::name)
		return ..()
	return alist(
		NOMINATIVE = "волшебные чёрные туфли",
		GENITIVE = "волшебных чёрных туфель",
		DATIVE = "волшебным чёрным туфлям",
		ACCUSATIVE = "волшебные чёрные туфли",
		INSTRUMENTAL = "волшебными чёрными туфлями",
		PREPOSITIONAL = "волшебных чёрных туфлях",
	)

/obj/item/clothing/shoes/sandal/marisa/Initialize(mapload)
	. = ..()
	var/obj/item/clothing/shoes/color/black/temp_item = new(null)
	icon = temp_item.icon
	onmob_sheets = temp_item.onmob_sheets
	sprite_sheets = temp_item.sprite_sheets
	qdel(temp_item)

/obj/item/clothing/shoes/sandal/magic
	name = "magical sandals"
	desc = "Пара сандалий, наделённых магией."
	resistance_flags = FIRE_PROOF |  ACID_PROOF

/obj/item/clothing/shoes/sandal/magic/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/sandal/magic::name)
		return ..()
	return alist(
		NOMINATIVE = "волшебные сандалии",
		GENITIVE = "волшебных сандалий",
		DATIVE = "волшебным сандалиям",
		ACCUSATIVE = "волшебные сандалии",
		INSTRUMENTAL = "волшебными сандалиями",
		PREPOSITIONAL = "волшебных сандалиях",
	)

/obj/item/clothing/shoes/galoshes
	desc = "Жёлтая резиновая обувь, не скользящая на мокром полу."
	name = "galoshes"
	icon_state = "galoshes"
	permeability_coefficient = 0.05
	clothing_traits = list(TRAIT_NO_SLIP_WATER)
	slowdown = SHOES_SLOWDOWN+1
	strip_delay = 50
	put_on_delay = 50
	resistance_flags = NONE
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 40, ACID = 75)

/obj/item/clothing/shoes/galoshes/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/galoshes::name)
		return ..()
	return alist(
		NOMINATIVE = "галоши",
		GENITIVE = "галош",
		DATIVE = "галошам",
		ACCUSATIVE = "галоши",
		INSTRUMENTAL = "галошами",
		PREPOSITIONAL = "галошах",
	)

/obj/item/clothing/shoes/galoshes/dry
	name = "absorbent galoshes"
	desc = "Фиолетовая резиновая обувь препятствует скольжению и осушает намокший пол."
	icon_state = "galoshes_dry"

/obj/item/clothing/shoes/galoshes/dry/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/galoshes/dry::name)
		return ..()
	return alist(
		NOMINATIVE = "впитывающие галоши",
		GENITIVE = "впитывающих галош",
		DATIVE = "впитывающим галошам",
		ACCUSATIVE = "впитывающие галоши",
		INSTRUMENTAL = "впитывающими галошами",
		PREPOSITIONAL = "впитывающих галошах",
	)

/obj/item/clothing/shoes/galoshes/dry/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_SHOES_STEP_ACTION, PROC_REF(on_step))

/obj/item/clothing/shoes/galoshes/dry/proc/on_step()
	SIGNAL_HANDLER
	var/turf/simulated/t_loc = get_turf(src)
	SEND_SIGNAL(t_loc, COMSIG_TURF_MAKE_DRY, TURF_WET_WATER, TRUE, INFINITY)

/obj/item/clothing/shoes/galoshes/dry/lightweight /// for red janitor ert.
	slowdown = 0

/obj/item/clothing/shoes/clown_shoes
	desc = "Стандартная обувь любого шутника. Ну и размер! Ctrl + ЛКМ, чтобы включить или выключить переваливающуюся походку."
	name = "clown shoes"
	icon_state = "clown"
	item_state = "clown_shoes"
	slowdown = SHOES_SLOWDOWN+1
	item_color = "clown"
	var/enabled_waddle = TRUE

/obj/item/clothing/shoes/clown_shoes/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/clown_shoes::name)
		return ..()
	return alist(
		NOMINATIVE = "клоунские башмаки",
		GENITIVE = "клоунских башмаков",
		DATIVE = "клоунским башмакам",
		ACCUSATIVE = "клоунские башмаки",
		INSTRUMENTAL = "клоунскими башмаками",
		PREPOSITIONAL = "клоунских башмаках",
	)

/obj/item/clothing/shoes/clown_shoes/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/effects/clownstep1.ogg', 'sound/effects/clownstep2.ogg'), 50, falloff_exponent = 20) //die off quick please

/obj/item/clothing/shoes/clown_shoes/equipped(mob/user, slot, initial)
	. = ..()
	if(slot == ITEM_SLOT_FEET && enabled_waddle)
		user.AddElement(/datum/element/waddling)

/obj/item/clothing/shoes/clown_shoes/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	if(slot == ITEM_SLOT_FEET && enabled_waddle)
		user.RemoveElement(/datum/element/waddling)

/obj/item/clothing/shoes/clown_shoes/CtrlClick(mob/living/user)
	if(!isliving(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	if(user.get_active_hand() != src)
		to_chat(user, "Для этого нужно держать обувь в руке.")
		return
	if(!enabled_waddle)
		to_chat(user, span_notice("Вы отключаете компенсаторы переваливающейся походки!"))
		enabled_waddle = TRUE
	else
		to_chat(user, span_notice("Вы включаете компенсаторы переваливающейся походки!"))
		enabled_waddle = FALSE

/obj/item/clothing/shoes/clown_shoes/nodrop

/obj/item/clothing/shoes/clown_shoes/nodrop/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/shoes/clown_shoes/magical
	name = "magical clown shoes"
	desc = "Штатная обувь клоуна-волшебника. Огромная! И почему-то могущественная."
	magical = TRUE

/obj/item/clothing/shoes/clown_shoes/magical/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/clown_shoes/magical::name)
		return ..()
	return alist(
		NOMINATIVE = "волшебные клоунские башмаки",
		GENITIVE = "волшебных клоунских башмаков",
		DATIVE = "волшебным клоунским башмакам",
		ACCUSATIVE = "волшебные клоунские башмаки",
		INSTRUMENTAL = "волшебными клоунскими башмаками",
		PREPOSITIONAL = "волшебных клоунских башмаках",
	)

/obj/item/clothing/shoes/jackboots
	name = "jackboots"
	desc = "Боевые берцы Службы безопасности \"Нанотрейзен\". Для боевых задач и исключительно боевого настроя."
	can_cut_open = 1
	icon_state = "jackboots"
	item_state = "jackboots"
	item_color = "hosred"
	strip_delay = 50
	put_on_delay = 50
	resistance_flags = NONE
	pickup_sound = 'sound/items/handling/pickup/boots_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/boots_drop.ogg'

/obj/item/clothing/shoes/jackboots/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/jackboots::name)
		return ..()
	return alist(
		NOMINATIVE = "боевые берцы",
		GENITIVE = "боевых берцев",
		DATIVE = "боевым берцам",
		ACCUSATIVE = "боевые берцы",
		INSTRUMENTAL = "боевыми берцами",
		PREPOSITIONAL = "боевых берцах",
	)

/obj/item/clothing/shoes/jackboots/high
	name = "high jackboots"
	desc = "Защитные высокие берцы, предназначенные для боевых действий."
	icon_state = "highjacks"
	item_state = "highjacks"

/obj/item/clothing/shoes/jackboots/high/get_ru_names()
	return alist(
		NOMINATIVE = "высокие берцы",
		GENITIVE = "высоких берцов",
		DATIVE = "высоким берцам",
		ACCUSATIVE = "высокие берцы",
		INSTRUMENTAL = "высокими берцами",
		PREPOSITIONAL = "высоких берцах",
	)

/obj/item/clothing/shoes/jackboots/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/jackboots)

/obj/item/clothing/shoes/jackboots/jacksandals
	name = "jacksandals"
	desc = "Боевые сандалии Службы безопасности \"Нанотрейзен\". Да, такое тоже бывает."
	can_cut_open = 0
	icon_state = "jacksandal"
	item_color = "jacksandal"

/obj/item/clothing/shoes/jackboots/jacksandals/get_ru_names()
	return alist(
		NOMINATIVE = "боевые сандалии",
		GENITIVE = "боевых сандалий",
		DATIVE = "боевым сандалиям",
		ACCUSATIVE = "боевые сандалии",
		INSTRUMENTAL = "боевыми сандалиями",
		PREPOSITIONAL = "боевых сандалиях",
	)

/obj/item/clothing/shoes/jackboots/cross
	name = "jackcross"
	desc = "Штатные боевые кроссовки службы безопасности \"Нанотрейзен\". Да, такие тоже бывают."
	icon_state = "jackboots_cross"
	item_color = "jackboots_cross"
	can_cut_open = FALSE

/obj/item/clothing/shoes/jackboots/cross/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/jackboots/cross::name)
		return ..()
	return alist(
		NOMINATIVE = "боевые кроссовки",
		GENITIVE = "боевых кроссовок",
		DATIVE = "боевым кроссовкам",
		ACCUSATIVE = "боевые кроссовки",
		INSTRUMENTAL = "боевыми кроссовками",
		PREPOSITIONAL = "боевых кроссовках",
	)

/obj/item/clothing/shoes/jackboots/armored
	name = "armored shoes"
	desc = "Защитная обувь службы безопасности."
	icon_state = "armored_shoes"
	item_color = "armored_shoes"
	item_state = "armored_shoes"
	armor = list(MELEE = 5, BULLET = 25, LASER = 10, ENERGY = 5, BOMB = 5, BIO = 0, FIRE = 75, ACID = 75)
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/shoes.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/shoes.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/shoes.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/shoes.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/shoes.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/shoes.dmi',
	)

/obj/item/clothing/shoes/jackboots/armored/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/jackboots/armored::name)
		return ..()
	return alist(
		NOMINATIVE = "бронированные туфли",
		GENITIVE = "бронированных туфель",
		DATIVE = "бронированным туфлям",
		ACCUSATIVE = "бронированные туфли",
		INSTRUMENTAL = "бронированными туфлями",
		PREPOSITIONAL = "бронированных туфлях",
	)

/obj/item/clothing/shoes/workboots
	name = "work boots"
	desc = "Ботинки на толстой подошве для тяжёлой работы."
	can_cut_open = 1
	icon_state = "workboots"
	pickup_sound = 'sound/items/handling/pickup/boots_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/boots_drop.ogg'

/obj/item/clothing/shoes/workboots/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/workboots::name)
		return ..()
	return alist(
		NOMINATIVE = "рабочие ботинки",
		GENITIVE = "рабочих ботинок",
		DATIVE = "рабочим ботинкам",
		ACCUSATIVE = "рабочие ботинки",
		INSTRUMENTAL = "рабочими ботинками",
		PREPOSITIONAL = "рабочих ботинках",
	)

/obj/item/clothing/shoes/workboots/mining
	name = "mining boots"
	desc = "Шахтёрские ботинки со стальным носком для работы в опасных условиях. Отлично защищают пальцы от раздавливания."
	icon_state = "explorer"
	resistance_flags = FIRE_PROOF

/obj/item/clothing/shoes/workboots/mining/get_ru_names()
	return alist(
		NOMINATIVE = "шахтёрские ботинки",
		GENITIVE = "шахтёрских ботинок",
		DATIVE = "шахтёрским ботинкам",
		ACCUSATIVE = "шахтёрские ботинки",
		INSTRUMENTAL = "шахтёрскими ботинками",
		PREPOSITIONAL = "шахтёрских ботинках"
	)

/obj/item/clothing/shoes/workboots/mining/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/kitchen/knife/combat/survival))
		add_fingerprint(user)
		var/obj/item/kitchen/knife/combat/survival/knife = locate() in src
		if(knife)
			to_chat(user, span_warning("В креплении уже есть нож."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		to_chat(user, span_notice("Вы убрали нож внутрь ботинка."))
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

GAME_VERB_SRC(/obj/item/clothing/shoes/workboots/mining, verb_remove_knife, usr, "Достать нож", VERB_CATEGORY_HIDDEN)
	remove_knife(usr)

/obj/item/clothing/shoes/workboots/mining/proc/remove_knife(mob/user)
	if(issilicon(user))
		return
	if(can_use(user))
		var/obj/item/kitchen/knife/combat/survival/O = locate() in src
		if(O)
			to_chat(user, span_notice("Вы извлекли нож из ботинка."))
			O.forceMove_turf()
			if(ismob(loc))
				var/mob/M = loc
				if(M.get_active_hand() == null)
					M.put_in_hands(O, ignore_anim = FALSE)
					return
		else
			to_chat(user, span_warning("Крепление пустое."))
	else
		to_chat(user, span_notice("Сейчас вы не в состоянии сделать это."))

/obj/item/clothing/shoes/winterboots
	name = "winter boots"
	desc = "Сапоги с подкладкой из \"искусственного\" звериного меха."
	can_cut_open = 1
	icon_state = "winterboots"
	cold_protection = FEET|LEGS
	min_cold_protection_temperature = SHOES_MIN_TEMP_PROTECT
	heat_protection = FEET|LEGS
	max_heat_protection_temperature = SHOES_MAX_TEMP_PROTECT

/obj/item/clothing/shoes/winterboots/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/winterboots::name)
		return ..()
	return alist(
		NOMINATIVE = "зимние сапоги",
		GENITIVE = "зимних сапог",
		DATIVE = "зимним сапогам",
		ACCUSATIVE = "зимние сапоги",
		INSTRUMENTAL = "зимними сапогами",
		PREPOSITIONAL = "зимних сапогах",
	)

/obj/item/clothing/shoes/cult
	name = "boots"
	desc = "Ботинки, которые обычно носят культисты."
	icon_state = "cult"
	item_state = "cult"
	item_color = "cult"

	cold_protection = FEET
	min_cold_protection_temperature = SHOES_MIN_TEMP_PROTECT
	heat_protection = FEET
	max_heat_protection_temperature = SHOES_MAX_TEMP_PROTECT
	magical = TRUE

/obj/item/clothing/shoes/cult/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/cult::name)
		return ..()
	return alist(
		NOMINATIVE = "ботинки культиста",
		GENITIVE = "ботинок культиста",
		DATIVE = "ботинкам культиста",
		ACCUSATIVE = "ботинки культиста",
		INSTRUMENTAL = "ботинками культиста",
		PREPOSITIONAL = "ботинках культиста",
	)

/obj/item/clothing/shoes/cyborg
	name = "cyborg boots"
	desc = "Обувь от костюма робота."
	icon_state = "boots"

/obj/item/clothing/shoes/cyborg/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/cyborg::name)
		return ..()
	return alist(
		NOMINATIVE = "ботинки робота",
		GENITIVE = "ботинок робота",
		DATIVE = "ботинкам робота",
		ACCUSATIVE = "ботинки робота",
		INSTRUMENTAL = "ботинками робота",
		PREPOSITIONAL = "ботинках робота",
	)

/obj/item/clothing/shoes/slippers
	name = "bunny slippers"
	desc = "Пушистые!"
	icon_state = "slippers"
	item_state = "slippers"

/obj/item/clothing/shoes/slippers/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/slippers::name)
		return ..()
	return alist(
		NOMINATIVE = "тапочки с зайчиками",
		GENITIVE = "тапочек с зайчиками",
		DATIVE = "тапочкам с зайчиками",
		ACCUSATIVE = "тапочки с зайчиками",
		INSTRUMENTAL = "тапочками с зайчиками",
		PREPOSITIONAL = "тапочках с зайчиками",
	)

/obj/item/clothing/shoes/slippers_worn
	name = "worn bunny slippers"
	desc = "Когда-то были пушистыми..."
	icon_state = "slippers_worn"
	item_state = "slippers_worn"

/obj/item/clothing/shoes/slippers_worn/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/slippers_worn::name)
		return ..()
	return alist(
		NOMINATIVE = "потёртые тапочки с зайчиками",
		GENITIVE = "потёртых тапочек с зайчиками",
		DATIVE = "потёртым тапочкам с зайчиками",
		ACCUSATIVE = "потёртые тапочки с зайчиками",
		INSTRUMENTAL = "потёртыми тапочками с зайчиками",
		PREPOSITIONAL = "потёртых тапочках с зайчиками",
	)

/obj/item/clothing/shoes/laceup
	name = "laceup shoes"
	desc = "Последний писк моды. Уже начищены до блеска!"
	icon_state = "laceups"
	put_on_delay = 50

/obj/item/clothing/shoes/laceup/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/laceup::name)
		return ..()
	return alist(
		NOMINATIVE = "классические туфли на шнуровке",
		GENITIVE = "классических туфель на шнуровке",
		DATIVE = "классическим туфлям на шнуровке",
		ACCUSATIVE = "классические туфли на шнуровке",
		INSTRUMENTAL = "классическими туфлями на шнуровке",
		PREPOSITIONAL = "классических туфлях на шнуровке",
	)

/obj/item/clothing/shoes/laceup/cap
	name = "captain's laceup shoes"
	icon_state = "cap_laceups"
	item_state = "cap_laceups"

/obj/item/clothing/shoes/laceup/cap/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/laceup/cap::name)
		return ..()
	return alist(
		NOMINATIVE = "туфли капитана на шнуровке",
		GENITIVE = "туфель капитана на шнуровке",
		DATIVE = "туфлям капитана на шнуровке",
		ACCUSATIVE = "туфли капитана на шнуровке",
		INSTRUMENTAL = "туфлями капитана на шнуровке",
		PREPOSITIONAL = "туфлях капитана на шнуровке",
	)

/obj/item/clothing/shoes/roman
	name = "roman sandals"
	desc = "Сандалии с застёгивающимися кожаными ремешками."
	icon_state = "roman"
	item_state = "roman"
	strip_delay = 100
	put_on_delay = 100

/obj/item/clothing/shoes/roman/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/roman::name)
		return ..()
	return alist(
		NOMINATIVE = "римские сандалии",
		GENITIVE = "римских сандалий",
		DATIVE = "римским сандалиям",
		ACCUSATIVE = "римские сандалии",
		INSTRUMENTAL = "римскими сандалиями",
		PREPOSITIONAL = "римских сандалиях",
	)

/obj/item/clothing/shoes/centcom
	name = "dress shoes"
	desc = "Безупречно отполированы."
	icon_state = "laceups"

/obj/item/clothing/shoes/centcom/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/centcom::name)
		return ..()
	return alist(
		NOMINATIVE = "парадные туфли",
		GENITIVE = "парадных туфель",
		DATIVE = "парадным туфлям",
		ACCUSATIVE = "парадные туфли",
		INSTRUMENTAL = "парадными туфлями",
		PREPOSITIONAL = "парадных туфлях",
	)

/obj/item/clothing/shoes/griffin
	name = "griffon boots"
	desc = "Костюмная обувь в форме птичьих лап."
	icon_state = "griffinboots"
	item_state = "griffinboots"

/obj/item/clothing/shoes/griffin/get_ru_names()
	return alist(
		NOMINATIVE = "ботинки грифона",
		GENITIVE = "ботинок грифона",
		DATIVE = "ботинкам грифона",
		ACCUSATIVE = "ботинки грифона",
		INSTRUMENTAL = "ботинками грифона",
		PREPOSITIONAL = "ботинках грифона",
	)

/obj/item/clothing/shoes/fluff/noble_boot
	name = "noble boots"
	desc = "Удобные и практичные сапоги, достойные дворянина."
	icon_state = "noble_boot"
	item_color = "noble_boot"
	item_state = "noble_boot"

/obj/item/clothing/shoes/fluff/noble_boot/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/fluff/noble_boot::name)
		return ..()
	return alist(
		NOMINATIVE = "дворянские сапоги",
		GENITIVE = "дворянских сапог",
		DATIVE = "дворянским сапогам",
		ACCUSATIVE = "дворянские сапоги",
		INSTRUMENTAL = "дворянскими сапогами",
		PREPOSITIONAL = "дворянских сапогах",
	)

/obj/item/clothing/shoes/sandal/white
	name = "White Sandals"
	desc = "Белые медицинские сандалии."
	icon_state = "medsandal"
	item_state = "medsandal"

/obj/item/clothing/shoes/sandal/white/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/sandal/white::name)
		return ..()
	return alist(
		NOMINATIVE = "белые сандалии",
		GENITIVE = "белых сандалий",
		DATIVE = "белым сандалиям",
		ACCUSATIVE = "белые сандалии",
		INSTRUMENTAL = "белыми сандалиями",
		PREPOSITIONAL = "белых сандалиях",
	)

/obj/item/clothing/shoes/sandal/fancy
	name = "Fancy Sandals"
	desc = "Роскошные!"
	icon_state = "fancysandal"
	item_color = "fancysandal"

/obj/item/clothing/shoes/sandal/fancy/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/sandal/fancy::name)
		return ..()
	return alist(
		NOMINATIVE = "нарядные сандалии",
		GENITIVE = "нарядных сандалий",
		DATIVE = "нарядным сандалиям",
		ACCUSATIVE = "нарядные сандалии",
		INSTRUMENTAL = "нарядными сандалиями",
		PREPOSITIONAL = "нарядных сандалиях",
	)

/obj/item/clothing/shoes/cursedclown
	name = "cursed clown shoes"
	desc = "Плесневелые клоунские шлёпанцы. Почему-то неоново-зелёные."
	icon = 'icons/goonstation/objects/clothing/feet.dmi'
	icon_state = "cursedclown"
	item_state = "cclown_shoes"
	onmob_sheets = list(
		ITEM_SLOT_FEET_STRING = 'icons/goonstation/mob/clothing/feet.dmi',
	)
	lefthand_file = 'icons/goonstation/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'icons/goonstation/mob/inhands/clothing_righthand.dmi'
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/shoes/cursedclown/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/cursedclown::name)
		return ..()
	return alist(
		NOMINATIVE = "проклятые клоунские башмаки",
		GENITIVE = "проклятых клоунских башмаков",
		DATIVE = "проклятым клоунским башмакам",
		ACCUSATIVE = "проклятые клоунские башмаки",
		INSTRUMENTAL = "проклятыми клоунскими башмаками",
		PREPOSITIONAL = "проклятых клоунских башмаках",
	)

/obj/item/clothing/shoes/cursedclown/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)
	AddComponent(/datum/component/squeak, list('sound/effects/clownstep1.ogg', 'sound/effects/clownstep2.ogg'), 50, falloff_exponent = 20) //die off quick please

/obj/item/clothing/shoes/clown_shoes/false_cluwne_shoes
	name = "cursed clown shoes"
	desc = "Плесневелые клоунские шлёпанцы. Почему-то неоново-зелёные."
	icon = 'icons/goonstation/objects/clothing/feet.dmi'
	icon_state = "cursedclown"
	item_state = "cclown_shoes"
	onmob_sheets = list(
		ITEM_SLOT_FEET_STRING = 'icons/goonstation/mob/clothing/feet.dmi',
	)
	lefthand_file = 'icons/goonstation/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'icons/goonstation/mob/inhands/clothing_righthand.dmi'

/obj/item/clothing/shoes/clown_shoes/false_cluwne_shoes/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/clown_shoes/false_cluwne_shoes::name)
		return ..()
	return alist(
		NOMINATIVE = "проклятые клоунские башмаки",
		GENITIVE = "проклятых клоунских башмаков",
		DATIVE = "проклятым клоунским башмакам",
		ACCUSATIVE = "проклятые клоунские башмаки",
		INSTRUMENTAL = "проклятыми клоунскими башмаками",
		PREPOSITIONAL = "проклятых клоунских башмаках",
	)

/obj/item/clothing/shoes/singery
	name = "yellow performer's boots"
	desc = "Эти ботинки созданы для танцев."
	icon_state = "ysing"
	put_on_delay = 50

/obj/item/clothing/shoes/singery/get_ru_names()
	return alist(
		NOMINATIVE = "жёлтые ботинки артиста",
		GENITIVE = "жёлтых ботинок артиста",
		DATIVE = "жёлтым ботинкам артиста",
		ACCUSATIVE = "жёлтые ботинки артиста",
		INSTRUMENTAL = "жёлтыми ботинками артиста",
		PREPOSITIONAL = "жёлтых ботинках артиста",
	)

/obj/item/clothing/shoes/singerb
	name = "blue performer's boots"
	desc = "Эти ботинки созданы для танцев."
	icon_state = "bsing"
	put_on_delay = 50

/obj/item/clothing/shoes/singerb/get_ru_names()
	return alist(
		NOMINATIVE = "синие ботинки артиста",
		GENITIVE = "синих ботинок артиста",
		DATIVE = "синим ботинкам артиста",
		ACCUSATIVE = "синие ботинки артиста",
		INSTRUMENTAL = "синими ботинками артиста",
		PREPOSITIONAL = "синих ботинках артиста",
	)

/obj/item/clothing/shoes/cowboy
	name = "cowboy boots"
	desc = "Пара коричневых ковбойских сапог."
	icon_state = "cowboy_brown"
	item_color = "cowboy_brown"
	pickup_sound = 'sound/items/handling/pickup/boots_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/boots_drop.ogg'

/obj/item/clothing/shoes/cowboy/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/cowboy::name)
		return ..()
	return alist(
		NOMINATIVE = "ковбойские сапоги",
		GENITIVE = "ковбойских сапог",
		DATIVE = "ковбойским сапогам",
		ACCUSATIVE = "ковбойские сапоги",
		INSTRUMENTAL = "ковбойскими сапогами",
		PREPOSITIONAL = "ковбойских сапогах",
	)

/obj/item/clothing/shoes/cowboy/black
	name = "black cowboy boots"
	desc = "Чёрные сапоги для лихого угонщика скота."
	icon_state = "cowboy_black"
	item_color = "cowboy_black"

/obj/item/clothing/shoes/cowboy/black/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/cowboy/black::name)
		return ..()
	return alist(
		NOMINATIVE = "чёрные ковбойские сапоги",
		GENITIVE = "чёрных ковбойских сапог",
		DATIVE = "чёрным ковбойским сапогам",
		ACCUSATIVE = "чёрные ковбойские сапоги",
		INSTRUMENTAL = "чёрными ковбойскими сапогами",
		PREPOSITIONAL = "чёрных ковбойских сапогах",
	)

/obj/item/clothing/shoes/cowboy/white
	name = "white cowboy boots"
	desc = "Для хозяина ранчо в душе."
	icon_state = "cowboy_white"
	item_color = "cowboy_white"

/// Returns null for custom boot names without explicit instance forms.
/obj/item/clothing/shoes/cowboy/white/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/shoes/cowboy/white/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/cowboy/white::name)
		return ..()
	return alist(
		NOMINATIVE = "белые ковбойские сапоги",
		GENITIVE = "белых ковбойских сапог",
		DATIVE = "белым ковбойским сапогам",
		ACCUSATIVE = "белые ковбойские сапоги",
		INSTRUMENTAL = "белыми ковбойскими сапогами",
		PREPOSITIONAL = "белых ковбойских сапогах",
	)

/obj/item/clothing/shoes/cowboy/fancy
	name = "bilton wrangler boots"
	desc = "Настоящая высокая мода из Японифорнии. Вряд ли эти сапоги когда-либо бывали рядом с коровами."
	icon_state = "cowboy_fancy"
	item_color = "cowboy_fancy"

/obj/item/clothing/shoes/cowboy/fancy/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/cowboy/fancy::name)
		return ..()
	return alist(
		NOMINATIVE = "сапоги \"Билтон Рэнглер\"",
		GENITIVE = "сапог \"Билтон Рэнглер\"",
		DATIVE = "сапогам \"Билтон Рэнглер\"",
		ACCUSATIVE = "сапоги \"Билтон Рэнглер\"",
		INSTRUMENTAL = "сапогами \"Билтон Рэнглер\"",
		PREPOSITIONAL = "сапогах \"Билтон Рэнглер\"",
	)

/obj/item/clothing/shoes/cowboy/pink
	name = "pink cowgirl boots"
	desc = "Для лихой покорительницы Дикого Запада."
	icon_state = "cowboyboots_pink"
	item_color = "cowboyboots_pink"

/obj/item/clothing/shoes/cowboy/pink/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/cowboy/pink::name)
		return ..()
	return alist(
		NOMINATIVE = "розовые ковбойские сапоги",
		GENITIVE = "розовых ковбойских сапог",
		DATIVE = "розовым ковбойским сапогам",
		ACCUSATIVE = "розовые ковбойские сапоги",
		INSTRUMENTAL = "розовыми ковбойскими сапогами",
		PREPOSITIONAL = "розовых ковбойских сапогах",
	)

/obj/item/clothing/shoes/cowboy/lizard
	name = "lizard skin boots"
	desc = "Изнутри доносится тихое шипение. Надеетесь, что это просто печальный призрак."
	icon_state = "lizardboots_green"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 40, ACID = 0) //lizards like to stay warm

/obj/item/clothing/shoes/cowboy/lizard/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/cowboy/lizard::name)
		return ..()
	return alist(
		NOMINATIVE = "сапоги из кожи ящера",
		GENITIVE = "сапог из кожи ящера",
		DATIVE = "сапогам из кожи ящера",
		ACCUSATIVE = "сапоги из кожи ящера",
		INSTRUMENTAL = "сапогами из кожи ящера",
		PREPOSITIONAL = "сапогах из кожи ящера",
	)

/obj/item/clothing/shoes/cowboy/lizardmasterwork
	name = "Hugs-The-Feet lizard skin boots"
	desc = "Мастерски сшитые сапоги из кожи ящера."
	icon_state = "lizardboots_blue"

/obj/item/clothing/shoes/cowboy/lizardmasterwork/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/cowboy/lizardmasterwork::name)
		return ..()
	return alist(
		NOMINATIVE = "сапоги \"Обнимает-Ступни\"",
		GENITIVE = "сапог \"Обнимает-Ступни\"",
		DATIVE = "сапогам \"Обнимает-Ступни\"",
		ACCUSATIVE = "сапоги \"Обнимает-Ступни\"",
		INSTRUMENTAL = "сапогами \"Обнимает-Ступни\"",
		PREPOSITIONAL = "сапогах \"Обнимает-Ступни\"",
	)

/obj/effect/spawner/lootdrop/lizardboots
	name = "random lizard boot quality"
	desc = "Which ever gets picked, the lizard race loses"
	icon = 'icons/obj/clothing/shoes.dmi'
	icon_state = "lizardboots_green"
	loot = list(
		/obj/item/clothing/shoes/cowboy/lizard = 7,
		/obj/item/clothing/shoes/cowboy/lizardmasterwork = 1,
	)

/obj/item/clothing/shoes/footwraps
	name = "cloth footwraps"
	desc = "Полосы обработанной ткани для обмотки лап или ступней."
	icon_state = "clothwrap"
	item_state = "clothwrap"
	silence_steps = TRUE
	var/paintable = TRUE

/obj/item/clothing/shoes/footwraps/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/footwraps::name)
		return ..()
	return alist(
		NOMINATIVE = "тканевые обмотки",
		GENITIVE = "тканевых обмоток",
		DATIVE = "тканевым обмоткам",
		ACCUSATIVE = "тканевые обмотки",
		INSTRUMENTAL = "тканевыми обмотками",
		PREPOSITIONAL = "тканевых обмотках",
	)

/obj/item/clothing/shoes/footwraps/ComponentInitialize()
	if(paintable)
		AddComponent(/datum/component/spraycan_paintable)

/obj/item/clothing/shoes/footwraps/goliath
	name = "goliath hide footwraps"
	desc = "Эти обмотки, изготовленные из шкуры голиафа, подарят вашим ступням ощущение уюта и безопасности, оставаясь при этом дышащими и лёгкими."
	icon_state = "footwraps_goliath"
	item_state = "footwraps_goliath"
	armor = list(MELEE = 10, BULLET = 10, LASER = 15, ENERGY = 5, BOMB = 10, BIO = 0, FIRE = 10, ACID = 0)
	resistance_flags = FIRE_PROOF
	paintable = FALSE

/obj/item/clothing/shoes/footwraps/goliath/get_ru_names()
	return alist(
		NOMINATIVE = "обмотки из шкуры голиафа",
		GENITIVE = "обмоток из шкуры голиафа",
		DATIVE = "обмоткам из шкуры голиафа",
		ACCUSATIVE = "обмотки из шкуры голиафа",
		INSTRUMENTAL = "обмотками из шкуры голиафа",
		PREPOSITIONAL = "обмотках из шкуры голиафа",
	)

/obj/item/clothing/shoes/footwraps/dragon
	name = "ash drake hide footwraps"
	desc = "Эти обмотки, изготовленные из шкуры пепельного дракона, обеспечат вам комфорт и безопасность ваших ног, оставаясь при этом лёгкими и дышащими."
	icon_state = "footwraps_dragon"
	item_state = "footwraps_dragon"
	armor = list(MELEE = 10, BULLET = 10, LASER = 15, ENERGY = 10, BOMB = 0, BIO = 10, FIRE = 15, ACID = 0)
	resistance_flags = FIRE_PROOF | ACID_PROOF
	paintable = FALSE

/obj/item/clothing/shoes/footwraps/dragon/get_ru_names()
	return alist(
		NOMINATIVE = "обмотки из шкуры пепельного дракона",
		GENITIVE = "обмоток из шкуры пепельного дракона",
		DATIVE = "обмоткам из шкуры пепельного дракона",
		ACCUSATIVE = "обмотки из шкуры пепельного дракона",
		INSTRUMENTAL = "обмотками из шкуры пепельного дракона",
		PREPOSITIONAL = "обмотках из шкуры пепельного дракона",
	)

/obj/item/clothing/shoes/bhop
	name = "jump boots"
	desc = "Специальные ботинки со встроенной системой для прыжков."
	icon_state = "jetboots"
	item_state = "jetboots"
	item_color = "hosred"
	resistance_flags = FIRE_PROOF
	actions_types = list(/datum/action/item_action/bhop)
	permeability_coefficient = 0.05
	var/jumpdistance = 5 //-1 from to see the actual distance, e.g 4 goes over 3 tiles
	var/jumpspeed = 3
	var/recharging_rate = 60 //default 6 seconds between each dash
	var/recharging_time = 0 //time until next dash
	var/datum/callback/last_jump = null

/obj/item/clothing/shoes/bhop/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/bhop::name)
		return ..()
	return alist(
		NOMINATIVE = "прыжковые ботинки",
		GENITIVE = "прыжковых ботинок",
		DATIVE = "прыжковым ботинкам",
		ACCUSATIVE = "прыжковые ботинки",
		INSTRUMENTAL = "прыжковыми ботинками",
		PREPOSITIONAL = "прыжковых ботинках",
	)

/obj/item/clothing/shoes/bhop/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot == ITEM_SLOT_FEET)
		return TRUE

/obj/item/clothing/shoes/bhop/ui_action_click(mob/user, datum/action/action, leftclick)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/jumper = user
	if(jumper.shoes != src)
		to_chat(user, span_warning("Сначала наденьте [declent_ru(ACCUSATIVE)]!"))
		return
	if(recharging_time > world.time)
		to_chat(user, span_warning("Механизм прыжка ещё не перезарядился!"))
		return
	if(user.throwing)
		to_chat(user, span_warning("Нельзя прыгнуть во время другого прыжка!"))
		return
	if(jumper.no_gravity())
		to_chat(user, span_warning("Нельзя прыгнуть без гравитации!"))
		return

	var/atom/target = get_edge_target_turf(user, user.dir) //gets the user's direction

	if(last_jump) //in case we are trying to perfom jumping while first jump was not complete
		last_jump.Invoke()
	ADD_TRAIT(user, TRAIT_MOVE_FLYING, ITEM_JUMP_BOOTS_TRAIT)
	var/after_jump_callback = CALLBACK(src, PROC_REF(after_jump), user)
	if(user.throw_at(target, jumpdistance, jumpspeed, spin = FALSE, diagonals_first = TRUE, callback = after_jump_callback))
		last_jump = after_jump_callback
		playsound(src, 'sound/effects/stealthoff.ogg', 50, TRUE, 1)
		user.visible_message(span_warning("[user] соверша[PLUR_ET_YUT(user)] прыжок вперёд!"))
		recharging_time = world.time + recharging_rate
	else
		to_chat(user, span_warning("Что-то мешает прыгнуть вперёд!"))
		after_jump(user)

/obj/item/clothing/shoes/bhop/proc/after_jump(mob/user)
	REMOVE_TRAIT(user, TRAIT_MOVE_FLYING, ITEM_JUMP_BOOTS_TRAIT)
	last_jump = null

/obj/item/clothing/shoes/bhop/clown
	name = "clown shoes"
	desc = "Стандартные клоунские башмаки. Чёрт возьми, они такие огромные!"
	icon_state = "clown"
	item_state = "clown_shoes"
	slowdown = SHOES_SLOWDOWN+1
	item_color = "clown"
	actions_types = list(/datum/action/item_action/bhop/clown)
	var/enabled_waddle = TRUE
	jumpdistance = 7//-1 from to see the actual distance, e.g 7 goes over 6 tiles

/obj/item/clothing/shoes/bhop/clown/examine_more(mob/user)
	. = ..()
	. += span_warning("Эти ботинки снабжены специальным механизмом для прыжков, работающим на основе технологии \"хонк-спейс\", позволяя выполнять захватывающие акробатические трюки!")

/obj/item/clothing/shoes/bhop/clown/get_ru_names()
	return alist(
		NOMINATIVE = "клоунские башмаки",
		GENITIVE = "клоунских башмаков",
		DATIVE = "клоунским башмакам",
		ACCUSATIVE = "клоунские башмаки",
		INSTRUMENTAL = "клоунскими башмаками",
		PREPOSITIONAL = "клоунских башмаках",
	)

/obj/item/clothing/shoes/bhop/clown/ui_action_click(mob/user, datum/action/action, leftclick)
	user.emote("flip")
	. = ..()

/obj/item/clothing/shoes/bhop/clown/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/effects/clownstep1.ogg', 'sound/effects/clownstep2.ogg'), 50, falloff_exponent = 20) //die off quick please

/obj/item/clothing/shoes/bhop/clown/equipped(mob/user, slot, initial)
	. = ..()
	if(slot == ITEM_SLOT_FEET && enabled_waddle)
		user.AddElement(/datum/element/waddling)

/obj/item/clothing/shoes/bhop/clown/dropped(mob/user, silent = FALSE)
	. = ..()
	user.RemoveElement(/datum/element/waddling)

/obj/item/clothing/shoes/bhop/clown/CtrlClick(mob/living/user)
	if(!isliving(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	if(user.get_active_hand() != src)
		balloon_alert(user, "нужно держать в руках!")
		return
	if(!enabled_waddle)
		balloon_alert(user, "развалочка включена")
		enabled_waddle = TRUE
	else
		balloon_alert(user, "развалочка выключена")
		enabled_waddle = FALSE

/obj/item/clothing/shoes/ducky
	name = "rubber ducky shoes"
	desc = "Эти тапочки сделаны, чтобы крякать, и они реально крякают!"
	icon_state = "ducky"
	item_state = "ducky"

/obj/item/clothing/shoes/ducky/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/ducky::name)
		return ..()
	return alist(
		NOMINATIVE = "тапочки с уточками",
		GENITIVE = "тапочек с уточками",
		DATIVE = "тапочкам с уточками",
		ACCUSATIVE = "тапочки с уточками",
		INSTRUMENTAL = "тапочками с уточками",
		PREPOSITIONAL = "тапочках с уточками",
	)

/obj/item/clothing/shoes/ducky/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/items/squeaktoy.ogg'), 50, falloff_exponent = 20) //die off quick please

/obj/item/clothing/shoes/pathtreads
	name = "pathfinder treads"
	desc = "Массивные хитиновые ботинки ручной работы."
	icon_state = "pathtreads"
	item_state = "pathtreads"
	body_parts_covered = LEGS|FEET
	resistance_flags = FIRE_PROOF
	heat_protection = LEGS|FEET
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	cold_protection = LEGS|FEET
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT

/obj/item/clothing/shoes/pathtreads/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/pathtreads::name)
		return ..()
	return alist(
		NOMINATIVE = "ботинки следопыта",
		GENITIVE = "ботинок следопыта",
		DATIVE = "ботинкам следопыта",
		ACCUSATIVE = "ботинки следопыта",
		INSTRUMENTAL = "ботинками следопыта",
		PREPOSITIONAL = "ботинках следопыта",
	)

/obj/item/clothing/shoes/mr_chang_sandals
	name = "Flashy slippers"
	desc = "Деревянные тапочки. Поддерживают мировую экономику."
	icon_state = "mr_chang_sandals"
	item_state = "mr_chang_sandals"

/obj/item/clothing/shoes/mr_chang_sandals/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/mr_chang_sandals::name)
		return ..()
	return alist(
		NOMINATIVE = "броские тапочки",
		GENITIVE = "броских тапочек",
		DATIVE = "броским тапочкам",
		ACCUSATIVE = "броские тапочки",
		INSTRUMENTAL = "броскими тапочками",
		PREPOSITIONAL = "броских тапочках",
	)

/obj/item/clothing/shoes/combat/commando //basic syndicate combat boots for nuke ops and mob corpses
	name = "Black military boots"
	desc = "Добротные чёрные военные ботинки с металлическими подошвами."
	can_cut_open = FALSE
	icon_state = "commandos_boots"
	item_state = "commandos_boots"

/obj/item/clothing/shoes/combat/commando/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/combat/commando::name)
		return ..()
	return alist(
		NOMINATIVE = "чёрные военные ботинки",
		GENITIVE = "чёрных военных ботинок",
		DATIVE = "чёрным военным ботинкам",
		ACCUSATIVE = "чёрные военные ботинки",
		INSTRUMENTAL = "чёрными военными ботинками",
		PREPOSITIONAL = "чёрных военных ботинках",
	)

/obj/item/clothing/shoes/leather_boots
	name = "high leather boots"
	desc = "Высокие сапоги из кожи."
	icon_state = "leather_boots"
	item_state = "leather_boots"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/shoes.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/shoes.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/shoes.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/shoes.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/shoes.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/shoes.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/shoes.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/shoes.dmi',
	)

/obj/item/clothing/shoes/leather_boots/get_ru_names()
	if(initial(name) != /obj/item/clothing/shoes/leather_boots::name)
		return ..()
	return alist(
		NOMINATIVE = "высокие кожаные сапоги",
		GENITIVE = "высоких кожаных сапог",
		DATIVE = "высоким кожаным сапогам",
		ACCUSATIVE = "высокие кожаные сапоги",
		INSTRUMENTAL = "высокими кожаными сапогами",
		PREPOSITIONAL = "высоких кожаных сапогах",
	)

/obj/item/clothing/shoes/chad
	name = "Chad shoes"
	desc = "Сапоги с сильной аурой."
	icon_state = "chadboots"
	item_state = "chadboots"
	species_restricted = list(SPECIES_HUMAN)

/obj/item/clothing/shoes/chad/get_ru_names()
	return alist(
		NOMINATIVE = "сапоги Гигачада",
		GENITIVE = "сапог Гигачада",
		DATIVE = "сапогам Гигачада",
		ACCUSATIVE = "сапоги Гигачада",
		INSTRUMENTAL = "сапогами Гигачада",
		PREPOSITIONAL = "сапогах Гигачада",
	)

/obj/item/clothing/shoes/crocks
	name = "crocks shoes"
	desc = "Пара резиновых сабо. Выглядят как сплавленная воедино дешевая пластмасса."
	icon_state = "crocks"
	item_state = "crocks"
	species_restricted = list("exclude", SPECIES_ASHWALKER_BASIC, SPECIES_ASHWALKER_SHAMAN, SPECIES_UNATHI)

/obj/item/clothing/shoes/crocks/get_ru_names()
	return alist(
		NOMINATIVE = "резиновые сабо",
		GENITIVE = "резиновых сабо",
		DATIVE = "резиновым сабо",
		ACCUSATIVE = "резиновые сабо",
		INSTRUMENTAL = "резиновыми сабо",
		PREPOSITIONAL = "резиновых сабо",
	)
