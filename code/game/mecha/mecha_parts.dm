/////////////////////////
////// Mecha Parts //////
/////////////////////////

/obj/item/mecha_parts
	name = "mecha part"
	icon = 'icons/obj/mecha/mech_construct.dmi'
	icon_state = "blank"
	w_class = WEIGHT_CLASS_GIGANTIC
	flags = CONDUCT
	origin_tech = "programming=2;materials=2;engineering=2"

/obj/item/mecha_parts/chassis
	name="Mecha Chassis"
	icon_state = "backbone"
	var/datum/construction/construct

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/chassis/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/mecha_parts/chassis/Destroy()
	QDEL_NULL(construct)
	. = ..()

/obj/item/mecha_parts/chassis/attackby(obj/item/I, mob/user, params)
	if(construct?.action(I, user))
		add_fingerprint(user)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/mecha_parts/chassis/attack_hand()
	return

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/part/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/////////// Ripley

/obj/item/mecha_parts/chassis/ripley
	name = "Ripley Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/ripley/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/ripley::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Рипли\"",
		GENITIVE = "шасси \"Рипли\"",
		DATIVE = "шасси \"Рипли\"",
		ACCUSATIVE = "шасси \"Рипли\"",
		INSTRUMENTAL = "шасси \"Рипли\"",
		PREPOSITIONAL = "шасси \"Рипли\"",
	)

/obj/item/mecha_parts/chassis/ripley/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/ripley_chassis(src)

/obj/item/mecha_parts/part/ripley_torso
	name="Ripley Torso"
	gender = MALE
	desc="Торс АТМЕ \"Рипли\". Содержит энергетический блок, вычислительное ядро и системы жизнеобеспечения."
	icon_state = "ripley_harness"
	origin_tech = "programming=2;materials=2;biotech=2;engineering=2"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/ripley_torso/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/ripley_torso::name)
		return ..()
	return alist(
		NOMINATIVE = "торс \"Рипли\"",
		GENITIVE = "торса \"Рипли\"",
		DATIVE = "торсу \"Рипли\"",
		ACCUSATIVE = "торс \"Рипли\"",
		INSTRUMENTAL = "торсом \"Рипли\"",
		PREPOSITIONAL = "торсе \"Рипли\"",
	)

/obj/item/mecha_parts/part/ripley_left_arm
	name="Ripley Left Arm"
	gender = FEMALE
	desc="Левая рука АТМЕ \"Рипли\". Разъёмы питания и передачи данных совместимы с большинством инструментов экзоскелетов."
	icon_state = "ripley_l_arm"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/ripley_left_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/ripley_left_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука \"Рипли\"",
		GENITIVE = "левой руки \"Рипли\"",
		DATIVE = "левой руке \"Рипли\"",
		ACCUSATIVE = "левую руку \"Рипли\"",
		INSTRUMENTAL = "левой рукой \"Рипли\"",
		PREPOSITIONAL = "левой руке \"Рипли\"",
	)

/obj/item/mecha_parts/part/ripley_right_arm
	name="Ripley Right Arm"
	gender = FEMALE
	desc="Правая рука АТМЕ \"Рипли\". Разъёмы питания и передачи данных совместимы с большинством инструментов экзоскелетов."
	icon_state = "ripley_r_arm"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/ripley_right_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/ripley_right_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука \"Рипли\"",
		GENITIVE = "правой руки \"Рипли\"",
		DATIVE = "правой руке \"Рипли\"",
		ACCUSATIVE = "правую руку \"Рипли\"",
		INSTRUMENTAL = "правой рукой \"Рипли\"",
		PREPOSITIONAL = "правой руке \"Рипли\"",
	)

/obj/item/mecha_parts/part/ripley_left_leg
	name="Ripley Left Leg"
	gender = FEMALE
	desc="Левая нога АТМЕ \"Рипли\". Содержит довольно сложные сервоприводы и системы поддержания равновесия."
	icon_state = "ripley_l_leg"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/ripley_left_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/ripley_left_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая нога \"Рипли\"",
		GENITIVE = "левой ноги \"Рипли\"",
		DATIVE = "левой ноге \"Рипли\"",
		ACCUSATIVE = "левую ногу \"Рипли\"",
		INSTRUMENTAL = "левой ногой \"Рипли\"",
		PREPOSITIONAL = "левой ноге \"Рипли\"",
	)

/obj/item/mecha_parts/part/ripley_right_leg
	name="Ripley Right Leg"
	gender = FEMALE
	desc="Правая нога АТМЕ \"Рипли\". Содержит довольно сложные сервоприводы и системы поддержания равновесия."
	icon_state = "ripley_r_leg"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/ripley_right_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/ripley_right_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая нога \"Рипли\"",
		GENITIVE = "правой ноги \"Рипли\"",
		DATIVE = "правой ноге \"Рипли\"",
		ACCUSATIVE = "правую ногу \"Рипли\"",
		INSTRUMENTAL = "правой ногой \"Рипли\"",
		PREPOSITIONAL = "правой ноге \"Рипли\"",
	)

///////// Clarke

/obj/item/mecha_parts/chassis/clarke
	name = "Clarke Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/clarke/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/clarke::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Кларк\"",
		GENITIVE = "шасси \"Кларк\"",
		DATIVE = "шасси \"Кларк\"",
		ACCUSATIVE = "шасси \"Кларк\"",
		INSTRUMENTAL = "шасси \"Кларк\"",
		PREPOSITIONAL = "шасси \"Кларк\"",
	)

/obj/item/mecha_parts/chassis/clarke/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/clarke_chassis(src)

/obj/item/mecha_parts/part/clarke_torso
	name="Clarke Torso"
	gender = MALE
	desc="Торс экзоскелета \"Кларк\". Содержит энергетический блок, вычислительное ядро и системы жизнеобеспечения."
	icon_state = "clarke_torso"
	origin_tech = "programming=2;materials=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/clarke_torso/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/clarke_torso::name)
		return ..()
	return alist(
		NOMINATIVE = "торс \"Кларк\"",
		GENITIVE = "торса \"Кларк\"",
		DATIVE = "торсу \"Кларк\"",
		ACCUSATIVE = "торс \"Кларк\"",
		INSTRUMENTAL = "торсом \"Кларк\"",
		PREPOSITIONAL = "торсе \"Кларк\"",
	)

/obj/item/mecha_parts/part/clarke_head
	name="Clarke Head"
	gender = FEMALE
	desc="Голова экзоскелета \"Кларк\". В ней размещены датчики наблюдения."
	icon_state = "clarke_head"
	origin_tech = "programming=2;materials=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/clarke_head/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/clarke_head::name)
		return ..()
	return alist(
		NOMINATIVE = "голова \"Кларк\"",
		GENITIVE = "головы \"Кларк\"",
		DATIVE = "голове \"Кларк\"",
		ACCUSATIVE = "голову \"Кларк\"",
		INSTRUMENTAL = "головой \"Кларк\"",
		PREPOSITIONAL = "голове \"Кларк\"",
	)

/obj/item/mecha_parts/part/clarke_left_arm
	name="Clarke Left Arm"
	gender = FEMALE
	desc="Левая рука экзоскелета \"Кларк\". Разъёмы питания и передачи данных совместимы с большинством инструментов экзоскелетов."
	icon_state = "clarke_l_arm"
	origin_tech = "programming=2;materials=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/clarke_left_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/clarke_left_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука \"Кларк\"",
		GENITIVE = "левой руки \"Кларк\"",
		DATIVE = "левой руке \"Кларк\"",
		ACCUSATIVE = "левую руку \"Кларк\"",
		INSTRUMENTAL = "левой рукой \"Кларк\"",
		PREPOSITIONAL = "левой руке \"Кларк\"",
	)

/obj/item/mecha_parts/part/clarke_right_arm
	name="Clarke Right Arm"
	gender = FEMALE
	desc="Правая рука экзоскелета \"Кларк\". Разъёмы питания и передачи данных совместимы с большинством инструментов экзоскелетов."
	icon_state = "clarke_r_arm"
	origin_tech = "programming=2;materials=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/clarke_right_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/clarke_right_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука \"Кларк\"",
		GENITIVE = "правой руки \"Кларк\"",
		DATIVE = "правой руке \"Кларк\"",
		ACCUSATIVE = "правую руку \"Кларк\"",
		INSTRUMENTAL = "правой рукой \"Кларк\"",
		PREPOSITIONAL = "правой руке \"Кларк\"",
	)

/obj/item/mecha_parts/part/clarke_left_leg
	name="Clarke Left Tread"
	gender = FEMALE
	desc="Левая гусеница экзоскелета \"Кларк\". Содержит мощный двигатель."
	icon_state = "clarke_l_leg"
	origin_tech = "programming=2;materials=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/clarke_left_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/clarke_left_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая гусеница \"Кларк\"",
		GENITIVE = "левой гусеницы \"Кларк\"",
		DATIVE = "левой гусенице \"Кларк\"",
		ACCUSATIVE = "левую гусеницу \"Кларк\"",
		INSTRUMENTAL = "левой гусеницей \"Кларк\"",
		PREPOSITIONAL = "левой гусенице \"Кларк\"",
	)

/obj/item/mecha_parts/part/clarke_right_leg
	name="Clarke Right Tread"
	gender = FEMALE
	desc="Правая гусеница экзоскелета \"Кларк\". Содержит мощный двигатель."
	icon_state = "clarke_r_leg"
	origin_tech = "programming=2;materials=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/clarke_right_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/clarke_right_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая гусеница \"Кларк\"",
		GENITIVE = "правой гусеницы \"Кларк\"",
		DATIVE = "правой гусенице \"Кларк\"",
		ACCUSATIVE = "правую гусеницу \"Кларк\"",
		INSTRUMENTAL = "правой гусеницей \"Кларк\"",
		PREPOSITIONAL = "правой гусенице \"Кларк\"",
	)

///////// Gygax

/obj/item/mecha_parts/chassis/gygax
	name = "Gygax Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/gygax/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/gygax::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Гигакс\"",
		GENITIVE = "шасси \"Гигакс\"",
		DATIVE = "шасси \"Гигакс\"",
		ACCUSATIVE = "шасси \"Гигакс\"",
		INSTRUMENTAL = "шасси \"Гигакс\"",
		PREPOSITIONAL = "шасси \"Гигакс\"",
	)

/obj/item/mecha_parts/chassis/gygax/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/gygax_chassis(src)

/obj/item/mecha_parts/part/gygax_torso
	name="Gygax Torso"
	gender = MALE
	desc="Торс экзоскелета \"Гигакс\". Содержит энергетический блок, вычислительное ядро и системы жизнеобеспечения. Имеет дополнительный слот оборудования."
	icon_state = "gygax_harness"
	origin_tech = "programming=2;materials=4;biotech=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/gygax_torso/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/gygax_torso::name)
		return ..()
	return alist(
		NOMINATIVE = "торс \"Гигакс\"",
		GENITIVE = "торса \"Гигакс\"",
		DATIVE = "торсу \"Гигакс\"",
		ACCUSATIVE = "торс \"Гигакс\"",
		INSTRUMENTAL = "торсом \"Гигакс\"",
		PREPOSITIONAL = "торсе \"Гигакс\"",
	)

/obj/item/mecha_parts/part/gygax_head
	name="Gygax Head"
	gender = FEMALE
	desc="Голова экзоскелета \"Гигакс\". В ней размещены усовершенствованные датчики наблюдения и наведения."
	icon_state = "gygax_head"
	origin_tech = "programming=2;materials=4;magnets=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/gygax_head/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/gygax_head::name)
		return ..()
	return alist(
		NOMINATIVE = "голова \"Гигакс\"",
		GENITIVE = "головы \"Гигакс\"",
		DATIVE = "голове \"Гигакс\"",
		ACCUSATIVE = "голову \"Гигакс\"",
		INSTRUMENTAL = "головой \"Гигакс\"",
		PREPOSITIONAL = "голове \"Гигакс\"",
	)

/obj/item/mecha_parts/part/gygax_left_arm
	name="Gygax Left Arm"
	gender = FEMALE
	desc="Левая рука экзоскелета \"Гигакс\". Разъёмы питания и передачи данных совместимы с большинством инструментов и оружия экзоскелетов."
	icon_state = "gygax_l_arm"
	origin_tech = "programming=2;materials=4;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/gygax_left_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/gygax_left_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука \"Гигакс\"",
		GENITIVE = "левой руки \"Гигакс\"",
		DATIVE = "левой руке \"Гигакс\"",
		ACCUSATIVE = "левую руку \"Гигакс\"",
		INSTRUMENTAL = "левой рукой \"Гигакс\"",
		PREPOSITIONAL = "левой руке \"Гигакс\"",
	)

/obj/item/mecha_parts/part/gygax_right_arm
	name="Gygax Right Arm"
	gender = FEMALE
	desc="Правая рука экзоскелета \"Гигакс\". Разъёмы питания и передачи данных совместимы с большинством инструментов и оружия экзоскелетов."
	icon_state = "gygax_r_arm"
	origin_tech = "programming=2;materials=4;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/gygax_right_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/gygax_right_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука \"Гигакс\"",
		GENITIVE = "правой руки \"Гигакс\"",
		DATIVE = "правой руке \"Гигакс\"",
		ACCUSATIVE = "правую руку \"Гигакс\"",
		INSTRUMENTAL = "правой рукой \"Гигакс\"",
		PREPOSITIONAL = "правой руке \"Гигакс\"",
	)

/obj/item/mecha_parts/part/gygax_left_leg
	name="Gygax Left Leg"
	gender = FEMALE
	icon_state = "gygax_l_leg"
	origin_tech = "programming=2;materials=4;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/gygax_left_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/gygax_left_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая нога \"Гигакс\"",
		GENITIVE = "левой ноги \"Гигакс\"",
		DATIVE = "левой ноге \"Гигакс\"",
		ACCUSATIVE = "левую ногу \"Гигакс\"",
		INSTRUMENTAL = "левой ногой \"Гигакс\"",
		PREPOSITIONAL = "левой ноге \"Гигакс\"",
	)

/obj/item/mecha_parts/part/gygax_right_leg
	name="Gygax Right Leg"
	gender = FEMALE
	icon_state = "gygax_r_leg"
	origin_tech = "programming=2;materials=4;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/gygax_right_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/gygax_right_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая нога \"Гигакс\"",
		GENITIVE = "правой ноги \"Гигакс\"",
		DATIVE = "правой ноге \"Гигакс\"",
		ACCUSATIVE = "правую ногу \"Гигакс\"",
		INSTRUMENTAL = "правой ногой \"Гигакс\"",
		PREPOSITIONAL = "правой ноге \"Гигакс\"",
	)

/obj/item/mecha_parts/part/gygax_armour
	name="Gygax Armour Plates"
	gender = PLURAL
	icon_state = "gygax_armour"
	origin_tech = "materials=6;combat=4;engineering=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/gygax_armour/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/gygax_armour::name)
		return ..()
	return alist(
		NOMINATIVE = "бронепластины \"Гигакс\"",
		GENITIVE = "бронепластин \"Гигакс\"",
		DATIVE = "бронепластинам \"Гигакс\"",
		ACCUSATIVE = "бронепластины \"Гигакс\"",
		INSTRUMENTAL = "бронепластинами \"Гигакс\"",
		PREPOSITIONAL = "бронепластинах \"Гигакс\"",
	)

//////////// Durand

/obj/item/mecha_parts/chassis/durand
	name = "Durand Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/durand/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/durand::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Дюран\"",
		GENITIVE = "шасси \"Дюран\"",
		DATIVE = "шасси \"Дюран\"",
		ACCUSATIVE = "шасси \"Дюран\"",
		INSTRUMENTAL = "шасси \"Дюран\"",
		PREPOSITIONAL = "шасси \"Дюран\"",
	)

/obj/item/mecha_parts/chassis/durand/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/durand_chassis(src)

/obj/item/mecha_parts/part/durand_torso
	name="Durand Torso"
	gender = MALE
	icon_state = "durand_harness"
	origin_tech = "programming=2;materials=3;biotech=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/durand_torso/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/durand_torso::name)
		return ..()
	return alist(
		NOMINATIVE = "торс \"Дюран\"",
		GENITIVE = "торса \"Дюран\"",
		DATIVE = "торсу \"Дюран\"",
		ACCUSATIVE = "торс \"Дюран\"",
		INSTRUMENTAL = "торсом \"Дюран\"",
		PREPOSITIONAL = "торсе \"Дюран\"",
	)

/obj/item/mecha_parts/part/durand_head
	name="Durand Head"
	gender = FEMALE
	icon_state = "durand_head"
	origin_tech = "programming=2;materials=3;magnets=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/durand_head/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/durand_head::name)
		return ..()
	return alist(
		NOMINATIVE = "голова \"Дюран\"",
		GENITIVE = "головы \"Дюран\"",
		DATIVE = "голове \"Дюран\"",
		ACCUSATIVE = "голову \"Дюран\"",
		INSTRUMENTAL = "головой \"Дюран\"",
		PREPOSITIONAL = "голове \"Дюран\"",
	)

/obj/item/mecha_parts/part/durand_left_arm
	name="Durand Left Arm"
	gender = FEMALE
	icon_state = "durand_l_arm"
	origin_tech = "programming=2;materials=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/durand_left_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/durand_left_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука \"Дюран\"",
		GENITIVE = "левой руки \"Дюран\"",
		DATIVE = "левой руке \"Дюран\"",
		ACCUSATIVE = "левую руку \"Дюран\"",
		INSTRUMENTAL = "левой рукой \"Дюран\"",
		PREPOSITIONAL = "левой руке \"Дюран\"",
	)

/obj/item/mecha_parts/part/durand_right_arm
	name="Durand Right Arm"
	gender = FEMALE
	icon_state = "durand_r_arm"
	origin_tech = "programming=2;materials=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/durand_right_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/durand_right_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука \"Дюран\"",
		GENITIVE = "правой руки \"Дюран\"",
		DATIVE = "правой руке \"Дюран\"",
		ACCUSATIVE = "правую руку \"Дюран\"",
		INSTRUMENTAL = "правой рукой \"Дюран\"",
		PREPOSITIONAL = "правой руке \"Дюран\"",
	)

/obj/item/mecha_parts/part/durand_left_leg
	name="Durand Left Leg"
	gender = FEMALE
	icon_state = "durand_l_leg"
	origin_tech = "programming=2;materials=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/durand_left_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/durand_left_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая нога \"Дюран\"",
		GENITIVE = "левой ноги \"Дюран\"",
		DATIVE = "левой ноге \"Дюран\"",
		ACCUSATIVE = "левую ногу \"Дюран\"",
		INSTRUMENTAL = "левой ногой \"Дюран\"",
		PREPOSITIONAL = "левой ноге \"Дюран\"",
	)

/obj/item/mecha_parts/part/durand_right_leg
	name="Durand Right Leg"
	gender = FEMALE
	icon_state = "durand_r_leg"
	origin_tech = "programming=2;materials=3;engineering=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/durand_right_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/durand_right_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая нога \"Дюран\"",
		GENITIVE = "правой ноги \"Дюран\"",
		DATIVE = "правой ноге \"Дюран\"",
		ACCUSATIVE = "правую ногу \"Дюран\"",
		INSTRUMENTAL = "правой ногой \"Дюран\"",
		PREPOSITIONAL = "правой ноге \"Дюран\"",
	)

/obj/item/mecha_parts/part/durand_armor
	name="Durand Armour Plates"
	gender = PLURAL
	icon_state = "durand_armor"
	origin_tech = "materials=5;combat=4;engineering=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/durand_armor/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/durand_armor::name)
		return ..()
	return alist(
		NOMINATIVE = "бронепластины \"Дюран\"",
		GENITIVE = "бронепластин \"Дюран\"",
		DATIVE = "бронепластинам \"Дюран\"",
		ACCUSATIVE = "бронепластины \"Дюран\"",
		INSTRUMENTAL = "бронепластинами \"Дюран\"",
		PREPOSITIONAL = "бронепластинах \"Дюран\"",
	)

//////////// Rover
/obj/item/mecha_parts/chassis/rover
	name = "Rover Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/rover/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/rover::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Странник\"",
		GENITIVE = "шасси \"Странник\"",
		DATIVE = "шасси \"Странник\"",
		ACCUSATIVE = "шасси \"Странник\"",
		INSTRUMENTAL = "шасси \"Странник\"",
		PREPOSITIONAL = "шасси \"Странник\"",
	)

/obj/item/mecha_parts/chassis/rover/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/rover_chassis(src)

/obj/item/mecha_parts/part/rover_torso
	name="Rover Torso"
	gender = MALE
	icon_state = "darkdurand_harness"
	origin_tech = "programming=2;materials=3;biotech=3;engineering=3;syndicate=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/rover_torso/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/rover_torso::name)
		return ..()
	return alist(
		NOMINATIVE = "торс \"Странник\"",
		GENITIVE = "торса \"Странник\"",
		DATIVE = "торсу \"Странник\"",
		ACCUSATIVE = "торс \"Странник\"",
		INSTRUMENTAL = "торсом \"Странник\"",
		PREPOSITIONAL = "торсе \"Странник\"",
	)

/obj/item/mecha_parts/part/rover_head
	name="Rover Head"
	gender = FEMALE
	icon_state = "darkdurand_head"
	origin_tech = "programming=2;materials=3;magnets=3;engineering=3;syndicate=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/rover_head/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/rover_head::name)
		return ..()
	return alist(
		NOMINATIVE = "голова \"Странник\"",
		GENITIVE = "головы \"Странник\"",
		DATIVE = "голове \"Странник\"",
		ACCUSATIVE = "голову \"Странник\"",
		INSTRUMENTAL = "головой \"Странник\"",
		PREPOSITIONAL = "голове \"Странник\"",
	)

/obj/item/mecha_parts/part/rover_left_arm
	name="Rover Left Arm"
	gender = FEMALE
	icon_state = "darkdurand_l_arm"
	origin_tech = "programming=2;materials=3;engineering=3;syndicate=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/rover_left_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/rover_left_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука \"Странник\"",
		GENITIVE = "левой руки \"Странник\"",
		DATIVE = "левой руке \"Странник\"",
		ACCUSATIVE = "левую руку \"Странник\"",
		INSTRUMENTAL = "левой рукой \"Странник\"",
		PREPOSITIONAL = "левой руке \"Странник\"",
	)

/obj/item/mecha_parts/part/rover_right_arm
	name="Rover Right Arm"
	gender = FEMALE
	icon_state = "darkdurand_r_arm"
	origin_tech = "programming=2;materials=3;engineering=3;syndicate=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/rover_right_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/rover_right_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука \"Странник\"",
		GENITIVE = "правой руки \"Странник\"",
		DATIVE = "правой руке \"Странник\"",
		ACCUSATIVE = "правую руку \"Странник\"",
		INSTRUMENTAL = "правой рукой \"Странник\"",
		PREPOSITIONAL = "правой руке \"Странник\"",
	)

/obj/item/mecha_parts/part/rover_left_leg
	name="Rover Left Leg"
	gender = FEMALE
	icon_state = "darkdurand_l_leg"
	origin_tech = "programming=2;materials=3;engineering=3;syndicate=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/rover_left_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/rover_left_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая нога \"Странник\"",
		GENITIVE = "левой ноги \"Странник\"",
		DATIVE = "левой ноге \"Странник\"",
		ACCUSATIVE = "левую ногу \"Странник\"",
		INSTRUMENTAL = "левой ногой \"Странник\"",
		PREPOSITIONAL = "левой ноге \"Странник\"",
	)

/obj/item/mecha_parts/part/rover_right_leg
	name="Rover Right Leg"
	gender = FEMALE
	icon_state = "darkdurand_r_leg"
	origin_tech = "programming=2;materials=3;engineering=3;syndicate=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/rover_right_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/rover_right_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая нога \"Странник\"",
		GENITIVE = "правой ноги \"Странник\"",
		DATIVE = "правой ноге \"Странник\"",
		ACCUSATIVE = "правую ногу \"Странник\"",
		INSTRUMENTAL = "правой ногой \"Странник\"",
		PREPOSITIONAL = "правой ноге \"Странник\"",
	)

/obj/item/mecha_parts/part/rover_armor
	name="Rover Armour Plates"
	gender = PLURAL
	icon_state = "darkdurand_armor"
	origin_tech = "materials=5;combat=4;engineering=4;syndicate=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/rover_armor/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/rover_armor::name)
		return ..()
	return alist(
		NOMINATIVE = "бронепластины \"Странник\"",
		GENITIVE = "бронепластин \"Странник\"",
		DATIVE = "бронепластинам \"Странник\"",
		ACCUSATIVE = "бронепластины \"Странник\"",
		INSTRUMENTAL = "бронепластинами \"Странник\"",
		PREPOSITIONAL = "бронепластинах \"Странник\"",
	)

///////// Dark Gygax

/obj/item/mecha_parts/chassis/darkgygax
	name = "Dark Gygax Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/darkgygax/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/darkgygax::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Тёмный Гигакс\"",
		GENITIVE = "шасси \"Тёмный Гигакс\"",
		DATIVE = "шасси \"Тёмный Гигакс\"",
		ACCUSATIVE = "шасси \"Тёмный Гигакс\"",
		INSTRUMENTAL = "шасси \"Тёмный Гигакс\"",
		PREPOSITIONAL = "шасси \"Тёмный Гигакс\"",
	)

/obj/item/mecha_parts/chassis/darkgygax/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/darkgygax_chassis(src)

/obj/item/mecha_parts/part/darkgygax_torso
	name="Dark Gygax Torso"
	gender = MALE
	desc="Торс экзоскелета \"Тёмный Гигакс\". Содержит энергетический блок, вычислительное ядро и системы жизнеобеспечения. Имеет дополнительный слот оборудования."
	icon_state = "darkgygax_harness"
	origin_tech = "programming=2;materials=4;biotech=3;engineering=3;syndicate=2"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/darkgygax_torso/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/darkgygax_torso::name)
		return ..()
	return alist(
		NOMINATIVE = "торс \"Тёмный Гигакс\"",
		GENITIVE = "торса \"Тёмный Гигакс\"",
		DATIVE = "торсу \"Тёмный Гигакс\"",
		ACCUSATIVE = "торс \"Тёмный Гигакс\"",
		INSTRUMENTAL = "торсом \"Тёмный Гигакс\"",
		PREPOSITIONAL = "торсе \"Тёмный Гигакс\"",
	)

/obj/item/mecha_parts/part/darkgygax_head
	name="Dark Gygax Head"
	gender = FEMALE
	desc="Голова экзоскелета \"Тёмный Гигакс\". В ней размещены усовершенствованные датчики наблюдения и наведения."
	icon_state = "darkgygax_head"
	origin_tech = "programming=2;materials=4;magnets=3;engineering=3;syndicate=2"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/darkgygax_head/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/darkgygax_head::name)
		return ..()
	return alist(
		NOMINATIVE = "голова \"Тёмный Гигакс\"",
		GENITIVE = "головы \"Тёмный Гигакс\"",
		DATIVE = "голове \"Тёмный Гигакс\"",
		ACCUSATIVE = "голову \"Тёмный Гигакс\"",
		INSTRUMENTAL = "головой \"Тёмный Гигакс\"",
		PREPOSITIONAL = "голове \"Тёмный Гигакс\"",
	)

/obj/item/mecha_parts/part/darkgygax_left_arm
	name="Dark Gygax Left Arm"
	gender = FEMALE
	desc="Левая рука экзоскелета \"Тёмный Гигакс\". Разъёмы питания и передачи данных совместимы с большинством инструментов и оружия экзоскелетов."
	icon_state = "darkgygax_l_arm"
	origin_tech = "programming=2;materials=4;engineering=3;syndicate=2"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/darkgygax_left_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/darkgygax_left_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука \"Тёмный Гигакс\"",
		GENITIVE = "левой руки \"Тёмный Гигакс\"",
		DATIVE = "левой руке \"Тёмный Гигакс\"",
		ACCUSATIVE = "левую руку \"Тёмный Гигакс\"",
		INSTRUMENTAL = "левой рукой \"Тёмный Гигакс\"",
		PREPOSITIONAL = "левой руке \"Тёмный Гигакс\"",
	)

/obj/item/mecha_parts/part/darkgygax_right_arm
	name="Dark Gygax Right Arm"
	gender = FEMALE
	desc="Правая рука экзоскелета \"Тёмный Гигакс\". Разъёмы питания и передачи данных совместимы с большинством инструментов и оружия экзоскелетов."
	icon_state = "darkgygax_r_arm"
	origin_tech = "programming=2;materials=4;engineering=3;syndicate=2"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/darkgygax_right_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/darkgygax_right_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука \"Тёмный Гигакс\"",
		GENITIVE = "правой руки \"Тёмный Гигакс\"",
		DATIVE = "правой руке \"Тёмный Гигакс\"",
		ACCUSATIVE = "правую руку \"Тёмный Гигакс\"",
		INSTRUMENTAL = "правой рукой \"Тёмный Гигакс\"",
		PREPOSITIONAL = "правой руке \"Тёмный Гигакс\"",
	)

/obj/item/mecha_parts/part/darkgygax_left_leg
	name="Dark Gygax Left Leg"
	gender = FEMALE
	icon_state = "darkgygax_l_leg"
	origin_tech = "programming=2;materials=4;engineering=3;syndicate=2"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/darkgygax_left_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/darkgygax_left_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая нога \"Тёмный Гигакс\"",
		GENITIVE = "левой ноги \"Тёмный Гигакс\"",
		DATIVE = "левой ноге \"Тёмный Гигакс\"",
		ACCUSATIVE = "левую ногу \"Тёмный Гигакс\"",
		INSTRUMENTAL = "левой ногой \"Тёмный Гигакс\"",
		PREPOSITIONAL = "левой ноге \"Тёмный Гигакс\"",
	)

/obj/item/mecha_parts/part/darkgygax_right_leg
	name="Dark Gygax Right Leg"
	gender = FEMALE
	icon_state = "darkgygax_r_leg"
	origin_tech = "programming=2;materials=4;engineering=3;syndicate=2"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/darkgygax_right_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/darkgygax_right_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая нога \"Тёмный Гигакс\"",
		GENITIVE = "правой ноги \"Тёмный Гигакс\"",
		DATIVE = "правой ноге \"Тёмный Гигакс\"",
		ACCUSATIVE = "правую ногу \"Тёмный Гигакс\"",
		INSTRUMENTAL = "правой ногой \"Тёмный Гигакс\"",
		PREPOSITIONAL = "правой ноге \"Тёмный Гигакс\"",
	)

/obj/item/mecha_parts/part/darkgygax_armour
	name="Dark Gygax Armour Plates"
	gender = PLURAL
	icon_state = "darkgygax_armour"
	origin_tech = "materials=6;combat=4;engineering=4;syndicate=2"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/darkgygax_armour/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/darkgygax_armour::name)
		return ..()
	return alist(
		NOMINATIVE = "бронепластины \"Тёмный Гигакс\"",
		GENITIVE = "бронепластин \"Тёмный Гигакс\"",
		DATIVE = "бронепластинам \"Тёмный Гигакс\"",
		ACCUSATIVE = "бронепластины \"Тёмный Гигакс\"",
		INSTRUMENTAL = "бронепластинами \"Тёмный Гигакс\"",
		PREPOSITIONAL = "бронепластинах \"Тёмный Гигакс\"",
	)

////////// Firefighter

/obj/item/mecha_parts/chassis/firefighter
	name = "Firefighter Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/firefighter/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/firefighter::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Огнеборец\"",
		GENITIVE = "шасси \"Огнеборец\"",
		DATIVE = "шасси \"Огнеборец\"",
		ACCUSATIVE = "шасси \"Огнеборец\"",
		INSTRUMENTAL = "шасси \"Огнеборец\"",
		PREPOSITIONAL = "шасси \"Огнеборец\"",
	)

/obj/item/mecha_parts/chassis/firefighter/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/firefighter_chassis(src)

////////// HONK

/obj/item/mecha_parts/chassis/honker
	name = "H.O.N.K Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/honker/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/honker::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Х.О.Н.К.\"",
		GENITIVE = "шасси \"Х.О.Н.К.\"",
		DATIVE = "шасси \"Х.О.Н.К.\"",
		ACCUSATIVE = "шасси \"Х.О.Н.К.\"",
		INSTRUMENTAL = "шасси \"Х.О.Н.К.\"",
		PREPOSITIONAL = "шасси \"Х.О.Н.К.\"",
	)

/obj/item/mecha_parts/chassis/honker/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/honker_chassis(src)

/obj/item/mecha_parts/part/honker_torso
	name="H.O.N.K Torso"
	gender = MALE
	icon_state = "honker_harness"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/honker_torso/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/honker_torso::name)
		return ..()
	return alist(
		NOMINATIVE = "торс \"Х.О.Н.К.\"",
		GENITIVE = "торса \"Х.О.Н.К.\"",
		DATIVE = "торсу \"Х.О.Н.К.\"",
		ACCUSATIVE = "торс \"Х.О.Н.К.\"",
		INSTRUMENTAL = "торсом \"Х.О.Н.К.\"",
		PREPOSITIONAL = "торсе \"Х.О.Н.К.\"",
	)

/obj/item/mecha_parts/part/honker_head
	name="H.O.N.K Head"
	gender = FEMALE
	icon_state = "honker_head"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/honker_head/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/honker_head::name)
		return ..()
	return alist(
		NOMINATIVE = "голова \"Х.О.Н.К.\"",
		GENITIVE = "головы \"Х.О.Н.К.\"",
		DATIVE = "голове \"Х.О.Н.К.\"",
		ACCUSATIVE = "голову \"Х.О.Н.К.\"",
		INSTRUMENTAL = "головой \"Х.О.Н.К.\"",
		PREPOSITIONAL = "голове \"Х.О.Н.К.\"",
	)

/obj/item/mecha_parts/part/honker_left_arm
	name="H.O.N.K Left Arm"
	gender = FEMALE
	icon_state = "honker_l_arm"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/honker_left_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/honker_left_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука \"Х.О.Н.К.\"",
		GENITIVE = "левой руки \"Х.О.Н.К.\"",
		DATIVE = "левой руке \"Х.О.Н.К.\"",
		ACCUSATIVE = "левую руку \"Х.О.Н.К.\"",
		INSTRUMENTAL = "левой рукой \"Х.О.Н.К.\"",
		PREPOSITIONAL = "левой руке \"Х.О.Н.К.\"",
	)

/obj/item/mecha_parts/part/honker_right_arm
	name="H.O.N.K Right Arm"
	gender = FEMALE
	icon_state = "honker_r_arm"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/honker_right_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/honker_right_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука \"Х.О.Н.К.\"",
		GENITIVE = "правой руки \"Х.О.Н.К.\"",
		DATIVE = "правой руке \"Х.О.Н.К.\"",
		ACCUSATIVE = "правую руку \"Х.О.Н.К.\"",
		INSTRUMENTAL = "правой рукой \"Х.О.Н.К.\"",
		PREPOSITIONAL = "правой руке \"Х.О.Н.К.\"",
	)

/obj/item/mecha_parts/part/honker_left_leg
	name="H.O.N.K Left Leg"
	gender = FEMALE
	icon_state = "honker_l_leg"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/honker_left_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/honker_left_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая нога \"Х.О.Н.К.\"",
		GENITIVE = "левой ноги \"Х.О.Н.К.\"",
		DATIVE = "левой ноге \"Х.О.Н.К.\"",
		ACCUSATIVE = "левую ногу \"Х.О.Н.К.\"",
		INSTRUMENTAL = "левой ногой \"Х.О.Н.К.\"",
		PREPOSITIONAL = "левой ноге \"Х.О.Н.К.\"",
	)

/obj/item/mecha_parts/part/honker_right_leg
	name="H.O.N.K Right Leg"
	gender = FEMALE
	icon_state = "honker_r_leg"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/honker_right_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/honker_right_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая нога \"Х.О.Н.К.\"",
		GENITIVE = "правой ноги \"Х.О.Н.К.\"",
		DATIVE = "правой ноге \"Х.О.Н.К.\"",
		ACCUSATIVE = "правую ногу \"Х.О.Н.К.\"",
		INSTRUMENTAL = "правой ногой \"Х.О.Н.К.\"",
		PREPOSITIONAL = "правой ноге \"Х.О.Н.К.\"",
	)

////////// Reticence

/obj/item/mecha_parts/chassis/reticence
	name = "Reticence Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/reticence/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/reticence::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Молчун\"",
		GENITIVE = "шасси \"Молчун\"",
		DATIVE = "шасси \"Молчун\"",
		ACCUSATIVE = "шасси \"Молчун\"",
		INSTRUMENTAL = "шасси \"Молчун\"",
		PREPOSITIONAL = "шасси \"Молчун\"",
	)

/obj/item/mecha_parts/chassis/reticence/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/reticence_chassis(src)

/obj/effect/dummy/mecha_emote_step
	var/emote

/obj/effect/dummy/mecha_emote_step/Initialize(mapload, e)
	. = ..()
	emote = e

/obj/item/mecha_parts/chassis/reticence/hear_message(mob/living/M, msg)
	if(!istype(M) || !istype(construct, /datum/construction/reversible/mecha/reticence))
		return
	// is the current step the dummy emote object?
	var/list/steps = construct.steps
	if(steps[construct.index]["key"] == /obj/effect/dummy/mecha_emote_step)
		construct.action(new /obj/effect/dummy/mecha_emote_step(msg), M)

/obj/item/mecha_parts/part/reticence_torso
	name = "Reticence Torso"
	gender = MALE
	icon_state = "reticence_harness"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/reticence_torso/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/reticence_torso::name)
		return ..()
	return alist(
		NOMINATIVE = "торс \"Молчун\"",
		GENITIVE = "торса \"Молчун\"",
		DATIVE = "торсу \"Молчун\"",
		ACCUSATIVE = "торс \"Молчун\"",
		INSTRUMENTAL = "торсом \"Молчун\"",
		PREPOSITIONAL = "торсе \"Молчун\"",
	)

/obj/item/mecha_parts/part/reticence_head
	name = "Reticence Head"
	gender = FEMALE
	icon_state = "reticence_head"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/reticence_head/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/reticence_head::name)
		return ..()
	return alist(
		NOMINATIVE = "голова \"Молчун\"",
		GENITIVE = "головы \"Молчун\"",
		DATIVE = "голове \"Молчун\"",
		ACCUSATIVE = "голову \"Молчун\"",
		INSTRUMENTAL = "головой \"Молчун\"",
		PREPOSITIONAL = "голове \"Молчун\"",
	)

/obj/item/mecha_parts/part/reticence_left_arm
	name = "Reticence Left Arm"
	gender = FEMALE
	icon_state = "reticence_l_arm"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/reticence_left_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/reticence_left_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука \"Молчун\"",
		GENITIVE = "левой руки \"Молчун\"",
		DATIVE = "левой руке \"Молчун\"",
		ACCUSATIVE = "левую руку \"Молчун\"",
		INSTRUMENTAL = "левой рукой \"Молчун\"",
		PREPOSITIONAL = "левой руке \"Молчун\"",
	)

/obj/item/mecha_parts/part/reticence_right_arm
	name = "Reticence Right Arm"
	gender = FEMALE
	icon_state = "reticence_r_arm"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/reticence_right_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/reticence_right_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука \"Молчун\"",
		GENITIVE = "правой руки \"Молчун\"",
		DATIVE = "правой руке \"Молчун\"",
		ACCUSATIVE = "правую руку \"Молчун\"",
		INSTRUMENTAL = "правой рукой \"Молчун\"",
		PREPOSITIONAL = "правой руке \"Молчун\"",
	)

/obj/item/mecha_parts/part/reticence_left_leg
	name = "Reticence Left Leg"
	gender = FEMALE
	icon_state = "reticence_l_leg"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/reticence_left_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/reticence_left_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая нога \"Молчун\"",
		GENITIVE = "левой ноги \"Молчун\"",
		DATIVE = "левой ноге \"Молчун\"",
		ACCUSATIVE = "левую ногу \"Молчун\"",
		INSTRUMENTAL = "левой ногой \"Молчун\"",
		PREPOSITIONAL = "левой ноге \"Молчун\"",
	)

/obj/item/mecha_parts/part/reticence_right_leg
	name = "Reticence Right Leg"
	gender = FEMALE
	icon_state = "reticence_r_leg"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/reticence_right_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/reticence_right_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая нога \"Молчун\"",
		GENITIVE = "правой ноги \"Молчун\"",
		DATIVE = "правой ноге \"Молчун\"",
		ACCUSATIVE = "правую ногу \"Молчун\"",
		INSTRUMENTAL = "правой ногой \"Молчун\"",
		PREPOSITIONAL = "правой ноге \"Молчун\"",
	)

////////// Phazon

/obj/item/mecha_parts/chassis/phazon
	name = "Phazon Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/phazon/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/phazon::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Фазон\"",
		GENITIVE = "шасси \"Фазон\"",
		DATIVE = "шасси \"Фазон\"",
		ACCUSATIVE = "шасси \"Фазон\"",
		INSTRUMENTAL = "шасси \"Фазон\"",
		PREPOSITIONAL = "шасси \"Фазон\"",
	)

/obj/item/mecha_parts/chassis/phazon/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/phazon_chassis(src)

/obj/item/mecha_parts/chassis/phazon/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(iscore(I) && !iscorebluespace(I))
		to_chat(user, span_warning("The anomaly core socket only accepts bluespace anomaly cores!"))

/obj/item/mecha_parts/part/phazon_torso
	name="Phazon Torso"
	gender = MALE
	icon_state = "phazon_harness"
	origin_tech = "programming=4;materials=4;bluespace=4;plasmatech=5"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/phazon_torso/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/phazon_torso::name)
		return ..()
	return alist(
		NOMINATIVE = "торс \"Фазон\"",
		GENITIVE = "торса \"Фазон\"",
		DATIVE = "торсу \"Фазон\"",
		ACCUSATIVE = "торс \"Фазон\"",
		INSTRUMENTAL = "торсом \"Фазон\"",
		PREPOSITIONAL = "торсе \"Фазон\"",
	)

/obj/item/mecha_parts/part/phazon_head
	name="Phazon Head"
	gender = FEMALE
	icon_state = "phazon_head"
	origin_tech = "programming=3;materials=3;magnets=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/phazon_head/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/phazon_head::name)
		return ..()
	return alist(
		NOMINATIVE = "голова \"Фазон\"",
		GENITIVE = "головы \"Фазон\"",
		DATIVE = "голове \"Фазон\"",
		ACCUSATIVE = "голову \"Фазон\"",
		INSTRUMENTAL = "головой \"Фазон\"",
		PREPOSITIONAL = "голове \"Фазон\"",
	)

/obj/item/mecha_parts/part/phazon_left_arm
	name="Phazon Left Arm"
	gender = FEMALE
	icon_state = "phazon_l_arm"
	origin_tech = "materials=3;bluespace=3;magnets=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/phazon_left_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/phazon_left_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука \"Фазон\"",
		GENITIVE = "левой руки \"Фазон\"",
		DATIVE = "левой руке \"Фазон\"",
		ACCUSATIVE = "левую руку \"Фазон\"",
		INSTRUMENTAL = "левой рукой \"Фазон\"",
		PREPOSITIONAL = "левой руке \"Фазон\"",
	)

/obj/item/mecha_parts/part/phazon_right_arm
	name="Phazon Right Arm"
	gender = FEMALE
	icon_state = "phazon_r_arm"
	origin_tech = "materials=3;bluespace=3;magnets=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/phazon_right_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/phazon_right_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука \"Фазон\"",
		GENITIVE = "правой руки \"Фазон\"",
		DATIVE = "правой руке \"Фазон\"",
		ACCUSATIVE = "правую руку \"Фазон\"",
		INSTRUMENTAL = "правой рукой \"Фазон\"",
		PREPOSITIONAL = "правой руке \"Фазон\"",
	)

/obj/item/mecha_parts/part/phazon_left_leg
	name="Phazon Left Leg"
	gender = FEMALE
	icon_state = "phazon_l_leg"
	origin_tech = "materials=3;bluespace=3;magnets=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/phazon_left_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/phazon_left_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая нога \"Фазон\"",
		GENITIVE = "левой ноги \"Фазон\"",
		DATIVE = "левой ноге \"Фазон\"",
		ACCUSATIVE = "левую ногу \"Фазон\"",
		INSTRUMENTAL = "левой ногой \"Фазон\"",
		PREPOSITIONAL = "левой ноге \"Фазон\"",
	)

/obj/item/mecha_parts/part/phazon_right_leg
	name="Phazon Right Leg"
	gender = FEMALE
	icon_state = "phazon_r_leg"
	origin_tech = "materials=3;bluespace=3;magnets=3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/phazon_right_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/phazon_right_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая нога \"Фазон\"",
		GENITIVE = "правой ноги \"Фазон\"",
		DATIVE = "правой ноге \"Фазон\"",
		ACCUSATIVE = "правую ногу \"Фазон\"",
		INSTRUMENTAL = "правой ногой \"Фазон\"",
		PREPOSITIONAL = "правой ноге \"Фазон\"",
	)

/obj/item/mecha_parts/part/phazon_armor
	name="Phazon armor"
	gender = FEMALE
	desc="Бронепластины экзоскелета \"Фазон\". Плазменные слои защищают пилота от нагрузок при фазовом переходе и придают броне необычные свойства."
	icon_state = "phazon_armor"
	origin_tech = "materials=4;bluespace=4;plasmatech=5"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/phazon_armor/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/phazon_armor::name)
		return ..()
	return alist(
		NOMINATIVE = "броня \"Фазон\"",
		GENITIVE = "брони \"Фазон\"",
		DATIVE = "броне \"Фазон\"",
		ACCUSATIVE = "броню \"Фазон\"",
		INSTRUMENTAL = "бронёй \"Фазон\"",
		PREPOSITIONAL = "броне \"Фазон\"",
	)

///////// Odysseus
/obj/item/mecha_parts/chassis/odysseus
	name = "Odysseus Chassis"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/chassis/odysseus/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/chassis/odysseus::name)
		return ..()
	return alist(
		NOMINATIVE = "шасси \"Одиссей\"",
		GENITIVE = "шасси \"Одиссей\"",
		DATIVE = "шасси \"Одиссей\"",
		ACCUSATIVE = "шасси \"Одиссей\"",
		INSTRUMENTAL = "шасси \"Одиссей\"",
		PREPOSITIONAL = "шасси \"Одиссей\"",
	)

/obj/item/mecha_parts/chassis/odysseus/Initialize(mapload)
	. = ..()
	construct = new /datum/construction/mecha/odysseus_chassis(src)

/obj/item/mecha_parts/part/odysseus_head
	name="Odysseus Head"
	gender = FEMALE
	icon_state = "odysseus_head"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/odysseus_head/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/odysseus_head::name)
		return ..()
	return alist(
		NOMINATIVE = "голова \"Одиссей\"",
		GENITIVE = "головы \"Одиссей\"",
		DATIVE = "голове \"Одиссей\"",
		ACCUSATIVE = "голову \"Одиссей\"",
		INSTRUMENTAL = "головой \"Одиссей\"",
		PREPOSITIONAL = "голове \"Одиссей\"",
	)

/obj/item/mecha_parts/part/odysseus_torso
	name="Odysseus Torso"
	gender = MALE
	desc="Торс экзоскелета \"Одиссей\". Содержит энергетический блок, вычислительное ядро и системы жизнеобеспечения."
	icon_state = "odysseus_torso"
	origin_tech = "programming=2;materials=2;biotech=2;engineering=2"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/odysseus_torso/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/odysseus_torso::name)
		return ..()
	return alist(
		NOMINATIVE = "торс \"Одиссей\"",
		GENITIVE = "торса \"Одиссей\"",
		DATIVE = "торсу \"Одиссей\"",
		ACCUSATIVE = "торс \"Одиссей\"",
		INSTRUMENTAL = "торсом \"Одиссей\"",
		PREPOSITIONAL = "торсе \"Одиссей\"",
	)

/obj/item/mecha_parts/part/odysseus_left_arm
	name="Odysseus Left Arm"
	gender = FEMALE
	desc="Левая рука экзоскелета \"Одиссей\". Разъёмы питания и передачи данных совместимы с большинством инструментов экзоскелетов."
	icon_state = "odysseus_l_arm"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/odysseus_left_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/odysseus_left_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука \"Одиссей\"",
		GENITIVE = "левой руки \"Одиссей\"",
		DATIVE = "левой руке \"Одиссей\"",
		ACCUSATIVE = "левую руку \"Одиссей\"",
		INSTRUMENTAL = "левой рукой \"Одиссей\"",
		PREPOSITIONAL = "левой руке \"Одиссей\"",
	)

/obj/item/mecha_parts/part/odysseus_right_arm
	name="Odysseus Right Arm"
	gender = FEMALE
	desc="Правая рука экзоскелета \"Одиссей\". Разъёмы питания и передачи данных совместимы с большинством инструментов экзоскелетов."
	icon_state = "odysseus_r_arm"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/odysseus_right_arm/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/odysseus_right_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука \"Одиссей\"",
		GENITIVE = "правой руки \"Одиссей\"",
		DATIVE = "правой руке \"Одиссей\"",
		ACCUSATIVE = "правую руку \"Одиссей\"",
		INSTRUMENTAL = "правой рукой \"Одиссей\"",
		PREPOSITIONAL = "правой руке \"Одиссей\"",
	)

/obj/item/mecha_parts/part/odysseus_left_leg
	name="Odysseus Left Leg"
	gender = FEMALE
	desc="Левая нога экзоскелета \"Одиссей\". Содержит довольно сложные сервоприводы и системы поддержания равновесия."
	icon_state = "odysseus_l_leg"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/odysseus_left_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/odysseus_left_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая нога \"Одиссей\"",
		GENITIVE = "левой ноги \"Одиссей\"",
		DATIVE = "левой ноге \"Одиссей\"",
		ACCUSATIVE = "левую ногу \"Одиссей\"",
		INSTRUMENTAL = "левой ногой \"Одиссей\"",
		PREPOSITIONAL = "левой ноге \"Одиссей\"",
	)

/obj/item/mecha_parts/part/odysseus_right_leg
	name="Odysseus Right Leg"
	gender = FEMALE
	desc="Правая нога экзоскелета \"Одиссей\". Содержит довольно сложные сервоприводы и системы поддержания равновесия."
	icon_state = "odysseus_r_leg"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/part/odysseus_right_leg/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/part/odysseus_right_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая нога \"Одиссей\"",
		GENITIVE = "правой ноги \"Одиссей\"",
		DATIVE = "правой ноге \"Одиссей\"",
		ACCUSATIVE = "правую ногу \"Одиссей\"",
		INSTRUMENTAL = "правой ногой \"Одиссей\"",
		PREPOSITIONAL = "правой ноге \"Одиссей\"",
	)

/*/obj/item/mecha_parts/part/odysseus_armour
	name="Odysseus Carapace"
	icon_state = "odysseus_armour"
	origin_tech = "materials=3;engineering=3")*/

///////// Circuitboards

/obj/item/circuitboard/mecha
	icon_state = "std_mod"
	board_type = "other"
	greyscale_config = null
	flags = CONDUCT
	force = 5
	throwforce = 5
	throw_speed = 3
	throw_range = 15

/obj/item/circuitboard/mecha/ripley

/obj/item/circuitboard/mecha/ripley/main
	board_name = "Ripley Central Control Module"
	icon_state = "mainboard"

/obj/item/circuitboard/mecha/ripley/peripherals
	board_name = "Ripley Peripherals Control Module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/gygax
	origin_tech = "programming=4;combat=3;engineering=3"

/obj/item/circuitboard/mecha/gygax/main
	board_name = "Gygax Central Control Module"
	icon_state = "mainboard"

/obj/item/circuitboard/mecha/gygax/peripherals
	board_name = "Gygax Peripherals Control Module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/gygax/targeting
	board_name = "Gygax Weapon Control and Targeting Module"
	icon_state = "mcontroller"
	origin_tech = "programming=4;combat=4"

/obj/item/circuitboard/mecha/durand
	origin_tech = "programming=4;combat=3;engineering=3"

/obj/item/circuitboard/mecha/durand/main
	board_name = "Durand Central Control Module"
	icon_state = "mainboard"

/obj/item/circuitboard/mecha/durand/peripherals
	board_name = "Durand Peripherals Control Module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/durand/targeting
	board_name = "Durand Weapon Control and Targeting Module"
	icon_state = "mcontroller"
	origin_tech = "programming=4;combat=4;engineering=3"

/obj/item/circuitboard/mecha/phazon
	origin_tech = "programming=5;plasmatech=4"

/obj/item/circuitboard/mecha/phazon/main
	board_name = "Phazon Central Control Module"
	icon_state = "mainboard"

/obj/item/circuitboard/mecha/phazon/peripherals
	board_name = "Phazon Peripherals Control Module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/phazon/targeting
	board_name = "Phazon Weapon Control and Targeting Module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/honker
	origin_tech = "programming=3;engineering=3"

/obj/item/circuitboard/mecha/honker/main
	board_name = "H.O.N.K Central Control Module"
	icon_state = "mainboard"

/obj/item/circuitboard/mecha/honker/peripherals
	board_name = "H.O.N.K Peripherals Control Module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/honker/targeting
	board_name = "H.O.N.K Weapon Control and Targeting Module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/reticence
	origin_tech = "programming=3;engineering=3"

/obj/item/circuitboard/mecha/reticence/main
	board_name = "Reticence Central Control Module"
	icon_state = "mainboard"

/obj/item/circuitboard/mecha/reticence/peripherals
	board_name = "Reticence Peripherals Control Module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/reticence/targeting
	board_name = "Reticence Weapon Control and Targeting Module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/odysseus
	origin_tech = "programming=3;biotech=3"

/obj/item/circuitboard/mecha/odysseus/main
	board_name = "Odysseus Central Control Module"
	icon_state = "mainboard"

/obj/item/circuitboard/mecha/odysseus/peripherals
	board_name = "Odysseus Peripherals Control Module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/clarke
	origin_tech = "programming=3"

/obj/item/circuitboard/mecha/clarke/peripherals
	board_name = "Clarke Peripherals Control module"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/clarke/main
	board_name = "Clarke Central Control module"
	icon_state = "mainboard"

/obj/item/circuitboard/mecha/pod
	board_name = "Space Pod Mainboard"
	icon_state = "mainboard"
