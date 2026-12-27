#define CONSUME_AMOUNT 10

// MARK: Condiment container
/obj/item/reagent_containers/condiment
	name = "condiment container"
	gender = FEMALE
	desc = "Бутылка для приправ."
	icon = 'icons/obj/food/containers.dmi'
	icon_state = "emptycondiment"
	container_type = OPENCONTAINER
	possible_transfer_amounts = list(1, 5, 10, 15, 20, 25, 30, 50)
	/// Reagent type to icon state, English name, description, and (for bottles) Russian name suffix.
	var/list/possible_states = list(
		/datum/reagent/consumable/ketchup = list("ketchup", "ketchup bottle", "Сразу чувствуешь себя немножко американцем.", " с кетчупом"),
		/datum/reagent/consumable/capsaicin = list("hotsauce", "hotsauce bottle", "От одного запаха уже горит желудок.", " с острым соусом"),
		/datum/reagent/consumable/enzyme = list("enzyme", "universal enzyme bottle", "Универсальная добавка для самых разных блюд.", " с универсальным ферментом"),
		/datum/reagent/consumable/soysauce = list("soysauce", "soy sauce bottle", "Солёный соус из соевых бобов.", " с соевым соусом"),
		/datum/reagent/consumable/frostoil = list("coldsauce", "coldsauce bottle", "От него немеет язык.", " с ледяным соусом"),
		/datum/reagent/consumable/sodiumchloride = list("saltshakersmall", "salt shaker", "Соль. Вероятно, из космического океана.", " с солью"),
		/datum/reagent/consumable/blackpepper = list("peppermillsmall", "pepper mill", "Щепотка для аромата. Чуть больше — и все вокруг чихают.", " с перцем"),
		/datum/reagent/consumable/cornoil = list("oliveoil", "corn oil bottle", "Ароматное кулинарное масло из кукурузы.", " с кукурузным маслом"),
		/datum/reagent/consumable/cornoil/oliveoil = list("oliveoil", "olive oil bottle", "Ароматное кулинарное масло из оливок.", " с оливковым маслом"),
		/datum/reagent/consumable/sugar = list("emptycondiment", "sugar bottle", "Сладкий космический сахар!", " с сахаром")
	)
	var/originalname = "condiment" //Can't use initial(name) for this. This stores the name set by condimasters.

/obj/item/reagent_containers/condiment/get_ru_names()
	return get_bottle_names()

/// Returns the six case forms of a condiment bottle with its current contents label.
/obj/item/reagent_containers/condiment/proc/get_bottle_names(suffix = "")
	return alist(
		NOMINATIVE = "бутылка[suffix]",
		GENITIVE = "бутылки[suffix]",
		DATIVE = "бутылке[suffix]",
		ACCUSATIVE = "бутылку[suffix]",
		INSTRUMENTAL = "бутылкой[suffix]",
		PREPOSITIONAL = "бутылке[suffix]",
	)

/obj/item/reagent_containers/condiment/proc/try_eat(atom/target, mob/living/user)
	if(!can_consume(target, user))
		return ITEM_INTERACT_BLOCKING

	user.changeNext_move(CLICK_CD_MELEE)
	if(target == user)
		user.visible_message(
			span_notice("[user] глота[PLUR_ET_YUT(user)] содержимое [declent_ru(GENITIVE)]."),
			span_notice("Вы глотаете содержимое [declent_ru(GENITIVE)]."),
		)
	else
		target.visible_message(
			span_danger("[user] пыта[PLUR_ET_YUT(user)]ся скормить [target.declent_ru(ACCUSATIVE)] содержимое [declent_ru(GENITIVE)]!"),
			span_userdanger("[user] пыта[PLUR_ET_YUT(user)]ся скормить вам содержимое [declent_ru(GENITIVE)]!"),
		)
		if(!do_after(user, 3 SECONDS, target, DA_IGNORE_USER_LOC_CHANGE))
			return ITEM_INTERACT_BLOCKING
		if(!reagents || !reagents.total_volume)
			return ITEM_INTERACT_BLOCKING // The condiment might be empty after the delay.
		target.visible_message(
			span_danger("[user] скормил[GEND_A_O_I(user)] [target.declent_ru(ACCUSATIVE)] содержимое [declent_ru(GENITIVE)]!"),
			span_userdanger("[user] скормил[GEND_A_O_I(user)] вам содержимое [declent_ru(GENITIVE)]!"),
		)
	reagents.trans_to(target, CONSUME_AMOUNT)
	reagents.reaction(target, REAGENT_INGEST)
	playsound(target, 'sound/items/drink.ogg', rand(10, 50), TRUE)
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/condiment/attack_self(mob/user)
	interact_with_atom(user, user, null)

/obj/item/reagent_containers/condiment/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	. = ..()

	if(. & ITEM_INTERACT_ANY_BLOCKER)
		return .
	if(!is_open_container())
		return NONE

	if(target.is_refillable()) //Something like a glass or a food item. Player probably wants to transfer TO it.
		return try_refill(target, user)

	if(isliving(target)) // Eating directly from the ketchup packet
		return try_eat(target, user)

	return NONE

/obj/item/reagent_containers/condiment/interact_with_atom_secondary(atom/target, mob/living/user, list/modifiers)
	. = ..()
	if(. & ITEM_INTERACT_ANY_BLOCKER)
		return .
	if(!is_open_container())
		return NONE

	if(target.is_drainable()) //A dispenser. Transfer FROM it TO us.
		return try_drain(target, user)

	return NONE

/obj/item/reagent_containers/condiment/on_reagent_change()
	if(!length(possible_states))
		return
	if(length(reagents.reagent_list) > 0)
		var/main_reagent = reagents.get_master_reagent_id()
		if(main_reagent in possible_states)
			var/list/temp_list = possible_states[main_reagent]
			icon_state = temp_list[1]
			name = temp_list[2]
			ru_names = get_bottle_names(temp_list[4])
			desc = temp_list[3]

		else
			name = "[originalname] bottle"
			ru_names = get_bottle_names(originalname == initial(originalname) ? " со смесью приправ" : " ([originalname])")
			main_reagent = reagents.get_master_reagent_name()
			if(reagents.reagent_list.len==1)
				desc = "Похоже, внутри [lowertext(main_reagent)], но вы не уверены."
			else
				desc = "Смесь разных приправ. Среди них — [lowertext(main_reagent)]."
			icon_state = "mixedcondiments"
	else
		icon_state = "emptycondiment"
		name = "condiment bottle"
		ru_names = get_bottle_names()
		desc = "Пустая бутылка для приправ."

// MARK: Container types
/obj/item/reagent_containers/condiment/enzyme
	name = "universal enzyme"
	desc = "Фермент для приготовления самых разных блюд."
	icon_state = "enzyme"
	list_reagents = list(/datum/reagent/consumable/enzyme = 50)

/obj/item/reagent_containers/condiment/enzyme/get_ru_names()
	return get_bottle_names(" с универсальным ферментом")

/obj/item/reagent_containers/condiment/sugar
	name = "sugar bottle"
	desc = "Сладкий космический сахар!"
	list_reagents = list(/datum/reagent/consumable/sugar = 50)

/obj/item/reagent_containers/condiment/sugar/get_ru_names()
	return get_bottle_names(" с сахаром")

/obj/item/reagent_containers/condiment/saltshaker		//Seperate from above since it's a small shaker rather then
	name = "salt shaker"											//	a large one.
	desc = "Соль. Вероятно, из космического океана."
	icon_state = "saltshakersmall"
	possible_transfer_amounts = list(1, 5, 20) //for clown turning the lid off
	amount_per_transfer_from_this = 1
	volume = 20
	list_reagents = list(/datum/reagent/consumable/sodiumchloride = 20)
	possible_states = list()

/obj/item/reagent_containers/condiment/saltshaker/get_ru_names()
	return alist(
		NOMINATIVE = "солонка",
		GENITIVE = "солонки",
		DATIVE = "солонке",
		ACCUSATIVE = "солонку",
		INSTRUMENTAL = "солонкой",
		PREPOSITIONAL = "солонке",
	)

/obj/item/reagent_containers/condiment/saltshaker/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] меня[PLUR_ET_YUT(user)]ся обликом с солонкой! Похоже, это попытка самоубийства."))
	var/newname = "[name]"
	name = "[user.name]"
	ru_names = alist()
	user.name = newname
	user.real_name = newname
	desc = "Соль. Вероятно, из почивших членов экипажа."
	return BRUTELOSS

/obj/item/reagent_containers/condiment/peppermill
	name = "pepper mill"
	desc = "Свежемолотый перец придаёт блюдам аромат, а стоящим рядом — повод чихнуть."
	icon_state = "peppermillsmall"
	possible_transfer_amounts = list(1, 5, 20) //for clown turning the lid off
	amount_per_transfer_from_this = 1
	volume = 20
	list_reagents = list(/datum/reagent/consumable/blackpepper = 20)
	possible_states = list()

/obj/item/reagent_containers/condiment/peppermill/get_ru_names()
	return alist(
		NOMINATIVE = "мельница для перца",
		GENITIVE = "мельницы для перца",
		DATIVE = "мельнице для перца",
		ACCUSATIVE = "мельницу для перца",
		INSTRUMENTAL = "мельницей для перца",
		PREPOSITIONAL = "мельнице для перца",
	)

/obj/item/reagent_containers/condiment/milk
	name = "space milk"
	gender = MALE
	desc = "Белое питательное молоко в картонной упаковке."
	icon_state = "milk"
	item_state = "carton"
	list_reagents = list(/datum/reagent/consumable/drink/milk = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/milk/get_ru_names()
	return alist(
		NOMINATIVE = "пакет молока",
		GENITIVE = "пакета молока",
		DATIVE = "пакету молока",
		ACCUSATIVE = "пакет молока",
		INSTRUMENTAL = "пакетом молока",
		PREPOSITIONAL = "пакете молока",
	)

/obj/item/reagent_containers/condiment/flour
	name = "flour sack"
	gender = MALE
	desc = "Большой мешок муки. Как раз для выпечки."
	icon_state = "flour"
	item_state = "flour"
	list_reagents = list(/datum/reagent/consumable/flour = 30)
	possible_states = list()

/obj/item/reagent_containers/condiment/flour/get_ru_names()
	return alist(
		NOMINATIVE = "мешок муки",
		GENITIVE = "мешка муки",
		DATIVE = "мешку муки",
		ACCUSATIVE = "мешок муки",
		INSTRUMENTAL = "мешком муки",
		PREPOSITIONAL = "мешке муки",
	)

/obj/item/reagent_containers/condiment/soymilk
	name = "soy milk"
	gender = MALE
	desc = "Белое питательное молоко из соевых бобов."
	icon_state = "soymilk"
	item_state = "carton"
	list_reagents = list(/datum/reagent/consumable/drink/milk/soymilk = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/soymilk/get_ru_names()
	return alist(
		NOMINATIVE = "пакет соевого молока",
		GENITIVE = "пакета соевого молока",
		DATIVE = "пакету соевого молока",
		ACCUSATIVE = "пакет соевого молока",
		INSTRUMENTAL = "пакетом соевого молока",
		PREPOSITIONAL = "пакете соевого молока",
	)

/obj/item/reagent_containers/condiment/rice
	name = "rice sack"
	gender = MALE
	desc = "Большой мешок риса. Хватит на целую кастрюлю плова."
	icon_state = "rice"
	item_state = "flour"
	list_reagents = list(/datum/reagent/consumable/rice = 30)
	possible_states = list()

/obj/item/reagent_containers/condiment/rice/get_ru_names()
	return alist(
		NOMINATIVE = "мешок риса",
		GENITIVE = "мешка риса",
		DATIVE = "мешку риса",
		ACCUSATIVE = "мешок риса",
		INSTRUMENTAL = "мешком риса",
		PREPOSITIONAL = "мешке риса",
	)

/obj/item/reagent_containers/condiment/soysauce
	name = "soy sauce"
	gender = MALE
	desc = "Солёный соус из соевых бобов."
	icon_state = "soysauce"
	list_reagents = list(/datum/reagent/consumable/soysauce = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/soysauce/get_ru_names()
	return alist(
		NOMINATIVE = "соевый соус",
		GENITIVE = "соевого соуса",
		DATIVE = "соевому соусу",
		ACCUSATIVE = "соевый соус",
		INSTRUMENTAL = "соевым соусом",
		PREPOSITIONAL = "соевом соусе",
	)

/obj/item/reagent_containers/condiment/syndisauce
	name = "Chef Excellence's Special Sauce"
	desc = "Этот ароматный соус, приготовленный из мухоморов, просто восхитителен! Смерть никогда не была такой приятной на вкус."
	list_reagents = list(/datum/reagent/amanitin = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/syndisauce/get_ru_names()
	return alist(
		NOMINATIVE = "элитарный соус шефа",
		GENITIVE = "элитарного соуса шефа",
		DATIVE = "элитарному соусу шефа",
		ACCUSATIVE = "элитарный соус шефа",
		INSTRUMENTAL = "элитарным соусом шефа",
		PREPOSITIONAL = "элитарном соусе шефа",
	)

//Tomato sauce
/obj/item/reagent_containers/condiment/tomatosauce
	name = "tomato sauce"
	gender = MALE
	desc = "Томаты, немного специй и ничего лишнего."
	icon_state = "tomatosauce"
	list_reagents = list(/datum/reagent/consumable/tomatosauce = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/tomatosauce/get_ru_names()
	return alist(
		NOMINATIVE = "томатный соус",
		GENITIVE = "томатного соуса",
		DATIVE = "томатному соусу",
		ACCUSATIVE = "томатный соус",
		INSTRUMENTAL = "томатным соусом",
		PREPOSITIONAL = "томатном соусе",
	)

//Diablo sauce
/obj/item/reagent_containers/condiment/diablosauce
	name = "diablo sauce"
	gender = MALE
	desc = "Огненно-острый соус. Его рецепт почти не изменился с незапамятных времён."
	icon_state = "diablosauce"
	list_reagents = list(/datum/reagent/consumable/diablosauce = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/diablosauce/get_ru_names()
	return alist(
		NOMINATIVE = "соус \"Диабло\"",
		GENITIVE = "соуса \"Диабло\"",
		DATIVE = "соусу \"Диабло\"",
		ACCUSATIVE = "соус \"Диабло\"",
		INSTRUMENTAL = "соусом \"Диабло\"",
		PREPOSITIONAL = "соусе \"Диабло\"",
	)

//Cheese sauce
/obj/item/reagent_containers/condiment/cheesesauce
	name = "cheese sauce"
	gender = MALE
	desc = "Сыр, сливки и молоко. Более белковый соус трудно придумать."
	icon_state = "cheesesauce"
	list_reagents = list(/datum/reagent/consumable/cheesesauce = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/cheesesauce/get_ru_names()
	return alist(
		NOMINATIVE = "сырный соус",
		GENITIVE = "сырного соуса",
		DATIVE = "сырному соусу",
		ACCUSATIVE = "сырный соус",
		INSTRUMENTAL = "сырным соусом",
		PREPOSITIONAL = "сырном соусе",
	)

//Mushroom sauce
/obj/item/reagent_containers/condiment/mushroomsauce
	name = "mushroom sauce"
	gender = MALE
	desc = "Сливочный соус с сильным грибным ароматом."
	icon_state = "mushroomsauce"
	list_reagents = list(/datum/reagent/consumable/mushroomsauce = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/mushroomsauce/get_ru_names()
	return alist(
		NOMINATIVE = "грибной соус",
		GENITIVE = "грибного соуса",
		DATIVE = "грибному соусу",
		ACCUSATIVE = "грибной соус",
		INSTRUMENTAL = "грибным соусом",
		PREPOSITIONAL = "грибном соусе",
	)

//Garlic sauce
/obj/item/reagent_containers/condiment/garlicsauce
	name = "garlic sauce"
	gender = MALE
	desc = "Резкий запах чеснока пробивает нос. Некоторые коллеги при виде вас зашипят и уйдут."
	icon_state = "garlicsauce"
	list_reagents = list(/datum/reagent/consumable/garlicsauce = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/garlicsauce/get_ru_names()
	return alist(
		NOMINATIVE = "чесночный соус",
		GENITIVE = "чесночного соуса",
		DATIVE = "чесночному соусу",
		ACCUSATIVE = "чесночный соус",
		INSTRUMENTAL = "чесночным соусом",
		PREPOSITIONAL = "чесночном соусе",
	)

//Custard
/obj/item/reagent_containers/condiment/custard
	name = "Custard"
	gender = MALE
	desc = "Нежный сладкий крем для выпечки и десертов."
	icon_state = "custard"
	list_reagents = list(/datum/reagent/consumable/custard = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/custard/get_ru_names()
	return alist(
		NOMINATIVE = "заварной крем",
		GENITIVE = "заварного крема",
		DATIVE = "заварному крему",
		ACCUSATIVE = "заварной крем",
		INSTRUMENTAL = "заварным кремом",
		PREPOSITIONAL = "заварном креме",
	)

//Herbs
/obj/item/reagent_containers/condiment/herbs
	name = "Herbs mix"
	desc = "Смесь ароматных трав. Отлично подойдёт для пиццы."
	icon_state = "herbs"
	list_reagents = list(/datum/reagent/consumable/herbs = 50)
	possible_states = list()

/obj/item/reagent_containers/condiment/herbs/get_ru_names()
	return alist(
		NOMINATIVE = "смесь пряных трав",
		GENITIVE = "смеси пряных трав",
		DATIVE = "смеси пряных трав",
		ACCUSATIVE = "смесь пряных трав",
		INSTRUMENTAL = "смесью пряных трав",
		PREPOSITIONAL = "смеси пряных трав",
	)

// MARK: Condiment pack
/obj/item/reagent_containers/condiment/pack
	name = "condiment pack"
	gender = MALE
	desc = "Маленький пластиковый пакетик с приправой."
	icon_state = "condi_empty"
	volume = 10
	amount_per_transfer_from_this = 10
	possible_transfer_amounts = list(10)
	possible_states = list(
		/datum/reagent/consumable/ketchup = list("condi_ketchup", "Ketchup", "Сразу чувствуешь себя немножко американцем."),
		/datum/reagent/consumable/capsaicin = list("condi_hotsauce", "Hotsauce", "От одного запаха уже горит желудок."),
		/datum/reagent/consumable/soysauce = list("condi_soysauce", "Soy Sauce", "Солёный соус из соевых бобов."),
		/datum/reagent/consumable/frostoil = list("condi_frostoil", "Coldsauce", "От него немеет язык."),
		/datum/reagent/consumable/sodiumchloride = list("condi_salt", "Salt Shaker", "Соль. Вероятно, из космического океана."),
		/datum/reagent/consumable/blackpepper = list("condi_pepper", "Pepper Mill", "Щепотка для аромата. Чуть больше — и все вокруг чихают."),
		/datum/reagent/consumable/cornoil = list("condi_cornoil", "Corn Oil", "Ароматное кулинарное масло из кукурузы."),
		/datum/reagent/consumable/cornoil/oliveoil = list("condi_oliveoil", "Olive Oil", "Ароматное кулинарное масло из оливок."),
		/datum/reagent/consumable/sugar = list("condi_sugar", "Sugar", "Сладкий космический сахар!"),
		/datum/reagent/consumable/aspartame = list("condi_aspartame", "Aspartame", "Слаще сахара и ни одной лишней калории."),
		/datum/reagent/consumable/drink/milk/cream = list("condi_creamer", "Creamer", "Лучше не задумываться, из чего делают эти сливки."),
		/datum/reagent/consumable/chocolate_sprinkle = list("condi_chocolate", "Chocolate sprinkle", "А разве сахара и так было мало?"),
	)

/obj/item/reagent_containers/condiment/pack/get_ru_names()
	return alist(
		NOMINATIVE = "пакетик приправы",
		GENITIVE = "пакетика приправы",
		DATIVE = "пакетику приправы",
		ACCUSATIVE = "пакетик приправы",
		INSTRUMENTAL = "пакетиком приправы",
		PREPOSITIONAL = "пакетике приправы",
	)

/// Keep the generated names of condiment packets made by the ChemMaster.
/obj/item/reagent_containers/condiment/pack/get_ru_names_cached()
	if(chem_master_made)
		return null
	return ..()

/obj/item/reagent_containers/condiment/pack/try_eat(atom/target, mob/living/user)
	return NONE

/obj/item/reagent_containers/condiment/pack/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	//You can tear the bag open above food to put the condiments on it, obviously.
	if(target.is_refillable() || istype(target, /obj/item/reagent_containers/food))
		if(!reagents.total_volume)
			to_chat(user, span_warning("Вы разрываете [declent_ru(ACCUSATIVE)], но внутри ничего нет!"))
			qdel(src)
			return
		if(target.reagents.total_volume >= target.reagents.maximum_volume)
			to_chat(user, span_warning("Вы разрываете [declent_ru(ACCUSATIVE)], но на [target.declent_ru(PREPOSITIONAL)] нет места!")) //Not sure if food can ever be full, but better safe than sorry.
			qdel(src)
			return
		to_chat(user, span_notice("Вы разрываете [declent_ru(ACCUSATIVE)] над [target.declent_ru(INSTRUMENTAL)], высыпая содержимое."))
		reagents.trans_to(target, amount_per_transfer_from_this)
		qdel(src)
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/item/reagent_containers/condiment/pack/update_desc(updates = ALL)
	. = ..()
	if(length(reagents.reagent_list))
		var/main_reagent = reagents.get_master_reagent_id()
		if(main_reagent in possible_states)
			var/list/temp_list = possible_states[main_reagent]
			desc = temp_list[3]
		else
			desc = "Маленький пакетик с приправой. На этикетке написано: [chem_master_made ? name : declent_ru(NOMINATIVE)]."
	else
		desc = "Пустой пакетик от приправы."

/obj/item/reagent_containers/condiment/pack/update_icon_state()
	. = ..()
	if(length(reagents.reagent_list))
		var/main_reagent = reagents.get_master_reagent_id()
		if(main_reagent in possible_states)
			var/list/temp_list = possible_states[main_reagent]
			icon_state = temp_list[1]
		else
			icon_state = "condi_mixed"
	else
		icon_state = "condi_empty"

/obj/item/reagent_containers/condiment/pack/on_reagent_change()
	update_appearance(UPDATE_DESC|UPDATE_ICON_STATE)

// MARK: Pack types
/obj/item/reagent_containers/condiment/pack/ketchup
	name = "ketchup pack"
	originalname = "ketchup"
	list_reagents = list(/datum/reagent/consumable/ketchup = 10)

/obj/item/reagent_containers/condiment/pack/ketchup/get_ru_names()
	return alist(
		NOMINATIVE = "пакетик кетчупа",
		GENITIVE = "пакетика кетчупа",
		DATIVE = "пакетику кетчупа",
		ACCUSATIVE = "пакетик кетчупа",
		INSTRUMENTAL = "пакетиком кетчупа",
		PREPOSITIONAL = "пакетике кетчупа"
	)

/obj/item/reagent_containers/condiment/pack/hotsauce
	name = "hotsauce pack"
	originalname = "hotsauce"
	list_reagents = list(/datum/reagent/consumable/capsaicin = 10)

/obj/item/reagent_containers/condiment/pack/hotsauce/get_ru_names()
	return alist(
		NOMINATIVE = "пакетик острого соуса",
		GENITIVE = "пакетика острого соуса",
		DATIVE = "пакетику острого соуса",
		ACCUSATIVE = "пакетик острого соуса",
		INSTRUMENTAL = "пакетиком острого соуса",
		PREPOSITIONAL = "пакетике острого соуса"
	)

// Animal feed
/obj/item/reagent_containers/condiment/animalfeed
	name = "pet food package"
	gender = MALE
	desc = "Корм для домашних животных. Вы же точно не хотите это пробовать?.."
	icon = 'icons/obj/pet_bowl.dmi'
	icon_state = "pet_food"
	volume = 80
	list_reagents = list(/datum/reagent/consumable/animal_feed = 80)

/obj/item/reagent_containers/condiment/animalfeed/get_ru_names()
	return alist(
		NOMINATIVE = "пакет корма для животных",
		GENITIVE = "пакета корма для животных",
		DATIVE = "пакету корма для животных",
		ACCUSATIVE = "пакет корма для животных",
		INSTRUMENTAL = "пакетом корма для животных",
		PREPOSITIONAL = "пакете корма для животных",
	)

/obj/item/reagent_containers/condiment/animalfeed/on_reagent_change()
	return

/obj/item/reagent_containers/condiment/pack/creamer
	name = "creamer pack"
	originalname = "creamer"
	list_reagents = list(/datum/reagent/consumable/drink/milk/cream = 10)

/obj/item/reagent_containers/condiment/pack/creamer/get_ru_names()
	return alist(
		NOMINATIVE = "пакетик сливок",
		GENITIVE = "пакетика сливок",
		DATIVE = "пакетику сливок",
		ACCUSATIVE = "пакетик сливок",
		INSTRUMENTAL = "пакетиком сливок",
		PREPOSITIONAL = "пакетике сливок"
	)

/obj/item/reagent_containers/condiment/pack/creamer/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/coffeemaker_item_loader, "creamer")

/obj/item/reagent_containers/condiment/pack/sugar
	name = "sugar pack"
	originalname = "sugar"
	list_reagents = list(/datum/reagent/consumable/sugar = 10)

/obj/item/reagent_containers/condiment/pack/sugar/get_ru_names()
	return alist(
		NOMINATIVE = "пакетик сахара",
		GENITIVE = "пакетика сахара",
		DATIVE = "пакетику сахара",
		ACCUSATIVE = "пакетик сахара",
		INSTRUMENTAL = "пакетиком сахара",
		PREPOSITIONAL = "пакетике сахара"
	)

/obj/item/reagent_containers/condiment/pack/sugar/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/coffeemaker_item_loader, "sugar")

/obj/item/reagent_containers/condiment/pack/aspartame
	name = "aspartame pack"
	originalname = "aspartame"
	list_reagents = list(/datum/reagent/consumable/aspartame = 10)

/obj/item/reagent_containers/condiment/pack/aspartame/get_ru_names()
	return alist(
		NOMINATIVE = "пакетик аспартама",
		GENITIVE = "пакетика аспартама",
		DATIVE = "пакетику аспартама",
		ACCUSATIVE = "пакетик аспартама",
		INSTRUMENTAL = "пакетиком аспартама",
		PREPOSITIONAL = "пакетике аспартама"
	)

/obj/item/reagent_containers/condiment/pack/aspartame/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/coffeemaker_item_loader, "aspartame")

/obj/item/reagent_containers/condiment/pack/chocolate
	name = "chocolate sprinkle pack"
	originalname = "chocolate sprikle"
	list_reagents = list(/datum/reagent/consumable/chocolate_sprinkle = 10)

/obj/item/reagent_containers/condiment/pack/chocolate/get_ru_names()
	return alist(
		NOMINATIVE = "пакетик шоколадной посыпки",
		GENITIVE = "пакетика шоколадной посыпки",
		DATIVE = "пакетику шоколадной посыпки",
		ACCUSATIVE = "пакетик шоколадной посыпки",
		INSTRUMENTAL = "пакетиком шоколадной посыпки",
		PREPOSITIONAL = "пакетике шоколадной посыпки"
	)

#undef CONSUME_AMOUNT
