//TG style Janicart

/obj/structure/janitorialcart
	name = "janitorial cart"
	gender = FEMALE
	desc = "Всё хозяйство уборщика на колёсах."
	icon = 'icons/obj/janitor.dmi'
	icon_state = "cart"
	density = TRUE
	container_type = OPENCONTAINER
	//copypaste sorry
	var/amount_per_transfer_from_this = 5 //shit I dunno, adding this so syringes stop runtime erroring. --NeoFite
	var/obj/item/storage/bag/trash/mybag = null
	var/obj/item/mop/mymop = null
	var/obj/item/reagent_containers/spray/cleaner/myspray = null
	var/obj/item/lightreplacer/myreplacer = null
	var/signs = 0
	var/const/max_signs = 4

/obj/structure/janitorialcart/get_ru_names()
	return alist(
		NOMINATIVE = "тележка уборщика",
		GENITIVE = "тележки уборщика",
		DATIVE = "тележке уборщика",
		ACCUSATIVE = "тележку уборщика",
		INSTRUMENTAL = "тележкой уборщика",
		PREPOSITIONAL = "тележке уборщика",
	)

/obj/structure/janitorialcart/Initialize(mapload)
	. = ..()
	create_reagents(100)
	GLOB.janitorial_equipment += src
	register_context()

/obj/structure/janitorialcart/Destroy()
	GLOB.janitorial_equipment -= src
	QDEL_NULL(mybag)
	QDEL_NULL(mymop)
	QDEL_NULL(myspray)
	QDEL_NULL(myreplacer)
	return ..()

/obj/structure/janitorialcart/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	. = ..()

	if(istype(held_item, /obj/item/mop))
		if(!mymop)
			context[SCREENTIP_CONTEXT_LMB] = "Положить [held_item.declent_ru(ACCUSATIVE)]"
		context[SCREENTIP_CONTEXT_RMB] = "Намочить [held_item.declent_ru(ACCUSATIVE)]"
		return CONTEXTUAL_SCREENTIP_SET

	if(istype(held_item, /obj/item/storage/bag/trash) && !mybag)
		context[SCREENTIP_CONTEXT_LMB] = "Положить [held_item.declent_ru(ACCUSATIVE)]"
		return CONTEXTUAL_SCREENTIP_SET

	if(istype(held_item, /obj/item/lightreplacer) && !myreplacer)
		context[SCREENTIP_CONTEXT_LMB] = "Положить [held_item.declent_ru(ACCUSATIVE)]"
		return CONTEXTUAL_SCREENTIP_SET

	if(istype(held_item, /obj/item/reagent_containers/spray/cleaner) && !myspray)
		context[SCREENTIP_CONTEXT_LMB] = "Положить [held_item.declent_ru(ACCUSATIVE)]"
		return CONTEXTUAL_SCREENTIP_SET

	if(istype(held_item, /obj/item/caution) && signs < max_signs)
		context[SCREENTIP_CONTEXT_LMB] = "Положить [held_item.declent_ru(ACCUSATIVE)]"
		return CONTEXTUAL_SCREENTIP_SET

	if(is_reagent_container(held_item))
		context[SCREENTIP_CONTEXT_LMB] = "Наполнить ведро"
		return CONTEXTUAL_SCREENTIP_SET

	if(!held_item)
		context[SCREENTIP_CONTEXT_LMB] = "Достать инвентарь"
		return CONTEXTUAL_SCREENTIP_SET

	if(held_item?.tool_behaviour == TOOL_CROWBAR)
		context[SCREENTIP_CONTEXT_LMB] = "Опорожнить ведро"
		return CONTEXTUAL_SCREENTIP_SET

	if(held_item?.tool_behaviour == TOOL_WRENCH)
		if(anchored)
			context[SCREENTIP_CONTEXT_LMB] = "Открепить"
		else
			context[SCREENTIP_CONTEXT_LMB] = "Закрепить"
		return CONTEXTUAL_SCREENTIP_SET

	return .

/obj/structure/janitorialcart/proc/put_in_cart(obj/item/I, mob/user)
	. = user.drop_transfer_item_to_loc(I, src)
	if(.)
		to_chat(user, span_notice("Вы кладёте [I.declent_ru(ACCUSATIVE)] в тележку."))

/obj/structure/janitorialcart/on_reagent_change()
	update_icon(UPDATE_OVERLAYS)

/obj/structure/janitorialcart/item_interaction_secondary(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/mop))
		if(tool.reagents.total_volume >= tool.reagents.maximum_volume)
			balloon_alert(user, "швабра уже мокрая!")
			return ITEM_INTERACT_FAILURE
		reagents.trans_to(tool, tool.reagents.maximum_volume)
		balloon_alert(user, "швабра намочена")
		playsound(src, 'sound/effects/slosh.ogg', 25, vary = TRUE)
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/structure/janitorialcart/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(user.a_intent == INTENT_HARM || tool.is_robot_module())
		return ..()

	var/fail_msg = span_notice("В тележке уже есть такой предмет.")


	if(istype(tool, /obj/item/mop))
		if(mymop)
			to_chat(user, fail_msg)
			return ITEM_INTERACT_FAILURE
		add_fingerprint(user)
		if(!put_in_cart(tool, user))
			return ..()
		mymop = tool
		SStgui.update_uis(src)
		update_appearance(UPDATE_OVERLAYS)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/storage/bag/trash))
		add_fingerprint(user)
		if(mybag)
			to_chat(user, fail_msg)
			return ITEM_INTERACT_FAILURE
		if(!put_in_cart(tool, user))
			return ..()
		mybag = tool
		SStgui.update_uis(src)
		update_icon(UPDATE_OVERLAYS)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/lightreplacer))
		add_fingerprint(user)
		if(myreplacer)
			to_chat(user, fail_msg)
			return ITEM_INTERACT_FAILURE
		if(!put_in_cart(tool, user))
			return ..()
		myreplacer = tool
		SStgui.update_uis(src)
		update_icon(UPDATE_OVERLAYS)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/reagent_containers/spray/cleaner))
		add_fingerprint(user)
		if(myspray)
			to_chat(user, fail_msg)
			return ATTACK_CHAIN_PROCEED
		if(!put_in_cart(tool, user))
			return ..()
		myspray = tool
		SStgui.update_uis(src)
		update_icon(UPDATE_OVERLAYS)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/caution))
		add_fingerprint(user)
		if(signs >= max_signs)
			to_chat(user, span_notice("На тележке больше нет места для табличек."))
			return ATTACK_CHAIN_PROCEED
		if(!put_in_cart(tool, user))
			return ..()
		signs++
		SStgui.update_uis(src)
		update_icon(UPDATE_OVERLAYS)
		return ITEM_INTERACT_SUCCESS

	if(mybag?.can_be_inserted(tool, stop_messages = TRUE))
		mybag.handle_item_insertion(tool)
		return ITEM_INTERACT_SUCCESS

	return ..()

/obj/structure/janitorialcart/attackby_secondary(obj/item/weapon, mob/user, list/modifiers, list/attack_modifiers)
	if(is_reagent_container(weapon) || istype(weapon, /obj/item/mop))
		update_appearance(UPDATE_OVERLAYS)
		return SECONDARY_ATTACK_CONTINUE_CHAIN // skip attack animations when refilling cart

	return SECONDARY_ATTACK_CONTINUE_CHAIN

/obj/structure/janitorialcart/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM || I.is_robot_module())
		return ..()

	if(is_reagent_container(I))
		update_appearance(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_BLOCKED // skip attack animation when refilling cart
	return ..()

/obj/structure/janitorialcart/crowbar_act(mob/living/user, obj/item/I)
	. = TRUE
	if(!reagents || !reagents.total_volume)
		to_chat(user, span_warning("Ведро тележки пусто."))
		return .
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] опорожнять ведро тележки."),
		span_notice("Вы начинаете опорожнять ведро тележки..."),
	)
	if(!I.use_tool(src, user, 3 SECONDS, volume = I.tool_volume) || !reagents || !reagents.total_volume)
		return .
	user.visible_message(
		span_notice("[user] вылива[PLUR_ET_YUT(user)] содержимое ведра на пол."),
		span_notice("Вы выливаете содержимое ведра на пол."),
	)
	reagents.reaction(loc)
	reagents.clear_reagents()
	return ITEM_INTERACT_SUCCESS

/obj/structure/janitorialcart/wrench_act(mob/living/user, obj/item/I)
	. = TRUE
	if(isinspace())
		to_chat(user, span_warning("Зря Вы это сделали."))
		return .
	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .
	set_anchored(!anchored)
	if(anchored)
		user.visible_message(
			span_notice("[user] затягива[PLUR_ET_YUT(user)] крепления колёс тележки."),
			span_notice("Вы затягиваете крепления колёс тележки."),
			span_italics("Вы слышите треск трещотки."),
		)
	else
		user.visible_message(
			span_notice("[user] ослабля[PLUR_ET_YUT(user)] крепления колёс тележки."),
			span_notice("Вы ослабляете крепления колёс тележки."),
			span_italics("Вы слышите треск трещотки."),
		)
	return ITEM_INTERACT_SUCCESS

/obj/structure/janitorialcart/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(isnull(ui))
		ui = new(user, src, "Janicart", "Тележка уборщика")
		ui.open()

/obj/structure/janitorialcart/attack_hand(mob/user)
	add_fingerprint(user)
	ui_interact(user)

/obj/structure/janitorialcart/ui_data(mob/user)
	. = ..()
	.["mybag"] = mybag?.declent_ru(NOMINATIVE)
	.["mymop"] = mymop?.declent_ru(NOMINATIVE)
	.["myspray"] = myspray?.declent_ru(NOMINATIVE)
	.["myreplacer"] = myreplacer?.declent_ru(NOMINATIVE)
	.["signs"] = signs

/obj/structure/janitorialcart/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	var/mob/living/user = ui.user
	if(!isliving(user))
		return

	switch(action)
		if("garbage")
			if(!mybag)
				return
			mybag.forceMove_turf()
			user.put_in_hands(mybag, ignore_anim = FALSE)
			to_chat(user, span_notice("Вы берёте [mybag.declent_ru(ACCUSATIVE)] с тележки."))
			mybag = null
			. = TRUE

		if("mop")
			if(!mymop)
				return
			mymop.forceMove_turf()
			user.put_in_hands(mymop, ignore_anim = FALSE)
			to_chat(user, span_notice("Вы берёте [mymop.declent_ru(ACCUSATIVE)] с тележки."))
			mymop = null
			. = TRUE

		if("spray")
			if(!myspray)
				return
			myspray.forceMove_turf()
			user.put_in_hands(myspray, ignore_anim = FALSE)
			to_chat(user, span_notice("Вы берёте [myspray.declent_ru(ACCUSATIVE)] с тележки."))
			myspray = null
			. = TRUE

		if("replacer")
			if(!myreplacer)
				return
			myreplacer.forceMove_turf()
			user.put_in_hands(myreplacer, ignore_anim = FALSE)
			to_chat(user, span_notice("Вы берёте [myreplacer.declent_ru(ACCUSATIVE)] с тележки."))
			myreplacer = null
			. = TRUE

		if("sign")
			if(!signs)
				return
			var/obj/item/caution/sign = locate() in src
			if(!sign)
				WARNING("Signs ([signs]) didn't match contents")
				signs = 0
				return
			sign.forceMove_turf()
			user.put_in_hands(sign, ignore_anim = FALSE)
			to_chat(user, span_notice("Вы берёте [sign.declent_ru(ACCUSATIVE)] с тележки."))
			signs--
			. = TRUE

	update_appearance(UPDATE_OVERLAYS)

/obj/structure/janitorialcart/update_overlays()
	. = ..()
	if(mybag)
		. += "cart_garbage"
	if(mymop)
		. += "cart_mop"
	if(myspray)
		. += "cart_spray"
	if(myreplacer)
		. += "cart_replacer"
	if(signs)
		. += "cart_sign[signs]"
	if(reagents.total_volume > 0)
		var/mutable_appearance/reagentsImage = mutable_appearance(icon, "cart_reagents0")
		reagentsImage.alpha = 150
		switch((reagents.total_volume / reagents.maximum_volume) * 100)
			if(1 to 25)
				reagentsImage.icon_state = "cart_reagents1"
			if(26 to 50)
				reagentsImage.icon_state = "cart_reagents2"
			if(51 to 75)
				reagentsImage.icon_state = "cart_reagents3"
			if(76 to 100)
				reagentsImage.icon_state = "cart_reagents4"
		reagentsImage.color = get_color_matrix_from_reagents(reagents.reagent_list)
		. += reagentsImage

