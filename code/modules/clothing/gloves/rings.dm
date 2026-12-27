/obj/item/clothing/gloves/ring
	name = "iron ring"
	desc = "Кольцо на палец. Носить больше одного считается дурным тоном."
	gender = NEUTER
	transfer_prints = TRUE
	clothing_flags = NONE
	icon_state = "ironring"
	item_state = ""
	icon = 'icons/obj/clothing/rings.dmi'
	pickup_sound = 'sound/items/handling/pickup/ring_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/ring_drop.ogg'
	var/fluff_material = FALSE	//If true, will ignore the material when examining
	var/material = "iron"
	var/stud = FALSE
	var/ring_color = "iron"

/// Returns iron ring case forms for the matching initial name and defers differently named subtypes to the parent.
/obj/item/clothing/gloves/ring/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring::name)
		return ..()
	return alist(
		NOMINATIVE = "железное кольцо",
		GENITIVE = "железного кольца",
		DATIVE = "железному кольцу",
		ACCUSATIVE = "железное кольцо",
		INSTRUMENTAL = "железным кольцом",
		PREPOSITIONAL = "железном кольце",
	)

/obj/item/clothing/gloves/ring/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_ICON_STATE)

/obj/item/clothing/gloves/ring/update_icon_state()
	icon_state = "[stud ? "d_" : ""][ring_color]ring"

/obj/item/clothing/gloves/ring/examine(mob/user)
	. = ..()
	if(!fluff_material)
		var/static/list/material_names = list(
			"iron" = "железа",
			"silver" = "серебра",
			"gold" = "золота",
			"plastic" = "пластика",
			"glass" = "стекла",
			"plasma" = "плазмы",
			"uranium" = "урана",
			"shadows" = "теней",
		)
		. += span_notice("Изготовлено из [material_names[material] || material].")
	if(stud)
		. += span_notice("Украшено одним драгоценным камнем.")

/obj/item/clothing/gloves/ring/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/sheet/mineral/diamond))
		add_fingerprint(user)
		var/obj/item/stack/sheet/mineral/diamond/diamond = I
		if(stud)
			to_chat(user, span_warning("В [declent_ru(PREPOSITIONAL)] уже есть камень."))
			return ATTACK_CHAIN_PROCEED
		if(!diamond.use(1))
			to_chat(user, span_warning("Для оправы нужен хотя бы один алмаз."))
			return ATTACK_CHAIN_PROCEED
		stud = TRUE
		update_icon()
		to_chat(user, span_notice("Вы вставляете алмаз в [declent_ru(ACCUSATIVE)]."))
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

// s'pensive
/obj/item/clothing/gloves/ring/silver
	name =  "silver ring"
	icon_state = "silverring"
	material = "silver"
	ring_color = "silver"

/obj/item/clothing/gloves/ring/silver/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/silver::name)
		return ..()
	return alist(
		NOMINATIVE = "серебряное кольцо",
		GENITIVE = "серебряного кольца",
		DATIVE = "серебряному кольцу",
		ACCUSATIVE = "серебряное кольцо",
		INSTRUMENTAL = "серебряным кольцом",
		PREPOSITIONAL = "серебряном кольце",
	)

/obj/item/clothing/gloves/ring/silver/blessed // todo
	name = "blessed silver ring"

/obj/item/clothing/gloves/ring/silver/blessed/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/silver/blessed::name)
		return ..()
	return alist(
		NOMINATIVE = "освящённое серебряное кольцо",
		GENITIVE = "освящённого серебряного кольца",
		DATIVE = "освящённому серебряному кольцу",
		ACCUSATIVE = "освящённое серебряное кольцо",
		INSTRUMENTAL = "освящённым серебряным кольцом",
		PREPOSITIONAL = "освящённом серебряном кольце",
	)

/obj/item/clothing/gloves/ring/gold
	name =  "gold ring"
	icon_state = "goldring"
	material = "gold"
	ring_color = "gold"

/obj/item/clothing/gloves/ring/gold/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/gold::name)
		return ..()
	return alist(
		NOMINATIVE = "золотое кольцо",
		GENITIVE = "золотого кольца",
		DATIVE = "золотому кольцу",
		ACCUSATIVE = "золотое кольцо",
		INSTRUMENTAL = "золотым кольцом",
		PREPOSITIONAL = "золотом кольце",
	)

/obj/item/clothing/gloves/ring/gold/blessed
	name = "wedding band"

/obj/item/clothing/gloves/ring/gold/blessed/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/gold/blessed::name)
		return ..()
	return alist(
		NOMINATIVE = "обручальное кольцо",
		GENITIVE = "обручального кольца",
		DATIVE = "обручальному кольцу",
		ACCUSATIVE = "обручальное кольцо",
		INSTRUMENTAL = "обручальным кольцом",
		PREPOSITIONAL = "обручальном кольце",
	)

/obj/item/clothing/gloves/ring/gold/omnipotence
	name = "omnipotence ring"
	desc = "Кольцо отобранное у группы карликов на Лаваленде. История не важна. Главное — что оно было для них важно и оно блестит!"

/obj/item/clothing/gloves/ring/gold/omnipotence/get_ru_names()
	return alist(
		NOMINATIVE = "золотое кольцо всевластия",
		GENITIVE = "золотого кольца всевластия",
		DATIVE = "золотому кольцу всевластия",
		ACCUSATIVE = "золотое кольцо всевластия",
		INSTRUMENTAL = "золотым кольцом всевластия",
		PREPOSITIONAL = "золотом кольце всевластия",
	)

// cheap
/obj/item/clothing/gloves/ring/plastic
	name =  "white plastic ring"
	icon_state = "whitering"
	material = "plastic"
	ring_color = "white"

/obj/item/clothing/gloves/ring/plastic/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/plastic::name)
		return ..()
	return alist(
		NOMINATIVE = "белое пластиковое кольцо",
		GENITIVE = "белого пластикового кольца",
		DATIVE = "белому пластиковому кольцу",
		ACCUSATIVE = "белое пластиковое кольцо",
		INSTRUMENTAL = "белым пластиковым кольцом",
		PREPOSITIONAL = "белом пластиковом кольце",
	)

/obj/item/clothing/gloves/ring/plastic/blue
	name =  "blue plastic ring"
	icon_state = "bluering"
	ring_color = "blue"

/obj/item/clothing/gloves/ring/plastic/blue/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/plastic/blue::name)
		return ..()
	return alist(
		NOMINATIVE = "синее пластиковое кольцо",
		GENITIVE = "синего пластикового кольца",
		DATIVE = "синему пластиковому кольцу",
		ACCUSATIVE = "синее пластиковое кольцо",
		INSTRUMENTAL = "синим пластиковым кольцом",
		PREPOSITIONAL = "синем пластиковом кольце",
	)

/obj/item/clothing/gloves/ring/plastic/red
	name =  "red plastic ring"
	icon_state = "redring"
	ring_color = "red"

/obj/item/clothing/gloves/ring/plastic/red/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/plastic/red::name)
		return ..()
	return alist(
		NOMINATIVE = "красное пластиковое кольцо",
		GENITIVE = "красного пластикового кольца",
		DATIVE = "красному пластиковому кольцу",
		ACCUSATIVE = "красное пластиковое кольцо",
		INSTRUMENTAL = "красным пластиковым кольцом",
		PREPOSITIONAL = "красном пластиковом кольце",
	)

/obj/item/clothing/gloves/ring/plastic/random/Initialize(mapload)
	ring_color = pick("white","blue","red")
	name = "[ring_color] plastic ring"
	. = ..()
	var/alist/colors = alist(
		"white" = alist(NOMINATIVE = "белое пластиковое кольцо", GENITIVE = "белого пластикового кольца", DATIVE = "белому пластиковому кольцу", ACCUSATIVE = "белое пластиковое кольцо", INSTRUMENTAL = "белым пластиковым кольцом", PREPOSITIONAL = "белом пластиковом кольце"),
		"blue" = alist(NOMINATIVE = "синее пластиковое кольцо", GENITIVE = "синего пластикового кольца", DATIVE = "синему пластиковому кольцу", ACCUSATIVE = "синее пластиковое кольцо", INSTRUMENTAL = "синим пластиковым кольцом", PREPOSITIONAL = "синем пластиковом кольце"),
		"red" = alist(NOMINATIVE = "красное пластиковое кольцо", GENITIVE = "красного пластикового кольца", DATIVE = "красному пластиковому кольцу", ACCUSATIVE = "красное пластиковое кольцо", INSTRUMENTAL = "красным пластиковым кольцом", PREPOSITIONAL = "красном пластиковом кольце"),
	)
	ru_names = colors[ring_color]

// weird
/obj/item/clothing/gloves/ring/glass
	name = "glass ring"
	icon_state = "whitering"
	material = "glass"
	ring_color = "white"

/obj/item/clothing/gloves/ring/glass/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/glass::name)
		return ..()
	return alist(
		NOMINATIVE = "стеклянное кольцо",
		GENITIVE = "стеклянного кольца",
		DATIVE = "стеклянному кольцу",
		ACCUSATIVE = "стеклянное кольцо",
		INSTRUMENTAL = "стеклянным кольцом",
		PREPOSITIONAL = "стеклянном кольце",
	)

/obj/item/clothing/gloves/ring/plasma
	name = "plasma ring"
	icon_state = "plasmaring"
	material = "plasma"
	ring_color = "plasma"

/obj/item/clothing/gloves/ring/plasma/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/plasma::name)
		return ..()
	return alist(
		NOMINATIVE = "плазменное кольцо",
		GENITIVE = "плазменного кольца",
		DATIVE = "плазменному кольцу",
		ACCUSATIVE = "плазменное кольцо",
		INSTRUMENTAL = "плазменным кольцом",
		PREPOSITIONAL = "плазменном кольце",
	)

/obj/item/clothing/gloves/ring/uranium
	name = "uranium ring"
	icon_state = "uraniumring"
	material = "uranium"
	ring_color = "uranium"

/obj/item/clothing/gloves/ring/uranium/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/uranium::name)
		return ..()
	return alist(
		NOMINATIVE = "урановое кольцо",
		GENITIVE = "уранового кольца",
		DATIVE = "урановому кольцу",
		ACCUSATIVE = "урановое кольцо",
		INSTRUMENTAL = "урановым кольцом",
		PREPOSITIONAL = "урановом кольце",
	)

// cultish
/obj/item/clothing/gloves/ring/shadow
	name = "shadow ring"
	icon_state = "shadowring"
	material = "shadows"
	ring_color = "shadow"

/obj/item/clothing/gloves/ring/shadow/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/ring/shadow::name)
		return ..()
	return alist(
		NOMINATIVE = "теневое кольцо",
		GENITIVE = "теневого кольца",
		DATIVE = "теневому кольцу",
		ACCUSATIVE = "теневое кольцо",
		INSTRUMENTAL = "теневым кольцом",
		PREPOSITIONAL = "теневом кольце",
	)
