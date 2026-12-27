/obj/item/paintkit //Please don't use this for anything, it's a base type for custom mech paintjobs.
	name = "mecha customisation kit"
	desc = "A generic kit containing all the needed tools and parts to turn a mech into another mech."
	icon = 'icons/obj/paintkit.dmi'
	icon_state = "paintkit" //What sprite will your paintkit use?

	var/new_name = "mech"    //What is the variant called?
	var/new_desc = "A mech." //How is the new mech described?
	var/new_icon = "ripley"  //What base icon will the new mech use?
	var/removable = null     //Can the kit be removed?
	var/allowed_types = NONE //Types of mech that the kit will work on.

	/// if there it is, instead of replacing initial_icon, will just add this before icon_state
	var/new_prefix
	/// if there it is, instead of replacing name, will just add this before name
	var/name_prefix
	/// if it contains an icon_state for a specific mech type, then instead of adding a prefix or replacing it with a general paintkit icon, take the initial_icon from here
	var/list/icon_states = list()

//If you want to add new paintkit, grab a paintkit sprite from: "icons/obj/paintkit.dmi" or make a new one
//Then throw the sprites of the new mecha skin to the "icons/obj/mecha/mecha.dmi and add a new object below"

/obj/item/paintkit/ripley_titansfist
	name = "APLU \"Titan's Fist\" customisation kit"
	gender = MALE
	icon_state = "paintkit_titan"
	desc = "Набор инструментов и деталей для оформления \"Рипли\" в облике рабочего экзоскелета \"Кулак титана\"."

	new_name = "APLU \"Titan's Fist\""
	new_desc = "This ordinary mining Ripley has been customized to look like a unit of the Titans Fist."
	new_icon = "titan"
	allowed_types = MECH_TYPE_RIPLEY

/// Returns the six default Russian case forms.
/obj/item/paintkit/ripley_titansfist/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски АТМЕ \"Кулак титана\"",
		GENITIVE = "набора окраски АТМЕ \"Кулак титана\"",
		DATIVE = "набору окраски АТМЕ \"Кулак титана\"",
		ACCUSATIVE = "набор окраски АТМЕ \"Кулак титана\"",
		INSTRUMENTAL = "набором окраски АТМЕ \"Кулак титана\"",
		PREPOSITIONAL = "наборе окраски АТМЕ \"Кулак титана\"",
	)

/obj/item/paintkit/ripley_mercenary
	name = "APLU \"Strike the Earth!\" customisation kit"
	gender = MALE
	icon_state = "paintkit_earth"
	desc = "Набор для оформления \"Рипли\" в облике старого АТМЕ наёмников."

	new_name = "APLU \"Strike the Earth!\""
	new_desc = "Looks like an over worked, under maintained Ripley with some horrific damage."
	new_icon = "earth"
	allowed_types = MECH_TYPE_RIPLEY

/// Returns the six default Russian case forms.
/obj/item/paintkit/ripley_mercenary/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски АТМЕ \"Бей по земле!\"",
		GENITIVE = "набора окраски АТМЕ \"Бей по земле!\"",
		DATIVE = "набору окраски АТМЕ \"Бей по земле!\"",
		ACCUSATIVE = "набор окраски АТМЕ \"Бей по земле!\"",
		INSTRUMENTAL = "набором окраски АТМЕ \"Бей по земле!\"",
		PREPOSITIONAL = "наборе окраски АТМЕ \"Бей по земле!\"",
	)

/obj/item/paintkit/gygax_syndie
	name = "Syndicate Gygax customisation kit"
	gender = MALE
	icon_state = "paintkit_Black"
	desc = "Весьма подозрительный набор для оформления \"Гигакса\" в облике печально известного \"Тёмного Гигакса\"."

	new_name = "Black Gygax"
	new_desc = "Why does this thing have a Syndicate logo on it? Wait a second..."
	new_icon = "gygax_black"
	allowed_types = MECH_TYPE_GYGAX

/// Returns the six default Russian case forms.
/obj/item/paintkit/gygax_syndie/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Тёмный Гигакс\"",
		GENITIVE = "набора окраски \"Тёмный Гигакс\"",
		DATIVE = "набору окраски \"Тёмный Гигакс\"",
		ACCUSATIVE = "набор окраски \"Тёмный Гигакс\"",
		INSTRUMENTAL = "набором окраски \"Тёмный Гигакс\"",
		PREPOSITIONAL = "наборе окраски \"Тёмный Гигакс\"",
	)

/obj/item/paintkit/gygax_alt
	name = "Old gygax customisation kit"
	gender = MALE
	icon_state = "paintkit_alt"
	desc = "Набор для придания \"Гигаксу\" облика устаревшей модели. Зачем вам это?"

	new_name = "Old Gygax"
	new_desc = "An outdated security exosuit. It is a real achievement to find a preserved exosuit of this model."
	new_icon = "gygax_alt"
	allowed_types = MECH_TYPE_GYGAX

/// Returns the six default Russian case forms.
/obj/item/paintkit/gygax_alt/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Старый Гигакс\"",
		GENITIVE = "набора окраски \"Старый Гигакс\"",
		DATIVE = "набору окраски \"Старый Гигакс\"",
		ACCUSATIVE = "набор окраски \"Старый Гигакс\"",
		INSTRUMENTAL = "набором окраски \"Старый Гигакс\"",
		PREPOSITIONAL = "наборе окраски \"Старый Гигакс\"",
	)

/obj/item/paintkit/ripley_red
	name = "APLU \"Firestarter\" customisation kit"
	gender = MALE
	icon_state = "paintkit_red"
	desc = "Набор для придания \"Рипли\" облика АТМЕ \"Поджигатель\"."

	new_name = "APLU \"Firestarter\""
	new_desc = "A standard APLU exosuit with stylish orange flame decals."
	new_icon = "ripley_flames_red"
	allowed_types = MECH_TYPE_RIPLEY

/// Returns the six default Russian case forms.
/obj/item/paintkit/ripley_red/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски АТМЕ \"Поджигатель\"",
		GENITIVE = "набора окраски АТМЕ \"Поджигатель\"",
		DATIVE = "набору окраски АТМЕ \"Поджигатель\"",
		ACCUSATIVE = "набор окраски АТМЕ \"Поджигатель\"",
		INSTRUMENTAL = "набором окраски АТМЕ \"Поджигатель\"",
		PREPOSITIONAL = "наборе окраски АТМЕ \"Поджигатель\"",
	)

/obj/item/paintkit/firefighter_Hauler
	name = "APLU \"Hauler\" customisation kit"
	gender = MALE
	icon_state = "paintkit_hauler"
	desc = "Набор для оформления \"Рипли\" в облике старого инженерного экзоскелета \"Тягач\"."

	new_name = "APLU \"Hauler\""
	new_desc = "An old engineering exosuit. For lovers of classics."
	new_icon = "hauler"
	allowed_types = MECH_TYPE_RIPLEY

/// Returns the six default Russian case forms.
/obj/item/paintkit/firefighter_Hauler/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски АТМЕ \"Тягач\"",
		GENITIVE = "набора окраски АТМЕ \"Тягач\"",
		DATIVE = "набору окраски АТМЕ \"Тягач\"",
		ACCUSATIVE = "набор окраски АТМЕ \"Тягач\"",
		INSTRUMENTAL = "набором окраски АТМЕ \"Тягач\"",
		PREPOSITIONAL = "наборе окраски АТМЕ \"Тягач\"",
	)

/obj/item/paintkit/durand_shire
	name = "Durand \"Shire\" modification kit"
	gender = MALE
	icon_state = "paintkit_shire"
	desc = "Набор для придания \"Дюрану\" облика невероятно тяжёлой боевой машины \"Шир\"."

	new_name = "Shire"
	new_desc = "An incredibly heavy-duty war machine derived from an Interstellar War design."
	new_icon = "shire"
	allowed_types = MECH_TYPE_DURAND

/// Returns the six default Russian case forms.
/obj/item/paintkit/durand_shire/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Дюран: Шир\"",
		GENITIVE = "набора окраски \"Дюран: Шир\"",
		DATIVE = "набору окраски \"Дюран: Шир\"",
		ACCUSATIVE = "набор окраски \"Дюран: Шир\"",
		INSTRUMENTAL = "набором окраски \"Дюран: Шир\"",
		PREPOSITIONAL = "наборе окраски \"Дюран: Шир\"",
	)

/obj/item/paintkit/durand_executor
	name = "Durand \"Executioner\" modification kit"
	gender = MALE
	icon_state = "paintkit_executor"
	desc = "Набор для придания \"Дюрану\" облика священной машины гибели и очищения! За Человечество! За Императора!"

	new_name = "mk.V Executioner"
	new_desc = "Dreadnought of the Executioner Order, heavy fire support configuration, made for purge evil and heretics."
	new_icon = "executor"
	allowed_types = MECH_TYPE_DURAND

/// Returns the six default Russian case forms.
/obj/item/paintkit/durand_executor/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Дюран: Палач\"",
		GENITIVE = "набора окраски \"Дюран: Палач\"",
		DATIVE = "набору окраски \"Дюран: Палач\"",
		ACCUSATIVE = "набор окраски \"Дюран: Палач\"",
		INSTRUMENTAL = "набором окраски \"Дюран: Палач\"",
		PREPOSITIONAL = "наборе окраски \"Дюран: Палач\"",
	)

/obj/item/paintkit/firefighter_zairjah
	name = "APLU \"Zairjah\" customisation kit"
	gender = MALE
	icon_state = "paintkit_zairjah"
	desc = "Набор для оформления \"Огнеборца\" в облике необычного шахтёрского экзоскелета."

	new_name = "APLU \"Zairjah\""
	new_desc = "A mining mecha of custom design, a closed cockpit with powerloader appendages."
	new_icon = "ripley_zairjah"
	allowed_types = MECH_TYPE_RIPLEY

/// Returns the six default Russian case forms.
/obj/item/paintkit/firefighter_zairjah/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски АТМЕ \"Зайрджах\"",
		GENITIVE = "набора окраски АТМЕ \"Зайрджах\"",
		DATIVE = "набору окраски АТМЕ \"Зайрджах\"",
		ACCUSATIVE = "набор окраски АТМЕ \"Зайрджах\"",
		INSTRUMENTAL = "набором окраски АТМЕ \"Зайрджах\"",
		PREPOSITIONAL = "наборе окраски АТМЕ \"Зайрджах\"",
	)

/obj/item/paintkit/firefighter_combat
	name = "APLU \"Combat Ripley\" customisation kit"
	gender = MALE
	icon_state = "paintkit_combat"
	desc = "Набор для придания \"Огнеборцу\" облика настоящего боевого экзоскелета. Вооружение в комплект не входит!"

	new_name = "APLU \"Combat Ripley\""
	new_desc = "Wait a second, why does his equipment slots spark so dangerously?"
	new_icon = "combatripley"
	allowed_types = MECH_TYPE_RIPLEY

/// Returns the six default Russian case forms.
/obj/item/paintkit/firefighter_combat/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски АТМЕ \"Боевой Рипли\"",
		GENITIVE = "набора окраски АТМЕ \"Боевой Рипли\"",
		DATIVE = "набору окраски АТМЕ \"Боевой Рипли\"",
		ACCUSATIVE = "набор окраски АТМЕ \"Боевой Рипли\"",
		INSTRUMENTAL = "набором окраски АТМЕ \"Боевой Рипли\"",
		PREPOSITIONAL = "наборе окраски АТМЕ \"Боевой Рипли\"",
	)

/obj/item/paintkit/firefighter_Reaper
	name = "APLU \"Reaper\" customisation kit"
	gender = MALE
	icon_state = "paintkit_death"
	desc = "Набор для оформления \"Огнеборца\" в облике знаменитого \"Рипли\" Отряда смерти!"

	new_name = "APLU \"Reaper\""
	new_desc = "OH SHIT IT'S THE DEATHSQUAD WE'RE ALL GONNA D- Stop, it's just a painted firefighter."
	new_icon = "deathripley"
	allowed_types = MECH_TYPE_RIPLEY

/// Returns the six default Russian case forms.
/obj/item/paintkit/firefighter_Reaper/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски АТМЕ \"Жнец\"",
		GENITIVE = "набора окраски АТМЕ \"Жнец\"",
		DATIVE = "набору окраски АТМЕ \"Жнец\"",
		ACCUSATIVE = "набор окраски АТМЕ \"Жнец\"",
		INSTRUMENTAL = "набором окраски АТМЕ \"Жнец\"",
		PREPOSITIONAL = "наборе окраски АТМЕ \"Жнец\"",
	)

/obj/item/paintkit/odysseus_hermes
	name = "Odysseus \"Hermes\" customisation kit"
	gender = MALE
	icon_state = "paintkit_hermes"
	desc = "Набор для придания \"Одиссею\" облика подводного экзоскелета инопланетного вида."

	new_name = "Hermes"
	new_desc = "Heavy-duty diving exosuit developed and produced for for highly specialized underwater operations. How did he end up here?"
	new_icon = "hermes"
	allowed_types = MECH_TYPE_ODYSSEUS

/// Returns the six default Russian case forms.
/obj/item/paintkit/odysseus_hermes/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Одиссей: Гермес\"",
		GENITIVE = "набора окраски \"Одиссей: Гермес\"",
		DATIVE = "набору окраски \"Одиссей: Гермес\"",
		ACCUSATIVE = "набор окраски \"Одиссей: Гермес\"",
		INSTRUMENTAL = "набором окраски \"Одиссей: Гермес\"",
		PREPOSITIONAL = "наборе окраски \"Одиссей: Гермес\"",
	)

/obj/item/paintkit/durand_unathi
	name = "Durand \"Kharn MK. IV\" customisation kit"
	gender = MALE
	icon_state = "paintkit_unathi"
	desc = "Набор для оформления \"Дюрана\" в облике экзоскелета, похожего на инопланетную ящерицу."

	new_name = "Kharn MK. IV"
	new_desc = "My life for the empress!"
	new_icon = "unathi"
	allowed_types = MECH_TYPE_DURAND

/// Returns the six default Russian case forms.
/obj/item/paintkit/durand_unathi/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Дюран: Кхарн, мод. IV\"",
		GENITIVE = "набора окраски \"Дюран: Кхарн, мод. IV\"",
		DATIVE = "набору окраски \"Дюран: Кхарн, мод. IV\"",
		ACCUSATIVE = "набор окраски \"Дюран: Кхарн, мод. IV\"",
		INSTRUMENTAL = "набором окраски \"Дюран: Кхарн, мод. IV\"",
		PREPOSITIONAL = "наборе окраски \"Дюран: Кхарн, мод. IV\"",
	)

/obj/item/paintkit/phazon_imperion
	name = "Phazon \"Imperion\" customisation kit"
	gender = MALE
	icon_state = "paintkit_imperon"
	desc = "Набор для придания и без того дорогому \"Фазону\" облика ещё более дорогого и продвинутого \"Империона\"."

	new_name = "Imperion"
	new_desc = "The pinnacle of scientific research and pride of Nanotrasen, it uses cutting edge bluespace technology and expensive materials."
	new_icon = "imperion"
	allowed_types = MECH_TYPE_PHAZON

/// Returns the six default Russian case forms.
/obj/item/paintkit/phazon_imperion/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Фазон: Империон\"",
		GENITIVE = "набора окраски \"Фазон: Империон\"",
		DATIVE = "набору окраски \"Фазон: Империон\"",
		ACCUSATIVE = "набор окраски \"Фазон: Империон\"",
		INSTRUMENTAL = "набором окраски \"Фазон: Империон\"",
		PREPOSITIONAL = "наборе окраски \"Фазон: Империон\"",
	)

/obj/item/paintkit/phazon_janus
	name = "Phazon \"Janus\" customisation kit"
	gender = MALE
	icon_state = "paintkit_janus"
	desc = "Набор для оформления \"Фазона\" в более тёмном и дорогом облике."

	new_name = "Janus"
	new_desc = "The pinnacle of scientific research and pride of Nanotrasen, it uses cutting edge bluespace technology and expensive materials."
	new_icon = "janus"
	allowed_types = MECH_TYPE_PHAZON

/// Returns the six default Russian case forms.
/obj/item/paintkit/phazon_janus/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Фазон: Янус\"",
		GENITIVE = "набора окраски \"Фазон: Янус\"",
		DATIVE = "набору окраски \"Фазон: Янус\"",
		ACCUSATIVE = "набор окраски \"Фазон: Янус\"",
		INSTRUMENTAL = "набором окраски \"Фазон: Янус\"",
		PREPOSITIONAL = "наборе окраски \"Фазон: Янус\"",
	)

/obj/item/paintkit/phazon_plazmus
	name = "Phazon \"Plazmus\" customisation kit"
	gender = MALE
	icon_state = "paintkit_plazmus"
	desc = "Набор для окраски \"Фазона\" в фиолетовый цвет."

	new_name = "Plazmus"
	new_desc = "So, you combined two of the most dangerous technologies into this thing?"
	new_icon = "plazmus"
	allowed_types = MECH_TYPE_PHAZON

/// Returns the six default Russian case forms.
/obj/item/paintkit/phazon_plazmus/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Фазон: Плазмус\"",
		GENITIVE = "набора окраски \"Фазон: Плазмус\"",
		DATIVE = "набору окраски \"Фазон: Плазмус\"",
		ACCUSATIVE = "набор окраски \"Фазон: Плазмус\"",
		INSTRUMENTAL = "набором окраски \"Фазон: Плазмус\"",
		PREPOSITIONAL = "наборе окраски \"Фазон: Плазмус\"",
	)

/obj/item/paintkit/phazon_blanco
	name = "Phazon \"Blanco\" customisation kit"
	gender = MALE
	icon_state = "paintkit_white"
	desc = "Набор для окраски \"Фазона\" в белый цвет."

	new_name = "Blanco"
	new_desc = "It took more than six months of work to find the perfect pastel colors for this mech"
	new_icon = "phazon_blanco"
	allowed_types = MECH_TYPE_PHAZON

/// Returns the six default Russian case forms.
/obj/item/paintkit/phazon_blanco/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Фазон: Бланко\"",
		GENITIVE = "набора окраски \"Фазон: Бланко\"",
		DATIVE = "набору окраски \"Фазон: Бланко\"",
		ACCUSATIVE = "набор окраски \"Фазон: Бланко\"",
		INSTRUMENTAL = "набором окраски \"Фазон: Бланко\"",
		PREPOSITIONAL = "наборе окраски \"Фазон: Бланко\"",
	)

/obj/item/paintkit/firefighter_aluminizer
	name = "APLU \"Aluminizer\" customisation kit"
	gender = MALE
	desc = "Набор для окраски \"Огнеборца\" в белый цвет."

	new_name = "Aluminizer"
	new_desc = "Did you just painted your Ripley white? It looks good."
	new_icon = "aluminizer"
	allowed_types = MECH_TYPE_RIPLEY

/// Returns the six default Russian case forms.
/obj/item/paintkit/firefighter_aluminizer/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски АТМЕ \"Алюминизатор\"",
		GENITIVE = "набора окраски АТМЕ \"Алюминизатор\"",
		DATIVE = "набору окраски АТМЕ \"Алюминизатор\"",
		ACCUSATIVE = "набор окраски АТМЕ \"Алюминизатор\"",
		INSTRUMENTAL = "набором окраски АТМЕ \"Алюминизатор\"",
		PREPOSITIONAL = "наборе окраски АТМЕ \"Алюминизатор\"",
	)

/obj/item/paintkit/odysseus_death
	name = "Odysseus \"Reaper\" customisation kit"
	gender = MALE
	icon_state = "paintkit_death"
	desc = "Набор для придания \"Одиссею\" устрашающего облика."

	new_name = "Reaper"
	new_desc = "OH SHIT IT'S THE DEATHSQUAD WE'RE ALL GONNA... get a bad medical treatment?"
	new_icon = "murdysseus"
	allowed_types = MECH_TYPE_ODYSSEUS

/// Returns the six default Russian case forms.
/obj/item/paintkit/odysseus_death/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Одиссей: Жнец\"",
		GENITIVE = "набора окраски \"Одиссей: Жнец\"",
		DATIVE = "набору окраски \"Одиссей: Жнец\"",
		ACCUSATIVE = "набор окраски \"Одиссей: Жнец\"",
		INSTRUMENTAL = "набором окраски \"Одиссей: Жнец\"",
		PREPOSITIONAL = "наборе окраски \"Одиссей: Жнец\"",
	)

/obj/item/paintkit/durand_soviet
	name = "Durand \"Dollhouse\" customisation kit"
	gender = MALE
	icon_state = "paintkit_doll"
	desc = "Набор для оформления \"Дюрана\" в облике советского экзоскелета. Слава космической России!"

	new_name = "Doll House"
	new_desc = "A extremely heavy-duty combat mech designed in USSP. Glory to Space Russia!"
	new_icon = "dollhouse"
	allowed_types = MECH_TYPE_DURAND

/// Returns the six default Russian case forms.
/obj/item/paintkit/durand_soviet/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Дюран: Кукольный домик\"",
		GENITIVE = "набора окраски \"Дюран: Кукольный домик\"",
		DATIVE = "набору окраски \"Дюран: Кукольный домик\"",
		ACCUSATIVE = "набор окраски \"Дюран: Кукольный домик\"",
		INSTRUMENTAL = "набором окраски \"Дюран: Кукольный домик\"",
		PREPOSITIONAL = "наборе окраски \"Дюран: Кукольный домик\"",
	)

/obj/item/paintkit/clarke_orangey
	name = "Clarke \"Orangey\" customisation kit"
	gender = MALE
	icon_state = "paintkit_red"
	desc = "Набор для окраски \"Кларка\" в оранжевый цвет."

	new_name = "Orangey"
	new_desc = "Did you just painted your Clarke orange? It looks quite nice."
	new_icon = "orangey"
	allowed_types = MECH_TYPE_CLARKE

/// Returns the six default Russian case forms.
/obj/item/paintkit/clarke_orangey/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Кларк: Оранжевый\"",
		GENITIVE = "набора окраски \"Кларк: Оранжевый\"",
		DATIVE = "набору окраски \"Кларк: Оранжевый\"",
		ACCUSATIVE = "набор окраски \"Кларк: Оранжевый\"",
		INSTRUMENTAL = "набором окраски \"Кларк: Оранжевый\"",
		PREPOSITIONAL = "наборе окраски \"Кларк: Оранжевый\"",
	)

/obj/item/paintkit/clarke_spiderclarke
	name = "Clarke \"Spiderclarke\" customisation kit"
	gender = MALE
	icon_state = "paintkit_spider"
	desc = "Набор для превращения \"Кларка\" в жуткое... нечто."

	new_name = "Spiderclarke"
	new_desc = "Heavy mining exo-suit coated with chitin. Isn't that a giant spider's scalp on his visor?"
	new_icon = "spiderclarke"
	allowed_types = MECH_TYPE_CLARKE

/// Returns the six default Russian case forms.
/obj/item/paintkit/clarke_spiderclarke/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Кларк-паук\"",
		GENITIVE = "набора окраски \"Кларк-паук\"",
		DATIVE = "набору окраски \"Кларк-паук\"",
		ACCUSATIVE = "набор окраски \"Кларк-паук\"",
		INSTRUMENTAL = "набором окраски \"Кларк-паук\"",
		PREPOSITIONAL = "наборе окраски \"Кларк-паук\"",
	)

/obj/item/paintkit/gygax_pobeda
	name = "Gygax \"Pobeda\" customisation kit"
	gender = MALE
	icon_state = "paintkit_pobeda"
	desc = "Набор для придания \"Гигаксу\" облика советского экзоскелета."

	new_name = "Pobeda"
	new_desc = "A heavy-duty old Gygax designed and painted in USSP. Glory to Space Russia!"
	new_icon = "pobeda"
	allowed_types = MECH_TYPE_GYGAX

/// Returns the six default Russian case forms.
/obj/item/paintkit/gygax_pobeda/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Гигакс: Победа\"",
		GENITIVE = "набора окраски \"Гигакс: Победа\"",
		DATIVE = "набору окраски \"Гигакс: Победа\"",
		ACCUSATIVE = "набор окраски \"Гигакс: Победа\"",
		INSTRUMENTAL = "набором окраски \"Гигакс: Победа\"",
		PREPOSITIONAL = "наборе окраски \"Гигакс: Победа\"",
	)

/obj/item/paintkit/gygax_white
	name = "White Gygax customisation kit"
	gender = MALE
	icon_state = "paintkit_white"
	desc = "Набор для окраски \"Гигакса\" в белый цвет."

	new_name = "White Gygax"
	new_desc = "Did you just painted your Gygax white? I like it."
	new_icon = "medigax"
	allowed_types = MECH_TYPE_GYGAX

/// Returns the six default Russian case forms.
/obj/item/paintkit/gygax_white/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Белый Гигакс\"",
		GENITIVE = "набора окраски \"Белый Гигакс\"",
		DATIVE = "набору окраски \"Белый Гигакс\"",
		ACCUSATIVE = "набор окраски \"Белый Гигакс\"",
		INSTRUMENTAL = "набором окраски \"Белый Гигакс\"",
		PREPOSITIONAL = "наборе окраски \"Белый Гигакс\"",
	)

/obj/item/paintkit/gygax_medgax
	name = "Gygax \"medgax\" customisation kit"
	gender = MALE
	icon_state = "paintkit_white"
	desc = "Набор для придания \"Гигаксу\" облика старой \"медицинской\" модели."

	new_name = "Medgax"
	new_desc = "OH SHIT THERE IS A COMBAT MECH IN THE HOSPITAL IT'S GONNA KILL US"
	new_icon = "medgax"
	allowed_types = MECH_TYPE_GYGAX

/// Returns the six default Russian case forms.
/obj/item/paintkit/gygax_medgax/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Гигакс: Медгакс\"",
		GENITIVE = "набора окраски \"Гигакс: Медгакс\"",
		DATIVE = "набору окраски \"Гигакс: Медгакс\"",
		ACCUSATIVE = "набор окраски \"Гигакс: Медгакс\"",
		INSTRUMENTAL = "набором окраски \"Гигакс: Медгакс\"",
		PREPOSITIONAL = "наборе окраски \"Гигакс: Медгакс\"",
	)

/obj/item/paintkit/lockermech_syndie
	name = "Syndie Locker Mech customisation kit"
	icon_state = "paintkit_syndie"
	desc = "A kit containing all the needed tools and parts to turn a Locker Mech into a Syndie Locker Mech!."

	new_name = "Syndie Locker Mech"
	new_desc = "Dark-red painted locker mech. The paint is still wet."
	new_icon = "syndielockermech"
	allowed_types = MECH_TYPE_LOCKER

/obj/item/paintkit/gygax_pirate
	name = "Pirate Gygax customisation kit"
	gender = MALE
	icon_state = "paintkit_pirate"
	desc = "Набор для оформления \"Гигакса\" в пиратском стиле."

	new_name = "Pirate Gygax"
	new_icon = "piratgygax"
	allowed_types = MECH_TYPE_GYGAX

/// Returns the six default Russian case forms.
/obj/item/paintkit/gygax_pirate/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Пиратский Гигакс\"",
		GENITIVE = "набора окраски \"Пиратский Гигакс\"",
		DATIVE = "набору окраски \"Пиратский Гигакс\"",
		ACCUSATIVE = "набор окраски \"Пиратский Гигакс\"",
		INSTRUMENTAL = "набором окраски \"Пиратский Гигакс\"",
		PREPOSITIONAL = "наборе окраски \"Пиратский Гигакс\"",
	)

/obj/item/paintkit/lockermech_pirate
	name = "Pirate Locker Mech customisation kit"
	icon_state = "paintkit_pirate1"
	desc = "A kit containing all the needed tools and parts to turn a Locker Mech into a Pirate!."

	new_name = "Pirate Locker Mech"
	new_icon = "piratlockermech"
	allowed_types = MECH_TYPE_LOCKER

/obj/item/paintkit/durand_pirate
	name = "Pirate Durand customisation kit"
	gender = MALE
	icon_state = "paintkit_pirate"
	desc = "Набор для оформления \"Дюрана\" в пиратском стиле."

	new_name = "Pirate Durand"
	new_icon = "piratdurand"
	allowed_types = MECH_TYPE_DURAND

/// Returns the six default Russian case forms.
/obj/item/paintkit/durand_pirate/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Пиратский Дюран\"",
		GENITIVE = "набора окраски \"Пиратский Дюран\"",
		DATIVE = "набору окраски \"Пиратский Дюран\"",
		ACCUSATIVE = "набор окраски \"Пиратский Дюран\"",
		INSTRUMENTAL = "набором окраски \"Пиратский Дюран\"",
		PREPOSITIONAL = "наборе окраски \"Пиратский Дюран\"",
	)

/obj/item/paintkit/mauler_pirate
	name = "Pirate Mauler customisation kit"
	icon_state = "paintkit_pirate"
	desc = "A kit containing all the needed tools and parts to turn a Mauler into a Pirate"

	new_name = "Pirate Mauler"
	new_icon = "piratmauler"
	allowed_types = MECH_TYPE_MARAUDER

/obj/item/paintkit/lockermech_nt
	name = "NT Special Locker Mech customisation kit"
	icon_state = "paintkit_nt1"
	desc = "A kit containing all the needed tools and parts to show that Locker Mech it is the property of NT."

	new_name = "NT Special Locker Mech"
	new_icon = "ntlockermech"
	allowed_types = MECH_TYPE_LOCKER

/obj/item/paintkit/durand_nt
	name = "NT Special Durand customisation kit"
	gender = MALE
	icon_state = "paintkit_nt"
	desc = "Набор фирменной окраски, подчёркивающей принадлежность \"Дюрана\" корпорации \"Нанотрейзен\"."

	new_name = "NT Special Durand"
	new_icon = "ntdurand"
	allowed_types = MECH_TYPE_DURAND

/// Returns the six default Russian case forms.
/obj/item/paintkit/durand_nt/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Дюран НТ\"",
		GENITIVE = "набора окраски \"Дюран НТ\"",
		DATIVE = "набору окраски \"Дюран НТ\"",
		ACCUSATIVE = "набор окраски \"Дюран НТ\"",
		INSTRUMENTAL = "набором окраски \"Дюран НТ\"",
		PREPOSITIONAL = "наборе окраски \"Дюран НТ\"",
	)

/obj/item/paintkit/ripley_nt
	name = "NT Special APLU customisation kit"
	gender = MALE
	icon_state = "paintkit_nt"
	desc = "Набор фирменной окраски, подчёркивающей принадлежность АТМЕ корпорации \"Нанотрейзен\"."

	new_name = "NT Special APLU"
	new_icon = "ntripley"
	allowed_types = MECH_TYPE_RIPLEY

/// Returns the six default Russian case forms.
/obj/item/paintkit/ripley_nt/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски АТМЕ \"Нанотрейзен\"",
		GENITIVE = "набора окраски АТМЕ \"Нанотрейзен\"",
		DATIVE = "набору окраски АТМЕ \"Нанотрейзен\"",
		ACCUSATIVE = "набор окраски АТМЕ \"Нанотрейзен\"",
		INSTRUMENTAL = "набором окраски АТМЕ \"Нанотрейзен\"",
		PREPOSITIONAL = "наборе окраски АТМЕ \"Нанотрейзен\"",
	)

/obj/item/paintkit/phazon_nt
	name = "NT Special Phazon customisation kit"
	gender = MALE
	icon_state = "paintkit_nt"
	desc = "Набор фирменной окраски, подчёркивающей принадлежность \"Фазона\" корпорации \"Нанотрейзен\"."

	new_name = "NT Special Phazon"
	new_icon = "ntphazon"
	allowed_types = MECH_TYPE_PHAZON

/// Returns the six default Russian case forms.
/obj/item/paintkit/phazon_nt/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Фазон НТ\"",
		GENITIVE = "набора окраски \"Фазон НТ\"",
		DATIVE = "набору окраски \"Фазон НТ\"",
		ACCUSATIVE = "набор окраски \"Фазон НТ\"",
		INSTRUMENTAL = "набором окраски \"Фазон НТ\"",
		PREPOSITIONAL = "наборе окраски \"Фазон НТ\"",
	)

/obj/item/paintkit/ashed
	name = "Ashed customisation kit"
	gender = MALE
	icon_state = "paintkit_ash"
	desc = "Набор, позволяющий вам переделать многие экзокостюмы в их более шахтёрский аналог! По крайней мере, расцветкой."

	new_name = "Ashed Mech"
	name_prefix = "Ashed"
	allowed_types = MECH_TYPE_RIPLEY|MECH_TYPE_GYGAX|MECH_TYPE_DURAND|MECH_TYPE_PHAZON

/// Returns the six default Russian case forms.
/obj/item/paintkit/ashed/get_ru_names()
	return alist(
		NOMINATIVE = "набор окраски \"Пепельный\"",
		GENITIVE = "набора окраски \"Пепельный\"",
		DATIVE = "набору окраски \"Пепельный\"",
		ACCUSATIVE = "набор окраски \"Пепельный\"",
		INSTRUMENTAL = "набором окраски \"Пепельный\"",
		PREPOSITIONAL = "наборе окраски \"Пепельный\"",
	)

/obj/item/paintkit/ashed/Initialize(mapload)
	. = ..()
	icon_states["[MECH_TYPE_RIPLEY]"] = "ashedripley"
	icon_states["[MECH_TYPE_GYGAX]"] = "ashedgygax"
	icon_states["[MECH_TYPE_DURAND]"] = "asheddurand"
	icon_states["[MECH_TYPE_PHAZON]"]= "ashedphazon"

/obj/item/paintkit/lockermech_ashed
	name = "Ashed customisation kit"
	icon_state = "paintkit_ash"
	desc = "Набор, позволяющий вам переделать шкафомех в его более шахтёрский аналог! По крайней мере, расцветкой."

	name_prefix = "Ashed"
	new_icon = "ashedlockermech"
	allowed_types = MECH_TYPE_LOCKER

// Universal paintkit
/obj/item/universal_paintkit
	name = "universal customisation kit"
	desc = "A kit containing all the needed tools and parts to repaint the mech as many times as they wish."
	icon = 'icons/obj/paintkit.dmi'
	icon_state = "paintkit"

/obj/item/universal_paintkit/attack_obj(obj/object, mob/living/user, params)
	if(!ismecha(object))
		return ..()

	var/obj/mecha/mech = object
	if(mech.occupant)
		to_chat(user, span_warning("You can't customize a mech while someone is piloting it - that would be unsafe!"))
		return ATTACK_CHAIN_PROCEED

	var/list/possibilities = list()
	for(var/path in subtypesof(/obj/item/paintkit))
		var/obj/item/paintkit/kit = new path

		if(kit.allowed_types & mech.mech_type)
			possibilities += kit

	if(isemptylist(possibilities))
		to_chat(user, span_warning("There are no skins for this mech type!"))
		return ATTACK_CHAIN_PROCEED

	INVOKE_ASYNC(src, PROC_REF(choose_paint), user, mech, possibilities)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/universal_paintkit/proc/choose_paint(mob/living/user, obj/mecha/mech, list/possibilities)
	var/choice = tgui_input_list(user, "Pick your skin for mech.", "Paints", possibilities)
	if(!choice || user.incapacitated || !user.is_in_hands(src) || !user.Adjacent(mech))
		return

	user.visible_message(span_notice("[user] opens [src] and customises [mech.name]."))

	var/obj/item/paintkit/chosen_kit = choice
	var/mech_type = "[mech.mech_type]"
	var/list/icon_states = chosen_kit.icon_states

	if(mech_type in icon_states)
		mech.initial_icon = icon_states[mech_type]
	else
		mech.initial_icon = chosen_kit.new_icon

	if(chosen_kit.name_prefix)
		mech.name = "[chosen_kit.name_prefix] [name]"
	else
		mech.name = chosen_kit.new_name
	mech.desc = chosen_kit.new_desc
	mech.update_icon(UPDATE_ICON_STATE)
