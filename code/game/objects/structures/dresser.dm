/obj/structure/dresser
	name = "dresser"
	desc = "A nicely-crafted wooden dresser. It's filled with lots of undies."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "dresser"
	density = TRUE
	anchored = TRUE

/obj/structure/dresser/attack_hand(mob/user as mob)
	if(!ishuman(user) || !can_change_clothes(user))
		return
	var/mob/living/carbon/human/H = user
	if(!H.client)
		return

	var/species = H.dna.species.name
	var/list/categories = list(
		"underwear" = SSaccessories.underwear_list,
		"undershirt" = SSaccessories.undershirt_list,
		"socks" = SSaccessories.socks_list,
	)
	var/list/valid_entries = list()
	var/list/options = list()
	for(var/category in categories)
		var/list/styles = categories[category]
		for(var/style_name in styles)
			var/datum/sprite_accessory/accessory = styles[style_name]
			if(!(species in accessory.species_allowed))
				continue

			var/id = "[category]:[style_name]"
			valid_entries[id] = list("category" = category, "style" = style_name)
			var/list/entry = list(
				"id" = id,
				"name" = get_style_name(style_name, category),
				"category" = category,
				"colorable" = can_color_style(accessory),
				"nude" = isnull(accessory.icon_state),
			)
			if(accessory.icon_state)
				var/icon_file = accessory.sprite_sheets?[species] || accessory.icon
				var/prefix
				switch(category)
					if("underwear")
						prefix = "uw"
					if("undershirt")
						prefix = "us"
					if("socks")
						prefix = "sk"
				var/state = "[prefix]_[accessory.icon_state]_s"
				if(icon_exists(icon_file, state))
					entry["icon"] = "[icon_file]"
					entry["icon_state"] = state
				else if(icon_exists(accessory.icon, state))
					entry["icon"] = "[accessory.icon]"
					entry["icon_state"] = state
					entry["species_preview_missing"] = TRUE
			options += list(entry)

	if(!length(valid_entries))
		to_chat(H, span_notice("Для Вас нет подходящего белья."))
		return

	var/choice
	if(H.client.prefs.toggles2 & PREFTOGGLE_2_DISABLE_TGUI_INPUT)
		choice = pick_native_style(H, options, species)
	else
		var/datum/tgui_list_input/dresser/input = new(H, "Выберите бельё", "Комод", valid_entries, null, 0, GLOB.always_state)
		input.options = options
		input.equipped = list(
			"underwear" = "underwear:[H.underwear]",
			"undershirt" = "undershirt:[H.undershirt]",
			"socks" = "socks:[H.socks]",
		)
		input.ui_interact(H)
		input.wait()
		if(!QDELETED(input))
			choice = input.choice
			qdel(input)

	if(!choice || !can_change_clothes(H, species))
		return
	var/list/chosen = valid_entries[choice]
	if(!chosen)
		return
	var/list/styles = categories[chosen["category"]]
	var/style_name = chosen["style"]
	var/datum/sprite_accessory/accessory = styles[style_name]
	if(!accessory || !(species in accessory.species_allowed))
		return

	var/chosen_color
	if(can_color_style(accessory))
		chosen_color = tgui_input_color(H, "Выберите цвет. При отмене будет выбран белый.", "Цвет белья", "#ffffff")
		if(!can_change_clothes(H, species))
			return
		chosen_color = isnull(chosen_color) ? "#ffffff" : chosen_color

	switch(chosen["category"])
		if("underwear")
			if(chosen_color)
				H.color_underwear = chosen_color
			H.underwear = style_name
		if("undershirt")
			if(chosen_color)
				H.color_undershirt = chosen_color
			H.undershirt = style_name
		if("socks")
			H.socks = style_name

	add_fingerprint(H)
	H.update_body()

/// Keep the same adjacency and anchoring requirements through both input dialogs.
/obj/structure/dresser/proc/can_change_clothes(mob/living/carbon/human/user, species)
	return !QDELETED(src) && !QDELETED(user) && Adjacent(user) && anchored && (!species || user.dna.species.name == species)

/// Whether the accessory uses the existing color selection prompt.
/obj/structure/dresser/proc/can_color_style(datum/sprite_accessory/accessory)
	if(istype(accessory, /datum/sprite_accessory/underwear))
		var/datum/sprite_accessory/underwear/underwear = accessory
		return underwear.allow_change_color
	if(istype(accessory, /datum/sprite_accessory/undershirt))
		var/datum/sprite_accessory/undershirt/undershirt = accessory
		return undershirt.allow_change_color
	return FALSE

/// Returns the selected accessory ID, or null if the selection is cancelled.
/obj/structure/dresser/proc/pick_native_style(mob/living/carbon/human/user, list/options, species)
	var/list/category_names = list(
		"Нижнее бельё" = "underwear",
		"Нательные майки" = "undershirt",
		"Носки и чулки" = "socks",
	)
	var/category_name = tgui_input_list(user, "Выберите категорию", "Комод", category_names)
	if(!category_name || !can_change_clothes(user, species))
		return
	var/category = category_names[category_name]
	var/list/choices = list()
	for(var/list/option as anything in options)
		if(option["category"] == category)
			choices[option["name"]] = option["id"]
	if(!length(choices))
		to_chat(user, span_notice("В этой категории нет подходящей одежды."))
		return
	var/selection = tgui_input_list(user, "Выберите бельё", "Комод", choices)
	return selection ? choices[selection] : null

/// Returns the localized label for an accessory key and category, falling back to the original key.
/obj/structure/dresser/proc/get_style_name(style_name, category)
	if(style_name == "Nude")
		switch(category)
			if("underwear")
				return "Без нижнего белья"
			if("undershirt")
				return "Без нательной майки"
			if("socks")
				return "Без носков"
	var/static/list/style_names = list(
		"Mens Striped Alt" = "Мужские полосатые трусы (вариант)",
		"Mens Hearts" = "Мужские трусы с сердечками",
		"Mens Highrise Boxers" = "Мужские боксёры с высокой посадкой",
		"Mankini" = "Мужской манкини",
		"Mens Briefs" = "Мужские плавки",
		"Mens Boxers" = "Мужские боксёры",
		"Mens Stripe" = "Мужские трусы в полоску",
		"Mens Midway" = "Удлинённые мужские боксёры",
		"Mens Kinky" = "Экстравагантные мужские трусы",
		"Ladies Red Alt" = "Красное женское бельё",
		"Ladies Full Grey" = "Серый комплект женского белья",
		"Ladies Kinky Alt" = "Экстравагантное женское бельё",
		"Ladies Kinky Full Black" = "Чёрный комплект экстравагантного белья",
		"Ladies Neko Black" = "Чёрное бельё неко",
		"Ladies Neko" = "Бельё неко",
		"Ladies Swimhalter" = "Женский купальник с бретелью на шее",
		"Ladies Stripless" = "Женский комплект без бретелей",
		"Ladies Sport" = "Спортивное женское бельё",
		"Ladies Bralette" = "Бралетт",
		"Ladies Bikini" = "Бикини",
		"Ladies Thong" = "Стринги",
		"Ladies Lingerie" = "Женское нижнее бельё",
		"Colorized Shirt" = "Футболка",
		"Turtleneck" = "Водолазка",
		"Sweater" = "Свитер",
		"Female Colorized Shirt" = "Женская футболка",
		"Female Colorized Cutted Shirt" = "Укороченная женская футболка",
		"Female Colorized Long Sleeve Shirt" = "Женская футболка с длинным рукавом",
		"Female Colorized Crop Hoodie" = "Укороченное женское худи",
		"Heart Shirt" = "Футболка с сердцем",
		"Corgi Shirt" = "Футболка с корги",
		"Clown Shirt" = "Футболка с клоуном",
		"Alien Shirt" = "Футболка с пришельцем",
		"Union Jack Shirt" = "Футболка с флагом Великобритании",
		"I Love NT Shirt" = "Футболка \"Я люблю NT\"",
		"Peace Shirt" = "Футболка со знаком мира",
		"Band Shirt" = "Футболка музыкальной группы",
		"Pogoman Shirt" = "Футболка с Pogoman",
		"SS13 Shirt" = "Футболка SS13",
		"Question Mark Shirt" = "Футболка со знаком вопроса",
		"Skull Shirt" = "Футболка с черепом",
		"Communist Shirt" = "Футболка с коммунистической символикой",
		"Nanotrasen Shirt" = "Футболка Nanotrasen",
		"Meat Shirt" = "Футболка с мясным принтом",
		"Tiedie Shirt" = "Футболка тай-дай",
		"Striped Blue Shirt" = "Футболка в синюю полоску",
		"Striped Bright Blue Shirt" = "Футболка в ярко-синюю полоску",
		"Short-sleeved Shirt" = "Рубашка с коротким рукавом",
		"Blue Polo Shirt" = "Синяя рубашка поло",
		"Red Polo Shirt" = "Красная рубашка поло",
		"Grey-Yellow Polo Shirt" = "Серо-жёлтая рубашка поло",
		"Green Sports Shirt" = "Зелёная спортивная футболка",
		"Red Sports Shirt" = "Красная спортивная футболка",
		"Blue Sports Shirt" = "Синяя спортивная футболка",
		"Red Jersey" = "Красное спортивное джерси",
		"Blue Jersey" = "Синее спортивное джерси",
		"Female Crop-Top" = "Женский кроп-топ",
		"White Crop-Top" = "Белый кроп-топ",
		"Mid Tank-Top" = "Укороченная майка",
		"Colorized Tank-Top" = "Майка",
		"Full Black Tank-Top" = "Чёрная майка",
		"Fire Tank-Top" = "Майка с пламенем",
		"Striped Tank-Top" = "Полосатая майка",
		"Normal White" = "Обычные белые носки",
		"Normal Black" = "Обычные чёрные носки",
		"Short White" = "Короткие белые носки",
		"Short Black" = "Короткие чёрные носки",
		"Knee-high White" = "Белые гольфы",
		"Knee-high Black" = "Чёрные гольфы",
		"Knee-high Thin" = "Тонкие гольфы",
		"Normal Striped" = "Полосатые носки",
		"Knee-high Striped" = "Полосатые гольфы",
		"Knee-high Rainbow" = "Радужные гольфы",
		"Thigh-high White" = "Белые чулки",
		"Thigh-high Black" = "Чёрные чулки",
		"Thigh-high Thin" = "Тонкие чулки",
		"Thigh-high Striped" = "Полосатые чулки",
		"Thigh-high Rainbow" = "Радужные чулки",
		"Pantyhose" = "Колготки",
		"Black Fishnet" = "Чёрные колготки в сеточку",
	)
	return style_names[style_name] || style_name

/datum/tgui_list_input/dresser
	modal_type = "DresserPicker"
	/// Display-only options. The parent items_map retains the validated style IDs.
	var/list/options
	/// Current style IDs per category.
	var/list/equipped

/datum/tgui_list_input/dresser/Destroy(force)
	options = null
	equipped = null
	return ..()

/datum/tgui_list_input/dresser/ui_static_data(mob/user)
	. = ..()
	.["options"] = options
	.["equipped"] = equipped

/obj/structure/dresser/crowbar_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 0))
		return
	TOOL_ATTEMPT_DISMANTLE_MESSAGE
	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
	if(I.use_tool(src, user, 5 SECONDS * construction_mod, volume = I.tool_volume))
		TOOL_DISMANTLE_SUCCESS_MESSAGE
		deconstruct(disassembled = TRUE)

/obj/structure/dresser/wrench_act(mob/user, obj/item/I)
	. = TRUE
	default_unfasten_wrench(user, I, time = 20)

/obj/structure/dresser/deconstruct(disassembled = FALSE)
	var/mat_drop = 15
	if(disassembled)
		mat_drop = 30
	new /obj/item/stack/sheet/wood(drop_location(), mat_drop)
	..()
