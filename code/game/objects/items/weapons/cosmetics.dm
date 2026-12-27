/obj/item/lipstick
	name = "red lipstick"
	gender = FEMALE
	desc = "Обычная губная помада."
	icon_state = "lipstick"
	w_class = WEIGHT_CLASS_TINY
	var/colour = "red"
	var/open = FALSE
	var/static/list/lipstick_colors

/obj/item/lipstick/get_ru_names()
	return get_shade_ru_names(initial(colour))

/// Builds the six Russian case forms for the current shade.
/obj/item/lipstick/proc/get_shade_ru_names(shade)
	var/static/alist/shades = alist(
		"black" = "чёрного",
		"white" = "белого",
		"red" = "красного",
		"green" = "зелёного",
		"blue" = "синего",
		"purple" = "фиолетового",
		"jade" = "нефритового",
		"lime" = "салатового",
	)
	var/suffix = shades[shade] ? " [shades[shade]] цвета" : ""
	return alist(
		NOMINATIVE = "губная помада[suffix]",
		GENITIVE = "губной помады[suffix]",
		DATIVE = "губной помаде[suffix]",
		ACCUSATIVE = "губную помаду[suffix]",
		INSTRUMENTAL = "губной помадой[suffix]",
		PREPOSITIONAL = "губной помаде[suffix]",
	)

/obj/item/lipstick/Initialize(mapload)
	. = ..()
	if(!lipstick_colors)
		lipstick_colors = list(
			"black" = "#000000",
			"white" = "#FFFFFF",
			"red" = "#FF0000",
			"green" = "#00C000",
			"blue" = "#0000FF",
			"purple" = "#D55CD0",
			"jade" = "#216F43",
			"lime" = "#00FF00",
		)

/obj/item/lipstick/purple
	name = "purple lipstick"
	colour = "purple"

/obj/item/lipstick/jade
	name = "jade lipstick"
	colour = "jade"

/obj/item/lipstick/lime
	name = "lime lipstick"
	colour = "lime"

/obj/item/lipstick/black
	name = "black lipstick"
	colour = "black"

/obj/item/lipstick/green
	name = "green lipstick"
	colour = "green"

/obj/item/lipstick/blue
	name = "blue lipstick"
	colour = "blue"

/obj/item/lipstick/white
	name = "white lipstick"
	colour = "white"

/obj/item/lipstick/random
	name = "lipstick"

/obj/item/lipstick/random/Initialize(mapload)
	. = ..()
	colour = pick(lipstick_colors)
	name = "[colour] lipstick"
	ru_names = get_shade_ru_names(colour)

/obj/item/lipstick/update_icon_state()
	. = ..()
	icon_state = "lipstick[open ? "_uncap" : ""]"

/obj/item/lipstick/update_overlays()
	. = ..()

	if(!open)
		return
	var/mutable_appearance/colored_overlay = mutable_appearance(icon, "lipstick_uncap_color")
	colored_overlay.color = lipstick_colors[colour]
	. += colored_overlay

/obj/item/lipstick/attack_self(mob/user)
	user.balloon_alert(user, "колпачок [open ? "надет" : "снят"]")
	open = !open
	update_icon()

/obj/item/lipstick/attack(mob/living/carbon/human/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED
	if(!open)
		return .

	if(!ishuman(target) || !target.get_organ(BODY_ZONE_HEAD))
		to_chat(user, span_notice("А где здесь губы?"))
		return .

	if(target.lip_style)	// If they already have lipstick on
		to_chat(user, span_notice("Сначала сотрите прежнюю помаду!"))
		return .

	if(target == user)
		user.visible_message(
			span_notice("[user] крас[PLUR_IT_YAT(user)] губы [declent_ru(INSTRUMENTAL)]."),
			span_notice("Вы красите губы. Прекрасно!"),
		)
		target.lip_style = "lipstick"
		target.lip_color = lipstick_colors[colour]
		target.update_body()
		return .|ATTACK_CHAIN_SUCCESS

	user.visible_message(
		span_warning("[user] начина[PLUR_ET_YUT(user)] красить губы [target.declent_ru(GENITIVE)]."),
		span_notice("Вы начинаете наносить помаду."),
	)
	if(!do_after(user, 2 SECONDS, target))
		return .

	user.visible_message(
		span_notice("[user] крас[PLUR_IT_YAT(user)] губы [target.declent_ru(GENITIVE)]."),
		span_notice("Вы наносите [declent_ru(ACCUSATIVE)] на губы [target.declent_ru(GENITIVE)]."),
	)
	target.lip_style = "lipstick"
	target.lip_color = lipstick_colors[colour]
	target.update_body()
	return .|ATTACK_CHAIN_SUCCESS

/obj/item/razor
	name = "electric razor"
	gender = FEMALE
	desc = "Новейшая электробритва — вершина науки о бритье."
	icon_state = "razor"
	flags = CONDUCT
	w_class = WEIGHT_CLASS_TINY
	usesound = 'sound/items/welder2.ogg'

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/item/razor/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/razor/get_ru_names()
	return alist(
		NOMINATIVE = "электробритва",
		GENITIVE = "электробритвы",
		DATIVE = "электробритве",
		ACCUSATIVE = "электробритву",
		INSTRUMENTAL = "электробритвой",
		PREPOSITIONAL = "электробритве",
	)

/obj/item/razor/attack(mob/living/carbon/human/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!ishuman(target) || (user.zone_selected != BODY_ZONE_PRECISE_MOUTH && user.zone_selected != BODY_ZONE_HEAD))
		return ..()

	var/obj/item/organ/external/head/head = target.get_organ(BODY_ZONE_HEAD)
	if(!head)
		return ..()

	. = ATTACK_CHAIN_PROCEED
	var/datum/robolimb/robohead = GLOB.all_robolimbs[head.model]
	if(user.zone_selected == BODY_ZONE_PRECISE_MOUTH)
		if(!get_location_accessible(target, BODY_ZONE_PRECISE_MOUTH))
			to_chat(user, span_warning("Маска мешает бритью."))
			return .
		//If the target is of a species that can have prosthetic heads, but the head doesn't support human hair 'wigs'...
		if((head.dna.species.bodyflags & ALL_RPARTS) && robohead?.is_monitor)
			to_chat(user, span_warning("К Вашему разочарованию, на лице нет волос."))
			return .
		if(head.f_style == "Shaved")
			to_chat(user, span_notice("Лицо уже гладко выбрито."))
			return .
		if(target == user) //shaving yourself
			user.visible_message(
				span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] брить своё лицо."),
				span_notice("Вы начинаете бриться электробритвой."),
			)
			if(!do_after(user, 5 SECONDS * toolspeed, target, category = DA_CAT_TOOL) || QDELETED(head))
				return .
			user.visible_message(
				span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] выбрива[PLUR_ET_YUT(user)] лицо начисто."),
				span_notice("Вы заканчиваете бриться. Быстро и чисто!"),
			)
			head.f_style = "Shaved"
			target.update_fhair()
			playsound(loc, usesound, 20, TRUE)
			return .|ATTACK_CHAIN_SUCCESS

		user.visible_message(
			span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] пыта[PLUR_ET_YUT(user)]ся сбрить волосы на лице [target.declent_ru(GENITIVE)]."),
			span_warning("Вы начинаете брить лицо [target.declent_ru(GENITIVE)]."),
		)
		if(!do_after(user, 5 SECONDS * toolspeed, target, category = DA_CAT_TOOL) || QDELETED(head))
			return .
		user.visible_message(
			span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] сбрива[PLUR_ET_YUT(user)] волосы на лице [target.declent_ru(GENITIVE)]."),
			span_notice("Вы начисто сбриваете волосы на лице [target.declent_ru(GENITIVE)]."),
		)
		head.f_style = "Shaved"
		target.update_fhair()
		playsound(loc, usesound, 20, TRUE)
		return .|ATTACK_CHAIN_SUCCESS

	if(!get_location_accessible(target, BODY_ZONE_HEAD))
		to_chat(user, span_warning("Головной убор мешает бритью."))
		return .

	if((head.dna.species.bodyflags & ALL_RPARTS) && robohead?.is_monitor)
		to_chat(user, span_warning("К Вашему разочарованию, на голове нет волос."))
		return .
	if(head.h_style == "Bald" || head.h_style == "Balding Hair" || head.h_style == "Skinhead")
		to_chat(user, span_notice("На голове слишком мало волос для бритья..."))
		return .
	if(!(target.dna.species.bodyflags & HAS_HAIR))
		to_chat(user, span_warning("Электробритва с этим не справится."))
		return .
	if(target == user)
		user.visible_message(
			span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] брить голову."),
			span_warning("Вы начинаете брить голову электробритвой."),
		)
		if(!do_after(user, 5 SECONDS * toolspeed, target, category = DA_CAT_TOOL) || QDELETED(head))
			return .
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] выбрива[PLUR_ET_YUT(user)] голову."),
			span_notice("Вы заканчиваете брить голову."),
		)
		head.h_style = "Skinhead"
		target.update_hair()
		playsound(loc, usesound, 40, TRUE)
		return .|ATTACK_CHAIN_SUCCESS

	user.visible_message(
		span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] пыта[PLUR_ET_YUT(user)]ся побрить голову [target.declent_ru(GENITIVE)]!"),
		span_warning("Вы начинаете брить голову [target.declent_ru(GENITIVE)]."),
	)
	if(!do_after(user, 5 SECONDS * toolspeed, target, category = DA_CAT_TOOL) || QDELETED(head))
		return .
	user.visible_message(
		span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] бре[PLUR_ET_YUT(user)] наголо [target.declent_ru(ACCUSATIVE)]!"),
		span_warning("Вы бреете [target.declent_ru(ACCUSATIVE)] наголо."),
	)
	head.h_style = "Skinhead"
	target.update_hair()
	playsound(loc, usesound, 40, TRUE)
	return .|ATTACK_CHAIN_SUCCESS

