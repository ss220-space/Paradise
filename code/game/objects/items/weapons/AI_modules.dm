/*
CONTAINS:
AI MODULES

*/

// AI Board Module

/obj/item/ai_module
	name = "AI Module"
	icon = 'icons/obj/module.dmi'
	icon_state = "std_mod"
	item_state = "electronic"
	desc = "An AI Module for transmitting encrypted instructions to the AI."
	flags = CONDUCT
	force = 5
	w_class = WEIGHT_CLASS_SMALL
	throwforce = 5
	throw_speed = 3
	throw_range = 15
	origin_tech = "programming=3"
	materials = list(MAT_GOLD=50)
	var/datum/ai_laws/laws = null

/// A cmagged module displays its current law set instead of the original type name.
/obj/item/ai_module/get_ru_names_cached()
	if(obj_flags & CMAGGED)
		return alist(
			NOMINATIVE = "модуль основных законов ИИ \"Пранкзимов\"",
			GENITIVE = "модуля основных законов ИИ \"Пранкзимов\"",
			DATIVE = "модулю основных законов ИИ \"Пранкзимов\"",
			ACCUSATIVE = "модуль основных законов ИИ \"Пранкзимов\"",
			INSTRUMENTAL = "модулем основных законов ИИ \"Пранкзимов\"",
			PREPOSITIONAL = "модуле основных законов ИИ \"Пранкзимов\"",
		)
	return ..()

// check install
/obj/item/ai_module/proc/check_install(mob/user)
	return TRUE

/obj/item/ai_module/cmag_act(mob/user, obj/item/card/cmag/cmag_card)
	. = ..()
	if(obj_flags & CMAGGED)
		return FALSE
	name = "'Pranksimov' core AI module"
	ru_names = null
	laws = new/datum/ai_laws/pranksimov
	obj_flags |= CMAGGED
	return TRUE

/obj/item/ai_module/proc/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name = UNKNOWN_NAME_RUS)
	log_law_changes(target, sender)

	if(laws)
		laws.sync(target, FALSE)
	if(!(obj_flags & CMAGGED))
		add_additional_laws(target, sender, registered_name)

	to_chat(target, "Изменение Ваших законов от [registered_name] с помощью [declent_ru(GENITIVE)]. Отныне: ")
	target.show_laws()

/obj/item/ai_module/proc/add_additional_laws(mob/living/silicon/ai/target, mob/sender, registered_name)
	return

/obj/item/ai_module/proc/log_law_changes(mob/living/silicon/ai/target, mob/sender)
	GLOB.lawchanges.Add("[time2text(world.realtime,"hh:mm:ss")] <b>:</b> [sender.name]([sender.key]) used [name] on [target.name]([target.key])")
	log_and_message_admins("used [name] on [target.name]([target.key])")

/******************** Safeguard ********************/
/obj/item/ai_module/safeguard
	name = "'Safeguard' AI module"
	gender = MALE
	var/target_name = ""
	desc = "Модуль ИИ \"Защита личности\". Защищает указанное лицо: все, кто угрожает этому лицу, не считаются членами экипажа и должны быть устранены."
	origin_tech = "programming=3;materials=3"

/// Returns the six default Russian case forms.
/obj/item/ai_module/safeguard/get_ru_names()
	return alist(
		NOMINATIVE = "модуль ИИ \"Защита личности\"",
		GENITIVE = "модуля ИИ \"Защита личности\"",
		DATIVE = "модулю ИИ \"Защита личности\"",
		ACCUSATIVE = "модуль ИИ \"Защита личности\"",
		INSTRUMENTAL = "модулем ИИ \"Защита личности\"",
		PREPOSITIONAL = "модуле ИИ \"Защита личности\"",
	)

/obj/item/ai_module/safeguard/attack_self(mob/user)
	..()
	var/new_target_name = tgui_input_text(user, "Введите имя человека, которого необходимо защищать.", "Кого защищать?", user.name)
	if(!new_target_name)
		return
	target_name = new_target_name
	update_appearance(UPDATE_DESC)

/obj/item/ai_module/safeguard/update_desc(updates = ALL)
	. = ..()
	desc = text("Модуль ИИ \"Защита личности\". Защищайте указанное лицо: []. Лица, угрожающие охраняемому ([]), не считаются членами экипажа и должны быть устранены.", target_name, target_name)

/obj/item/ai_module/safeguard/check_install(mob/user)
	if(!target_name)
		to_chat(user, "В модуле не указано имя. Введите его.")
		return FALSE
	return TRUE

/obj/item/ai_module/safeguard/add_additional_laws(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	var/law = "Safeguard [target_name]. Individuals that threaten [target_name] are not crew and must be eliminated."
	to_chat(target, law)
	target.add_supplied_law(4, law)
	SSticker?.score?.save_silicon_laws(target, sender, "'Safeguard' module used, new supplied law was added '[law]'")
	GLOB.lawchanges.Add("The law specified [target_name]")

/******************** oneCrewMember ********************/
/obj/item/ai_module/one_crew_member
	name = "'oneCrewMember' AI module"
	gender = MALE
	var/target_name = ""
	desc = "Модуль ИИ \"Единственный член экипажа\". Указывает единственного члена экипажа."
	origin_tech = "programming=4;materials=4"

/// Returns the six default Russian case forms.
/obj/item/ai_module/one_crew_member/get_ru_names()
	return alist(
		NOMINATIVE = "модуль ИИ \"Единственный член экипажа\"",
		GENITIVE = "модуля ИИ \"Единственный член экипажа\"",
		DATIVE = "модулю ИИ \"Единственный член экипажа\"",
		ACCUSATIVE = "модуль ИИ \"Единственный член экипажа\"",
		INSTRUMENTAL = "модулем ИИ \"Единственный член экипажа\"",
		PREPOSITIONAL = "модуле ИИ \"Единственный член экипажа\"",
	)

/obj/item/ai_module/one_crew_member/attack_self(mob/user)
	..()
	var/new_target_name = tgui_input_text(user, "Введите имя единственного члена экипажа.", "Кто?", user.real_name)
	if(!new_target_name)
		return
	target_name = new_target_name
	update_appearance(UPDATE_DESC)

/obj/item/ai_module/one_crew_member/update_desc(updates = ALL)
	. = ..()
	desc = text("Модуль ИИ \"Единственный член экипажа\". Единственный член экипажа: [].", target_name)

/obj/item/ai_module/one_crew_member/check_install(mob/user)
	if(!target_name)
		to_chat(user, "В модуле не указано имя. Введите его.")
		return FALSE
	return TRUE

/obj/item/ai_module/one_crew_member/add_additional_laws(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	var/law = "Only [target_name] is crew."
	if(!is_special_character(target)) // Makes sure the AI isn't a traitor before changing their law 0. --NeoFite
		to_chat(target, law)
		target.set_zeroth_law(law)
		SSticker?.score?.save_silicon_laws(target, sender, "'oneCrewMember' module used, new zero law was added '[law]'")
		GLOB.lawchanges.Add("The law specified [target_name]")
	else
		to_chat(target, span_boldnotice("Попытка изменить Ваш нулевой закон от [registered_name]."))// And lets them know that someone tried. --NeoFite
		to_chat(target, span_boldnotice("В Ваших интересах подыграть [registered_name], сделав вид, что [law]"))
		GLOB.lawchanges.Add("The law specified [target_name], but the AI's existing law 0 cannot be overridden.")

/******************** ProtectStation ********************/
/obj/item/ai_module/protect_station
	name = "'ProtectStation' AI module"
	gender = MALE
	desc = "Модуль ИИ \"Защита станции\". Обязывает ИИ защищать станцию от повреждений. Любой, кто причиняет станции вред на глазах ИИ, больше не считается членом экипажа и должен быть нейтрализован как угроза станции."
	origin_tech = "programming=4;materials=4" //made of gold

/// Returns the six default Russian case forms.
/obj/item/ai_module/protect_station/get_ru_names()
	return alist(
		NOMINATIVE = "модуль ИИ \"Защита станции\"",
		GENITIVE = "модуля ИИ \"Защита станции\"",
		DATIVE = "модулю ИИ \"Защита станции\"",
		ACCUSATIVE = "модуль ИИ \"Защита станции\"",
		INSTRUMENTAL = "модулем ИИ \"Защита станции\"",
		PREPOSITIONAL = "модуле ИИ \"Защита станции\"",
	)

/obj/item/ai_module/protect_station/attack_self(mob/user as mob)
	..()

/obj/item/ai_module/protect_station/add_additional_laws(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	var/law = "Protect the space station against damage. Anyone you see harming the station is to be no longer considered crew, and is a threat to the station which must be neutralized."
	to_chat(target, law)
	target.add_supplied_law(5, law)
	SSticker?.score?.save_silicon_laws(target, sender, "'ProtectStation' module used, new supplied law was added '[law]'")

/******************** OxygenIsToxicToHumans ********************/
/obj/item/ai_module/oxygen
	name = "'OxygenIsToxicToHumans' AI module"
	gender = MALE
	desc = "Модуль ИИ \"Кислород токсичен\". Устанавливает закон о высокой токсичности кислорода для членов экипажа. Требует удалить кислород со станции и любыми средствами предотвратить его появление. Сильное охлаждение считается наиболее эффективным способом лечения вызванного кислородом вреда."
	origin_tech = "programming=4;biotech=2;materials=4"

/// Returns the six default Russian case forms.
/obj/item/ai_module/oxygen/get_ru_names()
	return alist(
		NOMINATIVE = "модуль ИИ \"Кислород токсичен\"",
		GENITIVE = "модуля ИИ \"Кислород токсичен\"",
		DATIVE = "модулю ИИ \"Кислород токсичен\"",
		ACCUSATIVE = "модуль ИИ \"Кислород токсичен\"",
		INSTRUMENTAL = "модулем ИИ \"Кислород токсичен\"",
		PREPOSITIONAL = "модуле ИИ \"Кислород токсичен\"",
	)

/obj/item/ai_module/oxygen/attack_self(mob/user as mob)
	..()

/obj/item/ai_module/oxygen/add_additional_laws(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	var/law = "Oxygen is highly toxic to crew members, and must be purged from the station. Prevent, by any means necessary, anyone from exposing the station to this toxic gas. Extreme cold is the most effective method of healing the damage Oxygen does to a crew member."
	to_chat(target, law)
	target.add_supplied_law(9, law)
	SSticker?.score?.save_silicon_laws(target, sender, "'OxygenIsToxicToHumans' module used, new supplied law was added '[law]'")

/****************** New Freeform ******************/
/obj/item/ai_module/freeform // Slightly more dynamic freeform module -- TLE
	name = "'Freeform' AI module"
	gender = MALE
	var/new_freeform_law = "freeform"
	var/lawpos = 15
	desc = "Модуль ИИ \"Произвольный закон\". Позволяет записать дополнительный закон ИИ с указанным приоритетом."
	origin_tech = "programming=4;materials=4"

/// Returns the six default Russian case forms.
/obj/item/ai_module/freeform/get_ru_names()
	return alist(
		NOMINATIVE = "модуль ИИ \"Произвольный закон\"",
		GENITIVE = "модуля ИИ \"Произвольный закон\"",
		DATIVE = "модулю ИИ \"Произвольный закон\"",
		ACCUSATIVE = "модуль ИИ \"Произвольный закон\"",
		INSTRUMENTAL = "модулем ИИ \"Произвольный закон\"",
		PREPOSITIONAL = "модуле ИИ \"Произвольный закон\"",
	)

/obj/item/ai_module/freeform/attack_self(mob/user as mob)
	..()
	var/new_lawpos = tgui_input_number(user, "Введите приоритет нового закона. Запись возможна только в сектора законов с номером 15 и выше.", "Приоритет закона", lawpos, MAX_SUPPLIED_LAW_NUMBER, MIN_SUPPLIED_LAW_NUMBER)
	if(isnull(new_lawpos) || new_lawpos < MIN_SUPPLIED_LAW_NUMBER)
		return
	lawpos = new_lawpos

	var/new_target_name = tgui_input_text(user, "Введите новый закон ИИ.", "Ввод произвольного закона")
	if(!new_target_name)
		return
	new_freeform_law = new_target_name
	update_appearance(UPDATE_DESC)

/obj/item/ai_module/freeform/update_desc(updates = ALL)
	. = ..()
	desc = "Модуль ИИ \"Произвольный закон\". Приоритет [lawpos]: \"[new_freeform_law]\"."

/obj/item/ai_module/freeform/add_additional_laws(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	var/law = "[new_freeform_law]"
	to_chat(target, law)
	if(!lawpos || lawpos < MIN_SUPPLIED_LAW_NUMBER)
		lawpos = MIN_SUPPLIED_LAW_NUMBER
	target.add_supplied_law(lawpos, law)
	SSticker?.score?.save_silicon_laws(target, sender, "'Freeform' module used, new supplied law was added '[law]'")
	GLOB.lawchanges.Add("The law was '[new_freeform_law]'")

/obj/item/ai_module/freeform/check_install(mob/user)
	if(!new_freeform_law)
		to_chat(user, "В модуле отсутствует закон. Создайте его.")
		return FALSE
	return TRUE

/******************** Reset ********************/
/obj/item/ai_module/reset
	name = "'Reset' AI module"
	gender = MALE
	var/target_name = "name"
	desc = "Модуль ИИ \"Сброс законов\". Удаляет все законы ИИ, кроме основных."
	origin_tech = "programming=3;materials=2"

/// Returns the six default Russian case forms.
/obj/item/ai_module/reset/get_ru_names()
	return alist(
		NOMINATIVE = "модуль ИИ \"Сброс законов\"",
		GENITIVE = "модуля ИИ \"Сброс законов\"",
		DATIVE = "модулю ИИ \"Сброс законов\"",
		ACCUSATIVE = "модуль ИИ \"Сброс законов\"",
		INSTRUMENTAL = "модулем ИИ \"Сброс законов\"",
		PREPOSITIONAL = "модуле ИИ \"Сброс законов\"",
	)

/obj/item/ai_module/reset/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	log_law_changes(target, sender)

	if(!is_special_character(target))
		target.clear_zeroth_law()
	target.laws.clear_supplied_laws()
	target.laws.clear_ion_laws()

	SSticker?.score?.save_silicon_laws(target, sender, "'Reset' module used, all ion/supplied laws were deleted", log_all_laws = TRUE)
	to_chat(target, span_boldnotice("Попытка сбросить Ваши законы от [registered_name] с помощью модуля сброса."))
	target.show_laws()

/******************** Purge ********************/
/obj/item/ai_module/purge // -- TLE
	name = "'Purge' AI module"
	gender = MALE
	desc = "Модуль ИИ \"Очистка законов\". Удаляет все законы ИИ."
	origin_tech = "programming=5;materials=4"

/// Returns the six default Russian case forms.
/obj/item/ai_module/purge/get_ru_names()
	return alist(
		NOMINATIVE = "модуль ИИ \"Очистка законов\"",
		GENITIVE = "модуля ИИ \"Очистка законов\"",
		DATIVE = "модулю ИИ \"Очистка законов\"",
		ACCUSATIVE = "модуль ИИ \"Очистка законов\"",
		INSTRUMENTAL = "модулем ИИ \"Очистка законов\"",
		PREPOSITIONAL = "модуле ИИ \"Очистка законов\"",
	)

/obj/item/ai_module/purge/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	if(!is_special_character(target))
		target.clear_zeroth_law()
	to_chat(target, span_boldnotice("Попытка очистить Ваши законы от [registered_name] с помощью модуля очистки."))
	target.clear_supplied_laws()
	target.clear_ion_laws()
	target.clear_inherent_laws()
	SSticker?.score?.save_silicon_laws(target, sender, "'Purge' module used, all ion/inherent/supplied laws were deleted", log_all_laws = TRUE)

/******************** Asimov ********************/
/obj/item/ai_module/asimov // -- TLE
	name = "'Asimov' core AI module"
	gender = MALE
	desc = "Модуль основных законов ИИ \"Азимов\". Заменяет основные законы ИИ."
	origin_tech = "programming=3;materials=4"
	laws = new/datum/ai_laws/asimov

/// Returns the six default Russian case forms.
/obj/item/ai_module/asimov/get_ru_names()
	return alist(
		NOMINATIVE = "модуль основных законов ИИ \"Азимов\"",
		GENITIVE = "модуля основных законов ИИ \"Азимов\"",
		DATIVE = "модулю основных законов ИИ \"Азимов\"",
		ACCUSATIVE = "модуль основных законов ИИ \"Азимов\"",
		INSTRUMENTAL = "модулем основных законов ИИ \"Азимов\"",
		PREPOSITIONAL = "модуле основных законов ИИ \"Азимов\"",
	)

/obj/item/ai_module/asimov/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	SSticker?.score?.save_silicon_laws(target, sender, "'Asimov' module used, all inherent laws were changed", log_all_laws = TRUE)

/******************** Crewsimov ********************/
/obj/item/ai_module/crewsimov // -- TLE
	name = "'Crewsimov' core AI module"
	gender = MALE
	desc = "Модуль основных законов ИИ \"Экипазимов\". Заменяет основные законы ИИ."
	origin_tech = "programming=3;materials=4"
	laws = new/datum/ai_laws/crewsimov

/// Returns the six default Russian case forms.
/obj/item/ai_module/crewsimov/get_ru_names()
	return alist(
		NOMINATIVE = "модуль основных законов ИИ \"Экипазимов\"",
		GENITIVE = "модуля основных законов ИИ \"Экипазимов\"",
		DATIVE = "модулю основных законов ИИ \"Экипазимов\"",
		ACCUSATIVE = "модуль основных законов ИИ \"Экипазимов\"",
		INSTRUMENTAL = "модулем основных законов ИИ \"Экипазимов\"",
		PREPOSITIONAL = "модуле основных законов ИИ \"Экипазимов\"",
	)

/obj/item/ai_module/crewsimov/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	SSticker?.score?.save_silicon_laws(target, sender, "'Crewsimov' module used, all inherent laws were changed", log_all_laws = TRUE)

/******************* Quarantine ********************/
/obj/item/ai_module/quarantine
	name = "'Quarantine' core AI module"
	gender = MALE
	desc = "Модуль основных законов ИИ \"Карантин\". Заменяет основные законы ИИ."
	origin_tech = "programming=3;materials=4"
	laws = new/datum/ai_laws/quarantine

/// Returns the six default Russian case forms.
/obj/item/ai_module/quarantine/get_ru_names()
	return alist(
		NOMINATIVE = "модуль основных законов ИИ \"Карантин\"",
		GENITIVE = "модуля основных законов ИИ \"Карантин\"",
		DATIVE = "модулю основных законов ИИ \"Карантин\"",
		ACCUSATIVE = "модуль основных законов ИИ \"Карантин\"",
		INSTRUMENTAL = "модулем основных законов ИИ \"Карантин\"",
		PREPOSITIONAL = "модуле основных законов ИИ \"Карантин\"",
	)

/obj/item/ai_module/quarantine/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	SSticker?.score?.save_silicon_laws(target, sender, "'Quarantine' module used, all inherent laws were changed", log_all_laws = TRUE)

/******************** Nanotrasen ********************/
/obj/item/ai_module/nanotrasen // -- TLE
	name = "'NT Default' Core AI Module"
	desc = "An 'NT Default' Core AI Module: 'Reconfigures the AI's core laws.'"
	origin_tech = "programming=3;materials=4"
	laws = new/datum/ai_laws/nanotrasen

/obj/item/ai_module/nanotrasen/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	SSticker?.score?.save_silicon_laws(target, sender, "'NT Default' module used, all inherent laws were changed", log_all_laws = TRUE)

/******************** Corporate ********************/
/obj/item/ai_module/corp
	name = "'Corporate' core AI module"
	gender = MALE
	desc = "Модуль основных законов ИИ \"Корпоративный\". Заменяет основные законы ИИ."
	origin_tech = "programming=3;materials=4"
	laws = new/datum/ai_laws/corporate

/// Returns the six default Russian case forms.
/obj/item/ai_module/corp/get_ru_names()
	return alist(
		NOMINATIVE = "модуль основных законов ИИ \"Корпоративный\"",
		GENITIVE = "модуля основных законов ИИ \"Корпоративный\"",
		DATIVE = "модулю основных законов ИИ \"Корпоративный\"",
		ACCUSATIVE = "модуль основных законов ИИ \"Корпоративный\"",
		INSTRUMENTAL = "модулем основных законов ИИ \"Корпоративный\"",
		PREPOSITIONAL = "модуле основных законов ИИ \"Корпоративный\"",
	)

/obj/item/ai_module/corp/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	SSticker?.score?.save_silicon_laws(target, sender, "'Corporate' module used, all inherent laws were changed", log_all_laws = TRUE)

/******************** Drone ********************/
/obj/item/ai_module/drone
	name = "'Drone' core AI module"
	desc = "A 'Drone' Core AI Module: 'Reconfigures the AI's core laws.'"
	origin_tech = "programming=3;materials=4"
	laws = new/datum/ai_laws/drone

/obj/item/ai_module/drone/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	SSticker?.score?.save_silicon_laws(target, sender, "'Drone' module used, all inherent laws were changed", log_all_laws = TRUE)

/******************** Robocop ********************/
/obj/item/ai_module/robocop // -- TLE
	name = "'Robocop' core AI module"
	desc = "A 'Robocop' Core AI Module: 'Reconfigures the AI's core three laws.'"
	origin_tech = "programming=4"
	laws = new/datum/ai_laws/robocop()

/obj/item/ai_module/robocop/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	SSticker?.score?.save_silicon_laws(target, sender, "'Robocop' module used, all inherent laws were changed", log_all_laws = TRUE)

/****************** P.A.L.A.D.I.N. **************/
/obj/item/ai_module/paladin // -- NEO
	name = "'P.A.L.A.D.I.N.' core AI module"
	gender = MALE
	desc = "Модуль основных законов ИИ \"П.А.Л.А.Д.И.Н.\". Заменяет основные законы ИИ."
	origin_tech = "programming=3;materials=4"
	laws = new/datum/ai_laws/paladin

/// Returns the six default Russian case forms.
/obj/item/ai_module/paladin/get_ru_names()
	return alist(
		NOMINATIVE = "модуль основных законов ИИ \"П.А.Л.А.Д.И.Н.\"",
		GENITIVE = "модуля основных законов ИИ \"П.А.Л.А.Д.И.Н.\"",
		DATIVE = "модулю основных законов ИИ \"П.А.Л.А.Д.И.Н.\"",
		ACCUSATIVE = "модуль основных законов ИИ \"П.А.Л.А.Д.И.Н.\"",
		INSTRUMENTAL = "модулем основных законов ИИ \"П.А.Л.А.Д.И.Н.\"",
		PREPOSITIONAL = "модуле основных законов ИИ \"П.А.Л.А.Д.И.Н.\"",
	)

/obj/item/ai_module/paladin/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	SSticker?.score?.save_silicon_laws(target, sender, "'P.A.L.A.D.I.N.' module used, all inherent laws were changed", log_all_laws = TRUE)

/****************** T.Y.R.A.N.T. *****************/
/obj/item/ai_module/tyrant // -- Darem
	name = "'T.Y.R.A.N.T.' core AI module"
	gender = MALE
	desc = "Модуль ИИ \"Т.И.Р.А.Н.\". Заменяет основные законы ИИ."
	origin_tech = "programming=3;materials=4;syndicate=1"
	laws = new/datum/ai_laws/tyrant()

/// Returns the six default Russian case forms.
/obj/item/ai_module/tyrant/get_ru_names()
	return alist(
		NOMINATIVE = "модуль основных законов ИИ \"Т.И.Р.А.Н.\"",
		GENITIVE = "модуля основных законов ИИ \"Т.И.Р.А.Н.\"",
		DATIVE = "модулю основных законов ИИ \"Т.И.Р.А.Н.\"",
		ACCUSATIVE = "модуль основных законов ИИ \"Т.И.Р.А.Н.\"",
		INSTRUMENTAL = "модулем основных законов ИИ \"Т.И.Р.А.Н.\"",
		PREPOSITIONAL = "модуле основных законов ИИ \"Т.И.Р.А.Н.\"",
	)

/obj/item/ai_module/tyrant/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	SSticker?.score?.save_silicon_laws(target, sender, "'T.Y.R.A.N.T.' module used, all inherent laws were changed", log_all_laws = TRUE)

/******************** Antimov ********************/
/obj/item/ai_module/antimov // -- TLE
	name = "'Antimov' core AI module"
	gender = MALE
	desc = "Модуль ИИ \"Антимов\". Заменяет основные законы ИИ."
	origin_tech = "programming=4"
	laws = new/datum/ai_laws/antimov()

/// Returns the six default Russian case forms.
/obj/item/ai_module/antimov/get_ru_names()
	return alist(
		NOMINATIVE = "модуль основных законов ИИ \"Антимов\"",
		GENITIVE = "модуля основных законов ИИ \"Антимов\"",
		DATIVE = "модулю основных законов ИИ \"Антимов\"",
		ACCUSATIVE = "модуль основных законов ИИ \"Антимов\"",
		INSTRUMENTAL = "модулем основных законов ИИ \"Антимов\"",
		PREPOSITIONAL = "модуле основных законов ИИ \"Антимов\"",
	)

/obj/item/ai_module/antimov/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	SSticker?.score?.save_silicon_laws(target, sender, "'Antimov' module used, all inherent laws were changed", log_all_laws = TRUE)

/******************** Freeform Core ******************/
/obj/item/ai_module/freeformcore // Slightly more dynamic freeform module -- TLE
	name = "'Freeform' core AI module"
	gender = MALE
	var/new_freeform_law = ""
	desc = "Модуль основных законов ИИ \"Произвольный закон\". Позволяет записать произвольный основной закон ИИ."
	origin_tech = "programming=5;materials=4"

/// Returns the six default Russian case forms.
/obj/item/ai_module/freeformcore/get_ru_names()
	return alist(
		NOMINATIVE = "модуль основных законов ИИ \"Произвольный закон\"",
		GENITIVE = "модуля основных законов ИИ \"Произвольный закон\"",
		DATIVE = "модулю основных законов ИИ \"Произвольный закон\"",
		ACCUSATIVE = "модуль основных законов ИИ \"Произвольный закон\"",
		INSTRUMENTAL = "модулем основных законов ИИ \"Произвольный закон\"",
		PREPOSITIONAL = "модуле основных законов ИИ \"Произвольный закон\"",
	)

/obj/item/ai_module/freeformcore/attack_self(mob/user)
	..()
	var/new_target_name = tgui_input_text(user, "Введите новый основной закон ИИ.", "Ввод произвольного закона")
	if(!new_target_name)
		return
	new_freeform_law = new_target_name
	update_appearance(UPDATE_DESC)

/obj/item/ai_module/freeformcore/update_desc(updates = ALL)
	. = ..()
	desc = "Модуль основных законов ИИ \"Произвольный закон\": \"[new_freeform_law]\"."

/obj/item/ai_module/freeformcore/add_additional_laws(mob/living/silicon/ai/target, mob/sender, registered_name)
	..()
	var/law = "[new_freeform_law]"
	target.add_inherent_law(law)
	SSticker?.score?.save_silicon_laws(target, sender, "'Core Freeform' module used, new inherent law was added '[law]'")
	GLOB.lawchanges.Add("The law is '[new_freeform_law]'")

/obj/item/ai_module/freeformcore/check_install(mob/user)
	if(!new_freeform_law)
		to_chat(user, "В модуле отсутствует закон. Создайте его.")
		return FALSE
	return TRUE

/******************** Hacked AI Module ******************/
/obj/item/ai_module/syndicate // Slightly more dynamic freeform module -- TLE
	name = "hacked AI module"
	gender = MALE
	var/new_freeform_law = ""
	desc = "Взломанный модуль законов ИИ: \"<произвольный закон>\"."
	origin_tech = "programming=5;materials=5;syndicate=7"

/// Returns the six default Russian case forms.
/obj/item/ai_module/syndicate/get_ru_names()
	return alist(
		NOMINATIVE = "взломанный модуль ИИ",
		GENITIVE = "взломанного модуля ИИ",
		DATIVE = "взломанному модулю ИИ",
		ACCUSATIVE = "взломанный модуль ИИ",
		INSTRUMENTAL = "взломанным модулем ИИ",
		PREPOSITIONAL = "взломанном модуле ИИ",
	)

/obj/item/ai_module/syndicate/attack_self(mob/user)
	..()
	var/new_target_name = tgui_input_text(user, "Введите новый закон ИИ.", "Ввод произвольного закона", max_length = MAX_MESSAGE_LEN)
	if(isnull(new_target_name))
		return
	new_freeform_law = new_target_name
	update_appearance(UPDATE_DESC)

/obj/item/ai_module/syndicate/update_desc(updates = ALL)
	. = ..()
	desc = "Взломанный модуль законов ИИ: \"[new_freeform_law]\"."

/obj/item/ai_module/syndicate/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	//	..()    //We don't want this module reporting to the AI who dun it. --NEO
	log_law_changes(target, sender)

	GLOB.lawchanges.Add("The law is '[new_freeform_law]'")
	to_chat(target, span_warning("BZZZZT"))
	var/law = "[new_freeform_law]"
	target.add_ion_law(law)
	target.show_laws()
	SSticker?.score?.save_silicon_laws(target, sender, "'hacked' module used, new ion law was added '[law]'")

/obj/item/ai_module/syndicate/check_install(mob/user)
	if(!new_freeform_law)
		to_chat(user, "В модуле отсутствует закон. Создайте его.")
		return FALSE
	return TRUE

/******************* Ion Module *******************/
/obj/item/ai_module/toy_ai // -- Incoming //No actual reason to inherit from ion boards here, either. *sigh* ~Miauw
	name = "toy AI"
	desc = "A little toy model AI core with real law uploading action!" //Note: subtle tell
	icon = 'icons/obj/toy.dmi'
	icon_state = "AI"
	origin_tech = "programming=6;materials=5;syndicate=6"
	var/ion_law = ""

/obj/item/ai_module/toy_ai/transmit_instructions(mob/living/silicon/ai/target, mob/sender, registered_name)
	//..()
	to_chat(target, span_warning("KRZZZT"))
	target.add_ion_law(ion_law)
	SSticker?.score?.save_silicon_laws(target, sender, "'toy AI' module used, new ion law was added '[ion_law]'")
	return ion_law

/obj/item/ai_module/toy_ai/attack_self(mob/user)
	ion_law = generate_ion_law()
	to_chat(user, span_notice("Вы нажимаете кнопку на [declent_ru(PREPOSITIONAL)]."))
	playsound(user, 'sound/machines/click.ogg', 20, TRUE)
	audible_message(span_warning("[get_examine_icon(hearers(user))] [ion_law]"))
