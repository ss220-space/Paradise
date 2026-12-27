/obj/item/stamp
	name = "rubber stamp"
	gender = FEMALE
	desc = "Резиновая печать для заверения документов."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "stamp-ok"
	item_state = "stamp"
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3
	materials = list(MAT_METAL=60)
	item_color = "cargo" //Если у кого-то как у меня возникнет непонимание зачем вообще нужен этот параметр, то он нужен для окрашивания вещей в стиральной машине...
	pressure_resistance = 2
	attack_verb = list("опечатал")
	var/list/stamp_sounds = list('sound/effects/stamp1.ogg','sound/effects/stamp2.ogg','sound/effects/stamp3.ogg')

/obj/item/stamp/get_ru_names()
	return alist(
		NOMINATIVE = "печать",
		GENITIVE = "печати",
		DATIVE = "печати",
		ACCUSATIVE = "печать",
		INSTRUMENTAL = "печатью",
		PREPOSITIONAL = "печати",
	)

/obj/item/stamp/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(ATTACK_CHAIN_SUCCESS_CHECK(.))
		playsound(loc, pick(stamp_sounds), 35, TRUE, -1)

/obj/item/stamp/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] stamps 'VOID' on [user.p_their()] forehead, then promptly falls over, dead."))
	playsound(user, 'sound/items/handling/standard_stamp.ogg', 50, vary = TRUE)
	return OXYLOSS

/obj/item/stamp/qm
	name = "Quartermaster's rubber stamp"
	icon_state = "stamp-qm"
	item_color = "qm"
	dye_color = DYE_QM

/obj/item/stamp/qm/get_ru_names()
	return alist(
		NOMINATIVE = "печать квартирмейстера",
		GENITIVE = "печати квартирмейстера",
		DATIVE = "печати квартирмейстера",
		ACCUSATIVE = "печать квартирмейстера",
		INSTRUMENTAL = "печатью квартирмейстера",
		PREPOSITIONAL = "печати квартирмейстера",
	)

/obj/item/stamp/law
	name = "Law office's rubber stamp"
	icon_state = "stamp-law"
	dye_color = DYE_LAW

/obj/item/stamp/law/get_ru_names()
	return alist(
		NOMINATIVE = "печать юридического отдела",
		GENITIVE = "печати юридического отдела",
		DATIVE = "печати юридического отдела",
		ACCUSATIVE = "печать юридического отдела",
		INSTRUMENTAL = "печатью юридического отдела",
		PREPOSITIONAL = "печати юридического отдела",
	)

/obj/item/stamp/captain
	name = "captain's rubber stamp"
	icon_state = "stamp-cap"
	item_color = "captain"
	dye_color = DYE_CAPTAIN

/obj/item/stamp/captain/get_ru_names()
	return alist(
		NOMINATIVE = "печать капитана",
		GENITIVE = "печати капитана",
		DATIVE = "печати капитана",
		ACCUSATIVE = "печать капитана",
		INSTRUMENTAL = "печатью капитана",
		PREPOSITIONAL = "печати капитана",
	)

/obj/item/stamp/hop
	name = "head of personnel's rubber stamp"
	icon_state = "stamp-hop"
	item_color = "hop"
	dye_color = DYE_HOP

/obj/item/stamp/hop/get_ru_names()
	return alist(
		NOMINATIVE = "печать главы персонала",
		GENITIVE = "печати главы персонала",
		DATIVE = "печати главы персонала",
		ACCUSATIVE = "печать главы персонала",
		INSTRUMENTAL = "печатью главы персонала",
		PREPOSITIONAL = "печати главы персонала",
	)

/obj/item/stamp/hos
	name = "head of security's rubber stamp"
	icon_state = "stamp-hos"
	item_color = "hosred"
	dye_color = DYE_HOS

/obj/item/stamp/hos/get_ru_names()
	return alist(
		NOMINATIVE = "печать главы службы безопасности",
		GENITIVE = "печати главы службы безопасности",
		DATIVE = "печати главы службы безопасности",
		ACCUSATIVE = "печать главы службы безопасности",
		INSTRUMENTAL = "печатью главы службы безопасности",
		PREPOSITIONAL = "печати главы службы безопасности",
	)

/obj/item/stamp/warden
	name = "warden's rubber stamp"
	icon_state = "stamp-ward"
	item_color = "hosred"

/obj/item/stamp/warden/get_ru_names()
	return alist(
		NOMINATIVE = "печать смотрителя",
		GENITIVE = "печати смотрителя",
		DATIVE = "печати смотрителя",
		ACCUSATIVE = "печать смотрителя",
		INSTRUMENTAL = "печатью смотрителя",
		PREPOSITIONAL = "печати смотрителя",
	)

/obj/item/stamp/ce
	name = "chief engineer's rubber stamp"
	icon_state = "stamp-ce"
	item_color = "chief"
	dye_color = DYE_CE

/obj/item/stamp/ce/get_ru_names()
	return alist(
		NOMINATIVE = "печать старшего инженера",
		GENITIVE = "печати старшего инженера",
		DATIVE = "печати старшего инженера",
		ACCUSATIVE = "печать старшего инженера",
		INSTRUMENTAL = "печатью старшего инженера",
		PREPOSITIONAL = "печати старшего инженера",
	)

/obj/item/stamp/rd
	name = "research director's rubber stamp"
	icon_state = "stamp-rd"
	item_color = "director"
	dye_color = DYE_RD

/obj/item/stamp/rd/get_ru_names()
	return alist(
		NOMINATIVE = "печать научного руководителя",
		GENITIVE = "печати научного руководителя",
		DATIVE = "печати научного руководителя",
		ACCUSATIVE = "печать научного руководителя",
		INSTRUMENTAL = "печатью научного руководителя",
		PREPOSITIONAL = "печати научного руководителя",
	)

/obj/item/stamp/cmo
	name = "chief medical officer's rubber stamp"
	icon_state = "stamp-cmo"
	item_color = "medical"
	dye_color = DYE_CMO

/obj/item/stamp/cmo/get_ru_names()
	return alist(
		NOMINATIVE = "печать главного врача",
		GENITIVE = "печати главного врача",
		DATIVE = "печати главного врача",
		ACCUSATIVE = "печать главного врача",
		INSTRUMENTAL = "печатью главного врача",
		PREPOSITIONAL = "печати главного врача",
	)

/obj/item/stamp/granted
	name = "GRANTED rubber stamp"
	item_color = "qm"

/obj/item/stamp/granted/get_ru_names()
	return alist(
		NOMINATIVE = "печать \"ОДОБРЕНО\"",
		GENITIVE = "печати \"ОДОБРЕНО\"",
		DATIVE = "печати \"ОДОБРЕНО\"",
		ACCUSATIVE = "печать \"ОДОБРЕНО\"",
		INSTRUMENTAL = "печатью \"ОДОБРЕНО\"",
		PREPOSITIONAL = "печати \"ОДОБРЕНО\"",
	)

/obj/item/stamp/denied
	name = "DENIED rubber stamp"
	icon_state = "stamp-deny"
	item_color = "redcoat"
	dye_color = DYE_REDCOAT

/obj/item/stamp/denied/get_ru_names()
	return alist(
		NOMINATIVE = "печать \"ОТКАЗАНО\"",
		GENITIVE = "печати \"ОТКАЗАНО\"",
		DATIVE = "печати \"ОТКАЗАНО\"",
		ACCUSATIVE = "печать \"ОТКАЗАНО\"",
		INSTRUMENTAL = "печатью \"ОТКАЗАНО\"",
		PREPOSITIONAL = "печати \"ОТКАЗАНО\"",
	)

/obj/item/stamp/clown
	name = "clown's rubber stamp"
	icon_state = "stamp-clown"
	item_color = "clown"
	dye_color = DYE_CLOWN

/obj/item/stamp/clown/get_ru_names()
	return alist(
		NOMINATIVE = "печать клоуна",
		GENITIVE = "печати клоуна",
		DATIVE = "печати клоуна",
		ACCUSATIVE = "печать клоуна",
		INSTRUMENTAL = "печатью клоуна",
		PREPOSITIONAL = "печати клоуна",
	)

/obj/item/stamp/rep
	name = "Nanotrasen Representative's rubber stamp"
	icon_state = "stamp-rep"
	item_color = "rep"

/obj/item/stamp/rep/get_ru_names()
	return alist(
		NOMINATIVE = "печать представителя \"Нанотрейзен\"",
		GENITIVE = "печати представителя \"Нанотрейзен\"",
		DATIVE = "печати представителя \"Нанотрейзен\"",
		ACCUSATIVE = "печать представителя \"Нанотрейзен\"",
		INSTRUMENTAL = "печатью представителя \"Нанотрейзен\"",
		PREPOSITIONAL = "печати представителя \"Нанотрейзен\"",
	)

/obj/item/stamp/magistrate
	name = "Magistrate's rubber stamp"
	icon_state = "stamp-magistrate"
	item_color = "rep"
	dye_color = DYE_LAW

/obj/item/stamp/magistrate/get_ru_names()
	return alist(
		NOMINATIVE = "печать магистрата",
		GENITIVE = "печати магистрата",
		DATIVE = "печати магистрата",
		ACCUSATIVE = "печать магистрата",
		INSTRUMENTAL = "печатью магистрата",
		PREPOSITIONAL = "печати магистрата",
	)

/obj/item/stamp/centcom
	name = "Central Command rubber stamp"
	icon_state = "stamp-cent"
	item_color = "centcom"
	dye_color = DYE_CENTCOM

/obj/item/stamp/centcom/get_ru_names()
	return alist(
		NOMINATIVE = "печать Центрального командования",
		GENITIVE = "печати Центрального командования",
		DATIVE = "печати Центрального командования",
		ACCUSATIVE = "печать Центрального командования",
		INSTRUMENTAL = "печатью Центрального командования",
		PREPOSITIONAL = "печати Центрального командования",
	)

/obj/item/stamp/ploho
	name = "'Very Bad, Redo' rubber stamp"
	icon_state = "stamp-ploho"
	item_color = "hop"

/obj/item/stamp/ploho/get_ru_names()
	return alist(
		NOMINATIVE = "печать \"ОЧЕНЬ ПЛОХО, ПЕРЕДЕЛАТЬ\"",
		GENITIVE = "печати \"ОЧЕНЬ ПЛОХО, ПЕРЕДЕЛАТЬ\"",
		DATIVE = "печати \"ОЧЕНЬ ПЛОХО, ПЕРЕДЕЛАТЬ\"",
		ACCUSATIVE = "печать \"ОЧЕНЬ ПЛОХО, ПЕРЕДЕЛАТЬ\"",
		INSTRUMENTAL = "печатью \"ОЧЕНЬ ПЛОХО, ПЕРЕДЕЛАТЬ\"",
		PREPOSITIONAL = "печати \"ОЧЕНЬ ПЛОХО, ПЕРЕДЕЛАТЬ\"",
	)

/obj/item/stamp/BIGdeny
	name = "BIG DENY rubber stamp"
	icon_state = "stamp-BIGdeny"
	item_color = "redcoat"
	dye_color = DYE_REDCOAT

/obj/item/stamp/BIGdeny/get_ru_names()
	return alist(
		NOMINATIVE = "печать \"КАТЕГОРИЧЕСКИ ОТКАЗАНО\"",
		GENITIVE = "печати \"КАТЕГОРИЧЕСКИ ОТКАЗАНО\"",
		DATIVE = "печати \"КАТЕГОРИЧЕСКИ ОТКАЗАНО\"",
		ACCUSATIVE = "печать \"КАТЕГОРИЧЕСКИ ОТКАЗАНО\"",
		INSTRUMENTAL = "печатью \"КАТЕГОРИЧЕСКИ ОТКАЗАНО\"",
		PREPOSITIONAL = "печати \"КАТЕГОРИЧЕСКИ ОТКАЗАНО\"",
	)

/obj/item/stamp/navcom
	name = "Nanotrasen Naval Command rubber stamp"
	icon_state = "stamp-navcom"
	item_color = "captain"
	dye_color = DYE_CENTCOM

/obj/item/stamp/navcom/get_ru_names()
	return alist(
		NOMINATIVE = "печать командования флота \"Нанотрейзен\"",
		GENITIVE = "печати командования флота \"Нанотрейзен\"",
		DATIVE = "печати командования флота \"Нанотрейзен\"",
		ACCUSATIVE = "печать командования флота \"Нанотрейзен\"",
		INSTRUMENTAL = "печатью командования флота \"Нанотрейзен\"",
		PREPOSITIONAL = "печати командования флота \"Нанотрейзен\"",
	)

/obj/item/stamp/syndicate
	name = "suspicious rubber stamp"
	icon_state = "stamp-syndicate"
	item_color = "syndicate"
	dye_color = DYE_SYNDICATE

/obj/item/stamp/syndicate/get_ru_names()
	return alist(
		NOMINATIVE = "подозрительная печать",
		GENITIVE = "подозрительной печати",
		DATIVE = "подозрительной печати",
		ACCUSATIVE = "подозрительную печать",
		INSTRUMENTAL = "подозрительной печатью",
		PREPOSITIONAL = "подозрительной печати",
	)

/obj/item/stamp/syndicate/taipan
	name = "taipan rubber stamp"
	icon_state = "stamp-taipan"

/obj/item/stamp/syndicate/taipan/get_ru_names()
	return alist(
		NOMINATIVE = "печать Тайпана",
		GENITIVE = "печати Тайпана",
		DATIVE = "печати Тайпана",
		ACCUSATIVE = "печать Тайпана",
		INSTRUMENTAL = "печатью Тайпана",
		PREPOSITIONAL = "печати Тайпана",
	)

/obj/item/stamp/mime
	name = "mime's rubber stamp"
	icon_state = "stamp-mime"
	item_color = "mime"
	dye_color = DYE_MIME

/obj/item/stamp/mime/get_ru_names()
	return alist(
		NOMINATIVE = "печать мима",
		GENITIVE = "печати мима",
		DATIVE = "печати мима",
		ACCUSATIVE = "печать мима",
		INSTRUMENTAL = "печатью мима",
		PREPOSITIONAL = "печати мима",
	)

/obj/item/stamp/ussp
	name = "Old USSP rubber stamp"
	icon_state = "stamp-ussp"
	item_color = "redcoat"
	dye_color = DYE_REDCOAT

/obj/item/stamp/ussp/get_ru_names()
	return alist(
		NOMINATIVE = "печать СССП",
		GENITIVE = "печати СССП",
		DATIVE = "печати СССП",
		ACCUSATIVE = "печать СССП",
		INSTRUMENTAL = "печатью СССП",
		PREPOSITIONAL = "печати СССП",
	)

/obj/item/stamp/solgov
	name = "Solar Federation rubber stamp"
	icon_state = "stamp-solgov"
	item_color = "solgov"

/obj/item/stamp/solgov/get_ru_names()
	return alist(
		NOMINATIVE = "печать Солнечной Федерации",
		GENITIVE = "печати Солнечной Федерации",
		DATIVE = "печати Солнечной Федерации",
		ACCUSATIVE = "печать Солнечной Федерации",
		INSTRUMENTAL = "печатью Солнечной Федерации",
		PREPOSITIONAL = "печати Солнечной Федерации",
	)
