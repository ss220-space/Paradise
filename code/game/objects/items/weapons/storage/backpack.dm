
/*
 * Backpack
 */

/obj/item/storage/backpack
	name = "backpack"
	gender = MALE
	desc = "Рюкзак для переноски вещей за спиной."
	icon_state = "backpack"
	item_state = "backpack"
	lefthand_file = 'icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/clothing_righthand.dmi'
	slot_flags = ITEM_SLOT_BACK
	max_w_class = WEIGHT_CLASS_NORMAL
	max_combined_w_class = 21
	storage_slots = 21
	max_integrity = 300
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/back.dmi',
		SPECIES_VOX_ARMALIS = 'icons/mob/clothing/species/armalis/back.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/back.dmi',
	) //For Armalis anything but this and the nitrogen tank will use the default backpack icon.
	equip_sound = 'sound/items/handling/equip/backpack_equip.ogg'
	pickup_sound = 'sound/items/handling/pickup/backpack_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/backpack_drop.ogg'
	dynamic_storage_size = TRUE

/obj/item/storage/backpack/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак",
		GENITIVE = "рюкзака",
		DATIVE = "рюкзаку",
		ACCUSATIVE = "рюкзак",
		INSTRUMENTAL = "рюкзаком",
		PREPOSITIONAL = "рюкзаке",
	)

/obj/item/storage/backpack/ComponentInitialize()
	. = ..()
	if(dynamic_storage_size)
		AddComponent(/datum/component/differentiate_storage_size, storage_with_item_size)

/obj/item/storage/backpack/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(!ATTACK_CHAIN_CANCEL_CHECK(.))
		playsound(loc, SFX_RUSTLE, 50, TRUE, -5)

/obj/item/storage/backpack/examine(mob/user)
	var/space_used = 0
	. = ..()
	if(in_range(user, src))
		for(var/obj/item/I in contents)
			space_used += I.w_class
		if(!space_used)
			. += span_boldnotice("Пусто.")
		else if(space_used <= max_combined_w_class*0.6)
			. += span_boldnotice("Место начинает заканчиваться.")
		else if(space_used <= max_combined_w_class*0.8)
			. += span_boldnotice("Близится к заполнению.")
		else if(space_used < max_combined_w_class)
			. += span_boldnotice("Почти заполнено.")
		else
			. += span_boldnotice("Заполнено.")

/*
 * Backpack Types
 */

/obj/item/storage/backpack/holding
	name = "Bag of Holding"
	desc = "Технологичный рюкзак, в сравнении с обычными, вмещает чрезмерно большое количество предметов благодаря подпространственной компрессии. Этикетка предупреждает \"Не совмещать с технологиями телепортации\"."
	origin_tech = "bluespace=5;materials=4;engineering=4;plasmatech=5"
	icon_state = "holdingpack"
	item_state = "holdingpack"
	max_w_class = WEIGHT_CLASS_HUGE
	max_combined_w_class = 35
	resistance_flags = FIRE_PROOF
	item_flags = NO_MAT_REDEMPTION
	cant_hold = list(/obj/item/storage/backpack/holding)
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 60, ACID = 50)

/obj/item/storage/backpack/holding/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс рюкзак",
		GENITIVE = "блюспейс рюкзака",
		DATIVE = "блюспейс рюкзаку",
		ACCUSATIVE = "блюспейс рюкзак",
		INSTRUMENTAL = "блюспейс рюкзаком",
		PREPOSITIONAL = "блюспейс рюкзаке",
	)

/obj/item/storage/backpack/holding/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/storage/backpack/holding))
		return ..()

	. = ATTACK_CHAIN_BLOCKED_ALL
	add_fingerprint(user)
	var/response = tgui_alert(user, "Это создаст сингулярность, которая уничтожит вас и большую часть станции. Вы уверены?", "НЕИЗБЕЖНАЯ СМЕРТЬ!", list("Нет", "Да"))
	if(response != "Да")
		return .

	user.visible_message(
		span_warning("[user] grins as [user.p_they()] begin[user.p_s()] to put a Bag of Holding into a Bag of Holding!"),
		span_warning("You begin to put the Bag of Holding into the Bag of Holding!"),
	)
	var/list/play_records = params2list(user.client.prefs.exp)
	var/livingtime = text2num(play_records[EXP_TYPE_LIVING])
	if(!user.mind.special_role && !check_rights(R_ADMIN, FALSE, user) && livingtime < 9000)
		user.visible_message(
			span_notice("After careful consideration, [user] has decided that putting a Bag of Holding inside another Bag of Holding would not yield the ideal outcome."),
			span_notice("You come to the realization that this might not be the greatest idea."),
		)
		message_admins("[ADMIN_LOOKUPFLW(user)] tried to create a singularity with bag of holding (feature disabled for non-special roles)")
		add_game_logs("tried to create a singularity with bag of holding (feature disabled for non-special roles)", user)
		return .

	if(!do_after(user, 3 SECONDS, src))
		user.visible_message(
			span_notice("After careful consideration, [user] has decided that putting a Bag of Holding inside another Bag of Holding would not yield the ideal outcome."),
			span_notice("You come to the realization that this might not be the greatest idea."),
		)
		return .

	investigate_log("has become a singularity. Caused by [key_name_log(user)]", INVESTIGATE_ENGINE)
	user.visible_message(
		span_warning("[user] erupts in evil laughter as [user.p_they()] put[user.p_s()] the Bag of Holding into another Bag of Holding!"),
		span_warning("You can't help but laugh wildly as you put the Bag of Holding into another Bag of Holding, complete darkness surrounding you."),
		span_italics("You hear the sound of scientific evil brewing!"),
	)
	qdel(I)
	var/obj/reality_tear/tear = new(get_turf(user))
	tear.start_disaster()
	message_admins("[ADMIN_FULLMONTY(user)] created singularity using two bag of holding at [ADMIN_COORDJMP(tear)]!")
	add_game_logs("created singularity using two bag of holding!", user)
	qdel(src)

/obj/item/storage/backpack/holding/satchel
	name = "Satchel of holding"
	gender = FEMALE
	desc = "Технологичная сумка, в сравнении с обычными, вмещает чрезмерно большое количество предметов благодаря подпространственной компрессии. Этикетка предупреждает \"Не совмещать с технологиями телепортации\"."
	icon_state = "holdingsat"
	item_state = "holdingsat"

/obj/item/storage/backpack/holding/satchel/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс сумка",
		GENITIVE = "блюспейс сумки",
		DATIVE = "блюспейс сумке",
		ACCUSATIVE = "блюспейс сумку",
		INSTRUMENTAL = "блюспейс сумкой",
		PREPOSITIONAL = "блюспейс сумке",
	)

/obj/item/storage/backpack/holding/singularity_act(current_size)
	var/dist = max((current_size - 2), 1)
	explosion(loc, devastation_range = (dist), heavy_impact_range = (dist*2), light_impact_range = (dist*4), cause = "into singularity")

/obj/item/storage/backpack/holding/satchel/duffelbag
	name = "Duffelbag of holding"
	desc = "Очень большая и технологичная спортивная сумка, вмещает невероятное количество предметов благодаря подпространственной компрессии. Этикетка предупреждает \"Не совмещать с технологиями телепортации\"."
	icon_state = "holdingduffelba"
	item_state = "holdingduffelba"
	max_combined_w_class = 40

/obj/item/storage/backpack/holding/satchel/duffelbag/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс спортивная сумка",
		GENITIVE = "блюспейс спортивная сумки",
		DATIVE = "блюспейс спортивная сумке",
		ACCUSATIVE = "блюспейс спортивная сумку",
		INSTRUMENTAL = "блюспейс спортивная сумкой",
		PREPOSITIONAL = "блюспейс спортивная сумке"
	)

/obj/item/storage/backpack/santabag
	name = "Santa's Gift Bag"
	desc = "Космический Санта использует его, чтобы доставлять игрушки всем милым детям в космосе на Рождество! Ух ты, какой он большой!"
	icon_state = "giftbag0"
	item_state = "giftbag"
	max_combined_w_class = 60

/obj/item/storage/backpack/santabag/get_ru_names()
	return alist(
		NOMINATIVE = "мешок с подарками",
		GENITIVE = "мешка с подарками",
		DATIVE = "мешку с подарками",
		ACCUSATIVE = "мешок с подарками",
		INSTRUMENTAL = "мешком с подарками",
		PREPOSITIONAL = "мешке с подарками"
	)

/obj/item/storage/backpack/santabag/suicide_act(mob/living/user)
	user.visible_message(span_suicide("[user] надева[PLUR_ET_UT(user)] [declent_ru(ACCUSATIVE)] на свою голову и туго затягива[PLUR_ET_UT(user)]! Похоже, [GEND_HE_SHE(user)] не в праздничном настроении..."))
	return OXYLOSS

/obj/item/storage/backpack/santabag/update_icon_state()
	var/items_count = length(contents)
	switch(items_count)
		if(1 to 10)
			icon_state = "giftbag0"
		if(11 to 20)
			icon_state = "giftbag1"
		if(21 to INFINITY)
			icon_state = "giftbag2"

	update_equipped_item(update_speedmods = FALSE)

/obj/item/storage/backpack/cultpack
	name = "trophy rack"
	gender = FEMALE
	desc = "Позволяет переносить снаряжение и заодно гордо демонстрировать своё безумие."
	icon_state = "cultpack"

/obj/item/storage/backpack/cultpack/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/cultpack::name)
		return ..()
	return alist(
		NOMINATIVE = "стойка трофеев",
		GENITIVE = "стойки трофеев",
		DATIVE = "стойке трофеев",
		ACCUSATIVE = "стойку трофеев",
		INSTRUMENTAL = "стойкой трофеев",
		PREPOSITIONAL = "стойке трофеев",
	)

/obj/item/storage/backpack/clown
	name = "Giggles Von Honkerton"
	desc = "Рюкзак производства \"Хонк! и Ко.\"."
	icon_state = "clownpack"
	item_state = "clownpack"

/obj/item/storage/backpack/clown/get_ru_names()
	return alist(
		NOMINATIVE = "рюкзак \"Хихикс фон Хонкертон\"",
		GENITIVE = "рюкзака \"Хихикс фон Хонкертон\"",
		DATIVE = "рюкзаку \"Хихикс фон Хонкертон\"",
		ACCUSATIVE = "рюкзак \"Хихикс фон Хонкертон\"",
		INSTRUMENTAL = "рюкзаком \"Хихикс фон Хонкертон\"",
		PREPOSITIONAL = "рюкзаке \"Хихикс фон Хонкертон\"",
	)

/obj/item/storage/backpack/clown/syndie/populate_contents()
	new /obj/item/clothing/under/rank/clown(src)
	new /obj/item/clothing/shoes/magboots/clown(src)
	new /obj/item/clothing/mask/chameleon(src)
	new /obj/item/radio/headset/headset_service(src)
	new /obj/item/pda/clown(src)
	new /obj/item/storage/box/survival(src)
	new /obj/item/reagent_containers/food/snacks/grown/banana(src)
	new /obj/item/stamp/clown(src)
	new /obj/item/toy/crayon/rainbow(src)
	new /obj/item/storage/fancy/crayons(src)
	new /obj/item/reagent_containers/spray/waterflower(src)
	new /obj/item/reagent_containers/cup/glass/bottle/bottleofbanana(src)
	new /obj/item/instrument/bikehorn(src)
	new /obj/item/bikehorn(src)
	new /obj/item/clown_recorder(src)
	new /obj/item/dnainjector/comic(src)
	new /obj/item/implanter/sad_trombone(src)

/obj/item/storage/backpack/mime
	name = "Parcel Parceaux"
	desc = "Бесшумный рюкзак для тех, кто предпочитает молчать. Сделано компанией \"Тишина\"."
	icon_state = "mimepack"
	item_state = "mimepack"

/obj/item/storage/backpack/mime/get_ru_names()
	return alist(
		NOMINATIVE = "рюкзак \"Портфель Парсо\"",
		GENITIVE = "рюкзака \"Портфель Парсо\"",
		DATIVE = "рюкзаку \"Портфель Парсо\"",
		ACCUSATIVE = "рюкзак \"Портфель Парсо\"",
		INSTRUMENTAL = "рюкзаком \"Портфель Парсо\"",
		PREPOSITIONAL = "рюкзаке \"Портфель Парсо\"",
	)

/obj/item/storage/backpack/medic
	name = "medical backpack"
	desc = "Рюкзак, предназначенный для использования в стерильной среде."
	icon_state = "medicalpack"
	item_state = "medicalpack"

/obj/item/storage/backpack/medic/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/medic::name)
		return ..()
	return alist(
		NOMINATIVE = "медицинский рюкзак",
		GENITIVE = "медицинского рюкзака",
		DATIVE = "медицинскому рюкзаку",
		ACCUSATIVE = "медицинский рюкзак",
		INSTRUMENTAL = "медицинским рюкзаком",
		PREPOSITIONAL = "медицинском рюкзаке",
	)

/obj/item/storage/backpack/security
	name = "security backpack"
	desc = "Очень прочный рюкзак."
	icon_state = "securitypack"
	item_state = "securitypack"

/obj/item/storage/backpack/security/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/security::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак службы безопасности",
		GENITIVE = "рюкзака службы безопасности",
		DATIVE = "рюкзаку службы безопасности",
		ACCUSATIVE = "рюкзак службы безопасности",
		INSTRUMENTAL = "рюкзаком службы безопасности",
		PREPOSITIONAL = "рюкзаке службы безопасности",
	)

/obj/item/storage/backpack/captain
	name = "captain's backpack"
	desc = "Особый рюкзак, изготовленный для офицеров \"Нанотрейзен\"."
	icon_state = "captainpack"
	item_state = "captainpack"
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/captain/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/captain::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак капитана",
		GENITIVE = "рюкзака капитана",
		DATIVE = "рюкзаку капитана",
		ACCUSATIVE = "рюкзак капитана",
		INSTRUMENTAL = "рюкзаком капитана",
		PREPOSITIONAL = "рюкзаке капитана",
	)

/obj/item/storage/backpack/industrial
	name = "industrial backpack"
	desc = "Прочный рюкзак для повседневной работы на станции."
	icon_state = "engiepack"
	item_state = "engiepack"
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/industrial/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/industrial::name)
		return ..()
	return alist(
		NOMINATIVE = "промышленный рюкзак",
		GENITIVE = "промышленного рюкзака",
		DATIVE = "промышленному рюкзаку",
		ACCUSATIVE = "промышленный рюкзак",
		INSTRUMENTAL = "промышленным рюкзаком",
		PREPOSITIONAL = "промышленном рюкзаке",
	)

/obj/item/storage/backpack/cargo
	name = "Cargo backpack"
	desc = "Огромный рюкзак для ежедневного разграбления станционных запасов."
	icon_state = "cargopack"
	item_state = "cargopack"

/obj/item/storage/backpack/cargo/get_ru_names()
	return alist(
		NOMINATIVE = "рюкзак грузчика",
		GENITIVE = "рюкзака грузчика",
		DATIVE = "рюкзаку грузчика",
		ACCUSATIVE = "рюкзак грузчика",
		INSTRUMENTAL = "рюкзаком грузчика",
		PREPOSITIONAL = "рюкзаке грузчика",
	)

/obj/item/storage/backpack/explorer
	name = "explorer bag"
	desc = "Вместительный рюкзак, в котором не потеряется ни один трофей."
	icon_state = "explorerpack"
	item_state = "explorerpack"

/obj/item/storage/backpack/explorer/get_ru_names()
	return alist(
		NOMINATIVE = "рюкзак исследователя",
		GENITIVE = "рюкзака исследователя",
		DATIVE = "рюкзаку исследователя",
		ACCUSATIVE = "рюкзак исследователя",
		INSTRUMENTAL = "рюкзаком исследователя",
		PREPOSITIONAL = "рюкзаке исследователя"
	)

/obj/item/storage/backpack/botany
	name = "botany backpack"
	desc = "Рюкзак из натуральных волокон."
	icon_state = "botpack"
	item_state = "botpack"

/obj/item/storage/backpack/botany/get_ru_names()
	return alist(
		NOMINATIVE = "рюкзак ботаника",
		GENITIVE = "рюкзака ботаника",
		DATIVE = "рюкзаку ботаника",
		ACCUSATIVE = "рюкзак ботаника",
		INSTRUMENTAL = "рюкзаком ботаника",
		PREPOSITIONAL = "рюкзаке ботаника",
	)

/obj/item/storage/backpack/lizard
	name = "lizard skin backpack"
	desc = "Рюкзак из мягкой зелёной кожи унатха. Спереди смутно угадываются черты лица."
	icon_state = "lizardpack"
	item_state = "lizardpack"

/obj/item/storage/backpack/lizard/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/lizard::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак из кожи унатха",
		GENITIVE = "рюкзака из кожи унатха",
		DATIVE = "рюкзаку из кожи унатха",
		ACCUSATIVE = "рюкзак из кожи унатха",
		INSTRUMENTAL = "рюкзаком из кожи унатха",
		PREPOSITIONAL = "рюкзаке из кожи унатха",
	)

/obj/item/storage/backpack/chemistry
	name = "chemistry backpack"
	desc = "Рюкзак из ткани, устойчивой к пятнам и агрессивным жидкостям."
	icon_state = "chempack"
	item_state = "chempack"

/obj/item/storage/backpack/chemistry/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/chemistry::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак химика",
		GENITIVE = "рюкзака химика",
		DATIVE = "рюкзаку химика",
		ACCUSATIVE = "рюкзак химика",
		INSTRUMENTAL = "рюкзаком химика",
		PREPOSITIONAL = "рюкзаке химика",
	)

/obj/item/storage/backpack/genetics
	name = "genetics backpack"
	desc = "Особо прочный рюкзак. На случай, если кто-нибудь внезапно превратится в Халка."
	icon_state = "genepack"
	item_state = "genepack"

/obj/item/storage/backpack/genetics/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/genetics::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак генетика",
		GENITIVE = "рюкзака генетика",
		DATIVE = "рюкзаку генетика",
		ACCUSATIVE = "рюкзак генетика",
		INSTRUMENTAL = "рюкзаком генетика",
		PREPOSITIONAL = "рюкзаке генетика",
	)

/obj/item/storage/backpack/science
	name = "science backpack"
	desc = "Огнестойкий рюкзак специальной конструкции. Слабо пахнет плазмой."
	icon_state = "toxpack"
	item_state = "toxpack"
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/science/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/science::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак учёного",
		GENITIVE = "рюкзака учёного",
		DATIVE = "рюкзаку учёного",
		ACCUSATIVE = "рюкзак учёного",
		INSTRUMENTAL = "рюкзаком учёного",
		PREPOSITIONAL = "рюкзаке учёного",
	)

/obj/item/storage/backpack/virology
	name = "virology backpack"
	desc = "Рюкзак из гипоаллергенных волокон. Помогает предотвратить распространение инфекций. Пахнет обезьяной."
	icon_state = "viropack"
	item_state = "viropack"

/obj/item/storage/backpack/virology/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/virology::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак вирусолога",
		GENITIVE = "рюкзака вирусолога",
		DATIVE = "рюкзаку вирусолога",
		ACCUSATIVE = "рюкзак вирусолога",
		INSTRUMENTAL = "рюкзаком вирусолога",
		PREPOSITIONAL = "рюкзаке вирусолога",
	)

/obj/item/storage/backpack/blueshield
	name = "blueshield backpack"
	desc = "Прочный рюкзак, выдаваемый лучшим сотрудникам \"Нанотрейзен\"."
	icon_state = "blueshieldpack"
	item_state = "blueshieldpack"

/obj/item/storage/backpack/blueshield/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/blueshield::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак офицера \"Синий Щит\"",
		GENITIVE = "рюкзака офицера \"Синий Щит\"",
		DATIVE = "рюкзаку офицера \"Синий Щит\"",
		ACCUSATIVE = "рюкзак офицера \"Синий Щит\"",
		INSTRUMENTAL = "рюкзаком офицера \"Синий Щит\"",
		PREPOSITIONAL = "рюкзаке офицера \"Синий Щит\"",
	)

/obj/item/storage/backpack/justice
	name = "backpack of justice"
	desc = "Крепкий рюкзак выданный специально для самых крепких офицеров."
	icon_state = "backpack_justice0"
	item_state = "backpack_justice0"
	actions_types = list(/datum/action/item_action/toggle_backpack_light)
	var/on = FALSE
	var/datum/looping_sound/ambulance_alarm/justice/soundloop

/obj/item/storage/backpack/justice/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/justice::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак правосудия",
		GENITIVE = "рюкзака правосудия",
		DATIVE = "рюкзаку правосудия",
		ACCUSATIVE = "рюкзак правосудия",
		INSTRUMENTAL = "рюкзаком правосудия",
		PREPOSITIONAL = "рюкзаке правосудия",
	)

/obj/item/storage/backpack/justice/attack_self()
	toggle_backpack_light()

/obj/item/storage/backpack/justice/Initialize(mapload)
	. = ..()
	soundloop = new(src)

/obj/item/storage/backpack/justice/Destroy(force)
	QDEL_NULL(soundloop)
	return ..()

/obj/item/storage/backpack/justice/proc/toggle_backpack_light()
	on = !on

	if(on)
		turn_on()
	else
		turn_off()

	update_icon(UPDATE_ICON_STATE)

/obj/item/storage/backpack/justice/update_icon_state()
	icon_state = "backpack_justice[on]"
	item_state = "backpack_justice[on]"
	update_equipped_item(update_speedmods = FALSE)

/obj/item/storage/backpack/justice/proc/turn_on()
	soundloop.start()

/obj/item/storage/backpack/justice/proc/turn_off()
	soundloop.stop()

/*
*	Syndicate backpacks. Sprites by ElGood
*/
/obj/item/storage/backpack/syndicate
	name = "Рюкзак \"Синдиката\""
	desc = "Крайне подозрительный рюкзак, для подозрительных вещей. Не собственность НТ!"
	icon_state = "syndi_backpack"
	item_state = "syndi_backpack"

/obj/item/storage/backpack/syndicate/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/syndicate::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак \"Синдиката\"",
		GENITIVE = "рюкзака \"Синдиката\"",
		DATIVE = "рюкзаку \"Синдиката\"",
		ACCUSATIVE = "рюкзак \"Синдиката\"",
		INSTRUMENTAL = "рюкзаком \"Синдиката\"",
		PREPOSITIONAL = "рюкзаке \"Синдиката\"",
	)

/obj/item/storage/backpack/syndicate/science
	name = "Рюкзак учёных \"Синдиката\""
	desc = "Крайне подозрительный рюкзак, для подозрительных колбочек. Не собственность НТ!"
	icon_state = "syndi_sci_backpack"
	item_state = "syndi_sci_backpack"

/obj/item/storage/backpack/syndicate/science/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/syndicate/science::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак учёных \"Синдиката\"",
		GENITIVE = "рюкзака учёных \"Синдиката\"",
		DATIVE = "рюкзаку учёных \"Синдиката\"",
		ACCUSATIVE = "рюкзак учёных \"Синдиката\"",
		INSTRUMENTAL = "рюкзаком учёных \"Синдиката\"",
		PREPOSITIONAL = "рюкзаке учёных \"Синдиката\"",
	)

/obj/item/storage/backpack/syndicate/engineer
	name = "Рюкзак инженеров \"Синдиката\""
	icon_state = "syndi_eng_backpack"
	item_state = "syndi_eng_backpack"

/obj/item/storage/backpack/syndicate/engineer/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/syndicate/engineer::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак инженеров \"Синдиката\"",
		GENITIVE = "рюкзака инженеров \"Синдиката\"",
		DATIVE = "рюкзаку инженеров \"Синдиката\"",
		ACCUSATIVE = "рюкзак инженеров \"Синдиката\"",
		INSTRUMENTAL = "рюкзаком инженеров \"Синдиката\"",
		PREPOSITIONAL = "рюкзаке инженеров \"Синдиката\"",
	)

/obj/item/storage/backpack/syndicate/cargo
	name = "Рюкзак грузчиков \"Синдиката\""
	desc = "Крайне подозрительный рюкзак, для подозрительных грузов. Не собственность НТ!"
	icon_state = "syndi_cargo_backpack"
	item_state = "syndi_cargo_backpack"

/obj/item/storage/backpack/syndicate/cargo/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/syndicate/cargo::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак грузчиков \"Синдиката\"",
		GENITIVE = "рюкзака грузчиков \"Синдиката\"",
		DATIVE = "рюкзаку грузчиков \"Синдиката\"",
		ACCUSATIVE = "рюкзак грузчиков \"Синдиката\"",
		INSTRUMENTAL = "рюкзаком грузчиков \"Синдиката\"",
		PREPOSITIONAL = "рюкзаке грузчиков \"Синдиката\"",
	)

/obj/item/storage/backpack/syndicate/med
	name = "Рюкзак медиков \"Синдиката\""
	desc = "Крайне подозрительный рюкзак, для подозрительных лекарств. Не собственность НТ!"
	icon_state = "syndi_med_backpack"
	item_state = "syndi_med_backpack"

/obj/item/storage/backpack/syndicate/med/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/syndicate/med::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак медиков \"Синдиката\"",
		GENITIVE = "рюкзака медиков \"Синдиката\"",
		DATIVE = "рюкзаку медиков \"Синдиката\"",
		ACCUSATIVE = "рюкзак медиков \"Синдиката\"",
		INSTRUMENTAL = "рюкзаком медиков \"Синдиката\"",
		PREPOSITIONAL = "рюкзаке медиков \"Синдиката\"",
	)

/obj/item/storage/backpack/syndicate/command
	name = "Рюкзак командования \"Синдиката\""
	desc = "Крайне подозрительный рюкзак, для крайне подозрительных личностей. Не собственность НТ!"
	icon_state = "syndi_com_backpack"
	item_state = "syndi_com_backpack"

/obj/item/storage/backpack/syndicate/command/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/syndicate/command::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак командования \"Синдиката\"",
		GENITIVE = "рюкзака командования \"Синдиката\"",
		DATIVE = "рюкзаку командования \"Синдиката\"",
		ACCUSATIVE = "рюкзак командования \"Синдиката\"",
		INSTRUMENTAL = "рюкзаком командования \"Синдиката\"",
		PREPOSITIONAL = "рюкзаке командования \"Синдиката\"",
	)

/*
 * Satchel Types
 */

/obj/item/storage/backpack/satchel_norm
	name = "satchel"
	gender = FEMALE
	desc = "Роскошная наплечная сумка \"Нанотрейзен\" из кожи высшего качества."
	icon_state = "satchel-norm"

/obj/item/storage/backpack/satchel_norm/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_norm::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка",
		GENITIVE = "наплечной сумки",
		DATIVE = "наплечной сумке",
		ACCUSATIVE = "наплечную сумку",
		INSTRUMENTAL = "наплечной сумкой",
		PREPOSITIONAL = "наплечной сумке",
	)

/obj/item/storage/backpack/satcheldeluxe
	name = "leather satchel"
	gender = FEMALE
	desc = "Роскошная наплечная сумка из высококачественной кожи. Логотип компании вышит золотой нитью."
	icon_state = "nt_deluxe"
	item_state = "nt_deluxe"

/obj/item/storage/backpack/satcheldeluxe/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satcheldeluxe::name)
		return ..()
	return alist(
		NOMINATIVE = "кожаная наплечная сумка",
		GENITIVE = "кожаной наплечной сумки",
		DATIVE = "кожаной наплечной сумке",
		ACCUSATIVE = "кожаную наплечную сумку",
		INSTRUMENTAL = "кожаной наплечной сумкой",
		PREPOSITIONAL = "кожаной наплечной сумке",
	)

/obj/item/storage/backpack/satchel_lizard
	name = "lizard skin handbag"
	gender = FEMALE
	desc = "Сумка из мягкой зелёной кожи унатха. Спереди смутно угадываются черты лица."
	icon_state = "satchel-lizard"

/obj/item/storage/backpack/satchel_lizard/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_lizard::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка из кожи унатха",
		GENITIVE = "наплечной сумки из кожи унатха",
		DATIVE = "наплечной сумке из кожи унатха",
		ACCUSATIVE = "наплечную сумку из кожи унатха",
		INSTRUMENTAL = "наплечной сумкой из кожи унатха",
		PREPOSITIONAL = "наплечной сумке из кожи унатха",
	)

/obj/item/storage/backpack/satchel_clown
	name = "Giggles Von Robuston"
	gender = FEMALE
	desc = "Наплечная сумка производства \"Хонк! и Ко.\"."
	icon_state = "satchel-clown"

/obj/item/storage/backpack/satchel_clown/get_ru_names()
	return alist(
		NOMINATIVE = "сумка \"Хихикс фон Робустон\"",
		GENITIVE = "сумки \"Хихикс фон Робустон\"",
		DATIVE = "сумке \"Хихикс фон Робустон\"",
		ACCUSATIVE = "сумку \"Хихикс фон Робустон\"",
		INSTRUMENTAL = "сумкой \"Хихикс фон Робустон\"",
		PREPOSITIONAL = "сумке \"Хихикс фон Робустон\"",
	)

/obj/item/storage/backpack/satchel_mime
	name = "Parcel Parobust"
	gender = FEMALE
	desc = "Бесшумная наплечная сумка от компании \"Тишина\"."
	icon_state = "satchel-mime"

/obj/item/storage/backpack/satchel_mime/get_ru_names()
	return alist(
		NOMINATIVE = "сумка \"Портфель Паробуст\"",
		GENITIVE = "сумки \"Портфель Паробуст\"",
		DATIVE = "сумке \"Портфель Паробуст\"",
		ACCUSATIVE = "сумку \"Портфель Паробуст\"",
		INSTRUMENTAL = "сумкой \"Портфель Паробуст\"",
		PREPOSITIONAL = "сумке \"Портфель Паробуст\"",
	)

/obj/item/storage/backpack/satchel_eng
	name = "industrial satchel"
	gender = FEMALE
	desc = "Прочная сумка с дополнительными карманами."
	icon_state = "satchel-eng"
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/satchel_eng/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_eng::name)
		return ..()
	return alist(
		NOMINATIVE = "промышленная наплечная сумка",
		GENITIVE = "промышленной наплечной сумки",
		DATIVE = "промышленной наплечной сумке",
		ACCUSATIVE = "промышленную наплечную сумку",
		INSTRUMENTAL = "промышленной наплечной сумкой",
		PREPOSITIONAL = "промышленной наплечной сумке",
	)

/obj/item/storage/backpack/satchel_explorer
	name = "explorer satchel"
	gender = FEMALE
	desc = "Прочная сумка, используемая авантюристами и исследователями разного рода."
	icon_state = "satchel-explorer"
	item_state = "securitypack"

/obj/item/storage/backpack/satchel_explorer/get_ru_names()
	return alist(
		NOMINATIVE = "сумка исследователя",
		GENITIVE = "сумки исследователя",
		DATIVE = "сумке исследователя",
		ACCUSATIVE = "сумку исследователя",
		INSTRUMENTAL = "сумкой исследователя",
		PREPOSITIONAL = "сумке исследователя"
	)

/obj/item/storage/backpack/satchel_med
	name = "medical satchel"
	gender = FEMALE
	desc = "Стерильная сумка для медицинских отделов."
	icon_state = "satchel-med"
	item_state = "satchel-med"

/obj/item/storage/backpack/satchel_med/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_med::name)
		return ..()
	return alist(
		NOMINATIVE = "медицинская наплечная сумка",
		GENITIVE = "медицинской наплечной сумки",
		DATIVE = "медицинской наплечной сумке",
		ACCUSATIVE = "медицинскую наплечную сумку",
		INSTRUMENTAL = "медицинской наплечной сумкой",
		PREPOSITIONAL = "медицинской наплечной сумке",
	)

/obj/item/storage/backpack/satchel_vir
	name = "virologist satchel"
	gender = FEMALE
	desc = "Стерильная сумка в цветах вирусологического отделения."
	icon_state = "satchel-vir"
	item_state = "satchel-vir"

/obj/item/storage/backpack/satchel_vir/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_vir::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка вирусолога",
		GENITIVE = "наплечной сумки вирусолога",
		DATIVE = "наплечной сумке вирусолога",
		ACCUSATIVE = "наплечную сумку вирусолога",
		INSTRUMENTAL = "наплечной сумкой вирусолога",
		PREPOSITIONAL = "наплечной сумке вирусолога",
	)

/obj/item/storage/backpack/satchel_chem
	name = "chemist satchel"
	gender = FEMALE
	desc = "Стерильная сумка в цветах химического отделения."
	icon_state = "satchel-chem"
	item_state = "satchel-chem"

/obj/item/storage/backpack/satchel_chem/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_chem::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка химика",
		GENITIVE = "наплечной сумки химика",
		DATIVE = "наплечной сумке химика",
		ACCUSATIVE = "наплечную сумку химика",
		INSTRUMENTAL = "наплечной сумкой химика",
		PREPOSITIONAL = "наплечной сумке химика",
	)

/obj/item/storage/backpack/satchel_gen
	name = "geneticist satchel"
	gender = FEMALE
	desc = "Стерильная сумка в цветах генетического отделения."
	icon_state = "satchel-gen"
	item_state = "satchel-gen"

/obj/item/storage/backpack/satchel_gen/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_gen::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка генетика",
		GENITIVE = "наплечной сумки генетика",
		DATIVE = "наплечной сумке генетика",
		ACCUSATIVE = "наплечную сумку генетика",
		INSTRUMENTAL = "наплечной сумкой генетика",
		PREPOSITIONAL = "наплечной сумке генетика",
	)

/obj/item/storage/backpack/satchel_tox
	name = "scientist satchel"
	gender = FEMALE
	desc = "Сумка для переноски исследовательских материалов."
	icon_state = "satchel-tox"
	item_state = "satchel-tox"
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/satchel_tox/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_tox::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка учёного",
		GENITIVE = "наплечной сумки учёного",
		DATIVE = "наплечной сумке учёного",
		ACCUSATIVE = "наплечную сумку учёного",
		INSTRUMENTAL = "наплечной сумкой учёного",
		PREPOSITIONAL = "наплечной сумке учёного",
	)

/obj/item/storage/backpack/satchel_sec
	name = "security satchel"
	gender = FEMALE
	desc = "Прочная сумка для снаряжения службы безопасности."
	icon_state = "satchel-sec"

/obj/item/storage/backpack/satchel_sec/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_sec::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка службы безопасности",
		GENITIVE = "наплечной сумки службы безопасности",
		DATIVE = "наплечной сумке службы безопасности",
		ACCUSATIVE = "наплечную сумку службы безопасности",
		INSTRUMENTAL = "наплечной сумкой службы безопасности",
		PREPOSITIONAL = "наплечной сумке службы безопасности",
	)

/obj/item/storage/backpack/satchel_detective
	name = "forensic satchel"
	gender = FEMALE
	desc = "Для тех, кто в глубине души считает себя прирождённым детективом."
	icon_state = "satchel-detective"

/obj/item/storage/backpack/satchel_detective/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_detective::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка детектива",
		GENITIVE = "наплечной сумки детектива",
		DATIVE = "наплечной сумке детектива",
		ACCUSATIVE = "наплечную сумку детектива",
		INSTRUMENTAL = "наплечной сумкой детектива",
		PREPOSITIONAL = "наплечной сумке детектива",
	)

/obj/item/storage/backpack/satchel_hyd
	name = "hydroponics satchel"
	gender = FEMALE
	desc = "Зелёная наплечная сумка для работы с растениями."
	icon_state = "satchel-hyd"

/obj/item/storage/backpack/satchel_hyd/get_ru_names()
	return alist(
		NOMINATIVE = "наплечная сумка ботаника",
		GENITIVE = "наплечной сумки ботаника",
		DATIVE = "наплечной сумке ботаника",
		ACCUSATIVE = "наплечную сумку ботаника",
		INSTRUMENTAL = "наплечной сумкой ботаника",
		PREPOSITIONAL = "наплечной сумке ботаника",
	)

/obj/item/storage/backpack/satchel_cap
	name = "captain's satchel"
	gender = FEMALE
	desc = "Эксклюзивная сумка для офицеров \"Нанотрейзен\"."
	icon_state = "satchel-cap"
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/satchel_cap/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_cap::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка капитана",
		GENITIVE = "наплечной сумки капитана",
		DATIVE = "наплечной сумке капитана",
		ACCUSATIVE = "наплечную сумку капитана",
		INSTRUMENTAL = "наплечной сумкой капитана",
		PREPOSITIONAL = "наплечной сумке капитана",
	)

/obj/item/storage/backpack/satchel_blueshield
	name = "blueshield satchel"
	gender = FEMALE
	desc = "Добротная сумка, выдаваемая лучшим сотрудникам \"Нанотрейзен\"."
	icon_state = "satchel-blueshield"

/obj/item/storage/backpack/satchel_blueshield/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_blueshield::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка офицера \"Синий Щит\"",
		GENITIVE = "наплечной сумки офицера \"Синий Щит\"",
		DATIVE = "наплечной сумке офицера \"Синий Щит\"",
		ACCUSATIVE = "наплечную сумку офицера \"Синий Щит\"",
		INSTRUMENTAL = "наплечной сумкой офицера \"Синий Щит\"",
		PREPOSITIONAL = "наплечной сумке офицера \"Синий Щит\"",
	)

/obj/item/storage/backpack/satchel_blueshield/srt
	name = "SRT satchel"
	desc = "Добротная сумка, выдаваемая бойцам ОСН."
	max_combined_w_class = 30

/obj/item/storage/backpack/satchel_blueshield/srt/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_blueshield/srt::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка ОСН",
		GENITIVE = "наплечной сумки ОСН",
		DATIVE = "наплечной сумке ОСН",
		ACCUSATIVE = "наплечную сумку ОСН",
		INSTRUMENTAL = "наплечной сумкой ОСН",
		PREPOSITIONAL = "наплечной сумке ОСН",
	)

//make sure to not inherit backpack/satchel if you want to create a new satchel
/obj/item/storage/backpack/satchel
	name = "leather satchel"
	gender = FEMALE
	desc = "Элегантная сумка из качественной кожи."
	icon_state = "satchel"
	item_state = "leather_satchel"
	resistance_flags = FIRE_PROOF
	var/strap_side_straight = FALSE

/obj/item/storage/backpack/satchel/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel::name)
		return ..()
	return alist(
		NOMINATIVE = "кожаная сумка",
		GENITIVE = "кожаной сумки",
		DATIVE = "кожаной сумке",
		ACCUSATIVE = "кожаную сумку",
		INSTRUMENTAL = "кожаной сумкой",
		PREPOSITIONAL = "кожаной сумке",
	)

GAME_VERB_SRC(/obj/item/storage/backpack/satchel, switch_strap, usr, "Перекинуть ремешок", VERB_CATEGORY_HIDDEN)

	if(usr.incapacitated || HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED))
		return
	strap_side_straight = !strap_side_straight
	icon_state = strap_side_straight ? "satchel-flipped" : "satchel"
	if(ishuman(loc))
		var/mob/living/carbon/human/H = loc
		H.update_worn_back()

/obj/item/storage/backpack/satchel/withwallet/populate_contents()
	new /obj/item/storage/wallet/random(src)

/obj/item/storage/backpack/satchel_flat
	name = "smuggler's satchel"
	gender = FEMALE
	desc = "Очень плоская сумка, легко помещающаяся в узких местах."
	icon_state = "satchel-flat"
	max_combined_w_class = 15
	level = 1
	cant_hold = list(/obj/item/storage/backpack/satchel_flat) //muh recursive backpacks
	dynamic_storage_size = FALSE

/obj/item/storage/backpack/satchel_flat/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/satchel_flat::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная сумка контрабандиста",
		GENITIVE = "наплечной сумки контрабандиста",
		DATIVE = "наплечной сумке контрабандиста",
		ACCUSATIVE = "наплечную сумку контрабандиста",
		INSTRUMENTAL = "наплечной сумкой контрабандиста",
		PREPOSITIONAL = "наплечной сумке контрабандиста",
	)

/obj/item/storage/backpack/satchel_flat/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/undertile, use_anchor = TRUE)

/obj/item/storage/backpack/satchel_flat/populate_contents()
	new /obj/item/stack/tile/plasteel(src)
	new /obj/item/crowbar(src)

/*
 * Duffelbags - My thanks to MrSnapWalk for the original icon and Neinhaus for the job variants - Dave.
 */

/obj/item/storage/backpack/duffel
	name = "duffelbag"
	gender = FEMALE
	desc = "Вместительная серая сумка, способная уместить больше предметов, чем обычный рюкзак."
	icon_state = "duffel"
	item_state = "duffel"
	max_combined_w_class = 30
	slowdown = 1

/obj/item/storage/backpack/duffel/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка",
		GENITIVE = "спортивной сумки",
		DATIVE = "спортивной сумке",
		ACCUSATIVE = "спортивную сумку",
		INSTRUMENTAL = "спортивной сумкой",
		PREPOSITIONAL = "спортивной сумке",
	)

/obj/item/storage/backpack/duffel/durathread
	name = "durathread duffelbag"
	desc = "Большая спортивная сумка из дюраткани."
	icon_state = "duffel-durathread"
	item_state = "duffel-durathread"
	slowdown = 0

/obj/item/storage/backpack/duffel/durathread/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/durathread::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка из дюраткани",
		GENITIVE = "спортивной сумки из дюраткани",
		DATIVE = "спортивной сумке из дюраткани",
		ACCUSATIVE = "спортивную сумку из дюраткани",
		INSTRUMENTAL = "спортивной сумкой из дюраткани",
		PREPOSITIONAL = "спортивной сумке из дюраткани",
	)

/obj/item/storage/backpack/duffel/syndie
	name = "suspicious looking duffelbag"
	desc = "Вместительная спортивная сумка для дополнительного снаряжения."
	icon_state = "duffel-syndie"
	item_state = "duffel-syndie"
	origin_tech = "syndicate=1"
	silent = 1
	slowdown = 0
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/duffel/syndie/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/syndie::name)
		return ..()
	return alist(
		NOMINATIVE = "подозрительная спортивная сумка",
		GENITIVE = "подозрительной спортивной сумки",
		DATIVE = "подозрительной спортивной сумке",
		ACCUSATIVE = "подозрительную спортивную сумку",
		INSTRUMENTAL = "подозрительной спортивной сумкой",
		PREPOSITIONAL = "подозрительной спортивной сумке",
	)

/obj/item/storage/backpack/duffel/syndie/med
	name = "suspicious duffelbag"
	desc = "Чёрно-красная спортивная сумка с нашитым бело-красным крестом."
	icon_state = "duffel-syndimed"
	item_state = "duffel-syndimed"

/obj/item/storage/backpack/duffel/syndie/med/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/syndie/med::name)
		return ..()
	return alist(
		NOMINATIVE = "подозрительная спортивная сумка",
		GENITIVE = "подозрительной спортивной сумки",
		DATIVE = "подозрительной спортивной сумке",
		ACCUSATIVE = "подозрительную спортивную сумку",
		INSTRUMENTAL = "подозрительной спортивной сумкой",
		PREPOSITIONAL = "подозрительной спортивной сумке",
	)

/obj/item/storage/backpack/duffel/syndie/ammo
	name = "suspicious duffelbag"
	desc = "A black and red duffelbag with a patch depicting shotgun shells sewn onto it."
	icon_state = "duffel-syndiammo"
	item_state = "duffel-syndiammo"

/obj/item/storage/backpack/duffel/syndie/ammo/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/syndie/ammo::name)
		return ..()
	return alist(
		NOMINATIVE = "подозрительная спортивная сумка",
		GENITIVE = "подозрительной спортивной сумки",
		DATIVE = "подозрительной спортивной сумке",
		ACCUSATIVE = "подозрительную спортивную сумку",
		INSTRUMENTAL = "подозрительной спортивной сумкой",
		PREPOSITIONAL = "подозрительной спортивной сумке",
	)

/obj/item/storage/backpack/duffel/syndie/ammo/shotgun
	desc = "Большая спортивная сумка, доверху набитая боеприпасами для автоматических дробовиков."

/obj/item/storage/backpack/duffel/syndie/ammo/shotgun/populate_contents()
	for(var/i in 1 to 8)
		new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/ammo_box/magazine/m12g/dragon(src)

/obj/item/storage/backpack/duffel/syndie/ammo/shotgunXLmags
	desc = "A large duffelbag, containing three types of extended drum magazines."

/obj/item/storage/backpack/duffel/syndie/ammo/shotgunXLmags/populate_contents()
	new /obj/item/ammo_box/magazine/m12g/XtrLrg(src)
	new /obj/item/ammo_box/magazine/m12g/XtrLrg/flechette(src)
	new /obj/item/ammo_box/magazine/m12g/XtrLrg/dragon(src)

/obj/item/storage/backpack/duffel/syndie/ammo/lmg
	desc = "A large duffel bag containing 5 LMG box magazines"

/obj/item/storage/backpack/duffel/syndie/ammo/lmg/populate_contents()
	for(var/i in 1 to 5)
		new /obj/item/ammo_box/magazine/l6saw(src)

/obj/item/storage/backpack/duffel/syndie/ammo/carbine
	desc = "A large duffel bag containing a lot of 5.56 toploader magazines, and a 40mm Grenade Ammo Box"

/obj/item/storage/backpack/duffel/syndie/ammo/carbine/populate_contents()
	new /obj/item/ammo_box/a40mm(src)
	for(var/i in 1 to 9)
		new /obj/item/ammo_box/magazine/m556(src)

/obj/item/storage/backpack/duffel/syndie/ammo/uzi
	desc = "A large duffel bag, packed to the brim with Type U3 Uzi magazines"

/obj/item/storage/backpack/duffel/syndie/ammo/uzi/populate_contents()
	for(var/i in 1 to 10)
		new /obj/item/ammo_box/magazine/uzim9mm(src)

/obj/item/storage/backpack/duffel/mining_conscript
	name = "mining conscription kit"
	gender = MALE
	desc = "Набор с необходимым минимумом, чтобы превратить рядового члена экипажа в Шахтёра."

/obj/item/storage/backpack/duffel/mining_conscript/get_ru_names()
	return alist(
		NOMINATIVE = "стартовый набор Шахтёра",
		GENITIVE = "стартового набора Шахтёра",
		DATIVE = "стартовому набору Шахтёра",
		ACCUSATIVE = "стартовый набор Шахтёра",
		INSTRUMENTAL = "стартовым набором Шахтёра",
		PREPOSITIONAL = "стартовом наборе Шахтёра"
	)

/obj/item/storage/backpack/duffel/mining_conscript/populate_contents()
	new /obj/item/pickaxe/mini(src)
	new /obj/item/card/mining_access_card(src)
	new /obj/item/clothing/glasses/meson(src)
	new /obj/item/mining_scanner(src)
	new /obj/item/storage/bag/ore(src)
	new /obj/item/clothing/under/rank/miner/lavaland(src)
	new /obj/item/encryptionkey/headset_cargo(src)
	new /obj/item/clothing/mask/gas/explorer(src)
	new /obj/item/gun/energy/kinetic_accelerator(src)
	new /obj/item/kitchen/knife/combat/survival(src)
	new /obj/item/flashlight/seclite(src)
	new /obj/item/clothing/suit/hooded/explorer(src)
	new /obj/item/storage/bag/gem(src)
	new /obj/item/wormhole_jaunter(src)

/obj/item/storage/backpack/duffel/minebot_kit
	name = "minebot Kit"
	gender = MALE
	desc = "Набор всего необходимого для сборки вашего нового шахтёрского помощника."

/obj/item/storage/backpack/duffel/minebot_kit/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/minebot_kit::name)
		return ..()
	return alist(
		NOMINATIVE = "набор шахтёрского робота",
		GENITIVE = "набора шахтёрского робота",
		DATIVE = "набору шахтёрского робота",
		ACCUSATIVE = "набор шахтёрского робота",
		INSTRUMENTAL = "набором шахтёрского робота",
		PREPOSITIONAL = "наборе шахтёрского робота",
	)

/obj/item/storage/backpack/duffel/minebot_kit/populate_contents()
	new /obj/item/mining_drone_cube(src)
	new /obj/item/borg/upgrade/modkit/minebot_passthrough(src)
	new /obj/item/slimepotion/sentience/mining(src)
	new /obj/item/weldingtool/hugetank(src)
	new /obj/item/clothing/head/welding(src)

/obj/item/storage/backpack/duffel/vendor_ext
	name = "extraction and rescue kit"
	gender = MALE
	desc = "Набор, содержащий всё необходимое для спасения ваших товарищей-шахтёров от неминуемой смерти."

/obj/item/storage/backpack/duffel/vendor_ext/get_ru_names()
	return alist(
		NOMINATIVE = "набор для спасения и эвакуации",
		GENITIVE = "набора для спасения и эвакуации",
		DATIVE = "набору для спасения и эвакуации",
		ACCUSATIVE = "набор для спасения и эвакуации",
		INSTRUMENTAL = "набором для спасения и эвакуации",
		PREPOSITIONAL = "наборе для спасения и эвакуации"
	)

/obj/item/storage/backpack/duffel/vendor_ext/populate_contents()
	new /obj/item/extraction_pack(src)
	new /obj/item/radio/weather_monitor(src)
	new /obj/item/fulton_core(src)
	new /obj/item/stack/marker_beacon/thirty(src)
	new /obj/item/storage/box/minertracker(src)

/obj/item/storage/backpack/duffel/syndie/ammo/smg
	desc = "A large duffel bag, packed to the brim with C-20r magazines."

/obj/item/storage/backpack/duffel/syndie/ammo/smg/populate_contents()
	for(var/i in 1 to 10)
		new /obj/item/ammo_box/magazine/smgm45(src)

/obj/item/storage/backpack/duffel/syndie/c20rbundle
	desc = "A large duffel bag containing a C-20r, some magazines, and a cheap looking suppressor."

/obj/item/storage/backpack/duffel/syndie/c20rbundle/populate_contents()
	new /obj/item/ammo_box/magazine/smgm45(src)
	new /obj/item/ammo_box/magazine/smgm45(src)
	new /obj/item/ammo_box/magazine/smgm45(src)
	new /obj/item/gun/projectile/automatic/smg/c20r/auto(src)
	new /obj/item/gun_module/muzzle/suppressor(src)

/obj/item/storage/backpack/duffel/syndie/bulldogbundle
	desc = "A large duffel bag containing a Bulldog, some drums, and a pair of thermal imaging glasses."

/obj/item/storage/backpack/duffel/syndie/bulldogbundle/populate_contents()
	new /obj/item/gun/projectile/automatic/shotgun/bulldog(src)
	new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/clothing/glasses/chameleon/thermal(src)

/obj/item/storage/backpack/duffel/syndie/med/medicalbundle
	desc = "A large duffel bag containing a tactical medkit, a medical beam,  gun and a pair of syndicate magboots."

/obj/item/storage/backpack/duffel/syndie/med/medicalbundle/populate_contents()
	new /obj/item/storage/firstaid/syndie(src)
	new /obj/item/reagent_containers/applicator/dual/syndi(src)
	new /obj/item/reagent_containers/hypospray/combat(src)
	new /obj/item/defibrillator/compact/combat/loaded(src)
	new /obj/item/handheld_defibrillator/syndie(src)
	new /obj/item/organ/internal/cyberimp/arm/medibeam(src)
	new /obj/item/organ/internal/cyberimp/arm/surgery(src)
	new /obj/item/screwdriver(src)
	new /obj/item/autoimplanter(src)
	new /obj/item/mod/control/pre_equipped/elite(src)
	new /obj/item/bodyanalyzer/advanced(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/nanocalcium(src)
	new /obj/item/stack/medical/splint(src)
	new /obj/item/reagent_containers/cup/bottle/atropine(src)

/obj/item/storage/backpack/duffel/syndie/c4/populate_contents()
	for(var/i in 1 to 10)
		new /obj/item/grenade/plastic/c4(src)

/obj/item/storage/backpack/duffel/syndie/x4/populate_contents()
	for(var/i in 1 to 3)
		new /obj/item/grenade/plastic/x4(src)

/obj/item/storage/backpack/duffel/syndie/surgery
	name = "surgery duffelbag"
	desc = "Подозрительная спортивная сумка для хирургических инструментов."
	icon_state = "duffel-syndimed"
	item_state = "duffel-syndimed"

/obj/item/storage/backpack/duffel/syndie/surgery/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/syndie/surgery::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка для хирургических инструментов",
		GENITIVE = "спортивной сумки для хирургических инструментов",
		DATIVE = "спортивной сумке для хирургических инструментов",
		ACCUSATIVE = "спортивную сумку для хирургических инструментов",
		INSTRUMENTAL = "спортивной сумкой для хирургических инструментов",
		PREPOSITIONAL = "спортивной сумке для хирургических инструментов",
	)

/obj/item/storage/backpack/duffel/syndie/surgery/populate_contents()
	new /obj/item/stack/medical/bruise_pack/advanced(src)
	new /obj/item/scalpel/laser/laser2(src)
	new /obj/item/hemostat(src)
	new /obj/item/retractor(src)
	new /obj/item/circular_saw(src)
	new /obj/item/surgicaldrill(src)
	new /obj/item/bonegel(src)
	new /obj/item/bonesetter(src)
	new /obj/item/FixOVein(src)
	new /obj/item/reagent_containers/cup/bottle/morphine(src)
	new /obj/item/reagent_containers/syringe/antiviral(src)
	new /obj/item/clothing/suit/straight_jacket(src)
	new /obj/item/clothing/mask/muzzle(src)
	new /obj/item/stack/sheet/plasteel(src, 5)

/obj/item/storage/backpack/duffel/syndie/surgery_fake //for maint spawns
	name = "surgery duffelbag"
	desc = "Подозрительная спортивная сумка для хирургических инструментов."
	icon_state = "duffel-syndimed"
	item_state = "duffel-syndimed"

/obj/item/storage/backpack/duffel/syndie/surgery_fake/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/syndie/surgery_fake::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка для хирургических инструментов",
		GENITIVE = "спортивной сумки для хирургических инструментов",
		DATIVE = "спортивной сумке для хирургических инструментов",
		ACCUSATIVE = "спортивную сумку для хирургических инструментов",
		INSTRUMENTAL = "спортивной сумкой для хирургических инструментов",
		PREPOSITIONAL = "спортивной сумке для хирургических инструментов",
	)

/obj/item/storage/backpack/duffel/syndie/surgery_fake/populate_contents()
	new /obj/item/scalpel(src)
	new /obj/item/hemostat(src)
	new /obj/item/retractor(src)
	new /obj/item/cautery(src)
	new /obj/item/bonegel(src)
	new /obj/item/bonesetter(src)
	new /obj/item/FixOVein(src)
	if(prob(50))
		new /obj/item/circular_saw(src)
		new /obj/item/surgicaldrill(src)

/obj/item/storage/backpack/duffel/syndie/bow/populate_contents()
	new /obj/item/gun/projectile/bow/tactical(src)
	new /obj/item/storage/backpack/quiver/modern/full(src)
	new /obj/item/storage/backpack/quiver/modern/full(src)

/obj/item/storage/backpack/duffel/captain
	name = "captain's duffelbag"
	desc = "Спортивная сумка, рассчитанная на большое количество презервативов."
	icon_state = "duffel-captain"
	item_state = "duffel-captain"
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/duffel/captain/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/captain::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка капитана",
		GENITIVE = "спортивной сумки капитана",
		DATIVE = "спортивной сумке капитана",
		ACCUSATIVE = "спортивную сумку капитана",
		INSTRUMENTAL = "спортивной сумкой капитана",
		PREPOSITIONAL = "спортивной сумке капитана",
	)

/obj/item/storage/backpack/duffel/security
	name = "security duffelbag"
	desc = "Спортивная сумка из особо прочной ткани."
	icon_state = "duffel-security"
	item_state = "duffel-security"

/obj/item/storage/backpack/duffel/security/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/security::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка службы безопасности",
		GENITIVE = "спортивной сумки службы безопасности",
		DATIVE = "спортивной сумке службы безопасности",
		ACCUSATIVE = "спортивную сумку службы безопасности",
		INSTRUMENTAL = "спортивной сумкой службы безопасности",
		PREPOSITIONAL = "спортивной сумке службы безопасности",
	)

/obj/item/storage/backpack/duffel/security/blob
	name = "Level 5 Biohazard Emergency kit"
	gender = MALE

/obj/item/storage/backpack/duffel/security/blob/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/security/blob::name)
		return ..()
	return alist(
		NOMINATIVE = "набор биологической защиты пятого уровня",
		GENITIVE = "набора биологической защиты пятого уровня",
		DATIVE = "набору биологической защиты пятого уровня",
		ACCUSATIVE = "набор биологической защиты пятого уровня",
		INSTRUMENTAL = "набором биологической защиты пятого уровня",
		PREPOSITIONAL = "наборе биологической защиты пятого уровня",
	)

/obj/item/storage/backpack/duffel/security/blob/populate_contents()
	new /obj/item/gun/energy/xray (src)
	new /obj/item/weldingtool/largetank (src)
	new /obj/item/clothing/glasses/sunglasses (src)
	new /obj/item/clothing/ears/earmuffs (src)
	new /obj/item/storage/box/flashbangs (src)

/obj/item/storage/backpack/duffel/security/spiders
	name = "Level 3 Biohazard Emergency kit"
	gender = MALE

/obj/item/storage/backpack/duffel/security/spiders/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/security/spiders::name)
		return ..()
	return alist(
		NOMINATIVE = "набор биологической защиты третьего уровня",
		GENITIVE = "набора биологической защиты третьего уровня",
		DATIVE = "набору биологической защиты третьего уровня",
		ACCUSATIVE = "набор биологической защиты третьего уровня",
		INSTRUMENTAL = "набором биологической защиты третьего уровня",
		PREPOSITIONAL = "наборе биологической защиты третьего уровня",
	)

/obj/item/storage/backpack/duffel/security/spiders/populate_contents()
	new /obj/item/gun/projectile/shotgun/automatic/combat (src)
	new /obj/item/ammo_box/shotgun/dragonsbreath (src)
	new /obj/item/ammo_box/shotgun/dragonsbreath (src)
	new /obj/item/clothing/mask/gas/sechailer/swat (src)
	new /obj/item/clothing/suit/armor/heavy (src)
	new /obj/item/clothing/gloves/combat (src)
	new /obj/item/clothing/shoes/combat/swat (src)
	new /obj/item/grenade/gas/plasma (src)
	new /obj/item/grenade/gas/plasma (src)
	new /obj/item/grenade/gas/plasma (src)

/obj/item/storage/backpack/duffel/security/riot
	name = "Riot Supply Kit"
	gender = MALE

/obj/item/storage/backpack/duffel/security/riot/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/security/riot::name)
		return ..()
	return alist(
		NOMINATIVE = "набор снаряжения против беспорядков",
		GENITIVE = "набора снаряжения против беспорядков",
		DATIVE = "набору снаряжения против беспорядков",
		ACCUSATIVE = "набор снаряжения против беспорядков",
		INSTRUMENTAL = "набором снаряжения против беспорядков",
		PREPOSITIONAL = "наборе снаряжения против беспорядков",
	)

/obj/item/storage/backpack/duffel/security/riot/populate_contents()
	new /obj/item/clothing/head/helmet/riot (src)
	new /obj/item/clothing/suit/armor/riot (src)
	new /obj/item/clothing/gloves/combat/riot (src)
	new /obj/item/clothing/shoes/combat/riot (src)
	new /obj/item/melee/baton (src)
	new /obj/item/shield/riot/tele (src)
	new /obj/item/gun/energy/gun/pdw9 (src)
	new /obj/item/grenade/flashbang (src)
	new /obj/item/grenade/flashbang (src)
	new /obj/item/storage/box/zipties (src)
	new /obj/item/storage/box/bola (src)

/obj/item/storage/backpack/duffel/security/riot_armory
	name = "Riot Armor Kit"
	gender = MALE

/obj/item/storage/backpack/duffel/security/riot_armory/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/security/riot_armory::name)
		return ..()
	return alist(
		NOMINATIVE = "набор защитной экипировки против беспорядков",
		GENITIVE = "набора защитной экипировки против беспорядков",
		DATIVE = "набору защитной экипировки против беспорядков",
		ACCUSATIVE = "набор защитной экипировки против беспорядков",
		INSTRUMENTAL = "набором защитной экипировки против беспорядков",
		PREPOSITIONAL = "наборе защитной экипировки против беспорядков",
	)

/obj/item/storage/backpack/duffel/security/riot_armory/populate_contents()
	new /obj/item/clothing/head/helmet/riot (src)
	new /obj/item/clothing/suit/armor/riot (src)
	new /obj/item/clothing/gloves/combat/riot (src)
	new /obj/item/clothing/shoes/combat/riot (src)

/obj/item/storage/backpack/duffel/security/bulletproof_armory
	name = "Bulletproof Armor Kit"
	gender = MALE

/obj/item/storage/backpack/duffel/security/bulletproof_armory/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/security/bulletproof_armory::name)
		return ..()
	return alist(
		NOMINATIVE = "набор пулестойкой экипировки",
		GENITIVE = "набора пулестойкой экипировки",
		DATIVE = "набору пулестойкой экипировки",
		ACCUSATIVE = "набор пулестойкой экипировки",
		INSTRUMENTAL = "набором пулестойкой экипировки",
		PREPOSITIONAL = "наборе пулестойкой экипировки",
	)

/obj/item/storage/backpack/duffel/security/bulletproof_armory/populate_contents()
	new /obj/item/clothing/head/helmet/alt (src)
	new /obj/item/clothing/suit/armor/bulletproof (src)
	new /obj/item/clothing/gloves/color/black/ballistic (src)
	new /obj/item/clothing/shoes/jackboots/armored (src)

/obj/item/storage/backpack/duffel/security/war
	name = "Wartime Emergency Kit"
	gender = MALE

/obj/item/storage/backpack/duffel/security/war/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/security/war::name)
		return ..()
	return alist(
		NOMINATIVE = "набор военного времени",
		GENITIVE = "набора военного времени",
		DATIVE = "набору военного времени",
		ACCUSATIVE = "набор военного времени",
		INSTRUMENTAL = "набором военного времени",
		PREPOSITIONAL = "наборе военного времени",
	)

/obj/item/storage/backpack/duffel/security/war/populate_contents()
	new /obj/item/gun/projectile/automatic/arg (src)
	new /obj/item/ammo_box/magazine/m556 (src)
	new /obj/item/ammo_box/magazine/m556 (src)
	new /obj/item/clothing/mask/gas/sechailer/swat (src)
	new /obj/item/clothing/suit/armor/heavy (src)
	new /obj/item/clothing/gloves/combat (src)
	new /obj/item/clothing/shoes/combat/swat (src)
	new /obj/item/grenade/frag (src)

/obj/item/storage/backpack/duffel/virology
	name = "virology duffelbag"
	desc = "Белая сумка для хранения биологически опасных материалов."
	icon_state = "duffel-viro"
	item_state = "duffel-viro"

/obj/item/storage/backpack/duffel/virology/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/virology::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка вирусолога",
		GENITIVE = "спортивной сумки вирусолога",
		DATIVE = "спортивной сумке вирусолога",
		ACCUSATIVE = "спортивную сумку вирусолога",
		INSTRUMENTAL = "спортивной сумкой вирусолога",
		PREPOSITIONAL = "спортивной сумке вирусолога",
	)

/obj/item/storage/backpack/duffel/science
	name = "scientist duffelbag"
	desc = "Сумка для хранения тайн космоса."
	icon_state = "duffel-toxins"
	item_state = "duffel-toxins"

/obj/item/storage/backpack/duffel/science/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/science::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка учёного",
		GENITIVE = "спортивной сумки учёного",
		DATIVE = "спортивной сумке учёного",
		ACCUSATIVE = "спортивную сумку учёного",
		INSTRUMENTAL = "спортивной сумкой учёного",
		PREPOSITIONAL = "спортивной сумке учёного",
	)

/obj/item/storage/backpack/duffel/genetics
	name = "geneticist duffelbag"
	desc = "Сумка для переноски верещащих обезьян."
	icon_state = "duffel-gene"
	item_state = "duffel-gene"

/obj/item/storage/backpack/duffel/genetics/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/genetics::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка генетика",
		GENITIVE = "спортивной сумки генетика",
		DATIVE = "спортивной сумке генетика",
		ACCUSATIVE = "спортивную сумку генетика",
		INSTRUMENTAL = "спортивной сумкой генетика",
		PREPOSITIONAL = "спортивной сумке генетика",
	)

/obj/item/storage/backpack/duffel/chemistry
	name = "chemist duffelbag"
	desc = "Сумка для хранения едких веществ."
	icon_state = "duffel-chemistry"
	item_state = "duffel-chemistry"

/obj/item/storage/backpack/duffel/chemistry/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/chemistry::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка химика",
		GENITIVE = "спортивной сумки химика",
		DATIVE = "спортивной сумке химика",
		ACCUSATIVE = "спортивную сумку химика",
		INSTRUMENTAL = "спортивной сумкой химика",
		PREPOSITIONAL = "спортивной сумке химика",
	)

/obj/item/storage/backpack/duffel/medical
	name = "medical duffelbag"
	desc = "Сумка для хранения лекарств."
	icon_state = "duffel-med"
	item_state = "duffel-med"

/obj/item/storage/backpack/duffel/medical/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/medical::name)
		return ..()
	return alist(
		NOMINATIVE = "медицинская спортивная сумка",
		GENITIVE = "медицинской спортивной сумки",
		DATIVE = "медицинской спортивной сумке",
		ACCUSATIVE = "медицинскую спортивную сумку",
		INSTRUMENTAL = "медицинской спортивной сумкой",
		PREPOSITIONAL = "медицинской спортивной сумке",
	)

/obj/item/storage/backpack/duffel/engineering
	name = "industrial duffelbag"
	desc = "Сумка для хранения инструментов."
	icon_state = "duffel-eng"
	item_state = "duffel-eng"
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/duffel/engineering/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/engineering::name)
		return ..()
	return alist(
		NOMINATIVE = "промышленная спортивная сумка",
		GENITIVE = "промышленной спортивной сумки",
		DATIVE = "промышленной спортивной сумке",
		ACCUSATIVE = "промышленную спортивную сумку",
		INSTRUMENTAL = "промышленной спортивной сумкой",
		PREPOSITIONAL = "промышленной спортивной сумке",
	)

/obj/item/storage/backpack/duffel/engineering/building_event
	name = "Event Building kit"
	gender = MALE

/obj/item/storage/backpack/duffel/engineering/building_event/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/engineering/building_event::name)
		return ..()
	return alist(
		NOMINATIVE = "набор для строительства на мероприятиях",
		GENITIVE = "набора для строительства на мероприятиях",
		DATIVE = "набору для строительства на мероприятиях",
		ACCUSATIVE = "набор для строительства на мероприятиях",
		INSTRUMENTAL = "набором для строительства на мероприятиях",
		PREPOSITIONAL = "наборе для строительства на мероприятиях",
	)

/obj/item/storage/backpack/duffel/engineering/building_event/populate_contents()
	new /obj/item/clothing/glasses/meson/sunglasses (src)
	new /obj/item/clothing/gloves/color/yellow (src)
	new /obj/item/storage/belt/utility/chief/full (src)
	new /obj/item/rcd/preloaded (src)
	new /obj/item/rcd_ammo/large (src)
	new /obj/item/rcd_ammo/large (src)

/obj/item/storage/backpack/duffel/atmos
	name = "atmospherics duffelbag"
	desc = "Сумка для инструментов, специально предназначенная для атмосферных техников."
	icon_state = "duffel-atmos"
	item_state = "duffel-atmos"
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/duffel/atmos/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/atmos::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка атмосферного техника",
		GENITIVE = "спортивной сумки атмосферного техника",
		DATIVE = "спортивной сумке атмосферного техника",
		ACCUSATIVE = "спортивную сумку атмосферного техника",
		INSTRUMENTAL = "спортивной сумкой атмосферного техника",
		PREPOSITIONAL = "спортивной сумке атмосферного техника",
	)

/obj/item/storage/backpack/duffel/hydro
	name = "hydroponics duffelbag"
	desc = "Вместительная спортивная сумка для семян и образцов живой природы."
	icon_state = "duffel-hydro"
	item_state = "duffel-hydro"

/obj/item/storage/backpack/duffel/hydro/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/hydro::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка ботаника",
		GENITIVE = "спортивной сумки ботаника",
		DATIVE = "спортивной сумке ботаника",
		ACCUSATIVE = "спортивную сумку ботаника",
		INSTRUMENTAL = "спортивной сумкой ботаника",
		PREPOSITIONAL = "спортивной сумке ботаника",
	)

/obj/item/storage/backpack/duffel/hydro/weed
	name = "Space Weed Emergency kit"
	gender = MALE

/obj/item/storage/backpack/duffel/hydro/weed/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/hydro/weed::name)
		return ..()
	return alist(
		NOMINATIVE = "набор на случай космической конопли",
		GENITIVE = "набора на случай космической конопли",
		DATIVE = "набору на случай космической конопли",
		ACCUSATIVE = "набор на случай космической конопли",
		INSTRUMENTAL = "набором на случай космической конопли",
		PREPOSITIONAL = "наборе на случай космической конопли",
	)

/obj/item/storage/backpack/duffel/hydro/weed/populate_contents()
	new /obj/item/clothing/mask/gas (src)
	new /obj/item/scythe/tele (src)
	new /obj/item/grenade/chem_grenade/antiweed (src)
	new /obj/item/grenade/chem_grenade/antiweed (src)
	new /obj/item/grenade/chem_grenade/antiweed (src)

/obj/item/storage/backpack/duffel/clown
	name = "smiles von wiggleton"
	desc = "Вместительная спортивная сумка для бананов и велосипедных клаксонов."
	icon_state = "duffel-clown"
	item_state = "duffel-clown"

/obj/item/storage/backpack/duffel/clown/get_ru_names()
	return alist(
		NOMINATIVE = "сумка \"Улыбс фон Вигглтон\"",
		GENITIVE = "сумки \"Улыбс фон Вигглтон\"",
		DATIVE = "сумке \"Улыбс фон Вигглтон\"",
		ACCUSATIVE = "сумку \"Улыбс фон Вигглтон\"",
		INSTRUMENTAL = "сумкой \"Улыбс фон Вигглтон\"",
		PREPOSITIONAL = "сумке \"Улыбс фон Вигглтон\"",
	)

/obj/item/storage/backpack/duffel/blueshield
	name = "blueshield duffelbag"
	desc = "Прочная сумка, выдаваемая лучшим сотрудникам \"Нанотрейзен\"."
	icon_state = "duffel-blueshield"
	item_state = "duffel-blueshield"

/obj/item/storage/backpack/duffel/blueshield/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/blueshield::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка офицера \"Синий Щит\"",
		GENITIVE = "спортивной сумки офицера \"Синий Щит\"",
		DATIVE = "спортивной сумке офицера \"Синий Щит\"",
		ACCUSATIVE = "спортивную сумку офицера \"Синий Щит\"",
		INSTRUMENTAL = "спортивной сумкой офицера \"Синий Щит\"",
		PREPOSITIONAL = "спортивной сумке офицера \"Синий Щит\"",
	)

//ERT backpacks.
/obj/item/storage/backpack/ert
	name = "emergency response team backpack"
	desc = "Вместительный рюкзак со многими карманами. Выдаётся членам отряда быстрого реагирования \"Нанотрейзен\"."
	icon_state = "ert_commander"
	max_combined_w_class = 30
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/ert/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/ert::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак ОБР",
		GENITIVE = "рюкзака ОБР",
		DATIVE = "рюкзаку ОБР",
		ACCUSATIVE = "рюкзак ОБР",
		INSTRUMENTAL = "рюкзаком ОБР",
		PREPOSITIONAL = "рюкзаке ОБР",
	)

//Commander
/obj/item/storage/backpack/ert/commander
	name = "emergency response team commander backpack"
	desc = "Вместительный рюкзак с множеством карманов, предназначенный для командира ОБР."

/obj/item/storage/backpack/ert/commander/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/ert/commander::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак командира ОБР",
		GENITIVE = "рюкзака командира ОБР",
		DATIVE = "рюкзаку командира ОБР",
		ACCUSATIVE = "рюкзак командира ОБР",
		INSTRUMENTAL = "рюкзаком командира ОБР",
		PREPOSITIONAL = "рюкзаке командира ОБР",
	)

//Security
/obj/item/storage/backpack/ert/security
	name = "emergency response team security backpack"
	desc = "Вместительный рюкзак с множеством карманов, предназначенный для офицера ОБР."
	icon_state = "ert_security"

/obj/item/storage/backpack/ert/security/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/ert/security::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак офицера ОБР",
		GENITIVE = "рюкзака офицера ОБР",
		DATIVE = "рюкзаку офицера ОБР",
		ACCUSATIVE = "рюкзак офицера ОБР",
		INSTRUMENTAL = "рюкзаком офицера ОБР",
		PREPOSITIONAL = "рюкзаке офицера ОБР",
	)

//Engineering
/obj/item/storage/backpack/ert/engineer
	name = "emergency response team engineer backpack"
	desc = "Вместительный рюкзак с множеством карманов, предназначенный для инженера ОБР."
	icon_state = "ert_engineering"

/obj/item/storage/backpack/ert/engineer/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/ert/engineer::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак инженера ОБР",
		GENITIVE = "рюкзака инженера ОБР",
		DATIVE = "рюкзаку инженера ОБР",
		ACCUSATIVE = "рюкзак инженера ОБР",
		INSTRUMENTAL = "рюкзаком инженера ОБР",
		PREPOSITIONAL = "рюкзаке инженера ОБР",
	)

//Medical
/obj/item/storage/backpack/ert/medical
	name = "emergency response team medical backpack"
	desc = "Вместительный рюкзак с множеством карманов, предназначенный для медика ОБР."
	icon_state = "ert_medical"

/obj/item/storage/backpack/ert/medical/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/ert/medical::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак медика ОБР",
		GENITIVE = "рюкзака медика ОБР",
		DATIVE = "рюкзаку медика ОБР",
		ACCUSATIVE = "рюкзак медика ОБР",
		INSTRUMENTAL = "рюкзаком медика ОБР",
		PREPOSITIONAL = "рюкзаке медика ОБР",
	)

//Janitorial
/obj/item/storage/backpack/ert/janitor
	name = "emergency response team janitor backpack"
	desc = "Вместительный рюкзак с множеством карманов. Выдаётся уборщикам отряда быстрого реагирования \"Нанотрейзен\"."
	icon_state = "ert_janitor"

/obj/item/storage/backpack/ert/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "рюкзак уборщика ОБР",
		GENITIVE = "рюкзака уборщика ОБР",
		DATIVE = "рюкзаку уборщика ОБР",
		ACCUSATIVE = "рюкзак уборщика ОБР",
		INSTRUMENTAL = "рюкзаком уборщика ОБР",
		PREPOSITIONAL = "рюкзаке уборщика ОБР",
	)

//Solgov
/obj/item/storage/backpack/ert/solgov
	name = "TSF marine backpack"
	desc = "Вместительный рюкзак с множеством карманов, выдаваемый морпехам Транссолярной федерации."
	icon_state = "ert_solgov"

/obj/item/storage/backpack/ert/solgov/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/ert/solgov::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак морпеха ТСФ",
		GENITIVE = "рюкзака морпеха ТСФ",
		DATIVE = "рюкзаку морпеха ТСФ",
		ACCUSATIVE = "рюкзак морпеха ТСФ",
		INSTRUMENTAL = "рюкзаком морпеха ТСФ",
		PREPOSITIONAL = "рюкзаке морпеха ТСФ",
	)

/obj/item/storage/backpack/guitarbag
	name = "Guitar bag"
	gender = FEMALE
	desc = "Сумка для удобной переноски любимой гитары."
	icon_state = "guitarbag"
	item_state = "guitarbag"
	resistance_flags = FLAMMABLE
	max_w_class = WEIGHT_CLASS_BULKY
	min_w_class = WEIGHT_CLASS_NORMAL
	max_combined_w_class = 4
	storage_slots = 1
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/back.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/back.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/back.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/back.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/back.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/back.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/back.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/back.dmi',
	)
	can_hold = list(/obj/item/instrument, /obj/item/gun)
	cant_hold = list(/obj/item/instrument/accordion, /obj/item/instrument/harmonica)

/obj/item/storage/backpack/guitarbag/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/guitarbag::name)
		return ..()
	return alist(
		NOMINATIVE = "сумка для гитары",
		GENITIVE = "сумки для гитары",
		DATIVE = "сумке для гитары",
		ACCUSATIVE = "сумку для гитары",
		INSTRUMENTAL = "сумкой для гитары",
		PREPOSITIONAL = "сумке для гитары",
	)

/obj/item/storage/backpack/guitarbag/handle_item_insertion(obj/item/W, prevent_warning)
	if(!..())
		return
	playsound(src, 'sound/items/zip.ogg', 20)

/obj/item/storage/backpack/guitarbag/remove_from_storage(obj/item/W, atom/new_location)
	if(!..())
		return
	playsound(src, 'sound/items/zip.ogg', 20)

/obj/item/storage/backpack/guitarbag/with_guitar/populate_contents()
	new /obj/item/instrument/guitar(src)

/obj/item/storage/backpack/detective
	name = "forensic backpack"
	desc = "Для тех, кто в глубине души считает себя прирождённым детективом."
	icon_state = "backpack_detective"
	item_state = "backpack_detective"

/obj/item/storage/backpack/detective/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/detective::name)
		return ..()
	return alist(
		NOMINATIVE = "рюкзак детектива",
		GENITIVE = "рюкзака детектива",
		DATIVE = "рюкзаку детектива",
		ACCUSATIVE = "рюкзак детектива",
		INSTRUMENTAL = "рюкзаком детектива",
		PREPOSITIONAL = "рюкзаке детектива",
	)

/obj/item/storage/backpack/duffel/detective
	name = "forensic duffelbag"
	desc = "Для тех, кто в глубине души считает себя прирождённым детективом."
	icon_state = "duffel_detective"
	item_state = "duffel_detective"

/obj/item/storage/backpack/duffel/detective/get_ru_names()
	if(initial(name) != /obj/item/storage/backpack/duffel/detective::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивная сумка детектива",
		GENITIVE = "спортивной сумки детектива",
		DATIVE = "спортивной сумке детектива",
		ACCUSATIVE = "спортивную сумку детектива",
		INSTRUMENTAL = "спортивной сумкой детектива",
		PREPOSITIONAL = "спортивной сумке детектива",
	)

/// Preserves a renamed backpack instance when no instance-specific case forms are available.
/obj/item/storage/backpack/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()
