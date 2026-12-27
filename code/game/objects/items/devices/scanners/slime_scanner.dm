/obj/item/slime_scanner
	name = "slime scanner"
	gender = MALE
	desc = "Прибор для исследования состояния, возраста и возможных мутаций слаймов."
	icon = 'icons/obj/device.dmi'
	icon_state = "adv_spectrometer_s"
	item_state = "analyzer"
	origin_tech = "biotech=2"
	w_class = WEIGHT_CLASS_SMALL
	flags = CONDUCT
	throw_speed = 3
	materials = list(MAT_METAL=30, MAT_GLASS=20)

/// Returns the six default Russian case forms.
/obj/item/slime_scanner/get_ru_names()
	return alist(
		NOMINATIVE = "сканер слаймов",
		GENITIVE = "сканера слаймов",
		DATIVE = "сканеру слаймов",
		ACCUSATIVE = "сканер слаймов",
		INSTRUMENTAL = "сканером слаймов",
		PREPOSITIONAL = "сканере слаймов",
	)

/obj/item/slime_scanner/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED
	if(user.incapacitated || user.AmountBlinded())
		return .
	if(!isslime(target))
		to_chat(user, span_warning("Этот прибор может сканировать только слаймов!"))
		return .
	. |= ATTACK_CHAIN_SUCCESS
	playsound(src, SFX_INDUSTRIAL_SCAN, 20, TRUE, -2, TRUE, FALSE)
	slime_scan(target, user)

/proc/slime_scan(mob/living/simple_animal/slime/T, mob/living/user)
	var/list/msgs = list()
	msgs += "<b>Результаты сканирования слайма:</b>"
	msgs += span_notice(slime_type_name_ru(T.colour, T.age_state.age) || "[T.colour] [T.age_state.age] slime")
	msgs += "Питание: [T.nutrition]/[T.get_max_nutrition()]"
	if(T.nutrition < T.get_starve_nutrition())
		msgs += span_warning("Внимание: слайм умирает от голода!")
	else if(T.nutrition < T.get_hunger_nutrition())
		msgs += span_warning("Внимание: слайм голоден!")
	msgs += "Сила электрического заряда: [T.powerlevel]"
	msgs += "Здоровье: [round(T.health/T.maxHealth,0.01)*100]%"
	var/list/mutations_ru[4]
	for(var/index in 1 to 4)
		mutations_ru[index] = slime_colour_name_ru(T.slime_mutation[index]) || T.slime_mutation[index]
	if(T.slime_mutation[4] == T.colour)
		msgs += "Этот слайм больше не мутирует."
	else
		if(T.slime_mutation[3] == T.slime_mutation[4])
			if(T.slime_mutation[2] == T.slime_mutation[1])
				msgs += "Возможная мутация: [mutations_ru[3]]"
				msgs += "Генетическая нестабильность: [T.mutation_chance/2]% вероятности мутации при делении"
			else
				msgs += "Возможные мутации: [mutations_ru[1]], [mutations_ru[2]], [mutations_ru[3]] (×2)"
				msgs += "Генетическая нестабильность: [T.mutation_chance]% вероятности мутации при делении"
		else
			msgs += "Возможные мутации: [mutations_ru[1]], [mutations_ru[2]], [mutations_ru[3]], [mutations_ru[4]]"
			msgs += "Генетическая нестабильность: [T.mutation_chance]% вероятности мутации при делении"
	if(T.cores > 1)
		msgs += "Обнаружено несколько ядер"
	msgs += "Прогресс роста: [clamp(T.amount_grown, 0, T.age_state.amount_grown)]/[T.age_state.amount_grown]"
	msgs += "Прогресс деления: [clamp(T.amount_grown, 0, T.age_state.amount_grown_for_split)]/[T.age_state.amount_grown_for_split]"
	var/evolution = (T.amount_grown < T.age_state.amount_grown_for_split) ? (T.age_state.stat_text) : (T.age_state.age != SLIME_ELDER ? T.age_state.stat_text_evolve : T.age_state.stat_text)
	msgs += "Развитие: [evolution || "пока не готов к эволюции"]"
	if(T.effectmod)
		msgs += span_notice("Мутация ядра: [T.effectmod]")
		msgs += span_notice("Прогресс мутации ядра: [T.applied] / [SLIME_EXTRACT_CROSSING_REQUIRED]")
	to_chat(user, custom_boxed_message("blue_box", msgs.Join("<br>")))
