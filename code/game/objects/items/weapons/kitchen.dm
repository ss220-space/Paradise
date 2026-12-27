/* Kitchen tools
 * Contains:
 *		Utensils
 *		Spoons
 *		Forks
 *		Knives
 *		Kitchen knives
 *		Butcher's cleaver
 *		Rolling Pins
 *		Candy Moulds
 *		Sushi Mat
 *		Circular cutter
 */

/obj/item/kitchen
	icon = 'icons/obj/kitchen.dmi'
	origin_tech = "materials=1"
	abstract_type = /obj/item/kitchen

/*
 * Utensils
 */
/obj/item/kitchen/utensil
	force = 5
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3
	throw_range = 5
	flags = CONDUCT
	attack_verb = list("атаковал", "уколол", "ткнул")
	hitsound = 'sound/weapons/bladeslice.ogg'
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 50, ACID = 30)
	var/max_contents = 1

/obj/item/kitchen/utensil/Initialize(mapload)
	. = ..()

	if(prob(60))
		set_base_pixel_y(rand(0, 4))

	create_reagents(5)

/obj/item/kitchen/utensil/update_overlays()
	. = ..()
	var/obj/item/reagent_containers/food/snack = locate() in src
	if(snack)
		var/mutable_appearance/food_olay = mutable_appearance('icons/obj/kitchen.dmi', "loadedfood")
		food_olay.color = snack.filling_color
		food_olay.pixel_w = pixel_w
		food_olay.pixel_z = pixel_y
		. += food_olay

/obj/item/kitchen/utensil/attack(mob/living/carbon/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!iscarbon(target))
		return ..()

	if(user.a_intent != INTENT_HELP)
		if(user.zone_selected == BODY_ZONE_HEAD || user.zone_selected == BODY_ZONE_PRECISE_EYES)
			if(HAS_TRAIT(user, TRAIT_CLUMSY) && prob(50))
				target = user
			return eyestab(target, user)
		return ..()

	. = ATTACK_CHAIN_PROCEED
	if(!length(contents))
		return .

	var/obj/item/reagent_containers/food/snacks/toEat = contents[1]
	if(!istype(toEat))
		return .

	if(!get_location_accessible(target, BODY_ZONE_PRECISE_MOUTH))
		if(target == user)
			balloon_alert(user, "лицо скрыто")
		else
			balloon_alert(user, "мешает скрытое лицо")
		return .

	if(target.eat(toEat, user))
		toEat.On_Consume(target, user)
		update_icon(UPDATE_OVERLAYS)
		return .|ATTACK_CHAIN_SUCCESS

/obj/item/kitchen/utensil/fork
	name = "fork"
	desc = "Это вилка. Довольно-таки острая."
	icon_state = "fork"

/obj/item/kitchen/utensil/fork/get_ru_names()
	 return alist(
		NOMINATIVE = "вилка",
		GENITIVE = "вилки",
		DATIVE = "вилке",
		ACCUSATIVE = "вилку",
		INSTRUMENTAL = "вилкой",
		PREPOSITIONAL = "вилке",
	)

/obj/item/kitchen/utensil/pfork
	name = "plastic fork"
	desc = "Yay, no washing up to do."
	icon_state = "pfork"

/obj/item/kitchen/utensil/spoon
	name = "spoon"
	desc = "Это ложка. Вы можете увидеть в ней своё собственное перевёрнутое лицо"
	icon_state = "spoon"
	attack_verb = list("атаковал", "ткнул")
	tool_behaviour = TOOL_MINING
	toolspeed = 25 // Literally 25 times worse than the base pickaxe

/obj/item/kitchen/utensil/spoon/get_ru_names()
	 return alist(
		NOMINATIVE = "ложка",
		GENITIVE = "ложки",
		DATIVE = "ложке",
		ACCUSATIVE = "ложку",
		INSTRUMENTAL = "ложкой",
		PREPOSITIONAL = "ложке",
	)

/obj/item/kitchen/utensil/pspoon
	name = "plastic spoon"
	desc = "It's a plastic spoon. How dull."
	icon_state = "pspoon"
	attack_verb = list("атаковал", "ткнул")

/obj/item/kitchen/utensil/spork
	name = "spork"
	desc = "Это ложко-вилка. Полюбуйтесь её инновационным дизайном."
	icon_state = "spork"
	attack_verb = list("атаковал", "ткнул")

/obj/item/kitchen/utensil/spork/get_ru_names()
	 return alist(
		NOMINATIVE = "ложка-вилка",
		GENITIVE = "ложки-вилки",
		DATIVE = "ложке-вилке",
		ACCUSATIVE = "ложку-вилку",
		INSTRUMENTAL = "ложкой-вилкой",
		PREPOSITIONAL = "ложке-вилке",
	)

/obj/item/kitchen/utensil/pspork
	name = "plastic spork"
	desc = "It's a plastic spork. It's the fork side of the spoon!"
	icon_state = "pspork"
	attack_verb = list("атаковал", "ткнул")

/*
 * Knives
 */
/obj/item/kitchen/knife
	name = "kitchen knife"
	icon_state = "knife"
	desc = "Универсальный поварской нож от SpaceCook Incorporated. Гарантированно останется острым долгие годы."
	flags = CONDUCT
	force = 10
	w_class = WEIGHT_CLASS_SMALL
	throwforce = 10
	hitsound = 'sound/weapons/bladeslice.ogg'
	pickup_sound = 'sound/items/handling/pickup/knife_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/knife_drop.ogg'
	throw_speed = 3
	throw_range = 6
	materials = list(MAT_METAL=12000)
	attack_verb = list("полоснул", "уколол", "поранил", "порезал")
	sharp = TRUE
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 50, ACID = 50)
	embedded_ignore_throwspeed_threshold = TRUE
	/// Can this item be attached as a bayonet to the gun?
	var/bayonet_suitable = FALSE
	/// Used in combination with throwing martial art, to avoid sharpening checks overhead
	var/default_force
	/// Same as above
	var/default_throwforce

/obj/item/kitchen/knife/get_ru_names()
	 return alist(
		NOMINATIVE = "кухонный нож",
		GENITIVE = "кухонного ножа",
		DATIVE = "кухонному ножу",
		ACCUSATIVE = "кухонный нож",
		INSTRUMENTAL = "кухонным ножом",
		PREPOSITIONAL = "кухонном ноже",
	)

/obj/item/kitchen/knife/Initialize(mapload)
	. = ..()
	default_force = force
	default_throwforce = throwforce
	ADD_TRAIT(src, TRAIT_MELEE_WEAPON, ROUNDSTART_TRAIT)

/obj/item/kitchen/knife/sharpen_act(obj/item/whetstone/whetstone, mob/user)
	. = ..()
	default_force = force
	default_throwforce = throwforce

/obj/item/kitchen/knife/suicide_act(mob/user)
	user.visible_message(
		pick(\
			span_suicide("[user] вскрыва[PLUR_ET_YUT(user)] себе вены на запястьях с помощью [declent_ru(INSTRUMENTAL)]! Похоже, [GEND_HE_SHE(user)] пыта[PLUR_ET_YUT(user)]ся совершить самоубийство."),
			span_suicide("[user] перереза[PLUR_ET_YUT(user)] себе горло с помощью [declent_ru(INSTRUMENTAL)]! Похоже, [GEND_HE_SHE(user)] пыта[PLUR_ET_YUT(user)]ся совершить самоубийство."),
			span_suicide("[user] вспарыва[PLUR_ET_YUT(user)] себе живот с помощью [declent_ru(INSTRUMENTAL)]! Похоже, [GEND_HE_SHE(user)] пыта[PLUR_ET_YUT(user)]ся совершить сэппуку."),
		)
	)
	return BRUTELOSS

/obj/item/kitchen/knife/throw_at(atom/target, range, speed, mob/thrower, spin = TRUE, diagonals_first = FALSE, datum/callback/callback, force = INFINITY, dodgeable = TRUE)
	. = ..()
	playsound(src, 'sound/weapons/knife_holster/knife_throw.ogg', 30, TRUE)

/obj/item/kitchen/knife/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	var/mob/thrower = throwingdatum?.get_thrower()
	var/datum/martial_art/throwing/MA = thrower?.mind?.martial_art
	if(istype(MA) && is_type_in_list(src, MA.knife_types, FALSE))
		embed_chance = MA.knife_embed_chance
		throwforce = default_throwforce + MA.knife_bonus_damage
		shields_penetration = initial(shields_penetration) + MA.shields_penetration_bonus
	return ..()

/obj/item/kitchen/knife/after_throw(datum/callback/callback)
	embed_chance = initial(embed_chance)
	throwforce = default_throwforce
	shields_penetration = initial(shields_penetration)
	return ..()

/obj/item/kitchen/knife/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(user.zone_selected == BODY_ZONE_HEAD && user.a_intent == INTENT_HARM)
		var/datum/martial_art/throwing/martial_art = user?.mind?.martial_art
		if(istype(martial_art) && is_type_in_list(src, martial_art.knife_types, FALSE))
			force = default_force + martial_art.knife_bonus_damage
			if(can_neck_cut(target, user))
				. = ATTACK_CHAIN_BLOCKED_ALL
				neck_cut(target, user, martial_art.neck_cut_delay)
				force = default_force
				return

		else if(can_neck_cut(target, user))
			. = ATTACK_CHAIN_BLOCKED_ALL
			neck_cut(target, user)
			force = default_force
			return

	. = ..()
	force = default_force

/obj/item/kitchen/knife/proc/can_neck_cut(mob/living/carbon/human/defender, mob/living/carbon/human/attacker, silence = TRUE)
	. = TRUE
	if(!attacker.pulling || attacker.pulling != defender || attacker.grab_state < GRAB_NECK || !defender.dna || HAS_TRAIT(defender, TRAIT_NO_BLOOD))
		return FALSE

	var/selected_zone = attacker.zone_selected
	if(selected_zone != BODY_ZONE_HEAD)
		return FALSE

	var/obj/item/organ/external/head = defender.get_organ(selected_zone)
	if(!head)
		if(!silence)
			balloon_alert(attacker, "голова отсутствует!")
		return FALSE

/obj/item/kitchen/knife/proc/neck_cut(mob/living/carbon/human/defender, mob/living/carbon/human/attacker, neck_cut_delay = 5 SECONDS)
	if(!can_neck_cut(defender, attacker, FALSE))
		return FALSE

	defender.balloon_alert_to_viewers("прикладывает нож к горлу!", "вы прикладываете нож к горлу!")
	if(!do_after(attacker, neck_cut_delay, defender, max_interact_count = 1) || attacker.pulling != defender || attacker.grab_state < GRAB_NECK)
		return FALSE

	var/obj/item/organ/external/head = defender.get_organ(attacker.zone_selected)
	if(head && !head.has_arterial_bleeding())
		head.arterial_bleeding()

	if(defender.blood_volume > BLOOD_VOLUME_SURVIVE)
		defender.blood_volume = max(0, defender.blood_volume - 0.25 * (BLOOD_VOLUME_NORMAL - BLOOD_VOLUME_SURVIVE)) //-25% of max blood volume

		for(var/i in 1 to 2)
			var/obj/effect/decal/cleanable/blood/blood_decal = new(defender.loc)
			blood_decal.blood_DNA[defender.dna.unique_enzymes] = defender.dna.blood_type
			step(blood_decal, pick(GLOB.alldirs))

	attacker.stop_pulling()
	var/sound = pick('sound/weapons/knife_holster/throat_slice.ogg', 'sound/weapons/knife_holster/throat_slice2.ogg')
	playsound(defender.loc, sound, 25, TRUE)
	defender.apply_damage(2 * force, def_zone = BODY_ZONE_HEAD, sharp = TRUE, used_weapon = src)
	attacker.balloon_alert_to_viewers("перереза[PLUR_ET_YUT(attacker)] глотку", "горло перерезано!");
	return TRUE

/obj/item/kitchen/knife/attack_obj(obj/object, mob/living/user, params)
	var/datum/martial_art/throwing/MA = user?.mind?.martial_art
	if(istype(MA) && is_type_in_list(src, MA.knife_types, FALSE))
		force = default_force + MA.knife_bonus_damage
	. = ..()
	force = default_force

/obj/item/kitchen/knife/plastic
	name = "plastic knife"
	desc = "The bluntest of blades."
	icon_state = "pknife"
	item_state = "knife"
	sharp = 0
	pickup_sound = 'sound/items/handling/pickup/bone_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/bone_drop.ogg'

/obj/item/kitchen/knife/ritual
	name = "ritual knife"
	desc = "The unearthly energies that once powered this blade are now dormant."
	icon = 'icons/obj/wizard.dmi'
	icon_state = "render"
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/kitchen/knife/butcher
	name = "butcher's cleaver"
	desc = "Огромный мясницкий тесак, предназначенный для измельчения мяса. В том числе и клоунов и их субпродуктов."
	icon_state = "butch"
	force = 15
	throwforce = 8
	attack_verb = list("полоснул", "уколол", "поранил", "порезал")
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/kitchen/knife/butcher/get_ru_names()
	return alist(
		NOMINATIVE = "мясницкий тесак",
		GENITIVE = "мясницкого тесака",
		DATIVE = "мясницкому тесаку",
		ACCUSATIVE = "мясницкий тесак",
		INSTRUMENTAL = "мясницким тесаком",
		PREPOSITIONAL = "мясницком тесаке",
	)

/obj/item/kitchen/knife/butcher/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		afterswing_slowdown = 0.15, \
		no_multi_hit = TRUE, \
		swing_sound = SFX_CHOP_SWING_LIGHT \
	)

/obj/item/kitchen/knife/butcher/meatcleaver
	name = "meat cleaver"
	icon_state = "mcleaver"
	item_state = "mcleaver"
	force = 25
	throwforce = 15

/obj/item/kitchen/knife/butcher/meatcleaver/get_ru_names()
	return alist(
		NOMINATIVE = "тесак для мяса",
		GENITIVE = "тесака для мяса",
		DATIVE = "тесаку для мяса",
		ACCUSATIVE = "тесак для мяса",
		INSTRUMENTAL = "тесаком для мяса",
		PREPOSITIONAL = "тесаке для мяса",
	)

/obj/item/kitchen/knife/butcher/meatcleaver/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		arc_size = 180, \
		afterswing_slowdown = -0.2, \
		slowdown_duration = 2 SECONDS, \
		swing_sound = SFX_CHOP_SWING_LIGHT \
	)

/obj/item/kitchen/knife/combat
	name = "combat knife"
	icon_state = "combatknife"
	item_state = "knife"
	belt_icon = "combat_knife"
	desc = "A military combat utility survival knife."
	force = 20
	throwforce = 20
	origin_tech = "materials=3;combat=4"
	attack_verb = list("полоснул", "уколол", "поранил", "порезал")
	bayonet_suitable = TRUE
	embed_chance = 90

/obj/item/kitchen/knife/combat/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		swing_speed_mod = 1.25, \
		afterswing_slowdown = 0, \
		no_multi_hit = TRUE, \
		swing_sound = SFX_KNIFE_SWING \
	)

/obj/item/kitchen/knife/combat/survival
	name = "survival knife"
	icon_state = "survivalknife"
	belt_icon = "survival_knife"
	desc = "Охотничий нож повышенной прочности."
	force = 15
	throwforce = 15

/obj/item/kitchen/knife/combat/survival/get_ru_names()
	return alist(
		NOMINATIVE = "нож для выживания",
		GENITIVE = "ножа для выживания",
		DATIVE = "ножу для выживания",
		ACCUSATIVE = "нож для выживания",
		INSTRUMENTAL = "ножом для выживания",
		PREPOSITIONAL = "ноже для выживания",
	)

/obj/item/kitchen/knife/combat/throwing
	name = "throwing knife"
	desc = "A well-sharpened black knife. Designed to be thrown. It is made from a single piece of metal. The markings are scratched.\nAn excellent solution for live problems and cake cutting."
	icon_state = "throwingknife"
	item_state = "throwingknife"
	belt_icon = "survival_knife"
	force = 15
	throwforce = 15

/obj/item/kitchen/knife/combat/survival/bone
	name = "bone dagger"
	item_state = "bone_dagger"
	icon_state = "bone_dagger"
	belt_icon = "bone_dagger"
	desc = "Острая кость — минимум для выживания."
	materials = list()
	pickup_sound = 'sound/items/handling/pickup/bone_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/bone_drop.ogg'

/obj/item/kitchen/knife/combat/survival/bone/get_ru_names()
	return alist(
		NOMINATIVE = "костяной кинжал",
		GENITIVE = "костяного кинжала",
		DATIVE = "костяному кинжалу",
		ACCUSATIVE = "костяной кинжал",
		INSTRUMENTAL = "костяным кинжалом",
		PREPOSITIONAL = "костяном кинжале",
	)

/obj/item/kitchen/knife/combat/survival/bone/eel
	name = "eel sharpened tail"
	desc = "Бритвенно-острый хвост донного угля, аккуратно отделённый от основного тела рыбы. Из такого выйдет отличный нож или наконечник для копья."
	icon = 'icons/obj/lavaland/lava_fishing.dmi'
	icon_state = "eel_sharpened_tail"
	lefthand_file = 'icons/mob/inhands/lavaland/fish_items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/lavaland/fish_items_righthand.dmi'
	item_state = "eel_sharpened_tail"

/obj/item/kitchen/knife/combat/survival/bone/eel/get_ru_names()
	return alist(
		NOMINATIVE = "хвост донного угря",
		GENITIVE = "хвоста донного угря",
		DATIVE = "хвосту донного угря",
		ACCUSATIVE = "хвост донного угря",
		INSTRUMENTAL = "хвостом донного угря",
		PREPOSITIONAL = "хвосте донного угря",
	)

/obj/item/kitchen/knife/combat/cyborg
	name = "cyborg knife"
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "knife"
	desc = "A cyborg-mounted plasteel knife. Extremely sharp and durable."
	origin_tech = null

/obj/item/kitchen/knife/combat/cyborg/mecha
	force = 25
	armour_penetration = 20
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	slot_flags = null
	w_class = WEIGHT_CLASS_HUGE
	materials = null

/obj/item/kitchen/knife/carrotshiv
	name = "carrot shiv"
	icon_state = "carrotshiv"
	item_state = "carrotshiv"
	desc = "Unlike other carrots, you should probably keep this far away from your eyes."
	force = 8
	throwforce = 12 //fuck git
	materials = list()
	origin_tech = "biotech=3;combat=2"
	attack_verb = list("порезал", "уколол")
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	pickup_sound = 'sound/items/handling/pickup/bone_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/bone_drop.ogg'

/obj/item/kitchen/knife/glassshiv
	name = "glass shiv"
	icon_state = "glass_shiv"
	item_state = "knife"
	desc = "A glass shard with some cloth wrapped around it"
	force = 7
	throwforce = 8
	materials = list(MAT_GLASS=MINERAL_MATERIAL_AMOUNT)
	attack_verb = list("порезал", "уколол")
	armor = list(MELEE = 100, BULLET = 0, LASER = 0, ENERGY = 100, BOMB = 0, BIO = 0, FIRE = 50, ACID = 100)
	pickup_sound = 'sound/items/handling/pickup/bone_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/bone_drop.ogg'
	var/size

/obj/item/kitchen/knife/glassshiv/Initialize(mapload, obj/item/shard/sh)
	. = ..()
	if(sh)
		size = sh.icon_state
	if(!size)
		size = pick("large", "medium", "small")
	update_icon(UPDATE_ICON_STATE)

/obj/item/kitchen/knife/glassshiv/update_icon_state()
	icon_state = "[size]_[initial(icon_state)]"

/obj/item/kitchen/knife/glassshiv/plasma
	name = "plasma glass shiv"
	desc = "A plasma glass shard with some cloth wrapped around it"
	force = 9
	throwforce = 11
	materials = list(MAT_PLASMA = MINERAL_MATERIAL_AMOUNT * 0.5, MAT_GLASS = MINERAL_MATERIAL_AMOUNT)

/obj/item/kitchen/knife/ghostface_knife
	name = "knife"
	desc = "Очень острый нож. Судя по потёртостям и засохшей крови, он совсем не валялся без дела."
	icon = 'icons/obj/items.dmi'
	righthand_file = 'icons/mob/inhands/melee_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/melee_lefthand.dmi'
	icon_state = "ghostface_knife"
	force = 34
	armour_penetration = 70
	throwforce = 34
	attack_verb = list("полоснул", "уколол", "поранил", "порезал", "рубанул")

/obj/item/kitchen/knife/ghostface_knife/get_ru_names()
	return alist(
		NOMINATIVE = "старый нож",
		GENITIVE = "старого ножа",
		DATIVE = "старому ножу",
		ACCUSATIVE = "старый нож",
		INSTRUMENTAL = "старым ножом",
		PREPOSITIONAL = "старом ноже",
	)

/obj/item/kitchen/knife/ghostface_knife/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.7, _parryable_attack_types = ALL_ATTACK_TYPES, _parry_cooldown = (7 / 3) SECONDS) // 2.3333 seconds of cooldown for 30% uptime

/obj/item/kitchen/knife/ghostface_knife/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		swing_speed_mod = 2, \
		afterswing_slowdown = -0.3, \
		slowdown_duration = 3 SECONDS, \
		swing_sound = SFX_KNIFE_SWING \
	)

/obj/item/kitchen/knife/ghostface_knife/devil
	name = "old knife"
	desc = "Странный нож с, тем не менее, крайне острым лезвием. Судя по характерным потёртостям и засохшей крови, он явно не валялся без дела."
	icon_state = "devil_ghostface_knife"

/obj/item/kitchen/knife/ghostface_knife/devil/get_ru_names()
	return alist(
		NOMINATIVE = "старый ржавый нож",
		GENITIVE = "старого ржавого ножа",
		DATIVE = "старому ржавому ножу",
		ACCUSATIVE = "старый ржавый нож",
		INSTRUMENTAL = "старым ржавым ножом",
		PREPOSITIONAL = "старом ржавом ноже",
	)

/*
 * Rolling Pins
 */

/obj/item/kitchen/rollingpin
	name = "rolling pin"
	desc = "Used to knock out the Bartender."
	icon_state = "rolling_pin"
	force = 8.0
	throwforce = 10.0
	throw_speed = 3
	attack_verb = list("ударил", "огрел")

/* Trays moved to /obj/item/storage/bag */

/*
 * Candy Moulds
 */

/obj/item/kitchen/mould
	name = "generic candy mould"
	desc = "You aren't sure what it's supposed to be."
	icon_state = "mould"
	force = 5
	throwforce = 5
	throw_speed = 3
	throw_range = 3
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("ударил")

/obj/item/kitchen/mould/bear
	name = "bear-shaped candy mould"
	desc = "It has the shape of a small bear imprinted into it."
	icon_state = "mould_bear"

/obj/item/kitchen/mould/worm
	name = "worm-shaped candy mould"
	desc = "It has the shape of a worm imprinted into it."
	icon_state = "mould_worm"

/obj/item/kitchen/mould/bean
	name = "bean-shaped candy mould"
	desc = "It has the shape of a bean imprinted into it."
	icon_state = "mould_bean"

/obj/item/kitchen/mould/ball
	name = "ball-shaped candy mould"
	desc = "It has a small sphere imprinted into it."
	icon_state = "mould_ball"

/obj/item/kitchen/mould/cane
	name = "cane-shaped candy mould"
	desc = "It has the shape of a cane imprinted into it."
	icon_state = "mould_cane"

/obj/item/kitchen/mould/cash
	name = "cash-shaped candy mould"
	desc = "It has the shape and design of fake money imprinted into it."
	icon_state = "mould_cash"

/obj/item/kitchen/mould/coin
	name = "coin-shaped candy mould"
	desc = "It has the shape of a coin imprinted into it."
	icon_state = "mould_coin"

/obj/item/kitchen/mould/loli
	name = "sucker mould"
	desc = "It has the shape of a sucker imprinted into it."
	icon_state = "mould_loli"

/*
 * Sushi Mat
 */
/obj/item/kitchen/sushimat
	name = "Sushi Mat"
	desc = "A wooden mat used for efficient sushi crafting."
	icon_state = "sushi_mat"
	force = 5
	throwforce = 5
	throw_speed = 3
	throw_range = 3
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("закатил", "треснул")

/// circular cutter by Ume

/obj/item/kitchen/cutter
	name = "generic circular cutter"
	desc = "A generic circular cutter for cookies and other things."
	icon_state = "circular_cutter"
	force = 5
	throwforce = 5
	throw_speed = 3
	throw_range = 3
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("ударил", "полоснул", "уколол")
