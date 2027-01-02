/obj/item/stock_parts/cell
	name = "power cell A"
	desc = "Перезаряжаемый электрохимический элемент питания."
	gender = FEMALE
	icon = 'icons/obj/engines_and_power/power.dmi'
	icon_state = "cell"
	item_state = "cell"
	origin_tech = "powerstorage=1"
	force = 5
	throwforce = 5
	throw_range = 5
	materials = list(MAT_METAL = 700, MAT_GLASS = 50)
	/// How much charge the battery currently has
	var/charge = 0
	/// How much charge the battery can hold
	var/maxcharge = STANDARD_CELL_CHARGE
	/// If the battery will explode
	var/rigged = FALSE
	/// How much charge is given every tick when recharging
	var/chargerate = STANDARD_CELL_RATE * 0.05
	/// Whether it will recharge automatically
	var/self_recharge = FALSE
	/// Whether the description will include the maxcharge
	var/ratingdesc = TRUE
	/// Additional overlay to signify battery being organic
	var/grown_battery = FALSE
	// For custom overlays.
	var/overlay_charged = "cell-o2"
	/// Does the cell start without any charge?
	var/empty = FALSE
	// Damage multiplier the cells take from emps to prevent stuff like bluespace cells taking 40 shots to drain.
	var/emp_damage_modifier = 1
	///What charge lige sprite to use, null if no light
	var/charge_light_type = "standard"
	///What connector sprite to use when in a cell charger, null if no connectors
	var/connector_type = "standard"

/obj/item/stock_parts/cell/get_ru_names()
	return alist(
		NOMINATIVE = "батарея А",
		GENITIVE = "батареи А",
		DATIVE = "батарее А",
		ACCUSATIVE = "батарею А",
		INSTRUMENTAL = "батареей А",
		PREPOSITIONAL = "батарее А",
	)

/obj/item/stock_parts/cell/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)
	if(!empty && !charge)
		charge = maxcharge
	update_icon(UPDATE_OVERLAYS)

/obj/item/stock_parts/cell/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/stock_parts/cell/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	if(isturf(old_loc))
		return
	update_icon(UPDATE_OVERLAYS)

/obj/item/stock_parts/cell/magic_charge_act(mob/user)
	. = NONE

	if(charge >= maxcharge)
		return

	if(prob(80) && adjust_maxcharge(-200))
		. |= RECHARGE_BURNOUT

	charge = maxcharge
	. |= RECHARGE_SUCCESSFUL

	update_appearance(UPDATE_ICON)

/obj/item/stock_parts/cell/proc/adjust_maxcharge(amount)
	if(self_recharge)
		return FALSE	// SelfCharging uses static charge values ​​per tick, so we don't want it to mess up the recharge balance.

	var/old_maxcharge = maxcharge
	maxcharge = max(maxcharge + amount, 1)
	update_icon(UPDATE_OVERLAYS)
	return maxcharge != old_maxcharge

/obj/item/stock_parts/cell/vv_edit_var(var_name, var_value)
	. = ..()
	if(var_name == NAMEOF(src, self_recharge))
		if(var_value)
			START_PROCESSING(SSobj, src)
		else
			STOP_PROCESSING(SSobj, src)

/obj/item/stock_parts/cell/process()
	if(self_recharge)
		give(chargerate * 0.25)
	else
		return PROCESS_KILL

/obj/item/stock_parts/cell/update_overlays()
	. = ..()
	if(grown_battery)
		. += image('icons/obj/engines_and_power/power.dmi', "grown_wires")
	if(charge < 0.01)
		return
	else if(charge / maxcharge >= 0.995)
		. += overlay_charged
	else
		. += "cell-o1"

/obj/item/stock_parts/cell/proc/percent()		// return % charge of cell
	return 100 * charge / maxcharge

/**
 * Returns the maximum charge of the cell.
 */
/obj/item/stock_parts/cell/proc/max_charge()
	return maxcharge

/**
 * Returns the current charge of the cell.
 */
/obj/item/stock_parts/cell/proc/charge()
	return charge

// use power from a cell
/obj/item/stock_parts/cell/use(amount, force = FALSE)
	if(rigged && amount > 0)
		explode()
		return FALSE
	if(!force && charge < amount)
		return FALSE
	charge = (charge - amount)
	return TRUE

// recharge the cell
/obj/item/stock_parts/cell/proc/give(amount)
	if(rigged && amount > 0)
		explode()
		return 0
	if(maxcharge < amount)
		amount = maxcharge
	var/power_used = min(maxcharge - charge, amount)
	charge += power_used
	return power_used

/**
 * Returns the amount of charge used on the cell.
 */
/obj/item/stock_parts/cell/proc/used_charge()
	return maxcharge - charge

/obj/item/stock_parts/cell/examine(mob/user)
	. = ..()

	. += span_notice("<b>Максимальная мощность:</b> [display_power(maxcharge, FALSE)].")

	if(rigged)
		. += span_notice("Судя по всему, химический элемент был модифицирован.")
	else
		. += span_notice("<b>Индикатор заряда:</b> [round(percent())]%")

/obj/item/stock_parts/cell/suicide_act(mob/user)
	to_chat(viewers(user), span_suicide("[user] облизыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]! Похоже, что [GEND_HE_SHE(user)] пыта[PLUR_ET_YUT(user)]ся совершить самоубийство!"))
	return FIRELOSS

/obj/item/stock_parts/cell/attackby(obj/item/I, mob/user, params)
	if(issyringe(I))
		add_fingerprint(user)
		var/obj/item/reagent_containers/syringe/syringe = I
		if(syringe.mode != 1)	// injecting
			balloon_alert(user, "не в режиме ввода!")
			return ATTACK_CHAIN_PROCEED
		if(!syringe.reagents.total_volume)
			balloon_alert(user, "пусто!")
			return ATTACK_CHAIN_PROCEED
		balloon_alert(user, "вещество введено")
		if(syringe.reagents.has_reagent(/datum/reagent/plasma, 5) || syringe.reagents.has_reagent(/datum/reagent/plasma_dust, 5))
			rigged = TRUE
			log_admin("LOG: [key_name(user)] injected a power cell with plasma, rigging it to explode.")
			message_admins("LOG: [key_name_admin(user)] injected a power cell with plasma, rigging it to explode.")
		syringe.reagents.clear_reagents()
		syringe.update_icon()
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/stock_parts/cell/proc/explode()
	var/turf/T = get_turf(loc)
	if(charge == 0)
		return
	var/devastation_range = -1 //round(charge/11000)
	var/heavy_impact_range = round(sqrt(charge) / 60)
	var/light_impact_range = round(sqrt(charge) / 30)
	var/flash_range = light_impact_range
	if(light_impact_range == 0)
		corrupt()
		return
	log_admin("LOG: Rigged power cell explosion, last touched by [fingerprintslast]")
	message_admins("LOG: Rigged power cell explosion, last touched by [fingerprintslast]")
	rigged = FALSE

	explosion(T, devastation_range, heavy_impact_range, light_impact_range, flash_range, cause = src)
	qdel(src)

/obj/item/stock_parts/cell/proc/corrupt()
	charge /= 2
	maxcharge = max(maxcharge / 2, chargerate)
	if(prob(10))
		rigged = TRUE //broken batterys are dangerous

/obj/item/stock_parts/cell/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	use(round(min(charge, (STANDARD_CELL_CHARGE / severity) * emp_damage_modifier)))
	if(!QDELETED(src))
		update_icon(UPDATE_OVERLAYS)

/obj/item/stock_parts/cell/ex_act(severity, target)
	. = ..()
	if(QDELETED(src))
		return

	switch(severity)
		if(EXPLODE_HEAVY)
			if(prob(50))
				corrupt()
		if(EXPLODE_LIGHT)
			if(prob(25))
				corrupt()

/obj/item/stock_parts/cell/blob_act(obj/structure/blob/B)
	ex_act(EXPLODE_DEVASTATE)

/obj/item/stock_parts/cell/proc/get_electrocute_damage()
	// Wouldn't want it to consider more energy than whatever is actually in the cell if for some strange reason someone set the STANDARD_CELL_CHARGE to below 1kJ.
	return ELECTROCUTE_DAMAGE(charge / max(0.001 * STANDARD_CELL_CHARGE, 1))

// MARK: Cell variants
/obj/item/stock_parts/cell/empty/Initialize(mapload)
	. = ..()
	charge = 0

/obj/item/stock_parts/cell/upgraded
	name = "power cell A+"
	maxcharge = STANDARD_CELL_CHARGE * 2.5
	materials = list(MAT_GLASS = 50)
	rating = 2
	chargerate = STANDARD_CELL_RATE * 0.1

/obj/item/stock_parts/cell/upgraded/get_ru_names()
	return alist(
		NOMINATIVE = "батарея А+",
		GENITIVE = "батареи А+",
		DATIVE = "батарее А+",
		ACCUSATIVE = "батарею А+",
		INSTRUMENTAL = "батареей А+",
		PREPOSITIONAL = "батарее А+",
	)

/obj/item/stock_parts/cell/upgraded/plus
	name = "power cell A++"
	maxcharge = STANDARD_CELL_CHARGE * 5

/obj/item/stock_parts/cell/upgraded/plus/get_ru_names()
	return alist(
		NOMINATIVE = "батарея А++",
		GENITIVE = "батареи А++",
		DATIVE = "батарее А++",
		ACCUSATIVE = "батарею А++",
		INSTRUMENTAL = "батареей А++",
		PREPOSITIONAL = "батарее А++",
	)

/obj/item/stock_parts/cell/high
	name = "power cell AA"
	origin_tech = "powerstorage=2"
	icon_state = "hcell"
	emp_damage_modifier = 3
	maxcharge = STANDARD_CELL_CHARGE * 10
	materials = list(MAT_GLASS = 60)
	rating = 3
	chargerate = STANDARD_CELL_RATE * 0.75

/obj/item/stock_parts/cell/high/get_ru_names()
	return alist(
		NOMINATIVE = "батарея АА",
		GENITIVE = "батареи АА",
		DATIVE = "батарее АА",
		ACCUSATIVE = "батарею АА",
		INSTRUMENTAL = "батареей АА",
		PREPOSITIONAL = "батарее АА",
	)

/obj/item/stock_parts/cell/high/plus
	name = "high-capacity power cell+"
	maxcharge = STANDARD_CELL_CHARGE * 15
	chargerate = STANDARD_CELL_RATE * 0.225

/obj/item/stock_parts/cell/high/plus/get_ru_names()
	return alist(
		NOMINATIVE = "батарея АА+",
		GENITIVE = "батареи АА+",
		DATIVE = "батарее АА+",
		ACCUSATIVE = "батарею АА+",
		INSTRUMENTAL = "батареей АА+",
		PREPOSITIONAL = "батарее АА+",
	)

/obj/item/stock_parts/cell/high/empty
	empty = TRUE

/obj/item/stock_parts/cell/super
	name = "power cell AAA"
	origin_tech = "powerstorage=3;materials=3"
	icon_state = "scell"
	maxcharge = STANDARD_CELL_CHARGE * 20
	materials = list(MAT_GLASS = 300)
	rating = 4
	chargerate = STANDARD_CELL_RATE * 0.2

/obj/item/stock_parts/cell/super/get_ru_names()
	return alist(
		NOMINATIVE = "батарея ААА",
		GENITIVE = "батареи ААА",
		DATIVE = "батарее ААА",
		ACCUSATIVE = "батарею ААА",
		INSTRUMENTAL = "батареей ААА",
		PREPOSITIONAL = "батарее ААА",
	)

/obj/item/stock_parts/cell/super/empty
	empty = TRUE

/obj/item/stock_parts/cell/hyper
	name = "power cell AAAA"
	origin_tech = "powerstorage=4;engineering=4;materials=4"
	icon_state = "hpcell"
	maxcharge = STANDARD_CELL_CHARGE * 30
	materials = list(MAT_GLASS = 400)
	rating = 5
	chargerate = STANDARD_CELL_RATE * 0.3

/obj/item/stock_parts/cell/hyper/get_ru_names()
	return alist(
		NOMINATIVE = "батарея АААА",
		GENITIVE = "батареи АААА",
		DATIVE = "батарее АААА",
		ACCUSATIVE = "батарею АААА",
		INSTRUMENTAL = "батареей АААА",
		PREPOSITIONAL = "батарее АААА",
	)

/obj/item/stock_parts/cell/hyper/empty
	empty = TRUE

/obj/item/stock_parts/cell/bluespace
	name = "bluespace power cell"
	desc = "Перезаряжаемый электрохимический элемент питания. Экспериментальная модель, созданная с использованием блюспейс-технологий."
	origin_tech = "powerstorage=5;bluespace=4;materials=4;engineering=4"
	icon_state = "bscell"
	maxcharge = STANDARD_CELL_CHARGE * 40
	materials = list(MAT_GLASS = 600)
	rating = 6
	chargerate = STANDARD_CELL_RATE * 0.4
	overlay_charged = "cell-o2-bs"

/obj/item/stock_parts/cell/bluespace/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс-батарея",
		GENITIVE = "блюспейс-батареи",
		DATIVE = "блюспейс-батарее",
		ACCUSATIVE = "блюспейс-батарею",
		INSTRUMENTAL = "блюспейс-батареей",
		PREPOSITIONAL = "блюспейс-батарее",
	)

/obj/item/stock_parts/cell/bluespace/empty
	empty = TRUE

/obj/item/stock_parts/cell/infinite
	name = "infinite-capacity power cell"
	icon_state = "icell"
	origin_tech =  "powerstorage=7"
	maxcharge = STANDARD_CELL_CHARGE * 30
	materials = list(MAT_GLASS=1000)
	rating = 6
	chargerate = STANDARD_CELL_RATE * 3

/obj/item/stock_parts/cell/infinite/get_ru_names()
	return alist(
		NOMINATIVE = "бесконечная батарея",
		GENITIVE = "бесконечной батареи",
		DATIVE = "бесконечной батарее",
		ACCUSATIVE = "бесконечную батарею",
		INSTRUMENTAL = "бесконечной батареей",
		PREPOSITIONAL = "бесконечной батарее",
	)

/obj/item/stock_parts/cell/infinite/use(amount, force = FALSE)
	return TRUE

/obj/item/stock_parts/cell/infinite/abductor
	name = "void core"
	desc = "Необычного вида предмет, похожий на элемент питания."
	icon = 'icons/obj/abductor.dmi'
	icon_state = "alien_cell"
	maxcharge = STANDARD_CELL_CHARGE * 50
	rating = 12
	ratingdesc = FALSE

/obj/item/stock_parts/cell/infinite/abductor/get_ru_names()
	return alist(
		NOMINATIVE = "пустотное ядро",
		GENITIVE = "пустотного ядра",
		DATIVE = "пустотному ядру",
		ACCUSATIVE = "пустотное ядро",
		INSTRUMENTAL = "пустотным ядром",
		PREPOSITIONAL = "пустотном ядре",
	)

/obj/item/stock_parts/cell/infinite/abductor/update_overlays()
	return list()

/obj/item/stock_parts/cell/potato
	name = "potato battery"
	desc = "Перезаряжаемый элемент питания, созданный на основе картофельного клубня."
	icon = 'icons/obj/hydroponics/harvest.dmi'
	icon_state = "potato"
	origin_tech = "powerstorage=1;biotech=1"
	charge = STANDARD_CELL_CHARGE * 0.1
	maxcharge = STANDARD_CELL_CHARGE * 0.3
	materials = list()
	grown_battery = TRUE //it has the overlays for wires
	charge_light_type = null
	connector_type = null

/obj/item/stock_parts/cell/potato/get_ru_names()
	return alist(
		NOMINATIVE = "картофельная батарея",
		GENITIVE = "картофельной батареи",
		DATIVE = "картофельной батарее",
		ACCUSATIVE = "картофельную батарею",
		INSTRUMENTAL = "картофельной батареей",
		PREPOSITIONAL = "картофельной батарее",
	)

/obj/item/stock_parts/cell/high/slime
	name = "charged slime core"
	desc = "Ядро слайма жёлтого цвета, заполненное плазмой. Потрескивает от электрического тока."
	origin_tech = "powerstorage=5;biotech=4"
	icon = 'icons/mob/slimes.dmi'
	icon_state = "yellow slime extract"
	materials = list()
	maxcharge = STANDARD_CELL_CHARGE * 5
	rating = 5 //self-recharge makes these desirable
	self_recharge = TRUE // Infused slime cores self-recharge, over time
	chargerate = STANDARD_CELL_RATE * 0.05
	charge_light_type = null
	connector_type = "slimecore"

/obj/item/stock_parts/cell/high/slime/get_ru_names()
	return alist(
		NOMINATIVE = "заряженное ядро слайма",
		GENITIVE = "заряженного ядра слайма",
		DATIVE = "заряженному ядру слайма",
		ACCUSATIVE = "заряженное ядро слайма",
		INSTRUMENTAL = "заряженным ядром слайма",
		PREPOSITIONAL = "заряженном ядре слайма",
	)

/obj/item/stock_parts/cell/emproof
	name = "EMP-proof power cell A"
	desc = "Перезаряжаемый электрохимический элемент питания. Модицифированная модель, \
			оснащённая экранированием от ЭМИ."
	emp_damage_modifier = 0
	maxcharge = STANDARD_CELL_CHARGE * 0.5
	rating = 3

/obj/item/stock_parts/cell/emproof/get_ru_names()
	return alist(
		NOMINATIVE = "ЭМИ-защищённая батарея А",
		GENITIVE = "ЭМИ-защищённой батареи А",
		DATIVE = "ЭМИ-защищённой батарее А",
		ACCUSATIVE = "ЭМИ-защищённую батарею А",
		INSTRUMENTAL = "ЭМИ-защищённой батареей А",
		PREPOSITIONAL = "ЭМИ-защищённой батарее А",
	)

/obj/item/stock_parts/cell/emproof/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/empprotection, EMP_PROTECT_SELF)

/obj/item/stock_parts/cell/emproof/empty
	empty = TRUE

/obj/item/stock_parts/cell/emproof/corrupt()
	return

/obj/item/stock_parts/cell/emproof/adjust_maxcharge(amount)
	return FALSE


// MARK: Weapon cells
/obj/item/stock_parts/cell/laser
	maxcharge = STANDARD_CELL_CHARGE * 1.5

/obj/item/stock_parts/cell/laser/gatling
	maxcharge = STANDARD_CELL_CHARGE * 9

/obj/item/stock_parts/cell/laser/tesla_cannon
	maxcharge = STANDARD_CELL_CHARGE * 0.5

/obj/item/stock_parts/cell/secborg
	name = "security borg power cell"
	origin_tech = null
	maxcharge = STANDARD_CELL_CHARGE * 0.6	//600 max charge / 100 charge per shot = six shots
	materials = list(MAT_GLASS = 40)
	rating = 2.5

/obj/item/stock_parts/cell/secborg/get_ru_names()
	return alist(
		NOMINATIVE = "батарея охранного робота",
		GENITIVE = "батареи охранного робота",
		DATIVE = "батарее охранного робота",
		ACCUSATIVE = "батарею охранного робота",
		INSTRUMENTAL = "батареей охранного робота",
		PREPOSITIONAL = "батарее охранного робота",
	)

/obj/item/stock_parts/cell/secborg/empty
	empty = TRUE

/obj/item/stock_parts/cell/pulse //265 pulse shots
	name = "pulse rifle power cell"
	maxcharge = STANDARD_CELL_CHARGE * 40
	chargerate = STANDARD_CELL_RATE * 0.75
	rating = 3
	emp_damage_modifier = 0.5

/obj/item/stock_parts/cell/pulse/get_ru_names()
	return alist(
		NOMINATIVE = "батарея пульсовой винтовки",
		GENITIVE = "батареи пульсовой винтовки",
		DATIVE = "батарее пульсовой винтовки",
		ACCUSATIVE = "батарею пульсовой винтовки",
		INSTRUMENTAL = "батареей пульсовой винтовки",
		PREPOSITIONAL = "батарее пульсовой винтовки",
	)

/obj/item/stock_parts/cell/pulse/prise
	chargerate = 0

/obj/item/stock_parts/cell/pulse/carbine //33 pulse shots
	name = "pulse carbine power cell"
	maxcharge = STANDARD_CELL_CHARGE * 5

/obj/item/stock_parts/cell/pulse/carbine/get_ru_names()
	return alist(
		NOMINATIVE = "батарея пульсового карабина",
		GENITIVE = "батареи пульсового карабина",
		DATIVE = "батарее пульсового карабина",
		ACCUSATIVE = "батарею пульсового карабина",
		INSTRUMENTAL = "батареей пульсового карабина",
		PREPOSITIONAL = "батарее пульсового карабина",
	)

/obj/item/stock_parts/cell/pulse/pistol //13 pulse shots
	name = "pulse pistol power cell"
	maxcharge = STANDARD_CELL_CHARGE * 2

/obj/item/stock_parts/cell/pulse/pistol/get_ru_names()
	return alist(
		NOMINATIVE = "батарея пульсового пистолета",
		GENITIVE = "батареи пульсового пистолета",
		DATIVE = "батарее пульсового пистолета",
		ACCUSATIVE = "батарею пульсового пистолета",
		INSTRUMENTAL = "батареей пульсового пистолета",
		PREPOSITIONAL = "батарее пульсового пистолета",
	)

/obj/item/stock_parts/cell/dominator
	name = "Dominator pistol power cell"
	maxcharge = STANDARD_CELL_CHARGE * 3
	chargerate = STANDARD_CELL_RATE * 0.02
	rating = 2

/obj/item/stock_parts/cell/dominator/get_ru_names()
	return alist(
		NOMINATIVE = "батарея Доминатора",
		GENITIVE = "батареи Доминатора",
		DATIVE = "батарее Доминатора",
		ACCUSATIVE = "батарею Доминатора",
		INSTRUMENTAL = "батареей Доминатора",
		PREPOSITIONAL = "батарее Доминатора",
	)

/obj/item/stock_parts/cell/bsg
	name = "B.S.G power cell"
	maxcharge = STANDARD_CELL_CHARGE * 40
	chargerate = STANDARD_CELL_RATE * 0.26

/obj/item/stock_parts/cell/bsg/get_ru_names()
	return alist(
		NOMINATIVE = "батарея Б.С.П.",
		GENITIVE = "батареи Б.С.П.",
		DATIVE = "батарее Б.С.П.",
		ACCUSATIVE = "батарею Б.С.П.",
		INSTRUMENTAL = "батареей Б.С.П.",
		PREPOSITIONAL = "батарее Б.С.П.",
	)

/obj/item/stock_parts/cell/emittergun // 11 emitter shots
	name = "emitter gun power cell"
	chargerate = STANDARD_CELL_RATE * 0.22

/obj/item/stock_parts/cell/emittergun/get_ru_names()
	return alist(
		NOMINATIVE = "батарея эмитерной пушки",
		GENITIVE = "батареи эмитерной пушки",
		DATIVE = "батарее эмитерной пушки",
		ACCUSATIVE = "батарею эмитерной пушки",
		INSTRUMENTAL = "батареей эмитерной пушки",
		PREPOSITIONAL = "батарее эмитерной пушки",
	)

/obj/item/stock_parts/cell/degraded
	name = "power cell A-"
	maxcharge = STANDARD_CELL_CHARGE * 0.75
	chargerate = STANDARD_CELL_RATE * 0.0025

/obj/item/stock_parts/cell/degraded/get_ru_names()
	return alist(
		NOMINATIVE = "батарея А-",
		GENITIVE = "батареи А-",
		DATIVE = "батарее А-",
		ACCUSATIVE = "батарею А-",
		INSTRUMENTAL = "батареей А-",
		PREPOSITIONAL = "батарее А-",
	)

// MARK: Clock cells
/obj/item/stock_parts/cell/clock
	name = "brass power cell"
	desc = "Элемент, вырабатывающий энергию для оружия культистов Ратвара, однако бесполезен в других целях. Предназначен для дробовика."

/obj/item/stock_parts/cell/clock/get_ru_names()
	return alist(
		NOMINATIVE = "латунная батарейка",
		GENITIVE = "латунной батарейки",
		DATIVE = "латунной батарейке",
		ACCUSATIVE = "латунную батарейку",
		INSTRUMENTAL = "латунной батарейкой",
		PREPOSITIONAL = "латунной батарейке",
	)

/obj/item/stock_parts/cell/clock/shotgun
	maxcharge = STANDARD_CELL_CHARGE * 0.001

/obj/item/stock_parts/cell/clock/sniper
	maxcharge = STANDARD_CELL_CHARGE * 0.0005

/obj/item/stock_parts/cell/clock/minigun
	maxcharge = STANDARD_CELL_CHARGE * 0.0175

// MARK: Energy weapon cell
// Basic weapon cell (not as stock parts)
/obj/item/weapon_cell
	name = "energy weapon cell magazine"
	desc = "Магазин к энергооружию."
	icon = 'icons/obj/weapons/ammo.dmi'
	icon_state = "Specter_accumulator"
	gender = MALE
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BELT
	materials = list(MAT_METAL = 500)
	throwforce = 2
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 4
	throw_range = 10
	pickup_sound = 'sound/items/handling/pickup/ammobox_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/ammobox_drop.ogg'
	var/obj/item/stock_parts/cell/internal_cell = new /obj/item/stock_parts/cell/laser

/obj/item/weapon_cell/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_OVERLAYS)

/obj/item/weapon_cell/Destroy()
	QDEL_NULL(internal_cell)
	return ..()

/obj/item/weapon_cell/proc/is_available_shot(shot_energy_cost)
	return internal_cell.charge >= shot_energy_cost

/obj/item/weapon_cell/get_cell()
	return internal_cell

/obj/item/weapon_cell/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_CONTENTS)
		return
	internal_cell?.emp_act(severity)
	if(!QDELETED(src) && !QDELETED(internal_cell))
		update_icon(UPDATE_OVERLAYS)

/obj/item/weapon_cell/examine(mob/user)
	. = ..()
	. += span_notice("<b>Максимальная мощность:</b> [display_power(internal_cell.maxcharge)].")

	if(internal_cell.rigged)
		. += span_notice("Судя по всему, химический элемент был модифицирован.")
	else
		. += span_notice("<b>Индикатор заряда:</b> [round(internal_cell.percent())]%.")


/obj/item/stock_parts/cell/specter
	name = "specter cell"
	desc = "Аккумулятор, используемый в качестве магазина для пистолета Спектр."
	maxcharge = STANDARD_CELL_CHARGE * 7.2
	chargerate = STANDARD_CELL_RATE * 0.048

/obj/item/weapon_cell/specter
	name = "specter pistol cell"
	desc = "Аккумулятор, используемый в качестве магазина для пистолета Спектр."
	internal_cell = new /obj/item/stock_parts/cell/specter()
	materials = list(MAT_METAL = 35000)

/obj/item/weapon_cell/specter/get_ru_names()
	return alist(
		NOMINATIVE = "аккумулятор Спектра",
		GENITIVE = "аккумулятора Спектра",
		DATIVE = "аккумулятору Спектра",
		ACCUSATIVE = "аккумулятор Спектра",
		INSTRUMENTAL = "аккумулятором Спектра",
		PREPOSITIONAL = "аккумуляторе Спектра",
	)

/obj/item/weapon_cell/specter/update_overlays()
	. = list()
	var/charge_percent = internal_cell.percent()

	switch(charge_percent)
		if(1 to 25)
			. += "Specter_overlay_low"
		if(26 to 40)
			. += "Specter_overlay_half2"
		if(41 to 65)
			. += "Specter_overlay_half"
		if(66 to 100)
			. += "Specter_overlay_full"
		else
			. += "Specter_overlay_empty"

/obj/item/stock_parts/cell/energy_gun
	name = "energy weapon cell"
	desc = "Универсальный аккумулятор, применяемый во всей линейке аккумуляторного энергооружия. Высокая стоимость производства компенсируется возможностью перезарядки."
	maxcharge = STANDARD_CELL_CHARGE * 1.2

/obj/item/weapon_cell/energy_gun
	name = "energy weapon cell"
	desc = "Универсальный аккумулятор, применяемый во всей линейке новейшего аккумуляторного энергооружия. Высокая стоимость производства компенсируется возможностью перезарядки. Несмотря на название, он не подходит к спектру."
	icon_state = "egun_accumulator"
	internal_cell = new /obj/item/stock_parts/cell/energy_gun()
	materials = list(MAT_METAL = 40000) //20 sheets
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/weapon_cell/energy_gun/get_ru_names()
	return alist(
		NOMINATIVE = "универсальный аккумулятор",
		GENITIVE = "универсального аккумулятора",
		DATIVE = "универсальному аккумулятору",
		ACCUSATIVE = "универсальный аккумулятор",
		INSTRUMENTAL = "универсальным аккумулятором",
		PREPOSITIONAL = "универсальном аккумуляторе",
	)

/obj/item/weapon_cell/energy_gun/update_overlays()
	. = list()
	var/charge_percent = internal_cell.percent()

	switch(charge_percent)
		if(1 to 25)
			. += "egun_overlay_low"
		if(26 to 40)
			. += "egun_overlay_half2"
		if(41 to 65)
			. += "egun_overlay_half"
		if(66 to 100)
			. += "egun_overlay_full"
		else
			. += "egun_overlay_empty"

/obj/item/stock_parts/cell/crystal_cell
	name = "crystal power cell"
	desc = "A very high power cell made from crystallized plasma"
	icon_state = "crystal_cell"
	maxcharge = STANDARD_CELL_CHARGE * 50
	chargerate = 0
	connector_type = "crystal"
