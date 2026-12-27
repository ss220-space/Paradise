/obj/item/clothing/head/wizard
	name = "wizard hat"
	gender = FEMALE
	desc = "Причудливая шляпа, несомненно принадлежащая настоящему магу."
	icon_state = "wizard"
	gas_transfer_coefficient = 0.01 // IT'S MAGICAL OKAY JEEZ +1 TO NOT DIE
	permeability_coefficient = 0.01
	armor = list(MELEE = 30, BULLET = 20, LASER = 20, ENERGY = 30, BOMB = 20, BIO = 20, FIRE = 100, ACID = 100)
	resistance_flags = FIRE_PROOF | ACID_PROOF
	//Not given any special protective value since the magic robes are full-body protection --NEO
	strip_delay = 50
	put_on_delay = 50
	magical = TRUE
	dog_fashion = /datum/dog_fashion/head/blue_wizard
	clothing_flags = CASTING_CLOTHES

/obj/item/clothing/head/wizard/red
	name = "red wizard hat"
	desc = "Причудливая красная шляпа, несомненно принадлежащая настоящему магу."
	icon_state = "redwizard"
	dog_fashion = /datum/dog_fashion/head/red_wizard

/obj/item/clothing/head/wizard/red/get_ru_names()
	return alist(
		NOMINATIVE = "красная шляпа мага",
		GENITIVE = "красной шляпы мага",
		DATIVE = "красной шляпе мага",
		ACCUSATIVE = "красную шляпу мага",
		INSTRUMENTAL = "красной шляпой мага",
		PREPOSITIONAL = "красной шляпе мага",
	)

/obj/item/clothing/head/wizard/black
	name = "black wizard hat"
	desc = "Причудливая чёрная шляпа, явно принадлежавшая настоящему скелету. Жуть."
	icon_state = "blackwizard"
	dog_fashion = null

/obj/item/clothing/head/wizard/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрная шляпа мага",
		GENITIVE = "чёрной шляпы мага",
		DATIVE = "чёрной шляпе мага",
		ACCUSATIVE = "чёрную шляпу мага",
		INSTRUMENTAL = "чёрной шляпой мага",
		PREPOSITIONAL = "чёрной шляпе мага",
	)

/obj/item/clothing/head/wizard/clown
	name = "purple wizard hat"
	desc = "Причудливая фиолетовая шляпа, несомненно принадлежащая настоящему магу."
	icon_state = "wizhatclown"
	item_state = "wizhatclown" // cheating
	dog_fashion = null

/obj/item/clothing/head/wizard/clown/get_ru_names()
	return alist(
		NOMINATIVE = "фиолетовая шляпа мага",
		GENITIVE = "фиолетовой шляпы мага",
		DATIVE = "фиолетовой шляпе мага",
		ACCUSATIVE = "фиолетовую шляпу мага",
		INSTRUMENTAL = "фиолетовой шляпой мага",
		PREPOSITIONAL = "фиолетовой шляпе мага",
	)

/obj/item/clothing/head/wizard/mime
	name = "magical beret"
	gender = MALE
	desc = "Красный магический берет."
	icon_state = "wizhatmime"
	item_state = "wizhatmime"
	dog_fashion = null
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/wizard/mime/get_ru_names()
	return alist(
		NOMINATIVE = "магический берет",
		GENITIVE = "магического берета",
		DATIVE = "магическому берету",
		ACCUSATIVE = "магический берет",
		INSTRUMENTAL = "магическим беретом",
		PREPOSITIONAL = "магическом берете",
	)

/obj/item/clothing/head/wizard/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/head/wizard/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/wizard::name)
		return ..()
	return alist(
		NOMINATIVE = "шляпа мага",
		GENITIVE = "шляпы мага",
		DATIVE = "шляпе мага",
		ACCUSATIVE = "шляпу мага",
		INSTRUMENTAL = "шляпой мага",
		PREPOSITIONAL = "шляпе мага",
	)

/obj/item/clothing/head/wizard/fake
	desc = "На ней блёстками выложено слово \"ВОЛШЕБНЕГ\". Прилагается шикарная борода."
	icon_state = "wizard-fake"
	gas_transfer_coefficient = 1
	permeability_coefficient = 1
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	magical = FALSE
	resistance_flags = FLAMMABLE
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/head/wizard/marisa
	name = "Witch Hat"
	desc = "Причудливая шляпа, вызывающая желание метать огненные шары."
	icon_state = "marisa"
	dog_fashion = null

/obj/item/clothing/head/wizard/magus
	name = "Magus Helm"
	gender = MALE
	desc = "Загадочный шлем, гудящий от потусторонней силы."
	icon_state = "magus"
	item_state = "magus"
	dog_fashion = null
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES

/obj/item/clothing/head/wizard/magus/get_ru_names()
	return alist(
		NOMINATIVE = "шлем магуса",
		GENITIVE = "шлема магуса",
		DATIVE = "шлему магуса",
		ACCUSATIVE = "шлем магуса",
		INSTRUMENTAL = "шлемом магуса",
		PREPOSITIONAL = "шлеме магуса",
	)

/obj/item/clothing/head/wizard/magusdefender
	name = "Magus Helm"
	gender = MALE
	desc = "Загадочный шлем, гудящий от потусторонней силы."
	icon_state = "magusdefender"
	item_state = "magusdefender"
	dog_fashion = null
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/head.dmi',
	)

/obj/item/clothing/head/wizard/magusdefender/get_ru_names()
	return alist(
		NOMINATIVE = "шлем магуса",
		GENITIVE = "шлема магуса",
		DATIVE = "шлему магуса",
		ACCUSATIVE = "шлем магуса",
		INSTRUMENTAL = "шлемом магуса",
		PREPOSITIONAL = "шлеме магуса",
	)

/obj/item/clothing/head/wizard/necromage
	name = "Necronat Mask"
	desc = "Загадочная маска из черепа предыдущего владельца."
	icon_state = "necromage"
	item_state = "necromage"
	dog_fashion = null
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/head.dmi',
	)

/obj/item/clothing/head/wizard/necromage/get_ru_names()
	return alist(
		NOMINATIVE = "маска некроната",
		GENITIVE = "маски некроната",
		DATIVE = "маске некроната",
		ACCUSATIVE = "маску некроната",
		INSTRUMENTAL = "маской некроната",
		PREPOSITIONAL = "маске некроната",
	)

/obj/item/clothing/head/wizard/artmage
	name = "Wizard Sculptor's Beret"
	gender = MALE
	desc = "Классический берет последователя школы скульптуры. Выглядит как у настоящего художника."
	icon_state = "artmage"
	item_state = "artmage"
	dog_fashion = null
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
	)

/obj/item/clothing/head/wizard/artmage/get_ru_names()
	return alist(
		NOMINATIVE = "берет мага-скульптора",
		GENITIVE = "берета мага-скульптора",
		DATIVE = "берету мага-скульптора",
		ACCUSATIVE = "берет мага-скульптора",
		INSTRUMENTAL = "беретом мага-скульптора",
		PREPOSITIONAL = "берете мага-скульптора",
	)

/obj/item/clothing/head/wizard/visionmage
	name = "Golden tiara"
	desc = "Золотая тиара с третьим глазом. Не смотрите в него."
	icon_state = "visionmage"
	item_state = "visionmage"
	dog_fashion = null
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
	)

/obj/item/clothing/head/wizard/visionmage/get_ru_names()
	return alist(
		NOMINATIVE = "золотая тиара",
		GENITIVE = "золотой тиары",
		DATIVE = "золотой тиаре",
		ACCUSATIVE = "золотую тиару",
		INSTRUMENTAL = "золотой тиарой",
		PREPOSITIONAL = "золотой тиаре",
	)

/obj/item/clothing/head/wizard/healmage
	name = "Healer's Hat"
	desc = "Волшебная шляпа целителя, защищающая от проказы."
	icon_state = "healmage"
	item_state = "healmage"
	dog_fashion = null
	sprite_sheets = list(
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
	)

/obj/item/clothing/head/wizard/healmage/get_ru_names()
	return alist(
		NOMINATIVE = "шляпа целителя",
		GENITIVE = "шляпы целителя",
		DATIVE = "шляпе целителя",
		ACCUSATIVE = "шляпу целителя",
		INSTRUMENTAL = "шляпой целителя",
		PREPOSITIONAL = "шляпе целителя",
	)

/obj/item/clothing/head/wizard/amp
	name = "psychic amplifier"
	gender = MALE
	desc = "Психический усилитель в форме тернового венца. Напоминает странный гибрид тиары и промышленного робота."
	icon_state = "amp"
	dog_fashion = null

/obj/item/clothing/head/wizard/amp/get_ru_names()
	return alist(
		NOMINATIVE = "пси-усилитель",
		GENITIVE = "пси-усилителя",
		DATIVE = "пси-усилителю",
		ACCUSATIVE = "пси-усилитель",
		INSTRUMENTAL = "пси-усилителем",
		PREPOSITIONAL = "пси-усилителе",
	)

/obj/item/clothing/suit/wizrobe
	name = "wizard robe"
	gender = FEMALE
	desc = "Великолепная мантия, украшенная драгоценными камнями. Кажется, она излучает силу."
	icon_state = "wizard"
	item_state = "wizrobe"
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS|LEGS
	armor = list(MELEE = 30, BULLET = 20, LASER = 20, ENERGY = 30, BOMB = 20, BIO = 20, FIRE = 100, ACID = 100)
	allowed = list(/obj/item/teleportation_scroll)
	flags_inv = HIDEJUMPSUIT
	flags_inv_transparent = HIDEJUMPSUIT
	strip_delay = 50
	put_on_delay = 50
	resistance_flags = FIRE_PROOF | ACID_PROOF
	magical = TRUE
	clothing_flags =  CASTING_CLOTHES

/obj/item/clothing/suit/wizrobe/red
	name = "red wizard robe"
	desc = "Великолепная красная мантия, украшенная драгоценными камнями. Кажется, она излучает силу."
	icon_state = "redwizard"
	item_state = "redwizrobe"

/obj/item/clothing/suit/wizrobe/red/get_ru_names()
	return alist(
		NOMINATIVE = "красная мантия мага",
		GENITIVE = "красной мантии мага",
		DATIVE = "красной мантии мага",
		ACCUSATIVE = "красную мантию мага",
		INSTRUMENTAL = "красной мантией мага",
		PREPOSITIONAL = "красной мантии мага",
	)

/obj/item/clothing/suit/wizrobe/black
	name = "black wizard robe"
	desc = "Зловещая чёрная мантия с драгоценными камнями. От неё веет смертью и тленом."
	icon_state = "blackwizard"
	item_state = "blackwizrobe"

/obj/item/clothing/suit/wizrobe/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрная мантия мага",
		GENITIVE = "чёрной мантии мага",
		DATIVE = "чёрной мантии мага",
		ACCUSATIVE = "чёрную мантию мага",
		INSTRUMENTAL = "чёрной мантией мага",
		PREPOSITIONAL = "чёрной мантии мага",
	)

/obj/item/clothing/suit/wizrobe/clown
	name = "clown robe"
	desc = "Бронированная мантия, излучающая тёмную силу. И очень сомнительное чувство стиля."
	icon_state = "wizzclown"
	item_state = "wizzclown"

/obj/item/clothing/suit/wizrobe/clown/get_ru_names()
	return alist(
		NOMINATIVE = "мантия клоуна",
		GENITIVE = "мантии клоуна",
		DATIVE = "мантии клоуна",
		ACCUSATIVE = "мантию клоуна",
		INSTRUMENTAL = "мантией клоуна",
		PREPOSITIONAL = "мантии клоуна",
	)

/obj/item/clothing/suit/wizrobe/mime
	name = "mime robe"
	desc = "Красно-чёрно-белая мантия. Больше и сказать нечего."
	icon_state = "wizzmime"
	item_state = "wizzmime"
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/wizrobe/mime/get_ru_names()
	return alist(
		NOMINATIVE = "мантия мима",
		GENITIVE = "мантии мима",
		DATIVE = "мантии мима",
		ACCUSATIVE = "мантию мима",
		INSTRUMENTAL = "мантией мима",
		PREPOSITIONAL = "мантии мима",
	)

/obj/item/clothing/suit/wizrobe/marisa
	name = "Witch Robe"
	desc = "Магия — это прежде всего мощь заклинаний, ЗЭ!"
	icon_state = "marisa"
	item_state = "marisarobe"

/obj/item/clothing/suit/wizrobe/magusblue
	name = "Magus Robe"
	desc = "Бронированная мантия, словно излучающая тёмную силу."
	icon_state = "magusblue"
	item_state = "magusblue"
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

/obj/item/clothing/suit/wizrobe/magusblue/get_ru_names()
	return alist(
		NOMINATIVE = "мантия магуса",
		GENITIVE = "мантии магуса",
		DATIVE = "мантии магуса",
		ACCUSATIVE = "мантию магуса",
		INSTRUMENTAL = "мантией магуса",
		PREPOSITIONAL = "мантии магуса",
	)

/obj/item/clothing/suit/wizrobe/magusred
	name = "Magus Robe"
	desc = "Бронированная мантия, словно излучающая тёмную силу."
	icon_state = "magusred"
	item_state = "magusred"
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

/obj/item/clothing/suit/wizrobe/magusred/get_ru_names()
	return alist(
		NOMINATIVE = "мантия магуса",
		GENITIVE = "мантии магуса",
		DATIVE = "мантии магуса",
		ACCUSATIVE = "мантию магуса",
		INSTRUMENTAL = "мантией магуса",
		PREPOSITIONAL = "мантии магуса",
	)

/obj/item/clothing/suit/wizrobe/magusdefender
	name = "Magus Robe"
	desc = "Бронированная мантия, словно излучающая тёмную силу."
	icon_state = "magusdefender"
	item_state = "magusdefender"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
	)

/obj/item/clothing/suit/wizrobe/magusdefender/get_ru_names()
	return alist(
		NOMINATIVE = "мантия магуса",
		GENITIVE = "мантии магуса",
		DATIVE = "мантии магуса",
		ACCUSATIVE = "мантию магуса",
		INSTRUMENTAL = "мантией магуса",
		PREPOSITIONAL = "мантии магуса",
	)

/obj/item/clothing/suit/wizrobe/necromage
	name = "Necronat Robe"
	desc = "Чёрно-зелёная мантия, излучающая тёмную силу и запах смерти."
	icon_state = "necromage"
	item_state = "necromage"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
	)

/obj/item/clothing/suit/wizrobe/necromage/get_ru_names()
	return alist(
		NOMINATIVE = "мантия некроната",
		GENITIVE = "мантии некроната",
		DATIVE = "мантии некроната",
		ACCUSATIVE = "мантию некроната",
		INSTRUMENTAL = "мантией некроната",
		PREPOSITIONAL = "мантии некроната",
	)

/obj/item/clothing/suit/wizrobe/artmage
	name = "Wizard Sculptor's Apron"
	gender = MALE
	desc = "Классический фартук последователей школы скульптуры. Хорошо защищает от брызг глины."
	icon_state = "artmage"
	item_state = "artmage"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
	)

/obj/item/clothing/suit/wizrobe/artmage/get_ru_names()
	return alist(
		NOMINATIVE = "фартук мага-скульптора",
		GENITIVE = "фартука мага-скульптора",
		DATIVE = "фартуку мага-скульптора",
		ACCUSATIVE = "фартук мага-скульптора",
		INSTRUMENTAL = "фартуком мага-скульптора",
		PREPOSITIONAL = "фартуке мага-скульптора",
	)

/obj/item/clothing/suit/wizrobe/visionmage
	name = "Dark robe"
	desc = "Тёмная мантия провидца, сотканная из потусторонних нитей. Излучает тёмную энергию."
	icon_state = "visionmage"
	item_state = "visionmage"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
	)

/obj/item/clothing/suit/wizrobe/visionmage/get_ru_names()
	return alist(
		NOMINATIVE = "тёмная мантия провидца",
		GENITIVE = "тёмной мантии провидца",
		DATIVE = "тёмной мантии провидца",
		ACCUSATIVE = "тёмную мантию провидца",
		INSTRUMENTAL = "тёмной мантией провидца",
		PREPOSITIONAL = "тёмной мантии провидца",
	)

/obj/item/clothing/suit/wizrobe/healmage
	name = "Healer's Robe"
	desc = "Волшебная мантия целителя, защищающая от проказы."
	icon_state = "healmage"
	item_state = "healmage"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
	)

/obj/item/clothing/suit/wizrobe/healmage/get_ru_names()
	return alist(
		NOMINATIVE = "мантия целителя",
		GENITIVE = "мантии целителя",
		DATIVE = "мантии целителя",
		ACCUSATIVE = "мантию целителя",
		INSTRUMENTAL = "мантией целителя",
		PREPOSITIONAL = "мантии целителя",
	)

/obj/item/clothing/suit/wizrobe/psypurple
	name = "purple robes"
	desc = "Тяжёлая пурпурная мантия с психическими усилителями и странными выпуклыми линзами. Не стирать в машине."
	icon_state = "psyamp"
	item_state = "psyamp"

/obj/item/clothing/suit/wizrobe/psypurple/get_ru_names()
	return alist(
		NOMINATIVE = "фиолетовая мантия",
		GENITIVE = "фиолетовой мантии",
		DATIVE = "фиолетовой мантии",
		ACCUSATIVE = "фиолетовую мантию",
		INSTRUMENTAL = "фиолетовой мантией",
		PREPOSITIONAL = "фиолетовой мантии",
	)

/obj/item/clothing/suit/wizrobe/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/suit/wizrobe/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/wizrobe::name)
		return ..()
	return alist(
		NOMINATIVE = "мантия мага",
		GENITIVE = "мантии мага",
		DATIVE = "мантии мага",
		ACCUSATIVE = "мантию мага",
		INSTRUMENTAL = "мантией мага",
		PREPOSITIONAL = "мантии мага",
	)

/obj/item/clothing/suit/wizrobe/fake
	desc = "Незатейливая синяя мантия, лишь имитирующая настоящую мантию мага."
	icon_state = "wizard-fake"
	gas_transfer_coefficient = 1
	permeability_coefficient = 1
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	resistance_flags = FLAMMABLE
	magical = FALSE

/obj/item/clothing/head/wizard/marisa/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/wizard/marisa::name)
		return ..()
	return alist(
		NOMINATIVE = "шляпа ведьмы",
		GENITIVE = "шляпы ведьмы",
		DATIVE = "шляпе ведьмы",
		ACCUSATIVE = "шляпу ведьмы",
		INSTRUMENTAL = "шляпой ведьмы",
		PREPOSITIONAL = "шляпе ведьмы",
	)

/obj/item/clothing/head/wizard/marisa/fake
	desc = "Бутафорская шляпа ведьмы."
	gas_transfer_coefficient = 1
	permeability_coefficient = 1
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	resistance_flags = FLAMMABLE
	magical = FALSE

/obj/item/clothing/head/wizard/marisa/fake/alt
	icon_state = "marisa_alt"
	item_state = "marisa_alt"

/obj/item/clothing/suit/wizrobe/marisa/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/wizrobe/marisa::name)
		return ..()
	return alist(
		NOMINATIVE = "мантия ведьмы",
		GENITIVE = "мантии ведьмы",
		DATIVE = "мантии ведьмы",
		ACCUSATIVE = "мантию ведьмы",
		INSTRUMENTAL = "мантией ведьмы",
		PREPOSITIONAL = "мантии ведьмы",
	)

/obj/item/clothing/suit/wizrobe/marisa/fake
	desc = "Бутафорское одеяние ведьмы."
	gas_transfer_coefficient = 1
	permeability_coefficient = 1
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	resistance_flags = FLAMMABLE
	magical = FALSE

/obj/item/clothing/suit/space/hardsuit/wizard
	name = "battlemage armour"
	desc = "Не все маги боятся ближнего боя. Несмотря на вид, не защищает от вакуума."
	icon_state = "hardsuit-wiz"
	item_state = "wiz_hardsuit"
	armor = list(melee = 30, bullet = 20, laser = 20, energy = 20, bomb = 20, bio = 20, fire = 100, acid = 100)
	min_cold_protection_temperature = ARMOR_MIN_TEMP_PROTECT
	max_heat_protection_temperature = ARMOR_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/wizard
	flags_inv = HIDESHOES|HIDEJUMPSUIT|HIDETAIL
	slowdown = 0
	magical = TRUE
	clothing_flags = CASTING_CLOTHES

/obj/item/clothing/suit/space/hardsuit/wizard/get_ru_names()
	return alist(
		NOMINATIVE = "доспех боевого мага",
		GENITIVE = "доспеха боевого мага",
		DATIVE = "доспеху боевого мага",
		ACCUSATIVE = "доспех боевого мага",
		INSTRUMENTAL = "доспехом боевого мага",
		PREPOSITIONAL = "доспехе боевого мага",
	)

/obj/item/clothing/head/helmet/space/hardsuit/wizard
	name = "battlemage helmet"
	desc = "Внушительный шлем под стать доспеху."
	icon_state = "hardsuit0-wiz"
	item_state = "wiz_helm"
	armor = list(melee = 30, bullet = 20, laser = 20, energy = 20, bomb = 20, bio = 20, fire = 100, acid = 100)
	item_color = "wiz"
	min_cold_protection_temperature = ARMOR_MIN_TEMP_PROTECT
	max_heat_protection_temperature = ARMOR_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	actions_types = null //No inbuilt light
	magical = TRUE
	clothing_flags = CASTING_CLOTHES

/obj/item/clothing/head/helmet/space/hardsuit/wizard/get_ru_names()
	return alist(
		NOMINATIVE = "шлем боевого мага",
		GENITIVE = "шлема боевого мага",
		DATIVE = "шлему боевого мага",
		ACCUSATIVE = "шлем боевого мага",
		INSTRUMENTAL = "шлемом боевого мага",
		PREPOSITIONAL = "шлеме боевого мага",
	)

/obj/item/clothing/head/helmet/space/hardsuit/wizard/attack_self(mob/user)
	return

/obj/item/clothing/suit/space/hardsuit/wizard/arch
	desc = "Для архимага, нуждающегося в дополнительной защите."
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	max_heat_protection_temperature = SPACE_SUIT_MAX_TEMP_PROTECT
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/wizard/arch

/obj/item/clothing/head/helmet/space/hardsuit/wizard/arch
	desc = "По-настоящему защитный шлем."
	min_cold_protection_temperature = SPACE_HELM_MIN_TEMP_PROTECT
	max_heat_protection_temperature = SPACE_HELM_MAX_TEMP_PROTECT
