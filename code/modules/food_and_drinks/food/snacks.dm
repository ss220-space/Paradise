#define MAX_WEIGHT_CLASS WEIGHT_CLASS_SMALL
//Food items that are eaten normally and don't leave anything behind.
/obj/item/reagent_containers/food/snacks
	name = "snack"
	desc = "Выглядит аппетитно."
	icon = 'icons/obj/food/food.dmi'
	icon_state = null
	var/bitecount = 0
	var/trash = null
	var/slice_path
	var/slices_num
	var/eatverb
	var/wrapped = 0
	var/dried_type = null
	var/dry = 0
	var/cooktype
	var/cooked_type = null  //for microwave cooking. path of the resulting item after microwaving
	var/total_w_class = 0 //for the total weight an item of food can carry
	var/list/tastes  // for example list("crisps" = 2, "sodiumchloride" = 1)
	var/opened = TRUE // FALSE if it needed to be opened first

/obj/item/reagent_containers/food/snacks/add_initial_reagents()
	if(tastes)
		tastes = string_assoc_list(tastes)
	if(tastes && length(tastes))
		if(list_reagents)
			for(var/rid in list_reagents)
				var/amount = list_reagents[rid]
				if(rid == /datum/reagent/consumable/nutriment || rid == /datum/reagent/consumable/nutriment/vitamin || rid == /datum/reagent/consumable/nutriment/protein || rid == /datum/reagent/consumable/nutriment/plantmatter)
					reagents.add_reagent(rid, amount, tastes.Copy())
				else
					reagents.add_reagent(rid, amount)
	else
		..()

/obj/item/reagent_containers/food/snacks/update_icon_state()
	if(!opened)
		icon_state = "[initial(icon_state)]-closed"
	else
		icon_state = "[initial(icon_state)]"

//Placeholder for effect that trigger on eating that aren't tied to reagents.
/obj/item/reagent_containers/food/snacks/proc/On_Consume(mob/M, mob/user)
	if(!user)
		return
	if(reagents && !reagents.total_volume)
		if(M == user)
			to_chat(user, span_notice("Вы доели [declent_ru(ACCUSATIVE)]."))
		user.visible_message(span_notice("[M] доел[GEND_A_O_I(M)] [declent_ru(ACCUSATIVE)]."))
		user.drop_item_ground(src)	//so icons update :[
		Post_Consume(M)
		var/obj/item/trash_item = generate_trash(user)
		user.put_in_hands(trash_item)
		qdel(src)
	return

/obj/item/reagent_containers/food/snacks/proc/Post_Consume(mob/living/M)
	return

/obj/item/reagent_containers/food/snacks/attack_self(mob/user)
	if(!opened)
		opened = TRUE
		to_chat(user, span_notice("Вы открываете [declent_ru(ACCUSATIVE)]."))
		update_icon(UPDATE_ICON_STATE)
	else
		return ..()

/obj/item/reagent_containers/food/snacks/attack(mob/living/carbon/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!iscarbon(target) || (user.a_intent == INTENT_HARM && force))
		return ..()

	. = ATTACK_CHAIN_PROCEED

	if(!opened)
		to_chat(user, span_warning("Сначала откройте [declent_ru(ACCUSATIVE)]!"))
		return .

	if(reagents && !reagents.total_volume)	//Shouldn't be needed but it checks to see if it has anything left in it.
		to_chat(user, span_warning("Здесь больше нечего есть!"))
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(!get_location_accessible(target, BODY_ZONE_PRECISE_MOUTH))
		if(target == user)
			to_chat(user, span_warning("Ваш рот закрыт."))
		else
			to_chat(user, span_warning("Рот [target.declent_ru(GENITIVE)] закрыт."))
		return .

	if(!target.eat(src, user))
		return .

	. |= ATTACK_CHAIN_SUCCESS
	bitecount++
	On_Consume(target, user)

/obj/item/reagent_containers/food/snacks/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	return

/obj/item/reagent_containers/food/snacks/examine(mob/user)
	. = ..()
	if(in_range(user, src))
		if(bitecount > 0)
			if(bitecount==1)
				. += span_notice("Кто-то уже откусил кусочек!")
			else if(bitecount<=3)
				. += span_notice("Следов укусов: [bitecount].")
			else
				. += span_notice("Заметны многочисленные следы укусов!")

/obj/item/reagent_containers/food/snacks/attackby(obj/item/I, mob/user, params)
	if(is_pen(I))
		rename_interactive(user, I, use_prefix = FALSE, prompt = "Как назвать это блюдо?")
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(isstorage(I))
		return ..()

	if(istype(I, /obj/item/kitchen/utensil))
		var/obj/item/kitchen/utensil/utensil = I
		if(length(utensil.contents) >= utensil.max_contents)
			to_chat(user, span_warning("На [utensil.declent_ru(PREPOSITIONAL)] уже нет места."))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] набира[PLUR_ET_YUT(user)] немного [declent_ru(GENITIVE)] на [utensil.declent_ru(ACCUSATIVE)]."),
			span_notice("Вы набираете немного [declent_ru(GENITIVE)] на [utensil.declent_ru(ACCUSATIVE)]."),
		)
		bitecount++
		var/obj/item/reagent_containers/food/snacks/collected = new type(utensil)
		collected.name = name
		collected.ru_names = ru_names?.Copy()
		collected.gender = gender
		collected.reagents.remove_any(collected.reagents.total_volume)
		collected.trash = null
		utensil.update_icon(UPDATE_OVERLAYS)
		if(reagents.total_volume > bitesize)
			reagents.trans_to(collected, bitesize)
			return ATTACK_CHAIN_PROCEED_SUCCESS
		reagents.trans_to(collected, reagents.total_volume)
		generate_trash(drop_location())
		if(loc == user)
			user.temporarily_remove_item_from_inventory(src, force = TRUE)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/reagent_containers/food/snacks/proc/generate_trash(atom/location)
	if(trash)
		if(ispath(trash, /obj/item))
			. = new trash(location)
			trash = null
			return
		else if(isitem(trash))
			var/obj/item/trash_item = trash
			trash_item.forceMove(location)
			. = trash
			trash = null
			return

/obj/item/reagent_containers/food/snacks/Destroy()
	if(contents)
		for(var/atom/movable/something in contents)
			something.loc = get_turf(src)
	return ..()

/obj/item/reagent_containers/food/snacks/attack_animal(mob/target_mob)
	if(isdog(target_mob))
		var/mob/living/simple_animal/pet/dog/dog = target_mob
		dog.changeNext_move(CLICK_CD_MELEE)
		if(world.time < (dog.last_eaten + 300))
			to_chat(dog, span_notice("Вы слишком сыты, чтобы съесть [declent_ru(ACCUSATIVE)]."))
			return
		if(bitecount >= 4)
			dog.visible_message("[dog] [pick("довольно отрыгивает", "лает, требуя добавки", "дважды гавкает", "смотрит туда, где только что лежала еда")].",span_notice("Вы проглатываете последний кусочек."))
			playsound(loc,'sound/items/eatfood.ogg', rand(10,50), TRUE)
			dog.adjustHealth(-10)
			dog.last_eaten = world.time
			dog.taste(reagents)
			qdel(src)
			return
		dog.visible_message("[dog] откусывает кусочек [declent_ru(GENITIVE)].",span_notice("Вы откусываете немного [declent_ru(GENITIVE)]."))
		playsound(loc,'sound/items/eatfood.ogg', rand(10,50), TRUE)
		bitecount++
		dog.last_eaten = world.time
		dog.taste(reagents)
		return

	if(!ismouse(target_mob))
		return ..()

	var/mob/living/simple_animal/mouse/mouse = target_mob
	to_chat(mouse, span_notice("Вы грызёте [declent_ru(ACCUSATIVE)]."))
	if(prob(50))
		mouse.visible_message("[mouse] грызёт [declent_ru(ACCUSATIVE)].", "")
	mouse.adjustHealth(-2)
	mouse.taste(reagents)

/obj/item/reagent_containers/food/snacks/sliceable/examine(mob/user)
	. = ..()
	. += span_notice("<b>Alt+ЛКМ</b>: спрятать внутри небольшой предмет.")

/obj/item/reagent_containers/food/snacks/sliceable/click_alt(mob/living/user)
	var/obj/item/I = user.get_active_hand()
	if(!I)
		return NONE
	if(I.w_class > WEIGHT_CLASS_SMALL)
		to_chat(user, span_warning("В [declent_ru(PREPOSITIONAL)] не хватает места для [I.declent_ru(GENITIVE)]!"))
		return CLICK_ACTION_BLOCKING
	var/newweight = GetTotalContentsWeight() + I.GetTotalContentsWeight() + I.w_class
	if(newweight > MAX_WEIGHT_CLASS)
		// Nope, no bluespace slice food
		to_chat(user, span_warning("В [declent_ru(PREPOSITIONAL)] не хватает места для [I.declent_ru(GENITIVE)]!"))
		return CLICK_ACTION_BLOCKING
	if(!user.drop_transfer_item_to_loc(I, src))
		to_chat(user, span_warning("Не удалось спрятать [I.declent_ru(ACCUSATIVE)] внутри."))
		return CLICK_ACTION_BLOCKING
	to_chat(user, span_warning("Вы прячете [I.declent_ru(ACCUSATIVE)] внутри."))
	total_w_class += I.w_class
	add_fingerprint(user)
	return CLICK_ACTION_SUCCESS

/obj/item/reagent_containers/food/snacks/sliceable/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !I.sharp || (slices_num <= 0 || !slices_num) || !slice_path)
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
	var/slices_lost = 0
	if(istype(I, /obj/item/kitchen/knife) || istype(I, /obj/item/scalpel))
		user.visible_message(
			span_notice("[user] нареза[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] с помощью [I.declent_ru(GENITIVE)]."),
			span_notice("Вы нарезали [declent_ru(ACCUSATIVE)]."),
		)
	else
		slices_lost = rand(1, min(1, round(slices_num / 2)))
		user.visible_message(
			span_notice("[user] неровно реж[PLUR_ET_UT(user)] [declent_ru(ACCUSATIVE)] с помощью [I.declent_ru(GENITIVE)]."),
			span_notice("Вы кое-как нарезали [declent_ru(ACCUSATIVE)]."),
		)
	var/reagents_per_slice = reagents.total_volume / slices_num
	for(var/i = 1 to (slices_num - slices_lost))
		var/obj/slice = new slice_path(loc)
		reagents.trans_to(slice, reagents_per_slice)
		slice.scatter_atom()
	qdel(src)

////////////////////////////////////////////////////////////////////////////////
/// FOOD END
////////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////
////////////////////////////////////////////Snacks
//////////////////////////////////////////////////
//Items in the "Snacks" subcategory are food items that people actually eat. The key points are that they are created
//	already filled with reagents and are destroyed when empty. Additionally, they make a "munching" noise when eaten.

//Notes by Darem: Food in the "snacks" subtype can hold a maximum of 50 units Generally speaking, you don't want to go over 40
//	total for the item because you want to leave space for extra condiments. If you want effect besides healing, add a reagent for
//	it. Try to stick to existing reagents when possible (so if you want a stronger healing effect, just use Tricordrazine). On use
//	effect (such as the old officer eating a donut code) requires a unique reagent (unless you can figure out a better way).

//The nutriment reagent and bitesize variable replace the old heal_amt and amount variables. Each unit of nutriment is equal to
//	2 of the old heal_amt variable. Bitesize is the rate at which the reagents are consumed. So if you have 6 nutriment and a
//	bitesize of 2, then it'll take 3 bites to eat. Unlike the old system, the contained reagents are evenly spread among all
//	the bites. No more contained reagents = no more bites.

//Here is an example of the new formatting for anyone who wants to add more food items.
///obj/item/reagent_containers/food/snacks/xenoburger			//Identification path for the object.
//	name = "Xenoburger"													//Name that displays in the UI.
//	desc = "Smells caustic. Tastes like heresy."						//Duh
//	icon_state = "xburger"												//Refers to an icon in food/food.dmi
//	New()																//Don't mess with this.
//		..()															//Same here.
//		reagents.add_reagent(/datum/reagent/xenomicrobes, 10)						//This is what is in the food item. you may copy/paste
//		reagents.add_reagent(/datum/reagent/consumable/nutriment, 2)							//	this line of code for all the contents.
//		bitesize = 3													//This is the amount each bite consumes.

/obj/item/reagent_containers/food/snacks/badrecipe
	name = "burned mess"
	desc = "За такое впору лишить повара должности."
	icon_state = "badrecipe"
	filling_color = "#211F02"
	list_reagents = list(/datum/reagent/questionmark = 30)

/obj/item/reagent_containers/food/snacks/badrecipe/get_ru_names()
	return alist(
		NOMINATIVE = "подгоревшее месиво",
		GENITIVE = "подгоревшего месива",
		DATIVE = "подгоревшему месиву",
		ACCUSATIVE = "подгоревшее месиво",
		INSTRUMENTAL = "подгоревшим месивом",
		PREPOSITIONAL = "подгоревшем месиве",
	)

/obj/item/reagent_containers/food/snacks/badrecipe/Initialize(mapload)
	. = ..()
	// it's burned! it should start off being classed as any cooktype that burns
	LAZYSET(cooktype, "grilled", TRUE)
	LAZYSET(cooktype, "deep fried", TRUE)

// MISC

/obj/item/reagent_containers/food/snacks/cereal
	name = "box of cereal"
	gender = FEMALE
	desc = "Коробка готовых хлопьев."
	icon_state = "cereal_box"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)

/obj/item/reagent_containers/food/snacks/cereal/get_ru_names()
	return alist(
		NOMINATIVE = "коробка хлопьев",
		GENITIVE = "коробки хлопьев",
		DATIVE = "коробке хлопьев",
		ACCUSATIVE = "коробку хлопьев",
		INSTRUMENTAL = "коробкой хлопьев",
		PREPOSITIONAL = "коробке хлопьев",
	)

/obj/item/reagent_containers/food/snacks/deepfryholder
	name = "Deep Fried Foods Holder Obj"
	desc = "If you can see this description the code for the deep fryer fucked up."
	icon_state = "deepfried_holder_icon"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	foodtype = FRIED | JUNKFOOD | GROSS

#undef MAX_WEIGHT_CLASS
