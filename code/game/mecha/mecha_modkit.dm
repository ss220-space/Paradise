/obj/item/mecha_modkit
	name = "mecha modification kit"
	desc = "A kit to modify your mech. This one doesn't do anything."
	icon = 'icons/obj/module.dmi'
	icon_state = "harddisk_mini"
	var/install_time = 15

/obj/item/mecha_modkit/proc/install(obj/mecha/mech, mob/user)
	if(user)
		to_chat(user, span_notice("You install [src] into [mech]."))
	return TRUE

/obj/item/mecha_modkit/voice
	name = "mecha voice modification kit : Standard"
	gender = MALE
	desc = "Этот набор меняет голос бортовой системы экзоскелета на стандартный."
	var/nominalsound = 'sound/mecha/nominal.ogg'
	var/zoomsound = 'sound/mecha/imag_enh.ogg'
	var/critdestrsound = 'sound/mecha/critdestr.ogg'
	var/weapdestrsound = 'sound/mecha/weapdestr.ogg'
	var/lowpowersound = 'sound/mecha/lowpower.ogg'
	var/longactivationsound = 'sound/mecha/nominal.ogg'

/obj/item/mecha_modkit/voice/install(obj/mecha/mech, mob/living/carbon/user)
	if(istype(mech, /obj/mecha/combat/reticence) && user)
		to_chat(user, span_warning("You attempt to install [src] into [mech], but an invisible barrier prevents you from doing so!"))
		return FALSE
	if(istype(mech, /obj/mecha/combat/honker) && user)
		to_chat(user, span_warning("You attempt to install [src] into [mech], but you somehow trip before you get it in!"))
		user.Weaken(16 SECONDS)
		playsound(user.loc, 'sound/misc/slip.ogg', 50, TRUE, -3)
		return FALSE
	mech.nominalsound = nominalsound
	mech.zoomsound = zoomsound
	mech.critdestrsound = critdestrsound
	mech.weapdestrsound = weapdestrsound
	mech.lowpowersound = lowpowersound
	mech.longactivationsound = longactivationsound
	..()

/obj/item/mecha_modkit/voice/nanotrasen
	name = "mecha voice modification kit : Nanotrasen"
	desc = "Этот набор меняет голос бортовой системы экзоскелета на голос \"Нанотрейзен\"."
	nominalsound = 'sound/mecha/nominalnano.ogg'
	zoomsound = 'sound/mecha/imag_enhnano.ogg'
	critdestrsound = 'sound/mecha/critdestrnano.ogg'
	weapdestrsound = 'sound/mecha/weapdestrnano.ogg'
	lowpowersound = 'sound/mecha/lowpowernano.ogg'
	longactivationsound = 'sound/mecha/LongNanoActivation.ogg'

/obj/item/mecha_modkit/voice/syndicate
	name = "mecha voice modification kit : Syndicate"
	desc = "Этот подозрительный набор меняет голос бортовой системы экзоскелета на голос \"Синдиката\"."
	origin_tech = "syndicate=1"
	nominalsound = 'sound/mecha/nominalsyndi.ogg'
	zoomsound = 'sound/mecha/imag_enhsyndi.ogg'
	critdestrsound = 'sound/mecha/critdestrsyndi.ogg'
	weapdestrsound = 'sound/mecha/weapdestrsyndi.ogg'
	lowpowersound = 'sound/mecha/lowpowersyndi.ogg'
	longactivationsound = 'sound/mecha/LongSyndiActivation.ogg'

/obj/item/mecha_modkit/voice/honk
	name = "mecha voice modification kit : Honk"
	desc = "Этот набор меняет голос бортовой системы экзоскелета на голос \"Х.О.Н.К.\". Но зачем?"
	nominalsound = 'sound/items/bikehorn.ogg'
	zoomsound = 'sound/items/bikehorn.ogg'
	critdestrsound = 'sound/items/Airhorn2.ogg'
	weapdestrsound = 'sound/items/Airhorn2.ogg'
	lowpowersound = 'sound/items/Airhorn2.ogg'
	longactivationsound = 'sound/items/bikehorn.ogg'

/obj/item/mecha_modkit/voice/silent
	name = "mecha voice modification kit : Silent"
	desc = "Этот набор отключает голос бортовой системы экзоскелета."
	nominalsound = null
	zoomsound = null
	critdestrsound = null
	weapdestrsound = null
	lowpowersound = null
	longactivationsound = null

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_modkit/voice/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_modkit/voice/get_ru_names()
	if(initial(name) != /obj/item/mecha_modkit/voice::name)
		return ..()
	return alist(
		NOMINATIVE = "набор настройки голоса экзоскелета: стандартный",
		GENITIVE = "набора настройки голоса экзоскелета: стандартный",
		DATIVE = "набору настройки голоса экзоскелета: стандартный",
		ACCUSATIVE = "набор настройки голоса экзоскелета: стандартный",
		INSTRUMENTAL = "набором настройки голоса экзоскелета: стандартный",
		PREPOSITIONAL = "наборе настройки голоса экзоскелета: стандартный",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_modkit/voice/nanotrasen/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_modkit/voice/nanotrasen/get_ru_names()
	if(initial(name) != /obj/item/mecha_modkit/voice/nanotrasen::name)
		return ..()
	return alist(
		NOMINATIVE = "набор настройки голоса экзоскелета: \"Нанотрейзен\"",
		GENITIVE = "набора настройки голоса экзоскелета: \"Нанотрейзен\"",
		DATIVE = "набору настройки голоса экзоскелета: \"Нанотрейзен\"",
		ACCUSATIVE = "набор настройки голоса экзоскелета: \"Нанотрейзен\"",
		INSTRUMENTAL = "набором настройки голоса экзоскелета: \"Нанотрейзен\"",
		PREPOSITIONAL = "наборе настройки голоса экзоскелета: \"Нанотрейзен\"",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_modkit/voice/syndicate/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_modkit/voice/syndicate/get_ru_names()
	if(initial(name) != /obj/item/mecha_modkit/voice/syndicate::name)
		return ..()
	return alist(
		NOMINATIVE = "набор настройки голоса экзоскелета: \"Синдикат\"",
		GENITIVE = "набора настройки голоса экзоскелета: \"Синдикат\"",
		DATIVE = "набору настройки голоса экзоскелета: \"Синдикат\"",
		ACCUSATIVE = "набор настройки голоса экзоскелета: \"Синдикат\"",
		INSTRUMENTAL = "набором настройки голоса экзоскелета: \"Синдикат\"",
		PREPOSITIONAL = "наборе настройки голоса экзоскелета: \"Синдикат\"",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_modkit/voice/honk/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_modkit/voice/honk/get_ru_names()
	if(initial(name) != /obj/item/mecha_modkit/voice/honk::name)
		return ..()
	return alist(
		NOMINATIVE = "набор настройки голоса экзоскелета: \"Х.О.Н.К.\"",
		GENITIVE = "набора настройки голоса экзоскелета: \"Х.О.Н.К.\"",
		DATIVE = "набору настройки голоса экзоскелета: \"Х.О.Н.К.\"",
		ACCUSATIVE = "набор настройки голоса экзоскелета: \"Х.О.Н.К.\"",
		INSTRUMENTAL = "набором настройки голоса экзоскелета: \"Х.О.Н.К.\"",
		PREPOSITIONAL = "наборе настройки голоса экзоскелета: \"Х.О.Н.К.\"",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_modkit/voice/silent/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_modkit/voice/silent/get_ru_names()
	if(initial(name) != /obj/item/mecha_modkit/voice/silent::name)
		return ..()
	return alist(
		NOMINATIVE = "набор настройки голоса экзоскелета: беззвучный",
		GENITIVE = "набора настройки голоса экзоскелета: беззвучный",
		DATIVE = "набору настройки голоса экзоскелета: беззвучный",
		ACCUSATIVE = "набор настройки голоса экзоскелета: беззвучный",
		INSTRUMENTAL = "набором настройки голоса экзоскелета: беззвучный",
		PREPOSITIONAL = "наборе настройки голоса экзоскелета: беззвучный",
	)
