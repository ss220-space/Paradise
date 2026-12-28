/obj/item/implant/sad_trombone
	name = "sad trombone bio-chip"
	activated = BIOCHIP_ACTIVATED_PASSIVE
	trigger_emotes = list("deathgasp")
	// If something forces the clown to fake death, it's pretty funny to still see the sad trombone played
	trigger_causes = BIOCHIP_EMOTE_TRIGGER_UNINTENTIONAL|BIOCHIP_TRIGGER_DEATH_ANY
	implant_data = /datum/implant_fluff/sad_trombone
	implant_state = "implant-honk"

/obj/item/implant/sad_trombone/emote_trigger(emote, mob/source, intentional)
	activate()

/obj/item/implant/sad_trombone/death_trigger(mob/user, gibbed)
	activate()

/obj/item/implant/sad_trombone/activate(cause)
	playsound(loc, 'sound/misc/sadtrombone.ogg', 50, FALSE)
	return ..()

/obj/item/implanter/sad_trombone
	name = "bio-chip implanter (sad trombone)"
	imp = /obj/item/implant/sad_trombone

/obj/item/implantcase/sad_trombone
	name = "bio-chip case - 'Sad Trombone'"
	desc = "Стеклянный контейнер с биочипом \"Печальный тромбон\"."
	imp = /obj/item/implant/sad_trombone

/// Returns the six default Russian case forms.
/obj/item/implantcase/sad_trombone/get_ru_names()
	return alist(
		NOMINATIVE = "контейнер для биочипа — \"Печальный тромбон\"",
		GENITIVE = "контейнера для биочипа — \"Печальный тромбон\"",
		DATIVE = "контейнеру для биочипа — \"Печальный тромбон\"",
		ACCUSATIVE = "контейнер для биочипа — \"Печальный тромбон\"",
		INSTRUMENTAL = "контейнером для биочипа — \"Печальный тромбон\"",
		PREPOSITIONAL = "контейнере для биочипа — \"Печальный тромбон\"",
	)
