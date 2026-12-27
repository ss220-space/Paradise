/obj/item/clothing/gloves/color
	dying_key = DYE_REGISTRY_GLOVES

/obj/item/clothing/gloves/color/yellow
	name = "insulated gloves"
	desc = "Эти перчатки защищают владельца от удара током."
	icon_state = "yellow"
	item_state = "ygloves"
	belt_icon = "ygloves"
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	item_color = "yellow"
	resistance_flags = NONE

/obj/item/clothing/gloves/color/yellow/get_ru_names()
	return alist(
		NOMINATIVE = "изоляционные перчатки",
		GENITIVE = "изоляционных перчаток",
		DATIVE = "изоляционным перчаткам",
		ACCUSATIVE = "изоляционные перчатки",
		INSTRUMENTAL = "изоляционными перчатками",
		PREPOSITIONAL = "изоляционных перчатках",
	)

/obj/item/clothing/gloves/color/yellow/power
	var/old_mclick_override
	var/datum/middleClickOverride/power_gloves/mclick_override = new /datum/middleClickOverride/power_gloves
	var/last_shocked = 0
	var/shock_delay = 40
	var/unlimited_power = FALSE // Does this really need explanation?

/obj/item/clothing/gloves/color/yellow/power/examine_more(mob/user)
	. = ..()
	if(Adjacent(user))
		. += span_warning("Это силовые перчатки. Они позволяют выпускать электрические разряды.")

/obj/item/clothing/gloves/color/yellow/power/equipped(mob/living/carbon/human/user, slot, initial)
	. = ..()

	if(!ishuman(user) || slot != ITEM_SLOT_GLOVES)
		return .

	if(user.middleClickOverride)
		old_mclick_override = user.middleClickOverride
	user.middleClickOverride = mclick_override
	if(!unlimited_power)
		to_chat(user, span_notice("Вы чувствуете, как в перчатках накапливается заряд."))
	else
		to_chat(user, span_biggerdanger("Вы чувствуете БЕЗГРАНИЧНУЮ МОЩЬ!!!"))

/obj/item/clothing/gloves/color/yellow/power/dropped(mob/living/carbon/human/user, slot, silent = FALSE)
	. = ..()

	if(!ishuman(user) || slot != ITEM_SLOT_GLOVES || user.middleClickOverride != mclick_override)
		return .

	if(old_mclick_override)
		user.middleClickOverride = old_mclick_override
		old_mclick_override = null
	else
		user.middleClickOverride = null

/obj/item/clothing/gloves/color/yellow/power/unlimited
	name = "UNLIMITED POWER gloves"
	desc = "В них заключена БЕЗГРАНИЧНАЯ МОЩЬ."
	shock_delay = 0
	unlimited_power = TRUE

/obj/item/clothing/gloves/color/yellow/power/unlimited/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/yellow/power/unlimited::name)
		return ..()
	return alist(
		NOMINATIVE = "перчатки БЕЗГРАНИЧНОЙ МОЩИ",
		GENITIVE = "перчаток БЕЗГРАНИЧНОЙ МОЩИ",
		DATIVE = "перчаткам БЕЗГРАНИЧНОЙ МОЩИ",
		ACCUSATIVE = "перчатки БЕЗГРАНИЧНОЙ МОЩИ",
		INSTRUMENTAL = "перчатками БЕЗГРАНИЧНОЙ МОЩИ",
		PREPOSITIONAL = "перчатках БЕЗГРАНИЧНОЙ МОЩИ",
	)

/obj/item/clothing/gloves/color/yellow/fake
	siemens_coefficient = 1

/obj/item/clothing/gloves/color/yellow/fake/examine(mob/user)
	. = ..()
	if(Adjacent(user))
		. += span_notice("На ощупь они совсем не похожи на резину...")

/obj/item/clothing/gloves/color/fyellow	 //Cheap Chinese Crap
	desc = "Дешёвая копия желанных всеми изоляционных перчаток. Что может пойти не так?"
	name = "budget insulated gloves"
	icon_state = "fyellow"
	item_state = "ygloves"
	siemens_coefficient = 0			//Set to a default of 0
	belt_icon = "ygloves"
	permeability_coefficient = 0.05
	item_color = "yellow"
	resistance_flags = NONE
	toolspeedmod = 0.6
	clothing_traits = list(TRAIT_NO_GUNS)

/obj/item/clothing/gloves/color/fyellow/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/fyellow::name)
		return ..()
	return alist(
		NOMINATIVE = "бюджетные перчатки с изоляцией",
		GENITIVE = "бюджетных перчаток с изоляцией",
		DATIVE = "бюджетным перчаткам с изоляцией",
		ACCUSATIVE = "бюджетные перчатки с изоляцией",
		INSTRUMENTAL = "бюджетными перчатками с изоляцией",
		PREPOSITIONAL = "бюджетных перчатках с изоляцией",
	)

/obj/item/clothing/gloves/color/fyellow/old
	desc = "Старые, изношенные изоляционные перчатки. Хочется верить, что они ещё работают."
	name = "worn out insulated gloves"

/obj/item/clothing/gloves/color/fyellow/old/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/fyellow/old::name)
		return ..()
	return alist(
		NOMINATIVE = "изношенные перчатки с изоляцией",
		GENITIVE = "изношенных перчаток с изоляцией",
		DATIVE = "изношенным перчаткам с изоляцией",
		ACCUSATIVE = "изношенные перчатки с изоляцией",
		INSTRUMENTAL = "изношенными перчатками с изоляцией",
		PREPOSITIONAL = "изношенных перчатках с изоляцией",
	)

/obj/item/clothing/gloves/color/fyellow/old/Initialize(mapload)
	. = ..()
	siemens_coefficient = pick(0,0,0,0.5,0.5,0.5,0.75)

/obj/item/clothing/gloves/color/black
	desc = "Перчатки чёрного цвета из плотного материала. \
			Обладают повышенной стойкостью к высоким температурам."
	name = "black gloves"
	icon_state = "black"
	item_color = "black"
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	resistance_flags = NONE
	var/can_be_cut = 1

/obj/item/clothing/gloves/color/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрные перчатки",
		GENITIVE = "чёрных перчаток",
		DATIVE = "чёрным перчаткам",
		ACCUSATIVE = "чёрные перчатки",
		INSTRUMENTAL = "чёрными перчатками",
		PREPOSITIONAL = "чёрных перчатках"
	)

/obj/item/clothing/gloves/color/black/hos
	item_color = "hosred"		//Exists for washing machines. Is not different from black gloves in any way.

/obj/item/clothing/gloves/color/black/ce
	item_color = "chief"			//Exists for washing machines. Is not different from black gloves in any way.

/obj/item/clothing/gloves/color/black/thief
	pickpocket = TRUE

/obj/item/clothing/gloves/color/black/wirecutter_act(mob/living/user, obj/item/I)
	. = TRUE
	if(!can_be_cut || icon_state != initial(icon_state))	// only if not dyed
		to_chat(user, span_warning("Эти перчатки нельзя обрезать!"))
		return .
	if(loc == user)
		to_chat(user, span_warning("Нельзя обрезать перчатки, пока они надеты!"))
		return .
	var/confirm = tgui_alert(user, "Обрезать кончики пальцев перчаток? Это может лишить их защитных свойств.", "Обрезать перчатки?", list("Да", "Нет"))
	if(confirm != "Да" || icon_state != initial(icon_state) || !Adjacent(user) || user.incapacitated)
		return .
	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .
	to_chat(user, span_notice("Вы отрезаете кончики пальцев перчаток."))
	var/obj/item/clothing/gloves/fingerless/new_gloves = new(loc)
	transfer_fingerprints_to(new_gloves)
	new_gloves.add_fingerprint(user)
	if(pickpocket)
		new_gloves.pickpocket = FALSE
	qdel(src)

/obj/item/clothing/gloves/color/black/goliath
	name = "goliath gloves"
	desc = "Примитивные перчатки, которые облегчают переноску."
	icon_state = "goligloves"
	item_state = "goligloves"
	armor = list(MELEE = 20, BULLET = 10, LASER = 10, ENERGY = 5, BOMB = 0, BIO = 0, FIRE = 50, ACID = 50)
	can_be_cut = FALSE

/obj/item/clothing/gloves/color/black/goliath/get_ru_names()
	return alist(
		NOMINATIVE = "перчатки из шкуры голиафа",
		GENITIVE = "перчаток из шкуры голиафа",
		DATIVE = "перчаткам из шкуры голиафа",
		ACCUSATIVE = "перчатки из шкуры голиафа",
		INSTRUMENTAL = "перчатками из шкуры голиафа",
		PREPOSITIONAL = "перчатках из шкуры голиафа",
	)

/obj/item/clothing/gloves/color/black/ballistic
	name = "armored gloves"
	desc = "Пара перчаток с дополнительной защитой."
	icon_state = "armored_gloves"
	item_state = "armored_gloves"
	armor = list(MELEE = 5, BULLET = 25, LASER = 10, ENERGY = 5, BOMB = 5, BIO = 0, FIRE = 75, ACID = 75)
	can_be_cut = FALSE
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/gloves.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/gloves.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/gloves.dmi',
	)

/obj/item/clothing/gloves/color/black/ballistic/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/black/ballistic::name)
		return ..()
	return alist(
		NOMINATIVE = "бронированные перчатки",
		GENITIVE = "бронированных перчаток",
		DATIVE = "бронированным перчаткам",
		ACCUSATIVE = "бронированные перчатки",
		INSTRUMENTAL = "бронированными перчатками",
		PREPOSITIONAL = "бронированных перчатках",
	)

/obj/item/clothing/gloves/color/orange
	name = "orange gloves"
	desc = "Обычные перчатки. Ничем особенным не выделяются."
	icon_state = "orange"
	item_state = "orangegloves"
	item_color = "orange"

/obj/item/clothing/gloves/color/orange/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/orange::name)
		return ..()
	return alist(
		NOMINATIVE = "оранжевые перчатки",
		GENITIVE = "оранжевых перчаток",
		DATIVE = "оранжевым перчаткам",
		ACCUSATIVE = "оранжевые перчатки",
		INSTRUMENTAL = "оранжевыми перчатками",
		PREPOSITIONAL = "оранжевых перчатках",
	)

/obj/item/clothing/gloves/color/red
	name = "red gloves"
	desc = "Обычные перчатки. Ничем особенным не выделяются."
	icon_state = "red"
	item_state = "redgloves"
	item_color = "red"

/obj/item/clothing/gloves/color/red/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/red::name)
		return ..()
	return alist(
		NOMINATIVE = "красные перчатки",
		GENITIVE = "красных перчаток",
		DATIVE = "красным перчаткам",
		ACCUSATIVE = "красные перчатки",
		INSTRUMENTAL = "красными перчатками",
		PREPOSITIONAL = "красных перчатках",
	)

/obj/item/clothing/gloves/color/red/insulated
	name = "insulated gloves"
	desc = "Эти перчатки защищают владельца от удара током."
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	resistance_flags = NONE

/obj/item/clothing/gloves/color/red/insulated/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/red/insulated::name)
		return ..()
	return alist(
		NOMINATIVE = "изоляционные перчатки",
		GENITIVE = "изоляционных перчаток",
		DATIVE = "изоляционным перчаткам",
		ACCUSATIVE = "изоляционные перчатки",
		INSTRUMENTAL = "изоляционными перчатками",
		PREPOSITIONAL = "изоляционных перчатках",
	)

/obj/item/clothing/gloves/color/rainbow
	name = "rainbow gloves"
	desc = "Обычные перчатки. Ничем особенным не выделяются."
	icon_state = "rainbow"
	item_state = "rainbowgloves"
	item_color = "rainbow"

/obj/item/clothing/gloves/color/rainbow/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/rainbow::name)
		return ..()
	return alist(
		NOMINATIVE = "радужные перчатки",
		GENITIVE = "радужных перчаток",
		DATIVE = "радужным перчаткам",
		ACCUSATIVE = "радужные перчатки",
		INSTRUMENTAL = "радужными перчатками",
		PREPOSITIONAL = "радужных перчатках",
	)

/obj/item/clothing/gloves/color/rainbow/clown
	item_color = "clown"

/obj/item/clothing/gloves/color/blue
	name = "blue gloves"
	desc = "Обычные перчатки. Ничем особенным не выделяются."
	icon_state = "blue"
	item_state = "bluegloves"
	item_color = "blue"

/obj/item/clothing/gloves/color/blue/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/blue::name)
		return ..()
	return alist(
		NOMINATIVE = "синие перчатки",
		GENITIVE = "синих перчаток",
		DATIVE = "синим перчаткам",
		ACCUSATIVE = "синие перчатки",
		INSTRUMENTAL = "синими перчатками",
		PREPOSITIONAL = "синих перчатках",
	)

/obj/item/clothing/gloves/color/purple
	name = "purple gloves"
	desc = "Обычные перчатки. Ничем особенным не выделяются."
	icon_state = "purple"
	item_state = "purplegloves"
	item_color = "purple"

/obj/item/clothing/gloves/color/purple/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/purple::name)
		return ..()
	return alist(
		NOMINATIVE = "фиолетовые перчатки",
		GENITIVE = "фиолетовых перчаток",
		DATIVE = "фиолетовым перчаткам",
		ACCUSATIVE = "фиолетовые перчатки",
		INSTRUMENTAL = "фиолетовыми перчатками",
		PREPOSITIONAL = "фиолетовых перчатках",
	)

/obj/item/clothing/gloves/color/green
	name = "green gloves"
	desc = "Обычные перчатки. Ничем особенным не выделяются."
	icon_state = "green"
	item_state = "greengloves"
	item_color = "green"

/obj/item/clothing/gloves/color/green/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/green::name)
		return ..()
	return alist(
		NOMINATIVE = "зелёные перчатки",
		GENITIVE = "зелёных перчаток",
		DATIVE = "зелёным перчаткам",
		ACCUSATIVE = "зелёные перчатки",
		INSTRUMENTAL = "зелёными перчатками",
		PREPOSITIONAL = "зелёных перчатках",
	)

/obj/item/clothing/gloves/color/grey
	name = "grey gloves"
	desc = "Обычные перчатки. Ничем особенным не выделяются."
	icon_state = "gray"
	item_state = "graygloves"
	item_color = "grey"

/obj/item/clothing/gloves/color/grey/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/grey::name)
		return ..()
	return alist(
		NOMINATIVE = "серые перчатки",
		GENITIVE = "серых перчаток",
		DATIVE = "серым перчаткам",
		ACCUSATIVE = "серые перчатки",
		INSTRUMENTAL = "серыми перчатками",
		PREPOSITIONAL = "серых перчатках",
	)

/obj/item/clothing/gloves/color/grey/rd
	item_color = "director"			//Exists for washing machines. Is not different from gray gloves in any way.

/obj/item/clothing/gloves/color/grey/hop
	item_color = "hop"				//Exists for washing machines. Is not different from gray gloves in any way.

/obj/item/clothing/gloves/color/light_brown
	name = "light brown gloves"
	desc = "Обычные светло-коричневые перчатки."
	icon_state = "lightbrown"
	item_state = "lightbrowngloves"
	item_color = "light brown"

/obj/item/clothing/gloves/color/light_brown/get_ru_names()
	return alist(
		NOMINATIVE = "светло-коричневые перчатки",
		GENITIVE = "светло-коричневых перчаток",
		DATIVE = "светло-коричневым перчаткам",
		ACCUSATIVE = "светло-коричневые перчатки",
		INSTRUMENTAL = "светло-коричневыми перчатками",
		PREPOSITIONAL = "светло-коричневых перчатках",
	)

/obj/item/clothing/gloves/color/brown
	name = "brown gloves"
	desc = "Обычные коричневые перчатки."
	icon_state = "brown"
	item_state = "browngloves"
	item_color = "brown"

/obj/item/clothing/gloves/color/brown/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/brown::name)
		return ..()
	return alist(
		NOMINATIVE = "коричневые перчатки",
		GENITIVE = "коричневых перчаток",
		DATIVE = "коричневым перчаткам",
		ACCUSATIVE = "коричневые перчатки",
		INSTRUMENTAL = "коричневыми перчатками",
		PREPOSITIONAL = "коричневых перчатках",
	)

/obj/item/clothing/gloves/color/brown/cargo
	name = "cargo gloves"
	desc = "Прочные рабочие перчатки для погрузки грузов и работы со складским инвентарём."
	item_color = "cargo"				//Exists for washing machines. Is not different from brown gloves in any way.

/obj/item/clothing/gloves/color/brown/cargo/get_ru_names()
	return alist(
		NOMINATIVE = "перчатки грузчика",
		GENITIVE = "перчаток грузчика",
		DATIVE = "перчаткам грузчика",
		ACCUSATIVE = "перчатки грузчика",
		INSTRUMENTAL = "перчатками грузчика",
		PREPOSITIONAL = "перчатках грузчика",
	)

/obj/item/clothing/gloves/color/latex
	name = "latex gloves"
	desc = "Дешёвые стерильные перчатки белого цвета, изготовленные из латекса. \
			Обеспечивают защиту от биологических загрязнений и практически не пропускают вредные вещества."
	icon_state = "latex"
	item_state = "lgloves"
	belt_icon = "latex_gloves"
	siemens_coefficient = 0.30
	permeability_coefficient = 0.01
	item_color = "white"
	transfer_prints = TRUE
	resistance_flags = NONE
	clothing_traits = list(TRAIT_QUICK_CARRY)

/obj/item/clothing/gloves/color/latex/get_ru_names()
	return alist(
		NOMINATIVE = "латексные перчатки",
		GENITIVE = "латексных перчаток",
		DATIVE = "латексным перчаткам",
		ACCUSATIVE = "латексные перчатки",
		INSTRUMENTAL = "латексными перчатками",
		PREPOSITIONAL = "латексных перчатках",
	)

/obj/item/clothing/gloves/color/latex/nitrile
	name = "nitrile gloves"
	desc = "Высокопрочные стерильные перчатки, изготовленные из синтетического нитрила. \
			Обеспечивают защиту от биологических загрязнений и практически не пропускают вредные вещества. \
			Обычно используются врачами и криминалистами."
	icon_state = "nitrile"
	item_state = "nitrile"
	transfer_prints = FALSE
	item_color = "medical"
	clothing_traits = list(TRAIT_QUICKER_CARRY)

/obj/item/clothing/gloves/color/latex/nitrile/get_ru_names()
	return alist(
		NOMINATIVE = "нитриловые перчатки",
		GENITIVE = "нитриловых перчаток",
		DATIVE = "нитриловым перчаткам",
		ACCUSATIVE = "нитриловые перчатки",
		INSTRUMENTAL = "нитриловыми перчатками",
		PREPOSITIONAL = "нитриловых перчатках",
	)

/obj/item/clothing/gloves/color/latex/modified
	name = "modified medical gloves"
	desc = "Передовые медицинские перчатки, созданные из сверхтонкого гибридного полимера, сочетающего эластичность латекса и прочность нитрила. \
			Обеспечивают защиту от биологических загрязнений и практически не пропускают вредные вещества. \
			Обеспечивают удобство и повышенную точность при проведении хирургических операций."
	icon_state = "modified"
	item_state = "modified"
	item_color = "modified"
	surgeryspeedmod = -0.3
	clothing_traits = list(TRAIT_QUICKER_CARRY)

/obj/item/clothing/gloves/color/latex/modified/get_ru_names()
	return alist(
		NOMINATIVE = "модифицированные медицинские перчатки",
		GENITIVE = "модифицированных медицинских перчаток",
		DATIVE = "модифицированным медицинским перчаткам",
		ACCUSATIVE = "модифицированные медицинские перчатки",
		INSTRUMENTAL = "модифицированными медицинскими перчатками",
		PREPOSITIONAL = "модифицированных медицинских перчатках",
	)

/obj/item/clothing/gloves/color/latex/inugami
	name = "medical gloves Inugami"
	desc = "Перчатки медицинского назначения серии Inugami — прототип, разработанный для использования хирургами. \
			Изготовлены из полимерного материала, обеспечивающего защиту от биологических загрязнений и практически не пропускающего вредные вещества. \
			Оснащены встроенными наночипами, существенно повышающими скорость выполнения хирургических операций."
	icon_state = "inugami_gl"
	item_state = "inugami_gl"
	item_color = null
	var/active = FALSE
	actions_types = list(/datum/action/item_action/toggle_defibrillator)
	surgery_step_time = 0.5 SECONDS
	surgery_germ_chance = 50
	clothing_traits = list(TRAIT_QUICKER_CARRY)

/obj/item/clothing/gloves/color/latex/inugami/get_ru_names()
	return alist(
		NOMINATIVE = "медицинские перчатки Inugami",
		GENITIVE = "медицинских перчаток Inugami",
		DATIVE = "медицинским перчаткам Inugami",
		ACCUSATIVE = "медицинские перчатки Inugami",
		INSTRUMENTAL = "медицинскими перчатками Inugami",
		PREPOSITIONAL = "медицинских перчатках Inugami",
	)

/obj/item/clothing/gloves/color/latex/inugami/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Включить/выключить встроенный дефибриллятор")
	AddComponent(/datum/component/defib, ignore_hardsuits = TRUE, safe_by_default = TRUE, emp_proof = TRUE, emag_proof = TRUE)

/obj/item/clothing/gloves/color/latex/inugami/attack_self(mob/living/carbon/human/user)
	. = ..()
	if(HAS_TRAIT_FROM(src, TRAIT_DEFIB_BLOCKED, INUGAMI_TRAIT))
		REMOVE_TRAIT(src, TRAIT_DEFIB_BLOCKED, INUGAMI_TRAIT)
		user.balloon_alert(user, "дефибриллятор активирован")
		return
	ADD_TRAIT(src, TRAIT_DEFIB_BLOCKED, INUGAMI_TRAIT)
	user.balloon_alert(user, "дефибриллятор деактивирован")

/obj/item/clothing/gloves/color/latex/inugami/equipped(mob/living/carbon/human/user, slot, initial)
	. = ..()
	if(slot == ITEM_SLOT_GLOVES)
		RegisterSignal(user, COMSIG_SURGERY_STEP_INIT, PROC_REF(on_surgery_step_init))
	else
		UnregisterSignal(user, COMSIG_SURGERY_STEP_INIT)

/obj/item/clothing/gloves/color/latex/inugami/dropped(mob/living/carbon/human/user, slot, silent)
	. = ..()
	UnregisterSignal(user, COMSIG_SURGERY_STEP_INIT)

/obj/item/clothing/gloves/color/latex/inugami/proc/on_surgery_step_init(user, time_pointer)
	SIGNAL_HANDLER
	*time_pointer = surgery_step_time

/obj/item/clothing/gloves/color/white
	name = "white gloves"
	desc = "Белые перчатки выглядят весьма элегантно."
	icon_state = "white"
	item_state = "wgloves"
	item_color = "mime"

/// Preserves the custom name of the Supreme Judge gloves placed on CentCom maps.
/obj/item/clothing/gloves/color/white/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/gloves/color/white/get_ru_names()
	return alist(
		NOMINATIVE = "белые перчатки",
		GENITIVE = "белых перчаток",
		DATIVE = "белым перчаткам",
		ACCUSATIVE = "белые перчатки",
		INSTRUMENTAL = "белыми перчатками",
		PREPOSITIONAL = "белых перчатках",
	)

/obj/item/clothing/gloves/color/white/redcoat
	///Exists for washing machines. Is not different from white gloves in any way.
	item_color = "redcoat"
	siemens_coefficient = 0
	permeability_coefficient = 0.01

/obj/item/clothing/gloves/color/captain
	desc = "Царственно-синие перчатки с золотой отделкой. Роскошно."
	name = "captain's gloves"
	icon_state = "captain"
	item_state = "egloves"
	item_color = "captain"
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	strip_delay = 60
	armor = list(MELEE = 15, BULLET = 15, LASER = 15, ENERGY = 30, BOMB = 30, BIO = 30, FIRE = 75, ACID = 75)

/obj/item/clothing/gloves/color/captain/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/captain::name)
		return ..()
	return alist(
		NOMINATIVE = "перчатки капитана",
		GENITIVE = "перчаток капитана",
		DATIVE = "перчаткам капитана",
		ACCUSATIVE = "перчатки капитана",
		INSTRUMENTAL = "перчатками капитана",
		PREPOSITIONAL = "перчатках капитана",
	)
