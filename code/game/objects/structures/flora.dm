/obj/structure/flora
	resistance_flags = FLAMMABLE
	max_integrity = 150

/obj/structure/flora/Initialize(mapload)
	. = ..()
	GLOB.world_flora |= src

/obj/structure/flora/Destroy(force)
	GLOB.world_flora -= src
	. = ..()

// MARK: Trees
/obj/structure/flora/tree
	name = "tree"
	desc = "A large tree."
	anchored = TRUE
	density = TRUE
	pixel_x = -16
	layer = FLY_LAYER
	plane = ABOVE_GAME_PLANE

/obj/structure/flora/tree/Initialize(mapload)
	. = ..()
	if(get_seethrough_map())
		AddComponent(/datum/component/seethrough, get_seethrough_map())

/// Return a see_through_map, examples in seethrough.dm
/obj/structure/flora/tree/proc/get_seethrough_map()
	return SEE_THROUGH_MAP_DEFAULT

/obj/structure/flora/tree/add_debris_element()
	generate_debris_handler(DEBRIS_WOOD, -40, 5)

// MARK: New Year Trees
/obj/structure/flora/tree/new_year
	name = "new year tree"
	desc = "Чудесно украшенная новогодняя ёлка."
	icon = 'icons/obj/flora/new_year/new_year_tree.dmi'
	icon_state = "new_year_tree"

/obj/structure/flora/tree/new_year/get_ru_names()
	return alist(
		NOMINATIVE = "новогодняя ёлка",
		GENITIVE = "новогодней ёлки",
		DATIVE = "новогодней ёлке",
		ACCUSATIVE = "новогоднюю ёлку",
		INSTRUMENTAL = "новогодней ёлкой",
		PREPOSITIONAL = "новогодней ёлке"
	)

/obj/structure/flora/tree/new_year/presents
	desc = "Чудесно украшенная новогодняя ёлка. А под ней подарки!"
	icon_state = "new_year_tree_presents"
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF // protected by the christmas spirit
	/// The type of gift created during interaction
	var/gift_type = /obj/item/gift
	/// If TRUE, players can take unlimited gifts.
	var/unlimited = FALSE
	/// Static list of keys of players who have already taken gifts (if unlimited = FALSE)
	var/static/list/took_presents

/obj/structure/flora/tree/new_year/presents/Initialize(mapload)
	. = ..()
	if(!took_presents)
		took_presents = list()

/obj/structure/flora/tree/new_year/presents/attack_hand(mob/living/user, list/modifiers)
	. = ..()
	if(.)
		return

	if(!user.ckey)
		return

	if(took_presents[user.ckey] && !unlimited)
		to_chat(user, span_warning("Здесь нет подарков с твоим именем..."))
		return

	to_chat(user, span_warning("Немного покопавшись, вы находите подарок с вашим именем на обёртке!"))

	if(!unlimited)
		took_presents[user.ckey] = TRUE

	var/obj/item/present = new gift_type(src)
	user.put_in_hands(present)

/obj/structure/flora/tree/new_year/presents/unlimited
	desc = "Чудесно украшенная новогодняя ёлка. У неё, казалось бы, бесконечный запас подарков!"
	unlimited = TRUE

// MARK: Pine Trees
/obj/structure/flora/tree/pine
	name = "pine tree"
	desc = "A coniferous pine tree."
	icon = 'icons/obj/flora/pinetrees.dmi'
	icon_state = "pine_1"
	var/randomize_tree = TRUE

/obj/structure/flora/tree/pine/Initialize(mapload)
	. = ..()
	if(randomize_tree)
		icon_state = "pine_[rand(1, 3)]"

/obj/structure/flora/tree/pine/xmas
	name = "xmas tree"
	icon_state = "pine_c"
	randomize_tree = FALSE
	/// Number of gifts this tree can spawn when spawn_gifts() is called
	var/gifts_count = 20
	/// List of valid turfs adjacent to the tree where gifts can be spawned
	var/list/possible_turfs

/obj/structure/flora/tree/pine/xmas/Initialize(mapload)
	. = ..()
	recalculate_spawns()

/obj/structure/flora/tree/pine/xmas/proc/recalculate_spawns()
	if(!isturf(loc))
		return

	LAZYCLEARLIST(possible_turfs)

	var/list/new_possible_gifts = RANGE_TURFS(1, loc) - loc

	for(var/turf/turf in new_possible_gifts)
		if(turf.density || is_space_or_openspace(turf))
			continue

		LAZYADD(possible_turfs, turf)

/obj/structure/flora/tree/pine/xmas/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	recalculate_spawns()

/obj/structure/flora/tree/pine/xmas/proc/spawn_gifts()
	if(!length(possible_turfs))
		return

	for(var/i in 1 to gifts_count)
		new /obj/effect/spawner/lootdrop/evil_santa_gift/xmas_tree(pick(possible_turfs))

/obj/structure/flora/tree/dead
	icon = 'icons/obj/flora/deadtrees.dmi'
	icon_state = "tree_1"

/obj/structure/flora/tree/dead/Initialize(mapload)
	. = ..()
	icon_state = "tree_[rand(1, 6)]"

/obj/structure/flora/tree/palm
	icon = 'icons/misc/beach2.dmi'
	icon_state = "palm1"

/obj/structure/flora/tree/palm/Initialize(mapload)
	. = ..()
	icon_state = pick("palm1","palm2")
	pixel_x = 0

/obj/structure/flora/tree/jungle
	icon_state = "tree"
	desc = "It's seriously hampering your view of the jungle."
	icon = 'icons/obj/flora/jungletrees.dmi'
	pixel_x = -48
	pixel_y = -20

/obj/structure/flora/tree/jungle/get_seethrough_map()
	return SEE_THROUGH_MAP_DEFAULT_TWO_TALL

/obj/structure/flora/tree/jungle/Initialize(mapload)
	icon_state = "[icon_state][rand(1, 6)]"
	. = ..()

/obj/structure/flora/tree/jungle/small
	pixel_y = 0
	pixel_x = -32
	icon = 'icons/obj/flora/jungletreesmall.dmi'

/obj/structure/flora/tree/jungle/small/get_seethrough_map()
	return SEE_THROUGH_MAP_DEFAULT

//grass
/obj/structure/flora/grass
	name = "grass"
	icon = 'icons/obj/flora/snowflora.dmi'
	anchored = TRUE
	max_integrity = 15

/obj/structure/flora/grass/brown
	icon_state = "snowgrass1bb"

/obj/structure/flora/grass/brown/Initialize(mapload)
	. = ..()
	icon_state = "snowgrass[rand(1, 3)]bb"

/obj/structure/flora/grass/green
	icon_state = "snowgrass1gb"

/obj/structure/flora/grass/green/Initialize(mapload)
	. = ..()
	icon_state = "snowgrass[rand(1, 3)]gb"

/obj/structure/flora/grass/both
	icon_state = "snowgrassall1"

/obj/structure/flora/grass/both/Initialize(mapload)
	. = ..()
	icon_state = "snowgrassall[rand(1, 3)]"

//bushes
/obj/structure/flora/bush
	name = "bush"
	icon = 'icons/obj/flora/snowflora.dmi'
	icon_state = "snowbush1"
	anchored = TRUE
	max_integrity = 15

/obj/structure/flora/bush/Initialize(mapload)
	. = ..()
	icon_state = "snowbush[rand(1, 6)]"

//newbushes

/obj/structure/flora/ausbushes
	name = "bush"
	icon = 'icons/obj/flora/ausflora.dmi'
	icon_state = "firstbush_1"
	anchored = TRUE
	max_integrity = 15

/obj/structure/flora/ausbushes/Initialize(mapload)
	. = ..()
	icon_state = "firstbush_[rand(1, 4)]"

/obj/structure/flora/ausbushes/reedbush
	icon_state = "reedbush_1"

/obj/structure/flora/ausbushes/reedbush/Initialize(mapload)
	. = ..()
	icon_state = "reedbush_[rand(1, 4)]"

/obj/structure/flora/ausbushes/leafybush
	icon_state = "leafybush_1"

/obj/structure/flora/ausbushes/leafybush/Initialize(mapload)
	. = ..()
	icon_state = "leafybush_[rand(1, 3)]"

/obj/structure/flora/ausbushes/palebush
	icon_state = "palebush_1"

/obj/structure/flora/ausbushes/palebush/Initialize(mapload)
	. = ..()
	icon_state = "palebush_[rand(1, 4)]"

/obj/structure/flora/ausbushes/stalkybush
	icon_state = "stalkybush_1"

/obj/structure/flora/ausbushes/stalkybush/Initialize(mapload)
	. = ..()
	icon_state = "stalkybush_[rand(1, 3)]"

/obj/structure/flora/ausbushes/grassybush
	icon_state = "grassybush_1"

/obj/structure/flora/ausbushes/grassybush/Initialize(mapload)
	. = ..()
	icon_state = "grassybush_[rand(1, 4)]"

/obj/structure/flora/ausbushes/fernybush
	icon_state = "fernybush_1"

/obj/structure/flora/ausbushes/fernybush/Initialize(mapload)
	. = ..()
	icon_state = "fernybush_[rand(1, 3)]"

/obj/structure/flora/ausbushes/sunnybush
	icon_state = "sunnybush_1"

/obj/structure/flora/ausbushes/sunnybush/Initialize(mapload)
	. = ..()
	icon_state = "sunnybush_[rand(1, 3)]"

/obj/structure/flora/ausbushes/genericbush
	icon_state = "genericbush_1"

/obj/structure/flora/ausbushes/genericbush/Initialize(mapload)
	. = ..()
	icon_state = "genericbush_[rand(1, 4)]"

/obj/structure/flora/ausbushes/pointybush
	icon_state = "pointybush_1"

/obj/structure/flora/ausbushes/pointybush/Initialize(mapload)
	. = ..()
	icon_state = "pointybush_[rand(1, 4)]"

/obj/structure/flora/ausbushes/lavendergrass
	icon_state = "lavendergrass_1"

/obj/structure/flora/ausbushes/lavendergrass/Initialize(mapload)
	. = ..()
	icon_state = "lavendergrass_[rand(1, 4)]"

/obj/structure/flora/ausbushes/ywflowers
	icon_state = "ywflowers_1"

/obj/structure/flora/ausbushes/ywflowers/Initialize(mapload)
	. = ..()
	icon_state = "ywflowers_[rand(1, 3)]"

/obj/structure/flora/ausbushes/brflowers
	icon_state = "brflowers_1"

/obj/structure/flora/ausbushes/brflowers/Initialize(mapload)
	. = ..()
	icon_state = "brflowers_[rand(1, 3)]"

/obj/structure/flora/ausbushes/ppflowers
	icon_state = "ppflowers_1"

/obj/structure/flora/ausbushes/ppflowers/Initialize(mapload)
	. = ..()
	icon_state = "ppflowers_[rand(1, 4)]"

/obj/structure/flora/ausbushes/sparsegrass
	icon_state = "sparsegrass_1"

/obj/structure/flora/ausbushes/sparsegrass/Initialize(mapload)
	. = ..()
	icon_state = "sparsegrass_[rand(1, 3)]"

/obj/structure/flora/ausbushes/fullgrass
	icon_state = "fullgrass_1"

/obj/structure/flora/ausbushes/fullgrass/Initialize(mapload)
	. = ..()
	icon_state = "fullgrass_[rand(1, 3)]"

/obj/item/twohanded/required/kirbyplants
	name = "potted plant"
	desc = "Декоративное растение в горшке."
	icon = 'icons/obj/flora/plants.dmi'
	icon_state = "plant-1"
	item_flags = NO_PIXEL_RANDOM_DROP
	layer = ABOVE_MOB_LAYER
	force = 10
	force_wielded = 10
	throwforce = 13
	throw_range = 4
	/// Amount of SSobj ticks (Roughly 2 seconds) that a extinguished plant has been lit up
	var/light_process = 0
	/// Light range plant will get on init
	var/l_range_init
	/// Light power plant will get on init
	var/l_power_init
	light_on = FALSE
	light_system = OVERLAY_LIGHT

/obj/item/twohanded/required/kirbyplants/get_ru_names()
	return alist(
		NOMINATIVE = "растение в горшке",
		GENITIVE = "растения в горшке",
		DATIVE = "растению в горшке",
		ACCUSATIVE = "растение в горшке",
		INSTRUMENTAL = "растением в горшке",
		PREPOSITIONAL = "растении в горшке",
	)

/obj/item/twohanded/required/kirbyplants/Initialize(mapload)
	. = ..()
	if(prob(1))
		icon_state = "plant-36"
		return
	var/num = rand(1,35)
	icon_state = "plant-[num]"
	if(num == 9)
		l_range_init = 2
		l_power_init = 0.6
		set_light_range_power_color(l_range_init, l_power_init, LIGHT_COLOR_CYAN)
		set_light_on(TRUE)
	else if(num == 20)
		l_range_init = 2
		l_power_init = 0.6
		set_light_range_power_color(l_range_init, l_power_init, LIGHT_COLOR_BRIGHT_YELLOW)
		set_light_on(TRUE)

/obj/item/twohanded/required/kirbyplants/Destroy()
	if(datum_flags & DF_ISPROCESSING)
		STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/twohanded/required/kirbyplants/extinguish_light(force = FALSE)
	if(light_on)
		set_light_on(FALSE)
		name = "dimmed [name]"
		set_ru_names_suffix(" (погасло)")
		desc = "Растение окутывает тень. Может, свет её разгонит?"
		START_PROCESSING(SSobj, src)

/obj/item/twohanded/required/kirbyplants/process()
	var/turf/source_turf = get_turf(src)
	if(source_turf.get_lumcount() > 0.2)
		light_process++
		if(light_process > 3)
			reset_light()
		return
	light_process = 0

/obj/item/twohanded/required/kirbyplants/proc/reset_light()
	light_process = 0
	set_light_on(TRUE)
	name = initial(name)
	ru_names = null
	desc = initial(desc)
	STOP_PROCESSING(SSobj, src)

/obj/item/twohanded/required/kirbyplants/equipped(mob/living/user)
	. = ..()
	if(!wielded)
		return
	var/image/I = image(icon = 'icons/obj/flora/plants.dmi' , icon_state = src.icon_state, loc = user)
	I.override = 1
	add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/everyone, "sneaking_mission", I)

/obj/item/twohanded/required/kirbyplants/dropped(mob/living/user, slot, silent = FALSE)
	. = ..()
	user.remove_alt_appearance("sneaking_mission")

/obj/item/twohanded/required/kirbyplants/dead
	name = "RD's potted plant"
	desc = "Ботаники подарили это растение научному руководителю при переводе. На бирке написано: \"Вы уж возвращайтесь, слышите?\"\nНа вид растение нездорово..."
	icon_state = "plant-dead"

/obj/item/twohanded/required/kirbyplants/dead/get_ru_names()
	return alist(
		NOMINATIVE = "растение научного руководителя в горшке",
		GENITIVE = "растения научного руководителя в горшке",
		DATIVE = "растению научного руководителя в горшке",
		ACCUSATIVE = "растение научного руководителя в горшке",
		INSTRUMENTAL = "растением научного руководителя в горшке",
		PREPOSITIONAL = "растении научного руководителя в горшке",
	)

//a rock is flora according to where the icon file is
//and now these defines
/obj/structure/flora/rock
	name = "rock"
	desc = "a rock"
	icon_state = "rock1"
	icon = 'icons/obj/flora/rocks.dmi'
	resistance_flags = FIRE_PROOF
	anchored = TRUE

/obj/structure/flora/rock/Initialize(mapload)
	. = ..()
	icon_state = "rock[rand(1,5)]"

/obj/structure/flora/rock/pile
	name = "rocks"
	desc = "some rocks"
	icon_state = "rockpile1"

/obj/structure/flora/rock/pile/Initialize(mapload)
	. = ..()
	icon_state = "rockpile[rand(1,5)]"

/obj/structure/flora/rock/icy
	name = "icy rock"
	color = "#cce9eb"

/obj/structure/flora/rock/pile/icy
	name = "icy rocks"
	color = "#cce9eb"

/obj/structure/flora/rock/lava1
	icon_state = "lavarocks1"

/obj/structure/flora/rock/lava2
	icon_state = "lavarocks2"

/obj/structure/flora/rock/lava3
	icon_state = "lavarocks2"

/obj/structure/flora/rock/basalt1
	icon_state = "basalt1"

/obj/structure/flora/rock/basalt2
	icon_state = "basalt2"

/obj/structure/flora/rock/basalt3
	icon_state = "basalt3"

/obj/structure/flora/rock/basalt4
	icon_state = "basalt4"

/////
/obj/structure/flora/corn_stalk
	name = "corn stalk"
	icon = 'icons/obj/flora/plants.dmi'
	icon_state = "cornstalk1"
	layer = 5

/obj/structure/flora/corn_stalk/alt_1
	icon_state = "cornstalk2"

/obj/structure/flora/corn_stalk/alt_2
	icon_state = "cornstalk3"

/obj/structure/flora/straw_bail
	name = "straw bail"
	icon = 'icons/obj/flora/plants.dmi'
	icon_state = "strawbail1"
	density = TRUE
	var/elevation = 16

/obj/structure/flora/straw_bail/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/climbable)
	AddElement(/datum/element/elevation, pixel_shift = elevation)

/obj/structure/flora/straw_bail/alt_1
	icon_state = "strawbail2"
	elevation = 26

/obj/structure/flora/straw_bail/alt_2
	icon_state = "strawbail3"
	elevation = 22

/obj/structure/bush
	name = "foliage"
	desc = "Pretty thick scrub, it'll take something sharp and a lot of determination to clear away."
	icon = 'icons/obj/flora/plants.dmi'
	icon_state = "bush1"
	density = TRUE
	anchored = TRUE
	layer = ABOVE_OBJ_LAYER
	var/indestructible = FALSE
	var/stump = 0

/obj/structure/bush/Initialize(mapload)
	. = ..()
	if(prob(20))
		set_opacity(TRUE)

/obj/structure/bush/update_icon_state()
	icon_state = stump ? "stump[stump]" : initial(icon_state)

/obj/structure/bush/update_name(updates = ALL)
	. = ..()
	name = stump ? "cleared foliage" : initial(name)

/obj/structure/bush/update_desc(updates = ALL)
	. = ..()
	desc = stump ? "There used to be dense undergrowth here." : initial(desc)

/obj/structure/bush/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/hatchet))	//hatchets can clear away undergrowth
		add_fingerprint(user)
		if(indestructible)
			//this bush marks the edge of the map, you can't destroy it
			to_chat(user, span_warning("You flail away at the undergrowth, but it's too thick here."))
			return ATTACK_CHAIN_BLOCKED_ALL
		if(stump)
			to_chat(user, span_warning("All the foliage has been already cleared."))
			return ATTACK_CHAIN_PROCEED
		I.play_tool_sound(src)
		user.visible_message(
			span_danger("[user] starts clearing away [src]."),
			span_warning("You start clearing away [src]."),
		)
		if(!do_after(user, rand(3 SECONDS, 5 SECONDS) * I.toolspeed, src, category = DA_CAT_TOOL) || stump)
			return ATTACK_CHAIN_PROCEED
		to_chat(user,span_notice("You clear away [src]."))
		var/obj/item/stack/sheet/wood/wood = new(loc, rand(3, 15))
		transfer_fingerprints_to(wood)
		wood.add_fingerprint(user)
		if(prob(50))
			qdel(src)
			return ATTACK_CHAIN_BLOCKED_ALL
		stump = rand(1, 2)
		set_density(FALSE)
		set_opacity(FALSE)
		update_appearance(UPDATE_ICON_STATE|UPDATE_NAME|UPDATE_DESC)
		set_base_pixel_x(rand(-6, 6))
		set_base_pixel_y(rand(-6, 6))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

// MARK: Jungle grass
/obj/structure/flora/grass/jungle
	name = "jungle grass"
	desc = "Thick alien flora."
	icon = 'icons/obj/flora/jungleflora.dmi'
	icon_state = "grass1"
	base_icon_state = "grass"
	/// Controls how many variants of the sprite exists
	var/variations = 10

/obj/structure/flora/grass/jungle/Initialize(mapload)
	icon_state = "[base_icon_state][rand(1, variations)]"
	. = ..()

// MARK: Jungle rocks
/obj/structure/flora/rock/jungle
	icon_state = "rock"
	desc = "A pile of rocks."
	icon = 'icons/obj/flora/jungleflora.dmi'

/obj/structure/flora/rock/jungle/Initialize(mapload)
	. = ..()
	icon_state = "[initial(icon_state)][rand(1,5)]"

// MARK: Jungle bushes
/obj/structure/flora/junglebush
	name = "bush"
	desc = "A wild plant that is found in jungles."
	icon = 'icons/obj/flora/jungleflora.dmi'
	icon_state = "bush1"
	base_icon_state = "bush"
	anchored = TRUE
	/// Controls how many variants of the sprite exists
	var/variations = 9

/obj/structure/flora/junglebush/Initialize(mapload)
	icon_state = "[base_icon_state][rand(1, variations)]"
	. = ..()

/obj/structure/flora/junglebush/large
	icon = 'icons/obj/flora/largejungleflora.dmi'
	pixel_x = -16
	pixel_y = -12
	layer = ABOVE_ALL_MOB_LAYER
	variations = 3

/obj/structure/flora/rock/pile/largejungle
	icon_state = "rocks1"
	base_icon_state = "rocks"
	icon = 'icons/obj/flora/largejungleflora.dmi'
	pixel_x = -16
	pixel_y = -16

/obj/structure/flora/rock/pile/largejungle/Initialize(mapload)
	. = ..()
	icon_state = "[initial(base_icon_state)][rand(1,3)]"

//hellflora from shiptest
/obj/structure/flora/firebush
	name = "flaming bush"
	desc = "A bush being consumed by flames. Maybe it'll rise from its ashes like a phoenix?"
	icon = 'icons/obj/flora/hellflora.dmi'
	icon_state = "hell_bush"
	light_color = "#e08300"
	light_power = 2
	light_range = 3
	resistance_flags = LAVA_PROOF

/obj/structure/flora/ausbushes/fullgrass/hell
	name = "thick hellish grass"
	desc = "A thick patch of grass tinted red."
	icon = 'icons/obj/flora/hellflora.dmi'
	light_range = 2
	light_power = 3
	resistance_flags = LAVA_PROOF
	gender = PLURAL

/obj/structure/flora/ausbushes/fullgrass/hell/Initialize(mapload)
	. = ..()
	icon_state = "fullgrass_[rand(1, 3)]"
	light_color = pick("#e87800", "#780606")

/obj/structure/flora/ausbushes/sparsegrass/hell
	name = "sparse hellish grass"
	desc = "A sparse patch of grass tinted red."
	icon = 'icons/obj/flora/hellflora.dmi'
	light_range = 2
	light_power = 3
	resistance_flags = LAVA_PROOF
	gender = PLURAL

/obj/structure/flora/ausbushes/sparsegrass/hell/Initialize(mapload)
	. = ..()
	icon_state = "sparsegrass_[rand(1, 3)]"
	light_color = pick("#e87800", "#780606")

/obj/structure/flora/ausbushes/grassybush/hell
	name = "crimson bush"
	desc = "A crimson bush, native to lava planets."
	icon = 'icons/obj/flora/hellflora.dmi'
	light_color = "#c70404"
	light_range = 2
	light_power = 3
	resistance_flags = LAVA_PROOF

/obj/structure/flora/ausbushes/hell
	name = "smouldering bush"
	desc = "Some kind of orange plant that appears to be slowly burning."
	icon = 'icons/obj/flora/hellflora.dmi'
	light_range = 2
	resistance_flags = LAVA_PROOF

/obj/structure/flora/ausbushes/hell/Initialize(mapload)
	. = ..()
	if(icon_state == "firstbush_1")
		icon_state = "firstbush_[rand(1, 4)]"
	light_color = pick("#e87800", "#780606")

/obj/structure/flora/ausbushes/fernybush/hell
	name = "hellish fern"
	desc = "Some kind of orange fern."
	icon = 'icons/obj/flora/hellflora.dmi'
	light_range = 2
	resistance_flags = LAVA_PROOF

/obj/structure/flora/ausbushes/fernybush/hell/Initialize(mapload)
	. = ..()
	icon_state = "fernybush_[rand(1, 3)]"
	light_color = pick("#e87800", "#780606")

/obj/structure/flora/ausbushes/genericbush/hell
	name = "hellish bush"
	desc = "A small crimson bush."
	icon = 'icons/obj/flora/hellflora.dmi'
	light_range = 2
	light_power = 2
	resistance_flags = LAVA_PROOF

/obj/structure/flora/ausbushes/genericbush/hell/Initialize(mapload)
	. = ..()
	icon_state = "genericbush_[rand(1, 4)]"
	light_color = pick("#e87800", "#780606")

/obj/structure/flora/ausbushes/ywflowers/hell
	name = "lavablossom"
	desc = "Some red and orange flowers. They appear to be faintly glowing."
	icon = 'icons/obj/flora/hellflora.dmi'
	light_color = "#aba507"
	light_power = 3
	light_range = 2
	resistance_flags = LAVA_PROOF
	gender = PLURAL

/obj/structure/festivus
	name = "festivus pole"
	desc = "На прошлогодних \"Испытаниях Силы\" директор исследований умудрился забросить этот неподвижный стержень, пролетавший мимо, прямиком в цветочный горшок."
	icon = 'icons/obj/flora/pinetrees.dmi'
	icon_state = "festivus_pole"

/obj/structure/festivus/get_ru_names()
	return alist(
		NOMINATIVE = "горшок силы",
		GENITIVE = "горшка силы",
		DATIVE = "горшка силы",
		ACCUSATIVE = "горшок силы",
		INSTRUMENTAL = "горшком силы",
		PREPOSITIONAL = "горшке силы",
	)

/obj/structure/festivus/anchored
	name = "suplexed rod"
	desc = "Настоящий подвиг силы, почти не уступающий прошлогоднему."
	icon_state = "anchored_rod"
	anchored = TRUE

/obj/structure/festivus/anchored/get_ru_names()
	return alist(
		NOMINATIVE = "остановленный стержень",
		GENITIVE = "остановленного стерженя",
		DATIVE = "остановленному стерженю",
		ACCUSATIVE = "остановленный стержень",
		INSTRUMENTAL = "остановленным стерженем",
		PREPOSITIONAL = "остановленном стержене",
	)

// Planetoid
/obj/structure/flora/jungle
	name = "jungle foliage"
	icon = 'icons/turf/ground_map.dmi'
	anchored = TRUE
	var/indestructible = FALSE

/obj/structure/flora/jungle/proceed_attack_results(obj/item/item, mob/user, list/modifiers)
	. = ATTACK_CHAIN_PROCEED_SUCCESS
	playsound(src.loc, 'sound/effects/vegetation_hit.ogg', 25, TRUE)
	if(indestructible || !item.sharp)
		return .
	var/damage = rand(10, 15)
	if(istype(item, /obj/item/kitchen/knife/combat) || istype(item, /obj/item/hatchet))
		damage = rand(20, 25)
	take_damage(damage, item.damtype, MELEE, FALSE, get_dir(user, src), item.armour_penetration)
	if(QDELETED(src))
		return ATTACK_CHAIN_BLOCKED_ALL
	return .

/obj/structure/flora/jungle/shrub
	desc = "Заросли довольно густые; чтобы их расчистить, понадобятся острый инструмент и немалая решимость."
	icon_state = "grass4"
	layer = ABOVE_MOB_LAYER

/obj/structure/flora/jungle/shrub/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	playsound(src.loc, SFX_VEGETATION_WALK, 25, TRUE)
	if(isliving(mover))
		var/mob/living/living_mover = mover
		living_mover.Slowed(1 SECONDS)

/obj/structure/flora/jungle/plantbot1
	name = "strange tree"
	desc = "Какое-то причудливое инопланетное дерево. Из него сочится болезненно-желтый сок."
	icon_state = "plantbot1"

/obj/structure/flora/jungle/cart_wreck
	name = "old janicart"
	desc = "Похоже, чистить он уже особо не будет."
	icon_state = "cart_wreck"
	density = TRUE

/obj/structure/flora/jungle/alienplant1
	name = "strange tree"
	desc = "Какое-то причудливое инопланетное дерево. Из него сочится болезненно-желтый сок."
	icon_state = "alienplant1"
	light_range = 2

/obj/structure/flora/jungle/planttop1
	name = "strange tree"
	desc = "Какое-то причудливое инопланетное дерево. Из него сочится болезненно-желтый сок."
	icon_state = "planttop1"

/obj/structure/flora/jungle/thickbush
	name = "dense vegetation"
	desc = "Заросли довольно густые; чтобы их расчистить, понадобятся острый инструмент и немалая решимость."
	icon = 'icons/obj/flora/jungleplants.dmi'
	icon_state = "bush_1"

/obj/structure/flora/jungle/thickbush/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(isliving(mover))
		var/mob/living/living_mover = mover
		living_mover.Slowed(1 SECONDS)
	playsound(loc, SFX_VEGETATION_WALK, 25, TRUE)

