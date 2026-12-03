/obj/item/clothing/shoes/mime
	name = "mime shoes"
	icon_state = "mime"
	item_color = "mime"

/obj/item/clothing/shoes/combat //basic syndicate combat boots for nuke ops and mob corpses
	name = "combat boots"
	desc = "High speed, low drag combat boots."
	w_class = WEIGHT_CLASS_NORMAL
	can_cut_open = 1
	icon_state = "jackboots"
	item_state = "jackboots"
	armor = list(MELEE = 25, BULLET = 25, LASER = 25, ENERGY = 25, BOMB = 50, BIO = 10, FIRE = 70, ACID = 50, ABSORPTION = 10)
	strip_delay = 70
	resistance_flags = NONE
	pickup_sound = 'sound/items/handling/pickup/boots_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/boots_drop.ogg'

/obj/item/clothing/shoes/combat/riot
	name = "riot boots"
	desc = "High speed, low drag riot boots."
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

/obj/item/clothing/shoes/combat/swat //overpowered boots for death squads
	name = "SWAT shoes"
	desc = "High speed, no drag combat boots."
	permeability_coefficient = 0.01
	armor = list(MELEE = 40, BULLET = 30, LASER = 25, ENERGY = 25, BOMB = 50, BIO = 30, FIRE = 90, ACID = 50, ABSORPTION = 15)
	clothing_traits = list(TRAIT_NO_SLIP_WATER, TRAIT_NO_SLIP_ICE)

/obj/item/clothing/shoes/sandal
	desc = "A pair of rather plain, wooden sandals."
	name = "sandals"
	icon_state = "wizard"
	strip_delay = 50
	put_on_delay = 50
	magical = TRUE
	clothing_flags = CASTING_CLOTHES

/obj/item/clothing/shoes/sandal/marisa
	desc = "A pair of magic, black shoes."
	name = "magic shoes"
	icon = 'icons/map_icons/clothing/shoes.dmi'
	icon_state = "/obj/item/clothing/shoes/color"
	post_init_icon_state = "sneakers"
	resistance_flags = FIRE_PROOF |  ACID_PROOF

/obj/item/clothing/shoes/sandal/marisa/Initialize(mapload)
	. = ..()
	var/obj/item/clothing/shoes/color/black/temp_item = new(null)
	icon = temp_item.icon
	onmob_sheets = temp_item.onmob_sheets
	sprite_sheets = temp_item.sprite_sheets
	qdel(temp_item)

/obj/item/clothing/shoes/sandal/magic
	name = "magical sandals"
	desc = "A pair of sandals imbued with magic."
	resistance_flags = FIRE_PROOF |  ACID_PROOF

/obj/item/clothing/shoes/galoshes
	desc = "A pair of yellow rubber boots, designed to prevent slipping on wet surfaces."
	name = "galoshes"
	icon_state = "galoshes"
	permeability_coefficient = 0.05
	clothing_traits = list(TRAIT_NO_SLIP_WATER)
	slowdown = SHOES_SLOWDOWN+1
	strip_delay = 50
	put_on_delay = 50
	resistance_flags = NONE
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 40, ACID = 75, ABSORPTION = 5)

/obj/item/clothing/shoes/galoshes/dry
	name = "absorbent galoshes"
	desc = "A pair of purple rubber boots, designed to prevent slipping on wet surfaces while also drying them."
	icon_state = "galoshes_dry"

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
	desc = "The prankster's standard-issue clowning shoes. Damn they're huge! Ctrl-click to toggle the waddle dampeners!"
	name = "clown shoes"
	icon_state = "clown"
	item_state = "clown_shoes"
	slowdown = SHOES_SLOWDOWN+1
	item_color = "clown"
	var/enabled_waddle = TRUE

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
		to_chat(user, "You must hold [src] in your hand to do this.")
		return
	if(!enabled_waddle)
		to_chat(user, span_notice("You switch off the waddle dampeners!"))
		enabled_waddle = TRUE
	else
		to_chat(user, span_notice("You switch on the waddle dampeners!"))
		enabled_waddle = FALSE

/obj/item/clothing/shoes/clown_shoes/nodrop

/obj/item/clothing/shoes/clown_shoes/nodrop/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/shoes/clown_shoes/magical
	name = "magical clown shoes"
	desc = "Standard-issue shoes of the wizarding class clown. Damn they're huge! And powerful! Somehow."
	magical = TRUE

/obj/item/clothing/shoes/jackboots
	name = "jackboots"
	desc = "Nanotrasen-issue Security combat boots for combat scenarios or combat situations. All combat, all the time."
	can_cut_open = 1
	icon_state = "jackboots"
	item_state = "jackboots"
	item_color = "hosred"
	strip_delay = 50
	put_on_delay = 50
	resistance_flags = NONE
	pickup_sound = 'sound/items/handling/pickup/boots_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/boots_drop.ogg'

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
	desc = "Nanotrasen-issue Security combat sandals for combat scenarios. They're jacksandals, however that works."
	can_cut_open = 0
	icon_state = "jacksandal"
	item_color = "jacksandal"

/obj/item/clothing/shoes/jackboots/cross
	name = "jackcross"
	desc = "Nanotrasen-issue Security combat cross for combat scenarios. They're jackcross, however that works."
	icon_state = "jackboots_cross"
	item_color = "jackboots_cross"
	can_cut_open = FALSE

/obj/item/clothing/shoes/jackboots/armored
	name = "armored shoes"
	desc = "Combat shoed for combat scenarios. When you need some ballistic protection."
	icon_state = "armored_shoes"
	item_color = "armored_shoes"
	item_state = "armored_shoes"
	armor = list(MELEE = 5, BULLET = 25, LASER = 10, ENERGY = 5, BOMB = 5, BIO = 0, FIRE = 75, ACID = 75, ABSORPTION = 40)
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

/obj/item/clothing/shoes/workboots
	name = "work boots"
	desc = "Thick-soled boots for industrial work environments."
	can_cut_open = 1
	icon_state = "workboots"
	pickup_sound = 'sound/items/handling/pickup/boots_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/boots_drop.ogg'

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
	desc = "Boots lined with 'synthetic' animal fur."
	can_cut_open = 1
	icon_state = "winterboots"
	cold_protection = FEET|LEGS
	min_cold_protection_temperature = SHOES_MIN_TEMP_PROTECT
	heat_protection = FEET|LEGS
	max_heat_protection_temperature = SHOES_MAX_TEMP_PROTECT

/obj/item/clothing/shoes/cult
	name = "boots"
	desc = "A pair of boots usually worn by cultists."
	icon_state = "cult"
	item_state = "cult"
	item_color = "cult"

	cold_protection = FEET
	min_cold_protection_temperature = SHOES_MIN_TEMP_PROTECT
	heat_protection = FEET
	max_heat_protection_temperature = SHOES_MAX_TEMP_PROTECT
	magical = TRUE

/obj/item/clothing/shoes/cyborg
	name = "cyborg boots"
	desc = "Shoes for a cyborg costume"
	icon_state = "boots"

/obj/item/clothing/shoes/slippers
	name = "bunny slippers"
	desc = "Fluffy!"
	icon_state = "slippers"
	item_state = "slippers"

/obj/item/clothing/shoes/slippers_worn
	name = "worn bunny slippers"
	desc = "Fluffy..."
	icon_state = "slippers_worn"
	item_state = "slippers_worn"

/obj/item/clothing/shoes/laceup
	name = "laceup shoes"
	desc = "The height of fashion, and they're pre-polished!"
	icon_state = "laceups"
	put_on_delay = 50

/obj/item/clothing/shoes/laceup/cap
	name = "captain's laceup shoes"
	icon_state = "cap_laceups"
	item_state = "cap_laceups"

/obj/item/clothing/shoes/roman
	name = "roman sandals"
	desc = "Sandals with buckled leather straps on it."
	icon_state = "roman"
	item_state = "roman"
	strip_delay = 100
	put_on_delay = 100

/obj/item/clothing/shoes/centcom
	name = "dress shoes"
	desc = "They appear impeccably polished."
	icon_state = "laceups"

/obj/item/clothing/shoes/griffin
	name = "griffon boots"
	desc = "A pair of costume boots fashioned after bird talons."
	icon_state = "griffinboots"
	item_state = "griffinboots"

/obj/item/clothing/shoes/fluff/noble_boot
	name = "noble boots"
	desc = "The boots are economically designed to balance function and comfort, so that you can step on peasants without having to worry about blisters. The leather also resists unwanted blood stains."
	icon_state = "noble_boot"
	item_color = "noble_boot"
	item_state = "noble_boot"

/obj/item/clothing/shoes/sandal/white
	name = "White Sandals"
	desc = "Medical sandals that nerds wear."
	icon_state = "medsandal"
	item_state = "medsandal"

/obj/item/clothing/shoes/sandal/fancy
	name = "Fancy Sandals"
	desc = "FANCY!!."
	icon_state = "fancysandal"
	item_color = "fancysandal"

/obj/item/clothing/shoes/cursedclown
	name = "cursed clown shoes"
	desc = "Moldering clown flip flops. They're neon green for some reason."
	icon = 'icons/goonstation/objects/clothing/feet.dmi'
	icon_state = "cursedclown"
	item_state = "cclown_shoes"
	onmob_sheets = list(
		ITEM_SLOT_FEET_STRING = 'icons/goonstation/mob/clothing/feet.dmi',
	)
	lefthand_file = 'icons/goonstation/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'icons/goonstation/mob/inhands/clothing_righthand.dmi'
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/shoes/cursedclown/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)
	AddComponent(/datum/component/squeak, list('sound/effects/clownstep1.ogg', 'sound/effects/clownstep2.ogg'), 50, falloff_exponent = 20) //die off quick please

/obj/item/clothing/shoes/clown_shoes/false_cluwne_shoes
	name = "cursed clown shoes"
	desc = "Moldering clown flip flops. They're neon green for some reason."
	icon = 'icons/goonstation/objects/clothing/feet.dmi'
	icon_state = "cursedclown"
	item_state = "cclown_shoes"
	onmob_sheets = list(
		ITEM_SLOT_FEET_STRING = 'icons/goonstation/mob/clothing/feet.dmi',
	)
	lefthand_file = 'icons/goonstation/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'icons/goonstation/mob/inhands/clothing_righthand.dmi'

/obj/item/clothing/shoes/singery
	name = "yellow performer's boots"
	desc = "These boots were made for dancing."
	icon_state = "ysing"
	put_on_delay = 50

/obj/item/clothing/shoes/singerb
	name = "blue performer's boots"
	desc = "These boots were made for dancing."
	icon_state = "bsing"
	put_on_delay = 50

/obj/item/clothing/shoes/cowboy
	name = "cowboy boots"
	desc = "A pair a' brown boots."
	icon_state = "cowboy_brown"
	item_color = "cowboy_brown"
	pickup_sound = 'sound/items/handling/pickup/boots_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/boots_drop.ogg'

/obj/item/clothing/shoes/cowboy/black
	name = "black cowboy boots"
	desc = "A pair a' black rustlers' boots"
	icon_state = "cowboy_black"
	item_color = "cowboy_black"

/obj/item/clothing/shoes/cowboy/white
	name = "white cowboy boots"
	desc = "For the rancher in us all."
	icon_state = "cowboy_white"
	item_color = "cowboy_white"

/obj/item/clothing/shoes/cowboy/fancy
	name = "bilton wrangler boots"
	desc = "A pair of authentic haute couture boots from Japanifornia. You doubt they have ever been close to cattle."
	icon_state = "cowboy_fancy"
	item_color = "cowboy_fancy"

/obj/item/clothing/shoes/cowboy/pink
	name = "pink cowgirl boots"
	desc = "For a Rustlin' tustlin' cowgirl."
	icon_state = "cowboyboots_pink"
	item_color = "cowboyboots_pink"

/obj/item/clothing/shoes/cowboy/lizard
	name = "lizard skin boots"
	desc = "You can hear a faint hissing from inside the boots; you hope it is just a mournful ghost."
	icon_state = "lizardboots_green"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 40, ACID = 0, ABSORPTION = 5) //lizards like to stay warm

/obj/item/clothing/shoes/cowboy/lizardmasterwork
	name = "Hugs-The-Feet lizard skin boots"
	desc = "A pair of masterfully crafted lizard skin boots. Finally a good application for the station's most bothersome inhabitants."
	icon_state = "lizardboots_blue"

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
	desc = "A roll of treated canvas used for wrapping claws or paws."
	icon_state = "clothwrap"
	item_state = "clothwrap"
	silence_steps = TRUE
	var/paintable = TRUE

/obj/item/clothing/shoes/footwraps/ComponentInitialize()
	if(paintable)
		AddComponent(/datum/component/spraycan_paintable)

/obj/item/clothing/shoes/footwraps/goliath
	name = "goliath hide footwraps"
	desc = "Эти обмотки, изготовленные из шкуры голиафа, подарят вашим ступням ощущение уюта и безопасности, оставаясь при этом дышащими и лёгкими."
	icon_state = "footwraps_goliath"
	item_state = "footwraps_goliath"
	armor = list(MELEE = 10, BULLET = 10, LASER = 15, ENERGY = 5, BOMB = 10, BIO = 0, FIRE = 10, ACID = 0, ABSORPTION = 10)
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
	armor = list(MELEE = 10, BULLET = 10, LASER = 15, ENERGY = 10, BOMB = 0, BIO = 10, FIRE = 15, ACID = 0, ABSORPTION = 5)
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
	desc = "A specialized pair of combat boots with a built-in propulsion system for rapid foward movement."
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

/obj/item/clothing/shoes/bhop/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot == ITEM_SLOT_FEET)
		return TRUE

/obj/item/clothing/shoes/bhop/ui_action_click(mob/user, datum/action/action, leftclick)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/jumper = user
	if(jumper.shoes != src)
		to_chat(user, span_warning("You need to wear [src] to use them!"))
		return
	if(recharging_time > world.time)
		to_chat(user, span_warning("The boot's internal propulsion needs to recharge still!"))
		return
	if(user.throwing)
		to_chat(user, span_warning("You can't jump in the middle of another jump!"))
		return
	if(jumper.no_gravity())
		to_chat(user, span_warning("You can't jump without gravity!"))
		return

	var/atom/target = get_edge_target_turf(user, user.dir) //gets the user's direction

	if(last_jump) //in case we are trying to perfom jumping while first jump was not complete
		last_jump.Invoke()
	ADD_TRAIT(user, TRAIT_MOVE_FLYING, ITEM_JUMP_BOOTS_TRAIT)
	var/after_jump_callback = CALLBACK(src, PROC_REF(after_jump), user)
	if(user.throw_at(target, jumpdistance, jumpspeed, spin = FALSE, diagonals_first = TRUE, callback = after_jump_callback))
		last_jump = after_jump_callback
		playsound(src, 'sound/effects/stealthoff.ogg', 50, TRUE, 1)
		user.visible_message(span_warning("[user] dashes forward into the air!"))
		recharging_time = world.time + recharging_rate
	else
		to_chat(user, span_warning("Something prevents you from dashing forward!"))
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

/obj/item/clothing/shoes/ducky/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/items/squeaktoy.ogg'), 50, falloff_exponent = 20) //die off quick please

/obj/item/clothing/shoes/pathtreads
	name = "pathfinder treads"
	desc = "Massive boots made from chitin, they look hand-crafted."
	icon_state = "pathtreads"
	item_state = "pathtreads"
	body_parts_covered = LEGS|FEET
	resistance_flags = FIRE_PROOF
	heat_protection = LEGS|FEET
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	cold_protection = LEGS|FEET
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT

/obj/item/clothing/shoes/mr_chang_sandals
	name = "Flashy slippers"
	desc = "Made of wood. Used to support world's economics stable."
	icon_state = "mr_chang_sandals"
	item_state = "mr_chang_sandals"

/obj/item/clothing/shoes/combat/commando //basic syndicate combat boots for nuke ops and mob corpses
	name = "Black military boots"
	desc = "A pair of black military boots. They look really well-made. They have a metal sole, as if specially added to crush bones."
	can_cut_open = FALSE
	icon_state = "commandos_boots"
	item_state = "commandos_boots"

/obj/item/clothing/shoes/leather_boots
	name = "high leather boots"
	desc = "Стройные сапоги сделанные из кожи."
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

/obj/item/clothing/shoes/chad
	name = "Chad shoes"
	desc = "Сапоги с сильной аурой."
	icon_state = "chadboots"
	item_state = "chadboots"
	species_restricted = list(SPECIES_HUMAN)

/obj/item/clothing/shoes/chad/get_ru_names()
	return alist(
		NOMINATIVE = "сапоги Гигачада",
		GENITIVE = "сапога Гигачада",
		DATIVE = "сапогу Гигачада",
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

/obj/item/clothing/shoes/chad/get_ru_names()
	return alist(
		NOMINATIVE = "жёлтые кроксы",
		GENITIVE = "жёлтых кроксов",
		DATIVE = "жёлтым кроксам",
		ACCUSATIVE = "жёлтые кроксы",
		INSTRUMENTAL = "жёлтыми кроксами",
		PREPOSITIONAL = "жёлтых кроксах",
	)
