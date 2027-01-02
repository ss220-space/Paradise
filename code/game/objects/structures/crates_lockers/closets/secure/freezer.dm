/obj/structure/closet/secure_closet/freezer
	desc = "Холодильный шкаф со свинцовой обшивкой и замком под ID-карту."

/obj/structure/closet/secure_closet/freezer/get_ru_names()
	return alist(
		NOMINATIVE = "холодильный шкаф",
		GENITIVE = "холодильного шкафа",
		DATIVE = "холодильному шкафу",
		ACCUSATIVE = "холодильный шкаф",
		INSTRUMENTAL = "холодильным шкафом",
		PREPOSITIONAL = "холодильном шкафе",
	)

/obj/structure/closet/secure_closet/freezer/ex_act(severity)
	// IF INDIANA JONES CAN DO IT SO CAN YOU

	// Bomb in here? (using same search as space transits searching for nuke disk)
	var/list/bombs = search_contents_for(/obj/item/transfer_valve)
	if(!isemptylist(bombs)) // You're fucked.
		return ..(severity)

/obj/structure/closet/secure_closet/freezer/kitchen
	name = "kitchen cabinet"
	req_access = list(ACCESS_KITCHEN)
	icon_state = "kitchen"

/obj/structure/closet/secure_closet/freezer/kitchen/get_ru_names()
	return alist(
		NOMINATIVE = "кухонный шкаф",
		GENITIVE = "кухонного шкафа",
		DATIVE = "кухонному шкафу",
		ACCUSATIVE = "кухонный шкаф",
		INSTRUMENTAL = "кухонным шкафом",
		PREPOSITIONAL = "кухонном шкафе",
	)

/obj/structure/closet/secure_closet/freezer/kitchen/populate_contents()
	for(var/i in 1 to 3)
		new /obj/item/reagent_containers/condiment/flour(src)
	new /obj/item/reagent_containers/condiment/rice(src)
	new /obj/item/reagent_containers/condiment/sugar(src)

/obj/structure/closet/secure_closet/freezer/kitchen/mining
	req_access = list()

/obj/structure/closet/secure_closet/freezer/kitchen/maintenance
	name = "maintenance refrigerator"
	desc = "Пыльный холодильник. Интересно, осталось ли внутри хоть что-то съедобное?"
	req_access = list()

/obj/structure/closet/secure_closet/freezer/kitchen/maintenance/get_ru_names()
	return alist(
		NOMINATIVE = "холодильник техтоннелей",
		GENITIVE = "холодильника техтоннелей",
		DATIVE = "холодильнику техтоннелей",
		ACCUSATIVE = "холодильник техтоннелей",
		INSTRUMENTAL = "холодильником техтоннелей",
		PREPOSITIONAL = "холодильнике техтоннелей",
	)

/obj/structure/closet/secure_closet/freezer/kitchen/maintenance/populate_contents()
	for(var/i in 1 to 5)
		new /obj/item/reagent_containers/condiment/milk(src)
		new /obj/item/reagent_containers/condiment/soymilk(src)
	for(var/i in 1 to 2)
		new /obj/item/storage/fancy/egg_box(src)

/obj/structure/closet/secure_closet/freezer/meat
	name = "meat fridge"
	icon_state = "fridge"
	overlay_unlocked = "f_unlocked"
	overlay_locked = "f_locked"

/obj/structure/closet/secure_closet/freezer/meat/get_ru_names()
	return alist(
		NOMINATIVE = "холодильник для мяса",
		GENITIVE = "холодильника для мяса",
		DATIVE = "холодильнику для мяса",
		ACCUSATIVE = "холодильник для мяса",
		INSTRUMENTAL = "холодильником для мяса",
		PREPOSITIONAL = "холодильнике для мяса",
	)

/obj/structure/closet/secure_closet/freezer/meat/populate_contents()
	for(var/i in 1 to 4)
		new /obj/item/reagent_containers/food/snacks/meat/humanoid/monkey(src)

/obj/structure/closet/secure_closet/freezer/meat/empty/populate_contents()
	return

/obj/structure/closet/secure_closet/freezer/meat/open
	req_access = null
	locked = FALSE

/obj/structure/closet/secure_closet/freezer/fridge
	name = "refrigerator"
	icon_state = "fridge"

	overlay_unlocked = "f_unlocked"
	overlay_locked = "f_locked"

/obj/structure/closet/secure_closet/freezer/fridge/get_ru_names()
	return alist(
		NOMINATIVE = "холодильник",
		GENITIVE = "холодильника",
		DATIVE = "холодильнику",
		ACCUSATIVE = "холодильник",
		INSTRUMENTAL = "холодильником",
		PREPOSITIONAL = "холодильнике",
	)

/obj/structure/closet/secure_closet/freezer/fridge/populate_contents()
	for(var/i in 1 to 5)
		new /obj/item/reagent_containers/condiment/milk(src)
		new /obj/item/reagent_containers/condiment/soymilk(src)
	for(var/i in 1 to 2)
		new /obj/item/storage/fancy/egg_box(src)

/obj/structure/closet/secure_closet/freezer/fridge/empty/populate_contents()
	return

/obj/structure/closet/secure_closet/freezer/fridge/open
	req_access = null
	locked = FALSE

/obj/structure/closet/secure_closet/freezer/vault
	name = "vault locker"
	icon_state = "vault"
	desc = "Шкафчик со свинцовой обшивкой и замком под ID-карту."
	req_access = list(ACCESS_HEADS_VAULT)

/obj/structure/closet/secure_closet/freezer/vault/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик хранилища",
		GENITIVE = "шкафчика хранилища",
		DATIVE = "шкафчику хранилища",
		ACCUSATIVE = "шкафчик хранилища",
		INSTRUMENTAL = "шкафчиком хранилища",
		PREPOSITIONAL = "шкафчике хранилища",
	)

/obj/structure/closet/secure_closet/freezer/vault/populate_contents()
	for(var/i in 1 to 3)
		new /obj/item/stack/spacecash/c1000(src)
	for(var/i in 1 to 5)
		new /obj/item/stack/spacecash/c500(src)
	for(var/i in 1 to 6)
		new /obj/item/stack/spacecash/c200(src)
