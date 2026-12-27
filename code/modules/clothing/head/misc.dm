

/obj/item/clothing/head/centhat
	name = "CentComm. hat"
	gender = FEMALE
	icon_state = "centcom"
	desc = "Хорошо быть императором."
	item_state = "centhat"
	armor = list(MELEE = 30, BULLET = 15, LASER = 30, ENERGY = 10, BOMB = 25, BIO = 0, FIRE = 50, ACID = 50)
	strip_delay = 80

/obj/item/clothing/head/centhat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/centhat::name)
		return alist()
	return alist(
		NOMINATIVE = "фуражка Центрального командования",
		GENITIVE = "фуражки Центрального командования",
		DATIVE = "фуражке Центрального командования",
		ACCUSATIVE = "фуражку Центрального командования",
		INSTRUMENTAL = "фуражкой Центрального командования",
		PREPOSITIONAL = "фуражке Центрального командования",
	)

/obj/item/clothing/head/hairflower
	name = "hair flower pin"
	gender = FEMALE
	icon_state = "hairflower"
	desc = "Приятно пахнет."
	item_state = "hairflower"

/obj/item/clothing/head/hairflower/get_ru_names()
	return alist(
		NOMINATIVE = "заколка с цветком",
		GENITIVE = "заколки с цветком",
		DATIVE = "заколке с цветком",
		ACCUSATIVE = "заколку с цветком",
		INSTRUMENTAL = "заколкой с цветком",
		PREPOSITIONAL = "заколке с цветком",
	)

/obj/item/clothing/head/powdered_wig
	name = "powdered wig"
	desc = "Парик, посыпанный пудрой."
	icon_state = "pwig"
	item_state = "pwig"

/// Keeps the mapped Supreme Judge wig name rather than the standard powdered wig name.
/obj/item/clothing/head/powdered_wig/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/head/powdered_wig/get_ru_names()
	return alist(
		NOMINATIVE = "напудренный парик",
		GENITIVE = "напудренного парика",
		DATIVE = "напудренному парику",
		ACCUSATIVE = "напудренный парик",
		INSTRUMENTAL = "напудренным париком",
		PREPOSITIONAL = "напудренном парике",
	)

/obj/item/clothing/head/justice_wig
	name = "Justice wig"
	desc = "Нарядный напудренный парик для служителей закона. Выглядит колючим."
	icon_state = "jwig"
	item_state = "jwig"

/obj/item/clothing/head/justice_wig/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/justice_wig::name)
		return alist()
	return alist(
		NOMINATIVE = "судейский парик",
		GENITIVE = "судейского парика",
		DATIVE = "судейскому парику",
		ACCUSATIVE = "судейский парик",
		INSTRUMENTAL = "судейским париком",
		PREPOSITIONAL = "судейском парике",
	)

/obj/item/clothing/head/beret/blue
	icon_state = "beret_blue"

/obj/item/clothing/head/beret/black
	icon_state = "beret_black"

/obj/item/clothing/head/beret/purple_normal
	icon_state = "beret_purple_normal"

/obj/item/clothing/head/that
	name = "top-hat"
	desc = "Высокая строгая шляпа в старомодном стиле."
	icon_state = "tophat"
	item_state = "that"
	dog_fashion = /datum/dog_fashion/head

/obj/item/clothing/head/that/get_ru_names()
	return alist(
		NOMINATIVE = "цилиндр",
		GENITIVE = "цилиндра",
		DATIVE = "цилиндру",
		ACCUSATIVE = "цилиндр",
		INSTRUMENTAL = "цилиндром",
		PREPOSITIONAL = "цилиндре",
	)

/obj/item/clothing/head/redcoat
	name = "redcoat's hat"
	gender = FEMALE
	icon_state = "redcoat"
	desc = "<i>Похоже, он красноголовый.</i>"

/obj/item/clothing/head/redcoat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/redcoat::name)
		return alist()
	return alist(
		NOMINATIVE = "шляпа красномундирника",
		GENITIVE = "шляпы красномундирника",
		DATIVE = "шляпе красномундирника",
		ACCUSATIVE = "шляпу красномундирника",
		INSTRUMENTAL = "шляпой красномундирника",
		PREPOSITIONAL = "шляпе красномундирника",
	)

/obj/item/clothing/head/mailman
	name = "mailman's hat"
	gender = FEMALE
	icon_state = "mailman"
	desc = "Головной убор почтовой службы \"Точно в срок\"."

/obj/item/clothing/head/mailman/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/mailman::name)
		return alist()
	return alist(
		NOMINATIVE = "фуражка почтальона",
		GENITIVE = "фуражки почтальона",
		DATIVE = "фуражке почтальона",
		ACCUSATIVE = "фуражку почтальона",
		INSTRUMENTAL = "фуражкой почтальона",
		PREPOSITIONAL = "фуражке почтальона",
	)

/obj/item/clothing/head/plaguedoctorhat
	name = "plague doctor's hat"
	gender = FEMALE
	desc = "Когда-то такие шляпы носили чумные доктора. Сейчас они практически бесполезны."
	icon_state = "plaguedoctor"
	permeability_coefficient = 0.01

/obj/item/clothing/head/plaguedoctorhat/get_ru_names()
	return alist(
		NOMINATIVE = "шляпа чумного доктора",
		GENITIVE = "шляпы чумного доктора",
		DATIVE = "шляпе чумного доктора",
		ACCUSATIVE = "шляпу чумного доктора",
		INSTRUMENTAL = "шляпой чумного доктора",
		PREPOSITIONAL = "шляпе чумного доктора",
	)

/obj/item/clothing/head/hasturhood
	name = "hastur's hood"
	desc = "Невыразимо стильно."
	icon_state = "hasturhood"
	flags_inv = HIDEHAIR
	flags_cover = HEADCOVERSEYES

/obj/item/clothing/head/hasturhood/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/hasturhood::name)
		return alist()
	return alist(
		NOMINATIVE = "капюшон Хастура",
		GENITIVE = "капюшона Хастура",
		DATIVE = "капюшону Хастура",
		ACCUSATIVE = "капюшон Хастура",
		INSTRUMENTAL = "капюшоном Хастура",
		PREPOSITIONAL = "капюшоне Хастура",
	)

/obj/item/clothing/head/nursehat
	name = "nurse's hat"
	desc = "Позволяет быстро распознать обученного медицинского работника."
	icon_state = "nursehat"
	dog_fashion = /datum/dog_fashion/head/nurse

/obj/item/clothing/head/nursehat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/nursehat::name)
		return alist()
	return alist(
		NOMINATIVE = "чепчик медсестры",
		GENITIVE = "чепчика медсестры",
		DATIVE = "чепчику медсестры",
		ACCUSATIVE = "чепчик медсестры",
		INSTRUMENTAL = "чепчиком медсестры",
		PREPOSITIONAL = "чепчике медсестры",
	)

/obj/item/clothing/head/syndicatefake
	name = "black and red space-helmet replica"
	gender = FEMALE
	icon_state = "syndicate-helm-black-red"
	item_state = "syndicate-helm-black-red"
	desc = "Пластиковая копия космического шлема агента Синдиката. Вы будете выглядеть почти как настоящий кровожадный агент! Это игрушка, а не снаряжение для космоса."
	clothing_flags = parent_type::clothing_flags|STACKABLE_HELMET_EXEMPT
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME|HIDEHAIR
	undyeable = TRUE
	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/syndicatefake/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/syndicatefake::name)
		return alist()
	return alist(
		NOMINATIVE = "копия чёрно-красного космического шлема",
		GENITIVE = "копии чёрно-красного космического шлема",
		DATIVE = "копии чёрно-красного космического шлема",
		ACCUSATIVE = "копию чёрно-красного космического шлема",
		INSTRUMENTAL = "копией чёрно-красного космического шлема",
		PREPOSITIONAL = "копии чёрно-красного космического шлема",
	)

/obj/item/clothing/head/cueball
	name = "cueball helmet"
	desc = "Большой белый шар без каких-либо деталей, надеваемый на голову. Как сквозь него вообще можно видеть?"
	icon_state = "cueball"
	item_state = "cueball"
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME|HIDEHAIR
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH

	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/cueball/get_ru_names()
	return alist(
		NOMINATIVE = "шлем в виде белого шара",
		GENITIVE = "шлема в виде белого шара",
		DATIVE = "шлему в виде белого шара",
		ACCUSATIVE = "шлем в виде белого шара",
		INSTRUMENTAL = "шлемом в виде белого шара",
		PREPOSITIONAL = "шлеме в виде белого шара",
	)

/obj/item/clothing/head/snowman
	name = "snowman head"
	gender = FEMALE
	desc = "Шар из белого пенопласта. Как празднично!"
	icon_state = "snowman_h"
	item_state = "snowman_h"
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME|HIDEHAIR
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/snowman/get_ru_names()
	return alist(
		NOMINATIVE = "голова снеговика",
		GENITIVE = "головы снеговика",
		DATIVE = "голове снеговика",
		ACCUSATIVE = "голову снеговика",
		INSTRUMENTAL = "головой снеговика",
		PREPOSITIONAL = "голове снеговика",
	)

/obj/item/clothing/head/greenbandana
	name = "green bandana"
	gender = FEMALE
	desc = "Зелёная бандана с тонкой нанотехнологической подкладкой."
	icon_state = "greenbandana"
	item_state = "greenbandana"

/obj/item/clothing/head/greenbandana/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/greenbandana::name)
		return alist()
	return alist(
		NOMINATIVE = "зелёная бандана",
		GENITIVE = "зелёной банданы",
		DATIVE = "зелёной бандане",
		ACCUSATIVE = "зелёную бандану",
		INSTRUMENTAL = "зелёной банданой",
		PREPOSITIONAL = "зелёной бандане",
	)

/obj/item/clothing/head/justice
	name = "justice hat"
	gender = FEMALE
	desc = "Боритесь за справедливость!"
	icon_state = "justicered"
	item_state = "justicered"
	flags_inv = HIDEHAIR
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH

/obj/item/clothing/head/justice/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/justice::name)
		return alist()
	return alist(
		NOMINATIVE = "шляпа правосудия",
		GENITIVE = "шляпы правосудия",
		DATIVE = "шляпе правосудия",
		ACCUSATIVE = "шляпу правосудия",
		INSTRUMENTAL = "шляпой правосудия",
		PREPOSITIONAL = "шляпе правосудия",
	)

/obj/item/clothing/head/justice/blue
	icon_state = "justiceblue"
	item_state = "justiceblue"

/obj/item/clothing/head/justice/yellow
	icon_state = "justiceyellow"
	item_state = "justiceyellow"

/obj/item/clothing/head/justice/green
	icon_state = "justicegreen"
	item_state = "justicegreen"

/obj/item/clothing/head/justice/pink
	icon_state = "justicepink"
	item_state = "justicepink"

/obj/item/clothing/head/rabbitears
	name = "rabbit ears"
	gender = PLURAL
	desc = "В них Вы выглядите несерьёзным созданием, но очарования Вам не занимать."
	icon_state = "bunny"
	dog_fashion = /datum/dog_fashion/head/rabbit

/obj/item/clothing/head/rabbitears/get_ru_names()
	return alist(
		NOMINATIVE = "кроличьи ушки",
		GENITIVE = "кроличьих ушек",
		DATIVE = "кроличьим ушкам",
		ACCUSATIVE = "кроличьи ушки",
		INSTRUMENTAL = "кроличьими ушками",
		PREPOSITIONAL = "кроличьих ушках",
	)

/obj/item/clothing/head/pirate
	name = "pirate hat"
	gender = FEMALE
	desc = "Йо-хо-хо!"
	icon_state = "pirate"
	item_state = "pirate"
	dog_fashion = /datum/dog_fashion/head/pirate

/// Preserves custom pirate captain hat names used in mapped ruins.
/obj/item/clothing/head/pirate/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/head/pirate/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/pirate::name)
		return ..()
	return alist(
		NOMINATIVE = "пиратская шляпа",
		GENITIVE = "пиратской шляпы",
		DATIVE = "пиратской шляпе",
		ACCUSATIVE = "пиратскую шляпу",
		INSTRUMENTAL = "пиратской шляпой",
		PREPOSITIONAL = "пиратской шляпе",
	)

/obj/item/clothing/head/hgpiratecap
	name = "pirate hat"
	gender = FEMALE
	desc = "Йо-хо-хо!"
	icon_state = "hgpiratecap"
	item_state = "hgpiratecap"

/obj/item/clothing/head/hgpiratecap/get_ru_names()
	return alist(
		NOMINATIVE = "шляпа пиратского капитана",
		GENITIVE = "шляпы пиратского капитана",
		DATIVE = "шляпе пиратского капитана",
		ACCUSATIVE = "шляпу пиратского капитана",
		INSTRUMENTAL = "шляпой пиратского капитана",
		PREPOSITIONAL = "шляпе пиратского капитана",
	)

/obj/item/clothing/head/bandana
	name = "pirate bandana"
	gender = FEMALE
	desc = "Йо-хо-хо!"
	icon_state = "bandana"
	item_state = "bandana"

/obj/item/clothing/head/bandana/get_ru_names()
	return alist(
		NOMINATIVE = "пиратская бандана",
		GENITIVE = "пиратской банданы",
		DATIVE = "пиратской бандане",
		ACCUSATIVE = "пиратскую бандану",
		INSTRUMENTAL = "пиратской банданой",
		PREPOSITIONAL = "пиратской бандане",
	)

//stylish bs12 hats

/obj/item/clothing/head/bowlerhat
	name = "bowler hat"
	icon_state = "bowler_hat"
	item_state = "bowler_hat"
	desc = "Шляпа в стиле индустриальной эпохи."

/obj/item/clothing/head/bowlerhat/get_ru_names()
	return alist(
		NOMINATIVE = "котелок",
		GENITIVE = "котелка",
		DATIVE = "котелку",
		ACCUSATIVE = "котелок",
		INSTRUMENTAL = "котелком",
		PREPOSITIONAL = "котелке",
	)

/obj/item/clothing/head/beaverhat
	name = "beaver hat"
	gender = FEMALE
	icon_state = "beaver_hat"
	item_state = "beaver_hat"
	desc = "Как цилиндр, но из бобровой шерсти."

/obj/item/clothing/head/beaverhat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beaverhat::name)
		return alist()
	return alist(
		NOMINATIVE = "бобровая шляпа",
		GENITIVE = "бобровой шляпы",
		DATIVE = "бобровой шляпе",
		ACCUSATIVE = "бобровую шляпу",
		INSTRUMENTAL = "бобровой шляпой",
		PREPOSITIONAL = "бобровой шляпе",
	)

/obj/item/clothing/head/boaterhat
	name = "boater hat"
	gender = NEUTER
	icon_state = "boater_hat"
	item_state = "boater_hat"
	desc = "Хорошо сочетается с сельдереем."

/obj/item/clothing/head/boaterhat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/boaterhat::name)
		return alist()
	return alist(
		NOMINATIVE = "канотье",
		GENITIVE = "канотье",
		DATIVE = "канотье",
		ACCUSATIVE = "канотье",
		INSTRUMENTAL = "канотье",
		PREPOSITIONAL = "канотье",
	)

/obj/item/clothing/head/cowboyhat
	name = "cowboy hat"
	gender = FEMALE
	icon_state = "cowboyhat"
	item_state = "cowboyhat"
	desc = "Для скотовода, который живёт в каждом из нас."

/obj/item/clothing/head/cowboyhat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/cowboyhat::name)
		return alist()
	return alist(
		NOMINATIVE = "ковбойская шляпа",
		GENITIVE = "ковбойской шляпы",
		DATIVE = "ковбойской шляпе",
		ACCUSATIVE = "ковбойскую шляпу",
		INSTRUMENTAL = "ковбойской шляпой",
		PREPOSITIONAL = "ковбойской шляпе",
	)

/obj/item/clothing/head/cowboyhat/tan
	name = "tan cowboy hat"
	icon_state = "cowboyhat_tan"
	item_state = "cowboyhat_tan"
	desc = "В городе новый шериф. Передавайте виски."

/obj/item/clothing/head/cowboyhat/tan/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/cowboyhat/tan::name)
		return alist()
	return alist(
		NOMINATIVE = "бежевая ковбойская шляпа",
		GENITIVE = "бежевой ковбойской шляпы",
		DATIVE = "бежевой ковбойской шляпе",
		ACCUSATIVE = "бежевую ковбойскую шляпу",
		INSTRUMENTAL = "бежевой ковбойской шляпой",
		PREPOSITIONAL = "бежевой ковбойской шляпе",
	)

/obj/item/clothing/head/cowboyhat/black
	name = "black cowboy hat"
	icon_state = "cowboyhat_black"
	item_state = "cowboyhat_black"
	desc = "Эта станция слишком мала для нас двоих."

/obj/item/clothing/head/cowboyhat/black/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/cowboyhat/black::name)
		return alist()
	return alist(
		NOMINATIVE = "чёрная ковбойская шляпа",
		GENITIVE = "чёрной ковбойской шляпы",
		DATIVE = "чёрной ковбойской шляпе",
		ACCUSATIVE = "чёрную ковбойскую шляпу",
		INSTRUMENTAL = "чёрной ковбойской шляпой",
		PREPOSITIONAL = "чёрной ковбойской шляпе",
	)

/obj/item/clothing/head/cowboyhat/white
	name = "white cowboy hat"
	icon_state = "cowboyhat_white"
	item_state = "cowboyhat_white"
	desc = "Настоящая шляпа маршала для защиты своего ранчо. Револьвер Navy в комплект не входит."

/obj/item/clothing/head/cowboyhat/white/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/cowboyhat/white::name)
		return alist()
	return alist(
		NOMINATIVE = "белая ковбойская шляпа",
		GENITIVE = "белой ковбойской шляпы",
		DATIVE = "белой ковбойской шляпе",
		ACCUSATIVE = "белую ковбойскую шляпу",
		INSTRUMENTAL = "белой ковбойской шляпой",
		PREPOSITIONAL = "белой ковбойской шляпе",
	)

/obj/item/clothing/head/cowboyhat/pink
	name = "cowgirl hat"
	icon_state = "cowboyhat_pink"
	item_state = "cowboyhat_pink"
	desc = "Для любительниц родео, которые хотят стать настоящими ковбоями."

/obj/item/clothing/head/cowboyhat/pink/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/cowboyhat/pink::name)
		return alist()
	return alist(
		NOMINATIVE = "розовая ковбойская шляпа",
		GENITIVE = "розовой ковбойской шляпы",
		DATIVE = "розовой ковбойской шляпе",
		ACCUSATIVE = "розовую ковбойскую шляпу",
		INSTRUMENTAL = "розовой ковбойской шляпой",
		PREPOSITIONAL = "розовой ковбойской шляпе",
	)

/obj/item/clothing/head/fedora
	name = "fedora"
	gender = FEMALE
	icon_state = "fedora"
	item_state = "fedora"
	desc = "Отличная шляпа, которую портит одно Ваше присутствие поблизости."

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/fedora/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/fedora::name)
		return alist()
	return alist(
		NOMINATIVE = "федора",
		GENITIVE = "федоры",
		DATIVE = "федоре",
		ACCUSATIVE = "федору",
		INSTRUMENTAL = "федорой",
		PREPOSITIONAL = "федоре",
	)

/obj/item/clothing/head/fedora/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Поправить федору")

/obj/item/clothing/head/fedora/attack_self(mob/user)
	tip_fedora(user)

/obj/item/clothing/head/fedora/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot == ITEM_SLOT_HEAD)
		return TRUE

/obj/item/clothing/head/fedora/proc/tip_fedora(mob/user)
	user.custom_emote(EMOTE_VISIBLE, "приподнима[PLUR_ET_YUT(user)] федору.")

/obj/item/clothing/head/fez
	name = "fez"
	gender = FEMALE
	icon_state = "fez"
	item_state = "fez"
	desc = "Наденьте на обезьянку и заработайте кучу денег."

/obj/item/clothing/head/fez/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/fez::name)
		return alist()
	return alist(
		NOMINATIVE = "феска",
		GENITIVE = "фески",
		DATIVE = "феске",
		ACCUSATIVE = "феску",
		INSTRUMENTAL = "феской",
		PREPOSITIONAL = "феске",
	)

//end bs12 hats

/obj/item/clothing/head/witchwig
	name = "witch costume wig"
	desc = "Хи-хи-хи-хи-и-и!"
	icon_state = "witch"
	item_state = "witch"
	flags_inv = HIDEHAIR

/obj/item/clothing/head/witchwig/get_ru_names()
	return alist(
		NOMINATIVE = "парик ведьмы",
		GENITIVE = "парика ведьмы",
		DATIVE = "парику ведьмы",
		ACCUSATIVE = "парик ведьмы",
		INSTRUMENTAL = "париком ведьмы",
		PREPOSITIONAL = "парике ведьмы",
	)

/obj/item/clothing/head/chicken
	name = "chicken suit head"
	gender = FEMALE
	desc = "Кудах-тах-тах!"
	icon_state = "chickenhead"
	item_state = "chickensuit"
	flags_inv = HIDEHAIR
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/chicken/get_ru_names()
	return alist(
		NOMINATIVE = "маска курицы",
		GENITIVE = "маски курицы",
		DATIVE = "маске курицы",
		ACCUSATIVE = "маску курицы",
		INSTRUMENTAL = "маской курицы",
		PREPOSITIONAL = "маске курицы",
	)

/obj/item/clothing/head/corgi
	name = "corgi suit head"
	gender = FEMALE
	desc = "Гав!"
	icon_state = "corgihead"
	item_state = "chickensuit"
	flags_inv = HIDEHAIR
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES

/obj/item/clothing/head/corgi/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/corgi::name)
		return alist()
	return alist(
		NOMINATIVE = "голова костюма корги",
		GENITIVE = "головы костюма корги",
		DATIVE = "голове костюма корги",
		ACCUSATIVE = "голову костюма корги",
		INSTRUMENTAL = "головой костюма корги",
		PREPOSITIONAL = "голове костюма корги",
	)

/obj/item/clothing/head/corgi/super_hero
	name = "super-hero corgi suit head"
	desc = "Гав! Кажется, она пульсирует странной силой."

/obj/item/clothing/head/corgi/super_hero/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/corgi/super_hero::name)
		return alist()
	return alist(
		NOMINATIVE = "голова костюма корги-супергероя",
		GENITIVE = "головы костюма корги-супергероя",
		DATIVE = "голове костюма корги-супергероя",
		ACCUSATIVE = "голову костюма корги-супергероя",
		INSTRUMENTAL = "головой костюма корги-супергероя",
		PREPOSITIONAL = "голове костюма корги-супергероя",
	)

/obj/item/clothing/head/corgi/super_hero/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/head/corgi/super_hero/en
	name = "E-N suit head"
	icon_state = "enhead"

/obj/item/clothing/head/corgi/super_hero/en/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/corgi/super_hero/en::name)
		return alist()
	return alist(
		NOMINATIVE = "голова костюма E-N",
		GENITIVE = "головы костюма E-N",
		DATIVE = "голове костюма E-N",
		ACCUSATIVE = "голову костюма E-N",
		INSTRUMENTAL = "головой костюма E-N",
		PREPOSITIONAL = "голове костюма E-N",
	)

/obj/item/clothing/head/bearpelt
	name = "bear pelt hat"
	gender = FEMALE
	desc = "Пушистая."
	icon_state = "bearpelt"
	item_state = "bearpelt"
	flags_inv = HIDEHAIR

/obj/item/clothing/head/bearpelt/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/bearpelt::name)
		return alist()
	return alist(
		NOMINATIVE = "шапка из медвежьей шкуры",
		GENITIVE = "шапки из медвежьей шкуры",
		DATIVE = "шапке из медвежьей шкуры",
		ACCUSATIVE = "шапку из медвежьей шкуры",
		INSTRUMENTAL = "шапкой из медвежьей шкуры",
		PREPOSITIONAL = "шапке из медвежьей шкуры",
	)

/obj/item/clothing/head/corgipelt
	name = "corgi pelt hat"
	gender = FEMALE
	desc = "Что же я натворил..."
	icon_state = "corgipelt"
	item_state = "corgipelt"
	flags_inv = HIDEHAIR

/obj/item/clothing/head/corgipelt/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/corgipelt::name)
		return alist()
	return alist(
		NOMINATIVE = "шапка из шкуры корги",
		GENITIVE = "шапки из шкуры корги",
		DATIVE = "шапке из шкуры корги",
		ACCUSATIVE = "шапку из шкуры корги",
		INSTRUMENTAL = "шапкой из шкуры корги",
		PREPOSITIONAL = "шапке из шкуры корги",
	)

/obj/item/clothing/head/xenos
	name = "xenos helmet"
	icon_state = "xenos"
	item_state = "xenos_helm"
	desc = "Шлем из хитинового панциря пришельца."
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME|HIDEHAIR
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES

/obj/item/clothing/head/xenos/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/xenos::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем ксеноморфа",
		GENITIVE = "шлема ксеноморфа",
		DATIVE = "шлему ксеноморфа",
		ACCUSATIVE = "шлем ксеноморфа",
		INSTRUMENTAL = "шлемом ксеноморфа",
		PREPOSITIONAL = "шлеме ксеноморфа",
	)

/obj/item/clothing/head/fedora/whitefedora
	name = "white fedora"
	icon_state = "wfedora"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/fedora/whitefedora/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/fedora/whitefedora::name)
		return alist()
	return alist(
		NOMINATIVE = "белая федора",
		GENITIVE = "белой федоры",
		DATIVE = "белой федоре",
		ACCUSATIVE = "белую федору",
		INSTRUMENTAL = "белой федорой",
		PREPOSITIONAL = "белой федоре",
	)

/obj/item/clothing/head/fedora/brownfedora
	name = "brown fedora"
	icon_state = "bfedora"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/fedora/brownfedora/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/fedora/brownfedora::name)
		return alist()
	return alist(
		NOMINATIVE = "коричневая федора",
		GENITIVE = "коричневой федоры",
		DATIVE = "коричневой федоре",
		ACCUSATIVE = "коричневую федору",
		INSTRUMENTAL = "коричневой федорой",
		PREPOSITIONAL = "коричневой федоре",
	)

/obj/item/clothing/head/stalhelm
	name = "Clown Stalhelm"
	desc = "Типичный шлем клоунского солдата."
	icon_state = "stalhelm"
	item_state = "stalhelm"
	flags_inv = HIDEHEADSETS|HIDEHAIR

/obj/item/clothing/head/stalhelm/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/stalhelm::name)
		return alist()
	return alist(
		NOMINATIVE = "клоунский шлем",
		GENITIVE = "клоунского шлема",
		DATIVE = "клоунскому шлему",
		ACCUSATIVE = "клоунский шлем",
		INSTRUMENTAL = "клоунским шлемом",
		PREPOSITIONAL = "клоунском шлеме",
	)

/obj/item/clothing/head/panzer
	name = "Clown HONKMech Cap"
	gender = FEMALE
	desc = "Пилотка пилотов экзоскелета HONK."
	icon_state = "panzercap"
	item_state = "panzercap"
	flags_inv = HIDEHAIR

/obj/item/clothing/head/panzer/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/panzer::name)
		return alist()
	return alist(
		NOMINATIVE = "пилотка пилота HONK",
		GENITIVE = "пилотки пилота HONK",
		DATIVE = "пилотке пилота HONK",
		ACCUSATIVE = "пилотку пилота HONK",
		INSTRUMENTAL = "пилоткой пилота HONK",
		PREPOSITIONAL = "пилотке пилота HONK",
	)

/obj/item/clothing/head/naziofficer
	name = "Clown Officer Cap"
	gender = FEMALE
	desc = "Фуражка клоунского офицера, тревожно напоминающая головной убор смотрителя."
	icon_state = "officercap"
	item_state = "officercap"
	flags_inv = HIDEHEADSETS|HIDEHAIR

/obj/item/clothing/head/naziofficer/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/naziofficer::name)
		return alist()
	return alist(
		NOMINATIVE = "фуражка клоунского офицера",
		GENITIVE = "фуражки клоунского офицера",
		DATIVE = "фуражке клоунского офицера",
		ACCUSATIVE = "фуражку клоунского офицера",
		INSTRUMENTAL = "фуражкой клоунского офицера",
		PREPOSITIONAL = "фуражке клоунского офицера",
	)

/// Keeps the custom officer cap name placed in the Admin Zone.
/obj/item/clothing/head/naziofficer/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/head/beret/centcom/officer
	name = "officers beret"
	desc = "Чёрный берет с эмблемой сил безопасности \"Нанотрейзен\" — серебряным щитом с выгравированным мечом. Обозначает защитника интересов корпорации."
	icon_state = "beret_centcom_officer"
	armor = list(MELEE = 40, BULLET = 30, LASER = 30,ENERGY = 10, BOMB = 25, BIO = 0, FIRE = 20, ACID = 50)
	strip_delay = 60

/obj/item/clothing/head/beret/centcom/officer/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beret/centcom/officer::name)
		return alist()
	return alist(
		NOMINATIVE = "офицерский берет",
		GENITIVE = "офицерского берета",
		DATIVE = "офицерскому берету",
		ACCUSATIVE = "офицерский берет",
		INSTRUMENTAL = "офицерским беретом",
		PREPOSITIONAL = "офицерском берете",
	)

/// Preserves mapped generic beret names in the CentCom officer and captain variants.
/obj/item/clothing/head/beret/centcom/officer/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/head/beret/centcom/officer/navy
	name = "navy blue officers beret"
	desc = "Тёмно-синий берет с эмблемой сил безопасности \"Нанотрейзен\" — серебряным щитом с выгравированным мечом. Обозначает защитника интересов корпорации."
	icon_state = "beret_centcom_officer_navy"
	armor = list(MELEE = 40, BULLET = 30, LASER = 30,ENERGY = 10, BOMB = 25, BIO = 0, FIRE = 20, ACID = 50)

/obj/item/clothing/head/beret/centcom/officer/navy/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beret/centcom/officer/navy::name)
		return alist()
	return alist(
		NOMINATIVE = "тёмно-синий офицерский берет",
		GENITIVE = "тёмно-синего офицерского берета",
		DATIVE = "тёмно-синему офицерскому берету",
		ACCUSATIVE = "тёмно-синий офицерский берет",
		INSTRUMENTAL = "тёмно-синим офицерским беретом",
		PREPOSITIONAL = "тёмно-синем офицерском берете",
	)

/obj/item/clothing/head/beret/centcom/officer/sparkyninja_beret
	name = "royal marines commando beret"
	desc = "Тёмно-зелёный берет со старой эмблемой."
	icon = 'icons/obj/custom_items.dmi'
	icon_state = "sparkyninja_beret"

/obj/item/clothing/head/beret/centcom/officer/sparkyninja_beret/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beret/centcom/officer/sparkyninja_beret::name)
		return alist()
	return alist(
		NOMINATIVE = "берет королевского морского спецназа",
		GENITIVE = "берета королевского морского спецназа",
		DATIVE = "берету королевского морского спецназа",
		ACCUSATIVE = "берет королевского морского спецназа",
		INSTRUMENTAL = "беретом королевского морского спецназа",
		PREPOSITIONAL = "берете королевского морского спецназа",
	)

/obj/item/clothing/head/beret/centcom/officer/sigholt
	name = "marine lieutenant beret"
	desc = "На берете знак 417-го полка, 2-го батальона, роты \"Браво\" морской пехоты Солнечной Федерации. За ним тщательно ухаживают."
	icon_state = "beret_hos"
	item_state = "beret_hos"

/obj/item/clothing/head/beret/centcom/officer/sigholt/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beret/centcom/officer/sigholt::name)
		return alist()
	return alist(
		NOMINATIVE = "берет лейтенанта морской пехоты",
		GENITIVE = "берета лейтенанта морской пехоты",
		DATIVE = "берету лейтенанта морской пехоты",
		ACCUSATIVE = "берет лейтенанта морской пехоты",
		INSTRUMENTAL = "беретом лейтенанта морской пехоты",
		PREPOSITIONAL = "берете лейтенанта морской пехоты",
	)

/obj/item/clothing/head/beret/centcom/captain
	name = "captains beret"
	desc = "Белый берет с кобальтовым щитом и выгравированным мечом. Такие носят только командиры кораблей флота \"Нанотрейзен\"."
	icon_state = "beret_centcom_captain"

/obj/item/clothing/head/beret/centcom/captain/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beret/centcom/captain::name)
		return alist()
	return alist(
		NOMINATIVE = "берет капитана",
		GENITIVE = "берета капитана",
		DATIVE = "берету капитана",
		ACCUSATIVE = "берет капитана",
		INSTRUMENTAL = "беретом капитана",
		PREPOSITIONAL = "берете капитана",
	)

/obj/item/clothing/head/beret/centcom/captain/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/head/sombrero
	name = "sombrero"
	gender = NEUTER
	icon_state = "sombrero"
	item_state = "sombrero"
	desc = "Вы уже почти чувствуете вкус фиесты."
	dog_fashion = /datum/dog_fashion/head/sombrero

/obj/item/clothing/head/sombrero/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/sombrero::name)
		return ..()
	return alist(
		NOMINATIVE = "сомбреро",
		GENITIVE = "сомбреро",
		DATIVE = "сомбреро",
		ACCUSATIVE = "сомбреро",
		INSTRUMENTAL = "сомбреро",
		PREPOSITIONAL = "сомбреро",
	)

/obj/item/clothing/head/sombrero/green
	name = "green sombrero"
	icon_state = "greensombrero"
	item_state = "greensombrero"
	desc = "Элегантно, словно танцующий кактус."
	dog_fashion = null

/obj/item/clothing/head/sombrero/green/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/sombrero/green::name)
		return alist()
	return alist(
		NOMINATIVE = "зелёное сомбреро",
		GENITIVE = "зелёного сомбреро",
		DATIVE = "зелёному сомбреро",
		ACCUSATIVE = "зелёное сомбреро",
		INSTRUMENTAL = "зелёным сомбреро",
		PREPOSITIONAL = "зелёном сомбреро",
	)

/obj/item/clothing/head/sombrero/shamebrero
	name = "shamebrero"
	icon_state = "shamebrero"
	item_state = "shamebrero"
	desc = "Если надеть, уже не снять."
	dog_fashion = null

/obj/item/clothing/head/sombrero/shamebrero/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/sombrero/shamebrero::name)
		return alist()
	return alist(
		NOMINATIVE = "сомбреро позора",
		GENITIVE = "сомбреро позора",
		DATIVE = "сомбреро позора",
		ACCUSATIVE = "сомбреро позора",
		INSTRUMENTAL = "сомбреро позора",
		PREPOSITIONAL = "сомбреро позора",
	)

/obj/item/clothing/head/sombrero/shamebrero/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/head/cone
	desc = "Этот конус пытается Вас о чём-то предупредить!"
	name = "warning cone"
	icon = 'icons/obj/janitor.dmi'
	icon_state = "cone"
	item_state = "cone"
	force = 1.0
	throwforce = 3.0
	throw_range = 5
	attack_verb = list("предупредил", "насторожил")
	resistance_flags = NONE
	dog_fashion = /datum/dog_fashion/head/cone

/obj/item/clothing/head/cone/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/cone::name)
		return alist()
	return alist(
		NOMINATIVE = "предупреждающий конус",
		GENITIVE = "предупреждающего конуса",
		DATIVE = "предупреждающему конусу",
		ACCUSATIVE = "предупреждающий конус",
		INSTRUMENTAL = "предупреждающим конусом",
		PREPOSITIONAL = "предупреждающем конусе",
	)

/// Allows the specially named cone placed on station maps to retain its name.
/obj/item/clothing/head/cone/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/head/jester
	name = "jester hat"
	desc = "Шутовской колпак с бубенчиками. Придаёт костюму ещё больше веселья."
	icon_state = "jester_hat"

/obj/item/clothing/head/jester/get_ru_names()
	return alist(
		NOMINATIVE = "колпак шута",
		GENITIVE = "колпака шута",
		DATIVE = "колпаку шута",
		ACCUSATIVE = "колпак шута",
		INSTRUMENTAL = "колпаком шута",
		PREPOSITIONAL = "колпаке шута",
	)

/obj/item/clothing/head/rockso
	name = "Rockso Hat"
	gender = FEMALE
	desc = "Я ве-е-е-е-е-е-ернулся, детка!"
	icon_state = "rocksohat"
	item_state = "rocksohat"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_KIDAN = 'icons/mob/clothing/species/kidan/head.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/head.dmi',
	)

/obj/item/clothing/head/rockso/get_ru_names()
	return alist(
		NOMINATIVE = "шляпа Роксо",
		GENITIVE = "шляпы Роксо",
		DATIVE = "шляпе Роксо",
		ACCUSATIVE = "шляпу Роксо",
		INSTRUMENTAL = "шляпой Роксо",
		PREPOSITIONAL = "шляпе Роксо",
	)

/obj/item/clothing/head/rice_hat
	name = "rice hat"
	gender = FEMALE
	desc = "Добро пожаловать на рисовые поля, ублюдок."
	icon_state = "rice_hat"

/obj/item/clothing/head/rice_hat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/rice_hat::name)
		return alist()
	return alist(
		NOMINATIVE = "шляпа из рисовой соломы",
		GENITIVE = "шляпы из рисовой соломы",
		DATIVE = "шляпе из рисовой соломы",
		ACCUSATIVE = "шляпу из рисовой соломы",
		INSTRUMENTAL = "шляпой из рисовой соломы",
		PREPOSITIONAL = "шляпе из рисовой соломы",
	)

/obj/item/clothing/head/griffin
	name = "griffon head"
	gender = FEMALE
	desc = "Почему не орлиная голова? Кто знает."
	icon_state = "griffinhat"
	item_state = "griffinhat"
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME|HIDEHAIR
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)
	actions_types = list(/datum/action/item_action/caw)

/obj/item/clothing/head/griffin/get_ru_names()
	return alist(
		NOMINATIVE = "маска грифона",
		GENITIVE = "маски грифона",
		DATIVE = "маске грифона",
		ACCUSATIVE = "маску грифона",
		INSTRUMENTAL = "маской грифона",
		PREPOSITIONAL = "маске грифона",
	)

/obj/item/clothing/head/griffin/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Каркнуть")

/obj/item/clothing/head/griffin/attack_self()
	caw()

/obj/item/clothing/head/griffin/proc/caw()
	if(cooldown < world.time - 20) // A cooldown, to stop people being jerks
		playsound(src.loc, 'sound/creatures/caw.ogg', 50, TRUE)
		cooldown = world.time

/obj/item/clothing/head/lordadmiralhat
	name = "Lord Admiral's Hat"
	gender = FEMALE
	desc = "Головной убор, достойный человека высокого положения."
	icon_state = "lordadmiralhat"
	item_state = "lordadmiralhat"

/obj/item/clothing/head/lordadmiralhat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/lordadmiralhat::name)
		return alist()
	return alist(
		NOMINATIVE = "фуражка лорда-адмирала",
		GENITIVE = "фуражки лорда-адмирала",
		DATIVE = "фуражке лорда-адмирала",
		ACCUSATIVE = "фуражку лорда-адмирала",
		INSTRUMENTAL = "фуражкой лорда-адмирала",
		PREPOSITIONAL = "фуражке лорда-адмирала",
	)

/obj/item/clothing/head/lordadmiralhat/admiral
	name = "admiral hat"
	desc = "Шляпа снятая с головы самого адмирала флота НТ. Или ССП? ТСФ? Не важно. Она снята с головы о-о-очень важной шишки."

/obj/item/clothing/head/lordadmiralhat/admiral/get_ru_names()
	return alist(
		NOMINATIVE = "адмиральская шляпа",
		GENITIVE = "адмиральской шляпы",
		DATIVE = "адмиральской шляпе",
		ACCUSATIVE = "адмиральскую шляпу",
		INSTRUMENTAL = "адмиральской шляпы",
		PREPOSITIONAL = "адмиральской шляпе",
	)

/obj/item/clothing/head/human_head
	name = "bloated human head"
	gender = FEMALE
	desc = "Ужасно вздутая и неестественная человеческая голова."
	icon_state = "lingspacehelmet"
	item_state = "lingspacehelmet"
	flags_cover = MASKCOVERSEYES|MASKCOVERSMOUTH

/obj/item/clothing/head/human_head/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/human_head::name)
		return alist()
	return alist(
		NOMINATIVE = "вздутая человеческая голова",
		GENITIVE = "вздутой человеческой головы",
		DATIVE = "вздутой человеческой голове",
		ACCUSATIVE = "вздутую человеческую голову",
		INSTRUMENTAL = "вздутой человеческой головой",
		PREPOSITIONAL = "вздутой человеческой голове",
	)

/obj/item/clothing/head/oldhuman_head
	name = "old human head"
	desc = "Дешевая силиконовая маска в виде человеческой головы."
	icon_state = "oldhumanhelmet"
	item_state = "oldhumanhelmet"
	flags_inv = HIDENAME|HIDEHEADSETS|HIDE_ALL_HAIR
	species_restricted = list("exclude", SPECIES_VOX, SPECIES_VOX_ARMALIS)

/obj/item/clothing/head/oldhuman_head/get_ru_names()
	return alist(
		NOMINATIVE = "старая силиконовая маска",
		GENITIVE = "старой силиконовой маски",
		DATIVE = "старой силиконовой маске",
		ACCUSATIVE = "старую силиконовую маску",
		INSTRUMENTAL = "старой силиконовой маской",
		PREPOSITIONAL = "старой силиконовой маске",
	)

/obj/item/clothing/head/papersack
	name = "paper sack hat"
	desc = "Бумажный пакет с грубо прорезанными отверстиями для глаз. Поможет скрыть личность или непривлекательную внешность."
	icon_state = "papersack"
	flags_inv = HIDENAME|HIDEHEADSETS|HIDEHAIR

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/papersack/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/papersack::name)
		return alist()
	return alist(
		NOMINATIVE = "бумажный пакет",
		GENITIVE = "бумажного пакета",
		DATIVE = "бумажному пакету",
		ACCUSATIVE = "бумажный пакет",
		INSTRUMENTAL = "бумажным пакетом",
		PREPOSITIONAL = "бумажном пакете",
	)

/obj/item/clothing/head/papersack/smiley
	desc = "Бумажный пакет с грубо прорезанными отверстиями для глаз и неумело нарисованной улыбкой. Совсем не жутко."
	icon_state = "papersack_smile"

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/crown
	name = "crown"
	gender = FEMALE
	desc = "Корона, достойная короля. Возможно, совсем мелкого."
	icon_state = "crown"
	armor = list(MELEE = 15, BULLET = 0, LASER = 0,ENERGY = 15, BOMB = 0, BIO = 0, FIRE = 100, ACID = 50)
	resistance_flags = FIRE_PROOF

/obj/item/clothing/head/crown/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/crown::name)
		return alist()
	return alist(
		NOMINATIVE = "корона",
		GENITIVE = "короны",
		DATIVE = "короне",
		ACCUSATIVE = "корону",
		INSTRUMENTAL = "короной",
		PREPOSITIONAL = "короне",
	)

/obj/item/clothing/head/crown/fancy
	name = "magnificent crown"
	desc = "Такую корону носят лишь величайшие императоры."
	icon_state = "fancycrown"

/obj/item/clothing/head/crown/fancy/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/crown/fancy::name)
		return alist()
	return alist(
		NOMINATIVE = "роскошная корона",
		GENITIVE = "роскошной короны",
		DATIVE = "роскошной короне",
		ACCUSATIVE = "роскошную корону",
		INSTRUMENTAL = "роскошной короной",
		PREPOSITIONAL = "роскошной короне",
	)

/obj/item/clothing/head/zepelli
	name = "chequered diamond hat"
	gender = FEMALE
	desc = "Надев её, чувствуешь себя настоящим итальянским джентльменом."
	icon_state = "zepelli"
	item_state = "zepelli"

/obj/item/clothing/head/zepelli/get_ru_names()
	return alist(
		NOMINATIVE = "шляпа с ромбами",
		GENITIVE = "шляпы с ромбами",
		DATIVE = "шляпе с ромбами",
		ACCUSATIVE = "шляпу с ромбами",
		INSTRUMENTAL = "шляпой с ромбами",
		PREPOSITIONAL = "шляпе с ромбами",
	)

/obj/item/clothing/head/cuban_hat
	name = "rhumba hat"
	gender = FEMALE
	desc = "Осталось раздобыть маракасы!"
	icon_state = "cuban_hat"
	item_state = "cuban_hat"

/obj/item/clothing/head/cuban_hat/get_ru_names()
	return alist(
		NOMINATIVE = "шляпа для румбы",
		GENITIVE = "шляпы для румбы",
		DATIVE = "шляпе для румбы",
		ACCUSATIVE = "шляпу для румбы",
		INSTRUMENTAL = "шляпой для румбы",
		PREPOSITIONAL = "шляпе для румбы",
	)

/obj/item/clothing/head/shamanash
	name = "shaman skull"
	desc = "Череп давно погибшего животного, прикрученный к переделанной сковороде."
	icon_state = "shamskull"
	species_restricted = list(SPECIES_UNATHI, SPECIES_ASHWALKER_BASIC, SPECIES_ASHWALKER_SHAMAN, SPECIES_DRACONOID)

/obj/item/clothing/head/shamanash/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/shamanash::name)
		return alist()
	return alist(
		NOMINATIVE = "череп шамана",
		GENITIVE = "черепа шамана",
		DATIVE = "черепу шамана",
		ACCUSATIVE = "череп шамана",
		INSTRUMENTAL = "черепом шамана",
		PREPOSITIONAL = "черепе шамана",
	)

/obj/item/clothing/head/scorched_skull
	name = "scorched skull"
	desc = "Голова мёртвого всадника, очищенная от чешуи, крови и внутренних органов во время разделки. Вселяет страх в ваших врагов."
	icon_state = "scorched_skull"
	item_state = "scorched_skull"
	armor = list(MELEE = 50, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 60, ACID = 60)
	w_class = WEIGHT_CLASS_TINY
	flags_cover = HEADCOVERSEYES
	flags_inv = HIDENAME|HIDEHAIR
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/scorched_skull/get_ru_names()
	return alist(
		NOMINATIVE = "обожжённый череп",
		GENITIVE = "обожжённого черепа",
		DATIVE = "обожжённому черепу",
		ACCUSATIVE = "обожжённый череп",
		INSTRUMENTAL = "обожжённым черепом",
		PREPOSITIONAL = "обожжённом черепе",
	)

/obj/item/clothing/head/roach
	name = "roach"
	desc = "Символ шамана племени, визуально отличающий его от соплеменников. Ценится как трофей среди шахтёров."
	icon_state = "roach"
	item_state = "roach"
	lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	sprite_sheets = list(
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_KIDAN = 'icons/mob/clothing/species/kidan/head.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/head.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/head/roach/get_ru_names()
	return alist(
		NOMINATIVE = "роуч",
		GENITIVE = "роуча",
		DATIVE = "роучу",
		ACCUSATIVE = "роуч",
		INSTRUMENTAL = "роучем",
		PREPOSITIONAL = "роуче",
	)

/obj/item/clothing/head/mr_chang_band
	name = "Tight headband"
	gender = FEMALE
	desc = "Защитное средство, не дающее приёмам маркетинга и продаж вылететь из головы. Обращаться осторожно."
	w_class = WEIGHT_CLASS_TINY
	icon_state = "mr_chang_band"
	item_state = "mr_chang_band"

/obj/item/clothing/head/mr_chang_band/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/mr_chang_band::name)
		return alist()
	return alist(
		NOMINATIVE = "тугая повязка на голову",
		GENITIVE = "тугой повязки на голову",
		DATIVE = "тугой повязке на голову",
		ACCUSATIVE = "тугую повязку на голову",
		INSTRUMENTAL = "тугой повязкой на голову",
		PREPOSITIONAL = "тугой повязке на голову",
	)

/obj/item/clothing/head/commando
	name = "Red headband"
	gender = FEMALE
	desc = "Простая красная повязка. Это пятна крови?"
	w_class = WEIGHT_CLASS_TINY
	icon_state = "commandos_band"
	item_state = "commandos_band"

/obj/item/clothing/head/commando/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/commando::name)
		return alist()
	return alist(
		NOMINATIVE = "красная повязка на голову",
		GENITIVE = "красной повязки на голову",
		DATIVE = "красной повязке на голову",
		ACCUSATIVE = "красную повязку на голову",
		INSTRUMENTAL = "красной повязкой на голову",
		PREPOSITIONAL = "красной повязке на голову",
	)

/obj/item/clothing/head/flower_crown
	name = "flower crown"
	desc = "Разноцветный венок из лилий, подсолнухов и маков."
	icon_state = "flower_crown"
	item_state = "flower_crown"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
	)

/obj/item/clothing/head/flower_crown/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/flower_crown::name)
		return alist()
	return alist(
		NOMINATIVE = "цветочный венок",
		GENITIVE = "цветочного венка",
		DATIVE = "цветочному венку",
		ACCUSATIVE = "цветочный венок",
		INSTRUMENTAL = "цветочным венком",
		PREPOSITIONAL = "цветочном венке",
	)

/obj/item/clothing/head/sunflower_crown
	name = "sunflower crown"
	desc = "Яркий венок из подсолнухов, способный поднять настроение."
	icon_state = "sunflower_crown"
	item_state = "sunflower_crown"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
	)

/obj/item/clothing/head/sunflower_crown/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/sunflower_crown::name)
		return alist()
	return alist(
		NOMINATIVE = "венок из подсолнухов",
		GENITIVE = "венка из подсолнухов",
		DATIVE = "венку из подсолнухов",
		ACCUSATIVE = "венок из подсолнухов",
		INSTRUMENTAL = "венком из подсолнухов",
		PREPOSITIONAL = "венке из подсолнухов",
	)

/obj/item/clothing/head/poppy_crown
	name = "poppy crown"
	desc = "Венок из ярко-красных маков."
	icon_state = "poppy_crown"
	item_state = "poppy_crown"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
	)

/obj/item/clothing/head/poppy_crown/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/poppy_crown::name)
		return alist()
	return alist(
		NOMINATIVE = "венок из маков",
		GENITIVE = "венка из маков",
		DATIVE = "венку из маков",
		ACCUSATIVE = "венок из маков",
		INSTRUMENTAL = "венком из маков",
		PREPOSITIONAL = "венке из маков",
	)

/obj/item/clothing/head/lily_crown
	name = "lily crown"
	desc = "Венок из листьев с крупными белыми лилиями спереди."
	icon_state = "lily_crown"
	item_state = "lily_crown"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
	)

/obj/item/clothing/head/lily_crown/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/lily_crown::name)
		return alist()
	return alist(
		NOMINATIVE = "венок из лилий",
		GENITIVE = "венка из лилий",
		DATIVE = "венку из лилий",
		ACCUSATIVE = "венок из лилий",
		INSTRUMENTAL = "венком из лилий",
		PREPOSITIONAL = "венке из лилий",
	)

/obj/item/clothing/head/geranium_crown
	name = "geranium crown"
	desc = "Венок из насыщенно-фиолетовых гераней."
	icon_state = "geranium_crown"
	item_state = "geranium_crown"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
	)

/obj/item/clothing/head/geranium_crown/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/geranium_crown::name)
		return alist()
	return alist(
		NOMINATIVE = "венок из гераней",
		GENITIVE = "венка из гераней",
		DATIVE = "венку из гераней",
		ACCUSATIVE = "венок из гераней",
		INSTRUMENTAL = "венком из гераней",
		PREPOSITIONAL = "венке из гераней",
	)

/obj/item/clothing/head/colour/headband
	name = "headband"
	desc = "Кусок ткани, оборачиваемый вокруг головы."
	gender = FEMALE
	icon_state = "headband"
	item_state = "headband"
	w_class = WEIGHT_CLASS_TINY
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/colour/headband/get_ru_names()
	return alist(
		NOMINATIVE = "повязка на голову",
		GENITIVE = "повязки на голову",
		DATIVE = "повязке на голову",
		ACCUSATIVE = "повязку на голову",
		INSTRUMENTAL = "повязкой на голову",
		PREPOSITIONAL = "повязке на голову",
	)

/obj/item/clothing/head/colour/headband/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/spraycan_paintable)

/obj/item/clothing/head/jew_hat
	name = "Jew hat"
	desc = "Плоская синяя кипа. Вы чувствуете внезапное желание изучать древние тексты и спорить о природе вселенной. Мазл тов!"
	icon_state = "jew_hat"
	item_state = "jew_hat"
	w_class = WEIGHT_CLASS_TINY

/obj/item/clothing/head/jew_hat/get_ru_names()
	return alist(
		NOMINATIVE = "кипа",
		GENITIVE = "кипы",
		DATIVE = "кипе",
		ACCUSATIVE = "кипу",
		INSTRUMENTAL = "кипой",
		PREPOSITIONAL = "кипе",
	)

/obj/item/clothing/head/flatcap
	name = "flat cap"
	desc = "Острый козырёк, плоский верх. Стоит надеть — и вас охватывает непреодолимое желание курить и спрашивать у прохожих время."
	icon_state = "flatcap"
	item_state = "flatcap"

/obj/item/clothing/head/flatcap/get_ru_names()
	return alist(
		NOMINATIVE = "картуз",
		GENITIVE = "картуза",
		DATIVE = "картузу",
		ACCUSATIVE = "картуз",
		INSTRUMENTAL = "картузом",
		PREPOSITIONAL = "картузе",
	)
