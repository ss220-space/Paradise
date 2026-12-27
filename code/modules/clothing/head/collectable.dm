
//Hat Station 13

/obj/item/clothing/head/collectable
	name = "collectable hat"
	gender = FEMALE
	desc = "Редкая коллекционная шапка."

/obj/item/clothing/head/collectable/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная шапка",
		GENITIVE = "коллекционной шапки",
		DATIVE = "коллекционной шапке",
		ACCUSATIVE = "коллекционную шапку",
		INSTRUMENTAL = "коллекционной шапкой",
		PREPOSITIONAL = "коллекционной шапке",
	)

/obj/item/clothing/head/collectable/petehat
	name = "ultra rare Pete's hat!"
	desc = "Слегка пахнет плазмой."
	icon_state = "petehat"

/obj/item/clothing/head/collectable/petehat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/petehat::name)
		return alist()
	return alist(
		NOMINATIVE = "сверхредкая шляпа Пита",
		GENITIVE = "сверхредкой шляпы Пита",
		DATIVE = "сверхредкой шляпе Пита",
		ACCUSATIVE = "сверхредкую шляпу Пита",
		INSTRUMENTAL = "сверхредкой шляпой Пита",
		PREPOSITIONAL = "сверхредкой шляпе Пита",
	)

/obj/item/clothing/head/collectable/slime
	name = "collectable slime cap!"
	desc = "Присасывается прямо к голове!"
	icon_state = "headslime"
	item_state = "headslime"

/obj/item/clothing/head/collectable/slime/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/slime::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная шапка в виде слайма",
		GENITIVE = "коллекционной шапки в виде слайма",
		DATIVE = "коллекционной шапке в виде слайма",
		ACCUSATIVE = "коллекционную шапку в виде слайма",
		INSTRUMENTAL = "коллекционной шапкой в виде слайма",
		PREPOSITIONAL = "коллекционной шапке в виде слайма",
	)

/obj/item/clothing/head/collectable/xenom
	name = "collectable xenomorph helmet!"
	gender = MALE
	desc = "Ш-ш-ш! Ш-ш-ш!"
	icon_state = "xenom"
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES

/obj/item/clothing/head/collectable/xenom/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/xenom::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционный шлем ксеноморфа",
		GENITIVE = "коллекционного шлема ксеноморфа",
		DATIVE = "коллекционному шлему ксеноморфа",
		ACCUSATIVE = "коллекционный шлем ксеноморфа",
		INSTRUMENTAL = "коллекционным шлемом ксеноморфа",
		PREPOSITIONAL = "коллекционном шлеме ксеноморфа",
	)

/obj/item/clothing/head/collectable/chef
	name = "collectable chef's hat"
	desc = "Редкий поварской головной убор для коллекционеров."
	icon_state = "chef"
	item_state = "chef"
	dog_fashion = /datum/dog_fashion/head/chef

/obj/item/clothing/head/collectable/chef/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/chef::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная шапка повара",
		GENITIVE = "коллекционной шапки повара",
		DATIVE = "коллекционной шапке повара",
		ACCUSATIVE = "коллекционную шапку повара",
		INSTRUMENTAL = "коллекционной шапкой повара",
		PREPOSITIONAL = "коллекционной шапке повара",
	)

/obj/item/clothing/head/collectable/paper
	name = "collectable paper hat"
	desc = "На вид обычная бумажная шляпа, но на самом деле это редкое коллекционное издание. Беречь от воды, огня и библиотекарей."
	icon_state = "paper"
	dog_fashion = /datum/dog_fashion/head

/obj/item/clothing/head/collectable/paper/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/paper::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная бумажная шляпа",
		GENITIVE = "коллекционной бумажной шляпы",
		DATIVE = "коллекционной бумажной шляпе",
		ACCUSATIVE = "коллекционную бумажную шляпу",
		INSTRUMENTAL = "коллекционной бумажной шляпой",
		PREPOSITIONAL = "коллекционной бумажной шляпе",
	)

/obj/item/clothing/head/collectable/tophat
	name = "collectable top hat"
	gender = MALE
	desc = "Цилиндр, которым могут похвастаться лишь самые солидные коллекционеры."
	icon_state = "tophat"
	item_state = "that"
	dog_fashion = /datum/dog_fashion/head

/obj/item/clothing/head/collectable/tophat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/tophat::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционный цилиндр",
		GENITIVE = "коллекционного цилиндра",
		DATIVE = "коллекционному цилиндру",
		ACCUSATIVE = "коллекционный цилиндр",
		INSTRUMENTAL = "коллекционным цилиндром",
		PREPOSITIONAL = "коллекционном цилиндре",
	)

/obj/item/clothing/head/collectable/captain
	name = "collectable captain's hat"
	desc = "С этой коллекционной фуражкой вы будете выглядеть почти как настоящий командир!"
	icon_state = "captain"
	item_state = "caphat"
	dog_fashion = /datum/dog_fashion/head/captain

/obj/item/clothing/head/collectable/captain/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/captain::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная фуражка капитана",
		GENITIVE = "коллекционной фуражки капитана",
		DATIVE = "коллекционной фуражке капитана",
		ACCUSATIVE = "коллекционную фуражку капитана",
		INSTRUMENTAL = "коллекционной фуражкой капитана",
		PREPOSITIONAL = "коллекционной фуражке капитана",
	)

/obj/item/clothing/head/collectable/police
	name = "collectable police officer's hat"
	desc = "Эта коллекционная фуражка подчёркивает: закон — это вы."
	icon_state = "policehelm"
	dog_fashion = /datum/dog_fashion/head/warden

/obj/item/clothing/head/collectable/police/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/police::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная фуражка полицейского",
		GENITIVE = "коллекционной фуражки полицейского",
		DATIVE = "коллекционной фуражке полицейского",
		ACCUSATIVE = "коллекционную фуражку полицейского",
		INSTRUMENTAL = "коллекционной фуражкой полицейского",
		PREPOSITIONAL = "коллекционной фуражке полицейского",
	)

/obj/item/clothing/head/collectable/beret
	name = "collectable beret"
	gender = MALE
	desc = "Коллекционный красный берет. Пахнет чесноком."
	icon_state = "beret"
	dog_fashion = /datum/dog_fashion/head/beret

/obj/item/clothing/head/collectable/beret/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/beret::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционный красный берет",
		GENITIVE = "коллекционного красного берета",
		DATIVE = "коллекционному красному берету",
		ACCUSATIVE = "коллекционный красный берет",
		INSTRUMENTAL = "коллекционным красным беретом",
		PREPOSITIONAL = "коллекционном красном берете",
	)

/obj/item/clothing/head/collectable/welding
	name = "collectable welding helmet"
	gender = MALE
	desc = "Коллекционный сварочный шлем. Теперь содержит на 80% меньше свинца! Не предназначен для сварки; используйте на свой страх и риск."
	icon_state = "welding"
	item_state = "welding"
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/mask.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/mask.dmi',
	)

/obj/item/clothing/head/collectable/welding/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/welding::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционный сварочный шлем",
		GENITIVE = "коллекционного сварочного шлема",
		DATIVE = "коллекционному сварочному шлему",
		ACCUSATIVE = "коллекционный сварочный шлем",
		INSTRUMENTAL = "коллекционным сварочным шлемом",
		PREPOSITIONAL = "коллекционном сварочном шлеме",
	)

/obj/item/clothing/head/collectable/flatcap
	name = "collectable flat cap"
	desc = "Редкая коллекционная фермерская кепка."
	icon_state = "flat_cap"
	item_state = "detective"

/obj/item/clothing/head/collectable/flatcap/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/flatcap::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная кепка фермера",
		GENITIVE = "коллекционной кепки фермера",
		DATIVE = "коллекционной кепке фермера",
		ACCUSATIVE = "коллекционную кепку фермера",
		INSTRUMENTAL = "коллекционной кепкой фермера",
		PREPOSITIONAL = "коллекционной кепке фермера",
	)

/obj/item/clothing/head/collectable/pirate
	name = "collectable pirate hat"
	desc = "Из вас получился бы отличный грозный пират Робертс!"
	icon_state = "pirate"
	item_state = "pirate"
	dog_fashion = /datum/dog_fashion/head/pirate

/obj/item/clothing/head/collectable/pirate/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/pirate::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная пиратская шляпа",
		GENITIVE = "коллекционной пиратской шляпы",
		DATIVE = "коллекционной пиратской шляпе",
		ACCUSATIVE = "коллекционную пиратскую шляпу",
		INSTRUMENTAL = "коллекционной пиратской шляпой",
		PREPOSITIONAL = "коллекционной пиратской шляпе",
	)

/obj/item/clothing/head/collectable/kitty
	name = "collectable kitty ears"
	gender = PLURAL
	desc = "Шерсть выглядит подозрительно настоящей."
	icon_state = "kitty"
	item_state = "kitty"
	dog_fashion = /datum/dog_fashion/head/kitty

/obj/item/clothing/head/collectable/kitty/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/kitty::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционные кошачьи ушки",
		GENITIVE = "коллекционных кошачьих ушек",
		DATIVE = "коллекционным кошачьим ушкам",
		ACCUSATIVE = "коллекционные кошачьи ушки",
		INSTRUMENTAL = "коллекционными кошачьими ушками",
		PREPOSITIONAL = "коллекционных кошачьих ушках",
	)

/obj/item/clothing/head/collectable/rabbitears
	name = "collectable rabbit ears"
	gender = PLURAL
	desc = "Приносят не столько удачи, сколько кроличья лапка!"
	icon_state = "bunny"
	item_state = "bunny"
	dog_fashion = /datum/dog_fashion/head/rabbit

/obj/item/clothing/head/collectable/rabbitears/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/rabbitears::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционные кроличьи ушки",
		GENITIVE = "коллекционных кроличьих ушек",
		DATIVE = "коллекционным кроличьим ушкам",
		ACCUSATIVE = "коллекционные кроличьи ушки",
		INSTRUMENTAL = "коллекционными кроличьими ушками",
		PREPOSITIONAL = "коллекционных кроличьих ушках",
	)

/obj/item/clothing/head/collectable/wizard
	name = "collectable wizard's hat"
	desc = "Примечание: любые приобретённые при ношении этой шляпы магические способности — чистое совпадение."
	icon_state = "wizard"
	dog_fashion = /datum/dog_fashion/head/blue_wizard

/obj/item/clothing/head/collectable/wizard/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/wizard::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная шляпа волшебника",
		GENITIVE = "коллекционной шляпы волшебника",
		DATIVE = "коллекционной шляпе волшебника",
		ACCUSATIVE = "коллекционную шляпу волшебника",
		INSTRUMENTAL = "коллекционной шляпой волшебника",
		PREPOSITIONAL = "коллекционной шляпе волшебника",
	)

/obj/item/clothing/head/collectable/hardhat
	name = "collectable hard hat"
	desc = "Не обеспечивает ни защиты, ни освещения, зато очень эффектно выглядит!"
	icon_state = "hardhat0_yellow"
	item_state = "hardhat0_yellow"
	dog_fashion = /datum/dog_fashion/head

/obj/item/clothing/head/collectable/hardhat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/hardhat::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная каска",
		GENITIVE = "коллекционной каски",
		DATIVE = "коллекционной каске",
		ACCUSATIVE = "коллекционную каску",
		INSTRUMENTAL = "коллекционной каской",
		PREPOSITIONAL = "коллекционной каске",
	)

/obj/item/clothing/head/collectable/HoS
	name = "collectable HoS hat"
	desc = "Теперь и вы можете избивать заключённых, выносить нелепые приговоры и арестовывать без причины!"
	icon_state = "hoscap"

/obj/item/clothing/head/collectable/HoS/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/HoS::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная фуражка главы службы безопасности",
		GENITIVE = "коллекционной фуражки главы службы безопасности",
		DATIVE = "коллекционной фуражке главы службы безопасности",
		ACCUSATIVE = "коллекционную фуражку главы службы безопасности",
		INSTRUMENTAL = "коллекционной фуражкой главы службы безопасности",
		PREPOSITIONAL = "коллекционной фуражке главы службы безопасности",
	)

/obj/item/clothing/head/collectable/HoP
	name = "collectable HoP hat"
	desc = "Теперь ваша очередь требовать кипы документов, подписей и печатей и нанимать ещё больше клоунов. Документы, пожалуйста!"
	icon_state = "hopcap"
	dog_fashion = /datum/dog_fashion/head/hop

/obj/item/clothing/head/collectable/HoP/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/HoP::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционная фуражка главы персонала",
		GENITIVE = "коллекционной фуражки главы персонала",
		DATIVE = "коллекционной фуражке главы персонала",
		ACCUSATIVE = "коллекционную фуражку главы персонала",
		INSTRUMENTAL = "коллекционной фуражкой главы персонала",
		PREPOSITIONAL = "коллекционной фуражке главы персонала",
	)

/obj/item/clothing/head/collectable/thunderdome
	name = "collectable Thunderdome helmet"
	gender = MALE
	desc = "Вперёд, красные! То есть зелёные! Нет, красные!"
	icon_state = "thunderdome"
	item_state = "thunderdome"

/obj/item/clothing/head/collectable/thunderdome/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/thunderdome::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционный шлем Тандердома",
		GENITIVE = "коллекционного шлема Тандердома",
		DATIVE = "коллекционному шлему Тандердома",
		ACCUSATIVE = "коллекционный шлем Тандердома",
		INSTRUMENTAL = "коллекционным шлемом Тандердома",
		PREPOSITIONAL = "коллекционном шлеме Тандердома",
	)

/obj/item/clothing/head/collectable/swat
	name = "collectable SWAT helmet"
	gender = MALE
	desc = "Теперь и вы можете почувствовать себя бойцом отряда смерти!"
	icon_state = "swat"
	item_state = "swat"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/collectable/swat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/collectable/swat::name)
		return alist()
	return alist(
		NOMINATIVE = "коллекционный шлем SWAT",
		GENITIVE = "коллекционного шлема SWAT",
		DATIVE = "коллекционному шлему SWAT",
		ACCUSATIVE = "коллекционный шлем SWAT",
		INSTRUMENTAL = "коллекционным шлемом SWAT",
		PREPOSITIONAL = "коллекционном шлеме SWAT",
	)
