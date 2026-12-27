
//////////////////////
//		Raw Meat	//
//////////////////////

/obj/item/reagent_containers/food/snacks/meat
	name = "meat"
	desc = "Кусок сырого мяса. Большинство гуманоидов не стало бы есть его в сыром виде."
	w_class = WEIGHT_CLASS_SMALL
	gender = MALE
	icon_state = "meat"
	filling_color = "#FF1C1C"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("мяса" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/meat/get_ru_names()
	return alist(
		NOMINATIVE = "кусок мяса",
		GENITIVE = "куска мяса",
		DATIVE = "куску мяса",
		ACCUSATIVE = "кусок мяса",
		INSTRUMENTAL = "куском мяса",
		PREPOSITIONAL = "куске мяса",
	)

/obj/item/reagent_containers/food/snacks/meat/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !I.sharp)
		return .

	if(!isturf(loc))
		to_chat(user, span_warning("Вы не можете порезать [declent_ru(ACCUSATIVE)] [ismob(loc) ? "в инвентаре" : "в [loc.declent_ru(PREPOSITIONAL)]"]."))
		return .

	var/static/list/acceptable_surfaces = typecacheof(list(
		/obj/structure/table,
		/obj/machinery/optable,
		/obj/item/storage/bag/tray,
	))
	var/acceptable = FALSE
	for(var/thing in loc)
		if(is_type_in_typecache(thing, acceptable_surfaces))
			acceptable = TRUE
			break
	if(!acceptable)
		to_chat(user, span_warning("Вы не можете порезать [declent_ru(ACCUSATIVE)] тут, поверхность слишком неудобная!"))
		return .

	. |= ATTACK_CHAIN_BLOCKED_ALL
	var/strips_amount = 3
	if(istype(I, /obj/item/kitchen/knife) || istype(I, /obj/item/scalpel))
		user.visible_message(
			span_notice("[user] реж[PLUR_ET_UT(user)] мясо тонкими полосками."),
			span_notice("Вы режете мясо тонкими полосками."),
		)
	else
		strips_amount = 1
		user.visible_message(
			span_notice("[user] грубо реж[PLUR_ET_UT(user)] мясо тонкими полосками."),
			span_notice("Вы грубо режете мясо тонкими полосками."),
		)
	for(var/i = 1 to strips_amount)
		var/obj/item/reagent_containers/food/snacks/rawcutlet/cutlet = new(loc)
		transfer_fingerprints_to(cutlet)
		cutlet.add_fingerprint(user)
	qdel(src)

/obj/item/reagent_containers/food/snacks/meat/burn()
	visible_message(span_notice("Готово: [declent_ru(NOMINATIVE)]!"))
	new /obj/item/reagent_containers/food/snacks/roasted_meat(loc)
	qdel(src)

/obj/item/reagent_containers/food/snacks/roasted_meat
	name = "roasted meat"
	desc = "Хорошо прожаренный стейк. Отличный источник белков и жиров."
	w_class = WEIGHT_CLASS_SMALL
	resistance_flags = LAVA_PROOF | FIRE_PROOF
	icon_state = "roasted_meat"
	lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("мяса" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/roasted_meat/get_ru_names()
	return alist(
		NOMINATIVE = "жаренное мясо",
		GENITIVE = "жаренного мяса",
		DATIVE = "жаренному мясу",
		ACCUSATIVE = "жаренное мясо",
		INSTRUMENTAL = "жаренным мясом",
		PREPOSITIONAL = "жаренном мясе",
	)

/obj/item/reagent_containers/food/snacks/meat/syntiflesh
	name = "synthetic meat"
	desc = "Выращенный в лаборатории кусок мяса."

/obj/item/reagent_containers/food/snacks/meat/syntiflesh/get_ru_names()
	return alist(
		NOMINATIVE = "кусок синтетического мяса",
		GENITIVE = "куска синтетического мяса",
		DATIVE = "куску синтетического мяса",
		ACCUSATIVE = "кусок синтетического мяса",
		INSTRUMENTAL = "куском синтетического мяса",
		PREPOSITIONAL = "куске синтетического мяса",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid
	name = "humanoid meat"
	gender = NEUTER
	var/subjectname = ""
	var/subjectjob = null
	tastes = list("солёного мяса" = 1)

/obj/item/reagent_containers/food/snacks/meat/humanoid/get_ru_names()
	return alist(
		NOMINATIVE = "мясо гуманоида",
		GENITIVE = "мяса гуманоида",
		DATIVE = "мясу гуманоида",
		ACCUSATIVE = "мясо гуманоида",
		INSTRUMENTAL = "мясом гуманоида",
		PREPOSITIONAL = "мясе гуманоида",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/Initialize(mapload, mob/living/carbon/human/victim)
	. = ..()
	if(victim)
		subjectname = victim.real_name
		subjectjob = victim.job
		victim.reagents.trans_to(src, (victim.reagents.total_volume) / victim.meatleft)
		transfer_mob_blood_dna(victim)

		if(!isplasmaman(victim) && !ismachineperson(victim))
			reagents.add_reagent(/datum/reagent/consumable/nutriment, (victim.nutrition / 15) / initial(victim.meatleft))

/obj/item/reagent_containers/food/snacks/meat/humanoid/human
	name = "human meat"
	tastes = list("солёного мяса" = 1)

/obj/item/reagent_containers/food/snacks/meat/humanoid/human/get_ru_names()
	return alist(
		NOMINATIVE = "мясо человека",
		GENITIVE = "мяса человека",
		DATIVE = "мясу человека",
		ACCUSATIVE = "мясо человека",
		INSTRUMENTAL = "мясом человека",
		PREPOSITIONAL = "мясе человека",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/vulpkanin
	name = "vulpkanin meat"
	tastes = list("солёного мяса" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 5)
	icon_state = "meat_vulp"
	filling_color = "#850808"

/obj/item/reagent_containers/food/snacks/meat/humanoid/vulpkanin/get_ru_names()
	return alist(
		NOMINATIVE = "мясо вульпканина",
		GENITIVE = "мяса вульпканина",
		DATIVE = "мясу вульпканина",
		ACCUSATIVE = "мясо вульпканина",
		INSTRUMENTAL = "мясом вульпканина",
		PREPOSITIONAL = "мясе вульпканина",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/tajaran
	name = "tajaran meat"
	tastes = list("солёного мяса" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3)
	icon_state = "meat_tajara"
	filling_color = "#df1919"

/obj/item/reagent_containers/food/snacks/meat/humanoid/tajaran/get_ru_names()
	return alist(
		NOMINATIVE = "мясо таярана",
		GENITIVE = "мяса таярана",
		DATIVE = "мясу таярана",
		ACCUSATIVE = "мясо таярана",
		INSTRUMENTAL = "мясом таярана",
		PREPOSITIONAL = "мясе таярана",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/unathi
	name = "unathi meat"
	tastes = list("курятины" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/medicine/zessulblood = 2)
	icon_state = "meat_unathi"
	filling_color = "#850808"

/obj/item/reagent_containers/food/snacks/meat/humanoid/unathi/get_ru_names()
	return alist(
		NOMINATIVE = "мясо унатха",
		GENITIVE = "мяса унатха",
		DATIVE = "мясу унатха",
		ACCUSATIVE = "мясо унатха",
		INSTRUMENTAL = "мясом унатха",
		PREPOSITIONAL = "мясе унатха",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/drask
	name = "drask meat"
	tastes = list("ледяного мяса" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/drink/cold/ice = 10)
	icon_state = "meat_drask"
	filling_color = "#329983"
	bitesize = 5
	var/type1 = "meat_drask"
	var/type2 = "meat_drask2"

/obj/item/reagent_containers/food/snacks/meat/humanoid/drask/get_ru_names()
	return alist(
		NOMINATIVE = "мясо драска",
		GENITIVE = "мяса драска",
		DATIVE = "мясу драска",
		ACCUSATIVE = "мясо драска",
		INSTRUMENTAL = "мясом драска",
		PREPOSITIONAL = "мясе драска",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/drask/Initialize(mapload)
	. = ..()
	icon_state = pick(type1, type2)

/obj/item/reagent_containers/food/snacks/meat/humanoid/grey
	name = "grey meat"
	tastes = list("солёного мяса" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/medicine/mannitol = 2)
	icon_state = "meat_grey"
	filling_color = "#8d17a5"
	var/type1 = "meat_grey"
	var/type2 = "meat_grey2"

/obj/item/reagent_containers/food/snacks/meat/humanoid/grey/get_ru_names()
	return alist(
		NOMINATIVE = "мясо серого",
		GENITIVE = "мяса серого",
		DATIVE = "мясу серого",
		ACCUSATIVE = "мясо серого",
		INSTRUMENTAL = "мясом серого",
		PREPOSITIONAL = "мясе серого",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/grey/Initialize(mapload)
	. = ..()
	icon_state = pick(type1, type2)

/obj/item/reagent_containers/food/snacks/meat/humanoid/skrell
	name = "skrell meat"
	tastes = list("водянистого мяса" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/water = 20)
	icon_state = "meat_skrell"
	filling_color = "#4d17a5"
	bitesize = 10

/obj/item/reagent_containers/food/snacks/meat/humanoid/skrell/get_ru_names()
	return alist(
		NOMINATIVE = "мясо скрелла",
		GENITIVE = "мяса скрелла",
		DATIVE = "мясу скрелла",
		ACCUSATIVE = "мясо скрелла",
		INSTRUMENTAL = "мясом скрелла",
		PREPOSITIONAL = "мясе скрелла",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/vox
	name = "vox meat"
	tastes = list("курятины" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/toxin = 1)
	icon_state = "meat_vox"
	filling_color = "#0c5ac0"

/obj/item/reagent_containers/food/snacks/meat/humanoid/vox/get_ru_names()
	return alist(
		NOMINATIVE = "мясо вокса",
		GENITIVE = "мяса вокса",
		DATIVE = "мясу вокса",
		ACCUSATIVE = "мясо вокса",
		INSTRUMENTAL = "мясом вокса",
		PREPOSITIONAL = "мясе вокса",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/slime
	name = "slime jelly"
	tastes = list("сладкого желе" = 1)
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/slimejelly = 10)
	icon_state = "meat_slime"
	filling_color = "#11a0cc"
	bitesize = 5

/obj/item/reagent_containers/food/snacks/meat/humanoid/slime/get_ru_names()
	return alist(
		NOMINATIVE = "слизневое желе",
		GENITIVE = "слизневого желе",
		DATIVE = "слизневому желе",
		ACCUSATIVE = "слизневое желе",
		INSTRUMENTAL = "слизневым желе",
		PREPOSITIONAL = "слизневом желе",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/wryn
	name = "wryn meat"
	tastes = list("сладковатого мяса" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 1, /datum/reagent/consumable/sugar = 5)
	icon_state = "meat_wryn"
	filling_color = "#d1be0d"

/obj/item/reagent_containers/food/snacks/meat/humanoid/wryn/get_ru_names()
	return alist(
		NOMINATIVE = "мясо врина",
		GENITIVE = "мяса врина",
		DATIVE = "мясу врина",
		ACCUSATIVE = "мясо врина",
		INSTRUMENTAL = "мясом врина",
		PREPOSITIONAL = "мясе врина",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/kidan
	name = "kidan meat"
	tastes = list("мяса насекомых" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/blood = 1)
	icon_state = "meat_kidan"
	filling_color = "#db9808"

/obj/item/reagent_containers/food/snacks/meat/humanoid/kidan/get_ru_names()
	return alist(
		NOMINATIVE = "мясо кидана",
		GENITIVE = "мяса кидана",
		DATIVE = "мясу кидана",
		ACCUSATIVE = "мясо кидана",
		INSTRUMENTAL = "мясом кидана",
		PREPOSITIONAL = "мясе кидана",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/nian
	name = "nian meat"
	tastes = list("мяса насекомых" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/phosphorus = 5)
	icon_state = "meat_nian"
	filling_color = "#866929"

/obj/item/reagent_containers/food/snacks/meat/humanoid/nian/get_ru_names()
	return alist(
		NOMINATIVE = "мясо луам",
		GENITIVE = "мяса луам",
		DATIVE = "мясу луам",
		ACCUSATIVE = "мясо луам",
		INSTRUMENTAL = "мясом луам",
		PREPOSITIONAL = "мясе луам",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/diona
	name = "diona branch"
	gender = FEMALE
	tastes = list("хрустящей зелени" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 5)
	icon_state = "branch_diona"
	filling_color = "#2d6102"
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/meat/humanoid/diona/get_ru_names()
	return alist(
		NOMINATIVE = "ветка дионы",
		GENITIVE = "ветки дионы",
		DATIVE = "ветке дионы",
		ACCUSATIVE = "ветку дионы",
		INSTRUMENTAL = "веткой дионы",
		PREPOSITIONAL = "ветке дионы",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/nucleation
	name = "nucleation remains"
	gender = PLURAL
	tastes = list("радиоактивной пыли" = 1)
	list_reagents = list(/datum/reagent/radium = 30)
	icon_state = "dust_nucleation"
	filling_color = "#edf5ac"
	bitesize = 10
	foodtype = TOXIC

/obj/item/reagent_containers/food/snacks/meat/humanoid/nucleation/get_ru_names()
	return alist(
		NOMINATIVE = "останки нуклеации",
		GENITIVE = "останков нуклеации",
		DATIVE = "останкам нуклеации",
		ACCUSATIVE = "останки нуклеации",
		INSTRUMENTAL = "останками нуклеации",
		PREPOSITIONAL = "останках нуклеации",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/plasmaman
	name = "plasmaman remains"
	gender = PLURAL
	tastes = list("радиоактивной пыли" = 1)
	list_reagents = list(/datum/reagent/radium = 10, /datum/reagent/plasma = 10)
	icon_state = "dust_plasmaman"
	filling_color = "#a502c5"
	bitesize = 10
	foodtype = TOXIC

/obj/item/reagent_containers/food/snacks/meat/humanoid/plasmaman/get_ru_names()
	return alist(
		NOMINATIVE = "останки плазмолюда",
		GENITIVE = "останков плазмолюда",
		DATIVE = "останкам плазмолюда",
		ACCUSATIVE = "останки плазмолюда",
		INSTRUMENTAL = "останками плазмолюда",
		PREPOSITIONAL = "останках плазмолюда",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/machine
	name = "machine remains"
	gender = PLURAL
	tastes = list("радиоактивной пыли" = 1)
	list_reagents = list(/datum/reagent/iron = 3, /datum/reagent/aluminum = 2, /datum/reagent/lithium = 1, /datum/reagent/mercury = 2, /datum/reagent/metalic_dust = 1)
	icon_state = "dust_machine"
	filling_color = "#403e41"
	bitesize = 9
	foodtype = TOXIC

/obj/item/reagent_containers/food/snacks/meat/humanoid/machine/get_ru_names()
	return alist(
		NOMINATIVE = "останки КПБ",
		GENITIVE = "останков КПБ",
		DATIVE = "останкам КПБ",
		ACCUSATIVE = "останки КПБ",
		INSTRUMENTAL = "останками КПБ",
		PREPOSITIONAL = "останках КПБ",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/monkey
	name = "monkey meat"
	tastes = list("солёного мяса" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2)

/obj/item/reagent_containers/food/snacks/meat/humanoid/monkey/get_ru_names()
	return alist(
		NOMINATIVE = "мясо обезьяны",
		GENITIVE = "мяса обезьяны",
		DATIVE = "мясу обезьяны",
		ACCUSATIVE = "мясо обезьяны",
		INSTRUMENTAL = "мясом обезьяны",
		PREPOSITIONAL = "мясе обезьяны",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/farwa
	name = "farwa meat"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 1)
	tastes = list("солёного мяса" = 1)
	icon_state = "meat_tajara"
	filling_color = "#df1919"

/obj/item/reagent_containers/food/snacks/meat/humanoid/farwa/get_ru_names()
	return alist(
		NOMINATIVE = "мясо фарвы",
		GENITIVE = "мяса фарвы",
		DATIVE = "мясу фарвы",
		ACCUSATIVE = "мясо фарвы",
		INSTRUMENTAL = "мясом фарвы",
		PREPOSITIONAL = "мясе фарвы",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/wolpin
	name = "wolpin meat"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("солёного мяса" = 1)
	icon_state = "meat_vulp"
	filling_color = "#850808"
	bitesize = 2

/obj/item/reagent_containers/food/snacks/meat/humanoid/wolpin/get_ru_names()
	return alist(
		NOMINATIVE = "мясо вульпина",
		GENITIVE = "мяса вульпина",
		DATIVE = "мясу вульпина",
		ACCUSATIVE = "мясо вульпина",
		INSTRUMENTAL = "мясом вульпина",
		PREPOSITIONAL = "мясе вульпина",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/neara
	name = "neara meat"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/water = 5)
	tastes = list("водянистого мяса" = 1)
	icon_state = "meat_skrell"
	filling_color = "#4d17a5"
	bitesize = 4

/obj/item/reagent_containers/food/snacks/meat/humanoid/neara/get_ru_names()
	return alist(
		NOMINATIVE = "мясо неары",
		GENITIVE = "мяса неары",
		DATIVE = "мясу неары",
		ACCUSATIVE = "мясо неары",
		INSTRUMENTAL = "мясом неары",
		PREPOSITIONAL = "мясе неары",
	)

/obj/item/reagent_containers/food/snacks/meat/humanoid/stok
	name = "stok meat"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/medicine/zessulblood = 1)
	tastes = list("курятины" = 1)
	icon_state = "meat_unathi"
	filling_color = "#850808"
	bitesize = 2

/obj/item/reagent_containers/food/snacks/meat/humanoid/stok/get_ru_names()
	return alist(
		NOMINATIVE = "мясо стока",
		GENITIVE = "мяса стока",
		DATIVE = "мясу стока",
		ACCUSATIVE = "мясо стока",
		INSTRUMENTAL = "мясом стока",
		PREPOSITIONAL = "мясе стока",
	)

/obj/item/reagent_containers/food/snacks/meat/slab/meatproduct
	name = "meat product"
	desc = "Брикет из восстановленного мяса, прошедшего химическую обработку."

/obj/item/reagent_containers/food/snacks/meat/slab/meatproduct/get_ru_names()
	return alist(
		NOMINATIVE = "мясной полуфабрикат",
		GENITIVE = "мясного полуфабриката",
		DATIVE = "мясному полуфабрикату",
		ACCUSATIVE = "мясной полуфабрикат",
		INSTRUMENTAL = "мясным полуфабрикатом",
		PREPOSITIONAL = "мясном полуфабрикате",
	)

/obj/item/reagent_containers/food/snacks/meat/slab/gorilla
	name = "gorilla meat"
	gender = NEUTER
	desc = "Куда мясистее обычной обезьянятины."
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1)

/obj/item/reagent_containers/food/snacks/meat/slab/gorilla/get_ru_names()
	return alist(
		NOMINATIVE = "мясо гориллы",
		GENITIVE = "мяса гориллы",
		DATIVE = "мясу гориллы",
		ACCUSATIVE = "мясо гориллы",
		INSTRUMENTAL = "мясом гориллы",
		PREPOSITIONAL = "мясе гориллы",
	)

/obj/item/reagent_containers/food/snacks/meat/bird
	name = "bird meat"
	gender = NEUTER
	desc = "Нежное светлое мясо."
	icon_state = "birdmeat"

/obj/item/reagent_containers/food/snacks/meat/bird/get_ru_names()
	return alist(
		NOMINATIVE = "мясо птицы",
		GENITIVE = "мяса птицы",
		DATIVE = "мясу птицы",
		ACCUSATIVE = "мясо птицы",
		INSTRUMENTAL = "мясом птицы",
		PREPOSITIONAL = "мясе птицы",
	)

/obj/item/reagent_containers/food/snacks/meat/corgi
	name = "corgi meat"
	gender = NEUTER
	desc = "На вкус как разбитые мечты главы персонала."

/obj/item/reagent_containers/food/snacks/meat/corgi/get_ru_names()
	return alist(
		NOMINATIVE = "мясо корги",
		GENITIVE = "мяса корги",
		DATIVE = "мясу корги",
		ACCUSATIVE = "мясо корги",
		INSTRUMENTAL = "мясом корги",
		PREPOSITIONAL = "мясе корги",
	)

/obj/item/reagent_containers/food/snacks/meat/dog
	name = "dog meat"
	gender = FEMALE
	desc = "Не слишком питательно. Но говорят деликатес космокорейцев."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/medicine/epinephrine = 2)

/obj/item/reagent_containers/food/snacks/meat/dog/get_ru_names()
	return alist(
		NOMINATIVE = "собачатина",
		GENITIVE = "собачатины",
		DATIVE = "собачатине",
		ACCUSATIVE = "собачатину",
		INSTRUMENTAL = "собачатиной",
		PREPOSITIONAL = "собачатине",
	)

/obj/item/reagent_containers/food/snacks/meat/pug
	name = "pug meat"
	gender = NEUTER
	desc = "В нарезанном виде уже не такое милое."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/medicine/epinephrine = 2)

/obj/item/reagent_containers/food/snacks/meat/pug/get_ru_names()
	return alist(
		NOMINATIVE = "мясо мопса",
		GENITIVE = "мяса мопса",
		DATIVE = "мясу мопса",
		ACCUSATIVE = "мясо мопса",
		INSTRUMENTAL = "мясом мопса",
		PREPOSITIONAL = "мясе мопса",
	)

/obj/item/reagent_containers/food/snacks/meat/security
	name = "security meat"
	gender = NEUTER
	desc = "Мясо наполненное чувством мужества и долга."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/medicine/epinephrine = 5)

/obj/item/reagent_containers/food/snacks/meat/security/get_ru_names()
	return alist(
		NOMINATIVE = "мясо охранника",
		GENITIVE = "мяса охранника",
		DATIVE = "мясу охранника",
		ACCUSATIVE = "мясо охранника",
		INSTRUMENTAL = "мясом охранника",
		PREPOSITIONAL = "мясе охранника",
	)

/obj/item/reagent_containers/food/snacks/meat/ham
	name = "ham"
	gender = FEMALE
	desc = "Сочный кусок свиного окорока."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/porktonium = 10)

/obj/item/reagent_containers/food/snacks/meat/ham/get_ru_names()
	return alist(
		NOMINATIVE = "ветчина",
		GENITIVE = "ветчины",
		DATIVE = "ветчине",
		ACCUSATIVE = "ветчину",
		INSTRUMENTAL = "ветчиной",
		PREPOSITIONAL = "ветчине",
	)

/obj/item/reagent_containers/food/snacks/meat/ham/old
	name = "жесткая ветчина"
	desc = "Мясо почтенного хряка."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/consumable/porktonium = 10)

/obj/item/reagent_containers/food/snacks/meat/ham/old/get_ru_names()
	return alist(
		NOMINATIVE = "жёсткая ветчина",
		GENITIVE = "жёсткой ветчины",
		DATIVE = "жёсткой ветчине",
		ACCUSATIVE = "жёсткую ветчину",
		INSTRUMENTAL = "жёсткой ветчиной",
		PREPOSITIONAL = "жёсткой ветчине",
	)

/obj/item/reagent_containers/food/snacks/meat/mouse
	name = "мышатина"
	gender = FEMALE
	desc = "На безрыбье и мышь мясо. Кто знает чем питался этот грызун до его подачи к столу."
	icon_state = "meat_clear"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/blood = 3, /datum/reagent/toxin = 1)

/obj/item/reagent_containers/food/snacks/meat/mouse/get_ru_names()
	return alist(
		NOMINATIVE = "мышатина",
		GENITIVE = "мышатины",
		DATIVE = "мышатине",
		ACCUSATIVE = "мышатину",
		INSTRUMENTAL = "мышатиной",
		PREPOSITIONAL = "мышатине",
	)

/obj/item/reagent_containers/food/snacks/meat/meatwheat
	name = "meatwheat clump"
	desc = "На мясо не похоже. Но вы ведь не слишком привередливы?"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/blood = 5)
	filling_color = rgb(150, 0, 0)
	icon_state = "meatwheat_clump"
	bitesize = 4
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/meat/meatwheat/get_ru_names()
	return alist(
		NOMINATIVE = "комок мясопшеницы",
		GENITIVE = "комка мясопшеницы",
		DATIVE = "комку мясопшеницы",
		ACCUSATIVE = "комок мясопшеницы",
		INSTRUMENTAL = "комком мясопшеницы",
		PREPOSITIONAL = "комке мясопшеницы",
	)

/obj/item/reagent_containers/food/snacks/rawcutlet
	name = "raw cutlet"
	gender = FEMALE
	desc = "Тонкая полоска сырого мяса."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "rawcutlet"
	bitesize = 1
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/rawcutlet/get_ru_names()
	return alist(
		NOMINATIVE = "сырая отбивная",
		GENITIVE = "сырой отбивной",
		DATIVE = "сырой отбивной",
		ACCUSATIVE = "сырую отбивную",
		INSTRUMENTAL = "сырой отбивной",
		PREPOSITIONAL = "сырой отбивной",
	)

/obj/item/reagent_containers/food/snacks/rawcutlet/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !I.sharp)
		return .

	if(!isturf(loc))
		to_chat(user, span_warning("Здесь нельзя нарезать [declent_ru(ACCUSATIVE)]."))
		return .

	var/static/list/acceptable_surfaces = typecacheof(list(
		/obj/structure/table,
		/obj/machinery/optable,
		/obj/item/storage/bag/tray,
	))
	var/acceptable = FALSE
	for(var/thing in loc)
		if(is_type_in_typecache(thing, acceptable_surfaces))
			acceptable = TRUE
			break
	if(!acceptable)
		to_chat(user, span_warning("Чтобы нарезать [declent_ru(ACCUSATIVE)], нужен стол или хотя бы поднос."))
		return .

	. |= ATTACK_CHAIN_BLOCKED_ALL
	var/bacon_amount = 2
	if(istype(I, /obj/item/kitchen/knife) || istype(I, /obj/item/scalpel))
		user.visible_message(
			span_notice("[user] нареза[PLUR_ET_YUT(user)] бекон тонкими полосками."),
			span_notice("Вы нарезали бекон тонкими полосками."),
		)
	else
		bacon_amount = 1
		user.visible_message(
			span_notice("[user] неровно среза[PLUR_ET_YUT(user)] полоски бекона."),
			span_notice("Вы неровно срезали полоски бекона."),
		)
	for(var/i = 1 to bacon_amount)
		var/obj/item/reagent_containers/food/snacks/raw_bacon/bacon = new(loc)
		transfer_fingerprints_to(bacon)
		bacon.add_fingerprint(user)
	qdel(src)

//////////////////////////
//		Monster Meat	//
//////////////////////////

// Cannot be used in the usual meat-based food recipies but can be used as cloning pod biomass.

/obj/item/reagent_containers/food/snacks/monstermeat
	// Abstract object used for inheritance. I don't see why you would want one.
	// It's just a convenience to set all monstermeats as biomass-able at once,
	// in the GLOB.cloner_biomass_items list.
	// DOES NOT SPAWN NATURALLY!
	name = "abstract monster meat"
	desc = "A slab of abstract monster meat. This shouldn't exist, contact a coder about this if you are seeing it in-game."
	icon_state = "bearmeat"
	foodtype = MEAT | TOXIC | RAW

/obj/item/reagent_containers/food/snacks/monstermeat/bearmeat
	name = "bear meat"
	gender = FEMALE
	desc = "Кусок мяса для тех, кому и медведь по плечу."
	w_class = WEIGHT_CLASS_SMALL
	filling_color = "#DB0000"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 12, /datum/reagent/medicine/morphine = 5, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("мяса" = 1, "лосося" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/monstermeat/bearmeat/get_ru_names()
	return alist(
		NOMINATIVE = "медвежатина",
		GENITIVE = "медвежатины",
		DATIVE = "медвежатине",
		ACCUSATIVE = "медвежатину",
		INSTRUMENTAL = "медвежатиной",
		PREPOSITIONAL = "медвежатине",
	)

/obj/item/reagent_containers/food/snacks/monstermeat/xenomeat
	name = "meat"
	desc = "Кусок мяса. Совершенно зелёный!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "xenomeat"
	filling_color = "#43DE18"
	bitesize = 6
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("мяса" = 1, "кислоты" = 1)
	foodtype = MEAT | GROSS | RAW

/obj/item/reagent_containers/food/snacks/monstermeat/xenomeat/get_ru_names()
	return alist(
		NOMINATIVE = "ксеномясо",
		GENITIVE = "ксеномяса",
		DATIVE = "ксеномясу",
		ACCUSATIVE = "ксеномясо",
		INSTRUMENTAL = "ксеномясом",
		PREPOSITIONAL = "ксеномясе",
	)

/obj/item/reagent_containers/food/snacks/monstermeat/spidermeat
	name = "spider meat"
	desc = "Паучье мясо. Не слишком аппетитно."
	icon_state = "spidermeat"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/toxin = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("паутины" = 1)

/obj/item/reagent_containers/food/snacks/monstermeat/spidermeat/get_ru_names()
	return alist(
		NOMINATIVE = "мясо паука",
		GENITIVE = "мяса паука",
		DATIVE = "мясу паука",
		ACCUSATIVE = "мясо паука",
		INSTRUMENTAL = "мясом паука",
		PREPOSITIONAL = "мясе паука",
	)

/obj/item/reagent_containers/food/snacks/monstermeat/lizardmeat
	name = "mutant lizard meat"
	desc = "Странный чешуйчатый кусок мяса. Выглядит радиоактивным."
	icon_state = "xenomeat"
	filling_color = "#43DE18"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/toxin = 3)
	tastes = list("жёсткого мяса" = 1)

/obj/item/reagent_containers/food/snacks/monstermeat/lizardmeat/get_ru_names()
	return alist(
		NOMINATIVE = "мясо ящерицы-мутанта",
		GENITIVE = "мяса ящерицы-мутанта",
		DATIVE = "мясу ящерицы-мутанта",
		ACCUSATIVE = "мясо ящерицы-мутанта",
		INSTRUMENTAL = "мясом ящерицы-мутанта",
		PREPOSITIONAL = "мясе ящерицы-мутанта",
	)

/obj/item/reagent_containers/food/snacks/monstermeat/spiderleg
	name = "spider leg"
	desc = "Всё ещё дёргающаяся лапка гигантского паука. Вы ведь не будете это есть, правда?"
	gender = FEMALE
	icon_state = "spiderleg"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/toxin = 2)
	tastes = list("паутины" = 1, "слабых подёргиваний во рту" = 1)

/obj/item/reagent_containers/food/snacks/monstermeat/spiderleg/get_ru_names()
	return alist(
		NOMINATIVE = "паучья лапка",
		GENITIVE = "паучьей лапки",
		DATIVE = "паучьей лапке",
		ACCUSATIVE = "паучью лапку",
		INSTRUMENTAL = "паучьей лапкой",
		PREPOSITIONAL = "паучьей лапке",
	)

/obj/item/reagent_containers/food/snacks/monstermeat/spiderleg/burn()
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] приготовилась!"))
	new /obj/item/reagent_containers/food/snacks/roasted_spiderleg(loc)
	qdel(src)

/obj/item/reagent_containers/food/snacks/raw_bacon
	name = "raw bacon"
	gender = MALE
	desc = "Божий дар человечеству. Осталось только поджарить."
	icon_state = "raw_bacon"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/porktonium = 10)
	tastes = list("бекона" = 1)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/raw_bacon/get_ru_names()
	return alist(
		NOMINATIVE = "сырой бекон",
		GENITIVE = "сырого бекона",
		DATIVE = "сырому бекону",
		ACCUSATIVE = "сырой бекон",
		INSTRUMENTAL = "сырым беконом",
		PREPOSITIONAL = "сыром беконе",
	)

/obj/item/reagent_containers/food/snacks/monstermeat/spidereggs
	name = "spider eggs"
	gender = PLURAL
	desc = "Гроздь сочных паучьих яиц. Отличный гарнир, если вам наплевать на здоровье."
	icon_state = "spidereggs"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/toxin = 2)
	tastes = list("паутины" = 1, "паучьего сока" = 1)

/obj/item/reagent_containers/food/snacks/monstermeat/spidereggs/get_ru_names()
	return alist(
		NOMINATIVE = "яйца паука",
		GENITIVE = "яиц паука",
		DATIVE = "яйцам паука",
		ACCUSATIVE = "яйца паука",
		INSTRUMENTAL = "яйцами паука",
		PREPOSITIONAL = "яйцах паука",
	)

/obj/item/reagent_containers/food/snacks/monstermeat/goliath
	name = "goliath meat"
	desc = "Кусок мяса голиафа. Сейчас не очень съедобно, но в лаве оно готовится отлично."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "goliathmeat"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/toxin = 5)
	tastes = list("жёсткого мяса" = 1)

/obj/item/reagent_containers/food/snacks/monstermeat/goliath/get_ru_names()
	return alist(
		NOMINATIVE = "мясо голиафа",
		GENITIVE = "мяса голиафа",
		DATIVE = "мясу голиафа",
		ACCUSATIVE = "мясо голиафа",
		INSTRUMENTAL = "мясом голиафа",
		PREPOSITIONAL = "мясе голиафа",
	)

/obj/item/reagent_containers/food/snacks/monstermeat/goliath/burn()
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] приготовилось!"))
	new /obj/item/reagent_containers/food/snacks/goliath_steak(loc)
	qdel(src)

/obj/item/reagent_containers/food/snacks/monstermeat/goldgrub
	name = "goldgrub meat"
	desc = "Плотные слизистые, покрытые золотистой шкурой зелёные внутренности. Были извлечены из Златожора. Легенды гласят, что мясо ценится в традиционной медицине, однако сейчас оно крайне ядовито."
	icon_state = "Goldgrubmeat"
	list_reagents = list(/datum/reagent/medicine/grubjuice = 5, /datum/reagent/toxin = 10)
	tastes = list("слизистого мяса" = 1)

/obj/item/reagent_containers/food/snacks/monstermeat/goldgrub/get_ru_names()
	return alist(
		NOMINATIVE = "мясо златожора",
		GENITIVE = "мяса златожора",
		DATIVE = "мясу златожору",
		ACCUSATIVE = "мясо златожора",
		INSTRUMENTAL = "мясом златожором",
		PREPOSITIONAL = "мясе златожора",
	)

/obj/item/reagent_containers/food/snacks/monstermeat/goldgrub/burn()
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] приготовилось!"))
	new /obj/item/reagent_containers/food/snacks/goldgrubmeat(loc)
	qdel(src)

/obj/item/reagent_containers/food/snacks/monstermeat/rotten
	name = "rotten meat"
	w_class = WEIGHT_CLASS_SMALL
	desc = "Кусок протухшего мяса. На нём уже сидит парочка мух."
	icon_state = "rottenmeatslab"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 1, /datum/reagent/toxin = 10, /datum/reagent/questionmark = 20)
	tastes = list("склизкого мяса" = 3, "тухлого мяса" = 3, "гнили" = 3)
	foodtype = MEAT | GROSS | RAW | TOXIC

/obj/item/reagent_containers/food/snacks/monstermeat/rotten/get_ru_names()
	return alist(
		NOMINATIVE = "тухлое мясо",
		GENITIVE = "тухлого мяса",
		DATIVE = "тухлому мясу",
		ACCUSATIVE = "тухлое мясо",
		INSTRUMENTAL = "тухлым мясом",
		PREPOSITIONAL = "тухлом мясе",
	)

//////////////////////
//	Cooked Meat		//
//////////////////////

/obj/item/reagent_containers/food/snacks/meatsteak
	name = "meat steak"
	gender = MALE
	desc = "Горячий кусок мяса с пряностями."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "meatstake"
	trash = /obj/item/trash/plate
	filling_color = "#7A3D11"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("мяса" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/meatsteak/get_ru_names()
	return alist(
		NOMINATIVE = "мясной стейк",
		GENITIVE = "мясного стейка",
		DATIVE = "мясному стейку",
		ACCUSATIVE = "мясной стейк",
		INSTRUMENTAL = "мясным стейком",
		PREPOSITIONAL = "мясном стейке",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/human
	name = "human meat steak"
	icon_state = "meatstake_human"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха человечины" = 1, "баклажана" = 1)

/obj/item/reagent_containers/food/snacks/meatsteak/human/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса человека",
		GENITIVE = "стейка из мяса человека",
		DATIVE = "стейку из мяса человека",
		ACCUSATIVE = "стейк из мяса человека",
		INSTRUMENTAL = "стейком из мяса человека",
		PREPOSITIONAL = "стейке из мяса человека",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/vulpkanin
	name = "vulpkanin meat steak"
	icon_state = "meatstake_vulp"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса вульпканина" = 1, "лисичек" = 1, "лимона" = 1)

/obj/item/reagent_containers/food/snacks/meatsteak/vulpkanin/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса вульпканина",
		GENITIVE = "стейка из мяса вульпканина",
		DATIVE = "стейку из мяса вульпканина",
		ACCUSATIVE = "стейк из мяса вульпканина",
		INSTRUMENTAL = "стейком из мяса вульпканина",
		PREPOSITIONAL = "стейке из мяса вульпканина",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/tajaran
	name = "tajaran meat steak"
	icon_state = "meatstake_tajara"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса таярана" = 1, "крапивы" = 1, "газированной воды" = 1)

/obj/item/reagent_containers/food/snacks/meatsteak/tajaran/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса таярана",
		GENITIVE = "стейка из мяса таярана",
		DATIVE = "стейку из мяса таярана",
		ACCUSATIVE = "стейк из мяса таярана",
		INSTRUMENTAL = "стейком из мяса таярана",
		PREPOSITIONAL = "стейке из мяса таярана",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/unathi
	name = "unathi meat steak"
	icon_state = "meatstake_unathi"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса унатха" = 1, "помидора" = 2, "колокольчика" = 1, "чёрного перца" = 2, "соли" = 2, "курицы" = 1)

/obj/item/reagent_containers/food/snacks/meatsteak/unathi/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса унатха",
		GENITIVE = "стейка из мяса унатха",
		DATIVE = "стейку из мяса унатха",
		ACCUSATIVE = "стейк из мяса унатха",
		INSTRUMENTAL = "стейком из мяса унатха",
		PREPOSITIONAL = "стейке из мяса унатха",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/drask
	name = "drask meat steak"
	desc = "Холодный кусок мяса с пряностями."
	icon_state = "meatstake_drask"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса драска" = 1, "чеснока" = 1, "перца чили" = 2, "ягод" = 2, "чёрного перца" = 2)

/obj/item/reagent_containers/food/snacks/meatsteak/drask/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса драска",
		GENITIVE = "стейка из мяса драска",
		DATIVE = "стейку из мяса драска",
		ACCUSATIVE = "стейк из мяса драска",
		INSTRUMENTAL = "стейком из мяса драска",
		PREPOSITIONAL = "стейке из мяса драска",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/grey
	name = "grey meat steak"
	icon_state = "meatstake_grey"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса серого" = 1, "чеснока" = 1, "капусты" = 1, "помидора" = 2, "соли" = 2)

/obj/item/reagent_containers/food/snacks/meatsteak/grey/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса серого",
		GENITIVE = "стейка из мяса серого",
		DATIVE = "стейку из мяса серого",
		ACCUSATIVE = "стейк из мяса серого",
		INSTRUMENTAL = "стейком из мяса серого",
		PREPOSITIONAL = "стейке из мяса серого",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/skrell
	name = "skrell meat steak"
	icon_state = "meatstake_skrell"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса скрелла" = 1, "банана" = 1, "помидора" = 1, "чёрного перца" = 2)

/obj/item/reagent_containers/food/snacks/meatsteak/skrell/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса скрелла",
		GENITIVE = "стейка из мяса скрелла",
		DATIVE = "стейку из мяса скрелла",
		ACCUSATIVE = "стейк из мяса скрелла",
		INSTRUMENTAL = "стейком из мяса скрелла",
		PREPOSITIONAL = "стейке из мяса скрелла",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/vox
	name = "vox meat steak"
	icon_state = "meatstake_vox"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса вокса" = 1, "чеснока" = 1, "пряных трав" = 1, "курицы" = 1, "батата" = 2)

/obj/item/reagent_containers/food/snacks/meatsteak/vox/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса вокса",
		GENITIVE = "стейка из мяса вокса",
		DATIVE = "стейку из мяса вокса",
		ACCUSATIVE = "стейк из мяса вокса",
		INSTRUMENTAL = "стейком из мяса вокса",
		PREPOSITIONAL = "стейке из мяса вокса",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/slime
	name = "grilled jelly"
	gender = NEUTER
	desc = "Горячее пряное желе."
	icon_state = "meatstake_slime"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха слизневого желе" = 1, "чеснока" = 1, "сахара" = 1, "пряных трав" = 1, "лимона" = 1, "амброзии" = 1, "соли" = 2)

/obj/item/reagent_containers/food/snacks/meatsteak/slime/get_ru_names()
	return alist(
		NOMINATIVE = "жареное желе",
		GENITIVE = "жареного желе",
		DATIVE = "жареному желе",
		ACCUSATIVE = "жареное желе",
		INSTRUMENTAL = "жареным желе",
		PREPOSITIONAL = "жареном желе",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/wryn
	name = "wryn meat steak"
	icon_state = "meatstake_wryn"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса врина" = 1, "сладости" = 1, "картофеля" = 2, "апельсина" = 1)

/obj/item/reagent_containers/food/snacks/meatsteak/wryn/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса врина",
		GENITIVE = "стейка из мяса врина",
		DATIVE = "стейку из мяса врина",
		ACCUSATIVE = "стейк из мяса врина",
		INSTRUMENTAL = "стейком из мяса врина",
		PREPOSITIONAL = "стейке из мяса врина",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/kidan
	name = "kidan meat steak"
	icon_state = "meatstake_kidan"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса кидана" = 1, "запаха насекомого" = 1, "пряных трав" = 2, "оливок" = 2, "соли" = 2)

/obj/item/reagent_containers/food/snacks/meatsteak/kidan/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса кидана",
		GENITIVE = "стейка из мяса кидана",
		DATIVE = "стейку из мяса кидана",
		ACCUSATIVE = "стейк из мяса кидана",
		INSTRUMENTAL = "стейком из мяса кидана",
		PREPOSITIONAL = "стейке из мяса кидана",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/nian
	name = "nian meat steak"
	icon_state = "meatstake_nian"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса луам" = 1, "запаха насекомого" = 1, "сладости" = 1, "апельсина" = 1, "лимона" = 1, "пряных трав" = 1)

/obj/item/reagent_containers/food/snacks/meatsteak/nian/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса луам",
		GENITIVE = "стейка из мяса луам",
		DATIVE = "стейку из мяса луам",
		ACCUSATIVE = "стейк из мяса луам",
		INSTRUMENTAL = "стейком из мяса луам",
		PREPOSITIONAL = "стейке из мяса луам",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/diona
	name = "grilled vagetables"
	desc = "Горячая спаржа со специями."
	filling_color = "#548100"
	icon_state = "meatstake_diona"
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 4, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("запаха дионы" = 1, "соли" = 2, "пряных трав" = 1, "чеснока" = 1, "лимона" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/meatsteak/diona/get_ru_names()
	return alist(
		NOMINATIVE = "гарнир из жареной спаржи",
		GENITIVE = "гарнира из жареной спаржи",
		DATIVE = "гарниру из жареной спаржи",
		ACCUSATIVE = "гарнир из жареной спаржи",
		INSTRUMENTAL = "гарниром из жареной спаржи",
		PREPOSITIONAL = "гарнире из жареной спаржи",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/monkey
	name = "monkey meat steak"
	icon_state = "meatstake_monkey"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха обезьянятины" = 1, "соли" = 2, "пряных трав" = 1, "лимона" = 1, "перца чили" = 2)

/obj/item/reagent_containers/food/snacks/meatsteak/monkey/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса обезьяны",
		GENITIVE = "стейка из мяса обезьяны",
		DATIVE = "стейку из мяса обезьяны",
		ACCUSATIVE = "стейк из мяса обезьяны",
		INSTRUMENTAL = "стейком из мяса обезьяны",
		PREPOSITIONAL = "стейке из мяса обезьяны",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/farwa
	name = "farwa meat steak"
	icon_state = "meatstake_farwa"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса фарвы" = 1, "мака" = 2, "винограда" = 1)

/obj/item/reagent_containers/food/snacks/meatsteak/farwa/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса фарвы",
		GENITIVE = "стейка из мяса фарвы",
		DATIVE = "стейку из мяса фарвы",
		ACCUSATIVE = "стейк из мяса фарвы",
		INSTRUMENTAL = "стейком из мяса фарвы",
		PREPOSITIONAL = "стейке из мяса фарвы",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/wolpin
	name = "wolpin meat steak"
	icon_state = "meatstake_wolpin"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса вульпина" = 1, "картофеля" = 1, "лука" = 2)

/obj/item/reagent_containers/food/snacks/meatsteak/wolpin/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса вульпина",
		GENITIVE = "стейка из мяса вульпина",
		DATIVE = "стейку из мяса вульпина",
		ACCUSATIVE = "стейк из мяса вульпина",
		INSTRUMENTAL = "стейком из мяса вульпина",
		PREPOSITIONAL = "стейке из мяса вульпина",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/neara
	name = "neara meat steak"
	icon_state = "meatstake_neara"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса неары" = 1, "лимона" = 1, "сои" = 2, "пряных трав" = 1)

/obj/item/reagent_containers/food/snacks/meatsteak/neara/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса неары",
		GENITIVE = "стейка из мяса неары",
		DATIVE = "стейку из мяса неары",
		ACCUSATIVE = "стейк из мяса неары",
		INSTRUMENTAL = "стейком из мяса неары",
		PREPOSITIONAL = "стейке из мяса неары",
	)

/obj/item/reagent_containers/food/snacks/meatsteak/stok
	name = "stok meat steak"
	icon_state = "meatstake_stok"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("запаха мяса стока" = 1, "курицы" = 1, "огурца" = 2, "пряных трав" = 1, "апельсина" = 1)

/obj/item/reagent_containers/food/snacks/meatsteak/stok/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса стока",
		GENITIVE = "стейка из мяса стока",
		DATIVE = "стейку из мяса стока",
		ACCUSATIVE = "стейк из мяса стока",
		INSTRUMENTAL = "стейком из мяса стока",
		PREPOSITIONAL = "стейке из мяса стока",
	)

/obj/item/reagent_containers/food/snacks/birdsteak
	name = "Chicken steak"
	gender = MALE
	w_class = WEIGHT_CLASS_SMALL
	desc = "Горячий стейк из нежного птичьего мяса."
	icon_state = "birdsteak"
	filling_color = "#7A3D11"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("мяса" = 1, "курицы" = 2)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/birdsteak/get_ru_names()
	return alist(
		NOMINATIVE = "куриный стейк",
		GENITIVE = "куриного стейка",
		DATIVE = "куриному стейку",
		ACCUSATIVE = "куриный стейк",
		INSTRUMENTAL = "куриным стейком",
		PREPOSITIONAL = "курином стейке",
	)

/obj/item/reagent_containers/food/snacks/bacon
	name = "bacon"
	gender = MALE
	desc = "Хрустящая полоска ароматного бекона."
	icon_state = "bacon"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/porktonium = 10, /datum/reagent/msg = 4)
	tastes = list("бекона" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/bacon/get_ru_names()
	return alist(
		NOMINATIVE = "бекон",
		GENITIVE = "бекона",
		DATIVE = "бекону",
		ACCUSATIVE = "бекон",
		INSTRUMENTAL = "беконом",
		PREPOSITIONAL = "беконе",
	)

/obj/item/reagent_containers/food/snacks/telebacon
	name = "tele bacon"
	gender = MALE
	desc = "У бекона необычный привкус, но он всё равно хорош."
	icon_state = "bacon"
	var/obj/item/beacon/bacon/baconbeacon
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/porktonium = 10)
	tastes = list("бекона" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/telebacon/get_ru_names()
	return alist(
		NOMINATIVE = "телебекон",
		GENITIVE = "телебекона",
		DATIVE = "телебекону",
		ACCUSATIVE = "телебекон",
		INSTRUMENTAL = "телебеконом",
		PREPOSITIONAL = "телебеконе",
	)

/obj/item/reagent_containers/food/snacks/telebacon/Initialize(mapload)
	. = ..()
	baconbeacon = new /obj/item/beacon/bacon(src)

/obj/item/reagent_containers/food/snacks/telebacon/Destroy()
	QDEL_NULL(baconbeacon)
	return ..()

/obj/item/reagent_containers/food/snacks/telebacon/On_Consume(mob/M, mob/user)
	if(!reagents.total_volume)
		baconbeacon.forceMove(user)
		baconbeacon.digest_delay()
		baconbeacon = null

/obj/item/reagent_containers/food/snacks/meatball
	name = "meatball"
	gender = FEMALE
	desc = "Хороша, с какой стороны ни посмотри."
	icon_state = "meatball"
	filling_color = "#DB0000"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("мяса" = 1)
	foodtype = MEAT

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/item/reagent_containers/food/snacks/meatball/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/reagent_containers/food/snacks/meatball/get_ru_names()
	return alist(
		NOMINATIVE = "фрикаделька",
		GENITIVE = "фрикадельки",
		DATIVE = "фрикадельке",
		ACCUSATIVE = "фрикадельку",
		INSTRUMENTAL = "фрикаделькой",
		PREPOSITIONAL = "фрикадельке",
	)

/obj/item/reagent_containers/food/snacks/sausage
	name = "sausage"
	gender = FEMALE
	desc = "Мясной фарш в оболочке."
	icon_state = "sausage"
	filling_color = "#DB0000"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/nutriment/vitamin = 1, /datum/reagent/consumable/porktonium = 10)
	tastes = list("мяса" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sausage/get_ru_names()
	return alist(
		NOMINATIVE = "сосиска",
		GENITIVE = "сосиски",
		DATIVE = "сосиске",
		ACCUSATIVE = "сосиску",
		INSTRUMENTAL = "сосиской",
		PREPOSITIONAL = "сосиске",
	)

/obj/item/reagent_containers/food/snacks/cutlet
	name = "cutlet"
	gender = FEMALE
	desc = "Аппетитный тонкий ломтик мяса."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "cutlet"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2)
	tastes = list("мяса" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/cutlet/get_ru_names()
	return alist(
		NOMINATIVE = "отбивная",
		GENITIVE = "отбивной",
		DATIVE = "отбивной",
		ACCUSATIVE = "отбивную",
		INSTRUMENTAL = "отбивной",
		PREPOSITIONAL = "отбивной",
	)

/obj/item/reagent_containers/food/snacks/spidereggsham
	name = "green eggs and ham"
	gender = PLURAL
	desc = "Съели бы такое в поезде? А в самолёте? А на корпоративной смертельной ловушке посреди космоса?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "spidereggsham"
	trash = /obj/item/trash/plate
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("паутины" = 1, "зелёного цвета" = 1)
	foodtype = EGG | GROSS

/obj/item/reagent_containers/food/snacks/spidereggsham/get_ru_names()
	return alist(
		NOMINATIVE = "зелёные яйца с ветчиной",
		GENITIVE = "зелёных яиц с ветчиной",
		DATIVE = "зелёным яйцам с ветчиной",
		ACCUSATIVE = "зелёные яйца с ветчиной",
		INSTRUMENTAL = "зелёными яйцами с ветчиной",
		PREPOSITIONAL = "зелёных яйцах с ветчиной",
	)

/obj/item/reagent_containers/food/snacks/boiledspiderleg
	name = "boiled spider leg"
	gender = FEMALE
	desc = "Лапа гигантского паука всё ещё подёргивается, хотя её уже сварили. Мерзость!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "spiderlegcooked"
	trash = /obj/item/trash/plate
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/capsaicin = 2)
	tastes = list("паутины" = 1, "жгучего перца" = 1)
	foodtype = MEAT | GROSS

/obj/item/reagent_containers/food/snacks/boiledspiderleg/get_ru_names()
	return alist(
		NOMINATIVE = "варёная лапка паука",
		GENITIVE = "варёной лапки паука",
		DATIVE = "варёной лапке паука",
		ACCUSATIVE = "варёную лапку паука",
		INSTRUMENTAL = "варёной лапкой паука",
		PREPOSITIONAL = "варёной лапке паука",
	)

/obj/item/reagent_containers/food/snacks/wingfangchu
	name = "wing fang chu"
	desc = "Пикантное инопланетное блюдо в соевом соусе. Что там было в составе?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "wingfangchu"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#43DE18"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/soysauce = 5, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("сои" = 1)
	foodtype = MEAT | GROSS

/obj/item/reagent_containers/food/snacks/wingfangchu/get_ru_names()
	return alist(
		NOMINATIVE = "вин-фан-чу",
		GENITIVE = "вин-фан-чу",
		DATIVE = "вин-фан-чу",
		ACCUSATIVE = "вин-фан-чу",
		INSTRUMENTAL = "вин-фан-чу",
		PREPOSITIONAL = "вин-фан-чу",
	)

/obj/item/reagent_containers/food/snacks/goliath_steak
	name = "goliath steak"
	desc = "Восхитительный стейк из мяса голиафа, прожаренный прямо в лаве. Так первобытно."
	w_class = WEIGHT_CLASS_SMALL
	gender = MALE
	resistance_flags = LAVA_PROOF | FIRE_PROOF
	icon_state = "goliathsteak"
	trash = null
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("нежного мяса" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/goliath_steak/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из мяса голиафа",
		GENITIVE = "стейка из мяса голиафа",
		DATIVE = "стейку из мяса голиафа",
		ACCUSATIVE = "стейк из мяса голиафа",
		INSTRUMENTAL = "стейком из мяса голиафа",
		PREPOSITIONAL = "стейке из мяса голиафа",
	)

/obj/item/reagent_containers/food/snacks/roasted_spiderleg
	name = "roasted spider leg"
	desc = "Жаренная паучья лапка, теперь оно точно мертво."
	gender = FEMALE
	resistance_flags = LAVA_PROOF | FIRE_PROOF
	icon_state = "roasted_spiderleg"
	lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("паутины" = 1, "мяса" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/roasted_spiderleg/get_ru_names()
	return alist(
		NOMINATIVE = "жаренная паучья лапка",
		GENITIVE = "жаренной паучьей лапки",
		DATIVE = "жаренной паучьей лапке",
		ACCUSATIVE = "жаренную паучью лапку",
		INSTRUMENTAL = "жаренной паучьей лапкой",
		PREPOSITIONAL = "жаренной паучьей лапке",
	)

/obj/item/reagent_containers/food/snacks/goldgrubmeat
	name= "goldgrub steak"
	desc = "Приготовленные внутренности златожора с золотистой кожицей. Говорят, это мясо ценят в народной медицине."
	gender = MALE
	icon_state = "Goldgrubsteak"
	resistance_flags = LAVA_PROOF | FIRE_PROOF
	list_reagents = list(/datum/reagent/medicine/grubjuice = 5)
	tastes = list("мяса" = 1)

/obj/item/reagent_containers/food/snacks/goldgrubmeat/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из златожора",
		GENITIVE = "стейка из златожора",
		DATIVE = "стейку из златожора",
		ACCUSATIVE = "стейк из златожора",
		INSTRUMENTAL = "стейком из златожора",
		PREPOSITIONAL = "стейке из златожора",
	)

/obj/item/reagent_containers/food/snacks/smokedsausage
	name = "Smoked sausage"
	gender = FEMALE
	desc = "Кусок колбасы с дымком."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "smokedsausage"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 12)
	tastes = list("мяса" = 3)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/smokedsausage/get_ru_names()
	return alist(
		NOMINATIVE = "копчёная колбаса",
		GENITIVE = "копчёной колбасы",
		DATIVE = "копчёной колбасе",
		ACCUSATIVE = "копчёную колбасу",
		INSTRUMENTAL = "копчёной колбасой",
		PREPOSITIONAL = "копчёной колбасе",
	)

/obj/item/reagent_containers/food/snacks/sliceable/salami
	name = "Salami"
	gender = FEMALE
	desc = "Целую колбасу не слишком удобно класть на бутерброд."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "salami"
	slice_path = /obj/item/reagent_containers/food/snacks/slice/salami
	slices_num = 6
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 12)
	tastes = list("мяса" = 3, "чеснока" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sliceable/salami/get_ru_names()
	return alist(
		NOMINATIVE = "салями",
		GENITIVE = "салями",
		DATIVE = "салями",
		ACCUSATIVE = "салями",
		INSTRUMENTAL = "салями",
		PREPOSITIONAL = "салями",
	)

/obj/item/reagent_containers/food/snacks/slice/salami
	name = "Salami's slice"
	gender = MALE
	desc = "А вот этот ломтик как раз для бутерброда."
	icon_state = "salami_s"
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/slice/salami/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик салями",
		GENITIVE = "ломтика салями",
		DATIVE = "ломтику салями",
		ACCUSATIVE = "ломтик салями",
		INSTRUMENTAL = "ломтиком салями",
		PREPOSITIONAL = "ломтике салями",
	)

//////////////////////
//		Cubes		//
//////////////////////

/obj/item/reagent_containers/food/snacks/monkeycube
	name = "monkey cube"
	gender = MALE
	desc = "Просто добавь воды!"
	icon_state = "monkeycube"
	bitesize = 12
	filling_color = "#ADAC7F"
	var/faction
	var/datum/species/monkey_type = /datum/species/monkey
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("джунглей" = 1, "бананов" = 1)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/monkeycube/get_ru_names()
	return alist(
		NOMINATIVE = "кубик обезьяны",
		GENITIVE = "кубика обезьяны",
		DATIVE = "кубику обезьяны",
		ACCUSATIVE = "кубик обезьяны",
		INSTRUMENTAL = "кубиком обезьяны",
		PREPOSITIONAL = "кубике обезьяны",
	)

/obj/item/reagent_containers/food/snacks/monkeycube/water_act(volume, temperature, source, method = REAGENT_TOUCH)
	. = ..()
	if(volume >= 1)
		return Expand()

/obj/item/reagent_containers/food/snacks/monkeycube/proc/Expand()
	if(LAZYLEN(SSmobs.cubemonkeys) >= CONFIG_GET(number/cubemonkey_cap))
		return
		//Due to server crashing capabilities, chat feature is disabled.

		//if(fingerprintslast)
		//	to_chat(get_mob_by_ckey(fingerprintslast), span_warning("Bluespace harmonics prevent the spawning of more than [CONFIG_GET(number/cubemonkey_cap)] monkeys on the station at one time!"))
		//else
		//	visible_message(span_notice("[src] fails to expand!"))

	if(!QDELETED(src))
		visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] разбухает!"))
		if(fingerprintslast)
			add_misc_logs(what = "Cube ([monkey_type]) inflated, last touched by: " + fingerprintslast)
		else
			add_misc_logs(what = "Cube ([monkey_type]) inflated, last touched by: NO_DATA")
		var/mob/living/carbon/human/lesser/creature = new(get_turf(src), monkey_type)
		if(faction)
			creature.faction = faction
		if(LAZYLEN(fingerprintshidden))
			creature.fingerprintshidden = fingerprintshidden
		SSmobs.cubemonkeys += creature
		qdel(src)

/obj/item/reagent_containers/food/snacks/monkeycube/wash_tg(clean_types)
	. = ..()
	return COMPONENT_CLEANED

/obj/item/reagent_containers/food/snacks/monkeycube/syndicate
	faction = list("neutral", "syndicate")

/obj/item/reagent_containers/food/snacks/monkeycube/farwacube
	name = "farwa cube"
	monkey_type = /datum/species/monkey/tajaran

/obj/item/reagent_containers/food/snacks/monkeycube/farwacube/get_ru_names()
	return alist(
		NOMINATIVE = "кубик фарвы",
		GENITIVE = "кубика фарвы",
		DATIVE = "кубику фарвы",
		ACCUSATIVE = "кубик фарвы",
		INSTRUMENTAL = "кубиком фарвы",
		PREPOSITIONAL = "кубике фарвы",
	)

/obj/item/reagent_containers/food/snacks/monkeycube/wolpincube
	name = "wolpin cube"
	monkey_type = /datum/species/monkey/vulpkanin

/obj/item/reagent_containers/food/snacks/monkeycube/wolpincube/get_ru_names()
	return alist(
		NOMINATIVE = "кубик вульпина",
		GENITIVE = "кубика вульпина",
		DATIVE = "кубику вульпина",
		ACCUSATIVE = "кубик вульпина",
		INSTRUMENTAL = "кубиком вульпина",
		PREPOSITIONAL = "кубике вульпина",
	)

/obj/item/reagent_containers/food/snacks/monkeycube/stokcube
	name = "stok cube"
	monkey_type = /datum/species/monkey/unathi

/obj/item/reagent_containers/food/snacks/monkeycube/stokcube/get_ru_names()
	return alist(
		NOMINATIVE = "кубик стока",
		GENITIVE = "кубика стока",
		DATIVE = "кубику стока",
		ACCUSATIVE = "кубик стока",
		INSTRUMENTAL = "кубиком стока",
		PREPOSITIONAL = "кубике стока",
	)

/obj/item/reagent_containers/food/snacks/monkeycube/neaeracube
	name = "neaera cube"
	monkey_type = /datum/species/monkey/skrell

/obj/item/reagent_containers/food/snacks/monkeycube/neaeracube/get_ru_names()
	return alist(
		NOMINATIVE = "кубик неары",
		GENITIVE = "кубика неары",
		DATIVE = "кубику неары",
		ACCUSATIVE = "кубик неары",
		INSTRUMENTAL = "кубиком неары",
		PREPOSITIONAL = "кубике неары",
	)

//////////////////////
//		Eggs		//
//////////////////////

/obj/item/reagent_containers/food/snacks/egg
	name = "egg"
	desc = "Самое обыкновенное яйцо."
	icon_state = "egg"
	filling_color = "#FDFFD1"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 1, /datum/reagent/consumable/egg = 5)
	tastes = list("яйца" = 1)
	foodtype = EGG

	var/amount_grown = 0

/obj/item/reagent_containers/food/snacks/egg/get_ru_names()
	return alist(
		NOMINATIVE = "яйцо",
		GENITIVE = "яйца",
		DATIVE = "яйцу",
		ACCUSATIVE = "яйцо",
		INSTRUMENTAL = "яйцом",
		PREPOSITIONAL = "яйце",
	)

/obj/item/reagent_containers/food/snacks/egg/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	..()
	var/turf/T = get_turf(hit_atom)
	new/obj/effect/decal/cleanable/egg_smudge(T)
	if(reagents)
		reagents.reaction(hit_atom, REAGENT_TOUCH)
	qdel(src)

/obj/item/reagent_containers/food/snacks/egg/update_icon_state()
	icon_state = "egg[item_color ? "-[item_color]" : ""]"

/obj/item/reagent_containers/food/snacks/egg/attackby(obj/item/I, mob/user, params)
	if(iscrayon(I))
		var/obj/item/toy/crayon/crayon = I
		var/crayon_color = crayon.colourName
		var/static/list/acceptable_colors = list("blue","green","mime","orange","purple","rainbow","red","yellow")
		if(!(crayon_color in acceptable_colors))
			to_chat(user, span_warning("Этот цвет не ложится на скорлупу!"))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы раскрашиваете [declent_ru(ACCUSATIVE)] мелком."))
		item_color = crayon_color
		update_icon(UPDATE_ICON_STATE)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/reagent_containers/food/snacks/egg/blue
	icon_state = "egg-blue"
	item_color = "blue"

/obj/item/reagent_containers/food/snacks/egg/green
	icon_state = "egg-green"
	item_color = "green"

/obj/item/reagent_containers/food/snacks/egg/mime
	icon_state = "egg-mime"
	item_color = "mime"

/obj/item/reagent_containers/food/snacks/egg/orange
	icon_state = "egg-orange"
	item_color = "orange"

/obj/item/reagent_containers/food/snacks/egg/purple
	icon_state = "egg-purple"
	item_color = "purple"

/obj/item/reagent_containers/food/snacks/egg/rainbow
	icon_state = "egg-rainbow"
	item_color = "rainbow"

/obj/item/reagent_containers/food/snacks/egg/red
	icon_state = "egg-red"
	item_color = "red"

/obj/item/reagent_containers/food/snacks/egg/yellow
	icon_state = "egg-yellow"
	item_color = "yellow"

/obj/item/reagent_containers/food/snacks/egg/gland
	desc = "Яйцо. Выглядит как-то странно..."

/obj/item/reagent_containers/food/snacks/egg/gland/Initialize(mapload)
	. = ..()
	reagents.add_reagent(get_random_reagent_type(), 15)

	color = mix_color_from_reagents(reagents.reagent_list)

/obj/item/reagent_containers/food/snacks/friedegg
	name = "fried egg"
	gender = FEMALE
	desc = "Яичница с солью и перцем."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "friedegg"
	filling_color = "#FFDF78"
	bitesize = 1
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/egg = 5)
	tastes = list("яйца" = 1, "соли" = 1, "перца" = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/friedegg/get_ru_names()
	return alist(
		NOMINATIVE = "яичница",
		GENITIVE = "яичницы",
		DATIVE = "яичнице",
		ACCUSATIVE = "яичницу",
		INSTRUMENTAL = "яичницей",
		PREPOSITIONAL = "яичнице",
	)

/obj/item/reagent_containers/food/snacks/boiledegg
	name = "boiled egg"
	desc = "Яйцо, сваренное вкрутую."
	icon_state = "egg"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/egg = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/boiledegg/get_ru_names()
	return alist(
		NOMINATIVE = "варёное яйцо",
		GENITIVE = "варёного яйца",
		DATIVE = "варёному яйцу",
		ACCUSATIVE = "варёное яйцо",
		INSTRUMENTAL = "варёным яйцом",
		PREPOSITIONAL = "варёном яйце",
	)

/obj/item/reagent_containers/food/snacks/chocolateegg
	name = "chocolate egg"
	desc = "Сладкое и очень калорийное."
	icon_state = "chocolateegg"
	filling_color = "#7D5F46"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 2, /datum/reagent/consumable/cocoa = 2)
	foodtype = SUGAR

/obj/item/reagent_containers/food/snacks/chocolateegg/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадное яйцо",
		GENITIVE = "шоколадного яйца",
		DATIVE = "шоколадному яйцу",
		ACCUSATIVE = "шоколадное яйцо",
		INSTRUMENTAL = "шоколадным яйцом",
		PREPOSITIONAL = "шоколадном яйце",
	)

/obj/item/reagent_containers/food/snacks/omelette
	name = "omelette du fromage"
	gender = MALE
	desc = "Кажется, весь ваш французский этим и ограничивается."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "omelette"
	trash = /obj/item/trash/plate
	filling_color = "#FFF9A8"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 1)
	bitesize = 1
	tastes = list("яйца" = 1, "сыра" = 1)
	foodtype = EGG

/obj/item/reagent_containers/food/snacks/omelette/get_ru_names()
	return alist(
		NOMINATIVE = "омлет с сыром",
		GENITIVE = "омлета с сыром",
		DATIVE = "омлету с сыром",
		ACCUSATIVE = "омлет с сыром",
		INSTRUMENTAL = "омлетом с сыром",
		PREPOSITIONAL = "омлете с сыром",
	)

/obj/item/reagent_containers/food/snacks/benedict
	name = "eggs benedict"
	gender = PLURAL
	desc = "В названии обещали яйца, а подали только одно. Как невежливо!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "benedict"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/egg = 3, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("яйца" = 1, "бекона" = 1, "булочки" = 1)
	foodtype = EGG | GRAIN

/obj/item/reagent_containers/food/snacks/benedict/get_ru_names()
	return alist(
		NOMINATIVE = "яйца Бенедикт",
		GENITIVE = "яиц Бенедикт",
		DATIVE = "яйцам Бенедикт",
		ACCUSATIVE = "яйца Бенедикт",
		INSTRUMENTAL = "яйцами Бенедикт",
		PREPOSITIONAL = "яйцах Бенедикт",
	)

//////////////////////
//		Misc		//
//////////////////////

/obj/item/reagent_containers/food/snacks/hotdog
	name = "hotdog"
	gender = MALE
	desc = "Настоящих собак при приготовлении не использовали. Надеемся."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "hotdog"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/ketchup = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("булочки" = 3, "мяса" = 2)
	foodtype = MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/hotdog/get_ru_names()
	return alist(
		NOMINATIVE = "хот-дог",
		GENITIVE = "хот-дога",
		DATIVE = "хот-догу",
		ACCUSATIVE = "хот-дог",
		INSTRUMENTAL = "хот-догом",
		PREPOSITIONAL = "хот-доге",
	)

/obj/item/reagent_containers/food/snacks/meatbun
	name = "meat bun"
	gender = FEMALE
	desc = "Есть шанс, что начинка вовсе не из собаки."
	icon_state = "meatbun"
	bitesize = 6
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("булочки" = 3, "мяса" = 2)
	foodtype = MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/meatbun/get_ru_names()
	return alist(
		NOMINATIVE = "булочка с мясом",
		GENITIVE = "булочки с мясом",
		DATIVE = "булочке с мясом",
		ACCUSATIVE = "булочку с мясом",
		INSTRUMENTAL = "булочкой с мясом",
		PREPOSITIONAL = "булочке с мясом",
	)

/obj/item/reagent_containers/food/snacks/sliceable/turkey
	name = "turkey"
	gender = FEMALE
	desc = "Традиционная запечённая индейка с начинкой."
	w_class = WEIGHT_CLASS_HUGE
	icon_state = "turkey"
	slice_path = /obj/item/reagent_containers/food/snacks/turkeyslice
	slices_num = 6
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 24, /datum/reagent/consumable/nutriment = 18, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("индейки" = 2, "начинки" = 2)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sliceable/turkey/get_ru_names()
	return alist(
		NOMINATIVE = "фаршированная индейка",
		GENITIVE = "фаршированной индейки",
		DATIVE = "фаршированной индейке",
		ACCUSATIVE = "фаршированную индейку",
		INSTRUMENTAL = "фаршированной индейкой",
		PREPOSITIONAL = "фаршированной индейке",
	)

/obj/item/reagent_containers/food/snacks/turkeyslice
	name = "turkey serving"
	gender = MALE
	desc = "Порция нежного мяса индейки."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "turkeyslice"
	trash = /obj/item/trash/plate
	filling_color = "#B97A57"
	tastes = list("индейки" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/turkeyslice/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик индейки",
		GENITIVE = "ломтика индейки",
		DATIVE = "ломтику индейки",
		ACCUSATIVE = "ломтик индейки",
		INSTRUMENTAL = "ломтиком индейки",
		PREPOSITIONAL = "ломтике индейки",
	)

/obj/item/reagent_containers/food/snacks/pelmeni
	name = "pelmeni"
	gender = PLURAL
	desc = "Мясо в тонком, слегка неровно раскатанном тесте."
	icon_state = "pelmeni"
	filling_color = "#d9be29"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2)
	tastes = list("сырого мяса" = 1, "сырого теста" = 1)
	foodtype = MEAT | RAW | GRAIN

/obj/item/reagent_containers/food/snacks/pelmeni/get_ru_names()
	return alist(
		NOMINATIVE = "сырые пельмени",
		GENITIVE = "сырых пельменей",
		DATIVE = "сырым пельменям",
		ACCUSATIVE = "сырые пельмени",
		INSTRUMENTAL = "сырыми пельменями",
		PREPOSITIONAL = "сырых пельменях",
	)

/obj/item/reagent_containers/food/snacks/boiledpelmeni
	name = "boiled pelmeni"
	gender = PLURAL
	desc = "Никто толком не помнит, где была Сибирь, но этот рецепт явно оттуда."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "boiledpelmeni"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#d9be29"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 5)
	bitesize = 3
	tastes = list("мяса" = 2, "теста" = 2)
	foodtype = MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/boiledpelmeni/get_ru_names()
	return alist(
		NOMINATIVE = "варёные пельмени",
		GENITIVE = "варёных пельменей",
		DATIVE = "варёным пельменям",
		ACCUSATIVE = "варёные пельмени",
		INSTRUMENTAL = "варёными пельменями",
		PREPOSITIONAL = "варёных пельменях",
	)

/obj/item/reagent_containers/food/snacks/organ
	name = "organ"
	gender = MALE
	desc = "Технически подходит под определение органической пищи."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "appendix"
	filling_color = "#E00D34"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment/vitamin = 4, /datum/reagent/consumable/nutriment = 5)
	foodtype = MEAT | GROSS

/// Keep the specific organ name when prepare_eat() creates a snack from it.
/obj/item/reagent_containers/food/snacks/organ/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/reagent_containers/food/snacks/organ/get_ru_names()
	return alist(
		NOMINATIVE = "орган",
		GENITIVE = "органа",
		DATIVE = "органу",
		ACCUSATIVE = "орган",
		INSTRUMENTAL = "органом",
		PREPOSITIONAL = "органе",
	)

/obj/item/reagent_containers/food/snacks/organ/update_icon_state()
	return

/obj/item/organ/internal/attack(mob/living/carbon/human/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(target != user || !ishuman(target) || !user.can_unEquip(src))
		return ..()

	var/obj/item/reagent_containers/food/snacks/snack = prepare_eat()

	if(!snack)
		return ATTACK_CHAIN_PROCEED

	user.temporarily_remove_item_from_inventory(src)
	target.put_in_active_hand(snack, silent = TRUE)
	snack.attack(target, target, params)
	qdel(src)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/reagent_containers/food/snacks/appendix
//yes, this is the same as meat. I might do something different in future
	name = "appendix"
	gender = MALE
	desc = "Придаток слепой кишки. Является рудиментарным органом, поэтому не несёт полезной функции для организма."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "appendix"
	filling_color = "#E00D34"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	foodtype = MEAT | GROSS

/obj/item/reagent_containers/food/snacks/appendix/get_ru_names()
	return alist(
		NOMINATIVE = "аппендикс",
		GENITIVE = "аппендикса",
		DATIVE = "аппендиксу",
		ACCUSATIVE = "аппендикс",
		INSTRUMENTAL = "аппендиксом",
		PREPOSITIONAL = "аппендиксе",
	)

/obj/item/reagent_containers/food/snacks/appendix/inflamed
	name = "inflamed appendix"
	desc = "По виду отростка ясно, что он воспалён."
	icon_state = "appendixinflamed"
	filling_color = "#E00D7A"

/obj/item/reagent_containers/food/snacks/appendix/inflamed/get_ru_names()
	return alist(
		NOMINATIVE = "воспалённый аппендикс",
		GENITIVE = "воспалённого аппендикса",
		DATIVE = "воспалённому аппендиксу",
		ACCUSATIVE = "воспалённый аппендикс",
		INSTRUMENTAL = "воспалённым аппендиксом",
		PREPOSITIONAL = "воспалённом аппендиксе",
	)

//Food made of species
/obj/item/reagent_containers/food/snacks/fried_vox
	name = "Kentucky Fried Vox"
	desc = "Целое ведро жареного вокса!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "fried_vox"
	trash = /obj/item/trash/fried_vox
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/protein = 5)
	tastes = list("перьев" = 1, "Косяка" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/fried_vox/get_ru_names()
	return alist(
		NOMINATIVE = "ведёрко вокса по-кентуккийски",
		GENITIVE = "ведёрка вокса по-кентуккийски",
		DATIVE = "ведёрку вокса по-кентуккийски",
		ACCUSATIVE = "ведёрко вокса по-кентуккийски",
		INSTRUMENTAL = "ведёрком вокса по-кентуккийски",
		PREPOSITIONAL = "ведёрке вокса по-кентуккийски",
	)

/obj/item/reagent_containers/food/snacks/kidanragu
	name = "Spicy chitin ragu"
	desc = "Жёсткое хитиновое мясо, тушённое с овощами."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "kidanragu"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 4, /datum/reagent/consumable/nutriment/protein = 4)
	tastes = list("насекомого" = 3, "овощей" = 2)
	foodtype = GROSS | VEGETABLES

/obj/item/reagent_containers/food/snacks/kidanragu/get_ru_names()
	return alist(
		NOMINATIVE = "рагу из кидана",
		GENITIVE = "рагу из кидана",
		DATIVE = "рагу из кидана",
		ACCUSATIVE = "рагу из кидана",
		INSTRUMENTAL = "рагу из кидана",
		PREPOSITIONAL = "рагу из кидана",
	)

/obj/item/reagent_containers/food/snacks/sliceable/lizard
	name = "Fried reptile meat"
	desc = "Сочный хвост крупной ящерицы. От одного запаха хочется погреться на камне. Можно нарезать."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "lizard_steak"
	slice_path = /obj/item/reagent_containers/food/snacks/lizardslice
	slices_num = 5
	list_reagents = list(/datum/reagent/medicine/zessulblood = 50, /datum/reagent/consumable/nutriment/protein = 30, /datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 10)
	tastes = list("мяса ящерицы" = 4, "куриного мяса" = 2)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sliceable/lizard/get_ru_names()
	return alist(
		NOMINATIVE = "жаркое из рептилии",
		GENITIVE = "жаркого из рептилии",
		DATIVE = "жаркому из рептилии",
		ACCUSATIVE = "жаркое из рептилии",
		INSTRUMENTAL = "жарким из рептилии",
		PREPOSITIONAL = "жарком из рептилии",
	)

/obj/item/reagent_containers/food/snacks/lizardslice
	name = "reptile steak"
	gender = MALE
	desc = "Порция мяса унатха."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "lizard_slice"
	trash = /obj/item/trash/plate
	filling_color = "#a55f3a"
	tastes = list("мяса ящерицы" = 2, "куриного мяса" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/lizardslice/get_ru_names()
	return alist(
		NOMINATIVE = "стейк из рептилии",
		GENITIVE = "стейка из рептилии",
		DATIVE = "стейку из рептилии",
		ACCUSATIVE = "стейк из рептилии",
		INSTRUMENTAL = "стейком из рептилии",
		PREPOSITIONAL = "стейке из рептилии",
	)

/obj/item/reagent_containers/food/snacks/tajaroni
	name = "Tajaroni"
	gender = FEMALE
	desc = "Острая вяленая колбаса с перцем и... она сейчас мяукнула?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "tajaroni"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 4, /datum/reagent/consumable/nutriment/protein = 4)
	tastes = list("сушёного мяса" = 3, "кошатины" = 2)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/tajaroni/get_ru_names()
	return alist(
		NOMINATIVE = "колбаса таярони",
		GENITIVE = "колбасы таярони",
		DATIVE = "колбасе таярони",
		ACCUSATIVE = "колбасу таярони",
		INSTRUMENTAL = "колбасой таярони",
		PREPOSITIONAL = "колбасе таярони",
	)

//vulpix
/obj/item/reagent_containers/food/snacks/vulpix
	name = "Vulpixes"
	gender = PLURAL
	desc = "Аппетитные мясные шарики в тесте. Главное — не думать, из кого они сделаны."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "vulpix"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 4, /datum/reagent/consumable/nutriment/protein = 5)
	tastes = list("теста" = 2, "собачатины" = 3)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/vulpix/get_ru_names()
	return alist(
		NOMINATIVE = "вульпиксы",
		GENITIVE = "вульпиксов",
		DATIVE = "вульпиксам",
		ACCUSATIVE = "вульпиксы",
		INSTRUMENTAL = "вульпиксами",
		PREPOSITIONAL = "вульпиксах",
	)

/obj/item/reagent_containers/food/snacks/vulpix/cheese
	name = "Cheese vulpixes"
	desc = "Мясные шарики с сыром в тесте. Лучше не спрашивать, чьё мясо внутри."
	icon_state = "vulpix_cheese"
	tastes = list("теста" = 2, "собачатины" = 3, "сыра" = 2)

/obj/item/reagent_containers/food/snacks/vulpix/cheese/get_ru_names()
	return alist(
		NOMINATIVE = "вульпиксы с сыром",
		GENITIVE = "вульпиксов с сыром",
		DATIVE = "вульпиксам с сыром",
		ACCUSATIVE = "вульпиксы с сыром",
		INSTRUMENTAL = "вульпиксами с сыром",
		PREPOSITIONAL = "вульпиксах с сыром",
	)

/obj/item/reagent_containers/food/snacks/vulpix/bacon
	name = "Bacon and mushroom vulpixes"
	desc = "Мясные шарики в тесте с беконом и грибами. О происхождении мяса лучше не думать."
	icon_state = "vulpix_bacon"
	tastes = list("теста" = 2, "собачатины" = 3, "бекона" = 2, "гриба" = 2)

/obj/item/reagent_containers/food/snacks/vulpix/bacon/get_ru_names()
	return alist(
		NOMINATIVE = "вульпиксы с беконом и грибами",
		GENITIVE = "вульпиксов с беконом и грибами",
		DATIVE = "вульпиксам с беконом и грибами",
		ACCUSATIVE = "вульпиксы с беконом и грибами",
		INSTRUMENTAL = "вульпиксами с беконом и грибами",
		PREPOSITIONAL = "вульпиксах с беконом и грибами",
	)

/obj/item/reagent_containers/food/snacks/vulpix/chilli
	name = "Chilli vulpixes"
	desc = "Мясные шарики в тесте с перцем. Язык горит так, что про мясо уже не думаешь."
	icon_state = "vulpix_chillie"
	tastes = list("теста" = 2, "собачатины" = 3, "жгучего перца чили" = 2)

/obj/item/reagent_containers/food/snacks/vulpix/chilli/get_ru_names()
	return alist(
		NOMINATIVE = "острые вульпиксы",
		GENITIVE = "острых вульпиксов",
		DATIVE = "острым вульпиксам",
		ACCUSATIVE = "острые вульпиксы",
		INSTRUMENTAL = "острыми вульпиксами",
		PREPOSITIONAL = "острых вульпиксах",
	)

/obj/item/reagent_containers/food/snacks/bakedvulp
	name = "oven-baked vulp"
	desc = "Запечённое в духовке мясо с сочным яблоком в пасти. Она ведь не была разумной... правда?"
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "bakedvulp"
	trash = /obj/item/trash/tray
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 12, /datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("собачатины" = 2, "яблока" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/bakedvulp/get_ru_names()
	return alist(
		NOMINATIVE = "жаркое из вульпканина",
		GENITIVE = "жаркого из вульпканина",
		DATIVE = "жаркому из вульпканина",
		ACCUSATIVE = "жаркое из вульпканина",
		INSTRUMENTAL = "жарким из вульпканина",
		PREPOSITIONAL = "жарком из вульпканина",
	)
